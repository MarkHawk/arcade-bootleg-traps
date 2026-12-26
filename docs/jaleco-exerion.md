# Exerion (Jaleco, 1983) – checks that wait for a good player

[Back to the README](../README.md)

MAME sets `exerion` (Jaleco), `exeriont` (Taito America licence), and the bootlegs `exerionb`, `exerionb2`, `exerionba` (Assa) and
`irion`. Two Z80s; the checks are in the main one. Addresses are CPU addresses in `exerion`. MAME 0.285, ROMs from 0.277 sets.

## In short

**Previously known (MAME's [`exerion.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/exerion.cpp), notes by Stephh):** Exerion has several checks on its program and on the drawn JALECO line. Most reset the
game. One waits until the top score is 80,000 or more, and then a wrong [sum](../README.md#terms-used) sets the credits to 255.

**What this repo adds:** what `exerionb2`, `exerionba` and `irion` did with the checks, which the notes don't cover, and a demonstration on a patched copy.

<img src="img/exerion-credits-pair.gif" width="720" alt="Exerion after a game over, genuine on the left and a patched copy on the right: the genuine side shows its title and score table, while the copy stays on PUSH 1 PLAYER OR 2 PLAYERS BUTTON">

*Left: genuine `exerion`. Right: a copy we patched, with one unused byte changed. The same coin and Start on both sides. The top score was
poked to 80,000 on both sides before the game; everything after that is the game's own. The copy has 255 credits in memory and never goes
back to its title. In MAME.*

## The check

These are from Stephh's notes, and agree with the code as read here:

| Address | When | What it wants | If it is wrong |
|---|---|---|---|
| `$07D8` | each new ship, if the top score is 80,000 or more | bytes `$4100` to `$4DFF` add up to `$63` | 255 credits |
| `$28B8` | before the attract mode, once the 17th best score is not zero | bytes `$0000` to `$1FFF` add up to `$B5` | one credit too many |
| `$5BD0` | before a name is entered, from level 6 | bytes `$5F00` to `$5FFF`, combined by exclusive or, give `$9A` | reset |
| `$04C8` | when the turn changes in a two-player game | see MAME's notes | reset |
| `$4120`, `$5F70` | see MAME's notes | see MAME's notes | reset |

## The bootlegs

`exerionb` is covered by Stephh's notes: most of the checks are patched out. The other three were read from their code here:

| Set | What it did |
|---|---|
| `exerionb2`, `exerionba` | kept `$07D8` and `$4120`, which still pass. The program was changed enough for others to fail, so the penalties at `$28D0`, `$5BE8`, `$04E6` and `$5F77` were replaced by a plain return (`$C9`) |
| `irion` | patched every check out |

No bootleg trips a check.

## In MAME

One unused byte inside the range of `$07D8` was changed, from `$00` to `$01`. The same coin and Start on both sides. The top score was **poked to
80,000** at frame 900, before the game began; nothing else was poked:

| | Genuine `exerion` | Patched copy |
|---|---|---|
| credits in memory (`$6001`) once the first ship appears | 0 | 255, from frame 1,059 |
| after GAME OVER | title, score table and demo | stays on PUSH 1 PLAYER OR 2 PLAYERS BUTTON |

In this run the counter at the bottom of the copy's screen still read 0.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms exerion exerion.09:014b:00:01`
2. Run `exerion` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Reach a top score of 80,000 and lose a ship, or poke `$6600` to `$08` before a game. The game then never runs out of credits.

## Prior art and sources checked

Published, and not claimed here:
- The checks, when they run, their penalties, the differences in `exeriont` and what `exerionb` patched: Stephh's notes in MAME 0.285's [`exerion.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/exerion.cpp).

Not in those notes: what `exerionb2`, `exerionba` and `irion` did. No other source was checked for that. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- The top score was poked. A real game to 80,000 on the patched copy was not played.
- The other checks, and all the bootlegs, are from the code only.
