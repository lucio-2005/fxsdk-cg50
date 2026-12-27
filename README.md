# fxSDK image for the fx-CG 50

A container image with everything needed to compile add-ins for the CASIO fx-CG 50: the [fxSDK](https://git.planet-casio.com/Lephenixnoir/fxsdk), its `sh-elf` GCC compiler for C and C++, [gint](https://git.planet-casio.com/Lephenixnoir/gint), [JustUI](https://git.planet-casio.com/Lephenixnoir/JustUI) and the C library. It also has the Python packages needed to build native MicroPython modules. Building all this takes a while, so GitHub Actions does it here once.

This is an unofficial build. The tools are made by Lephenixnoir and the [Planète Casio](https://www.planet-casio.com) community.

## Usage

In the folder of an add-in:

```bash
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/src" \
    ghcr.io/lucio-2005/fxsdk-cg50 fxsdk build-cg
```

`latest` is the newest version. For builds that don't change over time, use one of the [other tags](../../pkgs/container/fxsdk-cg50).

The C++ standard library and the fx-9860G and fx-CP 400 versions of gint and JustUI aren't included.

## Updating

Change the commits at the top of [`toolchain.sh`](toolchain.sh) and push to `main`. A new image is built and uploaded when the files it's made from change.

## Licences

See [`SOURCES.md`](SOURCES.md). It's also in the image, in `/usr/share/doc/fxsdk-cg50`, along with the build scripts.
