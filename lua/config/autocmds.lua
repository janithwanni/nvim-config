-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- `.Rmd`/`.rmd` are detected as the `rmd` filetype, which has no tree-sitter
-- parser, ftplugin, or autocmd coverage in this config (they would silently
-- lose highlighting and chunk tooling). Quarto is the right fit: same Pandoc
-- constructs, and `quarto` is registered to the markdown parser below.
-- This runs before the first buffer is read (LazyVim loads config.autocmds ahead
-- of file arguments), so `nvim file.Rmd` is detected as Quarto from the start.
vim.filetype.add({ extension = { Rmd = "quarto", rmd = "quarto" } })

-- Comment each line with its own language's comment syntax. A single visual
-- selection can span prose (`<!-- -->`), R/Python chunks (`#`), and HTML chunks,
-- so Neovim's built-in `gc` (one commentstring for the whole range) is wrong
-- here. Fenced-code delimiters are left untouched so chunks stay intact.
local function toggle_comment_lines(first, last)
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "", { error = false })
  local function lang_at(row)
    if not ok or not parser then
      return nil
    end
    local text = vim.fn.getline(row + 1)
    local col = (text:find("%S") or 1) - 1
    local ok2, lang_tree = pcall(parser.language_for_range, parser, { row, col, row, col + 1 })
    return ok2 and lang_tree and lang_tree:lang() or nil
  end

  local edited = false
  for row = first, last do
    local line = vim.fn.getline(row)
    if line:match("%S") and not line:match("^%s*```") and not line:match("^%s*~~~") then
      local indent, body = line:match("^(%s*)(.*)$")
      local lang = lang_at(row - 1)
      local hash = lang == "r" or lang == "python" or lang == "julia" or lang == "bash" or lang == "sh"
      local new
      if hash then
        local stripped = body:match("^#%s?(.*)$")
        new = stripped and (indent .. stripped) or (indent .. "# " .. body)
      else
        local inner = body:match("^<!%-%-%s?(.-)%s?%-%->$")
        new = inner and (indent .. inner) or (indent .. "<!-- " .. body .. " -->")
      end
      if edited then
        pcall(vim.cmd, "undojoin")
      end
      vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new })
      edited = true
    end
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "quarto", "rmarkdown", "rmd", "markdown" },
  callback = function(args)
    vim.opt_local.foldmethod = "manual" -- or "indent"
    vim.opt_local.spell = true

    -- Prose is HTML-commented; language chunks are handled per line by
    -- toggle_comment_lines (and by ts-comments), so the buffer-wide fallback
    -- should match prose rather than the last chunk language.
    if args.match ~= "markdown" then
      vim.bo[args.buf].commentstring = "<!-- %s -->"
    end

    -- Prose, not code: no ticking relative numbers in the gutter, and wrapped
    -- paragraphs keep their indent so the eye can find the continuation line.
    vim.opt_local.relativenumber = false
    vim.opt_local.number = true
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.showbreak = "  "
    vim.opt_local.list = false

    vim.keymap.set("n", "gcc", function()
      local first = vim.fn.line(".")
      toggle_comment_lines(first, first + vim.v.count1 - 1)
      vim.api.nvim_win_set_cursor(0, { first, 0 })
    end, { buffer = args.buf, desc = "Toggle comment line" })

    vim.keymap.set("x", "gc", function()
      local first = math.min(vim.fn.line("v"), vim.fn.line("."))
      local last = math.max(vim.fn.line("v"), vim.fn.line("."))
      vim.cmd("normal! \27")
      toggle_comment_lines(first, last)
      vim.api.nvim_win_set_cursor(0, { first, 0 })
    end, { buffer = args.buf, desc = "Toggle comment lines by language" })
  end,
})

-- otter.nvim's in-process LSP (the Quarto chunk proxy) breaks the RPC contract:
-- its `request` returns nothing instead of `success, request_id`, and its
-- reply arrives later. Neovim then reports the request as never sent, so the
-- Snacks LSP pickers (gd, gr, symbols, ...) stop waiting and finish early, and
-- otter's late reply raises "Finder yielded after done". Wrap it so each
-- request returns an id, signals completion once, and replies only once
-- (buf_request can reply per chunk server). Remove once otter fixes it upstream.
local function patch_otter_rpc(client)
  if not client or not client.name:match("^otter%-ls") or client._otter_rpc_patched then
    return
  end
  client._otter_rpc_patched = true
  local rpc = client.rpc
  local request = rpc.request
  local next_id = 0
  rpc.request = function(method, params, handler, notify_reply_callback)
    next_id = next_id + 1
    local id = next_id
    local replied = false
    request(method, params, function(err, result)
      if replied then
        return
      end
      replied = true
      if notify_reply_callback then
        notify_reply_callback(id)
      end
      if handler then
        handler(err, result, id)
      end
    end)
    return true, id
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    patch_otter_rpc(vim.lsp.get_client_by_id(args.data.client_id))
  end,
})
for _, client in ipairs(vim.lsp.get_clients()) do
  patch_otter_rpc(client)
end

-- R formatting is handled by conform/air for R files and by injected/air for
-- Quarto chunks. r_language_server's whole-document formatter would otherwise
-- run against .qmd files, so turn its formatting capabilities off.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "r_language_server" then
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end
  end,
})
