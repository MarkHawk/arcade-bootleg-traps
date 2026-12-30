# Bootleg boards that gave away free games: hidden anti-piracy traps and ownership marks in 1979–89 arcade code

Some 1979–89 arcade games hid code that punished copied boards: free credits on Taito and Atari copies, locked or quietly spoiled games from Konami, Nintendo, Williams, Sega, Data East, UPL and Nichibutsu, by 1985–86 free lives, drifting memory and a bootleg's own copy check from Taito, Toaplan and Sega, from 1984 to 1989 Exidy boards that refuse another game's settings chip, and in 1989 an NMK game whose player can't be hit past 1,000,000 points. This repo traces those checks in the original ROMs and runs them in MAME, against the real bootlegs that survive. The standout: in MAME, the ROMs of a real Mr. Do! bootleg give 41 credits for the diamond instead of 1.

It covers sixty-eight arcade games from 1979 to 1989 (plus Hoei's Mayday, a reworked Defender, the Spanish Mandinga bootlegs of Konami's Amidar, and the Spanish bootlegs of Nichibutsu's Moon Cresta): what each does when its anti-copy checks fail, or what its ownership mark shows, and what the bootlegs did about them. Everything here comes from disassembly and emulation, not real hardware.

## The short version

**★ New** marks findings not found in the earlier accounts checked. **New research** marks work on a previously known check. Ownership marks are hidden notices that prove whose code it is. All the tests here are in emulation, not on arcade boards. See [Prior art](#prior-art) and [Caveats](#caveats).

| Game | Maker | Year | What the protection does | What the bootlegs did | Demo | Prior art / new discoveries |
|---|---|---|---|---|---|---|
| [**Mr. Do!**](docs/universal-mr-do.md) | Universal | 1982 | a protection chip, plus [checksums](#terms-used) over the code that reads it; a failed diamond sum sets the credits to the wrong number | **Mr. Du! trips a sum in MAME: the diamond gives 41 credits instead of 1**; Mr. Lo! removed the protection; the rest kept the chip | [GIF](#mr-do-universal-1982) | Previously known: the protection chip. **★ New:** the two software checks and the 41 credits on Mr. Du!. |
| [**Lunar Rescue**](docs/lunar-rescue.md) | Taito | 1979 | an altered "© TAITO CORPORATION" leaves a free-credit combo armed: 3 credits for P1 Start + Fire + Right in attract mode | three copies pay out (Destination Earth, Escape from Mars, Moon Lander set 2); Rescate Lunar patched the trap out | [GIF](#lunar-rescue-taito-1979) | **★ New:** the trap, how the copyright arms it, and the three bootlegs it works on. |
| [**Space Invaders Part II**](docs/space-invaders-part-ii.md) | Taito | 1979 | a missing ground link on the board arms a free-credit combo: 2 credits for P1 Start + P2 Start + Fire + Left | all six MAME sets (Taito's and the licensed copies) carry the trap; which real boards had the link missing is unknown | [GIF](#space-invaders-part-ii-taito-1979) | Previously known: the board reset (2022). **★ New:** the free-credit trap and the second trap that never pays. |
| [**Galaxy Wars**](docs/universal-galaxy-wars.md) | Universal | 1979 | a port check, plus a [sum](#terms-used) over the maker's name that waits for the 32nd game, then stops the coins | two Star Wars bootlegs blanked the name and switched the check off (in MAME) | [GIF](#galaxy-wars-universal-1979) | Previously known: the port check (MAME's `8080bw.cpp`). **★ New:** the name sum, its delay and the coin lock (limited search). |
| [**Cosmic Guerilla**](docs/universal-cosmic-guerilla.md) | Universal | 1979 | a [sum](#terms-used) over the program at every game over; on a failure, half the time, the coin counter is set to `$FFFF` and the player's money is lost (in MAME, on two bytes MAME rewrites) | the Spanish bootleg has the branch to the check replaced; who replaced it is not known | [GIF](#cosmic-guerilla-universal-1979) | **★ New (limited search):** the self-check, its penalty, and that it causes the stall. The stall itself was already known to MAME's developers. |
| [**Cosmic Alien**](docs/universal-cosmic-alien.md) | Universal | 1979 | reads the maker's name back off the screen: the U in the first version, all nine letters in version II; if it is wrong, the player's gun never fires | no bootleg known in MAME (simulated here) | [GIF](#cosmic-alien-universal-1979) | **★ New (limited search):** the check in both versions and the dead gun. |
| [**Astro Fighter**](docs/data-east-astro-fighter.md) | Data East | 1979 | two bytes of the "©DECO" logo picture; if the first is wrong, **shot enemies come back**; if the second is wrong, the stack is moved at the mother ship, with nothing to see | six bootlegs (Astro Combat, Astro Fire, Asterion) missed the second check, with no visible effect in MAME; five changed both checks to suit, and one cut them out | [GIF](#astro-fighter-data-east-1979) | **★ New (limited search):** both checks, their penalties and what each bootleg did. |
| [**Asteroids Deluxe**](docs/asteroids-deluxe.md), revisions 1 and 2 | Atari | 1980 | an altered copyright line gives 2 credits at about 1 in 3 qualifying high-score game overs (simulated here) | no dumped bootleg with its copyright changed is known (simulated here) | [still](#asteroids-deluxe-atari-1980) | Previously known: the high-score credit trap (Atari's source code). **New research:** seen working in MAME, how often it paid, and that revision 3 has none of it. |
| [**Centipede**](docs/centipede.md) | Atari | 1980 | no genuine [POKEY](#terms-used) sound chip: extra credits at every game start | six bootlegs without a POKEY: three removed or neutralised the check, three left it in | [still](#centipede-atari-1980) | Previously known: the POKEY check. **New research:** what the six bootlegs did about it. |
| [**Battlezone**](docs/atari-battlezone.md) | Atari | 1980 | a sum over the drawn copyright is the price of a game; altered, each Start adds 26 credits, and the second bonus tank stops the game (checks published by McFadden) | Desert Wars kept the copyright: unaffected | [GIF](#battlezone-atari-1980) | Previously known: both checks (McFadden). **New research:** what they do in MAME and why Desert Wars is unaffected. |
| [**Defender**](docs/williams-defender.md), with Hoei's Mayday | Williams | 1980 | if the WILLIAMS logo ends somewhere else or loses its red, random bytes of the game's variables get overwritten in play (published); Mayday (Hoei): a read-back the board must answer | five bootlegs kept the logo's last 10 bytes and pass in MAME; the eight built on the White label never had the trap; without the answer, Mayday freezes in MAME | [still](#defender-williams-1980) | Previously known: Defender's logo trap and Mayday's protection. **New research:** the Defender bootlegs. **★ New:** what Mayday checks. |
| [**Draw Poker HI-LO / HI-LO Double Up Joker Poker**](docs/kramer-draw-poker.md) | M. Kramer | 1980 | hidden notice appears when Stand + Cancel are held as two pair or better is scored | `krampcb5` retains the notice and trigger in MAME. Joker Poker 54 identity unestablished | [GIF](#draw-poker-hi-lo--hi-lo-double-up-joker-poker-m-kramer-1980) | Previously known: the hidden notice (1986). **★ New trigger (the court opinion and Atari Compendium describe the notice after an abnormal button sequence; buttons and hand not published):** Stand + Cancel held as a hand of two pair or better is scored. **★ New:** which dumped bootleg has it. |
| [**Red Baron**](docs/atari-red-baron.md) | Atari | 1980 | two silent checks that arm only once the high-score table fills: a RANDOM that doesn't behave like a genuine POKEY's stalls the game until the watchdog reboots it; an altered copyright line breaks frames in play | no bootleg known in MAME (forced in MAME here) | [GIF](#red-baron-atari-1980) | Previously known: the two checks and when they arm (Atari's source code). **★ New (limited search):** what the player sees when each fails, in MAME. |
| [**Space Panic**](docs/universal-space-panic.md) | Universal | 1980 | nine sums over the program and title, some starting from the title's own characters; unplayable game or black screen (in MAME); ownership mark: a hidden second name | no bootleg known in MAME (simulated here) | [GIF](#space-panic-universal-1980) | **★ New:** the sums, the characters used as addresses and the hidden name (limited search). |
| [**Sengoku no Jieitai / No Man's Land**](docs/universal-no-mans-land.md) | Universal | 1980 | reads the drawn maker's line back off the screen; if it is wrong, the **enemy** tanks are taken away one by one, at random moments | no bootleg known in MAME (simulated here) | [GIF](#sengoku-no-jieitai--no-mans-land-universal-1980) | **★ New (limited search):** the check and the vanishing enemy tanks. |
| [**Space Attack II**](docs/space-attack-ii.md) | bootleg (Video Games UK) | 1980 | a slow [sum](#terms-used) over its whole 8 KB ROM, not a name check; if it is wrong, the screen fills with stripes and the game resets after about 4.5 minutes | the check came with Super Invaders, which it copies; the bootleg updated the wanted byte, so it passes in MAME. Space Invaders Part Four blanked it | [GIF](#space-attack-ii-video-games-uk-bootleg-1980) | Previously known: that it is a bootleg of Super Invaders (MAME's `8080bw.cpp`). **★ New (limited search):** the sum, the reset and where it came from. |
| [**Crazy Climber**](docs/nichibutsu-crazy-climber.md) | Nichibutsu | 1980 | compares the maker's name with a hidden copy; if it is wrong, the machine **gives itself 5 credits** each time the title page is drawn | two bootlegs still fail the check, with the credits set to 0; two made it their own | [GIF](#crazy-climber-nichibutsu-1980) | Previously known (Kerry Stillin, Atari Compendium): the name check. **New research:** the hidden copy, the effect in MAME, and what six bootlegs did. |
| [**Moon Cresta copies**](docs/moon-cresta-bootlegs.md) (Spanish bootlegs) | bootleggers (Nichibutsu's Moon Cresta) | 1980 | none found in Nichibutsu's own sets looked at; **the bootleggers added checks to guard their own names**: change one and the game breaks, sometimes only after six good games | **`mooncreg` fails its own check in MAME, untouched**: it blanked the name its check still wants | [GIF](#moon-cresta-copies-spanish-bootlegs-1980) | **★ New (limited search):** the name checks, how one is armed, and the penalties. |
| [**Space Dungeon**](docs/taito-space-dungeon.md) | Taito America | 1981 | silent checksums over code, one delayed to the 64th event; enemies or the thief drawn wrongly; the "STOLEN" message is never shown | no bootleg known in MAME | [GIF](#space-dungeon-taito-america-1981) | Previously known: the hidden message. **★ New:** the silent checksums and the 64-event delay. |
| [**Stargate**](docs/williams-stargate.md) | Williams | 1981 | two disguised ROM sums; a failed one corrupts a random byte of the game's variables; a genuine board also trips one once at power-up, in MAME | no bootleg known in MAME (simulated here) | [table](#stargate-williams-1981) | Previously known: the checks in Williams' source. **New research:** checking the shipped ROMs and the power-up fault. |
| [**Williams' hidden screens**](docs/williams-ownership-screens.md) (Stargate, Robotron, Joust, Splat!, Bubbles, Sinistar, Blaster, Inferno, Joust 2) | Williams | 1981–86 | ownership mark: a screen naming Williams that the controls bring up; the source of Sinistar, Robotron and Stargate ties theirs to court or copying | not looked at | [eggs repo](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#williams-hidden-screens) | Previously known: the Bubbles, Joust, Robotron, Stargate and Sinistar steps. **★ New:** the game-by-game list and the source comments (limited search). |
| [**Grand Champion**](docs/taito-grand-champion.md) | Taito | 1981 | a [sum](#terms-used) over the maker's line at every start; if it is wrong, the **player gets a free credit** each time and the operator loses | no bootleg known in MAME (simulated here) | [GIF](#grand-champion-taito-1981) | **★ New (limited search):** the name sum and the free credit. |
| [**18 Holes Pro Golf**](docs/data-east-18-holes-pro-golf.md) | Data East | 1981 | a [sum](#terms-used) over the "©DECO" line as a ball is holed; if it is wrong, the total becomes the number of tries left: **170 instead of 1** | no bootleg known in MAME (simulated here) | [GIF](#18-holes-pro-golf-data-east-1981) | **★ New (limited search):** the name sum and the extra tries. |
| [**Moon Shuttle**](docs/nichibutsu-moon-shuttle.md) | Nichibutsu | 1981 | compares the maker's name with a hidden copy; if it is wrong, **the credit just paid for is taken away** | no bootleg known in MAME (simulated here) | [GIF](#moon-shuttle-nichibutsu-1981) | **★ New (limited search):** the name check and the lost credit. |
| [**Gomoku Narabe Renju**](docs/nichibutsu-gomoku.md) | Nichibutsu | 1981 | the same kind of check as Moon Shuttle's: a wrong name **takes the credit away** | no bootleg known in MAME (simulated here) | [GIF](#gomoku-narabe-renju-nichibutsu-1981) | **★ New (limited search):** the name check and the lost credit. |
| [**Donkey Kong Jr.**](docs/nintendo-donkey-kong-jr.md) | Nintendo | 1982 | a changed copyright tile breaks the vine table: Jr. can't hold a vine | all eight working bootlegs pass: five dodged it (letters blanked in the graphics [ROM](#terms-used), or the screen address moved); three left the copyright line alone | [GIF](#donkey-kong-jr-nintendo-1982) | Previously known: the piracy check. **New research:** how the bootlegs dodged it and the fault in the E kit. |
| [**Popeye**](docs/nintendo-popeye.md) | Nintendo | 1982 | a device decodes the level data; three software sums on top (test mode, random lives, a lost credit) | two bootlegs imitated the device with a 32-byte PROM and switched off the power-on and high-score ROM sums | [GIF](#popeye-nintendo-1982) | Previously known: the protection device. **★ New:** the three software checks and how the bootlegs handled them. |
| [**Mandinga**](docs/mandinga.md) (Spanish Amidar bootlegs) | bootleggers (Konami's Amidar) | 1982 | Konami's own Amidar and Video Hustler have no copy check; the bootleg boot ROM adds one | `mandingac` and `mandingarf` sum their own on-screen text: one changed title letter restarts the board about every 10 frames in MAME | [GIF](#mandinga-spanish-amidar-bootlegs-1982) | **★ New:** the boot ROM's checksum of the on-screen text (limited search). Footnote only: a bonus-credit hook whose effect on real hardware is unknown. |
| [**Bagman**](#bagman-valadon-automation-1982) | Valadon Automation | 1982 | ownership mark: a hidden maker's credit on a button and coin chord during play, after which the game freezes | three bootlegs on Moon Cresta hardware keep the code but blank the call, in MAME | [GIF](#bagman-valadon-automation-1982) | **★ New:** the credit screen and the blanked call (limited search). |
| [**Front Line**](docs/taito-front-line.md) | Taito | 1982 | reads TAITO back off the screen and sums it, plus two slow ROM [sums](#terms-used); a wrong name turns the last digit of the score into a letter | no bootleg known in MAME (simulated here) | [GIF](#front-line-taito-1982) | **★ New (limited search):** the name sum, the ROM sums and the spoiled score. |
| [**Minky Monkey**](docs/technos-minky-monkey.md) | Technos Japan | 1982 | a [sum](#terms-used) over the whole screen while the staff page is up; if it is wrong, the game starts again every 24 seconds and never reaches its demo | no bootleg known in MAME (simulated here) | [GIF](#minky-monkey-technos-japan-1982) | **★ New (limited search):** the screen sum and the restart. |
| [**Check Man**](docs/zilec-check-man.md) | Zilec-Zenitone | 1982 | compares one hidden letter of ZILEC with a second copy as each game starts; if it is wrong, **the credit is taken and the game never starts** | no bootleg known in MAME (simulated here) | [GIF](#check-man-zilec-zenitone-1982) | **★ New (limited search):** the letter check and the lost credit. |
| [**Track & Field**](docs/konami-track-and-field.md) | Konami | 1983 | an edited copyright line, the code that draws it or one data byte locks the board, some checks only after 50, 1,500 or 4,000 games | Atlant Olimpic (1996) trips check 6 in MAME and freezes at the attract demo | [GIF](#track--field-konami-1983) | Previously known: earlier Konami checks, and the hidden "©KONAMI 1983" ownership mark with its steps (cmonkey, UKVAC, 2016). **Previously known (cmonkey, UKVAC, 2016):** its trigger. **★ New:** the game counters, permanent arming and the Atlant Olimpic failure. |
| [**Gyruss**](docs/konami-gyruss.md) | Konami | 1983 | 29 ROM sums and 5 read-backs of the drawn "© KONAMI" on the main Z80, running all the time; failure resets, hangs or derails the game; a copyright edit with the sums fixed gives free play (simulated here) | Venus removed or patched nearly every check: none acts in MAME, but its mid-distance kills are silent; gyrussb's balanced patch trips nothing | [GIF](#gyruss-konami-1983) | Previously known: ROM checks and the Venus patch (2015). **★ New:** the fuller list of checks, free play and the missing Venus sound (see Prior art about the unchecked 2015 attachment). |
| [**Elevator Action**](docs/taito-elevator-action.md) | Taito | 1983 | a 68705 [MCU](#terms-used) supplies Z80 code and checks a heartbeat; ROM sums stop the game or, after 6 min 55 s, make the MCU write an "8" on screen | `elevatorb` stores the MCU's code in a ROM and removes every check; plays the same in MAME, with a graphics glitch from its patched sum, seen once in natural play in MAME | [GIF](#elevator-action-taito-1983) | Previously known: the MCU and the bootleg crack. **★ New:** the code it supplies, the '8' and the bootleg's graphics glitch. |
| [**The Tin Star**](docs/taito-tin-star.md) | Taito | 1983 | a [sum](#terms-used) over the name TAITO; if it is wrong, the game jumps into the wrong code as play starts, resets and stops at BAD HW | no bootleg known in MAME (simulated here) | [GIF](#the-tin-star-taito-1983) | **★ New (limited search):** the name sum and the crash. |
| [**Congo Bongo / Tip Top**](docs/sega-congo-bongo.md) | Sega | 1983 | seven checks around the "© SEGA 1983" line and each other; one changed digit **resets the machine and loses every credit** as a game starts, other changes slow the game down, give free credits or wipe the score | no bootleg known in MAME (simulated here) | [GIF](#congo-bongo--tip-top-sega-1983) | **★ New (limited search):** the seven checks and their penalties. |
| [**Mouser**](docs/upl-mouser.md) | UPL | 1983 | a [sum](#terms-used) over six letters of the maker's line; if it is wrong, **nobody can climb the ladders** | no bootleg known in MAME (simulated here) | [GIF](#mouser-upl-1983) | **★ New (limited search):** the name sum and the dead ladders. |
| [**Exerion**](docs/jaleco-exerion.md) | Jaleco | 1983 | several checks on the program and the drawn JALECO line, some of them late in play; failures reset the game or, from a top score of 80,000, set 255 credits | none trips a check: two removed most penalties, one removed them all | [GIF](#exerion-jaleco-1983) | Previously known: the checks and penalties, in MAME's [`exerion.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/exerion.cpp) (notes by Stephh). **Added here:** what three more bootlegs did, and a demonstration. |
| [**Time Pilot '84**](docs/konami-time-pilot-84.md) | Konami | 1984 | an edited "© KONAMI" or stored message: the check that runs every frame flips the screen and swaps the controls on alternate frames, two other checks take all the lives, and the rare checks on the copyright print an accusation | no bootleg known (simulated here) | [GIF](#time-pilot-84-konami-1984) | Previously known: sabotage in earlier games. **★ New:** the accusation, screen flip, control swap and lost lives in '84 (limited search). |
| [**Victorious Nine**](docs/taito-victorious-nine.md) | Taito | 1984 | a [sum](#terms-used) over the drawn name TAITO during the first inning; if it is wrong, play freezes | no bootleg known in MAME (simulated here) | [GIF](#victorious-nine-taito-1984) | **★ New (limited search):** the name sum and the freeze. |
| [**Buggy Challenge**](docs/taito-buggy-challenge.md) | Taito | 1984 | a [sum](#terms-used) over the drawn name TAITO; if it is wrong, the **player gains fuel** at every jump or hit, so a coin lasts longer and the operator loses | no bootleg known in MAME (simulated here) | [GIF](#buggy-challenge-taito-1984) | **★ New (limited search):** the name sum and the extra fuel. |
| [**Exidy 440 games**](docs/exidy-440.md) (Cheyenne, Combat / Catch-22, Crackshot, Clay Pigeon, Chiller, Top Secret, Hit 'n Miss, Who Dunit, Showdown, Yukon) | Exidy | 1984–89 | a game that finds **an earlier game's signature in the settings chip** stops with HARDWARE DOWN; a hidden switch line releases it, wipes the scores and greets "Benny". The year in the copyright notice is turned into a jump to a wiring check | no bootleg known in MAME (a swapped chip and patched copies here) | [GIF](#exidy-440-games-exidy-198489) | Previously known: the wiring check and three protection chips (MAME's `exidy440.cpp`); the bytes that raise the chip error, and the messages, in five games (The Cutting Room Floor); erasing or overwriting the chip to clear the error on Chiller conversions (owners, 2019). **★ New (limited search):** that the bytes are an earlier game's signature, who signs and who refuses, the release line, and the year used as a jump. |
| [**Return of the Invaders**](docs/return-of-the-invaders.md) | Taito | 1985 | two checks feed one penalty: five tiles read off the screen must spell TAITO, and a slow ROM sum takes about 50 minutes of play; if either fails, every second lost life is free; a 68705 also answers three lighter checks | all four no-MCU bootlegs fail the checks and NOP exactly the three bytes that act on them; Video Dens (Madrid) also changed the copyright | [GIF](#return-of-the-invaders-taito-1985) | Previously known: the MCU and the bootlegs. **★ New:** the TAITO text check and slow ROM sum that make every second life free, the bootleggers' NOP. |
| [**Tiger Heli**](docs/tiger-heli.md) | Toaplan / Taito | 1985 | three 68705 checks: a power-on test, a random check that arms a delayed sound-CPU reset, and a data round trip that stops "1UP" blinking | four bootlegs dealt with all three; `tigerhb1` added a copy check of its own that halts it at the 16th miss in MAME | [GIF](#tiger-heli-toaplan--taito-1985) | Previously known: the 68705 and MAME's "seems patched" comments. **New research:** how each bootleg handles the three checks. **★ New:** `tigerhb1`'s own copy check (limited search). |
| [**Choplifter**](docs/choplifter.md) | Sega | 1985 | an 8751 microcontroller that halts the Z80 and checks its ROM in three layers: a sum (wrong: the game never starts), a CRC (wrong alone: one RAM byte incremented every 1,513 frames) and a data check (wrong: a random jump, then a crash) | Sega's own unprotected build moves the work into Z80 code; the bootleg rewrote it as a short Z80 routine and answers the checks | [GIF](#choplifter-sega-1985) | Previously known: the 8751 hookup (PR #2074, `system1.cpp`) and the 315-5151 decap. **★ New:** what the three check layers do and how the bootleg answers them. |
| [**Go Go Mr. Yamaguchi**](docs/taito-go-go-mr-yamaguchi.md) | Kaneko / Taito | 1985 | a [sum](#terms-used) over the TAITO CORP line; if it is wrong, the game jumps to a random address in play and restarts | no bootleg known in MAME (simulated here) | [GIF](#go-go-mr-yamaguchi-kaneko--taito-1985) | Previously known: reads MAME's `tsamurai.cpp` marks "protection?", a different thing. **★ New (limited search):** the name sum and the random jump. |
| [**Arkanoid**](docs/arkanoid.md) | Taito | 1986 | a 68705 [MCU](#terms-used) test at power-on, then a Z80 comparison of two copies of the same 109 bytes; on a mismatch the Z80's refresh register is written into the credits and two score addends (forced in MAME) | none of 14 bootlegs kept it passing with matching edits to both copies: 3 kept the MCU, 9 replaced the comparison, the 2 Tayto sets removed its mismatch branch | [GIF](#arkanoid-taito-1986) | Previously known: the MCU protection and MAME's substitute MCU (`arkanoid.cpp`). **★ New:** the duplicate-code comparison and its credit and score writes; the bootleg MCU's ball-speed reply. |
| [**Slap Fight**](docs/taito-slap-fight.md) | Toaplan / Taito | 1986 | four slow ROM [sums](#terms-used), not a name check; the first to fail gives a brief glitch, the second stops the game about 13 minutes in (the other two: code only) | all four bootleg sets looked at have the checks switched off. In `slapfighb1` the sums still run and all four fail in MAME, but nothing acts on them; the other three are from the code | [GIF](#slap-fight-toaplan--taito-1986) | Previously known: the 68705 (MAME's `slapfght.cpp`). **★ New (limited search):** the four sums, the stop and how the bootlegs' checks are switched off. |
| [**Daikaiju no Gyakushu**](docs/taito-daikaiju-no-gyakushu.md) | Taito | 1986 | seven ROM [sums](#terms-used) that step through the ROM differently, not a name check; one of them, about a minute in, makes play freeze or restart (the others: code only) | no bootleg known in MAME (simulated here) | [GIF](#daikaiju-no-gyakushu-taito-1986) | **★ New (limited search):** the seven sums and the freeze. |
| [**Soldier Girl Amazon**](docs/nichibutsu-soldier-girl-amazon.md) | Nichibutsu | 1986 | a protection chip supplies 16 bytes of the program; if they do not add up, **the player, enemies and shots are never drawn** | no bootleg known in MAME (simulated here) | [GIF](#soldier-girl-amazon-nichibutsu-1986) | **★ New (limited search):** the sum over the chip's code and the invisible game. |
| [**Exerizer / Sky Fox**](docs/jaleco-exerizer.md) | Jaleco | 1987 | four small [sums](#terms-used) added up at every game from the 17th since switch-on; if they are wrong, the **player gets 248 lives** and the operator loses | `exerizerb` keeps the checks and passes | [GIF](#exerizer--sky-fox-jaleco-1987) | **★ New (limited search):** the two checks, the 248 lives and the stop after the bonus page. |
| [**P-47**](docs/jaleco-p-47.md) | NMK / Jaleco | 1988 | a [sum](#terms-used) of the whole program at switch-on, and a second one over the first when Start is pressed; a wrong one stops the game at a black screen, or makes **Start do nothing** | `p47bl` has the same main program and passes | [GIF](#p-47-nmk--jaleco-1988) | **★ New (limited search):** the two sums, the black screen and the dead Start. |
| [**Task Force Harrier**](docs/nmk-task-force-harrier.md) | NMK / UPL | 1989 | looks for a "do nothing" instruction (NOP) in its program at switch-on: if there is one, black screen. Also checks its first talk with the protection chip: if that was altered, **hits on the player stop counting** once the score passes 1,000,000 | `tharrierb` answers the chip with its own replacement, keeps all three checks and passes | [GIF](#task-force-harrier-nmk--upl-1989) | Previously known: the protection chip and its exchange with the game (MAME's `nmk16.cpp`). **★ New (limited search):** the NOP search and its black screen, the check of the chip talk, and the hits that stop counting. |

The Lunar Rescue, Part II, Asteroids Deluxe and Centipede listings in this repo are checked against the real ROMs by
`scripts/verify.py` (Taito) and `atari/verify_atari.py` (Atari), and every free-credit trap is shown working in an
emulator, with the genuine board alongside (Part II's with an input line forced high, Asteroids Deluxe's on a simulated
bootleg). The eight later games (Battlezone, Defender with Hoei's Mayday, Space Dungeon, Stargate, Mr. Do!, Donkey
Kong Jr., Popeye and Elevator Action) were checked in MAME 0.285 with Lua scripts and MAME's debugger: any edited ROM is a copy built from your own set and alone on the ROM path,
and every run logs the bytes MAME actually loaded. Galaxy Wars, Cosmic Guerilla, Space Panic, the 1985–86 games and the Mandinga bootlegs
(Return of the Invaders, Tiger Heli, Choplifter, Arkanoid and Mandinga) were also run in MAME
0.285, with Lua scripts and recordings that are kept outside this repo for now; their pages say what was poked, patched or forced.
So were the eleven games added in December 2026 (Cosmic Alien, Sengoku no Jieitai / No Man's Land, Space Attack II, Grand Champion,
Front Line, The Tin Star, Victorious Nine, Buggy Challenge, Go Go Mr. Yamaguchi, Slap Fight and Daikaiju no Gyakushu): on
patched copies made here, with nothing poked. Slap Fight's bootleg `slapfighb1` was run untouched. Congo Bongo / Tip Top,
added in the same month, was run on patched copies too; its tests on the later towers were poked. So were Astro Fighter, 18 Holes
Pro Golf, Minky Monkey and Mouser, with nothing poked. Check Man, Exerizer and P-47 were run on patched copies with nothing poked, apart from a second test of Exerizer. Task Force Harrier was run on patched copies too: its black screen with nothing poked, its hits with the score poked once. Exerion was run on a
patched copy with the top score poked. Astro Combat, a bootleg of Astro Fighter, was run untouched; a second, longer run of it had the
fuel and ships poked. The Nichibutsu games (Crazy Climber, Moon Shuttle, Gomoku Narabe Renju and Soldier Girl Amazon) were run on patched copies as well, with
nothing poked. Of the Moon Cresta bootlegs, `mooncreg` was run untouched with real inputs, and the others on patched copies.
The Exidy 440 games were run untouched on other games' settings chips, with nothing poked; the hidden release line was written into the input recordings by a script,
and the copyright year was tested on patched copies.

Kramer's Draw Poker HI-LO was also checked in MAME 0.285, including input recording and independent playback.
Red Baron was checked in MAME 0.285 with Lua scripts, its forced reads and its one-letter change made in MAME's
memory, not in a file.
Bagman's ownership mark was checked in MAME 0.285 with recordings of real inputs, which are kept outside this repo.
So were Williams' hidden screens, with real inputs and nothing poked.

Which of these were published before, and which weren't found in the sources checked: see [Prior art](#prior-art). Limits: see [Caveats](#caveats).

---

## The makers in brief

**Taito (1979–86).** Lunar Rescue's trap is armed by an altered copyright line: in the emulator, a genuine Taito set
switches the trap off a few seconds after power-up, and a set with the copyright changed leaves it live. Part II's is armed by a missing
ground link on the board. Interpretation: both look designed to work only on copied boards.
By 1983 **Elevator Action** moves the check into a microcontroller. It answers a heartbeat and supplies code, and a
failed ROM sum earns a visible mark (the "8"), not free play. Interpretation: the "8" reads like a fault code for
whoever services the board, not a punishment for the player. The alternative, a marker that only the maker would know
to look for, fits too.

Taito, on a timeline (each entry is a game in this repo):

- **1979, free credits:** Lunar Rescue and Space Invaders Part II give free credits on copied boards.
- **1981, free credits again:** Grand Champion gives the player a credit after every start if its maker's line is changed.
- **1982 to 1985, name checks that spoil or stop play:** Front Line puts a letter in the score, The Tin Star crashes as play starts,
  Victorious Nine freezes and Go Go Mr. Yamaguchi (with Kaneko) jumps to a random address. Buggy Challenge (1984) goes the
  other way and gives the player extra fuel.
- **1983, delayed sabotage:** Elevator Action's 68705 writes an "8" on the screen after a ROM sum fails, 6 min 55 s into play.
- **1985, free lives:** Return of the Invaders makes every second lost life free once a copyright or ROM check fails.
- **1986, free credits and scores on a duplicate-code mismatch:** Arkanoid copies the Z80's refresh register into the credits and
  the score addends when two copies of the same code differ.
- **1986, slow ROM sums:** Slap Fight (with Toaplan) stops after about 13 minutes, and Daikaiju no Gyakushu freezes or restarts
  after about one. Neither checks the name as such.

Grand Champion and Buggy Challenge help the player, so it is the operator who loses. Interpretation: that is the same idea as
the 1979 traps. The other six Taito games added with them spoil or stop the game instead.

In 1985 **Return of the Invaders** hides a pair of checks (the copyright's tiles and a slow ROM sum) that make every second
lost life free if they fail. Interpretation: like the 1979 traps, it cuts the operator's takings. Its four no-MCU bootlegs
all failed the checks and NOPped the three bytes that act on them.
**Tiger Heli** (Toaplan and Taito, 1985) has three 68705 checks, one of them delayed by a sound-CPU reset. Its bootleg
`tigerhb1` stands out for adding a check of its own.

By 1986 **Arkanoid** has the check in plain Z80 code beside its MCU test: two copies of the same 109 bytes, compared
at boot, with credits and score as the penalty. Interpretation: it sits on the code a bootlegger must change to drop the MCU;
every bootleg that did so defused it.

**Universal (1979–82).** In 1979 **Galaxy Wars** sums the block that holds the maker's name, waits until the 32nd game
and then stops taking coins, and **Cosmic Guerilla** sums its whole program at every game over and, on a failure, can
swallow the next coin. **Cosmic Alien** reads its name back off the screen and, if it is wrong, the player's gun never fires.
In 1980 **Sengoku no Jieitai / No Man's Land** does the same with its maker's line and takes away the enemy tanks. **Space Panic** spreads nine sums over its program and title, takes some of their start addresses
from the title's characters and hides a second UNIVERSAL line. **Mr. Do!** guards its protection chip with checksums over
the code that reads it. A bootlegger set off that trap themselves: one real bootleg, **Mr. Du!**, put back a branch the
code it copied had lost and fixed the ROM test's sum so that its self-test passes, but in that code the branch acts on a
checksum that fails. In MAME, with the random roll for a diamond forced, **taking the diamond gives 41 credits instead
of 1**. Interpretation: these read as one line of thought, a quiet check in place of a warning: over the name or the whole
program, then with other checks hung on the name's characters, then over the code that asks a chip. The sources checked
do not show that the same people or method were behind them.

**Data East (1979–81).** **Astro Fighter** (1979) looks at two bytes of its logo picture. A wrong one brings shot enemies back; the other
moves the stack, with nothing to see. **18 Holes Pro Golf** (1981) sums its "©DECO" line and writes a wrong total over the
tries left, so a changed copy hands out 170 of them. Interpretation: the first hurts the player and the second the operator, so there is
no one policy to be seen.

**Atari (1980).** **Asteroids Deluxe** (the first two revisions) quietly gives away 2 credits at random qualifying high-score game overs once
its copyright line has been changed, and **Centipede** adds credits at every game start on a board without a genuine
[POKEY](#terms-used) sound chip. In **Battlezone**, whose checks Andy McFadden had already published, a changed copyright
makes every Start *add* 26 credits. Mostly, instead of locking up a copied board, these games make it lose money for
whoever is operating it. **Red Baron** is the exception: its POKEY check reboots the board, and its copyright sum
breaks the picture, both only once the high-score table has filled since power-on.

**Williams (1980–86).** **Defender**'s published logo trap writes random bytes into the game's variables if the
WILLIAMS logo is changed. None of its bootlegs in MAME trips it: the five that carry it kept the last 10 bytes of the
handwriting, so it still ends where the check expects, and the eight built on the White label version copied code that
never had it. **Stargate** (1981) hides two ROM sums whose failure corrupts a random byte; its own code also trips one
once at power-up. Hoei's **Mayday** (1980), a reworked White-label Defender, has a protection read-back of its own;
without an answer to it, the game freezes in MAME. Interpretation: Williams' traps spoil a copied game quietly rather
than stopping it. Nine Williams games also carry a [hidden screen](docs/williams-ownership-screens.md) that names the
maker; the source of Sinistar, Robotron and Stargate ties theirs to court or copying.

**Super Invaders and its copies (1980).** **Space Attack II**, a bootleg, resets if its 8 KB ROM has been changed. It did not add
that check: it came with Super Invaders (Zenitone-Microsec), and the bootleg updated the wanted byte. Who wrote it is not known.

**Nichibutsu (1980–86).** Three games compare the name NIHON BUSSAN with a hidden copy. **Crazy Climber** (1980) gives credits away if it is wrong;
**Moon Shuttle** and **Gomoku Narabe Renju** (1981) take the player's credit instead. **Soldier Girl Amazon** (1986) uses a chip that supplies part of the
program, and stops drawing everything that moves if that part does not add up. Interpretation: the change from giving to taking looks like a
change of mind about who should pay; it may also have been a slip, because the count then goes below zero and gives 99.

**Spanish Moon Cresta bootlegs (1980).** Electrogame, Laguna and Petaco added checks on **their own names** to their copies of Nichibutsu's game. Electrogame's
waits for six good games, and one of its two sets in MAME fails it. Interpretation: copiers guarding against other copiers, as in the
[Mandinga](#mandinga-spanish-amidar-bootlegs-1982) bootlegs and Tiger Heli's [`tigerhb1`](docs/tiger-heli.md#the-bootlegs-own-check-tigerhb1).

**M. Kramer (1980).** A hidden notice survives in the bootleg `krampcb5` in MAME.
The 1986 Andrews opinion records the notice in the defendants' game as conclusive
proof of copying. Interpretation: a copied hidden notice can identify a program's origin.

**Taito America (1981).** The "STOLEN FROM ... TAITO" message in **Space Dungeon** is never shown: the real protection is
silent code [checksums](#terms-used).

**Nintendo (1982).** In **Donkey Kong Jr.** a changed copyright means Jr. can't hold the vines; **Popeye** adds three
software sums to its protection device, one of which gives a random number of lives. No bootleg of either trips a check
in normal play.

**Technos Japan (1982).** **Minky Monkey** sums the whole screen while its staff page is up. A changed letter makes the game start
again, over and over, before its demo.

**Zilec-Zenitone (1982).** **Check Man** keeps a second, hidden copy of its maker's name and compares one letter of it at each start. A wrong
letter costs the player the credit.

**Spanish Amidar bootlegs (1982).** Konami's own Amidar and Video Hustler have no copy check that was found. The
Mandinga bootlegs `mandingac` and `mandingarf` added one: a boot ROM that sums their own on-screen text. Interpretation:
a bootleg protecting itself from re-badging; the alternative is a plain ROM test carried by the conversion's loader.

**Sega (1983–85).** **Congo Bongo / Tip Top** (1983) has seven checks that guard the SEGA line, the code that draws it and
each other. A changed digit resets the machine as a game starts; other changes slow the game, give free credits or wipe the score.
**Choplifter** (1985) uses a chip instead: its microcontroller checks the Z80's ROM in three layers, from a hang to a slow, almost invisible
drift. Sega's own unprotected build and the bootleg both moved the chip's work into Z80 code; the bootleg still answers the
checks. Interpretation: the layers read as graded severity, but the lightest does almost nothing in practice.

**UPL (1983–89).** **Mouser** (1983) sums letters of UNIVERSAL PLAYLAND from its title page. A changed letter leaves the ladders drawn but
impossible to climb. Later UPL games were searched too and no name check like it was found; that search was weaker.
**Task Force Harrier** (1989), made by NMK and sold by UPL, checks its own program instead, not a name: see NMK below.

**Jaleco (1983–88).** **Exerion** (1983) spreads its checks from switch-on to late in play. **Exerizer / Sky Fox** (1987) waits for the
seventeenth game and then hands out 248 lives. **P-47** (1988, made by NMK) sums its whole program at switch-on and refuses to start a game if the
sum itself was touched. No bootleg of the three trips a check.

**Valadon Automation (1982).** Bagman carries a hidden maker's credit that a player's inputs bring up. Three bootlegs on Moon Cresta hardware blank the call to it.

**Konami (1983–84).** Konami's checks catch edited boards, not straight copies. **Track & Field** locks up a board whose
copyright line has been edited, and half of its checks wait for 50, 1,500 or 4,000 games first, long after the board has
been sold. The ROMs of one real bootleg, **Atlant Olimpic** (1996), trip one of them in MAME. **Gyruss** sums its ROM in 29
places and reads the drawn copyright back in 5, all the time; most failures reset or derail the game, but in MAME a
copyright edit with the ROM sums fixed leaves the board on free play. Interpretation: whether that was meant as a payout
can't be told. Its bootleg **Venus** removed nearly every check and lost one sound effect to a sound number hidden in the
copyright year. **Time Pilot '84** doesn't lock up: depending on the check, it flips the screen and swaps the controls on
alternate frames, takes your lives, or prints an accusation.

**Exidy (1984–89).** Exidy's lock reacts to Exidy's own older boards: a game stops if the settings chip was signed by an earlier Exidy game, or if the
board is wired for one. From Combat (1985) on, the year in the copyright notice is turned into the jump that starts the wiring check. Interpretation: the aim was to sell
conversions, or whole boards, rather than let an old board be turned into a new game with a set of copied ROMs.

**NMK (1988–89).** NMK made games that others sold: **P-47** (1988) for Jaleco and **Task Force Harrier** (1989) for UPL. Both check their own program at switch-on and stop at a black
screen, and both have a later check on one small part of it. P-47 then refuses to start a game; Task Force Harrier waits for 1,000,000 points and then lets nothing hurt the player.
Neither bootleg trips a check.

## Terms used

- **Attract mode:** the demo loop a machine plays when nobody is playing.
- **Ownership mark:** a hidden notice that proves whose code it is.
- **Bootleg:** an unauthorised copy of a game or board, often sold under another name.
- **Checksum (or "sum"):** the total of the bytes in a block of code or data. Change one byte and the total changes, so
  a game can notice that it has been edited.
- **ROM:** the chip holding a game's program or graphics. A MAME "set" is a dump of those chips, one zip per game.
- **NVRAM (battery-backed RAM):** memory a battery keeps alive when the power is off, used for high scores and settings.
- **MCU:** a microcontroller, a small CPU with its own program, used on some boards as a protection chip (Taito's 68705).
- **PAL:** a small programmable logic chip; in Mr. Do! it answers four fixed codes, as a protection chip.
- **POKEY:** Atari's sound chip, which also has a random-number register.
- **Watchdog:** a timer that resets the board if the game stops reporting in.
- **Heartbeat:** a message one chip sends another at a fixed rate so that the other can tell it is still running.
- **Running sum:** a ROM checksum worked out a little at a time during play, not all at once.
- **Refresh register (Z80 `R`):** a counter the Z80 steps through on every instruction fetch. Its value at any moment is
  effectively random, which is why Arkanoid's check, Choplifter's jump and Go Go Mr. Yamaguchi's use it.
- **Bus master:** a chip that can halt the main CPU and read or write its memory itself. Choplifter's 8751 is one.
- **Label colours (Defender):** Williams' Defender ROM sets are named by the colour of their chip labels: Red, Blue,
  Green and White. MAME has one set for each, plus "T.T Defender" (`defenderj`), 36 bytes from Red.
- **CPUs:** the **8080** (Taito and Midway Space Invaders hardware, Space Attack II included), the **TMS9980A** (Universal's Cosmic Guerilla), the **6502** (Atari, and Data East's Astro Fighter; 18 Holes Pro Golf and Minky Monkey use versions with scrambled opcodes), the **6809** (Konami, Williams'
  Defender and Stargate, Hoei's Mayday, and Taito America's Space Dungeon) the **8751** (Sega's Choplifter microcontroller, an 8051-family part), the **68000** (P-47 and Task Force Harrier) and the **Z80** (Check Man, Exerion, Exerizer, Mr. Do!, Donkey Kong Jr., Popeye, Elevator Action, Return of the Invaders, Tiger Heli, Arkanoid, Mandinga, Choplifter, the twelve Z80 games added in December 2026, and Gyruss's main CPU; its sub CPU is Konami-1, a 6809 with
  encrypted opcodes).

---

## Lunar Rescue (Taito, 1979)

Each time the title screen draws "© TAITO CORPORATION", a routine reads three bytes of screen memory *inside the
letters of "TAITO"* and compares them with what they should be. If they match, the trap's "armed" flag is cleared and the trap is
dead: in this repo's 8080 emulator, a genuine `lrescue` disarms the trap 2.6 seconds after switch-on. But if a bootlegger changed the
copyright line, which they routinely did to sell copies under another name, the check fails and the flag stays set, so in the
emulator the combo gives free games: 3 credits for P1 Start + Fire + Right in attract mode. The real bootlegs that did this
were run in the same emulator (see below); no real board was tested.

| Genuine `lrescue` | Bootleg `desterth` (Destination Earth) |
|---|---|
| <img src="docs/img/lrescue-genuine.gif" width="360" alt="lrescue, buttons held then released: the credit counter stays at 0"> | <img src="docs/img/lrescue-desterth.gif" width="360" alt="desterth, buttons held then released: the credit counter goes to 03"> |

*In this repo's 8080 emulator, not MAME. Same buttons (P1 Start + Fire + Right) held in the attract demo, then released once the credit counter changes. Genuine: nothing. Destination Earth (a real bootleg set, unedited): 3 credits. Nothing poked. Made with `scripts/trapdemo.py --gif`.*

Full details: [docs/lunar-rescue.md](docs/lunar-rescue.md).

## Space Invaders Part II (Taito, 1979)

The trigger is the hardware, not the text: the game keeps reading two input lines (port 0, bits 1 and 3) that do
nothing else. According to the notes in MAME's driver, taken from Taito's schematic, both are **tied to ground** on
Taito's board, so the check is looking for two specific ground links. A copier who missed both got a board that
won't start; one who missed one, or wired it differently, got a board that gives free games: 2 credits for
P1 Start + P2 Start + Fire + Left in attract mode.

| Genuine wiring (port 0 = `$00`) | One line high (port 0 = `$02`) |
|---|---|
| <img src="docs/img/invadpt2-genuine.gif" width="360" alt="Part II, port 0 = 00, buttons held then released: the credit counter stays at 0"> | <img src="docs/img/invadpt2-one-line-high.gif" width="360" alt="Part II, port 0 = 02, buttons held then released: the credit counter goes to 2"> |

*In this repo's 8080 emulator, not MAME. `invadpt2`, P1 Start + P2 Start + Fire + Left held in the attract demo and then released: nothing with Taito's wiring, 2 credits with one of the two lines high. Port 0 is set by the script to `$00` on the left and to `$02` on the right: the line is forced high, not read from a real board (see Caveats). Nothing else is written. Made with `scripts/trapdemo.py --gif`.*

Full details, including the schematic, chip positions and the repair threads:
[docs/space-invaders-part-ii.md](docs/space-invaders-part-ii.md).

## Galaxy Wars (Universal, 1979)

Galaxy Wars' check of an input port is already described in MAME's driver. **★ New (limited search):** it also sums the
block of ROM that holds the name UNIVERSAL. The result is not looked at until the **32nd game since power-on**. If it is
wrong, the game switches off its coin task: banked credits still play, then it takes no more money.

The two **Star Wars** bootlegs, `starw` and `starw1`, blanked the name and overwrote the comparison, so their check
cannot fail. Of the Taito sets, `galxwarst` removed the name, shortened the sum, inverted the branch and stopped the
game counter, and `galxwarst2` keeps UNIVERSAL but shows a Taito line and always takes the pass branch.

<img src="docs/img/galxwars-name-pair.gif" width="720" alt="Galaxy Wars, genuine on the left and a patched copy reading UNIUERSAL on the right: after the 32nd game starts, a second coin gives CREDIT 01 on the genuine side and leaves CREDIT 00 on the patched side">

*Left: genuine `galxwars`. Right: a copy we patched, V of UNIVERSAL changed to U. Same inputs on both sides, nothing
poked: 32 real games. The coin inserted at frame 115,300 gives CREDIT 01 on the genuine side and leaves CREDIT 00 on
the patched side. In MAME.*

Full details: [docs/universal-galaxy-wars.md](docs/universal-galaxy-wars.md).

## Cosmic Guerilla (Universal, 1979)

**★ New (limited search):** the self-check, its penalty, and that it causes the stall. The stall itself was already
known to MAME's developers ([MAME Testers 05237](https://mametesters.org/view.php?id=5237); MAME's patch cures it).

At the end of every game, demo games included, Cosmic Guerilla sums its whole program. If the sum is wrong, then half
the time it sets the coin counter to `$FFFF`. **The player loses money; it does not give free credits.** With no credit,
the next coin buys nothing. With one credit banked, that credit and the next coin are both lost.

**MAME rewrites two bytes inside the routine, and every penalty result here ran on MAME's version.** With the bytes as
dumped, the genuine game stalls after a game over (about 74 minutes with no coins), because the routine returns with
`R0` not cleared. Whether real boards did this is not known: it could be a bad dump or a fault in the game as sold.
Nothing was run on a real board. **If you have an original board, does it hang after a game over?** An issue on this
repo with the answer would help.

MAME's Spanish bootleg, `cosmicgi` (Inder), has the branch to the check at `$199C` replaced, and the check would fail if
it were put back. Who replaced it is not known. A MAME developer noted in bug 05237 that the ROM holding that address
looked like an original Universal chip on the bootleg board, so Universal may have switched the check off itself. In
`$1800`-`$1BFF` the two sets differ in 6 bytes, 4 of them that branch. Interpretation: removing it cures both the stall
and the bootleg's own failing sum, so either could have been the reason.

<img src="docs/img/cosmicg-selfcheck-pair.gif" width="720" alt="Cosmic Guerilla, genuine on the left and a patched copy on the right: after the first game over the patched copy's coin counter reads 65535, and its next coin gives no credit while the genuine side starts a game">

*Left: genuine `cosmicg`. Right: a copy we patched, one byte that only the sum reads changed. Both run with MAME's two
rewritten bytes. Same inputs, nothing poked; the counter in the caption bar is read from RAM, in half credits. The coin
at frame 7,700 buys a game on the genuine side and nothing on the patched side. In MAME.*

Full details: [docs/universal-cosmic-guerilla.md](docs/universal-cosmic-guerilla.md).

## Cosmic Alien (Universal, 1979)

**★ New (limited search):** once the title is drawn, Cosmic Alien reads the maker's name back off the screen. The first
version looks at one letter, the **U of UNIVERSAL**. Version II compares **all nine letters** with the shapes in its own
font. If they don't match, the game starts normally but **the player's gun never fires**.

Both versions were seen failing in MAME (`cosmica1` and `cosmica`); the other three version II sets are code only. MAME has
no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/cosmica1-gun-pair.gif" width="720" alt="Cosmic Alien, genuine on the left and a patched copy on the right: the genuine side shoots invaders and scores 170, while the copy's gun never fires and its score stays at 0">

*Left: genuine `cosmica1`. Right: a copy we patched, with the U of UNIVERSAL changed to T (one byte). Same inputs on
both sides, nothing poked. Frames 4,200 to 5,400: at the end the genuine side has 170 points and the copy, whose gun
never fires, has 0. In MAME.*

Full details: [docs/universal-cosmic-alien.md](docs/universal-cosmic-alien.md).

## Astro Fighter (Data East, 1979)

**★ New (limited search):** Astro Fighter looks at two bytes of its own "©DECO" logo picture. The first is read at random as an enemy
formation turns. If it is wrong, it is written over the list of enemies still alive: **shot enemies come back**, and some live ones vanish. The
second is read only at the mother ship. If it is wrong, the program moves its own stack, but nothing that a player could see was found
to follow.

Five bootleg sets changed both checks to suit their own logos, and `strfight` cut them out. Six (`acombat`, `acombat3`, `acombat4`, `acombato`, `afire` and `asterion`) missed the second one. It fails on them, and in
MAME an untouched `acombat` looked the same as a copy with that check put right for as long as the game lasted. In the other five the failing byte was read in
MAME, but the mother ship was not reached. The GIF shows the first check, on a patched copy.

<img src="docs/img/astrof-survivors-pair.gif" width="720" alt="Astro Fighter, genuine on the left and a patched copy on the right, same inputs: the genuine game clears stage after stage and reaches the mother ship, while on the copy shot enemies come back and the game ends on the second stage">

*Left: genuine `astrof`. Right: a copy we patched, with one byte of the "©DECO" logo picture changed. Same recorded inputs on both
sides, nothing poked. At frame 5,320 the genuine game is at the mother ship, the fifth stage. The copy is still on the second
stage and its game is over. The inputs were aimed for the genuine game, so part of the gap is missed shots. In MAME.*

Full details: [docs/data-east-astro-fighter.md](docs/data-east-astro-fighter.md).

## Asteroids Deluxe (Atari, 1980)

**Previously known (Atari's source code):** [Atari's own source](https://github.com/historicalsource/asteroids-deluxe), public since October 2021, comments the trap
(`DSTRD0.MAC`) as a copyright error that gives two free games one time in three. A [disassembly](https://github.com/tcottrill/Asteroids-Deluxe-Full-Disassembly-and-C-Port) from
September 2026 explains it too. What this repo adds: it is seen working in MAME, how often it paid, and that revision 3
has none of it.

Asteroids Deluxe keeps **two copies** of its copyright line, "© 1980 ATARI INC": it draws one on screen and never
displays the other. When a game ends with a **new top score**, it checks every byte on screen against the hidden
copy; a bootlegger who put their own name in the copyright changed only the copy that is drawn, so the two differ,
and a flag is set for good. From then on, the board gives itself 2 credits at about 1 game over in 3, on the
high-score table. So the board pays out at random, only to people who play well, and only after someone has set a
top score. Interpretation: that would make it far harder to notice than Lunar Rescue's combo.

| Genuine board | Copyright changed |
|---|---|
| <img src="docs/img/astdelux-genuine-credits.png" width="360" alt="Asteroids Deluxe, genuine: ©1980 ATARI INC, CREDITS 0"> | <img src="docs/img/astdelux-bootleg-credits.png" width="360" alt="Asteroids Deluxe, copyright changed: ©1980 ACME INC, CREDITS 2"> |

*A simulated bootleg in MAME, not a real one. The script edits the copyright bytes in memory to "1980 ACME INC" (the zip is not changed), inserts one coin per game, leaves the ship alone and empties the high-score table at each game start, so every game ends with a new top score. The payout itself is the game's own. Made with `atari/astdelux_trap.lua`.*

Full details: [docs/asteroids-deluxe.md](docs/asteroids-deluxe.md).

## Centipede (Atari, 1980)

At power-up and at the start of every game, Centipede puts its POKEY sound chip into reset, which freezes the
chip's random-number register. It then reads that register twice and adds the difference to the credit count, so
a board without a genuine POKEY gets extra credits at every game start. This one is known: the commented
disassembly at [6502disassembly.com](https://6502disassembly.com/va-centipede/Centipede_rev4.html) calls it "add
credits if it's not a POKEY". What the MAME sets add is the bootleggers' side.

| Genuine POKEY | Random register not frozen |
|---|---|
| <img src="docs/img/centiped-genuine-powerup.png" width="360" alt="Centipede at power-up, genuine"> | <img src="docs/img/centiped-nopokey-powerup.png" width="360" alt="Centipede at power-up with the reads differing: CREDITS 3"> |

*Straight after power-up, before any coin. Made with `atari/centipede_trap.lua`, which makes only those two
reads differ.*

Full details: [docs/centipede.md](docs/centipede.md).

## Battlezone (Atari, 1980)

Both of Battlezone's checks are published, in **Andy McFadden's commented disassembly**
([6502disassembly.com](https://6502disassembly.com/va-battlezone/)); what this section adds is only what they do when
run. The game checks the *drawing* of "© ATARI 1980": a sum and an XOR over the start of each frame's vector display
list, where the copyright's character calls sit. One of them **sets the price of a game**: Start subtracts it from the
credits. On a genuine board it is 1. With one letter changed it is −26 (`$E6`), so **each Start adds 26 credits**. The
other catches the board later: at the second bonus tank (100,000 points by default) the game **stops for good**. The
one bootleg in MAME, Desert Wars, kept Atari's copyright line, so neither check fires.

<img src="docs/img/battlezone-ataro-credits.gif" width="720" alt="Battlezone, genuine on the left, ATARO on the right: the genuine credits go 1 to 0 and the second Start is ignored; ATARO goes 1 to 27, then 27 to 53 at the second Start">

*Left: genuine `bzone`. Right: "ATARI" changed to "ATARO". One coin, then Start at 9 s and at 100 s. Genuine: 1, 0,
and the second Start is ignored. ATARO: 1, 27, 53. Battlezone doesn't show the credit count, so the captions read it
from RAM. Made with `atari/demo_bzone.sh credits`.*

Full details, including the stop at 100,000 (score poked to 99,000, the kill the game's own): [docs/atari-battlezone.md](docs/atari-battlezone.md).

## Defender (Williams, 1980)

Defender's logo trap is **already published**. Williams' source code is public
([mwenge/defender](https://github.com/mwenge/defender)), and the trap has been described three times: from **Aaron
Bottegal**'s disassembly in a [nesdev thread](https://forums.nesdev.org/viewtopic.php?f=23&t=19987) (2020), by
**nowhereman999** on [Glen's Weblog](https://nowhereman999.wordpress.com/2021/08/25/back-to-defender-copy-protection-progress/)
(2021), and in [tobybuk/DefenderPort](https://github.com/tobybuk/DefenderPort). At the first attract logo, the game stores the
screen address where the WILLIAMS handwriting ends (`$6245`), if the logo colour is right. In play it compares that
value, and on a mismatch it now and then writes a random byte into its own variables. A bootleg that redraws the logo
would therefore spoil its own game, unless the drawing still ended at `$6245`. A genuine set with the logo colour
changed (one ROM byte) makes 13 such writes in about 80 s of play; unchanged, none.

What this repo adds is the bootlegs' side. **The White label version has no trap**, and the eight bootlegs in MAME
built on it never had one. **The five built on trapped code all pass it**: each rewrote the WILLIAMS handwriting table
at exactly the genuine length (351 bytes) and kept its last 10 bytes, so the drawing still ends at `$6245`. The table
draws a ship, "OPERAMATIC", "DEFENCE COMMAND", "GALAXY WARS II" or nothing, and then the small "R" of Williams'
registered mark.
Interpretation: that fits a bootlegger who knew the end point mattered, and equally one who overwrote the table from
the start and never reached its last segment; the bytes cannot tell these apart.

<img src="docs/img/defender-logo-tables.png" width="560" alt="The WILLIAMS handwriting table drawn for genuine Defender and five bootlegs: Williams, a ship, OPERAMATIC, nothing, DEFENCE COMMAND and GALAXY WARS II; every one ends at CUREND $6245, the small R of the registered mark">

*The WILLIAMS handwriting table of genuine `defender` and the five bootlegs that carry the trap, decoded from the
loaded ROMs and drawn the way the logo routine draws it; the blue box is the end point. Not a screenshot. Every table is
351 bytes and ends at `$6245`. Nothing is edited. Made with `williams/demo_logotab.sh`; the control (13 bomb writes
against none) with `williams/demo_defender.sh`.*

**Mayday** (Hoei, 1980) is a modified White-label Defender, so it has no Williams trap either. Hoei added its own
protection: the game reads back two bytes (`$A190`/`$A191`) that something on the board must answer with `$62` and
`$E2`. MAME answers them with a hack. Without that answer, `maydaya` freezes at the first object destroyed (shown on
`maydaya` only). The bootleg `batlzone` kept the protection unchanged.

<img src="docs/img/maydaya-nochip-pair.gif" width="720" alt="Mayday set 2, MAME's protection answer on the left and no chip on the right: identical until an object is destroyed at frame 5950, then the right-hand picture freezes while the left plays on">

*Left: `maydaya` with MAME's answer to the protection reads. Right: no chip (a Lua read tap returns plain RAM; no ROM
is changed). The same scripted game; at frame 5950 the first object destroyed reads `$00` against `$62`, and the right
side freezes. Nothing is poked. `williams/demo_mayday.sh` makes an equivalent pair, with the tap switched on at frame
3000 (see the doc).*

Full details, including every bootleg and the Mayday sets: [docs/williams-defender.md](docs/williams-defender.md).

## Draw Poker HI-LO / HI-LO Double Up Joker Poker (M. Kramer, 1980)

**★ New trigger (the court opinion and Atari Compendium describe the notice after an abnormal button sequence; buttons and hand not published):** Stand + Cancel held as a hand of two pair or better is scored. See the [eggs table](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#eggs-table).

The hidden Kramer notice is already published. In M. Kramer Manufacturing Co. v. Andrews,
783 F.2d 421 (4th Cir. 1986), the court says Robert Battaglia encoded it in autumn 1981,
that it appeared only after an abnormal button sequence, and that its survival in the
defendants' game was conclusive proof of copying. MAME's historical notes cite the case.
Atari Compendium lists the legend in its Easter egg contest. What this repo adds is the
exact trigger, read in the 8080 code and reproduced in MAME. Hold **Stand and Cancel together
while a final hand of two pair or better is scored**. The notice reads
**M. KRAMER INC. 9-24-80**. The hand check at **$0423 to $042e** leads to the button read
at **$0450**. Both switches must be down before scoring reaches that read. Releasing either
lets scoring continue. The exact trigger was not found in the sources checked.
[Court opinion](https://law.justia.com/cases/federal/appellate-courts/F2/783/421/41759/),
[MAME historical notes](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L78-L90),
[Atari Compendium contest](https://www.ataricompendium.com/game_library/easter_eggs/eastereggcontest.html).

The same inputs reveal the notice in genuine `dphl`, SMS's `smshilo` and the bootleg
`krampcb5` in MAME 0.285. Each local `.inp` recording reproduces its message snapshot
byte for byte on independent playback. **The link between `krampcb5` and the historical
Joker Poker 54 is not established.** Interpretation: this fits the repo as a hidden
copyright notice whose survival in a copy supplied evidence of copying.

<img src="docs/img/dphl-kramer-legend-pair.gif" width="720" alt="The same genuine dphl hand in MAME. Stand alone shows the ordinary two-pair win on the left. Stand plus Cancel reveals the Kramer legend on the right. Both continue to the Hi-Lo offer after release.">

*Genuine `dphl` in MAME 0.285. Left: the same input recording with Cancel blocked at
the input port read (Stand only). Right: Stand + Cancel. All other inputs match.
Frames 300–702, from just before scoring to about two seconds after release.
All game state natural, nothing poked. Made with `kramer/demo_kramer.sh ROM_FOLDER --gif`
and `scripts/gif_pair.py`.*

Video: [Joker Poker on YouTube](https://www.youtube.com/watch?v=ZOtipm9JttU)

<img src="docs/img/dphl-kramer-legend.png" width="464" alt="Genuine dphl in MAME, showing a two-pair hand with M. KRAMER INC. 9-24-80 beneath the cards">

*Genuine `dphl`, frame 545 in MAME 0.285. Coin, Deal, select the middle card with Hold 3,
then Draw, with Stand and Cancel held together during scoring. All game state natural,
nothing poked. Made with `kramer/demo_kramer.sh`. Independent input playback gives the
same image.*

Full details, code trace and evidence: [docs/kramer-draw-poker.md](docs/kramer-draw-poker.md).

## Red Baron (Atari, 1980)

**Previously known (Atari's source code):** Red Baron has two silent checks, and [Atari's source](https://github.com/historicalsource/red-baron) labels both
(`RBARON.MAC`: the POKEY protect counters and the copyright check). The source also shows when they arm: the POKEY
check waits for the 7th high-score entry, and the copyright check tests the 5th.

**★ New (limited search):** what the player sees when each check fails, in MAME: a stall and a watchdog reboot for the
POKEY check, broken frames for the copyright check.

What this repo adds: what the player sees, the 1,000-point threshold, how many new scores it takes after power-on (four
for the POKEY check, two for the copyright check, in MAME), and that no comment in the source explains why the
copyright check waits.

Both are disarmed at every power-up because
the game's EAROM keeps only the top three of its seven high-score entries. The first tests the [POKEY](#terms-used):
its random-number register must be frozen while the chip is held in reset (attract) and changing in play. It arms once
the 7th entry holds 1,000 points or more, four more such scores after power-on. A failure stalls the main loop, and
the [watchdog](#terms-used) reboots the board, about 3.3 s later in MAME. The second sums the 54 bytes of the "(c)
ATARI INC MCMLXXX" line every pass and XORs the result into the vector generator's first instruction, the display
buffer swap. It arms once the 5th entry holds 1,000+.

No Red Baron bootleg is known in MAME. With RANDOM held constant in play, as on a board without a real POKEY, the check
fails on its own at every game end (3 of 3). With one letter of the copyright changed to ALARI, play shows broken
frames: 15 of 615 in 10 s, against 0 in the control.

<img src="docs/img/redbaron-forced-check-reset.gif" width="720" alt="Red Baron after a game, RANDOM forced constant in play: the check fails at 63.93 s, the picture freezes, and the board reboots to the attract screen at 67.19 s">

*FORCED IN MAME: stock `redbaron`, RANDOM read as `$18` while a game is running; arming byte `$0174` poked to 01. The
check's failing result is the game's own. The check fails at 63.93 s, the picture stops, and the watchdog resets the
board at 67.19 s.*

Full details, including the ALARI side by side: [docs/atari-red-baron.md](docs/atari-red-baron.md).

## Space Panic (Universal, 1980)

**★ New (limited search):** Space Panic has **nine sums**, one over the whole program and one over the visible title,
"© UNIVERSAL 1980". Characters of the title are also used as **start addresses**: the year's digits for two sums, the
U and N for a third. One of the year's two sums never acts, and the third was not reached in play. A failed
**whole-program** sum leaves a game that can't be played; a failed **title** sum blanks the screen when a game starts.
Those two effects were seen in MAME, and eight of the sums were seen running.

MAME has no bootleg of it, so the demonstration is a patched copy. `panic4`, which MAME does not mark as a bootleg,
replaces the eight working comparisons with ones that always pass, and adds code that empties the air bar 1.5 times as
fast while the oxygen number counts as before. With monster collision poked off, its first life has about 74 s of air
against 108 s. Interpretation: that fits someone making the game harder and then silencing the sums that would have
noticed.

**Ownership mark:** Space Panic also carries a second UNIVERSAL line in scrambled letters. Coin, then hold Button 1 +
Right + 1P Start, and it appears. It is drawn and never compared (its bytes are covered by the whole-program sum like
everything else in the ROM) (**★ New**, limited search).

Video: [Space Panic on YouTube](https://www.youtube.com/watch?v=IC7eYiyvp_A) (silent)

<img src="docs/img/panic-title-pair.gif" width="720" alt="Space Panic, genuine on the left and a patched copy reading UNIUERSAL on the right: the genuine game draws its ladders and floors while the patched screen goes black but for one monster">

*Left: genuine `panic`. Right: a copy we patched, V of UNIVERSAL changed to U and one unused byte changed so that the
whole-program sum still passes. Same inputs, nothing poked. When the game starts, the patched screen stays black apart
from one monster. In MAME.*

Full details: [docs/universal-space-panic.md](docs/universal-space-panic.md).

## Sengoku no Jieitai / No Man's Land (Universal, 1980)

**★ New (limited search):** once the title is drawn, the game reads 11 bytes of the maker's line back off the screen. If
they are wrong, it takes away the **enemy** tanks, not the player's: at random moments in play, the number of enemy tanks
handled at once drops from 4 to 0. The player's own tanks are lost in the normal way.

In five games on the patched copy all four were lost every time; in the same five on the genuine set, none. The Gottlieb
version, `nomnlndg`, has the same routine (code only). MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/nomnlnd-tanks-pair.gif" width="720" alt="Sengoku no Jieitai, genuine on the left and a patched copy on the right: both start with four enemy tanks, but by the end the genuine side has four and the copy only two">

*Left: genuine `nomnlnd`. Right: a copy we patched, with one letter of the maker's line changed (N to O) and one spare
byte to balance it. Same inputs on both sides, nothing poked. Frames 4,800 to 6,000: both sides start with four white
enemy tanks; at frame 6,000 the genuine side has four and the copy two. In MAME.*

Full details: [docs/universal-no-mans-land.md](docs/universal-no-mans-land.md).

## Space Attack II (Video Games UK bootleg, 1980)

MAME's driver already lists Space Attack II (`spaceat2`) as a bootleg of Super Invaders (`sinvzen`, Zenitone-Microsec).
**★ New (limited search):** it sums its own **whole 8 KB ROM**, one byte at a time. This is a ROM sum, **not a name
check**: with a letter of TAITO changed and the sum balanced, nothing happens. If the sum is wrong, after about
4.5 minutes the screen fills with stripes and the game resets.

**The bootleg did not add the check. It came with Super Invaders**, which has the same routine at the same address. The
bootleg only updated the wanted byte, from `$1B` to `$17`, to suit its own changes. Who wrote the check is not known.
Space Invaders, the parent set in MAME, does not have it, and `invader4`, copied from Space Attack II, blanks it.

The reset was seen in MAME on patched copies of both `spaceat2` and `sinvzen`.

<img src="docs/img/spaceat2-reset-pair.gif" width="720" alt="Space Attack II, genuine on the left and a patched copy on the right: the genuine game plays on while the copy fills with stripes, then restarts at the title page with the score, high score and credits at zero">

*Left: the untouched `spaceat2`. Right: a patched copy we made, with one spare ROM byte changed (`$0C47`). Same inputs on
both sides, nothing poked. Frames 16,080 to 17,040: the sum fails at frame 16,299 and the screen fills with stripes, then
the game resets at frame 16,553 and the score, high score and six credits are lost. In MAME.*

Full details: [docs/space-attack-ii.md](docs/space-attack-ii.md).

## Crazy Climber (Nichibutsu, 1980)

**Previously known (Kerry Stillin, Atari Compendium):** Crazy Climber checks the name NIHON BUSSAN. This repo adds the hidden copy it is compared with, the
effect in MAME (**5 credits** each time the title page is drawn) and what six bootlegs did.

`ccboot2` and `ccbootmr` changed the name and still fail the check, but the number of credits is set to 0, so nothing happens. The Operamatic and
Rodmar copies put their own names in the hidden list. The code would then give 40 credits, but only once the score is 20,000 or more; that was
not reached in MAME, so it is only a note.

<img src="docs/img/cclimberj-name-pair.gif" width="720" alt="Crazy Climber, genuine on the left with CREDIT 01 after one coin, and a copy with one letter of the maker's name changed on the right with CREDIT 06 after the same coin">

*Left: genuine `cclimberj`. Right: a copy we patched, with one letter of the maker's name changed (N to M). The same single coin on both sides,
nothing poked: 1 credit on the left, 6 on the right. In MAME.*

Full details: [docs/nichibutsu-crazy-climber.md](docs/nichibutsu-crazy-climber.md).

## Moon Cresta copies (Spanish bootlegs, 1980)

**★ New (limited search):** Spanish copies of Nichibutsu's Moon Cresta carry traps put there by **the bootleggers, to guard their own names**. Laguna's and
Electrogame's wait for six games of 2,000 points or more, each ending with no credits left; then a wrong name breaks the game. Petaco's destroys
the player's ship at the first hit, or restarts the machine. A third kind, in four sets, tests an input line instead of a name.

**One real bootleg fails its own check.** `mooncreg` blanked ELECTROGAME on the screen, but the check still looks for it. It ran for seven games in
MAME, untouched and with nothing poked, and broke down in the eighth. Other bootleggers' checks here: [Mandinga](#mandinga-spanish-amidar-bootlegs-1982) and
Tiger Heli's [`tigerhb1`](docs/tiger-heli.md#the-bootlegs-own-check-tigerhb1).

<img src="docs/img/mooncreg-electrogame-pair.gif" width="720" alt="Moon Cresta bootleg mooncreg, a copy with the failure jump removed on the left and the untouched set on the right, same recorded inputs: the left side plays on, while the right side fills with garbage and goes back to the title">

*Left: a copy of `mooncreg` we patched, with only the jump taken on a failure removed. Right: `mooncreg` untouched. The same recorded inputs on both
sides, played by a script; nothing poked. In the eighth game, at frame 59,806 and a score of 550, the untouched bootleg breaks down and returns to its
title. The patched copy plays on. In MAME.*

Full details: [docs/moon-cresta-bootlegs.md](docs/moon-cresta-bootlegs.md).

## Space Dungeon (Taito America, 1981)

Space Dungeon's ROM holds the message "STOLEN FROM THE GOOD BUDDY'S AT TAITO BY AN UNAUTHORIZED DO BADDER". It is
**never shown**: the only instruction naming it sits in a block of bytes that no code enters, and even with the CPU
forced there the text doesn't appear. The protection that does run is **silent**: checksums over parts of the program
whose penalty is to change how objects are drawn, so enemies, or the thief, are drawn wrongly or not at all. One of
them is **delayed**: it adds one byte of the code that prints the copyright at each of 64 game events, and only then
compares. The one sum that covers the copyright text itself is computed and then ignored (`BRN`, branch never). No
bootleg of the game is known in MAME.

<img src="docs/img/sdungeon-delayed-pair.gif" width="720" alt="Space Dungeon attract demo, genuine on the left, the copyright-printing code changed on the right: after the 64th event the right-hand thief is drawn as a cut-down shape">

*Left: genuine. Right: one byte of the code that prints the copyright changed. The check's counter was poked to 63; the
64th event, the thief taking the treasure in the attract demo, is the game's own. Genuine: nothing. Edited: from then
on the thief is drawn as a cut-down shape. No message appears. Made with `taito/demo_sdungeon.sh`.*

Full details: [docs/taito-space-dungeon.md](docs/taito-space-dungeon.md).

## Stargate (Williams, 1981)

Stargate hides two ROM sums inside routines that look like something else, and **four sites**
compare them with constants. On a mismatch, and a random roll, each corrupts **one random byte** of the game's own
variables. This is all in Williams' published source code
([historicalsource/stargate](https://github.com/historicalsource/stargate)); what this repo adds is that it is in the
shipped ROMs, at the source's addresses, and that edited copies fire it: three of the four sites were seen to corrupt a
byte. A copyright line, XOR-encoded in the ROM, is drawn **below the part of the screen MAME shows**. And Williams'
own code trips one site on a genuine board: it compares a sum before the first game has computed it, so in MAME, with
fresh settings, a genuine Stargate corrupts one byte at power-up (Interpretation: probably harmless). No Stargate
bootleg is in MAME, so the demonstration is simulated. Beyond the source code itself, none of this was found in the
sources checked.

| Run | `CHKS1` | Corrupting writes in play |
|---|---|---|
| genuine | `$37` | none |
| `$8C40` changed (sampled) | **`$38`** | at `GEXBON` (`$9C52`) and `WORD$` (`$9CD2`) |
| `$8C41` changed (not sampled) | `$37` (sums unchanged) | none |

*Simulated: one byte of a genuine set changed (`00` to `01`, in a copy built from your own ROMs); the wave end is a
labelled poke (the enemy counters written 0 so the game's own wave-end code runs). Every run, genuine included, also
has the one power-up write described above. From the doc's "In MAME" table; made with `williams/demo_stargate.sh`,
which logs the sums and every corrupting write.*

Full details: [docs/williams-stargate.md](docs/williams-stargate.md).

## Grand Champion (Taito, 1981)

**★ New (limited search):** at every start, Grand Champion sums the maker's line (TAITO CORP) and 16 bytes of code. If the
sum is wrong and no credits are left, it adds one. **This helps the player: every game pays for the next one, and the
operator loses.** With one coin, the patched copy started a second race by itself and had another credit waiting.

`grchampa` has the same idea at two other places, one that hangs and one that gives the credit. Both are **code only**. No
such sum was found in `grchampb`. MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/grchamp-credit-pair.gif" width="720" alt="Grand Champion, genuine on the left and a patched copy on the right, one coin in each: after the first race the genuine side shows its title screen while the copy starts a second race by itself">

*Left: genuine `grchamp`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. One
coin on each side and no other input, nothing poked. Frames 12,000 to 13,200, after the first race: the genuine side goes
back to its title, while the copy starts a second race on a free credit. In MAME.*

Full details: [docs/taito-grand-champion.md](docs/taito-grand-champion.md).

## 18 Holes Pro Golf (Data East, 1981)

**★ New (limited search):** when a ball is holed, 18 Holes Pro Golf sums its "©DECO" line. If the total is wrong, it is written over the
number of tries left. With one letter changed, **1 try becomes 170**, and one coin buys a game that hardly ends.

Interpretation: the player gains and the operator loses, but the number is only the wrong total, so whether that was the aim can't be told. MAME has
no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/progolf-tries-pair.gif" width="720" alt="18 Holes Pro Golf, genuine on the left and a patched copy on the right, same inputs: the genuine game runs out of tries and goes back to its title page, while the copy plays on with 169 tries left">

*Left: genuine `progolf`. Right: a copy we patched, with one letter changed so that the line reads ©EECO. Same recorded inputs on
both sides, nothing poked. The genuine game is over at frame 6,247. The copy plays on with 169 tries. The tries in the bar are
read from RAM. In MAME.*

Full details: [docs/data-east-18-holes-pro-golf.md](docs/data-east-18-holes-pro-golf.md).

## Moon Shuttle (Nichibutsu, 1981)

**★ New (limited search):** Moon Shuttle compares the start of NIHON BUSSAN with a second copy hidden in its program. If they differ, **your credit is taken away** a
moment after the coin goes in, while the screen still says CREDIT 01. Start then takes the count below zero, to 99.

MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/mshuttle-name-pair.gif" width="720" alt="Moon Shuttle, genuine on the left and a patched copy on the right, same coin and Start: once the game begins the genuine side shows CREDIT 00 and the copy shows CREDIT 99">

*Left: genuine `mshuttle`. Right: a copy we patched, with one letter changed so that the name reads MIHON BUSSAN, and one spare byte changed to
keep the ROM sum right. Same inputs on both sides, nothing poked: a coin at frame 900 and Start at frame 1,300. The genuine game goes from 1
credit to 0; the copy goes to 99. In MAME.*

Full details: [docs/nichibutsu-moon-shuttle.md](docs/nichibutsu-moon-shuttle.md).

## Gomoku Narabe Renju (Nichibutsu, 1981)

**★ New (limited search):** this board game has the same kind of check as Moon Shuttle. With the name changed, **the credit is taken away** while the screen still
says CREDIT 01, and Start takes the count to 99.

MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/gomoku-name-pair.gif" width="720" alt="Gomoku Narabe Renju, genuine on the left and a patched copy reading MIHON BUSSAN on the right, same coin: the genuine side says 1 PLAYER ONLY and the copy says 1 OR 2 PLAYERS, both showing CREDIT 01">

*Left: genuine `gomoku`. Right: a copy we patched, with one letter changed so that the line reads MIHON BUSSAN, and two spare bytes changed to
keep the ROM sums right. Same inputs on both sides, nothing poked: a coin at frame 900 and Start at frame 1,300. The credit count in the
copy's memory is 0 from frame 1,013 and 99 after Start, so it offers 1 OR 2 PLAYERS where the genuine game offers 1 PLAYER ONLY. In MAME.*

Full details: [docs/nichibutsu-gomoku.md](docs/nichibutsu-gomoku.md).

## Mr. Do! (Universal, 1982)

Mr. Do!'s board has a protection chip, a [PAL](#terms-used) that answers four codes; without it screens are not cleared and the EXTRA
letters stay lit. That much is published. On top of it, the game **sums the code that asks the chip**, and a failed sum
changes the game quietly rather than stopping it. One of those sums runs when the diamond gives its free credit: if it fails, the
credit count is set to the wrong sum plus 1.

And a **real bootleg trips it**. **Mr. Du!** (`mrdu`) is built on the Taito-licensed code, in which that sum no longer
matched and the branch after it had been removed. Mr. Du!'s maker put the branch back and adjusted another byte so that
the self-test's ROM sum still passes. So on Mr. Du!, **taking the diamond gives 41 credits instead of 1**. Another
bootleg, Mr. Lo!, removed the protection completely and runs with no chip.

A year earlier, Universal's Lady Bug had only a power-on ROM sum, and its two Z80 bootlegs got round it in two different ways:
`ladybugb` replaced the `and a` that tests the sum with `xor a`, and `ladybugb2` used two spare bytes to add a compensating `$FF`.

<img src="docs/img/mrdu-special-pair.gif" width="720" alt="Mr. Do! genuine on the left, the bootleg Mr. Du! on the right: the player takes the diamond, the SPECIAL screen follows, and the credit count shows CREDIT 1 on the left and CREDIT 9 on the right">

*Left: genuine `mrdo`. Right: the bootleg `mrdu`. The same scripted game, frame for frame; one RAM write on both sides,
the random roll at the first natural chance of a diamond (1 in 512 otherwise); the spawn, the pick-up and the award are
the game's own. At frame 7491 the credits go 0 to 1 on the genuine board and 0 to 41 on Mr. Du!. The captions read the
credit count from RAM, because this screen shows at most 9 ("CREDIT 9"). Made with `universal/demo_mrdu.sh`.*

Full details, including the chip without its answers and the other bootlegs: [docs/universal-mr-do.md](docs/universal-mr-do.md).

## Donkey Kong Jr. (Nintendo, 1982)

Donkey Kong (1981) sums six letters of "NINTENDO" and freezes if they have been changed; that check is published. (A piracy
check for Donkey Kong Jr. in a YouTube video is covered under [Prior art](#prior-art).)
**Donkey Kong Jr. has the same check at the same addresses**, pointed at seven tiles in the middle of its title-screen
copyright line. A failed sum builds the screen's vine table in the wrong place, so **Jr. can't hold a vine**: the game
doesn't freeze, it just can't be won. **No working bootleg in MAME trips it.** All eight sum the checked bytes to zero;
the five with no copyright line on screen removed it without touching those bytes: four blanked the letters in the
graphics ROM, one moved the line's screen address to `0000`. The E kit's own copy of the check is broken (Donkey Kong's
constant, never updated), so it always fails, harmlessly. How the bootlegs dodged the check, and the E kit's broken
copy, were not found in the sources checked.

<img src="docs/img/dkjr-jrking-pair.gif" width="720" alt="Donkey Kong Jr.: on the left the bootleg Junior King, with no copyright line, climbs the vine; on the right genuine Donkey Kong Jr. with one checked tile changed jumps at the vine and falls back">

*Left: the bootleg Junior King (`jrking`), copyright line blanked in the graphics ROM, checked bytes intact: it climbs.
Right: genuine `dkongjr` with one checked tile changed: it falls back. The same inputs on both: walk right, jump at the
vine, hold Up. Made with `nintendo/demo_dkjr.sh`, which also runs the unedited genuine set as a control (it climbs).*

Full details: [docs/nintendo-donkey-kong-jr.md](docs/nintendo-donkey-kong-jr.md).

## Popeye (Nintendo, 1982)

Popeye's board has a protection device that decodes the level data; without it the game resets when a game starts,
which is published. On top of it the genuine game has **three software checks**: a power-on ROM sum (test mode, the bad
chip marked "NG"), a ROM sum after a high-score name entry that **replaces the lives setting with a random 1 to 4**,
and a sum over the copyright records that **takes a credit**. Two bootlegs, `popeyebl` and `popeyeb2`, **imitated the
device with a 32-byte PROM** and **switched off the power-on and high-score ROM sums**; they passed the copyright sum by leaving
the copyright records alone. `popeyeb2` hides the copyright line by skipping the calls that draw it. What they missed
is the service-mode ROM test, which now fails. No bootleg trips a check in normal play. (MAME swapped the names
`popeyebl` and `popeyeb2` in 2018; Arcade History's "no copyright in bootleg set 1" means today's `popeyeb2`.)

<img src="docs/img/popeye-lives-pair.gif" width="720" alt="Popeye, genuine on the left and one unused ROM byte changed on the right, in the game after a high-score entry: Olive's house shows Popeye =2 on the left and =3 on the right">

*The high-score sum. Left: genuine `popeye`. Right: one unused ROM byte changed. Same inputs, the score poked so that a
top-five name entry follows the game over. After it the edited board's sum fails and its lives setting becomes 4; in
the next game Olive's house shows "=2" against "=3" reserve lives. Made with `nintendo/demo_popeye.sh`.*

Full details, including the device and the bootlegs' PROM: [docs/nintendo-popeye.md](docs/nintendo-popeye.md).

## Mandinga (Spanish Amidar bootlegs, 1982)

Konami's own Amidar and Video Hustler have no copy check that was found (Hustler's only protection is its ROM encryption).
The Spanish Amidar bootlegs are another matter. `mandingac`, and `mandingarf` (whose boot ROM MAME notes is taken from
`mandingac`), add a **boot ROM at `$C000`** whose routine at `$C1A3` sums `$2000-$27FF`, the area that holds the on-screen text
(the MANDANGA title, the maker line, the messages). The target value is an immediate in the boot ROM (`$62` at `$C1BD`),
outside the checked range. A failing sum **restarts the board about every 10 frames, with no message**. In MAME, one title
character changed (MANDANGA to MANDANGO, labelled) gives the restart loop. Interpretation: a bootleg protecting its own text
from re-badging. Compare `tigerhb1` (Tiger Heli, below) as the other bootleg with a check of its own.

The maker line in these two sets no longer prints anything and reads `?NRMATIC  1982` where Konami's `amidars` has `KONAMI
1982`; MAME's metadata says Centromatic, and the maker is not taken from the text. A footnote: a bonus-credit hook at `$3FBE`
adds 4 credits once at the fourth board in `mandingag`. In MAME it fires in natural play (lives poked, board counter natural);
on real hardware it depends on a protection-chip bit nobody has measured. Nothing was found in the sources checked on either
the checksum or the hook.

<img src="docs/img/mandingac-checksum-pair.gif" width="720" alt="Mandinga on Galaxian hardware, genuine on the left showing the MANDANGA title screen, and on the right a copy with one title letter changed, whose screen is filled with repeating orange tile garbage because the board keeps restarting">

*Left: genuine `mandingac`. Right: the same set with one title character changed (`MANDANGA` to `MANDANGO`, byte `$2265`), made in a private
copy; labelled as an edit in the picture. In MAME, frame 100. The genuine board reaches the game at `$00DB` by frame 2; the
edited board never does and restarts about every 10 frames. Nothing else is changed or poked.*

Full details: [docs/mandinga.md](docs/mandinga.md).

## Bagman (Valadon Automation, 1982)

**★ New:** Bagman carries an [ownership mark](#terms-used) (limited search). Hold Up, Button 1, 1P Start and Coin 1
together during play. The screen reads "CE JEU LE BAGNARD A ETE CREE PAR VALADON AUTOMATION" (this game, Le Bagnard,
was created by Valadon Automation), and the game freezes. Interpretation: a maker could use it to prove that a board runs its code.

All 17 MAME sets tested carry the code and the text, and 14 show it. The three bootlegs on Moon Cresta hardware
(`bagmanmc`, `bagmanm2`, `bagmanm3`) keep the code, but the call to it at `$004E` is three NOPs, so nothing shows in
MAME. Interpretation: the bootleggers removed the maker's proof. The sources checked are listed under [Prior art](#prior-art).

<img src="docs/img/bagman-valadon.gif" width="360" alt="Bagman during play, then the message CE JEU LE BAGNARD A ETE CREE PAR VALADON AUTOMATION across the top of the frozen screen">

*`bagman` in MAME, from a recording of real inputs; nothing poked. Control: the same recording without Start and Coin 1
shows no message.*

Video: [Bagman on YouTube](https://www.youtube.com/watch?v=kZjbU3XqnH0)

The per-set table is in [arcade-hidden-eggs](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#bagman--le-bagnard--super-bagman-valadon-automation-1982).

## Front Line (Taito, 1982)

**★ New (limited search):** Front Line reads **TAITO** back off the screen and sums the five letters, about 50 seconds
after power-on. If the sum is wrong, the last digit of the score turns into a letter during play. A second routine that
writes into the picture is code only.

It also has two slow ROM sums with flags of their own. The first takes about 10 minutes; neither caused what is shown here.
`frontlina` has the same checks (code only). MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/frontlin-score-pair.gif" width="720" alt="Front Line, genuine on the left and a patched copy on the right: the genuine score is all digits, while the last digit of the copy's score turns into a letter">

*Left: genuine `frontlin`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 4,500 to 5,500, counted from the game's own reset at start-up: the last digit of
the copy's score turns into a letter (W at the end). In MAME.*

Full details: [docs/taito-front-line.md](docs/taito-front-line.md).

## Minky Monkey (Technos Japan, 1982)

**★ New (limited search):** Minky Monkey sums the whole screen while its attract mode shows the page PRODUCED BY TECHNOS JAPAN CORP. AND ROLLER
TRON CORP. If the total is wrong, **the game starts again from the beginning**, about every 24 seconds, and never gets as far as its demo.

MAME has no bootleg of it, so the demonstration is a patched copy. Play on a patched copy was not tested.

<img src="docs/img/mmonkey-loop-pair.gif" width="720" alt="Minky Monkey left alone, genuine on the left and a patched copy on the right: the genuine side goes on to its demo, while the copy starts again after its staff page and is back at the title">

*Left: genuine `mmonkey`. Right: a copy we patched, with one letter changed so that the staff page reads ARODUCED BY. No inputs on
either side, nothing poked. The genuine game goes on to its demo. The copy starts again at frame 1,387 and never gets there. In MAME.*

Full details: [docs/technos-minky-monkey.md](docs/technos-minky-monkey.md).

## Check Man (Zilec-Zenitone, 1982)

**★ New (limited search):** as each new game starts, Check Man compares one letter of the name ZILEC, stored in its program, with a second,
disguised copy. If they differ, **the credit is taken and the game doesn't start**.

MAME has no bootleg of it, so the demonstration is a patched copy. Jaleco's licensed set, `checkmanj`, makes the same comparison but does nothing with the answer.

<img src="docs/img/checkman-zilec-pair.gif" width="720" alt="Check Man after the same coin and Start, genuine on the left and a patched copy on the right: the genuine game starts, while the copy shows CREDITS 00 and goes on with its demo">

*Left: genuine `checkman`. Right: a copy we patched, with the hidden name ZILE changed. The same coin and Start on both sides, nothing
poked. The genuine game starts. The copy takes the credit and goes back to its attract mode. In MAME.*

Full details: [docs/zilec-check-man.md](docs/zilec-check-man.md).

## Track & Field (Konami, 1983)

Konami's protection works the other way round from the Taito and Atari payouts: it catches pirates who **edit** the
ROMs, not straight copies, and it stops the game instead of giving credits away. **Track & Field** (Hyper Olympic in Japan)
has six checks on the "© KONAMI 1983" line, the code that draws it and one data byte. Three of them are held back
by two hidden games-started counters that the game keeps for nothing else, so they only switch on after 50, 1,500
or 4,000 games. Copyright checks as such had been done before: Konami's Time Pilot had a dense set of them in 1982 (see
[Prior art](#prior-art)); the counters, with their thresholds, and the arming are what Track & Field adds.

And a **real bootleg's ROMs trip it in MAME**. **Atlant Olimpic** (1996), an Italian bootleg of Hyper Olympic, moved the
copyright line off screen and draws "GEORGIA 1996" in its place, which fails **check 6**. In normal play, a 3- or
4-player game that reaches the round 1 high jump makes the game itself set that check's flag in [battery-backed RAM](#terms-used),
and from then on the board freezes at the attract demo after every game and every power-on, until the RAM is cleared.
The code that sets the flag is byte for byte the same in genuine Hyper Olympic; there I had to force the flag to show
check 6 passing, because the genuine game has no continues.

<img src="docs/img/atlantol-natural.gif" width="720" alt="Atlant Olimpic, natural play: the flag is set at the round 1 high jump, the game ends, and check 6 freezes the first attract demo">

*Atlant Olimpic, played by script with no RAM pokes: the round 1 high jump with three players in, where the game sets
the flag, the end of that game, then the first attract demo, frozen. Made with `konami/demo_atlantol.sh natural`
(about 20 minutes).*

The checks can also be shown on edited copies of a genuine set. Changing one letter of "KONAMI" leaves the game working
normally until the 1,500th game, after which the board resets about once a second, and still does after a power cycle,
because the armed state is kept in battery-backed RAM.

| Genuine `trackfldu` | "KONAMI" changed to "KNNAMI" |
|---|---|
| <img src="docs/img/trackfld-check2-genuine.gif" width="360" alt="Track & Field, genuine: the 1,500th game, then attract mode carries on"> | <img src="docs/img/trackfld-check2-edited.gif" width="360" alt="Track & Field, KONAMI changed: after the 1,500th game the screen fills with repeated tiles and the board keeps resetting"> |

*Games-started counter set to 1,499, then one game: the 1,500th arms the check, which runs once the game is over.
Genuine: attract mode carries on. "KNNAMI": the board resets about once a second from then on. Made with
`konami/demo.sh 2`.*

Full details, including the recovery, the [watchdog](#terms-used) and the bootleggers' own board-lock checks:
[docs/konami-track-and-field.md](docs/konami-track-and-field.md).

## Gyruss (Konami, 1983)

That Gyruss checks its ROM is **already published**: **cmonkey** wrote on the
[Arcade Museum forum](https://forums.arcade-museum.com/threads/gyruss-line-across-the-screen-test-rom.339280/page-3) in
2015 of "over 20 different places in the code where various areas and data ranges of rom are checked", with effects
"from a reset to an unplayable game", NOPped in the bootleg Venus. What this repo adds is the list and what each check
does. The main Z80 has **29 loops that sum or XOR a block of ROM** and **5 checks that read letters of "© KONAMI 1983"
back from the screen**, and they run all the time: power-on, attract mode, coin, game start, every stage and wave, name
entry. A failed check resets the board, hangs it, jumps into data, or sets a wrong game state; two of them take your
coin and never start a game. The sub CPU has no check. And **a copyright edit with the ROM sums fixed gives free play**:
"KONAMI" changed to "KNNAMI", with two balancing bytes, passes every ROM sum but fails a screen check in the first
attract demo, and the board drops to "PUSH START" with 0 credits. Start with no coin then begins a game and sets the
credits to 99. Interpretation: whether Konami meant that as a payout can't be told; 00 minus 1 giving 99 may simply be a
side effect of reaching "push start" with no credits.

No check acts on the bootlegs in MAME. **Venus** (`venus`) removed the branch after 20 of the ROM checks, replaced the
sums that set game states with the constants genuine computes, and changed the screen checks to match its own "1983".
It missed one thing: Konami takes the sound number of one explosion from the "9" of "1983", which Venus blanked, so
**Venus's mid-distance kills are silent** (measured from the recorded waveforms and confirmed on screen; not listened
to). `gyrussb` carries a 17-byte patch that makes the difficulty rise by 3 per stage instead of 1, balanced so the
power-on ROM test still passes. Centuri's licensed set (`gyrussce`) put "LICENSED TO CENTURI" into a blank slot already
in Konami's ROM; no check is involved. No high-score initials Easter egg was found, in the code or in MAME.

<img src="docs/img/gyruss-knnami-credits-pair.gif" width="720" alt="Gyruss, genuine on the left and KONAMI edited to KNNAMI on the right, no coin on either side: the edited board drops from the attract demo to PUSH START BUTTON with CREDIT 00, then Start begins a game and the credits read 99; the genuine board stays in attract mode with CREDIT 00">

*Left: genuine `gyruss`. Right: "KONAMI" edited to "KNNAMI", with two more bytes changed so the ROM sums stay right (a
copy built from your own set). No coin on either side; 1P Start at frame 2000. At frame 788 the edited board's screen
check fails and it drops to PUSH START BUTTON with CREDIT 00; Start then begins a game, and by frame 2040 the credits
read 99. Genuine: attract mode, CREDIT 00, Start ignored. Nothing poked. Made with `konami/demo_gyruss.sh`.*

Full details, including every check, Venus's missing sound and the other sets: [docs/konami-gyruss.md](docs/konami-gyruss.md).

## Elevator Action (Taito, 1983)

Elevator Action's board pairs its Z80 with a 68705 microcontroller ([MCU](#terms-used)) whose dump is in MAME, confirmed by
[David Haywood's 2017 MCU work](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/). MAME's driver already
calls the bootleg's extra ROM a "protection crack". What this repo adds, read in the code and run in MAME: the MCU
supplies three short pieces of **Z80 program** that the game copies to RAM and runs. It also answers a power-on
check ("BAD HW" if it is wrong) and expects a coded [heartbeat](#terms-used) every frame. The Z80 sums its own ROM three ways. A
failed power-on sum stops the game on "BAD ROM 0000H-7FFFH". A failed [running sum](#terms-used), **6 min 55 s after switch-on**,
sends the MCU a bad command on purpose. From then on the MCU writes an **"8" at the bottom of the screen every frame**.
The MCU also has a routine that damages RAM and video at random. In MAME it never fired: its random number settles
into a short cycle that allows it to fire at only 2 of 256 key values, and neither appeared in MAME; a real board's
timing could differ.

The bootleg, `elevatorb`, has no MCU. It stores the MCU's code bytes in an extra ROM, reads them the same way, and
switches every check off. In MAME it plays exactly like the original: same credits in 13 coin tests, same game frame
for frame. One side effect: with its running sum's end check removed, the sum never restarts and, about 15 minutes
after switch-on, it starts reading the graphics port. If that lands during a character-RAM copy, **the picture is
garbled** until the next copy. Seen once in natural play in MAME (2.4 hours in, nothing poked) and reproduced on
replay: about 22 seconds of damage, with the player and the enemy agents visibly garbled for about 9 seconds of it,
cleared by the next copy.

<img src="docs/img/elevatorb-natural-garble-pair.gif" width="720" alt="The bootleg Elevator Action in play, two copies side by side: on the left the player and the enemy agents are drawn as broken, scrambled shapes; on the right, the same moment with the graphics repaired, they look normal">

*Left: the natural run in MAME (`elevatorb`, nothing poked, ROMs unedited, seed 1796013157), frames 513,850-514,150,
about 2.4 hours after switch-on. Right: the same replay, repaired by poke for comparison (the 3,219 wrongly copied
character-RAM bytes rewritten from the graphics ROM at the hit). The next copy, 22 seconds after the hit, cleared it.
Made with `taito/demo_elevator.sh`.*

<img src="docs/img/elevator-runsum-pair.gif" width="720" alt="Elevator Action in play, genuine on the left and two ROM bytes changed on the right: 6 minutes 55 seconds after switch-on a digit 8 appears at the bottom of the right-hand screen and stays">

*Left: genuine `elevator`. Right: two ROM bytes changed (one in an error message, one in unread filler, so that the
power-on sum still adds up). Same inputs, play natural. At boot frame 24,578 the right-hand board's running sum fails,
the Z80 sends the MCU a bad command, and the MCU writes the tile "8" to the screen from then on. Nothing else changes.
Made with `taito/demo_elevator.sh`.*

Full details, including the bootleg's graphics glitch (seen once in natural play in MAME): [docs/taito-elevator-action.md](docs/taito-elevator-action.md).

## The Tin Star (Taito, 1983)

**★ New (limited search):** The Tin Star sums the five letters of **TAITO** about 12 seconds in. If the sum is wrong, then
as play starts the game jumps through a table into the middle of other routines. In MAME it reset and stayed at a **BAD HW**
screen, which looks like a broken board.

It also has a slow ROM sum that never finished in the runs here; it was not the cause. `tinstara` keeps the name check
(code only). MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/tinstar-reset-pair.gif" width="720" alt="The Tin Star, genuine on the left and a patched copy on the right: the genuine side plays round 1 while the copy resets and stops at a BAD HW message">

*Left: genuine `tinstar`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 1,200 to 1,500, counted from the game's own reset at start-up: the copy resets
at about frame 1,361 and stops at BAD HW. In MAME.*

Full details: [docs/taito-tin-star.md](docs/taito-tin-star.md).

## Congo Bongo / Tip Top (Sega, 1983)

**★ New (limited search):** Congo Bongo guards its "© SEGA 1983" line with seven checks. Change one digit of the year and
the game looks normal until someone pays. As the first playfield is about to appear, **the whole machine resets and every credit
in it is lost**. If the code that draws the line is changed instead, the game **runs slower and slower**: half speed after
some 15 seconds of each life. Other changes give free credits or set the score back to 0 after the last tower.

The checks also guard each other. The routine is not Donkey Kong's, though the two programs share general code. MAME has no
bootleg of it, so the demonstration is a patched copy.

[Sources credit](https://en.wikipedia.org/wiki/Congo_Bongo) Ikegami Tsushinki with development work on the game. The code itself names
nobody, but the graphics hold the Ikegami logo, as do Donkey Kong's and Zaxxon's. The logo was already known
([Game Developer Research Institute](https://gdri.smspower.org/wiki/index.php/About:Research_Methods)). In Congo Bongo it was seen
only on a page of the operator's test mode. It does not say who wrote the checks.

<img src="docs/img/congo-reset-pair.gif" width="720" alt="Congo Bongo, genuine on the left and a patched copy on the right, two coins and one Start in each: the genuine side plays the first tower with one credit left, while the copy resets just before the tower appears, shows no credits and goes back to its demo">

*Left: genuine `congo`. Right: a copy we patched, with one digit changed so that the line reads SEGA 1943. Same inputs on both
sides, nothing poked: two coins, then 1 Player Start. At frame 1,052 the copy resets. One credit was used and one was
left; both are gone. The genuine set plays on with one credit. The credits in the bar are read from RAM. In MAME.*

Full details: [docs/sega-congo-bongo.md](docs/sega-congo-bongo.md).

## Mouser (UPL, 1983)

**★ New (limited search):** Mouser sums six letters of UNIVERSAL PLAYLAND, the maker's line on its title page, each time a house is set up. If the
total is wrong, the ladders are drawn as usual but **nobody can climb them**, and the cat is stuck on the bottom floor. There is no message.

MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/mouser-ladder-pair.gif" width="720" alt="Mouser, genuine on the left and a patched copy on the right, same inputs: the genuine cat climbs the first ladder to the next floor, while the cat on the copy stays at the foot of it">

*Left: genuine `mouser`. Right: a copy we patched, with one letter changed so that the maker's line reads VNIVERSAL PLAYLAND. Same
inputs on both sides, nothing poked: Right to the first ladder, then Up. At frame 2,420 the genuine cat is a floor up and the
copy's cat is still at the bottom. In MAME.*

Full details: [docs/upl-mouser.md](docs/upl-mouser.md).

## Exerion (Jaleco, 1983)

**Previously known (MAME's [`exerion.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/exerion.cpp), notes by Stephh):** Exerion has several checks on its program and on the drawn JALECO line. Some run
at switch-on, others only when a player does well. Most reset the game. One, at each new ship once the top score is 80,000 or more, sets the
credits to 255.

**What this repo adds:** what the bootlegs `exerionb2`, `exerionba` and `irion` did with the checks, which the notes don't cover, and a demonstration on a
patched copy. The two `exerion` bootlegs kept some checks and turned the penalties of others into plain returns. `irion` removed them all. No bootleg trips one (from the code).

<img src="docs/img/exerion-credits-pair.gif" width="720" alt="Exerion after a game over, genuine on the left and a patched copy on the right: the genuine side shows its title and score table, while the copy stays on PUSH 1 PLAYER OR 2 PLAYERS BUTTON">

*Left: genuine `exerion`. Right: a copy we patched, with one unused byte changed. The same coin and Start on both sides. The top score was
poked to 80,000 on both sides before the game; everything after that is the game's own. The copy has 255 credits in memory and never goes
back to its title. In MAME.*

Full details: [docs/jaleco-exerion.md](docs/jaleco-exerion.md).

## Time Pilot '84 (Konami, 1984)

Time Pilot '84 checksums its copyright, "© KONAMI", and a stored message, "THIS IS AN ILLEGAL DUPLICATE OF KONAMI'S
ORIGINAL PCBOARD", which is drawn only when a check fails. When a sum is wrong the game doesn't stop, and what happens
depends on the check: the one that runs on every frame of play **flips the screen and swaps the controls between the
two players on alternate frames**, two other checks (one at set-up, one on the message) **take all your lives**, and the rare checks on the copyright
**print that message**. There are two layers. The board's own power-on ROM test sums each ROM block, so a careless
one-byte edit is caught at power-on ("ROM2 BAD") and the board halts. The hidden checks are triggered by an edit that rebalances the ROM sums,
simulated here by also changing the year. Interpretation: that looks like the case they were built for, a copier who edited the copyright and fixed the sums; the alternative is that they are general integrity checks with no particular copier in mind. No bootleg of it is known in MAME, so the demonstration is simulated.
Checks like these were already in Konami's original Time Pilot (1982), and failing by sabotage rather than a stop was
already in Atari's Tempest and Millipede (see [Prior art](#prior-art)); what was not found in the sources checked
is the on-screen accusation.

<img src="docs/img/timepilot84-pair.gif" width="720" alt="Time Pilot '84, genuine on the left, the edited copyright on the right: the edited game flips upside down every other frame and prints THIS IS AN ILLEGAL DUPLICATE OF KONAMI'S ORIGINAL PCBOARD">

*Left: genuine. Right: "KNNAMI 1985", with the ROM sums kept so that the power-on test passes. Every frame from 990 to
1,012: the edited board flips on alternate frames, and from frame 1,001 the message is on screen. Two bytes of a genuine set are edited (in a copy built from your own ROMs), games run on free play (a DIP setting; a coin did not register in MAME), and at frame 1,000 a RAM poke sets the check counter `$5235` to `$FFFE` so the rare checks open at once (otherwise after about 18 minutes of play). Nothing else is written. Made with
`konami/demo_tp84.sh sumkept` and `konami/gif_pair.py`.*

Full details: [docs/konami-time-pilot-84.md](docs/konami-time-pilot-84.md).

## Victorious Nine (Taito, 1984)

**★ New (limited search):** during the first inning, Victorious Nine sums the five letters of the drawn name **TAITO**. If the
sum is wrong, it sends one extra command to its 68705 [MCU](#terms-used), and **nothing on the field moves again**.
Interpretation: the chip stops answering after that command; its own program was not read.

It also has a **slow ROM sum** that would need about 55,000 frames (some 15 minutes) and never finished in the runs here,
so **what that one does is unknown**. MAME has only this one set, so the demonstration is a patched copy.

<img src="docs/img/victnine-freeze-pair.gif" width="720" alt="Victorious Nine, genuine on the left and a patched copy on the right: the genuine game plays on while the players on the copy stop moving">

*Left: genuine `victnine`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 8,160 to 9,360: from frame 8,337 nothing on the copy's field moves, while the
genuine game plays on. In MAME.*

Full details: [docs/taito-victorious-nine.md](docs/taito-victorious-nine.md).

## Buggy Challenge (Taito, 1984)

**★ New (limited search):** Buggy Challenge sums the five letters of the drawn name **TAITO** during its title screen. If the
sum is wrong, each jump or hit **adds 26 units of fuel**. Fuel is what ends the game, so **this helps the player, and the
operator loses**: given the same scripted inputs, the genuine set ran out by frame 7,200 and the copy was still driving at frame 8,000.

It also has a **slow ROM sum** that never finished in the runs here, so **what that one does is unknown**. The Tecfri
version, `buggychlt`, has the same check (code only). MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/buggychl-game-pair.gif" width="720" alt="Buggy Challenge, genuine on the left and a patched copy on the right, with the fuel count under each: over the same frames the genuine fuel falls from 509 to 343 while the copy rises from 470 to 900">

*Left: genuine `buggychl`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it.
Played by a script: same inputs on both sides, nothing poked, the fuel count read from RAM. **The two cars are on different
drives**, so this shows the fuel rule and not the same drive twice. Frames 5,400 to 6,000: the genuine fuel goes from 509
down to 343, the copy's from 470 up to 900. The evidence for the cause is the control copy (letter still wrong, wanted byte
changed to suit), which behaved like the genuine set. In MAME.*

Full details: [docs/taito-buggy-challenge.md](docs/taito-buggy-challenge.md).

## Exidy 440 games (Exidy, 1984–89)

**Previously known:** Exidy's games on this board check its **wiring**, with an error code for each game, and three of them use a protection chip (MAME's
`exidy440.cpp`). A second error comes from the **settings chip** that holds the scores. For five of the games, The Cutting Room Floor has a cheat that writes the bytes that raise it, and shows the
odd messages that can follow. **A blank chip clears the error:** in an
[Arcade Museum forum thread](https://forums.arcade-museum.com/threads/exidy-crossbow-pcb-owners-please-confirm-blue-jumper-wire-locations.444809/#post-4001204) (May 2019), two owners cleared "error 0" on Chiller conversions, one by
erasing the settings chip and one by overwriting it. They did not know why it worked. Their practical tip: if a burner cannot erase the 2804, write it full of `$FF`.

**★ New (limited search):** those bytes are **an earlier game's signature**. Each game up to Who Dunit signs its chip, and nine games stop with `HARDWARE DOWN` if they find the signature of certain
earlier ones. So a board with new ROMs and the right wiring can still refuse to start. Owners report that a blank chip works for Chiller;
for the rest it has been tried in MAME only, where it worked for all 11 sets. A hidden switch line also clears it, and most of the games then say hello to a "Benny" the ROMs never explain.

**★ New (limited search):** the copyright notice's **year is also program code**. The game does sums on the four digits and runs them as a jump to the wiring check. Change the last
digit to an 8, and the board is dead at power-on. MAME has no bootleg of these games, so the demonstrations are a swapped chip and patched copies.

<img src="docs/img/claypign-chip-pair.gif" width="720" alt="Clay Pigeon, on the left with its own settings chip going through its tests to the title and demo, on the right the same ROMs with a chip signed by Chiller, stopped at HARDWARE DOWN: ERROR A">

*Left: `claypign` with its own settings chip. Right: the same ROMs with the chip contents that `chiller` leaves after its first start. No input on
either side, nothing poked. The left side passes its tests and reaches its demo; the right side stops at ERROR A. In MAME.*

Full details, with both sets of error codes side by side: [docs/exidy-440.md](docs/exidy-440.md).

## Return of the Invaders (Taito, 1985)

Return of the Invaders has two checks that feed one penalty. At boot, five tiles read back off the screen must spell
TAITO (a sum check at `$41D3`, flag `$980D`). Separately, a slow rolling ROM sum over `$0000-$1FFF` takes about 50 minutes
of play (check at `$41EF`, flag `$980E`). If either flag is set, the per-life loop at `$2027-$2073` **makes every second
lost life free** (the jump at `$206B`). Interpretation: that cuts the operator's takings, like the 1979 free-credit traps.
The 68705 [MCU](#terms-used) does lighter work than Elevator Action's: a boot reply (`$3B`), the starting lives, a state
round trip, and a ROM checksum at `$4224`.

**All four no-MCU bootlegs fail the checks and NOP exactly `$206B-$206D`**; putting those bytes back in `retofinvb1`
brings the free lives back. The Video Dens (Madrid) version, `retofinvbv`, changed the copyright to its own name
(recreativas.org), so it also fails the TAITO text check. `retofinvb`'s bootleg MCU hard-codes the boot reply, finds the
round-trip answer by brute force and always answers "flip off"; with the flip DIP set it stalls about 23 s in MAME, then
continues with 1 life (MAME's note says "hangs"). Not found in the sources checked: the trap or the NOP.

<img src="docs/img/retofinv-trap-pair.gif" width="720" alt="Return of the Invaders, genuine on the left and a copy with the copyright text changed on the right, same inputs: both lose a life at the same moment, but afterwards the genuine side shows one spare ship and the changed side still shows two">

*Left: genuine `retofinv`. Right: a copy with the five "TAITO" tiles changed to "VIDEO" and one compensation byte so the
boot sum stays zero. In MAME; copyright text changed to simulate a bootleg. Same scripted inputs. Frames 2920 to 3040. The
first death after the failed check is still charged, every second one after is free: the right side keeps 2 lives where
the genuine side drops from 2 to 1. Nothing poked.*

The hidden staff credits are documented in [arcade-hidden-eggs](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#return-of-the-invaders-taito-1985).

Full details: [docs/return-of-the-invaders.md](docs/return-of-the-invaders.md).

## Tiger Heli (Toaplan / Taito, 1985)

Tiger Heli's Z80 talks to its 68705 [MCU](#terms-used) in three places: a power-on test (wrong answer: the game never starts),
a random check at each life that arms a sound-CPU reset for much later, and a data round trip whose wrong answer stops the
"1UP" label blinking. All four bootlegs deal with all three: `tigerhb2` stubs the routines, `tigerhb3` turns one `ret z` into
`ret`, `tigerhb4` carries a replacement MCU that MAME does not hook up (MAME marks it not working), and `tigerhb1` drops the
exchange altogether.

`tigerhb1` also **adds a copy check of its own**: new code at `$0FCF-$0FDF` counts failures in `$C1EA` and, after 16 misses,
shows Taito's RAM-error screen at `$A7A0`. The wording used here: the bootleg's code contains its own copy check; whether the
board carries the device it tests is not known. The device's behaviour is inferred from the code. In MAME, which has no such
device, the set stops at the 16th check. A bootleg-board owner on UKVAC describes empty positions where the latch pair and the 68705 would go (ROM set not
identified). MAME's comments say the MCU code "seems patched"; nothing was found in the sources checked on the check itself.

<img src="docs/img/tigerhb1-device-tap-pair.gif" width="720" alt="Tiger Heli bootleg tigerhb1, two copies: on the left, with an inferred device model, the game goes on with score 7960; on the right, as MAME ships it, the screen is black with the message RAM CHECK C1EA">

*Left: `tigerhb1` with a Lua read tap that models the device the check asks for (inferred from the code, not from a board).
Right: `tigerhb1` as MAME runs it. In MAME, same scripted play, lives topped up by script. The right side halts at the 16th
failed check (frame 11,386 in the logging run) on "RAM CHECK C1EA".*

<img src="docs/img/tigerhj-round-trip-pair.gif" width="720" alt="Tiger Heli, Japanese set, two copies at the same moment: the 1UP label and the play look the same, with the label blinking on the left and solid on the right as the only difference over time">

*Left: `tigerhj` natural. Right: the three data-round-trip replies forced wrong (each XOR 1, by a read tap). In MAME, same
scripted play; the only difference is that the 1UP label blinks on the left and stays solid on the right.*

Full details: [docs/tiger-heli.md](docs/tiger-heli.md).

## Choplifter (Sega, 1985)

Choplifter's 8751 microcontroller is a **bus master**: it halts the Z80, reads and writes its memory, and checks its ROM in
three layers. A wrong **sum** means the Z80 never starts. A wrong **CRC** on its own makes the 8751 increment one RAM byte every
1,513 frames, at an address taken from a leftover data pointer: almost always a dead object field (`$CB1B`), rarely a two-frame
tile change. A wrong **data check** (two bytes, `$C088` and `$C089`, that the Z80 reads) sends the Z80 to an address
derived from its refresh register, and it eventually crashes. Interpretation: the CRC tier would catch a pirate who fixed the
sum but not the CRC, but in practice it does almost nothing.

Sega's own unprotected build (`chopliftu`) is relinked, with the 8751's work moved into Z80 code. The bootleg (`chopliftbl`)
rewrote the MCU's per-frame work as a short Z80 routine at `$0688`, **answers the checks rather than removing them**, skips
the cold-boot ROM test and removes the licence text from the title screen. It has no check of its own. MAME's `system1.cpp`
and the libretro mame2003-plus pull request 2074 describe the hookup only; the Guru decapped the 315-5151 chip. Nothing was
found in the sources checked on the checks.

<img src="docs/img/choplift-wrong-check-pair.gif" width="720" alt="Choplifter, two copies side by side: on the left the genuine game is in play with the helicopter on the ground; on the right, a synthetic set whose protection answers are always wrong has stopped on the Sega title screen">

*Left: genuine `choplift`, the 8751 answering. Right: a synthetic set (genuine Z80 ROM, no 8751, `$C088` and `$C089` always
wrong). In MAME, same coin and Start, warm-start flag forced on both. **The two sides start in different states** (left already
in play; right disturbed by earlier failed checks): only the freeze on the right comes from the wrong answers.*

Full details: [docs/choplifter.md](docs/choplifter.md).

## Go Go Mr. Yamaguchi (Kaneko / Taito, 1985)

**★ New (limited search):** Go Go Mr. Yamaguchi (Yuke Yuke Yamaguchi-kun) sums the 21 bytes of its **TAITO CORP** line at the
title. If the sum is wrong, then during play it takes the Z80's [refresh register](#terms-used) as an address and **jumps
there**. Where that lands is chance; in MAME the game restarted.

MAME's driver separately marks four reads on this board "protection?". They are not this check. MAME has only this one set,
so the demonstration is a patched copy.

<img src="docs/img/yamagchi-restart-pair.gif" width="720" alt="Go Go Mr. Yamaguchi, genuine on the left and a patched copy on the right: the genuine side plays on while the copy drops out of play and restarts at its title screen">

*Left: genuine `yamagchi`. Right: a copy we patched, with an A of TAITO changed to B and one spare byte to balance it. Same
inputs on both sides, nothing poked. Frames 3,550 to 3,950: the copy restarts at frame 3,680 while the genuine side plays
on. In MAME.*

Full details: [docs/taito-go-go-mr-yamaguchi.md](docs/taito-go-go-mr-yamaguchi.md).

## Arkanoid (Taito, 1986)

Arkanoid's Z80 streams its own ROM to a 68705 [MCU](#terms-used) at power-on and checks two replies ("BAD HARDWARE" if
wrong). The code that does this, with its error handling and message, is **109 bytes at `$034E-$03BA`, and a second copy
of the same 109 bytes sits at `$03EC-$0458`**. In every path traced in MAME, the second copy never executes. After the MCU
test passes, the Z80 compares the two copies. If they differ, it copies its **refresh register** (a free-running counter)
into the credit counter and into two score addends. In MAME, with one comparison read poked to force a mismatch
(labelled), the board **starts with spendable credits and no coin**, the CREDIT display shows a corrupt digit, and two
bricks score 2,379,720 points against 160 in a paid control. Interpretation: the check sits on exactly the code a pirate
has to change to remove the MCU.

Of the 14 bootlegs available, **none kept the check passing by making the same edits to both copies**. Three that kept
the MCU left both copies alone, nine changed only the first copy and replaced the comparison, and the two Tayto sets kept
the comparison loop and removed the branch that acts on a mismatch. So every bootleg that removed the MCU also defused
the check; whether the bootleggers knew its credit and score effects is open. None of the 22 runnable sets trips it
unpoked. MAME's driver notes that several bootleg edits look made "to bypass the checksums" (Stephh); the duplicate
comparison and its writes were not found in the sources checked. A second finding, about MAME's substitute MCU for Beta
and `ark1ball`, is on [the doc page](docs/arkanoid.md#the-substitute-mcu-in-beta-and-ark1ball).

<img src="docs/img/arkanoid-credit-pair.gif" width="720" alt="Arkanoid, older Japanese set, two copies side by side: on the left the game is at GAME OVER with score 00 and no credit; on the right, after one comparison read is poked, the same inputs have started a game and the score reads 2,379,720">

*Left: genuine `arkanoidjb`, natural. Right: the same set, ROMs unedited, with one read poked: at frame 545 the first byte the
comparison reads from the first copy (`$034E`) is returned as `$20` instead of `$21`. No coins; Start 1 held for eight frames
from frame 1450. The left board stays in attract. The right board has credit `$5C` from the refresh register, starts a game
and shows 2,379,720 at frame 2540; a paid control with the same inputs and nothing poked had 160 at frame 2500.*

Full details, including the bootleg-by-bootleg table: [docs/arkanoid.md](docs/arkanoid.md).

## Slap Fight (Toaplan / Taito, 1986)

**★ New (limited search):** Slap Fight runs **four slow sums over its ROM** (`$0000`-`$BFFF`) while you play. These are ROM
sums, **not a name check**: with a letter of TAITO wrong and all four balanced, nothing happened in 48,000 frames. A failed
first sum gives a passing glitch. A failed second sum, about 13 minutes in, **stops the game** on a black screen. **Sums 3
and 4 are code only.**

`alcon` has the sums at the same addresses, `slapfigha` at others (from their code). **All four bootleg sets looked at have
the checks switched off.** In `slapfighb1` the four sums still run, and **all four fail on its own bytes**, but the `ret z`
after each compare is now a plain `ret`, so nothing happens: the untouched set ran to frame 110,000 in MAME with ordinary
scripted play. In `slapfighb2` and `slapfighb3` the adding is blanked too, and in `slapfighm` every sum passes (those three
are from their code).

<img src="docs/img/slapfigh-stop-pair.gif" width="720" alt="Slap Fight, genuine on the left and a patched copy on the right: the genuine side flies on while the copy goes to a black screen with RAM CHECK OK and stray sprites, and stays there">

*Left: genuine `slapfigh`. Right: a copy we patched, with an A of TAITO changed to B and one byte to balance the power-on
test, so the first two slow sums fail. Same inputs on both sides, nothing poked. Frames 45,840 to 46,440, about 13 minutes in:
the second sum fails at frame 45,988 and the copy stops. In MAME.*

Full details: [docs/taito-slap-fight.md](docs/taito-slap-fight.md).

## Daikaiju no Gyakushu (Taito, 1986)

**★ New (limited search):** Daikaiju no Gyakushu has **seven ROM sums** that step through the ROM in different ways. One reads
**every seventh byte** and ends about a minute in. If it is wrong, it wipes a byte of whatever object the game is handling,
over and over: **play freezes or restarts**.

These are ROM sums, **not name checks**: with a letter of TAITO wrong and the sums balanced, nothing happened. The other
six are code only. MAME has only this one set, so the demonstration is a patched copy.

<img src="docs/img/daikaiju-freeze-pair.gif" width="720" alt="Daikaiju no Gyakushu, genuine on the left and a patched copy on the right: the genuine side plays on while the copy's picture stops changing">

*Left: genuine `daikaiju`. Right: a copy we patched, with two ROM bytes changed: a letter of TAITO (`$53E5`) and a spare byte
(`$7CA2`). The failing sum reads only the second. Same inputs on both sides, nothing poked. Frames 7,000 to 8,500: the copy
stands still from about frame 7,804. In MAME.*

Full details: [docs/taito-daikaiju-no-gyakushu.md](docs/taito-daikaiju-no-gyakushu.md).

## Soldier Girl Amazon (Nichibutsu, 1986)

**★ New (limited search):** the protection chip hands the game 16 bytes of its own program. The game adds them up and asks the chip for the right total. If it is
wrong, those bytes are wiped, and **the player, the enemies and the shots are never drawn**. The game carries on without them.

MAME has no bootleg of it, so the demonstration is a patched copy.

<img src="docs/img/amazon-chip-pair.gif" width="720" alt="Soldier Girl Amazon, genuine on the left and a copy with one chip byte changed on the right, same inputs: the genuine side shows the player at the start of the path, the copy shows the same place with nobody there">

*Left: genuine `amazon`. Right: a copy we patched, with one byte of the protection chip's data changed. Same inputs on both sides, nothing poked:
a coin at frame 600 and Start at frame 800. The player can be seen on the left; on the right the player, enemies and shots are not drawn. In MAME.*

Full details: [docs/nichibutsu-soldier-girl-amazon.md](docs/nichibutsu-soldier-girl-amazon.md).

## Exerizer / Sky Fox (Jaleco, 1987)

**★ New (limited search):** Exerizer counts the games played since switch-on. From the seventeenth, each new game first sums four small pieces of the
program, two of them holding its own checking code. If the total is wrong, **the player gets 248 lives instead of 3**. Interpretation: a tester who tries a copied
board a few times would see nothing wrong, and its new owner would lose money on it.

The bootleg `exerizerb` keeps the code unchanged and passes. The demonstration is a patched copy.

<img src="docs/img/exerizer-lives-pair.gif" width="720" alt="Exerizer's seventeenth game, genuine on the left with two spare ships that run out, and a patched copy on the right with five spare ships that never go down">

*Left: genuine `exerizer`. Right: a copy we patched, with one unused byte changed. Seventeen coins and seventeen Starts on both sides,
nothing poked. The genuine game is over after its three ships. The copy starts with 248 and still shows five spares at the end. In MAME.*

Full details: [docs/jaleco-exerizer.md](docs/jaleco-exerizer.md).

## P-47 (NMK / Jaleco, 1988)

**★ New (limited search):** P-47 adds up its whole program at switch-on. If the total is wrong, the screen goes black and stays black. When Start is pressed, a
second sum checks the code of the first. If that code was touched, **Start does nothing**, and the credit stays on the screen.

The bootleg `p47bl` has the same main program, byte for byte, so it passes both. The demonstration is a patched copy.

<img src="docs/img/p47-start-pair.gif" width="720" alt="P-47 after the same coin and Start, genuine on the left and a patched copy on the right: the genuine game is in its first stage, while the copy is still on the title with CREDIT 1">

*Left: genuine `p47`. Right: a copy we patched, with one byte of the first sum's code changed and the sum put right again. The same coin
and Start on both sides, nothing poked. The copy keeps the credit and stays on its title. In MAME.*

Full details: [docs/jaleco-p-47.md](docs/jaleco-p-47.md).

## Task Force Harrier (NMK / UPL, 1989)

MAME's driver already describes the protection chip and its exchange with the game. **★ New (limited search):** the game also searches its own program for a NOP, the "do nothing"
instruction a copier would use to cut out a check. If it finds one at switch-on, the screen stays black. A second check covers the first talk with the protection chip. If that was altered,
nothing seems wrong until the score passes 1,000,000 points. From then on, **hits on the player stop counting**. Interpretation: it is aimed at copiers, since a player who can't be
hit costs the operator money. A faulty ROM could also trip it by chance.

The bootleg `tharrierb` answers the chip with a replacement of its own, leaves all three checks in place (the NOP search runs again at name entry) and trips none. The demonstrations are patched copies.

<img src="docs/img/tharrier-hits-pair.gif" width="720" alt="Task Force Harrier just past 1,000,000 points, genuine on the left and a patched copy on the right: the genuine plane blows up and its lives go from 3 to 2, while the copy's plane flies on with 3">

*Left: genuine `tharrier`. Right: a copy we patched, with one byte changed (`$0417`: `0C` to `10`). The same recorded inputs on both sides. **The score was set once by us (poked)
to 999,000, at frame 3000 on both sides, because our scripted games only reached about 23,000.** Everything after that is the game's own: the award that passed
1,000,000, the flag it set and the hits. The genuine player is hit at frame 3933 and loses a life; the copy's player flies on. In MAME.*

Full details: [docs/nmk-task-force-harrier.md](docs/nmk-task-force-harrier.md).

## Hidden credits and messages

Hidden credits, greetings and jokes that are not anti-copy checks belong in [arcade-hidden-eggs](https://github.com/MarkHawk/arcade-hidden-eggs). Ownership marks remain here, with player-triggered examples listed in its [eggs table](https://github.com/MarkHawk/arcade-hidden-eggs/blob/main/README.md#eggs-table).

## Checked, nothing found

Games and sets that were looked at for a copy check and gave none. A negative in MAME, from a code search and scripted play,
is weaker than a positive; the lists say what was done.

- **Mario Bros. (Nintendo, 1983).** No gating copy check was found in the genuine code: in MAME, across 400 s of attract mode, several
  scripted games and a static search, nothing reads the copyright text, a ROM sum or an unusual port and then changes credits,
  lives, score, speed, level or a table. The only ROM-sum code is the service-mode "RAM ROM TEST", which shows the sums and has
  nothing to compare them with. The credit counter changes only in the coin and Start routines in all eight sets (`mario`,
  `marioe`, `mariof`, `marioj`, `masao`, `pestplce`, `mariobl`, `mariobla`). No bootleg trips, patches or removes a check, as
  there is none: they changed the self-test's set-up or text only. Separately, `masao` fails at PHASE 16 in MAME because four
  table bytes differ from the genuine set's; the cause is not known and it is not a check. The sound MCU is not dumped in
  MAME, so a check living there would not show.
- **Jr. Pac-Man (Bally Midway, 1983), and the "kick me for a free game" story.** Ned Batchelder's second-hand account
  ([blog post, 2004](https://nedbatchelder.com/blog/200404/arcade_copy_protection)) says that after about 100 games a
  separate chunk of code checks the copyright notice on screen and, if it is missing, shows "Kick me for a free game". In MAME,
  `jrpacman`, `jrpacmanf` and `jrpacmbl` (with Ms. Pac-Man as the control) have no such text in any encoding searched, no
  slam or tilt input, no games counter compared with 100 (105 scripted games each: exactly 105 coin and 105 Start writes, no new
  text after game 100), no read-back of the copyright line, and no code that adds credits outside the coin routine. A copy with
  the copyright line's text changed ("BALLY MIDWAY" to "BOOTLEG COPY", labelled) ran identically. The detectors were proved
  with a poked counter and a poked message. The same hunt over the other General Computer games, by what was searched, is in
  [docs/kick-me-hunt.md](docs/kick-me-hunt.md). Not found in the sources checked.
- **Konami's Amidar (1982) and Video Hustler (1981).** No copy check in either genuine program, in static scans and two
  400,000-frame autoplay runs; Hustler's only protection is its ROM encryption. The Spanish Amidar bootlegs are a different
  case: see [Mandinga](#mandinga-spanish-amidar-bootlegs-1982) and [docs/mandinga.md](docs/mandinga.md#konamis-own-amidar-and-video-hustler).

---

## Cassette games, noted only

Five Data East games for the DECO Cassette System also watch their own protection test, name or logo. These are notes, not finds, and are not
counted in the tables: program bytes changed in memory, not proven on an altered tape. In MAME, with natural inputs:

| Game | Sets | What a changed byte led to |
|---|---|---|
| Rootin' Tootin' | `clapapa` | back to the tape loader, or a hang as play starts |
| Pro Soccer | `cpsoccer`, `cpsoccerj` (code only) | parts of the message "DONT COPY" over a wrecked title page |
| Burnin' Rubber | `cburnrub2`, `cburnrubj` (code only) | a hang and a reset as a game starts |
| 18 Holes Pro Golf | `cprogolf18` | back to the title before the first shot |
| Treasure Island | `ctisland`; `ctisland2` and `ctisland3` (code only) | a mountain with no treasure and no enemies |

---

## It worked on real bootlegs

Scanning the 149 Taito-family sets in a MAME 0.277 collection and running each Lunar Rescue copy in the emulator:

| Set | Made by | Trap as shipped |
|---|---|---|
| **Destination Earth** (`desterth`) | bootleg | **live: the combo gives 3 credits** |
| **Escape from Mars** (`escmars`) | bootleg | **live: the combo gives 3 credits** |
| **Moon Lander, set 2** (`mlandera`) | Leisure Time Electronics (UK) | **live: the combo gives 3 credits** |
| Moon Lander, set 1 (`mlander`) | Leisure Time Electronics (UK) | armed but blocked: patched so the controls read nothing while idle |
| Rescate Lunar (`resclunar`) | Niemer S.A. (Spain) | disabled: `RZ`→`RET` at `$47E6`, plus its own ROM checksum |
| Lunar Rescue Model Racing / Artic copies, Galaxy Rescue | various | switched off: Taito copyright left intact |

Three pirate copies pay out free games. Two others don't: Rescate Lunar patches the trap out directly, and
the other Moon Lander set ignores the controls while the game is idle, which blocks it. All six Space Invaders
Part II sets carry their trap too. Details, including the Moon Base Zeta near miss:
[docs/bootleg-results.md](docs/bootleg-results.md).

The other makers' bootlegs, and Taito's Elevator Action bootleg, each run in MAME 0.285:

| Set | Copy of | What it did with the protection | Result |
|---|---|---|---|
| `krampcb5` | Draw Poker HI-LO (Kramer) | retained the hidden notice and trigger | unaffected in MAME, notice still appears |
| `starw`, `starw1` | Galaxy Wars | blanked the maker's name, overwrote the sum's comparison and replaced the port read | protection removed: the check cannot fail |
| `cosmicgi` | Cosmic Guerilla | has the branch to the program sum replaced; who replaced it is not known | protection removed: the check is never entered |
| `spaceat2` (Space Attack II) | Super Invaders (`sinvzen`) | kept the whole-ROM sum and updated the wanted byte | nothing tripped |
| `invader4` | Space Attack II | blanked the sum (from the code) | protection removed |
| `acombat`, `acombat3`, `acombat4`, `acombato` (Astro Combat), `afire` (Astro Fire), `asterion` (Asterion; MAME: "bootleg?") | Astro Fighter | pointed the first logo check at another byte; missed the second, which still wants Astro Battle's value | **tripped, with no visible effect**: the second check fails at the mother ship (`acombat` run in MAME, the rest from the code) |
| `abattle`, `abattle2` (Astro Battle; MAME: "bootleg?"), `astroff`, `astroff2`, `sstarbtl` | Astro Fighter | kept both logo checks and changed them to suit their own logo (from the code) | nothing tripped |
| `strfight` (Star Fighter) | Astro Fighter | cut both logo checks out (from the code) | protection removed |
| `ccboot2`, `ccbootmr` (Model Racing) | Crazy Climber | changed the maker's name, kept the check, and set its credits to 0 | **tripped, with no visible effect**: it fails once per title page and adds nothing |
| `ccboot`; `ccbootmm` (ManilaMatic) | Crazy Climber | kept the name; blanked it, and the hidden copy to match | nothing tripped |
| `cclimbroper` (Operamatic), `cclimbrrod` (Rodmar) | Crazy Climber | put their own names in the hidden copy, with a penalty of their own (code only) | nothing tripped |
| **`mooncreg`** (Electrogame) | Moon Cresta | **its own check**: blanked its name on screen, but the check still wants it | **tripped: the game breaks down in the eighth game**, untouched, in MAME |
| `mooncrsl` (Laguna), `mooncptc` (Petaco), `mooncrstso`, `meteora`, `smooncrs` | Moon Cresta | their own checks on their own names | nothing tripped; with a letter changed, `mooncptc` loses the ship or restarts |
| `mooncreg2`, `mooncrecm`, `mutacion` | Moon Cresta | a check on an input line (also in `mooncrsl`) | unaffected with the line high; with it low, `mooncreg2` hangs and restarts |
| **Mr. Du!** (`mrdu`) | Mr. Do! (Taito-licensed code) | put back a branch after a checksum that fails in that code, and kept the self-test's ROM sum | **tripped: the diamond gives 41 credits instead of 1** |
| Mr. Lo! (`mrlo`) | Mr. Do! | NOPped both protection-chip branches and both checksum branches | protection removed: runs with no chip |
| `mrdobl`, `mrdofabr` (Fabremar), Yankee DO! (`yankeedo`, a hack) | Mr. Do! | kept the chip reads and the checks | nothing tripped; the boards needed the chip or a copy |
| Junior King, Up Maguila, Donkey King Jr., `dkongjrb` | Donkey Kong Jr. | copyright letters blanked in the graphics ROM; checked program bytes intact | **dodged**: the check sums to zero |
| `dkongjrm` | Donkey Kong Jr. (on Moon Cresta hardware) | the copyright line's screen address set to `0000`; checked bytes intact | **dodged** |
| `dkongjr2` (MAME: possibly a bootleg), `dkongjrpb`, `dkongjrmc` | Donkey Kong Jr. | copyright line left as it was | unaffected |
| `popeyebl`, `popeyeb2` | Popeye (Japan) | device imitated by a 32-byte PROM; the power-on and high-score ROM sums switched off; `popeyeb2` also stops drawing the copyright | **dodged** in play; the service-mode ROM test now fails |
| `popeyeb3` | Popeye | `popeyeu`'s device-free code (pre-decoded level data), sum table recalculated | nothing tripped |
| **Desert Wars** (`dsrtwars`, Andra) | Battlezone | kept "ATARI 1980" and both checks | **unaffected** |
| `defenseb`, `defenderom` | Defender (T.T Defender's code) | kept the logo trap; redrew the WILLIAMS handwriting at its exact length, keeping its last 10 bytes | **dodged**: the drawing still ends at `$6245`; no bomb writes |
| `attackf` | Defender (Blue label) | the same; its handwriting is blanked except the last segment | **dodged** |
| `defence`, `galwars2` | Defender (their own build of the code) | the same | **dodged** |
| `defcmnd`, `startrkd`, `tornado1`, `tornado2`, `zero`, `zero2`, `defndjeu`, `nextcent` | Defender (White label) | copied code that has no trap | unaffected: nothing to trip |
| `mayday`, `maydaya`, `maydayb` (Hoei) | Defender (White label) | no Williams trap in the code it started from; added its own read-back protection | unaffected by Williams' trap; without an answer to its own check, `maydaya` freezes |
| `batlzone` (Video Game) | Hoei's Mayday | kept the read-back protection unchanged | nothing tripped; the board needed the answer, from a chip or a copy |
| **Atlant Olimpic** (`atlantol`, Italy, 1996) | Konami's Hyper Olympic | moved the copyright line off screen | **tripped: Track & Field's check 6 fails and the board freezes** ([details](docs/konami-track-and-field.md#atlant-olimpic-a-real-bootlegs-roms-trip-check-6)) |
| Venus (`venus`) | Gyruss | removed the branch after 20 ROM checks, set the state checks to constants, matched the screen checks to its own "1983"; missed a sound number taken from the "9" of "1983" | protection removed: no check acts; mid-distance kills are silent ([details](docs/konami-gyruss.md#venus-every-check-handled-except-a-sound-number)) |
| `gyrussb` (MAME: "bootleg?") | Gyruss | kept every check; a 17-byte patch, balanced so the ROM test passes, makes the difficulty rise by 3 per stage instead of 1 | nothing tripped |
| `elevatorb` | Elevator Action (`elevator`) | MCU answers stored in an added ROM, all checks patched out | protection removed (one side effect: garbled graphics, seen once in natural play in MAME) |
| **`mandingac`, `mandingarf`** (Spanish bootlegs) | Amidar (`amidars`) | added a boot ROM that sums the on-screen text area (`$2000-$27FF`) | **their own check**: one changed title character restarts the board in MAME |
| `mandinga`, `mandingag`, `mandingaeg`, `mandinka`, `olmandingc`, `olmandingo` and the other Amidar bootlegs | Amidar | text changes; the `$3FBE` bonus stub neutralised, left live (`mandingag`) or removed | no copy check; `mandingag`'s bonus hook adds 4 credits once at board 4 in MAME |
| `retofinvb` | Return of the Invaders | its own 68705 answers by constants and a brute-force search; main ROMs identical to the genuine set | nothing tripped; with the flip DIP set it stalls about 23 s in MAME |
| `retofinvb1`, `retofinvb2`, `retofinvb3`, **Video Dens (Madrid)** (`retofinvbv`) | Return of the Invaders | no MCU; forged or removed the MCU answers and the ROM checksum, and NOPped `$206B-$206D` | **dodged**: they fail the checks, and the NOP removes the free lives (put back in `retofinvb1`, they return) |
| `tigerhb2`, `tigerhb3` | Tiger Heli | stubbed the three MCU exchanges (`ret`, or `ret z` changed to `ret`) and neutralised the delayed flag | protection removed; nothing tripped |
| `tigerhb4` | Tiger Heli | carries its own 68705P5S, which MAME does not hook up | not working in MAME: hangs at power-on |
| **`tigerhb1`** | Tiger Heli | dropped the MCU exchange and added **its own device check** (counter `$C1EA`, then Taito's RAM-error screen) | **its own check halts it at the 16th miss in MAME** (the device is not emulated); real-board behaviour unknown |
| `chopliftu` (Sega, no MCU) | Choplifter | Sega's own relinked build: the 8751's work moved into Z80 code, the data check removed | no protection to trip |
| `chopliftbl` | Choplifter | the 8751's per-frame work rewritten as a Z80 routine at `$0688`; the data checks kept and answered; cold-boot ROM test skipped; licence text removed | protection answered, not removed; no check of its own |
| `arkanoidjbl`, `arkanoidjbl2` (Beta), `ark1ball` | Arkanoid (older Japan) | kept an MCU (a copy of Taito's firmware, or MAME's substitute); both copies of the duplicate block untouched | nothing tripped; the substitute MCU differs in boot check and ball speed |
| `arkangc`, `arkblock`, `arkgcbl`, `arkangc2`, `arkbloc2`, `arkbloc3`, `arkgcbla`, `block2`, `paddle2` | Arkanoid | no MCU; first copy replaced with their own start-up code, comparison replaced | **dodged**: the credit and score writes are skipped |
| `slapfighb1` | Slap Fight | the four slow ROM sums still run and all four fail, but the `ret z` after each compare is now `ret` | protection removed: untouched, it ran to frame 110,000 in MAME and nothing happened |
| `slapfighb2`, `slapfighb3`, `slapfighm` | Slap Fight | the adding is blanked, or every sum passes (from the code) | protection removed |
| `exerionb` | Exerion | patched most of the checks out (MAME's notes) | protection removed |
| `exerionb2`, `exerionba` (Assa) | Exerion | kept two checks, which still pass; turned the penalties of four others into returns (from the code) | protection removed; nothing tripped |
| `irion` (Irion) | Exerion | patched every check out (from the code) | protection removed |
| `exerizerb` | Exerizer | kept both checks and the bytes they sum (from the code) | nothing tripped |
| `p47bl` | P-47 | kept the main program byte for byte | nothing tripped |
| `tharrierb` | Task Force Harrier | its own 68705 answers the protection chip's part; all three checks left in place; two bytes of the program changed, both coin tests | nothing tripped |
| `arkatayt`, `arktayt2` (Tayto) | Arkanoid | first copy blanked, six branches of the second edited, the comparison loop kept but its mismatch branch NOPped | **dodged** |

So three bootlegs outside Taito's family tripped a check in MAME with something to show for it: Mr. Du!, which pays out, Atlant Olimpic, which freezes, and
`mooncreg`, which breaks down on a check its own makers added. Six copies of Astro Fighter and two of Crazy Climber fail an inherited check as well, with nothing to see. The
rest dodged the checks, removed them, or never touched what they guard. None of Defender's thirteen bootlegs in MAME
trips its trap: five dodged it, and eight never had it. Neither Gyruss bootleg trips a check either: Venus removed them,
and `gyrussb` balanced its patch (Centuri's licensed `gyrussce`, not a bootleg, trips nothing too). Interpretation: whether the dodging was
deliberate can't be told from the bytes; blanking a graphics ROM, or skipping a draw call, was also simply the easiest
way to remove a copyright line.

Astro Combat (`acombat`), a bootleg of Astro Fighter, was first listed here from a run with the wave number poked. It has since been played
to the mother ship with real inputs and nothing poked. The inherited check fails there, with no visible effect: see [its page](docs/data-east-astro-fighter.md#in-mame).

This fits the old rumour of an arcade machine that gave free games for a button trick: the copies existed, and the trick worked on them.
Which copies pay out: [docs/bootleg-results.md](docs/bootleg-results.md#which-copies-pay-out-for-the-button-trick).

## Was this policy?

Interpretation: on the evidence so far, in the Taito games covered here the deliberate free-credit traps were a tactic of 1979–81, when copied boards were everywhere.
Later games punished edited boards quietly or stopped them. The later payouts found come from failed checks, and
whether anyone meant them as payouts can't be told: Mr. Du!'s, on a real bootleg (see Universal below), and Gyruss's
free play, on an edited copy (see Konami below).

- **Taito:** the original 1978 Space Invaders has no trap, only an easter egg. Both 1979 games put the trap in the
  **add-on ROM at `$4000`** and tie it to an anti-copy check. Through the 1980s Taito moved to **hardware
  protection**: custom microcontrollers ([MCUs](#terms-used)) the game can't run without. Since checked: Balloon Bomber, Lupin III,
  Polaris, Space Chaser, Indian Battle and Steel Worker (no trap), and the Z80 games that followed: Crazy Balloon,
  Space Cruiser, Space Seeker, Alpine Ski, Wild Western, Jungle King, Front Line, Elevator Action (no free-credit
  trap; Front Line spoils the score instead). Grand Champion (1981) does give free credits, and Buggy Challenge (1984) free fuel, when the
  maker's name is changed. Elevator Action's 68705 supplies part of the game's own code, and a failed ROM sum makes it write an "8" on
  screen; its bootleg stores that code in an added ROM and patches nine places: by 1983 the protection lived in
  hardware. Taito America's Space Dungeon (1981) has silent checksums over parts of its program that
  make objects draw wrongly, one of them delayed to the 64th event; its "STOLEN" message is never shown.
- **Atari:** Centipede (the check is in every revision checked: 1, 2, 3 and 4, and the Japanese set) and the first two revisions of Asteroids Deluxe pay out on copies; Asteroids
  Deluxe revision 3 drops it. Atari's other tricks of the time were evidence and sabotage rather than payouts:
  Centipede's hidden Morse-code signature, used in court, and checksum failures that wreck the game: Tempest's
  cripple later rounds and Millipede's run arbitrary code until it is unplayable (see [Prior art](#prior-art)).
  Battlezone (1980) does both: its copyright sum is the price of a game, so a changed copyright gives credits away, and
  a second check stops the game for good at the second bonus tank (both published by McFadden). Red Baron (1980)
  reboots a board whose RANDOM doesn't behave like a genuine POKEY's, and breaks the picture if its copyright line
  is altered, both only once the high-score table has filled since power-on.
  Gravitar and Black Widow (1982) were checked against Atari's original source code, matched to the MAME sets
  (`gravitar`, `gravitar2`, `lunarbat`, `bwidow`) by the per-chip checksums on Atari's project sheets: neither has a
  copy check, only the self-test's ROM, RAM and POKEY tests, and MAME has no bootleg of either. A pattern, not proof: among Atari's
  1979–84 coin-ops in MAME, only 1979–80 games have bootlegs (Asteroids, Centipede, Missile Command, Battlezone),
  protected or not. Popularity, hardware that was harder to copy (a colour vector monitor, two POKEYs), copiers
  moving to other makers' games, and bootleg boards never dumped would explain that as well as protection would.
  Interpretation: Black Widow's source defines the copyright message's address and length (`ZATLIS`, `ZATLIC`) but
  never uses them, and the shipped build's link map doesn't list them; that could be a check that was never written
  or was taken out, or something unrelated, such as a routine to copy the message.
- **Williams:** sabotage rather than payouts. Defender (1980) has its published logo trap in the Red, Blue, Green and
  T.T sets but not in the White label. Interpretation: if the White label is the earlier code, the trap was added after
  it; the sources checked do not date the White label, so the other reading, that a later release dropped it, cannot
  be excluded. Stargate (1981) goes further, with two disguised ROM sums over the program and four sites that corrupt a
  random byte when they fail. Interpretation: that looks like a move from one check on the logo to broader hidden
  checks on the whole program; whether it was a deliberate policy cannot be told from two games. Its
  [hidden screens](docs/williams-ownership-screens.md) of 1981 to 1986 are a different thing: they name the maker
  and punish nothing.
- **Kramer:** the hidden notice survived in a copy and later supplied evidence of copying in court.
- **Universal:** Galaxy Wars (1979) already punishes late and quietly, with a coin lock after 31 games, and Cosmic
  Guerilla (1979) goes for the coins too, by chance, at a game over. Cosmic Alien (1979) and Sengoku no Jieitai / No Man's Land
  (1980) read the drawn name and spoil the game itself: no shots, or fewer and fewer enemy tanks. Space Panic
  (1980) spreads its sums about and ties some to the title. Interpretation: Galaxy Wars, Cosmic Alien,
  No Man's Land and Space Panic guard the name, where Mr. Do!'s sums
  guard the chip reads; Lady Bug (1981), between them, shows only a power-on sum.
  Mr. Do! (1982) relies on a protection chip, and sums the code that reads the chip. Interpretation: the
  sums make patching that code change the game quietly (scene counters, the diamond's free credit) instead of failing
  visibly. On Universal's code the diamond sum passes and on Taito's its branch was removed; only Mr. Du!'s edit makes
  it fire, so whether a payout was ever intended can't be told. Other cases found where a failed sum paid out are
  Taito's Grand Champion, on a patched copy, and Tempest's revision 1, whose buggy anti-piracy checksum could award 40 free credits (see [Prior art](#prior-art)).
- **Nintendo:** sabotage rather than payouts. Donkey Kong (1981) freezes if "NINTENDO" is changed; Donkey Kong Jr.
  (1982) has the same check at the same addresses and breaks the vines instead. Popeye (1982) relies on a protection
  device and adds three ROM sums: test mode at power-on, random lives after a high-score entry, and a lost credit.
  Interpretation: Donkey Kong Jr.'s routine looks like Donkey Kong's re-pointed at new bytes, and its E kit carries a
  copy that was re-pointed without its constant being updated.
- **Sega:** two games, two methods. Congo Bongo / Tip Top (1983) hides seven checks in its own program and fails by reset, slowdown,
  a wiped score or free credits; Choplifter (1985) puts its checks in a microcontroller. Interpretation: the free credits
  look like a way to hurt the operator, but they need a change that few copiers would make.
- **Data East, Technos Japan and UPL:** four games, four different penalties. Astro Fighter (1979) brings shot enemies back, 18 Holes Pro Golf
  (1981) gives extra tries, Minky Monkey (1982) keeps starting again and Mouser (1983) takes the ladders away. All four guard the maker's name
  or logo, not the program. Interpretation: Pro Golf's extra tries cost the operator, as Taito's free credits did, but may be only a side effect.
- **Zilec-Zenitone:** one game. Check Man (1982) takes the player's credit, as Nichibutsu's Moon Shuttle did the year before.
- **Jaleco:** no single method. Exerion (1983) mostly resets, but gives 255 credits to a good player; Exerizer (1987) gives 248 lives after sixteen games; P-47
  (1988) simply stops. Interpretation: the two gifts cost the operator, as Taito's did, and both wait until a board is in use.
- **NMK:** P-47 (1988, sold by Jaleco) stops openly. Task Force Harrier (1989, sold by UPL) does that for one kind of change, and for another makes the player safe from hits after 1,000,000 points.
  Interpretation: the second costs the operator, as the gifts in Exerion and Exerizer do.
- **Nichibutsu:** name checks that touch the credits. Crazy Climber (1980) gives them away; Moon Shuttle and Gomoku Narabe Renju (1981) take them. Soldier Girl
  Amazon (1986) moves to a chip and spoils the picture. Interpretation: the first costs the operator and the next two the player, so the aim may have changed.
- **Bootleggers:** Spanish copiers of Moon Cresta and Amidar, and the makers of Tiger Heli's `tigerhb1`, added checks of their own. The Moon Cresta ones guard the copier's
  name. Interpretation: once a copy sold, it needed protecting from the next copier.
- **Exidy:** a lock against conversions rather than a punishment. It stops the game openly, with an error code, and has a way out for whoever knows the hidden line. Interpretation: that
  suggests Exidy expected to open some of these boards itself.
- **Konami:** copyright checks, mostly rather than payouts, from 1982 to 1984. The original Time Pilot (1982) already had a
  dense set of them, with event-triggered checks, many checksums and palette checks, failing by reset, hang or garbage
  graphics ([TCRF](https://tcrf.net/Time_Pilot_(Arcade))). In 1983 Track & Field locked up edited boards instead of paying out on copies, adding hidden
  games-started counters and arming kept for good in battery-backed RAM; one of its checks fails on the ROMs of a real
  1996 bootleg (Atlant Olimpic), in MAME. Gyruss (1983) instead checks all the time: 29 ROM sums and 5 read-backs of
  the drawn copyright, failing by reset, hang or a wrong game state, with some sums folded into the game's own state
  numbers so that there is no branch to remove. A copyright edit with the ROM sums fixed gives free play in MAME.
  Interpretation: whether Konami meant that as a payout can't be told; 00 minus 1 giving 99 credits may be a side
  effect of reaching "push start" with no credits. If it was meant, it is the one Konami case found that pays out
  rather than stops or spoils. In 1984 Time Pilot '84 failed by sabotage, as Atari's Tempest and Millipede already did, and added an on-screen
  accusation.

## How it was found

1. Disassembled the program ROMs: Intel 8080 for the Taito games, 6502 for the Atari ones (see [Terms used](#terms-used) for the CPUs). (Atari's Lunar Lander was
   checked first as a control, an unrelated 1979 game on a 6502, and is clean: see [docs/lunar-lander-clean.md](docs/lunar-lander-clean.md).)
2. Found the credit counter by inserting coins in the emulator, then traced **every** instruction that writes it.
   Anything other than "coin in" and "start pressed" is suspicious.
3. Ran the Taito ROMs in a purpose-built 8080 emulator of the Space Invaders board, held the combos, and
   simulated a bootleg by altering one letter of "TAITO". The credits appeared; on the unmodified ROM
   they don't.
4. Turned the patterns into a scanner, which finds every hidden routine above and, on the original
   Space Invaders, only the known easter egg.
5. For the Atari games, scanned every set that uses Atari's coin routine (`atari/slamscan.py`), went through every
   remaining credit write by hand, and confirmed each trap in MAME with Lua scripts that play the game unattended,
   on a genuine and a simulated bootleg board.
6. For Konami, a 6809 disassembly of Track & Field, made while checking its Hammer Throw for a missing easter egg;
   the checks turned up on the way, and were verified with Lua scripts using MAME's debugger. Comparing the checked
   bytes of every dumped Track & Field set then turned up Atlant Olimpic tripping check 6, and a scanner built on the
   Track & Field checks (not included here) found Time Pilot '84's. Both were run in MAME, Atlant Olimpic by a script
   that plays the game with no RAM pokes and Time Pilot '84 with edited copies of a genuine set.
7. For the Z80 games (Mr. Do!, Donkey Kong Jr., Popeye, and Gyruss's main CPU): disassembled with MAME's `unidasm`, from the CPU images MAME
   actually loads (Popeye's program ROMs are encrypted). Found the protection reads and every loop that sums memory,
   then confirmed each check in MAME with Lua read, write and execution taps, edited copies of a genuine set, and, for
   the protection hardware, Lua taps that change what the CPU reads without touching any ROM. Donkey Kong's published
   check was the control for Donkey Kong Jr.; Mr. Do! had no known software check to use as a control, so "nothing
   found" there is weaker.
8. Space Dungeon (6809): a disassembler checked against `unidasm`, and a decode of every byte offset of the ROM to
   look for anything that could print the message. Battlezone: Andy McFadden's disassembly first, then MAME runs.
9. One rule for the MAME runs in steps 7 and 8: an edited zip is the only folder on the ROM path, and the run logs
   the bytes MAME actually loaded. With the real ROM folder as a second path, MAME rejects the edited file on its
   checksum and silently loads the genuine one; that turned up in the Donkey Kong control runs.

10. For the eleven games added in December 2026: one copy with a letter of the name changed, then a second with one check made to
    pass, both on the same inputs as the genuine set. That second copy is what tells a name check from a ROM sum.
11. For Astro Combat: genuine and bootleg play different games on the same inputs, because the random numbers are made from the program's own bytes. So the
    untouched bootleg was compared with a copy of itself that has only the one check put right.

Side trails: [the "kick me for a free game" story](docs/kick-me-hunt.md), looked for and not found (that search
is what turned up Asteroids Deluxe and Centipede; General Computer's own games, Ms. Pac-Man to Quantum, were searched
too, with the same result), and [the easter egg that travelled](docs/easter-egg-travelled.md),
Space Invaders' "TAITO COP" in other companies' games.

## Try it yourself

ROMs are not included: you need your own MAME sets.

**Requirements**

- **Python 3.8 or later** for the Taito scanner and the verify scripts. **Pillow** (`pip install pillow`) is needed to
  write screenshots and GIFs. **z80dis** (`python3 -m pip install z80dis`) is needed only to scan the Z80 games.
- **MAME 0.285**, with `mame` on your path (or set `MAME=/path/to/mame`), for the Lua demos. They run through
  `scripts/mame.sh`, which needs bash and the standard `timeout` and `nice`.
- **A ROM folder** (the examples use `~/roms`), holding one zip per game named by its MAME short name, such as
  `lrescue.zip` or `bzone.zip`. Keep each clone's parent zip beside it, and add device zips where a demo needs one
  (Space Dungeon needs `m68705p3.zip`, Elevator Action `m68705p5.zip`). Merged sets work with the Taito scanner, which expands the clones inside them
  itself. For the MAME demos, `mame -verifyroms <set>` passing on your folder is the test. The sets each demo needs are
  listed in [docs/USAGE.md](docs/USAGE.md#the-november-2026-demos) and [docs/ROMLIST.md](docs/ROMLIST.md).

**Versions used.** The Taito and earlier Atari results are from MAME 0.277 ROM sets. The Konami results and the eight
later games (Battlezone, Defender with Hoei's Mayday, Space Dungeon, Stargate, Mr. Do!, Donkey Kong Jr., Popeye and
Elevator Action) were
run in MAME 0.285, with ROM sets from
0.277. Other versions are untested; ROM names and checksums change between MAME releases.

**Taito** (pure Python 3: a disassembler, a signature scanner and an 8080 emulator of the Space Invaders board):

```bash
python3 trapscan.py run lrescue.zip --frames 1720 --patch 4676=13 \
    --hold start1+fire+right@1600-1700 --watch 20eb     # bootleg simulation -> credits 03
```

**Atari** (MAME's Lua scripting; the scripts play by themselves and print the credit count):

```bash
mame astdelux1 -autoboot_script atari/astdelux_trap.lua              # copyright changed: +2 credits at some game overs
atari/demo_bzone.sh credits ~/roms                                   # Battlezone: genuine 1 -> 0, "ATARO" 1 -> 27 -> 53
```

**Konami** (MAME's Lua scripting and debugger; the Konami results are from MAME 0.285):

```bash
python3 konami/build_roms.py ~/roms          # one-byte edits of trackfldu, built from your own set into konami/roms/
konami/demo.sh 2 ~/roms                      # "KONAMI" -> "KNNAMI", counter at 1,499: genuine passes, edited boot-loops
konami/demo_atlantol.sh check6 ~/roms        # Atlant Olimpic against genuine Hyper Olympic, check 6 armed: genuine carries on, atlantol freezes
python3 konami/build_tp84.py ~/roms          # two edited Time Pilot '84 sets, built from your own set into konami/roms/
konami/demo_tp84.sh sumkept ~/roms           # genuine against the edit with the ROM sums kept: screen flips, controls swap, message printed
konami/demo_gyruss.sh ~/roms                 # Gyruss: genuine against "KNNAMI" with the ROM sums kept: no coin, Start gives a game and 99 credits
```

**Universal, Nintendo, Taito and Taito America** (MAME's Lua scripting; each script runs both sides, prints the logs and
writes the GIF. Space Dungeon's, Elevator Action's and Donkey Kong Jr.'s edits are built from your own zip into a temporary folder; Popeye's
ROM files are encrypted, so its one-byte edit is made in MAME's decrypted copy in memory, from Lua, and no zip is
changed; Mr. Do! needs no edit, as Mr. Du! is a real dump):

```bash
universal/demo_mrdu.sh ~/roms                # Mr. Do! against the bootleg Mr. Du!: the diamond gives 1 credit, or 41
nintendo/demo_dkjr.sh ~/roms                 # Junior King climbs; genuine Donkey Kong Jr. with one checked tile changed falls
nintendo/demo_popeye.sh ~/roms               # Popeye: 3 lives against 4 after the high-score sum fails
taito/demo_sdungeon.sh ~/roms                # Space Dungeon: the delayed check fires on the 64th event
taito/demo_elevator.sh ~/roms trap           # Elevator Action: running sum fails at boot frame 24,578, the MCU writes an "8"
taito/demo_elevator.sh ~/roms replay         # elevatorb, seed 1796013157: 3,219 bytes wrong at frame 513,082 (about 30 min)
```

**Kramer Draw Poker HI-LO** (still and paired GIF from fresh NVRAM):

```bash
kramer/demo_kramer.sh ~/roms
```

**Williams and Hoei** (MAME's Lua scripting and debugger; the Defender and Stargate edits are built from your own zip
into a temporary folder; Mayday needs no edit, as the no-chip case is a Lua read tap):

```bash
williams/demo_defender.sh ~/roms             # Defender: logo colour changed: WCURS 6245 -> 0000, bomb writes 0 -> 13
williams/demo_logotab.sh ~/roms              # the WILLIAMS handwriting of genuine and five bootlegs: all end at $6245
williams/demo_stargate.sh ~/roms             # Stargate: one sampled byte changed: hidden sum 37 -> 38, random byte writes in play
williams/demo_mayday.sh ~/roms               # Mayday (maydaya): no chip: freezes at the first object destroyed
```

More commands (the genuine-board runs, the MAME debugger steps, the verify scripts, Centipede, the slam-switch scan,
the whole-collection search) and full instructions: [docs/USAGE.md](docs/USAGE.md#every-maker-at-a-glance).
Sets worth collecting: [docs/ROMLIST.md](docs/ROMLIST.md).

How new games are added: [docs/STYLE.md](docs/STYLE.md).

## Caveats

- Williams' hidden screens: in MAME only, nothing poked. That they were meant as proof of ownership is supported by the
  source of Sinistar, Robotron and Stargate and is interpretation for the other six games.
- Confirmed by disassembly and emulation, **not yet on real hardware**.
- The Taito Z80 games are scanned statically (no Z80 emulator here); the Z80 games added later (Mr. Do!, Donkey Kong
  Jr., Popeye, Gyruss's main CPU and Elevator Action) were run in MAME.
- Which real boards had one of the Part II input lines high is unknown. MAME leaves them low (Taito's wiring),
  so the trap is off there unless you poke the flag. If you have a genuine or bootleg Part II board: are port 0
  bits 1 and 3 (both grounded on Taito's schematic) really tied low on yours, and how is that link made? Does the
  combo work? An issue on this repo with the answer would settle it.
- The Asteroids Deluxe bootleg is simulated (I don't know of a dumped bootleg of revision 1 or 2 with its copyright
  changed): the copyright bytes are edited in memory, and the high-score table is emptied at each game start so every game ends with a new top score. Two more checks in that game, one during play and a ROM checksum, are not traced yet.
- The Centipede demonstration changes only the two reads at the check, to show its effect; a real board without a
  POKEY would differ in other ways too.
- The Track & Field edits are simulated (one byte changed in a genuine set), only checks 1 and 2 are demonstrated on
  them, and check 6 on a real bootleg, Atlant Olimpic. The other dumped bootlegs change no checked byte. Konami's
  results are from MAME 0.285, emulation only.
- Atlant Olimpic: the genuine control used a forced flag (the genuine game has no continues; the flag-setting code is
  byte for byte identical in both sets). That the real bootleg board has no working watchdog is an inference from the
  code, not from a board.
- Time Pilot '84 has no known bootleg. Its demonstration needs a two-byte edit (the copyright and the year) that keeps
  the ROM test's sum, because a one-byte edit is stopped by the ROM test first; it also uses a RAM poke to open the
  rare checks, and free play because a coin did not register in MAME. The comparison with the original Time Pilot is
  from TCRF's Time Pilot page, not from running that game.
- Mandinga: MAME 0.285. The restart loop is shown with one title byte changed in a private copy of `mandingac` (`$2265`,
  `41` to `4F`). The bonus hook was shown in natural play with the lives poked (board counter natural; one seed reached
  board 4), the recording is not committed, and whether it fires on a real board depends on a chip bit that was not
  measured. Konami's Amidar and Video Hustler: no copy check found in static scans and two 400,000-frame autoplay runs.
- Tiger Heli: MAME 0.285. The wrong answers were forced by a read tap; the delayed flag's consumer was run with poked state
  (its natural trigger not found); the `tigerhb1` runs top up the lives by script, and the device tap is an inferred model.
  `tigerhb4` does not start in MAME. The UKVAC board description is second-hand and the thread's board was not identified.
- Choplifter: MAME 0.285. The sum and CRC cases use a patched copy of the 8751 dump; the data-check GIF uses a synthetic set
  (genuine Z80 ROM, no 8751) whose two sides start in different states; the warm-start flag was forced in most runs. No real
  board or real bootleg board was tested.
- Gyruss: MAME 0.285, no board tested. MAME ignores the watchdog (the `$C000` write is mapped to nothing), so a hang
  stays a hang there; on a board the watchdog would presumably reset it. The free play is shown on an edited copy of a
  genuine set (three bytes), with nothing poked; no set in MAME changes the copyright and keeps the sums. Most of
  the per-check runs topped the lives byte `$9620` up by RAM poke so the game reached the stage checks (each poke
  logged); the free-play demo and the bootleg runs poke nothing. C27 and C28 were not shown in MAME. Venus's missing
  sound is measured from waveforms and one on-screen kill, not listened to. "Nothing else found" (no sub-CPU check, no
  initials Easter egg, no further checks) is weaker than the positive findings: there is no published list of the
  checks to test the method against.
- Battlezone: the board with "ATARO" is a simulation (no bootleg in MAME changed the copyright). The credit count is
  read from RAM, because the game doesn't show it; the 100,000-point run poked the score to 99,000, and the kill after
  it was the game's own.
- Return of the Invaders: MAME 0.285. The trap pair uses a patched copy (TAITO to VIDEO, one compensation byte) to
  simulate a bootleg; the rolling-sum runs poke the sum's pointer to `$1F00` so it ends at once (the real pass is about
  50 minutes of play, from the sampled rate).
- Arkanoid: MAME 0.285. The credit and score effects are shown with one comparison read poked (ROMs unedited), because
  no unpoked set trips the check. `arkaboot` could not be run (two Z80 files not in the collection) and the newer
  Tournament set never reached the comparison. The substitute-MCU findings are about MAME's `515d77b6` image, not about
  Beta's or `ark1ball`'s own chips.
- Red Baron: no bootleg in MAME; both checks forced in MAME on the genuine set. The POKEY runs poked the arming byte
  `$0174` to 01 and forced either the check's result or RANDOM (`$18` in play; that run's fail was the game's own).
  The copyright run changed ROM byte `$32CA` (`$6E` to `$44`) in MAME's memory and poked the score to 5,000 in each
  game; the 5th entry filled naturally. The watchdog timing is MAME's. Atari's source code labels both checks and shows when they arm. The
  other sources checked were history.dat and MAME's driver comments; TCRF was not checked.
- Space Dungeon: one scripted-play seed; the delayed check was shown with its counter poked to 63, the 64th event
  natural (in the attract demo).
- Mr. Do!: no known software check to test the method against. Mr. Du!'s 41 credits were shown with one RAM write,
  the random roll at the first natural chance of a diamond; the spawn, the pick-up and the award were natural (a run
  with nothing written found three diamonds in about 155 emulated hours, none usable). "With chip" means MAME's chip.
  One of the two sums (check A) is from the code only.
- Galaxy Wars: MAME 0.285. A patched copy we made (V to U). The GIF and the runs of that copy poke nothing. The other sets were run with the counter poked, and their coin-path port check was not examined.
- Cosmic Guerilla: MAME 0.285. Every penalty result ran on the two bytes MAME rewrites; as dumped, the game stalls
  after a game over in MAME. The patched copies are ones we made. Not run on a real board.
- Space Panic: MAME 0.285. `panic4`'s life length was measured with monster collision poked off. Two patched copies we made. Only the whole-program and title sums were made to fail; the
  other effects are read from the code, and the sum at `$2944` never ran.
- Cosmic Alien: MAME 0.285. Patched copies we made of `cosmica1` and `cosmica`, nothing poked. The other three sets are code only.
- Sengoku no Jieitai / No Man's Land: MAME 0.285. A patched copy we made, nothing poked. `nomnlndg` is code only.
- Space Attack II: MAME 0.285. Patched copies we made of `spaceat2` and `sinvzen`, nothing poked. `invader4` is code only.
- Grand Champion: MAME 0.285. A patched copy we made, nothing poked. `grchampa`'s two checks are code only: that set kept resetting after a coin in MAME, even unpatched.
- Front Line: MAME 0.285. A patched copy we made, nothing poked. One of its effects (`$58E2`) is code only, and the slow ROM sums' own penalties were not seen. `frontlina` was not run.
- The Tin Star: MAME 0.285. A patched copy we made, nothing poked. Its slow ROM sum never finished, so that sum's effect is not known. `tinstara` is code only.
- Astro Fighter: MAME 0.285. A patched copy we made, nothing poked. `acombat` was run untouched with nothing poked, and again for longer with the fuel and ships poked. What the other bootlegs do is code only.
- 18 Holes Pro Golf: MAME 0.285. Patched copies we made, nothing poked. The 170 tries were not played out.
- Minky Monkey: MAME 0.285. Patched copies we made, no inputs, nothing poked. Only the attract mode was run.
- Mouser: MAME 0.285. A patched copy we made, nothing poked. `mouserc` was run as it is, not patched.
- Check Man: MAME 0.285. A patched copy we made, nothing poked. `checkmanj` is code only.
- Exerion: MAME 0.285. A patched copy we made, with the top score poked to 80,000. The other checks and all the bootlegs are code only.
- Exerizer / Sky Fox: MAME 0.285. A patched copy we made. The lives poke nothing. The second check was shown with the bonus page and its counters poked. `skyfox` and `exerizerb` are code only.
- P-47: MAME 0.285. Patched copies of `p47` we made, nothing poked. The other sets are code only.
- Task Force Harrier: MAME 0.285. Patched copies of `tharrier` and `tharrierb` we made. The black screen pokes nothing. For the hits, the score was poked once to 999,000 on both sides; scripted games only reached about 23,000. The count at name entry was seen with the check at switch-on bypassed, and its effect on hits is code only. `tharrieru` is code only; player 2's side was read, not run. The original protection chip's program isn't dumped.
- Crazy Climber: MAME 0.285. A patched copy of `cclimberj` we made, nothing poked. `cclimber` and `cclimbera` are code only. The Operamatic and Rodmar penalty is code only: 20 scripted games did not reach the score it needs.
- Moon Cresta copies: MAME 0.285. `mooncreg` was run untouched, with nothing poked. The `mooncptc` and `mooncreg2` results are on patched copies we made; the low input line was simulated. `mooncrsl` was armed by poke, and passes. `mutacion` is code only.
- Moon Shuttle and Gomoku Narabe Renju: MAME 0.285. Patched copies we made, nothing poked. Moon Shuttle's other four sets were run as they are, not patched.
- Soldier Girl Amazon: MAME 0.285. A patched copy we made, with one byte of the protection chip's data changed, nothing poked. `amazont` and `amatelas` are code only.
- Exidy 440 games: MAME 0.285. Genuine sets run on other games' chip contents, nothing poked. The release line has no name in MAME on the gun games, so a script wrote it into the recordings. The year and name changes are patched copies we made. Owners report the blank chip cure working for Chiller; for the other games it is shown in MAME only. `showdown4` does not start in MAME.
- Cassette games: program bytes changed in memory, not proven on an altered tape. Some sets are code only.
- Congo Bongo / Tip Top: MAME 0.285. Patched copies we made. The reset and the slowdown poke nothing; the tests on towers 3 and 4 set the tower and the game step by poke. The letters E and G and the random round are code only.
- Victorious Nine: MAME 0.285. A patched copy we made, nothing poked. Its slow ROM sum never finished, so that sum's effect is unknown.
- Buggy Challenge: MAME 0.285. A patched copy we made, nothing poked; pedal and wheel worked by a script. The GIF's two sides are different drives. Its slow ROM sum never finished, so that sum's effect is unknown. `buggychlt` is code only.
- Go Go Mr. Yamaguchi: MAME 0.285. A patched copy we made, nothing poked. The penalty jumps to a changing address, so other runs could end differently.
- Slap Fight: MAME 0.285. Patched copies we made, and `slapfighb1` untouched; nothing poked. The penalties of sums 3 and 4, and everything about the sets other than `slapfigh` and `slapfighb1`, are code only.
- Daikaiju no Gyakushu: MAME 0.285. Patched copies we made, nothing poked. Six of its seven sums are code only.
- Donkey Kong Jr.: scripted play reached screen 1 only; `dkingjrv` is not in the 0.277 sets.
- Elevator Action: MAME 0.285. The trap demo changes two ROM bytes (`$34F0`, `$7C70`) and plays naturally. The penalty
  sum (frame 113,294, about 32 minutes in) was seen to fire, but the scene its flag changes was not reached, so its
  effect is read in code only. The bootleg's garbled picture was seen in natural play once, in one MAME run of 2.4
  hours (seed logged, reproduced on replay); how often it happens is not measured, and its comparison side is repaired
  by poke. `elevator` takes one watchdog reset at start-up in MAME (MT 07399); inputs are timed from the last reset.
- Popeye: the high-score and copyright triggers were poked (the score; the copyright sum's sequence state), and the
  edit was made in MAME's decrypted copy of the program, because the ROM files are encrypted.
- Defender: the control is a one-byte ROM edit (the logo colour); nothing is poked. One scripted player, about 80 s of
  play per run; the check was sampled at the first attract logo, once per power-up. `nextcent` never left the audit
  pages in MAME, so its result rests on its code; `tornado2` and `defndjeu` are marked preliminary in MAME. What the
  corrupted variables do to the play was not examined.
- Mayday: the no-chip failure was shown on `maydaya` only, with a Lua read tap, not a ROM edit; "with chip" means
  MAME's hack. The repo's demo switches the tap on at frame 3000, after the attract-mode check has passed, because with
  its inputs that check runs first; with the tap on from power-up, the board restarts there instead (seen while
  porting the demo, not examined further).
- Draw Poker HI-LO (Kramer): all game state natural, nothing poked, MAME 0.285. The notice was reproduced
  in `dphl`, `smshilo` and `krampcb5`, with exact snapshot matches on input playback.
  Emulation is not hardware. The link between `krampcb5` and historical Joker Poker 54
  is not established. The pair blocks Cancel on the left input read (Stand only),
  with Stand + Cancel on the right and all other inputs matching.
- Stargate: simulated (no bootleg in MAME); one byte of a genuine set changed, and the wave end is a labelled poke (the
  enemy counters zeroed). One of the four sites (`SGTRAN`) was not seen to corrupt a byte (a 1-in-10 roll, two tries).
  The power-up hit on a genuine board was seen only with a blank NVRAM. Whether the hidden copyright shows on a real
  monitor was not tested.
- TCRF: The Cutting Room Floor doesn't permit automated access. Its Time Pilot, Track & Field, Tempest, Millipede and Space
  Invaders pages were consulted before that was known; it was not checked for Time Pilot '84, Gyruss, the eight later games
  (Battlezone, Defender with Mayday, Space Dungeon, Stargate, Mr. Do!, Donkey Kong Jr., Popeye, Elevator Action) or the 1985–86 pages, Mandinga, Galaxy Wars, Cosmic Guerilla, Space Panic, the sixteen games added in December 2026 or Task Force Harrier, so "not found in the sources
  checked" for those rests on other sources only. The Donkey Kong Jr. YouTube video is covered under [Prior art](#prior-art). TCRF links in these docs are not checked by the link checker, by request.
- "Right" means bit 6 of input port 1, the standard Space Invaders wiring.
- Bagman: in MAME 0.285 only, not on a board. The chord was held by script in a MAME recording; nothing was poked. The
  search for earlier reports was limited: see [Prior art](#prior-art).
- "Not found in the sources checked" means not found online, in Computer Archeology, 6502disassembly.com or the arcade
  history databases, and, except for Time Pilot '84, Gyruss and the eight later games (see the TCRF note above), in
  TCRF. For Gyruss and those eight, each doc lists the sources it checked: MAME's driver sources and change history,
  MAME Testers, Arcade Museum forum threads, jammarcade.net, Arcade History, Arcade Database and others. For Galaxy
  Wars and Space Panic: MAME's driver sources and a short web search (23 December 2026); not found in the sources
  checked. For the eleven games added in December 2026: the same two, a short web search (23 December 2026) and the comments in
  each game's MAME driver source. For Congo Bongo / Tip Top: a limited search in December 2026 and the same driver comments. For Astro Fighter, 18 Holes Pro Golf, Minky Monkey and Mouser: a limited search in December 2026. For the Nichibutsu games and the Moon Cresta copies: the same. For the Exidy 440 games: a limited search in December 2026 and the notes in MAME's driver source. For Check Man, Exerizer and P-47: a limited search on 26 December 2026 (the web and MAME's driver source). For Task Force Harrier: a limited search on 29 December 2026, in English and Japanese, with MAME's driver source and its 2003 log. For Exerion: MAME's driver notes. For Cosmic Guerilla: MAME's driver source and MAME Testers 05237 only. If you know otherwise, open an issue;
  I'd love to hear it.

## Prior art

Other anti-copying tricks from the same era that are documented. The Time Pilot, Tempest and Millipede entries rest on
TCRF pages consulted earlier, before TCRF's policy on automated access was known, and not rechecked:

- **Centipede (Atari, 1980)** adds credits when its POKEY isn't genuine (above), and hid a data pattern that spells
  "COPYRIGHT 1980 ATARI" in Morse code once decoded. The Morse pattern does nothing at run time; Atari used it as
  evidence in court that the bootleg *Magic Worm* was copied from its code
  ([Arcade Blogger](https://arcadeblogger.com/2019/06/29/atari-centipedes-hidden-code-trap/),
  [6502disassembly.com](https://6502disassembly.com/va-centipede/Centipede_rev4.html)).
- **Asteroids Deluxe (Atari, 1980)**: the credit trap is in [Atari's source code](https://github.com/historicalsource/asteroids-deluxe) (`DSTRD0.MAC`), public since
  October 2021, with a comment calling it a copyright error that gives two free games one time in three. A
  [disassembly](https://github.com/tcottrill/Asteroids-Deluxe-Full-Disassembly-and-C-Port) from September 2026 explains it too.
- **Red Baron (Atari, 1980)**: [Atari's source code](https://github.com/historicalsource/red-baron) (`RBARON.MAC`) labels the POKEY protect counters and the
  copyright check, and shows the high-score entries they wait for: the 7th and the 5th.
- **Battlezone (Atari, 1980)**: **Andy McFadden's commented disassembly**
  ([6502disassembly.com](https://6502disassembly.com/va-battlezone/)) documents both of its copyright checks: the
  sum used when credits are deducted, and the check that stops the saucer sounds after 100,000 points and is never
  cleared. The measured effects above (each Start adds 26 credits; the game stops at the second bonus tank) and Desert
  Wars being unaffected are all this repo adds.
- **Williams' hidden screens (1981–86)**: see [the sources on that page](docs/williams-ownership-screens.md#prior-art-and-sources-checked). Dan Gibson, as reported by Time Extension, put forward the ownership idea for Bubbles.
- **Defender (Williams, 1980)**: the logo trap is in Williams' source code
  ([mwenge/defender](https://github.com/mwenge/defender)). It was found from **Aaron Bottegal**'s disassembly
  ([AaronBottegal/Defender-Source-Code](https://github.com/AaronBottegal/Defender-Source-Code)) and described in a
  [nesdev thread](https://forums.nesdev.org/viewtopic.php?f=23&t=19987) (2020): a compare with `#$6245` tied to the
  Williams title drawing, and a crash if the intro is replaced. **nowhereman999**
  ([Glen's Weblog](https://nowhereman999.wordpress.com/2021/08/25/back-to-defender-copy-protection-progress/), 2021)
  gives the check at `$E10E`, the random writes into the game's variables and a patch that removes it, crediting
  Bottegal. [tobybuk/DefenderPort](https://github.com/tobybuk/DefenderPort), a JavaScript port of the source, describes
  the bomb that fires unless `WCURS` holds `$6245`, the value the genuine logo leaves there. None of them covers the
  bootlegs; the disassembly and the port were not read in full here.
- **Williams v. Artic (3rd Cir. 1982)** ([text](https://www.digital-law-online.info/cases/215PQ405.htm)) found that the
  Defense Command ROM was copied from Williams' code. The Defender ROMs also
  hold an unreferenced "COPYRIGHT 1980 - WILLIAMS ELECTRONICS" string, which `defcmnd` (Defense Command) keeps. The
  opinion records this stored, never-displayed notice as evidence of copying: Artic's printed-out ROMs "contained the
  'buried' Williams copyright notice in code". It does not mention the logo trap.
- **Mayday (Hoei, 1980)**: Sean Riddle's [New Williams Multigame](http://www.seanriddle.com/newmg.html) page says he had
  to patch Mayday's protection, "a couple of comparisons", for his multigame; MAME's driver hacks around the reads. What
  the check reads, where the two compares are and what a mismatch does were not found in the sources checked.
- **Draw Poker HI-LO (M. Kramer, 1980)**: the Andrews opinion credits Robert Battaglia and records the hidden notice,
  the abnormal button sequence and its use as evidence of copying
  ([Court opinion](https://law.justia.com/cases/federal/appellate-courts/F2/783/421/41759/)). MAME's `norautp.cpp`
  historical notes cite the case
  ([Driver notes](https://github.com/mamedev/mame/blob/master/src/mame/misc/norautp.cpp#L78-L90)). Atari Compendium
  lists the hidden legend and says Joker Poker 54 contains it too
  ([Easter egg contest](https://www.ataricompendium.com/game_library/easter_eggs/eastereggcontest.html)).
- **Stargate (Williams, 1981)**: the hidden sums are in Williams' source code
  ([historicalsource/stargate](https://github.com/historicalsource/stargate)); no description of them was found in the
  sources checked.
- **Donkey Kong (1981)** checks part of "NINTENDO" in its copyright line and freezes if it has been changed
  ([Super Mario Wiki](https://www.mariowiki.com/Donkey_Kong_(game)); furrykef's [dkdasm](https://github.com/furrykef/dkdasm)).
  Donkey Kong Jr.'s check above uses the same routine at the same addresses; for it, a piracy check is shown in a YouTube video ("Donkey Kong Jr. - Piracy Check") that links to TCRF; that description
  was not read.
- **Mr. Do! (Universal, 1982)**: its protection chip, the screens it leaves uncleared and the NOP bypass that Mr. Lo!
  uses were described on the [Arcade Museum forum](https://forums.arcade-museum.com/threads/mr-do-pcb.386835/) in
  2016; the EXTRA letters that stay lit are [MAME Testers 08201](https://mametesters.org/view.php?id=8201).
- **Galaxy Wars (Universal, 1979)**: its check of input port IN0, in the comments of MAME's `8080bw.cpp`.
- **Cosmic Guerilla (Universal, 1979)**: the freeze after a game over is
  [MAME Testers 05237](https://mametesters.org/view.php?id=5237), and MAME's developers patch two bytes to cure it
  ([`cosmicg.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmicg.cpp)). The self-check
  behind it was not found in the sources checked (limited search).
- **Crazy Climber (Nichibutsu, 1980)**: the check on NIHON BUSSAN is credited to Kerry Stillin, on the Atari Compendium (the page was not opened for this repo).
- **Moon Cresta copies (1980)**: MAME's [`galaxian.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/galaxian/galaxian.cpp) says that `mooncrsl` and `mooncreg2`
  crash if one input reads low, and that it "could be protection (or a bad hack)". The name checks are not mentioned there.
- **Exidy 440 games (1984–89)**: MAME's [`exidy440.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/exidy/exidy440.cpp) lists the wiring check with its error codes, and the
  protection chips of Clay Pigeon, Showdown and Yukon. The Cutting Room Floor covers five of the games, Cheyenne, Combat, Crackshot, Clay Pigeon and Top Secret: the bytes 01, 02, 03 and 04 that raise
  the settings chip error when a cheat writes them, and the messages. That is as summarised in web search results, December 2026; the pages themselves were not opened. Three Arcade Museum forum threads
  report matching errors on converted boards (search summaries only): see [the page's caveats](docs/exidy-440.md#caveats). In a
  [fourth](https://forums.arcade-museum.com/threads/exidy-crossbow-pcb-owners-please-confirm-blue-jumper-wire-locations.444809/#post-4001204) (May 2019), read in full, two owners cleared "error 0" on Chiller conversions, one by
erasing the settings chip and one by overwriting it. They did not know why it worked. Their practical tip: if a burner cannot erase the 2804, write it full of `$FF`.
- **Space Attack II (bootleg, 1980)**: that it is a bootleg of Super Invaders, and Space Invaders Part Four a bootleg of it, is in
  MAME's [`8080bw.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midw8080/8080bw.cpp). The sum is
  not mentioned there.
- **Go Go Mr. Yamaguchi (Kaneko / Taito, 1985)**: MAME's
  [`tsamurai.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/tsamurai.cpp) marks four reads on this
  board "protection?". They are not the name sum described above.
- **Slap Fight, Front Line and The Tin Star**: their 68705 protection chips are in MAME's
  [`slapfght.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/toaplan/slapfght.cpp) and
  [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp). The sums are not
  mentioned there.
- **Front Line (Taito, 1982)**: related work: in December 2026 MAME fixed a timing fault that sent the game into its
  "anti-piracy mode" ([commit a3d8e865c1e0](https://github.com/mamedev/mame/commit/a3d8e865c1e0)).
- **Popeye (Nintendo, 1982)**: the protection device, and the reset without it, are described at
  [jammarcade.net](https://jammarcade.net/popeye-tech-info/) (2017) and in MAME's driver.
- **Track & Field (Konami, 1983)**, above, works like Donkey Kong's check (the copyright line, and a stopped game) and
  like Time Pilot's (below), but adds hidden games-started counters with thresholds, and arming that stays for good
  in battery-backed RAM. Its hidden "©KONAMI 1983" message was published by cmonkey on UKVAC in 2016; the counters, the permanent arming
  and a bootleg tripping one of its checks were not found in the sources checked.
- **Gyruss (Konami, 1983)**: **cmonkey**, on the Arcade Museum forum in March 2015
  (["Gyruss - Line across the screen + TEST ROM"](https://forums.arcade-museum.com/threads/gyruss-line-across-the-screen-test-rom.339280/page-3)),
  published that the main Z80 checks ROM ranges in "over 20 different places in the code", with results "from a reset
  to an unplayable game", and that the checks "have had the JR NZ,xxx NOPed in Venus"; no addresses were given in the
  text read. The March 2015 post also has a `gyruss.png` attachment with some protection details; it was not inspected, so individual-address priority remains provisional. In the same thread cmonkey documented the sub CPU's diagnostics report: a 16-bit sum of its ROM, written to
  shared RAM when the diagnostics ROM asks for it (a report, not a check). Shoestring's
  [Gyruss test ROM](https://jammarcade.net/gyruss-test-rom/) checks the main ROMs' CRCs, Venus included. **mdeslaur**'s
  [gyruss-konami1-bypass](https://github.com/mdeslaur/gyruss-konami1-bypass), from the forum thread
  ["Bootleg Gyrus Konami-1 dumps needed"](https://forums.arcade-museum.com/threads/bootleg-gyrus-konami-1-dumps-needed.558971/)
  (2025 to 2026), patches the sub-CPU ROM for a plain 6809 and keeps its sum so the test ROM still passes it. The UKVAC
  threads ["Gyruss bootleg but it's not Venus"](https://www.ukvac.com/forum/threads/gyruss-bootleg-but-its-not-venus.10715/)
  and ["The Konami-1 crypto engine on a Gyruss bootleg"](https://www.ukvac.com/forum/threads/the-konami-1-crypto-engine-on-a-gyruss-bootleg.25360/)
  cover bootleg hardware and the encryption, not the checks. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Time Pilot (Konami, 1982)** already had a dense set of copyright checks. [TCRF](https://tcrf.net/Time_Pilot_(Arcade)) lists them: two copies of the
  copyright string drawn on alternate frames, plus two more in the sprite ROM; checksums of the copyright and of many
  code ranges across six phases (boot, crosshatch, title, demo and gameplay, special checks, high-score entry);
  palette checks on the copyright line and on individual letters ("M", "K", "N"); checks triggered by game events
  (losing a life, the next stage, entering stage 5); and failures by reset, hang or garbage graphics. **So
  event-triggered checks, multiple checksums, and checks on how the copyright is displayed (in Time Pilot its palette,
  in Track & Field its screen position) were already in Time Pilot in 1982.** Time Pilot '84 and Track & Field above
  are in the same family.
- **Tempest (Atari, 1981)**: a buggy anti-piracy checksum in the first revision could award 40 free credits; Atari
  fixed it in revision 2 ([Arcade Blogger](https://arcadeblogger.com/2018/12/15/golden-age-arcade-games-bootlegs-lawsuits-litigation/),
  [MAME's `tempest.cpp` notes](https://github.com/mamedev/mame/blob/mame0285/src/mame/atari/tempest.cpp)). TCRF also says its failed checks "cripple many aspects of the game during later rounds,
  rendering further gameplay impossible" ([TCRF](https://tcrf.net/Tempest_(Arcade))). That is sabotage as such: the
  game keeps running but is wrecked.
- **Millipede (Atari, 1982)**: per TCRF, a failed copyright checksum makes the game run arbitrary code every 128
  frames until it is unplayable ([TCRF](https://tcrf.net/Millipede_(Arcade))). Again the game is wrecked rather than
  stopped.
- **Elevator Action (Taito, 1983)**: David Haywood's
  ["Fall of the M68705"](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/) (2017) lists it among the games
  whose new MCU dumps confirmed the ones MAME uses (his note on bootleggers who misunderstood a protection is about
  Tokio). MAME's [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp) documents
  the Z80 side of the MCU link and calls the bootleg's extra ROM a "protection crack";
  [MAME Testers 07399](https://mametesters.org/view.php?id=7399) documents the start-up watchdog reset and its cause, a
  Z80 and MCU deadlock (AJR). The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Return of the Invaders (Taito, 1985)**: MAME's
  [`retofinv.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/retofinv.cpp) notes the genuine and
  the bootleg MCU (with the flip-screen hang); the Spanish
  preservation site [recreativas.org](https://www.recreativas.org/return-of-the-invaders-14794-videodens) says the Video
  Dens version's copyright was changed. None describes the checks or the free-life jump.
- **Arkanoid (Taito, 1986)**: MAME's
  [`arkanoid.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp) documents the MCU link, the
  regional MCU dumps and the bootleg differences; Stephh's note there ("IMO these changes are made to bypass the
  checksums") is about the bootlegs' notice edits, and the file says of CRC `515d77b6` that it "came from an unprotected
  bootleg", without naming the board. The
  [UKVAC repair discussion](https://www.ukvac.com/forum/threads/need-some-help-on-arkanoid-bootleg.67854/) and
  [FinalBurn Neo's driver](https://github.com/finalburnneo/FBNeo/blob/master/src/burn/drv/taito/d_arkanoid.cpp) cover the
  boot countdown and Paddle 2's reply. None of these describes the duplicate comparison.
  mills5 [reported on 12 October 2026](https://bsky.app/profile/mills5.bsky.social/post/3mxooptdlcc2f) that failing the game's anti-tamper check shows hidden developer credits
  after GAME OVER, then freezes; whether that is the check described here is not known. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Mandinga (Amidar bootlegs, 1982)**: MAME's `galaxian.cpp` and `scobra.cpp` note that no Amidar set runs on Amidar
  hardware as the schematics describe and model the Scramble protection PAL ("Logic is not exactly known"), and mark the
  `mandingarf` boot ROM as taken from `mandingac`. A forum thread on the
  [Konami Scramble protection PAL](https://forums.arcade-museum.com/threads/konami-security-pal-scramble-k10s-pal16l8.427637/page-2)
  and the [emulators.org Scramble page](https://emulators.org/emulator/scramble/) describe the chip; neither mentions
  Amidar or the checksum. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Tiger Heli (Toaplan / Taito, 1985)**: MAME's
  [`slapfght.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/toaplan/slapfght.cpp) records the bootleg patches
  and that `tigerhb1`'s MCU code "seems patched"; the MAME 0.126u1 notes (per a search summary) record a developer adding the
  MCU simulation for `tigerhb1`; a UKVAC thread and an Arcade-Museum thread discuss the board. None describes the check at
  `$0F9C`. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Choplifter (Sega, 1985)**: MAME's
  [`system1.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/sega/system1.cpp) and the libretro mame2003-plus
  [pull request 2074](https://github.com/libretro/mame2003-plus-libretro/pull/2074) describe the 8751's hookup (bus master,
  interrupts) and not the checks; [the Guru's decap page](https://gurudumps.otenko.com/decap/index.html) lists the 315-5151
  chip as read. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- **Space Invaders Part II's board check:** its reset was identified by repairers in 2022, as a guard against
  ROM-swap upgrades, with the patch to remove it
  ([Arcade Museum forum](https://forums.arcade-museum.com/threads/taito-3-board-space-invaders-part-2-bad-shifter-causes-resets.504475/),
  [UKVAC](https://www.ukvac.com/forum/threads/taito-3-pcb-invaders-boardset-resetting.75648/)); MAME's driver notes
  the two lines are tied low on Taito's schematic. The credit trap behind the same check was not found in the sources checked.
- **Space Dungeon (Taito America, 1981)** has a message in its ROM, "STOLEN FROM THE GOOD BUDDY'S AT TAITO BY AN
  UNAUTHORIZED DO BADDER", quoted by
  [Arcade Database](https://adb.arcadeitalia.net/dettaglio_mame.php?game_name=sdungeon&lang=en) ("Developer messages are
  hidden in the ROM chip sd19"); [pronama.jp](https://pronama.jp/2024/05/31/space-dungeon/) (2024) says no command
  displays it. The code agrees: it is never shown (above).
- **Gravitar and Black Widow (Atari, 1982)**: Atari's source code and project sheets are public
  ([historicalsource/gravitar](https://github.com/historicalsource/gravitar),
  [historicalsource/black-widow](https://github.com/historicalsource/black-widow), released in October 2021). The
  web sources checked (Arcade Italia's database, the Arcade Museum, The Basement Arcade, the AtariAge thread on the
  source release, 6502disassembly.com's list of source listings) say nothing about copy protection in either game or
  about a bootleg of either. The Cutting Room Floor doesn't permit automated access, so its pages were not checked.
- General Computer's "kick me for a free game" story, told second-hand
  ([Ned Batchelder](https://nedbatchelder.com/blog/200404/arcade_copy_protection)); not found in the Atari coin-routine
  sets or in General Computer's own games (Ms. Pac-Man, Jr. Pac-Man, Food Fight, Quantum, Super Missile Attack), see
  [the hunt](docs/kick-me-hunt.md).

Not found in the sources checked: that the Lunar Rescue and Part II traps actually run, that they're
tied to a copy check, and that the Lunar Rescue one pays out on real bootlegs (Destination Earth, Escape from Mars,
one version of Moon Lander). For the later games: Mr. Do!'s sums over its protection code and Mr. Du!'s 41 credits;
Popeye's three ROM sums and what its bootlegs did about them; how Donkey Kong Jr.'s bootlegs dodged its check, and the
E kit's broken copy of it; Space Dungeon's checksums; what Defender's bootlegs did about its logo trap (the five that
kept the last ten bytes of the handwriting, the eight built on the White label, which has no trap); Mayday's read-back
check and `batlzone` keeping it; Stargate's hidden sums running in the shipped ROMs, and its compare before the sum
exists. Already published: Donkey Kong's check (and see its entry above for Donkey Kong Jr.). On the Konami side, and
not on TCRF's Time Pilot page: Track & Field's hidden games-started counters and thresholds, its permanent arming in
battery-backed RAM, a real bootleg (Atlant Olimpic) tripping it in MAME in scripted normal play, and Time Pilot '84's
on-screen accusation. For Gyruss: the addresses, ranges and effects of the individual checks, the five read-backs of
the drawn copyright, the sums used as game states, the coin-time checks, the free play from a sum-fixed copyright
edit, the sound number in the copyright year and Venus's miss of it, Centuri's and `gyrussb`'s compensation bytes, and
`gyrussb`'s faster difficulty climb. Wrecking the game on failure, as Time Pilot '84 does, was already in Atari's
Tempest and Millipede; only the accusation and its particular effects (lives, screen flip, control swap) are Konami's.
For Atari's Gravitar and Black Widow: that neither has a copy check, and Black Widow's unused `ZATLIS`/`ZATLIC`. For
Elevator Action: the MCU's command protocol, its table of Z80 code, its sabotage routine and why it does not fire, the
Z80's sum checks and the "8", what the bootleg's extra ROM contains, and the bootleg's garbled picture. For Return of
the Invaders: the TAITO tile check and the rolling ROM sum, the free-life jump and the bootleggers' NOP, the `$3B`
boot sum, and the brute-force round trip. For the Mandinga bootlegs: the boot ROM's sum of the on-screen text and its
restart loop, the maker line's text, and the `$3FBE` bonus-credit hook and its credits in MAME. For Tiger Heli: the
257-byte challenge table, the data round trip, the delayed flag and its sound-reset consumer, and `tigerhb1`'s own
device check and its 16-failure halt. For Choplifter: what the 8751's firmware checks (the sum, the CRC and the
`$C088`/`$C089` data check), the delayed increment and how the bootleg reimplements the chip's work. For Arkanoid: the
second 109-byte copy and its comparison, the refresh-register writes into the credits and score addends, and the
ball-speed and boot-check differences of MAME's substitute MCU image. For Kramer's Draw Poker HI-LO: the exact
trigger, Stand and Cancel held together as a final hand of two pair or better is scored. For Red Baron (limited search):
what the player sees when each of its two checks fails; the checks and when they arm are in Atari's source code. For Bagman:
the Valadon credit screen and the blanked call in the three Moon Cresta bootlegs (limited search). For Galaxy Wars:
the sum over the maker's name, its 32-game delay and coin lock, and what the Star Wars and Taito sets did with it; for
Space Panic: its nine sums, the title characters used as start addresses, their effects, `panic4`'s patched compares and faster air bar
and the hidden second name (both limited search: MAME's driver sources and a short web search (23 December 2026); not
found in the sources checked).
For Cosmic Guerilla: the self-check at game over, its penalty, that it causes the known stall, and the replaced branch
in `cosmicgi` (limited search: MAME's driver source and MAME Testers 05237).
For the eleven games added in December 2026 (limited search: a short web search on 23 December 2026 and the comments in MAME's
driver sources): the name checks of Cosmic Alien, Sengoku no Jieitai / No Man's Land, Grand Champion, Front Line, The Tin Star,
Victorious Nine, Buggy Challenge and Go Go Mr. Yamaguchi; the ROM sums of Daikaiju no Gyakushu, Slap Fight and Space Attack II;
their penalties; how the sums are switched off in Slap Fight's bootlegs; and what Space Attack II did with its sum.
For Congo Bongo / Tip Top (limited search: December 2026, and the comments in MAME's driver source): the seven checks and
their penalties. The Ikegami Tsushinki logo in the graphics was already known (Game Developer Research Institute).
For Astro Fighter, 18 Holes Pro Golf, Minky Monkey and Mouser (limited search: December 2026): the name and logo checks, their
penalties, and what each Astro Fighter bootleg did with them.
For Check Man, Exerizer / Sky Fox and P-47 (limited search: 26 December 2026, the web and MAME's driver source): Check Man's letter check and the lost credit; Exerizer's two checks, the 248 lives and
the stop after the bonus page; P-47's two sums, the black screen and the dead Start. For Exerion: only what `exerionb2`, `exerionba` and `irion` did; the checks themselves are in
Stephh's notes in MAME's driver source.
For Task Force Harrier (limited search: 29 December 2026, in English and Japanese): the search for NOPs and its black screen, the check of the first chip talk, and the hits that stop counting. The
protection chip and its exchange with the game are described in MAME's driver source, and MAME's 2003 log mentions in-game resets from protection; neither effect was found described.
For Moon Shuttle, Gomoku Narabe Renju, Soldier Girl Amazon and the Spanish Moon Cresta copies (limited search: December 2026): the checks, their penalties, and how
Electrogame's is armed. For Crazy Climber: only what the bootlegs did with its known check.
For the Exidy 440 games (limited search: December 2026, and the notes in MAME's driver source): that the bytes behind the settings chip error are an earlier game's signature, which game signs and which
refuses, the line that releases it, and the copyright year used as a jump.

For Williams' hidden screens (limited search: short web searches on 19 and 24 December 2026, the latter mostly result
summaries, and the sources listed on [its page](docs/williams-ownership-screens.md#prior-art-and-sources-checked)): the
game-by-game list and the "court check" and "ripoff" source comments.

Sources checked for Bagman (December 2026, web search): Wikipedia, the Killer List of Videogames / Museum of the Game (arcade-museum.com), arcade-history.com, MobyGames, Lost in Translation (exotica.org.uk), StrategyWiki, shmups.wiki and the shmups forum, Hardcore Gaming 101, and search-engine summaries of The Cutting Room Floor and the Atari Compendium (pages not opened). GameFAQs and KLOV/UKVAC forum threads were not searched individually.

## References

- Congo Bongo: Game Developer Research Institute, [Research Methods](https://gdri.smspower.org/wiki/index.php/About:Research_Methods) (the
  Ikegami Tsushinki logo), and Wikipedia, [Congo Bongo](https://en.wikipedia.org/wiki/Congo_Bongo) (the development credit)
- [The Cutting Room Floor: Space Invaders (Arcade)](https://tcrf.net/Space_Invaders_(Arcade)), the "TAITO COP" easter egg
- [Computer Archeology: Space Invaders](https://www.computerarcheology.com/Arcade/SpaceInvaders/), hardware and original
  code, and also the "TAITO COP" button sequences
- [6502disassembly.com: Centipede](https://6502disassembly.com/va-centipede/Centipede_rev4.html), commented disassembly
- [arcade-history.com: Lunar Rescue](https://www.arcade-history.com/game/1418/)
- [MAME machine data: Space Invaders Part II](https://data.spludlow.co.uk/mame/machine/invadpt2)
- MAME's driver sources ([`8080bw.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midw8080/8080bw.cpp),
  [`cosmic.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmic.cpp),
  [`cosmicg.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/cosmicg.cpp), `asteroid.cpp`, `centiped.cpp`, `pokey.cpp`, `trackfld.cpp`, `tp84.cpp`,
  [`bzone.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/atari/bzone.cpp),
  [`mrdo.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/universal/mrdo.cpp),
  [`dkong.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nintendo/dkong.cpp),
  [`popeye.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nintendo/popeye.cpp),
  [`qix.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/qix.cpp),
  [`williams.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midway/williams.cpp),
  [`williams_m.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/midway/williams_m.cpp),
  [`gyruss.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/konami/gyruss.cpp),
  [`arkanoid.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/arkanoid.cpp),
  [`retofinv.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/retofinv.cpp),
  [`slapfght.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/toaplan/slapfght.cpp),
  [`system1.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/sega/system1.cpp),
  [`taitosj.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/taitosj.cpp),
  [`grchamp.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/grchamp.cpp),
  [`astrof.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/astrof.cpp),
  [`progolf.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/progolf.cpp),
  [`btime.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/dataeast/btime.cpp),
  [`mouser.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/upl/mouser.cpp),
  [`exerion.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/exerion.cpp),
  [`skyfox.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/skyfox.cpp),
  [`megasys1.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/jaleco/megasys1.cpp),
  [`nmk16.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nmk/nmk16.cpp),
  [`cclimber.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/cclimber.cpp),
  [`gomoku.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/gomoku.cpp),
  [`terracre.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/terracre.cpp),
  [`nb1412m2.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/nichibutsu/nb1412m2.cpp),
  [`galaxian.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/galaxian/galaxian.cpp),
  [`exidy440.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/exidy/exidy440.cpp),
  [`zaxxon.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/sega/zaxxon.cpp),
  [`flstory.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/flstory.cpp),
  [`buggychl.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/buggychl.cpp),
  [`tsamurai.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/tsamurai.cpp),
  [`lsasquad.cpp`](https://github.com/mamedev/mame/blob/mame0285/src/mame/taito/lsasquad.cpp)), for memory maps, inputs,
  POKEY behaviour and the protection hardware; MAME commit
  [16a0695af](https://github.com/mamedev/mame/commit/16a0695afe88108dc69edcde75f39aa2057d7de4), which swapped the names
  `popeyebl` and `popeyeb2` in 2018
- [MAME 0.285: Kramer / DPHL driver](https://github.com/mamedev/mame/blob/mame0285/src/mame/misc/norautp.cpp), memory maps and inputs.
- [Kramer v. Andrews, 783 F.2d 421 (4th Cir. 1986)](https://law.justia.com/cases/federal/appellate-courts/F2/783/421/41759/), Battaglia's hidden notice and evidence of copying.
- [Atari Compendium Easter egg contest](https://www.ataricompendium.com/game_library/easter_eggs/eastereggcontest.html), the Kramer legend and Joker Poker 54.
- [Andy McFadden: Battlezone, commented disassembly](https://6502disassembly.com/va-battlezone/), the source of both
  Battlezone checks
- Williams' source code: [mwenge/defender](https://github.com/mwenge/defender) (Defender) and
  [historicalsource/stargate](https://github.com/historicalsource/stargate) (Stargate)
- Atari's source code: [historicalsource/gravitar](https://github.com/historicalsource/gravitar) (Gravitar and the
  Lunar Battle prototype) and [historicalsource/black-widow](https://github.com/historicalsource/black-widow) (Black
  Widow), with the project sheets whose per-chip checksums tie them to the MAME sets
- Aaron Bottegal: [Defender-Source-Code](https://github.com/AaronBottegal/Defender-Source-Code) and the
  [nesdev thread](https://forums.nesdev.org/viewtopic.php?f=23&t=19987); nowhereman999:
  [Back to Defender: Copy Protection & Progress](https://nowhereman999.wordpress.com/2021/08/25/back-to-defender-copy-protection-progress/);
  [tobybuk/DefenderPort](https://github.com/tobybuk/DefenderPort)
- [Williams Electronics, Inc. v. Artic International, Inc. (3rd Cir. 1982)](https://www.digital-law-online.info/cases/215PQ405.htm)
- [Sean Riddle: New Williams Multigame](http://www.seanriddle.com/newmg.html), on Mayday's protection
- [furrykef/dkdasm](https://github.com/furrykef/dkdasm), the Donkey Kong disassembly whose check was the control for
  Donkey Kong Jr.
- [MAME Testers 08201](https://mametesters.org/view.php?id=8201) and the Arcade Museum forum threads
  ["Mr. Do PCB"](https://forums.arcade-museum.com/threads/mr-do-pcb.386835/) and
  ["WTB: Security IC used in Popeye"](https://forums.arcade-museum.com/threads/wtb-security-ic-used-in-popeye.557068/)
- [jammarcade.net: Popeye tech info](https://jammarcade.net/popeye-tech-info/) and
  [Not In Mame: Popeye pcb (bootleg) repair](https://notinmame.blogspot.com/2018/05/popeye-pcb-bootleg-repair.html)
- [Arcade Database: Space Dungeon](https://adb.arcadeitalia.net/dettaglio_mame.php?game_name=sdungeon&lang=en) and
  [pronama.jp: Space Dungeon](https://pronama.jp/2024/05/31/space-dungeon/)
- Gyruss: cmonkey and others, Arcade Museum forum,
  ["Gyruss - Line across the screen + TEST ROM"](https://forums.arcade-museum.com/threads/gyruss-line-across-the-screen-test-rom.339280/page-3);
  mdeslaur, ["Bootleg Gyrus Konami-1 dumps needed"](https://forums.arcade-museum.com/threads/bootleg-gyrus-konami-1-dumps-needed.558971/)
  and [mdeslaur/gyruss-konami1-bypass](https://github.com/mdeslaur/gyruss-konami1-bypass);
  [jammarcade.net: Gyruss test ROM](https://jammarcade.net/gyruss-test-rom/); UKVAC,
  ["Gyruss bootleg but it's not Venus"](https://www.ukvac.com/forum/threads/gyruss-bootleg-but-its-not-venus.10715/) and
  ["The Konami-1 crypto engine on a Gyruss bootleg"](https://www.ukvac.com/forum/threads/the-konami-1-crypto-engine-on-a-gyruss-bootleg.25360/)
- David Haywood, ["Fall of the M68705"](https://mamedev.emulab.it/haze/2017/06/22/fall-of-the-m68705/) (2017), and
  [MAME Testers 07399](https://mametesters.org/view.php?id=7399), for Elevator Action's MCU and its start-up reset
- [List of Taito games (Wikipedia)](https://en.wikipedia.org/wiki/List_of_Taito_games)
- Taito's Space Invaders Part II schematics (CPU AA017757, ROM AA017756A, I/O and sound PV070010) and board photos,
  from robotron-2084.co.uk (Dave2084); thanks for making them available
- Arcade Museum forum (HudsonArcade, Lurch666 and others) and UKVAC, for the repair-side knowledge of Part II's
  board check

*Mark Hawkings, Bexley, 2026.*

Licence: MIT
