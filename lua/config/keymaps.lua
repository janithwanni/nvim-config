-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("n", "<leader>e", require("oil").open_float, { desc = "Open Oil File Explorer" })
vim.keymap.set("n", "<leader>eq", require("oil").close, { desc = "Open Oil File Explorer" })

-- vim.keymap.set("n", "jj", "4j", { noremap = true, silent = true })
-- vim.keymap.set("n", "kk", "4k", { noremap = true, silent = true })
