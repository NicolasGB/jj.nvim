# Demo recordings

The videos in `docs/public/demos` are recorded with [VHS](https://github.com/charmbracelet/vhs).
Each demo is a `.tape` script in `tapes/`, so every video can be regenerated when the UI changes.

```sh
docs/demo/record.sh          # record every tape
docs/demo/record.sh rebase   # record tapes/rebase.tape only
```

## How it works

| File | Role |
| --- | --- |
| `start.sh` | Creates a fresh repository in a temporary directory and opens Neovim in it. Neovim, jj and git are isolated from your own configuration. |
| `fixture.sh` | Builds the demo repository: a small Python CLI with a pushed `main`, a feature stack, an independent fix and a dirty working copy. Change IDs and timestamps are fixed, so every recording shows the same graph. |
| `init.lua` | Neovim config mirroring a real setup (everforest, lualine, ui2 cmdline, [snacks.nvim](https://github.com/folke/snacks.nvim) notifier). Loads jj.nvim from this repository with its default config, and [screenkey.nvim](https://github.com/NStefan002/screenkey.nvim) to show the keys pressed. Plugins are cloned into `.deps/`. |
| `jj-config.toml` | The jj config used during recordings. |
| `tapes/_settings.tape` | Font, size and speed shared by every tape. |

## Per-demo variations

Some demos need more than the base fixture or default config. Prefix the command in the tape:

```
Type "JJ_DEMO_SCENARIO=conflict JJ_DEMO_SETUP=diffview bash start.sh src/weather/cli.py" Enter
```

- `scenarios/<name>.sh` runs inside the demo repository after `fixture.sh` (add a conflict, a tag, ...).
- `setups/<name>.lua` returns `{ deps = { ... }, config = { ... }, after = function() end }`: extra plugins to clone,
  options passed to `require("jj").setup()`, and code to run after it.

## Rehearsing a demo

Run `bash docs/demo/start.sh src/weather/cli.py` to get the exact environment a tape sees, and try the key
sequence by hand before writing it down. Add `Screenshot screenshots/<name>.png` lines to a tape to check
specific frames without watching the whole video.
