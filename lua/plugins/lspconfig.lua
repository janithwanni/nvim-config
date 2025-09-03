return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      marksman = { enabled = false },
      jsonls = { enabled = false },
      otter = { enabled = false },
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
      r_language_server = {
        enabled = false,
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
