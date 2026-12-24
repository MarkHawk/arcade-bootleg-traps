# Astro Fighter (Data East, 1979) – two bytes of the logo, and shot enemies that come back

[Back to the README](../README.md)

MAME sets `astrof`, `astrof2` and `astrof3` (genuine), `astroft` (Taito's licence) and twelve sets marked as bootlegs, listed under
[The bootlegs](#the-bootlegs). One 6502. Addresses are CPU addresses in `astrof`; `astrof2` and `astrof3` hold the same two checks.
MAME 0.285, ROMs from 0.277 sets.

## In short

**★ New (limited search):** Astro Fighter looks at two bytes of its own "©DECO" logo picture. If the first is wrong, the game
sometimes loses track of which enemies have been shot, and **shot enemies come back**. If the second is wrong, the program
moves its own stack at the mother ship, but nothing that a player could see was found to follow.

Six bootlegs, Astro Combat among them, dealt with the first check and missed the second. It fails on them, and in MAME it
makes no difference.

<img src="img/astrof-survivors-pair.gif" width="720" alt="Astro Fighter, genuine on the left and a patched copy on the right, same inputs: the genuine game clears stage after stage and reaches the mother ship, while on the copy shot enemies come back and the game ends on the second stage">

*Left: genuine `astrof`. Right: a copy we patched, with one byte of the "©DECO" logo picture changed. Same recorded inputs on both
sides, nothing poked. At frame 5,320 the genuine game is at the mother ship, the fifth stage. The copy is still on the second
stage and its game is over. The inputs were aimed for the genuine game, so part of the gap is missed shots. In MAME.*

## The checks

| # | Where | What it covers | When | If it fails |
|---|---|---|---|---|
| 1 | `$D417` | the logo byte at `$FBEF`, which must be `$E3` | in play, at random turns of an enemy formation | the byte it read is written over the list of living enemies (`$19`) |
| 2 | `$D9AA` | the logo byte at `$FBFF`, which must be `$B5` | only at the mother ship | the stack pointer is moved (`TXS` at `$D9B1`) |

**The list of enemies.** `$19` and `$1A` hold one bit for each enemy still alive. The game reads them when the formation next
comes in, and to decide whether a stage is cleared. After check 1 has written over them, some shot enemies are back and some live
ones are gone. Shooting an enemy that was off the list puts it on again.

**The stack.** With check 2 failing, the pointer goes from `$0160` to `$0100` and wraps round to the top of the stack's own page. The
game goes on writing there. In the runs made here nothing it needed was in that part. Interpretation: the author may have expected
a crash.

## The bootlegs

From the code of each set. The bytes that the checks read were also read out in MAME for every set except `strfight`; only `acombat`
was played as far as the mother ship.

| Sets | Check 1 | Check 2 |
|---|---|---|
| `abattle`, `abattle2` (Astro Battle) | the wanted value changed to suit their own logo | the same |
| `astroff`, `astroff2` (Famaresa) | points at the logo's new place, same values | the same |
| `sstarbtl` (Super Star Battle) | wanted value changed | wanted value changed |
| `strfight` (Star Fighter) | cut out | cut out |
| `acombat`, `acombat3`, `acombat4`, `acombato` (Astro Combat), `afire` (Astro Fire) | points at another byte, and passes | **missed: still wants Astro Battle's `$CF`, and fails** |
| `asterion` (Asterion) | points at another byte, and passes | **missed in the same way** |

Taito's licensed `astroft` is not a bootleg. Its two checks were changed to suit its own logo.

## In MAME

**Check 1, on a patched copy.** One byte changed, same recorded inputs as the genuine set, nothing poked:

| | Genuine `astrof` | Patched copy |
|---|---|---|
| list of enemies written over | never | frames 2,034, 4,208, 5,072 and 5,182 |
| second stage cleared | frame 2,707 | never |
| frame 5,320 | at the mother ship, the fifth stage | game over on the second stage |

The recorded inputs were aimed for the genuine game. With a player script that aims for itself, in five runs on each, the copy
got less far in three and as far in two. So the check hinders the player; it does not make a stage impossible.

**Check 2, on an untouched bootleg.** `acombat`, real inputs, nothing poked: the mother ship arrives at about frame 6,088 and the check fails.
The last ship is lost some 50 frames later. It was compared with a copy that has only the check's byte put right, same inputs, for 3,201
frames. Memory outside the stack page never differs. The picture differs in one frame, 6,357, after the game is over.

A longer look had the **fuel and the number of ships poked; the inputs and the stage were natural**. In about 2,400 frames at the
mother ship, no frame differs in picture or in memory outside the stack page.

The genuine game is no use for that comparison: the random numbers are made from the program's own bytes, so two different
programs play different games on the same inputs.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms astrof afii.1:03EF:E3:C3`
2. Run `astrof` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Play the second stage. Shoot some of the formation, let it turn a few times, and count the enemies as it comes in again. The check
   runs at random, so it may take several passes.

## Prior art and sources checked

Published, and not claimed here:
- The boards and sets: MAME 0.285's [`astrof.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/astrof.cpp).

Not found in the sources checked (limited search): both checks, their penalties, and what each bootleg did with them. A limited search was made in December 2026. The Cutting Room
Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made. It is not a dumped bootleg.
- "No visible effect" for check 2 covers `acombat` and the frames compared. The other five sets hold the wrong byte too, but were not played that far.
- The longer look at the mother ship had the fuel and the ships poked. The run beside it had nothing poked.
