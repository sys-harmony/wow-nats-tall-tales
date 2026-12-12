-- Nat's Tall Tales tests - the milestones: levels, gold, travel, chores, fishing, deaths,
-- falls, jumps, dances and idling in town. Each tale is taken back and its counter set
-- one short of its goal; then the real game event must bring it back.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, ns, hooks, auras = T.S, T.ns, T.hooks, T.auras
local fire, tick, advance, jump, earned, expect, ok, section =
    T.fire, T.tick, T.advance, T.jump, T.earned, T.expect, T.ok, T.section

section("milestones")
advance(900)
local stats = NatsTallTalesCharDB.stats
local level, money = S.level, S.money

-- Takes a tale back; a counted one is set one short of its goal.
local function almost(id)
    local feat = ns.FeatByID[id]
    NatsTallTalesCharDB.earned[id] = nil
    if feat.stat then stats[feat.stat] = feat.goal - 1 end
end
local function die() S.clock = S.clock + 5000; fire("PLAYER_DEAD") end
-- The game updates the level a moment after the event: the addon looks a second later.
local function levelUp(to) S.level = to; fire("PLAYER_LEVEL_UP"); advance(1) end

-- Levels
almost("LVL10"); levelUp(level); expect("LVL10", "level 10 or more")
almost("LVL30"); levelUp(29)
assert(not earned("LVL30"), "level 29 is not 30")
levelUp(30); expect("LVL30", "level 30")
almost("LVL60"); levelUp(60); expect("LVL60", "level 60")
-- Level 10 without a death: only for a character still below 10 when the addon came.
local deaths = stats.deaths
almost("LVL10_NODEATH"); stats.deaths = 0; levelUp(60)
assert(not earned("LVL10_NODEATH"), "a character already level 12 at install")
NatsTallTalesCharDB.installLevel = 1; levelUp(60)
expect("LVL10_NODEATH", "level 10 without a death, from level 1")
NatsTallTalesCharDB.installLevel, stats.deaths = 12, deaths

-- Deaths, one at a time
almost("DEATH1"); die(); expect("DEATH1", "first death")
almost("LVL20_DEATH20"); stats.deaths = 18; die()
assert(not earned("LVL20_DEATH20"), "19 deaths are not 20")
die(); expect("LVL20_DEATH20", "20th death, past level 20")
almost("DEATH25"); die(); expect("DEATH25", "25th death")
almost("DEATH100"); die(); expect("DEATH100", "100th death")
-- Killed by a fall: falling for more than a second, dead on landing. The fall is
-- checked every 0.1 s (tick), and the death may come before or after the check
-- that sees the landing: both count, and neither breaks the next check.
local function fall(seconds)
    S.falling = true; tick(); S.now = S.now + seconds; tick()
    S.falling = false; S.now = S.now + 0.05
end
almost("FALL1"); fall(0.5); die(); tick()
assert(stats.fallDeaths == 0, "a death after a hop is not a fall")
fall(2); die(); tick(); expect("FALL1", "dead on landing, before the next fall check")
almost("FALL10"); fall(2); tick(); die(); expect("FALL10", "dead on landing, after the next fall check")

-- Gold, in copper
almost("GOLD10"); S.money = 99999; fire("PLAYER_MONEY")
assert(not earned("GOLD10"), "one copper short of 10 gold")
S.money = 100000; fire("PLAYER_MONEY"); expect("GOLD10", "10 gold")
almost("GOLD100"); S.money = 1000000; fire("PLAYER_MONEY"); expect("GOLD100", "100 gold")
almost("BROKE"); S.money = 100; fire("PLAYER_MONEY")
assert(not earned("BROKE"), "1 silver is not broke")
S.money = 99; fire("PLAYER_MONEY"); expect("BROKE", "under 1 silver, past level 20")

-- Zones: each one counts the first time you enter it.
fire("ZONE_CHANGED_NEW_AREA")   -- the current zone, known from now on
almost("ZONES10"); fire("ZONE_CHANGED_NEW_AREA")
assert(stats.zones == 9, "a zone counts once")
S.mapID = 1411; fire("ZONE_CHANGED_NEW_AREA"); expect("ZONES10", "10th zone")
almost("ZONES25"); S.mapID = 1412; fire("ZONE_CHANGED_NEW_AREA"); expect("ZONES25", "25th zone")
S.mapID = 1429

-- Campfires: one per spot and per day, counted when you sit down by the fire.
local CAMPFIRE = 1229739
local function sitDown() auras[CAMPFIRE] = {}; fire("UNIT_AURA", "player") end
local function standUp() auras[CAMPFIRE] = nil; fire("UNIT_AURA", "player") end
standUp(); sitDown(); standUp()   -- sat by this fire once today
almost("CAMP10"); sitDown()
assert(stats.camps == 9, "the same fire, the same day, counts once")
standUp(); S.clock = S.clock + 86400
sitDown(); expect("CAMP10", "10th campfire: the same spot, the next day")
standUp(); almost("CAMP100"); S.clock = S.clock + 86400
sitDown(); expect("CAMP100", "100th campfire")
standUp()

-- Chores and fishing
almost("QUEST250"); fire("QUEST_TURNED_IN"); expect("QUEST250", "250th quest")
almost("QUEST1000"); fire("QUEST_TURNED_IN"); expect("QUEST1000", "1000th quest")
almost("HEARTH50"); fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 999)
assert(stats.hearths == 49, "another spell is not the Hearthstone")
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8690); expect("HEARTH50", "50th Hearthstone")
almost("FISH100"); fire("LOOT_OPENED"); expect("FISH100", "100th fish")
almost("FISH1000"); fire("LOOT_OPENED"); expect("FISH1000", "1000th fish")

-- Silly ones
almost("JUMP1000"); jump(); expect("JUMP1000", "1000th jump")
almost("JUMP5000"); jump(); expect("JUMP5000", "5000th jump")
almost("DANCE100"); hooks.PerformEmote("DANCE", ""); expect("DANCE100", "100th /dance")
-- Idle in town: AFK and resting (an inn or a city), counted every 10 seconds.
almost("AFKCITY"); S.afk = true; S.resting = false; tick()
assert(stats.afkCitySeconds == 3599, "AFK out in the wild does not count")
S.resting = true; tick(); expect("AFKCITY", "an hour AFK in town")
S.afk = false

advance(1800)   -- Nat reads every tale won back
assert(not NatsTallTalesNatFrame:IsShown(), "Nat should be done reading")
ok("every milestone came back with its own event")
S.level, S.money = level, money
