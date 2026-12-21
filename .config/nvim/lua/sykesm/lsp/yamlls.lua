-- yamlls.lua - YAML language server configuration

--- Schemas for well-known files from SchemaStore.nvim, plus Kubernetes
--- manifests under deploy/.
---@return table<string, string|string[]>
local function schemas()
  local yaml_schemas = require('schemastore').yaml.schemas({
    -- Catalog schemas whose broad directory globs misfire on unrelated YAML,
    -- e.g. **/policies/**/*.yaml in OPA repositories.
    ignore = {
      'Aerleon Network & Service Definitions',
      'Aerleon Policy',
      'AutoAPICase',
      'RKE Cluster Configuration YAML',
    },
  })
  -- The kubernetes keyword is yaml-language-server's built-in schema, the
  -- same one helm_ls uses for chart templates.
  yaml_schemas.kubernetes = 'deploy/**/*.yaml'
  return yaml_schemas
end

---@type ServerLSPConfig
return {
  format_on_save = false,
  -- The catalog is built when yamlls starts, not when the LSP config loads
  -- on the first file of any type.
  before_init = function(_, config)
    config.settings.yaml.schemas = schemas()
  end,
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
      -- schemas: set in before_init
      -- Off so yamlls doesn't fetch the catalog itself; the plugin has it.
      schemaStore = {
        enable = false,
        url = '',
      },
      validate = true,
    },
  },
}
