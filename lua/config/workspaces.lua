-- Helpers layered on top of workspaces.nvim.
--
-- workspaces.nvim's own :WorkspacesAddDir registers every subfolder of a
-- directory (including .git, .vscode, _manuscript, ...). That floods the
-- workspace list, so this module re-binds the dir commands to "add exactly
-- this folder" and adds :WorkspacesClear.
--
-- It also centralises the persistence.nvim calls used when switching, so a
-- multi-root group can never overwrite the session of its primary folder.
local M = {}

local function workspaces()
  return require("workspaces")
end

-- Keep in sync with the `path` option in lua/plugins/workspaces.lua.
local function datafile()
  return vim.fn.stdpath("data") .. "/workspaces"
end

local function normalize(path)
  path = vim.fn.fnamemodify(vim.fn.expand(path), ":p")
  return (path:gsub("/+$", ""))
end

--- Number of registered single-folder workspaces.
function M.count()
  local ok, lines = pcall(vim.fn.readfile, datafile())
  if not ok then
    return 0
  end
  local count = 0
  for _, line in ipairs(lines) do
    if line ~= "" then
      count = count + 1
    end
  end
  return count
end

--- Remove every single-folder workspace from the list.
--- The data file is emptied instead of deleted so the first-run project scan
--- does not repopulate it on the next start. Per-folder sessions are kept.
function M.clear()
  local count = M.count()
  if count == 0 then
    vim.notify("The workspace list is already empty", vim.log.levels.WARN)
    return
  end
  vim.fn.mkdir(vim.fn.fnamemodify(datafile(), ":h"), "p")
  vim.fn.writefile({}, datafile())
  vim.notify(
    ("Cleared %d workspace%s (folder sessions kept)"):format(count, count == 1 and "" or "s"),
    vim.log.levels.INFO
  )
end

--- Add one folder as a single workspace, ignoring its subfolders.
--- Accepts several folders; each becomes its own workspace.
function M.add_dir(...)
  local dirs = { ... }
  if #dirs == 0 then
    dirs = { vim.fn.getcwd() }
  end

  local added = 0
  for _, dir in ipairs(dirs) do
    local path = normalize(dir)
    if vim.fn.isdirectory(path) == 0 then
      vim.notify("Not a directory: " .. path, vim.log.levels.ERROR)
    else
      workspaces().add(path)
      added = added + 1
    end
  end
  return added > 0
end

--- Remove the workspace registered for a folder (default: current folder).
function M.remove_dir(dir)
  local path = normalize(dir or vim.fn.getcwd())
  for _, workspace in ipairs(workspaces().get()) do
    if normalize(workspace.path) == path then
      workspaces().remove(workspace.name)
      return true
    end
  end
  vim.notify("No workspace registered for " .. path, vim.log.levels.WARN)
  return false
end

-- persistence.nvim integration -------------------------------------------------

local function persistence()
  pcall(function()
    require("lazy").load({ plugins = { "persistence.nvim" } })
  end)
  local ok, plugin = pcall(require, "persistence")
  return ok and plugin or nil
end

--- Save the current folder's session, but never while a multi-root group is
--- active: the group has its own session file and must not clobber the
--- single-folder session of its primary folder.
function M.save_session_for_cwd()
  if vim.g.mw_active then
    return
  end
  local plugin = persistence()
  if not plugin then
    return
  end
  if not plugin.active() then
    pcall(plugin.setup, {})
  end
  pcall(plugin.save)
end

--- Restore the current folder's session (also re-enables persistence's
--- automatic save-on-quit if it was suspended while a group was active).
function M.load_session_for_cwd()
  local plugin = persistence()
  if not plugin then
    return false
  end
  if not plugin.active() then
    pcall(plugin.setup, {})
  end
  if vim.fn.filereadable(plugin.current()) == 0 then
    return false
  end
  return (pcall(plugin.load))
end

--- Stop persistence.nvim from saving on quit (used while a group is active).
function M.suspend_session_autosave()
  local plugin = persistence()
  if plugin then
    pcall(plugin.stop)
  end
end

--- Re-enable persistence.nvim's save-on-quit.
function M.resume_session_autosave()
  local plugin = persistence()
  if plugin and not plugin.active() then
    pcall(plugin.setup, {})
  end
end

-- user commands ---------------------------------------------------------------

--- Available at startup: does not need the plugin to be loaded.
function M.setup()
  vim.api.nvim_create_user_command("WorkspacesClear", function()
    M.clear()
  end, { desc = "Remove every workspace from the list", force = true })
end

--- Must run after workspaces.setup(): replaces the plugin's directory commands.
function M.setup_dir_commands()
  vim.api.nvim_create_user_command("WorkspacesAddDir", function(opts)
    M.add_dir(unpack(opts.fargs))
  end, {
    desc = "Add a folder as one workspace (does not add its subfolders)",
    nargs = "*",
    complete = "dir",
    force = true,
  })

  vim.api.nvim_create_user_command("WorkspacesRemoveDir", function(opts)
    M.remove_dir(opts.fargs[1])
  end, {
    desc = "Remove the workspace registered for a folder",
    nargs = "?",
    complete = "dir",
    force = true,
  })

  -- The plugin's own bulk behaviour stays available under an honest name.
  vim.api.nvim_create_user_command("WorkspacesAddTree", function(opts)
    workspaces().add_dir(opts.fargs[1] or vim.fn.getcwd())
  end, {
    desc = "Add a folder and register every subfolder as a workspace",
    nargs = "?",
    complete = "dir",
    force = true,
  })

  vim.api.nvim_create_user_command("WorkspacesSyncDirs", function()
    vim.notify(
      "Directory workspaces are no longer used; use :WorkspacesAddTree to add subfolders in bulk",
      vim.log.levels.WARN
    )
  end, { desc = "Deprecated: directory workspaces are no longer used", force = true })
end

return M
