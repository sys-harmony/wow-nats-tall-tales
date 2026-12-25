-- luacheck configuration (https://luacheck.readthedocs.io).
-- WoW: Forever runs Lua 5.1 (in game: /run print(_VERSION)).
std = "lua51"
max_line_length = false
-- Event handlers and callbacks receive arguments they do not always need.
unused_args = false

include_files = { "NatsTallTales/**/*.lua" }

ignore = {
    "211/ADDON", -- local ADDON, ns = ...: not every file needs the addon name
    "542",       -- empty if branches, kept on purpose to document a case
}

-- Globals the addon defines: saved variables, slash commands, key bindings,
-- XML mixins and functions named in the TOC.
globals = {
    "BINDING_HEADER_NATSTALLTALES", "BINDING_NAME_NATSTALLTALES_TOGGLE",
    "NatsTallTales_OnAddonCompartmentClick", "NatsTallTales_OnAddonCompartmentEnter",
    "NatsTallTales_OnAddonCompartmentLeave", "NatsTallTales_ToggleJournal",
    "NatsTallTalesAlert_OnClick", "NatsTallTalesAlert_OnEnter", "NatsTallTalesAlert_OnLeave",
    "NatsTallTalesCharDB", "NatsTallTalesDB", "NatsTallTalesNatMixin", "NatsTallTalesTaleMixin",
    "SLASH_NATSTALLTALES1", "SLASH_NATSTALLTALES2", "SlashCmdList",
}

-- The WoW API the addon reads. A name missing here is either new API to add,
-- or a typo.
read_globals = {
    "AcceptResurrect", "AchievementFrame_LoadUI", "AchievementShield_OnLoad", "AchievementShield_SetPoints",
    "AlertFrame", "AlertFrame_OnClick",
    "AlertFrame_PauseOutAnimation", "AlertFrame_PlayOutAnimation", "AlertFrame_ResumeOutAnimation",
    "Ambiguate", "BreakUpLargeNumbers", "BuybackItem", "C_AddOns", "C_ChatInfo", "C_Item", "C_Map",
    "C_PlayerInteractionManager", "C_QuestLog", "C_Spell", "C_Texture", "C_Timer", "C_UnitAuras",
    "CanMerchantRepair", "ChatEdit_GetActiveWindow", "ChatFrameUtil", "ColorManager", "CreateColor",
    "CreateDataProvider", "CreateFrame", "CreateScrollBoxListLinearView",
    "CreateSettingsButtonInitializer", "CreateSettingsListSectionHeaderInitializer", "date",
    "DEFAULT_CHAT_FRAME", "DUEL_WINNER_KNOCKOUT", "DUEL_WINNER_RETREAT", "Enum", "GameFontHighlight",
    "GameFontNormal", "GameFontNormalSmall", "GameTooltip", "GameTooltip_AddBlankLineToTooltip",
    "GameTooltip_AddHighlightLine", "GameTooltip_AddInstructionLine", "GameTooltip_AddNormalLine",
    "GameTooltip_SetTitle", "GetAddOnMetadata", "GetCursorPosition", "GetInventoryItemDurability",
    "GetInventoryItemID", "GetLocale", "GetMinimapShape", "GetMoney", "GetNormalizedRealmName", "GetNumGroupMembers",
    "GetRepairAllCost", "GetSpellInfo", "GetStatistic", "GetTime", "GetXPExhaustion",
    "HIGHLIGHT_FONT_COLOR", "hooksecurefunc", "InCombatLockdown", "IsFalling", "IsFishingLoot",
    "IsFlying", "IsInGroup", "IsInGuild", "IsInRaid", "IsModifiedClick", "IsResting", "issecretvalue",
    "IsSwimming", "ItemTextGetItem", "LE_PARTY_CATEGORY_HOME", "LE_PARTY_CATEGORY_INSTANCE", "LEGENDARY_ITEM_LOOT_LABEL", "Minimap", "NatsTallTalesNatFrame",
    "NORMAL_FONT_COLOR", "PlaySound", "PlaySoundFile", "RANDOM_ROLL_RESULT", "RepairAllItems",
    "RetrieveCorpse", "RollOnLoot", "ScrollBoxConstants", "ScrollUtil", "SendChatMessage", "Settings",
    "SOUNDKIT", "strsplit", "strtrim", "TakeTaxiNode", "TalkingHeadFrame", "TextureKitConstants",
    "time", "tinsert", "TooltipDataProcessor", "UIParent", "UISpecialFrames", "UnitAffectingCombat",
    "UnitCanAttack", "UnitExists", "UnitFactionGroup", "UnitGUID", "UnitHealth", "UnitHealthMax",
    "UnitInParty", "UnitInRaid", "UnitIsAFK", "UnitIsDeadOrGhost", "UnitIsPlayer", "UnitIsUnit",
    "UnitLevel", "UnitName", "UnitOnTaxi", "UnitPlayerControlled", "UnitXPMax", "WorldMapFrame",
}
