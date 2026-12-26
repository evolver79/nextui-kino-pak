Kino's licences

Kino's own code (src/, apart from src/vendor) is MIT: see LICENSE next to this folder.

The kino program in this pak is built with these libraries, linked into it:

  FFmpeg 9.1        LGPL 2.1+, built with --enable-gpl (GPL filters): GPL 2+               LICENSE-FFmpeg.md
  libplacebo 7.387  LGPL 2.1+                                                              LICENSE-libplacebo.txt
  fast_float 9.0.2  MIT (one header, in libplacebo)                                        LICENSE-fast_float.txt
  mpv 0.42.0        GPL 2+ (libmpv)                                                        Copyright-mpv
  libass 0.17.5     ISC                                                                    COPYING-libass
  FreeType 2.15.0   FreeType License (FTL)                                                 LICENSE-FreeType.txt, FTL-FreeType.txt
  FriBidi 1.0.18    LGPL 2.1+                                                              COPYING-fribidi
  HarfBuzz 15.2.0   "Old MIT"                                                              COPYING-harfbuzz
  SDL2_ttf 2.24.0   zlib                                                                   LICENSE-SDL2_ttf.txt
  cJSON 1.7.19      MIT                                                                    LICENSE-cJSON

Because FFmpeg (as built) and mpv are GPL, the kino program as a whole is distributed under the GNU General Public
License, version 2 or later: COPYING.GPLv2.

Portions of this software are copyright © 2026 The FreeType Project (www.freetype.org). All rights reserved.

Source: https://github.com/evolver79/nextui-kino-pak. build/fetch.sh downloads the exact library versions above
(checked by SHA-256) and build/deps.sh shows how they are configured and built, including the Brick decoders added
to FFmpeg (src/cedar/cedardec.c). The fonts in fonts/ (Dot's: Doto, Geist) and mpv/fonts/ (Noto Sans, for subtitles) carry their own licences (SIL Open
Font License).
