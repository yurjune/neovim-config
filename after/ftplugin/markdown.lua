-- Neovim's built-in markdown ftplugin applies a 4-space "recommended style"; keep the global 2.
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2
vim.opt_local.shiftwidth = 2

-- Tree-sitter conceal targets in Markdown
-- - Emphasis markers (*, **, _, __)
-- - Inline code backticks
-- - Code fences and language tags
-- - Link and image delimiters and destinations
-- - Reference link brackets and labels
-- - Backslashes in escapes and hard line breaks
-- - HTML entities (&nbsp;, &lt;, &gt;, &amp;, &quot;, &ensp;, &emsp;)
--
-- 'conceallevel' controls how these targets are displayed.
-- - 0 shows the original text everywhere.
-- - 3 hides concealed text where conceal is active.
vim.opt_local.conceallevel = 0
--
-- 'concealcursor' applies when 'conceallevel' is above 0.
-- - "" (Neovim default) reveals the original text on the cursor line.
-- - "n", "i", "c" keep conceal active on the cursor line in Normal, Insert, and command-line mode.
-- - "v" keeps conceal active across the Visual selection.
vim.opt_local.concealcursor = ""
