#!/bin/sh
# Runs inside the build container: builds FreeType, FriBidi, HarfBuzz, libass, SDL2_ttf, libplacebo, FFmpeg and libmpv as
# static libraries into build/out/prefix. Each version is built once; delete build/out/prefix/.<name>-<version> to build it again.
set -e
P=/w/build/out/prefix
S=/w/build/out/src
mkdir -p $P $S
export PKG_CONFIG_PATH=$P/lib/pkgconfig PKG_CONFIG="pkg-config --static" CFLAGS="-O2 -fPIC" CXXFLAGS="-O2 -fPIC"
J=-j8
CROSS=/tmp/aarch64.ini
cat > "$CROSS" <<'EOF'
[binaries]
c = 'aarch64-linux-gnu-gcc'
cpp = 'aarch64-linux-gnu-g++'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkgconfig = 'pkg-config'
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'aarch64'
endian = 'little'
EOF

unpack() { rm -rf $S/$1 && tar xf /w/deps/$2 -C $S; }

if [ ! -f $P/.freetype-2.15.0 ]; then
  unpack freetype-2.15.0 freetype-2.15.0.tar.xz && cd $S/freetype-2.15.0
  ./configure -q --host=aarch64-linux-gnu --prefix=$P --disable-shared --enable-static --with-zlib=no --with-bzip2=no --with-png=no \
    --with-harfbuzz=no --with-brotli=no >/dev/null
  make -s $J >/dev/null && make -s install >/dev/null && touch $P/.freetype-2.15.0 || exit 1
fi

if [ ! -f $P/.fribidi-1.0.18 ]; then
  unpack fribidi-1.0.18 fribidi-1.0.18.tar.xz && cd $S/fribidi-1.0.18
  meson setup build --cross-file "$CROSS" --prefix=$P --libdir=lib --default-library=static -Ddocs=false -Dbin=false -Dtests=false >/dev/null
  ninja -C build >/dev/null && ninja -C build install >/dev/null && touch $P/.fribidi-1.0.18 || exit 1
fi

if [ ! -f $P/.harfbuzz-15.2.0 ]; then
  unpack harfbuzz-15.2.0 harfbuzz-15.2.0.tar.xz && cd $S/harfbuzz-15.2.0
  meson setup build --cross-file "$CROSS" --prefix=$P --libdir=lib --default-library=static --auto-features=disabled -Dfreetype=enabled \
    -Dtests=disabled -Ddocs=disabled -Dutilities=disabled >/dev/null
  ninja -C build >/dev/null && ninja -C build install >/dev/null && touch $P/.harfbuzz-15.2.0 || exit 1
fi

if [ ! -f $P/.libass-0.17.5 ]; then
  unpack libass-0.17.5 libass-0.17.5.tar.xz && cd $S/libass-0.17.5
  ./configure -q --host=aarch64-linux-gnu --prefix=$P --disable-shared --enable-static --disable-fontconfig \
    --disable-require-system-font-provider --disable-asm >/dev/null
  make -s $J >/dev/null && make -s install >/dev/null && touch $P/.libass-0.17.5 || exit 1
fi

if [ ! -f $P/.sdl2_ttf-2.24.0 ]; then
  unpack SDL2_ttf-2.24.0 SDL2_ttf-2.24.0.tar.gz && cd $S/SDL2_ttf-2.24.0
  ./configure -q --host=aarch64-linux-gnu --prefix=$P --disable-shared --enable-static --disable-freetype-builtin --disable-harfbuzz >/dev/null
  make -s $J libSDL2_ttf.la >/dev/null && make -s install-libLTLIBRARIES install-libSDL2_ttfincludeHEADERS >/dev/null && touch $P/.sdl2_ttf-2.24.0 || exit 1
fi

