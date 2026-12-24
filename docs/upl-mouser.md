# Mouser (UPL, 1983) – change the maker's line and the cat can't climb

[Back to the README](../README.md)

MAME sets `mouser` (UPL) and `mouserc` (licensed to Cosmos). Main CPU: a Z80. Addresses are CPU addresses in `mouser`. MAME 0.285, ROMs from
0.277 sets. No set of this game is marked as a bootleg in MAME.

## In short

**★ New (limited search):** Mouser adds up letters of UNIVERSAL PLAYLAND, the maker's line on its title page, each time a house is
set up. If the total is wrong, the ladders are drawn as usual but **nobody can climb them**. The cat is stuck on the bottom floor.
There is no message.

<img src="img/mouser-ladder-pair.gif" width="720" alt="Mouser, genuine on the left and a patched copy on the right, same inputs: the genuine cat climbs the first ladder to the next floor, while the cat on the copy stays at the foot of it">

*Left: genuine `mouser`. Right: a copy we patched, with one letter changed so that the maker's line reads VNIVERSAL PLAYLAND. Same
inputs on both sides, nothing poked: Right to the first ladder, then Up. At frame 2,420 the genuine cat is a floor up and the
copy's cat is still at the bottom. In MAME.*

## The check

- **What it covers:** six letters of the line at `$45AC`, every other one: U, I, E, S, L and P. With `$4E` added, the eight-bit
  [sum](../README.md#terms-used) must be 0.
- **When:** the routine at `$0F26` is called from `$0D50` each time a house is set up, in the demo as well as in a game.
- **If it fails:** `$0F37` returns too soon. The code after it would have copied the positions of the ladders to `$6300`, where the game looks
  when something tries to climb.

The other letters of the line are not covered.

Donkey Kong Jr.'s check spoils climbing too: see [its page](nintendo-donkey-kong-jr.md). Interpretation: the idea is alike. The code was not
compared.

## In MAME

Same inputs on both sides, nothing poked: a coin, 1 Player Start, Right to the first ladder, then Up.

| | Genuine `mouser` | Copy with VNIVERSAL |
|---|---|---|
| frame 2,420 | the cat is a floor up | the cat is at the foot of the ladder |

`mouserc` has the same line and check, and passes. It was run as it is.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms mouser m2.5j:05AC:25:26`
2. Run `mouser` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Insert a coin, start, walk to a ladder and push Up.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`mouser.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/upl/mouser.cpp).

Not found in the sources checked (limited search): the check and the ladders. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made. It is not a dumped bootleg.
- No patched copy of `mouserc` was run.
