# Choplifter (Sega, 1985) – an 8751 that halts the Z80 and checks its ROM, and a bootleg that answers the checks instead of removing them

[Back to the README](../README.md)

MAME sets `choplift` (Sega, with the 8751 microcontroller, chip 315-5151; the parent), `chopliftu` (Sega, no MCU) and the
bootleg `chopliftbl` (no MCU; its PLD dumps are flagged as missing). One Z80 on Sega's System 1 hardware, plain code with no
encryption. Addresses are Z80 addresses unless marked "8751", written with a `$` prefix. MAME 0.285, ROMs from the 0.277
merged set (one zip holds all three). Frame numbers count from reset.

## In short

**Already published.** MAME's `system1.cpp` describes the 8751 as a **bus master**: it halts the Z80 (`BUSRQ`), reads and
writes the Z80's memory and I/O, and its interrupts are wired to the video hardware. The driver also notes a board with an
empty MCU socket. The libretro mame2003-plus
[pull request 2074](https://github.com/libretro/mame2003-plus-libretro/pull/2074) moved the set from a protection hack to
emulating the real 8751 and documents the hookup. The Guru's decap page lists the 315-5151 chip as decapped and read. None of
these describes what the 8751 checks.

**What this adds**, read in the 8751 dump and run in MAME:

- The 8751 does **not** ask the Z80 a question and wait for an answer. It checksums the Z80's whole ROM, then keeps the Z80
  running, supplying the frame interrupt and some RAM tables. The check has **three layers**:
  1. a **sum check**: if the 8751 finds its sum wrong, the Z80 **never starts**;
  2. a **CRC check**: wrong on its own, **one byte of Z80 memory is incremented every 1,513 frames**, at an address taken from
     whatever the 8751's data pointer happened to hold, almost always a dead object field (`$CB1B`), rarely a two-frame change
     to a tile;
  3. a **data check**: the 8751 writes two bytes (`$C088`, `$C089`) that the Z80 reads; if they are wrong the Z80 jumps to an
     address worked out from its refresh register, and eventually crashes.
- Interpretation: the CRC tier would catch a pirate who fixed the sum but not the CRC, but in practice it does almost nothing.
- Sega's own **unprotected build** (relinked, the 8751's work moved into Z80 code) is the contrast.
- The **bootleg** rewrote the 8751's per-frame work as a short Z80 routine at `$0688`, answered the checks instead of removing
  them, skipped the cold-boot ROM test and removed the licence text from the title screen. It has no check of its own.

<img src="img/choplift-wrong-check-pair.gif" width="720" alt="Choplifter, two copies side by side: on the left the genuine game is in play with the helicopter on the ground; on the right, a synthetic set whose protection answers are always wrong has stopped on the Sega title screen">

*Left: genuine `choplift`, the 8751 answering (natural). Right: a **synthetic** set (the genuine Z80 ROM with a stub for the
8255 port chip and no 8751, so the `$C088` and `$C089` bytes are always wrong), labelled in the picture. In MAME. Same
scripted coin and Start, and the warm-start flag forced on both sides to skip the 48-second RAM test. Frames 696 to 936, every
fourth. **The two sides start in different states**: the left is already in play at the start of the window, and the right had
been disturbed by earlier failed checks (at about frames 105 to 110, 405 and 705 to 706 of the run). Only the freeze on the
right, from about frame 708, comes from the wrong answers.*

## The 8751

In MAME the 8751 does several jobs the Z80 code does not do itself. It initialises the 8255 port chip (writes to I/O
`$17`, `$14`, `$15`, `$16`, seen at frame 321, before the Z80 first runs), pulses the Z80's interrupt line each frame, and
writes to Z80 memory every frame:

