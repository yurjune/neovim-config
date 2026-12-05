# Layout column measurements

## Purpose

- Record the conditions and observed column counts used to choose the layout ranges in [layout.lua](layout.lua).
- Measure the column count with `vim.o.columns`
- `:LayoutInfo` shows the column count, selected layout, configured Sidekick width, and configured ToggleTerm dimensions.
  When the saved sidebar width matches a preset in that layout, it also shows that width.
- After changing the terminal font size, run `:LayoutApply` to select the layout for the new column count.
  It keeps the sidebar preset index, resizes open sidebar, Sidekick, ToggleTerm, and Diffview file panels across tabs,
  and uses the new sizes when those windows reopen.

## Layout ranges

| Layout  | Column count |
| ------- | ------------ |
| compact | Up to `200`  |
| medium  | `201 ~ 230`  |
| wide    | Above `230`  |

## Conditions

- font-family: `JetBrainsMono Nerd Font Mono`.
  - Install font on homebrew
- 4K 27-inch: `3840 × 2160`, macOS UI looks like `1920 × 1080`.

## Results

| Device         | Font size | `vim.o.columns` |
| -------------- | --------: | --------------: |
| MacBook Pro 14 |        12 |             215 |
| MacBook Pro 14 |        13 |             188 |
| 4K 27-inch     |        12 |             273 |
| 4K 27-inch     |        13 |             239 |
| 5K 27-inch     |        14 |             300 |
| 5K 27-inch*    |        15 |             284 |
| 5K 27-inch     |        16 |             269 |
