#!/usr/bin/env python3
"""Ys Krabi-Lagoon site ground & geomorphology baker for Godot 4.7.2 (`godot/data/ys/`).

Produces the 3-ring `krator-esper-ground` v2 dataset read by `godot/esper/es_ground.gd` plus
deterministic `[G data]` Krabi geomorphology records (`karst_stacks`, `hongs`, `tombolos`,
`travertine_pools`, `gill_sumps`) consumed by `godot/ys/ys_karst.gd`, `hyk_lagoon_flora.gd`,
and `bake_ys_city.py`:

  near  4 m cells,   +-2,400 m (1201 x 1201): sheltered Krabi lagoon, coral-sand tombolos,
        sunken 12-deg Ancient urban shelf (-1.5..-18.5 m), Railay-style land bench (+3..+48 m),
        NW fenglin valley corridor, and Semuc-Champey travertine river bed.
  mid   32 m cells,  +-9,600 m (601 x 601):   headlands, offshore sea stacks, outer Ring Sea shoals.
  wide  160 m cells, +-40 km   (501 x 501):   NW Bay, k-guilin plain edge, Ring Sea horizon.

Note on overhangs: 3D limestone stacks (`karst_stacks`), enclosed collapsed-cenote ring islands (`hongs`),
and stepped sinter rimstone dams (`travertine_pools`) carry concave y = 0 bio-erosion notches and sea-cave
tunnels that a heightfield cannot represent. On `near.bin`, only their submerged/basal rock pedestals are
stamped so `ys_karst.gd` seats true overhanging 3D meshes + volumetric/trimesh colliders cleanly into the bed.
"""
import json
import math
import os
import sys
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
import bake_ground as EB  # noqa: E402
from smodel import page as P  # noqa: E402

OUT_REL = 'godot/data/ys'
PX, PY = 788.0, 741.0             # siauw28o8v, Ys (tools/scale-model/model/src/60-settlements.js)
SEA_DATUM_51 = -1500.2            # Ring Sea elevation on Scale Model 5.1 -> shifted to local y = 0.0 m
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
WIDE = dict(cell=160.0, half=40000.0)
SEA = 0.0
CORE = (0.0, 180.0)
R_FULL, R_LAND, R_SEA = 1950.0, 4200.0, 7200.0
LAPSE = 0.0065
FAR_HALF = 80000.0
REGION = 'res://data/ys-region/'

# Use pulled high-res ground_layers/tex PBR set (lush tropical turf, aragonite sand/gravel, grey limestone rock, moss/litter)
LAYERS = {
    'dir': 'res://data/ground_layers/',
    'slots': {
        'layer_0_grass_lush': 'tex_base',
        'layer_3_gravel_scree': 'tex_sand',
        'layer_4_rock_granite': 'tex_rock',
        'layer_1_moss_forest': 'tex_scree',
    },
}

# Linear albedo lithology palette for `es_ground.gdshader` climate/strata pass (`nwbay-karst` + coral sand + travertine)
PALETTE = [
    [0.24, 0.56, 0.52, 0.42, 'aragonite coral sand & carbonate lagoon shoal'],
    [0.48, 0.12, 0.21, 0.07, 'hypertropic rainforest & alluvial karst valley humus'],
    [0.74, 0.46, 0.45, 0.41, 'nwbay-karst grey-cream bedded limestone with marl partings'],
    [1.01, 0.64, 0.57, 0.43, 'ochre-streaked travertine sinter & rimstone terrace crust'],
]
U_SAND, U_HUMUS, U_KARST, U_TRAV = 0.12, 0.36, 0.61, 0.87


# --- Deterministic 32-bit PRNG matching core/rand (SplitMix32 / Mulberry32 style) ---
class DetRng:
    def __init__(self, seed: int):
        self.state = seed & 0xFFFFFFFF

    def next_u32(self) -> int:
        self.state = (self.state + 0x9E3779B9) & 0xFFFFFFFF
        z = self.state
        z = ((z ^ (z >> 16)) * 0x85EBCA6B) & 0xFFFFFFFF
        z = ((z ^ (z >> 13)) * 0xC2B2AE35) & 0xFFFFFFFF
        return (z ^ (z >> 16)) & 0xFFFFFFFF

    def next_f(self) -> float:
        return self.next_u32() / 4294967296.0

    def uniform(self, a: float, b: float) -> float:
        return a + (b - a) * self.next_f()

    def randint(self, a: int, b: int) -> int:
        return a + int(self.next_f() * (b - a + 1 - 1e-9))


def hash_noise_2d(X, Z, freq: float, seed: int):
    """Vectorized smooth value-noise fbm (deterministic across platforms)."""
    acc = np.zeros_like(X, dtype=np.float64)
    amp = 0.5
    f = freq
    for oct_i in range(3):
        gx = X * f + seed * 13.17 + oct_i * 31.7
        gz = Z * f + seed * 7.91 + oct_i * 19.3
        ix = np.floor(gx).astype(np.int64)
        iz = np.floor(gz).astype(np.int64)
        fx = gx - ix
        fz = gz - iz
        ux = fx * fx * (3.0 - 2.0 * fx)
        uz = fz * fz * (3.0 - 2.0 * fz)

        def h(dx, dz):
            n = ((ix + dx) * 374761393 + (iz + dz) * 668265263 + (seed + oct_i * 101) * 1442695041) & 0xFFFFFFFF
            n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
            return ((n ^ (n >> 16)) & 0xFFFFFFFF) / 4294967295.0 - 0.5

        v00, v10 = h(0, 0), h(1, 0)
        v01, v11 = h(0, 1), h(1, 1)
        v0 = v00 + (v10 - v00) * ux
        v1 = v01 + (v11 - v01) * ux
        acc += amp * (v0 + (v1 - v0) * uz)
        amp *= 0.5
        f *= 2.07
    return acc


