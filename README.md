# Kino – video player for NextUI

Plays films and series from the SD card (`Videos/`) or a [Jellyfin](https://jellyfin.org) server on your home network. Supports the TrimUI Brick, TrimUI Smart Pro (`tg5040`) and Anbernic RGxx H700 handhelds (`h700`). Drawn with [Dot](https://github.com/evolver79/nextui-dotui).

<p>
<img src="docs/screens/browse-series.png" width="49%" alt="Browsing a series">
<img src="docs/screens/local-grid.png" width="49%" alt="Cover grid">
<img src="docs/screens/playing.png" width="49%" alt="Playing with controls and subtitles">
<img src="docs/screens/options.png" width="49%" alt="Options">
<img src="docs/screens/library-covers.png" width="49%" alt="Videos as covers">
<img src="docs/screens/library-list.png" width="49%" alt="Videos as a list">
</p>

## Features

- **SD card & cover grid:** browse folders and videos with thumbnails, runtime, codec and resume progress. Film folders display as a cover grid using local artwork (`Film.jpg`, `poster.jpg`, etc.) or extracted frames. Folders named `Title (2024)` show their year, and folders show the size and codec of their first video.
- **Library view:** the Library tab in Options shows films and series as a list with an info card instead of covers, on the SD card and in Jellyfin.
- **Jellyfin:** auto-discovers your server (or asks for its address when it can't find it) and signs in with Quick Connect. Supports Continue watching, Next up, cover grids, direct play or automatic transcoding, progress sync, Up next countdown, and Skip intro/recap/credits.
- **Downloads:** press **R2** on a film or episode in Jellyfin to keep it on the SD card, in `Videos/Downloads`, with its cover and subtitles. It plays without Wi-Fi, and a download that breaks off goes on where it was. Kino has to be open; downloads wait while a film streams. What's still coming in is at the top of the Downloads folder. With ◀ ▶ you choose between **Original**, the file as it is, and **Small**: the server converts it to at most 720p, under 1 GB an hour. Films Kino can't play as they are (10-bit, HDR, 4K) come as Small.
- **Scrubbing & battery:** press **▼** while playing to scrub, with a picture of where you'll land (decoded from the film, or Jellyfin's trickplay images when the server has them; up to 1080p). The controls also tell you what time the film will be over (if the handheld's clock is set) and how much battery is left.
- **Audio & subtitles:** choose preferred audio and subtitle languages in Options, or press **▲** while playing to switch tracks on the fly. Renders embedded, external (`.srt`/`.ass`) and Jellyfin subtitles in Noto Sans across four sizes.
- **Picture controls:** picture filters (sharpen, warm, cool, black & white, retro CRT), aspect modes (including automatic black-bar cropping), brightness, contrast and deinterlacing.
- **Night dim:** makes the screen darker than its lowest brightness, in three steps (**START**, or in Options).
- **Recently played:** the last 3 films and episodes you played from `Videos`, in a list of their own under Jellyfin. The Library tab in Options changes how many (up to 10), or turns it off.
- **Sleep when idle** (H700): a paused film or a menu left alone for 30 seconds, 1 minute or 1.5 minutes puts the handheld to sleep, not while it charges or downloads. The power button wakes it where it was, a film still paused. Off at first; the last tab in Options turns it on.
- **Hidden files:** the Library tab in Options can list files and folders whose names start with a dot.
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
| **X** | Play from start (on the Jellyfin row: add or change server) | Skip intro / recap / credits (Jellyfin's marks, or chapters named Opening / Ending in a file on the card; the button fades after 5 s, X goes on working) |
| **Y** | Options | Options |
| **◄ ►** | Page (list) / move (grid) | Seek ±10 s |
| **▲** | Move up | Audio & subtitle picker |
| **▼** | Move down | Scrub progress bar (**A** to jump) |
| **L1 / R1** | Page up / down | Cycle picture filter |
| **L2 / R2** | **R2**: download from Jellyfin, or delete a download | Cycle aspect mode |
| **START** | Night dim: off, low, medium, high | The same |
| **SELECT** (short press) | Sort library | Toggle subtitles |
| **MENU** (short press) | Quit | Quit (saves position) |
| **MENU + volume** | Screen brightness (NextUI) | Screen brightness (NextUI) |
| **SELECT + volume** | Colour temperature (NextUI) | Colour temperature (NextUI) |

In Options, **L1 / R1** switch tabs and **X** opens the button guide.

## Troubleshooting

**Jellyfin isn't found:** Kino asks the network for the server (UDP port 7359). Servers in Docker without host networking, on another subnet or VLAN, or with *Enable auto discovery* turned off in Networking don't answer. When nothing answers (or with **X** on the Jellyfin row), Kino asks for the address: type a name (`jellyfin.example.com`) or numbers (`192.168.1.20`) with the d-pad and **A**; **X** deletes, **L1 / R1** move in it and **Y** connects. A name is tried with `https://` first, then `http://`; numbers get `http://`. `http://` ones use port `8096` unless you type another. Backing out keeps the login you had. The address is `server=` in `.userdata/<platform>/Kino/jellyfin.txt` on the SD card: if the same server gets a new address, changing it there keeps you logged in.

**The server's certificate (`https://`):** Kino only connects when the certificate is valid and signed by an authority browsers trust, such as Let's Encrypt. *Wrong date?* means the certificate isn't valid today: check the handheld's clock. *Not trusted* means the address doesn't match the certificate, or it's self-signed, which Kino doesn't accept.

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

[Rhevin](https://github.com/Rhevin) wrote most of the graphics chip work in 1.4.0 and seven of the changes in 1.5.0, among them dimming with START, the volume and brightness bars on Anbernic and faster styled subtitles. In 1.6.0 Recently played, hidden files, the "Show - 02" episode names and reading films in bursts are theirs. They have also found and fixed several playback bugs. Their [fork](https://github.com/Rhevin/nextui-kino-pak) adds H.264 and HEVC hardware decoding for the Anbernic H700, tested on the RG SP (build it yourself).

## Licence

Kino's own code is MIT ([LICENSE](LICENSE)). Because the distributed binary statically links GPL components (FFmpeg and mpv), and OpenSSL, whose licence goes with version 3 of the GPL, **the compiled program is GPL-3.0-or-later**. Third-party licences (OpenSSL, libass, FreeType, FriBidi, HarfBuzz, SDL2_ttf, libplacebo, fast_float, cJSON, Doto, Geist, Noto Sans) are included in `licenses/` and packaged inside `Kino.pak`.

Portions of this software are copyright © 2026 The FreeType Project (www.freetype.org). All rights reserved.
