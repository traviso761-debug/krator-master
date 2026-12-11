#!/usr/bin/env python3
"""
Bake Erehwon City's open-world town ground (`godot/data/erehwon-city/town-ground.{json,bin,f32}`)
directly from `godot/data/xanadu-drawn/` around `s57bkv9741 = [-238000.0, -64200.0]`, plus a
completely self-contained, relocatable local grotto ground (`godot/data/caves-of-ice/site-ground.{json,bin}`)
for the Caves of Ice unit so Caves of Ice can be dropped at ANY `[x, z]` pin on Mount Kubla or
around Lake Erehwon later with zero coupling to Erehwon City's grid.

    python settlements/xanadu/tools/bake_erehwon_drawn_city_ground.py
"""
import json
import math
import os
import zlib
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
DRAWN_DIR = os.path.join(ROOT, "godot", "data", "xanadu-drawn")
OUT_CITY = os.path.join(ROOT, "godot", "data", "erehwon-city")
OUT_CAVE = os.path.join(ROOT, "godot", "data", "caves-of-ice")

CX, CZ = -238000.0, -64200.0
LAKE_Y = -520.0


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def load_drawn_sampler():
    idx = json.load(open(os.path.join(DRAWN_DIR, "index.json"), "r", encoding="utf-8"))
    hmin, hmax = idx["h_range"]
    tiles = {}
    for ti in [-16, -15, -14]:
        for tj in [-5, -4]:
            p = os.path.join(DRAWN_DIR, "tiles", f"t_{ti}_{tj}_h.z")
            if os.path.exists(p):
                arr = np.frombuffer(zlib.decompress(open(p, "rb").read()), dtype="<u2").reshape(1001, 1001)
                tiles[(ti, tj)] = hmin + (arr.astype(np.float64) / 65535.0) * (hmax - hmin)

    def sample(wx_grid, wz_grid):
        H = np.zeros_like(wx_grid, dtype=np.float64)
        for j in range(wx_grid.shape[0]):
            wz = wz_grid[j, 0]
            tj = int(math.floor(wz / 16000.0))
            fz = (wz - tj * 16000.0) / 16.0
            iz0 = int(np.clip(math.floor(fz), 0, 999))
            tz = fz - iz0
            for i in range(wx_grid.shape[1]):
                wx = wx_grid[j, i]
                ti = int(math.floor(wx / 16000.0))
                fx = (wx - ti * 16000.0) / 16.0
                ix0 = int(np.clip(math.floor(fx), 0, 999))
                tx = fx - ix0
                T = tiles[(ti, tj)]
                H[j, i] = (
                    (T[iz0, ix0] * (1.0 - tx) + T[iz0, ix0 + 1] * tx) * (1.0 - tz)
                    + (T[iz0 + 1, ix0] * (1.0 - tx) + T[iz0 + 1, ix0 + 1] * tx) * tz
                )
        return H

    return sample, idx


def poly_dist(X, Z, pts):
    pts = np.asarray(pts, dtype=np.float64)
    best = np.full_like(X, 1e9, dtype=np.float64)
    for k in range(len(pts) - 1):
        ax, az = pts[k]
        bx, bz = pts[k + 1]
        dx, dz = bx - ax, bz - az
        L2 = max(1e-6, dx * dx + dz * dz)
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / L2, 0.0, 1.0)
        px = ax + t * dx
        pz = az + t * dz
        d = np.hypot(X - px, Z - pz)
        best = np.minimum(best, d)
    return best


