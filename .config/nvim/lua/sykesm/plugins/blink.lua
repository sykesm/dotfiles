-- blink.lua - completion with blink.cmp (replaces nvim-cmp)
--
-- Keys, sources and menu are set up to behave like the previous nvim-cmp
-- configuration.

local function has_words_before()
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match('%s') == nil
end

-- Expand a LuaSnip snippet whose trigger is before the cursor. Deferred:
-- blink runs key functions while text changes are locked (E565).
local function expand_snippet()
  local luasnip = require('luasnip')
  if luasnip.expandable() then
    vim.schedule(luasnip.expand)
    return true
  end
end

-- Open the menu when <Tab> follows a word, as the nvim-cmp mapping did.
local function show_after_word(cmp)
  if has_words_before() then
    return cmp.show()
  end
end

-- Source markers shown before each item, as in the nvim-cmp menu.
local source_icons = { lsp = 'λ', snippets = '⋗', buffer = 'Ω', path = '🖫' }

--- How the Rust fuzzy matcher in the plugin directory was installed, from
--- target/release/version: 'download' (a release tag, :BlinkInstallFuzzy)
--- or 'source' (a commit sha, :BlinkBuildFuzzy). Nil without the file.
---@param dir string blink.cmp plugin directory
---@return 'download'|'source'|nil
local function rust_matcher_origin(dir)
  local file = io.open(dir .. '/target/release/version')
  if not file then
    return nil
  end
  local version = file:read('*l') or ''
  file:close()
  return version:match('^v%d') and 'download' or 'source'
end

--- How this machine got the Rust fuzzy matcher, or nil if it hasn't.
---@return 'download'|'source'|nil
local function rust_matcher()
  local ok, files = pcall(require, 'blink.cmp.fuzzy.download.files')
  if not ok or not vim.uv.fs_stat(files.lib_path) then
    return nil
  end
  -- A library with no version file was put there by hand; never replace it.
  return rust_matcher_origin(files.root_dir) or 'source'
end

--- Build the Rust fuzzy matcher in dir with cargo.
---@param dir string blink.cmp plugin directory
---@param on_exit? fun(out: vim.SystemCompleted)
---@return vim.SystemObj
local function cargo_build(dir, on_exit)
  return vim.system({ 'cargo', 'build', '--release' }, {
    cwd = dir,
    text = true,
    env = { CARGO_TARGET_DIR = dir .. '/target' }, -- where blink looks for it
  }, on_exit)
end

--- Switch the running blink.cmp to the Rust matcher after installing it.
---@param how string 'downloaded' or 'built', for messages
---@param download boolean keep blink's downloads on (prebuilt only)
local function use_rust(how, download)
  local config = require('blink.cmp.config')
  local fuzzy = require('blink.cmp.fuzzy')
  config.fuzzy.implementation = 'prefer_rust'
  config.fuzzy.prebuilt_binaries.download = download
  if fuzzy.implementation_type == 'rust' then
    vim.notify('blink.cmp: Rust fuzzy matcher ' .. how .. '; restart Neovim to load it')
    return
  end
  package.loaded['blink.cmp.fuzzy.rust'] = nil
  local ok, err = pcall(fuzzy.set_implementation, 'rust')
  if ok then
    vim.notify('blink.cmp: Rust fuzzy matcher ' .. how .. ' and in use')
  else
    vim.notify('blink.cmp: Rust fuzzy matcher ' .. how .. ' but not loaded: ' .. err, vim.log.levels.WARN)
  end
end

--- Download the prebuilt Rust fuzzy matcher for this blink.cmp release and
--- switch to it.
local function install_fuzzy()
  local config = require('blink.cmp.config')
  local previous = vim.deepcopy(config.fuzzy)
  config.fuzzy.implementation = 'rust'
  config.fuzzy.prebuilt_binaries.download = true
  require('blink.cmp.fuzzy.download').ensure_downloaded(function(err)
    if err then
      config.fuzzy.implementation = previous.implementation
      config.fuzzy.prebuilt_binaries.download = previous.prebuilt_binaries.download
      vim.notify('blink.cmp: Rust fuzzy matcher not installed: ' .. err, vim.log.levels.ERROR)
      return
    end
    use_rust('downloaded', true)
  end)
end

