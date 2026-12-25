-- Nat's Tall Tales tests - first login after an update: saved data from 0.3.0, migrated.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, fire, advance, ok, section = T.S, T.seen, T.fire, T.advance, T.ok, T.section

section("login")
-- Saved data as left by 0.3.0: the game loads it after the addon's files, before ADDON_LOADED.
NatsTallTalesDB = { announceGroup = true, announceGuild = false, tooltip = true, share = true, sound = true, natSound = true,
                    cache = { Vieux = { score = 10, count = 2, t = S.clock } } }
NatsTallTalesCharDB = { installLevel = 12, stats = { jumps = 99, deaths = 1, quests = 49 },
                        earned = { DEATH1 = S.clock - 500, LVL10 = true }, campSpots = {}, zoneIDs = {},
                        hugged = { ["alice-val"] = true, bob = true } }

fire("ADDON_LOADED", "NatsTallTales")
assert(NatsTallTalesDB.schema == 4 and NatsTallTalesCharDB.schema == 4, "schema not set")
assert(NatsTallTalesDB.natSound == nil, "old option left behind")
assert(NatsTallTalesDB.cache.Vieux.deaths == 0, "account migration")
assert(type(NatsTallTalesCharDB.earned.LVL10) == "number", "char migration")
local hugged = NatsTallTalesCharDB.hugged
assert(hugged["alice val"] and hugged.bob and not hugged["alice-val"], "hugged players keep their hug under the new form")
ok("0.3.0 data migrated, new option natSpeaks = " .. tostring(NatsTallTalesDB.natSpeaks))
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD", true, false)
advance(11)   -- delayed login work (the Hearthstone lookup)
assert(seen.settings > 0, "no setting registered")
ok(seen.settings .. " settings registered")
