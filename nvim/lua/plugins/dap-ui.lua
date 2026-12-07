return {
  "rcarriga/nvim-dap-ui",
  dependencies = {
    "mfussenegger/nvim-dap",
    "nvim-neotest/nvim-nio",
  },
  keys = {
    { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle DAP UI" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    { "<leader>dc", function() require("dap").continue() end, desc = "Continue" },
    { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
    { "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
    { "<leader>dr", function() require("dap").repl.open() end, desc = "Open REPL" },
  },
  config = function()
    local dapui = require("dapui")
    dapui.setup()

    local dap = require("dap")
    -- Mason's debugpy runs the debugger; the program runs in the active env.
    dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
    dap.configurations.python = {
      {
        type = "python",
        request = "launch",
        name = "Launch file",
        program = "${file}",
        pythonPath = function()
          local env = vim.env.VIRTUAL_ENV or vim.env.CONDA_PREFIX
          return env and env .. "/bin/python" or vim.fn.exepath("python3")
        end,
      },
    }

    dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
    dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
    dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
  end,
}
