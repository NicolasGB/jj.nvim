# Annotate

See which change last touched each line of a file, who made it and when, then jump to the diff of that change. It is the equivalent of `git blame`, built on [`jj file annotate`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-file-annotate).

<video class="demo" src="/demos/annotate.mp4" autoplay loop muted playsinline></video>

## Usage

### Annotate the whole file

1. Open a file and run `:J annotate`.
2. A narrow window opens on the left. Each line shows the short change ID, the author and the date of the change that last modified the matching line of the file. Change IDs have a color each, so you can spot the lines that belong together.
3. The two windows are bound with `scrollbind`, so they scroll together. Move around in the annotation window.
4. Press `<CR>` on an annotation line to open the diff of that change, restricted to the file, in a new tab. The tab closes by itself when you leave it.
5. Close the annotation window (`:q`) when you are done. The scroll binding of the source window is restored.

### Annotate a single line

<video class="demo" src="/demos/annotate-line.mp4" autoplay loop muted playsinline></video>

Often you only want to know who changed one line. Put the cursor on it and run `:J annotate_line`. A floating tooltip shows the change ID, the author, the time and the full description of the change that last touched that line. It is a quick "who wrote this and why" without leaving your buffer.

Run it again while the tooltip is open to move the cursor into it.
It is worth a keymap of its own, for example `<leader>bl` for "JJ blame":

```lua
vim.keymap.set("n", "<leader>bl", require("jj.annotate").line, { desc = "JJ blame" })
```

### Annotate an older version

`:J annotate` and `:J annotate_line` also work in a `jj://` buffer (see [Files at any revision](./files)). The file is annotated as it is **in that revision**, so you can walk back in history: open `:Jedit @--:%`, annotate it, press `<CR>` on a line, and repeat.

## Keymaps

These keys are available in the annotation window. They are not configurable.

| Key | Mode | Action |
| --- | --- | --- |
| `<CR>` | Normal, Visual | Open the diff of the change on the current annotation line in a new tab |

## Command

```vim
:J annotate        " annotate the whole file in a vertical split
:J annotate_line   " annotate the current line in a floating window
```

## Lua API

```lua
local annotate = require("jj.annotate")

annotate.file() -- same as :J annotate
annotate.line() -- same as :J annotate_line

vim.keymap.set("n", "<leader>ja", annotate.file, { desc = "JJ annotate file" })
vim.keymap.set("n", "<leader>bl", annotate.line, { desc = "JJ blame" })
```

## Configuration

There is no option for this feature. The annotation uses your colorscheme's `Delimiter`, `String` and `PreProc` colors, and each change ID gets a color derived from its value.

## Related

- [Files at any revision](./files)
- [Log buffer](./log)
