# Williams' hidden screens – why a game would name its maker on request

[Back to the README](../README.md)

## In short

Ten Williams games have a screen that the controls bring up. Nine of them show Williams' name. The tenth, Narc, is a design team credit and is left out here. The steps and pictures are in [arcade-hidden-eggs](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#williams-hidden-screens).

Dan Gibson, as reported by Time Extension in November 2026, put forward the idea that the Bubbles screen is there to prove ownership.

**★ New: the game-by-game list and the source comments (limited search).** Three games have direct evidence in their own source code. Sinistar calls its hidden counter the "court check". Robotron's and Stargate's source ties their screens to copying, with the word "ripoff". For the other six it is interpretation. The idea that Williams games commonly have such screens is not new, and another reason has been given for them: see [another explanation](#another-explanation). No evidence was found of any of these screens being used in a court case.

## Sinistar calls it a court check

Williams' [Sinistar source](https://github.com/historicalsource/sinistar) is public. The hidden screens are driven by one byte, `WECheck`, which several switch handlers change in turn. Its comments, quoted briefly:

| File | What the comment says |
|---|---|
| `WITT/BUTTON.SRC` | "Williams Electronics court check" |
| `WITT/BUTTON.SRC` | "trojan court check", which needs no credits in the machine "to keep this from being found" |
| `WITT/COLLISIO.SRC` | "Zap the court check", at a planetoid hit, "to help prevent detection" |

So the authors built something to be shown in court, and took care that nobody would come across it by accident.

## Joust's Trojan names

Joust's [source](https://github.com/historicalsource/joust) names the routine `THORSE` and its text `TROMSG`.

Interpretation: these are short for "Trojan horse" and "Trojan message". Sinistar's "trojan court check" makes that reading more likely, but the Joust names are not explained where they are used.

## The other games

| Game | Year | Screen | How it is kept out of sight |
|---|---|---|---|
| Stargate | 1981 | Williams, Jarvis and DeMar, copyright | the screen routine's address is stored as a sum |
| Robotron: 2084 | 1982 | Williams, Jarvis and DeMar, copyright | the same |
| Joust | 1982 | Williams, copyright | the text is scrambled |
| Splat! | 1982 | Williams, copyright | the text is scrambled |
| Bubbles | 1982 | Williams, copyright | the text is scrambled |
| Sinistar | 1982 | team names, or "Williams Electronics" | the text is built into the code, one character at a time |
| Blaster | 1983 | Williams, Jarvis and DeMar, copyright | the screen routine's address is stored as a sum |
| Inferno | 1984 | Williams, copyright | the text is scrambled |
| Joust 2 | 1986 | Williams, copyright | the text is scrambled |

Video: [Splat! on YouTube](https://www.youtube.com/watch?v=NePmuHs9fAg)

Video: [Inferno on YouTube](https://www.youtube.com/watch?v=GRJ7QGn7-28)

Video: [Joust 2 on YouTube](https://www.youtube.com/watch?v=woG8qpqs-4g)

Robotron's and Stargate's own public source ties their screens to copying:

| Game | File | What the comment says |
|---|---|---|
| Robotron: 2084 | `RRS22.ASM` | "RIPOFF CHECK", over the routine |
| Stargate | `YF14.SRC` | "RIPOFF CHECK", over the routine |
| Stargate | `SD51.SRC`, line 1011 | "CHECK FOR RIPOFF MESSGE", at the test that brings up the screen |

Interpretation: a notice that a copier would not find by searching the ROM, and that the maker can bring up on any board, suits a way of proving that a copy runs Williams' code. Sinistar, Robotron and Stargate have direct evidence for that in their source. For Joust, Splat!, Bubbles, Blaster, Inferno and Joust 2 it is interpretation.

Nothing like it was found in Defender, Mystic Marathon, Turkey Shoot or Lotto Fun. None of these screens punishes a copy. Williams' traps of that kind are in [Defender](williams-defender.md) and [Stargate](williams-stargate.md).

## Another explanation

A 2009 Arcade Museum forum thread, "Stargate easter egg (hidden screen)", already says that most Williams games have such screens. It gives a different reason: to credit programmers whom Williams would not name. It was seen in a search summary only.

Stargate, Robotron, Blaster and one of Sinistar's screens do name people. The other five (Joust, Splat!, Bubbles, Inferno and Joust 2) name only Williams.

## Prior art and sources checked

Published, and not claimed here:

- Dan Gibson, YouTube video description, 23 November 2026: the Bubbles steps.
- Time Extension (November 2026): Dan Gibson's idea that the Bubbles screen proves ownership.
- Arcade Museum forum, "Stargate easter egg (hidden screen)" (2009), seen in a search summary only: most Williams games have such screens, as credits for programmers.
- Sean Riddle, "Williams Easter Eggs" (1997): the Robotron and Stargate screens and their steps.
- Glen (nowhereman999), "Joust on a CoCo 3?" (2020): the Joust checks from the source.
- Arcade Punks (28 November 2026), quoting SynaMax: Blaster has the same easter egg code.
- Tyler Schoenke's Sinistar page: Jeff Vavasour's Sinistar steps.
- The source code itself, published by historicalsource.

Not found in the sources checked (limited search): a game-by-game list of these screens, or any account of the "court check" and "ripoff" source comments. No court use of a screen was found either. Sources checked: `history.dat` (mame-extra 0.250), the MAME 0.279 cheat files, the comments in MAME's Williams driver, the public source for Joust, Robotron, Stargate, Sinistar and Defender, and short web searches on 19 and 24 December 2026. Those of 24 December were mostly result summaries. The Cutting Room Floor pages were not opened.

## Caveats

- Screens were run in MAME 0.285, emulation only, not real hardware.
- The web searches were aimed at the steps, not at the history of the source comments, and court records were not searched.
- The public source is not always the shipped program: Stargate's addresses differ from the ROM. The text is as read from the ROM.
