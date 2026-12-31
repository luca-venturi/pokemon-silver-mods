# Polished Refresh

New places and new stories for **Pokémon Silver** in Gen1Recomp: the legendary story of Polished
Crystal, and the last of Team Rocket. Version 1.0.0.

**Credit.** The legendary story, meaning who appears, where, when and in what order, comes from
[Polished Crystal](https://github.com/Rangi42/polishedcrystal) by Rangi42 and contributors. The dialogue,
the maps and the Team Rocket story are our own. No files of Polished Crystal are in this mod, and it is
not an official part of that project.

There are no new Pokémon. The Pokédex stays at 251.

## Install

1. Export a backup of your save.
2. Turn off or delete **New Places & Rocket Story** and **Legendary Lairs & 10% Encounters**. This mod
   replaces both and does not start while one of them is on.
3. Import the zip as a mod for Silver, without unpacking it, and start the game again.

Your save goes on where it was, also in the middle of either story. What you caught stays caught, and a
legendary that got away keeps roaming.

The 10% minimum for ordinary wild Pokémon from Legendary Lairs is not in here. It is part of Silver 251.

## The legendaries

| Pokémon | Level | Place | You need | If it gets away, it roams |
| --- | --- | --- | --- | --- |
| Raikou, Entei, Suicune | 40 | Tin Tower, ground floor | the Radio Tower freed (Clear Bell) | Routes 38-39, 36-37, 42-43 |
| Ho-Oh | 75 | Tin Tower, roof | all three beasts caught, the Elite Four beaten | Tin Tower, 2F to 9F |
| Articuno | 65 | Seafoam Islands (door on Route 20) | Surf | Seafoam Islands, Ice Path |
| Zapdos | 65 | roof of Rock Tunnel (stairs in 1F) | | Rock Tunnel 2F, Routes 9 and 10 |
| Moltres | 65 | volcano on Cinnabar Island | | the volcano, Burned Tower |
| Lugia | 75 | Whirl Islands, below the waterfall | the Silver Wing | Whirl Islands, Route 41 |
| Mewtwo | 80 | Cerulean Cave, northwest of the city | Surf | Cerulean Cave, Mt. Silver, Route 28 |
| Mew | 30 | Faraway Island | the Old Sea Map | Faraway Island, Routes 6 and 11 |
| Celebi | 30 | shrine in Ilex Forest | the GS Ball | Ilex Forest |

If you run, faint it or lose, it roams its area as 5% of the encounters until you catch it. It does not flee.

- **Lawrence** collects legends. You meet him in Vermilion City and on Route 10. With all three birds caught
  he challenges you: take the Seagallop Ferry in the south of Vermilion City to Shamouti Island and go
  through the forest to the shrine ruins. Beat him for the Silver Wing.
- **Eusine and the sages** come to the Tin Tower once you have met the beasts. A sage gives you the Rainbow
  Wing and the stairs to the roof open.
- **The Old Sea Map** lies in the basement of the Pokémon Mansion on Cinnabar. Show it to the ferry's sailor.
- **The GS Ball** comes from the Wonder Trade desk in Goldenrod's Pokémon Center, after the Elite Four. Bring
  it to Kurt, come back the next day, follow him outside and go to the shrine.
- **Celebi's journey**: stand at the shrine with Celebi in your party. Two hard battles wait in the past.

## Team Rocket's last plan

Viridian Forest is back between Viridian and Pewter, with two gatehouses on Route 2. After you beat Blue,
Team Rocket hides there. What they stole leads to a dig under Cinnabar Island and an old lab. The rewards are a
Max Revive from the ranger and a Master Ball from Blaine.

## Switches

In the mod's options:

| Switch | Off means |
| --- | --- |
| ROCKET STORY | Team Rocket and Blaine stay away. The forest stays open. Your progress is kept. |
| LEGENDS (RESTART) | Silver's own Lugia, Ho-Oh and roaming beasts are back. Works after a restart. The new places stay, but nobody is in them. |

## Works with

- **Silver 251**: it sets the odds of ordinary Pokémon, this mod those of the legendaries.
- **New Game Plus**: a new run starts both stories again.
- **Sapphire Look 1.9 or newer** and **Tougher Trainers**. Sapphire Look 1.8 already contains the Rocket story, so
  this mod does not start beside it.
- **Gmarc's Gen 2 Celebi Through Time**: while it is on, Celebi's part here waits. Turn it off for ours.

Not tested on a real iPhone, or beside encounter mods made by other people.

## Before you remove it

Leave the new places, save outside of them, and then remove the mod. A cartridge save (.sav) can only be
exported outside of them, too. The Clear Bell, Orange Ticket, Old Sea Map and GS Ball are remembered by the mod
and are not shown in the bag; the two wings are real items.

## For developers

| File | What it does |
| --- | --- |
| `src/main.lua` | roaming, what the mod remembers, taking over old saves, place names, load order |
| `src/rocket.lua` | the forest, the dig, the lab and the Rocket story |
| `src/places.lua` | the legendaries' maps, doors in Silver's maps, changed gifts, wild lists |
| `src/legends.lua` | the scenes of the legendary story |
| `src/stage.lua` | scene helpers: people, walking, texts, battles, triggers |
| `src/land.lua` | the ground of the maps, written by `tools/places.py` |

`tools/places.py` needs a checkout of [pret/pokegold](https://github.com/pret/pokegold) (`POKEGOLD=...`) to know
which blocks can be walked on. It prints each door as reached or UNREACHED. In Cerulean Cave 1F two doors are
UNREACHED on purpose: the way leads over 2F.

Never renumber or rename these, because saves hold them:

- Event flags 1960 to 1998 (Rocket story) and 1940 (always set; hides Silver's own Lugia, Ho-Oh and a sage).
- Landmarks 120 to 126, map numbers 201 to 206 and 221 to 243, map ids, trainer numbers from 201 and 221.
- Save data under `polished_refresh`: `story_*` and `roams_<SPECIES>`. The first time it meets a save it copies the
  same keys from `silver_legends_10` and sets `carried`.

For other mods: `mod.find("polished_refresh").exports.roamer(mapId)` returns the legendary roaming a map and its share
(0.05), or nil. The hooks `encounter.roll` and `encounter.table` have priority 10000.

Tests are in `tests/`; the first line of each says what it needs. Traps:

- `carry_old` and `carry_new` need the same save folder without clearing `saves/` in between: run the second with `KEEP=1`.
- In `legends` with REAL=1 the test can lose to Lawrence. Then "silver wing", "lugia" and "FARAWAY_LAWRENCE" fail
  together. Run it again.
- `destWarp` must be a number when a map is registered, so doors to other mods' maps are filled in at `game.ready`.
- Doors in Silver's maps are made at `game.ready` with priority -10000, after other mods changed those maps.
