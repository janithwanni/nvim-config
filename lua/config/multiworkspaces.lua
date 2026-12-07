-- Multi-root workspaces: one named entry containing several folders, restored
-- as a single session. LSP/cwd stay per-file/per-root; this only groups the
-- buffers and layout so a "workspace" can span more than one directory.
local M = {}

local datafile = vim.fn.stdpath("data") .. "/multi-workspaces.json"
local session_dir = vim.fn.stdpath("state") .. "/multi-workspaces"

local function read_all()
  local ok, lines = pcall(vim.fn.readfile, datafile)
  if not ok or #lines == 0 then
    return {}
  end

  local decoded, data = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not decoded or type(data) ~= "table" then
    vim.notify("multi-workspaces.json is invalid; starting with an empty list", vim.log.levels.WARN)
    return {}
  end
  return data
end

local function write_all(data)
  vim.fn.mkdir(vim.fn.fnamemodify(datafile, ":h"), "p")
  vim.fn.writefile({ vim.json.encode(data) }, datafile)
end

local function normalize(path)
  path = vim.fn.expand(path)
  return vim.fn.fnamemodify(path, ":p"):gsub("/+$", "")
end

local function sorted()
  local entries = {}
  for name, entry in pairs(read_all()) do
    entry.name = name
    entries[#entries + 1] = entry
  end
  table.sort(entries, function(a, b)
    local at, bt = tonumber(a.last_opened) or 0, tonumber(b.last_opened) or 0
    if at ~= bt then
      return at > bt
    end
    return a.name < b.name
  end)
  return entries
end

function M.list()
  return sorted()
end

function M.names()
  local names = {}
  for _, entry in ipairs(sorted()) do
    names[#names + 1] = entry.name
  end
  return names
end

function M.add(name, roots)
  name = vim.trim(name or "")
  if name == "" then
    vim.notify("Usage: :MWAdd <name> <path> [path...]", vim.log.levels.ERROR)
    return false
  end

  local paths = {}
  for _, root in ipairs(roots) do
    local path = normalize(root)
    if vim.fn.isdirectory(path) == 0 then
      vim.notify("Not a directory: " .. path, vim.log.levels.ERROR)
      return false
    end
    if not vim.tbl_contains(paths, path) then
      paths[#paths + 1] = path
    end
  end

  if #paths == 0 then
    vim.notify("Add at least one folder: :MWAdd <name> <path> [path...]", vim.log.levels.ERROR)
    return false
  end

  local data = read_all()
  local existing = data[name]
  data[name] = {
    roots = paths,
    primary = paths[1],
    session = (existing and existing.session)
      or (session_dir .. "/" .. vim.fn.sha256(name):sub(1, 12) .. ".vim"),
    last_opened = existing and existing.last_opened or 0,
  }
  write_all(data)
  vim.notify(
    string.format("%s multi-root workspace '%s' (%d folders)", existing and "Updated" or "Added", name, #paths),
    vim.log.levels.INFO
  )
  return true
end

function M.remove(name)
  local data = read_all()
  local entry = data[name]
  if not entry then
    vim.notify("No multi-root workspace named " .. name, vim.log.levels.WARN)
    return
  end

  if entry.session and vim.fn.filereadable(entry.session) == 1 then
    vim.fn.delete(entry.session)
  end
  data[name] = nil
  write_all(data)
  if vim.g.mw_active == name then
    vim.g.mw_active = nil
  end
  vim.notify("Removed multi-root workspace '" .. name .. "'", vim.log.levels.INFO)
end

function M.save_active()
  local name = vim.g.mw_active
  if not name or name == "" then
    return
  end

  local data = read_all()
  local entry = data[name]
  if not entry then
    vim.g.mw_active = nil
    return
  end

  vim.fn.mkdir(session_dir, "p")
  local ok, err = pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(entry.session))
  if not ok then
    vim.notify("Could not save multi-root session: " .. tostring(err), vim.log.levels.ERROR)
    return
  end

  entry.last_opened = os.time()
  data[name] = entry
  write_all(data)
end

function M.clear_active()
  vim.g.mw_active = nil
end

function M.open(name)
  local data = read_all()
  local entry = data[name]
  if not entry then
    vim.notify("No multi-root workspace named " .. tostring(name), vim.log.levels.WARN)
    return
  end
  if vim.fn.isdirectory(entry.primary) == 0 then
    vim.notify("Workspace primary folder is missing: " .. entry.primary, vim.log.levels.ERROR)
    return
  end

  -- Save the group we are leaving, then the normal single-root session.
  M.save_active()

  pcall(function()
    require("lazy").load({ plugins = { "persistence.nvim" } })
  end)
  local ok, persistence = pcall(require, "persistence")
  if ok then
    if not persistence.active() then
      pcall(persistence.setup, {})
    end
    pcall(persistence.save)
  end

  vim.cmd("cd " .. vim.fn.fnameescape(entry.primary))
  vim.g.mw_active = name

  if entry.session and vim.fn.filereadable(entry.session) == 1 then
    local restored, err = pcall(vim.cmd, "source " .. vim.fn.fnameescape(entry.session))
    if not restored then
      vim.notify("Could not restore multi-root session: " .. tostring(err), vim.log.levels.ERROR)
    end
  else
    vim.schedule(function()
      if vim.bo.buftype == "" and not vim.bo.modified then
        pcall(function()
          require("snacks").dashboard.open()
        end)
      end
    end)
  end

  -- A sourced session can restore globals/cwd; keep the group active.
  vim.g.mw_active = name
  entry.last_opened = os.time()
  data[name] = entry
  write_all(data)
end

function M.setup()
  if vim.g.mw_setup then
    return
  end
  vim.g.mw_setup = true

  vim.api.nvim_create_user_command("MWAdd", function(opts)
    M.add(opts.fargs[1], vim.list_slice(opts.fargs, 2))
  end, {
    nargs = "+",
    desc = "Add a multi-root workspace: :MWAdd name path1 [path2 ...]",
  })

  vim.api.nvim_create_user_command("MWRemove", function(opts)
    M.remove(opts.fargs[1])
  end, { nargs = 1, desc = "Remove a multi-root workspace" })

  vim.api.nvim_create_user_command("MWList", function()
    local entries = M.list()
    if #entries == 0 then
      vim.notify("No multi-root workspaces yet. Use :MWAdd name path1 path2", vim.log.levels.WARN)
      return
    end
    local lines = {}
    for _, entry in ipairs(entries) do
      lines[#lines + 1] = string.format("%s  ->  %s", entry.name, table.concat(entry.roots, "  "))
    end
    print(table.concat(lines, "\n"))
  end, { desc = "List multi-root workspaces" })

  vim.api.nvim_create_user_command("MWOpen", function(opts)
    local name = opts.fargs[1]
    if name then
      M.open(name)
      return
    end

    local names = M.names()
    if #names == 0 then
      vim.notify("No multi-root workspaces yet. Use :MWAdd name path1 path2", vim.log.levels.WARN)
      return
    end
    vim.ui.select(names, { prompt = "Open multi-root workspace:" }, function(choice)
      if choice then
        M.open(choice)
      end
    end)
  end, { nargs = "?", desc = "Open a multi-root workspace" })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    desc = "Save the active multi-root workspace session",
    callback = function()
      M.save_active()
    end,
  })
end

return M
