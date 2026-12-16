-- Headless test for the navcoach tracker and context. Run with:
--   nvim --headless --clean -u NONE -l tests/navcoach_spec.lua
-- It never touches the user's config: it loads this repo as runtimepath.
local failures = 0
local checks = 0

local function check(ok, label, detail)
  checks = checks + 1
  if not ok then
    failures = failures + 1
    io.stderr:write("FAIL: " .. label .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  else
    io.stdout:write("ok   " .. label .. "\n")
  end
end

local root = vim.fn.getcwd()
vim.opt.runtimepath:append(root)

-- A prose fixture with headings and a code chunk.
local path = vim.fn.tempname() .. ".md"
local lines = {
  "# Intro",
  "",
  "Some prose that wraps in a narrow window. " .. string.rep("word ", 20),
  "",
  "## Methods",
  "",
  "```{r}",
  "plot(1:10)",
  "```",
  "",
  "More prose after the chunk.",
  "",
  "## Results",
  "",
  string.rep("filler line\n", 40):gsub("\n$", ""),
  "",
  "### Deep heading",
  "",
  "End.",
}
vim.fn.writefile(lines, path)
vim.cmd("edit " .. vim.fn.fnameescape(path))
vim.bo.filetype = "markdown"
vim.wo.wrap = true

local tracker = require("navcoach.tracker")
tracker.setup({
  quiet_time = 200,
  gap = 1500,
  min_count = 4,
  global_cooldown = 100,
  kind_cooldown = 100,
})
tracker.install()

local function feed(keys)
  vim.api.nvim_feedkeys(keys, "x", false)
  vim.wait(500)
end

local function tip()
  return tracker.debug().last_tip
end

local function tip_text()
  local rows = tip()
  if not rows then
    return ""
  end
  local parts = {}
  for _, row in ipairs(rows) do
    parts[#parts + 1] = row.key and (row.key .. " " .. (row.text or "")) or (row.text or "")
  end
  return table.concat(parts, "\n")
end

-- 1. paragraph repeats produce a paragraph tip
tracker._reset()
vim.api.nvim_win_set_cursor(0, { 2, 0 })
feed("}}}}}")
check(tip() ~= nil, "paragraph tip exists", tip_text())
check(tip_text():find("} × 5", 1, true) ~= nil, "paragraph count in tip", tip_text())
check(tip_text():find("heading", 1, true) ~= nil, "paragraph tip mentions a heading", tip_text())
check(tip_text():find("<C-g>", 1, true) ~= nil, "paragraph tip mentions left-hand C-g", tip_text())

-- 2. vertical repeats produce a j/k tip
tracker._reset()
vim.api.nvim_win_set_cursor(0, { 1, 0 })
feed("jjjjjj")
check(tip_text():find("j × 6", 1, true) ~= nil, "vertical count in tip", tip_text())
check(tip_text():find("<C-d>", 1, true) ~= nil, "vertical tip mentions C-d", tip_text())

-- 2b. arrow keys normalize to <Down>/<Up> and still nudge
tracker._reset()
vim.api.nvim_win_set_cursor(0, { 1, 0 })
feed(vim.api.nvim_replace_termcodes("<Down><Down><Down><Down><Down>", true, false, true))
check(tip_text():find("<Down>", 1, true) ~= nil, "arrow tip", tip_text())

-- 3. G then k walk produces the walk-back tip
tracker._reset()
vim.api.nvim_win_set_cursor(0, { 1, 0 })
feed("Gkkkkkkkk")
check(tip_text():find("G then k", 1, true) ~= nil, "G walk tip", tip_text())
check(tip_text():find("''", 1, true) ~= nil, "G walk tip mentions jump back", tip_text())

-- 3b. gg then a long j crawl produces the same walk-back tip
 tracker._reset()
vim.api.nvim_win_set_cursor(0, { 1, 0 })
feed("ggjjjjjjjj")
check(tip_text():find("gg then j", 1, true) ~= nil, "gg walk tip", tip_text())

-- 4. cooldown silences the second nudge
tracker._reset()
tracker.setup({ global_cooldown = 60000 })
vim.api.nvim_win_set_cursor(0, { 2, 0 })
feed("}}}}}")
check(tracker.debug().nudges == 1, "first nudge counted", tracker.debug().nudges)
vim.api.nvim_win_set_cursor(0, { 2, 0 })
feed("}}}}}")
check(tracker.debug().nudges == 1, "cooldown suppresses second nudge", tracker.debug().nudges)

-- 5. context targets see headings, chunks and diagnostics
tracker._reset()
require("navcoach.ui").close()
vim.api.nvim_win_set_cursor(0, { 2, 0 })
local context = require("navcoach.context")
local targets = context.targets()
local keys = {}
for _, row in ipairs(targets) do
  keys[row.key or row.text] = row
end
check(keys["]]"] and keys["]]"].line == 5, "targets: next heading line", keys["]]"] and keys["]]"].line)
check(keys["]c"] and keys["]c"].line == 7, "targets: next chunk line", keys["]c"] and keys["]c"].line)
check(keys["<C-g>"] ~= nil, "targets: left-hand paragraph row")
check(keys["<C-f>"] ~= nil, "targets: left-hand page row")
local wheel_down = context.mouse_rows("<ScrollWheelDown>", 3)
check(wheel_down[3].key == "<C-g>" and wheel_down[4].key == "<C-f>", "mouse tip offers left-hand keys")
check(context.mouse_rows("<ScrollWheelUp>", 3)[3].key == "<C-t>", "mouse-up tip offers C-t")

-- 6. ]c mapping installed by setup()
require("navcoach").setup()
vim.api.nvim_win_set_cursor(0, { 2, 0 })
vim.api.nvim_feedkeys("]c", "x", false)
check(vim.api.nvim_win_get_cursor(0)[1] == 7, "]c jumps to the chunk", vim.api.nvim_win_get_cursor(0)[1])

-- 7. normalization handles both raw escape bytes and key notation
check(tracker._normalize("\128ku") == "<Up>", "normalize raw arrow")
check(tracker._normalize("<ScrollWheelDown>") == "<ScrollWheelDown>", "normalize mouse notation")
check(tracker._normalize("}") == "}", "normalize brace")

io.stdout:write(string.format("\n%d checks, %d failures\n", checks, failures))
if failures > 0 then
  os.exit(1)
end
