# Diff

jj.nvim shows diffs with one of three backends: a native one that needs no plugin, [diffview.nvim](https://github.com/sindrets/diffview.nvim) and [codediff.nvim](https://github.com/esmuellert/codediff.nvim). You pick a backend once, and every diff action uses it: from the log, the summary, the status buffer, the commands and the Lua API.

## Usage

### From the log buffer

Move to a revision in the [log buffer](./log) and press `<S-d>`. jj.nvim shows what the revision changed against its parent.

To compare two revisions, select them in visual mode (`V`) and press `<S-d>`. The older end of the selection is the base and the newer end is the target.

### From the summary

Press `<S-k>` on a revision to open its summary tooltip, then press `<S-k>` again (the same key twice) to move the cursor into the tooltip. Put the cursor on a file and press `<S-d>` to see the diff of that file in this revision. The tooltip stays open while the diff is shown. The `native` backend ignores the file and shows the whole revision.

### From the status buffer

`<S-d>` on a file line of `:J status` diffs the file against the parent revision, see [Status buffer](./status).

### History diff

Select several revisions in the log with `V` and press `<S-h>`. jj.nvim opens a diff with history between the first and last revision of the selection, which lets you step through each revision of the range. With one revision, `<S-h>` does nothing. The `native` backend only shows a warning.

## Backends

::: code-group

```lua [native]
-- The default, nothing to install.
require("jj").setup({
  diff = { backend = "native" },
})
```

```lua [diffview]
-- Needs sindrets/diffview.nvim in your plugin manager.
require("jj").setup({
  diff = { backend = "diffview" },
})
```

```lua [codediff]
-- Needs esmuellert/codediff.nvim in your plugin manager.
require("jj").setup({
  diff = { backend = "codediff" },
})
```

:::

If the configured backend is not registered, jj.nvim warns and falls back to `native`. If a backend is registered but its plugin is missing, you get a `Module ... not installed` error.

| Backend | Single revision | Two revisions | Current file | History |
| --- | --- | --- | --- | --- |
| `native` | Floating `jj show` | Floating `jj diff` | Vertical or horizontal Neovim diff split | Not supported, shows a warning |
| `diffview` | `:DiffviewOpen` | `:DiffviewOpen` | `:DiffviewOpen <rev> -- <file>` | `:DiffviewFileHistory` |
| `codediff` | `:CodeDiff` | `:CodeDiff` | `:CodeDiff file` | `:CodeDiff history` |

::: warning
The `diffview` and `codediff` backends hand jj's commit IDs to Git commands, so they need a repository that is [colocated](https://jj-vcs.github.io/jj/latest/git-compatibility/#co-located-jujutsugit-repos) with Git.
:::

### Native

<video class="demo" src="/demos/diff-native.mp4" autoplay loop muted playsinline></video>

Revisions open in a floating window that shows the output of `jj show` or `jj diff`. Close it with `q` or hide it with `<Esc>`. To diff the current file, the backend splits the window and puts the revision content on one side and your buffer on the other, using Neovim's diff mode. Closing either side restores your layout and cursor. The revision side is a writable `jj://` buffer, see [Files](./files).

### diffview.nvim

Revisions and ranges open in diffview's own tab, with its file panel and side-by-side views. The history diff opens diffview's file history.

<video class="demo" src="/demos/diff-diffview.mp4" autoplay loop muted playsinline></video>

### codediff.nvim

Revisions and ranges open in codediff's side-by-side view. The history diff opens its history view.

<video class="demo" src="/demos/diff-codediff.mp4" autoplay loop muted playsinline></video>

When the log was opened in another repository (see [Log](./log#open-the-log-of-another-repository)), diffview and codediff open on that repository. codediff needs a version that supports `--repo` for this; nothing changes when the repository is Neovim's own directory.

codediff downloads a native library the first time you use it. See its README if the download is not possible on your machine.

## Keymaps

| Key | Where | Action |
| --- | --- | --- |
| `<S-d>` | log, normal and visual | Diff the revision under the cursor, or the selected range |
| `<S-h>` | log, visual | History diff of the selected range |
| `<S-d>` | summary tooltip | Diff the file at this revision |
| `<S-d>` | status | Diff the file under the cursor |

To remap these keys, see [Keymaps](../config/keymaps).

## Commands

`:J diff` and `:J diff_history` work with revisions. `:Jdiff`, `:Jvdiff` and `:Jhdiff` work with the current file.

```vim
:J diff                       " what @ changed
:J diff main..@               " diff between two revisions
:J diff_history               " asks for a range
:J diff_history main..@       " history diff of a range

:Jdiff                        " current file against @-, vertical split
:Jvdiff                       " same as :Jdiff
:Jhdiff                       " horizontal split
:Jdiff main                   " current file against main
```

- Ranges have the form `<left>..<right>`. `left` is the base and `right` is the target.
- `:Jdiff`, `:Jvdiff` and `:Jhdiff` take an optional revision. The split layout only applies to the `native` backend, the other backends open their own view.

## Lua API

```lua
local diff = require("jj.diff")

-- Current file against a revision (default: "@-").
diff.diff_current({ rev = "@-", path = nil, layout = "vertical" })

-- What a single revision changed.
diff.show_revision({ rev = "xxwrnmtm" })

-- Diff between two revisions, left is the base.
diff.diff_revisions({ left = "main", right = "@" })

-- Diff with history, not supported by the native backend.
diff.diff_history_revisions({ left = "main", right = "@" })
```

| Function | Options |
| --- | --- |
| `diff_current` | `rev`, `path` (default: current buffer), `backend`, `origin_win`, `layout` (`"vertical"` or `"horizontal"`, native only) |
| `show_revision` | `rev`, `path`, `backend`, `display` |
| `diff_revisions` | `left`, `right`, `path`, `backend`, `display` |
| `diff_history_revisions` | `left`, `right`, `path`, `backend`, `display` |

Every function accepts a `backend` to override the configured one for a single call:

```lua
diff.show_revision({ rev = "@", backend = "diffview" })
```

The legacy helpers `open_vdiff` and `open_hdiff`, and how to write your own backend with `register_backend`, are documented in the [Lua API reference](../reference/lua-api#jj-diff).

## Configuration

```lua
require("jj").setup({
  diff = {
    backend = "native", -- "native", "diffview", "codediff" or a registered name
  },
  cmd = {
    keymaps = {
      log = {
        diff = "<S-d>",
        history = "<S-h>",
        summary_tooltip = { diff = "<S-d>" },
      },
      status = { diff_file = "<S-d>" },
    },
  },
})
```

## Related

- [Log buffer](./log)
- [Status buffer](./status)
- [Files](./files)
