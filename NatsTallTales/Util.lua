-- Nat's Tall Tales - Util: small helpers every file uses (chat, addon messages, units, game strings)

local ADDON, ns = ...
local L = ns.L

local PREFIX = "NatTales1" -- addon messages
ns.ADDON_PREFIX = PREFIX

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

-- Returns whether the message left: the game locks chat down in some fights.
local function SendChat(msg, channel)
    local fn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    if not fn then return false end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return false end
    return (pcall(fn, msg, channel))
end

-- Chat type of the player's group, nil when solo. A group made by the game for an
-- instance or a battleground only hears INSTANCE_CHAT.
local function GroupChannel()
    if LE_PARTY_CATEGORY_INSTANCE and LE_PARTY_CATEGORY_HOME
        and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        return "INSTANCE_CHAT"
    end
    if IsInRaid() then return "RAID" end
    if IsInGroup() then return "PARTY" end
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

-- One form for a player's name, "First Surname": other forms ("First-Surname", a realm
-- after it) read the same. A first name alone stays as it is. nil when secret or empty.
local function NormalizeName(name)
    if isSecret(name) or not name or name == "" then return nil end
    local first, second = name:match("^([^ -]+)[ -]+([^ -]+)")
    if not first then return name end
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()
    return second == realm and first or first .. " " .. second
end

-- A unit's full name: on WoW Forever, UnitName gives the surname as its second value.
local function FullName(unit)
    local first, surname = UnitName(unit)
    if isSecret(first) or isSecret(surname) or not first then return nil end
    return NormalizeName(surname and surname ~= "" and first .. " " .. surname or first)
end

-- Is this name the player's? System messages may give the first name alone.
local function IsMe(name)
    name = NormalizeName(name)
    local me = FullName("player")
    return name ~= nil and me ~= nil and (name == me or name == me:match("^[^ ]+"))
end

-- The creature ID of a unit, from its GUID; nil for players or when the game hides it.
local function NpcID(unit)
    local guid = UnitGUID(unit)
    if isSecret(guid) or not guid then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

-- The player's health from 0 to 1, or nil when the game keeps it secret.
local function HealthFraction()
    local current, maximum = UnitHealth("player"), UnitHealthMax("player")
    if isSecret(current) or isSecret(maximum) or current == nil or maximum == nil or maximum <= 0 then return nil end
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

ns.isSecret, ns.copyDefaults, ns.SendChat, ns.SendAddon, ns.GroupChannel = isSecret, copyDefaults, SendChat, SendAddon, GroupChannel
ns.NormalizeName, ns.FullName, ns.IsMe, ns.NpcID, ns.HealthFraction = NormalizeName, FullName, IsMe, NpcID, HealthFraction
ns.SpellName, ns.GreyLevel, ns.FormatToPattern, ns.MatchFormat = SpellName, GreyLevel, FormatToPattern, MatchFormat
