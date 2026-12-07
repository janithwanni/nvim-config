-- return {
--   {
--     "catppuccin/nvim",
--     name = "catppuccin",
--     lazy = false,
--     priority = 9000,
--     opts = {
--       flavour = "frappe",
--       background = {
--         light = "frappe",
--         dark = "frappe",
--       },
--       transparent_background = true,
--       float = {
--         transparent = true,
--         solid = false,
--       },
--       integrations = {
--         aerial = true,
--         alpha = true,
--         cmp = true,
--         dashboard = true,
--         flash = true,
--         fzf = true,
--         grug_far = true,
--         gitsigns = true,
--         headlines = true,
--         illuminate = true,
--         indent_blankline = { enabled = true },
--         leap = true,
--         lsp_trouble = true,
--         mason = true,
--         markdown = true,
--         mini = true,
--         native_lsp = {
--           enabled = true,
--           underlines = {
--             errors = { "undercurl" },
--             hints = { "undercurl" },
--             warnings = { "undercurl" },
--             information = { "undercurl" },
--           },
--         },
--         navic = { enabled = true, custom_bg = "lualine" },
--         neotest = true,
--         neotree = true,
--         noice = true,
--         notify = true,
--         semantic_tokens = true,
--         snacks = true,
--         telescope = true,
--         treesitter = true,
--         treesitter_context = true,
--         which_key = true,
--         bufferline = true,
--       },
--     },
--     specs = {
--       {
--         "akinsho/bufferline.nvim",
--         opts = function(_, opts)
--           if (vim.g.colors_name or ""):find("catppuccin") then
--             opts.highlights = require("catppuccin.special.bufferline").get_theme()
--             -- opts.highlights = require("catppuccin.groups.integrations.bufferline").get()
--           end
--         end,
--       },
--     },
--   },
--
--   -- Override LazyVim default colorscheme
--   {
--     "LazyVim/LazyVim",
--     opts = {
--       colorscheme = "catppuccin",
--     },
--   },
-- }
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
      -- A softer, pastel-leaning syntax palette on top of tokyonight.
      -- Keeping the background transparent means this stays subtle in the
      -- terminal while still feeling a little more playful.
      on_highlights = function(hl)
        hl.Comment = { fg = "#b8a9c9", italic = true }
        hl.String = { fg = "#ffd6a5" }
        hl.Function = { fg = "#ffb3c6" }
        hl.Keyword = { fg = "#cdb4db" }
        hl.Type = { fg = "#b5ead7" }
        hl.Constant = { fg = "#a2d2ff" }
        hl.Identifier = { fg = "#fff1e6" }
        hl.LineNr = { fg = "#6d597a" }
        hl.CursorLineNr = { fg = "#ffb3c6", bold = true }
        hl.Search = { fg = "#1e1e2e", bg = "#ffd6a5" }
        hl.IncSearch = { fg = "#1e1e2e", bg = "#b5ead7" }
      end,
    },
  },
}
