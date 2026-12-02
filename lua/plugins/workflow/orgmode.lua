return {
  "nvim-orgmode/orgmode",
  event = "VeryLazy",
  ft = "org",
  opts = {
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
