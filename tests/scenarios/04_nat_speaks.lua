-- Nat's Tall Tales tests - Nat's talking head: clicks, combat, the options, no model.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns = T.S, T.seen, T.ns
local advance, quipOf, ok, section = T.advance, T.quipOf, T.ok, T.section
local banners, bannerFrames, natLines = seen.banners, seen.bannerFrames, seen.natLines

section("Nat speaks")
advance(900)
assert(seen.natSubSystem and seen.natSubSystem.frame == NatsTallTalesNatFrame and seen.natSubSystem.priority == 1,
       "Nat should join the alert chain right after the game's talking head")
ok("Nat is in the alert chain (priority 1): banners stack above him")

local n = #natLines
ns.ShowBatch({ ns.FeatByID.LVL60, ns.FeatByID.LVL10, ns.FeatByID.LVL30 })
assert(banners[#banners] == "Achievement:LVL10" and natLines[n + 1] == quipOf("LVL10"), "smallest first, read by Nat")
NatsTallTalesNatFrame:OnClick("LeftButton")
assert(banners[#banners] == "Achievement:LVL30" and natLines[n + 2] == quipOf("LVL30"), "a click skips to the next tale")
assert(bannerFrames.LVL10._leaving, "the skipped banner leaves")
advance(900)
assert(banners[#banners] == "Achievement:LVL60" and natLines[n + 3] == quipOf("LVL60"), "then the last one")
ok("a click on Nat skips to the next tale")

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
ok("a right-click silences Nat for the rest of the batch only")

NatsTallTalesDB.natSpeaks = false
S.achievementsOnScreen = 1
ns.ShowBatch({ ns.FeatByID.LEGEND20, ns.FeatByID.LVL10 })
assert(banners[#banners] == "Achievement:LVL10", "the small one first")
advance(2)
assert(banners[#banners] == "Achievement:LVL10", "without Nat, the Legend waits for the banners before it")
S.achievementsOnScreen = 0
advance(1)
assert(banners[#banners] == "Legendary:LEGEND20", "then the Legend closes the parade")
NatsTallTalesDB.natSpeaks = true
ok("without Nat, two by two, and a Legend waits until the banners before it are gone")

n, shown = #natLines, #banners
S.combat = true
ns.ShowBatch({ ns.FeatByID.LVL10, ns.FeatByID.LVL30 })
assert(#banners == shown + 2 and #natLines == n and not NatsTallTalesNatFrame:IsShown(), "in combat: banners, no Nat")
S.combat = false
NatsTallTalesNatFrame._scripts.OnEvent(NatsTallTalesNatFrame, "PLAYER_REGEN_ENABLED")
assert(natLines[n + 1] == quipOf("LVL10"), "after the fight, Nat reads the first one")
advance(900)
assert(natLines[n + 2] == quipOf("LVL30"), "then the second")
ok("in combat the banners come as usual; Nat reads their lines after the fight")

n = #natLines
ns.NatSaysText("un"); ns.NatSaysText("deux")
assert(natLines[n + 1] == "un" and NatsTallTalesNatFrame:IsShown(), "first line")
NatsTallTalesNatFrame:OnEnter()
NatsTallTalesNatFrame:OnClick("LeftButton")
assert(natLines[n + 2] == "deux", "a click lets the next line through")
advance(900)
ok("lines wait their turn; hovering Nat shows how to skip or silence him")
S.natModelLoads = false
ns.NatSaysText("sans modèle"); advance(1.5)
assert(NatsTallTalesNatFrame.Fallback:IsShown() and not NatsTallTalesNatFrame.Model:IsShown(), "fallback icon")
advance(30); S.natModelLoads = true
ok("no model: the old fisherman's icon shows instead")
ns.SetOption("natSpeaks", false)
n, shown = #natLines, #banners
ns.NatSaysText("silence"); ns.ShowBatch({ ns.FeatByID.LVL10 }); advance(30)
assert(#natLines == n and #banners == shown + 1, "option off: no Nat, the banner still shows")
ns.SetOption("natSpeaks", true)
ok("option off: Nat stays quiet, the banner still shows")
