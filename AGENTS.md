# Instructions for AI tools

A container image with the fxSDK toolchain for the CASIO fx-CG 50.

## Where to read

- `README.md`: how to use the image, and what each version is
- `versions/*.env` and `toolchain.sh`: the exact versions of the tools and how they're built
- `SOURCES.md`: where each tool comes from, and its licence
- The tools' own documentation is at https://git.planet-casio.com/Lephenixnoir. In the image, gint's headers show every function: `ls "$(fxsdk path sysroot)/sh3eb-elf/include/gint"`.

## Changing the image

- Numbered images are never replaced or deleted, as other projects depend on them. Except for 0.0.0, they only have numbered versions of the tools.
- `versions/*.env` are written by `update.sh`, which runs every week. `release.env` can have versions that don't work together: no image is published then.
- Pin every source to a commit and list its licence in `SOURCES.md`. JustUI stays listed as NONE until its repository has a licence.
- `.github/test.sh <image>` tests an image.
- Make separate commits with clear names.
