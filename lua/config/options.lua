-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- set line wrap by default
local opt = vim.opt
opt.wrap = true -- set soft wrapping to true

vim.wo.wrap = true
vim.wo.linebreak = true
vim.wo.list = false -- extra option found online
-- end

-- Code folding for r code chunks
-- vim.o.foldenable = true
-- vim.o.foldmethod = "expr"
-- vim.o.foldexpr = "nvim_treesitter#foldexpr()"
--

-- Global settings
vim.opt.conceallevel = 0 -- Never conceal

vim.opt.scroll = 20

-- Prose comfort. Wrapped paragraphs keep their indent (so a continuation line
-- is obviously a continuation), and a long soft-wrapped paragraph scrolls by
-- screen line rather than jumping a whole block at a time.
vim.opt.breakindent = true
vim.opt.smoothscroll = true

-- Rounded floating windows feel a little softer and match the dashboard art.
pcall(function()
  vim.o.winborder = "rounded"
end)

-- Project roots: LSP first, then common project markers, then cwd.
-- Without this, R/Quarto projects without a .git dir resolve to $HOME or a
-- parent directory, and pickers show the wrong tree.
vim.g.root_spec = {
  "lsp",
  { ".git", "lua" },
  {
    "pyproject.toml",
    "DESCRIPTION",
    "renv.lock",
    "*.Rproj",
    "_quarto.yml",
    "quarto.toml",
    "package.json",
    "Project.toml",
  },
  "cwd",
}

-- Snacks' experimental LSP words feature binds buffer-local `]]`/`[[`,
-- shadowing the heading jumps in lua/config/keymaps.lua.
vim.g.snacks_words = false
