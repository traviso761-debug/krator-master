"""W4 outlaw band props, part A (BF-04 BF-05 BF-06 BF-07 BF-08 BF-11 BF-12): Godot-native 1K PBR hand props.

Driven by `outlaw_bands_props_native.py` (`--part a`). Each prop follows the bandit section of
`bandits_screamers_mercs_props_native.py`: palm at the origin, hafts and blades along +Y with the edge toward +Z, trigger
arms along +Z, hanging props (`hang`) with their bail along Y and the body along +Z, edibles with `Bite_0..2` stage
nodes and a `Bite_Pos` marker. `_hero` pieces raise an existing prop for the band's leader.

Lore held here: no script or letters on any token (marks are shape and paint only); the Black Ninth's sword is a straight
double-edged Violet Storm sword with shrine gilt (no Japanese blade, fitting or name) and their bow a composite horse bow;
the Glass-Eaters' "fireclay cake" is a griddle cake baked on a shard of a broken fireclay retort (fireclay itself is the
band's retort clay, not food).
"""
from __future__ import annotations

import math
from typing import Any, Callable, Dict, List, Optional, Sequence, Set, Tuple

import numpy as np

import bandits_screamers_mercs_props_native as bsm

PROP_IDS: List[str] = [
    "bdt_rv_skein_cutter_sickle_hero",
    "bdt_rv_free_clan_broadsword",
    "bdt_rv_red_chalk_skein",
    "bdt_rv_tolled_bale",
    "bdt_sth_culvert_cleaver_hero",
    "bdt_sth_cracked_waterskin",
    "bdt_ge_naphtha_fire_pot_hero",
    "bdt_ge_cracked_lens",
    "Bite_BdtGlassEaterFireclayCake",
    "bdt_ts_stalker_hook_blade_hero",
    "bdt_ts_dead_cell_badge",
    "bdt_fg_lochaber_axe_hero",
    "bdt_fg_wildcat_feather",
    "bdt_fg_hornbairn_ivory_ring",
    "bdt_fg_crag_drove_horn_tip",
    "bdt_xb_violet_storm_sword",
    "bdt_xb_horse_bow",
    "bdt_xb_caltrop_pouch",
    "bdt_xb_dung_smoke_pot",
    "bdt_xb_blacked_wheel",
    "bdt_xb_tea_brick",
    "bdt_ddv_war_lance",
    "bdt_ddv_trade_musket",
    "bdt_ddv_painted_hand",
    "Bite_BdtDustDevilJerky",
]

Mesh = bsm.gnat.NativePropMesh
Vec = Tuple[float, float, float]
TAU = 2.0 * math.pi

ARMS, TOKENS, LOOT, PROVISIONS = "Outlaw Arms", "Outlaw Tokens", "Outlaw Loot", "Outlaw Provisions"
SUPPORT_TRIGGER = [0.0, 0.05, 0.16, 0.0, 0.05, 0.44]
STOCK_TRIGGER = [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06]
EAT = {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]}


def _meta(label: str, hand: str, kind: str, grip: str, subset: str, band: str, hero: Optional[str] = None,
          **extra: Any) -> Dict[str, Any]:
    rec: Dict[str, Any] = {"label": label, "hand": hand, "kind": kind, "grip": grip}
    rec.update(extra)
    rec.update({"people": "bandits", "culture_label": "Bandits & Outlaws", "subset": subset, "band": band})
    if hero:
        rec["hero"] = hero
    return rec


def _mat(color: str, lib: Optional[str] = None, metallic: float = 0.0, rough: float = 0.5, relief: str = "",
         **kw: Any) -> Dict[str, Any]:
    d: Dict[str, Any] = {"color": color, "metallic": metallic, "roughness": rough, "relief": relief}
    if lib:
        d["library"] = lib
    d.update(kw)
    return d


def _metal(color: str, lib: str, rough: float = 0.3, metallic: float = 0.9) -> Dict[str, Any]:
    return _mat(color, lib, metallic, rough, relief="watered_fluted", relief_strength=1.6)


def _ember(color: str = "#ff6a18", energy: float = 2.6) -> Dict[str, Any]:
    return {"color": color, "metallic": 0.0, "roughness": 0.35, "relief": "", "emissive": color, "emissive_energy": energy}


# ------------------------------------------------------------------------------------------------------------------
# Geometry helpers (on top of the shared bsm helpers)
# ------------------------------------------------------------------------------------------------------------------

def _v(p: Sequence[float]) -> np.ndarray:
    return np.asarray(p, dtype=np.float64)


def _unit(p: Sequence[float]) -> np.ndarray:
    a = _v(p)
    return a / max(float(np.linalg.norm(a)), 1e-12)


def _spline(ctrl: Sequence[Sequence[float]], n: int, vals: Optional[Sequence[Sequence[float]]] = None
            ) -> Tuple[List[Tuple[float, ...]], List[Tuple[float, ...]]]:
    """Catmull-Rom through `ctrl` resampled to `n` points; `vals` (one tuple a control) interpolated linearly."""
    P = np.asarray(ctrl, dtype=np.float64)
    V = None if vals is None else np.asarray(vals, dtype=np.float64)
    k = len(P)
    pts: List[Tuple[float, ...]] = []
    out_v: List[Tuple[float, ...]] = []
    for i in range(n):
        t = i / float(n - 1) * (k - 1)
        s = min(int(t), k - 2)
        f = t - s
        p0, p1, p2, p3 = P[max(s - 1, 0)], P[s], P[s + 1], P[min(s + 2, k - 1)]
        f2, f3 = f * f, f * f * f
        q = 0.5 * (2.0 * p1 + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f2 + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f3)
        pts.append(tuple(float(c) for c in q))
        if V is not None:
            out_v.append(tuple(float(c) for c in V[s] * (1.0 - f) + V[s + 1] * f))
    return pts, out_v


def _tube(m: Mesh, ctrl: Sequence[Sequence[float]], radii: Sequence[Sequence[float]], slot: int, n: int = 12,
          n_seg: int = 10, cap: bool = True, **kw: Any) -> List[Tuple[float, ...]]:
    """A swept tube through a smoothed spine; radii (rn, rb) a control point."""
    pts, rr = _spline(ctrl, n, radii)
    bsm._add_swept_tube(m, pts, rr, mat_slot=slot, n_seg=n_seg, cap_ends=cap, **kw)
    return pts


def _ring3(m: Mesh, c: Sequence[float], ua: Sequence[float], va: Sequence[float], R: float, r: Any, slot: int,
           n_u: int = 24, n_v: int = 8, R2: Optional[float] = None, **kw: Any) -> None:
    """A torus of major radius R (R2 along va for an ellipse) in the plane (ua, va) about c; r a float or (rn, rb):
    rn lies along the first tangent's normal (ua at t=0), rb across the plane."""
    cc, a, b = _v(c), _unit(ua), _unit(va)
    Rb = R if R2 is None else R2
    pts = [tuple(cc + R * math.cos(t) * a + Rb * math.sin(t) * b) for t in np.linspace(0.0, TAU, n_u + 1)]
    rr = (r, r) if isinstance(r, (int, float)) else tuple(r)
    bsm._add_swept_tube(m, pts, [rr] * len(pts), mat_slot=slot, n_seg=n_v, cap_ends=False, **kw)


def _perp(t: Sequence[float]) -> Tuple[np.ndarray, np.ndarray]:
    tt = _unit(t)
    ref = np.array([1.0, 0.0, 0.0]) if abs(tt[0]) < 0.9 else np.array([0.0, 1.0, 0.0])
    u = _unit(np.cross(tt, ref))
    return u, _unit(np.cross(tt, u))


def _band(m: Mesh, c: Sequence[float], t: Sequence[float], R: float, r: float, slot: int, n_u: int = 16, n_v: int = 6) -> None:
    u, w = _perp(t)
    _ring3(m, c, u, w, R, r, slot, n_u=n_u, n_v=n_v)


def _rivet(m: Mesh, c: Sequence[float], axis: Sequence[float], r: float, h: float, slot: int, n: int = 6) -> None:
    cc, a = _v(c), _unit(axis)
    bsm._add_swept_tube(m, [tuple(cc - a * 0.0015), tuple(cc + a * h * 0.55), tuple(cc + a * h)],
                        [(r, r), (r * 0.82, r * 0.82), (r * 0.3, r * 0.3)], mat_slot=slot, n_seg=n)


def _grid(m: Mesh, pts: np.ndarray, slot: int, flip: bool = False) -> None:
    R, C = pts.shape[:2]
    uv = np.zeros((R, C, 2), dtype=np.float32)
    uv2 = np.zeros((R, C, 2), dtype=np.float32)
    for i in range(R):
        for j in range(C):
            uv[i, j] = (j / float(max(C - 1, 1)), i / float(max(R - 1, 1)))
            uv2[i, j] = (2.0 * j / float(max(C - 1, 1)) - 1.0, 2.0 * i / float(max(R - 1, 1)) - 1.0)
    m._append_grid(pts.astype(np.float32), uv, slot, flip=flip, uv2s=uv2)


def _patch(m: Mesh, c: Sequence[float], ua: Sequence[float], va: Sequence[float], ra: float, rb: float, slot: int,
           n: int = 14) -> None:
    """A flat elliptical sheet (paint, a stamp) as a fan."""
    cc, a, b = _v(c), _unit(ua), _unit(va)
    ring = [cc + a * ra * math.cos(t) + b * rb * math.sin(t) for t in np.linspace(0.0, TAU, n + 1)]
    _grid(m, np.array([[cc] * (n + 1), ring]), slot)


def _strip(m: Mesh, ctrl: Sequence[Sequence[float]], widths: Sequence[float], nrm: Sequence[float], slot: int,
           n: int = 8) -> None:
    """A flat painted stroke through `ctrl` on a surface of normal `nrm` (half widths a control)."""
    pts, ww = _spline(ctrl, n, [(w,) for w in widths])
    nn = _unit(nrm)
    rows = []
    for i, p in enumerate(pts):
        a = _v(pts[min(i + 1, n - 1)]) - _v(pts[max(i - 1, 0)])
        s = _unit(np.cross(nn, a))
        pp = _v(p)
        rows.append([pp + s * ww[i][0], pp, pp - s * ww[i][0]])
    _grid(m, np.array(rows), slot)


# Blade cross-sections: (w, x, tag) around the loop; w across the blade (+1 the edge side), x the flat (thickness);
# tag 'e' marks a honed bevel run from that point to the next, 'b' the body.
SEC_FULLER = [(1.0, 0.0, "e"), (0.62, 0.48, "b"), (0.34, 1.0, "b"), (0.15, 0.64, "b"), (0.0, 0.56, "b"),
              (-0.15, 0.64, "b"), (-0.34, 1.0, "b"), (-0.62, 0.48, "e"), (-1.0, 0.0, "e"), (-0.62, -0.48, "b"),
              (-0.34, -1.0, "b"), (-0.15, -0.64, "b"), (0.0, -0.56, "b"), (0.15, -0.64, "b"), (0.34, -1.0, "b"),
              (0.62, -0.48, "e")]
SEC_RIDGE = [(1.0, 0.0, "e"), (0.6, 0.42, "b"), (0.0, 1.0, "b"), (-0.6, 0.42, "e"), (-1.0, 0.0, "e"),
             (-0.6, -0.42, "b"), (0.0, -1.0, "b"), (0.6, -0.42, "e")]
SEC_SPINE = [(1.0, 0.0, "e"), (0.56, 0.52, "b"), (0.24, 1.0, "b"), (0.0, 0.68, "b"), (-0.32, 0.68, "b"),
             (-0.58, 1.0, "b"), (-1.0, 1.0, "b"), (-1.0, -1.0, "b"), (-0.58, -1.0, "b"), (-0.32, -0.68, "b"),
             (0.0, -0.68, "b"), (0.24, -1.0, "b"), (0.56, -0.52, "e")]


def _blade(m: Mesh, ctrl_yz: Sequence[Tuple[float, float]], half_w: Sequence[float], half_t: Sequence[float],
           body: int, edge: Optional[int], sec: Sequence[Tuple[float, float, str]] = SEC_FULLER, n: int = 24,
           x0: float = 0.0) -> List[Tuple[float, ...]]:
    """A blade swept along a centre line in the YZ plane; +w (the edge side) is the tangent turned +90 deg toward +Z
    for an upward blade. Honed bevels go to slot `edge` (or `body` if None)."""
    pts, wt = _spline([(x0, y, z) for (y, z) in ctrl_yz], n, list(zip(half_w, half_t)))
    K = len(sec)
    ring = np.zeros((n, K, 3), dtype=np.float64)
    for i in range(n):
        p = _v(pts[i])
        a = _v(pts[min(i + 1, n - 1)]) - _v(pts[max(i - 1, 0)])
        a[0] = 0.0
        a = _unit(a)
        w = np.array([0.0, -a[2], a[1]])
        hw, ht = wt[i]
        for k, (sw, sx, _) in enumerate(sec):
            ring[i, k] = p + w * (sw * hw) + np.array([sx * ht, 0.0, 0.0])
    tags = [s[2] for s in sec]
    if edge is None or len(set(tags)) == 1:
        idx = list(range(K)) + [0]
        _grid(m, ring[:, idx, :], body)
        return pts
    start = next(k for k in range(K) if tags[k] != tags[k - 1])
    order = [(start + s) % K for s in range(K + 1)]
    s0 = 0
    for s in range(1, K + 1):
        if s == K or tags[order[s]] != tags[order[s0]]:
            cols = [order[q] for q in range(s0, s + 1)]
            _grid(m, ring[:, cols, :], edge if tags[order[s0]] == "e" else body)
            s0 = s
    return pts


def _feather(m: Mesh, base: Sequence[float], a_ax: Sequence[float], w_ax: Sequence[float], length: float, width: float,
             vane: int, tip: int, quill: int, notches: int = 0, rows: int = 40, bend: float = 0.03,
             quill_len: float = 0.12) -> None:
    """A tail feather: quill from `base` along `a_ax`, vane across `w_ax` (leading side -w, trailing +w), cupped and
    bent toward a_ax x w_ax; `notches` V-notches cut into the trailing edge (a tally)."""
    b0, A, W = _v(base), _unit(a_ax), _unit(w_ax)
    N = _unit(np.cross(A, W))

    def rach(s: float) -> np.ndarray:
        return b0 + A * (s * length) + N * (bend * length * s * s)

    s_v0 = quill_len
    centers = [s_v0 + (1.0 - s_v0) * (k + 0.8) / (notches + 0.6) for k in range(notches)]

    def notch(s: float) -> float:
        d = 0.0
        for c in centers:
            d = max(d, max(0.0, 1.0 - abs(s - c) / 0.022))
        return 1.0 - 0.5 * d

    cols = [-1.0, -0.66, -0.33, 0.0, 0.33, 0.66, 1.0]
    split = 0.86
    for lo, hi, slot in ((s_v0, split, vane), (split, 1.0, tip)):
        nr = max(3, int(round(rows * (hi - lo) / (1.0 - s_v0))) + 1)
        grid = np.zeros((nr, len(cols), 3), dtype=np.float64)
        for i in range(nr):
            s = lo + (hi - lo) * i / float(nr - 1)
            env = min(1.0, (s - s_v0) / 0.10 + 0.08) ** 0.6
            if s > 0.80:
                env *= math.sqrt(max(0.0, 1.0 - ((s - 0.80) / 0.20) ** 2))
            for j, c in enumerate(cols):
                off = c * width * (0.40 if c < 0 else 0.60 * notch(s)) * env
                grid[i, j] = rach(min(1.0, s + abs(off) * 0.30 / length)) + W * off + N * (0.12 * width * c * c * env)
        _grid(m, grid, slot)
    spine = [tuple(rach(s)) for s in np.linspace(-0.02, 1.0, 14)]
    rr = [(0.0032 * (1.0 - 0.8 * s), 0.0032 * (1.0 - 0.8 * s)) for s in np.linspace(0.0, 1.0, 14)]
    bsm._add_swept_tube(m, spine, rr, mat_slot=quill, n_seg=6)


