vim.opt.secure = true
vim.opt.mouse = "a"
vim.opt.mousemodel = "extend"
vim.opt.termguicolors = true

if vim.env.TERM == "xterm-ghostty" then
    -- Ghostty scrolls 5 lines per notch instead of one.
    vim.opt.mousescroll = "ver:1"
end

vim.opt.clipboard = "unnamedplus"
if vim.env.SSH_TTY then
    vim.g.clipboard = "osc52"
end

vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = -1
vim.opt.expandtab = true
vim.opt.shiftround = true
vim.opt.breakindent = true
vim.opt.breakindentopt = {"list:-1"}
vim.opt.showmatch = false
vim.opt.matchtime = 1
vim.opt.smoothscroll = true
vim.opt.inccommand = "split"

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.spelllang = "en_gb"
vim.opt.linebreak = true
vim.opt.redrawtime = 4000

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.undofile = true

vim.opt.title = true
vim.opt.titlestring = "%F %m%r"

vim.opt.laststatus = 3

vim.opt.list = true
vim.opt.listchars = {tab = "  ", trail = "·", extends = "▸", nbsp = "␣"}

vim.opt.signcolumn = "yes"

vim.opt.foldenable = false
vim.opt.foldmethod = "indent"
vim.opt.foldtext = ""
vim.opt.foldlevelstart = 99
vim.opt.foldnestmax = 4

vim.opt.fillchars = {foldopen = "", foldclose = "", foldsep = " ", fold = "‹"}

vim.opt.cursorline = true
vim.opt.cursorlineopt = {"number"}

vim.opt.guicursor:append("i-c-ci:blinkon100-blinkoff100")

vim.opt.shellcmdflag = "-ceuo pipefail"

vim.opt.wildmode = {"list:longest", "full"}

vim.opt.winborder = "rounded"

vim.opt.pumblend = 8
vim.opt.pumheight = 40

vim.opt.colorcolumn = {"80"}
if vim.opt.textwidth:get() == 0 then
    vim.opt_local.textwidth = 80
end

vim.opt.formatoptions:remove("t")
vim.opt.formatoptions:append("c")

vim.opt.cpoptions:remove("c")
vim.opt.cpoptions:remove("e")

vim.g.markdown_fenced_languages = {"python", "bash", "yaml", "json", "lua", "hcl"}

vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 24
vim.g.netrw_special_syntax = true
vim.g.netrw_list_hide = table.concat(
    {".*\\.swp$", ".*\\.aux$", ".*\\.toc$", "__pycache__/$", "\\.mypy_cache/$",
     "venv/$", "\\.git/$"}, ",")

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.g.lua_subversion = 1

-- :h ft-python-indent
vim.g.python_indent = {
    open_paren = 4,
    continue = 4,
    closed_paren_align_last_line = false
}

vim.api.nvim_create_augroup("options", {})

vim.api.nvim_create_autocmd("FileType", {
    group = "options",
    desc = "Spellcheck text-like filetypes",
    pattern = {"markdown", "gitcommit", "tex"},
    callback = function()
        vim.opt_local.spell = vim.opt.modifiable:get()
    end
})

vim.api.nvim_create_autocmd("FileType", {
    group = "options",
    desc = "Set colorcolumn",
    callback = function()
        if vim.opt.textwidth:get() ~= 80
            and vim.deep_equal(vim.opt.colorcolumn:get(), {"80"}) then
            vim.opt_local.colorcolumn = {tostring(vim.opt.textwidth:get())}
        end
    end
})

vim.api.nvim_create_autocmd("FileType", {
    group = "options",
    desc = "Show tabs when the filetype expects them expanded",
    callback = function()
        local ignore_fts = {"cmp_menu", "gitcommit", "diff", "log"}
        if not vim.bo.modifiable or vim.list_contains(ignore_fts, vim.bo.filetype) then
            return
        end
        -- This is racy. For example, editorconfig can set this and we'll be
        -- incorrectly firing unless we're slower. We wrap in vim.schedule in
        -- order to reduce our chances of winning the race.
        vim.schedule(function()
            if vim.bo.expandtab then
                vim.opt_local.listchars:append("tab:——⇥")
            end
        end)
    end
})

vim.api.nvim_create_autocmd("BufRead", {
    group = "options",
    desc = "Set read-only buffers as not modifiable",
    callback = function()
        if vim.opt.readonly:get() then
            vim.opt_local.modifiable = false
        end
    end
})

vim.api.nvim_create_autocmd("BufRead", {
    group = "options",
    desc = "Only set colorcolumn on modifiable buffers",
    callback = function()
        if not vim.opt.modifiable:get() then
            vim.opt_local.colorcolumn = ""
        end
    end
})

vim.api.nvim_create_autocmd("BufRead", {
    group = "options",
    desc = "Use syntax completion when other sources are unavailable",
    callback = function()
        if vim.opt.omnifunc:get() == "" then
            vim.opt_local.omnifunc = "syntaxcomplete#Complete"
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = "options",
    desc = "Force LSP to override omnifunc",
    callback = function()
        vim.opt_local.omnifunc = "v:lua.vim.lsp.omnifunc"
    end
})

vim.api.nvim_create_autocmd("ModeChanged", {
    group = vim.api.nvim_create_augroup("relative_numbers", {}),
    desc = "Use relative numbers in operator-pending modes",
    callback = function(ev)
        if not vim.opt.modifiable:get() then return end
        local pending_modes = {"v", "V", "\22", "no"}
        local mode = vim.split(ev.match, ":")[2]
        vim.opt_local.relativenumber = vim.list_contains(pending_modes, mode)
    end
})

vim.api.nvim_create_autocmd("BufReadPost", {
    group = "options",
    desc = "Prevent modifying files outside the project or working tree",
    callback = function(ev)
        local previous_buf = vim.fn.bufnr("#")
        if previous_buf < 1 then return end

        local root = nil

        -- Try to find the project root by (ab?)using the LSP root markers.
        -- Update once https://github.com/neovim/neovim/issues/34622 is closed.
        for _, client in ipairs(vim.lsp.get_clients({bufnr = previous_buf})) do
            root = client.root_dir
            if root ~= nil then
                break
            end
        end

        -- If the LSP trick didn't work, fall back to using the root of the Git
        -- repository.
        -- Or, if not in a Git repository, use the current working directory.
        -- This isn't ideal, so might remove this fallback, however one nice
        -- feature is it forces root to be non-optional, removing a possible
        -- error condition.
        if root == nil then
            root = vim.fs.root(vim.api.nvim_buf_get_name(previous_buf), ".git")
                   or vim.fn.getcwd()
        end

        if not vim.fs.relpath(root, vim.api.nvim_buf_get_name(ev.buf)) then
            vim.opt_local.readonly = true
            vim.opt_local.modifiable = false
        end
    end
})
