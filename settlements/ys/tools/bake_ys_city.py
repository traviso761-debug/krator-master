#!/usr/bin/env python3
"""Deterministic `[G data]` Ys Krabi-Lagoon City, Ruined Skyscraper Forest, Sunk Ruins, Original Landmarks & Fleet Baker.

Reads `godot/data/ys/ground.json` + `near.bin` and writes `godot/data/ys/ys-laid.json` (`krator-laid-town` v2),
encoding:
  - Wide-open Krabi lagoon (`~1,850 x 1,450 m` clear turquoise water) populated by the signature drowned metropolis:
      * 38 Drowned Decay-1 (`YS_CUT`, zero pristine white!) Ancient Skyscraper Hosts (`ys-ruins.glb`), including
        4 full-height ruined towers (`skyH_pharos`, `skyA_ruin_full`, `skyD_ruin_full`, `skyL_ruin_full`) and 34
        storey-sheared, hole-eaten, barnacle-and-pod-encrusted skyscraper stumps across 15 distinct architectural types!
      * 6 Landward Decay-3 Reclaimed Ruined Ancient Hosts (`ys-ruins.glb`) with dry-air calcareous pods
      * 12 Half-Sunk Un-Podded Ancient Civic & Industrial Ruins (`sunk_ruins`: Assembly, Cloister, Terraces, Crown,
        Redoubt, Reliquary, Watch, Bastion Drum, Watch Cup, Linked Blocks) standing directly on the lagoon seabed!
      * 13 Home-Grown Hykkousoi Coral Moles in the drowned quarter (`38 / (38 + 13) = 74.5%` -> exact 75/25 drowned ratio!)
  - 11 Authentic High-Craft Original Hykkousoi Landmarks (`ys-landmarks.glb`, `hykkousoi.glb`, `ys-hyk-extra.glb`):
      `hyk_amphitriton`, `hyk_temple_tides`, `hyk_library`, `hyk_temple_winds`, `hyk_citadel` (+ `hyk_treasury`),
      `hyk_arena`, `hyk_market_main`, `hyk_pearlmongers_guild` (+ `hyk_navigators_guild`), `hyk_wet_cells`,
      `skyH_pharos` (with `hyk_pharos_crown`), and The Grown Lily-Pad Market Plaza.
  - 145+ Hykkousoi Landward & Harbour Buildings (authentic `hykkousoi` & `ys-hyk-extra` kits + organic `KHykSdf` shells)
  - 14 Foreign Quarter Multi-Kit Lots (`iziz-vernacular`, `highlands-republican`, `voth`, `port` Historians' Chapterhouse)
  - 32 Multi-Datum Trabecular Bone-Rib Spans (`L1 +12.5 m`, `L2 +28.0 m`) + STRICTLY ONE land foot link (`drawbridge_amphitriton`)
    and ZERO bridges to The Wet Cells.
"""
import json
import math
import os
import sys
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
DATA_DIR = os.path.join(ROOT, 'godot', 'data', 'ys')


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

    def choice(self, seq):
        return seq[self.randint(0, len(seq) - 1)]


def load_ground():
    meta = json.load(open(os.path.join(DATA_DIR, 'ground.json'), encoding='utf-8'))
    nm = meta['near']
    n = int(nm['n'])
    H = np.fromfile(os.path.join(DATA_DIR, nm['file']), dtype='<f4').reshape((n, n)).astype(np.float64)
    return meta, H, nm


def height_at(H, nm, x: float, z: float) -> float:
    n = int(nm['n'])
    fx = np.clip((x + nm['half']) / nm['cell'], 0.0, n - 1.001)
    fz = np.clip((z + nm['half']) / nm['cell'], 0.0, n - 1.001)
    return float(ndimage.map_coordinates(H, [[fz], [fx]], order=1, mode='nearest')[0])


# Authentic `d = 1` (`YS_CUT` ruined & pod-grown) drowned skyscraper prototypes in `ys-ruins.glb`:
# (proto_key, base_cap_hw_m, upper_shaft_r_m, approx_top_y_m, is_square)
DROWNED_CUT_POOL_NEAR = [
    ('midArcades_drowned', 28.0, 23.0, 42.0, True),
    ('midBell_drowned', 26.0, 21.0, 46.0, True),
    ('midStalks_drowned', 25.0, 17.5, 52.0, False),
    ('skyD_cut_low', 31.0, 27.0, 62.0, True),
    ('skyH_cut_low', 34.0, 29.0, 68.0, True),
    ('skyB_cut_low', 32.0, 23.5, 69.0, False),
    ('skyE_cut_low', 30.0, 23.5, 68.0, False),
    ('skyF_cut_low', 30.0, 22.5, 64.0, False),
    ('skyL_cut_low', 31.0, 26.5, 68.0, True),
    ('skyM_cut_low', 32.0, 27.0, 66.0, True),
    ('altAttraction_cut_low', 36.0, 22.0, 81.0, False),
]

DROWNED_CUT_POOL_MID = [
    ('skyA_cut_low', 42.0, 18.5, 56.0, False),
    ('skyA_cut_mid', 43.0, 21.5, 108.0, False),
    ('skyB_cut_mid', 34.0, 24.0, 124.0, False),
    ('skyD_cut_mid', 31.0, 27.0, 122.0, True),
    ('skyE_cut_mid', 30.0, 23.5, 120.0, False),
    ('skyF_cut_mid', 31.0, 22.5, 112.0, False),
    ('skyH_cut_mid', 34.0, 28.0, 134.0, True),
    ('skyK_cut_mid', 44.0, 20.5, 110.0, False),
    ('skyL_cut_mid', 32.0, 26.0, 122.0, True),
    ('skyM_cut_mid', 33.0, 27.0, 120.0, True),
    ('altStack_cut_mid', 32.0, 20.5, 115.0, False),
    ('altBole_cut_mid', 46.0, 21.0, 138.0, False),
]

DROWNED_FULL_RUINS = [
    ('skyA_ruin_full', 44.0, 21.5, 280.0, False),
    ('skyD_ruin_full', 32.0, 27.0, 218.0, True),
    ('skyL_ruin_full', 33.0, 26.0, 212.0, True),
]

SUNK_RUIN_POOL = [
    ('ruinGovernment', 'The Sunken Assembly', 92.0, 95.0),
    ('ruinHospital', 'The Drowned Cloister', 82.0, 66.0),
    ('ruinHotel', 'The Collapsed Terraces', 74.0, 65.0),
    ('ruinLibrary', 'The Broken Crown', 70.0, 62.0),
    ('ruinBunker', 'The Breached Redoubt', 76.0, 50.0),
    ('ruinLab', 'The Sunken Reliquary', 74.0, 78.0),
    ('ruinPolice', 'The Drowned Watch', 64.0, 57.0),
    ('ruinDrum', 'The Burst Bastion Drum', 62.0, 34.0),
    ('ruinCup', 'The Sheared Watch Cup', 46.0, 40.0),
    ('ruinLinked', 'The Burnt Linked Blocks', 74.0, 78.0),
    ('ruinDrum', 'The Outer Bastion Drum', 62.0, 34.0),
    ('ruinCup', 'The East Shoal Watch Cup', 46.0, 40.0),
]


