# Changelog

## 0.6.2-beta (2026-12-26)

- The tale for opening your map 500 times has its icon back.
- In a battleground with friends, announcements and scores reach your own group instead of being lost.
- On a new install, the minimap button no longer lands on the one of Vestiges.

## 0.6.1-beta (2026-12-25)

- **Players are recognised by their full name.** On WoW: Forever everyone has a first name and a surname. Scores now show on the right player when several share a first name, your own tales no longer come back to you as guild news, and your rolls and duels count whichever way the game writes your name.
- A score earned during a fight reaches your guild and group once the fight is over, instead of never.
- In a group made by the game (dungeon finder, battleground), announcements and scores go to the instance chat, the only one that group hears. When the game locks chat, your new tale shows in your own chat instead of nowhere.
- Group announcements are now off on a new installation, like guild announcements: turn them on in the options. If you already use Nat's, your setting does not change.

## 0.6.0-beta (2026-12-21)

- **Your past counts now.** Quests turned in and abandoned, Hearthstone uses, flights, fish caught, deaths, drownings and deadly falls now start from the game's own statistics, which it has kept since your character was created, instead of from the day you installed Nat's. Characters who already have the addon catch up at their next login, and the tales they have earned meanwhile pop up then, without guild news. A counter is never lowered.
- **16 new tales, from the game's own statistics**, 95 in all and 1,370 points. Kill 1,000 then 10,000 creatures, defeat Edwin VanCleef in the Deadmines, beat the last boss of 5, 10 and 20 different dungeons, die 25 times in dungeons, meet 25 factions, use 50 bandages, put up 100 then 1,000 auctions, buy 100 items at the auction house, wave 100 then 1,000 times, have 500 drinks, kill 50 critters. Your past counts here too: they start from what the game has counted since your character was created. Ten new counters on the Statistics page.
- **Duels lost** also start from the game's statistic.
- **Hogger Says Hi** now comes from the game's own count of the deaths Hogger caused, so it is told even when Hogger was not your target, or for a death before you installed Nat's.

## 0.5.6-beta (2026-12-15)

- The minimap button is redrawn, in the standard size of minimap buttons: the hook sits in the middle of its ring, and the gap that let the world show through on its left is gone.

## 0.5.5-beta (2026-12-14)

- No more Lua error every 10 seconds during some boss fights, when the game hides even your own AFK flag. The same kind of fault is fixed wherever Nat's reads something the game can hide: deaths, hugs, tooltips, campfires, resurrections.

## 0.5.4-beta (2026-12-12)

- When your quest log fills up, Nat now speaks of forty promises, the size of the Forever quest log, no longer twenty-five.

## 0.5.3-beta (2026-12-12)

- **Italiano**: Nat now tells his tales in Italian too, the last language of the Forever client still missing.
- No more Lua error a moment after dying from a fall, when the death came before the addon had noticed the landing.

## 0.5.2-beta (2026-12-12)

- No more Lua error about `isFullUpdate` when your auras change during a fight: the game hides that information in combat, and the campfire check now leaves it alone.
- Earning a tale no longer makes the game warn about `AchievementShield_OnLoad` (visible with error-catching addons such as BugSack): the game's achievement window is now loaded before the first banner, as the game itself does.
- The minimap button, the add-on list and the add-ons menu now show the addon's own logo, redrawn to stay recognisable at that small size.

## 0.5.1-beta (2026-12-12)

- Scores, tale counts and death counts received from other players are now checked: an impossible number (a broken or modified client) is ignored instead of showing up in your tooltips and guild news.
- Until 1.0, version numbers end in "-beta".

## 0.5.0 (2026-12-10)

