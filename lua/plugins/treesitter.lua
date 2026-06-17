return {
  -- treesitter is a parser that reads the syntax tree and adds syntax highlighting to it.
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    run = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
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
      local pickers = require("telescope.pickers")
      local finders = require("telescope.finders")
      local conf = require("telescope.config").values
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      local function get_headings()
        local bufnr = vim.api.nvim_get_current_buf()
        local parser = vim.treesitter.get_parser(bufnr, "markdown")
        if not parser then
          return {}
        end

        local tree = parser:parse()[1]
        local root = tree:root()

        local query = vim.treesitter.query.parse(
          "markdown",
          [[
        (atx_heading) @heading
      ]]
        )

        local results = {}

        for id, node in query:iter_captures(root, bufnr, 0, -1) do
          local text = vim.treesitter.get_node_text(node, bufnr)
          local row, col = node:start()
          table.insert(results, {
            text = text,
            lnum = row + 1,
            col = col + 1,
          })
        end

        return results
      end

      local function headings_picker()
        local items = get_headings()

        pickers
          .new({}, {
            prompt_title = "Quarto Headings",
            finder = finders.new_table({
              results = items,
              entry_maker = function(entry)
                return {
                  value = entry,
                  display = entry.text,
                  ordinal = entry.text,
                  lnum = entry.lnum,
                  col = entry.col,
                }
              end,
            }),
            sorter = conf.generic_sorter({}),
            attach_mappings = function(prompt_bufnr, map)
              actions.select_default:replace(function()
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                vim.api.nvim_win_set_cursor(0, { selection.lnum, selection.col })
              end)
              return true
            end,
          })
          :find()
      end

      vim.api.nvim_create_user_command("TelescopeQuartoHeadings", headings_picker, {})
    end,
  },
}
