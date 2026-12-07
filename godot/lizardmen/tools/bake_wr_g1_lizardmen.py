#!/usr/bin/env python3
"""Pure [G data] layout & KCAVERN baker for Wave WR-G1 Lizardman settlements (`01-LIZARDMAN-SETTLEMENTS-GODOT.md`):
  1. Bakes deterministic `75°/105°` rhombic squared-spiral layouts (`82-lzv-site.js` geometry) into
     `godot/data/lizardmen/wr_g1_towns.json` for `gila`, `skink`, `iguana` (incl. 27-hall Great Granary
     spiral & Muckle Weyt Beck tin placers), `caiman` (`mg_caiman_reliquary` LEY-5 surge bastion), and `draco`.
  2. Bakes Surface-Nets `tubes_cavern.json` + `tubes_cavern.bin` via `core/terrain/39-core-cavern.js` (`KCAVERN`)
     for `The Tubes` (`sa8xk6pimb`, `tube_rift_08` bottle hall under natural collapse skylight + NE caste arm +
     7 fungus side-tubes + SW ruined Station #8 subway bore).
  3. Runs paired positive & negative checks (`--check`) enforcing `75°/105°` corner angles, geometric winding
     depth growth, inward caste doorways + exactly 1 `flaw_band` per spiral, zero lot overlaps, and Lizardman
     autarky/material taboos (`0` commercial roads, `0` shops/coins, `0` banners, `0` ferrous outside plunder).
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT_DIR = os.path.join(REPO, "godot", "data", "lizardmen")
TOWNS_OUT = os.path.join(OUT_DIR, "wr_g1_towns.json")
CAVERN_JSON = os.path.join(OUT_DIR, "tubes_cavern.json")
CAVERN_BIN = os.path.join(OUT_DIR, "tubes_cavern.bin")

SIN75 = math.sin(math.radians(75.0))


def find_node() -> str:
    for cand in (shutil.which("node"), r"C:\Program Files\nodejs\node.exe"):
        if cand and os.path.isfile(cand):
            return cand
    raise RuntimeError("node executable not found")


class KRand32:
    """Deterministic xorshift/LCG stream seeded per settlement."""
    def __init__(self, seed: int):
        self.s = (seed & 0xFFFFFFFF) or 0x13579BDF

    def u32(self) -> int:
        x = self.s
        x ^= (x << 13) & 0xFFFFFFFF
        x ^= (x >> 17) & 0xFFFFFFFF
        x ^= (x << 5) & 0xFFFFFFFF
        self.s = x & 0xFFFFFFFF
        return self.s

    def unit(self) -> float:
        return (self.u32() & 0xFFFFFF) / float(0x1000000)

    def pick(self, seq):
        return seq[self.u32() % len(seq)]


TOWN_SPECS = [
    {
        "key": "gila",
        "id": "sze26pgivd",
        "name": "Gila",
        "subtitle": "West Coil Evaporite & Lakecake Skimmer Town (-1,614 m · 1.96 atm)",
        "pin_px": [653.0, 1485.0],
        "reliquary_px": [652.2, 1486.2],
        "seat_y": -1614.0,
        "water_y": -1723.0,
        "shore_z": 285.0,
        "pressure": 1.96,
        "pop": 3000,
        "seed": 7801,
        "axis_deg": 18.0,
        "windings": 4,
        "court_r": 46.0,
        "depth0": 34.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("gl-tank", 0, 0, 0.45),
            ("lz-hall-bronze", 0, 1, 0.50),
            ("lz-hall-reed", 0, 2, 0.50),
            ("lz-medicine", 0, 3, 0.50),
            ("gl-saltstore", 1, 0, 0.35),
            ("gl-saltstore", 1, 2, 0.65),
            ("lz-bakehouse", 1, 1, 0.50),
            ("lz-warehouse", 1, 3, 0.50),
        ],
        "pools": [
            ["lz-makers", "lz-lodge", "lz-hall-bone"],
            ["lz-makers", "lz-warren", "lz-longhouse"],
            ["lz-warren", "lz-longhouse", "lz-makers"],
            ["lz-warren", "lz-barracks", "lz-lodge"],
        ],
        "outworks": [
            {"key": "gl-pans", "x": -115.0, "z": 238.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": -62.0, "z": 244.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": -8.0, "z": 246.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": 46.0, "z": 242.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-saltstore", "x": 92.0, "z": 224.0, "ry": math.pi, "role": "salt_store"},
            {"key": "lz-skimmer", "x": -142.0, "z": 276.0, "ry": 0.25, "role": "skimmer"},
            {"key": "lz-reliquary", "x": -168.0, "z": 232.0, "ry": 0.55, "role": "reliquary_sink"},
            {"key": "lz-wayhalt", "x": 238.0, "z": -64.0, "ry": -1.57, "role": "coil_halt"},
            {"key": "lz-lookout", "x": -224.0, "z": -140.0, "ry": 0.78, "role": "lookout"},
        ],
        "megalith": {
            "id": "mg_gila_spit",
            "sil": "helical_flute",
            "glow": "amber",
            "ley": "LEY-5",
            "x": -192.0,
            "z": 248.0,
            "yaw_deg": 214.0,
            "scale": 0.85,
            "design_seed": 78055,
        },
        "ferry": {
            "id": "narrows_ne_ferry",
            "route": "narrows_ferry",
            "hull_id": "lizardman_cargo_ferry",
            "fisher_id": "lizardman_fishing_boat",
            "canoe_id": "lizardman_canoe",
            "initial_cargo": {"lakecake": 18, "evaporites": 20, "salt": 16, "relics": 4, "water": 8},
            "waypoints": [
                [120.0, 318.0], [260.0, 368.0], [310.0, 445.0],
                [140.0, 472.0], [-40.0, 448.0], [-65.0, 342.0],
            ],
        },
    },
    {
        "key": "skink",
        "id": "lz.skink",
        "name": "Skink",
        "subtitle": "Peak Halite:254 Salt-Works & West Coil Depot (-1,650 m · 1.97 atm)",
        "pin_px": [691.0, 1521.0],
        "reliquary_px": [652.2, 1486.2],
        "seat_y": -1650.0,
        "water_y": -1658.5,
        "shore_z": 265.0,
        "pressure": 1.97,
        "pop": 1500,
        "seed": 8401,
        "axis_deg": -24.0,
        "windings": 3,
        "court_r": 42.0,
        "depth0": 33.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("gl-saltstore", 0, 0, 0.45),
            ("lz-hall-bronze", 0, 1, 0.50),
            ("gl-tank", 0, 2, 0.50),
            ("lz-warehouse", 0, 3, 0.50),
            ("gl-saltstore", 1, 1, 0.45),
            ("gl-saltstore", 1, 3, 0.55),
        ],
        "pools": [
            ["lz-makers", "lz-lodge"],
            ["lz-makers", "lz-warren", "lz-longhouse"],
            ["lz-warren", "lz-longhouse", "lz-barracks"],
        ],
        "outworks": [
            {"key": "gl-pans", "x": -128.0, "z": 212.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": -74.0, "z": 218.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": -20.0, "z": 220.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": 34.0, "z": 218.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-pans", "x": 88.0, "z": 212.0, "ry": 0.0, "role": "salt_pan"},
            {"key": "gl-saltstore", "x": 136.0, "z": 196.0, "ry": math.pi, "role": "salt_store"},
            {"key": "lz-mine", "x": -215.0, "z": -95.0, "ry": 0.85, "role": "halite_adit"},
            {"key": "lz-mine", "x": -192.0, "z": -148.0, "ry": 0.65, "role": "halite_adit"},
            {"key": "lz-wayhalt", "x": 208.0, "z": -42.0, "ry": -1.57, "role": "coil_halt"},
        ],
        "megalith": None,
        "ferry": {
            "id": "skink_halite_ferry",
            "route": "skink_soda_lake",
            "hull_id": "lizardman_cargo_ferry",
            "fisher_id": "lizardman_fishing_boat",
            "canoe_id": "lizardman_canoe",
            "initial_cargo": {"salt": 32, "evaporites": 18, "grain": 12, "water": 10},
            "waypoints": [
                [-95.0, 298.0], [55.0, 316.0], [155.0, 368.0],
                [35.0, 412.0], [-115.0, 376.0],
            ],
        },
    },
    {
        "key": "iguana",
        "id": "lz.iguana",
        "name": "Iguana",
        "subtitle": "Cube-Plateau Tropical Granary & Tin Sluices (-373 m · 1.68 atm)",
        "pin_px": [713.0, 1569.0],
        "reliquary_px": [790.0, 1578.0],
        "seat_y": -373.0,
        "water_y": -379.2,
        "shore_z": 9999.0,
        "beck_channel": True,
        "pressure": 1.68,
        "pop": 3000,
        "seed": 8501,
        "axis_deg": 105.0,
        "windings": 4,
        "court_r": 48.0,
        "depth0": 35.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("lz-granary", 0, 0, 0.45),
            ("lz-bakehouse", 0, 1, 0.50),
            ("lz-fermentery", 0, 2, 0.50),
            ("lz-hall-bronze", 0, 3, 0.50),
            ("lz-warehouse", 1, 0, 0.45),
            ("lz-hall-reed", 1, 2, 0.55),
        ],
        "pools": [
            ["lz-warren", "lz-longhouse", "lz-lodge"],
            ["lz-warren", "lz-longhouse", "lz-makers"],
            ["lz-warren", "lz-longhouse", "lz-farm"],
            ["lz-warren", "lz-barracks", "lz-makers"],
        ],
        "great_granary_origin": [-425.0, 0.0],
        "outworks": [
            {"key": "lz-placer", "x": -295.0, "z": -268.0, "ry": 2.356, "role": "tin_sluice"},
            {"key": "lz-placer", "x": -342.0, "z": -308.0, "ry": 2.356, "role": "tin_sluice"},
            {"key": "lz-placer", "x": -389.0, "z": -348.0, "ry": 2.356, "role": "tin_sluice"},
            {"key": "lz-lookout", "x": 285.0, "z": -52.0, "ry": 1.57, "role": "pile_watch"},
            {"key": "lz-lookout", "x": 325.0, "z": 36.0, "ry": 1.57, "role": "pile_watch"},
            {"key": "lz-lookout", "x": 362.0, "z": -14.0, "ry": 1.57, "role": "pile_watch"},
            {"key": "lz-orchard", "x": -238.0, "z": 215.0, "ry": 0.15, "role": "orchard"},
            {"key": "lz-orchard", "x": -162.0, "z": 248.0, "ry": -0.15, "role": "orchard"},
            {"key": "lz-waystone", "x": -268.0, "z": 18.0, "ry": -1.57, "role": "waystone"},
        ],
        "megalith": None,
        "ferry": None,
    },
    {
        "key": "caiman",
        "id": "lz.caiman",
        "name": "Caiman",
        "subtitle": "Western Sea-Head Bastion & Third Reliquary (-2,311 m · 2.13 atm · LEY-5)",
        "pin_px": [506.0, 1431.0],
        "reliquary_px": [468.0, 1392.0],
        "seat_y": -2311.0,
        "water_y": -2319.5,
        "shore_z": 245.0,
        "pressure": 2.13,
        "pop": 450,
        "seed": 8651,
        "axis_deg": -38.0,
        "windings": 2,
        "court_r": 38.0,
        "depth0": 32.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("lz-seer", 0, 0, 0.45),
            ("lz-barracks", 0, 1, 0.50),
            ("lz-hall-bone", 0, 2, 0.50),
            ("lz-muster", 0, 3, 0.50),
        ],
        "pools": [
            ["lz-seer", "lz-barracks", "lz-lodge"],
            ["lz-barracks", "lz-warren", "lc-shield"],
        ],
        "outworks": [
            {"key": "lz-warehouse", "id": "caiman.plunder", "x": 148.0, "z": -88.0, "ry": -2.1, "role": "plunder", "plunder_store": True},
            {"key": "lz-reliquary", "x": -142.0, "z": -124.0, "ry": 0.78, "role": "third_reliquary"},
            {"key": "lz-muster", "x": -64.0, "z": -168.0, "ry": 3.14, "role": "surge_muster"},
            {"key": "lc-hide", "x": -96.0, "z": -186.0, "ry": 2.8, "role": "war_camp"},
            {"key": "lc-shield", "x": -34.0, "z": -188.0, "ry": 3.0, "role": "war_camp"},
            {"key": "lz-lookout", "x": -185.0, "z": -175.0, "ry": -0.78, "role": "chimes_watch"},
        ],
        "megalith": {
            "id": "mg_caiman_reliquary",
            "sil": "labyrinth_cubes",
            "glow": "amber",
            "ley": "LEY-5",
            "x": -165.0,
            "z": -142.0,
            "yaw_deg": -45.7,
            "scale": 1.15,
            "design_seed": 5061431,
            "chimes_surge_sensor": True,
        },
        "ferry": {
            "id": "caiman_patrol_barge",
            "route": "western_sea_head",
            "hull_id": "lizardman_cargo_ferry",
            "fisher_id": "lizardman_fishing_boat",
            "canoe_id": "lizardman_canoe",
            "initial_cargo": {"relics": 6, "bronze_ware": 14, "meat_hide": 12, "bone": 14, "water": 8},
            "waypoints": [
                [-95.0, 278.0], [55.0, 295.0], [165.0, 340.0],
                [60.0, 395.0], [-110.0, 368.0],
            ],
        },
    },
    {
        "key": "draco",
        "id": "lz.draco",
        "name": "Draco",
        "subtitle": "South-Shore Muster Warren below Warden High-Eave (-1,840 m · 2.01 atm)",
        "pin_px": [584.0, 1523.0],
        "reliquary_px": [652.2, 1486.2],
        "seat_y": -1840.0,
        "water_y": -1848.5,
        "shore_z": -235.0,
        "north_sea": True,
        "pressure": 2.01,
        "pop": 400,
        "seed": 8677,
        "axis_deg": 12.0,
        "windings": 2,
        "court_r": 36.0,
        "depth0": 31.0,
        "ratio": 1.25,
        "street_w": 7.0,
        "specials": [
            ("lz-barracks", 0, 0, 0.48),
            ("lz-muster", 0, 1, 0.50),
            ("lz-hall-bronze", 0, 2, 0.50),
            ("lz-lodge", 0, 3, 0.50),
        ],
        "pools": [
            ["lz-barracks", "lz-warren", "lz-lodge"],
            ["lz-warren", "lc-hide", "lc-shield"],
        ],
        "outworks": [
            {"key": "lz-warehouse", "id": "draco.plunder", "x": 136.0, "z": 84.0, "ry": 1.57, "role": "plunder", "plunder_store": True},
            {"key": "lz-lookout", "x": -78.0, "z": 182.0, "ry": 0.0, "role": "bench_watch"},
            {"key": "lz-lookout", "x": 78.0, "z": 182.0, "ry": 0.0, "role": "bench_watch"},
            {"key": "lc-shield", "x": -28.0, "z": 168.0, "ry": 0.0, "role": "bench_raid_camp"},
            {"key": "lc-hide", "x": 28.0, "z": 168.0, "ry": 0.0, "role": "bench_raid_camp"},
        ],
        "megalith": None,
        "ferry": {
            "id": "draco_shore_barge",
            "route": "draco_narrows",
            "hull_id": "lizardman_cargo_ferry",
            "fisher_id": "lizardman_fishing_boat",
            "canoe_id": "lizardman_canoe",
            "initial_cargo": {"grain": 22, "fish": 10, "bronze": 12, "reed_lacquer": 14, "water": 8},
            "waypoints": [
                [-110.0, -272.0], [45.0, -288.0], [160.0, -335.0],
                [30.0, -382.0], [-125.0, -345.0],
            ],
        },
    },
]


def build_town_record(spec: dict, lzm_pieces: dict) -> dict:
    rng = KRand32(spec["seed"])
    th1 = math.radians(spec["axis_deg"])
    th2 = th1 - math.radians(105.0)
    e1 = (math.cos(th1), math.sin(th1))
    e2 = (math.cos(th2), math.sin(th2))

    def skew_pt(a: float, b: float) -> list[float]:
        return [round(a * e1[0] + b * e2[0], 3), round(a * e1[1] + b * e2[1], 3)]

    wind = int(spec["windings"])
    r_court = float(spec["court_r"])
    ratio = float(spec["ratio"])
    q_step = ratio ** 0.25
    p0_skew = float(spec["depth0"]) / SIN75
    c_spiral = p0_skew / ((q_step ** 4) - 1.0)
    nseg = 4 * wind + 6
    lastr = 4 * wind + 3

    def r_at(m: int) -> float:
        return r_court if m < 0 else r_court + c_spiral * ((q_step ** (m + 1)) - 1.0)

    cur = [-r_court, -r_court]
    spiral_skew = [list(cur)]
    for m in range(nseg):
        side = m % 4
        rm = r_at(m) if m <= lastr else r_at(lastr) + 18.0
        if side == 0:
            cur = [rm, cur[1]]
        elif side == 1:
            cur = [cur[0], rm]
        elif side == 2:
            cur = [-rm, cur[1]]
        else:
            cur = [cur[0], -rm]
        spiral_skew.append(list(cur))

    spiral_pts = [skew_pt(ab[0], ab[1]) for ab in spiral_skew]
    corner_angles = []
    for i in range(1, len(spiral_pts) - 1):
        a, b, c = spiral_pts[i - 1], spiral_pts[i], spiral_pts[i + 1]
        ux, uz = a[0] - b[0], a[1] - b[1]
        vx, vz = c[0] - b[0], c[1] - b[1]
        dot = (ux * vx + uz * vz) / max(1e-9, math.hypot(ux, uz) * math.hypot(vx, vz))
        corner_angles.append(round(math.degrees(math.acos(max(-1.0, min(1.0, dot)))), 2))

    street_w = float(spec["street_w"])
    kerb_skew = (street_w * 0.5 + 1.4) / SIN75
    winding_depths = []
    blocks = []
    for w in range(wind):
        for s in range(4):
            m = 4 * w + s
            r_in = r_at(m - 1) + kerb_skew
            r_out = r_at(m + 3) - kerb_skew
            t_lo = -(r_at(m - 2) if m >= 2 else r_court) + kerb_skew
            t_hi = r_at(m) - kerb_skew
            depth_m = (r_at(m + 3) - r_at(m - 1)) * SIN75
            if s == 0:
                winding_depths.append(round(depth_m, 2))
            if s == 0:
                ia, ib = (t_lo, -r_in), (t_hi, -r_in)
            elif s == 1:
                ia, ib = (r_in, t_lo), (r_in, t_hi)
            elif s == 2:
                ia, ib = (-t_lo, r_in), (-t_hi, r_in)
            else:
                ia, ib = (-r_in, -t_lo), (-r_in, -t_hi)
            pa, pb = skew_pt(*ia), skew_pt(*ib)
            dx, dz = pb[0] - pa[0], pb[1] - pa[1]
            seg_len = max(1e-6, math.hypot(dx, dz))
            cx, cz = (pa[0] + pb[0]) * 0.5, (pa[1] + pb[1]) * 0.5
            nin = [-dz / seg_len, dx / seg_len]
            if nin[0] * (-cx) + nin[1] * (-cz) < 0.0:
                nin = [-nin[0], -nin[1]]
            blocks.append({
                "id": f"w{w}.{s}",
                "w": w,
                "s": s,
                "pa": pa,
                "pb": pb,
                "len": seg_len,
                "depth_m": depth_m,
                "nin": nin,
            })

    placed_circles: list[tuple[float, float, float]] = []

    def can_place(x: float, z: float, r: float) -> bool:
        if spec.get("north_sea") and z < float(spec["shore_z"]) + r + 8.0:
            return False
        if not spec.get("north_sea") and z > float(spec["shore_z"]) - r - 8.0:
            return False
        for px, pz, pr in placed_circles:
            if math.hypot(x - px, z - pz) < (r + pr + 1.4):
                return False
        return True

    def pdims(key: str) -> tuple[float, float, float]:
        pd = lzm_pieces[key]
        return float(pd.get("w", 10.0)), float(pd.get("d", 10.0)), float(pd.get("h", 6.0))

    lots = []
    spiral_lot_indices = []

    # 1. Central Nest Court (nest + bronze bells + paired & turned stelae)
    court_items = [
        ("lz-nest", 0.0, 0.0, 0.0, "nest_court"),
        ("lz-bells", 26.0, -18.0, -0.78, "nest_court"),
        ("lz-stela-pair", -26.0, 17.5, 0.65, "nest_court"),
        ("lz-stela-turned", 24.5, 21.0, -2.35, "nest_court"),
    ]
    for ckey, cx, cz, cry, crole in court_items:
        pw, pd, ph = pdims(ckey)
        rr = math.hypot(pw, pd) * 0.44
        placed_circles.append((cx, cz, rr))
        lots.append({
            "id": f"{spec['key']}.court.{len(lots)}",
            "kit": "lizardmen",
            "key": ckey,
            "v": 0,
            "x": round(cx, 2),
            "z": round(cz, 2),
            "ry": round(cry, 4),
            "w": pw,
            "d": pd,
            "h": ph,
            "role": crole,
            "spiral_lot": False,
            "flaw_band": False,
        })

    # 2. Special civic/caste halls on designated block arms
    for sp_key, sp_w, sp_s, sp_u in spec["specials"]:
        blk = blocks[sp_w * 4 + sp_s]
        pw, pd, ph = pdims(sp_key)
        nin = blk["nin"]
        ax = blk["pa"][0] + (blk["pb"][0] - blk["pa"][0]) * sp_u
        az = blk["pa"][1] + (blk["pb"][1] - blk["pa"][1]) * sp_u
        setback = pd * 0.5 + 2.4
        lx = ax - nin[0] * setback
        lz = az - nin[1] * setback
        rr = math.hypot(pw, pd) * 0.45
        if not can_place(lx, lz, rr):
            continue
        placed_circles.append((lx, lz, rr))
        # Face inward toward (0, 0) so front (+Z) points along (-lx, -lz)
        ry_in = math.atan2(-lx, -lz)
        spiral_lot_indices.append(len(lots))
        lots.append({
            "id": f"{spec['key']}.sp.{len(lots)}",
            "kit": "lizardmen",
            "key": sp_key,
            "v": 0,
            "x": round(lx, 2),
            "z": round(lz, 2),
            "ry": round(ry_in, 4),
            "w": pw,
            "d": pd,
            "h": ph,
            "role": "civic",
            "winding": sp_w,
            "spiral_lot": True,
            "flaw_band": False,
        })

    # 3. Inward-facing caste windings + outer-half Mohenjo-daro brick wells (`gl-well`)
    for blk in blocks:
        w_idx = blk["w"]
        pool = spec["pools"][min(w_idx, len(spec["pools"]) - 1)]
        seg_len = blk["len"]
        ux = (blk["pb"][0] - blk["pa"][0]) / seg_len
        uz = (blk["pb"][1] - blk["pa"][1]) / seg_len
        nin = blk["nin"]
        cursor = 8.0
        while cursor < seg_len - 8.0:
            pkey = rng.pick(pool)
            pw, pd, ph = pdims(pkey)
            step_w = pw + 3.4 + rng.unit() * 2.2
            if cursor + pw * 0.5 > seg_len - 6.0:
                break
            ax = blk["pa"][0] + ux * (cursor + pw * 0.5)
            az = blk["pa"][1] + uz * (cursor + pw * 0.5)
            lx = ax - nin[0] * (pd * 0.5 + 2.2)
            lz = az - nin[1] * (pd * 0.5 + 2.2)
            rr = math.hypot(pw, pd) * 0.45
            if can_place(lx, lz, rr):
                placed_circles.append((lx, lz, rr))
                ry_in = math.atan2(-lx, -lz)
                spiral_lot_indices.append(len(lots))
                lots.append({
                    "id": f"{spec['key']}.{blk['id']}.{len(lots)}",
                    "kit": "lizardmen",
                    "key": pkey,
                    "v": 0,
                    "x": round(lx, 2),
                    "z": round(lz, 2),
                    "ry": round(ry_in, 4),
                    "w": pw,
                    "d": pd,
                    "h": ph,
                    "role": "caste_dwelling",
                    "winding": w_idx,
                    "spiral_lot": True,
                    "flaw_band": False,
                })
            cursor += step_w

        # Outer-half brick well (`gl-well`)
        ww, wd, wh = pdims("gl-well")
        wx = 0.5 * (blk["pa"][0] + blk["pb"][0]) - nin[0] * min(blk["depth_m"] * 0.68, 22.0)
        wz = 0.5 * (blk["pa"][1] + blk["pb"][1]) - nin[1] * min(blk["depth_m"] * 0.68, 22.0)
        wr = math.hypot(ww, wd) * 0.48
        if can_place(wx, wz, wr):
            placed_circles.append((wx, wz, wr))
            lots.append({
                "id": f"{spec['key']}.well.{blk['id']}",
                "kit": "lizardmen",
                "key": "gl-well",
                "v": 0,
                "x": round(wx, 2),
                "z": round(wz, 2),
                "ry": round(math.atan2(-wx, -wz), 4),
                "w": ww,
                "d": wd,
                "h": wh,
                "role": "well",
                "spiral_lot": False,
                "flaw_band": False,
            })

    # Deliberately turn ONE spiral dwelling 180 deg outward (`flaw_band`: kits/lizardmen/DESIGN.md law)
    flaw_pick = spiral_lot_indices[len(spiral_lot_indices) // 2]
    lots[flaw_pick]["ry"] = round(lots[flaw_pick]["ry"] + math.pi, 4)
    lots[flaw_pick]["flaw_band"] = True

    # 4. Iguana's 27-hall squared-spiral Great Granary
    if spec.get("great_granary_origin"):
        gx0, gz0 = spec["great_granary_origin"]
        gran_offsets = [
            (0, 0), (0, 1), (-1, 1), (-2, 1), (-2, 0),
            (-2, -1), (-1, -1), (0, -1), (1, -1), (1, 0),
            (1, 1), (1, 2), (0, 2), (-1, 2), (-2, 2),
            (-3, 2), (-3, 1), (-3, 0), (-3, -1), (-3, -2),
            (-2, -2), (-1, -2), (0, -2), (1, -2), (2, -2),
            (2, -1), (2, 0),
        ]
        gw, gd, gh = pdims("lz-granary")
        gstep = max(32.0, max(gw, gd) + 6.0)
        gr = math.hypot(gw, gd) * 0.42
        for gi, (ox, oz) in enumerate(gran_offsets):
            px = gx0 + ox * gstep
            pz = gz0 + oz * gstep
            if can_place(px, pz, gr):
                placed_circles.append((px, pz, gr))
                lots.append({
                    "id": f"iguana.granary.{gi}",
                    "kit": "lizardmen",
                    "key": "lz-granary",
                    "v": 0,
                    "x": round(px, 2),
                    "z": round(pz, 2),
                    "ry": 0.0 if oz <= 0 else round(math.pi, 4),
                    "w": gw,
                    "d": gd,
                    "h": gh,
                    "role": "great_granary",
                    "spiral_lot": False,
                    "flaw_band": False,
                })

    # 5. Outworks (salt pans, sluices, halite adits, plunder stores, lookouts)
    for ow in spec.get("outworks", []):
        okey = ow["key"]
        pw, pd, ph = pdims(okey)
        ox, oz = float(ow["x"]), float(ow["z"])
        orr = math.hypot(pw, pd) * 0.44
        # Allow salt pans / outworks right along shore bench even near shore_z
        overlap = any(math.hypot(ox - qx, oz - qz) < (orr + qr + 1.0) for qx, qz, qr in placed_circles)
        if not overlap:
            placed_circles.append((ox, oz, orr))
            rec = {
                "id": ow.get("id", f"{spec['key']}.out.{len(lots)}"),
                "kit": "lizardmen",
                "key": okey,
                "v": 0,
                "x": round(ox, 2),
                "z": round(oz, 2),
                "ry": round(float(ow.get("ry", 0.0)), 4),
                "w": pw,
                "d": pd,
                "h": ph,
                "role": ow.get("role", "outwork"),
                "spiral_lot": False,
                "flaw_band": False,
            }
            if ow.get("plunder_store"):
                rec["plunder_store"] = True
            lots.append(rec)

    # Straight ley track toward cluster reliquary ("the one straight thing in the town")
    rdx = (spec["reliquary_px"][0] - spec["pin_px"][0]) * 2000.0
    rdz = (spec["reliquary_px"][1] - spec["pin_px"][1]) * 2000.0
    rlen = max(1.0, math.hypot(rdx, rdz))
    lu = [round(rdx / rlen, 5), round(rdz / rlen, 5)]
    outer_r = round(r_at(lastr) + 28.0, 2)

    return {
        "key": spec["key"],
        "id": spec["id"],
        "name": spec["name"],
        "subtitle": spec["subtitle"],
        "pin_px": spec["pin_px"],
        "seat_y": spec["seat_y"],
        "water_y": spec["water_y"],
        "shore_z": spec["shore_z"],
        "north_sea": bool(spec.get("north_sea", False)),
        "beck_channel": bool(spec.get("beck_channel", False)),
        "pressure": spec["pressure"],
        "people": spec["pop"],
        "outer_r": outer_r,
        "spiral_pts": spiral_pts,
        "mouth_pt": spiral_pts[-1],
        "corner_angles_deg": corner_angles,
        "winding_depths_m": winding_depths,
        "ley": {
            "to_px": spec["reliquary_px"],
            "unit": lu,
            "bearing_rad": round(math.atan2(rdx, rdz), 5),
            "way": [[round(lu[0] * 32.0, 2), round(lu[1] * 32.0, 2)], [round(lu[0] * (outer_r + 65.0), 2), round(lu[1] * (outer_r + 65.0), 2)]],
        },
        "megalith": spec.get("megalith"),
        "ferry": spec.get("ferry"),
        "autarky": {
            "commercial_roads": 0,
            "shops": 0,
            "coins": 0,
            "banners": 0,
            "ferrous_outside_plunder": 0,
        },
        "lot_count": len(lots),
        "lots": lots,
    }


CAVERN_NODE_JS = r"""
const fs = require('fs');
const vm = require('vm');
const path = require('path');

