# Lua API

Everything the plugin does is available from Lua, so you can bind it to your own keymaps, call it from autocommands or build on it. This page documents the
public functions of these modules:

| Module | Purpose |
| --- | --- |
| [`jj`](#jj) | `setup()` and the resolved configuration. |
| [`jj.cmd`](#jj-cmd) | The jj commands: log, status, describe, new, rebase, push, bookmarks and more. |
| [`jj.diff`](#jj-diff) | Diffs, with pluggable backends. |
| [`jj.picker`](#jj-picker) | Pickers for changed files, file history and conflicts. |
| [`jj.file`](#jj-file) | Files as they were in a revision. |
| [`jj.annotate`](#jj-annotate) | Blame for a file or a line. |
| [`jj.browse`](#jj-browse) | Open a file on your Git host. |

Parameters written `name?` are optional, and a table whose fields are all optional can be omitted. Most functions first check
that jj is installed and report an error otherwise. Most functions are asynchronous: they return immediately and report their result with
a notification. They run in the repository of the current file, like the [commands](./commands#which-repository-a-command-runs-in).

::: tip
Functions that take no argument can be bound directly:
`vim.keymap.set("n", "<leader>jl", require("jj.cmd").log)`.
:::

## `jj`

```lua
local jj = require("jj")
```

### `jj.setup(opts?)`

```lua
jj.setup(opts?: jj.Config)
```

Merges `opts` into the defaults, configures every module and registers the commands. See [Configuration](../config/) for how the merge
works and for every option.

| Field | Type | Description |
| --- | --- | --- |
| `picker` | `jj.picker.config` | See [`picker`](../config/#picker). |
| `editor` | `jj.ui.editor.opts` | See [`editor`](../config/#editor). |
| `highlights` | `jj.highlights` | See [`highlights`](../config/#highlights). |
| `terminal` | `jj.ui.terminal.opts` | See [`terminal`](../config/#terminal). |
| `diff` | `jj.diff.config` | See [`diff`](../config/#diff). |
| `cmd` | `jj.cmd.opts` | See [`cmd`](../config/#cmd). |

```lua
require("jj").setup({
  terminal = { window = { type = "floating" } },
})
```

### `jj.config`

The resolved configuration table (defaults merged with your options). Read it, for example to check the current diff backend:
`require("jj").config.diff.backend`.

## `jj.cmd`

```lua
local cmd = require("jj.cmd")
```

### Log and status

#### `cmd.log(opts?)`

```lua
cmd.log(opts?: jj.cmd.log_opts)
```

Opens the [log buffer](../features/log). If a log buffer is already open, the cursor position is kept.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `summary` | `boolean` | `false` | Add `--summary`. |
| `reversed` | `boolean` | `false` | Add `--reversed` (oldest first). |
| `no_graph` | `boolean` | `false` | Add `--no-graph`. |
| `limit` | `integer` | none | Add `--limit <n>`. |
| `revisions` | `string` | none | Add `--revisions <revset>`. |
| `cwd` | `string` | the [current file's repository](./commands#which-repository-a-command-runs-in) | Directory inside the repository to open the log of. Absolute or relative to the current directory, spaces allowed. An invalid path (missing, not a directory, not in a jj repository) shows an error and leaves the open log as it is. |
| `raw_flags` | `string[]` | none | Flags appended after `jj log --no-pager`. When set, every other field is ignored. `--no-pager` is dropped from it. |

```lua
cmd.log({ limit = 50 })
cmd.log({ revisions = "main::@", summary = true })
cmd.log({ raw_flags = { "-r", "all()", "--no-graph" } })
cmd.log({ cwd = "~/notes" })
```

#### `cmd.status(opts?)`

```lua
cmd.status(opts?: { notify?: boolean, cwd?: string })
```

Opens the status buffer (`jj status --no-pager`). With `notify = true` it shows the output as a notification instead of opening a buffer. `cwd` is a directory inside the repository to show, absolute or relative to the current directory; it follows the same rules as `cmd.log`.

```lua
cmd.status()
cmd.status({ notify = true })
cmd.status({ cwd = "~/notes" })
```

### Describe and commit

#### `cmd.describe(description?, revset?, opts?, on_close?)`

```lua
cmd.describe(
  description?: string,
  revset?: string,
  opts?: jj.cmd.describe_opts,
  on_close?: function
)
```

Sets the description of `revset` (default `@`). With `description`, it runs `jj describe --stdin` right away. Without it, it opens the
describe editor, or an input prompt, according to `cmd.describe.editor.type`.

| Parameter or field | Type | Default | Description |
| --- | --- | --- | --- |
| `description` | `string` | none | The new description. Skips the editor. |
| `revset` | `string` | `"@"` | The revision to describe. |
| `opts.type` | `"buffer"` or `"input"` | `cmd.describe.editor.type` | Editor to use for this call. |
| `opts.with_status` | `boolean` | `true` | In `"input"` mode, show the status while you type. |
| `on_close` | `function` | none | Called, scheduled, when the editor is closed or the prompt is answered. |

```lua
cmd.describe()
cmd.describe("fix: handle empty responses")
cmd.describe(nil, "qpvuntsm", { type = "input" })
```

#### `cmd.commit(description?)`

```lua
cmd.commit(description?: string)
```

Runs `jj commit --message <description>` right away. Without a (non-empty) description, it asks for one in the editor or the prompt, following
`cmd.describe.editor.type`. In the editor, the commit is created when you close the buffer after saving it. The log refreshes if it is open.

```lua
cmd.commit("feat: add the retry option")
```

### Changes

#### `cmd.new(opts?)`

```lua
cmd.new(opts?: jj.cmd.new_opts)
```

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `show_log` | `boolean` | `false` | Open the log after creating the change. |
| `with_input` | `boolean` | `false` | Ask for the parent revisions with a prompt instead of using `args`. |
| `args` | `string[]` | none | Arguments appended to `jj new`. |

```lua
cmd.new()
cmd.new({ show_log = true, args = { "-A", "@-" } })
cmd.new({ with_input = true })
```

#### `cmd.edit()`, `cmd.abandon()`, `cmd.rebase()`

```lua
cmd.edit()
cmd.abandon()
cmd.rebase()
```

Each opens the log and asks for one value with a prompt: the change to edit (`jj edit`), the change to abandon (`jj abandon`), or the
destination to rebase onto (`jj rebase -d`, pre-filled with `trunk()`). They take no arguments. They are what `:J edit`, `:J abandon`
and `:J rebase` run.

#### `cmd.squash(opts)`

```lua
cmd.squash(opts)
```

Squashes `@` into its parent, like `jj squash`, or what `opts` says. jj never opens its own editor: descriptions are decided by the plugin. The log is refreshed if it was open.

```lua
cmd.squash({ from = "abc", into = "xyz", combine = true })
```

The options are `revision`, `from`, `into`, `interactive`, `combine`, `message` and `ignore_immutable`, described in [Squash](../features/squash#lua-api).

#### `cmd.undo()`, `cmd.redo()`

```lua
cmd.undo()
cmd.redo()
```

Run `jj undo` and `jj redo`, then refresh the log if it is open.

#### `cmd.split(opts?)`

```lua
cmd.split(opts?: jj.cmd.split.opts)
```

Runs `jj split` in a floating terminal. Does nothing, with a notification, when the change is empty. Asks for confirmation when it is immutable.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `rev` | `string` | `"@"` | Revision to split. |
| `message` | `string` | none | Description of the first change (`--message`). |
| `filesets` | `string[]` | none | Filesets to include. Each one is quoted as a jj string literal. |
| `ignore_immutable` | `boolean` | `false` | Add `--ignore-immutable`. |
| `parallel` | `boolean` | `false` | Add `--parallel`. |
| `on_exit` | `fun(exit_code: number)` | none | Called when jj exits. |

```lua
cmd.split()
cmd.split({ rev = "qpvuntsm", filesets = { "src/" }, parallel = true })
```

#### `cmd.resolve(opts?)`

```lua
cmd.resolve(opts?: jj.cmd.resolve.opts)
```

Runs `jj resolve --revision <rev>`.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `rev` | `string` | `"@"` | Revision to resolve. |
| `filesets` | `string[]` | all conflicts | Filesets to resolve. Each one is quoted as a jj string literal. |
| `args` | `string[]` | none | Extra arguments for `jj resolve`. |
| `external` | `boolean` | `false` | Run in the background instead of a floating terminal. |
| `on_exit` | `fun(exit_code: number)` | none | Called when jj exits. With `external`, it receives `0` on success and `1` on failure. |

```lua
cmd.resolve({ rev = "qpvuntsm", external = true, args = { "--tool", "meld" } })
```

### Bookmarks and tags

#### `cmd.bookmark_create(opts?)`

```lua
cmd.bookmark_create(opts?: { prefix?: string })
```

Opens the log, asks for a name, then for a revset (default `@`), and runs `jj bookmark create`. `prefix` pre-fills the name and overrides
`cmd.bookmark.prefix`.

```lua
cmd.bookmark_create({ prefix = "feat/" })
```

#### `cmd.bookmark_move()`, `cmd.bookmark_delete()`, `cmd.bookmark_track()`, `cmd.bookmark_forget()`

```lua
cmd.bookmark_move()
cmd.bookmark_delete()
cmd.bookmark_track()
cmd.bookmark_forget()
```

Interactive and take no argument. `bookmark_move` picks a bookmark and a destination revset, `bookmark_delete` asks for a name,
`bookmark_track` picks an untracked remote bookmark, and `bookmark_forget` picks a bookmark to forget.

#### `cmd.tag_set(rev?)`

```lua
cmd.tag_set(rev?: string)
```

Asks for a tag name and runs `jj tag set <name> -r <rev>`. Without `rev`, it opens the log and asks for the revision first.

```lua
cmd.tag_set("qpvuntsm")
```

#### `cmd.tag_delete(tag?)`

```lua
cmd.tag_delete(tag?: string)
```

Deletes `tag`. Without it, opens the log and shows a picker of the tags.

#### `cmd.tag_push()`

```lua
cmd.tag_push()
```

Pushes a tag you pick with `git push <remote> <tag>`. It only works in a colocated repository and needs `git`. With several remotes, it asks
for the remote first. There is no `:J` form of this function.

### Remotes

#### `cmd.fetch()`

```lua
cmd.fetch()
```

Runs `jj git fetch`, asking for a remote (or all remotes) when there are several.

#### `cmd.push(opts?)`

```lua
cmd.push(opts?: jj.cmd.push_opts)
```

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `bookmark` | `string` | none | Push only this bookmark (`--bookmark`). |
| `deleted` | `boolean` | `false` | Push deleted bookmarks (`--deleted`). Ignored when `bookmark` is set. |
| `remote` | `string` | none | Push to this remote (`--remote`). |

```lua
cmd.push()
cmd.push({ bookmark = "main", remote = "origin" })
cmd.push({ deleted = true })
```

#### `cmd.open_pr(opts?)`

```lua
cmd.open_pr(opts?: { list_bookmarks?: boolean })
```

Opens the pull or merge request page of a bookmark in your browser. Without options, it uses the bookmark on `@`, or on `@-`. With
`list_bookmarks = true`, it lets you pick from all bookmarks.

```lua
cmd.open_pr({ list_bookmarks = true })
```

#### `cmd.fetch_pr(opts?)`

```lua
cmd.fetch_pr(opts?: { limit?: number })
```

Shows a picker of the open GitHub pull requests (`gh pr list`, `limit` defaults to `100`) and fetches the chosen one from `origin` into
a bookmark named `pr-<number>-<n>`. It needs `gh`, `git` and a colocated repository.

#### `cmd.parse_push_args(args)`

```lua
cmd.parse_push_args(args: string[]): jj.cmd.push_opts|nil, string|nil
```

Parses the arguments of `:J push` into the options of `cmd.push()`. Returns `nil` and an error message when they are invalid.

### Diff

#### `cmd.diff(opts?)`

```lua
cmd.diff(opts?: { current: boolean })
```

With `current = true`, diffs the current file against `@-` with the configured backend. Otherwise shows `@`.

#### `cmd.diff_history(opts?)`

```lua
cmd.diff_history(opts?: { left?: string, right?: string })
```

Opens a history diff between `left` and `right`. Without `opts`, it asks for a `left..right` range. See
[`diff.diff_history_revisions`](#diff-diff-history-revisions-opts).

### Other

#### `cmd.j(args)`

```lua
cmd.j(args: string|string[])
```

What the `:J` command runs. A string is split on whitespace, and quotes keep text together. An empty list runs your default jj command. See [`:J`](./commands#j).

```lua
cmd.j("push main")
cmd.j({ "log", "-r", "all()" })
```

#### `cmd.parse_resolve_args(args)`

```lua
cmd.parse_resolve_args(args: string[]): jj.cmd.resolve.opts|nil, string|nil
```

Parses the arguments of `:J resolve` into the options of `cmd.resolve()`. Returns `nil` and an error message when they are invalid.

#### Plumbing

`cmd.config` is the resolved `cmd` options. `cmd.setup(opts)` and `cmd.register_command()` are called by `jj.setup()`. The keymap helpers
`cmd.merge_keymaps(...)`, `cmd.resolve_keymaps_from_specs(cfg, specs)`, `cmd.terminal_keymaps()` and `cmd.floating_keymaps()` build the
keymap lists of the plugin's buffers and are meant for internal use.

## `jj.diff`

```lua
local diff = require("jj.diff")
```

The backend is `diff.backend` from the configuration, unless a call passes its own `backend`. An unknown backend produces a warning and
falls back to `native`.

### `diff.diff_current(opts?)`

```lua
diff.diff_current(opts?: jj.diff.current_opts)
```

Diffs the current buffer's file against a revision.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `rev` | `string` | `"@-"` (the parent of the buffer's revision in a `jj://` buffer) | Revision to compare with. |
| `path` | `string` | the current buffer | File to diff. |
| `backend` | `string` | `diff.backend` | Backend to use for this call. |
| `origin_win` | `integer` | none | Window ID to reuse for the file. Used by the native backend. |
| `layout` | `"vertical"` or `"horizontal"` | `"vertical"` | Split layout. Native backend only. |

```lua
diff.diff_current()
diff.diff_current({ rev = "main", layout = "horizontal" })
```

### `diff.show_revision(opts)`

```lua
diff.show_revision(opts: jj.diff.revision_opts)
```

Shows what a revision changed, compared with its parent.

| Field | Type | Description |
| --- | --- | --- |
| `rev` | `string` | The revision. Required. |
| `path` | `string` | Limit to one file. Passed to the backend, the built-in backends ignore it. |
| `backend` | `string` | Backend to use for this call. |
| `display` | `"floating"`, `"tab"` or `"split"` | A hint for the backend. The built-in backends ignore it. |

```lua
diff.show_revision({ rev = "qpvuntsm" })
```

### `diff.diff_revisions(opts)`

```lua
diff.diff_revisions(opts: jj.diff.revisions_opts)
```

Diffs two revisions.

| Field | Type | Description |
| --- | --- | --- |
| `left` | `string` | The base revision. Required. |
| `right` | `string` | The target revision. Required. |
| `path` | `string` | Same as `show_revision`. |
| `backend` | `string` | Backend to use for this call. |
| `display` | `"floating"`, `"tab"` or `"split"` | Same as `show_revision`. |

```lua
diff.diff_revisions({ left = "main", right = "@" })
```

### `diff.diff_history_revisions(opts)`

```lua
diff.diff_history_revisions(opts: jj.diff.revisions_opts)
```

A history-aware diff, with the same options as `diff_revisions`. Supported by the `diffview` and `codediff` backends. The `native` backend
shows a warning, and a custom backend without `diff_history_revisions` does nothing.

### `diff.open(kind, opts)`

```lua
diff.open(kind: "current"|"revision"|"revisions"|"history", opts: table)
```

The function the four above call. `kind` selects the backend function. For `"current"`, `"revision"` and `"revisions"`, a backend that does
not implement it falls back to `native`.

### `diff.open_vdiff(opts?)`, `diff.open_hdiff(opts?)`

```lua
diff.open_vdiff(opts?: { rev?: string })
diff.open_hdiff(opts?: { rev?: string })
```

`diff_current` with a vertical or a horizontal layout. These are what `:Jvdiff` and `:Jhdiff` run.

```lua
diff.open_hdiff({ rev = "@--" })
```

### `diff.register_backend(name, impl)`

```lua
diff.register_backend(name: string, impl: jj.diff.BackendImpl)
```

Registers a backend, or replaces one, under `name`. Register it before you call `setup()` or any diff function. Select it with `diff = { backend = name }` or the `backend` option of a call. Every
function of `impl` is optional and receives the options table of the matching call:

| Function | Receives | Called by |
| --- | --- | --- |
| `diff_current(opts)` | `jj.diff.current_opts` | `diff_current` |
| `show_revision(opts)` | `jj.diff.revision_opts` | `show_revision` |
| `diff_revisions(opts)` | `jj.diff.revisions_opts` | `diff_revisions` |
| `diff_history_revisions(opts)` | `jj.diff.revisions_opts` | `diff_history_revisions` |

```lua
require("jj.diff").register_backend("difftastic", {
  show_revision = function(opts)
    vim.cmd.tabnew()
    vim.fn.jobstart({ "jj", "show", "-r", opts.rev, "--tool", "difft" }, { term = true })
  end,
})

require("jj").setup({ diff = { backend = "difftastic" } })
```

### Plumbing

`diff.config` is the resolved `diff` options. `diff.setup(cfg)` loads the built-in backends and `diff.register_command()` creates `:Jdiff`,
`:Jhdiff` and `:Jvdiff`. `jj.setup()` calls both.

## `jj.picker`

```lua
local picker = require("jj.picker")
```

Every picker uses Snacks, or `vim.ui.select()` when `picker.snacks` is `false`, see [`picker`](../config/#picker). None takes arguments.
They are described in [Pickers](../features/pickers).

| Function | What it lists | On confirm |
| --- | --- | --- |
| `picker.status()` | The files changed in `@`, with a diff preview | Opens the file. `<C-d>` in Snacks also runs `:Jdiff`. |
| `picker.file_history()` | The revisions that changed the current file | Edits the revision with `jj edit --ignore-immutable`. |
| `picker.conflict()` | The revisions of `conflicts()` | Resolves it, using `cmd.resolve_strategies`. `<C-e>` in Snacks edits it. |
| `picker.conflict_sections()` | Each conflict marker in the conflicted files of `@` | Opens the file at the marker. |

```lua
vim.keymap.set("n", "<leader>gj", require("jj.picker").status, { desc = "JJ changed files" })
```

### `picker.resolve_conflict(item, on_exit?)`

```lua
picker.resolve_conflict(item: { rev: string }|nil, on_exit?: fun(exit_code: number))
```

Resolves the revision `item.rev` the way the conflict picker does, applying `cmd.resolve_strategies`.

### Plumbing

`picker.config` is the resolved `picker` options and `picker.setup(opts)` is called by `jj.setup()`.

## `jj.file`

```lua
local file = require("jj.file")
```

A `path` is `"%"` (the current file), an absolute path or a path relative to the directory the function [runs in](./commands#which-repository-a-command-runs-in). The file encoding, byte order mark and
line endings are preserved.

### `file.read_target(opts?)`

```lua
file.read_target(opts?: { rev?: string, path?: string })
```

Replaces the content of the current buffer with the file as it was in a revision, as an undoable change. This is `:Jread`.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `rev` | `string` | `"@"` | The revision. |
| `path` | `string` | `"%"` | The file. |

```lua
file.read_target({ rev = "main", path = "lua/jj/init.lua" })
```

### `file.open_target(opts?)`

```lua
file.open_target(opts?: jj.file.open_target_opts)
```

Opens the file in a `jj://<change_id>/<path>` buffer. This is `:Jedit`, `:Jtabedit`, `:Jsplit` and `:Jvsplit`.

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `rev` | `string` | `"@"` | The revision. |
| `path` | `string` | `"%"` | The file. |
| `split` | `"current"`, `"horizontal"`, `"vertical"` or `"tab"` | `"current"` | Where to open it. |

```lua
file.open_target({ rev = "trunk()", path = "%", split = "vertical" })
```

### `file.get_file_content(rev, path, enc?)`

```lua
file.get_file_content(rev: string, path: string, enc?: jj.file.enc)
  -> lines: string[], had_eol: boolean, ok: boolean, used_enc: jj.file.enc, absent: boolean
```

Reads the file synchronously (`jj file show`). `path` must be relative to the working directory. `enc` is detected from the content when
omitted. `ok` is `false` on failure, and `absent` is `true` when the file does not exist in that revision.

### `file.write_revision_file(buf, change_id, rel_path, force)`

```lua
file.write_revision_file(buf: integer, change_id: string, rel_path: string, force: boolean)
```

Writes the lines of `buf` into the file of a revision with `jj diffedit`, without touching the working copy. Immutable revisions are
refused unless `force` is `true`. It is what `:w` and `:w!` call in a `jj://` buffer.

### `file.get_buf_encoding(buf)`, `file.set_buf_encoding(buf, enc)`

```lua
file.get_buf_encoding(buf: integer): jj.file.enc
file.set_buf_encoding(buf: integer, enc: jj.file.enc)
```

Read or set the encoding of a buffer. `jj.file.enc` is a table with `fenc` (the `'fileencoding'`, `""` for UTF-8), `bomb` (`boolean`) and `ff`
(`"unix"`, `"dos"` or `"mac"`).

### `file.register_command()`

Creates `:Jread`, `:Jedit`, `:Jtabedit`, `:Jsplit` and `:Jvsplit` and the autocommand that reloads `jj://` buffers. Called by `jj.setup()`.

## `jj.annotate`

```lua
local annotate = require("jj.annotate")
```

Both functions work on the current buffer, a file or a `jj://` buffer, and take no argument.

### `annotate.file()`

Opens a scroll-bound split to the left with the change ID, author and date of every line. `<CR>` on a line opens the diff of that change in a tab.
This is `:J annotate`.

### `annotate.line()`

Shows the annotation and the description of the change for the cursor line in a tooltip. Calling it again while the tooltip is open focuses it. This is
`:J annotate_line`.

```lua
vim.keymap.set("n", "<leader>ja", require("jj.annotate").file, { desc = "JJ annotate file" })
vim.keymap.set("n", "<leader>jA", require("jj.annotate").line, { desc = "JJ annotate line" })
```

## `jj.browse`

```lua
local browse = require("jj.browse")
```

### `browse.browse(opts?)`

```lua
browse.browse(opts?: { line1?: number, line2?: number, range?: number, args?: string, fargs?: string[] })
```

Opens the current file on the Git host of a remote. This is `:Jbrowse`, which passes its own command table, see [`:Jbrowse`](./commands#jbrowse).

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `range` | `number` | none | A value above `0` means that `line1` and `line2` are an explicit range. |
| `line1` | `number` | cursor line | First line. |
| `line2` | `number` | cursor line | Last line. |
| `args` | `string` | none | The revset. Takes precedence over `fargs`. |
| `fargs` | `string[]` | none | The first item is used as the revset. |

Without a revset it uses `@` and walks back to a commit that exists on the remote.

```lua
browse.browse()
browse.browse({ args = "main" })
browse.browse({ range = 2, line1 = 10, line2 = 20 })
```

### `browse.register_command()`

Creates `:Jbrowse`. Called by `jj.setup()`.

## Other modules

Modules not listed here, such as `jj.utils`, `jj.core.*`, `jj.ui.*`, `jj.cmd.log` and `jj.picker.snacks`, are internal and may change without notice.
