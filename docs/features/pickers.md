# Pickers

Fuzzy-find changed files, the history of a file, conflicted revisions and conflict sections. The pickers use [snacks.nvim](https://github.com/folke/snacks.nvim) when it is available, and `vim.ui.select` otherwise.

<video class="demo" src="/demos/pickers.mp4" autoplay loop muted playsinline></video>

## Usage

The pickers are Lua functions. The plugin does not bind them to keys, so map them yourself. A full set of suggested keys is in [Example keymaps](../config/#example-keymaps). For instance:

```lua
local picker = require("jj.picker")

vim.keymap.set("n", "<leader>gj", picker.status, { desc = "JJ picker status" })
vim.keymap.set("n", "<leader>gh", picker.file_history, { desc = "JJ picker file history" })
vim.keymap.set("n", "<leader>gc", picker.conflict, { desc = "JJ picker conflicts" })
vim.keymap.set("n", "<leader>gs", picker.conflict_sections, { desc = "JJ picker conflict sections" })
```

| Function | Lists | Source |
| --- | --- | --- |
| `picker.status()` | Files changed in the working copy | `jj diff --summary` |
| `picker.file_history()` | Revisions that touched the file of the current buffer (without `@`) | `jj log` on the file |
| `picker.conflict()` | Conflicted revisions | `jj log -r 'conflicts()'` |
| `picker.conflict_sections()` | Each conflict section of the conflicted files in `@` | Conflict markers in the files |

Each picker shows a notification and does nothing when its list is empty.

### Status

Pick a changed file and press `<CR>` to open it. The preview shows the `jj diff` of the highlighted file. Press `<C-d>` to open the file and its diff with `:Jdiff` (see [Diff](./diff)).

### File history

Each entry shows the change ID, author, date and description, with a `--stat` and diff preview. Press `<CR>` to run `jj edit <rev> --ignore-immutable` on the selected revision. Changed buffers are reloaded.

### Conflicts

Pick a conflicted revision and press `<CR>` to resolve it. This follows your [resolve strategies](./conflicts#resolve-strategies): with several strategies you choose one, with one it is used directly, with none the default resolution runs. Press `<C-e>` to `jj edit` the revision instead.

### Conflict sections

Each entry is a `path:line` pointing at the opening conflict marker of a section, so you can jump to a conflict and resolve it in Neovim. The items are plain files with a position, so the usual snacks keys apply, with a preview on the marker.

Bind them to keys: see [Example keymaps](../config/#example-keymaps).

## Keymaps

Keys inside the snacks pickers. Snacks default keys still work.

| Picker | Key | Action |
| --- | --- | --- |
| Status | `<CR>` | Open the file |
| Status | `<C-d>` | Open the file and run `:Jdiff` |
| File history | `<CR>` | Edit the revision (`jj edit --ignore-immutable`) |
| Conflicts | `<CR>` | Resolve the revision |
| Conflicts | `<C-e>` | Edit the revision (`jj edit --ignore-immutable`) |
| Conflict sections | `<CR>` | Jump to the conflict in the current window |
| Conflict sections | `<C-s>`, `<C-v>`, `<C-t>` | Jump in a split, a vertical split, a new tab |

## Fallback: vim.ui.select

Without snacks.nvim, the same lists open through `vim.ui.select` automatically, so any UI that overrides it (dressing.nvim, telescope-ui-select, mini.pick...) works. There is no preview and no extra keys:

| Picker | Selecting an entry |
| --- | --- |
| Status | Opens the file |
| File history | Edits the revision (`jj edit --ignore-immutable`) |
| Conflicts | Resolves the revision |
| Conflict sections | Opens the file at the conflict marker |

## Configuration

```lua
require("jj").setup({
  picker = {
    -- Options passed to snacks.picker, for example { layout = { preset = "ivy" } }.
    -- true uses the snacks defaults, false forces the vim.ui.select fallback.
    snacks = {},
  },
})
```

When snacks.nvim is not installed, the pickers fall back to `vim.ui.select()` on their own. Set `snacks = false` to use the fallback even when snacks.nvim is installed.

Your table is passed to Snacks. The plugin's own source, items and actions always win.

```lua
picker = {
  snacks = {
    layout = { preset = "ivy" },
    win = { input = { keys = { ["<C-d>"] = false } } },
  },
}
```

## Related

- [Conflicts](./conflicts)
- [Diff](./diff)
