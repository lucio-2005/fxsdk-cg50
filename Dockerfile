# fxSDK toolchain for CASIO fx-CG 50 add-ins. See README.md.

FROM ubuntu:24.04 AS build
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bison build-essential ca-certificates cmake curl flex git pkg-config \
        python3 python3-pil texinfo xz-utils libgmp-dev libisl-dev libmpc-dev \
        libmpfr-dev libncurses-dev libpng-dev libusb-1.0-0-dev
# Which versions of the tools to use: release or dev
ARG VERSIONS=release
COPY toolchain.sh /
COPY versions/$VERSIONS.env /versions.env
RUN /toolchain.sh /opt/fxsdk /versions.env

FROM ubuntu:24.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates cmake git make python3 python3-pil python3-pip \
        python3-pyelftools libisl23 libmpc3 libpng16-16t64 && \
    pip install --break-system-packages --no-cache-dir ar==1.0.1 && \
    apt-get purge -y --auto-remove python3-pip && \
    rm -rf /var/lib/apt/lists/* && \
    git config --system --add safe.directory '*'
COPY --from=build /opt/fxsdk /opt/fxsdk
# Where the source of everything in the image can be found
COPY Dockerfile toolchain.sh SOURCES.md /usr/share/doc/fxsdk-cg50/
COPY --from=build /versions.env /usr/share/doc/fxsdk-cg50/
ENV PATH="/opt/fxsdk/bin:$PATH"
WORKDIR /src
