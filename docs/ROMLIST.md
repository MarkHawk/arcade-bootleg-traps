# ROM sets in scope

[Back to the README](../README.md)

Every set on MAME's **`midw8080/8080bw.cpp`** driver (the Taito/clone side of the 8080 Space Invaders
board family; 135 sets when this list was made; count them on your own MAME with the command below), plus the Midway Invaders sets on `mw8080bw.cpp`, plus the
first Taito games after the hardware changed. Set names are MAME short names; keep clone zips next to
their parent zip.

Generate/verify against your own MAME:

```bash
mame -listsource | awk '$2 ~ /8080bw\.cpp/ {print $1}' > sets.txt
mame -listfull $(cat sets.txt) > titles.txt
```

Legend: ★ = top priority.

---

## 1. Taito genuine (and Taito-licensed), 8080 board

### Space Invaders (1978–79), the baseline

| Set | Title | Notes |
|---|---|---|
| `sisv`, `sisv1`, `sisv2`, `sisv3` | Space Invaders (SV Version rev 4, 1, 2, 3) | Taito |
| `sitv`, `sitv1` | Space Invaders (TV Version rev 2, 1) | Taito; has service mode |
| `sicv`, `sicv1` | Space Invaders (CV Version, larger/smaller ROMs) | Taito, 1979 colour |
| `invaders` | Space Invaders (Midway) | **mw8080bw.cpp**; already scanned: easter egg only |
| `invaderl` | Space Invaders (Logitec) | Taito / Logitec |
| `invadrmr` | Space Invaders (Model Racing) | Taito / Model Racing |
| `spceking` | Space King | Taito / Leijac |
| `spcewars` | Space War (Sanritsu) | Taito / Sanritsu |
| `sinvzen` | Super Invaders (Zenitone-Microsec) | Taito / Zenitone |
| `ultrainv` | Ultra Invaders (1980) | Taito / Konami |
| `jspecter`, `jspecter2` | Jatre Specter (sets 1, 2) | Taito / Jatre, 1979 |

### Space Invaders Part II (1979) ★

| Set | Title | Notes |
|---|---|---|
| `invadpt2` | Part II (Taito, bigger ROMs) | already scanned: **2-credit trap** |
| `invadpt2a` ★ | Part II (Taito, smaller ROMs) | other ROM layout: same trap? |
| `invadpt2br` ★ | Part II (Brazil) | Taito do Brasil |
| `invaddlx` ★ | Space Invaders Deluxe (1980) | Midway licence: does Midway's wiring arm it? |
| `invad2ct` ★ | Space Invaders II (Midway cocktail) | **mw8080bw.cpp** |
| `moonbase`, `moonbasea` ★ | Moon Base Zeta (sets 1, 2) | Taito / Nichibutsu, 1979 |

### Lunar Rescue (1979) ★

| Set | Title | Notes |
|---|---|---|
| `lrescue` | Lunar Rescue | already scanned: **3-credit trap** |
| `grescue` ★ | Galaxy Rescue | "Taito (Universal licence?)": tested – Taito copyright intact, trap switched off |

### Other Taito 8080 games, 1979–80 ★

| Set | Title | Year |
|---|---|---|
| `schaser`, `schasera`, `schaserb`, `schaserc` | Space Chaser (sets 1–4) | 1979 |
| `schasercv` | Space Chaser (CV version) | 1979 |
| `sflush` | Straight Flush | 1979 |
| `ballbomb` | Balloon Bomber | 1980 |
| `steelwkr` | Steel Worker | 1980 |
| `lupin3`, `lupin3a` | Lupin III (sets 1, 2) | 1980 |
| `polaris`, `polariso`, `polarisa`, `polarisb` | Polaris (latest, original, 2nd rev, 1st rev) | 1980 |
| `polarisbr` | Polaris (Brazil) | 1981, Taito do Brasil |
| `indianbt` | Indian Battle | 1980 |
| `indianbtbr` | Indian Battle (Brazil) | 1983, Taito do Brasil |
| `galactic` | Galactica – Batalha Espacial | 1980?, Taito do Brasil |
| `galxwarst`, `galxwarst2` | Galaxy Wars (Taito versions) | 1979, Universal/Taito |
| `spclaser` | Space Laser | 1980, Konami (Taito licence) |