def seg_dist_with_s(X, Z, pts):
    """Signed/unsigned distance and arc-length `s` along a 2D polyline `pts`."""
    best_d = np.full(X.shape, 1e9, dtype=np.float64)
    best_s = np.zeros(X.shape, dtype=np.float64)
    acc_s = 0.0
    for (ax, az), (bx, bz) in zip(pts[:-1], pts[1:]):
        dx, dz = bx - ax, bz - az
        L = math.hypot(dx, dz)
        if L < 1e-6:
            continue
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / (L * L), 0.0, 1.0)
        d = np.hypot(ax + dx * t - X, az + dz * t - Z)
        m = d < best_d
        best_d = np.where(m, d, best_d)
        best_s = np.where(m, acc_s + t * L, best_s)
        acc_s += L
    return best_d, best_s, acc_s


def build_geomorph_records():
    """Authoritative `[G data]` Krabi lagoon, karst stack, hong, tombolo, travertine & gill-sump records."""
    # Wide, sweeping concave Krabi bay shoreline (land to N/NW `z < shore_z`, broad open lagoon to S/SE `z > shore_z`)
    shore_pts = [
        [-2250.0, 480.0],
        [-1680.0, 250.0],
        [-1240.0, 35.0],
        [-820.0, -95.0],
        [-260.0, -148.0],
        [0.0, -155.0],      # Civilian Harbour & Main Market cove head
        [320.0, -142.0],
        [840.0, -55.0],
        [1340.0, 120.0],
        [1850.0, 420.0],
        [2350.0, 650.0],
    ]

    # Stepped Semuc-Champey travertine river descending from NW k-guilin karst valley to W of Civilian Harbour
    river_pts = [
        [-1240.0, -1850.0],
        [-1040.0, -1460.0],
        [-880.0, -1120.0],
        [-760.0, -820.0],
        [-640.0, -550.0],
        [-545.0, -330.0],
        [-475.0, -165.0],
        [-425.0, -35.0],
        [-395.0, 75.0],
    ]

    travertine_pools = []
    pool_specs = [
        (-985.0, -1350.0, 34.0, 28.5, 3.4),
        (-905.0, -1180.0, 32.0, 25.1, 3.3),
        (-825.0, -985.0, 35.0, 21.8, 3.2),
        (-745.0, -790.0, 36.0, 18.6, 3.1),
        (-670.0, -615.0, 38.0, 15.5, 3.0),
        (-598.0, -455.0, 40.0, 12.5, 2.9),
        (-535.0, -315.0, 42.0, 9.6, 2.8),
        (-485.0, -195.0, 44.0, 6.8, 2.6),
        (-445.0, -95.0, 46.0, 4.1, 2.4),
        (-412.0, -15.0, 42.0, 1.6, 1.6),
    ]
    for idx, (px, pz, rad, level_y, wall_h) in enumerate(pool_specs):
        travertine_pools.append({
            'id': f'ys.trav.{idx:02d}',
            'x': px, 'z': pz, 'r': rad, 'level_y': level_y, 'wall_h': wall_h,
            'azimuth': 0.42 + (idx % 3) * 0.14 - 0.14,
        })

    # Two Coral-Sand Tombolos tucked along the outer W & E shallow beach shoulders (keeping central lagoon 100% open!)
    tombolos = [
        {
            'id': 'tombolo_lily_shoal',
            'name': 'The Nacre Sandbar',
            'pts': [[780.0, -55.0], [835.0, 85.0], [875.0, 215.0]],
            'width_m': 44.0,
            'crest_y': -0.35,   # ankle-deep glowing turquoise wadeway on E cove shoulder
        },
        {
            'id': 'tombolo_west_spit',
            'name': 'Nereus Spit',
            'pts': [[-785.0, -85.0], [-745.0, 70.0], [-705.0, 195.0]],
            'width_m': 48.0,
            'crest_y': 0.75,    # dry white coral-sand beach spit on W cove shoulder
        },
    ]

    # Two Enclosed "Hongs" (Collapsed Cenote Lagoons inside sheer Ring-Stacks) on the outer W and E bay margins
    hongs = [
        {
            'id': 'hong_sacred',
            'name': 'The Sacred Hong of the Deep',
            'x': 1160.0, 'z': 620.0,
            'outer_r': 122.0, 'inner_r': 54.0, 'height_m': 98.0,
            'floor_y': -8.5,
            'arch_azimuth': -2.55,    # WSW sea-cave arch toward the drowned city
            'arch_width_m': 16.0,
            'arch_height_m': 4.4,     # skiff & swimmer clearance; blocks tall warships
            'notch_depth_m': 3.1,
        },
        {
            'id': 'hong_military_pen',
            'name': 'The Naval Wet-Pen Cove',
            'x': -910.0, 'z': 410.0,
            'outer_r': 128.0, 'inner_r': 62.0, 'height_m': 88.0,
            'floor_y': -11.5,
            'arch_azimuth': 0.55,     # ENE harbour-boom throat facing outer channel
            'arch_width_m': 44.0,     # wide throat for hexareme & trireme sortie, closed by boom chain
            'arch_height_m': 26.0,
            'notch_depth_m': 2.8,
        },
    ]

    # Named Hero & Landmark Karst Stacks + Perimeter Krabi / k-guilin Fenglin Field
    # NOTE: Zero scenery stacks inside the open drowned skyscraper basin (`x in [-720..+920], z in [-60..+1260]`),
    # except the two outer-flank landmark stacks (`stack_sentinel` SW and `stack_winds` SE) framing the drowned skyline!
    stacks = [
        # 1. Outer-flank Landmark stacks framing the open drowned skyscraper lagoon
        {'id': 'stack_sentinel', 'name': 'The Sentinel (Citadel Stack)', 'x': -560.0, 'z': 990.0,
         'r': 62.0, 'e': 1.24, 'a': 0.28, 'h': 74.0, 'flat': True, 'notch_m': 4.4, 'zone': 'lagoon_landmark'},
        {'id': 'stack_winds', 'name': "The Winds' Pinnacle", 'x': 830.0, 'z': 970.0,
         'r': 48.0, 'e': 1.10, 'a': -0.45, 'h': 72.0, 'flat': True, 'notch_m': 4.6, 'zone': 'lagoon_landmark'},
        {'id': 'stack_needle', 'name': 'The Needle (Wet Cells Foot)', 'x': -930.0, 'z': 830.0,
         'r': 34.0, 'e': 1.12, 'a': 0.7, 'h': 132.0, 'flat': False, 'notch_m': 4.5, 'zone': 'lagoon_sea'},
        # 2. Railay-style flanking headland walls & outer Krabi / Phang Nga barrier spires around the bay perimeter
        {'id': 'stack_west_jaw', 'name': 'Jaw of Nereus Headland', 'x': -1220.0, 'z': 250.0,
         'r': 64.0, 'e': 2.35, 'a': 1.18, 'h': 168.0, 'flat': False, 'notch_m': 5.0, 'zone': 'headland'},
        {'id': 'stack_east_wall', 'name': 'Lantern Headland Wall', 'x': 1320.0, 'z': 210.0,
         'r': 60.0, 'e': 2.40, 'a': -1.12, 'h': 174.0, 'flat': False, 'notch_m': 5.0, 'zone': 'headland'},
        {'id': 'stack_ko_tapu_w', 'name': 'Nereus Nail Pillar', 'x': -790.0, 'z': 1250.0,
         'r': 26.0, 'e': 1.15, 'a': 0.42, 'h': 108.0, 'flat': False, 'notch_m': 4.8, 'zone': 'lagoon_sea'},
        {'id': 'stack_ko_tapu_e', 'name': 'Siren Tooth Spire', 'x': 990.0, 'z': 1230.0,
         'r': 30.0, 'e': 1.24, 'a': -0.38, 'h': 122.0, 'flat': False, 'notch_m': 4.8, 'zone': 'lagoon_sea'},
        {'id': 'stack_lagoon_spire_se', 'name': 'Murex Cathedral Pillar', 'x': 1160.0, 'z': 960.0,
         'r': 36.0, 'e': 1.28, 'a': 0.65, 'h': 134.0, 'flat': False, 'notch_m': 4.6, 'zone': 'lagoon_sea'},
        {'id': 'stack_sea_gate_w', 'name': 'West Sea-Gate Pillar', 'x': -290.0, 'z': 1460.0,
         'r': 36.0, 'e': 1.18, 'a': 0.2, 'h': 118.0, 'flat': False, 'notch_m': 4.6, 'zone': 'lagoon_sea'},
        {'id': 'stack_sea_gate_e', 'name': 'East Sea-Gate Tooth', 'x': 590.0, 'z': 1480.0,
         'r': 40.0, 'e': 1.22, 'a': -0.35, 'h': 128.0, 'flat': False, 'notch_m': 4.6, 'zone': 'lagoon_sea'},
        {'id': 'stack_anvil', 'name': 'The Anvil Islet', 'x': 1290.0, 'z': 1310.0,
         'r': 48.0, 'e': 1.48, 'a': 0.52, 'h': 138.0, 'flat': False, 'notch_m': 4.4, 'zone': 'lagoon_sea'},
        {'id': 'stack_arch_islet', 'name': 'Through-Arch Sea Stack', 'x': -1140.0, 'z': 1190.0,
         'r': 52.0, 'e': 1.50, 'a': -0.60, 'h': 116.0, 'flat': False, 'notch_m': 4.5, 'zone': 'lagoon_sea',
         'sea_tunnel': {'azimuth': 0.95, 'width_m': 15.0, 'height_m': 7.5}},
    ]

    # 3. Deterministic k-guilin / nwbay inland fenglin & outer horizon sea-stacks (completely clear of the open lagoon!)
    rng = DetRng(32507)
    def is_clear(cx: float, cz: float, rad: float) -> bool:
        # Keep the entire wide Krabi lagoon + urban land ward clear (`x in [-880..+1060], z in [-620..+1320]`)!
        if -880.0 - rad < cx < 1060.0 + rad and -620.0 - rad < cz < 1320.0 + rad:
            return False
        d_riv, _, _ = seg_dist_with_s(np.array([cx]), np.array([cz]), river_pts)
        if float(d_riv[0]) < rad + 90.0:
            return False
        hw_nw = [[0.0, -155.0], [-280.0, -680.0], [-520.0, -1350.0], [-760.0, -2100.0]]
        hw_ne = [[0.0, -155.0], [540.0, -260.0], [1240.0, -180.0], [2050.0, 80.0]]
        hw_sw = [[0.0, -155.0], [-560.0, -190.0], [-1280.0, -40.0], [-2050.0, 180.0]]
        for hw in (hw_nw, hw_ne, hw_sw):
            dh, _, _ = seg_dist_with_s(np.array([cx]), np.array([cz]), hw)
            if float(dh[0]) < rad + 46.0:
                return False
        for h in hongs:
            if math.hypot(cx - h['x'], cz - h['z']) < rad + h['outer_r'] + 45.0:
                return False
        for s in stacks:
            sr = s['r'] * s['e']
            if math.hypot(cx - s['x'], cz - s['z']) < (sr + rad) * 0.84 + 26.0:
                return False
        return True

    # Inland k-guilin fenglin towers & fengcong ridges framing the city's N, NW, NE, W backdrop
    attempts = 0
    made_inland = 0
    while made_inland < 26 and attempts < 500:
        attempts += 1
        cx = rng.uniform(-2100.0, 2100.0)
        cz = rng.uniform(-2150.0, 120.0)
        is_ridge = rng.next_f() < 0.28
        r = rng.uniform(24.0, 44.0)
        e = rng.uniform(1.45, 2.05) if is_ridge else rng.uniform(1.0, 1.28)
        far_k = max(0.0, (-cz - 350.0) / 1600.0)
        h = rng.uniform(96.0, 158.0) + far_k * 52.0
        if is_clear(cx, cz, r * e):
            stacks.append({
                'id': f'stack_fenglin_{made_inland:02d}',
                'name': 'Fengcong Limestone Ridge' if is_ridge else 'Fenglin Karst Tower',
                'x': round(cx, 1), 'z': round(cz, 1),
                'r': round(r, 1), 'e': round(e, 2),
                'a': round(rng.uniform(-0.65, 0.65), 3),
                'h': round(h, 1), 'flat': False, 'notch_m': 2.0,
                'zone': 'kguilin_inland',
            })
            made_inland += 1

    # Outer Krabi / Phang Nga sea-stack islets framing the distant SE/SW/E Ring Sea horizon
    attempts = 0
    made_sea = 0
    while made_sea < 12 and attempts < 450:
        attempts += 1
        ang = rng.uniform(-0.15, math.pi + 0.15)
        dist = rng.uniform(1450.0, 2200.0)
        cx = math.cos(ang - math.pi * 0.5) * dist * 1.15
        cz = 240.0 + abs(math.sin(ang - math.pi * 0.5)) * dist * 0.88 + rng.uniform(100.0, 520.0)
        if abs(cx) > 2180.0 or cz > 2180.0 or cz < 360.0:
            continue
        # Leave wide Pharos shipping approach channel open (`-240 < x < 520, z > 1000`)
        if -240.0 < cx < 520.0 and cz > 1000.0:
            continue
        r = rng.uniform(24.0, 46.0)
        e = rng.uniform(1.05, 1.55)
        h = rng.uniform(88.0, 152.0)
        if is_clear(cx, cz, r * e):
            stacks.append({
                'id': f'stack_islet_{made_sea:02d}',
                'name': 'Lagoon Sea Stack',
                'x': round(cx, 1), 'z': round(cz, 1),
                'r': round(r, 1), 'e': round(e, 2),
                'a': round(rng.uniform(0.0, math.tau), 3),
                'h': round(h, 1), 'flat': False, 'notch_m': round(rng.uniform(3.8, 5.0), 2),
                'zone': 'lagoon_sea',
            })
            made_sea += 1

    # Submerged KKARST phreatic gill-road sumps (navigable by rib-gilled Hykkousoi swimmers, y = -15..-6 m)
    gill_sumps = [
        {
            'id': 'sump_amphitriton_sacred_hong',
            'name': 'Archon Sump to the Sacred Hong',
            'pts': [[75.0, -9.5, 210.0], [580.0, -14.0, 420.0], [1120.0, -8.5, 620.0]],
            'radius_m': 4.2,
            'breathers_only': True,
        },
        {
            'id': 'sump_travertine_resurgence',
            'name': 'Submarine Karst Spring Resurgence',
            'pts': [[-405.0, -5.5, 65.0], [-140.0, -11.0, 210.0], [185.0, -8.0, 205.0]],
            'radius_m': 3.8,
            'breathers_only': True,
        },
        {
            'id': 'sump_citadel_wet_cells',
            'name': 'Warder Phreatic Conduit',
            'pts': [[-560.0, -12.0, 960.0], [-740.0, -15.0, 895.0], [-895.0, -10.5, 830.0]],
            'radius_m': 3.5,
            'breathers_only': True,
        },
    ]

    return {
        'shore_pts': shore_pts,
        'river_pts': river_pts,
        'travertine_pools': travertine_pools,
        'tombolos': tombolos,
        'hongs': hongs,
        'karst_stacks': stacks,
        'gill_sumps': gill_sumps,
        'amphitriton_island': {'x': 56.0, 'z': 205.0, 'r': 64.0, 'deck_y': 2.15},
        'tides_mole': {'x': 218.0, 'z': 195.0, 'r': 44.0, 'deck_y': 2.45},
        'library_mole': {'x': 338.0, 'z': 272.0, 'r': 38.0, 'deck_y': 2.45},
        'grown_plaza_mole': {'x': -138.0, 'z': 258.0, 'r': 46.0, 'deck_y': 2.35},
        'main_market_hinge': {'x': 0.0, 'z': -155.0, 'y': 3.60},
    }


