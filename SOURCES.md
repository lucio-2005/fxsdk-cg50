# Sources and licences

The programs and libraries in `/opt/fxsdk` were compiled by `toolchain.sh`. The exact version of each source is in that file or in `versions.env`, next to it in the image. They weren't modified, except GCC as described below.

| Component | Source | Licence |
|-|-|-|
| GCC 14.1.0 | [github.com/gcc-mirror/gcc](https://github.com/gcc-mirror/gcc/tree/releases/gcc-14.1.0), a mirror of [gcc.gnu.org](https://gcc.gnu.org) | GPLv3 or later; libgcc has the GCC Runtime Library Exception |
| Patch for GCC's libgcc | [Lephenixnoir/sh-elf-gcc](https://git.planet-casio.com/Lephenixnoir/sh-elf-gcc) | Same as GCC |
| Binutils 2.42 | [Ubuntu's archive](http://archive.ubuntu.com/ubuntu/pool/main/b/binutils/binutils_2.42.orig.tar.xz), from [gnu.org](https://www.gnu.org/software/binutils/) | GPLv3 or later |
| fxSDK | [Lephenixnoir/fxsdk](https://git.planet-casio.com/Lephenixnoir/fxsdk) | MIT |
| gint | [Lephenixnoir/gint](https://git.planet-casio.com/Lephenixnoir/gint) | Free to use, share and modify, according to its README |
| JustUI | [Lephenixnoir/JustUI](https://git.planet-casio.com/Lephenixnoir/JustUI) | NONE |
| FxLibc | [Vhex-Kernel-Core/fxlibc](https://git.planet-casio.com/Vhex-Kernel-Core/fxlibc) | CC0; see its README for third-party code |
| OpenLibm | [Lephenixnoir/OpenLibm](https://git.planet-casio.com/Lephenixnoir/OpenLibm) | MIT, BSD, ISC and public domain; see its LICENSE.md |

The Python package [ar](https://pypi.org/project/ar/) 1.0.1 comes from PyPI. Everything else comes from Ubuntu 24.04 packages. Their licences are in `/usr/share/doc`, and `apt-get source <package>` gets their source.
