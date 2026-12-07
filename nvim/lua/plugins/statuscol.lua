-- Two number columns: relative, then absolute.
return {
  "luukvbaal/statuscol.nvim",
  config = function()
    local builtin = require("statuscol.builtin")
    require("statuscol").setup({
      segments = {
        { text = { builtin.rel_lnumfunc }, click = "v:lua.ScLa" },
        { text = { builtin.lnumfunc }, click = "v:lua.ScLa" },
      },
    })
    vim.opt.number = true
    vim.opt.relativenumber = true
  end,
}
