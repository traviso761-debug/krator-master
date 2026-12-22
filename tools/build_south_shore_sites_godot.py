#!/usr/bin/env python3
"""
Godot-native site generator for the 15 Lake Erehwon Island, South-Shore Rim & Opal Valley Sites:
  1. `gret_ail`        (`sgretail0001`, [-235639.1, -65875.2]): Grēṭ-Āil — Order of the Azure Dream Head Monastery & Summit High Kora
  2. `bay_isle`        (`xl.bay-isle`,  [-236681.0, -64986.0]): Bē-Āil — Sultan's Stone-Walled Fishponds & Royal Char-Bagh Pavilion
  3. `west_isle`       (`xl.west-isle`, [-241620.0, -68794.0]): Wesṭ-Āil — Fishermen's Isle off Chāph-Phlēl
  4. `east_isle`       (`xl.east-isle`, [-233440.0, -67061.0]): Lāiṭ-Hāus — East-Channel Reef Bastion, Lighthouse & Customs Islet
  5. `flashing_eye`    (`sflasheye01`,  [-232181.2, -63309.9]): Red Monastery / Order of the Flashing Eye on the East Volcano Lip
  6. `beacon`          (`sbeacon00001`, [-236301.5, -61063.6]): The Beacon / Yellow Monastery & Sultan's Watch Fort over the Rift
  7. `march_west`      (`smarchw0001`,  [-241961.5, -62276.7]): West Watch Fort — Western Scarp Bastion & Frontier Garrison
  8. `march_south`     (`smarchs0001`,  [-237894.1, -60355.0]): South Watch Fort — Gold March Road Fortress
  9. `strongwall`      (`sxan7r1sln`,   [-229923.9, -51224.6]): Strongwall — Master of Mines' Fort
 10. `tempest`         (`stempest0001`, [-232849.9, -53215.8]): House of the Tempest — Violet Storm Dzong
 11. `renbo_phal`      (`siridesc0001`, [-218857.1, -50299.2]): Rēnbō-Phāl — Iridescent Order Head Monastery
 12. `opal_ford`       (`sopalford01`,  [-224044.5, -52372.2]): Ōpal-Phōrḍ — River Town Core
 13. `opal_ford_house` (`sopalfordh1`,  [-223720.0, -52060.0]): Ōpal-Phōrḍ — Iridescent Order Lowlands House (OF.HOUSE)
 14. `opal_mines`      (`sjuarjbku0`,   [-216610.0, -49662.0]): Opal Valley Mines — Miners' Village
 15. `opal_adits`      (`sjuarjbku1`,   [-216551.0, -48997.0]): Opal Valley Mines — Twin Black-Opal Adit Haul Yards

Emits `godot/data/south-sites/manifest.json`, `<site>-laid.json`, and localized `<site>-ground.{json,bin}` terrace cuts,
validating every kit prototype against `godot/data/xanadu-lake/kits/*.glb.json`.
"""

import json
import math
import os
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DRAWN_DIR = ROOT / "godot" / "data" / "xanadu-drawn"
KIT_DIR = ROOT / "godot" / "data" / "xanadu-lake" / "kits"
GLOBAL_KIT_DIR = ROOT / "godot" / "data" / "kits"
OUT_DIR = ROOT / "godot" / "data" / "south-sites"
LAKE_LVL = -520.0
PI = math.pi


def smoothstep(e0: float, e1: float, x: float) -> float:
    if abs(e1 - e0) < 1e-9:
        return 1.0 if x >= e1 else 0.0
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


class DrawnGroundSampler:
    def __init__(self) -> None:
        idx = json.loads((DRAWN_DIR / "index.json").read_text(encoding="utf-8"))
        self.t_size = float(idx["tile"]["size"])
        self.nt = int(idx["tile"]["n"])
        self.cell = float(idx["tile"]["cell"])
        self.h0, self.h1 = float(idx["h_range"][0]), float(idx["h_range"][1])
        self._tiles: dict[tuple[int, int], tuple[int, ...]] = {}

    def h(self, sx: float, sz: float) -> float:
        tx = math.floor(sx / self.t_size)
        tz = math.floor(sz / self.t_size)
        key = (tx, tz)
        if key not in self._tiles:
            p = DRAWN_DIR / "tiles" / f"t_{tx}_{tz}_h.z"
            raw = zlib.decompress(p.read_bytes())
            self._tiles[key] = struct.unpack(f"<{self.nt * self.nt}H", raw)
        arr = self._tiles[key]
        fx = (sx - tx * self.t_size) / self.cell
        fz = (sz - tz * self.t_size) / self.cell
        ix = min(self.nt - 2, max(0, int(fx)))
        iz = min(self.nt - 2, max(0, int(fz)))
        ax, az = fx - ix, fz - iz
        nt = self.nt
        h0, span = self.h0, self.h1 - self.h0

        def g(i: int, j: int) -> float:
            return h0 + span * (arr[j * nt + i] / 65535.0)

        return (g(ix, iz) * (1.0 - ax) + g(ix + 1, iz) * ax) * (1.0 - az) + (
            g(ix, iz + 1) * (1.0 - ax) + g(ix + 1, iz + 1) * ax
        ) * az


class KitCatalog:
    def __init__(self, dirs: tuple[Path, ...] | None = None) -> None:
        self.protos: dict[str, dict[str, dict]] = {}
        for d in (dirs if dirs is not None else (KIT_DIR, GLOBAL_KIT_DIR)):
            if not d.exists():
                continue
            for p in sorted(d.glob("*.glb.json")):
                doc = json.loads(p.read_text(encoding="utf-8"))
                kid = doc["kitId"]
                if kid not in self.protos:
                    self.protos[kid] = doc["prototypes"]

    def spec(self, kit: str, key: str, v: int = 0) -> dict:
        if kit not in self.protos:
            raise KeyError(f"Missing kit GLB metadata: {kit}")
        pk = f"{key}#{v}"
        if pk not in self.protos[kit]:
            # Fallback to #0 if higher variant was requested on a 1-variant export
            if f"{key}#0" in self.protos[kit]:
                return self.protos[kit][f"{key}#0"]
            raise KeyError(f"Missing prototype {kit}:{pk}")
        return self.protos[kit][pk]


def make_lot(cat: KitCatalog, lid: str, kit: str, key: str, x: float, z: float, ry: float = 0.0, v: int = 0, **extra) -> dict:
    sp = cat.spec(kit, key, v)
    actual_v = int(sp["v"])
    rec = {
        "id": lid,
        "kit": kit,
        "key": key,
        "v": actual_v,
        "x": round(x, 2),
        "z": round(z, 2),
        "ry": round(ry, 4),
        "w": float(extra.pop("w", sp["w"])),
        "d": float(extra.pop("d", sp["d"])),
        "h": float(extra.pop("h", sp["h"])),
    }
    rec.update(extra)
    return rec


def write_ground_cut(site_id: str, pin_x: float, pin_z: float, half: float, step: float, datum_m: float,
                     fn, mask_zones: list[dict], edge_fade: float = 80.0) -> dict:
    nx = int(round(2.0 * half / step)) + 1
    buf = bytearray(nx * nx * 2)
    idx = 0
    for j in range(nx):
        lz = -half + j * step
        for i in range(nx):
            lx = -half + i * step
            h_abs = fn(lx, lz)
            q = max(-32767, min(32767, int(round((h_abs - datum_m) * 10.0))))
            struct.pack_into("<h", buf, idx * 2, q)
            idx += 1
    meta = {
        "site": site_id,
        "nx": nx,
        "nz": nx,
        "x0": -half,
        "z0": -half,
        "half": half,
        "step": step,
        "datum_m": datum_m,
        "pin_sphere": [pin_x, pin_z],
        "mask_zones": mask_zones,
        "edge_fade": edge_fade,
    }
    (OUT_DIR / f"{site_id}-ground.json").write_text(json.dumps(meta, indent=2), encoding="utf-8", newline="\n")
    (OUT_DIR / f"{site_id}-ground.bin").write_bytes(bytes(buf))
    return meta


