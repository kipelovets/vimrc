local M = {}

local MAX_LABEL_LENGTH = 20

local function is_floating(win)
    return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function is_normal_window_of(tab, win)
    return win ~= nil
        and vim.api.nvim_win_is_valid(win)
        and vim.api.nvim_win_get_tabpage(win) == tab
        and not is_floating(win)
end

local function last_focused_normal_window(tab)
    local focused = vim.api.nvim_tabpage_get_win(tab)
    if is_normal_window_of(tab, focused) then
        return focused
    end
    local remembered = vim.t[tab].last_normal_window
    if is_normal_window_of(tab, remembered) then
        return remembered
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if not is_floating(win) then
            return win
        end
    end
end

local function truncate(label)
    if vim.fn.strchars(label) <= MAX_LABEL_LENGTH then
        return label
    end
    return vim.fn.strcharpart(label, 0, MAX_LABEL_LENGTH - 1) .. "…"
end

local function neogit_view_label(filetype)
    local without_view_suffix = filetype:gsub("View$", "")
    local spaced_words = without_view_suffix:gsub("(%l)(%u)", "%1 %2")
    return spaced_words
end

local function buffer_label(buf)
    local filetype = vim.bo[buf].filetype
    local buftype = vim.bo[buf].buftype
    if vim.startswith(filetype, "Neogit") then
        return neogit_view_label(filetype)
    end
    if buftype == "" then
        return vim.fs.basename(vim.api.nvim_buf_get_name(buf))
    end
    return filetype ~= "" and filetype or buftype
end

local function tab_name(tab, win)
    local number = tostring(vim.api.nvim_tabpage_get_number(tab))
    local label = truncate(buffer_label(vim.api.nvim_win_get_buf(win)))
    if label == "" then
        return number
    end
    local statusline_safe_label = label:gsub("%%", "%%%%")
    return number .. " " .. statusline_safe_label
end

function M.refresh()
    local changed = false
    for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
        local win = last_focused_normal_window(tab)
        if win then
            vim.t[tab].last_normal_window = win
            local name = tab_name(tab, win)
            if vim.t[tab].name ~= name then
                vim.t[tab].name = name
                changed = true
            end
        end
    end
    if changed then
        vim.cmd.redrawtabline()
    end
end

function M.setup()
    local refresh_pending = false
    local function schedule_refresh()
        if refresh_pending then
            return
        end
        refresh_pending = true
        vim.schedule(function()
            refresh_pending = false
            M.refresh()
        end)
    end

    vim.api.nvim_create_autocmd({
        "BufEnter",
        "BufFilePost",
        "CmdlineLeave",
        "FileType",
        "TabClosed",
        "TabEnter",
        "TermOpen",
        "WinClosed",
        "WinEnter",
    }, {
        group = vim.api.nvim_create_augroup("my.tab-names", { clear = true }),
        callback = schedule_refresh,
    })
    schedule_refresh()
end

return M
