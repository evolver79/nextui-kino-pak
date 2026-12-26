# Debian bullseye x86_64 cross-compiling to arm64: glibc 2.31, compatible with both tg5040 and h700. FFmpeg, libass,
# libmpv and SDL2_ttf are linked statically, so the pak needs only NextUI's SDL2, zlib and libc.
FROM debian:bullseye
RUN dpkg --add-architecture arm64 \
 && printf '%s\n' "deb http://archive.debian.org/debian bullseye main" \
      "deb http://archive.debian.org/debian bullseye-updates main" \
      "deb http://archive.debian.org/debian-security bullseye-security main" > /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends \
      gcc libc6-dev gcc-aarch64-linux-gnu g++-aarch64-linux-gnu make pkg-config git ca-certificates file xz-utils bzip2 curl \
      nasm python3-pip python3-jinja2 ninja-build qemu-user ffmpeg \
      zlib1g-dev:arm64 libsdl2-dev:arm64 \
 && pip3 install meson==1.11.2 \
 && git config --global --add safe.directory '*'
ENV PKG_CONFIG_LIBDIR=/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig
