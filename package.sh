#!/bin/sh
# Builds dist/Kino.pak.zip with the pak's files at the top of the zip (the layout Pak Store expects).
# For a manual install, unzip it into a new folder: SD card Tools/tg5040/Kino.pak/ or Tools/h700/Kino.pak/.
set -e
cd "$(dirname "$0")"
build/build.sh >/dev/null
cp build/out/kino Kino.pak/kino
rm -rf Kino.pak/fonts && cp -r ui/dot/fonts Kino.pak/fonts
rm -rf Kino.pak/mpv && mkdir -p Kino.pak/mpv/fonts   # subtitles: mpv's config folder, Noto Sans in fonts/
cp deps/NotoSans-Regular.ttf deps/NotoSans-Bold.ttf Kino.pak/mpv/fonts/ && cp deps/NotoSans-OFL.txt Kino.pak/mpv/fonts/LICENSE-NotoSans.txt
rm -rf Kino.pak/licenses && cp -r licenses Kino.pak/licenses && cp LICENSE Kino.pak/LICENSE   # the program is GPL: licenses/README.txt
mkdir -p dist && rm -f dist/Kino.pak.zip
if command -v zip >/dev/null 2>&1; then
  (cd Kino.pak && zip -q -X -r ../dist/Kino.pak.zip kino launch.sh fonts mpv licenses LICENSE)
  unzip -l dist/Kino.pak.zip
else
  python3 -c '
import os, zipfile
items = ["kino", "launch.sh", "fonts", "mpv", "licenses", "LICENSE"]
with zipfile.ZipFile("dist/Kino.pak.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for item in items:
        p = os.path.join("Kino.pak", item)
        if os.path.isdir(p):
            for root, _, files in os.walk(p):
                for f in sorted(files):
                    fp = os.path.join(root, f)
                    z.write(fp, os.path.relpath(fp, "Kino.pak"))
        else:
            z.write(p, item)
'
  python3 -m zipfile -l dist/Kino.pak.zip
fi
