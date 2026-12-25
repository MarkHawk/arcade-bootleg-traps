# Tiger Heli (Toaplan / Taito, 1985) – three 68705 checks, and a bootleg that added a copy check of its own

[Back to the README](../README.md)

MAME sets `tigerh` (the parent, a different build with the same protocol at the same addresses), `tigerhj` (Japan, the
base the bootlegs are compared with) and the bootlegs `tigerhb1`, `tigerhb2`, `tigerhb3` and `tigerhb4`. Two Z80s
(game and sound) and, on genuine boards, a 68705 [MCU](../README.md#terms-used). Addresses are main-CPU addresses in `tigerhj`
unless marked "MCU", written with a `$` prefix. MAME 0.285, ROMs from 0.277 merged sets. Frame numbers count from reset.

## In short

**Already published.** MAME's `slapfght.cpp` driver describes the bootlegs' patches and says of `tigerhb1` that its MCU code
"seems patched" and "doesn't work correctly", with the comment "I can't tell if a specific MCU is required". The MAME 0.126u1
notes say, in a search summary of the page, that a developer added MCU simulation for `tigerhb1` that "only had to return
the correct value for the hardware test". That is the `$83` answer MAME's stub gives. Neither describes the check below.

**What this adds**, read in the code and run in MAME:

- The Z80 talks to the 68705 in **three places**: a power-on test, a random check that arms a delayed sound-CPU reset, and a
  data round trip that, if answered wrongly, stops the "1UP" label blinking. **Every bootleg deals with all three.**
- The four bootlegs do it differently: `tigerhb2` stubs the routines, `tigerhb3` changes one `ret z` to `ret`, `tigerhb4`
  carries a replacement 68705 that MAME does not hook up (MAME marks it not working), and `tigerhb1` drops the MCU exchange
  entirely.
- **The headline:** `tigerhb1`'s code contains **its own copy check**. New code at `$0FCF-$0FDF` counts failures in `$C1EA`
  and, on the 16th miss, calls Taito's own RAM-error screen at `$A7A0`, which prints "RAM CHECK C1EA". In MAME the device it
  tests does not exist, so the set stops at the 16th check. **Whether the board carries the device it tests is not known**;
  the device's behaviour here is inferred from the code.

<img src="img/tigerhb1-device-tap-pair.gif" width="720" alt="Tiger Heli bootleg tigerhb1, two copies: on the left, with an inferred device model, the game goes on with score 7960; on the right, as MAME ships it, the screen is black with the message RAM CHECK C1EA">

*Left: `tigerhb1` with a Lua read tap that models the device the check asks for (inferred from the code, not from a real
board). Right: `tigerhb1` as MAME runs it, with no such device. In MAME, the same scripted play on both sides, with the
lives topped up by script to keep the game alive (nothing else is poked). The right side halts at the 16th failed check
(frame 11,386 in the run that logged it) on "RAM CHECK C1EA"; the left side's check passes every time.*

## The genuine protection

The Z80 talks to the MCU only through the latch at `$E803` and a status port (bit 1: the MCU has taken the byte; bit 2: a
reply is ready). The send and receive routines are at `$10B7-$10EF`, and nothing else touches `$E803`.

| | Where | Sends | Expects | A wrong answer |
|---|---|---|---|---|
| A | `$0249` calls `$109D`, once at power-on | `$73` OR the stale latch byte | `$83` | **Immediate.** Message 11 is drawn and the Z80 spins at `$10B5`. Forced in MAME (reply `$00`): stuck from frame 60 to the end of a 7,200-frame run. |
| B | `$0AD3-$0B09`, at the start of each life | a table byte, header `$B0`, then command 1 | the next byte of a **257-byte table** at `$0F9C-$109C`, indexed by a free-running frame counter | **Delayed.** The compare at `$0AFA` stores `$47` in `$C1DF`. The flag is read at `$2EDB` inside an object handler: `out (00),a` then `out (01),a`, which in MAME's driver is the sound CPU's reset line, asserted then released. `$C1DF` is cleared only at power-on. |
| C | `$0D87-$0D96`, at each game start | 8 bytes, each the sum of table rows selected by 20 bits of `$C204`, `$C22B` and 0, then command `$0E` | three bytes, stored in `$C1E8-$C1EA` and copied back to `$C204` and `$C22B` | **Data, not yes or no.** Forced wrong (each byte XOR 1): `$C204` becomes `$F0` and `$C22B` becomes `$00` for the first game. |

Interpretation: C is a keyed round trip (the Z80 encodes two of its own variables, the MCU decodes them). The MCU never sees
anything it could not have computed from what it was sent, so a bootlegger can replace it with constants, as three did.

**What a wrong answer does in MAME.** A: the game never starts. B: with the reply forced wrong, `$C1DF` was set, but the
consumer was **not reached in natural play** (7,200 frames, and separately 46,800 with lives poked); with the state poked
(`$C1DF` = `$47`, `IX` and `PC` set to enter at `$2EDB`) the two `out` instructions run and the sound CPU is reset, and with
`$C1DF` = 0 they do not. The poke wrecked the main CPU afterwards, so nothing is claimed about the picture. C: the
background and sprites are identical for 7,200 frames; the only visible change is that the **"1UP" label stops blinking**
(it flips every 32 frames, 67 changes in 2,300 frames; with `$C22B` forced to 0 it stays solid, 10 changes), because
`$029F` prints message `$C22B` or `$C22B + 1` on alternate phases.

<img src="img/tigerhj-round-trip-pair.gif" width="720" alt="Tiger Heli, Japanese set, two copies at the same moment: the 1UP label and the play look the same, with the label blinking on the left and solid on the right as the only difference over time">

*Left: `tigerhj` natural. Right: `tigerhj` with the three data-round-trip replies forced wrong (each XOR 1, by a read tap).
In MAME. Same scripted play; the pictures match apart from the 1UP label, which blinks on the left and stays solid on the
right. Nothing else poked.*

**Other layers that do not use the MCU.** A ROM checksum at `$A816-$A839` runs at every reset (cumulative 8-bit sums of three
16 KB ROMs against bytes at `$A867`) and, on failure, draws a ROM-check message and spins at `$A851`. A RAM test at
`$A786-$A797` writes `$FF` then `$00` over `$C000-$CFFF`. No copyright or text read-back and no second checksum were found.
The MCU's own program (`$0570` reset, 1,345 non-blank bytes) was only skimmed: it sums its own page at `$0656-$066E`; the
protocol above is read from the Z80's side and MAME traces.

## The bootlegs

| Set | A: power-on test | B: random check and flag | C: round trip | Sums and RAM test | Left in place |
|---|---|---|---|---|---|
| `tigerhb1` | kept, but sends a fixed `$73` and wants `and $F0 = $80`; MAME's stub answers `$83` | `$0AF6` calls a new routine at `$0F9C` that returns the expected byte whatever happens, so `$C1DF` is never set | skipped: `$0D93` jumps to `$05B6`; replies ignored | sums balanced (they match); RAM test intact | **its own device check**; the genuine consumer |
| `tigerhb2` | send and receive routines are `ret` (the "stub") | compare inverted; consumer NOPped (`$2EE7`) | constants `F1 01 00` | sums fail, branch NOPped; RAM test NOPped | nothing |
| `tigerhb3` | `ret z` becomes `ret` (`$10AA`), polls removed | compare made unconditional so `$C1DF` stays 0; consumer intact | constants | sums match; RAM test intact | the consumer, which cannot be reached (the flag is never set) |
| `tigerhb4` | kept, shifted one byte, wants `$73`; carries its own 68705P5S | compare inverted, consumer NOPped (as set 2) | constants (as set 2) | as set 2 | the handshake with its own MCU |

**`tigerhb4` in MAME.** MAME's status for it is "not working" with "MCU not hooked up": the machine adds the MCU with ports that
return `$FF`. In MAME the Z80 loops at `$10D7-$10DB` from the first frames and the game never starts. The dumped MCU code is
coherent (203 non-blank bytes, vectors at `$0100` and `$0120`): at reset it puts `$73` in its latch, and it answers a received
`$73` with `$83` and echoes anything else; the Z80 wants `$73`. Read statically the two do not agree, and an experiment that
ran the set on MAME's genuine Taito interface got no reply at all, so the wiring cannot be run there. **Not resolved** without
emulating its board.

**`tigerhb3`'s lives routine.** Both life increments now call a routine that adds a life only if bit 4 of `$C80A` is set;
MAME's driver says this stops extra lives with the "20k and every 80k" setting. Read in the code only. Interpretation: a
side effect of squeezing new code into the freed receive routine.

## The bootleg's own check (`tigerhb1`)

The Spanish [Mandinga](mandinga.md) and [Moon Cresta](moon-cresta-bootlegs.md) bootlegs have checks of their own too.

**What the code does.** The routine at `$0F9C` is called from the site-B code. It writes `$77`, `$7F` and `$7C` to `$E803`, with
strobes on I/O ports `$0E` and `$0F` between, and reads back after each. Each read masked with `$F1` must equal **`$71`,
`$71`, `$70`, `$71`**. A plain latch would give `$71`, `$71`, `$71`, `$70`. So bits 4 to 7 read back as written, and bit 0 is
inverted after one group of strobes. A miss **adds 2 to `$C1EA`**, and the routine returns the expected byte anyway, so play
goes on; when bit 5 of `$C1EA` is set (the 16th miss) it calls **`$A7A0`**, the screen genuine code uses for a failed RAM
test, with `HL` = `$C1EA`. That screen prints the address in `HL`, so the failure looks like a RAM error at `$C1EA`.
Interpretation: a deliberate disguise as a RAM fault; not proven.

**New code and borrowed code.**

- `$A7A0-$A7D2` is **Taito's own code**, byte for byte the same in `tigerhj` (where the RAM test jumps to it). `tigerhb1` adds
  one `call nz,$A7A0` at `$0FD7`.
- The counter code at **`$0FCF-$0FDF` is new**: the same bytes in `tigerhj` are table data. `tigerhj` has no reference to
  `$C1EA` as a counter at all (it reaches it only as the third byte of the MCU reply); `tigerhb1` skips that loop, which frees it.
- 77 of the 257-byte table's bytes differ in `tigerhb1`. The table is read only by the site-B code, so when the index lands in
  the overwritten stretch the query is a code byte instead of a table byte. Neither matters: the new routine ends by loading
  the expected byte, so the compare at `$0AFA` always matches.

**What MAME does with it.** MAME's `tigerhb1_prot_r` returns `$83` after a `$73` write and `$00` otherwise, and logs unknown
writes. That cannot satisfy the routine, which never looks at the status port and wants the Z80's own writes echoed with a bit
toggled. In MAME, with lives poked to keep the game alive, scripted play hit the failure path 16 times (at frames 1918, 2350,
2782, 3306, 4068, 4542, 5119, 5592, 6548, 7420, 8318, 8944, 9602, 10078, 10790 and 11386, `$C1EA` rising from `$04` to `$20`),
and `$A7A0` at frame 11,386. After that `$C0D6` stays at `$5B` to frame 30,000: the main loop has stopped. A real player
reaches 16 life starts in about five games. MAME's driver note does not mention this limit.

**What the device would have to do.** Inferred from the routine alone: echo the last byte written, with bit 0 inverted while a
toggle is set, toggled once per pair of strobes on port `$0E`, starting set, except that a `$73` write is answered `$83`. A Lua
read tap that does exactly that (an **inferred model**) makes the routine pass: 16,000 frames, the routine entered 22 times,
0 failures, `$C1EA` unchanged. That shows the routine can be satisfied by that behaviour; it does not show the real board has it.
It needs no firmware, so interpretation: it does not look like an undumped part, but like the bootlegger's own small
circuit or latch design. It could equally be dead or never wired and never tested: the MAME comment calls the code "not working
correctly". The wording used here is: **the bootleg's code contains its own copy check; whether the board carries the device it
tests is not known.**

**The board evidence.** A bootleg-board owner on UKVAC describes empty positions where the latch pair and the 68705 would go
(ROM set not identified). If it is `tigerhb1`'s board, an absent latch pair sits badly
with a device at `$E803` that echoes writes, and the check could be dead code on a board with nothing there. Unresolved: the
thread was not opened for the board's identity, and no photograph or dump of a `tigerhb1` board's `$E803` circuitry was found.

## In MAME

- **A, forced:** reply `$00` from a read tap, no ROM patch: stuck at `$10B6` from frame 60 for 7,200 frames.
- **B, forced:** reply inverted at the first check (frame 1923): `$C1DF` written `$47` at `$0B06`. Neither a 7,200-frame run nor
  a 46,800-frame run with lives poked reached the consumer (breakpoints at `$2ED2`, `$2EDB` and `$2EE7` never hit).
- **C, forced:** natural and forced runs match frame for frame until the first reply; the only difference is the 1UP blink.
- **`tigerhb1`:** the runs in the section above. Un-poked scripted play has one game and two checks, so it does not reach 16.
- **Credit audit:** 17 of 18 sets have the credit counter at `$C803` (Performan `$8803`) with no write that adds credits outside the
  coin code; coins confirmed by hand (0, 1, 1, 2). `tigerhb4` has no counter found, since it never starts in MAME.

## Rerun

The Lua scripts for this page are kept outside the repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh` with the debugger:

1. For A, return `$00` for the read at `$10A8` and watch `PC`.
2. For `tigerhb1`, run the set with the lives byte topped up on each death (labelled as a poke) and breakpoints at `$0FCF` and `$A7A0`.
3. For the device, return the byte last written to `$E803` from reads of it, inverting bit 0 on every second strobe on port `$0E`.

## Prior art and sources checked

Published, and not claimed here:

- MAME's [`slapfght.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/toaplan/slapfght.cpp) driver: the bootleg
  patch notes (patched code at `$0F9C`, NOPs at `$10DA`, `$10DB`, `$10E5` and `$10E6`, unknown ports `$0E` and `$0F`) and the comments that the `tigerhb1` MCU code "seems patched" and "doesn't work correctly". No comment
  says what the code at `$0F9C` checks.
