-- Nat's Tall Tales - Journal: the tale journal window
local ADDON, ns = ...
local L = ns.L

local SUMMARY = "SUMMARY"
local STATS   = "STATS"
local SECRET_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local TALE_HEIGHT, BAR_HEIGHT, HEADER_HEIGHT, MESSAGE_HEIGHT, STAT_HEIGHT = 122, 30, 32, 60, 22

-- The Statistics page: every counter the add-on keeps, grouped by the category of
-- the tales it feeds. Each label is STAT_ plus the counter name in capitals (StatLabel).
local STAT_GROUPS = {
    { cat = "LEVEL",   stats = { "kills", "dungeons" } },
    { cat = "SPLASH",  stats = { "deaths", "fallDeaths", "drownDeaths", "dungeonDeaths" } },
    { cat = "SURFACE", stats = { "ghostRuns", "spiritRes", "bandages" } },
    { cat = "WATER",   stats = { "fish" } },
    { cat = "TRAVEL",  stats = { "zones", "camps", "taxis", "books", "factions" } },
    { cat = "CHORES",  stats = { "quests", "abandons", "hearths", "binds" } },
    { cat = "GOLD",    stats = { "buybacks", "auctions", "auctionBuys" } },
    { cat = "SOCIAL",  stats = { "hugs", "needs", "duelLosses", "mails", "waves" } },
    { cat = "SILLY",   stats = { "jumps", "dances", "chickens", "barbers", "snacks", "drinks", "critters" } },
    { cat = "OOPS",    stats = { "wrongWay", "outOfRange", "bagsFull", "noMana", "mapOpens" } },
    { cat = "FLOW",    stats = { "afkCitySeconds" } },
}
ns.STAT_GROUPS = STAT_GROUPS

local function StatLabel(stat)
    local key = "STAT_" .. stat:gsub("(%l)(%u)", "%1_%2"):upper()
    return L[key] or stat
end
local RECENT_COUNT = 5

local journal          -- the window, created on first use
local selected = SUMMARY
local highlightID      -- tale to flash after opening from a banner

local function Number(n)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

local function SetProgress(bar, value, maximum, text)
    bar:SetMinMaxValues(0, math.max(maximum, 1))
    bar:SetValue(math.min(value, maximum))
    bar.Text:SetText(text or L.PROGRESS:format(Number(value), Number(maximum)))
end

local function CategoryTotals(cat)
    local earned, total = 0, 0
    for _, feat in ipairs(ns.Feats) do
        if cat == nil or feat.cat == cat then
            total = total + 1
            if ns.cdb.earned[feat.id] then earned = earned + 1 end
        end
    end
    return earned, total
end

local function TotalPoints()
    local earned, total = 0, 0
    for _, feat in ipairs(ns.Feats) do
        total = total + feat.points
        if ns.cdb.earned[feat.id] then earned = earned + feat.points end
    end
    return earned, total
end

------------------------------------------------------------------------
-- Tale card
------------------------------------------------------------------------
NatsTallTalesTaleMixin = {}

-- Colours: everything Nat says is gold, like the flavour text of an item tooltip.
-- Tales not earned yet use a light grey that stays readable on the greyed-out card.
local NAT_COLOR  = NORMAL_FONT_COLOR
local DONE_COLOR = HIGHLIGHT_FONT_COLOR
local DIM_COLOR  = CreateColor and CreateColor(0.78, 0.78, 0.78) or HIGHLIGHT_FONT_COLOR

