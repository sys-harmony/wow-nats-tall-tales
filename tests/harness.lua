-- Nat's Tall Tales tests - a fake WoW client, to run the addon outside the game.
-- tests/run.lua sets ADDON_DIR, TOC_FILES, LOCALE_UNDER_TEST and NAT_FRAME_TYPE, runs
-- this file, which loads the addon from its TOC as the game does, then hands the
-- returned table to each scenario in tests/scenarios/, in order, in one game.
--
-- Two tables carry the state the scenarios work with:
--   S     the game world they set: the player, the clock, the map, the cursor...
--   seen  what the client recorded: sounds, banners, Nat's lines, chat, messages...
local LOCALE = LOCALE_UNDER_TEST or "frFR"
local ADDON_DIR = ADDON_DIR
local function out(...) print(...) end

local S = { level = 25, money = 50, swimming = false, falling = false, afk = false, resting = true,
            guild = true, inGroup = true, now = 1000, clock = 100000, hour = 14, rested = 0, xpMax = 1000,
            equipped = { [1] = 1, [3] = 1, [5] = 1 }, durability = {},
            health = 100, healthMax = 100, dead = false, target = nil,
            mapID = 1429, repairCost = 0, minimapShape = "ROUND", cursorX = 1000, cursorY = 800,
            natModelLoads = true,      -- whether Nat's 3D model loads
            achievementsOnScreen = 0,  -- what the game's achievement banners report as visible
            rolls = {} }               -- the next results of math.random, queued by a scenario
-- S.target: nil, or { npc = true/false, guid = ..., level = ..., name = ..., dead = ... }
local seen = { sounds = {}, chatLines = {}, addonSent = {}, addonTo = {}, said = {}, natLines = {},
               banners = {}, bannerFrames = {}, lastHeader = nil, anchorUpdates = 0, natSubSystem = nil,
               achievementUILoads = 0, journalRows = nil, journalRefreshes = 0, settings = 0,
               minimapPoint = nil, natPoint = nil }
local hooks = {}   -- what the addon hooked with hooksecurefunc, by function name
local pendingTimers, timerClock, timerSeq = {}, 0, 0   -- C_Timer, on a fake clock (see advance)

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
        if name == "NatsTallTalesMinimapButton" then seen.minimapPoint = { x = x, y = y } end
        if name == "NatsTallTalesNatFrame" then seen.natPoint = { p = p, rel = rel, rp = rp } end
    end)
    if template == "SearchBoxTemplate" then rawset(f, "_text", "") end
    if name then _G[name] = f end
    table.insert(allFrames, f)
    if kind == "Frame" and template == "PortraitFrameTemplate" then rawset(f, "_shown", false) end
    return f
end
function CreateFrame(kind, name, parent, template) return NewFrame(kind, name, parent, template) end

UIParent = Mock(); GameTooltip = Mock(); UISpecialFrames = {}; tinsert = table.insert
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) table.insert(seen.chatLines, m); out("CHAT: " .. m) end }
GameFontNormal, GameFontHighlight, GameFontNormalSmall = Mock(), Mock(), Mock()
HIGHLIGHT_FONT_COLOR = { GetRGB = function() return 1, 1, 1 end }
GRAY_FONT_COLOR = { GetRGB = function() return .5, .5, .5 end }
NORMAL_FONT_COLOR = Mock()
GameTooltip_SetTitle, GameTooltip_AddNormalLine, GameTooltip_AddBlankLineToTooltip = function() end, function() end, function() end
GameTooltip_AddColoredLine, GameTooltip_AddInstructionLine, GameTooltip_AddHighlightLine = function() end, function() end, function() end
SOUNDKIT = { UI_LEGENDARY_LOOT_TOAST = 1, FISHING_REEL_IN = 3407, ACHIEVEMENT_MENU_OPEN = 3, ACHIEVEMENT_MENU_CLOSE = 4, IG_MAINMENU_OPTION_CHECKBOX_ON = 5 }
function PlaySound(kit) table.insert(seen.sounds, "kit:" .. tostring(kit)); return true end
function PlaySoundFile(f) table.insert(seen.sounds, "file:" .. tostring(f)); return true end
function BreakUpLargeNumbers(n) return tostring(n) end
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function GetLocale() return LOCALE end
-- Secret values: in combat, some of what the game hands addons can only be passed along
-- or tested with issecretvalue; anything else errors. Secret(v) makes one; SECRET is a
-- ready-made one. The fields of an event's table are secret all together: fire() fails
-- when the addon read some without testing any (a plain "if" on a secret errors only in
-- the game, see tools/check.py).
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
-- Random numbers on demand: scenarios queue the next results in S.rolls; otherwise the
-- first line of a tale (1) and no chance-based aside (0.99).
math.random = function(m)
    local r = table.remove(S.rolls, 1)
    if r ~= nil then return r end
    if m then return 1 end
    return 0.99
end

