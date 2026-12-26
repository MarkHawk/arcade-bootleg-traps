# Front Line (Taito, 1982) – a sum over the drawn name that spoils the score

[Back to the README](../README.md)

MAME sets `frontlin` (4-board version) and `frontlina` (5-board version), both Taito. The checks are on the main Z80.
Addresses are CPU addresses in `frontlin`. MAME 0.285. MAME has no set of this game marked as a bootleg.

Frame numbers count from the reset the game gives itself once at start-up. MAME's own frame number is 163 higher.

## In short

**★ New (limited search):** Front Line reads **TAITO** back off the screen and sums the five letters. If the sum is wrong,
the last digit of the score turns into a letter during play.

<img src="img/frontlin-score-pair.gif" width="720" alt="Front Line, genuine on the left and a patched copy on the right: the genuine score is all digits, while the last digit of the copy's score turns into a letter">

*Left: genuine `frontlin`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 4,500 to 5,500, counted from the game's own reset at start-up: the last digit of
the copy's score turns into a letter (W at the end). In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (the drawn letters, summed) |
| Routine | `$0295`; a second sum over the name at `$4C47` |
| Summed | the five letters of TAITO, read back from the screen to `$8533` |
| Compared with | `$92` |
| When | frame 3,171, about 50 seconds in |
| Flag | `($852D)` = `$22` |
| Penalty | `$0D1A` leads to `$1703`, which writes 3 to `($8588)`: a letter in the last digit of the score, from about frame 4,700 |
| More, code only | `$58E2` writes into the picture |

**Two slow ROM sums** run beside it, at `$0A24` and `$5259`, with their own flags `($855B)` and `($851C)`. The first ends at
about frame 37,000, some 10 minutes in. They did not cause the effect above, and their own penalties were not seen on their
own.

## The other set

`frontlina` has the same checks. This is from its code; it was not run. MAME's driver notes that it holds the same data as
`frontlin` in smaller EPROMs.

## In MAME

Nothing was poked. Same inputs on every copy.

| Copy | Result |
|---|---|
| a letter of TAITO wrong, balanced in a spare byte | flag set at about frame 3,171; `$1703` runs at frame 4,717; letters in the score |
| the letter still wrong, and both slow ROM sums made to pass | the same flag and the same letters |
| two letters of TAITO swapped, which a sum can't see | no flag; same pictures as the genuine set apart from the two letters |

So the name sum is the cause, not the ROM sums and not the edit itself.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `frontlin` with `$14AB` and `$14C5` changed to `$0B` and `$1FFA` to `$FD` (all in `aa1_05.ic1`). The last
   change keeps the power-on sum right.
2. Leave it for a minute, then insert a coin, start and shoot something.
3. Watch the last digit of the score.

## Prior art and sources checked

Published, and not claimed here:
- That the board has a 68705 protection chip: MAME 0.285's [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp).
  It does not mention the checks on this page.
- Related work: in December 2026 MAME fixed a timing fault that sent the game into its "anti-piracy mode"
  ([commit a3d8e865c1e0](https://github.com/mamedev/mame/commit/a3d8e865c1e0)).

Not found in the sources checked (limited search): the sum over the drawn name, the two slow ROM sums and the letters in the score. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`taitosj.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- The write into the picture at `$58E2` is code only, and the slow ROM sums' own penalties were not seen.
