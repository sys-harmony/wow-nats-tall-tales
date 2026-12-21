-- Nat's Tall Tales - Locales: English, the fallback for every other language
local ADDON, ns = ...

-- English: the reference language and the fallback for every other one.
local L = {}
ns.L_EN = L
ns.L = setmetatable({}, { __index = L })

L.ADDON_NAME        = "Nat's Tall Tales"
L.TOAST_HEADER      = "Nat tells a tale..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Click: skip"
L.NAT_HINT_QUIET    = "Right-click: Nat keeps quiet for the remaining tales"
L.ANNOUNCE          = "[Nat's Tall Tales] %s: %s"
L.TOOLTIP_LINE      = "Nat's Tall Tales: %d pts - %d deaths"
L.TOOLTIP_LINE_ONE  = "Nat's Tall Tales: %d pts - %d death"
L.QUOTE             = "Nat: \"%s\""
L.POINTS            = "%d points"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%m/%d/%Y"
L.FIRST_RUN         = "%d tales already earned, %d points. Your journal: /nat"

L.JOURNAL_SUMMARY   = "Summary"
L.JOURNAL_RECENT    = "Latest tales"
L.JOURNAL_NOTHING   = "No tales yet. Go do something silly."
L.JOURNAL_NO_MATCH  = "No tale matches your search."
L.JOURNAL_COUNT     = "Tales: %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Nat isn't telling this one. Not yet."

L.CAT_LEVEL   = "The Long Cast"
L.CAT_GOLD    = "The Tackle Box"
L.CAT_TRAVEL  = "Uncharted Waters"
L.CAT_CHORES  = "Odd Jobs"
L.CAT_WATER   = "By the Water"
L.CAT_SPLASH  = "Big Splashes"
L.CAT_SURFACE = "Back to the Surface"
L.CAT_SOCIAL  = "Fishing Buddies"
L.CAT_SILLY   = "Shenanigans"
L.CAT_FLOW    = "Going With the Flow"
L.CAT_LEGEND  = "Legend"

L.OPT_HEADER_SHARE   = "Sharing"
L.OPT_HEADER_DISPLAY = "Display and sound"
L.OPT_GROUP          = "Group announcements"
L.OPT_GROUP_TT       = "Tell your group or raid when you earn a tale. At most one announcement every 30 seconds."
L.OPT_GUILD          = "Guild announcements"
L.OPT_GUILD_TT       = "Tell your guild when you earn a tale. At most one announcement every 30 seconds."
L.OPT_SHARE          = "Share my score"
L.OPT_SHARE_TT       = "Let other players with the addon see your points and deaths in your tooltip."
L.OPT_TOOLTIP        = "Tooltip line"
L.OPT_TOOLTIP_TT     = "Show the points and deaths of players with the addon in their tooltip."
L.OPT_SOUND          = "Sounds"
L.OPT_SOUND_TT       = "Play a sound when a tale pops up: the fishing reel for most tales, the achievement fanfare for the big ones."
L.OPT_NATSPEAKS      = "Nat speaks"
L.OPT_NATSPEAKS_TT   = "Nat appears with his portrait and reads every tale, one at a time, while its banner waits for him. He waits for the end of a fight. Click him to skip, right-click to silence him for the remaining tales. Off: his lines stay in the chat."
L.OPT_LEGACY         = "Nat comments on Legacy challenges"
L.OPT_LEGACY_TT      = "When you complete a Legacy challenge, Nat has a word for you: in his portrait with \"Nat speaks\", otherwise in your chat. Only you see it."
L.OPT_MINIMAP        = "Minimap button"
L.OPT_MINIMAP_TT     = "Show the fishing button on the minimap. Left-click opens the journal, right-click the options. Drag it to move it."
L.MINIMAP_SHOWN      = "Minimap button shown."
L.MINIMAP_HIDDEN     = "Minimap button hidden. /nat minimap brings it back."
L.OPT_OPEN           = "Open"
L.OPT_OPEN_JOURNAL   = "Tale journal"
L.COMPARTMENT_LEFT   = "Left-click: open the journal"
L.COMPARTMENT_RIGHT  = "Right-click: options"

