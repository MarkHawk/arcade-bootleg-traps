# Mandinga (Spanish Amidar bootlegs, 1982) – a bootleg boot ROM that checks its own on-screen text

[Back to the README](../README.md)

MAME sets `mandingac` and `mandingarf` (Galaxian-hardware ports of Amidar), `mandinga`, `mandingag` and `mandingaeg`
(Scramble hardware), `mandinka`, and Konami's own `amidar` and `amidars` ("Amidar (Scramble hardware)") for comparison. One
Z80. Addresses are CPU addresses, written with a `$` prefix. The year is Amidar's (1982, the year printed in the
bootleg's text); the bootlegs' own dates were not established. MAME 0.285, ROMs from 0.277 merged sets. The whole Amidar
family is 18 sets here (29 with Video Hustler's family of 11); all of them run.

## In short

**Already published.** MAME's driver files say nothing about a check in these sets. `galaxian.cpp` and `scobra.cpp` only
note that "no existing amidar sets run on Amidar hardware as described by Amidar schematics!" and that the
Scramble-hardware sets are modelled with a protection PAL; the `mandingarf` boot ROM is marked `BAD_DUMP` and noted as
taken from `mandingac`.

**What this adds**, read in the code and run in MAME:

- `mandingac` and `mandingarf` carry an extra **boot ROM at `$C000`** whose routine at `$C1A3` **sums `$2000-$27FF`**,
  the 2,048 bytes that hold the game's on-screen text: the MANDANGA title, the maker line and the messages. The value it
  wants is an immediate in the boot ROM (`$62` at `$C1BD`), outside the range it sums. A failing sum **restarts the board
  about every 10 frames, with no message**.
- In MAME, changing one title character (MANDANGA to MANDANGO, labelled) gives that restart loop. Interpretation: a
  bootleg protecting its own text from re-badging. Other bootlegs found here with checks of their own: Tiger Heli's
  `tigerhb1` ([docs/tiger-heli.md](tiger-heli.md)) and the Spanish [Moon Cresta copies](moon-cresta-bootlegs.md).
- The maker line is now dead text: it prints nothing, and reads `?NRMATIC  1982` where Konami's `amidars` has `KONAMI  1982`.
- A footnote: a bonus-credit hook at `$3FBE`, which adds 4 credits once when the board counter reaches 3, fires in natural
  play in MAME at the fourth board. See [the footnote](#footnote-the-bonus-credit-hook).

<img src="img/mandingac-checksum-pair.gif" width="720" alt="Mandinga on Galaxian hardware, genuine on the left showing the MANDANGA title screen, and on the right a copy with one title letter changed, whose screen is filled with repeating orange tile garbage because the board keeps restarting">

*Left: genuine `mandingac`. Right: the same set with one title character changed, `MANDANGA` to `MANDANGO` (the byte at `$2265`,
`41` to `4F`), made in a private copy of the set; labelled in the picture as an edit, not a real ROM. In MAME, frame 100 on both
sides. The genuine board reaches the game at `$00DB` by frame 2; the edited board never does and restarts about every 10
frames, leaving the video RAM full of tile garbage instead of the attract screen. Nothing else is changed or poked.*

## The checksum

The boot ROM (`2716-mg11.bin`, which MAME marks `BAD_DUMP` in `mandingarf` and describes as taken from `mandingac`) holds
at `$C1A3`:

```text
ld hl,$2000 / ld bc,$0008 / xor a / ld de,$0000
loop: add a,(hl) / jr nc / inc d / inc hl / djnz loop      (a watchdog read, ld a,($7800), every 256 bytes)
add a,d / add a,$62 / and a / jp z,$00DB
```

That is the low byte of the sum, plus the carry count, plus the immediate `$62` at `$C1BD`. A zero result continues to
`$00DB`, the start of the game. Anything else falls into an `rst $38` slide with no more watchdog kicks, so the board
restarts.

- **The range holds the text.** `$2000-$27FF` is the screen text tables (GAME OVER, PUSH START BUTTON, PLAYER ONE and TWO,
  HIGH SCORE, CREDIT, FREE PLAY, FUEL, CONGRATULATIONS, JUMP, PLAY, the title `[ MANDANGA ]` at `$225B-$2266`, CHARACTER,
  the maker line at `$227C`, THE MANDANGA SYSTEM, the bonus messages and the score ranking table) followed by code that
  only reads them and holds screen-address operands.
- **Against Konami's `amidars` the range differs in 63 bytes**: every one is a text byte, a screen-position prefix (the
  Galaxian-map address shift) or two screen-address operands (`$2526`, `$25BC`). Nothing else.
- **The target is outside the range.** The range sums to `00` in both bootlegs; `amidars`' own range would give `88`, so
  the immediate `$62` is what makes the total add up. No byte inside the range looks like a compensation byte: no lone
  changed byte, no padded run touched. Inference: the constant was chosen so the finished sum is zero.
- **Reproduced by hand in Lua** over the same bytes: unmodified ROM gives `00`; one bit changed gives `01`. With one title
  character changed the sum goes from `00` to `0E` (the edit in the picture).
- **Where it is.** Only `mandingac` and `mandingarf` have the boot ROM. It is absent from the other 27 sets of the family
  and from `olmandingc` and `olmandingo`, which share `mandingarf`'s machine map.

Interpretation: a bootleg protecting its own text from re-badging, since anything that edits a title or a maker line fails
the sum. The alternative is a plain ROM test carried by the conversion's loader, with no copier in mind; the code cannot
tell the two apart. The same pattern, a check a bootleg added itself, is in `tigerhb1`.

## The maker line

The line at `$227C` in both bootlegs is, in the game's own character set (`@` is a space, `?` ends a string, and the byte
after a string end is a screen position): `R` followed by `?NRMATIC@@1982?`. The string printer reads the `R` as the
position, sees `?` and stops, so **in MAME the maker line prints nothing**; only `$227C` and `$227D` are read, at frames 68 and 3,076.
Decoded literally it would read `?NRMATIC  1982`. The same slot in Konami's `amidars` reads `KONAMI  1982`, and in the other
Mandinga sets it is blanked to spaces.

