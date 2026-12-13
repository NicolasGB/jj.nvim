# Changes

Create, edit, abandon, undo and redo changes without leaving the [log buffer](./log). Every action targets the revision under the cursor and refreshes the log when it is done.

<video class="demo" src="/demos/new-edit.mp4" autoplay loop muted playsinline></video>

## Usage

### Create a new change

| Key | Runs | Use it to |
| --- | --- | --- |
| `n` | `jj new <rev>` | Start a change on top of the revision |
| `<C-n>` | `jj new -A <rev>` | Insert a change after the revision, before its children |
| `<S-n>` | `jj new -A <rev> --ignore-immutable` | Same as `<C-n>`, when the revision is immutable |

All three work in visual mode. Select several revisions and `n` creates a merge change with all of them as parents. With `<C-n>`, each selected revision gets its own `-A`.

The new change becomes the working copy, and the log refreshes.

### Edit a change

| Key | Runs |
| --- | --- |
| `<CR>` | `jj edit <rev>` |
| `<S-CR>` | `jj edit --ignore-immutable <rev>` |

The working copy moves to that revision. Open buffers are reloaded so they show the new file contents. Editing an immutable revision such as `main` fails with jj's error unless you use `<S-CR>`.

The log can close after editing, see [Configuration](#configuration).

### Abandon changes

Press `a` to abandon the revision under the cursor. In visual mode, select several revisions to abandon them all at once.

jj.nvim asks "Do you really want to abandon ...?" first. Answer `Yes` to continue. The prompt can be turned off, see [Configuration](#configuration).

Abandoned changes are not gone for good: [undo](#undo-and-redo) brings them back. The keymap never passes `--ignore-immutable`, so immutable revisions are protected. If you really need to abandon an immutable revision, run `jj abandon --ignore-immutable` yourself.

### Undo and redo

`<S-u>` runs `jj undo` and `<S-r>` runs `jj redo`. Both act on the last **operation**, whatever it was: a new change, a describe, a rebase. See the [operation log](https://jj-vcs.github.io/jj/latest/operation-log/) for the details. There is no confirmation prompt. The log refreshes afterwards.

## Keymaps

| Key | Modes | Action |
| --- | --- | --- |
| `n` | n, v | New change off the revision |
| `<C-n>` | n, v | New change after the revision |
| `<S-n>` | n, v | New change after an immutable revision |
| `<CR>` | n | Edit the revision |
| `<S-CR>` | n | Edit an immutable revision |
| `a` | n, v | Abandon the revision(s) |
| `<S-u>` | n | Undo |
| `<S-r>` | n | Redo |

To remap these keys, see [Keymaps](../config/keymaps#log-buffer). `<S-u>` and `<S-r>` are also bound in the [status buffer](./status).

## Command

| Command | Effect |
| --- | --- |
| `:J new` | `jj new` and open the log |
| `:J new <args>` | `jj new <args>`, e.g. `:J new main`, `:J new -A @- -m "wip"`, then open the log |
| `:J edit` | Open the log and ask for the change to edit |
| `:J edit <rev>` | Runs `jj edit <rev>` |
| `:J abandon` | Open the log and ask for the change to abandon |
| `:J abandon <revs>` | Abandon the given revisions, with the same confirmation as the `a` key |
| `:J undo` | `jj undo` |
| `:J redo` | `jj redo` |
| `:J commit [message]` | `jj commit`, see [Describe](./describe#commit) |

## Lua API

`require("jj.cmd").new(opts)` takes:

| Option | Type | Description |
| --- | --- | --- |
| `show_log` | `boolean` | Open the log after creating the change |
| `with_input` | `boolean` | Ask for the parent(s) with `vim.ui.input` instead of using `@` (log opens first) |
| `args` | `string[]` | Extra arguments appended to `jj new` |

```lua
local cmd = require("jj.cmd")

cmd.new({ show_log = true })
cmd.new({ args = { "main" } })
cmd.new({ with_input = true, show_log = true })

cmd.edit()
cmd.abandon()
cmd.undo()
cmd.redo()
cmd.commit("fix(api): handle an empty response")
```

## Configuration

```lua
require("jj").setup({
  cmd = {
    confirm_destructive_actions = true, -- prompt before abandoning
    log = { close_on_edit = false },
    keymaps = {
      log = {
        new = "n",
        new_after = "<C-n>",
        new_after_immutable = "<S-n>",
        edit = "<CR>",
        edit_immutable = "<S-CR>",
        abandon = "a",
        undo = "<S-u>",
        redo = "<S-r>",
      },
    },
  },
})
```

## Related

- [Log buffer](./log), [Describe](./describe)
- [Rebase](./rebase), [Squash](./squash), [Split](./split)