L.HELP = {
    "/nat - open the tale journal",
    "/nat options - open the options",
    "/nat minimap - show or hide the minimap button",
    "/nat debug - show every counter and the tales closest to done",
}

L.LEGACY_QUIPS = {
    "A Legacy challenge! At the tavern, I'll say it was twice as hard.",
    "Well done. Now put that down and come fishing.",
    "Another real one. I'm running out of exaggerations.",
    "A Legacy challenge. Your grandkids will hear about it. From me, embellished.",
}

-- Tales: { name, description, Nat's line }
local T = {}
ns.TEXT_EN = T
ns.TEXT = setmetatable({}, { __index = T })

T.LVL10         = { "Tiddler", "Reach level 10.", "A tiddler. Should we throw it back?" }
T.LVL30         = { "Decent Catch", "Reach level 30.", "Not bad. At the tavern I'll say it was bigger." }
T.LVL60         = { "The Lake Monster", "Reach level 60.", "Level 60. At the tavern, I'll call it 80." }
T.LVL10_NODEATH = { "Suspiciously Careful", "Reach level 10 without dying.", "Nobody's that careful. You cheat at cards too?" }
T.LVL20_DEATH20 = { "Near-Death Regular", "Reach level 20 with at least 20 deaths.", "Twenty deaths, twenty levels. Fair trade." }
T.LEGACY1       = { "Something Real for Once", "Complete a Legacy challenge.", "A real Legacy challenge? Well, I'll be. You hooked a big one." }

T.GOLD10     = { "Bait Money", "Hold 10 gold.", "Ten gold. That buys a mighty fine worm." }
T.GOLD100    = { "Bait Tycoon", "Hold 100 gold.", "A hundred gold! Buying me a new rod, then?" }
T.BROKE      = { "Flat Broke", "Be level 20 or higher with less than 1 silver.", "Even my worms have more savings." }
T.SALTY_BILL = { "Salty Bill", "Pay more than 10 gold for a single repair.", "For that price, I'd have bought a boat." }
T.BUYBACK10  = { "Buyer's Remorse", "Buy back 10 items you had just sold.", "Throwing the fish back, then diving in after it." }

T.ZONES10   = { "Uncharted Waters", "Visit 10 different zones.", "All that walking. I never left my pier." }
T.ZONES25   = { "Round the Lake", "Visit 25 different zones.", "Seen it all, and not one good fishing spot?" }
T.CAMP10    = { "Seasoned Camper", "Sit at 10 different campfires.", "You smell of smoke. Fish love that." }
T.CAMP100   = { "Certified Pyromaniac", "Sit at 100 different campfires.", "Quests? You came for the marshmallows." }
T.TOURIST25 = { "Tourist", "Take 25 flights.", "Twenty-five flights, and not one fish caught from up there." }

T.QUEST50   = { "Handyman", "Turn in 50 quests.", "Fifty chores for strangers. I'd have gone fishing." }
T.QUEST250  = { "Errand Runner", "Turn in 250 quests.", "Ten boar livers, again? They're playing you." }
T.QUEST1000 = { "Slave to the Exclamation Mark", "Turn in 1,000 quests.", "See a yellow mark, run to it. Like a trout to a fly." }
T.ABANDON10 = { "Gone Fishing", "Abandon 10 quests.", "Dropped the chores and went fishing. Finally, some wisdom." }
T.FULL_LOG  = { "No Room in the Creel", "Have a full quest log.", "Your creel is full. Ever thought of finishing a few?" }
T.HEARTH50  = { "Homebody", "Use your Hearthstone 50 times.", "Always heading home. Like a salmon." }
T.BINDER10  = { "Can't Make Up Your Mind", "Change where your Hearthstone takes you 10 times.", "A good fisherman picks one spot and sticks to it." }

T.FISH1    = { "First Bite", "Catch something while fishing.", "Finally, someone with taste." }
T.FISH100  = { "They're Biting!", "Catch 100 things while fishing.", "A hundred! I might let you near my spot." }
T.FISH1000 = { "Nat's Apprentice", "Catch 1,000 things while fishing.", "You've earned the right to lie about fish." }
T.DROWN1   = { "Swallowed the Lake", "Drown.", "Drowning. Bad look for a fisherman." }

T.DEATH1      = { "First Time", "Die.", "Happens to the best. And to you." }
T.DEATH25     = { "Spirit Healer's Regular", "Die 25 times.", "He knows your order by heart." }
T.DEATH100    = { "Graveyard Loyalty Card", "Die 100 times.", "Your 101st resurrection is on the house." }
T.FALL1       = { "Testing Gravity", "Die from a fall.", "Result: gravity works." }
T.FALL10      = { "Lesson Not Learned", "Die from a fall 10 times.", "Next time, aim for the water." }
T.DING_DONG   = { "Ding, Dong", "Die less than a minute after gaining a level.", "Ding! Then dong. Short party." }
T.SAME_PLAYER   = { "Same Player Casts Again I", "Die twice within 5 minutes.", "Same spot, same bait, same result." }
T.SAME_PLAYER_2 = { "Same Player Casts Again II", "Die 3 times within 10 minutes.", "At this rate you'll wear out your rod before your patience." }
T.ALL_RED     = { "Seeing Red", "Die with every piece of your gear broken.", "Everything's red, even your face. Go see a blacksmith." }

T.GHOST_RUN50       = { "Ghost Marathon", "Recover your corpse 50 times.", "You know the way back by heart. That's not a compliment." }
T.SPIRIT_HEALER     = { "That'll Leave a Mark", "Let the Spirit Healer resurrect you.", "Resurrection sickness. Like a hangover, without the fun night." }
T.SAVED_BY_STRANGER = { "Saved by a Stranger", "Accept a resurrection from a player outside your group.", "Someone stopped for you. Buy them a fish." }

T.ROLL_1      = { "Rotten Luck", "Roll a 1 on /roll.", "One. Even the fish laughed." }
T.ROLL_100    = { "Golden Hand", "Roll a 100 on /roll.", "A hundred! Quick, cast a line before it wears off." }
T.HUGS50      = { "Free Hugs", "Hug 50 different players.", "Fifty hugs. Fish never hug back, you know." }
T.NEED50      = { "Need Everything", "Roll Need 50 times on loot.", "Need? What you need is some manners." }
T.DUEL_LOSS10 = { "Sunday Duelist", "Lose 10 duels.", "Ten duels lost. Stick to fishing, trout don't fight back." }
T.MAIL50      = { "Postman", "Send 50 letters.", "Fifty letters. Nobody ever writes to me." }
T.FOLLOWER    = { "Following the Current", "Auto-follow someone for 5 minutes straight.", "Five minutes behind someone. Like a duckling." }

T.JUMP100   = { "Bunny Hop", "Jump 100 times.", "Hop, hop, hop. The frogs want their moves back." }
T.JUMP1000  = { "Springs in the Boots", "Jump 1,000 times.", "Walking is for other people, eh?" }
T.JUMP5000  = { "Gravity Is Optional", "Jump 5,000 times.", "Even the frogs are worried." }
T.DANCE100  = { "Saturday Night Fever", "Dance 100 times.", "The bard asked for a break." }
T.CHICKEN10 = { "Chicken of the Sea", "Use /chicken 10 times.", "Bawk. Very mature." }
T.NAKED     = { "Birthday Suit", "Take off all your gear.", "Put some clothes on. You're scaring the fish." }
T.BARBER5   = { "Looking Sharp", "Visit the barber 5 times.", "New haircut, same old fisherman's luck." }
T.IMPATIENT = { "No Time for Stories", "Skip a cinematic.", "Skipping a story? You'd never last an hour on my pier." }

T.AFKCITY     = { "Living Statue", "Spend 1 hour AFK in a resting area.", "Finally, someone who gets fishing." }
T.NIGHT_OWL   = { "Night Owl", "Play between 3 and 5 in the morning.", "Best time for fishing. Worst time for sleep." }
T.MARATHON    = { "The Long Haul", "Play for 6 hours in a single session.", "Six hours. Even I take a nap now and then." }
T.WELL_RESTED = { "Well Rested", "Log in with at least a full level of rested experience.", "Rested like a carp on a lazy Sunday." }

T.LEGEND20 = { "Legend of the Pier", "Earn 20 tales.", "They'll talk about you at the tavern. Mostly badly." }
T.LEGEND40 = { "Nat's Favorite", "Earn 40 tales.", "Alright, kid. You can share my fishing spot." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Tangled Lines"
L.JOURNAL_STATS         = "Statistics"
L.STAT_MINUTES          = "%d min"
L.OPT_GUILDNEWS         = "Guild tale news"
L.OPT_GUILDNEWS_TT      = "Show in your chat, in your language, when a guildmate with the addon earns a tale. Your own tales reach them too, unless \"Share my score\" is off or guild announcements already tell them."
L.OPT_REMARKS           = "Nat's asides"
L.OPT_REMARKS_TT        = "Now and then Nat has a word for you: when you die again and again, fall or drown once more, or while you fish. At most one every few minutes, in his portrait with \"Nat speaks\", otherwise in your chat."
L.GUILD_NEWS_ONE        = "%s has a new tale: %s"
L.GUILD_NEWS_MANY       = "%s has %d new tales: %s"
L.DEBUG_HEADER          = "Version %s, data v%d, %d/%d tales, %d points"
L.DEBUG_STATS           = "Counters:"
L.DEBUG_NONE            = "none yet"
L.DEBUG_NEXT            = "Closest tales:"
L.STAT_DEATHS           = "Deaths"
L.STAT_FALL_DEATHS      = "Deaths from a fall"
L.STAT_DROWN_DEATHS     = "Drownings"
L.STAT_GHOST_RUNS       = "Corpse runs"
L.STAT_SPIRIT_RES       = "Spirit Healer resurrections"
L.STAT_FISH             = "Catches"
L.STAT_ZONES            = "Zones visited"
L.STAT_CAMPS            = "Campfires"
L.STAT_TAXIS            = "Flights"
L.STAT_BOOKS            = "Books read"
L.STAT_QUESTS           = "Quests turned in"
L.STAT_ABANDONS         = "Quests abandoned"
L.STAT_HEARTHS          = "Hearthstone uses"
L.STAT_BINDS            = "Hearthstone changes"
L.STAT_BUYBACKS         = "Items bought back"
L.STAT_HUGS             = "Players hugged"
L.STAT_NEEDS            = "Need rolls"
L.STAT_DUEL_LOSSES      = "Duels lost"
L.STAT_MAILS            = "Letters sent"
L.STAT_JUMPS            = "Jumps"
L.STAT_DANCES           = "Dances"
L.STAT_CHICKENS         = "Chickens"
L.STAT_BARBERS          = "Barber visits"
L.STAT_SNACKS           = "Snacks at full health"
L.STAT_WRONG_WAY        = "Wrong way"
L.STAT_OUT_OF_RANGE     = "Out of range"
L.STAT_BAGS_FULL        = "Bags full"
L.STAT_NO_MANA          = "Not enough mana"
L.STAT_MAP_OPENS        = "World map opened"
L.STAT_AFK_CITY_SECONDS = "AFK in a resting area"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "Again? You're doing this on purpose.",
        "Dead again. The graveyard should charge you rent.",
        "That looked painful. From here, it looked funny.",
        "Back to the Spirit Healer. Say hello from me.",
    },
    DEATH_AGAIN = {
        "Three times in ten minutes. Maybe try another spot?",
        "Same mistake, same result. Like casting into a puddle.",
        "I'd tell you to be careful, but where's the fun in that?",
    },
    FALL = {
        "Still testing gravity? Still works.",
        "You fell again. The ground thanks you for visiting.",
        "Aim for the water next time. I keep telling you.",
    },
    DROWN = {
        "Drowned again. Want swimming lessons?",
        "The air is above the water. Just a reminder.",
        "The fish are starting to laugh at you.",
    },
    FISH = {
        "Patience. The big one is still making up its mind.",
        "Hold the rod lower. No, lower. Perfect. Now wait.",
        "That's a small one. I'll say it was huge.",
        "The trick is to want it less than the fish does.",
        "Hear that splash? That was the one that got away.",
        "Good spot. Not as good as mine, of course.",
    },
}

