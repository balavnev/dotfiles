-- [[ Configure Treesitter ]] See :help nvim-treesitter
-- nvim-treesitter (main branch) only handles parser installation/queries;
-- highlighting and indentation are enabled via Neovim's built-in FileType hook.
local ts = require 'nvim-treesitter'

ts.setup()
ts.install {
  'bash',
  'c',
  'diff',
  'go',
  'html',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'rust',
  'vim',
  'vimdoc',
}

local highlight_disable = { csv = true }
local indent_disable = {
  ruby = true,
  -- Treesitter's Lua indent returns wrong values in some contexts (e.g. 'o'
  -- on a new line), so fall back to Neovim's built-in Lua indentation.
  lua = true,
}

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
  callback = function(event)
    local ft = vim.bo[event.buf].filetype

    if not highlight_disable[ft] then
      pcall(vim.treesitter.start, event.buf)
    end

    -- Preserve vim regex highlighting for languages that depend on it for indent rules.
    if ft == 'ruby' then
      vim.bo[event.buf].syntax = 'on'
    end

    if not indent_disable[ft] and vim.treesitter.highlighter.active[event.buf] then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
