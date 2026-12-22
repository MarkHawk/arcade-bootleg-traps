# Space Invaders Part II (Taito, 1979) – a board check that arms a free-credit combo, and a second trap that never pays

[Back to the README](../README.md)

MAME set `invadpt2`. One 8080, the same hardware family as Lunar Rescue. ROMs: pv01–pv04 at $0000–$1FFF, pv05 at
$4000–$47FF. Controls are read through $1F49, which jumps via `PCHL` to $15E8 (port 1 for P1, port 2 for P2).
Bits used below (port 1): b1 Start2, b2 Start1, b4 Fire, b5 Left, b6 Right. Addresses are CPU addresses in `invadpt2`.
The results are from this repo's 8080 emulator, not MAME, with ROMs from MAME 0.277 sets.

## In short

**Already published:** the board check's reset. Repairers identified it in 2022, on the Arcade Museum forum, as a
guard against swapping Part II ROMs into a plain Space Invaders board, with the patch to remove it
([details](#the-board-check-and-taitos-schematic)).

**What this adds:** the same check also arms a free-credit routine. The trigger is the hardware, not the text: the
game keeps reading two input lines (port 0, bits 1 and 3) that do nothing else. According to the notes in MAME's
driver, taken from Taito's schematic, both are **tied to ground** on Taito's board, so the check is looking for two
specific ground links. A copier who missed both got a board that won't start; one who missed one, or wired it
differently, got a board that gives free games: 2 credits for P1 Start + P2 Start + Fire + Left in attract mode. A
second trap, armed if the program ROM has been patched, never pays out because of a bug. How the Taito traps compare:
[the table on the Lunar Rescue page](lunar-rescue.md#the-taito-traps-at-a-glance).

| Genuine wiring (port 0 = `$00`) | One line high (port 0 = `$02`) |
|---|---|
| <img src="img/invadpt2-genuine.gif" width="360" alt="Part II, port 0 = 00, buttons held then released: the credit counter stays at 0"> | <img src="img/invadpt2-one-line-high.gif" width="360" alt="Part II, port 0 = 02, buttons held then released: the credit counter goes to 2"> |

*In this repo's 8080 emulator, not MAME. `invadpt2`, P1 Start + P2 Start + Fire + Left held in the attract demo and then released: nothing with Taito's wiring, 2 credits with one of the two lines high. Port 0 is set by the script to `$00` on the left and to `$02` on the right: the line is forced high, not read from a real board (see Caveats). Nothing else is written. Made with `scripts/trapdemo.py --gif`.*

## How Part II hides it

Part II hides the same idea as Lunar Rescue more carefully:

- **The credit address never appears in the code.** Credits are at `$20EB` (BCD). Neither hidden routine has "$20EB"
  in its code: it's built at run time from neighbouring values (`MVI L,$EA / INR L`,
  `MVI H,$1F / INR H / MVI L,$EC / DCR L`), so searching the ROM for `$20EB` won't find it.
- **Credits have a shadow copy** at **`$20CC`**. The interrupt handler at $0094 compares the two copies every frame and
  jumps to $0003 (restart) if they differ, so poking the credit counter in a debugger just resets the machine. Both
  hidden routines write both copies.
- **The trigger is the hardware, not the text** (below).
- **There's a second trap that doesn't work** (below). Whether that's a bug or a decoy, it never pays out.

## Trap 1 – works: Start1 + Start2 + Fire + Left, attract mode ($4186)

Part II's trap is also in the extra ROM at `$4000`:

```
4186  mvi  h,$1F
4188  mvi  l,$E4
418A  inr  h
418B  dcr  l           ; HL = $20E3, the "armed" flag, built in pieces
418C  mov  a,m
418D  ana  a
418E  rz               ; not armed -> do nothing
418F  call $1F49       ; read player 1 controls
4192  ani  $76         ; keep Start1, Start2, Fire, Left, Right
4194  cpi  $36         ; Start1+Start2+Fire+Left, Right released: nothing else
4196  rnz
4197  mvi  l,$EC
4199  dcr  l
419A  mvi  h,$1F
419C  inr  h           ; HL = $20EB, the credit counter
419D  mvi  m,$02       ; credits = 2
419F  mvi  l,$CC
41A1  mvi  m,$02       ; shadow copy = 2 as well
```
**Arming flag $20E3:** set to 1 at power-up. At $459C (called from $1F53 in attract), run over and over in attract mode:
```
459C  in   0           ; read input port 0
459E  ani  $0A         ; keep bits 1 and 3, the two lines Taito ties to ground
45A0  cpi  $0A
45A2  jz   $0000       ; port 0 bits 1 AND 3 high -> reset the machine
45A5  ana  a
45A6  nop
45A7  rnz              ; exactly one high -> stay armed
45A8  lxi  h,$20E3     ; both low (Taito's wiring):
45AB  mvi  m,$00       ;   clear the flag ($20E3), trap disarmed
45AD  ret
```
MAME's driver notes (from Taito's schematic) say port 0 bits 1 and 3 are **tied low** on Taito's board, while
bits 2, 4, 5 and 7 are pulled high through 1k resistors. MAME reads them as 0, so the trap disarms at frame 18
(and the check keeps running through attract mode, clearing it again).
On a board where one of them reads high (one ground link missing or wired differently), it stays live; with
both high (both links missing: unconnected TTL inputs usually read high), the game resets. Both low (Taito's
wiring): trap disarmed.

**Emulator result:** with port 0 = $02 and the combo held during attract → credits 2, game starts.
Genuine port values → nothing.

## The board check and Taito's schematic

**Taito's schematic (PV070010 I/O board, "P.T-GAME P.C. BOARD", PVN00004; from
robotron-2084.co.uk):** the CPU reads ports 0–2 through
four 74LS153s (positions 4, 5, 9, 10; selected by A8/A9). Port 0 is input C0 of each. Every unused C0 input has a
1k pull-up to +5V; pin 10 (2C0) of **chip 4** and **chip 9** also has a ground symbol on the same node, so those two
read low. That's port 0 bits 1 and 3 – the pair the trap checks. Chip 9's ground link also takes in pin 11 (2C1),
port 1 bit 3, which MAME likewise notes as tied low. So the schematic confirms MAME's notes: every unused input of
the four multiplexers has a pull-up, except the two the code checks, which also have a **ground link on the same
node**. The schematic draws them as plain ground connections. Whether Taito hid those links (under a chip, on the
solder side, a jumper wire) or they were ordinary tracks, I can't tell from the code; it needs a look at the solder
side around chips 4 and 9, a question for owners of real Part II boards.

