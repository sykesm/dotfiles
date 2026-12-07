-- highlight.lua
--
-- Highlight overrides, reapplied whenever a color scheme loads (which
-- clears them).

local function apply()
  -- Use curly underline for spelling
  vim.cmd([[highlight SpellBad term=underline cterm=undercurl gui=undercurl guifg=NONE guibg=NONE guisp=Red]])

  -- LSP document highlights, unless the color scheme defines them
  vim.api.nvim_set_hl(0, 'LspReferenceText', { default = true, link = 'Visual' })
  vim.api.nvim_set_hl(0, 'LspReferenceRead', { default = true, link = 'Visual' })
  vim.api.nvim_set_hl(0, 'LspReferenceWrite', { default = true, link = 'Visual' })
end

vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('HighlightOverrides', { clear = true }),
  callback = apply,
})
apply()
