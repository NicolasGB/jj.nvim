# Rebase and duplicate

Rebase moves revisions to a new place in the graph, and duplicate creates copies of them there. Both work the same way in the log buffer: select the revisions, move the cursor to the destination, then pick where the revisions go relative to it. See the jj docs for [`jj rebase`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-rebase) and [`jj duplicate`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-duplicate).

<video class="demo" src="/demos/rebase.mp4" autoplay loop muted playsinline></video>

## Rebase

1. In the log buffer, put the cursor on the revision to move and press `r`. It is highlighted as selected.
2. Move the cursor to the destination. The revision under the cursor is highlighted as the target.
3. Press a key to choose where the revision goes:
   - `<CR>` or `o`: **onto** the destination (`-o`). It becomes a child of the destination.
   - `a`: **after** the destination (`-A`). It is inserted between the destination and its children.
   - `b`: **before** the destination (`-B`). It is inserted between the destination and its parents.
4. Press `<Esc>` or `<C-c>` to cancel.

The plugin runs `jj rebase -r <selected> <flag> <destination>`, so only the selected revisions move: their descendants stay where they were, and jj rebases them onto the former parents. Afterwards the log is refreshed.

### Immutable destinations

Each target key has an immutable variant that adds `--ignore-immutable`, for when jj refuses to touch immutable revisions (see [Concepts](../guide/concepts#the-shift-convention)):

| Normal | Immutable |
| --- | --- |
| `<CR>` or `o` (onto) | `<S-CR>` or `<S-o>` |
| `a` (after) | `<S-a>` |
| `b` (before) | `<S-b>` |

### Select several revisions

Select a range in visual mode (`V`) and press `r`. The whole selection is highlighted and moved in one command.

## Duplicate

Duplicate works like rebase, but the original revisions stay where they are and copies are created at the destination.

1. Put the cursor on a revision (or select a range in visual mode) and press `<C-y>`.
2. Move the cursor to the destination.
3. Choose the position with the same keys as rebase: `<CR>` or `o` for onto, `a` for after, `b` for before, and the `<S-...>` variants to ignore immutability.
4. Press `<Esc>` or `<C-c>` to cancel.

The plugin runs `jj duplicate <selected> <flag> <destination>`.

<video class="demo" src="/demos/duplicate.mp4" autoplay loop muted playsinline></video>

## Keymaps

In the log buffer:

| Key | Action |
| --- | --- |
| `r` | Start rebase mode (normal and visual) |
| `<C-y>` | Start duplicate mode (normal and visual) |

Inside rebase and duplicate modes, which share the same defaults:

| Key | Action |
| --- | --- |
| `<CR>`, `o` | Onto the revision under the cursor |
| `a` | After the revision under the cursor |
| `b` | Before the revision under the cursor |
| `<S-CR>`, `<S-o>` | Onto, ignoring immutability |
| `<S-a>` | After, ignoring immutability |
| `<S-b>` | Before, ignoring immutability |
| `<Esc>`, `<C-c>` | Leave the mode |

To remap these keys, see [Keymaps](../config/keymaps#log-modes).

## Command

```vim
:J rebase
```

`:J rebase` is the prompt-based variant. It shows the log, asks for a destination revset (default `trunk()`) and runs `jj rebase -d <revset>`, which rebases the current branch. There is no `:J` command for duplicate.

## Lua API

```lua
-- Same as :J rebase
require("jj.cmd").rebase()
```

The log-buffer modes are keymap driven and have no public Lua entry point.

## Configuration

```lua
require("jj").setup({
  cmd = {
    keymaps = {
      log = {
        rebase = "r",
        rebase_mode = {
          onto = { "<CR>", "o" },
          after = "a",
          before = "b",
          onto_immutable = { "<S-CR>", "<S-o>" },
          after_immutable = "<S-a>",
          before_immutable = "<S-b>",
          exit_mode = { "<Esc>", "<C-c>" },
        },
        duplicate = "<C-y>",
        duplicate_mode = {
          onto = { "<CR>", "o" },
          after = "a",
          before = "b",
          onto_immutable = { "<S-CR>", "<S-o>" },
          after_immutable = "<S-a>",
          before_immutable = "<S-b>",
          exit_mode = { "<Esc>", "<C-c>" },
        },
      },
    },
  },
  highlights = {
    log = {
      -- Colors of the selected revisions and of the target, shared with squash.
      selected = { bg = "#3d2c52", ctermbg = "DarkMagenta" },
      targeted = { fg = "#5a9e6f", ctermfg = "Green" },
    },
  },
})
```

The `highlights.log` colors apply to the selected revisions and to the target in both modes, and are shared with [squash](./squash).

## Related

- [Log buffer](./log)
- [Squash](./squash)
