-- Fake WoW client for smoke-testing Nat's Tall Tales outside the game.
-- Run it through tests/run.lua, which sets ADDON_DIR, TOC_FILES and LOCALE_UNDER_TEST.
-- It loads the add-on from its TOC, feeds it saved data from 0.3.0, fires game events
-- and checks that every tracker, banner, sound, Nat's talking head, the journal, the options
-- and the minimap button work.
local LOCALE = LOCALE_UNDER_TEST or "frFR"
local ADDON_DIR = ADDON_DIR
local log = {}
local lastPoint, natPoint
local function out(...) print(...) end

-- Universal mock: any field is another mock, any call returns a mock.
local Mock
local mockMeta = {}
mockMeta.__index = function(t, k) local m = Mock(); rawset(t, k, m); return m end
mockMeta.__call = function() return Mock() end
Mock = function(init) return setmetatable(init or {}, mockMeta) end

-- Frames: a mock with a few real behaviours.
local allFrames = {}
local function NewFrame(kind, name, parent, template)
    local f = Mock()
    rawset(f, "_scripts", {})
    rawset(f, "_shown", kind ~= "Frame" or true)
    rawset(f, "_text", "")
    rawset(f, "SetScript", function(self, s, fn) self._scripts[s] = fn end)
    rawset(f, "GetScript", function(self, s) return self._scripts[s] end)
    rawset(f, "HookScript", function(self, s, fn) self._scripts[s] = fn end)
    rawset(f, "Show", function(self) self._shown = true; if self._scripts.OnShow then self._scripts.OnShow(self) end end)
    rawset(f, "Hide", function(self) local was = self._shown; self._shown = false; if was and self._scripts.OnHide then self._scripts.OnHide(self) end end)
    rawset(f, "IsShown", function(self) return self._shown end)
    rawset(f, "SetShown", function(self, v) if v then self:Show() else self:Hide() end end)
    rawset(f, "SetText", function(self, t) self._text = t end)
    rawset(f, "GetText", function(self) return self._text end)
    rawset(f, "GetName", function() return name end)
    rawset(f, "GetRegions", function() return end)
    rawset(f, "RegisterEvent", function(self, e) self._events = self._events or {}; self._events[e] = true end)
    rawset(f, "RegisterUnitEvent", function(self, e) self._events = self._events or {}; self._events[e] = true end)
    rawset(f, "UnregisterEvent", function() end)
    rawset(f, "StartMoving", function() end)
    rawset(f, "StopMovingOrSizing", function() end)
    rawset(f, "SetPoint", function(self, p, rel, rp, x, y)
        if name == "NatsTallTalesMinimapButton" then lastPoint = { x = x, y = y } end
        if name == "NatsTallTalesNatFrame" then natPoint = { p = p, rel = rel, rp = rp } end
    end)
    if template == "SearchBoxTemplate" then rawset(f, "_text", "") end
    if name then _G[name] = f end
    table.insert(allFrames, f)
    if kind == "Frame" and template == "PortraitFrameTemplate" then rawset(f, "_shown", false) end
    return f
end
function CreateFrame(kind, name, parent, template) return NewFrame(kind, name, parent, template) end

UIParent = Mock(); GameTooltip = Mock(); UISpecialFrames = {}; tinsert = table.insert
local chatLines = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) table.insert(chatLines, m); out("CHAT: " .. m) end }
GameFontNormal, GameFontHighlight, GameFontNormalSmall = Mock(), Mock(), Mock()
HIGHLIGHT_FONT_COLOR = { GetRGB = function() return 1, 1, 1 end }
GRAY_FONT_COLOR = { GetRGB = function() return .5, .5, .5 end }
NORMAL_FONT_COLOR = Mock()
GameTooltip_SetTitle, GameTooltip_AddNormalLine, GameTooltip_AddBlankLineToTooltip = function() end, function() end, function() end
GameTooltip_AddColoredLine, GameTooltip_AddInstructionLine, GameTooltip_AddHighlightLine = function() end, function() end, function() end
SOUNDKIT = { UI_LEGENDARY_LOOT_TOAST = 1, FISHING_REEL_IN = 3407, ACHIEVEMENT_MENU_OPEN = 3, ACHIEVEMENT_MENU_CLOSE = 4, IG_MAINMENU_OPTION_CHECKBOX_ON = 5 }
local sounds = {}
function PlaySound(kit) table.insert(sounds, "kit:" .. tostring(kit)); return true end
function PlaySoundFile(f) table.insert(sounds, "file:" .. tostring(f)); return true end
function BreakUpLargeNumbers(n) return tostring(n) end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function GetLocale() return LOCALE end
-- Secret values. In combat the game hides part of what it hands addons: a
-- secret can be passed along or tested with issecretvalue, and nothing else
-- (comparing it, adding to it, indexing or joining it errors). Secret(v) makes
-- one; SECRET is a ready-made one. Tables that come with an event are secret
-- field by field in combat, all together: fire() fails when the addon read
-- fields of such a table without asking issecretvalue about any of them, since
-- testing one directly errors in the game (an "if" on a secret is the one
-- misuse only the game itself can see).
local secretMT, checkedSecrets = {}, setmetatable({}, { __mode = "k" })
local function misuse(op) return function() error("SECRET MISUSE: " .. op, 2) end end
for _, op in ipairs({ "index", "newindex", "call", "concat", "add", "sub", "mul", "div", "mod", "pow", "unm", "lt", "le", "eq" }) do
    secretMT["__" .. op] = misuse(op)
end
secretMT.__tostring = function() return "<secret>" end
function Secret(v)
    local s = setmetatable({}, secretMT)
    rawset(s, "\0v", v)
    return s
end
SECRET = Secret(nil)
function issecretvalue(v)
    local secret = type(v) == "table" and getmetatable(v) == secretMT
    if secret then checkedSecrets[v] = true end
    return secret
