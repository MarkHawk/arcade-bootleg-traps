# Return of the Invaders (Taito, 1985) – two checks that feed one penalty: every second lost life is free

[Back to the README](../README.md)

MAME sets `retofinv` (genuine), `retofinvb` (bootleg with its own 68705), `retofinvb1`, `retofinvb2`, `retofinvb3` (an
Italian board) and `retofinvbv` (the Video Dens, Madrid, version): all four of the last have no MCU. Two Z80s for the
game and a third for sound, with a 68705 [MCU](../README.md#terms-used) on the genuine board. Addresses are main-CPU
addresses in `retofinv` unless marked "MCU", written with a `$` prefix. MAME 0.285, ROMs from 0.277 sets. Frame
numbers count from reset.

## In short

**Already published.** MAME's [`retofinv.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/retofinv.cpp)
notes that the genuine MCU is dumped, that the bootleg MCU is a "clean room" reimplementation that is "not 100%
functional (flip screen does not work)", and that with the flip DIP on, "the game hangs when starting a game". The
driver also says the staff names were found "by some digging" in the ROM. Arcade History says UPL and Comix did the
outsourced work and the Japanese staff appear on screen, and the Arcade Database says Taito omitted UPL; neither
describes the check below.

**What this adds**, read in the code and run in MAME:

- Two checks feed one penalty. At boot, five tiles read back off the screen must spell **TAITO**. Separately, a slow
  rolling sum of the ROM at `$0000-$1FFF` takes about 50 minutes of play to finish. If either fails, the per-life loop
  **makes every second lost life free**. Interpretation: that cuts the operator's takings, like the 1979 free-credit
  traps, rather than spoiling the game.
- **All four no-MCU bootlegs fail the checks and NOP exactly the three bytes that act on them** (`$206B-$206D`). With
  those bytes put back in `retofinvb1`, the free lives return.
- The 68705 does lighter work than in Elevator Action: a boot reply, the starting lives, a state round trip. A bootleg
  MCU answers them with constants and a brute-force search, and cannot answer the flip case.
- The ROM also holds the names of four people, drawn only after a **button combination in attract mode**. UPL, who
  developed the game, is not credited on screen.

<img src="img/retofinv-trap-pair.gif" width="720" alt="Return of the Invaders, genuine on the left and a copy with the copyright text changed on the right, same inputs: both lose a life at the same moment, but afterwards the genuine side shows one spare ship and the changed side still shows two">

*Left: genuine `retofinv`. Right: a copy with the five tiles of "TAITO" changed to "VIDEO" (as the Video Dens set did) and one
compensation byte at `$5FF0` so the boot sum stays zero. Both in MAME; the copyright text was changed to simulate a
bootleg. Same scripted inputs on both (coin at frame 600, Start at 700, then Left and Right alternating every 90 frames
and Fire on 4 of every 12). Frames 2920 to 3040. The first death after the failed check is still charged; every second
one after is free. Here the right side's second death at about frame 2970 leaves its life count at 2 (the flag goes from
`$E2` to `$E3`) while the genuine side drops from 2 to 1. Nothing is poked.*

## The two checks

| | Text check | Rolling ROM sum |
|---|---|---|
| Flag | `$980D` | `$980E` |
| What it reads | five tile codes from the screen's tile RAM, copied by `$41A9` (called from the attract routine at `$1790`) | the ROM, one byte per call of `$41EF`, over `$0000-$1FFF` |
| What it wants | the codes plus `$26` sum to `$3F` (checked at `$41D3`, called at `$1793`) | a final running value of zero |
| Failure | writes `$E1` to `$980D` (at `$41ED`) | writes `$E2` to `$980E` (at `$4219`) |
| When | when the attract screen routine runs: at boot frame 53 the five bytes read `7A 67 6F 7A 75`, "TAITO" plus `$26`, sum `$3F` | the pointer only advances during play: `$41EF` is called from six places in the game-play code |

