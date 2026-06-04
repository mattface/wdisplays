# Build environment for wdisplays.
#
# Build the image (compiles wdisplays as part of the build):
#   docker build -t wdisplays .
#
# The compiled binary lives at /src/build/src/wdisplays inside the image. To copy
# it back out to the host:
#   docker create --name wdisplays-tmp wdisplays
#   docker cp wdisplays-tmp:/src/build/src/wdisplays ./wdisplays
#   docker rm wdisplays-tmp
#
# wdisplays is a Wayland GUI and cannot meaningfully run inside this container;
# the image only provides a reproducible build environment.

FROM debian:trixie-slim

# Build requirements:
#   - build-essential / pkg-config : C toolchain
#   - meson, ninja-build           : build system
#   - libgtk-3-dev                 : GTK+3 (pulls in gdk-3.0 + glib dev tools)
#   - libepoxy-dev                 : GL function dispatch
#   - libwayland-dev               : wayland-client headers + libs
#   - libwayland-bin               : wayland-scanner code generator
#   - wayland-protocols            : xdg-output / xdg-shell protocol XML (>=1.17)
#   - libglib2.0-bin               : glib-compile-resources for GResources
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        pkg-config \
        meson \
        ninja-build \
        libgtk-3-dev \
        libepoxy-dev \
        libwayland-dev \
        libwayland-bin \
        wayland-protocols \
        libglib2.0-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

RUN meson setup build && ninja -C build

CMD ["/bin/bash"]
