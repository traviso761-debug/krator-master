#!/usr/bin/env python3
"""Terrain-routes `openworld/macro-highways.json` (+ allowed Rift/Catch `ex_ancient_surface`
alignments) onto the open-world baked ground grids (`xanadu-drawn`, `se-basins-drawn`,
`ehighlands-ground`) and exports `godot/data/sim/openworld_highways.json`.

Invariants enforced:
  1. Strict 3-tier modern hierarchy (Tier 1 major_trunk_highway > Tier 2 provincial_market_road >
     Tier 3 local_spur_caravan_track) + only the 4 canonical `ex_ancient_surface` Rift/Catch
     surface routes (0 `underground_line` bores on the surface).
  2. Strict Lizardman East/West Coil autarky (0 commercial roads touching any Lizardman settlement)
     and 0 roads touching hidden Hub 01 (`sodpa02bfv`).
  3. Routes curve around lakes, follow low-grade passes over `wide_h.u16`, share trunk corridors,
     and clip outside dense city/town cores so highways meet town gates cleanly.
"""
from __future__ import annotations

import json
import math
import os
import sys
from pathlib import Path

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "openworld" / "xanadu-sphere" / "tools"))
import world_map as WM  # noqa: E402

LIZARD_FACTIONS = {"lizardmen", "lizardman", "east_coil", "west_coil"}
HIDDEN_IDS = {"sodpa02bfv", "hub01"}

SPEED_MULT = {
    3: 1.22,  # Tier 1: major_trunk_highway / maintained ex-Ancient surface highway
    2: 1.15,  # Tier 2: provincial_market_road / worn ex-Ancient scarp cut
    1: 1.08,  # Tier 3: local_spur_caravan_track / ruined scarp track
}

DRAWN_WIDTH_M = {
    1: 6.4,   # Tier 1 drawn carriageway width (m) on 1:20 terrain
    2: 4.4,   # Tier 2 drawn carriageway width (m)
    3: 2.8,   # Tier 3 drawn carriageway width (m)
}


def chaikin(pts: np.ndarray, passes: int = 2) -> np.ndarray:
    p = pts
    for _ in range(passes):
        if len(p) < 3:
            break
        out = [p[0]]
        for i in range(len(p) - 1):
            if i > 0:
                out.append(0.75 * p[i] + 0.25 * p[i + 1])
            if i < len(p) - 2:
                out.append(0.25 * p[i] + 0.75 * p[i + 1])
        out.append(p[-1])
        p = np.asarray(out, dtype=float)
    return p


def dp_thin(pts: np.ndarray, tol: float = 4.0, max_seg: float = 160.0) -> np.ndarray:
    if len(pts) <= 2:
        return pts
    keep = {0, len(pts) - 1}
    stack = [(0, len(pts) - 1)]
    while stack:
        a, b = stack.pop()
        if b - a < 2:
            continue
        e = pts[b] - pts[a]
        ee = float(np.dot(e, e))
        v = pts[a + 1:b] - pts[a]
        t = np.clip((v @ e) / max(ee, 1e-9), 0.0, 1.0)
        d = np.hypot(*(v - t[:, None] * e).T)
        k = int(np.argmax(d))
        if float(d[k]) > tol:
            keep.add(a + 1 + k)
            stack.append((a, a + 1 + k))
            stack.append((a + 1 + k, b))
    ordered = pts[sorted(keep)]
    # Subdivide long straight runs so 3D ribbons hug undulating terrain cleanly
    out = [ordered[0]]
    for i in range(len(ordered) - 1):
        p0, p1 = ordered[i], ordered[i + 1]
        dist = float(np.hypot(p1[0] - p0[0], p1[1] - p0[1]))
        n = max(1, int(math.ceil(dist / max_seg)))
        for s in range(1, n + 1):
            out.append(p0 + (p1 - p0) * (s / n))
    return np.asarray(out, dtype=float)


