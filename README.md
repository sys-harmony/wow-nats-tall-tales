# Nat's Tall Tales

**79 absurd achievements for World of Warcraft: Forever, told by Nat Pagle himself.** Die twice in five minutes, skip a cinematic, hug fifty strangers: Nat turns your everyday adventures into tall tales, pops them up in the game's own banners and reads every one of them to you.

- 79 tales in 12 categories, 1,170 points, 18 of them secret.
- Banners with 1 to 3 stars, a talking-head Nat, a journal with progress bars, and statistics.
- Solo or in a group, from level 1 to 60. Nothing to set up.
- 8 languages: English, Deutsch, Español (ES and MX), Français, Português (BR), Русский, 한국어, 繁體中文.

> Public beta: it is played on the live WoW Forever client, but it is new. If something looks wrong, please open an issue.

## Install

Download Nat's Tall Tales from CurseForge or Wago with your addon manager, or take the zip from the [Releases](../../releases) page and copy the `NatsTallTales` folder into your `Interface/AddOns/` folder.

Then type `/nat` to open the journal.

What changed in each version is in [`NatsTallTales/CHANGELOG.md`](NatsTallTales/CHANGELOG.md).

## Report a bug

Open an [issue](../../issues) with your addon version, what you were doing, and the Lua error if there is one (`/console scriptErrors 1` shows them). `/nat debug` prints every counter, which helps.

## Repository layout

| Path | Content |
|---|---|
| `NatsTallTales/` | The addon, exactly as players get it |
| `tests/` | Smoke tests, run outside the game with Node.js |
| `tools/` | Checks and a local build script |
| `docs/development.md` | How the addon is built, and how to add a tale |
| `docs/description.md` | The text of the CurseForge and Wago page, in English and French |
| `.pkgmeta` | Packaging rules for the BigWigs packager |

## Not affiliated with Blizzard

Nat Pagle is a Blizzard character. This addon is a fan project, not affiliated with or endorsed by Blizzard Entertainment.

Releases are built and published by the [BigWigs packager](https://github.com/BigWigsMods/packager).

## License

[MIT](LICENSE) © sys-harmony
