-- Nat's Tall Tales tests - every tale, old or new: some scenario earned it, it has a
-- text, its banner shows, its journal card draws.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local ns, Mock = T.ns, T.Mock
local earned, ok, fail, section = T.earned, T.ok, T.fail, T.section

section("every tale")
local textless, neverEarned = {}, {}
for _, feat in ipairs(ns.Feats) do
    if not earned(feat.id) then table.insert(neverEarned, feat.id) end
    local name, desc, quip = ns.FeatText(feat)
    if name == feat.id or desc == "" or quip == "" then table.insert(textless, feat.id) end
    ns.ShowTale(feat)
    local card = Mock()
    for k, v in pairs(NatsTallTalesTaleMixin) do rawset(card, k, v) end
    card:Init({ kind = "tale", feat = feat })
end
if #neverEarned > 0 then
    fail("tales no scenario earns: " .. table.concat(neverEarned, ", "))
elseif #textless > 0 then
    fail("tales without a full English text: " .. table.concat(textless, ", "))
else
    ok(#ns.Feats .. " tales: each earned by its own event, with its text, banner and journal card")
end
