-- Nat's Tall Tales - Alerts: the banners, their sounds and the parade of tales earned together
local ADDON, ns = ...
local L = ns.L

------------------------------------------------------------------------
-- Banners
--   Every tale uses the game's achievement banner, with 1 to 3 stars next to
--   "Nat tells a tale..." depending on its points. The Legend tales use the
--   legendary loot banner.
--   Tales earned together form a batch, shown in one single file as a crescendo:
--   1 star first, then 2, then 3, the Legends last.
-- Nat
--   Nat reads every tale. The parade follows his pace: one banner at a time, held
--   on screen while he speaks, then the next. A click on Nat skips to the next
--   tale, a right-click silences him for the rest of the batch (the remaining
--   banners then come two by two). In combat the banners come as usual and Nat
--   reads their lines once the fight is over.
-- Sounds
--   Every tale plays a catch: the bobber's splash when a fish bites, then the
--   reel-in the game plays when you land a fish. Serious tales follow it with the
--   achievement fanfare, the Legends with the legendary loot sound.
------------------------------------------------------------------------
local SOUND_BITE        = 569816   -- Sound/Spells/Tradeskills/FishBite.ogg (file ID): the bite splash
local SOUND_REEL        = SOUNDKIT.FISHING_REEL_IN or 3407
local SOUND_ACHIEVEMENT = 12891    -- "UI_Alert_AchievementGained", the game's achievement fanfare
local SOUND_LEGENDARY   = SOUNDKIT.UI_LEGENDARY_LOOT_TOAST
local REEL_DELAY        = 0.6      -- seconds between the splash and the reel-in
local FINALE_DELAY      = 1.2      -- seconds between the splash and the fanfare
local GATHER_DELAY      = 0.3      -- tales earned within this time form one batch
local WAIT_POLL         = 0.5      -- how often a waiting Legend checks the banners above it
local MAX_HOLD          = 20       -- a banner never waits longer than this for Nat
local RELEASE_DELAY     = 0.2      -- the banner leaves just after Nat
-- The game's own star strip, as drawn on its recipe banner (AlertFrameSystems.lua).
local STARS = {
    "|TInterface\\LootFrame\\toast-star:12:12:0:0:32:32:0:21:0:21|t",
    "|TInterface\\LootFrame\\toast-star-2:12:24:0:0:64:32:0:42:0:21|t",
    "|TInterface\\LootFrame\\toast-star-3:12:36:0:0:64:32:0:64:0:21|t",
}

function ns.BannerFor(feat)
    return feat.legendary and "legendary" or "achievement"
end

function ns.StarsFor(feat)
    if feat.points <= 5 then return 1 elseif feat.points <= 15 then return 2 end
    return 3
end

local lastCatch = -math.huge

local function Play(kit)
    if not ns.db.sound then return false end
    local ok, willPlay = pcall(PlaySound, kit, "Master")
    return ok and willPlay
end

local function PlayTaleSound(feat)
    if not ns.db.sound then return end
    -- Two banners often pop at the same moment: one catch is enough.
    local now = GetTime()
    local catch = now - lastCatch > 0.4
    if catch then
        lastCatch = now
        local ok, willPlay = pcall(PlaySoundFile, SOUND_BITE, "Master")
        if ok and willPlay then
            C_Timer.After(REEL_DELAY, function() Play(SOUND_REEL) end)
        else
            Play(SOUND_REEL)   -- no splash in this client: the reel-in alone
        end
    end
    local finale = (feat.legendary and SOUND_LEGENDARY) or (feat.serious and SOUND_ACHIEVEMENT)
    if finale then
        C_Timer.After(catch and FINALE_DELAY or 0, function() Play(finale) end)
    end
end

------------------------------------------------------------------------
-- Nat's pace
------------------------------------------------------------------------
local pacing = false       -- a tale is on screen and Nat is reading it
local pacedFeat            -- the tale handed to the game, waiting for its banner
local natSilenced = false  -- right-click on Nat: no Nat until this parade ends
local Pump                 -- defined with the parade below

local function NatPaces()
    return ns.db.natSpeaks and not natSilenced and not InCombatLockdown()
end

-- Holds a banner on screen: the game will not start its exit by itself.
local function HoldBanner(frame)
    if frame and frame.SetExternallyManagedOutroAnimation then
        frame.natHeld = true
        frame:SetExternallyManagedOutroAnimation(true)
    end
