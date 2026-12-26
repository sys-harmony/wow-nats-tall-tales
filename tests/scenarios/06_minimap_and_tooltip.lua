-- Nat's Tall Tales tests - the minimap button, and the score in other players' tooltips.
-- A scenario of tests/run.lua: the scenarios run in order, in one game.
local T = ...
local S, seen, ns, hooks = T.S, T.seen, T.ns, T.hooks
local fire, ok, note, section = T.fire, T.ok, T.note, T.section

section("minimap")
local mb = NatsTallTalesMinimapButton
assert(mb and mb:IsShown(), "minimap button not shown at login")
note(string.format("button at %.1f, %.1f (default angle 240)", seen.minimapPoint.x, seen.minimapPoint.y))
mb._scripts.OnDragStart(mb); S.cursorX, S.cursorY = 1000, 900; mb._scripts.OnUpdate(mb); mb._scripts.OnDragStop(mb)
note(string.format("dragged above the minimap: angle %d, button at %.1f, %.1f", NatsTallTalesDB.minimapAngle, seen.minimapPoint.x, seen.minimapPoint.y))
assert(math.abs(NatsTallTalesDB.minimapAngle - 90) < 0.01 and math.abs(seen.minimapPoint.y - 75) < 0.01, "drag")
S.minimapShape = "SQUARE"; NatsTallTalesDB.minimapAngle = 45; ns.UpdateMinimapButton()
note(string.format("square minimap, angle 45: %.1f, %.1f (pushed into the corner, round gives 53)", seen.minimapPoint.x, seen.minimapPoint.y))
assert(seen.minimapPoint.x > 60 and seen.minimapPoint.x <= 75 and math.abs(seen.minimapPoint.x - seen.minimapPoint.y) < 0.01, "square corner")
mb._scripts.OnClick(mb, "LeftButton"); assert(not NatsTallTalesJournal:IsShown(), "left-click should close the open journal")
mb._scripts.OnClick(mb, "LeftButton"); assert(NatsTallTalesJournal:IsShown(), "left-click should open the journal")
mb._scripts.OnClick(mb, "RightButton")
mb._scripts.OnEnter(mb)
SlashCmdList.NATSTALLTALES("minimap"); assert(not mb:IsShown() and NatsTallTalesDB.showMinimap == false, "hide")
SlashCmdList.NATSTALLTALES("minimap"); assert(mb:IsShown() and NatsTallTalesDB.showMinimap == true, "show")
ok("click, tooltip, /nat minimap hide and show")

section("tooltip")
fire("CHAT_MSG_ADDON", "NatTales1", "S:120:7:42", "WHISPER", "Bob")
local lines = {}
local tt = GameTooltip
rawset(tt, "GetUnit", function() return "Bob", "mouseover" end)
rawset(tt, "AddLine", function(_, t) table.insert(lines, t) end)
hooks.UnitTooltip(tt)
assert(lines[1] and lines[1]:find("120", 1, true) and lines[1]:find("42", 1, true), "Bob's score and deaths in their tooltip")
ok("another player's score in their tooltip: " .. lines[1])
