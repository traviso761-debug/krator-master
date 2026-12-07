#!/usr/bin/env python3
"""Export the combined Functional Xanadu Sphere biome-polygon open-world slice straight from Scale Model 5.1.

Covers all 6 contiguous biome polygons:
  1. xanadu          (Vale/Lake of Erehwon, Theodiga Cascades, Lake Gihon & Isletas)
  2. opal valley     (Lāitwāl, Rēnbō-Phāl, moonglass & turquoise sinter benches)
  3. Oidong Valley   (Longsong Monastery, Strongbow Great Cataract)
  4. twins           (Twins Pass & high caravan junction)
  5. godshearth      (Prismatic hot springs, travertine terraces, Rare Devisers' camp)
  6. the catch       (Catch basin, oasis stops, Salt al-Bān)

Usage:
  python openworld/xanadu-sphere/tools/export_godot.py [--step 1]

Writes into godot/data/xanadu-sphere/:
  meta.json, height.png (16-bit), wlevel.png (16-bit), water.png, geology.png,
  inside.png, polygons.png, temp.png, rain.png
"""
from __future__ import annotations

import argparse
import base64
import io
import json
import os
import sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path[:0] = [os.path.join(REPO, "tools", "scale-model")]
import smodel.page as P  # noqa: E402
import smodel.geom as G  # noqa: E402

OUT = os.path.join(REPO, "godot", "data", "xanadu-sphere")
KM_PER_PX = 2.0
M_PER_PX = KM_PER_PX * 1000.0
ORIGIN_PX = [960, 1540]

LANDFORMS = ["none", "mesa", "pedestal", "hoodoo", "karst", "evaporite", "breccia", "tor"]

# Exact Scale Model 5.1 biome polygons (index 1..7 in polygons.png)
POLYGONS = [
    ("rmvkkmitffbjk", "xanadu"),
    ("rmw52q8d7prwz", "opal valley"),
    ("rmuklrcae6jb5", "Oidong Valley"),
    ("rmw536m06wlyf", "twins"),
    ("rmw4wou2y1hhc", "godshearth"),
    ("rmvka7icdn1dq", "the catch"),
    ("rmvhighrift100", "High Rift"),
]

