-- QoL patches: tests, debugging, venv selection, and one motion plugin.
return {
  -- Leap is the motion plugin wired up in lua/config/keymaps.lua; flash's
  -- s/S mappings would duplicate it.
  { "folke/flash.nvim", enabled = false },

  -- Telescope is no longer used (custom pickers moved to the Snacks picker,
  -- which is LazyVim's default).
  { "nvim-telescope/telescope.nvim", enabled = false },

  -- Neotest adapters for Python and R (test.core extra provides Neotest).
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "nvim-neotest/neotest-python",
      "shunsambongi/neotest-testthat",
    },
    opts = {
      adapters = {
        ["neotest-python"] = { runner = "pytest" },
        ["neotest-testthat"] = {},
      },
    },
  },

  -- Python debugging (dap.core extra provides nvim-dap).
  {
    "mfussenegger/nvim-dap",
    optional = true,
    dependencies = {
      {
        "mfussenegger/nvim-dap-python",
        config = function()
          require("dap-python").setup("debugpy-adapter")
        end,
      },
    },
  },

  -- Pick the virtualenv for Python projects.
  {
    "linux-cultist/venv-selector.nvim",
    cmd = "VenvSelect",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = { { "<leader>cv", "<cmd>VenvSelect<cr>", desc = "Select VirtualEnv", ft = "python" } },
    opts = {},
  },

  -- Adapter used by nvim-dap-python above.
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "debugpy" } },
  },
}
