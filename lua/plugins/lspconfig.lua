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
        -- Upstream also matches `rmd`; keep it here for the same reason as the
        -- treesitter registration (filetype remaps are a best-effort fix).
        filetypes = { "markdown", "quarto", "rmarkdown", "rmd", "mdsvex" },
        -- Project markers from the nvim-lspconfig defaults, which the previous
        -- override dropped, plus the Panache-specific config files.
        root_markers = { ".panache.toml", "panache.toml", "_quarto.yml", "_bookdown.yml", ".git" },
        on_init = function(client)
          -- panache 3.2.0 panics when a foldingRange request is still pending
          -- during shutdown ("unexpected message during shutdown"). LazyVim's
          -- fold hook would request exactly that, so drop the capability.
          client.server_capabilities.foldingRangeProvider = nil
        end,
      },
      r_language_server = {
        enabled = true,
        -- Plain R files only. The upstream default also attaches it to whole
        -- Quarto/R Markdown documents, where it lints the prose as R (every R
        -- warning then shows twice, next to otter's), its requests on the .qmd
        -- never complete (stalling LSP pickers), and it answers some with
        -- "key not found" errors. R chunks still get this server through
        -- otter's hidden `*.otter.R` buffer (lua/plugins/quarto.lua).
        filetypes = { "r" },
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
