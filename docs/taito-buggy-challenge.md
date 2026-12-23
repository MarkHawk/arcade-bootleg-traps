# Buggy Challenge (Taito, 1984) – a sum over the maker's name that gives the player extra fuel

[Back to the README](../README.md)

MAME sets `buggychl` (Taito) and `buggychlt` (Tecfri licence). The check is on the main Z80. Addresses are CPU addresses in
`buggychl`. MAME 0.285. MAME has no set of this game marked as a bootleg.

## In short

**★ New (limited search):** Buggy Challenge sums the five letters of the drawn name **TAITO**. If the sum is wrong, each jump
or hit **adds 26 units of fuel**. Fuel is what ends the game, so **this helps the player, and the operator loses**: a coin
lasts longer.

It also has a slow ROM sum that never finished in the runs here, so **what that one does is unknown**.

<img src="img/buggychl-game-pair.gif" width="720" alt="Buggy Challenge, genuine on the left and a patched copy on the right, with the fuel count under each: over the same frames the genuine fuel falls from 509 to 343 while the copy rises from 470 to 900">

*Left: genuine `buggychl`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it.
Played by a script: same inputs on both sides, nothing poked, the fuel count read from RAM. **The two cars are on different
drives**, so this shows the fuel rule and not the same drive twice. Frames 5,400 to 6,000: the genuine fuel goes from 509
down to 343, the copy's from 470 up to 900. The evidence for the cause is the control copy (letter still wrong, wanted byte
changed to suit), which behaved like the genuine set. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (the drawn letters, summed) |
| Routine | `$7A09`, called at `$0912` |
| Summed | five bytes at `$804B`, the drawn name |
| Compared with | `$86` (the operand at `$7A19`) |
| When | after a complete title screen (about frame 1,840) |
| Flag | `($8044)` = `$26` |
| Penalty | `$7A9F`, at each jump or hit, adds the flag to the fuel at `($81C0)`: 26 units more (the count is decimal) |

With the check passing, the flag is 0 and the same code adds nothing.

## The slow ROM sum

`$7A26` sums `$0000`-`$5FFF` a little at a time, with its own flag `($801B)`. It was not seen to finish, so **its effect is
unknown**. It did not cause the extra fuel.

## The other set

`buggychlt` has the same check at the same address. This is from its code; it was not run.

## In MAME

Nothing was poked. A real game, with the pedal held down and the wheel turned on a fixed pattern that never looks at the
game's memory, so every set gets the same inputs.

| Copy | `$7A9F` ran | Result |
|---|---|---|
| genuine `buggychl` | 10 times, flag 0 | fuel gone by frame 7,200 |
| a letter of TAITO wrong, balanced in a spare byte | 36 times, flag `$26` | fuel goes up 26 at a time (475, 501, 527, 552 on frames 5,461 to 5,464); still driving at frame 8,000 |
| the letter still wrong, and the wanted byte changed to suit | 10 times, flag 0 | the same fuel throughout as the genuine set |

So the name sum is the cause. It shows in the attract demo too: the fuel counter, 0 on the genuine set, goes to 26, 52 and
78.

The third copy matched the genuine set in 38 of 39 stills. In the last, at GAME OVER, a short column of © signs shows. That
is a mark left by our balancing byte, not a check.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `buggychl` with `$23BA` and `$23E5` changed to `$0B` and `$2496` to `$2B` (all in `a22-04-2.23`). The last
   change keeps the power-on sum right.
2. Let the title finish, then insert a coin, start and hold the pedal down.
3. Watch the fuel bar at each jump.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`buggychl.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/buggychl.cpp), does not mention it.

Not found in the sources checked (limited search): the name sum, the slow ROM sum and the extra fuel. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`buggychl.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked. The pedal and wheel were worked by a script, because an input recording drifted on playback.
- The two sides of the GIF are different drives, because the extra fuel had already changed the copy's game. The GIF shows
  the fuel rule; the evidence for the cause is the control copy under [In MAME](#in-mame).
- The slow ROM sum's effect is unknown. `buggychlt` is code only.
