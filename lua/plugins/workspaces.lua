-- Workspaces: switch between project folders in a single Neovim session.
-- Each workspace keeps its own session (open buffers, layout, tabs), so you do
-- not need to leave Neovim or juggle multiple terminals.
return {
  "natecraddock/workspaces.nvim",
  cmd = {
    "WorkspacesAdd",
    "WorkspacesAddDir",
    "WorkspacesAddTree",
    "WorkspacesRemove",
    "WorkspacesRemoveDir",
    "WorkspacesRename",
    "WorkspacesList",
    "WorkspacesListDirs",
    "WorkspacesOpen",
    "WorkspacesSyncDirs",
  },
  init = function()
    require("config.multiworkspaces").setup()
    require("config.workspaces").setup()
  end,
  keys = {
    {
      "<leader>fw",
      function()
        local workspaces = require("workspaces")
        local multi = require("config.multiworkspaces")
        local list = workspaces.get()
        local groups = multi.list()
        if #list == 0 and #groups == 0 then
          vim.notify("No workspaces yet. Press <leader>fW to add the current folder.", vim.log.levels.WARN)
          return
        end

        local items = {}
        for _, workspace in ipairs(list) do
          items[#items + 1] = {
            text = string.format("%-28s %s", workspace.name, vim.fn.fnamemodify(workspace.path, ":~")),
            name = workspace.name,
            kind = "single",
            path = workspace.path,
          }
        end
        for _, group in ipairs(groups) do
          local roots = vim.tbl_map(function(root)
            return vim.fn.fnamemodify(root, ":~")
          end, group.roots)
          items[#items + 1] = {
            text = string.format("%-28s [multi] %s", group.name, table.concat(roots, "  ")),
            name = group.name,
            kind = "multi",
          }
        end

        require("snacks").picker.pick({
          title = "Workspaces",
          items = items,
          format = "text",
          confirm = function(picker, item)
            picker:close()
            if item then
              if item.kind == "multi" then
                multi.open(item.name)
              else
                workspaces.open(item.name)
              end
            end
          end,
        })
      end,
      desc = "Switch workspace",
    },
    {
      "<leader>fW",
      function()
        require("lazy").load({ plugins = { "workspaces.nvim" } })
        local ok, util = pcall(require, "lazyvim.util")
        local root = (ok and util.root()) or vim.fn.getcwd()
        require("config.workspaces").add_dir(root)
      end,
      desc = "Add project root as workspace",
    },
  },
  opts = {
    sort = true,
    mru_sort = true,
    auto_open = false,
    notify_info = false,
    hooks = {
      -- Save the workspace we are leaving before changing directory.
      open_pre = {
        function()
          local multi = require("config.multiworkspaces")
          -- Save a multi-root group before leaving it, then clear the marker so
          -- the normal single-root persistence hook takes over.
          local was_multi = vim.g.mw_active ~= nil
          multi.save_active()
          vim.g.mw_active = nil

          -- Only a single-folder workspace has a persistence.nvim session to
          -- save. Saving while a group is active would store the group's
          -- buffers as its primary folder's session.
          if not was_multi then
            require("config.workspaces").save_session_for_cwd()
          end
        end,
      },
      -- After changing directory, restore that workspace's session.
      open = {
        function()
          if require("config.workspaces").load_session_for_cwd() then
            return
          end

          -- No session yet: show the dashboard instead of an empty buffer.
          vim.schedule(function()
            if vim.api.nvim_buf_get_name(0) == "" and vim.bo.buftype == "" then
              pcall(function()
                require("snacks").dashboard.open()
              end)
            end
          end)
        end,
      },
    },
  },
  config = function(_, opts)
    local workspaces = require("workspaces")

    -- Seed a useful first list on a fresh install, then never touch it again.
    local datafile = opts.path or (vim.fn.stdpath("data") .. "/workspaces")
    local first_run = vim.fn.filereadable(datafile) == 0

    workspaces.setup(opts)

    -- Replace the plugin's directory commands after it has defined them.
    require("config.workspaces").setup_dir_commands()

    if not first_run then
      return
    end

    local markers = {
      ".git",
      "pyproject.toml",
      "package.json",
      "Cargo.toml",
      "go.mod",
      "DESCRIPTION",
      "renv.lock",
      "_quarto.yml",
      "quarto.toml",
      "Project.toml",
      "docker-compose.yml",
      "compose.yml",
    }

    local function is_project(dir)
      for _, marker in ipairs(markers) do
        if vim.fn.isdirectory(dir .. "/" .. marker) == 1 or vim.fn.filereadable(dir .. "/" .. marker) == 1 then
          return true
        end
      end
      return #vim.fn.glob(dir .. "/*.Rproj", false, true) > 0
    end

    local existing_names = {}
    local existing_paths = {}
    for _, workspace in ipairs(workspaces.get()) do
      existing_names[workspace.name] = true
      existing_paths[vim.fn.fnamemodify(workspace.path, ":p")] = true
    end

    local function add(dir)
      local path = vim.fn.fnamemodify(dir, ":p"):gsub("/+$", "")
      if existing_paths[path] then
        return
      end

      local name = vim.fs.basename(path)
      if existing_names[name] then
        name = vim.fs.basename(vim.fs.dirname(path)) .. "-" .. name
      end

      workspaces.add(path, name)
      existing_names[name] = true
      existing_paths[path] = true
    end

    -- Common project roots. Missing folders are ignored.
    local roots = {
      "~/hacky-assistant",
      "~/Desktop",
      "~/Documents",
      "~/Documents/GitHub",
      "~/code",
      "~/projects",
      "~/src",
      "~/dev",
      "~/repos",
      "~/work",
    }

    for _, root in ipairs(roots) do
      root = vim.fn.expand(root)
      if vim.fn.isdirectory(root) == 1 then
        if is_project(root) then
          add(root)
        end
        for _, child in ipairs(vim.fn.glob(root .. "/*", false, true)) do
          if vim.fn.isdirectory(child) == 1 and is_project(child) then
            add(child)
          end
        end
      end
    end
  end,
}
