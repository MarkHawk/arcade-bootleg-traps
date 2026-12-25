# Soldier Girl Amazon (Nichibutsu, 1986) – a wrong protection chip makes everyone invisible

[Back to the README](../README.md)

MAME sets `amazon`, `amazont` (Tecfri licence) and `amatelas` (Sei Senshi Amatelass). Main CPU: a 68000. Addresses are CPU addresses in `amazon`.
MAME 0.285, ROMs from 0.277 sets. No set of this game is marked as a bootleg in MAME.

## In short

**★ New (limited search):** the protection chip on this board hands the game a small piece of its own program. The game adds it up and asks the chip
for the right total. If the total is wrong, the piece is quietly wiped out, and **the player, the enemies and the shots are never drawn**. The game
carries on without them, with no message.

<img src="img/amazon-chip-pair.gif" width="720" alt="Soldier Girl Amazon, genuine on the left and a copy with one chip byte changed on the right, same inputs: the genuine side shows the player at the start of the path, the copy shows the same place with nobody there">

*Left: genuine `amazon`. Right: a copy we patched, with one byte of the protection chip's data changed. Same inputs on both sides, nothing poked:
a coin at frame 600 and Start at frame 800. The player can be seen on the left; on the right the player, enemies and shots are not drawn. In MAME.*

## The check

- **What it covers:** 16 bytes of program code that the Nichibutsu 1412M2 chip supplies. They are kept in memory at `$40D92` and hold two jumps. One leads to
  the routine at `$62FA`, which draws everything that moves. The other leads to `$805E`, which sets up a stage.
- **How:** `$76F2` adds the 16 bytes up, and `$7B4E` asks the chip for the right total.
- **When:** at power-on, then from time to time. It was seen again at about frames 3,400 and 5,800.
- **If it fails:** `$6072` writes "return" over the code, so both jumps do nothing.

The chip also supplies the high-score table the game starts with. If that table does not add up (`$6144`), the same code is wiped.

A copier could have left the chip out and guessed at its answers. Interpretation: the total is there to catch a guess that is nearly right.

## In MAME

Same inputs on both sides, nothing poked.

| | Genuine `amazon` | Copy with one chip byte changed |
|---|---|---|
| frame 1,440 | the player stands on the path | nobody can be seen |
| end of the game | normal | normal, still with nothing drawn |

`amazont` and `amatelas` have the same code at other addresses (the drawing routine is at `$62FC` and `$632E`), and the same chip data. Read from the
code; they were not run with a wrong chip.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms amazon 16.18g:0356:C0:C1`
2. Run `amazon` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Insert a coin, start, and look for the player.

## Prior art and sources checked

Published, and not claimed here:
- The board, the sets and the use of the chip: MAME 0.285's [`terracre.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/terracre.cpp).
- What the chip does: MAME 0.285's [`nb1412m2.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/nb1412m2.cpp).

Not found in the sources checked (limited search): the sum over the supplied code, and the invisible game. A limited search was made in December 2026.
The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made. It is not a dumped bootleg.
- The changed byte is in the chip's data. The game's own program was left alone.
