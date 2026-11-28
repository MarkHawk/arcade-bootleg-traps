#!/usr/bin/env bash
# demo_elevator.sh ROM_FOLDER [trap|replay|all]: Elevator Action's demos, rebuilt from your own ROMs.
#
# trap (a few minutes): genuine `elevator` against edited copies built from your own elevator.zip by
#   scripts/patchzip.py (with the MCU device's ROM, m68705p5.zip, copied alongside, unedited). The edits are CPU
#   addresses and the new byte only; this script holds no ROM bytes, so it checks your set first with
#   `mame -verifyroms`. Each edit keeps the power-on ROM sum at 0 except "BAD ROM", which is the point of that one:
#     running sum: $34F0 (error-screen text) := $00 and $7C70 (unread filler) := $2A
#     BAD ROM:     $7F50 := $00
#     BAD HW:      $77B3 (the compare with the MCU's answer) := $18 and $7F51 := $BE
#   Same inputs on every side, play natural, nothing poked. Expected: genuine and edited identical until boot frame
#   24,578 (6 min 55 s at 59.185 frames a second), when the edited board's running sum fails, the Z80 sends the MCU a
#   bad command, and the MCU writes an "8" on the bottom text row ($C790) at every heartbeat from then on.
#   Output: taito/out/elevator-runsum-pair.gif (boot frames 24,530-24,680, every 3rd), elevator-poweron-checks.png.
#
# replay (about 30 minutes, two MAME runs side by side): the bootleg `elevatorb`, ROMs unedited, nothing poked,
#   replayed from seed 1796013157 with the bot in taito/elevatorb_replay.lua. Expected: at frame 513,082 (about 2.4
#   hours of emulated time) character-RAM copy 433 ends with 3,219 of 12,288 bytes wrong; the next copy (frames
#   514,398-514,409) is correct again. The comparison side rewrites the wrong bytes at the hit ("repaired by poke").
#   Output: taito/out/elevatorb-natural-garble-pair.gif (frames 513,850-514,150, every 6th).
#   The replay depends on MAME's exact timing: it was made with MAME 0.285 and 0.277 ROM sets.
#
# Runs through scripts/mame.sh. Logs, snapshots and images go to taito/out/ (not committed). Needs MAME and Pillow.
set -euo pipefail
ROMS=${1:?usage: taito/demo_elevator.sh ROM_FOLDER [trap|replay|all]}
WHAT=${2:-all}
cd "$(dirname "$0")/.."
mkdir -p taito/out
for s in elevator elevatorb; do
  scripts/mame.sh 120 -verifyroms "$s" -rompath "$ROMS" 2>&1 | grep -q "romset $s .*is good" \
    || { echo "mame -verifyroms $s failed on $ROMS: this demo needs the 0.277-era sets (see docs/ROMLIST.md)" >&2; exit 1; }
done
B=()
trap 'for d in "${B[@]}"; do rm -rf "$d"; done' EXIT
build() { local v=$1 d; shift; d=$(python3 scripts/patchzip.py "$ROMS" "$@"); B+=("$d"); printf -v "$v" %s "$d"; }   # VAR SET SPEC [--with ZIP]

run_trap() {  # name rompath frames snapfrom snapto step
  rm -rf "taito/out/elevator_$1"; mkdir -p "taito/out/elevator_$1"
  EA_FRAMES=$3 EA_SNAPFROM=$4 EA_SNAPTO=$5 EA_SNAPSTEP=$6 scripts/mame.sh 900 elevator -rompath "$2" -nothrottle \
    -seconds_to_run $(( $3 / 59 + 30 )) -snapshot_directory "taito/out/elevator_$1" \
    -autoboot_script taito/elevator_trap.lua 2>&1 | grep "^\[lua\]" > "taito/out/elevator_$1.log" || true
}

