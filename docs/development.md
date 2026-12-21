# Developing Nat's Tall Tales

`docs/`, `tests/` and `tools/` are for development: they never go into the players' zip (see `.pkgmeta`).

## Ground rules

WoW: Forever runs the modern client API (Midnight era) on Lua 5.1. Three rules shape the addon:

- **Nothing from combat.** The combat log (`COMBAT_LOG_EVENT_UNFILTERED`) is reserved for the game and nothing that happens in combat may be used for calculations: the addon does without both, and sends nothing in combat.
- **Secret values.** Some values (health, names, GUIDs, incoming messages...) can be secret: test them with `ns.isSecret` before comparing them.
- **Identifiers are frozen.** A tale's identifier is the key of the players' saved data: it never changes once published.

## The files

Everything below lives in `NatsTallTales/`, the addon folder.

| File | Role |
|---|---|
| `Feats.lua` | The list of tales and categories: data only |
| `Locales/*.lua` | The texts, one language per file. `enUS.lua` is the fallback for every other one |
| `Util.lua` | Small helpers every file uses: chat, addon messages, units, the game's format strings |
| `Core.lua` | Saved variables and migrations, earning tales (`Inc`, `Trigger`), `/nat` commands, the event frame |
| `Social.lua` | The score shared with other players, chat announcements, guild news, the line in tooltips |
| `Trackers.lua` | What each game event counts towards the tales, and Nat's asides |
| `Alerts.lua`, `Alerts.xml` | The banners (the achievement one with 1 to 3 stars, the legendary one for the Legends), their sounds and the parade: tales earned together are queued, in a crescendo, the Legends last |
| `Nat.lua`, `Nat.xml` | Nat speaking: his portrait and his line, a copy of the game's talking head, registered in the alert chain so that banners stack above him. `Nat.lua` loads before `Nat.xml` |
| `Journal.lua`, `Journal.xml` | The journal window |
| `Options.lua` | Options panel, add-ons menu button, key binding |
| `Minimap.lua` | The minimap button |
| `CHANGELOG.md` | What changes, version by version, for players |

The text of the CurseForge and Wago page is in `docs/description.md`, English first, then French.

## Saved data

Data lives in `NatsTallTalesDB` (account) and `NatsTallTalesCharDB` (character), each with a `schema` number. To change their format, raise `SCHEMA` in `Core.lua` and add a numbered migration to `ACCOUNT_MIGRATIONS` or `CHAR_MIGRATIONS`. Never edit a migration that has been published: add a new one. `tests/run.lua` starts from 0.3.0 saved data.

A new option is declared in `ACCOUNT_DEFAULTS` (`Core.lua`) and in the `OPTIONS` list (`Options.lua`), with its texts in each language.

## Network messages

Nat's Tall Tales talks to other players' copies over hidden addon messages, prefix `NatTales1`:

- `S:points:tales:deaths`: the player's score, sent to the guild and the group 5 s after it changes, and in answer to `Q`.
- `Q`: "what is your score?", whispered when the mouse is over a player whose score is unknown or more than 10 minutes old (at most every 2 minutes per player).
- `E:count:ID,ID,...`: guild news, the tales a guildmate just earned (at most 12 identifiers per message).

Received numbers are bounded (`MAX_POINTS`, `MAX_TALES`, `MAX_DEATHS` in `Social.lua`), far above anything reachable, so that a newer version with more tales is never refused; an out-of-range message is ignored. Received scores are forgotten after a day. Nothing is sent in combat, and the "Share my score" option turns `S` off.

## Adding a tale

### 1. Define it in `Feats.lua`

One line, in the category you want. Three ways to earn it:

```lua
-- A counter reaches a threshold (the most common)
{ id = "FISH500", cat = "WATER", points = 20, icon = I.."INV_Fishingpole_02", stat = "fish", goal = 500 },

-- A condition checked regularly (level, gold, number of tales...)
{ id = "LVL40", cat = "LEVEL", points = 15, icon = I.."INV_Misc_Fish_02", check = level(40) },

-- A specific event, fired from Trackers.lua with Trigger("MY_ID")
{ id = "MY_ID", cat = "SILLY", points = 10, icon = I.."INV_Misc_QuestionMark", event = true },
```

