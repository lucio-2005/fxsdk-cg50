#!/usr/bin/env bash
# Finds the newest versions of the tools and writes them to a file:
#   update.sh release    newest numbered versions, in versions/release.env
#   update.sh dev        newest commits of the dev branches, in versions/dev.env
set -euo pipefail
cd "$(dirname "$0")"

# List the branches and tags of a repository. The server is often slow.
list() {
    for attempt in 1 2 3 4 5; do
        timeout 180 git ls-remote "https://git.planet-casio.com/$1.git" && return
        echo "Listing $1 failed (attempt $attempt)" >&2
        sleep $((attempt * 20))
    done
    return 1
}

# Print the newest version and its commit: find_tool <NAME> <repository>
find_tool() {
    local refs version commit
    refs="$(list "$2")"
    if [ "$image" = dev ]; then
        version=dev
        commit="$(awk '$2 == "refs/heads/dev" { print $1 }' <<<"$refs")"
    else
        version="$(sed -nE 's|.*\trefs/tags/([0-9]+\.[0-9]+\.[0-9]+)$|\1|p' <<<"$refs" | sort -V | tail -n 1)"
        # A ^{} line has the commit when the tag is an object of its own
        commit="$(awk -v tag="refs/tags/$version" \
            '$2 == tag || $2 == tag "^{}" { c = $1 } END { print c }' <<<"$refs")"
    fi
    if [ -z "$version" ] || [ -z "$commit" ]; then
        echo "No version found for $1" >&2
        return 1
    fi
    echo "$1_VERSION=$version"
    echo "$1=$commit"
}

image="$1"
file="versions/$image.env"
new="$(mktemp)"
trap 'rm -f "$new"' EXIT

{
    head -n 1 "$file"
    find_tool FXSDK Lephenixnoir/fxsdk
    find_tool GINT Lephenixnoir/gint
    find_tool JUSTUI Lephenixnoir/JustUI
    find_tool FXLIBC Vhex-Kernel-Core/fxlibc
} >"$new"
cat "$new" >"$file"
