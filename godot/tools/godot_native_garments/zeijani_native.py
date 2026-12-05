"""100% Godot-Native `zeijani` ("The Hidden Ones" of Dhelv & Zey'danin) Wardrobe & Arms Kit.

Builds:
  - 8 zero-iron Throne bronze/copper/Ṣilbaru-silver/obsidian/basalt/glow-fungus held props (`msh_zeijani_*`)
  - 15 symmetric M+F subterranean & kipuka tiers (`90M + 90F = 180` 1K PBR `.glb` + `.gshapes.bin` pieces)
  - `godot/tools/godot_native_garments/out/zeijani_manifest.json`

Strict Throne Metallurgical & Cultural Respect Laws:
  1. ZERO IRON / ZERO STEEL: All metalwork is cast copper (`#C86D3B`), tin-bronze (`#C88E46`), or
     `Ṣilbaru` cupelled silver (`#DCE2EA`) / gold (`#D8A642`), paired with cream/rose volcanic tuff
     (`#E6DDD0` / `#C99D94`), Raufarhólshellir oxidized crimson/violet basalt (`#8C2438` / `#5C2D58`),
     `alecap` fungal purple (`#6A3878`), `mat` slime-mold leather (`#6E5A44`), and mirror-black
     obsidian (`#181A20`, `roughness: 0.14`).
  2. Stepped `tablita` crown (`zeij_tablita_priest`): Uses Pueblo stepped cloud-terrace geometry depicting
     invented Zeijani spirits ONLY (*The Hidden Ones*, *The Lamp Mother*, *The Serpent* around the
     Spiral-in-Stepped-Arch sign), never real Hopi *katsinam*.
  3. Bioluminescence: Cyan-emerald glow-fungus (`#72F0C0`, `emissive_energy: 2.2`) on `msh_zeijani_glow_fungus_lantern`,
     `zeij_lampwright`, `zeij_alecap_grower`, `zeij_tube_scout`, and amethyst/cyan vug glow on `zeij_vug_oracle`.
"""
from __future__ import annotations

from contextlib import contextmanager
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
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import compiler
from compiler import (
    PATTERNS_ROOT,
    LIBRARY_ROOT,
    NativePropMesh,
    compile_godot_garment,
    export_native_prop_glb,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)

from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit
from garments.paint import P, B, PN, C, leathery
from garments.types import plate_forge
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import head_landmarks_exact, crown_band
from garments.types.accoutrements import blob, tube, rosette, strap


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. CANONICAL ZEIJANI ZERO-IRON PALETTE & LFS-RESOLVED ON-DISK PBR CACHING
# ===========================================================================================================

ZEIJANI_HEX_PALETTE: Dict[str, str] = {
    "zeij_copper":        "#C86D3B",  # Cast Dhelv native copper
    "zeij_bronze":        "#C88E46",  # Work-hardened tin-bronze
    "zeij_bronze_dark":   "#8A5B28",  # Patinated gallery bronze
    "zeij_silbaru":       "#DCE2EA",  # Cupelled Ṣilbaru silver bullion
    "zeij_gold":          "#D8A642",  # Rare alluvial electrum/gold inlay
    "zeij_tuff_cream":    "#E6DDD0",  # Hewn Dhelv cream volcanic tuff
    "zeij_tuff_rose":     "#C99D94",  # Zey'danin rose ignimbrite tuff
    "zeij_oxide_red":     "#8C2438",  # Raufarhólshellir Fe3+ oxidized crimson basalt
    "zeij_oxide_violet":  "#5C2D58",  # Raufarhólshellir Mn oxidized violet basalt
    "zeij_oxide_slate":   "#424874",  # Raufarhólshellir slate-indigo basalt
    "zeij_alecap_purple": "#6A3878",  # Alecap fungal velvet purple
    "zeij_alecap_lilac":  "#9876AB",  # Pale alecap spore lilac
    "zeij_mat_leather":   "#6E5A44",  # Cured subterranean mat slime-mold leather
    "zeij_mat_olive":     "#58523E",  # Damp-proofed olive mat hide
    "zeij_obsidian":      "#181A20",  # Mirror-black knapped volcanic glass
    "zeij_basalt_dark":   "#282A30",  # Columnar cave basalt / soot
    "zeij_cave_linen":    "#CFC6B8",  # Cave-spun pale fungal-linen
    "zeij_kipuka_moss":   "#465438",  # Windward kipuka moss-olive
    "zeij_kipuka_wood":   "#523828",  # Seasoned kipuka hardwood
    "zeij_ranj_amber":    "#B83C24",  # Smoldering Ranj kiva resin
    "zeij_glow_cyan":     "#72F0C0",  # Bioluminescent cave glow-fungus
    "zeij_vug_amethyst":  "#8E5CE6",  # Ṣṭār-eggim amethyst thunderegg crystal
    "zeij_canary_yellow": "#E2B838",  # CO2-sentinel cave-finch plumage
    "zeij_angel_white":   "#EAE6DC",  # Kipuka angel-trumpet poison vial lacquer
}

ZEIJANI_PATTERNS: Tuple[str, ...] = (
    "zeijani/alecap-labyrinth-velvet",
    "zeijani/frieze-skeletons",
    "zeijani/frieze-spirits",
    "zeijani/frieze-spirits-b",
    "zeijani/frieze-spirits-c",
    "zeijani/glazed-frieze",
    "zeijani/glazed-frieze-beetle",
    "zeijani/glazed-frieze-dragonfly",
    "zeijani/jali",
    "zeijani/kiva-mural",
    "zeijani/kiva-mural-b",
    "zeijani/kiva-mural-c",
    "zeijani/labyrinth-relief",
    "zeijani/sky-dome",
    "zeijani/tablita-spirit-painted",
    "zeijani/textile",
    "zeijani/textile-b",
)

ZEIJANI_LIBRARIES: Tuple[str, ...] = (
    "rock.basalt.oxidised",
    "rock.basalt.flowbanded",
    "stone.tuff.polished",
    "stone.tuff.hewn",
    "stone.obsidian",
    "organic.fungus.cap",
    "organic.fungus.gill",
    "organic.fungus.leather",
    "bone.ossuary",
    "bone.horn",
    "metal.bronze",
    "metal.bronze.cast",
    "metal.copper.mantra",
    "armor.lamellar.bronze",
    "cloth.wool",
    "cloth.wool.fulled",
    "cloth.linen.sea",
    "cloth.silk.slub",
    "leather.cuir_bouilli",
    "leather.polished",
    "leather.buckskin",
)

_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _resolve_real_img(pdir: Path, stems: Sequence[str]) -> Optional[Path]:
    for st in stems:
        cand = paint_mod._resolve_lfs(pdir / st)
        if cand.is_file() and cand.stat().st_size > 512:
            return cand
    return None


def _preload_lfs_pbr_caches() -> None:
    """Resolve Git LFS pointers in worktree and warm `compiler._PATTERN_PBR_CACHE` & `_LIB_PBR_CACHE`."""
    for rel in ZEIJANI_PATTERNS:
        pdir = PATTERNS_ROOT / rel
        alb_p = _resolve_real_img(pdir, ("albedo.jpg", "albedo.png"))
        if alb_p is None:
            raise FileNotFoundError(f"Missing Zeijani pattern albedo on disk: {pdir}")
        nrm_p = _resolve_real_img(pdir, ("normal.jpg", "normal.png"))
        rgh_p = _resolve_real_img(pdir, ("roughness.png", "roughness.jpg"))

        raw_alb = Image.open(alb_p).convert("RGB")
        raw_nrm = Image.open(nrm_p).convert("RGB") if nrm_p is not None else None
        raw_rgh = Image.open(rgh_p).convert("L") if rgh_p is not None else None

        # Cache full linear image for `paint_mod.motif` band/panel sampling
        alb_256 = np.asarray(raw_alb.resize((256, 256), Image.LANCZOS), dtype=np.float32) / 255.0
        _MOTIF_CACHE[rel] = np.power(np.clip(alb_256, 0.0, 1.0), 2.2)

        for sz in (256, 512):
            key = f"{rel}@{sz}"
            if key in compiler._PATTERN_PBR_CACHE and compiler._PATTERN_PBR_CACHE[key] is not None:
                continue
            a_srgb = np.asarray(raw_alb.resize((sz, sz), Image.LANCZOS), dtype=np.float32) / 255.0
            a_lin = np.power(np.clip(a_srgb, 0.0, 1.0), 2.2)
            if raw_nrm is not None:
                n_raw = np.asarray(raw_nrm.resize((sz, sz), Image.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
            else:
                lum = 0.2126 * a_srgb[..., 0] + 0.7152 * a_srgb[..., 1] + 0.0722 * a_srgb[..., 2]
                dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 2.0
                dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 2.0
                n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
            if raw_rgh is not None:
                rgh = np.asarray(raw_rgh.resize((sz, sz), Image.LANCZOS), dtype=np.float32) / 255.0
            else:
                rgh = np.full((sz, sz), 0.76, dtype=np.float32)
            compiler._PATTERN_PBR_CACHE[key] = {"albedo_lin": a_lin, "normal_xyz": n_xyz, "roughness": rgh}

    for lib_id in ZEIJANI_LIBRARIES:
        key = f"{lib_id}@256"
        if key in compiler._LIB_PBR_CACHE and compiler._LIB_PBR_CACHE[key] is not None:
            continue
        ldir = LIBRARY_ROOT / lib_id
        if not ldir.is_dir():
            continue
        nrm_p = _resolve_real_img(ldir, ("normal.jpg", "normal.png"))
        if nrm_p is None:
            continue
        n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((256, 256), Image.LANCZOS), dtype=np.float32) / 255.0
        n_xyz = n_raw * 2.0 - 1.0
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
        rgh_p = _resolve_real_img(ldir, ("roughness.png", "roughness.jpg"))
        rgh = (np.asarray(Image.open(rgh_p).convert("L").resize((256, 256), Image.LANCZOS), dtype=np.float32) / 255.0) if rgh_p else None
        ao_p = _resolve_real_img(ldir, ("ao.jpg", "ao.png"))
        ao = (np.asarray(Image.open(ao_p).convert("L").resize((256, 256), Image.LANCZOS), dtype=np.float32) / 255.0) if ao_p else None
        compiler._LIB_PBR_CACHE[key] = {"normal_xyz": n_xyz, "roughness": rgh, "ao": ao}


def _procedural_zeijani_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Render canonical Zeijani procedural motifs (`cuneiform_tuff`, `tablita_cloud`, `alecap_gill`) or pattern strips."""
    H, W = max(int(h), 1), max(int(w), 1)
    fg_a = np.asarray(fg, dtype=np.float64).reshape(1, 1, 3)
    bg_a = np.asarray(bg, dtype=np.float64).reshape(1, 1, 3)

    if style in _MOTIF_CACHE:
        src = _MOTIF_CACHE[style]
        sh, sw = src.shape[:2]
        rx = max(1.0, round(max(aspect, 0.5) * 1.5))
        ry = max(1.0, round(1.5 / max(aspect, 0.5)))
        yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
        xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
        samp = src[np.ix_(yy, xx)].astype(np.float64)
        lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
        p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
        t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
        pal = bg_a * (1.0 - t) + fg_a * t
        return np.clip(0.72 * samp + 0.28 * pal, 0.0, 1.0)

    v = (np.arange(H, dtype=np.float64)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float64)[None, :] + 0.5) / W

    if style == "cuneiform_tuff":
        # Double-ruled border chiselled with 25-letter Zeijani wedge-cut tuff cuneiform + Winkelhaken
        rule = ((v < 0.12) | (v > 0.88)).astype(np.float64)
        n_cells = max(6, int(round(max(aspect, 1.0) * 6.0)))
        cu = (u * n_cells) % 1.0
        idx = np.floor(u * n_cells).astype(int) % 5
        # Triangular head-wedge + stem
        wedge_h = (np.abs(v - 0.50) < (0.24 * (1.0 - np.clip(cu * 2.2, 0.0, 1.0)))) & (cu < 0.45)
        stem_h = (np.abs(v - 0.50) < 0.045) & (cu >= 0.15) & (cu < 0.86)
        winkel = (np.abs(cu - 0.68) + np.abs(v - 0.34) < 0.16) & (idx >= 2)
        v_wedge = (np.abs(cu - 0.30) < (0.14 * (1.0 - np.clip((v - 0.22) * 2.0, 0.0, 1.0)))) & (v >= 0.22) & (v < 0.78) & (idx % 2 == 1)
        mask = np.clip(rule + wedge_h.astype(float) + stem_h.astype(float) + winkel.astype(float) + v_wedge.astype(float), 0.0, 1.0)[..., None]
        return bg_a * (1.0 - mask) + fg_a * mask

    if style == "tablita_cloud":
        # Pueblo-Cappadocian 4-step cloud-terrace arch framing a central Spiral-in-Stepped-Arch glyph
        n_rep = max(2, int(round(max(aspect, 1.0) * 2.5)))
        cu = ((u * n_rep) % 1.0) * 2.0 - 1.0
        ax = np.abs(cu)
        step_h = np.where(ax < 0.22, 0.82, np.where(ax < 0.46, 0.64, np.where(ax < 0.70, 0.46, 0.26)))
        terrace = ((1.0 - v) <= step_h) & ((1.0 - v) >= step_h - 0.12)
        r_sp = np.hypot(cu * 0.85, (v - 0.62) * 1.4)
        ang_sp = np.arctan2(v - 0.62, cu * 0.85)
        spiral = (r_sp < 0.28) & (np.sin(r_sp * 28.0 - ang_sp * 2.0) > 0.25)
        border = (v < 0.08) | (v > 0.92)
        mask = np.clip(terrace.astype(float) + spiral.astype(float) + border.astype(float), 0.0, 1.0)[..., None]
        return bg_a * (1.0 - mask) + fg_a * mask

    if style == "alecap_gill":
        # Pleated mushroom-lamellae gill ribs with spore-margin dots
        n_ribs = max(16, int(round(max(aspect, 1.0) * 24.0)))
        rib = 0.5 + 0.5 * np.cos(2.0 * math.pi * u * n_ribs)
        dots = (np.hypot(((u * 12.0) % 1.0) - 0.5, (v - 0.14) * 6.0) < 0.22).astype(np.float64)
        t = np.clip(0.65 * (rib ** 1.4) * (1.0 - 0.35 * v) + 0.55 * dots, 0.0, 1.0)[..., None]
        return bg_a * (1.0 - t) + fg_a * t

    return None


@contextmanager
def zeijani_motif_scope():
    register_palette(ZEIJANI_HEX_PALETTE)
    _preload_lfs_pbr_caches()
    orig_motif = paint_mod.motif

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        res = _procedural_zeijani_motif(base, w, h, fg, bg, aspect=aspect)
        if res is not None:
            return res
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. PBR TAGGING & CONFORMED GEOMETRY HELPERS (SPHERICAL CRANIUM + TWO-SURFACE DORSAL PAD)
# ===========================================================================================================

def _tag_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    """Attach `p.pbr` dict metadata to a `Part` or recursively to a list of `Part`s."""
    if isinstance(parts_or_part, (list, tuple)):
        for item in parts_or_part:
            _tag_pbr(item, **pbr_kwargs)
        return parts_or_part
    if parts_or_part is not None:
        cur = dict(getattr(parts_or_part, "pbr", None) or {})
        cur.update(pbr_kwargs)
        parts_or_part.pbr = cur
    return parts_or_part


def _prepare_part_pbr_bands(pt: Part) -> None:
    """Set `disable_auto_band_metal=True` (working around `B(where, ...)` tuple layout) and convert
    copper/bronze/Ṣilbaru-silver `B(...)` trim bands into exact meter-space `pbr_bands`!"""
    cur = dict(getattr(pt, "pbr", None) or {})
    cur["disable_auto_band_metal"] = True
    p_spec = getattr(pt, "paint", None) or {}
    bands = p_spec.get("bands") or []
    if bands:
        _, length = pt.lengths()
        len_m = max(float(length), 1e-4)
        pbr_b = list(cur.get("pbr_bands") or [])
        for b_tup in bands:
            if len(b_tup) >= 5 and isinstance(b_tup[0], str):
                where, f0, f1, _, fg_c = b_tup[:5]
                fg_arr = np.asarray(fg_c, dtype=np.float32)
                is_warm_metal = (fg_arr[0] > 0.30 and fg_arr[1] > 0.14 and fg_arr[0] > fg_arr[2] * 1.45)
                is_silbaru = (fg_arr.min() > 0.45 and (fg_arr.max() - fg_arr.min()) < 0.14)
                if is_warm_metal or is_silbaru:
                    a_m, b_m = float(min(f0, f1)), float(max(f0, f1))
                    if where == "bottom":
                        z0 = max(0.0, len_m - min(b_m, 0.38 * len_m))
                        z1 = max(0.0, len_m - min(a_m, 0.38 * len_m))
                    else:
                        z0 = min(a_m, 0.38 * len_m)
                        z1 = min(b_m, 0.38 * len_m)
                    if z1 - z0 >= 0.004:
                        pbr_b.append((round(z0, 5), round(z1, 5), 0.90 if is_silbaru else 0.86, 0.24 if is_silbaru else 0.30))
        if pbr_b:
            cur["pbr_bands"] = pbr_b
    pt.pbr = cur


def _zeij_compile(
    gid: str,
    label: str,
    slot: str,
    parts: List[Part],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    allow_floating: bool = False,
) -> Dict[str, Any]:
    for pt in parts:
        if pt is not None:
            _prepare_part_pbr_bands(pt)
    return compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="zeijani",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
        allow_floating=allow_floating,
    )


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    plist = host_parts if isinstance(host_parts, (list, tuple)) else [host_parts]
    for hp in plist:
        if isinstance(hp, (list, tuple)):
            sub = _dense_surface_pts(hp)
            if sub is not None:
                chunks.append(sub)
            continue
        if hp is None or getattr(hp, "P", None) is None or hp.P.ndim != 3:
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


def _nearest_pt(pts_flat: np.ndarray, target: Sequence[float]) -> np.ndarray:
    idx = int(np.argmin(np.linalg.norm(pts_flat - np.asarray(target, dtype=np.float64), axis=1)))
    return pts_flat[idx].copy()


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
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
        P_top = sp.P[: min(5, sp.P.shape[0])]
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


def _zeij_sleeves(gid: str, paint: dict, ease: float = 0.016, ease_end: float = 0.0078, rows: int = 14, n: int = 28) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * 0.84]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: dict, host_parts: Sequence[Part], drop: float = 0.090, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.102),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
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

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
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
        sh.no_conform = True
    sh.role = "band"
    return sh


def _proud_crossed_sash(name: str, paint: dict, host_parts: Sequence[Part], width: float = 0.056, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.104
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
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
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
        s.no_conform = True
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: dict, host_parts: Sequence[Part], clearance: float = 0.0094) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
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
        b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _centerline_disc(name: str, z_pos: float, radius: float, paint: dict, host_parts: Sequence[Part], x_off: float = 0.0, thick: float = 0.012) -> Part:
    """Seat a bronze/Ṣilbaru-silver reflector disc, bullion stamp, or glow-phial cleanly onto the front chest/belt."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.016) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.020) & (surf[:, 1] < -0.04)
        if not m.any():
            m = (np.abs(surf[:, 0] - tx) <= 0.028) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.028) & (surf[:, 1] < -0.04)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    p_ctr = np.array([tx, y_front - 0.0040, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                 float(radius), paint, n=14, thick=thick)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _zeij_cuff_wraps(gid: str, paint: dict, f0: float = 0.50, f1: float = 0.95) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1,
                     ease=0.0085, flare=0.003, rows=9, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            add = 0.0035 if r_i == R_c - 1 else (0.0080 if r_i == 0 else 0.0073)
            c28.P[r_i] = ctr + d * ((nrm + add) / np.maximum(nrm, 1e-6))
        out.append(c28)
    return out


def _zeij_sealed_gloves(gid: str, cuff_paint: dict, hand_paint: dict, finger_paint: Optional[dict] = None,
                        f0: float = 0.48, ease: float = 0.0152, knuckle_paint: Optional[dict] = None,
                        ring_paint: Optional[dict] = None) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint,
                           f0=f0, ease=ease, knuckle_paint=knuckle_paint, ring_paint=ring_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00,
                         ease=ease, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == R_c:
                    pass
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _zeij_trousers(gid: str, paint: dict, ease: float = 0.011, ease_end: float = 0.0078, bag: float = 0.005, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _zeij_boots(gid: str, sole_paint: dict, shaft_paint: dict, cuff_paint: Optional[dict] = None, top: float = 0.33, ease_top: float = 0.0085) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _zeij_sandals(gid: str, sole_paint: dict, strap_paint: dict, strap2: Optional[dict] = None) -> List[Part]:
    sd = list(sandal(f"{gid}_sd", sole_paint, strap_paint, guard=True, laces=2, strap_paint2=strap2))
    for pt in sd:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return sd


def _spherical_skull_dome(
    name: str,
    paint: dict,
    f_brow: float = 0.65,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed skull dome raycast (`~+17.5mm`, ZERO conical spires!)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.645)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0210)

    c_sph = a + (b - a) * 0.54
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
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _nose_safe_veil(name: str, paint: dict, f_top: float = 0.46, f_bot: float = -0.07, span_pi: float = 0.48, clearance: float = 0.0185) -> Part:
    """Outside-in BVH raycast face-veil / ancestor half-mask (`covers_face=True`, `>= +18mm` clear of nose tip!)."""
    a, b, up, bk, left, _, _, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 12, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-span_pi * math.pi, span_pi * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        drape_flare = 0.006 * (vf ** 1.4)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.114
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + drape_flare)
    pt = Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")
    return pt


