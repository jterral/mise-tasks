# Precommit Tasks

Tasks for managing git hooks with [prek](https://prek.j178.dev/), a fast,
drop-in replacement for [pre-commit](https://pre-commit.com/). The collection
keeps the historical `precommit` name, as it manages the `.pre-commit-config.yaml` hooks.

## Requirements

- prek must be installed (`mise use prek`, `uv tool install prek` or see the [installation docs](https://prek.j178.dev/installation/))
- A `.pre-commit-config.yaml` file must exist in the repository root (prek reads the same format as pre-commit)

> **Migrating from pre-commit:** the tasks now call `prek` instead of `pre-commit`.
> Replace `pre-commit` with `prek` in the `[tools]` section of your `mise.toml`.

## Available Tasks

- `precommit:check-prerequisites` - Verify that prek is properly installed
- `precommit:install` - Install the git hooks for the repository
- `precommit:run-all` - Run all hooks on all files
- `precommit:run-hook` - Run a specific hook on all files (`<hook>`)
- `precommit:uninstall` - Remove the git hooks from the repository
- `precommit:update` - Update all hooks to their latest versions

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`:

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/precommit?ref=v4.0.0",
]
```

## Usage

When imported via the main repository:

```bash
mise task run precommit:install
mise task run precommit:run-all
mise task run precommit:run-hook <hook>
mise task run precommit:update
mise task run precommit:uninstall
```
