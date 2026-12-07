#!/usr/bin/env python3
"""
godot/tools/war_activities.py: the Rift war's activities (settlements/marches/RIFT-WAR-PROPS-SCOPE.md section 1) in both
activities.json twins (core/charactermodels/data/ and godot/data/characters/).

  python3 godot/tools/war_activities.py           # upsert, then check the twins are identical
  python3 godot/tools/war_activities.py --check   # nothing written: report what is missing

The keys: DRILL, GUARD and PATROL (they were there: their Lizardmen and Xanadu layers are added), SPAR, ARCHERY, SIGNAL
(Xanadu only: the Lizardmen coordinate in silence, LORE.md 6.20), RAID_DRIVE (driving off livestock), CHASE_RAID (the
Violet Storm's one licensed sortie: its riders go out only to chase a raid, LORE.md 6.5), FIELD_TREAT, BUTCHER_FALLEN
(the Lizardmen: the dead of both sides are butchered for hide and bone; never shown in close-up, so its clips are a
figure kneeling, gathering and carrying a sack away, and no blade is held), MEND_ARMS and SAP (tunnel digging and
countermining).

Clips are data/clips.json keys that exist in both twins; where none is right the nearest stands in and `gap` says what
is wanted. Props are ids the figures already load (data/props.json, godot_native_props.json): the war gear builders
(`lzw_`, `xw_`) bind their own props to these keys at the same time.

THE MERGE: other builders write the same keys. Every write reads the file fresh and only fills what is missing: a key
absent is added whole; a key present keeps every field it has, and gets only the fields and override layers (by_people,
by_role, by_furniture, by_trade entries) it lacks. `clips` and `prop` are atomic (a right hand from one builder is never
paired with a left hand from another). Nothing anyone else wrote is changed or dropped.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TWINS = [ROOT / "core" / "charactermodels" / "data" / "activities.json",
         ROOT / "godot" / "data" / "characters" / "activities.json"]
CLIPS = [ROOT / "core" / "charactermodels" / "data" / "clips.json",
         ROOT / "godot" / "data" / "characters" / "clips.json"]

LZ, XA = "lizardmen", "xanadu"

WAR = {
    "DRILL": {
        "by_people": {
            LZ: {"clips": ["spear_thrust", "shield_push", "guard_spear_rest"],
                 "prop": {"R": "msh_lizardman_ge_dagger_axe", "L": "msh_lizardman_tall_shield"}},
            XA: {"clips": ["spear_thrust", "guard_spear_rest", "spear_walk"], "prop": {"R": "msh_xanadu_spear"}},
        },
        "by_role": {
            "askari": {"clips": ["spear_thrust", "guard_spear_rest"], "prop": {"R": "msh_xanadu_spear", "L": "msh_xanadu_sipar"}},
        },
    },
    "GUARD": {
        "by_people": {
            LZ: {"clips": ["guard_spear_rest"], "prop": {"R": "msh_lizardman_ge_dagger_axe", "L": "msh_lizardman_tall_shield"}},
        },
    },
    "PATROL": {
        "by_people": {
            LZ: {"clips": ["spear_walk"], "prop": {"R": "msh_lizardman_spear"}},
            XA: {"clips": ["spear_walk"], "prop": {"R": "msh_xanadu_spear"}},
        },
        "by_role": {
            "monk_violet_storm": {"clips": ["bow_walk"], "prop": {"L": "ord_violet_recurve_bow"}},
        },
    },
    "SPAR": {
        "clips": ["ual_sword_a", "ual_sword_b", "block", "guard_block_1", "ual_sword_idle"],
        "prop": {"R": "sword"},
        "about": "two fighters at practice, blades or poles, in the yard",
        "gap": "a partner's own answering clip (each figure spars with the air)",
        "by_people": {
            LZ: {"prop": {"R": "msh_lizardman_jian_sword", "L": "msh_lizardman_round_shield"}},
            XA: {"prop": {"R": "msh_xanadu_shamshir", "L": "msh_xanadu_sipar"}},
        },
        "by_role": {
            "monk_violet_storm": {"clips": ["ual_sword_a", "ual_sword_b", "block"], "prop": {"R": "ord_violet_practice_sword"}},
            "warden_spar": {"clips": ["warden_spar_pair"], "prop": None},
        },
    },
    "ARCHERY": {
        "clips": ["bow_draw", "bow_shot", "bow_scan"],
        "prop": {"L": "bow"},
        "about": "shooting at the butts or on watch with a bow",
        "by_furniture": {"archery_butt": {"clips": ["bow_shot", "bow_draw"]}},
        "by_people": {
            XA: {"prop": {"L": "msh_xanadu_composite_bow"}},
            # the Lizardmen shoot the crossbow (and cast the atlatl dart): loaded kneeling, loosed in a burst
            LZ: {"clips": ["reload_kneel", "hayrant_repeating_crossbow_burst"], "prop": {"R": "msh_lizardman_crossbow"}},
        },
    },
    "SIGNAL": {
        "clips": ["zeijani_skylight_mirror_signal", "cflit_semaphore_wave"],
        "about": "signalling to a far post: heliograph mirrors, flags",
        "gap": "tilting a hand mirror to flash a relay",
        "by_people": {
            XA: {"clips": ["zeijani_skylight_mirror_signal", "wave_big"], "prop": {"R": "ord_crimson_signal_mirror_pair"}},
            # no banners, drums, horns, gongs or fires: a Lizardman told to signal stands ready and says nothing
            LZ: {"clips": ["combat_idle"], "prop": None},
        },
        "by_role": {
            "monk_violet_storm": {"clips": ["wave_big"], "prop": {"R": "ord_violet_raid_horn"},
                                  "gap": "the raid horn put to the mouth and blown (wave_big lifts it)"},
        },
    },
    "RAID_DRIVE": {
        "clips": ["walk_herd_goad", "sprint"],
        "prop": {"R": "goad"},
        "about": "a raid driving off the beasts it took (core/camp raidDrive's herd; the Lizardmen: LORE.md 6.20)",
        "gap": "a run behind the herd at the raid's pace, the goad swung",
        "by_people": {
            LZ: {"clips": ["walk_herd_goad"], "prop": {"R": "liz_gila_sledge_venom_goad"}},
        },
        "by_role": {
            "raid_drover": {"clips": ["walk_herd_goad"]},
        },
    },
    "CHASE_RAID": {
        "clips": ["camel_ride_walk", "sprint"],
        "about": "the Violet Storm's riders out after a raid: the Order makes no war and rides only to chase one (LORE.md 6.5)",
        "gap": "a horse's saddle at the gallop, a bow drawn from it (the camel's ride stands in)",
        "by_people": {
            XA: {"clips": ["camel_ride_walk"], "prop": {"R": "msh_xanadu_shamshir"}},
        },
        "by_role": {
            "monk_violet_storm": {"clips": ["camel_ride_walk"], "prop": {"R": "ord_violet_dao", "L": "ord_violet_recurve_bow"}},
        },
    },
    "FIELD_TREAT": {
        "clips": ["kneel", "ual_repair"],
        "prop": {"R": "ord_lily_bandage_roll"},
        "about": "a wound bound on the field, kneeling by the hurt",
        "gap": "binding a wound over a lying man (kneel and repair stand in)",
        "by_role": {
            "monk_white_lily": {"prop": {"R": "ord_lily_bandage_roll", "L": "ord_lily_herb_satchel"}},
            "tender_field_carrier": {"clips": ["walk_carry", "kneel"], "prop": None},
        },
        "by_people": {
            LZ: {"clips": ["kneel", "walk_carry"], "prop": None},
        },
    },
    "BUTCHER_FALLEN": {
        "clips": ["kneel", "pick_up", "walk_carry"],
        "prop": {"R": "sack"},
        "about": "the Lizardmen's dead of both sides taken for hide and bone (LORE.md 6.20). NEVER in close-up: off to the "
                 "side, by implication: a figure kneels and gathers, back turned, and carries a sack away; no blade is held "
                 "and nothing is cut on screen. A host places it out of the camera's near field (offstage)",
        "offstage": True,
        "by_people": {
            LZ: {"clips": ["kneel", "pick_up", "walk_carry"], "prop": {"R": "sack"}},
        },
    },
    "MEND_ARMS": {
        "clips": ["craft_bench", "ual_repair", "hammer_anvil"],
        "prop": {"R": "hammer"},
        "about": "arms and armour mended: a blade ground, a lace re-strung, a plate hammered out",
        "by_furniture": {"anvil": {"clips": ["hammer_anvil"]}, "workbench": {"clips": ["craft_bench", "ual_repair"]}},
    },
    "SAP": {
        "clips": ["dig", "quarry_pick_face", "shovel_salt"],
        "prop": {"R": "pickaxe"},
        "about": "a tunnel dug under a wall, or a countermine dug to meet it (the tunnel wars, LORE.md 6.20)",
        "gap": "digging crouched in a low gallery",
        "by_role": {
            "tunnel_sapper": {"clips": ["quarry_pick_face", "dig"]},
        },
    },
}

ATOMIC = {"clips", "prop", "alias", "enter", "exit"}


def fill(dst: dict, src: dict, path: str, added: list) -> None:
    """add what dst lacks from src: atomic fields whole, dicts (override layers) recursively"""
    for k, v in src.items():
        if k not in dst:
            dst[k] = json.loads(json.dumps(v))
            added.append(path + k)
        elif k not in ATOMIC and isinstance(v, dict) and isinstance(dst[k], dict):
            fill(dst[k], v, path + k + ".", added)


def clip_keys() -> set:
    out = None
    for p in CLIPS:
        ks = {c["key"] for c in json.loads(p.read_text(encoding="utf-8"))["clips"]}
        out = ks if out is None else out & ks
    return out


def used_clips(e: dict) -> list:
    out = list(e.get("clips", []))
    for layer in ("by_people", "by_role", "by_furniture", "by_trade"):
        for o in (e.get(layer) or {}).values():
            if isinstance(o, str):
                out.append(o)
            elif isinstance(o, dict):
                out += o.get("clips", [])
    return out


def dump_like(path: Path, data, raw: str) -> None:
    ea = not any(ord(ch) > 127 for ch in raw) or "\\u" in raw
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, indent=1, ensure_ascii=ea) + "\n")


def main() -> None:
    check = "--check" in sys.argv
    ks = clip_keys()
    bad = [(a, c) for a, e in WAR.items() for c in used_clips(e) if c not in ks]
    assert not bad, f"clips not in both clips.json twins: {bad}"
    raw = TWINS[0].read_text(encoding="utf-8")
    raw_g = TWINS[1].read_text(encoding="utf-8")
    assert raw == raw_g, "the activities.json twins differ before the upsert: python3 godot/tools/sync_core.py --check"
    doc = json.loads(raw)
    A = doc["activities"]
    added: list = []
    for key, entry in WAR.items():
        if key not in A:
            A[key] = json.loads(json.dumps(entry))
            added.append(key)
        else:
            assert "alias" not in A[key], f"{key} is an alias"
            fill(A[key], entry, key + ".", added)
    missing = [k for k in WAR if k not in json.loads(raw)["activities"]]
    if check:
        print(f"war activities: {len(WAR)} keys; {len(missing)} missing ({', '.join(missing)}); {len(added)} fields to add")
        return
    for p in TWINS:
        dump_like(p, doc, raw)
    assert TWINS[0].read_text(encoding="utf-8") == TWINS[1].read_text(encoding="utf-8")
    print(f"[OK] war activities: {len(added)} entries and fields added ({', '.join(added) if added else 'none'})")


if __name__ == "__main__":
    main()
