-- [[ Basic Keymaps ]]
--  See :help vim.keymap.set()

-- Clear highlights on search when pressing <Esc> in normal mode
--  See :help hlsearch
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Toggle Neovim's built-in undotree (:Undotree)
vim.keymap.set('n', '<leader>u', function()
  require('undotree').open()
end, { desc = 'Toggle [U]ndotree' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-><C-n>, which
-- is not what someone will guess without a bit more experience.

-- NOTE: This won't work in all terminal emulators/tmux/etc
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

--  See :help wincmd for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
-- NOTE: <C-l> shadows Neovim 0.13's default multi-cursor clear (:help multicursor).
-- Use <leader>mc below to clear multi-cursors / redraw.
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<leader>mc', '<C-l>', { remap = false, desc = 'Clear [M]ulti-[C]ursors / redraw' })
