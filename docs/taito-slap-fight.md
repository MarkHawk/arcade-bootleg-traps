# Slap Fight (Toaplan / Taito, 1986) – four slow ROM sums, one of which stops the game after 13 minutes

[Back to the README](../README.md)

MAME sets `slapfigh`, `slapfigha`, `alcon` (Alcon, the US version) and the bootlegs `slapfighb1`, `slapfighb2`, `slapfighb3`
and `slapfighm` (Modular System). The checks are on the main Z80. Addresses are CPU addresses in `slapfigh` unless a set is
named. MAME 0.285.

## In short

**★ New (limited search):** while you play, Slap Fight slowly adds up its ROM in **four different ways**. A failed first sum
gives a passing glitch. A failed second sum, about 13 minutes in, **stops the game** on a black screen. **Sums 3 and 4 are
code only.**

These are ROM sums, **not a name check**. **All four bootleg sets looked at have the checks
switched off.** In `slapfighb1` the sums still run and all four fail, but nothing acts on the result.

<img src="img/slapfigh-stop-pair.gif" width="720" alt="Slap Fight, genuine on the left and a patched copy on the right: the genuine side flies on while the copy goes to a black screen with RAM CHECK OK and stray sprites, and stays there">

*Left: genuine `slapfigh`. Right: a copy we patched, with an A of TAITO changed to B and one byte to balance the power-on
test, so the first two slow sums fail. Same inputs on both sides, nothing poked. Frames 45,840 to 46,440, about 13 minutes in:
the second sum fails at frame 45,988 and the copy stops. In MAME.*

## The check

| Sum | Routine | On a mismatch | Seen in MAME? |
|---|---|---|---|
| 1 | `$15AE` | `jp $06EB`, into the middle of a routine: a passing glitch | yes, frames 14,922 and 28,704 |
| 2 | `$1A92` | `$1AB9`: black screen with RAM CHECK OK and stray sprites; the game stops | yes, frame 45,988 |
| 3 | `$1CCF` | `$1CF4` | **code only** |
| 4 | `$205E` | `$2083` | **code only** |

All four cover `$0000`-`$BFFF` with ROM bank 0 switched in. The wanted bytes are at `$BFFC`-`$BFFF` in bank 1. There is no
flag: each acts at once.

## The other sets

`alcon` has the four sums at the same addresses. `slapfigha` has them at `$156F`, `$1A53`, `$1C90` and `$201F`. This is from
their code; they were not run.

## The bootlegs

All four sets looked at have the checks switched off. `slapfighb1` was run in MAME; the other three are from their code.

| Set | The four sums |
|---|---|
| `slapfighb1` | still run, at the same addresses, and **all four fail** on its own bytes. The `ret z` after each compare is now a plain `ret`, so nothing happens |
| `slapfighb2`, `slapfighb3` | the adding is blanked, and the same four `ret z` are now `ret` |
| `slapfighm` | still there, but each ends in `xor a` / `ret z`, so it always passes. MAME marks this set as not working |

The values in `slapfighb1`, worked out from the program bytes read back from MAME. The same arithmetic on the genuine
`slapfigh` gives all four wanted values.

| Sum | Wanted | Found in `slapfighb1` | The changed byte, `C8` (`ret z`) to `C9` (`ret`) | Penalty it no longer reaches |
|---|---|---|---|---|
| 1 | `$25` | `$21` | `$15D8` | `$15D9` |
| 2 | `$7E` | `$2C` | `$1AB8` | `$1AB9` |
| 3 | `$C9` | `$33` | `$1CF3` | `$1CF4` |
| 4 | `$DB` | `$DF` | `$2082` | `$2083` |

`ret z` goes back only if the sum was right. `ret` always goes back, so the code never runs on into the penalty.

## In MAME

Nothing was poked. Same inputs on every patched copy.

| Set or copy | Result |
|---|---|
| genuine `slapfigh` | plays on; no sum fails |
| a letter of TAITO wrong, so sums 1 and 2 fail | glitches at frames 14,922 and 28,704; stops at frame 45,988 and is still stopped at 62,000 |
| the letter still wrong, all four sums balanced | no penalty in 48,000 frames; same pictures as the genuine set |
| name intact, only sum 2 wrong | stops at frame 46,039 |

The last two rows settle it: the ROM sum is the cause, not the name.

The bootleg `slapfighb1`, untouched, ran to frame 110,000 with ordinary scripted play. Its sums 1 to 4 first finished at
frames 14,902, 48,152, 94,614 and 57,268, and all four failed. No penalty code was reached, and the stills taken after each
failed sum show the ordinary game.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `slapfigh` with offset `$36F7` of `a77_01.8n` changed to `$0B` and `$41CB` to `$FF`. The second change
   keeps the power-on sum right.
2. Insert a coin and play, or leave it running, for about 13 minutes.
3. The screen goes black and the game stops.

## Prior art and sources checked

Published, and not claimed here:
- That the board has a 68705 protection chip, and the notes on how the Tiger-Heli and Get Star bootlegs were patched: MAME
  0.285's [`slapfght.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/toaplan/slapfght.cpp). It does not mention the sums on this page.

Not found in the sources checked (limited search): the four slow ROM sums, the stop and how the bootlegs' checks are switched off. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`slapfght.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- `slapfighb1` was run as it is in MAME, with scripted inputs, to frame 110,000.
- The penalties of sums 3 and 4 are code only, and so is everything said here about the sets other than `slapfigh` and
  `slapfighb1`.