def _paint_hand(m: Mesh, c: Sequence[float], up: Sequence[float], nrm: Sequence[float], s: float, slot: int,
                lift: float = 0.0008) -> None:
    """An open hand (palm and five fingers) painted on a surface: `up` the finger direction, `s` the hand's height."""
    U, Nn = _unit(up), _unit(nrm)
    X = _unit(np.cross(U, Nn))
    o = _v(c) + Nn * lift
    _patch(m, o, X, U, 0.30 * s, 0.30 * s, slot)
    for k, (dx, ln, ang) in enumerate([(-0.24, 0.46, -0.10), (-0.08, 0.54, -0.03), (0.08, 0.56, 0.03), (0.23, 0.48, 0.10)]):
        d = _unit(U + X * ang)
        b = o + X * (dx * s) + U * (0.18 * s)
        _strip(m, [tuple(b), tuple(b + d * (ln * s * 0.5)), tuple(b + d * (ln * s))], [0.075 * s, 0.072 * s, 0.05 * s], Nn, slot, n=5)
    tb = o - X * (0.22 * s) - U * (0.05 * s)
    td = _unit(-X * 0.85 + U * 0.55)
    _strip(m, [tuple(tb), tuple(tb + td * 0.2 * s), tuple(tb + td * 0.38 * s)], [0.085 * s, 0.075 * s, 0.05 * s], Nn, slot, n=5)


def _disc_slice(m: Mesh, r: float, z0: float, z1: float, y0: float, y1: float, top: int, side: int, dome: float = 0.003,
                nz: int = 5, nx: int = 6) -> None:
    """A slice z0..z1 of a round flat cake of radius r (a closed prism with a domed top)."""
    def xh(z: float) -> float:
        return math.sqrt(max(r * r - z * z, 1e-7))

    def ytop(x: float, z: float) -> float:
        return y1 + dome * max(0.0, 1.0 - (x * x + z * z) / (r * r))

    for flip, yf in ((False, ytop), (True, lambda x, z: y0)):
        g = np.zeros((nz + 1, nx + 1, 3))
        for i in range(nz + 1):
            z = z0 + (z1 - z0) * i / nz
            for j in range(nx + 1):
                x = -xh(z) + 2.0 * xh(z) * j / nx
                g[i, j] = (x, yf(x, z), z)
        _grid(m, g, top if not flip else side, flip=flip)
    loop: List[Tuple[float, float]] = []
    loop += [(-xh(z0 + (z1 - z0) * i / nz), z0 + (z1 - z0) * i / nz) for i in range(nz + 1)]
    loop += [(-xh(z1) + 2.0 * xh(z1) * j / nx, z1) for j in range(1, nx + 1)]
    loop += [(xh(z1 - (z1 - z0) * i / nz), z1 - (z1 - z0) * i / nz) for i in range(1, nz + 1)]
    loop += [(xh(z0) - 2.0 * xh(z0) * j / nx, z0) for j in range(1, nx + 1)]
    g = np.array([[(x, y0, z) for (x, z) in loop], [(x, ytop(x, z), z) for (x, z) in loop]])
    _grid(m, g, side)


def _superbox_y(m: Mesh, c: Sequence[float], a: float, b: float, half_len: float, slot: int, p: float = 4.0,
                n_seg: int = 28, rows: int = 14, bulge: float = 0.0) -> Callable[[float, float], np.ndarray]:
    """A rounded-box bale along Y (superellipse section a in X, b in Z, ends rounded); returns its surface point fn."""
    cc = _v(c)

    def surf(yf: float, ang: float) -> np.ndarray:
        q = 6.0
        sc = (max(0.0, 1.0 - abs(yf) ** q)) ** (1.0 / q)
        ca, sa = math.cos(ang), math.sin(ang)
        rr = (abs(ca) ** p + abs(sa) ** p) ** (-1.0 / p)
        bl = 1.0 + bulge * (1.0 - yf * yf)
        return cc + np.array([a * rr * ca * sc * bl, yf * half_len, b * rr * sa * sc * bl])

    g = np.zeros((rows + 1, n_seg + 1, 3))
    for i in range(rows + 1):
        yf = -1.0 + 2.0 * i / rows
        yf = math.copysign(abs(yf) ** 0.7, yf)
        for j in range(n_seg + 1):
            g[i, j] = surf(yf, TAU * j / n_seg)
    _grid(m, g, slot)
    return surf


def _tube_x(m: Mesh, pts: Sequence[Sequence[float]], rr: Sequence[Tuple[float, float]], slot: int, n_seg: int = 10,
            flute: float = 0.0, freq: int = 7) -> None:
    """A tube running along X whose section is an ellipse (ry up, rz across): a flattened strip lying flat."""
    R = len(pts)
    g = np.zeros((R + 2, n_seg + 1, 3))
    for i in range(R + 2):
        k = min(max(i - 1, 0), R - 1)
        x, y, z = pts[k]
        ry, rz = rr[k]
        if i in (0, R + 1):
            ry, rz = ry * 0.05, rz * 0.05
            x += (-0.0015 if i == 0 else 0.0015)
        for j in range(n_seg + 1):
            a = TAU * j / n_seg
            fl = 1.0 + flute * math.cos(freq * a + 2.3 * i)
            g[i, j] = (x, y + ry * math.sin(a) * fl, z + rz * math.cos(a) * fl)
    _grid(m, g, slot)


def _cord_path(m: Mesh, pts: Sequence[Sequence[float]], r: float, slot: int, n: int = 10, n_seg: int = 6, cap: bool = True) -> None:
    _tube(m, pts, [(r, r)] * len(pts), slot, n=n, n_seg=n_seg, cap=cap)


def _helix_y(m: Mesh, y0: float, y1: float, rad: Any, turns: float, r_cord: float, slot: int, n: int = 40,
             n_seg: int = 6, phase: float = 0.0, center: Callable[[float], Tuple[float, float]] = lambda y: (0.0, 0.0),
             hand: float = 1.0) -> None:
    """A cord wound round the Y axis; `rad` a float or a function of y."""
    pts = []
    for i in range(n):
        t = i / float(n - 1)
        y = y0 + (y1 - y0) * t
        rr = rad(y) if callable(rad) else rad
        cx, cz = center(y)
        ang = phase + hand * TAU * turns * t
        pts.append((cx + math.cos(ang) * rr, y, cz + math.sin(ang) * rr))
    bsm._add_swept_tube(m, pts, [(r_cord, r_cord)] * n, mat_slot=slot, n_seg=n_seg, flute_amp=0.12, flute_freq=3, twist_rad=14.0)


def _caltrop(m: Mesh, c: Sequence[float], size: float, slot: int, rot: Tuple[float, float] = (0.0, 0.0)) -> None:
    cc = _v(c)
    ca, sa, cb, sb = math.cos(rot[0]), math.sin(rot[0]), math.cos(rot[1]), math.sin(rot[1])
    for d in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)):
        x, y, z = _unit(d)
        y, z = y * ca - z * sa, y * sa + z * ca
        x, y = x * cb - y * sb, x * sb + y * cb
        tip = cc + np.array([x, y, z]) * size
        bsm._add_swept_tube(m, [tuple(cc), tuple(cc + (tip - cc) * 0.5), tuple(tip)],
                            [(size * 0.17, size * 0.17), (size * 0.10, size * 0.10), (size * 0.015, size * 0.015)],
                            mat_slot=slot, n_seg=6)


def _export(pid: str, m: Mesh, mats: Sequence[Dict[str, Any]], meta: Dict[str, Any], **kw: Any) -> Dict[str, Any]:
    return bsm._export_prop_glb(pid, m, mats, meta, **kw)


# ------------------------------------------------------------------------------------------------------------------
# BF-04 the Red-Chalk Reivers
# ------------------------------------------------------------------------------------------------------------------

RADDLE = "#a8321e"


def build_bdt_rv_skein_cutter_sickle_hero() -> Dict[str, Any]:
    """Skein-Cutter's sickle: fullered hammered blade with a honed inner edge, leather-wound grip under raddle bindings,
    riveted bronze ferrule, a turned bronze disc for a pommel and a red silk skein-tuft swinging from the ferrule."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.150, 0.010), (-0.146, 0.019), (-0.120, 0.0172), (-0.060, 0.0178), (0.000, 0.0182),
                         (0.060, 0.0172), (0.098, 0.0166), (0.104, 0.019)], n_seg=16, mat_slot=0)
    _helix_y(m, -0.100, 0.072, 0.0188, 6.5, 0.0031, 3, n=44)
    for y0, y1 in ((-0.124, -0.104), (0.074, 0.094)):
        bsm._add_lathe_y(m, [(y0, 0.0185), (y0 + 0.002, 0.0212), (y1 - 0.002, 0.0212), (y1, 0.0185)], n_seg=16,
                         mat_slot=4, flute_amp=0.08, flute_freq=7)
    # turned bronze disc pommel (the clan disc, its face down) and the riveted ferrule
    bsm._add_lathe_y(m, [(-0.146, 0.012), (-0.150, 0.027), (-0.157, 0.031), (-0.166, 0.030), (-0.172, 0.024),
                         (-0.176, 0.010), (-0.177, 0.002)], n_seg=24, mat_slot=5)
    _ring3(m, (0.0, -0.162, 0.0), (1, 0, 0), (0, 0, 1), 0.031, 0.0022, 5, n_u=24, n_v=6)
    bsm._add_lathe_y(m, [(0.098, 0.019), (0.104, 0.0225), (0.126, 0.0215), (0.134, 0.017), (0.140, 0.010)], n_seg=18, mat_slot=5)
    for sx in (-1.0, 1.0):
        _rivet(m, (sx * 0.021, 0.116, 0.0), (sx, 0, 0), 0.0042, 0.003, 5)
    # the sickle: spine sweeps back then hooks forward, the honed edge on the inner (concave) side
    _blade(m, [(0.130, 0.000), (0.210, -0.046), (0.320, -0.062), (0.425, -0.018), (0.468, 0.076), (0.428, 0.150)],
           [0.011, 0.0165, 0.0175, 0.016, 0.012, 0.0015], [0.0044, 0.0041, 0.0038, 0.0034, 0.0028, 0.0010],
           body=1, edge=2, sec=SEC_SPINE, n=30)
    # the skein-tuft: a red silk hank on a cord from the ferrule (Verlet)
    t1 = Mesh()
    bsm._add_swept_tube(t1, [(0, 0, 0.0), (0, 0, 0.03), (0, 0, 0.055)], [(0.0022, 0.0022)] * 3, mat_slot=6, n_seg=6)
    t2 = Mesh()
    bsm._add_lathe_z(t2, [(0.000, 0.003), (0.006, 0.006), (0.014, 0.0045), (0.030, 0.008), (0.060, 0.012), (0.075, 0.004)],
                     n_seg=14, mat_slot=6, flute_amp=0.22, flute_freq=9)
    _ring3(t2, (0, 0, 0.012), (1, 0, 0), (0, 1, 0), 0.0062, 0.0018, 4, n_u=12, n_v=5)
    return _export("bdt_rv_skein_cutter_sickle_hero", m, [
        _mat("#54321c", "wood.carved.reddish", 0.0, 0.54),
        _metal("#5d646b", "metal.steel.hammered", 0.36, 0.88),
        _metal("#c9d0d6", "metal.steel.brushed", 0.18, 0.94),
        _mat("#46301e", "leather.buckskin", 0.0, 0.58),
        _mat(RADDLE, "plaster.limewash.red", 0.0, 0.92),
        _metal("#b8843c", "metal.bronze.cast", 0.30, 0.90),
        _mat("#9c1f1a", "cloth.silk", 0.02, 0.34),
    ], _meta("BF-04 Skein-Cutter's Fullered Skein-Cutter Sickle with Raddle Bindings", "R", "axe", "fist", ARMS, "BF-04",
             hero="Skein-Cutter", blade=[0.13, 0.47]),
        tassel_spec=((0.0, 0.100, 0.022), 0.055, 0.075, t1, t2))


def build_bdt_rv_free_clan_broadsword() -> Dict[str, Any]:
    """Free-Clan basket-hilted broadsword: fullered double-edged blade, a blackened-iron basket of five bars and two
    ribs, the turned clan disc set face-down on the basket's front, a bronze pommel, a wire-bound shagreen grip."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.098, 0.013), (-0.092, 0.0162), (-0.040, 0.0176), (0.010, 0.0178), (0.050, 0.0164),
                         (0.066, 0.0150)], n_seg=16, mat_slot=0)
    _helix_y(m, -0.090, 0.050, 0.0178, 14.0, 0.0014, 1, n=70, n_seg=4)
    bsm._add_lathe_y(m, [(0.050, 0.0170), (0.052, 0.0186), (0.066, 0.0186), (0.068, 0.0168)], n_seg=16, mat_slot=6)
    bsm._add_lathe_y(m, [(-0.096, 0.012), (-0.102, 0.020), (-0.116, 0.0265), (-0.132, 0.0255), (-0.144, 0.017),
                         (-0.150, 0.008), (-0.152, 0.0065), (-0.158, 0.0045), (-0.161, 0.001)], n_seg=22, mat_slot=5,
                     flute_amp=0.05, flute_freq=8)
    # guard plate (oval, set toward the knuckles) and the basket
    bsm._add_lathe_y(m, [(0.068, 0.014), (0.069, 0.050), (0.075, 0.056), (0.083, 0.051), (0.086, 0.020)], n_seg=28,
                     mat_slot=2, offset=(0.0, 0.0, 0.010), scale_xz=(0.80, 1.22))
    for th in (-75.0, -40.0, 0.0, 40.0, 75.0):
        a = math.radians(th)
        d = (math.sin(a), 0.0, math.cos(a))
        ctrl = []
        for r, y in ((0.050, 0.074), (0.068, 0.040), (0.074, -0.010), (0.068, -0.055), (0.046, -0.088), (0.016, -0.100)):
            ctrl.append((d[0] * r, y, d[2] * r + 0.008))
        _tube(m, ctrl, [(0.0042, 0.0042)] * len(ctrl), 2, n=12, n_seg=6)
    for y, r in ((0.040, 0.068), (-0.040, 0.071)):
        ctrl = [(math.sin(math.radians(t)) * r, y, math.cos(math.radians(t)) * r + 0.008) for t in range(-75, 76, 25)]
        _tube(m, ctrl, [(0.0034, 0.0034)] * len(ctrl), 2, n=16, n_seg=6)
    # the clan disc, turned face-down (an inverted chevron), riveted on the basket's front
    bsm._add_lathe_z(m, [(0.0745, 0.003), (0.0755, 0.019), (0.0800, 0.0215), (0.0840, 0.016), (0.0850, 0.003)],
                     n_seg=22, mat_slot=5, offset=(0.0, 0.0, 0.0))
    _tube(m, [(-0.011, 0.007, 0.0855), (0.0, -0.007, 0.0858), (0.011, 0.007, 0.0855)], [(0.0024, 0.0012)] * 3, 6, n=7, n_seg=6)
    # rear quillon, down-turned, ball end
    _tube(m, [(0.0, 0.080, -0.008), (0.0, 0.080, -0.040), (0.0, 0.066, -0.060), (0.0, 0.052, -0.064)],
          [(0.0055, 0.0055), (0.0048, 0.0048), (0.0040, 0.0040), (0.0045, 0.0045)], 2, n=10, n_seg=8)
    bsm._add_lathe_z(m, [(-0.070, 0.001), (-0.066, 0.0065), (-0.060, 0.0065), (-0.057, 0.001)], n_seg=10, mat_slot=2,
                     offset=(0.0, 0.050, 0.0))
    # blade: fullered, double-edged, a ricasso at the hilt
    _blade(m, [(0.084, 0.0), (0.30, 0.0), (0.60, 0.0), (0.82, 0.0), (0.905, 0.0)],
           [0.0225, 0.0212, 0.0190, 0.0140, 0.0012], [0.0045, 0.0039, 0.0034, 0.0029, 0.0010], body=3, edge=4, n=26)
    return _export("bdt_rv_free_clan_broadsword", m, [
        _mat("#2c2018", "leather.shagreen.rayskin", 0.0, 0.52),
        _metal("#c8963c", "metal.brass.burnished", 0.24, 0.92),
        _metal("#3e4248", "metal.iron.pitted", 0.44, 0.84),
        _metal("#7a8288", "metal.steel.hammered", 0.32, 0.90),
        _metal("#d0d6dc", "metal.steel.brushed", 0.16, 0.94),
        _metal("#b8843c", "metal.bronze.cast", 0.30, 0.90),
        _mat(RADDLE, "plaster.limewash.red", 0.0, 0.92),
    ], _meta("BF-04 Red-Chalk Reivers Free-Clan Basket-Hilted Broadsword", "R", "sword", "fist", ARMS, "BF-04",
             blade=[0.084, 0.905]))


