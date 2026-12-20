local on_lsp_attach = function(event)
    local nmap = function(keys, func, desc)
        vim.keymap.set('n', keys, func, { buffer = event.buf, desc = desc })
    end

    nmap("<leader>cr", vim.lsp.buf.rename, 'Rename')
    vim.keymap.set({ "n", "v" }, "<leader>ca", ":Lspsaga code_action<cr>", { desc = 'Code Action' })
    vim.keymap.set({ "n", "v" }, "<leader>cA", require("actions-preview").code_actions, { desc = 'Code Action menu' })
    nmap("<leader>cf", vim.lsp.buf.format, "Format code")

    nmap("<leader>cd", vim.lsp.buf.definition, 'Goto Definition')
    nmap("<leader>cu", require('telescope.builtin').lsp_references, 'Goto References')
    nmap("<leader>ci", require('telescope.builtin').lsp_implementations, 'Implementations')
    nmap("<leader>cs", require('telescope.builtin').lsp_document_symbols, 'Document Symbols')
    nmap("<leader>cs", require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Workspace Symbols')

    nmap("<c-s-j>", vim.lsp.buf.hover, 'Hover Documentation')
    nmap("<c-s-k>", vim.lsp.buf.signature_help, 'Signature Documentation')

    local cmp = require("cmp")
    cmp.setup {
        mapping = {
            ["<cr>"] = function(fallback)
                if cmp.visible() then
                    cmp.confirm({ select = true })
                else
                    fallback()
                end
            end,
            ["<tab>"] = function(fallback)
                if cmp.visible() then
                    cmp.select_next_item()
                else
                    fallback()
                end
            end,
            ["<c-space>"] = cmp.mapping.complete(),
            ["<c-e>"] = cmp.mapping.abort(),
        },
        snippet = {
            expand = function(args)
                require 'luasnip'.lsp_expand(args.body)
            end
        },

        sources = {
            { name = 'nvim_lsp' },
            { name = 'luasnip' },
        },
    }

    nmap("<leader>do", vim.diagnostic.open_float)
    nmap("[e", ':Lspsaga diagnostic_jump_prev<cr>')
    nmap("]e", ':Lspsaga diagnostic_jump_next<cr>')
    nmap("<leader>dd", '<cmd>Telescope diagnostics<CR>')

    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    if client:supports_method('textDocument/documentHighlight') then
        vim.cmd([[autocmd CursorHold  <buffer> lua vim.lsp.buf.document_highlight()]])
        vim.cmd([[autocmd CursorHoldI <buffer> lua vim.lsp.buf.document_highlight()]])
    end
    vim.cmd([[autocmd CursorMoved <buffer> lua vim.lsp.buf.clear_references()]])

    require("workspace-diagnostics").populate_workspace_diagnostics(client, event.buf)
end

vim.api.nvim_create_autocmd('LspAttach', {
    callback = on_lsp_attach,
})


-- TS
vim.lsp.config('ts_ls', {
    filetypes = { "typescript", "typescriptreact" },
    root_markers = { 'package.json', 'package-lock.json' }
})
vim.lsp.enable('ts_ls')

vim.lsp.config('eslint', {
    filetypes = { "typescript", "typescriptreact" },
})
vim.lsp.enable('eslint')

-- PHP
-- PhpActor runs natively on the host (host php 8.5.x matches the container). It only
-- parses sources + reads vendor/, so it needs no Docker. Cross-package navigation into
-- ShipMonk\Framework\* works because platform-php is symlinked into vendor/ on the host.
vim.lsp.config('phpactor', {
    -- Call the host php explicitly. Do NOT rely on the phar's `#!/usr/bin/env php`
    -- shebang: inside the monorepo (direnv on) PATH starts with backend/docker/bin, so
    -- `env php` resolves to the Docker `php` shim, which ships the phar into the container
    -- where ~/bin/phpactor doesn't exist ("Could not open input file").
    cmd = { '/opt/homebrew/bin/php', vim.fn.expand('~/bin/phpactor'), 'language-server' },
    init_options = {
        -- Diagnostics stay in Docker: use `composer check:types:ai` / `check:cs:ai`.
        -- PhpActor's own phpstan/psalm/cs-fixer plugins would shell out to host tools
        -- and can't match the project's containerised, custom config, so keep them off.
        -- auto_config = false stops the startup "enable php-cs-fixer / phpstan?" prompts.
        ["language_server_configuration.auto_config"] = false,
        ["language_server_phpstan.enabled"] = false,
        ["language_server_psalm.enabled"] = false,
        ["language_server_php_cs_fixer.enabled"] = false,
        ["symfony.enabled"] = true,
        ["phpunit.enabled"] = true,
        ["logging.enabled"] = true,
        ["logging.level"] = "debug",
    },
    filetypes = { 'php' },
    -- One workspace per backend/ (or any composer package), so each git worktree gets
    -- its own root and indexes its own vendor/.
    root_markers = { 'composer.json', '.git' },
    workspace_required = false,
})
vim.lsp.enable('phpactor')

-- vim.lsp.config('intelephense', {
--     cmd = { 'intelephense', '--stdio' },
--     init_options = {
--         ["intelephense.maxMemory"] = 8000,
--     },
--     filetypes = { 'php' },
--     root_markers = { "composer.json" },
--     workspace_required = false,
-- })
-- vim.lsp.enable('intelephense')

-- Lua
vim.lsp.config('lua_ls', {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
})
vim.lsp.enable('lua_ls')

-- Python
vim.lsp.config('pylsp', {
    cmd = { 'pylsp' },
    filetypes = { 'python' },
    root_markers = { '.git' },
})
vim.lsp.enable('pylsp')

-- lspconfig.vacuum.setup {
--     cmd = { 'vacuum', 'language-server' },
--     filetypes = { 'yaml.openapi', 'json.openapi' },
-- }

vim.filetype.add({
    extension = {
        ts = function(_, bufnr)
            -- bufnr is -1 when matching by filename only (e.g. Neogit hunks)
            if vim.api.nvim_buf_is_valid(bufnr) then
                local l1 = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
                if l1:find("<%?xml") then return "xml" end
            end
            return "typescript"
        end,
    },
})
