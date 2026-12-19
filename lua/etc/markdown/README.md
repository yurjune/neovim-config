# Markdown editing

Markdown editing operations are the largest group of filetype-specific keymaps in this configuration, so they live here
as a self-contained module instead of growing inside `lua/core/`.

| Module                               | Scope                                                                             |
| ------------------------------------ | --------------------------------------------------------------------------------- |
| [`heading.lua`](heading.lua)         | Heading levels, heading and bullet conversion — `<leader>h`                       |
| [`emphasis.lua`](emphasis.lua)       | Bold, italic, strikethrough, inline code — `<leader>m`                            |
| [`conversions.lua`](conversions.lua) | Convert inline links to reference links and copy their definitions — `<leader>ml` |
| [`links.lua`](links.lua)             | Follow Markdown links — `gf`                                                      |
| [`lists.lua`](lists.lua)             | Nest list items at CommonMark content columns — `<C-t>`, `<C-d>`, `>>`, `<<`      |
| [`init.lua`](init.lua)               | Initialize the editing modules on Markdown `FileType`                             |

The [Markdown ftplugin](../../../after/ftplugin/markdown.lua) sets indentation and keeps Markdown markup visible.

- Bullets appear in `heading.lua` only as the other end of a heading conversion — list editing of its own, such as
  checkboxes or renumbering, belongs in a new module.
- `lists.lua` wraps bullets.vim's demote, promote and newline after a line ending in a colon, so the
  [bullets spec](../../plugins/markdown/bullets.lua) loads it through its key mappings instead of `init.lua`. See the
  [Markdown list tests](../../../tests/markdown_lists_spec.lua).
- The emphasis keymaps use the Markdown and Markdown inline Tree-sitter parsers to identify existing spans and
  nvim-surround's visual `S` mapping to wrap selections. See the
  [Markdown emphasis tests](../../../tests/markdown_emphasis_spec.lua).
