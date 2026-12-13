# Status buffer

`:J status` shows `jj status` in a buffer you can act on: open a changed file, diff it or restore it without leaving Neovim.

<video class="demo" src="/demos/status.mp4" autoplay loop muted playsinline></video>

## Usage

1. Run `:J status` (or `:J st`). The status opens in a split by default, see [Configuration](../config/#terminal).
2. Put the cursor on a file line such as `M src/weather/cli.py`.
3. Press `<CR>` to open the file, `<S-d>` to diff it or `<S-x>` to restore it.
4. Press `q` or `<Esc>` to close the buffer.

### Open a file

`<CR>` opens the file in the window you came from. If the file does not exist, for example a deleted file, you get a `File not found` error. For a renamed file, jj.nvim opens the new path.

### Restore files

`<S-x>` runs `jj restore` on the file under the cursor, which puts the file back to its content in the parent revision. Before it runs, jj.nvim asks for a confirmation such as `Do you really want to restore changes to `src/weather/cli.py`?`. The status buffer is reloaded afterwards.

- **Visual mode**: select several file lines with `V`, then press `<S-x>` to restore them all with one command. The prompt then reads `restore changes to 3 files`.
- **Renamed files**: for a line like `R src/{old.py => new.py}`, both the old and the new path are restored, which undoes the rename.
- **No file selected**: lines that are not file entries are skipped. If none is left you get `No files selected to restore`.

::: warning
Restoring discards the changes of the working copy for these files. You can still bring them back with the undo key (`<S-u>`) in the status buffer, which runs `jj undo`.
:::

The confirmation can be turned off, see [Configuration](#configuration).

## Keymaps

| Key | Action |
| --- | --- |
| `<CR>` | Open the file under the cursor |
| `<S-x>` | Restore the file under the cursor (normal and visual mode) |
| `<S-d>` | [Diff](./diff) the file under the cursor against the parent revision |
| `<S-u>` | Undo the last operation and reload the status |
| `<S-r>` | Redo the last undone operation and reload the status |
| `q`, `<Esc>` | Close the buffer |

To remap these keys, see [Keymaps](../config/keymaps#status-buffer).

## Command

```vim
:J status
:J st
```

## Lua API

```lua
require("jj.cmd").status()                 -- show the status buffer
require("jj.cmd").status({ notify = true }) -- print the status as a notification instead
```

## Configuration

```lua
require("jj").setup({
  cmd = {
    confirm_destructive_actions = true,
    keymaps = {
      status = {
        open_file = "<CR>",
        restore_file = "<S-x>",
        undo = "<S-u>",
        redo = "<S-r>",
        diff_file = "<S-d>",
      },
    },
  },
})
```

Set a key to `false` to disable it. See [Keymaps](../config/keymaps) for details.

## Related

- [Diff](./diff)
- [Log buffer](./log)
