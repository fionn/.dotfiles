-- Upstream: https://github.com/chrisbra/vim-zsh/pull/64.

---@param args vim.api.keyset.create_user_command.command_args
local function zsh_keyword_prg(args)
    local cmd = {"zsh", "-c", "autoload -Uz run-help; \\run-help \"$1\"",
                 "--", args.args}
    vim.print(vim.system(cmd, {text = true}):wait(100).stdout)
end

local ex_command = "ZshRunHelp"
vim.api.nvim_create_user_command(ex_command, zsh_keyword_prg,
                                 {desc = "Look up Zsh command with run-help",
                                  nargs = 1})
vim.opt_local.keywordprg = ":" .. ex_command
