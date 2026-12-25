# Crazy Climber (Nichibutsu, 1980) – a hidden copy of the maker's name, and credits for a changed one

[Back to the README](../README.md)

MAME sets `cclimber`, `cclimbera` and `cclimberj`, and the bootlegs `ccboot`, `ccboot2`, `ccbootmm` (ManilaMatic), `ccbootmr` (Model Racing),
`cclimbroper` (Operamatic) and `cclimbrrod` (Rodmar). Main CPU: a Z80. Addresses are CPU addresses. MAME 0.285, ROMs from 0.277 sets.

## In short

**Previously known (Kerry Stillin, Atari Compendium):** Crazy Climber checks the name NIHON BUSSAN.

**What this page adds:** where the check is, what a changed letter does in MAME, and what each of six bootlegs did about it. With one
letter changed, the machine **gives itself 5 credits** each time the title page is drawn.

<img src="img/cclimberj-name-pair.gif" width="720" alt="Crazy Climber, genuine on the left with CREDIT 01 after one coin, and a copy with one letter of the maker's name changed on the right with CREDIT 06 after the same coin">

*Left: genuine `cclimberj`. Right: a copy we patched, with one letter of the maker's name changed (N to M). The same single coin on both sides,
nothing poked: 1 credit on the left, 6 on the right. In MAME.*

## The check

- **What it covers:** the 12 characters of NIHON BUSSAN (11 letters and the space), and nothing else. They are compared with a hidden list at `$05C2`, where every value is 16 lower than the character
  it stands for, so the name can't be found by looking for it.
- **When:** at `$059D`, each time the title page is drawn.
- **If it fails:** 5 credits are added.

[Moon Shuttle](nichibutsu-moon-shuttle.md) and [Gomoku Narabe Renju](nichibutsu-gomoku.md) came a year later. They compare the same name, but take credits away.

## The bootlegs

| Set | What it did with the check | Result in MAME |
|---|---|---|
| `ccboot` | kept the name and the check | passes |
| `ccboot2`, `ccbootmr` | changed the name, kept the check, and set the number of credits to 0 | fails once per title page, and nothing is added |
| `ccbootmm` | blanked the name, and the hidden list to match | passes |
| `cclimbroper`, `cclimbrrod` | put their own maker's name in the hidden list, and changed what a failure does | passes |

**A note on Operamatic and Rodmar.** These two turned the check into one of their own. A mismatch only counts up at `$8300`. When the count is 11 or more and
the player's score is 20,000 or more, the game adds 40 credits (`$0043`). This was read from the code. On a copy of `cclimbroper` with one letter
of its name changed, the count passed 11 by itself in MAME. The score was not reached in 20 scripted games, so **the credits have not been seen**.
Interpretation: a trap for anyone who copied the copy.

## In MAME

One coin on both sides, nothing poked.

| | Genuine `cclimberj` | Copy with one letter changed |
|---|---|---|
| after the coin | 1 credit | 6 credits |

`cclimber` and `cclimbera` hold the same code. They could not be run here, because the chip that decodes their program is missing from the ROM sets used.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms cclimber cclimberj/cc11j.bin:0930:17:16` (for a merged set)
2. Run `cclimberj` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Wait for the title page to be drawn and insert one coin.

## Prior art and sources checked

Published, and not claimed here:
- The check on NIHON BUSSAN: Kerry Stillin, on the Atari Compendium. The page was not opened for this repo.
- The board and sets: MAME 0.285's [`cclimber.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/cclimber.cpp).

Not found in the sources checked (limited search): what the bootlegs did with the check. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- The 40 credits in `cclimbroper` and `cclimbrrod` are code only. `cclimbrrod` was not run with a letter changed.
