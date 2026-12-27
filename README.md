# fxSDK for the fx-CG 50, in a container

Compile add-ins for the CASIO fx-CG 50 (Graph 90+E) without installing or building the toolchain yourself. All you need is Docker.

This is an unofficial build. The tools are made by [Lephenixnoir](https://git.planet-casio.com/Lephenixnoir) and the [Planète Casio](https://www.planet-casio.com) community.

## Quick start

On Linux or macOS, create a project and compile it:

```bash
alias cg50='docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/src" ghcr.io/lucio-2005/fxsdk-cg50'

cg50 fxsdk new my-addin
cd my-addin
cg50 fxsdk build-cg
```

This makes a `.g3a` file, which you can copy to the calculator by USB. For a project that you already have, run the last command in its folder.

## What's inside

| Tool | Used for |
|-|-|
| [fxSDK](https://git.planet-casio.com/Lephenixnoir/fxsdk) 2.11 | Creating and building projects, converting images and fonts |
| GCC 14.1 and Binutils 2.42 | Compiling C and C++ for the calculator's SH4 processor |
| [gint](https://git.planet-casio.com/Lephenixnoir/gint) | Screen, keyboard, timers and files |
| [JustUI](https://git.planet-casio.com/Lephenixnoir/JustUI) | Menus and other interface elements |
| [FxLibc](https://git.planet-casio.com/Vhex-Kernel-Core/fxlibc) and [OpenLibm](https://git.planet-casio.com/Lephenixnoir/OpenLibm) | Standard C and maths functions |
| Python 3, with `pyelftools` and `ar` | Building native MicroPython modules |

It doesn't have the C++ standard library, or gint and JustUI for other calculators. The image is for x86-64 computers and is a download of about 400 MB.

## In GitHub Actions

```yaml
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - run: |
          docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
            -v "$PWD:/src" ghcr.io/lucio-2005/fxsdk-cg50 fxsdk build-cg
```

`latest` changes when the tools are updated. To always use the same version, add one of the [other tags](../../pkgs/container/fxsdk-cg50) to the image's name.

## Changing the image

[`toolchain.sh`](toolchain.sh) builds the tools from source, and the [`Dockerfile`](Dockerfile) puts them in the image. To update a tool, change its commit at the top of `toolchain.sh`. After a push to `main`, [GitHub Actions](.github/workflows/image.yml) builds, tests and uploads the new image.

To build it on your computer, run `docker build -t fxsdk-cg50 .`

## Licences

The files in this repository are under the [MIT licence](LICENSE). The tools in the image have their own licences, listed in [`SOURCES.md`](SOURCES.md) with where to find their source.
