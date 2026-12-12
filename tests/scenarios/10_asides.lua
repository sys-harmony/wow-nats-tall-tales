-- Nat's Tall Tales tests - Nat's asides: a word now and then after a death or while fishing.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns = T.S, T.seen, T.ns
local fire, advance, ok, section = T.fire, T.advance, T.ok, T.section
local natLines = seen.natLines

section("Nat's asides")
advance(900); S.now = S.now + 3600
local function isRemark(t)
    for _, lines in pairs(ns.L.REMARKS) do for _, l in ipairs(lines) do if l == t then return true end end end
end
local n0 = #natLines
NatsTallTalesCharDB.recentDeaths = {}
S.rolls = { 0.1 }; S.clock = S.clock + 5000; fire("PLAYER_DEAD"); advance(30)
assert(#natLines == n0 + 1 and isRemark(natLines[#natLines]), "Nat has a word after a death")
S.clock = S.clock + 5000; S.rolls = { 0.1 }; fire("PLAYER_DEAD"); advance(30)
assert(#natLines == n0 + 1, "but not twice in a row")
S.now = S.now + 3600; S.rolls = { 0.01 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2 and isRemark(natLines[#natLines]), "and a word while you fish")
S.now = S.now + 3600; S.rolls = { 0.5 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2, "fishing asides are rare")
NatsTallTalesDB.natRemarks = false
S.now = S.now + 3600; S.rolls = { 0.01 }; fire("LOOT_OPENED"); advance(30)
assert(#natLines == n0 + 2, "option off: no asides")
NatsTallTalesDB.natRemarks = true
S.rolls = {}
ok("a word now and then after a death or while fishing, never twice in a row, none when off")