# Subregion default visual & dreamlike tuning presets (live-tunable in Godot HUD [T])
SUBREGIONS = [
    {
        "id": "erehwon_vale",
        "name": "Vale & Lake of Erehwon (Super-Atitlan)",
        "poly_idx": 1,
        "center_px": [846, 1502],
        "radius_px": 56,
        "tint": [0.94, 0.90, 1.06],
        "dream_sat": 1.24,
        "alpenglow": 0.42,
        "mist_density": 0.36,
        "water_tint": [0.08, 0.34, 0.56],
        "vibe": "Highest caldera lake ringed by mist-wreathed cones, cherry-blossom & moss gardens, pink-gold alpenglow reflections.",
    },
    {
        "id": "theodiga_cascades",
        "name": "Theodiga Stairstep Terraces & Cascades",
        "poly_idx": 1,
        "center_px": [895, 1546],
        "radius_px": 34,
        "tint": [0.76, 1.08, 0.86],
        "dream_sat": 1.32,
        "alpenglow": 0.25,
        "mist_density": 0.52,
        "water_tint": [0.10, 0.62, 0.58],
        "vibe": "Dramatic stairstep of emerald mountain terraces, turquoise travertine cascade pools, and waterfall cliff-towns.",
    },
    {
        "id": "gihon_basin",
        "name": "Lake Gihon & Isletas (Lower Xanadu)",
        "poly_idx": 1,
        "center_px": [948, 1598],
        "radius_px": 50,
        "tint": [0.96, 0.98, 0.80],
        "dream_sat": 1.20,
        "alpenglow": 0.20,
        "mist_density": 0.28,
        "water_tint": [0.06, 0.40, 0.38],
        "vibe": "Lower, flatter Lake Nicaragua-style basin with emerald volcanic isletas & scarlet bald-cypress wetlands draining west to Lizardmen.",
    },
    {
        "id": "opal_valley",
        "name": "Opal Valley & Laitwal Sinter Benches",
        "poly_idx": 2,
        "center_px": [1028, 1653],
        "radius_px": 48,
        "tint": [0.88, 0.96, 1.12],
        "dream_sat": 1.28,
        "alpenglow": 0.38,
        "mist_density": 0.32,
        "water_tint": [0.14, 0.66, 0.72],
        "vibe": "Luminous moonglass scarp facades, opalescent sinter lakes, and turquoise falls at Renbo-Phal.",
    },
    {
        "id": "oidong_valley",
        "name": "Oidong Valley & Longsong",
        "poly_idx": 3,
        "center_px": [1180, 1620],
        "radius_px": 95,
        "tint": [0.86, 0.94, 0.96],
        "dream_sat": 1.12,
        "alpenglow": 0.48,
        "mist_density": 0.26,
        "water_tint": [0.08, 0.36, 0.48],
        "vibe": "Serene high-walled Himalayan valley from Strongbow's Great Cataract to Longsong Monastery.",
    },
    {
        "id": "high_rift",
        "name": "High Rift (Alpine Rim & Endemic Flora)",
        "poly_idx": 7,
        "center_px": [1345, 1615],
        "radius_px": 110,
        "tint": [0.90, 0.96, 1.04],
        "dream_sat": 1.18,
        "alpenglow": 0.56,
        "mist_density": 0.24,
        "water_tint": [0.10, 0.44, 0.58],
        "vibe": "High-altitude basalt rift rim above Oidong with glacial lakes, alpine rhododendrons, cloud-cedars, and High Rift endemic flora.",
    },
    {
        "id": "twins_pass",
        "name": "Twins Pass & High Junction",
        "poly_idx": 4,
        "center_px": [1018, 1492],
        "radius_px": 54,
        "tint": [1.04, 0.96, 0.84],
        "dream_sat": 1.08,
        "alpenglow": 0.30,
        "mist_density": 0.16,
        "water_tint": [0.14, 0.42, 0.46],
        "vibe": "High alpine-desert saddle linking the Catch caravans down into Xanadu & Oidong.",
    },
    {
        "id": "godshearth",
        "name": "God's Hearth (Prismatic Hot Springs)",
        "poly_idx": 5,
        "center_px": [842, 1412],
        "radius_px": 42,
        "tint": [1.14, 0.88, 1.02],
        "dream_sat": 1.42,
        "alpenglow": 0.45,
        "mist_density": 0.58,
        "water_tint": [0.16, 0.74, 0.68],
        "vibe": "Psychedelic geothermal prismatic pools, mineral sinter rims, steam plumes, and Rare Devisers' expedition rigs.",
    },
    {
        "id": "the_catch",
        "name": "The Catch (Oasis Piedmont & Salt Pans)",
        "poly_idx": 6,
        "center_px": [1085, 1405],
        "radius_px": 100,
        "tint": [1.10, 0.96, 0.76],
        "dream_sat": 1.06,
        "alpenglow": 0.18,
        "mist_density": 0.12,
        "water_tint": [0.18, 0.46, 0.44],
        "vibe": "Warm monsoon-piedmont basin, bajada acacia fans, oasis stops, and Salt al-Ban evaporite pans.",
    },
]

WEATHER = [
    {"id": "clear_dream", "name": "Dreamlike Alpenglow", "note": "Clear luminous air with rose-violet high-peak alpenglow and turquoise lake reflections."},
    {"id": "atitlan_mist", "name": "Erehwon Lake Mist", "note": "Low silver mist ribbons hovering over Lake Erehwon and Theodiga's cascades."},
    {"id": "cataract_rainbow", "name": "Cascade Spray", "note": "Humid sunlit waterfall mist rising from Theodiga, Strongbow, and Opal Valley."},
    {"id": "gihon_monsoon", "name": "Gihon Monsoon", "note": "Warm tropical rain across Lake Gihon's isletas and scarlet bald-cypress marshes."},
    {"id": "godshearth_steam", "name": "Prismatic Steam", "note": "Dense iridescent geothermal steam rolling out of God's Hearth caldera."},
    {"id": "catch_dust", "name": "Catch Karaburan", "note": "Ochre desert dust-haze drifting south from the Catch toward Twins Pass."},
]