def clip_town_cores(pts: np.ndarray, cores: list[tuple[float, float, float]]) -> np.ndarray:
    """Trim start/end segments inside large urban lot cores so roads meet outer gates cleanly."""
    if len(pts) < 2 or not cores:
        return pts
    p = pts.copy()
    for end_idx in (0, -1):
        ep = p[end_idx]
        for cx, cz, r in cores:
            if math.hypot(ep[0] - cx, ep[1] - cz) < r:
                # Walk inward along polyline until first point >= r
                if end_idx == 0:
                    cut = 0
                    while cut < len(p) - 2 and math.hypot(p[cut][0] - cx, p[cut][1] - cz) < r:
                        cut += 1
                    p = p[cut:]
                else:
                    cut = len(p) - 1
                    while cut > 1 and math.hypot(p[cut][0] - cx, p[cut][1] - cz) < r:
                        cut -= 1
                    p = p[:cut + 1]
                break
    return p


class WideRouter:
    def __init__(self, data_dir: Path, step_stride: int = 2) -> None:
        idx = json.loads((data_dir / "index.json").read_text(encoding="utf-8"))
        wide_meta = idx["wide"]
        wbox = wide_meta["box"]
        self.x0 = float(wbox[0])
        self.z0 = float(wbox[1])
        self.cell0 = float(wide_meta["h"]["cell"])
        nx0 = int(wide_meta["h"]["n"][0])
        nz0 = int(wide_meta["h"]["n"][1])
        hr = wide_meta.get("h_range", idx["h_range"])
        lo, hi = float(hr[0]), float(hr[1])
        raw = np.fromfile(data_dir / "wide_h.u16", dtype=np.uint16).reshape(nz0, nx0)
        H0 = lo + raw.astype(np.float32) * ((hi - lo) / 65535.0)

        # Build lake mask on wide grid
        wet0 = np.zeros((nz0, nx0), dtype=bool)
        for L in idx.get("lakes", []):
            bx = L.get("box")
            if not bx or len(bx) < 4:
                continue
            lvl = float(L.get("level", -1e9))
            i0 = max(0, int((float(bx[0]) - self.x0) / self.cell0))
            i1 = min(nx0 - 1, int((float(bx[2]) - self.x0) / self.cell0) + 1)
            j0 = max(0, int((float(bx[1]) - self.z0) / self.cell0))
            j1 = min(nz0 - 1, int((float(bx[3]) - self.z0) / self.cell0) + 1)
            if i1 >= i0 and j1 >= j0:
                sub = H0[j0:j1 + 1, i0:i1 + 1]
                wet0[j0:j1 + 1, i0:i1 + 1] |= (sub < lvl - 0.8)

        self.stride = step_stride
        self.cell = self.cell0 * step_stride
        self.H = H0[::step_stride, ::step_stride]
        self.wet = wet0[::step_stride, ::step_stride]
        self.nz, self.nx = self.H.shape
        self.box = (
            self.x0,
            self.z0,
            self.x0 + (self.nx - 1) * self.cell,
            self.z0 + (self.nz - 1) * self.cell,
        )
        self.used = np.zeros((self.nz, self.nx), dtype=bool)
        self.idx = idx

    def contains(self, x: float, z: float, pad: float = 0.0) -> bool:
        return (
            self.box[0] - pad <= x <= self.box[2] + pad
            and self.box[1] - pad <= z <= self.box[3] + pad
        )

    def to_ij(self, x: float, z: float) -> tuple[int, int]:
        i = int(round((x - self.x0) / self.cell))
        j = int(round((z - self.z0) / self.cell))
        return max(0, min(self.nx - 1, i)), max(0, min(self.nz - 1, j))

    def route(self, a: tuple[float, float], b: tuple[float, float], pad_m: float = 9000.0) -> np.ndarray:
        dist = math.hypot(b[0] - a[0], b[1] - a[1])
        if dist < self.cell * 1.5:
            return np.asarray([a, b], dtype=float)
        pad = max(pad_m, dist * 0.42)
        ia, ja = self.to_ij(*a)
        ib, jb = self.to_ij(*b)
        pad_c = max(6, int(math.ceil(pad / self.cell)))
        i0 = max(0, min(ia, ib) - pad_c)
        i1 = min(self.nx - 1, max(ia, ib) + pad_c)
        j0 = max(0, min(ja, jb) - pad_c)
        j1 = min(self.nz - 1, max(ja, jb) + pad_c)
        sub_h = self.H[j0:j1 + 1, i0:i1 + 1]
        sub_w = self.wet[j0:j1 + 1, i0:i1 + 1]
        sub_u = self.used[j0:j1 + 1, i0:i1 + 1]
        snz, snx = sub_h.shape
        n = snz * snx
        grid = np.arange(n, dtype=np.int32).reshape(snz, snx)

        rows, cols, costs = [], [], []
        neigh = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)]
        for dj, di in neigh:
            s_j0, s_j1 = max(0, -dj), snz - max(0, dj)
            s_i0, s_i1 = max(0, -di), snx - max(0, di)
            if s_j1 <= s_j0 or s_i1 <= s_i0:
                continue
            src = grid[s_j0:s_j1, s_i0:s_i1]
            dst = grid[s_j0 + dj:s_j1 + dj, s_i0 + di:s_i1 + di]
            L = self.cell * math.hypot(di, dj)
            dh = np.abs(sub_h[s_j0 + dj:s_j1 + dj, s_i0 + di:s_i1 + di] - sub_h[s_j0:s_j1, s_i0:s_i1])
            grade = dh / L
            # Penalize steep grades strongly and lakes heavily (allowing narrow river/strait crossings only if unavoidable)
            w = L * (1.0 + 28.0 * (grade ** 2) + 90.0 * np.maximum(grade - 0.22, 0.0))
            wet_edge = sub_w[s_j0:s_j1, s_i0:s_i1] | sub_w[s_j0 + dj:s_j1 + dj, s_i0 + di:s_i1 + di]
            w = np.where(wet_edge, w + L * 42.0, w)
            shared = sub_u[s_j0:s_j1, s_i0:s_i1] & sub_u[s_j0 + dj:s_j1 + dj, s_i0 + di:s_i1 + di]
            w = np.where(shared, w * 0.48, w)
            rows.append(src.ravel())
            cols.append(dst.ravel())
            costs.append(w.ravel())

        G = coo_matrix((np.concatenate(costs), (np.concatenate(rows), np.concatenate(cols))), shape=(n, n)).tocsr()
        start_k = (ja - j0) * snx + (ia - i0)
        end_k = (jb - j0) * snx + (ib - i0)
        d_vec, pred = dijkstra(G, directed=True, indices=start_k, return_predecessors=True)
        if not np.isfinite(d_vec[end_k]):
            return np.asarray([a, b], dtype=float)
        path_idx = []
        cur = end_k
        while cur >= 0 and cur != start_k:
            path_idx.append(cur)
            cur = int(pred[cur])
            if len(path_idx) > n:
                break
        path_idx.append(start_k)
        path_idx.reverse()
        pts = [a]
        for k in path_idx[1:-1]:
            rj, ri = divmod(k, snx)
            gj, gi = j0 + rj, i0 + ri
            self.used[gj, gi] = True
            pts.append((self.x0 + gi * self.cell, self.z0 + gj * self.cell))
        pts.append(b)
        arr = np.asarray(pts, dtype=float)
        arr = chaikin(arr, passes=2)
        arr[0] = a
        arr[-1] = b
        return dp_thin(arr, tol=4.5, max_seg=140.0)


