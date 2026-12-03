#!/usr/bin/env bash
#MISE description="Get the current version in CalVer format (YY.WW.N)"
#MISE depends=["version:check-prerequisites"]
#MISE quiet=true

set -euo pipefail

# %g (ISO year) pairs with %V (ISO week): %y would mismatch around January 1st.
# A single date call keeps both values consistent if the clock crosses midnight.
read -r year week < <(date +'%g %V')
# Base 10 drops the leading zero of the week (01 -> 1) without octal parsing
calver="${year}.$((10#${week}))"
minor=$(git tag -l "${calver}.*" | wc -l | tr -d ' ')
tag="${calver}.${minor}"

echo "$tag"
