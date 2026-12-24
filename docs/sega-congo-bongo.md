# Congo Bongo / Tip Top (Sega, 1983) – seven checks around the SEGA line that reset the game, slow it down or wipe the score

[Back to the README](../README.md)

MAME sets `congo` and `congoa` (Congo Bongo, Rev C on two boards and on three) and `tiptop` (Tip Top). One main Z80. Addresses
are CPU addresses and are the same in all three sets. MAME 0.285, ROMs from 0.277 sets. All three sets are marked Sega in
MAME. There is no set of this game marked as a bootleg.

`congo` and `congoa` hold the same program, byte for byte. `tiptop` differs in 1,056 bytes, none of them in the checks
except one stored total.

## In short

**★ New (limited search):** Congo Bongo guards its "© SEGA 1983" line with seven checks. Change one digit of the year and
the game looks normal until someone pays. Then, as the first playfield is about to appear, **the whole machine resets and
every credit in it is lost**. Other changes make the game **run slower and slower**, give away **free credits**, or set the
**score back to 0** after the last tower.

[Sources credit](https://en.wikipedia.org/wiki/Congo_Bongo) Ikegami Tsushinki with development work on the game. The graphics fit that: they hold a small
logo, the letters ITC in an oval, which the [Game Developer Research Institute](https://gdri.smspower.org/wiki/index.php/About:Research_Methods)
had already identified as Ikegami's. See [The logo in the graphics](#the-logo-in-the-graphics).

<img src="img/congo-reset-pair.gif" width="720" alt="Congo Bongo, genuine on the left and a patched copy on the right, two coins and one Start in each: the genuine side plays the first tower with one credit left, while the copy resets just before the tower appears, shows no credits and goes back to its demo">

*Left: genuine `congo`. Right: a copy we patched, with one digit changed so that the line reads SEGA 1943. Same inputs on both
sides, nothing poked: two coins, then 1 Player Start. At frame 1,052 the copy resets. One credit was used and one was
left; both are gone. The genuine set plays on with one credit. The credits in the bar are read from RAM. In MAME.*

## The checks

The routine at `$0EAD` does one job in attract mode and another in a game. It is called from `$0DD6`, at the end of setting up a
playfield.

| # | Where | What it covers | When | If it fails |
|---|---|---|---|---|
| 1 | `$0ED2` | the line, found through the pointer at `$08AD`: its screen address must be `$A1DF` and its 12 characters (`$0A19`-`$0A24`) must sum to `$88`; also six bytes of code at `$173A` | in a game, at the start of every tower and every life | reset |
| 2 | `$0EB4` | the count of title messages at `$03CB`, and the six bytes at `$0E99` that draw the line on the playfield | attract mode, before each demo | slowdown |
| 3 | `$1087` | the call to `$0EAD` at `$0DD6` | all the time, between frames | stack leak |
| 4 | `$3B7C`, `$560A`, `$40C2`, `$5B45` | the letters S, E, G and A, read back **off the screen** one at a time | at certain events in play | stack leak, once |
| 5 | `$7004` | the pointer to the line must still be `$0A17` | the third tower | free credits, random round |
| 6 | `$16B5` | a [sum](../README.md#terms-used) of 26,004 bytes, `$0F25` to `$74B8`, against the total at `$0F15` | the end of the fourth tower | score wiped |
| 7 | `$1724` | the call to check 3 at `$0122` | straight after check 6 | score wiped |

The checks guard each other. Check 1 also covers the code that wipes the score, check 3 covers the call to checks 1 and 2,
and check 7 covers the call to check 3. Most copies of the compared bytes are kept as spare instructions nearby.

An anagram of the letters keeps the sum, so it passes check 1. Check 4 catches it, because it knows which letter belongs in which place.

## The penalties

- **Reset.** Check 1 puts `$0C` in the game's step number (`$800A`). The set-up code then adds 1, and step `$0D` has the address
  `$0000` in the table at `$03EE`. The Z80 jumps there, the reset address, and memory is cleared.
- **Slowdown.** Check 2 sets a flag at `$8236` that only a reset clears. From then on each step of the game adds 1 to a
  counter (`$83D3`) and waits in an empty loop that many times. The counter starts again with every life.
- **Stack leak.** The code at `$10A2` returns but leaves two bytes on the stack.
- **Free credits.** Check 5 sets a flag at `$8300`. On the fourth tower the code at `$5B35` then adds a credit each time it runs.
  The same flag lets a random number be written to the round number (code only, not seen).
- **Score wiped.** `$173A` sends the command that the game itself uses to clear player 1's score at the start of a game.

Interpretation: the reset may be a side effect. Step `$0C` by itself is the end of a tower, and only the extra 1 turns it
into a jump to `$0000`. What the author meant cannot be told from the code.

## Beside Donkey Kong's check

[Donkey Kong Jr.](nintendo-donkey-kong-jr.md) and Donkey Kong sum part of the name NINTENDO at `$2441` as a screen is set
up. Congo Bongo's check has the same idea, but it is **not the same routine**: it follows a pointer, stops at an end mark, sums with
different instructions and fails in a different way. No run of eight instructions from it is in Donkey Kong.

The programs around the checks do share code. With addresses masked, 144 runs of eight instructions in Congo Bongo are also
in Donkey Kong, and 1,059 are in Zaxxon. In 37 other games tried, the most was 6. The shared parts are general routines:
messages, scores, the flashing player label. The code for letters and digits is the same as well.

Interpretation: shared routines suggest that the programs share some of their authors or were built from a common library. Copying
from one to the other is another reading. The code itself names nobody, but the graphics hold the Ikegami logo, and so do
Donkey Kong's and Zaxxon's. The logo does not say who wrote the checks.

No check like this was found in Zaxxon (four Sega sets and the bootleg `zaxxonb`), Super Zaxxon or Future Spy.

## The logo in the graphics

**Already known:** the [Game Developer Research Institute](https://gdri.smspower.org/wiki/index.php/About:Research_Methods) says that the Ikegami
Tsushinki logo is in the tiles of Donkey Kong, Congo Bongo and Zaxxon. The tiles were decoded for this page, and it is there
in all of them. It is two tiles wide and the same in each game, pixel for pixel.

| Sets | ROM region in MAME | Tiles |
|---|---|---|
| `congo`, `congoa`, `tiptop` (the same ROM) | `gfx_tx` | `$4B` and `$4C` |
| `zaxxon` | `gfx_tx` | `$4B` and `$4C` |
| `dkong` | `gfx1` | `$4B` and `$4C` |

In Congo Bongo a player does not see it. None of the game's 27 stored messages uses the two tiles, and they never came up in
the demo or in some 11 minutes of scripted play in each of `congo` and `tiptop`. They do reach the screen in the operator's
test mode: one page lists all 256 text tiles in order (`$7B27`), with the logo's halves one above the other, not joined.

## In MAME

Same inputs on both sides: coins at frames 600 and 640, Start at frame 700.

| Copy | Result | Genuine set, same inputs |
|---|---|---|
| one digit changed (`$0A23` 08 to 04), `congo`, `congoa` | reset at frame 1,052, credits 1 to 0 | plays on, 1 credit left |
| the same, `tiptop` | reset at frame 1,300, credits 1 to 0 | plays on, 1 credit left |
| one byte of the drawing code changed (`$0E9A` 19 to 18), all three sets | slowdown, below | 1 frame for every step |
| letters rearranged, tower set by poke | game starts; two stack bytes lost at each S or A read | none lost |
| line and pointer moved, tower set by poke | on tower 4 the credits climb from 1 to 9 in 20 seconds | stay at 1 |
| one unused byte changed (`$1C90` 00 to 01), end of tower 4 set by poke, score poked to 12,300 | score 0 | score kept |

The slowdown, by the counter:

| Steps into the life | Frames for each step |
|---|---|
| 0 | 1 |
| about 700 to 930 (some 15 seconds) | 2, half speed |
| about 2,670 (75 seconds, seen in `tiptop`) | 3 |

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder:
   `python3 scripts/patchzip.py ~/roms congo congo_rev_c_rom1.u21:0A23:08:04`
2. Run `congo` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Let the title come up (it reads SEGA 1943). Insert two coins and press 1 Player Start.
4. The opening scene plays, then the machine resets with no credits.

## Prior art and sources checked

Published, and not claimed here:
- The boards and sets: MAME 0.285's [`zaxxon.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/sega/zaxxon.cpp). It
  does not mention the checks on this page.
- The logo: Game Developer Research Institute, [Research Methods](https://gdri.smspower.org/wiki/index.php/About:Research_Methods).
- The development credit: Wikipedia, [Congo Bongo](https://en.wikipedia.org/wiki/Congo_Bongo), which cites Ken Horowitz and Masumi Akagi.

Not found in the sources checked (limited search): the seven checks and their penalties. Sources checked: a limited search in December 2026
and the comments in MAME 0.285's driver source (`zaxxon.cpp`). The Cutting Room Floor doesn't permit automated access, so
its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- The reset in the GIF ran from a patched ROM file. For the other tests the byte was changed in MAME's memory before the program started.
- The reset and the slowdown were seen with nothing poked. The tests on towers 3 and 4 set the tower number and the game step by poke, and one also set the score.
- The logo was looked for in the text and background tiles, not the sprites. Play reached only part of the game, so "never came up" covers what was run.
- The checks on the letters E and G, and the random round, are code only.
- No search of the code can rule out a check it does not recognise. That applies to Zaxxon, Super Zaxxon and Future Spy.