const [REPO, OUT_JSON, OUT_BIN] = process.argv.slice(2);
const ctx = vm.createContext({ console, Math, Float32Array, Uint32Array, Uint16Array, Uint8Array, Int32Array });
ctx.window = ctx;
ctx.globalThis = ctx;
vm.runInContext(fs.readFileSync(path.join(REPO, 'core/rand/08-core-rand.js'), 'utf8'), ctx, { filename: '08-core-rand.js' });
vm.runInContext(fs.readFileSync(path.join(REPO, 'core/terrain/39-core-cavern.js'), 'utf8'), ctx, { filename: '39-core-cavern.js' });

const SURF_Y = -77.4;
const HALL_FLOOR_Y = -117.4;
const ground = (x, z) => {
  const ridge = 4.5 * Math.cos(x * 0.010) * Math.cos(z * 0.012);
  // Depress slightly at NE and SW portal mouths so wide arterial bores emerge cleanly
  const dNE = Math.hypot(x - 275.0, z + 132.0);
  const dSW = Math.hypot(x + 265.0, z - 122.0);
  const pCut = -13.0 * Math.exp(-(dNE * dNE) / 1200.0) - 13.0 * Math.exp(-(dSW * dSW) / 1200.0);
  return SURF_Y + ridge + pCut;
};

