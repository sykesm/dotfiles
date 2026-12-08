-- regal.lua - the Rego language server. Not installed by mason, so a local
-- build in ~/projects/regal takes precedence over the one on the path.

local M = {}

function M.regal_path()
  -- Look for a custom build before falling back to a version that's
  -- on the path.
  local custom_paths = {
    vim.fn.expand('~/projects/regal/regal'),
    'regal',
  }

  for _, cp in ipairs(custom_paths) do
    if vim.fn.executable(cp) ~= 0 then
      return cp
    end
  end

  return nil
end

local function rego_file(name)
  return name:match('%.rego$') ~= nil
end

-- Without a regal binary the server doesn't start; Neovim only logs it.
---@type ServerLSPConfig
M.config = {
  ensure_installed = false,
  cmd = { M.regal_path() or 'regal', 'language-server' },
  -- Markers are in priority order: the nearest .regal wins over a closer
  -- directory that only holds .rego files.
  root_dir = function(bufnr, on_dir)
    on_dir(vim.fs.root(bufnr, { '.regal', '.oparoot', '.manifest', rego_file }) or vim.fs.root(bufnr, '.git'))
  end,
}

return M
