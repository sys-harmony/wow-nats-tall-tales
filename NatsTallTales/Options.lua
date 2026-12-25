-- Nat's Tall Tales - Options: the options panel, the add-ons menu entry and the key binding
local ADDON, ns = ...
local L = ns.L

------------------------------------------------------------------------
-- Options panel (Game Menu > Options > AddOns > Nat's Tall Tales)
------------------------------------------------------------------------
local category
local settings = {}   -- registered settings, by saved key

local OPTIONS = {
    { header = "OPT_HEADER_SHARE" },
    { key = "announceGroup",  label = "OPT_GROUP",    tooltip = "OPT_GROUP_TT",    default = false },
    { key = "announceGuild",  label = "OPT_GUILD",    tooltip = "OPT_GUILD_TT",    default = false },
    { key = "share",          label = "OPT_SHARE",    tooltip = "OPT_SHARE_TT",    default = true },
    { key = "tooltip",        label = "OPT_TOOLTIP",  tooltip = "OPT_TOOLTIP_TT",  default = true },
    { key = "guildNews",      label = "OPT_GUILDNEWS", tooltip = "OPT_GUILDNEWS_TT", default = true },
    { header = "OPT_HEADER_DISPLAY" },
    { key = "sound",          label = "OPT_SOUND",    tooltip = "OPT_SOUND_TT",    default = true },
    { key = "natSpeaks",      label = "OPT_NATSPEAKS", tooltip = "OPT_NATSPEAKS_TT", default = true },
    { key = "natRemarks",     label = "OPT_REMARKS",  tooltip = "OPT_REMARKS_TT",  default = true },
    { key = "legacyComments", label = "OPT_LEGACY",   tooltip = "OPT_LEGACY_TT",   default = true },
    { key = "showMinimap",    label = "OPT_MINIMAP",  tooltip = "OPT_MINIMAP_TT",  default = true,
      onChange = function() ns.UpdateMinimapButton() end },
}

function ns.InitOptions()
    if category or not (Settings and Settings.RegisterVerticalLayoutCategory) then return end
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory(L.ADDON_NAME)

    if CreateSettingsButtonInitializer then
        layout:AddInitializer(CreateSettingsButtonInitializer(L.OPT_OPEN_JOURNAL, L.OPT_OPEN, function()
            ns.OpenJournalTo(nil)
        end, nil, true))
    end

    for _, option in ipairs(OPTIONS) do
        if option.header then
            if CreateSettingsListSectionHeaderInitializer then
                layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L[option.header]))
            end
        else
            local setting = Settings.RegisterAddOnSetting(category, "NatsTallTales_" .. option.key, option.key,
                ns.db, Settings.VarType.Boolean, L[option.label], option.default)
            if option.onChange then setting:SetValueChangedCallback(option.onChange) end
            Settings.CreateCheckbox(category, setting, L[option.tooltip])
            settings[option.key] = setting
        end
    end

    Settings.RegisterAddOnCategory(category)
end

-- Changes an option from code (a slash command) so the options panel stays in step.
function ns.SetOption(key, value)
    if settings[key] then
        settings[key]:SetValue(value)
    else
        ns.db[key] = value
    end
end

function ns.OpenOptions()
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    end
end

------------------------------------------------------------------------
-- Add-on compartment (the add-ons menu next to the minimap)
------------------------------------------------------------------------
function NatsTallTales_OnAddonCompartmentClick(addonName, mouseButton)
    if mouseButton == "RightButton" then
        ns.OpenOptions()
    else
        ns.ToggleJournal()
    end
end

-- Shared by the add-on compartment and the minimap button.
function ns.ShowSummaryTooltip(owner, anchor)
    local score, count, total = ns.Totals()
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
    GameTooltip_SetTitle(GameTooltip, L.ADDON_NAME)
    GameTooltip_AddNormalLine(GameTooltip, L.JOURNAL_COUNT:format(count, total))
    GameTooltip_AddNormalLine(GameTooltip, L.POINTS:format(score))
    GameTooltip_AddBlankLineToTooltip(GameTooltip)
    GameTooltip_AddInstructionLine(GameTooltip, L.COMPARTMENT_LEFT)
    GameTooltip_AddInstructionLine(GameTooltip, L.COMPARTMENT_RIGHT)
    GameTooltip:Show()
end

function NatsTallTales_OnAddonCompartmentEnter(addonName, menuButtonFrame)
    ns.ShowSummaryTooltip(menuButtonFrame, "ANCHOR_LEFT")
end

function NatsTallTales_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end

------------------------------------------------------------------------
-- Key binding (Options > Keybindings > AddOns)
------------------------------------------------------------------------
BINDING_HEADER_NATSTALLTALES = L.ADDON_NAME
BINDING_NAME_NATSTALLTALES_TOGGLE = L.OPT_OPEN_JOURNAL
