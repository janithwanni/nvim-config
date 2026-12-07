-- Quarto/Markdown comment strings.
-- The runtime rmd/quarto ftplugin sets `commentstring=# %s` (R Markdown legacy),
-- which makes gcc add `#` to prose. Markdown prose should use HTML comments,
-- while fenced R/Python/Julia/bash chunks should use `#`.
--
-- ts-comments resolves comment strings from the treesitter node under the
-- cursor, including injected languages, so mapping node roots by language gives
-- context-aware comments:
--   R/bash root = program, Python root = module, Julia root = source_file
--   Markdown prose falls through to the first entry, `<!-- %s -->`.
return {
  "folke/ts-comments.nvim",
  opts = function(_, opts)
    opts.lang = opts.lang or {}
    opts.lang.markdown = {
      "<!-- %s -->",
      program = "# %s",
      module = "# %s",
      source_file = "# %s",
    }
    -- The inline markdown tree is the deepest LanguageTree over prose.
    -- Without an entry here, vim.filetype.get_option returns nil for
    -- markdown_inline and Neovim falls back to the buffer commentstring
    -- (`# %s` from the runtime rmd ftplugin).
    opts.lang.markdown_inline = "<!-- %s -->"
    return opts
  end,
}
