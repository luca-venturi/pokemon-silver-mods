-- What New Game Plus says and does once the new run is under way.
return function(kit)
  local mod = kit.mod
  local HallOfFame = require("src.core.gen2.HallOfFame")
  local World = require("src.world.gen2.World")
  local Carry = kit.Carry

  local WAITING = "Your old POKéMON are waiting in BILL's PC!"
  local HELLO = {
    young = "Your old POKéMON are in BILL's PC.\fThey are young again, and all of them listen to you.",
    -- runs started with version 1.0
    pc = "Your old POKéMON are in BILL's PC.\fThe strong ones only listen to you once you have the BADGES.",
    later = "Your old POKéMON will come back when you beat the LEAGUE.",
  }

  local LEFT = "\fThe legendary ones stayed in your old file."

  -- Said as soon as the player can walk; the mons that wait come back once the
  -- League has been beaten.
  local stepBody = World.stepBody
  function World:stepBody(...)
    local save = mod.game and mod.game.save
    local run = save and save.newGamePlus
    if type(run) == "table" and run.unsigned then
      Carry.sign(save, require("src.core.gen2.Boxes"))
      run.unsigned = nil
    end
    if type(run) == "table" and (run.say or run.waiting) then
      if run.waiting and HallOfFame.hasEntered(save) then
        Carry.store(save, run.waiting, require("src.core.gen2.Boxes"))
        run.waiting, run.say = nil, "back"
      end
      local text = run.say and (run.say == "back" and WAITING or HELLO[run.say])
      if run.say and not text then run.say = nil end
      if text and run.left and run.say ~= "back" then text = text .. LEFT end
      if text and self.player and not self.player.moving and not self.queuedScript and not self.fade
          and not self:busy() and not mod.game.stack:top()
          and mod.world:queueScript({ { "text", text } }) then
        run.say = nil
      end
    end
    return stepBody(self, ...)
  end

  -- A Pokedex that came along says "caught" for what this run has yet to catch.
  -- Mods that put a one-time Pokemon back until it is caught can ask here.
  mod.events:on("pokemon.caught", function(event)
    local save = mod.game and mod.game.save
    local run = save and save.newGamePlus
    local mon = event and event.pokemon or event and event.mon
    local species = event and event.species or type(mon) == "table" and mon.species
    if species and type(run) == "table" and type(run.kept) == "table" then run.kept[species] = nil end
  end)
  function mod.exports.caughtThisRun(save, species)
    local dex, run = save and save.pokedex, save and save.newGamePlus
    if not (dex and dex.caught and dex.caught[species]) then return false end
    return not (type(run) == "table" and type(run.kept) == "table" and run.kept[species])
  end

  -- For Silver Comfort's notepad: what is open right now.
  function mod.exports.notes(save)
    local list = kit.Rematch.notes(save)
    local run = type(save) == "table" and save.newGamePlus
    if type(run) == "table" and run.waiting and not run.say then
      list[#list + 1] = { id = "challenge_waiting", title = "OLD TEAM", group = "STORY",
        text = "Your old team will be in BILL's PC once you beat the LEAGUE." }
    end
    return list
  end

  -- For other mods: how often the story was started again in this save.
  function mod.exports.run(save)
    local run = type(save) == "table" and save.newGamePlus
    return type(run) == "table" and tonumber(run.run) or 0
  end
end
