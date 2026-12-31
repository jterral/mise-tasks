#!/usr/bin/env bash
#MISE description="Check prerequisites for git tasks"
#MISE quiet=true
#MISE hide=true

set -euo pipefail

for tool in git gh; do
    if ! command -v "$tool" &> /dev/null; then
        echo "❌ $tool is required but not installed"
        exit 1
    fi
done

if ! gh auth token &> /dev/null; then
    echo "❌ gh is not authenticated, run: gh auth login"
    exit 1
fi
