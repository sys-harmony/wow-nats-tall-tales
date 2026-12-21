-- Nat's Tall Tales tests - the statistics page of the journal, and /nat debug.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local seen, ns = T.seen, T.ns
local ok, section = T.ok, T.section

section("statistics and debug")
NatsTallTalesJournal:Show()
NatsTallTalesJournal.CategoryButtons[2]._scripts.OnClick()
local rows, jumpsRow = 0, nil
for _, d in ipairs(seen.journalRows) do
    if d.kind == "stat" then
        rows = rows + 1
        assert(d.label and not d.label:find("^STAT_") and d.label ~= "", "stat without a label")
        if d.label == ns.L.STAT_JUMPS then jumpsRow = d.value end
    end
end
assert(rows == 36 and jumpsRow == tostring(NatsTallTalesCharDB.stats.jumps), "statistics page: " .. rows .. " rows")
ok("statistics page: " .. rows .. " counters, jumps = " .. jumpsRow)
assert(NatsTallTalesDB.journal.category == "STATS", "the journal remembers the page")
local chatBefore = #seen.chatLines
SlashCmdList.NATSTALLTALES("debug")
local debugText = table.concat(seen.chatLines, "\n", chatBefore + 1)
assert(debugText:find("jumps=", 1, true) and debugText:find("0.5.0", 1, true), "/nat debug output")
ok("/nat debug: " .. (#seen.chatLines - chatBefore) .. " lines")
