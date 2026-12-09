#!/usr/bin/env bash
#MISE description="Download, extract and configure a GitHub Actions self-hosted runner"
#MISE depends=["github-runner:check-prerequisites"]
#USAGE flag "--repo <owner/repo>" help="Repository the runner is registered to"
#USAGE flag "--user <user>" help="User that owns and runs the runner (default: github-runner)" default="github-runner"
#USAGE flag "--dir <base_dir>" help="Base directory (default: /opt/actions-runners)" default="/opt/actions-runners"
#USAGE flag "--runner-version <version>" help="Runner version without the leading v (default: latest)" default="latest"
#USAGE flag "--name <runner_name>" help="Runner name (default: <hostname>-<repo>)" default=""
#USAGE flag "--labels <labels>" help="Comma-separated extra labels" default=""

# Registration token: GITHUB_RUNNER_TOKEN, otherwise fetched with the `gh` CLI
# (needs a login with admin rights on the repository). It is never logged and is
# passed to config.sh through the environment, not the command line.

set -euo pipefail

# runuser and useradd live in sbin, which is not in a regular user PATH
PATH="$PATH:/usr/sbin:/sbin"

REPO="${usage_repo?}"
RUNNER_USER="${usage_user:-github-runner}"
BASE_DIR="${usage_dir:-/opt/actions-runners}"
RUNNER_VERSION="${usage_runner_version:-latest}"
RUNNER_NAME="${usage_name:-}"
LABELS="${usage_labels:-}"

SUDO=()
[[ $EUID -eq 0 ]] || SUDO=(sudo)
TMP_DIR=""

cleanup() {
    [[ -z "$TMP_DIR" ]] || rm -rf "$TMP_DIR"
}
trap cleanup EXIT

fail() {
    echo "❌ $*" >&2
    exit 1
}

# Run a command as the runner user, from a directory, keeping only the token env
run_as_user() {
    local dir="$1" home pre=()
    shift
    home="$(getent passwd "$RUNNER_USER" | cut -d: -f6)"
    [[ $EUID -eq 0 ]] || pre=(sudo --preserve-env=ACTIONS_RUNNER_INPUT_TOKEN)
    "${pre[@]}" runuser -u "$RUNNER_USER" -- \
        bash -c 'cd "$1" && export HOME="$2" && shift 2 && exec "$@"' _ "$dir" "$home" "$@"
}

validate_inputs() {
    [[ "$REPO" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || fail "--repo must look like owner/repo"
    [[ "$RUNNER_USER" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || fail "Invalid user name: $RUNNER_USER"
    [[ "$BASE_DIR" == /* ]] || fail "--dir must be an absolute path"
    id "$RUNNER_USER" &> /dev/null || fail "User '$RUNNER_USER' does not exist (run github-runner:create-user)"
    if [[ "$RUNNER_USER" == "root" ]]; then
        fail "Refusing to run the runner as root"
    fi
}

warn_if_public() {
    local is_private
    is_private="$(curl -fsS "https://api.github.com/repos/${REPO}" 2> /dev/null | jq -r '.private' 2> /dev/null || true)"
    if [[ "$is_private" == "false" ]]; then
        echo "⚠️  ${REPO} is public: pull requests from forks can run arbitrary code on this host." >&2
        echo "   Restrict fork workflows in the repository settings (Actions > General)." >&2
    fi
}

get_token() {
    if [[ -n "${GITHUB_RUNNER_TOKEN:-}" ]]; then
        printf '%s' "$GITHUB_RUNNER_TOKEN"
        return
    fi
    command -v gh &> /dev/null || fail "Set GITHUB_RUNNER_TOKEN or install and log in to the gh CLI"
    gh api -X POST "repos/${REPO}/actions/runners/registration-token" --jq '.token' \
        || fail "Could not get a registration token (admin rights on ${REPO} required)"
}

download_runner() {
    local plat release url sha asset_re
    case "$(uname -m)" in
        x86_64) plat="linux-x64" ;;
        aarch64 | arm64) plat="linux-arm64" ;;
        *) fail "Unsupported architecture: $(uname -m)" ;;
    esac

    if [[ "$RUNNER_VERSION" == "latest" ]]; then
        release="https://api.github.com/repos/actions/runner/releases/latest"
    else
        release="https://api.github.com/repos/actions/runner/releases/tags/v${RUNNER_VERSION#v}"
    fi

    TMP_DIR="$(mktemp -d)"
    curl -fsS "$release" -o "$TMP_DIR/release.json" || fail "Could not fetch the runner release"

    asset_re="^actions-runner-${plat}-[0-9.]+\\.tar\\.gz\$"
    url="$(jq -r --arg re "$asset_re" '[.assets[] | select(.name | test($re))][0].browser_download_url // empty' "$TMP_DIR/release.json")"
    [[ -n "$url" ]] || fail "No ${plat} runner asset found in release"

    # The release notes embed the SHA-256 of each asset
    sha="$(jq -r '.body' "$TMP_DIR/release.json" | tr -d '\r' \
        | sed -n "s/.*<!-- BEGIN SHA ${plat} -->\\([0-9a-f]\\{64\\}\\)<!-- END SHA ${plat} -->.*/\\1/p" | head -n1)"
    [[ -n "$sha" ]] || fail "Checksum for ${plat} not found in release notes"

    echo "⬇️  Downloading $(basename "$url")"
    curl -fsSL "$url" -o "$TMP_DIR/runner.tar.gz"
    echo "${sha}  $TMP_DIR/runner.tar.gz" | sha256sum --check --status || fail "Checksum mismatch"

    "${SUDO[@]}" tar -xzf "$TMP_DIR/runner.tar.gz" -C "$RUNNER_DIR" --no-same-owner
    "${SUDO[@]}" chown -R "$RUNNER_USER:" "$RUNNER_DIR"
}

main() {
    validate_inputs
    local repo_name="${REPO#*/}"
    RUNNER_DIR="${BASE_DIR%/}/${REPO}"
    [[ -n "$RUNNER_NAME" ]] || RUNNER_NAME="$(hostname -s)-${repo_name}"

    if "${SUDO[@]}" test -f "$RUNNER_DIR/.runner"; then
        echo "ℹ️  Runner already configured in $RUNNER_DIR, nothing to do (use github-runner:uninstall first to redo)"
        exit 0
    fi

    warn_if_public

    # Fetch the token first so we fail before touching the filesystem
    local token
    token="$(get_token)"

    "${SUDO[@]}" install -d -m 755 "$BASE_DIR" "$(dirname "$RUNNER_DIR")"
    "${SUDO[@]}" install -d -o "$RUNNER_USER" -g "$RUNNER_USER" -m 750 "$RUNNER_DIR"
    if ! "${SUDO[@]}" test -x "$RUNNER_DIR/config.sh"; then
        download_runner
    fi

    local args=(--unattended --replace --url "https://github.com/${REPO}" --name "$RUNNER_NAME")
    [[ -z "$LABELS" ]] || args+=(--labels "$LABELS")

    ACTIONS_RUNNER_INPUT_TOKEN="$token" run_as_user "$RUNNER_DIR" ./config.sh "${args[@]}"

    echo "✅ Runner '$RUNNER_NAME' configured in $RUNNER_DIR"
    echo "   Next: mise task run github-runner:start --repo $REPO"
}

main