-- The player and the unit they target
local function targetOf(u) return (u == "target" or u == "mouseover") and S.target or nil end
function UnitLevel(u) local t = targetOf(u); if t then return t.level or S.level end return S.level end
function UnitExists(u) return u == "player" or targetOf(u) ~= nil end
function UnitGUID(u) local t = targetOf(u); return t and t.guid or (u == "player" and "Player-1-0001" or nil) end
function UnitCanAttack(_, u) local t = targetOf(u); return t ~= nil and t.npc == true end
function UnitIsDeadOrGhost(u) local t = targetOf(u); if t then return t.dead == true end return S.dead end
function UnitPlayerControlled(u) local t = targetOf(u); return t ~= nil and not t.npc end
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
function GetTime() return S.now + timerClock end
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
LE_PARTY_CATEGORY_HOME, LE_PARTY_CATEGORY_INSTANCE = 1, 2
-- S.inGroup, S.inRaid: a group of players; S.instanceGroup: one made by the game, a battleground's raid
function IsInRaid(category)
    if category == LE_PARTY_CATEGORY_HOME then return S.inRaid == true end
    if category == LE_PARTY_CATEGORY_INSTANCE then return S.instanceGroup == true end
    return S.inRaid == true or S.instanceGroup == true
end
function IsInGroup(category)
    if category == LE_PARTY_CATEGORY_HOME then return S.inGroup end
    if category == LE_PARTY_CATEGORY_INSTANCE then return S.instanceGroup == true end
    return S.inGroup or S.instanceGroup == true
end
function GetNumGroupMembers() return 2 end
function GetGuildInfo() return "Les Pêcheurs" end
function Ambiguate(n) return n end
function UnitName(u)   -- first name, surname (S.surname: the player's; nil by default)
    if u == "player" then return "Moi", S.surname end
    local t = targetOf(u)
    if t and t.name then return t.name, t.surname end
    return "Bob"
end
function GetNormalizedRealmName() return "Ysondre" end
function UnitIsPlayer(u) local t = targetOf(u); if t then return not t.npc end return true end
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
function GetRepairAllCost() return S.repairCost end
S.statistics = { [60] = "3" }   -- the game's statistics, by ID: "--" when it has none
function GetStatistic(id) return S.statistics[id] or "--", false, id end
RANDOM_ROLL_RESULT = "%s obtient un %d (%d-%d)."
DUEL_WINNER_KNOCKOUT = "%1$s a vaincu %2$s lors d'un duel."
DUEL_WINNER_RETREAT = "%2$s s'est enfui face à %1$s lors d'un duel."
LEGENDARY_ITEM_LOOT_LABEL = "Légendaire"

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
    InChatMessagingLockdown = function() return S.chatLocked == true end,
    SendChatMessage = function(m, ch) assert(not S.chatLocked, "chat sent during a lockdown"); table.insert(seen.said, ch); out("SAY[" .. ch .. "]: " .. m) end,
    SendAddonMessage = function(p, m, ch, to) table.insert(seen.addonSent, ch .. ":" .. m); table.insert(seen.addonTo, to or ""); out("ADDON[" .. ch .. "]: " .. m) end,
    RegisterAddonMessagePrefix = function() end,
    PerformEmote = function() end,
}
C_PlayerInteractionManager = { ConfirmationInteraction = function() end }
Enum = { UIMapType = { Zone = 3 }, TooltipDataType = { Unit = 2 }, PlayerInteractionType = { SpiritHealer = 7, Binder = 8 }, ItemQuality = { Legendary = 5 } }
C_QuestLog = { AbandonQuest = function() end, GetNumQuestLogEntries = function() return 40, S.quests or 20 end, GetMaxNumQuestsCanAccept = function() return 40 end }
local timers = {}   -- tickers: tick() runs each of them once
-- Timers run on a fake clock: advance(seconds) fires every timer that comes due, in order.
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
C_Map = { GetBestMapForUnit = function() return S.mapID end,
          GetMapInfo = function(id) return { mapType = 3, parentMapID = 13 } end,
          GetPlayerMapPosition = function() return { GetXY = function() return 0.4, 0.6 end } end }
C_Item = { GetItemSpell = function() return "Pierre de foyer", 8690 end }
TextureKitConstants = { UseAtlasSize = true }
ColorManager = { GetColorDataForItemQuality = function() return { r = 1, g = .5, b = 0 } end }
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) hooks.UnitTooltip = fn end }
SlashCmdList = {}
Minimap = NewFrame("Frame", "Minimap")
WorldMapFrame = NewFrame("Frame", "WorldMapFrame")
rawset(WorldMapFrame, "_shown", false)
rawset(Minimap, "GetWidth", function() return 140 end); rawset(Minimap, "GetHeight", function() return 140 end)
rawset(Minimap, "GetCenter", function() return 1000, 700 end); rawset(Minimap, "GetEffectiveScale", function() return 1 end)
function GetMinimapShape() return S.minimapShape end
function GetCursorPosition() return S.cursorX, S.cursorY end

-- The game's achievement window loads on demand, and the achievement banner's
-- shield runs its code: without it, the game warns about AchievementShield_OnLoad.
function AchievementFrame_LoadUI()
    seen.achievementUILoads = seen.achievementUILoads + 1
    AchievementShield_OnLoad = function() end
    return true
end

