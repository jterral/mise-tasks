#!/usr/bin/env bash
#MISE description="Run all prek tasks"
#MISE depends=["precommit:check-prerequisites"]

set -euo pipefail

prek run --all-files
