# Style guide for adding a game

[Back to the README](../README.md)

How to add a new game to this repo so it matches the existing sections, and how every page in `docs/` is laid out
(see [Page types](#page-types)). `python3 scripts/docstyle.py` checks the layout rules below. Every new game gets: a README section, a row in each summary table it belongs in, a doc in `docs/`, a demo script, its GIFs, and an entry in `docs/USAGE.md` and `docs/ROMLIST.md`. Check each item against this guide before committing.

## Language

- UK English (colour, licence, neutralised). No em dashes anywhere: use a colon, a comma, or two sentences. The one dash in use is a spaced en dash between a doc's title and its tagline (see Doc), and en dashes in year ranges (1979–89).
- Plain words first. Explain a term the first time it appears in a section, or link it to [Terms used](../README.md#terms-used). Add new terms to that list.
- Short sentences. One idea per sentence where possible.
- Set names in backticks (`mrdu`), game names in plain text, a bootleg's on-screen name in bold the first time (**Mr. Du!**).
- Hex with a `$` prefix (`$6245`), the same across README and doc: this is what every doc uses except two. Donkey Kong Jr.'s doc uses `#` (`#2441`) to match the dkdasm listing it was checked against; Mr. Do!'s doc uses `0x` (`0xE006`). A new doc uses `$`. Quote source-code labels exactly, in backticks (`WCURS`).
- Numbers: digits with thousands separators (1,500), "1 in 512" for odds.

## Honesty rules

These matter more than anything else on this page.

- **Never "new", "first" or "undocumented".** Write "not found in the sources checked", and list the sources in the doc.
- **Already published comes first.** If any part of a game's check is published, say so in the section's first paragraph and credit the author by name with a link. Then say what this repo adds.
- **Emulation is not hardware.** Results are "in MAME". A bootleg's ROMs "trip the check in MAME"; never "caught a real board" unless a real board was tested.
- **Label interpretation.** Anything about intent ("meant to", "designed to", "deliberate") starts with "Interpretation:" and, where there is a reasonable alternative, gives it.
- **Say what was poked.** Every demo that writes to RAM or edits a ROM says exactly what, and what happened naturally: "score poked to 99,000; the kill that passed 100,000 was the game's own". Use the same wording in the caption, the doc and Caveats.
- **Never fetch tcrf.net**, by any tool or script. Existing TCRF links stay as they are, unchecked. Don't cite a TCRF page that wasn't read; where a TCRF page is the only known source, say "The Cutting Room Floor doesn't permit automated access, so its pages were not checked" and rest nothing on it.
- **robotron-2084.co.uk:** Don't link to or fetch robotron-2084.co.uk (the owner's request, to save bandwidth); credit it as plain text. For example: "Taito's schematics and board photos, from robotron-2084.co.uk (Dave2084); thanks for making them available". `scripts/linkcheck.py` fails on any link or URL to it.
- Figures in the README must match the doc. If they differ, the doc (built from the run logs) wins.

## README section

Heading: `## Game (Maker, Year)`, for example `## Mr. Do! (Universal, 1982)`. Sections run in year order; within a year, add the new one after the existing ones. Anchors are GitHub's: `#mr-do-universal-1982`.

Body, in this order, two or three short paragraphs:

1. **What the check does.** What it reads (copyright text, drawn logo, code, a chip), when it runs, and what failure does. Lead with what is already published, credited.
2. **What the bootlegs did.** Tripped, dodged, removed, or unaffected, with set names. If there's no bootleg in MAME, say so and say the demonstration is simulated.
3. **The GIF**, then its caption, then the doc link.

GIF block:

```markdown
<img src="docs/img/<game>-<what>-pair.gif" width="720" alt="<what the reader sees on each side, and the outcome>">

*Left: genuine `set`. Right: <the other side>. <Inputs, what was poked, what was natural>. <The outcome in numbers>. Made with `<maker>/demo_<game>.sh`.*

Full details: [docs/<maker>-<game>.md](docs/<maker>-<game>.md).
```

## Tables

**The short version** (top of the README): one row, columns `Game | Maker | Year | What the protection does | What the bootlegs did | Demo`. The game name is bold and links to its doc. The Demo cell links to the game's README section as `[GIF](#anchor)`, or `[still](#anchor)` where the demo is a still image. Put "in MAME" on any bootleg result, or "simulated here" where there is no bootleg. Rows run in year order, except that the standout (Mr. Do!) leads. Keep cells short.

**It worked on real bootlegs** ("other makers" table): one row per bootleg set or group, columns `Set | Copy of | What it did with the protection | Result`. Results use one of: **tripped**, **dodged**, protection removed, unaffected, nothing tripped. Then update the sentence under the table that counts how many bootlegs tripped a check.

**The makers in brief**: add or extend the maker's paragraph. Makers run in year order. Mark opinion "Interpretation:".

**The opening and the verification paragraph** (top of the README): update the count of games and the list of games checked in MAME, and name the listings the verify scripts cover.

**Was this policy?**: add or extend the maker's bullet, with interpretation labelled.

**Terms used**: add any new term, and link to it from the section.

**Prior art**: one bullet per published source, saying exactly what it covers. Then update the "Not found in the sources checked" paragraph at the end of Prior art. TCRF entries keep the wording already used there: "The Cutting Room Floor doesn't permit automated access", and for older entries "consulted earlier, before TCRF's policy on automated access was known", and not rechecked.

**Caveats**: one bullet per game: what was poked, which MAME version (0.285), how far scripted play got, any set not tested.

**Try it yourself**: add the sets the demo needs, if they are not already listed (in `docs/USAGE.md` under "The November 2026 demos" and in `docs/ROMLIST.md`).

**References**: the driver source (a link pinned to the MAME version used, for example `.../blob/mame0285/src/mame/universal/mrdo.cpp`) and every external source cited.

## Page types

Every Markdown page in `docs/` is one of three types, and `scripts/docstyle.py` reads this table to know which rules
apply. Add a row for each new page. `README.md` is the hub: it is checked as a general doc.

| Page | Type |
|---|---|
| `docs/lunar-rescue.md` | game |
| `docs/space-invaders-part-ii.md` | game |
| `docs/lunar-lander-clean.md` | game |
| `docs/asteroids-deluxe.md` | game |
| `docs/centipede.md` | game |
| `docs/atari-battlezone.md` | game |
| `docs/williams-defender.md` | game |
| `docs/kramer-draw-poker.md` | game |
| `docs/taito-space-dungeon.md` | game |
| `docs/williams-stargate.md` | game |
| `docs/universal-mr-do.md` | game |
| `docs/universal-galaxy-wars.md` | game |
| `docs/universal-space-panic.md` | game |
| `docs/universal-cosmic-guerilla.md` | game |
| `docs/nintendo-donkey-kong-jr.md` | game |
| `docs/nintendo-popeye.md` | game |
| `docs/konami-track-and-field.md` | game |
| `docs/konami-gyruss.md` | game |
| `docs/taito-elevator-action.md` | game |
| `docs/konami-time-pilot-84.md` | game |
| `docs/atari-red-baron.md` | game |
| `docs/arkanoid.md` | game |
| `docs/return-of-the-invaders.md` | game |
| `docs/mandinga.md` | game |
| `docs/tiger-heli.md` | game |
| `docs/choplifter.md` | game |
| `docs/taito-daikaiju-no-gyakushu.md` | game |
| `docs/taito-slap-fight.md` | game |
| `docs/taito-go-go-mr-yamaguchi.md` | game |
| `docs/taito-buggy-challenge.md` | game |
| `docs/taito-victorious-nine.md` | game |
| `docs/taito-tin-star.md` | game |
| `docs/sega-congo-bongo.md` | game |
| `docs/data-east-astro-fighter.md` | game |
| `docs/data-east-18-holes-pro-golf.md` | game |
| `docs/technos-minky-monkey.md` | game |
| `docs/upl-mouser.md` | game |
| `docs/zilec-check-man.md` | game |
| `docs/jaleco-exerion.md` | game |
| `docs/jaleco-exerizer.md` | game |
| `docs/jaleco-p-47.md` | game |
| `docs/nmk-task-force-harrier.md` | game |
| `docs/moon-cresta-bootlegs.md` | game |
| `docs/nichibutsu-crazy-climber.md` | game |
| `docs/nichibutsu-moon-shuttle.md` | game |
| `docs/nichibutsu-gomoku.md` | game |
| `docs/nichibutsu-soldier-girl-amazon.md` | game |
| `docs/exidy-440.md` | game |
| `docs/taito-front-line.md` | game |
| `docs/taito-grand-champion.md` | game |
| `docs/space-attack-ii.md` | game |
| `docs/universal-no-mans-land.md` | game |
| `docs/universal-cosmic-alien.md` | game |
| `docs/bootleg-results.md` | research |
| `docs/easter-egg-travelled.md` | research |
| `docs/kick-me-hunt.md` | research |
| `docs/williams-ownership-screens.md` | research |
| `docs/STYLE.md` | general |
| `docs/TEMPLATE-game.md` | general |
| `docs/USAGE.md` | general |
| `docs/ROMLIST.md` | general |
| `README.md` | general |

## Game page (`docs/<maker>-<game>.md`)

Older pages omit the maker in the file name (`centipede.md`); new ones use it. Start from
[TEMPLATE-game.md](TEMPLATE-game.md). Elevator Action, Gyruss and Defender are the models.

The parts come in this order:

1. **Title line:** `# Game (Maker, Year) – what the check does, in a phrase`, with a spaced en dash before the tagline.
2. **Back link:** `[Back to the README](../README.md)`, on its own line straight under the title.
3. **Metadata:** one paragraph naming the MAME sets, the CPU, how addresses are written, and where the results come
   from (MAME 0.285 with ROMs from 0.277 sets, or this repo's 8080 emulator). A second short paragraph may follow for a
   note the whole page depends on (Popeye's set names, Mr. Do!'s missing control, Time Pilot '84's lack of a bootleg).
4. `## In short`: written for a casual reader. What is already published first (credited, linked), then what this repo
   adds, then the main GIF or still with its caption. The page's first image goes here.
5. **Topic sections**, named for what they explain ("The check", "The protection chip").
6. `## The bootlegs` (`## The bootleg` where there is only one): what each bootleg did with the check.
7. `## In MAME`: how the MAME runs were made and what they showed: tables with genuine and edited (or bootleg) side
   by side, frame numbers, values read from RAM.
8. `## Rerun`: the commands that reproduce the page, and what their logs print.
9. `## Prior art and sources checked`: "Published, and not claimed here:" with one bullet per source, then "Not found
   in the sources checked:" and every source searched, including the ones that said nothing. Say "The Cutting Room Floor doesn't permit automated access, so its pages were not checked" where that applies. This is what "not found in the sources
   checked" rests on.
10. `## Caveats`: bullets: the MAME version and "emulation only, not real hardware"; everything poked or edited;
    anything not reached or not tested.

Rules for the sections:

- Use these names exactly. Not "Tests in MAME", "Demonstration (MAME 0.285)", "Demonstrations", "Try it in MAME",
  "Try it" or "Limits".
- Topic sections go between In short and The bootlegs. A section that builds on The bootlegs or on In MAME may follow
  it (Defender's "Mayday (Hoei, 1980)", Track & Field's "For repairers"). Nothing comes after Rerun except Prior art
  and Caveats.
- Leave a section out only when it genuinely does not apply, and add the page to
  [Legitimate exceptions](#legitimate-exceptions) with the reason. Never write a section just to fill it.
- Results from this repo's 8080 emulator are not MAME results. Give them their own topic section ("In this repo's 8080
  emulator"), and keep In MAME for what was run in MAME.
- A fact lives in one place. Where another section or page needs it, link to it.
- **Controls**: where a published check could be reproduced, or a known edit found, say so in the text (as Donkey Kong
  Jr. does with Donkey Kong's check). Where there is no control, say that too (as Mr. Do! does).

## Cross-game research article

`bootleg-results.md`, `easter-egg-travelled.md` and `kick-me-hunt.md` follow a story across many games, so they do not
use the game template. Their parts:

1. **Title line:** `# Title`, optionally with a spaced en dash and a tagline.
2. **Back link**, as on a game page.
3. `## In short`: the finding for a casual reader, with the main image if there is one.
4. **Topic sections**, in the order the story needs.
5. `## Rerun`, where the article has commands of its own.
6. `## Prior art and sources checked`, as on a game page.
7. `## Caveats`, where the article has limits of its own, after Prior art.

## General doc

`README.md`, `USAGE.md`, `ROMLIST.md`, `STYLE.md` and `TEMPLATE-game.md` explain the repo rather than a finding. In
`docs/`, each has a title line and the back link; the sections are whatever the doc needs. The README's own order is
set out under [README section](#readme-section) and [Tables](#tables).

## Demo script

- `<maker>/demo_<game>.sh <rompath>`, with the Lua script beside it (`universal/mrdu_diamond.lua`), run through `scripts/mame.sh`: any edited zip alone on the ROM path, the bytes MAME loaded logged at the start of every run. Logs and GIFs go to `<maker>/out/` (not committed). Add the script and its Lua to the file list in `docs/USAGE.md`.
- Edits are built from the reader's own ROM set (`scripts/patchzip.py`) into a temporary folder. The script holds addresses and replacement byte values only, never ROM data. If MAME's decrypted memory is edited instead (encrypted ROMs), say so in the script, the caption and Caveats.
- Prints the log lines the README quotes, so a reader can compare.
- Test it end to end from a clean checkout before committing.

## GIFs and images

- `docs/img/<game>-<what>-pair.gif`, lower case, hyphens, starting with the MAME set or short game name (`mrdu-special-pair.gif`, `popeye-lives-pair.gif`). Single-side GIFs and stills drop `-pair` and use `.png` for stills.
- Pairs: genuine on the left. Same inputs on both sides. A caption bar names each side; a footer states anything poked.
  The GIF is built by `scripts/gif_pair.py`.
- If the game doesn't show the value that matters (credits, lives), add it to the caption bar, read from RAM, and say so.
- Under about 1.5 MB each (the largest here is 1.2 MB). Alt text describes the outcome, not just the scene.

**Placement.** On a game page or research article the first image sits in In short: the main GIF where there is one,
otherwise the main still.

**Markup and width.** Always `<img src="..." width="..." alt="...">`, never Markdown's `![...](...)`, so that the width
is set. Two widths only:

- `width="720"` for an image on its own line: a pair, a strip of frames, several screens side by side, and a page's
  main GIF.
- `width="360"` for each image in a two-column table, and for a single screen on its own line that is not the main GIF.

Anything else is listed under [Legitimate exceptions](#legitimate-exceptions).

**Captions.** Every image, or every table of images, is followed by one blank line and then a caption: one italic
paragraph, starting and ending with `*`. Say what is on each side ("Left: genuine `set`. Right: ..."), the inputs,
exactly what was poked or edited and what was natural, the outcome in numbers, and "Made with `<script>`." where a
script made it. The caption, the doc and Caveats use the same wording for anything poked.

```markdown
<img src="img/<game>-<what>-pair.gif" width="720" alt="<what the reader sees on each side, and the outcome>">

*Left: genuine `set`. Right: <the other side>. <Inputs, what was poked, what was natural>. <The outcome in numbers>. Made with `<maker>/demo_<game>.sh`.*
```

## Legitimate exceptions

`scripts/docstyle.py` reads this table. Each row is one page and one rule it is allowed to break:
`no-section: <name>` for a template section left out, `width: <image file> <width>` for an image at another width.

| Page | Exception | Reason |
|---|---|---|
| `docs/lunar-lander-clean.md` | `no-section: The bootlegs` | a control page: the clean game the method was first tried on; no bootleg was examined |
| `docs/lunar-lander-clean.md` | `no-section: In MAME` | the page records no MAME run: its notes come from reading the program ROMs |
| `docs/lunar-lander-clean.md` | `no-section: Rerun` | no script or command reproduces these notes |
| `docs/asteroids-deluxe.md` | `no-section: The bootlegs` | no dumped bootleg of revision 1 or 2 with its copyright changed is known; the simulated bootleg is under In MAME |
| `docs/taito-space-dungeon.md` | `no-section: The bootlegs` | no bootleg of Space Dungeon is known in MAME (said in the metadata) |
| `docs/williams-stargate.md` | `no-section: The bootlegs` | there is no Stargate bootleg in MAME (said in the metadata and In short) |
| `docs/universal-space-panic.md` | `no-section: The bootlegs` | no set of Space Panic is marked as a bootleg in MAME (said in the metadata) |
| `docs/konami-time-pilot-84.md` | `no-section: The bootlegs` | no bootleg of Time Pilot '84 is known in MAME (said under the metadata) |
| `docs/taito-daikaiju-no-gyakushu.md` | `no-section: The bootlegs` | Daikaiju no Gyakushu has one set in MAME and no bootleg (said in the metadata) |
| `docs/taito-go-go-mr-yamaguchi.md` | `no-section: The bootlegs` | Go Go Mr. Yamaguchi has one set in MAME and no bootleg (said in the metadata) |
| `docs/taito-buggy-challenge.md` | `no-section: The bootlegs` | no set of Buggy Challenge is marked as a bootleg in MAME (said in the metadata) |
| `docs/taito-victorious-nine.md` | `no-section: The bootlegs` | Victorious Nine has one set in MAME and no bootleg (said in the metadata) |
| `docs/taito-tin-star.md` | `no-section: The bootlegs` | no set of The Tin Star is marked as a bootleg in MAME (said in the metadata) |
| `docs/sega-congo-bongo.md` | `no-section: The bootlegs` | no set of Congo Bongo is marked as a bootleg in MAME (said in the metadata) |
| `docs/data-east-18-holes-pro-golf.md` | `no-section: The bootlegs` | no set of the 18 Holes Pro Golf board is marked as a bootleg in MAME (said in the metadata) |
| `docs/technos-minky-monkey.md` | `no-section: The bootlegs` | no set of Minky Monkey is marked as a bootleg in MAME (said in the metadata) |
| `docs/upl-mouser.md` | `no-section: The bootlegs` | no set of Mouser is marked as a bootleg in MAME (said in the metadata) |
| `docs/zilec-check-man.md` | `no-section: The bootlegs` | no set of Check Man is marked as a bootleg in MAME (said in the metadata) |
| `docs/nichibutsu-moon-shuttle.md` | `no-section: The bootlegs` | no set of Moon Shuttle is marked as a bootleg in MAME (said in the metadata) |
| `docs/nichibutsu-gomoku.md` | `no-section: The bootlegs` | Gomoku Narabe Renju has one set in MAME and no bootleg (said in the metadata) |
| `docs/nichibutsu-soldier-girl-amazon.md` | `no-section: The bootlegs` | no set of Soldier Girl Amazon is marked as a bootleg in MAME (said in the metadata) |
| `docs/exidy-440.md` | `no-section: The bootlegs` | no set on the Exidy 440 board is marked as a bootleg in MAME (said in the metadata) |
| `docs/taito-front-line.md` | `no-section: The bootlegs` | no set of Front Line is marked as a bootleg in MAME (said in the metadata) |
| `docs/taito-grand-champion.md` | `no-section: The bootlegs` | no set of Grand Champion is marked as a bootleg in MAME (said in the metadata) |
| `docs/universal-no-mans-land.md` | `no-section: The bootlegs` | no set of the game is marked as a bootleg in MAME (said in the metadata) |
| `docs/universal-cosmic-alien.md` | `no-section: The bootlegs` | no set of Cosmic Alien is marked as a bootleg in MAME (said in the metadata) |
| `docs/williams-defender.md` | `width: defender-logo-tables.png 560` | a tall diagram of six tables, 690 pixels wide; 720 would enlarge it |
| `README.md` | `width: defender-logo-tables.png 560` | the same diagram in the README |
| `docs/kramer-draw-poker.md` | `width: dphl-kramer-legend.png 464` | one screen at its own width; 360 would shrink the small text of the notice |
| `README.md` | `width: dphl-kramer-legend.png 464` | the same still in the README |

## Before committing

- [ ] Every figure matches the doc and the run logs.
- [ ] "Not found in the sources checked" and the source list are up to date, in the doc and in Prior art.
- [ ] Everything poked or edited is stated in the caption, the doc and Caveats.
- [ ] `python3 scripts/docstyle.py` passes (sections, images, captions, spelling, links), or every remaining
      failure is a row under [Legitimate exceptions](#legitimate-exceptions).
- [ ] `python3 scripts/linkcheck.py` passes; every README anchor matches a heading.
- [ ] New external links checked once each (not tcrf.net, not robotron-2084.co.uk).
- [ ] `docs/USAGE.md` and `docs/ROMLIST.md` list the new demo, files and sets.
- [ ] Gitleaks and Trivy clean; no ROM data tracked.
- [ ] The demo runs from a clean checkout.
- [ ] A cold read of the new section, as a stranger.