-- Game alert system: calls the set-up function on a fresh mock banner right away.
-- seen.banners lists them as "Kind:ID"; seen.bannerFrames keeps the last frame of each tale.
AlertFrame = {
  GetJustification = function() return "CENTER" end,
  UpdateAnchors = function() seen.anchorUpdates = seen.anchorUpdates + 1 end,
  -- As in the game, the frame must be a ContainedAlertFrame (it is told its container).
  AddExternallyAnchoredSubSystem = function(self, frame)
      assert(rawget(frame, "SetAlertContainer"), "only a ContainedAlertFrame can join the alert chain")
      frame:SetAlertContainer(self)
      seen.natSubSystem = { frame = frame }
      return seen.natSubSystem
  end,
  SetSubSystemAnchorPriority = function(self, sys, priority) sys.priority = priority end,
  AddQueuedAlertFrameSubSystem = function(self, template, setUp, maxA, maxQ)
    local isAchievement = template:find("Achievement") ~= nil
    return {
      GetNumVisibleAlerts = function() return isAchievement and S.achievementsOnScreen or 0 end,
      GetNumQueuedAlerts = function() return 0 end,
      AddAlert = function(sys, feat)
        assert(not isAchievement or AchievementShield_OnLoad, "the achievement UI must load before an achievement banner")
        local frame = Mock()
        rawset(frame, "Unlocked", NewFrame("FontString"))
        -- The banner's exit: held while the game is told the outro is managed elsewhere.
        rawset(frame, "SetExternallyManagedOutroAnimation", function(f, v) rawset(f, "_held", v) end)
        rawset(frame, "IsMouseOver", function() return false end)
        seen.bannerFrames[feat.id] = frame
        local ok, res = pcall(setUp, frame, feat)
        seen.lastHeader = frame.Unlocked:GetText()
        if not ok then error(res) end
        table.insert(seen.banners, template:gsub("NatsTallTales", ""):gsub("AlertTemplate", "") .. ":" .. feat.id)
      end }
  end }
AlertFrame_OnClick = function() return false end
AlertFrame_PauseOutAnimation, AlertFrame_ResumeOutAnimation = function() end, function() end
AlertFrame_PlayOutAnimation = function(frame) rawset(frame, "_leaving", true) end

-- Scroll box: keeps the rows (seen.journalRows) and runs the element initializers on mock frames.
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
        seen.journalRefreshes = seen.journalRefreshes + 1
        seen.journalRows = data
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
        for _, d in ipairs(seen.journalRows) do if pred(d) then out("SCROLLED TO " .. d.feat.id) end end
    end)
end }

-- Settings API
Settings = {
    VarType = { Boolean = "boolean" },
    RegisterVerticalLayoutCategory = function(name) return { GetID = function() return 42 end }, { AddInitializer = function() end } end,
    RegisterAddOnSetting = function(cat, var, key, tbl, typ, name, default)
        assert(tbl[key] ~= nil, "setting " .. key .. " has no value"); seen.settings = seen.settings + 1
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
-- Stand-in for Nat.xml: the frame with its mixin, children and animations.
local function BuildNatFrame()
    local f = NewFrame("Button", "NatsTallTalesNatFrame")
    rawset(f, "_shown", false)
    Mixin(f, NatsTallTalesNatMixin)
    rawset(f, "Name", NewFrame("FontString"))
    local text = NewFrame("FontString")
    rawset(text, "SetText", function(self, t) self._text = t; table.insert(seen.natLines, t) end)
    rawset(f, "Text", text)
    local model = NewFrame("PlayerModel")
    rawset(model, "GetModelFileID", function() return S.natModelLoads and 123456 or nil end)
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


------------------------------------------------------------------------
-- What the scenarios get
------------------------------------------------------------------------
local events   -- the addon's event frame: the one that waits for ADDON_LOADED
for _, f in ipairs(allFrames) do if f._scripts.OnEvent and rawget(f, "_events") and rawget(f._events, "ADDON_LOADED") then events = f end end

local T = { S = S, seen = seen, ns = ns, hooks = hooks, auras = auras, Mock = Mock, advance = advance, failures = 0 }
-- A game event, handed over as the game would (see Dispatch).
function T.fire(event, ...) Dispatch(events, event, ...) end
-- Every ticker runs once: falling, idling, the time of day...
function T.tick() for _, fn in ipairs(timers) do fn() end end
-- A real jump: from the ground, a second after the previous one.
function T.jump() S.now = S.now + 1; hooks.JumpOrAscendStart() end
function T.earned(id) return NatsTallTalesCharDB.earned[id] ~= nil end
-- The line Nat picked for a tale.
function T.quipOf(id) local _, _, quip = ns.FeatText(ns.FeatByID[id]); return quip end

function T.section(title) out("--- " .. title .. " ---") end
function T.ok(text) out("  ok  " .. text) end
function T.note(text) out("  " .. text) end
function T.fail(text) out("  FAIL " .. text); T.failures = T.failures + 1 end
-- A tale that must be earned by now; "what" says what earned it.
function T.expect(id, what)
    if T.earned(id) then T.ok(id .. " (" .. what .. ")") else T.fail(id .. " (" .. what .. ")") end
end
return T
