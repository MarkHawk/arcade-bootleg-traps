# Hidden credits and messages in the games' own code

[Back to the README](../README.md)

These are not anti-copy checks. They are messages the original programmers hid in the same ROMs, found while looking for
the checks. Each is drawn by real code behind a trigger that a player's inputs can reach, which separates them from text
that is only left in the ROM. For the one kept in Kramer's Draw Poker, see
[the Kramer legend](kramer-draw-poker.md); for Return of the Invaders' staff credits, see
[its section](return-of-the-invaders.md#hidden-staff-credits). The two below are Taito's Super Speed Race Junior (1985)
and Exidy's Fire One (1979). MAME 0.285, ROMs from 0.277 sets. Hex is written with a `$` prefix.

## In short

- **Super Speed Race Junior** (Taito, 1985, `ssrj`) hides a **DEVELOPMENT STAFF roll**: Junji Yarita, Akira Iwai, Hiroshi
  Tina, Takashi Kuriyama, Johnny Ankoba, Naoto Yagishita and Hisayoshi Ogura. It is drawn only at the end of a game, when
  the credits are 0 and a hidden counter equals exactly 3. The counter counts vehicles that were side-bumped exactly seven
  times each.
- **Fire One** (Exidy, 1979, `fireone`) has a table of fifteen high-score initials that each trigger a message: greetings
  for the makers (DBR, TZM, SKO, SKT), production credits (TMI), and jokes (DOG, CAT, COW and rude words). The five name
  entries only work if **Button 2 is held through the check after the initials are entered**.
- Proof for both is **a recording of legitimate inputs, assembled by script** (see below). Playback pokes nothing. Neither
  has been done by hand yet.
- Already published: `history.dat` gives Super Speed Race Junior's ROM address only (context, not the egg), and the
  Atari Compendium lists Fire One's messages. The bump-count trigger, the Button 2 condition and the TMI trigger were not found
  in the sources checked.

An egg here is something a player's action triggers; ROM text, a dat-file address or a driver comment is context, not the egg.
**New egg** means no earlier report of it appearing in play; **New trigger** means it was reported before but its steps were
never published or were incomplete; **Known** means the steps were published.

| Game | Egg | Egg status | What was known before, and where |
|---|---|---|---|
| Super Speed Race Junior | DEVELOPMENT STAFF roll | **★ New egg** (limited search) | the text's address only (`history.dat`; the Arcade Database repeats it with the names) |
| Fire One | DBR, TZM, SKO, SKT greetings | **★ New trigger** (limited search) | the messages are listed on the Atari Compendium as initials messages, with no Button 2 hold |
| Fire One | TMI production credits | **★ New trigger** (limited search) | the credits text is listed on the Atari Compendium; the TMI entry and the Button 2 hold are not given. The cautious label: the Compendium page was not re-read, so a report of the credits appearing in play cannot be ruled out |
| Fire One | DOG, CAT, COW, GOD, RAT, DEI, SEX and the rude-word jokes | **Known** | listed on the Atari Compendium with initials entry as the trigger (not replayed here except DOG) |
| Return of the Invaders | hidden staff credits | **★ New egg** | the names as ROM text only (MAME driver); see [its page](return-of-the-invaders.md#hidden-staff-credits) |

<img src="img/ssrj-staff-roll.gif" width="360" alt="Super Speed Race Junior game-over screen with the DEVELOPMENT STAFF roll scrolling up: PRODUCE Junji Yarita, HARD WARE Akira Iwai, SOFT WARE Hiroshi Tina, Takashi Kuriyama, Johnny Ankoba, SOUND Naoto Yagishita, Hisayoshi Ogura">

*Super Speed Race Junior in MAME: the staff roll at the end of a game with no credits left, from a recording of
legitimate inputs assembled by script (coin recorded live; pedal, DIP and steering written into the file); playback pokes
nothing. Difficult DIP, Type 1 controls (course 4); three slot-2 vehicles bumped exactly seven times each. This is an
every-second-frame copy of the original capture, reduced to 64 colours. Not yet done by hand.*

## Super Speed Race Junior (Taito, 1985)

**The code.** The roll is drawn by the routine at `$3A39`, whose only caller is the game-end screen code at `$1165`. It holds
12 records (screen address, attribute, text): "DEVELOPMENT STAFF", "<PRODUCE>", "JUNJI YARITA", "<HARD WARE>", "AKIRA IWAI",
"<SOFT WARE>", "HIROSHI TINA", "TAKASHI KURIYAMA", "JOHNNY ANKOBA", "<SOUND>", "NAOTO YAGISHITA" and "HISAYOSHI OGURA".
Nothing else loads the routine or its table. The game-end code scrolls it for about 512 frames.

**The gate** (`$10E8-$10F4`): the roll is drawn only if the credit counter `$E160` is 0 **and** `$E2E8` equals exactly 3.
Otherwise the code jumps on to the normal return to attract.

- `$E2E8` is written in one place, an `INC` at `$235E`, run when object slot 2 (another vehicle) leaves the screen and
  `$E2E9` is exactly 7. `$E2E9` is then cleared.
- `$E2E9` counts side contacts with that slot-2 vehicle, one per push. The push timer `$E2DE` pushes the other vehicle sideways
  for about 104 frames, so bumps cannot come faster than that.
- Which slots appear depends on the course. At default DIPs (Normal difficulty, control type 1, which gives course 3) slot 2
  never appears, so **the roll cannot be earned at the default settings**.

**Steps** (classification: shown by a real trigger, as a DIP setting plus game state):

1. Set the Difficulty DIP to Difficult with Controls Type 1 (course 4), or any other setting that gives course 1, 4 or 6.
2. In one game, side-bump the same slot-2 vehicle **exactly 7 times** before it leaves the screen (a green motorcycle in the
   recorded run). Do this for **3 separate vehicles, and no more**: a fourth makes the count 4 and the roll is lost. Eight
   bumps on one pass do not count.
3. Let the game end with **no credits left**. The roll scrolls up before the title screen.

**How it was proved.** The proof is a recording of legitimate inputs, assembled by script: the coin was recorded live
through MAME's recorder; the pedal, the DIP and the steering were written into the recording file by script (MAME 0.285's Lua
`set_value` on this analogue pedal writes into the coin and tilt bits instead, so the pedal had to be written into the file). The
steering values came from a bot that read RAM to decide where to steer. On playback the only script reads memory and watches
writes: it sets no input and pokes nothing. Playback: `$E2E8` is 1 at frame 1855, 2 at 3187 and 3 at 5142, stays 3, and the
roll's first letter is written to `$C130` at frame 8362. Controls: the same recording with no steering never moves `$E2E8`
and never draws the roll in 15,000 frames; with default DIPs and `$E2E8` **poked** to 3 at frame 2000 the roll does appear at
the game end (frame 9466), so the difficulty setting only matters because it decides whether slot 2 is used.

## Fire One (Exidy, 1979)

**The code.** The initials table starts at `$302E`: three letter codes and a little-endian routine pointer per entry. After a
high-score entry, the routine at `$2FF0-$302D` reads the ranked record, checks fifteen entries and calls the match, which
prints inline text. Five of them first call `$3079`: if bit 6 of `(IX+7)` is clear, `$307E-$3082` discards the return
address and leaves the message path. That bit is the **Button 2** level, kept by the input handler at `$080D-$081D`.

| Initials | Routine | What it shows | Button 2 |
|---|---|---|---|
| DBR | `$3083` | HI DAVE / I HOPE / YOU ARE WELL | needed |
| TZM | `$30B4` | HI TED / THE FORCE / IS WITH US! | needed |
| SKO | `$30EA` | HI SUSAN / HAVE A NICE DAY | needed |
| SKT | `$3113` | HI SUBODH | needed |
| TMI | `$31B4` | FIRE ONE! credits: Technical Magic, Ted Michon, David Rolfe, Susan Ogg, JJ Mallory, "VERSION OF 4 OCT 79" | needed |
| ASS, FUK, TIT | `$3126` | WASH YOUR MOUTH! | not needed |
| GOD | `$313D` | I AM HONORED | not needed |
| DOG | `$3150` | WOOF WOOF | not needed |
| CAT, COW | `$3160`, `$316C` | MEOW!, MOO! | not needed |
| SEX | `$3177` | UNAVAILABLE / AT THIS TIME | not needed |
| RAT | `$319B` | FINK | not needed |
| DEI | `$31A6` | F E I F | not needed |

**Steps** (TMI): start a one-player game, qualify for the high-score table and let the game end. On the initials screen,
select T, M and I with the handle, pressing and releasing Button 1 for each letter. **Hold Button 2 through the
post-entry music and message check.** The credits appear on the left of the game-over screen; their last line gives the
version date, 4 October 1979. DOG, which is not gated, can be used to check an entry: it shows with Button 2 released.

<img src="img/fireone-tmi-pair.gif" width="720" alt="Fire One game-over screen, two copies side by side after the initials TMI: on the left, with Button 2 held, the FIRE ONE credits scroll (Produced by Technical Magic, Directed by Ted Michon, Written by David Rolfe, Animation by Susan Ogg, Music by JJ Mallory, Version of 4 Oct 79); on the right, with Button 2 released, the table of top players showing only TMI">

*Left: Button 2 held through the check. Right: the same entry with Button 2 released: the table, with no credits. Both in MAME,
from paired recordings of legitimate inputs assembled by script (coin, DIP, Start and the buttons recorded; the analogue
paddle positions written into the recording file); playback pokes nothing. Frame 8600. Not yet done by hand.*

**How it was proved.** The base run used the 75-second Game Time DIP, coin at frame 300 and Start at 700; rank 1 came at
frame 6751. The paddle positions that select T, M and I were encoded into the recording by script; on playback they are
written at frames 7256, 7355 and 7454. The table check at frame 8383 read `$827E` as `$40` with Button 2 held and the first
credits line was read at frame 8384; with Button 2 released the same entry read `$827E` as `$00` and the board went back to
attract by frame 9751. A first DOG attempt stored DAG, because the sharp move from D to O crossed the paddle-wrap clamp at
`$082C-$0843`; passing through M fixed it, and it showed WOOF WOOF with Button 2 released. The other entries were read from
the ROM table; they were not each replayed.

## Rerun

The recordings, the scripts that assemble them and the observing Lua scripts are kept outside the repo for now. A recording is
rebuilt by writing the analogue and DIP fields of a recorded coin-and-Start base run with a script, then replayed with
`scripts/mame.sh` using `-playback` and a Lua script that only reads memory. By hand:

- Super Speed Race Junior: set the DIP as above and play the three bumps; watch `$E2E8` rise to 3, then let credits run out.
- Fire One: enter T, M, I with Button 1 and hold Button 2; the credits should show.

## Prior art and sources checked

Published, and not claimed here:

- `history.dat` (the MAME information file) says of Super Speed Race Junior: "Credits are hidden in the game ROM - begin at
  3A64 in the main CPU." The Arcade Database repeats it with the names. No trigger is given.
- `history.dat` says of Fire One: "Hidden messages can be found in ROM chip f0-1c10.4b" (MAME names the chip `fo-ic10.4b`).
  The Atari Compendium's Fire One page lists the text and the credits (not fetched for this repo), though it runs "HI SUBODH"
  into "WASH YOUR MOUTH!", which the ROM dispatches separately.

Not found in the sources checked: Super Speed Race Junior's bump-count trigger; Fire One's Button 2 condition and the TMI
trigger. Sources checked: `history.dat`, the Arcade Database and one web search for Super Speed Race Junior's staff credits; for
Fire One, `history.dat`, the Atari Compendium listing (from a saved copy, not fetched for this repo) and a supplementary
search, which returned nothing. The Atari Compendium has no page for Super Speed Race Junior in its arcade list. TCRF was not
checked: TCRF does not allow automated or AI access.

## Caveats

- MAME 0.285, emulation only, not real hardware.
- **Neither trigger has been done by hand.** Both proofs are recordings of legitimate inputs assembled by script: the coin
  and Start were recorded live; the analogue pedal and steering (Super Speed Race Junior), the paddle positions (Fire One)
  and the DIP were written into the recording file. Playback pokes nothing. The default-DIP roll was shown with `$E2E8`
  poked, as a control only.
- The Super Speed Race Junior colour PROM has no known good dump in MAME, so the colours in the picture may differ from a
  real board's.
- The other thirteen Fire One initials are accounted for by the ROM table; only TMI, DOG and the Button 2 control were replayed.
- Return of the Invaders' credits are a separate case with their own recording: see [its page](return-of-the-invaders.md).