def eval_krabi_site(X, Z, rec):
    """Evaluate continuous lagoon bathymetry, broad sunken Ancient urban plane, tombolos, moles & travertine valley."""
    # 1. Signed shore distance: > 0 inland (N/NW), < 0 in lagoon (S/SE)
    shore = rec['shore_pts']
    best_d = np.full(X.shape, 1e9, dtype=np.float64)
    sign = np.ones(X.shape, dtype=np.float64)
    for (ax, az), (bx, bz) in zip(shore[:-1], shore[1:]):
        dx, dz = bx - ax, bz - az
        L2 = max(dx * dx + dz * dz, 1e-6)
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / L2, 0.0, 1.0)
        qx, qz = ax + dx * t, az + dz * t
        d = np.hypot(X - qx, Z - qz)
        sg = np.where(dx * (Z - az) - dz * (X - ax) > 0.0, -1.0, 1.0)
        m = d < best_d
        best_d = np.where(m, d, best_d)
        sign = np.where(m, sg, sign)

    wander = 24.0 * hash_noise_2d(X, Z, 1.0 / 540.0, 107) + 8.0 * hash_noise_2d(X, Z, 1.0 / 115.0, 211)
    sd = best_d * sign + wander

    # 2. Natural coastal profile: gentle beach -> +4..+46 m alluvial plain & karst bench inland;
    #    open carbonate lagoon shelf (-4.5..-17.5 m) across the drowned city dropping past z > 1350 m to -28..-45 m Ring Sea
    land_t = EB.smoothstep(0.0, 75.0, sd)
    inland_u = np.maximum(0.0, sd - 75.0)
    bench_boost = 18.0 * EB.smoothstep(420.0, 1450.0, inland_u)
    hills = 16.0 * hash_noise_2d(X, Z, 1.0 / 620.0, 313) * EB.smoothstep(140.0, 520.0, inland_u)
    micro = 1.15 * hash_noise_2d(X, Z, 1.0 / 75.0, 419) * EB.smoothstep(25.0, 120.0, np.abs(sd))
    h_land = 0.25 + 3.35 * land_t + inland_u * 0.019 + bench_boost + hills + micro

    sea_u = np.maximum(0.0, -sd)
    shoal = -0.45 - 5.8 * EB.smoothstep(0.0, 240.0, sea_u)
    deep_lagoon = -9.8 * EB.smoothstep(200.0, 920.0, sea_u)
    outer_drop = -18.0 * EB.smoothstep(1250.0, 2050.0, sea_u)
    reef_ripples = 1.25 * hash_noise_2d(X, Z, 1.0 / 150.0, 523) * EB.smoothstep(45.0, 240.0, sea_u)
    h_sea = shoal + deep_lagoon + outer_drop + reef_ripples

    H = np.where(sd >= 0.0, h_land, h_sea)

    # 3. Broad Sunken 12-deg Ancient City Shelf (`1.5 deg` SE tilt + `4.2 m` tectonic fault scarp) across the wide open lagoon!
    th = math.radians(12.0)
    ux = X * math.cos(th) + Z * math.sin(th)
    uz = -X * math.sin(th) + Z * math.cos(th)
    urban_w = (1.0 - EB.smoothstep(780.0, 1020.0, np.abs(ux - 80.0))) * (1.0 - EB.smoothstep(860.0, 1180.0, np.abs(uz - 340.0)))
    scarp = 4.2 * EB.smoothstep(140.0, 240.0, sea_u)
    h_sunk_grid = np.where(
        sd >= 0.0,
        0.4 + 3.1 * EB.smoothstep(0.0, 55.0, sd) + np.maximum(0.0, sd - 55.0) * 0.014,
        -1.2 - sea_u * 0.011 - scarp,
    )
    H = H * (1.0 - urban_w * 0.84) + h_sunk_grid * (urban_w * 0.84)

    # 4. Dredged Navigation Channels (-10.5 .. -16.5 m): Civilian Harbour -> Amphitriton -> Pharos Sea-Gate & Military Hong
    nav_lanes = [
        [[-220.0, -75.0], [-95.0, 210.0], [40.0, 520.0], [160.0, 880.0], [190.0, 1650.0]],
        [[-910.0, 410.0], [-560.0, 430.0], [-95.0, 380.0], [40.0, 520.0]],
    ]
    for lane in nav_lanes:
        dl, _, _ = seg_dist_with_s(X, Z, lane)
        carve_w = 1.0 - EB.smoothstep(28.0, 76.0, dl)
        H = np.minimum(H, H * (1.0 - carve_w) + (-12.0) * carve_w)

    # 5. Coral-Sand Tombolos (glowing turquoise sandbars & beach spits on outer cove shoulders)
    sand_mask = np.zeros_like(H)
    for tb in rec['tombolos']:
        dt, _, _ = seg_dist_with_s(X, Z, tb['pts'])
        tw = 1.0 - EB.smoothstep(tb['width_m'] * 0.35, tb['width_m'] * 1.15, dt)
        H = np.maximum(H, H * (1.0 - tw) + tb['crest_y'] * tw)
        sand_mask = np.maximum(sand_mask, tw)

    # 6. Reclaimed Coral Moles & Waterfront Quay Apron: Amphitriton Island, Tides Mole, Library Mole, Grown Plaza & Main Market Quay
    for mole in (rec['amphitriton_island'], rec['tides_mole'], rec['library_mole'], rec['grown_plaza_mole']):
        dm = np.hypot(X - mole['x'], Z - mole['z'])
        mw = 1.0 - EB.smoothstep(mole['r'] - 8.0, mole['r'] + 14.0, dm)
        H = H * (1.0 - mw) + mole['deck_y'] * mw
    mm = rec['main_market_hinge']
    qw = (1.0 - EB.smoothstep(210.0, 275.0, np.abs(X - mm['x']))) * (1.0 - EB.smoothstep(52.0, 88.0, np.abs(Z - (mm['z'] - 18.0))))
    H = np.maximum(H, H * (1.0 - qw) + mm['y'] * qw)

    # 7. Enclosed Hong Basins (carve deep emerald inner lagoon inside each ring-stack; 3D walls built by ys_karst.gd)
    for hg in rec['hongs']:
        dh = np.hypot(X - hg['x'], Z - hg['z'])
        in_w = 1.0 - EB.smoothstep(hg['inner_r'] - 10.0, hg['inner_r'] + 12.0, dh)
        H = H * (1.0 - in_w) + hg['floor_y'] * in_w

    # 8. Basal Talus Pedestals under 3D Karst Stacks (so 3D undercut stacks seat without floating)
    karst_mask = np.zeros_like(H)
    for st in rec['karst_stacks']:
        dx, dz = X - st['x'], Z - st['z']
        ca, sa = math.cos(st['a']), math.sin(st['a'])
        u = (dx * ca + dz * sa) / max(st['e'], 1.0)
        v = -dx * sa + dz * ca
        d_loc = np.hypot(u, v)
        kw = 1.0 - EB.smoothstep(st['r'] * 0.72, st['r'] * 1.18, d_loc)
        # Raise submerged floor slightly toward -2.2 m under sea stacks so tidal notch at y=0 has a reef apron
        ped_y = np.where(H < -2.2, -2.2, H + 1.8)
        H = H * (1.0 - kw * 0.75) + ped_y * (kw * 0.75)
        karst_mask = np.maximum(karst_mask, kw)

    # 9. Stepped Semuc-Champey Travertine River Valley (NW -> W of Civilian Harbour)
    dr, sr, rlen = seg_dist_with_s(X, Z, rec['river_pts'])
    # Valley width flares from 28 m upstream to 54 m at estuary
    u_riv = np.clip(sr / max(rlen, 1.0), 0.0, 1.0)
    rw = 16.0 + 20.0 * u_riv
    val_w = 1.0 - EB.smoothstep(rw * 0.65, rw * 2.45, dr)
    # Quantized stepped bed matching `travertine_pools`
    raw_bed = 31.0 * (1.0 - u_riv) - 1.2
    step_bed = np.floor(np.maximum(raw_bed, -1.4) / 3.1) * 3.1
    H = np.where(val_w > 0.001, np.minimum(H, H * (1.0 - val_w) + step_bed * val_w), H)
    trav_mask = 1.0 - EB.smoothstep(rw * 0.5, rw * 1.45, dr)

    return H, sd, sand_mask, karst_mask, trav_mask


