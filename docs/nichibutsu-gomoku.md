# Gomoku Narabe Renju (Nichibutsu, 1981) – a board game that swallows the coin if its maker's name is changed

[Back to the README](../README.md)

MAME set `gomoku`. Main CPU: a Z80. Addresses are CPU addresses. MAME 0.285, ROMs from 0.277 sets. The game has one set in MAME and no bootleg.

## In short

**★ New (limited search):** this game of five-in-a-row compares the maker's name, NIHON BUSSAN, with a second copy hidden in its program. If they
differ, **your credit is taken away** while the screen still says CREDIT 01. Pressing Start then takes the count below zero, to 99.

<img src="img/gomoku-name-pair.gif" width="720" alt="Gomoku Narabe Renju, genuine on the left and a patched copy reading MIHON BUSSAN on the right, same coin: the genuine side says 1 PLAYER ONLY and the copy says 1 OR 2 PLAYERS, both showing CREDIT 01">

*Left: genuine `gomoku`. Right: a copy we patched, with one letter changed so that the line reads MIHON BUSSAN, and two spare bytes changed to
keep the ROM sums right. Same inputs on both sides, nothing poked: a coin at frame 900 and Start at frame 1,300. The credit count in the
copy's memory is 0 from frame 1,013 and 99 after Start, so it offers 1 OR 2 PLAYERS where the genuine game offers 1 PLAYER ONLY. In MAME.*

## The check

- **What it covers:** the start of the maker's line at `$291A`, compared with a hidden copy at `$2B78`.
- **When:** at `$270B`, as the page with the credit line is drawn.
- **If it fails:** the credit count at `$4932` is set to 0. There is no message.

It is the same kind of check as [Moon Shuttle's](nichibutsu-moon-shuttle.md), made in the same year. Interpretation: losing the coin was probably the
aim, and the 99 credits a side effect.

## In MAME

Same inputs on both sides, nothing poked.

| | Genuine `gomoku` | Copy with MIHON |
|---|---|---|
| after the coin | 1 credit | 1 credit, then 0 at frame 1,013 |
| the page says | 1 PLAYER ONLY | 1 OR 2 PLAYERS |
| after Start | 0 credits | 99 credits |

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms gomoku rj_3.7d:091A:17:16,rj_4.7f:0FFD:BF:C0,rj_4.7f:0FFA:FF:FE`
2. Run `gomoku` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Insert a coin and wait for the page to be drawn again, then press 1P Start.

The last two bytes keep the power-on ROM sums right.

## Prior art and sources checked

Published, and not claimed here:
- The board and set: MAME 0.285's [`gomoku.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/gomoku.cpp).

Not found in the sources checked (limited search): the name check and the lost credit. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made. It is not a dumped bootleg.
