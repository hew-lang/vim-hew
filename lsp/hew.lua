-- Language server set-up for Neovim 0.11 and later.
-- Turn it on with `vim.lsp.enable('hew')`.
return {
  cmd = { 'hew', 'lsp' },
  filetypes = { 'hew' },
  root_markers = { 'hew.toml', '.git' },
}