def bake_erehwon_city(sample):
    os.makedirs(OUT_CITY, exist_ok=True)
    # Square grid centered at (0, 0) = s57bkv9741 so XsLakeMount.cut_h works directly!
    half = 1600.0
    step = 4.0
    xs = np.arange(-half, half + 0.1, step, dtype=np.float64)
    zs = np.arange(-half, half + 0.1, step, dtype=np.float64)
    X, Z = np.meshgrid(xs, zs)
    H_raw = sample(CX + X, CZ + Z)
    H = H_raw.copy()

    # 1. Offshore Pleasure Dome of the Bay Islet at (-20, -560):
    #    Crown at -513.0 m (+7.0 m above Lake Erehwon), south royal barge landing at (-20, -502) -> -518.2 m
    ix, iz = -20.0, -560.0
    r_isl = np.hypot((X - ix) / 88.0, (Z - iz) / 68.0)
    w_isl = 1.0 - smoothstep(0.72, 1.30, r_isl)
    y_isl = np.where(r_isl < 0.72, -513.0, -526.0 + 13.0 * smoothstep(1.30, 0.72, r_isl))
    H = H + (y_isl - H) * w_isl
    r_pier = np.hypot((X - ix) / 30.0, (Z - (iz + 58.0)) / 24.0)
    w_pier = (1.0 - smoothstep(0.5, 1.1, r_pier)) * smoothstep(0.50, 0.85, r_isl)
    H = H + (-518.2 - H) * w_pier
    # Keep open water channel clear between mainland quays and islet
    chan = smoothstep(-45.0, -70.0, Z) * (1.0 - smoothstep(-455.0, -485.0, Z)) * (1.0 - w_isl)
    H = np.minimum(H, np.where(chan > 0.5, -525.0, 1e9))

    # 2. Central Lake Gate Quay Apron (X in [-310, +270], Z in [-26, +38]) -> -517.4 m (+2.6 m above -520 m lake)
    w_qx = 1.0 - smoothstep(260.0, 330.0, np.abs(X + 20.0))
    w_qz = smoothstep(-32.0, -16.0, Z) * (1.0 - smoothstep(24.0, 56.0, Z))
    H = H + (-517.4 - H) * (w_qx * w_qz * 0.90)
    # Deepen berth immediately north of central quays (Z in [-65, -28]) to -523.0 m so barges float cleanly
    w_berth = w_qx * smoothstep(-24.0, -34.0, Z) * (1.0 - smoothstep(-65.0, -90.0, Z))
    H = H + (-523.2 - H) * (w_berth * 0.85)

    # 3–5. Continuous Organic Amphitheatre Profile (eliminates artificial 65–72 deg grey cliff walls while keeping garden shelves < 4 deg!):
    #      • Lower Formal Char-Bagh Basin (Z = 34..184): -512.2 -> -502.7 m (~3.7 deg so all 8m Char-Bagh water rills join flush!)
    #      • Green Lower Garden Slope (Z = 184..222): -502.7 -> -436.0 m (green hillside rising to Mid-Bluff Terrace)
    #      • Mid-Bluff Grand Bath & Temple Terrace (Z = 222..308): flat -436.0 m under Grand Bath, Grand Temple & Gardens
    #      • Green Upper Acropolis Glacis (Z = 308..372): -436.0 -> -352.5 m
    #      • Walled Imperial Citadel Acropolis Plateau (Z = 368..655): -352.5 -> -348.0 m
    wave_flank = (12.0 * np.sin(X / 66.0) + 6.0 * np.cos(X / 32.0)) * smoothstep(260.0, 340.0, np.abs(X))

    z_low_end = 184.0 + wave_flank * 0.5
    z_mid_beg = 223.0 + wave_flank * 0.5
    z_mid_end = 306.0 + wave_flank * 0.5
    z_cit_beg = 370.0 + wave_flank * 0.4

    t_lb = np.clip((Z - 36.0) / np.maximum(20.0, z_low_end - 36.0), 0.0, 1.0)
    y_lb = -512.2 + 9.5 * t_lb
    t_ls = np.clip((Z - z_low_end) / np.maximum(20.0, z_mid_beg - z_low_end), 0.0, 1.0)
    y_ls = -502.7 + 66.7 * (0.84 * t_ls + 0.16 * smoothstep(0.0, 1.0, t_ls))
    y_mb = np.full_like(H, -436.0)
    t_us = np.clip((Z - z_mid_end) / np.maximum(24.0, z_cit_beg - z_mid_end), 0.0, 1.0)
    y_us = -436.0 + 83.5 * (0.84 * t_us + 0.16 * smoothstep(0.0, 1.0, t_us))
    t_cp = np.clip((Z - z_cit_beg) / 280.0, 0.0, 1.0)
    y_cp = -352.5 + 4.5 * t_cp

    y_prof = np.where(Z < z_low_end, y_lb,
             np.where(Z < z_mid_beg, y_ls,
             np.where(Z < z_mid_end, y_mb,
             np.where(Z < z_cit_beg, y_us, y_cp))))

    # Lateral blend width narrows from ±480 m in Lower Basin to ±305 m on Mid-Bluff and ±215 m at Citadel so outer hillsides keep natural drawn spurs!
    lat_half = np.where(Z < 175.0, 485.0,
               np.where(Z < 325.0, 485.0 - 175.0 * smoothstep(175.0, 245.0, Z),
               310.0 - 92.0 * smoothstep(325.0, 385.0, Z)))
    w_lat = 1.0 - smoothstep(lat_half - 45.0, lat_half + 75.0, np.abs(X - 4.0))
    w_zspan = smoothstep(22.0, 44.0, Z) * (1.0 - smoothstep(635.0, 680.0, Z))
    H = H + (y_prof - H) * (w_lat * w_zspan * 0.95)

    # 6. Two-Flight Golden Way Ceremonial Ramp / Cascade along X in [-24, +24] (linear-core ramp -> max <= 42 deg!)
    #    Flight 1: Z = 136 -> 222 (-497.0 m -> -436.0 m: 61.0 m over 86 m -> 35.3 deg uniform grade!)
    #    Flight 2: Z = 278 -> 366 (-436.0 m -> -352.5 m: 83.5 m over 88 m -> 43.4 deg uniform grade, leveling 14 m before Palace Gate!)
    gw_x = 1.0 - smoothstep(22.0, 46.0, np.abs(X))
    gw1_z = smoothstep(128.0, 138.0, Z) * (1.0 - smoothstep(220.0, 230.0, Z))
    t1 = np.clip((Z - 136.0) / 86.0, 0.0, 1.0)
    H = H + ((-497.0 + 61.0 * (0.86 * t1 + 0.14 * smoothstep(0.0, 1.0, t1))) - H) * (gw_x * gw1_z * 0.99)

    gw2_z = smoothstep(270.0, 280.0, Z) * (1.0 - smoothstep(364.0, 374.0, Z))
    t2 = np.clip((Z - 278.0) / 88.0, 0.0, 1.0)
    H = H + ((-436.0 + 83.5 * (0.86 * t2 + 0.14 * smoothstep(0.0, 1.0, t2))) - H) * (gw_x * gw2_z * 0.99)

    # 6a. Natural Saddle Benches for Large Upland Focal-Square Complexes (`levelBig` rule: keeps 50x50m FS7 monasteries off giant pedestals!)
    for sx_c, sz_c, rx_s, rz_s in [(695.0, 988.0, 165.0, 150.0), (715.0, 555.0, 88.0, 82.0), (-745.0, 525.0, 88.0, 82.0)]:
        fx_c = int(np.clip((sx_c - (-half)) / step, 0, len(xs) - 1))
        fz_c = int(np.clip((sz_c - (-half)) / step, 0, len(zs) - 1))
        y_sad = float(H[fz_c, fx_c])
        d_sad = np.hypot((X - sx_c) / rx_s, (Z - sz_c) / rz_s)
        w_sad = (1.0 - smoothstep(0.68, 1.30, d_sad)) * 0.96
        H = H + ((y_sad + 0.025 * (Z - sz_c)) - H) * w_sad

    # 6b. Rock-cut graded road benches for Cliff-Cut State Prison Spur & West/East Bluff Switchbacks (sequential C1 blend, 0 Voronoi cliffs!)
    prison_pts = [[-880.0, -58.0], [-955.0, -78.0], [-1020.0, -96.0], [-1085.0, -124.0]]
    d_pris = poly_dist(X, Z, prison_pts)
    w_pris = 1.0 - smoothstep(7.0, 22.0, d_pris)
    tp = np.clip((-880.0 - X) / 205.0, 0.0, 1.0)
    y_pris = -504.5 + 34.0 * tp
    H = H + (y_pris - H) * (w_pris * 0.95)

    def bench_switchback(H_grid, sw_pts, half_w=6.5, ease_w=16.0):
        def sample_pt(px, pz):
            fx = np.clip((px - (-half)) / step, 0, len(xs) - 1.001)
            fz = np.clip((pz - (-half)) / step, 0, len(zs) - 1.001)
            ix0, iz0 = int(fx), int(fz)
            tx, tz = fx - ix0, fz - iz0
            return float((H_grid[iz0, ix0] * (1 - tx) + H_grid[iz0, ix0 + 1] * tx) * (1 - tz) +
                         (H_grid[iz0 + 1, ix0] * (1 - tx) + H_grid[iz0 + 1, ix0 + 1] * tx) * tz)
        node_y = [sample_pt(p[0], p[1]) for p in sw_pts]
        sum_w = np.zeros_like(H_grid)
        sum_wy = np.zeros_like(H_grid)
        max_w = np.zeros_like(H_grid)
        for k in range(1, len(sw_pts)):
            ax, az = sw_pts[k - 1]
            bx, bz = sw_pts[k]
            vx, vz = bx - ax, bz - az
            L2 = max(1e-9, vx * vx + vz * vz)
            t = np.clip(((X - ax) * vx + (Z - az) * vz) / L2, 0.0, 1.0)
            dist = np.hypot(X - (ax + vx * t), Z - (az + vz * t))
            yk = node_y[k - 1] + (node_y[k] - node_y[k - 1]) * t
            plat = 1.0 - smoothstep(half_w, ease_w, dist)
            wk = plat * plat * (1.0 / (0.25 + dist * dist))
            sum_w += wk
            sum_wy += wk * yk
            max_w = np.maximum(max_w, plat)
        y_bench = np.where(sum_w > 1e-8, sum_wy / np.maximum(sum_w, 1e-8), H_grid)
        return H_grid + (y_bench - H_grid) * (max_w * 0.97)

    H = bench_switchback(H, [[-495.0, 180.0], [-355.0, 224.0], [-480.0, 282.0], [-335.0, 322.0], [-405.0, 355.0], [-285.0, 412.0], [-375.0, 468.0], [-250.0, 530.0]])
    H = bench_switchback(H, [[510.0, 120.0], [645.0, 152.0], [568.0, 192.0], [595.0, 228.0], [460.0, 242.0], [308.0, 228.0]])

    # 7. Alph Meltwater Stream Channel (east of central gardens, feeding River Garden, Looms, Lacquer & Dye Works)
    alph_pts = [
        [315.0, 880.0],
        [292.0, 680.0],
        [268.0, 490.0],
        [252.0, 365.0],
        [232.0, 205.0],
        [208.0, 85.0],
        [195.0, -24.0],
    ]
    d_alph = poly_dist(X, Z, alph_pts)
    w_alph = (1.0 - smoothstep(3.5, 11.5, d_alph)) * smoothstep(-32.0, -8.0, Z) * (1.0 - smoothstep(860.0, 910.0, Z))
    H = H - 1.45 * w_alph

    # Save int16 decimetres over LAKE_Y (-520.0 m) for both XsLakeMount.cut_h and XaErehwonCityTown
    q16 = np.clip(np.round((H - LAKE_Y) * 10.0), -32767, 32767).astype("<i2")
    q16.tofile(os.path.join(OUT_CITY, "town-ground.bin"))

    nx, nz = len(xs), len(zs)
    meta = {
        "format": "krator-erehwon-city-ground",
        "version": 1,
        "id": "s57bkv9741",
        "name": "Erehwon City",
        "datum_m": LAKE_Y,
        "lake_level_m": LAKE_Y,
        "drawn_pin_sphere": [CX, CZ],
        "origin_sphere": [CX, CZ],
        "origin_scene": [0.0, 0.0],
        "rot_rad": 0.0,
        "step": step,
        "half": half,
        "nx": nx,
        "nz": nz,
        "x0": -half,
        "x1": half,
        "z0": -half,
        "z1": half,
        "lo": round(float(np.min(H - LAKE_Y)), 2),
        "hi": round(float(np.max(H - LAKE_Y)), 2),
        "alph_stream": alph_pts,
        "unit": "int16 decimetres relative to datum_m (-520.0 m), row-major z then x; town-ground.f32 is float32 metres over -520.0 m",
    }
    with open(os.path.join(OUT_CITY, "town-ground.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=2)
    print(f"Baked Erehwon City ground: {nx}x{nz} ({half*2:.0f} m square @ {step} m), H=[{H.min():.1f}, {H.max():.1f}] m")


def bake_caves_of_ice_unit():
    """Bake a self-contained local relative height-offset template for the Caves of Ice Sanctuary (`±160 m` @ `4 m`),
    expressed as relative cut/fill delta around datum 0.0 m so `XaCavesOfIceMount` can drop it onto ANY open-world
    `[x, z]` pin later and blend a level sanctuary court + recessed cold grotto mouth seamlessly into the local slope!
    """
    os.makedirs(OUT_CAVE, exist_ok=True)
    half = 160.0
    step = 4.0
    xs = np.arange(-half, half + 0.1, step, dtype=np.float64)
    zs = np.arange(-half, half + 0.1, step, dtype=np.float64)
    X, Z = np.meshgrid(xs, zs)

    # Local frame of Caves of Ice unit:
    #   (0, 0) = Sanctuary Forecourt & Meltwater Pool at local y = 0.0 m
    #   +Z (uphill into mountain flank, Z = +18..+52 m) = Caves of Ice mouth (`xa_ice_cave`) backed by +10 m bluff
    #   -Z (downhill approach trail, Z = -110..0 m) = gently descending approach walk (-4.5 m -> 0.0 m)
    y_slope = 0.11 * Z
    # Level forecourt & grotto bench around (0, +12), rx=46, rz=44 -> y = 0.0 m
    d_pad = np.hypot(X / 46.0, (Z - 10.0) / 44.0)
    w_pad = 1.0 - smoothstep(0.58, 1.15, d_pad)
    H = y_slope + (0.0 - y_slope) * w_pad

    # Rise of rock hood behind the ice cave (+Z > +34 m) so cave sits into a real bluff face even on moderate ground
    d_hood = np.hypot(X / 42.0, (Z - 54.0) / 26.0)
    w_hood = 1.0 - smoothstep(0.55, 1.15, d_hood)
    H = H + 8.5 * w_hood

    # Shallow meltwater rill channel draining from cave mouth (0, +16) out across forecourt (-Z)
    d_rill = np.abs(X)
    w_rill = (1.0 - smoothstep(1.8, 4.5, d_rill)) * smoothstep(22.0, 8.0, Z) * (1.0 - smoothstep(-95.0, -125.0, Z))
    H = H - 0.55 * w_rill

    q16 = np.clip(np.round(H * 10.0), -32767, 32767).astype("<i2")
    q16.tofile(os.path.join(OUT_CAVE, "site-ground.bin"))

    # Default initial pin (~1.5 km WSW of Erehwon in shaded Mount Kubla ravine), single-line relocatable!
    default_pin_sphere = [CX - 1375.0, CZ + 585.0]
    meta = {
        "format": "krator-relocatable-site-ground",
        "version": 1,
        "id": "er.caves",
        "name": "The Caves of Ice (Self-Contained Relocatable Sanctuary Unit)",
        "default_pin_sphere": default_pin_sphere,
        "auto_orient_uphill": True,
        "step": step,
        "half": half,
        "nx": len(xs),
        "nz": len(zs),
        "x0": -half,
        "x1": half,
        "z0": -half,
        "z1": half,
        "unit": "relative metres around the target pin's live open-world ground height; drop anywhere by changing pin_sphere",
    }
    with open(os.path.join(OUT_CAVE, "site-ground.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=2)
    print(f"Baked Self-Contained Caves of Ice template: {len(xs)}x{len(zs)} (±{half:.0f} m @ {step} m), default pin={default_pin_sphere}")


if __name__ == "__main__":
    sampler, _ = load_drawn_sampler()
    bake_erehwon_city(sampler)
    bake_caves_of_ice_unit()
