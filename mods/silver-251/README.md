# Silver 251

All 251 Pokémon in one game of Pokémon Silver, without trading. Version 1.0.1.

**Download:** [silver-251-v1.0.1.zip](../../dist/silver-251-v1.0.1.zip). Do not unpack it. Import it as a mod
for Silver and start the game again.

The 11 legendaries (Articuno, Zapdos, Moltres, Mewtwo, Mew, Raikou, Entei, Suicune, Lugia, Ho-Oh, Celebi)
belong to the mod Polished Refresh. With both mods on, all 251 can be caught, evolved, bred or received.

## What it does

Each part has its own switch in the mod's settings. All are on at first.

| Setting | What it does |
| --- | --- |
| ALL 251 IN THE WILD | Adds the ordinary Pokémon that Silver lacks. The Pokémon of the original game stay where they are. |
| 10% MINIMUM | An ordinary Pokémon makes up at least 10% of the encounters wherever it can appear: grass, caves, surfing, fishing, Headbutt, Rock Smash and the Bug-Catching Contest. Common ones give up the difference. |
| TRADE EVOS AT LV 36 | Pokémon that evolved by trading evolve at level 36, without an item. An Everstone stops it. |
| TRADE EVOS BY STONE | The same Pokémon also evolve with a stone, at any level. |
| SNORLAX COMES BACK | Snorlax and Sudowoodo return to their places if they got away or were knocked out, until you have caught one (in New Game Plus: in this run). |

### Where the added Pokémon live

| Pokémon | Place | Time |
| --- | --- | --- |
| Bulbasaur | Ilex Forest | morning |
| Charmander | Burned Tower B1F | night |
| Squirtle | Union Cave B1F, on foot or surfing | on foot: morning, day |
| Chikorita | Route 31 | morning |
| Cyndaquil | Dark Cave, Violet side | night |
| Totodile | Route 32 | day |
| Caterpie | Route 30 | morning, day |
| Spinarak | Routes 30 and 31 | night |
| Sandshrew | Union Cave 1F | any |
| Growlithe | Route 36 | any |
| Houndour | Route 36 | night |
| Murkrow | Route 38 | night |
| Mankey | Route 42 | any |
| Gligar | Route 45 | any |
| Teddiursa | Route 45 | morning, day |
| Ursaring | Mt. Silver, first room | any |
| Slugma | Burned Tower B1F | day |
| Togepi | Route 30 | any |
| Eevee | Route 34 | any |
| Tyrogue | Mt. Mortar B1F | any |
| Scizor | National Park | any |
| Porygon2 | Route 7 | morning, day |
| Aerodactyl | Ruins of Alph, outside | any |
| Omanyte, Kabuto | Ruins of Alph, surfing | any |
| Corsola | Route 34, surfing | any |
| Remoraid, Mantine | Route 41, surfing | any |

Morning is 4:00 to 9:59, day 10:00 to 17:59 and night 18:00 to 3:59. The Pokédex' AREA page shows these places.

### Trade evolutions

| Pokémon | Becomes | Level | Or stone |
| --- | --- | --- | --- |
| Poliwhirl | Politoed | 36 | Moon Stone |
| Kadabra | Alakazam | 36 | Moon Stone |
| Haunter | Gengar | 36 | Moon Stone |
| Machoke | Machamp | 36 | Sun Stone |
| Graveler | Golem | 36 | Sun Stone |
| Onix | Steelix | 36 | Sun Stone |
| Slowpoke | Slowking | 36 | Water Stone |
| Seadra | Kingdra | 36 | Water Stone |
| Scyther | Scizor | 36 | Leaf Stone |
| Porygon | Porygon2 | 36 | Thunderstone |

For Poliwrath, use a Water Stone. For Slowbro, press B at level 36 and let Slowpoke evolve at 37.

### Good to know

- Lapras is in Union Cave B2F on Fridays only. Pichu, Cleffa, Igglybuff, Smoochum, Elekid and Magby come from
  breeding, as in the original game.
- A Repel hides wild Pokémon that are weaker than the first one in your party, and most of these are.
- Returned, Snorlax blocks the way to Diglett's Cave again until you play the Poké Flute, and Sudowoodo the
  way on Route 36 until you use the SquirtBottle.

## With other mods

- **Remove** "All Pokemon Catchable 251", "Catch 'em All Gen 2" and "Trade Evolutions at Lv 36" once this one is in.
  It does what they did.
- **Gen151** can go as well, once Polished Refresh is in or you have caught both Lugia and Ho-Oh. It is what
  brings those two back after a lost battle.
- **Keep** "Legendary Lairs & 10% Encounters" and a Celebi mod until Polished Refresh is in, or their legendaries
  cannot be found.
- Leaving any of them on does no harm: nothing is applied twice.
- Silver Challenge (or Tougher Trainers) raises wild levels on top of the levels here.

**Removing Silver 251** is safe at any time. It stores nothing in your save, and what you caught stays.

## For developers

| File | What is in it |
| --- | --- |
| `src/places.lua` | who is added, where, when, at what level and share |
| `src/odds.lua` | the encounter hooks, the 10% minimum, fishing, trees and the Contest |
| `src/main.lua` | settings, evolutions, Snorlax and Sudowoodo |
| `tests/all.lua` | rolls every grass and water list, checks every other one, and works out what can be had |
| `tests/play.lua` | encounters and a battle in the world, evolutions, the two that return, the switches |

- Id `silver_251`, priority 2700, so it loads after the mods that replace encounter or evolution lists.
- Added Pokémon sit behind the engine's own 7 grass or 3 water slots. The engine's dice never reach them; the
  hook on `encounter.roll` does, and the Pokédex reads them.
- The hooks on `encounter.roll` and `encounter.table` have priority 10001, just outside the legendaries' 10000.
  A legendary that comes out of the roll is passed on untouched, so its share is its own mod's business.
- Where a legendary roams, `mod.find("polished_refresh").exports.roamer(mapId)` gives its species and share. The
  minimum there is a little higher, so ordinary ones still reach 10% of all encounters.
- `encounter.table` is not told the time of day. It is found by comparing the odds with the three lists.
- Changing a setting works at once. Fishing, tree and Contest odds are changed in the lists themselves, and the
  old values are kept for switching back.
- The odd tree on Route 36 and the twins on Route 37 share one variable sprite. It is switched on every map change.