# Links from Scale Model settlement names/ids -> playable 1:1 Godot scenes
SCENE_LINKS = {
    "erewhon": "res://erewhon.tscn",
    "phēr": "res://xanadu_lake_town.tscn",
    "grēt-āil": "res://xanadu_lake_town.tscn",
    "qiblai": "res://qiblai.tscn",
    "strongbow": "res://strongbow.tscn",
    "lāitwāl": "res://lightwall.tscn",
    "laitwal": "res://lightwall.tscn",
    "gihon": "res://gihon.tscn",
    "the landing": "res://gihon.tscn",
    "longsong": "res://oidong.tscn",
    "the west watch fort": "res://xanadu_march_post.tscn",
    "the south watch fort": "res://xanadu_march_post.tscn",
    "the beacon": "res://xanadu_march_post.tscn",
    "strongwall": "res://xanadu_march_post.tscn",
}

ROUTES = [
    {"id": "r.erewhon-theodiga-gihon", "name": "Alph Cascade Highway (Erehwon -> Theodiga -> Gihon)", "kind": "highway", "pts": [[841, 1508], [868, 1528], [895, 1546], [925, 1574], [955, 1608]]},
    {"id": "r.gihon-qiblai-strongbow-longsong", "name": "Xanadu-Oidong Trunk (Gihon -> Qiblai -> Strongbow -> Longsong)", "kind": "highway", "pts": [[955, 1608], [922, 1595], [964, 1596], [1001, 1596], [1095, 1608], [1229, 1621]]},
    {"id": "r.gihon-opal", "name": "Opal Valley Road (Gihon -> Renbo-Phal -> Laitwal)", "kind": "road", "pts": [[955, 1608], [988, 1636], [1016, 1655], [1028, 1653]]},
    {"id": "r.erewhon-godshearth-catch", "name": "God's Hearth & Twins Caravan Road (Erehwon -> God's Hearth -> Twins -> Catch)", "kind": "caravan", "pts": [[841, 1508], [839, 1455], [839, 1398], [930, 1440], [1018, 1492], [1080, 1428]]},
    {"id": "r.gihon-lizardmen-drain", "name": "West Rift Drainage Outflow (Lake Gihon -> Lizardmen Frontier)", "kind": "river", "pts": [[955, 1608], [912, 1612], [860, 1600], [805, 1592], [755, 1578]]},
]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--step", type=int, default=1, help="Pixel subsampling step (default 1 = native 2 km/px)")
    args = ap.parse_args()
    step = max(1, int(args.step))

    os.makedirs(OUT, exist_ok=True)
    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    sh = E.shape

    regs_by_id = {r["id"]: r for r in P.regions()}
    regs_by_nm = {r["name"].lower(): r for r in P.regions()}

    poly_idx = np.zeros(sh, dtype=np.uint8)
    inside = np.zeros(sh, dtype=bool)
    for idx, (rid, rname) in enumerate(POLYGONS, start=1):
        rec = regs_by_id.get(rid) or regs_by_nm.get(rname.lower())
        if rec is None:
            raise SystemExit(f"Missing polygon {rid} / {rname}")
        m = G.poly([tuple(pt) for pt in rec["points"]], 1.0, 1.0, sh)
        poly_idx[m] = idx
        inside |= m

    ys_in, xs_in = np.nonzero(inside)
    pad = 16
    x0 = max(0, int(xs_in.min()) - pad)
    x1 = min(sh[1], int(xs_in.max()) + pad + 1)
    y0 = max(0, int(ys_in.min()) - pad)
    y1 = min(sh[0], int(ys_in.max()) + pad + 1)
    box = (x0, y0, x1, y1)

    sub = np.asarray(E, dtype=float)[y0:y1:step, x0:x1:step]
    wsub = np.asarray(whas, dtype=bool)[y0:y1:step, x0:x1:step]
    msub = inside[y0:y1:step, x0:x1:step]
    psub = poly_idx[y0:y1:step, x0:x1:step]
    wl = np.asarray(wlev, dtype=float)[y0:y1:step, x0:x1:step]

    # 1. Sculpt dramatic Lake Atitlán volcanic cones on Erehwon's dry caldera rim
    atitlan_cones = [
        (831.0, 1487.0, 11.5, 2450.0),
        (857.0, 1481.0, 13.0, 2720.0),
        (825.0, 1515.0, 10.5, 2180.0),
        (864.0, 1517.0, 11.0, 2050.0),
    ]
    yy, xx = np.mgrid[0:sub.shape[0], 0:sub.shape[1]].astype(float)
    for cpx, cpy, rad, peak_h in atitlan_cones:
        cx = (cpx - x0) / step
        cy = (cpy - y0) / step
        r_s = rad / step
        dist = np.hypot(xx - cx, yy - cy)
        m_c = (dist < r_s) & (~wsub)
        if m_c.any():
            t = np.clip(1.0 - dist[m_c] / r_s, 0.0, 1.0)
            ridge = 1.0 + 0.12 * np.sin(np.arctan2(yy[m_c] - cy, xx[m_c] - cx) * 5.0)
            sub[m_c] += peak_h * (t ** 1.55) * ridge

    # 2. Pre-bake KCOAST C2 signed coastline distance field & propagated smooth water level (drops Godot startup from 48 s -> ~3 s!)
    from scipy.ndimage import distance_transform_edt, gaussian_filter
    cell_m = M_PER_PX * step
    d_land, idx_w = distance_transform_edt(~wsub, return_indices=True)
    d_water = distance_transform_edt(wsub)
    c_raw = (d_land - d_water) * cell_m
    c_smooth = gaussian_filter(c_raw, sigma=1.15)
    wl_prop = wl[idx_w[0], idx_w[1]]
    wl_smooth = gaussian_filter(wl_prop, sigma=1.0)
    # Enforce KCOAST sign rule cleanly across shoreline transition band
    shore_w = np.clip(1.0 - np.abs(c_smooth) / 2800.0, 0.0, 1.0)
    target_h = np.where(c_smooth >= 0.0, np.maximum(sub, wl_smooth + 6.0 + c_smooth * 0.06), np.minimum(sub, wl_smooth - 18.0 + c_smooth * 0.05))
    sub = sub * (1.0 - shore_w * 0.85) + target_h * (shore_w * 0.85)

    lo = float(np.nanmin(sub))
    hi = float(np.nanmax(sub))
    h16 = np.clip((sub - lo) / max(1.0, hi - lo) * 65535.0, 0, 65535).astype(np.uint16)
    Image.frombytes("I;16", (h16.shape[1], h16.shape[0]), h16.astype("<u2").tobytes()).save(os.path.join(OUT, "height.png"))
    wl16 = np.where(wsub, np.clip((wl - lo) / max(1.0, hi - lo) * 65535.0, 1, 65535), 0).astype(np.uint16)
    Image.frombytes("I;16", (wl16.shape[1], wl16.shape[0]), wl16.astype("<u2").tobytes()).save(os.path.join(OUT, "wlevel.png"))
    wls16 = np.clip((wl_smooth - lo) / max(1.0, hi - lo) * 65535.0, 0, 65535).astype(np.uint16)
    Image.frombytes("I;16", (wls16.shape[1], wls16.shape[0]), wls16.astype("<u2").tobytes()).save(os.path.join(OUT, "wlevel_smooth.png"))
    c_lo, c_hi = -16000.0, 16000.0
    cc16 = np.clip((c_smooth - c_lo) / (c_hi - c_lo) * 65535.0, 0, 65535).astype(np.uint16)
    Image.frombytes("I;16", (cc16.shape[1], cc16.shape[0]), cc16.astype("<u2").tobytes()).save(os.path.join(OUT, "coast_c.png"))
    Image.fromarray((wsub.astype(np.uint8) * 255), mode="L").save(os.path.join(OUT, "water.png"))
    Image.fromarray((msub.astype(np.uint8) * 255), mode="L").save(os.path.join(OUT, "inside.png"))
    Image.fromarray(psub, mode="L").save(os.path.join(OUT, "polygons.png"))

    # Geology landform family raster (matching catch_bowl.py contract)
    gj_path = os.path.join(REPO, "kits", "resources", "data", "geology-gemini.json")
    fam = np.zeros(sub.shape, dtype=np.uint8)
    if os.path.exists(gj_path):
        GJ = json.load(open(gj_path, encoding="utf-8"))
        gw, gh, gcell = int(GJ["grid"]["w"]), int(GJ["grid"]["h"]), float(GJ["grid"]["cell_km"])

        def at(name: str) -> np.ndarray:
            raw = GJ["layers"].get(name)
            if raw is None:
                return np.zeros(sub.shape, dtype=float)
            b = np.frombuffer(base64.b64decode(raw), dtype=np.uint8)
            arr = np.repeat(b[1::2], b[0::2].astype(np.int32) + 1).reshape(gh, gw)
            ys = np.clip((np.arange(y0, y1, step) * KM_PER_PX / gcell).astype(int), 0, gh - 1)
            xs = np.clip((np.arange(x0, x1, step) * KM_PER_PX / gcell).astype(int), 0, gw - 1)
            return arr[np.ix_(ys, xs)].astype(float)

        stone, impact, iron = at("stone"), at("impactite"), at("iron")
        tuff, lime, halite, saltp = at("tuff"), at("limestone"), at("halite"), at("saltpeter")
        gy_, gx_ = np.gradient(sub, 2000.0 * step)
        gslope = np.hypot(gx_, gy_)
        fam[(stone >= 120) & (gslope < 0.14)] = LANDFORMS.index("mesa")
        fam[(iron >= 140) & (stone >= 90) & (gslope < 0.10)] = LANDFORMS.index("pedestal")
        fam[(impact >= 170) & (gslope < 0.30)] = LANDFORMS.index("breccia")
        fam[tuff >= 60] = LANDFORMS.index("hoodoo")
        fam[lime >= 90] = LANDFORMS.index("karst")
        fam[((halite >= 60) | (saltp >= 190)) & (gslope < 0.05)] = LANDFORMS.index("evaporite")
        fam[gslope >= 0.30] = LANDFORMS.index("tor")
        fam[wsub] = 0
    Image.fromarray(fam, mode="L").save(os.path.join(OUT, "geology.png"))
    famcount = {LANDFORMS[i]: int((fam == i).sum()) for i in range(len(LANDFORMS))}

    for key, fname in (("tm", "temp.png"), ("p", "rain.png")):
        raw = D.get(key)
        if isinstance(raw, str):
            im = Image.open(io.BytesIO(base64.b64decode(raw)))
            a = np.asarray(im.convert("L"))
            Image.fromarray(a[y0:y1:step, x0:x1:step].astype(np.uint8), mode="L").save(os.path.join(OUT, fname))

    # Collect all Scale Model settlements inside (or within 8 px of) the 6 polygons
    sites = []
    seen_ids = set()
    for s in P.settlements():
        px = float(s["px"])
        py = float(s["py"])
        ix, iy = int(round(px)), int(round(py))
        if not (x0 <= ix < x1 and y0 <= iy < y1):
            continue
        # Check inside or within 4 px of union mask
        y_lo, y_hi = max(0, iy - 4), min(sh[0], iy + 5)
        x_lo, x_hi = max(0, ix - 4), min(sh[1], ix + 5)
        if not inside[y_lo:y_hi, x_lo:x_hi].any():
            continue
        nm = str(s.get("name", s["id"]))
        nl = nm.lower()
        scene = ""
        for k_s, sc in SCENE_LINKS.items():
            if k_s in nl:
                scene = sc
                break
        pid = int(poly_idx[iy, ix])
        sites.append({
            "id": s["id"],
            "name": nm,
            "type": str(s.get("type", "town")),
            "polity": str(s.get("polity", "")),
            "px": px,
            "py": py,
            "poly_idx": pid,
            "x": round((px - ORIGIN_PX[0]) * M_PER_PX, 1),
            "z": round((py - ORIGIN_PX[1]) * M_PER_PX, 1),
            "m": round(float(E[iy, ix]), 1),
            "scene": scene,
            "notes": str(s.get("notes", ""))[:220],
        })
        seen_ids.add(s["id"])

    # Ensure key canonical landmarks are always present even if pin naming differs
    extras = [
        ("xan_theodiga_cascades", "Theodiga (Cascade Terraces)", "city", "Theodiga Conclave", 895.0, 1546.0, ""),
        ("xan_great_isle", "Grēt-Āil (Great Isle)", "monastery", "Xanadu Sultanate", 852.0, 1492.0, "res://xanadu_lake_town.tscn"),
        ("xan_laitwal", "Lāitwāl (The Light Wall)", "town", "Xanadu Sultanate", 1028.0, 1653.0, "res://lightwall.tscn"),
    ]
    existing_names = {s["name"].lower() for s in sites}
    for sid, nm, typ, pol, px, py, sc in extras:
        if sid not in seen_ids and not any(nm.split()[0].lower() in en for en in existing_names):
            ix, iy = int(round(px)), int(round(py))
            sites.append({
                "id": sid,
                "name": nm,
                "type": typ,
                "polity": pol,
                "px": px,
                "py": py,
                "poly_idx": int(poly_idx[iy, ix]),
                "x": round((px - ORIGIN_PX[0]) * M_PER_PX, 1),
                "z": round((py - ORIGIN_PX[1]) * M_PER_PX, 1),
                "m": round(float(E[iy, ix]), 1),
                "scene": sc,
                "notes": "Canonical Xanadu Sphere landmark.",
            })

    sites.sort(key=lambda r: (r["poly_idx"], r["name"]))

    meta = {
        "region": "xanadu-sphere",
        "title": "Xanadu Sphere — Erehwon, Theodiga, Gihon, Opal Valley, Oidong, Twins, God's Hearth & Catch",
        "scale_model": "5.1e45",
        "box_px": list(box),
        "step": step,
        "m_per_sample": M_PER_PX * step,
        "origin_px": ORIGIN_PX,
        "size": [int(sub.shape[1]), int(sub.shape[0])],
        "km": [round(sub.shape[1] * KM_PER_PX * step), round(sub.shape[0] * KM_PER_PX * step)],
        "height": {"lo": round(lo, 1), "hi": round(hi, 1)},
        "coast_c_range": [c_lo, c_hi],
        "landforms": LANDFORMS,
        "landform_counts": famcount,
        "inside_pct": round(100.0 * float(msub.mean()), 1),
        "origin_offset_m": [(x0 - ORIGIN_PX[0]) * M_PER_PX, (y0 - ORIGIN_PX[1]) * M_PER_PX],
        "polygons": [{"index": i + 1, "id": rid, "name": rnm} for i, (rid, rnm) in enumerate(POLYGONS)],
        "subregions": SUBREGIONS,
        "sites": sites,
        "weather": WEATHER,
        "routes": ROUTES,
        "temp_offset_c": -90,
        "rain_per_byte": 4000.0 / 255.0,
    }
    with open(os.path.join(OUT, "meta.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
        f.write("\n")

    print(
        f"godot/data/xanadu-sphere: {sub.shape[1]} x {sub.shape[0]} samples ({meta['km'][0]} x {meta['km'][1]} km), "
        f"heights {lo:.0f}..{hi:.0f} m, {meta['inside_pct']}% inside 6 polygons, {len(sites)} sites, {len(SUBREGIONS)} subregions"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
