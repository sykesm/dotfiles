-- aerial.lua - symbol outline sidebar from treesitter or LSP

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
    layout = {
      placement = 'edge', -- far side of the editor, like tagbar
    },
    show_guides = true,
    disable_max_lines = 25000, -- default 10000
    filter_kind = {
      -- aerial's default kinds
      ['_'] = { 'Class', 'Constructor', 'Enum', 'Function', 'Interface', 'Module', 'Method', 'Struct' },
      -- regal reports a Package of Variables (rules), so show every kind
      rego = false,
    },
  },
}
