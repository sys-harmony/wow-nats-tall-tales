#!/usr/bin/env python3
"""Checks the tale definitions and the 9 language files of Nat's Tall Tales.

    python3 tools/check.py

Stops with an error (exit code 1) when something would break or look wrong in game;
prints warnings for things worth a look. Uses only the Python standard library.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "NatsTallTales"
LOCALES = ["enUS", "frFR", "deDE", "esES", "itIT", "ptBR", "ruRU", "koKR", "zhTW"]

errors, warnings = [], []


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


# --- Tale definitions -------------------------------------------------------
feats_src = read("Feats.lua")
categories = re.findall(r'"(\w+)"', re.search(r"ns\.Categories\s*=\s*\{(.*?)\}", feats_src, re.S).group(1))
blocks = re.findall(r'\{ id = "(\w+)".*?\},\n', feats_src, re.S)
feats = []
for match in re.finditer(r'\{ id = "(\w+)"(.*?)\},\n', feats_src, re.S):
    fid, body = match.group(1), match.group(2)
    get = lambda key: (re.search(key + r' = ("?)([\w.]+)\1', body) or [None, None, None])[2] \
        if re.search(key + r' = ', body) else None
    feats.append({
        "id": fid,
        "cat": get("cat"),
        "points": int(get("points") or 0),
        "stat": get("stat"),
        "goal": get("goal"),
        "check": "check =" in body,
        "event": "event = true" in body,
        "banner": "banner =" in body,
        "legendary": "legendary = true" in body,
        "serious": "serious = true" in body,
        "secret": "secret = true" in body,
        "icon": "icon =" in body,
    })

ids = [f["id"] for f in feats]
for fid in sorted({i for i in ids if ids.count(i) > 1}):
    errors.append(f"tale id used twice: {fid}")
for f in feats:
    where = f"tale {f['id']}"
    if f["cat"] not in categories:
        errors.append(f"{where}: unknown category {f['cat']!r} (add it to ns.Categories)")
    ways = sum([bool(f["stat"]), f["check"], f["event"]])
    if ways != 1:
        errors.append(f"{where}: needs exactly one of stat + goal, check, or event = true (has {ways})")
    if f["stat"] and not f["goal"]:
        errors.append(f"{where}: stat without goal")
    if f["points"] <= 0:
        errors.append(f"{where}: points missing or zero")
    if not f["icon"]:
        errors.append(f"{where}: no icon")
    if f["banner"]:
        errors.append(f"{where}: banner = ... is gone since 0.4.0: use legendary = true or serious = true")
    if f["legendary"] and f["serious"]:
        warnings.append(f"{where}: legendary already plays its own sound, serious = true does nothing")

# Event tales need a Trigger("ID") somewhere in the code, stat tales an Inc("stat").
# Every Lua file of the addon (translations aside).
CODE_FILES = sorted(p.name for p in ROOT.glob("*.lua"))
code = "\n".join(read(p) for p in CODE_FILES)
for f in feats:
    if f["event"] and f'Trigger("{f["id"]}")' not in code:
        errors.append(f"tale {f['id']}: event = true but no Trigger(\"{f['id']}\") in the addon")
    counted_elsewhere = re.findall(r'^\s*(\w+)\s*=\s*\{ "(?:ERR|SPELL)_', code, re.M)   # ERROR_STRINGS
    m = re.search(r'local GAME_COUNTERS = \{([^}]*)\}', code)   # read from the game's statistics (Core.lua)
    counted_elsewhere += re.findall(r'(\w+)\s*=\s*\d+', m.group(1)) if m else []
    counted_elsewhere += re.findall(r'RaiseTo\("(\w+)"', code)
    if f["stat"] and f'Inc("{f["stat"]}"' not in code and f["stat"] not in counted_elsewhere:
        warnings.append(f"tale {f['id']}: nothing in the addon counts the stat {f['stat']!r} yet")


# --- Secret values ------------------------------------------------------------
# In combat, in some fights and while the game locks chat down, these game
# functions can return a secret value. Even a plain "if x then" on a secret is a
# Lua error, and the test client cannot catch that (Lua 5.1 has no hook for a
# truth test), so the rule is checked here: store the result in a local, and
# read it first through isSecret() (or NormalizeName(), which does). From the
# game's API documentation (SecretReturns, SecretWhen..., SecretIn...).
SECRET_CALLS = ["UnitIsAFK", "UnitGUID", "UnitName", "GetUnitName", "UnitIsUnit", "UnitInRaid",
                "UnitHealth", "UnitHealthMax", "C_UnitAuras.GetPlayerAuraBySpellID"]
SAFE_READ = re.compile(r"(?:isSecret|NormalizeName)\(\s*$")
for name in CODE_FILES:
    lines = read(name).split("\n")
    for i, line in enumerate(lines):
        code_part = line.split("--")[0]
        for api in SECRET_CALLS:
            for m in re.finditer(r"(?<![\w.:])" + re.escape(api) + r"\(", code_part):
                where = f"{name}:{i + 1}: {api}"
                if SAFE_READ.search(code_part[:m.start()]):
                    continue
                target = re.match(r"\s*(?:local\s+)?([\w\s,]+?)\s*=[^=]", code_part)
                if not target:
                    errors.append(f"{where} is used directly; store it in a local and check isSecret() first")
                    continue
                for var in (v.strip() for v in target.group(1).split(",")):
                    rest = "\n".join(l.split("--")[0] for l in lines[i + 1:i + 40])
                    for use in re.finditer(r"(?<![\w.:])" + re.escape(var) + r"\b", rest):
                        after = rest[use.end():]
                        if re.match(r"\s*=[^=]", after):
                            continue   # written again, not read
                        if not SAFE_READ.search(rest[:use.start()]):
                            errors.append(f"{where}: {var} is read before isSecret({var})")
                        break


# --- Languages ----------------------------------------------------------------
def strings(src):
    ui = dict(re.findall(r'^\s*L\.(\w+)\s*=\s*"((?:[^"\\]|\\.)*)"', src, re.M))
    ui_tables = set(re.findall(r"^\s*L\.(\w+)\s*=\s*\{", src, re.M))
    tales = {}
    for name, body in re.findall(r"^\s*T\.(\w+)\s*=\s*\{(.*)\}\s*$", src, re.M):
        tales[name] = re.findall(r'"((?:[^"\\]|\\.)*)"', body)
    # More lines from Nat: ns.AddLines(T, { ID = "line", ... })
    more = {}
    for block in re.findall(r"ns\.AddLines\(T, \{(.*?)\n\}\)", src, re.S):
        for name, line in re.findall(r'^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",?\s*$', block, re.M):
            more.setdefault(name, []).append(line)
    return ui, ui_tables, tales, more


def placeholders(text):
    return sorted(re.findall(r"%[sd]", text))


en_ui, en_tables, en_tales, en_more = strings(read("Locales/enUS.lua"))
for fid in ids:
    if fid not in en_tales:
        errors.append(f"tale {fid}: no English text in Locales/enUS.lua (the fallback for every language)")
for name in en_tales:
    if name not in ids:
        warnings.append(f"Locales/enUS.lua: text for {name}, which is not a tale")
for cat in categories:
    if f"CAT_{cat}" not in en_ui:
        errors.append(f"category {cat}: no L.CAT_{cat} in Locales/enUS.lua")

used = set()
for path in CODE_FILES:
    src = read(path)
    used |= set(re.findall(r"\bL\.([A-Z][A-Z_0-9]+)", src))
    used |= set(re.findall(r'(?:label|tooltip|header) = "([A-Z_0-9]+)"', src))
# Statistics page labels: L.STAT_<NAME> for every counter in Journal.lua's STAT_GROUPS.
journal_src = read("Journal.lua")
groups = re.search(r"STAT_GROUPS\s*=\s*\{(.*?)\n\}", journal_src, re.S).group(1)
for stat in re.findall(r'"(\w+)"', groups):
    if stat.isupper():
        continue   # a category name
    used.add("STAT_" + re.sub(r"([a-z])([A-Z])", r"\1_\2", stat).upper())
for key in sorted(used - set(en_ui) - en_tables):
    errors.append(f"L.{key} is used in the code but missing from Locales/enUS.lua")

toc = read("NatsTallTales.toc")
for loc in LOCALES:
    path = f"Locales/{loc}.lua"
    if f"Locales\\{loc}.lua" not in toc:
        errors.append(f"{path} is not listed in NatsTallTales.toc")
    ui, tables, tales, more = strings(read(path))
    for name, parts in tales.items():
        if len(parts) != 3:
            errors.append(f"{path}: T.{name} needs 3 texts (name, description, Nat's line), has {len(parts)}")
    for name in more:
        if name not in ids:
            errors.append(f"{path}: ns.AddLines has a line for {name}, which is not a tale")
        elif name not in tales:
            warnings.append(f"{path}: ns.AddLines has a line for {name}, but the tale itself is not translated (the line is ignored)")
    no_second = [fid for fid in ids if fid in tales and fid not in more]
    if no_second:
        warnings.append(f"{path}: {len(no_second)} tale(s) with a single line from Nat: {', '.join(no_second)}")
    if loc == "enUS":
        continue
    missing_ui = sorted((set(en_ui) | en_tables) - set(ui) - tables)
    missing_tales = sorted(set(en_tales) - set(tales))
    if missing_ui:
        warnings.append(f"{path}: {len(missing_ui)} interface text(s) still in English: {', '.join(missing_ui)}")
    if missing_tales:
        warnings.append(f"{path}: {len(missing_tales)} tale(s) still in English: {', '.join(missing_tales)}")
    for key, text in ui.items():
        if key in en_ui and placeholders(text) != placeholders(en_ui[key]):
            errors.append(f"{path}: L.{key} must keep the same %s/%d as English ({en_ui[key]!r})")


# --- Report -------------------------------------------------------------------
secrets = sum(f["secret"] for f in feats)
points = sum(f["points"] for f in feats)
lines = sum(1 + len(en_more.get(f["id"], [])) for f in feats)
print(f"{len(feats)} tales in {len(categories)} categories, {points} points, {secrets} secret, "
      f"{lines} lines from Nat, {len(LOCALES)} languages")
for w in warnings:
    print("warning:", w)
for e in errors:
    print("ERROR:  ", e)
if errors:
    sys.exit(1)
print("All good." if not warnings else "No errors.")