function NatsTallTalesTaleMixin:Init(data)
    local feat = data.feat
    local earnedAt = ns.cdb.earned[feat.id]
    local hidden = feat.secret and not earnedAt
    local name, desc, quip = ns.FeatText(feat)
    if hidden then name, desc = L.SECRET_NAME, L.SECRET_DESC end
    self.feat, self.hidden = feat, hidden

    self.Label:SetText(name)
    self.Description:SetText(desc)
    self.Quip:SetText(earnedAt and L.QUOTE:format(quip) or "")
    self.Quip:SetTextColor(NAT_COLOR:GetRGB())

    local done = earnedAt ~= nil
    self.Icon.texture:SetTexture(hidden and SECRET_ICON or feat.icon)
    self.Icon.texture:SetDesaturated(not done)
    self.Background:SetDesaturated(not done)
    self.TitleBar:SetDesaturated(not done)
    self.Shield.Icon:SetDesaturated(not done)
    self.Label:SetTextColor((done and DONE_COLOR or DIM_COLOR):GetRGB())
    -- A secret's description is Nat teasing you: his colour.
    self.Description:SetTextColor(((hidden and NAT_COLOR) or (done and DONE_COLOR) or DIM_COLOR):GetRGB())

    self.Shield.Points:SetText(hidden and "?" or feat.points)
    self.Shield.Check:SetShown(done)
    self.Shield.CheckBackground:SetShown(done)
    self.Shield.Date:SetShown(done)
    if done then self.Shield.Date:SetText(date(L.DATE_FORMAT, earnedAt)) end

    local showBar = feat.stat and not done and not hidden
    self.Progress:SetShown(showBar)
    if showBar then
        local value = ns.cdb.stats[feat.stat] or 0
        if feat.stat == "afkCitySeconds" then
            SetProgress(self.Progress, math.floor(value / 60), feat.goal / 60,
                L.PROGRESS:format(Number(math.floor(math.min(value, feat.goal) / 60)), Number(feat.goal / 60)) .. " min")
        else
            SetProgress(self.Progress, value, feat.goal)
        end
    end

    self.SelectedOverlay:SetShown(feat.id == highlightID)
end

-- Shift-click pastes the tale into the chat box, like an item link.
function NatsTallTalesTaleMixin:OnClick()
    if self.hidden or not IsModifiedClick("CHATLINK") then return end
    local getWindow = ChatEdit_GetActiveWindow or (ChatFrameUtil and ChatFrameUtil.GetActiveWindow)
    local editBox = getWindow and getWindow()
    if editBox then
        local name, desc = ns.FeatText(self.feat)
        editBox:Insert(L.ANNOUNCE:format(name, desc))
    end
end

------------------------------------------------------------------------
-- List contents
------------------------------------------------------------------------
local function MatchesSearch(feat, text)
    local earned = ns.cdb.earned[feat.id]
    if feat.secret and not earned then return false end
    local name, desc, quip = ns.FeatText(feat)
    local haystack = (name .. "\n" .. desc .. "\n" .. (earned and quip or "")):lower()
    return haystack:find(text, 1, true) ~= nil
end

