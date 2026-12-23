#!/usr/bin/env bash
#MISE description="Run prek hook"
#MISE depends=["pre-commit:check-prerequisites"]
#USAGE arg "<hook>" help="Name of the prek hook to run"
#MISE quiet=true

set -euo pipefail

HOOK_NAME="${usage_hook:?}"

prek run "$HOOK_NAME" --all-files
