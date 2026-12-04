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
# The patch is the highest existing patch of the week + 1, not the tag count:
# counting would reuse an existing tag after one is deleted (0, 1, 2 minus 1
# leaves 2 tags, so the next would be 2 again). Tags whose patch is not a
# number (e.g. 26.49.foo) are ignored; the glob also matches 26.49.1.2, which
# the numeric check rejects. Base 10 avoids octal parsing of values like 08.
patch=0
while IFS= read -r existing; do
  current="${existing#"${calver}."}"
  if [[ "$current" =~ ^[0-9]+$ ]] && (( 10#$current >= patch )); then
    patch=$((10#$current + 1))
  fi
done < <(git tag -l "${calver}.*")
tag="${calver}.${patch}"

echo "$tag"