def sample_grid(A, spec, X, Z):
    n = A.shape[0]
    fx = np.clip((X + spec['half']) / spec['cell'], 0.0, n - 1.001)
    fz = np.clip((Z + spec['half']) / spec['cell'], 0.0, n - 1.001)
    return ndimage.map_coordinates(A, [fz, fx], order=1, mode='nearest')


class LagoonGround:
    def __init__(self):
        D = P.load()
        E_raw, self.W = P.heights(D)
        # Shift planetary model by -SEA_DATUM_51 (+1500.2 m) so local sea level is 0.0 m
        self.E = E_raw.astype(np.float64) - SEA_DATUM_51
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.TC = P.raster(D, 'tc', 'L').astype(float) - 90.0
        self.TW = P.raster(D, 'tw', 'L').astype(float) - 90.0
        self.rec = build_geomorph_records()

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [PY + Z / M, PX + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    @staticmethod
    def rho(X, Z):
        return np.hypot(X - CORE[0], Z - CORE[1])

    def ring(self, X, Z):
        base = self.base(X, Z)
        rho = self.rho(X, Z)
        reach = rho < R_SEA
        hs = np.full_like(base, np.nan)
        sand_m = np.zeros_like(base)
        karst_m = np.zeros_like(base)
        trav_m = np.zeros_like(base)
        sd_m = np.zeros_like(base)
        if reach.any():
            h_sub, sd_sub, sm_sub, km_sub, tm_sub = eval_krabi_site(X[reach], Z[reach], self.rec)
            hs[reach] = h_sub
            sd_m[reach] = sd_sub
            sand_m[reach] = sm_sub
            karst_m[reach] = km_sub
            trav_m[reach] = tm_sub
        hs0 = np.nan_to_num(hs, nan=1e3)
        sea_k = EB.smoothstep(6.0, -10.0, hs0)
        r1 = R_LAND + (R_SEA - R_LAND) * sea_k
        w = np.where(np.isnan(hs), 0.0, 1.0 - EB.smoothstep(R_FULL, r1, rho))
        H = np.where(w > 0.0, base + (np.nan_to_num(hs) - base) * w, base)
        return H, dict(site=hs, sd=sd_m, sand=sand_m, karst=karst_m, trav=trav_m, w=w, base=base)

    def climate(self, X, Z, H):
        rain = self.model(self.RAIN, X, Z)
        tm = self.model(self.TM, X, Z) + LAPSE * (self.model(self.E, X, Z) - np.maximum(H, SEA))
        return rain, tm


def litho(H, cell, f):
    gz, gx = np.gradient(H, cell)
    sl = np.hypot(gx, gz)
    u = np.full(H.shape, U_HUMUS)
    # Shallow carbonate lagoon floor, beaches & coral-sand tombolos
    u[((H > -8.0) & (H < 2.6) & (sl < 0.35)) | (f['sand'] > 0.35)] = U_SAND
    # Limestone karst pedestals & steep coastal/inland cliffs
    u[(f['karst'] > 0.35) | (sl > 0.55) | (H < -8.0)] = U_KARST
    # Travertine sinter gorge
    u[f['trav'] > 0.35] = U_TRAV
    return u


def bedding(X, Z):
    """Gentle regional NW-to-SE carbonate dip (`nwbay-karst` thick limestone beds)."""
    dip = 0.08
    return np.full_like(X, dip * 0.25), np.full_like(Z, dip * 0.95)


def bake():
    G = LagoonGround()
    rec = G.rec
    out, wets, clims, fields = {}, {}, {}, {}
    coarser = None
    for name, spec in (('wide', WIDE), ('mid', MID), ('near', NEAR)):
        n, X, Z = EB.grid(spec)
        Hh, f = G.ring(X, Z)
        f['X'], f['Z'] = X, Z
        if name == 'wide':
            Hh = ndimage.gaussian_filter(Hh, sigma=0.80, mode='nearest')
        else:
            cspec, cH = coarser
            band = 160.0 if name == 'near' else 640.0
            edge = np.maximum(np.abs(X), np.abs(Z))
            w = EB.smoothstep(spec['half'] - band, spec['half'] - cspec['cell'], edge)
            Hh = Hh * (1.0 - w) + sample_grid(cH.astype(float), cspec, X, Z) * w
        coarser = (spec, Hh)
        out[name] = (spec, n, Hh.astype(np.float32))
        fields[name] = f
        if name != 'wide':
            wet = np.where(Hh <= SEA, 1.0, 0.88 * (1.0 - EB.smoothstep(0.25, 3.8, Hh)))
            wet = np.maximum(wet, 0.92 * f['trav'])
            wets[name] = np.clip(np.round(wet * 255.0), 0, 255).astype(np.uint8)

        rain, tm = G.climate(X, Z, Hh)
        c = np.zeros(Hh.shape + (10,), np.uint8)
        c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
        c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
        lu = litho(Hh, spec['cell'], f)
        c[..., 2] = np.clip(np.round(lu * 255.0), 0, 255)
        sig = max(0.6, 48.0 / spec['cell'])
        rgb = np.zeros(Hh.shape + (3,))
        lo = 0.0
        for e in PALETTE:
            m_ = (lu >= lo) & (lu < e[0])
            rgb[m_] = e[1:4]
            lo = e[0]
        gx, gz = bedding(X, Z)
        for off, gg in (
            (3, ndimage.gaussian_filter(gx, sig, mode='nearest')),
            (5, ndimage.gaussian_filter(gz, sig, mode='nearest')),
        ):
            c[..., off:off + 2] = (
                np.clip(np.round(gg * 16000.0), -32767, 32767)
                .astype('<i2')
                .view(np.uint8)
                .reshape(Hh.shape + (2,))
            )
        for q in range(3):
            c[..., 7 + q] = np.clip(
                np.round(ndimage.gaussian_filter(rgb[..., q], sig, mode='nearest') * 255.0), 0, 255
            )
        clims[name] = c

    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    wspec, wn, WH = out['wide']
    at = lambda x, z: round(float(sample_grid(NH.astype(float), NEAR, np.array([float(x)]), np.array([float(z)]))[0]), 2)
    z0 = np.array([0.0])
    tm0 = float(G.model(G.TM, z0, z0)[0])
    tc0 = float(G.model(G.TC, z0, z0)[0])
    tw0 = float(G.model(G.TW, z0, z0)[0])
    rain0 = float(G.model(G.RAIN, z0, z0)[0])

    grid = lambda name, nn_, spec, H: {
        'file': name + '.bin', 'n': nn_, 'cell': spec['cell'], 'half': spec['half'],
        'dtype': 'float32le', 'min': round(float(H.min()), 2), 'max': round(float(H.max()), 2),
        'clim': name + '_clim.bin',
    }

    rpts = rec['river_pts']
    rhs = sample_grid(NH.astype(float), NEAR, np.array([p[0] for p in rpts]), np.array([p[1] for p in rpts]))
    river_3d = [[float(p[0]), float(p[1]), round(float(max(h, 0.05)), 2)] for p, h in zip(rpts, rhs)]

    meta = {
        'format': 'krator-esper-ground',
        'version': 2,
        'site': 'ys',
        'from': 'settlements/ys/tools/bake_ys_ground.py',
        'px': [PX, PY],
        'sea_datum_51_m': SEA_DATUM_51,
        'm_per_px': M,
        'datum_m': at(0.0, -145.0),
        'bench_m': 47.9,
        'frame': 'metres east (x) and south (z) of Ys pin (5.1 px 788,741); y metres above Ring Sea datum (-1500.2 m on 5.1); Godot -Z is north',
        'near': dict(grid('near', nn, nspec, NH), wet='near_wet.bin'),
        'mid': dict(grid('mid', mn, mspec, MH), wet='mid_wet.bin'),
        'wide': grid('wide', wn, wspec, WH),
        'region': REGION,
        'layers': LAYERS,
        'far': {'file': REGION + 'height.f32'},
        'litho_palette': PALETTE,
        'mesh': {'diagonal': 'adaptive'},
        'sea': {'level': SEA, 'note': 'Ring Sea and inner Krabi lagoon at local y = 0.0 m'},
        'climate': {
            'rain_mm': round(rain0), 'tm': round(tm0, 1), 'tc': round(tc0, 1), 'tw': round(tw0, 1),
            'pressure_atm': 1.89, 'lapse_c_per_km': LAPSE * 1000.0,
        },
        'lakes': [{
            'id': 'ys.ringsea', 'kind': 'sea', 'level': SEA,
            'depth': round(SEA - float(WH.min()), 1), 'x': 0.0, 'z': 600.0,
            'box': [-FAR_HALF, -FAR_HALF, FAR_HALF, FAR_HALF], 'km2': None,
        }],
        'river': {'id': 'ys.travertine_gorge', 'w': 22.0, 'pts': river_3d},
        'krabi': rec,
    }
    return meta, out, wets, clims, fields, G


def checks(meta, out, fields):
    bad = []
    NH, MH, WH = (out[k][2].astype(float) for k in ('near', 'mid', 'wide'))
    if not (np.isfinite(NH).all() and np.isfinite(MH).all() and np.isfinite(WH).all()):
        bad.append('non-finite heights')

    one = lambda A, spec, x, z: float(sample_grid(A, spec, np.array([float(x)]), np.array([float(z)]))[0])
    kr = meta['krabi']
    # Main market hinge must be dry land (+2.0 .. +7.0 m)
    mm_y = one(NH, NEAR, kr['main_market_hinge']['x'], kr['main_market_hinge']['z'])
    if not (2.0 <= mm_y <= 7.5):
        bad.append(f'main market height {mm_y:.2f} m outside [2.0, 7.5]')

    # Amphitriton mole island must stand above sea level (+1.8 .. +3.8 m)
    amp = kr['amphitriton_island']
    amp_y = one(NH, NEAR, amp['x'], amp['z'])
    if not (1.8 <= amp_y <= 3.8):
        bad.append(f'Amphitriton mole height {amp_y:.2f} m outside [1.8, 3.8]')

    # Shipping channel south of Amphitriton must be deep enough for hexareme/corbita (<= -8.0 m)
    ch_y = one(NH, NEAR, 160.0, 820.0)
    if ch_y > -8.0:
        bad.append(f'shipping channel too shallow ({ch_y:.2f} m > -8.0 m)')

    # Open-to-sea flood connectivity check on mid grid (under -2 m)
    lab, _ = ndimage.label(MH < SEA - 2.0)
    aj = int(round((820.0 + MID['half']) / MID['cell']))
    ai = int(round((160.0 + MID['half']) / MID['cell']))
    lk = lab[aj, ai]
    model_sea = fields['mid']['base'] < -20.0
    open_ok = bool(lk and (model_sea & (lab == lk)).any())
    meta['krabi']['open_to_sea'] = open_ok
    if not open_ok:
        bad.append('inner Krabi lagoon channel does not connect to open Ring Sea at -2 m draught')

    # Near / Mid ring seam tolerance (< 2.0 m)
    t = np.arange(-NEAR['half'] + 2.0, NEAR['half'] - 2.0, 4.0)
    worst = 0.0
    for e in (NEAR['half'] - NEAR['cell'], NEAR['half'] - MID['cell']):
        for xs, zs in ((t, np.full_like(t, e)), (t, np.full_like(t, -e)), (np.full_like(t, e), t), (np.full_like(t, -e), t)):
            worst = max(worst, float(np.abs(sample_grid(NH, NEAR, xs, zs) - sample_grid(MH, MID, xs, zs)).max()))
    meta['seam_near_mid_m'] = round(worst, 3)
    if worst > 2.0:
        bad.append(f'near/mid seam step {worst:.2f} m > 2.0 m')
    return bad


def main(argv):
    meta, out, wets, clims, fields, _ = bake()
    bad = checks(meta, out, fields)
    for b in bad:
        print('FAIL ' + b)

    blob = {'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    for name in ('near', 'mid', 'wide'):
        blob[name + '.bin'] = out[name][2].astype('<f4').tobytes()
        blob[name + '_clim.bin'] = clims[name].tobytes()
        if name in wets:
            blob[name + '_wet.bin'] = wets[name].tobytes()

    out_dir = os.path.join(ROOT, *OUT_REL.split('/'))
    if '--check' in argv:
        stale = [
            k for k, v in blob.items()
            if not os.path.exists(os.path.join(out_dir, k)) or open(os.path.join(out_dir, k), 'rb').read() != v
        ]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)

    os.makedirs(out_dir, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(out_dir, k), 'wb') as f:
            f.write(v)

    kr = meta['krabi']
    print(
        'wrote %s: near %dx%d (%.1f..%.1f m), mid %dx%d (%.1f..%.1f m), wide %dx%d (%.1f..%.1f m); '
        'stacks=%d, hongs=%d, tombolos=%d, travertine_pools=%d, gill_sumps=%d; open_to_sea=%s; seam=%.3f m; '
        'rain=%d mm, tm=%.1f C'
        % (
            OUT_REL,
            meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'],
            meta['mid']['n'], meta['mid']['n'], meta['mid']['min'], meta['mid']['max'],
            meta['wide']['n'], meta['wide']['n'], meta['wide']['min'], meta['wide']['max'],
            len(kr['karst_stacks']), len(kr['hongs']), len(kr['tombolos']),
            len(kr['travertine_pools']), len(kr['gill_sumps']),
            kr['open_to_sea'], meta['seam_near_mid_m'],
            meta['climate']['rain_mm'], meta['climate']['tm'],
        )
    )
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
