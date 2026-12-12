-- Nat's Tall Tales tests - secret values: in combat, the tables that come with an event
-- are secret, and the addon must not test them. Also checks the test client itself.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, auras = T.S, T.auras
local fire, ok, section = T.fire, T.ok, T.section

section("secret values")
fire("UNIT_AURA", "player", { addedAuras = nil })
fire("UNIT_AURA", "player", { isFullUpdate = true })
local campsBefore = NatsTallTalesCharDB.stats.camps
auras[1229739] = {}
S.combat = true
fire("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { { spellId = 1229739 } } })
S.combat = false
assert(NatsTallTalesCharDB.stats.camps == campsBefore, "secret aura updates are never looked at")
auras[1229739] = nil
ok("aura updates without a change, or with secret fields, are skipped")

-- The test client itself: an event field read in combat without issecretvalue
-- fails, and so does arithmetic on a secret.
local probe = { _scripts = { OnEvent = function(_, _, info) if info.flag then return end end } }
local checkedProbe = { _scripts = { OnEvent = function(_, _, info) if issecretvalue(info.flag) then return end end } }
S.combat = true
local passed, err = pcall(Dispatch, probe, "TEST_PAYLOAD", { flag = true })
assert(not passed and tostring(err):find("field flag read in combat without issecretvalue", 1, true), "an unchecked field read in combat is caught")
Dispatch(checkedProbe, "TEST_PAYLOAD", { flag = true })
assert(not pcall(function() return Secret(3) + 1 end) and not pcall(function() return Secret("a") .. "b" end), "using a secret errors")
S.combat = false
Dispatch(probe, "TEST_PAYLOAD", { flag = true })
ok("test client: event tables are secret in combat, and an unchecked read fails")
