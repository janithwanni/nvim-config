-- Treesitter: LazyVim's own spec already installs missing parsers and starts
-- highlighting on FileType. Do NOT override `config` here, or that behavior is
-- lost. Extend the parser list and register the Quarto headings picker instead.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    init = function()
      -- No dedicated tree-sitter parser exists for Quarto; parse .qmd/.Rmd with
      -- the markdown parser so highlighting, folds, and otter injections work.
      -- `rmd` is kept as a fallback for buffers whose filetype is set by other
      -- tooling (the filetype itself is remapped to quarto in config/autocmds).
      vim.treesitter.language.register("markdown", { "quarto", "rmarkdown", "rmd" })

      vim.api.nvim_create_user_command("QuartoHeadings", function()
        local bufnr = vim.api.nvim_get_current_buf()
        local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "markdown")
        if not ok or not parser then
          vim.notify("QuartoHeadings: markdown parser not available", vim.log.levels.WARN)
          return
        end

        local tree = parser:parse()[1]
        local query = vim.treesitter.query.parse("markdown", [[(atx_heading) @heading]])
        local items = {}
        for _, node in query:iter_captures(tree:root(), bufnr, 0, -1) do
          local row, col = node:start()
          items[#items + 1] = {
            text = vim.treesitter.get_node_text(node, bufnr),
            pos = { row + 1, col },
            file = vim.api.nvim_buf_get_name(bufnr),
          }
        end

        require("snacks").picker.pick({
          title = "Quarto Headings",
          items = items,
          format = "text",
          confirm = function(picker, item)
            picker:close()
            vim.api.nvim_win_set_cursor(0, item.pos)
          end,
        })
      end, {})
    end,
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "r", "rnoweb", "svelte", "julia", "css", "scss", "latex" })
    end,
  },
}
