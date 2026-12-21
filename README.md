<p align="center">
  <img src="docs/images/banner.png" alt="Nat's Tall Tales: absurd achievements for WoW Forever, told by Nat Pagle" width="900">
</p>

<p align="center">
  <a href="https://github.com/sys-harmony/wow-nats-tall-tales/actions/workflows/tests.yml"><img src="https://github.com/sys-harmony/wow-nats-tall-tales/actions/workflows/tests.yml/badge.svg" alt="Tests"></a>
  <a href="https://github.com/sys-harmony/wow-nats-tall-tales/releases"><img src="https://img.shields.io/github/v/release/sys-harmony/wow-nats-tall-tales?include_prereleases&sort=semver" alt="Latest release"></a>
  <a href="https://www.curseforge.com/wow/addons/nats-tall-tales"><img src="https://img.shields.io/curseforge/dt/1859918?label=CurseForge" alt="CurseForge downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/sys-harmony/wow-nats-tall-tales" alt="MIT license"></a>
</p>

**Nat's Tall Tales** adds 95 absurd achievements to **World of Warcraft: Forever**, told by the fisherman Nat Pagle: die twice in five minutes, skip a cinematic, hug fifty strangers. Each tale pops up in the game's own achievement banner, and Nat reads it aloud in a talking head.

Get it on [CurseForge](https://www.curseforge.com/wow/addons/nats-tall-tales), [Wago](https://addons.wago.io/addons/YK9xmj6L) or from the [Releases](../../releases) page. Public beta: versions are `0.x.y-beta`.

<p align="center">
  <img src="docs/images/2-banners.png" alt="Tale banners with one to three stars, and the legendary banner" width="720">
</p>

## Highlights

- **No combat log.** WoW: Forever reserves the combat log to the game and keeps combat data from addons. Every tale is detected from ordinary game events, the game's red error messages and its statistics; nothing is computed from a fight ([`Trackers.lua`](NatsTallTales/Trackers.lua)).
- **The game's own interface.** Tales go through the client's alert system, so they queue and stack like real achievements; Nat's talking head is registered in the same alert chain ([`Alerts.lua`](NatsTallTales/Alerts.lua), [`Nat.lua`](NatsTallTales/Nat.lua)). The journal is a scroll box over a data provider ([`Journal.lua`](NatsTallTales/Journal.lua)).
- **Data-driven tales.** A tale is one line of data with one of three triggers: a counter reaching a goal, a condition checked regularly, or an event ([`Feats.lua`](NatsTallTales/Feats.lua)). [`tools/check.py`](tools/check.py) validates every definition and translation, placeholders included.
- **Peer-to-peer, language-neutral.** Scores and guild news travel over a hidden addon channel as tale IDs only, so each player reads them in their own language. Received numbers are bounded, and forgotten after a day.
- **Versioned saved data.** Numbered migrations upgrade saves one version at a time and leave data from a newer version untouched.
- **Tested in every client language.** A fake WoW client loads the addon from its TOC on Lua 5.1 and plays 14 scenarios in one game, from 0.3.0 saved data: each of the 95 tales is earned by its own game event, and every banner, sound, line from Nat and journal card is checked, in all 10 client languages. In combat, event data is secret as in the game.

## Repository layout

| Path | Content |
|---|---|
| [`NatsTallTales/`](NatsTallTales) | The addon, exactly as players get it |
| [`tests/`](tests) | Tests on Lua 5.1: a fake WoW client (`harness.lua`), the scenarios it plays (`scenarios/`) and their runner (`run.lua`) |
| [`tools/`](tools) | `check.py`: validation of tale definitions and translations |
| [`docs/`](docs) | [Development guide](docs/development.md) (adding a tale, saved data, releasing), the CurseForge and Wago page text, images |
| [`.github/workflows/`](.github/workflows) | Lint and tests on every push; release on every tag |
| `.luacheckrc`, `.pkgmeta` | Lint rules, and packaging rules for the BigWigs packager |

## Development

```sh
luacheck .                # lint
python3 tools/check.py    # tale definitions and translations
lua5.1 tests/run.lua      # the test scenarios, in every client language
```

**Releases** are cut by pushing a tag. The release workflow runs the lint and the tests on the tagged commit, then the [BigWigs packager](https://github.com/BigWigsMods/packager) publishes to CurseForge, Wago and GitHub Releases. The version number comes from the tag; what changed is in [`NatsTallTales/CHANGELOG.md`](NatsTallTales/CHANGELOG.md).

## Bugs and ideas

Open an [issue](../../issues/new/choose): a bug form, and one for new tales. Nat always has room for one more story.

## License

[MIT](LICENSE) © sys-harmony. Nat Pagle and World of Warcraft belong to Blizzard Entertainment; this fan project is not affiliated with or endorsed by Blizzard. Its humour owes a lot to [Goblin Glory](https://www.curseforge.com/wow/addons/goblin-glory).
