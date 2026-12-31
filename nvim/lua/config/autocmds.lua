-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here
vim.api.nvim_create_autocmd("FileType", {
  pattern = "mail",
  callback = function(args)
    vim.opt_local.textwidth = 72
    vim.opt_local.formatoptions:append("aw")

    vim.keymap.set("n", "<localleader>m", function()
      vim.opt_local.textwidth = 0
      vim.opt_local.formatoptions:remove("a")
      vim.opt_local.formatoptions:remove("w")
      vim.opt_local.wrap = true
      vim.opt_local.linebreak = true
      vim.notify("Mail : mode Markdown")
    end, { buffer = args.buf, desc = "Mode Markdown" })
  end,
})
