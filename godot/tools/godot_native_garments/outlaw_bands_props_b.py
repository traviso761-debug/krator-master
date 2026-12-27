"""W4 outlaw band props, part B (BF-13 BF-14 BF-16 BF-17 PF-02 PF-07 PF-08); driven by outlaw_bands_props_native.py.

Frame (as `bandits_screamers_mercs_props_native.build_bandit_props`): the palm at the origin, hafts and blades along +Y,
an edge or hook toward +Z, flat documents in the YZ plane facing +X (`grip: "flat"`), hung tokens below the palm on a
cord. Edibles carry `Bite_0..2` / `Sip_0..2` stage nodes and a `Bite_Pos` marker (cups also `Sip_Pos`).

Lore read from each band's plan:
- BF-13 Goldclaws (`kits/lizardmen/PLAN-GOLDCLAWS.md`): bronze and bone only, no iron, no woven plant cloth; odd counts;
  one deliberate flaw (the leiwen band lacks its seventh tooth); no gold in their art; lacquer, cane, sinew, hide.
- BF-14 Ifrilen (`kits/eastern-abyssal/PLAN-IFRILEN.md`): crimson abyss-lac frills, the red scale tied with knotted red
  rag, the Ostler's stable, Tabisti tin mirrors.
- BF-16 / BF-17 (`core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md`): the Fourth Dynasty's paper banditry (Passes of the Court,
  forged seals; the State's script from `lore/tongues-of-krator.html`, its brush forms `BR`), porcelain; the Halved's
  twin-spear finials with one spear broken off, nitre scraped from the strandlines.
- PF-02 Tei Lete (`kits/islanders/PLAN-SEA-ROVERS.md`): the White Moon with a red tail under it; iron tools are the prize.
- PF-07 Lake Reavers (`kits/highlands/PLAN-LAKE-REAVERS.md`): bronze because the soda lake eats iron, lye-bleached wood,
  a white fir over a bronze oar on lye-grey, Torva's eleven seasons.
- PF-08 Bargewreckers (`kits/highlands/PLAN-BARGEWRECKERS.md`): tarred poles, Republic iron, basalt net weights, Brann's
  disc turned down and up again.
"""
from __future__ import annotations

import json
import math
from typing import Any, Callable, Dict, List, Optional, Sequence, Set, Tuple

import numpy as np

import bandits_screamers_mercs_props_native as bsm

PROP_IDS: List[str] = [
    "bdt_lf_bronze_dagger_axe",
    "bdt_lf_bone_spear",
    "bdt_lf_oracle_bone",
    "bdt_ifr_lizard_lance",
    "bdt_ifr_riding_goad",
    "bdt_ifr_red_lacquer_scale",
    "Bite_BdtIfrilenLizardEgg",
    "bdt_fdy_struck_seal_sword",
    "bdt_fdy_forged_pass",
    "Sip_BdtFourthDynastyPorcelainTea",
    "bdt_khv_halved_crescent_spear",
    "bdt_khv_halved_finial_charm",
    "bdt_khv_nitre_twist",
    "bdt_kr_kris",
    "bdt_kr_boarding_axe",
    "bdt_kr_white_moon_shell",
    "Bite_BdtTeiLeteDriedFish",
    "bdt_lr_bronze_oar",
    "bdt_lr_lye_hook",
    "bdt_lr_oar_badge",
    "Bite_BdtLakeReaverSmokedFish",
    "bdt_bw_barge_hook",
    "bdt_bw_weighted_net",
    "Bite_BdtBargewreckerEel",
]

Mesh = bsm.gnat.NativePropMesh
V3 = Tuple[float, float, float]

PEOPLE = {"people": "bandits", "culture_label": "Bandits & Outlaws"}
ARMS, TOKENS, LOOT, FOOD = "Outlaw Arms", "Outlaw Tokens", "Outlaw Loot", "Outlaw Provisions"
EAT = {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]}
DRINK = {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]}

_KINDS: Optional[Set[str]] = None


def _known_kinds() -> Set[str]:
    global _KINDS
    if _KINDS is None:
        data = json.loads((bsm.GODOT_CHAR_DIR / "godot_native_props.json").read_text(encoding="utf-8"))
        _KINDS = {str(r.get("kind")) for r in data["props"] if r.get("kind")}
    return _KINDS


# ------------------------------------------------------------------------------------------------ geometry helpers


def _tris(mesh: Mesh) -> int:
    return int(sum(len(t) for t in mesh.T))


def _bounds(meshes: Sequence[Mesh], offsets: Sequence[V3]) -> Tuple[np.ndarray, np.ndarray]:
    pts = [np.concatenate(m.P, axis=0) + np.asarray(o, np.float32) for m, o in zip(meshes, offsets) if m.P]
    allp = np.concatenate(pts, axis=0)
    return allp.min(axis=0), allp.max(axis=0)


def _lathe(m: Mesh, prof: Sequence[Tuple[float, float]], slot: int, n: int = 20, **kw: Any) -> None:
    bsm._add_lathe_y(m, prof, n_seg=n, mat_slot=slot, **kw)


def _tube(m: Mesh, pts: Sequence[V3], radii: Sequence[Tuple[float, float]], slot: int, n: int = 12, **kw: Any) -> None:
    bsm._add_swept_tube(m, pts, radii, mat_slot=slot, n_seg=n, **kw)


def _helix_y(m: Mesh, y0: float, y1: float, r: float, turns: float, cord: float, slot: int,
             sxz: Tuple[float, float] = (1.0, 1.0), per_turn: int = 7) -> None:
    steps = max(12, int(turns * per_turn))
    w = 2.0 * math.pi * turns
    bsm._add_helical_cord(m, lambda t: (math.cos(t * w) * r * sxz[0], y0 + (y1 - y0) * t, math.sin(t * w) * r * sxz[1]), steps, cord, slot,
                          n_seg=6 if per_turn >= 6 else 5)


def _ribbon(m: Mesh, pts: Sequence[Tuple[float, float]], half_w: Any, origin: V3, ax_u: V3, ax_v: V3, slot: int) -> None:
    """A flat strip along a 2D polyline on the plane origin + u*U + v*V; it faces U x V."""
    p2 = np.asarray(pts, dtype=np.float64)
    keep = [0] + [i for i in range(1, len(p2)) if np.linalg.norm(p2[i] - p2[i - 1]) > 1e-7]
    p2 = p2[keep]
    n = len(p2)
    if n < 2:
        return
    hw = np.broadcast_to(np.asarray(half_w, dtype=np.float64), (n,))
    o, u, v = (np.asarray(a, dtype=np.float64) for a in (origin, ax_u, ax_v))
    grid = np.zeros((n, 2, 3), dtype=np.float32)
    uvs = np.zeros((n, 2, 2), dtype=np.float32)
    for i in range(n):
        miter = 1.0
        if i == 0:
            t = p2[1] - p2[0]
        elif i == n - 1:
            t = p2[-1] - p2[-2]
        else:
            t0 = (p2[i] - p2[i - 1]) / np.linalg.norm(p2[i] - p2[i - 1])
            t1 = (p2[i + 1] - p2[i]) / np.linalg.norm(p2[i + 1] - p2[i])
            t = t0 + t1
            if np.linalg.norm(t) < 1e-6:
                t = t1
            miter = 1.0 / max(0.55, float(np.dot(t / np.linalg.norm(t), t1)))
        t = t / max(float(np.linalg.norm(t)), 1e-9)
        s = np.array([-t[1], t[0]])
        for j, sg in enumerate((-1.0, 1.0)):
            q = p2[i] + sg * s * hw[i] * miter
            grid[i, j] = o + u * q[0] + v * q[1]
            uvs[i, j] = (float(j), i / float(n - 1))
    m._append_grid(grid, uvs, slot)


def _patch(m: Mesh, center: V3, ax_a: V3, ax_b: V3, ra: float, rb: float, slot: int, n: int = 16, dome: float = 0.0) -> None:
    """A filled ellipse at center spanned by A (ra) and B (rb); it faces A x B, domed by `dome` metres."""
    c, a, b = (np.asarray(x, dtype=np.float64) for x in (center, ax_a, ax_b))
    nn = np.cross(a, b)
    rings = (0.0, 0.45, 0.8, 1.0)
    grid = np.zeros((len(rings), n + 1, 3), dtype=np.float32)
    uvs = np.zeros((len(rings), n + 1, 2), dtype=np.float32)
    for i, r in enumerate(rings):
        for j in range(n + 1):
            ang = 2.0 * math.pi * (j % n) / n
            grid[i, j] = c + a * (ra * r * math.cos(ang)) + b * (rb * r * math.sin(ang)) + nn * (dome * (1.0 - r * r))
            uvs[i, j] = (0.5 + 0.5 * r * math.cos(ang), 0.5 + 0.5 * r * math.sin(ang))
    m._append_grid(grid, uvs, slot)


def _disc_z(m: Mesh, center: V3, r: float, thick: float, slot: int, n: int = 22, scale_xy: Tuple[float, float] = (1.0, 1.0)) -> None:
    """A thin lens-edged disc facing +Z (its back at center.z - thick/2)."""
    h = thick * 0.5
    bsm._add_lathe_z(m, [(-h, 0.0008), (-h, r * 0.92), (0.0, r), (h, r * 0.92), (h, 0.0008)], n_seg=n, mat_slot=slot,
                     offset=center, scale_xy=scale_xy)


def _resample(pts: Sequence[Tuple[float, float]], n: int) -> List[Tuple[float, float]]:
    p = np.asarray(pts, dtype=np.float64)
    seg = np.linalg.norm(np.diff(p, axis=0), axis=1)
    cum = np.concatenate([[0.0], np.cumsum(seg)])
    if cum[-1] < 1e-9:
        return [tuple(p[0]), tuple(p[-1])]
    out = []
    for d in np.linspace(0.0, cum[-1], n):
        k = min(int(np.searchsorted(cum, d, side="right")) - 1, len(seg) - 1)
        f = 0.0 if seg[k] < 1e-12 else (d - cum[k]) / seg[k]
        out.append(tuple(p[k] + (p[k + 1] - p[k]) * f))
    return out


# The State's signs in their brush forms, copied from `lore/tongues-of-krator.html` (`BR`, a 40 x 40 box, y down):
# L a pressed stroke, S a sweep that tapers, D a dot.
ET_BRUSH: Dict[str, List[Tuple[str, List[int]]]] = {
    "power": [("L", [13, 10, 6, 22, 12, 33, 20, 35, 28, 33, 34, 22, 27, 10]), ("L", [20, 3, 20, 20])],
    "paper": [("L", [9, 4, 9, 36]), ("L", [9, 4, 26, 4, 31, 9, 31, 36]), ("L", [14, 14, 26, 14]), ("L", [14, 21, 26, 21]), ("L", [14, 28, 22, 28])],
    "gate": [("L", [8, 4, 8, 36]), ("L", [8, 4, 25, 4, 25, 36]), ("L", [13, 20, 35, 20]), ("S", [29, 13, 35, 20, 28, 28])],
    "go": [("L", [5, 20, 32, 20]), ("L", [24, 10, 34, 20, 24, 30])],
    "road": [("S", [16, 4, 6, 36]), ("S", [24, 4, 34, 36]), ("D", [19, 8, 21, 12]), ("D", [19, 18, 21, 23]), ("D", [19, 29, 21, 34])],
    "cart": [("L", [4, 12, 32, 12]), ("L", [5, 12, 9, 25, 28, 25, 31, 12]), ("D", [11, 29, 13, 33]), ("D", [25, 29, 27, 33]), ("S", [32, 12, 37, 5])],
    "market": [("L", [5, 13, 33, 13]), ("S", [27, 7, 34, 13]), ("L", [35, 27, 7, 27]), ("S", [13, 33, 6, 27])],
    "coin": [("L", [6, 6, 6, 34]), ("L", [6, 6, 34, 6, 34, 34]), ("L", [6, 34, 34, 34]), ("L", [15, 15, 15, 25]), ("L", [15, 15, 25, 15, 25, 25]), ("L", [15, 25, 25, 25])],
    "seal": [("L", [13, 17, 13, 9, 20, 4, 27, 9, 27, 17]), ("L", [9, 17, 9, 35]), ("L", [9, 17, 31, 17, 31, 35]), ("L", [9, 35, 31, 35]), ("D", [19, 25, 21, 28])],
}


