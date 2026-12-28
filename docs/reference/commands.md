# Commands

`setup()` registers these user commands:

| Command | Purpose |
| --- | --- |
| [`:J [args]`](#j) | Run jj. Common subcommands open dedicated buffers and prompts, everything else shows its output in a terminal buffer. |
| [`:Jdiff [rev]`, `:Jvdiff [rev]`, `:Jhdiff [rev]`](#diff-commands) | Diff the current file against a revision. |
| [`:Jbrowse [revset]`](#jbrowse) | Open the current file, at the cursor line or range, on your Git host. |
| [`:Jread`, `:Jedit`, `:Jtabedit`, `:Jsplit`, `:Jvsplit`](#file-commands) | Read or open a file as it was in a revision. |

The same features are available as Lua functions, see the [Lua API](./lua-api).

## `:J`

`:J <args>` runs `jj <args>`. A set of subcommands has special handling, listed below. For any other subcommand, including your
own jj aliases, the plugin runs `jj <args>` and shows its output in a [terminal buffer](#passthrough-commands).

### How arguments are read

- Arguments are split on whitespace, and quotes keep text together: `:J describe "fix bug"` sets the description `fix bug`, and
  `:J split --message "first half"` passes the two words as one argument.
- Tab completion offers these subcommands: `abandon`, `b`, `bookmark`, `describe`, `diff`, `diff_history`, `edit`, `fetch`,
  `git`, `log`, `new`, `push`, `rebase`, `redo`, `split`, `squash`, `st`, `status`, `undo`, `open_pr`, `annotate`,
  `annotate_line`, `commit`, `tag`, `fetch_pr` and `resolve`. The completion does not limit what you can type.
- jj must be installed. Otherwise the command reports "jj command not found".

### Which repository a command runs in

Every command, and every Lua function you map, runs at the root of the repository or jj workspace of the buffer you start it from:

- a file: the one it is in, even when Neovim was started in another one.
- a jj.nvim buffer (log, status, a `jj://` file): the one it was opened in.
- anything else (an empty buffer, a file outside any repository, a file explorer): the one of Neovim's directory.

This is decided once, when the command starts: its prompts and views stay in that repository. Relative paths in the arguments of a command are relative to that root.

### `:J` in another repository

`-R <dir>` (also `--repository <dir>`, `-R<dir>` and `--repository=<dir>`) runs the whole command in that repository, the interactive log and status and their actions included. Neovim's directory does not change.

```vim
:J -R ~/notes log
:J --repository=../vendor/lib status
```

- `<dir>` can be any directory inside the repository, not only its root.
- A relative `<dir>` starts from Neovim's directory, even when the current file is in another repository. In a jj.nvim buffer, such as the log, it starts from the root of that buffer's repository.
- The flag can be anywhere in the command: `:J log -R ~/notes` works too. Everything after a `--` is left as it is.
- If `<dir>` does not exist, is not a directory or is not in a jj repository, an error is shown and the command does not run.

### `:J` with no arguments

`:J` runs your jj default command, the value of the `ui.default-command` setting, which can be a string or a list of
arguments. When it is not set, `:J` runs `:J log`. If your default command is one of the subcommands below, it gets the same
handling: a default of `["log", "-r", "all()"]` opens the log with those flags.

### Subcommands with special handling

| Subcommand | What it does |
| --- | --- |
| [`log [flags]`](#log) | Open the [log buffer](../features/log). |
| [`status`, `st`](#status-st) | Open the status buffer. |
| [`describe [text]`, `desc [text]`](#describe-desc) | Set the description of `@`. |
| [`commit [text]`](#commit) | Describe `@` and create a new change after it. |
| [`new [args]`](#new) | Create a change and show the log. |
| [`edit [rev]`](#edit) | Edit a revision, or pick one from the log. |
| [`abandon [revs]`](#abandon) | Abandon revisions, or pick one from the log. |
| [`rebase`](#rebase) | Ask for a destination and rebase onto it. |
| [`undo`, `redo`](#undo-redo) | Undo or redo the last operation. |
| [`split [rev] [flags]`](#split) | Split a change in a floating terminal. |
| [`squash [flags]`](#squash) | Squash `@`, or other revisions, into a destination. |
| [`resolve [flags]`](#resolve) | Resolve conflicts. |
| [`diff [left..right]`](#diff) | Show a diff with the configured backend. |
| [`diff_history [left..right]`](#diff-history) | Show a history diff with the configured backend. |
| [`push [bookmark] [flags]`](#push) | Push bookmarks. |
| [`fetch`](#fetch) | Fetch from a remote. |
| [`open_pr [--list]`](#open-pr) | Open the pull or merge request page of a bookmark. |
| [`fetch_pr`](#fetch-pr) | Fetch a GitHub pull request into a local bookmark. |
| [`bookmark create\|move\|delete\|forget\|track`](#bookmark) | Manage bookmarks with prompts. |
| [`tag set\|delete\|push`](#tag) | Set, delete or push tags. |
| [`annotate`, `annotate_line`](#annotate-annotate-line) | Show who changed the lines of the current file. |

#### `log`

`:J log` opens the log buffer, running `jj log --no-pager`. Any arguments after `log` are passed to `jj log` as they are, so
you can choose the revset and the template. If you pass `--no-pager`, it is dropped because it is already set.

```vim
:J log
:J log -r all() --limit 20
:J log -r main..@ --summary
```

The log buffer has its own [keymaps](../config/keymaps#log-buffer).

#### `status`, `st`

Opens the status buffer (`jj status --no-pager`) with its [keymaps](../config/keymaps#status-buffer). Arguments are ignored.

#### `describe`, `desc`

Without arguments, describes `@` in the [describe editor](../config/keymaps#describe-editor), or with a one-line prompt when
`cmd.describe.editor.type` is `"input"`. With arguments, sets the description of `@` immediately, with no editor
(`jj describe --stdin`). The text is the arguments joined by single spaces.

```vim
:J describe
:J desc fix the retry loop
```

#### `commit`

Without arguments, opens the describe editor for `@`. The commit is created when you **close** the editor after saving it with
`:w`. With the `"input"` editor type, it shows the status and asks "Description: ". With arguments, runs
`jj commit --message <text>` at once. An empty description, typed in the editor or the prompt, is refused.

```vim
:J commit
:J commit feat: add the retry option
```

#### `new`

Runs `jj new <args>` and then opens the log. Without arguments it creates a change on top of `@`.

```vim
:J new
:J new main
:J new -A @-
```

#### `edit`

Without arguments, opens the log and asks "Change to edit: ", then runs `jj edit <answer>` and refreshes the log. With a revision, runs `jj edit <rev>` directly.

```vim
:J edit
:J edit qpvuntsm
```

#### `abandon`

Without arguments, opens the log and asks "Change to abandon: ", then runs `jj abandon <answer>`. With revisions, abandons them directly. Both ask for the same confirmation as the `a` key of the log buffer.

```vim
:J abandon
:J abandon qpvuntsm
```

#### `rebase`

Opens the log and asks "Rebase destination: " (pre-filled with `trunk()`), then runs `jj rebase -d <answer>`. Arguments are
ignored. For a rebase with a selection and the `-A` and `-B` modes, use the log buffer's [rebase mode](../config/keymaps#log-modes).

#### `undo`, `redo`

Run `jj undo` and `jj redo`, notify, and refresh the log if it is open. Arguments are ignored.

#### `split`

Splits a change in a floating terminal, so jj's interactive diff editor (or your configured tool) runs inside Neovim. When it
finishes the log refreshes if it is open. If the change is empty, nothing happens. If it is immutable, you are asked whether to
split it anyway.

| Argument | Meaning |
| --- | --- |
| first positional argument | Revision to split. Defaults to `@`. |
| next positional arguments | Filesets to include in the split. |
| `--fileset <fileset>` | A fileset to include. Can be repeated. |
| `--message <text>` | Description of the first change. Quote it if it has spaces. |
| `--parallel` | Make the two changes siblings instead of parent and child. |
| `--ignore-immutable` | Allow splitting an immutable change. |

Any other argument that starts with `--` prints a warning and nothing runs. Short flags such as `-r` are not parsed: `-r` would be
taken as a revision. Filesets are passed to jj as quoted string literals, so characters like `$` are safe.

```vim
:J split
:J split qpvuntsm
:J split @ src/ --parallel
:J split qpvuntsm --fileset lua/jj/init.lua --message "first half"
```

#### `squash`

Squashes `@` into its parent, like jj, or the revisions you choose into a destination. Descriptions follow the default
behaviour described on the [squash page](../features/squash#keep-or-combine-descriptions), and jj never opens its own editor:
when a description is needed, the plugin's [describe editor](../config/keymaps#describe-editor) is used. The log is refreshed
if it is open.

| Argument | Meaning |
| --- | --- |
| `-r <revset>`, `--revision <revset>` | Revisions to squash into their parent. Given once at most. |
| `-f <revset>`, `--from <revset>` | Revisions to squash from. Can be repeated. |
| `-t <rev>`, `--into <rev>`, `--to <rev>` | Destination revision. Given once at most. |
| `-i`, `--interactive` | Choose what to squash in a floating terminal. |
| `--ignore-immutable` | Allow squashing into or from immutable revisions. |
| `--combine` | Combine the descriptions of the source and the destination for this command. Plugin only, jj has no such flag. |
| `-u`, `--use-destination-message` | Keep the description of the destination. |
| `-m <text>`, `--message <text>` | Use this description for the destination, with no editor. Also works with `-i`, and replaces the destination description even when the squash is partial. Given once at most. |

Options that take a value also accept the `--option=value` form. Without `-r`, `-f` and `-t`, `@` is squashed into its
parent. These are errors, and nothing runs:

- an empty revset value, or a missing value after an option;
- `-r` together with `-f` or `-t`;
- `-m` together with `--combine` or `-u`, or `--combine` together with `-u`;
- `-r`, `-t` or `-m` given more than once;
- an unknown option, or a fileset: filesets are not supported.

```vim
:J squash
:J squash -u
:J squash --combine
:J squash -m "fix: handle the empty case"
:J squash -r qpvuntsm
:J squash --from qpvuntsm --from rlvkpnrz --into mzvwutvl
:J squash -i --message="feat: add the option"
```

See the [squash page](../features/squash#command) for details.

#### `resolve`

Resolves conflicts with `jj resolve --revision <rev>`, in a floating terminal by default.

| Argument | Meaning |
| --- | --- |
| `-r <rev>`, `--revision <rev>` | Revision to resolve. Defaults to `@`. Given once at most. |
| `--tool <name>` | Merge tool, passed to `jj resolve --tool`. Given once at most. |
| `--external`, `--ext` | Run jj in the background instead of a floating terminal. Use it for tools that open their own window. |
| any other argument | A fileset to resolve. |

A missing value after `-r`, `--revision` or `--tool`, a repeated option or an unknown `--option` shows an error and runs nothing.
Other arguments that start with a single dash are taken as filesets. Like the log buffer's `gr` key, this command uses
`cmd.resolve_strategies`.

```vim
:J resolve
:J resolve -r qpvuntsm
:J resolve --tool mergiraf --external
:J resolve --revision qpvuntsm --tool meld --ext src/
```

#### `diff`

Without arguments, shows `@` (`jj show -r @` for the native backend) with the configured [diff backend](../config/#diff). With `left..right`, shows the
diff between the two revisions (`jj diff -f <left> -t <right>` for the native backend). Anything else shows an error.

```vim
:J diff
:J diff main..@
```

#### `diff_history`

Shows a history-aware diff between two revisions, which the `diffview` and `codediff` backends support. The `native` backend
shows a warning. Without arguments it asks for the range with a prompt, expecting `left..right`.

```vim
:J diff_history main..@
```

#### `push`

Runs `jj git push`. Without arguments, it pushes the tracked bookmarks.

| Argument | Meaning |
| --- | --- |
| `<bookmark>` | Push only this bookmark (`--bookmark <bookmark>`). Only one is accepted. |
| `--deleted` | Push deleted bookmarks (`--deleted`). Cannot be combined with a bookmark. |
| `--remote <name>` | Push to this remote. Given once at most. |

An unknown `--option`, a missing remote name or an invalid combination shows an error and runs nothing. The log refreshes if it is
open.

```vim
:J push
:J push main
:J push main --remote origin
:J push --deleted --remote origin
```

#### `fetch`

Runs `jj git fetch`. With several remotes, asks which one to use, or all of them (`--all-remotes`). Arguments are ignored.

#### `open_pr`

Opens the pull or merge request page for a bookmark in your browser. It uses the bookmark on `@`, or on `@-` when `@` has none.
With `--list`, it asks you to pick from all bookmarks. Other arguments are ignored. If there are several remotes, it asks which one.
The URL form depends on the host: GitLab merge request, Gitea and Forgejo compare page, and a GitHub-style compare page for the others.

```vim
:J open_pr
:J open_pr --list
```

#### `fetch_pr`

Lists the open pull requests of the GitHub repository with the `gh` CLI (up to 100) and fetches the one you pick into a local
bookmark named `pr-<number>-<n>`, from the `origin` remote. It needs the `gh` and `git` executables and a colocated repository.
Arguments are ignored.

#### `bookmark`

These subcommands, or their one-letter aliases, prompt for what they need and ignore further arguments. Any other form, such as `:J bookmark list`, is passed to jj as is.

| Subcommand | Alias | What it does |
| --- | --- | --- |
| `create` | `c` | Asks for a name (pre-filled with `cmd.bookmark.prefix`), then a revset (default `@`). |
| `move` | `m` | Asks which bookmark to move, then the new revset (default `@`). Allows moving backwards. |
| `delete` | `d` | Asks for a name and deletes it. |
| `forget` | `f` | Asks which bookmark to forget. |
| `track` | `t` | Asks which untracked remote bookmark to track. |

#### `tag`

| Form | What it does |
| --- | --- |
| `tag set [rev]`, `tag s [rev]` | Asks for a tag name and runs `jj tag set <name> -r <rev>`. Without `rev`, asks for the revision first. |
| `tag delete [name]`, `tag d [name]` | Deletes the tag. Without `name`, shows a picker of the tags. |
| `tag push` | Pushes a tag with `git push <remote> <tag>`: asks for the remote when there are several, then for the tag. Colocated repositories only. |

#### `annotate`, `annotate_line`

`annotate` opens a split with the change ID, author and date of every line of the current file, scrolling with the file.
Press `<CR>` on a line to open the diff of its change in a tab. `annotate_line` shows the annotation and the description of
the change for the line under the cursor in a tooltip. Both work on files and on `jj://` buffers.

### Passthrough commands

Every other `:J <args>` runs `jj <args>` and shows the output in a buffer that follows `terminal.window`. The buffer is read-only,
so interactive jj commands that wait for input do not work there. Close the buffer with `q` or `<Esc>`, see
[Keymaps](../config/keymaps#close).

```vim
:J show @-
:J git remote list
:J file list
:J b list
:J tug
```

jj aliases and user-defined commands work, because jj resolves them. jj itself is run with `JJ_PAGER=cat` according to
[`terminal.pager_override`](../config/#pager-override).

## Diff commands

`:Jdiff`, `:Jvdiff` and `:Jhdiff` diff the current file against a revision, using the configured [diff backend](../config/#diff).
They take one optional argument, a revision.

| Command | Layout |
| --- | --- |
| `:Jdiff [rev]` | Vertical split (same as `:Jvdiff`). |
| `:Jvdiff [rev]` | Vertical split. |
| `:Jhdiff [rev]` | Horizontal split. |

Without `rev`, the file is compared to the parent of `@` (`@-`). In a `jj://` buffer, it is compared to the parent of that
buffer's revision. The layout only applies to the `native` backend, which shows the revision on the left (or above) and the
current buffer next to it; closing either side closes both. Other backends choose their own layout.

```vim
:Jdiff
:Jvdiff main
:Jhdiff @--
```

## `:Jbrowse`

`:Jbrowse [revset]` opens the current file on your Git host, at the cursor line. With a visual selection or a range
(`:'<,'>Jbrowse`, `:10,20Jbrowse`), the URL points to those lines. It works in normal file buffers and in `jj://` buffers.

The remote URL can be `git@host:owner/repo`, `ssh://git@host/owner/repo` or `https://host/owner/repo`. With several remotes, it asks
which one to use. The URL form follows the host:

| Host contains | File URL | Line anchor |
| --- | --- | --- |
| `gitlab` | `<repo>/-/blob/<ref>/<path>` | `#L10-20` |
| `gitea` or `forgejo` | `<repo>/src/commit/<ref>/<path>` for a commit ID, `<repo>/src/branch/<ref>/<path>` for a bookmark | `#L10-L20` |
| anything else | `<repo>/blob/<ref>/<path>` | `#L10-L20` |

The ref is a commit that exists on the remote, because the page would otherwise be a 404:

- Without an argument, it starts at `@` (the revision of the buffer in a `jj://` buffer) and walks back through parents, at most 20,
  to the first commit that is reachable from the remote's bookmarks.
- With a revset, it uses that revision without walking back.
- If no commit qualifies, it falls back to `trunk()`.
- If exactly one remote bookmark points at the commit, its name is used in the URL, otherwise the commit ID. When several do,
  `main` or `master` wins.

```vim
:Jbrowse
:Jbrowse main
:'<,'>Jbrowse
```

## File commands

These commands read a file as it was in a revision. The argument has the form `<rev>:<path>`:

- `<rev>` is a revset that resolves to one revision (`@`, `main`, `@--`, `trunk()`). It cannot contain `:`, so revsets with `::`
  are not supported.
- `<path>` is `%` (the current file), an absolute path, or a path relative to the directory the command [runs in](#which-repository-a-command-runs-in).
- Without an argument, the target is `@:%`. `<rev>` alone, or `<rev>:`, means that revision of the current file. An argument that starts
  with `:` is not understood and also falls back to `@:%`.
- Tab completion after `<rev>:` lists the files of the revision.

| Command | What it does |
| --- | --- |
| `:Jread [<rev>:<path>]` | Replaces the content of the current buffer with the file at that revision. The buffer is marked modified, and you can undo it. The buffer must be modifiable. |
| `:Jedit [<rev>:<path>]` | Opens the file at that revision in the current window. |
| `:Jtabedit [<rev>:<path>]` | Opens it in a new tab. |
| `:Jsplit [<rev>:<path>]` | Opens it in a horizontal split. |
| `:Jvsplit [<rev>:<path>]` | Opens it in a vertical split. |

The open commands create a buffer named `jj://<change_id>/<path>`, with the filetype detected from the path. The revision is
resolved to a change ID, so moving a bookmark does not change which revision the buffer shows. For a divergent change, the commit ID is
used. The buffer is not modifiable when the revision is immutable.

Writing the buffer of a mutable revision with `:w` rewrites that revision (through `jj diffedit`), without touching your working
copy. Writing to an immutable revision is refused unless you use `:w!`, and writing to a revision that was rewritten since you opened the buffer is
refused: open the file again. `:edit` in a `jj://` buffer reloads its content.

```vim
:Jread @-
:Jread main:src/init.lua
:Jedit @--:%
:Jtabedit main:README.md
:Jsplit trunk():lua/jj/file.lua
```
