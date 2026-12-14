-- navcoach.tracker -- watches normal-mode keys and decides when to speak up.
-- Pure observation: nothing here is remapped, blocked, or simulated.
local M = {}

local context = require("navcoach.context")
local ui = require("navcoach.ui")

local uv = vim.uv or vim.loop

M.config = {
  quiet_time = 450, -- ms without keys before a run is judged
  gap = 1500, -- ms of silence that splits two runs of the same key
  min_count = 4, -- repeats before a nudge
  global_cooldown = 45000, -- ms between any two nudges
  kind_cooldown = 120000, -- ms before the same pattern nudges again
}

local enabled = true
local installed = false
local ring = {} -- { k, t, buf, line }
local timer = nil
local stats = { nudges = 0, since = os.date("%H:%M"), kinds = {} }
local last_nudge = -1e12
local last_kind = {}
local last_tip = nil

local function now()
  return uv.now()
end

-- Count the trailing run of keys accepted by `pred`, newest first.
-- Returns count, line of the first key in the run, index of the first key.
local function count_run(pred)
  local count, first_line, first_index, prev = 0, nil, nil, nil
  for i = #ring, 1, -1 do
    local entry = ring[i]
    if prev and (prev - entry.t) > M.config.gap then
      break
    end
    if pred(entry.k) then
      count = count + 1
      first_line = entry.line
      first_index = i
      prev = entry.t
    else
      break
    end
  end
  return count, first_line, first_index
end

local function normalize(key)
  -- nvim gives special keys as raw key codes, but a few sources (mouse,
  -- remaps) hand us the printable "<...>" notation already.
  if #key > 2 and key:sub(1, 1) == "<" and key:sub(-1) == ">" then
    return key
  end
  return vim.fn.keytrans(key)
end

-- Was one of `keys` pressed at least `min` times in the 20 s before
-- the run starting at `index`?
local function pressed_before(keys, index, min)
  local cutoff = now() - 20000
  local found = 0
  for i = index - 1, math.max(1, index - 40), -1 do
    local entry = ring[i]
    if entry.t < cutoff then
      break
    end
    if keys[entry.k] then
      found = found + 1
      if found >= (min or 1) then
        return true
      end
    end
  end
  return false
end

local function allowed(kind)
  local t = now()
  if t - last_nudge < M.config.global_cooldown then
    return false
  end
  if last_kind[kind] and t - last_kind[kind] < M.config.kind_cooldown then
    return false
  end
  return true
end

local function deliver(rows, kind)
  if not rows or #rows < 2 or not allowed(kind) then
    return
  end
  last_nudge = now()
  last_kind[kind] = last_nudge
  stats.nudges = stats.nudges + 1
  stats.kinds[kind] = (stats.kinds[kind] or 0) + 1
  last_tip = rows
  ui.toast(rows)
end

local function analyze()
  if not enabled or #ring < M.config.min_count then
    return
  end

  local buffer = vim.api.nvim_get_current_buf()
  if ring[#ring].buf ~= buffer then
    ring = {}
    return
  end

  local last = #ring
  local last_key = ring[last].k
  local l2 = vim.api.nvim_win_get_cursor(0)[1]

  if last_key == "}" or last_key == "{" then
    local count, l1 = count_run(function(key)
      return key == last_key
    end)
    if count >= M.config.min_count then
      deliver(context.paragraph_rows(last_key, count, l1, l2), "paragraph")
    end
    return
  end

  if last_key == "j" or last_key == "k" then
    local count, l1, first = count_run(function(key)
      return key == last_key
    end)
    if count >= M.config.min_count then
      -- G then a long walk back, or gg then a long crawl down.
      if
        count >= 8
        and (pressed_before({ G = true }, first) or pressed_before({ g = true }, first, 2))
      then
        local moved = math.abs(l2 - l1)
        local prefix = pressed_before({ G = true }, first) and "G" or "gg"
        deliver(context.gwalk_rows(prefix, last_key, count, moved, l2), "gwalk")
        return
      end
      deliver(context.vertical_rows(last_key, count, l1, l2), "vertical")
    end
    return
  end

  if last_key:match("^<Up>$") or last_key:match("^<Down>$") then
    local count, l1 = count_run(function(key)
      return key == last_key
    end)
    if count >= M.config.min_count then
      deliver(context.arrow_rows(last_key, count, l1, l2), "arrows")
    end
    return
  end

  if last_key:match("^<ScrollWheel") then
    local count = count_run(function(key)
      return key == last_key
    end)
    if count >= 2 then
      deliver(context.mouse_rows(last_key, count), "mouse")
    end
    return
  end
end

function M.setup(opts)
  for key, value in pairs(opts or {}) do
    M.config[key] = value
  end
end

function M.install()
  if installed then
    return
  end
  installed = true

  local group = vim.api.nvim_create_augroup("NavCoachTracker", { clear = true })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function()
      ring = {}
    end,
  })

  vim.on_key(function(key)
    if not enabled or key == "" then
      return
    end
    local mode = vim.api.nvim_get_mode().mode
    if mode ~= "n" or vim.bo.buftype ~= "" then
      return
    end

    ring[#ring + 1] = {
      k = normalize(key),
      t = now(),
      buf = vim.api.nvim_get_current_buf(),
      line = vim.api.nvim_win_get_cursor(0)[1],
    }
    if #ring > 120 then
      table.remove(ring, 1)
    end

    if not timer then
      timer = uv.new_timer()
    end
    timer:stop()
    timer:start(
      M.config.quiet_time,
      0,
      vim.schedule_wrap(function()
        analyze()
      end)
    )
  end)
end

function M.is_enabled()
  return enabled
end

function M.toggle()
  enabled = not enabled
  if not enabled then
    ring = {}
    if timer then
      timer:stop()
    end
  end
  return enabled
end

function M.report()
  local kinds = {}
  for kind, count in pairs(stats.kinds) do
    kinds[#kinds + 1] = { kind, count }
  end
  table.sort(kinds, function(a, b)
    return a[2] > b[2]
  end)

  local rows = { { text = string.format("nudges since %s: %d", stats.since, stats.nudges) } }
  for _, pair in ipairs(kinds) do
    rows[#rows + 1] = { text = string.format("%s × %d", pair[1], pair[2]) }
  end
  if #rows == 1 then
    rows[1].text = "no nudges yet — keep scrolling"
  end
  ui.toast(rows, { title = " report ", timeout = 9000 })
end

function M.debug()
  return {
    enabled = enabled,
    nudges = stats.nudges,
    kinds = vim.deepcopy(stats.kinds),
    last_tip = last_tip,
    recorded = #ring,
  }
end

function M._normalize(key)
  return normalize(key)
end

-- Test/reload helper: forget everything, stay enabled.
function M._reset()
  ring = {}
  last_nudge = -1e12
  last_kind = {}
  stats = { nudges = 0, since = os.date("%H:%M"), kinds = {} }
  last_tip = nil
  enabled = true
  if timer then
    timer:stop()
  end
end

return M