def build_bdt_rv_red_chalk_skein() -> Dict[str, Any]:
    """Token: a twisted hank of raw silk, its fold looped, banded three times with red chalk (raddle)."""
    m = Mesh()
    n = 44
    for k in range(2):
        pts = [(math.cos(TAU * 3.0 * t + k * math.pi) * 0.0105, -0.105 + 0.25 * t, math.sin(TAU * 3.0 * t + k * math.pi) * 0.0105)
               for t in np.linspace(0.0, 1.0, n)]
        bsm._add_swept_tube(m, pts, [(0.0098, 0.0098)] * n, mat_slot=0, n_seg=10, flute_amp=0.16, flute_freq=11, twist_rad=26.0)
    _ring3(m, (0.0, 0.168, 0.0), (0, 1, 0), (1, 0, 0), 0.020, 0.0085, 0, n_u=22, n_v=10, flute_amp=0.14, flute_freq=9, twist_rad=18.0)
    _ring3(m, (0.0, -0.122, 0.0), (0, 1, 0), (0, 0, 1), 0.014, 0.0090, 0, n_u=18, n_v=10, flute_amp=0.14, flute_freq=9, twist_rad=18.0)
    for y in (-0.055, 0.018, 0.092):
        bsm._add_lathe_y(m, [(y - 0.010, 0.0195), (y - 0.008, 0.0222), (y + 0.008, 0.0225), (y + 0.010, 0.0196)],
                         n_seg=18, mat_slot=1, flute_amp=0.10, flute_freq=7)
    _ring3(m, (0.0, 0.140, 0.0), (1, 0, 0), (0, 0, 1), 0.0205, 0.0022, 2, n_u=18, n_v=5)
    _cord_path(m, [(0.020, 0.140, 0.0), (0.030, 0.120, 0.006), (0.028, 0.098, 0.010)], 0.0018, 2, n=6)
    return _export("bdt_rv_red_chalk_skein", m, [
        _mat("#e2cfa0", "cloth.silk.slub", 0.02, 0.36),
        _mat("#a3301c", "plaster.limewash.red", 0.0, 0.95),
        _mat("#6a5034", "fibre.rope.twist", 0.0, 0.72),
    ], _meta("BF-04 Red-Chalk Reivers Raddle-Banded Silk Skein", "L", "tool", "fist", TOKENS, "BF-04"))


def build_bdt_rv_tolled_bale() -> Dict[str, Any]:
    """Loot: a corded burlap bale hung from a rope bail with a wooden grip, the red chalk stripe that says "paid"
    across it and three tally strokes of the toll."""
    m = Mesh()
    a, b, L, cz = 0.085, 0.098, 0.150, 0.180
    surf = _superbox_y(m, (0.0, 0.0, cz), a, b, L, 0, bulge=0.06)
    for yf in (-0.70, 0.70):
        pts = [tuple(_v(surf(yf, t)) + (_v(surf(yf, t)) - np.array([0, yf * L, cz])) * 0.035) for t in np.linspace(0, TAU, 33)]
        bsm._add_swept_tube(m, pts, [(0.0045, 0.0045)] * 33, mat_slot=1, n_seg=6, cap_ends=False, flute_amp=0.12, flute_freq=3, twist_rad=40.0)
    yfs = np.linspace(-1.0, 1.0, 19)
    loop = [tuple(_v(surf(yf, -math.pi / 2)) + np.array([0.0, 0.0, -0.0045])) for yf in yfs]
    loop += [tuple(_v(surf(yf, math.pi / 2)) + np.array([0.0, 0.0, 0.0045])) for yf in yfs[::-1][1:]]
    loop[0] = loop[0][:1] + (loop[0][1] - 0.004,) + loop[0][2:]
    loop[18] = loop[18][:1] + (loop[18][1] + 0.004,) + loop[18][2:]
    loop[-1] = loop[0]
    bsm._add_swept_tube(m, loop, [(0.0042, 0.0042)] * len(loop), mat_slot=1, n_seg=6, cap_ends=False, flute_amp=0.12, flute_freq=3, twist_rad=40.0)
    # the paid stripe: raddle round the bale
    stripe = [tuple(_v(surf(-0.12, t)) + (_v(surf(-0.12, t)) - np.array([0, -0.12 * L, cz])) * 0.03) for t in np.linspace(0, TAU, 41)]
    bsm._add_swept_tube(m, stripe, [(0.0016, 0.024)] * 41, mat_slot=2, n_seg=6, cap_ends=False, flute_amp=0.05, flute_freq=5)
    for k, yy in enumerate((0.040, 0.058, 0.076)):
        x = a * 1.06 + 0.0015
        _strip(m, [(x, yy, cz - 0.045), (x, yy + 0.002, cz), (x, yy - 0.001, cz + 0.045)], [0.0035, 0.004, 0.003], (1, 0, 0), 2, n=5)
    # the bail: rope from the end cords up to a wooden grip at the palm
    for s in (-1.0, 1.0):
        _cord_path(m, [(0.0, s * 0.105, cz - b * 0.98), (0.0, s * 0.090, 0.045), (0.0, s * 0.062, 0.006), (0.0, s * 0.040, -0.002)],
                   0.0042, 1, n=10)
    bsm._add_lathe_y(m, [(-0.058, 0.010), (-0.052, 0.0145), (0.0, 0.0155), (0.052, 0.0145), (0.058, 0.010)], n_seg=14, mat_slot=3)
    _cord_path(m, [(0.0, -0.050, 0.0), (0.0, 0.0, 0.0162), (0.0, 0.050, 0.0)], 0.0035, 1, n=8)
    return _export("bdt_rv_tolled_bale", m, [
        _mat("#8c7452", "cloth.weave.burlap", 0.0, 0.86),
        _mat("#6e5636", "fibre.rope.twist", 0.0, 0.74),
        _mat(RADDLE, "plaster.limewash.red", 0.0, 0.94),
        _mat("#6a4a2c", "wood.timber", 0.0, 0.58),
    ], _meta("BF-04 Red-Chalk Reivers Tolled Silk Bale with the Paid Stripe", "L", "tool", "fist", LOOT, "BF-04",
             hang=[0, 0, 1], hang_clear=[0.17, 0.07, 0.29]))


# ------------------------------------------------------------------------------------------------------------------
# BF-05 the Salt-Thirsters
# ------------------------------------------------------------------------------------------------------------------

def _qirba_body(m: Mesh, slot: int, scale: float = 1.0, z0: float = 0.0, flute: float = 0.02) -> List[Tuple[float, float]]:
    prof = [(0.075, 0.012), (0.100, 0.050), (0.150, 0.085), (0.240, 0.098), (0.330, 0.086), (0.390, 0.052), (0.415, 0.012)]
    prof = [(z0 + z * scale, r * scale) for z, r in prof]
    bsm._add_lathe_z(m, prof, n_seg=28, mat_slot=slot, scale_xy=(0.70, 1.10), flute_amp=flute, flute_freq=5)
    return prof


