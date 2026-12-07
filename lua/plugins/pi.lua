-- Bridge to the pi coding agent (https://pi.dev).
-- `:Pi` / <leader>p sends the current context to a running pi session over the
-- socket opened by the pi-nvim extension (`pi install npm:pi-nvim`).
-- `:PiTerm` / <leader>P opens pi itself in a floating terminal, rooted at the
-- current project, so the agent and the editor share one window.
local function toggle_pi_terminal()
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify("snacks.nvim is required for the pi terminal", vim.log.levels.ERROR)
    return
  end

  local cwd = vim.fn.getcwd()
  local ok_root, root = pcall(function()
    return require("lazyvim.util").root()
  end)
  if ok_root and type(root) == "string" and root ~= "" then
    cwd = root
  end

  local exe = vim.fn.exepath("pi")
  if exe == "" then
    exe = "pi"
  end

  snacks.terminal.toggle({ exe }, {
    cwd = cwd,
    win = {
      position = "float",
      width = 0.85,
      height = 0.85,
      border = "rounded",
      title = " pi ",
      title_pos = "center",
    },
  })
end

vim.api.nvim_create_user_command("PiTerm", toggle_pi_terminal, { desc = "Toggle pi in a floating terminal" })
vim.keymap.set("n", "<leader>P", toggle_pi_terminal, { desc = "Pi terminal (float)" })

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
