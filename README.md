<h1 align="center">
  <img src="assets/jj-nvim-logo-nord.png" alt="jj.nvim logo" width="200">
  <br>
  jj.nvim
</h1>

<p align="center">
  <a href="https://jj.nicolasgb.com"><b>Documentation</b></a> ·
  <a href="https://jj.nicolasgb.com/guide/quick-start">Quick start</a> ·
  <a href="https://jj.nicolasgb.com/config/">Configuration</a>
</p>

⚠️ **WORK IN PROGRESS** ⚠️

> **Note:** This project is pre-v1. Breaking changes may occur in the configuration, API, and features until v1.0.0 is released.

`jj.nvim` brings [Jujutsu (jj)](https://github.com/jj-vcs/jj) to Neovim. Run any jj command with `:J`, and work from a log buffer where a single key describes, squashes, rebases, splits, diffs or pushes the revision under your cursor. It is jj without leaving your editor.

![Demo](assets/demo.gif)

## Features at a glance

- [Log buffer](https://jj.nicolasgb.com/features/log): the hub: browse history, preview change summaries, change the revset
- [Describe](https://jj.nicolasgb.com/features/describe): Git-style commit message editor, plus `commit`
- [Changes](https://jj.nicolasgb.com/features/changes): create, edit and abandon changes, undo and redo
- [Status](https://jj.nicolasgb.com/features/status): changed files with open, diff and restore
- [Diff](https://jj.nicolasgb.com/features/diff): native, diffview.nvim and codediff.nvim backends, revision ranges
- [Squash](https://jj.nicolasgb.com/features/squash) and [split](https://jj.nicolasgb.com/features/split): interactive, from the log
- [Rebase](https://jj.nicolasgb.com/features/rebase): rebase and duplicate with a live preview of the destination
- [Conflicts](https://jj.nicolasgb.com/features/conflicts): resolve interactively or with an external tool
- [Bookmarks, tags](https://jj.nicolasgb.com/features/bookmarks) and [remotes](https://jj.nicolasgb.com/features/remotes): manage them, open a PR/MR, browse a file on the remote
- [Files at a revision](https://jj.nicolasgb.com/features/files) and [annotate](https://jj.nicolasgb.com/features/annotate): read old files, blame and line history
- [Pickers](https://jj.nicolasgb.com/features/pickers): status, file history and conflicts with snacks.nvim or `vim.ui.select()`
- [Configuration](https://jj.nicolasgb.com/config/), [keymaps](https://jj.nicolasgb.com/config/keymaps), [commands](https://jj.nicolasgb.com/reference/commands) and [Lua API](https://jj.nicolasgb.com/reference/lua-api)

## Installation

Requires Neovim 0.11+ and [jj](https://github.com/jj-vcs/jj) in your `PATH`.

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "nicolasgb/jj.nvim",
  version = "*", -- latest stable release; use `branch = "main"` for the latest changes
  config = function()
    require("jj").setup({})
  end,
}
```

`setup()` is required, even with an empty table. See the [installation page](https://jj.nicolasgb.com/guide/installation) for other plugin managers and optional dependencies (snacks.nvim, diffview.nvim, codediff.nvim).

## Quick start

Open Neovim inside a jj repository, then:

- `:J log` opens the log. `gj` and `gk` move between revisions.
- `<S-k>` shows a summary of the revision, `<S-d>` diffs it.
- `d` describes it, `n` creates a new change on top of it.
- `:J status` lists the changed files. `q` closes any of these buffers.

Commands run in the repository of the current file, even when Neovim was started in another one. The log can also be opened on any repository, from the command or from Lua:

```lua
require("jj.cmd").log({ cwd = "~/notes" }) -- any directory inside the repository, absolute or relative
require("jj.cmd").status({ cwd = "~/notes" })
```

`:J -R ~/notes log` does the same from the command line (`-R` must come first). Once open, the log keeps its repository for all its actions, even if Neovim's directory changes.

Read the [quick start](https://jj.nicolasgb.com/guide/quick-start) for the full tour.

## Contributing

This is an early-stage project. Contributions are welcome, but please be aware that the API and features are likely to change significantly.

## Documentation

The full documentation is at <https://jj.nicolasgb.com>. Its sources live in `docs/`; to regenerate the demo videos, see [docs/demo/README.md](docs/demo/README.md).

## FAQ

- Telescope Support? Planned but I don't use it, it's already thought of by design, will implement it at some point or if someone submits a PR I'll accept it gladly.

## License

[MIT](License)

## Support

If `jj.nvim` improves your workflow, consider supporting its development.

Your support helps me spend more time improving the plugin, fixing bugs, and adding new features.

<a href="https://buymeacoffee.com/nicolasgb" target="_blank">
  <img src="https://img.buymeacoffee.com/button-api/?text=Buy+me+a+coffee&emoji=☕&slug=nicolasgb&button_colour=FFDD00&font_colour=000000&font_family=Poppins&outline_colour=000000&coffee_colour=ffffff" alt="Buy Me A Coffee" height="50">
</a>

If you can't contribute financially, starring the repository and sharing it with other Jujutsu users is just as appreciated.
