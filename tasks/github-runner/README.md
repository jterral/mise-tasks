# GitHub Runner Tasks

Tasks for installing and managing a [GitHub Actions self-hosted runner](https://docs.github.com/en/actions/hosting-your-own-runners) on a Linux host (e.g. a VPS).

The runner never runs as root: it runs as a dedicated unprivileged user, supervised by a systemd service that starts at boot and restarts on failure.

## Requirements

- Linux with systemd, x64 or arm64
- `curl`, `jq`, `tar`, `sha256sum`, `useradd` and `runuser`
- Root, or `sudo` (the tasks call `sudo` only for the commands that need it)
- A registration token, provided in one of two ways:
  - `GITHUB_RUNNER_TOKEN` environment variable (a registration token for `install`, a removal token for `uninstall`)
  - or the [`gh`](https://cli.github.com/) CLI, logged in with admin rights on the repository (the token is then requested automatically)

The token is never logged and never passed on a command line.

## Available Tasks

- `github-runner:check-prerequisites` - Verify that the host has the required tools
- `github-runner:create-user` - Create a dedicated unprivileged user (`--user`, `--groups`)
- `github-runner:install` - Download the latest runner, verify its checksum, extract it to `/opt/actions-runners/<owner>/<repo>` and register it (`--repo`, `--user`, `--dir`, `--runner-version`, `--name`, `--labels`)
- `github-runner:start` - Install and start the systemd service, enabled at boot (`--repo`, `--user`, `--dir`)
- `github-runner:list` - List installed runners with their service state (`--dir`)
- `github-runner:uninstall` - Stop the service, unregister the runner and delete its directory (`--repo`, `--user`, `--dir`)

## Including in Your Project

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/github-runner?ref=v4.0.0",
]
```

## Usage

```bash
mise task run github-runner:create-user --user github-runner
mise task run github-runner:install --repo owner/repo --labels vps,build
mise task run github-runner:start --repo owner/repo

# Pin a runner version, or use a token instead of gh
GITHUB_RUNNER_TOKEN=<token> mise task run github-runner:install --repo owner/repo --runner-version 2.329.0

mise task run github-runner:list
mise task run github-runner:uninstall --repo owner/repo
```

All tasks are idempotent: re-running them on an existing user, runner or service does nothing harmful.

## Design notes and security

- **No root runner.** The runner refuses to run as root by default, and a workflow is arbitrary code execution on the host. The systemd service is installed by root but runs as the dedicated user, which covers "always on, even after a reboot".
- **Public repositories.** Pull requests from forks can run code on your host. `install` warns when the repository is public; restrict fork workflows in the repository settings, or prefer private repositories.
- **Isolation.** A runner shares the host with whatever else runs there. Do not give the user `sudo`, and be careful with `--groups docker`: it is equivalent to root access.
- **Integrity.** The downloaded archive is checked against the SHA-256 published in the runner release notes.
- **Directory layout.** One runner per repository, in `<dir>/<owner>/<repo>` (default `/opt/actions-runners/<owner>/<repo>`). The runner keeps itself up to date after registration.
- `uninstall` keeps the user; remove it with `userdel -r <user>` if it is no longer needed.
