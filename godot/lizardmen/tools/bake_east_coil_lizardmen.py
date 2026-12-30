#!/usr/bin/env python3
"""Pure [G data] baker for Greater Xanadu's Eastern Coil Lizardman Towns (`settlement:tuatara` & `settlement:komodo`)
mounted directly on `res://xanadu_open.tscn --drawn`:
  - Tuatara (`szv27b2reu`, px [818, 1554], drawn [-241481.3, -59726.0], pop. 3,000): Volcanic Savanna Copper-Diggings,
    Dry-Season Sunken Brick Cisterns, Savanna Grain/Pod Farms & Marches War-Muster Seat (`settlements/tuatara/src/81-tu-spec.js`).
  - Komodo (`spnqhezhiw`, px [865, 1617], drawn [-235330.3, -53304.3], pop. 3,000): Hypertropic Bluff over the Northern
    Eastern Terminal Sea, Shore Fishing Weirs, Paddled Reed-Barge Fleet & Kruk Warra Tin Placer Sluices (`settlements/komodo/src/81-km-spec.js`).
  - Enforces paired positive & negative checks on 75/105-deg rhombic spiral angles, geometric winding depth growth,
    inward caste portals + single deliberate `flaw_band`, zero lot overlaps, and strict Lizardman autarky taboos.
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
import bake_wr_g1_lizardmen as base_baker  # noqa: E402

OUT_DIR = os.path.join(REPO, "godot", "data", "lizardmen")
OUT_JSON = os.path.join(OUT_DIR, "east_coil_towns.json")

EAST_COIL_SPECS = [
    {
        "key": "tuatara",
        "id": "szv27b2reu",
        "pin_key": "settlement:tuatara",
        "drawn_sphere": [-241481.3, -59726.0],
        "name": "Tuatara",
        "subtitle": "Eastern Coil Volcanic Savanna, Copper Diggings & Marches Muster (-1,704 m · 1.98 atm)",
        "pin_px": [818.0, 1554.0],
        "reliquary_px": [790.0, 1578.0],
        "seat_y": 124.5,
        "water_y": -9999.0,
        "shore_z": 9999.0,
        "north_sea": False,
        "pressure": 1.98,
        "pop": 3000,
        "seed": 8301,
        "axis_deg": 15.0,
        "windings": 4,
        "court_r": 46.0,
        "depth0": 34.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("gl-tank", 0, 0, 0.52),
            ("lz-seer", 0, 1, 0.45),
            ("lz-medicine", 0, 2, 0.38),
            ("lz-obelisk", 0, 3, 0.55),
            ("lz-tower", 1, 0, 0.28),
            ("lz-hall-bronze", 1, 1, 0.50),
            ("lz-hall-reed", 1, 2, 0.50),
            ("lz-hall-bone", 1, 3, 0.50),
            ("lz-warehouse", 2, 0, 0.45),
            ("lz-bakehouse", 2, 1, 0.42),
            ("lz-fermentery", 2, 2, 0.62),
            ("lz-granary", 2, 3, 0.52),
            ("lz-granary", 3, 0, 0.35),
            ("lz-granary", 3, 1, 0.65),
            ("lz-barracks", 3, 2, 0.40),
            ("lz-barracks", 3, 3, 0.65),
        ],
        "pools": [
            ["lz-warren", "lz-lodge"],
            ["lz-warren", "lz-makers", "lz-tower"],
            ["lz-makers", "lz-longhouse", "lz-warren"],
            ["lz-longhouse", "lz-lodge", "lz-warren"],
        ],
        "outworks": [
            # Dry-season sunken brick cistern ring (`81-tu-spec.js`)
            {"key": "lz-cistern", "x": 165.0, "z": -238.0, "ry": 0.0, "role": "cistern"},
            {"key": "lz-cistern", "x": 248.0, "z": 42.0, "ry": 0.0, "role": "cistern"},
            {"key": "lz-cistern", "x": -18.0, "z": 258.0, "ry": 0.0, "role": "cistern"},
            {"key": "lz-cistern", "x": -246.0, "z": 58.0, "ry": 0.0, "role": "cistern"},
            # Copper & sulfur diggings (`tuatara.diggings`) + basalt quarry + East Coil wayhalt
            {"key": "lz-mine", "x": -236.0, "z": -168.0, "ry": 0.85, "role": "copper_diggings"},
            {"key": "lz-mine", "x": -274.0, "z": -118.0, "ry": 1.05, "role": "copper_diggings"},
            {"key": "lz-mine", "x": -212.0, "z": -224.0, "ry": 0.68, "role": "copper_diggings"},
            {"key": "lz-quarry", "x": -278.0, "z": -42.0, "ry": 1.35, "role": "basalt_quarry"},
            {"key": "lz-wayhalt", "x": -224.0, "z": 184.0, "ry": 0.72, "role": "coil_halt"},
            # Southern volcanic savanna farms, windmill & pod/fruit groves
            {"key": "lz-farm", "x": -112.0, "z": 248.0, "ry": 0.0, "role": "savanna_farm"},
            {"key": "lz-farm", "x": 96.0, "z": 252.0, "ry": 0.0, "role": "savanna_farm"},
            {"key": "lz-windmill", "x": 42.0, "z": 266.0, "ry": 0.15, "role": "savanna_mill"},
            {"key": "lz-orchard", "x": -168.0, "z": 236.0, "ry": -0.20, "role": "pod_grove"},
            {"key": "lz-orchard", "x": 166.0, "z": 234.0, "ry": 0.22, "role": "pod_grove"},
            # North-mouth war muster camp facing Xanadu's Marches (`81-tu-spec.js`)
            {"key": "lz-muster", "x": 226.0, "z": -196.0, "ry": 3.1416, "role": "raid_muster"},
            {"key": "lc-seer", "x": 258.0, "z": -214.0, "ry": 2.95, "role": "war_camp"},
            {"key": "lc-hide", "x": 198.0, "z": -222.0, "ry": 3.14, "role": "war_camp"},
            {"key": "lc-shield", "x": 236.0, "z": -232.0, "ry": 3.05, "role": "war_camp"},
            {"key": "lz-waystone", "x": 122.0, "z": -248.0, "ry": 3.10, "role": "waystone"},
        ],
        "megalith": {
            "id": "mg_tuatara_ley",
            "sil": "helical_flute",
            "glow": "amber",
            "ley": "LEY-EAST",
            "x": -186.0,
            "z": 156.0,
            "yaw_deg": 229.4,
            "scale": 0.80,
            "design_seed": 8181554,
        },
        "ferry": None,
    },
    {
        "key": "komodo",
        "id": "spnqhezhiw",
        "pin_key": "settlement:komodo",
        "drawn_sphere": [-235330.3, -53304.3],
        "name": "Komodo",
        "subtitle": "Eastern Terminal Sea Shore Weirs, Reed-Barges & Kruk Warra Tin Placers (-2,452 m · 2.18 atm)",
        "pin_px": [865.0, 1617.0],
        "reliquary_px": [790.0, 1578.0],
        "seat_y": 48.8,
        "water_y": 22.8,
        "shore_z": -265.0,
        "north_sea": True,
        "pressure": 2.18,
        "pop": 3000,
        "seed": 8401,
        "axis_deg": 15.0,
        "windings": 4,
        "court_r": 44.0,
        "depth0": 32.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("gl-tank", 0, 0, 0.52),
            ("lz-seer", 0, 1, 0.45),
            ("lz-medicine", 0, 2, 0.38),
            ("lz-obelisk", 0, 3, 0.55),
            ("lz-tower", 1, 0, 0.26),
            ("lz-hall-bronze", 1, 1, 0.50),
            ("lz-hall-reed", 1, 2, 0.50),
            ("lz-hall-bone", 1, 3, 0.50),
            ("lz-warehouse", 2, 0, 0.45),
            ("lz-bakehouse", 2, 1, 0.40),
            ("lz-fermentery", 2, 2, 0.65),
            ("lz-granary", 2, 3, 0.52),
            ("lz-granary", 3, 0, 0.35),
            ("lz-granary", 3, 2, 0.55),
            ("lz-barracks", 3, 1, 0.40),
            ("lz-barracks", 3, 3, 0.65),
        ],
        "pools": [
            ["lz-warren", "lz-lodge"],
            ["lz-warren", "lz-makers", "lz-tower"],
            ["lz-makers", "lz-longhouse", "lz-warren"],
            ["lz-longhouse", "lz-lodge", "lz-warren"],
        ],
        "outworks": [
            # Northern Eastern Terminal Sea shore fishing weirs & drying racks (`81-km-spec.js`)
            {"key": "lz-weir", "x": -118.0, "z": -248.0, "ry": 3.1416, "role": "shore_weir"},
            {"key": "lz-weir", "x": 4.0, "z": -252.0, "ry": 3.1416, "role": "shore_weir"},
            {"key": "lz-weir", "x": 124.0, "z": -248.0, "ry": 3.1416, "role": "shore_weir"},
            {"key": "lz-skimmer", "x": -58.0, "z": -254.0, "ry": 2.95, "role": "sea_landing"},
            {"key": "lz-skimmer", "x": 66.0, "z": -254.0, "ry": -2.95, "role": "sea_landing"},
            # Kruk Warra eastern cassiterite tin & gold placer sluices (`komodo.placers`)
            {"key": "lz-placer", "x": 244.0, "z": -128.0, "ry": -1.5708, "role": "tin_sluice"},
            {"key": "lz-placer", "x": 256.0, "z": -68.0, "ry": -1.5708, "role": "tin_sluice"},
            {"key": "lz-placer", "x": 248.0, "z": -8.0, "ry": -1.5708, "role": "tin_sluice"},
            # Hypertropic shore-bench bamboo-rice/taro farms, pod groves, quarry & South-Shore Coil wayhalt
            {"key": "lz-farm", "x": 224.0, "z": 96.0, "ry": 0.15, "role": "monsoon_farm"},
            {"key": "lz-farm", "x": 168.0, "z": 196.0, "ry": -0.15, "role": "monsoon_farm"},
            {"key": "lz-orchard", "x": 236.0, "z": 154.0, "ry": 0.18, "role": "pod_grove"},
            {"key": "lz-orchard", "x": -186.0, "z": 198.0, "ry": -0.22, "role": "pod_grove"},
            {"key": "lz-quarry", "x": -244.0, "z": -132.0, "ry": 0.72, "role": "bluff_quarry"},
            {"key": "lz-wayhalt", "x": -232.0, "z": 84.0, "ry": 1.5708, "role": "coil_halt"},
            # Frontier muster & Golden Tears watch camp
            {"key": "lz-muster", "x": 192.0, "z": -192.0, "ry": 3.1416, "role": "raid_muster"},
            {"key": "lc-seer", "x": 222.0, "z": -208.0, "ry": 2.90, "role": "war_camp"},
            {"key": "lc-hide", "x": 164.0, "z": -212.0, "ry": 3.10, "role": "war_camp"},
            {"key": "lc-shield", "x": 194.0, "z": -224.0, "ry": 3.00, "role": "war_camp"},
            {"key": "lz-waystone", "x": 148.0, "z": -236.0, "ry": 3.10, "role": "waystone"},
        ],
        "megalith": {
            "id": "mg_komodo_strand",
            "sil": "helical_flute",
            "glow": "amber",
            "ley": "LEY-EAST",
            "x": -196.0,
            "z": -176.0,
            "yaw_deg": 297.5,
            "scale": 0.82,
            "design_seed": 8651617,
        },
        "ferry": {
            "id": "komodo_eastern_sea_ferry",
            "route": "eastern_terminal_sea",
            "hull_id": "lizardman_cargo_ferry",
            "fisher_id": "lizardman_fishing_boat",
            "canoe_id": "lizardman_canoe",
            "initial_cargo": {"tin": 18, "salted_fish": 24, "mats": 14, "bronze": 10, "water": 8},
            "waypoints": [
                [-145.0, -305.0], [15.0, -322.0], [175.0, -358.0],
                [45.0, -418.0], [-135.0, -382.0],
            ],
        },
    },
]


def run_east_checks(doc: dict) -> list[str]:
    fails: list[str] = []

    def chk(name: str, ok_pos: bool, ok_neg: bool):
        status = "PASS" if (ok_pos and not ok_neg) else "FAIL"
        neg_str = "fails as it should" if not ok_neg else "PASSED: check is blind!"
        print(f"{status} {name} (negative {neg_str})")
        if not ok_pos or ok_neg:
            fails.append(name)

    towns = doc["towns"]

    def c_angles(ts):
        for t in ts:
            for ang in t["corner_angles_deg"]:
                if not (abs(ang - 75.0) < 0.35 or abs(ang - 105.0) < 0.35):
                    return False
            ds = t["winding_depths_m"]
            for i in range(1, len(ds)):
                if ds[i] <= ds[i - 1] * 1.15:
                    return False
        return True

    neg_a = copy.deepcopy(towns)
    neg_a[0]["corner_angles_deg"][0] = 90.0
    chk("Tuatara & Komodo 75/105-deg rhombic spirals & geometric winding growth", c_angles(towns), c_angles(neg_a))

    def c_inward(ts):
        for t in ts:
            flaws = 0
            cnt = 0
            for L in t["lots"]:
                if not L.get("spiral_lot"):
                    continue
                cnt += 1
                fx, fz = math.sin(L["ry"]), math.cos(L["ry"])
                dlen = max(1e-6, math.hypot(-L["x"], -L["z"]))
                dot = (fx * (-L["x"]) + fz * (-L["z"])) / dlen
                if L.get("flaw_band"):
                    flaws += 1
                    if dot > -0.85:
                        return False
                elif dot < 0.85:
                    return False
            if cnt < 20 or flaws != 1:
                return False
        return True

    neg_f = copy.deepcopy(towns)
    for L in neg_f[0]["lots"]:
        L["flaw_band"] = False
    chk("inward caste doorways + 1 deliberate flaw_band per spiral", c_inward(towns), c_inward(neg_f))

    def c_overlap_and_roles(ts):
        by_k = {t["key"]: t for t in ts}
        if set(by_k.keys()) != {"tuatara", "komodo"}:
            return False
        tu_keys = {L["key"] for L in by_k["tuatara"]["lots"]}
        km_keys = {L["key"] for L in by_k["komodo"]["lots"]}
        if not {"lz-nest", "lz-mine", "lz-cistern", "lz-farm", "lz-hall-bronze", "lz-muster"}.issubset(tu_keys):
            return False
        if not {"lz-nest", "lz-weir", "lz-placer", "lz-skimmer", "lz-hall-bronze", "lz-muster"}.issubset(km_keys):
            return False
        for t in ts:
            ls = t["lots"]
            for i in range(len(ls)):
                ri = math.hypot(ls[i]["w"], ls[i]["d"]) * 0.36
                for j in range(i + 1, len(ls)):
                    rj = math.hypot(ls[j]["w"], ls[j]["d"]) * 0.36
                    if math.hypot(ls[i]["x"] - ls[j]["x"], ls[i]["z"] - ls[j]["z"]) < (ri + rj) * 0.78:
                        return False
        return True

    neg_o = copy.deepcopy(towns)
    neg_o[0]["lots"][1]["x"] = neg_o[0]["lots"][0]["x"]
    neg_o[0]["lots"][1]["z"] = neg_o[0]["lots"][0]["z"]
    chk("zero footprint overlaps & comparative-advantage works in Tuatara and Komodo", c_overlap_and_roles(towns), c_overlap_and_roles(neg_o))
    return fails


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    manifest = json.load(open(os.path.join(REPO, "kits", "kits-manifest.json"), encoding="utf-8"))
    lzm_pieces = manifest["kits"]["lizardmen"]["pieces"]

    towns = []
    for sp in EAST_COIL_SPECS:
        rec = base_baker.build_town_record(sp, lzm_pieces)
        rec["pin_key"] = sp["pin_key"]
        rec["drawn_sphere"] = sp["drawn_sphere"]
        towns.append(rec)

    doc = {
        "format": "krator-lizardman-east-coil-towns",
        "version": 1,
        "scale_model": "5.1e45",
        "count": len(towns),
        "towns": towns,
    }
    fails = run_east_checks(doc)
    if fails:
        print("FAILED:", ", ".join(fails))
        return 1
    if not args.check:
        os.makedirs(OUT_DIR, exist_ok=True)
        with open(OUT_JSON, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(doc, fh, ensure_ascii=False, indent=2, allow_nan=False)
            fh.write("\n")
        print(f"wrote {OUT_JSON}: {len(towns)} towns, {[ (t['key'], t['lot_count']) for t in towns ]}")
    print("ALL EAST COIL LIZARDMAN CHECKS PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