def _et_sign(m: Mesh, name: str, cu: float, cv: float, size: float, origin: V3, ax_u: V3, ax_v: V3, slot: int) -> None:
    k = size / 40.0
    for kind, a in ET_BRUSH[name]:
        pts = [(cu + (a[i] - 20.0) * k, cv + (20.0 - a[i + 1]) * k) for i in range(0, len(a), 2)]
        if kind == "L":
            _ribbon(m, pts, 1.25 * k, origin, ax_u, ax_v, slot)
        elif kind == "S":
            rs = _resample(pts, 9)
            _ribbon(m, rs, np.linspace(1.45 * k, 0.3 * k, len(rs)), origin, ax_u, ax_v, slot)
        else:
            rs = _resample(pts, 4)
            _ribbon(m, rs, np.array([1.2, 1.7, 1.5, 0.7]) * k, origin, ax_u, ax_v, slot)


def _hang_cord(m: Mesh, y_hole: float, slot: int, z: float = 0.0) -> None:
    """The token's cord: a loop over the palm and two strands down to a hole at y_hole."""
    _tube(m, [(-0.022, -0.005, 0.0), (0.0, 0.022, 0.0), (0.022, -0.005, 0.0)], [(0.004, 0.004)] * 3, slot, n=8, cap_ends=False)
    for sg in (-1.0, 1.0):
        _tube(m, [(sg * 0.022, -0.005, 0.0), (sg * 0.010, y_hole * 0.6, z * 0.5), (sg * 0.002, y_hole, z)], [(0.0032, 0.0032)] * 3, slot, n=6)


def _profile(ys: Sequence[float], rs: Sequence[float], y0: float, y1: float, n: int = 6) -> List[Tuple[float, float]]:
    """A closed lathe profile of r(y) between y0 and y1 (axis to axis)."""
    yy = np.linspace(y0, y1, n)
    rr = np.interp(yy, ys, rs)
    return [(y0, 0.0008)] + [(float(a), float(b)) for a, b in zip(yy, rr)] + [(y1, 0.0008)]


# ------------------------------------------------------------------------------------------------ export


def _export(pid: str, m: Mesh, slots: List[Dict[str, Any]], meta: Dict[str, Any],
            stages: Optional[List[Tuple[str, Mesh, V3, Dict[str, Any]]]] = None,
            markers: Optional[List[Tuple[str, V3, Dict[str, Any]]]] = None) -> Dict[str, Any]:
    assert meta["kind"] in _known_kinds(), f"{pid}: kind {meta['kind']} is not used in godot_native_props.json"
    for s in slots:
        lib_id, pat = s.get("library"), s.get("pattern")
        assert not lib_id or (bsm.LIBRARY_ROOT / lib_id).is_dir(), f"{pid}: no library {lib_id}"
        assert not pat or (bsm.PATTERNS_ROOT / pat / "albedo.jpg").is_file() or (bsm.PATTERNS_ROOT / pat / "albedo.png").is_file(), f"{pid}: no pattern {pat}"
    if pid.startswith("bdt_lf_"):
        # The Goldclaws' law: bronze and bone only. Metal only where it is bronze; no woven plant cloth or cord.
        for s in slots:
            lib_id = str(s.get("library", ""))
            if float(s.get("metallic", 0.0)) > 0.5:
                assert "bronze" in lib_id, f"{pid}: metallic slot {lib_id or s['color']} is not bronze"
            assert not lib_id.startswith(("cloth.", "fibre.")), f"{pid}: woven plant cloth {lib_id}"
    if pid.startswith(("Bite_", "Sip_")):
        pre = pid.split("_")[0] + "_"
        assert stages and [s[0] for s in stages] == [f"{pre}{i}" for i in range(3)], f"{pid}: stages"
        assert markers and any(mk[0] == "Bite_Pos" for mk in markers), f"{pid}: Bite_Pos"
    rec_meta = dict(meta)
    rec_meta.update(PEOPLE)
    rec = bsm._export_prop_glb(pid, m, slots, rec_meta, stage_nodes=stages, marker_nodes=markers)

    meshes, offs = [m], [(0.0, 0.0, 0.0)]
    for st in stages or []:
        meshes.append(st[1])
        offs.append(st[2])
    lo, hi = _bounds(meshes, offs)
    ext = hi - lo
    tris = sum(_tris(x) for x in meshes)
    # The palm must sit on or by the object, and nothing may run off past a long polearm.
    slack = 0.06
    assert np.all(lo <= slack) and np.all(hi >= -slack), f"{pid}: palm origin is off the prop, bounds {lo} {hi}"
    assert float(ext.max()) < 3.6, f"{pid}: {ext.max():.2f} m long"
    assert tris < 12000, f"{pid}: {tris} tris"
    print(f"    {pid:<36} {tris:5d} tris  bounds x[{lo[0]:+.3f},{hi[0]:+.3f}] y[{lo[1]:+.3f},{hi[1]:+.3f}] z[{lo[2]:+.3f},{hi[2]:+.3f}]")
    return rec


# ------------------------------------------------------------------------------------------------ BF-13 the Goldclaws


def _lf_bronze_dagger_axe() -> Dict[str, Any]:
    """The Recurrent Interdictor's ge: a cast-bronze dagger-axe lashed through an oval lacquered haft."""
    m = Mesh()
    oval = (0.85, 1.12)
    _lathe(m, [(-0.60, 0.004), (-0.595, 0.0160), (-0.2, 0.0165), (0.5, 0.0170), (0.92, 0.0160), (0.925, 0.004)], 0, n=18, scale_xz=oval)
    # Hide grips for both hands
    for y0, y1 in ((-0.24, 0.20), (0.30, 0.56)):
        _lathe(m, [(y0, 0.0160), (y0 + 0.008, 0.0182), (y1 - 0.008, 0.0182), (y1, 0.0160)], 4, n=18, scale_xz=oval)
    # Bronze butt cap (zun) and top cap
    _lathe(m, [(-0.70, 0.0015), (-0.69, 0.006), (-0.66, 0.012), (-0.615, 0.0175), (-0.585, 0.0190), (-0.575, 0.0172)], 1, n=18, scale_xz=oval)
    _lathe(m, [(0.905, 0.0172), (0.915, 0.0195), (0.94, 0.0168), (0.962, 0.008), (0.968, 0.0015)], 1, n=18, scale_xz=oval)
    for y in (-0.60, -0.575):
        bsm._add_ring_xz(m, (0.0, y, 0.0), 0.0192, 0.0016, mat_slot=2, n_u=20, n_v=6)
    # The blade (yuan) projecting +Z, its tip drooping a little
    yb = 0.862
    _tube(m, [(0.0, yb, 0.0), (0.0, yb + 0.004, 0.06), (0.0, yb, 0.13), (0.0, yb - 0.012, 0.20), (0.0, yb - 0.027, 0.255)],
          [(0.0055, 0.028), (0.0050, 0.026), (0.0042, 0.022), (0.0030, 0.016), (0.0010, 0.004)], 1, n=12)
    # The hu: the blade's lower edge carried down the haft's front
    _tube(m, [(0.0, yb + 0.006, 0.030), (0.0, 0.80, 0.034), (0.0, 0.745, 0.032), (0.0, 0.712, 0.024)],
          [(0.0050, 0.016), (0.0045, 0.014), (0.0040, 0.011), (0.0025, 0.004)], 1, n=10)
    # The nei (tang) through the haft and its cast end
    _tube(m, [(0.0, yb + 0.002, -0.004), (0.0, yb + 0.004, -0.05), (0.0, yb + 0.006, -0.082)],
          [(0.0040, 0.012), (0.0040, 0.011), (0.0045, 0.013)], 1, n=10)
    m.add_box((0.0, yb + 0.006, -0.088), (0.0062, 0.016, 0.007), mat_slot=2)
    # The leiwen band cast on both faces: nine teeth, the seventh missing (the flaw the same mind casts in every body)
    for sx in (-1.0, 1.0):
        xf = sx * 0.0051
        m.add_box((xf, yb + 0.0105, 0.068), (0.0008, 0.0010, 0.046), mat_slot=2)
        m.add_box((xf, yb - 0.0085, 0.068), (0.0008, 0.0010, 0.046), mat_slot=2)
        for k in range(9):
            if k == 6:
                continue
            zk = 0.027 + k * 0.0095
            sgn = 1.0 if k % 2 == 0 else -1.0
            m.add_box((xf, yb + 0.001, zk), (0.0008, 0.0062, 0.0011), mat_slot=2)
            m.add_box((xf, yb + 0.001 + sgn * 0.0052, zk + 0.0032), (0.0008, 0.0011, 0.0032), mat_slot=2)
    # Sinew lashing above and below the blade
    _helix_y(m, 0.83, 0.85, 0.0178, 5, 0.0018, 3, sxz=oval)
    _helix_y(m, 0.878, 0.900, 0.0176, 5, 0.0018, 3, sxz=oval)
    _helix_y(m, 0.70, 0.725, 0.0182, 5, 0.0018, 3, sxz=oval)
    return _export("bdt_lf_bronze_dagger_axe", m, [
        {"color": "#3a1712", "metallic": 0.0, "roughness": 0.30, "library": "wood.lacquer", "relief": ""},
        {"color": "#b8843c", "metallic": 0.92, "roughness": 0.30, "library": "metal.bronze.cast"},
        {"color": "#8e7440", "metallic": 0.80, "roughness": 0.42, "library": "metal.bronze.verdigris", "pattern": "lizardmen/leiwen", "pat_mix": 0.40},
        {"color": "#c9b48a", "metallic": 0.0, "roughness": 0.55, "library": "hide.gut", "relief": ""},
        {"color": "#4a5638", "metallic": 0.0, "roughness": 0.60, "library": "leather.reptile.scute"},
    ], {
        "label": "BF-13 Goldclaws Cast-Bronze Dagger-Axe, the Leiwen Band Lacking One Tooth",
        "hand": "R", "kind": "axe", "grip": "fist",
        "support": [0.0, 0.30, 0.0, 0.0, 0.56, 0.0],
        "blade": [0.70, 0.97],
        "subset": ARMS, "band": "BF-13", "hero": "the Recurrent Interdictor",
    })


def _lf_bone_spear() -> Dict[str, Any]:
    """A long cane spear with a ground bone point, sinew-lashed under one bronze collar."""
    m = Mesh()
    _lathe(m, [(-0.95, 0.004), (-0.945, 0.0145), (0.4, 0.0140), (1.01, 0.0132), (1.015, 0.004)], 0, n=16)
    for y in (-0.78, -0.46, 0.18, 0.50, 0.82):
        bsm._add_ring_xz(m, (0.0, y, 0.0), 0.0142, 0.0022, mat_slot=0, n_u=16, n_v=6)
    # Bone butt spike
    _lathe(m, [(-1.035, 0.0012), (-1.01, 0.006), (-0.975, 0.0115), (-0.95, 0.0150), (-0.94, 0.0146)], 1, n=16)
    # The ground bone point and its two back-barbs
    _tube(m, [(0.0, 0.97, 0.0), (0.0, 1.04, 0.0), (0.0, 1.12, 0.0), (0.0, 1.24, 0.0), (0.0, 1.33, 0.0), (0.0, 1.395, 0.0)],
          [(0.0105, 0.012), (0.0085, 0.020), (0.0072, 0.026), (0.0060, 0.022), (0.0040, 0.012), (0.0012, 0.002)], 1, n=12)
    for sg in (-1.0, 1.0):
        _tube(m, [(0.0, 1.125, sg * 0.022), (0.0, 1.10, sg * 0.032), (0.0, 1.078, sg * 0.038)],
              [(0.0040, 0.0040), (0.0030, 0.0030), (0.0008, 0.0008)], 1, n=8)
    _helix_y(m, 0.955, 1.06, 0.0150, 11, 0.0019, 2)
    _lathe(m, [(0.932, 0.0138), (0.936, 0.0165), (0.952, 0.0168), (0.956, 0.0140)], 3, n=16)
    # Hide grip wraps
    for y0, y1 in ((-0.13, 0.15), (0.36, 0.62)):
        _lathe(m, [(y0, 0.0140), (y0 + 0.006, 0.0160), (y1 - 0.006, 0.0160), (y1, 0.0140)], 4, n=16)
    return _export("bdt_lf_bone_spear", m, [
        {"color": "#b39560", "metallic": 0.0, "roughness": 0.52, "library": "bark.bamboo.bored"},
        {"color": "#ddd0b0", "metallic": 0.0, "roughness": 0.40, "library": "bone.ossuary", "relief": ""},
        {"color": "#c4ad80", "metallic": 0.0, "roughness": 0.55, "library": "hide.gut", "relief": ""},
        {"color": "#b07a38", "metallic": 0.90, "roughness": 0.32, "library": "metal.bronze.cast"},
        {"color": "#4a5638", "metallic": 0.0, "roughness": 0.60, "library": "leather.reptile.scute"},
    ], {
        "label": "BF-13 Goldclaws Cane Spear with a Ground Bone Point",
        "hand": "R", "kind": "spear", "grip": "fist",
        "support": [0.0, 0.36, 0.0, 0.0, 0.62, 0.0],
        "blade": [0.97, 1.40],
        "subset": ARMS, "band": "BF-13",
    })


