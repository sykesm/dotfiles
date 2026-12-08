-- Formatting (<leader>f and on save) is set up in sykesm.plugins.conform.

local lsp_doc_highlight_group = vim.api.nvim_create_augroup('LSPDocumentHighlight', {})

--- Callback that is invoked when an LSP client is attached to a buffer.
---
--- @param client vim.lsp.Client
--- @param bufnr integer
local function on_attach(client, bufnr)
  -- vim.api.nvim_buf_set_option(bufnr, 'omnifunc', 'v:lua.vim.lsp.omnifunc')

  local keymap = function(mode, keys, func, desc, opts)
    if desc then
      desc = 'LSP: ' .. desc
    end
    vim.keymap.set(mode, keys, func, vim.tbl_extend('force', { buffer = bufnr, desc = desc }, opts or {}))
  end

  local tsb_ok, tsb = pcall(require, 'telescope.builtin')
  if not tsb_ok then
    tsb = nil
  end

  -- Mappings.
  -- See `:help vim.lsp.*` for documentation on any of the below functions
  keymap('n', 'gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  keymap('n', 'K', vim.lsp.buf.hover, 'Hover Documentation')

  local vim_diag_jump = function(count)
    return function()
      vim.diagnostic.jump({ count = count, float = true })
    end
  end

  -- gr is nowait so it doesn't pause for the global grr/grn/gra/gri/grt
  -- defaults (:help lsp-defaults), which it hides in LSP buffers; rename,
  -- code action and implementation have their own keys below.
  local lsp = tsb
    or {
      lsp_definitions = vim.lsp.buf.definition,
      lsp_references = vim.lsp.buf.references,
      lsp_implementations = vim.lsp.buf.implementation,
      lsp_type_definitions = vim.lsp.buf.type_definition,
    }
  keymap('n', 'gd', lsp.lsp_definitions, '[G]oto [D]efinition')
  keymap('n', 'gr', lsp.lsp_references, '[G]oto [R]eferences', { nowait = true })
  keymap('n', 'gi', lsp.lsp_implementations, '[G]oto [I]mplementation')
  keymap('n', 'gy', lsp.lsp_type_definitions, '[G]oto T[y]pe Definition')
  if tsb then
    keymap('n', 'gO', tsb.lsp_document_symbols, 'Document Symbols')
    keymap('n', '<leader>ws', tsb.lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
  end

  keymap('n', '<leader>si', vim.lsp.buf.signature_help, '[S][i]gnature Help')
  keymap('n', '<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
  keymap('n', '<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  keymap('n', '<leader>cr', vim.lsp.codelens.run, '[C]odelens [R]un')
  keymap('n', '<leader>e', vim.diagnostic.open_float, '[E]rrors')
  keymap('n', '[d', vim_diag_jump(-1), 'Previous [D]iagnostic')
  keymap('n', ']d', vim_diag_jump(1), 'Next [D]iagnostic')
  keymap('n', '<leader>ll', vim.diagnostic.setloclist, 'Set [L]ocation [L]ist')
  keymap('n', '<leader>qf', vim.diagnostic.setqflist, 'Set [Q]uick [F]ix List')

  keymap('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
  keymap('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
  keymap('n', '<leader>wl', function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, '[W]orkspace [List] Folders')

  -- Set autocommands conditional on server_capabilities
  if client.server_capabilities.documentHighlightProvider then
    vim.api.nvim_clear_autocmds({ group = lsp_doc_highlight_group, buffer = bufnr })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      group = lsp_doc_highlight_group,
      buffer = bufnr,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      group = lsp_doc_highlight_group,
      buffer = bufnr,
      callback = vim.lsp.buf.clear_references,
    })
  end
end

return on_attach