def build_bdt_sth_culvert_cleaver_hero() -> Dict[str, Any]:
    """Dry-Tongue's cleaver: the culvert-steel two-edge cleaver raised: honed fullered blade, a corrugated riveted lap
    plate on both faces, a double knuckle-bow with brass bands, a heavier flange-ring pommel and, swinging from it, a
    split goatskin charm (his cracked waterskin) on a thong."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.138, 0.014), (-0.132, 0.0165), (-0.090, 0.0172), (-0.040, 0.0178), (0.010, 0.0176),
                         (0.050, 0.0168), (0.066, 0.0185)], n_seg=16, mat_slot=3, scale_xz=(0.95, 1.30))
    _helix_y(m, -0.126, 0.050, lambda y: 0.0185, 7.0, 0.0034, 3, n=44, n_seg=6)
    for y0 in (-0.140, 0.048):
        bsm._add_lathe_y(m, [(y0, 0.0185), (y0 + 0.002, 0.0205), (y0 + 0.013, 0.0205), (y0 + 0.015, 0.0185)], n_seg=16,
                         mat_slot=4, scale_xz=(0.95, 1.30))
    _ring3(m, (0.0, -0.160, 0.0), (0, 1, 0), (0, 0, 1), 0.021, (0.0078, 0.0085), 2, n_u=24, n_v=10)
    m.add_box((0.0, -0.140, 0.0), (0.017, 0.008, 0.024), mat_slot=2, bevel=0.003)
    # crossguard of culvert rib, flanged, and a double knuckle-bow to +Z
    _tube(m, [(0.0, 0.066, -0.060), (0.0, 0.074, -0.020), (0.0, 0.075, 0.030), (0.0, 0.072, 0.064)],
          [(0.013, 0.010), (0.020, 0.013), (0.019, 0.013), (0.014, 0.011)], 2, n=12, n_seg=10, flute_amp=0.08, flute_freq=6)
    for dx in (-0.010, 0.010):
        _tube(m, [(dx, 0.070, 0.064), (dx, 0.030, 0.074), (dx, -0.040, 0.070), (dx, -0.100, 0.046), (dx * 0.6, -0.138, 0.020)],
              [(0.0055, 0.0055)] * 5, 2, n=14, n_seg=7)
    for y in (0.010, -0.060):
        _tube(m, [(-0.010, y, 0.072), (0.0, y + 0.002, 0.075), (0.010, y, 0.072)], [(0.0035, 0.0035)] * 3, 4, n=5, n_seg=6)
    for sx in (-1.0, 1.0):
        for z in (-0.040, 0.040):
            _rivet(m, (sx * 0.0118, 0.074, z), (sx, 0, 0), 0.0045, 0.003, 4)
    # the cleaver: primary belly to +Z, back edge sharpened
    ys = [0.080, 0.150, 0.260, 0.370, 0.480, 0.565, 0.620, 0.655]
    zc = [0.006, 0.010, 0.016, 0.022, 0.028, 0.030, 0.022, 0.010]
    hw = [0.034, 0.040, 0.047, 0.054, 0.060, 0.062, 0.046, 0.008]
    ht = [0.0085, 0.0090, 0.0090, 0.0088, 0.0082, 0.0074, 0.0056, 0.0020]
    _blade(m, list(zip(ys, zc)), hw, ht, body=0, edge=1, sec=SEC_FULLER, n=30)
    # corrugated culvert lap plate along the back, both faces, seven rivets a face
    m.add_box((0.0, 0.265, -0.014), (0.0108, 0.150, 0.016), mat_slot=2, bevel=0.003)
    for k in range(9):
        m.add_box((0.0, 0.135 + k * 0.032, -0.014), (0.0124, 0.0038, 0.0165), mat_slot=2, bevel=0.0015)
    for sx in (-1.0, 1.0):
        for k in range(7):
            _rivet(m, (sx * 0.0115, 0.150 + k * 0.040, -0.016), (sx, 0, 0), 0.0055, 0.0042, 2)
    m.add_box((0.0, 0.525, -0.040), (0.0098, 0.024, 0.012), mat_slot=2, bevel=0.003)
    for sx in (-1.0, 1.0):
        _rivet(m, (sx * 0.0100, 0.525, -0.040), (sx, 0, 0), 0.0050, 0.0035, 4)
    # the split goatskin charm on a thong (Verlet)
    t1 = Mesh()
    bsm._add_swept_tube(t1, [(0, 0, 0.0), (0, 0.002, 0.025), (0, 0, 0.048)], [(0.0022, 0.0022)] * 3, mat_slot=6, n_seg=6)
    t2 = Mesh()
    bsm._add_lathe_z(t2, [(0.000, 0.004), (0.008, 0.012), (0.024, 0.020), (0.044, 0.018), (0.058, 0.010), (0.064, 0.003)],
                     n_seg=14, mat_slot=5, scale_xy=(0.70, 1.10), flute_amp=0.06, flute_freq=5)
    _tube(t2, [(0.0136, -0.004, 0.016), (0.0146, 0.003, 0.030), (0.0136, -0.002, 0.046)], [(0.0010, 0.0026)] * 3, 6, n=6, n_seg=5)
    return _export("bdt_sth_culvert_cleaver_hero", m, [
        _metal("#5a6168", "metal.steel.hammered", 0.42, 0.88),
        _metal("#cfd6de", "metal.steel.brushed", 0.20, 0.95),
        _mat("#7d3d25", "metal.rust.plate", 0.80, 0.46, relief="", pattern="bandits/shipbreaker-riveted-patchwork", pat_mix=0.42),
        _mat("#6e462b", "leather.buckskin", 0.0, 0.52),
        _metal("#cfa03c", "metal.brass.burnished", 0.26, 0.92),
        _mat("#8b6b47", "hide.leather009", 0.0, 0.80),
        _mat("#2a1a10", "leather.buckskin", 0.0, 0.86),
    ], _meta("BF-05 Dry-Tongue's Riveted Culvert-Steel Cleaver with the Split-Skin Charm", "R", "sword", "fist", ARMS,
             "BF-05", hero="Dry-Tongue", blade=[0.08, 0.66]),
        tassel_spec=((0.0, -0.182, 0.0), 0.048, 0.064, t1, t2))


def build_bdt_sth_cracked_waterskin() -> Dict[str, Any]:
    """Dry-Tongue's mark: a goatskin qirba gone dry, split along one flank and crudely stitched across the crack with
    sinew, the leg stumps tied off, a wooden plug in the neck, hung from a hide strap."""
    m = Mesh()
    prof = _qirba_body(m, 0)
    pz = [p[0] for p in prof]
    pr = [p[1] for p in prof]

    def surf_x(y: float, z: float) -> float:
        r = float(np.interp(z, pz, pr))
        return 0.70 * math.sqrt(max(r * r - (y / 1.10) ** 2, 0.0))

    crack = [(0.020, 0.160), (-0.006, 0.185), (0.016, 0.210), (-0.010, 0.236), (0.014, 0.262), (-0.004, 0.288),
             (0.012, 0.314), (0.000, 0.338)]
    cpts = [(surf_x(y, z) + 0.0022, y, z) for y, z in crack]
    _tube(m, cpts, [(0.0012, 0.0042)] * len(cpts), 1, n=30, n_seg=6)
    for off in (-0.0062, 0.0062):
        lip = [(surf_x(y + off, z) + 0.0024, y + off, z) for y, z in crack]
        _tube(m, lip, [(0.0016, 0.0016)] * len(lip), 0, n=26, n_seg=5)
    for k in range(7):
        y0, z0 = crack[k]
        y1, z1 = crack[k + 1]
        ym, zm = 0.5 * (y0 + y1), 0.5 * (z0 + z1)
        a = (ym - 0.014, zm - 0.004)
        b = (ym + 0.014, zm + 0.004)
        _tube(m, [(surf_x(*a) - 0.001, a[0], a[1]), (surf_x(ym, zm) + 0.0055, ym, zm), (surf_x(*b) - 0.001, b[0], b[1])],
              [(0.0018, 0.0018)] * 3, 2, n=6, n_seg=5)
    # tied-off leg stumps
    for sy in (-1.0, 1.0):
        for z, dz in ((0.125, -0.028), (0.365, 0.030)):
            base = (0.0, sy * 0.058, z)
            tip = (0.0, sy * 0.124, z + dz)
            _tube(m, [base, (0.0, sy * 0.096, z + dz * 0.4), tip], [(0.0150, 0.0150), (0.0125, 0.0125), (0.0085, 0.0085)], 0, n=7, n_seg=10)
            _band(m, (0.0, sy * 0.114, z + dz * 0.75), (0.0, sy * 0.042, dz), 0.0095, 0.0018, 2, n_u=12, n_v=5)
    # neck, plug and tie
    bsm._add_lathe_z(m, [(0.040, 0.012), (0.050, 0.020), (0.068, 0.019), (0.078, 0.014)], n_seg=16, mat_slot=0, scale_xy=(0.9, 1.1))
    bsm._add_lathe_z(m, [(0.026, 0.006), (0.030, 0.012), (0.046, 0.0125), (0.052, 0.009)], n_seg=14, mat_slot=3)
    _ring3(m, (0.0, 0.0, 0.058), (1, 0, 0), (0, 1, 0), 0.0185, 0.0024, 2, n_u=16, n_v=5)
    # the strap: a hide handle at the palm tied to the forelegs
    bsm._add_lathe_y(m, [(-0.060, 0.008), (-0.050, 0.0105), (0.050, 0.0105), (0.060, 0.008)], n_seg=12, mat_slot=4, scale_xz=(0.8, 1.2))
    for sy in (-1.0, 1.0):
        _cord_path(m, [(0.0, sy * 0.055, 0.0), (0.0, sy * 0.088, 0.030), (0.0, sy * 0.112, 0.080), (0.0, sy * 0.116, 0.100)], 0.0040, 4, n=10)
    return _export("bdt_sth_cracked_waterskin", m, [
        _mat("#8b6b47", "hide.leather009", 0.0, 0.84),
        _mat("#22140a", None, 0.0, 0.92),
        _mat("#c8b48a", "fibre.rope.twist", 0.0, 0.70),
        _mat("#6c4a2c", "wood.carved", 0.0, 0.56),
        _mat("#4a301c", "leather.buckskin", 0.0, 0.60),
    ], _meta("BF-05 Dry-Tongue's Split and Sinew-Stitched Dry Goatskin Qirba", "L", "tool", "fist", TOKENS, "BF-05",
             hero="Dry-Tongue", hang=[0, 0, 1], hang_clear=[0.13, 0.10, 0.42]))


# ------------------------------------------------------------------------------------------------------------------
# BF-06 the Glass-Eaters
# ------------------------------------------------------------------------------------------------------------------

def build_bdt_ge_naphtha_fire_pot_hero() -> Dict[str, Any]:
    """Cracked Davo's fire-pot: a larger fluted glazed pot in a riveted bar-iron cage, smoked retort-glass shards set
    in its shoulder, lugs, a corded neck, a sulfur-sealed tarred plug and a coiled slowmatch glowing at its end."""
    m = Mesh()
    px = 0.022
    prof = [(-0.095, 0.006), (-0.090, 0.042), (-0.062, 0.075), (-0.010, 0.085), (0.035, 0.079), (0.066, 0.050),
            (0.080, 0.036), (0.092, 0.041), (0.100, 0.035)]
    bsm._add_lathe_y(m, prof, n_seg=32, mat_slot=0, offset=(px, 0.0, 0.0), flute_amp=0.045, flute_freq=12)
    py, pr = [p[0] for p in prof], [p[1] for p in prof]

    def rad(y: float) -> float:
        return float(np.interp(y, py, pr))

    for y in (-0.050, 0.040):
        _ring3(m, (px, y, 0.0), (1, 0, 0), (0, 0, 1), rad(y) + 0.003, (0.0032, 0.0055), 1, n_u=32, n_v=6)
    for k in range(4):
        a = math.radians(45.0 + 90.0 * k)
        ca, sa = math.cos(a), math.sin(a)
        ctrl = [(px + ca * (rad(y) + 0.0035), y, sa * (rad(y) + 0.0035)) for y in np.linspace(-0.086, 0.064, 9)]
        _tube(m, ctrl, [(0.0034, 0.0034)] * 9, 1, n=14, n_seg=6)
        for y in (-0.050, 0.040):
            _rivet(m, (px + ca * (rad(y) + 0.006), y, sa * (rad(y) + 0.006)), (ca, 0, sa), 0.0045, 0.003, 1)
    # smoked retort-glass shards set in the shoulder
    for k in range(11):
        a = math.radians(12.0 + k * 32.7)
        y = 0.050 + 0.010 * math.sin(k * 2.1)
        r = rad(y) + 0.0012
        a1 = a + 0.13 + 0.04 * math.cos(k)
        p0 = (px + math.cos(a) * r, y, math.sin(a) * r)
        p1 = (px + math.cos(a1) * r, y + 0.004 * math.sin(k * 1.7), math.sin(a1) * r)
        bsm._add_swept_tube(m, [p0, p1], [(0.0018, 0.0060), (0.0016, 0.0042)], mat_slot=2, n_seg=4)
    for sz in (-1.0, 1.0):
        _ring3(m, (px, 0.060, sz * 0.071), (0, 1, 0), (0, 0, 1), 0.012, 0.0042, 1, n_u=14, n_v=6)
        _cord_path(m, [(px, 0.050, sz * 0.078), (px + 0.010, 0.030, sz * 0.086), (px + 0.004, 0.010, sz * 0.090)], 0.0030, 3, n=6)
    bsm._add_helical_cord(m, lambda t: (px + math.cos(t * 22.0) * (0.040 - 0.004 * t), 0.072 + 0.022 * t, math.sin(t * 22.0) * (0.040 - 0.004 * t)),
                          28, 0.0035, mat_slot=3, n_seg=6)
    bsm._add_lathe_y(m, [(0.094, 0.031), (0.110, 0.028), (0.118, 0.016), (0.120, 0.004)], n_seg=18, mat_slot=4, offset=(px, 0.0, 0.0))
    bsm._add_lathe_y(m, [(0.092, 0.033), (0.096, 0.038), (0.102, 0.037), (0.105, 0.030)], n_seg=18, mat_slot=5,
                     offset=(px, 0.0, 0.0), flute_amp=0.12, flute_freq=7)
    coil = [(px + math.cos(t) * (0.006 + 0.0035 * t), 0.121 + 0.0016 * t, math.sin(t) * (0.006 + 0.0035 * t)) for t in np.linspace(0.0, 3.4 * math.pi, 22)]
    coil += [(coil[-1][0] + 0.010, 0.140, coil[-1][2] + 0.012), (coil[-1][0] + 0.018, 0.155, coil[-1][2] + 0.026)]
    bsm._add_swept_tube(m, coil, [(0.0042, 0.0042)] * len(coil), mat_slot=3, n_seg=6)
    bsm._add_swept_tube(m, [coil[-1], (coil[-1][0] + 0.004, coil[-1][1] + 0.008, coil[-1][2] + 0.006),
                            (coil[-1][0] + 0.007, coil[-1][1] + 0.013, coil[-1][2] + 0.010)],
                        [(0.0046, 0.0046), (0.0050, 0.0050), (0.0040, 0.0040)], mat_slot=6, n_seg=8)
    return _export("bdt_ge_naphtha_fire_pot_hero", m, [
        _mat("#2f3d33", "ceramic.glaze", 0.04, 0.22),
        _metal("#46484c", "metal.iron.pitted", 0.46, 0.84),
        _mat("#3b3226", "glass.bottle", 0.10, 0.08),
        _mat("#6e5634", "fibre.rope.twist", 0.0, 0.74),
        _mat("#1f1b19", "wood.tarred", 0.0, 0.66),
        _mat("#c9b236", "ground.sulfur.crust", 0.0, 0.80),
        _ember(),
    ], _meta("BF-06 Cracked Davo's Caged Fire-Pot with Retort-Glass Shards", "R", "tool", "wide", ARMS, "BF-06",
             hero="Cracked Davo", upright=[0, 1, 0]))


def build_bdt_ge_cracked_lens() -> Dict[str, Any]:
    """Token: a smoked retort-glass lens cracked from one blow, held in a forged bar-iron rim with a lap-riveted joint,
    on a cord-wound iron tang with a hanging eye."""
    m = Mesh()
    cy = 0.098
    R = 0.0525
    bsm._add_lathe_z(m, [(-0.0080, 0.001), (-0.0068, 0.022), (-0.0040, 0.040), (0.0, R), (0.0040, 0.040), (0.0068, 0.022),
                         (0.0080, 0.001)], n_seg=36, mat_slot=0, offset=(0.0, cy, 0.0))

    def zs(x: float, y: float) -> float:
        r2 = (x * x + y * y) / (R * R)
        return 0.0080 * max(0.0, 1.0 - r2) + 0.0005

    hit = (0.013, 0.010)
    rays = [[hit, (0.022, 0.024), (0.020, 0.036), (0.028, 0.046)],
            [hit, (0.030, 0.006), (0.042, 0.012), (0.051, 0.004)],
            [hit, (0.010, -0.008), (0.018, -0.026), (0.012, -0.044), (0.016, -0.050)],
            [hit, (-0.004, 0.004), (-0.020, 0.012), (-0.034, 0.006), (-0.050, 0.012)],
            [hit, (0.000, 0.022), (-0.010, 0.034), (-0.008, 0.050)]]
    arc = [(0.013 + 0.017 * math.cos(t), 0.010 + 0.017 * math.sin(t)) for t in np.linspace(-0.6, 2.4, 7)]
    for sgn in (1.0, -1.0):
        for poly in rays + [arc]:
            pts = [(x, cy + y, sgn * zs(x, y)) for x, y in poly]
            _tube(m, pts, [(0.0007, 0.0007)] * len(pts), 1, n=max(4, 2 * len(pts)), n_seg=4)
    _ring3(m, (0.0, cy, 0.0), (1, 0, 0), (0, 1, 0), R + 0.004, (0.0055, 0.0082), 2, n_u=36, n_v=8)
    for z in (-0.0078, 0.0078):
        _ring3(m, (0.0, cy, z), (1, 0, 0), (0, 1, 0), R - 0.002, (0.0026, 0.0018), 2, n_u=32, n_v=5)
    m.add_box((0.0, cy + R + 0.006, 0.0), (0.009, 0.006, 0.010), mat_slot=2, bevel=0.002)
    for sz in (-1.0, 1.0):
        _rivet(m, (0.0, cy + R + 0.006, sz * 0.010), (0, 0, sz), 0.0038, 0.0028, 2)
    bsm._add_lathe_y(m, [(-0.074, 0.0055), (-0.068, 0.0075), (0.030, 0.0075), (cy - R - 0.004, 0.0090)], n_seg=12, mat_slot=2,
                     scale_xz=(0.85, 1.15))
    _helix_y(m, -0.064, 0.020, 0.0094, 8.0, 0.0026, 3, n=44, n_seg=5)
    _ring3(m, (0.0, -0.086, 0.0), (0, 1, 0), (0, 0, 1), 0.012, 0.0032, 2, n_u=16, n_v=6)
    return _export("bdt_ge_cracked_lens", m, [
        _mat("#2c2620", "glass.bottle", 0.06, 0.06),
        _mat("#cfc8b8", None, 0.0, 0.34),
        _metal("#3a3c40", "metal.iron.pitted", 0.50, 0.82),
        _mat("#3e2a1a", "leather.buckskin", 0.0, 0.62),
    ], _meta("BF-06 Glass-Eaters Cracked Smoked-Glass Retort Lens in a Bar-Iron Rim", "L", "tool", "fist", TOKENS, "BF-06"))


def build_Bite_BdtGlassEaterFireclayCake() -> Dict[str, Any]:
    """Ration: a flat griddle cake baked on a shard of a broken fireclay retort (the shard is the plate; three bites)."""
    m = Mesh()
    nz, nx = 10, 9

    def ytop(x: float, z: float) -> float:
        return -0.0135 + 2.4 * x * x + 0.002 * math.sin(z * 60.0)

    def xh(z: float) -> float:
        return 0.060 + 0.007 * math.sin(z * 95.0 + 0.8) + 0.004 * math.cos(z * 211.0)

    zs = np.linspace(-0.058, 0.064, nz)
    top = np.zeros((nz, nx, 3))
    bot = np.zeros((nz, nx, 3))
    for i, z in enumerate(zs):
        for j in range(nx):
            x = -xh(z) + 2.0 * xh(z) * j / (nx - 1)
            top[i, j] = (x, ytop(x, z), z)
            bot[i, j] = (x, ytop(x, z) - 0.009, z)
    _grid(m, top, 0)
    _grid(m, bot, 1, flip=True)
    for j in (0, nx - 1):
        _grid(m, np.array([bot[:, j], top[:, j]]), 0, flip=(j == 0))
    for i in (0, nz - 1):
        _grid(m, np.array([bot[i, :], top[i, :]]), 0, flip=(i == nz - 1))
    stages = []
    r = 0.047
    for st, (z0, z1) in enumerate([(0.0155, 0.047), (-0.0155, 0.0155), (-0.047, -0.0155)]):
        sm = Mesh()
        _disc_slice(sm, r, z0, z1, -0.0115, 0.0035, 2, 3, dome=0.0035)
        for k in range(2):
            zc = z0 + (z1 - z0) * (0.3 + 0.4 * k)
            xc = 0.018 * math.sin(st * 2.3 + k * 1.9)
            yy = 0.0035 + 0.0035 * max(0.0, 1.0 - (xc * xc + zc * zc) / (r * r)) + 0.0004
            _patch(sm, (xc, yy, zc), (1, 0, 0), (0, 0, 1), 0.0060, 0.0042, 1, n=10)
        stages.append((f"Bite_{st}", sm, (0.0, 0.0, 0.0), {"stage": st, "edible": "food"}))
    return _export("Bite_BdtGlassEaterFireclayCake", m, [
        _mat("#b89468", "earth.clay.raw", 0.0, 0.86),
        _mat("#2a2420", None, 0.0, 0.92),
        _mat("#b4793c", "food.crust", 0.0, 0.70),
        _mat("#dab87e", None, 0.0, 0.84),
    ], _meta("BF-06 Glass-Eaters Griddle Cake Baked on a Fireclay Retort Shard", "R", "tool", "wide", PROVISIONS, "BF-06",
             point=[0.031, -0.002, 0.023], edible=EAT),
        stage_nodes=stages, marker_nodes=[("Bite_Pos", (0.031, -0.002, 0.023), {"socket": "Bite_Pos"})])


# ------------------------------------------------------------------------------------------------------------------
# BF-07 the Tin-Skulls
# ------------------------------------------------------------------------------------------------------------------

def _dead_cell(m: Mesh, c: Sequence[float], axis: str, can: int, band: int, crust: int, r: float = 0.010, L: float = 0.052) -> None:
    cc = _v(c)
    ax = {"x": np.array([1.0, 0, 0]), "y": np.array([0, 1.0, 0])}[axis]

    def at(s: float) -> Tuple[float, ...]:
        return tuple(cc + ax * s)

    bsm._add_swept_tube(m, [at(-L / 2), at(-L / 2 + 0.003), at(L / 2 - 0.003), at(L / 2)],
                        [(r * 0.9, r * 0.9), (r, r), (r, r), (r * 0.9, r * 0.9)], mat_slot=can, n_seg=16)
    bsm._add_swept_tube(m, [at(-L * 0.22), at(L * 0.22)], [(r * 1.03, r * 1.03)] * 2, mat_slot=band, n_seg=16, cap_ends=False)
    bsm._add_swept_tube(m, [at(L / 2), at(L / 2 + 0.004), at(L / 2 + 0.0055)], [(r * 0.38, r * 0.38), (r * 0.36, r * 0.36), (r * 0.2, r * 0.2)],
                        mat_slot=can, n_seg=10)
    bsm._add_swept_tube(m, [at(-L / 2 - 0.001), at(-L / 2 + 0.006)], [(r * 0.75, r * 0.6), (r * 0.5, r * 0.35)], mat_slot=crust, n_seg=8,
                        flute_amp=0.3, flute_freq=5)


def build_bdt_ts_stalker_hook_blade_hero() -> Dict[str, Any]:
    """Unit Zero-Nine's hook-sabre: the salvaged white-alloy sabre raised: honed fullered blade, a bigger serrated back
    hook, a faint light-line along the spine, a ribbed grip under machine-wax, a stamped Stalker guard plate patched with
    riveted tin, a knuckle hook, and a dead power cell for a pommel."""
    m = Mesh()
    prof = [(-0.132, 0.0150)]
    for k in range(10):
        y = -0.124 + k * 0.021
        prof += [(y, 0.0158), (y + 0.006, 0.0172), (y + 0.015, 0.0172), (y + 0.021, 0.0158)]
    prof += [(0.090, 0.0160)]
    bsm._add_lathe_y(m, prof, n_seg=14, mat_slot=0)
    _dead_cell(m, (0.0, -0.162, 0.0), "y", 4, 0, 6, r=0.0165, L=0.050)
    # guard: stamped plate, tin patch, rivets, knuckle hook
    m.add_box((0.0, 0.094, 0.010), (0.0125, 0.010, 0.052), mat_slot=1, bevel=0.003)
    m.add_box((0.0, 0.096, 0.016), (0.0140, 0.0065, 0.030), mat_slot=3, bevel=0.002)
    for sx in (-1.0, 1.0):
        for z in (-0.008, 0.040):
            _rivet(m, (sx * 0.0140, 0.096, z), (sx, 0, 0), 0.0034, 0.0025, 3)
    _tube(m, [(0.0, 0.092, 0.058), (0.0, 0.050, 0.070), (0.0, -0.010, 0.068), (0.0, -0.070, 0.050), (0.0, -0.118, 0.024)],
          [(0.0050, 0.0080), (0.0045, 0.0070), (0.0045, 0.0070), (0.0045, 0.0068), (0.0040, 0.0060)], 1, n=14, n_seg=8)
    # machine-wax collar and drips
    bsm._add_lathe_y(m, [(0.066, 0.0165), (0.072, 0.0195), (0.086, 0.0200), (0.090, 0.0175)], n_seg=14, mat_slot=6,
                     flute_amp=0.10, flute_freq=5)
    for k, a in enumerate((0.3, 1.9, 3.6, 5.0)):
        ln = 0.014 + 0.008 * (k % 2)
        x, z = math.cos(a) * 0.0185, math.sin(a) * 0.0185
        bsm._add_swept_tube(m, [(x, 0.070, z), (x * 1.02, 0.070 - ln * 0.5, z * 1.02), (x, 0.070 - ln, z)],
                            [(0.0030, 0.0030), (0.0024, 0.0024), (0.0016, 0.0016)], mat_slot=6, n_seg=6)
    # blade
    ys = [0.098, 0.260, 0.480, 0.660, 0.790]
    zc = [0.006, 0.020, 0.030, 0.024, -0.004]
    hw = [0.0190, 0.0240, 0.0262, 0.0220, 0.0020]
    ht = [0.0046, 0.0042, 0.0038, 0.0032, 0.0012]
    pts = _blade(m, list(zip(ys, zc)), hw, ht, body=1, edge=2, sec=SEC_SPINE, n=30)
    _, wv = _spline([(0, y, z) for y, z in zip(ys, zc)], 30, list(zip(hw, ht)))
    # back hook and spine serrations
    _blade(m, [(0.600, -0.002), (0.650, -0.040), (0.700, -0.064), (0.690, -0.092), (0.648, -0.100)],
           [0.012, 0.011, 0.009, 0.006, 0.0012], [0.0040, 0.0036, 0.0032, 0.0026, 0.0010], body=1, edge=2, sec=SEC_RIDGE, n=16)
    for i in range(9, 18, 2):
        y, z = pts[i][1], pts[i][2] - wv[i][0]
        bsm._add_swept_tube(m, [(0.0, y, z + 0.002), (0.0, y + 0.004, z - 0.006), (0.0, y + 0.007, z - 0.011)],
                            [(0.0028, 0.0050), (0.0018, 0.0030), (0.0004, 0.0006)], mat_slot=1, n_seg=6)
    # light-line inlay along the spine, both faces
    for sx in (-1.0, 1.0):
        line = [(sx * (wv[i][1] + 0.0002), pts[i][1], pts[i][2] - wv[i][0] * 0.66) for i in range(3, 24)]
        bsm._add_swept_tube(m, line, [(0.0012, 0.0012)] * len(line), mat_slot=5, n_seg=5)
    return _export("bdt_ts_stalker_hook_blade_hero", m, [
        _mat("#24282e", "cyber.joint.rubber", 0.12, 0.48),
        _metal("#dce2e8", "metal.ancient.white", 0.20, 0.88),
        _metal("#eef2f5", "metal.steel.brushed", 0.12, 0.95),
        _metal("#9ca4ac", "metal.tin.patchwork", 0.34, 0.86),
        _metal("#8e959c", "metal.ancient", 0.30, 0.82),
        {"color": "#48d8e8", "metallic": 0.2, "roughness": 0.14, "relief": "", "emissive": "#38c8e0", "emissive_energy": 1.2},
        _mat("#d8c27c", "wax.machine", 0.0, 0.34),
    ], _meta("BF-07 Unit Zero-Nine's Serrated White-Alloy Hook-Sabre with a Dead-Cell Pommel", "R", "scimitar", "fist", ARMS,
             "BF-07", hero="Unit Zero-Nine", blade=[0.098, 0.79]))


def build_bdt_ts_dead_cell_badge() -> Dict[str, Any]:
    """Token: a dead power cell clipped to a stamped tin backplate, worn as a rank badge: rank ticks stamped below the
    cell, corrosion at the dead end, a smear of machine-wax, on a thong."""
    m = Mesh()
    cy = -0.072
    m.add_box((0.0, cy, -0.001), (0.033, 0.034, 0.0022), mat_slot=0, bevel=0.002)
    for sx, sy in ((-1, -1), (-1, 1), (1, -1), (1, 1)):
        _rivet(m, (sx * 0.027, cy + sy * 0.028, 0.0012), (0, 0, 1), 0.0032, 0.0022, 0)
    for k in range(3):
        m.add_box((-0.012 + k * 0.012, cy - 0.020, 0.0016), (0.0032, 0.0070, 0.0012), mat_slot=0, bevel=0.001)
    _dead_cell(m, (0.0, cy + 0.006, 0.0118), "x", 1, 2, 3, r=0.0098, L=0.050)
    for sx in (-0.016, 0.016):
        _ring3(m, (sx, cy + 0.006, 0.0110), (0, 1, 0), (0, 0, 1), 0.0118, (0.0040, 0.0013), 0, n_u=20, n_v=4)
    bsm._add_lathe_z(m, [(0.020, 0.006), (0.022, 0.009), (0.025, 0.006)], n_seg=10, mat_slot=5, offset=(0.006, cy + 0.006, 0.0))
    _cord_path(m, [(-0.024, -0.010, 0.0), (0.0, 0.020, 0.0), (0.024, -0.010, 0.0)], 0.0034, 4, n=9)
    for sx in (-1.0, 1.0):
        _cord_path(m, [(sx * 0.022, -0.010, 0.0), (sx * 0.024, -0.024, 0.0), (sx * 0.024, cy + 0.033, 0.0)], 0.0030, 4, n=6)
    return _export("bdt_ts_dead_cell_badge", m, [
        _metal("#9ca4ac", "metal.tin.patchwork", 0.34, 0.86),
        _metal("#c8ccd0", "metal.ancient.white", 0.26, 0.86),
        _mat("#7a2a22", "plastic.moulded", 0.0, 0.40),
        _mat("#b8c8a0", "mineral.crust.brucite", 0.0, 0.90),
        _mat("#3a2818", "leather.buckskin", 0.0, 0.62),
        _mat("#d8c27c", "wax.machine", 0.0, 0.34),
    ], _meta("BF-07 Tin-Skulls Dead Power Cell Rank Badge", "L", "tool", "fist", TOKENS, "BF-07"))


# ------------------------------------------------------------------------------------------------------------------
# BF-08 the Fellgang bands (Wildcat's Pack, the Hornbairns, the Crag Drove)
# ------------------------------------------------------------------------------------------------------------------

def build_bdt_fg_lochaber_axe_hero() -> Dict[str, Any]:
    """Black Annis's Lochaber axe: the hook-backed pole-axe raised: a fullered hammered cleaver with a honed edge and a
    top point, riveted iron langets, two blade sockets, bronze collars and butt spike, rawhide wound at both hands, and
    Wildcat's Feather on a thong under the head."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.700, 0.0170), (-0.200, 0.0176), (0.550, 0.0186), (1.060, 0.0190)], n_seg=16, mat_slot=0)
    bsm._add_lathe_y(m, [(-0.700, 0.0182), (-0.694, 0.0200), (-0.730, 0.0195), (-0.760, 0.0120), (-0.805, 0.0030)], n_seg=16, mat_slot=3)
    bsm._add_lathe_y(m, [(1.056, 0.0200), (1.062, 0.0225), (1.082, 0.0215), (1.094, 0.0120), (1.100, 0.0030)], n_seg=16, mat_slot=3)
    _helix_y(m, -0.110, 0.110, 0.0192, 9.0, 0.0032, 4, n=56, n_seg=5)
    _helix_y(m, 0.300, 0.600, 0.0196, 12.0, 0.0032, 4, n=70, n_seg=5)
    for y in (0.135, 0.280, 0.640):
        bsm._add_lathe_y(m, [(y - 0.008, 0.0192), (y - 0.006, 0.0225), (y + 0.006, 0.0225), (y + 0.008, 0.0192)], n_seg=16, mat_slot=3)
    for sx in (-1.0, 1.0):
        m.add_box((sx * 0.0192, 0.820, 0.0), (0.0030, 0.170, 0.0072), mat_slot=1, bevel=0.0015)
        for y in (0.690, 0.775, 0.860, 0.945):
            _rivet(m, (sx * 0.0222, y, 0.0), (sx, 0, 0), 0.0040, 0.0028, 1)
    for y in (0.760, 0.990):
        bsm._add_lathe_y(m, [(y - 0.014, 0.0200), (y - 0.010, 0.0255), (y + 0.010, 0.0255), (y + 0.014, 0.0200)], n_seg=18, mat_slot=1)
    _blade(m, [(0.735, 0.052), (0.880, 0.076), (1.060, 0.086), (1.230, 0.070), (1.370, 0.028)],
           [0.040, 0.062, 0.068, 0.058, 0.004], [0.0062, 0.0058, 0.0052, 0.0046, 0.0016], body=1, edge=2, sec=SEC_SPINE, n=30)
    _blade(m, [(1.020, -0.012), (1.080, -0.060), (1.090, -0.098), (1.050, -0.118)],
           [0.012, 0.010, 0.007, 0.0015], [0.0060, 0.0052, 0.0044, 0.0014], body=1, edge=None, sec=SEC_RIDGE, n=14)
    # Wildcat's Feather on a thong (Verlet)
    t1 = Mesh()
    bsm._add_swept_tube(t1, [(0, 0, 0.0), (0, 0.002, 0.04), (0, 0, 0.075)], [(0.0024, 0.0024)] * 3, mat_slot=6, n_seg=6)
    t2 = Mesh()
    _feather(t2, (0.0, 0.0, 0.0), (0, 0, 1), (0, 1, 0), 0.20, 0.034, 5, 7, 8, notches=4, rows=30, bend=0.02, quill_len=0.10)
    bsm._add_swept_tube(t2, [(0, 0, -0.002), (0, 0, 0.010), (0, 0, 0.020)], [(0.0046, 0.0046)] * 3, mat_slot=6, n_seg=6)
    return _export("bdt_fg_lochaber_axe_hero", m, [
        _mat("#5a3c22", "wood.timber", 0.0, 0.58),
        _metal("#5c646c", "metal.steel.hammered", 0.38, 0.88),
        _metal("#c8d0d6", "metal.steel.brushed", 0.18, 0.94),
        _metal("#b87638", "metal.bronze.cast", 0.30, 0.90),
        _mat("#8a6c48", "leather.buckskin", 0.0, 0.62),
        _mat("#a03c1e", "feather.flight", 0.0, 0.62),
        _mat("#4e3420", "leather.buckskin", 0.0, 0.64),
        _mat("#2e211a", "feather.flight", 0.0, 0.62),
        _mat("#e8dcc0", "bone.horn", 0.02, 0.36),
    ], _meta("BF-08 Black Annis's Lochaber Axe with Wildcat's Feather", "R", "spear", "fist", ARMS, "BF-08",
             hero="Black Annis Twa-Horn", support=[0.0, 0.25, 0.0, 0.0, 0.64, 0.0], blade=[0.68, 1.37]),
        tassel_spec=((0.0, 0.700, 0.022), 0.075, 0.20, t1, t2))


