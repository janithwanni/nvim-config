return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      marksman = { enabled = false },
      jsonls = { enabled = false },
      otter = { enabled = false },
      ruff = {
        enabled = true,
        config = function()
          vim.lsp.config("ruff", {
            init_options = {
              settings = {
                -- Ruff language server settings go here
              },
            },
          })

          vim.lsp.enable("ruff")
        end,
      },
      ty = {
        enabled = true,
        config = function()
          -- Optional: Only required if you need to update the language server settings
          vim.lsp.config("ty", {
            settings = {
              ty = {
                -- ty language server settings go here
              },
            },
          })

          -- Required: Enable the language server
          vim.lsp.enable("ty")
        end,
      },
      air = {
        enabled = true,
        config = function()
          require("lspconfig").air.setup({
            on_attach = function(_, bufnr)
              vim.api.nvim_create_autocmd("BufWritePre", {
                buffer = bufnr,
                callback = function()
                  vim.lsp.buf.format()
                end,
              })
            end,
          })
        end,
      },
      panache = {
        enabled = true,
        cmd = { "panache", "lsp" },
        filetypes = { "quarto", "markdown", "rmarkdown", "mdsvex" },
        root_markers = { ".panache.toml", "panache.toml", ".git" },
        settings = {},
      },
      r_language_server = {
        enabled = true,
        config = function()
          require("lspconfig").r_language_server.setup({
            on_attach = function(client, _)
              client.server_capabilities.documentFormattingProvider = false
              client.server_capabilities.documentRangeFormattingProvider = false
            end,
          })
        end,
      },
    },
  },
}
