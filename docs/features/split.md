# Split

Split turns one revision into two. You pick which changes stay in the first revision and jj puts the rest in a second one. Press `<C-s>` in the log buffer, or run `:J split`. It wraps [`jj split`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-split).

<video class="demo" src="/demos/split.mp4" autoplay loop muted playsinline></video>

## Usage

1. In the log buffer, put the cursor on the revision to split and press `<C-s>`.
2. A floating terminal opens and runs `jj split -r <rev>`. In jj's built-in interactive diff editor, move to a file, press `<Space>` to include it in the first revision, and press `c` to confirm. Press `q` to abort.
3. jj may open your editor to write the description of the new revision.
4. The floating terminal closes and the log is refreshed. If you aborted, the plugin warns that the split was cancelled and nothing changes.

The selected changes end up in the first revision (the parent). The rest stay in the second one, which keeps the change ID of the original revision.

Some details:

- If the revision is empty, there is nothing to split: the plugin only shows a notification.
- If the revision is immutable, the plugin asks for confirmation and then adds `--ignore-immutable`.
- The terminal is always floating. It is a real terminal, so every key goes to the diff editor.

## Use an external diff editor

jj decides which tool shows the changes, with its [`ui.diff-editor`](https://jj-vcs.github.io/jj/latest/config/#editing-diffs) setting. Because the split runs inside a Neovim terminal, any terminal tool works: set it in your jj config and `<C-s>` will use it.

For example, to use [hunk.nvim](https://github.com/julienvincent/hunk.nvim), install the plugin and add this to your jj config:

```toml
[ui]
diff-editor = ["nvim", "-c", "DiffEditor $left $right $output"]
```

jj then starts a second Neovim with hunk.nvim inside the floating terminal. Check the hunk.nvim README for the current instructions.

The same setting applies to interactive squash and to `jj split` run from the `:J` command.

## Keymaps

| Key | Action |
| --- | --- |
| `<C-s>` | Split the revision under the cursor |

To remap this key, see [Keymaps](../config/keymaps#log-buffer).

## Command

```vim
:J split [rev] [filesets...] [options]
```

The first argument that is not an option is the revision (default `@`). The following ones are filesets. A fileset limits the files offered for the first revision.

| Option | Effect |
| --- | --- |
| `--parallel` | Create two sibling revisions instead of a parent and a child. |
| `--message <text>` | Description of the first revision. Quote it if it has spaces. |
| `--ignore-immutable` | Allow splitting an immutable revision. |
| `--fileset <fileset>` | Add a fileset. Can be repeated. |

Unknown options show a warning and do nothing.

```vim
:J split                          " split @
:J split knltnxnu                 " split a specific revision
:J split knltnxnu src/weather/api.py   " only offer api.py
:J split @ --parallel
:J split @ --message "first half"
```

## Lua API

`require("jj.cmd").split(opts)` takes a table with these optional fields:

| Field | Type | Description |
| --- | --- | --- |
| `rev` | `string` | Revision to split (default `@`). |
| `message` | `string` | Description of the first revision. |
| `filesets` | `string[]` | Filesets to include in the split. |
| `ignore_immutable` | `boolean` | Ignore immutability. |
| `parallel` | `boolean` | Create parallel revisions. |
| `on_exit` | `fun(exit_code: number)` | Called when the command exits. |

```lua
local cmd = require("jj.cmd")

cmd.split()                                  -- split @
cmd.split({ rev = "knltnxnu" })
cmd.split({
  rev = "knltnxnu",
  filesets = { "src/weather/api.py" },
  message = "feat(api): add units",
  parallel = true,
  on_exit = function(code)
    if code == 0 then
      vim.notify("split done")
    end
  end,
})
```

## Configuration

Split has no options of its own besides the keymap:

```lua
require("jj").setup({
  cmd = {
    keymaps = {
      log = {
        split = "<C-s>",
      },
    },
  },
})
```

## Related

- [Log buffer](./log)
- [Squash](./squash)
