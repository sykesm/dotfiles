-- yamlls.lua - YAML language server configuration

-- Schemas for well-known files from SchemaStore.nvim, plus Kubernetes
-- manifests under deploy/.
local schemas = require('schemastore').yaml.schemas({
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
schemas.kubernetes = 'deploy/**/*.yaml'

---@type ServerLSPConfig
return {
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
      schemas = schemas,
      -- Off so yamlls doesn't fetch the catalog itself; the plugin has it.
      schemaStore = {
        enable = false,
        url = '',
      },
      validate = true,
    },
  },
}
