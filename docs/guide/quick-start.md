# Quick start

A five-minute tour of the core loop: look at the log, peek at a change, describe it, create a new one, move a change
and check the status. It assumes you [installed the plugin](./installation) and that you are inside a jj
repository.

<video class="demo" src="/demos/quick-start.mp4" autoplay loop muted playsinline></video>

## 1. Open the log

Run:

```vim
:J log
```

The log opens in a split. The working-copy change is marked with `@`. This buffer is the hub of the plugin:
most keys below are pressed in it.

## 2. Move around

Revisions span several lines, so `gj` jumps to the next revision and `gk` to the previous one instead of moving line by
line. Regular motions such as `j`, `k` or `/` work too.

## 3. Look at a change summary

Put the cursor on a revision and press `<S-k>`. A tooltip shows the commit and change IDs, the author, the
description and the files the change touches.

Press `q` to close the tooltip. Press `<S-k>` a second time instead to move into the tooltip, where you can
diff or open a file.

## 4. Describe a change

Press `d` on a revision. The log closes and an editor buffer opens with the current description and a few
`JJ:` comment lines, like a Git commit message.

1. Press `i` and type the message.
2. Press `<Esc>`, then save with `:w`. The description is written to the revision.
3. Close the editor with `:q`. The log reopens, with the cursor where it was.

To leave without saving, press `q` or `<C-c>` in normal mode.

## 5. Create a new change

Press `n` on a revision to create a new change on top of it. The new change becomes `@` and the log
refreshes.

Press `<C-n>` to insert a new change after the revision (`jj new -A`) instead.

## 6. Move a change

Press `r` on a revision to start a rebase. Move the cursor to the destination, then press `<CR>` to rebase the
revision onto it. Press `<Esc>` to cancel. The log refreshes with the change in its new place.

Rebase is one of a few modes that work this way, see [Rebase and duplicate](../features/rebase).

## 7. Diff a revision

Press `<S-d>` on a revision. A floating window shows what that revision changed (`jj show`, with the default native
backend). Press `q` to close it, or `<Esc>` to hide it.

## 8. Look at the status

```vim
:J status
```

The status buffer lists the files changed in the working copy. Press `<CR>` on a file to open it, `<S-d>` to
diff it against the parent, and `<S-x>` to restore it.

## 9. Close buffers

Press `q` or `<Esc>` in the log or status buffer to close it. You can reopen the log at any time with
`:J log`.

## Where to go next

- [Concepts](./concepts): the mental model behind the `:J` command, the log buffer and the special modes.
- [Log buffer](../features/log): every key of the log.
- [Describe](../features/describe), [Changes](../features/changes) and [Status](../features/status): the
  commands you just used, in depth.
- [Diff](../features/diff): diff backends and revision ranges.
