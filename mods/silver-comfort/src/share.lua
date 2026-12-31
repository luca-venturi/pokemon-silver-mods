-- Shared experience: whoever fought gets all of it, the rest of the party half.
return function(kit)
  local TOLD = "The rest of the\nparty gained EXP!"

  -- Calls nothing further down, so another mod's sharing can't be paid on top.
  kit.mod.hooks:wrap("battle.exp_award", function(next, ctx)
    local battle = type(ctx) == "table" and ctx.battle
    if not kit.on("exp_share") or type(battle) ~= "table" or not ctx.loser
        or type(battle.giveExperiencePass) ~= "function" then return next(ctx) end
    local def, full, half = battle:speciesDef(ctx.loser), {}, {}
    -- EXP.SHARE still does something: its holder gets all of it too.
    for _, index in ipairs(ctx.recipients or {}) do full[index] = true end
    for _, index in ipairs(ctx.holders or {}) do full[index] = true end
    for index, mon in ipairs(battle.party) do
      if (mon.hp or 0) > 0 and not mon.isEgg then
        if full[index] then battle:giveExperiencePass(ctx.loser, def, { index }, 1, false)
        else half[#half + 1] = index end
      end
    end
    if #half == 0 then return end
    battle:emit({ kind = "message", text = TOLD })
    for _, index in ipairs(half) do
      battle:giveExperiencePass(ctx.loser, def, { index }, 2, false, true)
    end
  end, 100)
end