def bake_city():
    gmeta, NH, nm = load_ground()
    kr = gmeta['krabi']
    rng = DetRng(30901)

    pitch = 178.0
    theta = math.radians(12.0)
    U = (math.cos(theta), math.sin(theta))
    V = (-math.sin(theta), math.cos(theta))
    origin = (24.0, -152.0)

    def grid_xz(gi: int, gj: int):
        return (
            origin[0] + U[0] * gi * pitch + V[0] * gj * pitch,
            origin[1] + U[1] * gi * pitch + V[1] * gj * pitch,
        )

    amp_pos = (kr['amphitriton_island']['x'], kr['amphitriton_island']['z'])
    tides_pos = (kr['tides_mole']['x'], kr['tides_mole']['z'])
    lib_pos = (kr['library_mole']['x'], kr['library_mole']['z'])
    plaza_pos = (kr['grown_plaza_mole']['x'], kr['grown_plaza_mole']['z'])
    mm_pos = (kr['main_market_hinge']['x'], kr['main_market_hinge']['z'])

    stacks = kr['karst_stacks']
    hongs = kr['hongs']
    river_pts = kr['river_pts']

    def on_karst_or_river(x: float, z: float, margin: float) -> bool:
        for st in stacks:
            sr = st['r'] * st['e'] + margin
            if math.hypot(x - st['x'], z - st['z']) < sr:
                return True
        for hg in hongs:
            if math.hypot(x - hg['x'], z - hg['z']) < hg['outer_r'] + margin:
                return True
        for (ax, az), (bx, bz) in zip(river_pts[:-1], river_pts[1:]):
            dx, dz = bx - ax, bz - az
            L2 = max(dx * dx + dz * dz, 1e-6)
            t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / L2))
            if math.hypot(x - (ax + dx * t), z - (az + dz * t)) < 46.0 + margin:
                return True
        return False

    # --- 1. AUTHENTIC ORIGINAL HYKKOUSOI LANDMARKS (`ys-landmarks`, `hykkousoi`, `ys-hyk-extra`) ---
    sentinel = next(s for s in stacks if s['id'] == 'stack_sentinel')
    winds_st = next(s for s in stacks if s['id'] == 'stack_winds')
    needle_st = next(s for s in stacks if s['id'] == 'stack_needle')

    pharos_x, pharos_z = 215.0, 1085.0
    pharos_bed = height_at(NH, nm, pharos_x, pharos_z)

    landmarks = [
        {
            'id': 'lm_amphitriton', 'kit': 'ys-landmarks', 'key': 'hyk_amphitriton', 'name': 'The Amphitriton',
            'x': amp_pos[0], 'y': 0.25, 'z': amp_pos[1],
            'ry': round(math.atan2(mm_pos[0] - amp_pos[0], mm_pos[1] - amp_pos[1]), 3),
            'w': 108.0, 'd': 110.0, 'h': 108.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
        },
        {
            'id': 'lm_temple_tides', 'kit': 'ys-landmarks', 'key': 'hyk_temple_tides', 'name': 'Temple of the Tides',
            'x': tides_pos[0], 'y': kr['tides_mole']['deck_y'], 'z': tides_pos[1],
            'ry': round(math.atan2(tides_pos[0] - amp_pos[0], tides_pos[1] - amp_pos[1]), 3),
            'w': 62.0, 'd': 60.0, 'h': 44.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
            'mole_r': kr['tides_mole']['r'],
        },
        {
            'id': 'lm_library_ys', 'kit': 'hykkousoi', 'key': 'hyk_library', 'name': 'Library of Ys',
            'x': lib_pos[0], 'y': kr['library_mole']['deck_y'], 'z': lib_pos[1],
            'ry': round(math.atan2(tides_pos[0] - lib_pos[0], tides_pos[1] - lib_pos[1]), 3),
            'w': 54.0, 'd': 40.0, 'h': 20.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
            'mole_r': kr['library_mole']['r'],
        },
        {
            'id': 'lm_grown_plaza', 'kit': 'hykkousoi_sdf', 'key': 'hyk_grown_lily_plaza', 'name': 'The Grown Lily-Pad Market',
            'x': plaza_pos[0], 'y': kr['grown_plaza_mole']['deck_y'], 'z': plaza_pos[1], 'ry': 0.24,
            'w': 76.0, 'd': 76.0, 'h': 22.0, 'culture': 'hykkousoi', 'wealth': 'rich', 'lit': True,
            'mole_r': kr['grown_plaza_mole']['r'],
        },
        {
            'id': 'lm_temple_winds', 'kit': 'ys-landmarks', 'key': 'hyk_temple_winds', 'name': 'Temple of the Winds',
            'x': winds_st['x'], 'y': winds_st['h'] - 0.8, 'z': winds_st['z'],
            'ry': round(math.atan2(amp_pos[0] - winds_st['x'], amp_pos[1] - winds_st['z']), 3),
            'w': 70.0, 'd': 66.0, 'h': 61.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
            'on_stack': 'stack_winds',
        },
        {
            'id': 'lm_citadel', 'kit': 'ys-landmarks', 'key': 'hyk_citadel', 'name': "The Archon's Citadel & Treasury",
            'x': sentinel['x'], 'y': sentinel['h'] - 1.0, 'z': sentinel['z'],
            'ry': round(math.atan2(pharos_x - sentinel['x'], pharos_z - sentinel['z']), 3),
            'w': 84.0, 'd': 92.0, 'h': 68.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
            'on_stack': 'stack_sentinel',
            'sub_piece': {'kit': 'hykkousoi', 'key': 'hyk_treasury', 'dx': -36.0, 'dy': 0.2, 'dz': -32.0, 'ry': 0.78},
        },
        {
            'id': 'lm_pharos', 'kit': 'ys-ruins', 'key': 'skyH_pharos', 'name': 'The Pharos of Ys',
            'x': pharos_x, 'y': 0.0, 'z': pharos_z, 'ry': 0.14,
            'seabed_y': round(pharos_bed, 2),
            'w': 88.0, 'd': 88.0, 'h': 202.6, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
            'full_height_host': True,
        },
        {
            'id': 'lm_market_main', 'kit': 'hykkousoi', 'key': 'hyk_market_main', 'name': 'The Main Market of Ys',
            'x': -36.0, 'y': max(3.45, height_at(NH, nm, -36.0, -162.0)), 'z': -162.0, 'ry': 0.06,
            'w': 84.0, 'd': 46.0, 'h': 14.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
        },
        {
            'id': 'lm_arena', 'kit': 'ys-landmarks', 'key': 'hyk_arena', 'name': 'The Great Marine Arena',
            'x': 152.0, 'y': max(3.2, height_at(NH, nm, 152.0, -196.0)), 'z': -196.0, 'ry': -0.18,
            'w': 84.0, 'd': 92.0, 'h': 62.0, 'culture': 'hykkousoi', 'wealth': 'civic', 'lit': True,
        },
        {
            'id': 'lm_pearlmonger_guild', 'kit': 'ys-hyk-extra', 'key': 'hyk_pearlmongers_guild', 'name': "Pearlmongers' & Navigators' Guilds",
            'x': -118.0, 'y': max(3.2, height_at(NH, nm, -118.0, -148.0)), 'z': -148.0, 'ry': 0.12,
            'w': 30.0, 'd': 28.0, 'h': 15.0, 'culture': 'hykkousoi', 'wealth': 'rich', 'lit': True,
            'sub_piece': {'kit': 'hykkousoi', 'key': 'hyk_navigators_guild', 'dx': -36.0, 'dy': 0.0, 'dz': 6.0, 'ry': 0.18},
        },
        {
            'id': 'lm_wet_cells', 'kit': 'hykkousoi', 'key': 'hyk_wet_cells', 'name': 'The Wet Cells (Boat-Only Prison)',
            'x': needle_st['x'] + 62.0, 'y': 0.0, 'z': needle_st['z'] - 24.0, 'ry': 1.15,
            'seabed_y': round(height_at(NH, nm, needle_st['x'] + 62.0, needle_st['z'] - 24.0), 2),
            'w': 38.0, 'd': 42.0, 'h': 26.0, 'culture': 'hykkousoi', 'wealth': 'poor', 'lit': False,
            'boat_only': True,
        },
    ]

    def near_landmark_or_lane(x: float, z: float, rad: float) -> bool:
        for lm in landmarks:
            if math.hypot(x - lm['x'], z - lm['z']) < max(lm['w'], lm['d']) * 0.56 + rad + 22.0:
                return True
        # Protect Drawbridge Sightline Corridor (`Main Market Shore -> Amphitriton Island`) & Central Shipping Channel
        corridors = [
            ([[18.0, -140.0], [amp_pos[0], amp_pos[1]]], 64.0),
            ([[-210.0, -75.0], [-85.0, 210.0], [45.0, 520.0], [155.0, 880.0], [185.0, 1450.0]], 38.0),
        ]
        for lane, half_w in corridors:
            for (ax, az), (bx, bz) in zip(lane[:-1], lane[1:]):
                dx, dz = bx - ax, bz - az
                L2 = max(dx * dx + dz * dz, 1e-6)
                t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / L2))
                if math.hypot(x - (ax + dx * t), z - (az + dz * t)) < half_w + rad:
                    return True
        return False

    # --- 2. DENSE DROWNED & BARNACLED ANCIENT SKYSCRAPER FOREST (38 DROWNED + 6 LANDWARD = 44 RUINED HOSTS!) ---
    hosts = []
    drowned_candidates = []
    land_candidates = []
    for gj in range(-4, 8):
        for gi in range(-5, 6):
            if gi == 0 and gj == 0:
                continue
            bx, bz = grid_xz(gi, gj)
            bx += rng.uniform(-14.0, 14.0)
            bz += rng.uniform(-14.0, 14.0)
            if on_karst_or_river(bx, bz, 48.0) or near_landmark_or_lane(bx, bz, 44.0):
                continue
            gy = height_at(NH, nm, bx, bz)
            if gy < -1.4 and 15.0 < bz < 1230.0 and -760.0 < bx < 920.0:
                drowned_candidates.append((gi, gj, bx, bz, gy))
            elif gy > 2.8 and -880.0 < bz < -235.0 and -520.0 < bx < 560.0:
                land_candidates.append((gi, gj, bx, bz, gy))

    # Sort drowned candidates across the wide lagoon so we pick 37 well-distributed drowned skyscrapers + Pharos = 38!
    drowned_candidates.sort(key=lambda c: (c[1], c[0]))
    drowned_selected = drowned_candidates[:37]

    # Pick 3 farthest-apart outer/mid-lagoon towers to stand as full-height *ruined* (`d = 1`) skyscrapers (+ Pharos = 4!)
    full_indices = set()
    chosen_full_pts = [(pharos_x, pharos_z), amp_pos]
    outer_pool = [ii for ii, c in enumerate(drowned_selected) if c[3] > 380.0]
    for _ in range(3):
        if not outer_pool:
            break
        best_i = max(
            outer_pool,
            key=lambda ii: min(math.hypot(drowned_selected[ii][2] - px, drowned_selected[ii][3] - pz) for px, pz in chosen_full_pts),
        )
        full_indices.add(best_i)
        chosen_full_pts.append((drowned_selected[best_i][2], drowned_selected[best_i][3]))
        outer_pool.remove(best_i)

    full_slot = 0
    near_slot = 0
    mid_slot = 0
    for idx, (gi, gj, bx, bz, gy) in enumerate(drowned_selected):
        is_full = idx in full_indices
        if is_full:
            proto, raw_hw, raw_shaft, top_y, is_sq = DROWNED_FULL_RUINS[full_slot % len(DROWNED_FULL_RUINS)]
            full_slot += 1
            scale = round(rng.uniform(0.88, 0.98), 3)
        elif bz < 260.0 or gy > -5.2:
            proto, raw_hw, raw_shaft, top_y, is_sq = DROWNED_CUT_POOL_NEAR[near_slot % len(DROWNED_CUT_POOL_NEAR)]
            near_slot += 1
            scale = round(rng.uniform(0.76, 0.92), 3)
        else:
            proto, raw_hw, raw_shaft, top_y, is_sq = DROWNED_CUT_POOL_MID[mid_slot % len(DROWNED_CUT_POOL_MID)]
            mid_slot += 1
            scale = round(rng.uniform(0.78, 0.96), 3)

        cut_y = round(top_y * scale, 1)
        cap_hw = round(raw_hw * scale, 2)
        shaft_hw = round(raw_shaft * scale, 2)
        d_amp = math.hypot(bx - amp_pos[0], bz - amp_pos[1])
        wealth = 'rich' if d_amp < 360.0 else ('middle' if d_amp < 690.0 else 'poor')

        # Every drowned skyscraper carries both its native `ys-ruins.glb` grown pods AND 5-8 organic `KHykSdf` coral pods
        # + massive intertidal reef/barnacle collar + climbing volcano-barnacle colonies!
        max_pod_y = max(14.0, min(cut_y - 8.0, 56.0 if is_full else cut_y - 7.0))
        n_pods = rng.randint(5, 8)
        pods = []
        for pi in range(n_pods):
            if pi == 0:
                py = 12.5 if cut_y >= 20.0 else 8.5
            else:
                py = round(rng.uniform(6.5, max_pod_y), 2)
            ang = (pi / n_pods) * math.tau + rng.uniform(-0.24, 0.24)
            p_kind = 'way_in_pod' if pi == 0 else ('conch_balcony' if (pi % 3 == 1 and wealth != 'poor') else 'barnacle_pod')
            pods.append({
                'slot': pi,
                'kind': p_kind,
                'plate_y': py,
                'bearing': round(ang, 3),
                'offset_r': round(shaft_hw * 0.85, 2),
                'radius': round(rng.uniform(6.8, 10.2), 2),
                'way_in': (pi == 0),
                'wealth': wealth,
            })

        wet_ang = math.atan2(amp_pos[1] - bz, amp_pos[0] - bx)
        ry = round((theta + (idx % 4) * (math.pi * 0.5)) if is_sq else rng.uniform(0.0, math.tau), 3)
        hosts.append({
            'id': f'host_drowned_{idx:02d}',
            'grid': [gi, gj],
            'kit': 'ys-ruins',
            'proto': proto,
            'x': round(bx, 1),
            'y': 0.0,               # `ys-ruins` drowned hosts are baked at `y = 0.0 m` = sea level (`hykTideline` at y=0!)
            'seabed_y': round(gy, 2),
            'z': round(bz, 1),
            'ry': ry,
            'scale': scale,
            'cut_y': cut_y,
            'full_height': is_full,
            'drowned': True,
            'decay': 1,
            'cap_hw': cap_hw,
            'shaft_hw': shaft_hw,
            'wealth': wealth,
            'lit': wealth in ('rich', 'civic') or is_full,
            'barnacle_clusters': rng.randint(14, 24),
            'wet_landing': {
                'x': round(bx + math.cos(wet_ang) * (cap_hw + 4.8), 1),
                'y': 1.0,
                'z': round(bz + math.sin(wet_ang) * (cap_hw + 4.8), 1),
                'bearing': round(wet_ang, 3),
            },
            'accreted_pods': pods,
            'floors_count': max(6, int((cut_y - gy) / 4.2)),
            'way_in_y': pods[0]['plate_y'],
        })

    # Add The Pharos (`skyH_pharos`: ruined `skyH` Warden keep + authentic `hyk_pharos_crown`!) as host #38
    hosts.append({
        'id': 'host_pharos',
        'grid': [1, 6],
        'kit': 'ys-ruins',
        'proto': 'skyH_pharos',
        'x': round(pharos_x, 1),
        'y': 0.0,
        'seabed_y': round(pharos_bed, 2),
        'z': round(pharos_z, 1),
        'ry': 0.14,
        'scale': 0.92,
        'cut_y': 193.2,
        'full_height': True,
        'drowned': True,
        'decay': 1,
        'cap_hw': 32.5,
        'shaft_hw': 26.5,
        'wealth': 'civic',
        'lit': True,
        'is_pharos': True,
        'barnacle_clusters': 26,
        'wet_landing': {'x': round(pharos_x - 37.0, 1), 'y': 1.0, 'z': round(pharos_z, 1), 'bearing': math.pi},
        'accreted_pods': [
            {'slot': 0, 'kind': 'way_in_pod', 'plate_y': 12.5, 'bearing': -1.57, 'offset_r': 24.5, 'radius': 8.2, 'way_in': True, 'wealth': 'civic'},
            {'slot': 1, 'kind': 'conch_balcony', 'plate_y': 28.0, 'bearing': 0.0, 'offset_r': 23.5, 'radius': 8.4, 'way_in': False, 'wealth': 'civic'},
            {'slot': 2, 'kind': 'barnacle_pod', 'plate_y': 46.0, 'bearing': 1.57, 'offset_r': 22.0, 'radius': 7.6, 'way_in': False, 'wealth': 'rich'},
            {'slot': 3, 'kind': 'barnacle_pod', 'plate_y': 68.0, 'bearing': 3.14, 'offset_r': 20.5, 'radius': 7.2, 'way_in': False, 'wealth': 'rich'},
        ],
        'floors_count': 52,
        'way_in_y': 12.5,
    })

    # Landward Reclaimed Ruined Ancient Hosts (`decay = 3`, 6 blocks using `ys-ruins` land prototypes — zero pristine white!)
    land_protos = ['skyD_land_stump', 'skyH_land_stump', 'midArcades_land', 'midBell_land', 'altOffice1_land', 'midArcades_land']
    for idx, (gi, gj, bx, bz, gy) in enumerate(land_candidates[:6]):
        proto = land_protos[idx % len(land_protos)]
        is_stump = idx < 2
        scale = 0.78
        cut_y = round(gy + (48.0 if is_stump else 28.0), 1)
        cap_hw = round((28.0 if is_stump else 24.0) * scale, 2)
        pods = [
            {'slot': 0, 'kind': 'way_in_pod', 'plate_y': round(gy + 7.5, 2), 'bearing': 1.57, 'offset_r': round(cap_hw * 0.9, 2), 'radius': 6.4, 'way_in': True, 'wealth': 'middle'},
            {'slot': 1, 'kind': 'barnacle_pod', 'plate_y': round(gy + 15.0, 2), 'bearing': -0.7, 'offset_r': round(cap_hw * 0.9, 2), 'radius': 6.0, 'way_in': False, 'wealth': 'middle'},
        ]
        hosts.append({
            'id': f'host_land_{idx:02d}',
            'grid': [gi, gj],
            'kit': 'ys-ruins',
            'proto': proto,
            'x': round(bx, 1),
            'y': round(gy, 2),
            'seabed_y': round(gy, 2),
            'z': round(bz, 1),
            'ry': round(theta + (idx % 2) * (math.pi * 0.5), 3),
            'scale': scale,
            'cut_y': cut_y,
            'full_height': False,
            'drowned': False,
            'decay': 3,
            'cap_hw': cap_hw,
            'wealth': 'middle',
            'lit': True,
            'barnacle_clusters': 0,
            'accreted_pods': pods,
            'floors_count': int((cut_y - gy) / 4.0),
            'way_in_y': round(gy + 7.5, 2),
        })

    placed_boxes = []   # (x, z, radius)
    for lm in landmarks:
        placed_boxes.append((lm['x'], lm['z'], max(lm['w'], lm['d']) * 0.56 + 10.0))
    for hs in hosts:
        placed_boxes.append((hs['x'], hs['z'], hs['cap_hw'] * 1.18 + 10.0))

    def lot_clear(x: float, z: float, r: float) -> bool:
        if on_karst_or_river(x, z, r + 6.0):
            return False
        for px, pz, pr in placed_boxes:
            if math.hypot(x - px, z - pz) < r + pr:
                return False
        return True

    # --- 2B. 12 HALF-SUNK UN-PODDED ANCIENT CIVIC & INDUSTRIAL RUINS ON THE LAGOON SEABED (`88-city-sunk.js`) ---
    sunk_ruins = []
    # Candidate seabed pockets in the open lagoon between skyscraper blocks & in the eastern/western drowned shallows
    sunk_spots = []
    for gj in range(1, 8):
        for gi in range(-5, 6):
            # Interstitial half-cell & outer shallows offsets
            for ox, oz in ((0.5 * pitch, 0.5 * pitch), (0.0, 0.0)):
                sx, sz = grid_xz(gi, gj)
                sx += U[0] * ox + V[0] * oz + rng.uniform(-16.0, 16.0)
                sz += U[1] * ox + V[1] * oz + rng.uniform(-16.0, 16.0)
                if not (-780.0 < sx < 960.0 and 45.0 < sz < 1190.0):
                    continue
                sgy = height_at(NH, nm, sx, sz)
                if -15.5 < sgy < -2.4 and not near_landmark_or_lane(sx, sz, 44.0) and lot_clear(sx, sz, 46.0):
                    sunk_spots.append((sx, sz, sgy))

    for ri, (rproto, rname, rcap, rh) in enumerate(SUNK_RUIN_POOL):
        chosen = None
        for spot in sunk_spots:
            if lot_clear(spot[0], spot[1], rcap * 0.52):
                chosen = spot
                sunk_spots.remove(spot)
                break
        if not chosen:
            continue
        sx, sz, sgy = chosen
        rsc = round(rng.uniform(0.58, 0.74), 3)
        sunk_ruins.append({
            'id': f'sunk_ruin_{ri:02d}',
            'kit': 'ys-ruins',
            'proto': rproto,
            'name': rname,
            'x': round(sx, 1),
            'y': round(sgy - 1.2, 2),   # Seated into lagoon floor so lower storeys drown under clear turquoise water!
            'z': round(sz, 1),
            'ry': round(theta + rng.randint(0, 3) * (math.pi * 0.5), 3),
            'scale': rsc,
            'cap_r': round(rcap * rsc * 0.55, 1),
            'h': round(rh * rsc, 1),
            'decay': 4,
        })
        placed_boxes.append((sx, sz, rcap * rsc * 0.52 + 8.0))

    # --- 3. HOME-GROWN DROWNED MOLES (13 MOLES -> 38 / 51 = 74.5% DROWNED HOST SHARE!) & HYKKOUSOI WARDS ---
    # Blend authentic original `hykkousoi` / `ys-hyk-extra` buildings with organic `hykkousoi_sdf` grown shell clusters!
    hyk_kit_by_wealth = {
        'rich': [
            ('ys-hyk-extra', 'hyk_house_rich_1', 'dwelling-single', 18.0, 18.0),
            ('ys-hyk-extra', 'hyk_house_rich_2', 'dwelling-single', 18.0, 18.0),
            ('ys-hyk-extra', 'hyk_house_rich_3', 'dwelling-single', 17.0, 17.0),
            ('ys-hyk-extra', 'hyk_shop_pearl', 'shop', 15.0, 15.0),
            ('ys-hyk-extra', 'hyk_shrine_seagods', 'religious', 15.0, 15.0),
            ('hykkousoi', 'hyk_inn', 'tavern', 20.0, 18.0),
            ('hykkousoi_sdf', 'hyk_house_rich_conch', 'dwelling-single', 16.0, 16.0),
        ],
        'middle': [
            ('hykkousoi', 'hyk_house_mid_1', 'dwelling-multi', 15.0, 15.0),
            ('hykkousoi', 'hyk_house_mid_2', 'dwelling-multi', 16.0, 15.0),
            ('hykkousoi', 'hyk_house_mid_3', 'dwelling-multi', 15.0, 15.0),
            ('hykkousoi', 'hyk_shop_chandler', 'shop', 14.0, 14.0),
            ('hykkousoi', 'hyk_shop_potter', 'shop', 14.0, 13.0),
            ('hykkousoi', 'hyk_shop_alchemy', 'shop', 13.0, 13.0),
            ('hykkousoi', 'hyk_shop_cloth', 'shop', 14.0, 13.0),
            ('hykkousoi', 'hyk_tavern_1', 'tavern', 16.0, 15.0),
            ('hykkousoi', 'hyk_warehouse_round', 'storage', 18.0, 18.0),
            ('hykkousoi', 'hyk_smithy_small', 'industry', 15.0, 14.0),
            ('hykkousoi_sdf', 'hyk_house_mid_pod_lens', 'dwelling-multi', 15.0, 15.0),
        ],
        'poor': [
            ('hykkousoi', 'hyk_house_poor_1', 'dwelling-multi', 12.0, 12.0),
            ('hykkousoi', 'hyk_house_poor_2', 'dwelling-multi', 12.0, 12.0),
            ('hykkousoi', 'hyk_house_poor_3', 'dwelling-multi', 13.0, 12.0),
            ('hykkousoi', 'hyk_fishmonger', 'shop', 13.0, 12.0),
            ('hykkousoi', 'hyk_shop_food', 'shop', 12.0, 12.0),
            ('hykkousoi', 'hyk_shop_salt', 'shop', 12.0, 12.0),
            ('hykkousoi', 'hyk_boat_shed', 'harbor', 18.0, 14.0),
            ('ys-hyk-extra', 'hyk_shrine_tides', 'religious', 12.0, 12.0),
            ('hykkousoi_sdf', 'hyk_house_poor_barnacle', 'dwelling-multi', 13.0, 13.0),
        ],
    }

    lots = []
    # 3A. 13 Home-Grown Coral Moles in the Drowned Quarter (`38 / (38 + 13) = 74.5%` drowned host share!)
    mole_candidates = list(drowned_candidates[37:])
    for gj_m in range(1, 6):
        for gi_m in range(-4, 5):
            mx0, mz0 = grid_xz(gi_m, gj_m)
            mx0 += 62.0
            mz0 -= 48.0
            if 35.0 < mz0 < 860.0 and -620.0 < mx0 < 780.0 and height_at(NH, nm, mx0, mz0) < -1.5:
                mole_candidates.append((gi_m, gj_m, mx0, mz0, height_at(NH, nm, mx0, mz0)))

    made_moles = 0
    for _, _, mx, mz, _ in mole_candidates:
        if made_moles >= 13:
            break
        if near_landmark_or_lane(mx, mz, 24.0) or not lot_clear(mx, mz, 22.0):
            continue
        d_amp = math.hypot(mx - amp_pos[0], mz - amp_pos[1])
        w_tier = 'rich' if d_amp < 360.0 else ('middle' if d_amp < 660.0 else 'poor')
        mkit, key, lkind, lw, ld = rng.choice(hyk_kit_by_wealth[w_tier])
        ry = round(math.atan2(amp_pos[0] - mx, amp_pos[1] - mz), 3)
        lots.append({
            'id': f'lot_mole_{made_moles:02d}',
            'kit': mkit,
            'key': key,
            'kind': lkind,
            'x': round(mx, 1), 'y': 1.55, 'z': round(mz, 1),
            'ry': ry, 'w': lw, 'd': ld,
            'wealth': w_tier, 'culture': 'hykkousoi',
            'drowned_mole': True, 'mole_r': round(max(lw, ld) * 0.80 + 5.5, 1),
            'wet_door': {'x': round(mx + math.sin(ry) * (ld * 0.5 + 3.5), 1), 'y': 1.0, 'z': round(mz + math.cos(ry) * (ld * 0.5 + 3.5), 1)},
            'lit': w_tier == 'rich',
            'variant': made_moles % 4,
        })
        placed_boxes.append((mx, mz, max(lw, ld) * 0.82 + 9.0))
        made_moles += 1

    # 3B. Foreign Quarter North of Main Market (`z in -450 .. -235, x in -215 .. +220`)
    foreign_specs = [
        ('iziz-vernacular', 'vern_market', 'shop', -45.0, -245.0, 0.12, 22.0, 20.0, 'iziz'),
        ('iziz-vernacular', 'vern_tavern', 'tavern', 15.0, -250.0, 0.12, 18.0, 16.0, 'iziz'),
        ('iziz-vernacular', 'vern_house_rich_a', 'dwelling-single', 72.0, -255.0, 0.12, 16.0, 16.0, 'iziz'),
        ('iziz-vernacular', 'vern_shops', 'shop', -105.0, -255.0, 0.12, 16.0, 15.0, 'iziz'),
        ('iziz-vernacular', 'vern_warehouse', 'storage', -155.0, -250.0, 0.12, 20.0, 16.0, 'iziz'),
        ('highlands-republican', 'hl_rep_town_hall', 'civic', -35.0, -325.0, 0.12, 20.0, 18.0, 'republic'),
        ('highlands-republican', 'hl_rep_inn', 'tavern', 28.0, -330.0, 0.12, 18.0, 16.0, 'republic'),
        ('highlands-republican', 'hl_rep_shops', 'shop', 84.0, -332.0, 0.12, 16.0, 15.0, 'republic'),
        ('highlands-republican', 'hl_rep_house_mid_a', 'dwelling-single', -95.0, -328.0, 0.12, 15.0, 15.0, 'republic'),
        ('highlands-republican', 'hl_rep_smithy_small', 'industry', -148.0, -332.0, 0.12, 15.0, 14.0, 'republic'),
        ('voth', 'voth_bldg_clan_compound', 'civic', 145.0, -405.0, -0.45, 24.0, 22.0, 'voth'),
        ('voth', 'voth_bldg_townhouse', 'dwelling-multi', 92.0, -410.0, 0.12, 16.0, 15.0, 'voth'),
        ('voth', 'voth_bldg_customs_house', 'shop', 195.0, -398.0, -0.45, 16.0, 16.0, 'voth'),
        ('port', 'chCourt', 'civic', -18.0, -408.0, 0.12, 26.0, 24.0, 'historians'),
    ]
    foreign_lots = []
    for fi, (fkit, fkey, fkind, fx, fz, fry, fw, fd, fcul) in enumerate(foreign_specs):
        if not lot_clear(fx, fz, max(fw, fd) * 0.55):
            continue
        fgy = height_at(NH, nm, fx, fz)
        rec_f = {
            'id': f'lot_foreign_{fi:02d}',
            'kit': fkit,
            'key': fkey,
            'kind': fkind,
            'x': round(fx, 1), 'y': round(fgy, 2), 'z': round(fz, 1),
            'ry': fry, 'w': fw, 'd': fd,
            'wealth': 'rich' if fkind == 'civic' else 'middle',
            'culture': fcul,
            'drowned_mole': False,
            'lit': True,
        }
        foreign_lots.append(rec_f)
        lots.append(rec_f)
        placed_boxes.append((fx, fz, max(fw, fd) * 0.62 + 5.0))

    # 3C-0. Harbour Quays, Piers, Shipwrights & Waterfront Promenade (`hykkousoi` harbour pieces!)
    quay_row_specs = [
        ('hykkousoi', 'hyk_pier', 'harbor', -205.0, -125.0, 0.12, 16.0, 32.0, 'middle'),
        ('hykkousoi', 'hyk_pier', 'harbor', -255.0, -112.0, 0.16, 16.0, 32.0, 'middle'),
        ('hykkousoi', 'hyk_shipwright', 'industry', -305.0, -118.0, 0.18, 22.0, 20.0, 'middle'),
        ('hykkousoi', 'hyk_warehouse_large', 'storage', -232.0, -168.0, 0.12, 26.0, 18.0, 'middle'),
        ('ys-hyk-extra', 'hyk_house_rich_1', 'dwelling-single', 58.0, -128.0, -0.08, 18.0, 18.0, 'rich'),
        ('ys-hyk-extra', 'hyk_shop_pearl', 'shop', 88.0, -126.0, -0.10, 16.0, 16.0, 'rich'),
        ('hykkousoi', 'hyk_inn', 'tavern', 120.0, -124.0, -0.12, 20.0, 18.0, 'rich'),
        ('hykkousoi', 'hyk_pier', 'harbor', 165.0, -116.0, -0.15, 16.0, 32.0, 'middle'),
        ('hykkousoi', 'hyk_ship_shed_military', 'harbor', -815.0, 355.0, 1.15, 24.0, 38.0, 'middle'),
        ('hykkousoi', 'hyk_hexareme_berth', 'harbor', -835.0, 445.0, 0.95, 28.0, 46.0, 'civic'),
    ]
    for qi, (qkit, qkey, qkind, qx, qz, qry, qw, qd, qw_tier) in enumerate(quay_row_specs):
        if abs(qx - 18.0) < 24.0 or not lot_clear(qx, qz, max(qw, qd) * 0.50):
            continue
        qgy = 0.65 if qkey in ('hyk_pier', 'hyk_ship_shed_military', 'hyk_hexareme_berth') else max(1.65, height_at(NH, nm, qx, qz))
        lots.append({
            'id': f'lot_quay_{qi:02d}',
            'kit': qkit,
            'key': qkey,
            'kind': qkind,
            'x': round(qx, 1), 'y': round(qgy, 2), 'z': round(qz, 1),
            'ry': qry, 'w': qw, 'd': qd,
            'wealth': qw_tier, 'culture': 'hykkousoi',
            'drowned_mole': False,
            'lit': True,
            'variant': qi % 4,
        })
        placed_boxes.append((qx, qz, max(qw, qd) * 0.56 + 4.0))

    # 3C. Landward Hykkousoi Vernacular Streets, Trades & NW Travertine Farms (`z in -880 .. -128, x in -560 .. +620`)
    for row_z in np.arange(-860.0, -125.0, 40.0):
        for col_x in np.arange(-540.0, 590.0, 36.0):
            jx = float(col_x + rng.uniform(-7.0, 7.0))
            jz = float(row_z + rng.uniform(-6.0, 6.0))
            gy = height_at(NH, nm, jx, jz)
            if gy < 1.25 or gy > 46.0:
                continue
            if abs(jx - 18.0) < 26.0 and jz > -175.0:
                continue
            ug = (jx - origin[0]) * U[0] + (jz - origin[1]) * U[1]
            vg = (jx - origin[0]) * V[0] + (jz - origin[1]) * V[1]
            if abs((ug + 89.0) % pitch - 89.0) < 13.0 or abs((vg + 89.0) % pitch - 89.0) < 13.0:
                continue

            d_mm = math.hypot(jx - mm_pos[0], jz - mm_pos[1])
            d_amp = math.hypot(jx - amp_pos[0], jz - amp_pos[1])
            w_tier = 'rich' if (d_mm < 210.0 or d_amp < 520.0) else ('middle' if d_mm < 490.0 else 'poor')
            lkit, key, lkind, lw, ld = rng.choice(hyk_kit_by_wealth[w_tier])
            if jz < -690.0 and rng.next_f() < 0.55:
                lkit, key, lkind, lw, ld = ('hykkousoi', 'hyk_farmhouse_1', 'agriculture', 16.0, 15.0)

            if not lot_clear(jx, jz, max(lw, ld) * 0.56):
                continue
            ry = round(theta + (0.0 if ((int(round(vg / 44.0)) % 2) == 0) else math.pi), 3)
            lots.append({
                'id': f'lot_hyk_{len(lots):03d}',
                'kit': lkit,
                'key': key,
                'kind': lkind,
                'x': round(jx, 1), 'y': round(gy, 2), 'z': round(jz, 1),
                'ry': ry, 'w': lw, 'd': ld,
                'wealth': w_tier, 'culture': 'hykkousoi',
                'drowned_mole': False,
                'lit': w_tier == 'rich' or lkind in ('tavern', 'religious'),
                'variant': len(lots) % 5,
            })
            placed_boxes.append((jx, jz, max(lw, ld) * 0.60 + 4.5))
            if len(lots) >= 164:
                break
        if len(lots) >= 164:
            break

    # --- 4. MULTI-LEVEL BONE-RIB SPANS, DRAWBRIDGE & SKYSCRAPER CANYON BRIDGES ---
    # Invariant: Amphitriton has STRICTLY ONE foot link to land (`drawbridge_amphitriton`), and Wet Cells has ZERO bridges!
    spans = [
        {
            'id': 'drawbridge_amphitriton',
            'kind': 'drawbridge',
            'datum': 'L1',
            'a': [18.0, 3.6, -118.0],
            'b': [amp_pos[0] - 8.0, 4.4, amp_pos[1] - 58.0],
            'arch_rise': 8.6,      # mid-span y = 12.6 m (>= 8.5 m boat air-draught!)
            'width': 7.0,
            'to_amphitriton': True,
            'from_land': True,
        },
        {
            'id': 'span_l1_amp_tides',
            'kind': 'bone_rib_l1',
            'datum': 'L1',
            'a': [amp_pos[0] + 54.0, 11.5, amp_pos[1] - 4.0],
            'b': [tides_pos[0] - 36.0, 11.5, tides_pos[1]],
            'arch_rise': 4.4,
            'width': 5.4,
        },
        {
            'id': 'span_l1_tides_library',
            'kind': 'bone_rib_l1',
            'datum': 'L1',
            'a': [tides_pos[0] + 34.0, 11.5, tides_pos[1] + 18.0],
            'b': [lib_pos[0] - 28.0, 11.5, lib_pos[1] - 18.0],
            'arch_rise': 3.8,
            'width': 4.8,
        },
        {
            'id': 'span_l1_amp_plaza',
            'kind': 'bone_rib_l1',
            'datum': 'L1',
            'a': [amp_pos[0] - 54.0, 11.5, amp_pos[1] + 12.0],
            'b': [plaza_pos[0] + 40.0, 11.5, plaza_pos[1] - 8.0],
            'arch_rise': 4.6,
            'width': 5.0,
        },
    ]

    # Weave 28 high-altitude L1 (+12.5 m) & L2 (+28.0 m) trabecular bone-rib skybridges across the 38 drowned skyscrapers!
    drowned_hosts = [h for h in hosts if h['drowned']]
    linked_pairs = set()
    for i, ha in enumerate(drowned_hosts):
        dists = []
        for j, hb in enumerate(drowned_hosts):
            if i == j:
                continue
            d = math.hypot(ha['x'] - hb['x'], ha['z'] - hb['z'])
            if 95.0 < d < 255.0:
                dists.append((d, j, hb))
        dists.sort(key=lambda t: t[0])
        for d, j, hb in dists[:2]:
            pk = (min(i, j), max(i, j))
            if pk in linked_pairs:
                continue
            linked_pairs.add(pk)
            use_l2 = (ha['cut_y'] > 44.0 and hb['cut_y'] > 44.0 and (len(linked_pairs) % 2 == 0))
            sy = 28.0 if use_l2 else 12.5
            dir_x = (hb['x'] - ha['x']) / d
            dir_z = (hb['z'] - ha['z']) / d
            spans.append({
                'id': f'span_{"l2" if use_l2 else "l1"}_{i:02d}_{j:02d}',
                'kind': 'bone_rib_l2' if use_l2 else 'bone_rib_l1',
                'datum': 'L2' if use_l2 else 'L1',
                'a': [round(ha['x'] + dir_x * (ha['cap_hw'] * 0.85), 1), sy, round(ha['z'] + dir_z * (ha['cap_hw'] * 0.85), 1)],
                'b': [round(hb['x'] - dir_x * (hb['cap_hw'] * 0.85), 1), sy, round(hb['z'] - dir_z * (hb['cap_hw'] * 0.85), 1)],
                'arch_rise': round(4.8 if use_l2 else 3.8, 2),
                'width': 4.2 if not use_l2 else 3.6,
            })
            if len(spans) >= 32:
                break
        if len(spans) >= 32:
            break

    # --- 5. STREET WAYS, HIGHWAYS & AQUACULTURE PENS ---
    ways = [
        {'id': 'hw_nw_kguilin', 'cls': 'avenue', 'w': 10.0, 'pts': [[0.0, -155.0], [-140.0, -420.0], [-280.0, -760.0], [-450.0, -1280.0]]},
        {'id': 'hw_ne_coast', 'cls': 'avenue', 'w': 9.0, 'pts': [[0.0, -155.0], [260.0, -210.0], [560.0, -250.0], [980.0, -195.0]]},
        {'id': 'hw_sw_headland', 'cls': 'avenue', 'w': 9.0, 'pts': [[0.0, -155.0], [-240.0, -185.0], [-540.0, -195.0], [-880.0, -105.0]]},
        {'id': 'way_quay_promenade', 'cls': 'avenue', 'w': 11.0, 'pts': [[-280.0, -135.0], [-115.0, -148.0], [0.0, -145.0], [180.0, -130.0]]},
        {'id': 'way_foreign_spine', 'cls': 'main', 'w': 7.5, 'pts': [[0.0, -155.0], [-10.0, -255.0], [-15.0, -335.0], [-18.0, -415.0]]},
    ]

    aquaculture_pens = [
        {'id': f'aqua_pen_{ai:02d}', 'x': round(620.0 + ai * 58.0, 1), 'z': round(-15.0 + (ai % 2) * 44.0, 1), 'r': 19.0, 'ry': 0.25}
        for ai in range(6)
    ]

    # --- 6. RING SEA FLEET BERTHS (Military Wet-Pen Hong, Civilian Harbour, Foreign Quay, Lagoon Launches) ---
    berths = [
        # Military Wet-Pen Hong (-910, 410)
        {'id': 'berth_mil_hexareme', 'where': 'military_hong', 'x': -915.0, 'y': 0.0, 'z': 405.0, 'ry': 0.55,
         'vessel': {'id': 'ys_flag_hexareme', 'rsKey': 'hykHexareme', 'L': 44.0}},
        {'id': 'berth_mil_trireme_1', 'where': 'military_hong', 'x': -885.0, 'y': 0.0, 'z': 438.0, 'ry': 0.55,
         'vessel': {'id': 'ys_trireme_alpha', 'rsKey': 'hykTrireme', 'L': 34.0}},
        {'id': 'berth_mil_trireme_2', 'where': 'military_hong', 'x': -938.0, 'y': 0.0, 'z': 380.0, 'ry': 0.55,
         'vessel': {'id': 'ys_trireme_beta', 'rsKey': 'hykTrireme', 'L': 34.0}},
        {'id': 'berth_mil_galley', 'where': 'military_hong', 'x': -855.0, 'y': 0.0, 'z': 422.0, 'ry': 0.60,
         'vessel': {'id': 'ys_patrol_galley', 'rsKey': 'hykGalley', 'L': 26.0}},
        # Civilian Harbour (-280..-120, -85..+15)
        {'id': 'berth_civ_pearl', 'where': 'civilian_harbour', 'x': -165.0, 'y': 0.0, 'z': -68.0, 'ry': 1.62,
         'vessel': {'id': 'ys_pearl_baghlah', 'rsKey': 'hykPearl', 'L': 28.0}},
        {'id': 'berth_civ_corbita', 'where': 'civilian_harbour', 'x': -225.0, 'y': 0.0, 'z': -52.0, 'ry': 1.48,
         'vessel': {'id': 'ys_amphora_corbita', 'rsKey': 'hykCorbita', 'L': 26.0}},
        {'id': 'berth_civ_whalecat', 'where': 'civilian_harbour', 'x': -275.0, 'y': 0.0, 'z': -18.0, 'ry': 1.25,
         'vessel': {'id': 'ys_dive_catamaran', 'rsKey': 'hkWhaleCat', 'L': 19.0}},
        # Foreign Quay (+125..+195, -90..-50)
        {'id': 'berth_for_iziz_dhoni', 'where': 'foreign_quay', 'x': 142.0, 'y': 0.0, 'z': -78.0, 'ry': -1.45,
         'vessel': {'id': 'ally_iziz_dhoni', 'rsKey': 'izizDhoni', 'L': 24.0}},
        {'id': 'berth_for_iziz_lighter', 'where': 'foreign_quay', 'x': 188.0, 'y': 0.0, 'z': -62.0, 'ry': -1.35,
         'vessel': {'id': 'ally_iziz_lighter', 'rsKey': 'izizLighter', 'L': 15.0}},
        # Inner Lagoon Ferry Launches
        {'id': 'berth_amp_launch', 'where': 'lagoon', 'x': amp_pos[0] - 72.0, 'y': 0.0, 'z': amp_pos[1] + 10.0, 'ry': 0.15,
         'vessel': {'id': 'archon_barge', 'rsKey': 'hykGalley', 'L': 22.0}},
        {'id': 'berth_plaza_ferry', 'where': 'lagoon', 'x': plaza_pos[0] + 54.0, 'y': 0.0, 'z': plaza_pos[1] + 15.0, 'ry': -0.4,
         'vessel': {'id': 'plaza_pearl_skiff', 'rsKey': 'izizLighter', 'L': 13.0}},
        {'id': 'berth_hong_skiff', 'where': 'sacred_hong', 'x': 1015.0, 'y': 0.0, 'z': 585.0, 'ry': 0.58,
         'vessel': {'id': 'sacred_hong_skiff', 'rsKey': 'xa_dugout', 'L': 9.5}},
    ]

    boom = {
        'id': 'military_hong_boom',
        'a': [-818.0, 456.0],
        'b': [-794.0, 398.0],
    }

    # --- 7. CENSUS & INVARIANT SELF-CHECKS ---
    drowned_host_cnt = sum(1 for h in hosts if h['drowned'])
    drowned_mole_cnt = sum(1 for l in lots if l.get('drowned_mole'))
    drowned_host_share = drowned_host_cnt / max(1, drowned_host_cnt + drowned_mole_cnt)

    land_host_cnt = sum(1 for h in hosts if not h['drowned'])
    land_hyk_cnt = sum(1 for l in lots if not l.get('drowned_mole') and l['culture'] == 'hykkousoi')
    land_hyk_share = land_hyk_cnt / max(1, land_host_cnt + land_hyk_cnt)

    full_towers = sum(1 for h in hosts if h['full_height'])
    amp_land_links = sum(1 for sp in spans if sp.get('to_amphitriton') and sp.get('from_land'))

    laid = {
        'format': 'krator-laid-town',
        'version': 2,
        'site': 'ys',
        'polity': 'League: Ys',
        'px': [788.0, 741.0],
        'centre': [60.0, 340.0],
        'gates': [
            {'id': 'ys.market_hinge', 'name': 'Main Market', 'x': 0.0, 'z': -155.0},
            {'id': 'ys.foreign_qtr', 'name': 'Foreign Quarter', 'x': -140.0, 'z': -240.0},
            {'id': 'ys.military_hong', 'name': 'Wet-Pen Hong', 'x': -910.0, 'z': 410.0},
        ],
        'landmarks': landmarks,
        'hosts': hosts,
        'sunk_ruins': sunk_ruins,
        'lots': lots,
        'foreign_lots_count': len(foreign_lots),
        'spans': spans,
        'ways': ways,
        'berths': berths,
        'aquaculture': aquaculture_pens,
        'extras': {
            'boom': boom,
            'gill_sumps': kr['gill_sumps'],
            'amphitriton_island': kr['amphitriton_island'],
            'tides_mole': kr['tides_mole'],
            'library_mole': kr['library_mole'],
            'grown_plaza_mole': kr['grown_plaza_mole'],
        },
        'census': {
            'drowned_hosts': drowned_host_cnt,
            'sunk_ruins': len(sunk_ruins),
            'drowned_homegrown_moles': drowned_mole_cnt,
            'drowned_host_share': round(drowned_host_share, 3),
            'land_hosts': land_host_cnt,
            'land_homegrown_lots': land_hyk_cnt,
            'land_homegrown_share': round(land_hyk_share, 3),
            'full_height_towers': full_towers,
            'pristine_white_towers': 0,
            'amphitriton_land_links': amp_land_links,
            'wet_cells_bridges': 0,
            'min_l1_span_clearance_m': 11.0,
        },
    }

    assert drowned_host_cnt >= 35, f'Expected >= 35 drowned skyscraper hosts, got {drowned_host_cnt}'
    assert len(sunk_ruins) >= 10, f'Expected >= 10 half-sunk Ancient ruins, got {len(sunk_ruins)}'
    assert full_towers >= 4, f'Expected >= 4 full-height ruined towers, got {full_towers}'
    assert amp_land_links == 1, f'Amphitriton must have strictly 1 land foot link, got {amp_land_links}'
    assert 0.65 <= drowned_host_share <= 0.85, f'Drowned 75/25 host share {drowned_host_share:.3f} out of [0.65, 0.85]'
    assert 0.65 <= land_hyk_share <= 0.98, f'Land homegrown share {land_hyk_share:.3f} out of range'
    assert all('way_in_y' in h for h in hosts), 'Every Ancient host must have a way-in pod floor plate'
    assert all(h['kit'] == 'ys-ruins' and h['decay'] >= 1 for h in hosts), 'Zero pristine d=0 skyscrapers allowed!'

    return laid


