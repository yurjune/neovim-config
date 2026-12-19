-- A plugin for automatic bullet list management.

return {
  "bullets-vim/bullets.vim",
  ft = { "markdown", "text" },
  enabled = true,
  keys = {
    {
      "<leader>bc",
      function()
        require("etc.markdown.lists").create_checkbox()
      end,
      mode = "n",
      desc = "create checkbox",
    },
    { "<leader>bt", "<Plug>(bullets-toggle-checkbox)", mode = "n", desc = "toggle checkbox" },
    { "<leader>br", "<Plug>(bullets-renumber)", mode = { "n", "v" }, desc = "renumber bullets" },
  },
  -- bullets.vim reads its options and mappings when it is sourced, so they are set in init, before it loads.
  init = function()
    vim.g.bullets_enabled_file_types = {
      "markdown",
      "text",
    }

    vim.g.bullets_outline_levels = { "num", "std-" } -- CommonMark markers only; deeper levels stay "-"
    vim.g.bullets_auto_indent_after_colon = 1 -- if 1: apply indent on next line when bullet line ends with colon(:)
    vim.g.bullets_delete_last_bullet_if_empty = 1 -- remove bullet and indent when line break on empty bullet
    vim.g.bullets_renumber_on_change = 0 -- if 1: renumber ordered list bullet changes
    vim.g.bullets_nested_checkboxes = 0

    -- Override the default newline and demote/promote keys with CommonMark-aware nesting (etc.markdown.lists).
    local function call(fn)
      return ("<Cmd>lua require('etc.markdown.lists').%s()<CR>"):format(fn)
    end
    local function call_visual(fn)
      return (":<C-u>lua require('etc.markdown.lists').%s()<CR>"):format(fn)
    end
    local function call_expr(fn)
      return ("v:lua.require'etc.markdown.lists'.%s()"):format(fn)
    end
    vim.g.bullets_custom_mappings = {
      { "imap <expr>", "<cr>", call_expr("newline") },
      { "nmap <expr>", "o", call_expr("newline") },
      { "inoremap", "<C-t>", call("demote") },
      { "nnoremap", ">>", call("demote") },
      { "vnoremap", ">", call_visual("demote_visual") },
      { "inoremap", "<C-d>", call("promote") },
      { "nnoremap", "<<", call("promote") },
      { "vnoremap", "<", call_visual("promote_visual") },
    }
  end,
}
