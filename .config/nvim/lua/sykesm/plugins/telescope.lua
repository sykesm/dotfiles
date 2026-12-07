-- telescope.lua

local function oldfiles()
  require('telescope.builtin').oldfiles()
end

local function buffers()
  require('telescope.builtin').buffers()
end

local function fuzzy_find()
  local dd = require('telescope.themes').get_dropdown({
    winblend = 10,
    previewer = false,
  })
  require('telescope.builtin').current_buffer_fuzzy_find(dd)
end

local function find_files()
  require('telescope.builtin').find_files({
    hidden = false,
  })
end

local function help_tags()
  require('telescope.builtin').help_tags()
end

local function grep_string()
  require('telescope.builtin').grep_string()
end

local function live_grep()
  require('telescope.builtin').live_grep()
end

local function diagnostics()
  require('telescope.builtin').diagnostics()
end

local M = {
  'nvim-telescope/telescope.nvim',
  version = '*',
  cmd = 'Telescope',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope-ui-select.nvim',
    {
      'nvim-telescope/telescope-fzf-native.nvim',
      build = 'make',
      cond = vim.fn.executable('make') == 1,
    },
    { 'nvim-tree/nvim-web-devicons' },
  },
  init = function()
    -- Load telescope on the first vim.ui.select so ui-select handles it.
    local builtin = vim.ui.select
    local function stub(...)
      require('telescope')
      if vim.ui.select == stub then
        vim.ui.select = builtin
      end
      return vim.ui.select(...)
    end
    vim.ui.select = stub
  end,
  keys = {
    { '<leader>?', oldfiles, desc = '[?] Find recently opened files' },
    { '<leader><space>', buffers, desc = '[ ] Find existing buffers' },
    { '<leader>/', fuzzy_find, desc = '[/] Fuzzy search in current buffer]' },
    { '<C-p>', find_files, desc = 'Ctrl-P' },
    { '<leader>sf', find_files, desc = '[S]earch [F]iles' },
    { '<leader>sh', help_tags, desc = '[S]earch [H]elp' },
    { '<leader>sw', grep_string, desc = '[S]earch current [W]ord' },
    { '<leader>sg', live_grep, desc = '[S]earch by [G]rep' },
    { '<leader>sd', diagnostics, desc = '[S]earch [D]iagnostics' },
  },
}

function M.opts()
  local actions = require('telescope.actions')

  return {
    defaults = {
      mappings = {
        i = {
          ['<C-u>'] = false,
          ['<C-d>'] = false,
          ['<C-b>'] = actions.preview_scrolling_up,
          ['<C-f>'] = actions.preview_scrolling_down,
        },
      },
      vimgrep_arguments = {
        'ag',
        '--vimgrep',
      },
      prompt_prefix = '> ',
      selection_caret = '> ',
      entry_prefix = '  ',
      initial_mode = 'insert',
      selection_strategy = 'reset',
      sorting_strategy = 'descending',
      layout_strategy = 'flex',
      layout_config = {
        prompt_position = 'bottom',
        width = 0.90,
        flex = {
          flip_columns = 150,
          flip_lines = 24,
        },
        horizontal = {
          mirror = false,
          preview_cutoff = 90,
          preview_width = { 0.65, min = 20 },
        },
        vertical = {
          mirror = false,
          preview_cutoff = 20,
        },
      },
      file_ignore_patterns = {},
      dynamic_preview_title = true,
      path_display = {
        shorten = {
          len = 3,
          exclude = { -1 },
        },
        truncate = true,
      },
      winblend = 0,
      border = {},
      borderchars = { '─', '│', '─', '│', '╭', '╮', '╯', '╰' },
      color_devicons = true,
      use_less = true,
      set_env = { ['COLORTERM'] = 'truecolor' }, -- default = nil,
    },
    extensions = {
      ['ui-select'] = {
        require('telescope.themes').get_dropdown({}),
      },
    },
    pickers = {
      grep_string = { disable_coordinates = true },
      live_grep = { disable_coordinates = true },

      lsp_references = { fname_width = 40 },
      lsp_document_symbols = { fname_width = 40 },
      lsp_dynamic_workspace_symbols = { fname_width = 40 },
    },
  }
end

function M.config(_, opts)
  local telescope = require('telescope')
  -- Extensions read their config when loaded, so load them after setup.
  telescope.setup(opts)
  telescope.load_extension('ui-select')
  pcall(telescope.load_extension, 'fzf') -- absent when make is missing
end

return M
