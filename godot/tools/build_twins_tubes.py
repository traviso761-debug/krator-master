#!/usr/bin/env python3
"""Deterministic generator & KCAVERN baker for the Twins' lava tubes on xanadu_open --drawn.

Inputs:
  - Ground profile from godot/tools/twins_tubes_survey.gd (--profile=<json>)
  - godot/data/catch-bowl/meta.json (twins.route_a)
  - tools/scale-model/model/data/tubes.json (tube_xanadu_nw_09, tube_xanadu_se_10)

Outputs:
  - godot/data/xanadu-sphere/tubes/twins-tubes.json (single generated network record)
  - godot/data/xanadu-sphere/tubes/<leg_id>.json + <leg_id>.bin (KCAVERN Surface-Nets meshes)

Usage:
  python godot/tools/build_twins_tubes.py --profile=<_ground_profile.json> [--only=a1_w,a1_e] [--check] [--skip-bake]
"""
from __future__ import annotations

import argparse
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_DIR = os.path.join(REPO, "godot", "data", "xanadu-sphere", "tubes")
NETWORK_JSON = os.path.join(OUT_DIR, "twins-tubes.json")
META_JSON = os.path.join(REPO, "godot", "data", "catch-bowl", "meta.json")
TUBES_JSON = os.path.join(REPO, "tools", "scale-model", "model", "data", "tubes.json")

COVER_M = 8.6
MAX_GRADE_DEG = 9.5
MAX_BIN_BYTES = 10 * 1024 * 1024  # 10 MB hard cap per leg

NODE_BAKER_JS = r"""
const fs = require('fs');
const vm = require('vm');
const path = require('path');

const [REPO, SPEC_JSON, OUT_JSON, OUT_BIN] = process.argv.slice(2);
const spec = JSON.parse(fs.readFileSync(SPEC_JSON, 'utf8'));

const ctx = vm.createContext({ console, Math, Float32Array, Float64Array, Uint32Array, Uint16Array, Uint8Array, Int32Array });
ctx.window = ctx;
ctx.globalThis = ctx;
vm.runInContext(fs.readFileSync(path.join(REPO, 'core/rand/08-core-rand.js'), 'utf8'), ctx, { filename: '08-core-rand.js' });
vm.runInContext(fs.readFileSync(path.join(REPO, 'core/terrain/39-core-cavern.js'), 'utf8'), ctx, { filename: '39-core-cavern.js' });

// Ground callback: blends patch grid (if inside) and nearest centreline sample height
const patch = spec.ground_patch || null;
const samples = spec.ground_samples || []; // [[lx, lz, g], ...]
const defaultG = spec.default_ground != null ? spec.default_ground : 700.0;

function samplePatch(x, z) {
  if (!patch) return null;
  const fx = (x - patch.x0) / patch.cell;
  const fz = (z - patch.z0) / patch.cell;
  const n = patch.n;
  if (fx < 0 || fz < 0 || fx > n - 1 || fz > n - 1) return null;
  const i = Math.min(Math.floor(fx), n - 2);
  const j = Math.min(Math.floor(fz), n - 2);
  const tx = fx - i;
  const tz = fz - j;
  const h = patch.h;
  const a = h[j][i], b = h[j][i + 1], c = h[j + 1][i], d = h[j + 1][i + 1];
  return (a + (b - a) * tx) * (1 - tz) + (c + (d - c) * tx) * tz;
}

function ground(x, z) {
  const pv = samplePatch(x, z);
  if (pv !== null) return pv;
  if (samples.length === 0) return defaultG;
  let bestD2 = Infinity;
  let bestG = defaultG;
  for (let i = 0; i < samples.length; i++) {
    const dx = x - samples[i][0];
    const dz = z - samples[i][1];
    const d2 = dx * dx + dz * dz;
    if (d2 < bestD2) { bestD2 = d2; bestG = samples[i][2]; }
  }
  return bestG;
}

const C = ctx.KCAVERN.create({
  ground,
  cell: spec.cell || 1.0,
  chunk: spec.chunk || 24,
  seed: spec.seed || 20261220,
  walk: null,
  minRock: spec.min_rock != null ? spec.min_rock : 0.8
});

for (const P of spec.prims) {
  const q = Object.assign({}, P);
  const kind = q.kind;
  delete q.kind;
  C[kind](q);
}
for (const Q of spec.openings) {
  C.opening(Q);
}

C.build();
const meshes = C.meshAll();
const exp = C.export();

let totalBytes = 0;
let totalTris = 0;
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
  totalTris += ni / 3;
}

fs.writeFileSync(OUT_BIN, Buffer.concat(bufs));

const doc = {
  format: 'krator-cavern-baked',
  version: 1,
  id: spec.id,
  bin_file: path.basename(OUT_BIN),
  cell: spec.cell || 1.0,
  origin_scene: spec.origin_scene,
  datum_shift_m: -10000.0,
  chunks: chunkMeta,
  export: exp,
  works: spec.works || {},
  stats: { chunks: chunkMeta.length, tris: totalTris, bin_bytes: totalBytes }
};
fs.writeFileSync(OUT_JSON, JSON.stringify(doc) + '\n');
console.log(`baked ${spec.id}: ${chunkMeta.length} chunks, ${totalTris} tris, ${(totalBytes/1048576).toFixed(2)} MB`);
"""


def find_node() -> str:
    for cand in (shutil.which("node"), r"C:\Program Files\nodejs\node.exe"):
        if cand and os.path.isfile(cand):
            return cand
    raise RuntimeError("node executable not found")


def interp_samples(samples, s_val):
    """Interpolate [s, x, z, g, off, px, py] at s_val."""
    if s_val <= samples[0][0]:
        return samples[0]
    if s_val >= samples[-1][0]:
        return samples[-1]
    lo, hi = 0, len(samples) - 1
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if samples[mid][0] <= s_val:
            lo = mid
        else:
            hi = mid
    a, b = samples[lo], samples[hi]
    ds = b[0] - a[0]
    u = 0.0 if ds < 1e-6 else (s_val - a[0]) / ds
    return [a[k] + (b[k] - a[k]) * u for k in range(len(a))]


def sub_samples(samples, s0, s1, step=24.0):
    pts = []
    s = s0
    while s < s1 - 1e-3:
        pts.append(interp_samples(samples, s))
        s += step
    pts.append(interp_samples(samples, s1))
    return pts


