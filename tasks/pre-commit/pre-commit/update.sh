#!/usr/bin/env bash
#MISE description="Update prek hooks"
#MISE depends=["pre-commit:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

prek update