- `$C088` = `$59` and `$C089` = `$89`;
- a 16-byte table to `$C090-$C09F` (copied from a table in ROM; the bytes are eight 16-bit code pointers tied to the build's layout);
- `$E740`, `$E742`, `$E744` and `$E746` = 1;
- the eight bytes `$CE30-$CE37` copied to `$E7F0-$E7F7`; and about once per game start a 7-byte table to `$C1C9-$C1CF`.

The Z80's only messages to the 8751 are an INT1 pulse at `$000C-$001B` (reached only on a warm start) and its interrupt
acknowledge, which clocks the 8751's T0. No data is sent and no answer is awaited.

### The three layers

| Layer | What it does | A wrong answer, in MAME |
|---|---|---|
| **Sum** | At start, the 8751 checks its own code (8751 `$08-$2FF`), then runs a rotate-xor CRC16 and a byte sum over the Z80's fixed 32 KB and its 64 KB of banked ROM (8751 `$92-$C3`, routine `$1F7`). A bad sum loops with `BUSRQ` held. | **Immediate and permanent**: the Z80 never gets an interrupt, stuck at its first `halt` (`$0057`) for the whole 6,000-frame run |
| **CRC** | The sum right, the CRC wrong. | **Delayed and cumulative**: every 1,512 or 1,513 frames (about 25.2 s) the 8751 increments one Z80 byte; none seen to matter in play (see below) |
| **Data** | The Z80 reads `$C088` at `$006E` (`and $A7`, `dec a`, `jr z`: 59 gives 1) and `$C089` at `$00DB` (`or $76`, `inc a`, `jr z`: 89 gives `$FF`). | **Random and immediate**: `call $016E`, `jp (hl)`, with `HL` built from the refresh register `R`, so the jump lands in the fixed ROM at an address that depends on `R` |

Both wrong (Sega's own ROMs, or the bootleg's `ic90`, run in the genuine machine) gives the same permanent hang as a bad sum.
A separate **Z80-side** layer needs no 8751: on a cold boot (`$EFFE` not "OK") the Z80 tests `$C000-$DFFF`, then runs a ROM
test from RAM that compares three CRC16 words stored in `ic90` for each ROM chip, and shows "BAD IC" and the chip number on a
mismatch. The RAM test takes about 2,900 frames (48 s) in MAME, so most runs here force the warm-start read (poked, and
labelled in each log).

### What the CRC tier does

The timer-1 handler runs every 65,536 machine cycles and acts when its counter `$31` wraps, every 256th overflow, which is
256 times 65,536 over the 8751's clock, 25.2 s or about 1,512.x frames. The byte it increments is at `dph = (low(0x33 x DPL)) | $C0`,
`dpl = high(0x33 x DPL)`, using **whatever `DPL` was left in the data pointer when the interrupt hit**. During the 8751's idle
loop the pointer holds `$C089` (left by the `$C088`/`$C089` writes), so `DPL` = `$89` and `$33 x $89` = `$1B4B` gives
**`$CB1B`**; most of each frame is spent there.

In a 400,000-frame run with a patched 8751 (below): 264 events, 254 at `$CB1B`, 3 at `$CB28`, 2 at `$E11E`, 2 at `$F029` and 3 at
`$FC1D`. The others recur every 105 events (158,848 frames, about 44 minutes) because the timer period is not a multiple of the
frame, so its phase sweeps slowly (inferred; a real board's crystals would shift the pattern). What
those are:

- `$CB1B` and `$CB28` are fields `+$1B` and `+$28` of a 48-byte (`$30`) object slot at `$CB00`, the 17th of the array the Z80
  builds from `$C800`. No instruction names either address, the slot was **never used** in 60,000 natural frames, and the byte
  is cleared at every stage start (`$1A5B`), so it never passed 2 (3 once). Interpretation (inferred): a dead object field.
- `$E11E` is tilemap RAM. A forced hit changed one 8x8 gauge tile in the instrument panel for **two frames** (1504 and 1505),
  then the game redrew it. About two of these per 400,000 frames.
- `$F029` (mixer collision window) is never read by the game in 6,000 frames, and `$FC1D` is a write-only sprite-collision reset;
  a hit there changed nothing seen. Not tested at a frame with a pending sprite collision.
- The byte wraps (an 8-bit increment); a poked `$FF` became `$00`. Nothing reads it.
- In 60,000 frames with the CRC wrong, work RAM, sprites and tilemap never differed from a run with the write suppressed.
  The difference from a natural 8751 is a timing shift from the timer interrupt running at all, which is detectable, but not
  from the byte.

## Sega's own unprotected version

`chopliftu` is a re-assembled ROM (14,733 of about 17,000 instructions identical after masking 16-bit addresses), with the
8751's work moved into the Z80's code. Found by comparing relinked code and by running without an MCU:

- the reset adds the 8255 set-up the 8751 used to do;
- the frame interrupt is kept in the machine configuration (the genuine one removes it for the 8751);
- the `$C088` and `$C089` checks are removed;
- the `$C090` table is read from ROM, and `$E740-$E746` are written once at init;
- the `$CE30-$CE37` copy moves into the Z80's interrupt handler;
- the warm-start `jp z,$000C` becomes `jp z,$0013`, so there is no INT1 pulse;
- the self-test words are recomputed for the new ROMs.

MAME's driver notes a board with an empty 8751 socket, which fits this version. Interpretation: Sega released a build that did not
need the chip, which shows what the chip's work was; whether that build is later or earlier than the protected one was not
established.

## The bootleg

`chopliftbl` differs from `choplift` in `ic90` only (358 bytes in seven regions); `ic91` and `ic92` are identical, and a PAL
(315-5138, said by the driver to drive the MCU interrupt) is replaced.

- **The per-frame work, at `$0688`.** The interrupt handler's first instruction is replaced by `call $0688`, a short Z80
  routine that does what the 8751 does each frame: the 7-byte table to `$C1C9`, the 16-byte table to `$C090` (copied from
  a copy of the ROM table at `$001E`), `59 89` to `$C088` and `$C089`, the `$CE30` copy and `$E740-$E746`.
- **The checks are answered, not removed.** The Z80's `$C088` and `$C089` checks and the INT1 pulse are still there, satisfied
  every frame. A copy with that duty removed makes the tilemap diverge by frame 308.
- **The cold-boot test is skipped.** The `jp $9400` is gone from the reset, so the RAM and ROM tests never run (the bootleg
  fails the genuine ROM test), and an 8255 initialisation write is added.
- **The licence text is removed.** The three title-screen print calls and their strings ("LICENSED FROM", "COPYRIGHT BY",
  "REPROGRAMMED BY", then the logo rows) were skipped and overwritten with the routine at `$0688`.
- **A 255-byte block at `$7F00` is erased.** In the genuine set nothing references it, and it looks like filler. Interpretation
  (not tested): it makes the 8751's CRC and sum come out at their constants.
- **No check of its own.** The only new code is the reset stub and the `$0688` routine, read in full. No new I/O reads,
  no counters. Over 30,000 frames of scripted play each, `chopliftbl`, `chopliftu` and (warm flag forced) `choplift` ran
  without a stall, and no delayed effect was found. Whether a real bootleg board behaves like MAME's is not known.

Compared with `choplift` over 2,400 frames of identical scripted play, sprite and palette RAM matched in 2,399 of 2,401 frames
and tilemap RAM in 2,395; work RAM differs by a persistent one-interrupt phase offset.

## In MAME

- **8751 patched, labelled:** the sum case changes one constant byte in the 8751 dump and repairs its own checksum word; the
  CRC case changes another. Both are made in a private copy under a one-folder ROM path, and the bytes MAME loaded are logged.
- **Wrong data, no 8751:** the genuine `ic90` plus a stub for the 8255, on the bootleg's machine (a synthetic set, labelled).
  9 failing checks in one run; 7 jumps were benign (targets such as `$3F40`, `$6061`, `$2C2D`) and the last two (`$4243`, `$1415`)
  ended with RAM filled with `$D6` and the game dead. A poked `$C089` read returning 0 in the genuine game kept it running 700
  frames in four timings with no visible difference.
- **Credits:** the credit counter is `$C000` in all three sets, written by the coin routine at `$81B5` and the Start routine
  (a decrement). Confirmed by hand with a watchpoint (0, 1, 1, 2). No free-play or credit-adding code was found.
- **Distribution of the random jump** rests on 9 forced events plus 4 poked reads, not a sweep of all `R` values.

## Rerun

The Lua scripts for this page are kept outside the repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh` with a ROM folder holding only `choplift.zip`:

1. Warm-start flag: make the read of `$EFFE` return the "OK" bytes to skip the 2,900-frame RAM test (poked, say so in your notes).
2. For the CRC case, change the 8751's CRC constant byte by one and repair its self-sum (use `scripts/patchzip.py`), then
   watch Z80 memory at `$CB1B` every 1,513 frames.
3. For the data check, run the genuine Z80 ROM without an 8751 and make `$C088` and `$C089` read wrong.

## Prior art and sources checked

Published, and not claimed here:

- MAME's [`system1.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/sega/system1.cpp) (0.285): the 8751 as a bus
  master (`mcu_control_w`), "bit 6 is connected to the 8751 IRQ", the note about a board with the 8751 socket empty and the
  bootleg daughterboards. It names no check.
- The [libretro mame2003-plus pull request 2074](https://github.com/libretro/mame2003-plus-libretro/pull/2074) ("System 1:
  emulate the 8751 MCU for Shooting Master and Choplifter"): the hookup table (MCU P1 bit 6 is `BUSREQ`, bit 0 the Z80 `/INT`,
  `VBLANK` to MCU `INT0`, a Z80 interrupt acknowledge to `T0`), that the firmware pulses the Z80 `/INT` for a few cycles, and that
  both games run a long RAM and IC check at power-up. It does not describe the checks, the CRC, the sum, the `$CB1B` increment
  or the refresh-register jump (searched the body, comments and the whole diff).
- [The Guru's decap status page](https://gurudumps.otenko.com/decap/index.html): the 315-5151 chip decapped and read. A
  [data listing](https://data.spludlow.co.uk/mame/machine/choplift) records the 4 KB dump once as a bad dump and now as good.

Not found in the sources checked: any write-up of what the 8751 firmware does, of the `$C088`/`$C089` checks, of the CRC and
sum, of the delayed increment, or of how the bootleg reimplements the MCU's work. Sources checked: MAME 0.285's
`system1.cpp`, the pull request, the Guru's page, the set listings and a forum thread noting System 1 bootlegs with plug-in
boards in place of the custom chips, from three web searches. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware. That a real board's bus-request behaviour equals MAME's, the 8255's reset
  state, and that PAL 315-5138 is the one replaced because it drives the MCU interrupt, are inferred, not measured.
- **Patched and synthetic:** the sum and CRC cases use a patched copy of the 8751 dump (private copy, labelled); the data-check
  GIF uses a **synthetic set** (genuine Z80 ROM, stub for the 8255, no 8751). The warm-start flag was forced (poked read) in most
  runs. None of that is a real bootleg or a real board.
- The CRC-tier results come from scripted play of 60,000 frames and a 400,000-frame run; the effects at `$E11E`, `$F029` and
  `$FC1D` were reproduced by forcing the 8751's data pointer, not seen naturally within the play runs.
- Not tested: the 8751's flag 23.0 branch, whether the 8751's `$CE30` and `$C1C9` data matter late in the game, the purpose of
  Sega's 18 data-bank changes, the bootleg's PALs (not dumped), and levels beyond the scripted play.
- A credit-audit tool first flagged the Start routine's credit write as adding credits; that was a false positive (it is a
  decrement) and was fixed.
