-- plugins/quarto.lua
return {
  {
    "quarto-dev/quarto-nvim",
    dependencies = {
      -- "jmbuhr/otter.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      return require("quarto").setup({
        debug = false,
        closePreviewOnExit = true,
        lspFeatures = {
          enabled = false,
          chunks = "curly",
          languages = { "r", "python", "julia", "bash", "html", "mermaid" },
          diagnostics = {
            enabled = false,
            triggers = { "BufWritePost" },
          },
          completion = {
            enabled = false,
          },
        },
        codeRunner = {
          enabled = false,
          default_method = "slime", -- "molten", "slime", "iron" or <function>
          ft_runners = {}, -- filetype to runner, ie. `{ python = "molten" }`.
          -- Takes precedence over `default_method`
          never_run = { "yaml" }, -- filetypes which are never sent to a code runner
        },
      })
    end,
  },
}
