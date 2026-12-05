-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- Function to jump to next R code chunk

local function next_r_chunk()
  vim.fn.search("^```{r", "W")
end

-- Function to jump to previous R code chunk
local function prev_r_chunk()
  vim.fn.search("^```{r", "Wb")
end

-- Alternative: more explicit keybindings
vim.keymap.set("n", "<leader>rn", next_r_chunk, { desc = "Next R chunk" })
vim.keymap.set("n", "<leader>rp", prev_r_chunk, { desc = "Previous R chunk" })

vim.keymap.set("n", "<leader>e", require("oil").open_float, { desc = "Open Oil File Explorer" })
vim.keymap.set("n", "<leader>eq", require("oil").close, { desc = "Open Oil File Explorer" })

-- vim.keymap.set("n", "jj", "4j", { noremap = true, silent = true })
-- vim.keymap.set("n", "kk", "4k", { noremap = true, silent = true })

vim.keymap.set("n", "]]", function()
  vim.cmd([[silent! /^#\+\s]])
end, { desc = "Next heading" })

vim.keymap.set("n", "[[", function()
  vim.cmd([[silent! ?^#\+\s?]])
end, { desc = "Previous heading" })

vim.keymap.set("n", "<leader>tt", "<cmd>Trouble todo toggle filter = {tag = {TODO}, buf = 0}<cr>", {
  desc = "TODOs in current buffer",
})

vim.keymap.set("n", "<leader>qh", "<cmd>TelescopeQuartoHeadings<cr>", { desc = "Quarto headings" })

vim.keymap.set("n", "<leader>z", "<cmd>ZenMode<cr>", { desc = "Zen Mode" })

vim.keymap.set("n", "<leader>fb", function()
  require("telescope.builtin").buffers({
    sort_lastused = true,
    ignore_current_buffer = true,
    layout_config = { width = 0.5, height = 0.4 },
    previewer = false,
  })
end, { desc = "Find buffers (quick)" })

-- LEAP

-- Jump
vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap)")
vim.keymap.set("n", "S", "<Plug>(leap-from-window)")

-- Visit (jump - operate - jump back)
vim.keymap.set({ "n", "x", "o" }, "gs", "<Plug>(leap-visit)")
vim.keymap.set({ "n", "x", "o" }, "gS", "<Plug>(leap-visit-linewise)")
vim.keymap.set({ "x", "o" }, "ar", "<Plug>(leap-visit-text-object)")
vim.keymap.set({ "x", "o" }, "ir", "<Plug>(leap-visit-inner-text-object)")
vim.keymap.set({ "o" }, "rr", "<Plug>(leap-visit-line)")

-- Automatic paste on return.
vim.api.nvim_create_autocmd("User", {
  pattern = "VisitDone",
  group = vim.api.nvim_create_augroup("Visit", {}),
  callback = function(event)
    if (event.data.mode:match("^[vV\22]") or (vim.v.operator == "y")) and event.data.register == '"' then
      vim.cmd("normal! p")
    end
  end,
})

-- Treeselect
vim.keymap.set({ "x", "o" }, "an", function()
  require("leap.treesitter").select({
    opts = require("leap.user").with_traversal_keys("n", "N"),
  })
end)
