-- python lsp
vim.lsp.config("suhpy", {
    cmd = { 'basedpyright-langserver', '--stdio' },
	-- cmd = { "zuban", "server" },
    filetypes = { 'python' },
    root_markers = {
        'pyproject.toml',
        'setup.py',
        'setup.cfg',
        'requirements.txt',
        'Pipfile',
    },

    settings = {
        basedpyright = {
            analysis = {
                typeCheckingMode = "off",
                diagnosticMode = "openFilesOnly",
                autoImportCompletions = true,
                autoFormatStrings = true,
                inlayHints = {
                    callArgumentNames = true,
                    callArgumentNamesMatching = true,
                }
            }
        }
    },

    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })
    end
})
vim.lsp.enable("suhpy")


-- typst lsp
vim.lsp.config("typstlsp",  {
    cmd = { "tinymist" },
    filetypes = { "typst" },
    settings = {
        formatterMode = "typstyle",
        exportPdf = "onSave",
        outputPath = "$root/build/$dir/$name",
        semanticTokens = "enable"
    },

    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })
    end
})
vim.lsp.enable("typstlsp")


-- C++ lsp
vim.lsp.config("clangd", {
    cmd = { 'clangd', '--background-index' },
    root_markers = { ".git"},
    filetypes = { 'c', 'cpp' , "cuda"},
    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })
    end,
})
vim.lsp.enable({'clangd'})


-- rust lsp
vim.lsp.config("rust-analyzer", {
    cmd = { 'rust-analyzer' },
    root_markers = { ".git", "Cargo.toml" },
    filetypes = { 'rust' },

    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })
    end,
})
vim.lsp.enable({'rust-analyzer'})


-- language tool lsp
-- language tool helper functions
local language_id_mapping = {
    bib = 'bibtex',
    pandoc = 'markdown',
    plaintex = 'tex',
    rnoweb = 'rsweave',
    rst = 'restructuredtext',
    tex = 'latex',
    text = 'plaintext',
}

-- add to dictionary helpers
local dict_path = vim.fn.stdpath("data") .. "/ltex_dictionary.json"

local function load_dict()
    if vim.fn.filereadable(dict_path) == 0 then
        return {}
    end
    local lines = vim.fn.readfile(dict_path)
    local content = table.concat(lines, "\n")
    if content == "" then
        return {}
    end
    local ok, decoded = pcall(vim.json.decode, content)
    return (ok and type(decoded) == "table") and decoded or {}
end

local function save_dict(dict)
    local ok, encoded = pcall(vim.json.encode, dict)
    if ok then
        vim.fn.writefile({ encoded }, dict_path)
    end
end

local function add_to_dictionary(command, ctx)
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    local arg = command.arguments and command.arguments[1]
    if not client or not arg or not arg.words then
        return
    end

    local persisted = load_dict()
    client.settings = client.settings or {}
    client.settings.ltex = client.settings.ltex or {}
    client.settings.ltex.dictionary = client.settings.ltex.dictionary or {}

    for lang, words in pairs(arg.words) do
        local p_list = persisted[lang] or {}
        local c_list = client.settings.ltex.dictionary[lang] or {}
        for _, w in ipairs(words) do
            if not vim.tbl_contains(p_list, w) then
                table.insert(p_list, w)
            end
            if not vim.tbl_contains(c_list, w) then
                table.insert(c_list, w)
            end
        end
        persisted[lang] = p_list
        client.settings.ltex.dictionary[lang] = c_list
    end

    save_dict(persisted)
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end


-- disable rules helpers
local disabled_rules_path = vim.fn.stdpath("data") .. "/ltex_disabled_rules.json"

local function load_disabled_rules()
    if vim.fn.filereadable(disabled_rules_path) == 0 then
        return {}
    end
    local lines = vim.fn.readfile(disabled_rules_path)
    local content = table.concat(lines, "\n")
    if content == "" then
        return {}
    end
    local ok, decoded = pcall(vim.json.decode, content)
    return (ok and type(decoded) == "table") and decoded or {}
end

local function save_disabled_rules(rules)
    local ok, encoded = pcall(vim.json.encode, rules)
    if ok then
        vim.fn.writefile({ encoded }, disabled_rules_path)
    end
end

local function disable_rules(command, ctx)
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    local arg = command.arguments and command.arguments[1]
    if not client or not arg or not arg.ruleIds then
        return
    end

    local persisted = load_disabled_rules()
    client.settings = client.settings or {}
    client.settings.ltex = client.settings.ltex or {}
    client.settings.ltex.disabledRules = client.settings.ltex.disabledRules or {}

    for lang, rule_ids in pairs(arg.ruleIds) do
        local p_list = persisted[lang] or {}
        local c_list = client.settings.ltex.disabledRules[lang] or {}
        for _, r in ipairs(rule_ids) do
            if not vim.tbl_contains(p_list, r) then
                table.insert(p_list, r)
            end
            if not vim.tbl_contains(c_list, r) then
                table.insert(c_list, r)
            end
        end
        persisted[lang] = p_list
        client.settings.ltex.disabledRules[lang] = c_list
    end

    save_disabled_rules(persisted)
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end


-- hide_false_positives helpers
local hidden_fp_path = vim.fn.stdpath("data") .. "/ltex_hidden_false_positives.json"

local function load_hidden_false_positives()
    if vim.fn.filereadable(hidden_fp_path) == 0 then
        return {}
    end
    local lines = vim.fn.readfile(hidden_fp_path)
    local content = table.concat(lines, "\n")
    if content == "" then
        return {}
    end
    local ok, decoded = pcall(vim.json.decode, content)
    return (ok and type(decoded) == "table") and decoded or {}
end