def _stepped_terrace_crest_board(
    name: str,
    dome_pt: Part,
    paint: dict,
    steps: int = 4,
    half_width: float = 0.145,
    height: float = 0.135,
    thick: float = 0.009,
) -> Part:
    """Flat-carved Pueblo/Babylonian stepped cloud-terrace *tablita* or stepped arch-mitre board (`closed=True`)
    seated directly onto the upper crown of `dome_pt` (`0 mm` float, `0` skull penetration).
    Depicts strictly invented Zeijani cloud-terrace / stepped-arch geometry (ZERO conical spires, ZERO Hopi katsinam!)."""
    a, b, up, bk, left, _, _, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    dome_upper = dome_pt.P[max(0, dome_pt.P.shape[0] // 2):].reshape(-1, 3)
    c_crown = a + (b - a) * 0.92 + fwd * 0.012

    n_cols = 25
    xs = np.linspace(-half_width, half_width, n_cols)
    base_pts = np.zeros((n_cols, 3), dtype=np.float64)
    top_h = np.zeros(n_cols, dtype=np.float64)
    for j, xv in enumerate(xs):
        ax = abs(xv) / max(half_width, 1e-5)
        step_idx = min(steps - 1, int(math.floor(ax * steps)))
        top_h[j] = height * (1.0 - (step_idx / float(steps)) * 0.62)
        x_clamp = math.copysign(min(abs(xv), 0.092), xv)
        p_d = _nearest_pt(dome_upper, c_crown + rgt * x_clamp + up * 0.04)
        extra_x = xv - x_clamp
        base_pts[j] = p_d + rgt * extra_x - up * (0.003 if abs(extra_x) < 1e-4 else -0.006)

    rows_b = 7
    Q = np.zeros((rows_b, 2 * n_cols, 3), dtype=np.float64)
    for ri in range(rows_b):
        vr = ri / float(rows_b - 1)
        for j in range(n_cols):
            p_mid = base_pts[j] + up * (top_h[j] * vr)
            Q[ri, j] = p_mid + fwd * (0.5 * thick)
            Q[ri, 2 * n_cols - 1 - j] = p_mid - fwd * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * rows_b, paint, rigid_joint="Head")
    pt.no_conform = True
    return pt


def _obsidian_slit_goggles(gid: str, rim_paint: dict, lens_paint: dict, f_level: float = 0.68) -> List[Part]:
    """Smoked-obsidian `#181A20` (`roughness: 0.14`) surface-daylight slit-goggles seated on brow/eyes."""
    a, b, up, bk, left, _, _, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    c_g = a + (b - a) * float(f_level)
    out = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        d_dir = fwd * 0.90 + rgt * (sgn * 0.36)
        d_dir /= np.linalg.norm(d_dir)
        t_in = first_hit(c_g + d_dir * 0.28, -d_dir, maxd=0.28, bvh=core.BVH)
        r_hit = (0.28 - float(t_in)) if t_in is not None else 0.105
        p_rim = c_g + d_dir * (max(0.085, float(r_hit)) + 0.020)
        s_dir = np.cross(up, d_dir)
        s_dir /= max(float(np.linalg.norm(s_dir)), 1e-6)
        out.append(rosette(f"{gid}_gog_rim_{tag}", p_rim, d_dir, s_dir, radius=0.020, paint=rim_paint, n=12, thick=0.008, rigid_joint="Head"))
        lens = rosette(f"{gid}_gog_lens_{tag}", p_rim + d_dir * 0.0045, d_dir, s_dir, radius=0.015, paint=lens_paint, n=12, thick=0.006, rigid_joint="Head")
        _tag_pbr(lens, roughness=0.14, metallic=0.12)
        out.append(lens)
    return out


def _dorsal_pad(gid: str, pad_paint: dict, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None, host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
    """Exact two-surface dorsal pad on `Spine2`: `+12mm` inner face off back skin, `>= +54mm` outer mounting face."""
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: dict, sink: float = 0.0035) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_a = np.array(ring, dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring_a * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _dorsal_cylinder(name: str, p_mount: np.ndarray, dz: float, dx: float, radius: float, height: float, paint: dict, n: int = 16, sink: float = 0.0035) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + float(radius) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ring_a = np.column_stack([-np.cos(angs) * radius, np.sin(angs) * radius, np.zeros(n)])
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.05), (height * 0.5, 1.0), (height * 0.18, 1.08),
        (-height * 0.18, 1.04), (-height * 0.5, 0.92), (-height * 0.5, 0.05),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring_a * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _mount_blob_on_pad(name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: dict, sink: float = 0.0035) -> Tuple[Part, np.ndarray]:
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: List[Part]) -> List[Part]:
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = "drape"
            pt.rigid_joint = "Spine2"
    return parts


def _coat_kit(
    gid: str,
    coat_paint: dict,
    collar_paint: dict,
    sleeve_paint: dict,
    belt_paint: dict,
    z_bot: Optional[float] = None,
    flare: float = 0.058,
    shawl_paint: Optional[dict] = None,
    sash_paint: Optional[dict] = None,
    buckle_paint: Optional[dict] = None,
) -> Tuple[List[Part], List[Part]]:
    zb = (core.KNEE - 0.036) if z_bot is None else float(z_bot)
    hang = (core.WAIST - 0.02) if zb < core.WAIST - 0.10 else None
    rows = 22 if zb < core.WAIST - 0.10 else 16
    coat = torso_tube(f"{gid}_trunk", zb, core.TOP - 0.004, ease=0.024, paint=coat_paint,
                      n=48, hang_from=hang, flare=flare if hang is not None else 0.0, rows=rows)
    slvs = _zeij_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(coat, slvs)
    hosts = [coat]
    extras: List[Part] = []
    if shawl_paint is not None:
        sh = _proud_shawl(f"{gid}_shawl", 0.118, shawl_paint, hosts, drop=0.090, scallop=0.008)
        extras.append(sh)
        hosts.append(sh)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f"{gid}_sash", sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f"{gid}_belt", core.WAIST - 0.046, core.WAIST + 0.026, belt_paint, hosts)
    extras.append(belt)
    hosts.append(belt)
    if buckle_paint is not None:
        extras.append(_centerline_disc(f"{gid}_buckle", float(belt.P[:, :, 2].mean()), 0.021, buckle_paint, [belt]))
    return [coat, stand_collar(gid, collar_paint, high=0.028), *slvs, *extras], hosts


# ===========================================================================================================
# 3. EIGHT ZERO-IRON ZEIJANI HELD WEAPONS, LANTERNS & SHIELDS (`msh_zeijani_*`)
# ===========================================================================================================

