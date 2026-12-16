-- Reopen the last session: `nvim` with no file arguments, inside a folder that
-- has a saved session, restores that folder's buffers and layout (like an IDE
-- reopening its last workspace). Folders without a session still get the
-- dashboard. Opt out for one run with `NVIM_NO_RESTORE=1 nvim`.
return {
  "folke/persistence.nvim",
  init = function()
    local group = vim.api.nvim_create_augroup("AutoRestoreSession", { clear = true })

    vim.api.nvim_create_autocmd("StdinReadPre", {
      group = group,
      callback = function()
        vim.g.started_with_stdin = true
      end,
    })

    vim.api.nvim_create_autocmd("VimEnter", {
      group = group,
      once = true,
      callback = function()
        if vim.env.NVIM_NO_RESTORE or vim.g.started_with_stdin or vim.fn.argc(-1) > 0 then
          return
        end
        -- $HOME is not a project; a session there would be a grab bag.
        if vim.uv.cwd() == vim.uv.os_homedir() then
          return
        end
        -- Load after startup finishes: sourced from inside VimEnter (even
        -- `nested`), restored buffers get no filetype, so no LSP or highlighting.
        vim.schedule(function()
          require("config.workspaces").load_session_for_cwd()
        end)
      end,
    })
  end,
}
