# Pokémon Silver mods

Four mods for **Pokémon Silver** (English) in **Gen1Recomp**, the engine behind the Gen1Recomp mode of
the Phosphor app on iPhone and iPad. They are made and tested with Gen1Recomp 0.4.18.

They need your own copy of the game. There are no ROMs, no save files and no graphics taken from a
Nintendo game in this repository.

| Mod | In short | Status |
| --- | --- | --- |
| [Silver Comfort](mods/silver-comfort) | Small things that make playing easier. | Being made |
| [Silver 251](mods/silver-251) | All 251 Pokémon in one game, without trading. | [Download 1.0.0](dist/silver-251-v1.0.0.zip) |
| [Polished Refresh](mods/polished-refresh) | New places and stories. | Being made |
| [Silver Challenge](mods/silver-challenge) | For when the game gets too easy. | Being made |

**Silver 251 is out.** The other three are still being made, so their lists below say what is planned.

### [Silver Comfort](mods/silver-comfort)

Small things that make playing easier.

- Running
- Fly between Johto and Kanto from the same map
- WAIT in the START menu, to move the game's clock forward
- TMs that are never used up, and a menu to forget and relearn moves
- Move names next to TMs and HMs
- A shop with evolution items
- A bag without limits
- Several save files
- A Pokédex that remembers where you were
- Shared experience

### [Silver 251](mods/silver-251)

All 251 Pokémon in one game, without trading. Each part has its own switch.

- Every ordinary Pokémon that Silver lacks lives somewhere in the wild
- Every ordinary wild Pokémon appears at least 10% of the time where it lives
- Pokémon that evolved by trading evolve at level 36, or with a stone
- Snorlax and Sudowoodo come back until you have caught them

The 11 legendaries come with Polished Refresh. Until that is out, [the mod's page](mods/silver-251) says which
other mods to keep for them.

### [Polished Refresh](mods/polished-refresh)

New places and stories.

- Viridian Forest, a volcano on Cinnabar Island and an old lab
- A Team Rocket story after you beat Blue
- A place and a story for the legendary Pokémon, Celebi included
- A legendary that gets away roams until you catch it

The story of the legendary Pokémon is taken from [Polished Crystal](https://github.com/Rangi42/polishedcrystal)
by Rangi42 and contributors. Polished Refresh is a separate fan mod. It is not an official part of that
project, and its authors have not reviewed or endorsed it.

### [Silver Challenge](mods/silver-challenge)

For when the game gets too easy.

- A difficulty for each save file: normal, hard or expert
- Rematches with the Gym Leaders, the rival, the League and Red, stronger each round
- New Game Plus: start again and choose what comes along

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

The legendary story in Polished Refresh is taken from
[Polished Crystal](https://github.com/Rangi42/polishedcrystal) by Rangi42 and contributors. Other ideas in these
mods come from it too. This is not an official part of that project.

[pret/pokegold](https://github.com/pret/pokegold) helped to understand the game.

Pokémon is a trademark of Nintendo, Creatures Inc. and GAME FREAK inc. This is an unofficial fan
project and is not connected to them.
