-- Nat's Tall Tales tests - the journal: categories, secret tales, search, live progress.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local seen, ns, Mock = T.seen, T.ns, T.Mock
local advance, jump, earned, ok, note, section = T.advance, T.jump, T.earned, T.ok, T.note, T.section

section("journal")
SlashCmdList.NATSTALLTALES("")
assert(NatsTallTalesJournal and NatsTallTalesJournal:IsShown(), "journal not shown")
note("summary rows: " .. #seen.journalRows)
note("category buttons: " .. #NatsTallTalesJournal.CategoryButtons)
NatsTallTalesJournal.CategoryButtons[8]._scripts.OnClick()
local secretShown
for _, d in ipairs(seen.journalRows) do if d.feat.secret and not earned(d.feat.id) then secretShown = d._label end end
note("splash category rows: " .. #seen.journalRows .. (secretShown and (", unearned secret shown as " .. secretShown) or ""))
NatsTallTalesJournal.SearchBox:SetText("gravit"); NatsTallTalesJournal.SearchBox._scripts.OnTextChanged()
note("search 'gravit': " .. #seen.journalRows .. " result(s), first: " .. tostring(seen.journalRows[1]._label))
NatsTallTalesJournal.SearchBox:SetText(""); NatsTallTalesJournal.SearchBox._scripts.OnTextChanged()

-- Progress bars follow the counters while the journal is open.
NatsTallTalesJournal.CategoryButtons[1]._scripts.OnClick()
local refreshes = seen.journalRefreshes
for i = 1, 5 do jump() end
advance(0.3)
assert(seen.journalRefreshes == refreshes + 1, "five jumps should refresh the open journal once, got " .. (seen.journalRefreshes - refreshes))
NatsTallTalesJournal:Hide()
refreshes = seen.journalRefreshes
jump(); advance(0.3)
assert(seen.journalRefreshes == refreshes, "a closed journal should not refresh")
NatsTallTalesJournal:Show()
ok("open journal follows the counters (one refresh for five jumps), closed one costs nothing")

ns.OpenJournalTo(ns.FeatByID.SAME_PLAYER_2)
NatsTallTales_OnAddonCompartmentClick("NatsTallTales", "RightButton")
NatsTallTales_OnAddonCompartmentEnter("NatsTallTales", Mock())
SlashCmdList.NATSTALLTALES("test")
note("banners after /nat test: " .. #seen.banners)