- The [MAME 0.126u1 notes](https://wiki.mamedev.org/index.php/MAME_0.126u1) (MAMEDEV wiki): sets renamed (`tigerh2` became
  `tigerhb1`) and a developer adding the MCU simulation, "not convinced" the bootleg had an MCU.
- [David Haywood, Fall of the M68705](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/) (2017): general, on the
  M68705 dumping. [Games Database](https://www.gamesdatabase.org/mame-rom/tigerh): the MCU dumped in August 2003 and emulated
  that October.
- A [UKVAC thread on the Tiger Heli schematics](https://www.ukvac.com/forum/threads/tiger-heli-schematics-pdf-clear-but-may-be-wrong.28096/)
  (the latch interface) and an [Arcade-Museum thread on original or bootleg boards](https://forums.arcade-museum.com/threads/tiger-heli-original-or-bootleg-pcb.486116/).
  [MAME pull request 15271](https://github.com/mamedev/mame/pull/15271) adds a further Tecfri bootleg after 0.285.

Not found in the sources checked: the 257-byte challenge table, the `$C204` and `$C22B` round trip, the `$C1DF` flag and its
sound-reset consumer, `tigerhb1`'s own device check and its 16-failure halt, and `tigerhb4`'s replacement MCU protocol. Sources
checked: the MAME 0.285 driver and its comments, the pages above, and four web searches. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- **Forced and poked:** the wrong answers for A, B and C were forced by a Lua read tap, and the consumer of B was run with
  state poked; the `tigerhb1` runs poke the lives to keep the game going. The device tap is an inferred model. The 68705's
  own program (genuine and `tigerhb4`) was not reverse engineered.
- The natural trigger for the handler at `$2ED1` was not found; no natural delayed effect of B was seen.
- `tigerhb4` does not start in MAME, so only its code was read. `tigerhb3`'s lives routine was not run.
- Slap Fight's bootlegs are covered on [their own page](taito-slap-fight.md): `slapfighb1` was run, the others are from their code. Get Star's were not investigated beyond their patching style; MAME's notes say `getstarb1` and
  `getstarb2` each add checks of their own, which echo `tigerhb1`'s. Not run.
- The UKVAC board description is second-hand, from a search summary; the thread was not opened for the board's identity.
