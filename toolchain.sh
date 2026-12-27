#!/usr/bin/env bash
# Builds the fxSDK, its compiler, gint and JustUI for the fx-CG 50 from source:
#   toolchain.sh <install folder> <versions file>
#
# This is used by the Dockerfile. All sources are pinned: the ones updated by
# update.sh are in the versions file, and the others are below.
set -euo pipefail

PREFIX="$1"
# shellcheck source=versions/release.env
source "$2"
JOBS="$(nproc)"

CASIO=https://git.planet-casio.com
SH_ELF_GCC=fdbc1be7a84e88f45f9b768b7428ff33b77eb9bb # only for its patch
OPENLIBM=9828d2e3f265a882af6a5bba8ffe6a00c3eeb8d7
GCC_VERSION=14.1.0
GCC=cd0059a1976303638cea95f216de129334fc04d1
BINUTILS=2.42
BINUTILS_URL=http://archive.ubuntu.com/ubuntu/pool/main/b/binutils/binutils_2.42.orig.tar.xz
BINUTILS_SHA256=f6e4d41fd5fc778b06b7891457b3620da5ecea1006c6a4a41ae998109f85a800

log() { echo "[toolchain] $*"; }

# Get a single commit: fetch <folder> <url> <commit>
fetch() {
    git init -q "$1"
    for attempt in 1 2 3 4; do
        if timeout 600 git -C "$1" fetch -q --depth 1 "$2" "$3"; then
            git -C "$1" -c advice.detachedHead=false checkout -q "$3"
            log "fetched $1"
            return 0
        fi
        log "fetching $1 failed (attempt $attempt)"
        sleep $((attempt * 10))
    done
    return 1
}

# Run a command, only showing the end of its output if it fails
quiet() {
    local name="$1"; shift
    log "$name"
    "$@" >"$WORK/log" 2>&1 || { tail -n 60 "$WORK/log"; log "FAILED: $name"; exit 1; }
}

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

# Planète Casio's server is slow, so get everything at the same time
pids=()
fetch fxsdk    $CASIO/Lephenixnoir/fxsdk.git      $FXSDK      & pids+=($!)
fetch patches  $CASIO/Lephenixnoir/sh-elf-gcc.git $SH_ELF_GCC & pids+=($!)
fetch openlibm $CASIO/Lephenixnoir/OpenLibm.git   $OPENLIBM   & pids+=($!)
fetch fxlibc   $CASIO/Vhex-Kernel-Core/fxlibc.git $FXLIBC     & pids+=($!)
fetch gint     $CASIO/Lephenixnoir/gint.git       $GINT       & pids+=($!)
fetch JustUI   $CASIO/Lephenixnoir/JustUI.git     $JUSTUI     & pids+=($!)
fetch gcc https://github.com/gcc-mirror/gcc.git   $GCC        & pids+=($!)
curl -fsSL --retry 4 -o binutils.tar.xz "$BINUTILS_URL"
echo "$BINUTILS_SHA256  binutils.tar.xz" | sha256sum -c --quiet
for pid in "${pids[@]}"; do wait "$pid"; done

# gint gets its version from this tag, and JustUI checks it
git -C gint tag "$(sed -nE 's/^project\(Gint VERSION ([0-9.]+).*/\1/p' gint/CMakeLists.txt)"

export PATH="$PREFIX/bin:$PATH"
quiet "fxSDK: configure" cmake -S fxsdk -B fxsdk/build \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_BUILD_TYPE=Release \
    -DFXLINK_DISABLE_UDISKS2=ON -DFXLINK_DISABLE_SDL2=ON
quiet "fxSDK: build" make -C fxsdk/build -j"$JOBS" install

# Same options as in the sh-elf-binutils and sh-elf-gcc repositories. The C++
# compiler is included, but not its standard library.
sysroot="$(fxsdk path sysroot)"
options=(--prefix="$sysroot" --target=sh3eb-elf --with-multilib-list=m3,m4-nofpu
    --program-prefix=sh-elf- --enable-libssp --enable-lto --disable-nls)

tar xf binutils.tar.xz
mkdir build-binutils build-gcc
cd build-binutils
quiet "binutils: configure" ../binutils-$BINUTILS/configure "${options[@]}" \
    --disable-gdb MAKEINFO=true
quiet "binutils: build" make -j"$JOBS" MAKEINFO=true
quiet "binutils: install" make install-strip MAKEINFO=true
ln -sf "$sysroot"/bin/* "$PREFIX/bin/"
cd ..

patch -d gcc -s -N -p1 < patches/patches/gcc-$GCC_VERSION-libgcc-use-soft-fp.patch
cd build-gcc
quiet "gcc: configure" ../gcc/configure "${options[@]}" --enable-languages=c,c++ \
    --without-headers --disable-threads MAKEINFO=true
quiet "gcc: build" make -j"$JOBS" MAKEINFO=true all-gcc all-target-libgcc
quiet "gcc: install" make MAKEINFO=true install-strip-gcc install-strip-target-libgcc
ln -sf "$sysroot"/bin/* "$PREFIX/bin/"
cd ..

quiet "OpenLibm" make -C openlibm -f giteapc.make configure build install
quiet "fxlibc" make -C fxlibc -f giteapc.make configure build install
for lib in gint JustUI; do
    cd $lib
    quiet "$lib: configure" fxsdk build-cg -c
    quiet "$lib: build" fxsdk build-cg install
    cd ..
done
cd /
log "done"
