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
  path = vim.fn.fnamemodify(vim.fn.expand(path), ":p")
  return (path:gsub("/+$", ""))
end

local contains = vim.list_contains or vim.tbl_contains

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

-- Adding folders to an existing group appends them; it never drops the
-- folders that are already in it. Remove a single folder with :MWRemoveRoot.
function M.add(name, roots)
  name = vim.trim(name or "")
  if name == "" then
    vim.notify("Usage: :MWAdd <name> <path> [path...]", vim.log.levels.ERROR)
    return false
  end

  local data = read_all()
  local existing = data[name]
  local paths = {}
  if existing and type(existing.roots) == "table" then
    for _, root in ipairs(existing.roots) do
      local path = normalize(root)
      if not contains(paths, path) then
        paths[#paths + 1] = path
      end
    end
  end
  local before = #paths

  for _, root in ipairs(roots or {}) do
    local path = normalize(root)
    if vim.fn.isdirectory(path) == 0 then
      vim.notify("Not a directory: " .. path, vim.log.levels.ERROR)
      return false
    end
    if not contains(paths, path) then
      paths[#paths + 1] = path
    end
  end

  if #paths == 0 then
    vim.notify("Add at least one folder: :MWAdd <name> <path> [path...]", vim.log.levels.ERROR)
    return false
  end

  local primary = existing and existing.primary or nil
  if not primary or vim.fn.isdirectory(primary) == 0 then
    primary = paths[1]
  end

  data[name] = {
    roots = paths,
    primary = primary,
    session = (existing and existing.session)
      or (session_dir .. "/" .. vim.fn.sha256(name):sub(1, 12) .. ".vim"),
    last_opened = existing and existing.last_opened or 0,
  }
  write_all(data)

  local added = #paths - before
  local suffix = (existing and added > 0) and (" (+" .. added .. ")") or ""
  vim.notify(
    string.format(
      "%s multi-root workspace '%s' (%d folder%s)%s",
      existing and "Updated" or "Added",
      name,
      #paths,
      #paths == 1 and "" or "s",
      suffix
    ),
    vim.log.levels.INFO
  )
  return true
end

function M.remove(name)
  local data = read_all()
  local entry = data[name]
  if not entry then
    vim.notify("No multi-root workspace named " .. name, vim.log.levels.WARN)
    return false
  end

  if entry.session and vim.fn.filereadable(entry.session) == 1 then
    vim.fn.delete(entry.session)
  end
  data[name] = nil
  write_all(data)
  if vim.g.mw_active == name then
    vim.g.mw_active = nil
    require("config.workspaces").resume_session_autosave()
  end
  vim.notify("Removed multi-root workspace '" .. name .. "'", vim.log.levels.INFO)
  return true
end

--- Drop one folder from a group; removes the whole group when it was the last
--- folder. The optional `path` defaults to the current directory.
function M.remove_root(name, path)
  local data = read_all()
  local entry = data[name]
  if not entry then
    vim.notify("No multi-root workspace named " .. tostring(name), vim.log.levels.WARN)
    return false
  end

  local wanted = normalize(path or vim.fn.getcwd())
  local roots = {}
  local removed = false
  for _, root in ipairs(entry.roots or {}) do
    if normalize(root) == wanted then
      removed = true
    else
      roots[#roots + 1] = root
    end
  end

  if not removed then
    vim.notify(("'%s' is not a folder of '%s'"):format(wanted, name), vim.log.levels.WARN)
    return false
  end

  if #roots == 0 then
    return M.remove(name)
  end

  entry.roots = roots
  if not contains(roots, entry.primary) then
    entry.primary = roots[1]
  end
  data[name] = entry
  write_all(data)
  vim.notify(("Removed folder '%s' from '%s' (%d left)"):format(wanted, name, #roots), vim.log.levels.INFO)
  return true
end

--- Remove every multi-root group (and its session file).
function M.clear()
  local data = read_all()
  local names = vim.tbl_keys(data)
  if #names == 0 then
    vim.notify("No multi-root workspaces to clear", vim.log.levels.WARN)
    return
  end

  for _, entry in pairs(data) do
    if entry.session and vim.fn.filereadable(entry.session) == 1 then
      vim.fn.delete(entry.session)
    end
  end
  write_all({})

  if vim.g.mw_active then
    vim.g.mw_active = nil
    require("config.workspaces").resume_session_autosave()
  end
  vim.notify(
    ("Cleared %d multi-root workspace%s"):format(#names, #names == 1 and "" or "s"),
    vim.log.levels.INFO
  )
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
  if not entry.session then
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

  -- Skip folders that no longer exist instead of refusing to open the group.
  local declared = type(entry.roots) == "table" and entry.roots or {}
  local roots = {}
  local missing = {}
  for _, root in ipairs(declared) do
    if vim.fn.isdirectory(root) == 1 then
      roots[#roots + 1] = root
    else
      missing[#missing + 1] = root
    end
  end

  if #roots == 0 then
    vim.notify(
      ("None of the folders for '%s' exist: %s"):format(name, table.concat(declared, ", ")),
      vim.log.levels.ERROR
    )
    return
  end
  if #missing > 0 then
    vim.notify(
      ("Skipping missing folder%s for '%s': %s"):format(
        #missing == 1 and "" or "s",
        name,
        table.concat(missing, ", ")
      ),
      vim.log.levels.WARN
    )
  end

  entry.roots = roots
  if not contains(roots, entry.primary) then
    entry.primary = roots[1]
  end

  -- Save the group we are leaving, then the normal single-root session. A
  -- group's own session must never masquerade as its primary folder's session.
  local was_multi = vim.g.mw_active ~= nil
  M.save_active()
  if not was_multi then
    require("config.workspaces").save_session_for_cwd()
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

  -- A sourced session can restore globals/cwd; keep the group active, and keep
  -- persistence.nvim from saving the group as the primary folder's session.
  vim.g.mw_active = name
  require("config.workspaces").suspend_session_autosave()

  entry.last_opened = os.time()
  data = read_all()
  data[name] = entry
  write_all(data)
end

--- Change the current folder to one of the active group's roots. Pickers,
--- grep and the file explorer follow the folder, so this is how you search a
--- secondary folder of a multi-root workspace.
function M.cd(target)
  local name = vim.g.mw_active
  local entry = name and read_all()[name]
  if not entry or type(entry.roots) ~= "table" or #entry.roots == 0 then
    vim.notify("No multi-root workspace is active; open one with :MWOpen", vim.log.levels.WARN)
    return
  end

  local function change(root)
    vim.cmd("cd " .. vim.fn.fnameescape(root))
    vim.notify("Folder: " .. vim.fn.fnamemodify(root, ":~"), vim.log.levels.INFO)
  end

  if not target or target == "" then
    vim.ui.select(entry.roots, {
      prompt = "Change folder to:",
      format_item = function(root)
        return vim.fn.fnamemodify(root, ":~")
      end,
    }, function(choice)
      if choice then
        change(choice)
      end
    end)
    return
  end

  local wanted = normalize(target)
  local match
  for _, root in ipairs(entry.roots) do
    if normalize(root) == wanted or vim.fs.basename(root) == target then
      match = root
      break
    end
  end

  if not match then
    vim.notify(
      ("'%s' is not a folder of '%s'. Folders: %s"):format(target, name, table.concat(entry.roots, ", ")),
      vim.log.levels.WARN
    )
    return
  end
  change(match)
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
    desc = "Add folders to a multi-root workspace: :MWAdd name path1 [path2 ...]",
    complete = function(arglead, cmdline)
      if #vim.split(vim.trim(cmdline), "%s+") >= 3 then
        return vim.fn.getcompletion(arglead, "dir")
      end
      return {}
    end,
  })

  vim.api.nvim_create_user_command("MWRemove", function(opts)
    M.remove(opts.fargs[1])
  end, { nargs = 1, desc = "Remove a multi-root workspace" })

  vim.api.nvim_create_user_command("MWRemoveRoot", function(opts)
    M.remove_root(opts.fargs[1], opts.fargs[2])
  end, {
    nargs = "+",
    desc = "Remove one folder from a multi-root workspace",
    complete = "dir",
  })

  vim.api.nvim_create_user_command("MWClear", function()
    M.clear()
  end, { desc = "Remove all multi-root workspaces" })

  vim.api.nvim_create_user_command("MWCd", function(opts)
    M.cd(opts.fargs[1])
  end, {
    nargs = "?",
    desc = "Change the active multi-root workspace's folder",
    complete = function(lead)
      local data = read_all()
      local entry = vim.g.mw_active and data[vim.g.mw_active]
      local names = {}
      for _, root in ipairs(entry and entry.roots or {}) do
        local base = vim.fs.basename(root)
        if lead == "" or vim.startswith(base, lead) then
          names[#names + 1] = base
        end
      end
      return names
    end,
  })

  vim.api.nvim_create_user_command("MWList", function()
    local entries = M.list()
    if #entries == 0 then
      vim.notify("No multi-root workspaces yet. Use :MWAdd name path1 path2", vim.log.levels.WARN)
      return
    end
    local lines = {}
    for _, entry in ipairs(entries) do
      lines[#lines + 1] = string.format(
        "%s%s  ->  %s",
        entry.name == vim.g.mw_active and "* " or "  ",
        entry.name,
        table.concat(entry.roots, "  ")
      )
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
