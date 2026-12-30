# 🧰 Mise Tasks

Shared tasks for [mise-en-place](https://mise.jdx.dev/) so I can keep a single source of truth for common setup and automation steps.

## ✨ What is this repo for?

- Provide reusable, versioned tasks for `mise-en-place`.
- Keep environment setup and project automation consistent across machines.
- Make it easy to discover and run tasks with clear names and docs.

## 📦 Task collections

Each collection is independently importable and documented in its own README.

| Collection | Description | Docs |
| --- | --- | --- |
| `docker` | Build, lint and clean with Docker, plus Docker Compose v2 workflows | [README](tasks/docker/README.md) |
| `dotnet` | Build and lint .NET solutions | [README](tasks/dotnet/README.md) |
| `git` | Pull and clean up all the repositories of a folder | [README](tasks/git/README.md) |
| `github-runner` | Install and manage a self-hosted GitHub Actions runner as a non-root systemd service | [README](tasks/github-runner/README.md) |
| `pre-commit` | Install, run, update and remove git hooks with prek | [README](tasks/pre-commit/README.md) |
| `version` | Compute CalVer versions from git tags or SemVer versions with GitVersion 7 | [README](tasks/version/README.md) |

## 📋 Available tasks

Every collection also ships a hidden `check-prerequisites` task, run automatically as a dependency of the other tasks.

### 🐳 docker

| Task | Description |
| --- | --- |
| `docker:build` | Build a Docker image (`--image`, `--tag`, `--file`, `--context`) |
| `docker:lint` | Lint a Dockerfile with `docker build --check` |
| `docker:clean` | Remove dangling Docker images (`docker image prune -f`) |
| `docker:prune` | Aggressively clean unused images, containers, networks and volumes (asks for confirmation) |
| `docker:compose:up` | Start services with `docker compose up -d` |
| `docker:compose:down` | Stop services with `docker compose down` |
| `docker:compose:lint` | Validate a Compose file with `docker compose config` |

### 🟣 dotnet

| Task | Description |
| --- | --- |
| `dotnet:build` | Build a .NET solution (`--solution`, `--configuration`) |
| `dotnet:lint` | Lint a .NET solution with `dotnet format` |

### 🌿 git

| Task | Description |
| --- | --- |
| `git:sync` | Pull and clean up the git repositories in the subfolders of a directory (`--directory`) and print a summary table |

### 🏃 github-runner

| Task | Description |
| --- | --- |
| `github-runner:create-user` | Create a dedicated unprivileged user (`--user`, `--groups`) |
| `github-runner:install` | Download, verify, extract to `/opt/actions-runners/<owner>/<repo>` and register a runner (`--repo`, `--user`, `--dir`, `--runner-version`, `--name`, `--labels`) |
| `github-runner:start` | Install and start the runner as a systemd service enabled at boot (`--repo`, `--user`, `--dir`) |
| `github-runner:list` | List installed runners with their service state (`--dir`) |
| `github-runner:uninstall` | Stop the service, unregister the runner and delete its directory (asks for confirmation) |

### 🪝 pre-commit

| Task | Description |
| --- | --- |
| `pre-commit:install` | Install git hooks |
| `pre-commit:run-all` | Run all hooks |
| `pre-commit:run-hook` | Run a single hook (`<hook>`) |
| `pre-commit:update` | Update hooks to their latest versions |
| `pre-commit:uninstall` | Uninstall all git hooks |

### 🏷️ version

| Task | Description |
| --- | --- |
| `version:calver` | Get the current version in CalVer format (`YY.WW.N`) |
| `version:semver` | Get the current SemVer version computed by GitVersion (requires GitVersion 7) |

## 🚀 Usage

Import only the collections you need in your `mise.toml`:

```toml
[task_config]
includes = [
    "git::https://github.com/jterral/mise-tasks.git//tasks/docker?ref=v5",
    "git::https://github.com/jterral/mise-tasks.git//tasks/dotnet?ref=v5",
    "git::https://github.com/jterral/mise-tasks.git//tasks/git?ref=v5",
    "git::https://github.com/jterral/mise-tasks.git//tasks/github-runner?ref=v5",
    "git::https://github.com/jterral/mise-tasks.git//tasks/pre-commit?ref=v5",
    "git::https://github.com/jterral/mise-tasks.git//tasks/version?ref=v5",
]
```

> Pin `ref` to a [release tag](https://github.com/jterral/mise-tasks/tags) so your tasks only change when you decide to upgrade.

Tasks are automatically namespaced by collection:

```bash
mise tasks ls                                   # list available tasks
mise task run docker:build --image my-app --tag dev
mise task run docker:compose:lint
mise task run dotnet:build --solution MyApp.sln --configuration Release
mise task run git:sync --directory ~/workspace
mise task run github-runner:install --repo owner/repo
mise task run pre-commit:run-hook <hook>
mise task run version:calver
mise task run version:semver
```

For details, see the official mise docs: <https://mise.jdx.dev/tasks/>

## 🗂️ Structure

```txt
tasks/
├── docker/
│   ├── README.md
│   └── docker/
│       ├── check-prerequisites.sh
│       ├── *.sh
│       └── compose/
│           ├── check-prerequisites.sh
│           └── *.sh
├── dotnet/
│   ├── README.md
│   └── dotnet/
│       ├── check-prerequisites.sh
│       └── *.sh
├── git/
│   ├── README.md
│   └── git/
│       ├── check-prerequisites.sh
│       └── *.sh
├── github-runner/
│   ├── README.md
│   └── github-runner/
│       ├── check-prerequisites.sh
│       └── *.sh
├── pre-commit/
│   ├── README.md
│   └── pre-commit/
│       ├── check-prerequisites.sh
│       └── *.sh
├── version/
│   ├── README.md
│   └── version/
│       ├── check-prerequisites.sh
│       └── *.sh
└── ...
```

The nested folder (e.g., `version/version/`) namespaces tasks by the parent folder name (e.g., `version:calver`). Task metadata (description, dependencies, flags) lives in `#MISE` and `#USAGE` comments at the top of each script.

## 🤝 Contributing

- Add or update tasks in `tasks/<name>/<name>/`, one script per action.
- Every collection must include a `check-prerequisites.sh`.
- Keep tasks small, focused, and well-named; declare dependencies with `#MISE depends`.
- Document any required inputs or environment variables in the task itself.
- Update the collection's `README.md` **and** the tables above when adding or changing tasks.
- Follow the Conventional Commits format (a scope is mandatory), e.g. `feat(docker): add push task`.

## 🔑 License

See [LICENSE](LICENSE).
