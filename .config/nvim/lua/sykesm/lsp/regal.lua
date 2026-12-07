-- regal.lua - the Rego language server, set up here rather than by mason
-- so a local build in ~/projects/regal takes precedence.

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

function M.setup()
  local path = M.regal_path() -- Only configure regal if it's available.
  if not path then
    return
  end

  local function rego_file(name)
    return name:match('%.rego$') ~= nil
  end

  -- Markers are in priority order: the nearest .regal wins over a closer
  -- directory that only holds .rego files.
  vim.lsp.config('regal', {
    cmd = { path, 'language-server' },
    root_dir = function(bufnr, on_dir)
      on_dir(vim.fs.root(bufnr, { '.regal', '.oparoot', '.manifest', rego_file }) or vim.fs.root(bufnr, '.git'))
    end,
  })
  vim.lsp.enable('regal')
end

return M
