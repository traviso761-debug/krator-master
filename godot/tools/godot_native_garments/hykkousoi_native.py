"""Godot-Native Hykkousoi (*League of Amphitriton & Hookfleet*) Wardrobe Kit (`hykkousoi_native.py`).

Builds the complete 100% Godot-native v2 `hykkousoi` cultural kit directly into `godot/data/characters/`:
  - 14 symmetric M+F tiers x 6 slots = 168 rigged 1K PBR + `UV2` beveled garments
    (`84` `mpfb_male` + `84` `mpfb_female` `hyk_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/hykkousoi_manifest.json`)
  - Wires all 12 `msh_hykkousoi_*` weapons & shields from `godot/data/characters/props.json`

Canonical Poleis, Cleruchies & Gill-Ecology (`LORE.md` §6.16; `PROPOSAL-HYKKOUSOI.md`):
  - Rib-gilled (`"mods": ["mod_gills"]`) seafarers of the humid NW Ring Sea (`1.85 atm`, `99.1%` humid Köppen):
    `H1 Ys & Amphitriton` · `H2 Tethis Salvage Sound` · `H3 Trigon Karst Sound` · `H4 Pontus & Sulfur Isles` ·
    `H5 Nereus & Vai Pou Coal/Placer March` · `H6 Ybera Ranj-Spice Coast` · `H7 Kierson & Nephtos Freeport` ·
    `H8 Hookfleet & Port Mira 50-km Truce Isles`
  - 7 `open_torso=True` tiers (sailors, pearl-divers, arcology salvagers, coal/placer perioikoi, Nephtos
    shipwrights, Pontus sulfur peltasts, and Amphitriton submarine-shrine priests) keep lateral rib-gills visibly
    exposed to humid Ring Sea air & water (zero `Human.nipple` hide on `open_torso=True`).
  - Armored hoplites, trireme marines, truce-captains, and Archon Jathrocles wear sculpted 3D `shell.nacre` +
    `metal.bronze` muscled cuirasses, grown barnacle-shell pauldrons, and `armor.linothorax.twill` with lateral
    gill-vent scallops.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/hykkousoi_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import gc
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame,
    ring_points, smooth_push, hang, hull_rows,
)
from garments.paint import P, B, PN, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import head_landmarks_exact, crown_band, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)
FRONT_DIR = np.array([0.0, -1.0, 0.0], dtype=np.float64)


def tube(name: str, path: Sequence[Any], r: Any, paint: Any, n: int = 8, rigid_joint: Optional[str] = None) -> Part:
    if isinstance(r, (list, tuple)):
        pts = np.asarray(path, dtype=np.float64)
        r0, r1 = float(r[0]), float(r[-1])
        d0 = pts[1] - pts[0]
        d0 /= max(float(np.linalg.norm(d0)), 1e-9)
        d1 = pts[-1] - pts[-2]
        d1 /= max(float(np.linalg.norm(d1)), 1e-9)
        body_part = horn(name, pts, r0, r1, paint, n=n, rows=max(5, len(pts) * 2), rigid_joint=rigid_joint)
        Q_body = body_part.P
        c_top = pts[0] - d0 * (r0 * 0.06)
        c_bot = pts[-1] + d1 * (r1 * 0.06)
        Q_cap = np.concatenate([
            [c_top + (Q_body[0] - pts[0]) * 0.02, c_top + (Q_body[0] - pts[0]) * 0.94],
            Q_body,
            [c_bot + (Q_body[-1] - pts[-1]) * 0.94, c_bot + (Q_body[-1] - pts[-1]) * 0.02],
        ], axis=0)
        return Part(name, Q_cap, True, ["body"] * len(Q_cap), paint, rigid_joint=rigid_joint)
    return _acc_tube(name, path, float(r), paint, n=n, rigid_joint=rigid_joint)


# ===========================================================================================================
# 1. HYKKOUSOI PALETTE & ON-DISK PATTERN SHEET BINDINGS
# ===========================================================================================================
HYK_PALETTE_HEX: Dict[str, str] = {
    "hyk_sea_linen":      "#EAE3D5",  # Sea-bleached Marmarion Cfa flax linen
    "hyk_flax_ecru":      "#D6CBB4",  # Unbleached karst sailcloth & linothorax flax
    "hyk_aril_blue":      "#4E86B4",  # nwbay cliff-fig prism-gum sky-azure
    "hyk_aril_pale":      "#8BB6D8",  # Washed turquoise lagoon linen
    "hyk_deep_ring":      "#1A3C5A",  # Deep Ring Sea pelagic indigo-blue
    "hyk_bay_purple":     "#5E1E54",  # Kallipolis/Pontus muricid royal purple
    "hyk_murex_crimson":  "#7C2244",  # Sun-cured murex crimson-violet
    "hyk_nacre_pearl":    "#F2ECE4",  # Grown Ys reef-oyster mother-of-pearl
    "hyk_nacre_rose":     "#E6C8CC",  # Iridescent pink-rose nacre scute
    "hyk_nacre_aqua":     "#B8DCD8",  # Iridescent seafoam-aqua nacre inlay
    "hyk_barnacle_chalk": "#CBC5B8",  # Calcified giant-barnacle shell plate
    "hyk_bronze":         "#B8843E",  # Hammered Corinthian/Mycenaean tin-bronze
    "hyk_bronze_dark":    "#7A5426",  # Salt-patinated arsenal bronze
    "hyk_verdigris":      "#4C8A78",  # Sea-patinated bronze verdigris
    "hyk_gold":           "#DFB144",  # Vai Pou / Kierson alluvial gold wind-curl trim
    "hyk_olive_wood":     "#6A5A38",  # Marmarion seasoned olive wood & cordage
    "hyk_kelp_dark":      "#2D3B32",  # Oiled kelp diving harness & caulked leather
    "hyk_salvage_pig":    "#5C4332",  # Tethis crane-rigger oiled pigskin
    "hyk_sulfur_ochre":   "#C89A2B",  # Pontus/Kyra fumarole sulfur-cured ochre
    "hyk_coal_slate":     "#2C3138",  # Nereus/Anthrakia coal-barge slate
    "hyk_ranj_spice":     "#A84426",  # Ybera/Mira Ranj-bark warm cinnamon-red
    "hyk_mira_black":     "#1E2026",  # Hookfleet Port Mira truce-jack volcanic black
    "hyk_tapa_bark":      "#B8986C",  # Nephtos Islander-Hykkousoi beaten barkcloth
    "hyk_coral_red":      "#C24638",  # Reef-coral & horsehair crest scarlet
}

HYK_PATTERNS: Dict[str, str] = {
    "hyk_nacre_scale":    "hykkousoi/nacre-bronze-scale",
    "hyk_meander":        "hykkousoi/nacre-meander-inlay",
    "hyk_wind_wave":      "hykkousoi/wind-wave-border",
    "hyk_nacre_band":     "nacre/banded-trim",
    "hyk_pearl_mosaic":   "nacre/pearl-mosaic",
    "hyk_shell_inlay":    "nacre/shell-inlay",
    "hyk_mira_truce":     "maritime/mira-truce-signal",
    "hyk_cove_tapa":      "maritime/smuggler-cove-tapa",
}
_HYK_MOTIF_CACHE: Dict[str, np.ndarray] = {}

REQUIRED_HYKKOUSOI_PROPS: Tuple[str, ...] = (
    "msh_hykkousoi_dory",
    "msh_hykkousoi_sarissa",
    "msh_hykkousoi_xiphos",
    "msh_hykkousoi_kopis",
    "msh_hykkousoi_boarding_drepane",
    "msh_hykkousoi_akontion",
    "msh_hykkousoi_toxotes_horn_bow",
    "msh_hykkousoi_aspis_shield",
    "msh_hykkousoi_dipylon_shield",
    "msh_hykkousoi_figure_eight_shield",
    "msh_hykkousoi_pelta_shield",
    "msh_hykkousoi_thureos_shield",
)


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def _lfs_load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    key = f"{rel_path}@{size}"
    if key in _compiler._PATTERN_PBR_CACHE:
        return _compiler._PATTERN_PBR_CACHE[key]
    pdir = PATTERNS_ROOT / rel_path
    alb_p = _lfs_real(pdir / "albedo.jpg") or _lfs_real(pdir / "albedo.png")
    if alb_p is None:
        _compiler._PATTERN_PBR_CACHE[key] = None
        return None
    alb_srgb = np.asarray(Image.open(alb_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)

    nrm_p = _lfs_real(pdir / "normal.jpg") or _lfs_real(pdir / "normal.png")
    if nrm_p is not None:
        n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        n_xyz = n_raw * 2.0 - 1.0
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    else:
        lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
        dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 2.0
        dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 2.0
        n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)

    rgh_p = _lfs_real(pdir / "roughness.png") or _lfs_real(pdir / "roughness.jpg")
    if rgh_p is not None:
        rgh = np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    else:
        rgh = np.full((size, size), 0.72, dtype=np.float32)

    res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
    _compiler._PATTERN_PBR_CACHE[key] = res
    return res


def _lfs_load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, np.ndarray]]:
    if not lib_id:
        return None
    key = f"{lib_id}@{size}"
    if key in _compiler._LIB_PBR_CACHE:
        return _compiler._LIB_PBR_CACHE[key]
    ldir = _compiler.LIBRARY_ROOT / lib_id
    if not ldir.is_dir():
        _compiler._LIB_PBR_CACHE[key] = None
        return None
    nrm_p = _lfs_real(ldir / "normal.jpg") or _lfs_real(ldir / "normal.png")
    if nrm_p is None:
        _compiler._LIB_PBR_CACHE[key] = None
        return None
    n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    n_xyz = n_raw * 2.0 - 1.0
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    rgh_p = _lfs_real(ldir / "roughness.png") or _lfs_real(ldir / "roughness.jpg")
    rgh = (np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if rgh_p else None
    ao_p = _lfs_real(ldir / "ao.jpg") or _lfs_real(ldir / "ao.png")
    ao = (np.asarray(Image.open(ao_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if ao_p else None
    res = {"normal_xyz": n_xyz, "roughness": rgh, "ao": ao}
    _compiler._LIB_PBR_CACHE[key] = res
    return res


def verify_hykkousoi_patterns() -> None:
    for k, rel in HYK_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 2048:
            raise FileNotFoundError(f"Missing/stub Hykkousoi pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_hyk_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.26) -> np.ndarray:
    if key not in _HYK_MOTIF_CACHE:
        rel = HYK_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB").resize((512, 512), Image.LANCZOS), dtype=np.float32) / 255.0
        _HYK_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _HYK_MOTIF_CACHE[key]
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.5))
    ry = max(1.0, round(1.5 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


@contextmanager
def hykkousoi_motif_scope():
    verify_hykkousoi_patterns()
    register_palette(HYK_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in HYK_PATTERNS:
            return _sample_hyk_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    _compiler.load_pattern_pbr = _lfs_load_pattern_pbr
    _compiler.load_library_pbr = _lfs_load_library_pbr
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.load_pattern_pbr = orig_pat_loader
        _compiler.load_library_pbr = orig_lib_loader


# ===========================================================================================================
# 2. PBR TAGGING, GILL-SAFE OPEN-TORSO, BARNACLE/NACRE FORGE & CONFORMANCE HELPERS
# ===========================================================================================================
def _flat(items: Sequence[Any]) -> List[Part]:
    out: List[Part] = []
    for it in items:
        if it is None:
            continue
        if isinstance(it, (list, tuple)):
            out.extend(_flat(it))
        else:
            out.append(it)
    return out


def _tag_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    if isinstance(parts_or_part, dict):
        out_d = dict(parts_or_part)
        cur = dict(out_d.get("_pbr") or {})
        cur.update(pbr_kwargs)
        out_d["_pbr"] = cur
        return out_d
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    for hp in _flat([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _bare_trunk_dense_pts(z_lo: float, z_hi: float) -> np.ndarray:
    V = core.CO
    T = core.BT
    va, vb, vc = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    tc = (va + vb + vc) / 3.0
    m = (np.abs(tc[:, 0]) <= 0.235) & (tc[:, 2] >= z_lo) & (tc[:, 2] <= z_hi)
    va_m, vb_m, vc_m = va[m], vb[m], vc[m]
    return np.vstack([
        V[(np.abs(V[:, 0]) <= 0.235) & (V[:, 2] >= z_lo) & (V[:, 2] <= z_hi)],
        (va_m + vb_m + vc_m) / 3.0,
        0.5 * (va_m + vb_m),
        0.5 * (vb_m + vc_m),
        0.5 * (vc_m + va_m),
    ])


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    """Pre-expand trunk armscyes BEFORE conforming gorgets, pectorals, sashes, or belts (`Rule A`)."""
    if not slv_parts or trunk_pt is None:
        return
    SHOULDER, TOP = core.SHOULDER, core.TOP
    x_sh_piv = abs(float(J("LeftArm")[0]))

    n_ang = 72
    ang_grid = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    R_t = trunk_pt.P.shape[0]
    zs_t = np.array([float(trunk_pt.P[r, :, 2].mean()) for r in range(R_t)])
    order_z = np.argsort(zs_t)
    zs_s = zs_t[order_z]
    r_prof = np.zeros((R_t, n_ang), dtype=np.float64)
    xmax_s = np.zeros(R_t, dtype=np.float64)
    for idx_r, r in enumerate(order_z):
        c2 = spine_at(zs_s[idx_r])[:2]
        dx = trunk_pt.P[r, :, 0] - c2[0]
        dy = trunk_pt.P[r, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        aa = np.mod(np.arctan2(dx, dy), 2.0 * math.pi)
        ord_a = np.argsort(aa)
        aa_ext = np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi])
        rr_ext = np.tile(rr[ord_a], 3)
        r_prof[idx_r] = np.interp(ang_grid, aa_ext, rr_ext)
        xmax_s[idx_r] = float(np.abs(trunk_pt.P[r, :, 0]).max())

    def _eval_r(pz: float, ang: float) -> float:
        z_cl = float(np.clip(pz, zs_s[0], zs_s[-1]))
        i_hi = int(np.searchsorted(zs_s, z_cl, side="right"))
        i_lo = max(0, min(len(zs_s) - 1, i_hi - 1))
        i_hi = max(0, min(len(zs_s) - 1, i_hi))
        tz = 0.0 if i_lo == i_hi else (z_cl - zs_s[i_lo]) / max(zs_s[i_hi] - zs_s[i_lo], 1e-9)
        a_f = (float(ang) % (2.0 * math.pi)) / (2.0 * math.pi) * n_ang
        j0 = int(math.floor(a_f)) % n_ang
        j1 = (j0 + 1) % n_ang
        ta = a_f - math.floor(a_f)
        r0 = (1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]
        r1 = (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        return (1.0 - tz) * r0 + tz * r1

    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            ax = abs(px)
            if ax < x_sh_piv + 0.008 and pz >= SHOULDER - 0.045:
                c2 = spine_at(min(pz, TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                r_cur = math.hypot(dx, dy)
                ang = math.atan2(dx, dy) % (2.0 * math.pi)
                r_lim = _eval_r(min(pz, float(zs_s[-1])), ang) - 0.0058
                if r_cur > r_lim > 0.04 and r_cur > 1e-6:
                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / r_cur)
                if abs(dy) < 0.064:
                    valid_zm = zs_s[xmax_s >= ax - 0.005]
                    if len(valid_zm):
                        z_roof_m = float(valid_zm.max()) - 0.0048
                        if pz > z_roof_m:
                            sp.P[0, c_i, 2] = z_roof_m

    chunks_s = []
    for sp in slv_parts:
        if sp.P.shape[0] < 2:
            continue
        P_top = sp.P[:min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
        for ur_s in (0.25, 0.50, 0.75):
            Pr_s = (1.0 - ur_s) * P_w[:-1] + ur_s * P_w[1:]
            chunks_s.append(Pr_s[:, :-1].reshape(-1, 3))
            chunks_s.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
    if not chunks_s:
        return
    slv_root_pts = np.vstack(chunks_s)
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= SHOULDER - 0.095)]
    if len(slv_med):
        slv_tree = cKDTree(slv_med)
        for r_m_i in range(trunk_pt.P.shape[0]):
            for c_m_i in range(trunk_pt.P.shape[1]):
                mp_pt = trunk_pt.P[r_m_i, c_m_i]
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.090:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0130) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _hyk_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.42, rows: int = 9, n: int = 28) -> List[Part]:
    """Tapered 28-col short/elbow/wrist sleeves (`ease_end = 0.0078` when long so cuffs/vambraces clear cleanly)."""
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * (f_end - 0.50) * 1.9] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _hyk_gill_safe_strophion(name: str, paint: Any, rows: int = 9, n: int = 44, ease: float = 0.020) -> Part:
    """High contoured Hellenic sea-linen/nacre *strophion* chest-band for female `open_torso=True` tiers:
    covers `CHEST - 0.036 .. CHEST + 0.058` so breasts are cleanly covered while leaving shoulders, upper back,
    and lower lateral `mod_gills` (`WAIST + 0.012 .. CHEST - 0.040`) visibly exposed to humid Ring Sea air & water!"""
    z_top = core.CHEST + 0.058
    z_bot = core.CHEST - 0.036
    zs = np.linspace(z_top, z_bot, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])
    x_arm_lim = abs(float(J("LeftArm")[0])) - 0.008

    Q = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angles, ease, rmin=0.06, rmax=0.205, bvh=core.BVH_T)
        for zz in zs
    ], dtype=np.float64)

    for i, zz in enumerate(zs):
        c_sp = spine_at(zz)
        for j in range(n):
            px = float(Q[i, j, 0])
            if abs(px) > x_arm_lim:
                px = math.copysign(x_arm_lim, px)
                Q[i, j, 0] = px
                dy_rel = float(Q[i, j, 1] - c_sp[1])
                dy_sgn = -1.0 if dy_rel < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], zz]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None:
                    Q[i, j, 1] = c_sp[1] + dy_sgn * (float(hy) + ease)

    Q = smooth_push(Q, True, ease, iters=3, bvh=core.BVH_T)
    axes = [spine_at(zz) for zz in zs]
    Q = hull_rows(Q, axes, list(range(rows)))
    for i in range(rows):
        Q[i, :, 0] = np.clip(Q[i, :, 0], -x_arm_lim, x_arm_lim)

    pt = Part(name, Q, True, ["body"] * rows, paint, role="yoke")
    pt.no_conform = True
    return pt


def _hyk_one_shoulder_exomis(gid: str, paint: Any, right_shoulder: bool = False) -> Part:
    """Asymmetric Greek one-shoulder *exomis* (`WAIST - 0.036 .. TOP - 0.006`) leaving the opposite shoulder,
    opposite pectoral, and all 4 lateral rib-gills on the open side 100% bare!"""
    n = 48
    rows = 14
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])
    x_cap = abs(float(J("LeftArm")[0])) - 0.006

    z_high = core.TOP - 0.006
    z_low = core.WAIST - 0.004
    z_bot = core.WAIST - 0.038
    sgn_cov = -1.0 if right_shoulder else 1.0

    z_rim = np.zeros(n, dtype=np.float64)
    for j, an in enumerate(angles):
        s_an = sgn_cov * math.sin(an)
        u_cov = float(np.clip((s_an + 0.18) / 1.18, 0.0, 1.0))
        w_cov = u_cov * u_cov * (3.0 - 2.0 * u_cov)
        z_rim[j] = z_low + (z_high - z_low) * w_cov

    ease_b = 0.023
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(rows - 1)
        for j, an in enumerate(angles):
            zz = float(z_rim[j] * (1.0 - u) + z_bot * u)
            c_sp = spine_at(min(zz, core.TOP))
            d = x_ax * math.cos(an) + y_ax * math.sin(an)
            h_hit = first_hit(c_sp, d, bvh=core.BVH_T)
            r_hit = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.32) else 0.125) + ease_b
            px = float(c_sp[0] + d[0] * r_hit)
            py = float(c_sp[1] + d[1] * r_hit)
            if abs(px) > x_cap and zz >= core.SHOULDER - 0.045:
                px = math.copysign(x_cap, px)
                dy_rel = py - float(c_sp[1])
                dy_sgn = -1.0 if dy_rel < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], min(zz, core.TOP - 0.008)]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None and float(hy) < 0.16:
                    py = float(c_sp[1]) + dy_sgn * (float(hy) + ease_b)
            if abs(px) >= 0.070 and abs(py - float(c_sp[1])) <= 0.068 and zz >= core.SHOULDER - 0.035:
                ro = np.array([px, py, core.TOP + 0.12])
                hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.26, bvh=core.BVH_T)
                if hd is not None:
                    z_surf = core.TOP + 0.12 - float(hd)
                    zz = max(zz, z_surf + ease_b) if i == 0 else (0.5 * zz + 0.5 * max(zz, z_surf + ease_b))
            Q[i, j] = [px, py, zz]

    for _ in range(2):
        Q = 0.66 * Q + 0.17 * np.roll(Q, 1, axis=1) + 0.17 * np.roll(Q, -1, axis=1)
    for i in range(rows):
        for j in range(n):
            px, py, pz = float(Q[i, j, 0]), float(Q[i, j, 1]), float(Q[i, j, 2])
            if abs(px) > x_cap and pz >= core.SHOULDER - 0.050:
                px = math.copysign(x_cap, px)
                Q[i, j, 0] = px
            c_sp = spine_at(min(pz, core.TOP))
            dx, dy = px - float(c_sp[0]), py - float(c_sp[1])
            rc = math.hypot(dx, dy)
            if rc > 1e-6:
                d_u = np.array([dx / rc, dy / rc, 0.0])
                hh = first_hit(c_sp, d_u, bvh=core.BVH_T)
                if hh is not None and hh < 0.30 and rc < float(hh) + ease_b:
                    req = float(hh) + ease_b
                    Q[i, j, 0] = math.copysign(min(x_cap, abs(float(c_sp[0]) + d_u[0] * req)), float(c_sp[0]) + d_u[0] * req) if pz >= core.SHOULDER - 0.050 else float(c_sp[0]) + d_u[0] * req
                    Q[i, j, 1] = float(c_sp[1]) + d_u[1] * req

    return Part(gid, Q, True, ["body"] * rows, paint, role="trunk")


def _proud_diagonal_sash(
    name: str,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = False,
    high_angle: float = math.pi * 0.46,
    width: float = 0.062,
    clearance: float = 0.0096,
) -> Part:
    """64-col diagonal baldric / chlamys-sash conformed `+9.6 mm` proud over `host_parts` (and bare skin when `open_torso`)."""
    s = band(name, core.WAIST - 0.018, core.SHOULDER + 0.014, width, 0.028, paint, high=high_angle, rows=7, n=64)
    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(core.WAIST - 0.09, core.TOP + 0.03))
    surf = np.vstack(surf_chunks)
    x_max = abs(float(J("LeftArm")[0])) - 0.006
    surf = surf[np.abs(surf[:, 0]) <= x_max + 0.035]
    tree = cKDTree(surf)

    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = min(x_max, (1.0 - u_sh) * 0.144 + u_sh * 0.104)
            if abs(px) > x_lim:
                px = math.copysign(x_lim, px)
                s.P[r_i, c_i, 0] = px
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(48, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                    if ok.any():
                        proj = float((nb_v[ok] @ u_out).max())
                        s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
            px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            if pz2 < core.TOP - 0.024:
                dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_xy = np.array([dx / rc, dy / rc])
                    z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                    if z_m.any():
                        tv = surf[z_m]
                        tv_d = tv[:, :2] - c2[None, :]
                        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                        sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + clr
                            if rc < r_req:
                                s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
    s.P[:, :, 0] = np.clip(s.P[:, :, 0], -x_max, x_max)
    s.role = "band"
    s.no_conform = True
    return s


def _proud_pectoral_collar(
    name: str,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = False,
    width: float = 0.112,
    drop: float = 0.082,
    scallop: float = 0.05,
    clearance: float = 0.0098,
) -> Part:
    """52-col Hellenic/Polynesian nacre or chlamys shoulder-collar (`role='band'`, clamped medial to acromion)."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.096),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.005
    sh.P[1, :, 2] += 0.0025
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.090 + (x_acromion - 0.090) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(core.CHEST - 0.05, core.TOP + 0.03))
    surf = np.vstack(surf_chunks)
    surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.035]
    if len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    sh.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    sh.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
    sh.P[:, :, 0] = np.clip(sh.P[:, :, 0], -x_acromion, x_acromion)
    sh.role = "band"
    sh.no_conform = True
    return sh