# ==============================================================================
# 1. GRĒṬ-ĀIL (`sgretail0001`): Order of the Azure Dream Head Monastery & Summit High Kora
# ==============================================================================
def build_gret_ail(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -235639.1, -65875.2
    half = 620.0
    step = 4.0

    # Terrace levels adapted cleanly to Great Isle's south cove & scarp:
    # Cove water z > +72 (-520.0 m); Cove Wharf bench z = +24..+68 (-517.8 m);
    # Lower Ward bench z = -34..+22 (-512.0 m); Orchard Scarp benches z = -88..-44 (-488 m / -472 m);
    # 4 Stepped Upper Precinct Terraces:
    #   Court     z = -152..-98  -> -454.0 m
    #   Monastery z = -214..-152 -> -450.0 m
    #   Lotus     z = -278..-214 -> -446.0 m
    #   Hall      z = -396..-278 -> -441.0 m
    # Summit High Kora & Station Watch Terrace on NE ridge (cx=+165, cz=-500) -> -396.0 m!
    Y_WHARF = -517.8
    Y_WARD = -512.0
    Y_ORCH0 = -488.0
    Y_ORCH1 = -471.0
    Y_COURT = -454.0
    Y_MON = -450.0
    Y_LOTUS = -446.0
    Y_HALL = -441.0
    Y_SUMMIT = -396.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        # Cove harbour water basin (south of z = +62, x in -115..+155 so boathouse arches sit over deep cove water)
        if lz > 60.0 and -125.0 < lx < 165.0:
            w_cov = (1.0 - smoothstep(130.0, 165.0, abs(lx - 18.0))) * smoothstep(60.0, 76.0, lz) * (1.0 - smoothstep(160.0, 215.0, lz))
            nat = lerp(nat, -523.4, w_cov)
        # Wharf & Lower Ward bench (-165..+215, -98..+68)
        wx_low = 1.0 - smoothstep(175.0, 225.0, abs(lx - 20.0))
        if wx_low > 0.001 and -98.0 <= lz <= 76.0:
            if lz >= 24.0:
                t_sh = smoothstep(56.0, 70.0, lz)
                target = lerp(Y_WHARF, -521.8, t_sh)
                wz = smoothstep(-40.0, -24.0, lz) * (1.0 - smoothstep(66.0, 80.0, lz))
            else:
                t_st = smoothstep(14.0, 28.0, lz)
                target = lerp(Y_WARD, Y_WHARF, t_st)
                wz = smoothstep(-96.0, -88.0, lz) if abs(lx) < 52.0 else smoothstep(-58.0, -48.0, lz)
            nat = lerp(nat, target, wx_low * wz)
        # Scarp Orchard Benches (-145..+145, -96..-52)
        wx_sc = 1.0 - smoothstep(132.0, 170.0, abs(lx))
        if wx_sc > 0.001 and -96.0 <= lz <= -48.0:
            if lz > -68.0:
                target_s = Y_ORCH0
            else:
                target_s = lerp(Y_ORCH1, Y_ORCH0, smoothstep(-72.0, -65.0, lz))
            # Keep central ±48m zigzag stair corridor clear of raised orchard cut so 16m terrain triangles stay below all 3 flights!
            stair_clear = smoothstep(46.0, 58.0, abs(lx)) if lz > -86.0 else 1.0
            w_sc = smoothstep(-96.0, -88.0, lz) * (1.0 - smoothstep(-54.0, -46.0, lz)) * stair_clear
            nat = lerp(nat, target_s, wx_sc * w_sc)
        # Walled Upper Precinct (x in -175..+175, z in -404..-94)
        wx_up = 1.0 - smoothstep(166.0, 206.0, abs(lx))
        if wx_up > 0.001 and -422.0 <= lz <= -84.0:
            if lz >= -151.5:
                tup = Y_COURT
            elif lz >= -213.5:
                tup = lerp(Y_MON, Y_COURT, smoothstep(-151.5, -146.5, lz))
            elif lz >= -277.5:
                tup = lerp(Y_LOTUS, Y_MON, smoothstep(-213.5, -208.5, lz))
            else:
                tup = lerp(Y_HALL, Y_LOTUS, smoothstep(-277.5, -272.5, lz))
            wz_up = smoothstep(-418.0, -396.0, lz) * (1.0 - smoothstep(-95.0, -85.0, lz))
            nat = lerp(nat, tup, wx_up * wz_up)
        # NE Summit High Kora Plateau (center +165, -495, radius ~95 m)
        d_sum = math.hypot((lx - 165.0) / 96.0, (lz + 495.0) / 88.0)
        if d_sum < 1.35:
            nat = lerp(nat, Y_SUMMIT, 1.0 - smoothstep(0.78, 1.32, d_sum))
        return nat

    mask_zones = [
        {"cx": 18.0, "cz": 22.0, "rx": 205.0, "rz": 85.0, "r0": 0.80, "r1": 1.25, "w": 1.0},
        {"cx": 0.0, "cz": -245.0, "rx": 185.0, "rz": 175.0, "r0": 0.84, "r1": 1.24, "w": 1.0},
        {"cx": 165.0, "cz": -495.0, "rx": 102.0, "rz": 94.0, "r0": 0.80, "r1": 1.28, "w": 1.0},
    ]
    write_ground_cut("gret_ail", px, pz, half, step, LAKE_LVL, h_fn, mask_zones, edge_fade=68.0)

    lots: list[dict] = []
    boats: list[dict] = []
    masonry: list[dict] = []
    stairs: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # --- 1A. Cove Wharf & Fishermonks' Haven (z = +26..+96) ---
    put("ad.mole", "azure-dream", "qb_ad_mole", 0.0, 88.0, PI, -519.6)
    boats.append({"id": "ad.barge", "kit": "azure-dream", "key": "qb_ad_barge", "v": 0, "x": 16.0, "z": 92.0, "ry": PI, "y": 0.05})
    put("ad.ghats", "qiblai", "qb_ghats", -44.0, 62.0, 0.0, -519.65)
    for idx_j, jx in enumerate([34.0, 56.0, 78.0]):
        put(f"ad.jetty.{idx_j}", "azure-dream", "qb_ad_jetty", jx, 78.0, PI, -519.65)
    put("ad.boathouse", "azure-dream", "qb_ad_boathouse", 118.0, 56.0, 0.0, -518.6)
    put("ad.fishermonks", "azure-dream", "qb_ad_fishermonks", 104.0, 28.0, 0.0, Y_WHARF)
    put("ad.net_racks", "azure-dream", "qb_ad_racks", 174.0, 44.0, 0.0, Y_WHARF, walk_through=True)
    put("ad.smokehouse.0", "azure-dream", "qb_ad_smokehouse", 156.0, 20.0, 0.0, Y_WHARF)
    put("ad.smokehouse.1", "azure-dream", "qb_ad_smokehouse", 174.0, 20.0, 0.0, Y_WHARF)
    put("ad.net_loft", "xanadu", "xa_warehouse", 190.0, 18.0, -PI * 0.5, Y_WHARF)
    put("ad.ropewalk", "azure-dream", "qb_ad_ropewalk", 92.0, -4.0, 0.0, Y_WARD, walk_through=True)
    put("ad.boatwright.0", "qiblai", "qb_workshop", 44.0, 38.0, 0.0, Y_WHARF)
    put("ad.boatwright.1", "qiblai", "qb_workshop", 62.0, 38.0, 0.0, Y_WHARF)
    put("ad.threshold_chorten", "qiblai", "qb_chorten", 0.0, 44.0, 0.0, Y_WHARF)

    # Fishermonks' dugout fleet drawn up on beach & afloat off jetties
    for i in range(10):
        boats.append({"id": f"ad.dugout.beach.{i}", "kit": "azure-dream", "key": "qb_ad_dugout", "v": 0,
                      "x": round(32.0 + i * 4.8, 2), "z": 63.5, "ry": 0.0, "beached": True})
    for i, jx in enumerate([31.0, 37.0, 53.0, 59.0, 75.0, 81.0]):
        boats.append({"id": f"ad.dugout.water.{i}", "kit": "azure-dream", "key": "qb_ad_dugout", "v": 0,
                      "x": jx, "z": round(84.0 + (i % 2) * 5.0, 2), "ry": 0.12 * (i - 2), "y": -0.05})

    # --- 1B. Lower Ward (Pilgrims' Hostels, Hall of Fasting, Waiting Garden, Farm & Lay Rows) ---
    put("ad.ferry_house", "qiblai", "qb_hostel", -36.0, 32.0, 0.0, Y_WHARF)
    for i, (hx, hz) in enumerate([(-82.0, 12.0), (-82.0, -14.0), (-124.0, 12.0), (-124.0, -14.0)]):
        put(f"ad.hostel.{i}", "qiblai", "qb_hostel", hx, hz, PI * 0.5, Y_WARD)
    put("ad.hall_of_fasting", "qiblai", "qb_college", -44.0, -14.0, 0.0, Y_WARD)
    put("ad.granary", "qiblai", "qb_granary", 38.0, -18.0, 0.0, Y_WARD)
    put("ad.dairy.0", "qiblai", "qb_workshop", 58.0, -18.0, 0.0, Y_WARD)
    put("ad.dairy.1", "qiblai", "qb_workshop", 76.0, -18.0, 0.0, Y_WARD)
    for i in range(5):
        put(f"ad.lay.{i}", "qiblai", "qb_row_poor", 112.0 + i * 8.2, -22.0, 0.0, Y_WARD)

    # Waiting Garden (tileable 8 m xanadu-garden court in Lower Ward)
    for gx_i, gx in enumerate([-16.0, -8.0]):
        for gz_i, gz in enumerate([-18.0, -10.0]):
            gkey = "xa_lily_pond" if (gx_i + gz_i) % 2 == 0 else "xa_garden_walk"
            lots.append(make_lot(cat, f"ad.wait_g.{gx_i}.{gz_i}", "xanadu-garden", gkey, gx, gz, 0.0,
                                 y=Y_WARD + 0.08, y_mode="abs", garden=True))

    # Wharf-to-Lower-Ward axial stair + Lower Gate & Stair of Lowered Eyes up the scarp!
    stairs.append({"a": [0.0, 30.0], "b": [0.0, 16.0], "y0": Y_WHARF, "y1": Y_WARD, "w": 6.4})
    put("ad.lower_gate", "qiblai", "qb_gate_temple", 0.0, -28.0, 0.0, Y_WARD, gate=True)
    for s_ch in [-1.0, 1.0]:
        put(f"ad.stair_chorten.{int(s_ch)}", "qiblai", "qb_chorten", s_ch * 16.0, -28.0, 0.0, Y_WARD)

    # Zigzag Stair of Lowered Eyes climbing scarp (-512 -> -488 -> -471 -> -454): each flight meets the exact outer edge of its stone landing!
    masonry.append({"x": 0.0, "z": -30.0, "w": 12.0, "d": 16.0, "y0": Y_WARD - 4.0, "y1": Y_WARD + 0.05, "mat": "flagstone"})
    masonry.append({"x": 36.0, "z": -53.0, "w": 16.0, "d": 14.0, "y0": Y_ORCH0 - 10.0, "y1": Y_ORCH0, "mat": "flagstone"})
    masonry.append({"x": -36.0, "z": -74.0, "w": 16.0, "d": 14.0, "y0": Y_ORCH1 - 10.0, "y1": Y_ORCH1, "mat": "flagstone"})
    masonry.append({"x": 0.0, "z": -102.0, "w": 14.0, "d": 18.0, "y0": Y_COURT - 8.0, "y1": Y_COURT + 0.05, "mat": "flagstone"})
    stairs.append({"a": [0.0, -38.0], "b": [28.2, -50.5], "y0": Y_WARD + 0.05, "y1": Y_ORCH0, "w": 5.4})
    stairs.append({"a": [28.2, -55.5], "b": [-28.2, -71.5], "y0": Y_ORCH0, "y1": Y_ORCH1, "w": 5.4})
    stairs.append({"a": [-28.2, -76.5], "b": [0.0, -93.0], "y0": Y_ORCH1, "y1": Y_COURT + 0.05, "w": 5.6})

    # Terraced Orchards (Apricot & Persimmon) & Bee-Walls flanking the Stair of Lowered Eyes
    for side, s_tag in [(-1.0, "west"), (1.0, "east")]:
        put(f"ad.orchard.{s_tag}.0", "azure-dream", "qb_ad_orchard", side * 78.0, -53.0, 0.0, Y_ORCH0, walk_through=True)
        put(f"ad.orchard.{s_tag}.1", "azure-dream", "qb_ad_orchard", side * 78.0, -76.0, 0.0, Y_ORCH1, walk_through=True)
        for hi_i, hx in enumerate([58.0, 78.0, 98.0]):
            put(f"ad.hives.{s_tag}.{hi_i}", "azure-dream", "qb_ad_hives", side * hx, -61.0, 0.0, Y_ORCH0, walk_through=True)

    # --- 1C. Walled Upper Precinct across 4 Stepped Terraces ---
    # Retaining stone terrace faces across x = -164..+164 (with stair notches)
    for tz, ty_lo, ty_hi, gaps in [(-96.0, Y_ORCH1 - 4.0, Y_COURT, [0.0]),
                                   (-151.0, Y_COURT - 1.0, Y_MON, [-46.0, 46.0]),
                                   (-213.0, Y_MON - 1.0, Y_LOTUS, [-46.0, 46.0]),
                                   (-277.0, Y_LOTUS - 1.0, Y_HALL, [0.0])]:
        pts_x = [-162.0]
        for gx_n in sorted(gaps):
            pts_x.extend([gx_n - 4.5, gx_n + 4.5])
        pts_x.append(162.0)
        for k_s in range(0, len(pts_x), 2):
            seg_x0, seg_x1 = pts_x[k_s], pts_x[k_s + 1]
            if seg_x1 - seg_x0 > 4.0:
                masonry.append({
                    "x": round((seg_x0 + seg_x1) * 0.5, 2), "z": tz,
                    "w": round(seg_x1 - seg_x0, 2), "d": 2.6,
                    "y0": ty_lo, "y1": ty_hi, "batter": 0.08, "mat": "terrace_stone",
                })
    for side_st in [-1.0, 1.0]:
        stairs.append({"a": [side_st * 46.0, -141.0], "b": [side_st * 46.0, -153.0], "y0": Y_COURT, "y1": Y_MON, "w": 5.4})
        stairs.append({"a": [side_st * 46.0, -203.0], "b": [side_st * 46.0, -215.0], "y0": Y_MON, "y1": Y_LOTUS, "w": 5.4})
    stairs.append({"a": [0.0, -267.0], "b": [0.0, -279.0], "y0": Y_LOTUS, "y1": Y_HALL, "w": 6.0})

    # Terrace 1: Court Terrace (-454.0 m)
    put("ad.blue_gate", "qiblai", "qb_gate_temple", 0.0, -104.0, 0.0, Y_COURT, gate=True)
    put("ad.court_chorten", "qiblai", "qb_chorten", 0.0, -128.0, 0.0, Y_COURT)

    # Terrace 2: Monastery Terrace (-450.0 m)
    put("ad.great_monastery", "qiblai", "qb_monastery", 0.0, -183.0, 0.0, Y_MON)
    put("ad.prismarch_house", "qiblai", "qb_court_house", -82.0, -183.0, PI * 0.5, Y_MON)
    put("ad.novices_college", "qiblai", "qb_college", 82.0, -183.0, -PI * 0.5, Y_MON)

    # Terrace 3: Lotus Terrace (-446.0 m)
    for i, pz_off in enumerate([-234.0, -250.0]):
        put(f"ad.prior_house.{i}", "qiblai", "qb_row_mid", -94.0, pz_off, PI * 0.5, Y_LOTUS)
    put("ad.refectory", "qiblai", "qb_hostel", 94.0, -242.0, -PI * 0.5, Y_LOTUS)
    # 4 Blue Lotus Ponds + tileable Char-Bagh Lotus Gardens either side of the central axis
    for idx_p, (lpx, lpz) in enumerate([(-64.0, -234.0), (-64.0, -254.0), (64.0, -234.0), (64.0, -254.0)]):
        put(f"ad.lotus_pond.{idx_p}", "azure-dream", "qb_ad_lotus_pond", lpx, lpz, 0.0, Y_LOTUS, walk_through=True)
    for side_g, s_lbl in [(-1.0, "w"), (1.0, "e")]:
        for ix, gx in enumerate([side_g * 22.0, side_g * 30.0, side_g * 38.0]):
            for iz, gz in enumerate([-234.0, -242.0, -250.0]):
                gk = "xa_vault_pavilion" if (ix == 1 and iz == 1) else ("xa_lily_pond" if (ix + iz) % 2 == 1 else "xa_star_court")
                lots.append(make_lot(cat, f"ad.lotus_g.{s_lbl}.{ix}.{iz}", "xanadu-garden", gk, gx, gz, 0.0,
                                     y=Y_LOTUS + 0.08, y_mode="abs", garden=True))

    # Monk cell ranges lining West & East precinct walls across Terraces 1-3
    for side_c, s_nm in [(-1.0, "west"), (1.0, "east")]:
        for i in range(10):
            cz = -116.0 - i * 14.5
            cy = Y_COURT if cz > -152.0 else (Y_MON if cz > -214.0 else Y_LOTUS)
            put(f"ad.cells.{s_nm}.{i}", "qiblai", "qb_row_mid", side_c * 142.0, cz,
                PI * 0.5 if side_c < 0 else -PI * 0.5, cy)

    # Terrace 4: Hall of Dreaming Terrace (-441.0 m) + paved flagstone vigil court keeping grass clear of Dream-Turning Cots
    masonry.append({"x": 0.0, "z": -296.0, "w": 52.0, "d": 28.0, "y0": Y_HALL - 1.2, "y1": Y_HALL + 0.04, "mat": "flagstone"})
    put("ad.hall_of_dreaming", "azure-dream", "qb_ad_dream_hall", 0.0, -338.0, 0.0, Y_HALL)
    put("ad.lustral_bath", "qiblai", "qb_bath", 54.0, -310.0, -PI * 0.5, Y_HALL)
    put("ad.cup_house", "azure-dream", "qb_ad_cup_house", 54.0, -336.0, -PI * 0.5, Y_HALL)
    put("ad.waking_range", "azure-dream", "qb_ad_waking", -58.0, -334.0, 0.0, Y_HALL)
    put("ad.readers_court", "xanadu", "xa_garden", -114.0, -312.0, PI * 0.5, Y_HALL, walk_through=True)
    put("ad.dream_keepers", "qiblai", "qb_hostel", -114.0, -368.0, PI * 0.5, Y_HALL)
    for i, sz_off in enumerate([-362.0, -373.0, -384.0]):
        put(f"ad.seven_nights.{i}", "qiblai", "qb_row_mid", 60.0, sz_off, -PI * 0.5, Y_HALL)

    # Upper Precinct Perimeter Walls (`qb_wall` w=30) + Back Dream Gate
    for side_w in [-1.0, 1.0]:
        for wx in [30.0, 60.0, 90.0, 120.0, 148.0]:
            put(f"ad.wall.s.{int(side_w)}.{int(wx)}", "qiblai", "qb_wall", side_w * wx, -99.5, 0.0, Y_COURT)
            put(f"ad.wall.n.{int(side_w)}.{int(wx)}", "qiblai", "qb_wall", side_w * wx, -395.0, PI, Y_HALL)
        for wz in [-115.0, -142.0, -168.0, -198.0, -230.0, -262.0, -295.0, -325.0, -355.0, -382.0]:
            wy = Y_COURT if wz > -152.0 else (Y_MON if wz > -214.0 else (Y_LOTUS if wz > -278.0 else Y_HALL))
            put(f"ad.wall.side.{int(side_w)}.{int(abs(wz))}", "qiblai", "qb_wall", side_w * 162.0, wz,
                side_w * PI * 0.5, wy)
        put(f"ad.corner.s.{int(side_w)}", "qiblai", "qb_wall_corner", side_w * 162.0, -99.5, 0.0, Y_COURT)
        put(f"ad.corner.n.{int(side_w)}", "qiblai", "qb_wall_corner", side_w * 162.0, -395.0, 0.0, Y_HALL)
    put("ad.dream_gate", "qiblai", "qb_gate_temple", 0.0, -395.0, PI, Y_HALL, gate=True)

    # --- 1D. The Dream Road, Relay Lamp & Summit High Kora Terrace (+165, -495, y=-396.0 m) ---
    lots.append(make_lot(cat, "ad.relay_lamp", "azure-dream", "qb_ad_relay_lamp", 68.0, -436.0, 0.45, y_mode="live"))
    lots.append(make_lot(cat, "ad.dream_chorten", "qiblai", "qb_chorten", 96.0, -448.0, -0.45, y_mode="live"))
    put("ad.summit_chorten", "qiblai", "qb_chorten", 165.0, -495.0, 0.0, Y_SUMMIT)
    put("ad.great_wheel", "qiblai", "qb_great_wheel", 165.0, -532.0, 0.0, Y_SUMMIT)
    put("ad.station_watch", "azure-dream", "qb_ad_station_watch", 118.0, -492.0, 0.3, Y_SUMMIT)
    put("ad.summit_shelter", "qiblai", "qb_hostel", 210.0, -504.0, -PI * 0.5, Y_SUMMIT)
    for k in range(8):
        ang = k * (2.0 * PI / 8.0) + 0.38
        wx = 165.0 + 72.0 * math.sin(ang)
        wz = -495.0 + 66.0 * math.cos(ang)
        put(f"ad.wheel_house.{k}", "qiblai", "qb_wheel_house", wx, wz, ang + PI, Y_SUMMIT)

    ways = [
        {"cls": "main", "w": 7.0, "pts": [[0.0, 56.0], [0.0, 32.0], [0.0, 14.0], [0.0, -28.0]]},
        {"cls": "side", "w": 5.5, "pts": [[-136.0, 24.0], [-40.0, 24.0], [40.0, 28.0], [180.0, 28.0]]},
        {"cls": "main", "w": 7.5, "pts": [[0.0, -104.0], [0.0, -150.0]]},
        {"cls": "side", "w": 5.5, "pts": [[0.0, -138.0], [-54.0, -138.0], [-54.0, -162.0], [-54.0, -206.0], [54.0, -206.0]]},
        {"cls": "main", "w": 6.5, "pts": [[54.0, -218.0], [0.0, -222.0], [0.0, -268.0]]},
        {"cls": "main", "w": 7.5, "pts": [[0.0, -282.0], [0.0, -304.0], [-28.0, -320.0], [-28.0, -372.0], [0.0, -395.0]]},
        {"cls": "side", "w": 5.0, "pts": [[0.0, -402.0], [42.0, -424.0], [88.0, -446.0], [134.0, -472.0], [165.0, -495.0]]},
        {"cls": "side", "w": 4.2, "pts": [
            [round(165.0 + 72.0 * math.sin(i * 2.0 * PI / 24.0), 2),
             round(-495.0 + 66.0 * math.cos(i * 2.0 * PI / 24.0), 2)] for i in range(25)
        ]},
    ]

    stations = [
        {"id": "azure_dream_shutter_and_cot", "name": "DreamTurningCot_West", "x": -18.0, "z": -302.0, "y": Y_HALL, "ry": 0.0},
        {"id": "azure_dream_shutter_and_cot", "name": "DreamTurningCot_East", "x": 18.0, "z": -302.0, "y": Y_HALL, "ry": 0.0},
        {"id": "theodiga_great_prayer_wheel", "name": "SummitGreatPrayerWheel", "x": 165.0, "z": -512.0, "y": Y_SUMMIT, "ry": 0.0},
        {"id": "beacon_shutter_searchlight", "name": "StationWatchLamp", "x": 118.0, "z": -476.0, "y": Y_SUMMIT, "ry": 0.3},
    ]

    setpieces = [
        {"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb", "root": "Pilgrim_XanaduCircuitChortenPillar",
         "name": "WharfPilgrimStele", "x": -14.0, "z": 46.0, "y": Y_WHARF, "ry": 0.0, "box": [1.8, 3.2, 1.8]},
        {"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb", "root": "Pilgrim_FestivalBannerPavilion",
         "name": "BlueGateBannerPavilion", "x": 22.0, "z": -116.0, "y": Y_COURT, "ry": -0.3, "box": [3.6, 3.8, 3.6]},
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Longsong_QuietVaultStele",
         "name": "HallOfDreamingSilenceStele", "x": -12.0, "z": -294.0, "y": Y_HALL, "ry": 0.0, "box": [1.6, 2.6, 1.0]},
        {"glb": "res://data/props/trade/tea_chest.glb", "root": "",
         "name": "CupHouseTeaChest", "x": 42.0, "z": -336.0, "y": Y_HALL, "ry": 0.2, "box": [1.1, 0.9, 0.9]},
        {"glb": "res://data/props/trade/stone_honey_jar_crate.glb", "root": "",
         "name": "OrchardHoneyJars", "x": 48.0, "z": -14.0, "y": Y_WARD, "ry": -0.2, "box": [1.1, 0.9, 0.9]},
    ]

    lamps = [
        [-6.0, 48.0, Y_WHARF], [6.0, 48.0, Y_WHARF], [-6.0, -22.0, Y_WARD], [6.0, -22.0, Y_WARD],
        [-8.0, -114.0, Y_COURT], [8.0, -114.0, Y_COURT], [-10.0, -292.0, Y_HALL], [10.0, -292.0, Y_HALL],
        [156.0, -495.0, Y_SUMMIT], [174.0, -495.0, Y_SUMMIT],
    ]
    beacon_lights = [
        {"name": "StationWatchBeacon", "x": 118.0, "y": Y_SUMMIT + 16.5, "z": -492.0, "color": [0.52, 0.78, 1.0], "energy": 3.0, "range": 55.0},
        {"name": "RelayLampBeacon", "x": 68.0, "y_off": 21.0, "z": -436.0, "color": [0.52, 0.78, 1.0], "energy": 2.4, "range": 42.0},
    ]

    return {
        "frame": {
            "key": "gret_ail",
            "table_id": "sgretail0001",
            "name": "Grēṭ-Āil — Order of the Azure Dream",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": LAKE_LVL,
            "centre_local": [0.0, -460.0, -180.0],
            "mount_r": 6500.0,
            "drop_r": 11500.0,
        },
        "lots": lots,
        "boats": boats,
        "masonry": masonry,
        "stairs": stairs,
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 2. BĒ-ĀIL (`bay_isle`): Sultan's Stone-Walled Fishponds & Royal Char-Bagh Pavilion
# ==============================================================================
def build_bay_isle(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -236681.0, -64986.0
    lots: list[dict] = []
    boats: list[dict] = []
    masonry: list[dict] = []

    # Royal Quay on the exact West shoreline (-519.8 m) facing Erehwon's Pleasure Dome Bay
    lots.append(make_lot(cat, "bi.quay", "xanadu", "xa_quay", -145.0, 2.0, -PI * 0.5, y=-518.4, y_mode="abs", walk_through=True))
    masonry.append({"x": -145.0, "z": 2.0, "ry": -PI * 0.5, "w": 24.0, "d": 13.0, "y0": -522.0, "y1": -518.35, "mat": "flagstone"})
    lots.append(make_lot(cat, "bi.ghat", "xanadu", "xa_ghat", 94.0, 52.0, 0.52, y=-519.65, y_mode="abs"))

    # Threshold Light Chorten on the East Point overlooking Erehwon Harbour channel
    lots.append(make_lot(cat, "bi.chorten", "qiblai", "qb_chorten", 118.0, -24.0, 0.0, y_mode="live"))

    # Royal Char-Bagh Visit Pavilion Court on the crown (-24..+24, -20..+20)
    grid_x = [-16.0, -8.0, 0.0, 8.0, 16.0]
    grid_z = [-16.0, -8.0, 0.0, 8.0, 16.0]
    for ix, gx in enumerate(grid_x):
        for iz, gz in enumerate(grid_z):
            if ix == 2 and iz == 2:
                gk = "xa_vault_pavilion"
            elif ix == 2 or iz == 2:
                gk = "xa_rill" if (ix == 2) else "xa_garden_walk"
            elif (ix in (0, 4)) and (iz in (0, 4)):
                gk = "xa_kiosk"
            else:
                gk = "xa_lily_pond" if (ix + iz) % 2 == 0 else "xa_star_court"
            lots.append(make_lot(cat, f"bi.garden.{ix}.{iz}", "xanadu-garden", gk, gx, gz, 0.0, y_mode="live", garden=True))
    lots.append(make_lot(cat, "bi.garden_gate.w", "xanadu-garden", "xa_garden_gate", -22.0, 0.0, -PI * 0.5, y_mode="live", garden=True))
    lots.append(make_lot(cat, "bi.garden_gate.e", "xanadu-garden", "xa_garden_gate", 22.0, 0.0, PI * 0.5, y_mode="live", garden=True))

    # Keepers' Village & Net/Feed Lofts flanking the Royal Garden
    lots.append(make_lot(cat, "bi.keeper_head", "xanadu", "xa_mid_a", -54.0, 22.0, -0.35, y_mode="live"))
    lots.append(make_lot(cat, "bi.keeper.1", "xanadu-atitlan", "xa_atl_middle~free", -76.0, 34.0, -0.25, v=0, y_mode="live"))
    lots.append(make_lot(cat, "bi.keeper.2", "xanadu-atitlan", "xa_atl_poor~free", -64.0, -18.0, 2.8, v=0, y_mode="live"))
    lots.append(make_lot(cat, "bi.keeper.3", "xanadu", "xa_poor_a", 56.0, 18.0, 0.35, y_mode="live"))
    lots.append(make_lot(cat, "bi.net_loft", "xanadu", "xa_net_loft", -96.0, 20.0, 0.3, y_mode="live"))
    lots.append(make_lot(cat, "bi.teahouse", "xanadu", "xa_teahouse", 52.0, -24.0, -0.4, y_mode="live"))
    lots.append(make_lot(cat, "bi.shrine", "xanadu", "xa_wayside_shrine", -34.0, 14.0, 0.0, y_mode="live"))

    # 6 Stone-Walled Fishpond Pens enclosing the north & south shallows (water at -520.0 m; coping walls at -518.95 m!)
    # 3 North Pens along z = -102..-58, x = -96..+72
    def add_pond_wall(x0: float, z0: float, x1: float, z1: float, mat: str = "terrace_stone", w_th: float = 2.2) -> None:
        dx, dz = x1 - x0, z1 - z0
        L = math.hypot(dx, dz)
        ry = math.atan2(dx, dz)
        masonry.append({
            "x": round((x0 + x1) * 0.5, 2), "z": round((z0 + z1) * 0.5, 2),
            "ry": round(ry, 4), "w": w_th, "d": round(L, 2),
            "y0": -523.8, "y1": -518.95, "batter": 0.06, "mat": mat,
        })

    # North 3-pen stone sea-dyke enclosure (x = -84..-32, -32..+20, +20..+72; z = -56 out to -102)
    for px0, px1 in [(-84.0, -32.0), (-32.0, 20.0), (20.0, 72.0)]:
        mid = (px0 + px1) * 0.5
        # Outer sea wall with 3.5 m sluice channel in the middle bridged by a timber/flagstone lintel!
        add_pond_wall(px0, -102.0, mid - 2.0, -102.0, "flagstone", 2.4)
        add_pond_wall(mid + 2.0, -102.0, px1, -102.0, "flagstone", 2.4)
        masonry.append({"x": mid, "z": -102.0, "ry": PI * 0.5, "w": 2.4, "d": 4.8, "y0": -519.45, "y1": -518.92, "mat": "raw_beam"})
        add_pond_wall(px0, -54.0, px0, -102.0, "terrace_stone", 2.2)
    add_pond_wall(72.0, -54.0, 72.0, -102.0, "terrace_stone", 2.2)

    # South 3-pen stone sea-dyke enclosure (x = -78..-26, -26..+26, +26..+78; z = +56 out to +102)
    for px0, px1 in [(-78.0, -26.0), (-26.0, 26.0), (26.0, 78.0)]:
        mid = (px0 + px1) * 0.5
        add_pond_wall(px0, 102.0, mid - 2.0, 102.0, "flagstone", 2.4)
        add_pond_wall(mid + 2.0, 102.0, px1, 102.0, "flagstone", 2.4)
        masonry.append({"x": mid, "z": 102.0, "ry": PI * 0.5, "w": 2.4, "d": 4.8, "y0": -519.45, "y1": -518.92, "mat": "raw_beam"})
        add_pond_wall(px0, 54.0, px0, 102.0, "terrace_stone", 2.2)
    add_pond_wall(78.0, 54.0, 78.0, 102.0, "terrace_stone", 2.2)

    # Royal Launch & Keepers' Dugouts
    boats.append({"id": "bi.royal_launch", "kit": "xanadu", "key": "xa_launch", "v": 0, "x": -160.0, "z": 2.0, "ry": -PI * 0.5, "y": 0.08})
    for i, (bx, bz, bry) in enumerate([(-58.0, -78.0, 0.2), (-6.0, -82.0, -0.3), (46.0, -76.0, 0.4),
                                       (-52.0, 80.0, 2.8), (4.0, 82.0, -2.6), (108.0, 62.0, 0.52)]):
        boats.append({"id": f"bi.dugout.{i}", "kit": "xanadu", "key": "xa_dugout", "v": 0, "x": bx, "z": bz, "ry": bry, "y": 0.06})

    ways = [
        {"cls": "main", "w": 5.0, "pts": [[-136.0, 2.0], [-82.0, 2.0], [-26.0, 0.0]]},
        {"cls": "main", "w": 5.0, "pts": [[26.0, 0.0], [72.0, -10.0], [114.0, -22.0]]},
        {"cls": "side", "w": 4.0, "pts": [[26.0, 0.0], [64.0, 28.0], [88.0, 48.0]]},
        {"cls": "side", "w": 3.5, "pts": [[0.0, -22.0], [0.0, -54.0]]},
        {"cls": "side", "w": 3.5, "pts": [[0.0, 22.0], [0.0, 54.0]]},
    ]

    setpieces = [
        {"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb", "root": "Pilgrim_FestivalBannerPavilion",
         "name": "RoyalFishpondPavilion", "x": 34.0, "z": -12.0, "ry": 0.4, "box": [3.4, 3.6, 3.4]},
    ]
    lamps = [[-26.0, -4.0], [-26.0, 4.0], [26.0, -4.0], [26.0, 4.0], [-136.0, 2.0], [112.0, -20.0]]
    beacon_lights = [
        {"name": "ThresholdLightBeacon", "x": 118.0, "y_off": 8.0, "z": -24.0, "color": [1.0, 0.84, 0.45], "energy": 2.2, "range": 38.0}
    ]

    return {
        "frame": {
            "key": "bay_isle",
            "table_id": "xl.bay-isle",
            "name": "Bē-Āil — The Sultan's Fishponds",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": LAKE_LVL,
            "centre_local": [0.0, -515.0, 0.0],
            "mount_r": 5500.0,
            "drop_r": 9500.0,
        },
        "lots": lots,
        "boats": boats,
        "masonry": masonry,
        "stairs": [],
        "ways": ways,
        "stations": [],
        "setpieces": setpieces,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 3. WESṬ-ĀIL (`west_isle`): Fishermen's Isle off Chāph-Phlēl (`stack`)
# ==============================================================================
def build_west_isle(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -241620.0, -68794.0
    lots: list[dict] = []
    boats: list[dict] = []

    # North-East Cove Quay (at exact -519.6 m shoreline facing stack) & South-West Cove Ghat (-519.8 m shoreline)
    lots.append(make_lot(cat, "wi.quay_ne", "xanadu", "xa_quay", 96.0, -166.0, 2.55, y=-518.4, y_mode="abs", walk_through=True))
    lots.append(make_lot(cat, "wi.ghat_sw", "xanadu", "xa_ghat", -82.0, 144.0, -0.55, y=-519.65, y_mode="abs"))

    # Boatsheds, Net Lofts, Fish Racks & Mat Sheds on the two sheltered coves (seated at exact shoreline!)
    lots.append(make_lot(cat, "wi.boatshed.0", "xanadu", "xa_boatshed", 74.0, -46.0, 1.95, y=-519.1, y_mode="abs"))
    lots.append(make_lot(cat, "wi.boatshed.1", "xanadu", "xa_boatshed", -2.0, 158.0, 0.0, y=-519.1, y_mode="abs"))
    lots.append(make_lot(cat, "wi.racks.0", "xanadu", "xa_fish_racks", 26.0, -116.0, 1.8, y_mode="live", walk_through=True))
    lots.append(make_lot(cat, "wi.racks.1", "xanadu", "xa_fish_racks", 42.0, -104.0, 1.6, y_mode="live", walk_through=True))
    lots.append(make_lot(cat, "wi.racks.2", "xanadu", "xa_fish_racks", -52.0, 110.0, -1.2, y_mode="live", walk_through=True))
    lots.append(make_lot(cat, "wi.net_loft", "xanadu", "xa_net_loft", 18.0, -96.0, 1.57, y_mode="live"))
    lots.append(make_lot(cat, "wi.mat_shed", "xanadu", "xa_mat_shed", -26.0, 92.0, -1.57, y_mode="live"))

    # Crown Wayside Shrine & Teahouse on the -506 m ridge crest, flanked by slope-sunk & mural-painted fishermen's homes
    lots.append(make_lot(cat, "wi.crown_shrine", "xanadu", "xa_wayside_shrine", 8.0, -4.0, -1.57, y_mode="live"))
    lots.append(make_lot(cat, "wi.teahouse", "xanadu", "xa_teahouse", -24.0, -18.0, 1.35, y_mode="live"))

    houses = [
        ("wi.h.0", "xanadu-atitlan", "xa_atl_middle~free+cellar", 18.0, -68.0, 1.45),
        ("wi.h.1", "xanadu-atitlan", "xa_atl_poor~free+cellar", -26.0, -62.0, -1.65),
        ("wi.h.2", "xanadu", "xa_poor_a~cellar", 20.0, -42.0, 1.52),
        ("wi.h.3", "xanadu-atitlan", "xa_atl_poor~free+cellar", -28.0, -40.0, -1.55),
        ("wi.h.4", "xanadu", "xa_mid_a~cellar", 22.0, -14.0, 1.58),
        ("wi.h.5", "xanadu-atitlan", "xa_atl_middle~free+cellar", 18.0, 14.0, 1.62),
        ("wi.h.6", "xanadu", "xa_poor_c~cellar", -28.0, 12.0, -1.50),
        ("wi.h.7", "xanadu-atitlan", "xa_atl_poor~free+cellar", 16.0, 38.0, 1.65),
        ("wi.h.8", "xanadu", "xa_andean_poor~cellar", -28.0, 38.0, -1.48),
        ("wi.h.9", "xanadu-atitlan", "xa_atl_poor~free+cellar", 10.0, 64.0, 1.55),
        ("wi.h.10", "xanadu", "xa_poor_b~cellar", -30.0, 66.0, -1.42),
        ("wi.h.11", "xanadu-atitlan", "xa_atl_poor~free", -10.0, 108.0, -0.35),
    ]
    for hid, hkit, hkey, hx, hz, hry in houses:
        lots.append(make_lot(cat, hid, hkit, hkey, hx, hz, hry, y_mode="live"))

    for i, (bx, bz, bry, beached) in enumerate([
        (108.0, -176.0, 2.5, False), (112.0, -166.0, 2.3, False), (92.0, -180.0, 2.6, False),
        (86.0, -162.0, 2.4, True), (80.0, -158.0, 2.4, True), (86.0, -52.0, 1.9, False),
        (-94.0, 154.0, -0.6, False), (-86.0, 160.0, -0.7, False), (-74.0, 142.0, -0.5, True),
        (-68.0, 146.0, -0.5, True), (-4.0, 170.0, 0.0, False), (78.0, -96.0, 1.5, False),
    ]):
        boats.append({"id": f"wi.dugout.{i}", "kit": "xanadu", "key": "xa_dugout", "v": 0,
                      "x": bx, "z": bz, "ry": bry, "beached": beached, "y": 0.06})

    ways = [
        {"cls": "main", "w": 4.8, "pts": [
            [88.0, -158.0], [54.0, -136.0], [22.0, -112.0], [2.0, -84.0], [-4.0, -44.0], [-4.0, 0.0],
            [-6.0, 44.0], [-14.0, 86.0], [-42.0, 118.0], [-74.0, 138.0]
        ]},
    ]

    return {
        "frame": {
            "key": "west_isle",
            "table_id": "xl.west-isle",
            "name": "Wesṭ-Āil — Fishermen's Isle",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": LAKE_LVL,
            "centre_local": [0.0, -508.0, 0.0],
            "mount_r": 5000.0,
            "drop_r": 9000.0,
        },
        "lots": lots,
        "boats": boats,
        "masonry": [],
        "stairs": [],
        "ways": ways,
        "stations": [],
        "setpieces": [],
        "lamps": [[-2.0, -6.0], [48.0, -136.0], [-48.0, 138.0]],
        "beacon_lights": [],
    }


# ==============================================================================
# 4. LĀIṬ-HĀUS (`east_isle`): East-Channel Reef Bastion, Lighthouse & Customs Islet
# ==============================================================================
def build_east_isle(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -233440.0, -67061.0
    Y_REEF = -516.6

    # Dressed-ashlar stepped reef bastion platform crowning the rocky islet (-28..+28, -28..+26)
    masonry = [
        {"x": 0.0, "z": -2.0, "w": 52.0, "d": 52.0, "y0": -524.5, "y1": Y_REEF, "batter": 0.08, "mat": "terrace_stone"},
        # Breakwater mole protecting the south-east customs landing
        {"x": 22.0, "z": 28.0, "ry": 0.35, "w": 5.5, "d": 28.0, "y0": -525.0, "y1": -518.2, "batter": 0.08, "mat": "terrace_stone"},
    ]
    stairs = [
        {"a": [0.0, 28.0], "b": [0.0, 22.0], "y0": -518.1, "y1": Y_REEF, "w": 5.0},
    ]

    lots = [
        make_lot(cat, "ei.lighthouse", "xanadu", "xa_lighthouse", 0.0, -13.0, 0.0, y=Y_REEF, y_mode="abs"),
        make_lot(cat, "ei.customs", "xanadu", "xa_customs_house", -15.5, 11.0, 0.0, y=Y_REEF, y_mode="abs"),
        make_lot(cat, "ei.keeper", "xanadu", "xa_poor_c", 16.5, 11.0, -PI * 0.5, y=Y_REEF, y_mode="abs"),
        make_lot(cat, "ei.shrine", "xanadu", "xa_wayside_shrine", 17.5, -12.0, 0.0, y=Y_REEF, y_mode="abs"),
        make_lot(cat, "ei.quay", "xanadu", "xa_quay", 0.0, 34.0, 0.0, y=-518.1, y_mode="abs", walk_through=True),
    ]
    masonry.append({"x": 0.0, "z": 32.0, "w": 24.0, "d": 14.0, "y0": -523.0, "y1": -518.05, "mat": "flagstone"})
    boats = [
        {"id": "ei.patrol_launch", "kit": "xanadu", "key": "xa_launch", "v": 0, "x": -10.0, "z": 41.0, "ry": 1.57, "y": 0.08},
        {"id": "ei.barge", "kit": "xanadu", "key": "xa_lake_barge", "v": 0, "x": 11.0, "z": 42.0, "ry": -1.45, "y": 0.08},
        {"id": "ei.dugout.0", "kit": "xanadu", "key": "xa_dugout", "v": 0, "x": 16.0, "z": 34.0, "ry": 0.3, "y": 0.06},
    ]
    setpieces = [
        {"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb", "root": "Pilgrim_SafeConductTollPost",
         "name": "EastChannelCustomsPost", "x": 5.5, "z": 20.0, "y": Y_REEF, "ry": 0.0, "box": [2.2, 3.0, 2.2]},
    ]
    beacon_lights = [
        {"name": "ChannelLighthouseLantern", "x": 0.0, "y": Y_REEF + 32.8, "z": -12.0,
         "color": [1.0, 0.85, 0.48], "energy": 4.5, "range": 95.0}
    ]

    return {
        "frame": {
            "key": "east_isle",
            "table_id": "xl.east-isle",
            "name": "Lāiṭ-Hāus — Channel Lighthouse & Customs Islet",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": LAKE_LVL,
            "centre_local": [0.0, -514.0, 0.0],
            "mount_r": 5500.0,
            "drop_r": 9500.0,
        },
        "lots": lots,
        "boats": boats,
        "masonry": masonry,
        "stairs": stairs,
        "ways": [{"cls": "main", "w": 4.8, "pts": [[0.0, 28.0], [0.0, 2.0]]}],
        "stations": [],
        "setpieces": setpieces,
        "lamps": [[-6.0, 24.0, Y_REEF], [6.0, 24.0, Y_REEF]],
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 5. THE FLASHING EYE / RED MONASTERY (`sflasheye01`): 3-Terrace Lip House & Way of Shrines
# ==============================================================================
def build_flashing_eye(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -232181.2, -63309.9
    half = 360.0
    step = 4.0
    # Natural Lip at z=0 is +47.6 m, rising north (z=-90: +82.4 m, z=-180: +84.2 m), plunging south (z=+90: -5.1 m, z=+270: -77.5 m)
    Y_LIP = 54.0
    Y_MID = 62.0
    Y_UP = 71.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        wx = 1.0 - smoothstep(96.0, 142.0, abs(lx))
        if wx > 0.001 and -182.0 <= lz <= 32.0:
            if lz > 4.0:
                # Crisp Potala cliff drop immediately south of the Lip Range (z = +4..+32)
                cliff_y = lerp(Y_LIP - 26.0, nat, smoothstep(4.0, 32.0, lz))
                t = smoothstep(0.0, 6.0, lz)
                target = lerp(Y_LIP, cliff_y, t)
                wz = 1.0 - smoothstep(18.0, 32.0, lz)
            elif lz >= -45.0:
                target = Y_LIP
                wz = 1.0
            elif lz >= -115.0:
                target = lerp(Y_MID, Y_LIP, smoothstep(-45.5, -40.5, lz))
                wz = 1.0
            else:
                target = lerp(Y_UP, Y_MID, smoothstep(-115.5, -110.5, lz))
                wz = smoothstep(-184.0, -158.0, lz)
            nat = lerp(nat, target, wx * wz)
        return nat

    mask_zones = [
        {"cx": 0.0, "cz": -74.0, "rx": 122.0, "rz": 108.0, "r0": 0.80, "r1": 1.25, "w": 1.0},
    ]
    write_ground_cut("flashing_eye", px, pz, half, step, 54.0, h_fn, mask_zones, edge_fade=64.0)

    lots: list[dict] = []
    masonry: list[dict] = []
    stairs: list[dict] = []
    rope_bridges: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # --- 5A. Lip Terrace (+54.0 m, z = -46..0) ---
    # Lip Range (w=124, d=20, lower 34 m battered masonry plunging down the south cliff face!)
    put("fe.lip_range", "flashing-eye", "qb_fe_lip_range", 0.0, -8.0, 0.0, Y_LIP)
    put("fe.tw_mirror", "flashing-eye", "qb_fe_tower", -68.0, -8.0, 0.0, Y_LIP)
    put("fe.tw_labrang", "flashing-eye", "qb_fe_tower", 68.0, -8.0, 0.0, Y_LIP)
    put("fe.tw_sw", "flashing-eye", "qb_fe_post", -90.0, -4.0, 0.0, Y_LIP)
    put("fe.tw_se", "flashing-eye", "qb_fe_post", 90.0, -4.0, 0.0, Y_LIP)
    put("fe.gate_rift", "flashing-eye", "qb_fe_gate", -80.0, -3.0, 0.0, Y_LIP, walk_through=True)
    # Stone threshold deck under Gate of the Rift bridging the 16m cliff-lip triangle cleanly onto the Lip Terrace
    masonry.append({"x": -80.0, "z": -3.5, "w": 9.6, "d": 14.0, "y0": Y_LIP - 14.0, "y1": Y_LIP + 0.06, "mat": "flagstone"})

    # Heliograph Balcony protruding slightly on the Lip beside the Mirror Tower
    masonry.append({"x": -56.0, "z": 3.5, "w": 8.0, "d": 6.0, "y0": Y_LIP - 16.0, "y1": Y_LIP + 0.2, "batter": 0.08, "mat": "terrace_stone"})

    # --- 5B. Middle Terrace (+62.0 m, z = -114..-46) ---
    for seg_x0, seg_x1 in [(-92.0, -32.0), (-24.0, -5.0), (5.0, 24.0), (32.0, 92.0)]:
        masonry.append({"x": (seg_x0 + seg_x1) * 0.5, "z": -46.0, "w": seg_x1 - seg_x0, "d": 2.6,
                        "y0": Y_LIP - 1.0, "y1": Y_MID, "batter": 0.07, "mat": "terrace_stone"})
    stairs.append({"a": [0.0, -34.0], "b": [0.0, -47.0], "y0": Y_LIP, "y1": Y_MID, "w": 7.0})
    stairs.append({"a": [-28.0, -34.0], "b": [-28.0, -47.0], "y0": Y_LIP, "y1": Y_MID, "w": 3.8})
    stairs.append({"a": [28.0, -34.0], "b": [28.0, -47.0], "y0": Y_LIP, "y1": Y_MID, "w": 3.8})

    put("fe.red_monastery", "flashing-eye", "qb_fe_temple", 0.0, -78.5, 0.0, Y_MID)
    put("fe.novices_court", "flashing-eye", "qb_fe_court", 64.0, -84.0, -PI * 0.5, Y_MID)
    put("fe.chapter_range", "flashing-eye", "qb_fe_range", 39.0, -80.0, -PI * 0.5, Y_MID)
    put("fe.refectory", "flashing-eye", "qb_fe_range", -42.0, -74.0, PI * 0.5, Y_MID)
    put("fe.kitchen", "flashing-eye", "qb_fe_range", -42.0, -98.0, PI * 0.5, Y_MID)
    put("fe.bath", "qiblai", "qb_bath", -72.0, -58.0, 0.0, Y_MID)
    put("fe.mule_gate", "flashing-eye", "qb_fe_gate", -92.0, -87.0, -PI * 0.5, Y_MID, walk_through=True)

    # --- 5C. Upper Terrace (+71.0 m, z = -152..-114) ---
    for seg_x0, seg_x1 in [(-92.0, -32.0), (-24.0, -5.0), (5.0, 24.0), (32.0, 92.0)]:
        masonry.append({"x": (seg_x0 + seg_x1) * 0.5, "z": -114.0, "w": seg_x1 - seg_x0, "d": 2.6,
                        "y0": Y_MID - 1.0, "y1": Y_UP, "batter": 0.07, "mat": "terrace_stone"})
    stairs.append({"a": [0.0, -103.0], "b": [0.0, -115.5], "y0": Y_MID, "y1": Y_UP, "w": 7.0})
    stairs.append({"a": [-28.0, -103.0], "b": [-28.0, -115.5], "y0": Y_MID, "y1": Y_UP, "w": 3.8})
    stairs.append({"a": [28.0, -103.0], "b": [28.0, -115.5], "y0": Y_MID, "y1": Y_UP, "w": 3.8})

    put("fe.ember_tower", "flashing-eye", "qb_fe_ember", 0.0, -128.0, 0.0, Y_UP)
    put("fe.mirror_school", "flashing-eye", "qb_fe_court", 62.0, -133.0, -PI * 0.5, Y_UP)
    put("fe.founders_chorten", "qiblai", "qb_chorten", 28.0, -134.0, 0.0, Y_UP)
    put("fe.infirmary", "flashing-eye", "qb_fe_range", -46.0, -130.0, 0.0, Y_UP)
    put("fe.granary", "qiblai", "qb_granary", -74.0, -130.0, 0.0, Y_UP)
    put("fe.tw_nw", "flashing-eye", "qb_fe_post", -90.0, -150.0, 0.0, Y_UP)
    put("fe.tw_ne", "flashing-eye", "qb_fe_post", 90.0, -150.0, 0.0, Y_UP)
    put("fe.gate_breath", "flashing-eye", "qb_fe_gate", 0.0, -150.0, PI, Y_UP, walk_through=True)

    # Precinct Walls (`qb_wall` w=30)
    for side_w in [-1.0, 1.0]:
        for wx in [22.0, 52.0, 76.0]:
            put(f"fe.wall.n.{int(side_w)}.{int(wx)}", "qiblai", "qb_wall", side_w * wx, -150.0, PI, Y_UP)
        for wz, wy in [(-24.0, Y_LIP), (-62.0, Y_MID), (-110.0, Y_MID), (-134.0, Y_UP)]:
            if side_w < 0 and abs(wz + 87.0) < 16.0:
                continue
            put(f"fe.wall.side.{int(side_w)}.{int(abs(wz))}", "qiblai", "qb_wall", side_w * 92.0, wz, side_w * PI * 0.5, wy)

    # North Cap & Way of Breath (z = -168..-295): Hives, Byres, Breath Chortens & Rim Watch Post
    for hx in [32.0, 46.0, 60.0]:
        lots.append(make_lot(cat, f"fe.hives.{int(hx)}", "azure-dream", "qb_ad_hives", hx, -162.0, PI, y_mode="live", walk_through=True))
    lots.append(make_lot(cat, "fe.byres", "flashing-eye", "qb_fe_rest", -44.0, -206.0, 0.0, y_mode="live"))
    lots.append(make_lot(cat, "fe.breath_chorten.1", "qiblai", "qb_chorten", 18.0, -210.0, 0.0, y_mode="live"))
    lots.append(make_lot(cat, "fe.eye_post", "flashing-eye", "qb_fe_post", 0.0, -278.0, PI, y_mode="live"))
    lots.append(make_lot(cat, "fe.watch_hut", "flashing-eye", "qb_fe_hut", 16.0, -274.0, -PI * 0.5, y_mode="live"))
    lots.append(make_lot(cat, "fe.threshold_chorten", "qiblai", "qb_chorten", 0.0, -254.0, 0.0, y_mode="live"))

    # --- 5D. The 6-Step Way of Shrines on South Columnar Basalt Stacks (z = +42..+245) ---
    # Ascending from south spur (-58 m) up 6 basalt stacks to the Gate of the Rift (-80, -3, y=+54 m)!
    stacks = [
        (-148.0, 236.0, -38.0),
        (-136.0, 196.0, -20.0),
        (-122.0, 156.0, -2.0),
        (-108.0, 118.0, 16.0),
        (-95.0, 80.0, 33.0),
        (-85.0, 42.0, 46.0),
    ]
    lots.append(make_lot(cat, "fe.stairhead_chorten", "qiblai", "qb_chorten", -158.0, 268.0, 0.0, y_mode="live"))
    prev_pt = [-154.0, G.h(px - 154.0, pz + 262.0) + 0.4, 262.0]
    for i, (sx, sz, sy_top) in enumerate(stacks):
        nat_s = G.h(px + sx, pz + sz)
        y_base = min(nat_s - 6.0, sy_top - 26.0)
        # Stepped columnar basalt stack gendarme
        masonry.append({"x": sx, "z": sz, "w": 18.0, "d": 18.0, "y0": y_base, "y1": sy_top - 5.0, "batter": 0.10, "mat": "slate_wall"})
        masonry.append({"x": sx, "z": sz, "w": 12.6, "d": 12.6, "y0": sy_top - 5.2, "y1": sy_top, "batter": 0.05, "mat": "terrace_stone"})
        put(f"fe.shrine.{i + 1}", "flashing-eye", "qb_fe_shrine", sx, sz, 0.0, sy_top)
        # Rope bridge from previous top/stairhead to south rim of this stack
        dx, dz = sx - prev_pt[0], sz - prev_pt[2]
        dl = math.hypot(dx, dz)
        ux, uz = dx / dl, dz / dl
        b_start = [round(prev_pt[0] + ux * 5.6, 2), round(prev_pt[1] + 0.15, 2), round(prev_pt[2] + uz * 5.6, 2)]
        b_end = [round(sx - ux * 5.6, 2), round(sy_top - 0.05, 2), round(sz - uz * 5.6, 2)]
        rope_bridges.append({"a": b_start, "b": b_end, "w": 2.4})
        prev_pt = [sx, sy_top, sz]

    # Final rope bridge from Stack 6 (-85, 42, y=46) into the Gate of the Rift (-80, -3, y=54)!
    rope_bridges.append({
        "a": [-84.2, 46.15, 36.2],
        "b": [-80.0, Y_LIP + 0.06, 1.4],
        "w": 2.8,
        "sag": 0.40,
    })

    ways = [
        {"cls": "main", "w": 6.5, "pts": [[-80.0, -6.0], [-80.0, -26.0], [0.0, -26.0], [64.0, -26.0]]},
        {"cls": "side", "w": 4.2, "pts": [[-28.0, -26.0], [-28.0, -34.0]]},
        {"cls": "side", "w": 4.2, "pts": [[28.0, -26.0], [28.0, -34.0]]},
        {"cls": "side", "w": 4.2, "pts": [[-28.0, -48.0], [-28.0, -102.0]]},
        {"cls": "side", "w": 4.2, "pts": [[28.0, -48.0], [28.0, -102.0]]},
        {"cls": "main", "w": 5.5, "pts": [[0.0, -116.0], [0.0, -150.0], [0.0, -206.0], [0.0, -272.0]]},
        {"cls": "side", "w": 4.5, "pts": [[-96.0, -87.0], [-126.0, -96.0], [-146.0, -140.0], [-92.0, -192.0], [-44.0, -206.0]]},
    ]

    stations = [
        {"id": "flashing_eye_heliograph", "name": "LipMirrorHeliograph", "x": -56.0, "z": 3.5, "y": Y_LIP + 0.22, "ry": 0.0},
        {"id": "flashing_eye_heliograph", "name": "RimPostSpeculumHeliograph", "x": -6.0, "z": -282.0, "ry": PI},
    ]
    setpieces = [
        {"glb": "res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb", "root": "Pilgrim_XanaduCircuitChortenPillar",
         "name": "GateOfBreathStele", "x": -10.0, "z": -158.0, "ry": PI, "box": [1.8, 3.2, 1.8]},
        {"glb": "res://data/props/trade/crown_flint_lens_case.glb", "root": "",
         "name": "MirrorSchoolSpeculumCase", "x": 42.0, "z": -132.0, "y": Y_UP, "ry": -0.4, "box": [1.1, 0.9, 0.9]},
    ]
    beacon_lights = [
        {"name": "EmberSanctumGlow", "x": 0.0, "y": Y_UP + 26.0, "z": -128.0, "color": [1.0, 0.28, 0.12], "energy": 3.6, "range": 62.0},
        {"name": "MirrorTowerLantern", "x": -68.0, "y": Y_LIP + 34.0, "z": -8.0, "color": [1.0, 0.55, 0.22], "energy": 2.8, "range": 48.0},
    ]

    return {
        "frame": {
            "key": "flashing_eye",
            "table_id": "sflasheye01",
            "name": "The Flashing Eye — Red Monastery on the Lip",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_LIP,
            "centre_local": [0.0, 62.0, -60.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": stairs,
        "rope_bridges": rope_bridges,
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "lamps": [[-10.0, -24.0, Y_LIP], [10.0, -24.0, Y_LIP], [-10.0, -118.0, Y_UP], [10.0, -118.0, Y_UP]],
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 6. THE BEACON / YELLOW MONASTERY (`sbeacon00001`): Watch Fort, 18 m Lamp Plinth & Gold Order
# ==============================================================================
def build_beacon(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -236301.5, -61063.6
    half = 360.0
    step = 4.0
    # Gyantse Dzong composition from BEACON_LAYOUT:
    #   Sultan's Watch Fort on the restored South Knoll Crown (z = -28..+28, x = -38..+38) at Y_FORT = +6.0 m,
    #   overhanging the -112..-192 m Rift precipice!
    #   Lamp Ward (z = -68..-28) sloping from Y_PRE (-4.0 m) up to Y_FORT (+6.0 m) between Gyantse's joining walls;
    #   Gold Order Precinct (z = -244..-68, x = -64..+64) level in the North Saddle at Y_PRE = -4.0 m!
    Y_FORT = 6.0
    Y_PRE = -3.0
    Y_UP_BC = 8.5
    Y_SERAI = 1.5

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        # Restored South Knoll Crown (-48..+48, -32..+32) at +6.0 m
        d_knoll = math.hypot(lx / 54.0, (lz + 1.0) / 38.0)
        if d_knoll < 1.38:
            nat = lerp(nat, Y_FORT, 1.0 - smoothstep(0.76, 1.34, d_knoll))
        # Lamp Ward ramp (-56..+56, -68..-28) rising from -3.0 m at z=-68 to +6.0 m at z=-28
        wx_lw = 1.0 - smoothstep(50.0, 74.0, abs(lx))
        if wx_lw > 0.001 and -72.0 <= lz <= -24.0:
            t_lw = smoothstep(-66.0, -30.0, lz)
            target_lw = lerp(Y_PRE, Y_FORT, t_lw)
            wz_lw = smoothstep(-72.0, -64.0, lz) * (1.0 - smoothstep(-28.0, -22.0, lz))
            nat = lerp(nat, target_lw, wx_lw * wz_lw)
        # Gold Order Saddle Precinct: 2 stepped benches following the natural hillside (-3.0 m -> +8.5 m)
        wx_pr = 1.0 - smoothstep(64.0, 88.0, abs(lx))
        if wx_pr > 0.001 and -204.0 <= lz <= -61.0:
            t_up = 1.0 - smoothstep(-146.0, -138.0, lz)
            target_pr = lerp(Y_PRE, Y_UP_BC, t_up)
            wz_pr = smoothstep(-202.0, -186.0, lz) * (1.0 - smoothstep(-67.5, -62.0, lz))
            nat = lerp(nat, target_pr, wx_pr * wz_pr)
        # Carters' Serai on the natural level East Saddle Shoulder (+98, -72, natural h ~ +1.6 m!)
        d_yard = math.hypot((lx - 98.0) / 34.0, (lz + 72.0) / 32.0)
        if d_yard < 1.32:
            nat = lerp(nat, Y_SERAI, 1.0 - smoothstep(0.76, 1.28, d_yard))
        return nat

    mask_zones = [
        {"cx": 0.0, "cz": 0.0, "rx": 64.0, "rz": 46.0, "r0": 0.80, "r1": 1.30, "w": 1.0},
        {"cx": 0.0, "cz": -128.0, "rx": 78.0, "rz": 76.0, "r0": 0.82, "r1": 1.20, "w": 1.0},
        {"cx": 98.0, "cz": -72.0, "rx": 36.0, "rz": 34.0, "r0": 0.78, "r1": 1.25, "w": 1.0},
    ]
    write_ground_cut("beacon", px, pz, half, step, Y_FORT, h_fn, mask_zones, edge_fade=60.0)

    lots: list[dict] = []
    masonry: list[dict] = []
    stairs: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # --- 6A. Sultan's Watch Fort & 18 m Ancient Beacon Lamp Plinth on Knoll Crown (+6.0 m) ---
    # `xa_fort_beacon` turned ry = PI so its gilt gate pavilion faces north (-z) toward the Lamp Ward;
    # walk_through=True so the walker enters the fort ward freely, with custom masonry + plinth colliders inside!
    put("bc.watch_fort", "xanadu-citadel", "xa_fort_beacon", 0.0, 0.0, PI, Y_FORT, walk_through=True)
    # 18 m Battered Ashlar Lamp Plinth + Gilt Chapel of the Beacon on top (y = +6.0 .. +24.0 m)
    masonry.append({"x": 0.0, "z": 2.0, "w": 12.0, "d": 12.0, "y0": Y_FORT - 2.0, "y1": Y_FORT + 13.5, "batter": 0.06, "mat": "sandstone_ashlar"})
    masonry.append({"x": 0.0, "z": 2.0, "w": 9.2, "d": 9.2, "y0": Y_FORT + 13.5, "y1": Y_FORT + 18.0, "batter": 0.02, "mat": "gilt_gold"})
    masonry.append({"x": 0.0, "z": 2.0, "w": 10.4, "d": 10.4, "y0": Y_FORT + 17.6, "y1": Y_FORT + 18.2, "mat": "flagstone"})
    # South Rift-facing artillery bastion parapet
    masonry.append({"x": 18.0, "z": 24.0, "w": 6.4, "d": 6.4, "y0": Y_FORT - 2.0, "y1": Y_FORT + 1.2, "mat": "slate_wall"})

    # --- 6B. Lamp Ward (z = -68..-28, climbing -4.0 -> +6.0 m between Gyantse Joining Walls) ---
    stairs.append({"a": [0.0, -63.0], "b": [0.0, -29.0], "y0": Y_PRE + 0.05, "y1": Y_FORT + 0.05, "w": 5.6})
    masonry.append({"x": 0.0, "z": -71.0, "w": 12.0, "d": 18.0, "y0": Y_PRE - 4.0, "y1": Y_PRE + 0.05, "mat": "flagstone"})
    masonry.append({"x": 0.0, "z": -21.0, "w": 14.0, "d": 18.0, "y0": Y_FORT - 5.0, "y1": Y_FORT + 0.05, "mat": "flagstone"})
    put("bc.generator", "xanadu", "xa_generator", -22.0, -52.0, 0.0, Y_PRE + 2.6)
    put("bc.workshop", "qiblai", "qb_workshop", 18.0, -52.0, -PI * 0.5, Y_PRE + 2.6)
    put("bc.keepers_chorten", "qiblai", "qb_chorten", 30.0, -52.0, 0.0, Y_PRE + 2.6)
    # Stone cable conduit from Generator House to Fort Gate
    masonry.append({"x": -11.0, "z": -40.0, "ry": 0.55, "w": 1.1, "d": 24.0, "y0": Y_PRE - 1.0, "y1": Y_FORT + 0.25, "mat": "flagstone", "collide": False})
    # Gyantse Joining Walls climbing the knoll from Precinct corners (±62, -68) to Fort N corners (±32, -26)
    for side_j in [-1.0, 1.0]:
        for k_seg, (jx, jz, jy) in enumerate([(52.0, -58.0, Y_PRE + 1.8), (40.0, -40.0, Y_PRE + 5.8)]):
            if side_j < 0 and k_seg == 0:
                # xa_slate_gate runs along local Z -> ry = -0.95 + PI*0.5 = +0.62 aligns flush with the diagonal wall!
                put("bc.ward_gate", "xanadu-citadel", "xa_slate_gate", side_j * jx, jz, 0.62, jy, walk_through=True)
            else:
                put(f"bc.join.{int(side_j)}.{k_seg}", "xanadu-citadel", "xa_slate_wall", side_j * jx, jz,
                    side_j * 0.95, jy)

    # --- 6C. Gold Order Precinct in the North Saddle (2 Stepped Terraces: -3.0 m & +8.5 m, z = -188..-68) ---
    # Retaining wall & twin stone stairs between Monastery Terrace (-3.0 m) and Upper School/Wheel Terrace (+8.5 m)
    for seg_x0, seg_x1 in [(-61.0, -32.5), (-23.5, 23.5), (32.5, 61.0)]:
        masonry.append({
            "x": round((seg_x0 + seg_x1) * 0.5, 2), "z": -141.0,
            "w": round(seg_x1 - seg_x0, 2), "d": 2.6,
            "y0": Y_PRE - 1.5, "y1": Y_UP_BC, "batter": 0.08, "mat": "terrace_stone",
        })
    for side_st in [-1.0, 1.0]:
        stairs.append({"a": [side_st * 28.0, -131.0], "b": [side_st * 28.0, -147.0], "y0": Y_PRE + 0.05, "y1": Y_UP_BC + 0.05, "w": 5.2})
    masonry.append({"x": 0.0, "z": -188.0, "w": 14.0, "d": 16.0, "y0": Y_UP_BC - 4.0, "y1": Y_UP_BC + 0.05, "mat": "flagstone"})

    put("bc.gate_lamp", "qiblai", "qb_gate_temple", 0.0, -68.0, 0.0, Y_PRE, gate=True)
    put("bc.yellow_monastery", "qiblai", "qb_monastery", 0.0, -112.0, 0.0, Y_PRE)
    put("bc.refectory", "qiblai", "qb_hostel", -44.0, -90.0, PI * 0.5, Y_PRE)
    put("bc.kitchen", "qiblai", "qb_row_mid", -44.0, -114.0, PI * 0.5, Y_PRE)
    put("bc.hall_of_lights", "qiblai", "qb_hostel", 44.0, -114.0, -PI * 0.5, Y_PRE)
    put("bc.butter_lamps", "qiblai", "qb_wheel_house", 44.0, -90.0, -PI * 0.5, Y_PRE)

    # Kora Garden on the Upper Terrace (-18..+18, -156..-140)
    for ix, gx in enumerate([-12.0, -4.0, 4.0, 12.0]):
        for iz, gz in enumerate([-152.0, -144.0]):
            gk = "xa_star_court" if (ix + iz) % 2 == 0 else "xa_garden_beds"
            lots.append(make_lot(cat, f"bc.kora_g.{ix}.{iz}", "xanadu-garden", gk, gx, gz, 0.0,
                                 y=Y_UP_BC + 0.08, y_mode="abs", garden=True))
    put("bc.kora_arcade.w", "qiblai", "qb_kora_arcade", -20.0, -148.0, PI * 0.5, Y_UP_BC, walk_through=True)
    put("bc.kora_arcade.e", "qiblai", "qb_kora_arcade", 20.0, -148.0, -PI * 0.5, Y_UP_BC, walk_through=True)

    put("bc.lamp_school", "qiblai", "qb_college", 44.0, -152.0, -PI * 0.5, Y_UP_BC)
    put("bc.novices_range.0", "qiblai", "qb_row_mid", -48.0, -148.0, PI * 0.5, Y_UP_BC)
    put("bc.novices_range.1", "qiblai", "qb_row_mid", -48.0, -162.0, PI * 0.5, Y_UP_BC)
    put("bc.labrang", "qiblai", "qb_court_house", 0.0, -166.0, 0.0, Y_UP_BC)
    put("bc.infirmary", "qiblai", "qb_row_mid", 44.0, -76.0, -PI * 0.5, Y_PRE)
    put("bc.guests", "qiblai", "qb_hostel", 42.0, -175.0, 0.0, Y_UP_BC)
    put("bc.granary", "qiblai", "qb_granary", -42.0, -176.0, 0.0, Y_UP_BC)
    put("bc.gate_wheel", "qiblai", "qb_gate_temple", 0.0, -188.0, PI, Y_UP_BC, gate=True)

    # Precinct Walls (`qb_wall` w=30) stepping cleanly across the two terraces
    for side_w in [-1.0, 1.0]:
        for wx in [24.0, 48.0]:
            put(f"bc.wall.s.{int(side_w)}.{int(wx)}", "qiblai", "qb_wall", side_w * wx, -68.0, 0.0, Y_PRE)
            put(f"bc.wall.n.{int(side_w)}.{int(wx)}", "qiblai", "qb_wall", side_w * wx, -188.0, PI, Y_UP_BC)
        for wz in [-84.0, -114.0, -150.0, -174.0]:
            wy_w = Y_PRE if wz > -135.0 else Y_UP_BC
            put(f"bc.wall.side.{int(side_w)}.{int(abs(wz))}", "qiblai", "qb_wall", side_w * 62.0, wz, side_w * PI * 0.5, wy_w)
        put(f"bc.corner.n.{int(side_w)}", "qiblai", "qb_wall_corner", side_w * 62.0, -188.0, 0.0, Y_UP_BC)
        put(f"bc.corner.s.{int(side_w)}", "qiblai", "qb_wall_corner", side_w * 62.0, -68.0, 0.0, Y_PRE)

    # Outside on the natural level East Saddle Shoulder (+98, -72): Carters' Serai & Hives
    put("bc.carters_serai", "qiblai", "qb_caravanserai", 98.0, -72.0, -PI * 0.5, Y_SERAI)
    for hz_h in [-48.0, -96.0]:
        lots.append(make_lot(cat, f"bc.hives.{int(abs(hz_h))}", "azure-dream", "qb_ad_hives", 96.0, hz_h, -PI * 0.5, y_mode="live", walk_through=True))

    ways = [
        {"cls": "main", "w": 6.0, "pts": [[158.0, -64.0], [116.0, -72.0], [78.0, -116.0], [72.0, -172.0], [0.0, -198.0], [0.0, -188.0], [0.0, -158.0]]},
        {"cls": "side", "w": 5.0, "pts": [[0.0, -158.0], [-28.0, -158.0], [-28.0, -145.0], [-28.0, -122.0], [-28.0, -76.0], [0.0, -68.0]]},
        {"cls": "side", "w": 5.0, "pts": [[0.0, -158.0], [28.0, -158.0], [28.0, -145.0], [28.0, -122.0], [28.0, -76.0], [0.0, -68.0]]},
        {"cls": "main", "w": 6.0, "pts": [[0.0, -30.0], [0.0, -12.0]]},
    ]

    stations = [
        # Refurbished Ancient High-Intensity Beacon Searchlight atop the 18 m Lamp Plinth (+24.2 m)!
        {"id": "beacon_shutter_searchlight", "name": "AncientHighIntensityBeacon", "x": 0.0, "z": 2.0, "y": Y_FORT + 18.22, "ry": 0.0},
        {"id": "xw_bronze_field_gun_carriage", "name": "BeaconRiftFieldGun", "x": 18.0, "z": 24.0, "y": Y_FORT + 1.22, "ry": 0.0},
        {"id": "theodiga_great_prayer_wheel", "name": "GateOfTheWheelRig", "x": -10.0, "z": -178.0, "y": Y_UP_BC, "ry": 0.0},
        {"id": "qiblai_oilfield_pump_and_still", "name": "LampWardOilFeedRig", "x": -36.0, "z": -56.0, "y": Y_PRE + 1.8, "ry": 0.4},
    ]
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": "BeaconRoadRelayStele", "x": 12.0, "z": -196.0, "y": Y_UP_BC + 0.2, "ry": PI, "box": [1.8, 2.8, 1.8]},
        {"glb": "res://data/props/world/xanadu_frontier_props_kit.glb", "root": "Marches_MatchlockArmoryRack",
         "name": "BeaconGarrisonMatchlocks", "x": -12.0, "z": -10.0, "y": Y_FORT, "ry": 0.0, "box": [2.2, 1.5, 0.8]},
        {"glb": "res://data/props/trade/birch_tar_cask.glb", "root": "",
         "name": "GeneratorOilCask_0", "x": -34.0, "z": -48.0, "ry": 0.1, "box": [0.9, 1.0, 0.9]},
        {"glb": "res://data/props/trade/crown_flint_lens_case.glb", "root": "",
         "name": "LampSpareLensCase", "x": 10.0, "z": -50.0, "ry": -0.2, "box": [1.1, 0.9, 0.9]},
    ]
    beacon_lights = [
        {"name": "GreatBeaconSearchlightGlow", "x": 0.0, "y": Y_FORT + 20.4, "z": 2.0,
         "color": [1.0, 0.90, 0.56], "energy": 6.0, "range": 120.0},
    ]

    return {
        "frame": {
            "key": "beacon",
            "table_id": "sbeacon00001",
            "name": "The Beacon — Gold Order Head Monastery & Watch Fort",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_FORT,
            "centre_local": [0.0, 0.0, -100.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": stairs,
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "lamps": [[-8.0, -32.0, Y_FORT], [8.0, -32.0, Y_FORT], [-10.0, -76.0, Y_PRE], [10.0, -76.0, Y_PRE],
                  [-10.0, -204.0, Y_PRE], [10.0, -204.0, Y_PRE]],
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 7 & 8. WEST WATCH FORT (`smarchw0001`) & SOUTH WATCH FORT (`smarchs0001`)
# ==============================================================================
def build_watch_fort(G: DrawnGroundSampler, cat: KitCatalog, site_key: str, table_id: str, title: str,
                     px: float, pz: float, y_plat: float, is_march_fort: bool,
                     fort_ry: float = PI * 0.5, revet_z: float = 86.0) -> dict:
    half = 220.0
    step = 4.0
    rx_p = 108.0 if is_march_fort else 86.0
    rz_p = 94.0 if is_march_fort else 84.0
    if is_march_fort and abs(fort_ry) < 0.01:
        rx_p, rz_p = 114.0, 102.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        if is_march_fort:
            # Rectangular mountain shelf matching xa_fort_march (214 x 191 m rotated E-W along the -288 m contour!)
            wx_m = 1.0 - smoothstep(106.0, 146.0, abs(lx))
            wz_m = 1.0 - smoothstep(88.0, 124.0, abs(lz))
            w_m = wx_m * wz_m
            if w_m > 0.001:
                nat = lerp(nat, y_plat, w_m)
        else:
            d = math.hypot(lx / rx_p, lz / rz_p)
            if d < 1.38:
                nat = lerp(nat, y_plat, 1.0 - smoothstep(0.78, 1.35, d))
        return nat

    mask_zones = [{"cx": 0.0, "cz": 0.0, "rx": rx_p + 16.0, "rz": rz_p + 14.0, "r0": 0.82, "r1": 1.24, "w": 1.0}]
    write_ground_cut(site_key, px, pz, half, step, y_plat, h_fn, mask_zones, edge_fade=52.0)

    lots: list[dict] = []
    masonry: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    if not is_march_fort:
        # WEST WATCH FORT (`smarchw0001`, y = -46.0 m): Scarp Bastion (`xa_fort_watch` + outer slate ward & gate)
        put("mw.fort_watch", "xanadu-citadel", "xa_fort_watch", 0.0, -14.0, 0.0, y_plat, walk_through=True)
        # Outer Slate Gatehouse (`xa_slate_gate` has 36 m span along local Z -> ry=PI*0.5 aligns wall along X, portal N/S!)
        put("mw.outer_gate", "xanadu-citadel", "xa_slate_gate", 0.0, 48.0, PI * 0.5, y_plat, walk_through=True)
        for s_g in [-1.0, 1.0]:
            masonry.append({"x": s_g * 11.5, "z": 48.0, "w": 13.0, "d": 3.4, "y0": y_plat - 0.5, "y1": y_plat + 7.6, "mat": "slate_wall"})
        for wx in [-42.0, -26.0, 26.0, 42.0]:
            put(f"mw.wall.s.{int(wx)}", "xanadu-citadel", "xa_slate_wall", wx, 48.0, 0.0, y_plat)
        for sx in [-50.0, 50.0]:
            put(f"mw.bastion.s.{int(sx)}", "xanadu-citadel", "xa_slate_bastion", sx, 48.0, 0.0, y_plat)
            put(f"mw.bastion.n.{int(sx)}", "xanadu-citadel", "xa_slate_bastion", sx, -44.0, 0.0, y_plat)
            for wz in [-28.0, -12.0, 4.0, 20.0, 34.0]:
                put(f"mw.wall.side.{int(sx)}.{int(wz)}", "xanadu-citadel", "xa_slate_wall", sx, wz, PI * 0.5, y_plat)
        put("mw.watch_tower", "xanadu-citadel", "xa_slate_tower", 36.0, 22.0, 0.0, y_plat)
        put("mw.cistern", "marches", "mr_cistern", -24.0, 28.0, 0.0, y_plat)
        put("mw.shrine", "marches", "mr_wayside_shrine", 24.0, 30.0, 0.0, y_plat)

        # Signal Plinth & Rampart Artillery Deck
        masonry.append({"x": 28.0, "z": -34.0, "w": 5.4, "d": 5.4, "y0": y_plat - 1.5, "y1": y_plat + 2.4, "mat": "sandstone_ashlar"})
        masonry.append({"x": -22.0, "z": 40.0, "w": 6.0, "d": 6.0, "y0": y_plat - 1.5, "y1": y_plat + 1.2, "mat": "slate_wall"})

        stations = [
            {"id": "flashing_eye_heliograph", "name": "WestFortHeliograph", "x": 28.0, "z": -34.0, "y": y_plat + 2.42, "ry": 0.4},
            {"id": "xw_bronze_field_gun_carriage", "name": "WestFortFieldGun", "x": -22.0, "z": 40.0, "y": y_plat + 1.22, "ry": 0.0},
            {"id": "frontier_barricade_toll_gate", "name": "WestMarchTollBarricade", "x": 6.2, "z": 68.0, "ry": 0.0},
        ]
        setpieces = [
            {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
             "name": "WestFortRelayStele", "x": -14.0, "z": 58.0, "ry": 0.2, "box": [1.8, 2.8, 1.8]},
            {"glb": "res://data/props/world/xanadu_frontier_props_kit.glb", "root": "Marches_MatchlockArmoryRack",
             "name": "WestFortMatchlocks", "x": -14.0, "z": 20.0, "y": y_plat, "ry": 0.0, "box": [2.2, 1.5, 0.8]},
            {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
             "name": "WestFortPowderKeg", "x": -18.0, "z": 38.0, "y": y_plat, "ry": 0.1, "box": [0.8, 0.9, 0.8]},
            {"glb": "res://data/props/trade/xw_round_shot_stack.glb", "root": "",
             "name": "WestFortShotStack", "x": -25.0, "z": 38.0, "y": y_plat, "ry": 0.0, "box": [0.9, 0.7, 0.9]},
        ]
        ways = [
            {"cls": "main", "w": 6.5, "pts": [[0.0, 148.0], [0.0, 78.0], [0.0, 24.0]]},
            {"cls": "side", "w": 5.5, "pts": [[0.0, -140.0], [-62.0, -64.0], [-62.0, 62.0], [0.0, 78.0]]},
            {"cls": "side", "w": 5.0, "pts": [[-28.0, 24.0], [28.0, 24.0]]},
        ]
        lamps = [[-8.0, 52.0, y_plat], [8.0, 52.0, y_plat], [-8.0, 18.0, y_plat], [8.0, 18.0, y_plat]]
        beacon_lights = [
            {"name": "WestWatchSignalFire", "x": 28.0, "y": y_plat + 5.2, "z": -34.0, "color": [1.0, 0.72, 0.34], "energy": 3.0, "range": 54.0}
        ]
    else:
        # Grand Gold March Road Fortress (`xa_fort_march`)
        put("ms.fort_march", "xanadu-citadel", "xa_fort_march", 0.0, 0.0, fort_ry, y_plat, walk_through=True)
        # Battered dressed-stone retaining revetment supporting the downslope bench edge
        masonry.append({"x": 0.0, "z": revet_z, "w": 196.0, "d": 4.2, "y0": y_plat - 42.0, "y1": y_plat + 0.1, "batter": 0.12, "mat": "terrace_stone"})
        if revet_z < 0.0:
            # Strongwall: north face drops to bench while south face meets the rising scarp
            sig_z = -78.0
            outpost_pos = (-114.0, -28.0)
            shrine_pos = (-104.0, 22.0)
        else:
            sig_z = 78.0
            outpost_pos = (-114.0, -28.0)
            shrine_pos = (-104.0, 22.0)
        put("ms.outpost_w", "xanadu-citadel", "xa_fort_post", outpost_pos[0], outpost_pos[1], PI * 0.5, y_plat)
        put("ms.cistern", "marches", "mr_cistern", 22.0, 24.0, 0.0, y_plat)
        put("ms.shrine", "marches", "mr_wayside_shrine", shrine_pos[0], shrine_pos[1], -PI * 0.5, y_plat)

        masonry.append({"x": 46.0, "z": sig_z, "w": 6.4, "d": 6.4, "y0": y_plat - 2.0, "y1": y_plat + 2.8, "mat": "sandstone_ashlar"})
        masonry.append({"x": -22.0, "z": sig_z, "w": 6.0, "d": 6.0, "y0": y_plat - 2.0, "y1": y_plat + 1.2, "mat": "slate_wall"})
        masonry.append({"x": 22.0, "z": sig_z, "w": 6.0, "d": 6.0, "y0": y_plat - 2.0, "y1": y_plat + 1.2, "mat": "slate_wall"})

        pfx = "SouthFort" if site_key == "march_south" else site_key
        toll_nm = "GoldMarchTollGate" if site_key == "march_south" else f"{site_key}_TollGate"
        stele_nm = "GoldMarchRelayStele" if site_key == "march_south" else f"{site_key}_RelayStele"
        b_nm = "SouthWatchBeaconGlow" if site_key == "march_south" else f"{site_key}_BeaconGlow"
        stations = [
            {"id": "beacon_shutter_searchlight", "name": f"{pfx}Searchlight", "x": 46.0, "z": sig_z, "y": y_plat + 2.82, "ry": 0.0 if sig_z > 0 else PI},
            {"id": "xw_bronze_field_gun_carriage", "name": f"{pfx}Gun_West", "x": -22.0, "z": sig_z, "y": y_plat + 1.22, "ry": 0.0 if sig_z > 0 else PI},
            {"id": "xw_bronze_field_gun_carriage", "name": f"{pfx}Gun_East", "x": 22.0, "z": sig_z, "y": y_plat + 1.22, "ry": 0.0 if sig_z > 0 else PI},
        ]
        if site_key == "strongwall":
            masonry.extend([
                {"x": -67.88, "z": -18.0, "w": 7.6, "d": 16.2, "y0": y_plat - 0.15, "y1": y_plat + 0.03, "mat": "flagstone", "collide": False},
                {"x": -67.88, "z": -38.0, "w": 8.2, "d": 11.8, "y0": y_plat - 0.15, "y1": y_plat + 0.03, "mat": "flagstone", "collide": False},
            ])
            stations.extend([
                {"id": "xg_strongwall_assay_furnace_rig", "name": "StrongwallAssayFurnace", "x": -67.9, "z": -18.0, "y": y_plat + 0.05, "ry": 0.0},
                {"id": "xau_sultans_assay_balance_case", "name": "StrongwallAssayBalance", "x": -67.9, "z": -38.0, "y": y_plat + 0.05, "ry": 0.0},
            ])
        else:
            stations.append({"id": "frontier_barricade_toll_gate", "name": toll_nm, "x": -108.0, "z": 4.8, "ry": -PI * 0.5})
        setpieces = [
            {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
             "name": stele_nm, "x": -112.0, "z": -14.0, "ry": PI * 0.5, "box": [1.8, 2.8, 1.8]},
            {"glb": "res://data/props/world/xanadu_frontier_props_kit.glb", "root": "Marches_MatchlockArmoryRack",
             "name": f"{pfx}Matchlocks", "x": 16.0, "z": -18.0, "y": y_plat, "ry": 0.0, "box": [2.2, 1.5, 0.8]},
            {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
             "name": f"{pfx}PowderKeg", "x": -18.0, "z": sig_z + (-4.0 if sig_z > 0 else 4.0), "y": y_plat, "ry": 0.2, "box": [0.8, 0.9, 0.8]},
            {"glb": "res://data/props/trade/xw_arrow_sheaf.glb", "root": "",
             "name": f"{pfx}ArrowSheaf", "x": 18.0, "z": sig_z + (-4.0 if sig_z > 0 else 4.0), "y": y_plat, "ry": -0.2, "box": [0.8, 0.9, 0.8]},
        ]
        if site_key == "strongwall":
            setpieces.append({
                "glb": "res://data/props/trade/north_rim_amber_strongbox.glb", "root": "",
                "name": "StrongwallVaultStrongbox", "x": -55.9, "z": 6.0, "y": y_plat + 0.82, "ry": 0.0, "box": [1.0, 0.8, 0.8],
            })
        ways = [
            {"cls": "main", "w": 7.0, "pts": [[-195.0, 8.0], [-104.0, 0.0], [0.0, 0.0], [104.0, 0.0], [195.0, -14.0]]},
            {"cls": "side", "w": 5.5, "pts": [[0.0, -36.0], [0.0, 36.0]]},
        ]
        lamps = [[-96.0, -10.0, y_plat], [-96.0, 10.0, y_plat], [0.0, -10.0, y_plat], [0.0, 10.0, y_plat],
                 [96.0, -10.0, y_plat], [96.0, 10.0, y_plat]]
        beacon_lights = [
            {"name": b_nm, "x": 46.0, "y": y_plat + 5.6, "z": sig_z, "color": [1.0, 0.82, 0.44], "energy": 3.4, "range": 64.0}
        ]

    return {
        "frame": {
            "key": site_key,
            "table_id": table_id,
            "name": title,
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": y_plat,
            "centre_local": [0.0, y_plat, 0.0],
            "mount_r": 6500.0,
            "drop_r": 11500.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 11. RĒNBŌ-PHĀL (`siridesc0001`): Iridescent Order Head Monastery (Turquoise)
# ==============================================================================
def build_renbo_phal(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -218857.1, -50299.2
    half = 240.0
    step = 4.0
    Y_LOW = -124.0
    Y_UP = -114.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        # Keep xd.river.18 NW trough completely unburied (terraces strictly lz >= +14)
        w_low = (1.0 - smoothstep(66.0, 92.0, abs(lx - 12.0))) * (
            smoothstep(12.0, 22.0, lz) * (1.0 - smoothstep(76.0, 90.0, lz))
        )
        w_up = (1.0 - smoothstep(68.0, 96.0, abs(lx - 12.0))) * (
            smoothstep(82.0, 94.0, lz) * (1.0 - smoothstep(148.0, 174.0, lz))
        )
        if w_low > 0.001:
            nat = lerp(nat, Y_LOW, w_low)
        if w_up > 0.001:
            nat = lerp(nat, Y_UP, w_up)
        return nat

    mask_zones = [
        {"cx": 12.0, "cz": 52.0, "rx": 78.0, "rz": 38.0, "r0": 0.78, "r1": 1.24, "w": 1.0},
        {"cx": 12.0, "cz": 118.0, "rx": 82.0, "rz": 40.0, "r0": 0.78, "r1": 1.24, "w": 1.0},
    ]
    write_ground_cut("renbo_phal", px, pz, half, step, Y_LOW, h_fn, mask_zones, edge_fade=48.0)

    lots: list[dict] = []
    masonry: list[dict] = []
    stairs: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # Upper Sanctuary (Y_UP = -114.0): Head Monastery, College, stepped monk cells
    put("rp.monastery", "qiblai", "qb_monastery", 12.0, 120.0, PI, Y_UP, spoke="turquoise")
    put("rp.college", "qiblai", "qb_college", 64.0, 118.0, -PI * 0.5, Y_UP, spoke="turquoise")
    for idx, cz in enumerate([102.0, 118.0, 134.0]):
        put(f"rp.cells_w.{idx}", "qiblai", "qb_row_mid", -34.0, cz, PI * 0.5, Y_UP, spoke="turquoise")

    # Retaining wall separating Lower Court (-124) and Upper Sanctuary (-114)
    masonry.append({"x": -19.5, "z": 86.0, "w": 53.0, "d": 2.8, "y0": Y_LOW - 1.5, "y1": Y_UP + 0.1, "batter": 0.08, "mat": "terrace_stone"})
    masonry.append({"x": 47.5, "z": 86.0, "w": 61.0, "d": 2.8, "y0": Y_LOW - 1.5, "y1": Y_UP + 0.1, "batter": 0.08, "mat": "terrace_stone"})
    masonry.append({"x": 12.0, "z": 69.5, "w": 12.0, "d": 6.0, "y0": Y_LOW - 1.5, "y1": Y_LOW + 0.05, "mat": "flagstone"})
    masonry.append({"x": 12.0, "z": 91.5, "w": 12.0, "d": 6.0, "y0": Y_UP - 2.0, "y1": Y_UP + 0.05, "mat": "flagstone"})
    stairs.append({"a": [12.0, 72.0], "b": [12.0, 89.0], "y0": Y_LOW + 0.05, "y1": Y_UP + 0.05, "w": 6.0})

    # Lower Court (Y_LOW = -124.0): Gate, Chortens, Hostel, Gardens — kept cleanly on dry SE bench (no lots in river)
    put("rp.gate", "qiblai", "qb_gate_temple", 12.0, 32.0, PI, Y_LOW, gate=True, spoke="turquoise")
    put("rp.chorten.w", "qiblai", "qb_chorten", -8.0, 36.0, PI, Y_LOW)
    put("rp.chorten.e", "qiblai", "qb_chorten", 44.0, 34.0, PI, Y_LOW)
    put("rp.hostel", "qiblai", "qb_hostel", 62.0, 56.0, -PI * 0.5, Y_LOW, spoke="turquoise")

    # Meditation garden tiles
    for gx, gz, gk in [
        (28.0, 52.0, "xa_lily_pond"),
        (28.0, 44.0, "xa_garden_beds"),
        (36.0, 44.0, "xa_garden_beds"),
        (36.0, 52.0, "xa_garden_beds"),
        (28.0, 60.0, "xa_garden_beds"),
        (36.0, 60.0, "xa_garden_beds"),
    ]:
        lots.append(make_lot(cat, f"rp.g.{int(gx)}.{int(gz)}", "xanadu-garden", gk, gx, gz, 0.0,
                             y=Y_LOW + 0.08, y_mode="abs", garden=True))

    # Dry gate forecourt landing (clear of xd.river.18 channel)
    masonry.append({"x": 12.0, "z": 21.0, "w": 12.0, "d": 5.0, "y0": Y_LOW - 4.0, "y1": Y_LOW + 0.04, "batter": 0.06, "mat": "flagstone"})

    halls = [
        {
            "name": "RenboPhalHallOfTheBow",
            "x": -26.0, "z": 52.0, "y": Y_LOW + 0.42, "ry": 0.0,
            "w": 20.0, "d": 14.0, "h": 6.2, "plinth_depth": 5.0,
            "cols_x": 5, "cols_z": 4,
            "back_wall": "north", "step_sides": ["south"], "side_wainscot": True, "roof_tiers": 2,
            "floor_mat": "marble_floor", "plinth_mat": "slate_wall", "pillar_mat": "alabaster",
            "wall_mat": "slate_wall", "mural_mat": "moonglass", "beam_mat": "timber_beam",
            "soffit_mat": "ganch_plaster", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
            "dado_mat": "teal_tile", "carpet_mat": "turquoise_cloth",
            "stations": [
                {"id": "theodiga_great_prayer_wheel", "name": "RenboGreatPrayerWheel", "x": 0.0, "y": 0.03, "z": -4.2, "ry": 0.0},
            ],
            "glbs": [
                {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Laitwal_VeinRegisterAndMoonglassLamp",
                 "name": "RenboVeinRegister", "x": -6.4, "y": 0.03, "z": -3.2, "ry": 0.35, "box": [2.0, 2.2, 1.6]},
                {"glb": "res://data/props/trade/crown_flint_lens_case.glb", "root": "",
                 "name": "RenboLensCase", "x": 6.4, "y": 0.03, "z": -3.2, "ry": -0.3, "box": [1.0, 0.8, 0.8]},
            ],
            "props": [
                {"key": "xanadu_common_prayer_wheels", "x": -6.2, "y": 0.03, "z": 1.6, "ry": 1.57},
                {"key": "xanadu_common_low_table", "x": 5.6, "y": 0.03, "z": 1.6, "ry": 0.0},
                {"key": "xanadu_court_floor_cushions", "x": 4.0, "y": 0.03, "z": 1.6, "ry": 1.57},
                {"key": "xanadu_court_floor_cushions", "x": 7.2, "y": 0.03, "z": 1.6, "ry": -1.57},
                {"key": "xanadu_court_lamp", "x": -6.4, "y": 0.03, "z": 4.6, "ry": 0.0},
                {"key": "xanadu_court_lamp", "x": 6.4, "y": 0.03, "z": 4.6, "ry": 0.0},
            ],
        },
    ]

    ways = [
        {"cls": "main", "w": 6.0, "pts": [[12.0, 26.0], [12.0, 72.0]]},
        {"cls": "side", "w": 5.0, "pts": [[-26.0, 62.0], [12.0, 62.0], [50.0, 54.0]]},
        {"cls": "main", "w": 6.0, "pts": [[12.0, 90.0], [12.0, 102.0]]},
        {"cls": "side", "w": 4.5, "pts": [[-24.0, 96.0], [46.0, 96.0]]},
    ]
    stations = [
        {"id": "xg_prayer_wheel_lathe_rig", "name": "RenboCourtWheelLathe", "x": -8.0, "z": 44.0, "y": Y_LOW + 0.02, "ry": 0.0},
    ]
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": "RenboRelayStele", "x": 24.0, "z": 28.0, "y": Y_LOW, "ry": PI, "box": [1.8, 2.8, 1.8]},
    ]
    lamps = [[4.0, 38.0, Y_LOW], [20.0, 38.0, Y_LOW], [4.0, 68.0, Y_LOW], [20.0, 68.0, Y_LOW],
             [4.0, 94.0, Y_UP], [20.0, 94.0, Y_UP]]
    beacon_lights = [
        {"name": "RenboBowGlow", "x": -26.0, "y": Y_LOW + 4.4, "z": 48.0, "color": [0.28, 0.88, 0.84], "energy": 3.4, "range": 48.0},
        {"name": "RenboSanctuaryLamp", "x": 12.0, "y": Y_UP + 14.0, "z": 100.0, "color": [0.85, 0.94, 0.90], "energy": 2.6, "range": 56.0},
    ]

    return {
        "frame": {
            "key": "renbo_phal",
            "table_id": "siridesc0001",
            "name": "Rēnbō-Phāl — Iridescent Order Head Monastery",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_LOW,
            "centre_local": [12.0, Y_LOW, 82.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": stairs,
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": halls,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 12. ŌPAL-PHŌRḌ TOWN CORE (`sopalford01`): River Town Clear of Cataract Gorge
# ==============================================================================
def build_opal_ford(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -224044.5, -52372.2
    half = 240.0
    step = 4.0
    Y_TOWN = -444.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        d = math.hypot(lx / 122.0, lz / 112.0)
        if d < 1.28:
            nat = lerp(nat, Y_TOWN, 1.0 - smoothstep(0.80, 1.24, d))
        return nat

    mask_zones = [{"cx": 0.0, "cz": 0.0, "rx": 122.0, "rz": 112.0, "r0": 0.80, "r1": 1.24, "w": 1.0}]
    write_ground_cut("opal_ford", px, pz, half, step, Y_TOWN, h_fn, mask_zones, edge_fade=52.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float = Y_TOWN, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # North-West Block: Caravanserai, Barracks, Shops, Andean Poor House
    put("of.caravanserai", "qiblai", "qb_caravanserai", -42.0, -52.0, 0.0)
    put("of.barracks", "xanadu", "xa_barracks", -88.0, -32.0, PI * 0.5)
    put("of.shops.nw", "xanadu", "xa_shops", -26.0, -14.0, 0.0)
    put("of.h_andean_poor", "xanadu", "xa_andean_poor", -56.0, -14.0, 0.0)

    # North-East Block: Temple, Watermill, Shops
    put("of.temple", "xanadu", "xa_temple", 42.0, -52.0, 0.0)
    put("of.watermill", "xanadu", "xa_watermill", 86.0, -28.0, -PI * 0.5)
    put("of.shops.ne", "xanadu", "xa_shops", 26.0, -14.0, 0.0)

    # South-West Block: Golden Tears Post, Customs, Shops, Housing
    put("of.shops.sw", "xanadu", "xa_shops", -26.0, 16.0, PI)
    put("of.fort_post", "xanadu-citadel", "xa_fort_post", -84.0, 18.0, PI * 0.5)
    put("of.customs", "xanadu", "xa_customs_house", -28.0, 56.0, 0.0)
    put("of.h_mid_a", "xanadu", "xa_mid_a", -56.0, 16.0, PI)
    put("of.h_andean_mid", "xanadu", "xa_andean_mid", -58.0, 54.0, 0.0)
    put("of.h_poor_a", "xanadu", "xa_poor_a", -88.0, 54.0, 0.0)

    # South-East Block: Shops, Warehouse, Granary, Housing
    put("of.shops.se", "xanadu", "xa_shops", 26.0, 16.0, PI)
    put("of.h_rich_a", "xanadu", "xa_rich_a", 62.0, 14.0, PI)
    put("of.h_mid_b", "xanadu", "xa_mid_b", 96.0, 14.0, PI)
    put("of.warehouse", "xanadu", "xa_warehouse", 28.0, 56.0, 0.0)
    put("of.granary", "xanadu", "xa_granary", 62.0, 54.0, 0.0)
    put("of.h_poor_b", "xanadu", "xa_poor_b", 92.0, 52.0, 0.0)

    ways = [
        {"cls": "main", "w": 7.0, "pts": [[-116.0, 0.0], [0.0, 0.0], [116.0, 0.0]]},
        {"cls": "main", "w": 7.0, "pts": [[0.0, -90.0], [0.0, 0.0], [0.0, 88.0]]},
        {"cls": "side", "w": 5.5, "pts": [[-96.0, 36.0], [0.0, 36.0], [96.0, 36.0]]},
    ]
    stations = [
        {"id": "gihon_opal_barge_wharf_crane", "name": "OpalFordWharfCrane", "x": 0.0, "z": 76.0, "y": Y_TOWN + 0.02, "ry": 0.0},
        {"id": "lw_stair_foot_fifth_assay_balance_rig", "name": "OpalFordAssayBalance", "x": -6.0, "z": 46.0, "y": Y_TOWN + 0.02, "ry": 0.0},
        {"id": "frontier_barricade_toll_gate", "name": "OpalFordTollGate", "x": -98.0, "z": 6.0, "y": Y_TOWN + 0.02, "ry": PI * 0.5},
    ]
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": "OpalFordRelayStele", "x": -92.0, "z": -6.0, "y": Y_TOWN, "ry": PI * 0.5, "box": [1.8, 2.8, 1.8]},
        {"glb": "res://data/props/trade/north_rim_amber_strongbox.glb", "root": "",
         "name": "OpalFordCustomsBox", "x": -12.0, "z": 48.0, "y": Y_TOWN, "ry": 0.2, "box": [1.0, 0.8, 0.8]},
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "OpalFordWharfTools", "x": 10.0, "z": 68.0, "y": Y_TOWN, "ry": -0.2, "box": [1.0, 0.8, 0.8]},
    ]
    lamps = [
        [-8.0, -28.0, Y_TOWN], [8.0, -28.0, Y_TOWN],
        [-8.0, 26.0, Y_TOWN], [8.0, 26.0, Y_TOWN],
        [-42.0, 32.0, Y_TOWN], [42.0, 32.0, Y_TOWN],
    ]
    beacon_lights = [
        {"name": "OpalFordCrossroadsGlow", "x": 0.0, "y": Y_TOWN + 6.0, "z": 0.0, "color": [1.0, 0.84, 0.52], "energy": 2.8, "range": 52.0},
    ]

    return {
        "frame": {
            "key": "opal_ford",
            "table_id": "sopalford01",
            "name": "Ōpal-Phōrḍ — River Town Core",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_TOWN,
            "centre_local": [0.0, Y_TOWN, 0.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": [],
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": [],
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 13. ŌPAL-PHŌRḌ IRIDESCENT LOWLANDS HOUSE (`sopalfordh1` / OF.HOUSE)
# ==============================================================================
def build_opal_ford_house(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -223720.0, -52060.0
    half = 180.0
    step = 4.0
    Y_PLAT = -406.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        d = math.hypot(lx / 92.0, lz / 86.0)
        if d < 1.28:
            nat = lerp(nat, Y_PLAT, 1.0 - smoothstep(0.80, 1.24, d))
        return nat

    mask_zones = [{"cx": 0.0, "cz": 0.0, "rx": 92.0, "rz": 86.0, "r0": 0.80, "r1": 1.24, "w": 1.0}]
    write_ground_cut("opal_ford_house", px, pz, half, step, Y_PLAT, h_fn, mask_zones, edge_fade=44.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float = Y_PLAT, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    put("ofh.monastery", "qiblai", "qb_monastery", 0.0, -18.0, 0.0, Y_PLAT, spoke="turquoise")
    put("ofh.college_w", "opal-ford", "of_college_range_m", -50.0, -12.0, PI * 0.5, Y_PLAT)
    put("ofh.cell_e", "opal-ford", "of_cell_range", 50.0, -12.0, -PI * 0.5, Y_PLAT)
    put("ofh.hostel", "qiblai", "qb_hostel", -38.0, 42.0, 0.0, Y_PLAT, spoke="turquoise")
    put("ofh.gate", "qiblai", "qb_gate_temple", 0.0, 56.0, 0.0, Y_PLAT, gate=True, spoke="turquoise")
    put("ofh.chorten", "qiblai", "qb_chorten", 20.0, 58.0, 0.0, Y_PLAT)

    for gx, gz, gk in [
        (0.0, 26.0, "xa_lily_pond"),
        (-8.0, 26.0, "xa_garden_beds"),
        (8.0, 26.0, "xa_garden_beds"),
        (0.0, 34.0, "xa_garden_beds"),
    ]:
        lots.append(make_lot(cat, f"ofh.g.{int(gx)}.{int(gz)}", "xanadu-garden", gk, gx, gz, 0.0,
                             y=Y_PLAT + 0.08, y_mode="abs", garden=True))

    halls = [
        {
            "name": "OpalFordHallOfTheBow",
            "x": 38.0, "z": 36.0, "y": Y_PLAT + 0.42, "ry": 0.0,
            "w": 18.0, "d": 14.0, "h": 5.8, "plinth_depth": 5.0,
            "cols_x": 5, "cols_z": 4,
            "back_wall": "south", "step_sides": ["north"], "side_wainscot": True, "roof_tiers": 2,
            "floor_mat": "marble_floor", "plinth_mat": "slate_wall", "pillar_mat": "alabaster",
            "wall_mat": "slate_wall", "mural_mat": "moonglass", "beam_mat": "timber_beam",
            "soffit_mat": "ganch_plaster", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
            "dado_mat": "teal_tile", "carpet_mat": "turquoise_cloth",
            "stations": [
                {"id": "lw_crystal_opal_lens_lapidary_rig", "name": "OpalFordLapidaryRig", "x": 0.0, "y": 0.03, "z": 4.2, "ry": PI},
            ],
            "glbs": [
                {"glb": "res://data/xanadu/gihon_fifth_bullion_scale.glb", "root": "",
                 "name": "OpalFordHouseScale", "x": -4.6, "y": 0.03, "z": 2.4, "ry": 0.2, "box": [2.2, 2.2, 1.8]},
                {"glb": "res://data/props/trade/crown_flint_lens_case.glb", "root": "",
                 "name": "OpalFordLensCase", "x": 5.2, "y": 0.03, "z": 2.6, "ry": -0.3, "box": [1.0, 0.8, 0.8]},
            ],
            "props": [
                {"key": "xanadu_common_table", "x": -4.8, "y": 0.03, "z": -1.8, "ry": 0.0},
                {"key": "xanadu_common_chair", "x": -4.8, "y": 0.03, "z": -3.2, "ry": 0.0},
                {"key": "xanadu_court_floor_cushions", "x": 4.6, "y": 0.03, "z": -1.8, "ry": -1.57},
                {"key": "xanadu_court_lamp", "x": -5.8, "y": 0.03, "z": -4.4, "ry": 0.0},
                {"key": "xanadu_court_lamp", "x": 5.8, "y": 0.03, "z": -4.4, "ry": 0.0},
            ],
        },
    ]

    ways = [
        {"cls": "main", "w": 6.0, "pts": [[0.0, 82.0], [0.0, 56.0], [0.0, 40.0]]},
        {"cls": "side", "w": 4.8, "pts": [[-34.0, 18.0], [0.0, 18.0], [34.0, 18.0]]},
    ]
    lamps = [[-8.0, 46.0, Y_PLAT], [8.0, 46.0, Y_PLAT], [-18.0, 18.0, Y_PLAT], [18.0, 18.0, Y_PLAT]]
    beacon_lights = [
        {"name": "OpalFordBowGlow", "x": 38.0, "y": Y_PLAT + 4.4, "z": 40.0, "color": [0.24, 0.86, 0.82], "energy": 3.2, "range": 48.0},
    ]

    return {
        "frame": {
            "key": "opal_ford_house",
            "table_id": "sopalfordh1",
            "name": "Ōpal-Phōrḍ — Iridescent Lowlands House",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_PLAT,
            "centre_local": [0.0, Y_PLAT, 10.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": [],
        "stairs": [],
        "ways": ways,
        "stations": [],
        "setpieces": [],
        "halls": halls,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 14. OPAL VALLEY MINES VILLAGE (`sjuarjbku0`): Clear of Both Sinter Terraces
# ==============================================================================
def build_opal_mines(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    # Shifted 42 m north (-z) so south row sits cleanly on dry bench well clear of xd.river.18,
    # while remaining > 100 m clear of middlebed.sinter.0 and > 250 m clear of sinter.1.
    # Features a 3-bench open-cast black-opal pit carved at local (-94, -46) with battered potch-rock
    # bench walls, glowing exposed opal vein seams, two Glazier mineshaft adits (`gz-adit`, `gz-dark-adit`),
    # haul ramp/stair down into the pit, spoil heaps, and `xa_quarry_yard` on the south rim.
    px, pz = -216610.0, -49662.0
    half = 210.0
    step = 4.0
    Y_PLAT = -100.5
    PIT_X, PIT_Z = -94.0, -46.0
    Y_B1, Y_B2, Y_PF = -104.5, -108.5, -112.5

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        # Village plateau
        d = math.hypot(lx / 88.0, lz / 80.0)
        if d < 1.26:
            nat = lerp(nat, Y_PLAT, 1.0 - smoothstep(0.80, 1.22, d))
        # Open-cast opal pit plateau collar + 3 stepped excavation benches
        dp_x = abs(lx - PIT_X)
        dp_z = abs(lz - PIT_Z)
        d_pit_outer = max(dp_x / 54.0, dp_z / 44.0)
        if d_pit_outer < 1.26:
            nat = lerp(nat, Y_PLAT, 1.0 - smoothstep(0.88, 1.24, d_pit_outer))
        w_b1 = (1.0 - smoothstep(42.0, 46.0, dp_x)) * (1.0 - smoothstep(32.0, 36.0, dp_z))
        if w_b1 > 0.001:
            nat = lerp(nat, Y_B1, w_b1)
        w_b2 = (1.0 - smoothstep(30.0, 34.0, dp_x)) * (1.0 - smoothstep(22.0, 26.0, dp_z))
        if w_b2 > 0.001:
            nat = lerp(nat, Y_B2, w_b2)
        w_pf = (1.0 - smoothstep(18.0, 22.0, dp_x)) * (1.0 - smoothstep(13.0, 17.0, dp_z))
        if w_pf > 0.001:
            nat = lerp(nat, Y_PF, w_pf)
        return nat

    mask_zones = [
        {"cx": 0.0, "cz": 0.0, "rx": 88.0, "rz": 80.0, "r0": 0.80, "r1": 1.22, "w": 1.0},
        {"cx": PIT_X, "cz": PIT_Z, "rx": 58.0, "rz": 48.0, "r0": 0.82, "r1": 1.24, "w": 1.0},
    ]
    write_ground_cut("opal_mines", px, pz, half, step, Y_PLAT, h_fn, mask_zones, edge_fade=44.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float = Y_PLAT, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    put("om.barracks", "xanadu", "xa_barracks", -28.0, -24.0, 0.0)
    put("om.workshop", "xanadu", "xa_workshop", 28.0, -26.0, 0.0)
    put("om.smithy", "xanadu", "xa_smithy", 58.0, -18.0, -PI * 0.5)
    put("om.warehouse", "xanadu", "xa_warehouse", -34.0, 28.0, PI)
    put("om.quarry_yard", "xanadu", "xa_quarry_yard", -86.0, 12.0, 0.0)
    put("om.granary", "xanadu", "xa_granary", -66.0, 44.0, PI * 0.5)
    put("om.corral", "xanadu", "xa_corral", 56.0, 28.0, 0.0)
    put("om.h_poor_a", "xanadu", "xa_poor_a", 58.0, 52.0, PI)
    put("om.h_poor_b", "xanadu", "xa_poor_b", -26.0, 48.0, PI)
    put("om.h_mid_a", "xanadu", "xa_mid_a", 26.0, 48.0, PI)
    put("om.h_andean_poor", "xanadu", "xa_andean_poor", -94.0, 42.0, PI * 0.5)
    put("om.shrine", "xanadu", "xa_wayside_shrine", 0.0, 46.0, PI)
    # Two real Glazier mineshaft adit portals cut into the terraced pit highwalls (mouths flush with rock faces)
    # gz-adit bounds z in [-11.65, +5.48] (ry=PI/2 -> +x): place at PIT_X - 20.5 so mouth pops cleanly onto the pit floor!
    put("om.adit_main", "tungang", "gz-adit", PIT_X - 20.5, PIT_Z, PI * 0.5, Y_PF + 0.05, walk_through=True)
    # gz-dark-adit bounds z in [-12.7, +0.37] (ry=0 -> +z): place at PIT_Z - 21.0 on Bench 2 so mouth sits flush in view!
    put("om.adit_upper", "tungang", "gz-dark-adit", PIT_X, PIT_Z - 21.0, 0.0, Y_B2 + 0.05, walk_through=True)

    # Solid stepped potch-rock quarry bench decks + dark retaining highwalls (no green grass slivers between benches!)
    masonry = [
        # Full crushed-gravel pit floor slab + stepped dark potch-rock bench shelves covering entire excavation rim
        {"x": PIT_X, "z": PIT_Z, "w": 42.0, "d": 32.0, "y0": Y_PF - 2.0, "y1": Y_PF + 0.05, "mat": "gravel_floor"},
        # Bench 2 solid rock shelf (ring around pit floor opening; recessed cleanly around both adit portals!)
        {"x": PIT_X - 19.5, "z": PIT_Z - 20.5, "w": 29.0, "d": 12.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X + 19.5, "z": PIT_Z - 20.5, "w": 29.0, "d": 12.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X, "z": PIT_Z + 20.5, "w": 68.0, "d": 12.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X - 26.5, "z": PIT_Z - 10.0, "w": 15.0, "d": 10.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X - 26.5, "z": PIT_Z + 10.0, "w": 15.0, "d": 10.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        # Note: Bench 2 east gap kept open around PIT_Z for the walkable haul ramp/stair
        {"x": PIT_X + 26.5, "z": PIT_Z - 9.5, "w": 15.0, "d": 11.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X + 26.5, "z": PIT_Z + 9.5, "w": 15.0, "d": 11.0, "y0": Y_PF - 2.0, "y1": Y_B2 + 0.05, "mat": "potch_rock"},
        # Bench 1 solid rock shelf (ring around Bench 2 opening x in [PIT_X-32..+32], z in [PIT_Z-25..+25])
        {"x": PIT_X, "z": PIT_Z - 30.5, "w": 92.0, "d": 12.0, "y0": Y_B2 - 2.0, "y1": Y_B1 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X, "z": PIT_Z + 30.5, "w": 92.0, "d": 12.0, "y0": Y_B2 - 2.0, "y1": Y_B1 + 0.05, "mat": "potch_rock"},
        {"x": PIT_X - 38.5, "z": PIT_Z, "w": 15.0, "d": 50.0, "y0": Y_B2 - 2.0, "y1": Y_B1 + 0.05, "mat": "potch_rock"},
        # Solid pit-rim retaining curbs at Y_PLAT
        {"x": PIT_X, "z": PIT_Z - 37.5, "w": 94.0, "d": 3.0, "y0": Y_B1 - 0.5, "y1": Y_PLAT + 0.2, "mat": "potch_rock"},
        {"x": PIT_X - 46.5, "z": PIT_Z, "w": 3.0, "d": 76.0, "y0": Y_B1 - 0.5, "y1": Y_PLAT + 0.2, "mat": "potch_rock"},
        {"x": PIT_X, "z": PIT_Z + 37.5, "w": 94.0, "d": 3.0, "y0": Y_B1 - 0.5, "y1": Y_PLAT + 0.2, "mat": "potch_rock"},
        # Exposed iridescent black-opal seam bands gleaming along the cut bench faces
        {"x": PIT_X, "z": PIT_Z - 14.4, "w": 36.0, "d": 0.55, "y0": Y_PF + 1.4, "y1": Y_PF + 2.3, "mat": "opal_vein", "collide": False},
        {"x": PIT_X - 20.0, "z": PIT_Z - 24.4, "w": 22.0, "d": 0.55, "y0": Y_B2 + 1.3, "y1": Y_B2 + 2.2, "mat": "opal_vein", "collide": False},
        {"x": PIT_X + 20.0, "z": PIT_Z - 24.4, "w": 22.0, "d": 0.55, "y0": Y_B2 + 1.3, "y1": Y_B2 + 2.2, "mat": "opal_vein", "collide": False},
        {"x": PIT_X - 31.0, "z": PIT_Z - 11.0, "w": 0.55, "d": 22.0, "y0": Y_B2 + 1.3, "y1": Y_B2 + 2.2, "mat": "opal_vein", "collide": False},
        {"x": PIT_X - 31.0, "z": PIT_Z + 12.0, "w": 0.55, "d": 18.0, "y0": Y_B2 + 1.3, "y1": Y_B2 + 2.2, "mat": "opal_vein", "collide": False},
        # Stepped spoil rubble heaps flanking the pit rim
        {"x": PIT_X - 42.0, "z": PIT_Z - 54.0, "w": 22.0, "d": 18.0, "y0": Y_PLAT - 2.0, "y1": Y_PLAT + 4.8, "batter": 0.35, "mat": "potch_rock"},
        {"x": PIT_X - 48.0, "z": PIT_Z + 38.0, "w": 18.0, "d": 16.0, "y0": Y_PLAT - 2.0, "y1": Y_PLAT + 3.6, "batter": 0.35, "mat": "potch_rock"},
        {"x": PIT_X + 18.0, "z": PIT_Z - 52.0, "w": 18.0, "d": 14.0, "y0": Y_PLAT - 2.0, "y1": Y_PLAT + 3.4, "batter": 0.35, "mat": "gravel_floor"},
    ]
    # Walkable stone haul stair/ramp from village rim down into the pit floor
    stairs = [
        {"a": [PIT_X + 46.0, PIT_Z], "b": [PIT_X + 18.0, PIT_Z], "y0": Y_PLAT + 0.05, "y1": Y_PF + 0.05, "w": 5.2},
    ]

    halls = [
        {
            "name": "OpalMinesAssayHall",
            "x": 24.0, "z": 28.0, "y": Y_PLAT + 0.42, "ry": 0.0,
            "w": 18.0, "d": 12.0, "h": 5.4, "plinth_depth": 4.8,
            "cols_x": 5, "cols_z": 4,
            "back_wall": "north", "step_sides": ["south"], "side_wainscot": True, "roof_tiers": 1,
            "floor_mat": "marble_floor", "plinth_mat": "slate_wall", "pillar_mat": "alabaster",
            "wall_mat": "slate_wall", "mural_mat": "moonglass", "beam_mat": "timber_beam",
            "soffit_mat": "ganch_plaster", "roof_mat": "slate_wall", "trim_mat": "bronze_trim",
            "dado_mat": "teal_tile", "carpet_mat": "azure_cloth",
            "stations": [
                {"id": "lightwall_lapidary_wheel", "name": "MinesLapidaryWheel", "x": -3.2, "y": 0.03, "z": -3.8, "ry": 0.0},
                {"id": "lw_crystal_opal_lens_lapidary_rig", "name": "MinesLensLapidary", "x": 3.4, "y": 0.03, "z": -3.8, "ry": 0.0},
            ],
            "glbs": [
                {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Laitwal_VeinRegisterAndMoonglassLamp",
                 "name": "MinesVeinRegister", "x": -6.2, "y": 0.03, "z": -2.2, "ry": 0.4, "box": [2.0, 2.2, 1.6]},
                {"glb": "res://data/props/trade/north_rim_amber_strongbox.glb", "root": "",
                 "name": "MinesOpalStrongbox", "x": 6.4, "y": 0.03, "z": 1.6, "ry": -0.2, "box": [1.0, 0.8, 0.8]},
                {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
                 "name": "MinesToolChest", "x": -6.2, "y": 0.03, "z": 2.4, "ry": 0.1, "box": [1.0, 0.8, 0.8]},
            ],
            "props": [
                {"key": "xanadu_trade_display", "x": 6.2, "y": 0.03, "z": -1.4, "ry": -1.57},
                {"key": "xanadu_trade_bin", "x": -6.2, "y": 0.03, "z": 0.4, "ry": 1.57},
                {"key": "xanadu_common_hearth", "x": 3.6, "y": 0.03, "z": 2.2, "ry": PI},
                {"key": "xanadu_common_lamp", "x": -5.6, "y": 0.03, "z": 3.8, "ry": 0.0},
                {"key": "xanadu_common_lamp", "x": 5.6, "y": 0.03, "z": 3.8, "ry": 0.0},
            ],
        },
    ]

    ways = [
        {"cls": "main", "w": 6.0, "pts": [[-64.0, 0.0], [0.0, 0.0], [64.0, 0.0]]},
        {"cls": "main", "w": 6.0, "pts": [[0.0, -48.0], [0.0, 0.0], [0.0, 42.0]]},
        {"cls": "side", "w": 5.0, "pts": [[-48.0, -46.0], [-18.0, -46.0], [0.0, -46.0]]},
    ]
    stations = [
        {"id": "xau_rocker_cradle", "name": "MinesRockerCradle", "x": 38.0, "z": 6.0, "y": Y_PLAT + 0.02, "ry": 0.0},
        {"id": "xau_sultans_assay_balance_case", "name": "MinesAssayBalance", "x": 0.0, "z": -4.0, "y": Y_PLAT + 0.02, "ry": 0.0},
        {"id": "xau_horse_whim_hoist", "name": "MinesPitHoist", "x": PIT_X + 12.0, "z": PIT_Z + 4.0, "y": Y_PF + 0.06, "ry": 0.0},
        {"id": "xau_adit_ventilation_bellows", "name": "MinesAditBellows", "x": PIT_X - 10.0, "z": PIT_Z + 8.0, "y": Y_PF + 0.06, "ry": PI * 0.5},
    ]
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": "MinesRelayStele", "x": -12.0, "z": 48.0, "y": Y_PLAT, "ry": 0.0, "box": [1.8, 2.8, 1.8]},
        {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
         "name": "MinesPitPowder", "x": PIT_X - 8.0, "z": PIT_Z - 8.0, "y": Y_PF + 0.06, "ry": 0.2, "box": [0.8, 0.9, 0.8]},
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "MinesPitTools", "x": PIT_X + 6.0, "z": PIT_Z - 8.0, "y": Y_PF + 0.06, "ry": -0.3, "box": [1.0, 0.8, 0.8]},
    ]
    lamps = [
        [-8.0, -18.0, Y_PLAT], [8.0, -18.0, Y_PLAT], [-8.0, 22.0, Y_PLAT], [8.0, 22.0, Y_PLAT],
        [PIT_X - 14.0, PIT_Z - 6.0, Y_PF], [PIT_X - 14.0, PIT_Z + 6.0, Y_PF],
    ]
    beacon_lights = [
        {"name": "MinesAssayGlow", "x": 24.0, "y": Y_PLAT + 4.0, "z": 28.0, "color": [0.95, 0.80, 0.48], "energy": 2.6, "range": 42.0},
        {"name": "OpalPitVeinGlow", "x": PIT_X - 10.0, "y": Y_PF + 4.5, "z": PIT_Z, "color": [0.22, 0.88, 0.92], "energy": 3.4, "range": 52.0},
    ]

    return {
        "frame": {
            "key": "opal_mines",
            "table_id": "sjuarjbku0",
            "name": "Opal Valley Mines — Miners' Village",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_PLAT,
            "centre_local": [-28.0, Y_PLAT, -12.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": stairs,
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": halls,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 15. OPAL VALLEY MINES TWIN ADIT HAUL YARDS (`sjuarjbku1`)
# ==============================================================================
def build_opal_adits(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -216551.0, -48997.0
    half = 220.0
    step = 4.0
    DATUM = 16.0
    Y_A0 = -9.0
    Y_A1 = 41.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        d0 = math.hypot((lx + 117.0) / 44.0, (lz + 68.0) / 34.0)
        d1 = math.hypot((lx - 116.0) / 44.0, (lz - 67.0) / 34.0)
        if d0 < 1.28:
            nat = lerp(nat, Y_A0, 1.0 - smoothstep(0.78, 1.24, d0))
        if d1 < 1.28:
            nat = lerp(nat, Y_A1, 1.0 - smoothstep(0.78, 1.24, d1))
        return nat

    mask_zones = [
        {"cx": -117.0, "cz": -68.0, "rx": 44.0, "rz": 34.0, "r0": 0.78, "r1": 1.24, "w": 1.0},
        {"cx": 116.0, "cz": 67.0, "rx": 44.0, "rz": 34.0, "r0": 0.78, "r1": 1.24, "w": 1.0},
    ]
    write_ground_cut("opal_adits", px, pz, half, step, DATUM, h_fn, mask_zones, edge_fade=44.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # Adit 0 Yard (Y_A0 = -9.0)
    put("oa.a0.workshop", "xanadu", "xa_workshop", -130.0, -74.0, 0.0, Y_A0)
    put("oa.a0.bunk", "xanadu", "xa_poor_a", -98.0, -74.0, 0.0, Y_A0)
    # Adit 1 Yard (Y_A1 = +41.0)
    put("oa.a1.workshop", "xanadu", "xa_workshop", 102.0, 60.0, 0.0, Y_A1)
    put("oa.a1.bunk", "xanadu", "xa_poor_a", 134.0, 60.0, 0.0, Y_A1)

    # Battered stone retaining revetments on the downhill (-z) lip of each pocket bench
    masonry = [
        {"x": -114.0, "z": -96.0, "w": 68.0, "d": 3.4, "y0": Y_A0 - 16.0, "y1": Y_A0 + 0.1, "batter": 0.14, "mat": "terrace_stone"},
        {"x": 118.0, "z": 39.0, "w": 68.0, "d": 3.4, "y0": Y_A1 - 16.0, "y1": Y_A1 + 0.1, "batter": 0.14, "mat": "terrace_stone"},
    ]
    ways = [
        {"cls": "side", "w": 4.5, "pts": [[-114.0, -56.0], [-40.0, -24.0], [40.0, 22.0], [114.0, 74.0]]},
    ]
    stations = [
        {"id": "xau_horse_whim_hoist", "name": "Adit0Hoist", "x": -112.0, "z": -55.0, "ry": 0.0},
        {"id": "xau_adit_ventilation_bellows", "name": "Adit0Bellows", "x": -134.0, "z": -55.0, "ry": 0.0},
        {"id": "xau_rag_and_chain_pump", "name": "Adit0Pump", "x": -98.0, "z": -55.0, "ry": 0.0},
        {"id": "xau_horse_whim_hoist", "name": "Adit1Hoist", "x": 118.0, "z": 79.0, "ry": 0.0},
        {"id": "xau_adit_ventilation_bellows", "name": "Adit1Bellows", "x": 98.0, "z": 79.0, "ry": 0.0},
        {"id": "xau_rag_and_chain_pump", "name": "Adit1Pump", "x": 130.0, "z": 79.0, "ry": 0.0},
    ]
    setpieces = [
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "Adit0Tools", "x": -114.0, "z": -82.0, "y": Y_A0, "ry": 0.0, "box": [1.0, 0.8, 0.8]},
        {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
         "name": "Adit0Powder", "x": -142.0, "z": -60.0, "y": Y_A0, "ry": 0.2, "box": [0.8, 0.9, 0.8]},
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "Adit1Tools", "x": 118.0, "z": 54.0, "y": Y_A1, "ry": 0.0, "box": [1.0, 0.8, 0.8]},
        {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
         "name": "Adit1Powder", "x": 90.0, "z": 74.0, "y": Y_A1, "ry": -0.2, "box": [0.8, 0.9, 0.8]},
    ]
    lamps = [
        [-114.0, -64.0, Y_A0], [-134.0, -64.0, Y_A0],
        [114.0, 70.0, Y_A1], [134.0, 70.0, Y_A1],
    ]
    beacon_lights = [
        {"name": "Adit0Lantern", "x": -114.0, "y": Y_A0 + 4.5, "z": -64.0, "color": [1.0, 0.78, 0.42], "energy": 2.4, "range": 38.0},
        {"name": "Adit1Lantern", "x": 118.0, "y": Y_A1 + 4.5, "z": 70.0, "color": [1.0, 0.78, 0.42], "energy": 2.4, "range": 38.0},
    ]

    return {
        "frame": {
            "key": "opal_adits",
            "table_id": "sjuarjbku1",
            "name": "Opal Valley Mines — Twin Adit Haul Yards",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": DATUM,
            "centre_local": [0.0, DATUM, 0.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": [],
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 10. HOUSE OF THE TEMPEST (`stempest0001`): Violet Storm Dzong on the West Arm
# ==============================================================================
def build_tempest(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    # Approved frame from SOUTH-SURVEY.md: pin [-232849.9, -53215.8], rot = +30 deg, mean_h = -298.1 m, relief = 16.6 m.
    px, pz = -232849.9, -53215.8
    rot_rad = math.radians(30.0)
    ca, sa = math.cos(rot_rad), math.sin(rot_rad)
    y_plat = -298.0
    half = 260.0
    step = 4.0

    def h_fn(lx: float, lz: float) -> float:
        # Match Godot Basis(Vector3.UP, rot_rad): x = lx*cos + lz*sin, z = -lx*sin + lz*cos
        nat = G.h(px + lx * ca + lz * sa, pz - lx * sa + lz * ca)
        wx = 1.0 - smoothstep(116.0, 162.0, abs(lx))
        wz = 1.0 - smoothstep(156.0, 206.0, abs(lz))
        w = wx * wz
        if w > 0.001:
            nat = lerp(nat, y_plat, w)
        return nat

    mask_zones = [{"cx": 0.0, "cz": 8.0, "rx": 124.0, "rz": 172.0, "r0": 0.82, "r1": 1.24, "w": 1.0}]
    write_ground_cut("tempest", px, pz, half, step, y_plat, h_fn, mask_zones, edge_fade=56.0)

    lots: list[dict] = []
    masonry: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # Concentric dzong from godot/data/kits/tempest.glb (outer & inner share blueprint origin + barbican at z=+163.45)
    put("tp.outer", "tempest", "xa_tempest_outer", 0.0, 0.0, 0.0, y_plat, walk_through=True, spoke="violet")
    # Inner ward sits on top of the 4 m talus (80t-tp-plan-data.js:126: local y=0 -> world y_plat + 4.0)
    put("tp.inner", "tempest", "xa_tempest_inner", 0.0, 0.0, 0.0, y_plat + 4.0, walk_through=True, spoke="violet")
    # Hosted Qiblai great monastery inside the inner ward (tempest_plan.json: rect [-20,32,-26,26], y=4, gate facing east/+z)
    put("tp.monastery", "qiblai", "qb_monastery", 0.0, 0.0, 0.0, y_plat + 4.0, spoke="violet")

    # Outer skirt retaining plinth along the crest drop
    masonry.append({"x": 0.0, "z": -146.0, "w": 212.0, "d": 4.0, "y0": y_plat - 26.0, "y1": y_plat + 0.1, "batter": 0.12, "mat": "terrace_stone"})

    ways = [
        {"cls": "main", "w": 7.0, "pts": [[0.0, 210.0], [0.0, 165.0], [0.0, 128.0], [0.0, 56.0]]},
        {"cls": "side", "w": 5.0, "pts": [[-105.0, 16.0], [105.0, 16.0]]},
    ]
    lamps = [[-8.0, 168.0, y_plat], [8.0, 168.0, y_plat], [-8.0, 138.0, y_plat], [8.0, 138.0, y_plat],
             [-8.0, 62.0, y_plat], [8.0, 62.0, y_plat]]
    beacon_lights = [
        {"name": "TempestStormBeaconGlow", "x": 0.0, "y": y_plat + 33.5, "z": 55.0, "color": [0.76, 0.56, 1.0], "energy": 3.2, "range": 72.0}
    ]

    return {
        "frame": {
            "key": "tempest",
            "table_id": "stempest0001",
            "name": "House of the Tempest — Violet Storm Dzong",
            "origin_sphere": [px, pz],
            "rot_rad": round(rot_rad, 6),
            "datum_m": y_plat,
            "centre_local": [0.0, y_plat, 0.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": [
            {"a": [0.0, 64.0], "b": [0.0, 42.0], "y0": y_plat + 0.05, "y1": y_plat + 4.0, "w": 3.8},
        ],
        "ways": ways,
        "stations": [
            {"id": "tempest_archery_butts_and_target_wheel", "name": "TempestArcheryRange", "x": -66.0, "z": 12.0, "y": y_plat + 0.04, "ry": 0.0},
        ],
        "setpieces": [
            {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
             "name": "TempestRelayStele", "x": -12.0, "z": 176.0, "ry": 0.0, "box": [1.8, 2.8, 1.8]},
        ],
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 16..22. STRONGWALL WATCH-LINE POSTS (`post_g1..g3`, `post_r1..r3`) & TEMPEST LOOKOUT
# ==============================================================================
def build_watch_post(G: DrawnGroundSampler, cat: KitCatalog, site_key: str, table_id: str, title: str,
                     px: float, pz: float, y_plat: float, heavy_bastion: bool = False,
                     mast_h: float = 0.0, use_searchlight: bool = False, with_toll: bool = False) -> dict:
    half = 110.0
    step = 4.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        d = math.hypot(lx / 42.0, lz / 38.0)
        if d < 1.32:
            nat = lerp(nat, y_plat, 1.0 - smoothstep(0.76, 1.28, d))
        return nat

    mask_zones = [{"cx": 0.0, "cz": 0.0, "rx": 44.0, "rz": 40.0, "r0": 0.78, "r1": 1.26, "w": 1.0}]
    write_ground_cut(site_key, px, pz, half, step, y_plat, h_fn, mask_zones, edge_fade=32.0)

    lots: list[dict] = []
    masonry: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float = y_plat, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    pfx = site_key
    # Hollow watch house (`xa_watch`, 26x20x20) + auxiliary post/tower + cistern/shrine
    put(f"{pfx}.watch", "xanadu", "xa_watch", -8.0, -8.0, 0.0)
    if heavy_bastion:
        put(f"{pfx}.tower", "xanadu-citadel", "xa_slate_tower", 18.0, -10.0, 0.0)
        put(f"{pfx}.shrine", "marches", "mr_wayside_shrine", 18.0, 12.0, 0.0)
        # Split front retaining wall cleanly around the x=0 approach road and keep ends inside the flat pad
        masonry.append({"x": -14.25, "z": 22.0, "w": 19.5, "d": 3.4, "y0": y_plat - 14.0, "y1": y_plat + 0.1, "batter": 0.10, "mat": "terrace_stone"})
        masonry.append({"x": 14.25, "z": 22.0, "w": 19.5, "d": 3.4, "y0": y_plat - 14.0, "y1": y_plat + 0.1, "batter": 0.10, "mat": "terrace_stone"})
        masonry.append({"x": 0.0, "z": -22.0, "w": 48.0, "d": 3.4, "y0": y_plat - 14.0, "y1": y_plat + 0.1, "batter": 0.10, "mat": "terrace_stone"})
    else:
        put(f"{pfx}.post", "xanadu-citadel", "xa_fort_post", 18.0, -6.0, -PI * 0.5)
        put(f"{pfx}.cistern", "marches", "mr_cistern", -18.0, 16.0, 0.0)
        put(f"{pfx}.shrine", "marches", "mr_wayside_shrine", 16.0, 16.0, 0.0)
        # Split front retaining wall cleanly around the x=0 approach road (gap x in [-4.5, +4.5])
        masonry.append({"x": -13.25, "z": 24.0, "w": 17.5, "d": 3.0, "y0": y_plat - 10.0, "y1": y_plat + 0.1, "batter": 0.08, "mat": "terrace_stone"})
        masonry.append({"x": 13.25, "z": 24.0, "w": 17.5, "d": 3.0, "y0": y_plat - 10.0, "y1": y_plat + 0.1, "batter": 0.08, "mat": "terrace_stone"})

    sig_h = mast_h if mast_h > 0.0 else 4.0
    sig_x, sig_z = (22.0, 2.0) if not heavy_bastion else (20.0, 1.0)
    # 3-tier stepped slate/stone beacon pier (keeps exact top elevation sig_h for sightline clearance)
    base_h = min(2.2, sig_h * 0.28)
    masonry.append({"x": sig_x, "z": sig_z, "w": 5.0, "d": 5.0, "y0": y_plat - 1.5, "y1": y_plat + base_h, "batter": 0.04, "mat": "slate_wall"})
    masonry.append({"x": sig_x, "z": sig_z, "w": 3.2, "d": 3.2, "y0": y_plat + base_h - 0.1, "y1": y_plat + sig_h - 0.55, "batter": 0.03, "mat": "terrace_stone"})
    masonry.append({"x": sig_x, "z": sig_z, "w": 4.6, "d": 4.6, "y0": y_plat + sig_h - 0.55, "y1": y_plat + sig_h, "mat": "flagstone"})
    sig_id = "beacon_shutter_searchlight" if use_searchlight else "flashing_eye_heliograph"
    stations = [
        {"id": sig_id, "name": f"{pfx}_SignalRig", "x": sig_x, "z": sig_z, "y": y_plat + sig_h + 0.02, "ry": 0.0},
    ]
    if with_toll:
        stations.append({"id": "frontier_barricade_toll_gate", "name": f"{pfx}_TollGate", "x": -2.0, "z": 28.0, "y": y_plat + 0.02, "ry": 0.0})
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": f"{pfx}_RelayStele", "x": -8.0, "z": 16.0, "y": y_plat, "ry": 0.0, "box": [1.8, 2.8, 1.8]},
        {"glb": "res://data/props/world/xanadu_frontier_props_kit.glb", "root": "Marches_MatchlockArmoryRack",
         "name": f"{pfx}_Armory", "x": 6.0, "z": 14.0, "y": y_plat, "ry": 0.0, "box": [2.2, 1.5, 0.8]},
    ]
    ways = [
        {"cls": "main", "w": 5.0, "pts": [[0.0, 30.0], [0.0, 12.0], [0.0, -4.0]]},
    ]
    lamps = [[-8.0, 10.0, y_plat], [8.0, 10.0, y_plat]]
    beacon_lights = [
        {"name": f"{pfx}_SignalGlow", "x": sig_x, "y": y_plat + sig_h + 2.4, "z": sig_z,
         "color": [1.0, 0.84, 0.44], "energy": 3.4, "range": 56.0},
    ]

    return {
        "frame": {
            "key": site_key,
            "table_id": table_id,
            "name": title,
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": y_plat,
            "centre_local": [0.0, y_plat, 0.0],
            "mount_r": 6500.0,
            "drop_r": 11500.0,
            "keep_radius": 52.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": [],
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 23. GOLDEN TEARS' SEASONAL RIFT CAMP (`stearscamp01`): Tented Meadow Camp
# ==============================================================================
def build_tears_camp(G: DrawnGroundSampler, cat: KitCatalog) -> dict:
    px, pz = -237157.7, -52157.5
    half = 140.0
    step = 4.0
    Y_PLAT = -674.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        d = math.hypot(lx / 76.0, lz / 68.0)
        if d < 1.28:
            nat = lerp(nat, Y_PLAT, 1.0 - smoothstep(0.78, 1.24, d))
        return nat

    mask_zones = [{"cx": 0.0, "cz": 0.0, "rx": 78.0, "rz": 70.0, "r0": 0.78, "r1": 1.24, "w": 1.0}]
    write_ground_cut("tears_camp", px, pz, half, step, Y_PLAT, h_fn, mask_zones, edge_fade=36.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float = Y_PLAT, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    put("tc.pavilion", "desert-nomads", "tent-pavilion", 0.0, -18.0, 0.0)
    put("tc.bayt", "desert-nomads", "tent-bayt-great", -30.0, -24.0, PI * 0.25)
    put("tc.smithy_tent", "desert-nomads", "tent-smithy", 28.0, -24.0, -PI * 0.25)
    put("tc.warband_w", "desert-nomads", "tent-square-great", -34.0, 14.0, PI * 0.5)
    put("tc.warband_e", "desert-nomads", "tent-square-great", 34.0, 14.0, -PI * 0.5)
    put("tc.q0", "desert-nomads", "tent-square-small", -16.0, 36.0, 0.0)
    put("tc.q1", "desert-nomads", "tent-square-small", 16.0, 36.0, 0.0)
    put("tc.q2", "desert-nomads", "tent-square-small", 0.0, 40.0, 0.0)
    put("tc.corral", "xanadu", "xa_corral", 48.0, -4.0, 0.0)

    halls = [
        {
            "name": "TearsCommandPavilion",
            "x": 0.0, "z": 18.0, "y": Y_PLAT + 0.42, "ry": 0.0,
            "w": 14.0, "d": 10.0, "h": 4.8, "plinth_depth": 4.0,
            "cols_x": 4, "cols_z": 3,
            "back_wall": "south", "step_sides": ["north"], "side_wainscot": False, "roof_tiers": 1,
            "floor_mat": "timber_beam", "plinth_mat": "slate_wall", "pillar_mat": "timber_beam",
            "wall_mat": "slate_wall", "mural_mat": "ganch_plaster", "beam_mat": "timber_beam",
            "soffit_mat": "ganch_plaster", "roof_mat": "azure_cloth", "trim_mat": "bronze_trim",
            "dado_mat": "azure_cloth", "carpet_mat": "turquoise_cloth",
            "stations": [
                {"id": "war_principia_command_map_table_rig", "name": "TearsCommandMap", "x": 0.0, "y": 0.03, "z": 2.4, "ry": PI},
            ],
            "glbs": [
                {"glb": "res://data/props/trade/north_rim_amber_strongbox.glb", "root": "",
                 "name": "TearsPayChest", "x": 4.4, "y": 0.03, "z": 2.6, "ry": -0.2, "box": [1.0, 0.8, 0.8]},
            ],
            "props": [
                {"key": "xanadu_common_low_table", "x": -4.0, "y": 0.03, "z": -1.6, "ry": 0.0},
                {"key": "xanadu_court_floor_cushions", "x": -4.0, "y": 0.03, "z": 0.4, "ry": 0.0},
                {"key": "xanadu_common_table", "x": 4.2, "y": 0.03, "z": -1.4, "ry": -1.57},
                {"key": "xanadu_common_stool", "x": 2.8, "y": 0.03, "z": -1.4, "ry": 0.0},
                {"key": "xanadu_common_lamp", "x": -5.0, "y": 0.03, "z": 2.8, "ry": 0.0},
                {"key": "xanadu_common_lamp", "x": 5.0, "y": 0.03, "z": -2.8, "ry": 0.0},
            ],
        },
    ]
    stations = [
        {"id": "war_camp_mobile_forge_wain_rig", "name": "TearsForgeWain", "x": 20.0, "z": -6.0, "y": Y_PLAT + 0.02, "ry": -0.4},
        {"id": "war_camp_kazan_field_kitchen_rig", "name": "TearsFieldKitchen", "x": -20.0, "z": -6.0, "y": Y_PLAT + 0.02, "ry": 0.4},
        {"id": "war_chirurgeon_triage_tent_table_rig", "name": "TearsTriage", "x": -42.0, "z": -4.0, "y": Y_PLAT + 0.02, "ry": 0.5},
        {"id": "war_legion_cornu_muster_post_rig", "name": "TearsMusterPost", "x": 0.0, "z": -2.0, "y": Y_PLAT + 0.02, "ry": 0.0},
        {"id": "dlv_expedition_camp_map_brazier_rig", "name": "TearsCampBrazier", "x": 11.0, "z": -6.5, "y": Y_PLAT + 0.02, "ry": -0.3},
    ]
    setpieces = [
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "TearsSupplyChest", "x": 14.0, "z": -18.0, "y": Y_PLAT, "ry": 0.2, "box": [1.0, 0.8, 0.8]},
        {"glb": "res://data/props/trade/xw_powder_keg.glb", "root": "",
         "name": "TearsPowderKeg", "x": -14.0, "z": -18.0, "y": Y_PLAT, "ry": -0.2, "box": [0.8, 0.9, 0.8]},
    ]
    ways = [
        {"cls": "side", "w": 4.8, "pts": [[-50.0, 0.0], [0.0, 0.0], [36.0, 0.0]]},
        {"cls": "side", "w": 4.8, "pts": [[0.0, -32.0], [0.0, 12.0]]},
    ]
    lamps = [[-8.0, -10.0, Y_PLAT], [8.0, -10.0, Y_PLAT], [-8.0, 8.0, Y_PLAT], [8.0, 8.0, Y_PLAT]]
    beacon_lights = [
        {"name": "TearsCampFireGlow", "x": 0.0, "y": Y_PLAT + 4.2, "z": -2.0, "color": [1.0, 0.68, 0.30], "energy": 3.0, "range": 48.0},
    ]

    return {
        "frame": {
            "key": "tears_camp",
            "table_id": "stearscamp01",
            "name": "Golden Tears — Seasonal Rift Camp",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_PLAT,
            "centre_local": [0.0, Y_PLAT, 0.0],
            "mount_r": 6500.0,
            "drop_r": 11500.0,
            "keep_radius": 82.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": [],
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": halls,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


# ==============================================================================
# 24. KŌLḌ-LŌḌ (`sxangold01`): Gold March Mines (uses koldlod/kits/xanadu.glb)
# ==============================================================================
def build_koldlod(G: DrawnGroundSampler, kl_cat: KitCatalog) -> dict:
    px, pz = -230258.7, -48652.6
    half = 260.0
    step = 4.0
    Y_MILL = 664.0
    Y_ADIT = 684.0

    def h_fn(lx: float, lz: float) -> float:
        nat = G.h(px + lx, pz + lz)
        w_mill = (1.0 - smoothstep(92.0, 126.0, abs(lx))) * (
            smoothstep(-206.0, -184.0, lz) * (1.0 - smoothstep(-58.0, -34.0, lz))
        )
        w_adit = (1.0 - smoothstep(104.0, 136.0, abs(lx))) * (
            smoothstep(58.0, 78.0, lz) * (1.0 - smoothstep(176.0, 200.0, lz))
        )
        if w_mill > 0.001:
            nat = lerp(nat, Y_MILL, w_mill)
        if w_adit > 0.001:
            nat = lerp(nat, Y_ADIT, w_adit)
        return nat

    mask_zones = [
        {"cx": 0.0, "cz": -124.0, "rx": 124.0, "rz": 88.0, "r0": 0.88, "r1": 1.24, "w": 1.0},
        {"cx": 0.0, "cz": 124.0, "rx": 118.0, "rz": 68.0, "r0": 0.84, "r1": 1.24, "w": 1.0},
    ]
    write_ground_cut("koldlod", px, pz, half, step, Y_MILL, h_fn, mask_zones, edge_fade=44.0)

    lots: list[dict] = []

    def put(lid: str, kit: str, key: str, x: float, z: float, ry: float, y: float, **kw) -> None:
        ym = kw.pop("y_mode", "abs")
        lots.append(make_lot(kl_cat, lid, kit, key, x, z, ry, y=round(y, 2), y_mode=ym, **kw))

    # Upper Adit Camp (Y_ADIT = +684.0): 3 xa_mine_head adits cut into the rising southern outcrop
    put("kl.adit.1", "xanadu", "xa_mine_head", -60.0, 160.0, PI, Y_ADIT)
    put("kl.adit.2", "xanadu", "xa_mine_head", 0.0, 160.0, PI, Y_ADIT)
    put("kl.adit.3", "xanadu", "xa_mine_head", 60.0, 160.0, PI, Y_ADIT)
    put("kl.sorting_shed", "xanadu", "xa_sorting_shed", 0.0, 118.0, 0.0, Y_ADIT)
    put("kl.bunk.0", "xanadu", "xa_mine_bunkhouse", -64.0, 120.0, 0.0, Y_ADIT)
    put("kl.bunk.1", "xanadu", "xa_mine_bunkhouse", -64.0, 102.0, 0.0, Y_ADIT)
    put("kl.cookhouse", "xanadu", "xa_poor_a", 58.0, 118.0, 0.0, Y_ADIT)
    put("kl.shrine", "xanadu", "xa_wayside_shrine", 84.0, 118.0, 0.0, Y_ADIT)

    # Lower Mill Camp (Y_MILL = +664.0)
    put("kl.stamp_mill", "xanadu", "xa_stamp_mill", 56.0, -108.0, PI, Y_MILL)
    put("kl.smithy", "xanadu", "xa_smithy", -18.0, -82.0, PI * 0.5, Y_MILL)
    put("kl.granary", "xanadu", "xa_granary", -18.0, -116.0, PI * 0.5, Y_MILL)
    put("kl.workshop", "xanadu", "xa_workshop", -18.0, -148.0, PI * 0.5, Y_MILL)
    put("kl.warehouse", "xanadu", "xa_warehouse", -58.0, -122.0, PI * 0.5, Y_MILL)
    put("kl.overseer", "xanadu", "xa_rich_a", -64.0, -76.0, PI * 0.5, Y_MILL)
    put("kl.corral", "xanadu", "xa_corral", 50.0, -154.0, 0.0, Y_MILL)
    put("kl.tears_watch", "xanadu-citadel", "xa_fort_post", 6.0, -172.0, PI * 0.5, Y_MILL)
    put("kl.sluice", "xanadu", "xa_placer_sluice", 86.0, -146.0, PI, Y_MILL)

    # Dark potch-rock outcrop backing with tapered shoulders, gold-gossan quartz vein reef, spoil & tailings heaps
    masonry = [
        {"x": 0.0, "z": 177.0, "w": 144.0, "d": 10.0, "y0": Y_ADIT - 1.0, "y1": Y_ADIT + 13.0, "batter": 0.18, "mat": "potch_rock"},
        {"x": -78.0, "z": 176.0, "w": 28.0, "d": 12.0, "y0": Y_ADIT - 1.0, "y1": Y_ADIT + 8.5, "batter": 0.28, "mat": "potch_rock"},
        {"x": 78.0, "z": 176.0, "w": 28.0, "d": 12.0, "y0": Y_ADIT - 1.0, "y1": Y_ADIT + 8.5, "batter": 0.28, "mat": "potch_rock"},
        {"x": -30.0, "z": 170.4, "w": 22.0, "d": 0.9, "y0": Y_ADIT + 5.2, "y1": Y_ADIT + 6.4, "mat": "gossan_gold", "collide": False},
        {"x": 30.0, "z": 170.4, "w": 22.0, "d": 0.9, "y0": Y_ADIT + 5.8, "y1": Y_ADIT + 7.0, "mat": "gossan_gold", "collide": False},
        {"x": -86.0, "z": 148.0, "w": 18.0, "d": 14.0, "y0": Y_ADIT - 1.0, "y1": Y_ADIT + 3.8, "batter": 0.38, "mat": "potch_rock"},
        {"x": 86.0, "z": -118.0, "w": 18.0, "d": 14.0, "y0": Y_MILL - 1.0, "y1": Y_MILL + 2.4, "batter": 0.40, "mat": "tailings_sand"},
    ]
    halls = [
        {
            "name": "KoldLodTallyAssayHall",
            "x": 20.0, "z": 86.0, "y": Y_ADIT + 0.42, "ry": 0.0,
            "w": 16.0, "d": 12.0, "h": 5.2, "plinth_depth": 4.8,
            "cols_x": 4, "cols_z": 4,
            "back_wall": "south", "step_sides": ["north"], "side_wainscot": True, "roof_tiers": 1,
            "floor_mat": "marble_floor", "plinth_mat": "slate_wall", "pillar_mat": "alabaster",
            "wall_mat": "slate_wall", "mural_mat": "ganch_plaster", "beam_mat": "timber_beam",
            "soffit_mat": "ganch_plaster", "roof_mat": "slate_wall", "trim_mat": "bronze_trim",
            "dado_mat": "sandstone_ashlar", "carpet_mat": "azure_cloth",
            "stations": [
                {"id": "xau_sultans_assay_balance_case", "name": "KoldLodAssayBalance", "x": 0.0, "y": 0.03, "z": 3.4, "ry": PI},
            ],
            "glbs": [
                {"glb": "res://data/xanadu/gihon_fifth_bullion_scale.glb", "root": "",
                 "name": "KoldLodBullionScale", "x": -4.2, "y": 0.03, "z": 2.4, "ry": 0.2, "box": [2.2, 2.2, 1.8]},
                {"glb": "res://data/props/trade/north_rim_amber_strongbox.glb", "root": "",
                 "name": "KoldLodGoldStrongbox", "x": 4.8, "y": 0.03, "z": 2.6, "ry": -0.2, "box": [1.0, 0.8, 0.8]},
            ],
            "props": [
                {"key": "xanadu_common_table", "x": -4.4, "y": 0.03, "z": -1.4, "ry": 0.0},
                {"key": "xanadu_common_chair", "x": -4.4, "y": 0.03, "z": -2.8, "ry": 0.0},
                {"key": "xanadu_trade_bin", "x": 4.8, "y": 0.03, "z": -1.4, "ry": -1.57},
                {"key": "xanadu_common_lamp", "x": -5.4, "y": 0.03, "z": -3.8, "ry": 0.0},
                {"key": "xanadu_common_lamp", "x": 5.4, "y": 0.03, "z": -3.8, "ry": 0.0},
            ],
        },
    ]
    ways = [
        {"cls": "main", "w": 5.8, "pts": [[-48.0, 138.0], [18.0, 138.0], [18.0, 62.0], [18.0, -24.0], [18.0, -120.0], [6.0, -196.0]]},
        {"cls": "side", "w": 4.6, "pts": [[-48.0, 108.0], [42.0, 108.0]]},
    ]
    stations = [
        {"id": "xau_horse_whim_hoist", "name": "KoldLodWhimHoist", "x": 34.0, "z": 134.0, "y": Y_ADIT + 0.02, "ry": 0.0},
        {"id": "xau_adit_ventilation_bellows", "name": "KoldLodBellows", "x": -34.0, "z": 144.0, "y": Y_ADIT + 0.02, "ry": PI},
        {"id": "xau_rag_and_chain_pump", "name": "KoldLodChainPump", "x": 34.0, "z": 144.0, "y": Y_ADIT + 0.02, "ry": PI},
        {"id": "xau_stamp_battery_rig", "name": "KoldLodStampBattery", "x": 26.0, "z": -108.0, "y": Y_MILL + 0.02, "ry": 0.0},
        {"id": "xau_arrastra", "name": "KoldLodArrastra", "x": 26.0, "z": -136.0, "y": Y_MILL + 0.02, "ry": 0.0},
        {"id": "xau_rocker_cradle", "name": "KoldLodRocker", "x": 62.0, "z": -162.0, "y": Y_MILL + 0.02, "ry": PI * 0.5},
        {"id": "xau_long_tom", "name": "KoldLodLongTom", "x": 74.0, "z": -166.0, "y": Y_MILL + 0.02, "ry": PI},
    ]
    setpieces = [
        {"glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "root": "Oidong_CourierRelayStele",
         "name": "KoldLodRelayStele", "x": -8.0, "z": -190.0, "y": Y_MILL, "ry": 0.0, "box": [1.8, 2.8, 1.8]},
        {"glb": "res://data/props/trade/guild_tool_chest.glb", "root": "",
         "name": "KoldLodAditTools", "x": -18.0, "z": 134.0, "y": Y_ADIT, "ry": 0.0, "box": [1.0, 0.8, 0.8]},
    ]
    lamps = [
        [10.0, 128.0, Y_ADIT], [26.0, 128.0, Y_ADIT],
        [10.0, -96.0, Y_MILL], [26.0, -96.0, Y_MILL],
        [10.0, -148.0, Y_MILL], [26.0, -148.0, Y_MILL],
    ]
    beacon_lights = [
        {"name": "KoldLodAditLantern", "x": 0.0, "y": Y_ADIT + 5.5, "z": 146.0, "color": [1.0, 0.80, 0.42], "energy": 3.0, "range": 54.0},
        {"name": "KoldLodMillLantern", "x": 26.0, "y": Y_MILL + 5.5, "z": -118.0, "color": [1.0, 0.82, 0.46], "energy": 3.0, "range": 54.0},
    ]

    return {
        "frame": {
            "key": "koldlod",
            "table_id": "sxangold01",
            "name": "Kōlḍ-Lōḍ — The Cold Lode Gold Mines",
            "origin_sphere": [px, pz],
            "rot_rad": 0.0,
            "datum_m": Y_MILL,
            "centre_local": [0.0, Y_MILL, 0.0],
            "mount_r": 7000.0,
            "drop_r": 12000.0,
            "keep_radius": 245.0,
        },
        "lots": lots,
        "boats": [],
        "masonry": masonry,
        "stairs": [],
        "ways": ways,
        "stations": stations,
        "setpieces": setpieces,
        "halls": halls,
        "lamps": lamps,
        "beacon_lights": beacon_lights,
    }


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    G = DrawnGroundSampler()
    cat = KitCatalog()
    kl_cat = KitCatalog((ROOT / "godot" / "data" / "koldlod" / "kits", GLOBAL_KIT_DIR, KIT_DIR))

    builders = [
        lambda: build_gret_ail(G, cat),
        lambda: build_bay_isle(G, cat),
        lambda: build_west_isle(G, cat),
        lambda: build_east_isle(G, cat),
        lambda: build_flashing_eye(G, cat),
        lambda: build_beacon(G, cat),
        lambda: build_watch_fort(G, cat, "march_west", "smarchw0001", "West Watch Fort — Western Scarp Bastion",
                                 -241961.5, -62276.7, -46.0, False),
        lambda: build_watch_fort(G, cat, "march_south", "smarchs0001", "South Watch Fort — Gold March Road Fortress",
                                 -237894.1, -60355.0, -288.0, True),
        lambda: build_watch_fort(G, cat, "strongwall", "sxan7r1sln", "Strongwall — Master of Mines' Fort",
                                 -229923.9, -51224.6, -273.0, True, fort_ry=PI * 0.5, revet_z=-86.0),
        lambda: build_tempest(G, cat),
        lambda: build_renbo_phal(G, cat),
        lambda: build_opal_ford(G, cat),
        lambda: build_opal_ford_house(G, cat),
        lambda: build_opal_mines(G, cat),
        lambda: build_opal_adits(G, cat),
        lambda: build_watch_post(G, cat, "post_g1", "sswpostg1", "Gold-Line Post G1 — Steep Brow Signal Bastion",
                                 -229492.6, -50430.4, 355.0, heavy_bastion=True, mast_h=16.0, use_searchlight=True),
        lambda: build_watch_post(G, cat, "post_g2", "sswpostg2", "Gold-Line Post G2 — Mid-Climb Relay Post",
                                 -230194.7, -49880.8, 517.0, mast_h=6.0),
        lambda: build_watch_post(G, cat, "post_g3", "sswpostg3", "Gold-Line Post G3 — Cold Lode Gate Post",
                                 -229806.7, -48775.4, 719.0, mast_h=8.0, use_searchlight=True, with_toll=True),
        lambda: build_watch_post(G, cat, "post_r1", "sswpostr1", "Rift-Line Post R1 — Strongwall West Relay",
                                 -230650.1, -51701.8, -320.0, mast_h=16.0),
        lambda: build_watch_post(G, cat, "post_r2", "sswpostr2", "Rift-Line Post R2 — Saddle Watch Post",
                                 -230702.5, -52625.3, -303.0, mast_h=6.0),
        lambda: build_watch_post(G, cat, "post_r3", "sswpostr3", "Rift-Line Post R3 — Tempest Road Toll Post",
                                 -231952.0, -52755.4, -325.0, mast_h=8.0, use_searchlight=True, with_toll=True),
        lambda: build_watch_post(G, cat, "tempest_lookout", "stempestlk01", "Tempest West-Brow Lookout",
                                 -233667.5, -53274.4, -372.0, heavy_bastion=True, mast_h=18.0),
        lambda: build_tears_camp(G, cat),
        lambda: build_koldlod(G, kl_cat),
    ]

    manifest_entries = []
    total_lots = 0
    total_boats = 0
    total_stations = 0
    total_setpieces = 0

    for bfn in builders:
        doc = bfn()
        fr = doc["frame"]
        key = fr["key"]
        # Validate every boat prototype too
        for b in doc.get("boats", []):
            cat.spec(b.get("kit", "xanadu"), b["key"], int(b.get("v", 0)))
        # Validate every setpiece GLB exists and is non-LFS (>256 bytes)
        for sp in doc.get("setpieces", []):
            gp = ROOT / "godot" / sp["glb"].replace("res://", "")
            if not gp.exists() or gp.stat().st_size < 256:
                raise RuntimeError(f"{key}: setpiece GLB missing or LFS pointer: {gp}")

        (OUT_DIR / f"{key}-laid.json").write_text(json.dumps(doc, indent=2), encoding="utf-8", newline="\n")
        manifest_entries.append({
            "key": key,
            "table_id": fr.get("table_id", ""),
            "name": fr["name"],
            "origin_sphere": fr["origin_sphere"],
            "lots": len(doc["lots"]),
            "boats": len(doc.get("boats", [])),
            "stations": len(doc.get("stations", [])),
            "setpieces": len(doc.get("setpieces", [])),
        })
        total_lots += len(doc["lots"])
        total_boats += len(doc.get("boats", []))
        total_stations += len(doc.get("stations", []))
        total_setpieces += len(doc.get("setpieces", []))
        print(f"  [OK] {key:14s} ({fr['name']}): {len(doc['lots']):3d} lots, {len(doc.get('boats', [])):2d} boats, "
              f"{len(doc.get('masonry', [])):2d} masonry, {len(doc.get('stairs', [])):2d} stairs, "
              f"{len(doc.get('stations', [])):2d} stations, {len(doc.get('setpieces', [])):2d} setpieces")

    manifest = {
        "format": "krator-south-sites-manifest",
        "version": 1,
        "sites": manifest_entries,
    }
    (OUT_DIR / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8", newline="\n")
    print(f"Built {len(manifest_entries)} south-shore & island sites -> {OUT_DIR} "
          f"({total_lots} lots, {total_boats} boats, {total_stations} hero stations, {total_setpieces} setpieces)")


if __name__ == "__main__":
    main()