def build_zeijani_props() -> List[Dict[str, Any]]:
    """Build all 8 canonical Zeijani held props (`msh_zeijani_*`) in 100% copper/tin-bronze/Ṣilbaru/obsidian/basalt."""
    props: List[Dict[str, Any]] = []
    cult_meta = {
        "people": "zeijani",
        "culture_label": "Zeijani (Dhelv & Zey'danin)",
        "subset": "Zeijani Arms & Liturgical Gear",
    }

    # 1. `msh_zeijani_tuff_mason_pick` — Double-ended tin-bronze quarry pick on kipuka-wood haft
    m_pick = NativePropMesh()
    m_pick.add_lathe([(-0.16, 0.018), (-0.12, 0.015), (0.50, 0.016), (0.60, 0.019), (0.63, 0.006)], n_seg=16, mat_slot=0)
    m_pick.add_lathe([(-0.08, 0.0175), (0.10, 0.0175)], n_seg=16, mat_slot=2)
    m_pick.add_box((0.0, 0.55, 0.0), (0.024, 0.032, 0.036), mat_slot=1)
    # Forward chisel-pointed tuff pick (+Z) and rear faceted basalt-mason hammer (-Z)
    m_pick.add_blade([(0.53, 0.03, 0.042, 0.016), (0.555, 0.12, 0.032, 0.013), (0.545, 0.22, 0.016, 0.007), (0.530, 0.265, 0.004, 0.002)], mat_slot=1)
    m_pick.add_box((0.0, 0.55, -0.095), (0.020, 0.024, 0.062), mat_slot=1)
    m_pick.add_box((0.0, 0.55, -0.165), (0.025, 0.028, 0.014), mat_slot=1)
    props.append(export_native_prop_glb(
        "msh_zeijani_tuff_mason_pick",
        m_pick,
        [
            {"color": "#523828", "metallic": 0.0, "roughness": 0.72},
            {"color": "#C88E46", "metallic": 0.90, "roughness": 0.32, "relief": "cuneiform_scale"},
            {"color": "#6E5A44", "metallic": 0.0, "roughness": 0.64},
        ],
        {
            **cult_meta,
            "label": "Zeijani Tin-Bronze Tuff-Mason Pick",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "tool",
            "support": [0.0, -0.12, 0.0, 0.0, 0.38, 0.0],
            "blade": [0.46, 0.63],
        },
    ))

    # 2. `msh_zeijani_glow_fungus_lantern` — Pierced bronze & glass cage lantern glowing with `#72F0C0` fungus!
    #    Modeled in `lantern` hang space (`hang: [0, 0, 1]`): bail along Y at Z~0, lantern cage hanging down +Z (0.02..0.24)
    m_lan = NativePropMesh()
    # Bail handle gripped in fist along Y at Z=0
    m_lan.add_lathe([(-0.055, 0.008), (0.055, 0.008)], n_seg=12, mat_slot=0)
    m_lan.add_box((-0.002, -0.052, 0.022), (0.006, 0.006, 0.024), mat_slot=0)
    m_lan.add_box((-0.002, 0.052, 0.022), (0.006, 0.006, 0.024), mat_slot=0)
    # Stepped-arch bronze roof & floor caps along +Z (built via boxes & octagonal pillars)
    m_lan.add_box((0.0, 0.0, 0.048), (0.046, 0.046, 0.010), mat_slot=0)
    m_lan.add_box((0.0, 0.0, 0.034), (0.030, 0.030, 0.008), mat_slot=0)
    m_lan.add_box((0.0, 0.0, 0.215), (0.050, 0.050, 0.012), mat_slot=0)
    for ang_c in (0.25 * math.pi, 0.75 * math.pi, 1.25 * math.pi, 1.75 * math.pi):
        m_lan.add_box((math.cos(ang_c) * 0.046, math.sin(ang_c) * 0.046, 0.132), (0.006, 0.006, 0.076), mat_slot=0)
    # Glowing cyan-emerald `#72F0C0` bioluminescent fungus cluster + glass cylinder core inside cage!
    m_lan.add_box((0.0, 0.0, 0.134), (0.034, 0.034, 0.066), mat_slot=1)
    m_lan.add_box((0.012, -0.010, 0.115), (0.022, 0.022, 0.018), mat_slot=1)
    m_lan.add_box((-0.014, 0.012, 0.150), (0.020, 0.020, 0.016), mat_slot=1)
    m_lan.add_box((0.0, 0.0, 0.194), (0.038, 0.038, 0.014), mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_zeijani_glow_fungus_lantern",
        m_lan,
        [
            {"color": "#C88E46", "metallic": 0.90, "roughness": 0.30, "pattern": "zeijani/jali", "pat_mix": 0.45},
            {"color": "#72F0C0", "metallic": 0.0, "roughness": 0.22, "emissive": "#72F0C0", "emissive_energy": 2.2},
            {"color": "#5C2D58", "metallic": 0.0, "roughness": 0.78},
        ],
        {
            **cult_meta,
            "label": "Zeijani Glow-Fungus Bronze Lantern",
            "slot": "hand",
            "hand": "L",
            "grip": "fist",
            "kind": "tool",
            "hang": [0.0, 0.0, 1.0],
            "hang_clear": [0.075, 0.055, 0.235],
        },
    ))

    # 3. `msh_zeijani_kiva_basalt_staff` — Octagonal Raufarhólshellir red-basalt & Ṣilbaru silver spiral-arch staff
    m_stf = NativePropMesh()
    m_stf.add_lathe([(-0.68, 0.010), (-0.62, 0.016), (0.88, 0.017), (0.98, 0.022)], n_seg=8, mat_slot=0)
    for y_ring in (-0.64, -0.14, 0.14, 0.56, 0.94):
        m_stf.add_lathe([(y_ring - 0.018, 0.021), (y_ring + 0.018, 0.021)], n_seg=12, mat_slot=1)
    # Stepped-arch Ṣilbaru silver finial framing glowing amethyst/cyan thunderegg vug crystal
    m_stf.add_box((0.0, 1.02, 0.0), (0.018, 0.016, 0.068), mat_slot=1)
    m_stf.add_box((0.0, 1.11, 0.052), (0.014, 0.075, 0.014), mat_slot=1)
    m_stf.add_box((0.0, 1.11, -0.052), (0.014, 0.075, 0.014), mat_slot=1)
    m_stf.add_box((0.0, 1.19, 0.0), (0.016, 0.016, 0.062), mat_slot=1)
    m_stf.add_box((0.0, 1.22, 0.0), (0.014, 0.016, 0.038), mat_slot=1)
    m_stf.add_lathe([(1.06, 0.008), (1.11, 0.030), (1.16, 0.008)], n_seg=10, mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_zeijani_kiva_basalt_staff",
        m_stf,
        [
            {"color": "#8C2438", "metallic": 0.08, "roughness": 0.38, "relief": "cuneiform_scale"},
            {"color": "#DCE2EA", "metallic": 0.93, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#8E5CE6", "metallic": 0.15, "roughness": 0.18, "emissive": "#72F0C0", "emissive_energy": 1.6},
        ],
        {
            **cult_meta,
            "label": "Zeijani Raufarhólshellir Basalt & Silbaru Kiva Staff",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "staff",
            "support": [0.0, 0.26, 0.0, 0.0, 0.78, 0.0],
            "blade": [0.96, 1.24],
        },
    ))

    # 4. `msh_zeijani_obsidian_kopesh` — Sickle-curved bronze spine inset with mirror-black knapped obsidian edge
    m_kop = NativePropMesh()
    m_kop.add_lathe([(-0.12, 0.024), (-0.09, 0.015), (0.07, 0.016), (0.095, 0.024)], n_seg=14, mat_slot=2)
    m_kop.add_box((0.0, 0.095, 0.0), (0.018, 0.014, 0.048), mat_slot=0)
    # Cast tin-bronze sickle spine (-Z back) + inset mirror-black knapped obsidian cutting teeth (+Z edge)
    kop_spine = [
        (0.11, 0.000, 0.034, 0.009),
        (0.24, -0.010, 0.038, 0.009),
        (0.38, 0.018, 0.044, 0.008),
        (0.52, 0.058, 0.046, 0.008),
        (0.65, 0.072, 0.040, 0.007),
        (0.75, 0.048, 0.026, 0.005),
        (0.81, 0.012, 0.008, 0.002),
    ]
    m_kop.add_blade(kop_spine, mat_slot=0)
    kop_obs = [
        (0.24, 0.014, 0.022, 0.0045),
        (0.38, 0.042, 0.026, 0.0045),
        (0.52, 0.082, 0.028, 0.0045),
        (0.65, 0.092, 0.024, 0.0040),
        (0.75, 0.062, 0.016, 0.0030),
        (0.81, 0.018, 0.005, 0.0015),
    ]
    m_kop.add_blade(kop_obs, mat_slot=1)
    props.append(export_native_prop_glb(
        "msh_zeijani_obsidian_kopesh",
        m_kop,
        [
            {"color": "#C88E46", "metallic": 0.91, "roughness": 0.29, "relief": "cuneiform_scale"},
            {"color": "#181A20", "metallic": 0.14, "roughness": 0.14},
            {"color": "#DCE2EA", "metallic": 0.92, "roughness": 0.26},
        ],
        {
            **cult_meta,
            "label": "Zeijani Bronze & Knapped-Obsidian Khopesh",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "sword",
            "blade": [0.11, 0.81],
        },
    ))

    # 5. `msh_zeijani_tube_boar_spear` — Lugged tin-bronze lava-tube spear
    m_spr = NativePropMesh()
    m_spr.add_lathe([(-0.68, 0.006), (-0.60, 0.018), (-0.54, 0.015), (0.98, 0.016), (1.06, 0.021)], n_seg=14, mat_slot=0)
    m_spr.add_lathe([(-0.08, 0.0175), (0.28, 0.0175)], n_seg=14, mat_slot=2)
    # Stepped-wing bronze boar-stop lugs at Y=1.06 + broad leaf tin-bronze spearhead with obsidian core
    m_spr.add_box((0.0, 1.07, 0.0), (0.014, 0.018, 0.092), mat_slot=1)
    m_spr.add_box((0.0, 1.09, 0.0), (0.012, 0.014, 0.064), mat_slot=1)
    m_spr.add_blade([
        (1.09, 0.0, 0.056, 0.011),
        (1.20, 0.0, 0.068, 0.010),
        (1.34, 0.0, 0.044, 0.007),
        (1.48, 0.0, 0.005, 0.002),
    ], mat_slot=1)
    props.append(export_native_prop_glb(
        "msh_zeijani_tube_boar_spear",
        m_spr,
        [
            {"color": "#523828", "metallic": 0.0, "roughness": 0.70},
            {"color": "#C88E46", "metallic": 0.91, "roughness": 0.30, "relief": "cuneiform_scale"},
            {"color": "#6E5A44", "metallic": 0.0, "roughness": 0.62},
        ],
        {
            **cult_meta,
            "label": "Zeijani Lugged Tin-Bronze Lava-Tube Boar Spear",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "spear",
            "support": [0.0, 0.28, 0.0, 0.0, 0.86, 0.0],
            "blade": [1.06, 1.48],
        },
    ))

    # 6. `msh_zeijani_kipuka_poison_bow` — Compact horn-and-kipuka bow with green/white angel-trumpet lacquer tips
    m_bow = NativePropMesh()
    # Cast-bronze & Ṣilbaru riser at Y=-0.10..+0.10
    m_bow.add_lathe([(-0.10, 0.016), (0.0, 0.019), (0.10, 0.016)], n_seg=12, mat_slot=1)
    # Upper & lower recurve kipuka-horn limbs curving back toward Z=-0.09 at Y=+-0.64
    for sgn_y in (1.0, -1.0):
        limb_st = [
            (sgn_y * 0.09, 0.004, 0.028, 0.011),
            (sgn_y * 0.24, 0.014, 0.026, 0.010),
            (sgn_y * 0.40, -0.012, 0.022, 0.008),
            (sgn_y * 0.54, -0.062, 0.017, 0.007),
        ]
        if sgn_y < 0:
            limb_st = list(reversed(limb_st))
        m_bow.add_blade(limb_st, mat_slot=0)
        tip_st = [
            (sgn_y * 0.53, -0.060, 0.017, 0.007),
            (sgn_y * 0.61, -0.088, 0.013, 0.005),
            (sgn_y * 0.65, -0.086, 0.008, 0.004),
        ]
        if sgn_y < 0:
            tip_st = list(reversed(tip_st))
        m_bow.add_blade(tip_st, mat_slot=2)
    # Taut fungal-sinew bowstring between (0, +0.64, -0.088) and (0, -0.64, -0.088)
    m_bow.add_lathe([(-0.64, 0.0022), (0.64, 0.0022)], n_seg=6, offset=(0.0, 0.0, -0.088), mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_zeijani_kipuka_poison_bow",
        m_bow,
        [
            {"color": "#465438", "metallic": 0.0, "roughness": 0.44},
            {"color": "#C88E46", "metallic": 0.90, "roughness": 0.30, "relief": "cuneiform_scale"},
            {"color": "#EAE6DC", "metallic": 0.0, "roughness": 0.26},
        ],
        {
            **cult_meta,
            "label": "Zeijani Kipuka Horn & Angel-Trumpet Poison Bow",
            "slot": "hand",
            "hand": "L",
            "both": True,
            "grip": "fist",
            "kind": "bow",
            "arrow_arm": 1.65,
            "string": [0.0, 0.64, -0.088, 0.0, -0.64, -0.088],
            "arrow": "arrow",
        },
    ))

    # 7. `msh_zeijani_ranj_thurible` — Stepped-arch pierced bronze Ranj-incense censer on short chain-rod
    m_thu = NativePropMesh()
    m_thu.add_lathe([(-0.11, 0.018), (-0.08, 0.013), (0.14, 0.013), (0.18, 0.020)], n_seg=12, mat_slot=0)
    # Chain-rods extending to stepped-arch pierced bronze censer vessel (`Y = 0.26..0.52`)
    for ang_r in (0.0, 0.67 * math.pi, 1.33 * math.pi):
        m_thu.add_lathe([(0.17, 0.004), (0.31, 0.004)], n_seg=6, offset=(math.cos(ang_r) * 0.022, 0.0, math.sin(ang_r) * 0.022), mat_slot=0)
    m_thu.add_lathe([
        (0.30, 0.016), (0.33, 0.056), (0.39, 0.068),
        (0.45, 0.054), (0.49, 0.036), (0.53, 0.020), (0.56, 0.006),
    ], n_seg=8, mat_slot=0)
    m_thu.add_lathe([(0.34, 0.044), (0.40, 0.052), (0.44, 0.040)], n_seg=8, mat_slot=1)
    props.append(export_native_prop_glb(
        "msh_zeijani_ranj_thurible",
        m_thu,
        [
            {"color": "#C88E46", "metallic": 0.90, "roughness": 0.30, "pattern": "zeijani/jali", "pat_mix": 0.48},
            {"color": "#B83C24", "metallic": 0.0, "roughness": 0.35, "emissive": "#E05A2B", "emissive_energy": 1.8},
        ],
        {
            **cult_meta,
            "label": "Zeijani Stepped-Arch Bronze Ranj Thurible",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "mace",
            "blade": [0.30, 0.56],
        },
    ))

    # 8. `msh_zeijani_labyrinth_shield` — Stepped-arch / oval bronze-and-mat-leather shield facing +X!
    m_shd = NativePropMesh()
    m_shd.add_shield_dish(radius_y=0.38, radius_z=0.29, dome_x=0.058, thick=0.014, n_rings=8, n_seg=28, center=(0.042, 0.0, 0.0), mat_front=0, mat_rim=1)
    # Embossed Spiral-in-Stepped-Arch Ṣilbaru silver & cast-bronze boss facing +X
    m_shd.add_box((0.104, 0.0, 0.0), (0.012, 0.095, 0.075), mat_slot=2)
    m_shd.add_box((0.112, 0.045, 0.0), (0.010, 0.055, 0.052), mat_slot=2)
    m_shd.add_box((0.118, 0.0, 0.0), (0.012, 0.040, 0.040), mat_slot=1)
    # Rear grip bar at X=0
    m_shd.add_lathe([(-0.08, 0.013), (0.08, 0.013)], n_seg=10, offset=(0.0, 0.0, 0.0), mat_slot=1)
    props.append(export_native_prop_glb(
        "msh_zeijani_labyrinth_shield",
        m_shd,
        [
            {"color": "#8C2438", "metallic": 0.35, "roughness": 0.44, "pattern": "zeijani/labyrinth-relief", "pat_mix": 0.72},
            {"color": "#C88E46", "metallic": 0.91, "roughness": 0.30, "relief": "cuneiform_scale"},
            {"color": "#DCE2EA", "metallic": 0.94, "roughness": 0.24, "relief": "watered_fluted"},
        ],
        {
            **cult_meta,
            "label": "Zeijani Labyrinth-Relief Bronze & Basalt Shield",
            "slot": "shield",
            "hand": "L",
            "grip": "fist",
            "low_turn": 90,
            "kind": "shield",
        },
    ))

    return props


# ===========================================================================================================
# 4. ALL 15 SYMMETRIC M+F ZEIJANI TIERS (`90M + 90F = 180` 1K PBR GARMENTS)
# ===========================================================================================================

ZEIJANI_TIERS: List[List[Any]] = [
    ["zeij_tuff_mason",        0.14],
    ["zeij_alecap_grower",     0.12],
    ["zeij_lampwright",        0.07],
    ["zeij_alecap_distiller",  0.07],
    ["zeij_silbaru_smith",     0.07],
    ["zeij_stone_door_guard",  0.10],
    ["zeij_tube_scout",        0.08],
    ["zeij_kipuka_archer",     0.08],
    ["zeij_zeydanin_broker",   0.07],
    ["zeij_kiva_thurifer",     0.05],
    ["zeij_tablita_priest",    0.04],
    ["zeij_vug_oracle",        0.03],
    ["zeij_ossuary_binder",    0.03],
    ["zeij_red_room_archon",   0.05],
    ["zeij_hero_delve_warden", 0.00],
]

