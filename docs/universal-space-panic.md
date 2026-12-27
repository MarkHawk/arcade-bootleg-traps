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

<img src="img/panic-wholerom-pair.gif" width="720" alt="Space Panic, genuine on the left and a patched copy on the right: the genuine game is played with monsters and a falling oxygen number, the patched one has no monsters and its oxygen reads 0">

*Left: genuine `panic`. Right: a copy we patched, with one unused byte changed (`$0432`, `$FF` to `$FE`), so only the
whole-program sum fails. Same inputs on both sides; nothing poked. The sides already differ before the game starts. In
the game the patched side has no monsters, its oxygen reads 0 and its lives are not counted down. In MAME.*

## Which sums cover which compares

Every compare lies inside the range of the whole-program sum. Some lie inside another sum's range too, so patching one
compare is noticed by another sum, if that one is still working and runs.

| Compare patched on its own | Caught by |
|---|---|
| `$063D` (inert) | whole program and title, though its result is not used |
| `$073F` | whole program |
| `$09AD` (title) | whole program and `$1A0E` |
| `$0A77` | whole program |
| `$0B46` | whole program |
| `$1A0E` | whole program (also in the range of `$063D`, which cannot act) |
| `$1A6D` | whole program (also in the range of `$063D`, which cannot act) |
| `$28BD` (whole program) | `$073F` |
| `$2944` | whole program |

So the whole-program sum and `$073F` guard each other, and the title sum's compare is covered by two others. Both were
seen in MAME on patched copies of `panic`: with only `$28BD` changed to `cp a`, the `$073F` sum computes `$9C` against a
stored `$9B`; with only `$09AD` changed, the whole-program sum computes `$6D` against `$6A` and the `$1A0E` sum `$E6`
against `$E1`. The other rows are worked out from the ranges.

## The hidden second line

An [ownership mark](../README.md#terms-used). Insert a coin, then hold Button 1 + Right + 1P Start: a second UNIVERSAL
appears, assembled from scrambled letters by the routine at `$1A13`. It is drawn and never compared (its bytes are
covered by the whole-program sum like everything else in the ROM). Shown with real inputs on all six sets.

Video: [Space Panic on YouTube](https://www.youtube.com/watch?v=IC7eYiyvp_A) (silent)

## The other sets

`panic2`, `panic3`, `panicger` and `panich` carry the same nine sums (at moved addresses in the last two; `panich` sums
512 bytes in the ninth), and each sum matches its stored byte.

`panic4` is different: see below.

## `panic4`: compares switched off and a faster air bar

To MAME `panic4` is "Space Panic (set 4)", by Universal, a clone of `panic`, with no bootleg wording. The person who
added it wrote that it came from an original Universal board, and MAME's developers asked whether its differences were
bit rot or a code change ([pull request 11689](https://github.com/mamedev/mame/pull/11689)).

The closest set is `panic2`. `panic4` differs from it in **42 bytes, all code**, in six of the seven program ROMs:

| Change | Bytes | Where |
|---|---|---|
| All eight working compares made to always pass (`cp a`) | 8 | `$073F`, `$09AD`, `$0A77`, `$0B46`, `$1A0E`, `$1A6D`, `$28BD`, `$2944` |
| Calls to a new routine put into the air timer, and one call removed | 15 | `$263C`, `$2660`, `$267D`, `$2693` |
| A new routine, in what is `$FF` filler in `panic2` | 19 | `$37EA`-`$37FD` |

The new routine does the work its callers lost and, on every second call, clears one more cell of the air bar. So the
bar empties **1.5 times as fast** while the oxygen number counts as before, and a life is shorter.

<img src="img/panic4-oxygen-pair.gif" width="720" alt="Space Panic, panic2 on the left and panic4 on the right, the player standing still: both oxygen numbers read the same while the air bar on the right is shorter">

*Left: `panic2`. Right: `panic4`, both unedited. Same real inputs on both sides (coin, start, stand still); nothing
poked. The oxygen number is the same on both and the air bar is shorter on the right. At frame 2700 it has moved 45
steps against 30, with 1400 showing on both. In MAME.*

With monster collision poked off on both sets, so that the player lives until the air runs out, the first life's air
lasts about 74 s in `panic4` against 108 s in `panic2` (4,321 frames against 6,305, at 58.64 frames a second). The call
removed at `$267D` is the one that sets the number to zero when the bar reaches its last band, so in `panic4` 680 is
still showing. With real inputs alone, no run got as far as the end of the air.

Three sums no longer match their stored bytes (whole program, `$1A0E` and `$073F`), and the changed bytes inside each
range account exactly for the difference. With all eight compares switched off, nothing acts on it. The inert sum is
untouched, and the hidden line is still there.

Interpretation: this fits someone making the game harder and then silencing the sums that would have noticed. The
compare edits only set bits, as a decaying EPROM might, but they make the same instruction out of three different ones
at all eight places, and the new routine is working code. Who made the change cannot be told from the bytes.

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

Published, and not claimed here:
- `panic4` as a set read from a Universal board, and the question whether it is bit rot or a code change: MAME
  [pull request 11689](https://github.com/mamedev/mame/pull/11689).

Not found in the sources checked (limited search): the nine sums, the title characters used as start addresses, the
screen and gameplay effects, `panic4`'s patched compares and faster air bar, and the hidden second line. Sources checked: MAME's driver
sources (0.285 `cosmic.cpp`) and a short web search (23 December 2026). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- Both patched copies are ones we made. They are not dumped bootlegs.
- The `panic4` life lengths were measured with monster collision poked off, on the first life of the first level only.
- Only the whole-program and title sums were made to fail. The other effects are from the code, and the `$2944` sum
  never ran.
- What the jumps of the `jp (hl)` failures lead to was not traced.
- The sum coverage of `$28BD` and `$09AD` was seen in MAME; the other rows are from the ranges.
