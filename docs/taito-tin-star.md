# The Tin Star (Taito, 1983) – a sum over the maker's name that crashes the game as play starts

[Back to the README](../README.md)

MAME sets `tinstar` (4-board version) and `tinstara` (5-board version), both Taito. The checks are on the main Z80.
Addresses are CPU addresses in `tinstar`. MAME 0.285. MAME has no set of this game marked as a bootleg.

Frame numbers count from the reset the game gives itself once at start-up. MAME's own frame number is 170 higher.

## In short

**★ New (limited search):** The Tin Star sums the five letters of **TAITO**. If the sum is wrong, then as play starts the
game jumps into the middle of other routines. In MAME it reset and stayed at a **BAD HW** screen, which looks like a broken
board.

<img src="img/tinstar-reset-pair.gif" width="720" alt="The Tin Star, genuine on the left and a patched copy on the right: the genuine side plays round 1 while the copy resets and stops at a BAD HW message">

*Left: genuine `tinstar`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 1,200 to 1,500, counted from the game's own reset at start-up: the copy resets
at about frame 1,361 and stops at BAD HW. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (the letters, summed) |
| Routine | `$0108` |
| Summed | the five letters of TAITO at `$8597`, copied there from `$17A1` |
| Compared with | `$B2` |
| When | frame 721, about 12 seconds in |
| Flag | `($8595)` |
| Penalty | as play starts (frame 1,355), `$1AE4` calls `$0B8B`, a jump through a table into other routines; the game resets at about frame 1,361 |

**A slow ROM sum** runs beside it at `$140F`. After 30,000 frames it had covered less than a quarter of its range, so what
it does when it fails was not seen.

## The other set

`tinstara` keeps the name check. This is from its code; it was not run.

## In MAME

Nothing was poked. Same inputs on every copy.

| Copy | Result |
|---|---|
| a letter of TAITO wrong, balanced in a spare byte | flag at about frame 721, wrong routine at frame 1,355, reset at about 1,361, then BAD HW |
| the letter still wrong, and the slow ROM sum made to pass | the same |
| two letters of TAITO swapped, which a sum can't see | no flag, no penalty |

So the name sum is the cause.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `tinstar` with `$1603` and `$161C` changed to `$42` and `$1AAA` to `$FE` (all in `a10-01.bin`). The last
   change keeps the power-on sum right.
2. Let the title come up (it reads TBITO), then insert a coin and start.
3. The game resets and stops at BAD HW.

## Prior art and sources checked

Published, and not claimed here:
- That the board has a 68705 protection chip: MAME 0.285's [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp).
  It does not mention the checks on this page.

Not found in the sources checked (limited search): the sum over the name, the slow ROM sum and the jump into the wrong code. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`taitosj.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- The slow ROM sum never finished, so its effect is not known. `tinstara` is code only.
