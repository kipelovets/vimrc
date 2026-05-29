return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    branch = 'main',
    config = function()
        local langs = { 'java', 'c', 'lua', 'vim', 'vimdoc', 'query', 'elixir', 'javascript', 'typescript', 'html', 'yaml', 'php', 'go', 'bash', 'tsx' }
        local treesitter = require("nvim-treesitter")
        treesitter.setup()
        treesitter.install(langs)

        vim.api.nvim_create_autocmd('FileType', {
            pattern = langs,
            callback = function()
                -- syntax highlighting, provided by Neovim
                vim.treesitter.start()
                -- folds, provided by Neovim (I don't like folds)
                vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
                vim.wo.foldmethod = 'expr'
                -- indentation, provided by nvim-treesitter
                vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end,
        })
    end
}
