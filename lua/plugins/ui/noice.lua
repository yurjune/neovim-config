-- A plugin that replaces the UI for messages, cmdline and the popupmenu.

-- :restart emits a "restart" UI event, which Noice fails on: it finds handlers by
-- splitting event names at "_" (msg_show -> msg, show), and "restart" has none.
local function ignore_restart_ui_event()
  local ui = require("noice.ui")
  local get_handler = ui.get_handler
  ui.get_handler = function(event, ...)
    if event ~= "restart" then
      return get_handler(event, ...)
    end
  end
end

-- Noice drops a Vim message (msg_show, not vim.notify) identical to the last one
-- until Neovim sends msg_clear, so repeating it shows nothing. Forget the last
-- message once its notification closes, which Noice marks by clearing notify_id.
local function show_repeated_message_after_close()
  local msg = require("noice.ui.msg")
  local state = require("noice.ui.state")
  local on_show = msg.on_show
  msg.on_show = function(...)
    if msg.last and not msg.last.opts.notify_id then
      state.clear("msg_show")
    end
    return on_show(...)
  end
end

return {
  "folke/noice.nvim",
  enabled = true,
  dependencies = {
    "MunifTanjim/nui.nvim",
    "rcarriga/nvim-notify",
  },
  priority = 900,
  config = function(_, opts)
    ignore_restart_ui_event()

    show_repeated_message_after_close()

    require("noice").setup(opts)
  end,
  opts = {
    cmdline = {
      enabled = true,
      view = "cmdline_popup", -- floating popup
    },
    -- traditional vim's system messages
    messages = {
      enabled = true,
      view = "notify",
      view_error = "notify",
    },
    -- notifications caused by "vim.notify"
    notify = {
      enabled = true,
      view = "notify",
    },
    -- cmdline autocomplete popup
    popupmenu = {
      enabled = true,
      backend = "nui", -- cmp or nui
      kind_icons = {}, -- set to `false` to disable icons
    },
    lsp = {
      -- override markdown rendering so that cmp and other plugins use Treesitter
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true, -- requires hrsh7th/nvim-cmp
      },
      -- vim.lsp.buf.hover()
      hover = {
        enabled = true,
        silent = true, -- suppress "No information available" notifications
      },
    },
    presets = {
      lsp_doc_border = true, -- add a border to hover docs and signature help
    },
  },
}
