-- Bridge to the pi coding agent (https://pi.dev).
-- Run `pi` in another terminal pane; this plugin sends prompts/context to it
-- over the socket opened by the pi-nvim extension (`pi install npm:pi-nvim`).
return {
  "carderne/pi-nvim",
  cmd = { "Pi", "PiSend", "PiSendFile", "PiSendSelection", "PiSendBuffer", "PiPing", "PiSessions" },
  keys = {
    { "<leader>p", ":Pi<CR>", mode = { "n", "v" }, silent = true, desc = "Send to pi" },
  },
  opts = {
    set_default_keymaps = false, -- keymap defined above so lazy.nvim can lazy-load on it
  },
}
