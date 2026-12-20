# Viewing Neogit commit diffs: options compared

What I want: a **file list panel** (like Diffview's), **`<Tab>` to the next file**, and an
**inline patch view** (like codediff's `inline` layout) instead of side by side, opened from
the **Neogit log**.

Findings from 2026-12-20. Each item says whether it was **checked** (read in the installed plugin
code or tested in headless nvim) or **from the README only** (not tried).

## Current setup

- Neogit (`NeogitOrg/neogit` @ `d2e984a`). Its options are in `nvim/lua/my/plugins/neogit.lua`:
  - `treesitter_diff_highlight = true`: syntax colours in Neogit's own diff hunks.
  - `diff_viewer = "codediff"`: `d d` opens diffs in codediff.
- codediff.nvim (`esmuellert/codediff.nvim`) in `nvim/lua/my/plugins/codediff.lua`, with
  `diff = { layout = "inline" }`.
- Diffview (`sindrets/diffview.nvim`) is still installed. Neogit and `gitlab.lua` both list it as a
  dependency.

## Neogit: how diffs are opened (checked)

- From the Neogit log view (`l l`), the commit view (`<CR>`) or the status buffer's Recent commits
  section, press `d` to open the Diff popup:
  - `d d` ("this") opens the commit under the cursor in the external diff viewer.
  - `d h` opens the diff from that commit to HEAD.
  - In the log view, select several commits with `V`, then `d d` to diff them as one range.
- `diff_viewer` can be `"diffview"`, `"codediff"`, `"diffbandit"` or `nil`. With `nil`, Neogit
  uses Diffview if it's installed, otherwise codediff.
- Neogit's **commit view** (`<CR>` on a commit) is the only view that shows the full message,
  author and dates.

### Gotcha: no Treesitter highlighting in `.ts` hunks (checked, fixed)

To pick a parser, Neogit calls `vim.filetype.match { filename = ... }`. Neovim decides whether
`.ts` is TypeScript or Qt translation XML by reading the first line, so with a filename only it
finds no type and highlighting is skipped. Fixed with a `vim.filetype.add` rule for `ts` that
returns `"typescript"` when no valid buffer exists. When matching by filename only, Neovim passes
buffer `-1` and silently ignores errors, so check `nvim_buf_is_valid(bufnr)` before reading lines.

## Diffview (`sindrets/diffview.nvim`)

- File panel and `<Tab>`/`<S-Tab>` between files: yes.
- Inline view: **no** (checked against the installed copy, last commit 2024-06-13). Layouts are
  `diff2_horizontal`, `diff2_vertical`, `diff3_*` and `diff4_mixed`, plus `diff1_plain`, which only
  works in the merge tool. `diff2_vertical` just stacks old above new.
- Commit info: the file panel for a single commit shows the revision, not the message or author.
  `:DiffviewFileHistory` lists author, date and subject per commit.

## codediff.nvim (`esmuellert/codediff.nvim`)

- Inline view: yes, with `diff = { layout = "inline" }`. `t` switches between inline and side by
  side, and `:CodeDiff --inline` opens one diff inline. Currently installed and set up (checked in
  headless nvim).
- Needs a native library, which it downloads on first use or builds with `./build.sh`.
- Next/previous file: `]f` / `[f`.
- Commit info:
  - Neogit opens a plain compare of `<sha>^` and `<sha>`, which is a file list with **no commit
    info** (checked in Neogit's `integrations/codediff.lua`).
  - `:CodeDiff history [range] [file]` has a panel listing each commit's subject, short hash,
    author, date (set with `history.date_format`, default `"%ar"`), branch and tag names, and
    file/line counts. It shows only the **subject line**, not the full message (checked in
    `ui/history/render.lua`).
- I didn't like either view.

## diffbandit.nvim (`CoreyKaylor/diffbandit.nvim`). From the README only

- Neogit supports it (`diff_viewer = "diffbandit"`).
- Inline view: **no**. It's always side by side; the README says it avoids "a traditional
  unified or forced-alignment view".
- Has a file list, with `]f` / `[f`. Needs Neovim 0.10 or newer.

## diffview-plus (`dlyongemallo/diffview.nvim`, a maintained Diffview fork). From the README only

- **Closest match.** Keeps Diffview's file panel and adds a `diff1_inline` layout: added and
  deleted lines in one window, with Treesitter highlighting kept on both. `view.inline.style`
  chooses `"unified"` or `"overleaf"`.
- Should be a drop-in replacement (same `diffview` module and commands), so Neogit's existing
  `diff_viewer = "diffview"` support should work.
- Not yet confirmed:
  - The README shows `diff1_inline` for working changes and file history, but doesn't say it
    works for a **single past commit** (`<sha>^!`, which is what Neogit opens).
  - It doesn't mention showing commit message or author in the file panel.
- To try it:
  1. Replace `sindrets/diffview.nvim` with `dlyongemallo/diffview.nvim` in **both** `neogit.lua`
     and `gitlab.lua`. Both repos have the same folder name, so they would clash in Lazy.
  2. Set `view = { default = { layout = "diff1_inline" }, file_history = { layout = "diff1_inline" } }`.
  3. Set Neogit's `diff_viewer = "diffview"`, then remove codediff if it works.

## Other plugins (from the README only)

| Plugin | Inline | File list / next file | Commit vs its parent | Commit info |
|---|---|---|---|---|
| [review.nvim](https://github.com/georgeguimaraes/review.nvim) | yes (built on codediff, `t` switches) | yes. `<Tab>`/`<S-Tab>` jump to the next or previous unreviewed file, `]f`/`[f` | yes: `:Review commits SHA` | not mentioned |
| [unified.nvim](https://github.com/axkirillov/unified.nvim) | yes, in the buffer itself | file tree (`j`/`k`, `l` to open), no next/previous file keys | no. Compares the buffer with a base commit (`:Unified HEAD~1`) | not mentioned |
| [deltaview.nvim](https://github.com/kokusenz/deltaview.nvim) | yes | picker or quickfix (`:DeltaMenu`, `]q`/`[q`) | no. Compares the current file with a ref | not mentioned |

None of these READMEs says it shows the commit message, author or date next to the file list.

## Sources

- https://github.com/dlyongemallo/diffview.nvim
- https://github.com/esmuellert/codediff.nvim
- https://github.com/CoreyKaylor/diffbandit.nvim
- https://github.com/georgeguimaraes/review.nvim
- https://github.com/axkirillov/unified.nvim
- https://github.com/kokusenz/deltaview.nvim
- Installed plugin sources under `~/.local/share/nvim/lazy/` (neogit, diffview.nvim, codediff.nvim)