-- The rows of the page shown: search results, statistics, summary or one category.
local function BuildData()
    local data = {}
    local search = journal.SearchBox:GetText()
    search = search and strtrim(search):lower() or ""

    if search ~= "" then
        for _, feat in ipairs(ns.Feats) do
            if MatchesSearch(feat, search) then table.insert(data, { kind = "tale", feat = feat }) end
        end
        if #data == 0 then table.insert(data, { kind = "message", text = L.JOURNAL_NO_MATCH }) end
        return data
    end

    if selected == STATS then
        for _, group in ipairs(STAT_GROUPS) do
            table.insert(data, { kind = "header", text = ns.CategoryName(group.cat) })
            for i, stat in ipairs(group.stats) do
                local value = ns.cdb.stats[stat] or 0
                local text = (stat == "afkCitySeconds") and L.STAT_MINUTES:format(math.floor(value / 60)) or Number(value)
                table.insert(data, { kind = "stat", label = StatLabel(stat), value = text, odd = i % 2 == 1 })
            end
        end
    elseif selected == SUMMARY then
        for _, cat in ipairs(ns.Categories) do
            table.insert(data, { kind = "catbar", cat = cat })
        end
        table.insert(data, { kind = "header", text = L.JOURNAL_RECENT })
        local recent = {}
        for _, feat in ipairs(ns.Feats) do
            if ns.cdb.earned[feat.id] then table.insert(recent, feat) end
        end
        table.sort(recent, function(a, b) return ns.cdb.earned[a.id] > ns.cdb.earned[b.id] end)
        for i = 1, math.min(RECENT_COUNT, #recent) do
            table.insert(data, { kind = "tale", feat = recent[i] })
        end
        if #recent == 0 then table.insert(data, { kind = "message", text = L.JOURNAL_NOTHING }) end
    else
        for _, feat in ipairs(ns.Feats) do
            if feat.cat == selected then table.insert(data, { kind = "tale", feat = feat }) end
        end
    end
    return data
end

local SelectCategory   -- forward declaration

local function InitCategoryBar(bar, data)
    local earned, total = CategoryTotals(data.cat)
    bar.Name:SetText(ns.CategoryName(data.cat))
    SetProgress(bar.Progress, earned, total)
    bar:SetScript("OnClick", function() SelectCategory(data.cat) end)
end

local function Refresh()
    if not (journal and journal:IsShown()) then return end

    local pointsEarned, pointsTotal = TotalPoints()
    SetProgress(journal.PointsBar, pointsEarned, pointsTotal, L.PROGRESS:format(Number(pointsEarned), Number(pointsTotal)))
    local earned, total = CategoryTotals(nil)
    journal.CountText:SetText(L.JOURNAL_COUNT:format(earned, total))

    for _, button in ipairs(journal.CategoryButtons) do
        local isSelected = button.cat == selected
        if button.cat == SUMMARY or button.cat == STATS then
            button.Count:SetText("")
        else
            local e, t = CategoryTotals(button.cat)
            button.Count:SetText(("%d/%d"):format(e, t))
        end
        if isSelected then button:LockHighlight() else button:UnlockHighlight() end
        button:SetNormalFontObject(isSelected and GameFontHighlight or GameFontNormal)
    end

    journal.ScrollBox:SetDataProvider(CreateDataProvider(BuildData()), ScrollBoxConstants.RetainScrollPosition)
end
ns.RefreshJournal = Refresh

-- A counter moved (a jump, a quest...) while the journal is open: refresh it, at
-- most four times a second, so the progress bars follow without any cost when closed.
local refreshPending = false
function ns.OnStatChanged()
    if refreshPending or not (journal and journal:IsShown()) then return end
    refreshPending = true
    C_Timer.After(0.25, function()
        refreshPending = false
        Refresh()
    end)
end

SelectCategory = function(cat)
    selected = cat
    ns.db.journal.category = cat
    highlightID = nil
    if journal.SearchBox:GetText() ~= "" then journal.SearchBox:SetText("") end
    Refresh()
    journal.ScrollBox:ScrollToBegin()
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
local function CreateJournal()
    local f = CreateFrame("Frame", "NatsTallTalesJournal", UIParent, "PortraitFrameTemplate")
    f:SetSize(920, 575)
    f:SetPoint("CENTER")
    f:SetToplevel(true)
    f:SetFrameStrata("HIGH")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    tinsert(UISpecialFrames, f:GetName())   -- Escape closes it

    if f.SetPortraitToAsset then f:SetPortraitToAsset("Interface\\Icons\\Achievement_Profession_Fishing_OldManBarlowned") end
    if f.SetTitle then f:SetTitle(L.ADDON_NAME) end

    local background = f:CreateTexture(nil, "BACKGROUND")
    background:SetAtlas("Legacy-Challenge-BG")
    background:SetPoint("TOPLEFT", 2, -22)
    background:SetPoint("BOTTOMRIGHT", -2, 2)

    -- Header: search on the left, points on the right.
    local search = CreateFrame("EditBox", nil, f, "SearchBoxTemplate")
    search:SetSize(230, 20)
    search:SetPoint("TOPLEFT", 80, -36)
    search:HookScript("OnTextChanged", function() highlightID = nil; Refresh() end)
    f.SearchBox = search

    local shield = f:CreateTexture(nil, "ARTWORK")
    shield:SetAtlas("ui-achievement-shield-2")
    shield:SetSize(30, 33)
    shield:SetPoint("TOPLEFT", 360, -28)

    local points = CreateFrame("StatusBar", nil, f, "NatsTallTalesProgressBarTemplate")
    points:SetSize(330, 16)
    points:SetPoint("LEFT", shield, "RIGHT", 12, -2)
    f.PointsBar = points

    local count = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    count:SetPoint("LEFT", points, "RIGHT", 18, 0)
    f.CountText = count

    -- Left: categories.
    f.CategoryButtons = {}
    local previous
    local list = { SUMMARY, STATS }
    for _, cat in ipairs(ns.Categories) do table.insert(list, cat) end
    for _, cat in ipairs(list) do
        local button = CreateFrame("Button", nil, f, "NatsTallTalesCategoryButtonTemplate")
        button.cat = cat
        button:SetText((cat == SUMMARY and L.JOURNAL_SUMMARY) or (cat == STATS and L.JOURNAL_STATS) or ns.CategoryName(cat))
        if previous then
            button:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, cat == ns.Categories[1] and -10 or -2)
        else
            button:SetPoint("TOPLEFT", 16, -76)
        end
        button:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            SelectCategory(cat)
        end)
        table.insert(f.CategoryButtons, button)
        previous = button
    end

    local divider = f:CreateTexture(nil, "ARTWORK")
    divider:SetAtlas("Legacy-Tree-Frame-divider-Vertical")
    divider:SetSize(12, 490)
    divider:SetPoint("TOPLEFT", 328, -70)

    -- Right: the scrolling list of tales.
    local scrollBox = CreateFrame("Frame", nil, f, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT", 350, -72)
    scrollBox:SetPoint("BOTTOMRIGHT", -30, 10)
    local scrollBar = CreateFrame("EventFrame", nil, f, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 8, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 8, 0)
    f.ScrollBox = scrollBox

    local view = CreateScrollBoxListLinearView(2, 8, 0, 0, 4)
    view:SetElementFactory(function(factory, data)
        if data.kind == "tale" then
            factory("NatsTallTalesTaleTemplate", function(card, d) card:Init(d) end)
        elseif data.kind == "catbar" then
            factory("NatsTallTalesCategoryBarTemplate", InitCategoryBar)
        elseif data.kind == "header" then
            factory("NatsTallTalesHeaderTemplate", function(header, d) header.Text:SetText(d.text) end)
        elseif data.kind == "stat" then
            factory("NatsTallTalesStatRowTemplate", function(row, d)
                row.Label:SetText(d.label)
                row.Value:SetText(d.value)
                row.Stripe:SetShown(d.odd)
            end)
        else
            factory("NatsTallTalesMessageTemplate", function(msg, d) msg.Text:SetText(d.text) end)
        end
    end)
    view:SetElementExtentCalculator(function(_, data)
        if data.kind == "tale" then return TALE_HEIGHT
        elseif data.kind == "catbar" then return BAR_HEIGHT
        elseif data.kind == "header" then return HEADER_HEIGHT
        elseif data.kind == "stat" then return STAT_HEIGHT end
        return MESSAGE_HEIGHT
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    f:SetScript("OnShow", function()
        PlaySound(SOUNDKIT.ACHIEVEMENT_MENU_OPEN)
        Refresh()
    end)
    f:SetScript("OnHide", function()
        PlaySound(SOUNDKIT.ACHIEVEMENT_MENU_CLOSE)
        highlightID = nil
    end)
    return f
end

local function GetJournal()
    if not journal then
        journal = CreateJournal()
        local saved = ns.db.journal.category
        if saved == STATS then selected = STATS end
        for _, cat in ipairs(ns.Categories) do
            if saved == cat then selected = saved end
        end
    end
    return journal
end

function ns.ToggleJournal()
    local f = GetJournal()
    f:SetShown(not f:IsShown())
end
NatsTallTales_ToggleJournal = ns.ToggleJournal   -- key binding

-- Opens the journal on a tale's category, scrolled to it and highlighted.
function ns.OpenJournalTo(feat)
    local f = GetJournal()
    if not feat then f:Show(); return end
    selected = feat.cat
    ns.db.journal.category = feat.cat
    highlightID = feat.id
    if f.SearchBox:GetText() ~= "" then f.SearchBox:SetText("") end
    if f:IsShown() then Refresh() else f:Show() end
    f.ScrollBox:ScrollToElementDataByPredicate(function(data)
        return data.kind == "tale" and data.feat.id == feat.id
    end, ScrollBoxConstants.AlignCenter, 0, ScrollBoxConstants.NoScrollInterpolation)
end
