# Exidy 440 games (Exidy, 1984–89) – each game refuses a settings chip that an earlier game has signed

[Back to the README](../README.md)

MAME sets `crossbow`, `cheyenne`, `combat`, `catch22`, `cracksht`, `claypign`, `chiller`, `topsecex`, `hitnmiss`, `hitnmiss2`, `whodunit`, `whodunit8`,
`showdown`, `showdown4`, `yukon` and `yukon1`. Main CPU: a 6809. Addresses are the main CPU's. Bits are counted from 0. Results are from MAME 0.285 with ROMs from
0.277 sets. No set on this board is marked as a bootleg in MAME.

## In short

Exidy sold a run of games on one board, so an old game could be turned into a new one by changing the ROMs. Exidy's program checks for that.

**Previously known:** a check of the board's **wiring**, and protection chips on three games (MAME's `exidy440.cpp`). There is also a second error, set off by
the **settings chip** that keeps the high scores. The Cutting Room Floor has cheats for five games (Cheyenne, Combat, Crackshot, Clay Pigeon and Top Secret) that write
the bytes 01, 02, 03 and 04 into the chip to raise that error, and it shows the odd messages that can follow, most of them to someone called Benny. **A blank chip clears the error:**
in an [Arcade Museum forum thread](https://forums.arcade-museum.com/threads/exidy-crossbow-pcb-owners-please-confirm-blue-jumper-wire-locations.444809/#post-4001204) (May 2019), two owners cleared "error 0" on Chiller conversions, one by
erasing the settings chip and one by overwriting it. They did not know why it worked.

**★ New (limited search):** where those bytes come from, and what that means for a real board. They are the **signature of an earlier game**, Crossbow. Each game up to
Who Dunit signs its chip, and later games refuse a chip signed by certain earlier ones. **So an owner who fits new ROMs and corrects the wiring can still be locked out by the
old chip**, with nothing tampered with. A hidden switch line releases the lock and wipes the scores.

**★ New (limited search):** in 14 of the 16 sets the **year in the copyright notice is part of the program**. The game turns it into a jump to the wiring check.

<img src="img/claypign-chip-pair.gif" width="720" alt="Clay Pigeon, on the left with its own settings chip going through its tests to the title and demo, on the right the same ROMs with a chip signed by Chiller, stopped at HARDWARE DOWN: ERROR A">

*Left: `claypign` with its own settings chip. Right: the same ROMs with the chip contents that `chiller` leaves after its first start. No input on
either side, nothing poked. The left side passes its tests and reaches its demo; the right side stops at ERROR A. In MAME.*

## Which lock do you have?

Both locks show the same `HARDWARE DOWN` screen. Only the last character differs.

| Game | Wiring error | Settings chip error |
|---|---|---|
| Cheyenne | 5 | **7** |
| Combat, Catch-22 | 1 | **3** |
| Crackshot | W | **Y** |
| Clay Pigeon | N (also its protection chip) | **A** |
| Chiller | R | **O** (the letter; it looks like a zero) |
| Top Secret | H | **L** |
| Hit 'n Miss 2.0 and 3.0 | H | **E** |
| Who Dunit 8.0 and 9.0 | H | **E** |

The wiring is always checked first. A board with both faults shows the wiring error, and the second error appears only once the wiring is right. Crossbow, the
first game, has neither lock. Showdown and Yukon do not look for old signatures.

**What clears the settings chip error: a blank chip.** It is the 2804 at location B11. In MAME, a chip filled with `$FF` or with `$00` started every
one of the 11 locked sets without an error: the game reports that the chip is initialised, waits for Start and carries on. **Owners report it working for Chiller (see [In short](#in-short)); for the other
games it has been tried in MAME only.** Their practical tip: if a burner cannot erase the 2804, write it full of `$FF`. A blank chip loses the high scores and the gun alignment, and does nothing for a wiring error.

## The settings chip lock

Each signature is four bytes, written into the chip the first time a game starts on it. Crossbow's four bytes were already published, as a cheat that raises the error
(only the first byte for Cheyenne and Combat). That they are a signature, and the rest of this table, come from the ROMs.

| Signature (value at chip address) | Signed by | Stops |
|---|---|---|
| `$01` at `$000`, `$02` at `$028`, `$03` at `$1C2`, `$04` at `$1FF` | Crossbow | every later game up to Who Dunit |
| `$05` at `$003`, `$06` at `$02D`, `$07` at `$1D6`, `$08` at `$1FD` | Cheyenne | Combat, Catch-22 and all later ones up to Who Dunit |
| `$41` at `$004`, `$71` at `$02F`, `$52` at `$1F4`, `$3D` at `$1CC` | Combat, Catch-22 | Crackshot and all later ones up to Who Dunit |
| `$79` at `$005`, `$57` at `$030`, `$4C` at `$1FE`, `$5D` at `$1CD` | Crackshot, Hit 'n Miss | Chiller, Clay Pigeon, Top Secret, Who Dunit |
| `$56` at `$006`, `$69` at `$02E`, `$63` at `$1D1`, `$74` at `$1F6` | Chiller | Clay Pigeon |

- Clay Pigeon, Top Secret and Who Dunit sign the chip too, but no game stops for their signatures alone. Top Secret objects to Chiller's only if Clay
  Pigeon's is there as well.
- Cheyenne, Combat and Catch-22 look at the first byte only. The later games want all four.
- Combat and Catch-22 share a signature, and so do Crackshot and Hit 'n Miss, so those pairs accept each other's chip.

### The hidden release

While the error is on the screen, the program watches spare switch lines that the game does not use. If exactly the right one closes, the lock opens.

| Games | Port | Line to close |
|---|---|---|
| Cheyenne | `$2B03` | bit 0 |
| Combat, Catch-22 | `$2E80` | bit 3 |
| Crackshot, Hit 'n Miss | `$2E80` | bit 1 |
| Chiller, Clay Pigeon, Top Secret | `$2E80` | bit 2 |
| Who Dunit | `$2E80` | bits 2 and 3 together |

The line must be open at power-on. These are lines the wiring check wants open, so closing one too early gives the wiring error instead.

What follows, in order:

1. A greeting, or a note about the chip, appears under the error.
2. The game wipes the old signature, the ten sets of initials, the scores and the gun alignment, writes its own factory table and signs the chip.
3. It shows `E2 PROM INITIALIZED` and waits for Start (any button on Top Secret), for as long as it takes.
4. After Start, most games go black and run their power-on tests. It looks like a restart, but the program carries on from where it was. Cheyenne, Combat and
   Catch-22 open the `MANUAL DIAGNOSTICS` menu instead.

<img src="img/combat-greeting.gif" width="720" alt="Combat stopped at HARDWARE DOWN: ERROR 3, then HELLO, BENNY! HOW ABOUT A GAME? appears, then E2 PROM INITIALIZED and PRESS START BUTTON TO CONTINUE">

*`combat` with the chip contents that `crossbow` leaves. The hidden line is closed at frame 600. MAME has no name for that line, so a script wrote it into the
input recording; the game read it through its normal port, and nothing was poked. **Exidy's old service telephone number is covered** in every frame. In MAME.*

### The greetings

| Game | Text after release |
|---|---|
| Cheyenne | GREETINGS!... PROFESSOR FALKEN / WOULD YOU LIKE TO PLAY A GAME? |
| Combat | HELLO, BENNY! / HOW ABOUT A GAME? |
| Catch-22 | HI BENY! / HOW ABOUT A GAME? |
| Crackshot | HELLO, BENY! / IS THE TRUCK HERE YET? |
| Clay Pigeon | CIAO, BENY! / WHERE ARE THOSE PARTS? |
| Top Secret | WHERE'S BENY / GONE? |
| Chiller | only the title, CHILLER |
| Hit 'n Miss | 2804 @ LOC. B11 / IS NOW RESET |
| Who Dunit | 2804 @ LOC. B11 / SHOULD BE REPLACED |

**Who is Benny?** The ROMs do not say. The name is spelled BENNY once and BENY four times. No staff page on the board lists one. The initials BNY are in the
factory score tables of Clay Pigeon, Chiller and Top Secret, among initials that match names on the staff pages. Interpretation: BNY is Benny, someone the team knew. The
lines about a truck and parts suggest supplies or repairs. Cheyenne's text is a line from the film WarGames.

Interpretation: the release was there for Exidy or for an approved conversion. Nothing in the ROMs says so.

## The year that is a jump

At power-on the game copies its notice, `COPYRIGHT (C) 1985 EXIDY`, to RAM. It then adds a number to each of the four year digits, and **runs the result**. The 1 becomes
"do nothing", the 9 becomes "jump", and the last two digits become the address. The address is the start of the wiring check.

So nothing compares the notice with a correct copy. Change the year, and the jump lands in the wrong place.

- **A wrong last digit:** the board stops at power-on, with a blank or frozen screen, or with the wiring error on a board whose wiring is right. Which one depends only on
  where the jump happens to land.
- **Some digits pass.** Games dated 1985 or 1989 accept any odd last digit, and games dated 1986 accept a 2 or a 6. The sums ignore some of the digit's bits.
- **The maker's name is not used.** With EXIDY changed and the year left alone, the game reports the ordinary ROM error and Start continues.

It is in every set except `crossbow` and `cheyenne`. For example, in `combat` the notice is at `$9AB1`, the sums at `$9A7B` and `$9A92`, and the jump goes to `$9947`.

Interpretation: a copier who only changed the date would break the board, and would find no comparison to remove.

## The protection chips

These are known, from MAME's driver: Clay Pigeon wants `$76` from a chip at `$2EC3`, and Showdown and Yukon read a logic chip in bank 0. In MAME, an altered
expected value gives `ERROR N` in Clay Pigeon, `FAULTY EPLD 'SHOWDOWN'` in Showdown and `DEFECTIVE P/N 24-0035-00` in Yukon.

## In MAME

| Test | Result |
|---|---|
| 11 sets, each on an earlier game's own chip contents | the settings chip error, every time |
| the same, hidden line closed at frame 600 | released, every time |
| the same, line left open | still locked, chip untouched |
| Combat, a wrong line closed | still locked |
| one spare line closed from power-on (nine games), chip signed by Crossbow | the wiring error, every time |
| Crackshot's chip with Chiller's ROMs, wiring right | `ERROR O` |
| Chip all `$FF`, then all `$00`, all 11 sets | no error |
| Last digit of the year made 8, 14 sets | 13 stop at power-on; `showdown4` can't be judged, because MAME already stops it with a message of its own |
| 1987 in Crackshot, 1983 in Combat, 1987 in Showdown, 1982 in Clay Pigeon | all run, after the ordinary ROM error |
| 1984 in Crackshot, 1987 in Clay Pigeon | both stop |
| EXIDY changed in Combat | runs, after the ordinary ROM error |

## Rerun

The scripts for this page are kept outside this repo for now, so there is no demo script here. By hand:

1. The lock: run `crossbow` in MAME until it says PRESS START BUTTON TO CONTINUE, and quit. Copy the file `nvram/crossbow/nvram` to `nvram/combat/nvram` in MAME's folder. Run
   `combat`: it stops at ERROR 3.
2. The blank chip: delete `nvram/combat/nvram` and run `combat` again. It sets up a new chip, asks for Start and runs.
3. The year: `python3 scripts/patchzip.py ~/roms combat 1a:1ac2:35:38` builds a copy dated 1988, alone in its own folder. Run `combat` through `scripts/mame.sh` with that folder
   as the only `-rompath`: it stops. With `33` in place of `38` (1983) it reports a ROM error, and Start continues.

MAME's menus have no name for the hidden line, so it cannot be closed by hand there.

## Prior art and sources checked

Published, and not claimed here:
- The wiring check, its error codes and the board changes behind them, and the protection chips of Clay Pigeon, Showdown and Yukon: MAME 0.285's
  [`exidy440.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/exidy/exidy440.cpp).
- The settings chip error and the messages in five games, Cheyenne, Combat, Crackshot, Clay Pigeon and Top Secret: The Cutting Room Floor. Its first cheat writes 01, 02, 03 and
  04 to the chip at `$000`, `$028`, `$1C2` and `$1FF` (only the first byte for Cheyenne and Combat), which brings up the error. For Top Secret at least, a second cheat blanks
  two pieces of the program to force the message. This is as summarised in web search results, December 2026; the pages themselves were not opened.
- Owners' reports of these errors on converted boards: three Arcade Museum forum threads, listed under [Caveats](#caveats).
- In an [Arcade Museum forum thread](https://forums.arcade-museum.com/threads/exidy-crossbow-pcb-owners-please-confirm-blue-jumper-wire-locations.444809/#post-4001204) (May 2019), read in full,
  two owners cleared "error 0" on Chiller conversions, one by
  erasing the settings chip and one by overwriting it. They did not know why it worked. Their practical tip: if a burner cannot erase the 2804, write it full of `$FF`.

Not found in the sources checked (limited search, December 2026): that the published bytes are an earlier game's signature; the table of which game signs and which refuses;
the switch line that releases it; and the copyright year used as a jump.

## Caveats

- MAME 0.285, emulation only, not real hardware. Owners report the blank chip cure working for Chiller; for the other games it is shown in MAME only.
- MAME does not name the release lines on the gun games. A script wrote them into the input recordings. How they are wired on a cabinet was not looked at.
- The copies with a changed year or name, and with changed expected chip values, are ones we made. They are not dumped bootlegs.
- No bootleg of these games is known in MAME. Owners do report errors that match the tables above:
  - Cheyenne ROMs on a Crossbow board: [error 5, then 7](https://forums.arcade-museum.com/threads/convert-crossbow-pcb-to-cheyenne.373470/). In MAME that pair gives 5 with the
    wiring wrong and 7 with it right.
  - Chiller ROMs on Crackshot boards: "error 0", in [one thread](https://forums.arcade-museum.com/threads/exidy-440-board-conversion.173375/) and
    [another](https://forums.arcade-museum.com/threads/chiller-error-0.437167/). In MAME that pair gives the letter O.

  Interpretation: the 7 and the "0" are probably this lock. The three threads above were seen as search summaries only, December 2026; the pages themselves were not opened. The [May 2019 thread](https://forums.arcade-museum.com/threads/exidy-crossbow-pcb-owners-please-confirm-blue-jumper-wire-locations.444809/#post-4001204) has been read in full.