T.TOURIST100      = { "Frequent Flyer", "Take 100 flights.", "A hundred flights. The flight masters know you by name." }
T.BOOKS25         = { "Bookworm", "Read 25 different books, plaques or letters.", "Twenty-five books, and not one about fishing worth a copper." }
T.FISH_CAPITAL    = { "City Angler", "Catch something while fishing in a capital city.", "City fish. Fat, but suspicious." }
T.FATIGUE         = { "Nat Said It Was That Way", "Swim out to sea until fatigue sets in.", "I said the big ones were out there. I didn't say swim." }
T.VISIT_NAT       = { "Finally, an Audience", "Meet Nat Pagle in person.", "You came all this way? Sit down. Let me tell you about the one that got away." }
T.SOFT_LANDING    = { "Soft Landing", "Survive a fall with less than 5% of your health.", "Gravity missed. Barely." }
T.HOT_FEET        = { "Hot Feet", "Take fire damage from lava or a fire, outside of combat.", "A foot bath. In lava. Bold." }
T.GREY_KILLER     = { "Humbled", "Die to a monster whose level is grey to you.", "That one wasn't even trying." }
T.HOGGER          = { "Hogger Says Hi", "Get killed by Hogger.", "Hogger. Everyone has a Hogger story. Yours is short." }
T.AFK_DEATH       = { "Died in Your Sleep", "Die while away from keyboard.", "Peaceful. Like a nap that never ended." }
T.QUICK_REDEATH   = { "Express Return", "Die again less than 10 seconds after coming back to life.", "Back already? Forgot something?" }
T.CHARM_NPC       = { "Charm Offensive", "/kiss or /dance at a non-player character.", "Didn't even blink. They never do." }
T.SNACK50         = { "Second Breakfast", "Eat 50 times while at full health.", "Not hungry, not hurt, eating anyway. A true fisherman." }
T.WRONG_WAY100    = { "Facing the Wrong Way", "Be told 100 times that you are facing the wrong way.", "I cast from the wrong side of the boat once. Hooked my own hat." }
T.OUT_OF_RANGE500 = { "Just Out of Reach", "Be told 500 times that your target is out of range.", "Cast closer. Or buy a longer rod." }
T.BAGS_FULL100    = { "Magpie", "Be told 100 times that your bags are full.", "Sell the rocks. I know you kept the rocks." }
T.NO_MANA250      = { "Running on Empty", "Be told 250 times that you don't have enough mana.", "Drink something. Water, preferably. Lake water, ideally." }
T.MAP500          = { "Always Lost", "Open the world map 500 times.", "Five hundred looks at the map. I just follow the river." }
T.LEGEND60        = { "Lord of the Lake", "Earn 60 tales.", "Sixty tales. Fine. You get my rod when I'm gone. Not before." }

