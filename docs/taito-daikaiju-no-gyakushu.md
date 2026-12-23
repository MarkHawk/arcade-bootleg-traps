# Daikaiju no Gyakushu (Taito, 1986) – a ROM sum over every seventh byte that freezes play

[Back to the README](../README.md)

MAME set `daikaiju`, the only one. The checks are on the main Z80. Addresses are CPU addresses. MAME 0.285. MAME has no
bootleg of this game.

## In short

**★ New (limited search):** Daikaiju no Gyakushu has **seven ROM sums** that step through the ROM in different ways. One reads
**every seventh byte**. If it is wrong, then about a minute in **play freezes or restarts**.

These are ROM sums, **not name checks**. No check of the maker's name as such was found.

<img src="img/daikaiju-freeze-pair.gif" width="720" alt="Daikaiju no Gyakushu, genuine on the left and a patched copy on the right: the genuine side plays on while the copy's picture stops changing">

*Left: genuine `daikaiju`. Right: a copy we patched, with two ROM bytes changed: a letter of TAITO (`$53E5`) and a spare byte
(`$7CA2`). The failing sum reads only the second. Same inputs on both sides, nothing poked. Frames 7,000 to 8,500: the copy
stands still from about frame 7,804. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | ROM sum |
| Routine | `$4C66`, one byte a call |
| Range | `$7FFF` down to `$0017`, every seventh byte |
| Compared with | `($0011)` = `$89` |
| When | ends at about frame 3,300 to 3,800, about a minute in |
| Flag | none: it acts at once, and on every later call |
| Penalty | `$4C89` clears byte 14 of the object the game is handling |

## The other sums

The seven wanted bytes are at `$000D`-`$0013`. Five of the sums step by 1, 3, 5, 7 or 15 bytes, and another by a varying
amount. All five fixed-step sums, worked out from the listing, give the stored values on the genuine ROM.

Only the step-7 sum was seen failing. The others are **code only**; their penalties include setting the credits to `$FF`,
switching the interrupt mode and jumping into RAM.

## In MAME

Nothing was poked. Same inputs on every copy.

| Copy | Result |
|---|---|
| genuine `daikaiju` | `$4C89` never runs |
| a letter of TAITO wrong, balanced in a spare byte that the step-7 sum reads | `$4C89` runs from about frame 3,363; play freezes or restarts |
| the letter still wrong, balanced so that every fixed-step sum passes | no penalty in three runs of 12,050 frames |
| name intact, only the step-7 sum wrong | `$4C89` runs from about frame 3,433; play restarts |

The last two rows settle it: the ROM sum is the cause, not the name. On the first copy it is the balancing byte that trips
the sum, not the letter.

The copies differ a little from the genuine set in play even when nothing fires. Interpretation: enemy movement depends on
timing, which the edit shifts slightly. So the count of `$4C89` is the test here, not the pictures.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `daikaiju` with `$53E5` changed to `$42` and `$7CA2` to `$FE` (both in `a74_01-1.ic4`).
2. Insert a coin, start and play for a few minutes.
3. Play stops or restarts.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`lsasquad.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/lsasquad.cpp), does not mention it.

Not found in the sources checked (limited search): the seven ROM sums and the freeze. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`lsasquad.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- Six of the seven sums are code only.
