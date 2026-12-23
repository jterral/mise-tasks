#!/usr/bin/env bash
#MISE description="Update prek hooks"
#MISE depends=["precommit:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

prek auto-update
