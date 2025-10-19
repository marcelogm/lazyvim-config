vim.g.mapleader = " "

local map = function(key, command, options)
  vim.keymap.set("n", key, command, options)
end

map("<A-left>", "<C-w>h", { desc = "Move to left window" })
map("<A-down>", "<C-w>j", { desc = "Move to down window" })
map("<A-up>", "<C-w>k", { desc = "Move to up window" })
map("<A-right>", "<C-w>l", { desc = "Move to right window" })