Revisions matter: if a trap appears or disappears between `polariso` → `polarisb` → `polarisa` →
`polaris`, that dates the practice.

---

## 2. Bootlegs, 8080 board

Interpretation: these are the sets the traps look built for. If a bootleg altered the checked text or hardware, the trap
may simply **work** in MAME with no poking.

### Of Lunar Rescue ★ (all eight)

| Set | Title |
|---|---|
| `desterth` | Destination Earth |
| `escmars` | Escape from Mars (1980) |
| `lrescueabl` | Lunar Rescue (Artic bootleg) |
| `lrescuem`, `lrescuem2` | Lunar Rescue (Model Racing bootleg, sets 1, 2) |
| `mlander`, `mlandera` | Moon Lander (Leisure Time Electronics, sets 1, 2) |
| `resclunar` | Rescate Lunar (Niemer S.A., Spain) |

### Of Space Invaders

| Set | Title |
|---|---|
| `cosmicbat` | Cosmic Battle (Recreativos Franco) |
| `cosmicin` | Cosmic Invaders |
| `cosmicmo`, `cosmicm2` | Cosmic Monsters, Cosmic Monsters 2 (Universal) |
| `darthvdr` | Darth Vader |
| `galmonst` | Galaxy Monsters (Laguna S.A.) |
| `invadersem` | Space Invaders (Electromar) |
| `invadernc` | Space Invaders (Nas Corp) |
| `spaceatt`, `spaceatt2k`, `spaceattbp` | Space Attack (three sets) |
| `spaceat2` | Space Attack II (of Super Invaders) |
| `invader4` | Space Invaders Part Four (of Space Attack II) |
| `spcebttl` | Space Battle |
| `spacecom` | Space Combat |
| `spacerng` | Space Ranger (Leisure Time Electronics) |
| `swipeout` | Space Wipeout (Beyer and Brown) |
| `spacewr3` | Space War Part 3 |
| `spcewarl`, `spcewarla` | Space War (Leijac licence; Leisure and Allied bootleg) |
| `spacmiss` | Space Missile |
| `superinv` | Super Invaders (bootleg set 1) |
| `sinvemag`, `sinvemag2` | Super Invaders (Emag sets 1, 2) |
| `supinvsion` | Super Invasion (Electromar/Irecsa) |
| `searthin`, `searthina`, `searthie`, `searthinc` | Super Earth Invasion (sets 1–3, Centromatic) |
| `alieninv`, `alieninvp2` | Alien Invasion, Alien Invasion Part II |
| `invasion` | Invasion (Sidam) |
| `invasionb` | Invasion (Italian bootleg) |
| `invasionrz`, `invasionrza` | Invasion (R Z SRL Bologna, sets 1, 2) |
| `invasiona`, `invasiona2` | UFO Robot Attack (newer, older) |

### Of Space Chaser

| Set | Title |
|---|---|
| `crashrd` | Crash Road (Centromatic) |
| `schaserm` | Space Chaser (Model Racing bootleg) |

### Of other games

| Set | Title |
|---|---|
| `starw`, `starw1` | Star Wars (bootlegs of Galaxy Wars) |
| `solfight` | Solar Fight (of Ozma Wars) |
| `spaceph` | Space Phantoms (of Ozma Wars, Zilec) |
| `ozmawarsmr` | Ozma Wars (Model Racing bootleg) |
| `laser` | Astro Laser (of Space Laser) |

---

## 3. Other manufacturers on the same board

Not Taito code; a hit here would mean the idea spread.

