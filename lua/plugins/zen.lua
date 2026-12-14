-- Writer mode: a quiet page of prose instead of a terminal.
--
-- Two things decide whether your own sentences read well: the measure (how long
-- a line is) and what is *not* on screen while you read them. Zen mode gives us
-- the first — it floats the buffer into a narrow, centred window over a
-- full-screen backdrop — so this file decides how wide that measure is, what
-- the backdrop is painted with, and what disappears while it is open.
--
-- In writer mode the moon wallpaper is covered by a flat page: contrast stays
-- identical on every line instead of drifting with the nebula behind it. The
-- wallpaper comes back the moment you close writer mode.

local PAPER = "#14121F" -- kitty's own background, so the page reads as paper

return {
  "folke/zen-mode.nvim",
  cmd = "ZenMode",
  keys = {
    { "<leader>uz", "<cmd>ZenMode<cr>", desc = "Writer mode" },
  },

  opts = {
    window = {
      -- ~90 characters of text. Past that the eye loses the start of the next
      -- line; below ~60 the sentences start to feel cramped.
      width = 92,
      options = {
        number = false, -- the gutter is code furniture, not writing furniture
        relativenumber = false,
        signcolumn = "no",
        foldcolumn = "0",
        cursorline = false,
        list = false,
        wrap = true,
        linebreak = true,
        breakindent = true,
        colorcolumn = "",
      },
    },
    plugins = {
      options = {
        ruler = false,
        showcmd = false,
        laststatus = 0, -- no statusline
        showtabline = 0, -- hides bufferline/tabline
      },
      twilight = { enabled = false }, -- not installed
    },
    on_open = function(win)
      -- Typewriter scrolling: the line you are writing stays near the middle of
      -- the page instead of sinking to the bottom of the screen.
      vim.wo[win].scrolloff = 999

      -- Any floating sidekick (hover docs, diagnostics) is a panel again, not
      -- part of the page.
      vim.wo[win].winblend = 0

      local ft = vim.bo.filetype
      if ft == "markdown" or ft == "quarto" or ft == "rmarkdown" then
        vim.wo[win].spell = true
      end

      -- lualine sets laststatus when it loads; set it here too so the statusline
      -- is gone even if writer mode opened before the statusline did.
      vim.o.laststatus = 0
      vim.o.showtabline = 0
    end,
  },

  init = function()
    -- ZenBg is the full-screen backdrop behind the centred text column. zen-mode
    -- only defines it with `highlight default`, so defining it first keeps the
    -- page opaque; it is re-asserted after every colorscheme change.
    local function paper()
      vim.api.nvim_set_hl(0, "ZenBg", { bg = PAPER, fg = "#EFE7F2" })
    end
    paper()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = paper })
  end,
}
