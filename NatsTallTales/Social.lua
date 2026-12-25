-- Nat's Tall Tales - Social: the score shared with others, chat announcements, guild news, tooltips

local ADDON, ns = ...
local L = ns.L
local Print, isSecret, SendChat, SendAddon = ns.Print, ns.isSecret, ns.SendChat, ns.SendAddon -- Util.lua
local NormalizeName, FullName, GroupChannel = ns.NormalizeName, ns.FullName, ns.GroupChannel
local PREFIX = ns.ADDON_PREFIX

local QUERY_COOLDOWN = 120    -- seconds between two score requests to the same player
local CACHE_TTL      = 600    -- seconds a received score stays valid
local ANNOUNCE_GAP   = 30     -- minimum seconds between two chat announcements
-- Upper bounds for numbers received from other players. Far above anything
-- reachable, so that later versions with more tales are never refused.
local MAX_POINTS     = 99999
local MAX_TALES      = 999
local MAX_DEATHS     = 9999999
local NEWS_DELAY     = 6      -- seconds to gather the tales of one moment into one guild message
local NEWS_MAX_IDS   = 12     -- tale ids in one guild message (addon messages are short)

local lastAnnounce, lastQuery = 0, {}
local handlers = ns.handlers -- Core.lua

------------------------------------------------------------------------
-- Score and sharing
------------------------------------------------------------------------
function ns.Totals()
    local score, count = 0, 0
    for _, feat in ipairs(ns.Feats) do
        if ns.cdb.earned[feat.id] then
            score = score + feat.points
            count = count + 1
        end
    end
    return score, count, #ns.Feats
end

local function ScoreMessage()
    local score, count = ns.Totals()
    return ("S:%d:%d:%d"):format(score, count, ns.cdb.stats.deaths or 0)
end

-- Several tales can land at once: one score update, 5 s after the first. A fight delays it.
local broadcastPending = false
local function SendScore()
    if InCombatLockdown() then C_Timer.After(10, SendScore); return end
    broadcastPending = false
    if not ns.db.share then return end
    local msg = ScoreMessage()
    if IsInGuild() then SendAddon(msg, "GUILD") end
    local group = GroupChannel()
    if group then SendAddon(msg, group) end
end

local function BroadcastScore()
    if not ns.db.share or broadcastPending then return end
    broadcastPending = true
    C_Timer.After(5, SendScore)
end

-- Returns true when the tale went to a chat channel the player also sees.
local function Announce(name, quip)
    local now = GetTime()
    if now - lastAnnounce < ANNOUNCE_GAP then return false end
    local msg = L.ANNOUNCE:format(name, quip)
    local sent, group = false, ns.db.announceGroup and GroupChannel()
    if group then sent = SendChat(msg, group) end
    if ns.db.announceGuild and IsInGuild() then sent = SendChat(msg, "GUILD") or sent end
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
    if ns.catchUp or not ns.db.share or ns.db.announceGuild or not IsInGuild() then return end
    table.insert(newsIDs, feat.id)
    if newsPending then return end
    newsPending = true
    C_Timer.After(NEWS_DELAY, SendGuildNews)
end

-- A guildmate's new tales, in your chat. Ids unknown to this version are left out.
local function ShowGuildNews(sender, count, list)
    if not ns.db.guildNews then return end
    local names = {}
    for id in list:gmatch("[%w_]+") do
        local feat = ns.FeatByID[id]
        if feat then
            -- A secret stays a secret until you earn it yourself.
            local name = (feat.secret and not ns.cdb.earned[id]) and L.SECRET_NAME or ns.FeatText(feat)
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
-- Tooltip and score exchange
------------------------------------------------------------------------
local function TooltipText(score, deaths)
    local fmt = (deaths == 1) and L.TOOLTIP_LINE_ONE or L.TOOLTIP_LINE
    return fmt:format(score, deaths or 0)
end

-- The score in a player's tooltip: the one received lately, or else asked for now.
local function AddTooltipLine(tooltip)
    if tooltip ~= GameTooltip or not ns.db.tooltip then return end
    local _, unit = tooltip:GetUnit()
    if isSecret(unit) or not unit or not UnitIsPlayer(unit) then return end

    local isMe = UnitIsUnit(unit, "player")
    if isSecret(isMe) then return end
    if isMe then
        local score = ns.Totals()
        tooltip:AddLine(TooltipText(score, ns.cdb.stats.deaths or 0), 1, 0.82, 0)
        return
    end

    if UnitFactionGroup(unit) ~= UnitFactionGroup("player") then return end
    local key = FullName(unit)
    if not key then return end

    local entry = ns.db.cache[key]
    if entry and time() - entry.t < CACHE_TTL then
        tooltip:AddLine(TooltipText(entry.score, entry.deaths), 1, 0.82, 0)
    elseif not InCombatLockdown() and (not lastQuery[key] or GetTime() - lastQuery[key] > QUERY_COOLDOWN) then
        lastQuery[key] = GetTime()
        SendAddon("Q", "WHISPER", key)
    end
end

-- Messages of other clients, in the format of Util.lua. Anything else is ignored.
local function OnAddonMessage(prefix, msg, channel, sender)
    if prefix ~= PREFIX or isSecret(msg) or isSecret(sender) then return end
    local who = NormalizeName(sender)
    if not who or who == FullName("player") then return end

    if msg == "Q" then
        if ns.db.share and not InCombatLockdown() then
            SendAddon(ScoreMessage(), "WHISPER", sender)
        end
        return
    end

    local score, count, deaths = msg:match("^S:(%d+):(%d+):?(%d*)$")
    if score then
        score, count, deaths = tonumber(score), tonumber(count), tonumber(deaths) or 0
        if score <= MAX_POINTS and count <= MAX_TALES and deaths <= MAX_DEATHS then
            ns.db.cache[who] = { score = score, count = count, deaths = deaths, t = time() }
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
    for name, entry in pairs(ns.db.cache) do
        if type(entry) ~= "table" or not entry.t or now - entry.t > 86400 then ns.db.cache[name] = nil end
    end
end

function handlers.CHAT_MSG_ADDON(self, ...) OnAddonMessage(...) end
function handlers.GROUP_ROSTER_UPDATE(self)
    -- Fires often: share at most once every 30 s, and only when someone joined.
    local size = GetNumGroupMembers()
    if size > (self.lastSize or 0) and GetTime() - (self.lastRosterShare or 0) > 30 then
        self.lastRosterShare = GetTime()
        BroadcastScore()
    end
    self.lastSize = size
end

-- At login (Core.lua): the addon channel and the line in players' tooltips.
function ns.InitSocial()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX) end
    if TooltipDataProcessor and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
            pcall(AddTooltipLine, tooltip)
        end)
    end
end

ns.BroadcastScore, ns.Announce, ns.QueueGuildNews, ns.PruneCache = BroadcastScore, Announce, QueueGuildNews, PruneCache
