-- Nat's Tall Tales - Nat: Nat speaking: his portrait and his line, in the game's talking head
local ADDON, ns = ...
local L = ns.L

------------------------------------------------------------------------
-- Nat speaks (Nat.xml): Nat Pagle's portrait and his line, in a copy of the
-- game's talking head. One line at a time, in the order they come. Like the
-- game's own talking head, he sits at the bottom of the alert chain: banners
-- stack above him while he speaks (Alerts.lua registers him).
-- A line can carry a callback, called once Nat is done with it (read, skipped or
-- silenced): the parade uses it to show the next tale. Nat never starts a line
-- in combat; he waits for the end of the fight.
------------------------------------------------------------------------
local NAT_NPC_ID   = 12919   -- Nat Pagle, Dustwallow Marsh
local TALK_ANIM    = 60      -- the "talk" animation of character models

local queue = {}   -- lines waiting their turn: { text = ..., onDone = ... }

-- Reading time: about 20 characters a second, between 4 and 8 seconds.
local function Duration(text)
    local chars = #text:gsub("[\128-\191]", "")   -- UTF-8: count characters, not bytes
    return math.max(4, math.min(8, 2.5 + chars * 0.05))
end

NatsTallTalesNatMixin = {}

function NatsTallTalesNatMixin:OnLoad()
    self.talking, self.closing, self.line = false, false, 0
    self.Name:ClearAllPoints()
    self.Name:SetPoint("TOPLEFT", self.Portrait, "TOPRIGHT", 2, -19)   -- as in TalkingHeadUI.lua
    self.Name:SetPoint("RIGHT", -42, 0)
    -- Nat is neutral: use the game's parchment "neutral" talking head when the client has it.
    local kit = "TalkingHeads-Neutral"
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(kit .. "-TextBackground") then
        self.TextBackground:SetAtlas(kit .. "-TextBackground", true)
        self.Portrait:SetAtlas(kit .. "-PortraitFrame", true)
        self.Model.PortraitBg:SetAtlas(kit .. "-PortraitBg", true)
        self.Name:SetTextColor(0.33, 0.16, 0.02)
        self.Name:SetShadowColor(0, 0, 0, 0)
        self.Text:SetTextColor(0, 0, 0)
        self.Text:SetShadowColor(0, 0, 0, 0)
    end
    self.Model:SetScript("OnModelLoaded", function(model)
        model:SetPortraitZoom(1)
        model:SetAnimation(self.talking and TALK_ANIM or 0)
    end)
    -- Lines held back by a fight start when it ends.
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:SetScript("OnEvent", function(frame) frame:SpeakNext() end)
    self:SetScript("OnEnter", self.OnEnter)
    self:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

function NatsTallTalesNatMixin:OnEnter()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip_SetTitle(GameTooltip, L.NAT_NAME)
    GameTooltip_AddInstructionLine(GameTooltip, L.NAT_HINT_SKIP)
    GameTooltip_AddInstructionLine(GameTooltip, L.NAT_HINT_QUIET)
    GameTooltip:Show()
end

-- Where the first alert banner would go (the bottom of AlertFrame, on its side),
-- or above the game's own talking head if it is speaking too.
local JUSTIFY = { LEFT = "BOTTOMLEFT", CENTER = "BOTTOM", RIGHT = "BOTTOMRIGHT" }

function NatsTallTalesNatMixin:Place()
    self:ClearAllPoints()
    if TalkingHeadFrame and TalkingHeadFrame:IsShown() then
        self:SetPoint("BOTTOM", TalkingHeadFrame, "TOP", 0, 0)
    elseif AlertFrame then
        local point = JUSTIFY[AlertFrame.GetJustification and AlertFrame:GetJustification() or "CENTER"] or "BOTTOM"
        self:SetPoint(point, AlertFrame, point, 0, 0)
    else
        self:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 128)
    end
end

function NatsTallTalesNatMixin:ShowModel(line)
    local model, fallback = self.Model, self.Fallback
    model:Show()
    fallback:Hide()
    model:ClearModel()
    model:SetCreature(NAT_NPC_ID)
    -- The game may not know Nat's model yet: show the old fisherman's icon instead of an empty frame.
    C_Timer.After(1, function()
        if self.line == line and self:IsShown() and not (model.GetModelFileID and model:GetModelFileID()) then
            model:Hide()
            fallback:Show()
        end
    end)
end

-- Starts the next waiting line, unless Nat is busy or the player is fighting.
function NatsTallTalesNatMixin:SpeakNext()
    if self:IsShown() or InCombatLockdown() then return end
    local entry = table.remove(queue, 1)
    if entry then self:Speak(entry) end
end

function NatsTallTalesNatMixin:Speak(entry)
    local text = entry.text
    self.current = entry
    self.Name:SetText(L.NAT_NAME)
    self.Text:SetText(text)
    self:Place()
    self:SetAlpha(0)
    self:Show()
    self.talking = true
    -- Each line gets a number, so a timer left over from the previous line leaves this one alone.
    self.line = (self.line or 0) + 1
    local line = self.line
    self:ShowModel(line)
    self.FadeOut:Stop()
    self.FadeIn:Play()
    self.Glows:Play()
    local duration = Duration(text)
    self.closeTimer = C_Timer.NewTimer(duration, function() self:Close() end)
    C_Timer.After(math.min(3, duration - 1), function()
        if self.line ~= line then return end
        self.talking = false
        if self:IsShown() then self.Model:SetAnimation(0) end
    end)
end

function NatsTallTalesNatMixin:Close()
    if self.closing or not self:IsShown() then return end
    self.closing = true
    if self.closeTimer then self.closeTimer:Cancel(); self.closeTimer = nil end
    self.FadeIn:Stop()
    self.FadeOut:Play()
end

function NatsTallTalesNatMixin:OnFadedOut()
    self.closing = false
    self:Hide()
    local entry = self.current
    self.current = nil
    if entry and entry.onDone then entry.onDone() end   -- may hand Nat the next tale
    self:SpeakNext()
end

-- Click: skip to the next line. Right-click: Nat keeps quiet for the rest of
-- this parade; lines already waiting are dropped (their tales still show).
function NatsTallTalesNatMixin:OnClick(button)
    if button == "RightButton" then
        ns.OnNatSilenced()
        local dropped = queue
        queue = {}
        for _, entry in ipairs(dropped) do
            if entry.onDone then entry.onDone() end
        end
    end
    self:Close()
end

------------------------------------------------------------------------
-- Public
------------------------------------------------------------------------
-- Nat says a line now, or after the ones before it. onDone (optional) is called
-- once he is done with it, or right away if he will not say it.
function ns.NatSaysText(text, onDone)
    if not ns.db.natSpeaks or not text or text == "" then
        if onDone then onDone() end
        return
    end
    table.insert(queue, { text = text, onDone = onDone })
    NatsTallTalesNatFrame:SpeakNext()
end

-- Nat tells the line of a tale.
function ns.NatSays(feat, onDone)
    local _, _, quip = ns.FeatText(feat)
    ns.NatSaysText(quip, onDone)
end
