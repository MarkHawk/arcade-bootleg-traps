# Exerizer / Sky Fox (Jaleco, 1987) – 248 lives in the seventeenth game

[Back to the README](../README.md)

MAME sets `skyfox` (Sky Fox, Nichibutsu USA licence), `exerizer` (Japan) and the bootleg `exerizerb`. Two Z80s; the checks are in the main one.
Addresses are CPU addresses in `exerizer`, and the first check is at the same place in all three. MAME 0.285, ROMs from 0.277 sets.

## In short

**★ New (limited search):** Exerizer counts the games started since switch-on. From the seventeenth, each new game first adds up four small pieces of
the program. If the [sum](../README.md#terms-used) is wrong, **the player gets 248 lives instead of 3**. A second check, on a bonus page, stops the game.

<img src="img/exerizer-lives-pair.gif" width="720" alt="Exerizer's seventeenth game, genuine on the left with two spare ships that run out, and a patched copy on the right with five spare ships that never go down">

*Left: genuine `exerizer`. Right: a copy we patched, with one unused byte changed. Seventeen coins and seventeen Starts on both sides,
nothing poked. The genuine game is over after its three ships. The copy starts with 248 and still shows five spares at the end. In MAME.*

## The check

**The lives.** `$0FF0` runs as every game is set up. It adds one to a counter at `$C027` and does nothing more until that reaches `$11`, which is 17.
Then it adds up 16 bytes from `$B4C7`, 32 from `$B960`, 48 from `$0850` and 16 from `$0819`. The total must be `$1F`. If not, `$101D` writes `$F8`, which is 248, to
`$C042`, the lives counter. The 32 bytes at `$B960` are the second check, so patching that one out sets off this one.

**The bonus page.** `$B960` runs when the HIT and TIME bonus page comes up, and counts at `$DD42`. The fifth time, it adds up `$0540` to `$055F`, which must give
`$BE`. If not, it throws away two return addresses and jumps to `$B4D5`.

Interpretation: both checks wait, so a copy looks good when it is first tried. 248 lives on one coin would then cost the operator, much as Taito's free
credits did.

## The bootlegs

`exerizerb` keeps both checks and the bytes they add up, so it passes (from the code).

## In MAME

**The lives.** One unused byte of the 48 changed, from `$00` to `$01`. Seventeen coins and Starts on both sides, no other inputs, nothing poked:

| | Genuine `exerizer` | Patched copy |
|---|---|---|
| lives as the 17th game starts (frame 67,604) | 3 | 248 |
| spare ships on the screen | 2, then 1, then none | 5, the most it draws, all the time |
| frame 73,040 | game over, title showing | still playing |

**The bonus page.** One byte of the 32 changed, from `$00` to `$01`. The page and its counters were **poked** on both sides, because a real game would have to reach it five times. The
genuine game goes on to the next wave. On the copy nothing more comes: the ship sits alone among the stars.

<img src="img/exerizer-fifth-pair.gif" width="720" alt="Exerizer's bonus page and what follows, genuine on the left where a serpent attacks, and a patched copy on the right where the ship stays alone">

*Left: genuine `exerizer`. Right: a copy we patched, with one byte changed. The bonus page and its counters were poked in the same way on both
sides; what follows is the game's own. In MAME.*

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build the patched copy, alone in its own folder: `python3 scripts/patchzip.py ~/roms skyfox exerizer/1.2v:087f:00:01` (a merged `skyfox.zip`)
2. Run `exerizer` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Without switching off, play seventeen games. The seventeenth starts with five spare ships showing, and they don't run out.

For the bonus page, change `exerizer/1.2v:0542:00:01` instead.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`skyfox.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/skyfox.cpp).

Not found in the sources checked (limited search): the two checks, the 248 lives and the stop after the bonus page. A limited search was made on 26 December 2026: the web and MAME's driver
source. The Cutting Room Floor doesn't permit automated access, so its pages were not opened for this repo.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- The bonus page check was shown with poked counters only.
- `skyfox` and `exerizerb` were read from their code only.
