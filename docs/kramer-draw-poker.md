# Draw Poker HI-LO / HI-LO Double Up Joker Poker (M. Kramer, 1980) – a hidden notice that survived copying

[Back to the README](../README.md)

MAME sets `dphl`, `smshilo` and the bootleg `krampcb5`. Intel 8080 at 2 MHz.
Addresses are 8080 program addresses in these sets. MAME 0.285, ROMs from 0.277 sets.
The 1980 identification in the heading and the court's autumn 1981 date for encoding
the notice describe different dates.

## In short

**★ New trigger (the court opinion and Atari Compendium describe the notice after an abnormal button sequence; buttons and hand not published):** Stand + Cancel held as a hand of two pair or better is scored. See the [eggs table](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#eggs-table).

**Already published.** The 1986 Andrews opinion credits Robert Battaglia with encoding
the hidden notice in autumn 1981. It describes an abnormal button sequence and accepts
the notice's presence in the defendants' game as conclusive proof of copying. MAME's
`norautp.cpp` historical notes cite the case. Atari Compendium lists the legend and
Joker Poker 54 in its Easter egg contest.
[Court opinion](https://law.justia.com/cases/federal/appellate-courts/F2/783/421/41759/),
[MAME notes](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L78-L90),
[contest listing](https://www.ataricompendium.com/game_library/easter_eggs/eastereggcontest.html).

What this repo adds is the exact trigger, read in code and run in MAME.
Hold Stand and Cancel together while a final hand of two pair or better is scored.
The screen reads `M. KRAMER INC.  9-24-80`, with two spaces before the date.
The same trigger works in all three sets, including `krampcb5`.
The link between that bootleg and the historical Joker Poker 54 is not established.

<img src="img/dphl-kramer-legend-pair.gif" width="720" alt="Genuine dphl on both sides. Stand alone gives the ordinary win on the left. Stand plus Cancel shows the Kramer notice on the right. Both continue after release.">

*Left: the same input recording with Cancel blocked at the input port read (Stand only).
Right: Stand + Cancel. All other inputs match. All game state natural, nothing poked.
MAME 0.285, frames 300–702. Both sides continue to the Hi-Lo offer after release.
Made with `kramer/demo_kramer.sh` and `scripts/gif_pair.py`.*

Video: [Joker Poker on YouTube](https://www.youtube.com/watch?v=ZOtipm9JttU)

<img src="img/dphl-kramer-legend.png" width="464" alt="Genuine dphl at frame 545, two pair and the notice M. KRAMER INC. 9-24-80">

*Genuine `dphl`, frame 545 in MAME 0.285. All game state natural, nothing poked.
Independent playback reproduced the still byte for byte.*

## Strength of each point

| Point | Strength |
|---|---|
| The low four bits of $d032 must give rank two or above at $0423 to $042e. At $0450, port $bd masked with $81 must be zero, meaning Stand and Cancel are both held. | Read in code |
| The notice appears in `dphl`, `smshilo` and `krampcb5`. All three recordings reproduce their snapshots exactly. Omitting either button in `smshilo` suppresses it. | Ran in MAME |
| Battaglia encoded the notice in autumn 1981. It required an abnormal button sequence. Its presence in the defendants' game proved copying. | From the court opinion |

## Player instructions

1. Insert a coin and press **Deal**. One coin at the default switches suffices.
2. Aim to finish with **two pair or better**. In the recorded deal there were two jacks and two sevens. Press **Hold 3** to select the middle card for replacement, leaving both pairs intact.
3. Press **Draw**. As soon as the replacement starts, press and hold **Stand and Cancel together**. Have both down before the game finishes scoring the hand.
4. Keep both held to read the legend beneath the cards. Release either to let scoring continue. If the opportunity passes, play another qualifying hand.

**Read in code.** The choice of card is specific to this deal. The recurring condition is the final hand rank and the two switches held at the scoring check. There is no sequence counter or minimum hold timer in that check. In attract mode the program does not execute it. Waiting for the Hi-Lo offer is too late.

## Code trace

**Read in code.** Addresses below are 8080 program addresses. The verified SMS set loads U12 at $0000 and U18 at $1000. The same score check and message records are present at the same addresses in the two other replayed sets. All three share the upper ROM with CRC32 06cf6789.

| Address | What the program does |
|---|---|
| $0295 to $02a7 | Reads the panel at $bd, inverts the active-low bits and masks against enabled buttons at $7d. Draw dispatches to $0408. An enabled Stand dispatches directly to $041f. |
| $0408 to $041f | The Draw path updates the card selection and calls $1326. The hand evaluator stores the rank at $d032 at $143d. Both paths converge at $041f. |
| $0423 to $042e | Reads the low four bits of $d032. Zero takes the losing path. Rank one has its own pair rules. Ranks two and above jump to $0450. |
| $0450 to $045d | Reads raw $bd, masks with $81, loads $1fad into HL and conditionally calls $0018 when the result is zero. Both active-low switches must be down. The zero result after printing takes the loop back to $0450. Releasing either switch allows the game to continue. |
| $0018, $1456, $16e8, $150d | The record reader takes the starting screen position and length, then sends successive glyphs to the video writer. The writer waits on $de, writes the position to $dd and the glyph to $dc. |

**Read in code and ran in MAME.** The visible POINTS and BET captions anchor the character encoding. Their records at $1fd5 and $1fdd use individual tile numbers. For example, the T at the end of BET is the same tile as the T in POINTS. O uses the zero glyph. The message record at $1fad specifies screen position $c5 and 22 glyphs beginning at $1faf. Aligning the glyphs with the independent screen capture gives the transcription above. The only literal pointer to the start of this record in the 8 KiB smshilo program occurs in the instruction at $0454. The adjacent reference at $12ad points one byte earlier and participates in arithmetic.

## Machines and provenance

**Ran in MAME.** The local full title inventory lists the 116 machine descriptions matching Joker Poker, including the spelling without a space, with individual ROM audits against the merged 0.277 folder. The closely related dphl and krampcb5 also pass individual audits. The latter loads from krampcb2.zip. MAME lists a second SMS set, smshiloa, whose required ROMs were not found in the two local ROM folders. The separately catalogued 1985 smsjoker passes audit and uses an Intel 8088 with a Z80 sound CPU. The Southern Systems set ssjkrpkr has a graphics ROM marked as needing a redump.

**Read in code.** The three replayed machines use the 2 MHz Intel 8080 and the dphl input layout. IN0 at $bc maps bits 0 through 7 to Deal, Bet / Collect, Coin 1, Coin 2, IN0-5, Hi, Lo and Payout. IN1 at $bd maps those bits to Stand, Draw, Hold 1 through Hold 5 and Cancel. Both ports are active low. DSW1 is read at $7c. The field names and masks were cross-checked against the running 0.285 machines. [MAME driver source](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp).

**Read in code.** Searching the accessible main CPU ROMs for this driver found the encoded Kramer surname and company text in dphl, smshilo, krampcb5, dphljp, bjpoker, pkii_dm and pma. A shared record supports investigating a set but cannot establish its cabinet identity. The full machine XML yielded no machine entitled Joker Poker 54.

## The bootlegs

**Interpretation.** The bootleg comparison establishes the same trigger in krampcb5. A link between that set and the historical Joker Poker 54 was not found in the sources checked. The court describes Lynch Enterprises branding in attract mode and LE on the card backs. The Compendium's title alone cannot identify this ROM. The trigger on a positively identified Joker Poker 54 remains unverified.

## In MAME

**Ran in MAME.** Fresh NVRAM and configuration, default switches, single ROM folder, 60 Hz. All game state natural, nothing poked. The driver script changes only MAME button fields. The hand on all three replays was J♦ 7♣ A♥ 7♠ J♠. The INPs include release of the chord and the return to scoring.

| Machine | Recording | Snapshot on recording | Independent playback |
|---|---|---|---|
| M. Kramer, Draw Poker HI-LO | `proof/dphl.inp` | `proof/dphl/record-0000.png` | `proof/dphl/playback-0000.png` |
| SMS, HI-LO Double Up Joker Poker set 1 | `proof/smshilo.inp` | `proof/smshilo/record-0000.png` | `proof/smshilo/playback-0000.png` |
| Draw Poker HI-LO, bootleg set 2 | `proof/krampcb5.inp` | `proof/krampcb5/record-0000.png` | `proof/krampcb5/playback-0000.png` |

**Ran in MAME.** Counting callbacks from one, [kramer_legend.lua](../kramer/kramer_legend.lua) holds Coin 1 on frames 30 to 34, Deal on 45 to 55, Hold 3 on 260 to 270, Draw on 300 to 309, and Stand plus Cancel on 312 to 580, inclusive. The demo playback mode only takes a snapshot. On two further fresh runs of smshilo, omitting either switch preserved the winning hand and suppressed the legend. `proof/negative-Stand-0000.png` and `proof/negative-Cancel-0000.png`.

## Rerun

Use your own `dphl.zip` in one ROM folder. The default command records the inputs
from fresh NVRAM, checks the frame-545 still on independent playback, then replays
that recording twice to build the paired GIF.

```sh
kramer/demo_kramer.sh ROM_FOLDER
kramer/demo_kramer.sh ROM_FOLDER --gif
```

The second command rebuilds the GIF from the existing `kramer/out/dphl.inp`.
Outputs and logs stay in `kramer/out/`. The published copies of the still and GIF
are written to `docs/img/`. No ROMs, dumps or input recordings are committed.

The pair covers frames 300–702, sampled every six frames at 60 Hz. Stand and Cancel
are released after frame 580. On the left, an input read filter forces only Cancel
released at port $bd. The right replays both buttons. No RAM or ROM is written.
The demo logs the loaded instructions at $0423 and $0450 from the user's own ROMs.

The original local recordings were `proof/dphl.inp`, `proof/smshilo.inp` and
`proof/krampcb5.inp`, with frame-545 PNGs under `proof/SET/`. They are retained
privately. The repository demo rebuilds the genuine `dphl` evidence.

## Prior art and sources checked

Published, and not claimed here, are the notice, its author and the court evidence.

**Published evidence.** Atari Compendium still lists the arcade game on its contest page and says that Joker Poker 54 contains the same legend. Its arcade index also links the individual game entry. The individual page returned a character-decoding error, so its wording could not be checked independently. The exact button names and rank condition were not found in the sources checked. [Contest](https://www.ataricompendium.com/game_library/easter_eggs/eastereggcontest.html), [arcade index](https://www.ataricompendium.com/game_library/easter_eggs/arcade/arcade.html), [individual entry](https://www.ataricompendium.com/game_library/easter_eggs/arcade/arcadejokerpoker.html).

**Published evidence.** The 1986 appellate opinion gives two renderings. In its discussion of copyright notice, it credits Robert Battaglia with encoding “M. Kramer, Inc. 9-24-80” in autumn 1981. This matches the company-first order and the date in the MAME screenshots, apart from typography and punctuation. Later, discussing evidence of copying, the court reverses the order and abbreviates the company as Mfg. It describes an unusual sequence of button presses. The button names and hand condition were not found in the opinion. [M. Kramer Manufacturing Co. v. Andrews](https://law.justia.com/cases/federal/appellate-courts/F2/783/421/41759/).

**Read in MAME driver source.** The opening comments in `norautp.cpp` link the Kramer court case. The DPHL panel diagram places Cancel beside Stand, and the input definition identifies their active-low bits. Instructions for revealing the legend were not found in those comments. The hidden-menu instructions elsewhere in the file concern the operator menu in Noraut Jacks Plus / Joker Poker. The upstream master file was accessible for this search. The 0.285 tag could not be retrieved for a version-specific comparison. [Historical notes](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L78-L90), [DPHL panel](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L185-L195), [inputs](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L1935-L1953), [Noraut menu](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L3108-L3121).

**Forum and catalogue search.** Searched by game title, set names, company name, date and button names. Instructions to hold Stand and Cancel at scoring on two pair or better were not found in the sources checked.

| Source | What is published |
|---|---|
| MAME Testers | Issue 03134 covers a Noraut Half Gamble input fault. Its Joker Poker setup sheet describes DIP switches and operator procedures. [Issue 03134](https://mametesters.org/view.php?id=3134), [setup sheet](https://mametesters.org/file_download.php?file_id=2033&type=bug) |
| KLOV / Museum of the Game | The catalogue identifies the Kramer and Drew Industries machines. A forum discussion links the Kramer game while explaining ordinary Hi-Lo play. [Kramer entry](https://www.arcade-museum.com/Videogame/hi-lo-double-up-joker-poker), [Joker Poker 54 entry](https://www.arcade-museum.com/Videogame/joker-poker-54), [forum discussion](https://forums.arcade-museum.com/threads/someone-explain-this-card-game-to-me-please.533232/) |
| Other arcade forums | The MAACA thread requests a Kramer operating or service manual. A MAMEWorld post lists the Kramer alternate set among artwork projects. [MAACA thread](https://www.maaca.org/viewtopic.php?t=25574), [MAMEWorld post](https://www.mameworld.info/ubbthreads/showflat.php?Number=400452) |
| AtariAge | A matching post was not found in the publicly indexed results. The forum's own search results could not be retrieved. [AtariAge forums](https://forums.atariage.com/) |

## Caveats

- MAME 0.285, emulation is not hardware. All game state natural, nothing poked.
- The paired demo changes one input on the left, blocking Cancel, and uses the same
  recording otherwise. It reaches the ordinary Hi-Lo offer after release.
- The historical Joker Poker 54 has not been positively identified with `krampcb5`.
- The second SMS set `smshiloa` could not be run with the available ROMs.
- The 0.285 driver is linked for reproducibility. The prior-art search of driver comments
  used upstream master because the tagged source could not be retrieved.
