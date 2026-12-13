# Resolve conflicts

jj records conflicts inside revisions instead of stopping your work, so a rebase can leave a conflicted revision in the middle of a stack. jj.nvim marks those revisions in the log and lets you resolve them with a single key, using the merge tool of your choice. See the [jj conflicts documentation](https://jj-vcs.github.io/jj/latest/conflicts/) for how jj models them.

<video class="demo" src="/demos/conflicts.mp4" autoplay loop muted playsinline></video>

## Usage

1. Open the log with `:J log`. Conflicted revisions are marked by jj with a conflict symbol and a `(conflict)` label.
2. Move the cursor to the conflicted revision, for example with `gj` and `gk`.
3. Press `gr`. jj.nvim runs `jj resolve --revision <rev>` in a floating terminal.
4. Resolve the conflict in the merge tool and quit it.
5. When the tool exits successfully, jj.nvim shows `Successfully resolved <rev>` and reloads the log.

If the revision under the cursor has no conflicts, `gr` only shows an informational message.

::: tip
The floating terminal is interactive, so terminal merge tools such as `:builtin` or `vimdiff` work in it. A tool that opens its own window can run outside Neovim as an external strategy, see [Configuration](#configuration).
:::

## Keymaps

These keymaps are available in the log buffer.

| Key | Action |
| --- | --- |
| `gr` | Resolve the conflicts of the revision under the cursor |

To remap this key, see [Keymaps](../config/keymaps#log-buffer).

## Command

`:J resolve` resolves conflicts without going through the log. It runs `jj resolve` for the revision you give, or for `@` by default. Like `gr`, it uses your [resolve strategies](#resolve-strategies).

```vim
:J resolve
:J resolve -r xxwrnmtm
:J resolve --tool :builtin
:J resolve --tool meld --external src/weather/cli.py
```

| Argument | Effect |
| --- | --- |
| `-r <rev>`, `--revision <rev>` | Revision to resolve. Defaults to `@`. |
| `--tool <name>` | Merge tool passed to `jj resolve --tool`. Can be given once. |
| `--external`, `--ext` | Do not use a floating terminal. The command runs in the background and jj.nvim reports its output. |
| any other argument | A fileset to resolve. The default is every conflicted file. |

Any other option that starts with `--` is rejected with an `Unknown option` error.

## Lua API

```lua
require("jj.cmd").resolve({
  rev = "xxwrnmtm",              -- default: "@"
  filesets = { "src/weather/cli.py" }, -- default: every conflicted file
  args = { "--tool", ":builtin" }, -- extra arguments for jj resolve
  external = false,              -- run without a floating terminal
  on_exit = function(exit_code)
    print("resolve exited with " .. exit_code)
  end,
})
```

With `external = true`, `on_exit` receives `0` when the command succeeds and `1` when it fails.

## Resolve strategies

A resolve strategy is a named way to run `jj resolve`, for example with a given merge tool. You define them in your [configuration](#configuration). `gr`, `:J resolve` and the [conflict picker](#pickers) use the list:

- With no strategy, they run `jj resolve` with your jj configuration (`ui.merge-editor`) in a floating terminal.
- With one strategy, they run it directly.
- With several strategies, they ask you to choose one with `vim.ui.select`.

## Pickers

Two pickers help you find conflicts. They are Lua functions without default keymaps, see [Pickers](./pickers) for the picker setup.

```lua
vim.keymap.set("n", "<leader>jc", require("jj.picker").conflict, { desc = "JJ conflicts" })
vim.keymap.set("n", "<leader>jC", require("jj.picker").conflict_sections, { desc = "JJ conflict sections" })
```

- `picker.conflict()` lists the conflicted revisions (`conflicts()` revset). Selecting one resolves it with the same strategies as `gr`. With snacks.nvim, `<C-e>` edits the highlighted revision instead of resolving it.
- `picker.conflict_sections()` lists every conflict marker in the files of the current revision (`@`), as `path:line`. Selecting one jumps to it.

Both fall back to `vim.ui.select` when snacks.nvim is not used. They show an informational message when there is nothing to list.

## Configuration

Each entry of `resolve_strategies` has a `name`, optional `args` appended to `jj resolve`, and an optional `external` flag:

```lua
require("jj").setup({
  cmd = {
    resolve_strategies = {
      { name = "builtin", args = { "--tool", ":builtin" } },
      { name = "meld", args = { "--tool", "meld" }, external = true },
      { name = "ours", args = { "--tool", ":ours" }, external = true },
    },
  },
})
```

Use `external = true` for tools that do not need a terminal: a GUI such as `meld`, or jj's non-interactive tools `:ours` and `:theirs`, which pick a side without asking anything. Terminal tools, including `:builtin`, need the floating terminal, so leave `external` unset for them. See the [merge tools documentation](https://jj-vcs.github.io/jj/latest/config/#3-way-merge-tools-for-conflict-resolution) to configure your own tools.

The defaults:

```lua
require("jj").setup({
  cmd = {
    resolve_strategies = {}, -- no strategy, jj uses ui.merge-editor
    keymaps = {
      log = {
        resolve = "gr",
      },
    },
  },
})
```

## Related

- [Log buffer](./log)
- [Pickers](./pickers)
- [Rebase](./rebase), the usual way to create a conflict
