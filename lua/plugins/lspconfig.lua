-- LazyVim 16 passes `opts.servers.<name>` to `vim.lsp.config()`; a
-- `config = function()` field inside a server table is never executed, so all
-- per-server settings must be plain vim.lsp.Config fields (or an on_attach /
-- LspAttach autocmd, see lua/config/autocmds.lua).
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      marksman = { enabled = false },
      jsonls = { enabled = false },
      otter = { enabled = false },
      ruff = { enabled = true },
      ty = { enabled = true },
      air = { enabled = true },
      panache = {
        enabled = true,
        cmd = { "panache", "lsp" },
        filetypes = { "quarto", "markdown", "rmarkdown", "mdsvex" },
        root_markers = { ".panache.toml", "panache.toml", ".git" },
      },
      r_language_server = {
        enabled = true,
        -- nvim-lspconfig defaults to .git-or-$HOME, which breaks multi-folder
        -- R projects; prefer R/Quarto project markers. vim.fs.root() only
        -- matches exact names, so search with a matcher to support *.Rproj.
        root_dir = function(bufnr, on_dir)
          local start = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
          local found = vim.fs.find(function(name)
            return name == ".git"
              or name == "DESCRIPTION"
              or name == "renv.lock"
              or name == "_quarto.yml"
              or name:sub(-6) == ".Rproj"
          end, { upward = true, path = start, limit = 1 })[1]
          on_dir(found and vim.fs.dirname(found) or nil)
        end,
      },
    },
  },
}