In MAME the pointer moves about 0.045 bytes a frame in continuous play, so one pass takes about 50 minutes of play
(worked out from the sampled rate); averaged over a scripted game plus attract it is about 0.019 a frame, about 2 hours.
`$980D` is read only at `$2058` and `$980E` only at `$205F`. Nothing else in the main or sound program touches either.

**The penalty.** The loop at `$2027-$2073` runs one pass per life: `$2038` is the MCU round trip, then the game draws and
plays the life at `$2146`, and `$206E` takes one off the lives. If either flag is non-zero, the flag is incremented after
the life ends, and **when the new value is odd, `jp $2027` at `$206B` replays a life without taking one off**. The text
check sets `$E1` (odd), so after it the first death is charged (the flag goes to `$E2`, even) and the second is free;
the rolling sum sets `$E2` (even), so after it the first death is already free. From then on every second one is free. Score,
credits and stage flow looked the same in a RAM diff of `$9920-$995F`; only lives and a frame counter differ.

Interpretation: a "profit" trap, aimed at the operator's takings. The shape (a check unrelated to the MCU, a long delay,
and the effect in a different routine) is like the delayed checks in Taito's Elevator Action; that comparison rests on
behaviour, not on shared code, and UPL, who are said to have developed the game, may not have been Taito's own team.

## The 68705's three exchanges

| Where | What it does | A wrong answer |
|---|---|---|
| `$4000-$4010`, at boot | ORs `$4E` into a read from the MCU, writes it back and expects `$3B`, else prints `( BAD HW )` | the screen stops on the message with repeated resets (reply altered to `$3A`) |
| `$0B11-$0B44` | the MCU decodes the DIP switches into the starting lives and another setting | accepted straight away: a reply altered to 9 gave 9 lives |
| `$4051`, called at `$2038` | the Z80 encodes stage parity, lives and the flip flag into 8 bytes, the MCU decodes and returns them | accepted: wrong bytes became the stage, lives or flip state |

Interpretation, from the MCU's code: the MCU sums its own ROM at reset and replies with that sum to the first byte, which is
why `$3B` only works as the first command. The genuine MCU returned the encoded input unchanged for all 360 inputs
injected from Lua. The Z80 also sums `$0000-$5FFF` at boot (`$4224`, called at `$4287`); the total must be zero, else
`( BAD ROM )` and a reset loop. These are lighter than Elevator Action's: no heartbeat, no MCU-supplied code, no delayed
sabotage from the MCU itself. A wrong answer acts at once or not at all.

## The bootlegs

| Set | MCU | What it did |
|---|---|---|
| `retofinvb` | bootleg 68705 (dumped) | main ROMs identical to the genuine set, so the TAITO text and ROM sums pass and the free-lives jump is intact; nothing trips |
| `retofinvb1` | none | replaced the DIP and lives exchange with inline code, forged the boot reply, made the ROM-sum failure a `ret`, removed the round trip, NOPped `$206B-$206D` |
| `retofinvb2` | none | the same by jump stubs at `$5EA0-$5EC0` (one byte at `$5F06`, `FF` to `AA`, is unexplained) |
| `retofinvb3` | none (Italian board) | the same inline; the ROM-check and MCU-check calls (`$4287`, `$429F`) removed at the caller |
| `retofinvbv` | none (Video Dens, Madrid) | `retofinvb2`'s patches plus the copyright changed to its own name |

