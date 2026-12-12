return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "auto", -- will be overridden by background-based logic below
      background = {
        light = "latte",
        dark = "frappe",
      },
    },
  },
  -- Tell LazyVim to use catppuccin as the colorscheme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin",
    },
  },
}
