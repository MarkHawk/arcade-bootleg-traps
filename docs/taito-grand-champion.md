# Grand Champion (Taito, 1981) – a sum over the maker's name that gives the player free credits

[Back to the README](../README.md)

MAME sets `grchamp`, `grchampa` and `grchampb` (sets 1 to 3, all Taito). The check is on the main Z80. Addresses are CPU
addresses in `grchamp` unless a set is named. MAME 0.285. MAME has no set of this game marked as a bootleg.

## In short

**★ New (limited search):** at every start, Grand Champion sums the maker's line, TAITO CORP, and a few bytes of its code.
If the sum is wrong and no credits are left, it adds one. **This helps the player: every game pays for the next one, and
the operator loses.**

<img src="img/grchamp-credit-pair.gif" width="720" alt="Grand Champion, genuine on the left and a patched copy on the right, one coin in each: after the first race the genuine side shows its title screen while the copy starts a second race by itself">

*Left: genuine `grchamp`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. One
coin on each side and no other input, nothing poked. Frames 12,000 to 13,200, after the first race: the genuine side goes
back to its title, while the copy starts a second race on a free credit. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (a sum over the stored text) |
| Routine | `$1060`, called at `$115B` |
| Summed | 24 bytes from `$05FC` (the maker's line) and 16 bytes of code from `$0590` |
| Compared with | `$A3` (the operand at `$1074`) |
| When | after each start |
| Flag | none: it acts at once |
| Penalty | `inc ($4253)`, the credit counter, when it is 0: a free credit |

## The other sets

- `grchampa`: the same idea at two other places. `$182B` hangs the game and `$2933` gives the credit. **Code only:** MAME
  marks this set as not working, and in the runs here even the genuine set kept resetting after a coin.
- `grchampb`: no such sum was found.

## In MAME

Nothing was poked. One coin at frame 600 and no other input.

| Copy | Result |
|---|---|
| genuine `grchamp` | one race, then the title and INSERT COIN |
| a letter of TAITO wrong, balanced in a spare byte | free credit at frame 774, just after the start; a second race starts by itself and leaves another free credit at frame 12,505 |
| the letter still wrong, and the wanted byte changed to suit | no free credit |
| name intact, only spare bytes changed | no free credit |

The last two rows show that the name is the cause.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `grchamp` with `$0601` changed to `$0B` and `$09FA` to `$FF` (both in `gm03`). The second change keeps
   the power-on sum right.
2. Insert one coin and touch nothing else.
3. When the first race ends, a second starts by itself.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`grchamp.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/grchamp.cpp), does not mention it.

Not found in the sources checked (limited search): the name sum and the free credit it gives. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`grchamp.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- `grchampa`'s two checks are code only.
