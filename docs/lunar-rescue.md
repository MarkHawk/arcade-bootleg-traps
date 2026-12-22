# Lunar Rescue (Taito, 1979) – a hidden credit routine, armed when the copyright line is altered

[Back to the README](../README.md)

MAME set `lrescue`. One 8080, Space Invaders-style I/O. ROM map: lrescue.1–.4 at $0000–$1FFF, lrescue.5–.6 at
$4000–$4FFF. Work RAM $2000–$23FF, video RAM $2400–$3FFF. Addresses are CPU addresses in `lrescue`. The results are
from this repo's 8080 emulator, not MAME, with ROMs from MAME 0.277 sets; the MAME steps under [In MAME](#in-mame)
reproduce them.

## In short

Lunar Rescue hides a routine in its extra ROM at `$4000` that sets the credit count to **3** when P1 Start + Fire +
Right are held in attract mode. It only works while an "armed" flag is set, and the game clears that flag each time
the title screen draws "© TAITO CORPORATION" correctly: it reads three bytes of screen memory *inside the letters of
"TAITO"*. So on a genuine board the routine is dead within seconds. If a bootlegger changed the copyright line, which
they routinely did to sell copies under another name, the flag stays set and the combo gives free games. Three real
bootlegs do exactly that in the emulator ([The bootlegs](#the-bootlegs)). None of this was found in the sources
checked.

| Genuine `lrescue` | Bootleg `desterth` (Destination Earth) |
|---|---|
| <img src="img/lrescue-genuine.gif" width="360" alt="lrescue, buttons held then released: the credit counter stays at 0"> | <img src="img/lrescue-desterth.gif" width="360" alt="desterth, buttons held then released: the credit counter goes to 03"> |

*In this repo's 8080 emulator, not MAME. Same buttons (P1 Start + Fire + Right) held in the attract demo, then released once the credit counter changes. Genuine: nothing. Destination Earth (a real bootleg set, unedited): 3 credits. Nothing poked. Made with `scripts/trapdemo.py --gif`.*

## The Taito traps at a glance

| Game | Secret combo (attract mode) | Gives | Armed when… |
|---|---|---|---|
| **Lunar Rescue** | P1 Start + Fire + Right | 3 credits | the "© TAITO CORPORATION" text on the title screen has been altered |
| **Space Invaders Part II** | P1 Start + P2 Start + Fire + Left | 2 credits | one of two unused input lines on the board reads high (i.e. it isn't running on the expected hardware) |
| Space Invaders Part II, second trap | P1 Start + P2 Start + Fire + Right | nothing (bug) | the game's own ROM has been patched |
| Space Invaders (1978; MAME's `invaders`, the Midway set) | none | – | no trap, just the known "TAITO COP" easter egg |

Combos must be exact: the other buttons have to be released, or nothing happens. Part II's traps are on
[their own page](space-invaders-part-ii.md).

## Credits

- Credit count: **$20EB** (BCD, capped at 9).
- Normal writers: coin in the interrupt routine ($0038), coin while music plays ($4DA9),
  start deducts 1 or 2 ($00B2), RAM init at reset (from ROM table $1AA3).
- **Hidden writer: $47E9**, which sets credits to **3**.

## The routine ($47D8)

The game keeps its credit count in RAM at `$20EB`. Besides the normal coin and start-button code,
there's one more place that writes it, tucked into the extra ROM at `$4000`:

```
47D8  call $037C        ; read player-1 controls (port 1)
47DB  ani  $76          ; keep bits 1,2,4,5,6
47DD  cpi  $54          ; need: Start1(b2) + Fire(b4) + Right(b6), with Left(b5) and Start2(b1) released
47DF  rnz
47E0  mvi  l,$ED        ; HL = $20ED "armed" flag, built in two halves, so "$20ED" never appears in the code
47E2  mvi  h,$20
47E4  mov  a,m / ana a
47E6  rz                ; not armed -> do nothing
47E7  dcx h / dcx h     ; -> $20EB credits
47E9  mvi  m,$03        ; credits = 3
```
Called once per loop from the attract-mode demo loop ($474E–$478F, call at $4760): it runs on every pass of the
attract-mode demo.

## The arming condition ($4686)

- The flag at `$20ED` is set to 1 at power-up (RAM init table).
- Each time a title screen draws "© TAITO CORPORATION", $4686 checks three bytes of
  screen memory inside the word "TAITO" ($2B47=$7F, $2C47=$44, $2E27=$40), comparing them with what they should be.
  If they match, $20ED is cleared and the trap is dead.
- So the combo only works if the copyright line has been **changed** (e.g. a bootleg relabelled
  with another company's name). In this repo's 8080 emulator, a genuine `lrescue` disarms the trap 2.6 seconds after
  switch-on (frame 156) and never fires it; no real board was tested.
- A second check at $46A0 (called from $43D0 during play) sums another column of that text
  and diverts to $0362 if it's wrong. This looks like more anti-bootleg logic.

## In this repo's 8080 emulator

Inputs held for ~100 frames during the attract demo:

| ROM | Inputs held | Result |
|---|---|---|
| Genuine | Start1 + Fire + Right | nothing; flag cleared at frame 156 |
| One "TAITO" letter altered | Start1 + Fire + Right | credits set to 3, the held Start then starts a game → 2 left |
| Altered | Start1+Right, Fire+Right, Start1+Fire | nothing |
| Altered | combo + Left, or combo + Start2 | nothing (they must be released) |

## The bootlegs

Three real bootlegs left the trap live, so the combo gives 3 credits on each in the emulator: Destination Earth
(`desterth`), Escape from Mars (`escmars`) and Moon Lander set 2 (`mlandera`). Rescate Lunar (`resclunar`) patched
the trap out, and Moon Lander set 1 (`mlander`) blocks it by ignoring the controls while the game is idle. Every set,
with the patches: [bootleg-results.md](bootleg-results.md).

## In MAME

These MAME steps reproduce the emulator's results:

1. Debugger: `bpset 47e9` – genuine set never hits it.
2. Simulate the bootleg: the copyright check runs on **both** title screens (frames ~156 and ~496),
   so set `b@20ed=1` after the second one (~10 s from power-on). When the attract demo starts
   (~27 s), hold P1 Start + Fire + Right. Credits jump to 3.

## Rerun

From the repo root:

```bash
python3 trapscan.py run lrescue.zip --poke 20ed=1@600 --hold start1+fire+right@1600-1700 --watch 20eb
python3 scripts/trapdemo.py ROM_FOLDER --gif   # the GIFs above, and stills; needs Pillow, writes docs/img/
```

The first command arms the flag after the title screens and holds the combo in the 8080 emulator; the credit count
`$20EB` goes to 3. More commands: [USAGE.md](USAGE.md#reproducing-the-findings).

## Prior art and sources checked

This list was written after the fact, from the sources the README names (its Prior art and Caveats) and the ones this doc already cites. It is not a log of searches made at the time.

Not found in the sources checked: the credit routine at `$47D8`, its arming by the copyright check, and that it pays out on real bootlegs (README, Prior art).

Sources: Computer Archeology, 6502disassembly.com and the arcade history databases, as the README's Caveats name them. TCRF: The Cutting Room Floor doesn't permit automated access. Its pages were consulted earlier, before TCRF's policy on automated access was known, and were not rechecked. The other docs and results are linked above: [bootleg-results.md](bootleg-results.md).

## Caveats

- Results from this repo's 8080 emulator, not MAME and not real hardware; no real board was tested.
- The bootleg is simulated on the genuine set by altering one letter of "TAITO" (or by setting the flag); the three
  bootlegs that pay out were run unedited.
- "Right" means bit 6 of input port 1, the standard Space Invaders wiring.
