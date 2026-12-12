"""Verify setup actions against in-memory copies of Civ VI's debug databases."""
import os
import re
import sqlite3
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CACHE = (Path(sys.argv[1]) if len(sys.argv) > 1 else
         Path(os.environ["LOCALAPPDATA"]) / "Firaxis Games" / "Sid Meier's Civilization VI" / "Cache")


def snapshot(name):
    path = (CACHE / f"Debug{name}.sqlite").resolve()
    source = sqlite3.connect(path.as_uri() + "?mode=ro", uri=True)
    db = sqlite3.connect(":memory:")
    source.backup(db)
    source.close()
    return db


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


mod = ET.parse(ROOT / "UnitStack3.modinfo")
assert mod.findtext("./Properties/AffectsSavedGames") == "0", "Keep v2 save compatibility"
files = {f.text for f in mod.findall("./Files/File")}
assert all((ROOT / f).is_file() for f in files)
assert all(f.text in files for f in mod.findall(".//File"))
ui = ET.parse(ROOT / "UI/UnitStack3_Panel.xml")
ids = [e.get("ID") for e in ui.iter() if e.get("ID")]
assert len(ids) == len(set(ids))
assert set(re.findall(r"Controls\.(\w+)", read("UI/UnitStack3_Panel.lua"))) <= set(ids)
rows = ET.parse(ROOT / "Text/UnitStack3_Text.xml").findall("./LocalizedText/Replace")
refs = set(re.findall(r"LOC_US3_\w+", " ".join(read(f) for f in files
           if f.endswith((".lua", ".xml", ".sql")) and not f.startswith("Text/"))))
assert len(rows) == len(refs) * 2
for lang in ("en_US", "zh_Hans_CN"):
    assert {r.get("Tag") for r in rows if r.get("Language") == lang} == refs

config = snapshot("Configuration")
# The cache may already contain this version of the mod.
config.execute("DELETE FROM Parameters WHERE ConfigurationId IN ('US3_PRESET','US3_FORCE_STACK')")
config.execute("DELETE FROM DomainValues WHERE Domain='US3_Limits'")
config.executescript(read(mod.findtext("./FrontEndActions/UpdateDatabase/File")))
params = dict(config.execute("SELECT ConfigurationId, DefaultValue FROM Parameters "
                             "WHERE GroupId='AdvancedOptions' AND ConfigurationId GLOB 'US3_*'"))
assert params == {"US3_PRESET": 0, "US3_FORCE_STACK": 0}
values = [r[0] for r in config.execute(
    "SELECT Value FROM DomainValues WHERE Domain='US3_Limits' ORDER BY SortIndex")]
assert values == [0, 1, 2, 3, 4, 5, 10, 99]

db = snapshot("Gameplay")
criteria = {}
for rule in mod.findall("./ActionCriteria/Criteria"):
    match = rule.find("ConfigurationValueMatches")
    assert match.findtext("Group") == "Game"
    criteria[rule.get("id")] = (match.findtext("ConfigurationId"), int(match.findtext("Value")))
actions = sorted(mod.findall("./InGameActions/UpdateDatabase"),
                 key=lambda a: int(a.findtext("Properties/LoadOrder")))
baseline = dict(db.execute("SELECT UnitType, Stackable FROM Units"))
assert baseline
cases = 0
for custom in (3, 17):
    for preset in values + [None]:
        for force in (0, 1):
            options = {"US3_PRESET": preset, "US3_FORCE_STACK": force}
            db.execute("UPDATE GlobalParameters SET Value='1' WHERE Name='PLOT_UNIT_LIMIT'")
            db.executemany("UPDATE Units SET Stackable=? WHERE UnitType=?",
                           [(flag, unit) for unit, flag in baseline.items()])
            matched = 0
            for action in actions:
                if action.get("criteria"):
                    key, value = criteria[action.get("criteria")]
                    if options[key] != value:
                        continue
                    matched += 1
                path = action.findtext("File")
                db.executescript(read(path))
                if path == "Config/UnitStack3_Values.sql" and custom != 3:
                    db.execute("UPDATE GlobalParameters SET Value=? WHERE Name='PLOT_UNIT_LIMIT'",
                               (str(custom),))
            assert matched == int(bool(preset)) + force
            limit = db.execute("SELECT Value FROM GlobalParameters WHERE Name='PLOT_UNIT_LIMIT'").fetchone()
            assert int(limit[0]) == (preset or custom)
            flags = dict(db.execute("SELECT UnitType, Stackable FROM Units"))
            assert flags == (dict.fromkeys(baseline, 1) if force else baseline)
            cases += 1
print(f"PASS: manifest, UI, localization, setup and {cases} simulated rule combinations")
