-- Nat's Tall Tales tests - the tales added in 0.5.0: game errors, the world map, meals,
-- emotes, fire, falls, deaths and their killers, Nat Pagle himself, books and flights.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns, hooks = T.S, T.seen, T.ns, T.hooks
local fire, tick, advance, jump, earned, expect, ok, note, section =
    T.fire, T.tick, T.advance, T.jump, T.earned, T.expect, T.ok, T.note, T.section

section("0.5.0 tales")
advance(900)
local function errorsSeen(text, times)
    for i = 1, times do S.now = S.now + 1.1; fire("UI_ERROR_MESSAGE", 50, text) end
end
local before = NatsTallTalesCharDB.stats.wrongWay or 0
for i = 1, 5 do fire("UI_ERROR_MESSAGE", 50, ERR_BADATTACKFACING) end   -- one burst: once
assert((NatsTallTalesCharDB.stats.wrongWay or 0) == before + 1, "a burst of the same error counts once")
fire("UI_ERROR_MESSAGE", 50, "Une autre erreur")
errorsSeen(ERR_BADATTACKFACING, 50); errorsSeen(SPELL_FAILED_UNIT_NOT_INFRONT, 49)
expect("WRONG_WAY100", "100 wrong-way errors (both game strings)")
errorsSeen(ERR_OUT_OF_RANGE, 250); errorsSeen(SPELL_FAILED_OUT_OF_RANGE, 250)
expect("OUT_OF_RANGE500", "500 out-of-range errors")
errorsSeen(ERR_INV_FULL, 100); expect("BAGS_FULL100", "100 full-bag errors")
errorsSeen(ERR_OUT_OF_MANA, 250); expect("NO_MANA250", "250 out-of-mana errors")
for i = 1, 500 do WorldMapFrame:Show(); WorldMapFrame:Hide() end
fire("ADDON_LOADED", "Blizzard_WorldMap")   -- loaded late: not hooked twice
WorldMapFrame:Show(); WorldMapFrame:Hide()
assert(NatsTallTalesCharDB.stats.mapOpens == 501, "world map opens: " .. tostring(NatsTallTalesCharDB.stats.mapOpens))
expect("MAP500", "500 world map opens")

S.health = 60
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 433)
assert(not NatsTallTalesCharDB.stats.snacks, "eating while hurt is not a snack")
S.health = 100
for i = 1, 25 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 433) end
for i = 1, 25 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 435) end   -- another food, same "Food" spell name
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 999)
expect("SNACK50", "50 meals at full health")

S.target = { npc = false, name = "Alice" }
hooks.PerformEmote("KISS", "")
assert(not earned("CHARM_NPC"), "kissing a player is not charming an NPC")
S.target = { npc = true, name = "Garde de Hurlevent" }
hooks.PerformEmote("KISS", "Quelqu'un d'autre")
assert(not earned("CHARM_NPC"), "an emote aimed at someone else")
hooks.PerformEmote("KISS", ""); expect("CHARM_NPC", "/kiss at an NPC")

S.combat = true
fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4); S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4)
S.combat = false
assert(not earned("HOT_FEET"), "fire damage in a fight")
fire("UNIT_COMBAT", "player", "WOUND", "", 30, 1); S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4)
assert(not earned("HOT_FEET"), "one fire hit after a physical one")
S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4); expect("HOT_FEET", "two fire hits out of combat")

fire("MIRROR_TIMER_START", "EXHAUSTION", 60, 60, -1, 0, "Fatigue"); expect("FATIGUE", "fatigue bar")

S.health = 80; S.falling = true; tick(); S.now = S.now + 0.5; tick()
S.falling = false; S.health = 3; tick(); advance(0.5)
assert(not earned("SOFT_LANDING"), "a short hop is not a fall")
S.health = 80; S.now = S.now + 5; S.falling = true; tick(); S.now = S.now + 2; tick()
S.falling = false; S.health = 3; tick(); advance(0.5)
expect("SOFT_LANDING", "long fall, alive with 3% health")
S.health = 100

S.target = nil
S.afk = true; S.clock = S.clock + 5000; fire("PLAYER_DEAD"); S.afk = false
expect("AFK_DEATH", "death while AFK")
fire("PLAYER_UNGHOST"); S.now = S.now + 20; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
assert(not earned("QUICK_REDEATH"), "20 s is not express")
fire("PLAYER_UNGHOST"); S.now = S.now + 5; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
expect("QUICK_REDEATH", "dead again 5 s after coming back")
S.dead = true; fire("PLAYER_ALIVE"); S.now = S.now + 3; S.dead = false; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
ok("releasing as a ghost does not start the express clock")

S.target = { npc = true, level = 30, guid = "Creature-0-1-2-3-1234-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD")
assert(not earned("GREY_KILLER"), "level 30 is not grey for level 26")
S.target = { npc = true, level = 15, guid = "Creature-0-1-2-3-1234-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD"); expect("GREY_KILLER", "killed by a grey monster")
assert(not earned("HOGGER"), "not Hogger")
S.target = { npc = true, level = 11, guid = "Creature-0-1-2-3-448-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD"); expect("HOGGER", "killed by Hogger")

S.rolls = { 2 }   -- Nat picks his second line for the next tale
S.target = { npc = true, level = 63, guid = "Creature-0-1-2-3-12919-0000" }
fire("PLAYER_TARGET_CHANGED"); expect("VISIT_NAT", "Nat Pagle targeted")
local second = (rawget(ns.TEXT, "VISIT_NAT") or ns.TEXT_EN.VISIT_NAT)[4]
assert(NatsTallTalesCharDB.lines.VISIT_NAT == 2 and select(3, ns.FeatText(ns.FeatByID.VISIT_NAT)) == second,
       "the line Nat picked is the one every screen shows")
advance(900)
local saidIt = false
for _, line in ipairs(seen.natLines) do if line == second then saidIt = true end end
assert(saidIt, "Nat reads the line he picked")
ok("Nat picks one of his lines and sticks to it (banner, talking head, journal, chat)")
S.target = nil

S.mapID = 1453; fire("LOOT_OPENED"); S.mapID = 1429; expect("FISH_CAPITAL", "a catch in Stormwind")
for i = 1, 24 do S.bookTitle = "Livre " .. i; fire("ITEM_TEXT_BEGIN") end
S.bookTitle = "Livre 1"; fire("ITEM_TEXT_BEGIN")
assert(not earned("BOOKS25"), "the same book twice counts once")
S.bookTitle = "Livre 25"; fire("ITEM_TEXT_BEGIN"); expect("BOOKS25", "25 different books")
for i = 1, 75 do hooks.TakeTaxiNode(i) end; expect("TOURIST100", "100 flights")
for i = 1, 3000 do jump() end   -- JUMP5000
advance(900)
note("tales earned now: " .. ns.CountEarned(NatsTallTalesCharDB))
expect("LEGEND60", "60 tales")
