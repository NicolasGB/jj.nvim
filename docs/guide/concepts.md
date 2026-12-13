# Concepts

The ideas behind `jj.nvim`. They explain how the pieces fit together, so the rest of the documentation reads as variations on a few simple rules.

## The `:J` passthrough

`:J <args>` runs `jj <args>`. Anything jj accepts works, including flags and your own aliases:

```vim
:J git remote list
:J bookmark list
:J my-alias
```

Commands without a dedicated integration print their output in a terminal buffer. The output is a snapshot:
it does not update when the repository changes, so run the command again to refresh it. With no arguments,
`:J` runs your `ui.default-command` (`log` when unset).

Close terminal buffers with `q` or `<Esc>`.

## First-class commands

A few subcommands are intercepted and open their own buffer, with keymaps and often a prompt or a picker:
`:J log`, `:J status`, `:J describe`, `:J new`, `:J diff`, `:J split`, `:J rebase`, `:J push`, `:J bookmark create` and
more. They take the same arguments where it makes sense, and every one is also a Lua function. See
[Commands](../reference/commands) for the full list.

## The log buffer is the hub

The log buffer (`:J log`) is where you act on revisions. The cursor selects a revision, and a key acts on it:

| Key | Action |
| --- | --- |
| `<CR>` | Edit the revision |
| `d` | Describe it |
| `n` | Create a new change on top of it |
| `<S-d>` | Show its diff |
| `<S-k>` | Show its summary (press it twice to move into the tooltip) |
| `a` | Abandon it |
| `r`, `s`, `<C-y>` | Rebase, squash or duplicate it |

The full table is in [Log buffer](../features/log).

## Special modes

Rebase, squash and duplicate need two inputs: what to move and where to put it. They are modal:

1. Press the key on the revision to move. It is highlighted as the **selection**.
2. Move the cursor to the destination. It is highlighted as the **target** and follows the cursor.
3. Press a confirm key. The command runs and the log refreshes.
4. Press `<Esc>` or `<C-c>` at any point to leave the mode without doing anything.

While a mode is active, the log keymaps are replaced by the mode's own keymaps. The confirm keys decide where the
revision goes relative to the target: see [Rebase and duplicate](../features/rebase) and [Squash](../features/squash).

## The Shift convention

Immutable revisions (usually everything already pushed to trunk) are protected by jj. When you edit or create a
change, and inside the special modes, the plain key respects immutability and the `<S->` variant adds
`--ignore-immutable`:

| Plain | Shift | Where |
| --- | --- | --- |
| `<CR>` | `<S-CR>` | Edit a revision in the log. Confirm in rebase, duplicate and squash modes |
| `<C-n>` | `<S-n>` | New change after a revision |
| `o` | `<S-o>` | Rebase or duplicate onto the target |
| `a` | `<S-a>` | Rebase or duplicate after the target |
| `b` | `<S-b>` | Rebase or duplicate before the target |

Squash mode only has `<CR>` and `<S-CR>`. The editor follows the same idea: `:w` sets the description, `:w!` sets it
ignoring immutability.

::: tip
Everywhere else, Shift keys are ordinary actions: in the log, `<S-d>` shows a diff, `<S-u>` undoes and `<S-o>` lists pull
requests. `<S-s>` (quick squash into the parent) always ignores immutability. Check the keymap table of each page
when in doubt.
:::

::: tip
`<S-CR>` needs a terminal that tells `<S-CR>` apart from `<CR>`. If yours does not, bind another key to the same
action, see [Keymaps](../config/keymaps).
:::

## Visual mode for several revisions

Some log keys also work in visual mode, acting on every revision in the selection. Press `V`, extend the
selection with `gj`/`gk`, then press the key:

- `a`: abandon the revisions
- `r`, `s`, `is`, `<C-y>`: start a rebase, squash or duplicate with all of them as the selection
- `n`, `<C-n>`: create a merge change with them as parents
- `<S-d>`: diff between the two ends of the selection
- `<S-h>`: diff history between the two ends of the selection

## Safety prompts

Keys that destroy work ask first: abandoning a revision, restoring files in the status buffer, quick squash. You can
turn the prompts off, see [Configuration](../config/). jj's own undo (`<S-u>` in the log and status buffers) is always
available if you change your mind.

## Windows

Terminal output (including the log) and the describe editor can each open as a split, a floating window or a tab,
see [Configuration](../config/). Summaries and diffs use floating windows.

## How buffers refresh

Buffers are snapshots of a command's output, and the plugin reruns the command when it knows the state
changed:

- Actions in the log buffer (new, edit, abandon, rebase, squash, describe, ...) rerun `jj log` and keep the
  cursor on its revision.
- Actions in the status buffer (restore, undo, redo) rerun `jj status`.
- Editing a revision reloads file buffers that changed on disk.
- Changes made outside the plugin, for example from a shell, are not picked up. Run `:J log` or `:J status`
  again.

## Related

- [Quick start](./quick-start)
- [Configuration](../config/)
