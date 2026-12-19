local assert = require("luassert")

vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/lazy/bullets.vim")
vim.g.bullets_outline_levels = { "num", "std-" }
vim.g.bullets_renumber_on_change = 0
vim.cmd("runtime plugin/bullets.vim")
local lists = require("etc.markdown.lists")

describe("Markdown list nesting", function()
  local buf

  before_each(function()
    buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.bo[buf].expandtab = true
    vim.bo[buf].shiftwidth = 2
  end)

  after_each(function()
    vim.api.nvim_buf_delete(buf, { force = true })
  end)

  local function run(lines, row, fn)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { row, 0 })
    fn()
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  end

  local function run_visual(lines, first, last, fn)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_buf_set_mark(buf, "<", first, 0, {})
    vim.api.nvim_buf_set_mark(buf, ">", last, 0, {})
    vim.fn.visualmode(1)
    vim.cmd("normal! " .. first .. "GV" .. last .. "G\27")
    fn()
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  end

  it("nests under a numbered item at its content column", function()
    assert.same({ "1. one", "   - two" }, run({ "1. one", "2. two" }, 2, lists.demote))
  end)

  it("nests under a two-digit numbered item at its content column", function()
    assert.same({ "10. one", "    - two" }, run({ "10. one", "11. two" }, 2, lists.demote))
  end)

  it("keeps two spaces under a dash item", function()
    assert.same({ "- one", "  - two" }, run({ "- one", "- two" }, 2, lists.demote))
  end)

  it("nests a second level under the first child's content", function()
    local lines = { "1. one", "   - two", "   - three" }
    assert.same({ "1. one", "   - two", "     - three" }, run(lines, 3, lists.demote))
  end)

  it("promotes a child of a numbered item back to the next number", function()
    assert.same({ "1. one", "2. two" }, run({ "1. one", "   - two" }, 2, lists.promote))
  end)

  it("falls back to shiftwidth when there is no sibling above", function()
    assert.same({ "  - one" }, run({ "- one" }, 1, lists.demote))
  end)

  describe("newline after an item ending in a colon", function()
    local function enter(lines)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.keymap.set("i", "<CR>", lists.newline, { buffer = buf, expr = true, remap = true, replace_keycodes = false })
      vim.api.nvim_win_set_cursor(0, { #lines, 0 })
      vim.api.nvim_feedkeys(vim.keycode("A<CR>new<Esc>"), "xt", false)
      return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    end

    it("nests the new item at a numbered item's content column", function()
      assert.same({ "1. one:", "   - new" }, enter({ "1. one:" }))
    end)

    it("nests after a full-width colon", function()
      assert.same({ "10. one：", "    - new" }, enter({ "10. one：" }))
    end)

    it("restores shiftwidth afterwards", function()
      enter({ "1. one:" })
      assert.equal(2, vim.bo.shiftwidth)
    end)
  end)

  describe("create checkbox", function()
    local function checkbox(line)
      return run({ line }, 1, lists.create_checkbox)[1]
    end

    it("adds a checkbox after a dash marker", function()
      assert.equal("  - [ ] task", checkbox("  - task"))
    end)

    it("adds a checkbox after a numbered marker", function()
      assert.equal("1. [ ] task", checkbox("1. task"))
    end)

    it("adds a checkbox to an empty numbered item", function()
      assert.equal("1. [ ] ", checkbox("1."))
    end)

    it("leaves an existing checkbox alone", function()
      assert.equal("2. [x] done", checkbox("2. [x] done"))
    end)

    it("turns a plain line into a checkbox item", function()
      assert.equal("  - [ ] task", checkbox("  task"))
    end)
  end)

  it("moves a selected subtree as one block", function()
    local lines = { "1. one", "2. two", "   - child" }
    local expected = { "1. one", "   - two", "      - child" }
    assert.same(expected, run_visual(lines, 2, 3, lists.demote_visual))
  end)
end)
