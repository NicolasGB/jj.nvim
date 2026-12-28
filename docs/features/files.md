# Files at any revision

Open, read or edit a file as it was in any revision, without touching your working copy. Use it to look at an older version, compare it with what you have now, or fix a file in a change that is not checked out.

<video class="demo" src="/demos/files.mp4" autoplay loop muted playsinline></video>

## Usage

Every command takes a **target** of the form `<rev>:<path>`:

| Target | Meaning |
| --- | --- |
| `main:src/weather/cli.py` | `src/weather/cli.py` in `main` |
| `@--:%` | The file of the current buffer, two commits behind `@` |
| `qu:%` | Same, using a change ID prefix |
| `vnq` | No colon: the file of the current buffer in that revision |
| (nothing) | The file of the current buffer in `@` |

- `<rev>` is any [revset](https://jj-vcs.github.io/jj/latest/revsets/) that resolves to a single revision.
- `<path>` is relative to the directory Neovim runs in, or absolute. `%` stands for the file of the current buffer. When the current buffer is itself a `jj://` buffer, `%` is the path it shows, so you can hop between revisions of the same file.
- Press `<Tab>` after `<rev>:` to complete the files that exist in that revision.

### Compare two versions

1. Open a file, for example `src/weather/cli.py`.
2. Run `:Jedit main:%` to see it as it is in `main`.
3. Run `:Jvsplit @--:%` to open another revision next to it, and read both side by side. For a real diff, run `:diffthis` in each window.

### Jedit, Jsplit, Jvsplit and Jtabedit

These four commands open the target in a new `jj://` buffer. They only differ in where the buffer goes:

| Command | Opens in |
| --- | --- |
| `:Jedit <target>` | The current window |
| `:Jsplit <target>` | A horizontal split |
| `:Jvsplit <target>` | A vertical split |
| `:Jtabedit <target>` | A new tab |

### Jread

`:Jread <target>` loads the file content into the **current** buffer, replacing everything in it. It works like `:read` for a revision, and is undoable with `u`. The buffer is marked as modified, nothing is written until you run `:w`. This is handy to revert a file to an older version: `:Jread main:%`.

### The jj:// buffer

A `jj://` buffer is named `jj://<change_id>/<path>`, for example `jj://ztnvrxlv/src/weather/cli.py`. The revision is always resolved to its change ID, so the name stays stable when you rewrite the change. The filetype is detected from the path, and the buffer is listed like any other file. Run `:e` to reload its content.

### Writing back

Run `:w` in a `jj://` buffer to write your edits **into that revision**. The plugin uses [`jj diffedit`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-diffedit) under the hood, so the change is rewritten and its descendants are rebased, and your working copy is left alone (unless the revision is `@`, or one of its ancestors).

- Immutable revisions are read-only: the buffer is not modifiable, and `:w` fails with `Cannot write to immutable revision`.
- If the revision was rewritten since you opened the buffer (a divergent revision, for example), the write is refused. Open the file again with `:Jedit`.

::: tip
`:w` never creates a file named `jj://...` on disk. It is intercepted by the plugin.
:::

## Command

```vim
:Jedit main:src/weather/cli.py   " a file in main, current window
:Jedit @--:%                     " the current file, two commits behind @
:Jvsplit qu:%                    " the current file in change qu..., vertical split
:Jsplit vnq                      " no path: current file in vnq..., horizontal split
:Jtabedit main:README.md         " new tab
:Jread @-:%                      " replace the buffer with the parent's version
```

## Lua API

```lua
local file = require("jj.file")

-- Replace the current buffer with the content of a file at a revision.
file.read_target({ rev = "main", path = "src/weather/cli.py" })

-- Open a file at a revision in a new jj:// buffer.
file.open_target({ rev = "@--", path = "%", split = "vertical" })
```

| Option | Applies to | Default | Description |
| --- | --- | --- | --- |
| `rev` | both | `"@"` | Revision to read the file from. |
| `path` | both | `"%"` | `%`, an absolute path, or a path relative to the directory the command [runs in](../reference/commands#which-repository-a-command-runs-in). |
| `split` | `open_target` only | `"current"` | `"current"`, `"horizontal"`, `"vertical"` or `"tab"`. |

`read_target` runs asynchronously.

## Keymaps

This feature has no default keymaps. Bind the commands yourself, for example:

```lua
vim.keymap.set("n", "<leader>jo", ":Jvsplit @-:%<CR>", { desc = "Open the file as of the parent" })
```

## Configuration

There is no option for this feature.

## Related

- [Annotate](./annotate) works on `jj://` buffers too.
- [Diff](./diff) compares your working copy with other revisions.
