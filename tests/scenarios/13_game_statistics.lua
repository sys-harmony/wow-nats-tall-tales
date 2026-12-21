-- Nat's Tall Tales tests - counters catch up with the game's own statistics at login.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, fire, advance, ok, section = T.S, T.seen, T.fire, T.advance, T.ok, T.section
local earned, tick = T.earned, T.tick
local stats = NatsTallTalesCharDB.stats

section("the game's statistics")
assert(stats.deaths >= 3, "deaths caught up with statistic 60 at the first login")
-- A character who played without the addon: the game counted more than Nat's did.
local fishBefore, jumpsBefore = stats.fish, stats.jumps
NatsTallTalesCharDB.earned.QUEST1000, stats.quests = nil, 33
S.statistics[98] = "1,342"        -- quests completed, with a thousands separator
S.statistics[94] = "--"           -- nothing in the game's statistic: left alone
S.statistics[349] = "0"           -- behind Nat's own count: never lowered
S.statistics[1518] = SECRET       -- a value the game hides: skipped
local abandons, taxis = stats.abandons, stats.taxis
local sentBefore = #seen.addonSent
fire("PLAYER_LOGIN")
advance(60)
assert(stats.quests == 1342, "quests caught up with statistic 98 (" .. tostring(stats.quests) .. ")")
assert(stats.abandons == abandons and stats.taxis == taxis and stats.fish == fishBefore and stats.jumps == jumpsBefore,
    "a missing, lower or secret statistic changes nothing")
assert(NatsTallTalesCharDB.earned.QUEST1000, "the tale the game's count reaches is earned at login")
for i = sentBefore + 1, #seen.addonSent do
    assert(not seen.addonSent[i]:find("QUEST1000", 1, true), "a tale earned by catching up is not guild news")
end
ok("at login, counters catch up with the game's statistics; tales earned that way are not guild news")
fire("QUEST_TURNED_IN")
assert(stats.quests == 1343, "a quest turned in after the catch-up counts from there")
ok("turned-in quests keep counting from the game's number")

section("tales only the game's statistics tell")
-- A level 38 who played before installing Nat's. Hogger killed them once, unseen.
NatsTallTalesCharDB.earned.HOGGER = nil
S.statistics[107] = "5,377"   -- creatures killed
S.statistics[108] = "47"      -- critters killed
S.statistics[1065] = "378"    -- waves
S.statistics[329] = "393"     -- auctions posted
S.statistics[346] = "255"     -- drinks
S.statistics[918] = "15"      -- deaths in 5-player dungeons
S.statistics[931] = "16"      -- factions met
S.statistics[344] = "16"      -- bandages used
S.statistics[330] = "39"      -- auction house purchases
S.statistics[594] = "1"       -- deaths caused by Hogger
local beaten = { 63570, 1093, 63571, 63572, 15028, 1092, 6137, 6139, 6140 }   -- VanCleef first
for _, id in ipairs(beaten) do S.statistics[id] = "1" end
S.statistics[1098] = "3"      -- Onyxia: a raid, not a dungeon
sentBefore = #seen.addonSent
fire("PLAYER_LOGIN")
advance(60)
assert(stats.kills == 5377 and stats.critters == 47 and stats.waves == 378 and stats.auctions == 393
    and stats.drinks == 255 and stats.dungeonDeaths == 15 and stats.factions == 16 and stats.bandages == 16
    and stats.auctionBuys == 39, "the game-only counters are read at login")
assert(stats.dungeons == #beaten, "dungeons counted from their last boss, raids left out (" .. tostring(stats.dungeons) .. ")")
for _, id in ipairs({ "KILLS1000", "VANCLEEF", "DUNGEONS5", "AUCTION100", "WAVE100", "HOGGER" }) do
    assert(earned(id), id .. " is earned at login")
end
for _, id in ipairs({ "KILLS10000", "DUNGEONS10", "CRITTER50", "DRINK500", "WAVE1000", "AUCTION1000",
    "DUNGEON_DEATH25", "FACTIONS25", "BANDAGE50", "AUCTION_BUY100" }) do
    assert(not earned(id), id .. " is not earned yet")
end
for i = sentBefore + 1, #seen.addonSent do
    assert(not seen.addonSent[i]:find("KILLS1000", 1, true) and not seen.addonSent[i]:find("HOGGER", 1, true),
        "tales the game's statistics unlock at login are not guild news")
end
ok("at login: creatures, critters, waves, auctions, drinks and dungeons from the game; VanCleef and Hogger too")

-- Later, the same counters follow the game every few seconds, never during a fight.
S.combat = true
S.statistics[108] = "50"
tick()
assert(stats.critters == 47, "nothing is read during a fight")
S.combat = false
tick()
assert(stats.critters == 50 and earned("CRITTER50"), "out of combat, the next reading catches up and tells the tale")
S.statistics[107], S.statistics[1065], S.statistics[329], S.statistics[346] = "10,000", "1,000", "1,000", "500"
S.statistics[918], S.statistics[931], S.statistics[344], S.statistics[330] = "25", "25", "50", "100"
for _, id in ipairs({ 15027, 15029, 6141, 6786, 6142, 1094, 6143, 6144, 1095, 6146, 6145 }) do S.statistics[id] = "1" end
tick()
assert(stats.dungeons == 20, "twenty dungeons (" .. tostring(stats.dungeons) .. ")")
for _, id in ipairs({ "KILLS10000", "WAVE1000", "AUCTION1000", "DRINK500", "DUNGEONS10", "DUNGEONS20",
    "DUNGEON_DEATH25", "FACTIONS25", "BANDAGE50", "AUCTION_BUY100" }) do
    assert(earned(id), id .. " is earned while playing")
end
S.statistics[63570], S.statistics[107] = SECRET, "--"   -- hidden or gone: nothing goes down
tick()
assert(stats.dungeons == 20 and stats.kills == 10000, "a hidden or missing statistic never lowers a counter")
ok("while playing: the counters follow the game out of combat, and their tales are told")
