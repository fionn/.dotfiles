vim.api.nvim_create_autocmd("FileType", {
    desc = "Meta-level format on save",
    pattern = {"go", "gomod", "terraform", "rust", "zig"},
    group = vim.api.nvim_create_augroup("format_on_save", {}),
    callback = function()
        vim.api.nvim_create_autocmd("BufWritePre", {
            desc = "Format on save",
            group = "format_on_save",
            callback = function()
                vim.lsp.buf.format({async = false})
            end
        })
    end
})

vim.api.nvim_create_autocmd("InsertEnter", {
    group = vim.api.nvim_create_augroup("inlay_hints", {}),
    desc = "Disable inlay hints",
    callback = function()
        if vim.lsp.inlay_hint.is_enabled() then
            vim.lsp.inlay_hint.enable(false)
            vim.api.nvim_create_autocmd("InsertLeave", {
                group = "inlay_hints",
                desc = "Re-enable inlay hints",
                once = true,
                callback = function()
                    vim.lsp.inlay_hint.enable()
                    return true
                end
            })
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Meta-level codelens support",
    group = vim.api.nvim_create_augroup("codelens", {}),
    pattern = {"*.go", "go.mod"},
    callback = function(ev)
        local bufnr = ev.buf
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/codeLens") then
            vim.lsp.codelens.enable(true, {bufnr = bufnr})
            vim.api.nvim_create_autocmd({"BufEnter", "InsertLeave"}, {
                desc = "Enable codelenses",
                group = "codelens",
                buffer = bufnr,
                callback = function()
                    vim.lsp.codelens.enable(true, {bufnr = bufnr})
                end
            })
            vim.api.nvim_create_autocmd("InsertEnter", {
                desc = "Clear codelenses",
                group = "codelens",
                buffer = bufnr,
                callback = function()
                    vim.lsp.codelens.enable(false, {bufnr = bufnr})
                end
            })
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Highlight source and references on hover",
    group = vim.api.nvim_create_augroup("highlight_on_hover", {}),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/documentHighlight")
           and client:supports_method("textDocument/hover") then
            vim.keymap.set("n", "K",
                function()
                    vim.lsp.buf.hover()
                    vim.lsp.buf.document_highlight()
                end,
                {desc = "Hover", buffer = ev.buf})

            vim.api.nvim_create_autocmd({"CursorMoved", "InsertEnter"}, {
                group = "highlight_on_hover",
                desc = "Clear source and reference highlights",
                buffer = ev.buf,
                callback = vim.lsp.buf.clear_references
            })
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Configure document color",
    group = vim.api.nvim_create_augroup("document_color", {}),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/documentColor") then
            vim.lsp.document_color.enable(true, {client_id = client.id}, {style = "virtual"})
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Fold via LSP",
    group = vim.api.nvim_create_augroup("lsp_fold", {}),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/foldingRange") then
            vim.wo[ev.win][0].foldmethod = "expr"
            vim.wo[ev.win][0].foldexpr = vim.lsp.foldexpr
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Force LSP to override omnifunc",
    group = vim.api.nvim_create_augroup("lsp_omni", {}),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client:supports_method("textDocument/completion") then
            vim.opt_local.omnifunc = "v:lua.vim.lsp.omnifunc"
        end
    end
})

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Workaround for hashicorp/terraform-ls#2039",
    group = vim.api.nvim_create_augroup("terraformls", {}),
    pattern = {"*.tf", "*.tfvars"},
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        if client.name ~= "terraformls" then
            return
        end

        local root_dir = client.config.root_dir
        if not root_dir or vim.fs.dirname(ev.file) == root_dir then
            return
        end

        vim.schedule(function()
            ---@type string?
            local root_level_file = vim.fn.glob(vim.fs.joinpath(root_dir, "*.tf"), true, true)[1]
            if root_level_file then
                vim.fn.bufload(vim.fn.bufadd(root_level_file))
            end
        end)
    end
})

local hover = vim.lsp.buf.hover
---@diagnostic disable-next-line: duplicate-set-field
vim.lsp.buf.hover = function()
    return hover({max_width = 100})
end

