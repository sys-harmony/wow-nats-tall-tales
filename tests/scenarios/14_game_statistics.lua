-- Nat's Tall Tales tests - counters catch up with the game's own statistics at login.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, fire, advance, ok, section = T.S, T.seen, T.fire, T.advance, T.ok, T.section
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