end
-- Hands an event to a frame as the game would: in combat, its tables secret.
function Dispatch(frame, event, ...)
    local n, args, reads = select("#", ...), { ... }, {}
    if InCombatLockdown() then
        for i = 1, n do
            local t = args[i]
            if type(t) == "table" and not issecretvalue(t) then
                args[i] = setmetatable({}, {
                    __index = function(_, k)
                        if t[k] == nil then return nil end
                        local secret = Secret(t[k])
                        reads[i] = reads[i] or {}
                        table.insert(reads[i], { k, secret })
                        return secret
                    end,
                    __newindex = misuse("newindex"),
                })
            end
        end
    end
    frame._scripts.OnEvent(frame, event, unpack(args, 1, n))
    for _, list in pairs(reads) do
        local fields, asked = {}, false
        for _, r in ipairs(list) do
            fields[#fields + 1] = tostring(r[1])
            asked = asked or checkedSecrets[r[2]] == true
        end
        if not asked then
            error(("SECRET MISUSE: %s: field %s read in combat without issecretvalue"):format(event, table.concat(fields, ", ")), 2)
        end
    end
end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function Mixin(o, ...) for _, m in ipairs({ ... }) do for k, v in pairs(m) do rawset(o, k, v) end end return o end
function IsModifiedClick() return false end
function strsplit(sep, str)
    local parts = {}
    for piece in (str .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do table.insert(parts, piece) end
    return unpack(parts)
end
-- Random numbers on demand: tests queue the next results; otherwise the first line of a
-- tale (1) and no chance-based aside (0.99).
local rolls = {}
math.random = function(m)
    local r = table.remove(rolls, 1)
    if r ~= nil then return r end
    if m then return 1 end
    return 0.99
end

-- Player state
local S = { level = 25, money = 50, swimming = false, falling = false, afk = false, resting = true,
            guild = true, inGroup = true, now = 1000, clock = 100000, hour = 14, rested = 0, xpMax = 1000,
            equipped = { [1] = 1, [3] = 1, [5] = 1 }, durability = {},
            health = 100, healthMax = 100, dead = false, target = nil }
-- S.target: nil, or { npc = true/false, guid = ..., level = ..., name = ..., dead = ... }
local function T(u) return (u == "target" or u == "mouseover") and S.target or nil end
function UnitLevel(u) local t = T(u); if t then return t.level or S.level end return S.level end
function UnitExists(u) return u == "player" or T(u) ~= nil end
function UnitGUID(u) local t = T(u); return t and t.guid or (u == "player" and "Player-1-0001" or nil) end
function UnitCanAttack(_, u) local t = T(u); return t ~= nil and t.npc == true end
function UnitIsDeadOrGhost(u) local t = T(u); if t then return t.dead == true end return S.dead end
function UnitPlayerControlled(u) local t = T(u); return t ~= nil and not t.npc end
function UnitHealth() return S.health end
function UnitHealthMax() return S.healthMax end
function UnitAffectingCombat() return S.combat == true end
function ItemTextGetItem() return S.bookTitle end
C_Spell = { GetSpellName = function(id) if id == 433 or id == 435 then return "Nourriture" end return "Autre sort" end }
C_AddOns = { GetAddOnMetadata = function() return "0.5.0" end }
ERR_BADATTACKFACING = "Vous êtes dans la mauvaise direction !"
SPELL_FAILED_UNIT_NOT_INFRONT = "La cible doit être devant vous."
ERR_OUT_OF_RANGE = "Hors de portée."
SPELL_FAILED_OUT_OF_RANGE = "Hors de portée"
ERR_INV_FULL = "L'inventaire est plein."
ERR_OUT_OF_MANA = "Pas assez de mana"
function GetMoney() return S.money end
function GetTime() return S.now + (timerClockRef and timerClockRef() or 0) end
function time() return S.clock end
function date(fmt, t)
    if fmt == "%H" then return string.format("%02d", S.hour) end
    return os.date(fmt, t or S.clock)
end
function IsSwimming() return S.swimming end
function IsFlying() return false end
function IsFalling() return S.falling end
function UnitOnTaxi() return false end
function UnitIsAFK() return S.afk end
function IsResting() return S.resting end
function InCombatLockdown() return S.combat == true end
function IsInGuild() return S.guild end
function IsInRaid() return false end
function IsInGroup() return S.inGroup end
function GetNumGroupMembers() return 2 end
function GetGuildInfo() return "Les Pêcheurs" end
function Ambiguate(n) return n end
function UnitName(u) if u == "player" then return "Moi" end local t = T(u); if t and t.name then return t.name end return "Bob" end
function GetUnitName(u) return u == "target" and "Alice" or "Bob" end
function UnitIsPlayer(u) local t = T(u); if t then return not t.npc end return true end
function UnitIsUnit(a, b) return a == b end
function UnitFactionGroup() return "Alliance" end
function UnitInParty(n) return n == "Copain" end
function UnitInRaid() return false end
function UnitXPMax() return S.xpMax end
function GetXPExhaustion() return S.rested end
function GetInventoryItemID(_, slot) return S.equipped[slot] end
function GetInventoryItemDurability(slot) local d = S.durability[slot]; if d then return d[1], d[2] end end
function IsFishingLoot() return true end
function CanMerchantRepair() return true end
local repairCost = 0
function GetRepairAllCost() return repairCost end
function GetStatistic(id) return id == 60 and "3" or "--" end
RANDOM_ROLL_RESULT = "%s obtient un %d (%d-%d)."
DUEL_WINNER_KNOCKOUT = "%1$s a vaincu %2$s lors d'un duel."
DUEL_WINNER_RETREAT = "%2$s s'est enfui face à %1$s lors d'un duel."
LEGENDARY_ITEM_LOOT_LABEL = "Légendaire"

local hooks = {}
addonSent = {}
function hooksecurefunc(a, b, c)
    if type(a) == "string" then hooks[a] = b else hooks[b] = c end
end
function JumpOrAscendStart() end
function RetrieveCorpse() end
function AcceptResurrect() end
function RollOnLoot() end
function RepairAllItems() end
function BuybackItem() end
function TakeTaxiNode() end
C_ChatInfo = {
    SendChatMessage = function(m, ch) out("SAY[" .. ch .. "]: " .. m) end,
    SendAddonMessage = function(p, m, ch) table.insert(addonSent, ch .. ":" .. m); out("ADDON[" .. ch .. "]: " .. m) end,
    RegisterAddonMessagePrefix = function() end,
    PerformEmote = function() end,
}
C_PlayerInteractionManager = { ConfirmationInteraction = function() end }
Enum = { UIMapType = { Zone = 3 }, TooltipDataType = { Unit = 2 }, PlayerInteractionType = { SpiritHealer = 7, Binder = 8 }, ItemQuality = { Legendary = 5 } }
C_QuestLog = { AbandonQuest = function() end, GetNumQuestLogEntries = function() return 25, S.quests or 20 end, GetMaxNumQuestsCanAccept = function() return 25 end }
local timers = {}
-- Timers run on a fake clock: advance(seconds) fires every timer that comes due, in order.
local pendingTimers, timerClock, timerSeq = {}, 0, 0
timerClockRef = function() return timerClock end
local function schedule(delay, fn)
    timerSeq = timerSeq + 1
    local t = { due = timerClock + delay, seq = timerSeq, fn = fn }
    function t:Cancel() self.cancelled = true end
    table.insert(pendingTimers, t)
    return t
end
C_Timer = { NewTicker = function(_, fn) table.insert(timers, fn) end,
            After = function(delay, fn) schedule(delay, fn) end,
            NewTimer = function(delay, fn) return schedule(delay, fn) end }
local function advance(seconds)
    local target = timerClock + seconds
    while true do
        local nextIndex
        for i, t in ipairs(pendingTimers) do
            if t.due <= target and (not nextIndex or t.due < pendingTimers[nextIndex].due
                or (t.due == pendingTimers[nextIndex].due and t.seq < pendingTimers[nextIndex].seq)) then
                nextIndex = i
            end
        end
        if not nextIndex then break end
        local t = table.remove(pendingTimers, nextIndex)
        timerClock = t.due
        if not t.cancelled then t.fn() end
    end
    timerClock = target
end
C_Texture = { GetAtlasInfo = function(atlas) if atlas:find("^TalkingHeads%-Neutral") then return { width = 1 } end end }
local auras = {}
C_UnitAuras = { GetPlayerAuraBySpellID = function(id) return auras[id] end }
local mapID = 1429
C_Map = { GetBestMapForUnit = function() return mapID end,
          GetMapInfo = function(id) return { mapType = 3, parentMapID = 13 } end,
          GetPlayerMapPosition = function() return { GetXY = function() return 0.4, 0.6 end } end }
C_Item = { GetItemSpell = function() return "Pierre de foyer", 8690 end }
TextureKitConstants = { UseAtlasSize = true }
ColorManager = { GetColorDataForItemQuality = function() return { r = 1, g = .5, b = 0 } end }
local tooltipHook
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) tooltipHook = fn end }
SlashCmdList = {}
Minimap = NewFrame("Frame", "Minimap")
WorldMapFrame = NewFrame("Frame", "WorldMapFrame")
rawset(WorldMapFrame, "_shown", false)
rawset(Minimap, "GetWidth", function() return 140 end); rawset(Minimap, "GetHeight", function() return 140 end)
rawset(Minimap, "GetCenter", function() return 1000, 700 end); rawset(Minimap, "GetEffectiveScale", function() return 1 end)
local minimapShape = "ROUND"
function GetMinimapShape() return minimapShape end
local cursorX, cursorY = 1000, 800
function GetCursorPosition() return cursorX, cursorY end

