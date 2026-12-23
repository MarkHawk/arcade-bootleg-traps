# Sengoku no Jieitai / No Man's Land (Universal, 1980) – a check of the drawn name that takes away the enemy tanks

[Back to the README](../README.md)

MAME sets `nomnlnd` (Sengoku no Jieitai, Universal) and `nomnlndg` (No Man's Land, Gottlieb licence). One Z80. Addresses
are CPU addresses in `nomnlnd` unless a set is named. MAME 0.285. MAME has no set of this game marked as a bootleg.

## In short

**★ New (limited search):** once the title is drawn, the game reads part of the maker's line back off the screen. If it is
wrong, the game takes away the **enemy** tanks, not the player's: at random moments in play, the number of enemy tanks
handled at once drops by one, from 4 down to 0.

<img src="img/nomnlnd-tanks-pair.gif" width="720" alt="Sengoku no Jieitai, genuine on the left and a patched copy on the right: both start with four enemy tanks, but by the end the genuine side has four and the copy only two">

*Left: genuine `nomnlnd`. Right: a copy we patched, with one letter of the maker's line changed (N to O) and one spare
byte to balance it. Same inputs on both sides, nothing poked. Frames 4,800 to 6,000: both sides start with four white
enemy tanks; at frame 6,000 the genuine side has four and the copy two. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check: the drawn picture of the maker's line |
| Routine | `$2DC3` |
| What it reads | 11 screen bytes from `$6B86`, one every `$100` |
| Compared with | the 11-byte table at `$2E18` |
| When | once, after the title is drawn (frame 948) |
| Flag | `($62E6)` = `$FF` |
| Penalty | `$2DFC`, at random moments in play: `$2E16` takes 1 from `($6017)` |

`($6017)` is the number of enemy tanks the game handles at once, read from the stage table at `$100C`. The player's tanks
are counted at `($6012)`, which the check never touches. After 0 the enemy count wraps to 255 and goes on down.

The title has to finish drawing. If a coin goes in before that, the check doesn't run and nothing shows.

## The other set

`nomnlndg` has the same routine at `$2EE6`, with the penalty at `$2F1F` acting on `($601A)`. This is from its code; it was
not run.

## In MAME

Nothing was poked. Five fixed input patterns, 8,900 frames each, played on both the genuine set and the copy:

| Pattern | Genuine: enemy count in play | Copy: enemy count in play | Copy reaches 0 at frame |
|---|---|---|---|
| 1 | stays 4 | 4 to 0 | 5,689 |
| 2 | stays 4 | 4 to 0 | 5,294 |
| 3 | stays 4 | 4 to 0 | 5,042 |
| 4 | stays 4 | 4 to 0 | 5,218 |
| 5 | stays 4 | 4 to 0 | 5,251 |

A second copy settles the cause. With the letter still wrong but the table changed to suit, the game matches the genuine
set frame for frame. With only the spare byte changed and the name intact, it does the same. No ROM sum with an effect was
seen in this game.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `nomnlnd` with `$06FC` changed to `$18` and `$01B2` to `$FF` (both in `1.bin`). The second change keeps
   the power-on sum right.
2. Let the title finish drawing, then insert a coin and start.
3. Watch `($6017)`: it falls from 4 to 0, and fewer enemy tanks come out.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`cosmic.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmic.cpp), does not mention it.

Not found in the sources checked (limited search): the check of the drawn line and the loss of enemy tanks as its penalty. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`cosmic.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- `nomnlndg` is code only.
