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
| [fxSDK](https://git.planet-casio.com/Lephenixnoir/fxsdk) | Creating and building projects, converting images and fonts |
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

## Versions

| Tag | What's in it |
|-|-|
| `1.0.0`, `1.1.0`... | Numbered versions of the tools. Never replaced |
| `latest` | The newest of those versions |
| `dev` | The newest commits of the tools' `dev` branches. Replaced often |

`0.0.0` is the first version, and the only one made from `dev` commits. Until `1.0.0` exists, it's also `latest`.

For builds that never change, use the image's `sha256` name, which is in the notes of each [release](../../releases):

```
ghcr.io/lucio-2005/fxsdk-cg50@sha256:...
```

There's no need to update regularly. Do it when you need a fix or something new from one of the tools.

## Changing the image

Every week, [GitHub Actions](.github/workflows/image.yml) looks for new versions of the fxSDK, gint, JustUI and FxLibc. If there are any, it builds and tests a new image, and only uploads it if it works. The versions are in [`versions`](versions).

GCC, Binutils and OpenLibm are only updated by hand, at the top of [`toolchain.sh`](toolchain.sh). To build an image after changing something, use **Run workflow** on the [Image workflow](../../actions/workflows/image.yml) and choose which one.

To build an image on your computer, run `docker build -t fxsdk-cg50 --build-arg VERSIONS=dev .`

## Licences

The files in this repository are under the [MIT licence](LICENSE). The tools in the image have their own licences, listed in [`SOURCES.md`](SOURCES.md) with where to find their source.