-- The game's achievement window loads on demand, and the achievement banner's
-- shield runs its code: without it, the game warns about AchievementShield_OnLoad.
local achievementUILoads = 0
function AchievementFrame_LoadUI()
  achievementUILoads = achievementUILoads + 1
  AchievementShield_OnLoad = function() end
  return true
end

-- Game alert system: calls the set-up function on a fresh mock banner right away.
local banners = {}
local bannerFrames = {}   -- the last banner frame shown for each tale
local lastHeader
local achievementsOnScreen = 0   -- what the mock achievement system reports as visible
local natSubSystem, anchorUpdates = nil, 0
AlertFrame = {
  GetJustification = function() return "CENTER" end,
  UpdateAnchors = function() anchorUpdates = anchorUpdates + 1 end,
  -- As in the game, the frame must be a ContainedAlertFrame (it is told its container).
  AddExternallyAnchoredSubSystem = function(self, frame)
      assert(rawget(frame, "SetAlertContainer"), "only a ContainedAlertFrame can join the alert chain")
      frame:SetAlertContainer(self)
      natSubSystem = { frame = frame }
      return natSubSystem
  end,
  SetSubSystemAnchorPriority = function(self, sys, priority) sys.priority = priority end,
  AddQueuedAlertFrameSubSystem = function(self, template, setUp, maxA, maxQ)
    local isAchievement = template:find("Achievement") ~= nil
    return {
      GetNumVisibleAlerts = function() return isAchievement and achievementsOnScreen or 0 end,
      GetNumQueuedAlerts = function() return 0 end,
      AddAlert = function(sys, feat)
        assert(not isAchievement or AchievementShield_OnLoad, "the achievement UI must load before an achievement banner")
        local frame = Mock()
        rawset(frame, "Unlocked", NewFrame("FontString"))
        -- The banner's exit: held while the game is told the outro is managed elsewhere.
        rawset(frame, "SetExternallyManagedOutroAnimation", function(self, v) rawset(self, "_held", v) end)
        rawset(frame, "IsMouseOver", function() return false end)
        bannerFrames[feat.id] = frame
        local ok, res = pcall(setUp, frame, feat)
        lastHeader = frame.Unlocked:GetText()
        if not ok then error(res) end
        table.insert(banners, template:gsub("NatsTallTales", ""):gsub("AlertTemplate", "") .. ":" .. feat.id)
      end }
  end }
AlertFrame_OnClick = function() return false end
AlertFrame_PauseOutAnimation, AlertFrame_ResumeOutAnimation = function() end, function() end
AlertFrame_PlayOutAnimation = function(frame) rawset(frame, "_leaving", true) end

-- Scroll box: keeps the data and runs the element initializers on mock frames.
local lastData
providerCalls = 0
function CreateDataProvider(t) return t end
ScrollBoxConstants = { RetainScrollPosition = true, AlignCenter = .5, NoScrollInterpolation = true }
function CreateScrollBoxListLinearView()
    local view = {}
    function view:SetElementFactory(fn) self.factory = fn end
    function view:SetElementExtentCalculator(fn) self.extent = fn end
    return view
end
ScrollUtil = { InitScrollBoxListWithScrollBar = function(box, bar, view)
    rawset(box, "SetDataProvider", function(self, data)
        providerCalls = providerCalls + 1
        lastData = data
        for _, d in ipairs(data) do
            view.factory(function(template, init)
                local frame = Mock()
                if template == "NatsTallTalesTaleTemplate" then
                    for k, v in pairs(NatsTallTalesTaleMixin) do rawset(frame, k, v) end
                    rawset(frame, "Label", NewFrame("FontString"))
                end
                init(frame, d)
                if template == "NatsTallTalesTaleTemplate" then d._label = frame.Label:GetText() end
            end, d)
            assert(view.extent(1, d) > 0)
        end
    end)
    rawset(box, "ScrollToElementDataByPredicate", function(self, pred)
        for _, d in ipairs(lastData) do if pred(d) then out("SCROLLED TO " .. d.feat.id) end end
    end)
end }

-- Settings API
local settingsCount = 0
Settings = {
    VarType = { Boolean = "boolean" },
    RegisterVerticalLayoutCategory = function(name) return { GetID = function() return 42 end }, { AddInitializer = function() end } end,
    RegisterAddOnSetting = function(cat, var, key, tbl, typ, name, default)
        assert(tbl[key] ~= nil, "setting " .. key .. " has no value"); settingsCount = settingsCount + 1
        local setting = {}
        function setting:SetValueChangedCallback(fn) self.cb = fn end
        function setting:SetValue(v) tbl[key] = v; if self.cb then self.cb(self, v) end end
        return setting
    end,
    CreateCheckbox = function() end,
    RegisterAddOnCategory = function() end,
    OpenToCategory = function(id) out("OPEN SETTINGS " .. id) end,
}
CreateSettingsButtonInitializer = function() return {} end
CreateSettingsListSectionHeaderInitializer = function() return {} end

