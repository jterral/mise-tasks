#!/usr/bin/env bash
#MISE description="List installed runners and the state of their systemd service"
#MISE depends=["github-runner:check-prerequisites"]
#USAGE flag "--dir <base_dir>" help="Base directory (default: /opt/actions-runners)" default="/opt/actions-runners"

# Lists every <dir>/<owner>/<repo> that holds a configured runner. Runners
# installed by other means (e.g. without a .service file) show "no service".

set -euo pipefail

BASE_DIR="${usage_dir:-/opt/actions-runners}"

SUDO=()
[[ $EUID -eq 0 ]] || SUDO=(sudo)

[[ "$BASE_DIR" == /* ]] || { echo "❌ --dir must be an absolute path" >&2; exit 1; }

# Each runner has a .runner file: <dir>/<owner>/<repo>/.runner
mapfile -t runners < <("${SUDO[@]}" find "$BASE_DIR" -mindepth 3 -maxdepth 3 -name .runner 2> /dev/null | sort)

if [[ ${#runners[@]} -eq 0 ]]; then
    echo "ℹ️  No runner found in $BASE_DIR"
    exit 0
fi

printf '%-40s %-18s %-10s %s\n' "REPOSITORY" "RUNNER" "SERVICE" "USER"
for file in "${runners[@]}"; do
    dir="$(dirname "$file")"
    repo="${dir#"${BASE_DIR%/}"/}"
    name="$("${SUDO[@]}" cat "$file" 2> /dev/null | jq -r ".agentName // \"?\"" 2> /dev/null || echo "?")"
    owner_user="$("${SUDO[@]}" stat -c '%U' "$dir")"

    if unit="$("${SUDO[@]}" cat "$dir/.service" 2> /dev/null)"; then
        state="$(systemctl is-active "$unit" 2> /dev/null || true)"
        [[ -n "$state" ]] || state="unknown"
    else
        state="no service"
    fi
    printf '%-40s %-18s %-10s %s\n' "$repo" "$name" "$state" "$owner_user"
done
