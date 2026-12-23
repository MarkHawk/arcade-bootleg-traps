# Cosmic Alien (Universal, 1979) – a check of the drawn name that disables the player's gun

[Back to the README](../README.md)

MAME sets `cosmica1` (first version), `cosmica`, `cosmica22`, `cosmica23` (version II) and `cosmica2a` ("early version
II?"). One Z80. Addresses are CPU addresses in `cosmica1` unless a set is named. MAME 0.285. MAME has no set of this game
marked as a bootleg.

## In short

**★ New (limited search):** once the title is drawn, Cosmic Alien reads the maker's name back off the screen. The first
version looks at one letter, the **U of UNIVERSAL**. Version II looks at **all nine letters**. If they are wrong, the
game starts normally but **the player's gun never fires**.

<img src="img/cosmica1-gun-pair.gif" width="720" alt="Cosmic Alien, genuine on the left and a patched copy on the right: the genuine side shoots invaders and scores 170, while the copy's gun never fires and its score stays at 0">

*Left: genuine `cosmica1`. Right: a copy we patched, with the U of UNIVERSAL changed to T (one byte). Same inputs on
both sides, nothing poked. Frames 4,200 to 5,400: at the end the genuine side has 170 points and the copy, whose gun
never fires, has 0. In MAME.*

## The check

| | First version (`cosmica1`) | Version II (`cosmica`) |
|---|---|---|
| Kind | name check: the drawn picture, not the text | the same |
| Routine | `$08BB` | `$0909`, calling `$099A` nine times |
| What it reads | five screen bytes of the U: `$4F46`, `$4F66`, `$4F86`, `$4FA6`, `$4FC6` | all eight drawn bytes of each letter, from `$4A86` |
| Compared with | five values written into the code | the letter shapes in the ROM's own font |
| When | once, after the title is drawn (frame 928) | the same (frame 930) |
| Flag | bit 7 of `($404E)` | the same |
| Penalty | the launch of the player's shot is skipped (`$0CBA`): the gun is dead | the same, at `$0D27` and `$0D42` |

Both checks read the picture, so in the first version a change to the letter's shape would trip the check as well as a
change to the text. Interpretation: version II compares with its own font, so there a changed font would pass and
only changed text would fail.

The title has to finish drawing. If a coin goes in before that, the check doesn't run and nothing shows.

## The other sets

`cosmica22`, `cosmica23` and `cosmica2a` carry the version II check (in `cosmica2a` the letters are read from `$4F06`).
This is from their code; they were not run. MAME's driver calls `cosmica2a` an intermediate step between the two versions.

Cosmic Monsters (`cosmicmo`, `cosmicm2`) is a relative of Space Invaders, not of this game.

## In MAME

Nothing was poked. Both sides of each row had the same inputs.

| Set | Copy | Genuine | Copy |
|---|---|---|---|
| `cosmica1` | U changed to T | fires | flag set at frame 928; no shot is ever launched |
| `cosmica1` | U still wrong, and the five wanted bytes changed to suit | fires | fires exactly as the genuine set, no flag |
| `cosmica1` | one spare byte changed, name intact | fires | fires as the genuine set |
| `cosmica` | U changed to T | 24 shots in 7,000 frames | flag set at frame 930; no shots |

The second row shows that the drawn letter is the cause. No ROM sum with an effect was seen in this game.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `cosmica1` with the byte at `$0998` changed to `$14` (offset `$0198` of `2.e4`). For version II, change
   `$0A0D` in `cosmica` to `$14`.
2. Let the title finish drawing, then insert a coin and start.
3. Press fire: nothing leaves the gun.

## Prior art and sources checked

Published, and not claimed here:
- Nothing about this check. MAME 0.285's driver source, [`cosmic.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmic.cpp), does not mention it.

Not found in the sources checked (limited search): the check of the drawn name in either version, and the dead gun as its penalty. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`cosmic.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Nothing was poked.
- `cosmica22`, `cosmica23` and `cosmica2a` are code only.