const C = ctx.KCAVERN.create({ ground, cell: 2.0, chunk: 32, seed: 8601, walk: null, minRock: 1.2 });

// 1. Central Great Bottle-Hall (`cav_the_tubes_nest`, 230 x 164 m, h=38 m) under 38 m natural collapse skylight (`r=19.0`)
C.opening({ id: 'sky_tubes', c: [0.0, 0.0], r: 19.0, rim: 3.5, kind: 'well' });
C.hall({
  id: 'cav_the_tubes_nest', owner: 'tubes',
  c: [0.0, HALL_FLOOR_Y, 0.0],
  rx: 115.0, rz: 82.0, h: 38.0, belly: 0.30,
  throat: { r0: 22.0, r1: 19.0, top: SURF_Y + 6.0 },
  blend: 6.0, rock: 'basalt', finish: 'raw'
});

// 2. Eastern Caste-Gallery Vault (`cav_tubes_east_ward`, 148 x 108 m) + NE arterial portal bore (`tube_ne_caste`)
C.hall({
  id: 'cav_tubes_east_ward', owner: 'tubes_east',
  c: [155.0, HALL_FLOOR_Y + 1.0, -74.0],
  rx: 74.0, rz: 54.0, h: 28.0, belly: 0.25,
  blend: 6.5, rock: 'basalt', finish: 'hewn'
});
C.tube({
  id: 'tube_link_east', owner: 'tubes_east',
  pts: [[72.0, HALL_FLOOR_Y, -34.0], [128.0, HALL_FLOOR_Y + 1.0, -61.0]],
  w: 26.0, h: 16.0, spring: 0.48, blend: 5.5, rock: 'basalt', finish: 'hewn'
});
C.opening({ id: 'portal_ne', c: [275.0, -132.0], y: SURF_Y - 13.0, r: 15.0, h: 16.0, kind: 'door' });
C.tube({
  id: 'tube_ne_caste', owner: 'tubes_east',
  pts: [[192.0, HALL_FLOOR_Y + 0.2, -91.5], [233.5, (HALL_FLOOR_Y + 0.2 + SURF_Y - 12.5) * 0.5, -111.75], [275.0, SURF_Y - 12.5, -132.0]],
  w: 24.0, h: 17.5, spring: 0.45, blend: 6.0, rock: 'basalt', finish: 'hewn'
});