-- More lines from Nat, added after the first one of each tale. One of a tale's
-- lines is picked when it is earned (Feats.lua). Only this language's own tales
-- get them: a tale still in English keeps the English lines.
function ns.AddLines(texts, lines)
    for id, line in pairs(lines) do
        local t = rawget(texts, id)
        if t then t[#t + 1] = line end
    end
end

ns.AddLines(T, {
    LVL10 = "Level ten. My bait has more experience.",
    LVL30 = "Thirty. You're starting to look like a proper catch.",
    LVL60 = "Sixty. Nothing left to learn. Except fishing.",
    LVL10_NODEATH = "Not one death. The Spirit Healer feels neglected.",
    LVL20_DEATH20 = "One death per level. Very organised.",
    LEGACY1 = "A real feat. Give me a moment to find something to exaggerate.",
    GOLD10 = "Ten gold. Don't spend it all on the same lure.",
    GOLD100 = "A hundred gold. The goblins can already smell it.",
    BROKE = "Not a copper. At least nobody will rob you.",
    SALTY_BILL = "Your armour eats better than I do.",
    BUYBACK10 = "Sold, regretted, bought back. The merchant loves you.",
    ZONES10 = "Ten zones. And how many piers? None, I bet.",
    ZONES25 = "Your boots have seen more than my boat.",
    CAMP10 = "Ten campfires. Did you at least bring the fish?",
    CAMP100 = "A hundred fires. The rangers have a file on you.",
    TOURIST25 = "Twenty-five flights. The bird did all the work.",
    TOURIST100 = "From up there you could see every fish. Did you look? No.",
    BOOKS25 = "Bookworms make poor bait. Too dry.",
    QUEST50 = "Fifty quests. Not one of them was \"go fishing\".",
    QUEST250 = "Two hundred and fifty favours. Do they ever say thank you?",
    QUEST1000 = "A thousand quests. Azeroth owes you a holiday. Take it on my pier.",
    ABANDON10 = "I respect someone with priorities.",
    FULL_LOG = "Forty promises at once. Bold.",
    HEARTH50 = "Fifty times home. Your innkeeper is starting to worry.",
    BINDER10 = "The fish don't move house. Why should you?",
    FISH1 = "First catch. Frame it. Or eat it.",
    FISH100 = "A hundred fish. Now you're just showing off.",
    FISH1000 = "A thousand. Fine. You may call me Nat.",
    DROWN1 = "Water goes on the outside. Write that down.",
    FISH_CAPITAL = "Don't eat it. You don't know where it's been.",
    FATIGUE = "Turn around. The shore is the part that isn't wet.",
    VISIT_NAT = "Mind the mud. And my spot.",
    DEATH1 = "First death. The run back builds character.",
    DEATH25 = "You're on first-name terms with the angel now.",
    DEATH100 = "A hundred deaths. The graveyard is home now.",
    FALL1 = "The ground won. It usually does.",
    FALL10 = "Gravity is starting to take it personally.",
    DING_DONG = "A level and a grave in one minute. Efficient.",
    SAME_PLAYER = "Twice in five minutes. The monster wants your autograph.",
    SAME_PLAYER_2 = "That's not bad luck any more, that's a hobby.",
    ALL_RED = "Everything broken, including your pride.",
    SOFT_LANDING = "You bounce better than my bobber.",
    HOT_FEET = "No fish live in there. I checked. Once.",
    GREY_KILLER = "At the tavern, we'll say it was an elite.",
    HOGGER = "Next time, bring friends. Or a bigger stick.",
    AFK_DEATH = "Next time, nap while fishing. It's safer.",
    GHOST_RUN50 = "You could do it with your eyes closed. Please don't.",
    SPIRIT_HEALER = "Ten minutes of weakness. Spend them fishing.",
    SAVED_BY_STRANGER = "A kind stranger. Rarer than a golden carp.",
    QUICK_REDEATH = "The Spirit Healer didn't even get to sit down.",
    ROLL_1 = "Even dice have bad days.",
    ROLL_100 = "Don't waste that on loot. Bet on fish.",
    HUGS50 = "Fifty hugs. The innkeepers are talking.",
    NEED50 = "Your bags must be bottomless.",
    DUEL_LOSS10 = "Ten defeats. You're very generous with your victories.",
    MAIL50 = "The postal service should hire you.",
    FOLLOWER = "Five minutes on autopilot. Did you enjoy the view?",
    CHARM_NPC = "I tried that with a murloc once. Never again.",
    JUMP100 = "A hundred jumps. The ground feels neglected.",
    JUMP1000 = "Your knees will be writing to me.",
    JUMP5000 = "Five thousand. Ever thought of becoming a salmon?",
    DANCE100 = "A hundred dances. Not one with me.",
    CHICKEN10 = "The real chickens are offended.",
    NAKED = "The murlocs are blushing.",
    BARBER5 = "The fish still won't recognise you.",
    IMPATIENT = "Someone worked hard on that. Probably.",
    SNACK50 = "Save some bread for the ducks.",
    WRONG_WAY100 = "The fish is in front of you. Usually.",
    OUT_OF_RANGE500 = "The fish always swims just past where your line lands.",
    BAGS_FULL100 = "A real fisherman throws the old boots back.",
    NO_MANA250 = "Even worms rest between casts.",
    MAP500 = "X marks the spot. The spot is a pier. The pier is mine.",
    AFKCITY = "An hour without moving. You'd make a fine heron.",
    NIGHT_OWL = "Go to bed. The fish will still be here tomorrow.",
    MARATHON = "Six hours. Drink some water. Not lake water.",
    WELL_RESTED = "All that rest. Now go waste it.",
    LEGEND20 = "Twenty tales. I'll only have to exaggerate half of them.",
    LEGEND40 = "Forty tales. You're making my job too easy.",
    LEGEND60 = "Even I couldn't make up your stories.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Creatures killed"
L.STAT_DUNGEONS         = "Dungeons beaten"
L.STAT_AUCTIONS         = "Auctions posted"
L.STAT_WAVES            = "Waves"
L.STAT_DRINKS           = "Drinks"
L.STAT_CRITTERS         = "Critters killed"
L.STAT_DUNGEON_DEATHS   = "Deaths in dungeons"
L.STAT_FACTIONS         = "Factions met"
L.STAT_BANDAGES         = "Bandages used"
L.STAT_AUCTION_BUYS     = "Auction purchases"
T.KILLS1000   = { "Thinning the Herd", "Kill 1,000 creatures.", "A thousand. And not one of them was a fish. What a waste." }
T.KILLS10000  = { "Ten Thousand Fewer", "Kill 10,000 creatures.", "Ten thousand. Somewhere, a gravedigger is buying a bigger shovel." }
T.VANCLEEF    = { "A Ship in a Mine", "Defeat Edwin VanCleef in the Deadmines.", "A ship. In a mine. And they call MY stories tall." }
T.DUNGEONS5   = { "Deep Diver", "Defeat the last boss of 5 different dungeons.", "Five dungeons. Dark, damp, and not one decent fish." }
T.DUNGEONS10  = { "Dungeon Delver", "Defeat the last boss of 10 different dungeons.", "Ten dungeons. You've seen more caves than a cave fish." }
T.DUNGEONS20  = { "Master of the Depths", "Defeat the last boss of 20 different dungeons.", "Twenty dungeons. I went into one once. I hid in the boat." }
T.AUCTION100  = { "Market Stall", "Put up 100 auctions at the auction house.", "A hundred auctions. The goblins say you're good for business." }
T.AUCTION1000 = { "Goblin at Heart", "Put up 1,000 auctions at the auction house.", "A thousand auctions. Feel your ears. Getting pointy?" }
T.WAVE100     = { "Friendly Wave", "Wave 100 times.", "A hundred waves. Some of them even waved back." }
T.WAVE1000    = { "Lighthouse Keeper", "Wave 1,000 times.", "A thousand waves. Your waving arm is stronger than your sword arm." }
T.DRINK500    = { "Tavern Regular", "Have 500 drinks.", "Five hundred drinks. And not one round for old Nat?" }
T.CRITTER50   = { "No Rabbit Is Safe", "Kill 50 critters.", "Fifty critters. What did the squirrels ever do to you?" }
T.DUNGEON_DEATH25 = { "Dead Weight", "Die 25 times in dungeons.", "Twenty-five deaths underground. Your group must love you." }
T.FACTIONS25      = { "Everyone's Friend", "Meet 25 factions.", "Twenty-five factions. And not one of them is a fishing club." }
T.BANDAGE50       = { "Patched Up", "Use 50 bandages.", "Fifty bandages. You're more linen than flesh by now." }
T.AUCTION_BUY100  = { "Big Spender", "Buy 100 items at the auction house.", "A hundred purchases. Ever thought of catching your own fish?" }
ns.AddLines(T, {
    KILLS1000 = "Leave some for the others.",
    KILLS10000 = "Azeroth gets quieter wherever you go.",
    VANCLEEF = "Did you at least check the hold for fishing gear?",
    DUNGEONS5 = "Bring a rod next time. Underground lakes are full of surprises.",
    DUNGEONS10 = "Ten bosses, ten bags of loot. Any bait in there?",
    DUNGEONS20 = "Twenty bosses. I've only ever beaten one: a very stubborn eel.",
    AUCTION100 = "Sell bait. Bait always sells.",
    AUCTION1000 = "Undercut by one copper. The oldest trick there is.",
    WAVE100 = "Careful, you'll scare the fish.",
    WAVE1000 = "Even the tide waves less than you.",
    DRINK500 = "Water counts. I checked. Disappointing.",
    CRITTER50 = "The rabbits talk about you. In whispers.",
    DUNGEON_DEATH25 = "Next time, let the tank go first.",
    FACTIONS25 = "Careful. One of them always ends up hating you.",
    BANDAGE50 = "In my day, we used seaweed.",
    AUCTION_BUY100 = "The goblins wave when they see you coming.",
})
