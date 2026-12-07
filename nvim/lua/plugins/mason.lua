-- Mason installs the language servers (the list is in conform.lua, with the other
-- tools) and mason-lspconfig turns them on;
-- nvim-lspconfig supplies each one's command and filetypes. Only differences
-- from those defaults are set here.
return {
  { "williamboman/mason.nvim", opts = {} },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      vim.lsp.config("pyright", {
        settings = { python = { analysis = { diagnosticMode = "workspace" } } },
      })
      vim.lsp.config("clangd", { cmd = { "clangd", "--background-index", "--clang-tidy" } })
      vim.lsp.config("bashls", { filetypes = { "sh", "bash", "zsh" } })

      require("mason-lspconfig").setup({ automatic_enable = { "pyright", "ruff", "clangd", "bashls" } })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to Definition" })
        end,
      })
    end,
  },
  {
    "nvim-neotest/neotest",
    cmd = "Neotest",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "nvim-neotest/neotest-python",
    },
    config = function()
      require("neotest").setup({
        adapters = { require("neotest-python")({ dap = { justMyCode = false } }) },
      })
    end,
  },
}