def build_bdt_fg_wildcat_feather() -> Dict[str, Any]:
    """Token: Wildcat's Feather, a red-ochre cliff-flyer tail feather notched with the year's tally, its quill bound
    with a thong and an ochre clay bead."""
    m = Mesh()
    _feather(m, (0.0, -0.040, 0.0), (0, 1, 0), (0, 0, 1), 0.38, 0.044, 0, 1, 2, notches=7, rows=48, bend=0.035, quill_len=0.20)
    _helix_y(m, -0.048, -0.004, 0.0046, 6.0, 0.0018, 3, n=36, n_seg=4)
    bsm._add_lathe_y(m, [(-0.064, 0.002), (-0.062, 0.0062), (-0.056, 0.0072), (-0.050, 0.0060), (-0.048, 0.002)], n_seg=12, mat_slot=4)
    for sz in (-1.0, 1.0):
        _cord_path(m, [(0.0, -0.050, sz * 0.003), (0.0, -0.072, sz * 0.008), (0.0, -0.092, sz * 0.006)], 0.0014, 3, n=6, n_seg=4)
    return _export("bdt_fg_wildcat_feather", m, [
        _mat("#a03c1e", "feather.flight", 0.0, 0.62),
        _mat("#2e211a", "feather.flight", 0.0, 0.62),
        _mat("#e8dcc0", "bone.horn", 0.02, 0.36),
        _mat("#4e3420", "leather.buckskin", 0.0, 0.64),
        _mat("#9a3a1c", "earth.clay.raw", 0.0, 0.70),
    ], _meta("BF-08 Wildcat's Feather, Red-Ochre Tail Feather Notched with the Year's Tally", "L", "tool", "fist", TOKENS, "BF-08"))


