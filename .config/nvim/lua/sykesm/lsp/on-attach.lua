-- Formatting (<leader>f and on save) is set up in sykesm.plugins.conform.

local lsp_doc_highlight_group = vim.api.nvim_create_augroup('LSPDocumentHighlight', {})

-- When the last client that highlights references leaves a buffer, remove
-- its highlights and the autocmds that request them.
vim.api.nvim_create_autocmd('LspDetach', {
  group = lsp_doc_highlight_group,
  callback = function(args)
    local others = vim
      .iter(vim.lsp.get_clients({ bufnr = args.buf, method = 'textDocument/documentHighlight' }))
      :any(function(c)
        return c.id ~= args.data.client_id
      end)
    if not others then
      vim.lsp.util.buf_clear_references(args.buf)
      vim.api.nvim_clear_autocmds({ group = lsp_doc_highlight_group, buffer = args.buf })
    end
  end,
})

--- Callback that is invoked when an LSP client is attached to a buffer.
---
--- @param client vim.lsp.Client
--- @param bufnr integer
local function on_attach(client, bufnr)
  local keymap = function(mode, keys, func, desc, opts)
    if desc then
      desc = 'LSP: ' .. desc
    end
    vim.keymap.set(mode, keys, func, vim.tbl_extend('force', { buffer = bufnr, desc = desc }, opts or {}))
  end

  -- List pickers from snacks, if available
  local snacks_ok, snacks = pcall(require, 'snacks')
  local pick = snacks_ok
      and {
        definitions = snacks.picker.lsp_definitions,
        references = snacks.picker.lsp_references,
        implementations = snacks.picker.lsp_implementations,
        type_definitions = snacks.picker.lsp_type_definitions,
        document_symbols = snacks.picker.lsp_symbols,
        workspace_symbols = snacks.picker.lsp_workspace_symbols,
      }
    or nil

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
  local lsp = pick
    or {
      definitions = vim.lsp.buf.definition,
      references = vim.lsp.buf.references,
      implementations = vim.lsp.buf.implementation,
      type_definitions = vim.lsp.buf.type_definition,
    }
  keymap('n', 'gd', lsp.definitions, '[G]oto [D]efinition')
  keymap('n', 'gr', lsp.references, '[G]oto [R]eferences', { nowait = true })
  keymap('n', 'gi', lsp.implementations, '[G]oto [I]mplementation')
  keymap('n', 'gy', lsp.type_definitions, '[G]oto T[y]pe Definition')
  if pick then
    keymap('n', 'gO', pick.document_symbols, 'Document Symbols')
    keymap('n', '<leader>ws', pick.workspace_symbols, '[W]orkspace [S]ymbols')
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

  -- Code lenses are shown wherever the server provides them; Neovim keeps
  -- them up to date once enabled.
  if client:supports_method('textDocument/codeLens', bufnr) then
    vim.lsp.codelens.enable(true, { bufnr = bufnr })
  end

  -- Inlay hints are off unless a server's config turns them on (jdtls,
  -- go.nvim for gopls); this toggles them in the current buffer.
  if client:supports_method('textDocument/inlayHint', bufnr) then
    keymap('n', '<leader>th', function()
      local filter = { bufnr = bufnr }
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
    end, '[T]oggle Inlay [H]ints')
  end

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
