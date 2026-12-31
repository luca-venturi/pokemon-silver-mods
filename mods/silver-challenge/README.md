# Silver Challenge

For when Pokémon Silver gets too easy: stronger trainers, rematches and New Game Plus. Version 1.2.2.

**Download:** [silver-challenge.zip](../../dist/silver-challenge.zip). Do not unpack it. Import it as
a mod for Silver and start the game again.

It joins the earlier mods Tougher Trainers and New Game Plus with the rematches of Sapphire Look. Saves made with
them go on as they were.

## What it does

Each part has its own switch in the mod's settings. All are on at first; what you had switched off in one of the
earlier mods starts switched off.

| Setting | What it does |
| --- | --- |
| DIFFICULTY | NORMAL, HARD or EXPERT for each save file |
| WILD LEVELS TOO | Wild Pokémon follow the difficulty |
| REMATCHES | Gym Leaders, the rival, the League and Red come back stronger |
| NEW GAME PLUS | The line on the title menu |

### Difficulty

Open START, OPTION, DIFFICULTY (the top line) and press left or right. Then save the game to keep it. A save without
a choice starts on HARD.

- **NORMAL:** the game as it is.
- **HARD:** early Johto is 1 or 2 levels higher, from Route 42 on about 9, Kanto about 20. Champion Lance has level 60
  (was 50), Blue 70 (58), Red 90 (81). Gym Leaders bring 3 to 6 Pokémon with better moves, and ordinary trainers choose
  their moves as well as Gym Leaders do.
- **EXPERT:** another 10% higher, with fully trained teams and more held items.

Legendaries and headbutt trees keep their levels. There are no new Pokémon, natures, abilities or battle rules.

### Rematches

After you beat the League, there are two rounds:

1. The 16 Gym Leaders phone for a rematch one after another, in the order of their badges (level 70, then 90).
2. When all have lost, your rival comes for a battle (75, then 95) and the League goes up (80, then 100). With Polished
   Refresh 1.1 or later, Lyra comes right after your rival, at the same levels. The League does not wait for her, and a
   save that is already past the rival meets her too.
3. When you beat the raised League, a stronger Red is back on Mt. Silver (90, then 100).

After both rounds any leader accepts a rematch at any time. The difficulty does not change these teams.

### New Game Plus

Once a save has beaten the League, NEW GAME PLUS is on the title menu. The story starts again in a save file of its
own. **Your old file is not changed.**

