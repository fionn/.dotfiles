-- Upstreamed in https://github.com/vim/vim/pull/22209
-- and https://github.com/neovim/neovim/pull/43486.

vim.opt_local.expandtab = false
vim.opt_local.commentstring = "// %s"
vim.opt_local.formatoptions:remove("c")
