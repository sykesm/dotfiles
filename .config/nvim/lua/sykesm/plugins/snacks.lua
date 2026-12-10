-- snacks.lua - snacks.nvim, used only for its picker
--
-- Replaces telescope; keys and layout are tuned to match it. Colours come
-- from the colour scheme (nightfly styles the picker).

local function pick(source, opts)
  return function()
    Snacks.picker[source](opts)
  end
end

-- Telescope's horizontal layout: results above the prompt, preview right.
local telescope_horizontal = {
  reverse = true,
  layout = {
    box = 'horizontal',
    backdrop = false,
    width = 0.9,
    height = 0.9,
    border = 'none',
    {
      box = 'vertical',
      { win = 'list', title = ' Results ', title_pos = 'center', border = 'rounded' },
      { win = 'input', height = 1, border = 'rounded', title = '{title} {live} {flags}', title_pos = 'center' },
    },
    { win = 'preview', title = '{preview}', width = 0.65, border = 'rounded', title_pos = 'center' },
  },
}

-- Telescope's vertical layout: preview, then results, then the prompt.
local telescope_vertical = {
  reverse = true,
  layout = {
    box = 'vertical',
    backdrop = false,
    width = 0.9,
    height = 0.9,
    border = 'none',
    { win = 'preview', title = '{preview}', height = 0.5, border = 'rounded', title_pos = 'center' },
    { win = 'list', title = ' Results ', title_pos = 'center', border = 'rounded' },
    { win = 'input', height = 1, border = 'rounded', title = '{title} {live} {flags}', title_pos = 'center' },
  },
}

return {
  'folke/snacks.nvim',
  lazy = false, -- snacks loads its modules on first use
  priority = 1000,
  -- Same keys as the telescope spec
  keys = {
    { '<leader>?', pick('recent'), desc = '[?] Find recently opened files' },
    { '<leader><space>', pick('buffers'), desc = '[ ] Find existing buffers' },
    { '<leader>/', pick('lines'), desc = '[/] Fuzzy search in current buffer' },
    { '<C-p>', pick('files'), desc = 'Ctrl-P' },
    { '<leader>sf', pick('files'), desc = '[S]earch [F]iles' },
    { '<leader>sh', pick('help'), desc = '[S]earch [H]elp' },
    { '<leader>sw', pick('grep_word'), desc = '[S]earch current [W]ord', mode = { 'n', 'x' } },
    { '<leader>sg', pick('grep'), desc = '[S]earch by [G]rep' },
    { '<leader>sd', pick('diagnostics'), desc = '[S]earch [D]iagnostics' },
  },
  opts = {
    -- Every other snacks module is off unless enabled.
    picker = {
      enabled = true,
      ui_select = true, -- vim.ui.select (code actions etc.) uses the picker
      prompt = '> ',
      layouts = {
        telescope_horizontal = telescope_horizontal,
        telescope_vertical = telescope_vertical,
      },
      layout = {
        -- Flip to vertical below 150 columns, as telescope's flex layout did
        preset = function()
          return vim.o.columns >= 150 and 'telescope_horizontal' or 'telescope_vertical'
        end,
      },
      sources = {
        -- vim.ui.select (code actions etc.): rounded like the other pickers
        -- rather than the global 'winborder'
        select = { layout = { preset = 'select', layout = { border = 'rounded' } } },
      },
      win = {
        -- telescope's selection_caret: '> ' in front of the current result, in
        -- nightfly's TelescopeSelectionCaret colour (watermelon).
        -- statuscolumn is evaluated in the list window, so line('.') is its
        -- cursor; &cursorline is off when the list is empty; v:virtnum skips
        -- wrapped continuation lines.
        list = {
          wo = {
            statuscolumn = "%#NightflyWatermelon#%{&cursorline && v:lnum == line('.') && v:virtnum == 0 ? '> ' : '  '}",
          },
        },
        input = {
          keys = {
            -- Vim's own insert-mode keys, as in telescope: <C-u> clears the prompt
            ['<c-u>'] = false,
            ['<c-d>'] = false,
            -- Shell-style start and end of the prompt
            ['<c-a>'] = { '<Home>', mode = { 'i' }, expr = true, desc = 'start of line' },
            ['<c-e>'] = { '<End>', mode = { 'i' }, expr = true, desc = 'end of line' },
            -- telescope's horizontal split key (snacks uses <C-s>, still mapped)
            ['<c-x>'] = { 'edit_split', mode = { 'i', 'n' } },
          },
        },
      },
    },
  },
  config = function(_, opts)
    require('snacks').setup(opts)

    -- :Pick lists the pickers (like :Telescope); :Pick {source} opens one.
    vim.api.nvim_create_user_command('Pick', function(cmd)
      if cmd.args == '' then
        Snacks.picker()
      else
        Snacks.picker.pick(cmd.args)
      end
    end, {
      nargs = '?',
      desc = 'Snacks picker',
      complete = function(arglead)
        local sources = vim.tbl_keys(Snacks.picker.config.get().sources)
        table.sort(sources)
        return vim.tbl_filter(function(s)
          return vim.startswith(s, arglead)
        end, sources)
      end,
    })
  end,
}
