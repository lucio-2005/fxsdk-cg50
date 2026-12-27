#!/usr/bin/env bash
# Prints the version for a new release: 1.0.0 after 0.0.0, then 1.1.0, 1.2.0...
set -euo pipefail

current="$(gh release view --json tagName --jq .tagName)"
IFS=. read -r major minor _ <<<"${current#v}"
if [ "$major" = 0 ]; then
    echo 1.0.0
else
    echo "$major.$((minor + 1)).0"
fi