def solve_floor(pts, h_m, cover=COVER_M, max_deg=MAX_GRADE_DEG, portal_start=True, portal_end=True,
                portal_ramp_m=55.0, pins=None, portal_notch_max=16.0):
    """Solve smooth floor y along pts [[s, x, z, g, ...], ...].
    Enforces |df/ds| <= tan(max_deg) everywhere, f + h_m <= g - cover in interior.
    Pins: dict of {index: y_floor}.
    Returns (f_arr, cover_min_interior, max_grade_deg).
    """
    n = len(pts)
    s_arr = [p[0] for p in pts]
    g_arr = [p[3] for p in pts]
    s0, s1 = s_arr[0], s_arr[-1]
    slope = math.tan(math.radians(max_deg))

    ceil_arr = []
    interior_mask = []
    for i in range(n):
        d_start = (s_arr[i] - s0) if portal_start else 1e9
        d_end = (s1 - s_arr[i]) if portal_end else 1e9
        d_p = min(d_start, d_end)
        if d_p < portal_ramp_m:
            # Portal mouth sits flush or up to portal_notch_max below ground
            req = min(h_m + cover, max(1.5, h_m + cover) * (d_p / portal_ramp_m))
            ceil_arr.append(g_arr[i] - req)
            interior_mask.append(False)
        else:
            ceil_arr.append(g_arr[i] - (h_m + cover))
            interior_mask.append(True)

    f = list(ceil_arr)
    if portal_start:
        f[0] = min(f[0], g_arr[0] - min(portal_notch_max, max(0.0, g_arr[0] - f[0])))
        # Keep portal mouth floor reasonably shallow if allowed by 1st interior constraint
    if portal_end:
        f[-1] = min(f[-1], g_arr[-1] - min(portal_notch_max, max(0.0, g_arr[-1] - f[-1])))
    if pins:
        for idx, y_pin in pins.items():
            f[idx] = y_pin

    # Enforce slope constraint forward and backward
    for i in range(1, n):
        f[i] = min(f[i], f[i - 1] + slope * max(0.01, s_arr[i] - s_arr[i - 1]))
    for i in range(n - 2, -1, -1):
        f[i] = min(f[i], f[i + 1] + slope * max(0.01, s_arr[i + 1] - s_arr[i]))

    # Re-apply gentle smoothing that never exceeds ceil_arr and never violates slope
    for _ in range(3):
        nf = list(f)
        for i in range(1, n - 1):
            if pins and i in pins:
                continue
            avg = 0.25 * f[i - 1] + 0.5 * f[i] + 0.25 * f[i + 1]
            nf[i] = min(avg, ceil_arr[i])
        f = nf

    # Final slope clamp
    for i in range(1, n):
        ds = max(0.01, s_arr[i] - s_arr[i - 1])
        if f[i] > f[i - 1] + slope * ds:
            f[i] = f[i - 1] + slope * ds
    for i in range(n - 2, -1, -1):
        ds = max(0.01, s_arr[i + 1] - s_arr[i])
        if f[i] > f[i + 1] + slope * ds:
            f[i] = f[i + 1] + slope * ds

    int_covs = [g_arr[i] - (f[i] + h_m) for i in range(n) if interior_mask[i]]
    min_cov = min(int_covs) if int_covs else 0.0
    max_gr = 0.0
    for i in range(1, n):
        ds = max(0.01, s_arr[i] - s_arr[i - 1])
        deg = math.degrees(math.atan2(abs(f[i] - f[i - 1]), ds))
        if deg > max_gr:
            max_gr = deg
    return f, min_cov, max_gr


def chain_tube_prims(prefix, local_pts, w, h, ledge=None, chokes=None, blend=4.0, spring=0.45):
    """Build chained 2-point KCAVERN tube primitives so chunk bounds stay tight."""
    prims = []
    cum = [0.0]
    for i in range(1, len(local_pts)):
        a, b = local_pts[i - 1], local_pts[i]
        cum.append(cum[-1] + math.hypot(b[0] - a[0], b[2] - a[2]))
    for i in range(1, len(local_pts)):
        smid = 0.5 * (cum[i - 1] + cum[i])
        tw, th = w, h
        tledge = ledge
        if chokes:
            for ch in chokes:
                if abs(smid - ch["s"]) <= ch["len"] * 0.5:
                    tw = ch["w"]
                    th = ch["h"]
                    tledge = None
                    break
        p = {
            "id": f"{prefix}#{i}",
            "owner": "twins",
            "kind": "tube",
            "pts": [
                [round(local_pts[i - 1][0], 2), round(local_pts[i - 1][1], 2), round(local_pts[i - 1][2], 2)],
                [round(local_pts[i][0], 2), round(local_pts[i][1], 2), round(local_pts[i][2], 2)],
            ],
            "w": tw,
            "h": th,
            "spring": spring,
            "blend": blend,
            "rock": "basalt",
            "finish": "raw",
        }
        if tledge:
            p["ledge"] = tledge
        prims.append(p)
    return prims


def make_local_patch(patch, ox, oz):
    if not patch:
        return None
    return {
        "x0": round(patch["x0"] - ox, 2),
        "z0": round(patch["z0"] - oz, 2),
        "cell": patch["cell"],
        "n": patch["n"],
        "h": patch["h"],
    }


def make_torches(scene_pts, w, spacing=60.0, wall_side=1.0, skip_near=None):
    torches = []
    acc = 0.0
    next_s = 30.0
    for i in range(1, len(scene_pts)):
        a, b = scene_pts[i - 1], scene_pts[i]
        dx, dz = b[0] - a[0], b[2] - a[2]
        L = math.hypot(dx, dz)
        if L < 0.1:
            continue
        nx, nz = -dz / L, dx / L
        while next_s <= acc + L:
            u = (next_s - acc) / L
            px = a[0] + dx * u + nx * wall_side * (w * 0.5 - 2.2)
            py = a[1] + (b[1] - a[1]) * u + 3.4
            pz = a[2] + dz * u + nz * wall_side * (w * 0.5 - 2.2)
            skip = False
            if skip_near:
                for sk in skip_near:
                    if math.hypot(px - sk[0], pz - sk[1]) < sk[2]:
                        skip = True
                        break
            if not skip:
                torches.append([round(px, 2), round(py, 2), round(pz, 2)])
            next_s += spacing
        acc += L
    return torches


def make_portal(pid, scene_pos, dir_xz, width_m, height_m, compound_name, notch_len=36.0, notch_w=24.0):
    dl = max(1e-6, math.hypot(dir_xz[0], dir_xz[1]))
    d = [round(dir_xz[0] / dl, 4), round(dir_xz[1] / dl, 4)]
    return {
        "id": pid,
        "scene_pos": [round(scene_pos[0], 2), round(scene_pos[1], 2), round(scene_pos[2], 2)],
        "floor_y": round(scene_pos[1], 2),
        "dir_xz": d,
        "width_m": width_m,
        "height_m": height_m,
        "compound_name": compound_name,
        "notch_len": notch_len,
        "notch_w": notch_w,
    }


def make_ground_samples_for_pts(pts, ox, oz):
    return [[round(p[1] - ox, 2), round(p[2] - oz, 2), round(p[3], 2)] for p in pts]


