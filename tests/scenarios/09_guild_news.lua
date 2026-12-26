-- Nat's Tall Tales tests - guild news: new tales go out to the guild, guildmates' come in.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns = T.S, T.seen, T.ns
local fire, advance, ok, note, section = T.fire, T.advance, T.ok, T.note, T.section
local chatLines = seen.chatLines

section("guild news")
advance(900)
local sent = {}
for _, m in ipairs(seen.addonSent) do if m:find("^GUILD:E:") then table.insert(sent, m) end end
assert(#sent > 0, "new tales go out to the guild")
local count, ids = sent[#sent]:match("^GUILD:E:(%d+):([%w_,]+)$")
assert(count and ids, "guild news format: " .. sent[#sent])
ok(#sent .. " guild message(s), the last: " .. sent[#sent])
for _, m in ipairs(sent) do
    local list = m:match("^GUILD:E:%d+:(.+)$")
    local k = 0; for _ in list:gmatch("[^,]+") do k = k + 1 end
    assert(k <= 12, "at most 12 ids in one message")
end
seen.addonSent = {}
NatsTallTalesDB.share = false
S.target = nil
fire("CHAT_MSG_SYSTEM", "Moi obtient un 50 (1-100).")
NatsTallTalesCharDB.earned.ROLL_1 = nil; fire("CHAT_MSG_SYSTEM", "Moi obtient un 1 (1-100)."); advance(10)
for _, m in ipairs(seen.addonSent) do assert(not m:find("^GUILD:E:"), "a private score sends no guild news") end
NatsTallTalesDB.share = true
ok("nothing goes out when the score is private")
local chatBefore = #chatLines
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "GUILD", "Bob")
assert(#chatLines == chatBefore + 1 and chatLines[#chatLines]:find(ns.FeatText(ns.FeatByID.LVL10), 1, true), "one guild tale")
fire("CHAT_MSG_ADDON", "NatTales1", "E:5:LVL10,LVL30,XYZ,LVL60,FISH1", "GUILD", "Bob")
assert(#chatLines == chatBefore + 2 and chatLines[#chatLines]:find("5", 1, true), "several guild tales")
note(chatLines[#chatLines])
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:XYZ", "GUILD", "Bob")
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "WHISPER", "Bob")
NatsTallTalesDB.guildNews = false
fire("CHAT_MSG_ADDON", "NatTales1", "E:1:LVL10", "GUILD", "Bob")
NatsTallTalesDB.guildNews = true
assert(#chatLines == chatBefore + 2, "unknown tales, whispers and the option off show nothing")
ok("guildmates' tales in your language; unknown ids, whispers and the option off show nothing")

section("score sharing")
local function scores() local n = 0; for _, m in ipairs(seen.addonSent) do if m:find("^GUILD:S:") then n = n + 1 end end return n end
advance(60); seen.addonSent = {}
S.combat = true; ns.BroadcastScore(); advance(30)
assert(scores() == 0, "nothing is sent during a fight")
S.combat = false; advance(15)
assert(scores() == 1, "the score earned in a fight leaves after it, once")
ok("a fight delays the score, it does not lose it")

section("announcements")
local function announce()
    advance(31); seen.said = {}
    return ns.Announce("Tale", "Quip"), table.concat(seen.said, " ")
end
local inGroup = S.inGroup
NatsTallTalesDB.announceGroup, S.inGroup = true, true
local sent2, where = announce(); assert(sent2 and where == "PARTY", "group: " .. where)
S.inRaid = true; sent2, where = announce(); assert(sent2 and where == "RAID", "raid: " .. where)
S.inRaid, S.inGroup, S.instanceGroup = false, false, true
sent2, where = announce(); assert(sent2 and where == "INSTANCE_CHAT", "a group made by the game: " .. where)
S.inGroup = true
sent2, where = announce(); assert(sent2 and where == "PARTY", "friends in a battleground: " .. where)
S.inGroup = false
S.chatLocked = true; assert(announce() == false, "nothing said when the game locks chat: the tale is printed for you")
S.chatLocked, S.instanceGroup = false, false
assert(announce() == false, "solo, nothing to announce")
S.inGroup = inGroup
ok("announced to the right channel, and never lost when chat is locked")
