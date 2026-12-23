# Galaxy Wars (Universal, 1979) – a sum over the maker's name that stops the coins

[Back to the README](../README.md)

MAME sets `galxwars`, `galxwars2` (Universal), `galxwarst` ("Universal (Taito license?)"), `galxwarst2` (Taito
Corporation licence) and the bootlegs `starw` and `starw1` (both titled Star Wars). Intel 8080. Addresses are CPU
addresses in `galxwars` unless a set is named. MAME 0.285.

## In short

Galaxy Wars checks its board through an input port; MAME's driver already describes that check (see
[Prior art](#prior-art-and-sources-checked)). **★ New (limited search):** it also **sums the block of ROM that holds the
name UNIVERSAL**. The sum is not looked at until the **32nd game since power-on**. If it is wrong then, the game
switches off its coin task: banked credits still play, then the machine sits in attract mode and takes no more money.

The two Star Wars bootlegs blanked the name and overwrote the comparison, so their check cannot fail.

<img src="img/galxwars-name-pair.gif" width="720" alt="Galaxy Wars, genuine on the left and a patched copy reading UNIUERSAL on the right: after the 32nd game starts, a second coin gives CREDIT 01 on the genuine side and leaves CREDIT 00 on the patched side">

*Left: genuine `galxwars`. Right: a copy we patched, with the V of UNIVERSAL changed to U (one byte). Same inputs on
both sides. The game counter is poked to 31 on both, so the game started is the 32nd; everything else is natural. The
coin inserted at frame 4500 gives CREDIT 01 on the genuine side and nothing on the patched side. The two games drift
apart after the check first fails. In MAME.*

## The check

| Item | Where |
|---|---|
| Routine | entered at `$01A2`, sum loop at `$01AB`, run from the idle loop |
| Summed | XOR of `$4B` bytes from `$0458` to `$04A2`, through a pointer at `$0199` |
| The name inside it | `$048F`-`$0497` |
| Compared with | the byte at `$01BF` (`$17`), which is also the operand of the next instruction |
| Gate | the game counter at `$23FF` must be `$20` (32) or more; a game start adds 1 (`$055A`) |
| On a mismatch | `mvi a,$17` / `rst 7` kills task 7 (`$0400`), the coin task |

The counter is in RAM that the boot code clears, and MAME maps no battery-backed memory, so the lock needs 32 games in
one powered session. A soft reset in MAME cleared it too.

The **port check** shares the penalty: input port IN0 must read `$40`, or the board restarts at boot (`$01D6`), and on
the coin path (`$045E`) a different reading stops the coin task.

## The other sets

| Set | Name in the summed block | Sum length | Stored byte matches | Compare and branch | Does the check run? | On a mismatch | Port check at `$01D6` |
|---|---|---|---|---|---|---|---|
| `galxwars` | UNIVERSAL | `$4B` | yes (`$17` at `$01BF`) | as written | from the 32nd game; passes | coins refused | intact |
| `galxwars2` | UNIVERSAL | `$4B` | yes (`$29` at `$0006`) | as written | from the 32nd game; passes | coins refused | intact |
| `galxwarst` | removed | `$33` | stored `D3` at `$01A0`, sum `E7` | branch inverted | not in play: the counter never counts | it would fail only if the sum equalled `D3`, which it cannot | absent |
| `galxwarst2` | UNIVERSAL, still there | `$74` | no (`$AC` at `$0006`, sum `$5F`) | branch always taken | yes, to no effect | nothing | NOPped |
| `starw`, `starw1` | blanked (nine spaces) | `$4B` | no (`$17`, sum `$DE`) | compare NOPped, branch always taken | yes, to no effect | nothing | read replaced by the expected value |

"Runs" for the other sets was seen in MAME with the counter poked past the gate. No set as shipped fails: two because
the sum matches, four because the check can no longer fail. The coin lock on `galxwars2` was shown with a patched name
and the counter poked.

Interpretation, set by set:

- `starw` and `starw1`: a bootlegger blanked the name, overwrote the compare in place and replaced the port read.
- `galxwarst2`: shows \*TAITO CORPORATION\*. The stored byte was moved and the range lengthened to take in the new
  line, but the sum does not match and the branch is off. That looks like an edit to a release rather than a hunt for
  one byte. Whether Taito or Universal made it cannot be told from the bytes.
- `galxwarst`: name removed, range shortened to stop before it, branch inverted, counter NOPped. A licensed rebuild
  and an unlicensed edit both fit; it is not decidable from the bytes.

Who changed `galxwarst` and `galxwarst2` is not known.

## The bootlegs

`starw` and `starw1` (Yamashita) are the two sets MAME marks as bootlegs. Both show no company line, and both removed
the protection: the name sum still runs after 32 games but its result is ignored, and the port is no longer read at
`$01D6`.

## In MAME

`galxwars` against the patched copy (V to U), same scripted inputs:

| Run | Result |
|---|---|
| Counter poked (`$23FF` set to `$1F` once at frame 100; everything else natural) | genuine: keeps playing and taking coins (34 games). Patched: the title reads UNIUERSAL, the game in progress finishes, then no coin is accepted |
| Natural (32 real game starts, nothing poked) | patched: the check first fails at frame 74,610, just after the 32nd start (frame 74,603); credits then only fall. Genuine: no failure in 42 games |

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:

1. Build a copy of `galxwars` with the byte at CPU `$0492` changed from `$1F` to `$1E`.
2. Either start 32 games, or write `$1F` to `$23FF` once and start one.
3. Let that game end and insert a coin: the credit count does not change.

## Prior art and sources checked

Published, and not claimed here:
- The port check on IN0, both at boot and on the coin path: MAME 0.285's
  [`8080bw.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midw8080/8080bw.cpp), in the comment on the
  Galaxy Wars inputs ("crude protection/anti-tampering").

Not found in the sources checked (limited search): the sum over the name, its 32-game delay, the coin lock as its
penalty, and what the Star Wars and Taito sets did with it. Sources checked: MAME's driver sources (0.285
`8080bw.cpp`) and a short web search (23 December 2026). The Cutting Room Floor doesn't permit automated access, so
its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copy is one we made (`$0492`, V to U). It is not a dumped bootleg.
- The GIF and most runs poke the game counter; the natural run did not.
- The other sets' behaviour is read from their code, and their check was run with the counter poked. Their coin-path
  port check was not examined.
