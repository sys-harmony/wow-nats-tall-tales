local ADDON, ns = ...
local L = ns.L

------------------------------------------------------------------------
-- Constants
------------------------------------------------------------------------
local PREFIX         = "NatTales1"
local SCHEMA         = 3      -- saved data layout, see MIGRATIONS
local QUERY_COOLDOWN = 120    -- seconds between two score requests to the same player
local CACHE_TTL      = 600    -- seconds a received score stays valid
local ANNOUNCE_GAP   = 30     -- minimum seconds between two chat announcements
-- Upper bounds for numbers received from other players. Far above anything
-- reachable, so that later versions with more tales are never refused.
local MAX_POINTS     = 99999
local MAX_TALES      = 999
local MAX_DEATHS     = 9999999

local CAMP_AURAS       = { 1229739, 1289723 }   -- "Welcoming Campfire": you sat by a campfire
local HEARTHSTONE_ITEM = 6948
local hearthSpells     = { [8690] = true }      -- completed at login from the item itself

local NAKED_SLOTS = { 1, 3, 5, 6, 7, 8, 9, 10, 15, 16 }  -- head, shoulders, chest, waist, legs, feet, wrists, hands, back, main hand

local NAT_NPC_ID    = 12919   -- Nat Pagle, Dustwallow Marsh
local HOGGER_NPC_ID = 448     -- Hogger, Elwynn Forest
local FOOD_SPELL    = 433     -- "Food": every bread, fish and cheese shares its name
-- Capital cities, as map IDs of the classic client and of the modern one.
local CAPITAL_MAPS = {
    [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true,
    [84] = true, [85] = true, [87] = true, [88] = true, [89] = true, [90] = true,
}
-- The game's red error messages each tale listens for, by the name of the game's own string.
local ERROR_STRINGS = {
    wrongWay   = { "ERR_BADATTACKFACING", "SPELL_FAILED_UNIT_NOT_INFRONT", "SPELL_FAILED_NOT_INFRONT" },
    outOfRange = { "ERR_OUT_OF_RANGE", "SPELL_FAILED_OUT_OF_RANGE", "ERR_BADATTACKPOS" },
    bagsFull   = { "ERR_INV_FULL", "ERR_BAG_FULL" },
    noMana     = { "ERR_OUT_OF_MANA" },
}
local ERROR_GAP      = 1      -- the same error counts at most once a second (key mashing, auto-attack)
local NEWS_DELAY     = 6      -- seconds to gather the tales of one moment into one guild message
local NEWS_MAX_IDS   = 12     -- tale ids in one guild message (addon messages are short)
local REMARK_GAP     = 180    -- seconds between two asides from Nat, whatever their kind
local REMARK_KIND_GAP = { DEATH = 600, DEATH_AGAIN = 600, FALL = 900, DROWN = 900, FISH = 900 }
local FISH_REMARK_CHANCE  = 0.08
local DEATH_REMARK_CHANCE = 0.35

local ACCOUNT_DEFAULTS = {
    announceGroup = true, announceGuild = false, share = true, tooltip = true,
    sound = true, natSpeaks = true, natRemarks = true, legacyComments = true, guildNews = true,
    showMinimap = true, minimapAngle = 225,
    cache = {}, journal = {},
}
local CHAR_DEFAULTS = {
    stats = {}, earned = {}, campSpots = {}, zoneIDs = {}, hugged = {}, recentDeaths = {},
    books = {}, lines = {},
}

------------------------------------------------------------------------
-- State
------------------------------------------------------------------------
local db, cdb
local lastAnnounce, lastQuery = 0, {}
local fallStart, lastFalling, airborne, fallHealth = nil, 0, false, nil
local aliveAt, lastFireHit = nil, -math.huge
local errorStats, lastError = {}, {}
local foodName
local catchUp = false        -- the first login's catch-up: those tales are not guild news
local awards = 0             -- tales earned this session (Nat's asides stay quiet after a new tale)
local lastRemark, lastRemarkKind = -math.huge, {}
local underwater, breathStoppedAt, atCamp = false, 0, false
local followStart, cinematicStart, lastResser
local repairCost = 0
local rollPattern, duelPatterns

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------
local function isSecret(v)
    return issecretvalue and issecretvalue(v) or false
end

local function copyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            copyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100" .. L.ADDON_NAME .. "|r " .. msg)
end
local Print = ns.Print

local function SendChat(msg, channel)
    local fn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    if fn then pcall(fn, msg, channel) end
end

-- Addon messages (prefix NatTales1), plain text:
--   Q                        "what is your score?" (whisper, answered with S)
--   S:points:tales[:deaths]  a player's score (group, guild, or whisper answer)
--   E:count:ID,ID,...        tales just earned, for the guild news
-- Received numbers are capped (MAX_*): they come from other clients and are
-- only displayed, never trusted further. Nothing is sent during a fight.
local function SendAddon(msg, channel, target)
    if C_ChatInfo and C_ChatInfo.SendAddonMessage then
        pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, channel, target)
    end
end

local function NormalizeName(name)
    if not name or isSecret(name) or name == "" then return nil end
    return Ambiguate(name, "none")
end

local function MyName()
    return NormalizeName(UnitName("player"))
end

-- The creature ID of a unit, from its GUID; nil for players or when the game hides it.
local function NpcID(unit)
    local guid = UnitGUID(unit)
    if not guid or isSecret(guid) then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

-- The player's health from 0 to 1, or nil when the game keeps it secret.
local function HealthFraction()
    local current, maximum = UnitHealth("player"), UnitHealthMax("player")
    if current == nil or maximum == nil or isSecret(current) or isSecret(maximum) or maximum <= 0 then return nil end
    return current / maximum
end

local function SpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(spellID) end
    if GetSpellInfo then return (GetSpellInfo(spellID)) end
end

-- Highest level that is grey to a player of this level, as the classic game works it out.
local function GreyLevel(level)
    if level <= 5 then return 0
    elseif level <= 39 then return level - math.floor(level / 10) - 5
    elseif level <= 59 then return level - math.floor(level / 5) - 1 end
    return level - 9
end

-- Turns a game format string such as "%s rolls %d (%d-%d)" or "%2$s has fled from %1$s"
-- into a Lua pattern, and the argument number of each capture.
local function FormatToPattern(fmt)
    if type(fmt) ~= "string" then return nil end
    local order, n = {}, 0
    local tmp = fmt:gsub("%%(%d?)%$?([sd])", function(pos, kind)
        n = n + 1
        order[n] = tonumber(pos) or n
        return kind == "d" and "\001" or "\002"
    end)
    tmp = tmp:gsub("[%(%)%.%+%-%*%?%[%]%^%$%%]", "%%%0")
    tmp = tmp:gsub("\001", "(%%d+)"):gsub("\002", "(.-)")
    return { pattern = "^" .. tmp .. "$", order = order }
end

local function MatchFormat(parsed, text)
    if not parsed then return nil end
    local caps = { text:match(parsed.pattern) }
    if #caps ~= #parsed.order then return nil end
    local args = {}
    for i, value in ipairs(caps) do args[parsed.order[i]] = value end
    return args
end

------------------------------------------------------------------------
-- Saved data and migrations
------------------------------------------------------------------------
-- Each entry upgrades saved data by one version. Data saved by 0.1 to 0.3 has no
-- schema number and counts as version 0. Never edit a past migration: add a new one.
local ACCOUNT_MIGRATIONS = {
    -- 1: scores cached from 0.2.1 and older carry no death count.
    [1] = function(data)
        for _, entry in pairs(data.cache) do
            if type(entry) == "table" then entry.deaths = entry.deaths or 0 end
        end
    end,
    -- 3: the "Nat's sound" option became "Nat speaks" (its own default).
    [3] = function(data)
        data.natSound = nil
    end,
}
local CHAR_MIGRATIONS = {
    -- 2: every earned tale stores the time it was earned (the journal sorts by it).
    [2] = function(data)
        for id, value in pairs(data.earned) do
            if type(value) ~= "number" then data.earned[id] = time() end
        end
    end,
}

local function Migrate(data, migrations)
    local from = tonumber(data.schema) or 0
    if from > SCHEMA then return end   -- saved by a newer version: leave it untouched
    for version = from + 1, SCHEMA do
        if migrations[version] then migrations[version](data) end
    end
    data.schema = SCHEMA
end

------------------------------------------------------------------------
-- Score and sharing
------------------------------------------------------------------------
function ns.Totals()
    local score, count = 0, 0
    for _, feat in ipairs(ns.Feats) do
        if cdb.earned[feat.id] then
            score = score + feat.points
            count = count + 1
        end
    end
    return score, count, #ns.Feats
end

local function ScoreMessage()
    local score, count = ns.Totals()
    return ("S:%d:%d:%d"):format(score, count, cdb.stats.deaths or 0)
end

-- Several tales can land at once: one score update, 5 s after the last change.
local broadcastPending = false
local function BroadcastScore()
    if not db.share or broadcastPending then return end
    broadcastPending = true
    C_Timer.After(5, function()
        broadcastPending = false
        if InCombatLockdown() then return end
        local msg = ScoreMessage()
        if IsInGuild() then SendAddon(msg, "GUILD") end
        if IsInRaid() then SendAddon(msg, "RAID") elseif IsInGroup() then SendAddon(msg, "PARTY") end
    end)
end

-- Returns true when the tale went to a chat channel the player also sees.
local function Announce(name, quip)
    local now = GetTime()
    if now - lastAnnounce < ANNOUNCE_GAP then return false end
    local msg = L.ANNOUNCE:format(name, quip)
    local sent = false
    if db.announceGroup and (IsInRaid() or IsInGroup()) then
        SendChat(msg, IsInRaid() and "RAID" or "PARTY")
        sent = true
    end
    if db.announceGuild and IsInGuild() then
        SendChat(msg, "GUILD")
        sent = true
    end
    if sent then lastAnnounce = now end
    return sent
end

-- Guild news: guildmates with the addon see your new tales in their chat, in their own
-- language. The tales of one moment travel in one message. Nothing goes out when your
-- score is private, or when your guild already gets the tale as a chat announcement.
local newsIDs, newsPending = {}, false
local function SendGuildNews()
    if InCombatLockdown() then C_Timer.After(10, SendGuildNews); return end
    newsPending = false
    local ids = newsIDs
    newsIDs = {}
    if #ids == 0 or not IsInGuild() then return end
    local list = {}
    for i = 1, math.min(#ids, NEWS_MAX_IDS) do list[i] = ids[i] end
    SendAddon(("E:%d:%s"):format(#ids, table.concat(list, ",")), "GUILD")
end

local function QueueGuildNews(feat)
    if catchUp or not db.share or db.announceGuild or not IsInGuild() then return end
    table.insert(newsIDs, feat.id)
    if newsPending then return end
    newsPending = true
    C_Timer.After(NEWS_DELAY, SendGuildNews)
end

local function ShowGuildNews(sender, count, list)
    if not db.guildNews then return end
    local names = {}
    for id in list:gmatch("[%w_]+") do
        local feat = ns.FeatByID[id]
        if feat then
            -- A secret stays a secret until you earn it yourself.
            local name = (feat.secret and not cdb.earned[id]) and L.SECRET_NAME or ns.FeatText(feat)
            table.insert(names, "|cffffd100[" .. name .. "]|r")
        end
    end
    if #names == 0 then return end
    count = math.max(count, #names)
    local who = ("|Hplayer:%s|h[%s]|h"):format(sender, Ambiguate(sender, "guild"))
    if count == 1 then
        Print(L.GUILD_NEWS_ONE:format(who, names[1]))
    else
        local shown = table.concat(names, ", ", 1, math.min(3, #names))
        if count > 3 then shown = shown .. ", ..." end
        Print(L.GUILD_NEWS_MANY:format(who, count, shown))
    end
end

------------------------------------------------------------------------
-- Nat's asides: now and then, a word about what just happened again.
------------------------------------------------------------------------
local function Remark(kind, chance)
    if not db.natRemarks then return end
    local lines = L.REMARKS and L.REMARKS[kind]
    if type(lines) ~= "table" or #lines == 0 then return end
    local now = GetTime()
    if now - lastRemark < REMARK_GAP then return end
    if now - (lastRemarkKind[kind] or -math.huge) < (REMARK_KIND_GAP[kind] or REMARK_GAP) then return end
    if chance and math.random() > chance then return end
    lastRemark, lastRemarkKind[kind] = now, now
    local line = lines[math.random(#lines)]
    if db.natSpeaks then ns.NatSaysText(line) else Print(L.QUOTE:format(line)) end
end
ns.Remark = Remark

------------------------------------------------------------------------
-- Earning tales
------------------------------------------------------------------------
local function Award(feat)
    if cdb.earned[feat.id] then return end
    cdb.earned[feat.id] = time()
    awards = awards + 1
    ns.PickLine(feat)
    ns.QueueTale(feat)
    QueueGuildNews(feat)
    local name, _, quip = ns.FeatText(feat)
    if not Announce(name, quip) then
        Print(L.QUOTE:format(quip) .. " |cffffd100(" .. name .. ")|r")
    end
    BroadcastScore()
    if ns.RefreshJournal then ns.RefreshJournal() end
end

local function CheckFeats()
    for _, feat in ipairs(ns.Feats) do
        if not cdb.earned[feat.id] then
            local ok = false
            if feat.stat then
                ok = (cdb.stats[feat.stat] or 0) >= feat.goal
            elseif feat.check then
                local success, result = pcall(feat.check, cdb)
                ok = success and result
            end
            if ok then Award(feat) end
        end
    end
end
ns.CheckFeats = CheckFeats

local function Inc(stat, amount)
    cdb.stats[stat] = (cdb.stats[stat] or 0) + (amount or 1)
    CheckFeats()
    if ns.OnStatChanged then ns.OnStatChanged() end   -- an open journal follows its progress bars
end

local function Trigger(id)
    local feat = ns.FeatByID[id]
    if feat and not cdb.earned[id] then
        Award(feat)
        CheckFeats()   -- a new tale can unlock a Legend tale
    end
end

------------------------------------------------------------------------
-- Trackers
------------------------------------------------------------------------
-- A jump only counts from the ground: pressing the jump key again in the air does
-- nothing in the game, so it counts for nothing here either. The short gap covers the
-- moment between the key press and the game seeing the character leave the ground.
local JUMP_GAP = 0.4
local lastJump = -math.huge
local function OnJump()
    if IsSwimming() or IsFlying() or IsFalling() or UnitOnTaxi("player") then return end
    local now = GetTime()
    if now - lastJump < JUMP_GAP then return end
    lastJump = now
    Inc("jumps")
end

local function OnEmote(token, target)
    if type(token) ~= "string" or isSecret(token) then return end
    token = token:upper()
    if (token == "DANCE" or token == "KISS") and not cdb.earned.CHARM_NPC
        and UnitExists("target") and not UnitIsPlayer("target") and not UnitPlayerControlled("target")
        and not UnitIsDeadOrGhost("target") then
        -- Aimed at the current target: no name given, or the target's own name.
        local name = UnitName("target")
        if type(target) ~= "string" or target == "" or isSecret(target) or (not isSecret(name) and target == name) then
            Trigger("CHARM_NPC")
        end
    end
    if token == "DANCE" then
        Inc("dances")
    elseif token == "CHICKEN" then
        Inc("chickens")
    elseif token == "HUG" then
        local who
        if type(target) == "string" and target ~= "" and not isSecret(target) then
            who = target
        elseif UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
            who = GetUnitName("target", true)
        end
        who = NormalizeName(who)
        if who and not cdb.hugged[who:lower()] then
            cdb.hugged[who:lower()] = true
            Inc("hugs")
        end
    end
end

-- A long fall that left you alive with almost no health: the fall did it, if your
-- health was a good deal higher when you left the ground.
local function CheckLanding(before)
    if UnitIsDeadOrGhost("player") then return end
    local after = HealthFraction()
    if before and after and after > 0 and after < 0.05 and before - after >= 0.1 then Trigger("SOFT_LANDING") end
end

-- Falling: when the current fall started and when we were last airborne.
local function FallTick()
    local now = GetTime()
    if IsFalling() then
        if not fallStart then fallStart, fallHealth = now, HealthFraction() end
        lastFalling, airborne = now, true
        return
    end
    if airborne then
        airborne = false
        if lastFalling - fallStart > 1.0 then   -- longer than a jump
            local before = fallHealth
            C_Timer.After(0.3, function() CheckLanding(before) end)
        end
    end
    if fallStart and now - lastFalling > 1.5 then fallStart = nil end
end

local function AllGearBroken()
    if not GetInventoryItemDurability then return false end
    local withDurability, broken = 0, 0
    for slot = 1, 18 do
        local current, maximum = GetInventoryItemDurability(slot)
        if maximum and maximum > 0 then
            withDurability = withDurability + 1
            if current == 0 then broken = broken + 1 end
        end
    end
    return withDurability >= 5 and broken == withDurability
end

-- Who killed you: we can only tell by your target, if you were still fighting it.
local function CheckKiller()
    if not UnitExists("target") or UnitIsPlayer("target") or UnitIsDeadOrGhost("target")
        or not UnitCanAttack("player", "target") then return end
    if NpcID("target") == HOGGER_NPC_ID then Trigger("HOGGER") end
    local level, mine = UnitLevel("target"), UnitLevel("player")
    if level and mine and not isSecret(level) and level > 0 and level <= GreyLevel(mine) then Trigger("GREY_KILLER") end
end

local function OnDeath()
    local now = GetTime()
    local awardsBefore = awards
    local fell = fallStart and (lastFalling - fallStart) > 1.0 and now - lastFalling < 1.0
    local drowned = underwater or now - breathStoppedAt < 2
    Inc("deaths")
    -- Drowned: the breath bar was still running, or stopped a moment ago (the game may stop it first).
    if drowned then
        Inc("drownDeaths")
    elseif fell then
        Inc("fallDeaths")
    end
    local afk = UnitIsAFK("player")
    if afk and not isSecret(afk) then Trigger("AFK_DEATH") end
    if aliveAt and now - aliveAt < 10 then Trigger("QUICK_REDEATH") end
    aliveAt = nil
    CheckKiller()
    fallStart = nil
    underwater = false

    -- Same Player Casts Again I (2 deaths in 5 min) and II (3 in 10 min), in real time.
    local t = time()
    local recent = cdb.recentDeaths
    table.insert(recent, t)
    for i = #recent, 1, -1 do
        if t - recent[i] > 600 then table.remove(recent, i) end
    end
    local inFive = 0
    for _, d in ipairs(recent) do
        if t - d <= 300 then inFive = inFive + 1 end
    end
    if inFive >= 2 then Trigger("SAME_PLAYER") end
    if #recent >= 3 then Trigger("SAME_PLAYER_2") end

    if cdb.lastLevelUp and t - cdb.lastLevelUp <= 60 then Trigger("DING_DONG") end
    if AllGearBroken() then Trigger("ALL_RED") end

    -- Nothing new to tell? Nat may still have a word about it, once the tale is old news.
    if awards == awardsBefore then
        if drowned and cdb.earned.DROWN1 then Remark("DROWN")
        elseif fell and cdb.earned.FALL1 then Remark("FALL")
        elseif #recent >= 3 then Remark("DEATH_AGAIN")
        else Remark("DEATH", DEATH_REMARK_CHANCE) end
    end
end

-- Zones: count distinct zone-level maps (walks up from sub-zones and cities).
local function CurrentZoneMapID()
    local mapID = C_Map.GetBestMapForUnit("player")
    while mapID do
        local info = C_Map.GetMapInfo(mapID)
        if not info then return nil end
        if info.mapType == Enum.UIMapType.Zone then return mapID end
        if info.mapType and info.mapType < Enum.UIMapType.Zone then return nil end
        mapID = info.parentMapID
    end
end

local function CheckZone()
    local ok, mapID = pcall(CurrentZoneMapID)
    if ok and mapID and not cdb.zoneIDs[mapID] then
        cdb.zoneIDs[mapID] = true
        Inc("zones")
    end
end

-- Campfires: one per spot and per day, counted when you sit by the fire.
local function SittingByFire()
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return false end
    for _, spellID in ipairs(CAMP_AURAS) do
        if C_UnitAuras.GetPlayerAuraBySpellID(spellID) then return true end
    end
    return false
end

local function CheckCamp()
    if InCombatLockdown() then return end
    local ok, present = pcall(SittingByFire)
    present = ok and present
    if present and not atCamp then
        local mapID = C_Map.GetBestMapForUnit("player")
        local pos = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
        if pos then
            local x, y = pos:GetXY()
            local key = ("%d:%d:%d:%s"):format(mapID, math.floor(x * 200), math.floor(y * 200), date("%Y%m%d"))
            if not cdb.campSpots[key] then
                cdb.campSpots[key] = true
                Inc("camps")
            end
        end
    end
    atCamp = present
end

local function CheckNaked()
    if InCombatLockdown() or UnitLevel("player") < 5 then return end
    for _, slot in ipairs(NAKED_SLOTS) do
        if GetInventoryItemID("player", slot) then return end
    end
    Trigger("NAKED")
end

local function CheckFullLog()
    if not (C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetMaxNumQuestsCanAccept) then return end
    local _, numQuests = C_QuestLog.GetNumQuestLogEntries()
    local maxQuests = C_QuestLog.GetMaxNumQuestsCanAccept()
    if numQuests and maxQuests and maxQuests > 0 and numQuests >= maxQuests then
        Trigger("FULL_LOG")
    end
end

local function CheckRested()
    local rested = GetXPExhaustion and GetXPExhaustion()
    local levelXP = UnitXPMax("player")
    if rested and levelXP and levelXP > 0 and rested >= levelXP then
        Trigger("WELL_RESTED")
    end
end

local function UpdateRepairCost()
    if GetRepairAllCost and CanMerchantRepair and CanMerchantRepair() then
        repairCost = GetRepairAllCost() or 0
    end
end

local function OnSystemMessage(text)
    if type(text) ~= "string" or isSecret(text) then return end
    local me = MyName()

    local roll = MatchFormat(rollPattern, text)
    if roll and NormalizeName(roll[1]) == me and tonumber(roll[3]) == 1 and tonumber(roll[4]) == 100 then
        local value = tonumber(roll[2])
        if value == 1 then Trigger("ROLL_1") elseif value == 100 then Trigger("ROLL_100") end
        return
    end

    for _, parsed in ipairs(duelPatterns) do
        local duel = MatchFormat(parsed, text)
        if duel and NormalizeName(duel[2]) == me then   -- argument 2 is the loser
            Inc("duelLosses")
            return
        end
    end
end

local function OnLegacyChallenge(achievementID, alreadyEarned)
    if alreadyEarned then return end
    local firstOne = not cdb.earned.LEGACY1
    Trigger("LEGACY1")
    if db.legacyComments and not firstOne then
        -- A moment after the game's own banner, so the two don't land together.
        C_Timer.After(2, function()
            local quips = L.LEGACY_QUIPS
            local quip = quips[math.random(#quips)]
            if db.natSpeaks then ns.NatSaysText(quip) else Print(L.QUOTE:format(quip)) end
        end)
    end
end

-- The game's red error messages, learned from its own strings at login.
local function LearnErrors()
    for stat, names in pairs(ERROR_STRINGS) do
        for _, name in ipairs(names) do
            local text = _G[name]
            if type(text) == "string" and text ~= "" then errorStats[text] = stat end
        end
    end
end

local function OnUIError(errorType, message)
    if type(message) ~= "string" or isSecret(message) then return end
    local stat = errorStats[message]
    if not stat then return end
    local now = GetTime()
    if now - (lastError[stat] or -math.huge) < ERROR_GAP then return end
    lastError[stat] = now
    Inc(stat)
end

-- The world map: Blizzard_WorldMap may load after us.
local mapHooked = false
local function HookWorldMap()
    if mapHooked or not WorldMapFrame then return end
    mapHooked = true
    WorldMapFrame:HookScript("OnShow", function() Inc("mapOpens") end)
end

local function InCapital()
    local mapID = C_Map.GetBestMapForUnit("player")
    for _ = 1, 5 do
        if not mapID then return false end
        if CAPITAL_MAPS[mapID] then return true end
        local info = C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID
    end
    return false
end

local function CheckNat(unit)
    if not cdb.earned.VISIT_NAT and NpcID(unit) == NAT_NPC_ID then Trigger("VISIT_NAT") end
end

-- Fire damage outside of a fight: lava, or a campfire you walked into. Two hits in a row,
-- so a stray burning debuff does not count.
local function OnUnitCombat(unit, action, flagText, amount, schoolMask)
    if unit ~= "player" or isSecret(action) or isSecret(schoolMask) then return end
    if action ~= "WOUND" or schoolMask ~= 4 or cdb.earned.HOT_FEET then return end
    if UnitAffectingCombat("player") then return end
    local now = GetTime()
    if now - lastFireHit <= 3 then Trigger("HOT_FEET") end
    lastFireHit = now
end

-- Every 10 seconds: idling, following, the time of day, the session length.
local function SlowTick()
    if UnitIsAFK("player") and IsResting() then Inc("afkCitySeconds", 10) end
    if followStart and GetTime() - followStart >= 300 then Trigger("FOLLOWER") end
    local hour = tonumber(date("%H"))
    if hour and hour >= 3 and hour < 5 then Trigger("NIGHT_OWL") end
    if cdb.sessionStart and time() - cdb.sessionStart >= 6 * 3600 then Trigger("MARATHON") end
end

------------------------------------------------------------------------
-- Tooltip and score exchange
------------------------------------------------------------------------
local function TooltipText(score, deaths)
    local fmt = (deaths == 1) and L.TOOLTIP_LINE_ONE or L.TOOLTIP_LINE
    return fmt:format(score, deaths or 0)
end

local function AddTooltipLine(tooltip)
    if tooltip ~= GameTooltip or not db.tooltip then return end
    local _, unit = tooltip:GetUnit()
    if not unit or isSecret(unit) or not UnitIsPlayer(unit) then return end

    if UnitIsUnit(unit, "player") then
        local score = ns.Totals()
        tooltip:AddLine(TooltipText(score, cdb.stats.deaths or 0), 1, 0.82, 0)
        return
    end

    if UnitFactionGroup(unit) ~= UnitFactionGroup("player") then return end
    local fullName = GetUnitName(unit, true)
    local key = NormalizeName(fullName)
    if not key then return end

    local entry = db.cache[key]
    if entry and time() - entry.t < CACHE_TTL then
        tooltip:AddLine(TooltipText(entry.score, entry.deaths), 1, 0.82, 0)
    elseif not InCombatLockdown() and (not lastQuery[key] or GetTime() - lastQuery[key] > QUERY_COOLDOWN) then
        lastQuery[key] = GetTime()
        SendAddon("Q", "WHISPER", fullName)
    end
end

local function OnAddonMessage(prefix, msg, channel, sender)
    if prefix ~= PREFIX or isSecret(msg) or isSecret(sender) then return end
    local who = NormalizeName(sender)
    if not who or who == MyName() then return end

    if msg == "Q" then
        if db.share and not InCombatLockdown() then
            SendAddon(ScoreMessage(), "WHISPER", sender)
        end
        return
    end

    local score, count, deaths = msg:match("^S:(%d+):(%d+):?(%d*)$")
    if score then
        score, count, deaths = tonumber(score), tonumber(count), tonumber(deaths) or 0
        if score <= MAX_POINTS and count <= MAX_TALES and deaths <= MAX_DEATHS then
            db.cache[who] = { score = score, count = count, deaths = deaths, t = time() }
        end
        return
    end

    local newCount, list = msg:match("^E:(%d+):([%w_,]+)$")
    if newCount and channel == "GUILD" and tonumber(newCount) <= MAX_TALES then
        ShowGuildNews(sender, tonumber(newCount), list)
    end
end

-- Drop cached scores older than a day, so the saved file does not grow forever.
local function PruneCache()
    local now = time()
    for name, entry in pairs(db.cache) do
        if type(entry) ~= "table" or not entry.t or now - entry.t > 86400 then db.cache[name] = nil end
    end
end

------------------------------------------------------------------------
-- /nat debug: the counters as they stand, and the tales closest to done.
------------------------------------------------------------------------
local function PrintDebug()
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = getMeta and getMeta(ADDON, "Version") or "?"
    local score, count, total = ns.Totals()
    Print(L.DEBUG_HEADER:format(version, cdb.schema or 0, count, total, score))

    local keys = {}
    for key, value in pairs(cdb.stats) do
        if type(value) == "number" and value > 0 then table.insert(keys, key) end
    end
    table.sort(keys)
    if #keys == 0 then
        Print(L.DEBUG_STATS .. " " .. L.DEBUG_NONE)
    else
        Print(L.DEBUG_STATS)
        local line = {}
        for i, key in ipairs(keys) do
            table.insert(line, key .. "=" .. cdb.stats[key])
            if #line == 6 or i == #keys then
                DEFAULT_CHAT_FRAME:AddMessage("  " .. table.concat(line, "  "))
                line = {}
            end
        end
    end

    local next = {}
    for _, feat in ipairs(ns.Feats) do
        if feat.stat and not cdb.earned[feat.id] and not feat.secret then
            table.insert(next, { feat = feat, ratio = (cdb.stats[feat.stat] or 0) / feat.goal })
        end
    end
    table.sort(next, function(a, b) return a.ratio > b.ratio end)
    if #next > 0 then
        Print(L.DEBUG_NEXT)
        for i = 1, math.min(5, #next) do
            local feat = next[i].feat
            DEFAULT_CHAT_FRAME:AddMessage(("  %s: %d / %d"):format((ns.FeatText(feat)), cdb.stats[feat.stat] or 0, feat.goal))
        end
    end
end

------------------------------------------------------------------------
-- Slash commands
------------------------------------------------------------------------
SLASH_NATSTALLTALES1 = "/nat"
SLASH_NATSTALLTALES2 = "/nattales"
SlashCmdList.NATSTALLTALES = function(input)
    local cmd = strtrim(input or ""):lower()
    if cmd == "" or cmd == "journal" then
        ns.ToggleJournal()
    elseif cmd == "options" or cmd == "config" then
        ns.OpenOptions()
    elseif cmd == "test" then
        ns.ShowSampleTales()
    elseif cmd == "debug" then
        PrintDebug()
    elseif cmd == "minimap" then
        ns.SetOption("showMinimap", not db.showMinimap)
        ns.UpdateMinimapButton()
        Print(db.showMinimap and L.MINIMAP_SHOWN or L.MINIMAP_HIDDEN)
    else
        for _, line in ipairs(L.HELP) do Print(line) end
    end
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")

local handlers = {}

function handlers.ADDON_LOADED(self, name)
    if name == "Blizzard_WorldMap" then HookWorldMap(); return end
    if name ~= ADDON then return end
    NatsTallTalesDB = NatsTallTalesDB or {}
    NatsTallTalesCharDB = NatsTallTalesCharDB or {}
    db, cdb = NatsTallTalesDB, NatsTallTalesCharDB
    copyDefaults(ACCOUNT_DEFAULTS, db)
    copyDefaults(CHAR_DEFAULTS, cdb)
    Migrate(db, ACCOUNT_MIGRATIONS)
    Migrate(cdb, CHAR_MIGRATIONS)
    ns.db, ns.cdb = db, cdb
    PruneCache()
end

function handlers.PLAYER_LOGIN(self)
    local firstRun = not cdb.installLevel
    if firstRun then
        cdb.installLevel = UnitLevel("player")
        -- Start from the game's own "Total deaths" statistic (ID 60) when it is available.
        if GetStatistic then
            local ok, value = pcall(GetStatistic, 60)
            local past = ok and tonumber(value)
            if past and past > (cdb.stats.deaths or 0) then cdb.stats.deaths = past end
        end
    end

    rollPattern = FormatToPattern(RANDOM_ROLL_RESULT)
    duelPatterns = {}
    for _, fmt in ipairs({ DUEL_WINNER_KNOCKOUT, DUEL_WINNER_RETREAT }) do
        local parsed = FormatToPattern(fmt)
        if parsed then table.insert(duelPatterns, parsed) end
    end

    local function LearnHearthstone()
        if C_Item and C_Item.GetItemSpell then
            local _, spellID = C_Item.GetItemSpell(HEARTHSTONE_ITEM)
            if spellID then hearthSpells[spellID] = true end
        end
    end
    LearnHearthstone()
    C_Timer.After(10, LearnHearthstone)   -- item data may not be cached at login
    LearnErrors()
    foodName = SpellName(FOOD_SPELL)
    HookWorldMap()

    ns.InitAlerts()
    ns.InitOptions()
    ns.InitMinimap()

    hooksecurefunc("JumpOrAscendStart", OnJump)
    if C_ChatInfo and C_ChatInfo.PerformEmote then hooksecurefunc(C_ChatInfo, "PerformEmote", OnEmote) end
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX) end
    if RetrieveCorpse then hooksecurefunc("RetrieveCorpse", function() Inc("ghostRuns") end) end
    if AcceptResurrect then
        hooksecurefunc("AcceptResurrect", function()
            local who = NormalizeName(lastResser)
            if who and not UnitInParty(who) and not UnitInRaid(who) then Trigger("SAVED_BY_STRANGER") end
            lastResser = nil
        end)
    end
    if C_PlayerInteractionManager and C_PlayerInteractionManager.ConfirmationInteraction then
        hooksecurefunc(C_PlayerInteractionManager, "ConfirmationInteraction", function(interactionType)
            if interactionType == Enum.PlayerInteractionType.SpiritHealer then
                Inc("spiritRes")
            elseif interactionType == Enum.PlayerInteractionType.Binder then
                Inc("binds")
            end
        end)
    end
    if RollOnLoot then
        hooksecurefunc("RollOnLoot", function(_, rollType) if rollType == 1 then Inc("needs") end end)
    end
    if RepairAllItems then
        hooksecurefunc("RepairAllItems", function()
            if repairCost >= 100000 then Trigger("SALTY_BILL") end
        end)
    end
    if BuybackItem then hooksecurefunc("BuybackItem", function() Inc("buybacks") end) end
    if TakeTaxiNode then hooksecurefunc("TakeTaxiNode", function() Inc("taxis") end) end
    if C_QuestLog.AbandonQuest then hooksecurefunc(C_QuestLog, "AbandonQuest", function() Inc("abandons") end) end

    if TooltipDataProcessor and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
            pcall(AddTooltipLine, tooltip)
        end)
    end

    C_Timer.NewTicker(0.1, FallTick)
    C_Timer.NewTicker(10, SlowTick)

    for _, event in ipairs({
        "PLAYER_ENTERING_WORLD", "PLAYER_DEAD", "PLAYER_LEVEL_UP", "PLAYER_MONEY", "PLAYER_REGEN_ENABLED",
        "CHAT_MSG_ADDON", "CHAT_MSG_SYSTEM", "GROUP_ROSTER_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED",
        "ZONE_CHANGED_NEW_AREA", "LOOT_OPENED", "MIRROR_TIMER_START", "MIRROR_TIMER_STOP",
        "RESURRECT_REQUEST", "MAIL_SEND_SUCCESS", "AUTOFOLLOW_BEGIN", "AUTOFOLLOW_END",
        "PLAYER_EQUIPMENT_CHANGED", "MERCHANT_SHOW", "UPDATE_INVENTORY_DURABILITY", "BARBER_SHOP_OPEN",
        "CINEMATIC_START", "CINEMATIC_STOP", "UPDATE_EXHAUSTION", "ACHIEVEMENT_EARNED",
        "UI_ERROR_MESSAGE", "ITEM_TEXT_BEGIN", "PLAYER_ALIVE", "PLAYER_UNGHOST",
        "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT",
    }) do
        self:RegisterEvent(event)
    end
    self:RegisterUnitEvent("UNIT_AURA", "player")
    self:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    self:RegisterUnitEvent("UNIT_COMBAT", "player")

    -- First run: every tale already earned pops up, one after another. On purpose.
    -- They are old news for the guild, though.
    catchUp = firstRun
    CheckZone()
    CheckCamp()
    CheckFeats()
    catchUp = false
    if firstRun then
        local score, count = ns.Totals()
        Print(L.FIRST_RUN:format(count, score))
    end
end

function handlers.PLAYER_ENTERING_WORLD(self, isInitialLogin)
    if isInitialLogin or not cdb.sessionStart then
        cdb.sessionStart = time()
        CheckRested()
    end
end

function handlers.PLAYER_DEAD() OnDeath() end

function handlers.PLAYER_LEVEL_UP()
    cdb.lastLevelUp = time()
    C_Timer.After(1, CheckFeats)   -- UnitLevel updates slightly after the event
end

function handlers.PLAYER_MONEY() CheckFeats() end
function handlers.PLAYER_REGEN_ENABLED() CheckCamp() end
-- Auras change all the time: only look when one was added or removed.
function handlers.UNIT_AURA(self, unit, info)
    if type(info) == "table" and not info.isFullUpdate and not info.addedAuras and not info.removedAuraInstanceIDs then return end
    CheckCamp()
end
function handlers.CHAT_MSG_ADDON(self, ...) OnAddonMessage(...) end
function handlers.CHAT_MSG_SYSTEM(self, text) OnSystemMessage(text) end

function handlers.GROUP_ROSTER_UPDATE(self)
    -- Fires often: share at most once every 30 s, and only when someone joined.
    local size = GetNumGroupMembers()
    if size > (self.lastSize or 0) and GetTime() - (self.lastRosterShare or 0) > 30 then
        self.lastRosterShare = GetTime()
        BroadcastScore()
    end
    self.lastSize = size
end

function handlers.QUEST_TURNED_IN() Inc("quests") end
function handlers.QUEST_ACCEPTED() C_Timer.After(0.5, CheckFullLog) end
function handlers.ZONE_CHANGED_NEW_AREA() CheckZone() end

function handlers.LOOT_OPENED()
    if not (IsFishingLoot and IsFishingLoot()) then return end
    local awardsBefore = awards
    Inc("fish")
    if not cdb.earned.FISH_CAPITAL and InCapital() then Trigger("FISH_CAPITAL") end
    -- Now and then, Nat has a word while you fish (never on top of a new tale).
    if awards == awardsBefore and cdb.earned.FISH1 then Remark("FISH", FISH_REMARK_CHANCE) end
end

function handlers.MIRROR_TIMER_START(self, timer)
    if timer == "BREATH" then underwater = true
    elseif timer == "EXHAUSTION" then Trigger("FATIGUE") end   -- swum too far out to sea
end
function handlers.MIRROR_TIMER_STOP(self, timer)
    if timer == "BREATH" and underwater then
        underwater = false
        breathStoppedAt = GetTime()
    end
end
function handlers.RESURRECT_REQUEST(self, inviter) lastResser = inviter end
function handlers.MAIL_SEND_SUCCESS() Inc("mails") end
function handlers.AUTOFOLLOW_BEGIN() followStart = GetTime() end

function handlers.AUTOFOLLOW_END()
    if followStart and GetTime() - followStart >= 300 then Trigger("FOLLOWER") end
    followStart = nil
end

function handlers.PLAYER_EQUIPMENT_CHANGED() C_Timer.After(0.2, CheckNaked) end
function handlers.MERCHANT_SHOW() UpdateRepairCost() end
function handlers.UPDATE_INVENTORY_DURABILITY() UpdateRepairCost() end
function handlers.BARBER_SHOP_OPEN() Inc("barbers") end
function handlers.CINEMATIC_START() cinematicStart = GetTime() end

function handlers.CINEMATIC_STOP()
    if cinematicStart and GetTime() - cinematicStart < 5 then Trigger("IMPATIENT") end
    cinematicStart = nil
end

function handlers.UPDATE_EXHAUSTION() CheckRested() end
function handlers.ACHIEVEMENT_EARNED(self, ...) OnLegacyChallenge(...) end

function handlers.UNIT_SPELLCAST_SUCCEEDED(self, unit, castGUID, spellID)
    if isSecret(spellID) then return end
    if hearthSpells[spellID] then Inc("hearths"); return end
    -- Eating with full health: the "Food" spell, whatever the food.
    if foodName and SpellName(spellID) == foodName then
        local health = HealthFraction()
        if health and health >= 1 then Inc("snacks") end
    end
end

function handlers.UI_ERROR_MESSAGE(self, ...) OnUIError(...) end
function handlers.UNIT_COMBAT(self, ...) OnUnitCombat(...) end

function handlers.ITEM_TEXT_BEGIN()
    local title = ItemTextGetItem and ItemTextGetItem()
    if type(title) ~= "string" or isSecret(title) or title == "" or cdb.books[title] then return end
    cdb.books[title] = true
    Inc("books")
end

-- Back among the living (not a ghost): the clock for "Express Return" starts.
function handlers.PLAYER_ALIVE() if not UnitIsDeadOrGhost("player") then aliveAt = GetTime() end end
function handlers.PLAYER_UNGHOST() aliveAt = GetTime() end
function handlers.PLAYER_TARGET_CHANGED() CheckNat("target") end
function handlers.UPDATE_MOUSEOVER_UNIT() CheckNat("mouseover") end

events:SetScript("OnEvent", function(self, event, ...)
    local handler = handlers[event]
    if handler then handler(self, ...) end
end)
