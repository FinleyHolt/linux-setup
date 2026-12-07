-- nvim-treesitter installs the parsers; Neovim itself does the highlighting, and
-- only for buffers where vim.treesitter.start() runs.
local parsers = {
  "c", "cpp", "lua", "vim", "vimdoc", "python",
  "bash", "markdown", "markdown_inline", "cmake",
  "json", "yaml", "toml", "dockerfile",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  -- The tree-sitter command, which compiles parsers, comes from Mason.
  dependencies = { "williamboman/mason.nvim" },
  config = function()
    local function install() require("nvim-treesitter").install(parsers) end
    if vim.fn.executable("tree-sitter") == 1 then
      install()
    else
      -- First start: wait for mason-tool-installer (conform.lua) to fetch it.
      vim.api.nvim_create_autocmd("User", { pattern = "MasonToolsUpdateCompleted", once = true, callback = install })
    end
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        -- No parser for this filetype: keep Vim's own highlighting.
        if pcall(vim.treesitter.start, ev.buf) then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
