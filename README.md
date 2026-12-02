# Kino – video player for NextUI

Plays films and series on the TrimUI Brick, TrimUI Smart Pro (`tg5040`) and Anbernic RGxx H700 handhelds (`h700`), from the SD card's `Videos` folder or from a
[Jellyfin](https://jellyfin.org) server on the home network. Drawn with [Dot](https://github.com/evolver79/nextui-dotui),
the shared look of Kino, Musicdisk and Tuner.

*Kino* is the word for cinema in Norwegian, as in German, Swedish, Danish, Russian and many other languages. It comes
from the Greek *kínēma*, movement, by way of the cinematograph.

<p>
<img src="docs/screens/browse-series.png" width="49%" alt="Browsing a series: the selected episode's picture, facts and resume time on the left, the episodes as rows on the right">
<img src="docs/screens/browse-scrolled.png" width="49%" alt="A list scrolled down: the row before peeks out under the header and the next one under the last, both fading">
<img src="docs/screens/local-grid.png" width="49%" alt="A folder of films as covers, made from frames of the films or a picture next to them">
<img src="docs/screens/playing.png" width="49%" alt="Playing, paused: the controls in a band along the bottom, the time in dot-matrix numbers, rewind, play and forward, and a dotted progress bar; the subtitles above it">
<img src="docs/screens/playing-picker.png" width="49%" alt="The subtitle picker in the middle of the film: Off and English, the one in use marked">
<img src="docs/screens/next-episode.png" width="49%" alt="Up next: the next episode's picture and name, and a ten-second countdown in dots">
<img src="docs/screens/options.png" width="49%" alt="Options in four tabs: Picture, Audio, Subtitles and Brick">
<img src="docs/screens/options-audio.png" width="49%" alt="The Audio tab: the sound track, and the languages to prefer">
<img src="docs/screens/jellyfin-connect.png" width="49%" alt="Jellyfin Quick Connect: a six-digit code to approve in the Jellyfin app">
<img src="docs/screens/help-first-start.png" width="49%" alt="The buttons screen shown on the first start">
</p>

Screens rendered headless from the app with test clips (`build/shots.sh`).

Tested on the Brick, the Smart Pro and the Anbernic RG35XX H; each device gets the layout for its own screen (including 640×480, 720×480 and 720×720 on H700), and on the Smart Pro 16:9 films fill
the screen. On the Smart Pro:

<p>
<img src="docs/screens/smartpro-browse-series.png" width="49%" alt="Browsing a series on the Smart Pro's wide screen">
<img src="docs/screens/smartpro-local-grid.png" width="49%" alt="A folder of films as covers on the Smart Pro">
<img src="docs/screens/smartpro-playing.png" width="49%" alt="Playing on the Smart Pro, paused, the controls in a band along the bottom">
<img src="docs/screens/smartpro-next-episode.png" width="49%" alt="Up next on the Smart Pro">
</p>

- **Moves smoothly:** lists slide and their highlight slides with them; the row before and the row after peek out,
  fading, so you can see there's more; in the cover grid the focus ring glides from cover to cover. Long titles scroll
  when they're focused. The controls slide up from the bottom edge as a band, and waiting (starting, buffering,
  reconnecting) and choices (filter, aspect, sort) show as a card in the middle.
- **Hardware decoding:** H.264 and 8-bit HEVC up to 1080p play on the Brick's video engine (Allwinner CedarC, through
  an FFmpeg decoder in `src/cedar`), about one CPU core at 24 fps. Everything else decodes in software.
