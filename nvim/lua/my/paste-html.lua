-- Paste the system clipboard's HTML content as Markdown (preserving links).
-- Requires: pandoc, and one of xclip / wl-paste / pbpaste depending on OS.
--
-- macOS stores rich clipboard data as an AppleScript "«class HTML»" record,
-- which osascript prints as `«data HTML<hex bytes>»`. Decode that hex blob
-- entirely in Lua to avoid fragile shell/perl quoting.
local function get_html_clipboard_mac()
  local raw = vim.fn.system({ "osascript", "-e", "get the clipboard as «class HTML»" })
  if vim.v.shell_error ~= 0 or raw == "" then
    return nil
  end

  local hex = raw:match("«data HTML(%x+)»")
  if not hex then
    return nil
  end

  local bytes = hex:gsub("%x%x", function(h)
    return string.char(tonumber(h, 16))
  end)
  return bytes
end

local function get_html_clipboard()
  if vim.fn.has("mac") == 1 then
    return get_html_clipboard_mac()
  end

  local cmd
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-paste") == 1 then
    -- Wayland
    cmd = { "wl-paste", "--type", "text/html" }
  else
    -- X11 (most common on Linux)
    cmd = { "xclip", "-selection", "clipboard", "-t", "text/html", "-o" }
  end

  local result = vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 or result == "" then
    return nil
  end
  return result
end

local function html_to_markdown(html)
  local result = vim.fn.system({ "pandoc", "-f", "html", "-t", "gfm-raw_html" }, html)
  if vim.v.shell_error ~= 0 then
    vim.notify("pandoc conversion failed: " .. result, vim.log.levels.ERROR)
    return nil
  end

  -- Pandoc emits a lone "\" on otherwise-empty lines as a hard-line-break
  -- marker (often left behind when splitting content out of <div>s).
  -- Turn those into plain blank lines.
  local lines = vim.split(result, "\n", { plain = true })
  for i, line in ipairs(lines) do
    if line:match("^%s*\\%s*$") then
      lines[i] = ""
    end
  end
  return table.concat(lines, "\n")
end

local function paste_html_as_markdown()
  local html = get_html_clipboard()
  if not html then
    vim.notify("No HTML found on clipboard, falling back to normal paste", vim.log.levels.WARN)
    vim.cmd("normal! \"+p")
    return
  end

  local md = html_to_markdown(html)
  if not md then return end

  -- Trim trailing blank lines/newline pandoc adds
  md = md:gsub("%s+$", "")

  local lines = vim.split(md, "\n", { plain = true })
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, lines)
end

local M = {}
M.paste_html_as_markdown = paste_html_as_markdown

return M
