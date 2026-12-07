-- A soft, pastel dashboard with a little block-art cat.
-- The cat is drawn with half/full blocks so it reads as pixel art in any
-- monospace font. Each line gets its own highlight, which keeps the art
-- lightweight while still giving it some colour.

local palette = {
  pink = "#ffb3c6",
  peach = "#ffd6a5",
  lavender = "#cdb4db",
  mint = "#b5ead7",
  sky = "#a2d2ff",
  cream = "#fff1e6",
  ink = "#6d597a",
}

local art = {
  { "  ✦                          ✦  ", "PixelSky" },
  { "  ▄▄▄▄▄▄▄▄           ▄▄▄▄▄▄▄▄  ", "PixelPink" },
  { "  ██████████▄       ▄██████████  ", "PixelPink" },
  { "  ████████████████████████████  ", "PixelPeach" },
  { " ███████████████████████████████ ", "PixelCream" },
  { " ███████████████████████████████ ", "PixelCream" },
  { " ███████████████████████████████ ", "PixelLavender" },
  { " ██████   █████████████   ██████ ", "PixelCream" },
  { " ██████   █████████████   ██████ ", "PixelCream" },
  { " ██████████████   ██████████████ ", "PixelCream" },
  { " ███████████████████████████████ ", "PixelPeach" },
  { "  █████████████████████████████  ", "PixelPeach" },
  { "   ▀█████████████████████████▀   ", "PixelPink" },
  { "     ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀     ", "PixelPink" },
}

local function apply_palette()
  vim.api.nvim_set_hl(0, "PixelPink", { fg = palette.pink })
  vim.api.nvim_set_hl(0, "PixelPeach", { fg = palette.peach })
  vim.api.nvim_set_hl(0, "PixelLavender", { fg = palette.lavender })
  vim.api.nvim_set_hl(0, "PixelMint", { fg = palette.mint })
  vim.api.nvim_set_hl(0, "PixelSky", { fg = palette.sky })
  vim.api.nvim_set_hl(0, "PixelCream", { fg = palette.cream })
  vim.api.nvim_set_hl(0, "PixelInk", { fg = palette.ink })

  -- Keep the dashboard menu in the same little world.
  vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = palette.pink })
  vim.api.nvim_set_hl(0, "SnacksDashboardDesc", { fg = palette.cream })
  vim.api.nvim_set_hl(0, "SnacksDashboardKey", { fg = palette.mint, bold = true })
  vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { fg = palette.pink })
  vim.api.nvim_set_hl(0, "SnacksDashboardTitle", { fg = palette.peach, bold = true })
  vim.api.nvim_set_hl(0, "SnacksDashboardFooter", { fg = palette.sky })
  vim.api.nvim_set_hl(0, "SnacksDashboardDir", { fg = palette.lavender })
  vim.api.nvim_set_hl(0, "SnacksDashboardFile", { fg = palette.cream })
  vim.api.nvim_set_hl(0, "SnacksDashboardSpecial", { fg = palette.pink })
end

local sections = {}
for i, line in ipairs(art) do
  sections[#sections + 1] = {
    text = { { line[1], hl = line[2] } },
    align = "center",
    padding = i == 1 and 1 or 0,
  }
end

vim.list_extend(sections, {
  { text = { { "  ♥  welcome back, friend  ♥  ", hl = "PixelPink" } }, align = "center", padding = 0 },
  { section = "keys", gap = 1, padding = 1 },
  { footer = "  made with pastel pixels  ", padding = 1 },
  { section = "startup" },
})

return {
  {
    "folke/snacks.nvim",
    init = function()
      apply_palette()
      vim.schedule(apply_palette)
      local group = vim.api.nvim_create_augroup("PixelDashboardPalette", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = apply_palette,
      })
    end,
    opts = {
      dashboard = {
        width = 60,
        preset = {
          keys = {
            { icon = "✿ ", key = "f", desc = "find a file", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = "✎ ", key = "n", desc = "new file", action = ":ene | startinsert" },
            { icon = "❀ ", key = "g", desc = "search text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = "◷ ", key = "r", desc = "recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            {
              icon = "⚙ ",
              key = "c",
              desc = "config",
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
            },
            { icon = "♡ ", key = "s", desc = "restore session", section = "session" },
            { icon = "✦ ", key = "x", desc = "lazy extras", action = ":LazyExtras" },
            { icon = "☾ ", key = "l", desc = "lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
            { icon = "× ", key = "q", desc = "quit", action = ":qa" },
          },
        },
        sections = sections,
      },
    },
  },
}