- 19 new tales, 79 in all, 1,170 points, 18 secret. A new category, **Tangled Lines**, for the game's red error messages:
  - Facing the Wrong Way (100 times), Just Out of Reach (500), Magpie (bags full, 100), Running on Empty (not enough mana, 250), Always Lost (open the world map 500 times). The same message counts at most once a second, so mashing a key does not count ten times.
  - Hot Feet: step into lava or a fire, outside of a fight. Soft Landing: survive a fall with less than 5% health. Nat Said It Was That Way: swim out to sea until the fatigue bar appears.
  - Died in Your Sleep (die while AFK), Express Return (die again less than 10 seconds after coming back), Humbled (killed by a grey-level monster), Hogger Says Hi.
  - Finally, an Audience: go and meet Nat Pagle himself. City Angler: catch something in a capital. Second Breakfast: eat 50 times at full health. Charm Offensive: `/kiss` or `/dance` at an NPC. Bookworm: read 25 books, plaques or letters. Frequent Flyer: 100 flights.
  - Lord of the Lake: a third Legend, for 60 tales.
- Nat has two lines for every tale now. One is picked when you earn it and stays: the banner, Nat, the journal and the chat all tell the same version. Tales you already had keep their line.
- Nat's asides: now and then, Nat has a word for you when you die again and again, fall or drown once more, or while you fish. Never on top of a new tale, at most one every few minutes. Can be turned off in the options.
- Guild news: guildmates with the addon see your new tales in their chat, in their own language, and you see theirs. The tales of one moment travel in one message; secrets stay "???" for those who haven't earned them. Nothing goes out when "Share my score" is off, or when guild announcements already post the tale. The display can be turned off in the options.
- The journal has a Statistics page: every counter the addon keeps (deaths, jumps, catches, flights, errors, books...), grouped by category.
- `/nat debug` prints every counter and the five tales closest to done.
- Aura updates that change nothing are skipped before any work.
- Unchanged: all tales from 0.4 and their counts, your earned tales and their dates, the banners, Nat speaks, sharing, the minimap button.

## 0.4.0 (2026-12-07)

- The tale journal: `/nat`, a key binding (Options > Keybindings > AddOns), the add-ons menu next to the minimap or the new minimap button opens a window built with the art of Forever's own Legacy window. A summary with your progress in each category and your latest tales, then one page per category: icon, Nat's line, points, the date you earned it, and a progress bar for tales you are counting towards, which moves as you play, even with the journal open. A search box finds any tale by its name, its description or Nat's line. Nat's lines are in gold, like the flavour text of an item, and tales you haven't earned yet stay readable on their greyed-out cards.
- Secret tales: 13 tales show as "???" until you earn them. Nat isn't telling. Not yet.
- Tales now pop up in the game's achievement banner, with 1, 2 or 3 stars next to "Nat tells a tale..." depending on their points. The two Legend tales get the legendary loot banner instead.
- Tales earned together come in one single file, as a crescendo: one star first, then two, then three, and the Legends close the parade.
- Every tale sounds like a catch: the splash of a bite, then the reel-in the game plays when you land a fish. Serious tales (levels 30 and 60, 100 gold, 25 zones, 1,000 quests, 1,000 fish, your first Legacy challenge) add the achievement fanfare, the Legends the legendary loot sound. The slide whistle is gone.
- Nat speaks: Nat Pagle appears in the game's talking head, the portrait NPCs use when they speak to you, and reads every tale in full. No more hovering a banner to read his line. The parade follows his pace: one banner at a time, which stays while he speaks and leaves with him, and the banners stack above him like they do above any talking head.
  - Click Nat to skip to the next tale; right-click to silence him for the rest of the batch (the remaining banners then come two by two).
  - In a fight, the banners come as usual and Nat reads their lines once it is over.
  - On by default. Can be turned off in the options: his lines then stay in your chat.
- Minimap button: a fishing hook on the edge of the minimap. Left-click opens the journal, right-click the options, drag it to move it around the minimap (round or square). Hide it in the options or with `/nat minimap`.
- Click a banner to open the journal on that tale. Right-click dismisses it, as with any game banner.
- 28 new tales, 60 in all, in 11 categories. Two new categories: Back to the Surface (resurrections) and Fishing Buddies (social). Among the new ones:
  - Same Player Casts Again I: die twice within 5 minutes. Same Player Casts Again II: die 3 times within 10 minutes;
  - Ding, Dong: die less than a minute after gaining a level;
  - Birthday Suit, Seeing Red, Salty Bill, Buyer's Remorse, Rotten Luck and Golden Hand (`/roll` 1 or 100), Free Hugs, Sunday Duelist, Night Owl, The Long Haul, and more;
  - Nat's Favorite: earn 40 tales.
