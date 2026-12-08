-- mason-lspconfig.lua

local M = {
  'mason-org/mason-lspconfig.nvim', -- mason extensions for LSPs
  dependencies = { 'mason-org/mason.nvim' },
  lazy = true,
}

function M.config()
  local servers = require('sykesm.lsp.servers')
  local mason_lspconfig = require('mason-lspconfig')

  -- Everything except servers marked ensure_installed = false (e.g. regal)
  local ensure_installed = {}
  for name, config in pairs(servers) do
    if config.ensure_installed ~= false then
      table.insert(ensure_installed, name)
    end
  end

  mason_lspconfig.setup({
    automatic_enable = {
      exclude = {
        'jdtls', -- started by nvim-jdtls (sykesm.plugins.nvim-jdtls)
      },
    },
    ensure_installed = ensure_installed,
  })
end

return M
