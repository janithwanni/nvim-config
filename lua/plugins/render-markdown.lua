-- In-buffer rendering for prose: Unicode LaTeX (inline `$…$` and block `$$…$$`),
-- heading icons, aligned pipe tables, code-fence labels, bullets, checkboxes.
-- Rendering is done with extmarks, so the underlying text stays selectable and
-- the file is never modified. Requires a LaTeX→Unicode converter on PATH:
--   uv tool install pylatexenc   # provides latex2text
return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown", "quarto", "rmarkdown", "rmd" },
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    -- .qmd/.Rmd parse as markdown; `rmd` covers buffers that keep the rmd
    -- filetype (e.g. from other tooling) before the remap below applies.
    file_types = { "markdown", "quarto", "rmarkdown", "rmd" },

    latex = {
      enabled = true,
      -- First executable wins. latex2text comes from pylatexenc; utftex is the
      -- fallback if it is ever installed.
      converter = { "latex2text", "utftex" },
      inline = true,
      block = true,
      -- "center" keeps formulas in the text column; switch to "above" if you
      -- want the raw TeX to stay visible on the line above the rendering.
      position = "center",
    },

    heading = {
      enabled = true,
      position = "inline",
      width = "block",
    },

    pipe_table = {
      enabled = true,
      preset = "round",
    },

    code = {
      enabled = true,
      language_icon = true,
      language_name = false,
    },
  },
}