ZEIJANI_TIER_LABELS: Dict[str, str] = {
    "zeij_tuff_mason":        "Dhelv Gallery-Hewn Tuff Quarryman & Rolling-Stone Door Wright",
    "zeij_alecap_grower":     "Dark-Bed Alecap & Bioluminescent Spore Cultivator",
    "zeij_lampwright":        "Bioluminescent Glow-Fungus Lampwright & Light-Well Tender",
    "zeij_alecap_distiller":  "Nūru-Shaplu Purple-Dyed Alecap Brewer & Cave-Alchemist",
    "zeij_silbaru_smith":     "Silbaru Silver/Bronze Cupellator & Obsidian Knapper",
    "zeij_stone_door_guard":  "Dhelv Rolling-Stone Gate & Hub-Square Heavy Guard",
    "zeij_tube_scout":        "Braided Lava-Tube Pathfinder & CO2-Hollow Canary Sentinel",
    "zeij_kipuka_archer":     "Windward Kipuka Angel-Trumpet Poison-Archer",
    "zeij_zeydanin_broker":   "Ze-Tānin Old-Stack Factor & Daylight-Veiled Merchant",
    "zeij_kiva_thurifer":     "Sunken Kiva Ranj-Incense Thurifer & Cloud-Liturgist",
    "zeij_tablita_priest":    "Tablita Spirit-Priest (Hidden Ones, Lamp Mother & Serpent)",
    "zeij_vug_oracle":        "Stār-eggim Thunderegg & Bismuth-Vug Cantor (Bīt-Stār)",
    "zeij_ossuary_binder":    "Deep Catacomb Ossuary & Mummy-Shroud Keeper",
    "zeij_red_room_archon":   "Polished Oxidized-Basalt Red-Room Patrician & Elder",
    "zeij_hero_delve_warden": "Shakkanakku of the Sealed Throat (Flagship Delve-Warden)",
}


