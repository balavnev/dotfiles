require('catppuccin').setup {
  flavour = 'auto',
  transparent_background = true,
  background = {
    light = 'latte',
    dark = 'mocha',
  },
  float = {
    transparent = true,
    solid = false,
  },
  auto_integrations = true,
}

vim.cmd.colorscheme 'catppuccin'
