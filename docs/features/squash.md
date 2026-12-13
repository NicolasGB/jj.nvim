# Squash

Squash moves the changes of one or more revisions into another revision. In the log buffer it is a small mode: pick the revision to squash, move the cursor to the destination, and confirm. Under the hood it runs [`jj squash`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-squash).

<video class="demo" src="/demos/squash.mp4" autoplay loop muted playsinline></video>

## Usage

1. Open the log with `:J log` and put the cursor on the revision you want to squash.
2. Press `s` to enter squash mode. The revision is highlighted as selected.
3. Move the cursor to the destination revision. It is highlighted as the target, and the highlight follows the cursor.
4. Press `<CR>` to squash the selected revision into the target, or `<Esc>` / `<C-c>` to cancel.

The plugin runs `jj squash -f <selected> -t <target>`. By default the description of the destination is kept and the descriptions of the squashed revisions are dropped. You can change this, see [Keep or combine descriptions](#keep-or-combine-descriptions). When the command succeeds, the log is refreshed.

Press `<S-CR>` instead of `<CR>` to squash into an immutable destination. This adds `--ignore-immutable`. See [Concepts](../guide/concepts#the-shift-convention) if your terminal does not send `<S-CR>`.

### Select several revisions

Select a range of revisions in visual mode (`V`), then press `s`. All the selected revisions are squashed into the target in one command. The selection is highlighted until you confirm or exit the mode.

### Choose what to squash

Press `is` instead of `s` to start an interactive squash. Move to the destination and press `<CR>` (or `<S-CR>`) as usual. The plugin then runs `jj squash --interactive` in a floating terminal, where you pick the files or hunks to move with jj's diff editor. When you confirm, the log is refreshed. If you quit the editor, nothing changes and the squash mode ends.

When descriptions are combined (see below), the description editor can open once you confirmed the diff editor. Descriptions are only combined for the revisions you squashed entirely, since those are abandoned: a revision you moved only part of keeps its own description, and nothing is asked. Write the editor to set the combined description: the squash and the new description then count as a single step, so one undo reverts both (unless something else changed in the repository while the editor was open: then they stay two steps). Closing it without writing cancels the squash: only the squash itself is undone, so anything else that changed in the meantime (for example edits to your files) is kept.

### Quick squash

When the destination is simply the parent, skip the mode:

- `<S-s>` squashes the revision under the cursor into its parent. It asks for confirmation first, which you can turn off in [Configuration](#configuration).
- `<S-i><S-s>` does the same through `jj squash --interactive` in a floating terminal, with no extra confirmation.

Both run `jj squash -r <rev> --ignore-immutable`. By default the parent's description is kept. Immutability is always ignored, so be careful when the cursor is on a revision that is already pushed.

- `gs` is a quick squash into the parent with the opposite description behaviour, see below. It asks for confirmation like `<S-s>`, before the description editor opens.

### Keep or combine descriptions

When revisions are squashed, jj has to decide what happens to their descriptions. The plugin supports two behaviours.

**Keep the destination description** (the default). Only the description of the destination is kept. The descriptions of the squashed revisions are dropped. Nothing is ever asked. If the destination has an empty description, the result has an empty description too, even when the squashed revision had one.

**Combine descriptions.** The descriptions of the squashed revisions and of the destination are combined, using the plugin's own description editor when there is a choice to make:

- If only one of the involved revisions has a description, it is kept without asking. Squashing a described revision into a destination with an empty description keeps the description of the source.
- If more than one of them has a description, the description editor opens, the same one as [describe](./describe). It is pre-filled with the description of the destination, then the ones of the squashed revisions. Edit the result and write the buffer (`:w`) to run the squash. Close the editor without writing to cancel the squash. Lines starting with `JJ:` are removed. jj never opens its own editor.

The default behaviour is set in [Configuration](#configuration). It applies to squash mode, interactive squash mode, the quick squash keys, `:J squash` and the Lua `squash()`.

Every squash key has an alternative that does the opposite of what is configured, for that one squash only:

- In squash mode, press `m` instead of `<CR>`, or `<S-m>` instead of `<S-CR>` (which also ignores immutability).
- In the log buffer, press `gs` instead of `<S-s>`.
- Quick interactive squash also has an opposite variant, but it has no key by default. You can bind one in [Configuration](#configuration).

So with the default configuration, `m` and `gs` combine the descriptions. If you configured jj.nvim to combine, they keep the destination description instead. The descriptions shown by which-key (`g?`) tell which behaviour each key has with your configuration.

## Keymaps

In the log buffer:

| Key | Action |
| --- | --- |
| `s` | Start squash mode (normal and visual) |
| `is` | Start interactive squash mode (normal and visual) |
| `<S-s>` | Quick squash into the parent |
| `gs` | Quick squash into the parent, with the opposite description behaviour |
| `<S-i><S-s>` | Quick interactive squash into the parent |

Inside squash mode (also used by interactive squash):

| Key | Action |
| --- | --- |
| `<CR>` | Squash into the revision under the cursor |
| `<S-CR>` | Same, ignoring immutability |
| `m` | Same as `<CR>`, with the opposite description behaviour |
| `<S-m>` | Same as `<S-CR>`, with the opposite description behaviour |
| `<Esc>`, `<C-c>` | Leave squash mode |

To remap these keys, see [Keymaps](../config/keymaps#squash-mode).

## Command

```vim
:J squash [options]
```

With no options, `:J squash` squashes the working copy (`@`) into its parent, like jj, and refreshes the log if it is open. The descriptions follow the default behaviour, see [Keep or combine descriptions](#keep-or-combine-descriptions) and [Configuration](#configuration). jj never opens its own editor: when a description has to be chosen, the plugin's description editor opens, or nothing is asked.

| Option | Effect |
| --- | --- |
| `-r`, `--revision <rev>` | Squash the revision into its parent. Cannot be used with `-f` or `-t`. |
| `-f`, `--from <revset>` | Revisions to squash, default `@`. Can be repeated. |
| `-t`, `--into`, `--to <rev>` | Destination, default `@`. |
| `-i`, `--interactive` | Pick the changes to move in a floating terminal. |
| `--ignore-immutable` | Allow squashing into or from an immutable revision. |
| `--combine` | Combine the descriptions for this squash. |
| `-u`, `--use-destination-message` | Keep the description of the destination for this squash. |
| `-m`, `--message <text>` | Use this description. Nothing is asked. Quote it if it has spaces. Like in jj, it also works with `-i`, and then replaces the description of the destination even if only some changes are moved. |

The long options also accept the `--option=value` form. Without `--combine` or `-u`, the default behaviour applies. `--combine` is the only option that jj does not have.

Conflicting options (for example `-m` with `--combine` or `-u`, or `--combine` with `-u`), unknown options, filesets and missing values show an error and nothing is run.

```vim
:J squash
:J squash --combine
:J squash -f abc -t xyz -u
:J squash -r abc --ignore-immutable
:J squash -m "fix: handle empty input"
:J squash -i
```

## Lua API

```lua
-- Same as :J squash
require("jj.cmd").squash()

-- Squash two revisions into a third, combining the descriptions
require("jj.cmd").squash({ from = "abc", into = "xyz", combine = true })

-- Squash abc into its parent with a given description
require("jj.cmd").squash({ revision = "abc", message = "fix: handle empty input" })
```

The options table is optional and goes through the same flow as the log buffer and `:J squash`. The log is refreshed only if it was open.

| Option | Effect |
| --- | --- |
| `revision` | Squash this revset into its parent. Cannot be used with `from` or `into`. |
| `from` | Revset to squash, default `@`. |
| `into` | Destination, default `@`. |
| `interactive` | Pick the changes in a floating terminal. |
| `combine` | `true` combines the descriptions, `false` keeps the destination's, unset uses the default behaviour. |
| `message` | Description of the result. Nothing is asked. It takes precedence over `combine`. |
| `ignore_immutable` | Allow immutable revisions. |

## Configuration

```lua
require("jj").setup({
  cmd = {
    -- Ask before quick squash (and other immediate destructive keymaps).
    confirm_destructive_actions = true,
    squash = {
      -- "destination": keep the description of the destination (jj squash -u).
      -- "combine": combine the descriptions, in the description editor when several exist.
      description_mode = "destination",
    },
    keymaps = {
      log = {
        squash = "s",
        squash_interactive = "is",
        quick_squash = "<S-s>",
        quick_interactive_squash = "<S-i><S-s>",
        quick_squash_alt = "gs", -- quick squash with the opposite description behaviour
        -- quick_interactive_squash_alt = nil, -- unbound by default, set a key to use it
        squash_mode = {
          into = "<CR>",
          into_immutable = "<S-CR>",
          into_alt = "m", -- like into, with the opposite description behaviour
          into_immutable_alt = "<S-m>", -- like into_immutable, with the opposite behaviour
          exit_mode = { "<Esc>", "<C-c>" },
        },
      },
    },
  },
  highlights = {
    log = {
      -- Colors of the selected revisions and of the target while the mode is active.
      selected = { bg = "#3d2c52", ctermbg = "DarkMagenta" },
      targeted = { fg = "#5a9e6f", ctermfg = "Green" },
    },
  },
})
```

The `highlights.log` colors are shared by the squash, [rebase and duplicate](./rebase) modes. `selected` colors the revisions you picked and `targeted` the revision under the cursor.

## Related

- [Log buffer](./log)
- [Rebase and duplicate](./rebase)
- [Split](./split)