- Nat comments on your Legacy challenges each time you complete one, in his talking head (or your chat), only for you. Can be turned off.
- Options panel: Options > AddOns > Nat's Tall Tales. Group and guild announcements, sharing your score, the tooltip line, sounds, Nat speaks, Legacy comments, the minimap button. `/nat options` opens it.
- Every text speaks the 8 languages of the client: English, French, German, Spanish (Spain and Latin America), Brazilian Portuguese, Russian, Korean and Traditional Chinese.
- Campfires count when you sit by the fire (the "Welcoming Campfire" buff), in every language, instead of when you walk near one.
- The Hearthstone is recognised from the item itself, whatever spell Forever gives it.
- Drowning is recognised even when the game stops the breath bar just before your death.
- Jumps count only when you actually leave the ground: mashing the jump key, or pressing it in the air or while swimming, no longer adds jumps.
- Saved data now carries a version number and upgrades itself on login. Everything from 0.1 to 0.3 is kept.
- Scores of other players older than a day are dropped from your saved file, so it does not grow forever.
- `/nat test` shows a few banners and Nat speaking, without earning anything.
- Unchanged: all tales from 0.3 and their counts, the tooltip line, the death count, sharing, the first-login parade.

## 0.3.0 (2026-12-07)

- Tales now pop up in the game's own golden banner, the one that says "New recipe learned". It stacks with loot and recipe toasts instead of covering them, and appears where the game shows its other alerts.
- On the banner: hover to read the whole tale (what you did, Nat's line, the points), right-click to dismiss it, left-click to list all your tales.
- Nat's line always reaches your chat: in the group or guild announcement when there is one, otherwise just for you.
- If the game's banner is ever unavailable, the old toast takes over on its own.
- Unchanged: the 32 tales, the sound, the tooltip line, sharing.

## 0.2.2 (2026-11-29)

- The tooltip now shows deaths too: "Nat's Tall Tales: 120 pts - 42 deaths" ("1 death" for a lucky one).
- First login: if the game still keeps its "Total deaths" statistic, the count starts from your real total instead of zero.
- Players on 0.2.1 or older show "0 deaths" until they update: everyone should update.
- Unchanged: tales, banner, sound, sharing.

## 0.2.1 (2026-11-29)

- First login: every tale you have already earned pops up, one after another. On purpose.
- Unchanged: tales, sound, tooltip line, sharing.

## 0.2.0 (2026-11-29)

- Renamed Nat's Tall Tales ("Les histoires de pêcheur de Nat" in French). Every line is now told by Nat Pagle. The command is `/nat`.
- 32 tales in 8 categories: The Long Cast (levels), The Tackle Box (gold), Uncharted Waters (zones and campfires), Odd Jobs (quests and Hearthstone), By the Water (fishing and drowning), Big Splashes (deaths and falls), Shenanigans (jumps, dances, chickens, idling) and Legend.
- New things counted: quests turned in, zones visited, fish caught, drownings, Hearthstone uses and `/chicken`.
- Your score is sent once, 5 seconds after your last new tale, instead of once per tale.
- Unchanged: toast, sound, tooltip line, group announcements.

## 0.1.0 (2026-11-29)

First version, called Absurd Feats, for WoW: Forever 1.60.x.

- 15 silly achievements: jumps, deaths, deaths from a fall, campfires, idling in town, dancing, a few level and gold oddities.
- A golden toast with its own sound, a slide whistle and a "boing".
- Your points in the tooltip of other players who have the addon. Nothing is asked of anyone more than once every 2 minutes.
- Group announcements on by default, guild announcements off until you turn them on, at most one every 30 seconds.
- Fair play: no combat data, nothing computed in combat, nothing sent to players of the other faction.
