-- capabilities.lua

local M = {}

function M.create()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  capabilities.textDocument.completion.completionItem.snippetSupport = true

  -- blink.cmp supports additional completion capabilities
  local has_blink, blink = pcall(require, 'blink.cmp')
  if has_blink then
    capabilities = blink.get_lsp_capabilities(capabilities)
  end

  return capabilities
end

return M
