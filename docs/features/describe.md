# Describe

Describe sets the description (commit message) of a change. You can write it in a Git-style editor buffer, in a one-line prompt, or inline from the command line.

<video class="demo" src="/demos/describe.mp4" autoplay loop muted playsinline></video>

## Usage

### From the log

1. Put the cursor on a revision in the [log buffer](./log) and press `d`.
2. The log closes and the editor opens with the current description and a `JJ:` header listing the changed files.
3. Edit the text and save with `:w`. jj.nvim runs `jj describe -r <rev> --stdin` and shows "Description set."
4. Close the editor with `q` or `<C-c>` (normal mode). The log reopens with the cursor where it was and shows the new description.

`:wq` also works: it saves and closes.

### For the working copy

```vim
:J describe
:J describe feat(cli): add a --units flag
```

Without text, the editor opens for `@`. With text, the description is set immediately, with no editor. `:J desc` is a short alias.

## Editor modes

By default the editor is a real buffer, in the style of a Git commit message. You can switch to a one-line prompt, see [Configuration](#configuration).

| | Buffer (default) | Prompt |
| --- | --- | --- |
| Multi-line descriptions | Yes | No |
| Existing description | Pre-filled | The prompt starts empty |
| Immutable revisions (`:w!`) | Yes | No |

In the buffer, every line starting with `JJ:` is dropped before the description is saved, exactly like `jj describe` does with its own editor. An empty buffer sets an empty description.

## Saving

| Command | Effect |
| --- | --- |
| `:w` | Save the description. The editor stays open, so you can keep editing and save again |
| `:w!` | Save with `--ignore-immutable`, to describe an immutable revision such as `main` |
| `:wq` | Save and close |

Without `!`, describing an immutable revision fails with the usual jj error. Use `:w!` when you really mean to rewrite it.

## Closing

In normal mode inside the editor, `q` and `<C-c>` close it without saving what you typed since the last `:w`. A description you already saved with `:w` stays set. 

## Insert mode on open

By default the editor starts in insert mode when the description is empty, so you can type right away. A change that already has a description opens in normal mode. To always open in normal mode, turn this off, see [Configuration](#configuration).

## Editor window

The editor opens in a horizontal split by default. It can also be a vertical split, a floating window or a tab, see [Configuration](../config/#editor).

## Commit

`:J commit` finishes the working copy: it runs `jj commit`, which describes `@` and creates a new empty change on top.

```vim
:J commit                       " opens the editor
:J commit fix(api): empty reply " commits with this message, no editor
```

With the editor (buffer mode), write the description with `:w` and close the editor: the commit happens on close. An empty description is rejected.

If you close the editor without saving, nothing is committed.

With the prompt editor you get a one-line prompt instead. The log refreshes afterwards if it was open.

## Lua API

`require("jj.cmd").describe()` can pick the editor for a single call:

```lua
require("jj.cmd").describe(nil, "@-", { type = "input", with_status = false })
```

See [Lua API](../reference/lua-api#jj-cmd) for the options.

## Keymaps

| Key | Where | Action |
| --- | --- | --- |
| `d` | Log buffer | Describe the revision under the cursor |
| `q`, `<C-c>` | Editor, normal mode | Close the editor |

To remap these keys, see [Keymaps](../config/keymaps#describe-editor).

## Configuration

```lua
require("jj").setup({
  editor = {
    auto_insert = true, -- start in insert mode when the description is empty
    window = {
      type = "hsplit",
      split_size = 0.5,
      floating_width = 0.99,
      floating_height = 0.95,
    },
  },
  cmd = {
    describe = {
      editor = {
        type = "buffer", -- "buffer" (Git-style editor) or "input" (one-line prompt)
        keymaps = {
          close = { "<C-c>", "q" },
        },
      },
    },
    keymaps = {
      log = { describe = "d" },
    },
  },
})
```

## Related

- [Log buffer](./log)
- [Changes](./changes) for `new`, `edit` and `abandon`
