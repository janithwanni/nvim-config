-- plugins/quarto.lua
return {
  {
    "quarto-dev/quarto-nvim",
    dependencies = {
      "jmbuhr/otter.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    ft = { "quarto", "rmarkdown", "rmd" },
    keys = {
      { "<leader>qp", "<cmd>QuartoPreview<cr>", desc = "Quarto preview", ft = { "quarto", "rmarkdown", "rmd" } },
      { "<leader>qP", "<cmd>QuartoClosePreview<cr>", desc = "Quarto close preview", ft = { "quarto", "rmarkdown", "rmd" } },
      { "<leader>qa", "<cmd>QuartoActivate<cr>", desc = "Quarto activate", ft = { "quarto", "rmarkdown", "rmd" } },
    },
    config = function()
      require("quarto").setup({
        debug = false,
        closePreviewOnExit = true,
        lspFeatures = {
          enabled = true,
          chunks = "curly",
          languages = { "r", "python", "julia", "bash", "html" },
          diagnostics = {
            enabled = true,
            triggers = { "BufWritePost" },
          },
          completion = {
            enabled = true,
          },
        },
        codeRunner = {
          enabled = true,
          default_method = "slime", -- "molten", "slime", "iron" or <function>
          -- ft_runners = {},  filetype to runner, ie. `{ python = "molten" }`.
          -- Takes precedence over `default_method`
          never_run = { "yaml" }, -- filetypes which are never sent to a code runner
        },
      })

      -- quarto-nvim does not activate otter on its own; start the chunk LSPs
      -- for every Quarto buffer. BufWinEnter runs once the file content is
      -- loaded, which otter needs to find the chunks.
      local function activate(buf)
        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(buf) then
            return
          end
          local ft = vim.bo[buf].filetype
          if ft ~= "quarto" and ft ~= "rmarkdown" and ft ~= "rmd" then
            return
          end
          vim.api.nvim_buf_call(buf, function()
            pcall(require("quarto").activate)
          end)
        end)
      end

      vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
        callback = function(args)
          activate(args.buf)
        end,
      })
      activate(vim.api.nvim_get_current_buf())
    end,
  },
}
