# Moon Cresta (Spanish bootlegs, 1980) – copiers who guarded their own names

[Back to the README](../README.md)

Bootlegs of Nichibutsu's Moon Cresta. MAME sets with a live check: `mooncreg` and `mooncreg2` (Electrogame), `mooncrsl` (Laguna, as Cresta Mundo), `mooncptc`
(Petaco), `mooncrecm` (Centromatic), `mooncrstso` (Sonic), `meteora` (Alca), `smooncrs` (Super Moon Cresta) and `mutacion` (Explomatic). Main CPU: a
Z80. Addresses are CPU addresses. MAME 0.285, ROMs from 0.277 merged sets. The years are MAME's, some with a question mark.

These are bootleggers' checks, not Nichibutsu's. None was found in the program of any Nichibutsu Moon Cresta set looked at; the SNK set was missing from
the ROMs used.

## In short

**★ New (limited search):** the Spanish copies of Moon Cresta carry traps put there by **the bootleggers, to guard their own names**. Change
ELECTROGAME, LAGUNA S.A. or PETACO on the screen and the game breaks: at once, after a few minutes, or only after six good games.

One real bootleg **fails its own check**. In `mooncreg` the name ELECTROGAME has been blanked, but the check still looks for it. Played with real
inputs in MAME, with nothing poked, it ran for seven games and broke down in the eighth.

<img src="img/mooncreg-electrogame-pair.gif" width="720" alt="Moon Cresta bootleg mooncreg, a copy with the failure jump removed on the left and the untouched set on the right, same recorded inputs: the left side plays on, while the right side fills with garbage and goes back to the title">

*Left: a copy of `mooncreg` we patched, with only the jump taken on a failure removed. Right: `mooncreg` untouched. The same recorded inputs on both
sides, played by a script; nothing poked. In the eighth game, at frame 59,806 and a score of 550, the untouched bootleg breaks down and returns to its
title. The patched copy plays on. In MAME.*

