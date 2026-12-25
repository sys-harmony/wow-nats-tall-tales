-- Nat's Tall Tales tests - WoW Forever's full names: "First Surname" in messages,
-- UnitName's two values, "First-Surname" from some functions: one player.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns, hooks = T.S, T.seen, T.ns, T.hooks
local fire, advance, ok, section = T.fire, T.advance, T.ok, T.section
local db, cdb = NatsTallTalesDB, NatsTallTalesCharDB

section("full names")
S.surname = "Pêcheur"
for _, form in ipairs({ "Alice Val", "Alice-Val", "Alice Val-Ysondre", "Alice-Val-Ysondre" }) do
    assert(ns.NormalizeName(form) == "Alice Val", form)
end
assert(ns.NormalizeName("Bob") == "Bob" and ns.NormalizeName("Bob-Ysondre") == "Bob" and ns.NormalizeName("Bob-Autre") == "Bob Autre", "no surname")
assert(ns.NormalizeName(Secret("Bob")) == nil and ns.NormalizeName("") == nil, "secret or empty")
ok("every form of a name reads the same")

fire("CHAT_MSG_ADDON", "NatTales1", "S:999:9:9", "GUILD", "Moi Pêcheur")
assert(not db.cache["Moi Pêcheur"], "your own messages, handed back by the channel, are ignored")
local chat = #seen.chatLines
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "GUILD", "Moi Pêcheur")
assert(#seen.chatLines == chat, "nor shown as guild news")
fire("CHAT_MSG_ADDON", "NatTales1", "S:50:5:5", "GUILD", "Moi Autre")
assert(db.cache["Moi Autre"], "a namesake is someone else")
fire("CHAT_MSG_ADDON", "NatTales1", "S:320:12:3", "WHISPER", "Alice Val")
local tt, lines = GameTooltip, {}
rawset(tt, "GetUnit", function() return "Alice", "mouseover" end)
rawset(tt, "AddLine", function(_, t) table.insert(lines, t) end)
S.target = { npc = false, name = "Alice", surname = "Val" }
hooks.UnitTooltip(tt)
assert(lines[1] and lines[1]:find("320", 1, true), "the score received from Alice Val shows on Alice Val")
S.target = { npc = false, name = "Alice", surname = "Autre" }
seen.addonTo = {}
hooks.UnitTooltip(tt)
assert(#lines == 1 and seen.addonTo[1] == "Alice Autre", "another Alice is asked for her own score, by her full name")
S.combat, S.target = true, { npc = false, name = Secret("Alice"), surname = Secret("Val") }
hooks.UnitTooltip(tt)
S.combat = false
assert(#lines == 1, "a secret name shows nothing")
ok("scores: yours ignored, others' under their full name")

for _, who in ipairs({ "Moi Pêcheur", "Moi" }) do
    cdb.earned.ROLL_1 = nil
    fire("CHAT_MSG_SYSTEM", who .. " obtient un 1 (1-100).")
    assert(cdb.earned.ROLL_1, "your roll, as " .. who)
    local losses = cdb.stats.duelLosses
    fire("CHAT_MSG_SYSTEM", "Bob Noir a vaincu " .. who .. " lors d'un duel.")
    assert(cdb.stats.duelLosses == losses + 1, "your duel, as " .. who)
end
cdb.earned.ROLL_1 = nil
fire("CHAT_MSG_SYSTEM", "Moi Autre obtient un 1 (1-100).")
assert(not cdb.earned.ROLL_1, "a namesake's roll is not yours")
cdb.earned.ROLL_1 = S.clock
ok("rolls and duels: full name or first name alone")

local hugs = cdb.stats.hugs
S.target = { npc = false, name = "Zoe", surname = "Roux" }
hooks.PerformEmote("HUG"); hooks.PerformEmote("HUG", "Zoe-Roux"); hooks.PerformEmote("HUG", "Zoe Roux")
assert(cdb.stats.hugs == hugs + 1, "one player, one hug")
S.target, S.surname = nil, nil
advance(60)
ok("a player hugged under two forms of their name counts once")
