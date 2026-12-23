# Space Panic (Universal, 1980) – sums over the program and its title, and a hidden second name

[Back to the README](../README.md)

MAME sets `panic`, `panic2`, `panic3`, `panic4`, `panich` (harder) and `panicger` (ADP Automaten licence). One Z80.
Addresses are CPU addresses in `panic`. MAME 0.285. MAME has no set of this game marked as a bootleg.

## In short

**★ New (limited search):** Space Panic guards itself with **nine XOR sums**. One covers the whole program and one
covers the visible title, "© UNIVERSAL 1980". Characters of the title are also used as **start addresses**: the year's
digits for two sums, the U and N for a third. So editing the name or year also moves where they start. The game also
carries a second UNIVERSAL line in scrambled letters.

A failed whole-program sum leaves a game that can't be played. A failed title sum blanks the screen when a game starts.

<img src="img/panic-title-pair.gif" width="720" alt="Space Panic, genuine on the left and a patched copy reading UNIUERSAL on the right: both reach the start screen, then the genuine game draws its ladders and floors while the patched screen goes black but for one monster">

*Left: genuine `panic`. Right: a copy we patched, with the V of UNIVERSAL changed to U and one unused byte changed so
that the whole-program sum still passes. Same inputs on both sides; nothing poked. When the game starts, the genuine
side plays and the patched screen stays black apart from one monster. In MAME.*

## The nine sums

| Compare | Range summed | Start address comes from | When it runs | On a mismatch | Seen running in MAME? |
|---|---|---|---|---|---|
| `$0A77` | `$0000`-`$03FF` | RAM pointer at `$4070` | boot, and again from `$237C` | jump through `$4004` | yes |
| `$28BD`, **whole program** | `$0000`-`$37FF` | RAM pointer at `$4070`, length from `$080B` | from frame 40, continuously | memory zero-filled, carries on at `$23BF` | yes, failure too |
| `$1A0E` | `$097E`-`$0A4A` | built into the code | attract and play | jumps to the hidden-line routine, which does nothing unless its buttons are held | yes |
| `$063D` | `$19B6`-`$1AB5` | **year digits** at `$05F1`, plus `$10B5` | attract | **none: it compares with the loop counter, not the sum** | yes (inert) |
| `$073F` | `$260D`-`$2910` | **year digits** at `$05F2`, plus `$1E04` | attract | `jp (hl)` through `$074C` | yes |
| `$0B46` | `$2D59`-`$3158` | built into the code | game start | `jp (hl)` to just past the range | yes |
| `$09AD`, **title** | `$056F`-`$066E` | built into the code | game start | screen cleared, stays black | yes, failure too |
| `$1A6D` | `$352A`-`$3729` | pointer at `$354E`, plus `$2D33` | in play | jump to `$2BB4` | yes |
| `$2944` | `$364E`-`$374D` | **the letters U and N** at `$05E7`, plus `$1F30` | called from `$184A` | memory zero-filled | **no: code only** (not reached in play) |

The effects of the whole-program and title sums were seen; the other effects are read from the code. The title's `E` is
also read, as the string's length (`$05BF`).

## The two effects, kept apart

| Patched copy (ours) | Whole-program sum | Title sum | Seen in MAME |
|---|---|---|---|
| one unused filler byte, `$0432` `$FF` to `$FE` | fails | passes | attract runs; a started game can't be played: no enemies, oxygen 0, score and lives drawn wrongly |
| V to U at `$05EA`, **and** `$0432` `$FF` to `$FE` (the two changes cancel in the whole-program sum) | passes | fails | attract runs with the altered name; the screen goes black when a game starts and stays black |

## The hidden second line

An [ownership mark](../README.md#terms-used). Insert a coin, then hold Button 1 + Right + 1P Start: a second UNIVERSAL
appears, assembled from scrambled letters by the routine at `$1A13`. It is drawn and never compared (its bytes are
covered by the whole-program sum like everything else in the ROM). Shown with real inputs on all six sets.

## The other sets

`panic2`, `panic3`, `panicger` and `panich` carry the same nine sums (at moved addresses in the last two; `panich` sums
512 bytes in the ninth), and each sum matches its stored byte.

**`panic4`** is "Space Panic (set 4)" to MAME, by Universal, a clone of `panic`, with no bootleg wording. All eight
working compares are replaced by `cp a`, so they always pass, and data tables differ. Three sums no longer match
(whole program, `$1A0E` and `$073F`). The inert one is untouched, and the hidden line is still there. Interpretation:
it behaves like a modified program whose modifier had to defeat the sums; who did that cannot be told from the bytes.

## In MAME

Genuine and patched copies were run with the same scripted inputs, each patched zip alone on the ROM path. On the
genuine set no sum failed. Frame numbers depend on the inputs: the whole-program sum first ran at frame 40, and in one
random-play run the title sum at frame 1,377. The `$2944` sum did not run in 36,000 frames of random play.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:

1. Build a copy of `panic` with `$05EA` changed from `$1F` to `$1E` and `$0432` from `$FF` to `$FE`.
2. Insert a coin and press 1P Start: the screen goes black.
3. For the hidden line, on the genuine set, insert a coin and hold Button 1 + Right + 1P Start.

## Prior art and sources checked

Not found in the sources checked (limited search): the nine sums, the title characters used as start addresses, the
screen and gameplay effects, `panic4`'s patched compares and the hidden second line. Sources checked: MAME's driver
sources (0.285 `cosmic.cpp`) and a short web search (23 December 2026). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- Both patched copies are ones we made. They are not dumped bootlegs.
- Only the whole-program and title sums were made to fail. The other effects are from the code, and the `$2944` sum
  never ran.
- What the jumps of the `jp (hl)` failures lead to was not traced.
