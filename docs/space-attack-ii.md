# Space Attack II (Video Games UK bootleg, 1980) – a whole-ROM sum inherited from Super Invaders that resets the game

[Back to the README](../README.md)

MAME sets `spaceat2` (Space Attack II, "bootleg (Video Games UK)"), `sinvzen` (Super Invaders, Zenitone-Microsec) and
`invader4` (Space Invaders Part Four, a bootleg of Space Attack II). Intel 8080. Addresses are CPU addresses in `spaceat2`
and are the same in `sinvzen`. MAME 0.285.

## In short

MAME's driver already lists Space Attack II as a bootleg of Super Invaders (see
[Prior art](#prior-art-and-sources-checked)). **★ New (limited search):** the game slowly sums its own **whole 8 KB ROM**.
If the sum is wrong, after about 4.5 minutes the screen fills with stripes and the game resets.

This is a ROM sum, **not a name check**. And **the bootleg did not add it: it came with Super Invaders.** The bootleg only
updated the byte the sum is compared with, to suit its own changes. **Who wrote the check is not known.**

<img src="img/spaceat2-reset-pair.gif" width="720" alt="Space Attack II, genuine on the left and a patched copy on the right: the genuine game plays on while the copy fills with stripes, then restarts at the title page with the score, high score and credits at zero">

*Left: the untouched `spaceat2`. Right: a patched copy we made, with one spare ROM byte changed (`$0C47`). Same inputs on
both sides, nothing poked. Frames 16,080 to 17,040: the sum fails at frame 16,299 and the screen fills with stripes, then
the game resets at frame 16,553 and the score, high score and six credits are lost. In MAME.*

## The check

| Item | Where |
|---|---|
| Kind | ROM sum |
| Routine | `$19A0`, reached from `$0F40`, one byte a call |
| Range | `$1FFF` down to `$0000`: the whole 8 KB, with its own wanted byte inside |
| Working values | sum in `($233B)`, pointer in `($2339)` |
| Compared with | the complement of the sum must be `$17` (the operand at `$19C3`) |
| Flag | none |
| Penalty | `$19CD` calls itself for ever; the stack runs over RAM and the game resets |

## Where it came from

| Set | The check |
|---|---|
| Super Invaders (`sinvzen`) | the same routine at the same address, wanting `$1B`, which is right for that ROM |
| Space Attack II (`spaceat2`) | the same, wanting `$17`, which is right for its own changed ROM |
| Space Invaders Part Four (`invader4`) | routine blanked and the code at `$0F40` replaced (from the code) |
| Space Invaders (`invaders`), the parent set in MAME | not there |

It was in no other set scanned. MAME's driver leaves open whether Super Invaders is licensed or a bootleg itself.

Interpretation: whoever changed `$1B` to `$17` knew the check was there.

## The bootleg

Space Attack II passes its own check: untouched, it finished the sum in MAME and played on. `invader4` can't fail it,
because the check is gone.

## In MAME

Nothing was poked. All the copies are ones we patched.

| Set | Copy | Result |
|---|---|---|
| `spaceat2` | one spare byte changed (`$0C47`) | sum fails at frame 16,299, stripes, then reset at 16,553 |
| `spaceat2` | a letter of TAITO changed, balanced in a spare byte | no reset; same pictures as the genuine set |
| `sinvzen` | the same spare byte changed | sum fails at frame 12,597, then reset at 12,851 |

The second row is what rules out a name check. The frame of the reset depends on the inputs.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:
1. Build a copy of `spaceat2` with `$0C47` changed to `$01` (offset `$0447` of `spaceatt.g`).
2. Insert a coin and play, or leave it running, for about five minutes.
3. The screen fills with stripes, and about four seconds later the game resets.

## Prior art and sources checked

Published, and not claimed here:
- That `spaceat2` is a bootleg of Zenitone-Microsec's Super Invaders, and `invader4` a bootleg of `spaceat2`: MAME 0.285's
  [`8080bw.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midw8080/8080bw.cpp), which also asks of `sinvzen` "licensed or bootleg?". It does
  not mention the sum.

Not found in the sources checked (limited search): the whole-ROM sum, the reset, and that it was carried over from Super Invaders with a new wanted byte. Sources checked: a short web search
(23 December 2026) and the comments in MAME 0.285's driver source (`8080bw.cpp`). The Cutting Room Floor doesn't permit
automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped sets.
- Nothing was poked.
- `invader4`'s blanked routine is from its code.
