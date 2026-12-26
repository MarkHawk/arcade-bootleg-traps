# Check Man (Zilec-Zenitone, 1982) – change the hidden name and the game keeps your credit

[Back to the README](../README.md)

MAME sets `checkman` (Zilec-Zenitone) and `checkmanj` (Jaleco licence). One Z80 for the game. Addresses are CPU addresses in `checkman`. The
program ROMs are scrambled, so the bytes in the files are not the bytes the Z80 sees. MAME 0.285, ROMs from 0.277 sets. No set of this
game is marked as a bootleg in MAME.

## In short

**★ New (limited search):** Check Man holds the name ZILEC twice in its program, once plainly and once disguised. As each new game starts it
compares one letter of the two. If they differ, **the credit is taken and the game goes back to its attract mode**.

<img src="img/checkman-zilec-pair.gif" width="720" alt="Check Man after the same coin and Start, genuine on the left and a patched copy on the right: the genuine game starts, while the copy shows CREDITS 00 and goes on with its demo">

*Left: genuine `checkman`. Right: a copy we patched, with the hidden name ZILE changed. The same coin and Start on both sides, nothing
poked. The genuine game starts. The copy takes the credit and goes back to its attract mode. In MAME.*

## The check

- **What it covers:** the letters Z, I, L and E of the name at `$21C4`, against a copy at `$1BAC` with every bit turned over.
- **When:** at `$1227` to `$1240`, each time a game starts. The lowest two bits of a counter at `$8081` choose the letter, and the counter
  goes up by one each time, so four starts in a row check all four letters.
- **If it fails:** the `ret nz` at `$1240` leaves the routine that sets up the game. The credit has already gone.

So a copier who changed only one letter would lose about one start in four. The demonstration changes all four.

There is a separate [sum](../README.md#terms-used) at switch-on, over `$0000` to `$27FF`, checked against `$0054`. In a test with its result poked, a wrong total held the game up
on a screen of zeros for a while, and then it played.

**`checkmanj`:** the matching test is at `$10CF` to `$10E1`, but both answers lead to the same place. The result of its switch-on sum is ignored too.

## In MAME

The same coin and Start on both sides, nothing poked:

| | Genuine `checkman` | Copy with ZILE changed |
|---|---|---|
| after Start | the game starts | CREDITS 00, then the score table |
| frame 1,000 | in play | in its demo |

The change swaps values inside the name so that the switch-on sum stays right.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms checkman cm5:01c4:3a:49,01c5:09:5a,01c6:4c:41,01c7:45:4c`
2. Run `checkman` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Put a coin in and press 1P Start. The credit goes, and no game begins.

## Prior art and sources checked

Published, and not claimed here:
- The board, the sets and the scrambling: MAME 0.285's [`galaxian.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/galaxian/galaxian.cpp).

Not found in the sources checked (limited search): the letter check and the lost credit. A limited search was made on 26 December 2026: the web and MAME's driver
source. The Cutting Room Floor doesn't permit automated access, so its pages were not opened for this repo.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- `checkmanj` was read from its code only.
