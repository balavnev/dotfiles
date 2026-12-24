-- [[ Basic Autocommands ]]
--  See :help lua-guide-autocommands

-- Highlight when yanking or putting text
--  See :help vim.hl.hl_op()
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight when yanking or putting text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-op', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Native LSP hover/signature-help floats (vim.lsp.util.open_floating_preview)
-- never set 'filetype', so ftplugin/markdown.lua's conceallevel never applies
-- to them, and raw markdown ('\_', '[text](url)', etc.) leaks through.
-- blink.cmp's own doc/signature windows already force conceallevel = 2, so we
-- mirror that here for consistency across every LSP float.
local open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  local bufnr, winnr = open_floating_preview(contents, syntax, opts, ...)
  vim.wo[winnr].conceallevel = 2
  vim.wo[winnr].concealcursor = 'n'
  return bufnr, winnr
end

vim.api.nvim_create_autocmd('FocusGained', {
  group = vim.api.nvim_create_augroup('macos-appearance', { clear = true }),
  callback = function()
    -- macOS command to check if dark mode is on (async so FocusGained never blocks)
    vim.system({ 'defaults', 'read', '-g', 'AppleInterfaceStyle' }, { text = true }, function(obj)
      local target = (obj.stdout or ''):find 'Dark' and 'dark' or 'light'
      vim.schedule(function()
        if vim.o.background ~= target then
          vim.o.background = target
        end
      end)
    end)
  end,
})
