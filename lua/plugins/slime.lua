return {
  "jpalardy/vim-slime",
  keys = {
    { "<leader>rc", "<cmd>SlimeConfig<cr>", desc = "Slime Config" },
    {
      "<leader>rr",
      function()
        require("config.chunks").send()
      end,
      desc = "Send chunk under cursor",
    },
    {
      "<leader>ra",
      function()
        require("config.chunks").send_all()
      end,
      desc = "Send all chunks",
    },
    {
      "<leader>ri",
      function()
        require("config.chunks").insert()
      end,
      desc = "Insert chunk",
    },
    { "<leader>rs", "<Plug>SlimeRegionSend", mode = "v", desc = "Slime Send Region" },
  },
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      -- Any of these buffers can hold fenced chunks; the tree-sitter helpers in
      -- config.chunks handle language and fence style, so a plain fence is the
      -- right cell delimiter for :SlimeSendCell as well.
      pattern = { "markdown", "quarto", "rmarkdown", "rmd" },
      callback = function()
        vim.b.slime_cell_delimiter = "```"
      end,
    })
    vim.g.slime_target = "kitty"
    vim.g.slime_no_mappings = 1
    vim.g.slime_python_ipython = 1 -- send Python code as IPython cells
    vim.g.slime_bracketed_paste = 0 -- let the target kitty deal with bracketed paste
  end,
  config = function()
    vim.g.slime_menu_config = true
    vim.g.slime_suggest_default = true
    vim.g.slime_preserve_curpos = 1
  end,
}