**The bootleggers' fix.** All four no-MCU sets fail the rolling sum (end values `AA`, `0C`, `BA`, `30`), and `retofinvbv`
also fails the TAITO text check, because the Spanish preservation site
[recreativas.org](https://www.recreativas.org/return-of-the-invaders-14794-videodens) says the title screen's copyright was
changed to "(C) Video Dens (Madrid)". All four NOP exactly `$206B-$206D`, the only place the flags act. **With those three
bytes (`C3 27 20`) put back in `retofinvb1`, the free lives come back.** The no-MCU sets never touch the MCU ports (0 writes).

**`retofinvb`'s MCU.** About 460 bytes of code, read from the dump. The boot reply `$3B` is a hard-coded constant, not a
computed sum. The DIP exchange uses a table. The state round trip is solved by brute force: it searches 1 to 255 and 1 to
15 for values that the encoder maps back to the input, and returns a hard-coded 0 for the flip flag. So the flip flag
always comes back "off", and lives of 0 or over 15 or a stage byte of 0 cannot be answered. In MAME with the flip DIP set,
the MCU **stalls from frame 706 to frame 2081 (about 23 s)**, then answers with 1 life, stage 0 and flip off in place of 3
lives, stage 1 and flip on. MAME's note says the game "hangs"; in MAME it continues after about 23 s with those values.
With default DIPs the exchange matched the genuine MCU in all 39 bus events logged.

## Hidden staff credits

The game's main ROM holds four lines that nothing in normal play shows: **NOBUO KODERA, AKIRA NAKAKUMA, HIKARU KASAHARA
and COMIX LTD. 1985**. UPL is not named anywhere on screen. Another block holds "Programed by NAKAKUMA AKIRA V 1.0
(85.3.15)": only the surname is read (the main code compares it with `$7B00` to hook in a diagnostic ROM, as MAME's
driver notes). The strings are identical in all six sets; the bootlegs kept the routine byte for byte.

**Trigger, with real inputs, in all six sets:**

1. In attract mode, hold **1P Start, 2P Start, P1 Left, P1 Fire, P2 Left and P2 Fire** together for a moment (the test
   held them from frame 500 to 559). The routine at `$04BA` checks all six at once, and the key `$9969-$996A = AA 55`
   is stored a frame later (frame 503 in the run).
2. **Keep 2P Start held**, with Left, Right and Fire released on both players. At the next attract screen change the routine
   at `$1DAE` clears the screen and prints the four lines for the length of that screen's delay. If 2P Start is not held
   at that moment the key is spent and nothing shows.

In MAME no memory is poked. The inputs came from a Lua script held through MAME's own recording and replay; the
recording replays to the same read at frame 989 and a no-input control shows nothing. A tap on the tile RAM of both CPUs
caught a planted "KODERA" and the real combination, and caught nothing in three minutes of plain attract or of attract
with Service 1 and Tilt pulsed. The strings were read at frames 989 (`retofinv`), 986 (`retofinvb`, `retofinvb1`) and 951
(`retofinvb2`, `retofinvb3`, `retofinvbv`).

<img src="img/retofinv-credits.gif" width="360" alt="Return of the Invaders attract mode, then the four staff lines NOBUO KODERA, AKIRA NAKAKUMA, HIKARU KASAHARA and COMIX LTD. 1985 on a black screen">

*Genuine `retofinv` in MAME, from a replayed recording of real inputs (six inputs held at frames 500 to 559, then 2P Start
kept held); nothing poked. The credits appear at frame 989. The captions follow the recorded schedule. The recording is not committed.*

Interpretation: Arcade History's mention of a "small code change" most likely describes a patch of this kind. A copy with
`jp $1DD4` in place of the three bytes at `$1DAE` (and `$5FF0` changed to keep the boot sum) shows the same screen at the
first attract change with no input (patched copy, labelled). That patch sits in `$0000-$1FFF`, so the rolling sum above
would catch it.

## In MAME

- **Control**, nothing poked, 12,000 frames of scripted play: the pass counter shows lives 3, 2, 1 for game 1 and again
  for game 2 (reads of `$9920` at `$202D`, one per life); both flags stay 0.
- **`$980E` poked** to `$E2` at frame 1000: four lives from three, the free pass at the first death after the poke. Three
  other bot phases show the same alternate pattern.
