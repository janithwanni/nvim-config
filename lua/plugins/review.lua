-- Code review: walk through whole changesets side by side.
-- gitsigns/snacks already cover single hunks and files (<leader>gh*, <leader>gd);
-- diffview adds the multi-file view: working tree, branch vs main, history.
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Review changes (diffview)" },
      { "<leader>gV", "<cmd>DiffviewOpen origin/HEAD...HEAD<cr>", desc = "Review branch vs origin" },
      { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (diffview)" },
      { "<leader>gR", "<cmd>DiffviewFileHistory<cr>", desc = "Repo history (diffview)" },
    },
    opts = {
      enhanced_diff_hl = true,
      keymaps = {
        view = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } } },
        file_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } } },
        file_history_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } } },
      },
    },
  },

  -- Merge conflicts: highlights <<<<<<< / >>>>>>> blocks and adds
  -- "accept ours / theirs / both" keys, only in buffers that have a conflict.
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    event = "LazyFile",
    keys = {
      { "<leader>gx", "<cmd>GitConflictListQf<cr>", desc = "List merge conflicts" },
    },
    opts = {
      default_mappings = {
        ours = "co",
        theirs = "ct",
        both = "cb",
        none = "c0",
        next = "]x",
        prev = "[x",
      },
      -- Must stay false: true calls vim.diagnostic.disable(), which Neovim 0.12
      -- removed, and the plugin then errors on every conflicted file.
      disable_diagnostics = false,
    },
  },
}
