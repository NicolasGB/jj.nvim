# Remotes

Fetch and push from the log buffer, open a pull request or merge request for a bookmark, and open the file you are editing on your forge. Everything here talks to Git remotes through [`jj git fetch`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-git-fetch) and [`jj git push`](https://jj-vcs.github.io/jj/latest/cli-reference/#jj-git-push).

<video class="demo" src="/demos/push.mp4" autoplay loop muted playsinline></video>

## Fetch

Press `f` in the log buffer (or run `:J fetch`).

- With one remote, jj.nvim runs `jj git fetch` straight away.
- With several remotes, a picker lists them as `name (url)`, plus `[All]`. `[All]` runs `jj git fetch --all-remotes`; a remote runs `jj git fetch --remote <name>`.

The log refreshes when the fetch ends. To pass other options to jj, run it directly with `:J git fetch <args>`.

## Push

Move the cursor to a revision that has a bookmark and press `p`. The bookmark is pushed with `jj git push -b <name>`. If the revision carries several bookmarks, you pick one, or `[All]` (`jj git push --all`). Bookmarks marked deleted are pushed as deletions. When nothing needs pushing, you get a "Nothing changed." notification instead.

Press `<S-p>` to push any local bookmark, whatever the cursor is on. The picker lists every local bookmark, including deleted ones, and pushes the one you choose.

### Push from the command line {#push-command}

`:J push` accepts a small set of options, in any order:

| Argument | Effect |
| --- | --- |
| *(none)* | `jj git push`: pushes the tracked bookmarks |
| `<bookmark>` | `jj git push --bookmark <bookmark>`. Only one bookmark can be given |
| `--remote <name>` | Push to this remote. Combine it with a bookmark or `--deleted` |
| `--deleted` | `jj git push --deleted`: push bookmark deletions. Cannot be combined with a bookmark |

```vim
:J push
:J push feat/units
:J push feat/units --remote upstream
:J push --deleted
```

Unknown options and a missing remote name are reported as errors and nothing is run.

## Open a pull request or merge request

Put the cursor on a revision with a bookmark and press `o`. jj.nvim builds the "new PR/MR" URL for that bookmark and opens it in your browser. With several bookmarks on the revision, you choose one. Press `<S-o>` to choose among all local bookmarks instead.

`:J open_pr` does the same without the log: it uses the bookmark on `@`, or on `@-` when `@` has none. `:J open_pr --list` picks from all bookmarks, like `<S-o>`.

With several remotes you are asked which one to open. The browser is opened with `vim.ui.open`, so the pull request page is created by the forge, not by jj.nvim. Push the bookmark first, otherwise the forge has nothing to compare.

::: details How the provider is detected

jj.nvim never calls a forge API to find out what you use. It reads the remote URL, normalises it to an HTTPS repository URL, and picks the URL shape from the host name:

| Host contains | URL opened |
| --- | --- |
| `gitlab` | `<repo>/-/merge_requests/new?merge_request[source_branch]=<bookmark>` |
| `gitea` or `forgejo` | `<repo>/compare/<bookmark>` |
| anything else | `<repo>/compare/<bookmark>?expand=1` (GitHub style) |

These remote URL forms are understood, with or without a trailing `.git`:

- `git@host:owner/repo` (SSH, scp-like)
- `ssh://git@host/owner/repo`
- `https://host/owner/repo`

Detection matches on the host name only, so a self-hosted GitLab instance at `code.example.com` falls back to the GitHub-style URL.

:::

## Browse a file on the forge

`:Jbrowse [revset]` opens the current file at the cursor line on the remote. It works on regular files and on `jj://` buffers opened with `:Jedit` (see [Files](./files)), where the revision comes from the buffer name.

```vim
:Jbrowse
:Jbrowse @-
:'<,'>Jbrowse
```

Select lines in visual mode and run `:'<,'>Jbrowse` to link to a range. The anchor follows the forge: `#L10-L20` on GitHub-like hosts, `#L10-20` on GitLab.

::: details How the link is built

A link to a commit that was never pushed returns a 404, so jj.nvim picks a revision the remote can serve:

1. With a remote chosen (a picker appears if you have several), it starts from the revset you gave, or `@` by default.
2. With the default revset, it walks back through first parents, at most 20 times, until it finds a commit contained in `::remote_bookmarks(remote=<name>)`. With an explicit revset it does not walk back.
3. If nothing qualifies, it uses the commit of `trunk()`.
4. For the ref in the URL it prefers a bookmark name: when exactly one bookmark of that remote points at the commit, it uses it; with several, it uses `main` or `master` if present. Otherwise it uses the commit ID.

The path pattern depends on the host: `/-/blob/<ref>/<path>` for GitLab, `/src/commit/<ref>/<path>` (or `/src/branch/` for a bookmark name) for Gitea and Forgejo, and `/blob/<ref>/<path>` otherwise.

:::

## Fetch a pull request

`:J fetch_pr` lists the open pull requests of the current GitHub repository and fetches the one you pick into a local branch.

- It needs a colocated repository, `git`, and the [GitHub CLI](https://cli.github.com/) (`gh`), already authenticated.
- It runs `gh pr list` (100 entries by default), then `git fetch origin pull/<n>/head:pr-<n>-<count>`. If that branch name already exists, it picks the next free one, then runs `jj git import`.
- It always fetches from `origin`, and only GitHub is supported.

From Lua, `require("jj.cmd").fetch_pr({ limit = 200 })` changes the number of pull requests listed.

## Keymaps

These keymaps work in the log buffer.

| Key | Action |
| --- | --- |
| `f` | Fetch from a remote, or from all remotes |
| `p` | Push the bookmark of the revision under the cursor |
| `<S-p>` | Push a bookmark chosen from all local bookmarks |
| `o` | Open a PR/MR for the bookmark of the revision under the cursor |
| `<S-o>` | Open a PR/MR for a bookmark chosen from all bookmarks |

To remap these keys, see [Keymaps](../config/keymaps#log-buffer).

## Commands

| Command | Action |
| --- | --- |
| `:J fetch` | Same as `f` |
| `:J push [bookmark] [--remote name] [--deleted]` | Push, see [above](#push-command) |
| `:J open_pr [--list]` | Open a PR/MR for the bookmark on `@` or `@-`, or pick one with `--list` |
| `:J fetch_pr` | Fetch a GitHub pull request |
| `:Jbrowse [revset]` | Open the current file on the remote. Accepts a visual range |

## Lua API

| Function | Description |
| --- | --- |
| `require("jj.cmd").fetch()` | Fetch, asking for the remote when there are several |
| `require("jj.cmd").push(opts?)` | `opts` is `{ bookmark?, deleted?, remote? }` |
| `require("jj.cmd").open_pr(opts?)` | `opts` is `{ list_bookmarks? }` |
| `require("jj.cmd").fetch_pr(opts?)` | `opts` is `{ limit? }` |
| `require("jj.browse").browse(opts?)` | `opts` is `{ line1?, line2?, range?, args? }`, the table a user command receives |

```lua
local jj = require("jj.cmd")

jj.push({ bookmark = "feat/units", remote = "origin" })
jj.push({ deleted = true })
jj.open_pr({ list_bookmarks = true })
```

## Configuration

There are no push or fetch options: the commands run with jj's own configuration. Only the keymaps can change.

```lua
require("jj").setup({
  cmd = {
    keymaps = {
      log = {
        fetch = "f",
        push = "p",
        push_all = "<S-p>",
        open_pr = "o",
        open_pr_list = "<S-o>",
      },
    },
  },
})
```

## Related

- [Bookmarks and tags](./bookmarks): create the bookmark you push.
- [Files](./files): `jj://` buffers that `:Jbrowse` understands.
