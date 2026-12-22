# Elevator Action (Taito, 1983) – a protection chip that supplies the game's own code, and a bootleg that stores it

[Back to the README](../README.md)

MAME sets `elevator` and `elevatora` (the same program and graphics; `elevatora` is the 5-board version) and the bootleg
`elevatorb`. A Z80 main CPU, a Z80 for sound and a 68705 microcontroller (MCU) on the genuine boards; the bootleg has
no MCU. Addresses are main-CPU addresses in `elevator` unless marked "MCU". MAME 0.285, ROMs from 0.277 sets. Times
are worked out from frame counts at 59.185 frames a second, the rate MAME runs this board at.

## In short

**Already published.** The MCU's program is dumped and in MAME; [David Haywood's 2017 MCU work](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/)
lists Elevator Action among the games whose new dumps "helped confirm the MCUs MAME is already using". MAME's driver
documents the Z80 side of the MCU link and calls the bootleg's extra ROM a "protection crack". MAME Testers
[07399](https://mametesters.org/view.php?id=7399) documents the watchdog reset seen at start-up on MAME's 68705 Taito
sets, and its cause, a Z80 and MCU deadlock (AJR, 2019).

**What this adds**, read in the code and run in MAME:

- The MCU **supplies Z80 program code**: three short pieces that the game copies to RAM and runs during play. It also
  answers a power-on check and expects a coded [heartbeat](../README.md#terms-used) every frame.
- The Z80 sums its own ROM three ways. A failed power-on sum stops the game on "BAD ROM 0000H-7FFFH". A failed
  [running sum](../README.md#terms-used), **6 min 55 s after switch-on**, sends the MCU a bad command on purpose, and
  from then on the MCU writes an **"8" at the bottom of the screen every frame**.
- The MCU also has a routine that damages RAM and video at random. In MAME it never fired: its random number settles
  into a short cycle that allows it to fire at only 2 of 256 key values, and neither appeared in MAME; a real board's
  timing could differ.
- The bootleg, `elevatorb`, has no MCU. It stores the MCU's code in an extra ROM, reads it the same way, and switches
  every check off. In MAME it plays exactly like the original. One side effect: its running sum never restarts, and
  when the sum's walk through memory lands in the game's character-RAM copy, **the picture is garbled** until the next
  copy. That was **seen once in natural play in MAME**, 2.4 hours in, with nothing poked, and reproduced on replay:
  about 22 seconds of damage, the player and the enemy agents visibly garbled for about 9 seconds of it.

<img src="img/elevatorb-natural-garble-pair.gif" width="720" alt="The bootleg Elevator Action in play, two copies side by side: on the left the player and the enemy agents are drawn as broken, scrambled shapes; on the right, the same moment with the graphics repaired, they look normal">

*Left: the natural run in MAME (`elevatorb`, nothing poked, ROMs unedited, seed 1796013157), frames 513,850-514,150,
about 2.4 hours after switch-on. Right: the same replay, repaired by poke for comparison (the 3,219 wrongly copied
character-RAM bytes rewritten from the graphics ROM at the hit). The next copy, 22 seconds after the hit, cleared it.
Made with `taito/demo_elevator.sh`.*

<img src="img/elevator-runsum-pair.gif" width="720" alt="Elevator Action in play, genuine on the left and two ROM bytes changed on the right: 6 minutes 55 seconds after switch-on a digit 8 appears at the bottom of the right-hand screen and stays">

*Left: genuine `elevator`. Right: two ROM bytes changed (one in an error message, one in unread filler, so that the
power-on sum still adds up). Same inputs, play natural, nothing poked. At boot frame 24,578 the right-hand board's
running sum fails, the Z80 sends the MCU a bad command, and the MCU writes the tile "8" to the screen from then on.
Nothing else changes. Boot frames 24,530-24,680, every third frame. Made with `taito/demo_elevator.sh`.*

## The protection chip

**The link.** The Z80 writes a byte to the MCU at `$8800` and reads the MCU's byte there; `$8801` bit 0 says the MCU
has taken the last byte, bit 1 that it has one waiting. The MCU can also take the Z80's bus and read or write any Z80
address. (The link is in MAME's driver; what follows is from the code.)

**Power-on handshake.** At reset the MCU runs a checksum over its own ROM, waits for the Z80's first byte and answers
with the result. The Z80 (`$779F`) sends its byte and checks the answer at `$33C6`: a wrong answer stops the game on
"BAD HW". A non-zero first byte puts the MCU in game mode; a zero byte would enter a diagnostic mode (echo and
Z80-memory commands) that this Z80 program never uses (not found in the code checked).

**Game-mode protocol.** Every byte is keyed: the Z80 sends `command - key` and the MCU adds its key back. After every
command other than a heartbeat, and after every reply, both sides update the key the same way (Z80 `rst $10`).

| What the MCU decodes | What it does | What the Z80 uses it for |
|---|---|---|
| bits 7 and 0 set | **heartbeat**: clears its "tick pending" flag; key not updated | every frame, from the IRQ handler (`$1266`-`$1274`) |
| `$40`-`$4A` | **select a table row** | before reading code or the check pattern |
| `$00`-`$1F` | **read a table byte**, sent back keyed | `rst $28` |
| `$33` | **MCU reset** | the tilt routine (`$7135`), which also restarts the Z80 |
| `command & $A5 = $84` | nothing | decoy traffic (`rst $08`) |
| anything else | **error**: sets the "bad command" flag (MCU RAM `$20` bit 5) | sent on purpose by a Z80 trap (below) |

The MCU's timer interrupt (about 23 times a second) sets "tick pending" and, if it was still set (no heartbeat since
the last tick), sets the "missed heartbeat" flag (bit 3). Apart from the first frames after power-on, before the
first heartbeat, neither flag was set in 3,000 frames of attract mode and play or in an 11,000-frame scripted game.

**The table: Z80 code from the MCU.** The MCU holds a table of 11 overlapping 32-byte rows. Rows 0, 3 and 6 are **Z80
machine code**; row 9 is a check pattern.

- Row 0 is copied one byte per call (`$0F19`, from the IRQ path) to RAM `$805B` upwards, and the game then calls
  `$805B` from three places (`$0DC3`, `$0DD8`, `$0DED`).
- Rows 6 and 3 are copied one byte per frame (`$73CF`) to RAM `$85C7`-`$8606`, and the object handlers jump into them
  (`jp $85CF`, `jp $85EF`). So **play runs code the MCU supplies**: without the right bytes the game runs garbage.
- Row 9 is compared, one byte per frame, with a copy in the Z80 ROM (`$7400`, called from the attract loop). A mismatch
  crashes the game on purpose (it pops the stack and jumps).

In MAME the RAM copies in the original equal the MCU's table (rows 6 and 3 complete by boot frame 600; row 0 by about
frame 1,230 of a game).

| MCU job | Needed for normal play? |
|---|---|
| Handshake answer | yes: otherwise "BAD HW" at power-on |
| Table rows 0, 3, 6 (Z80 code) | yes: the game calls and jumps into them |
| Row 9 check pattern | yes: wrong bytes crash the game |
| Heartbeat | no visible effect while it is kept; missing it arms the MCU's sabotage |
| Reset command | tilt only |
| Sabotage | never, in an honest game |
| Diagnostic mode | not used by this program |

## The Z80's own checks

1. **Power-on ROM sum** (`$34AC`): `$0000`-`$7FFF` must add up to 0, else "BAD ROM 0000H-7FFFH" and a hang.
2. **MCU answer** (`$33C6`): else "BAD HW" and a hang.
3. **Running sum** (IRQ routine `$6500`): one byte per frame of `$0000`-`$5FFF`, so a pass takes 24,576 frames (6 min
   55 s). When the pointer (`$85C1`) reaches `$6000` it resets and the total is compared with a stored value. A
   mismatch sends the MCU a bad command on purpose (it decodes as `$24`, a command in no valid class).
4. **Penalty sum** (`$4C1B`, 16 bytes per call, only during play) over `$0000`-`$7FF5`. A mismatch writes `$44` to the
   flag `$82F5`, read only at `$0C47`.
5. **Row 9 compare** (`$7400`), above.

A sixth routine, at `$7603`, sums five bytes of RAM and, unless they match, sends a byte that usually decodes as an
error command; its context was not followed.

## What a failed check does

**One changed byte is not enough.** The power-on sum covers all of `$0000`-`$7FFF`, so any single changed byte stops the
game at once. Every other trap here needs **two** changed bytes: one in the range of the sum being tested, and one that
brings the power-on total back to 0. A model of the three sums from the code (it gives the genuine values exactly)
found pairs that trip one running sum and leave the other alone. The second byte goes in error-screen text or in
`$7A63`-`$7FF3`, which no code read or ran in a 12,000-frame game (opcode fetches included).

| Demo | Bytes changed (address := new value) | Result in MAME |
|---|---|---|
| Running sum | `$34F0` := `$00` (error-screen text), `$7C70` := `$2A` | the "8", below |
| Penalty sum | `$7F50` := `$00`, `$7F51` := `$7E` | flag set at frame 113,294; effect not reached |
| Power-on sum | `$7F50` := `$00` only | "BAD ROM 0000H-7FFFH", game stopped |
| MCU answer | `$77B3` := `$18` (the compare), `$7F51` := `$BE` | "BAD HW", game stopped |
| No heartbeat | `$1274`-`$1276` (`call $77CF`) := three `nop`s, `$7F51` := `$D2` | see below |

**The running sum and the "8".** In the edited run the sum's pass completes at boot frame 24,578 (6 min 55 s after the
boot reset) with the wrong total. The Z80 sends the bad command, and the MCU's "bad command" flag sets and stays set
(only an MCU reset clears it). From then on, at every heartbeat, every frame, the MCU writes `$18` to Z80 `$C790`, the
bottom text row: a **digit "8"** under the building, between the lives and "CREDIT-0". The value is `$10` plus its
flags shifted right twice: "8" for a bad command, "2" for a missed heartbeat, "A" for both (MCU code at `$11C`-`$13C`;
the digits are tiles `$10`-`$19`). 15,292 writes in 15,292 frames, in play and in attract mode alike; the game itself
plays on. Interpretation: the "8" reads like a fault code for whoever services the board, not a punishment for the
player; the alternative, a marker that only the maker would know to look for, fits too.

**The random sabotage did not happen.** The MCU's main loop (MCU `$180`-`$1D7`), once a flag is set, is written to pick
one of: bump a byte of the bottom text rows, corrupt its own reply mask or key (breaking every later command), write a
counter into a run of Z80 work RAM or video registers, or hold the Z80's bus (slowing the game). A mask it decrements
each time would make it strike more often as time goes on. In MAME none of that happened: no MCU write anywhere but
`$C790` in 30,584 armed frames (two runs). Why, from a model of the loop: its "random" byte is mostly doubled each
pass, so it settles within 38 passes (about 2 ms) into a short cycle of six values. An action needs that byte and the
key to meet two conditions together, and with heartbeats arriving every frame, a settled loop can fire only at 2 of the
256 possible key values. A key census of 60,000 frames (30,000 of play, 30,000 of attract) saw 59 and 76 distinct keys
and **never either of those two**. Interpretation: the random sabotage is close to dead code in practice, because the
generator collapses; the alternative, that Taito meant it to fire rarely, can't be told from the code. A real board's
timing could differ from MAME's.

**The penalty sum.** It advances only during play (about 960 bytes a minute in the scripted games). In one continuous
natural run it finished at frame 113,294, about 32 minutes after power-on, and set the flag; nothing is reported to the
MCU. The flag's only reader is in a sprite-sequence routine (`$0BE1`): with the flag set, the sequence uses a different
frame set and moves 4 pixels a step (`$0C81`). With the flag poked to `$44` (the value the trap writes), its reader
never ran in 12,000 frames of play or 20,000 of attract: the scene that uses it was not reached. So its effect is read
in the code only, and there is no GIF.

**No heartbeat.** With the heartbeat call removed, MAME's start-up deadlock (MAME Testers 07399) is no longer cleared:
the screen stays frozen until the running sum (also changed by this edit) fails at boot frame 24,578. Its bad command
lets the watchdog reset the board, and the game then runs with no heartbeat. The "missed heartbeat" flag sets, and in
the 5,300 frames that followed the MCU wrote nothing (the digit is written only on a heartbeat; no random action, as
the model predicts). The frozen start is a MAME artefact, so this case has no GIF.

<img src="img/elevator-poweron-checks.png" width="720" alt="Three Elevator Action screens at boot frame 420: the genuine title screen; with one ROM byte changed, BAD ROM 0000H-7FFFH; with the MCU answer check changed, BAD HW">

*Boot frame 420 of each. Left: genuine `elevator`. Middle: `$7F50` changed, so the power-on ROM sum fails. Right: the
compare with the MCU's answer changed (`$77B3` := `$18`, with `$7F51` keeping the power-on sum), which stands for a
wrong answer from the MCU. Both edited boards stop there. Made with `taito/demo_elevator.sh`.*

## The bootleg

`elevatorb` **stores the MCU's answers in Z80 code**. It neither copies the MCU nor ignores the code the MCU supplies:
an added 4 KB ROM, banked in at `$7000`, holds the 38 + 64 table bytes the game reads (rows 0, and 6 with 3), and two
5-byte hooks fetch them, indexed by the game's own counters. Every check that would notice the missing MCU or the
changed ROM is patched out: 64 bytes in 9 places. MAME runs it on its no-MCU machine, where `$8800` reads 0 and `$8801`
reads `$FF`, so the Z80 still sends every heartbeat and command, and nothing answers.

| MCU job or Z80 check | What the bootleg does | In MAME |
|---|---|---|
| Handshake answer | the jump to "BAD HW" at `$33C6` is `nop`ped | boots straight to attract |
| Row 0 to `$805B` | `$0F25` calls a hook that reads the stored row from the added ROM | RAM `$805B`-`$8080` identical to the original's |
| Rows 6 and 3 to `$85C7` | `$73EC` jumps to a hook that reads the stored rows | RAM `$85C7`-`$8606` identical at boot frame 600 |
| Row 9 check pattern | the result is ignored (`$7427`) | attract loop runs normally |
| Heartbeat, reset, error commands | still sent, nothing answers | none |
| Sabotage | can't happen (no MCU) | none |
| Power-on ROM sum | forced to pass (`$34BB`) | needed: the bootleg's ROM doesn't add up to 0 |
| Running sum | `$6514` `jp nz` made `jp`: the reset and the compare are never reached | see "The side effect" |
| Penalty sum | the flag test at `$0C43` is `nop`ped | play identical |

The hooks are stored over the text of the two error screens, which can no longer be shown. In the graphics ROM, 128
bytes at `$7F00`-`$7F7F` are changed too; the Z80 never read them in a boot-to-game-over run (Interpretation: filler, or
a fix for a graphics ROM test that was not run).

**It plays the same.** Inputs identical, timed from each machine's last reset:

| Test | Original against bootleg |
|---|---|
| Credits, 13 scenarios (1, 5, 12 and 30 coins, fast coins, coins 2 and 3, Coin A 2C/1C and 9C/1C, Coin B 1C/3C, free play, and more) | identical in all 13 |
| A scripted game of 11,000 frames | the same game states, credits and game over, at the same boot frames |
| Screens during play, boot frames 2,990-3,010 | pixel-identical |
| High score (score poked to 123,456, game end natural) | the same high score; there is no name entry |
| Start-up | the original takes one watchdog reset at frame 131 (MAME Testers 07399); the bootleg doesn't (a MAME artefact, not hardware) |

What it loses is protection only: the MCU's sabotage, the Z80's sum checks, the error screens, and the MCU reset on
tilt (the Z80 still restarts itself).

### The side effect: a garbled picture

With the running sum's reset never reached, its pointer at `$85C1` never restarts. The IRQ routine reads one byte per
frame on through RAM and I/O, all 64 KB, a lap every 65,536 frames (18.5 min); the genuine pointer wraps at `$6000`
(about every 6.9 min). The bootleg's pointer first reaches `$D400` at boot frame 54,273, about 15 minutes after
switch-on. Its reads of `$D400`-`$D4FF` include 64 mirrors of **EXRHR** (`$D404`-`$D407`, `$D414`-`$D417` and so on),
the port through which the Z80 reads graphics ROM, and **each read advances the graphics-ROM pointer** (MAME's
`gfxrom_r` and the driver's memory map).

The game fills its 12 KB of character RAM (the tile and sprite patterns) by setting that pointer and reading EXRHR 12,288
times (`$265C`-`$2673` or `$2676`-`$268A`), with interrupts on, over 8 or 9 frames. A sum read in those frames skips a
graphics byte, so every later byte of that copy lands one place out.

**Shown first with a poke.** In attract mode, with the pointer poked to `$D404` (labelled "pointer poked") at boot frame
1,034, when a copy starts: the sum read three EXRHR mirrors during the copy, and character RAM came out with **5,801 of
12,288 bytes wrong** (the same copy unpoked: 0 wrong). Text, walls and floors were drawn from shifted patterns until
the next copy, 24 seconds later, put character RAM right. A 58,000-frame (16.3-minute) natural run had its window of
EXRHR reads (frames 54,273-54,528) miss every copy.

**Then seen naturally.** A long run, nothing poked and the ROMs unedited, alternated attract spells of random length
with short games by a random-input bot, and compared every character-RAM copy with the graphics ROM when it ended:

| | |
|---|---|
| Seed | 1796013157 |
| Hit | frame 513,082, about 2.4 hours (8,669 s) of emulated time, in the sum pointer's eighth lap |
| Cause in the log | the sum read EXRHR at `$D434`-`$D437` on frames 513,077-513,080, during copy 433 |
| Bytes wrong | 3,219 of 12,288 (copy 433, from graphics ROM `$0000`); the 432 earlier copies were all correct |
| Damaged patterns | 271 of 512 characters and 72 of 128 sprite patterns held a wrong byte |
| Repaired | by the next copy, 434, frames 514,398-514,409: 0 bytes wrong, 1,327 frames (22.4 s) after the hit |

Replayed from the seed three times: every replay hit on frame 513,082 with 3,219 bytes wrong, and earlier events fell
on the same frames as in the original run. Counted each frame from the hit (tiles in enabled layers inside the visible
area after scroll; whether another layer covers them was not checked):

| | Frames | Peak |
|---|---|---|
| Tiles drawn from a damaged character | 3 to 7 tiles on 1,314 frames (513,083-514,396, 22.2 s) | 7, frame 513,189 |
| Sprites drawn from a damaged pattern, 1 or more | 1,108 frames (513,289-514,396, 18.7 s) | 13, frame 514,086 |
| Sprites drawn from a damaged pattern, 4 or more | 551 frames (513,846-514,396, 9.3 s) | |
| After the repairing copy | 0 tiles, 0 sprites, 0 wrong bytes | |

Seen in the snapshots (a reading of the pictures, not a count): the tile damage is small, a mark at the top of the lift
shaft; from about frame 513,862 to 514,390 (about 9 s) the player and the enemy agents are visibly garbled, which
matches the frames with 4 or more damaged sprites. How often this happens is not measured: one natural hit, in about 8
laps of the sum pointer, in one run.

## In MAME

| Point | Strength |
|---|---|
| MCU code table, protocol, handshake | read in the code; RAM copies checked in MAME |
| "BAD ROM" and "BAD HW" stops | ran in MAME (edited ROM) |
| Running sum trips at 6 min 55 s, MCU writes "8" every frame | ran in MAME (two bytes changed, play natural) |
| Random sabotage almost never fires | read in the code, modelled, and 30,584 armed frames in MAME without a hit; key census of 60,000 frames (30,000 play, 30,000 attract) never saw either firing key |
| Penalty sum trips at about 32 min | ran in MAME (two bytes changed, play natural) |
| What the penalty flag changes | read in the code only |
| Bootleg plays the same | ran in MAME (credits, lockstep play, screens) |
| Bootleg garbled picture | ran in MAME with the pointer poked, and seen once in natural play in MAME (one run, reproduced on replay) |

Method: every edited ROM is a copy built from your own `elevator.zip` and alone on the ROM path, and every run logs the
CRC of each 4 KB of program MAME actually loaded. MAME runs the start-up script again after a soft reset, in the same
Lua state, so the scripts guard against running twice and time their inputs from the last reset.

## Rerun

```bash
taito/demo_elevator.sh ~/roms trap     # the "8" pair and the power-on stills (about a minute)
taito/demo_elevator.sh ~/roms replay   # the natural garble, replayed from its seed (about 30 minutes)
```

The script checks your sets with `mame -verifyroms` first: it holds addresses and new byte values only, no ROM bytes,
so it relies on the set being the one used here. The trap runs print the lines quoted above:

```text
[lua] [f024708] Z80 sends a BAD COMMAND: MCU decodes $24 (PC 77DC)
[lua] [f024708] MCU WRITES Z80 $C790 := 18 (bottom text row; write #1)
[lua] [f024709] running sum: pass complete at boot frame 24578
[lua] [f024709] MCU flags (bit 3 missed heartbeat, bit 5 bad command) = 20 at boot frame 24578
```

The replay prints the hit, the damaged patterns, the repairing copy and the counts:

```text
[lua] [f513082] CORRUPTION: copy 433 from graphics ROM $0000 ended at frame 513082, 3219 of 12,288 bytes differ; sum reads during copies 4
[lua] [f514409] NEXT COPY 434 (graphics ROM $0000): frames 514398-514409, 0 bytes differ: REPAIRING COPY
```

The replay depends on MAME's exact timing: it was made with MAME 0.285 and 0.277 ROM sets, and another version may
not reach the same frame.

## Prior art and sources checked

Published, and not claimed here:

- David Haywood, ["Fall of the M68705"](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/) (2017): the
  dumping work that confirmed MAME's Elevator Action MCU. His note that bootleggers "failed to understand the
  protection properly", losing features, is about Tokio, not this game.
- MAME's [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp) driver and its
  companion files (0.285): the Z80 side of the MCU link (`$8800`, `$8801`), the MCU's access to the Z80 bus, the MCU
  dump (the same in `elevator` and `elevatora`), and `elevatorb` as a bootleg "with protection patched out" whose extra
  ROM is a "protection crack".
- [MAME Testers 07399](https://mametesters.org/view.php?id=7399) (2019): the watchdog reset shortly after start-up on
  MAME's 68705 Taito sets; AJR gives the cause, a deadlock between the Z80 and the MCU each trying to send. The
  reporter says the board does not do it.

Not found in the sources checked: the MCU's command protocol, its table of Z80 code, its sabotage routine and why it
does not fire, the Z80's sum checks and the "8", what exactly the bootleg's extra ROM contains, and the bootleg's
garbled picture. Sources checked: Haywood's post, the MAME driver and its comments, MAME Testers, and search summaries
of Arcade Museum (KLOV) forum threads on Elevator Action's components and ROM map, a misterfpga.org thread on 68705
MCUs, and a MAMEWorld news thread on MCU dumps (those summaries say the bootleg runs without the MCU board and patches
the program, with no details). The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The trap demos change two ROM bytes (one for "BAD ROM") of a genuine set, in a copy built from your own ROMs; play is
  natural and nothing is poked. The penalty sum was seen to fire, but the scene its flag changes was not reached, so
  its effect is read in the code only.
- The random sabotage's failure to fire rests on MAME's timing of the MCU against the Z80; a real board could differ.
- The bootleg's garbled picture was first shown with the sum pointer poked (labelled), then seen once in natural play
  in one MAME run of 2.4 hours (seed logged, reproduced on replay); how often it happens is not measured. Its
  comparison side is repaired by poke at the hit and labelled so.
- `elevator` takes one watchdog reset at start-up in MAME (MAME Testers 07399); inputs are timed from the last reset.
- Other bootleg variants are not dumped in MAME. `elevatora` was not run separately: its program and graphics are the
  same as `elevator`'s.
