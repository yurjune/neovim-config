-- A framework for interacting with tests within NeoVim
-- disabled by default since its test results are not accurate
local test_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }

return {
  "nvim-neotest/neotest",
  -- disabled since it's test results are not accurate
  enabled = true,
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "antoinemadec/FixCursorHold.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-jest",
    "marilari88/neotest-vitest",
  },
  ft = test_filetypes,
  config = function()
    require("neotest").setup({
      adapters = {
        -- require("neotest-jest"),
        require("neotest-vitest"),
      },
    })
  end,
  keys = {
    {
      "<leader>tr",
      function()
        vim.notify("Running nearest test", vim.log.levels.INFO, { title = "neotest" })
        require("neotest").run.run()
      end,
      desc = "Run nearest test",
      ft = test_filetypes,
    },
    {
      "<leader>tf",
      function()
        vim.notify("Running all tests in file", vim.log.levels.INFO, { title = "neotest" })
        require("neotest").run.run(vim.fn.expand("%"))
      end,
      desc = "Run all tests in file",
      ft = test_filetypes,
    },
    {
      "<leader>tl",
      function()
        vim.notify("Running last test", vim.log.levels.INFO, { title = "neotest" })
        require("neotest").run.run_last()
      end,
      desc = "Run last test",
      ft = test_filetypes,
    },
    {
      "<leader>ta",
      function()
        vim.notify("Running all tests in project", vim.log.levels.INFO, { title = "neotest" })
        require("neotest").run.run(vim.fn.getcwd())
      end,
      desc = "Run all tests in project",
      ft = test_filetypes,
    },
    {
      "<leader>ts",
      "<cmd>lua require('neotest').run.stop()<cr>",
      desc = "Stop running test",
      ft = test_filetypes,
    },
    {
      "<leader>tt",
      "<cmd>lua require('neotest').summary.open()<cr>",
      desc = "Display summary",
      ft = test_filetypes,
    },
    {
      "<leader>too",
      "<cmd>lua require('neotest').output.open()<cr>",
      desc = "Display output float",
      ft = test_filetypes,
    },
    {
      "<leader>top",
      "<cmd>lua require('neotest').output_panel.open()<cr>",
      desc = "Display output panel",
      ft = test_filetypes,
    },
    {
      "<leader>toc",
      "<cmd>lua require('neotest').output_panel.clear()<cr>",
      desc = "Clear output",
      ft = test_filetypes,
    },
    {
      "<leader>tmr",
      "<cmd>lua require('neotest').summary.run_marked()<cr>",
      desc = "Run marked tests",
      ft = "neotest-summary",
    },
    {
      "<leader>tmc",
      "<cmd>lua require('neotest').summary.clear_marked()<cr>",
      desc = "Clear marked tests",
      ft = "neotest-summary",
    },
    {
      "<leader>tw",
      "<cmd>lua require('neotest').watch.watch()<cr>",
      desc = "Start watching tests",
      ft = test_filetypes,
    },
    {
      "<leader>twc",
      "<cmd>lua require('neotest').watch.stop()<cr>",
      desc = "Stop watching tests",
      ft = test_filetypes,
    },
  },
}
