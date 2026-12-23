#!/usr/bin/env bash
#MISE description="Update prek hooks"
#MISE depends=["precommit:check-prerequisites"]

set -euo pipefail

prek auto-update
