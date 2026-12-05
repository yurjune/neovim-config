return {
  "nvim-orgmode/orgmode",
  event = "VeryLazy",
  ft = "org",
  keys = {
    { "<leader>oaa", "<cmd>Org agenda a<cr>", desc = "Org Agenda" },
    { "<leader>oat", "<cmd>Org agenda t<cr>", desc = "Org TODO list" },
    { "<leader>oam", "<cmd>Org agenda m<cr>", desc = "Org tag query" },
    { "<leader>oaM", "<cmd>Org agenda M<cr>", desc = "Org TODO tag query" },
    { "<leader>oas", "<cmd>Org agenda s<cr>", desc = "Org text search" },
    { "<leader>oct", "<cmd>Org capture t<cr>", desc = "Org capture task" },
    { "<leader>ocn", "<cmd>Org capture n<cr>", desc = "Org capture note" },
    { "<leader>ocj", "<cmd>Org capture j<cr>", desc = "Org capture journal" },
  },
  opts = {
    mappings = { global = { org_agenda = false, org_capture = false } },
    org_agenda_files = "~/orgfiles/**/*.org",
    org_default_notes_file = "~/orgfiles/refile.org",
    org_todo_keywords = { "TODO", "NEXT", "WAITING", "|", "DONE", "CANCELLED" },
    org_log_into_drawer = "LOGBOOK",
    org_agenda_skip_scheduled_if_done = true,
    org_agenda_skip_deadline_if_done = true,
    org_startup_indented = true,
    org_startup_folded = "showeverything", -- overview | content | showeverything | inherit
    org_hide_emphasis_markers = true,
    org_capture_templates = {
      t = {
        description = "Task",
        template = "* TODO %?\n  %u",
        target = "~/orgfiles/todo.org",
      },
      n = {
        description = "Note",
        template = "* %?\n  %U",
      },
      j = {
        description = "Journal",
        template = "* %<%H:%M> %?",
        target = "~/orgfiles/journal.org",
        datetree = true,
      },
    },
  },
}