local function save_hidden_false_positives(hidden)
    local ok, encoded = pcall(vim.json.encode, hidden)
    if ok then
        vim.fn.writefile({ encoded }, hidden_fp_path)
    end
end

local function hide_false_positives(command, ctx)
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    local arg = command.arguments and command.arguments[1]
    if not client or not arg or not arg.falsePositives then
        return
    end

    local persisted = load_hidden_false_positives()
    client.settings = client.settings or {}
    client.settings.ltex = client.settings.ltex or {}
    client.settings.ltex.hiddenFalsePositives = client.settings.ltex.hiddenFalsePositives or {}

    for lang, fps in pairs(arg.falsePositives) do
        local p_list = persisted[lang] or {}
        local c_list = client.settings.ltex.hiddenFalsePositives[lang] or {}
        for _, fp in ipairs(fps) do
            if not vim.tbl_contains(p_list, fp) then
                table.insert(p_list, fp)
            end
            if not vim.tbl_contains(c_list, fp) then
                table.insert(c_list, fp)
            end
        end
        persisted[lang] = p_list
        client.settings.ltex.hiddenFalsePositives[lang] = c_list
    end

    save_hidden_false_positives(persisted)
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end

vim.lsp.config("ltex-ls-plus", {
    cmd = { 'ltex-ls-plus'  },

    root_markers = { ".git" },
    filetypes = {
        'asciidoc',
        'bib',
        'context',
        'gitcommit',
        'html',
        'markdown',
        'org',
        'pandoc',
        'plaintex',
        'quarto',
        'mail',
        --'mdx',
        'rmd',
        'rnoweb',
        'rst',
        'tex',
        'text',
        'typst',
        'xhtml',
    },

    get_language_id = function(_, filetype)
        return language_id_mapping[filetype] or filetype
    end,
    settings = {
        ltex = {
            dictionary = {
                ['en-US'] = words,
                ['en-GB'] = words,
            },
            language = "en-GB",
            enabled = {
                'asciidoc',
                'bib',
                'context',
                'gitcommit',
                'html',
                'markdown',
                'org',
                'pandoc',
                'plaintex',
                'quarto',
                'mail',
                'mdx',
                'rmd',
                'rnoweb',
                'rst',
                'tex',
                'latex',
                'text',
                'typst',
                'xhtml',
            },
        },
    },

    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })

        if client.name == "ltex-ls-plus" then -- match your configured client.name
            local persisted = load_dict()
            if not vim.tbl_isempty(persisted) then
                client.settings = client.settings or {}
                client.settings.ltex = client.settings.ltex or {}
                client.settings.ltex.dictionary = client.settings.ltex.dictionary or {}
                for lang, words in pairs(persisted) do
                    local existing = client.settings.ltex.dictionary[lang] or {}
                    for _, w in ipairs(words) do
                        if not vim.tbl_contains(existing, w) then
                            table.insert(existing, w)
                        end
                    end
                    client.settings.ltex.dictionary[lang] = existing
                end
                client:notify("workspace/didChangeConfiguration", { settings = client.settings })
            end

            client.commands = client.commands or {}
            client.commands["_ltex.addToDictionary"] = add_to_dictionary

            local persisted_rules = load_disabled_rules()
            if not vim.tbl_isempty(persisted_rules) then
                client.settings = client.settings or {}
                client.settings.ltex = client.settings.ltex or {}
                client.settings.ltex.disabledRules = client.settings.ltex.disabledRules or {}
                for lang, rule_ids in pairs(persisted_rules) do
                    local existing = client.settings.ltex.disabledRules[lang] or {}
                    for _, r in ipairs(rule_ids) do
                        if not vim.tbl_contains(existing, r) then
                            table.insert(existing, r)
                        end
                    end
                    client.settings.ltex.disabledRules[lang] = existing
                end
                client:notify("workspace/didChangeConfiguration", { settings = client.settings })
            end

            client.commands["_ltex.disableRules"] = disable_rules

            local persisted_fp = load_hidden_false_positives()
            if not vim.tbl_isempty(persisted_fp) then
                client.settings = client.settings or {}
                client.settings.ltex = client.settings.ltex or {}
                client.settings.ltex.hiddenFalsePositives = client.settings.ltex.hiddenFalsePositives or {}
                for lang, fps in pairs(persisted_fp) do
                    local existing = client.settings.ltex.hiddenFalsePositives[lang] or {}
                    for _, fp in ipairs(fps) do
                        if not vim.tbl_contains(existing, fp) then
                            table.insert(existing, fp)
                        end
                    end
                    client.settings.ltex.hiddenFalsePositives[lang] = existing
                end
                client:notify("workspace/didChangeConfiguration", { settings = client.settings })
            end

            client.commands["_ltex.hideFalsePositives"] = hide_false_positives
        end
        vim.keymap.set("n", "<leader>vtd", function()
            vim.lsp.buf.code_action({
                filter = function(action)
                    return action.command and action.command.command == "_ltex.addToDictionary"
                end,
                apply = true,
            })
        end, { buffer = bufnr, desc = "LTeX: Add word to dictionary" })

    end,
})
vim.lsp.enable({'ltex-ls-plus'})


-- show pop up menu
vim.cmd("set completeopt=fuzzy,menuone,popup,noselect")

-- keymaps for interacting with autocomplete
-- suggestions
vim.keymap.set('i', '<Tab>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-n>'
    else
        return '<Tab>'
    end
end, { expr = true, remap = false })

vim.keymap.set('i', '<S-Tab>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-p>'
    else
        return '<S-Tab>'
    end
end, { expr = true, remap = false })

vim.keymap.set('i', '<CR>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-y>'
    else
        return '<CR>'
    end
end, { expr = true, remap = false })


-- keymaps for using lsp functions
vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts)
vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
