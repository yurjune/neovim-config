-- List item editing: checkboxes, and demote/promote to CommonMark nesting columns.
-- bullets.vim shifts by 'shiftwidth', which leaves a child of "1. " at 2 spaces, short of the 3 that CommonMark
-- needs. These wrappers set 'shiftwidth' to the exact distance for one shift, so bullets.vim still converts the
-- marker but lands the item on the right column.
local M = {}

-- Returns the item's indent and the column where its content starts, or nil when the line is not a list item.
local function parse_item(line)
  local indent, marker, rest = line:match("^(%s*)([-+*])(.*)$")
  if not indent then
    indent, marker, rest = line:match("^(%s*)(%d+[.)])(.*)$")
  end
  if not indent or not (rest == "" or rest:match("^%s")) then
    return nil
  end

  -- CommonMark: an item with no text or 5+ spaces after the marker has its content one space after the marker.
  local spacing = #rest:match("^%s*")
  if spacing == #rest or spacing > 4 then
    spacing = 1
  end
  return { indent = #indent, content = #indent + #marker + spacing }
end

-- Walks up from the line above lnum to the nearest item that is not nested deeper than max_indent.
local function nearest_item(lnum, max_indent)
  for l = lnum - 1, 1, -1 do
    local line = vim.fn.getline(l)
    local item = parse_item(line)
    if item and item.indent <= max_indent then
      return item
    end
    if not item and line:match("^%S") then
      return nil -- a top-level paragraph ends the list
    end
  end
end

-- Distance to the content column of the previous sibling: the column that nests lnum under it.
local function demote_distance(lnum)
  local indent = vim.fn.indent(lnum)
  local sibling = nearest_item(lnum, indent)
  if sibling and sibling.indent == indent then
    return sibling.content - indent
  end
end

-- Distance back to the parent's indent: the column that makes lnum the parent's sibling.
local function promote_distance(lnum)
  local indent = vim.fn.indent(lnum)
  local parent = indent > 0 and nearest_item(lnum, indent - 1)
  if parent then
    return indent - parent.indent
  end
end

-- Runs a bullets.vim command with 'shiftwidth' set to distance; nil keeps the plain shiftwidth step.
local function shift(cmd, distance)
  if not distance or distance <= 0 then
    vim.cmd(cmd)
    return
  end
  local shiftwidth = vim.bo.shiftwidth
  vim.bo.shiftwidth = distance
  local ok, err = pcall(vim.cmd, cmd)
  vim.bo.shiftwidth = shiftwidth
  if not ok then
    error(err, 0)
  end
end

-- Turns the current line into a checkbox item; an existing checkbox is left alone (bullets.vim toggles it).
-- A list item, bulleted or numbered, gets "[ ] " at its content column; any other line becomes a new "- [ ] " item.
function M.create_checkbox()
  local line = vim.api.nvim_get_current_line()
  local item = parse_item(line)
  if not item then
    local indent, text = line:match("^(%s*)(.*)$")
    vim.api.nvim_set_current_line(indent .. "- [ ] " .. text)
    return
  end

  local text = line:sub(item.content + 1)
  local markers = (vim.g.bullets_checkbox_markers or " .oOX"):gsub("[%%%]%^%-]", "%%%0")
  local checkbox = "^%[[" .. markers .. "xX]?%]"
  if text:match(checkbox .. "%s") or text:match(checkbox .. "$") then
    return
  end

  -- An empty item such as "1." has no space before its content column yet.
  local head = line:sub(1, item.content)
  head = head .. string.rep(" ", item.content - #head)
  vim.api.nvim_set_current_line(head .. "[ ] " .. text)
end

-- bullets.vim keeps the cursor on the same character, so these serve insert mode as well.
function M.demote()
  shift("BulletDemote", demote_distance(vim.fn.line(".")))
end

function M.promote()
  shift("BulletPromote", promote_distance(vim.fn.line(".")))
end

local saved_shiftwidth

function M.restore_shiftwidth()
  if saved_shiftwidth then
    vim.bo.shiftwidth = saved_shiftwidth
    saved_shiftwidth = nil
  end
end

-- For an <expr> mapping of bullets.vim's newline. After an item ending in ":" bullets.vim nests the new item with one
-- 'shiftwidth' step, so that step is set to the item's content offset until the newline has run.
function M.newline()
  local keys = "<Plug>(bullets-newline)"
  local line = vim.api.nvim_get_current_line()
  local item = parse_item(line)
  if item and (line:match(":$") or line:match("：$")) then
    saved_shiftwidth = vim.bo.shiftwidth
    vim.bo.shiftwidth = item.content - item.indent
    keys = keys .. "<Cmd>lua require('etc.markdown.lists').restore_shiftwidth()<CR>"
  end
  return vim.keycode(keys)
end

-- A selection moves as one block by the distance its first line needs, which keeps nested children in place.
function M.demote_visual()
  shift("'<,'>BulletDemoteVisual", demote_distance(vim.fn.line("'<")))
end

function M.promote_visual()
  shift("'<,'>BulletPromoteVisual", promote_distance(vim.fn.line("'<")))
end

return M
