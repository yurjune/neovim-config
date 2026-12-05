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
    sidekick = 52,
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
local columns = vim.o.columns
local name

if columns <= 200 then
  name = "compact"
elseif columns <= 230 then
  name = "medium"
else
  name = "wide"
end

local layout = layouts[name]

vim.api.nvim_create_autocmd("User", {
  pattern = "LayoutInfo",
  desc = "Show the current columns and layout",
  group = vim.api.nvim_create_augroup("layout-info", { clear = true }),
  callback = function()
    local lines = { ("vim.o.columns: %d"):format(vim.o.columns) }
    -- show-config reads the config file, so window zoom is not reflected.
    if vim.g.ghostty then
      local config = vim.system({ "ghostty", "+show-config" }, { text = true }):wait().stdout or ""
      local font_size = config:match("\nfont%-size = ([^\n]+)") or config:match("^font%-size = ([^\n]+)")
      table.insert(lines, ("font-size: %s"):format(font_size or "unknown"))
    end
    table.insert(lines, ("layout: %s"):format(name))
    table.insert(lines, "--------------------")
    local sidebar_width = vim.g.SidebarWidth
    if vim.tbl_contains(layout.sidebar, sidebar_width) then
      table.insert(lines, ("sidebar: %d columns"):format(sidebar_width))
    end
    table.insert(lines, ("sidekick: %d columns"):format(layout.sidekick))
    table.insert(lines, ("toggleterm: %d columns × %d rows"):format(layout.toggleterm.width, layout.toggleterm.height))
    vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "Layout Info" })
  end,
})

vim.api.nvim_create_user_command("LayoutInfo", function()
  vim.api.nvim_exec_autocmds("User", { pattern = "LayoutInfo" })
end, { desc = "Show the current columns and layout" })

return layout
