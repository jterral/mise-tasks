#!/usr/bin/env bash
#MISE description="Check prerequisites for github-runner tasks"
#MISE quiet=true
#MISE hide=true

set -euo pipefail

# runuser and useradd live in sbin, which is not in a regular user PATH
PATH="$PATH:/usr/sbin:/sbin"

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "❌ github-runner tasks only support Linux hosts"
    exit 1
fi

for tool in curl jq tar sha256sum systemctl runuser useradd; do
    if ! command -v "$tool" &> /dev/null; then
        echo "❌ $tool is required but not installed"
        exit 1
    fi
done

if [[ $EUID -ne 0 ]] && ! command -v sudo &> /dev/null; then
    echo "❌ Run as root or install sudo"
    exit 1
fi