if [ "$WHAT" = trap ] || [ "$WHAT" = all ]; then
  I2=ba3__02.2764.ic2; I6=ba3__04-1.2764.ic6           # $2000-$3FFF and $6000-$7FFF
  build GEN elevator - --with m68705p5
  build SUM elevator "$I2:14F0:00,$I6:1C70:2A" --with m68705p5
  build ROM elevator "$I6:1F50:00" --with m68705p5
  build HW elevator "$I6:17B3:18,$I6:1F51:BE" --with m68705p5
  run_trap genuine "$GEN" 24900 24530 24680 3 & run_trap runsum "$SUM" 24900 24530 24680 3 &
  run_trap poweron_genuine "$GEN" 600 420 420 1 & run_trap badrom "$ROM" 600 420 420 1 & run_trap badhw "$HW" 600 420 420 1 &
  wait
  for s in genuine runsum; do
    echo "== $s"; grep -E "set elevator|SOFT RESET|pass complete|BAD COMMAND|MCU flags|MCU WRITES|MCU writes" "taito/out/elevator_$s.log"
  done
  GIF_FOOTER='Right: 2 ROM bytes changed ($34F0 error-screen text, $7C70 unread filler, power-on sum kept 0); play natural' \
  python3 scripts/gif_pair.py taito/out/elevator_genuine.log taito/out/elevator_genuine/elevator "genuine elevator f{f}" \
    taito/out/elevator_runsum.log taito/out/elevator_runsum/elevator "running sum tripped f{f}" \
    taito/out/elevator-runsum-pair.gif 24530-24680 --still 24560,24584 taito/out/elevator-runsum-still.png
  python3 - <<'PY'
from PIL import Image, ImageDraw, ImageFont
def font(n):
    for f in ("DejaVuSansMono.ttf", "DejaVuSans.ttf"):
        try: return ImageFont.truetype(f, n)
        except OSError: pass
    return ImageFont.load_default(n)
panels = [("poweron_genuine", "genuine elevator"), ("badrom", "$7F50 changed: ROM sum"),
          ("badhw", "$77B3 = $18 (+$7F51): MCU answer")]
pics = []
for name, cap in panels:
    p = Image.open("taito/out/elevator_%s/elevator/0000.png" % name).convert("RGB")
    p = p.resize((p.width * 2, p.height * 2), Image.Resampling.NEAREST)
    out = Image.new("RGB", (p.width, p.height + 40), (32, 32, 32)); out.paste(p, (0, 0))
    d = ImageDraw.Draw(out); d.fontmode = "1"; f = font(18)
    d.text(((out.width - d.textlength(cap, font=f)) / 2, p.height + 10), cap, font=f, fill=(255, 255, 255))
    pics.append(out)
sheet = Image.new("RGB", (sum(p.width for p in pics) + 8 * (len(pics) - 1), pics[0].height), (32, 32, 32))
x = 0
for p in pics: sheet.paste(p, (x, 0)); x += p.width + 8
sheet.save("taito/out/elevator-poweron-checks.png")
print("taito/out/elevator-poweron-checks.png: boot frame 420 of each")
PY
fi

if [ "$WHAT" = replay ] || [ "$WHAT" = all ]; then
  SEED=1796013157; HIT=513082
  if [ -f "$ROMS/elevatorb.zip" ]; then build BOOT elevatorb - --with elevator   # split set
  else build BOOT elevator -; fi                                                 # merged set: elevatorb is inside elevator.zip
  run_replay() {  # tag extra-env...
    local tag=$1; shift
    rm -rf "taito/out/elevatorb_$tag"; mkdir -p "taito/out/elevatorb_$tag"
    env "$@" EA_SEED=$SEED EA_HIT=$HIT EA_SNAPFROM=513850 EA_SNAPTO=514150 EA_STEP=6 scripts/mame.sh 14400 elevatorb \
      -rompath "$BOOT" -nothrottle -seconds_to_run $(( (HIT + 20000) / 59 + 300 )) \
      -snapshot_directory "taito/out/elevatorb_$tag" -autoboot_script taito/elevatorb_replay.lua 2>&1 \
      | grep "^\[lua\]" > "taito/out/elevatorb_$tag.log" || true
  }
  run_replay asrun & run_replay repaired EA_REPAIR=1 & wait
  for s in asrun repaired; do
    echo "== $s"; grep -E "set elevatorb|replay:|SUM read|CORRUPTION|HIT DAMAGE|REPAIR|NEXT COPY|DAMAGE:|STOPPED|not the expected" "taito/out/elevatorb_$s.log"
  done
  grep -q "CORRUPTION: copy 433 .* ended at frame $HIT, 3219 of" taito/out/elevatorb_asrun.log \
    || { echo "the replay did not reproduce the hit (different MAME version or ROMs?)" >&2; exit 1; }
  GIF_FOOTER="seen in natural play in MAME; right side repaired by poke for comparison" \
  python3 scripts/gif_pair.py taito/out/elevatorb_asrun.log taito/out/elevatorb_asrun/elevatorb "elevatorb as it happened f{f}" \
    taito/out/elevatorb_repaired.log taito/out/elevatorb_repaired/elevatorb "repaired by poke (comparison) f{f}" \
    taito/out/elevatorb-natural-garble-pair.gif 513850-514150 --still 513862,514042,514090 taito/out/elevatorb-natural-garble-still.png
fi
