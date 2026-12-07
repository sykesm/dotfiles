-- diagnostics.lua

local M = {}

local setup_done = false

function M.setup()
  if setup_done then
    return
  end
  setup_done = true

  vim.diagnostic.config({
    float = {
      header = '',
      border = 'rounded',
      source = true,
    },
    severity_sort = true,
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = '',
        [vim.diagnostic.severity.WARN] = '',
        [vim.diagnostic.severity.INFO] = '',
        [vim.diagnostic.severity.HINT] = '',
      },
    },
  })

  vim.keymap.set('n', '<leader>tt', function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
  end, { desc = '[T]oggle diagnostics' })
end

return M
