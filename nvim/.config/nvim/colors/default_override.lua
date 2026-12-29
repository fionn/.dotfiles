vim.api.nvim_create_autocmd({"UIEnter", "ColorScheme"}, {
    -- Adapted from
    -- https://github.com/neovim/neovim/issues/16572#issuecomment-1954420136
    -- to let the background fill to the edges of an OSC-11-supporting terminal.
    group = vim.api.nvim_create_augroup("osc11", {}),
    desc = "Extend background to terminal",
    callback = function()
        local normal = vim.api.nvim_get_hl(0, {name = "Normal"})
        if normal.bg then
            vim.api.nvim_ui_send(string.format("\027]11;#%06x\027\\", normal.bg))
            vim.api.nvim_create_autocmd("UILeave", {
                group = "osc11",
                desc = "Restore terminal background",
                callback = function()
                    io.stdout:write("\027]111\027\\")
                end
            })
        end
    end
})

vim.g.colors_name = "default_override"

-- Default colours are defined in
-- https://github.com/neovim/neovim/blob/master/src/nvim/highlight_group.c.

local highlights = {
    Normal = {bg = "#0b0c0f"},

    ColorColumn = {bg = "#121212"},

    CursorLineNr = {fg="#adadad"},

    Visual = {bg = "#323239"},

    FloatBorder = {fg = "NvimDarkGrey4"},

    Conceal = {fg = "NvimLightGrey2"},

    Added = {fg = "Green"},
    Changed = {fg = "#bbbb00"},
    Removed = {fg = "Red3"},

    diffLine = {fg = "NvimLightCyan"},
    diffFile = {fg = "DarkCyan"},
    diffOldFile = {fg = "DarkRed"},
    diffNewFile = {fg = "DarkGreen"},
    diffIndexLine = {fg = "DarkCyan"},
    diffSubname = {fg = "Grey", bold = true},
    diffNoEol = {link = "WarningMsg"},

    GitSignsStagedDelete = {link = "DiffOldFile", bold = true},

    gitcommitSummary = {link = "Title"},

    GitConflictCurrent = {bg = "#041e15"},
    GitConflictAncestor = {bg = "#1a1b1c"},
    GitConflictIncoming = {bg = "#002a3c"},

    GitConflictCurrentLabel = {fg = "#0b0c0f", bg = "NvimDarkGreen", bold = true},
    GitConflictAncestorLabel = {fg = "#0b0c0f", bg = "NvimDarkGrey4", bold = true},
    GitConflictIncomingLabel = {fg = "#0b0c0f", bg = "NvimDarkBlue", bold = true},

    UndotreeTimeStamp = {link = "Normal"},
    UndotreeNode = {link = "Normal"},

    NetrwClassify = {link = "Normal"},
    NetrwTreeBar = {fg = "NvimDarkGrey3"},

    QuickFixLine = {bg = "NvimDarkGrey2", bold = true},
    qfFileName = {link = "Identifier"},
    qfLineNr = {fg = "NvimLightGreen"},

    StatusLine = {fg = "Black", bg = "NvimLightGrey4"},
    StatusLineModeNormal = {fg = "Black", bg = "NvimDarkBlue", bold = true},
    StatusLineModeInsert = {fg = "Black", bg = "Green", bold = true},
    StatusLineModeVisual = {fg = "Black", bg = "NvimDarkGrey4", bold = true},
    StatusLineModeReplace = {fg = "Black", bg = "NvimDarkRed", bold = true},
    StatusLineModeCommand = {fg = "NvimLightGrey4", bg = "Grey8", bold = true},
    StatusLineModeTerminal = {link = "StatusLineModeCommand"},
    StatusLineModeUnknown = {fg = "Black", bg = "DarkOrange3", bold = true},

    WildMenu = {fg = "NvimLightGrey3", bg = "None"},

    Function = {fg = "Yellow2"},
    Type = {fg = "#decd92"},
    Comment = {italic = true, fg = "#6a6a6a"},
    Special = {fg = "#008cb3"},
    Number = {fg = "Violet"},
    Boolean = {link = "Number"},
    Constant= {fg = "Peru"},
    PreProc = {fg = "CornflowerBlue"},
    Statement = {fg = "SteelBlue1"},

    Tag = {link = "Identifier"},

    manSubHeading = {link = "manSectionHeading"},

    CmpItemAbbrMatch = {bold = true},
    CmpItemAbbrDeprecated = {strikethrough = true},
    CmpItemKind = {link = "Identifier"},
    CmpItemMenu = {link = "Comment"},

    LspReferenceText = {bg = "#272114"},
    LspReferenceWrite = {bg = "#272114", bold = true},
    LspInlayHint = {fg = "#7ba1ba", bg = "#0c1012", italic = true},
    LspCodeLens = {link = "LspInlayHint"},
    LspCodeLensSeparator = {fg = "#6a6a6a"},

    DiagnosticError = {fg = "DarkRed"},
    DiagnosticStatusError = {fg = "NvimDarkRed"},
    DiagnosticVirtualTextError = {fg = "NvimDarkRed", bg = "#1a0000"},
    DiagnosticUnderlineError = {undercurl = true, sp = "DarkRed"},

    DiagnosticWarn = {fg = "DarkYellow"},
    DiagnosticStatusWarn = {fg = "NvimDarkYellow"},
    DiagnosticVirtualTextWarn = {fg = "NvimDarkYellow", bg = "#0f0f00"},
    DiagnosticUnderlineWarn = {undercurl = true, sp = "DarkYellow"},

    DiagnosticInfo = {fg = "SteelBlue"},
    DiagnosticStatusInfo = {fg = "NvimDarkBlue"},
    DiagnosticVirtualTextInfo = {fg = "NvimDarkBlue", bg = "#001024"},
    DiagnosticUnderlineInfo = {undercurl = true, sp = "SteelBlue"},

    DiagnosticHint = {fg = "DarkGreen"},
    DiagnosticStatusHint = {fg = "NvimDarkGreen"},
    DiagnosticVirtualTextHint = {fg = "NvimDarkGreen", bg = "#001a00"},
    DiagnosticUnderlineHint = {undercurl = true, sp = "DarkGreen"},

    DiagnosticUnnecessary = {undercurl = true},

    DiagnosticOK = {fg = "#93d690"},

    ["@branch.gitcommit"] = {link = "gitcommitBranch"},
    ["@comment.error.gitcommit"] = { link = "@none"},
    ["@string.special.path.gitcommit"] = {link = "Constant"},

    ["@text.literal"] = {fg = "NvimLightGrey2"},
    markdownCode = {link = "@text.literal"},
    markdownCodeBlock = {link = "markdownCode"},

    ["@tag.delimiter"] = {link = "Delimiter"},

    ["@function.builtin"] = {link = "Function"},
    ["@function.call"] = {link = "Function"},
    ["@function.method.call"] = {link = "@function.call"},
    ["@type.builtin"] = {link = "Type"},
    ["@variable.builtin"] = {link = "Keyword"},
    ["@variable.builtin.python"] = {link = "Identifier"},
    ["@keyword.import"] = {link = "Include"},
    ["@keyword.directive"] = {fg = "SteelBlue4"},
    ["@constructor"] = {link = "Type"},
    ["@constructor.lua"] = {link = "Delimiter"},
    ["@markup.raw"] = {link = "@text.literal"},
    ["@markup.raw.markdown_inline"] = {link = "markdownCode"},
    ["@markup.raw.block.markdown"] = {link = "markdownCodeBlock"},
    ["@markup.raw.block.vimdoc"] = {},
    ["@markup.quote"] = {fg = "NvimLightGrey4"},
    ["@markup.list"] = {link = "Number"},
    ["@tag.attribute"] = {link = "PreProc"},
    ["@attribute.diff"] = {link = "diffLine"},
    ["@string.special.path.diff"] = {link = "diffFile"},
    ["@constant.builtin"] = {link = "Identifier"},

    -- gopls is the only language server that sends the "format" modifier token,
    -- so restrict the highlight to Go.
    ["@lsp.mod.format.go"] = {link = "@string.special"},
    ["@lsp.mod.documentation.lua"] = {link = "PreProc"},
    ["@lsp.mod.global.lua"] = {link = "Identifier"},

    zshKSHFunction = {link = "Function"},

    TexMathMatcher = {link = "Normal"},
    texMathZoneX = {link = "TexMathMatcher"},
    texMathZoneW = {link = "TexMathMatcher"},
    texRefZone = {link = "@markup.link"},

    ["@markup.math.latex"] = {link = "Identifier"},
    ["@function.macro.latex"] = {link = "Statement"},
    ["@function.latex"] = {link = "@function.macro.latex"},
}

for group, options in pairs(highlights) do
    vim.api.nvim_set_hl(0, group, options)
end
