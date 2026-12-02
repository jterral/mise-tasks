# CalVer Tasks

Tasks for computing [CalVer](https://calver.org/) versions from git tags.

## Requirements

- Git must be installed and available in PATH
- Tasks must run inside a git repository

## Available Tasks

- `calver:check-prerequisites` - Verify that git is available and the current directory is a git repository
- `calver:current` - Get the current version in CalVer format (`YY.WW.N`)

`YY` is the two-digit year, `WW` the ISO week number and `N` the number of
existing tags matching `YY.WW.*`. The first version of a week is `YY.WW.0`.

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`:

```toml
[task_config]
includes = [
    "git::ssh://git@github.com/jterral/mise-tasks.git//tasks/calver?ref=v3.0.0",
]
```

## Usage

When imported via the main repository:

```bash
mise task run calver:check-prerequisites
mise task run calver:current
```
