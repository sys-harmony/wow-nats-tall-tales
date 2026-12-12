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

ns.isSecret, ns.copyDefaults, ns.SendChat, ns.SendAddon = isSecret, copyDefaults, SendChat, SendAddon
ns.NormalizeName, ns.MyName, ns.NpcID, ns.HealthFraction = NormalizeName, MyName, NpcID, HealthFraction
ns.SpellName, ns.GreyLevel, ns.FormatToPattern, ns.MatchFormat = SpellName, GreyLevel, FormatToPattern, MatchFormat
