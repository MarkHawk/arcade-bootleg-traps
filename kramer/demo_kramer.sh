#!/usr/bin/env bash
# Rebuild the genuine dphl legend still and paired GIF from the reader's own ROM folder.
# MAME 0.285, default switches, fresh NVRAM, natural game state.
# Logs, snapshots and the local INP stay in kramer/out/. Images go to docs/img/.
# Pass --gif after ROM_FOLDER to use the existing INP without recording a game.
# The pair suppresses only Cancel on the left at the input port read. Nothing poked.
# Run from a repository containing scripts/mame.sh and kramer/kramer_legend.lua.
set -euo pipefail
ROMS=${1:?usage: kramer/demo_kramer.sh ROM_FOLDER}
MODE=${2:-all}
[[ "$MODE" == "all" || "$MODE" == "--gif" ]] || { echo "Expected --gif or no second argument" >&2; exit 1; }
ROMS=$(realpath "$ROMS")
[[ "$ROMS" != *";"* ]] || { echo "Use one ROM folder" >&2; exit 1; }
cd "$(dirname "$0")/.."
mkdir -p kramer/out docs/img
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/tmp}
unset MAME_KEEP_NVRAM
scripts/mame.sh 30 -verifyroms dphl -rompath "$ROMS" > kramer/out/rom-audit.log 2>&1
cat kramer/out/rom-audit.log
run() {
    local mode=$1
    KRAMER_MODE=$mode scripts/mame.sh 50 dphl -rompath "$ROMS" -nothrottle \
        -seconds_to_run 10 -autoboot_delay 0 -autoboot_script kramer/kramer_legend.lua \
        -snapshot_directory kramer/out -snapname "$mode-%i" \
        -input_directory kramer/out "-$mode" dphl.inp > "kramer/out/$mode.log" 2>&1
    rg 'KRAMER|Total playback frames' "kramer/out/$mode.log"
}
if [ "$MODE" == "all" ]; then
    run record
    run playback
    cmp kramer/out/record-0000.png kramer/out/playback-0000.png
    cp kramer/out/playback-0000.png docs/img/dphl-kramer-legend.png
    echo "Frame 545 matched on recording and independent playback."
    echo "Still: docs/img/dphl-kramer-legend.png"
fi
test -s kramer/out/dphl.inp
for side in stand legend; do
    mkdir -p "kramer/out/$side"
    KRAMER_SIDE=$side scripts/mame.sh 50 dphl -rompath "$ROMS" -nothrottle \
        -seconds_to_run 12 -autoboot_delay 0 -autoboot_script kramer/kramer_pair.lua \
        -snapshot_directory "kramer/out/$side" -snapname %i \
        -input_directory kramer/out -playback dphl.inp > "kramer/out/$side.log" 2>&1
    rg 'KRAMER' "kramer/out/$side.log"
    rg -q 'KRAMER capture complete' "kramer/out/$side.log"
done
GIF_SCALE=1 GIF_MS=100 \
GIF_FOOTER="Ran in MAME 0.285, genuine dphl. Left: Stand only. Right: Stand + Cancel." \
python3 scripts/gif_pair.py kramer/out/stand.log kramer/out/stand 'Stand only f{f}' \
    kramer/out/legend.log kramer/out/legend 'Stand + Cancel f{f}' \
    docs/img/dphl-kramer-legend-pair.gif 300-702