def build_specs(profile):
    lines = profile["lines"]
    patches = profile["patches"]
    points = profile["points"]
    stations = profile["stations"]

    legs = []      # entries for twins-tubes.json
    bakes = []     # bake specs for Node KCAVERN

    def add_route_leg(lid, name, line_key, s0, s1, w=18.0, h=13.0, cell=1.0,
                      portal_start=True, portal_end=True, start_compound="Twins_RockfallTimberGallery",
                      end_compound="Twins_RockfallTimberGallery", chokes=None, extra_prims_fn=None,
                      extra_openings_fn=None, skylights=None, halls=None, enclosed=None,
                      patch_key=None, group="route_a", skip_torch_near=None, step=24.0,
                      double_deck=False, custom_pts=None, custom_floors=None,
                      notch_len_start=34.0, notch_len_end=34.0, mount_r=3800.0, drop_r=5200.0,
                      roosts=None, seed=1001):
        if custom_pts is not None:
            raw_pts = custom_pts
        else:
            raw_pts = sub_samples(lines[line_key]["samples"], s0, s1, step=step)

        if custom_floors is not None:
            f_arr = custom_floors
            s0_r, s1_r = raw_pts[0][0], raw_pts[-1][0]
            int_c = [
                raw_pts[i][3] - (f_arr[i] + h)
                for i in range(1, len(raw_pts) - 1)
                if (not portal_start or raw_pts[i][0] - s0_r >= 55.0) and (not portal_end or s1_r - raw_pts[i][0] >= 55.0)
            ]
            min_cov = min(int_c) if int_c else 0.0
            max_gr = max(
                math.degrees(math.atan2(abs(f_arr[i] - f_arr[i - 1]),
                                        max(0.01, math.hypot(raw_pts[i][1] - raw_pts[i - 1][1], raw_pts[i][2] - raw_pts[i - 1][2]))))
                for i in range(1, len(raw_pts))
            )
        else:
            f_arr, min_cov, max_gr = solve_floor(
                raw_pts, h, cover=COVER_M, max_deg=MAX_GRADE_DEG,
                portal_start=portal_start, portal_end=portal_end, portal_ramp_m=55.0
            )

        scene_pts = [[round(raw_pts[i][1], 2), round(f_arr[i], 2), round(raw_pts[i][2], 2)] for i in range(len(raw_pts))]
        ox = round(0.5 * (min(p[0] for p in scene_pts) + max(p[0] for p in scene_pts)), 1)
        oz = round(0.5 * (min(p[2] for p in scene_pts) + max(p[2] for p in scene_pts)), 1)
        local_pts = [[p[0] - ox, p[1], p[2] - oz] for p in scene_pts]
        length_m = sum(math.hypot(scene_pts[i][0] - scene_pts[i - 1][0], scene_pts[i][2] - scene_pts[i - 1][2]) for i in range(1, len(scene_pts)))

        portals = []
        openings = []
        if portal_start:
            d0 = [scene_pts[1][0] - scene_pts[0][0], scene_pts[1][2] - scene_pts[0][2]]
            portals.append(make_portal(f"{lid}_p0", scene_pts[0], d0, w, h, start_compound, notch_len=notch_len_start, notch_w=w + 8.0))
            openings.append({"id": f"{lid}:door0", "kind": "door", "c": [round(local_pts[0][0], 2), round(local_pts[0][2], 2)], "y": round(local_pts[0][1], 2), "r": round(w * 0.6, 2), "h": round(h + 2.0, 2)})
        if portal_end:
            d1 = [scene_pts[-2][0] - scene_pts[-1][0], scene_pts[-2][2] - scene_pts[-1][2]]
            portals.append(make_portal(f"{lid}_p1", scene_pts[-1], d1, w, h, end_compound, notch_len=notch_len_end, notch_w=w + 8.0))
            openings.append({"id": f"{lid}:door1", "kind": "door", "c": [round(local_pts[-1][0], 2), round(local_pts[-1][2], 2)], "y": round(local_pts[-1][1], 2), "r": round(w * 0.6, 2), "h": round(h + 2.0, 2)})

        prims = chain_tube_prims(lid, local_pts, w, h, ledge={"v": 4.0, "d": 1.6}, chokes=chokes, blend=4.0, spring=0.45)

        if double_deck:
            # Upper deck +14 m above lower deck where cover >= 32 m (Saddle Siphon A3)
            u_pts = []
            for i in range(len(raw_pts)):
                g = raw_pts[i][3]
                if g - (f_arr[i] + 14.0 + 9.0) >= 6.5:
                    u_pts.append([round(local_pts[i][0], 2), round(f_arr[i] + 14.0, 2), round(local_pts[i][2], 2)])
            if len(u_pts) >= 4:
                prims.extend(chain_tube_prims(f"{lid}_upper", u_pts, 11.0, 8.5, ledge=None, blend=3.5, spring=0.45))
                # Connect lower and upper decks with two vertical shafts
                for si_frac in (0.25, 0.75):
                    idx_u = min(len(u_pts) - 2, max(1, int(len(u_pts) * si_frac)))
                    up = u_pts[idx_u]
                    prims.append({
                        "id": f"{lid}_deck_shaft_{int(si_frac*100)}",
                        "owner": "twins",
                        "kind": "shaft",
                        "c": [up[0], up[2]],
                        "y0": round(up[1] - 14.0 + 3.0, 2),
                        "y1": round(up[1] + 5.0, 2),
                        "r0": 3.8,
                        "r1": 3.5,
                        "floor": False,
                    })

        if extra_prims_fn:
            prims.extend(extra_prims_fn(ox, oz, scene_pts, raw_pts, f_arr))
        if extra_openings_fn:
            openings.extend(extra_openings_fn(ox, oz, scene_pts, raw_pts, f_arr))

        torches = make_torches(scene_pts, w, spacing=65.0, skip_near=skip_torch_near)
        # Keep top 12 closest/evenly spaced for shader uniforms
        if len(torches) > 12:
            step_t = len(torches) / 12.0
            shader_torches = [torches[int(k * step_t)] for k in range(12)]
        else:
            shader_torches = list(torches)

        gs = make_ground_samples_for_pts(raw_pts, ox, oz)
        # For any skylight/hall, pass exact ground patch shifted to local coords
        gpatch = make_local_patch(patches.get(patch_key), ox, oz) if patch_key else None

        open_wells = []
        for sk in (skylights or []):
            open_wells.append([round(sk["scene_pos"][0] - ox, 2), round(sk["ground_y"], 2), round(sk["scene_pos"][2] - oz, 2), round(sk["r"], 2)])
        for po in portals:
            open_wells.append([round(po["scene_pos"][0] - ox, 2), round(po["floor_y"] + h * 0.55, 2), round(po["scene_pos"][2] - oz, 2), round(w * 0.5, 2)])

        works = {
            "top_lamps": [[round(t[0] - ox, 2), round(t[1], 2), round(t[2] - oz, 2)] for t in shader_torches],
            "open_wells": open_wells[:8],
        }
        if skylights:
            sk0 = skylights[0]
            works["skylight"] = {
                "x": round(sk0["scene_pos"][0] - ox, 2),
                "y": round(sk0["ground_y"], 2),
                "z": round(sk0["scene_pos"][2] - oz, 2),
                "r": sk0["r"],
                "rim": sk0["rim"],
            }

        leg_rec = {
            "id": lid,
            "name": name,
            "kind": "tube_double" if double_deck else "tube",
            "group": group,
            "origin_scene": [ox, 0.0, oz],
            "pts_scene": scene_pts,
            "length_m": round(length_m, 1),
            "width_m": w,
            "height_m": h,
            "chokes": chokes or [],
            "cover_min_m": round(min_cov, 2),
            "max_grade_deg": round(max_gr, 2),
            "portals": portals,
            "skylights": skylights or [],
            "halls": halls or [],
            "enclosed_stations": enclosed or [],
            "torches": torches,
            "drips_spec": {"spacing_m": 6.5, "count_max": 120},
            "roosts": roosts or [],
            "mount_r": mount_r,
            "drop_r": drop_r,
            "cavern_json": f"res://data/xanadu-sphere/tubes/{lid}.json",
            "cavern_bin": f"res://data/xanadu-sphere/tubes/{lid}.bin",
        }
        legs.append(leg_rec)
        bakes.append({
            "id": lid,
            "cell": cell,
            "chunk": 24,
            "seed": seed,
            "origin_scene": [ox, 0.0, oz],
            "prims": prims,
            "openings": openings,
            "ground_patch": gpatch,
            "ground_samples": gs,
            "default_ground": round(sum(p[3] for p in raw_pts) / len(raw_pts), 2),
            "works": works,
        })
        return leg_rec

    # ------------------------------------------------------------------ 1. ROUTE A
    # a1_w: Vale Headgate Bore (s=0..550 m, flush at Alph chasm 938,1496)
    add_route_leg(
        "a1_w", "Tube A1 West — Vale Headgate Bore", "a1", 0.0, 550.0,
        w=18.0, h=13.0, cell=1.0,
        start_compound="Twins_ChokeGaugeAndValePortal",
        end_compound="Twins_RockfallTimberGallery",
        chokes=[{"s": 280.0, "len": 16.0, "w": 3.8, "h": 4.5}],
        patch_key="alph_headwater",
        roosts=[{"kind": "pyroduct_swift", "s": 100.0}, {"kind": "cave_cricket", "s": 220.0}],
        seed=9011,
    )

    # a1_m1 & a1_m2: mid-ridge A1 bore (s=1900..4380 m split at 3140 m with 12 m overlap)
    add_route_leg(
        "a1_m1", "Tube A1 Mid-West — Alph Pyroduct", "a1", 1900.0, 3146.0,
        w=18.0, h=13.0, cell=1.0,
        portal_start=True, portal_end=False,
        chokes=[{"s": 620.0, "len": 16.0, "w": 3.8, "h": 4.5}],
        roosts=[{"kind": "cave_cricket", "s": 400.0}],
        seed=9012,
    )
    add_route_leg(
        "a1_m2", "Tube A1 Mid-East — Alph Pyroduct", "a1", 3134.0, 4380.0,
        w=18.0, h=13.0, cell=1.0,
        portal_start=False, portal_end=True,
        chokes=[{"s": 740.0, "len": 16.0, "w": 3.8, "h": 4.5}],
        roosts=[{"kind": "pyroduct_swift", "s": 900.0}],
        seed=9013,
    )

    # Match a1_m1's end floor and a1_m2's start floor seamlessly at s=3140 m
    m1_b = next(b for b in bakes if b["id"] == "a1_m1")
    m2_b = next(b for b in bakes if b["id"] == "a1_m2")
    m1_l = next(l for l in legs if l["id"] == "a1_m1")
    m2_l = next(l for l in legs if l["id"] == "a1_m2")
    join_y = min(m1_l["pts_scene"][-1][1], m2_l["pts_scene"][0][1])
    # Slightly ease last/first 4 points to join_y (tiny <= 2 m adjust)
    for k in range(1, 5):
        w_e = k / 4.0
        idx = len(m1_l["pts_scene"]) - 1 - (4 - k)
        m1_l["pts_scene"][idx][1] = round(m1_l["pts_scene"][idx][1] * (1 - w_e) + join_y * w_e, 2)
    m2_l["pts_scene"][0][1] = round(join_y, 2)

    # a1_e: Tally Hall & First Breath Skylight Tube (encloses ALL placed route-a-tally-hall elements + skylight ladder!)
    # Placed positions (verified by survey):
    #   ravine rim entry s=4860 m: [15723.x, -6806.x] g ~ 686 m
    #   route-a-tally-hall vault: [15831.4, 694.18, -6919.0] .. gallery [15862.4, 697.98, -6951.0] (g=735..739 m)
    #   route-a-first-breath ladder: [15999.4, 683.81, -7067.5] (g=711.0 m)
    #   Keep skylight radius 7.5 m + rim 2.0 m so SplitHornAndSulfurSet (11.6 m away) stays on solid ground!
    a1_s4860 = interp_samples(lines["a1"]["samples"], 4860.0)
    th_center = [15847.0, 693.0, -6935.0]
    fb_pos = [15999.4, 683.81, -7067.5]
    a1e_custom = [
        [4860.0, a1_s4860[1], a1_s4860[2], a1_s4860[3], 0, 0, 0],
        [4910.0, 15760.0, -6848.0, 700.0, 0, 0, 0],
        [4960.0, 15798.0, -6888.0, 725.0, 0, 0, 0],
        [5010.0, 15831.4, -6919.0, 739.2, 0, 0, 0],
        [5035.0, th_center[0], th_center[2], 737.5, 0, 0, 0],
        [5065.0, 15865.0, -6953.0, 735.5, 0, 0, 0],
        [5115.0, 15905.0, -6990.0, 733.5, 0, 0, 0],
        [5165.0, 15948.0, -7025.0, 718.0, 0, 0, 0],
        [5210.0, 15982.0, -7054.0, 712.0, 0, 0, 0],
        [5238.0, fb_pos[0], fb_pos[2], 711.0, 0, 0, 0],
        [5260.0, 16018.0, -7082.0, 708.5, 0, 0, 0],
    ]
    a1e_floors = [672.5, 677.5, 686.0, 692.6, 692.6, 692.0, 689.5, 687.0, 684.5, 683.0, 683.0]

    def a1e_prims(ox, oz, spts, rpts, farr):
        out = [
            # Hall of the Tally-Marks enclosing all 4 placed pieces
            {
                "id": "hall_tally_marks_a1",
                "owner": "twins",
                "kind": "hall",
                "c": [round(th_center[0] - ox, 2), 692.0, round(th_center[2] - oz, 2)],
                "rx": 38.0, "rz": 32.0, "h": 22.0, "belly": 0.25, "blend": 6.0,
                "rock": "basalt", "finish": "raw",
            },
            # First Breath summit skylight shaft (cav_xanadu_nw_summit opening)
            {
                "id": "shaft_first_breath",
                "owner": "twins",
                "kind": "shaft",
                "c": [round(fb_pos[0] - ox, 2), round(fb_pos[2] - oz, 2)],
                "y0": 694.0, "y1": 718.0,
                "r0": 6.8, "r1": 7.5, "floor": False,
            },
            # Breakdown monolith ramp stepping east from tube floor toward skylight rim
            {
                "id": "breakdown_ramp_1",
                "owner": "twins",
                "kind": "monolith",
                "poly": [
                    [round(fb_pos[0] - ox + 3.0, 2), round(fb_pos[2] - oz - 5.0, 2)],
                    [round(fb_pos[0] - ox + 11.0, 2), round(fb_pos[2] - oz - 5.0, 2)],
                    [round(fb_pos[0] - ox + 11.0, 2), round(fb_pos[2] - oz + 5.0, 2)],
                    [round(fb_pos[0] - ox + 3.0, 2), round(fb_pos[2] - oz + 5.0, 2)],
                ],
                "y0": 681.0, "y1": 689.0, "taper": 0.15, "cap": 0.8, "block": False,
            },
        ]
        return out

    def a1e_openings(ox, oz, spts, rpts, farr):
        return [{
            "id": "skylight_first_breath:well",
            "kind": "well",
            "c": [round(fb_pos[0] - ox, 2), round(fb_pos[2] - oz, 2)],
            "r": 7.5, "rim": 2.0,
        }]

    add_route_leg(
        "a1_e", "Tube A1 East — Tally Hall & First Breath Skylight", "a1", 4860.0, 5260.0,
        w=18.0, h=14.0, cell=1.0,
        portal_start=True, portal_end=False,
        start_compound="Twins_RockfallTimberGallery",
        extra_prims_fn=a1e_prims,
        extra_openings_fn=a1e_openings,
        skylights=[{
            "id": "skylight_first_breath",
            "name": "First Breath Summit Skylight (cav_xanadu_nw_summit)",
            "scene_pos": [fb_pos[0], 683.0, fb_pos[2]],
            "ground_y": 711.0,
            "floor_y": 683.0,
            "r": 7.5, "rim": 2.0, "has_ramp": True,
        }],
        halls=[{
            "id": "hall_tally_marks_a1",
            "name": "Hall of the Tally-Marks (enclosed A1 station)",
            "scene_pos": [th_center[0], 692.0, th_center[2]],
            "rx": 38.0, "rz": 32.0, "h": 22.0, "floor_y": 692.0,
        }],
        enclosed=["route-a-tally-hall", "route-a-first-breath/Setpiece_Twins_SkylightBreakdownLadder"],
        patch_key="tally_hall_a1",
        skip_torch_near=[[fb_pos[0], fb_pos[2], 18.0]],
        custom_pts=a1e_custom,
        custom_floors=a1e_floors,
        roosts=[{"kind": "pyroduct_swift", "s": 360.0}],
        seed=9014,
    )

    # a2_w & a2_e: Horn-Underpass (starts flush east of choke-portal at a2 s=0, continuous to s=2071 m)
    add_route_leg(
        "a2_w", "Tube A2 West — Horn-Underpass", "a2", 0.0, 1046.0,
        w=16.0, h=12.0, cell=1.0,
        portal_start=True, portal_end=False,
        start_compound="Twins_ChokeGaugeAndValePortal",
        chokes=[{"s": 420.0, "len": 14.0, "w": 3.5, "h": 4.2}],
        roosts=[{"kind": "cave_cricket", "s": 250.0}],
        seed=9021,
    )
    add_route_leg(
        "a2_e", "Tube A2 East — Horn-Underpass", "a2", 1034.0, 2071.3,
        w=16.0, h=12.0, cell=1.0,
        portal_start=False, portal_end=True,
        end_compound="Twins_RockfallTimberGallery",
        chokes=[{"s": 600.0, "len": 14.0, "w": 3.5, "h": 4.2}],
        roosts=[{"kind": "pyroduct_swift", "s": 880.0}],
        seed=9022,
    )

    # a3_main: Saddle Siphon (s=860..1582.7 m, double-decked + planned Tally-Marks cistern hall at 1014,1464)
    th3_pt = points["tally_hall_plan"]
    th3_sc = th3_pt["scene"]

    def a3_prims(ox, oz, spts, rpts, farr):
        # Find nearest point on a3_main to tally_hall_plan
        best_i = min(range(len(spts)), key=lambda i: math.hypot(spts[i][0] - th3_sc[0], spts[i][2] - th3_sc[1]))
        fy = spts[best_i][1]
        return [{
            "id": "hall_tally_marks_a3",
            "owner": "twins",
            "kind": "hall",
            "c": [round(spts[best_i][0] - ox, 2), round(fy, 2), round(spts[best_i][2] - oz, 2)],
            "rx": 24.0, "rz": 18.0, "h": 16.0, "belly": 0.25, "blend": 5.5,
            "rock": "basalt", "finish": "raw",
        }]

    add_route_leg(
        "a3_main", "Tube A3 — Saddle Siphon (Double-Decked)", "a3", 860.0, 1582.7,
        w=18.0, h=13.0, cell=1.0,
        portal_start=True, portal_end=True,
        start_compound="Twins_RockfallTimberGallery",
        end_compound="Twins_RockfallTimberGallery",
        double_deck=True,
        extra_prims_fn=a3_prims,
        halls=[{
            "id": "hall_tally_marks_a3",
            "name": "Hall of the Tally-Marks (planned A3 cistern)",
            "scene_pos": [th3_sc[0], 472.0, th3_sc[1]],
            "rx": 24.0, "rz": 18.0, "h": 16.0, "floor_y": 472.0,
        }],
        patch_key="tally_hall_a3",
        roosts=[{"kind": "pyroduct_swift", "s": 500.0}],
        seed=9031,
    )

    # a4_w & a4_e: Stair Conduit (split over steep fault scarp s=360..570 m)
    add_route_leg(
        "a4_w", "Tube A4 West — Stair Conduit Upper", "a4", 0.0, 360.0,
        w=16.0, h=12.0, cell=1.0,
        portal_start=True, portal_end=True,
        start_compound="Twins_RockfallTimberGallery",
        end_compound="Twins_RockfallTimberGallery",
        seed=9041,
    )
    add_route_leg(
        "a4_e", "Tube A4 East — Stair Conduit & Basalt Arch", "a4", 570.0, 1577.9,
        w=18.0, h=14.0, cell=1.0,
        portal_start=True, portal_end=True,
        start_compound="Twins_RockfallTimberGallery",
        end_compound="Twins_NorthBasaltArchMouth",
        patch_key="arch_plan",
        roosts=[{"kind": "pyroduct_swift", "s": 880.0}],
        seed=9042,
    )

    # ------------------------------------------------------------------ 2. DECOY L1 & SOUTH FEEDER & L2 CRUCIBLE
    # Decoy L1: 620 m tube at ~6 deg descending into Red Cistern sump (offset 45 m north-west of AmbushCourt)
    rc_pt = points["trap_l1_red_cistern"]["scene"]
    rc_g = points["trap_l1_red_cistern"]["ground_y"]
    l1_pts = []
    # Run 620 m bearing east-north-east from sump edge (clear of RedCisternAmbushCourt at [17306.8, -7346.9])
    l1_sump = [rc_pt[0] + 65.0, rc_pt[1] - 48.0]
    l1_dir = [0.85, -0.526]  # outward to portal
    for i in range(26):
        s = i * 24.8
        px = l1_sump[0] + l1_dir[0] * s
        pz = l1_sump[1] + l1_dir[1] * s
        # Estimate ground rising gently toward portal
        gy = rc_g + 42.0 * (s / 620.0)
        l1_pts.append([s, px, pz, gy, 0, 0, 0])
    l1_floors = [round(rc_g - 22.0 + math.tan(math.radians(5.5)) * (i * 24.8), 2) for i in range(26)]
    # Ensure interior cover >= 8 m with <= 9.5 deg grade; portal sits at east end
    l1_floors, _, _ = solve_floor(l1_pts, 12.0, cover=COVER_M, max_deg=9.0, portal_start=False, portal_end=True, portal_ramp_m=55.0)
    l1_floors = [round(v, 2) for v in l1_floors]

    def l1_prims(ox, oz, spts, rpts, farr):
        # Fork 400 m in from portal (~s=220 m from sump) + guide's +4 m monolith bench opposite
        fi = 9
        fp = [spts[fi][0] - ox, spts[fi][1], spts[fi][2] - oz]
        return [
            {
                "id": "decoy_l1_fork", "owner": "twins", "kind": "tube",
                "pts": [fp, [fp[0] + 32.0, fp[1] + 0.5, fp[2] + 45.0]],
                "w": 10.0, "h": 8.0, "spring": 0.45, "blend": 4.0, "rock": "basalt", "finish": "raw",
            },
            {
                "id": "decoy_l1_guide_bench", "owner": "twins", "kind": "monolith",
                "poly": [
                    [fp[0] - 14.0, fp[2] - 8.5], [fp[0] + 18.0, fp[2] - 8.5],
                    [fp[0] + 18.0, fp[2] - 5.0], [fp[0] - 14.0, fp[2] - 5.0],
                ],
                "y0": fp[1] - 2.0, "y1": fp[1] + 4.0, "taper": 0.05, "cap": 0.4, "block": False,
            },
            {
                "id": "decoy_l1_sump_hall", "owner": "twins", "kind": "hall",
                "c": [round(spts[0][0] - ox, 2), round(spts[0][1] - 1.0, 2), round(spts[0][2] - oz, 2)],
                "rx": 28.0, "rz": 24.0, "h": 18.0, "belly": 0.25, "blend": 5.0, "rock": "basalt", "finish": "raw",
            },
        ]

    decoy = add_route_leg(
        "decoy_l1", "Trap L1 — Red Cistern Decoy Tube", "a2", 0.0, 620.0,
        w=16.0, h=12.0, cell=1.5,
        portal_start=False, portal_end=True,
        end_compound="Twins_ChokeGaugeAndValePortal",
        group="decoy_feeder",
        extra_prims_fn=l1_prims,
        custom_pts=l1_pts, custom_floors=l1_floors,
        patch_key="red_cistern_l1",
        seed=9101,
    )
    decoy["lava_sump"] = {"scene_pos": [round(l1_sump[0], 2), round(l1_floors[0] - 0.8, 2), round(l1_sump[1], 2)], "radius": 22.0, "glow": 1.0}
    decoy["torches"] = []  # decoy torches are out; lava sump lights the lower end

    # SE10 feeder (1010,1517 -> 1028,1506, split into two sub-legs < 1.2 km each)
    add_route_leg(
        "se10_feeder_w", "South Feeder West (SE10 Lower)", "se10_feeder", 0.0, 1110.0,
        w=16.0, h=12.0, cell=1.5,
        portal_start=True, portal_end=False,
        group="decoy_feeder",
        seed=9201,
    )
    add_route_leg(
        "se10_feeder_e", "South Feeder East (SE10 Lower)", "se10_feeder", 1098.0, 2216.3,
        w=16.0, h=12.0, cell=1.5,
        portal_start=False, portal_end=True,
        group="decoy_feeder",
        seed=9202,
    )

    # ------------------------------------------------------------------ 3. MASTER CAVERNS (tubes.json)
    def add_cavern(cid, name, scene_xy, g_y, rx, rz, h, sky_r, cell=2.0, group="region_cavern",
                   patch_key=None, lava=None, seed=9300):
        ox, oz = round(scene_xy[0], 1), round(scene_xy[1], 1)
        fy = round(g_y - h - 10.0, 2)
        prims = [{
            "id": cid, "owner": "twins", "kind": "hall",
            "c": [0.0, fy, 0.0], "rx": rx, "rz": rz, "h": h, "belly": 0.25, "blend": 6.0,
            "throat": {"r0": sky_r * 0.9, "r1": sky_r, "top": round(g_y + 6.0, 2), "blend": 5.0},
            "rock": "basalt", "finish": "raw",
        }]
        openings = [{"id": f"{cid}:well", "kind": "well", "c": [0.0, 0.0], "r": sky_r, "rim": 2.5}]
        gpatch = make_local_patch(patches.get(patch_key), ox, oz) if patch_key else None
        rec = {
            "id": cid, "name": name, "kind": "cavern", "group": group,
            "origin_scene": [ox, 0.0, oz],
            "pts_scene": [[ox, fy, oz]],
            "length_m": round(rx * 2.0, 1),
            "width_m": round(rz * 2.0, 1),
            "height_m": h,
            "chokes": [],
            "cover_min_m": 10.0,
            "max_grade_deg": 0.0,
            "portals": [],
            "skylights": [{
                "id": f"{cid}_sky", "name": name + " Skylight",
                "scene_pos": [ox, fy, oz], "ground_y": round(g_y, 2), "floor_y": fy,
                "r": sky_r, "rim": 2.5, "has_ramp": False,
            }],
            "halls": [{"id": cid, "name": name, "scene_pos": [ox, fy, oz], "rx": rx, "rz": rz, "h": h, "floor_y": fy}],
            "enclosed_stations": [],
            "torches": [],
            "drips_spec": {"spacing_m": 8.0, "count_max": 80},
            "roosts": [],
            "mount_r": 3200.0, "drop_r": 4600.0,
            "cavern_json": f"res://data/xanadu-sphere/tubes/{cid}.json",
            "cavern_bin": f"res://data/xanadu-sphere/tubes/{cid}.bin",
        }
        if lava:
            rec["lava_sump"] = lava
        legs.append(rec)
        bakes.append({
            "id": cid, "cell": cell, "chunk": 24, "seed": seed,
            "origin_scene": [ox, 0.0, oz],
            "prims": prims, "openings": openings,
            "ground_patch": gpatch, "ground_samples": [[0.0, 0.0, round(g_y, 2)]],
            "default_ground": round(g_y, 2),
            "works": {
                "skylight": {"x": 0.0, "y": round(g_y, 2), "z": 0.0, "r": sky_r, "rim": 2.5},
                "open_wells": [[0.0, round(g_y, 2), 0.0, sky_r]],
                "top_lamps": [],
            },
        })
        return rec

    # Trap L2 Boiling Crucible (140 m funnel crater over lava lake)
    l2p = points["trap_l2_crucible"]
    add_cavern("trap_l2_crucible", "Trap L2 — Boiling Crucible", l2p["scene"], l2p["ground_y"],
               55.0, 48.0, 28.0, 22.0, cell=2.0, group="decoy_feeder", patch_key="crucible_l2",
               lava={"scene_pos": [round(l2p["scene"][0], 2), round(l2p["ground_y"] - 37.2, 2), round(l2p["scene"][1], 2)], "radius": 38.0, "glow": 1.4},
               seed=9250)

    # Region master caverns (offset cav_alph_headwater ~92 m perpendicular to a1_w_p0 so its skylight never punches a pit in front of the Vale portal)
    ap = points["cav_alph_headwater"]
    ap_sc = [round(ap["scene"][0] + 48.0, 2), round(ap["scene"][1] + 78.0, 2)]
    add_cavern("cav_alph_headwater", "Alph Headwater Subglacial Reservoir", ap_sc, ap["ground_y"],
               62.0, 44.0, 32.0, 11.0, cell=2.0, patch_key="alph_headwater", seed=9301)

    ep = points["cav_erebus_ice_field"]
    add_cavern("cav_erebus_ice_field", "Erebus Blue-Ice Fumarole Vaults", ep["scene"], ep["ground_y"],
               58.0, 40.0, 28.0, 9.0, cell=2.0, patch_key="erebus_ice_field", seed=9302)

    bp = points["cav_bitta_spring"]
    add_cavern("cav_bitta_spring", "Bitta Spring Lava-Tube Mouth", bp["scene"], bp["ground_y"],
               42.0, 28.0, 18.0, 6.0, cell=1.5, patch_key="bitta_spring", seed=9303)

    lp = points["cav_lasso_spring"]
    add_cavern("cav_lasso_spring", "Lasso Spring Sub-Fan Cistern", lp["scene"], lp["ground_y"],
               48.0, 32.0, 20.0, 5.0, cell=1.5, patch_key="lasso_spring", seed=9304)

    # ------------------------------------------------------------------ 4. SEALED MASTER TUBES (records only)
    tubes_raw = json.load(open(TUBES_JSON, encoding="utf-8"))
    for t in tubes_raw:
        if t["id"] not in ("tube_xanadu_nw_09", "tube_xanadu_se_10"):
            continue
        lkey = "nw09_main" if t["id"] == "tube_xanadu_nw_09" else "se10_main"
        sm = lines[lkey]["samples"]
        pts_sc = [[round(sm[k][1], 2), round(sm[k][3] - t["depth_m"], 2), round(sm[k][2], 2)]
                  for k in range(0, len(sm), max(1, len(sm) // 24))]
        legs.append({
            "id": t["id"],
            "name": t["name"],
            "kind": "sealed",
            "group": "sealed",
            "width_m": t["width_m"],
            "height_m": t["height_m"],
            "depth_m": t["depth_m"],
            "km_lore": t["km"],
            "length_m": round(lines[lkey]["length_m"], 1),
            "pts_scene": pts_sc,
            "branches": [b["name"] for b in t.get("branches", [])],
            "caverns": [c["id"] for c in t.get("caverns", [])],
            "portals": [], "skylights": [], "halls": [], "enclosed_stations": [],
            "torches": [], "roosts": [], "mount_r": 0.0, "drop_r": 0.0,
            "cavern_json": None, "cavern_bin": None,
        })

    return legs, bakes


def build_stair_ancient_specs(stair_profile):
    """Build the 3 canonical ruined Ancient bore sections leading to/from Stair arcology:
    - stair_theodiga_e (Stair's Theodiga Bore & Divers' Prospect, flush at Catch_StairTheodigaBorePortal)
    - stair_theodiga_w (rift.bowl.theodiga-stair western flank portal facing Theodiga)
    - stair_parabola_s (rift.bowl.parabola-stair south portal under the Godsgate / SE Outer Wall)
    """
    lines = stair_profile["lines"]
    patches = stair_profile.get("patches", {})
    sp_info = stair_profile.get("stair_portal", {})
    best_deg = int(sp_info.get("best_bearing_deg", 45))

    legs = []
    bakes = []

    def add_ancient_bore(lid, name, line_key, s0, s1, w, h, cell, portal_compound,
                         hall_s=None, hall_rx=22.0, hall_rz=16.0, hall_h=16.0,
                         seed=9400, patch_key=None, start_slope_deg=0.0, portal_drop_m=0.0):
        samples = lines[line_key]["samples"]
        # Filter & resample to ~20 m spacing
        raw = [p for p in samples if p[0] >= s0 - 0.1 and p[0] <= s1 + 0.1]
        if len(raw) < 2:
            raw = [interp_samples(samples, s0), interp_samples(samples, s1)]
        sub = [raw[0]]
        for p in raw[1:-1]:
            if p[0] - sub[-1][0] >= 20.0:
                sub.append(p)
        sub.append(raw[-1])

        s_arr = [p[0] for p in sub]
        g_arr = [p[3] for p in sub]
        n = len(sub)
        # Anchor portal floor flush with ground_y (or recessed trench portal_drop_m below ground_y)
        f = [0.0] * n
        f[0] = g_arr[0] - portal_drop_m
        slope_max = math.tan(math.radians(MAX_GRADE_DEG - 0.5))
        dip_tan = math.tan(math.radians(abs(start_slope_deg)))
        # Target deep floor guaranteeing >= COVER_M + 2.0 everywhere past 60 m from the mouth
        deep_floor = f[0]
        for i in range(1, n):
            ds = max(0.01, s_arr[i] - s_arr[i - 1])
            d_from_mouth = s_arr[i] - s_arr[0]
            if d_from_mouth < 180.0 and start_slope_deg < 0.0:
                f[i] = f[i - 1] - ds * min(dip_tan, slope_max)
            else:
                f[i] = f[i - 1]
            # Guarantee interior cover past 60 m from mouth
            if d_from_mouth >= 60.0:
                max_f = g_arr[i] - h - (COVER_M + 1.5)
                if f[i] > max_f:
                    f[i] = max_f
        # Re-enforce grade cap backwards & forwards (keep portal end anchored at g_arr[0])
        for i in range(1, n):
            ds = max(0.01, s_arr[i] - s_arr[i - 1])
            if f[i] > f[i - 1] + slope_max * ds:
                f[i] = f[i - 1] + slope_max * ds
            if f[i] < f[i - 1] - slope_max * ds:
                f[i] = f[i - 1] - slope_max * ds
        for i in range(n - 2, -1, -1):
            ds = max(0.01, s_arr[i + 1] - s_arr[i])
            if f[i] > f[i + 1] + slope_max * ds:
                f[i] = f[i + 1] + slope_max * ds
            if f[i] < f[i + 1] - slope_max * ds:
                f[i] = f[i + 1] - slope_max * ds

        int_covs = [g_arr[i] - (f[i] + h) for i in range(n) if (s_arr[i] - s_arr[0]) >= 60.0]
        min_cov = min(int_covs) if int_covs else 0.0
        max_gr = max(math.degrees(math.atan2(abs(f[i] - f[i - 1]), max(0.01, s_arr[i] - s_arr[i - 1]))) for i in range(1, n))

        mid = n // 2
        ox = round(sub[mid][1], 1)
        oz = round(sub[mid][2], 1)
        scene_pts = [[round(sub[i][1], 2), round(f[i], 2), round(sub[i][2], 2)] for i in range(n)]
        local_pts = [[round(sub[i][1] - ox, 2), round(f[i], 2), round(sub[i][2] - oz, 2)] for i in range(n)]

        prims = chain_tube_prims(lid, local_pts, w, h, ledge=None, chokes=None, blend=3.5, spring=0.40)
        halls = []
        if hall_s is not None:
            # Find nearest resampled point to hall_s
            hi = min(range(n), key=lambda i: abs((s_arr[i] - s_arr[0]) - hall_s))
            hp = scene_pts[hi]
            halls.append({
                "id": f"hall_{lid}",
                "scene_pos": [round(hp[0], 2), round(hp[1], 2), round(hp[2], 2)],
                "floor_y": round(hp[1], 2),
                "rx": hall_rx,
                "rz": hall_rz,
                "h": hall_h,
            })
            prims.append({
                "id": f"hall_{lid}",
                "owner": "stair",
                "kind": "hall",
                "c": [round(hp[0] - ox, 2), round(hp[1], 2), round(hp[2] - oz, 2)],
                "rx": hall_rx, "rz": hall_rz, "h": hall_h,
                "belly": 0.20, "blend": 5.0,
                "rock": "basalt", "finish": "raw",
            })

        d_in = [scene_pts[1][0] - scene_pts[0][0], scene_pts[1][2] - scene_pts[0][2]]
        portals = [make_portal(f"{lid}_p0", scene_pts[0], d_in, w, h, portal_compound, notch_len=32.0, notch_w=w + 8.0)]
        skip_near = [(scene_pts[0][0], scene_pts[0][2], 26.0), (scene_pts[-1][0], scene_pts[-1][2], 20.0)]
        for hd in halls:
            skip_near.append((hd["scene_pos"][0], hd["scene_pos"][2], max(hd["rx"], hd["rz"]) + 4.0))
        torches = make_torches(scene_pts, w, spacing=56.0, wall_side=1.0, skip_near=skip_near)

        open_wells = [[round(po["scene_pos"][0] - ox, 2), round(po["floor_y"] + h * 0.55, 2), round(po["scene_pos"][2] - oz, 2), round(w * 0.5, 2)] for po in portals]
        shader_torches = torches[:12]
        works = {
            "top_lamps": [[round(t[0] - ox, 2), round(t[1], 2), round(t[2] - oz, 2)] for t in shader_torches],
            "open_wells": open_wells,
        }
        gs = [[round(sub[i][1] - ox, 2), round(sub[i][2] - oz, 2), round(g_arr[i], 2)] for i in range(n)]
        gpatch = make_local_patch(patches.get(patch_key), ox, oz) if patch_key else None
        length_m = sum(math.hypot(scene_pts[i][0] - scene_pts[i - 1][0], scene_pts[i][2] - scene_pts[i - 1][2]) for i in range(1, n))

        leg_rec = {
            "id": lid,
            "name": name,
            "kind": "ancient_bore",
            "group": "stair_ancient",
            "style": "ancient_ruined",
            "seal_end": True,
            "origin_scene": [ox, 0.0, oz],
            "pts_scene": scene_pts,
            "length_m": round(length_m, 1),
            "width_m": w,
            "height_m": h,
            "chokes": [],
            "cover_min_m": round(min_cov, 2),
            "max_grade_deg": round(max_gr, 2),
            "portals": portals,
            "skylights": [],
            "halls": halls,
            "enclosed_stations": [],
            "torches": torches,
            "drips_spec": {"spacing_m": 14.0, "count_max": 32},
            "roosts": [],
            "mount_r": 2200.0,
            "drop_r": 3200.0,
            "cavern_json": f"res://data/xanadu-sphere/tubes/{lid}.json",
            "cavern_bin": f"res://data/xanadu-sphere/tubes/{lid}.bin",
        }
        legs.append(leg_rec)
        bakes.append({
            "id": lid,
            "cell": cell,
            "chunk": 24,
            "seed": seed,
            "origin_scene": [ox, 0.0, oz],
            "prims": prims,
            "openings": [],
            "ground_patch": gpatch,
            "ground_samples": gs,
            "default_ground": round(sum(g_arr) / len(g_arr), 2),
            "works": works,
        })
        return leg_rec

    add_ancient_bore(
        "stair_theodiga_e",
        "Stair Arcology — Theodiga Bore & Divers' Prospect (Ruined Ancient)",
        f"stair_theodiga_e_{best_deg}", 0.0, 640.0,
        w=16.0, h=11.5, cell=1.0,
        portal_compound="Ancient_StairBorePortal",
        hall_s=360.0, hall_rx=22.0, hall_rz=16.0, hall_h=16.0,
        seed=9401, patch_key="stair_theodiga_e", start_slope_deg=-9.0, portal_drop_m=6.5,
    )
    add_ancient_bore(
        "stair_theodiga_w",
        "Theodiga–Stair Bore — West Flank Portal (Ruined Ancient)",
        "stair_theodiga_w", 0.0, 680.0,
        w=16.0, h=11.5, cell=1.0,
        portal_compound="Ancient_BorePortal",
        hall_s=380.0, hall_rx=20.0, hall_rz=15.0, hall_h=15.5,
        seed=9402, patch_key="stair_theodiga_w", start_slope_deg=0.0, portal_drop_m=0.0,
    )
    add_ancient_bore(
        "stair_parabola_s",
        "Stair–Parabola Bore — South Godsgate Portal (Ruined Ancient)",
        "stair_parabola_s", 100.0, 860.0,
        w=18.0, h=12.0, cell=1.0,
        portal_compound="Ancient_BorePortal",
        hall_s=440.0, hall_rx=24.0, hall_rz=18.0, hall_h=17.0,
        seed=9403, patch_key="stair_parabola_s", start_slope_deg=0.0, portal_drop_m=0.0,
    )
    return legs, bakes


def run_checks(legs):
    fails = []
    for L in legs:
        if L["kind"] == "sealed":
            continue
        lid = L["id"]
        if L["max_grade_deg"] > 10.0:
            fails.append(f"{lid}: max_grade_deg={L['max_grade_deg']} > 10.0")
        if L["group"] in ("route_a", "decoy_feeder", "stair_ancient") and L["cover_min_m"] < 7.5:
            fails.append(f"{lid}: cover_min_m={L['cover_min_m']} < 7.5")
        if L["cavern_bin"]:
            bp = os.path.join(OUT_DIR, os.path.basename(L["cavern_bin"]))
            if os.path.isfile(bp):
                sz = os.path.getsize(bp)
                if sz > MAX_BIN_BYTES:
                    fails.append(f"{lid}: bin size {sz/1048576:.2f} MB > 10 MB")
            else:
                fails.append(f"{lid}: missing bin {bp}")
    if fails:
        print("CHECK FAILURES:")
        for f in fails:
            print("  FAIL", f)
        return False
    print("ALL CHECKS PASSED!")
    return True


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", required=True)
    ap.add_argument("--stair-profile", default="")
    ap.add_argument("--only", default="")
    ap.add_argument("--skip-bake", action="store_true")
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    profile = json.load(open(args.profile, encoding="utf-8"))
    legs, bakes = build_specs(profile)
    if args.stair_profile:
        stair_profile = json.load(open(args.stair_profile, encoding="utf-8"))
        s_legs, s_bakes = build_stair_ancient_specs(stair_profile)
        legs.extend(s_legs)
        bakes.extend(s_bakes)
    os.makedirs(OUT_DIR, exist_ok=True)

    only_set = set(args.only.split(",")) if args.only else None
    node = find_node()
    if not args.skip_bake:
        with tempfile.TemporaryDirectory() as td:
            baker_js = os.path.join(td, "bake.js")
            with open(baker_js, "w", encoding="utf-8") as f:
                f.write(NODE_BAKER_JS)
            for b in bakes:
                if only_set and b["id"] not in only_set:
                    continue
                spec_p = os.path.join(td, f"{b['id']}.spec.json")
                with open(spec_p, "w", encoding="utf-8") as f:
                    json.dump(b, f, allow_nan=False)
                out_j = os.path.join(OUT_DIR, f"{b['id']}.json")
                out_b = os.path.join(OUT_DIR, f"{b['id']}.bin")
                r = subprocess.run([node, baker_js, REPO, spec_p, out_j, out_b], capture_output=True, text=True)
                if r.returncode != 0:
                    print("BAKE ERROR for", b["id"], r.stdout, r.stderr)
                    sys.exit(1)
                print(r.stdout.strip())

    # Write single network record
    doc = {
        "format": "krator-twins-tubes",
        "version": 1,
        "cover_target_m": COVER_M,
        "max_grade_deg": MAX_GRADE_DEG,
        "legs": legs,
    }
    with open(NETWORK_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(doc, f, indent=2, allow_nan=False)
        f.write("\n")
    print(f"wrote {NETWORK_JSON} ({len(legs)} legs)")
    for L in legs:
        if L["kind"] == "sealed":
            print(f"  [sealed] {L['id']:22s} len={L['length_m']:6.1f}m")
        else:
            bp = os.path.join(OUT_DIR, os.path.basename(L["cavern_bin"]))
            mb = os.path.getsize(bp) / 1048576.0 if os.path.isfile(bp) else 0.0
            print(f"  [{L['group']:13s}] {L['id']:22s} len={L['length_m']:6.1f}m cov>={L['cover_min_m']:5.1f}m gr<={L['max_grade_deg']:4.1f}deg bin={mb:4.2f}MB portals={len(L['portals'])} sky={len(L['skylights'])}")

    if args.check:
        if not run_checks(legs):
            sys.exit(1)


if __name__ == "__main__":
    main()
