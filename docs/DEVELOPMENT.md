# Working on the mods

## Set up once

On Linux (on Debian or Ubuntu: `apt install git python3 python3-pil python3-numpy perl love luajit xvfb`):

```sh
scripts/setup.sh "/path/to/your/Pokemon - Silver Version.gbc"
```

This downloads the engine (Gen1Recomp 0.4.18) and Modern UI Suite 0.1.44 into `.engine/`, which git
ignores, and imports your own ROM into a separate save folder called `silvermods`. The engine checks
that the ROM is the known English one. If `apt` ends with an error about a man page of `love`, ignore it.

## Test

```sh
scripts/test.sh none                         # start the game without mods, to check the set-up
scripts/test.sh none silver-comfort suite    # start it with one of our mods and Modern UI Suite
scripts/test.sh silver-comfort/<test>        # play mods/silver-comfort/tests/<test>.lua
scripts/test.sh none /path/to/mod            # with an unpacked mod that is not in this repository
```

The pictures a test takes and its full log are in `.engine/shots/<mod>-<test>/`. Look at the pictures:
most tests cannot tell whether something looks right. `suite` stands for Modern UI Suite. To run several
tests at once, copy the save folder (`~/.local/share/love/silvermods`) and give each run its own `IDENTITY`.

A test is a Lua file that returns `function(game)`. `tests.drivers.util` from the engine has `wait`,
`tap`, `hold` and `shot`. End with `love.event.quit(0)`. The shortest example is
[`scripts/start.lua`](../scripts/start.lua).

## Release a version

1. Put the mod in `mods/<mod>/src/`, with its tests in `tests/` and any drawing or map scripts in `tools/`.
   If a mod has `tools/`, change the script and run it again instead of changing its result.
2. Raise `version` in `src/manifest.json`.
3. Write the mod's `README.md`: version and download link, install, every feature and its switch, what it works
   with, what to do before removing it, and for developers the files, tests and traps.
4. Run the mod's tests, then `scripts/test.sh none` with all the mods that are out, with and without `suite`.
5. `scripts/build.py <mod>` writes `dist/<mod>.zip`, with the README inside, in place of the older one.
   The file name has no version, so links stay the same. The version is in the manifest and the README.
6. Update the table and the list in the main `README.md`.
7. `scripts/check.py`, then commit and push. Older versions stay in git's history.

## Replacing the earlier single mods

The four mods take over from smaller ones, and people's saves hold what those stored. Keep reading it:

| Stored by | Where | What |
| --- | --- | --- |
| New Places | event flags 1960 to 1998, landmarks 120 and 121, trainer numbers from 201 | progress. Never renumber |
| Polished Refresh | the same and more: event flags 2100 to 2189, landmarks up to 143, trainer classes 201 to 209, map numbers up to 136, in-game trades 40 to 42. Its readme has the full list | progress. Never renumber |
| Legendary Lairs (`silver_legends_10`) | the mod's own save data: `roams_<SPECIES>`, `event_<SPECIES>_<what>`, `beatRed` | which legendary roams, story progress |
| Tougher Trainers | `save.silverTougherTrainers.level` | `off`, `hard` or `expert`. None counts as `hard` |
| New Game Plus | `save.newGamePlus = { run = n }` | which run this is |
| Wait | `save.rtc.silverWait` | the weekday follows the game's midnight |
| Reusable TMs | `silverTmMovesHistory` on each Pokémon | the moves it has known, for REMEMBER |
| Pokédex memory | `save.sapphireDex`, `save.sapphireShinyDex` | the Pokémon last looked at |
| Notepad | `save.comfortNotes` | the notes written so far, and which were opened |
| Rematches | `save.sapphireLeaders` | round, leaders beaten, League and Red level |

What a mod stores with `mod.save` is kept in `save.modData` under that mod's **id**. A mod with a new id does not
see it, so it has to copy the old mod's part over once. The cartridge leaves event flags 1932 to 2047 unused.
Once a mod is out, never change its id: saves and settings go by it.

## Never commit

This repository is meant to be public. `scripts/check.py` looks for most of this, but not for all of it:

- ROMs, saves, and anything the engine or a tool extracted from a game: tiles, sprites, maps, palettes
- Screenshots that show Nintendo's graphics, such as Pokémon, trainers or Silver's maps
- Anything from the Sapphire Look mod: its zip, source, tools, tests or pictures
- Files from other people's mods or from Polished Crystal, which has no licence. Polished Refresh retells its
  stories and credits it in its README, but its code, maps, graphics and written dialogue are not copied
- Names, e-mail addresses, save files of real players

## Load order

The engine loads mods from the lowest `priority` in the manifest to the highest, and by id when they are equal.
When two mods change the same thing, the later one usually wins. A mod that changes evolution or encounter lists
has to load late, because other mods replace those lists whole. `trainer.party` hooks run the other way round:
a hook with a lower priority runs inside those with a higher one.

## What to watch out for in Gen1Recomp 0.4.18

- `mod:load` does not exist. Load a second Lua file with `load(mod:read(name))`.
- Mods run in a sandbox. `io` and `love.filesystem` for real files are blocked. A file the player owns comes in
  through `optional_imports` in the manifest and `mod.imports:read(id, offset, length)`.
- A species' evolution list from a later mod replaces an earlier one whole. So do encounter lists.
- `save.engineFlags` goes by number. Use `EngineFlags.id(name)`; a name as key is silently ignored.
- A cartridge .sav cannot be exported while a box holds more than 20 Pokémon, a bag pocket has more kinds than the
  cartridge allows, or the player stands on a map a mod added.
- The weekday and once-a-day events change at the device's midnight, not the game's. WAIT has to correct the weekday.
- An Unown caught with a full party is not added to the letter list when a mod takes over full-party catches.
- Silver's tiles have 4 colors each. The `trueColor` flag works only in the Gen 1 games.
- Changing the window size in a test turns Silver's map black. It is not a bug in a mod.
- The engine's own example mods report "skipped" or "failed" in every log. That is normal.
- ROM patches (.ips, .bps) do not reach Gen1Recomp mode, which starts from a known original ROM.
- `FieldMoves.hasBadge` does not see Kanto badges. They are in `save.player.kantoBadges`.
- People hidden by a flag while you stand on the map vanish only after `world:loadObjectMasks()`, then `rebuildPeople`.
- A map can only grow to the right or down without moving its warps and people.
- `World:askYesNo` attaches to a held text box: call `vm:showRaw(text, true)` before yielding `yesorno`, or the text shows twice.
- A scripted battle yields nil when the player loses: set `vm.aborted = true` and return "end".
- Gyms have no phone signal, so a call queued there rings only outside.
- A plain NEW GAME takes over the old file's id, and SAVE without a file list writes over the active file.
- Silver's font has no "+", and "◀" draws as garbage on the Fly map and in the Pokégear.
