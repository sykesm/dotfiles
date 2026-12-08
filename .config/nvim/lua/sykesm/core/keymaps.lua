-- keymaps.lua

-- space clears search string highlighting
vim.keymap.set('n', '<space>', '<cmd>nohlsearch<cr><space>', { silent = true })

-- shrug ¯\_(ツ)_/¯ - ctrl-o<leader>S while in insert mode
vim.keymap.set('n', '<leader>S', 'i¯\\_(ツ)_/¯<esc>')

-- <control>-{hjkl} to change active window
vim.keymap.set('n', '<c-h>', '<c-w>h', { silent = true })
vim.keymap.set('n', '<c-j>', '<c-w>j', { silent = true })
vim.keymap.set('n', '<c-k>', '<c-w>k', { silent = true })
vim.keymap.set('n', '<c-l>', '<c-w>l', { silent = true })

-- close all but the current window
vim.keymap.set('n', '<leader>o', '<cmd>only<cr>')

-- macOS dictionary
if vim.fn.has('macunix') == 1 then
  vim.keymap.set('n', '<leader>D', function()
    vim.ui.open('dict://' .. vim.fn.expand('<cword>'))
  end, { desc = 'Look up word in Dictionary' })
end

-- Terminal settings
-- switch to normal mode with a double esc; a single esc reaches the program
vim.keymap.set('t', '<esc><esc>', '<c-\\><c-n>')

-- mappings to move out from terminal to other views
vim.keymap.set('t', '<m-h>', '<c-\\><c-n><c-w>h')
vim.keymap.set('t', '<m-j>', '<c-\\><c-n><c-w>j')
vim.keymap.set('t', '<m-k>', '<c-\\><c-n><c-w>k')
vim.keymap.set('t', '<m-l>', '<c-\\><c-n><c-w>l')
