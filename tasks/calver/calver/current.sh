#!/usr/bin/env bash
#MISE description="Get the current version in CalVer format (YY.WW.N)"
#MISE depends=["calver:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

calver=$(date +'%y.%V')
minor=$(git tag -l "${calver}.*" | wc -l | tr -d ' ')
tag="${calver}.${minor}"

echo "$tag"
