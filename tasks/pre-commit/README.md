# Pre-commit Tasks

Tasks for managing git hooks with [prek](https://prek.j178.dev/), a fast,
drop-in replacement for [pre-commit](https://pre-commit.com/). The collection
is named `pre-commit` as it manages the `.pre-commit-config.yaml` hooks.

## Requirements

- prek must be installed (`mise use prek`, `uv tool install prek` or see the [installation docs](https://prek.j178.dev/installation/))
- A `.pre-commit-config.yaml` file must exist in the repository root (prek reads the same format as pre-commit)

> **Migrating from the `precommit` collection:** the collection was renamed
> from `precommit` to `pre-commit`. Update your `mise.toml` include path
> (`tasks/precommit` becomes `tasks/pre-commit`) and replace every
> `precommit:<script>` call with `pre-commit:<script>`.

> **Migrating from pre-commit:** the tasks now call `prek` instead of `pre-commit`.
> Replace `pre-commit` with `prek` in the `[tools]` section of your `mise.toml`.

## Available Tasks

- `pre-commit:check-prerequisites` - Verify that prek is properly installed
- `pre-commit:install` - Install the git hooks for the repository
- `pre-commit:run-all` - Run all hooks on all files
- `pre-commit:run-hook` - Run a specific hook on all files (`<hook>`)
- `pre-commit:uninstall` - Remove the git hooks from the repository
- `pre-commit:update` - Update all hooks to their latest versions

## Including in Your Project

To include these tasks in your project, add the following to your `mise.toml`:

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/pre-commit?ref=v5",
]
```

## Usage

When imported via the main repository:

```bash
mise task run pre-commit:install
mise task run pre-commit:run-all
mise task run pre-commit:run-hook <hook>
mise task run pre-commit:update
mise task run pre-commit:uninstall
```