| Set | Title | Maker |
|---|---|---|
| `galxwars`, `galxwars2` | Galaxy Wars | Universal |
| `ozmawars`, `ozmawars2`, `ozmawars3` | Ozma Wars | SNK |
| `rollingc` | Rolling Crash / Moon Base | Nichibutsu |
| `mraker` | Moon Raker | Nichibutsu |
| `shuttlei`, `skylove` | Shuttle Invader, Sky Love | Omori |
| `yosakdon`, `yosakdona` | Yosaku to Donbei | Wing |
| `invrvnge`, `invrvngea`, `invrvngeb`, `invrvngedu`, `invrvngegw` | Invader's Revenge | Zenitone-Microsec |
| `intruder` | Intruder | Konami / Game Plan |
| `vortex` | Vortex | Zilec |
| `astropal` | Astropal | Sidam? |
| `cosmo` | Cosmo | TDS & MINTS |
| `attackfc`, `attackfcu` | Attack Force (encrypted / unencrypted) | Electronic Games Systems |
| `claybust`, `gunchamp`, `cane`, `orbite` | Claybuster, Gun Champ, Cane, Orbite | Model Racing |

**Out of scope:** `invmulti` and its 10 variants (2002 multigame hacks), `tst_invd` (test ROM).

---

## 4. After the architecture changed: "did they add extra insurance?"

Taito's last 8080-board games were Polaris (July 1980) and Indian Battle (Oct 1980). Crazy Balloon
(March 1980) was already on its own Z80 board, and from 1981 Taito moved to the Z80-based
**Taito SJ System**, which later added a **68705 microcontroller "used for protection"**.

The first five on the new hardware, plus the first with the protection chip:

| # | Set(s) | Title | Date | Hardware | Why look |
|---|---|---|---|---|---|
| 1 | `crbaloon`, `crbaloon2` | Crazy Balloon | Mar 1980 | Z80, own board | First Taito game off the Invaders board |
| 2 | `spacecr` | Space Cruiser | Sep 1981 | Taito SJ | First SJ games: did the software traps move across? |
| 3 | `spaceskr` | Space Seeker | Sep 1981 | Taito SJ | |
| 4 | `alpine`, `alpinea` | Alpine Ski | Jan 1982 | Taito SJ | |
| 5 | `wwestern`, `wwestern1` | Wild Western | Apr 1982 | Taito SJ | |
| + | `frontlin` | Front Line | Nov 1982 | Taito SJ **+ 68705 MCU** | The "extra insurance": protection moved into a chip |

Also worth having for comparison: `junglek` / `jungleh` (Jungle King/Hunt, Jun 1982, SJ, no MCU) and
`elevator` + `elevatorb` (Elevator Action, 1983, MCU; the bootleg removes the MCU, so diffing the two
shows exactly what the chip was protecting).

**Note:** these are Z80 games. The current tools are 8080-only (the Z80 runs 8080 code but adds
prefixed instructions the scanner would misread), so they need a Z80 mode. The MCU's own ROM is a
separate 68705 dump in the MAME set.

---

## 5. Later games from other makers (added November 2026)

Not on the 8080 board; each has its own doc (and, apart from the 1985–86 and the Galaxy Wars, Cosmic Guerilla and Space Panic pages and the last sixteen rows, added in December 2026, a demo). MAME 0.285 with 0.277 sets.

