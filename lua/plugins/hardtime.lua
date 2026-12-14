return {
  {
    "m4xshen/hardtime.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      -- Hint, never block: navcoach owns the teaching, hardtime is the safety net.
      restriction_mode = "hint",
      notification = false,
      disable_mouse = false,
      max_count = 6,
      disabled_keys = {
        ["<Up>"] = false,
        ["<Down>"] = false,
        ["<Left>"] = false,
        ["<Right>"] = false,
      },
      callback = function(text)
        require("navcoach").toast(text)
      end,
    },
  },
}
