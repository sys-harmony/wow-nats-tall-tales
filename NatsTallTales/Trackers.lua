-- Nat's Tall Tales - Trackers: what each game event counts towards the tales, and Nat's asides

local ADDON, ns = ...
local L = ns.L
local Print, isSecret, NormalizeName, FullName, IsMe = ns.Print, ns.isSecret, ns.NormalizeName, ns.FullName, ns.IsMe -- Util.lua
local NpcID, HealthFraction, SpellName, GreyLevel = ns.NpcID, ns.HealthFraction, ns.SpellName, ns.GreyLevel
local FormatToPattern, MatchFormat = ns.FormatToPattern, ns.MatchFormat
local Inc, Trigger, CheckFeats = ns.Inc, ns.Trigger, ns.CheckFeats -- Core.lua
local handlers = ns.handlers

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
local REMARK_GAP     = 180    -- seconds between two asides from Nat, whatever their kind
local REMARK_KIND_GAP = { DEATH = 600, DEATH_AGAIN = 600, FALL = 900, DROWN = 900, FISH = 900 }
local FISH_REMARK_CHANCE  = 0.08
local DEATH_REMARK_CHANCE = 0.35

local fallStart, lastFalling, airborne, fallHealth = nil, 0, false, nil
local aliveAt, lastFireHit = nil, -math.huge
local errorStats, lastError = {}, {}
local foodName
local lastRemark, lastRemarkKind = -math.huge, {}
local underwater, breathStoppedAt, atCamp = false, 0, false
local followStart, cinematicStart, lastResser
local repairCost = 0
local rollPattern, duelPatterns

