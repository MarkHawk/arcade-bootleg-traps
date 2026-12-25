# Moon Shuttle (Nichibutsu, 1981) – change the maker's name and the coin is swallowed

[Back to the README](../README.md)

MAME sets `mshuttle`, `mshuttle2`, `mshuttlea`, `mshuttlej` and `mshuttlej2`. Main CPU: a Z80. Addresses are CPU addresses in `mshuttle`. MAME 0.285,
ROMs from 0.277 sets. No set of this game is marked as a bootleg in MAME.

## In short

**★ New (limited search):** Moon Shuttle compares the start of NIHON BUSSAN, the maker's line, with a second copy hidden in its program. If they
differ, **your credit is taken away** a moment after the coin goes in, while the screen still says CREDIT 01. Press Start and the count
goes below zero, to 99.

<img src="img/mshuttle-name-pair.gif" width="720" alt="Moon Shuttle, genuine on the left and a patched copy on the right, same coin and Start: once the game begins the genuine side shows CREDIT 00 and the copy shows CREDIT 99">

*Left: genuine `mshuttle`. Right: a copy we patched, with one letter changed so that the name reads MIHON BUSSAN, and one spare byte changed to
keep the ROM sum right. Same inputs on both sides, nothing poked: a coin at frame 900 and Start at frame 1,300. The genuine game goes from 1
credit to 0; the copy goes to 99. In MAME.*

## The check

- **What it covers:** eight characters from `$3C9B`, where the name NIHON BUSSAN starts. They are compared with a hidden copy at `$3F27`.
- **When:** at `$3AB0`, at the end of the routine that draws the score and credit page.
- **If it fails:** the credit count at `$8072` is set to 0. There is no message.

Starting a game then takes one from zero, which gives 99. Interpretation: losing the coin was probably the aim, and the 99 credits a side effect.

[Gomoku Narabe Renju](nichibutsu-gomoku.md), from the same year, has the same kind of check. [Crazy Climber](nichibutsu-crazy-climber.md), a year earlier,
compares the same name but gives credits away.

## In MAME

Same inputs on both sides, nothing poked.

| | Genuine `mshuttle` | Copy with MIHON |
|---|---|---|
| coin at frame 900 | 1 credit at frame 902 | 1 credit at frame 902 |
| frame 905 | 1 credit | 0 credits, with CREDIT 01 still on screen |
| Start at frame 1,300 | 0 credits | 99 credits |

All five sets were run as they are, and all pass.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms mshuttle my02:0C9B:17:16,my02:0FFC:58:59`
2. Run `mshuttle` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Insert a coin and press 1P Start.

The second byte keeps the power-on ROM sum right. Without it that test stops the game first.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`cclimber.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/cclimber.cpp).

Not found in the sources checked (limited search): the name check and the lost credit. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made. It is not a dumped bootleg.
- Only `mshuttle` was patched. The other four sets were run untouched.