# mpv needs libplacebo even for its software renderer; no graphics API in it. fast_float: bullseye's GCC can't read floats itself
if [ ! -f $P/.libplacebo-7.387.0 ]; then
  unpack libplacebo-v7.387.0 libplacebo-v7.387.0.tar.bz2 && cd $S/libplacebo-v7.387.0
  tar xf /w/deps/Vulkan-Headers-vulkan-sdk-1.4.370.0.tar.gz -C 3rdparty/Vulkan-Headers --strip-components=1   # its public headers include these, Vulkan or not
  mkdir -p 3rdparty/fast_float/include/fast_float && cp /w/deps/fast_float.h 3rdparty/fast_float/include/fast_float/
  CFLAGS="$CFLAGS -I$PWD/3rdparty/Vulkan-Headers/include" CXXFLAGS="$CXXFLAGS -I$PWD/3rdparty/Vulkan-Headers/include" \
  meson setup build --cross-file "$CROSS" --prefix=$P --libdir=lib --default-library=static --auto-features=disabled \
    -Dvulkan=disabled -Dopengl=disabled -Dlcms=disabled -Dshaderc=disabled -Dglslang=disabled -Dlibdovi=disabled -Dunwind=disabled -Dxxhash=disabled -Ddemos=false -Dtests=false >/dev/null
  ninja -C build >/dev/null && ninja -C build install >/dev/null && touch $P/.libplacebo-7.387.0 || exit 1
fi

CEDAR=$(cksum < /w/src/cedar/cedardec.c | cut -d' ' -f1)   # a changed decoder builds FFmpeg again
if [ ! -f $P/.ffmpeg-9.1-$CEDAR ]; then
  unpack ffmpeg-9.1 ffmpeg-9.1.tar.xz && cd $S/ffmpeg-9.1
  # Kino's decoders on the Brick's video engine (src/cedar): after FFmpeg's own, so those stay the default.
  cp /w/src/cedar/cedardec.c libavcodec/
  sed -i '0,/^\/\* external libraries \*\//s//extern const FFCodec ff_h264_cedar_decoder;\nextern const FFCodec ff_hevc_cedar_decoder;\n&/' libavcodec/allcodecs.c
  sed -i '/^OBJS-\$(CONFIG_H264_V4L2M2M_DECODER)/a OBJS-$(CONFIG_H264_CEDAR_DECODER)      += cedardec.o\nOBJS-$(CONFIG_HEVC_CEDAR_DECODER)      += cedardec.o' libavcodec/Makefile
  # Every decoder, demuxer, parser and filter; nothing that writes, no devices, no hwaccels (the engine is cedardec).
  # Network on (http, hls: Jellyfin on the LAN); no TLS yet.
  ./configure --prefix=$P --enable-static --disable-shared --enable-gpl --enable-pic \
    --enable-cross-compile --arch=aarch64 --target-os=linux --cross-prefix=aarch64-linux-gnu- --pkg-config=pkg-config \
    --disable-programs --disable-doc --disable-debug --disable-encoders --disable-muxers --disable-devices \
    --disable-hwaccels --disable-vaapi --disable-vdpau --disable-xlib --disable-libxcb --disable-sdl2 \
    --disable-iconv --disable-lzma --disable-bzlib --enable-network --enable-zlib >/dev/null
  make -s $J >/dev/null && make -s install >/dev/null && touch $P/.ffmpeg-9.1-$CEDAR || exit 1
fi

YUV=$(cksum < /w/build/mpv-sw-yuv.py | cut -d' ' -f1)   # a changed patch builds mpv again
if [ ! -f $P/.mpv-0.42.0-alsa-$YUV ]; then
  unpack mpv-0.42.0 mpv-0.42.0.tar.gz && cd $S/mpv-0.42.0
  python3 -I /w/build/mpv-sw-yuv.py video/out/libmpv_sw.c || exit 1
  # libmpv only; video comes out through the software render API, sound through SDL2, on the H700 through ALSA.
  meson setup build --cross-file "$CROSS" --prefix=$P --libdir=lib --default-library=static --auto-features=disabled \
    -Dlibmpv=true -Dcplayer=false -Dbuild-date=false -Dmanpage-build=disabled -Dhtml-build=disabled \
    -Dpdf-build=disabled -Dsdl2-audio=enabled -Dalsa=enabled -Dzlib=enabled -Diconv=disabled -Dgl=disabled -Dvulkan=disabled -Dlua=disabled -Djavascript=disabled
  ninja -C build >/dev/null && ninja -C build install >/dev/null && touch $P/.mpv-0.42.0-alsa-$YUV || exit 1
fi
echo deps ok
