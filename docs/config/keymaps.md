# Keymaps

Every buffer that `jj.nvim` opens has its own buffer-local keymaps. This page lists all of them with their default keys
and the config path that changes them. Press `g?` in the log or status buffer to see the keymaps that are active there.

Everything on this page lives under `cmd.keymaps`, except the describe editor, which is under
`cmd.describe.editor.keymaps`. The full default table is in [Configuration](./index#default-configuration).

## Remap and disable keymaps

Each keymap is a key, or a list of keys that all run the same action:

```lua
require("jj").setup({
  cmd = {
    keymaps = {
      log = {
        edit = "e",                       -- one key
        describe = { "d", "<leader>d" },  -- several keys
        abandon = false,                  -- disabled
      },
      status = {
        restore_file = false,
      },
      close = { "q" },                    -- replaces { "q", "<Esc>" }
    },
  },
})
```

- **Remap** by giving the new key, or a list of keys. A list replaces the default list, it is not merged with it.
- **Disable** by setting the key to `false`.
- Leave a key out to keep its default.
- Keys use Neovim's notation: `<CR>`, `<S-d>`, `<C-n>`, `<Esc>`, multi-key sequences such as `is` or `<S-i><S-s>`.
- Keymaps are buffer-local and are read each time a buffer opens. Configure them in `setup()`.

::: warning Do not disable every way out of a mode
While rebase, squash or duplicate mode is active, only that mode's keymaps are bound (see [Log modes](#log-modes)).
If you disable `exit_mode` and the destination keys, you can leave only by closing the buffer with `:bdelete`.
:::

## Log buffer

Open it with `:J log`. These keymaps belong to `cmd.keymaps.log`. Most act on the revision under the cursor, and the
cursor can be anywhere on the revision's lines: its description lines count. "Also in visual mode" means that you can
select several revisions with `V` first and the action applies to all of them.

| Key | Action | Config path |
| --- | --- | --- |
| `<CR>` | Edit the revision under the cursor (`jj edit`). The log refreshes, or closes if `cmd.log.close_on_edit` is `true`. | `cmd.keymaps.log.edit` |
| `<S-CR>` | Same, with `--ignore-immutable`. | `cmd.keymaps.log.edit_immutable` |
| `d` | Describe the revision in the [describe editor](#describe-editor). The log reopens when you close it. | `cmd.keymaps.log.describe` |
| `<S-d>` | Diff the revision with the configured [diff backend](./index#diff). Also in visual mode: with several revisions selected, diffs the oldest against the newest. | `cmd.keymaps.log.diff` |
| `n` | Create a new change on top of the revision (`jj new <rev>`). Also in visual mode: with several revisions, creates a merge. | `cmd.keymaps.log.new` |
| `<C-n>` | Create a new change after the revision (`jj new -A <rev>`). Also in visual mode. | `cmd.keymaps.log.new_after` |
| `<S-n>` | Same as `<C-n>`, with `--ignore-immutable`. Also in visual mode. | `cmd.keymaps.log.new_after_immutable` |
| `<S-u>` | Undo the last operation (`jj undo`). | `cmd.keymaps.log.undo` |
| `<S-r>` | Redo the last undone operation (`jj redo`). | `cmd.keymaps.log.redo` |
| `a` | Abandon the revision. Also in visual mode. Asks for confirmation when `cmd.confirm_destructive_actions` is `true`. | `cmd.keymaps.log.abandon` |
| `f` | Fetch (`jj git fetch`). With several remotes, asks which one, or all of them. | `cmd.keymaps.log.fetch` |
| `<S-P>` | Pick one of the bookmarks of the repository and push it (`jj git push -b <name>`). | `cmd.keymaps.log.push_all` |
| `p` | Push the bookmark of the revision. When it has several, asks which one, or all of them. | `cmd.keymaps.log.push` |
| `o` | Open the pull or merge request page of the bookmark of the revision in your browser. | `cmd.keymaps.log.open_pr` |
| `<S-o>` | Open the pull or merge request page of a bookmark picked from all bookmarks. | `cmd.keymaps.log.open_pr_list` |
| `b` | Move an existing bookmark to the revision, or create one there (pick `[Create new]`). | `cmd.keymaps.log.bookmark` |
| `B` | Delete a bookmark of the revision (or all of them). | `cmd.keymaps.log.bookmark_del` |
| `r` | Enter [rebase mode](#log-modes). Also in visual mode. | `cmd.keymaps.log.rebase` |
| `s` | Enter [squash mode](#log-modes). Also in visual mode. | `cmd.keymaps.log.squash` |
| `is` | Enter interactive squash mode. Also in visual mode. | `cmd.keymaps.log.squash_interactive` |
| `<S-s>` | Squash the revision into its parent (`jj squash -r <rev> --ignore-immutable`, plus `-u` when keeping the destination description). Asks for confirmation when `cmd.confirm_destructive_actions` is `true`. | `cmd.keymaps.log.quick_squash` |
| `gs` | Same as `<S-s>`, with the opposite description behaviour of `cmd.squash.description_mode`. Asks for confirmation when `cmd.confirm_destructive_actions` is `true`. | `cmd.keymaps.log.quick_squash_alt` |
| `<S-i><S-s>` | Same as `<S-s>`, but with `--interactive` in a floating terminal. | `cmd.keymaps.log.quick_interactive_squash` |
| none | Same as `<S-i><S-s>`, with the opposite description behaviour. Unbound by default. | `cmd.keymaps.log.quick_interactive_squash_alt` |
| `<C-y>` | Enter [duplicate mode](#log-modes). Also in visual mode. | `cmd.keymaps.log.duplicate` |
| `<S-k>` | Show the [summary tooltip](#summary-tooltip) of the revision. Press it again to enter the tooltip. | `cmd.keymaps.log.summary` |
| `<C-s>` | Split the revision in a floating terminal (`jj split`). | `cmd.keymaps.log.split` |
| `gr` | Resolve the conflicts of the revision, using `cmd.resolve_strategies`. | `cmd.keymaps.log.resolve` |
| `<S-t>` | Ask for a tag name and set it on the revision (`jj tag set`). | `cmd.keymaps.log.tag_set` |
| `<S-h>` | Visual mode only. Open a history diff of the selected range, from its oldest to its newest revision. | `cmd.keymaps.log.history` |
| `<C-r>` | Ask for a revset and reload the log with it. Also in visual mode. | `cmd.keymaps.log.change_revset` |
| `gj` | Move the cursor to the next revision. Also in visual mode. | `cmd.keymaps.log.select_next_revision` |
| `gk` | Move the cursor to the previous revision. Also in visual mode. | `cmd.keymaps.log.select_prev_revision` |
| `q`, `<Esc>` | Close the buffer. | `cmd.keymaps.close` |
| `g?` | Show the keymap help. Fixed, see [Fixed keymaps](#fixed-keymaps). | none |

## Log modes

`rebase`, `squash`, `squash_interactive` (the `is` key) and `duplicate` start a mode. The selected revisions (the one
under the cursor, or your visual selection) are highlighted, and the revision under the cursor
is highlighted as the destination. The colors are set in [`highlights`](./index#highlights). Move the cursor to choose the destination, then press one
of the keys below.

While a mode is active, the log keymaps are **replaced** by the mode's keymaps, except `gj` and `gk`, which still move the cursor: keys such as `d`, `n` or `q` do nothing
until you leave the mode, by choosing a destination or with `exit_mode`.

### Rebase mode

Config table: `cmd.keymaps.log.rebase_mode`. Runs `jj rebase -r <selected> <flag> <destination>`.

| Key | Action | Config path |
| --- | --- | --- |
| `<CR>`, `o` | Rebase onto the destination (`-o`). | `cmd.keymaps.log.rebase_mode.onto` |
| `a` | Rebase after the destination (`-A`). | `cmd.keymaps.log.rebase_mode.after` |
| `b` | Rebase before the destination (`-B`). | `cmd.keymaps.log.rebase_mode.before` |
| `<S-CR>`, `<S-o>` | Rebase onto the destination, with `--ignore-immutable`. | `cmd.keymaps.log.rebase_mode.onto_immutable` |
| `<S-a>` | Rebase after the destination, with `--ignore-immutable`. | `cmd.keymaps.log.rebase_mode.after_immutable` |
| `<S-b>` | Rebase before the destination, with `--ignore-immutable`. | `cmd.keymaps.log.rebase_mode.before_immutable` |
| `<Esc>`, `<C-c>` | Leave rebase mode without changing anything. | `cmd.keymaps.log.rebase_mode.exit_mode` |

### Duplicate mode

Config table: `cmd.keymaps.log.duplicate_mode`. Runs `jj duplicate <selected> <flag> <destination>`.

| Key | Action | Config path |
| --- | --- | --- |
| `<CR>`, `o` | Duplicate onto the destination (`-o`). | `cmd.keymaps.log.duplicate_mode.onto` |
| `a` | Duplicate after the destination (`-A`). | `cmd.keymaps.log.duplicate_mode.after` |
| `b` | Duplicate before the destination (`-B`). | `cmd.keymaps.log.duplicate_mode.before` |
| `<S-CR>`, `<S-o>` | Duplicate onto the destination, with `--ignore-immutable`. | `cmd.keymaps.log.duplicate_mode.onto_immutable` |
| `<S-a>` | Duplicate after the destination, with `--ignore-immutable`. | `cmd.keymaps.log.duplicate_mode.after_immutable` |
| `<S-b>` | Duplicate before the destination, with `--ignore-immutable`. | `cmd.keymaps.log.duplicate_mode.before_immutable` |
| `<Esc>`, `<C-c>` | Leave duplicate mode without changing anything. | `cmd.keymaps.log.duplicate_mode.exit_mode` |

### Squash mode

Config table: `cmd.keymaps.log.squash_mode`. Runs `jj squash -f <selected> -t <destination>`. With `cmd.squash.description_mode = "destination"` (the default) it also passes `-u`, which keeps the destination's description. With `"combine"` the plugin combines the descriptions, opening its description editor when several revisions have one. The `_alt` keys do the opposite of the configured behaviour for one squash. Squash mode and interactive squash mode share these keys. In interactive squash mode the command
also gets `--interactive` and runs in a floating terminal.

| Key | Action | Config path |
| --- | --- | --- |
| `<CR>` | Squash into the destination. | `cmd.keymaps.log.squash_mode.into` |
| `<S-CR>` | Squash into the destination, with `--ignore-immutable`. | `cmd.keymaps.log.squash_mode.into_immutable` |
| `m` | Same as `<CR>`, with the opposite description behaviour. | `cmd.keymaps.log.squash_mode.into_alt` |
| `<S-m>` | Same as `<S-CR>`, with the opposite description behaviour. | `cmd.keymaps.log.squash_mode.into_immutable_alt` |
| `<Esc>`, `<C-c>` | Leave squash mode without changing anything. | `cmd.keymaps.log.squash_mode.exit_mode` |

## Summary tooltip

Press `<S-k>` on a revision to show a floating tooltip with its description and changed files. The tooltip closes when you
move the cursor in the log. Press `<S-k>` a second time to enter it, and use the keys below on a file line. Config table:
`cmd.keymaps.log.summary_tooltip`.

| Key | Action | Config path |
| --- | --- | --- |
| `<S-d>` | Diff the file under the cursor in that revision. | `cmd.keymaps.log.summary_tooltip.diff` |
| `<CR>` | Close the log, edit the revision and open the file. Refuses immutable revisions: use `<S-CR>`. | `cmd.keymaps.log.summary_tooltip.edit` |
| `<S-CR>` | Same, with `--ignore-immutable`. | `cmd.keymaps.log.summary_tooltip.edit_immutable` |
| `o` | Open the file as it was in that revision in a new tab, like [`:Jtabedit`](../reference/commands#file-commands). The working copy does not change. | `cmd.keymaps.log.summary_tooltip.edit_file` |
| `q`, `<Esc>` | Close the tooltip and return to the log. Fixed. | none |

## Status buffer

Open it with `:J status`. These keymaps belong to `cmd.keymaps.status`. The file under the cursor is read from the
`jj status` line, renames included.

| Key | Action | Config path |
| --- | --- | --- |
| `<CR>` | Open the file in an editor window. | `cmd.keymaps.status.open_file` |
| `<S-x>` | Restore the file (`jj restore`). Also in visual mode: restores every selected file in one command. Asks for confirmation when `cmd.confirm_destructive_actions` is `true`. | `cmd.keymaps.status.restore_file` |
| `<S-u>` | Undo the last operation and refresh the status. | `cmd.keymaps.status.undo` |
| `<S-r>` | Redo the last undone operation and refresh the status. | `cmd.keymaps.status.redo` |
| `<S-d>` | Diff the file against its parent with the configured diff backend. | `cmd.keymaps.status.diff_file` |
| `q`, `<Esc>` | Close the buffer. | `cmd.keymaps.close` |
| `g?` | Show the keymap help. Fixed. | none |

## Describe editor

The describe editor (and the `:J commit` editor) is a normal buffer: save it with `:w` (`:w!` ignores immutability for
`describe`), close it with `:q`. It has one configurable keymap, only used when `cmd.describe.editor.type` is `"buffer"`.

| Key | Action | Config path |
| --- | --- | --- |
| `<C-c>`, `q` | In normal mode, close the editor without saving (`:close!`). | `cmd.describe.editor.keymaps.close` |

## Floating windows

These keymaps apply to every floating jj window: the native diffs, the interactive terminals of split, resolve and interactive
squash, and the log and status buffers when `terminal.window.type` is `"floating"`. They work in normal and visual modes. When
the log is floating, these keys take priority over `cmd.keymaps.close`.

| Key | Action | Config path |
| --- | --- | --- |
| `q` | Close the floating window. | `cmd.keymaps.floating.close` |
| `<Esc>` | Hide the floating window (`:hide`). | `cmd.keymaps.floating.hide` |

## Close

`cmd.keymaps.close` closes the buffers that `jj.nvim` opens in a split or a tab: the log, the status and the output of any
`:J` command. It defaults to `{ "q", "<Esc>" }` and works in normal mode.

| Key | Action | Config path |
| --- | --- | --- |
| `q`, `<Esc>` | Close the buffer. | `cmd.keymaps.close` |

## Fixed keymaps

These keymaps cannot be changed from `setup()`.

| Where | Key | Action |
| --- | --- | --- |
| Log, status and output buffers | `g?` | Show a floating list of the active keymaps with their descriptions. Close it with `q` or `<Esc>`. |
| Log, status and output buffers | `i`, `c`, `a`, `A`, `I`, `u` | Disabled (`<Nop>`) because the buffer is read-only terminal output. Keymaps of the buffer that use these keys, such as `a` for `abandon`, take precedence. `u` is not undo: use `<S-u>`. |
| Summary tooltip | `q`, `<Esc>` | Close the tooltip. |
| Annotate buffer (`:J annotate`) | `<CR>` | Open a tab with the diff of the change on the current line. Normal and visual modes. |
| Snacks status picker | `<C-d>` | Open the file and run `:Jdiff`. Insert and normal modes. |
| Snacks conflict picker | `<C-e>` | `jj edit --ignore-immutable` on the selected revision. Insert and normal modes. |
| Snacks conflict sections picker | `<CR>`, `<C-s>`, `<C-v>`, `<C-t>` | Snacks' defaults: open in the current window, a split, a vertical split, a new tab. |