What it was meant to say is not shown: it looks like the tail of a longer name. MAME's manufacturer field says
"Centromatic" for `mandingac` and "Recreativos Franco S.A." for `mandingarf`, so the text is not taken to confirm either.
A search of every Video Hustler-family dump for `matic` finds nothing; the only hits in all 29 sets are these two.

## Footnote: the bonus-credit hook

A small routine at **`$3FBE-$3FF5`** sits with the other patch stubs at the end of Konami's `amidars` (the stack set-up, a
DIP read at `$3FB1`, a 17-byte copy). In `amidars` nothing calls it. It reads the board counter `$4280`, bit 7 of `$8202`
and a flag at `$47FF`: if bit 7 is clear, `$4280` is 3 and the flag is clear, it **adds 4 to the credit byte `$4002`** once
and sets the flag, which any other counter value clears.

| Set | What happens to the routine |
|---|---|
| `amidars` | present, nothing calls it (not fetched in 200,000 frames) |
| `mandingag` | `call $3FBE` at `$14AF`, byte for byte the same routine: live |
| `mandinga` | the call is kept, but the branch that reaches the credit code (`$3FC8`) is two NOPs: neutralised |
| `mandingaeg`, `mandinka`, `amidarb`, `amidarb2`, `amigo2`, `amigo` | removed |
| Galaxian-hardware sets | no routine |

**In MAME it fires in natural play.** In `mandingag` with the lives poked and the board counter left alone, credits went
from 0 to 4 once `$4280` reached 3 (the fourth board on screen, counting from 0). A seeded random-autoplay run reached it
after 832,218 frames (about 3.85 hours of emulated play); the credit write came at frame 833,366, 1,148 frames after
`$4280` first read 3, because the stub runs at the next game-start visit with the value 3. A planted positive (`$4280` poked
to 3 at the call site) showed the detector sees the +4. A recording of the natural run replays to the same events at the same
frames (the lives poke comes from the script, so replay still needs it). Later entries with the flag set add nothing.

**What `$8202` is.** On the Scramble board `$8202` is port C of the second 8255, wired to a protection chip. MAME models the
chip with a small state machine (`theend_protection_r`) and says: "Logic is not exactly known, but this implementation works
well enough." The Amidar programs **never write** `$8202`, so MAME's result stays 0 and bit 7 is always clear: the stub's
"armed" case. In genuine `scramble`, which does drive the chip, 10,298 of 10,306 reads returned a value with bit 7 set.

