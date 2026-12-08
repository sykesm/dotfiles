-- format.lua - which LSP clients format a buffer on save

local M = {}

--- Whether client formats bufnr on save: format_on_save in the server
--- config is false to never do so, or a function to decide per buffer.
---@param client vim.lsp.Client
---@param bufnr integer
---@return boolean
function M.on_save(client, bufnr)
  local setting = client.config.format_on_save
  if type(setting) == 'function' then
    return setting(bufnr)
  end
  return setting ~= false
end

return M