end

-- Gives the banner back to the game, which lets it leave as usual (not while hovered).
local function ReleaseBanner(frame)
    if not (frame and frame.natHeld) then return end
    frame.natHeld = nil
    frame:SetExternallyManagedOutroAnimation(false)
    AlertFrame_PauseOutAnimation(frame)
    if not frame:IsMouseOver() then AlertFrame_PlayOutAnimation(frame, RELEASE_DELAY) end
end

local function OnBannerShown(feat, frame)
    PlayTaleSound(feat)
    if frame then frame.natHeld = nil end
    if feat == pacedFeat then
        pacedFeat = nil
        HoldBanner(frame)
        local finished = false
        local function done()
            if finished then return end
            finished = true
            ReleaseBanner(frame)
            pacing = false
            Pump()
        end
        C_Timer.After(MAX_HOLD, done)   -- never stall the parade
        ns.NatSays(feat, done)
    elseif ns.db.natSpeaks and not natSilenced then
        ns.NatSays(feat)   -- a banner shown in combat: Nat reads it after the fight
    end
end

-- Right-click on Nat (Nat.lua): he keeps quiet until the end of this parade.
function ns.OnNatSilenced()
    natSilenced = true
end

------------------------------------------------------------------------
-- Set-up functions (called by the game's alert system)
------------------------------------------------------------------------
-- Mirrors AchievementAlertFrame_SetUp from the game, with our texts.
local function SetUpAchievement(frame, feat)
    local name = ns.FeatText(feat)
    local useAtlasSize = TextureKitConstants and TextureKitConstants.UseAtlasSize
    local shieldPoints, shieldIcon, unlocked = frame.Shield.Points, frame.Shield.Icon, frame.Unlocked
    if frame.SetExternallyManagedOutroAnimation then frame:SetExternallyManagedOutroAnimation(false) end
    frame.feat = feat
    frame.id = nil

    frame:SetHeight(101)
    frame.Background:SetAtlas("ui-achievement-alert-background", useAtlasSize)
    frame.Icon.Overlay:SetAtlas("ui-achievement-iconframe", useAtlasSize)
    frame.Icon.Overlay:SetPoint("CENTER", -1, 1)
    frame.Icon:SetPoint("TOPLEFT", -4, -15)
    frame.Shield:SetPoint("TOPRIGHT", -8, -15)
    frame.GuildName:Hide()
    frame.GuildBorder:Hide()
    frame.GuildBanner:Hide()
    frame.glow:SetAtlas("ui-achievement-glow-glow", useAtlasSize)
    frame.shine:SetAtlas("ui-achievement-glow-shine", useAtlasSize)
    frame.shine:SetPoint("BOTTOMLEFT", 0, 8)

    frame.Name:SetText(name)
    unlocked:SetPoint("TOP", 7, -23)
    unlocked:SetText(L.TOAST_HEADER .. " " .. STARS[ns.StarsFor(feat)])

    if AchievementShield_SetPoints then
        AchievementShield_SetPoints(feat.points, shieldPoints, GameFontNormal, GameFontNormalSmall)
    else
        shieldPoints:SetText(feat.points)
    end
    shieldPoints:SetPoint("CENTER", 2, -2)
    shieldPoints:SetVertexColor(1, 1, 1)
    shieldPoints:Show()
    shieldIcon:SetAtlas("ui-achievement-shield-2", useAtlasSize)
    shieldIcon:Show()

    frame.Icon.Texture:SetTexture(feat.icon)
    OnBannerShown(feat, frame)
    return true
end

local function SetUpLegendary(frame, feat)
    local name = ns.FeatText(feat)
    if frame.SetExternallyManagedOutroAnimation then frame:SetExternallyManagedOutroAnimation(false) end
    frame.feat = feat
    frame.hyperlink = nil

    -- The banner's fixed "Legendary" label has no key: find it once and make it Nat's.
    if not frame.natLabel then
        for _, region in ipairs({ frame:GetRegions() }) do
            if region.GetText and region ~= frame.ItemName and region:GetText() == LEGENDARY_ITEM_LOOT_LABEL then
                frame.natLabel = region
            end
        end
    end
    if frame.natLabel then frame.natLabel:SetText(L.TOAST_HEADER) end

    frame.Icon:SetTexture(feat.icon)
    frame.ItemName:SetText(name)
    local color = ColorManager and ColorManager.GetColorDataForItemQuality
        and ColorManager.GetColorDataForItemQuality(Enum.ItemQuality.Legendary)
    if color then
        frame.ItemName:SetVertexColor(color.r, color.g, color.b)
    else
        frame.ItemName:SetVertexColor(1, 0.5, 0)
    end
    frame.Background2.animIn:Play()
    frame.Background3.animIn:Play()
    OnBannerShown(feat, frame)
    return true
end

------------------------------------------------------------------------
-- Click and hover (shared by both banners)
------------------------------------------------------------------------
function NatsTallTalesAlert_OnClick(self, button, down)
    if AlertFrame_OnClick(self, button, down) then return end   -- right click dismisses
    ns.OpenJournalTo(self.feat)
end

function NatsTallTalesAlert_OnEnter(self)
    AlertFrame_PauseOutAnimation(self)
    local feat = self.feat
    if not feat then return end
    local name, desc, quip = ns.FeatText(feat)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip_SetTitle(GameTooltip, name)
    GameTooltip_AddHighlightLine(GameTooltip, desc)
    GameTooltip_AddHighlightLine(GameTooltip, L.POINTS:format(feat.points))
    GameTooltip_AddBlankLineToTooltip(GameTooltip)
    -- Nat's line in gold, like the flavour text of an item.
    GameTooltip_AddNormalLine(GameTooltip, L.QUOTE:format(quip))
    GameTooltip:Show()
end

function NatsTallTalesAlert_OnLeave(self)
    GameTooltip:Hide()
    AlertFrame_ResumeOutAnimation(self)
end

------------------------------------------------------------------------
-- Fallback toast, used only if the game's alert system is not available.
------------------------------------------------------------------------
local fallback, queue = nil, {}

local function CreateFallback()
    local f = CreateFrame("Frame", "NatsTallTalesFallbackToast", UIParent, "BackdropTemplate")
    f:SetSize(360, 78)
    f:SetPoint("TOP", 0, -150)
    f:SetFrameStrata("HIGH")
    f:Hide()
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    f:SetBackdropColor(0.10, 0.07, 0.02, 0.95)
    f:SetBackdropBorderColor(1, 0.82, 0, 1)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(50, 50)
    f.icon:SetPoint("LEFT", 12, 0)
    f.header = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.header:SetPoint("TOPLEFT", f.icon, "TOPRIGHT", 10, -4)
    f.name = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    f.name:SetPoint("TOPLEFT", f.header, "BOTTOMLEFT", 0, -4)
    f.name:SetPoint("RIGHT", -12, 0)
    f.name:SetJustifyH("LEFT")
    local anim = f:CreateAnimationGroup()
    local a1 = anim:CreateAnimation("Alpha"); a1:SetFromAlpha(0); a1:SetToAlpha(1); a1:SetDuration(0.3); a1:SetOrder(1)
    local a2 = anim:CreateAnimation("Alpha"); a2:SetFromAlpha(1); a2:SetToAlpha(1); a2:SetDuration(4.5); a2:SetOrder(2)
    local a3 = anim:CreateAnimation("Alpha"); a3:SetFromAlpha(1); a3:SetToAlpha(0); a3:SetDuration(0.7); a3:SetOrder(3)
    f.anim = anim
    return f
end

local function ShowNextFallback()
    local feat = table.remove(queue, 1)
    if not feat then fallback:Hide(); return end
    fallback.icon:SetTexture(feat.icon)
    fallback.header:SetText(L.TOAST_HEADER .. " " .. STARS[ns.StarsFor(feat)])
    fallback.name:SetText((ns.FeatText(feat)))
    fallback:Show()
    fallback.anim:Stop()
    fallback.anim:Play()
    OnBannerShown(feat)
end

------------------------------------------------------------------------
-- Public
------------------------------------------------------------------------
local systems = {}

function ns.InitAlerts()
    if not (AlertFrame and AlertFrame.AddQueuedAlertFrameSubSystem) then return end
    -- Nat's talking head joins the alert chain right after the game's own talking head
    -- (priority 0, TalkingHeadUI.lua): while he speaks, every banner stacks above him.
    -- Like the game's, his frame is a ContainedAlertFrame (Nat.xml): the chain needs that.
    if AlertFrame.AddExternallyAnchoredSubSystem and NatsTallTalesNatFrame then
        local ok, nat = pcall(AlertFrame.AddExternallyAnchoredSubSystem, AlertFrame, NatsTallTalesNatFrame)
        if ok and nat and AlertFrame.SetSubSystemAnchorPriority then
            AlertFrame:SetSubSystemAnchorPriority(nat, 1)
        end
    end
    -- 2 banners of each kind on screen, unlimited queue: a first login can unlock dozens of tales.
    local function Add(template, setUp)
        local ok, system = pcall(AlertFrame.AddQueuedAlertFrameSubSystem, AlertFrame, template, setUp, 2, math.huge)
        return ok and system or nil
    end
    systems.achievement = Add("NatsTallTalesAchievementAlertTemplate", SetUpAchievement)
    systems.legendary   = Add("NatsTallTalesLegendaryAlertTemplate", SetUpLegendary)
end

-- The achievement banner's shield runs code of the game's achievement window,
-- which loads on demand: load it first, as the game does before its own banners.
local function LoadAchievementUI()
    if not AchievementShield_OnLoad and AchievementFrame_LoadUI then pcall(AchievementFrame_LoadUI) end
end

-- Shows a tale's banner now (or queues it in the game's alert system).
function ns.ShowTale(feat)
    local system = systems[ns.BannerFor(feat)] or systems.achievement
    if system == systems.achievement then LoadAchievementUI() end
    if system and pcall(system.AddAlert, system, feat) then return end
    -- Something went wrong with the game's banners: fall back to our own toast.
    fallback = fallback or CreateFallback()
    if not fallback.anim:GetScript("OnFinished") then
        fallback.anim:SetScript("OnFinished", function() fallback:Hide(); ShowNextFallback() end)
    end
    table.insert(queue, feat)
    if not fallback:IsShown() then ShowNextFallback() end
