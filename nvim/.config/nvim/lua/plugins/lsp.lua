-- lazydev configures Lua LSP for your Neovim config, runtime and plugins
-- used for completion, annotations and signatures of Neovim apis
require('lazydev').setup {
  library = {
    -- Load luvit types when the vim.uv word is found
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
}

-- Useful status updates for LSP
require('fidget').setup {
  notification = {
    window = {
      winblend = 0,
    },
  },
}

-- Mason must be set up before mason-lspconfig and mason-tool-installer
require('mason').setup {
  ui = {
    border = 'rounded',
    backdrop = 100,
  },
}
require('mason-lspconfig').setup()

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    -- we create a function that lets us more easily define mappings specific
    -- for LSP related items. It sets the mode, buffer and description for us each time.
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
    end

    -- Note: grn (rename) and gra (code_action) use Neovim's built-in defaults.

    -- Find references for the word under your cursor.
    map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

    -- Jump to the implementation of the word under your cursor.
    --  Useful when your language has ways of declaring types without an actual implementation.
    map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

    -- Jump to the definition of the word under your cursor.
    --  This is where a variable was first declared, or where a function is defined, etc.
    --  To jump back, press <C-t>.
    map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

    -- WARN: This is not Goto Definition, this is Goto Declaration.
    --  For example, in C this would take you to the header.
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- Fuzzy find all the symbols in your current document.
    --  Symbols are things like variables, functions, types, etc.
    map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')

    -- Fuzzy find all the symbols in your current workspace.
    --  Similar to document symbols, except searches over your entire project.
    map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')

    -- Jump to the type of the word under your cursor.
    --  Useful when you're not sure what type a variable is and you want to see
    --  the definition of its *type*, not where it was *defined*.
    map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

    -- The following two autocommands are used to highlight references of the
    -- word under your cursor when your cursor rests there for a little while.
    --    See `:help CursorHold` for information about when this is executed
    --
    -- When you move your cursor, the highlights will be cleared (the second autocommand).
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buf = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buf = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buf = event2.buf }
        end,
      })
    end

    -- The following code creates a keymap to toggle inlay hints in your
    -- code, if the language server you are using supports them
    --
    -- This may be unwanted, since they displace some of your code
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
      end, '[T]oggle Inlay [H]ints')
    end

    -- Prefer LSP folding + highlighted foldtext when the server supports foldingRange
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_foldingRange, event.buf) then
      local win = vim.api.nvim_get_current_win()
      vim.wo[win][0].foldexpr = vim.lsp.foldexpr
      vim.wo[win][0].foldtext = vim.lsp.foldtext
    end
  end,
})

-- Diagnostic Config
-- See :help vim.diagnostic.Opts
vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = 'E', --'󰅚 ',
      [vim.diagnostic.severity.WARN] = 'W', --'󰀪 ',
      [vim.diagnostic.severity.INFO] = 'I', --'󰋽 ',
      [vim.diagnostic.severity.HINT] = 'H', --'󰌶 ',
    },
  } or {},
  virtual_text = false,
  virtual_lines = {
    current_line = true,
    overflow = 'wrap',
  },
}

vim.keymap.set('n', '<leader>td', function()
  local cfg = vim.diagnostic.config()
  local use_lines = not (cfg and cfg.virtual_lines)
  vim.diagnostic.config {
    virtual_lines = use_lines and { current_line = true, overflow = 'wrap' } or false,
    virtual_text = (not use_lines) and { source = 'if_many', spacing = 2, prefix = '!' } or false,
  }
end, { desc = '[T]oggle [D]iagnostic virtual lines / text' })

-- LSP servers and clients are able to communicate to each other what features they support.
--  By default, Neovim doesn't support everything that is in the LSP specification.
--  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
--  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.
local capabilities = require('blink.cmp').get_lsp_capabilities()

-- Enable the following language servers
--  Add any additional override configuration in the following tables. Available keys are:
--  - cmd (table): Override the default command used to start the server
--  - filetypes (table): Override the default list of associated filetypes for the server
--  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
--  - settings (table): Override the default settings passed when initializing the server.
--        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
local servers = {
  clangd = {
    cmd = {
      'clangd',
      '--enable-config',
    },
  },
  gopls = {
    settings = {
      gopls = {
        analyses = {
          unusedparams = true,
          shadow = true,
        },
        staticcheck = true,
      },
    },
  },
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        cargo = { allFeatures = true },
        check = {
          command = 'clippy',
          extraArgs = {
            '--',
            '-Wclippy::all',
            '-Wclippy::pedantic',
            '-Wclippy::nursery',
            '-Wclippy::cargo',
          },
        },
        diagnostics = {
          enable = true,
          experimental = { enable = true },
        },
        hover = {
          documentation = true,
        },
        procMacro = {
          enable = true,
        },
        rustc = {
          source = 'discover',
        },
      },
    },
  },
  -- basedpyright: type checking, hover/docs, go-to-def, etc. (like gopls/clangd)
  basedpyright = {
    settings = {
      basedpyright = {
        -- Opt out of things Ruff handles better
        disableOrganizeImports = true,
        analysis = {
          typeCheckingMode = 'standard',
          diagnosticMode = 'openFilesOnly',
          -- Ruff owns unused-import/variable diagnostics
          diagnosticSeverityOverrides = {
            reportUnusedImport = 'none',
            reportUnusedVariable = 'none',
          },
        },
      },
    },
  },
  -- ruff: fast linting + formatting (like clang-tidy alongside clangd)
  ruff = {
    on_attach = function(client, bufnr)
      -- basedpyright provides hover; avoid the two fighting over it
      client.server_capabilities.hoverProvider = false
    end,
  },
  lua_ls = {
    settings = {
      Lua = {
        completion = {
          callSnippet = 'Replace',
        },
        -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
        -- diagnostics = { disable = { 'missing-fields' } },
      },
    },
  },
}

-- Ensure the servers and tools above are installed
-- To check the current status of installed tools and/or manually install
-- other tools, you can run
--    :Mason
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua', -- Used to format Lua code
  'goimports',
  'gofumpt',
  'clang-format',
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }
vim.lsp.config('*', { capabilities = capabilities })
for server_name, server_config in pairs(servers) do
  vim.lsp.config(server_name, server_config)
  vim.lsp.enable(server_name)
end
