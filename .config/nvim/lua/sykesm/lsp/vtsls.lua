-- vtsls.lua - TypeScript and JavaScript language server configuration

--- Jump to the JavaScript implementation of the symbol under the cursor
--- rather than its .d.ts declaration. Several results go to the quickfix
--- list.
---@param client vim.lsp.Client
local function goto_source_definition(client)
  local win = vim.api.nvim_get_current_win()
  local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
  client:exec_cmd({
    title = 'Go to source definition',
    command = 'typescript.goToSourceDefinition',
    arguments = { params.textDocument.uri, params.position },
  }, { bufnr = vim.api.nvim_get_current_buf() }, function(err, result)
    if err then
      vim.notify('Go to source definition: ' .. err.message, vim.log.levels.ERROR)
    elseif not result or vim.tbl_isempty(result) then
      vim.notify('No source definition found', vim.log.levels.INFO)
    elseif #result == 1 then
      vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
    else
      local items = vim.lsp.util.locations_to_items(result, client.offset_encoding)
      vim.fn.setqflist({}, ' ', { title = 'Source definitions', items = items })
      vim.cmd('botright copen')
    end
  end)
end

---@type ServerLSPConfig
return {
  settings = {
    -- {} rather than { } for empty braces, as typescript-tools did
    javascript = {
      format = { insertSpaceAfterOpeningAndBeforeClosingEmptyBraces = false },
    },
    typescript = {
      format = { insertSpaceAfterOpeningAndBeforeClosingEmptyBraces = false },
    },
  },
  -- Keys common to all servers are set in sykesm.lsp.on-attach.
  on_attach = function(client, bufnr)
    vim.keymap.set('n', '<leader>gs', function()
      goto_source_definition(client)
    end, { buffer = bufnr, desc = 'LSP: [G]oto [S]ource Definition' })
  end,
}
