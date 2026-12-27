# Log buffer

The log buffer is the heart of jj.nvim. It shows `jj log` in a Neovim buffer and turns every line into something you can act on: describe a revision, create a change, rebase, squash, push, and more, all with a single key on the revision under the cursor.

<video class="demo" src="/demos/log.mp4" autoplay loop muted playsinline></video>

## Usage

Open the log with:

```vim
:J log
```

Running `:J` with no argument runs your jj `ui.default-command` (jj's own default is `log`), so it opens the log too.

The cursor starts on the working copy (`@`). Every action works on the **revision under the cursor**. The cursor can be anywhere on a revision's lines.

Most actions refresh the log when they finish and put the cursor back where it was. Close the buffer with `q` or `<Esc>`.

### Move between revisions

`gj` and `gk` jump to the next and previous revision, skipping description lines and graph connectors. They also work in visual mode, which is how you select several revisions for [rebase](./rebase), [squash](./squash), `new` or `abandon`.

### Peek at a revision

`<S-k>` opens a floating **summary tooltip** next to the cursor with the commit ID, change ID, author, committer, the full description and the list of files changed (`jj diff --summary`).

1. Press `<S-k>` once: the tooltip appears and the focus stays in the log.
2. Press `<S-k>` again: the focus moves into the tooltip, so you can put the cursor on a file and use the tooltip keymaps below.
3. Press `q` or `<Esc>` to close it.

| Key | Action |
| --- | --- |
| `<S-d>` | Diff the file under the cursor in this revision |
| `<CR>` | Close the log, `jj edit` the revision and open the file |
| `<S-CR>` | Same, but with `--ignore-immutable` |
| `o` | Open the file as it was in this revision, in a new tab, without editing the revision (like `:Jedit`, see [Files](./files)) |

::: tip
`<CR>` in the tooltip refuses to edit an immutable revision and tells you to use `<S-CR>` instead.
:::

### Change the revset

Press `<C-r>` and type a [revset](https://jj-vcs.github.io/jj/latest/revsets/) at the prompt, for example `main::@` to see only the changes between `main` and the working copy. The log reopens with `--revisions <your revset>`. An empty answer does nothing.

::: info
The new revset only lasts until the next time you open the log from scratch (`:J log`). Actions that refresh the log, such as `n` or `d`, go back to the default revset.
:::

### Open the log of another repository

From a file of another repository, `:J log` opens the log of that repository. To open a repository without opening one of its files first, such as a vendored dependency, or a dotfiles or notes repository you want to reach from anywhere with a keymap, run `:J` with `-R` and a directory first:

```vim
:J -R ~/notes log
:J -R ../vendor/lib status
```

The directory can be absolute or relative to the current directory, and any directory inside the repository works, not only its root. The whole command runs in that repository, the interactive log and status included. `-R` must come first: in `:J log -R x` the flag is passed to jj unchanged. See [Commands](../reference/commands#j-in-another-repository).

A path that does not exist, is not a directory or is not inside a jj repository shows an error and leaves an open log as it is. From Lua, see [Lua API](#lua-api).

### The log keeps its repository

Once the log is open, everything started from it runs in the repository it was opened in: actions, prompts, the describe editor, diffs, files opened from it, `jj://` revision buffers and refreshes. This holds even after Neovim's directory changes (`:cd`, `:lcd`, `autochdir`, project plugins). A refresh keeps both the revset and the repository.

A new `:J log` opens the repository of the buffer you type it from: the one of the file, or the one a jj.nvim buffer (log, status, a `jj://` file) was opened in. See [Which repository a command runs in](../reference/commands#which-repository-a-command-runs-in).

### Close the log after editing

By default the log stays open after you edit a change with `<CR>`. You can make it close instead, which is handy when you use the log as a launcher to jump to a change and keep coding. See [Configuration](#configuration).

## Keymaps

These are the defaults. To remap or disable a key, see [Keymaps](../config/keymaps). The "Modes" column says where the key works: `n` normal, `v` visual.

| Key | Modes | Action | Details |
| --- | --- | --- | --- |
| `gj` | n, v | Move to the next revision | [Move](#move-between-revisions) |
| `gk` | n, v | Move to the previous revision | [Move](#move-between-revisions) |
| `<S-k>` | n | Show the summary tooltip (press again to enter it) | [Peek](#peek-at-a-revision) |
| `<C-r>` | n, v | Change the revset | [Revset](#change-the-revset) |
| `<CR>` | n | Edit the revision (`jj edit`) | [Changes](./changes#edit-a-change) |
| `<S-CR>` | n | Edit an immutable revision | [Changes](./changes#edit-a-change) |
| `d` | n | Describe the revision | [Describe](./describe) |
| `n` | n, v | New change branching off the revision | [Changes](./changes#create-a-new-change) |
| `<C-n>` | n, v | New change after the revision | [Changes](./changes#create-a-new-change) |
| `<S-n>` | n, v | New change after an immutable revision | [Changes](./changes#create-a-new-change) |
| `a` | n, v | Abandon the revision(s) | [Changes](./changes#abandon-changes) |
| `<S-u>` | n | Undo the last operation | [Changes](./changes#undo-and-redo) |
| `<S-r>` | n | Redo the last undone operation | [Changes](./changes#undo-and-redo) |
| `<S-d>` | n, v | Diff the revision (or a range in visual mode) | [Diff](./diff) |
| `<S-h>` | v | Diff the history between the selected revisions | [Diff](./diff) |
| `r` | n, v | Enter rebase mode | [Rebase](./rebase) |
| `<C-y>` | n, v | Enter duplicate mode | [Rebase](./rebase) |
| `s` | n, v | Enter squash mode | [Squash](./squash) |
| `is` | n, v | Enter interactive squash mode | [Squash](./squash) |
| `<S-s>` | n | Squash the revision into its parent, keeping the parent's message | [Squash](./squash) |
| `<S-i><S-s>` | n | Same, but interactively | [Squash](./squash) |
| `<C-s>` | n | Split the revision | [Split](./split) |
| `gr` | n | Resolve the conflicts of the revision | [Conflicts](./conflicts) |
| `b` | n | Create or move a bookmark on the revision | [Bookmarks](./bookmarks) |
| `B` | n | Delete a bookmark of the revision | [Bookmarks](./bookmarks) |
| `<S-t>` | n | Set a tag on the revision | [Bookmarks](./bookmarks) |
| `f` | n | Fetch from the remote | [Remotes](./remotes) |
| `p` | n | Push the bookmark of the revision | [Remotes](./remotes) |
| `<S-p>` | n | Push one of the local bookmarks (you choose which) | [Remotes](./remotes) |
| `o` | n | Open the PR/MR of the revision | [Remotes](./remotes) |
| `<S-o>` | n | Open a PR/MR chosen from all bookmarks | [Remotes](./remotes) |
| `q`, `<Esc>` | n | Close the log buffer | |

The rebase, squash and duplicate keys switch the buffer into a temporary mode with its own keymaps. They are described on their own pages.

## Command

`:J log` accepts any flag of `jj log`. When you pass flags, they replace the defaults entirely (`--no-pager` is always set by jj.nvim):

```vim
:J log
:J log -r main::@
:J log --limit 5
:J log -r "bookmarks()" --summary
```

::: warning
The buffer parses the output to find revision lines, so keep the default graph template. Custom templates (`-T`) can break navigation and the actions.
:::

## Lua API

`require("jj.cmd").log(opts)` takes a table:

| Option | Type | Description |
| --- | --- | --- |
| `revisions` | `string` | Revset to show (`--revisions`) |
| `limit` | `integer` | Maximum number of revisions (`--limit`) |
| `summary` | `boolean` | Show the changed files of each revision (`--summary`) |
| `reversed` | `boolean` | Oldest revision first (`--reversed`) |
| `no_graph` | `boolean` | Hide the graph (`--no-graph`) |
| `cwd` | `string` | Directory inside the repository to open the log of. Absolute or relative to the current directory |
| `raw_flags` | `string[]` | Exact flags passed to `jj log`. When set, every other option is ignored |

```lua
local cmd = require("jj.cmd")

cmd.log()
cmd.log({ revisions = "main::@", limit = 20 })
cmd.log({ raw_flags = { "-r", "bookmarks()", "--summary" } })
cmd.log({ cwd = "~/notes" })

vim.keymap.set("n", "<leader>jl", cmd.log, { desc = "JJ log" })
```

## Configuration

```lua
require("jj").setup({
  cmd = {
    log = {
      close_on_edit = false, -- close the log after editing a change with <CR>
    },
    keymaps = {
      log = {
        select_next_revision = "gj",
        select_prev_revision = "gk",
        summary = "<S-k>",
        summary_tooltip = {
          diff = "<S-d>",
          edit = "<CR>",
          edit_immutable = "<S-CR>",
          edit_file = "o",
        },
        change_revset = "<C-r>",
      },
      close = { "q", "<Esc>" },
    },
  },
})
```

See [Configuration](../config/) for every option and [Keymaps](../config/keymaps) for the full list of keys.

## Related

- [Describe](./describe), [Changes](./changes), [Rebase](./rebase), [Squash](./squash)
- [Status](./status)
