-- Nat's Tall Tales tests - the banners: the first-login parade, stars and sounds.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns = T.S, T.seen, T.ns
local advance, earned, quipOf, ok, note, section = T.advance, T.earned, T.quipOf, T.ok, T.note, T.section
local banners, bannerFrames, natLines = seen.banners, seen.bannerFrames, seen.natLines

section("banners")
advance(900)   -- Nat has read every tale earned so far
-- A first login: every tale earned so far arrives at once.
local paradeStart, linesStart = #banners, #natLines
local firstLogin = {}
for _, feat in ipairs(ns.Feats) do if earned(feat.id) then table.insert(firstLogin, feat) end end
ns.ShowBatch(firstLogin)
local natAtBottom = NatsTallTalesNatFrame:IsShown() and seen.natPoint.rel == AlertFrame and seen.natPoint.p == "BOTTOM"
local updatesAfterParade = seen.anchorUpdates
local firstId = banners[#banners]:match(":(.+)$")
assert(#banners == paradeStart + 1, "with Nat, one banner at a time")
assert(natLines[#natLines] == quipOf(firstId), "Nat reads the banner on screen")
assert(bannerFrames[firstId]._held, "the banner waits for Nat")
advance(3)
assert(#banners == paradeStart + 1 and bannerFrames[firstId]._held, "still Nat's first tale after 3 s")
advance(1800)
assert(not bannerFrames[firstId]._held and bannerFrames[firstId]._leaving, "the banner leaves once Nat is done")
local parade = {}
for i = paradeStart + 1, #banners do table.insert(parade, banners[i]) end
note("first-login parade: " .. #parade .. " banners, " .. (#natLines - linesStart) .. " lines from Nat")
assert(#parade == #firstLogin, "every tale should get its banner")
assert(seen.achievementUILoads == 1, "the achievement UI is loaded once, before the first banner")
assert(#natLines - linesStart == #firstLogin, "Nat should read every tale")
for i, b in ipairs(parade) do
    assert(natLines[linesStart + i] == quipOf(b:match(":(.+)$")), "Nat's line " .. i .. " does not match its banner")
end
ok("one tale at a time: each banner waits while Nat reads it, then leaves with him")
assert(natAtBottom, "Nat at the bottom of the alerts")
assert(not NatsTallTalesNatFrame:IsShown() and seen.anchorUpdates > updatesAfterParade, "banners move back down when Nat leaves")
ok("Nat sits at the bottom of the alerts; banners move back down when he leaves")
local lastPoints, legendsStarted = 0, false
for _, b in ipairs(parade) do
    local kind, id = b:match("^(%a+):(.+)$")
    local feat = ns.FeatByID[id]
    if kind == "Legendary" then legendsStarted = true
    else
        assert(not legendsStarted, "a banner after the Legends: " .. id)
        assert(feat.points >= lastPoints, "parade not in crescendo at " .. id)
        lastPoints = feat.points
    end
end
assert(parade[#parade] == "Legendary:LEGEND40", "the parade should end on Legend 40")
ok("crescendo: 1 star, 2, 3, then the Legends, Legend 40 last")
local kinds = {}
for _, b in ipairs(banners) do local k = b:match("^(%a+):"); kinds[k] = (kinds[k] or 0) + 1 end
for k, n in pairs(kinds) do note(k .. ": " .. n) end
for k in pairs(kinds) do assert(k == "Achievement" or k == "Legendary", "unexpected banner " .. k) end
for _, b in ipairs(banners) do
    if b:find("^Legendary:") then assert(b == "Legendary:LEGEND20" or b == "Legendary:LEGEND40", "legendary banner for " .. b) end
end
note("sounds played: " .. #seen.sounds)

local function starsOf(id)
    ns.ShowTale(ns.FeatByID[id])
    local header = seen.lastHeader or ""
    if header:find("toast-star-3", 1, true) then return 3 elseif header:find("toast-star-2", 1, true) then return 2 end
    return header:find("toast-star", 1, true) and 1 or 0
end
assert(starsOf("LVL10") == 1 and starsOf("LVL30") == 2 and starsOf("LVL60") == 3, "stars")
ok("stars: 5 points 1, 10 points 2, 25 points 3")

local function soundOf(id)
    advance(1); seen.sounds = {}
    ns.ShowTale(ns.FeatByID[id])
    advance(2)
    return table.concat(seen.sounds, ",")
end
assert(soundOf("LVL10") == "file:569816,kit:3407", "catch for a common tale: " .. soundOf("LVL10"))
assert(soundOf("LVL60") == "file:569816,kit:3407,kit:12891", "catch then fanfare for a serious tale")
assert(soundOf("LEGEND40") == "file:569816,kit:3407,kit:1", "catch then legendary sound")
advance(1); seen.sounds = {}
ns.ShowTale(ns.FeatByID.LVL10); ns.ShowTale(ns.FeatByID.QUEST250); advance(2)
assert(table.concat(seen.sounds, ",") == "file:569816,kit:3407", "two banners at once: one catch")
NatsTallTalesDB.sound = false; assert(soundOf("LVL10") == "", "sound option"); NatsTallTalesDB.sound = true
ok("sounds: splash then reel-in, plus fanfare or legendary sound; one catch for two banners; none when off")