def build_pin_lookup(W: WM.HS.World, mh: dict, mt: dict, xa_idx: dict, sb_places: dict) -> tuple[dict[str, tuple[float, float]], set[str], list[tuple[float, float, float]]]:
    pins: dict[str, tuple[float, float]] = {}
    lizard_ids: set[str] = set()
    cores: list[tuple[float, float, float]] = []

    for s in mt.get("settlements", []):
        sid = str(s.get("id", ""))
        fac = str(s.get("faction", "")).lower()
        if fac in LIZARD_FACTIONS or sid.startswith("lz.") or sid in ("tubes", "sa8xk6pimb"):
            lizard_ids.add(sid)
        px = s.get("px")
        if sid and isinstance(px, list) and len(px) >= 2:
            rx = (float(px[0]) - 960.0) * 2000.0
            rz = (float(px[1]) - 1540.0) * 2000.0
            d = W.forward(np.array([rx]), np.array([rz]))
            pins[sid] = (float(d[0, 0]), float(d[1, 0]))

    # Override with exact open-world drawn pins from xanadu-drawn/index.json
    for tid, rec in xa_idx.get("towns", {}).items():
        if isinstance(rec, list) and len(rec) >= 2:
            pins[str(tid)] = (float(rec[0]), float(rec[1]))
            r = float(rec[3]) if len(rec) >= 4 else 400.0
            if r >= 500.0:
                cores.append((float(rec[0]), float(rec[1]), min(r * 0.42, 620.0)))

    for pkey, rec in xa_idx.get("se_expansion", {}).get("pins", {}).items():
        if isinstance(rec, dict) and isinstance(rec.get("drawn"), list) and len(rec["drawn"]) >= 2:
            sid = str(rec.get("id", ""))
            if sid:
                pins[sid] = (float(rec["drawn"][0]), float(rec["drawn"][1]))
            if ":" in pkey:
                pins[pkey.split(":", 1)[1]] = (float(rec["drawn"][0]), float(rec["drawn"][1]))

    # Override with exact SE Basins settlement drawn coords
    for sid, rec in sb_places.get("settlements", {}).items():
        if isinstance(rec, dict) and isinstance(rec.get("drawn"), list) and len(rec["drawn"]) >= 2:
            pt = (float(rec["drawn"][0]), float(rec["drawn"][1]))
            pins[str(sid)] = pt
            if sid == "kf-darling":
                pins["sc3dsw9tjl"] = pt
                cores.append((pt[0], pt[1], 180.0))

    # Also register ancient_transit nodes
    for n in mh.get("ancient_transit", {}).get("nodes", []):
        nid = str(n.get("id", ""))
        px = n.get("px")
        if nid and nid not in pins and isinstance(px, list) and len(px) >= 2:
            rx = (float(px[0]) - 960.0) * 2000.0
            rz = (float(px[1]) - 1540.0) * 2000.0
            d = W.forward(np.array([rx]), np.array([rz]))
            pins[nid] = (float(d[0, 0]), float(d[1, 0]))

    return pins, lizard_ids, cores


