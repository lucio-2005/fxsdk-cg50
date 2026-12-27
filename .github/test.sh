#!/usr/bin/env bash
# Checks that an image works: test.sh <image>
set -euo pipefail

folder="$(mktemp -d)"
trap 'rm -rf "$folder"' EXIT

# Run a command in the image, in the same way as in the README
run() {
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$folder:/src" "$image" "$@"
}
image="$1"

echo "Compiling a new add-in"
run fxsdk new addin
run sh -c 'cd addin && fxsdk build-cg'
ls -l "$folder"/addin/*.g3a

echo "Looking for JustUI and the Python packages"
run sh -c 'ls "$(fxsdk path sysroot)/sh3eb-elf/lib/libjustui-cg.a"'
run python3 -c 'import ar, elftools, PIL'

echo "The image works"
