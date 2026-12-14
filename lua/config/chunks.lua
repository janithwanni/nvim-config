-- Chunk helpers for Quarto/R Markdown buffers.
--
-- Everything here is tree-sitter based, so it works for any chunk language
-- (`{r}`, `{python}`, `{julia}`, `{bash}`, `{ojs}`, …) and for both ``` and ~~~
-- fences, instead of matching the literal ```` ```{r} ```` prefix.
local M = {}

local WARN = vim.log.levels.WARN

---@param bufnr integer
---@return vim.treesitter.LanguageTree|nil
local function get_parser(bufnr)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "markdown")
  if not ok or not parser then
    vim.notify("No markdown tree-sitter parser for this buffer", WARN)
    return nil
  end
  return parser
end

--- 0-based row range covered by a `code_fence_content` node.
---@param range integer[] result of `node:range()`
---@return integer, integer inclusive start/end rows
local function content_rows(range)
  local srow, _, erow, ecol = range[1], range[2], range[3], range[4]
  local last = (ecol == 0 and erow > srow) and (erow - 1) or erow
  return srow, last
end

--- All fenced code blocks in the buffer, ordered top to bottom.
---@param bufnr integer|nil
---@return { start_row: integer, end_row: integer, content: integer[]|nil }[]
function M.blocks(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local parser = get_parser(bufnr)
  if not parser then
    return {}
  end

  local query = vim.treesitter.query.parse("markdown", "(fenced_code_block) @fence")
  local blocks = {}
  for _, tree in ipairs(parser:parse()) do
    for _, node in query:iter_captures(tree:root(), bufnr, 0, -1) do
      local srow, _, erow = node:range()
      local content
      for child in node:iter_children() do
        if child:type() == "code_fence_content" then
          content = { child:range() }
          break
        end
      end
      blocks[#blocks + 1] = { start_row = srow, end_row = erow, content = content }
    end
  end
  table.sort(blocks, function(a, b)
    return a.start_row < b.start_row
  end)
  return blocks
end

--- The block the cursor is inside, if any.
---@param bufnr integer|nil
---@return table|nil
function M.current_block(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  for _, block in ipairs(M.blocks(bufnr)) do
    if row >= block.start_row and row <= block.end_row then
      return block
    end
  end
end

--- Source text of one block (without the fences).
---@param block table
---@param bufnr integer|nil
---@return string
function M.text(block, bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not block.content then
    return ""
  end
  local first, last = content_rows(block.content)
  return table.concat(vim.api.nvim_buf_get_lines(bufnr, first, last + 1, false), "\n")
end

local function send(text)
  if text == "" then
    vim.notify("Chunk is empty", WARN)
    return
  end
  if vim.fn.exists("*slime#send") == 0 then
    vim.notify("vim-slime is not loaded", WARN)
    return
  end
  vim.fn["slime#send"](text .. "\n")
end

--- Send the chunk under the cursor (in any language) to the REPL.
function M.send()
  local block = M.current_block()
  if not block then
    vim.notify("Cursor is not inside a code chunk", WARN)
    return
  end
  send(M.text(block))
end

--- Send every chunk in the buffer, top to bottom.
function M.send_all()
  local blocks = M.blocks()
  if #blocks == 0 then
    vim.notify("No code chunks in this buffer", WARN)
    return
  end
  for _, block in ipairs(blocks) do
    local text = M.text(block)
    if text ~= "" then
      vim.fn["slime#send"](text .. "\n")
    end
  end
end

local function jump(direction, count)
  local bufnr = vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local blocks = M.blocks(bufnr)
  local moved = false

  for _ = 1, count do
    local target
    if direction > 0 then
      for _, block in ipairs(blocks) do
        if block.start_row > row then
          target = block
          break
        end
      end
    else
      for i = #blocks, 1, -1 do
        if blocks[i].start_row < row then
          target = blocks[i]
          break
        end
      end
    end
    if not target then
      break -- fewer chunks than requested: keep the last position reached
    end
    row = target.start_row
    moved = true
  end

  if moved then
    vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
  end
end

--- Jump to the next chunk's opening fence.
---@param count integer|nil
function M.next(count)
  jump(1, count or 1)
end

--- Jump to the previous chunk's opening fence.
---@param count integer|nil
function M.prev(count)
  jump(-1, count or 1)
end

--- Insert a new chunk below the cursor line and enter insert mode.
function M.insert()
  vim.ui.select({ "r", "python", "julia", "bash", "ojs" }, { prompt = "Chunk language" }, function(lang)
    if not lang then
      return
    end
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, row, row, false, { "```{" .. lang .. "}", "", "```" })
    vim.api.nvim_win_set_cursor(0, { row + 2, 0 })
    vim.cmd("startinsert!")
  end)
end

return M
