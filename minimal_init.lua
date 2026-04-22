-- nvim -u minimal_init.lua
vim.g.mapleader = ","
vim.opt.number = true
vim.opt.rtp:prepend(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h"))
require("github-permalinks").setup()
