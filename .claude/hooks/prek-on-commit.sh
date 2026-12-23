#!/usr/bin/env bash
#
# Claude Code PreToolUse hook (matcher: Bash).
# When the Bash command contains "git commit", run `prek run` first and block
# the commit (exit code 2) with the last 30 lines of output if it fails.
set -euo pipefail

command -v jq &> /dev/null || { echo "jq is required for the prek hook" >&2; exit 1; }

COMMAND="$(jq -r '.tool_input.command // empty')"

case "$COMMAND" in
  *"git commit"*) ;;
  *) exit 0 ;;
esac

cd "${CLAUDE_PROJECT_DIR:-.}"

if command -v prek &> /dev/null; then
  PREK=(prek)
elif command -v mise &> /dev/null; then
  PREK=(mise exec prek -- prek)
elif command -v uvx &> /dev/null; then
  PREK=(uvx prek)
else
  echo "prek is not installed and neither mise nor uvx is available to install it" >&2
  exit 1
fi

if ! OUTPUT="$("${PREK[@]}" run 2>&1)"; then
  echo "prek run failed, fix the issues before committing:" >&2
  tail -n 30 <<< "$OUTPUT" >&2
  exit 2
fi
