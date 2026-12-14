-- navcoach: passive navigation coaching for prose and code.
-- Tips are rate limited; <leader>j answers "what can I jump to right now?".
local M = {}

local setup_done = false

local prose_filetypes = { "markdown", "quarto", "qmd", "rmarkdown", "rmd" }

local function attach_chunk_maps(buf)
  local context = require("navcoach.context")
  vim.keymap.set("n", "]c", function()
    vim.fn.search(context.vim_chunk_pattern, "W")
  end, { buffer = buf, desc = "Next code chunk" })
  vim.keymap.set("n", "[c", function()
    vim.fn.search(context.vim_chunk_pattern, "bW")
  end, { buffer = buf, desc = "Previous code chunk" })
end

function M.setup(opts)
  if setup_done then
    return
  end
  setup_done = true

  local tracker = require("navcoach.tracker")
  tracker.setup(opts)
  tracker.install()

  vim.api.nvim_create_user_command("NavCoach", function()
    M.open()
  end, { desc = "Jump targets for this buffer" })
  vim.api.nvim_create_user_command("NavCoachToggle", function()
    M.toggle()
  end, { desc = "Enable or disable navigation tips" })
  vim.api.nvim_create_user_command("NavCoachReport", function()
    require("navcoach.tracker").report()
  end, { desc = "How often navigation tips fired" })

  vim.keymap.set("n", "<leader>j", function()
    M.open()
  end, { desc = "Jump targets (navcoach)" })

  local group = vim.api.nvim_create_augroup("NavCoachChunks", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = prose_filetypes,
    callback = function(event)
      attach_chunk_maps(event.buf)
    end,
  })
  -- Catch buffers that already had their FileType before setup ran.
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.tbl_contains(prose_filetypes, vim.bo[buf].filetype)
    then
      attach_chunk_maps(buf)
    end
  end
end

-- Called by hardtime through its callback option.
function M.toast(text)
  require("navcoach.ui").toast(text)
end

function M.open()
  local context = require("navcoach.context")
  local ui = require("navcoach.ui")
  local filetype = vim.bo.filetype
  ui.panel(context.targets(), {
    title = " jump · " .. (filetype ~= "" and filetype or "text") .. " ",
    footer = " enter jump · q close · <leader>j reopen",
  })
end

function M.toggle()
  local enabled = require("navcoach.tracker").toggle()
  vim.notify("navcoach " .. (enabled and "on" or "off"))
end

return M