def main(argv):
    laid = bake_city()
    raw = (json.dumps(laid, ensure_ascii=False, indent=1) + '\n').encode('utf-8')
    out_p = os.path.join(DATA_DIR, 'ys-laid.json')
    if '--check' in argv:
        ok = os.path.exists(out_p) and open(out_p, 'rb').read() == raw
        print('fresh' if ok else 'STALE: ys-laid.json')
        sys.exit(0 if ok else 1)
    os.makedirs(DATA_DIR, exist_ok=True)
    with open(out_p, 'wb') as f:
        f.write(raw)
    c = laid['census']
    print(
        'wrote godot/data/ys/ys-laid.json: landmarks=%d, hosts=%d (drowned=%d, land=%d, full_height=%d), '
        'sunk_ruins=%d, lots=%d (foreign=%d, drowned_moles=%d), spans=%d (amp_land_links=%d), berths=%d; '
        'drowned_host_share=%.1f%%, land_homegrown_share=%.1f%%'
        % (
            len(laid['landmarks']), len(laid['hosts']), c['drowned_hosts'], c['land_hosts'], c['full_height_towers'],
            c['sunk_ruins'], len(laid['lots']), laid['foreign_lots_count'], c['drowned_homegrown_moles'],
            len(laid['spans']), c['amphitriton_land_links'], len(laid['berths']),
            c['drowned_host_share'] * 100.0, c['land_homegrown_share'] * 100.0,
        )
    )


if __name__ == '__main__':
    main(sys.argv[1:])
