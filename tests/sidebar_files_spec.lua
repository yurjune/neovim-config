local assert = require("luassert")

local files = require("ui.sidebar.files")

-- Runs the real fd and tree executables, so a change in their output format shows up here.
describe("Sidebar file snapshot", function()
  local root

  local function write(path)
    vim.fn.mkdir(vim.fs.dirname(root .. "/" .. path), "p")
    vim.fn.writefile({ "" }, root .. "/" .. path)
  end

  local function abs(path)
    return root .. "/" .. path
  end

  local function snapshot(opts)
    return files.get(opts or { hidden = true }, root, true)
  end

  local function row_of(s, path)
    return assert(s.rows[abs(path)], "no row for " .. path)
  end

  before_each(function()
    local tmp = vim.fn.tempname()
    vim.fn.mkdir(tmp, "p")
    root = assert(vim.uv.fs_realpath(tmp))
    files.invalidate()
  end)

  after_each(function()
    files.invalidate()
    vim.fn.delete(root, "rf")
  end)

  describe("rendered rows", function()
    before_each(function()
      write("src/main.lua")
      write("top.md")
      write(".env")
      vim.fn.mkdir(abs("empty"), "p")
      vim.uv.fs_symlink("top.md", abs("link.md"))
    end)

    it("shows each entry's name where its path points", function()
      local s = snapshot()

      for _, path in ipairs({ "src", "src/main.lua", "top.md", ".env", "empty" }) do
        local row = row_of(s, path)
        local name = s.names[row]
        assert.equal(vim.fs.basename(path), s.output[row]:sub(name.start_col + 1, name.end_col))
      end
    end)

    it("marks directories", function()
      local s = snapshot()

      assert.is_true(s.names[row_of(s, "src")].is_directory)
      assert.is_true(s.names[row_of(s, "empty")].is_directory)
      assert.is_false(s.names[row_of(s, "src/main.lua")].is_directory)
    end)

    it("keeps a symlink's target out of its path", function()
      local s = snapshot()
      local row = row_of(s, "link.md")

      assert.equal("./link.md", s.paths[row])
      assert.truthy(s.output[row]:find("link.md -> top.md", 1, true))
      assert.equal("link.md", s.output[row]:sub(s.names[row].start_col + 1, s.names[row].end_col))
    end)

    it("leaves the summary line without a path", function()
      local s = snapshot()

      assert.is_nil(s.paths[#s.output])
      assert.truthy(s.output[#s.output]:find("files"))
    end)

    it("lists dotfiles only when hidden is set", function()
      assert.is_not_nil(snapshot({ hidden = true }).rows[abs(".env")])
      assert.is_nil(snapshot({ hidden = false }).rows[abs(".env")])
    end)
  end)

  it("renders an empty directory as its root alone", function()
    local s = snapshot()

    assert.equal(".", s.output[1])
    assert.equal(1, s.rows[root])
  end)

  describe("adjacent", function()
    before_each(function()
      write("a/first.lua")
      write("a/second.lua")
      write("b/third.lua")
    end)

    it("steps over directories in tree order", function()
      local s = snapshot()

      assert.equal(abs("b/third.lua"), files.adjacent(s, row_of(s, "a/second.lua"), 1))
      assert.equal(abs("a/second.lua"), files.adjacent(s, row_of(s, "b/third.lua"), -1))
    end)

    it("returns the row it lands on", function()
      local s = snapshot()
      local _, row = files.adjacent(s, row_of(s, "a/first.lua"), 1)

      assert.equal(row_of(s, "a/second.lua"), row)
    end)

    it("skips files deleted after the snapshot", function()
      local s = snapshot()
      vim.fn.delete(abs("a/second.lua"))

      assert.equal(abs("b/third.lua"), files.adjacent(s, row_of(s, "a/first.lua"), 1))
    end)

    it("stops at either end without wrapping", function()
      local s = snapshot()

      assert.is_nil(files.adjacent(s, row_of(s, "b/third.lua"), 1))
      assert.is_nil(files.adjacent(s, row_of(s, "a/first.lua"), -1))
    end)

    it("does nothing without a starting row", function()
      assert.is_nil(files.adjacent(snapshot(), nil, 1))
    end)
  end)

  describe("cache", function()
    before_each(function()
      write("old.lua")
    end)

    it("reuses the snapshot until invalidated", function()
      local opts = { hidden = true }
      local first = files.get(opts, root)
      write("new.lua")

      assert.equal(first, files.get(opts, root))
      files.invalidate()
      assert.is_not_nil(files.get(opts, root).rows[abs("new.lua")])
    end)

    it("rebuilds when the options change", function()
      local first = files.get({ hidden = true }, root)

      assert.are_not.equal(first, files.get({ hidden = false }, root))
    end)
  end)
end)
