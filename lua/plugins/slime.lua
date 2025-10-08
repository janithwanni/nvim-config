return {
  "jpalardy/vim-slime",
  keys = {
    { "<leader>rc", "<cmd>SlimeConfig<cr>", desc = "Slime Config" },
    -- { "<leader>rr", "<Plug>SlimeSendCell", desc = "Slime send cell" },
    { "<leader>rs", "<Plug>SlimeRegionSend", mode = "v", desc = "Slime Send Region" },
    {
      "<leader>rr",
      function()
        vim.cmd("silent! call search('^```{r}', 'cw')")
        vim.fn["slime#send_cell"]()
        vim.cmd([[
          let line = search('^```{r}', 'eW')
          let line = line ? line+1 : line("$")
          call cursor(line, 0)
        ]])
      end,
      desc = "Slime send cell",
    },
    { "<leader>rr", ":<C-u>'<,'>SlimeSend<CR>", mode = "v", desc = "Slime send selection" },
  },
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "markdown",
      callback = function()
        vim.b.slime_cell_delimiter = "```"

        vim.b.slime_get_cell = function()
          local pos = vim.api.nvim_win_get_cursor(0)
          local line = pos[1]
          local content = vim.api.nvim_buf_get_lines(0, 0, -1, false)

          local start_line = line
          while start_line > 1 and not content[start_line]:match("^```%w*%s*$") do
            start_line = start_line - 1
          end

          local end_line = line
          while end_line < #content and not content[end_line]:match("^```%s*$") do
            end_line = end_line + 1
          end

          if start_line < end_line then
            local lang = content[start_line]:match("^```(%w+)")

            local code_lines = {}
            for i = start_line + 1, end_line - 1 do
              table.insert(code_lines, content[i])
            end

            return table.concat(code_lines, "\n")
          end
          return ""
        end
      end,
    })
    vim.g.slime_target = "kitty"
    vim.g.slime_no_mappings = 1
    -- vim.g.slime_cell_delimiter = "^```{\\?\\a\\+}\\?$"
    vim.g.slime_python_ipython = 1 -- TODO: what does this do?
    vim.g.slime_bracketed_paste = 0 -- let the target kitty deal with bracketed paste
  end,
  config = function()
    vim.g.slime_menu_config = true
    vim.g.slime_suggest_default = true
    vim.g.slime_preserve_curpos = 1
  end,
}