| Line | Choices |
| --- | --- |
| POKéMON | LV 8: all but the legends wait in Bill's PC, young again. LATER: they come at full strength when you beat the League again. NONE. |
| MONEY | KEEP (money, Mom's savings, coins) or NEW |
| ITEMS | KEEP (items, balls, TMs) or NEW. Key items and HMs are always found again. |
| POKéDEX | KEEP or NEW |
| TRAINERS | the difficulty of the new file |

- **Who stays behind:** Articuno, Zapdos, Moltres, Raikou, Entei, Suicune, Mewtwo, Mew, Lugia, Ho-Oh, Celebi and the red
  Gyarados from the Lake of Rage. They stay in the old file, and their stories can be played again. The items they held
  come along, in the item storage of your PC.
- **Pokédex:** kept as it was, with those set back to "seen". Gyarados stays "caught" if another one comes along.
- **Young again (LV 8):** your old Pokémon start over at level 8 in the first stage of their family, so Pikachu becomes
  Pichu and Espeon becomes Eevee. One below level 8 keeps its level. Nickname, gender, shininess, individual values, held
  item and an Unown's letter stay. Moves are those the first stage knows at that level, and training and friendship start
  over. They count as your own, so they always obey.
- **At full strength (LATER):** these count as somebody else's, as after a trade. Without the right badge, strong ones may
  ignore you.

### Good to know

- The game does not note where a Pokémon was caught. The red Gyarados is known by its values, which are always the
  same. About one in eight other shiny Gyarados has the same values and stays behind too.
- A run started with version 1.0 goes on as it was: its Pokémon keep their level and need the badges (level 10 without
  one, 30 with the Hive Badge, 50 with the Fog Badge, 70 with the Storm Badge, any with the Rising Badge).
- The Pokédex remembers Unown letters, so the scientist at the Ruins of Alph may turn up earlier in a new run.

## With other mods

- **Remove** Tougher Trainers and New Game Plus once this one is in. Leaving them on does no harm: nothing happens
  twice.
- **Sapphire Look** 1.2 to 2.1 runs the rematches itself, and this mod's stay asleep beside it. From 2.2 on they are
  done here. Progress is the same either way.
- **Polished Refresh:** its stories start again in a new run. Its trainers follow the difficulty like all others; Routes
  47 and 48 and Yellow Forest count as early Johto until you have beaten the League, and
  Goldenrod Harbor, Magnet Tunnel, Cherrygrove Bay, Rugged Road and Snowtop Mountain always do.
- **Silver 251:** use 1.0.1 or later with New Game Plus, or a Snorlax or Sudowoodo that got away does not come back in a
  new run with a kept Pokédex.
- **Silver Comfort:** its SAVE FILES list switches between the runs. Without such a list, the title menu has OTHER FILE.

**Removing Silver Challenge** is safe, with one exception: Pokémon that wait with LATER only come back while it is on.
Get them first by beating the League.

## For developers

| File | What is in it |
| --- | --- |
| `src/difficulty.lua` | levels, teams, trainer AI, wild levels, the OPTION line |
| `src/teams.lua` | teams of Gym Leaders, the League, Blue and Red on HARD |
| `src/rematch.lua` | the rematches |
| `src/screen.lua` | the title menu and the choices |
| `src/carry.lua` | what a new run takes from the old save |
| `src/files.lua` | the new run's own save file |
| `src/again.lua` | messages and what happens later in a new run |
| `tests/difficulty.lua` | every trainer team on every level, wild levels, the menu, save and reload |
| `tests/rematches.lua` | a leader, then both rounds with rival, League and Red |
| `tests/lyra.lua` | Lyra after the rival, once per round, a loss, and a save already past the rival |
| `tests/lyra-stand-in/` | a small mod that takes the place of Polished Refresh for that test |
| `tests/notes.lua` | the notes for the notepad: when they come and go, their length and letters |
| `tests/new_game_plus.lua` | a whole new run and a third one, save files, obedience |
| `tests/young.lua` | all 240 that come along, one by one, and a run started with 1.0 |
| `tests/switches.lua` | everything off, and choices taken over from earlier mods |

`switches` expects choices that are already stored in the engine's options, under `modOptions`: every key of
`silver_challenge` as false with `CASE=off`, or `silver_tougher_trainers.enabled` and `.wild` and
`silver_sapphire_look.rematches` as false with `CASE=was`. In a fresh folder it fails with "Lance 80".

The tests are drivers for the engine's `tools/run_driver.sh` and need your own copy of the game.

- Id `silver_challenge`, priority 2650. It lists no optional dependencies on purpose: Sapphire Look lists this mod, and
  the older mods list Sapphire Look, so listing either would make a loop. It looks for them while the game runs.
- In the save: `silverTougherTrainers.level`, `sapphireLeaders` and `newGamePlus`. The names come from the earlier mods.
  Renaming them loses progress.
- A landmark after the cartridge's counts as Kanto for the difficulty, unless `difficulty.lua` lists it or Polished Refresh
  names it: `exports.difficultyPlaces = { [landmark] = "early" }`, with "early", "late", "kanto", "silver" or "ship".
- Lyra comes from `mod.find("polished_refresh").exports.lyra`: `sprite`, `class`, `member`, and optionally `ready(save)`,
  `winText` and `starter(save)`. It is read while the game runs. `sapphireLeaders.lyra` is the League level she last
  lost at; she is due while it is lower than `league`.
- `exports.notes(save)` lists what is open right now, as `{ id, title, text, group }`, for the notepad of Silver Comfort
  1.2: a leader's call, the League, Red, a rival or Lyra who won, Pokémon that wait with LATER. Red is noted from version
  1.2 on, because earlier ones did not mark that Red was beaten.
- `newGamePlus.kept[SPECIES]` is true for what the Pokédex brought along and this run has not caught yet. A mod that puts
  a one-time Pokémon back "until caught" has to look at it, or call `exports.caughtThisRun(save, species)`.
- `newGamePlus.unsigned` is true until the young ones get the player's name, which is not known when the run begins.
- `tests/young.lua` reads `src/carry.lua` itself: set `MOD_SRC` to the full path of `src/`.
- Other exports: `levels`, `get(save)`, `set(save, id)` for the difficulty, `run(save)` for the number of the run, and
  `Rematch`. A mod that sets `exports.rematches = "silver_challenge"` tells this one that it leaves the rematches to it.
- The title menu is wrapped at priority -3100, after file lists that replace the menu's `choose`.
- The level steps follow those of Polished Crystal. Teams and code were written for this mod; nothing is copied.
