return {
  "akinsho/bufferline.nvim",
  version = "*",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },

  config = function()
    require("bufferline").setup({
      options = {
        indicator = {
          icon = "▌",
          style = "icon",
        },

        diagnostics = "nvim_lsp",

        show_close_icon = false,
        show_buffer_close_icons = false,

        always_show_bufferline = true,
        color_icons = true,
        show_buffer_icons = true,
        show_duplicate_prefix = true,
      },

      highlights = {
        buffer_selected = {
          bold = true,
          fg = "#ffb3c6",
        },
        indicator_selected = {
          fg = "#ffb3c6",
        },
      },
    })
  end,
}
