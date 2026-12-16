-- IDE comforts: surround, clipboard history, usage counts, peek definition,
-- and a scrollbar with marks. Surround, yanky and the colour swatches
-- (mini.hipatterns) are LazyVim extras enabled in lazyvim.json; the specs below
-- only move their keys off the ones this config already uses.
return {
  -- Surround: the extra's default `gs` prefix would collide with Leap's
  -- `gs` (visit) in lua/config/keymaps.lua, so use `gz` instead.
  {
    "nvim-mini/mini.surround",
    optional = true,
    opts = {
      mappings = {
        add = "gza",
        delete = "gzd",
        find = "gzf",
        find_left = "gzF",
        highlight = "gzh",
        replace = "gzr",
        update_n_lines = "gzn",
      },
    },
  },

  -- Clipboard history: the extra opens history on `<leader>p`, which is the
  -- pi agent's key (lua/plugins/pi.lua). Move it under search.
  {
    "gbprod/yanky.nvim",
    optional = true,
    keys = {
      { "<leader>p", false, mode = { "n", "x" } },
      {
        "<leader>sy",
        function()
          Snacks.picker.yanky()
        end,
        mode = { "n", "x" },
        desc = "Yank history",
      },
    },
  },

  -- "N usages" above functions and methods, from the language server.
  {
    "Wansmer/symbol-usage.nvim",
    event = "LspAttach",
    keys = {
      {
        "<leader>uU",
        function()
          require("symbol-usage").toggle_globally()
        end,
        desc = "Toggle usage counts",
      },
    },
    opts = function()
      local SymbolKind = vim.lsp.protocol.SymbolKind
      return {
        vt_position = "above",
        kinds = { SymbolKind.Function, SymbolKind.Method, SymbolKind.Class },
        references = { enabled = true, include_declaration = false },
        definition = { enabled = false },
        implementation = { enabled = false },
        -- Prose files: headings are symbols too, and counts there are noise.
        -- Also skip otter's hidden chunk buffers (`*.otter.R`, ...): nobody
        -- sees them, so the requests are wasted on the language servers.
        disable = {
          filetypes = { "markdown", "quarto", "rmd", "rmarkdown" },
          cond = {
            function(bufnr)
              return vim.api.nvim_buf_get_name(bufnr):match("%.otter%.%w+$") ~= nil
            end,
          },
        },
        text_format = function(symbol)
          local n = symbol.references
          if not n then
            return ""
          end
          return ("󰌹 %d usage%s"):format(n, n == 1 and "" or "s")
        end,
      }
    end,
  },

  -- Breadcrumbs (navic, from the editor.navic extra): two fixes.
  -- 1. navic builds its documentSymbol request with
  --    make_text_document_params() and no buffer, i.e. the *current* buffer's
  --    URI. When it attaches to a buffer that is not current (otter's hidden
  --    `index.qmd.otter.R` chunk buffer), it asks r_language_server about
  --    index.qmd, which that server never opened: "Error: key not found ...
  --    documents$get(uri)", retried up to 10 times. Pass the buffer's own URI.
  -- 2. Hidden otter buffers never show a breadcrumb, so don't attach there.
  {
    "SmiteshP/nvim-navic",
    optional = true,
    config = function(_, opts)
      local navic = require("nvim-navic")
      navic.setup(opts)

      local lib = require("nvim-navic.lib")
      local request_symbol = lib.request_symbol
      lib.request_symbol = function(for_buf, handler, client, file_uri, retry_count)
        file_uri = file_uri or vim.uri_from_bufnr(for_buf)
        return request_symbol(for_buf, handler, client, file_uri, retry_count)
      end

      local attach = navic.attach
      navic.attach = function(client, bufnr)
        if vim.api.nvim_buf_get_name(bufnr):match("%.otter%.%w+$") then
          return
        end
        return attach(client, bufnr)
      end
    end,
  },

  -- Peek definition / references in a floating window, without leaving the file.
  {
    "dnlhc/glance.nvim",
    cmd = "Glance",
    keys = {
      { "<leader>cp", "<cmd>Glance definitions<cr>", desc = "Peek definition" },
      { "<leader>cP", "<cmd>Glance references<cr>", desc = "Peek references" },
    },
    opts = {
      border = { enable = true },
    },
  },

  -- Scrollbar with marks for diagnostics, git changes, search hits and the cursor.
  {
    "lewis6991/satellite.nvim",
    event = "LazyFile",
    opts = {
      excluded_filetypes = { "snacks_dashboard", "oil", "DiffviewFiles", "lazy", "mason" },
    },
  },
}
