#!/bin/sh
# Builds build/out/kino for NextUI (tg5040 and h700) in an x86_64 Debian bullseye container cross-compiling to arm64.
# The first run also builds FFmpeg, libass and libmpv as static libraries (build/deps.sh); later runs reuse them.
# SDL2_ttf is linked statically too, so the binary needs only the device's SDL2, zlib and libc.
set -e
cd "$(dirname "$0")/.."
sh build/fetch.sh
docker build -q -t nextui-kino-build build >/dev/null
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w nextui-kino-build sh -c '
set -e
sh build/deps.sh >build/out/deps.log 2>&1 || { tail -40 build/out/deps.log; exit 1; }
export PKG_CONFIG_PATH=/w/build/out/prefix/lib/pkgconfig
L=/usr/lib/aarch64-linux-gnu
aarch64-linux-gnu-gcc -O2 -Wall -o build/out/kino src/*.c src/vendor/cJSON.c ui/dot/src/dot.c \
  -Iui/dot/src -Ibuild/out/prefix/include $(pkg-config --cflags sdl2) \
  -Lbuild/out/prefix/lib -lmpv -lass -lharfbuzz -lfribidi \
  $L/libSDL2_ttf.a -lfreetype \
  -lavfilter -lpostproc -lavformat -lavcodec -lswresample -lswscale -lavutil \
  $(pkg-config --libs sdl2) -lz -lstdc++ -latomic -lpthread -ldl -lrt -lm
cp build/out/kino build/out/kino.debug; aarch64-linux-gnu-strip build/out/kino
ls -la build/out/kino
echo needs: $(aarch64-linux-gnu-objdump -p build/out/kino | grep NEEDED | tr -s " " | cut -d" " -f3 | tr "\n" " ")
'
