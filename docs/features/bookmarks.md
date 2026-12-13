# Bookmarks and tags

Create, move and delete [bookmarks](https://jj-vcs.github.io/jj/latest/bookmarks/) on the revision under your cursor, and tag revisions, without leaving the log buffer. Bookmarks are the unit you push to a remote, so this page pairs with [Remotes](./remotes).

<video class="demo" src="/demos/bookmarks.mp4" autoplay loop muted playsinline></video>

## Create or move a bookmark

Open the log with `:J log`, put the cursor on a revision (or on its description line) and press `b`. A picker lists `[Create new]` followed by every local bookmark:

- Pick `[Create new]` to be asked for a name. The bookmark is created on the revision under the cursor (`jj bookmark create <name> -r <rev>`).
- Pick an existing bookmark to move it to the revision under the cursor (`jj bookmark move <name> --to <rev> -B`). `-B` allows moving a bookmark backwards or sideways, so you can also move it to an ancestor or to another branch.

The log refreshes when the command finishes.

::: tip Name prefix
A personal prefix such as `alice/fix-login` is the recommended jj way to get bookmarks tracked automatically. Tell jj to track every bookmark that starts with your prefix, in your jj config:

```toml
[remotes.origin]
auto-track-bookmarks = "glob:alice/*"
```

Bookmarks with that prefix are then tracked as soon as you create them, so `jj git push` pushes them without extra steps, and the bookmarks of your collaborators stay untracked. See [jj's documentation](https://jj-vcs.github.io/jj/latest/config/#automatic-tracking-of-bookmarks) for the details.

jj.nvim can pre-fill the prefix in the name prompt, so you only type the rest. See [Configuration](#configuration).
:::

## Delete a bookmark

Press `B` on a revision to delete a bookmark that points at it. If the revision has several bookmarks, the picker offers each one plus `[All]`. Deleting is a local `jj bookmark delete`. To remove it from the remote too, push the deletion afterwards with `:J push --deleted` (see [Remotes](./remotes#push)).

## Tags

Press `<S-t>` on a revision, then type the tag name. This runs `jj tag set <name> -r <rev>`.

Tags are not pushed by `jj git push`. In a colocated repository, `:J tag push` pushes a tag with `git push <remote> <tag>`: it asks for the remote when you have several, then for the tag. It refuses to run when the repository is not colocated or when `git` is not installed.

## Keymaps

These keymaps work in the log buffer.

| Key | Action |
| --- | --- |
| `b` | Create a bookmark on, or move a bookmark to, the revision under the cursor |
| `B` | Delete a bookmark of the revision under the cursor |
| `<S-t>` | Set a tag on the revision under the cursor |

To remap these keys, see [Keymaps](../config/keymaps#log-buffer).

## Commands

| Command | Action |
| --- | --- |
| `:J bookmark create` (`c`) | Prompt for a name and a revset (default `@`), then create the bookmark |
| `:J bookmark move` (`m`) | Pick a bookmark, then prompt for the revset (default `@`) to move it to |
| `:J bookmark delete` (`d`) | Prompt for a bookmark name and delete it |
| `:J bookmark track` (`t`) | Pick a remote bookmark that is not tracked yet and track it |
| `:J bookmark forget` (`f`) | Pick a bookmark and forget it (`jj bookmark forget`) |
| `:J tag set [rev]` (`s`) | Set a tag. Without `rev`, the log opens and you are asked for the revision first |
| `:J tag delete [name]` (`d`) | Delete a tag. Without `name`, you pick one from a list |
| `:J tag push` | Push a tag to a remote (colocated repositories) |

`:J bookmark create`, `move` and `delete` open the log first and refresh it afterwards. Any other `:J bookmark ...` is passed to jj as is, so `:J bookmark list` works.

```vim
:J bookmark create
:J tag set v0.2.0
:J tag delete v0.1.0
:J tag push
```

## Lua API

All functions live in `require("jj.cmd")`.

| Function | Description |
| --- | --- |
| `bookmark_create(opts?)` | Prompts for a name and a revset. `opts.prefix` overrides the configured prefix for this call |
| `bookmark_move()` | Picks a bookmark, then prompts for the revset to move it to |
| `bookmark_delete()` | Prompts for a bookmark name and deletes it |
| `bookmark_track()` | Picks an untracked remote bookmark and tracks it |
| `bookmark_forget()` | Picks a bookmark and forgets it |
| `tag_set(rev?)` | Sets a tag on `rev`, or asks for the revision |
| `tag_delete(tag?)` | Deletes `tag`, or lets you pick one |
| `tag_push()` | Pushes one tag with `git push`. Colocated repositories only |

```lua
local jj = require("jj.cmd")

-- Create a bookmark, pre-filling the name prompt.
vim.keymap.set("n", "<leader>jb", function()
  jj.bookmark_create({ prefix = "alice/" })
end, { desc = "jj bookmark create" })

-- Tag the working copy parent.
vim.keymap.set("n", "<leader>jt", function()
  jj.tag_set("@-")
end, { desc = "jj tag set" })
```

## Configuration

```lua
require("jj").setup({
  cmd = {
    bookmark = {
      prefix = "", -- pre-filled in the "new bookmark name" prompts
    },
    keymaps = {
      log = {
        bookmark = "b",
        bookmark_del = "B",
        tag_set = "<S-t>",
      },
    },
  },
})
```

## Related

- [Remotes](./remotes): push the bookmark you just created, open a pull request for it.
- [Log buffer](./log): every keymap available next to these ones.
