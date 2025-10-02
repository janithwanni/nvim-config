return {
  -- treesitter is a parser that reads the syntax tree and adds syntax highlighting to it.
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    run = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        auto_install = true,
        ignore_install = {},
        modules = {},
        sync_install = true,
        ensure_installed = {
          "bash",
          "html",
          "javascript",
          "json",
          "lua",
          "markdown",
          -- "markdown_inline",
          "python",
          "r",
          "svelte",
          -- "query",
          "regex",
          "tsx",
          "typescript",
          "vim",
          "yaml",
        },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = { "quarto" },
          -- Increase timeout for complex files
          timeout = 5000,
          -- Force synchronous highlighting
          sync_timeout = 1000,
        },
        -- Enable incremental selection for better parsing
        incremental_selection = {
          enable = true,
        },
      })
    end,
  },
}
