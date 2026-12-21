-- Nat's Tall Tales - Core: saved data, earning tales, /nat and the events

local ADDON, ns = ...
local L = ns.L
local Print, copyDefaults = ns.Print, ns.copyDefaults -- Util.lua

------------------------------------------------------------------------
-- Constants
------------------------------------------------------------------------
local SCHEMA         = 3      -- saved data layout, see MIGRATIONS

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
local awards = 0             -- tales earned this session (Nat's asides stay quiet after a new tale)
-- ns.catchUp: the first login's catch-up is running; those tales are not guild news.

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
-- Earning tales
------------------------------------------------------------------------
local function Award(feat)
    if cdb.earned[feat.id] then return end
    cdb.earned[feat.id] = time()
    awards = awards + 1
    ns.PickLine(feat)
    ns.QueueTale(feat)
    ns.QueueGuildNews(feat)
    local name, _, quip = ns.FeatText(feat)
    if not ns.Announce(name, quip) then
        Print(L.QUOTE:format(quip) .. " |cffffd100(" .. name .. ")|r")
    end
    ns.BroadcastScore()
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

-- Tales earned since login (Trackers.lua: an aside never comes on top of a new tale).
function ns.SessionAwards() return awards end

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
ns.Inc, ns.Trigger = Inc, Trigger -- Trackers.lua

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
ns.handlers = handlers -- Social.lua and Trackers.lua add theirs

function handlers.ADDON_LOADED(self, name)
    if name == "Blizzard_WorldMap" then ns.HookWorldMap(); return end
    if name ~= ADDON then return end
    NatsTallTalesDB = NatsTallTalesDB or {}
    NatsTallTalesCharDB = NatsTallTalesCharDB or {}
    db, cdb = NatsTallTalesDB, NatsTallTalesCharDB
    copyDefaults(ACCOUNT_DEFAULTS, db)
    copyDefaults(CHAR_DEFAULTS, cdb)
    Migrate(db, ACCOUNT_MIGRATIONS)
    Migrate(cdb, CHAR_MIGRATIONS)
    ns.db, ns.cdb = db, cdb
    ns.PruneCache()
end

-- Counters the game keeps itself, in its statistics, since the character was created
-- (IDs checked on the Forever client). At every login a counter that is behind its
-- statistic catches up: what you did before installing Nat's, or with the addon off,
-- counts too. A counter is never lowered.
local GAME_STATISTICS = {
    deaths = 60, drownDeaths = 112, fallDeaths = 114, quests = 98, abandons = 94,
    hearths = 353, taxis = 349, fish = 1518,
}

-- Returns true when a counter went up.
local function CatchUpWithGame()
    if not GetStatistic then return false end
    local raised = false
    for stat, id in pairs(GAME_STATISTICS) do
        local ok, value = pcall(GetStatistic, id)   -- "75", or "--" for nothing yet
        if ok and not ns.isSecret(value) and value ~= nil then
            local past = tonumber((tostring(value):gsub("%D", "")))
            if past and past > (cdb.stats[stat] or 0) then
                cdb.stats[stat] = past
                raised = true
            end
        end
    end
    return raised
end

function handlers.PLAYER_LOGIN(self)
    local firstRun = not cdb.installLevel
    if firstRun then cdb.installLevel = UnitLevel("player") end
    local caughtUp = CatchUpWithGame()

    ns.InitTrackers()
    ns.InitSocial()
    ns.InitAlerts()
    ns.InitOptions()
    ns.InitMinimap()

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

    -- First run, or counters that caught up with the game: every tale already earned
    -- pops up, one after another. On purpose. They are old news for the guild, though.
    ns.catchUp = firstRun or caughtUp
    ns.CheckZone()
    ns.CheckCamp()
    CheckFeats()
    ns.catchUp = false
    if firstRun then
        local score, count = ns.Totals()
        Print(L.FIRST_RUN:format(count, score))
    end
end

events:SetScript("OnEvent", function(self, event, ...)
    local handler = handlers[event]
    if handler then handler(self, ...) end
end)
