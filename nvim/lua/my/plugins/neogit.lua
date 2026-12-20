return {
    "NeogitOrg/neogit",
    dependencies = {
        "nvim-lua/plenary.nvim",  -- required
        -- "sindrets/diffview.nvim", -- optional - Diff integration
        "dlyongemallo/diffview.nvim",
        "esmuellert/codediff.nvim", -- inline diff viewer
        "nvim-telescope/telescope.nvim", -- optional
        "ibhagwan/fzf-lua",              -- optional
    },
    opts = {
        diff_viewer = "codediff",         -- inline diffs instead of diffview's side-by-side
        treesitter_diff_highlight = true, -- syntax colours in diff hunks
        word_diff_highlight = true,       -- already on by default
        commit_view = {
            kind = "tab",
        },
    },
}
