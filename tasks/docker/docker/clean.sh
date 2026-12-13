#!/usr/bin/env bash
#MISE description="Remove dangling Docker images"
#MISE depends=["docker:check-prerequisites"]

set -euo pipefail

docker image prune --force
