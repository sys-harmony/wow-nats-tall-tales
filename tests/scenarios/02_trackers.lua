-- Nat's Tall Tales tests - the trackers: each kind of game event earns its tale.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns, hooks, auras = T.S, T.seen, T.ns, T.hooks, T.auras
local fire, tick, advance, jump, earned, expect, ok, note, section =
    T.fire, T.tick, T.advance, T.jump, T.earned, T.expect, T.ok, T.note, T.section

section("trackers")
for i = 1, 6 do hooks.JumpOrAscendStart() end   -- mashing the key: one jump
S.falling = true; S.now = S.now + 1; hooks.JumpOrAscendStart(); S.falling = false   -- in the air: nothing
S.swimming = true; S.now = S.now + 1; hooks.JumpOrAscendStart(); S.swimming = false -- swimming up: nothing
assert(NatsTallTalesCharDB.stats.jumps == 100, "only a jump from the ground counts, got " .. NatsTallTalesCharDB.stats.jumps)
ok("key mashing, mid-air and swimming presses are not jumps")
expect("JUMP100", "100th jump")
fire("QUEST_TURNED_IN"); expect("QUEST50", "50th quest")
S.level = 26; fire("PLAYER_LEVEL_UP"); advance(1); S.clock = S.clock + 30
fire("PLAYER_DEAD"); expect("DING_DONG", "death 30 s after a level")
S.clock = S.clock + 120; fire("PLAYER_DEAD"); expect("SAME_PLAYER", "rank I: 2 deaths in 5 min")
assert(not earned("SAME_PLAYER_2"), "rank II too early")
S.clock = S.clock + 200; fire("PLAYER_DEAD"); expect("SAME_PLAYER_2", "rank II: 3 deaths in 10 min")
for i = 1, 2 do S.clock = S.clock + 200; fire("PLAYER_DEAD") end
S.durability = { [1] = { 0, 50 }, [3] = { 0, 50 }, [5] = { 0, 80 }, [7] = { 0, 60 }, [16] = { 0, 90 } }
S.clock = S.clock + 5000; fire("PLAYER_DEAD"); expect("ALL_RED", "all gear broken")
fire("MIRROR_TIMER_START", "BREATH"); fire("MIRROR_TIMER_STOP", "BREATH"); S.now = S.now + 1
fire("PLAYER_DEAD"); expect("DROWN1", "drowned, breath bar stopped just before death")
local before = NatsTallTalesCharDB.stats.drownDeaths
S.now = S.now + 10; fire("PLAYER_DEAD")
assert(NatsTallTalesCharDB.stats.drownDeaths == before, "a later death on land counted as drowning")
ok("later death on land is not a drowning")
for i = 1, 50 do hooks.RetrieveCorpse() end; expect("GHOST_RUN50", "50 corpse runs")
hooks.ConfirmationInteraction(7); expect("SPIRIT_HEALER", "spirit healer")
for i = 1, 10 do hooks.ConfirmationInteraction(8) end; expect("BINDER10", "10 binds")
fire("RESURRECT_REQUEST", "Copain"); hooks.AcceptResurrect()
assert(not earned("SAVED_BY_STRANGER"), "a group member is not a stranger")
fire("RESURRECT_REQUEST", "Inconnu"); hooks.AcceptResurrect(); expect("SAVED_BY_STRANGER", "res from a stranger")
fire("CHAT_MSG_SYSTEM", "Moi obtient un 1 (1-100)."); expect("ROLL_1", "/roll 1")
fire("CHAT_MSG_SYSTEM", "Bob obtient un 100 (1-100).")
assert(not earned("ROLL_100"), "someone else's roll")
fire("CHAT_MSG_SYSTEM", "Moi obtient un 100 (1-100)."); expect("ROLL_100", "/roll 100")
for i = 1, 5 do fire("CHAT_MSG_SYSTEM", "Bob a vaincu Moi lors d'un duel.") end
for i = 1, 5 do fire("CHAT_MSG_SYSTEM", "Moi s'est enfui face à Bob lors d'un duel.") end
fire("CHAT_MSG_SYSTEM", "Moi a vaincu Bob lors d'un duel.")
expect("DUEL_LOSS10", "10 duels lost (knockout and retreat)")
for i = 1, 50 do hooks.RollOnLoot(i, 1) end; expect("NEED50", "50 need rolls")
for i = 1, 50 do fire("MAIL_SEND_SUCCESS") end; expect("MAIL50", "50 letters")
for i = 1, 50 do hooks.PerformEmote("HUG", "Ami" .. i) end; expect("HUGS50", "50 different hugs")
for i = 1, 10 do hooks.PerformEmote("CHICKEN", "") end; expect("CHICKEN10", "/chicken")
fire("AUTOFOLLOW_BEGIN"); S.now = S.now + 301; fire("AUTOFOLLOW_END"); expect("FOLLOWER", "5 min follow")
S.equipped = {}; fire("PLAYER_EQUIPMENT_CHANGED"); advance(1); expect("NAKED", "naked")
S.repairCost = 150000; fire("MERCHANT_SHOW"); hooks.RepairAllItems(); expect("SALTY_BILL", "15 g repair")
for i = 1, 10 do hooks.BuybackItem(i) end; expect("BUYBACK10", "10 buybacks")
for i = 1, 5 do fire("BARBER_SHOP_OPEN") end; expect("BARBER5", "5 barbers")
for i = 1, 10 do hooks.AbandonQuest() end; expect("ABANDON10", "10 abandons")
-- The Forever quest log holds 40 quests.
S.quests = 39; fire("QUEST_ACCEPTED"); advance(1)
if earned("FULL_LOG") then T.fail("39 quests of 40 is not a full log") else ok("39 quests of 40 is not a full log") end
S.quests = 40; fire("QUEST_ACCEPTED"); advance(1); expect("FULL_LOG", "full quest log, 40 quests")
for i = 1, 25 do hooks.TakeTaxiNode(i) end; expect("TOURIST25", "25 flights")
fire("CINEMATIC_START"); S.now = S.now + 2; fire("CINEMATIC_STOP"); expect("IMPATIENT", "skipped cinematic")
S.hour = 3; tick(); expect("NIGHT_OWL", "playing at 3 am")
S.clock = S.clock + 6 * 3600; tick(); expect("MARATHON", "6 h session")
S.rested = 1200; fire("UPDATE_EXHAUSTION"); expect("WELL_RESTED", "a level of rest")
auras[1229739] = {}; fire("UNIT_AURA", "player"); assert(NatsTallTalesCharDB.stats.camps == 1, "campfire counted")
fire("UNIT_AURA", "player"); assert(NatsTallTalesCharDB.stats.camps == 1, "same fire counted twice")
ok("campfire counted once")
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8690); assert(NatsTallTalesCharDB.stats.hearths == 1, "hearthstone")
ok("hearthstone counted")
fire("LOOT_OPENED"); expect("FISH1", "first fish")
advance(900)   -- let Nat finish every tale he was reading
fire("ACHIEVEMENT_EARNED", 12345, false); expect("LEGACY1", "first Legacy challenge")
fire("ACHIEVEMENT_EARNED", 12346, false)
expect("LEGEND20", "20 tales")
local n = ns.CountEarned(NatsTallTalesCharDB)
note("tales earned so far: " .. n)
if n < 40 then
    for i = 1, 900 do jump() end                          -- JUMP1000
    for i = 1, 100 do hooks.PerformEmote("DANCE", "") end -- DANCE100
    S.money = 120000; fire("PLAYER_MONEY")                -- GOLD10
    for i = 1, 200 do fire("QUEST_TURNED_IN") end         -- QUEST250
end
note("tales earned now: " .. ns.CountEarned(NatsTallTalesCharDB))
expect("LEGEND40", "40 tales")

advance(900)   -- Nat reads every tale earned above
local function isLegacyQuip(t) for _, q in ipairs(ns.L.LEGACY_QUIPS) do if q == t then return true end end end
local sawLegacy = false
for _, line in ipairs(seen.natLines) do if isLegacyQuip(line) then sawLegacy = true end end
assert(sawLegacy, "Nat should have commented the 2nd Legacy challenge")
ok("2nd Legacy challenge: Nat comments it")
