# Red Baron (Atari, 1980) – a POKEY check that reboots the board, and a copyright sum folded into the display

[Back to the README](../README.md)

MAME sets `redbaron` and `redbarona`, both Atari. One 6502 on Atari's Battlezone-family vector hardware. Program code
at $4800–$7FFF, vector RAM from $2000, POKEY at $1810 (random-number register RANDOM at `$181A`). Addresses are CPU
addresses in `redbaron`. All runs are stock `redbaron` in MAME 0.285, with what was forced or poked stated per run.

Both checks arm from the high-score table, and the table is only partly kept: in MAME the game's EAROM (its
non-volatile score memory) restores only the top three of its seven entries after power-up, and entries 4 to 7 come
back zero. Everything below depends on that.

## In short

**Previously known (Atari's source code):** [Atari's source](https://github.com/historicalsource/red-baron) labels both checks (`RBARON.MAC`: the POKEY
protect counters and the copyright check). The source also shows when they arm: the POKEY check waits for the 7th
high-score entry ("WAIT FOR 7 HIGH SCORES"), and the copyright check tests the 5th.

**★ New (limited search):** what the player sees when each check fails, in MAME: a stall and a watchdog reboot for the
POKEY check, broken frames for the copyright check (see [Prior art](#prior-art-and-sources-checked)).

What this repo adds: that too, and the 1,000-point threshold, how many new scores it takes after power-on to reach it
(four for the POKEY check, two for the copyright check, in MAME), and that no comment in the source explains why the
copyright check waits.

Red Baron has two silent checks, both tied to the high-score table and both disarmed at every power-up.

- **The POKEY check.** The game tests that the POKEY sound chip's random-number register is frozen while the chip is
  held in reset (in attract) and changing while it runs (in play). Only a genuine POKEY does both. The check arms once
  the 7th table entry holds 1,000 points or more: four more scores of 1,000+ after power-on, on top of the three the
  EAROM restores. A failure stalls the main loop, and the watchdog reboots the board, about 3.3 s later in MAME. With
  RANDOM held constant in play, as on a board without a real POKEY, the check fails on its own at every game end
  (3 of 3).
- **The copyright sum.** Every pass, the game XORs the 54 bytes of the "(c) ATARI INC MCMLXXX" line it has just put in
  vector RAM, and XORs the result into the first instruction of the vector generator, the jump that swaps the display
  buffers. It arms once the 5th table entry holds 1,000+. With one letter changed (ALARI, FORCED IN MAME), play shows
  broken frames: 15 of 615 frames in 10 s, against 0 in the control.

No Red Baron bootleg is known in MAME, so both demonstrations are forced in MAME on the genuine set.

<img src="img/redbaron-forced-check-reset.gif" width="720" alt="Red Baron after a game, RANDOM forced constant in play: the check fails at 63.93 s, the picture freezes, and the board reboots to the attract screen at 67.19 s">

*FORCED IN MAME: stock `redbaron`, RANDOM (`$181A`) read as `$18` while a game is running, as an open bus might
return; arming byte `$0174` poked to 01. The check's failing result (`$3F`) is the game's own. 64.4 to 71.5 s, one
frame every 0.2 s: the check fails at 63.93 s, the picture stops, and the watchdog resets the board at 67.19 s.*

## The POKEY check

**What it tests (code).** The routine at $48D0–$48FC runs in the main loop, about 10 passes a second in MAME.

- Every pass it samples RANDOM into a 4-byte history at $03D6–$03D9. Every 16th pass it compares a fifth sample with
  the four stored ones.
- The result goes to `$017B`: the index of the first mismatch (3 to 0, or `$FF` if none), XORed with `$0179`. Bit 7
  of `$0179` records whether the POKEY was last left running (a game) or held in reset (attract).
- So bit 7 of `$017B` is set ("pass") when RANDOM is frozen in attract or changing in play. A constant RANDOM in play
  gives `$FF` XOR `$C0` = `$3F`, a fail. A RANDOM that keeps changing in reset gives 3, also a fail.
- The routine that switches the POKEY also zeroes the pass counter, so the first compare after a switch comes 256
  passes later (about 25 s), not 16.

In MAME with the genuine POKEY, `$017B` read `$C3` at each game end and `$FF` in attract: both passes.

**Where it is acted on (code).**

```
520A  LDA $0174   ; 7th high-score entry, high byte
      BEQ skip    ; not armed
      BIT $017B
      BMI skip    ; passed
      DEC $00     ; failed
```

`$520A` runs after the high-score sequence at the end of a game, and from attract when the last game's score is zero.
The table is seven 5-byte entries from `$0155` (score low, score high in BCD tens of points, three initials), so
`$0174` is the 7th entry's high byte, non-zero at 1,000 points or more.

**What a failure does (code, then in MAME).**

- `$00` normally swings between 0 and `$FF` once a pass. The interrupt (NMI) restarts the vector generator, and lets
  the main loop swap buffers, only while `$00` is negative.
- One extra `DEC $00` and `$00` is never positive again. The NMI takes every count the main loop waits for, and the
  main loop stalls at $499E.
- The NMI has a stall guard at `$7370`: once three passes are owed, it jumps to `$737B JMP $737B` and stops clearing
  the watchdog. The NMI keeps firing and nesting, and the stack wraps round page 1, overwriting the high-score table.
- The watchdog resets the board. The reset clears RAM, which wipes entries 4 to 7 and disarms the check.
- So it is one-off per arming. It can trip again after four more 1,000+ scores.

Interpretation: a test of behaviour only a genuine POKEY has, in both states, that arms late, shows no message and
looks like an ordinary crash, reads like a trap aimed at boards without a genuine POKEY. The other reading is a
hardware sanity check, but such a check would normally report a fault rather than crash silently.

**Compared with Centipede.** [Centipede](centipede.md) also holds its POKEY in reset and tests that RANDOM is frozen
there, at power-up and every game start, and it pays out credits when the two reads differ (published, see its page).
Red Baron tests both states, waits for the score table to fill, and reboots the board instead of paying out.

## The copyright sum

**What is summed (code).** Each pass builds a vector frame into one of two buffers, at $2002 or $2802. At
$48AD–$48BB the game copies 54 bytes from ROM $32B6 (in the vector ROM 037006-01.bc3) to the end of the frame. They
are character calls, and read against the screen they are the bottom line, "(c) (logo) ATARI INC MCMLXXX". That
reading fits every repeated letter, but the vector ROM's character table was not decoded: likely, not proven.

**How the result is used (code).** Once a pass, after the frame is built:

```
4911  LDA #$A4
4913  LDY #$35
4915  EOR ($09),Y     ; XOR of the 54 copied bytes, in vector RAM
      ...             ; DEY / BPL $4915
491A  LDX $016A       ; 5th high-score entry, high byte
491D  BNE $4921
491F  LDA #$04        ; not armed: use the constant
4921  EOR $2001
4924  STA $2001       ; high byte of the vector generator's first instruction
4927  STA $1200       ; start the vector generator
```

- With the genuine text, `$A4` XOR the 54 bytes is `$04`, the same as the constant. So `$2001` flips between `$E0`
  and `$E4` every pass, and in MAME it alternates in step with the buffer in use. That one XOR is how the game swaps
  its display buffers. Interpretation: `$E001` and `$E401` are jumps to $2002 and $2802.
- There is no compare and no flag. A wrong sum simply makes every other first instruction wrong.
- It is not sticky: it is redone every pass while armed, and a reset disarms it. Only changes whose XOR over the 54
  bytes cancels pass unnoticed; one changed byte cannot.
- It arms once the 5th entry (`$016A`) holds 1,000+, so after two more 1,000+ scores since power-on.

**Compared with Asteroids Deluxe.** [Asteroids Deluxe](asteroids-deluxe.md) (revisions 1 and 2) also watches its
copyright line silently, but differently:

| | Asteroids Deluxe (revisions 1, 2) | Red Baron |
|---|---|---|
| How | at a new top score, redraws the line from a hidden second copy in compare mode | every pass, an XOR over the drawn 54 bytes |
| Memory | a sticky flag (`$91`) | none: recomputed every pass |
| Arming | a new top score | the 5th table entry at 1,000+ since power-on |
| Effect | about 1 game end in 3 pays 2 credits | a wrong first vector instruction every other pass: occasional broken frames in MAME |

Interpretation: both are delayed, silent and tied to the high-score table, which makes them the same family of trap,
but Red Baron's is not a copy of Asteroids Deluxe's code.

## Both checks

| | POKEY check | Copyright sum |
|---|---|---|
| Code | $48D0–$48FC sample and compare; acted on at $520A | $4911–$4927, every pass |
| Checks | RANDOM frozen while the POKEY is in reset (attract) and changing while it runs (play) | `$A4` XOR the 54 bytes of "(c) (logo) ATARI INC MCMLXXX" in vector RAM = `$04` |
| Arms | 7th table entry (`$0174`) at 1,000+ since power-on | 5th table entry (`$016A`) at 1,000+ since power-on |
| Does | `DEC $00`: the main loop stalls, the NMI hangs at `$737B`, the watchdog reboots the board (about 3.3 s in MAME), entries 4 to 7 wiped | a wrong first vector instruction every other pass; in MAME, 2.4% of frames broken in play |
| Catches (interpretation) | a board without a genuine POKEY, or a substitute that doesn't freeze in reset | an altered copyright line |
| Shown in MAME | FORCED flag and FORCED constant RANDOM | FORCED one-letter change (ALARI) |

## The bootlegs

None is known in MAME. MAME 0.285 has two Red Baron sets, `redbaron` and `redbarona`, both Atari and both with a
POKEY; the other "Red Baron" titles in MAME are Aristocrat slot machines and a pinball. The nearest board without a
POKEY is Desert Wars (`dsrtwars`), a Battlezone bootleg with an AY-3-8910A in its place, which runs Battlezone code and
so has no check of this kind.

From the code, a Red Baron on such a board would trip the POKEY check: a constant at `$181A` fails the in-play half,
and a substitute whose random register keeps running in reset fails the attract half. That is interpretation; only
the constant case was run.

## In MAME

All runs are stock `redbaron`, MAME 0.285, with no stick or fire input.

**The EAROM.** Booted from an EAROM the game had written itself (scores of 5,000, score RAM poked), entries 1 to 3
came back and `$0164`–`$0177` (entries 4 to 7) were zero. In 130 s of attract with nothing poked or forced, `$520A`
was never reached with `$0174` non-zero, and there was no reset.

**POKEY check runs.** To reach the check without playing seven 1,000-point games, `$0174` was poked to 01.

| Run | Forced or poked | `$017B` at `$5213` | `DEC $00` | Result |
|---|---|---|---|---|
| control, 3 games | `$0174` poked to 01 (and, in a second run, a full table) | `$C3` at each game end, `$FF` once in attract | no | normal |
| flag | FORCED IN MAME: every read of `$017B` has bit 7 cleared; `$0174` poked to 01 | `$C3`, forced to `$43` | yes | reset 3.26 s later, at each game end |
| constant RANDOM | FORCED IN MAME: RANDOM reads return `$18` in play; `$0174` poked to 01 | **`$3F`**, natural | yes | reset 3.26 s later, at each game end (3 of 3) |
| attract | `$0174` poked to 01 from power-up; nothing forced | 00 (its power-up value, before the first compare) | yes | reset every 29.2 s |
| EAROM boot | nothing | not reached (`$0174` = 00) | no | normal, 130 s |

The attract row is not a natural state: a non-zero 7th entry at power-up is something the EAROM cannot provide. It
shows only that the check relies on `$0174` being zero at power-up.

A trace of the flag run: the forced fail and `DEC $00` at 63.928 s, the NMI entering `$737B` at 64.195 s, 737 nested
NMIs overwriting page 1 (for example `$0174` became `$7F`), and the reset's RAM clear at 67.187 s. On screen in MAME
the picture stops for about 3 s, then the board comes back to the attract screen with the score at 00. MAME keeps
showing the last vector list; what a real monitor shows while the vector generator is idle was not checked.

| Picture frozen | After the watchdog reset |
|---|---|
| <img src="img/redbaron-forced-frozen.png" width="360" alt="Red Baron, RANDOM forced constant: the attract screen frozen at 66.5 s, after the failed check"> | <img src="img/redbaron-forced-after-reset.png" width="360" alt="Red Baron at 70.2 s: the board has rebooted to INSERT COINS with the score at 00"> |

*FORCED IN MAME, the constant-RANDOM run (`$0174` poked to 01). Left: 66.5 s, the main loop stalled and the picture no
longer changing. Right: 70.2 s, after the watchdog reset at 67.19 s.*

**Copyright sum runs.** FORCED IN MAME: before the first frame, the byte at $32CA in MAME's copy of the program ROM was
changed from `$6E` to `$44`, so the "T" of ATARI becomes "L" and the line reads ALARI. No ROM file was written. Both
runs booted from the game-written EAROM, then played three games with the score RAM poked to 5,000, so entries 4 and 5
filled by the game's own table code: `$016A` became 05 at the end of game 2 (180.8 s), natural, not poked.

| Run | ROM | `$2001` after arming | Frames under 3,000 lit pixels, every frame from 290 to 300 s |
|---|---|---|---|
| control | genuine | `$E4`, `$E0`, `$E4`, ... | 0 of 615 |
| ALARI | $32CA FORCED `$6E` to `$44` | **`$CE`, `$E0`, `$CE`, ...** | **15 of 615 (2.4%)** |

- Before arming the two runs differ only in the one letter: no broken frame in 363 snapshots each, up to 180 s.
- After arming, the still high-score table looks the same on both.
- In play after arming, the ALARI run draws a partial or nearly empty frame now and then.
- Interpretation: `$CE` decodes as a vector return with nothing on the vector stack, so the generator resumes at a
  stale address and most frames still look whole. MAME's vector generator code was not re-read, and a real board may
  behave differently.

<img src="img/redbaron-text-armed-pair.gif" width="720" alt="Red Baron game 3, control on the left, ALARI on the right, every frame for one second: the right side now and then draws only part of the scene">

*Left: control, genuine text. Right: FORCED IN MAME, "ATARI" changed to "ALARI" (ROM byte $32CA in MAME's memory),
check armed. Score RAM poked to 5,000 in each game; `$016A` = 05 from the game's own table code. Every frame from
292.0 to 293.0 s of game 3.*

<img src="img/redbaron-text-armed-partial-frame.png" width="720" alt="Red Baron at 292.36 s: the control draws the full scene, the ALARI side draws only BEHIND YOU">

*The same runs at 292.36 s. Left: control, the full scene. Right: FORCED IN MAME, ALARI, check armed: only "BEHIND
YOU" is drawn.*

## Rerun

The runs on this page were made with MAME Lua scripts that are not in this repo yet, so the page cannot be rerun from
here. They are one script for the POKEY check (control, FORCED flag and FORCED constant-RANDOM modes, with logs and
snapshots), one for the NMI trace, one that fills the EAROM and boots from it, one for the attract path into `$520A`,
and one for the copyright sum (`$32CA` changed or not, armed by play). Adding them here, as
`atari/demo_redbaron.sh` with its Lua, is still to do.

## Prior art and sources checked

Published, and not claimed here: the two checks themselves, labelled in [Atari's source code](https://github.com/historicalsource/red-baron) (`RBARON.MAC`: the
POKEY protect counters and the copyright check) and when they arm (the 7th and 5th high-score entries); Centipede's frozen-RANDOM check ([6502disassembly.com](https://6502disassembly.com/va-centipede/Centipede_rev4.html),
see [Centipede](centipede.md)) and Asteroids Deluxe's copyright check ([also in Atari's source](asteroids-deluxe.md)) are the
nearest relatives; neither is Red Baron's code.

