return {
    "esmuellert/codediff.nvim",
    opts = {
        diff = {
            layout = "inline",
            jump_to_first_change = true,
            highlight_added_deleted_files = true,
            gutter_signs = true,
            compute_moves = false,
            cycle_hunks_across_files = true,
            compact = true
        },
        keymaps = {
            view = {
                toggle_layout = "t", -- or false to disable
            },
        },
        explorer = {
            position = "left",          -- "left" or "bottom"
            hidden = false,             -- Initial visibility state
            width = 40,                 -- Width when position is "left" (columns)
            auto_refresh = true,        -- Native file watching with polling fallback (R still refreshes manually)
            open_on_empty = false,      -- When true, open the explorer even when the working tree is clean
            indent_markers = true,      -- Show indent markers in tree view (│, ├, └)
            initial_focus = "modified", -- Initial focus: "explorer", "original", or "modified"
            auto_open_on_cursor = true, -- Rebind j/k/Down/Up in the explorer to also open the file under the cursor
            line_stats = {
                enabled = true,                    -- Fetch and show Git line statistics
                count_untracked = false,           -- Count untracked file lines as insertions
                max_untracked_bytes = 1024 * 1024, -- Skip larger untracked files
            },
        }
    },
}
