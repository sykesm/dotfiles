-- conform.lua - formatters by filetype, falling back to LSP formatting

-- Installed with mason when missing.
local mason_formatters = { 'stylua' }

local function ensure_installed()
  local registry = require('mason-registry')
  registry.refresh(function()
    for _, name in ipairs(mason_formatters) do
      local pkg = registry.get_package(name)
      if not pkg:is_installed() and not pkg:is_installing() then
        pkg:install()
      end
    end
  end)
end

--- Format on save, using only the LSP clients whose server config allows it
--- (see format_on_save in sykesm.lsp.servers).
local function format_on_save(bufnr)
  local on_save = require('sykesm.lsp.format').on_save
  return {
    timeout_ms = 3000,
    filter = function(client)
      return on_save(client, bufnr)
    end,
  }
end

return {
  'stevearc/conform.nvim',
  dependencies = { 'mason-org/mason.nvim' },
  event = 'BufWritePre',
  cmd = 'ConformInfo',
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format()
      end,
      mode = { 'n', 'v' },
      desc = '[F]ormat',
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { 'stylua' },
      -- Prettier from the project's node_modules understands @if/@for; the
      -- HTML server's formatter flattens them, so never fall back to it.
      htmlangular = { 'prettier', lsp_format = 'never' },
    },
    default_format_opts = {
      lsp_format = 'fallback',
    },
    format_on_save = format_on_save,
  },
  config = function(_, opts)
    require('conform').setup(opts)
    ensure_installed()
  end,
}
