#!/usr/bin/env bash
#MISE description="Create a dedicated unprivileged user for a GitHub Actions runner"
#MISE depends=["github-runner:check-prerequisites"]
#USAGE flag "--user <user>" help="User to create (default: github-runner)" default="github-runner"
#USAGE flag "--groups <groups>" help="Comma-separated extra groups, e.g. docker (docker is root-equivalent)" default=""

set -euo pipefail

# runuser and useradd live in sbin, which is not in a regular user PATH
PATH="$PATH:/usr/sbin:/sbin"

RUNNER_USER="${usage_user:-github-runner}"
EXTRA_GROUPS="${usage_groups:-}"

SUDO=()
[[ $EUID -eq 0 ]] || SUDO=(sudo)

if [[ ! "$RUNNER_USER" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
    echo "❌ Invalid user name: $RUNNER_USER" >&2
    exit 1
fi

if id "$RUNNER_USER" &> /dev/null; then
    echo "ℹ️  User '$RUNNER_USER' already exists, nothing to do"
    exit 0
fi

args=(--create-home --shell /bin/bash --user-group)
[[ -z "$EXTRA_GROUPS" ]] || args+=(--groups "$EXTRA_GROUPS")

# No password is set: the account cannot log in with a password
"${SUDO[@]}" useradd "${args[@]}" "$RUNNER_USER"
echo "✅ User '$RUNNER_USER' created (no sudo rights, no password)"