--- Build the Rust fuzzy matcher from source with cargo and switch to it.
--- cargo fetches blink's crates from crates.io unless they're cached.
local function build_fuzzy()
  if vim.fn.executable('cargo') == 0 then
    vim.notify('blink.cmp: cargo not found; install a Rust toolchain (rustup)', vim.log.levels.ERROR)
    return
  end
  local dir = require('blink.cmp.fuzzy.download.files').root_dir
  vim.notify('blink.cmp: building the Rust fuzzy matcher with cargo...')
  cargo_build(
    dir,
    vim.schedule_wrap(function(out)
      if out.code ~= 0 then
        local lines = vim.split(vim.trim(out.stderr or ''), '\n')
        local tail = table.concat(vim.list_slice(lines, math.max(1, #lines - 9)), '\n')
        vim.notify('blink.cmp: cargo build failed:\n' .. tail, vim.log.levels.ERROR)
        return
      end
      use_rust('built', false)
    end)
  )
end

return {
  'saghen/blink.cmp',
  version = '1.*', -- release tags: needed for prebuilt fuzzy matcher downloads
  event = 'InsertEnter',
  -- After an install or update, rebuild the Rust matcher only on a machine
  -- that built it from source (:BlinkBuildFuzzy); elsewhere do nothing.
  build = function(plugin)
    if rust_matcher_origin(plugin.dir) == 'source' and vim.fn.executable('cargo') == 1 then
      local out = cargo_build(plugin.dir):wait()
      if out.code ~= 0 then
        error('cargo build --release failed:\n' .. (out.stderr or ''))
      end
    end
  end,
  dependencies = {
    {
      'L3MON4D3/LuaSnip', -- snippets engine
      version = '*',
      build = 'make install_jsregexp',
      cond = vim.fn.executable('make') == 1,
      dependencies = {
        'rafamadriz/friendly-snippets',
      },
      config = function()
        require('luasnip.loaders.from_vscode').lazy_load()
      end,
    },
  },
  opts = function()
    local rust = rust_matcher()
    return {
      keymap = {
        preset = 'none',
        ['<C-n>'] = { 'select_next', 'fallback' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
        ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<C-y>'] = { 'select_and_accept', 'fallback' },
        ['<C-Space>'] = { 'show', 'fallback' },
        -- Accept only an item you've moved to; otherwise a newline
        ['<CR>'] = { 'accept', 'fallback' },
        ['<C-l>'] = { expand_snippet, 'snippet_forward', 'fallback' },
        ['<C-h>'] = { 'snippet_backward', 'fallback' },
        ['<Tab>'] = { 'select_next', expand_snippet, 'snippet_forward', show_after_word, 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = true } },
        accept = { auto_brackets = { enabled = false } },
        menu = {
          border = 'none',
          draw = {
            columns = { { 'source_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
            components = {
              source_icon = {
                text = function(ctx)
                  return source_icons[ctx.source_id] or ' '
                end,
                highlight = 'BlinkCmpSource',
              },
            },
          },
        },
        documentation = { auto_show = true, window = { border = 'rounded' } },
      },
      signature = { enabled = true, window = { border = 'rounded' } },
      snippets = { preset = 'luasnip' },
      sources = {
        default = { 'lsp', 'snippets', 'path', 'buffer' },
        per_filetype = {
          markdown = { 'path', 'buffer' },
          gitcommit = { 'path', 'buffer' },
        },
        providers = {
          -- Buffer words and paths only when LSP and snippets have nothing
          lsp = { fallbacks = { 'path', 'buffer' } },
          snippets = { min_keyword_length = 2, fallbacks = { 'path', 'buffer' } },
          buffer = { min_keyword_length = 5, max_items = 10 },
        },
      },
      cmdline = { enabled = false },
      fuzzy = {
        -- Lua unless this machine has the Rust matcher, and never
        -- downloaded on a machine that hasn't opted in:
        --  :BlinkInstallFuzzy - blink checks the download on start and
        --    fetches the matching one after blink updates (it only loads a
        --    downloaded library when downloads are on)
        --  :BlinkBuildFuzzy - built with cargo, rebuilt by the build hook
        --    after updates; downloads stay off so it's never replaced
        -- Either way, falls back to Lua without a warning.
        implementation = rust and 'prefer_rust' or 'lua',
        prebuilt_binaries = { download = rust == 'download' },
      },
    }
  end,
  config = function(_, opts)
    require('blink.cmp').setup(opts)
    vim.api.nvim_create_user_command('BlinkInstallFuzzy', install_fuzzy, {
      desc = 'Download the prebuilt blink.cmp Rust fuzzy matcher',
    })
    vim.api.nvim_create_user_command('BlinkBuildFuzzy', build_fuzzy, {
      desc = 'Build the blink.cmp Rust fuzzy matcher from source with cargo',
    })
  end,
}
