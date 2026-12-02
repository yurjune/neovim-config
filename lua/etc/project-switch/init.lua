local projects = require("etc.project-switch.projects")

local function open_without_session(auto_session, cwd)
  if cwd == vim.fn.getcwd() and cwd == vim.fn.getcwd(-1, -1) then
    return
  end

  if vim.iter(vim.api.nvim_list_bufs()):any(function(buf)
    return vim.bo[buf].modified
  end) then
    vim.notify("Save modified buffers before switching projects", vim.log.levels.WARN)
    return
  end

  auto_session.auto_save_session()
  local previous_buffers = vim.api.nvim_list_bufs()
  vim.cmd.cd({ args = { cwd } })
  vim.cmd.tabnew()
  vim.cmd.tabonly({ bang = true })
  for _, buf in ipairs(previous_buffers) do
    if vim.api.nvim_buf_is_valid(buf) and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end
  vim.cmd.clearjumps()

  vim.v.this_session = ""
  auto_session.manually_named_session = false
  auto_session.run_cmds("no_restore", false)
end

local function open_project(project)
  local path = vim.fs.normalize(vim.fs.abspath(project.path))
  local cwd = vim.uv.fs_realpath(path)
  if not cwd or vim.fn.isdirectory(cwd) == 0 then
    vim.notify("Project directory is unavailable: " .. path, vim.log.levels.WARN)
    return
  end

  local auto_session = require("auto-session")
  local sessions = require("auto-session.lib").get_session_list(auto_session.get_root_dir())
  local session = vim.iter(sessions):find(function(item)
    return (item.session_name == path or item.session_name == cwd) and vim.fn.filereadable(item.path) == 1
  end)
  if session then
    auto_session.autosave_and_restore(session.session_name)
  else
    open_without_session(auto_session, cwd)
  end
end

local function switch_project()
  local entries = {}
  for index, project in ipairs(projects) do
    local label = project.name .. "  " .. vim.fn.fnamemodify(project.path, ":~")
    entries[index] = ("%d\t%s"):format(index, vim.fn.strtrans(label))
  end

  require("fzf-lua").fzf_exec(entries, {
    prompt = "Projects> ",
    winopts = { width = 72, height = 15, row = 0.5, col = 0.5 },
    no_resume = true,
    fzf_opts = {
      ["--delimiter"] = "\t",
      ["--with-nth"] = "2..",
      ["--no-multi"] = true,
    },
    actions = {
      ["default"] = function(selected)
        local index = selected[1] and tonumber(selected[1]:match("^(%d+)\t"))
        local project = index and projects[index]
        if not project then
          return
        end

        -- Match AutoSession's fzf picker, which defers restoration until the picker closes.
        vim.defer_fn(function()
          open_project(project)
        end, 50)
      end,
    },
  })
end

vim.api.nvim_create_user_command("ProjectSwitch", switch_project, { desc = "Switch to a configured project session" })
vim.keymap.set("n", "<leader>ps", "<cmd>ProjectSwitch<CR>", { desc = "Switch project session" })
