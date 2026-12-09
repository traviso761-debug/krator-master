#!/usr/bin/env python3
"""
godot/tools/gold_activities.py: the gold chain's activities (settlements/xanadu/GOLD-PROPS-SCOPE.md section 1) in both
activities.json twins (core/charactermodels/data/ and godot/data/characters/), with the `xau_` hand props bound.

  python3 godot/tools/gold_activities.py           # upsert, then check the twins are identical
  python3 godot/tools/gold_activities.py --check   # nothing written: report what is missing

The keys: DRILL_ROCK (hammer and steel: the holder turns the steel, the striker swings the double jack; single-handed a
miner does both), TRAM_ORE, PAN_GOLD, ROCK_CRADLE, FEED_STAMPS, ASSAY_CUPEL, POUR_INGOT, BEAT_LEAF, DRAW_WIRE, GILD and
SEARCH_WORKER. AMALGAMATE is NOT written: the owner's answer of 2026-12-07 takes mercury out of Xanadu's gold (washing
and smelting only; gilding is leaf laid on size).

Also, under existing keys, the gold tiers' layers (MINE, HAUL, COUNT, CRAFT by_role), so every `xau_` prop is held by
some activity. Tier ids that are not yet people.json tiers (drill_holder, drill_striker, vein_splitter, fire_setter,
drift_hauler, koldlod_tallyman, koldlod_searcher, millman_sampler, tears_prospector, tears_washer, refiner_strongwall,
sealer_strongwall, mint_roller, mint_die_sinker, mint_blank_sorter, mint_pyx_keeper, goldbeater, gilder, gilder_cutter,
wire_drawer) wait in place until fits land, as the war keys' did.

Clips are data/clips.json keys in both twins; where none is right the nearest stands in and `gap` says what is wanted.

THE MERGE (as war_activities.py): every write reads the file fresh and only fills what is missing: a key absent is added
whole; a key present keeps every field it has and gets only the fields and override layers it lacks. `clips` and `prop`
are atomic. Nothing anyone else wrote is changed or dropped.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1].parent
TWINS = [ROOT / "core" / "charactermodels" / "data" / "activities.json",
         ROOT / "godot" / "data" / "characters" / "activities.json"]
CLIPS = [ROOT / "core" / "charactermodels" / "data" / "clips.json",
         ROOT / "godot" / "data" / "characters" / "clips.json"]
PROPS = ROOT / "godot" / "data" / "characters" / "godot_native_props.json"
PROPS_HTML = ROOT / "core" / "charactermodels" / "data" / "props.json"

XA = "xanadu"

GOLD = {
    "DRILL_ROCK": {
        "clips": ["quarry_wedge_maul", "hammer_anvil"],
        "prop": {"R": "xau_single_jack", "L": "xau_drill_steel_set"},
        "about": "hand drilling a shot hole: hammer and steel, one miner holding and turning the steel, one striking with "
                 "the double jack; single-handed a miner holds the steel and strikes with the single jack (Kold-Lod)",
        "gap": "the holder turning the steel a quarter between blows, crouched at the face, the pair's blows in time",
        "by_role": {
            "koldlod_miner": {"clips": ["quarry_wedge_maul"], "prop": {"R": "xau_single_jack", "L": "xau_drill_steel_set"}},
            "drill_holder": {"clips": ["ual_crouch", "kneel"], "prop": {"L": "xau_drill_steel_set"}},
            "drill_striker": {"clips": ["quarry_wedge_maul", "dig"], "prop": {"R": "xau_double_jack", "both": True}},
            "vein_splitter": {"clips": ["quarry_wedge_maul"], "prop": {"R": "xau_single_jack", "L": "xau_plug_and_feathers"}},
        },
    },
    "TRAM_ORE": {
        "clips": ["push", "ual_push"],
        "prop": None,
        "about": "pushing a loaded ore car along the adit's rails to the tally house (both hands on the car)",
        "gap": "the ore car itself is the adit's (xa_mine_head); before the rails a drift hauler drags the ore sledge",
        "by_furniture": {"ore_car": {"clips": ["push"]}},
        "by_role": {
            "koldlod_miner": {"clips": ["push", "ual_push"], "prop": None},
            "drift_hauler": {"clips": ["pull_handcart", "walk_back"], "prop": {"R": "xau_ore_hand_sledge"}},
        },
    },
    "PAN_GOLD": {
        "clips": ["cook_stir", "ual_crouch", "kneel"],
        "prop": {"L": "xau_gold_pan_iron"},
        "about": "panning: the iron pan swirled and dipped at the water's edge, the light gravel washed over the lip "
                 "(the Golden Tears on the Rift floor)",
        "gap": "crouched at water, the pan held in both hands and swirled",
        "by_role": {
            "house_golden_tears": {"prop": {"L": "xau_gold_pan_iron"}},
            "tears_escort": {"prop": {"L": "xau_gold_pan_iron"}},
            "tears_prospector": {"clips": ["kneel", "collect"], "prop": {"R": "xau_horn_spoon", "L": "xau_prospect_sample_bag"}},
            "koldlod_miner": {"prop": {"L": "xau_gold_pan_iron"}},
        },
    },
    "ROCK_CRADLE": {
        "clips": ["ual_push", "ual_water"],
        "prop": {"R": "xau_pulp_ladle"},
        "about": "rocking a cradle by its handle while ladling water over the hopper's gravel",
        "gap": "one hand rocking the cradle's handle side to side, the other pouring water from a dipper",
        "by_furniture": {"rocker_cradle": {"clips": ["ual_push", "ual_water"]}},
        "by_role": {
            "house_golden_tears": {"prop": {"R": "xau_pulp_ladle"}},
            "tears_washer": {"clips": ["collect", "ual_pickup_table"], "prop": {"L": "xau_grizzly_sieve"}},
        },
    },
    "FEED_STAMPS": {
        "clips": ["shovel_salt", "dig"],
        "prop": {"R": "xau_vanning_shovel", "both": True},
        "about": "shovelling broken ore from the bin into the stamp battery's mortar (Kold-Lod's mill camp)",
        "by_furniture": {"stamp_battery": {"clips": ["shovel_salt"]}},
        "by_role": {
            "millman_sampler": {"clips": ["ual_water", "craft_bench"], "prop": {"R": "xau_pulp_ladle"},
                                "gap": "vanning: a sample of pulp tossed in water on the shovel's blade"},
        },
    },
    "ASSAY_CUPEL": {
        "clips": ["forge_quench_tongs", "craft_bench"],
        "prop": {"R": "xau_cupel_tongs", "L": "xau_cupel"},
        "about": "setting a cupel in the muffle with the tongs, drawing it out and reading the button (Strongwall)",
        "gap": "the tongs reaching into a muffle at chest height",
        "by_furniture": {"assay_furnace": {"clips": ["forge_quench_tongs"]},
                         "assay_balance": {"clips": ["craft_bench"], "prop": {"R": "xau_cupel_tongs", "L": "xau_assay_button"}}},
        "by_role": {
            "assayer_strongwall": {"prop": {"R": "xau_cupel_tongs", "L": "xau_cupel"}},
            "refiner_strongwall": {"prop": {"R": "xau_cupel_tongs", "L": "xau_scorifier_dish"}},
        },
    },
    "POUR_INGOT": {
        "clips": ["forge_quench_tongs", "pour_high_chai"],
        "prop": {"R": "xg_crucible_tongs", "L": "xau_ingot_mould_hand"},
        "about": "pouring the melt from the crucible into the ingot mould",
        "gap": "the crucible tipped slowly over a mould on the floor",
        "by_role": {
            "assayer_strongwall": {"prop": {"R": "xg_crucible_tongs", "L": "xau_ingot_mould_hand"}},
            "guild_goldsmith": {"prop": {"R": "xau_crucible_clay", "L": "xau_ingot_mould_hand"}},
        },
    },
    "BEAT_LEAF": {
        "clips": ["hammer_anvil"],
        "prop": {"R": "xau_goldbeaters_hammer", "L": "xau_skin_packet"},
        "about": "goldbeating: the heavy hammer on the packet of skins on its stone block, the packet turned between blows",
        "gap": "the beater seated at the block, the heavy hammer swung two-handed",
        "by_furniture": {"goldbeaters_block": {"clips": ["hammer_anvil"]}},
        "by_role": {
            "guild_goldsmith": {"prop": {"R": "xau_goldbeaters_hammer", "L": "xau_skin_packet"}},
            "goldbeater": {"prop": {"R": "xau_goldbeaters_hammer", "L": "xau_skin_packet"}},
        },
    },
    "DRAW_WIRE": {
        "clips": ["crank_windlass", "craft_bench"],
        "prop": {"L": "xau_draw_plate"},
        "about": "drawing gold wire through the plate's holes, finer each pass, and winding the thread for the drawloom",
        "gap": "the wire gripped in tongs and pulled through a plate in a vice",
        "by_furniture": {"wire_draw_bench": {"clips": ["crank_windlass"]}},
        "by_role": {
            "guild_goldsmith": {"prop": {"L": "xau_draw_plate"}},
            "wire_drawer": {"prop": {"L": "xau_draw_plate"}},
            "craft_weaver_dyer": {"clips": ["sk_byssus_spindle_twist", "weave"], "prop": {"L": "xau_gold_thread_spool"}},
        },
    },
    "GILD": {
        "clips": ["plaster_paint_frieze", "craft_bench"],
        "prop": {"R": "xau_gilders_tip", "L": "xau_gilders_cushion"},
        "about": "gilding: a leaf cut on the cushion, lifted on the tip and laid on the sized surface (no mercury)",
        "gap": "the tip touched to the cheek, then laid flat on a roof finial",
        "by_role": {
            "guild_goldsmith": {"prop": {"R": "xau_gilders_tip", "L": "xau_gilders_cushion"}},
            "gilder": {"prop": {"R": "xau_gilders_tip", "L": "xau_gilders_cushion"}},
            "gilder_cutter": {"clips": ["craft_bench"], "prop": {"R": "xau_gilders_knife", "L": "xau_gilders_cushion"}},
        },
    },
    "SEARCH_WORKER": {
        "clips": ["ual_interact", "take", "ual_talk"],
        "prop": {"R": "xau_searchers_wand"},
        "about": "the searching house at the adit mouth: the searcher pats down a miner at the shift's end (high-grading)",
        "gap": "the searcher's hands run down a standing miner; the miner's answering stance, arms out",
        "by_role": {
            "koldlod_searcher": {"prop": {"R": "xau_searchers_wand"}},
            "koldlod_miner": {"clips": ["ual_arms_folded"], "prop": None},
        },
    },
}

# layers under keys that exist already (filled only where absent)
EXTRA = {
    "MINE": {
        "by_role": {
            "koldlod_miner": {"clips": ["quarry_wedge_maul", "quarry_pick_face"], "prop": {"R": "xau_single_jack", "L": "xau_moil_and_gad"}},
            "fire_setter": {"clips": ["kiln_rake_ash"], "prop": {"R": "xau_fire_setting_rake", "both": True}},
        },
    },
    "HAUL": {
        "by_role": {
            "koldlod_miner": {"clips": ["walk_bucket"], "prop": {"R": "xau_kibble_bucket", "L": "xau_tallow_lamp_clay"}},
        },
    },
    "COUNT": {
        "by_role": {
            "koldlod_tallyman": {"prop": {"L": "xau_tally_stick_bundle"}},
            "assayer_strongwall": {"prop": {"L": "xau_bullion_bar"}},
            "sealer_strongwall": {"prop": {"L": "xau_seal_matrix_strongwall"}},
            "mint_assessor": {"prop": {"L": "xau_pyx_box"}},
            "mint_pyx_keeper": {"prop": {"L": "xau_pyx_box"}},
            "mint_blank_sorter": {"prop": {"L": "xau_blank_tray"}},
        },
    },
    "CRAFT": {
        "by_role": {
            "mint_roller": {"clips": ["crank_windlass"], "prop": {"L": "xau_coin_strip"}},
            "mint_die_sinker": {"clips": ["craft_bench"], "prop": {"R": "xg_chasing_hammer", "L": "xau_coin_die_pair"}},
        },
    },
}

ATOMIC = {"clips", "prop", "alias", "enter", "exit"}


def fill(dst: dict, src: dict, path: str, added: list) -> None:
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


def prop_ids() -> set:
    ids = {r["id"] for r in json.loads(PROPS.read_text(encoding="utf-8"))["props"]}
    if PROPS_HTML.is_file():
        d = json.loads(PROPS_HTML.read_text(encoding="utf-8"))
        rows = d.get("props", d) if isinstance(d, dict) else d
        ids |= {r["id"] for r in rows if isinstance(r, dict) and "id" in r}
    return ids


def layers(e: dict):
    yield e
    for layer in ("by_people", "by_role", "by_furniture", "by_trade"):
        for o in (e.get(layer) or {}).values():
            if isinstance(o, dict):
                yield o


def used(e: dict):
    clips, props = [], []
    for o in layers(e):
        clips += o.get("clips", []) or []
        pr = o.get("prop")
        if isinstance(pr, dict):
            props += [v for k, v in pr.items() if k in ("R", "L") and isinstance(v, str)]
    return clips, props


def main() -> None:
    check = "--check" in sys.argv
    ks, ps = clip_keys(), prop_ids()
    bad_c, bad_p = [], []
    for src in (GOLD, EXTRA):
        for a, e in src.items():
            c, p = used(e)
            bad_c += [(a, x) for x in c if x not in ks]
            bad_p += [(a, x) for x in p if x not in ps]
    assert not bad_c, f"clips not in both clips.json twins: {bad_c}"
    assert not bad_p, f"props not registered: {bad_p}"
    assert "AMALGAMATE" not in GOLD
    raw = TWINS[0].read_text(encoding="utf-8")
    raw_g = TWINS[1].read_text(encoding="utf-8")
    assert raw == raw_g, "the activities.json twins differ before the upsert: python3 godot/tools/sync_core.py --check"
    doc = json.loads(raw)
    A = doc["activities"]
    added: list = []
    for key, entry in GOLD.items():
        if key not in A:
            A[key] = json.loads(json.dumps(entry))
            added.append(key)
        else:
            assert "alias" not in A[key], f"{key} is an alias"
            fill(A[key], entry, key + ".", added)
    for key, entry in EXTRA.items():
        assert key in A and "alias" not in A[key], f"{key} missing or an alias"
        fill(A[key], entry, key + ".", added)
    missing = [k for k in GOLD if k not in json.loads(raw)["activities"]]
    if check:
        print(f"gold activities: {len(GOLD)} keys; {len(missing)} missing ({', '.join(missing) or 'none'}); "
              f"{len(added)} entries and fields to add")
        if "AMALGAMATE" in json.loads(raw)["activities"]:
            print("  note: AMALGAMATE is present in the twins (the owner's answer drops it)")
        sys.exit(1 if added else 0)
    ea = not any(ord(ch) > 127 for ch in raw) or "\\u" in raw
    text = json.dumps(doc, indent=1, ensure_ascii=ea) + "\n"
    for p in TWINS:
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
    assert TWINS[0].read_text(encoding="utf-8") == TWINS[1].read_text(encoding="utf-8")
    print(f"[OK] gold activities: {len(added)} entries and fields added ({', '.join(added) if added else 'none'})")


if __name__ == "__main__":
    main()