vim.lsp.enable("pylsp")
vim.lsp.config("pylsp", {
    -- TODO: configure this.
    -- https://github.com/python-lsp/python-lsp-server/blob/develop/CONFIGURATION.md
    ---@type lspconfig.settings.pylsp
    settings = {
        pylsp = {
            plugins = {
                mccabe = {enabled = false},
                pycodestyle = {enabled = false},
                pyflakes = {enabled = false},
                preload = {enabled = false},
                ruff = {ignore = {"D"}},
                rope = {save_objectdb = false},
                pylsp_mypy = {
                    -- Once https://github.com/python-lsp/pylsp-mypy/pull/83
                    -- makes it mainstream (0.6.9), we can drop this override.
                    overrides = {true, "--no-pretty"}
                }
            }
        }
    }
})

vim.lsp.enable("lua_ls")
vim.lsp.config("lua_ls", {
    ---@type lspconfig.settings.lua_ls
    settings = {
        Lua = {
            diagnostics = {
                neededFileStatus = {
                    ["name-style-check"] = "Opened",
                    ["incomplete-signature-doc"] = "Opened",
                    ["missing-global-doc"] = "Opened",
                    ["missing-local-export-doc"] = "Opened",
                    ["no-unknown"] = "Opened",
                    ["global-element"] = "Opened",
                    ["not-yieldable"] = "Opened"
                }
            },
            completion = {
                keywordSnippet = "Disable",
                showWord = "Disable"
            },
            hint = {enable = true},
            codeLens = {enable = false},
            hover = {enumsLimit = 24},
            format = {
                ---@type { [string]: string }
                defaultConfig = {
                    quote_style = "double",
                    trailing_table_separator = "never",
                    space_around_table_field_list = "false",
                    align_call_args = "false",
                    align_function_params = "true",
                    align_continuous_line_space = "1",
                    align_continuous_assign_statement = "true",  -- Set to "always" to align.
                    end_statement_with_semicolon = "same_line"
                }
            },
            nameStyle = {
                config = {
                    local_name_style = {"snake_case", {type = "ignore", param = "M"}},
                    function_param_name_style = {"snake_case", {type = "ignore", param = "_"}},
                    function_name_style = "snake_case",
                    local_function_name_style = "snake_case",
                    table_field_name_style = {"snake_case", "camel_case", "pascal_case"},
                    global_variable_name_style = "pascal_case",
                    module_name_style = "pascal_case",
                    require_module_name_style = "snake_case",
                    class_name_style = "pascal_case"
                }
            },
            type = {
                checkTableShape = true,
                inferParamType = true
            },
            runtime = {version = "LuaJIT"},
            workspace = {
                checkThirdParty = false
            }
        }
    }
})

vim.lsp.enable("texlab")
vim.lsp.config("texlab", {
    settings = {
        texlab = {
            forwardSearch = {
                executable = "zathura",
                args = {"--synctex-forward", "%l:1:%f", "%p"}
            },
            chktex = {
                onEdit = true,
                onOpenAndSave = true
            },
            completion = {
                matcher = "prefix"
            },
            diagnostics = {
                ignoredPatterns = {"Unused label"}
            }
        }
    }
})

vim.lsp.enable("gopls")
vim.lsp.config("gopls", {
    ---@type lspconfig.settings.gopls
    settings = {
        gopls = {
            matcher = "caseSensitive",
            semanticTokenTypes = {
                variable = false
            },
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true
            },
            codelenses = {
                regenerate_cgo = false,
                test = true,
                vendor = false,
                tidy = false
            }
        }
    },
    capabilities = {
        textDocument = {
        ---@diagnostic disable-next-line: missing-fields
            semanticTokens = {
                tokenModifiers = {
                    -- This is the default list of token modifiers, plus
                    -- "format".
                    "declaration", "definition", "readonly", "static",
                    "deprecated", "abstract", "async", "modification",
                    "documentation", "defaultLibrary", "format"
                }
            }
        }
    }
})

vim.lsp.enable("terraformls")
vim.lsp.config("terraformls", {
    cmd = {"terraform-ls", "serve", "-log-file=/tmp/terraform-ls-{{timestamp}}.log"},
    capabilities = {
        experimental = {
            showReferencesCommandId = false
        }
    }
})

vim.lsp.enable({
    "ansiblels",
    "bashls",
    "golangci_lint_ls",
    "hls",
    "clangd",
    "rust_analyzer",
    "tflint",
    "marksman",
    "yamlls",
    "tsc",
    "zizmor",
    "jsonls",
    "html",
    "cssls",
    "zls"
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()
---@cast capabilities lsp.ClientCapabilities
capabilities.textDocument.completion.completionItem.snippetSupport = false

vim.lsp.config("*", {
    capabilities = capabilities
})
