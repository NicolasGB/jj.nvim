# Squash

Squash moves the changes of one or more revisions into another revision. In the log buffer it is a small mode: pick the revision to squash, move the cursor to the destination, and confirm. Under the hood it runs [`jj squash`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-squash).

<video class="demo" src="/demos/squash.mp4" autoplay loop muted playsinline></video>

## Usage

1. Open the log with `:J log` and put the cursor on the revision you want to squash.
2. Press `s` to enter squash mode. The revision is highlighted as selected.
3. Move the cursor to the destination revision. It is highlighted as the target, and the highlight follows the cursor.
4. Press `<CR>` to squash the selected revision into the target, or `<Esc>` / `<C-c>` to cancel.

The plugin runs `jj squash -f <selected> -t <target> -u`. The `-u` flag keeps the description of the destination, so the message of the squashed revision is dropped. When the command succeeds, the log is refreshed.

Press `<S-CR>` instead of `<CR>` to squash into an immutable destination. This adds `--ignore-immutable`. See [Concepts](../guide/concepts#the-shift-convention) if your terminal does not send `<S-CR>`.

### Select several revisions

Select a range of revisions in visual mode (`V`), then press `s`. All the selected revisions are squashed into the target in one command. The selection is highlighted until you confirm or exit the mode.

### Choose what to squash

Press `is` instead of `s` to start an interactive squash. Move to the destination and press `<CR>` (or `<S-CR>`) as usual. The plugin then runs `jj squash --interactive` in a floating terminal, where you pick the files or hunks to move with jj's diff editor. When you confirm, the log is refreshed. If you quit the editor, nothing changes and the squash mode ends.

### Quick squash

When the destination is simply the parent, skip the mode:

- `<S-s>` squashes the revision under the cursor into its parent. It asks for confirmation first, which you can turn off in [Configuration](#configuration).
- `<S-i><S-s>` does the same through `jj squash --interactive` in a floating terminal, with no extra confirmation.

Both run `jj squash -r <rev> -u --ignore-immutable`: the parent's description is kept, and immutability is always ignored, so be careful when the cursor is on a revision that is already pushed.

## Keymaps

In the log buffer:

| Key | Action |
| --- | --- |
| `s` | Start squash mode (normal and visual) |
| `is` | Start interactive squash mode (normal and visual) |
| `<S-s>` | Quick squash into the parent |
| `<S-i><S-s>` | Quick interactive squash into the parent |

Inside squash mode (also used by interactive squash):

| Key | Action |
| --- | --- |
| `<CR>` | Squash into the revision under the cursor |
| `<S-CR>` | Same, ignoring immutability |
| `<Esc>`, `<C-c>` | Leave squash mode |

To remap these keys, see [Keymaps](../config/keymaps#squash-mode).

## Command

```vim
:J squash
```

`:J squash` runs a plain `jj squash`: it squashes the working copy into its parent and refreshes the log if it is open. It does not take arguments, use the log buffer for anything else.

## Lua API

```lua
-- Same as :J squash
require("jj.cmd").squash()
```

## Configuration

```lua
require("jj").setup({
  cmd = {
    -- Ask before quick squash (and other immediate destructive keymaps).
    confirm_destructive_actions = true,
    keymaps = {
      log = {
        squash = "s",
        squash_interactive = "is",
        quick_squash = "<S-s>",
        quick_interactive_squash = "<S-i><S-s>",
        squash_mode = {
          into = "<CR>",
          into_immutable = "<S-CR>",
          exit_mode = { "<Esc>", "<C-c>" },
        },
      },
    },
  },
  highlights = {
    log = {
      -- Colors of the selected revisions and of the target while the mode is active.
      selected = { bg = "#3d2c52", ctermbg = "DarkMagenta" },
      targeted = { fg = "#5a9e6f", ctermfg = "Green" },
    },
  },
})
```

The `highlights.log` colors are shared by the squash, [rebase and duplicate](./rebase) modes. `selected` colors the revisions you picked and `targeted` the revision under the cursor.

## Related

- [Log buffer](./log)
- [Rebase and duplicate](./rebase)
- [Split](./split)
