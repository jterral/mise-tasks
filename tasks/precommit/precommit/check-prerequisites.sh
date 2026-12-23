#!/usr/bin/env bash
#MISE description="Check prerequisites for prek"
#MISE quiet=true
#MISE hide=true

set -euo pipefail

if ! command -v prek &> /dev/null; then
    echo "❌ prek CLI is not installed"
    exit 1
fi
