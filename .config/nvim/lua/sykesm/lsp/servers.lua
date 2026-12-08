-- servers.lua - LSP server configurations

--- Extended LSP server configuration
--- @class ServerLSPConfig : vim.lsp.Config
---
--- Flag that can be set to opt-out of automatic install and setup
--- @field ensure_installed? boolean
---
--- False to format on request only, not on save; or a function of the
--- buffer number that decides per buffer
--- @field format_on_save? boolean|fun(bufnr: integer): boolean

--- @type table<string, [ServerLSPConfig]|fun(lspconfig.Config)|boolean>
-- yamlls schemas: well-known files from SchemaStore.nvim, plus Kubernetes
-- manifests under deploy/.
local yaml_schemas = require('schemastore').yaml.schemas({
  -- Catalog schemas whose broad directory globs misfire on unrelated YAML,
  -- e.g. **/policies/**/*.yaml in OPA repositories.
  ignore = {
    'Aerleon Network & Service Definitions',
    'Aerleon Policy',
    'AutoAPICase',
  },
})
-- The kubernetes keyword is yaml-language-server's built-in schema, the
-- same one helm_ls uses for chart templates.
yaml_schemas.kubernetes = 'deploy/**/*.yaml'

local server_configs = {
  angularls = {},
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
        buildFlags = { '-tags=unit,integration' }, -- example: { '-tags=unit' }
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
  jdtls = false, -- Install, but don't enable
  lua_ls = {
    settings = {
      Lua = {
        format = { enable = false },
        telemetry = { enable = false },
        workspace = { checkThirdParty = false },
      },
    },
  },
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
  ts_ls = function(_)
    -- Empty function used to ensure that the typescript server is
    -- installed but the setup is done by typescript-tools.
  end,
  vimls = {},
  yamlls = {
    format_on_save = false,
    settings = {
      redhat = {
        telemetry = { enabled = false },
      },
      yaml = {
        completion = true,
        format = {
          enable = true,
          bracketSpacing = true,
          printWidth = 120,
          proseWrap = 'preserve', -- preserve, never, always
          singleQuote = false,
        },
        hover = true,
        schemas = yaml_schemas,
        -- Off so yamlls doesn't fetch the catalog itself; the plugin has it.
        schemaStore = {
          enable = false,
          url = '',
        },
        validate = true,
      },
    },
  },
}

return server_configs
