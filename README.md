# Pokémon Silver mods

Four mods for **Pokémon Silver** (English) in **Gen1Recomp**, the engine behind the Gen1Recomp mode of
the Phosphor app on iPhone and iPad. They are made and tested with Gen1Recomp 0.4.18.

They need your own copy of the game. There are no ROMs, no save files and no graphics taken from a
Nintendo game in this repository.

| Mod | In short | Status |
| --- | --- | --- |
| [Silver Comfort](mods/silver-comfort) | Small things that make playing easier. | [Download 1.2.3](dist/silver-comfort.zip) |
| [Silver 251](mods/silver-251) | All 251 Pokémon in one game, without trading. | [Download 1.1.0](dist/silver-251.zip) |
| [Polished Refresh](mods/polished-refresh) | New places and stories. | [Download 1.7.0](dist/polished-refresh.zip) |
| [Silver Challenge](mods/silver-challenge) | For when the game gets too easy. | [Download 1.2.2](dist/silver-challenge.zip) |

All four are out and work together. You can also use any of them alone.

### [Silver Comfort](mods/silver-comfort)

Small things that make playing easier.

- Running
- Fly between Johto and Kanto from the same map
- WAIT in the START menu, to move the game's clock forward
- TMs that are never used up, and a menu to forget and relearn moves
- Move names next to TMs and HMs
- A free shop with evolution items
- Shops that add stronger items as you travel
- Master Ball and Rare Candy on sale after the League
- A bag without limits
- Several save files
- A Pokédex that remembers where you were
- A notepad that writes down what people tell you, until it has happened
- Shared experience

### [Silver 251](mods/silver-251)

All 251 Pokémon in one game, without trading. Each part has its own switch.

- Every ordinary Pokémon that Silver lacks lives somewhere in the wild
- Every ordinary wild Pokémon appears at least 10% of the time where it lives
- Pokémon that evolved by trading evolve at level 36, or with a stone
- Snorlax and Sudowoodo come back until you have caught them
- Lapras in Union Cave and the Bug-Catching Contest are there every day

The 11 legendaries come with Polished Refresh. With both mods on, all 251 can be had.

### [Polished Refresh](mods/polished-refresh)

New places and stories.

- All 11 legendaries, each with a place and a story: from Lawrence the collector to Celebi's journey into the past
- A legendary that gets away roams until you catch it
- Lyra, who starts out from New Bark Town with you, battles you and later goes for the badges herself
- Team Rocket's four Executives with names and new lines, and Jessie, James and Meowth
- Routes 47 and 48 and Yellow Forest
- All of Shamouti Island with its beaches and three small isles, Valencia Island with Prof. Ivy, and Navel Rock, where
  Leaf waits
- The coast of Johto: Goldenrod Harbor, Cherrygrove Bay with its berry trees, and Magnet Tunnel between Goldenrod City
  and Route 32
- Rugged Road and Snowtop Mountain north of Route 39, the Sinjoh Ruins with Cynthia, and the Embedded Tower with Steven
- Celadon University, and the Battle Tower and Battle Factory with seven battles in a row for Battle Points
- Four places Kanto had lost: the Pewter Museum, the upper floors of Silph Co., the Safari Zone, and the cellar under
  the Celadon Game Corner with Candela, Spark and Blanche
- Fossils from a dig under Union Cave, revived at the Ruins of Alph or in the Pewter Museum: Omanyte, Kabuto and Aerodactyl
- Two traders in Cianwood City, for Hitmonlee and Hitmonchan
- More to explore: Viridian Forest, Faraway Island, Seafoam Islands, Cerulean Cave, the Pokémon
  Mansion, and the old lab under Cinnabar's volcano

The stories and places, not only those of the legendary Pokémon, follow
[Polished Crystal](https://github.com/Rangi42/polishedcrystal) by Rangi42 and contributors. The texts, maps and
pictures are our own. Polished Refresh is a separate fan mod. It is not an official part of that project, and its
authors have not reviewed or endorsed it.

### [Silver Challenge](mods/silver-challenge)

For when the game gets too easy.

- A difficulty for each save file: normal, hard or expert
- Rematches with the Gym Leaders, the rival, the League and Red, and with Lyra if you use Polished Refresh. They are
  stronger each round
- New Game Plus: start again and choose what comes along. Old Pokémon come at level 8, in their first stage

## Install

1. Export a backup of your save.
2. Download the .zip of the mod: open its link above and press the download button. Do not unpack it.
3. Import it as a mod for Silver, then start the game again.

To update, import the new .zip in place of the old one and keep only one version of each mod on.

## Work on the mods

```
mods/<mod>/README.md   what the mod does, its files, tests and traps
mods/<mod>/src/        the mod itself, the way the engine loads it
mods/<mod>/tests/      scripts that play the mod in the real engine
mods/<mod>/tools/      scripts that draw its pictures or maps, where it has any
dist/                  the finished .zip of every mod
scripts/               setup.sh, test.sh, build.py, check.py
docs/DEVELOPMENT.md    how to set up, test, release, and what to watch out for
```

## Credits

Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC
(https://github.com/bryanthaboi/gen1recomp).

The stories and places in Polished Refresh follow
[Polished Crystal](https://github.com/Rangi42/polishedcrystal) by Rangi42 and contributors. Other ideas in these
mods come from it too. This is not an official part of that project.

Silver Comfort does the work of a few mods by others, with code of its own:
[Running Shoes](https://github.com/MadeinTaly/gen1recomp-running-shoes) by MadeinTaly,
[TM/HM Move Names](https://github.com/Tonedawg1/gen1recomp-tm-hm-names) by Tonedawg1 and
[Free Evolution Shop Gen 2](https://github.com/FAFF0x/gen2recomp) by FAFF0x. Thanks for the ideas.

[pret/pokegold](https://github.com/pret/pokegold) helped to understand the game.

Pokémon is a trademark of Nintendo, Creatures Inc. and GAME FREAK inc. This is an unofficial fan
project and is not connected to them.
