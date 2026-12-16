-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- Jump between code chunks of any language (``` or ~~~ fences) using the
-- tree-sitter helpers in config/chunks.lua.
local function chunks()
  return require("config.chunks")
end

vim.keymap.set("n", "<leader>rn", function()
  chunks().next(vim.v.count1)
end, { desc = "Next chunk" })
vim.keymap.set("n", "<leader>rp", function()
  chunks().prev(vim.v.count1)
end, { desc = "Previous chunk" })

vim.keymap.set("n", "<leader>e", require("oil").open_float, { desc = "Oil file explorer" })
vim.keymap.set("n", "<leader>eq", require("oil").close, { desc = "Close Oil file explorer" })

-- vim.keymap.set("n", "jj", "4j", { noremap = true, silent = true })
-- vim.keymap.set("n", "kk", "4k", { noremap = true, silent = true })

local function jump_heading(back)
  vim.cmd(back and [[silent! ?^#\+\s?]] or [[silent! /^#\+\s]])
end

vim.keymap.set("n", "]]", function()
  jump_heading(false)
end, { desc = "Next heading" })

vim.keymap.set("n", "[[", function()
  jump_heading(true)
end, { desc = "Previous heading" })

-- LazyVim attaches buffer-local `]]`/`[[` = next/prev LSP reference, which
-- shadows the heading jumps above. Install buffer-local heading maps after
-- LSP attach (scheduled, so they run after LazyVim's own on_attach maps).
local function override_lsp_ref_maps(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  pcall(vim.keymap.del, "n", "]]", { buffer = bufnr })
  pcall(vim.keymap.del, "n", "[[", { buffer = bufnr })
  vim.keymap.set("n", "]]", function()
    jump_heading(false)
  end, { buffer = bufnr, desc = "Next heading" })
  vim.keymap.set("n", "[[", function()
    jump_heading(true)
  end, { buffer = bufnr, desc = "Previous heading" })
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.schedule(function()
      override_lsp_ref_maps(args.buf)
    end)
  end,
})

-- Buffers that attached before `LspAttach` above was registered.
override_lsp_ref_maps(vim.api.nvim_get_current_buf())

vim.keymap.set("n", "<leader>qh", "<cmd>QuartoHeadings<cr>", { desc = "Quarto headings" })

vim.keymap.set("n", "<leader>z", "<cmd>ZenMode<cr>", { desc = "Zen Mode" })

vim.keymap.set("n", "<leader>fb", function()
  require("snacks").picker.buffers({ sort_lastused = true })
end, { desc = "Find buffers (quick)" })

-- One-handed (left hand) reading.
-- Paragraph jumps: t sits above g, so <C-t> goes up and <C-g> goes down.
-- The jump line is re-centred so your eyes stay in one place. Counts work: 3<C-g>.
vim.keymap.set({ "n", "x" }, "<C-g>", "}zz", { desc = "Next paragraph (centred)" })
vim.keymap.set({ "n", "x" }, "<C-t>", "{zz", { desc = "Previous paragraph (centred)" })

-- Screen jumps (left-hand H / M / L): <leader>v + top / centre / bottom.
vim.keymap.set({ "n", "x" }, "<leader>vt", "H", { desc = "Cursor to top of screen" })
vim.keymap.set({ "n", "x" }, "<leader>vc", "M", { desc = "Cursor to centre of screen" })
vim.keymap.set({ "n", "x" }, "<leader>vb", "L", { desc = "Cursor to bottom of screen" })
pcall(function()
  require("which-key").add({ { "<leader>v", group = "view / screen", mode = { "n", "x" } } })
end)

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

-- Passive navigation coach: corner tips + <leader>j jump card.
require("navcoach").setup()