def _proud_belt(
    name: str,
    z_bot: float,
    z_top: float,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = False,
    clearance: float = 0.0094,
) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role="band")
    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(z1 - 0.035, z0 + 0.035))
    surf = np.vstack(surf_chunks)
    if len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.024
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
    b_pt.role = "band"
    b_pt.no_conform = True
    return b_pt


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, include_bare_skin: bool = False) -> Part:
    """Snap `|x| ~ 0` Wind-and-Wave bronze/nacre medallion onto chest or belt front (`0` float on M & F!)."""
    surf_chunks = []
    hp = _dense_surface_pts(host_parts)
    if hp is not None and len(hp):
        surf_chunks.append(hp)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(z_pos - 0.04, z_pos + 0.04))
    surf = np.vstack(surf_chunks)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0])
    y_front = -0.140
    m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
    if m.any():
        y_front = float(np.percentile(surf[m, 1], 6))
    p_ctr = np.array([tx, y_front - 0.0038, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, FRONT_DIR, np.array([1.0, 0.0, 0.0]), float(radius), paint, n=16, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _barnacle_pauldrons(gid: str, shell_paint: Any, bronze_paint: Any, sides: Tuple[str, ...] = (L, R)) -> List[Part]:
    """Sculpted 3D grown giant-barnacle & nacre shell pauldrons (`closed=True` solidified ribbed shell-plates + bronze rims)."""
    out: List[Part] = []
    for side in sides:
        cop = pauldron(f"{gid}_barnacle_base_{side[0]}", side, shell_paint,
                       reach=0.23, ease=0.024, flare_end=1.06, span=1.52, rows=8, n=19)
        Q = cop.P.copy()
        a_pt, e_pt = J(side + "Arm"), J(side + "ForeArm")
        ax = e_pt - a_pt
        ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
        R_p, C_p = Q.shape[:2]
        for r in range(R_p):
            u = r / float(max(R_p - 1, 1))
            dome = 0.008 * math.sin(u * math.pi)
            for c_i in range(C_p):
                v_ang = (c_i / float(max(C_p - 1, 1))) * math.pi * 5.0
                # Grown barnacle-ridge fluting & scalloped rim
                flute = 0.0042 * (0.5 + 0.5 * math.cos(v_ang)) * (0.35 + 0.65 * u)
                v = Q[r, c_i] - a_pt
                rad_v = v - ax_u * float(np.dot(v, ax_u))
                rn = float(np.linalg.norm(rad_v))
                if rn > 1e-6:
                    Q[r, c_i] = Q[r, c_i] + (rad_v / rn) * (0.010 + dome + flute)
        solid_sh = pf.solidify_plate_grid(
            f"{gid}_barnacle_sh_{side[0]}", Q, shell_paint, ref_origin=a_pt,
            thick=0.0046, rim_lip=0.0020, role="pauldron", side=side[0],
        )
        out.append(solid_sh)

        # Bronze crest-arch rim seated flush along mid-deltoid ridge
        r_mid = R_p // 2
        Q_rim = Q[max(0, r_mid - 1):min(R_p, r_mid + 2)].copy()
        for r_k in range(Q_rim.shape[0]):
            for c_k in range(Q_rim.shape[1]):
                v = Q_rim[r_k, c_k] - a_pt
                rn = max(float(np.linalg.norm(v)), 1e-6)
                Q_rim[r_k, c_k] += (v / rn) * 0.0032
        rim_pt = pf.solidify_plate_grid(
            f"{gid}_barnacle_brz_{side[0]}", Q_rim, bronze_paint, ref_origin=a_pt,
            thick=0.0036, rim_lip=0.0014, role="pauldron", side=side[0],
        )
        out.append(rim_pt)
    return out


def _gill_vent_linothorax(gid: str, lino_paint: Any, bronze_paint: Any, nacre_paint: Any) -> Tuple[Part, List[Part]]:
    """Laminated sea-flax `armor.linothorax.twill` corselet (`TOP - 0.004 .. WAIST - 0.048`) with sculpted lateral
    rib-gill ventilation scallop arches framed in hammered bronze & nacre!"""
    zt = core.TOP - 0.004
    zb = core.WAIST - 0.048
    trunk = torso_tube(f"{gid}_lino", zt, zb, 0.023, lino_paint, n=52, rows=22, iters=2)
    P_g = trunk.P.copy()
    R_cnt, C_cnt = P_g.shape[:2]
    angles = np.linspace(0.0, 2.0 * math.pi, C_cnt, endpoint=False)
    cos_a = np.cos(angles)
    sin_a = np.sin(angles)
    z_rows = np.array([float(P_g[r, :, 2].mean()) for r in range(R_cnt)])
    z_span = max(0.08, zt - zb)

    for r in range(R_cnt):
        u = float(np.clip((zt - z_rows[r]) / z_span, 0.0, 1.0))
        c2 = spine_at(z_rows[r])[:2]
        d_xy = P_g[r, :, :2] - c2
        rad = np.linalg.norm(d_xy, axis=1)
        u_dir = d_xy / np.maximum(rad[:, None], 1e-6)
        # Smooth female sternum bridge + laminated twill step-bands + lateral gill-vent louver scallops
        pec_mask = (cos_a < -0.68) & (np.abs(sin_a) >= 0.16) & (np.abs(sin_a) <= 0.54)
        if pec_mask.any() and 0.08 <= u <= 0.68:
            y_front_pec = float(np.percentile(P_g[r, pec_mask, 1], 15))
            for ci in np.nonzero(cos_a < -0.80)[0]:
                bw = ((float(-cos_a[ci]) - 0.80) / 0.20) ** 1.35
                y_t = y_front_pec - 0.003 * bw
                if P_g[r, ci, 1] > y_t:
                    P_g[r, ci, 1] = (1.0 - 0.85 * bw) * P_g[r, ci, 1] + 0.85 * bw * y_t
            d_xy = P_g[r, :, :2] - c2
            rad = np.linalg.norm(d_xy, axis=1)
            u_dir = d_xy / np.maximum(rad[:, None], 1e-6)

        lat_w = np.exp(-((np.abs(sin_a) - 0.92) / 0.20) ** 2)
        gill_zone = 1.0 if (0.34 <= u <= 0.78) else 0.0
        # 4 horizontal bronze-louvered gill-vent arches over the lateral rib-gills
        louver = 0.0055 * (0.5 + 0.5 * math.cos((u - 0.34) / 0.44 * 4.0 * 2.0 * math.pi)) * lat_w * gill_zone
        epomides_shelf = 0.0050 * (1.0 if u < 0.36 else 0.0) * np.clip(-cos_a, 0.0, 1.0)
        P_g[r, :, :2] = c2 + u_dir * (rad + louver + epomides_shelf)[:, None]

    trunk.P = P_g
    trunk.role = "trunk"

    # Add solid bronze-and-nacre lateral gill-vent louver frames seated flush onto left & right rib flanks
    frames_out: List[Part] = []
    for sgn, stag in ((1.0, "L"), (-1.0, "R")):
        R_f, C_f = 6, 9
        Q_f = np.zeros((R_f, C_f, 3), dtype=np.float64)
        zs_f = np.linspace(core.CHEST + 0.015, core.WAIST + 0.018, R_f)
        angs_f = np.linspace(0.32 * math.pi, 0.68 * math.pi, C_f) if sgn > 0 else np.linspace(1.32 * math.pi, 1.68 * math.pi, C_f)
        for ri, zf in enumerate(zs_f):
            r_near = int(np.argmin(np.abs(z_rows - zf)))
            c2 = spine_at(zf)[:2]
            for cj, af in enumerate(angs_f):
                c_near = int(round((af / (2.0 * math.pi)) * C_cnt)) % C_cnt
                base_pt = P_g[r_near, c_near]
                dv = base_pt[:2] - c2
                dn = max(float(np.linalg.norm(dv)), 1e-6)
                scallop_arch = 0.0035 * math.sin(cj / float(C_f - 1) * math.pi)
                Q_f[ri, cj] = [base_pt[0] + (dv[0] / dn) * (0.0032 + scallop_arch),
                               base_pt[1] + (dv[1] / dn) * (0.0032 + scallop_arch),
                               zf]
        fr_pt = pf.solidify_plate_grid(
            f"{gid}_gillvent_{stag}", Q_f, bronze_paint if stag == "L" else nacre_paint,
            ref_origin=spine_at(core.CHEST - 0.02), thick=0.0035, rim_lip=0.0014, role="band", no_conform=True,
        )
        frames_out.append(fr_pt)
    return trunk, frames_out


def _hyk_cuffs_or_vambraces(gid: str, paint: Any, trim_paint: Any = None, f0: float = 0.48, f1: float = 0.94, solid_plate: bool = False) -> List[Part]:
    """28-col wrist/forearm bracers, rope wraps, or solid forged bronze/nacre vambraces (`+7.3 mm` over tapered sleeves)."""
    if solid_plate:
        return pf.forged_vambraces(gid, paint, trim_paint=trim_paint or paint, couter=True)
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1, ease=0.0085, flare=0.003, rows=9, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            boost = 0.0038 if r_i == R_c - 1 else (0.0080 if r_i == 0 else 0.0073)
            c28.P[r_i] = ctr + d * ((nrm + boost) / np.maximum(nrm, 1e-6))
        out.append(c28)
        if trim_paint is not None:
            for kb, fb in enumerate((f0 + 0.08, f1 - 0.08)):
                bg = sleeve(f"{gid}_ring{kb}_{side[0]}", side, trim_paint, f0=fb - 0.03, f1=fb + 0.03,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)
    return out


def _hyk_kilt_or_pareo(gid: str, paint: Any, hem_z: float, flare: float = 0.11, rows: int = 16) -> Part:
    """Open-seat Hellenic chiton-skirt / Polynesian pareo wrap (`WAIST + 0.020 .. hem_z`, `legged=False`)."""
    return torso_tube(
        gid, core.WAIST + 0.020, float(hem_z), 0.021, paint,
        n=44, rows=rows,
        hang_from=core.WAIST - 0.028,
        flare=flare,
        group_below=core.CROTCH + 0.025,
        hull_from=core.WAIST + 0.010,
    )


def _hyk_trousers(gid: str, paint: Any, cuff: Optional[float] = None, ease: float = 0.013, bag: float = 0.007) -> List[Part]:
    cuff_use = (core.ANKLE + 0.028) if cuff is None else float(cuff)
    pts = list(trousers(gid, paint, ease=ease, ease_end=0.0078, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _hyk_greaved_sandals(gid: str, sole_paint: Any, strap_paint: Any, greave_paint: Any, trim_paint: Any = None) -> List[Part]:
    """Anatomical strapped sandals (`hides <= 40`) + solid double-sided forged bronze/nacre `ocreae` shin-greaves!"""
    pts = list(sandal(gid, sole_paint, strap_paint, guard=True, laces=2, strap_paint2=trim_paint))
    for s in (L, R):
        foot, knee = J(s + "Foot"), J(s + "Leg")
        a = foot + (knee - foot) * 0.24
        b = foot + (knee - foot) * 0.80
        x, y = frame(b - a)
        front_a = math.atan2(-y[1], -x[1])
        raw_g = limb_tube(f"{gid}_ocrea_raw_{s[0]}", a, b, 0.0155, greave_paint, n=15, rows=9,
                          arc=(front_a - 0.52 * math.pi, front_a + 0.52 * math.pi))
        Q_g = raw_g.P.copy()
        ctr_ref = 0.5 * (a + b)
        # Sharp classical Greek anterior tibial crest keel
        C_g = Q_g.shape[1]
        for ri in range(Q_g.shape[0]):
            u_r = ri / float(max(Q_g.shape[0] - 1, 1))
            knee_lip = 0.0055 if ri == Q_g.shape[0] - 1 else (0.0025 if ri == Q_g.shape[0] - 2 else 0.0)
            for cj in range(C_g):
                u_c = abs((cj / float(C_g - 1)) - 0.5) * 2.0
                keel = 0.0065 * ((1.0 - u_c) ** 2.4) * math.sin(u_r * math.pi * 0.92 + 0.12)
                dv = Q_g[ri, cj, :2] - ctr_ref[:2]
                dn = max(float(np.linalg.norm(dv)), 1e-6)
                Q_g[ri, cj, :2] += (dv / dn) * (keel + knee_lip)
        solid_g = pf.solidify_plate_grid(
            f"{gid}_ocrea_{s[0]}", Q_g, greave_paint, ref_origin=ctr_ref,
            thick=0.0038, rim_lip=0.0016, side=s[0],
        )
        pts.append(solid_g)
    return pts


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0185,
    rows: int = 15,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium dome (`f_brow >= 0.64`, `f_low = -0.09`, zero ogive spires!)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.64)
    ease_use = max(float(ease), 0.0170)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.56
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (f_brow_use - float(f_low)) * (w ** 0.78)

    rim_pts = np.zeros((n, 3), dtype=np.float64)
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        he = first_hit(c_sph, d)
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease_use
        f0 = float(f_rim[j])
        c_ray0 = a + (b - a) * max(f0, 0.18)
        h0 = first_hit(c_ray0, d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        z0_rel = float(np.dot(v0, up))
        r0_hor = float(np.dot(v0, d))
        phi0 = math.atan2(z0_rel, max(r0_hor, 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s)
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _welded_petasos(gid: str, crown_paint: Any, brim_paint: Any, width: float = 0.095, droop: float = 0.024) -> List[Part]:
    """Hellenic-Polynesian plaited sea-reed *petasos* sun-hat (`Gate 2E` clean, welded brim with `0` gap)."""
    bowl = _spherical_skull_dome(f"{gid}_crown", crown_paint, f_brow=0.65, f_low=-0.08, ease=0.0175)
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_use = max(0.65, float(f_eyes) + 0.12)
    c = a + (b - a) * f_use
    n = 40
    rows = 6
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    cp = bowl.P
    Rh, Ch = cp.shape[:2]
    htris = []
    hverts = cp.reshape(-1, 3)
    for ir in range(Rh - 1):
        for jc in range(Ch):
            j1 = (jc + 1) % Ch
            v00, v10 = ir * Ch + jc, (ir + 1) * Ch + jc
            v11, v01 = (ir + 1) * Ch + j1, ir * Ch + j1
            htris.append((v00, v10, v11))
            htris.append((v00, v11, v01))
    crown_bvh = core.FastBVH(hverts, np.array(htris, dtype=np.int32))

    inner_rs = []
    for d in ds:
        t_in = crown_bvh.ray_cast(c + d * 0.25, -d, maxd=0.23)
        r_in = (0.25 - float(t_in)) - 0.0028 if t_in is not None else ((first_hit(c, d) or 0.096) + 0.015)
        inner_rs.append(r_in)

    Q_b = np.zeros((rows, n, 3), dtype=np.float64)
    for k in range(rows):
        s = 1.0 - k / float(max(rows - 1, 1))
        for j, (d, r0) in enumerate(zip(ds, inner_rs)):
            Q_b[k, j] = c + d * (r0 + s * float(width)) - up * (float(droop) * (s ** 1.65))
    brim_pt = pf.solidify_plate_grid(
        f"{gid}_brim", Q_b, brim_paint, ref_origin=c - up * 0.05, thick=0.0032, rim_lip=0.0012, rigid_joint="Head"
    )
    return [bowl, brim_pt]


def _nacre_scallop_diadem(gid: str, band_paint: Any, shell_paint: Any, tall_fan: bool = False) -> List[Part]:
    """Snug bare-head diadem/fillet (`ease=0.0045, flare=0.003`, `Gate 2D <= 7.5 mm`) + sculpted 3D iridescent nacre scallop crest."""
    cb = crown_band(f"{gid}_fillet", band_paint, f0=0.58, f1=0.73, ease=0.0045, flare=0.003)
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    # Anchor sculpted double-sided nacre scallop fan directly into the front/upper diadem wall
    f_anc = max(0.66, float(f_eyes) + 0.13)
    c_anc = a + (b - a) * f_anc
    h_fr = first_hit(c_anc, -bk)
    r_fr = (float(h_fr) if (h_fr is not None and 0.04 < h_fr < 0.16) else 0.098) + 0.0042
    p_root = np.array([0.0, float((c_anc - bk * r_fr)[1]) + 0.0018, float(c_anc[2])], dtype=np.float64)

    n_r, n_c = 7, 17
    r_in, r_out = 0.012, (0.092 if tall_fan else 0.058)
    spread = 1.25 if tall_fan else 1.05
    Q_fan = np.zeros((n_r, n_c, 3), dtype=np.float64)
    tilt_up = up * 0.94 - bk * 0.34
    tilt_up /= np.linalg.norm(tilt_up)
    for ri in range(n_r):
        t = ri / float(n_r - 1)
        rr = r_in + (r_out - r_in) * t
        for cj in range(n_c):
            uf = (cj / float(n_c - 1)) * 2.0 - 1.0
            ang = uf * spread
            flute = 0.0045 * math.cos(uf * math.pi * 6.0) * t
            Q_fan[ri, cj] = p_root + left * (math.sin(ang) * (rr + flute)) + tilt_up * (math.cos(ang) * (rr + flute)) - bk * (0.004 * (1.0 - uf * uf) * t)

    fan_pt = pf.solidify_plate_grid(
        f"{gid}_scallop_fan", Q_fan, shell_paint, ref_origin=c_anc, thick=0.0038, rim_lip=0.0015, rigid_joint="Head"
    )
    return [cb, fan_pt]


def _corinthian_open_visor_helm(gid: str, bowl_paint: Any, trim_paint: Any, crest_paint: Any) -> List[Part]:
    """Spherical Mycenaean/Corinthian bronze-and-nacre war-helm with outside-in raycast nasal & cheek-guards (`>= +19 mm` nose clearance!)."""
    bowl = pf.forged_skull_bowl(f"{gid}_bowl", bowl_paint, f_brow=0.64, f_low=-0.10, ease=0.0185, medial_comb=0.003)
    cr = crest(f"{gid}_crest", 0.068, crest_paint, thick=0.014, host_part=bowl)

    # Sculpted solid double-sided Corinthian cheek-guards + nasal bar cast OUTSIDE-IN so oral bag is never hit!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    hc = a + up * (0.50 * h_span)

    parts = [bowl, cr]
    for sgn, stag in ((-1.0, "L"), (1.0, "R")):
        R_ck, C_ck = 8, 9
        Q_ck = np.zeros((R_ck, C_ck, 3), dtype=np.float64)
        for ri in range(R_ck):
            vf = ri / float(R_ck - 1)
            f_cur = 0.62 * (1.0 - vf) + (-0.06) * vf
            c_ax = a + up * (f_cur * h_span)
            az_lo = sgn * (0.18 + 0.06 * (1.0 - vf)) * math.pi
            az_hi = sgn * (0.54 - 0.05 * vf) * math.pi
            az_seq = np.linspace(min(az_lo, az_hi), max(az_lo, az_hi), C_ck)
            for cj, az in enumerate(az_seq):
                d_r = math.cos(az) * fwd + math.sin(az) * rgt
                t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
                r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.106
                Q_ck[ri, cj] = c_ax + d_r * (r_skin + 0.0205)
        ck_pt = pf.solidify_plate_grid(
            f"{gid}_cheek_{stag}", Q_ck, trim_paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head"
        )
        parts.append(ck_pt)
    return parts


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `>= +55.0 mm` outer face on `Spine2`) + flush `5x7` lashing mat."""
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.035)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.015)

    rows_p, n_half = 9, 8
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            camber = -0.0020 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.016), zz]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * rows_m, pad_paint, rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True

    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _dorsal_box(
    name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030
) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring_arr * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _mount_blob_on_pad(
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0030
) -> Tuple[Part, np.ndarray]:
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _dorsal_sea_cloak(name: str, z_bot: float, paint: Any, host_torso: Any = None, span: float = 0.50, flare: float = 0.090) -> Part:
    """Pure cloth dorsal sea-chlamys / trierarch mantle (`0` rigid sub-parts, `< 36 mm` scapular clearance, `Hips` chains)."""
    _ = host_torso
    return cape(name, float(z_bot), paint, span=span, ease=0.028, flare=flare, back_push=0.020)


def _hyk_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pnt = getattr(pt, "paint", None)
        if isinstance(pnt, dict) and "_pbr" in pnt:
            merged_pbr = dict(pnt["_pbr"])
            merged_pbr.update(getattr(pt, "pbr", None) or {})
            pt.pbr = merged_pbr
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="hykkousoi",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        ent["gill_safe"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
        if isinstance(ent.get("hides"), list):
            ent["hides"] = [hp for hp in ent["hides"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 3. FOURTEEN SYMMETRIC M+F HYKKOUSOI TIERS (`84M + 84F = 168` 1K PBR + `UV2` GARMENTS)
# ===========================================================================================================
HYKKOUSOI_TIERS: List[Tuple[str, float]] = [
    ("peasant",                      0.145000),
    ("ys_pearl_nacre_diver",         0.115000),
    ("trade",                        0.105000),
    ("tethis_arcology_salvager",     0.090000),
    ("nereus_coal_placer_miner",     0.085000),
    ("ybera_ranj_spice_planter",     0.080000),
    ("nephtos_freeport_shipwright",  0.075000),
    ("pontus_sulfur_peltast",        0.070000),
    ("trigon_karst_hoplite",         0.065000),
    ("tethis_trireme_marine",        0.055000),
    ("amphitriton_abyssal_priest",   0.035000),
    ("hookfleet_mira_truce_captain", 0.035000),
    ("noble",                        0.045000),
    ("hero_archon_jathrocles",       0.000000),  # strictly LAST in `tiers`!
]

HYKKOUSOI_TIER_LABELS: Dict[str, str] = {
    "peasant":                      "Ys Olive & Sea-Flax Bench Sailor (H1)",
    "ys_pearl_nacre_diver":         "Ys Reef-Lagoon Pearl & Nacre Diver (H1)",
    "trade":                        "Corbita Sea-Factor & Harbour Naukleros (H1/H2)",
    "tethis_arcology_salvager":     "Tethis Arcology-Rib Salvage Rigger (H2)",
    "nereus_coal_placer_miner":     "Nereus & Vai Pou Coal-Barge & Gold-Placer Perioikos (H5)",
    "ybera_ranj_spice_planter":     "Ybera NE Throne Ranj-Spice & Sugar Cleruch (H6)",
    "nephtos_freeport_shipwright":  "Nephtos Shipyard & Smuggler-Freeport Master (H7)",
    "pontus_sulfur_peltast":        "Pontus & Kyra Fumarole Sulfur Peltast (H4)",
    "trigon_karst_hoplite":         "Trigon Karst-Narrows Phalangite Hoplite (H3)",
    "tethis_trireme_marine":        "Tethis Trireme Epibates Deck-Marine (H2)",
    "amphitriton_abyssal_priest":   "Amphitriton Submarine-Shrine Hierophant (H1)",
    "hookfleet_mira_truce_captain": "Hookfleet Port Mira 50-km Truce-Captain (H8)",
    "noble":                        "Synedrion Trierarch & Hetanini-Court Eupatrid (H1)",
    "hero_archon_jathrocles":       "Archon Jathrocles of the Amphitriton (Hero)",
}


def build_hykkousoi_for_sex(sex: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}

    def _reg(
        tid: str,
        h_e: Dict[str, Any],
        t_e: Dict[str, Any],
        g_e: Dict[str, Any],
        l_e: Dict[str, Any],
        f_e: Dict[str, Any],
        b_e: Dict[str, Any],
        hold: Dict[str, Any],
        extra: Optional[Dict[str, Any]] = None,
    ) -> None:
        items.extend([h_e, t_e, g_e, l_e, f_e, b_e])
        of: Dict[str, Any] = {
            "head":   h_e["id"],
            "torso":  t_e["id"],
            "gloves": g_e["id"],
            "legs":   l_e["id"],
            "feet":   f_e["id"],
            "back":   b_e["id"],
            "hold":   hold,
        }
        if extra:
            of.update(extra)
        outfits[tid] = of
        gc.collect()

    # Shared canonical materials
    p_bronze = P("hyk_bronze", 0.03, fabric="metal.bronze")
    p_bronze_dk = P("hyk_bronze_dark", 0.04, fabric="metal.bronze")
    p_verdigris = P("hyk_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_gold = P("hyk_gold", 0.02, fabric="metal.gold")
    p_nacre = P("hyk_nacre_pearl", 0.03, fabric="shell.nacre")
    p_nacre_rose = P("hyk_nacre_rose", 0.03, fabric="shell.nacre")
    p_nacre_aqua = P("hyk_nacre_aqua", 0.03, fabric="shell.nacre")
    p_barnacle = P("hyk_barnacle_chalk", 0.05, fabric="armor.salvage.ark_barnacle")
    p_kelp = P("hyk_kelp_dark", 0.05, fabric="cloth.kelp.oilskin")
    p_olive = P("hyk_olive_wood", 0.06, fabric="leather.buckskin")
    p_pigskin = P("hyk_salvage_pig", 0.05, fabric="leather.foundry.pigskin")

    # =======================================================================================================
    # 1. `peasant` — Ys Olive & Sea-Flax Bench Sailor (`open_torso=True` #1: rib-gills exposed!)
    # =======================================================================================================
    p_h1_hat = P("hyk_flax_ecru", 0.06, [
        B("bottom", 0.0, 0.03, "hyk_wind_wave", "hyk_aril_blue", "hyk_flax_ecru", 0.05),
    ], fabric="cloth.linen.sea")
    h1_h = _hyk_compile(
        f"hyk_{sex}_peasant_petasos", "Marmarion Plaited Sea-Reed Petasos", "head",
        _tag_pbr(_welded_petasos(f"hyk_{sex}_peasant_petasos", p_h1_hat, p_h1_hat, width=0.092),
                 pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.35),
        covers_hair=True,
    )

    p_h1_lin = P("hyk_sea_linen", 0.05, [
        B("top", 0.0, 0.025, "hyk_wind_wave", "hyk_aril_blue", "hyk_sea_linen", 0.05),
        B("bottom", 0.0, 0.03, "solid", "hyk_aril_blue"),
    ], fabric="cloth.linen.sea")
    p_h1_rope = P("hyk_olive_wood", 0.06, [B("top", 0.0, 0.015, "solid", "hyk_aril_blue")], fabric="leather.buckskin")
    h1_t_pts: List[Part] = []
    if sex == "m":
        ex1 = _tag_pbr(_hyk_one_shoulder_exomis(f"hyk_{sex}_peasant_exomis_b", p_h1_lin),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.28)
        h1_t_pts.append(ex1)
    else:
        st1 = _hyk_gill_safe_strophion(f"hyk_{sex}_peasant_stroph", p_h1_lin)
        sh1 = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_peasant_sash", p_h1_lin, [st1], include_bare_skin=True, width=0.066),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.38)
        h1_t_pts.extend([st1, sh1])
    h1_t_pts.append(_proud_belt(f"hyk_{sex}_peasant_belt", core.WAIST - 0.034, core.WAIST + 0.018, p_h1_rope, h1_t_pts, include_bare_skin=True))
    h1_t = _hyk_compile(f"hyk_{sex}_peasant_exomis", "Ys Sea-Flax Open-Gill Exomis & Cord Belt", "torso", h1_t_pts, open_torso=True)

    h1_g = _hyk_compile(
        f"hyk_{sex}_peasant_wraps", "Hemp-Cordage Oarsman Wrist Wraps", "gloves",
        _hyk_cuffs_or_vambraces(f"hyk_{sex}_peasant_wraps", p_h1_rope, f0=0.58, f1=0.92),
    )

    p_h1_kilt = P("hyk_sea_linen", 0.05, [
        B("bottom", 0.0, 0.08, "hyk_wind_wave", "hyk_aril_blue", "hyk_sea_linen", 0.08),
    ], fabric="cloth.linen.sea")
    h1_l = _hyk_compile(
        f"hyk_{sex}_peasant_kilt", "Sea-Bleached Flax Chiton-Skirt", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_peasant_kilt", p_h1_kilt, core.KNEE + 0.03),
                  pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.40)],
        legged=False,
    )

    h1_f = _hyk_compile(
        f"hyk_{sex}_peasant_sandals", "Strapped Olive-Hide Sea Sandals", "feet",
        sandal(f"hyk_{sex}_peasant_sandals", p_olive, P("hyk_aril_blue", 0.05, fabric="leather.buckskin"), guard=True, laces=2),
    )

    h1_pad, h1_pm = _dorsal_pad(f"hyk_{sex}_peasant_quiver", p_olive, size=(0.18, 0.040, 0.22), host_torso=h1_t_pts)
    h1_qv, _ = _dorsal_box(f"hyk_{sex}_peasant_qbox", h1_pm, 0.0, 0.02, 0.11, 0.24, 0.075, p_olive)
    h1_amph, _ = _mount_blob_on_pad(f"hyk_{sex}_peasant_olive_jar", h1_pm, -0.04, -0.055, (0.085, 0.085, 0.14),
                                    P("hyk_aril_pale", 0.04, fabric="ceramic.mask.porcelain"))
    h1_b = _hyk_compile(f"hyk_{sex}_peasant_quiver", "Toxotes Reed Quiver & Olive-Oil Flask", "back", _lock_dorsal([*h1_pad, h1_qv, h1_amph]))

    _reg("peasant", h1_h, h1_t, h1_g, h1_l, h1_f, h1_b, {"L": "msh_hykkousoi_toxotes_horn_bow"})

    # =======================================================================================================
    # 2. `ys_pearl_nacre_diver` — Ys Reef-Lagoon Pearl & Nacre Diver (`open_torso=True` #2: full rib-gills bare!)
    # =======================================================================================================
    h2_h = _hyk_compile(
        f"hyk_{sex}_diver_band", "Kallipolis Nacre-Shell & Kelp Dive Fillet", "head",
        _tag_pbr(_nacre_scallop_diadem(f"hyk_{sex}_diver_band", p_kelp, p_nacre_aqua, tall_fan=False),
                 pattern="nacre/banded-trim", pat_albedo_mix=0.52),
        covers_hair=False,
    )

    h2_t_pts: List[Part] = []
    if sex == "f":
        st2 = _tag_pbr(_hyk_gill_safe_strophion(f"hyk_{sex}_diver_stroph", p_nacre_aqua),
                       pattern="nacre/pearl-mosaic", pat_albedo_mix=0.55)
        h2_t_pts.append(st2)
    b2_l = _proud_diagonal_sash(f"hyk_{sex}_diver_baldric_l", p_kelp, h2_t_pts, include_bare_skin=True, high_angle=math.pi * 0.45, width=0.046)
    b2_r = _proud_diagonal_sash(f"hyk_{sex}_diver_baldric_r", p_kelp, [*h2_t_pts, b2_l], include_bare_skin=True, high_angle=-math.pi * 0.45, width=0.046)
    belt2 = _tag_pbr(_proud_belt(f"hyk_{sex}_diver_belt", core.WAIST - 0.032, core.WAIST + 0.018, p_nacre_rose, [*h2_t_pts, b2_l, b2_r], include_bare_skin=True),
                     pattern="nacre/banded-trim", pat_albedo_mix=0.58)
    med2 = _centerline_medallion(f"hyk_{sex}_diver_shell_boss", 0.56 * core.CHEST + 0.44 * core.WAIST, 0.032, p_nacre, [*h2_t_pts, b2_l, b2_r], include_bare_skin=True)
    h2_t_pts.extend([b2_l, b2_r, belt2, med2])
    h2_t = _hyk_compile(f"hyk_{sex}_diver_harness", "Oiled-Kelp & Iridescent Nacre Open-Gill Dive Harness", "torso", h2_t_pts, open_torso=True)

    h2_g = _hyk_compile(
        f"hyk_{sex}_diver_bracers", "Shagreen & Pearl-Shell Oyster-Knife Bracers", "gloves",
        _tag_pbr(_hyk_cuffs_or_vambraces(f"hyk_{sex}_diver_bracers", P("hyk_nacre_aqua", 0.04, fabric="leather.shagreen.rayskin"),
                                         trim_paint=p_bronze, f0=0.52, f1=0.92),
                 pattern="nacre/shell-inlay", pat_albedo_mix=0.45),
    )

    p_h2_pareo = P("hyk_aril_pale", 0.04, [
        B("bottom", 0.0, 0.07, "hyk_nacre_band", "hyk_nacre_pearl", "hyk_aril_blue", 0.07),
    ], fabric="cloth.kelp.oilskin")
    h2_l = _hyk_compile(
        f"hyk_{sex}_diver_pareo", "Oiled Sea-Linen & Nacre-Trimmed Reef Pareo", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_diver_pareo", p_h2_pareo, core.CROTCH - 0.14, flare=0.08, rows=13),
                  pattern="nacre/banded-trim", pat_albedo_mix=0.42)],
        legged=False,
    )

    h2_f = _hyk_compile(
        f"hyk_{sex}_diver_sandals", "Reef-Walker Kelp & Nacre-Buckle Sandals", "feet",
        sandal(f"hyk_{sex}_diver_sandals", p_kelp, p_nacre_aqua, guard=False, laces=3, strap_paint2=p_bronze),
    )

    h2_pad, h2_pm = _dorsal_pad(f"hyk_{sex}_diver_creel", p_kelp, size=(0.19, 0.042, 0.22), host_torso=h2_t_pts)
    h2_bsk, _ = _dorsal_box(f"hyk_{sex}_diver_oyster_creel", h2_pm, 0.01, 0.0, 0.16, 0.22, 0.10,
                            _tag_pbr(P("hyk_nacre_rose", 0.04, fabric="shell.nacre"), pattern="nacre/pearl-mosaic", pat_albedo_mix=0.60))
    h2_wt, _ = _mount_blob_on_pad(f"hyk_{sex}_diver_sinkstone", h2_pm, -0.09, 0.0, (0.09, 0.07, 0.07), p_bronze_dk)
    h2_b = _hyk_compile(f"hyk_{sex}_diver_creel", "Porphyra Pearl-Oyster Catch Creel & Bronze Dive-Weight", "back",
                        _lock_dorsal([*h2_pad, h2_bsk, h2_wt]))

    _reg("ys_pearl_nacre_diver", h2_h, h2_t, h2_g, h2_l, h2_f, h2_b, {"R": "msh_hykkousoi_akontion"})

    # =======================================================================================================
    # 3. `trade` — Corbita Sea-Factor & Harbour Naukleros (`Ys` / `Tethis`)
    # =======================================================================================================
    p_h3_cap = P("hyk_aril_blue", 0.04, [
        B("bottom", 0.0, 0.04, "hyk_meander", "hyk_nacre_pearl", "hyk_bay_purple", 0.05),
    ], fabric="cloth.linen.sea")
    h3_h = _hyk_compile(
        f"hyk_{sex}_trade_pilos", "Naukleros Azure & Nacre-Meander Merchant Pilos", "head",
        [_tag_pbr(_spherical_skull_dome(f"hyk_{sex}_trade_pilos", p_h3_cap, f_brow=0.64, f_low=-0.08, crown_lift=0.019),
                  pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.45)],
        covers_hair=True,
    )

    p_h3_tun = P("hyk_sea_linen", 0.04, [
        B("bottom", 0.0, 0.06, "hyk_meander", "hyk_bay_purple", "hyk_sea_linen", 0.06),
    ], fabric="cloth.linen.sea")
    h3_tr = torso_tube(f"hyk_{sex}_trade_chiton_tr", core.TOP - 0.004, core.WAIST - 0.046, 0.023, p_h3_tun, n=48, rows=18)
    h3_col = stand_collar(f"hyk_{sex}_trade_col", P("hyk_aril_blue", 0.03, fabric="cloth.linen.sea"), high=0.032)
    h3_slv = _hyk_sleeves(f"hyk_{sex}_trade_chiton", P("hyk_aril_pale", 0.04, fabric="cloth.linen.sea"), f_end=0.65, rows=11)
    _pre_expand_trunk_for_sleeves(h3_tr, h3_slv)
    p_h3_him = P("hyk_bay_purple", 0.04, [
        B("top", 0.0, 0.02, "solid", "hyk_gold"),
        B("bottom", 0.0, 0.02, "solid", "hyk_gold"),
    ], fabric="cloth.silk.slub")
    h3_sash = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_trade_himation", p_h3_him, [h3_tr], width=0.088, clearance=0.0102),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.42)
    h3_belt = _tag_pbr(_proud_belt(f"hyk_{sex}_trade_belt", core.WAIST - 0.040, core.WAIST + 0.022, p_bronze, [h3_tr, h3_sash], clearance=0.0098),
                       pattern="nacre/shell-inlay", pat_albedo_mix=0.40)
    h3_t = _hyk_compile(f"hyk_{sex}_trade_chiton", "Corbita Sea-Factor Chiton & Bay-Purple Himation Sash", "torso",
                        [h3_tr, h3_col, *h3_slv, h3_sash, h3_belt])

    h3_g = _hyk_compile(
        f"hyk_{sex}_trade_cuffs", "Braided Bronze & Nacre Signet Cuffs", "gloves",
        _tag_pbr(_hyk_cuffs_or_vambraces(f"hyk_{sex}_trade_cuffs", P("hyk_bay_purple", 0.04, fabric="leather.polished"),
                                         trim_paint=p_gold, f0=0.56, f1=0.94),
                 pattern="nacre/banded-trim", pat_albedo_mix=0.45),
    )

    p_h3_sk = P("hyk_aril_blue", 0.04, [
        B("bottom", 0.0, 0.09, "hyk_meander", "hyk_nacre_pearl", "hyk_bay_purple", 0.08),
    ], fabric="cloth.linen.sea")
    h3_l = _hyk_compile(
        f"hyk_{sex}_trade_skirt", "Pleated Aril-Blue & Nacre-Meander Chiton Skirt", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_trade_skirt", p_h3_sk, core.ANKLE + 0.08, flare=0.12, rows=20),
                  pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.46)],
        legged=False,
    )

    h3_f = _hyk_compile(
        f"hyk_{sex}_trade_boots", "Kallipolis Gilded Leather Harbour Boots", "feet",
        boots(f"hyk_{sex}_trade_boots", p_olive, P("hyk_bay_purple", 0.04, fabric="leather.polished"), top=0.34, cuff_paint=p_bronze),
    )

    h3_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_trade_cloak", core.KNEE - 0.02, p_h3_him, host_torso=[h3_tr, h3_sash]),
                     pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.48)
    h3_b = _hyk_compile(f"hyk_{sex}_trade_cloak", "Naukleros Murex-Purple & Wind-Wave Sea Cloak", "back", [h3_cp])

    _reg("trade", h3_h, h3_t, h3_g, h3_l, h3_f, h3_b, {"R": "msh_hykkousoi_xiphos", "L": "msh_hykkousoi_thureos_shield"})

    # =======================================================================================================
    # 4. `tethis_arcology_salvager` — Tethis Arcology-Rib Salvage Rigger (`open_torso=True` #3!)
    # =======================================================================================================
    h4_helm_pts = pf.forged_galea(
        f"hyk_{sex}_salvager_cap", p_bronze_dk, p_verdigris,
        cheek_guards=False, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(h4_helm_pts, pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.32, metallic=0.88, roughness=0.34)
    h4_h = _hyk_compile(f"hyk_{sex}_salvager_cap", "Nauplia Salvage-Forge Bronze Hard-Casque", "head", h4_helm_pts, covers_hair=True)

    h4_t_pts: List[Part] = []
    if sex == "f":
        h4_t_pts.append(_hyk_gill_safe_strophion(f"hyk_{sex}_salvager_stroph", p_pigskin))
    h4_sh_l = _proud_diagonal_sash(f"hyk_{sex}_salvager_rig_l", p_pigskin, h4_t_pts, include_bare_skin=True, high_angle=math.pi * 0.44, width=0.056)
    h4_sh_r = _proud_diagonal_sash(f"hyk_{sex}_salvager_rig_r", p_verdigris, [*h4_t_pts, h4_sh_l], include_bare_skin=True, high_angle=-math.pi * 0.44, width=0.048)
    h4_pld = _barnacle_pauldrons(f"hyk_{sex}_salvager_pld", p_barnacle, p_bronze_dk, sides=(L,))
    h4_blt = _proud_belt(f"hyk_{sex}_salvager_belt", core.WAIST - 0.038, core.WAIST + 0.022, p_bronze_dk, [*h4_t_pts, h4_sh_l, h4_sh_r], include_bare_skin=True)
    h4_t_pts.extend([h4_sh_l, h4_sh_r, *h4_pld, h4_blt])
    h4_t = _hyk_compile(f"hyk_{sex}_salvager_harness", "Tethis Crane-Rigger Open-Gill Pigskin & Barnacle Harness", "torso", h4_t_pts, open_torso=True)

    h4_g = _hyk_compile(
        f"hyk_{sex}_salvager_gloves", "Arcology-Scrap Riveted Pigskin Gauntlets", "gloves",
        pf.forged_plate_gauntlets(f"hyk_{sex}_salvager_gloves", p_pigskin, p_bronze_dk, finger_paint=p_pigskin, couter=False),
    )

    h4_l = _hyk_compile(
        f"hyk_{sex}_salvager_trews", "Tarred Canvas & Pigskin Salvage Breeches", "legs",
        _hyk_trousers(f"hyk_{sex}_salvager_trews", P("hyk_coal_slate", 0.05, [
            B("bottom", 0.0, 0.05, "solid", "hyk_salvage_pig"),
        ], fabric="cloth.oilskin.tarred_seams")),
        legged=True,
    )

    h4_f = _hyk_compile(
        f"hyk_{sex}_salvager_boots", "Bronze-Capped Drydock Salvage Boots", "feet",
        boots(f"hyk_{sex}_salvager_boots", p_kelp, p_pigskin, top=0.38, cuff_paint=p_bronze_dk),
    )

    h4_pad, h4_pm = _dorsal_pad(f"hyk_{sex}_salvager_rig", p_pigskin, size=(0.20, 0.044, 0.24), host_torso=h4_t_pts)
    h4_winch, _ = _dorsal_box(f"hyk_{sex}_salvager_block", h4_pm, 0.02, 0.0, 0.17, 0.21, 0.095, p_bronze_dk)
    h4_coil, _ = _mount_blob_on_pad(f"hyk_{sex}_salvager_hawser", h4_pm, -0.08, 0.0, (0.14, 0.075, 0.09), p_olive)
    h4_b = _hyk_compile(f"hyk_{sex}_salvager_rig", "Tethis Block-and-Tackle Pulley Frame & Hawser Coil", "back",
                        _lock_dorsal([*h4_pad, h4_winch, h4_coil]))

    _reg("tethis_arcology_salvager", h4_h, h4_t, h4_g, h4_l, h4_f, h4_b,
         {"R": "msh_hykkousoi_kopis", "L": "msh_hykkousoi_pelta_shield"})

    # =======================================================================================================
    # 5. `nereus_coal_placer_miner` — Nereus & Vai Pou Coal-Barge & Gold-Placer Perioikos (`open_torso=True` #4!)
    # =======================================================================================================
    p_h5_hat = P("hyk_coal_slate", 0.05, [
        B("bottom", 0.0, 0.03, "hyk_nacre_band", "hyk_gold", "hyk_coal_slate", 0.05),
    ], fabric="cloth.canvas.oiled")
    h5_h = _hyk_compile(
        f"hyk_{sex}_nereus_hat", "Vai Pou Oiled Lake-Sluice Broad Hat", "head",
        _welded_petasos(f"hyk_{sex}_nereus_hat", p_h5_hat, p_bronze_dk, width=0.086, droop=0.030),
        covers_hair=True,
    )

    p_h5_ex = P("hyk_coal_slate", 0.05, [
        B("top", 0.0, 0.03, "hyk_wind_wave", "hyk_gold", "hyk_coal_slate", 0.05),
    ], fabric="cloth.canvas.oiled")
    h5_t_pts: List[Part] = []
    if sex == "m":
        h5_t_pts.append(_hyk_one_shoulder_exomis(f"hyk_{sex}_nereus_exomis_b", p_h5_ex, right_shoulder=True))
    else:
        st5 = _hyk_gill_safe_strophion(f"hyk_{sex}_nereus_stroph", p_h5_ex)
        sh5 = _proud_diagonal_sash(f"hyk_{sex}_nereus_strap", p_gold, [st5], include_bare_skin=True, high_angle=-math.pi * 0.45, width=0.058)
        h5_t_pts.extend([st5, sh5])
    h5_gor = _tag_pbr(_proud_pectoral_collar(f"hyk_{sex}_nereus_gorget", p_bronze, h5_t_pts, include_bare_skin=True, width=0.104, drop=0.068),
                      pattern="nacre/shell-inlay", pat_albedo_mix=0.42)
    h5_blt = _proud_belt(f"hyk_{sex}_nereus_belt", core.WAIST - 0.036, core.WAIST + 0.020, p_gold, [*h5_t_pts, h5_gor], include_bare_skin=True)
    h5_t_pts.extend([h5_gor, h5_blt])
    h5_t = _hyk_compile(f"hyk_{sex}_nereus_exomis", "Sideria Gold-Placer & Lake-Coal Open-Gill Exomis", "torso", h5_t_pts, open_torso=True)

    h5_g = _hyk_compile(
        f"hyk_{sex}_nereus_cuffs", "Anthrakia Oiled-Hide Barge-Pole Bracers", "gloves",
        _hyk_cuffs_or_vambraces(f"hyk_{sex}_nereus_cuffs", p_pigskin, trim_paint=p_gold, f0=0.48, f1=0.93),
    )

    h5_l = _hyk_compile(
        f"hyk_{sex}_nereus_kilt", "Nereus Heavy Canvas & Gold-Bordered Perioikoi Kilt", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_nereus_kilt", P("hyk_flax_ecru", 0.06, [
            B("bottom", 0.0, 0.07, "hyk_wind_wave", "hyk_gold", "hyk_coal_slate", 0.07),
        ], fabric="cloth.canvas.oiled"), core.KNEE + 0.02), pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.40)],
        legged=False,
    )

    h5_f = _hyk_compile(
        f"hyk_{sex}_nereus_boots", "Vai Pou Wading & Sluice-Bank Boots", "feet",
        boots(f"hyk_{sex}_nereus_boots", p_kelp, P("hyk_coal_slate", 0.05, fabric="cloth.oilskin.tarred_seams"), top=0.42, cuff_paint=p_gold),
    )

    h5_pad, h5_pm = _dorsal_pad(f"hyk_{sex}_nereus_hod", p_pigskin, size=(0.19, 0.042, 0.23), host_torso=h5_t_pts)
    h5_hod, _ = _dorsal_box(f"hyk_{sex}_nereus_coal_hod", h5_pm, 0.02, 0.0, 0.16, 0.22, 0.10, p_bronze_dk)
    h5_pan, _ = _mount_blob_on_pad(f"hyk_{sex}_nereus_gold_pan", h5_pm, -0.05, 0.0, (0.15, 0.045, 0.15), p_gold)
    h5_b = _hyk_compile(f"hyk_{sex}_nereus_hod", "Anthrakia Coal-Barge Hod & Sideria Placer Sluice-Pan", "back",
                        _lock_dorsal([*h5_pad, h5_hod, h5_pan]))

    _reg("nereus_coal_placer_miner", h5_h, h5_t, h5_g, h5_l, h5_f, h5_b,
         {"R": "msh_hykkousoi_dory", "L": "msh_hykkousoi_dipylon_shield"})

    # =======================================================================================================
    # 6. `ybera_ranj_spice_planter` — Ybera NE Throne Ranj-Spice & Sugar Cleruch (`H6`)
    # =======================================================================================================
    p_h6_hat = P("hyk_sea_linen", 0.04, [
        B("bottom", 0.0, 0.03, "hyk_nacre_band", "hyk_ranj_spice", "hyk_nacre_pearl", 0.05),
    ], fabric="cloth.linen.sea")
    h6_h = _hyk_compile(
        f"hyk_{sex}_ybera_petasos", "Ybera Terrace Ranj-Planter Sun Petasos", "head",
        _tag_pbr(_welded_petasos(f"hyk_{sex}_ybera_petasos", p_h6_hat, P("hyk_ranj_spice", 0.04, fabric="cloth.linen.sea"), width=0.102),
                 pattern="nacre/banded-trim", pat_albedo_mix=0.38),
        covers_hair=True,
    )

    p_h6_tun = P("hyk_sea_linen", 0.04, [
        B("bottom", 0.0, 0.05, "hyk_meander", "hyk_ranj_spice", "hyk_aril_blue", 0.06),
    ], fabric="cloth.cotton.muslin")
    h6_tr = torso_tube(f"hyk_{sex}_ybera_tunic_tr", core.TOP - 0.004, core.WAIST - 0.046, 0.023, p_h6_tun, n=48, rows=18)
    h6_col = stand_collar(f"hyk_{sex}_ybera_col", P("hyk_ranj_spice", 0.04, fabric="cloth.silk.slub"), high=0.032)
    h6_slv = _hyk_sleeves(f"hyk_{sex}_ybera_tunic", p_h6_tun, f_end=0.58, rows=10)
    _pre_expand_trunk_for_sleeves(h6_tr, h6_slv)
    h6_pec = _tag_pbr(_proud_pectoral_collar(f"hyk_{sex}_ybera_pect", p_nacre_rose, [h6_tr], width=0.110, drop=0.080),
                      pattern="nacre/pearl-mosaic", pat_albedo_mix=0.55)
    h6_blt = _proud_belt(f"hyk_{sex}_ybera_belt", core.WAIST - 0.038, core.WAIST + 0.022,
                         P("hyk_ranj_spice", 0.04, fabric="leather.polished"), [h6_tr, h6_pec])
    h6_t = _hyk_compile(f"hyk_{sex}_ybera_tunic", "Ybera Muslin Cleruch Tunic & Pearl-Mosaic Collar", "torso",
                        [h6_tr, h6_col, *h6_slv, h6_pec, h6_blt])

    h6_g = _hyk_compile(
        f"hyk_{sex}_ybera_cuffs", "Cinnamon-Dyed Ranj-Bark & Bronze Cuffs", "gloves",
        _hyk_cuffs_or_vambraces(f"hyk_{sex}_ybera_cuffs", P("hyk_ranj_spice", 0.04, fabric="leather.polished"),
                                 trim_paint=p_nacre, f0=0.55, f1=0.92),
    )

    h6_l = _hyk_compile(
        f"hyk_{sex}_ybera_skirt", "Tholos Ranj-Crimson & Aril-Blue Plantation Chiton Skirt", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_ybera_skirt", P("hyk_ranj_spice", 0.04, [
            B("bottom", 0.0, 0.08, "hyk_wind_wave", "hyk_nacre_pearl", "hyk_aril_blue", 0.08),
        ], fabric="cloth.linen.sea"), core.ANKLE + 0.12, flare=0.12, rows=19),
            pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.44)],
        legged=False,
    )

    h6_f = _hyk_compile(
        f"hyk_{sex}_ybera_sandals", "Dhelv-Trail Laced Cleruch Sandals", "feet",
        sandal(f"hyk_{sex}_ybera_sandals", p_olive, P("hyk_ranj_spice", 0.04, fabric="leather.polished"), guard=True, laces=3, strap_paint2=p_gold),
    )

    h6_pad, h6_pm = _dorsal_pad(f"hyk_{sex}_ybera_basket", p_olive, size=(0.19, 0.042, 0.23), host_torso=[h6_tr, h6_pec])
    h6_bsk, _ = _dorsal_box(f"hyk_{sex}_ybera_spice_pannier", h6_pm, 0.01, 0.0, 0.17, 0.23, 0.10,
                            _tag_pbr(P("hyk_tapa_bark", 0.05, fabric="leather.buckskin"), pattern="nacre/banded-trim", pat_albedo_mix=0.45))
    h6_b = _hyk_compile(f"hyk_{sex}_ybera_basket", "Ybera Woven Ranj-Spice & Coffee Pannier", "back", _lock_dorsal([*h6_pad, h6_bsk]))

    _reg("ybera_ranj_spice_planter", h6_h, h6_t, h6_g, h6_l, h6_f, h6_b, {"R": "msh_hykkousoi_kopis"})

    # =======================================================================================================
    # 7. `nephtos_freeport_shipwright` — Nephtos Shipyard & Smuggler-Freeport Master (`open_torso=True` #5!)
    # =======================================================================================================
    p_h7_tapa = P("hyk_tapa_bark", 0.05, [
        B("bottom", 0.0, 0.04, "hyk_cove_tapa", "hyk_deep_ring", "hyk_tapa_bark", 0.05),
    ], fabric="cloth.linen.sea")
    h7_h = _hyk_compile(
        f"hyk_{sex}_nephtos_wrap", "Nephtos Slipway Tapa-Cloth & Shell Headwrap", "head",
        [_tag_pbr(_spherical_skull_dome(f"hyk_{sex}_nephtos_wrap", p_h7_tapa, f_brow=0.64, f_low=-0.08, crown_lift=0.018),
                  pattern="maritime/smuggler-cove-tapa", pat_albedo_mix=0.62)],
        covers_hair=True,
    )

    # Polynesian-Hellenic shoulder *chlamys* wrap + bronze adze-baldric leaving lateral rib-gills open!
    h7_t_pts: List[Part] = []
    if sex == "f":
        h7_t_pts.append(_tag_pbr(_hyk_gill_safe_strophion(f"hyk_{sex}_nephtos_stroph", p_h7_tapa),
                                 pattern="maritime/smuggler-cove-tapa", pat_albedo_mix=0.58))
    h7_chlamys = _tag_pbr(_proud_pectoral_collar(f"hyk_{sex}_nephtos_chlamys", p_h7_tapa, h7_t_pts, include_bare_skin=True,
                                                 width=0.118, drop=0.072, scallop=0.04),
                          pattern="maritime/smuggler-cove-tapa", pat_albedo_mix=0.64)
    h7_bald = _proud_diagonal_sash(f"hyk_{sex}_nephtos_baldric", p_kelp, [*h7_t_pts, h7_chlamys], include_bare_skin=True, width=0.054)
    h7_blt = _tag_pbr(_proud_belt(f"hyk_{sex}_nephtos_belt", core.WAIST - 0.036, core.WAIST + 0.020, p_bronze,
                                  [*h7_t_pts, h7_chlamys, h7_bald], include_bare_skin=True),
                      pattern="nacre/shell-inlay", pat_albedo_mix=0.45)
    h7_t_pts.extend([h7_chlamys, h7_bald, h7_blt])
    h7_t = _hyk_compile(f"hyk_{sex}_nephtos_chlamys", "Nephtos Freeport Tapa Shoulder-Chlamys & Open-Gill Adze Harness", "torso",
                        h7_t_pts, open_torso=True)

    h7_g = _hyk_compile(
        f"hyk_{sex}_nephtos_bracers", "Pitch-Caulked Shipwright Leather Vambraces", "gloves",
        _hyk_cuffs_or_vambraces(f"hyk_{sex}_nephtos_bracers", p_kelp, trim_paint=p_bronze, f0=0.46, f1=0.93),
    )

    h7_l = _hyk_compile(
        f"hyk_{sex}_nephtos_pareo", "Islander-Hykkousoi Smuggler-Cove Tapa Pareo", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_nephtos_pareo", p_h7_tapa, core.KNEE - 0.01, flare=0.10, rows=16),
                  pattern="maritime/smuggler-cove-tapa", pat_albedo_mix=0.65)],
        legged=False,
    )

    h7_f = _hyk_compile(
        f"hyk_{sex}_nephtos_sandals", "Careening-Slip Tarred Cord Sandals", "feet",
        sandal(f"hyk_{sex}_nephtos_sandals", p_kelp, p_olive, guard=True, laces=2, strap_paint2=p_nacre),
    )

    h7_pad, h7_pm = _dorsal_pad(f"hyk_{sex}_nephtos_rack", p_olive, size=(0.19, 0.042, 0.23), host_torso=h7_t_pts)
    h7_chest, _ = _dorsal_box(f"hyk_{sex}_nephtos_toolchest", h7_pm, 0.01, 0.0, 0.17, 0.21, 0.09, p_olive)
    h7_pitch, _ = _mount_blob_on_pad(f"hyk_{sex}_nephtos_pitchpot", h7_pm, -0.07, 0.0, (0.095, 0.085, 0.095), p_kelp)
    h7_b = _hyk_compile(f"hyk_{sex}_nephtos_rack", "Nephtos Shipwright Frame-Template Chest & Pitch Pot", "back",
                        _lock_dorsal([*h7_pad, h7_chest, h7_pitch]))

    _reg("nephtos_freeport_shipwright", h7_h, h7_t, h7_g, h7_l, h7_f, h7_b, {"R": "msh_hykkousoi_boarding_drepane"})

    # =======================================================================================================
    # 8. `pontus_sulfur_peltast` — Pontus & Kyra Fumarole Sulfur Peltast (`open_torso=True` #6!)
    # =======================================================================================================
    p_h8_sul = P("hyk_sulfur_ochre", 0.05, [
        B("bottom", 0.0, 0.04, "hyk_nacre_scale", "hyk_bronze", "hyk_deep_ring", 0.05),
    ], fabric="leather.cuir_bouilli")
    h8_helm = pf.forged_galea(
        f"hyk_{sex}_pontus_helm", p_bronze, p_verdigris,
        crest_paint=P("hyk_sulfur_ochre", 0.04, fabric="plumage.feathers.raptor"),
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(h8_helm[0], pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.38)
    h8_h = _hyk_compile(f"hyk_{sex}_pontus_helm", "Kyra-Strait Bronze & Sulfur-Plumed Peltast Casque", "head", h8_helm, covers_hair=True)

    h8_t_pts: List[Part] = []
    if sex == "f":
        h8_t_pts.append(_tag_pbr(_hyk_gill_safe_strophion(f"hyk_{sex}_pontus_stroph", p_h8_sul),
                                 pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.45))
    h8_b1 = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_pontus_baldric1", p_h8_sul, h8_t_pts, include_bare_skin=True,
                                          high_angle=math.pi * 0.46, width=0.058),
                     pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.52)
    h8_b2 = _proud_diagonal_sash(f"hyk_{sex}_pontus_baldric2", p_deep := P("hyk_deep_ring", 0.04, fabric="cloth.linen.sea"),
                                 [*h8_t_pts, h8_b1], include_bare_skin=True, high_angle=-math.pi * 0.46, width=0.048)
    h8_pld = _barnacle_pauldrons(f"hyk_{sex}_pontus_pld", p_nacre, p_bronze, sides=(L, R))
    h8_blt = _proud_belt(f"hyk_{sex}_pontus_belt", core.WAIST - 0.036, core.WAIST + 0.022, p_bronze,
                         [*h8_t_pts, h8_b1, h8_b2], include_bare_skin=True)
    h8_med = _centerline_medallion(f"hyk_{sex}_pontus_med", 0.54 * core.CHEST + 0.46 * core.WAIST, 0.034, p_bronze,
                                   [*h8_t_pts, h8_b1, h8_b2], include_bare_skin=True)
    h8_t_pts.extend([h8_b1, h8_b2, *h8_pld, h8_blt, h8_med])
    h8_t = _hyk_compile(f"hyk_{sex}_pontus_harness", "Pontus Sulfur-Scale Baldric & Open-Gill Peltast Harness", "torso",
                        h8_t_pts, open_torso=True)

    h8_g = _hyk_compile(
        f"hyk_{sex}_pontus_vambraces", "Skopelos Bronze & Cuir-Bouilli Javelin Bracers", "gloves",
        _hyk_cuffs_or_vambraces(f"hyk_{sex}_pontus_vambraces", p_bronze, trim_paint=p_verdigris, solid_plate=True),
    )

    h8_l = _hyk_compile(
        f"hyk_{sex}_pontus_pteruges", "Sulfur-Ochre & Bronze-Studded Peltast Pteruges", "legs",
        pf.forged_pteruges_skirt(f"hyk_{sex}_pontus_pteruges", p_h8_sul, p_deep, metal_trim_paint=p_bronze, with_tassets=False),
        legged=False,
    )

    h8_f = _hyk_compile(
        f"hyk_{sex}_pontus_greaves", "Pontus Strait Bronze Ocreae & Laced Sandals", "feet",
        _hyk_greaved_sandals(f"hyk_{sex}_pontus_greaves", p_olive, p_h8_sul, p_bronze, trim_paint=p_verdigris),
    )

    h8_pad, h8_pm = _dorsal_pad(f"hyk_{sex}_pontus_quiver", p_h8_sul, size=(0.18, 0.042, 0.23), host_torso=h8_t_pts)
    h8_jcase, _ = _dorsal_box(f"hyk_{sex}_pontus_akontion_case", h8_pm, 0.02, 0.025, 0.11, 0.25, 0.08, p_h8_sul)
    h8_sflask, _ = _mount_blob_on_pad(f"hyk_{sex}_pontus_sulfur_pot", h8_pm, -0.05, -0.055, (0.09, 0.08, 0.12),
                                      P("hyk_sulfur_ochre", 0.03, fabric="ceramic.mask.porcelain"))
    h8_b = _hyk_compile(f"hyk_{sex}_pontus_quiver", "Theion Akontion Case & Fumarole Sulfur Fire-Pot", "back",
                        _lock_dorsal([*h8_pad, h8_jcase, h8_sflask]))

    _reg("pontus_sulfur_peltast", h8_h, h8_t, h8_g, h8_l, h8_f, h8_b,
         {"R": "msh_hykkousoi_akontion", "L": "msh_hykkousoi_pelta_shield"})

    # =======================================================================================================
    # 9. `trigon_karst_hoplite` — Trigon Karst-Narrows Phalangite Hoplite (`armor.linothorax.twill` + gill scallops!)
    # =======================================================================================================
    h9_helm = _corinthian_open_visor_helm(
        f"hyk_{sex}_trigon_helm", p_bronze, p_nacre,
        P("hyk_aril_blue", 0.03, [B("top", 0.0, 0.04, "solid", "hyk_nacre_pearl")], fabric="plumage.feathers.raptor"),
    )
    _tag_pbr(h9_helm[0], pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.35)
    h9_h = _hyk_compile(f"hyk_{sex}_trigon_helm", "Petraia Karst-Watch Corinthian Bronze & Nacre Helm", "head", h9_helm, covers_hair=True)

    p_h9_lino = P("hyk_flax_ecru", 0.05, [
        B("top", 0.0, 0.05, "hyk_meander", "hyk_aril_blue", "hyk_flax_ecru", 0.06),
        B("bottom", 0.0, 0.05, "hyk_wind_wave", "hyk_bronze", "hyk_aril_blue", 0.06),
    ], fabric="armor.linothorax.twill")
    h9_tr, h9_vents = _gill_vent_linothorax(f"hyk_{sex}_trigon_lino", p_h9_lino, p_bronze, p_nacre)
    _tag_pbr(h9_tr, pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.38)
    h9_col = stand_collar(f"hyk_{sex}_trigon_col", p_bronze, high=0.034)
    h9_slv = _hyk_sleeves(f"hyk_{sex}_trigon_lino", P("hyk_aril_blue", 0.04, fabric="cloth.linen.sea"), f_end=0.38, rows=8)
    _pre_expand_trunk_for_sleeves(h9_tr, h9_slv)
    h9_gor = _tag_pbr(pf.forged_gorget(f"hyk_{sex}_trigon_gorget", p_nacre, p_bronze, [h9_tr], width=0.114, drop=0.084),
                      pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.52)
    h9_pld = pf.forged_pauldrons(f"hyk_{sex}_trigon_pauld", p_bronze, trim_paint=p_nacre, lames=3, haute_piece=False)
    h9_blt = _proud_belt(f"hyk_{sex}_trigon_belt", core.WAIST - 0.042, core.WAIST + 0.022, p_bronze, [h9_tr], clearance=0.0098)
    h9_t = _hyk_compile(f"hyk_{sex}_trigon_linothorax", "Trigon Twill Linothorax with Bronze-Louvered Gill-Vent Scallops", "torso",
                        [h9_tr, h9_col, *h9_slv, *h9_vents, *h9_gor, *h9_pld, h9_blt])

    h9_g = _hyk_compile(
        f"hyk_{sex}_trigon_vambraces", "Limnaia Forged Bronze & Nacre Phalangite Vambraces", "gloves",
        pf.forged_vambraces(f"hyk_{sex}_trigon_vambraces", p_bronze, trim_paint=p_nacre, couter=True),
    )

    h9_l_pts = pf.forged_pteruges_skirt(
        f"hyk_{sex}_trigon_pteruges",
        P("hyk_flax_ecru", 0.05, fabric="armor.linothorax.twill"),
        P("hyk_aril_blue", 0.04, fabric="cloth.linen.sea"),
        metal_trim_paint=p_bronze, with_tassets=True, tasset_paint=p_bronze,
    )
    h9_l = _hyk_compile(f"hyk_{sex}_trigon_pteruges", "Karst Hoplite Linen Pteruges & Bronze Tassets", "legs", h9_l_pts, legged=False)

    h9_f = _hyk_compile(
        f"hyk_{sex}_trigon_greaves", "Trigon Anatomical Bronze Ocreae Greaves & Sandals", "feet",
        _hyk_greaved_sandals(f"hyk_{sex}_trigon_greaves", p_olive, P("hyk_aril_blue", 0.04, fabric="leather.buckskin"), p_bronze, trim_paint=p_nacre),
    )

    h9_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_trigon_cloak", core.KNEE - 0.04,
                                       P("hyk_aril_blue", 0.04, [B("bottom", 0.0, 0.06, "solid", "hyk_nacre_pearl")], fabric="cloth.linen.sea"),
                                       host_torso=[h9_tr]),
                     pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.45)
    h9_b = _hyk_compile(f"hyk_{sex}_trigon_cloak", "Limnē Trikōnou Hoplite Watch Chlamys", "back", [h9_cp])

    _reg("trigon_karst_hoplite", h9_h, h9_t, h9_g, h9_l, h9_f, h9_b,
         {"R": "msh_hykkousoi_sarissa", "L": "msh_hykkousoi_figure_eight_shield"})

    # =======================================================================================================
    # 10. `tethis_trireme_marine` — Tethis Trireme Epibates Deck-Marine (`shell.nacre` + `metal.bronze` cuirass + barnacle pauldrons!)
    # =======================================================================================================
    h10_helm = pf.forged_galea(
        f"hyk_{sex}_marine_helm", p_bronze, p_nacre_aqua,
        crest_paint=P("hyk_coral_red", 0.03, [B("top", 0.0, 0.03, "solid", "hyk_aril_blue")], fabric="plumage.feathers.raptor"),
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(h10_helm[0], pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.45)
    h10_h = _hyk_compile(f"hyk_{sex}_marine_helm", "Tethis Attic Bronze & Nacre-Scale Epibates Helm", "head", h10_helm, covers_hair=True)

    p_h10_cuir = P("hyk_nacre_aqua", 0.03, [
        B("bottom", 0.0, 0.05, "hyk_nacre_scale", "hyk_bronze", "hyk_nacre_rose", 0.06),
    ], fabric="shell.nacre")
    h10_cuir, h10_ov_fn = pf.forged_cuirass(
        f"hyk_{sex}_marine_lorica", p_h10_cuir, trim_paint=p_bronze, style="musculata", plackart=False, rivets=True,
    )
    _tag_pbr(h10_cuir, pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.62)
    h10_slv = _hyk_sleeves(f"hyk_{sex}_marine_lorica", P("hyk_deep_ring", 0.04, fabric="cloth.linen.sea"), f_end=0.40, rows=8)
    _pre_expand_trunk_for_sleeves(h10_cuir, h10_slv)
    h10_ov = h10_ov_fn(h10_cuir)
    h10_gor = _tag_pbr(pf.forged_gorget(f"hyk_{sex}_marine_gorget", p_bronze, p_nacre_rose, [h10_cuir], width=0.116, drop=0.086),
                       pattern="nacre/pearl-mosaic", pat_albedo_mix=0.42)
    h10_pld = _tag_pbr(_barnacle_pauldrons(f"hyk_{sex}_marine_pauld", p_barnacle, p_bronze),
                       pattern="nacre/shell-inlay", pat_albedo_mix=0.45)
    h10_t = _hyk_compile(f"hyk_{sex}_marine_lorica", "Sculpted Nacre-Bronze Musculata & Grown Barnacle Pauldrons", "torso",
                         [h10_cuir, *h10_slv, *h10_ov, *h10_gor, *h10_pld])

    h10_g = _hyk_compile(
        f"hyk_{sex}_marine_vambraces", "Boarding-Deck Bronze & Nacre Splint Vambraces", "gloves",
        _tag_pbr(pf.forged_vambraces(f"hyk_{sex}_marine_vambraces", p_nacre_rose, trim_paint=p_bronze, couter=True),
                 pattern="nacre/banded-trim", pat_albedo_mix=0.48),
    )

    h10_l_pts = pf.forged_pteruges_skirt(
        f"hyk_{sex}_marine_pteruges",
        P("hyk_deep_ring", 0.04, fabric="leather.pteruges.studded"),
        P("hyk_sea_linen", 0.04, fabric="cloth.linen.sea"),
        metal_trim_paint=p_bronze, with_tassets=True, tasset_paint=p_nacre_aqua,
    )
    h10_l = _hyk_compile(f"hyk_{sex}_marine_pteruges", "Epibates Studded Sea-Leather & Nacre-Tasset Pteruges", "legs", h10_l_pts, legged=False)

    h10_f = _hyk_compile(
        f"hyk_{sex}_marine_greaves", "Trireme Deck-Marine Bronze Greaves & Sandals", "feet",
        _hyk_greaved_sandals(f"hyk_{sex}_marine_greaves", p_kelp, P("hyk_deep_ring", 0.04, fabric="leather.polished"), p_bronze, trim_paint=p_nacre),
    )

    h10_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_marine_cloak", core.KNEE - 0.06,
                                        P("hyk_deep_ring", 0.04, [B("bottom", 0.0, 0.07, "hyk_wind_wave", "hyk_gold", "hyk_aril_blue", 0.07)],
                                          fabric="cloth.linen.sea"), host_torso=[h10_cuir]),
                      pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.50)
    h10_b = _hyk_compile(f"hyk_{sex}_marine_cloak", "Trireme Epibates Deep-Sea Boarding Cloak", "back", [h10_cp])

    _reg("tethis_trireme_marine", h10_h, h10_t, h10_g, h10_l, h10_f, h10_b,
         {"R": "msh_hykkousoi_boarding_drepane", "L": "msh_hykkousoi_aspis_shield"})

    # =======================================================================================================
    # 11. `amphitriton_abyssal_priest` — Amphitriton Submarine-Shrine Hierophant (`open_torso=True` #7!)
    # =======================================================================================================
    h11_h = _hyk_compile(
        f"hyk_{sex}_priest_crown", "Submarine-Shrine Grown Pearl-Scallop Hierophant Crown", "head",
        _tag_pbr(_nacre_scallop_diadem(f"hyk_{sex}_priest_crown", p_gold, p_nacre, tall_fan=True),
                 pattern="nacre/pearl-mosaic", pat_albedo_mix=0.64),
        covers_hair=False,
    )

    # Sacred submarine liturgical pectoral + murex stole leaving ALL lateral rib-gills open to Ring Sea floor water!
    h11_t_pts: List[Part] = []
    if sex == "f":
        h11_t_pts.append(_tag_pbr(_hyk_gill_safe_strophion(f"hyk_{sex}_priest_stroph", p_nacre),
                                  pattern="nacre/pearl-mosaic", pat_albedo_mix=0.62))
    h11_pec = _tag_pbr(_proud_pectoral_collar(f"hyk_{sex}_priest_pectoral", p_nacre, h11_t_pts, include_bare_skin=True,
                                              width=0.118, drop=0.076, scallop=0.07),
                       pattern="nacre/pearl-mosaic", pat_albedo_mix=0.68)
    h11_stole = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_priest_stole", P("hyk_bay_purple", 0.03, [
        B("top", 0.0, 0.02, "solid", "hyk_gold"), B("bottom", 0.0, 0.02, "solid", "hyk_gold"),
    ], fabric="cloth.silk.shot"), [*h11_t_pts, h11_pec], include_bare_skin=True, width=0.068),
                         pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.48)
    h11_blt = _tag_pbr(_proud_belt(f"hyk_{sex}_priest_girdle", core.WAIST - 0.034, core.WAIST + 0.022, p_gold,
                                   [*h11_t_pts, h11_pec, h11_stole], include_bare_skin=True),
                       pattern="nacre/shell-inlay", pat_albedo_mix=0.52)
    h11_med = _centerline_medallion(f"hyk_{sex}_priest_wave_seal", 0.62 * core.TOP + 0.38 * core.WAIST, 0.036, p_gold,
                                    [*h11_t_pts, h11_pec, h11_stole], include_bare_skin=True)
    h11_t_pts.extend([h11_pec, h11_stole, h11_blt, h11_med])
    h11_t = _hyk_compile(f"hyk_{sex}_priest_pectoral", "Amphitriton Pearl-Mosaic Pectoral & Open-Gill Abyssal Stole", "torso",
                         h11_t_pts, open_torso=True)

    h11_g = _hyk_compile(
        f"hyk_{sex}_priest_bangles", "Grown Nacre & Gold Gene-Plate Liturgical Cuffs", "gloves",
        _tag_pbr(_hyk_cuffs_or_vambraces(f"hyk_{sex}_priest_bangles", p_nacre, trim_paint=p_gold, f0=0.54, f1=0.92),
                 pattern="nacre/shell-inlay", pat_albedo_mix=0.60),
    )

    p_h11_sk = P("hyk_nacre_pearl", 0.03, [
        B("bottom", 0.0, 0.11, "hyk_meander", "hyk_bay_purple", "hyk_gold", 0.09),
    ], fabric="cloth.silk.shot")
    h11_l = _hyk_compile(
        f"hyk_{sex}_priest_skirt", "Sea-Silk & Murex-Meander Abyssal Shrine Skirt", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_priest_skirt", p_h11_sk, core.ANKLE + 0.06, flare=0.13, rows=21),
                  pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.52)],
        legged=False,
    )

    h11_f = _hyk_compile(
        f"hyk_{sex}_priest_sandals", "Gilded Nacre-Strap Submarine Shrine Sandals", "feet",
        sandal(f"hyk_{sex}_priest_sandals", p_gold, p_nacre, guard=True, laces=3, strap_paint2=P("hyk_bay_purple", 0.03, fabric="leather.polished")),
    )

    h11_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_priest_mantle", core.ANKLE + 0.10,
                                        P("hyk_bay_purple", 0.03, [B("bottom", 0.0, 0.08, "hyk_wind_wave", "hyk_gold", "hyk_nacre_pearl", 0.08)],
                                          fabric="cloth.silk.shot"), host_torso=h11_t_pts),
                      pattern="nacre/pearl-mosaic", pat_albedo_mix=0.42)
    h11_b = _hyk_compile(f"hyk_{sex}_priest_mantle", "Amphitriton Iridescent Sea-Silk & Murex Shrine Mantle", "back", [h11_cp])

    _reg("amphitriton_abyssal_priest", h11_h, h11_t, h11_g, h11_l, h11_f, h11_b, {"R": "msh_hykkousoi_dory"},
         extra={"type": "important_npc"})

    # =======================================================================================================
    # 12. `hookfleet_mira_truce_captain` — Hookfleet Port Mira 50-km Truce-Captain (`maritime/mira-truce-signal`!)
    # =======================================================================================================
    p_h12_sig = P("hyk_mira_black", 0.04, [
        B("bottom", 0.0, 0.06, "hyk_mira_truce", "hyk_gold", "hyk_aril_blue", 0.06),
    ], fabric="cloth.brocade.damask")
    h12_helm = pf.forged_galea(
        f"hyk_{sex}_mira_helm", p_bronze, p_gold,
        crest_paint=P("hyk_gold", 0.03, [B("top", 0.0, 0.03, "solid", "hyk_mira_black")], fabric="plumage.feathers.raptor"),
        transverse=True, cheek_guards=False, neck_guard=True, brow_peak=True, brow_f=0.64, brim_w=0.034,
    )
    _tag_pbr(h12_helm[0], pattern="maritime/mira-truce-signal", pat_albedo_mix=0.38)
    h12_h = _hyk_compile(f"hyk_{sex}_mira_helm", "Port Mira 50-km Truce-Captain Crested Bronze Cabasset", "head", h12_helm, covers_hair=True)

    h12_cuir, h12_ov_fn = pf.forged_cuirass(
        f"hyk_{sex}_mira_coat", P("hyk_bronze", 0.03, fabric="armor.lamellar.bronze"), trim_paint=p_gold, style="lamellar", plackart=True, rivets=True,
    )
    _tag_pbr(h12_cuir, pattern="maritime/mira-truce-signal", pat_albedo_mix=0.54)
    h12_slv = _tag_pbr(_hyk_sleeves(f"hyk_{sex}_mira_coat", p_h12_sig, f_end=0.82, rows=13),
                       pattern="maritime/mira-truce-signal", pat_albedo_mix=0.58)
    _pre_expand_trunk_for_sleeves(h12_cuir, h12_slv)
    h12_ov = h12_ov_fn(h12_cuir)
    h12_sash = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_mira_sash", p_h12_sig, [h12_cuir], width=0.078, clearance=0.0105),
                        pattern="maritime/mira-truce-signal", pat_albedo_mix=0.70)
    h12_pld = pf.forged_pauldrons(f"hyk_{sex}_mira_pauld", p_bronze, trim_paint=p_gold, lames=3, haute_piece=False)
    h12_t = _hyk_compile(f"hyk_{sex}_mira_coat", "Hookfleet Truce-Signal Lamellar Brigandine & Prize-Sash", "torso",
                         [h12_cuir, *h12_slv, *h12_ov, h12_sash, *h12_pld])

    h12_g = _hyk_compile(
        f"hyk_{sex}_mira_gauntlets", "Hookfleet Gilt-Bronze & Shagreen Boarding Gauntlets", "gloves",
        pf.forged_plate_gauntlets(f"hyk_{sex}_mira_gauntlets", p_bronze, p_gold, finger_paint=p_kelp, couter=True),
    )

    h12_l = _hyk_compile(
        f"hyk_{sex}_mira_breeches", "Port Mira Truce-Signal Sea-Captain Breeches", "legs",
        _tag_pbr(_hyk_trousers(f"hyk_{sex}_mira_breeches", p_h12_sig, bag=0.010),
                 pattern="maritime/mira-truce-signal", pat_albedo_mix=0.55),
        legged=True,
    )

    h12_f = _hyk_compile(
        f"hyk_{sex}_mira_boots", "Karena Bitumen-Proofed Admiralty Sea-Boots", "feet",
        boots(f"hyk_{sex}_mira_boots", p_kelp, P("hyk_mira_black", 0.04, fabric="leather.polished"), top=0.44, cuff_paint=p_gold),
    )

    h12_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_mira_cloak", core.KNEE - 0.03, p_h12_sig, host_torso=[h12_cuir, h12_sash]),
                      pattern="maritime/mira-truce-signal", pat_albedo_mix=0.68)
    h12_b = _hyk_compile(f"hyk_{sex}_mira_cloak", "Hookfleet 50-km Truce-Signal Quarterdeck Mantle", "back", [h12_cp])

    _reg("hookfleet_mira_truce_captain", h12_h, h12_t, h12_g, h12_l, h12_f, h12_b,
         {"R": "msh_hykkousoi_xiphos", "L": "msh_hykkousoi_thureos_shield"},
         extra={"type": "important_npc"})

    # =======================================================================================================
    # 13. `noble` — Synedrion Trierarch & Hetanini-Court Eupatrid (`Ys` Amphitriton assembly)
    # =======================================================================================================
    h13_h = _hyk_compile(
        f"hyk_{sex}_noble_crown", "Synedrion Gold Wind-Curl & Nacre Scallop Crown", "head",
        _tag_pbr(_nacre_scallop_diadem(f"hyk_{sex}_noble_crown", p_gold, p_nacre_rose, tall_fan=True),
                 pattern="nacre/shell-inlay", pat_albedo_mix=0.62),
        covers_hair=False,
    )

    p_h13_chiton = P("hyk_sea_linen", 0.03, [
        B("bottom", 0.0, 0.06, "hyk_wind_wave", "hyk_gold", "hyk_bay_purple", 0.06),
    ], fabric="cloth.silk.slub")
    h13_tr = torso_tube(f"hyk_{sex}_noble_chiton_tr", core.TOP - 0.004, core.WAIST - 0.046, 0.023, p_h13_chiton, n=50, rows=19)
    h13_col = stand_collar(f"hyk_{sex}_noble_col", p_gold, high=0.034)
    h13_slv = _tag_pbr(_hyk_sleeves(f"hyk_{sex}_noble_chiton", P("hyk_aril_pale", 0.03, fabric="cloth.silk.slub"), f_end=0.62, rows=11),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.36)
    _pre_expand_trunk_for_sleeves(h13_tr, h13_slv)
    h13_pec = _tag_pbr(_proud_pectoral_collar(f"hyk_{sex}_noble_pectoral", p_nacre, [h13_tr], width=0.116, drop=0.084, scallop=0.06),
                       pattern="nacre/shell-inlay", pat_albedo_mix=0.64)
    p_h13_him = P("hyk_bay_purple", 0.03, [
        B("top", 0.0, 0.02, "solid", "hyk_gold"), B("bottom", 0.0, 0.02, "solid", "hyk_gold"),
    ], fabric="cloth.silk.golden_cable")
    h13_him = _tag_pbr(_proud_diagonal_sash(f"hyk_{sex}_noble_himation", p_h13_him, [h13_tr, h13_pec], width=0.095, clearance=0.0110),
                       pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.52)
    h13_blt = _tag_pbr(_proud_belt(f"hyk_{sex}_noble_girdle", core.WAIST - 0.040, core.WAIST + 0.024, p_gold, [h13_tr, h13_him], clearance=0.0102),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.45)
    h13_t = _hyk_compile(f"hyk_{sex}_noble_chiton", "Synedrion Trierarch Chiton, Nacre Pectoral & Royal Murex Himation", "torso",
                         [h13_tr, h13_col, *h13_slv, h13_pec, h13_him, h13_blt])

    h13_g = _hyk_compile(
        f"hyk_{sex}_noble_cuffs", "Eupatrid Gold Wind-Curl & Mother-of-Pearl Armlets", "gloves",
        _tag_pbr(_hyk_cuffs_or_vambraces(f"hyk_{sex}_noble_cuffs", p_gold, trim_paint=p_nacre, f0=0.56, f1=0.94),
                 pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.50),
    )

    p_h13_sk = P("hyk_sea_linen", 0.03, [
        B("bottom", 0.0, 0.12, "hyk_wind_wave", "hyk_gold", "hyk_bay_purple", 0.09),
    ], fabric="cloth.silk.golden_cable")
    h13_l = _hyk_compile(
        f"hyk_{sex}_noble_peplos", "Ankle-Length Sea-Silk & Gold Wind-Wave Trierarch Peplos", "legs",
        [_tag_pbr(_hyk_kilt_or_pareo(f"hyk_{sex}_noble_peplos", p_h13_sk, core.ANKLE + 0.05, flare=0.13, rows=22),
                  pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.50)],
        legged=False,
    )

    h13_f = _hyk_compile(
        f"hyk_{sex}_noble_sandals", "Gilded Amphitriton Court Cothurnus Sandals", "feet",
        sandal(f"hyk_{sex}_noble_sandals", p_gold, P("hyk_bay_purple", 0.03, fabric="leather.polished"), guard=True, laces=4, strap_paint2=p_nacre),
    )

    h13_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_noble_mantle", core.ANKLE + 0.08, p_h13_him, host_torso=[h13_tr, h13_pec, h13_him], span=0.54),
                      pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.50)
    h13_b = _hyk_compile(f"hyk_{sex}_noble_mantle", "Synedrion Bay-Purple & Gold Meander State Mantle", "back", [h13_cp])

    _reg("noble", h13_h, h13_t, h13_g, h13_l, h13_f, h13_b,
         {"R": "msh_hykkousoi_xiphos", "L": "msh_hykkousoi_aspis_shield"},
         extra={"type": "important_npc"})

    # =======================================================================================================
    # 14. `hero_archon_jathrocles` (`0.000000` share, strictly LAST!) — Archon Jathrocles of the Amphitriton
    # =======================================================================================================
    h14_helm = _corinthian_open_visor_helm(
        f"hyk_{sex}_jathrocles_helm", p_gold, p_nacre,
        P("hyk_bay_purple", 0.03, [B("top", 0.0, 0.04, "solid", "hyk_gold")], fabric="plumage.feathers.raptor"),
    )
    _tag_pbr(h14_helm[0], pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.45, metallic=0.95, roughness=0.22)
    h14_h = _hyk_compile(f"hyk_{sex}_jathrocles_helm", "Archon Jathrocles Gilt-Bronze, Nacre & Murex-Crested War-Helm", "head",
                         h14_helm, covers_hair=True)

    p_h14_cuir = P("hyk_gold", 0.02, [
        B("bottom", 0.0, 0.06, "hyk_wind_wave", "hyk_nacre_pearl", "hyk_bay_purple", 0.06),
    ], fabric="metal.bronze")
    h14_cuir, h14_ov_fn = pf.forged_cuirass(
        f"hyk_{sex}_jathrocles_cuirass", p_h14_cuir, trim_paint=p_nacre, style="musculata", plackart=True, rivets=True,
    )
    _tag_pbr(h14_cuir, pattern="hykkousoi/nacre-bronze-scale", pat_albedo_mix=0.56, metallic=0.92, roughness=0.24)
    h14_slv = _tag_pbr(_hyk_sleeves(f"hyk_{sex}_jathrocles_cuirass", P("hyk_bay_purple", 0.03, fabric="cloth.silk.golden_cable"), f_end=0.45, rows=9),
                       pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(h14_cuir, h14_slv)
    h14_ov = _tag_pbr(h14_ov_fn(h14_cuir), pattern="nacre/pearl-mosaic", pat_albedo_mix=0.50)
    h14_gor = _tag_pbr(pf.forged_gorget(f"hyk_{sex}_jathrocles_gorget", p_nacre, p_gold, [h14_cuir], width=0.120, drop=0.090),
                       pattern="nacre/shell-inlay", pat_albedo_mix=0.60)
    h14_pld = _tag_pbr(_barnacle_pauldrons(f"hyk_{sex}_jathrocles_pauld", p_nacre, p_gold),
                       pattern="nacre/pearl-mosaic", pat_albedo_mix=0.58)
    h14_med = _centerline_medallion(f"hyk_{sex}_jathrocles_seal", 0.60 * core.TOP + 0.40 * core.WAIST, 0.038, p_gold, [h14_cuir, *h14_gor])
    h14_t = _hyk_compile(f"hyk_{sex}_jathrocles_cuirass", "Archon Jathrocles Nacre-Gilt Musculata & Pearl-Barnacle Pauldrons", "torso",
                         [h14_cuir, *h14_slv, *h14_ov, *h14_gor, *h14_pld, h14_med])

    h14_g = _hyk_compile(
        f"hyk_{sex}_jathrocles_vambraces", "Archon Gilt-Bronze & Pearl-Mosaic Royal Vambraces", "gloves",
        _tag_pbr(pf.forged_plate_gauntlets(f"hyk_{sex}_jathrocles_vambraces", p_gold, p_nacre, finger_paint=p_bronze, couter=True),
                 pattern="hykkousoi/nacre-meander-inlay", pat_albedo_mix=0.44),
    )

    h14_l_pts = pf.forged_pteruges_skirt(
        f"hyk_{sex}_jathrocles_pteruges",
        P("hyk_bay_purple", 0.03, fabric="leather.pteruges.studded"),
        P("hyk_aril_blue", 0.03, fabric="cloth.silk.golden_cable"),
        metal_trim_paint=p_gold, with_tassets=True, tasset_paint=p_nacre,
    )
    h14_l = _hyk_compile(f"hyk_{sex}_jathrocles_pteruges", "Archon Murex-Purple Pteruges & Iridescent Nacre Tassets", "legs",
                         h14_l_pts, legged=False)

    h14_f = _hyk_compile(
        f"hyk_{sex}_jathrocles_greaves", "Archon Gilt-Bronze & Nacre-Inlaid Sabaton Greaves", "feet",
        pf.forged_greaves_and_sabatons(f"hyk_{sex}_jathrocles_greaves", p_gold, trim_paint=p_nacre, boot_leather_paint=p_kelp),
    )

    p_h14_cape = P("hyk_bay_purple", 0.03, [
        B("bottom", 0.0, 0.10, "hyk_wind_wave", "hyk_gold", "hyk_aril_blue", 0.09),
    ], fabric="cloth.silk.golden_cable")
    h14_cp = _tag_pbr(_dorsal_sea_cloak(f"hyk_{sex}_jathrocles_mantle", core.ANKLE + 0.08, p_h14_cape, host_torso=[h14_cuir], span=0.56),
                      pattern="hykkousoi/wind-wave-border", pat_albedo_mix=0.58)
    h14_b = _hyk_compile(f"hyk_{sex}_jathrocles_mantle", "Archon Jathrocles Wind-and-Wave Murex & Gold Hegemon Mantle", "back", [h14_cp])

    _reg("hero_archon_jathrocles", h14_h, h14_t, h14_g, h14_l, h14_f, h14_b,
         {"R": "msh_hykkousoi_dory", "L": "msh_hykkousoi_aspis_shield"},
         extra={"type": "important_npc"})

    return items, outfits


def _build_people_entry(male_outfits: Dict[str, Any], female_outfits: Dict[str, Any]) -> Dict[str, Any]:
    return {
        "id": "hykkousoi",
        "aliases": ["league_of_amphitriton", "hookfleet", "ys"],
        "name": "Hykkousoi · League of Amphitriton & Hookfleet",
        "godot_native": True,
        "mods": ["mod_gills"],
        "note": (
            "Rib-gilled seafarers of the League of Amphitriton (Ys, Tethis, Trigon, Pontus, Nereus, Ybera, Kierson/Nephtos) "
            "and Hookfleet's 50-km Port Mira truce isles (LORE.md §6.16, PROPOSAL-HYKKOUSOI.md): Greek + Polynesian + grown "
            "mollusc/nacre bio-craft across 14 symmetric M+F 1K PBR tiers (7 open-torso gill-breathing tiers + sculpted 3D "
            "nacre-bronze muscled cuirasses, grown barnacle pauldrons, and gill-vented linothorax)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.10, 0.25],
            "asian":     [0.25, 0.45],
            "caucasian": [0.35, 0.60],
        },
        "skin": ["#d4a982", "#b88b62", "#966b47"],
        "hair": ["#16120e", "#2a2017", "#4a3524", "#6b4c2f"],
        "eyes": ["#3b2414", "#5a3a22", "#3a5a5a", "#4a6a6a"],
        "grey": 0.50,
        "beard": 0.55,
        "styles": {
            "male": [
                "afro01",
                "cortu_short_messy_hair",
                "short02",
                "long01",
                "elvs_keylth_hair",
                "hair_s1_01_curled_shoulder",
                "hair_s1_05_fillet_ringlets",
                "hair_s4_01_feathered_caesar_crop",
                "hair_s4_04_short_parted_curls",
            ],
            "female": [
                "punkduck_alpha7_curly",
                "punkduck_alpha7_curly2",
                "long01",
                "elvs_lady_hippy_hair",
                "rehmanpolanski_hair_bun_brown",
                "southernbelleringlets",
                "hair_f1_05_braided_low_chignon",
                "hair_f2_09_braided_diadem_waves",
            ],
        },
        "tiers": HYKKOUSOI_TIERS,
        "tier_labels": HYKKOUSOI_TIER_LABELS,
        "outfits": {
            "male": male_outfits,
            "female": female_outfits,
        },
    }


def main() -> None:
    t0 = time.perf_counter()

    # Verify all 12 canonical `msh_hykkousoi_*` props exist in `godot/data/characters/props.json`
    core_props_data = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))
    core_prop_ids = {p["id"]: p for p in (core_props_data["props"] if isinstance(core_props_data, dict) else core_props_data)}
    for req_p in REQUIRED_HYKKOUSOI_PROPS:
        assert req_p in core_prop_ids, f"Missing required Hykkousoi prop in props.json: {req_p}"

    with hykkousoi_motif_scope():
        print("[hykkousoi_native] Compiling 84 mpfb_male Hykkousoi garments (14 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items, male_outfits = build_hykkousoi_for_sex("m")

        print("[hykkousoi_native] Compiling 84 mpfb_female Hykkousoi garments (14 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items, female_outfits = build_hykkousoi_for_sex("f")

    people_entry = _build_people_entry(male_outfits, female_outfits)
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Hykkousoi tier shares sum to {tier_sum} != 1.0!"
    assert people_entry["tiers"][-1] == ("hero_archon_jathrocles", 0.0), "0.0-share hero must be strictly last!"
    assert all(w > 0.0 for _, w in people_entry["tiers"][:-1]), "All non-hero tiers must have positive crowd share!"
    assert len(male_items) == 84 and len(female_items) == 84, f"Expected 84M+84F, got {len(male_items)}M+{len(female_items)}F!"

    # Verify all 12 `msh_hykkousoi_*` props are wired across outfits and all slots match
    wired_props = set()
    for sex_key, id_map in (("male", {it["id"]: it for it in male_items}), ("female", {it["id"]: it for it in female_items})):
        open_torso_cnt = 0
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid]["slot"] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("hyk_"), f"Garment ID {gid} must start with 'hyk_'!"
            t_it = id_map[outf["torso"]]
            if t_it.get("open_torso"):
                open_torso_cnt += 1
                assert "Human.nipple" not in (t_it.get("hide_parts") or []), f"{t_it['id']} open_torso must NOT hide Human.nipple!"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in core_prop_ids, f"Unknown prop {pid} in {sex_key}.{tid}"
                    assert core_prop_ids[pid].get("hand", hk) == hk, f"Hand mismatch for {pid}: expected {core_prop_ids[pid].get('hand')}, got {hk}"
                    wired_props.add(pid)
        assert open_torso_cnt >= 5, f"Expected >= 5 open_torso tiers for {sex_key}, got {open_torso_cnt}!"

    missing_wired = set(REQUIRED_HYKKOUSOI_PROPS) - wired_props
    assert not missing_wired, f"Unwired Hykkousoi props: {sorted(missing_wired)}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="hykkousoi",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
