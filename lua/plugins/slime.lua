if true then
  return {}
end
-- return {
--   "jpalardy/vim-slime",
--   keys = {
--     { "<leader>rc", "<cmd>SlimeConfig<cr>", desc = "Slime Config" },
--     -- {"<leader>rr", "<Plug>SlimeSendCell<BAR>/^# %%<CR>", desc = "Slime send cell"}
--     { "<leader>rr", ":<C-u>'<,'>SlimeSend<CR>", mode = "v", desc = "Slime send selection" },
--   },
--   init = function()
--     vim.g.slime_target = "kitty"
--     vim.g.slime_no_mappings = true
--     vim.g.slime_python_ipython = 1 -- TODO: what does this do?
--     vim.g.slime_bracketed_paste = 0
--     vim.g.slime_paste_file = vim.fn.tempname()
--   end,
--   config = function()
--     vim.g.slime_menu_config = true
--     vim.g.slime_suggest_default = true
--   end,
-- }