// 3. Western Station #8 Garrison Vault (`cav_tubes_station8`, 140 x 104 m) + SW Narrows portal bore (`tube_sw_station8`)
C.hall({
  id: 'cav_tubes_station8', owner: 'tubes_west',
  c: [-148.0, HALL_FLOOR_Y + 1.0, 68.0],
  rx: 70.0, rz: 52.0, h: 27.0, belly: 0.25,
  blend: 6.5, rock: 'basalt', finish: 'polished'
});
C.tube({
  id: 'tube_link_west', owner: 'tubes_west',
  pts: [[-72.0, HALL_FLOOR_Y, 32.0], [-122.0, HALL_FLOOR_Y + 1.0, 56.0]],
  w: 26.0, h: 16.0, spring: 0.48, blend: 5.5, rock: 'basalt', finish: 'polished'
});
C.opening({ id: 'portal_sw', c: [-265.0, 122.0], y: SURF_Y - 13.0, r: 15.0, h: 16.0, kind: 'door' });
C.tube({
  id: 'tube_sw_station8', owner: 'tubes_west',
  pts: [[-186.0, HALL_FLOOR_Y + 0.2, 85.0], [-225.5, (HALL_FLOOR_Y + 0.2 + SURF_Y - 12.5) * 0.5, 103.5], [-265.0, SURF_Y - 12.5, 122.0]],
  w: 24.0, h: 17.5, spring: 0.45, blend: 6.0, rock: 'basalt', finish: 'polished'
});

