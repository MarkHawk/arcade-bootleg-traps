# Victorious Nine (Taito, 1984) – a sum over the maker's name that freezes the match

[Back to the README](../README.md)

MAME set `victnine`, the only one. The check is on the main Z80; the board also has a 68705 microcontroller. Addresses are
CPU addresses. MAME 0.285. MAME has no bootleg of this game.

## In short

**★ New (limited search):** during the first inning, Victorious Nine sums the five letters of the drawn name **TAITO**. If the
sum is wrong, **play freezes**: nothing on the field moves again.

It also has a slow ROM sum that never finished in the runs here, so **what that one does is unknown**.

<img src="img/victnine-freeze-pair.gif" width="720" alt="Victorious Nine, genuine on the left and a patched copy on the right: the genuine game plays on while the players on the copy stop moving">

*Left: genuine `victnine`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 8,160 to 9,360: from frame 8,337 nothing on the copy's field moves, while the
genuine game plays on. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (the drawn letters, summed) |
| Routine | `$361B`, called at `$9930` |
| Summed | five bytes at `$E689`, the drawn name |
| Compared with | `$58` (the operand at `$361F`) |
| When | at an event in the first inning (frame 8,336 in the run shown) |
| Flag | `($E687)` |
| Penalty | `$3695` sends `$2A` to the microcontroller at `$D000`; play is frozen from the next frame |

Interpretation: the microcontroller stops answering after that command. Its own program was not read. A jump through a
table at `$3900` also depends on the check; it was never reached, so it is code only.

## The slow ROM sum

`$369A` sums `$0000`-`$BFF5` a little at a time, with its own flag `($E688)`. It had reached `$1FB0` after 10,000 frames, so
it needs about 55,000 (some 15 minutes). It was not seen to finish, so **its effect is unknown**. It did not cause the
freeze shown here.

## In MAME

Nothing was poked. Same inputs on every copy.

| Copy | Result |
|---|---|
| genuine `victnine` | plays on |
| a letter of TAITO wrong, balanced in a spare byte | flag set at frame 8,336; nothing on the field moves again, to the end of a 30,000-frame run |
| the letter still wrong, and the wanted byte changed to suit | no flag; all 10 stills the same as the genuine set |

So the name sum is the cause.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `victnine` with `$0CE4` and `$0CFC` changed to `$42` and `$07EE` to `$FD` (all in `a16-19.1`). The last
   change keeps the power-on sum right.
2. Insert a coin, start and play the first inning.
3. The players stop moving.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`flstory.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/flstory.cpp), does not mention it.

Not found in the sources checked (limited search): the name sum, the slow ROM sum and the freeze. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`flstory.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- The slow ROM sum's effect is unknown, and the jump at `$3900` is code only.
