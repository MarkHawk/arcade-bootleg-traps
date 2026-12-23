# Go Go Mr. Yamaguchi (Kaneko / Taito, 1985) – a sum over the maker's line that jumps to a random address

[Back to the README](../README.md)

MAME set `yamagchi` (Go Go Mr. Yamaguchi / Yuke Yuke Yamaguchi-kun), the only one. The check is on the main Z80. Addresses
are CPU addresses. MAME 0.285. MAME has no bootleg of this game.

## In short

MAME's driver marks some reads on this board "protection?" (see [Prior art](#prior-art-and-sources-checked)); this is
something else. **★ New (limited search):** the game sums its **TAITO CORP** line at the title. If the sum is wrong, then
during play it **jumps to a random address**. In MAME the game restarted.

<img src="img/yamagchi-restart-pair.gif" width="720" alt="Go Go Mr. Yamaguchi, genuine on the left and a patched copy on the right: the genuine side plays on while the copy drops out of play and restarts at its title screen">

*Left: genuine `yamagchi`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 3,550 to 3,950: the copy restarts at frame 3,680 while the genuine side plays
on. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | name check (a sum over the stored text) |
| Routine | `$0EF1` |
| Summed | 21 bytes from `$12EF`, the TAITO CORP line |
| Compared with | `$48` |
| When | at the title (frame 51) |
| Flag | `($C0E2)`, tested in play at `$0829` and `$091F` |
| Penalty | `$082E`: `ld a,r` / `ld l,a` / `jp (hl)` |

The penalty puts the Z80's [refresh register](../README.md#terms-used), which changes all the time, into the low half of
an address and jumps there.

## In MAME

Nothing was poked. Same inputs on every copy.

| Copy | Result |
|---|---|
| genuine `yamagchi` | plays on; never restarted in 20,000 frames |
| a letter of TAITO wrong, balanced in a spare byte | restarts at frame 3,680; in a longer run, four restarts in 20,000 frames |
| the letter still wrong, and the wanted value changed to suit | no restart; plays as the genuine set |

So the name sum is the cause. No ROM sum with an effect was seen in this game.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `yamagchi` with `$12F1` changed to `$12` and `$30FA` to `$FF` (both in `a38-01.3s`). The second change
   keeps the power-on sum right.
2. Insert a coin, start and play.
3. The game drops back to its title.

## Prior art and sources checked

Published, and not claimed here:
- Four reads at `$D803`, `$D806`, `$D900` and `$D938` that MAME 0.285's
  [`tsamurai.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/tsamurai.cpp) marks "protection?" on the board this game shares with
  Samurai Nihon-Ichi, and answers with fixed values. The driver does not mention the check on this page.

Not found in the sources checked (limited search): the sum over the maker's line and the random jump. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`tsamurai.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- The jump goes to a changing address, so another run could end differently, and a board could too.