def build_bdt_fg_hornbairn_ivory_ring() -> Dict[str, Any]:
    """Token: the Hornbairns' ivory ring, carved in a spiral twist with a ram's pair of horns curling from its crown,
    wound with a red-ochre thong where the fist holds it."""
    m = Mesh()
    cz, R = 0.055, 0.050
    _ring3(m, (0.0, 0.0, cz), (0, 0, -1), (0, 1, 0), R, 0.0095, 0, n_u=40, n_v=12, flute_amp=0.13, flute_freq=6, twist_rad=16.0)
    for sy in (-1.0, 1.0):
        ctrl = [(0.0, sy * 0.010, cz + R + 0.004), (0.0, sy * 0.034, cz + R + 0.020), (0.0, sy * 0.056, cz + R + 0.012),
                (0.0, sy * 0.060, cz + R - 0.008), (0.0, sy * 0.046, cz + R - 0.016), (0.0, sy * 0.036, cz + R - 0.006)]
        _tube(m, [(0.004 * math.sin(i), *c[1:]) for i, c in enumerate(ctrl)],
              [(0.0085, 0.0085), (0.0078, 0.0078), (0.0066, 0.0066), (0.0050, 0.0050), (0.0034, 0.0034), (0.0016, 0.0016)],
              1, n=18, n_seg=10, flute_amp=0.10, flute_freq=12, twist_rad=6.0)
    _helix_y(m, -0.030, 0.030, 0.0112, 7.0, 0.0024, 2, n=110, n_seg=5, center=lambda y: (0.0, cz - math.sqrt(max(R * R - y * y, 0.0))))
    _cord_path(m, [(0.0, -0.030, 0.012), (0.004, -0.050, 0.010), (0.002, -0.072, 0.008)], 0.0020, 2, n=6, n_seg=5)
    return _export("bdt_fg_hornbairn_ivory_ring", m, [
        _mat("#e9dfc8", "bone.ivory", 0.02, 0.38),
        _mat("#c4a374", "bone.ivory", 0.02, 0.42),
        _mat("#8a3420", "leather.buckskin", 0.0, 0.62),
    ], _meta("BF-08b the Hornbairns' Carved Ivory Ring with Ram's Horns", "L", "tool", "fist", TOKENS, "BF-08b"))


def build_bdt_fg_crag_drove_horn_tip() -> Dict[str, Any]:
    """Token: the Crag Drove's horn tip, a cut beast's horn point ringed with growth ridges and three ochre tally bands,
    capped in bronze at the cut with a thong eye."""
    m = Mesh()
    ctrl = [(0.0, -0.022, 0.0), (0.0, 0.030, 0.004), (0.0, 0.090, 0.018), (0.0, 0.140, 0.042), (0.0, 0.176, 0.076)]
    rad = [(0.0215, 0.0215), (0.0195, 0.0195), (0.0145, 0.0145), (0.0078, 0.0078), (0.0010, 0.0010)]
    pts = _tube(m, ctrl, rad, 0, n=22, n_seg=16, flute_amp=0.03, flute_freq=9)
    _, rr = _spline(ctrl, 22, rad)
    for i, slot in ((2, 0), (4, 0), (6, 0), (12, 2), (14, 2), (16, 2)):
        t = _v(pts[i + 1]) - _v(pts[i - 1])
        _band(m, pts[i], t, rr[i][0] + (0.0006 if slot == 2 else 0.0002), 0.0024 if slot == 0 else 0.0018, slot, n_u=18, n_v=5)
    bsm._add_lathe_y(m, [(-0.044, 0.004), (-0.043, 0.0185), (-0.036, 0.0238), (-0.020, 0.0236), (-0.016, 0.0222)], n_seg=20, mat_slot=1)
    _ring3(m, (0.0, -0.031, 0.0), (1, 0, 0), (0, 0, 1), 0.0242, 0.0020, 1, n_u=20, n_v=5)
    _ring3(m, (0.0, -0.056, 0.0), (0, 1, 0), (0, 0, 1), 0.0105, 0.0026, 1, n_u=14, n_v=6)
    for sz in (-1.0, 1.0):
        _cord_path(m, [(0.0, -0.064, sz * 0.004), (0.0, -0.080, sz * 0.010), (0.0, -0.098, sz * 0.008)], 0.0020, 3, n=6, n_seg=5)
    return _export("bdt_fg_crag_drove_horn_tip", m, [
        _mat("#3a302a", "bone.horn", 0.02, 0.30),
        _metal("#b87638", "metal.bronze.cast", 0.30, 0.90),
        _mat("#9a3a1c", "plaster.limewash.red", 0.0, 0.88),
        _mat("#4e3420", "leather.buckskin", 0.0, 0.64),
    ], _meta("BF-08c the Crag Drove's Bronze-Capped Horn Tip", "L", "tool", "fist", TOKENS, "BF-08c"))


# ------------------------------------------------------------------------------------------------------------------
# BF-11 the Black Ninth
# ------------------------------------------------------------------------------------------------------------------

GILT = "#d6ae52"


def build_bdt_xb_violet_storm_sword() -> Dict[str, Any]:
    """The Shadow Abbot's Violet Storm sword: a straight double-edged ridged blade with a gilt cloud inlay, a shrine-gilt
    cloud guard, collar and lotus-bud pommel, a cross-wound black silk grip and a black yak-hair tassel on a violet cord."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.100, 0.0140), (-0.094, 0.0150), (-0.040, 0.0160), (0.020, 0.0160), (0.070, 0.0150), (0.076, 0.0140)],
                     n_seg=16, mat_slot=0, scale_xz=(0.88, 1.12))
    for hand in (1.0, -1.0):
        _helix_y(m, -0.090, 0.066, lambda y: 0.0182, 7.0, 0.0026, 1, n=48, n_seg=5, hand=hand, phase=0.0 if hand > 0 else math.pi / 2)
    bsm._add_lathe_y(m, [(0.064, 0.0150), (0.066, 0.0185), (0.082, 0.0185), (0.086, 0.0160)], n_seg=16, mat_slot=2,
                     scale_xz=(0.88, 1.12), flute_amp=0.06, flute_freq=8)
    bsm._add_lathe_y(m, [(-0.098, 0.0150), (-0.104, 0.0200), (-0.114, 0.0222), (-0.124, 0.0195), (-0.132, 0.0135),
                         (-0.140, 0.0072), (-0.146, 0.0036), (-0.149, 0.0010)], n_seg=24, mat_slot=2, flute_amp=0.16, flute_freq=8)
    _ring3(m, (0.0, -0.149, 0.0), (0, 1, 0), (0, 0, 1), 0.0045, 0.0016, 2, n_u=12, n_v=5)
    # cloud guard (wide along the blade's width, Z) with down-curled ends
    bsm._add_lathe_y(m, [(0.084, 0.012), (0.088, 0.024), (0.098, 0.026), (0.104, 0.018), (0.108, 0.010)], n_seg=24, mat_slot=2,
                     scale_xz=(0.62, 1.55))
    for sz in (-1.0, 1.0):
        _tube(m, [(0.0, 0.096, sz * 0.026), (0.0, 0.100, sz * 0.044), (0.0, 0.092, sz * 0.058), (0.0, 0.080, sz * 0.060),
                  (0.0, 0.074, sz * 0.052), (0.0, 0.078, sz * 0.046)],
              [(0.0085, 0.0110), (0.0080, 0.0095), (0.0070, 0.0075), (0.0060, 0.0060), (0.0050, 0.0050), (0.0035, 0.0035)],
              2, n=16, n_seg=8)
    bsm._add_lathe_y(m, [(0.104, 0.0230), (0.108, 0.0245), (0.124, 0.0215), (0.128, 0.0190)], n_seg=20, mat_slot=2, scale_xz=(0.36, 1.0))
    _blade(m, [(0.110, 0.0), (0.400, 0.0), (0.700, 0.0), (0.800, 0.0), (0.862, 0.0)],
           [0.0188, 0.0174, 0.0160, 0.0112, 0.0010], [0.0044, 0.0040, 0.0035, 0.0030, 0.0010], body=3, edge=4, sec=SEC_RIDGE, n=26)
    for sx in (-1.0, 1.0):
        curl = []
        for i, t in enumerate(np.linspace(0.0, 5.5, 12)):
            y = 0.138 + 0.010 * math.sin(t) * (1.0 - t / 9.0) + i * 0.0026
            z = 0.0085 * math.cos(t) * (1.0 - t / 9.0)
            curl.append((sx * (0.0043 * (1.0 - 0.97 * abs(z) / 0.0185) + 0.0005), y, z))
        bsm._add_swept_tube(m, curl, [(0.0006, 0.0016)] * len(curl), mat_slot=2, n_seg=4)
    # tassel: violet cord, gilt bead, black yak-hair (Verlet)
    t1 = Mesh()
    bsm._add_swept_tube(t1, [(0, 0, 0.0), (0, 0.002, 0.035), (0, 0, 0.070)], [(0.0021, 0.0021)] * 3, mat_slot=5, n_seg=6)
    t2 = Mesh()
    bsm._add_lathe_z(t2, [(0.000, 0.003), (0.004, 0.0072), (0.012, 0.0078), (0.018, 0.0050)], n_seg=14, mat_slot=2)
    bsm._add_lathe_z(t2, [(0.016, 0.0040), (0.022, 0.0065), (0.040, 0.0095), (0.075, 0.0140), (0.090, 0.0100), (0.093, 0.0020)],
                     n_seg=16, mat_slot=6, flute_amp=0.28, flute_freq=11)
    return _export("bdt_xb_violet_storm_sword", m, [
        _mat("#15121a", "wood.lacquer", 0.0, 0.34),
        _mat("#1c1820", "cloth.silk", 0.02, 0.32),
        _metal(GILT, "metal.gilt.leaf", 0.22, 0.95),
        _metal("#8e969e", "metal.damascus.forged", 0.24, 0.92),
        _metal("#dfe5ea", "metal.steel.brushed", 0.12, 0.95),
        _mat("#4a2466", "cloth.silk", 0.02, 0.30),
        _mat("#121012", "fur.yak", 0.0, 0.70),
    ], _meta("BF-11 the Shadow Abbot's Straight Violet Storm Sword with Shrine Gilt", "R", "sword", "fist", ARMS, "BF-11",
             hero="the Shadow Abbot", blade=[0.11, 0.862]),
        tassel_spec=((0.0, -0.152, 0.0), 0.070, 0.093, t1, t2))


def build_bdt_xb_horse_bow() -> Dict[str, Any]:
    """The Violet Storm horse bow: a short composite recurve, black-lacquered limbs with gilt bands, horn ears angled
    forward from bone string bridges, a black leather grip; the string runs bridge to bridge (and down each ear)."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.060, 0.0150), (-0.052, 0.0175), (0.052, 0.0175), (0.060, 0.0150)], n_seg=16, mat_slot=2, scale_xz=(1.0, 1.18))
    for s in (-1.0, 1.0):
        bsm._add_lathe_y(m, [(s * 0.056, 0.0168), (s * 0.058, 0.0190), (s * 0.068, 0.0186), (s * 0.070, 0.0160)], n_seg=16,
                         mat_slot=3, scale_xz=(1.0, 1.18))
        limb = [(0.0, s * 0.050, 0.004), (0.0, s * 0.160, -0.020), (0.0, s * 0.280, -0.058), (0.0, s * 0.380, -0.090),
                (0.0, s * 0.452, -0.104), (0.0, s * 0.472, -0.104)]
        lp = _tube(m, limb, [(0.0170, 0.0090), (0.0176, 0.0085), (0.0160, 0.0080), (0.0140, 0.0078), (0.0125, 0.0085), (0.0120, 0.0095)],
                   0, n=18, n_seg=10)
        ear = [(0.0, s * 0.466, -0.104), (0.0, s * 0.532, -0.086), (0.0, s * 0.596, -0.056), (0.0, s * 0.640, -0.026)]
        ep = _tube(m, ear, [(0.0110, 0.0115), (0.0095, 0.0105), (0.0080, 0.0085), (0.0060, 0.0060)], 1, n=10, n_seg=10)
        # bone string bridge at the knee, gilt bands, the nock
        m.add_box((0.0, s * 0.470, -0.114), (0.0110, 0.0060, 0.0070), mat_slot=4, bevel=0.002)
        for i, (rx, rz) in ((5, (0.0190, 0.0100)), (12, (0.0156, 0.0094))):
            t = _v(lp[i + 1]) - _v(lp[i - 1])
            _ring3(m, lp[i], (1, 0, 0), np.cross(_unit(t), [1.0, 0.0, 0.0]), rx, 0.0022, 3, n_u=18, n_v=5, R2=rz)
        _band(m, ep[2], _v(ep[3]) - _v(ep[1]), 0.0100, 0.0020, 3, n_u=14, n_v=5)
        _band(m, ep[-2], _v(ep[-1]) - _v(ep[-3]), 0.0066, 0.0016, 5, n_u=12, n_v=4)
        _cord_path(m, [(0.0, s * 0.470, -0.1205), (0.0, s * 0.548, -0.0930), (0.0, s * 0.632, -0.0360)], 0.0022, 5, n=6, n_seg=5)
    return _export("bdt_xb_horse_bow", m, [
        _mat("#1a1614", "wood.lacquer", 0.0, 0.30),
        _mat("#2a221c", "bone.horn", 0.02, 0.30),
        _mat("#1a1410", "leather.cuir_bouilli", 0.0, 0.48),
        _metal(GILT, "metal.gilt.leaf", 0.24, 0.95),
        _mat("#e6dcc6", "bone.ivory", 0.02, 0.36),
        _mat("#d8ccb0", "fibre.rope", 0.0, 0.66),
    ], _meta("BF-11 the Shadow Abbot's Violet Storm Composite Horse Bow", "L", "bow", "fist", ARMS, "BF-11",
             hero="the Shadow Abbot", string=[0.0, 0.47, -0.121, 0.0, -0.47, -0.121], arrow="arrow", arrow_arm=1.65))


