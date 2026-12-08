-- aerial.lua - symbol outline sidebar from treesitter or LSP

-- aerial's default symbol kinds
local default_kinds = { 'Class', 'Constructor', 'Enum', 'Function', 'Interface', 'Module', 'Method', 'Struct' }

return {
  'stevearc/aerial.nvim',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  cmd = {
    'AerialOpen',
    'AerialClose',
    'AerialToggle',
  },
  keys = {
    -- ! leaves the cursor in the code window, as tagbar did
    { '<F8>', '<cmd>AerialToggle!<cr>', desc = 'Toggle outline (aerial)' },
  },
  opts = {
    backends = {
      ['_'] = { 'treesitter', 'lsp', 'markdown', 'asciidoc', 'man' }, -- aerial's default
      -- aerial's Go query only lists top-level declarations; gopls nests
      -- interface methods and struct fields. Treesitter until gopls starts.
      go = { 'lsp', 'treesitter' },
    },
    layout = {
      placement = 'edge', -- far side of the editor, like tagbar
    },
    show_guides = true,
    disable_max_lines = 25000, -- default 10000
    filter_kind = {
      ['_'] = default_kinds,
      go = vim.list_extend({ 'Field' }, default_kinds),
      -- regal reports a Package of Variables (rules), so show every kind
      rego = false,
    },
  },
}
