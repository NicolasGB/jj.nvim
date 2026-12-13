# Configuration

`jj.nvim` works with no configuration beyond a call to `setup()`. This page explains how `setup()` merges your
options, lists the complete default configuration, and documents every top-level key.

For the keys that bind actions, see [Keymaps](./keymaps). For the commands and Lua functions that use these options,
see the [Commands](../reference/commands) and [Lua API](../reference/lua-api) references.

## How setup works

```lua
require("jj").setup({
  -- only the options you want to change
})
```

`setup()` does the following:

1. Merges your table into the defaults with `vim.tbl_deep_extend("force", defaults, opts)` and stores the result in
   `require("jj").config`.
2. Registers the user commands: `:J`, `:Jbrowse`, `:Jdiff`, `:Jvdiff`, `:Jhdiff`, `:Jread`, `:Jedit`, `:Jtabedit`,
   `:Jsplit` and `:Jvsplit`.

A few consequences of the deep merge are worth knowing:

- **You only write what you change.** Every key you omit keeps its default.
- **Lists are replaced, not merged.** `close = { "q" }` replaces the default `{ "q", "<Esc>" }`. Nested tables such as
  `window` are merged key by key.
- **Use `false` to turn things off.** A keymap or the Snacks picker is disabled by setting the key to `false`.
- **Calling `setup()` again merges again.** It starts from the current `require("jj").config`, not from the defaults.
- **Keymaps are read when a buffer opens.** Change them in `setup()`, not while a log or status buffer is already open.

::: warning `setup()` is required
Without it no command is registered and the plugin does nothing. `require("jj").setup({})` is enough.
:::

## Default configuration

This is the complete default configuration. Paste it and change what you need, or keep only the keys you change.

```lua
require("jj").setup({
  -- Pickers.
  picker = {
    -- {} or a table: use the Snacks pickers when snacks.nvim is installed. The table is forwarded to Snacks.
    -- false: always use vim.ui.select() instead.
    snacks = {},
  },

  -- The describe/commit message editor buffer.
  editor = {
    -- true: enter insert mode when the description is empty, stay in normal mode otherwise.
    auto_insert = true,
    window = {
      type = "hsplit",        -- "hsplit" | "vsplit" | "floating" | "tab"
      split_size = 0.5,       -- fraction of the height (hsplit) or width (vsplit)
      floating_width = 0.99,  -- fraction of the editor width, for "floating"
      floating_height = 0.95, -- fraction of the editor height, for "floating"
    },
    -- Highlights of the editor's file list. added, modified and deleted are unset by default
    -- (they use the Added, Changed and Removed groups).
    highlights = {
      renamed = { fg = "#d29922", ctermfg = "Yellow" },
      -- added = {}, modified = {}, deleted = {},
    },
  },

  highlights = {
    log = {
      -- Revisions selected for a rebase, squash or duplicate (group JJLogSelectedHlGroup).
      selected = { bg = "#3d2c52", ctermbg = "DarkMagenta" },
      -- Revision under the cursor, the destination of that operation (group JJLogSpecialModeTargetHlGroup).
      targeted = { fg = "#5a9e6f", ctermfg = "Green" },
    },
  },

  -- The terminal buffers that show jj output (log, status, :J output) and the floating terminals.
  terminal = {
    cursor_render_delay = 10, -- ms to wait before restoring the cursor after a refresh
    scrollback = 50000,       -- 'scrollback' of the terminal buffers (1 to 1000000)
    pager_override = "auto",  -- "auto" | true | false: set JJ_PAGER=cat for jj
    window = {
      type = "hsplit",        -- "hsplit" | "vsplit" | "floating" | "tab"
      split_size = 0.5,
      floating_width = 0.99,
      floating_height = 0.95,
    },
  },

  diff = {
    backend = "native", -- "native" | "diffview" | "codediff" | the name of a registered backend
  },

  cmd = {
    -- Ask for confirmation before abandon, quick squash and restore keymaps.
    confirm_destructive_actions = true,

    describe = {
      editor = {
        type = "buffer", -- "buffer" (message editor buffer) | "input" (vim.ui.input prompt)
        keymaps = {
          close = { "<C-c>", "q" }, -- close the editor buffer without saving
        },
      },
    },

    log = {
      close_on_edit = false, -- close the log buffer after editing a revision from it
    },

    -- Strategies offered when resolving conflicts, each { name = string, args = string[], external = boolean }.
    resolve_strategies = {},

    bookmark = {
      prefix = "", -- text pre-filled in the "bookmark name" prompts
    },

    squash = {
      description_mode = "destination", -- "destination" (keep the destination description) | "combine"
    },

    -- Every value is a key, or a list of keys. false disables a keymap. See the Keymaps page.
    keymaps = {
      log = {
        edit = "<CR>",
        edit_immutable = "<S-CR>",
        describe = "d",
        diff = "<S-d>",
        new = "n",
        new_after = "<C-n>",
        new_after_immutable = "<S-n>",
        undo = "<S-u>",
        redo = "<S-r>",
        abandon = "a",
        fetch = "f",
        push_all = "<S-P>",
        push = "p",
        open_pr = "o",
        open_pr_list = "<S-o>",
        bookmark = "b",
        bookmark_del = "B",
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
        squash = "s",
        squash_interactive = "is",
        squash_mode = {
          into = "<CR>",
          into_immutable = "<S-CR>",
          into_alt = "m",
          into_immutable_alt = "<S-m>",
          exit_mode = { "<Esc>", "<C-c>" },
        },
        quick_squash = "<S-s>",
        quick_squash_alt = "gs",
        quick_interactive_squash = "<S-i><S-s>",
        quick_interactive_squash_alt = nil, -- unbound by default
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
        summary = "<S-k>",
        summary_tooltip = {
          diff = "<S-d>",
          edit = "<CR>",
          edit_immutable = "<S-CR>",
          edit_file = "o",
        },
        split = "<C-s>",
        resolve = "gr",
        tag_set = "<S-t>",
        history = "<S-h>",
        change_revset = "<C-r>",
        select_next_revision = "gj",
        select_prev_revision = "gk",
      },
      status = {
        open_file = "<CR>",
        restore_file = "<S-x>",
        undo = "<S-u>",
        redo = "<S-r>",
        diff_file = "<S-d>",
      },
      close = { "q", "<Esc>" },
      floating = {
        close = "q",
        hide = "<Esc>",
      },
    },
  },
})
```