**Wording.** In MAME it adds 4 credits at the fourth board; on real hardware it depends on a protection-chip bit nobody has
measured (not found in the sources checked). With the chip fitted but never driven, the bit is whatever the chip presents;
with the chip omitted, the undriven input pins may read high. Either would stop the bonus, or neither might; the data here
cannot choose. Interpretation: it is a bonus-credit hook gated on a chip-port bit, effect on a real board unknown. It looks
like a deliberate one-shot (one flag, one credit amount, sitting with the conversion's other stubs), but one copier left the
call and NOPped the credit branch and five removed the routine, which fits a payout that copiers did not want. Nothing here
shows an intent to punish copies. It is not the headline of this page.

## Konami's own Amidar and Video Hustler

Checked, nothing found. No copy check was found in either genuine Konami program: no ROM checksum loop, no read-back of
the copyright or any text from video RAM, and no delayed or counter-gated tamper effect, in static scans and in two
400,000-frame autoplay runs (about 1 hour 51 minutes of play each at 60 Hz). Konami's Track & Field, Time Pilot '84 and
Gyruss patterns were not found here. Video Hustler's only protection is its ROM encryption: the main ROM is XORed by address
(MAME's `init_hustler`) and the sound ROM has two data lines swapped. Its bootlegs either ship it decrypted (`hustlerb`)
or use their own scheme (`billiard`). Amidar, on Scramble-family hardware, has no such layer. Of the 29 sets, only
`mandingac` and `mandingarf` carry a checksum.

## The bootlegs

The 20 sets added in the second pass were each compared with the closest Konami set and run for 60,000 frames with a read tap
on the ROM, after a planted summing routine proved the tap in each one; the first nine sets were read in the same way and
run for 200,000 frames or more. The `amidarc` (Cirsa) set resets itself in MAME about
every 1,500 to 3,000 frames; the cause is not established (the set is marked preliminary, and an emulation or watchdog effect
is likelier than a deliberate one), so its coverage is 3,000-frame stretches. Apart from the two checksummed sets, the largest
reader of the ROM in any of them is a text printer.

| Sets | Closest set | What differs | Check |
|---|---|---|---|
| `amidar1` | `amidar` | an earlier code revision | none |
| `amidarb`, `amigo2`, `mandinka` | `amidars` | stubs from `$3FB1` removed, a few screen bytes | none |
| `amidarb2`, `mandingaeg` | `amidars` | on the Scramble map, the `$3FBE` stub removed (and text, in `mandingaeg`) | none |
| `amidarc` | `amidars` | Galaxian hardware, one text block | none; resets itself in MAME |
| `mandinga`, `mandingag` | `amidars` | text; stub neutralised, or kept live | the footnote hook |
| **`mandingac`, `mandingarf`** | `amidars` | Galaxian hardware, boot ROM at `$C000`, text | **ROM checksum at `$C1A3`** |
| `olmandingc`, `olmandingo` | `amidars` | Galaxian hardware, 12 text blocks | none |
| `hustlerb2`, `hustlerb4`, `hustlerb5` and the other Hustler bootlegs | `hustler` | decrypted, copyright blanked, hardware remaps | none |

## In MAME

- **Checksum.** The planted-edit run above: genuine reaches `$00DB` at frame 2; the edited copy never does, and restarts
  104 times in the first 240 frames. The script reloads on each restart, so the log restarts; the GIF uses the last snapshot
  per frame number.
- **Detector.** A tap listing every reader of the ROM found the checksum in both sets at frame 0, as a 2,048-address
  reader at `$C1AD`; no other set has such a reader.
- **Hook.** The run described in the footnote: seed 777, one coin at frame 600, lives held at 4 whenever 1 to 3 and the counter
  not 3; a second seed (12345) ran 600,000 frames and reached only board 2.

## Rerun

The Lua scripts for this page (`sumtest`, `titledemo`, `bonus`, `w8202`) are kept outside the repo for now, so there is no demo
script here. By hand, through `scripts/mame.sh`:

1. Run `mandingac` with a read tap that prints the sum at `$C1BD`'s compare, or break at `$00DB`: the genuine set reaches it
   at frame 2.
2. Build a private copy of the set with `scripts/patchzip.py` (one folder on the ROM path) changing the byte at `$2265`
   from `41` to `4F`. The board no longer reaches `$00DB` and restarts about every 10 frames.
3. For the hook, run `mandingag` with a seeded random player and keep `$4288` (lives) topped up; watch `$4002` when `$4280` reaches 3.

## Prior art and sources checked

Published, and not claimed here:

- MAME's `galaxian.cpp` and `scobra.cpp` (0.285): the Scramble-hardware model of the protection PAL ("Logic is not exactly
  known, but this implementation works well enough"), the note that no Amidar set runs on Amidar hardware as the
  schematics describe, and the `BAD_DUMP` note that `mandingarf`'s boot ROM was taken from `mandingac`.
- A [forum thread on the Konami Scramble protection PAL](https://forums.arcade-museum.com/threads/konami-security-pal-scramble-k10s-pal16l8.427637/page-2)
  (a registered PAL marked K10S, fed from the 8255; one bootleg board without it) and the
  [emulators.org Scramble page](https://emulators.org/emulator/scramble/) (the nibble state machine). Neither mentions
  Amidar's use of port C.
- Set listings for the Mandinga sets (Mandinka added in MAME 0.242 and another Mandinga set in 0.277, per the release notes).

Not found in the sources checked: any description of the boot ROM, the sum or its range, the maker line's text, or the
`$3FBE` hook or its credits. Sources checked: the MAME driver comments, one search each for the checksum and for a
bonus-credit routine, three searches on the Scramble chip and Amidar, MAME's set pages and a repair log for an Amidar
bootleg (a self-coining fault, which is hardware). The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware. What the checksum does on a real board, and whether a real board's
  protection chip would let the hook fire, are not known.
- **Edited:** the GIF and the restart loop come from one changed byte (`$2265`) in a private copy of `mandingac`. No bootleg
  with changed text was found to fail it.
- **Poked:** the hook was shown in natural play with the **lives poked** (the board counter was natural); a planted positive
  poked `$4280`. One natural pass in one seed reached board 4; the other seed reached board 2 only. The recording is not
  committed.
- The reason `$4280` reads 1 for a short while between the two reads of 3 was not examined.
- `amidarc` was not run for 60,000 continuous frames, and the by-hand coin confirmation and credit audit were not done for
  the 20 sets added later. Real boards, runs beyond 400,000 frames and rare stages in other sets were not tried.
