# Minky Monkey (Technos Japan, 1982) – change the staff page and the game never reaches its demo

[Back to the README](../README.md)

MAME sets `mmonkey` and `mmonkeyj` (Technos Japan / Roller Tron). One 6502 with scrambled opcodes (MAME: DECO C10707). Addresses are CPU
addresses in `mmonkey`. MAME 0.285, ROMs from 0.277 sets. No set of this game is marked as a bootleg in MAME.

## In short

**★ New (limited search):** left alone, Minky Monkey shows a page that begins PRODUCED BY TECHNOS JAPAN CORP. AND ROLLER TRON
CORP. and goes on to its staff. The game then adds up the whole screen. If the total is wrong, **the game starts again from the
beginning**, about every 24 seconds, and never gets as far as its demo.

<img src="img/mmonkey-loop-pair.gif" width="720" alt="Minky Monkey left alone, genuine on the left and a patched copy on the right: the genuine side goes on to its demo, while the copy starts again after its staff page and is back at the title">

*Left: genuine `mmonkey`. Right: a copy we patched, with one letter changed so that the staff page reads ARODUCED BY. No inputs on
either side, nothing poked. The genuine game goes on to its demo. The copy starts again at frame 1,387 and never gets there. In MAME.*

## The check

- **What it covers:** all of screen memory, `$3D00` to `$3FFF`, with the page of names on it. The [sum](../README.md#terms-used) must
  be `$9B`.
- **When:** the code at `$C76A` runs each time the attract mode shows that page.
- **If it fails:** the code at `$C78F` to `$C791` puts the wrong total into the stack pointer. The next return goes astray and the program starts again.

The page itself is no secret: the attract mode shows it to everyone.

## In MAME

No inputs on either side, nothing poked:

| | Genuine `mmonkey` | Copy with ARODUCED BY |
|---|---|---|
| after the staff page | goes on to its demo | starts again |
| restarts | none | frames 1,387, 2,743, 4,099, 5,455 and 6,811: every 1,356 frames, about 24 seconds |

The same change to `mmonkeyj` has the same result. What happens when a coin goes in was not tested.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms mmonkey mmonkey.a4:0003:10:01`
2. Run `mmonkey` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Leave it alone for a minute. The staff page comes up, then the title again, and no demo.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`btime.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/btime.cpp).

Not found in the sources checked (limited search): the check and the restart. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Only the attract mode was run. Play on a patched copy was not tested.
