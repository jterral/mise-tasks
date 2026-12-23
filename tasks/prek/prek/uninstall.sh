#!/usr/bin/env bash
#MISE description="Uninstall all prek hooks"
#MISE depends=["prek:check-prerequisites"]

set -euo pipefail

prek uninstall