// 4. Twelve `lz-fungus` dark-crop side tubes feeding the 6,500-strong subterranean city
const fungusSpecs = [
  [0.0, 0.0, 0.58, 92.0, 66.0],
  [0.0, 0.0, 1.18, 92.0, 66.0],
  [0.0, 0.0, 1.78, 92.0, 66.0],
  [0.0, 0.0, 2.38, 92.0, 66.0],
  [0.0, 0.0, -0.72, 92.0, 66.0],
  [0.0, 0.0, -1.35, 92.0, 66.0],
  [0.0, 0.0, -1.98, 92.0, 66.0],
  [0.0, 0.0, -2.55, 92.0, 66.0],
  [155.0, -74.0, 0.95, 58.0, 42.0],
  [155.0, -74.0, -2.10, 58.0, 42.0],
  [-148.0, 68.0, 0.85, 56.0, 40.0],
  [-148.0, 68.0, -2.20, 56.0, 40.0],
];
const fungusAlcoves = [];
fungusSpecs.forEach((fs0, idx) => {
  const [ox, oz, ang, rx0, rz0] = fs0;
  const x0 = ox + Math.cos(ang) * rx0, z0 = oz + Math.sin(ang) * rz0;
  const x1 = ox + Math.cos(ang) * (rx0 + 42.0), z1 = oz + Math.sin(ang) * (rz0 + 34.0);
  const fy = HALL_FLOOR_Y + (ox === 0.0 ? 0.5 : 1.4);
  C.tube({
    id: 'tube_fungus_' + idx, owner: 'fungus',
    pts: [[x0, fy, z0], [x1, fy + 0.5, z1]],
    w: 14.0, h: 10.0, spring: 0.42, blend: 3.2, rock: 'basalt', finish: 'raw'
  });
  fungusAlcoves.push({
    id: 'fungus_' + idx,
    x: +((x0 + x1) * 0.54).toFixed(2),
    y: +(fy + 0.2).toFixed(2),
    z: +((z0 + z1) * 0.54).toFixed(2),
    ry: +(ang + Math.PI).toFixed(4)
  });
});