def build_bdt_xb_caltrop_pouch() -> Dict[str, Any]:
    """A black felt drawstring pouch of stolen-iron caltrops, two caltrops tied on its flank and one on the drawstring."""
    m = Mesh()
    bsm._add_lathe_z(m, [(0.050, 0.014), (0.058, 0.026), (0.075, 0.046), (0.120, 0.058), (0.170, 0.052), (0.200, 0.032),
                         (0.215, 0.010), (0.218, 0.001)], n_seg=28, mat_slot=0, scale_xy=(1.0, 0.9), flute_amp=0.06, flute_freq=7)
    bsm._add_lathe_z(m, [(0.030, 0.018), (0.038, 0.026), (0.048, 0.017), (0.052, 0.014)], n_seg=24, mat_slot=0, flute_amp=0.26, flute_freq=11)
    _ring3(m, (0.0, 0.0, 0.050), (1, 0, 0), (0, 1, 0), 0.0165, 0.0030, 2, n_u=20, n_v=6)
    _cord_path(m, [(0.0, -0.034, 0.008), (0.0, -0.012, -0.004), (0.0, 0.012, -0.004), (0.0, 0.034, 0.008)], 0.0034, 2, n=8)
    for sy in (-1.0, 1.0):
        _cord_path(m, [(0.0, sy * 0.034, 0.008), (0.0, sy * 0.026, 0.030), (0.0, sy * 0.016, 0.049)], 0.0030, 2, n=6)
    _caltrop(m, (0.075, 0.004, 0.125), 0.021, 1, rot=(0.4, 0.2))
    _caltrop(m, (-0.040, -0.058, 0.160), 0.019, 1, rot=(1.1, 0.9))
    _caltrop(m, (0.022, 0.018, 0.085), 0.017, 1, rot=(0.7, 2.1))
    _cord_path(m, [(0.015, 0.012, 0.052), (0.020, 0.016, 0.070), (0.022, 0.018, 0.080)], 0.0018, 2, n=5, n_seg=5)
    _ring3(m, (0.062, 0.0, 0.125), (0, 1, 0), (0, 0, 1), 0.012, 0.0017, 2, n_u=14, n_v=4)
    return _export("bdt_xb_caltrop_pouch", m, [
        _mat("#1d1b1e", "cloth.felt.boiled", 0.0, 0.88),
        _metal("#2e3034", "metal.iron.pitted", 0.52, 0.80),
        _mat("#2a2522", "fibre.rope", 0.0, 0.78),
    ], _meta("BF-11 Black Ninth Felt Pouch of Stolen-Iron Caltrops", "L", "tool", "fist", ARMS, "BF-11",
             hang=[0, 0, 1], hang_clear=[0.085, 0.05, 0.23]))


def build_bdt_xb_dung_smoke_pot() -> Dict[str, Any]:
    """A dung-smoke pot: an unglazed clay pot with the Ninth's black band, netted in cord, packed with dried dung cakes
    under a tied felt cap, a reed vent smouldering dull at its end."""
    m = Mesh()
    px = 0.020
    prof = [(-0.075, 0.004), (-0.072, 0.040), (-0.045, 0.066), (0.000, 0.070), (0.035, 0.060), (0.055, 0.040),
            (0.062, 0.036), (0.070, 0.040), (0.074, 0.036)]
    bsm._add_lathe_y(m, prof, n_seg=28, mat_slot=0, offset=(px, 0.0, 0.0))
    py, pr = [p[0] for p in prof], [p[1] for p in prof]
    bsm._add_lathe_y(m, [(-0.014, 0.0705), (-0.012, 0.0712), (0.016, 0.0686), (0.018, 0.0678)], n_seg=28, mat_slot=1, offset=(px, 0.0, 0.0))
    for hand in (1.0, -1.0):
        pts = []
        for t in np.linspace(0.0, 1.0, 36):
            y = -0.062 + 0.114 * t
            r = float(np.interp(y, py, pr)) + 0.0028
            a = hand * TAU * 1.6 * t
            pts.append((px + math.cos(a) * r, y, math.sin(a) * r))
        for k in range(3):
            rot = k * TAU / 3.0
            pp = [(px + (x - px) * math.cos(rot) - z * math.sin(rot), y, (x - px) * math.sin(rot) + z * math.cos(rot)) for x, y, z in pts]
            bsm._add_swept_tube(m, pp, [(0.0022, 0.0022)] * len(pp), mat_slot=2, n_seg=4)
    _ring3(m, (px, -0.050, 0.0), (1, 0, 0), (0, 0, 1), 0.0635, 0.0026, 2, n_u=28, n_v=5)
    bsm._add_lathe_y(m, [(0.066, 0.0400), (0.076, 0.0470), (0.088, 0.0420), (0.096, 0.0240), (0.099, 0.0040)], n_seg=22, mat_slot=3,
                     offset=(px, 0.0, 0.0), flute_amp=0.10, flute_freq=6)
    _ring3(m, (px, 0.071, 0.0), (1, 0, 0), (0, 0, 1), 0.0420, 0.0028, 2, n_u=22, n_v=5)
    for sz in (-1.0, 1.0):
        cake = [(0.0, 0.004), (0.003, 0.022), (0.007, 0.026), (0.010, 0.016), (0.011, 0.003)]
        bsm._add_lathe_z(m, [(sz * z, r) for z, r in cake], n_seg=14, mat_slot=4, offset=(px, -0.006, sz * 0.067),
                         scale_xy=(1.0, 0.8), flute_amp=0.18, flute_freq=5)
    _tube(m, [(px + 0.012, 0.090, 0.006), (px + 0.016, 0.110, 0.009), (px + 0.020, 0.128, 0.012)], [(0.0044, 0.0044)] * 3, 5, n=6, n_seg=8)
    bsm._add_swept_tube(m, [(px + 0.020, 0.127, 0.012), (px + 0.0215, 0.133, 0.0128), (px + 0.022, 0.136, 0.013)],
                        [(0.0046, 0.0046), (0.0040, 0.0040), (0.0018, 0.0018)], mat_slot=6, n_seg=8)
    return _export("bdt_xb_dung_smoke_pot", m, [
        _mat("#8d6a4c", "ceramic.terracotta.sooty", 0.0, 0.86),
        _mat("#151313", None, 0.0, 0.90),
        _mat("#5a4630", "fibre.rope.twist", 0.0, 0.76),
        _mat("#3a3028", "cloth.felt.boiled", 0.0, 0.90),
        _mat("#4a3a26", "earth.dung.stack", 0.0, 0.94),
        _mat("#9a8a5a", "reed.bundle", 0.0, 0.70),
        _ember("#c84a10", 1.3),
    ], _meta("BF-11 Black Ninth Netted Clay Dung-Smoke Pot", "R", "tool", "wide", ARMS, "BF-11", upright=[0, 1, 0]))


def build_bdt_xb_blacked_wheel() -> Dict[str, Any]:
    """Token: the eight-spoked wheel inverted and blacked: a lacquered-black wheel on a short haft, its lotus seat set
    upside down above it, gilt showing worn through on the spoke points."""
    m = Mesh()
    cy, R = 0.135, 0.060
    c = (0.0, cy, 0.0)
    bsm._add_lathe_z(m, [(-0.010, 0.004), (-0.009, 0.014), (-0.004, 0.0175), (0.004, 0.0175), (0.009, 0.014), (0.010, 0.004)],
                     n_seg=20, mat_slot=0, offset=c)
    bsm._add_lathe_z(m, [(0.010, 0.006), (0.013, 0.0045), (0.014, 0.001)], n_seg=12, mat_slot=1, offset=c)
    for k in range(8):
        a = math.radians(22.5 + 45.0 * k)
        d = np.array([math.cos(a), math.sin(a), 0.0])
        pts = [tuple(_v(c) + d * r) for r in (0.015, 0.026, 0.038, 0.050, 0.058)]
        bsm._add_swept_tube(m, pts, [(0.0040, 0.0040), (0.0058, 0.0058), (0.0032, 0.0032), (0.0046, 0.0046), (0.0036, 0.0036)],
                            mat_slot=0, n_seg=8)
        tip = [tuple(_v(c) + d * r) for r in (0.063, 0.071, 0.080)]
        bsm._add_swept_tube(m, tip, [(0.0058, 0.0058), (0.0042, 0.0042), (0.0006, 0.0006)], mat_slot=1, n_seg=8)
    _ring3(m, c, (1, 0, 0), (0, 1, 0), R, (0.0055, 0.0080), 0, n_u=40, n_v=8)
    lotus = [(0.000, 0.0070), (0.006, 0.0075), (0.012, 0.0110), (0.020, 0.0220), (0.028, 0.0300), (0.033, 0.0270), (0.035, 0.0040)]
    bsm._add_lathe_y(m, lotus, n_seg=24, mat_slot=0, offset=(0.0, cy + R + 0.004, 0.0), flute_amp=0.16, flute_freq=8)
    bsm._add_lathe_y(m, [(-0.082, 0.004), (-0.078, 0.0110), (-0.070, 0.0095), (-0.062, 0.0080), (cy - R - 0.006, 0.0080),
                         (cy - R + 0.002, 0.0110)], n_seg=14, mat_slot=3)
    _helix_y(m, -0.060, 0.050, 0.0086, 10.0, 0.0022, 2, n=50, n_seg=4)
    return _export("bdt_xb_blacked_wheel", m, [
        _mat("#141214", "wood.lacquer", 0.04, 0.34),
        _metal("#9a7a3a", "metal.gilt.leaf", 0.48, 0.80),
        _mat("#1e1a1a", "fibre.rope", 0.0, 0.80),
        _mat("#2a1e18", "wood.lacquer", 0.0, 0.40),
    ], _meta("BF-11 the Black Ninth's Inverted and Blacked Eight-Spoked Wheel", "L", "tool", "fist", TOKENS, "BF-11"))


def build_bdt_xb_tea_brick() -> Dict[str, Any]:
    """Loot: a pressed tea brick, its face moulded with a raised border and an eight-petal seal (no script), the lower
    half still in its paper sleeve under a split-bamboo tie."""
    m = Mesh()
    cy = 0.020
    m.add_box((0.0, cy, 0.0), (0.0160, 0.100, 0.058), mat_slot=0, bevel=0.003)
    x = 0.0168
    for (yc, zc, hy, hz) in ((cy + 0.094, 0.0, 0.0040, 0.052), (cy - 0.094, 0.0, 0.0040, 0.052), (cy, 0.052, 0.090, 0.0040), (cy, -0.052, 0.090, 0.0040)):
        m.add_box((x - 0.0006, yc, zc), (0.0012, hy, hz), mat_slot=0, bevel=0.0008)
    sc = (x + 0.0004, cy + 0.040, 0.0)
    _ring3(m, sc, (0, 1, 0), (0, 0, 1), 0.024, (0.0016, 0.0022), 0, n_u=28, n_v=5)
    for k in range(8):
        a = TAU * k / 8.0
        d = np.array([0.0, math.cos(a), math.sin(a)])
        p0 = _v(sc) + d * 0.004
        bsm._add_swept_tube(m, [tuple(p0), tuple(_v(sc) + d * 0.011), tuple(_v(sc) + d * 0.018)],
                            [(0.0010, 0.0010), (0.0016, 0.0035), (0.0008, 0.0008)], mat_slot=0, n_seg=5)
    m.add_box((0.0, cy - 0.052, 0.0), (0.0176, 0.050, 0.0596), mat_slot=1, bevel=0.002)
    loop = [(0.0195, cy - 0.018, z) for z in (-0.040, 0.0, 0.040)] + [(0.010, cy - 0.018, 0.0612), (-0.010, cy - 0.018, 0.0612)] + \
           [(-0.0195, cy - 0.018, z) for z in (0.040, 0.0, -0.040)] + [(-0.010, cy - 0.018, -0.0612), (0.010, cy - 0.018, -0.0612),
                                                                       (0.0195, cy - 0.018, -0.040)]
    bsm._add_swept_tube(m, loop, [(0.0012, 0.0040)] * len(loop), mat_slot=2, n_seg=4, cap_ends=False)
    return _export("bdt_xb_tea_brick", m, [
        _mat("#3a2a1c", "foliage.tea.clipped", 0.0, 0.86),
        _mat("#cbb48a", "paper.parchment", 0.0, 0.80),
        _mat("#a08a52", "reed.bundle", 0.0, 0.60),
    ], _meta("BF-11 Black Ninth Loot: a Pressed Tea Brick in its Paper Sleeve", "L", "tool", "flat", LOOT, "BF-11",
             upright=[1, 0, 0]))


