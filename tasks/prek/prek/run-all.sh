#!/usr/bin/env bash
#MISE description="Run all prek tasks"
#MISE depends=["prek:check-prerequisites"]

set -euo pipefail

prek run --all-files