------------------------------------------------------------------------
-- Nat's asides: now and then, a word about what just happened again.
------------------------------------------------------------------------
local function Remark(kind, chance)
    if not ns.db.natRemarks then return end
    local lines = L.REMARKS and L.REMARKS[kind]
    if type(lines) ~= "table" or #lines == 0 then return end
    local now = GetTime()
    if now - lastRemark < REMARK_GAP then return end
    if now - (lastRemarkKind[kind] or -math.huge) < (REMARK_KIND_GAP[kind] or REMARK_GAP) then return end
    if chance and math.random() > chance then return end
    lastRemark, lastRemarkKind[kind] = now, now
    local line = lines[math.random(#lines)]
    if ns.db.natSpeaks then ns.NatSaysText(line) else Print(L.QUOTE:format(line)) end
end
ns.Remark = Remark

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

-- target: the name given with the emote; none when it is aimed at the current target.
local function OnEmote(token, target)
    if isSecret(token) or type(token) ~= "string" then return end
    token = token:upper()
    if (token == "DANCE" or token == "KISS") and not ns.cdb.earned.CHARM_NPC
        and UnitExists("target") and not UnitIsPlayer("target") and not UnitPlayerControlled("target")
        and not UnitIsDeadOrGhost("target") then
        -- Aimed at the current target: no name given, or the target's own name.
        local name = UnitName("target")
        if isSecret(target) or type(target) ~= "string" or target == "" or (not isSecret(name) and target == name) then
            Trigger("CHARM_NPC")
        end
    end
    if token == "DANCE" then
        Inc("dances")
    elseif token == "CHICKEN" then
        Inc("chickens")
    elseif token == "HUG" then
        local who
        if not isSecret(target) and type(target) == "string" and target ~= "" then
            who = target
        elseif UnitIsPlayer("target") then
            local isMe = UnitIsUnit("target", "player")
            if not isSecret(isMe) and not isMe then
                who = FullName("target")
            end
        end
        who = NormalizeName(who)
        if who and not ns.cdb.hugged[who:lower()] then
            ns.cdb.hugged[who:lower()] = true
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
    if isSecret(level) or isSecret(mine) or not level or not mine then return end
    if level > 0 and level <= GreyLevel(mine) then Trigger("GREY_KILLER") end
end

local function OnDeath()
    local now = GetTime()
    local awardsBefore = ns.SessionAwards()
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
    if not isSecret(afk) and afk then Trigger("AFK_DEATH") end
    if aliveAt and now - aliveAt < 10 then Trigger("QUICK_REDEATH") end
    aliveAt = nil
    CheckKiller()
    -- The fall is over: the death may come before the next FallTick has seen the landing.
    fallStart, airborne = nil, false
    underwater = false

    -- Same Player Casts Again I (2 deaths in 5 min) and II (3 in 10 min), in real time.
    local t = time()
    local recent = ns.cdb.recentDeaths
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

    if ns.cdb.lastLevelUp and t - ns.cdb.lastLevelUp <= 60 then Trigger("DING_DONG") end
    if AllGearBroken() then Trigger("ALL_RED") end

    -- Nothing new to tell? Nat may still have a word about it, once the tale is old news.
    if ns.SessionAwards() == awardsBefore then
        if drowned and ns.cdb.earned.DROWN1 then Remark("DROWN")
        elseif fell and ns.cdb.earned.FALL1 then Remark("FALL")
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
    if ok and mapID and not ns.cdb.zoneIDs[mapID] then
        ns.cdb.zoneIDs[mapID] = true
        Inc("zones")
    end
end

-- Campfires: one per spot and per day, counted when you sit by the fire.
local function SittingByFire()
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return false end
    for _, spellID in ipairs(CAMP_AURAS) do
        local aura = C_UnitAuras.GetPlayerAuraBySpellID(spellID)
        if not isSecret(aura) and aura then return true end
    end
    return false
end

-- A camp counts once a day per spot (half a percent of the map), when you sit down by the fire.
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
            if not ns.cdb.campSpots[key] then
                ns.cdb.campSpots[key] = true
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
    if isSecret(text) or type(text) ~= "string" then return end

    local roll = MatchFormat(rollPattern, text)
    if roll and IsMe(roll[1]) and tonumber(roll[3]) == 1 and tonumber(roll[4]) == 100 then
        local value = tonumber(roll[2])
        if value == 1 then Trigger("ROLL_1") elseif value == 100 then Trigger("ROLL_100") end
        return
    end

    for _, parsed in ipairs(duelPatterns) do
        local duel = MatchFormat(parsed, text)
        if duel and IsMe(duel[2]) then   -- argument 2 is the loser
            Inc("duelLosses")
            return
        end
    end
end

local function OnLegacyChallenge(achievementID, alreadyEarned)
    if alreadyEarned then return end
    local firstOne = not ns.cdb.earned.LEGACY1
    Trigger("LEGACY1")
    if ns.db.legacyComments and not firstOne then
        -- A moment after the game's own banner, so the two don't land together.
        C_Timer.After(2, function()
            local quips = L.LEGACY_QUIPS
            local quip = quips[math.random(#quips)]
            if ns.db.natSpeaks then ns.NatSaysText(quip) else Print(L.QUOTE:format(quip)) end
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
    if isSecret(message) or type(message) ~= "string" then return end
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
    if not ns.cdb.earned.VISIT_NAT and NpcID(unit) == NAT_NPC_ID then Trigger("VISIT_NAT") end
end

-- Fire damage outside of a fight: lava, or a campfire you walked into. Two hits in a row,
-- so a stray burning debuff does not count.
local function OnUnitCombat(unit, action, flagText, amount, schoolMask)
    if unit ~= "player" or isSecret(action) or isSecret(schoolMask) then return end
    if action ~= "WOUND" or schoolMask ~= 4 or ns.cdb.earned.HOT_FEET then return end
    if UnitAffectingCombat("player") then return end
    local now = GetTime()
    if now - lastFireHit <= 3 then Trigger("HOT_FEET") end
    lastFireHit = now
end

-- Every 10 seconds: idling, following, the time of day, the session length.
local function SlowTick()
    -- In some fights the game hides even your own AFK flag: then skip.
    local afk = UnitIsAFK("player")
    if not isSecret(afk) and afk and IsResting() then Inc("afkCitySeconds", 10) end
    if followStart and GetTime() - followStart >= 300 then Trigger("FOLLOWER") end
    local hour = tonumber(date("%H"))
    if hour and hour >= 3 and hour < 5 then Trigger("NIGHT_OWL") end
    if ns.cdb.sessionStart and time() - ns.cdb.sessionStart >= 6 * 3600 then Trigger("MARATHON") end
end

function handlers.PLAYER_ENTERING_WORLD(self, isInitialLogin)
    if isInitialLogin or not ns.cdb.sessionStart then
        ns.cdb.sessionStart = time()
        CheckRested()
    end
end

function handlers.PLAYER_DEAD() OnDeath() end

function handlers.PLAYER_LEVEL_UP()
    ns.cdb.lastLevelUp = time()
    C_Timer.After(1, CheckFeats)   -- UnitLevel updates slightly after the event
end

function handlers.PLAYER_MONEY() CheckFeats() end
function handlers.PLAYER_REGEN_ENABLED() CheckCamp() end
-- Auras change all the time: only look when one was added or removed.
-- In combat the game makes these fields secret: then skip, the campfire is
-- checked again when the fight ends (PLAYER_REGEN_ENABLED).
function handlers.UNIT_AURA(self, unit, info)
    if type(info) == "table" then
        local full, added, removed = info.isFullUpdate, info.addedAuras, info.removedAuraInstanceIDs
        if isSecret(full) or isSecret(added) or isSecret(removed) then return end
        if not full and not added and not removed then return end
    end
    CheckCamp()
end
function handlers.CHAT_MSG_SYSTEM(self, text) OnSystemMessage(text) end

function handlers.QUEST_TURNED_IN() Inc("quests") end
function handlers.QUEST_ACCEPTED() C_Timer.After(0.5, CheckFullLog) end
function handlers.ZONE_CHANGED_NEW_AREA() CheckZone() end

function handlers.LOOT_OPENED()
    if not (IsFishingLoot and IsFishingLoot()) then return end
    local awardsBefore = ns.SessionAwards()
    Inc("fish")
    if not ns.cdb.earned.FISH_CAPITAL and InCapital() then Trigger("FISH_CAPITAL") end
    -- Now and then, Nat has a word while you fish (never on top of a new tale).
    if ns.SessionAwards() == awardsBefore and ns.cdb.earned.FISH1 then Remark("FISH", FISH_REMARK_CHANCE) end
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
    if isSecret(title) or type(title) ~= "string" or title == "" or ns.cdb.books[title] then return end
    ns.cdb.books[title] = true
    Inc("books")
end

-- Back among the living (not a ghost): the clock for "Express Return" starts.
function handlers.PLAYER_ALIVE() if not UnitIsDeadOrGhost("player") then aliveAt = GetTime() end end
function handlers.PLAYER_UNGHOST() aliveAt = GetTime() end
function handlers.PLAYER_TARGET_CHANGED() CheckNat("target") end
function handlers.UPDATE_MOUSEOVER_UNIT() CheckNat("mouseover") end

-- At login (Core.lua): what the trackers learn from the game, their hooks and clocks.
function ns.InitTrackers()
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
    hooksecurefunc("JumpOrAscendStart", OnJump)
    if C_ChatInfo and C_ChatInfo.PerformEmote then hooksecurefunc(C_ChatInfo, "PerformEmote", OnEmote) end
    if RetrieveCorpse then hooksecurefunc("RetrieveCorpse", function() Inc("ghostRuns") end) end
    if AcceptResurrect then
        hooksecurefunc("AcceptResurrect", function()
            local who = not isSecret(lastResser) and lastResser and Ambiguate(lastResser, "none")
            local inParty, inRaid = who and UnitInParty(who), who and UnitInRaid(who)
            if who and not isSecret(inParty) and not isSecret(inRaid) and not inParty and not inRaid then
                Trigger("SAVED_BY_STRANGER")
            end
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
    C_Timer.NewTicker(0.1, FallTick)
    C_Timer.NewTicker(10, SlowTick)
end

ns.HookWorldMap, ns.CheckZone, ns.CheckCamp = HookWorldMap, CheckZone, CheckCamp