## `picker`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `snacks` | `table` or `boolean` | `{}` | Whether the [pickers](../features/pickers) use [snacks.nvim](https://github.com/folke/snacks.nvim). |

- `{}` or any table: use the Snacks pickers. The table is merged into the options `jj.nvim` passes to
  `Snacks.picker.pick()`, for example `{ layout = { preset = "vscode" } }`. The options the plugin needs (`source`,
  `items`, `title`, `format`, `preview`, `confirm`, `actions`) always win over yours.
- `true`: same as `{}`.
- `false`: use `vim.ui.select()` for every picker.

When snacks.nvim is not installed, the pickers fall back to `vim.ui.select()` on their own. Set `snacks = false` to force the fallback even when it is installed.

## `editor`

Options of the buffer used to write descriptions. It opens for `:J describe` and `:J commit` (without text), the
`d` key of the log buffer and `require("jj.cmd").describe()`, when `cmd.describe.editor.type` is `"buffer"`.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `auto_insert` | `boolean` | `true` | Start in insert mode when the description is empty. A change that already has a description opens in normal mode. Set it to `false` to always open in normal mode. |
| `window.type` | `"hsplit"`, `"vsplit"`, `"floating"` or `"tab"` | `"hsplit"` | Where the editor opens. |
| `window.split_size` | `number` | `0.5` | Size of the split as a fraction of the screen: height for `hsplit`, width for `vsplit`. |
| `window.floating_width` | `number` | `0.99` | Width of the floating window as a fraction of the screen. |
| `window.floating_height` | `number` | `0.95` | Height of the floating window as a fraction of the screen. |
| `highlights` | `table` | see below | Highlights of the file list in the editor, see [Highlights](#highlights-of-the-editor). |

The buffer is named `jj:///DESCRIBE_EDITMSG` (with a suffix such as ` (2)` when another editor is still open) and has the
filetype `jjdescription`. Write it with `:w` to set the description and close it with `:q` or a close keymap. `:w!`
writes with `--ignore-immutable`. The close keymaps are configured in
[`cmd.describe.editor.keymaps`](./keymaps#describe-editor).

::: tip
Unlike the terminal window, the editor does not validate its ratios. Keep them between `0.1` and `1.0`.
:::

### Highlights of the editor

`editor.highlights` takes [`nvim_set_hl`](https://neovim.io/doc/user/api.html#nvim_set_hl()) definitions for the status
letters in the editor's `JJ:` lines:

| Key | Highlight group it sets | Default |
| --- | --- | --- |
| `added` | `Added` | not set (Neovim's own group) |
| `modified` | `Changed` | not set (Neovim's own group) |
| `deleted` | `Removed` | not set (Neovim's own group) |
| `renamed` | `jjRenamed` | `{ fg = "#d29922", ctermfg = "Yellow" }` |

```lua
require("jj").setup({
  editor = {
    highlights = {
      modified = { fg = "#89ddff", bold = true },
      added = { fg = "#c3e88d", ctermfg = "LightGreen" },
    },
  },
})
```

::: warning These groups are global
`added`, `modified` and `deleted` redefine Neovim's `Added`, `Changed` and `Removed` groups for your whole
session, not only in the editor. They are applied the first time an editor opens.
:::

## `highlights`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `log.selected` | highlight definition | `{ bg = "#3d2c52", ctermbg = "DarkMagenta" }` | Revisions you selected for a rebase, squash or duplicate. Sets the group `JJLogSelectedHlGroup`. |
| `log.targeted` | highlight definition | `{ fg = "#5a9e6f", ctermfg = "Green" }` | The revision under the cursor while choosing a destination. Sets the group `JJLogSpecialModeTargetHlGroup`. |

Both are created by `setup()` with `nvim_set_hl`, so they accept any of its attributes (`fg`, `bg`, `bold`, `ctermfg`...).

## `terminal`

These options apply to every buffer that shows jj output: the log and status buffers, the output of passthrough
`:J` commands, and the floating terminals.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `cursor_render_delay` | `integer` | `10` | Milliseconds to wait before restoring the cursor after the output of a command is rendered. |
| `scrollback` | `integer` | `50000` | Value of the `'scrollback'` option of the terminal buffers. Neovim accepts 1 to 1000000. |
| `pager_override` | `"auto"`, `true` or `false` | `"auto"` | Whether to run jj with `JJ_PAGER=cat`. |
| `window.type` | `"hsplit"`, `"vsplit"`, `"floating"` or `"tab"` | `"hsplit"` | Where the log, status and output buffers open. |
| `window.split_size` | `number` | `0.5` | Fraction of the screen height (`hsplit`) or width (`vsplit`). |
| `window.floating_width` | `number` | `0.99` | Width of floating windows as a fraction of the screen. |
| `window.floating_height` | `number` | `0.95` | Height of floating windows as a fraction of the screen. |

### `cursor_render_delay`

The output of a command arrives asynchronously, so `jj.nvim` waits a few milliseconds before putting the cursor back
where it was (for example after you refresh the log). If the cursor column keeps resetting to the first column, raise this
value.

### `scrollback`

The maximum number of lines kept in a terminal buffer. If a long log renders erratically, raise it. Lowering the value
saves memory. The default of Neovim itself is `10000`.

### `pager_override`

jj ignores `$PAGER` and reads its own `ui.pager` setting, which would block the terminal buffer waiting for input.
`pager_override` controls the `JJ_PAGER=cat` environment variable that avoids that.

| Value | Behavior |
| --- | --- |
| `"auto"` (default) | Set `JJ_PAGER=cat` only when your `ui.pager` is a plain pager: unset, `:builtin`, `less`, `more`, `most` or `cat`. Formatting pagers such as `delta`, `diff-so-fancy` or `bat` are left alone so their output keeps working. |
| `true` | Always set `JJ_PAGER=cat`. |
| `false` | Never set it. |

`"auto"` reads `jj config get ui.pager` once per Neovim session and caches the answer. Any other value than these
three is reported with a warning and replaced with `"auto"`.

Independently of this option, every jj terminal starts with `TERM=xterm-256color`, `COLORTERM=truecolor`, `PAGER=cat` and
`DELTA_PAGER=cat`.

### `window`

`type` chooses the kind of window:

| Type | Result |
| --- | --- |
| `"hsplit"` | A horizontal split, `split_size` of the screen height. |
| `"vsplit"` | A vertical split, `split_size` of the screen width. |
| `"floating"` | A centered floating window of `floating_width` by `floating_height`. |
| `"tab"` | A new tab page. |

`split_size`, `floating_width` and `floating_height` must be between `0.1` and `1.0`. A value outside that range is
reported with a warning and replaced with `1.0`.

Some views are always floating, whatever `window.type` is, and use `floating_width` and `floating_height`: the native
diffs of a revision, and the interactive terminals of split, resolve and interactive squash. When `type` is `"floating"`,
the log and status buffers are floating too, and the keymaps of [`cmd.keymaps.floating`](./keymaps#floating-windows)
apply to them.

## `diff`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `backend` | `string` | `"native"` | The backend that shows diffs. |

Built-in backends:

| Backend | Requires | Diff of a revision or a range | Diff of the current file | History diff (`<S-h>`, `:J diff_history`) |
| --- | --- | --- | --- | --- |
| `native` | nothing | `jj show` or `jj diff` output in a floating window | Side-by-side Neovim diff against the revision (vertical by default) | Not supported, shows a warning |
| `diffview` | [diffview.nvim](https://github.com/sindrets/diffview.nvim) | `:DiffviewOpen` | `:DiffviewOpen` limited to the file | `:DiffviewFileHistory` |
| `codediff` | [codediff.nvim](https://github.com/esmuellert/codediff.nvim) | `:CodeDiff` | `:CodeDiff file` | `:CodeDiff history` |

If a backend name is not registered, `jj.nvim` warns and falls back to `native`. If the plugin behind `diffview` or
`codediff` is not installed, the diff fails with a "Module ... not installed" error.

```lua
require("jj").setup({
  diff = { backend = "codediff" },
})
```

To write your own backend, see [`jj.diff`](../reference/lua-api#jj-diff).

## `cmd`

### `confirm_destructive_actions`

Type `boolean`, default `true`. When `true`, a keymap that destroys work immediately first asks "Do you really want to
...?" with a `vim.ui.select()` prompt (`Yes` or `No`). It covers:

- `abandon` (`a`) in the log buffer.
- `quick_squash` (`<S-s>`) and `quick_squash_alt` (`gs`) in the log buffer, before the description editor opens when there are descriptions to combine. The interactive `quick_interactive_squash` and `quick_interactive_squash_alt` are not asked: you review
  the changes in jj's own UI.
- `restore_file` (`<S-x>`) in the status buffer.
- `:J abandon`, with or without revisions.

Other commands you type are never confirmed.

```lua
require("jj").setup({
  cmd = { confirm_destructive_actions = false },
})
```

### `squash.description_mode`

Type `"destination"` or `"combine"`, default `"destination"`. It sets what happens to the descriptions when you squash from the log buffer (squash mode, interactive squash mode, quick squash and quick interactive squash). It is also the default of `:J squash` and of `require("jj.cmd").squash()`, which use it when none of `--combine`, `-u`, `-m` or the matching Lua options is given.

| Value | Behaviour |
| --- | --- |
| `"destination"` | Passes `-u` to `jj squash`. Only the description of the destination is kept, the descriptions of the squashed revisions are dropped. |
| `"combine"` | Combines the descriptions with the plugin, jj never decides. If more than one of the involved revisions (the squashed ones and the destination) has a description, the description editor of [`describe.editor`](#describe-editor) opens, pre-filled with every description: write it to squash with that message (`jj squash --message`), close it without writing to cancel. If only one has a description, it is kept without asking (`-u`, or `--message` with the description of the squashed revision). For interactive squashes, the editor opens after the squash, only for the revisions that were squashed entirely: writing sets the description of the destination, closing without writing cancels the squash by reverting only its operation (`jj op revert`), so later changes such as file edits are kept. Writing folds the squash and the description into a single operation, so one undo reverts both, unless other operations ran while the editor was open. jj never opens its own editor. |

The `_alt` squash keys (`m`, `<S-m>`, `gs` and the optional `quick_interactive_squash_alt`) do the opposite of this option for one squash. See [Keymaps](./keymaps#squash-mode) and [Squash](../features/squash#keep-or-combine-descriptions).

```lua
require("jj").setup({
  cmd = { squash = { description_mode = "combine" } },
})
```

### `describe.editor`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `type` | `"buffer"` or `"input"` | `"buffer"` | `"buffer"` opens the message editor buffer. `"input"` shows the status and asks for a one-line description with `vim.ui.input()`. |
| `keymaps.close` | `string`, `string[]` or `false` | `{ "<C-c>", "q" }` | Normal mode keys that close the editor buffer without saving. Only used with `type = "buffer"`. |

This applies to `:J describe`, `:J commit`, the log buffer's `describe` key and `require("jj.cmd").describe()`. The
Lua function also accepts a per-call `type`, see [`jj.cmd`](../reference/lua-api#jj-cmd).

```lua
require("jj").setup({
  cmd = {
    describe = {
      editor = {
        type = "buffer",
        keymaps = { close = { "q", "<Esc>", "<C-c>" } },
      },
    },
  },
})
```

### `log`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `close_on_edit` | `boolean` | `false` | Close the log buffer after you edit a revision from it with `edit` or `edit_immutable`. When `false`, the log refreshes instead. |

### `resolve_strategies`

A list of ways to resolve conflicts. Each entry is a table:

| Field | Type | Description |
| --- | --- | --- |
| `name` | `string` | Label shown in the selection prompt. Required. |
| `args` | `string[]` | Extra arguments for `jj resolve`, usually `{ "--tool", "<tool>" }`. |
| `external` | `boolean` | `true` runs jj as a background process, for tools that open their own window. Otherwise jj runs in a floating terminal inside Neovim. |

The strategies are used wherever `jj.nvim` resolves a conflict for you: the `resolve` key of the log buffer and the
conflict picker. With no strategy, jj's default interactive resolve runs. With one strategy, it runs without a prompt. With
several, you choose one with `vim.ui.select()`. The `:J resolve` command uses the list too, unless you pass `--tool`, which takes precedence; its `-r` and filesets still apply.

```lua
require("jj").setup({
  cmd = {
    resolve_strategies = {
      { name = "Meld", args = { "--tool", "meld" }, external = true },
      { name = "Mergiraf", args = { "--tool", "mergiraf" }, external = true },
    },
  },
})
```

### `bookmark`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `prefix` | `string` | `""` | Text pre-filled in the "bookmark name" prompt, for example `"feat/"`. Used by the log buffer's `bookmark` key, `:J bookmark create` and `cmd.bookmark_create()`. |

### `keymaps`

Every key binding of the plugin lives under `cmd.keymaps`:

| Table | Buffer |
| --- | --- |
| `cmd.keymaps.log` | The log buffer, with the nested tables `rebase_mode`, `squash_mode`, `duplicate_mode` and `summary_tooltip` |
| `cmd.keymaps.status` | The status buffer |
| `cmd.keymaps.close` | Output buffers opened in a split or tab |
| `cmd.keymaps.floating` | Floating windows |
| `cmd.describe.editor.keymaps` | The describe editor |

The default of each key, what it does and how to remap or disable it are all in [Keymaps](./keymaps).

## Example keymaps

jj.nvim does not bind any global keys. Here is a set to copy and adapt. It covers the [pickers](../features/pickers), the log and the most common commands:

```lua
local cmd = require("jj.cmd")
local picker = require("jj.picker")

-- Pickers
vim.keymap.set("n", "<leader>gj", picker.status, { desc = "JJ picker status" })
vim.keymap.set("n", "<leader>jgh", picker.file_history, { desc = "JJ picker file history" })
vim.keymap.set("n", "<leader>jcr", picker.conflict, { desc = "JJ picker conflicts" })
vim.keymap.set("n", "<leader>jcf", picker.conflict_sections, { desc = "JJ picker conflict sections" })

-- Log, describe, new, status
vim.keymap.set("n", "<leader>jl", cmd.log, { desc = "JJ log" })
vim.keymap.set("n", "<leader>jd", cmd.describe, { desc = "JJ describe" })
vim.keymap.set("n", "<leader>jn", function()
  cmd.new({ show_log = true })
end, { desc = "JJ new" })
vim.keymap.set("n", "<leader>js", cmd.status, { desc = "JJ status" })

-- Bookmarks, push and pull requests
vim.keymap.set("n", "<leader>jbc", cmd.bookmark_create, { desc = "JJ bookmark create" })
vim.keymap.set("n", "<leader>jbd", cmd.bookmark_delete, { desc = "JJ bookmark delete" })
vim.keymap.set("n", "<leader>jbm", cmd.bookmark_move, { desc = "JJ bookmark move" })
vim.keymap.set("n", "<leader>jP", function()
  cmd.push()
end, { desc = "JJ push" })
vim.keymap.set("n", "<leader>jpr", function()
  cmd.open_pr({ list_bookmarks = true })
end, { desc = "JJ open PR" })

-- Diff of the current file, and the annotation of the current line
vim.keymap.set("n", "<leader>df", function()
  require("jj.diff").open_vdiff()
end, { desc = "JJ diff current file" })
vim.keymap.set("n", "<leader>bl", require("jj.annotate").line, { desc = "JJ blame" })
```

The functions are documented in the [Lua API](../reference/lua-api). To change the keys inside the jj.nvim buffers instead, see [Keymaps](./keymaps).
