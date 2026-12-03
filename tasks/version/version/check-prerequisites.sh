#!/usr/bin/env bash
#MISE description="Check prerequisites for version tasks"
#MISE quiet=true
#MISE hide=true

set -euo pipefail

if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed"
    exit 1
fi

if ! git rev-parse --is-inside-work-tree &> /dev/null; then
    echo "❌ Not inside a git repository"
    exit 1
fi
