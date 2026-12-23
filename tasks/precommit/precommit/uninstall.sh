#!/usr/bin/env bash
#MISE description="Uninstall all prek hooks"
#MISE depends=["precommit:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

prek uninstall