| Game | Sets | Doc |
|---|---|---|
| Draw Poker HI-LO / HI-LO Double Up Joker Poker (Kramer, 1980) | ★ `dphl` for the demo. Also tested: `smshilo` and bootleg `krampcb5` (inside `krampcb2.zip` in merged sets). Their link to historical Joker Poker 54 is unestablished | [kramer-draw-poker.md](kramer-draw-poker.md) |
| Galaxy Wars (Universal, 1979) | `galxwars`, `galxwars2`, `galxwarst`, `galxwarst2`; bootlegs `starw`, `starw1` | [universal-galaxy-wars.md](universal-galaxy-wars.md) |
| Cosmic Guerilla (Universal, 1979) | `cosmicg`; bootleg `cosmicgi` | [universal-cosmic-guerilla.md](universal-cosmic-guerilla.md) |
| Space Panic (Universal, 1980) | `panic`, `panic2`, `panic3`, `panic4`, `panich`, `panicger` | [universal-space-panic.md](universal-space-panic.md) |
| Battlezone (Atari, 1980) | `bzone`, `bzonea`, `bzonec`; bootleg `dsrtwars` | [atari-battlezone.md](atari-battlezone.md) |
| Defender (Williams, 1980) | `defender`, `defenderb`, `defenderg`, `defenderw`, `defenderj`; bootlegs ★ `defenseb`, ★ `defenderom`, ★ `attackf`, ★ `defence`, ★ `galwars2`, `defcmnd`, `startrkd`, `tornado1`, `tornado2`, `zero`, `zero2`, `defndjeu`, `nextcent` (the 0.277 `nextcent` lacks one PROM; it was run from a newer dump) | [williams-defender.md](williams-defender.md) |
| Mayday (Hoei, 1980) | `mayday`, ★ `maydaya`, `maydayb`; bootleg `batlzone` (all in `mayday.zip`) | [williams-defender.md](williams-defender.md#mayday-hoei-1980) |
| Space Dungeon (Taito America, 1981) | `sdungeon`, `sdungeona`; needs the device ROM `m68705p3` | [taito-space-dungeon.md](taito-space-dungeon.md) |
| Stargate (Williams, 1981) | `stargate` (no clones or bootlegs in MAME 0.285) | [williams-stargate.md](williams-stargate.md) |
| Williams' hidden screens (1981–86) | `stargate`; `robotron`, `robotron12`, `robotron87`, `robotrontd`, `robotronun`, `robotronyo`; `joust`, `jousty`, `joustr`; `splat`; `bubbles`, `bubblesr`, `bubblesp`; `sinistar`, `sinistarc`, `sinistar2`, `sinistarc2`, `sinistarp`; `blaster`, `blastero`, `blasterkit`; `inferno`; `joust2`, `joust2r1` (code only) | [williams-ownership-screens.md](williams-ownership-screens.md) |
| Mr. Do! (Universal, 1982) | `mrdo`, `mrdoy`, `mrdot`, `mrdofix`; bootlegs `mrdobl`, `mrdofabr`, ★ `mrdu`, `mrlo`; hack `yankeedo` | [universal-mr-do.md](universal-mr-do.md) |
| Donkey Kong Jr. (Nintendo, 1982) | `dkongjr`, `dkongjrj`, `dkongjnrj`, `dkongjre`, `dkongjr2`; bootlegs `dkongjrpb`, `dkingjr`, `dkongjrb`, ★ `jrking`, `maguila`, `dkongjrm`, `dkongjrmc` (`dkingjrv` not in 0.277); control: `dkong` | [nintendo-donkey-kong-jr.md](nintendo-donkey-kong-jr.md) |
| Gyruss (Konami, 1983) | ★ `gyruss` (the demo needs only this); `gyrussce` (Centuri); bootlegs `venus`, `gyrussb` (MAME: "bootleg?"); all in `gyruss.zip` in a merged set | [konami-gyruss.md](konami-gyruss.md) |
| Elevator Action (Taito, 1983) | ★ `elevator` and ★ `elevatorb` (the demo needs both; in a merged set `elevatorb` is inside `elevator.zip`), `elevatora`; needs the device ROM `m68705p5` | [taito-elevator-action.md](taito-elevator-action.md) |
| Popeye (Nintendo, 1982) | `popeye`, `popeyeu`, `popeyef`, `popeyej`, `popeyejo`; bootlegs ★ `popeyebl`, ★ `popeyeb2`, `popeyeb3`; kit `popeyehs` | [nintendo-popeye.md](nintendo-popeye.md) |
| Mandinga (Spanish Amidar bootlegs, 1982) | `mandingac`, `mandingarf`, `mandinga`, `mandingag`, `mandingaeg`, `mandinka`, `amidars`, `amidar` (merged sets keep the clones inside `amidar.zip`) | [mandinga.md](mandinga.md) |
| Return of the Invaders (Taito, 1985) | `retofinv`; bootlegs `retofinvb`, `retofinvb1`, `retofinvb2`, `retofinvb3`, `retofinvbv` (all in `retofinv.zip` in a merged set) | [return-of-the-invaders.md](return-of-the-invaders.md) |
| Tiger Heli (Toaplan / Taito, 1985) | `tigerh`, `tigerhj`; bootlegs `tigerhb1`, `tigerhb2`, `tigerhb3`, `tigerhb4` | [tiger-heli.md](tiger-heli.md) |
| Choplifter (Sega, 1985) | `choplift`, `chopliftu`, `chopliftbl` (one merged zip, `choplift.zip`) | [choplifter.md](choplifter.md) |
| Arkanoid (Taito, 1986) | `arkanoidjb` (the set every address is read in), `arkanoid`, `arkanoiduo`, `arkanoidu`, `arkanoidj`, `arkanoidja`, `arkanoidpe`, `arkatour`, `arkatour2`; bootlegs `arkanoidjbl`, `arkanoidjbl2`, `ark1ball`, `arkangc`, `arkangc2`, `arkblock`, `arkbloc2`, `arkbloc3`, `block2`, `arkgcbl`, `arkgcbla`, `paddle2`, `arkatayt`, `arktayt2`; `arkaboot` lacks two Z80 files | [arkanoid.md](arkanoid.md) |
| Cosmic Alien (Universal, 1979) | `cosmica1` (first version), `cosmica` (version II); also `cosmica2a`, `cosmica22`, `cosmica23` | [universal-cosmic-alien.md](universal-cosmic-alien.md) |
| Sengoku no Jieitai / No Man's Land (Universal, 1980) | `nomnlnd`; `nomnlndg` (Gottlieb licence) | [universal-no-mans-land.md](universal-no-mans-land.md) |
| Space Attack II (bootleg, 1980) | `spaceat2`; `sinvzen` (Super Invaders), `invader4` (Space Invaders Part Four) | [space-attack-ii.md](space-attack-ii.md) |
| Grand Champion (Taito, 1981) | `grchamp`; also `grchampa`, `grchampb` | [taito-grand-champion.md](taito-grand-champion.md) |
| Front Line (Taito, 1982) | `frontlin`; also `frontlina` | [taito-front-line.md](taito-front-line.md) |
| The Tin Star (Taito, 1983) | `tinstar`; also `tinstara` | [taito-tin-star.md](taito-tin-star.md) |
| Congo Bongo / Tip Top (Sega, 1983) | `congo`; also `congoa`, `tiptop` | [sega-congo-bongo.md](sega-congo-bongo.md) |
| Astro Fighter (Data East, 1979) | `astrof`; also `astrof2`, `astrof3`, `astroft`, and the bootlegs `abattle`, `abattle2`, `acombat`, `acombat3`, `acombat4`, `acombato`, `afire`, `asterion`, `astroff`, `astroff2`, `sstarbtl`, `strfight` | [data-east-astro-fighter.md](data-east-astro-fighter.md) |
| 18 Holes Pro Golf (Data East, 1981) | `progolf`; also `progolfa` | [data-east-18-holes-pro-golf.md](data-east-18-holes-pro-golf.md) |
| Minky Monkey (Technos Japan, 1982) | `mmonkey`; also `mmonkeyj` | [technos-minky-monkey.md](technos-minky-monkey.md) |
| Mouser (UPL, 1983) | `mouser`; also `mouserc` | [upl-mouser.md](upl-mouser.md) |
| Check Man (Zilec-Zenitone, 1982) | `checkman`; also `checkmanj` (Jaleco licence) | [zilec-check-man.md](zilec-check-man.md) |
| Exerion (Jaleco, 1983) | `exerion`; also `exeriont` (Taito America licence), and the bootlegs `exerionb`, `exerionb2`, `exerionba`, `irion` | [jaleco-exerion.md](jaleco-exerion.md) |
| Exerizer / Sky Fox (Jaleco, 1987) | `exerizer` (inside `skyfox.zip` in a merged set); also `skyfox` (Nichibutsu USA licence) and the bootleg `exerizerb` | [jaleco-exerizer.md](jaleco-exerizer.md) |
| P-47 (NMK / Jaleco, 1988) | `p47`; also `p47a`, `p47j`, `p47je` and the bootleg `p47bl` | [jaleco-p-47.md](jaleco-p-47.md) |
| Task Force Harrier (NMK / UPL, 1989) | `tharrier`; also `tharrieru`, and the bootleg `tharrierb` (needs `m68705r3`) | [nmk-task-force-harrier.md](nmk-task-force-harrier.md) |
| Crazy Climber (Nichibutsu, 1980) | ★ `cclimberj`; also `cclimber`, `cclimbera`; bootlegs `ccboot`, `ccboot2`, `ccbootmm`, `ccbootmr`, `cclimbroper`, `cclimbrrod` | [nichibutsu-crazy-climber.md](nichibutsu-crazy-climber.md) |
| Moon Cresta copies (Spanish bootlegs, 1980) | ★ `mooncreg`, `mooncptc`, `mooncreg2`; also `mooncrsl`, `mooncrecm`, `mooncrstso`, `meteora`, `smooncrs`, `mutacion`, `ataqandr`, `sirio2`, `floritas`, `floritasm`, `mooncrs4`, `spcdrag`, `sstarcrs` (all in `mooncrst.zip` in a merged set) | [moon-cresta-bootlegs.md](moon-cresta-bootlegs.md) |
| Moon Shuttle (Nichibutsu, 1981) | `mshuttle`; also `mshuttle2`, `mshuttlea`, `mshuttlej`, `mshuttlej2` | [nichibutsu-moon-shuttle.md](nichibutsu-moon-shuttle.md) |
| Gomoku Narabe Renju (Nichibutsu, 1981) | `gomoku` | [nichibutsu-gomoku.md](nichibutsu-gomoku.md) |
| Soldier Girl Amazon (Nichibutsu, 1986) | `amazon`; also `amazont`, `amatelas` | [nichibutsu-soldier-girl-amazon.md](nichibutsu-soldier-girl-amazon.md) |
| Victorious Nine (Taito, 1984) | `victnine` | [taito-victorious-nine.md](taito-victorious-nine.md) |
| Buggy Challenge (Taito, 1984) | `buggychl`; also `buggychlt` (Tecfri licence) | [taito-buggy-challenge.md](taito-buggy-challenge.md) |
| Exidy 440 games (Exidy, 1983–89) | ★ `crossbow`, `combat`, `chiller`, `claypign`; also `cheyenne`, `catch22`, `cracksht`, `topsecex`, `hitnmiss`, `hitnmiss2`, `whodunit`, `whodunit8`, `showdown`, `showdown4`, `yukon`, `yukon1` | [exidy-440.md](exidy-440.md) |
| Go Go Mr. Yamaguchi (Kaneko / Taito, 1985) | `yamagchi` | [taito-go-go-mr-yamaguchi.md](taito-go-go-mr-yamaguchi.md) |
| Slap Fight / Alcon (Toaplan / Taito, 1986) | `slapfigh`; also `alcon`, `slapfigha`; bootlegs `slapfighb1`, `slapfighb2`, `slapfighb3`, `slapfighm` | [taito-slap-fight.md](taito-slap-fight.md) |
| Daikaiju no Gyakushu (Taito, 1986) | `daikaiju` | [taito-daikaiju-no-gyakushu.md](taito-daikaiju-no-gyakushu.md) |

---

## Lead worth following: MAME bug #09074

MAME Testers bug 9074 (found in 0.273, verified, unfixed): on `lrescue`, `desterth`, `escmars`,
`grescue`, `mlander`, `lrescueabl`, `lrescuem` and `lrescuem2`, **rescuing the first person in stage 1
gives you a credit**, on all clones except `resclunar`.
Unexplained so far. One candidate: the game's music player has its own coin check (`$4D69`), separate
from the interrupt one, so the rescue jingle may be where the extra credit comes from. Worth tracing.

## Bagman ownership mark (Valadon Automation, 1982–84)

| Sets | Notes |
|---|---|
| `bagman`, `bagnard`, `bagnarda`, `bagnardi`, `bagnardio`, `bagmans`, `bagmans3`, `bagmans4`, `bagmanj`, `bagmanf` | the mark shows in MAME |
| `sbagman`, `sbagman2`, `sbagmans`, `sbagmani` | Super Bagman: the mark shows in MAME |
| `bagmanmc`, `bagmanm2`, `bagmanm3` | bootlegs on Moon Cresta hardware: call blanked |
