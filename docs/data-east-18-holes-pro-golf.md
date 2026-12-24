# 18 Holes Pro Golf (Data East, 1981) – change the maker's line and get about 170 tries

[Back to the README](../README.md)

MAME sets `progolf` and `progolfa`. One 6502 with scrambled opcodes (MAME: DECO 222). Addresses are CPU addresses in `progolf`.
MAME 0.285, ROMs from 0.277 sets. No set of this board game is marked as a bootleg in MAME. The cassette version, `cprogolf18`,
checks its name in another way: see [the cassette note](../README.md#cassette-games-noted-only).

## In short

**★ New (limited search):** when a ball is holed, 18 Holes Pro Golf adds up its "©DECO" line. If the total is wrong, it is written
over the number of tries the player has left. With one letter changed, **1 try becomes 170**, and one coin buys a game that
hardly ends.

<img src="img/progolf-tries-pair.gif" width="720" alt="18 Holes Pro Golf, genuine on the left and a patched copy on the right, same inputs: the genuine game runs out of tries and goes back to its title page, while the copy plays on with 169 tries left">

*Left: genuine `progolf`. Right: a copy we patched, with one letter changed so that the line reads ©EECO. Same recorded inputs on
both sides, nothing poked. The genuine game is over at frame 6,247. The copy plays on with 169 tries. The tries in the bar are
read from RAM. In MAME.*

## The check

- **What it covers:** nine bytes at `$C8E6`: the "©DECO" line and its place on the screen. The [sum](../README.md#terms-used) must be `$A9`.
- **When:** the routine at `$B313` is called from one place, `$B2F1`, as a ball is holed.
- **If it fails:** the code at `$B324` writes the wrong total over the tries left (`$56`) and the strokes left (`$55`). The strokes are set
  again for the next hole. The tries are not.

The number of tries is simply the wrong total. Another change to the line would give another number.

Interpretation: the player gains and the operator loses, as with Taito's free-credit traps. Whether that was the aim, or only
the effect of writing a wrong number, can't be told from the code.

## In MAME

Same recorded inputs on both sides, nothing poked:

| | Genuine `progolf` | Copy with ©EECO |
|---|---|---|
| ball holed | frame 3,202 | frame 3,202 |
| tries left after it | 1 | 170 |
| frame 6,247 | game over | plays on, 169 left soon after |

The same change to `progolfa` has the same result.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms progolf g3-m.4a:08EB:44:45`
2. Run `progolf` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Insert a coin, start, and hole a ball. Then use up the strokes: the game does not end.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`progolf.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/progolf.cpp).

Not found in the sources checked (limited search): the check and the extra tries. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- The game was not played until 170 tries ran out.
