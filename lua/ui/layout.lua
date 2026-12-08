-- Choose a UI layout that fits the current Neovim window size.
-- The layout is selected by the number of available columns.
local layouts = {
  compact = {
    sidebar = { 14, 28, 42, 56 },
    sidekick = 48,
    toggleterm = {
      width = 150,
      height = 30,
    },
  },
  medium = {
    sidebar = { 17, 34, 51, 68 },
    sidekick = 55,
    toggleterm = {
      width = 170,
      height = 32,
    },
  },
  wide = {
    sidebar = { 20, 40, 60, 80 },
    sidekick = 70,
    toggleterm = {
      width = 180,
      height = 36,
    },
  },
}

-- Measured column counts used to choose these ranges: layout.md
local function layout_name(columns)
  if columns <= 200 then
    return "compact"
  elseif columns <= 230 then
    return "medium"
  end
  return "wide"
end

local name = layout_name(vim.o.columns)
-- Consumers keep this table across layout changes.
local selected_layout = vim.deepcopy(layouts[name])
vim.g.SidebarWidth = vim.g.SidebarWidth or selected_layout.sidebar[2]

function selected_layout.sidebar_width()
  return vim.g.SidebarWidth
end

function selected_layout.set_sidebar_width(width)
  vim.g.SidebarWidth = width
end

local function ghostty_font_size()
  -- show-config reads the config file, so window zoom is not reflected.
  local config = vim.system({ "ghostty", "+show-config" }, { text = true }):wait().stdout or ""
  return config:match("\nfont%-size = ([^\n]+)") or config:match("^font%-size = ([^\n]+)") or "unknown"
end

local function layout_size_lines(layout, sidebar_width)
  local lines = {}
  if vim.tbl_contains(layout.sidebar, sidebar_width) then
    table.insert(lines, ("sidebar: %d columns"):format(sidebar_width))
  end
  table.insert(lines, ("sidekick: %d columns"):format(layout.sidekick))
  table.insert(lines, ("toggleterm: %d columns × %d rows"):format(layout.toggleterm.width, layout.toggleterm.height))
  -- The main editor sits between the sidebar and sidekick, each split off by a 1-column separator.
  local main_width = vim.o.columns - sidebar_width - layout.sidekick - 2
  table.insert(lines, ("main: %d columns"):format(main_width))
  return lines
end

vim.api.nvim_create_autocmd("User", {
  pattern = "LayoutInfo",
  desc = "Show the current columns and layout",
  group = vim.api.nvim_create_augroup("layout-info", { clear = true }),
  callback = function()
    local lines = { ("vim.o.columns: %d"):format(vim.o.columns) }
    if vim.g.ghostty then
      table.insert(lines, ("font-size: %s"):format(ghostty_font_size()))
    end

    table.insert(lines, ("layout: %s"):format(name))
    table.insert(lines, "--------------------")
    vim.list_extend(lines, layout_size_lines(selected_layout, selected_layout.sidebar_width()))
    vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "Layout Info" })
  end,
})

vim.api.nvim_create_user_command("LayoutInfo", function()
  vim.api.nvim_exec_autocmds("User", { pattern = "LayoutInfo" })
end, { desc = "Show the current columns and layout" })

local function resize_layout_splits()
  local sidebar_width = selected_layout.sidebar_width()
  local widths = {
    sidebar = sidebar_width,
    [vim.g.sidekick_buf_filetype] = selected_layout.sidekick,
    DiffviewFiles = sidebar_width,
  }
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local width = widths[vim.bo[vim.api.nvim_win_get_buf(win)].filetype]
    if width and vim.api.nvim_win_get_width(win) ~= width then
      vim.api.nvim_win_set_width(win, width)
    end
  end
end

vim.api.nvim_create_user_command("LayoutApply", function()
  local sidebar_index = vim.fn.index(selected_layout.sidebar, selected_layout.sidebar_width()) + 1
  name = layout_name(vim.o.columns)
  for key, value in pairs(layouts[name]) do
    selected_layout[key] = value
  end
  if sidebar_index > 0 then
    selected_layout.set_sidebar_width(selected_layout.sidebar[sidebar_index])
  end

  resize_layout_splits()
  vim.api.nvim_exec_autocmds("User", { pattern = "LayoutApplied" })
  vim.cmd.LayoutInfo()
end, { desc = "Apply the layout for the current column count" })

return selected_layout
