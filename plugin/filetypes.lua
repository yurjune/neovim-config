-- Neotest discovers tests in an isolated child Neovim process.
-- The child loads the parsers but misses nvim-treesitter's React filetype mappings,
-- so register them here.
-- Keep this filename: the child sources only `plugin/filetypes.lua`, not other `plugin/*.lua` files.
-- Can be removed if Neotest handles this automatically.
vim.treesitter.language.register("javascript", "javascriptreact")
vim.treesitter.language.register("tsx", "typescriptreact")
