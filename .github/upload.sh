#!/usr/bin/env bash
# Uploads the local image called "image":
#   upload.sh dev        replaces the dev image
#   upload.sh <version>  makes a new version, which becomes the latest
# This needs $IMAGE, the name to upload it to.
set -euo pipefail

push() {
    docker tag image "$IMAGE:$1"
    docker push "$IMAGE:$1"
}

if [ "$1" = dev ]; then
    push dev
    file=versions/dev.env
else
    if ! [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "'$1' isn't a version, such as 1.2.0" >&2
        exit 1
    fi
    # Projects depend on a version always being the same image
    if gh release view "v$1" >/dev/null 2>&1; then
        echo "Version $1 already exists" >&2
        exit 1
    fi
    push "$1"
    file=versions/release.env
fi

# Describe the image, with a name that always selects it
notes="$(mktemp)"
{
    echo "To always use exactly this image:"
    echo '```'
    docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$IMAGE:$1" |
        grep "^$IMAGE@" | head -n 1
    echo '```'
    echo "Made with:"
    echo '```'
    grep -v '^#' "$file"
    echo '```'
} >"$notes"

if [ "$1" != dev ]; then
    gh release create "v$1" --target "$(git rev-parse HEAD)" --title "$1" --notes-file "$notes"
    push latest
fi
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    { echo "Uploaded \`$IMAGE:$1\`."; echo; cat "$notes"; } >>"$GITHUB_STEP_SUMMARY"
fi
rm "$notes"
