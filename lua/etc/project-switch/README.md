# Project switch

Switch between a fixed list of project directories in the same Neovim instance.

- Press `<leader>ps` in Normal mode or run `:ProjectSwitch` to open the project picker.
- Add or reorder projects in [`projects.lua`](projects.lua).

## Session behavior

- The switch uses AutoSession's autosave settings for the current project and restores the selected project's saved
  session if one exists.
- If the target has no saved session, the switch opens a blank buffer and the startup sidebar in that directory.
- If the target has no saved session and a buffer has unsaved changes, the picker warns and leaves the current workspace
  open.
- If the target directory is unavailable, the picker warns and leaves the current workspace open.

File and content searches opened after switching use the new project's working directory.
