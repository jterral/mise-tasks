#!/usr/bin/env bash
#MISE description="Install and start the runner as a systemd service (starts at boot)"
#MISE depends=["github-runner:check-prerequisites"]
#USAGE flag "--repo <owner/repo>" help="Repository the runner is registered to"
#USAGE flag "--user <user>" help="User the service runs as (default: github-runner)" default="github-runner"
#USAGE flag "--dir <base_dir>" help="Base directory (default: /opt/actions-runners)" default="/opt/actions-runners"

# The service is managed by the runner's own svc.sh: root is only needed to
# write the unit, the runner process itself runs as the dedicated user.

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
[[ "$RUNNER_USER" != "root" ]] || fail "Refusing to run the runner as root"
id "$RUNNER_USER" &> /dev/null || fail "User '$RUNNER_USER' does not exist"

RUNNER_DIR="${BASE_DIR%/}/${REPO}"
"${SUDO[@]}" test -f "$RUNNER_DIR/.runner" || fail "No configured runner in $RUNNER_DIR (run github-runner:install)"

if ! "${SUDO[@]}" test -f "$RUNNER_DIR/.service"; then
    (cd "$RUNNER_DIR" && "${SUDO[@]}" ./svc.sh install "$RUNNER_USER")
fi

# svc.sh enables the unit, so it also starts on boot and restarts on failure
(cd "$RUNNER_DIR" && "${SUDO[@]}" ./svc.sh start)
echo "✅ Runner service started as '$RUNNER_USER' (enabled at boot)"