C.build();
const meshes = C.meshAll();
const exp = C.export();

let totalBytes = 0;
const chunkMeta = [];
const bufs = [];
for (const m of meshes) {
  const nv = m.pos.length / 3;
  const ni = m.idx.length;
  if (nv <= 0 || ni <= 0) continue;
  const col = new Float32Array(nv * 4);
  for (let i = 0; i < nv; i++) {
    col[i * 4 + 0] = m.occ[i];
    col[i * 4 + 1] = m.ground[i] ? 1.0 : 0.0;
    col[i * 4 + 2] = m.hue[i];
    col[i * 4 + 3] = (m.mat[i] || 0) / 8.0;
  }
  const bPos = Buffer.from(m.pos.buffer, m.pos.byteOffset, nv * 12);
  const bNrm = Buffer.from(m.nrm.buffer, m.nrm.byteOffset, nv * 12);
  const bCol = Buffer.from(col.buffer, col.byteOffset, nv * 16);
  const bW   = Buffer.from(m.w.buffer, m.w.byteOffset, nv * 16);
  const idx32 = new Int32Array(m.idx);
  const bIdx = Buffer.from(idx32.buffer, idx32.byteOffset, ni * 4);
  chunkMeta.push({ key: m.key, nv, ni, byte_offset: totalBytes });
  bufs.push(bPos, bNrm, bCol, bW, bIdx);
  totalBytes += bPos.length + bNrm.length + bCol.length + bW.length + bIdx.length;
}

