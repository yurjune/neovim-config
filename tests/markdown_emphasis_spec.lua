local assert = require("luassert")

vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/lazy/nvim-surround")
require("nvim-surround").setup({})
vim.cmd("runtime plugin/nvim-surround.lua")
require("etc.markdown")

describe("Markdown emphasis keymaps", function()
  local buf

  before_each(function()
    buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.bo[buf].filetype = "markdown"
  end)

  after_each(function()
    vim.api.nvim_buf_delete(buf, { force = true })
  end)

  local function toggle(key, lines, cursor_col)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 1, cursor_col })
    vim.cmd.normal({ args = { vim.keycode("<leader>m" .. key) } })
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  end

  local styles = {
    { "bold", "b", "**" },
    { "italic", "i", "*" },
    { "strikethrough", "s", "~~" },
    { "inline code", "c", "`" },
  }

  for _, style in ipairs(styles) do
    local name, key, marker = unpack(style)
    local marked_neighbor = marker .. "one" .. marker
    local marked_target = marker .. "two" .. marker

    describe(name, function()
      it("wraps a plain word between two marked spans", function()
        local actual = toggle(key, { marked_neighbor .. " two " .. marked_neighbor }, #marked_neighbor + 2)
        assert.same({ marked_neighbor .. " " .. marked_target .. " " .. marked_neighbor }, actual)
      end)

      it("wraps a plain word before a marked span on the next line", function()
        local actual = toggle(key, { marked_neighbor .. " two", marked_neighbor }, #marked_neighbor + 2)
        assert.same({ marked_neighbor .. " " .. marked_target, marked_neighbor }, actual)
      end)

      it("unwraps only the span under the cursor", function()
        local actual = toggle(key, { marked_neighbor .. " " .. marked_target }, #marked_neighbor + 2 + #marker)
        assert.same({ marked_neighbor .. " two" }, actual)
      end)

      it("unwraps a multiline span from its first line", function()
        local actual = toggle(key, { marker .. "one", "two" .. marker }, #marker)
        assert.same({ "one", "two" }, actual)
      end)
    end)
  end

  describe("combined bold and italic", function()
    it("removes bold and preserves italic", function()
      local actual = toggle("b", { "***one***" }, 4)
      assert.same({ "*one*" }, actual)
    end)

    it("removes italic and preserves bold", function()
      local actual = toggle("i", { "***one***" }, 4)
      assert.same({ "**one**" }, actual)
    end)

    it("adds italic to bold text", function()
      local actual = toggle("i", { "**one**" }, 3)
      assert.same({ "***one***" }, actual)
    end)

    it("adds bold to italic text", function()
      local actual = toggle("b", { "*one*" }, 2)
      assert.same({ "***one***" }, actual)
    end)
  end)

  it("unwraps a double-backtick code span and preserves its literal backtick", function()
    local actual = toggle("c", { "``one ` two``" }, 3)
    assert.same({ "one ` two" }, actual)
  end)

  describe("bold keys", function()
    local function toggle_lines(lines)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      local keys = #lines > 1 and ("V%dj<leader>mk"):format(#lines - 1) or "<leader>mk"
      vim.cmd.normal({ args = { vim.keycode(keys) } })
      return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    end

    it("bolds the key of a list item", function()
      assert.same({ "- **name**: value" }, toggle_lines({ "- name: value" }))
    end)

    it("unbolds a key that is already bold", function()
      assert.same({ "1. name: value" }, toggle_lines({ "1. **name**: value" }))
    end)

    it("bolds every selected key when some are plain", function()
      local lines = { "- **one**: a", "- two: b", "- no key" }
      assert.same({ "- **one**: a", "- **two**: b", "- no key" }, toggle_lines(lines))
    end)

    it("unbolds every selected key when all are bold", function()
      local lines = { "- **one**: a", "- **two**: b" }
      assert.same({ "- one: a", "- two: b" }, toggle_lines(lines))
    end)
  end)
end)