Optional fields:

- `secret = true`: shown as "???" in the journal until it is earned.
- `serious = true`: plays the achievement fanfare instead of the fishing splash (level milestones, big counters).
- `legendary = true`: legendary banner and sound. Kept for the rarest tales (today, the Legends).

All the others get the achievement banner, with 1 star up to 5 points, 2 up to 15, 3 above. When several tales come together, they parade from the smallest to the biggest, the Legends last. Nat reads every tale: the parade follows his pace, one banner at a time, held on screen while he speaks (without Nat, in combat or after a right-click, banners come two by two).

Rules:

- **An identifier never changes once published** (see the ground rules).
- Removing a tale breaks nothing: the addon ignores old entries.
- Icons are the game's own (`Interface\Icons\...`). A missing icon shows as a green square: check it with `/nat test` or in the journal.

### 2. Write its texts

One line in each file of `Locales/`: name, condition, Nat's line.

```lua
T.FISH500 = { "Big Catch", "Catch 500 things while fishing.", "Five hundred. Leave a few for me." }
```

English (`enUS.lua`) is required. A language that does not have its line yet shows the English one, without an error.

Nat can have several lines for the same tale: add the extra ones in the `ns.AddLines(T, { ... })` block at the bottom of the language file (`FISH500 = "Again? There won't be any left for anyone.",`). One line is drawn at random when the tale is earned, then kept (`cdb.lines`): the banner, Nat, the journal and the chat all tell the same version. `tools/check.py` reports the tales that have a single line.

### 3. If the counter does not exist yet: `Trackers.lua`

Existing counters: `jumps`, `deaths`, `fallDeaths`, `drownDeaths`, `camps`, `afkCitySeconds`, `dances`, `chickens`, `quests`, `zones`, `fish`, `hearths`, `ghostRuns`, `spiritRes`, `needs`, `duelLosses`, `mails`, `buybacks`, `barbers`, `binds`, `abandons`, `taxis`, `hugs`, `books`, `snacks`, `mapOpens`, and the red error message ones: `wrongWay`, `outOfRange`, `bagsFull`, `noMana`.

A red error message from the game is counted without code: add the name of the game string (`ERR_...` or `SPELL_FAILED_...`) to `ERROR_STRINGS` at the top of `Trackers.lua`. The same error counts at most once per second.