fs.writeFileSync(OUT_BIN, Buffer.concat(bufs));

const topLamps = [
  [0.0, HALL_FLOOR_Y + 6.5, 0.0],
  [54.0, HALL_FLOOR_Y + 5.2, -24.0],
  [-54.0, HALL_FLOOR_Y + 5.2, 24.0],
  [0.0, HALL_FLOOR_Y + 5.0, 52.0],
  [0.0, HALL_FLOOR_Y + 5.0, -52.0],
  [155.0, HALL_FLOOR_Y + 6.8, -74.0],
  [190.0, HALL_FLOOR_Y + 6.0, -90.0],
  [120.0, HALL_FLOOR_Y + 6.0, -58.0],
  [-148.0, HALL_FLOOR_Y + 6.8, 68.0],
  [-182.0, HALL_FLOOR_Y + 6.0, 84.0],
  [-115.0, HALL_FLOOR_Y + 6.0, 52.0],
  [245.0, HALL_FLOOR_Y + 18.0, -118.0],
];

const doc = {
  format: 'krator-cavern-baked',
  version: 1,
  bin_file: path.basename(OUT_BIN),
  people: 6500,
  surface_y: SURF_Y,
  hall_floor_y: HALL_FLOOR_Y,
  datum_shift_m: 0.0,
  chunks: chunkMeta,
  export: exp,
  works: {
    skylight: { x: 0.0, y: SURF_Y, z: 0.0, r: 19.0, rim: 3.5 },
    east_ward: { x: 155.0, y: HALL_FLOOR_Y + 1.0, z: -74.0 },
    station8_ward: { x: -148.0, y: HALL_FLOOR_Y + 1.0, z: 68.0 },
    portal_ne: { x: 275.0, y: SURF_Y - 12.5, z: -132.0 },
    portal_sw: { x: -265.0, y: SURF_Y - 12.5, z: 122.0 },
    station8_pos: [-148.0, HALL_FLOOR_Y + 1.0, 68.0],
    fungus_alcoves: fungusAlcoves,
    top_lamps: topLamps,
  }
};
fs.writeFileSync(OUT_JSON, JSON.stringify(doc, null, 2) + '\n');
console.log('baked KCAVERN tubes_cavern:', chunkMeta.length, 'chunks,', totalBytes, 'bytes');
"""


def run_checks(doc: dict) -> list[str]:
    fails = []

    def chk(name: str, ok_pos: bool, ok_neg: bool):
        status = "PASS" if (ok_pos and not ok_neg) else "FAIL"
        neg_str = "fails as it should" if not ok_neg else "PASSED: check is blind!"
        print(f"{status} {name} (negative {neg_str})")
        if not ok_pos or ok_neg:
            fails.append(name)

    towns = doc["towns"]

    def c_angles_and_depths(ts):
        for t in ts:
            for ang in t["corner_angles_deg"]:
                if not (abs(ang - 75.0) < 0.35 or abs(ang - 105.0) < 0.35):
                    return False
            ds = t["winding_depths_m"]
            for i in range(1, len(ds)):
                if ds[i] <= ds[i - 1] * 1.15:
                    return False
        return True

    neg_ang = copy.deepcopy(towns)
    neg_ang[0]["corner_angles_deg"][0] = 90.0
    chk("75/105 deg rhombic spiral corners & geometric winding growth", c_angles_and_depths(towns), c_angles_and_depths(neg_ang))

    def c_inward_and_single_flaw(ts):
        for t in ts:
            flaws = 0
            spiral_cnt = 0
            for L in t["lots"]:
                if not L.get("spiral_lot"):
                    continue
                spiral_cnt += 1
                # Front of piece in Godot/Three (+Z rotated by ry) is (sin(ry), cos(ry))
                fx, fz = math.sin(L["ry"]), math.cos(L["ry"])
                to_nest_x, to_nest_z = -L["x"], -L["z"]
                dlen = max(1e-6, math.hypot(to_nest_x, to_nest_z))
                dot = (fx * to_nest_x + fz * to_nest_z) / dlen
                if L.get("flaw_band"):
                    flaws += 1
                    if dot > -0.85:
                        return False
                else:
                    if dot < 0.85:
                        return False
            if spiral_cnt < 10 or flaws != 1:
                return False
        return True

    neg_flaw = copy.deepcopy(towns)
    for L in neg_flaw[0]["lots"]:
        L["flaw_band"] = False
    chk("inward caste portals with exactly 1 deliberate flaw_band per spiral", c_inward_and_single_flaw(towns), c_inward_and_single_flaw(neg_flaw))

    def c_no_overlap(ts):
        for t in ts:
            ls = t["lots"]
            for i in range(len(ls)):
                ri = math.hypot(ls[i]["w"], ls[i]["d"]) * 0.38
                for j in range(i + 1, len(ls)):
                    rj = math.hypot(ls[j]["w"], ls[j]["d"]) * 0.38
                    if math.hypot(ls[i]["x"] - ls[j]["x"], ls[i]["z"] - ls[j]["z"]) < (ri + rj) * 0.82:
                        return False
        return True

    neg_ov = copy.deepcopy(towns)
    neg_ov[0]["lots"][1]["x"] = neg_ov[0]["lots"][0]["x"]
    neg_ov[0]["lots"][1]["z"] = neg_ov[0]["lots"][0]["z"]
    chk("zero overlapping building footprints across all 5 towns", c_no_overlap(towns), c_no_overlap(neg_ov))

    def c_autarky_and_granary(ts):
        by_k = {t["key"]: t for t in ts}
        if set(by_k.keys()) != {"gila", "skink", "iguana", "caiman", "draco"}:
            return False
        ig_gran = sum(1 for L in by_k["iguana"]["lots"] if L.get("role") == "great_granary")
        if ig_gran != 27:
            return False
        for t in ts:
            au = t.get("autarky", {})
            if any(int(au.get(k, 1)) != 0 for k in ("commercial_roads", "shops", "coins", "banners", "ferrous_outside_plunder")):
                return False
        return True

    neg_au = copy.deepcopy(towns)
    neg_au[0]["autarky"]["commercial_roads"] = 1
    chk("Lizardman autarky taboos & Iguana 27-hall Great Granary present", c_autarky_and_granary(towns), c_autarky_and_granary(neg_au))

    return fails


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="verify existing baked files without writing")
    args = ap.parse_args()

    manifest = json.load(open(os.path.join(REPO, "kits", "kits-manifest.json"), encoding="utf-8"))
    lzm_pieces = manifest["kits"]["lizardmen"]["pieces"]

    towns = [build_town_record(sp, lzm_pieces) for sp in TOWN_SPECS]
    doc = {
        "format": "krator-lizardman-wr-g1-towns",
        "version": 1,
        "scale_model": "5.1e45",
        "count": len(towns),
        "towns": towns,
    }

    fails = run_checks(doc)
    if fails:
        print("FAILED:", ", ".join(fails))
        return 1

    if args.check:
        if not (os.path.isfile(TOWNS_OUT) and os.path.isfile(CAVERN_JSON) and os.path.isfile(CAVERN_BIN)):
            print("FAILED: missing output files on disk")
            return 1
        cmeta = json.load(open(CAVERN_JSON, encoding="utf-8"))
        if len(cmeta.get("chunks", [])) < 8 or os.path.getsize(CAVERN_BIN) < 10000:
            print("FAILED: invalid tubes_cavern bake")
            return 1
        print("ALL WR-G1 LIZARDMAN & TUBES CHECKS PASS")
        return 0

    os.makedirs(OUT_DIR, exist_ok=True)
    with open(TOWNS_OUT, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(doc, fh, ensure_ascii=False, indent=2, allow_nan=False)
        fh.write("\n")
    print(f"wrote godot/data/lizardmen/wr_g1_towns.json: {len(towns)} towns, {sum(t['lot_count'] for t in towns)} lots")

    node = find_node()
    with tempfile.TemporaryDirectory() as td:
        js_p = os.path.join(td, "bake_tubes.js")
        with open(js_p, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(CAVERN_NODE_JS)
        res = subprocess.run([node, js_p, REPO, CAVERN_JSON, CAVERN_BIN], capture_output=True, text=True, encoding="utf-8")
        if res.returncode != 0:
            print(res.stderr or res.stdout)
            return 1
        print(res.stdout.strip())

    print("ALL WR-G1 LIZARDMAN & TUBES CHECKS PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
