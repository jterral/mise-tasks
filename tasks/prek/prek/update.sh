#!/usr/bin/env bash
#MISE description="Update prek hooks"
#MISE depends=["prek:check-prerequisites"]

set -euo pipefail

prek auto-update
