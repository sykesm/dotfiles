-- filetypes.lua

-- A job or catalogued procedure: comment statements, then //name JOB or PROC.
local function jcl_content(_, bufnr)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 10, false)) do
    if not line:match('^//%*') then
      local op = line:match('^//[%u$#@][%u%d$#@]* +(%u+)%f[%W]')
      return (op == 'JOB' or op == 'PROC') and 'jcl' or nil
    end
  end
end

vim.filetype.add({
  extension = {
    CBL = 'cobol',
    CPY = 'cobol',
    jcl = 'jcl',
    JCL = 'jcl',
    tf = 'terraform', -- Neovim picks tf (TinyFugue) for empty files
  },
  pattern = {
    -- Neovim already detects Dockerfile, Dockerfile.*, Jenkinsfile, go.mod,
    -- go.sum and *.md; these are the variants it doesn't.
    ['Dockerfile%-.*'] = 'dockerfile',
    ['[Jj]enkins.*file'] = 'groovy',
    ['.*[Jj]enkinsfile.*'] = 'groovy',

    ['.*/COBOL/[^.]+'] = 'cobol',
    ['.*/JCL/[^.]+'] = 'jcl',
    ['.*/PROC/[^.]+'] = 'jcl',
    ['.*/ASSEMBLER/[^.]+'] = 'asm',
    ['.*/Assembler/[^.]+'] = 'asm',
    ['.*'] = { jcl_content, { priority = -math.huge } },
  },
})