------------------------------------------------------------------------
-- Load the add-on as the client would, from the TOC.
------------------------------------------------------------------------
local ns = {}
local natLines = {}      -- every line Nat said in his talking head
local natModelLoads = true
-- Stand-in for Nat.xml: the frame with its mixin, children and animations.
local function BuildNatFrame()
    local f = NewFrame("Button", "NatsTallTalesNatFrame")
    rawset(f, "_shown", false)
    Mixin(f, NatsTallTalesNatMixin)
    rawset(f, "Name", NewFrame("FontString"))
    local text = NewFrame("FontString")
    rawset(text, "SetText", function(self, t) self._text = t; table.insert(natLines, t) end)
    rawset(f, "Text", text)
    local model = NewFrame("PlayerModel")
    rawset(model, "GetModelFileID", function() return natModelLoads and 123456 or nil end)
    rawset(f, "Model", model)
    rawset(f, "Fallback", NewFrame("Frame"))
    rawset(f.Fallback, "_shown", false)
    local function anim(onPlay) return { Play = function() if onPlay then onPlay() end end, Stop = function() end } end
    rawset(f, "FadeIn", anim()); rawset(f, "Glows", anim())
    rawset(f, "FadeOut", anim(function() f:OnFadedOut() end))
    -- The ContainedAlertFrame intrinsic: knows its container, updates it when shown or hidden.
    if NAT_FRAME_TYPE == "ContainedAlertFrame" then
        rawset(f, "SetAlertContainer", function(self, c) self.alertContainer = c end)
        local function update(self) if rawget(self, "alertContainer") then self.alertContainer:UpdateAnchors() end end
        f:SetScript("OnShow", update)
        f:SetScript("OnHide", update)
    end
    f:OnLoad()
end
for _, line in ipairs(TOC_FILES) do
    if line:match("%.lua$") then
        local path = ADDON_DIR .. line:gsub("\\", "/")
        local chunk = assert(loadfile(path))
        chunk("NatsTallTales", ns)
    elseif line == "Nat.xml" then
        assert(NatsTallTalesNatMixin, "Nat.lua must load before Nat.xml")
        BuildNatFrame()
    end
end

-- Saved data as left by 0.3.0
NatsTallTalesDB = { announceGroup = true, announceGuild = false, tooltip = true, share = true, sound = true, natSound = true,
                    cache = { Vieux = { score = 10, count = 2, t = S.clock } } }
NatsTallTalesCharDB = { installLevel = 12, stats = { jumps = 99, deaths = 1, quests = 49 },
                        earned = { DEATH1 = S.clock - 500, LVL10 = true }, campSpots = {}, zoneIDs = {} }

local events
for _, f in ipairs(allFrames) do if f._scripts.OnEvent and rawget(f, "_events") and rawget(f._events, "ADDON_LOADED") then events = f end end
local function fire(e, ...) Dispatch(events, e, ...) end
local function tick() for _, fn in ipairs(timers) do fn() end end
local function earned(id) return NatsTallTalesCharDB.earned[id] ~= nil end
local failures = 0
local function expect(id, what)
    if earned(id) then out("  ok  " .. id .. " (" .. what .. ")") else out("  FAIL " .. id .. " (" .. what .. ")"); failures = failures + 1 end
end

fire("ADDON_LOADED", "NatsTallTales")
assert(NatsTallTalesDB.schema == 3 and NatsTallTalesCharDB.schema == 3, "schema not set")
assert(NatsTallTalesDB.natSound == nil, "old option left behind")
assert(NatsTallTalesDB.cache.Vieux.deaths == 0, "account migration")
assert(type(NatsTallTalesCharDB.earned.LVL10) == "number", "char migration")
out("migration ok, settings defaults: natSpeaks=" .. tostring(NatsTallTalesDB.natSpeaks))
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD", true, false)
advance(11)   -- delayed login work (the Hearthstone lookup)
out("settings registered: " .. settingsCount)

-- A real jump: from the ground, a second after the previous one.
local function jump() S.now = S.now + 1; hooks.JumpOrAscendStart() end

out("--- trackers ---")
for i = 1, 6 do hooks.JumpOrAscendStart() end   -- mashing the key: one jump
S.falling = true; S.now = S.now + 1; hooks.JumpOrAscendStart(); S.falling = false   -- in the air: nothing
S.swimming = true; S.now = S.now + 1; hooks.JumpOrAscendStart(); S.swimming = false -- swimming up: nothing
assert(NatsTallTalesCharDB.stats.jumps == 100, "only a jump from the ground counts, got " .. NatsTallTalesCharDB.stats.jumps)
out("  ok  key mashing, mid-air and swimming presses are not jumps")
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
out("  ok  later death on land is not a drowning")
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
repairCost = 150000; fire("MERCHANT_SHOW"); hooks.RepairAllItems(); expect("SALTY_BILL", "15 g repair")
for i = 1, 10 do hooks.BuybackItem(i) end; expect("BUYBACK10", "10 buybacks")
for i = 1, 5 do fire("BARBER_SHOP_OPEN") end; expect("BARBER5", "5 barbers")
for i = 1, 10 do hooks.AbandonQuest() end; expect("ABANDON10", "10 abandons")
S.quests = 25; fire("QUEST_ACCEPTED"); advance(1); expect("FULL_LOG", "full quest log")
for i = 1, 25 do hooks.TakeTaxiNode(i) end; expect("TOURIST25", "25 flights")
fire("CINEMATIC_START"); S.now = S.now + 2; fire("CINEMATIC_STOP"); expect("IMPATIENT", "skipped cinematic")
S.hour = 3; tick(); expect("NIGHT_OWL", "playing at 3 am")
S.clock = S.clock + 6 * 3600; tick(); expect("MARATHON", "6 h session")
S.rested = 1200; fire("UPDATE_EXHAUSTION"); expect("WELL_RESTED", "a level of rest")
auras[1229739] = {}; fire("UNIT_AURA", "player"); assert(NatsTallTalesCharDB.stats.camps == 1, "campfire counted")
fire("UNIT_AURA", "player"); assert(NatsTallTalesCharDB.stats.camps == 1, "same fire counted twice")
out("  ok  campfire counted once")
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8690); assert(NatsTallTalesCharDB.stats.hearths == 1, "hearthstone")
out("  ok  hearthstone counted")
fire("LOOT_OPENED"); expect("FISH1", "first fish")
advance(900)   -- let Nat finish every tale he was reading
fire("ACHIEVEMENT_EARNED", 12345, false); expect("LEGACY1", "first Legacy challenge")
fire("ACHIEVEMENT_EARNED", 12346, false)
expect("LEGEND20", "20 tales")
local n = ns.CountEarned(NatsTallTalesCharDB)
out("  tales earned so far: " .. n)
if n < 40 then
    for i = 1, 900 do jump() end                          -- JUMP1000
    for i = 1, 100 do hooks.PerformEmote("DANCE", "") end -- DANCE100
    S.money = 120000; fire("PLAYER_MONEY")                -- GOLD10
    for i = 1, 200 do fire("QUEST_TURNED_IN") end         -- QUEST250
end
out("  tales earned now: " .. ns.CountEarned(NatsTallTalesCharDB))
expect("LEGEND40", "40 tales")

