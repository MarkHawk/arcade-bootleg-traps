# Cosmic Guerilla (Universal, 1979) – a self-check at game over that takes the player's money

[Back to the README](../README.md)

MAME sets `cosmicg` (Universal) and `cosmicgi` ("Spanish bootleg", Inder). TMS9980A CPU. Addresses are CPU addresses
in the program as MAME descrambles it. MAME 0.285. Nothing was run on a real board.

**Read this first.** MAME rewrites two bytes inside the check's routine, and **every penalty result on this page ran on
MAME's version**. With the bytes as dumped, the genuine game **stalls after a game over** (for about 74 minutes with no
coins), because the routine returns with a register, `R0`, not cleared. Whether real boards did this is not known: it
could be a bad dump or a fault in the game as sold. See [The two rewritten bytes](#the-two-rewritten-bytes-and-the-stall).

## In short

**★ New (limited search):** the self-check, its penalty, and that it causes the stall. The stall itself was already
known to MAME's developers ([MAME Testers 05237](https://mametesters.org/view.php?id=5237)).

At the end of every game, demo games included, Cosmic Guerilla sums its whole program. If the sum is wrong, then half
the time it sets the coin counter to `$FFFF`. **The player loses money.** It does not give free credits: the next coin
is swallowed, and a credit already paid for is lost with it.

**If you have an original board:** does it hang after a game over (the gun gone, the invaders standing still)? An issue
on this repo with the answer would help, and so would a fresh read of the ROM at `$1C00`.

<img src="img/cosmicg-selfcheck-pair.gif" width="720" alt="Cosmic Guerilla, genuine on the left and a patched copy on the right: after the first game over the patched copy's coin counter reads 65535, and its next coin gives no credit while the genuine side starts a game">

*Left: genuine `cosmicg`. Right: a copy we patched, with one byte that nothing but the sum reads changed (`$1ED8`, `00`
to `01`). Both run with MAME's two rewritten bytes. Same inputs on both sides; nothing poked. The counter in the
caption bar is read from RAM, in half credits. After the first game over it reads 65,535 (`$FFFF`) on the patched side.
The coin at frame 7,700 buys a game on the genuine side and nothing on the patched side; only the coin at frame 8,000
buys one there. In MAME.*

## The check

| Item | Where |
|---|---|
| Routine | `$1E8A`-`$1EBB`, entered by the branch at `$199C` |
| Summed | every 16-bit word at `$0000`-`$1FDD`, each plus its own address, into 16 bits |
| Compared with | zero |
| When | at the end of every game, including the attract demo games (about every 1,100 frames when idle). Not at boot; no delay or game count |
| On a mismatch | a random bit at `$00DE` decides: half the time the word at `$3C02` is set to `$FFFF` |

`$3C02` is the coin counter, in half credits. That write is the only direct effect. Drawing the random bit also moves
the random sequence on, so later play differs from the genuine game even when the coin toss goes the player's way.

## What the player loses

| State at the game over | What happens (1 coin, 1 game setting) |
|---|---|
| **No credit** | the screen looks normal and shows `CREDIT 0`. The next coin takes the counter from `$FFFF` to 1: no credit, and Start does nothing. The coin after that gives `CREDIT 1` |
| **One credit still banked** | the counter goes from 2 to `$FFFF`. The screen still shows `CREDIT 1`, but Start does nothing. The next coin leaves 1, shown as `CREDIT 0`: the banked credit and the coin are both lost |

No odd number appears on screen, because the count is redrawn only after a coin has been added. The other code that
reads the counter treats `$FFFF` as -1, the same as no credit (from the code). On the 2 coins 1 credit setting a coin
adds 1, so three coins would be needed for the first game (from the code; not run).

## The two rewritten bytes and the stall

MAME's driver changes two bytes of this routine before the game starts, and its comment calls the original a dummy
instruction.

| Address | As dumped | As MAME runs it | Effect of MAME's change |
|---|---|---|---|
| `$1E9A` | `mov R1,R1` | `mov R1,R0` | `R0` returns as 0 when the sum passes |
| `$1E9E` | `sbz 1` | `sbz >41` | the "Game Over" sound line stays high; the program's sum stays 0 |

The sum is 0 both as dumped and as rewritten, so it cannot show which is original.

**With the bytes as dumped** the routine returns with `R0` = `$1FDE`. The caller keeps its state in `R0`, so it skips
the set-up of a delay count and counts down from `$8000` (32,768) in place of 8. That is a very long stall, not a dead
lock:

- With no coins, the check ran at frame 3,267 and the count reached 0 at frame 270,190: about 74 minutes at 60 frames
  a second. It stalls again after the next game over.
- A coin put in during the stall is counted, and the countdown then runs at half the rate.
- Clearing `R0` as the routine returns (poked), or bypassing the branch at `$199C`, stops the stall.

The stall is in MAME Testers 05237, "Demonstration stops at end of 2nd loop" (2013). MAME's developers restored a
two-byte patch that cures it, fixed in MAME 0.240. The notes there call it a suspected bad dump, and then note that the
bootleg has the same bytes. Whether a real board stalls is not known.

## The bootleg

`cosmicgi` has `li R2,>8000` at `$199C` in place of the branch to the check, so the check is never entered: it was not
run in 9,000 frames with two games. It has the two bytes above as dumped, but never executes them.

With the branch put back (our patched copy), the check runs and **fails**, because the bootleg's program differs from
Universal's: the counter goes to `$FFFF` and the next coin is swallowed.

**Who replaced the branch is not known.** A MAME developer noted in
[bug 05237](https://mametesters.org/view.php?id=5237) that the ROM holding that address (`$1800`-`$1BFF`) looked like
an original Universal chip on the bootleg board, and the driver carries the comment "standard label but different
anyway?" beside it. So Universal may have switched the check off itself. In that range `cosmicg` and `cosmicgi` differ
in **6 bytes**: the four at `$199C`-`$199F` (the replaced branch) and two more, at `$1BDE` and `$1BE0`.

Interpretation: removing the branch cures both the stall that the dumped bytes give and the failing sum that the
bootleg's own changes give, so either could have been the reason. The bytes do not say which.

## In MAME

`cosmicg` against the patched copy (`$1ED8`), same scripted inputs, no memory pokes:

| Run | Genuine | Patched |
|---|---|---|
| one coin | every coin counts | game over at frame 7,077; counter `$FFFF` at frame 7,087; the next coin (frame 7,700) gives no credit |
| three coins | every coin counts | game over with one credit banked (frame 8,802); counter `$FFFF`; the next coin leaves `CREDIT 0` |

The stall runs used the stock driver, with the two dumped values written back into MAME's copy of the program from Lua
before the routine first ran.

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand, through
`scripts/mame.sh`, with a ROM folder that holds only the patched copy:

1. Build a copy of `cosmicg` with the byte at offset `$02D8` of `cosmicg8.bin` changed from `$00` to `$08`. The ROM's
   data lines are scrambled; this is the value the program reads as `$01` at `$1ED8`.
2. Insert a coin, press 1P Start and let the game end.
3. If the counter at `$3C02` reads `$FFFF` (half the time), the next coin gives no credit. If not, play another game.

## Prior art and sources checked

Published, and not claimed here:
- The freeze: [MAME Testers 05237](https://mametesters.org/view.php?id=5237).
- The two-byte patch that cures it, and the descrambling of the ROMs: MAME 0.285's
  [`cosmicg.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmicg.cpp).

Not found in the sources checked (limited search): the self-check, its penalty, that it causes the stall, and the
replaced branch in `cosmicgi`. Sources checked: MAME's driver source (0.285 `cosmicg.cpp`) and MAME Testers 05237. No
wider web search was made. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- Every penalty result ran on MAME's two rewritten bytes.
- The patched copies are ones we made. They are not dumped bootlegs.
- The GIF and the penalty runs poke nothing. One stall test poked `R0` to show the cause.
- The random bit means a single game over fails only half the time.
- The 2 coins 1 credit setting was not run.
