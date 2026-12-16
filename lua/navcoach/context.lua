-- Buffer-aware jump targets and tip text for navcoach.
-- Everything here is read-only: it inspects the current buffer, never moves it.
local M = {}

M.heading_pattern = "^#+%s"
M.chunk_pattern = "^%s*```[{%a]"
M.vim_chunk_pattern = [=[^\s*```[{%a]]=]

local prose_filetypes = {
  markdown = true,
  quarto = true,
  qmd = true,
  rmarkdown = true,
  rmd = true,
}

function M.is_prose()
  return prose_filetypes[vim.bo.filetype] == true
end

local function trim(text)
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function heading_title(line)
  return trim(line:gsub("^#+%s*", ""))
end

local function one_line(text, width)
  text = (text or ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  if #text > width then
    text = text:sub(1, width - 1) .. "…"
  end
  return text
end

-- Read up to 1500 lines in one call and match them in `dir` order.
-- Returns lnum, matched line, or nil.
local function scan(from, dir, pattern)
  local buf = vim.api.nvim_get_current_buf()
  local total = vim.api.nvim_buf_line_count(buf)
  local first, last
  if dir > 0 then
    first = math.max(1, from)
    last = math.min(total, from + 1500)
  else
    first = math.max(1, from - 1500)
    last = math.min(total, from)
  end
  if first > last then
    return nil
  end
  local lines = vim.api.nvim_buf_get_lines(buf, first - 1, last, false)
  if dir > 0 then
    for i = 1, #lines do
      local lnum = first + i - 1
      if lnum > from and lines[i]:match(pattern) then
        return lnum, lines[i]
      end
    end
  else
    for i = #lines, 1, -1 do
      local lnum = first + i - 1
      if lnum < from and lines[i]:match(pattern) then
        return lnum, lines[i]
      end
    end
  end
  return nil
end

-- First heading strictly after `lnum` (dir=1) or before it (dir=-1).
function M.find_heading(lnum, dir)
  return scan(lnum, dir, M.heading_pattern)
end

function M.find_chunk(lnum, dir)
  return scan(lnum, dir, M.chunk_pattern)
end

-- Heading passed during a movement episode: down from l1 to l2, or up.
function M.heading_in_range(l1, l2)
  local from, to = math.min(l1, l2), math.max(l1, l2)
  if to - from > 1500 then
    to = from + 1500
  end
  local lines = vim.api.nvim_buf_get_lines(vim.api.nvim_get_current_buf(), from - 1, to, false)
  if l2 >= l1 then
    for i, line in ipairs(lines) do
      if line:match(M.heading_pattern) then
        return from + i - 1, line
      end
    end
  else
    for i = #lines, 1, -1 do
      if lines[i]:match(M.heading_pattern) then
        return from + i - 1, lines[i]
      end
    end
  end
  return nil
end

function M.next_diagnostic(from)
  local best
  for _, diag in ipairs(vim.diagnostic.get(0)) do
    local lnum = diag.lnum + 1
    if lnum > from and (not best or lnum < best.lnum) then
      best = { lnum = lnum, message = one_line(diag.message, 28) }
    end
  end
  return best
end

-- Rows for the <leader>j card, computed from the cursor.
function M.targets()
  local cursor = vim.api.nvim_win_get_cursor(0)[1]
  local rows = {}

  if M.is_prose() then
    local heading_line, heading = M.find_heading(cursor - 1, 1)
    if heading_line then
      rows[#rows + 1] = {
        key = "]]",
        label = "next heading",
        target = heading_title(heading),
        line = heading_line,
      }
    end

    local chunk_line = M.find_chunk(cursor - 1, 1)
    if chunk_line then
      local text = vim.api.nvim_buf_get_lines(0, chunk_line - 1, chunk_line, false)[1] or ""
      rows[#rows + 1] = {
        key = "]c",
        label = "next code chunk",
        target = one_line(trim(text), 24),
        line = chunk_line,
      }
    end
  end

  local diag = M.next_diagnostic(cursor)
  if diag then
    rows[#rows + 1] = {
      key = "]d",
      label = "next diagnostic",
      target = diag.message,
      line = diag.lnum,
    }
  end

  rows[#rows + 1] = { key = "s", label = "leap on screen", target = "type 2 characters" }
  rows[#rows + 1] = { key = "<C-d>", label = "half page down", target = "<C-u> up · zz centre" }
  -- Left-hand reading keys (lua/config/keymaps.lua).
  rows[#rows + 1] = { key = "<C-g>", label = "next paragraph", target = "centred · <C-t> up" }
  rows[#rows + 1] = { key = "<C-f>", label = "page down", target = "<C-b> up (left hand)" }

  return rows
end

-- Suggest the heading that was skipped during a paragraph scroll, or the next
-- one in the direction of travel if the scroll did not contain a heading.
local function heading_row(l1, l2, key)
  local heading_line, heading = M.heading_in_range(l1, l2)
  local passed = heading_line ~= nil
  if not heading_line then
    heading_line, heading = M.find_heading(l2, l2 >= l1 and 1 or -1)
  end
  if not heading_line then
    return nil
  end
  return {
    key = key,
    text = string.format(
      "%s heading %q (line %d)%s",
      passed and "that scroll passed a" or "next",
      heading_title(heading),
      heading_line,
      passed and " — 1 key" or ""
    ),
  }
end

-- rows for a `}`/`{` repeat.
function M.paragraph_rows(key, count, l1, l2)
  local moved = math.abs(l2 - l1)
  if moved < 3 then
    return nil
  end
  local rows = {
    { text = string.format("%s × %d  →  %d lines", key, count, moved) },
  }
  local row = heading_row(l1, l2, key == "}" and "]]" or "[[")
  if row then
    rows[#rows + 1] = row
  end
  rows[#rows + 1] = {
    key = tostring(count) .. key,
    text = string.format("same distance in 2 keys"),
  }
  rows[#rows + 1] = {
    key = key == "}" and "<C-g>" or "<C-t>",
    text = "paragraph + centre, left hand only",
  }
  rows[#rows + 1] = { key = "s", text = "leap anywhere on screen" }
  return rows
end

-- rows for a `j`/`k` repeat.
function M.vertical_rows(key, count, l1, l2)
  local moved = math.abs(l2 - l1)
  if moved < 4 then
    return nil
  end
  local rows = {
    { text = string.format("%s × %d  →  %d lines", key, count, moved) },
  }
  local row = heading_row(l1, l2, l2 >= l1 and "]]" or "[[")
  if row then
    rows[#rows + 1] = row
  end
  if vim.wo.wrap then
    rows[#rows + 1] = { key = "gj", text = "one screen line (wrapped prose)" }
  end
  rows[#rows + 1] = { key = tostring(count) .. key, text = "same distance in 2 keys" }
  rows[#rows + 1] = { key = "<C-d>", text = "half page down (<C-u> up)" }
  return rows
end

-- rows for arrow-key repeats.
function M.arrow_rows(key, count, l1, l2)
  local rows = {
    { text = string.format("%s × %d", key, count) },
  }
  local moved = math.abs(l2 - l1)
  if moved >= 4 then
    rows[1].text = string.format("%s × %d  →  %d lines", key, count, moved)
  end
  rows[#rows + 1] = { key = "j", text = "down (k up) — no arrows" }
  if vim.wo.wrap then
    rows[#rows + 1] = { key = "gj", text = "one screen line (gk up)" }
  end
  local row = heading_row(l1, l2, l2 >= l1 and "]]" or "[[")
  if row then
    rows[#rows + 1] = row
  end
  return rows
end

-- rows for mouse-wheel repeats.
function M.mouse_rows(key, count)
  local down = key == "<ScrollWheelDown>"
  return {
    { text = string.format("mouse wheel × %d (%s)", count, down and "down" or "up") },
    { key = "<C-d>", text = down and "half page down" or "half page up (<C-u>)" },
    { key = down and "<C-g>" or "<C-t>", text = "one paragraph, centred (left hand)" },
    { key = down and "<C-f>" or "<C-b>", text = "whole page (left hand)" },
    { key = "s", text = "leap straight to what you see" },
  }
end

-- rows for G/gg followed by a long walk back/forward.
function M.gwalk_rows(prefix, direction, count, moved, l2)
  local rows = {
    { text = string.format("%s then %s × %d  →  %d lines", prefix, direction, count, moved) },
  }
  local heading_line, heading = M.find_heading(l2, direction == "k" and -1 or 1)
  if heading_line then
    rows[#rows + 1] = {
      key = direction == "k" and "[[" or "]]",
      text = string.format("heading %q (line %d)", heading_title(heading), heading_line),
    }
  end
  rows[#rows + 1] = { key = "/", text = "search; n / N repeat" }
  rows[#rows + 1] = { key = "''", text = "jump back to where you were" }
  return rows
end

return M
