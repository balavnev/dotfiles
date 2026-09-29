-- [[ Basic Autocommands ]]
--  See :help lua-guide-autocommands

-- Highlight when yanking (copying) text
--  Try it with yap in normal mode
--  See :help vim.hl.on_yank()
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd('FocusGained', {
  callback = function()
    -- macOS command to check if dark mode is on
    local handle = io.popen 'defaults read -g AppleInterfaceStyle 2>/dev/null'
    local result = handle:read '*a'
    handle:close()

    if result:find 'Dark' then
      vim.o.background = 'dark'
    else
      vim.o.background = 'light'
    end
    vim.cmd 'colorscheme catppuccin'
  end,
})