Not found in the sources checked (limited search): what the player sees when each check fails (the stall and watchdog
reboot, and the broken frames).

Sources checked: history.dat (mame-extra 0.250), Red Baron entry: nothing about a POKEY check, a protection or a
reboot. MAME's driver source comments (`bzone.cpp`, `redbaron.cpp`): nothing about either check. This repo's own
notes, and Atari's source code. No local copy of mameinfo.dat was found, and no other web sources were searched. The Cutting Room Floor doesn't permit automated access, so its pages were not checked. Corrections welcome.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- No Red Baron bootleg is known in MAME: both demonstrations are FORCED IN MAME on the genuine set.
- POKEY check: `$0174` poked to 01 in the control, flag, constant-RANDOM and attract runs; the flag run forces every
  read of `$017B` to fail; the constant-RANDOM run forces RANDOM reads to `$18` in play, and its fail (`$3F`) is the
  game's own. Natural arming (seven 1,000+ scores since power-on) was not played through.
- Copyright sum: ROM byte $32CA changed from `$6E` to `$44` in MAME's memory, not in a file; score RAM poked to 5,000
  in each game; `$016A` reached 05 naturally.
- The watchdog timing (about 3.3 s) is MAME's. What a real monitor shows during the stall, and how a real vector
  generator handles the wrong first instruction, were not checked.
- That the 54 bytes are the "ATARI INC MCMLXXX" line rests on reading the character codes against the screen; the
  vector ROM's character table was not decoded (likely, not proven).
- Only a constant RANDOM was run. A substitute chip whose random register runs in reset is read from the code only.
- The demo scripts are not in this repo yet (see [Rerun](#rerun)).
