#!/usr/bin/env bash
#MISE description="Install prek hooks"
#MISE depends=["pre-commit:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

prek install
