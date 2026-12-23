#!/usr/bin/env bash
#MISE description="Install prek hooks"
#MISE depends=["precommit:check-prerequisites"]

set -euo pipefail

prek install