**What repairers already knew: the reset half.** In a 2022
[Arcade Museum forum thread](https://forums.arcade-museum.com/threads/taito-3-board-space-invaders-part-2-bad-shifter-causes-resets.504475/)
("Taito 3 board space invaders part 2 bad shifter causes resets?") about a resetting Part II board, HudsonArcade
found the check ("it's resetting because the code is telling it to"), said it's "specifically to 'prevent' people
from swapping ROMs as an upgrade" (Part II ROMs in a plain Space Invaders board), and gave the patch to disable it:
"NOP out the jp nz,$0000" (it's `JZ $0000` at $45A2 here). The thread puts the lines at input 0 (pin 10) of the
74LS153s at 6A/6B on the sound board; one owner's Moon Base Zeta board has them wired straight to pin 8 (GND), a
pin-to-pin link on the chip itself, easy to miss. HudsonArcade's last post says they should be pulled *up* for
Part II, which doesn't match the schematic notes, that board, or the code's "both high = reset"; unresolved. The
forum's "6A and 6B on the sound board" and the schematic's "chips 4 and 9" are probably two labelling schemes (board
grid references against the schematic's position numbers) for the same two 74LS153s, but that isn't confirmed. A
[UKVAC thread](https://www.ukvac.com/forum/threads/taito-3-pcb-invaders-boardset-resetting.75648/) mentions the same
"couple of grounds changed for an SI 2 board and a protection check". Neither thread mentions the one-line-high case
that arms the credit trap: with exactly one line wrong, the check doesn't reset, it arms a free-credit routine.

## Trap 2 – dead: Start1 + Start2 + Fire + Right ($0A2D)

- Arming flag $20E2, cleared at $454F if five ROM bytes at $174C–$1750 are intact
  (D6 DB D0 C8 DB). Patch them and the flag stays set.
- Combo check: `call $1F49 / ani $76 / cpi $56`.
- **Bug:** $1F49 returns with H = $15, and this routine never reloads H, so its "credit" stores hit
  $15EB/$15CC – ROM – and do nothing: the "2 credits" are written into read-only memory and vanish. Confirmed in the
  emulator: the store executes, credits stay 0.

## Also in the extra ROM (not credit-related)

The add-on ROM also contains a cleaned-up version of the known Space Invaders "TAITO COP" easter
egg: it now spells "TAITO CORP", and its first step no longer needs Left and Right held at once.

- **"TAITO CORP" easter egg ($4519):** hold Start2 + Fire + Right, then Start1 + Fire + Left → prints
  an encoded "TAITO CORP" string (stored at $0D6F, each byte +$3F).
- **PRESET MODE ($45B9):** opened at game start when DIP IN2 bit 3 is on (MAME: "Preset Mode: Name Entry").
  Fire or Start1 leaves it, Start2 steps a counter, Left/Right toggle a setting at $20E4.

## The bootlegs

All six Part II sets in MAME (`invadpt2`, `invadpt2a`, `invadpt2br`, `invaddlx`, `moonbase`, `moonbasea`), Taito's
and the licensed copies, carry both traps; which real boards had a ground link missing is unknown. Midway's licensed
Space Invaders Deluxe even updated one check to match its own changes, and Nichibutsu's Moon Base Zeta (`moonbase`)
is a near miss: it changed the bytes trap 2 checks, so that trap arms, but its bug means nothing pays out. Details:
[bootleg-results.md](bootleg-results.md).

## In MAME

These MAME debugger steps reproduce trap 1:

1. `bpset 419d` – never hit on a normal run.
2. The board check ($459C) clears $20E3 again and again in attract mode, so a one-off `b@20e3=1` doesn't stick.
   Set it at the moment the trap reads it instead: `bpset 418c,1,{b@20e3=1;g}`.
3. Reset and hold P1 Start + P2 Start + Fire + Left from power-on. The trap runs once per attract cycle, about
   4 seconds in (frame 233): credits go to 2 (both $20EB and $20CC), and the held Start begins a game.

## Rerun

From the repo root:

```bash
python3 trapscan.py run invadpt2.zip --frames 400 --port0 02 \
    --hold start1+start2+fire+left@200-260 --watch 20eb --watch 20cc --break 419d
python3 scripts/trapdemo.py ROM_FOLDER --gif   # the GIFs above, and stills; needs Pillow, writes docs/img/
```

The first runs the 8080 emulator with one port-0 line high: credits 02 at frame 233 (the held 2P Start may then
spend them). More commands: [USAGE.md](USAGE.md#reproducing-the-findings).

## Prior art and sources checked

This list was written after the fact, from the sources the README names (its Prior art and Caveats) and the ones this doc already cites. It is not a log of searches made at the time.

Published, and not claimed here: the board check's reset half, in the [Arcade Museum forum thread](https://forums.arcade-museum.com/threads/taito-3-board-space-invaders-part-2-bad-shifter-causes-resets.504475/) (2022) and the [UKVAC thread](https://www.ukvac.com/forum/threads/taito-3-pcb-invaders-boardset-resetting.75648/); Taito's schematics, from robotron-2084.co.uk (Dave2084); and the notes in MAME's driver (tied low on the schematic).

Not found in the sources checked: the credit trap behind the same check, armed by exactly one line wrong (README, Prior art). Neither thread mentions it.

Sources: those pages, plus Computer Archeology, 6502disassembly.com and the arcade history databases, as the README's Caveats name them. TCRF: The Cutting Room Floor doesn't permit automated access. Its pages were consulted earlier, before TCRF's policy on automated access was known, and were not rechecked.

## Caveats

- Results from this repo's 8080 emulator, not MAME and not real hardware.
- Which real boards had one of the input lines high is unknown. MAME leaves them low (Taito's wiring), so the trap is
  off there unless you poke the flag; the GIF forces the line high in the emulator. If you have a genuine or bootleg
  Part II board: are port 0 bits 1 and 3 (both grounded on Taito's schematic) really tied low on yours, and how is
  that link made? Does the combo work? An issue on this repo with the answer would settle it.
