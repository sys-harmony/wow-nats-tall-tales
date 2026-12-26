-- Nat's Tall Tales - Feats: the tales and their categories (data only)
local ADDON, ns = ...

------------------------------------------------------------------------
-- Tale definitions. Texts live in Locales/*.lua, keyed by id.
--
-- A tale is earned in one of three ways:
--   stat  + goal : a counter reaches goal              (Inc in Core.lua)
--   check        : function(cdb) returns true          (re-checked often)
--   event = true : awarded directly by a tracker      (Trigger in Core.lua)
--
-- Every tale pops up in the game's achievement banner, with 1 to 3 stars next to
-- "Nat tells a tale..." depending on its points (see Alerts.lua), except:
--   legendary = true : the legendary loot banner, for the rarest tales.
-- serious = true : plays the achievement fanfare instead of the fishing sound.
-- secret = true  : shown as "???" in the journal until earned.
--
-- Each tale has one or more lines from Nat (Locales: the first in T.ID, more with
-- ns.AddLines). One is picked when the tale is earned and kept in cdb.lines.
--
-- Ids never change: they are the keys of saved data.
------------------------------------------------------------------------

ns.Categories = {
    "LEVEL", "GOLD", "TRAVEL", "CHORES", "WATER", "SPLASH",
    "SURFACE", "SOCIAL", "SILLY", "OOPS", "FLOW", "LEGEND",
}

local I = "Interface\\Icons\\"

local function level(n) return function() return UnitLevel("player") >= n end end
local function gold(copper) return function() return GetMoney() >= copper end end

ns.Feats = {
    -- The Long Cast: levels and the odd serious milestone
    { id = "LVL10",         cat = "LEVEL", points = 5,  icon = I.."INV_Misc_Fish_02", check = level(10) },
    { id = "LVL30",         cat = "LEVEL", points = 10, icon = I.."INV_Misc_Fish_02", check = level(30), serious = true },
    { id = "LVL60",         cat = "LEVEL", points = 25, icon = I.."INV_Misc_Fish_02", check = level(60), serious = true },
    { id = "LVL10_NODEATH", cat = "LEVEL", points = 10, icon = I.."INV_Misc_QuestionMark", secret = true,
      check = function(cdb) return UnitLevel("player") >= 10 and (cdb.stats.deaths or 0) == 0 and (cdb.installLevel or 1) < 10 end },
    { id = "LVL20_DEATH20", cat = "LEVEL", points = 10, icon = I.."INV_Misc_Bone_HumanSkull_01",
      check = function(cdb) return UnitLevel("player") >= 20 and (cdb.stats.deaths or 0) >= 20 end },
    { id = "LEGACY1",       cat = "LEVEL", points = 10, icon = I.."Achievement_General", event = true, serious = true },
    -- From the game's own statistics (Core.lua): creatures killed, dungeons beaten
    { id = "KILLS1000",  cat = "LEVEL", points = 10, icon = I.."Ability_Warrior_Cleave", stat = "kills", goal = 1000 },
    { id = "KILLS10000", cat = "LEVEL", points = 25, icon = I.."Ability_Warrior_DecisiveStrike", stat = "kills", goal = 10000, serious = true },
    { id = "VANCLEEF",   cat = "LEVEL", points = 10, icon = I.."INV_Misc_Bandana_03",
      check = function(cdb) return cdb.bossesDown[ns.VANCLEEF] ~= nil end },
    { id = "DUNGEONS5",  cat = "LEVEL", points = 10, icon = I.."INV_Misc_Key_03", stat = "dungeons", goal = 5 },
    { id = "DUNGEONS10", cat = "LEVEL", points = 15, icon = I.."INV_Misc_Key_10", stat = "dungeons", goal = 10 },
    { id = "DUNGEONS20", cat = "LEVEL", points = 25, icon = I.."INV_Misc_Key_14", stat = "dungeons", goal = 20, serious = true },

    -- The Tackle Box: gold and merchants
    { id = "GOLD10",     cat = "GOLD", points = 5,  icon = I.."INV_Misc_Coin_01", check = gold(100000) },
    { id = "GOLD100",    cat = "GOLD", points = 15, icon = I.."INV_Misc_Coin_02", check = gold(1000000), serious = true },
    { id = "BROKE",      cat = "GOLD", points = 10, icon = I.."INV_Misc_Coin_01", secret = true,
      check = function() return UnitLevel("player") >= 20 and GetMoney() < 100 end },
    { id = "SALTY_BILL", cat = "GOLD", points = 10, icon = I.."Trade_BlackSmithing", event = true },
    { id = "BUYBACK10",  cat = "GOLD", points = 10, icon = I.."INV_Misc_Coin_17", stat = "buybacks", goal = 10 },
    { id = "AUCTION100",  cat = "GOLD", points = 10, icon = I.."INV_Scroll_03", stat = "auctions", goal = 100 },
    { id = "AUCTION1000", cat = "GOLD", points = 25, icon = I.."INV_Scroll_05", stat = "auctions", goal = 1000 },
    { id = "AUCTION_BUY100", cat = "GOLD", points = 10, icon = I.."INV_Misc_Coin_04", stat = "auctionBuys", goal = 100 },

    -- Uncharted Waters: exploration, campfires, flights
    { id = "ZONES10",   cat = "TRAVEL", points = 10, icon = I.."INV_Misc_Map_01", stat = "zones", goal = 10 },
    { id = "ZONES25",   cat = "TRAVEL", points = 20, icon = I.."INV_Misc_Map_01", stat = "zones", goal = 25, serious = true },
    { id = "CAMP10",    cat = "TRAVEL", points = 10, icon = I.."Spell_Fire_Fire", stat = "camps", goal = 10 },
    { id = "CAMP100",   cat = "TRAVEL", points = 25, icon = I.."Spell_Fire_Fire", stat = "camps", goal = 100 },
    { id = "TOURIST25", cat = "TRAVEL", points = 15, icon = I.."Ability_Mount_Gryphon_01", stat = "taxis", goal = 25 },
    { id = "TOURIST100", cat = "TRAVEL", points = 25, icon = I.."Ability_Mount_Wyvern_01", stat = "taxis", goal = 100 },
    { id = "BOOKS25",   cat = "TRAVEL", points = 10, icon = I.."INV_Misc_Book_09", stat = "books", goal = 25 },
    { id = "FACTIONS25", cat = "TRAVEL", points = 10, icon = I.."Achievement_Reputation_01", stat = "factions", goal = 25 },

    -- Odd Jobs: quests and Hearthstone
    { id = "QUEST50",   cat = "CHORES", points = 5,  icon = I.."INV_Misc_Note_01", stat = "quests", goal = 50 },
    { id = "QUEST250",  cat = "CHORES", points = 15, icon = I.."INV_Misc_Note_01", stat = "quests", goal = 250 },
    { id = "QUEST1000", cat = "CHORES", points = 30, icon = I.."INV_Misc_Note_01", stat = "quests", goal = 1000, serious = true },
    { id = "ABANDON10", cat = "CHORES", points = 5,  icon = I.."INV_Misc_Note_02", stat = "abandons", goal = 10 },
    { id = "FULL_LOG",  cat = "CHORES", points = 10, icon = I.."INV_Misc_Book_08", event = true },
    { id = "HEARTH50",  cat = "CHORES", points = 10, icon = I.."INV_Misc_Rune_01", stat = "hearths", goal = 50 },
    { id = "BINDER10",  cat = "CHORES", points = 10, icon = I.."INV_Misc_Rune_01", stat = "binds", goal = 10 },

    -- By the Water: fishing, drowning
    { id = "FISH1",    cat = "WATER", points = 5,  icon = I.."INV_Fishingpole_02", stat = "fish", goal = 1 },
    { id = "FISH100",  cat = "WATER", points = 15, icon = I.."INV_Fishingpole_02", stat = "fish", goal = 100 },
    { id = "FISH1000", cat = "WATER", points = 30, icon = I.."INV_Fishingpole_02", stat = "fish", goal = 1000, serious = true },
    { id = "DROWN1",   cat = "WATER", points = 10, icon = I.."Spell_Shadow_DemonBreath", stat = "drownDeaths", goal = 1, secret = true },
    { id = "FISH_CAPITAL", cat = "WATER", points = 10, icon = I.."INV_Misc_Fish_08", event = true },
    { id = "FATIGUE",  cat = "WATER", points = 10, icon = I.."Spell_Frost_SummonWaterElemental", event = true, secret = true },
    { id = "VISIT_NAT", cat = "WATER", points = 15, icon = I.."Achievement_Profession_Fishing_OldManBarlowned", event = true, secret = true },

    -- Big Splashes: deaths and falls
    { id = "DEATH1",      cat = "SPLASH", points = 5,  icon = I.."INV_Misc_Bone_HumanSkull_01", stat = "deaths", goal = 1 },
    { id = "DEATH25",     cat = "SPLASH", points = 10, icon = I.."INV_Misc_Bone_HumanSkull_01", stat = "deaths", goal = 25 },
    { id = "DEATH100",    cat = "SPLASH", points = 25, icon = I.."INV_Misc_Bone_HumanSkull_01", stat = "deaths", goal = 100 },
    { id = "DUNGEON_DEATH25", cat = "SPLASH", points = 10, icon = I.."INV_Misc_Bone_ElfSkull_01", stat = "dungeonDeaths", goal = 25 },
    { id = "FALL1",       cat = "SPLASH", points = 10, icon = I.."Spell_Magic_FeatherFall", stat = "fallDeaths", goal = 1 },
    { id = "FALL10",      cat = "SPLASH", points = 25, icon = I.."Spell_Magic_FeatherFall", stat = "fallDeaths", goal = 10 },
    { id = "DING_DONG",   cat = "SPLASH", points = 10, icon = I.."Spell_Holy_Resurrection", event = true, secret = true },
    { id = "SAME_PLAYER", cat = "SPLASH", points = 5, icon = I.."INV_Misc_Coin_02", event = true, secret = true },
    { id = "SAME_PLAYER_2", cat = "SPLASH", points = 15, icon = I.."INV_Misc_Coin_02", event = true, secret = true },
    { id = "ALL_RED",     cat = "SPLASH", points = 15, icon = I.."INV_Gauntlets_04", event = true, secret = true },
    { id = "SOFT_LANDING", cat = "SPLASH", points = 10, icon = I.."INV_Feather_04", event = true },
    { id = "HOT_FEET",    cat = "SPLASH", points = 10, icon = I.."Spell_Fire_Incinerate", event = true },
    { id = "GREY_KILLER", cat = "SPLASH", points = 10, icon = I.."Spell_Shadow_DeathScream", event = true },
    { id = "HOGGER",      cat = "SPLASH", points = 10, icon = I.."INV_Misc_MonsterClaw_04", event = true, secret = true },
    { id = "AFK_DEATH",   cat = "SPLASH", points = 10, icon = I.."Spell_Nature_Sleep", event = true, secret = true },

    -- Back to the Surface: resurrections
    { id = "GHOST_RUN50",       cat = "SURFACE", points = 15, icon = I.."Ability_Rogue_FeignDeath", stat = "ghostRuns", goal = 50 },
    { id = "SPIRIT_HEALER",     cat = "SURFACE", points = 5,  icon = I.."Spell_Holy_Resurrection", stat = "spiritRes", goal = 1 },
    { id = "BANDAGE50",         cat = "SURFACE", points = 5,  icon = I.."INV_Misc_Bandage_15", stat = "bandages", goal = 50 },
    { id = "SAVED_BY_STRANGER", cat = "SURFACE", points = 10, icon = I.."Spell_Nature_Reincarnation", event = true, secret = true },
    { id = "QUICK_REDEATH",     cat = "SURFACE", points = 10, icon = I.."Spell_Holy_Resurrection", event = true },

    -- Fishing Buddies: social tales
    { id = "ROLL_1",      cat = "SOCIAL", points = 10, icon = I.."INV_Misc_Dice_01", event = true, secret = true },
    { id = "ROLL_100",    cat = "SOCIAL", points = 10, icon = I.."INV_Misc_Dice_02", event = true, secret = true },
    { id = "HUGS50",      cat = "SOCIAL", points = 15, icon = I.."Achievement_GuildPerk_EverybodysFriend", stat = "hugs", goal = 50 },
    { id = "NEED50",      cat = "SOCIAL", points = 10, icon = I.."INV_Misc_Bag_10", stat = "needs", goal = 50 },
    { id = "DUEL_LOSS10", cat = "SOCIAL", points = 10, icon = I.."INV_Sword_04", stat = "duelLosses", goal = 10 },
    { id = "MAIL50",      cat = "SOCIAL", points = 10, icon = I.."INV_Letter_15", stat = "mails", goal = 50 },
    { id = "FOLLOWER",    cat = "SOCIAL", points = 5,  icon = I.."Ability_Tracking", event = true },
    { id = "CHARM_NPC",   cat = "SOCIAL", points = 5,  icon = I.."INV_ValentinesCandy", event = true, secret = true },
    { id = "WAVE100",     cat = "SOCIAL", points = 5,  icon = I.."INV_Gauntlets_05", stat = "waves", goal = 100 },
    { id = "WAVE1000",    cat = "SOCIAL", points = 15, icon = I.."INV_Gauntlets_05", stat = "waves", goal = 1000 },

    -- Shenanigans
    { id = "JUMP100",   cat = "SILLY", points = 5,  icon = I.."Ability_Rogue_Sprint", stat = "jumps", goal = 100 },
    { id = "JUMP1000",  cat = "SILLY", points = 10, icon = I.."Ability_Rogue_Sprint", stat = "jumps", goal = 1000 },
    { id = "JUMP5000",  cat = "SILLY", points = 25, icon = I.."Ability_Rogue_Sprint", stat = "jumps", goal = 5000 },
    { id = "DANCE100",  cat = "SILLY", points = 10, icon = I.."INV_Misc_DiscoBall_01", stat = "dances", goal = 100 },
    { id = "CHICKEN10", cat = "SILLY", points = 5,  icon = I.."Spell_Magic_PolymorphChicken", stat = "chickens", goal = 10 },
    { id = "NAKED",     cat = "SILLY", points = 10, icon = I.."INV_Shirt_White_01", event = true, secret = true },
    { id = "BARBER5",   cat = "SILLY", points = 5,  icon = I.."INV_Misc_Comb_02", stat = "barbers", goal = 5 },
    { id = "IMPATIENT", cat = "SILLY", points = 5,  icon = I.."INV_Misc_PocketWatch_01", event = true, secret = true },
    { id = "SNACK50",   cat = "SILLY", points = 5,  icon = I.."INV_Misc_Food_11", stat = "snacks", goal = 50 },
    { id = "DRINK500",  cat = "SILLY", points = 10, icon = I.."INV_Drink_07", stat = "drinks", goal = 500 },
    { id = "CRITTER50", cat = "SILLY", points = 5,  icon = I.."Spell_Nature_Polymorph", stat = "critters", goal = 50 },

    -- Tangled Lines: the game's red error messages, and the map
    { id = "WRONG_WAY100",    cat = "OOPS", points = 10, icon = I.."Ability_Rogue_Feint", stat = "wrongWay", goal = 100 },
    { id = "OUT_OF_RANGE500", cat = "OOPS", points = 10, icon = I.."Ability_Marksmanship", stat = "outOfRange", goal = 500 },
    { id = "BAGS_FULL100",    cat = "OOPS", points = 10, icon = I.."INV_Misc_Bag_08", stat = "bagsFull", goal = 100 },
    { id = "NO_MANA250",      cat = "OOPS", points = 10, icon = I.."Spell_Shadow_ManaBurn", stat = "noMana", goal = 250 },
    { id = "MAP500",          cat = "OOPS", points = 10, icon = I.."INV_Misc_Map_01", stat = "mapOpens", goal = 500 },

    -- Going With the Flow: time and rest
    { id = "AFKCITY",     cat = "FLOW", points = 10, icon = I.."Spell_Nature_Sleep", stat = "afkCitySeconds", goal = 3600 },
    { id = "NIGHT_OWL",   cat = "FLOW", points = 10, icon = I.."Ability_Hunter_Pet_Owl", event = true, secret = true },
    { id = "MARATHON",    cat = "FLOW", points = 15, icon = I.."INV_Misc_PocketWatch_02", event = true },
    { id = "WELL_RESTED", cat = "FLOW", points = 5,  icon = I.."Spell_Nature_Sleep", event = true },

    -- Legend
    { id = "LEGEND20", cat = "LEGEND", points = 50,  icon = I.."Achievement_Profession_Fishing_JourneymanFisher", legendary = true,
      check = function(cdb) return ns.CountEarned(cdb) >= 20 end },
    { id = "LEGEND40", cat = "LEGEND", points = 100, icon = I.."Achievement_Profession_Fishing_NorthrendAngler", legendary = true,
      check = function(cdb) return ns.CountEarned(cdb) >= 40 end },
    { id = "LEGEND60", cat = "LEGEND", points = 150, icon = I.."Achievement_Faction_Anglers", legendary = true,
      check = function(cdb) return ns.CountEarned(cdb) >= 60 end },
}

ns.FeatByID = {}
for _, feat in ipairs(ns.Feats) do ns.FeatByID[feat.id] = feat end

function ns.CountEarned(cdb)
    local n = 0
    for id in pairs(cdb.earned) do
        if ns.FeatByID[id] then n = n + 1 end
    end
    return n
end

-- Localized texts, with English as the fallback for anything missing.
-- A tale's text is { name, description, Nat's line, more lines... }: one of Nat's
-- lines is picked when the tale is earned (ns.PickLine) and kept, so the banner,
-- Nat, the journal and the chat all tell the same version.
local function Lines(feat)
    local t = ns.TEXT[feat.id]
    if t and #t >= 3 then return t end
    return ns.TEXT_EN[feat.id] or {}
end

function ns.LineCount(feat)
    return math.max(1, #Lines(feat) - 2)
end

function ns.PickLine(feat)
    ns.cdb.lines[feat.id] = math.random(ns.LineCount(feat))
end

function ns.FeatText(feat)
    local t = ns.TEXT[feat.id] or {}
    local en = ns.TEXT_EN[feat.id] or {}
    local lines = Lines(feat)
    local pick = ns.cdb and ns.cdb.lines and ns.cdb.lines[feat.id] or 1
    if pick > ns.LineCount(feat) then pick = 1 end
    return t[1] or en[1] or feat.id, t[2] or en[2] or "", lines[2 + pick] or lines[3] or ""
end

function ns.CategoryName(cat)
    return ns.L["CAT_" .. cat] or ns.L_EN["CAT_" .. cat] or cat
end