- **SD card:** folders and files as rows with a picture and the facts of the selected one (length, resolution, codec).
  A folder of films shows as covers instead: a picture next to the film (`Film.jpg`, `Film-poster.jpg`, or
  `poster.jpg` / `folder.jpg` in a film's folder), otherwise the best of four frames from the film.
- **Resume:** Kino remembers where you stopped. A resumes, X plays from the start; nearly finished counts as seen.
- **Jellyfin:** finds the server on the network and logs in with Quick Connect (a code you approve in the Jellyfin
  app). Continue watching and Next up first, films and series as a cover grid, seasons and episodes as rows. Plays
  directly when the Brick can, otherwise the server converts it. Progress is reported back to the server.
- **Up next:** when an episode ends, the next one plays after a 10-second countdown: the next file in the folder
  on the SD card, or the series' next episode on Jellyfin. A plays it now, B stays in the list. Options > Brick
  (Device on the Smart Pro and H700) > Play next episode turns it off.
- **Skip intro and credits:** on Jellyfin, where the server has marked a film's intro, recap, preview or end credits
  (Jellyfin's media segments), a button shows at the bottom right while they play and X skips them. An episode's end
  credits go straight to Up next.
- **Streaming over Wi-Fi:** Jellyfin quality in Options sets the most the server may send (2, 4 or 8 Mbit/s, or
  max; 4 by default, plenty for the screen and light on the Brick's 2.4 GHz Wi-Fi); bigger files are converted to
  fit. A card in the middle shows when a film is starting, buffering, waiting for the server or reconnecting, with
  a note when the Wi-Fi is weak. When the stream breaks off, Kino reconnects and carries on where it was (five tries); if that fails it goes
  back to the list with your place kept. Wi-Fi power saving is off while a Jellyfin film plays.
- **While playing:** picture filters (sharpen, warm, cool, black & white, retro CRT), aspect (original, 4:3, 16:9,
  stretch, zoom, or no bars: the film's own black bars cut away, so only pure black surrounds the picture), brightness
  (it keeps black black), contrast and deinterlacing.
- **Sound and subtitles in your language:** the Audio and Subtitles tabs in Options each have Prefer and Then, chosen
  from about 45 languages, and Kino picks the matching track itself (the film's own when neither is there). A track
  you choose yourself is kept: while playing, ▲ opens a picker in the middle with the sound tracks and subtitles. This works for Jellyfin too, also when the server converts the film. Subtitles are in
  Noto Sans, in four sizes, from the film, a file next to it or Jellyfin, and keep their shape with any aspect.

## Buttons

| | Browsing | Playing |
|---|---|---|
| A | open, play, resume | pause |
| B | back (quit at the top) | stop and save the place |
| X | play from the start | skip the intro, recap or credits (when the button shows) |
| Y | options | options |
| ◄ ► | a page (rows) or move (covers) | 10 seconds back, forward |
| ▲ | | sound track and subtitles: a picker (◄ ► between them, ▲ ▼ chooses, A or B closes) |
| ▼ | | to the progress bar to scrub; A jumps there |
| L1 / R1 | a page | picture filter |
| L2 / R2 | | aspect |
| SELECT | sort the covers: name, recently added, unwatched | subtitles on/off |
| MENU | quit | quit (the place is saved) |

In Options, L1 / R1 change the tab and X shows the buttons screen (it also opens on the first start). On Up next,
A plays the episode now and B stays in the list.

## Install

Copy `Kino.pak` into `Tools/tg5040/` (TrimUI) or `Tools/h700/` (Anbernic H700) on the SD card and put videos in `Videos/`. Settings, resume positions and the
picture cache are kept in NextUI's user data folder (`.userdata/<platform>/Kino`, where `<platform>` is `tg5040` or `h700`). Kino starts in `Videos`; B there goes
up to the SD card, where every folder shows (B at the SD card quits).

## Problems?

Open an [issue](https://github.com/evolver79/nextui-kino-pak/issues) and attach Kino's log: `.userdata/<platform>/logs/Kino.txt`
on the SD card (the run before is kept as `Kino.prev.txt`, so starting Kino again after a problem doesn't lose it).
It notes what Kino did with the network and the player; Jellyfin keys are cut out of it.

## Build

Needs Docker (an x86_64 Debian bullseye container cross-compiling to arm64). `git clone --recursive` (Dot is a submodule in `ui/dot`), then:

```sh
build/build.sh    # fetches the library sources, builds FFmpeg, libass and libmpv once (several minutes), then build/out/kino
build/shots.sh    # renders the screens headless to build/out/shots/*.png (DOT_SCREEN=1280x720, 720x480 or 720x720)
```

Copy `build/out/kino` and `ui/dot/fonts/` into `Kino.pak/`. (`deploy.sh` does that and copies the pak to the Brick
with a small private helper.)

## Licence

Kino's own code is MIT (`LICENSE`). The Kino program you install is built with FFmpeg (with its GPL parts on) and
mpv, which are GPL, so **the program as a whole is GPL 2 or later**. Its source is this repository: `build/fetch.sh`
downloads the exact library versions and `build/deps.sh` builds them. The other libraries have their own free licences:
libass (ISC), FreeType (FreeType License), FriBidi (LGPL 2.1), HarfBuzz (Old MIT) and cJSON (MIT). Every licence is in
`licenses/`, which also goes into the pak, and the fonts (Doto and Geist for the screens, Noto Sans for subtitles) are SIL OFL.

Portions of this software are copyright © 2023 The FreeType Project (www.freetype.org). All rights reserved.
