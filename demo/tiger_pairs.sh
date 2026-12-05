#!/usr/bin/env bash
# demo/tiger_pairs.sh ROM_FOLDER [hb1|wrongc|all]: two side-by-side GIFs from identical scripted inputs, in MAME 0.285.
# ROM_FOLDER is one folder holding the 0.277-era merged tigerh.zip (it holds tigerhb1 and tigerhj). Needs MAME and Pillow.
# This folder holds scripts and GIFs only, no ROM bytes. Runs go through scripts/mame.sh (fresh NVRAM, headless, one
# ROM folder). Logs and snapshots go to demo/out/ (not committed). Each run is deterministic from boot.
#
#   hb1     tigerhb1, left: a read tap that models the device the bootleg's own check at $0F9C seems to want (INFERRED
#           from the code, not from a real board); right: MAME's own stub, with no such device. Lives POKED to 3
#           whenever below 2 on both sides, so play lasts to the 16th life start (the rest is natural). About three
#           minutes of emulated time (11,000+ frames, a few minutes of wall clock). Right side: 16 misses, then the
#           RAM-error screen ("RAM CHECK C1EA") and a stopped game. Left: no misses, play carries on.
#           Output: demo/tigerhb1-device-pair.gif (boot, an elapsed-time card, the error screen).
#   wrongc  tigerhj, left: MCU replies natural; right: the three data replies of the start-of-game round trip XOR 1
#           (FORCED by a read tap, no ROM edit, nothing else poked). Expected: "1UP" blinks on the left and stays
#           solid on the right. Output: demo/tigerhj-wrongc-pair.gif.
set -euo pipefail
ROMS=${1:?usage: demo/tiger_pairs.sh ROM_FOLDER [hb1|wrongc|all]}
WHAT=${2:-all}
cd "$(dirname "$0")/.."
mkdir -p demo/out
for s in tigerhb1 tigerhj; do
  scripts/mame.sh 120 -verifyroms "$s" -rompath "$ROMS" 2>&1 | grep -q "romset $s .*is good" \
    || { echo "mame -verifyroms $s failed on $ROMS: this demo needs the 0.277-era sets (see docs/ROMLIST.md)" >&2; exit 1; }
done
run() {  # name set mode frames snaps [lives]
  rm -rf "demo/out/$1"; mkdir -p "demo/out/$1"
  TD_MODE=$3 TD_FRAMES=$4 TD_SNAPS=$5 TD_LIVES=${6:-0} TD_LOG="demo/out/$1.log" scripts/mame.sh 900 "$2" -rompath "$ROMS" \
    -autoboot_script demo/tiger_demo.lua -seconds_to_run $(( $4 / 50 + 30 )) -nothrottle -snapshot_directory "demo/out/$1" \
    > "demo/out/$1.txt" 2>&1 || true
}
if [ "$WHAT" = hb1 ] || [ "$WHAT" = all ]; then
  S="1-221/20,661-741/20,11040-11300/6"
  run hb1_dev tigerhb1 b1dev 11310 "$S" 1 &
  run hb1_stub tigerhb1 b1stub 11310 "$S" 1 &
  wait
  python3 demo/make_gifs.py hb1
fi
if [ "$WHAT" = wrongc ] || [ "$WHAT" = all ]; then
  S="800-960/4"
  run wc_natural tigerhj natural 970 "$S" &
  run wc_forced tigerhj forcedc 970 "$S" &
  wait
  python3 demo/make_gifs.py wrongc
fi
