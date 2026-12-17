-- servers.lua - LSP server configurations

--- Extended LSP server configuration
--- @class ServerLSPConfig : vim.lsp.Config
---
--- False for a server that mason doesn't install; it's enabled directly
--- @field ensure_installed? boolean
---
--- False to format on request only, not on save; or a function of the
--- buffer number that decides per buffer
--- @field format_on_save? boolean|fun(bufnr: integer): boolean

--- @type table<string, ServerLSPConfig>
local server_configs = {
  angularls = {
    -- Only in Angular workspaces (angular.json or nx.json); otherwise it
    -- attaches to every TypeScript file and returns empty results.
    workspace_required = true,
  },
  bashls = {
    settings = {
      shfmt = { path = '' }, -- disable formatting
    },
  },
  cssls = {},
  dockerls = {},
  emmet_language_server = {
    filetypes = {
      'css',
      'html',
      'htmlangular', -- Angular component templates (*.component.html)
      'less',
      'sass',
      'scss',
      'svelte',
      'typescript',
    },
  },
  gopls = {
    cmd = { 'gopls', '-remote=auto' }, -- share the gopls instance if there is one already
    filetypes = {
      'go',
      'gomod',
      'gosum',
      'gotmpl',
      'gohtmltmpl',
      'gotexttmpl',
    },
    settings = {
      gopls = {
        -- https://github.com/golang/tools/blob/master/gopls/doc/analyzers.md
        analyses = {
          fieldalignment = false,
          nilness = true,
          shadow = false,
          unusedparams = true,
          S1016 = false, -- https://staticcheck.dev/docs/checks/#S1016
          ST1000 = false, -- https://staticcheck.dev/docs/checks/#ST1000
        },
        buildFlags = { '-tags=unit,integration' },
        codelenses = {
          gc_details = false, -- Show a code lens toggling the display of gc's choices.
          generate = true, -- show the `go generate` lens.
          test = true,
          tidy = true,
        },
        completeUnimported = true,
        completeFunctionCalls = false, -- prevent paren insertion on completion
        directoryFilters = {
          '-**/node_modules',
        },
        gofumpt = true,
        hints = {
          constantValues = true,
        },
        staticcheck = true, -- experimental
        templateExtensions = {
          '.gotexttmpl',
          '.gohtmltmpl',
        },
        usePlaceholders = true,
        vulncheck = 'Imports',
        -- ['local'] = "",
      },
    },
  },
  helm_ls = {}, -- chart templates; runs yaml-language-server itself
  html = {
    filetypes = { 'html', 'htmlangular' },
    -- The HTML formatter flattens Angular @if/@for blocks.
    format_on_save = function(bufnr)
      return vim.bo[bufnr].filetype ~= 'htmlangular'
    end,
  },
  jdtls = {}, -- installed only; nvim-jdtls starts it (excluded in mason-lspconfig)
  lua_ls = {
    settings = {
      Lua = {
        -- Disabled because nvim-lspconfig turns on "N references" lenses
        codeLens = { enable = false },
        format = { enable = false },
        telemetry = { enable = false },
        workspace = { checkThirdParty = false },
      },
    },
  },
  regal = require('sykesm.lsp.regal').config,
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        diagnostics = {
          disabled = { 'unresolved-import' },
        },
        lens = {
          enable = false,
        },
      },
    },
  },
  tailwindcss = {},
  tofu_ls = {},
  vimls = {},
  vtsls = require('sykesm.lsp.vtsls'),
  yamlls = require('sykesm.lsp.yamlls'),
}

return server_configs
