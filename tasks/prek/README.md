# Prek Tasks

Tasks for managing git hooks with [prek](https://prek.j178.dev/), a fast,
drop-in replacement for [pre-commit](https://pre-commit.com/).

## Requirements

- prek must be installed (`mise use prek`, `uv tool install prek` or see the [installation docs](https://prek.j178.dev/installation/))
- A `.pre-commit-config.yaml` file must exist in the repository root (prek reads the same format as pre-commit)

## Available Tasks

- `prek:check-prerequisites` - Verify that prek is properly installed
- `prek:install` - Install the git hooks for the repository
- `prek:run-all` - Run all hooks on all files
- `prek:run-hook` - Run a specific hook on all files (`<hook>`)
- `prek:uninstall` - Remove the git hooks from the repository
- `prek:update` - Update all hooks to their latest versions

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`:

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/prek?ref=v4.0.0",
]
```

## Usage

When imported via the main repository:

```bash
mise task run prek:install
mise task run prek:run-all
mise task run prek:run-hook <hook>
mise task run prek:update
mise task run prek:uninstall
```
