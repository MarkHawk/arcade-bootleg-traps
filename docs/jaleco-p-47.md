# P-47 (NMK / Jaleco, 1988) – a sum that checks the sum

[Back to the README](../README.md)

MAME sets `p47`, `p47a`, `p47j`, `p47je` (Jaleco) and the bootleg `p47bl`. One 68000 for the game and one for the sound. Addresses are CPU addresses in `p47`. MAME
0.285, ROMs from 0.277 sets.

## In short

**★ New (limited search):** P-47 adds up its whole program at switch-on, and stops at a black screen if the [sum](../README.md#terms-used) is wrong. When Start is pressed, a second
sum checks the code of the first. If that has been touched, **Start does nothing**.

<img src="img/p47-start-pair.gif" width="720" alt="P-47 after the same coin and Start, genuine on the left and a patched copy on the right: the genuine game is in its first stage, while the copy is still on the title with CREDIT 1">

*Left: genuine `p47`. Right: a copy we patched, with one byte of the first sum's code changed and the sum put right again. The same coin
and Start on both sides, nothing poked. The copy keeps the credit and stays on its title. In MAME.*

## The check

- **At switch-on:** the code at `$117C` adds up every word from `$00000` to `$3FFFF`. The total must be 0. If it isn't, the game never reaches its title.
- **At Start:** a second sum covers `$117C` to `$1265`, the first check's own code. It must be `$0424`. If it isn't, the game goes back to its title, and the credit is
  not used.

A copier who only switched the first check off would get a game that takes money and can't be started.

## The bootlegs

`p47bl` has the same main program, byte for byte, so both sums pass.

## In MAME

Same inputs on both sides of each test, nothing poked:

| Copy | What was changed | Result |
|---|---|---|
| A | one unused byte | after the page of switch settings the screen goes black and stays black |
| B | one byte of the first check's code, and one unused byte to put the first sum right | title and coin work; Start does nothing |

<img src="img/p47-boot-pair.gif" width="720" alt="P-47 after switch-on, genuine on the left reaching its title, and a patched copy on the right with a black screen">

*Left: genuine `p47`. Right: copy A. No Start is pressed on either side, and nothing is poked. The copy never reaches its title. In MAME.*

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. Build copy A, alone in its own folder: `python3 scripts/patchzip.py ~/roms p47 p47us3.bin:4800:00:01`. For copy B: `python3 scripts/patchzip.py ~/roms p47 p47us1.bin:0916:ff:fe,4800:00:01`
2. Run `p47` through `scripts/mame.sh` with the printed folder as the only `-rompath`.
3. Copy A stops at a black screen. On copy B, put a coin in and press 1P Start: nothing happens.

## Prior art and sources checked

Published, and not claimed here:
- The board and sets: MAME 0.285's [`megasys1.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/megasys1.cpp).

Not found in the sources checked (limited search): the two sums, the black screen and the dead Start. A limited search was made on 26 December 2026: the web and MAME's driver
source. The Cutting Room Floor doesn't permit automated access, so its pages were not opened for this repo.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- The patched copies are ones we made. They are not dumped bootlegs.
- Only `p47` was patched and run. The other sets are from the code.
