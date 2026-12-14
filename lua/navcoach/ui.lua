-- Floating UI for navcoach: a corner toast for tips, and a centred card for
-- the buffer's jump targets. Plain nvim API, no dependencies.
local M = {}

local ns = vim.api.nvim_create_namespace("navcoach-ui")
local toast_state = { win = nil, timer = nil }
local panel_state = { win = nil }

local function define_highlights()
  vim.api.nvim_set_hl(0, "NavCoachKey", { link = "Special", default = true })
  vim.api.nvim_set_hl(0, "NavCoachDim", { link = "Comment", default = true })
  vim.api.nvim_set_hl(0, "NavCoachLine", { link = "LineNr", default = true })
  vim.api.nvim_set_hl(0, "NavCoachAccent", { link = "Title", default = true })
end

define_highlights()

local function uv()
  return vim.uv or vim.loop
end

-- Trim a string to `width` display cells, adding an ellipsis if needed.
local function fit(text, width)
  if vim.fn.strdisplaywidth(text) <= width then
    return text
  end
  local out, used = {}, 0
  for _, codepoint in ipairs(vim.fn.str2list(text)) do
    local char = vim.fn.nr2char(codepoint)
    local char_width = vim.fn.strdisplaywidth(char)
    if used + char_width > width - 1 then
      break
    end
    out[#out + 1] = char
    used = used + char_width
  end
  return table.concat(out) .. "…"
end

local function close_toast()
  if toast_state.timer then
    toast_state.timer:stop()
    toast_state.timer = nil
  end
  local win = toast_state.win
  toast_state.win = nil
  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  end
end

-- rows: a string (hardtime's message) or a list of
--   { key = "]]", text = "next heading" } / { text = "plain line" }.
function M.toast(rows, opts)
  opts = opts or {}
  if type(rows) == "string" then
    rows = vim.split(rows, "\n", { plain = true })
  end
  local lines, marks = {}, {}
  for i, row in ipairs(rows) do
    if type(row) == "table" and row.text then
      if row.key then
        lines[i] = string.format(" %-5s %s", row.key, row.text)
        marks[#marks + 1] = { i - 1, 1, 1 + #row.key, "NavCoachKey" }
      else
        lines[i] = " " .. row.text
      end
    else
      lines[i] = " " .. tostring(row)
    end
  end

  local width = 28
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line) + 2)
  end
  width = math.min(width, math.min(72, vim.o.columns - 4))
  for i, line in ipairs(lines) do
    lines[i] = fit(line, width - 1)
  end

  close_toast()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  for _, mark in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, ns, mark[1], mark[2], {
      end_col = mark[3],
      hl_group = mark[4],
    })
  end

  local row = math.max(0, vim.o.lines - vim.o.cmdheight - 2)
  local col = math.max(0, vim.o.columns - 2)
  toast_state.win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    anchor = "SE",
    row = row,
    col = col,
    width = width,
    height = #lines,
    style = "minimal",
    border = "rounded",
    title = opts.title or " coach ",
    title_pos = "center",
    focusable = false,
    noautocmd = true,
    zindex = 60,
  })

  toast_state.timer = uv().new_timer()
  toast_state.timer:start(opts.timeout or 6500, 0, vim.schedule_wrap(close_toast))
end

local function close_panel()
  local win = panel_state.win
  panel_state.win = nil
  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  end
end

-- rows: { { key = "]]", label = "next heading", target = "Methods", line = 214 } }
function M.panel(rows, opts)
  opts = opts or {}
  close_panel()

  local lines, marks = {}, {}
  for i, row in ipairs(rows) do
    local number = row.line and tostring(row.line) or ""
    lines[i] = string.format(
      " %-5s %-16s %-24s %5s",
      row.key or "",
      row.label or "",
      fit(row.target or "", 24),
      number
    )
    if row.key and row.key ~= "" then
      marks[#marks + 1] = { i - 1, 1, 1 + #row.key, "NavCoachKey" }
    end
    if number ~= "" then
      local col = #lines[i] - #number
      marks[#marks + 1] = { i - 1, col, #lines[i], "NavCoachLine" }
    end
  end
  if opts.footer then
    lines[#lines + 1] = ""
    lines[#lines + 1] = " " .. opts.footer
    marks[#marks + 1] = { #lines - 1, 1, #lines[#lines], "NavCoachDim" }
  end

  local width = 30
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line) + 1)
  end
  width = math.min(width, math.min(78, vim.o.columns - 4))
  for i, line in ipairs(lines) do
    lines[i] = fit(line, width - 1)
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  for _, mark in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, ns, mark[1], mark[2], {
      end_col = mark[3],
      hl_group = mark[4],
    })
  end

  local row = math.max(0, math.floor((vim.o.lines - #lines) / 2) - 2)
  local col = math.max(0, math.floor((vim.o.columns - width) / 2))
  panel_state.win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    row = row,
    col = col,
    width = width,
    height = #lines,
    style = "minimal",
    border = "rounded",
    title = opts.title or " jump ",
    title_pos = "center",
    focusable = true,
    noautocmd = true,
    zindex = 55,
  })

  vim.keymap.set("n", "<CR>", function()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local dest = rows[row] and rows[row].line
    if not dest then
      return
    end
    close_panel()
    local target_buf = vim.api.nvim_get_current_buf()
    local line = math.max(1, math.min(dest, vim.api.nvim_buf_line_count(target_buf)))
    vim.api.nvim_win_set_cursor(0, { line, 0 })
    vim.cmd("normal! zz")
  end, { buffer = buf, nowait = true, desc = "Jump to the row's target" })
  vim.keymap.set("n", "q", close_panel, { buffer = buf, nowait = true, desc = "Close jump card" })
  vim.keymap.set("n", "<Esc>", close_panel, { buffer = buf, nowait = true, desc = "Close jump card" })
  vim.keymap.set("n", "<C-c>", close_panel, { buffer = buf, nowait = true, desc = "Close jump card" })
  vim.api.nvim_create_autocmd("WinLeave", {
    buffer = buf,
    once = true,
    callback = close_panel,
  })
end

function M.close()
  close_toast()
  close_panel()
end

return M
