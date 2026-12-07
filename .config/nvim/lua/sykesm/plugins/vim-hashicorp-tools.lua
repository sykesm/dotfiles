-- vim-hashicorp-tools.lua

return {
  'hashivim/vim-hashicorp-tools',
  ft = 'terraform',
  cmd = {
    'Consul',
    'Nomad',
    'Otto',
    'Packer',
    'Terraform',
    'TerraformFmt',
    'Vagrant',
    'Vault',
  },
  init = function()
    vim.g.terraform_align = 1
    -- tofu_ls formats on save through the LSP; :TerraformFmt still works.
    vim.g.terraform_fmt_on_save = 0
  end,
}
