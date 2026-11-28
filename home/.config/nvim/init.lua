-- Leader must be set before any <leader> mappings or plugins load
vim.g.mapleader = ","
vim.g.maplocalleader = ","

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load configuration modules
require("config.options")
require("config.keymaps")

-- Setup plugins
require("lazy").setup("config.plugins", {
  install = {
    missing = true,
  },
  checker = {
    enabled = false,
  },
  change_detection = {
    notify = false,
  },
})