Two other bootlegs found here have checks of their own: [Mandinga](mandinga.md), which sums its own on-screen text, and Tiger Heli's
[`tigerhb1`](tiger-heli.md#the-bootlegs-own-check-tigerhb1).

## The name that waits for good players

- **What it covers:** the letters ELECTROGAME on the screen, compared with a hidden list at `$0FA0` in which every bit is reversed. In `mooncrsl` the name is LAGUNA S.A.
- **When it is armed:** each game over is looked at (`$1B77`). A game counts if the thousands digit of player 1's score is 2 or more and there are
  no credits left. At six such games, the check is switched on.
- **What stops it:** one or two credits left at a game over put the count back to 0. Three or more switch the trap off.
- **If it fails:** the check at `$298D` jumps into the middle of other code. The screen fills with garbage and the game goes back to its title.

Interpretation: a tester with a pile of credits would never see it. A machine on location, with one coin per game, would.

## The first shot that sinks your own ship

Petaco's copy, `mooncptc`, looks at single letters of its name. Each time a shot hits something, `$29E1` reads one place on the screen, where the T of
PETACO should be. If it is any other letter, **the player's own ship blows up**.

<img src="img/mooncptc-ship-pair.gif" width="720" alt="Petaco's Moon Cresta, untouched on the left and a copy reading PEUACO on the right, same inputs: on the copy the player's ship explodes at its first hit">

*Left: `mooncptc` untouched. Right: a copy we patched, with one letter changed so that the name reads PEUACO, and one spare byte changed to match. The
same recorded inputs on both sides, nothing poked. The first hit scores 100 on the left and destroys the player's ship on the right. In MAME.*

A second check, at `$37CB`, reads the P of PETACO. If that is wrong, the memory is cleared and the machine starts again in the middle of a game.

<img src="img/mooncptc-restart-pair.gif" width="720" alt="Petaco's Moon Cresta, untouched on the left and a copy reading QETACO on the right, same inputs: the copy goes back to its title page in the middle of the game">

*Left: `mooncptc` untouched. Right: a copy we patched, with one letter changed so that the name reads QETACO, and one spare byte changed to match. The
same recorded inputs on both sides, nothing poked. The copy restarts at frame 2,904, while the untouched set plays on. In MAME.*

`mooncrstso`, `meteora` and `smooncrs` have this second check too. Their names are different, but each has a P in that place, in the word POR, so they
pass. Interpretation: the wording was chosen, or kept, to suit the check.

## The wire on the board

- **What it covers:** one input line, bit 4 of port `$A800`. It is not a name check.
- **When:** `$3790` looks at it when something is hit and the tens digit of the player's score is 6.
- **If the line reads low:** the game jumps into the wrong code (`$0AA8`), hangs, and the [watchdog](../README.md#terms-used) restarts it.

MAME holds this line high for `mooncreg2`, `mooncrsl` and `mooncrecm`. Its source says the first two "will crash at round 3 otherwise, could be protection
(or a bad hack)". What was found here is what the code tests, and that it depends on the score, not the round. Interpretation: it looks for a wire on the bootlegger's own board.

<img src="img/mooncreg2-line-pair.gif" width="720" alt="Moon Cresta bootleg mooncreg2 with the input line reading low on both sides: on the left, with the score test switched off, the game plays on; on the right it hangs and restarts">

*Both sides are copies of `mooncreg2` that we patched so that the input line reads low, as it would with the wire missing. Left: the score test switched
off as well. Right: the check as dumped. The same recorded inputs on both sides, nothing poked. The check fires at frame 3,625 and the game restarts at
3,633. In MAME.*

## The bootlegs

| Set | Its own name | ELECTROGAME-type check | Letter checks | Input line |
|---|---|---|---|---|
| **`mooncreg`** | Electrogame, blanked | **live, and it fails** | none | blanked |
| `mooncrsl` | Laguna | live, passes | none | live |
| `mooncreg2` | Electrogame | cut out or skipped | none | live |
| `mooncrecm` | Centromatic | cut out or skipped | none | live |
| `mooncptc` | Petaco | cut out or skipped | both live, pass | never reached |
| `mooncrstso`, `meteora`, `smooncrs` | their own | cut out or skipped | the P only, passes | never reached |
| `mutacion` | Explomatic | never called | none | live |
| `ataqandr`, `sirio2` | their own | cut out or skipped | none | never reached |
| `floritas`, `floritasm`, `mooncrs4`, `spcdrag`, `sstarcrs` | their own | cut out or skipped | none | blanked or skipped |

Not all of these are Spanish: `mooncrs4`, `meteora`, `sstarcrs` and `smooncrs` come from other makers, and share the code. Which copy came first is not known.

## In MAME

| Run | Changed | Result |
|---|---|---|
| `mooncreg`, seven games of 2,440, 4,340, 2,440, 4,840, 2,440, 1,400 and 4,240 points | nothing | breaks down in the eighth game, frame 59,806 |
| the same inputs | the failure jump removed | plays on |
| `mooncptc` | T changed to U | the ship is lost at the first hit |
| `mooncptc` | P changed to Q | restarts at frame 2,904 |
| `mooncreg2` | the input line made to read low | hangs at frame 3,625, restarts at 3,633 |

The 1,400-point game did not count, so six of the seven did. `mooncrsl` was armed by poking memory, and passed. `mooncrstso`, `meteora` and `smooncrs` were run as they are, and pass.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, with a merged `mooncrst.zip`:

1. For ELECTROGAME: run `mooncreg` as it is. Put in one coin for each game, and play six games of 2,000 to 9,999 points, each ending with no
   credits left. Then play a seventh.
2. For the ship: `python3 scripts/patchzip.py ~/roms mooncrst mooncptc/mc2.bin:067E:1D:1E,mooncptc/mc6.bin:01F8:00:FF`, then run `mooncptc` and hit something.
3. For the restart: `python3 scripts/patchzip.py ~/roms mooncrst mooncptc/mc2.bin:067C:19:1A,mooncptc/mc6.bin:01F8:00:FF`, then run `mooncptc` and play.
4. For the input line: `python3 scripts/patchzip.py ~/roms mooncrst mooncreg2/7_r.bin:0798:10:20`, then run `mooncreg2` and play.

Run each through `scripts/mame.sh`, with the printed folder as the only `-rompath` for steps 2 to 4.

## Prior art and sources checked

Published, and not claimed here:
- The sets, their makers, and the crash when the input line is low: MAME 0.285's
  [`galaxian.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/galaxian/galaxian.cpp).

Not found in the sources checked (limited search): the name checks, how ELECTROGAME's is armed, the penalties, and what the input-line check tests. A limited search was made in
December 2026. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs. `mooncreg` is a real dump and was run untouched.
- The low input line was simulated. Whether a real board has that wire was not seen.
- `mutacion` is code only. MAME marks it as not working, and no coin registered in it.
- The table's "cut out", "skipped", "blanked" and "never reached" were read from the code.
