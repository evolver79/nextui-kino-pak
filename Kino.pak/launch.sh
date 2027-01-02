#!/bin/sh
# Kino: video player for NextUI. Plays what's under /mnt/SDCARD/Videos. Settings, resume positions and the
# thumbnail cache are kept in NextUI's user data folder.
cd "$(dirname "$0")"
mkdir -p "$USERDATA_PATH/Kino"
# The log of the run before is kept as Kino.prev.txt (a problem, then Kino started again to look: still there)
grep -aqs "^watchdog: main loop stuck" "$LOGS_PATH/Kino.txt" && cp -f "$LOGS_PATH/Kino.txt" "$LOGS_PATH/Kino.hang.txt"   # a freeze: kept for longer
[ -f "$LOGS_PATH/Kino.txt" ] && mv -f "$LOGS_PATH/Kino.txt" "$LOGS_PATH/Kino.prev.txt"
# NextUI starts paks at full CPU speed; films need little of it. NextUI sets its own speed again afterwards.
[ "$PLATFORM" = h700 ] && sh "$SYSTEM_PATH/bin/governor.sh" auto
./kino "$USERDATA_PATH/Kino" "$PWD" > "$LOGS_PATH/Kino.txt" 2>&1