def drawn_pt_from_px(W: WM.HS.World, px: list[float]) -> tuple[float, float]:
    rx = (float(px[0]) - 960.0) * 2000.0
    rz = (float(px[1]) - 1540.0) * 2000.0
    d = W.forward(np.array([rx]), np.array([rz]))
    return float(d[0, 0]), float(d[1, 0])


def main() -> None:
    mh = json.loads((ROOT / "openworld" / "macro-highways.json").read_text(encoding="utf-8"))
    mt = json.loads((ROOT / "godot" / "data" / "sim" / "macro_east_trade_and_highways.json").read_text(encoding="utf-8"))
    xa_dir = ROOT / "godot" / "data" / "xanadu-drawn"
    sb_dir = ROOT / "godot" / "data" / "se-basins-drawn"
    eh_dir = ROOT / "godot" / "data" / "ehighlands-ground"
    sb_places = json.loads((ROOT / "godot" / "se_basins" / "places.json").read_text(encoding="utf-8"))

    W = WM.build()
    xa_router = WideRouter(xa_dir, step_stride=2)
    sb_router = WideRouter(sb_dir, step_stride=2)
    pins, lizard_ids, cores = build_pin_lookup(W, mh, mt, xa_router.idx, sb_places)

    # Pre-seed hand-routed trails (Erehwon <-> Theodiga, Theodiga <-> Qiblai) so Tier 1 trunk matches LandWays!
    hand_trails: dict[frozenset[str], np.ndarray] = {}
    trails_path = ROOT / "openworld" / "xanadu-sphere" / "trails.json"
    if trails_path.exists():
        tdoc = json.loads(trails_path.read_text(encoding="utf-8"))
        name_to_id = {"Erehwon": "s57bkv9741", "Theodiga": "s4zvgepuru", "Qiblai": "skm4jjo2vl"}
        for tr in tdoc.get("trails", []):
            fa = name_to_id.get(str(tr.get("from", "")), "")
            tb = name_to_id.get(str(tr.get("to", "")), "")
            if fa and tb and tr.get("pts"):
                pts = dp_thin(np.asarray(tr["pts"], dtype=float), tol=2.5, max_seg=90.0)
                hand_trails[frozenset([fa, tb])] = pts
                for p in pts:
                    gi, gj = xa_router.to_ij(float(p[0]), float(p[1]))
                    xa_router.used[gj, gi] = True

    edges = sorted(mh["modern_highways"]["edges"], key=lambda e: (int(e["tier"]), float(e.get("km", 0.0))))
    allowed_anc = set(mh["ancient_transit"].get("allowed_rift_catch_surface_ids", []))

    xa_roads = []
    sb_roads = []

    # Compute tight bounding box of SE Basins' 4 regions + skirt
    sb_min_x, sb_min_z, sb_max_x, sb_max_z = 1e9, 1e9, -1e9, -1e9
    for rname, rrec in sb_router.idx.get("se", {}).get("regions", {}).items():
        if rname not in ("loom-chasms", "siphon-pits", "slabfields", "ricochetpeaks"):
            continue
        for pt in rrec.get("drawn", []):
            sb_min_x = min(sb_min_x, float(pt[0]))
            sb_min_z = min(sb_min_z, float(pt[1]))
            sb_max_x = max(sb_max_x, float(pt[0]))
            sb_max_z = max(sb_max_z, float(pt[1]))
    sb_own_box = (sb_min_x - 16000.0, sb_min_z - 16000.0, sb_max_x + 16000.0, sb_max_z + 16000.0)

    def in_sb_own(pt: tuple[float, float]) -> bool:
        return sb_own_box[0] <= pt[0] <= sb_own_box[2] and sb_own_box[1] <= pt[1] <= sb_own_box[3]

    def add_drawn_road(rec_base: dict, a: tuple[float, float], b: tuple[float, float], key_pair: frozenset[str], regs: set[str]) -> None:
        in_xa = ("greater_xanadu" in regs or not regs) and (xa_router.contains(*a, pad=2000.0) and xa_router.contains(*b, pad=12000.0))
        in_sb = ("se_basins" in regs or (in_sb_own(a) and in_sb_own(b))) and (sb_router.contains(*a, pad=2000.0) and sb_router.contains(*b, pad=12000.0))
        if in_xa:
            if key_pair in hand_trails:
                pts = hand_trails[key_pair]
            else:
                pts = clip_town_cores(xa_router.route(a, b), cores)
            if len(pts) >= 2:
                r = dict(rec_base)
                r["pts"] = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in pts]
                xa_roads.append(r)
        if in_sb:
            pts_sb = clip_town_cores(sb_router.route(a, b), cores)
            if len(pts_sb) >= 2:
                r2 = dict(rec_base)
                r2["pts"] = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in pts_sb]
                sb_roads.append(r2)

    for e in edges:
        u = str(e["from"])
        v = str(e["to"])
        if u in lizard_ids or v in lizard_ids or u in HIDDEN_IDS or v in HIDDEN_IDS:
            continue
        a = pins.get(u) or drawn_pt_from_px(W, e["from_px"])
        b = pins.get(v) or drawn_pt_from_px(W, e["to_px"])
        tier = int(e["tier"])
        qrank = int(e["quality_rank"])
        dw = DRAWN_WIDTH_M.get(tier, 3.0)
        rec = {
            "id": str(e["id"]),
            "name": str(e["name"]),
            "from": u,
            "to": v,
            "tier": tier,
            "tier_name": str(e["tier_name"]),
            "mode": "modern_highway",
            "surface": str(e["surface"]),
            "width_m": float(e["width_m"]),
            "drawn_w": dw,
            "quality_rank": qrank,
            "speed_mult": SPEED_MULT.get(qrank, 1.08),
        }
        add_drawn_road(rec, a, b, frozenset([u, v]), {str(e.get("from_region", "")), str(e.get("to_region", ""))})

    # Add ONLY allowed surface ex-Ancient alignments (never underground_line bores!)
    for seg in mh.get("ancient_transit", {}).get("segments", []):
        if str(seg.get("mode", "")) != "ex_ancient_surface":
            continue
        sid = str(seg.get("id", ""))
        if str(seg.get("sphere", "")) == "rift_catch" and sid not in allowed_anc:
            continue
        u = str(seg.get("from", ""))
        v = str(seg.get("to", ""))
        if u in lizard_ids or v in lizard_ids or u in HIDDEN_IDS or v in HIDDEN_IDS:
            continue
        a = pins.get(u) or drawn_pt_from_px(W, seg["from_px"])
        b = pins.get(v) or drawn_pt_from_px(W, seg["to_px"])
        cond = str(seg.get("condition", "worn_scarp_cut"))
        qrank = 3 if cond == "partly_maintained" else (2 if "worn" in cond else 1)
        tier = 1 if qrank == 3 else (2 if qrank == 2 else 3)
        rec = {
            "id": sid,
            "name": str(seg.get("name", sid)),
            "from": u,
            "to": v,
            "tier": tier,
            "tier_name": "ex_ancient_surface",
            "mode": "ex_ancient_surface",
            "condition": cond,
            "surface": "engineered_ancient_stone_" + cond,
            "width_m": float(seg.get("usable_width_m", 0.0) or 3.0),
            "drawn_w": 7.2 if qrank == 3 else (4.8 if qrank == 2 else 3.2),
            "quality_rank": qrank,
            "speed_mult": SPEED_MULT.get(qrank, 1.08),
        }
        add_drawn_road(rec, a, b, frozenset([u, v]), {"greater_xanadu"})

    # Eastern Highlands (`origin_px = [1074, 888]`, 1:1 `m_per_px = 2000.0`)
    eh_roads = []
    if (eh_dir / "index.json").exists():
        eh_router = WideRouter(eh_dir, step_stride=6)
        eh_origin = eh_router.idx.get("origin_px", [1074.0, 888.0])
        eh_mpp = float(eh_router.idx.get("m_per_px", 2000.0))
        for e in edges:
            if "e_highlands" not in (e.get("from_region"), e.get("to_region")):
                continue
            u, v = str(e["from"]), str(e["to"])
            if u in lizard_ids or v in lizard_ids:
                continue
            ax = (float(e["from_px"][0]) - float(eh_origin[0])) * eh_mpp
            az = (float(e["from_px"][1]) - float(eh_origin[1])) * eh_mpp
            bx = (float(e["to_px"][0]) - float(eh_origin[0])) * eh_mpp
            bz = (float(e["to_px"][1]) - float(eh_origin[1])) * eh_mpp
            if not (eh_router.contains(ax, az, 5000.0) or eh_router.contains(bx, bz, 5000.0)):
                continue
            pts = eh_router.route((ax, az), (bx, bz), pad_m=18000.0)
            tier = int(e["tier"])
            qrank = int(e["quality_rank"])
            eh_roads.append({
                "id": str(e["id"]),
                "name": str(e["name"]),
                "from": u,
                "to": v,
                "tier": tier,
                "tier_name": str(e["tier_name"]),
                "mode": "modern_highway",
                "surface": str(e["surface"]),
                "width_m": float(e["width_m"]),
                "drawn_w": float(e["width_m"]),
                "quality_rank": qrank,
                "speed_mult": SPEED_MULT.get(qrank, 1.08),
                "pts": [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in pts],
            })

    out_path = ROOT / "godot" / "data" / "sim" / "openworld_highways.json"
    payload = {
        "format": "krator-openworld-highways",
        "version": 1,
        "source": "openworld/macro-highways.json",
        "speed_multipliers": {
            "off_road": 1.00,
            "tier_3_track": 1.08,
            "tier_2_road": 1.15,
            "tier_1_highway": 1.22,
        },
        "xanadu_drawn": xa_roads,
        "se_basins_drawn": sb_roads,
        "ehighlands": eh_roads,
    }
    out_path.write_text(json.dumps(payload, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")
    print(
        f"Exported {out_path.relative_to(ROOT).as_posix()} ({out_path.stat().st_size / 1024:.1f} KB): "
        f"xanadu_drawn={len(xa_roads)}, se_basins_drawn={len(sb_roads)}, ehighlands={len(eh_roads)}"
    )


if __name__ == "__main__":
    main()
