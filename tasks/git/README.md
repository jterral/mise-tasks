# Git Tasks

Tasks for keeping local git repositories up to date.

## Requirements

- Git 2.23 or later
- [GitHub CLI](https://cli.github.com/) (`gh`), authenticated with `gh auth login`
- Git credentials able to fetch without prompting (`gh auth setup-git` for HTTPS
  remotes): the task never waits for a password

## Available Tasks

- `git:check-prerequisites` - Verify that git and gh are available and gh is authenticated
- `git:sync [--directory <dir>]` - Pull and clean up every git repository in the direct
  subfolders of `--directory` (default: the directory where the task is run)

## What `git:sync` does

| Repository state | Action |
| --- | --- |
| Uncommitted changes, untracked files included | Reported, nothing is done |
| Clean, on the default branch, `main` or `master` | Fast-forward, then clean up branches |
| Clean, on a branch deleted on `origin` | Switch to the default branch, fast-forward, clean up branches |
| Clean, on any other branch | Reported, the branch is left as is |
| Detached HEAD or no `origin` remote | Reported, nothing is done |

The cleanup removes local branches whose remote branch is gone, when their
commits are in the default branch or in a merged pull request (so squash merges
are covered). Other gone branches are kept.
Branches that were never pushed are not touched.

A summary table shows the current branch, number of local branches (after the
cleanup) and of branches on `origin`, result, number of stashes and details of each repository. When the task switched back to the default branch, the details say
`back on <branch>`. In a terminal, results are colored (green: done, yellow:
nothing done, red: error), and branch counts above 1 are cyan. Set `NO_COLOR` to disable colors.

## Including in Your Project

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/git?ref=v5",
]
```

To run it from any folder, add this to your global mise config instead of a
project `mise.toml`: `~/.config/mise/config.toml`, which is
`%USERPROFILE%\.config\mise\config.toml` on Windows.

Including tasks from a `git::` source is experimental in mise, so also enable:

```toml
[settings]
experimental = true
```

On Windows, `bash` must be available in `PATH` (for example Git Bash).

## Usage

```bash
mise task run git:sync
mise task run git:sync --directory ~/workspace
```
