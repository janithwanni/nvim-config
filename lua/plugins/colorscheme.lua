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
        -- ── Reading first ────────────────────────────────────────────
        -- Body ink is a warm off-white rather than the default blue-white, so a
        -- page of prose reads like print instead of like a terminal dump.
        hl.Normal = { fg = "#EFE7F2" }

        -- Headings are colour and weight, never a background band: a solid bar
        -- under every `#` line turns a chapter into a code listing.
        local headings = {
          ["1"] = "#FFB3C6", -- pink
          ["2"] = "#E6C8F5", -- lavender
          ["3"] = "#B8E0D2", -- mint
          ["4"] = "#A2D2FF", -- periwinkle
          ["5"] = "#CDB4DB",
          ["6"] = "#B8A9C9",
        }
        for level, fg in pairs(headings) do
          hl["@markup.heading." .. level .. ".markdown"] = { fg = fg, bg = "NONE", bold = true }
          hl["@markup.heading." .. level] = { fg = fg, bold = true }
          hl["markdownH" .. level] = { fg = fg, bold = true }
          -- render-markdown.nvim paints its own heading groups; keep the icons
          -- and rendered text on the same palette as the raw treesitter text.
          hl["RenderMarkdownH" .. level] = { fg = fg, bold = true }
        end

        -- Emphasis and markup: weight and slant carry the meaning; the markers
        -- stay out of the way so the sentence keeps its shape.
        hl["@markup.strong"] = { fg = "#FFE3EC", bold = true }
        hl["@markup.emphasis"] = { fg = "#F3DDE6", italic = true }
        hl["@markup.italic"] = { fg = "#F3DDE6", italic = true }
        hl["@markup.raw.markdown_inline"] = { fg = "#FFD6A5", bg = "#2A2340" }
        hl["@markup.link.label"] = { fg = "#A9BDEA" }
        hl["@markup.link.url"] = { fg = "#8C7BA6", underline = true }
        hl["@markup.list"] = { fg = "#9B8AB8" }
        hl["@punctuation.special.markdown"] = { fg = "#B8A9C9" }
        hl["@markup.quote"] = { fg = "#9B8AB8", italic = true }

        -- Pandoc/Quarto constructs come from panache's semantic tokens, not
        -- treesitter. Without these groups the tokens are sent but invisible.
        hl["@lsp.type.citation"] = { fg = "#8FB9A8", italic = true } -- [@doe2020]
        hl["@lsp.type.crossref"] = { fg = "#A2D2FF", italic = true } -- @fig-plot, @tbl-x
        hl["@lsp.type.shortcode"] = { fg = "#CDB4DB" } -- {{< var x >}}
        hl["@lsp.type.div"] = { fg = "#E6C8F5", bold = true } -- .callout-note, div classes
        hl["@lsp.type.math"] = { fg = "#FFB3C6" } -- $ and $$ delimiters
        hl["@lsp.type.footnote"] = { fg = "#B8A9C9" } -- [^1]
        hl["@lsp.type.attribute"] = { fg = "#B8E0D2", italic = true } -- {#id .cls key=val}

        -- render-markdown.nvim decorations (tables, math, code backgrounds).
        hl.RenderMarkdownTableHead = { fg = "#E6C8F5", bold = true }
        hl.RenderMarkdownTableRow = { fg = "#D9CFE6" }
        hl.RenderMarkdownMath = { fg = "#FFB3C6" }
        hl.RenderMarkdownCode = { bg = "#241E36" }

        -- The cursor line is a reading aid in a long paragraph, so keep it soft.
        hl.CursorLine = { bg = "#1D1830" }
        hl.Visual = { bg = "#3A2F4E" }
        -- Spell marks are a pencil, not an alarm: muted so a page of prose
        -- dotted with citation keys still reads as prose.
        hl.SpellBad = { undercurl = true, sp = "#A85C74" }
        hl.SpellCap = { undercurl = true, sp = "#7E6A94" }
        hl.SpellRare = { undercurl = true, sp = "#5E5470" }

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
