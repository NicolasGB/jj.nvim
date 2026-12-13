# Installation

## Requirements

- [Neovim](https://neovim.io) 0.11 or later.
- [Jujutsu](https://github.com/jj-vcs/jj) installed and available in your `PATH`.

Optional plugins unlock extra features:

| Plugin | What it adds |
| --- | --- |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | Fuzzy pickers with live previews. Without it, pickers fall back to `vim.ui.select()`. |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | The `diffview` diff backend. |
| [codediff.nvim](https://github.com/esmuellert/codediff.nvim) | The `codediff` diff backend. |

## Install the plugin

::: code-group

```lua [lazy.nvim]
{
  "nicolasgb/jj.nvim",
  version = "*", -- latest stable release; use `branch = "main"` for the latest changes
  config = function()
    require("jj").setup({})
  end,
}
```

```lua [vim.pack (Neovim 0.12+)]
vim.pack.add({
  { src = "https://github.com/nicolasgb/jj.nvim", version = vim.version.range("*") },
})

require("jj").setup({})
```

:::

::: tip Calling `setup()` is required
`setup()` registers the `:J`, `:Jdiff`, `:Jbrowse` and `:Jread`/`:Jedit` commands. Without it, the
plugin does nothing. An empty table uses the default configuration.
:::

## Check that it works

Open Neovim inside a jj repository and run:

```vim
:J log
```

The log of your repository opens in a split. Press `q` to close it.
