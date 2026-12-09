#!/usr/bin/env bash
#MISE description="Stop the service, unregister the runner and delete its directory"
#MISE depends=["github-runner:check-prerequisites"]
#MISE confirm="This will unregister the runner and delete its directory. Are you sure you want to continue?"
#USAGE flag "--repo <owner/repo>" help="Repository the runner is registered to"
#USAGE flag "--user <user>" help="User that owns the runner (default: github-runner)" default="github-runner"
#USAGE flag "--dir <base_dir>" help="Base directory (default: /opt/actions-runners)" default="/opt/actions-runners"

# Removal token: GITHUB_RUNNER_TOKEN (a removal token), otherwise fetched with
# the `gh` CLI. The user itself is kept: remove it with `userdel` if unused.

set -euo pipefail

# runuser and useradd live in sbin, which is not in a regular user PATH
PATH="$PATH:/usr/sbin:/sbin"

REPO="${usage_repo?}"
RUNNER_USER="${usage_user:-github-runner}"
BASE_DIR="${usage_dir:-/opt/actions-runners}"

SUDO=()
[[ $EUID -eq 0 ]] || SUDO=(sudo)

fail() {
    echo "❌ $*" >&2
    exit 1
}

[[ "$REPO" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || fail "--repo must look like owner/repo"
[[ "$BASE_DIR" == /* ]] || fail "--dir must be an absolute path"
id "$RUNNER_USER" &> /dev/null || fail "User '$RUNNER_USER' does not exist"

RUNNER_DIR="${BASE_DIR%/}/${REPO}"
"${SUDO[@]}" test -d "$RUNNER_DIR" || { echo "ℹ️  $RUNNER_DIR does not exist, nothing to do"; exit 0; }

if "${SUDO[@]}" test -f "$RUNNER_DIR/.service"; then
    (cd "$RUNNER_DIR" && "${SUDO[@]}" ./svc.sh stop && "${SUDO[@]}" ./svc.sh uninstall)
fi

if "${SUDO[@]}" test -f "$RUNNER_DIR/.runner"; then
    token="${GITHUB_RUNNER_TOKEN:-}"
    if [[ -z "$token" ]]; then
        command -v gh &> /dev/null || fail "Set GITHUB_RUNNER_TOKEN or install and log in to the gh CLI"
        token="$(gh api -X POST "repos/${REPO}/actions/runners/remove-token" --jq '.token')" \
            || fail "Could not get a removal token (admin rights on ${REPO} required)"
    fi
    home="$(getent passwd "$RUNNER_USER" | cut -d: -f6)"
    pre=()
    [[ $EUID -eq 0 ]] || pre=(sudo --preserve-env=ACTIONS_RUNNER_INPUT_TOKEN)
    ACTIONS_RUNNER_INPUT_TOKEN="$token" "${pre[@]}" runuser -u "$RUNNER_USER" -- \
        bash -c 'cd "$1" && export HOME="$2" && exec ./config.sh remove --unattended' _ "$RUNNER_DIR" "$home"
fi

"${SUDO[@]}" rm -rf -- "$RUNNER_DIR"
# Drop the <owner> directory if it is now empty
"${SUDO[@]}" rmdir --ignore-fail-on-non-empty -- "$(dirname "$RUNNER_DIR")"
echo "✅ Runner for ${REPO} removed"
