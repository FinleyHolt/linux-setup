-- Run by tests/run.sh inside a headless Neovim that uses this repo's config.
local failed = 0
local function check(name, ok, detail)
  io.write((ok and "ok    " or "FAIL  ") .. name .. (ok and "" or ": " .. tostring(detail)) .. "\n")
  if not ok then failed = failed + 1 end
end
local function wait(fn, s) return vim.wait(s * 1000, function() local ok, r = pcall(fn) return ok and r end, 200) end

local bin = vim.fn.stdpath("data") .. "/mason/bin/"
for _, tool in ipairs({ "tree-sitter", "ruff", "pyright-langserver", "debugpy-adapter", "shfmt" }) do
  check("mason has " .. tool, wait(function() return vim.fn.executable(bin .. tool) == 1 end, 300), "not installed")
end
check("python parser", wait(function()
  return #vim.api.nvim_get_runtime_file("parser/python.so", false) > 0
end, 300), "not installed")

local dir = vim.fn.tempname()
vim.fn.mkdir(dir .. "/.git", "p")
local file = dir .. "/t.py"
vim.fn.writefile({ "import sys", "import os", "def f( a ):", "    return os.sep+sys.argv[a]", "f( 0 )" }, file)
vim.cmd.edit(file)
local buf = vim.api.nvim_get_current_buf()
check("tree-sitter highlights python", vim.treesitter.highlighter.active[buf] ~= nil, "not active")
for _, name in ipairs({ "pyright", "ruff" }) do
  check(name .. " attaches", wait(function() return #vim.lsp.get_clients({ bufnr = buf, name = name }) > 0 end, 30), "no client")
end
check("gd is mapped", vim.fn.maparg("gd", "n", false, true).buffer == 1, "no buffer mapping")
vim.cmd.write()
local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
check("save sorts imports and formats", text:find("import os\nimport sys", 1, true) and text:find("def f(a):", 1, true), text)

vim.fn.writefile({ "x = 1", "print(x)" }, file)
vim.cmd("edit!")
require("lazy").load({ plugins = { "nvim-dap-ui" } })
local dap = require("dap")
local stopped = false
dap.listeners.after.event_stopped["test"] = function() stopped = true end
vim.api.nvim_win_set_cursor(0, { 2, 0 })
dap.set_breakpoint()
dap.run(vim.tbl_extend("force", dap.configurations.python[1], { program = file }))
check("python debugger stops at a breakpoint", wait(function() return stopped end, 30), "never stopped")
dap.terminate()

for _, key in ipairs({ "<C-f>", "<C-l>", "<C-p>" }) do
  check(key .. " is mapped", vim.fn.maparg(key, "n") ~= "" or vim.fn.maparg(key, "n", false, true).callback ~= nil, "missing")
end
check("telescope opens", pcall(function() require("telescope.builtin").find_files({ cwd = dir }) end), "error")
vim.cmd(failed == 0 and "qa!" or "cq!")