A new counter also goes on the Statistics page of the journal: add it to `STAT_GROUPS` (`Journal.lua`) and write its label `L.STAT_MY_COUNTER` in each language (the counter's name in capitals, a `_` before each capital). If the game keeps a statistic of the same thing, add its ID to `GAME_STATISTICS` (`Core.lua`): the counter then catches up with it at every login. If only the game can count it (no event tells the addon), add it to `GAME_COUNTERS` instead, with no `Inc` anywhere: it is read at login, then every 10 seconds out of combat. A new dungeon's last boss goes in `DUNGEON_BOSSES`; raids stay out. Check the ID in game first: `/run print(GetStatistic(ID), GetAchievementInfo(ID))`. To list every statistic of a character: `/run local t={} for _,c in ipairs(GetStatisticsCategoryList()) do for i=1,GetCategoryNumAchievements(c) do local id,n=GetAchievementInfo(c,i) if id then t[#t+1]=id.."|"..n.."|"..tostring(GetStatistic(id)) end end end NatsTallTalesDB.dump=t print(#t)`, then `/reload` and read `NatsTallTalesDB.dump` in `WTF/Account/<account>/SavedVariables/NatsTallTales.lua`; `/run NatsTallTalesDB.dump=nil` clears it.

For a new counter, listen to the game event and call `Inc("myCounter")`:

```lua
-- Core.lua, in the PLAYER_LOGIN event list: "MY_EVENT",
-- Trackers.lua:
function handlers.MY_EVENT() Inc("myCounter") end
```

For an `event = true` tale, call `Trigger("MY_ID")` at the right moment. Both take care of the rest: banner, sound, Nat's line, announcement, shared score, journal, Legends.

Before using a game function or event, check that it exists in Forever: the generated API documentation is in the public copy of the client's interface code, `forever` branch of the `Gethe/wow-ui-source` GitHub repository (folder `Interface/AddOns/Blizzard_APIDocumentationGenerated`). Follow the ground rules above: no combat log, nothing counted in combat, secret values tested first.

### 4. Test it

Earn the tale in a scenario of `tests/scenarios/` with its real game event, then check it with `expect("MY_ID", "what earned it")`. A milestone goes in `08_milestones.lua`: `almost("FISH500")` takes it back and sets its counter one short of the goal, then `fire("LOOT_OPENED")` must bring it. An `event = true` tale goes next to the tales like it. The last scenario fails when a tale was never earned.

### 5. Adding a category (optional)

Add its identifier to `ns.Categories` (`Feats.lua`), at the place you want, and a line `L.CAT_MYID = "..."` in each language. The journal creates the button by itself.

## Checking

```sh
luacheck .                      # lint, configured in .luacheckrc
python3 tools/check.py          # definitions and translations
lua5.1 tests/run.lua            # the test scenarios, in the 10 client languages
lua5.1 tests/run.lua frFR       # one language, with the details
```

The CI runs all three on every push, and before every release. `.luacheckrc` lists the WoW API the addon uses: luacheck reports any other global, which is either new API to add to the list or a typo.

`tools/check.py` stops on a real error (unknown category, missing English text, `%d` lost in a translation, `event` tale never fired...) and reports the translations still missing.

The tests run on a fake WoW client, `tests/harness.lua`, which loads the addon as the game does (from the `.toc`). The scenarios in `tests/scenarios/` then play one game, in order, from 0.3.0 saved data: login and migration, the trackers, the banners and their stars and sounds, Nat speaking, the journal, the minimap button and the tooltip, the 0.5.0 tales, the milestones, guild news, Nat's asides, the statistics, secret values, and a last pass over **every** tale (its text, its banner, its journal card). Every tale is earned at least once by its own game event; a milestone is taken back, its counter set one short of its goal, and the event must bring it back. A new tale needs its own check (see "Test it" above). The scenarios share the context the harness returns: `S`, the game world they set (level, money, clock, map...), and `seen`, what the client recorded (sounds, banners, Nat's lines, chat, addon messages).

The tests do not replace a test in game: the real display, the sounds, Nat's 3D model and the icons are checked with `/nat test` and `/nat`.

In combat, the test client hands over the tables that come with an event as the game does: secret, field by field. A test fails when a handler reads fields of such a table without asking `issecretvalue` about any of them, which is how the `isFullUpdate` error of Nat's Tall Tales 0.5.1 would have been caught.

## Checking in game

The tests run on a simulated client, and the real one can still differ: the achievement banner warning and the Lua error on secret aura fields, both fixed in 0.5.2-beta, were first seen in game. Before tagging a version, copy the addon folder of the repository into `Interface/AddOns`, restart the game (a new or changed file needs a restart, `/reload` is not enough), show Lua errors with `/console scriptErrors 1`, then:

- `/nat` opens the journal: open a category and the statistics page.
- `/nat test` shows a banner, and Nat reads it.
- Hover another player who has the addon: the tooltip line.
- Fight once, with buffs and debuffs coming and going: auras change in combat.
- The minimap button and the entry in the game's add-ons menu.

No error window should open. `/console scriptErrors 0` hides them again.

## Releasing a version

The version number comes from the git tag: the TOC holds `@project-version@`, which the BigWigs packager fills in. While the addon is in beta, versions are `0.x.y-beta`.

1. Check the addon in game (above).
2. In `NatsTallTales/CHANGELOG.md`, turn `## Unreleased` into the version and its date, `## 0.6.0-beta (YYYY-MM-DD)`, in the same style: what the player sees, then an "Unchanged:" line.
3. If what players see has changed, update `docs/description.md`, in both languages.
4. Commit and push, then tag the version and push the tag:

   ```sh
   git tag -a 0.6.0-beta -m "Nat's Tall Tales 0.6.0-beta"
   git push origin 0.6.0-beta
   ```

The release workflow checks that the changelog's first section is the tag and runs the lint and the tests on the tagged commit; if any of them fails, nothing is published. Then the packager publishes to CurseForge, Wago and GitHub Releases.

To build the zip locally without publishing anything, run the BigWigs packager with `-d` (skip upload): it reads the same `.pkgmeta` and fills in the version from the tag.