end

------------------------------------------------------------------------
-- The parade: one single file, in crescendo
------------------------------------------------------------------------
local incoming = {}   -- tales of the batch being gathered, in the order they were earned
local waiting = {}    -- tales waiting for their banner, in display order
local gatherTimer, pumpScheduled

local function Busy(system)
    return system and (system:GetNumVisibleAlerts() + system:GetNumQueuedAlerts()) > 0
end

-- Hands the waiting tales to the game, in order.
--   With Nat: one tale at a time, the next one when he has finished.
--   Without Nat (option off, right-click, combat): two by two, and a Legend waits
--   until every banner before it is gone, so it closes the parade on its own.
Pump = function()
    pumpScheduled = false
    while waiting[1] do
        local feat = waiting[1]
        if NatPaces() then
            if pacing then return end
            table.remove(waiting, 1)
            pacing, pacedFeat = true, feat
            ns.ShowTale(feat)
            return
        end
        if feat.legendary and Busy(systems.achievement) then
            if not pumpScheduled then
                pumpScheduled = true
                C_Timer.After(WAIT_POLL, Pump)
            end
            return
        end
        table.remove(waiting, 1)
        ns.ShowTale(feat)
    end
    if not pacing then natSilenced = false end   -- the parade is over
end

-- Puts a batch of tales in the parade: smallest first, Legends last, ties in the
-- order they were earned.
function ns.ShowBatch(feats)
    local order = {}
    for i, feat in ipairs(feats) do order[feat] = i end
    local sorted = {}
    for i, feat in ipairs(feats) do sorted[i] = feat end
    table.sort(sorted, function(a, b)
        if (a.legendary or false) ~= (b.legendary or false) then return not a.legendary end
        if a.points ~= b.points then return a.points < b.points end
        return order[a] < order[b]
    end)
    for _, feat in ipairs(sorted) do table.insert(waiting, feat) end
    Pump()
end

-- Called for every new tale: tales earned together (a first login) form one batch.
function ns.QueueTale(feat)
    table.insert(incoming, feat)
    if gatherTimer then gatherTimer:Cancel() end
    gatherTimer = C_Timer.NewTimer(GATHER_DELAY, function()
        gatherTimer = nil
        local batch = incoming
        incoming = {}
        ns.ShowBatch(batch)
    end)
end

-- /nat test: a small parade with Nat, without earning anything.
function ns.ShowSampleTales()
    local feats = {}
    for _, id in ipairs({ "LEGEND40", "LVL60", "LVL10", "QUEST250", "FALL10" }) do
        table.insert(feats, ns.FeatByID[id])
    end
    ns.ShowBatch(feats)
end
