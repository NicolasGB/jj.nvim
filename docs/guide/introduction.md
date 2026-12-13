# Introduction

`jj.nvim` brings [Jujutsu (jj)](https://github.com/jj-vcs/jj) to Neovim. It lets you run any jj command from
the editor, and turns the commands you use every day into interactive buffers: a log you can act on, a status
you can restore files from, a commit message editor, and more.

::: warning Pre-v1
`jj.nvim` has not reached v1.0.0 yet. The configuration, the Lua API and some keymaps may still change
between releases. Breaking changes are listed in the [release notes](https://github.com/NicolasGB/jj.nvim/releases).
:::

## Who is it for?

You already use jj on the command line, or you want to start, and you would rather not switch to a terminal
every time you need to check the log, describe a change or rebase a stack.

This documentation assumes you know the basics of jj: changes, revisions, revsets and bookmarks. If you are
new to jj itself, read the [official tutorial](https://jj-vcs.github.io/jj/latest/tutorial/) first.

## How it works

There are three ways to use the plugin, and you will probably mix all of them:

1. **The `:J` command.** `:J <anything>` runs `jj <anything>`, including your own aliases. Commands
   without a dedicated integration show their output in a terminal window.
2. **First-class commands.** `:J log`, `:J status`, `:J describe`, `:J split` and others open a rich
   buffer instead of plain output, with their own keymaps.
3. **The Lua API.** Every integration is also a Lua function, such as `require("jj.cmd").log()`, so you can
   bind it to your own keymaps.

### The log buffer is the hub

Most of the plugin's power lives in the log buffer opened by `:J log`. Put the cursor on a revision and press
a key to edit it, describe it, diff it, rebase it, squash it, split it, push its bookmark or open a pull
request for it. Once you know the log buffer, you know most of `jj.nvim`.

## Where to go next

- [Installation](./installation): install the plugin and call `setup()`.
- [Quick start](./quick-start): a five-minute tour of the core loop.
- [Concepts](./concepts): the mental model behind the plugin.