out("--- banners ---")
advance(900)   -- Nat has read every tale earned above
local trackerLines = #natLines
local function quipOf(id) local _, _, q = ns.FeatText(ns.FeatByID[id]); return q end
-- A first login: every tale earned so far arrives at once.
local paradeStart, linesStart = #banners, #natLines
local firstLogin = {}
for _, feat in ipairs(ns.Feats) do if earned(feat.id) then table.insert(firstLogin, feat) end end
ns.ShowBatch(firstLogin)
local natAtBottom = NatsTallTalesNatFrame:IsShown() and natPoint.rel == AlertFrame and natPoint.p == "BOTTOM"
local updatesAfterParade = anchorUpdates
local firstId = banners[#banners]:match(":(.+)$")
assert(#banners == paradeStart + 1, "with Nat, one banner at a time")
assert(natLines[#natLines] == quipOf(firstId), "Nat reads the banner on screen")
assert(bannerFrames[firstId]._held, "the banner waits for Nat")
advance(3)
assert(#banners == paradeStart + 1 and bannerFrames[firstId]._held, "still Nat's first tale after 3 s")
advance(1800)
assert(not bannerFrames[firstId]._held and bannerFrames[firstId]._leaving, "the banner leaves once Nat is done")
local parade = {}
for i = paradeStart + 1, #banners do table.insert(parade, banners[i]) end
out("  first-login parade: " .. #parade .. " banners, " .. (#natLines - linesStart) .. " lines from Nat")
assert(#parade == #firstLogin, "every tale should get its banner")
assert(achievementUILoads == 1, "the achievement UI is loaded once, before the first banner")
assert(#natLines - linesStart == #firstLogin, "Nat should read every tale")
for i, b in ipairs(parade) do
    assert(natLines[linesStart + i] == quipOf(b:match(":(.+)$")), "Nat's line " .. i .. " does not match its banner")
end
out("  ok  one tale at a time: each banner waits while Nat reads it, then leaves with him")
local lastPoints, legendsStarted = 0, false
for _, b in ipairs(parade) do
    local kind, id = b:match("^(%a+):(.+)$")
    local feat = ns.FeatByID[id]
    if kind == "Legendary" then legendsStarted = true
    else
        assert(not legendsStarted, "a banner after the Legends: " .. id)
        assert(feat.points >= lastPoints, "parade not in crescendo at " .. id)
        lastPoints = feat.points
    end
end
assert(parade[#parade] == "Legendary:LEGEND40", "the parade should end on Legend 40")
out("  ok  crescendo: 1 star, 2, 3, then the Legends, Legend 40 last")
local kinds = {}
for _, b in ipairs(banners) do local k = b:match("^(%a+):"); kinds[k] = (kinds[k] or 0) + 1 end
for k, n in pairs(kinds) do out("  " .. k .. ": " .. n) end
for k in pairs(kinds) do assert(k == "Achievement" or k == "Legendary", "unexpected banner " .. k) end
for _, b in ipairs(banners) do
    if b:find("^Legendary:") then assert(b == "Legendary:LEGEND20" or b == "Legendary:LEGEND40", "legendary banner for " .. b) end
end
out("  sounds played: " .. #sounds)
local function starsOf(id)
    ns.ShowTale(ns.FeatByID[id])
    local header = lastHeader or ""
    if header:find("toast-star-3", 1, true) then return 3 elseif header:find("toast-star-2", 1, true) then return 2 end
    return header:find("toast-star", 1, true) and 1 or 0
end
assert(starsOf("LVL10") == 1 and starsOf("LVL30") == 2 and starsOf("LVL60") == 3, "stars")
out("  ok  stars: 5 points 1, 10 points 2, 25 points 3")
local function soundOf(id)
    advance(1); sounds = {}
    ns.ShowTale(ns.FeatByID[id])
    advance(2)
    return table.concat(sounds, ",")
end
assert(soundOf("LVL10") == "file:569816,kit:3407", "catch for a common tale: " .. soundOf("LVL10"))
assert(soundOf("LVL60") == "file:569816,kit:3407,kit:12891", "catch then fanfare for a serious tale")
assert(soundOf("LEGEND40") == "file:569816,kit:3407,kit:1", "catch then legendary sound")
advance(1); sounds = {}
ns.ShowTale(ns.FeatByID.LVL10); ns.ShowTale(ns.FeatByID.QUEST250); advance(2)
assert(table.concat(sounds, ",") == "file:569816,kit:3407", "two banners at once: one catch")
NatsTallTalesDB.sound = false; assert(soundOf("LVL10") == "", "sound option"); NatsTallTalesDB.sound = true
out("  ok  sounds: splash then reel-in, plus fanfare or legendary sound; one catch for two banners; none when off")

out("--- Nat speaks ---")
advance(900)
assert(natSubSystem and natSubSystem.frame == NatsTallTalesNatFrame and natSubSystem.priority == 1,
       "Nat should join the alert chain right after the game's talking head")
out("  ok  Nat is in the alert chain (priority 1): banners stack above him")
local function isLegacyQuip(t) for _, q in ipairs(ns.L.LEGACY_QUIPS) do if q == t then return true end end end
local sawLegacy = false
for i = 1, trackerLines do if isLegacyQuip(natLines[i]) then sawLegacy = true end end
assert(sawLegacy, "Nat should have commented the 2nd Legacy challenge")
out("  ok  2nd Legacy challenge: Nat comments it")
assert(natAtBottom, "Nat at the bottom of the alerts")
assert(not NatsTallTalesNatFrame:IsShown() and anchorUpdates > updatesAfterParade, "banners move back down when Nat leaves")
out("  ok  Nat sits at the bottom of the alerts; banners move back down when he leaves")

local n = #natLines
ns.ShowBatch({ ns.FeatByID.LVL60, ns.FeatByID.LVL10, ns.FeatByID.LVL30 })
assert(banners[#banners] == "Achievement:LVL10" and natLines[n + 1] == quipOf("LVL10"), "smallest first, read by Nat")
NatsTallTalesNatFrame:OnClick("LeftButton")
assert(banners[#banners] == "Achievement:LVL30" and natLines[n + 2] == quipOf("LVL30"), "a click skips to the next tale")
assert(bannerFrames.LVL10._leaving, "the skipped banner leaves")
advance(900)
assert(banners[#banners] == "Achievement:LVL60" and natLines[n + 3] == quipOf("LVL60"), "then the last one")
out("  ok  a click on Nat skips to the next tale")

n = #natLines
local shown = #banners
ns.ShowBatch({ ns.FeatByID.LEGEND20, ns.FeatByID.FALL10, ns.FeatByID.LVL10, ns.FeatByID.QUEST250 })
assert(#banners == shown + 1 and natLines[n + 1] == quipOf("LVL10"), "the first tale, read by Nat")
NatsTallTalesNatFrame:OnClick("RightButton")
assert(#banners == shown + 4 and banners[#banners] == "Legendary:LEGEND20", "right-click: the other banners come at once")
assert(#natLines == n + 1 and not NatsTallTalesNatFrame:IsShown(), "right-click: Nat keeps quiet")
advance(900)
ns.ShowBatch({ ns.FeatByID.LVL30 })
assert(natLines[#natLines] == quipOf("LVL30"), "the next batch has Nat again")
advance(900)
out("  ok  a right-click silences Nat for the rest of the batch only")

NatsTallTalesDB.natSpeaks = false
achievementsOnScreen = 1
ns.ShowBatch({ ns.FeatByID.LEGEND20, ns.FeatByID.LVL10 })
assert(banners[#banners] == "Achievement:LVL10", "the small one first")
advance(2)
assert(banners[#banners] == "Achievement:LVL10", "without Nat, the Legend waits for the banners before it")
achievementsOnScreen = 0
advance(1)
assert(banners[#banners] == "Legendary:LEGEND20", "then the Legend closes the parade")
NatsTallTalesDB.natSpeaks = true
out("  ok  without Nat, two by two, and a Legend waits until the banners before it are gone")

n, shown = #natLines, #banners
S.combat = true
ns.ShowBatch({ ns.FeatByID.LVL10, ns.FeatByID.LVL30 })
assert(#banners == shown + 2 and #natLines == n and not NatsTallTalesNatFrame:IsShown(), "in combat: banners, no Nat")
S.combat = false
NatsTallTalesNatFrame._scripts.OnEvent(NatsTallTalesNatFrame, "PLAYER_REGEN_ENABLED")
assert(natLines[n + 1] == quipOf("LVL10"), "after the fight, Nat reads the first one")
advance(900)
assert(natLines[n + 2] == quipOf("LVL30"), "then the second")
out("  ok  in combat the banners come as usual; Nat reads their lines after the fight")

n = #natLines
ns.NatSaysText("un"); ns.NatSaysText("deux")
assert(natLines[n + 1] == "un" and NatsTallTalesNatFrame:IsShown(), "first line")
NatsTallTalesNatFrame:OnEnter()
NatsTallTalesNatFrame:OnClick("LeftButton")
assert(natLines[n + 2] == "deux", "a click lets the next line through")
advance(900)
out("  ok  lines wait their turn; hovering Nat shows how to skip or silence him")
natModelLoads = false
ns.NatSaysText("sans modèle"); advance(1.5)
assert(NatsTallTalesNatFrame.Fallback:IsShown() and not NatsTallTalesNatFrame.Model:IsShown(), "fallback icon")
advance(30); natModelLoads = true
out("  ok  no model: the old fisherman's icon shows instead")
ns.SetOption("natSpeaks", false)
n, shown = #natLines, #banners
ns.NatSaysText("silence"); ns.ShowBatch({ ns.FeatByID.LVL10 }); advance(30)
assert(#natLines == n and #banners == shown + 1, "option off: no Nat, the banner still shows")
ns.SetOption("natSpeaks", true)
out("  ok  option off: Nat stays quiet, the banner still shows")

out("--- journal ---")
SlashCmdList.NATSTALLTALES("")
assert(NatsTallTalesJournal and NatsTallTalesJournal:IsShown(), "journal not shown")
out("  summary rows: " .. #lastData)
local cats = 0
for _, b in ipairs(NatsTallTalesJournal.CategoryButtons) do cats = cats + 1 end
out("  category buttons: " .. cats)
NatsTallTalesJournal.CategoryButtons[8]._scripts.OnClick()
local secretShown
for _, d in ipairs(lastData) do if d.feat.secret and not earned(d.feat.id) then secretShown = d._label end end
out("  splash category rows: " .. #lastData .. (secretShown and (", unearned secret shown as " .. secretShown) or ""))
NatsTallTalesJournal.SearchBox:SetText("gravit"); NatsTallTalesJournal.SearchBox._scripts.OnTextChanged()
out("  search 'gravit': " .. #lastData .. " result(s), first: " .. tostring(lastData[1]._label))
NatsTallTalesJournal.SearchBox:SetText(""); NatsTallTalesJournal.SearchBox._scripts.OnTextChanged()
-- Progress bars follow the counters while the journal is open.
NatsTallTalesJournal.CategoryButtons[1]._scripts.OnClick()
local calls = providerCalls
for i = 1, 5 do jump() end
advance(0.3)
assert(providerCalls == calls + 1, "five jumps should refresh the open journal once, got " .. (providerCalls - calls))
NatsTallTalesJournal:Hide()
calls = providerCalls
jump(); advance(0.3)
assert(providerCalls == calls, "a closed journal should not refresh")
NatsTallTalesJournal:Show()
out("  ok  open journal follows the counters (one refresh for five jumps), closed one costs nothing")
ns.OpenJournalTo(ns.FeatByID.SAME_PLAYER_2)
NatsTallTales_OnAddonCompartmentClick("NatsTallTales", "RightButton")
NatsTallTales_OnAddonCompartmentEnter("NatsTallTales", Mock())
SlashCmdList.NATSTALLTALES("test")
out("  banners after /nat test: " .. #banners)

out("--- minimap ---")
local mb = NatsTallTalesMinimapButton
assert(mb and mb:IsShown(), "minimap button not shown at login")
out(string.format("  button at %.1f, %.1f (default angle 225)", lastPoint.x, lastPoint.y))
mb._scripts.OnDragStart(mb); cursorX, cursorY = 1000, 900; mb._scripts.OnUpdate(mb); mb._scripts.OnDragStop(mb)
out(string.format("  dragged above the minimap: angle %d, button at %.1f, %.1f", NatsTallTalesDB.minimapAngle, lastPoint.x, lastPoint.y))
assert(math.abs(NatsTallTalesDB.minimapAngle - 90) < 0.01 and math.abs(lastPoint.y - 75) < 0.01, "drag")
minimapShape = "SQUARE"; NatsTallTalesDB.minimapAngle = 45; ns.UpdateMinimapButton()
out(string.format("  square minimap, angle 45: %.1f, %.1f (pushed into the corner, round gives 53)", lastPoint.x, lastPoint.y))
assert(lastPoint.x > 60 and lastPoint.x <= 75 and math.abs(lastPoint.x - lastPoint.y) < 0.01, "square corner")
mb._scripts.OnClick(mb, "LeftButton"); assert(not NatsTallTalesJournal:IsShown(), "left-click should close the open journal")
mb._scripts.OnClick(mb, "LeftButton"); assert(NatsTallTalesJournal:IsShown(), "left-click should open the journal")
mb._scripts.OnClick(mb, "RightButton")
mb._scripts.OnEnter(mb)
SlashCmdList.NATSTALLTALES("minimap"); assert(not mb:IsShown() and NatsTallTalesDB.showMinimap == false, "hide")
SlashCmdList.NATSTALLTALES("minimap"); assert(mb:IsShown() and NatsTallTalesDB.showMinimap == true, "show")
out("  ok  click, tooltip, /nat minimap hide and show")

out("--- tooltip ---")
fire("CHAT_MSG_ADDON", "NatTales1", "S:120:7:42", "WHISPER", "Bob")
local lines = {}
local tt = GameTooltip
rawset(tt, "GetUnit", function() return "Bob", "mouseover" end)
rawset(tt, "AddLine", function(_, t) table.insert(lines, t) end)
tooltipHook(tt)
out("  " .. tostring(lines[1]))


out("--- 0.5.0 tales ---")
advance(900)
local function errorsSeen(text, times)
    for i = 1, times do S.now = S.now + 1.1; fire("UI_ERROR_MESSAGE", 50, text) end
end
local before = NatsTallTalesCharDB.stats.wrongWay or 0
for i = 1, 5 do fire("UI_ERROR_MESSAGE", 50, ERR_BADATTACKFACING) end   -- one burst: once
assert((NatsTallTalesCharDB.stats.wrongWay or 0) == before + 1, "a burst of the same error counts once")
fire("UI_ERROR_MESSAGE", 50, "Une autre erreur")
errorsSeen(ERR_BADATTACKFACING, 50); errorsSeen(SPELL_FAILED_UNIT_NOT_INFRONT, 49)
expect("WRONG_WAY100", "100 wrong-way errors (both game strings)")
errorsSeen(ERR_OUT_OF_RANGE, 250); errorsSeen(SPELL_FAILED_OUT_OF_RANGE, 250)
expect("OUT_OF_RANGE500", "500 out-of-range errors")
errorsSeen(ERR_INV_FULL, 100); expect("BAGS_FULL100", "100 full-bag errors")
errorsSeen(ERR_OUT_OF_MANA, 250); expect("NO_MANA250", "250 out-of-mana errors")
for i = 1, 500 do WorldMapFrame:Show(); WorldMapFrame:Hide() end
fire("ADDON_LOADED", "Blizzard_WorldMap")   -- loaded late: not hooked twice
WorldMapFrame:Show(); WorldMapFrame:Hide()
assert(NatsTallTalesCharDB.stats.mapOpens == 501, "world map opens: " .. tostring(NatsTallTalesCharDB.stats.mapOpens))
expect("MAP500", "500 world map opens")

S.health = 60
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 433)
assert(not NatsTallTalesCharDB.stats.snacks, "eating while hurt is not a snack")
S.health = 100
for i = 1, 25 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 433) end
for i = 1, 25 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 435) end   -- another food, same "Food" spell name
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 999)
expect("SNACK50", "50 meals at full health")

S.target = { npc = false, name = "Alice" }
hooks.PerformEmote("KISS", "")
assert(not earned("CHARM_NPC"), "kissing a player is not charming an NPC")
S.target = { npc = true, name = "Garde de Hurlevent" }
hooks.PerformEmote("KISS", "Quelqu'un d'autre")
assert(not earned("CHARM_NPC"), "an emote aimed at someone else")
hooks.PerformEmote("KISS", ""); expect("CHARM_NPC", "/kiss at an NPC")

S.combat = true
fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4); S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4)
S.combat = false
assert(not earned("HOT_FEET"), "fire damage in a fight")
fire("UNIT_COMBAT", "player", "WOUND", "", 30, 1); S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4)
assert(not earned("HOT_FEET"), "one fire hit after a physical one")
S.now = S.now + 1; fire("UNIT_COMBAT", "player", "WOUND", "", 30, 4); expect("HOT_FEET", "two fire hits out of combat")

fire("MIRROR_TIMER_START", "EXHAUSTION", 60, 60, -1, 0, "Fatigue"); expect("FATIGUE", "fatigue bar")

S.health = 80; S.falling = true; tick(); S.now = S.now + 0.5; tick()
S.falling = false; S.health = 3; tick(); advance(0.5)
assert(not earned("SOFT_LANDING"), "a short hop is not a fall")
S.health = 80; S.now = S.now + 5; S.falling = true; tick(); S.now = S.now + 2; tick()
S.falling = false; S.health = 3; tick(); advance(0.5)
expect("SOFT_LANDING", "long fall, alive with 3% health")
S.health = 100

S.target = nil
S.afk = true; S.clock = S.clock + 5000; fire("PLAYER_DEAD"); S.afk = false
expect("AFK_DEATH", "death while AFK")
fire("PLAYER_UNGHOST"); S.now = S.now + 20; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
assert(not earned("QUICK_REDEATH"), "20 s is not express")
fire("PLAYER_UNGHOST"); S.now = S.now + 5; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
expect("QUICK_REDEATH", "dead again 5 s after coming back")
S.dead = true; fire("PLAYER_ALIVE"); S.now = S.now + 3; S.dead = false; S.clock = S.clock + 5000; fire("PLAYER_DEAD")
out("  ok  releasing as a ghost does not start the express clock")

S.target = { npc = true, level = 30, guid = "Creature-0-1-2-3-1234-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD")
assert(not earned("GREY_KILLER"), "level 30 is not grey for level 26")
S.target = { npc = true, level = 15, guid = "Creature-0-1-2-3-1234-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD"); expect("GREY_KILLER", "killed by a grey monster")
assert(not earned("HOGGER"), "not Hogger")
S.target = { npc = true, level = 11, guid = "Creature-0-1-2-3-448-0000" }
S.clock = S.clock + 5000; fire("PLAYER_DEAD"); expect("HOGGER", "killed by Hogger")

rolls = { 2 }   -- Nat picks his second line for the next tale
S.target = { npc = true, level = 63, guid = "Creature-0-1-2-3-12919-0000" }
fire("PLAYER_TARGET_CHANGED"); expect("VISIT_NAT", "Nat Pagle targeted")
local second = (rawget(ns.TEXT, "VISIT_NAT") or ns.TEXT_EN.VISIT_NAT)[4]
assert(NatsTallTalesCharDB.lines.VISIT_NAT == 2 and select(3, ns.FeatText(ns.FeatByID.VISIT_NAT)) == second,
       "the line Nat picked is the one every screen shows")
advance(900)
local saidIt = false
for _, line in ipairs(natLines) do if line == second then saidIt = true end end
assert(saidIt, "Nat reads the line he picked")
out("  ok  Nat picks one of his lines and sticks to it (banner, talking head, journal, chat)")
S.target = nil

mapID = 1453; fire("LOOT_OPENED"); mapID = 1429; expect("FISH_CAPITAL", "a catch in Stormwind")
for i = 1, 24 do S.bookTitle = "Livre " .. i; fire("ITEM_TEXT_BEGIN") end
S.bookTitle = "Livre 1"; fire("ITEM_TEXT_BEGIN")
assert(not earned("BOOKS25"), "the same book twice counts once")
S.bookTitle = "Livre 25"; fire("ITEM_TEXT_BEGIN"); expect("BOOKS25", "25 different books")
for i = 1, 75 do hooks.TakeTaxiNode(i) end; expect("TOURIST100", "100 flights")
for i = 1, 3000 do jump() end   -- JUMP5000
advance(900)
out("  tales earned now: " .. ns.CountEarned(NatsTallTalesCharDB))
expect("LEGEND60", "60 tales")

out("--- guild news ---")
advance(900)
local sent = {}
for _, m in ipairs(addonSent) do if m:find("^GUILD:E:") then table.insert(sent, m) end end
assert(#sent > 0, "new tales go out to the guild")
local count, ids = sent[#sent]:match("^GUILD:E:(%d+):([%w_,]+)$")
assert(count and ids, "guild news format: " .. sent[#sent])
out("  ok  " .. #sent .. " guild message(s), the last: " .. sent[#sent])
for _, m in ipairs(sent) do
    local n, list = m:match("^GUILD:E:(%d+):(.+)$")
    local k = 0; for _ in list:gmatch("[^,]+") do k = k + 1 end
    assert(k <= 12, "at most 12 ids in one message")
end
addonSent = {}
NatsTallTalesDB.share = false
S.target = nil
fire("CHAT_MSG_SYSTEM", "Moi obtient un 50 (1-100).")
NatsTallTalesCharDB.earned.ROLL_1 = nil; fire("CHAT_MSG_SYSTEM", "Moi obtient un 1 (1-100)."); advance(10)
for _, m in ipairs(addonSent) do assert(not m:find("^GUILD:E:"), "a private score sends no guild news") end
NatsTallTalesDB.share = true
out("  ok  nothing goes out when the score is private")
local chatBefore = #chatLines
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "GUILD", "Bob")
assert(#chatLines == chatBefore + 1 and chatLines[#chatLines]:find(ns.FeatText(ns.FeatByID.LVL10), 1, true), "one guild tale")
fire("CHAT_MSG_ADDON", "NatTales1", "E:5:LVL10,LVL30,XYZ,LVL60,FISH1", "GUILD", "Bob")
assert(#chatLines == chatBefore + 2 and chatLines[#chatLines]:find("5", 1, true), "several guild tales")
out("  " .. chatLines[#chatLines])
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:XYZ", "GUILD", "Bob")
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "WHISPER", "Bob")
NatsTallTalesDB.guildNews = false
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "GUILD", "Bob")
NatsTallTalesDB.guildNews = true
assert(#chatLines == chatBefore + 2, "unknown tales, whispers and the option off show nothing")
out("  ok  guildmates' tales in your language; unknown ids, whispers and the option off show nothing")

out("--- Nat's asides ---")
advance(900); S.now = S.now + 3600
local function isRemark(t)
    for _, lines in pairs(ns.L.REMARKS) do for _, l in ipairs(lines) do if l == t then return true end end end
end
local n0 = #natLines
NatsTallTalesCharDB.recentDeaths = {}
rolls = { 0.1 }; S.clock = S.clock + 5000; fire("PLAYER_DEAD"); advance(30)
assert(#natLines == n0 + 1 and isRemark(natLines[#natLines]), "Nat has a word after a death")
S.clock = S.clock + 5000; rolls = { 0.1 }; fire("PLAYER_DEAD"); advance(30)
assert(#natLines == n0 + 1, "but not twice in a row")
S.now = S.now + 3600; rolls = { 0.01 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2 and isRemark(natLines[#natLines]), "and a word while you fish")
S.now = S.now + 3600; rolls = { 0.5 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2, "fishing asides are rare")
NatsTallTalesDB.natRemarks = false
S.now = S.now + 3600; rolls = { 0.01 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2, "option off: no asides")
NatsTallTalesDB.natRemarks = true
rolls = {}
out("  ok  a word now and then after a death or while fishing, never twice in a row, none when off")

out("--- statistics and debug ---")
NatsTallTalesJournal:Show()
NatsTallTalesJournal.CategoryButtons[2]._scripts.OnClick()
local rows, jumpsRow = 0, nil
for _, d in ipairs(lastData) do
    if d.kind == "stat" then
        rows = rows + 1
        assert(d.label and not d.label:find("^STAT_") and d.label ~= "", "stat without a label")
        if d.label == ns.L.STAT_JUMPS then jumpsRow = d.value end
    end
end
assert(rows == 30 and jumpsRow == tostring(NatsTallTalesCharDB.stats.jumps), "statistics page: " .. rows .. " rows")
out("  ok  statistics page: " .. rows .. " counters, jumps = " .. jumpsRow)
assert(NatsTallTalesDB.journal.category == "STATS", "the journal remembers the page")
chatBefore = #chatLines
SlashCmdList.NATSTALLTALES("debug")
local debugText = table.concat(chatLines, "\n", chatBefore + 1)
assert(debugText:find("jumps=", 1, true) and debugText:find("0.5.0", 1, true), "/nat debug output")
out("  ok  /nat debug: " .. (#chatLines - chatBefore) .. " lines")
fire("UNIT_AURA", "player", { addedAuras = nil })
fire("UNIT_AURA", "player", { isFullUpdate = true })
local campsBefore = NatsTallTalesCharDB.stats.camps
auras[1229739] = {}
S.combat = true
fire("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { { spellId = 1229739 } } })
S.combat = false
assert(NatsTallTalesCharDB.stats.camps == campsBefore, "secret aura updates are never looked at")
auras[1229739] = nil
out("  ok  aura updates without a change, or with secret fields, are skipped")
-- The test client itself: an event field read in combat without issecretvalue
-- fails, and so does arithmetic on a secret.
local probe = { _scripts = { OnEvent = function(_, _, info) if info.flag then return end end } }
local checkedProbe = { _scripts = { OnEvent = function(_, _, info) if issecretvalue(info.flag) then return end end } }
S.combat = true
local ok, err = pcall(Dispatch, probe, "TEST_PAYLOAD", { flag = true })
assert(not ok and tostring(err):find("field flag read in combat without issecretvalue", 1, true), "an unchecked field read in combat is caught")
Dispatch(checkedProbe, "TEST_PAYLOAD", { flag = true })
assert(not pcall(function() return Secret(3) + 1 end) and not pcall(function() return Secret("a") .. "b" end), "using a secret errors")
S.combat = false
Dispatch(probe, "TEST_PAYLOAD", { flag = true })
out("  ok  test client: event tables are secret in combat, and an unchecked read fails")

out("--- every tale ---")
-- Each tale, old or new: it has a text, its banner shows, its journal card draws.
local textless = {}
for _, feat in ipairs(ns.Feats) do
    local name, desc, quip = ns.FeatText(feat)
    if name == feat.id or desc == "" or quip == "" then table.insert(textless, feat.id) end
    ns.ShowTale(feat)
    local card = Mock()
    for k, v in pairs(NatsTallTalesTaleMixin) do rawset(card, k, v) end
    card:Init({ kind = "tale", feat = feat })
end
if #textless > 0 then
    out("  FAIL tales without a full English text: " .. table.concat(textless, ", ")); failures = failures + 1
else
    out("  ok  " .. #ns.Feats .. " tales: text, banner and journal card")
end

out(failures == 0 and "ALL CHECKS PASSED" or (failures .. " FAILURE(S)"))
