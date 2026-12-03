#!/usr/bin/env bash
#MISE description="Check that the GitVersion CLI is installed"
#MISE quiet=true
#MISE hide=true
#MISE depends=["version:check-prerequisites"]

set -euo pipefail

if ! command -v gitversion &> /dev/null; then
    echo "❌ GitVersion CLI is not installed"
    exit 1
fi
