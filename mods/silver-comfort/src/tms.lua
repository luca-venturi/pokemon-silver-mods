-- TMs and moves:
--   1. Teaching a TM no longer uses it up.
--   2. The party menu's MOVE row becomes MOVES: REMEMBER, FORGET, REORDER.
--   3. Every TM can be bought. TM09 has no source at all in Silver.

return function(kit)
  local mod = kit.mod
  local Game2 = require("src.core.Game2")
  local Battle = require("src.battle.gen2.Battle")
  local Breeding = require("src.core.gen2.Breeding")
  local MoveDeleter = require("src.ui.gen2.MoveDeleter")
  local ListMenu = require("src.ui.ListMenu")
  local Menu = require("src.ui.Menu")
  local Screens = require("src.ui.Screens")
  local TextBox = require("src.render.TextBox")

  ----------------------------------------------------------------
  -- 1. Reusable TMs
  ----------------------------------------------------------------
  local consumeItem = Game2.consumeItem
  function Game2:consumeItem(itemId, ...)
    if kit.on("tms") and type(itemId) == "string" and itemId:sub(1, 3) == "TM_" then return end
    return consumeItem(self, itemId, ...)
  end

  ----------------------------------------------------------------
  -- 2a. Each Pokemon's move history
  --
  -- Kept on the Pokemon itself as a plain list of move ids, so it follows it
  -- through saving, the PC, the Day Care and evolution.
  ----------------------------------------------------------------
  local HISTORY = "silverTmMovesHistory"

  local function record(mon, moveId)
    if type(mon) ~= "table" or type(moveId) ~= "string" then return end
    local history = mon[HISTORY]
    if type(history) ~= "table" then
      history = {}
      mon[HISTORY] = history
    end
    for _, id in ipairs(history) do
      if id == moveId then return end
    end
    history[#history + 1] = moveId
  end

  local function recordMoves(mon)
    if type(mon) ~= "table" or mon.isEgg then return end
    for _, move in ipairs(mon.moves or {}) do record(mon, move.id) end
  end

  mod.events:on("pokemon.move_learned", function(ev)
    if not ev then return end
    recordMoves(ev.mon)
    record(ev.mon, ev.moveId)
  end)

  -- The places that overwrite or remove a move, noted just before they do.
  local newDeleter = MoveDeleter.new
  function MoveDeleter.new(game, opts)
    recordMoves(opts and opts.mon)
    return newDeleter(game, opts)
  end

  local resolveForget = Battle.resolveForget
  function Battle:resolveForget(index, ...)
    recordMoves(self.party and self.party[index])
    return resolveForget(self, index, ...)
  end

  local deposit = Breeding.deposit
  function Breeding.deposit(data, save, which, partyIndex, ...)
    recordMoves(save and save.party and save.party[partyIndex])
    return deposit(data, save, which, partyIndex, ...)
  end

  ----------------------------------------------------------------
  -- 2b. What a Pokemon can remember: level-up moves up to its level, its
  -- earlier forms' included, then anything else in its history.
  ----------------------------------------------------------------
  local function rememberable(data, mon)
    local out, skip = {}, {}
    for _, move in ipairs(mon.moves or {}) do skip[move.id] = true end

    local function add(id, right)
      local def = data.moves[id]
      if type(def) ~= "table" or skip[id] then return end
      skip[id] = true
      out[#out + 1] = { id = id, label = def.name or id, right = right }
    end

    local level = mon.level or 1
    local rows, seen = {}, {}
    local function visit(species)
      local def = data.pokemon[species]
      if seen[species] or type(def) ~= "table" then return end
      seen[species] = true
      for _, row in ipairs(def.levelMoves or {}) do
        if row.level <= level then
          rows[#rows + 1] = { id = row.move, level = row.level, order = #rows }
        end
      end
      for id, other in pairs(data.pokemon) do
        for _, evo in ipairs(type(other) == "table" and other.evolutions or {}) do
          if evo.into == species then visit(id) end
        end
      end
    end
    visit(mon.species)
    table.sort(rows, function(a, b)
      if a.level ~= b.level then return a.level < b.level end
      return a.order < b.order
    end)
    for _, row in ipairs(rows) do add(row.id, "L" .. row.level) end
    for _, id in ipairs(mon[HISTORY] or {}) do add(id, nil) end
    return out
  end

  ----------------------------------------------------------------
  -- 2c. The menu
  ----------------------------------------------------------------
  local function moveName(game, id)
    local def = game.data.moves[id]
    return def and def.name or id
  end

  local function monName(mon)
    return mon.nickname or mon.name or mon.species
  end

  local function openRemember(game, mon)
    if #rememberable(game.data, mon) == 0 then
      return game:say("There are no moves\nto remember.")
    end
    local list
    local function refresh()
      local items = rememberable(game.data, mon)
      items[#items + 1] = { label = "CANCEL", cancel = true }
      list.items = items
      list.index = math.min(list.index, #items)
    end
    list = ListMenu.new(game, "REMEMBER", {}, {
      onChoose = function(item)
        if item.cancel then return game.stack:pop() end
        game:learnMoveOn(mon, item.id, refresh)
      end,
    })
    refresh()
    game.stack:push(list)
  end

  local function openForget(game, mon)
    if #(mon.moves or {}) <= 1 then
      return game:say(monName(mon) .. "\nknows just one\vmove.")
    end
    Screens.push(game, "Gen2MoveDeleter", {
      mon = mon,
      moves = game.data.moves,
      onCancel = function() game.stack:pop() end,
      onChoose = function(slot)
        game.stack:pop()
        local move = mon.moves[slot]
        local name = moveName(game, move.id)
        game.stack:push(TextBox.new(game, "Forget\n" .. name .. "?", nil, {
          choice = function(yes)
            if not yes then return end
            table.remove(mon.moves, slot)
            game:say(monName(mon) .. " forgot\n" .. name .. ".")
          end,
        }))
      end,
    })
  end

  local function openMoves(game, mon)
    local party = game.stack:top()
    local items = {
      { label = "REMEMBER", onSelect = function() openRemember(game, mon) end },
      { label = "FORGET", onSelect = function() openForget(game, mon) end },
    }
    if party and party.openMoveManager then
      items[#items + 1] = { label = "REORDER", onSelect = function()
        party:openMoveManager(party.index, mon)
      end }
    end
    items[#items + 1] = { label = "CANCEL" }
    game.stack:push(Menu.new(game, items, { tx = 7, ty = 7, tw = 13 }))
  end

  -- MOVE is replaced rather than joined by a new row: a Pokemon with four
  -- field moves already fills the menu to the top of the screen.
  mod.hooks:wrap("ui.party.submenu", function(nextFn, game, items, mon, ctx)
    items = nextFn(game, items, mon, ctx)
    if type(items) ~= "table" or not mon or mon.isEgg
        or (ctx and ctx.battle) then
      return items
    end
    recordMoves(mon)
    if not kit.on("moves") then return items end
    for index, row in ipairs(items) do
      if row.id == "MOVE" then
        items[index] = { id = "MOVES", label = "MOVES",
          onSelect = function(chosen, g) openMoves(g or game, chosen or mon) end }
      end
    end
    return items
  end)

  ----------------------------------------------------------------
  -- 3. Every TM on sale
  ----------------------------------------------------------------
  -- The shelves are filled when the game starts, so this switch needs a restart.
  if not kit.on("tm_sale") then return end
  local tms = {}
  for id, item in mod.content.items:each() do
    if type(id) == "string" and id:sub(1, 3) == "TM_" and item.teaches then
      tms[#tms + 1] = { id = id, number = tonumber(item.tmNumber) or 0 }
    end
  end
  table.sort(tms, function(a, b)
    if a.number ~= b.number then return a.number < b.number end
    return a.id < b.id
  end)

  local function addToMart(martId, ids)
    local stock, stocked = {}, {}
    for _, id in ipairs(mod.content.marts:get(martId) or {}) do
      stock[#stock + 1] = id
      stocked[id] = true
    end
    for _, id in ipairs(ids) do
      if not stocked[id] then stock[#stock + 1] = id end
    end
    mod.content.marts:patch(martId, stock)
  end

  -- Goldenrod Dept. Store 5F has one stock list per stage of the story.
  for martId = 9, 12 do addToMart(tostring(martId), { "TM_PSYCH_UP" }) end

  -- Celadon Dept. Store 3F, the TM counter.
  local all = {}
  for index, tm in ipairs(tms) do all[index] = tm.id end
  addToMart("25", all)
end