# ------------------------------------------------------------------------------------------------------------------
# BF-12 the Dust-Devils
# ------------------------------------------------------------------------------------------------------------------

def build_bdt_ddv_war_lance() -> Dict[str, Any]:
    """Laughs-at-Walls's war lance: a long shaft with a trade-iron leaf blade bound in sinew, red-ochre and black painted
    rawhide bands, rawhide grips at both hands, crow feathers tied under the head and a red horsehair trailer."""
    m = Mesh()
    bsm._add_lathe_y(m, [(-0.950, 0.0140), (-0.300, 0.0155), (0.600, 0.0155), (1.450, 0.0140), (1.535, 0.0132)], n_seg=12, mat_slot=0)
    bsm._add_lathe_y(m, [(-0.950, 0.0150), (-0.955, 0.0160), (-0.985, 0.0140), (-0.995, 0.0050)], n_seg=12, mat_slot=3)
    _helix_y(m, -0.120, 0.120, 0.0160, 9.0, 0.0030, 3, n=54, n_seg=4)
    _helix_y(m, 0.300, 0.600, 0.0160, 11.0, 0.0030, 3, n=64, n_seg=4)
    _helix_y(m, 1.455, 1.540, 0.0150, 6.0, 0.0024, 3, n=36, n_seg=4)
    for k, y in enumerate((1.00, 1.06, 1.12, 1.18, 1.24, 1.30)):
        bsm._add_lathe_y(m, [(y - 0.024, 0.0148), (y - 0.022, 0.0162), (y + 0.022, 0.0162), (y + 0.024, 0.0148)], n_seg=12,
                         mat_slot=4 if k % 2 == 0 else 5)
    _blade(m, [(1.520, 0.0), (1.600, 0.0), (1.700, 0.0), (1.800, 0.0)], [0.010, 0.0225, 0.0160, 0.0012],
           [0.0042, 0.0036, 0.0030, 0.0010], body=1, edge=2, sec=SEC_RIDGE, n=18)
    for k, (a, y, ln) in enumerate(((0.4, 1.40, 0.17), (2.5, 1.41, 0.16), (4.3, 1.395, 0.18))):
        d = np.array([math.cos(a), 0.0, math.sin(a)])
        top = np.array([0.0, y, 0.0]) + d * 0.016
        bot = top + d * 0.010 + np.array([0.0, -0.035, 0.0])
        _cord_path(m, [tuple(top), tuple(0.5 * (top + bot) + d * 0.004), tuple(bot)], 0.0016, 3, n=5, n_seg=4)
        side = np.cross(d, [0.0, 1.0, 0.0])
        _feather(m, tuple(bot), (0.0, -1.0, 0.0) + d * 0.12, side, ln, 0.026, 6, 6, 3, notches=0, rows=18, bend=0.03, quill_len=0.12)
    t1 = Mesh()
    bsm._add_swept_tube(t1, [(0, 0, 0.0), (0, 0.002, 0.025), (0, 0, 0.050)], [(0.0022, 0.0022)] * 3, mat_slot=3, n_seg=6)
    t2 = Mesh()
    bsm._add_lathe_z(t2, [(0.000, 0.003), (0.006, 0.0068), (0.012, 0.0055), (0.040, 0.0090), (0.110, 0.0150), (0.150, 0.0080),
                          (0.155, 0.0020)], n_seg=14, mat_slot=7, flute_amp=0.30, flute_freq=10)
    return _export("bdt_ddv_war_lance", m, [
        _mat("#6a4a2e", "wood.timber", 0.0, 0.58),
        _metal("#5a5e62", "metal.iron.pitted", 0.44, 0.84),
        _metal("#b8c0c8", "metal.steel.brushed", 0.20, 0.92),
        _mat("#b39a72", "leather.buckskin", 0.0, 0.66),
        _mat("#9c2e1a", "plaster.limewash.red", 0.0, 0.86),
        _mat("#141210", None, 0.0, 0.86),
        _mat("#16151a", "plumage.contour.corvid", 0.04, 0.40),
        _mat("#8a2418", "fur.short", 0.0, 0.70),
    ], _meta("BF-12 Laughs-at-Walls's Feathered War Lance", "R", "spear", "fist", ARMS, "BF-12", hero="Laughs-at-Walls",
             support=[0.0, 0.30, 0.0, 0.0, 0.70, 0.0], blade=[1.52, 1.80]),
        tassel_spec=((0.0, 1.440, 0.016), 0.050, 0.155, t1, t2))


def build_bdt_ddv_trade_musket() -> Dict[str, Any]:
    """A brass-tack trade musket: full stock studded with brass tacks, a brass serpent sideplate, a rawhide-wrapped
    repair at the wrist and the band's open red hand painted on the butt."""
    m = Mesh()
    bsm._add_trigger_rifle_base(m, barrel_len=0.90, stock_drop=-0.060, curved_jezail=False, mat_stock=0, mat_barrel=1, mat_mount=2)
    zs = [-0.37, -0.24, -0.10, 0.0, 0.522]
    ys = [-0.060, -0.039, -0.016, 0.005, 0.006]
    rns = [0.016, 0.016, 0.015, 0.016, 0.013]

    def yc(z: float) -> float:
        return float(np.interp(z, zs, ys))

    def rn(z: float) -> float:
        return float(np.interp(z, zs, rns))

    for sx in (-1.0, 1.0):
        for z, dy in ((-0.34, 0.0), (-0.31, 0.018), (-0.31, -0.018), (-0.28, 0.0), (-0.25, 0.016), (-0.25, -0.016), (-0.22, 0.0),
                      (-0.18, 0.0)):
            if sx > 0 and z < -0.26:
                continue
            _rivet(m, (sx * (rn(z) - 0.0008), yc(z) + dy, z), (sx, 0, 0), 0.0030, 0.0022, 2, n=5)
        for z in (0.14, 0.22, 0.30, 0.38, 0.46):
            _rivet(m, (sx * (rn(z) - 0.0006), yc(z) - 0.004, z), (sx, 0, 0), 0.0026, 0.0020, 2, n=5)
    rbs = [0.052, 0.042, 0.028, 0.024, 0.016]
    pts = []
    for t in np.linspace(0.0, 1.0, 44):
        z = -0.135 + 0.075 * t
        a = TAU * 6.0 * t
        pts.append((math.cos(a) * (rn(z) + 0.0016), yc(z) + math.sin(a) * (float(np.interp(z, zs, rbs)) + 0.0018), z))
    bsm._add_swept_tube(m, pts, [(0.0026, 0.0026)] * len(pts), mat_slot=3, n_seg=4, flute_amp=0.1, flute_freq=3, twist_rad=10.0)
    _tube(m, [(-0.0168, -0.004, -0.050), (-0.0172, 0.010, -0.012), (-0.0172, -0.004, 0.030), (-0.0172, 0.009, 0.070), (-0.0168, 0.004, 0.100)],
          [(0.0014, 0.0045), (0.0014, 0.0050), (0.0014, 0.0050), (0.0014, 0.0045), (0.0012, 0.0030)], 2, n=16, n_seg=6)
    _rivet(m, (-0.0168, 0.004, 0.100), (-1, 0, 0), 0.0055, 0.0022, 2, n=6)
    _paint_hand(m, (0.0162, yc(-0.30) + 0.002, -0.300), (0.0, 0.25, -1.0), (1, 0, 0), 0.040, 4)
    for z in (0.12, 0.88):
        bsm._add_lathe_z(m, [(z - 0.006, 0.0155), (z - 0.005, 0.0172), (z + 0.005, 0.0172), (z + 0.006, 0.0155)], n_seg=14,
                         mat_slot=2, offset=(0.0, 0.022, 0.0))
    return _export("bdt_ddv_trade_musket", m, [
        _mat("#5a3a22", "wood.carved", 0.0, 0.50),
        _metal("#3e4248", "metal.iron.pitted", 0.36, 0.88),
        _metal("#cfa03c", "metal.brass.burnished", 0.24, 0.92),
        _mat("#b39a72", "leather.buckskin", 0.0, 0.66),
        _mat("#a0301c", None, 0.0, 0.84),
    ], _meta("BF-12 Dust-Devils Brass-Tack Trade Musket with the Red Hand", "R", "rifle", "trigger", ARMS, "BF-12",
             support=list(SUPPORT_TRIGGER), stock=list(STOCK_TRIGGER)))


def build_bdt_ddv_painted_hand() -> Dict[str, Any]:
    """Token: the band's mark on a laced rawhide disc, both faces: the horns in red ochre over an open red hand."""
    m = Mesh()
    cy, R = -0.090, 0.062
    c = (0.0, cy, 0.0)
    bsm._add_lathe_z(m, [(-0.0028, 0.0005), (-0.0028, 0.058), (-0.0015, R), (0.0015, R), (0.0028, 0.058), (0.0028, 0.0005)],
                     n_seg=36, mat_slot=0, offset=c)
    lace = []
    for t in np.linspace(0.0, TAU, 121):
        ph = 18.0 * t
        rr = R + 0.0015 * math.cos(ph)
        lace.append((math.cos(t) * rr, cy + math.sin(t) * rr, 0.0040 * math.sin(ph)))
    bsm._add_swept_tube(m, lace, [(0.0014, 0.0014)] * len(lace), mat_slot=3, n_seg=4, cap_ends=False)
    for sz in (1.0, -1.0):
        z = sz * 0.0029
        _paint_hand(m, (0.0, cy - 0.024, z), (0, 1, 0), (0, 0, sz), 0.048, 1)
        zh = z + sz * 0.0008
        for sx in (-1.0, 1.0):
            _strip(m, [(sx * 0.006, cy + 0.025, zh), (sx * 0.026, cy + 0.026, zh), (sx * 0.040, cy + 0.036, zh),
                       (sx * 0.042, cy + 0.050, zh), (sx * 0.034, cy + 0.058, zh)],
                   [0.0052, 0.0050, 0.0040, 0.0026, 0.0008], (0, 0, sz), 2, n=12)
        _patch(m, (0.0, cy + 0.024, z + sz * 0.0010), (1, 0, 0), (0, 1, 0), 0.010, 0.0048, 2, n=12)
    _ring3(m, (0.0, cy + R - 0.008, 0.0), (0, 1, 0), (0, 0, 1), 0.0040, 0.0013, 3, n_u=10, n_v=4)
    _cord_path(m, [(-0.022, -0.006, 0.0), (0.0, 0.022, 0.0), (0.022, -0.006, 0.0)], 0.0030, 3, n=8)
    for sx in (-1.0, 1.0):
        _cord_path(m, [(sx * 0.020, -0.008, 0.0), (sx * 0.010, -0.018, 0.0), (0.0, cy + R - 0.008, 0.0)], 0.0024, 3, n=6)
    return _export("bdt_ddv_painted_hand", m, [
        _mat("#cdb48a", "leather.buckskin", 0.0, 0.70),
        _mat("#b0241a", None, 0.0, 0.86),
        _mat("#a24a22", "plaster.limewash.red", 0.0, 0.88),
        _mat("#8a6a44", "leather.buckskin", 0.0, 0.66),
    ], _meta("BF-12 Dust-Devils Painted Hand: Ochre Horns over an Open Red Hand", "L", "tool", "fist", TOKENS, "BF-12"))


def build_Bite_BdtDustDevilJerky() -> Dict[str, Any]:
    """Ration: three strips of sun-dried jerky on a folded, painted rawhide wrap (three bites)."""
    m = Mesh()
    nx, nz = 13, 6
    g = np.zeros((nz, nx, 3))
    for i in range(nz):
        z = -0.048 + 0.096 * i / (nz - 1)
        for j in range(nx):
            x = -0.058 + 0.116 * j / (nx - 1)
            y = -0.012 + (0.016 * ((abs(x) - 0.040) / 0.018) ** 2 if abs(x) > 0.040 else 0.0) + 0.0012 * math.sin(z * 70.0)
            g[i, j] = (x, y, z)
    _grid(m, g, 0)
    for sx in (-1.0, 1.0):
        x = sx * 0.050
        y = -0.012 + 0.016 * ((0.050 - 0.040) / 0.018) ** 2 + 0.0008
        nrm = (-sx * 0.75, 1.0, 0.0)
        _strip(m, [(x, y, -0.044), (x, y, 0.0), (x, y, 0.044)], [0.0030, 0.0030, 0.0030], nrm, 3, n=4)
        for k in range(3):
            z = -0.030 + 0.030 * k
            _strip(m, [(x - sx * 0.002, y + 0.0004, z - 0.008), (x, y + 0.0004, z), (x - sx * 0.002, y + 0.0004, z + 0.008)],
                   [0.0030, 0.0042, 0.0006], nrm, 2, n=4)
    stages = []
    for st, zc in enumerate((0.026, 0.0, -0.026)):
        sm = Mesh()
        pts = []
        for t in np.linspace(0.0, 1.0, 14):
            x = -0.050 + 0.100 * t
            pts.append((x, -0.0050 + 0.0025 * math.sin(t * 9.0 + st), zc + 0.003 * math.sin(t * 5.0 + st * 2.0)))
        rr = [(0.0032 + 0.0008 * math.sin(i * 1.3 + st), 0.0105 - 0.0015 * abs(math.cos(i * 0.7))) for i in range(14)]
        _tube_x(sm, pts, rr, 1, n_seg=10, flute=0.10, freq=7)
        stages.append((f"Bite_{st}", sm, (0.0, 0.0, 0.0), {"stage": st, "edible": "food"}))
    return _export("Bite_BdtDustDevilJerky", m, [
        _mat("#c2a27a", "leather.buckskin", 0.0, 0.68),
        _mat("#5c2a1a", "leather.cuir_bouilli", 0.0, 0.52),
        _mat("#9c2e1a", None, 0.0, 0.86),
        _mat("#161210", None, 0.0, 0.86),
    ], _meta("BF-12 Dust-Devils Sun-Dried Jerky on a Painted Rawhide Wrap", "R", "tool", "wide", PROVISIONS, "BF-12",
             point=[0.044, -0.005, 0.026], edible=EAT),
        stage_nodes=stages, marker_nodes=[("Bite_Pos", (0.044, -0.005, 0.026), {"socket": "Bite_Pos"})])


# ------------------------------------------------------------------------------------------------------------------

BUILDERS: Dict[str, Callable[[], Dict[str, Any]]] = {pid: globals()[f"build_{pid}"] for pid in PROP_IDS}


def build_props(only: Optional[Set[str]] = None) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    for pid in PROP_IDS:
        if only and pid not in only:
            continue
        rec = BUILDERS[pid]()
        assert rec["id"] == pid, (rec["id"], pid)
        out.append(rec)
        print(f"  built {pid}")
    return out
