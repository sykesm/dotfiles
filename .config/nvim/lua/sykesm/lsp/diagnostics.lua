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
    -- Neovim's ]d and [d open the float at the diagnostic they jump to
    jump = {
      on_jump = function(diagnostic, bufnr)
        if diagnostic then
          vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
        end
      end,
    },
    severity_sort = true,
    -- Only on the cursor's line, when diagnostics change or the cursor rests
    -- there ('updatetime'), with the most severe message; <leader>e shows
    -- them all in full
    virtual_text = {
      current_line = true,
    },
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