- **`$980D` natural:** a copy with "TAITO" changed to "VIDEO" and the boot sum kept at 0 sets `$980D` to `$E1` at frame
  54, before any game, then shows the same alternate-free lives.
- **`$980E` natural, pointer poked:** a copy with a two-byte change that keeps the boot sum at 0 but breaks the rolling
  sum (end value 02). With the pointer poked to `$1F00` and its right running value at frame 1000, the check finishes by
  itself and sets the flag at frame 14261. The unpatched control with the same pokes never sets it in 30,000 frames.
- **`retofinvb1`:** with the pointer poked to `$1F00` and its own running value `AA` at frame 1000, the flag sets at frame
  3186 and the lives stay normal; with the three bytes restored in a patched copy, free replays appear.

## Rerun

The Lua scripts and recordings behind this page are kept outside the repo for now, so there is no demo script here.
By hand, through `scripts/mame.sh` with a ROM folder holding the sets:

1. Edit a copy of `retofinv` (build it with `scripts/patchzip.py`, one folder on the ROM path) so the five TAITO tiles read
   "VIDEO", fixing the boot sum with one byte at `$5FF0`. Play both sides with the inputs in the caption and watch `$9928`.
2. For the bootleg case, put `C3 27 20` at `$206B` in `retofinvb1` and poke the rolling-sum pointer at `$9814` as above.
3. For the credits, hold the six inputs for 60 frames in attract and keep 2P Start held.

## Prior art and sources checked

Published, and not claimed here:

- MAME's [`retofinv.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/retofinv.cpp): the genuine MCU
  dump, the bootleg MCU as a "clean room" reimplementation without a working flip screen, the hang with the flip DIP
  on, the diagnostic-ROM hook, and the staff names found in the ROM.
- Arcade History (UPL and Comix did the outsourced work, with the Japanese staff shown on screen) and the Arcade
  Database (Taito omitted UPL): neither gives a trigger for the staff names.
- [recreativas.org](https://www.recreativas.org/return-of-the-invaders-14794-videodens): the Video Dens version's
  copyright changed to its own name. It does not mention a check or an effect.
- Set listings: [Arcade Database](https://adb.arcadeitalia.net/dettaglio_mame.php?game_name=retofinv&search_id=),
  [spludlow](https://data.spludlow.co.uk/mame/machine/retofinvb1) and
  [Games Database](https://www.gamesdatabase.org/mame-rom/retofinv).

Not found in the sources checked: the TAITO tile check, the rolling ROM sum, the free-life jump at `$206B`, the
bootleggers' NOP, the `$3B` boot sum, the lives-from-MCU path, the brute-force round trip, and the button combination
for the staff credits. Sources checked: MAME's driver comments, the set listings above, recreativas.org, three web
searches (a copyright check, a slow ROM check, free lives or `$206B`; with TCRF excluded) and a search for a cheat entry
that shows the credits (a cheat file credit list names the game with no contents). TCRF was not checked: TCRF does not
allow automated or AI access.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The trap pair uses a **patched copy** (TAITO to VIDEO, one compensation byte) to simulate a bootleg, not a dump. The
  rolling-sum demonstrations **poke the pointer** to `$1F00` (and the matching running value) so the check ends at once;
  the real pass is about 50 minutes of play, from the sampled rate. The `$980E` poke case is labelled as such above.
- Scripted play only: one bot, a few phases. One run kept the bot alive at 1 life for over 10,000 frames; reruns with
  shifted phases did not, which is put down to the bot's timeline, not the flag.
- The credits trigger is a recorded run of real inputs; the recording is not committed. The six-input combination was
  not tried by hand.
- The bootleg MCU's stall is measured with one DIP setting. Injected commands after boot got no reply from it, so a
  full comparison of its answers with the genuine MCU's was not possible.
- Whether UPL, Comix or Taito's own team wrote the checks is not known.
