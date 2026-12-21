-- clipboard.lua

--- tmux 3.2 added load-buffer -w, which sends the buffer to the terminal
--- client's clipboard with OSC 52.
--- tmux puts its version in the environment of the shells it starts, which
--- saves running tmux -V on every start.
local function tmux_has_load_buffer_w()
  local version = vim.env.TERM_PROGRAM == 'tmux' and vim.env.TERM_PROGRAM_VERSION
    or vim.system({ 'tmux', '-V' }, { text = true }):wait().stdout
    or ''
  local major, minor = version:match('(%d+)%.(%d+)')
  major, minor = tonumber(major), tonumber(minor)
  return major ~= nil and (major > 3 or (major == 3 and minor >= 2))
end

-- Use tmux buffers for clipboard integration when running in tmux.
if vim.fn.empty(vim.env.TMUX) == 0 and vim.fn.executable('tmux') == 1 then
  local load_command = { 'tmux', 'load-buffer', '-' }
  if tmux_has_load_buffer_w() then
    load_command = { 'tmux', 'load-buffer', '-w', '-' }
  end
  vim.g.clipboard = {
    name = 'tmux-clipboard',
    copy = {
      ['+'] = load_command,
      ['*'] = load_command,
    },
    paste = {
      ['+'] = { 'tmux', 'save-buffer', '-' },
      ['*'] = { 'tmux', 'save-buffer', '-' },
    },
    cache_enabled = true,
  }
  return
end

-- Copy over SSH uses OSC 52. Pasting returns the last copy made here, since
-- asking the terminal for its clipboard hangs when the terminal refuses.
if vim.fn.empty(vim.env.SSH_TTY) == 0 then
  local osc52 = require('vim.ui.clipboard.osc52')
  local copied = {}

  local function copy(reg)
    local send = osc52.copy(reg)
    return function(lines, regtype)
      copied[reg] = { lines, regtype }
      send(lines)
    end
  end

  local function paste(reg)
    return function()
      return copied[reg] or { {}, 'v' }
    end
  end

  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = copy('+'),
      ['*'] = copy('*'),
    },
    paste = {
      ['+'] = paste('+'),
      ['*'] = paste('*'),
    },
  }
  return
end
