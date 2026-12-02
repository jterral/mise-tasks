#!/usr/bin/env bash
#MISE description="Get the current SemVer version computed by GitVersion"
#MISE depends=["gitversion:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

# Requires GitVersion 7 (POSIX-style options and v7 configuration format)
gitversion --show-variable SemVer
