# Arkanoid (Taito, 1986) – a duplicate-code check whose mismatch hands out credits and points

[Back to the README](../README.md)

MAME sets `arkanoidjb` (Japan, older; the set every address here is read in), `arkanoid`, `arkanoiduo`, `arkanoidu`,
`arkanoidj`, `arkanoidja`, `arkanoidpe` and the two Tournament sets, with 15 bootlegs, 14 of them available here. A Z80
main CPU and a 68705 [MCU](../README.md#terms-used) on the genuine boards. Addresses are Z80 addresses in `arkanoidjb`
unless marked "MCU", written with a `$` prefix. Results are from MAME 0.285 with ROMs from 0.277 sets. Frame numbers
count from reset.

## In short

**Already published.** MAME's [`arkanoid.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp)
documents the MCU interface, the regional MCU dumps and a long list of bootleg differences. Its notes suggest that
several bootleg edits to notices and names were made to keep checksums intact: Stephh writes "IMO these changes are
made to bypass the checksums" about them. None of that describes the check below.

**What this adds**, read in the code and run in MAME:

- At power-on the Z80 streams its own ROM to the MCU and checks two replies ("BAD HARDWARE" on a wrong one). The code
  that does this, plus the error handling and the message, is a block of **109 bytes at `$034E-$03BA`: 92 bytes of Z80
  code and 17 bytes of message data**. A second copy sits at `$03EC-$0458`. In every path traced, **the second copy
  never executes**.
- Once the MCU test has passed, the Z80 **compares the two copies byte by byte**. If they differ, it copies its
  refresh register (a free-running counter) into the credit counter and into two score addends.
- In MAME, with one comparison read poked to force a mismatch (labelled): the machine **starts with spendable credits
  and no coin**, the CREDIT display shows a corrupt digit, and **two bricks score 2,379,720 points against 160 in a
  paid control**.
- Interpretation: the check sits on exactly the code a pirate has to change to remove the MCU.
- Of the 14 bootlegs available, **none kept the check passing by making the same edits to both copies**. Three that
  kept the MCU left both copies alone; nine changed only the first copy and replaced the comparison; the two Tayto sets
  kept the comparison loop and removed the branch that acts on a mismatch. **No unpoked set trips it.**

<img src="img/arkanoid-credit-pair.gif" width="720" alt="Arkanoid, older Japanese set, two copies side by side: on the left the game is at GAME OVER with score 00 and no credit; on the right, after one comparison read is poked, the same inputs have started a game and the score reads 2,379,720">

*Left: genuine `arkanoidjb`, natural. Right: the same set with ROMs unedited and one read poked: at frame 545 the first
byte the comparison reads from the first copy (`$034E`) is returned as `$20` instead of `$21`, so the two copies appear to
differ. No coins on either side. Start 1 is held for eight frames from frame 1450; nothing else is pressed. The left
board takes no credit and stays in attract; the right board has credit `$5C` from the refresh register, starts a game,
and at frame 2540 shows 2,379,720. In a separate paid control (one coin, same inputs, nothing poked) the score was 160 at
frame 2500. The right side's credit and score are the game's own response to the poked read.*

## The cold-boot test

The Z80 and the MCU run a test at reset. The Z80 sends every byte of its ROM from `$0000` to `$BFFE` through the latch at
`$D018`, handing over each byte once the MCU's semaphore at `$D00C` allows it. The MCU counts the `$FF` bytes and sums
the stream. The Z80 then reads two replies and expects `$55` at `$037E` and `$00` at `$038F`. Anything else prints
"BAD HARDWARE" and the Z80 waits for the watchdog. (The MCU's side is at MCU `$0177-$0180` and `$00E4-$00F2`.)

A single ROM read poked during the upload gives "BAD HARDWARE" on the genuine MCU's firmware and on its copy. The
test is real, so a pirate who removes the MCU has to remove or answer it. That is the Z80 code at `$034E-$03BA`.

| Part | First copy | Second copy | What it holds |
|---|---|---|---|
| Stream loop | `$034E-$0373` | `$03EC-$0411` | `LD HL,$0000`, two waits on bit 6 of `$D00C` either side of sending `(HL)` to `$D018`, a watchdog write at `$D010`, a countdown display call at `$0490`, and the end test on `HL` high byte `$BF` |
| Reply checks | `$0374-$0397` | `$0412-$0435` | two waits on bit 7, two reads of `$D018`, tile and sprite RAM clears (`$2117`, `$21D0`), the compare against `$55`, the store at `$ED8A` and the test for zero |
| Failure | `$0398-$03A9` | `$0436-$0447` | store at `$C435`, set the text position, call the writer at `$03D2`, then service the watchdog for ever |
| Message | `$03AA-$03BA` | `$0448-$0458` | one length byte (16), then `BAD HARDWARE` and four spaces: data, not code |

Copyright, paddle, ball, score and credit logic are all outside these ranges.

## The duplicate and the comparison

**The second copy does not run.** The reset path jumps from `$1852` to `$0340`, enters the first copy at frame 7 and
calls the comparison from `$03BE` at frame 545. The byte before the second copy, at `$03EB`, is a return, and the only
mapped reference to its entry address `$03EC` is the comparison's own `LD DE,$03EC` at `$046D`. In MAME, debugger
execution breakpoints on **every address from `$03EC` to `$0458`** did not fire in unpoked attract to frame 3000,
one-coin play to frame 3200, or service mode to frame 1800. A planted control (the program counter and a few bytes of work
RAM at `$C7F0-$C7F2` poked at frame 180) was seen executing `$C7F0` and then `$03EC` at frame 181, so the breakpoints
work. The conclusion is bounded by the paths played.

The second copy is read as data in three places: the MCU stream loop sends all 109 bytes, the comparison reads them, and a
separate sum of `$0000-$0FFF` at `$4EF8` visits them. None of that executes them.

**The comparison** (`$046A-$048C`). `HL` is `$034E`, `DE` is `$03EC` and `BC` is `$006D` (109). `LD A,(DE)` at `$0473`
reads the second copy and `CPI` at `$0474` compares it with the first. `$0476` takes the failure branch on the first
unequal pair. The failure path starts at `$047F` with `LD A,R`, which reads the Z80 refresh register, and:

- stores it in the credit counter `$C432` (at `$0481`),
- stores it in `$C433` and `$C434` (at `$0484` and `$0487`), the two score addends,
- loads it into the Z80's `I` register (at `$048A`).

Both paths rejoin at `$048C` and boot goes on. It runs after the MCU test has passed and before interrupts are enabled at
`$03C4`.

**What the values do.** `$5C` is 92 in the game's binary credit counter. The credit display routine at `$2478-$2492`
handles one or two digits up to 19: for 10 or more it draws a `1`, subtracts 10 once, then adds the digit tile base, so
92 leaves an out-of-range tile where the units digit goes (the small red mark in the picture). Starting a game subtracts
the credit directly at `$9349`: Start 1 spent one (`$5C` to `$5B`), and in a clean run with Start 2 it spent two. The
score path at `$58A8-$58B0` passes `$C434:$C433` to the BCD score adder at `$2723` on every score, so each brick adds
the refresh value as well. In a control that cleared only those two score bytes at frame 546, the free start stayed and the
score went back to the paid run's 160.

The value comes from a free-running counter, so it varies: `$5C` in the run shown, `$64` in a separate run.

## The bootlegs

Every bootleg that removed the MCU also dealt with this comparison. Byte counts are positions out of 109, compared with
`arkanoidjb`; the third column compares the two copies within the set.

| Sets | First copy changed | Second copy changed | Pairs that differ | What it did |
|---|---:|---:|---:|---|
| `arkanoidjbl`, `arkanoidjbl2` (Beta), `ark1ball` | 0 | 0 | 0 | Kept the MCU (a copy of Taito's firmware in set 1; a stand-in in the other two, see below). Both copies untouched, comparison passes. |
| `arkangc`, `arkblock`, `arkgcbl` | 62 | 0 | 62 | Replaced the first copy with their own start-up code. The comparison is replaced by a sum of `$7B00-$7FFF`. |
| `arkangc2`, `arkbloc3` | 65 | 0 | 65 | The same pattern, with padding at `$035E`. |
| `arkbloc2`, `arkgcbla`, `paddle2` | 64 | 0 | 64 | The same pattern; second copy survives intact. |
| `block2` | 64 | 0 | 64 | Adds an echo test at `$035E`; second copy intact, comparison replaced. |
| `arkatayt`, `arktayt2` (Tayto) | 90 | 11 | 80 | Blanked the first copy's instructions to NOPs and kept its message. Edited six branches in the second. **The `CPI` loop still runs, but the mismatch branch at `$0476` is NOPped.** |
| `arkaboot` | not known | not known | not known | The two unique Z80 files are not in the collection used (CRCs `3234917c` and `d57c6bff`), so it could not be run or compared. |

In the nine sets with first-copy-only edits, the replaced loop at `$046A` sums another area; six keep an addition and
three leave it out. Every outcome skips the credit and score stores.

**Interpretation.** The Tayto sets are the strongest sign of awareness: someone removed the branch that acts on a
mismatch and left the comparison, its operands and the failure routine in place. The other nine replaced the comparison
along with their start-up rewrite, which shows the inherited check was displaced, not who first understood it. The three
sets that kept the MCU needed no change, so their passing copies show nothing either way. **Whether any bootlegger
knew about the credit and score effect is open.**

For comparison, the genuine level-select revision `arkanoidja` differs from the older Japanese set at three positions in
each copy, with no mismatch between them, and the newer US, Japanese and Tournament sets match at two positions in each.
So Taito's own revisions edit both copies in step.

## Taito's other checks in the same code

The same Z80 program has other duplicate-code and sum checks. These are read in the code and, for the paired trials,
tested by forcing one read in MAME. None was reached by a natural mismatch.

- At `$167A` a mismatch can write the refresh register into the lives counter at `$1687`.
- At `$9240` it writes lives and sets a level-copy flag at `$ED86`; in the poked run execution then stopped at `$9731`.
- A comparison of 32 bytes at `$0683` and `$076E` (at `$061A`, using `CP` and `DJNZ`, so a search for `CPI` misses it)
  calls the sound routine with `$EE` on a mismatch.
- At least seven independent 4 KB sum routines cover `$0000-$0FFF`, `$2000-$2FFF`, `$4000-$4FFF`, `$6000-$6FFF` and
  `$8000-$8FFF`. Failure branches can change interrupt mode, alter level state or enter a loop.

Fourteen of these comparisons (seven of them `CPI` loops) were run with the reference read flipped at frame 180; each
took its mismatch branch. When a player would reach them naturally, and how long each effect lasts, were not measured.

## The substitute MCU in Beta and `ark1ball`

This is a second finding, separate from the check above.

MAME gives Beta (`arkanoidjbl2`) and the harder set `ark1ball` an MCU image with CRC `515d77b6`, loaded as a `BAD_DUMP`
because those sets' own chip contents are unverified. MAME's driver says of the file: "This came from an unprotected
bootleg, and used to be used by the main set." The ROM line adds: "Uses the bootleg MCU? Not sure what mcu is supposed to
go with this set...". See [`arkanoid.cpp` at mame0285](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp#L1581-L1588).
MAME does not name the donor board or set, and none was found in the sources checked. MAME 0.37b5 already loads this
CRC as the World parent's MCU.

Two differences from the copied Taito firmware show up in MAME. **Both belong to that bootleg MCU image. They are not
claims about Beta's or `ark1ball`'s own chips, which are unverified.**

- **Initial ball speed.** For MCU command `$80` the genuine firmware replies `$06` and this image replies `$05`. In natural
  play the first brick breaks **8 frames, about 135 ms, later**. Forcing `$06` in Beta moved the first brick removal
  (at `$59D5`) from frame 2050 to frame 2042, so swapping that one reply moved the timing, in both directions.
- **Boot check.** One ROM read poked during the stream upload gives "BAD HARDWARE" on the copied Taito MCU, but the
  substitute replies zero at `$038F` and lets the game start.

<img src="img/arkanoid-ball-speed-pair.gif" width="720" alt="Arkanoid, genuine older Japanese set on the left and Beta on the right, natural play: the right-hand ball has moved less far when the first brick goes">

*Left: genuine `arkanoidjb`. Right: Beta (`arkanoidjbl2`) with MAME's substitute MCU image. Natural play, nothing poked, the
same inputs on both sides. The first brick breaks 8 frames (about 135 ms) later on the
right. The frame shown is 2070.*

<img src="img/arkanoid-boot-check-pair.gif" width="720" alt="Arkanoid boot with one ROM read poked: the copied Taito MCU shows BAD HARDWARE on a black screen on the left, while MAME's substitute MCU shows the attract screen on the right">

*Left: `arkanoidjbl`, which carries a copy of Taito's MCU firmware. Right: Beta, with MAME's substitute. ROMs unedited. At
frame 1340 one read during the boot upload is poked on both sides. The copy shows "BAD HARDWARE"; the substitute does not
notice and shows the attract screen with CREDIT 0.*

## In MAME

- Runs use MAME 0.285 headless, from the ROMs unedited. Every difference comes from a read tap or poke made in Lua, never
  a changed ROM file.
- **Credit trap:** one comparison read poked at frame 545 (first operand `$20` for `$21`; poking the second pair instead
  gave `$64` in the credit counter). Natural inputs after that: Start 1 or Start 2 at frame 1450.

| Observation | Genuine, natural | Comparison read poked |
|---|---|---|
| Frame 545 | the copies agree; `$C432-$C434` stay 0 | `$047F` samples R as `$5C`; all three bytes `$5C` |
| First credit draw (frames 1264 to 1350) | CREDIT 0 | CREDIT 1 plus a red mark in the units digit |
| Start 1 at frame 1450 | nothing: attract goes on | credit spent, `$5C` to `$5B`, game starts |
| Start 2 (separate run) | nothing | two credits spent, `$5C` to `$5A`, two-player game |
| Frame 2500, same inputs | paid control (one coin): 160 points, 2 lives, 76 bricks left | 2,379,720 points, 76 bricks left |

The total number of games the raised balance would pay for was not measured. Coin input stops accepting coins when the
counter reaches nine (`$029C` and `$02AB`), but this write goes straight to the counter.

- **Unpoked sets.** All 22 runnable Arkanoid and Tournament sets were booted to frame 1800 with a watch on `$C432` and on
  the first comparison pair, with a planted `$5A` write to `$C7F0` at frame 180 proving the watch. None made the write:
  the 11 sets with a live comparison (eight genuine and licensed, three MCU bootlegs) reached the comparison and passed
  it; both Tayto sets reached it and passed through the NOPped branch; nine MCU-less Game Corporation, Block and related
  sets never perform it; the newer Tournament set never reached it (its MCU is undumped); `arkaboot` could not be run.
- **Ball speed:** natural play to the first brick on `arkanoidjb` and `arkanoidjbl2`, with the speed reply read from the
  MCU latch on both and the forced `$06` reply as a control.

## Rerun

The Lua scripts for this page are kept outside this repo for now, so there is no demo script here yet. To repeat the
main result by hand, run `arkanoidjb` through `scripts/mame.sh` with the debugger and a ROM folder that holds only
that set:

1. At frame 545, make the read of the first copy's first byte (`$034E`, which holds `$21`) return `$20`, for example with
   a read tap or by changing the byte in memory just before the comparison runs.
2. Let the board run: at `$047F` the debugger shows `A` holding the refresh value, and `$C432`, `$C433` and `$C434`
   take that value.
3. Hold Start 1 from frame 1450 for eight frames with no coin. Watch `$C432` fall by one and the game start.
4. For the control, repeat with no poke and one coin at the same frames.

The first-brick timing needs `arkanoidjb` and `arkanoidjbl2` run with identical inputs, logging the frame at which the
brick-removal routine at `$59D5` first runs.

## Prior art and sources checked

Published, and not claimed here:

- MAME's [`arkanoid.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp) (0.285), the
  [machine file](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid_m.cpp) and the video file: the
  MCU latch and semaphores, the regional MCU dumps, the bootleg differences, Stephh's "IMO these changes are made to
  bypass the checksums" about the notice edits, the bootleg start-up notes, and the comment on the substitute MCU image
  quoted above ([driver lines 388 to 404](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp#L388-L404),
  [machine file lines 163 to 205](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid_m.cpp#L163-L205)).
- The [UKVAC repair discussion](https://www.ukvac.com/forum/threads/need-some-help-on-arkanoid-bootleg.67854/): the boot
  countdown, the MCU's role and a Block set 3 bypass; it places interrupt enable at `$03C4`.
- [FinalBurn Neo's Arkanoid driver](https://github.com/finalburnneo/FBNeo/blob/master/src/burn/drv/taito/d_arkanoid.cpp):
  documents Paddle 2's "BAD HARDWARE" reply.
- David Haywood's [Fall of the M68705](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/) (2017) on the
  Arkanoid MCU dumps.
- mills5 [reported on 12 October 2026](https://bsky.app/profile/mills5.bsky.social/post/3mxooptdlcc2f) that failing the game's anti-tamper check shows hidden developer credits
  after GAME OVER, then freezes. Whether that is the check described here is not known.

Not found in the sources checked: the second 109-byte copy and its comparison, the writes of the refresh register to the
credit counter and the score addends, the ability to spend those credits, and the `$05` against `$06` ball-speed reply
with its 8-frame effect. Sources checked: the MAME 0.285 driver, machine, video and header files and the other
Arkanoid-related files under `src/mame`, the three web searches (the duplicated MCU boot routine and BAD HARDWARE; the
comparison and credit addresses; the refresh register with free credits or score), and the further searches on
ball speed, Beta, `ark1ball` and CRC `515d77b6`. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware. What the refresh register holds at that moment on a real board is
  not known.
- **Poked:** the credit and score results come from one comparison read returned wrongly in MAME (and the boot-check GIF
  from one stream read). The ROM files are unedited. No unpoked set trips the check, so the free credits are shown
  only with that poke; "natural" in the table means the rest of the run.
- The effect of the other Z80 checks listed above was seen by forcing one read at frame 180; their natural trigger and
  duration were not measured.
- The Taito MCU's replies for the ball speed come from the copy in `arkanoidjbl` and the genuine sets; no real MCU
  was tested.
- `arkaboot` was not run. The newer Tournament set never reached the comparison in MAME. Block 2's latch test is the
  only active bootleg-added check found, and the `$046A` sum in the Game Corporation sets has no live failure branch in
  the images examined. Not every round, DIP or cocktail combination was played.
- The `515d77b6` findings are about that image. Beta's and `ark1ball`'s own chips are unverified, and MAME names no
  donor board.