def _lf_oracle_bone() -> Dict[str, Any]:
    """The Tally-Bone's message: a scraped scapula, seven drilled hollows on its back, heat cracks on its face; no writing."""
    m = Mesh()
    ys = [-0.040, -0.022, 0.000, 0.035, 0.085, 0.135, 0.175, 0.200, 0.212]
    rns = [0.0110, 0.0115, 0.0070, 0.0058, 0.0052, 0.0048, 0.0045, 0.0040, 0.0030]
    rbs = [0.0130, 0.0175, 0.0140, 0.0260, 0.0420, 0.0540, 0.0600, 0.0560, 0.0420]
    zc = [0.0, 0.0, 0.0, 0.002, 0.005, 0.008, 0.010, 0.011, 0.011]
    _tube(m, [(0.0, y, z) for y, z in zip(ys, zc)], list(zip(rns, rbs)), 0, n=22)
    # The thick axillary border along one edge
    edge = [(0.0, y, z - rb * 0.90) for y, z, rb in zip(ys[3:8], zc[3:8], rbs[3:8])]
    _tube(m, edge, [(0.0062, 0.0040)] * len(edge), 0, n=8)

    def face_x(y: float, z: float) -> float:
        rn, rb, c = np.interp(y, ys, rns), np.interp(y, ys, rbs), np.interp(y, ys, zc)
        return float(rn * math.sqrt(max(0.0, 1.0 - ((z - c) / rb) ** 2)))

    holes = [(0.058, -0.010), (0.058, 0.015), (0.098, -0.018), (0.098, 0.020), (0.138, -0.022), (0.138, 0.026), (0.176, 0.006)]
    for k, (y, z) in enumerate(holes):
        xf = face_x(y, z)
        # The drilled oval hollow (zuan) and its round chisel pit (zao) on the back, charred
        _patch(m, (-xf - 0.0003, y, z), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0), 0.0042, 0.0072, 1, n=14)
        _patch(m, (-xf - 0.0003, y - 0.001, z + 0.0068), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0), 0.0030, 0.0030, 1, n=10)
        # On the face: the scorch and the crack it raised, an upright stroke and one branch
        _patch(m, (xf + 0.0002, y, z), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 0.0100, 0.0070, 2, n=14)
        sg = 1.0 if k % 2 else -1.0
        org = (xf + 0.0007, 0.0, 0.0)
        _ribbon(m, [(y - 0.012, z + 0.0006), (y - 0.006, z - 0.0005), (y, z + 0.0004), (y + 0.006, z - 0.0004), (y + 0.012, z + 0.0005)],
                np.array([0.0002, 0.0006, 0.0007, 0.0005, 0.0002]), org, (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 3)
        _ribbon(m, [(y + 0.0005, z), (y + 0.004, z + sg * 0.005), (y + 0.006, z + sg * 0.010)],
                np.array([0.0006, 0.0004, 0.00015]), org, (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 3)
    return _export("bdt_lf_oracle_bone", m, [
        {"color": "#d9cba6", "metallic": 0.0, "roughness": 0.52, "library": "bone.ossuary", "relief": ""},
        {"color": "#1e130b", "metallic": 0.0, "roughness": 0.86, "library": "bark.char", "relief": ""},
        {"color": "#7a5230", "metallic": 0.0, "roughness": 0.72, "relief": ""},
        {"color": "#120b07", "metallic": 0.0, "roughness": 0.80, "relief": ""},
    ], {
        "label": "BF-13 Goldclaws Scorched Oracle Bone, Left Face Down",
        "hand": "L", "kind": "tool", "grip": "fist",
        "upright": [0, 1, 0],
        "subset": TOKENS, "band": "BF-13",
    })


# ------------------------------------------------------------------------------------------------ BF-14 the Ifrilen


def _ifr_lizard_lance() -> Dict[str, Any]:
    m = Mesh()
    _lathe(m, [(-1.05, 0.004), (-1.045, 0.0165), (-0.3, 0.0190), (0.25, 0.0210), (1.2, 0.0170), (1.94, 0.0130), (1.945, 0.004)], 0, n=16)
    for y in (-0.80, -0.55, 0.48, 0.92, 1.36, 1.62):
        r = float(np.interp(y, [-1.05, -0.3, 0.25, 1.2, 1.94], [0.0165, 0.019, 0.021, 0.017, 0.013]))
        _lathe(m, [(y - 0.012, r), (y - 0.009, r + 0.0018), (y + 0.009, r + 0.0018), (y + 0.012, r)], 1, n=16)
    # Brass butt weight, leather grip, tin vamplate over the hand
    _lathe(m, [(-1.12, 0.0015), (-1.11, 0.010), (-1.08, 0.021), (-1.05, 0.0205), (-1.035, 0.0170)], 2, n=16)
    _lathe(m, [(-0.11, 0.0205), (-0.10, 0.0228), (0.075, 0.0232), (0.085, 0.0210)], 3, n=16)
    _lathe(m, [(0.082, 0.0215), (0.088, 0.064), (0.100, 0.066), (0.110, 0.058), (0.160, 0.032), (0.205, 0.0215)], 2, n=24)
    # Socket and leaf head of salvage steel
    _lathe(m, [(1.90, 0.0135), (1.915, 0.0155), (1.99, 0.0120), (2.01, 0.0100)], 4, n=14)
    _tube(m, [(0.0, 2.0, 0.0), (0.0, 2.07, 0.0), (0.0, 2.15, 0.0), (0.0, 2.24, 0.0), (0.0, 2.30, 0.0)],
          [(0.0090, 0.010), (0.0070, 0.026), (0.0055, 0.028), (0.0035, 0.015), (0.0010, 0.002)], 4, n=10)
    # The crimson frill: a lacquered hide fan on five black ribs, trailing behind the shaft
    hub_y, rad, t0, t1, n_r = 1.86, 0.16, math.radians(200.0), math.radians(300.0), 5
    cols = 25
    grid = np.zeros((4, cols + 1, 3), dtype=np.float32)
    uvs = np.zeros((4, cols + 1, 2), dtype=np.float32)
    for j in range(cols + 1):
        th = t0 + (t1 - t0) * j / cols
        ph = (j / cols) * (n_r - 1)
        edge = rad * (0.84 + 0.16 * abs(math.cos(math.pi * ph)))
        for i, f in enumerate((0.12, 0.45, 0.80, 1.0)):
            r = 0.018 + (edge - 0.018) * f
            grid[i, j] = (0.0, hub_y + r * math.cos(th), r * math.sin(th))
            uvs[i, j] = (j / cols, f)
    m._append_grid(grid, uvs, 5)
    for k in range(n_r):
        th = t0 + (t1 - t0) * k / (n_r - 1)
        _tube(m, [(0.0, hub_y, 0.0), (0.0, hub_y + rad * math.cos(th), rad * math.sin(th))], [(0.0030, 0.0030), (0.0012, 0.0012)], 1, n=6)
    _lathe(m, [(hub_y - 0.03, 0.0145), (hub_y - 0.025, 0.0175), (hub_y + 0.025, 0.0175), (hub_y + 0.03, 0.0145)], 1, n=16)
    return _export("bdt_ifr_lizard_lance", m, [
        {"color": "#8e1a14", "metallic": 0.0, "roughness": 0.26, "library": "wood.lacquer.crimson", "relief": ""},
        {"color": "#141010", "metallic": 0.0, "roughness": 0.30, "library": "wood.lacquer", "relief": ""},
        {"color": "#b8bcc0", "metallic": 0.88, "roughness": 0.30, "library": "metal.tin.patchwork", "pattern": "tabisti/tin-mirror-tizerzai", "pat_mix": 0.30},
        {"color": "#5a1c12", "metallic": 0.0, "roughness": 0.58, "library": "leather.buckskin"},
        {"color": "#8a9096", "metallic": 0.90, "roughness": 0.32, "library": "metal.steel.hammered"},
        {"color": "#b01e16", "metallic": 0.02, "roughness": 0.22, "library": "skin.reptile.scutes", "relief": "salamander_scute"},
    ], {
        "label": "BF-14 Ifrilen Crimson-Frilled Lizard Lance",
        "hand": "R", "kind": "spear", "grip": "fist",
        "blade": [1.99, 2.30],
        "subset": ARMS, "band": "BF-14",
    })


def _ifr_riding_goad() -> Dict[str, Any]:
    """The Ostler's goad: an abyss-lac staff with a brass hook and point, a tin mirror, a red scale on a red rag."""
    m = Mesh()
    _lathe(m, [(-0.42, 0.003), (-0.415, 0.0140), (0.0, 0.0150), (0.45, 0.0130), (0.52, 0.0125), (0.525, 0.003)], 0, n=16)
    for y in (0.18, 0.30, 0.40):
        bsm._add_ring_xz(m, (0.0, y, 0.0), 0.0140, 0.0030, mat_slot=0, n_u=16, n_v=6)
    _lathe(m, [(-0.44, 0.0015), (-0.435, 0.010), (-0.42, 0.0158), (-0.395, 0.0156), (-0.39, 0.0140)], 1, n=16)
    _lathe(m, [(0.49, 0.0128), (0.495, 0.0150), (0.545, 0.0140), (0.56, 0.0100)], 1, n=16)
    _lathe(m, [(-0.12, 0.0150), (-0.114, 0.0168), (0.094, 0.0165), (0.10, 0.0148)], 4, n=16)
    # Point straight up, hook out to +Z and back down
    _tube(m, [(0.0, 0.55, 0.0), (0.0, 0.62, 0.0), (0.0, 0.69, 0.0)], [(0.0060, 0.0060), (0.0045, 0.0045), (0.0012, 0.0012)], 1, n=10)
    _tube(m, [(0.0, 0.548, 0.006), (0.0, 0.58, 0.036), (0.0, 0.567, 0.066), (0.0, 0.532, 0.072), (0.0, 0.508, 0.060)],
          [(0.0058, 0.0058), (0.0052, 0.0052), (0.0045, 0.0045), (0.0038, 0.0038), (0.0030, 0.0030)], 1, n=10)
    _lathe(m, [(0.500, 0.0010), (0.502, 0.0045), (0.510, 0.0050), (0.515, 0.0010)], 1, n=10, offset=(0.0, 0.0, 0.058))
    # The tin signal mirror in a brass bezel across the head
    _tube(m, [(-0.0085, 0.585, -0.004), (0.0085, 0.585, -0.004)], [(0.0150, 0.0150), (0.0150, 0.0150)], 1, n=20)
    for sx in (-1.0, 1.0):
        _patch(m, (sx * 0.0091, 0.585, -0.004), (0.0, 1.0, 0.0) if sx > 0 else (0.0, 0.0, 1.0),
               (0.0, 0.0, 1.0) if sx > 0 else (0.0, 1.0, 0.0), 0.0125, 0.0125, 2, n=18)
    # The red scale tied under the hook by a knotted red rag
    _tube(m, [(0.0, 0.505, 0.060), (0.002, 0.48, 0.062), (0.0, 0.458, 0.063)], [(0.0016, 0.0016)] * 3, 5, n=6)
    bsm._add_lathe_z(m, [(-0.002, 0.0008), (-0.0018, 0.020), (0.0, 0.0215), (0.0035, 0.017), (0.0055, 0.008), (0.006, 0.0008)],
                     n_seg=20, mat_slot=3, offset=(0.0, 0.432, 0.064), scale_xy=(0.78, 1.15))
    for sx, dx in ((1.0, 0.012), (-1.0, -0.009)):
        _ribbon(m, [(0.0, 0.506), (dx * 0.6, 0.485), (dx, 0.452)], np.array([0.0045, 0.004, 0.0028]), (0.0, 0.0, 0.0675),
                (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), 5)
    bsm._add_ring_xz(m, (0.0, -0.475, 0.0), 0.040, 0.0042, mat_slot=4, n_u=22, n_v=6, tilt_x=math.pi * 0.5)
    return _export("bdt_ifr_riding_goad", m, [
        {"color": "#5a1e14", "metallic": 0.0, "roughness": 0.28, "library": "wood.kundal.abysslac", "relief": ""},
        {"color": "#c89a40", "metallic": 0.92, "roughness": 0.26, "library": "metal.brass.burnished"},
        {"color": "#d0d4d8", "metallic": 0.92, "roughness": 0.10, "library": "metal.tin.patchwork", "relief": ""},
        {"color": "#b3201a", "metallic": 0.02, "roughness": 0.18, "library": "skin.reptile.scutes", "relief": "salamander_scute"},
        {"color": "#2a1a12", "metallic": 0.0, "roughness": 0.50, "library": "leather.polished"},
        {"color": "#9a1c16", "metallic": 0.0, "roughness": 0.78, "library": "cloth.cotton.coarse", "relief": ""},
    ], {
        "label": "BF-14 The Ostler's Abyss-Lac Riding Goad with Brass Hook and Tin Mirror",
        "hand": "R", "kind": "mace", "grip": "fist",
        "blade": [0.50, 0.69],
        "subset": ARMS, "band": "BF-14", "hero": "the Ostler",
    })


def _ifr_red_lacquer_scale() -> Dict[str, Any]:
    """The Frill Toll's receipt: a shed riding-lizard scale lacquered crimson, on a cord with knotted red rag."""
    m = Mesh()
    cy = -0.078
    bsm._add_lathe_z(m, [(-0.003, 0.0008), (-0.0028, 0.040), (0.0, 0.042), (0.004, 0.036), (0.007, 0.022), (0.0085, 0.008), (0.009, 0.0008)],
                     n_seg=30, mat_slot=0, offset=(0.0, cy, 0.0), scale_xy=(0.82, 1.15))
    ky = np.linspace(cy - 0.042, cy + 0.040, 9)
    kz = [0.0095 * max(0.0, 1.0 - ((y - cy) / 0.048) ** 2) + 0.0006 for y in ky]
    _tube(m, [(0.0, float(y), float(z)) for y, z in zip(ky, kz)], [(0.0024, 0.0020)] * len(ky), 0, n=8)
    bsm._add_ring_xz(m, (0.0, cy + 0.036, 0.0025), 0.0052, 0.0016, mat_slot=1, n_u=14, n_v=6, tilt_x=math.pi * 0.5)
    _hang_cord(m, cy + 0.036, 1, z=0.003)
    _lathe(m, [(-0.036, 0.0008), (-0.034, 0.0050), (-0.028, 0.0060), (-0.023, 0.0040), (-0.021, 0.0008)], 1, n=10, offset=(0.0, 0.0, 0.004))
    for dx, ln in ((0.016, 0.060), (-0.013, 0.052)):
        _ribbon(m, [(0.0, -0.030), (dx * 0.5, -0.030 - ln * 0.5), (dx, -0.030 - ln)], np.array([0.0055, 0.005, 0.0035]),
                (0.0, 0.0, -0.0045), (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), 2)
    return _export("bdt_ifr_red_lacquer_scale", m, [
        {"color": "#a3160f", "metallic": 0.04, "roughness": 0.16, "library": "skin.reptile.scutes", "relief": "salamander_scute"},
        {"color": "#6a1810", "metallic": 0.0, "roughness": 0.70, "library": "fibre.rope.twist"},
        {"color": "#b3261c", "metallic": 0.0, "roughness": 0.78, "library": "cloth.cotton.coarse", "relief": ""},
    ], {
        "label": "BF-14 Ifrilen Red-Lacquered Frill-Toll Scale on a Knotted Red Rag",
        "hand": "L", "kind": "tool", "grip": "fist",
        "subset": TOKENS, "band": "BF-14",
    })


def _ifr_lizard_egg() -> Dict[str, Any]:
    """An ember-roasted riding-lizard egg (0.75 kg) eaten from the top: the shell cup stays in the palm."""
    m = Mesh()
    yc, ay, r0 = 0.008, 0.066, 0.043

    def r_at(y: float) -> float:
        f = (y - yc) / ay
        return r0 * math.sqrt(max(0.0, 1.0 - f * f)) * (1.0 - 0.06 * f)

    ys = np.linspace(yc - ay, yc + ay, 41)
    rs = [max(0.0008, r_at(float(y))) for y in ys]
    _lathe(m, _profile(ys, rs, yc - ay + 0.0005, -0.032, 6), 0, n=26)
    # A torn shell rim round the base
    bsm._add_ring_xz(m, (0.0, -0.032, 0.0), r_at(-0.032) + 0.0006, 0.0014, mat_slot=0, n_u=26, n_v=5)
    stages = []
    cuts = [(0.040, yc + ay - 0.0005), (0.004, 0.040), (-0.032, 0.004)]
    for k, (y0, y1) in enumerate(cuts):
        sm = Mesh()
        prof = _profile(ys, rs, y0, y1, 6)
        if k > 0:
            prof = prof[:-1] + [(y1, r_at(y1) * 0.94), (y1, 0.0008)]
        _lathe(sm, prof, 0, n=26)
        if k > 0:
            rr = r_at(y1)
            _lathe(sm, [(y1 + 0.0004, rr * 0.92), (y1 + 0.0006, rr * 0.50), (y1 + 0.0007, 0.0008)], 1, n=24)
            _lathe(sm, [(y1 + 0.0008, rr * 0.46), (y1 + 0.0026, rr * 0.30), (y1 + 0.0032, 0.0008)], 2, n=20)
        # Ember scorch on the shell
        _patch(sm, (r_at((y0 + y1) * 0.5) * 1.003 + 0.0003, (y0 + y1) * 0.5, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 0.0065, 0.0045, 3, n=12)
        stages.append((f"Bite_{k}", sm, (0.0, 0.0, 0.0), {"stage": k, "edible": "food"}))
    top = (0.028, 0.057, 0.0)   # the first bite: high on the palm's outer side
    return _export("Bite_BdtIfrilenLizardEgg", m, [
        {"color": "#d8cfb2", "metallic": 0.0, "roughness": 0.62, "library": "organic.husk.dry", "relief": ""},
        {"color": "#ece2c4", "metallic": 0.0, "roughness": 0.50, "relief": ""},
        {"color": "#d8962a", "metallic": 0.0, "roughness": 0.40, "relief": ""},
        {"color": "#8a6a48", "metallic": 0.0, "roughness": 0.85, "library": "bark.char", "relief": ""},
    ], {
        "label": "BF-14 Ifrilen Ember-Roasted Stolen Riding-Lizard Egg",
        "hand": "R", "kind": "food", "grip": "wide",
        "upright": [0, 1, 0], "point": list(top), "edible": EAT,
        "subset": FOOD, "band": "BF-14",
    }, stages=stages, markers=[("Bite_Pos", top, {"socket": "Bite_Pos"})])


# ------------------------------------------------------------------------------------------------ BF-16 the Fourth Dynasty


def _fdy_struck_seal_sword() -> Dict[str, Any]:
    """Aurel Stele's straight sword: its pommel a ministry seal with the face ground off, gilt worn to verdigris."""
    m = Mesh()
    _lathe(m, [(-0.105, 0.0128), (-0.100, 0.0145), (-0.02, 0.0155), (0.055, 0.0145), (0.062, 0.0130)], 0, n=18, scale_xz=(0.85, 1.0))
    bsm._add_helical_cord(m, lambda t: (math.cos(t * 2 * math.pi * 11) * 0.0128, -0.096 + 0.152 * t, math.sin(t * 2 * math.pi * 11) * 0.0150),
                          80, 0.0022, 1, n_seg=6)
    _lathe(m, [(0.058, 0.0138), (0.062, 0.0160), (0.074, 0.0162), (0.078, 0.0140)], 3, n=18, scale_xz=(0.85, 1.0))
    # Guard: a gilt cloud-scroll bar, the Heir's gilt worn through on its faces
    _lathe(m, [(0.074, 0.0100), (0.078, 0.0220), (0.088, 0.0300), (0.098, 0.0240), (0.104, 0.0120)], 2, n=24, scale_xz=(0.60, 1.65))
    for sz in (-1.0, 1.0):
        _lathe(m, [(0.080, 0.0005), (0.082, 0.0060), (0.094, 0.0055), (0.096, 0.0005)], 2, n=12, offset=(0.0, 0.0, sz * 0.050))
        _patch(m, (0.0166, 0.088, sz * 0.022), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 0.0060, 0.0120, 3, n=12)
        _patch(m, (-0.0166, 0.088, sz * 0.022), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0), 0.0120, 0.0060, 3, n=12)
    # Seal-block pommel: verdigris body, gilt frame round the seal face (its sign ground away: struck)
    m.add_box((0.0, -0.128, 0.0), (0.0185, 0.022, 0.0185), mat_slot=3)
    _lathe(m, [(-0.108, 0.0120), (-0.104, 0.0165), (-0.099, 0.0140)], 2, n=16)
    yf = -0.1505
    for (cx, cz, hx, hz) in ((0.0, 0.0165, 0.0185, 0.0022), (0.0, -0.0165, 0.0185, 0.0022), (0.0165, 0.0, 0.0022, 0.0185), (-0.0165, 0.0, 0.0022, 0.0185)):
        m.add_box((cx, yf, cz), (hx, 0.0016, hz), mat_slot=2)
    m.add_box((0.0, yf + 0.0004, 0.0), (0.0128, 0.0010, 0.0128), mat_slot=4)
    for sx in (-1.0, 1.0):
        m.add_box((sx * 0.0190, -0.128, 0.0), (0.0008, 0.018, 0.014), mat_slot=2)
    # Collar and the diamond-section straight blade
    _lathe(m, [(0.102, 0.0110), (0.104, 0.0120), (0.118, 0.0105), (0.122, 0.0080)], 3, n=14, scale_xz=(0.55, 1.75))
    _tube(m, [(0.0, 0.104, 0.0), (0.0, 0.30, 0.0), (0.0, 0.55, 0.0), (0.0, 0.78, 0.0), (0.0, 0.86, 0.0)],
          [(0.0048, 0.020), (0.0045, 0.019), (0.0042, 0.0175), (0.0036, 0.013), (0.0008, 0.0018)], 4, n=4)
    return _export("bdt_fdy_struck_seal_sword", m, [
        {"color": "#1f2a26", "metallic": 0.0, "roughness": 0.50, "library": "leather.shagreen.rayskin"},
        {"color": "#1f3e3a", "metallic": 0.0, "roughness": 0.55, "library": "cloth.silk"},
        {"color": "#b8963e", "metallic": 0.88, "roughness": 0.34, "library": "metal.gilt.leaf"},
        {"color": "#4e8a6e", "metallic": 0.35, "roughness": 0.62, "library": "metal.bronze.verdigris"},
        {"color": "#8a9096", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.hammered"},
    ], {
        "label": "BF-16 Lord Verdigris's Struck Preceptor's Seal-Sword",
        "hand": "R", "kind": "sword", "grip": "fist",
        "blade": [0.104, 0.86],
        "subset": ARMS, "band": "BF-16", "hero": "Aurel Stele",
    })


def _fdy_forged_pass() -> Dict[str, Any]:
    """A Pass of the Court: the State's signs brushed in its own script, the Heir's power sign in gold, a forged seal."""
    m = Mesh()
    hy, hz, th = 0.108, 0.074, 0.0007
    m.add_box((0.0, 0.0, 0.0), (th, hy, hz), mat_slot=0)
    # A board reads left to right (toward -Z as held facing +X), its rows down the sheet
    org = (th + 0.0005, 0.0, 0.0)
    U, V = (0.0, 0.0, -1.0), (0.0, 1.0, 0.0)
    for inset, w in ((0.007, 0.0011), (0.0105, 0.0005)):
        a, b = hz - inset, hy - inset
        _ribbon(m, [(-a, -b), (a, -b), (a, b), (-a, b), (-a, -b + 0.0001)], w, org, U, V, 2)
    s = 0.030
    _et_sign(m, "power", -0.022, 0.066, s, org, U, V, 3)
    _et_sign(m, "paper", 0.022, 0.066, s, org, U, V, 1)
    for k, nm in enumerate(("gate", "go", "road")):
        _et_sign(m, nm, -0.040 + 0.040 * k, 0.020, s, org, U, V, 1)
    for k, nm in enumerate(("cart", "market", "coin")):
        _et_sign(m, nm, -0.040 + 0.040 * k, -0.026, s, org, U, V, 1)
    # Ruo Fen's cut seal, pressed in vermilion: a square frame round the seal sign
    sc = (0.032, -0.074)
    q = 0.020
    _ribbon(m, [(sc[0] - q, sc[1] - q), (sc[0] + q, sc[1] - q), (sc[0] + q, sc[1] + q), (sc[0] - q, sc[1] + q), (sc[0] - q, sc[1] - q + 0.0001)],
            0.0016, org, U, V, 2)
    _et_sign(m, "seal", sc[0], sc[1], 0.030, org, U, V, 2)
    return _export("bdt_fdy_forged_pass", m, [
        {"color": "#efe9d8", "metallic": 0.0, "roughness": 0.74, "library": "paper.parchment", "relief": ""},
        {"color": "#17202b", "metallic": 0.0, "roughness": 0.55, "relief": ""},
        {"color": "#b0352a", "metallic": 0.0, "roughness": 0.50, "relief": ""},
        {"color": "#c9a24a", "metallic": 0.85, "roughness": 0.30, "library": "metal.gilt.leaf", "relief": ""},
    ], {
        "label": "BF-16 Fourth Dynasty Forged Pass of the Court under a Cut Seal",
        "hand": "L", "kind": "tool", "grip": "flat",
        "upright": [1, 0, 0],
        "subset": TOKENS, "band": "BF-16",
    })


def _fdy_porcelain_tea() -> Dict[str, Any]:
    m = Mesh()
    _lathe(m, [(0.008, 0.0008), (0.008, 0.020), (0.010, 0.022), (0.014, 0.021), (0.016, 0.026), (0.030, 0.036), (0.048, 0.041),
               (0.062, 0.0432), (0.0635, 0.0426), (0.063, 0.0405), (0.049, 0.0382), (0.032, 0.0322), (0.019, 0.0220), (0.0175, 0.0008)], 0, n=32)
    _lathe(m, [(0.0545, 0.0424), (0.055, 0.0433), (0.0605, 0.0440), (0.061, 0.0432)], 1, n=32)
    _lathe(m, [(0.0100, 0.0218), (0.0104, 0.0226), (0.0136, 0.0218), (0.0140, 0.0210)], 1, n=32)
    _lathe(m, [(0.031, 0.0362), (0.0316, 0.0368), (0.0396, 0.0393), (0.0402, 0.0388)], 1, n=32)
    # Saucer
    _lathe(m, [(-0.006, 0.0008), (-0.006, 0.030), (-0.002, 0.056), (0.005, 0.066), (0.0068, 0.0656), (0.003, 0.057), (0.0012, 0.030), (0.0010, 0.0008)], 0, n=32)
    _lathe(m, [(0.0048, 0.0642), (0.0056, 0.0662), (0.0066, 0.0664), (0.0070, 0.0650)], 1, n=32)
    stages = []
    for k, (yy, rr) in enumerate(((0.0555, 0.0388), (0.044, 0.0362), (0.030, 0.0310))):
        sm = Mesh()
        _lathe(sm, [(-0.0012, 0.0008), (0.0, rr), (0.0012, 0.0008)], 2, n=28)
        stages.append((f"Sip_{k}", sm, (0.0, yy, 0.0), {"stage": k, "edible": "drink"}))
    rim = (0.033, 0.064, -0.026)   # the rim's outer edge on the drinker's side
    return _export("Sip_BdtFourthDynastyPorcelainTea", m, [
        {"color": "#eef0f1", "metallic": 0.02, "roughness": 0.12, "library": "ceramic.mask.porcelain", "relief": ""},
        {"color": "#1f4c9c", "metallic": 0.02, "roughness": 0.14, "library": "ceramic.glaze", "pattern": "eternian/circuit-maze", "pat_mix": 0.35, "relief": ""},
        {"color": "#7a5a22", "metallic": 0.02, "roughness": 0.06, "relief": ""},
    ], {
        "label": "BF-16 Fourth Dynasty Cobalt-Banded Porcelain Cup of Tea on its Saucer",
        "hand": "R", "kind": "cup", "grip": "wide",
        "upright": [0, 1, 0], "point": list(rim), "edible": DRINK,
        "subset": FOOD, "band": "BF-16",
    }, stages=stages, markers=[("Bite_Pos", rim, {"socket": "Bite_Pos"}), ("Sip_Pos", rim, {"socket": "Sip_Pos"})])


# ------------------------------------------------------------------------------------------------ BF-17 the Halved


def _khv_halved_crescent_spear() -> Dict[str, Any]:
    """Ashkara's spear: the Yonni crescent spear (`msh_yonni_crescent_spear`'s grip and reach) with one horn cut away."""
    m = Mesh()
    _lathe(m, [(-0.70, 0.004), (-0.695, 0.0160), (-0.3, 0.0165), (0.3, 0.0160), (0.70, 0.0145), (0.705, 0.004)], 0, n=16)
    _lathe(m, [(-0.727, 0.0015), (-0.72, 0.008), (-0.70, 0.0165), (-0.665, 0.0172), (-0.66, 0.0158)], 2, n=16)
    for y in (-0.52, -0.22, 0.24, 0.66):
        r = float(np.interp(y, [-0.7, -0.3, 0.3, 0.7], [0.016, 0.0165, 0.016, 0.0145]))
        _lathe(m, [(y - 0.010, r), (y - 0.007, r + 0.0022), (y + 0.007, r + 0.0022), (y + 0.010, r)], 3, n=16)
    for y0, y1 in ((-0.12, 0.12), (0.30, 0.60)):
        _lathe(m, [(y0, 0.0162), (y0 + 0.006, 0.0182), (y1 - 0.006, 0.0182), (y1, 0.0160)], 1, n=16)
    _lathe(m, [(0.69, 0.0150), (0.70, 0.0190), (0.76, 0.0165), (0.805, 0.0130)], 2, n=16)
    # The centre point
    _tube(m, [(0.0, 0.80, 0.0), (0.0, 0.90, 0.0), (0.0, 1.00, 0.0), (0.0, 1.12, 0.0), (0.0, 1.22, 0.0), (0.0, 1.293, 0.0)],
          [(0.0060, 0.012), (0.0060, 0.022), (0.0050, 0.024), (0.0040, 0.017), (0.0025, 0.008), (0.0008, 0.0015)], 4, n=12)
    # The crescent: the +Z horn whole, the -Z horn cut square at its root (the halved finial)
    yc, R = 0.985, 0.165
    ts = np.radians(np.linspace(-24.0, 72.0, 15))
    pts = [(0.0, yc - R * math.cos(t), R * math.sin(t)) for t in ts]
    rad = [(0.0060 - 0.0040 * (abs(t) / math.radians(72.0)), 0.026 - 0.023 * (abs(t) / math.radians(72.0)) ** 1.4) for t in ts]
    _tube(m, pts, rad, 4, n=12)
    # One plum tassel (its twin is gone) from the socket
    _tube(m, [(0.0, 0.745, 0.017), (0.0, 0.72, 0.026), (0.0, 0.69, 0.030)], [(0.0016, 0.0016)] * 3, 5, n=6)
    _lathe(m, [(0.60, 0.0015), (0.61, 0.010), (0.66, 0.0085), (0.686, 0.0050), (0.692, 0.0015)], 5, n=14,
           offset=(0.0, 0.0, 0.030), flute_amp=0.18, flute_freq=9)
    return _export("bdt_khv_halved_crescent_spear", m, [
        {"color": "#22305a", "metallic": 0.0, "roughness": 0.34, "library": "wood.lacquer", "relief": ""},
        {"color": "#4a4a52", "metallic": 0.0, "roughness": 0.55, "library": "leather.polished", "pattern": "yonni/dyad-bronze-slate-scale", "pat_mix": 0.70},
        {"color": "#b07a3a", "metallic": 0.90, "roughness": 0.30, "library": "metal.bronze.cast"},
        {"color": "#b8923c", "metallic": 0.90, "roughness": 0.34, "library": "metal.brass.burnished"},
        {"color": "#9aa0a6", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.hammered"},
        {"color": "#5a2448", "metallic": 0.0, "roughness": 0.50, "library": "cloth.silk"},
    ], {
        "label": "BF-17 Ashkara's Halved Crescent Spear, One Horn Cut Away",
        "hand": "R", "kind": "spear", "grip": "fist",
        "support": [0.0, 0.25, 0.0, 0.0, 0.647, 0.0],
        "blade": [0.80, 1.293],
        "subset": ARMS, "band": "BF-17", "hero": "Ashkara",
    })


def _khv_halved_finial_charm() -> Dict[str, Any]:
    """The Halved's mark in the hand: a little cast twin-spear finial, one spear snapped off at half its length."""
    m = Mesh()
    _lathe(m, [(-0.045, 0.0015), (-0.042, 0.0100), (-0.030, 0.0120), (0.0, 0.0115), (0.020, 0.0120), (0.028, 0.0150), (0.034, 0.0120), (0.037, 0.0015)], 0, n=20)
    for y in (-0.030, 0.020):
        bsm._add_ring_xz(m, (0.0, y, 0.0), 0.0122, 0.0014, mat_slot=0, n_u=18, n_v=5)
    _tube(m, [(0.0, 0.033, 0.002), (0.0, 0.050, 0.007), (0.0, 0.075, 0.014), (0.0, 0.100, 0.021), (0.0, 0.118, 0.025)],
          [(0.0035, 0.0045), (0.0035, 0.0080), (0.0030, 0.0090), (0.0020, 0.0060), (0.0006, 0.0010)], 1, n=10)
    _tube(m, [(0.0, 0.033, -0.002), (0.0, 0.050, -0.007), (0.0, 0.068, -0.012)],
          [(0.0035, 0.0045), (0.0035, 0.0080), (0.0031, 0.0088)], 1, n=10)
    # The jagged break
    m.add_box((0.0, 0.0705, -0.0105), (0.0022, 0.0030, 0.0030), mat_slot=1, bevel=0.0008)
    m.add_box((0.0006, 0.0715, -0.0150), (0.0018, 0.0020, 0.0022), mat_slot=1, bevel=0.0006)
    bsm._add_ring_xz(m, (0.0, -0.078, 0.0), 0.032, 0.0030, mat_slot=2, n_u=22, n_v=6, tilt_x=math.pi * 0.5)
    return _export("bdt_khv_halved_finial_charm", m, [
        {"color": "#b07a3a", "metallic": 0.90, "roughness": 0.30, "library": "metal.bronze.cast"},
        {"color": "#8a7a4a", "metallic": 0.72, "roughness": 0.42, "library": "metal.bronze.verdigris"},
        {"color": "#5a2448", "metallic": 0.0, "roughness": 0.66, "library": "fibre.rope.twist"},
    ], {
        "label": "BF-17 Halved Twin-Spear Finial Charm, One Spear Broken",
        "hand": "L", "kind": "tool", "grip": "fist",
        "upright": [0, 1, 0],
        "subset": TOKENS, "band": "BF-17",
    })


def _khv_nitre_twist() -> Dict[str, Any]:
    """Saltpetre scraped from the strandlines, leached and boiled: a cloth twist of it, crystals at the mouth."""
    m = Mesh()
    _lathe(m, [(-0.046, 0.0015), (-0.043, 0.016), (-0.030, 0.026), (-0.005, 0.028), (0.015, 0.022), (0.028, 0.010), (0.034, 0.0065)], 0, n=24,
           flute_amp=0.10, flute_freq=9)
    _tube(m, [(0.0, 0.033, 0.0), (0.0, 0.045, 0.0), (0.0, 0.058, 0.0)], [(0.0066, 0.0066), (0.0055, 0.0055), (0.0060, 0.0060)], 0, n=12,
          cap_ends=False, flute_amp=0.25, flute_freq=5, twist_rad=9.0)
    _lathe(m, [(0.056, 0.0050), (0.062, 0.0085), (0.070, 0.0140), (0.074, 0.0162), (0.0745, 0.0100)], 0, n=20, flute_amp=0.30, flute_freq=7)
    _helix_y(m, 0.036, 0.046, 0.0068, 4, 0.0016, 1)
    rng = np.random.default_rng(1717)
    for _ in range(19):
        a = rng.uniform(0.0, 2.0 * math.pi)
        r = rng.uniform(0.0, 0.010)
        b = np.array([math.cos(a) * r, 0.070 + rng.uniform(0.0, 0.004), math.sin(a) * r])
        d = np.array([rng.uniform(-0.6, 0.6), 1.0, rng.uniform(-0.6, 0.6)])
        d /= np.linalg.norm(d)
        ln = rng.uniform(0.005, 0.012)
        _tube(m, [tuple(b), tuple(b + d * ln)], [(0.0016, 0.0016), (0.0006, 0.0006)], 2, n=4)
    for _ in range(9):
        a = rng.uniform(0.0, 2.0 * math.pi)
        y = rng.uniform(-0.03, 0.01)
        r = float(np.interp(y, [-0.043, -0.030, -0.005, 0.015], [0.016, 0.026, 0.028, 0.022]))
        m.add_box((math.cos(a) * r, y, math.sin(a) * r), (0.0022, 0.0016, 0.0022), mat_slot=2, bevel=0.0005)
    return _export("bdt_khv_nitre_twist", m, [
        {"color": "#cdbf9e", "metallic": 0.0, "roughness": 0.82, "library": "cloth.cotton.coarse", "relief": ""},
        {"color": "#6a5434", "metallic": 0.0, "roughness": 0.72, "library": "fibre.rope.twist"},
        {"color": "#f2f0e8", "metallic": 0.0, "roughness": 0.30, "library": "mineral.selenite", "relief": ""},
    ], {
        "label": "BF-17 Halved Twist of Boiled Strandline Nitre",
        "hand": "L", "kind": "tool", "grip": "fist",
        "upright": [0, 1, 0],
        "subset": LOOT, "band": "BF-17",
    })


# ------------------------------------------------------------------------------------------------ PF-02 Tei Lete


def _kr_kris() -> Dict[str, Any]:
    """Kapitan Manu'a's kris: seven waves of pamor steel, an asymmetric ganja, a carved hilt with a white-moon inlay."""
    m = Mesh()
    _tube(m, [(0.0, -0.105, -0.004), (0.0, -0.07, -0.006), (0.0, -0.02, -0.004), (0.0, 0.02, 0.0), (0.0, 0.045, 0.002)],
          [(0.0110, 0.0160), (0.0120, 0.0150), (0.0125, 0.0160), (0.0120, 0.0150), (0.0100, 0.0120)], 0, n=14)
    _tube(m, [(0.0, -0.100, -0.004), (0.0, -0.122, 0.010), (0.0, -0.128, 0.030), (0.0, -0.120, 0.040)],
          [(0.0110, 0.0140), (0.0100, 0.0120), (0.0080, 0.0090), (0.0030, 0.0040)], 0, n=12)
    _patch(m, (0.0124, -0.060, -0.005), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0), 0.0060, 0.0060, 4, n=14)
    _patch(m, (-0.0124, -0.060, -0.005), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0), 0.0060, 0.0060, 4, n=14)
    _lathe(m, [(0.040, 0.0110), (0.045, 0.0160), (0.055, 0.0170), (0.062, 0.0130)], 2, n=18)
    # Ganja: the guard, its broad end and hooked point to +Z
    _tube(m, [(0.0, 0.068, -0.018), (0.0, 0.069, 0.0), (0.0, 0.070, 0.024), (0.0, 0.066, 0.046)],
          [(0.0060, 0.0060), (0.0065, 0.0080), (0.0060, 0.0075), (0.0025, 0.0030)], 1, n=10)
    # Seven luk (always odd), the blade widening toward the ganja's side at its root
    ys = np.linspace(0.072, 0.405, 42)
    pts, rad = [], []
    for y in ys:
        f = (y - 0.072) / (0.405 - 0.072)
        wave = 0.0065 * math.sin(math.pi * 7.0 * max(0.0, (y - 0.095) / (0.39 - 0.095))) if y > 0.095 else 0.0
        pts.append((0.0, float(y), wave + 0.006 * (1.0 - f) ** 3))
        rad.append((0.0042 - 0.0032 * f, max(0.0016, 0.020 * (1.0 - f) ** 0.6 * (1.0 - 0.35 * f) + 0.003 * (1.0 - f) ** 4)))
    _tube(m, pts, rad, 1, n=10)
    return _export("bdt_kr_kris", m, [
        {"color": "#5a2e1a", "metallic": 0.0, "roughness": 0.42, "library": "wood.carved.reddish"},
        {"color": "#6e6a66", "metallic": 0.82, "roughness": 0.36, "library": "metal.damascus.forged"},
        {"color": "#c69a40", "metallic": 0.92, "roughness": 0.26, "library": "metal.brass.burnished"},
        {"color": "#6e6a66", "metallic": 0.82, "roughness": 0.36, "library": "metal.damascus.forged"},
        {"color": "#f0ece2", "metallic": 0.04, "roughness": 0.20, "library": "shell.nacre", "relief": ""},
    ], {
        "label": "PF-02 Kapitan Manuʻa's Seven-Wave Pamor Kris",
        "hand": "R", "kind": "dagger", "grip": "fist",
        "blade": [0.072, 0.405],
        "subset": ARMS, "band": "PF-02", "hero": "Kapitan Manuʻa",
    })


def _kr_boarding_axe() -> Dict[str, Any]:
    m = Mesh()
    oval = (0.85, 1.15)
    _lathe(m, [(-0.33, 0.0015), (-0.325, 0.014), (-0.31, 0.0205), (-0.295, 0.0175), (0.0, 0.0165), (0.30, 0.0175), (0.50, 0.0190),
               (0.56, 0.0180), (0.565, 0.004)], 0, n=16, scale_xz=oval)
    # The iron head: eye, bearded blade to +Z, back spike to -Z, langets down the haft
    m.add_box((0.0, 0.50, 0.0), (0.0195, 0.040, 0.0245), mat_slot=1)
    _tube(m, [(0.0, 0.505, 0.015), (0.0, 0.495, 0.060), (0.0, 0.475, 0.100), (0.0, 0.468, 0.122), (0.0, 0.468, 0.128)],
          [(0.0090, 0.028), (0.0060, 0.034), (0.0040, 0.050), (0.0018, 0.060), (0.0006, 0.058)], 1, n=10)
    _tube(m, [(0.0, 0.50, -0.020), (0.0, 0.505, -0.070), (0.0, 0.51, -0.105)], [(0.0090, 0.012), (0.0060, 0.007), (0.0010, 0.001)], 1, n=8)
    for sx in (-1.0, 1.0):
        m.add_box((sx * 0.0155, 0.43, 0.0), (0.0020, 0.060, 0.0080), mat_slot=1)
        for y in (0.39, 0.45):
            m.add_box((sx * 0.0178, y, 0.0), (0.0012, 0.0028, 0.0028), mat_slot=1, bevel=0.0008)
    _helix_y(m, 0.36, 0.405, 0.0182 * 1.08, 7, 0.0022, 2)
    bsm._add_helical_cord(m, lambda t: (math.cos(t * 2 * math.pi * 16) * 0.0150, -0.15 + 0.25 * t, math.sin(t * 2 * math.pi * 16) * 0.0195),
                          96, 0.0024, 2, n_seg=6)
    # The rover's mark on the haft: a white moon with a red tail under it
    _patch(m, (0.0, 0.235, 0.0204), (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), 0.0075, 0.0075, 3, n=16)
    _ribbon(m, [(0.0, 0.226), (0.003, 0.215), (-0.002, 0.204), (0.001, 0.196)], np.array([0.0045, 0.0035, 0.002, 0.0006]),
            (0.0, 0.0, 0.0204), (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), 4)
    bsm._add_ring_xz(m, (0.0, -0.36, 0.0), 0.030, 0.0035, mat_slot=2, n_u=20, n_v=6, tilt_x=math.pi * 0.5)
    return _export("bdt_kr_boarding_axe", m, [
        {"color": "#6a4228", "metallic": 0.0, "roughness": 0.52, "library": "wood.carved"},
        {"color": "#5a5e62", "metallic": 0.85, "roughness": 0.45, "library": "metal.iron"},
        {"color": "#7a5a36", "metallic": 0.0, "roughness": 0.74, "library": "bark.coir"},
        {"color": "#ece8dc", "metallic": 0.0, "roughness": 0.60, "relief": ""},
        {"color": "#a8261c", "metallic": 0.0, "roughness": 0.60, "relief": ""},
    ], {
        "label": "PF-02 Tei Lete Bearded Iron Boarding Axe on a Sennit-Bound Haft",
        "hand": "R", "kind": "axe", "grip": "fist",
        "blade": [0.43, 0.57],
        "subset": ARMS, "band": "PF-02",
    })


def _kr_white_moon_shell() -> Dict[str, Any]:
    """The jack as a token: a black-lip pearl shell, the White Moon inlaid on it, a red tail painted under it and hung below."""
    m = Mesh()
    cy = -0.080
    prof_r = [0.001, 0.030, 0.046, 0.050]
    prof_top = [0.0070, 0.0060, 0.0030, 0.0]
    bsm._add_lathe_z(m, [(-0.004, 0.0008), (-0.0045, 0.030), (-0.002, 0.046), (0.0, 0.050), (0.003, 0.046), (0.006, 0.030), (0.007, 0.0008)],
                     n_seg=30, mat_slot=0, offset=(0.0, cy, 0.0), scale_xy=(1.0, 1.08))
    for rr in (0.040, 0.047):
        bsm._add_ring_xz(m, (0.0, cy, float(np.interp(rr, prof_r, prof_top)) - 0.0006), rr, 0.0010, mat_slot=0, n_u=30, n_v=4, tilt_x=math.pi * 0.5)
    mc = cy + 0.016
    bsm._add_lathe_z(m, [(-0.001, 0.0008), (0.0, 0.0175), (0.0015, 0.0160), (0.0019, 0.0008)], n_seg=26, mat_slot=1, offset=(0.0, mc, 0.0063))

    def top_z(y: float) -> float:
        return float(np.interp(abs(y - cy) / 1.08, prof_r, prof_top))

    ty = np.linspace(mc - 0.019, cy - 0.036, 8)
    tx = [0.004 * math.sin(i * 0.9) for i in range(8)]
    _tube(m, [(float(x), float(y), top_z(float(y)) + 0.0004) for x, y in zip(tx, ty)],
          [(0.0060 * (1.0 - 0.8 * i / 7.0), 0.0009) for i in range(8)], 2, n=8)
    bsm._add_ring_xz(m, (0.0, cy + 0.044, 0.002), 0.0045, 0.0014, mat_slot=3, n_u=12, n_v=5, tilt_x=math.pi * 0.5)
    _hang_cord(m, cy + 0.044, 3, z=0.002)
    # The red tail itself: two streamers of red cloth through a hole at the shell's foot
    bsm._add_ring_xz(m, (0.0, cy - 0.046, 0.0), 0.0040, 0.0014, mat_slot=2, n_u=12, n_v=5, tilt_x=math.pi * 0.5)
    for sx in (1.0, -0.6):
        sy = np.linspace(cy - 0.048, cy - 0.125, 7)
        _tube(m, [(sx * 0.010 * (i / 6.0) + 0.002 * math.sin(i * 1.3), float(y), 0.0015 * math.cos(i)) for i, y in enumerate(sy)],
              [(0.0055 * (1.0 - 0.4 * i / 6.0), 0.0007) for i in range(7)], 2, n=6)
    return _export("bdt_kr_white_moon_shell", m, [
        {"color": "#3e3b44", "metallic": 0.05, "roughness": 0.18, "library": "shell.nacre", "relief": ""},
        {"color": "#f1eee4", "metallic": 0.0, "roughness": 0.22, "library": "shell.conch", "relief": ""},
        {"color": "#b3201a", "metallic": 0.0, "roughness": 0.60, "library": "cloth.cotton.coarse", "relief": ""},
        {"color": "#7a6040", "metallic": 0.0, "roughness": 0.72, "library": "bark.coir"},
    ], {
        "label": "PF-02 Tei Lete White Moon and Red Tail on a Black-Lip Pearl Shell",
        "hand": "L", "kind": "tool", "grip": "fist",
        "subset": TOKENS, "band": "PF-02",
    })


def _fish_stages(ys: Sequence[float], rs: Sequence[float], cuts: Sequence[Tuple[float, float]], sx: float, eye_y: float,
                 fin: Optional[Tuple[float, float]] = None) -> List[Tuple[str, Mesh, V3, Dict[str, Any]]]:
    """A fish body along +Y cut in three bites (Bite_0 the far end), flattened to sx across X."""
    stages = []
    for k, (y0, y1) in enumerate(cuts):
        sm = Mesh()
        _lathe(sm, _profile(ys, rs, y0, y1, 7), 0, n=18, scale_xz=(sx, 1.0))
        if fin is not None and y0 < fin[1] and y1 > fin[0]:
            fy = np.linspace(max(y0, fin[0]), min(y1, fin[1]), 5)
            fz = [float(np.interp(y, ys, rs)) * 0.92 for y in fy]
            _tube(sm, [(0.0, float(y), z) for y, z in zip(fy, fz)], [(0.0012, 0.0065)] * len(fy), 1, n=6)
        if y0 <= eye_y <= y1:
            r = float(np.interp(eye_y, ys, rs))
            for s in (-1.0, 1.0):
                _patch(sm, (s * (r * sx * 0.97 + 0.0004), eye_y, r * 0.28), (0.0, 1.0, 0.0) if s > 0 else (0.0, 0.0, 1.0),
                       (0.0, 0.0, 1.0) if s > 0 else (0.0, 1.0, 0.0), 0.0042, 0.0042, 3, n=12, dome=0.0008)
        stages.append((f"Bite_{k}", sm, (0.0, 0.0, 0.0), {"stage": k, "edible": "food"}))
    return stages


def _kr_dried_fish() -> Dict[str, Any]:
    """A reef fish split, salted and sun-dried flat, carried by a sennit loop through the tail."""
    m = Mesh()
    ys = [0.000, 0.030, 0.070, 0.120, 0.170, 0.210, 0.240, 0.252]
    rs = [0.0080, 0.0160, 0.0300, 0.0360, 0.0340, 0.0260, 0.0120, 0.0030]
    _lathe(m, [(-0.012, 0.0008), (-0.012, 0.0062), (0.0, 0.0080), (0.004, 0.0090), (0.0045, 0.0008)], 0, n=16, scale_xz=(0.40, 1.0))
    _tube(m, [(0.0, -0.006, 0.0), (0.0, -0.030, 0.0), (0.0, -0.052, 0.0), (0.0, -0.062, 0.0)],
          [(0.0016, 0.0060), (0.0014, 0.0180), (0.0012, 0.0300), (0.0010, 0.0280)], 1, n=8)
    bsm._add_ring_xz(m, (0.0, -0.004, 0.0), 0.0090, 0.0020, mat_slot=2, n_u=14, n_v=5, tilt_z=math.pi * 0.5)
    stages = _fish_stages(ys, rs, [(0.160, 0.252), (0.080, 0.160), (0.004, 0.080)], 0.32, 0.226, fin=(0.08, 0.17))
    head = (0.004, 0.240, 0.0)
    return _export("Bite_BdtTeiLeteDriedFish", m, [
        {"color": "#9a7a48", "metallic": 0.05, "roughness": 0.45, "library": "skin.marine"},
        {"color": "#7a5a34", "metallic": 0.0, "roughness": 0.50, "relief": ""},
        {"color": "#7a6040", "metallic": 0.0, "roughness": 0.72, "library": "bark.coir"},
        {"color": "#14100c", "metallic": 0.0, "roughness": 0.12, "relief": ""},
    ], {
        "label": "PF-02 Tei Lete Split Salt-Dried Reef Fish on a Sennit Loop",
        "hand": "R", "kind": "food", "grip": "fist",
        "point": list(head), "edible": EAT,
        "subset": FOOD, "band": "PF-02",
    }, stages=stages, markers=[("Bite_Pos", head, {"socket": "Bite_Pos"})])


# ------------------------------------------------------------------------------------------------ PF-07 the Lake Reavers


def _lr_bronze_oar() -> Dict[str, Any]:
    """Torva Lut-Hand's oar: lye-bleached hemlock, eleven season notches, a sharpened bronze-sheathed blade."""
    m = Mesh()
    _lathe(m, [(-0.96, 0.003), (-0.955, 0.0165), (-0.80, 0.0165), (-0.74, 0.0210), (0.30, 0.0220), (0.55, 0.0190), (1.06, 0.0175), (1.065, 0.004)], 0, n=18)
    _lathe(m, [(-0.95, 0.0165), (-0.945, 0.0185), (-0.805, 0.0185), (-0.80, 0.0165)], 4, n=18)
    for k in range(11):
        bsm._add_ring_xz(m, (0.0, -0.47 + 0.022 * k, 0.0), 0.0212, 0.0015, mat_slot=1, n_u=18, n_v=4)
    _lathe(m, [(0.975, 0.0172), (0.98, 0.0200), (1.02, 0.0200), (1.03, 0.0172)], 2, n=18)
    ys = [0.99, 1.08, 1.25, 1.45, 1.62, 1.70]
    rn = [0.0160, 0.0110, 0.0080, 0.0070, 0.0055, 0.0030]
    rb = [0.0220, 0.0500, 0.0720, 0.0780, 0.0740, 0.0450]
    _tube(m, [(0.0, y, 0.0) for y in ys], list(zip(rn, rb)), 2, n=14)
    # The bright sharpened rim and the rivets of the sheath
    for sz in (-1.0, 1.0):
        ey = np.linspace(1.10, 1.68, 8)
        ez = [sz * float(np.interp(y, ys, rb)) * 0.985 for y in ey]
        _tube(m, [(0.0, float(y), z) for y, z in zip(ey, ez)], [(0.0016, 0.0022)] * len(ey), 5, n=6)
    for y in (1.10, 1.22, 1.34, 1.46, 1.58):
        x = float(np.interp(y, ys, rn))
        for sx in (-1.0, 1.0):
            for zz in (-0.024, 0.024):
                m.add_box((sx * (x * 0.95), y, zz), (0.0014, 0.0030, 0.0030), mat_slot=3, bevel=0.0009)
    return _export("bdt_lr_bronze_oar", m, [
        {"color": "#bdb8aa", "metallic": 0.0, "roughness": 0.70, "library": "wood.silver"},
        {"color": "#2a2420", "metallic": 0.0, "roughness": 0.70, "library": "wood.tarred"},
        {"color": "#b8843c", "metallic": 0.90, "roughness": 0.34, "library": "metal.bronze.cast"},
        {"color": "#587e68", "metallic": 0.70, "roughness": 0.44, "library": "metal.bronze.verdigris"},
        {"color": "#3a3428", "metallic": 0.0, "roughness": 0.46, "library": "cloth.oilskin.tarred_seams"},
        {"color": "#e0b070", "metallic": 0.95, "roughness": 0.18, "library": "metal.bronze.cast"},
    ], {
        "label": "PF-07 Torva Lut-Hand's Bronze-Bladed War Oar of Eleven Seasons",
        "hand": "R", "kind": "spear", "grip": "fist",
        "support": [0.0, 0.30, 0.0, 0.0, 0.60, 0.0],
        "blade": [0.99, 1.70],
        "subset": ARMS, "band": "PF-07", "hero": "Torva Lut-Hand",
    })


def _lr_lye_hook() -> Dict[str, Any]:
    m = Mesh()
    _lathe(m, [(-0.40, 0.003), (-0.395, 0.0150), (0.6, 0.0145), (0.78, 0.0140), (0.785, 0.004)], 0, n=16)
    _lathe(m, [(0.735, 0.0142), (0.74, 0.0170), (0.80, 0.0160), (0.845, 0.0090)], 1, n=16)
    _tube(m, [(0.0, 0.84, 0.0), (0.0, 0.90, 0.0), (0.0, 0.97, 0.0)], [(0.0070, 0.0070), (0.0050, 0.0050), (0.0010, 0.0010)], 1, n=8)
    _tube(m, [(0.0, 0.815, 0.010), (0.0, 0.85, 0.045), (0.0, 0.83, 0.080), (0.0, 0.79, 0.085), (0.0, 0.765, 0.068)],
          [(0.0070, 0.0080), (0.0065, 0.0075), (0.0060, 0.0065), (0.0045, 0.0050), (0.0012, 0.0015)], 1, n=10)
    _helix_y(m, -0.12, 0.12, 0.0160, 14, 0.0024, 2)
    bsm._add_ring_xz(m, (0.0, -0.43, 0.0), 0.032, 0.0035, mat_slot=2, n_u=20, n_v=6, tilt_x=math.pi * 0.5)
    # Soda crust up the shaft from the water
    for y in (0.58, 0.63, 0.69):
        _lathe(m, [(y - 0.008, 0.0146), (y - 0.004, 0.0158), (y + 0.004, 0.0156), (y + 0.008, 0.0146)], 3, n=16, flute_amp=0.15, flute_freq=7)
    return _export("bdt_lr_lye_hook", m, [
        {"color": "#bdb8aa", "metallic": 0.0, "roughness": 0.70, "library": "wood.silver"},
        {"color": "#b07a3a", "metallic": 0.90, "roughness": 0.32, "library": "metal.bronze.cast"},
        {"color": "#8a7450", "metallic": 0.0, "roughness": 0.74, "library": "fibre.rope"},
        {"color": "#e8e2d0", "metallic": 0.0, "roughness": 0.85, "library": "ground.soda.crust", "relief": ""},
    ], {
        "label": "PF-07 Lake Reaver Bronze Lye-Hook",
        "hand": "R", "kind": "axe", "grip": "fist",
        "blade": [0.735, 0.97],
        "subset": ARMS, "band": "PF-07",
    })


def _lr_oar_badge() -> Dict[str, Any]:
    """The flag as a badge: a white fir over a bronze oar on lye-grey leather."""
    m = Mesh()
    cy = -0.075
    bsm._add_lathe_z(m, [(-0.003, 0.0008), (-0.003, 0.044), (0.0, 0.046), (0.003, 0.044), (0.003, 0.0008)], n_seg=30, mat_slot=0, offset=(0.0, cy, 0.0))
    bsm._add_ring_xz(m, (0.0, cy, 0.0030), 0.0400, 0.0010, mat_slot=3, n_u=30, n_v=4, tilt_x=math.pi * 0.5)
    # The oar laid across the foot of the badge, its blade to +X
    oy = cy - 0.019
    _tube(m, [(-0.036, oy, 0.0046), (0.012, oy, 0.0046)], [(0.0022, 0.0022), (0.0024, 0.0022)], 1, n=8)
    _tube(m, [(0.010, oy, 0.0046), (0.018, oy, 0.0046), (0.032, oy, 0.0046), (0.040, oy, 0.0046)],
          [(0.0030, 0.0016), (0.0072, 0.0015), (0.0076, 0.0015), (0.0050, 0.0014)], 1, n=8)
    # The white fir over it: three tiers and a trunk
    _tube(m, [(0.0, oy + 0.003, 0.0050), (0.0, cy - 0.004, 0.0050)], [(0.0024, 0.0014), (0.0022, 0.0014)], 2, n=6)
    for y0, y1, w in ((cy - 0.005, cy + 0.013, 0.020), (cy + 0.005, cy + 0.023, 0.016), (cy + 0.015, cy + 0.034, 0.012)):
        _tube(m, [(0.0, y0, 0.0052), (0.0, (y0 + y1) * 0.5, 0.0052), (0.0, y1, 0.0052)], [(w, 0.0014), (w * 0.5, 0.0014), (0.0008, 0.0012)], 2, n=8)
    bsm._add_ring_xz(m, (0.0, cy + 0.038, 0.0), 0.0045, 0.0014, mat_slot=1, n_u=12, n_v=5, tilt_x=math.pi * 0.5)
    _hang_cord(m, cy + 0.038, 3)
    return _export("bdt_lr_oar_badge", m, [
        {"color": "#8e8f88", "metallic": 0.0, "roughness": 0.62, "library": "leather.cuir_bouilli"},
        {"color": "#b8843c", "metallic": 0.90, "roughness": 0.30, "library": "metal.bronze.cast"},
        {"color": "#ece6d4", "metallic": 0.0, "roughness": 0.40, "library": "bone.ivory", "relief": ""},
        {"color": "#8a7a5c", "metallic": 0.0, "roughness": 0.72, "library": "fibre.rope.twist"},
    ], {
        "label": "PF-07 Lake Reaver Badge: a White Fir over a Bronze Oar on Lye-Grey",
        "hand": "L", "kind": "tool", "grip": "fist",
        "subset": TOKENS, "band": "PF-07",
    })


def _lr_smoked_fish() -> Dict[str, Any]:
    """A whole lake fish hot-smoked on a stick through its mouth."""
    m = Mesh()
    _lathe(m, [(-0.14, 0.0008), (-0.138, 0.0050), (0.32, 0.0045), (0.322, 0.0008)], 2, n=10)
    _tube(m, [(0.0, 0.048, 0.0), (0.0, 0.030, 0.0), (0.0, 0.010, 0.0), (0.0, 0.002, 0.0)],
          [(0.0016, 0.0050), (0.0014, 0.0150), (0.0012, 0.0240), (0.0010, 0.0220)], 1, n=8)
    ys = [0.040, 0.070, 0.120, 0.180, 0.230, 0.270, 0.292, 0.298]
    rs = [0.0060, 0.0160, 0.0260, 0.0280, 0.0240, 0.0160, 0.0070, 0.0020]
    _lathe(m, _profile(ys, rs, 0.040, 0.046, 3), 0, n=18, scale_xz=(0.55, 1.0))
    stages = _fish_stages(ys, rs, [(0.205, 0.298), (0.125, 0.205), (0.046, 0.125)], 0.55, 0.270, fin=(0.13, 0.21))
    head = (0.005, 0.286, 0.0)
    return _export("Bite_BdtLakeReaverSmokedFish", m, [
        {"color": "#8a5626", "metallic": 0.04, "roughness": 0.32, "library": "skin.marine"},
        {"color": "#5a3a1c", "metallic": 0.0, "roughness": 0.48, "relief": ""},
        {"color": "#6a5236", "metallic": 0.0, "roughness": 0.62, "library": "wood.timber"},
        {"color": "#14100c", "metallic": 0.0, "roughness": 0.12, "relief": ""},
    ], {
        "label": "PF-07 Lake Reaver Stick-Smoked Lake Fish",
        "hand": "R", "kind": "food", "grip": "fist",
        "point": list(head), "edible": EAT,
        "subset": FOOD, "band": "PF-07",
    }, stages=stages, markers=[("Bite_Pos", head, {"socket": "Bite_Pos"})])


# ------------------------------------------------------------------------------------------------ PF-08 the Bargewreckers


def _bw_barge_hook() -> Dict[str, Any]:
    """Brann Twice-Turned's barge hook: a tarred pole, a Republic iron spike-and-hook head, his disc nailed face-up."""
    m = Mesh()
    _lathe(m, [(-1.10, 0.004), (-1.095, 0.0190), (0.0, 0.0200), (1.15, 0.0180), (1.20, 0.0170), (1.205, 0.004)], 0, n=16)
    _lathe(m, [(-1.13, 0.0015), (-1.125, 0.010), (-1.11, 0.0205), (-1.06, 0.0205), (-1.055, 0.0185)], 1, n=16)
    _lathe(m, [(1.15, 0.0185), (1.16, 0.0220), (1.26, 0.0190), (1.30, 0.0160)], 1, n=16)
    for sx in (-1.0, 1.0):
        m.add_box((sx * 0.0185, 1.10, 0.0), (0.0018, 0.060, 0.0075), mat_slot=1)
        m.add_box((sx * 0.0205, 1.07, 0.0), (0.0012, 0.0030, 0.0030), mat_slot=1, bevel=0.0008)
    _tube(m, [(0.0, 1.29, 0.0), (0.0, 1.40, 0.0), (0.0, 1.52, 0.0)], [(0.0120, 0.0120), (0.0075, 0.0075), (0.0010, 0.0010)], 1, n=4)
    _tube(m, [(0.0, 1.31, 0.012), (0.0, 1.34, 0.050), (0.0, 1.32, 0.100), (0.0, 1.27, 0.110), (0.0, 1.23, 0.090), (0.0, 1.215, 0.070)],
          [(0.0110, 0.012), (0.0100, 0.011), (0.0090, 0.010), (0.0070, 0.008), (0.0040, 0.005), (0.0012, 0.0015)], 1, n=8)
    for y0, y1 in ((-0.15, 0.15), (0.45, 0.78)):
        _helix_y(m, y0, y1, 0.0212, (y1 - y0) / 0.0058, 0.0026, 2, per_turn=4)
    _disc_z(m, (0.0, 0.30, 0.0225), 0.029, 0.006, 3, n=26)
    bsm._add_ring_xz(m, (0.0, 0.30, 0.0255), 0.022, 0.0014, mat_slot=3, n_u=24, n_v=4, tilt_x=math.pi * 0.5)
    m.add_box((0.0, 0.30, 0.0265), (0.0035, 0.0035, 0.0022), mat_slot=1, bevel=0.0010)
    return _export("bdt_bw_barge_hook", m, [
        {"color": "#2e2620", "metallic": 0.0, "roughness": 0.55, "library": "wood.tarred"},
        {"color": "#50545a", "metallic": 0.86, "roughness": 0.44, "library": "metal.iron.pitted"},
        {"color": "#8a7450", "metallic": 0.0, "roughness": 0.76, "library": "fibre.rope"},
        {"color": "#b8843c", "metallic": 0.90, "roughness": 0.30, "library": "metal.bronze.cast"},
    ], {
        "label": "PF-08 Brann Twice-Turned's Iron Barge Hook with his Disc Face-Up",
        "hand": "R", "kind": "spear", "grip": "fist",
        "support": [0.0, 0.45, 0.0, 0.0, 0.78, 0.0],
        "blade": [1.15, 1.52],
        "subset": ARMS, "band": "PF-08", "hero": "Brann Twice-Turned",
    })


def _bw_weighted_net() -> Dict[str, Any]:
    """A throwing net gathered in the fist, its folds hanging, the lead line's basalt weights round the skirt."""
    m = Mesh()
    _lathe(m, [(-0.030, 0.0180), (-0.020, 0.0200), (0.020, 0.0180), (0.040, 0.0140), (0.046, 0.0020)], 1, n=18, flute_amp=0.12, flute_freq=6)
    _lathe(m, [(-0.380, 0.0015), (-0.372, 0.050), (-0.345, 0.080), (-0.280, 0.085), (-0.180, 0.075), (-0.080, 0.048), (-0.030, 0.0220), (-0.022, 0.0150)],
           0, n=36, flute_amp=0.22, flute_freq=11)
    bsm._add_ring_xz(m, (0.0, -0.340, 0.0), 0.0855, 0.0032, mat_slot=1, n_u=36, n_v=6)
    # The mesh itself: two hands of twine crossing over the folds, so the bundle reads as net
    ny = [-0.340, -0.280, -0.180, -0.080, -0.030]
    nr = [0.0805, 0.0855, 0.0755, 0.0485, 0.0225]
    for hand in (-1.0, 1.0):
        for k in range(12):
            a0 = 2.0 * math.pi * k / 12.0
            ys = np.linspace(-0.336, -0.034, 16)
            pts = []
            for y in ys:
                f = (y + 0.336) / 0.302
                a = a0 + hand * f * 1.6
                rr = float(np.interp(y, ny, nr)) * (1.0 + 0.22 * max(0.0, math.cos(11 * a))) + 0.0015
                pts.append((math.cos(a) * rr, float(y), math.sin(a) * rr))
            _tube(m, pts, [(0.0013, 0.0013)] * len(pts), 1, n=4)
    for k in range(9):
        a = 2.0 * math.pi * k / 9.0 + 0.2
        r = 0.0875
        _lathe(m, [(-0.352, 0.0012), (-0.348, 0.0065), (-0.340, 0.0085), (-0.332, 0.0065), (-0.328, 0.0012)], 2, n=10,
               offset=(math.cos(a) * r, 0.0, math.sin(a) * r))
    # A loose bight of the net and the handline trailing beside the bundle
    for k in range(3):
        a = 0.6 + k * 0.5
        _tube(m, [(math.cos(a) * 0.084, -0.30, math.sin(a) * 0.084), (math.cos(a) * 0.098, -0.36, math.sin(a) * 0.098),
                  (math.cos(a) * 0.092, -0.41, math.sin(a) * 0.092)], [(0.0020, 0.0020)] * 3, 0, n=5)
        _lathe(m, [(-0.418, 0.0012), (-0.414, 0.0060), (-0.404, 0.0075), (-0.398, 0.0012)], 2, n=10,
               offset=(math.cos(a) * 0.092, 0.0, math.sin(a) * 0.092))
    bsm._add_ring_xz(m, (0.050, -0.10, 0.0), 0.048, 0.0036, mat_slot=1, n_u=24, n_v=6, tilt_x=math.pi * 0.5, tilt_z=0.25)
    return _export("bdt_bw_weighted_net", m, [
        {"color": "#8a7a5a", "metallic": 0.0, "roughness": 0.86, "library": "fibre.net", "relief": "quilted_kazaghand", "relief_strength": 3.6},
        {"color": "#7a6444", "metallic": 0.0, "roughness": 0.76, "library": "fibre.rope"},
        {"color": "#3a3836", "metallic": 0.0, "roughness": 0.78, "library": "rock.basalt.vesicular"},
    ], {
        "label": "PF-08 Bargewrecker Basalt-Weighted Throwing Net, Folded in Hand",
        "hand": "L", "kind": "tool", "grip": "fist",
        "subset": ARMS, "band": "PF-08",
    })


def _bw_eel() -> Dict[str, Any]:
    """A smoked lake eel in oiled paper, eaten from the head down."""
    m = Mesh()

    def spine(y: float) -> V3:
        return (0.016 * math.sin((y + 0.10) * 13.0), y, 0.0)

    def rad(y: float) -> float:
        return float(np.interp(y, [-0.10, -0.06, 0.0, 0.20, 0.30, 0.345, 0.355], [0.0030, 0.0090, 0.0150, 0.0170, 0.0150, 0.0080, 0.0030]))

    ys = np.linspace(-0.10, 0.06, 9)
    _tube(m, [spine(float(y)) for y in ys], [(rad(float(y)) * 0.9, rad(float(y))) for y in ys], 0, n=14)
    _lathe(m, [(-0.065, 0.0150), (-0.060, 0.0215), (-0.02, 0.0232), (0.020, 0.0240), (0.050, 0.0252), (0.060, 0.0185)], 1, n=32, flute_amp=0.07, flute_freq=13,
           offset=(spine(0.0)[0] * 0.5, 0.0, 0.0))
    _helix_y(m, -0.035, -0.020, 0.0230, 3, 0.0018, 4)
    stages = []
    for k, (y0, y1) in enumerate(((0.255, 0.355), (0.155, 0.255), (0.058, 0.155))):
        sm = Mesh()
        yy = np.linspace(y0, y1, 9)
        _tube(sm, [spine(float(y)) for y in yy], [(rad(float(y)) * 0.9, rad(float(y))) for y in yy], 0, n=14)
        fy = yy[1:-1]
        _tube(sm, [(spine(float(y))[0], float(y), rad(float(y)) * 0.92) for y in fy], [(0.0010, 0.0045)] * len(fy), 2, n=6)
        if y0 <= 0.335 <= y1:
            sxe, r = spine(0.335)[0], rad(0.335)
            for s in (-1.0, 1.0):
                _patch(sm, (sxe + s * (r * 0.9 + 0.0003), 0.335, r * 0.35), (0.0, 1.0, 0.0) if s > 0 else (0.0, 0.0, 1.0),
                       (0.0, 0.0, 1.0) if s > 0 else (0.0, 1.0, 0.0), 0.0026, 0.0026, 3, n=10, dome=0.0006)
        stages.append((f"Bite_{k}", sm, (0.0, 0.0, 0.0), {"stage": k, "edible": "food"}))
    head = (-0.001, 0.345, 0.0)
    return _export("Bite_BdtBargewreckerEel", m, [
        {"color": "#4a3018", "metallic": 0.05, "roughness": 0.24, "library": "skin.marine"},
        {"color": "#c9b98e", "metallic": 0.0, "roughness": 0.55, "library": "cloth.oiled", "relief": ""},
        {"color": "#2e2014", "metallic": 0.0, "roughness": 0.40, "relief": ""},
        {"color": "#14100c", "metallic": 0.0, "roughness": 0.12, "relief": ""},
        {"color": "#7a6444", "metallic": 0.0, "roughness": 0.72, "library": "fibre.rope.twist"},
    ], {
        "label": "PF-08 Bargewrecker Smoked Lake Eel in Oiled Paper",
        "hand": "R", "kind": "food", "grip": "fist",
        "point": list(head), "edible": EAT,
        "subset": FOOD, "band": "PF-08",
    }, stages=stages, markers=[("Bite_Pos", head, {"socket": "Bite_Pos"})])


BUILDERS: Dict[str, Callable[[], Dict[str, Any]]] = {
    "bdt_lf_bronze_dagger_axe": _lf_bronze_dagger_axe,
    "bdt_lf_bone_spear": _lf_bone_spear,
    "bdt_lf_oracle_bone": _lf_oracle_bone,
    "bdt_ifr_lizard_lance": _ifr_lizard_lance,
    "bdt_ifr_riding_goad": _ifr_riding_goad,
    "bdt_ifr_red_lacquer_scale": _ifr_red_lacquer_scale,
    "Bite_BdtIfrilenLizardEgg": _ifr_lizard_egg,
    "bdt_fdy_struck_seal_sword": _fdy_struck_seal_sword,
    "bdt_fdy_forged_pass": _fdy_forged_pass,
    "Sip_BdtFourthDynastyPorcelainTea": _fdy_porcelain_tea,
    "bdt_khv_halved_crescent_spear": _khv_halved_crescent_spear,
    "bdt_khv_halved_finial_charm": _khv_halved_finial_charm,
    "bdt_khv_nitre_twist": _khv_nitre_twist,
    "bdt_kr_kris": _kr_kris,
    "bdt_kr_boarding_axe": _kr_boarding_axe,
    "bdt_kr_white_moon_shell": _kr_white_moon_shell,
    "Bite_BdtTeiLeteDriedFish": _kr_dried_fish,
    "bdt_lr_bronze_oar": _lr_bronze_oar,
    "bdt_lr_lye_hook": _lr_lye_hook,
    "bdt_lr_oar_badge": _lr_oar_badge,
    "Bite_BdtLakeReaverSmokedFish": _lr_smoked_fish,
    "bdt_bw_barge_hook": _bw_barge_hook,
    "bdt_bw_weighted_net": _bw_weighted_net,
    "Bite_BdtBargewreckerEel": _bw_eel,
}
assert list(BUILDERS) == PROP_IDS


def build_props(only: Optional[Set[str]] = None) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    for pid in PROP_IDS:
        if only and pid not in only:
            continue
        rec = BUILDERS[pid]()
        assert rec["id"] == pid
        out.append(rec)
    return out
