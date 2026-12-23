#!/usr/bin/env bash
#MISE description="Uninstall all prek hooks"
#MISE depends=["precommit:check-prerequisites"]

set -euo pipefail

prek uninstall