def _build_zeijani_sex_wardrobe(sex: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}

    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h

    # Zero-iron shared metallic/material paints
    p_copper   = P("zeij_copper", 0.03, fabric="metal.copper.mantra")
    p_bronze   = P("zeij_bronze", 0.03, fabric="metal.bronze")
    p_brz_cast = P("zeij_bronze_dark", 0.04, fabric="metal.bronze.cast")
    p_silbaru  = P("zeij_silbaru", 0.02, fabric="metal.bronze")
    p_gold     = P("zeij_gold", 0.02, fabric="metal.bronze")
    p_obsidian = P("zeij_obsidian", 0.01, fabric="stone.obsidian")
    p_mat_lth  = leathery(P("zeij_mat_leather", 0.05, fabric="organic.fungus.leather"))
    p_mat_olv  = leathery(P("zeij_mat_olive", 0.05, fabric="organic.fungus.leather"))
    p_kipuka_w = P("zeij_kipuka_wood", 0.06, fabric="leather.cuir_bouilli")
    p_glow_em  = P("zeij_glow_cyan", 0.02, fabric="stone.tuff.polished")
    p_vug_em   = P("zeij_vug_amethyst", 0.03, fabric="stone.tuff.polished")

    def _add_tier(
        tier_key: str,
        region: str,
        head_ent: Dict[str, Any],
        torso_ent: Dict[str, Any],
        gloves_ent: Dict[str, Any],
        legs_ent: Dict[str, Any],
        feet_ent: Dict[str, Any],
        back_ent: Dict[str, Any],
        hold: Dict[str, str],
    ) -> None:
        for ent in (head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent):
            items.append(ent)
        outfits[tier_key] = {
            "head": head_ent["id"],
            "torso": torso_ent["id"],
            "gloves": gloves_ent["id"],
            "legs": legs_ent["id"],
            "feet": feet_ent["id"],
            "back": back_ent["id"],
            "region": region,
            "hold": hold,
        }

    # -------------------------------------------------------------------------------------------------------
    # Z1: `zeij_tuff_mason` (0.14, region: "dhelv_galleries")
    # -------------------------------------------------------------------------------------------------------
    p_z1_wrap = P("zeij_tuff_cream", 0.05, [
        B("bottom", 0.0, 0.32, "cuneiform_tuff", "zeij_bronze", "zeij_tuff_cream", 0.16),
    ], fabric="cloth.linen.sea")
    z1_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_mason_wrap_d", p_z1_wrap, bulge=0.022), pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.45)
    z1_neck = _tag_pbr(crown_band(f"zeij_{sex}_mason_wrap_n", p_z1_wrap, -0.10, 0.12, ease=0.024, flare=0.010, rows=4, n=36), pattern="zeijani/textile", pat_albedo_mix=0.35)
    e_z1_h = _zeij_compile(f"zeij_{sex}_mason_wrap", "Cream Tuff-Dust Quarryman Turban-Wrap", "head", [z1_dome, z1_neck], covers_hair=True)

    p_z1_tunic = P("zeij_cave_linen", 0.06, [
        B("bottom", 0.0, 0.14, "cuneiform_tuff", "zeij_oxide_red", "zeij_tuff_cream", 0.15),
    ], fabric="cloth.linen.sea")
    p_z1_apron = P("zeij_mat_leather", 0.05, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_bronze", "zeij_mat_leather", 0.16),
    ], fabric="organic.fungus.leather")
    z1_t_parts, z1_hosts = _coat_kit(
        f"zeij_{sex}_mason_apron", p_z1_apron, p_z1_tunic, p_z1_tunic, p_mat_lth,
        z_bot=core.KNEE + 0.06, flare=0.042, shawl_paint=p_z1_tunic, buckle_paint=p_bronze,
    )
    _tag_pbr(z1_t_parts[0], pattern="zeijani/textile", pat_albedo_mix=0.38)
    e_z1_t = _zeij_compile(f"zeij_{sex}_mason_apron", "Mat-Leather Quarryman Apron & Cuneiform Cave-Linen Tunic", "torso", z1_t_parts)

    e_z1_g = _zeij_compile(f"zeij_{sex}_mason_wraps", "Corded Mat-Leather & Copper Quarryman Wrist-Guards", "gloves",
                           _zeij_cuff_wraps(f"zeij_{sex}_mason_wraps", p_mat_lth))

    p_z1_legs = P("zeij_basalt_dark", 0.06, [
        B("bottom", 0.0, 0.18, "cuneiform_tuff", "zeij_tuff_cream", "zeij_basalt_dark", 0.16),
    ], fabric="cloth.wool.fulled")
    e_z1_l = _zeij_compile(f"zeij_{sex}_mason_trousers", "Basalt-Knee Padded Gallery Work Trousers", "legs",
                           _zeij_trousers(f"zeij_{sex}_mason_trousers", p_z1_legs, bag=0.010), legged=True)

    e_z1_f = _zeij_compile(f"zeij_{sex}_mason_boots", "Tuff-Soled Dhelv Quarry Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_mason_boots", P("zeij_tuff_cream", 0.05, fabric="stone.tuff.hewn"), p_mat_lth, cuff_paint=p_copper))

    z1_pad, z1_pm = _dorsal_pad(f"zeij_{sex}_mason_hod", p_mat_lth, host_torso=z1_hosts)
    z1_box, z1_bc = _dorsal_box(f"zeij_{sex}_mason_hod_box", z1_pm, 0.01, 0.0, 0.22, 0.25, 0.11, p_kipuka_w)
    _tag_pbr(z1_box, pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.45)
    z1_w1, _ = _dorsal_cylinder(f"zeij_{sex}_mason_wedge_l", z1_pm, 0.11, -0.055, 0.022, 0.12, p_bronze)
    z1_w2, _ = _dorsal_cylinder(f"zeij_{sex}_mason_wedge_r", z1_pm, 0.11, 0.055, 0.022, 0.12, p_copper)
    e_z1_b = _zeij_compile(f"zeij_{sex}_mason_hod", "Dorsal Mason Hod, Bronze Wedges & Plumb-Bob", "back",
                           _lock_dorsal([*z1_pad, z1_box, z1_w1, z1_w2]))

    _add_tier("zeij_tuff_mason", "dhelv_galleries", e_z1_h, e_z1_t, e_z1_g, e_z1_l, e_z1_f, e_z1_b,
              {"R": "msh_zeijani_tuff_mason_pick", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z2: `zeij_alecap_grower` (0.12, region: "dhelv_galleries")
    # -------------------------------------------------------------------------------------------------------
    p_z2_cap = P("zeij_alecap_lilac", 0.04, [
        B("bottom", 0.0, 0.25, "alecap_gill", "zeij_alecap_purple", "zeij_alecap_lilac", 0.14),
    ], fabric="organic.fungus.cap")
    z2_beret = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_grower_cap_d", p_z2_cap, bulge=0.032), pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.48)
    e_z2_h = _zeij_compile(f"zeij_{sex}_grower_cap", "Pleated Mushroom-Cap Felt Cultivator Beret", "head", [z2_beret], covers_hair=True)

    p_z2_smock = P("zeij_mat_olive", 0.05, [
        B("bottom", 0.0, 0.18, "alecap_gill", "zeij_alecap_lilac", "zeij_alecap_purple", 0.15),
    ], [PN(0.18, 0.90, "alecap_gill", "zeij_alecap_purple", "zeij_mat_olive", 0.22)], fabric="organic.fungus.gill")
    z2_t_parts, z2_hosts = _coat_kit(
        f"zeij_{sex}_grower_smock", p_z2_smock, p_z2_cap, p_z2_smock, p_mat_olv,
        z_bot=core.KNEE + 0.02, flare=0.055, shawl_paint=p_z2_cap, buckle_paint=p_copper,
    )
    _tag_pbr(z2_t_parts[0], pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.42)
    e_z2_t = _zeij_compile(f"zeij_{sex}_grower_smock", "Damp-Proofed Mat-Leather & Alecap-Gill Pleated Smock", "torso", z2_t_parts)

    e_z2_g = _zeij_compile(f"zeij_{sex}_grower_gloves", "Spore-Stained Mycologist Mat-Leather Gloves", "gloves",
                           _zeij_sealed_gloves(f"zeij_{sex}_grower_gloves", p_mat_olv, p_z2_cap))

    p_z2_legs = P("zeij_alecap_purple", 0.05, fabric="cloth.wool")
    e_z2_l = _zeij_compile(f"zeij_{sex}_grower_breeches", "Gathered Cave-Wool Cultivator Breeches", "legs",
                           _zeij_trousers(f"zeij_{sex}_grower_breeches", p_z2_legs, bag=0.012), legged=True)

    e_z2_f = _zeij_compile(f"zeij_{sex}_grower_clogs", "Carved Kipuka-Wood Cave Clogs", "feet",
                           _zeij_boots(f"zeij_{sex}_grower_clogs", p_kipuka_w, p_mat_olv, cuff_paint=p_z2_cap, top=0.26))

    z2_pad, z2_pm = _dorsal_pad(f"zeij_{sex}_grower_basket", p_mat_olv, host_torso=z2_hosts)
    z2_tray, _ = _dorsal_cylinder(f"zeij_{sex}_grower_tray", z2_pm, -0.01, 0.0, 0.115, 0.24, p_kipuka_w)
    z2_cap1, _ = _mount_blob_on_pad(f"zeij_{sex}_glowcap_l", z2_pm, 0.10, -0.046, (0.085, 0.145, 0.068), p_glow_em, sink=0.003)
    z2_cap2, _ = _mount_blob_on_pad(f"zeij_{sex}_glowcap_r", z2_pm, 0.09, 0.048, (0.076, 0.140, 0.062), p_glow_em, sink=0.003)
    _tag_pbr([z2_cap1, z2_cap2], emissive="#72F0C0", emissive_energy=2.2, roughness=0.28)
    e_z2_b = _zeij_compile(f"zeij_{sex}_grower_basket", "Dorsal Spore-Tray Sprouting Bioluminescent Glow-Caps", "back",
                           _lock_dorsal([*z2_pad, z2_tray, z2_cap1, z2_cap2]))

    _add_tier("zeij_alecap_grower", "dhelv_galleries", e_z2_h, e_z2_t, e_z2_g, e_z2_l, e_z2_f, e_z2_b,
              {"L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z3: `zeij_lampwright` (0.07, region: "dhelv_galleries")
    # -------------------------------------------------------------------------------------------------------
    p_z3_hood = P("zeij_oxide_slate", 0.04, [
        B("bottom", 0.0, 0.22, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_slate", 0.16),
    ], fabric="cloth.wool.fulled")
    z3_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_lamp_hood_d", p_z3_hood, bulge=0.016), pattern="zeijani/sky-dome", pat_albedo_mix=0.45, silver_trim=True)
    z3_gogs = _obsidian_slit_goggles(f"zeij_{sex}_lamp_hood", p_bronze, p_obsidian, f_level=0.72)
    e_z3_h = _zeij_compile(f"zeij_{sex}_lamp_hood", "Lampwright Cowl w/ Smoked-Obsidian Skylight Glare Lenses", "head",
                           [z3_dome, *z3_gogs], covers_hair=True)

    p_z3_vest = P("zeij_alecap_purple", 0.04, [
        B("bottom", 0.0, 0.14, "cuneiform_tuff", "zeij_silbaru", "zeij_alecap_purple", 0.15),
    ], fabric="cloth.wool")
    z3_t_parts, z3_hosts = _coat_kit(
        f"zeij_{sex}_lamp_vest", p_z3_vest, p_bronze, p_z3_vest, p_mat_lth,
        z_bot=core.WAIST - 0.056, sash_paint=p_mat_lth, buckle_paint=p_bronze,
    )
    _tag_pbr(z3_t_parts[0], pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.52, silver_trim=True)
    # Concave bronze & Ṣilbaru silver reflector discs + emissive #72F0C0 glow-culture phials on chest harness!
    z3_mir_c = _tag_pbr(_centerline_disc(f"zeij_{sex}_refl_silbaru", 0.60 * core.TOP + 0.40 * core.WAIST, 0.032, p_silbaru, z3_hosts), metallic=0.95, roughness=0.16)
    z3_mir_l = _tag_pbr(_centerline_disc(f"zeij_{sex}_refl_brz_l", 0.46 * core.TOP + 0.54 * core.WAIST, 0.024, p_bronze, z3_hosts, x_off=-0.052), metallic=0.92, roughness=0.22)
    z3_ph_r  = _tag_pbr(_centerline_disc(f"zeij_{sex}_phial_glow", 0.46 * core.TOP + 0.54 * core.WAIST, 0.020, p_glow_em, z3_hosts, x_off=0.052, thick=0.018),
                        emissive="#72F0C0", emissive_energy=2.2, roughness=0.18)
    z3_t_parts.extend([z3_mir_c, z3_mir_l, z3_ph_r])
    e_z3_t = _zeij_compile(f"zeij_{sex}_lamp_vest", "Reflector-Disc & Glow-Phial Lampwright Harness Tunic", "torso", z3_t_parts)

    p_z3_cuff = P("zeij_mat_leather", 0.04, [B("top", 0.0, 0.22, "solid", "zeij_bronze")], fabric="leather.polished")
    e_z3_g = _zeij_compile(f"zeij_{sex}_lamp_cuffs", "Bronze-Buckled Lampwright Cuffs", "gloves",
                           _zeij_cuff_wraps(f"zeij_{sex}_lamp_cuffs", p_z3_cuff))

    e_z3_l = _zeij_compile(f"zeij_{sex}_lamp_trousers", "Tapered Light-Well Gallery Trousers", "legs",
                           _zeij_trousers(f"zeij_{sex}_lamp_trousers", P("zeij_oxide_slate", 0.05, fabric="cloth.wool")), legged=True)

    e_z3_f = _zeij_compile(f"zeij_{sex}_lamp_boots", "Bronze-Buckled Light-Well Tender Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_lamp_boots", p_bronze, p_mat_lth, cuff_paint=p_bronze))

    z3_pad, z3_pm = _dorsal_pad(f"zeij_{sex}_lamp_mirrors", p_mat_lth, host_torso=z3_hosts)
    z3_frm, z3_fc = _dorsal_box(f"zeij_{sex}_mirror_frame", z3_pm, 0.02, 0.0, 0.21, 0.24, 0.08, p_bronze)
    _tag_pbr(z3_frm, pattern="zeijani/jali", pat_albedo_mix=0.45, metallic=0.90, roughness=0.28)
    z3_dish = rosette(f"zeij_{sex}_dorsal_reflector", z3_fc + np.array([0.0, 0.044, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.078, paint=p_silbaru, n=18, thick=0.012, rigid_joint="Spine2")
    _tag_pbr(z3_dish, metallic=0.96, roughness=0.14)
    z3_bulb = rosette(f"zeij_{sex}_dorsal_glowphial", z3_fc + np.array([0.0, 0.054, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.026, paint=p_glow_em, n=12, thick=0.018, rigid_joint="Spine2")
    _tag_pbr(z3_bulb, emissive="#72F0C0", emissive_energy=2.2, roughness=0.18)
    e_z3_b = _zeij_compile(f"zeij_{sex}_lamp_mirrors", "Dorsal Bronze Light-Well Mirror & Glow-Phial Pack", "back",
                           _lock_dorsal([*z3_pad, z3_frm, z3_dish, z3_bulb]))

    _add_tier("zeij_lampwright", "dhelv_galleries", e_z3_h, e_z3_t, e_z3_g, e_z3_l, e_z3_f, e_z3_b,
              {"L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z4: `zeij_alecap_distiller` (0.07, region: "dhelv_galleries")
    # -------------------------------------------------------------------------------------------------------
    p_z4_turb = P("zeij_alecap_purple", 0.04, [
        B("bottom", 0.0, 0.34, "cuneiform_tuff", "zeij_copper", "zeij_oxide_violet", 0.16),
    ], fabric="cloth.wool.fulled")
    z4_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_brew_turban_d", p_z4_turb, bulge=0.028), pattern="zeijani/textile", pat_albedo_mix=0.45)
    z4_pin_p = _nearest_pt(z4_dome.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.72 + (fwd_h * 0.82 + rgt_h * 0.45) * 0.12)
    z4_pin = rosette(f"zeij_{sex}_hydrometer_pin", z4_pin_p + fwd_h * 0.004, fwd_h, up_h, 0.017, p_copper, n=12, thick=0.010, rigid_joint="Head")
    e_z4_h = _zeij_compile(f"zeij_{sex}_brew_turban", "Coiled Alecap-Purple Felt Turban w/ Copper Hydrometer Pin", "head",
                           [z4_dome, z4_pin], covers_hair=True)

    p_z4_coat = P("zeij_oxide_violet", 0.04, [
        B("bottom", 0.0, 0.14, "cuneiform_tuff", "zeij_copper", "zeij_alecap_purple", 0.15),
    ], fabric="cloth.wool")
    z4_t_parts, z4_hosts = _coat_kit(
        f"zeij_{sex}_brew_coat", p_z4_coat, p_copper, p_z4_coat, p_copper,
        z_bot=core.KNEE - 0.038, flare=0.064, shawl_paint=p_z4_turb, sash_paint=p_copper, buckle_paint=p_copper,
    )
    _tag_pbr(z4_t_parts[0], pattern="zeijani/textile", pat_albedo_mix=0.60)
    e_z4_t = _zeij_compile(f"zeij_{sex}_brew_coat", "Cappadocian Alecap Brewer Coat & Copper Manifold Baldric", "torso", z4_t_parts)

    e_z4_g = _zeij_compile(f"zeij_{sex}_brew_gloves", "Acid-Cured Mat-Leather Distiller Gauntlets", "gloves",
                           _zeij_sealed_gloves(f"zeij_{sex}_brew_gloves", p_copper, p_mat_lth))

    p_z4_skirt = P("zeij_tuff_cream", 0.04, [
        B("bottom", 0.0, 0.16, "alecap_gill", "zeij_alecap_purple", "zeij_tuff_cream", 0.16),
    ], fabric="cloth.linen.sea")
    z4_l_pts = _tag_pbr(_zeij_trousers(f"zeij_{sex}_brew_skirt", p_z4_skirt, bag=0.016), relief="pleated_hakama")
    e_z4_l = _zeij_compile(f"zeij_{sex}_brew_skirt", "Pleated Alecap & Cream Undertunic Breeches", "legs", z4_l_pts, legged=True)

    e_z4_f = _zeij_compile(f"zeij_{sex}_brew_boots", "Copper-Clasped Distillery Cave Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_brew_boots", p_copper, p_mat_lth, cuff_paint=p_z4_turb))

    z4_pad, z4_pm = _dorsal_pad(f"zeij_{sex}_brew_retort", p_mat_lth, host_torso=z4_hosts)
    z4_cask, _ = _dorsal_cylinder(f"zeij_{sex}_brew_cask", z4_pm, -0.02, -0.035, 0.068, 0.23, p_kipuka_w)
    z4_ret, _  = _dorsal_cylinder(f"zeij_{sex}_copper_retort", z4_pm, 0.03, 0.055, 0.048, 0.21, p_copper)
    e_z4_b = _zeij_compile(f"zeij_{sex}_brew_retort", "Dorsal Copper Alembic Retort & Alecap Cask", "back",
                           _lock_dorsal([*z4_pad, z4_cask, z4_ret]))

    _add_tier("zeij_alecap_distiller", "dhelv_galleries", e_z4_h, e_z4_t, e_z4_g, e_z4_l, e_z4_f, e_z4_b,
              {"R": "msh_zeijani_kiva_basalt_staff", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z5: `zeij_silbaru_smith` (0.07, region: "dhelv_galleries" — stamped Ṣilbaru silver discs, silver_trim: True)
    # -------------------------------------------------------------------------------------------------------
    p_z5_cowl = P("zeij_mat_leather", 0.05, [
        B("bottom", 0.0, 0.28, "cuneiform_tuff", "zeij_silbaru", "zeij_mat_leather", 0.16),
    ], fabric="organic.fungus.leather")
    z5_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_smith_cowl_d", p_z5_cowl, bulge=0.014), silver_trim=True)
    z5_brow = crown_band(f"zeij_{sex}_smith_brow", p_bronze, 0.64, 0.75, ease=0.022, flare=0.008, rows=4, n=40)
    z5_gogs = _obsidian_slit_goggles(f"zeij_{sex}_smith_cowl", p_copper, P("zeij_ranj_amber", 0.02, fabric="stone.obsidian"), f_level=0.69)
    e_z5_h = _zeij_compile(f"zeij_{sex}_smith_cowl", "Heat-Shielded Mat-Hide Cupellator Cowl & Bronze Brow-Plate", "head",
                           [z5_dome, z5_brow, *z5_gogs], covers_hair=True)

    p_z5_coat = P("zeij_oxide_red", 0.05, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_red", 0.15),
        B("top", 0.0, 0.10, "solid", "zeij_silbaru"),
    ], fabric="rock.basalt.oxidised")
    z5_t_parts, z5_hosts = _coat_kit(
        f"zeij_{sex}_smith_coat", p_z5_coat, p_silbaru, p_mat_lth, p_mat_lth,
        z_bot=core.KNEE + 0.03, flare=0.048, shawl_paint=p_mat_lth, buckle_paint=p_silbaru,
    )
    _tag_pbr(z5_t_parts[0], silver_trim=True, roughness=0.58)
    for idx_d, (zv_d, xv_d) in enumerate((
        (0.62 * core.TOP + 0.38 * core.WAIST, -0.046),
        (0.62 * core.TOP + 0.38 * core.WAIST, 0.046),
        (0.46 * core.TOP + 0.54 * core.WAIST, 0.0),
    )):
        disc_s = _tag_pbr(_centerline_disc(f"zeij_{sex}_silbaru_disc_{idx_d}", zv_d, 0.024, p_silbaru, z5_hosts, x_off=xv_d),
                          metallic=0.95, roughness=0.20, silver_trim=True)
        z5_t_parts.append(disc_s)
    e_z5_t = _zeij_compile(f"zeij_{sex}_smith_coat", "Crimson-Oxide Cupellation Coat w/ Stamped Silbaru Bullion Discs", "torso", z5_t_parts)

    e_z5_g = _zeij_compile(f"zeij_{sex}_smith_gauntlets", "Bronze-Splinted Obsidian-Knapping Foundry Gauntlets", "gloves",
                           plate_forge.forged_plate_gauntlets(f"zeij_{sex}_smith_gauntlets", p_bronze, p_copper, finger_paint=p_mat_lth, couter=False))

    e_z5_l = _zeij_compile(f"zeij_{sex}_smith_trousers", "Ash-Grey Fulled Cave-Wool Smith Trousers", "legs",
                           _zeij_trousers(f"zeij_{sex}_smith_trousers", P("zeij_basalt_dark", 0.06, fabric="cloth.wool.fulled")), legged=True)

    e_z5_f = _zeij_compile(f"zeij_{sex}_smith_boots", "Cast-Bronze Toed Cupellator Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_smith_boots", p_bronze, p_mat_lth, cuff_paint=p_silbaru))

    z5_pad, z5_pm = _dorsal_pad(f"zeij_{sex}_smith_ingots", p_mat_lth, host_torso=z5_hosts)
    z5_cruc, _ = _dorsal_box(f"zeij_{sex}_ingot_frame", z5_pm, 0.0, 0.0, 0.21, 0.24, 0.095, p_brz_cast)
    z5_ing1, _ = _dorsal_box(f"zeij_{sex}_silbaru_ingot", z5_pm, 0.05, -0.04, 0.06, 0.14, 0.125, p_silbaru)
    z5_ing2, _ = _dorsal_box(f"zeij_{sex}_copper_ingot", z5_pm, 0.05, 0.04, 0.06, 0.14, 0.125, p_copper)
    _tag_pbr(z5_ing1, metallic=0.95, roughness=0.22)
    e_z5_b = _zeij_compile(f"zeij_{sex}_smith_ingots", "Dorsal Silbaru Silver & Copper Ingot Crucible Frame", "back",
                           _lock_dorsal([*z5_pad, z5_cruc, z5_ing1, z5_ing2]))

    _add_tier("zeij_silbaru_smith", "dhelv_galleries", e_z5_h, e_z5_t, e_z5_g, e_z5_l, e_z5_f, e_z5_b,
              {"R": "msh_zeijani_obsidian_kopesh"})

    # -------------------------------------------------------------------------------------------------------
    # Z6: `zeij_stone_door_guard` (0.10, region: "dhelv_galleries" — spherical bronze/basalt nasal helm + cuneiform_scale cuirass)
    # -------------------------------------------------------------------------------------------------------
    p_z6_helm = P("zeij_bronze", 0.03, [
        B("bottom", 0.0, 0.22, "cuneiform_tuff", "zeij_oxide_red", "zeij_bronze", 0.16),
    ], fabric="metal.bronze")
    z6_helm_pts = plate_forge.forged_galea(
        f"zeij_{sex}_guard_helm", p_z6_helm, p_copper, crest_paint=None,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    # Add stepped-arch cast-bronze nasal bar (seated onto brow_rib, nose-safe +20mm clear of face!)
    z6_nasal_top = _nearest_pt(z6_helm_pts[1].P.reshape(-1, 3), a_h + (b_h - a_h) * 0.65 + fwd_h * 0.16)
    c_nose_z6 = a_h + (b_h - a_h) * 0.36
    t_nz6 = first_hit(c_nose_z6 + fwd_h * 0.28, -fwd_h, maxd=0.28, bvh=core.BVH)
    r_nz6 = (0.28 - float(t_nz6)) if t_nz6 is not None else 0.112
    z6_nasal_bot = c_nose_z6 + fwd_h * (max(float(r_nz6), 0.095) + 0.021)
    z6_helm_pts.append(tube(f"zeij_{sex}_guard_nasal", [z6_nasal_top, 0.5 * (z6_nasal_top + z6_nasal_bot) + fwd_h * 0.004, z6_nasal_bot],
                            0.0085, p_bronze, n=8, rigid_joint="Head"))
    _tag_pbr(z6_helm_pts, relief="cuneiform_scale")
    e_z6_h = _zeij_compile(f"zeij_{sex}_guard_helm", "Spherical Cast-Bronze & Basalt Stepped-Arch Nasal Helm", "head",
                           z6_helm_pts, covers_hair=True)

    p_z6_cuir = P("zeij_bronze", 0.03, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_oxide_red", "zeij_bronze", 0.15),
    ], fabric="armor.lamellar.bronze")
    p_z6_slv = P("zeij_alecap_purple", 0.05, fabric="cloth.wool")
    z6_cuir, z6_ov_fn = plate_forge.forged_cuirass(f"zeij_{sex}_guard_cuirass", p_z6_cuir, trim_paint=p_copper, style="lamellar", plackart=True)
    z6_slvs = _zeij_sleeves(f"zeij_{sex}_guard_cuirass", p_z6_slv)
    _pre_expand_trunk_for_sleeves(z6_cuir, z6_slvs)
    _tag_pbr(z6_cuir, relief="cuneiform_scale", metallic=0.88, roughness=0.32)
    z6_ov = z6_ov_fn(z6_cuir)
    z6_gor = plate_forge.forged_gorget(f"zeij_{sex}_guard_gorget", p_bronze, p_copper, [z6_cuir])
    z6_paul = plate_forge.forged_pauldrons(f"zeij_{sex}_guard_pauld", p_bronze, trim_paint=p_copper, lames=3, haute_piece=False)
    z6_boss = _tag_pbr(_centerline_disc(f"zeij_{sex}_guard_spiral_boss", 0.58 * core.TOP + 0.42 * core.WAIST, 0.030, p_silbaru, [z6_cuir]),
                       metallic=0.94, roughness=0.22)
    e_z6_t = _zeij_compile(f"zeij_{sex}_guard_cuirass", "Tin-Bronze & Red-Basalt Cuneiform-Scale Cuirass", "torso",
                           [z6_cuir, *z6_slvs, *z6_ov, *z6_gor, *z6_paul, z6_boss])

    e_z6_g = _zeij_compile(f"zeij_{sex}_guard_vambraces", "Fluted Tin-Bronze Gate-Guard Vambraces", "gloves",
                           plate_forge.forged_vambraces(f"zeij_{sex}_guard_vambraces", p_bronze, trim_paint=p_copper, couter=True))

    p_z6_kilt = P("zeij_oxide_red", 0.04, [
        B("bottom", 0.0, 0.22, "cuneiform_tuff", "zeij_bronze", "zeij_oxide_red", 0.16),
    ], fabric="organic.fungus.leather")
    z6_leg_pts = plate_forge.forged_pteruges_skirt(f"zeij_{sex}_guard_pteruges", p_z6_kilt, p_z6_slv, metal_trim_paint=p_bronze, with_tassets=False)
    _tag_pbr(z6_leg_pts[-1], pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.58)
    e_z6_l = _zeij_compile(f"zeij_{sex}_guard_pteruges", "Stepped-Labyrinth Mat-Leather Guard Pteruges", "legs", z6_leg_pts, legged=True)

    e_z6_f = _zeij_compile(f"zeij_{sex}_guard_greaves", "Tin-Bronze Rolling-Stone Gate Greaves", "feet",
                           plate_forge.forged_greaves_and_sabatons(f"zeij_{sex}_guard_greaves", p_bronze, trim_paint=p_copper, boot_leather_paint=p_mat_lth))

    p_z6_cape = P("zeij_oxide_violet", 0.05, [
        B("bottom", 0.0, 0.18, "cuneiform_tuff", "zeij_bronze", "zeij_oxide_red", 0.16),
    ], fabric="cloth.wool.fulled")
    z6_cp = _tag_pbr(cape(f"zeij_{sex}_guard_cloak_c", core.KNEE - 0.05, p_z6_cape, span=0.48, ease=0.032, flare=0.08, back_push=0.022),
                     pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.42)
    e_z6_b = _zeij_compile(f"zeij_{sex}_guard_cloak", "Heavy Raufarhólshellir Cave-Wool Guard Cloak", "back", [z6_cp])

    _add_tier("zeij_stone_door_guard", "dhelv_galleries", e_z6_h, e_z6_t, e_z6_g, e_z6_l, e_z6_f, e_z6_b,
              {"R": "msh_zeijani_tube_boar_spear", "L": "msh_zeijani_labyrinth_shield"})

    # -------------------------------------------------------------------------------------------------------
    # Z7: `zeij_tube_scout` (0.08, region: "kipuka_tubes" — smoked-obsidian slit-goggles + dorsal CO2-canary cage & glow-lamp rig!)
    # -------------------------------------------------------------------------------------------------------
    p_z7_hood = P("zeij_basalt_dark", 0.05, fabric="rock.basalt.flowbanded")
    z7_dome = _spherical_skull_dome(f"zeij_{sex}_scout_visor_d", p_z7_hood, bulge=0.015)
    z7_gogs = _obsidian_slit_goggles(f"zeij_{sex}_scout_visor", p_copper, p_obsidian, f_level=0.66)
    e_z7_h = _zeij_compile(f"zeij_{sex}_scout_visor", "Lava-Tube Hood & Smoked-Obsidian Daylight Slit-Goggles", "head",
                           [z7_dome, *z7_gogs], covers_hair=True)

    p_z7_jerk = P("zeij_mat_olive", 0.05, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_copper", "zeij_basalt_dark", 0.16),
    ], fabric="rock.basalt.flowbanded")
    z7_t_parts, z7_hosts = _coat_kit(
        f"zeij_{sex}_scout_jerkin", p_z7_jerk, p_mat_lth, p_z7_jerk, p_copper,
        z_bot=core.WAIST - 0.055, sash_paint=p_mat_lth, buckle_paint=p_bronze,
    )
    _tag_pbr(z7_t_parts[0], relief="quilted_kazaghand")
    e_z7_t = _zeij_compile(f"zeij_{sex}_scout_jerkin", "Quilted Mat-Fungus & Flow-Banded Basalt Scout Jerkin", "torso", z7_t_parts)

    e_z7_g = _zeij_compile(f"zeij_{sex}_scout_gloves", "Basalt-Grip Lava-Tube Climbing Gloves", "gloves",
                           _zeij_sealed_gloves(f"zeij_{sex}_scout_gloves", p_copper, p_mat_lth))

    e_z7_l = _zeij_compile(f"zeij_{sex}_scout_breeches", "Reinforced Knee-Patch Lava-Tube Breeches", "legs",
                           _zeij_trousers(f"zeij_{sex}_scout_breeches", P("zeij_basalt_dark", 0.05, fabric="organic.fungus.leather")), legged=True)

    e_z7_f = _zeij_compile(f"zeij_{sex}_scout_boots", "Piton-Strapped Lava-Tube Climbing Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_scout_boots", p_obsidian, p_mat_olv, cuff_paint=p_copper))

    z7_pad, z7_pm = _dorsal_pad(f"zeij_{sex}_scout_canary", p_mat_lth, host_torso=z7_hosts)
    z7_cage, _ = _dorsal_cylinder(f"zeij_{sex}_canary_cage", z7_pm, 0.03, -0.052, 0.058, 0.20, p_bronze, n=10)
    _tag_pbr(z7_cage, pattern="zeijani/jali", pat_albedo_mix=0.50, metallic=0.90, roughness=0.28)
    z7_bird, _ = _mount_blob_on_pad(f"zeij_{sex}_canary_finch", z7_pm, 0.04, -0.052, (0.062, 0.130, 0.062),
                                    P("zeij_canary_yellow", 0.03, fabric="cloth.wool"), sink=0.0035)
    z7_lamp, _ = _dorsal_cylinder(f"zeij_{sex}_scout_glowlamp", z7_pm, 0.01, 0.056, 0.045, 0.17, p_glow_em, n=10)
    _tag_pbr(z7_lamp, emissive="#72F0C0", emissive_energy=2.2, roughness=0.20)
    e_z7_b = _zeij_compile(f"zeij_{sex}_scout_canary", "Dorsal Pierced-Bronze CO2-Canary Cage & Glow-Lamp Rig", "back",
                           _lock_dorsal([*z7_pad, z7_cage, z7_bird, z7_lamp]))

    _add_tier("zeij_tube_scout", "kipuka_tubes", e_z7_h, e_z7_t, e_z7_g, e_z7_l, e_z7_f, e_z7_b,
              {"R": "msh_zeijani_tube_boar_spear", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z8: `zeij_kipuka_archer` (0.08, region: "kipuka_tubes" — covers_face=True nocturnal veil + angel-trumpet poison vial bandolier)
    # -------------------------------------------------------------------------------------------------------
    p_z8_camo = P("zeij_kipuka_moss", 0.06, [
        B("bottom", 0.0, 0.24, "cuneiform_tuff", "zeij_basalt_dark", "zeij_kipuka_moss", 0.16),
    ], fabric="cloth.wool.fulled")
    z8_dome = _spherical_skull_dome(f"zeij_{sex}_archer_hood_d", p_z8_camo, bulge=0.018)
    z8_veil = _nose_safe_veil(f"zeij_{sex}_archer_veil", P("zeij_basalt_dark", 0.04, fabric="cloth.linen.sea"))
    e_z8_h = _zeij_compile(f"zeij_{sex}_archer_hood", "Kipuka Lichen-Moss Cowl & Nocturnal Breath-Veil", "head",
                           [z8_dome, z8_veil], covers_hair=True, covers_face=True)

    p_z8_lam = P("zeij_mat_olive", 0.05, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_bronze", "zeij_kipuka_moss", 0.15),
    ], fabric="bone.horn")
    z8_t_parts, z8_hosts = _coat_kit(
        f"zeij_{sex}_archer_lamellar", p_z8_lam, p_z8_camo, p_z8_camo, p_mat_lth,
        z_bot=core.WAIST - 0.054, sash_paint=p_mat_lth, buckle_paint=p_bronze,
    )
    _tag_pbr(z8_t_parts[0], relief="cuneiform_scale", pattern="zeijani/textile-b", pat_albedo_mix=0.35)
    # Angel-trumpet white & spider-lily crimson poison vials along chest bandolier
    p_vial_w = P("zeij_angel_white", 0.02, fabric="stone.tuff.polished")
    p_vial_r = P("zeij_oxide_red", 0.02, fabric="stone.tuff.polished")
    for k_v, (zv_v, xv_v, pv_use) in enumerate((
        (0.66 * core.TOP + 0.34 * core.WAIST, -0.045, p_vial_w),
        (0.55 * core.TOP + 0.45 * core.WAIST, 0.0, p_vial_r),
        (0.44 * core.TOP + 0.56 * core.WAIST, 0.045, p_vial_w),
    )):
        z8_t_parts.append(_centerline_disc(f"zeij_{sex}_poison_vial_{k_v}", zv_v, 0.017, pv_use, z8_hosts, x_off=xv_v, thick=0.016))
    e_z8_t = _zeij_compile(f"zeij_{sex}_archer_lamellar", "Mat-Leather & Horn Lamellar w/ Angel-Trumpet Poison Bandolier", "torso", z8_t_parts)

    e_z8_g = _zeij_compile(f"zeij_{sex}_archer_bracers", "Cast-Bronze & Horn Kipuka Bow-Bracers", "gloves",
                           plate_forge.forged_vambraces(f"zeij_{sex}_archer_bracers", p_bronze, trim_paint=p_mat_olv, couter=False))

    e_z8_l = _zeij_compile(f"zeij_{sex}_archer_leggings", "Kipuka Moss-Camouflage Stalker Leggings", "legs",
                           _zeij_trousers(f"zeij_{sex}_archer_leggings", p_z8_camo, bag=0.004), legged=True)

    e_z8_f = _zeij_compile(f"zeij_{sex}_archer_moccasins", "Silent Soft-Soled Kipuka Moccasin Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_archer_moccasins", p_mat_olv, p_z8_camo, cuff_paint=p_mat_lth, top=0.30))

    z8_pad, z8_pm = _dorsal_pad(f"zeij_{sex}_archer_quiver", p_mat_olv, size=(0.17, 0.040, 0.22), host_torso=z8_hosts)
    z8_quiv, _ = _dorsal_cylinder(f"zeij_{sex}_poison_quiver", z8_pm, 0.01, 0.02, 0.052, 0.26, p_mat_lth, n=14)
    z8_fletch, _ = _dorsal_cylinder(f"zeij_{sex}_quiver_fletch", z8_pm, 0.125, 0.02, 0.042, 0.06, p_vial_w, n=12)
    e_z8_b = _zeij_compile(f"zeij_{sex}_archer_quiver", "Carved-Horn & Reed Angel-Trumpet Poison Quiver", "back",
                           _lock_dorsal([*z8_pad, z8_quiv, z8_fletch]))

    _add_tier("zeij_kipuka_archer", "kipuka_tubes", e_z8_h, e_z8_t, e_z8_g, e_z8_l, e_z8_f, e_z8_b,
              {"L": "msh_zeijani_kipuka_poison_bow"})

    # -------------------------------------------------------------------------------------------------------
    # Z9: `zeij_zeydanin_broker` (0.07, region: "zeydanin_quarter" — rose-tuff turban + daylight-veil covers_face=True + bullion coffer)
    # -------------------------------------------------------------------------------------------------------
    p_z9_turb = P("zeij_tuff_rose", 0.03, [
        B("bottom", 0.0, 0.34, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_slate", 0.16),
    ], fabric="cloth.silk.slub")
    z9_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_broker_turban_d", p_z9_turb, bulge=0.030), pattern="zeijani/textile-b", pat_albedo_mix=0.45, silver_trim=True)
    z9_veil = _nose_safe_veil(f"zeij_{sex}_broker_veil", P("zeij_oxide_slate", 0.03, fabric="cloth.silk.slub"))
    z9_specs = _obsidian_slit_goggles(f"zeij_{sex}_broker_specs", p_silbaru, p_obsidian, f_level=0.65)
    e_z9_h = _zeij_compile(f"zeij_{sex}_broker_turban", "Rose-Tuff Cappadocian Turban, Smoked Spectacles & Daylight Veil", "head",
                           [z9_dome, z9_veil, *z9_specs], covers_hair=True, covers_face=True)

    p_z9_caft = P("zeij_oxide_red", 0.03, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_violet", 0.15),
        B("top", 0.0, 0.10, "solid", "zeij_silbaru"),
    ], fabric="cloth.silk.slub")
    z9_t_parts, z9_hosts = _coat_kit(
        f"zeij_{sex}_broker_caftan", p_z9_caft, p_silbaru, p_z9_caft, p_z9_turb,
        z_bot=core.KNEE - 0.042, flare=0.068, shawl_paint=p_z9_turb, sash_paint=p_silbaru, buckle_paint=p_silbaru,
    )
    _tag_pbr(z9_t_parts[0], pattern="zeijani/textile-b", pat_albedo_mix=0.62, silver_trim=True)
    e_z9_t = _zeij_compile(f"zeij_{sex}_broker_caftan", "Zey'danin Cuneiform-Bordered Crimson Caftan & Silbaru Chain", "torso", z9_t_parts)

    p_z9_cuff = P("zeij_tuff_rose", 0.03, [B("top", 0.0, 0.25, "solid", "zeij_silbaru")], fabric="cloth.silk.slub")
    e_z9_g = _zeij_compile(f"zeij_{sex}_broker_cuffs", "Silbaru Silver Seal-Ring Broker Cuffs", "gloves",
                           _tag_pbr(_zeij_cuff_wraps(f"zeij_{sex}_broker_cuffs", p_z9_cuff), silver_trim=True))

    p_z9_shlw = P("zeij_tuff_rose", 0.04, fabric="cloth.silk.slub")
    e_z9_l = _zeij_compile(f"zeij_{sex}_broker_shalwar", "Wide Pleated Rose-Tuff & Violet Broker Shalwar", "legs",
                           _tag_pbr(_zeij_trousers(f"zeij_{sex}_broker_shalwar", p_z9_shlw, bag=0.018), relief="pleated_hakama"), legged=True)

    e_z9_f = _zeij_compile(f"zeij_{sex}_broker_boots", "Polished Crimson Mat-Leather Factor Boots", "feet",
                           _zeij_boots(f"zeij_{sex}_broker_boots", p_bronze, P("zeij_oxide_red", 0.04, fabric="leather.polished"), cuff_paint=p_silbaru))

    z9_pad, z9_pm = _dorsal_pad(f"zeij_{sex}_broker_strongbox", p_mat_lth, host_torso=z9_hosts)
    z9_cof, _ = _dorsal_box(f"zeij_{sex}_bullion_coffer", z9_pm, 0.01, 0.0, 0.22, 0.25, 0.11, P("zeij_tuff_cream", 0.03, fabric="stone.tuff.polished"))
    _tag_pbr(z9_cof, pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.55)
    z9_hasp, _ = _dorsal_box(f"zeij_{sex}_coffer_lock", z9_pm, 0.01, 0.0, 0.06, 0.26, 0.122, p_bronze)
    e_z9_b = _zeij_compile(f"zeij_{sex}_broker_strongbox", "Locked Bronze-and-Tuff Silbaru Bullion Coffer", "back",
                           _lock_dorsal([*z9_pad, z9_cof, z9_hasp]))

    _add_tier("zeij_zeydanin_broker", "zeydanin_quarter", e_z9_h, e_z9_t, e_z9_g, e_z9_l, e_z9_f, e_z9_b,
              {"R": "msh_zeijani_kiva_basalt_staff"})

    # -------------------------------------------------------------------------------------------------------
    # Z10: `zeij_kiva_thurifer` (0.05, region: "dhelv_kiva" — 3-tier stepped arch-mitre + Ranj-filter veil + kiva-mural)
    # -------------------------------------------------------------------------------------------------------
    p_z10_mitre = P("zeij_tuff_cream", 0.04, [
        B("bottom", 0.0, 0.30, "tablita_cloud", "zeij_bronze", "zeij_tuff_cream", 0.18),
    ], fabric="stone.tuff.polished")
    z10_dome = _spherical_skull_dome(f"zeij_{sex}_thurifer_mitre_d", p_z10_mitre, bulge=0.012)
    z10_arch = _tag_pbr(_stepped_terrace_crest_board(f"zeij_{sex}_thurifer_arch", z10_dome, p_bronze, steps=3, half_width=0.115, height=0.105),
                        pattern="zeijani/kiva-mural", pat_albedo_mix=0.45, metallic=0.72, roughness=0.34)
    z10_veil = _nose_safe_veil(f"zeij_{sex}_thurifer_veil", P("zeij_tuff_cream", 0.03, fabric="cloth.linen.sea"))
    e_z10_h = _zeij_compile(f"zeij_{sex}_thurifer_mitre", "3-Tier Cream-Tuff & Bronze Stepped Arch-Mitre w/ Ranj Veil", "head",
                            [z10_dome, z10_arch, z10_veil], covers_hair=True, covers_face=True)

    p_z10_dalm = P("zeij_ranj_amber", 0.04, [
        B("bottom", 0.0, 0.18, "tablita_cloud", "zeij_tuff_cream", "zeij_alecap_purple", 0.16),
    ], fabric="cloth.wool")
    p_z10_stole = P("zeij_alecap_purple", 0.03, [
        B("bottom", 0.0, 0.24, "cuneiform_tuff", "zeij_bronze", "zeij_alecap_purple", 0.16),
    ], fabric="cloth.silk.slub")
    z10_t_parts, z10_hosts = _coat_kit(
        f"zeij_{sex}_thurifer_dalmatic", p_z10_dalm, p_bronze, p_z10_dalm, p_z10_stole,
        z_bot=core.KNEE - 0.036, flare=0.062, shawl_paint=p_z10_stole, sash_paint=p_z10_stole, buckle_paint=p_bronze,
    )
    _tag_pbr(z10_t_parts[0], pattern="zeijani/kiva-mural", pat_albedo_mix=0.64)
    _tag_pbr(z10_t_parts[4], pattern="zeijani/kiva-mural-b", pat_albedo_mix=0.58)
    e_z10_t = _zeij_compile(f"zeij_{sex}_thurifer_dalmatic", "Kiva-Mural Liturgical Dalmatic & Stepped-Terrace Stole", "torso", z10_t_parts)

    e_z10_g = _zeij_compile(f"zeij_{sex}_thurifer_cuffs", "Cast-Bronze Kiva Bell-Cuffs", "gloves",
                            _zeij_cuff_wraps(f"zeij_{sex}_thurifer_cuffs", p_bronze))

    p_z10_alb = P("zeij_tuff_cream", 0.04, fabric="cloth.linen.sea")
    z10_l_pts = _tag_pbr(_zeij_trousers(f"zeij_{sex}_thurifer_alb", p_z10_alb, bag=0.015), pattern="zeijani/kiva-mural-c", pat_albedo_mix=0.46)
    e_z10_l = _zeij_compile(f"zeij_{sex}_thurifer_alb", "Cream Cave-Linen Kiva Liturgical Alb", "legs", z10_l_pts, legged=True)

    e_z10_f = _zeij_compile(f"zeij_{sex}_thurifer_sandals", "Bronze-Strapped Sunken-Kiva Liturgical Sandals", "feet",
                            _zeij_sandals(f"zeij_{sex}_thurifer_sandals", p_kipuka_w, p_bronze, strap2=p_z10_stole))

    z10_pad, z10_pm = _dorsal_pad(f"zeij_{sex}_thurifer_censerpack", p_mat_lth, host_torso=z10_hosts)
    z10_rel, _ = _dorsal_box(f"zeij_{sex}_ranj_reliquary", z10_pm, 0.01, 0.0, 0.20, 0.25, 0.10, p_bronze)
    _tag_pbr(z10_rel, pattern="zeijani/jali", pat_albedo_mix=0.48, metallic=0.90, roughness=0.28)
    e_z10_b = _zeij_compile(f"zeij_{sex}_thurifer_censerpack", "Dorsal Pierced-Bronze Ranj-Resin Reliquary", "back",
                            _lock_dorsal([*z10_pad, z10_rel]))

    _add_tier("zeij_kiva_thurifer", "dhelv_kiva", e_z10_h, e_z10_t, e_z10_g, e_z10_l, e_z10_f, e_z10_b,
              {"R": "msh_zeijani_ranj_thurible", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z11: `zeij_tablita_priest` (0.04, region: "dhelv_kiva" — stepped wooden tablita crown depicting
    #      ONLY invented Zeijani spirits: Hidden Ones, Lamp Mother, Serpent + tablita-spirit-painted + frieze-spirits)
    # -------------------------------------------------------------------------------------------------------
    p_z11_tab = P("zeij_tuff_cream", 0.04, [
        B("bottom", 0.0, 0.30, "tablita_cloud", "zeij_oxide_red", "zeij_tuff_cream", 0.18),
    ], fabric="leather.cuir_bouilli")
    z11_dome = _spherical_skull_dome(f"zeij_{sex}_tablita_base", p_z11_tab, bulge=0.010)
    z11_board = _tag_pbr(
        _stepped_terrace_crest_board(f"zeij_{sex}_tablita_board", z11_dome, p_z11_tab, steps=4, half_width=0.148, height=0.142),
        pattern="zeijani/tablita-spirit-painted", pat_albedo_mix=0.78, roughness=0.68,
    )
    z11_mask = _tag_pbr(_nose_safe_veil(f"zeij_{sex}_tablita_mask", p_bronze, f_top=0.56, f_bot=-0.05),
                        pattern="zeijani/tablita-spirit-painted", pat_albedo_mix=0.55, metallic=0.65, roughness=0.34)
    e_z11_h = _zeij_compile(f"zeij_{sex}_tablita_crown", "Stepped Kipuka-Wood Tablita Spirit-Crown (Lamp Mother & Serpent)", "head",
                            [z11_dome, z11_board, z11_mask], covers_hair=True, covers_face=True)

    p_z11_mnt = P("zeij_oxide_violet", 0.04, [
        B("bottom", 0.0, 0.18, "tablita_cloud", "zeij_glow_cyan", "zeij_oxide_red", 0.16),
    ], fabric="cloth.linen.sea")
    p_z11_col = P("zeij_silbaru", 0.02, fabric="metal.bronze")
    z11_t_parts, _ = _coat_kit(
        f"zeij_{sex}_tablita_mantle", p_z11_mnt, p_z11_col, p_z11_mnt, p_copper,
        z_bot=core.KNEE + 0.02, flare=0.060, shawl_paint=p_z11_mnt, buckle_paint=p_silbaru,
    )
    _tag_pbr(z11_t_parts[0], pattern="zeijani/frieze-spirits", pat_albedo_mix=0.68)
    _tag_pbr(z11_t_parts[4], pattern="zeijani/frieze-spirits-b", pat_albedo_mix=0.64)
    e_z11_t = _zeij_compile(f"zeij_{sex}_tablita_mantle", "Ceremonial Frieze-Spirits Poncho & Silbaru Collar", "torso", z11_t_parts)

    p_z11_arm = P("zeij_copper", 0.03, fabric="metal.copper.mantra")
    z11_g_pts = _tag_pbr(_zeij_cuff_wraps(f"zeij_{sex}_tablita_armlets", p_z11_arm), pattern="zeijani/frieze-spirits-c", pat_albedo_mix=0.52)
    e_z11_g = _zeij_compile(f"zeij_{sex}_tablita_armlets", "Painted Gourd & Cast-Copper Spirit Armlets", "gloves", z11_g_pts)

    p_z11_kilt = P("zeij_tuff_cream", 0.04, [
        B("bottom", 0.0, 0.24, "tablita_cloud", "zeij_oxide_red", "zeij_alecap_purple", 0.18),
    ], fabric="cloth.linen.sea")
    z11_l_pts = plate_forge.forged_pteruges_skirt(f"zeij_{sex}_tablita_kilt", p_z11_kilt, P("zeij_oxide_violet", 0.04, fabric="cloth.linen.sea"), metal_trim_paint=p_copper)
    _tag_pbr(z11_l_pts[-1], pattern="zeijani/frieze-spirits-c", pat_albedo_mix=0.58)
    e_z11_l = _zeij_compile(f"zeij_{sex}_tablita_kilt", "Tasseled Cloud-Terrace Mural Ceremonial Kilt", "legs", z11_l_pts, legged=True)

    e_z11_f = _zeij_compile(f"zeij_{sex}_tablita_buskins", "Painted Cream-Tuff Buckskin Ceremonial Buskins", "feet",
                            _zeij_boots(f"zeij_{sex}_tablita_buskins", p_copper, P("zeij_tuff_cream", 0.04, fabric="leather.buckskin"), cuff_paint=p_z11_mnt))

    z11_cp = _tag_pbr(cape(f"zeij_{sex}_tablita_cape_c", core.KNEE - 0.04, p_z11_mnt, span=0.50, ease=0.032, flare=0.085, back_push=0.022),
                      pattern="zeijani/frieze-spirits", pat_albedo_mix=0.68)
    e_z11_b = _zeij_compile(f"zeij_{sex}_tablita_cape", "Embroidered Spirit-Frieze Ceremonial Kiva Cape", "back", [z11_cp])

    _add_tier("zeij_tablita_priest", "dhelv_kiva", e_z11_h, e_z11_t, e_z11_g, e_z11_l, e_z11_f, e_z11_b,
              {"R": "msh_zeijani_kiva_basalt_staff", "L": "msh_zeijani_ranj_thurible"})

    # -------------------------------------------------------------------------------------------------------
    # Z12: `zeij_vug_oracle` (0.03, region: "dhelv_kiva" — thunderegg geode & bismuth-vug crown + Ṣilbaru gorget + glazed-frieze)
    # -------------------------------------------------------------------------------------------------------
    p_z12_base = P("zeij_oxide_slate", 0.03, [
        B("bottom", 0.0, 0.32, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_slate", 0.16),
    ], fabric="stone.tuff.polished")
    z12_dome = _tag_pbr(_spherical_skull_dome(f"zeij_{sex}_vug_crown_d", p_z12_base, bulge=0.012), silver_trim=True)
    z12_brow = _tag_pbr(crown_band(f"zeij_{sex}_vug_brow", p_silbaru, 0.63, 0.76, ease=0.021, flare=0.010, rows=4, n=40),
                        metallic=0.94, roughness=0.22)
    z12_crystals: List[Part] = []
    for k_c, az_c in enumerate((-0.55, -0.28, 0.0, 0.28, 0.55)):
        d_c = fwd_h * math.cos(az_c) + rgt_h * math.sin(az_c)
        p_c = _nearest_pt(z12_brow.P[-1], a_h + (b_h - a_h) * 0.74 + d_c * 0.12)
        p_use = p_glow_em if (k_c % 2 == 1) else p_vug_em
        em_hex = "#72F0C0" if (k_c % 2 == 1) else "#8E5CE6"
        cr = rosette(f"zeij_{sex}_vug_geode_{k_c}", p_c + d_c * 0.005 + up_h * 0.012, d_c, up_h,
                     radius=0.022 if k_c == 2 else 0.017, paint=p_use, n=6, thick=0.014, rigid_joint="Head")
        _tag_pbr(cr, emissive=em_hex, emissive_energy=2.2, roughness=0.16, metallic=0.20)
        z12_crystals.append(cr)
    e_z12_h = _zeij_compile(f"zeij_{sex}_vug_crown", "Stār-eggim Thunderegg Geode & Glowing Bismuth-Vug Crown", "head",
                            [z12_dome, z12_brow, *z12_crystals], covers_hair=True)

    p_z12_robe = P("zeij_oxide_slate", 0.03, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_slate", 0.15),
    ], fabric="cloth.silk.slub")
    z12_t_parts, z12_hosts = _coat_kit(
        f"zeij_{sex}_vug_vestment", p_z12_robe, p_silbaru, p_z12_robe, p_silbaru,
        z_bot=core.KNEE - 0.044, flare=0.066, buckle_paint=p_silbaru,
    )
    _tag_pbr(z12_t_parts[0], pattern="zeijani/glazed-frieze", pat_albedo_mix=0.64, silver_trim=True)
    z12_gor = plate_forge.forged_gorget(f"zeij_{sex}_vug_gorget", p_silbaru, p_bronze, z12_hosts, width=0.120, drop=0.094)
    _tag_pbr(z12_gor, metallic=0.95, roughness=0.20, relief="cuneiform_scale")
    z12_gem = _tag_pbr(_centerline_disc(f"zeij_{sex}_vug_chest_gem", 0.66 * core.TOP + 0.34 * core.WAIST, 0.022, p_glow_em, [*z12_hosts, *z12_gor]),
                       emissive="#72F0C0", emissive_energy=2.2, roughness=0.16)
    z12_t_parts.extend([*z12_gor, z12_gem])
    e_z12_t = _zeij_compile(f"zeij_{sex}_vug_vestment", "Silbaru Cuneiform Scripture-Gorget & Glazed-Frieze Cantor Robe", "torso", z12_t_parts)

    e_z12_g = _zeij_compile(f"zeij_{sex}_vug_gauntlets", "Silbaru Silver Cuneiform-Stylus Cantor Gauntlets", "gloves",
                            _zeij_sealed_gloves(f"zeij_{sex}_vug_gauntlets", p_silbaru, p_z12_robe))

    z12_l_pts = _tag_pbr(_zeij_trousers(f"zeij_{sex}_vug_skirt", p_z12_robe, bag=0.018), pattern="zeijani/sky-dome", pat_albedo_mix=0.52)
    e_z12_l = _zeij_compile(f"zeij_{sex}_vug_skirt", "Twilight Sky-Dome & Cuneiform Cantor Undertunic", "legs", z12_l_pts, legged=True)

    e_z12_f = _zeij_compile(f"zeij_{sex}_vug_boots", "Silbaru-Trimmed Obsidian-Slate Cantor Boots", "feet",
                            _zeij_boots(f"zeij_{sex}_vug_boots", p_silbaru, p_obsidian, cuff_paint=p_silbaru))

    z12_pad, z12_pm = _dorsal_pad(f"zeij_{sex}_vug_shrine", p_mat_lth, host_torso=z12_hosts)
    z12_shr, z12_sc = _dorsal_box(f"zeij_{sex}_stone_egg_shrine", z12_pm, 0.02, 0.0, 0.19, 0.25, 0.10, p_silbaru)
    _tag_pbr(z12_shr, metallic=0.92, roughness=0.24, relief="cuneiform_scale")
    z12_egg = rosette(f"zeij_{sex}_shrine_vug_core", z12_sc + np.array([0.0, 0.052, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.056, paint=p_vug_em, n=12, thick=0.022, rigid_joint="Spine2")
    _tag_pbr(z12_egg, emissive="#72F0C0", emissive_energy=2.2, roughness=0.16)
    e_z12_b = _zeij_compile(f"zeij_{sex}_vug_shrine", "Dorsal Miniature Stār-eggim Glowing Bismuth-Vug Shrine", "back",
                            _lock_dorsal([*z12_pad, z12_shr, z12_egg]))

    _add_tier("zeij_vug_oracle", "dhelv_kiva", e_z12_h, e_z12_t, e_z12_g, e_z12_l, e_z12_f, e_z12_b,
              {"R": "msh_zeijani_kiva_basalt_staff", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z13: `zeij_ossuary_binder` (0.03, region: "dhelv_kiva" — alabaster-tuff mask covers_face=True + frieze-skeletons + dorsal urn)
    # -------------------------------------------------------------------------------------------------------
    p_z13_cowl = P("zeij_basalt_dark", 0.05, fabric="cloth.wool.fulled")
    p_z13_mask = P("zeij_tuff_cream", 0.03, fabric="stone.tuff.polished")
    z13_dome = _spherical_skull_dome(f"zeij_{sex}_ossuary_cowl_d", p_z13_cowl, bulge=0.015)
    z13_mask = _tag_pbr(_nose_safe_veil(f"zeij_{sex}_ossuary_mask", p_z13_mask, f_top=0.58, f_bot=-0.05), roughness=0.42)
    e_z13_h = _zeij_compile(f"zeij_{sex}_ossuary_cowl", "Catacomb Cowl & Carved Alabaster-Tuff Ancestor Half-Mask", "head",
                            [z13_dome, z13_mask], covers_hair=True, covers_face=True)

    p_z13_shrd = P("zeij_cave_linen", 0.05, [
        B("bottom", 0.0, 0.18, "cuneiform_tuff", "zeij_basalt_dark", "zeij_tuff_cream", 0.16),
    ], fabric="bone.ossuary")
    z13_t_parts, z13_hosts = _coat_kit(
        f"zeij_{sex}_ossuary_shroud", p_z13_shrd, p_mat_lth, p_z13_cowl, p_mat_lth,
        z_bot=core.KNEE - 0.040, flare=0.058, shawl_paint=p_mat_lth, sash_paint=p_z13_mask, buckle_paint=p_bronze,
    )
    _tag_pbr(z13_t_parts[0], pattern="zeijani/frieze-skeletons", pat_albedo_mix=0.66)
    e_z13_t = _zeij_compile(f"zeij_{sex}_ossuary_shroud", "Cross-Bound Mummy-Shroud & Frieze-Skeletons Catacomb Robe", "torso", z13_t_parts)

    e_z13_g = _zeij_compile(f"zeij_{sex}_ossuary_wraps", "Bleached Catacomb-Linen Mummy Forearm Wraps", "gloves",
                            _zeij_cuff_wraps(f"zeij_{sex}_ossuary_wraps", p_z13_mask, f0=0.35, f1=0.96))

    z13_l_pts = _tag_pbr(_zeij_trousers(f"zeij_{sex}_ossuary_robe", p_z13_cowl, bag=0.016), pattern="zeijani/frieze-skeletons", pat_albedo_mix=0.50)
    e_z13_l = _zeij_compile(f"zeij_{sex}_ossuary_robe", "Funerary Skeleton-Frieze Catacomb Skirt-Trousers", "legs", z13_l_pts, legged=True)

    e_z13_f = _zeij_compile(f"zeij_{sex}_ossuary_sandals", "Alabaster-Tuff & Linen Catacomb Sandals", "feet",
                            _zeij_sandals(f"zeij_{sex}_ossuary_sandals", p_z13_mask, p_mat_lth, strap2=p_bronze))

    z13_pad, z13_pm = _dorsal_pad(f"zeij_{sex}_ossuary_urn", p_mat_lth, host_torso=z13_hosts)
    z13_urn, _ = _dorsal_cylinder(f"zeij_{sex}_ancestor_urn", z13_pm, 0.0, 0.0, 0.092, 0.25, P("zeij_tuff_cream", 0.04, fabric="bone.ossuary"), n=16)
    _tag_pbr(z13_urn, pattern="zeijani/frieze-skeletons", pat_albedo_mix=0.45)
    z13_lid, _ = _dorsal_cylinder(f"zeij_{sex}_urn_seal", z13_pm, 0.122, 0.0, 0.068, 0.045, p_bronze, n=16)
    e_z13_b = _zeij_compile(f"zeij_{sex}_ossuary_urn", "Dorsal Sealed Volcanic-Tuff Ancestor Bone-Urn", "back",
                            _lock_dorsal([*z13_pad, z13_urn, z13_lid]))

    _add_tier("zeij_ossuary_binder", "dhelv_kiva", e_z13_h, e_z13_t, e_z13_g, e_z13_l, e_z13_f, e_z13_b,
              {"R": "msh_zeijani_ranj_thurible", "L": "msh_zeijani_glow_fungus_lantern"})

    # -------------------------------------------------------------------------------------------------------
    # Z14: `zeij_red_room_archon` (0.05, region: "dhelv_galleries" — covers_hair=False Lalibela silver/garnet crown + beetle/dragonfly dalmatic)
    # -------------------------------------------------------------------------------------------------------
    p_z14_crn = P("zeij_silbaru", 0.02, [
        B("bottom", 0.0, 0.35, "cuneiform_tuff", "zeij_oxide_red", "zeij_silbaru", 0.16),
    ], fabric="metal.bronze")
    z14_circ = _tag_pbr(crown_band(f"zeij_{sex}_archon_circlet", p_z14_crn, 0.63, 0.80, ease=0.019, flare=0.012, rows=6, n=42),
                        metallic=0.95, roughness=0.20, silver_trim=True)
    z14_turrets: List[Part] = [z14_circ]
    for k_t, az_t in enumerate((-0.48, 0.0, 0.48)):
        d_t = fwd_h * math.cos(az_t) + rgt_h * math.sin(az_t)
        p_t = _nearest_pt(z14_circ.P[3], a_h + (b_h - a_h) * 0.72 + d_t * 0.12)
        z14_turrets.append(_tag_pbr(
            rosette(f"zeij_{sex}_archon_garnet_{k_t}", p_t + d_t * 0.004, d_t, up_h,
                    radius=0.018 if k_t == 1 else 0.014, paint=P("zeij_oxide_red", 0.02, fabric="stone.obsidian"), n=8, thick=0.010, rigid_joint="Head"),
            roughness=0.16, metallic=0.18,
        ))
    e_z14_h = _zeij_compile(f"zeij_{sex}_archon_tiara", "Lalibela Stepped Silbaru Silver & Garnet Archon Crown", "head",
                            z14_turrets, covers_hair=False)

    p_z14_dalm = P("zeij_oxide_red", 0.03, [
        B("bottom", 0.0, 0.16, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_violet", 0.15),
    ], fabric="cloth.silk.slub")
    z14_t_parts, z14_hosts = _coat_kit(
        f"zeij_{sex}_archon_dalmatic", p_z14_dalm, p_silbaru, p_z14_dalm, p_silbaru,
        z_bot=core.KNEE - 0.044, flare=0.068, shawl_paint=p_silbaru, sash_paint=P("zeij_oxide_violet", 0.03, fabric="cloth.silk.slub"),
        buckle_paint=p_silbaru,
    )
    _tag_pbr(z14_t_parts[0], pattern="zeijani/glazed-frieze-beetle", pat_albedo_mix=0.66, silver_trim=True)
    _tag_pbr(z14_t_parts[4], metallic=0.94, roughness=0.22)
    z14_med = _tag_pbr(_centerline_disc(f"zeij_{sex}_archon_spiral_seal", 0.62 * core.TOP + 0.38 * core.WAIST, 0.028, p_silbaru, z14_hosts),
                       metallic=0.95, roughness=0.18)
    z14_t_parts.append(z14_med)
    e_z14_t = _zeij_compile(f"zeij_{sex}_archon_dalmatic", "Raufarhólshellir Crimson-Violet Glazed-Beetle Archon Dalmatic", "torso", z14_t_parts)

    e_z14_g = _zeij_compile(f"zeij_{sex}_archon_rings", "Silbaru Silver & Amethyst Patrician Ring-Cuffs", "gloves",
                            _tag_pbr(_zeij_cuff_wraps(f"zeij_{sex}_archon_rings", p_silbaru), metallic=0.93, roughness=0.22))

    p_z14_und = P("zeij_tuff_cream", 0.03, fabric="cloth.silk.slub")
    e_z14_l = _zeij_compile(f"zeij_{sex}_archon_undertunic", "Cream Pleated Cave-Silk Patrician Undertunic", "legs",
                            _tag_pbr(_zeij_trousers(f"zeij_{sex}_archon_undertunic", p_z14_und, bag=0.016), relief="pleated_hakama"), legged=True)

    e_z14_f = _zeij_compile(f"zeij_{sex}_archon_calcei", "Raufarhólshellir Crimson Leather & Silver Calcei", "feet",
                            _zeij_boots(f"zeij_{sex}_archon_calcei", p_silbaru, P("zeij_oxide_red", 0.03, fabric="leather.polished"), cuff_paint=p_silbaru))

    p_z14_mnt = P("zeij_oxide_violet", 0.03, [
        B("bottom", 0.0, 0.18, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_red", 0.16),
    ], fabric="cloth.silk.slub")
    z14_cp = _tag_pbr(cape(f"zeij_{sex}_archon_mantle_c", core.KNEE - 0.06, p_z14_mnt, span=0.52, ease=0.030, flare=0.09, back_push=0.022),
                      pattern="zeijani/glazed-frieze-dragonfly", pat_albedo_mix=0.62, silver_trim=True)
    e_z14_b = _zeij_compile(f"zeij_{sex}_archon_mantle", "Oxidized-Violet Glazed-Dragonfly State Mantle", "back", [z14_cp])

    _add_tier("zeij_red_room_archon", "dhelv_galleries", e_z14_h, e_z14_t, e_z14_g, e_z14_l, e_z14_f, e_z14_b,
              {"R": "msh_zeijani_kiva_basalt_staff"})

    # -------------------------------------------------------------------------------------------------------
    # Z15: `zeij_hero_delve_warden` (0.00, region: "dhelv_galleries" — Šakkanakku of the Sealed Throat flagship hero panoply!)
    # -------------------------------------------------------------------------------------------------------
    p_z15_brz = P("zeij_bronze", 0.02, [
        B("bottom", 0.0, 0.20, "cuneiform_tuff", "zeij_silbaru", "zeij_bronze", 0.16),
    ], fabric="metal.bronze")
    z15_helm_pts = plate_forge.forged_galea(
        f"zeij_{sex}_warden_helm", p_z15_brz, p_silbaru,
        crest_paint=P("zeij_oxide_red", 0.03, fabric="metal.bronze"),
        transverse=True, cheek_guards=True, squared_cheeks=True, neck_guard=True,
        brow_peak=True, brow_f=0.63, goggles_lens_paint=p_obsidian,
    )
    _tag_pbr(z15_helm_pts, relief="cuneiform_scale", metallic=0.92, roughness=0.24)
    e_z15_h = _zeij_compile(f"zeij_{sex}_warden_helm", "Shakkanakku Mirror Tin-Bronze, Silbaru & Obsidian War-Helm", "head",
                            z15_helm_pts, covers_hair=True)

    p_z15_slv = P("zeij_alecap_purple", 0.04, fabric="cloth.silk.slub")
    z15_cuir, z15_ov_fn = plate_forge.forged_cuirass(
        f"zeij_{sex}_warden_cuirass", p_z15_brz, trim_paint=p_silbaru, style="talia_plate", plackart=True, rivets=True,
    )
    z15_slvs = _tag_pbr(_zeij_sleeves(f"zeij_{sex}_warden_cuirass", p_z15_slv), pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.55)
    _pre_expand_trunk_for_sleeves(z15_cuir, z15_slvs)
    _tag_pbr(z15_cuir, relief="cuneiform_scale", metallic=0.93, roughness=0.22)
    z15_ov = _tag_pbr(z15_ov_fn(z15_cuir), metallic=0.95, roughness=0.20)
    z15_gor = _tag_pbr(plate_forge.forged_gorget(f"zeij_{sex}_warden_gorget", p_silbaru, p_gold, [z15_cuir], width=0.120, drop=0.092),
                       metallic=0.96, roughness=0.18, relief="cuneiform_scale")
    z15_paul = _tag_pbr(plate_forge.forged_pauldrons(f"zeij_{sex}_warden_pauld", p_z15_brz, trim_paint=p_silbaru, lames=4, haute_piece=True, besagew=True),
                        metallic=0.93, roughness=0.22)
    z15_pect = _tag_pbr(_centerline_disc(f"zeij_{sex}_warden_spiral_pectoral", 0.60 * core.TOP + 0.40 * core.WAIST, 0.036, p_silbaru, [z15_cuir, *z15_gor]),
                        metallic=0.96, roughness=0.16)
    e_z15_t = _zeij_compile(f"zeij_{sex}_warden_cuirass", "Shakkanakku Mirror Tin-Bronze & Silbaru Spiral-Arch Breastplate", "torso",
                            [z15_cuir, *z15_slvs, *z15_ov, *z15_gor, *z15_paul, z15_pect])

    e_z15_g = _zeij_compile(f"zeij_{sex}_warden_vambraces", "Shakkanakku Articulated Tin-Bronze & Silbaru Gauntlets", "gloves",
                            plate_forge.forged_plate_gauntlets(f"zeij_{sex}_warden_vambraces", p_z15_brz, p_silbaru, finger_paint=p_copper, couter=True))

    p_z15_kilt = P("zeij_oxide_red", 0.03, [
        B("bottom", 0.0, 0.24, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_violet", 0.16),
    ], fabric="organic.fungus.leather")
    z15_l_pts = plate_forge.forged_pteruges_skirt(
        f"zeij_{sex}_warden_kilt", p_z15_kilt, p_z15_slv, metal_trim_paint=p_silbaru, with_tassets=True, tasset_paint=p_z15_brz,
    )
    _tag_pbr(z15_l_pts[len(z15_l_pts) - 7], pattern="zeijani/labyrinth-relief", pat_albedo_mix=0.62, silver_trim=True)
    e_z15_l = _zeij_compile(f"zeij_{sex}_warden_kilt", "Shakkanakku Stepped-Labyrinth War-Kilt & Bronze Tassets", "legs", z15_l_pts, legged=True)

    e_z15_f = _zeij_compile(f"zeij_{sex}_warden_boots", "Shakkanakku Mirror Tin-Bronze Greaves & Sabatons", "feet",
                            plate_forge.forged_greaves_and_sabatons(f"zeij_{sex}_warden_boots", p_z15_brz, trim_paint=p_silbaru, boot_leather_paint=p_mat_lth))

    p_z15_cape = P("zeij_oxide_red", 0.03, [
        B("bottom", 0.0, 0.20, "cuneiform_tuff", "zeij_silbaru", "zeij_oxide_violet", 0.16),
    ], fabric="cloth.silk.slub")
    z15_cp = _tag_pbr(cape(f"zeij_{sex}_warden_mantle_c", core.KNEE - 0.08, p_z15_cape, span=0.54, ease=0.034, flare=0.095, back_push=0.026),
                      pattern="zeijani/glazed-frieze-beetle", pat_albedo_mix=0.58, silver_trim=True)
    e_z15_b = _zeij_compile(f"zeij_{sex}_warden_mantle", "Shakkanakku Raufarhólshellir Crimson-Violet & Silbaru State Cape", "back", [z15_cp])

    _add_tier("zeij_hero_delve_warden", "dhelv_galleries", e_z15_h, e_z15_t, e_z15_g, e_z15_l, e_z15_f, e_z15_b,
              {"R": "msh_zeijani_obsidian_kopesh", "L": "msh_zeijani_labyrinth_shield"})

    return items, outfits


def main() -> None:
    t0 = time.perf_counter()
    with zeijani_motif_scope():
        print("[zeijani_native] Compiling 8 zero-iron Zeijani props...")
        props_list = build_zeijani_props()

        print("[zeijani_native] Compiling 90 mpfb_male Zeijani 1K PBR garments...")
        set_body("mpfb_male")
        male_items, male_outfits = _build_zeijani_sex_wardrobe("m")

        print("[zeijani_native] Compiling 90 mpfb_female Zeijani 1K PBR garments...")
        set_body("mpfb_female")
        female_items, female_outfits = _build_zeijani_sex_wardrobe("f")

    crowd_sum = round(sum(float(sh) for _, sh in ZEIJANI_TIERS[:14]), 6)
    assert abs(crowd_sum - 1.0) < 1e-6, f"Zeijani crowd shares must sum to 1.000, got {crowd_sum}"
    assert len(male_items) == 90 and len(female_items) == 90, f"Expected 90M+90F, got {len(male_items)}M+{len(female_items)}F"
    assert len(props_list) == 8, f"Expected 8 props, got {len(props_list)}"

    people_entry: Dict[str, Any] = {
        "id": "zeijani",
        "name": "Zeijani · Dhelv & Zey'danin",
        "aliases": ["dhelv", "zeydanin"],
        "note": (
            "The Hidden Ones (Zeijanī — LORE.md §6.12, §6.17, PROPOSAL-THRONE.md): subterranean nocturnal "
            "Cappadocian + Pueblo kiva + Lalibela + Babylonian synthesis hewn into Dhelv & Zey'danin under "
            "the Throne's strict zero-iron law (cast copper, tin-bronze, Silbaru cupelled silver, obsidian, "
            "Raufarhólshellir basalt oxides, alecap fungal purple, mat slime-leather, glow-fungus lamps, and "
            "CO2-hollow canaries; 15 symmetric M+F 1K PBR tiers)."
        ),
        "ancestry": {
            "african": [0.15, 0.35],
            "asian": [0.35, 0.58],
            "caucasian": [0.18, 0.40],
        },
        "skin": ["#b8aca2", "#9e9188", "#857870", "#6c605a"],
        "hair": ["#141110", "#1f1917", "#2b221e"],
        "eyes": ["#a44e22", "#be6e28", "#623a50", "#38241c"],
        "grey": 0.55,
        "beard": 0.30,
        "morph": {
            "eye-scale-decr-incr": [0.15, 0.45],
            "cheek-bones-decr-incr": [0.10, 0.50],
            "nose-hump-decr-incr": [0.05, 0.55],
        },
        "styles": {
            "male": [
                "braid01",
                "long01",
                "ponytail01",
                "fourstrandbraid",
                "short02",
                "culturalibre_hair_02",
            ],
            "female": [
                "braid01",
                "elvs_braid_bun",
                "elvs_double_mh_braid",
                "fourstrandbraid",
                "long01",
                "rehmanpolanski_hair_bun_brown",
            ],
        },
        "tiers": ZEIJANI_TIERS,
        "tier_labels": ZEIJANI_TIER_LABELS,
        "outfits": {
            "male": male_outfits,
            "female": female_outfits,
        },
    }

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="zeijani",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
