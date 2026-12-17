-- treesitter.lua

local ensure_installed = {
  'angular', -- htmlangular templates
  'bash',
  'c',
  -- 'comment', -- slows everything down
  'css',
  'diff',
  'dockerfile',
  'elixir',
  'glimmer',
  'go',
  'gomod',
  'gosum',
  'gowork',
  'graphql',
  'hcl',
  'helm',
  'html',
  'java',
  'javascript',
  'json',
  'kotlin',
  'lua',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'regex',
  'rego',
  'ruby',
  'rust',
  'sql',
  'terraform',
  'toml',
  'typescript',
  'vim',
  'vimdoc',
  'xml', -- pom.xml
  'yaml',
}

local function missing_parsers()
  local installed = require('nvim-treesitter.config').get_installed()
  return vim
    .iter(ensure_installed)
    :filter(function(p)
      return not vim.tbl_contains(installed, p)
    end)
    :totable()
end

--- Call callback once the tree-sitter CLI is available, installing it with
--- mason (which puts it on PATH) if needed.
---@param callback fun()
local function with_treesitter_cli(callback)
  if vim.fn.exepath('tree-sitter') ~= '' then
    return callback()
  end

  local pkg = require('mason-registry').get_package('tree-sitter-cli')
  if pkg:is_installed() then
    return callback()
  end
  pkg:install(
    nil,
    vim.schedule_wrap(function(success, _)
      if success then
        callback()
      else
        vim.notify('tree-sitter-cli could not be installed', vim.log.levels.WARN)
      end
    end)
  )
end

-- Install in the background, then start highlighting in buffers that were
-- opened while their parser was missing.
local function install_missing_parsers()
  local missing = missing_parsers()
  if #missing == 0 then
    return
  end
  with_treesitter_cli(function()
    require('nvim-treesitter').install(missing):await(vim.schedule_wrap(function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and not vim.treesitter.highlighter.active[buf] then
          local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
          pcall(vim.treesitter.start, buf, lang)
        end
      end
    end))
  end)
end

--- Map a treesitter textobject in operator-pending and visual modes.
local function select(lhs, query, desc)
  vim.keymap.set({ 'x', 'o' }, lhs, function()
    require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
  end, { desc = desc })
end

--- Map a motion to the next or previous treesitter textobject.
local function move(lhs, fn, query, desc)
  vim.keymap.set({ 'n', 'x', 'o' }, lhs, function()
    require('nvim-treesitter-textobjects.move')[fn](query, 'textobjects')
  end, { desc = desc })
end

local M = {
  {
    'nvim-treesitter/nvim-treesitter', -- AST based syntax highlighting and navigation
    branch = 'main',
    dependencies = { 'mason-org/mason.nvim' },
    event = { 'BufReadPost', 'BufNewFile', 'VeryLazy' },

    ---@param _ LazyPlugin
    build = function(_)
      require('nvim-treesitter').update({ summary = true })
    end,

    ---@param _ LazyPlugin
    ---@param opts TSConfig
    ---@diagnostic disable-next-line: unused-local
    config = function(_, opts)
      install_missing_parsers()

      local group = vim.api.nvim_create_augroup('TreesitterSetup', { clear = true })
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        desc = 'Enable Treesitter highlighting',
        pattern = '*',
        callback = function(args)
          local ft = vim.bo[args.buf].filetype
          local lang = vim.treesitter.language.get_lang(ft)
          pcall(vim.treesitter.start, args.buf, lang)
        end,
      })
      local ts = require('nvim-treesitter')
      ts.setup(opts)
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    event = { 'BufReadPost', 'BufNewFile', 'VeryLazy' },
    opts = {
      select = { lookahead = true },
      move = { set_jumps = true },
    },
    config = function(_, opts)
      require('nvim-treesitter-textobjects').setup(opts)

      select('af', '@function.outer', 'a function')
      select('if', '@function.inner', 'inner function')
      select('ac', '@class.outer', 'a class')
      select('ic', '@class.inner', 'inner class')
      select('aa', '@parameter.outer', 'a parameter')
      select('ia', '@parameter.inner', 'inner parameter')

      move(']m', 'goto_next_start', '@function.outer', 'Next function start')
      move('[m', 'goto_previous_start', '@function.outer', 'Previous function start')
      move(']M', 'goto_next_end', '@function.outer', 'Next function end')
      move('[M', 'goto_previous_end', '@function.outer', 'Previous function end')
    end,
  },
}

return M
