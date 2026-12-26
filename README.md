# Kino – video player for NextUI

Plays films and series from the SD card (`Videos/`) or a [Jellyfin](https://jellyfin.org) server on your home network. Supports the TrimUI Brick, TrimUI Smart Pro (`tg5040`) and Anbernic RGxx H700 handhelds (`h700`). Drawn with [Dot](https://github.com/evolver79/nextui-dotui).

<p>
<img src="docs/screens/browse-series.png" width="49%" alt="Browsing a series">
<img src="docs/screens/local-grid.png" width="49%" alt="Cover grid">
<img src="docs/screens/playing.png" width="49%" alt="Playing with controls and subtitles">
<img src="docs/screens/options.png" width="49%" alt="Options">
</p>

## Features

- **SD card & cover grid:** browse folders and videos with thumbnails, runtime, codec and resume progress. Film folders display as a cover grid using local artwork (`Film.jpg`, `poster.jpg`, etc.) or extracted frames.
- **Jellyfin:** auto-discovers your server (or asks for its address when it can't find it) and signs in with Quick Connect. Supports Continue watching, Next up, cover grids, direct play or automatic transcoding, progress sync, Up next countdown, and Skip intro/recap/credits.
- **Audio & subtitles:** choose preferred audio and subtitle languages in Options, or press **▲** while playing to switch tracks on the fly. Renders embedded, external (`.srt`/`.ass`) and Jellyfin subtitles in Noto Sans across four sizes.
- **Picture controls:** picture filters (sharpen, warm, cool, black & white, retro CRT), aspect modes (including automatic black-bar cropping), brightness, contrast and deinterlacing.
- **Night dim:** makes the screen darker than its lowest brightness, in three steps (**START**, or in Options).
- **Performance:** Allwinner CedarC hardware decoding (H.264 / 8-bit HEVC up to 1080p) on TrimUI (`tg5040`), with software decoding on H700. Adapts automatically to `1024×768`, `1280×720`, `640×480`, `720×480` and `720×720` screens.

## Install

- **Pak Store:** install **Kino** under Tools.
- **Manual:** download `Kino.pak.zip` from [Releases](../../releases) and unzip it into `Tools/tg5040/Kino.pak/` (TrimUI) or `Tools/h700/Kino.pak/` (Anbernic H700) on your SD card.

Put local videos in `Videos/` on the SD card (press **B** at `Videos` to browse the rest of the card). Settings, resume positions and cache are stored in `.userdata/<platform>/Kino/`.

## Controls

| Button | Browsing | Playing |
|---|---|---|
| **A** | Open / play / resume | Pause |
| **B** | Back (quit at top) | Stop and save position |
| **X** | Play from start (on the Jellyfin row: add or change server) | Skip intro / recap / credits |
| **Y** | Options | Options |
| **◄ ►** | Page (list) / move (grid) | Seek ±10 s |
| **▲** | Move up | Audio & subtitle picker |
| **▼** | Move down | Scrub progress bar (**A** to jump) |
| **L1 / R1** | Page up / down | Cycle picture filter |
| **L2 / R2** | | Cycle aspect mode |
| **START** | Night dim: off, low, medium, high | The same |
| **SELECT** | Sort covers | Toggle subtitles |
| **MENU** | Quit | Quit (saves position) |

In Options, **L1 / R1** switch tabs and **X** opens the button guide.

## Troubleshooting

**Jellyfin isn't found:** Kino asks the network for the server (UDP port 7359). Servers in Docker without host networking, on another subnet or VLAN, or with *Enable auto discovery* turned off in Networking don't answer. When nothing answers (or with **X Add server** on the Jellyfin row), Kino asks for the server's IP address and port instead (▲▼ change a digit, ◀▶ move, A connects) and remembers it. A name or an `https://` address can be set in `.userdata/<platform>/Kino/jellyfin.txt` on the SD card, e.g. `server=https://jellyfin.example.com` (a bare `server=192.168.1.20` gets `http://` and port `8096`).

Open an [issue](https://github.com/evolver79/nextui-kino-pak/issues) and attach `.userdata/<platform>/logs/Kino.txt` (or `Kino.prev.txt` from the previous run). Jellyfin API keys are automatically redacted from logs.

## Build

Requires Docker (x86_64 Debian bullseye cross-compiling to arm64):

```sh
git clone --recursive https://github.com/evolver79/nextui-kino-pak.git
cd nextui-kino-pak
build/build.sh    # builds static deps once, then build/out/kino
package.sh        # builds dist/Kino.pak.zip
```

Run `build/shots.sh` to render headless screenshots (`DOT_SCREEN=1280x720`, `720x480` or `720x720`).

## Thanks

[Rhevin](https://github.com/Rhevin) found and fixed two playback bugs. Their [fork](https://github.com/Rhevin/nextui-kino-pak) adds H.264 and HEVC hardware decoding for the Anbernic H700, tested on the RG SP (build it yourself).

## Licence

Kino's own code is MIT ([LICENSE](LICENSE)). Because the distributed binary statically links GPL components (FFmpeg and mpv), **the compiled program is GPL-2.0-or-later**. Third-party licences (libass, FreeType, FriBidi, HarfBuzz, SDL2_ttf, libplacebo, fast_float, cJSON, Doto, Geist, Noto Sans) are included in `licenses/` and packaged inside `Kino.pak`.

Portions of this software are copyright © 2026 The FreeType Project (www.freetype.org). All rights reserved.
