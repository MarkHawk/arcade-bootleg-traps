# Task Force Harrier (NMK / UPL, 1989) – an altered copy whose player can't be hit past 1,000,000 points

[Back to the README](../README.md)

MAME sets `tharrier`, `tharrieru` and the bootleg `tharrierb`. Made by NMK, sold by UPL. One 68000 for the game, a Z80 for the sound and a protection chip. Addresses are the
68000's, in `tharrier`. MAME 0.285, ROMs from 0.277 sets.

## In short

MAME's driver already describes the protection chip and its exchange with the game. **★ New (limited search):** the game also checks its own program for the marks a copier would leave.

- If one instruction below `$7000` has been turned into a [NOP](#the-checks), "do nothing", the screen is **black from switch-on and stays black**.
- If the first talk with the protection chip has been altered, the game plays normally until the score passes **1,000,000 points**. From then on, **hits on the player stop
  counting**.

The bootleg keeps every check and trips none of them, so the demonstrations are patched copies.

<img src="img/tharrier-hits-pair.gif" width="720" alt="Task Force Harrier just past 1,000,000 points, genuine on the left and a patched copy on the right: the genuine plane blows up and its lives go from 3 to 2, while the copy's plane flies on with 3">

*Left: genuine `tharrier`. Right: a copy we patched, with one byte changed (`$0417`: `0C` to `10`). The same recorded inputs on both sides. **The score was set once by us (poked)
to 999,000, at frame 3000 on both sides, because our scripted games only reached about 23,000.** Everything after that is the game's own: the award that passed
1,000,000, the flag it set and the hits. The genuine player is hit at frame 3933 and loses a life; the copy's player flies on. In MAME.*

## The checks

A NOP is the 68000 instruction that does nothing. Its code is `4E71`, and writing it over an instruction is the usual way to cut a check out of a program.

| Address | When it runs | What it looks for | What a failure does |
|---|---|---|---|
| `$6DDE` | once, at switch-on | the word `4E71`, at every even address below `$7000` | `$6DEC` jumps to `$074A`, which wrecks the stack and the registers: black screen |
| `$6498` | at name entry, after a game | the same | adds 1 to a counter at `$F9F1E` for each NOP; nothing to see |
| `$6A48` | each time a game starts | the 16 bytes at `$0408` to `$0417`, the first talk with the protection chip | adds 1 to the same counter; nothing to see |

The genuine program has no `4E71` below `$7000`. The search builds the value in two steps (`70 71`, then `0040 4E00`), so it doesn't find itself.

**From the counter to the hits.** The score is stored in hundreds. Each time it passes a multiple of 1,000,000 on screen, the game looks at the counter (`$3F7E` and `$5F58` for
player 1, `$3FD8` and `$5F00` for player 2). If it isn't 0, the game sets the top bit of the word at `$F901A`. From then on:

- `$0BA6` clears the mark that says the player was hit, so the hit never counts;
- `$4B66` skips the loss of one step of speed that comes with a hit.

That bit is always 0 at switch-on: `$04E2` strips it when the DIP switches are read. No code was found that clears the counter or the bit again before the next switch-on.

## Aimed at copiers?

Interpretation: yes. These are the reasons:

- the search is for the one instruction a copier would use, and the program hides the value it is looking for;
- the other check guards the exact bytes a copier would cut to run without the protection chip;
- nothing on the screen explains it, although the game's memory test at switch-on does show an error message;
- the late effect helps the player and costs the operator, who could have one credit played for ever.

The alternative: a faulty ROM could trip either check by chance. The bit that makes the player safe sits among the DIP switch bits, so it may also have begun as a
developer's switch. That is a guess.

## The protection chip

The chip's own program (`upl.13m`) isn't dumped, and in `tharrier` MAME imitates its answers. Neither effect depends on that imitation:

- the checks and what they do are all in the 68000 program, and none of them asks the chip anything;
- the branch changed at `$0416` is never taken, whatever the chip says: the routine it follows (`$07C4`) either waits for ever or returns with success (`$080E`);
- both tests were repeated on the bootleg, where MAME runs a dumped chip program and imitates nothing, with the same results.

How the original chip behaves was not shown.

## The bootleg

`tharrierb` **answers** the protection chip's part with a replacement of its own, a 68705 microcontroller. It leaves all three checks in place and trips none: it has no `4E71` below
`$7000`, and its 16 bytes at `$0408` are unchanged. Its 68000 program differs from `tharrier` in two bytes only, both in coin tests: `$6B6A` (`67` to `60`) and `$6BA0` (`6A` to `60`).

## In MAME

**Black screen at switch-on.** 65 seconds each, no inputs, nothing poked:

| Copy | Change | Result |
|---|---|---|
| genuine | none | title and demo |
| A | `$0425`: `72` to `71`. The STOP instruction at `$0424` becomes a NOP | black screen from the first second to the last |
| B, second control | `$0425`: `72` to `70`. The same byte, but not a NOP | plays as normal: all 65 stills match the genuine set, pixel for pixel |

The STOP runs only if the chip fails, so neither change matters in itself. Changing a byte is not enough: only a NOP trips the check.

<img src="img/tharrier-boot-pair.gif" width="720" alt="Task Force Harrier for 65 seconds after switch-on, genuine on the left showing its title and demo, and a patched copy on the right with a black screen throughout">

*Left: genuine `tharrier`. Right: copy A, with one byte changed (`$0425`: `72` to `71`). No inputs on either side, and nothing is poked. The copy never shows a picture. In MAME.*

**Hits that stop counting.** Copy C has `$0417` changed from `0C` to `10`, so the branch at `$0416` goes on to `$0428` instead of stopping at `$0424`. It makes no NOP, so the
check at switch-on passes. The inputs were played by script, recorded on the copy and replayed on the genuine set. The score was poked once to 999,000, at frame 3000 on both sides:

| | Genuine | Copy C |
|---|---|---|
| Game starts, frame 862 | counter 0 | counter 1, set by the game |
| Score passes 1,000,000 | nothing changes | frame 3117: the bit at `$F901A` is set by the game |
| Player hit, frame 3933 | explodes, and a life and speed are lost | flies on |
| Lives lost by frame 4819 | three | none, nor by the end of the run |

With no poke, the genuine set and copy C match: 44 stills, pixel for pixel, with three lives lost on each. Only the counter differs, 1 against 0.

**The bootleg.** The same edits were made to `tharrierb`. Copy A's gives a black screen. Copy C's, with the score poked in the same way, sets the bit at frame 3117 and loses no life, while
the untouched `tharrierb` loses three.

**The quiet count at name entry.** Copy A was run again with the check at switch-on bypassed (`$6DEE`: `995C` to `0002`), nothing poked. The counter went from 0 to 1 at frame 5384, at name
entry, and stayed 0 on the genuine set. What that count would then do to hits is read from the code only.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build each copy, alone in its own folder. Copy A: `python3 scripts/patchzip.py ~/roms tharrier 3.21b:0212:72:71`. Copy B: `python3 scripts/patchzip.py ~/roms tharrier 3.21b:0212:72:70`. Copy C:
   `python3 scripts/patchzip.py ~/roms tharrier 3.21b:020B:0C:10`. The file `3.21b` holds the odd bytes, so its offsets are half the addresses.
2. Run `tharrier` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Copy A stays black. Copy B shows the title.
4. On copy C, start a game and write the four bytes `00 00 99 90` to `$F7744` (999,000 points). Score another 1,000 points, then let the plane be hit. Do the same on the genuine set.

## Prior art and sources checked

Published, and not claimed here:
- The board, the sets, the protection chip and its exchange with the game: MAME 0.285's [`nmk16.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nmk/nmk16.cpp).
- In-game resets caused by protection: mentioned in MAME's 2003 log. Neither effect on this page was found described there.

Not found in the sources checked (limited search): the search for NOPs and its black screen, the check of the first chip talk, and the hits that stop counting. A limited search was made
on 29 December 2026, in English and Japanese. The Cutting Room Floor doesn't permit automated access, so its pages were not opened for this repo.

The game's default score table hides five names. That is a separate find, in
[arcade-hidden-eggs](https://github.com/MarkHawk/arcade-hidden-eggs#task-force-harrier-upl-1989).

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Hits that stop counting: the score was poked once to 999,000, at frame 3000 on both sides, because our scripted games only reached about 23,000. No game was played to 1,000,000 points.
- The black screen and the count at name entry poke nothing. The count was seen with the check at switch-on bypassed, and its effect on hits is code only.
- `tharrieru` has the same checks at `$6E36`, `$64C0` and `$6A76`: code only, not run.
- Player 2's side was read, not run.
- The original protection chip's program isn't dumped, so its real behaviour was not tested.
- How many separate hits the patched copy ignored was not counted.
