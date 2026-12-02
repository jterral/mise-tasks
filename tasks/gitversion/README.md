# GitVersion Tasks

Tasks for computing [SemVer](https://semver.org/) versions with [GitVersion](https://gitversion.net/).

## Requirements

- GitVersion 7 must be installed and available in PATH
- Tasks must run inside a git repository
- A `GitVersion.yml` using the v7 configuration format, if any. Migrate a v6
  file with `gitversion config migrate --in-place`

## Available Tasks

- `gitversion:check-prerequisites` - Verify that GitVersion is available and the current directory is a git repository
- `gitversion:semver` - Get the current SemVer version computed by GitVersion

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`:

```toml
[tools]
gitversion = "7.0"

[task_config]
includes = [
    "git::ssh://git@github.com/jterral/mise-tasks.git//tasks/gitversion?ref=v3.0.0",
]
```

## Usage

When imported via the main repository:

```bash
mise task run gitversion:check-prerequisites
mise task run gitversion:semver
```
