"""Godot-Native Valley Mutants, Tainted Ex-Heirs & Sealed-House (`si-hò`) Horrors Builder (`valley_mutants_native.py`).

Builds the complete 100% Godot-native v2 `valley_mutants` kit (`15` symmetric M+F tiers = `180` pieces, `90M + 90F`,
all `vmt_{m,f}_*.{glb,gshapes.bin}` with 1K PBR + `UV2` bevels and `0` `Head`/`face_*` weight leaks):
  - 8 Ported Core Valley Mutant & Anomaly Cultist Tiers (`vmt_{m,f}_*`):
      1. `biogel_vat_brute`         (0.08) — Ruptured Biogel Vat-Graft Brute (`R: msh_mutant_biogel_spine_lobber`)
      2. `spore_husk_shambler`      (0.07) — Mycelial Shelf-Fungus Spore-Husk Shambler
      3. `valley_feral_ghoul`       (0.08) — Ancient's Valley Desiccated Feral Ghoul
      4. `tethis_drowned_spawn`     (0.06) — Tethis Barnacle-Crusted Drowned Spawn (`gill_safe=True`)
      5. `call_starlight_zealot`    (0.06) — The Call (RC-6) Starlight-Antenna Zealot (`R: msh_mutant_rc6_starlight_censer_staff`)
      6. `stilled_ground_touched`   (0.06) — Entropy-Bleached Stilled-Ground Husk
      7. `rogue_ai_techcultist`     (0.06) — Rogue Lab-AI Wire-Halo Tech-Cultist
      8. `ordinator_sun_heretic`    (0.05) — Defaced Inverted-Plate Sun-Heretic
  - 4 Quality-Passed Native Expansion Tiers (`vmt_{m,f}_*`):
      9. `vat_cleaver_abomination`  (0.07) — Ruptured Bio-Vat Osteoderm Cleaver Abomination (`R: msh_mutant_biogel_cleaver`)
     10. `rad_glass_stalker`        (0.06) — Ancient's Valley Vitrified Rad-Glass & Isotope Stalker (`R: msh_mutant_biogel_spine_lobber`)
     11. `monolith_chorus_thrall`   (0.06) — Singing Monolith Resonance-Chorus Thrall (`R: msh_mutant_rc6_starlight_censer_staff`)
     12. `flesh_spliced_juggernaut` (0.06) — Flesh-Spliced Tread-Plate & Osteoderm Juggernaut (`R: msh_mutant_biogel_cleaver`)
  - 3 Net-New Tainted Ex-Heir, Sealed-House (`si-hò`) & 4-Arm Graft Tiers (`vmt_{m,f}_*`):
     13. `tainted_ex_heir_pariah`   (0.08) — Call-Warped Metallic-Skinned True-Heir Pariah in shredded Lux celadon (`#7da88b`)
                                             & bronze-orange (`#d87a38`) silk, fractured `#6ff2ff` cyan Calling visor, warped
                                             ancestor-disc halo, and Censorate lead `no:home` (`si-hò`) seal (`R: etn_calling_tuning_stave`)
     14. `sealed_house_elder_ghoul` (0.08) — Sealed-House (`si-hò`) Elder Ghoul in lead-shuttered iron veil-cage helm, tarnished
                                             gold Goff fish-scale rags, and `no:home` / `beware:danger` brands (`R: msh_mutant_rc6_starlight_censer_staff`)
     15. `valley_fourarm_graft_brute`(0.07) — 4-Arm (`mod_arms_surgical`) Cryo-Tubing Harness & Asymmetrical Grafted Reactor-Pauldron
                                             Brute (`R: msh_mutant_biogel_cleaver`)

  - Emits isolated manifest `godot/tools/godot_native_garments/out/valley_mutants_manifest.json` (`0` files in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/valley_mutants_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
import gc
import importlib
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from _eternian_script_svg import (
    draw_closed_eye_medallion_pil,
    draw_eternian_board_pil,
)
import glbio
import mods
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, chest_front
from garments.paint import P, B, PN, leathery
from garments.types.torso import torso_tube, collar_disc, band, stand_collar
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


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
# 1. VALLEY MUTANTS & TAINTED EX-HEIR (`si-hò`) PALETTE & PATTERN SHEETS
# ===========================================================================================================
VMT_PALETTE_HEX: Dict[str, str] = {
    "vmt_biogel_lime":    "#7ec850",
    "vmt_biogel_bright":  "#58e86c",
    "vmt_biogel_sludge":  "#2d4e34",
    "vmt_graft_bone":     "#d8ddcf",
    "vmt_osteoderm_tan":  "#a8a68a",
    "vmt_vat_steel":      "#4c5458",
    "vmt_tread_dark":     "#282c30",
    "vmt_rad_glass":      "#5ea868",
    "vmt_rad_amber":      "#f26b1d",
    "vmt_lead_coat":      "#484c4a",
    "vmt_caution_yellow": "#cca028",
    "vmt_monolith_black": "#181a24",
    "vmt_chorus_indigo":  "#242c54",
    "vmt_cherenkov_blue": "#6bb8ff",
    "vmt_censer_gold":    "#ca9c3c",
    "vmt_splice_flesh":   "#784248",
    "vmt_rust_clamp":     "#7a442c",
    "vmt_ash_rag":        "#625b52",
    # Tainted Ex-Heir & Sealed-House (`si-hò`) Canonical Palette (0% RED on Eternian silks/seals!)
    "vmt_heir_celadon":   "#7da88b",  # Shredded Lux True-Heir celadon silk
    "vmt_heir_celadon_dk":"#466652",  # Soiled Valley-ash celadon shadow
    "vmt_heir_bronze_or": "#d87a38",  # Canonical True-Heir bronze-orange silk/brocade
    "vmt_heir_gold_tarn": "#b8923a",  # Tarnished Goff court gold fish-scale
    "vmt_heir_gold_hi":   "#dfb44c",  # Warped Sanctum 24k gold highlight
    "vmt_heir_porcelain": "#e4e0d6",  # Cracked Heir court porcelain
    "vmt_call_cyan":      "#6ff2ff",  # Fractured Calling visor & transdimensional Call taint
    "vmt_siho_lead":      "#565a60",  # Cast Censorate quarantine lead seal
    "vmt_siho_iron":      "#23262b",  # Forged Sealed-House shutter iron
    "vmt_cryo_titanium":  "#cdd5de",  # Surgical 4-arm graft ceramic-titanium
}

VMT_PATTERNS: Dict[str, str] = {
    "vmt_hex_grille":      "pylon/hex-grille",
    "vmt_caution_stencil": "pylon/caution-legion-stencil",
    "vmt_circuit_maze":    "eternian/circuit-maze",
    "vmt_circuit_rank":    "eternian/circuit-maze-rank",
    "vmt_ancestor_damask": "eternian/closed-eye-ancestor-damask",
    "vmt_fish_scale":      "eternian/fish-scale-court",
    "vmt_mutant_scholar":  "easter/mutant-scholar",
    "vmt_nebula_rift":     "extraplanar/nebula-rift",
}
_VMT_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_vmt_patterns() -> None:
    for k, rel in VMT_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Valley Mutants pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_vmt_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _VMT_MOTIF_CACHE:
        rel = VMT_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _VMT_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _VMT_MOTIF_CACHE[key]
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


# ===========================================================================================================
# 2. ETERNIAN `si-hò` (`no:home` / `beware:danger`) LEAD SEAL & FRACTURED CALLING VISOR 1K PBR GENERATORS
# ===========================================================================================================
def _make_siho_seal_pbr_fn(
    items: Sequence[str],
    scheme: str = "stone",
    mirror_x: bool = True,
    with_medallion: bool = False,
    shuttered_iron: bool = False,
    cyan_cracks: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """Build a custom 1K PBR strip generator stamping canonical `draw_eternian_board_pil` (`['no:home']` /
    `['beware:danger']`) quarantine brands + optional closed-eye ancestor medallion & Call-fracture fissures."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_s = max(16, int(sh_h))
        # Solidified plates use `u` in `[0.0 .. 0.5]` for outer face and `[0.5 .. 1.0]` for inner face!
        bg_rgb = (36, 40, 46) if shuttered_iron else (108, 112, 118)
        im_rgb = Image.new("RGB", (W, H_s), bg_rgb)
        im_hgt = Image.new("L", (W, H_s), 118)
        dr = ImageDraw.Draw(im_rgb)
        hdr = ImageDraw.Draw(im_hgt)

        # Riveted cast-lead / shuttered-iron border & louver slats across outer half `[0 .. W//2]`
        w_face = W // 2
        pad_x = max(6, int(w_face * 0.06))
        pad_y = max(3, int(H_s * 0.08))
        dr.rectangle([pad_x, pad_y, w_face - pad_x, H_s - pad_y], outline=(156, 160, 166), width=max(2, H_s // 28))
        hdr.rectangle([pad_x, pad_y, w_face - pad_x, H_s - pad_y], outline=195, width=max(2, H_s // 28))

        if shuttered_iron:
            n_slats = 5
            for si in range(n_slats):
                yy0 = int(pad_y + (H_s - 2 * pad_y) * (si / float(n_slats)))
                yy1 = int(pad_y + (H_s - 2 * pad_y) * ((si + 0.72) / float(n_slats)))
                dr.rectangle([pad_x + 4, yy0, w_face - pad_x - 4, yy1], fill=(46, 50, 58), outline=(24, 26, 30))
                hdr.rectangle([pad_x + 4, yy0, w_face - pad_x - 4, yy1], fill=168, outline=72)

        # Draw canonical `si-hò` (`no:home` / `beware:danger`) Censorate quarantine board on outer face
        sub_w = int(w_face * 0.74)
        sub_h = max(14, int(H_s * 0.68))
        sub_rgb = Image.new("RGB", (sub_w, sub_h), (92, 95, 100) if scheme == "stone" else (24, 26, 30))
        sub_hgt = Image.new("L", (sub_w, sub_h), 132)
        sdr = ImageDraw.Draw(sub_rgb)
        shdr = ImageDraw.Draw(sub_hgt)
        if with_medallion:
            r_med = min(sub_w * 0.16, sub_h * 0.36)
            draw_closed_eye_medallion_pil(
                sdr, shdr, sub_w * 0.22, sub_h * 0.50, r_med,
                rim_rgb=(184, 146, 58), face_rgb=(210, 206, 196), slit_rgb=(24, 26, 30), h_val=220,
            )
            box_sign = (sub_w * 0.40, sub_h * 0.10, sub_w * 0.95, sub_h * 0.90)
        else:
            box_sign = (sub_w * 0.08, sub_h * 0.10, sub_w * 0.92, sub_h * 0.90)

        draw_eternian_board_pil(
            sdr, shdr, items, box_sign, direction="h", scheme=scheme, h_val=228, fill_bg=False,
        )
        if mirror_x:
            # Flip horizontally when `Q` azimuth wraps viewer-right -> viewer-left so glyphs read un-mirrored!
            sub_rgb = sub_rgb.transpose(Image.FLIP_LEFT_RIGHT)
            sub_hgt = sub_hgt.transpose(Image.FLIP_LEFT_RIGHT)

        px0 = (w_face - sub_w) // 2
        py0 = (H_s - sub_h) // 2
        im_rgb.paste(sub_rgb, (px0, py0))
        im_hgt.paste(sub_hgt, (px0, py0))

        srgb = np.asarray(im_rgb, dtype=np.float32) / 255.0
        hgt = np.asarray(im_hgt, dtype=np.float32) / 255.0

        # Add weathered lead/iron grain
        v_g = np.linspace(0.0, 1.0, H_s, dtype=np.float32)[:, None]
        u_g = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        pitting = 0.05 * np.sin(u_g * 97.0 + v_g * 53.0) * np.cos(u_g * 61.0 - v_g * 83.0)
        hgt = np.clip(hgt + pitting, 0.0, 1.0)
        alb_lin = np.power(np.clip(srgb * (0.94 + 0.12 * hgt[..., None]), 0.0, 1.0), 2.2)

        met = np.where(hgt > 0.78, 0.88, 0.82 if shuttered_iron else 0.76).astype(np.float32)
        rgh = np.where(hgt > 0.78, 0.34, 0.48 if shuttered_iron else 0.54).astype(np.float32)
        ao = np.clip(0.68 + 0.32 * hgt, 0.48, 1.0).astype(np.float32)

        em_lin: Optional[np.ndarray] = None
        if cyan_cracks:
            # Jagged `#6ff2ff` Calling-taint fissure leaking across the shutter/seal!
            jag = np.abs((u_g * 2.0 - 0.48) + 0.16 * np.sin(v_g * 19.0) + 0.07 * np.cos(v_g * 43.0))
            slit = shuttered_iron & (np.abs(v_g - 0.44) < 0.055) & (u_g > 0.10) & (u_g < 0.40)
            fissure = ((jag < 0.018) & (u_g < 0.50)) | slit
            cyan_c = np.asarray(srgb_hex_to_lin("#6ff2ff"), dtype=np.float32)
            alb_lin = np.where(fissure[..., None], cyan_c[None, None, :], alb_lin)
            rgh = np.where(fissure, 0.14, rgh)
            met = np.where(fissure, 0.0, met)
            em_lin = np.where(fissure[..., None], cyan_c[None, None, :] * 2.4, 0.0).astype(np.float32)

        return {
            "albedo_lin": alb_lin,
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "ao": ao,
            "emissive_lin": em_lin,
            "normal_strength": 3.4,
        }
    return _fn


def _make_fractured_calling_visor_pbr_fn() -> Callable[[int, int], Dict[str, Any]]:
    """Fractured `#6ff2ff` cyan Calling-glass visor set in tarnished 24k Sanctum gold frame."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_s = max(16, int(sh_h))
        v = np.linspace(0.0, 1.0, H_s, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Outer half `[0..0.5]` = front visor face; rim border in tarnished gold
        lu = (u * 2.0) % 1.0
        rim = (v < 0.14) | (v > 0.86) | (lu < 0.06) | (lu > 0.94)
        # Spiderweb fracture cracks radiating from right optic (`lu ~ 0.34, v ~ 0.48`)
        dx = (lu - 0.34) * 1.8
        dy = v - 0.48
        ang = np.arctan2(dy, dx)
        rad = np.hypot(dx, dy)
        spoke = np.abs(np.sin(ang * 7.0 + 1.8 * rad)) < 0.085
        ring = np.abs(np.sin(rad * 22.0 + 0.6 * np.cos(ang * 5.0))) < 0.09
        crack = (~rim) & (u < 0.50) & ((spoke & (rad < 0.65)) | (ring & (rad < 0.48)))

        c_gold = np.asarray(srgb_hex_to_lin("#b8923a"), dtype=np.float32)
        c_glass = np.asarray(srgb_hex_to_lin("#1a5866"), dtype=np.float32)
        c_cyan = np.asarray(srgb_hex_to_lin("#6ff2ff"), dtype=np.float32)

        alb = np.broadcast_to(c_glass, (H_s, W, 3)).copy()
        alb = np.where(rim[..., None], c_gold[None, None, :], alb)
        alb = np.where(crack[..., None], c_cyan[None, None, :], alb)

        rgh = np.where(rim, 0.28, np.where(crack, 0.10, 0.15)).astype(np.float32)
        met = np.where(rim, 0.92, 0.05).astype(np.float32)
        hgt = np.where(rim, 0.82, np.where(crack, 0.18, 0.56)).astype(np.float32)
        ao = np.where(crack, 0.75, 0.96).astype(np.float32)
        em = np.where(crack[..., None], c_cyan[None, None, :] * 2.8,
                      np.where((~rim & (u < 0.50))[..., None], c_cyan[None, None, :] * 0.55, 0.0)).astype(np.float32)
        return {
            "albedo_lin": alb,
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "ao": ao,
            "emissive_lin": em,
            "normal_strength": 3.2,
        }
    return _fn


@contextmanager
def vmt_motif_scope():
    verify_vmt_patterns()
    register_palette(VMT_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_synth = _compiler.synthesize_godot_native_pbr_atlas

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in VMT_PATTERNS:
            return _sample_vmt_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = _compiler.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        touched = False
        em_accum: Optional[np.ndarray] = None
        em_peak = float(em_factor[0]) if (em_tex01 is not None and em_factor) else 0.0
        if em_tex01 is not None and em_peak > 0.0:
            em_accum = em_tex01.astype(np.float32) * em_peak

        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[[int, int], Dict[str, Any]]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                def _fit_h(a: np.ndarray) -> np.ndarray:
                    if a.shape[0] == sh_h:
                        return a
                    iy = np.linspace(0, a.shape[0] - 1, sh_h).round().astype(int)
                    return a[iy]
                alb[y0:y0 + sh_h] = np.clip(_fit_h(res["albedo_lin"].astype(np.float32)), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["roughness"].astype(np.float32)), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["metallic"].astype(np.float32)), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * _fit_h(res["ao"].astype(np.float32)), 0.24, 1.0)
                c_nrm = _compiler._sobel_height_to_normal(_fit_h(res["height"].astype(np.float32)), strength=float(res.get("normal_strength", 3.4)))
                nrm_xyz[y0:y0 + sh_h] = _compiler._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.86)))
                if res.get("emissive_lin") is not None:
                    if em_accum is None:
                        em_accum = np.zeros((H, W, 3), dtype=np.float32)
                    em_part = _fit_h(res["emissive_lin"].astype(np.float32))
                    em_accum[y0:y0 + sh_h] = em_part
                    em_peak = max(em_peak, float(em_part.max()))
            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = _compiler._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi
            if em_accum is not None and em_peak > 1e-4:
                em_tex01 = np.clip(em_accum / em_peak, 0.0, 1.0)
                em_factor = [round(em_peak, 4)] * 3
                meta["has_emissive"] = True

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    paint_mod.motif = _wrapped
    _compiler.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 3. GEOMETRY, HEAD-WEIGHT SANITIZER & LAYER-AUDIT CONFORMANCE HELPERS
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
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def clamp_non_head_parts_z(parts: Sequence[Part], slot: str) -> None:
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.011
    for pt in parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        rj = getattr(pt, "rigid_joint", None)
        x_thr = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.115
        med = np.abs(pt.P[..., 0]) <= x_thr
        pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])


def strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    if slot == "head" or not glb_path.exists():
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
    if "Spine2" not in jnames:
        return
    sp2_idx = jnames.index("Spine2")
    bad_indices = [
        idx for idx, nm in enumerate(jnames)
        if nm == "Head" or nm.startswith("Head") or nm.startswith("face_")
    ]
    if not bad_indices:
        return

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()

    has_bad = np.isin(JJ, bad_indices) & (WW_raw > 0)
    if not has_bad.any():
        return

    bad_set = set(bad_indices)
    is_u8 = (w_acc.get("componentType") == 5121)
    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
    for r_i in np.nonzero(has_bad.any(axis=1))[0]:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0:
                add_sp2 += float(WW[r_i, c_i])
                WW[r_i, c_i] = 0.0
                JJ[r_i, c_i] = sp2_idx
        sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
        if sp2_cols:
            tot = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
            for c_i in sp2_cols:
                WW[r_i, c_i] = 0.0
            WW[r_i, sp2_cols[0]] = tot
        else:
            mc = int(np.argmin(WW[r_i]))
            JJ[r_i, mc] = sp2_idx
            WW[r_i, mc] = add_sp2

    WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    blobs: Dict[int, bytes] = {}
    j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
    j_dt = np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8
    blobs[j_bv] = np.ascontiguousarray(JJ.astype(j_dt)).tobytes()
    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    buf_parts, off = [], 0
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        o = v_bv.get("byteOffset", 0)
        data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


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


def _bare_trunk_surface_pts() -> np.ndarray:
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.10) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
    ])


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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.80) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] = np.minimum(sh.P[0, :, 2] + 0.002, core.TOP - 0.012)
    sh.P[1, :, 2] = np.minimum(sh.P[1, :, 2] + 0.001, core.TOP - 0.014)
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
                        sh.P[r_i, c_i, 2] = min((core.TOP + 0.12 - float(hd)) + 0.022, core.TOP - 0.012)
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


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, flip_side: bool = False, width: float = 0.056, clearance: float = 0.0098, bare_trunk: bool = False) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    if flip_side:
        s.P[..., 0] *= -1.0
        s.P = s.P[:, ::-1, :]
    chunks = []
    hp = _dense_surface_pts(host_parts)
    if hp is not None:
        chunks.append(hp)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0094, bare_trunk: bool = False) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    chunks = []
    hp = _dense_surface_pts(host_parts)
    if hp is not None:
        chunks.append(hp)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.016) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.020) & (surf[:, 1] < -0.03)
        if not m.any():
            m = (np.abs(surf[:, 0] - tx) <= 0.028) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.028) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.8, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    p_ctr = np.array([tx, y_front - 0.0040, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011, rigid_joint="Spine2")
    pt.role = "band"
    pt.no_conform = True
    return pt


def _chest_seal_plaque(name: str, z_pos: float, half_w: float, half_h: float, paint: Any, host_parts: Any, bare_trunk: bool = False) -> Part:
    """Sculpted 3D solidified Censorate quarantine seal plaque seated flush (+4.5 mm) on chest surface."""
    chunks = []
    hp = _dense_surface_pts(host_parts)
    if hp is not None:
        chunks.append(hp)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    R_p, C_p = 7, 11
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    # `cj = 0 .. C_p-1` sweeps `-half_w .. +half_w` (`-X` viewer-left -> `+X` viewer-right!)
    xs = np.linspace(-half_w, half_w, C_p)
    zs = np.linspace(z_pos + half_h, z_pos - half_h, R_p)
    for ri, zv in enumerate(zs):
        for cj, xv in enumerate(xs):
            yf = -0.142
            if surf is not None and len(surf):
                m = (np.abs(surf[:, 0] - xv) <= 0.022) & (np.abs(surf[:, 2] - zv) <= 0.022) & (surf[:, 1] < -0.02)
                if m.any():
                    yf = float(np.percentile(surf[m, 1], 6))
            Q[ri, cj] = [xv, yf - 0.0045, zv]
    plq = pf.solidify_plate_grid(
        name, Q, paint, ref_origin=np.array([0.0, 0.0, z_pos]),
        thick=0.0048, rim_lip=0.0020, rigid_joint="Spine2", role="band", no_conform=True,
    )
    plq._solidified_open_cols = C_p
    return plq


def _sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155, claw_tips: bool = False) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.004, rows=9, n=28)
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
        elif "_finger_" in nm and claw_tips:
            Rf = pt.P.shape[0]
            if Rf >= 4:
                c_pen = pt.P[-2].mean(axis=0)
                c_tip = pt.P[-1].mean(axis=0)
                d_ext = c_tip - c_pen
                d_ext /= max(float(np.linalg.norm(d_ext)), 1e-6)
                pt.P[-2] = c_pen + (pt.P[-2] - c_pen) * 0.65
                pt.P[-1] = c_tip + d_ext * 0.0085 + (pt.P[-1] - c_tip) * 0.20
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _tattered_kilt(gid: str, paint_main: Any, z_bot: float, flare: float = 0.080, jagged: float = 0.052) -> List[Part]:
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f"{gid}_kilt", z_bot, z_top, ease=0.022, paint=paint_main,
        n=44, rows=16, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
        group_below=CROTCH + 0.02, hull_from=WAIST - 0.020, jagged=jagged,
    )
    P_k = kilt.P
    P_k[0, :, 2] = np.maximum(P_k[0, :, 2], z_top)
    P_k[1, :, 2] = np.maximum(P_k[1, :, 2], WAIST + 0.004)
    return [kilt]


def _welt_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
    return bt


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0175, crown_lift: float = 0.0180, bulge: float = 0.0, rows: int = 16, n: int = 40) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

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


def _outside_in_faceplate(name: str, paint: Any, f_top: float, f_bot: float = -0.06, span_pi: float = 0.48, clearance: float = 0.0195, solid: bool = True) -> Part:
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 11, 23
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-span_pi * math.pi, span_pi * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            keel = 0.0090 * (max(0.0, math.cos(az)) ** 3.8) * math.sin(math.pi * vf)
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + keel)
    if solid:
        orig_fab = paint.get("fabric") if isinstance(paint, dict) else None
        hc = a + up * (0.50 * h_span)
        pt = pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")
        pt._solidified_open_cols = C_v
        if orig_fab:
            pt.paint["fabric"] = orig_fab
        return pt
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None, host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _dorsal_seal_slab(name: str, p_mount: np.ndarray, half_w: float, half_h: float, paint: Any, y_off: float = 0.012) -> Part:
    """2-sided dorsal Censorate quarantine door/seal slab (`cj = 0..C_p-1` sweeps `+X -> -X` = viewer-left -> viewer-right from behind!)."""
    R_p, C_p = 7, 11
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    xs = np.linspace(half_w, -half_w, C_p)
    zs = np.linspace(float(p_mount[2]) + half_h, float(p_mount[2]) - half_h, R_p)
    yv = float(p_mount[1]) + float(y_off)
    for ri, zv in enumerate(zs):
        for cj, xv in enumerate(xs):
            Q[ri, cj] = [xv, yv, zv]
    slb = pf.solidify_plate_grid(
        name, Q, paint, ref_origin=np.array([0.0, float(p_mount[1]) - 0.05, float(p_mount[2])]),
        thick=0.0065, rim_lip=0.0024, rigid_joint="Spine2", role="drape", no_conform=True,
    )
    slb._solidified_open_cols = C_p
    return slb


def _mount_blob_on_pad(name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _vmt_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    gill_safe: bool = False,
    arms: int = 2,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    ckpt_p = os.environ.get("KRATOR_GNAT_CKPT")
    body_id = core.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    if ckpt_p and Path(ckpt_p).exists():
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8"))
        k_id = f"{body_id}:{gid}"
        if k_id in ck and (out_dir / f"{gid}.glb").exists() and (out_dir / f"{gid}.gshapes.bin").exists():
            return copy.deepcopy(ck[k_id])
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pt.pbr = pbr_d
    clamp_non_head_parts_z(flat_pts, slot)
    dst_glb = out_dir / f"{gid}.glb"
    if not dst_glb.exists():
        dst_glb.write_bytes(b"")
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="valley_mutants",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
        arms=arms,
        auto_clone_lower_sleeves=False,
    )
    if arms == 4 and slot == "torso":
        ent["arms"] = 4
        mods.add_joints(str(GODOT_CHAR_DIR / ent["glb"]))
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            hp = [x for x in ent["hide_parts"] if x != "Human.nipple"]
            if hp:
                ent["hide_parts"] = hp
            else:
                ent.pop("hide_parts", None)
    if gill_safe:
        ent["gill_safe"] = True
    strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    if "sleeves2" in ent:
        strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["sleeves2"], slot)
    if ckpt_p:
        Path(ckpt_p).parent.mkdir(parents=True, exist_ok=True)
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8")) if Path(ckpt_p).exists() else {}
        ck[f"{body_id}:{gid}"] = ent
        Path(ckpt_p).write_text(json.dumps(ck), encoding="utf-8")
    return ent


# ===========================================================================================================
# 4. PORT OF ALL 8 LEGACY `valley_mutants` TIERS TO `vmt_{m,f}_*` 1K PBR + `UV2` BEVEL
# ===========================================================================================================
def _port_legacy_8_tiers_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Run `garments.cultures.valley_mutants._build_valley_mutants_tiers(sex)` through our v2 1K PBR + `UV2`
    interceptor, remapping `mut_{sex}_*` -> `vmt_{sex}_*` and adding rich emissive PBR glow & `0` Head-weight leaks."""
    leg_mod = importlib.import_module("garments.cultures.valley_mutants")
    ported: List[Dict[str, Any]] = []
    orig_mut_assemble = leg_mod._mut_assemble

    # Glow enrichment map by part substring
    glow_rules = (
        ("feed_tube", "#58e86c", 2.0),
        ("chest_valve", "#58e86c", 2.1),
        ("biogel_cylinder", "#58e86c", 2.2),
        ("shelf_", "#2ad6c2", 1.8),
        ("spore_sac_main", "#2ad6c2", 1.9),
        ("cracked_goggle_", "#f26b1d", 2.1),
        ("rad_blister", "#f26b1d", 2.0),
        ("angler_illicium", "#2eb0f5", 2.4),
        ("signal_astrolabe", "#c7dcff", 2.1),
        ("optic", "#e01820", 2.5),
        ("core_node", "#e01820", 2.4),
    )

    def _intercepted_mut_assemble(
        gid: str,
        label: str,
        slot: str,
        parts: Any,
        covers_hair: bool = False,
        covers_face: bool = False,
        open_torso: bool = False,
        legged: bool = False,
        gill_safe: bool = False,
    ) -> Dict[str, Any]:
        new_gid = "vmt_" + gid[4:] if gid.startswith("mut_") else gid
        flat_p = _flat(parts)
        for pt in flat_p:
            pnm = getattr(pt, "name", "") or ""
            for sub, hx, en in glow_rules:
                if sub in pnm:
                    _tag_pbr(pt, emissive=hx, emissive_energy=en)
                    break
        ent = _vmt_compile(
            gid=new_gid,
            label=label,
            slot=slot,
            parts=flat_p,
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
            gill_safe=gill_safe,
        )
        ported.append(ent)
        return ent

    with leg_mod._mut_motif_ctx():
        leg_mod._mut_assemble = _intercepted_mut_assemble
        try:
            leg_mod._build_valley_mutants_tiers(sex)
        finally:
            leg_mod._mut_assemble = orig_mut_assemble

    assert len(ported) == 48, f"Expected 48 ported legacy pieces for sex={sex}, got {len(ported)}"
    return ported


# ===========================================================================================================
# 5. SHARED VALLEY MUTANTS PAINTS + 4 NATIVE EXPANSION TIERS + 3 NET-NEW TAINTED EX-HEIR / `si-hò` TIERS
# ===========================================================================================================
def _p_biogel_vat() -> Any:
    return P("vmt_biogel_lime", 0.03, [
        B("top", 0.0, 0.015, "solid", "vmt_graft_bone"),
        B("bottom", 0.0, 0.018, "solid", "vmt_biogel_sludge"),
    ], [
        PN(0.0, 1.0, "vmt_mutant_scholar", "vmt_biogel_bright", "vmt_biogel_lime", 0.20),
    ], fabric="armor.biogel.vat")


def _p_osteoderm_graft() -> Any:
    return P("vmt_graft_bone", 0.05, [
        B("top", 0.0, 0.014, "solid", "vmt_biogel_lime"),
        B("bottom", 0.0, 0.020, "solid", "vmt_osteoderm_tan"),
    ], fabric="armor.osteoderm.scute")


def _p_salvage_tread() -> Any:
    return P("vmt_tread_dark", 0.04, [
        B("top", 0.0, 0.016, "solid", "vmt_rust_clamp"),
        B("bottom", 0.0, 0.020, "vmt_caution_stencil", "vmt_caution_yellow", "vmt_tread_dark"),
    ], [
        PN(0.0, 1.0, "vmt_caution_stencil", "vmt_caution_yellow", "vmt_tread_dark", 0.18),
    ], fabric="armor.salvage.tread_plate")


def _p_rad_glass() -> Any:
    return P("vmt_rad_glass", 0.02, [
        B("top", 0.0, 0.012, "solid", "vmt_rad_amber"),
        B("bottom", 0.0, 0.014, "solid", "vmt_lead_coat"),
    ], fabric="glass.moonglass.leaded")


def _p_monolith_hex() -> Any:
    return P("vmt_chorus_indigo", 0.04, [
        B("top", 0.0, 0.016, "solid", "vmt_censer_gold"),
        B("bottom", 0.0, 0.028, "vmt_hex_grille", "vmt_cherenkov_blue", "vmt_chorus_indigo"),
    ], [
        PN(0.0, 1.0, "vmt_hex_grille", "vmt_cherenkov_blue", "vmt_chorus_indigo", 0.22),
    ], fabric="armor.ancient.hex_weave")


def build_valley_mutants_native_tiers_for_sex(s: str) -> List[Dict[str, Any]]:
    """Build Tiers 9–12 (quality-passed native tiers) + Tiers 13–15 (Net-New Tainted Ex-Heir, Sealed-House & 4-Arm Graft) = 42 pieces/sex."""
    items: List[Dict[str, Any]] = []
    p_biogel = _p_biogel_vat()
    p_osteo = _p_osteoderm_graft()
    p_tread = _p_salvage_tread()
    p_rglass = _p_rad_glass()
    p_mono = _p_monolith_hex()
    p_lead = P("vmt_lead_coat", 0.05, [
        B("bottom", 0.0, 0.026, "vmt_caution_stencil", "vmt_caution_yellow", "vmt_lead_coat"),
    ], [PN(0.0, 1.0, "vmt_caution_stencil", "vmt_caution_yellow", "vmt_lead_coat", 0.18)], fabric="cloth.lead.oiled")
    p_sludge_rag = P("vmt_biogel_sludge", 0.06, [B("bottom", 0.0, 0.022, "solid", "vmt_ash_rag")], fabric="cloth.fungal.mycelium")
    p_censer_gold = P("vmt_censer_gold", 0.03, [B("bottom", 0.0, 0.014, "solid", "vmt_monolith_black")], fabric="metal.gold")
    p_flesh = leathery(P("vmt_splice_flesh", 0.06, [B("bottom", 0.0, 0.018, "solid", "vmt_graft_bone")], fabric="leather.cuir_bouilli"))
    a, b, up, bk, left = head_frame()
    fwd = -bk

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `vat_cleaver_abomination` (`R: msh_mutant_biogel_cleaver`)
    # -------------------------------------------------------------------------------------------------------
    gid = f"vmt_{s}_cleaver_vat_crown"
    dome_v = _tag_pbr(_spherical_skull_dome(f"{gid}_graft_skull", p_osteo, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), metallic=0.0, roughness=0.40)
    mask_v = _tag_pbr(_outside_in_faceplate(f"{gid}_intubation_jaw", p_tread, f_top=0.44, f_bot=-0.07, span_pi=0.46, clearance=0.0195, solid=True), metallic=0.84, roughness=0.42)
    blister_v = blob(f"{gid}_biogel_blister", dome_v.P[6, dome_v.P.shape[1] // 2] + np.array([0.0, -0.002, 0.004]), (0.065, 0.052, 0.042), p_biogel, n=12, rows=6, out=up, rigid_joint="Head")
    _tag_pbr(blister_v, emissive="#58e86c", emissive_energy=1.9, metallic=0.0, roughness=0.20)
    items.append(_vmt_compile(gid, "Calcified Osteoderm Vat-Crown & Glowing Biogel Intubation Mask", "head", [dome_v, mask_v, blister_v], covers_hair=True, covers_face=True))

    gid = f"vmt_{s}_cleaver_osteoderm_cuirass"
    cuir_v, ov_fn_v = pf.forged_cuirass(gid, p_osteo, trim_paint=p_biogel, style="musculata", z_top=core.TOP - 0.012, ease=0.024, plackart=True, rivets=True)
    cuir_v.paint["fabric"] = "armor.osteoderm.scute"
    _tag_pbr(cuir_v, metallic=0.0, roughness=0.40)
    slv_v = _tag_pbr(_tapered_sleeves(gid, p_sludge_rag, ease=0.015, ease_end=0.0078))
    _pre_expand_trunk_for_sleeves(cuir_v, slv_v)
    ov_v = ov_fn_v(cuir_v)
    for op in _flat([ov_v]):
        op.paint["fabric"] = "armor.biogel.vat"
    _tag_pbr(ov_v, emissive="#58e86c", emissive_energy=1.6, metallic=0.0, roughness=0.22)
    gor_v = _tag_pbr(_proud_shawl(f"{gid}_bone_collar", 0.104, p_osteo, [cuir_v] + _flat([ov_v]), drop=0.082), metallic=0.0, roughness=0.40)
    belt_v = _tag_pbr(_proud_belt(f"{gid}_clamp_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_tread, [cuir_v] + _flat([ov_v])), metallic=0.84, roughness=0.40)
    core_v = _tag_pbr(_centerline_disc(f"{gid}_vat_valve", core.CHEST - 0.012, 0.034, p_biogel, [cuir_v, gor_v]), emissive="#58e86c", emissive_energy=2.0, metallic=0.0, roughness=0.20)
    paul_v = pf.forged_pauldrons(gid, p_osteo, trim_paint=p_tread, lames=3, haute_piece=True, ease=0.025)
    for pp in paul_v:
        if "cop" in pp.name or "lame0" in pp.name:
            pp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(pp, metallic=0.0, roughness=0.40)
    items.append(_vmt_compile(gid, "Fused Osteoderm Rib-Carapace & Ruptured Biogel Feeder-Tubes", "torso", [cuir_v, slv_v, ov_v, gor_v, belt_v, core_v, paul_v]))

    gid = f"vmt_{s}_cleaver_bone_gauntlets"
    glv_v = _sealed_gloves(gid, p_osteo, p_biogel, finger_paint=p_osteo, f0=0.38, ease=0.0170)
    _tag_pbr([pt for pt in glv_v if "_palm_" in pt.name], emissive="#58e86c", emissive_energy=1.5, metallic=0.0, roughness=0.22)
    items.append(_vmt_compile(gid, "Hypertrophied Osteoderm & Biogel-Veined Cleaver Clamps", "gloves", glv_v))

    gid = f"vmt_{s}_cleaver_vat_tassets"
    kilt_v = pf.forged_pteruges_skirt(gid, p_sludge_rag, p_flesh, metal_trim_paint=p_tread, z_bot=core.KNEE + 0.055, n_straps=14, with_tassets=True, tasset_paint=p_osteo)
    for kp in kilt_v:
        if "tasset" in kp.name:
            kp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(kp, metallic=0.0, roughness=0.40)
    items.append(_vmt_compile(gid, "Shredded Vat-Gown & Calcified Osteoderm Thigh Scutes", "legs", kilt_v, legged=True))

    gid = f"vmt_{s}_cleaver_shackle_greaves"
    bt_v = pf.forged_greaves_and_sabatons(gid, p_osteo, trim_paint=p_tread, boot_leather_paint=p_sludge_rag, poleyn=True, sabatons=False)
    for bp in bt_v:
        if "greave" in bp.name:
            bp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(bp, metallic=0.0, roughness=0.40)
    items.append(_vmt_compile(gid, "Broken Stanchion-Shackle & Osteoderm Shin-Grafts", "feet", bt_v))

    gid = f"vmt_{s}_cleaver_amniotic_reservoir"
    pad_v, pm_v = _dorsal_pad(gid, p_osteo, size=(0.20, 0.042, 0.24))
    manifold_box, c_mf = _dorsal_box(f"{gid}_vat_manifold", pm_v, 0.0, 0.0, 0.19, 0.23, 0.065, p_tread, sink=0.003)
    tank_l, _ = _mount_blob_on_pad(f"{gid}_biogel_cyl_l", pm_v, 0.02, -0.058, (0.072, 0.085, 0.18), p_biogel, sink=-0.038)
    tank_r, _ = _mount_blob_on_pad(f"{gid}_biogel_cyl_r", pm_v, 0.02, 0.058, (0.072, 0.085, 0.18), p_biogel, sink=-0.038)
    _tag_pbr([tank_l, tank_r], emissive="#58e86c", emissive_energy=2.1, metallic=0.0, roughness=0.20)
    spine_spur = tube(f"{gid}_osteoderm_spur", [c_mf + np.array([0.0, 0.03, 0.06]), c_mf + np.array([0.0, 0.07, 0.20])], [0.022, 0.006], p_osteo, n=8, rigid_joint="Spine2")
    items.append(_vmt_compile(gid, "Ruptured Twin Amniotic Biogel Cylinders & Dorsal Bone-Spur", "back", _lock_dorsal([pad_v, manifold_box, tank_l, tank_r, spine_spur])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `rad_glass_stalker` (`R: msh_mutant_biogel_spine_lobber`)
    # -------------------------------------------------------------------------------------------------------
    p_amber_glow = P("vmt_rad_amber", 0.02, fabric="glass.moonglass.leaded")

    gid = f"vmt_{s}_radglass_goggle_hood"
    dome_g = _tag_pbr(_spherical_skull_dome(f"{gid}_lead_hood", p_lead, f_brow=0.64, f_low=-0.10, ease=0.0180, crown_lift=0.0180, bulge=0.007), pattern="pylon/caution-legion-stencil")
    mask_g = _tag_pbr(_outside_in_faceplate(f"{gid}_fallout_mask", p_tread, f_top=0.50, f_bot=-0.06, span_pi=0.46, clearance=0.0195, solid=True), metallic=0.80, roughness=0.42)
    lens_l = rosette(f"{gid}_lens_l", mask_g.P[2, 8] - bk * 0.004, -bk, left, 0.020, p_amber_glow, n=12, thick=0.010, rigid_joint="Head")
    lens_r = rosette(f"{gid}_lens_r", mask_g.P[2, 14] - bk * 0.004, -bk, left, 0.020, p_amber_glow, n=12, thick=0.010, rigid_joint="Head")
    _tag_pbr([lens_l, lens_r], emissive="#f26b1d", emissive_energy=2.2, roughness=0.14)
    items.append(_vmt_compile(gid, "Peeling Lead-Foil Fallout Hood & Glowing Trinitite Goggle-Mask", "head", [dome_g, mask_g, lens_l, lens_r], covers_hair=True, covers_face=True))

    gid = f"vmt_{s}_radglass_hazard_coat"
    trunk_g = _tag_pbr(torso_tube(f"{gid}_coat", core.TOP - 0.012, core.WAIST - 0.056, 0.022, p_lead, n=52, rows=22), pattern="pylon/caution-legion-stencil")
    slv_g = _tag_pbr(_tapered_sleeves(gid, p_lead, ease=0.016, ease_end=0.0078), pattern="pylon/caution-legion-stencil")
    _pre_expand_trunk_for_sleeves(trunk_g, slv_g)
    shawl_g = _tag_pbr(_proud_shawl(f"{gid}_rad_mantle", 0.106, p_rglass, [trunk_g], drop=0.086), roughness=0.16)
    sash_g = _tag_pbr(_proud_crossed_sash(f"{gid}_bandolier", p_tread, [trunk_g, shawl_g], width=0.054), pattern="pylon/caution-legion-stencil")
    belt_g = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_tread, [trunk_g, sash_g]))
    iso_disc = _tag_pbr(_centerline_disc(f"{gid}_dosimeter", core.CHEST - 0.012, 0.030, p_amber_glow, [trunk_g, shawl_g]), emissive="#f26b1d", emissive_energy=2.1, roughness=0.14)
    items.append(_vmt_compile(gid, "Lead-Lined Caution-Stencil Stalker Coat & Vitrified Rad-Glass Mantle", "torso", [trunk_g, slv_g, shawl_g, sash_g, belt_g, iso_disc]))

    gid = f"vmt_{s}_radglass_shard_bracers"
    glv_g = _sealed_gloves(gid, p_rglass, p_lead, finger_paint=p_tread, f0=0.42, ease=0.0165)
    items.append(_vmt_compile(gid, "Vitrified Trinitite Shard-Cuff & Lead-Rubber Stalker Gloves", "gloves", glv_g))

    gid = f"vmt_{s}_radglass_scorched_trews"
    tr_g = _tag_pbr(_tucked_trousers(gid, p_lead, ease=0.013, ease_end=0.0078, bag=0.007), pattern="pylon/caution-legion-stencil")
    items.append(_vmt_compile(gid, "Rad-Scorched Lead-Canvas Fallout Trousers", "legs", tr_g, legged=True))

    gid = f"vmt_{s}_radglass_slag_boots"
    bt_g = _welt_boots(gid, p_tread, p_lead, cuff_paint=p_rglass, top=0.36, ease_top=0.0090)
    items.append(_vmt_compile(gid, "Fused Slag-Sole & Trinitite-Cuff Crater Boots", "feet", bt_g))

    gid = f"vmt_{s}_radglass_isotope_core"
    pad_g, pm_g = _dorsal_pad(gid, p_lead, size=(0.19, 0.042, 0.23))
    cask_box, c_ck = _dorsal_box(f"{gid}_lead_cask", pm_g, 0.0, 0.0, 0.18, 0.23, 0.080, p_tread, sink=0.003)
    shard_1 = tube(f"{gid}_shard_1", [c_ck + np.array([-0.04, 0.03, 0.06]), c_ck + np.array([-0.08, 0.06, 0.19])], [0.024, 0.005], p_rglass, n=6, rigid_joint="Spine2")
    shard_2 = tube(f"{gid}_shard_2", [c_ck + np.array([0.04, 0.03, 0.06]), c_ck + np.array([0.08, 0.06, 0.19])], [0.024, 0.005], p_rglass, n=6, rigid_joint="Spine2")
    core_leak, _ = _mount_blob_on_pad(f"{gid}_isotope_glow", pm_g, 0.0, 0.0, (0.08, 0.08, 0.10), p_amber_glow, sink=-0.048)
    _tag_pbr(core_leak, emissive="#f26b1d", emissive_energy=2.2, roughness=0.15)
    items.append(_vmt_compile(gid, "Cracked Lead Isotope Cask & Protruding Rad-Glass Shards", "back", _lock_dorsal([pad_g, cask_box, shard_1, shard_2, core_leak])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 11: `monolith_chorus_thrall` (`R: msh_mutant_rc6_starlight_censer_staff`)
    # -------------------------------------------------------------------------------------------------------
    p_cherenkov = P("vmt_cherenkov_blue", 0.02, fabric="glass.moonglass.leaded")

    gid = f"vmt_{s}_chorus_tuning_halo"
    dome_m = _tag_pbr(_spherical_skull_dome(f"{gid}_cowl", p_mono, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), pattern="pylon/hex-grille")
    visor_m = _tag_pbr(_outside_in_faceplate(f"{gid}_blind_visor", p_censer_gold, f_top=0.52, f_bot=0.14, span_pi=0.45, clearance=0.0195, solid=True), metallic=0.94, roughness=0.22)
    prong_l = _tag_pbr(tube(f"{gid}_prong_l", [a + (b - a) * 0.72 + left * 0.065, a + (b - a) * 0.98 + left * 0.085], 0.008, p_censer_gold, n=8, rigid_joint="Head"), metallic=0.94, roughness=0.22)
    prong_r = _tag_pbr(tube(f"{gid}_prong_r", [a + (b - a) * 0.72 - left * 0.065, a + (b - a) * 0.98 - left * 0.085], 0.008, p_censer_gold, n=8, rigid_joint="Head"), metallic=0.94, roughness=0.22)
    items.append(_vmt_compile(gid, "Blindfolded Gilt Tuning-Prong Crown & Hex-Weave Cowl", "head", [dome_m, visor_m, prong_l, prong_r], covers_hair=True, covers_face=True))

    gid = f"vmt_{s}_chorus_monolith_robe"
    trunk_m = _tag_pbr(torso_tube(f"{gid}_robe", core.TOP - 0.012, core.WAIST - 0.056, 0.022, p_mono, n=52, rows=22), pattern="pylon/hex-grille")
    slv_m = _tag_pbr(_tapered_sleeves(gid, p_mono, ease=0.016, ease_end=0.0078), pattern="eternian/circuit-maze")
    _pre_expand_trunk_for_sleeves(trunk_m, slv_m)
    stole_m = _tag_pbr(_proud_shawl(f"{gid}_gilt_collar", 0.108, p_censer_gold, [trunk_m], drop=0.088), metallic=0.94, roughness=0.22)
    sash_m = _tag_pbr(_proud_crossed_sash(f"{gid}_censer_baldric", p_censer_gold, [trunk_m, stole_m], width=0.052), metallic=0.92, roughness=0.24)
    belt_m = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_censer_gold, [trunk_m, sash_m]), metallic=0.92, roughness=0.24)
    orb_m = _tag_pbr(_centerline_disc(f"{gid}_cherenkov_lens", core.CHEST - 0.012, 0.032, p_cherenkov, [trunk_m, stole_m]), emissive="#6bb8ff", emissive_energy=2.2, roughness=0.14)
    items.append(_vmt_compile(gid, "Singing-Monolith Hex-Weave Vestment & Gilt Censer-Stole", "torso", [trunk_m, slv_m, stole_m, sash_m, belt_m, orb_m]))

    gid = f"vmt_{s}_chorus_filament_gloves"
    glv_m = _sealed_gloves(gid, p_censer_gold, p_mono, finger_paint=p_censer_gold, f0=0.42, ease=0.0160)
    items.append(_vmt_compile(gid, "Gilt Antenna-Filament & Hex-Weave Chorus Gloves", "gloves", glv_m))

    gid = f"vmt_{s}_chorus_harmonic_skirt"
    kilt_m = pf.forged_pteruges_skirt(gid, p_mono, p_sludge_rag, metal_trim_paint=p_censer_gold, z_bot=core.KNEE + 0.045, n_straps=16, with_tassets=False)
    _tag_pbr(kilt_m[1], pattern="eternian/circuit-maze")
    items.append(_vmt_compile(gid, "Circuit-Maze Pleated Harmonic Skirt & Indigo Leggings", "legs", kilt_m, legged=True))

    gid = f"vmt_{s}_chorus_ash_boots"
    bt_m = _welt_boots(gid, p_tread, p_mono, cuff_paint=p_censer_gold, top=0.36, ease_top=0.0090)
    items.append(_vmt_compile(gid, "Vitrified Ash-Sole & Gilt-Cuff Chorus Boots", "feet", bt_m))

    gid = f"vmt_{s}_chorus_obelisk_shrine"
    pad_m, pm_m = _dorsal_pad(gid, p_mono, size=(0.18, 0.042, 0.23))
    obelisk_box, c_ob = _dorsal_box(f"{gid}_black_monolith", pm_m, 0.02, 0.0, 0.13, 0.28, 0.055, P("vmt_monolith_black", 0.02, fabric="armor.lamellar.urushi"), sink=0.003)
    halo_disc = rosette(f"{gid}_cherenkov_halo", c_ob + np.array([0.0, 0.032, 0.06]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_cherenkov, n=16, thick=0.012, rigid_joint="Spine2")
    _tag_pbr(halo_disc, emissive="#6bb8ff", emissive_energy=2.2, roughness=0.14)
    rod_l = _tag_pbr(tube(f"{gid}_choir_rod_l", [pm_m + np.array([-0.068, 0.008, -0.08]), c_ob + np.array([-0.072, 0.025, 0.16])], 0.008, p_censer_gold, n=8, rigid_joint="Spine2"), metallic=0.94, roughness=0.22)
    rod_r = _tag_pbr(tube(f"{gid}_choir_rod_r", [pm_m + np.array([0.068, 0.008, -0.08]), c_ob + np.array([0.072, 0.025, 0.16])], 0.008, p_censer_gold, n=8, rigid_joint="Spine2"), metallic=0.94, roughness=0.22)
    items.append(_vmt_compile(gid, "Obsidian Monolith Shard & Cherenkov Resonance Choir-Frame", "back", _lock_dorsal([pad_m, obelisk_box, halo_disc, rod_l, rod_r])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 12: `flesh_spliced_juggernaut` (`R: msh_mutant_biogel_cleaver`)
    # -------------------------------------------------------------------------------------------------------
    gid = f"vmt_{s}_juggernaut_vault_helm"
    dome_j = _tag_pbr(_spherical_skull_dome(f"{gid}_blast_dome", p_tread, f_brow=0.64, f_low=-0.09, ease=0.0185, crown_lift=0.0190), pattern="pylon/caution-legion-stencil", metallic=0.86, roughness=0.40)
    visor_j = _tag_pbr(_outside_in_faceplate(f"{gid}_slit_visor", p_tread, f_top=0.52, f_bot=-0.07, span_pi=0.48, clearance=0.0200, solid=True), metallic=0.86, roughness=0.40)
    horn_j = tube(f"{gid}_asym_graft_horn", [a + (b - a) * 0.68 + left * 0.070, a + (b - a) * 0.96 + left * 0.115 - bk * 0.05], [0.022, 0.006], p_osteo, n=10, rigid_joint="Head")
    _tag_pbr(horn_j, metallic=0.0, roughness=0.40)
    items.append(_vmt_compile(gid, "Welded Blast-Door Siege Helm & Asymmetric Osteoderm Horn-Graft", "head", [dome_j, visor_j, horn_j], covers_hair=True, covers_face=True))

    gid = f"vmt_{s}_juggernaut_tread_cuirass"
    cuir_j, ov_fn_j = pf.forged_cuirass(gid, p_tread, trim_paint=p_osteo, style="uruk_slab", z_top=core.TOP - 0.012, ease=0.025, plackart=True, rivets=True)
    _tag_pbr(cuir_j, pattern="pylon/caution-legion-stencil", metallic=0.86, roughness=0.40)
    slv_j = _tag_pbr(_tapered_sleeves(gid, p_flesh, ease=0.016, ease_end=0.0078))
    _pre_expand_trunk_for_sleeves(cuir_j, slv_j)
    ov_j = ov_fn_j(cuir_j)
    for op in _flat([ov_j]):
        op.paint["fabric"] = "armor.osteoderm.scute"
    _tag_pbr(ov_j, metallic=0.0, roughness=0.40)
    gor_j = _tag_pbr(_proud_shawl(f"{gid}_gorget", 0.108, p_tread, [cuir_j] + _flat([ov_j]), drop=0.086), metallic=0.86, roughness=0.40)
    belt_j = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_flesh, [cuir_j] + _flat([ov_j])))
    heart_j = _tag_pbr(_centerline_disc(f"{gid}_biogel_pump", core.WAIST - 0.008, 0.036, p_biogel, [cuir_j, belt_j]), emissive="#58e86c", emissive_energy=1.8, metallic=0.0, roughness=0.22)
    paul_j = _tag_pbr(pf.forged_pauldrons(gid, p_tread, trim_paint=p_osteo, lames=3, haute_piece=True, ease=0.026), metallic=0.86, roughness=0.40)
    items.append(_vmt_compile(gid, "Flesh-Spliced Vault Tread-Plate Cuirass & Osteoderm Plackart", "torso", [cuir_j, slv_j, ov_j, gor_j, belt_j, heart_j, paul_j]))

    gid = f"vmt_{s}_juggernaut_clamp_gauntlets"
    glv_j = pf.forged_plate_gauntlets(gid, p_tread, p_osteo, finger_paint=p_flesh, couter=True, f0=0.38)
    items.append(_vmt_compile(gid, "Hydraulic Salvage-Clamp & Bone-Spur Crusher Gauntlets", "gloves", glv_j))

    gid = f"vmt_{s}_juggernaut_plate_tassets"
    kilt_j = pf.forged_pteruges_skirt(gid, p_flesh, p_sludge_rag, metal_trim_paint=p_tread, z_bot=core.KNEE + 0.055, n_straps=14, with_tassets=True, tasset_paint=p_tread)
    items.append(_vmt_compile(gid, "Sutured Hide Apron & Vault Tread-Plate Siege Tassets", "legs", kilt_j, legged=True))

    gid = f"vmt_{s}_juggernaut_stanchion_sabatons"
    bt_j = pf.forged_greaves_and_sabatons(gid, p_tread, trim_paint=p_osteo, boot_leather_paint=p_flesh, poleyn=True, sabatons=True)
    items.append(_vmt_compile(gid, "Riveted Vault Tread-Plate Greaves & Stanchion Sabatons", "feet", bt_j))

    gid = f"vmt_{s}_juggernaut_reactor_hump"
    pad_j, pm_j = _dorsal_pad(gid, p_flesh, size=(0.20, 0.042, 0.24))
    hump_box, c_hb = _dorsal_box(f"{gid}_pump_chassis", pm_j, 0.0, 0.0, 0.21, 0.25, 0.085, p_tread, sink=0.003)
    hump_sac, _ = _mount_blob_on_pad(f"{gid}_graft_hump", pm_j, 0.06, 0.0, (0.16, 0.11, 0.12), p_biogel, sink=-0.042)
    _tag_pbr(hump_sac, emissive="#58e86c", emissive_energy=1.8, metallic=0.0, roughness=0.22)
    exhaust_l = _tag_pbr(tube(f"{gid}_exhaust_l", [c_hb + np.array([-0.08, 0.03, 0.08]), c_hb + np.array([-0.10, 0.05, 0.19])], 0.016, p_tread, n=10, rigid_joint="Spine2"), metallic=0.86, roughness=0.40)
    exhaust_r = _tag_pbr(tube(f"{gid}_exhaust_r", [c_hb + np.array([0.08, 0.03, 0.08]), c_hb + np.array([0.10, 0.05, 0.19])], 0.016, p_tread, n=10, rigid_joint="Spine2"), metallic=0.86, roughness=0.40)
    items.append(_vmt_compile(gid, "Grafted Biogel Pump-Hump & Twin Salvage Exhaust Stacks", "back", _lock_dorsal([pad_j, hump_box, hump_sac, exhaust_l, exhaust_r])))

    # =======================================================================================================
    # NET-NEW TIER 13: `tainted_ex_heir_pariah` (`R: etn_calling_tuning_stave`)
    # Metallic-skinned True Heir warped by the Call in shredded Lux celadon (#7da88b) & bronze-orange (#d87a38)
    # silk, fractured #6ff2ff cyan Calling visor, warped ancestor-disc halo, and Censorate `no:home` lead seal!
    # =======================================================================================================
    p_heir_celadon = P("vmt_heir_celadon", 0.04, [
        B("bottom", 0.0, 0.14, "vmt_circuit_maze", "vmt_heir_bronze_or", "vmt_heir_celadon_dk", 0.22),
    ], [
        PN(0.08, 0.92, "vmt_ancestor_damask", "vmt_heir_gold_tarn", "vmt_heir_celadon", 0.24),
    ], fabric="cloth.silk.shot")
    p_heir_bronze_silk = P("vmt_heir_bronze_or", 0.04, [
        B("bottom", 0.0, 0.14, "vmt_circuit_rank", "vmt_heir_gold_hi", "vmt_heir_celadon_dk", 0.22),
    ], [
        PN(0.08, 0.92, "vmt_circuit_maze", "vmt_heir_gold_tarn", "vmt_heir_bronze_or", 0.22),
    ], fabric="cloth.brocade.damask")
    p_heir_tarn_gold = P("vmt_heir_gold_tarn", 0.03, [
        B("bottom", 0.0, 0.10, "solid", "vmt_siho_iron"),
    ], fabric="metal.gold")
    p_siho_lead = P("vmt_siho_lead", 0.04, fabric="metal.tin.patchwork")
    p_siho_iron = P("vmt_siho_iron", 0.04, fabric="metal.iron")
    p_call_cyan = P("vmt_call_cyan", 0.01, fabric="glass.moonglass.leaded")
    p_heir_porc = P("vmt_heir_porcelain", 0.02, fabric="ceramic.mask.porcelain")

    gid = f"vmt_{s}_exheir_calling_visor"
    dome_eh = _tag_pbr(_spherical_skull_dome(f"{gid}_crown", p_heir_celadon, f_brow=0.68, f_low=-0.09, ease=0.0178, crown_lift=0.0185),
                       pattern="eternian/closed-eye-ancestor-damask")
    visor_eh = _outside_in_faceplate(f"{gid}_fractured_visor", p_call_cyan, f_top=0.66, f_bot=0.30, span_pi=0.44, clearance=0.0205, solid=True)
    visor_eh.custom_pbr_fn = _make_fractured_calling_visor_pbr_fn()
    # Warped asymmetrical tarnished-gold ancestor-disc halo bent behind cranium
    halo_eh_pts = [
        a + (b - a) * (0.68 + 0.38 * math.sin(th) + 0.05 * math.sin(3.0 * th))
        + left * (0.135 * math.cos(th) + 0.018 * math.cos(2.0 * th))
        + bk * (0.032 + 0.018 * math.sin(2.0 * th))
        for th in np.linspace(-0.08 * math.pi, 0.94 * math.pi, 14)
    ]
    halo_eh = _tag_pbr(tube(f"{gid}_warped_halo", halo_eh_pts, [0.012, 0.008], p_heir_tarn_gold, n=10, rigid_joint="Head"),
                       metallic=0.94, roughness=0.26)
    items.append(_vmt_compile(
        gid, "Fractured Cyan Calling-Visor & Warped Ancestor-Halo Diadem", "head",
        [dome_eh, visor_eh, halo_eh], covers_hair=True, covers_face=True,
    ))

    gid = f"vmt_{s}_exheir_shredded_silk"
    trunk_eh = _tag_pbr(torso_tube(
        f"{gid}_robe", core.TOP - 0.012, core.WAIST - 0.052, 0.021, p_heir_celadon, n=50, rows=20,
    ), pattern="eternian/closed-eye-ancestor-damask")
    # Torn forearm-cropped silk sleeves (`f_end=0.62`) so metallic gold/silver/bronze Heir forearms gleam!
    slv_eh = _tag_pbr(_tapered_sleeves(gid, p_heir_bronze_silk, ease=0.016, ease_end=0.0090, f_end=0.62),
                      pattern="eternian/circuit-maze")
    _pre_expand_trunk_for_sleeves(trunk_eh, slv_eh)
    shawl_eh = _tag_pbr(_proud_shawl(f"{gid}_bronze_stole", 0.112, p_heir_bronze_silk, [trunk_eh], drop=0.092, scallop=0.025),
                        pattern="eternian/circuit-maze-rank")
    chain_eh = _tag_pbr(_proud_crossed_sash(f"{gid}_censorate_chain", p_siho_iron, [trunk_eh, shawl_eh], width=0.050),
                        metallic=0.88, roughness=0.40)
    belt_eh = _tag_pbr(_proud_belt(f"{gid}_lead_girdle", core.WAIST + 0.022, core.WAIST - 0.036, p_heir_tarn_gold, [trunk_eh, chain_eh]),
                       metallic=0.90, roughness=0.28)
    # Sculpted Cast-Lead Censorate `si-hò` (`no:home` + `beware:danger`) Quarantine Seal Plaque on sternum!
    seal_eh = _chest_seal_plaque(f"{gid}_siho_plaque", core.CHEST + 0.006, 0.054, 0.038, p_siho_lead, [trunk_eh, shawl_eh, chain_eh])
    seal_eh.custom_pbr_fn = _make_siho_seal_pbr_fn(
        ["no:home", "beware:danger"], scheme="stone", mirror_x=False, with_medallion=True, cyan_cracks=True,
    )
    items.append(_vmt_compile(
        gid, "Shredded Celadon & Bronze-Orange Heir Silk w/ Censorate `si-hò` Lead Quarantine Brand", "torso",
        [trunk_eh, slv_eh, shawl_eh, chain_eh, belt_eh, seal_eh],
    ))

    gid = f"vmt_{s}_exheir_manacle_bracers"
    glv_eh = _sealed_gloves(gid, p_siho_lead, p_heir_porc, finger_paint=p_heir_tarn_gold, f0=0.66, ease=0.0155, claw_tips=True)
    _tag_pbr([pt for pt in glv_eh if "_finger_" in pt.name], emissive="#6ff2ff", emissive_energy=1.4)
    items.append(_vmt_compile(gid, "Snapped Censorate Lead Manacles & Call-Burned Heir Talons", "gloves", glv_eh))

    gid = f"vmt_{s}_exheir_tattered_hakama"
    kilt_eh = _tattered_kilt(gid, p_heir_bronze_silk, core.ANKLE + 0.09, flare=0.088, jagged=0.056)
    _tag_pbr(kilt_eh, pattern="eternian/circuit-maze")
    items.append(_vmt_compile(gid, "Shredded Bronze-Orange & Celadon Silk True-Heir Court Skirt", "legs", kilt_eh, legged=False))

    gid = f"vmt_{s}_exheir_corroded_calcei"
    bt_eh = _welt_boots(gid, p_siho_iron, p_heir_porc, cuff_paint=p_heir_tarn_gold, top=0.36, ease_top=0.0092)
    items.append(_vmt_compile(gid, "Ash-Crusted Porcelain & Tarnished-Gold Heir Court Boots", "feet", bt_eh))

    gid = f"vmt_{s}_exheir_quarantine_cangue"
    pad_eh, pm_eh = _dorsal_pad(gid, p_siho_iron, size=(0.19, 0.042, 0.23), host_torso=[trunk_eh, shawl_eh, chain_eh])
    dslab_eh = _dorsal_seal_slab(f"{gid}_back_brand", pm_eh, 0.088, 0.105, p_siho_lead, y_off=0.014)
    dslab_eh.custom_pbr_fn = _make_siho_seal_pbr_fn(
        ["no:home", "seal", "home"], scheme="garment_white", mirror_x=False, with_medallion=False, cyan_cracks=True,
    )
    warped_ring_eh = [
        pm_eh + np.array([0.145 * math.cos(th), 0.028, 0.05 + 0.145 * math.sin(th)])
        for th in np.linspace(0.05 * math.pi, 1.35 * math.pi, 15)
    ]
    dhalo_eh = _tag_pbr(tube(f"{gid}_broken_ancestor_ring", warped_ring_eh, [0.013, 0.009], p_heir_tarn_gold, n=10, rigid_joint="Spine2"),
                        metallic=0.94, roughness=0.26)
    fissure_orb = _tag_pbr(rosette(f"{gid}_call_node", pm_eh + np.array([0.0, 0.032, 0.09]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                                   0.030, p_call_cyan, n=14, thick=0.012, rigid_joint="Spine2"),
                           emissive="#6ff2ff", emissive_energy=2.5)
    items.append(_vmt_compile(gid, "Dorsal Censorate `no:home` Lead Seal-Board & Broken Ancestor Halo", "back",
                              [*pad_eh, *_lock_dorsal([dslab_eh, dhalo_eh, fissure_orb])]))

    # =======================================================================================================
    # NET-NEW TIER 14: `sealed_house_elder_ghoul` (`R: msh_mutant_rc6_starlight_censer_staff`)
    # `si-hò` lead-shuttered iron veil-cage helm, tarnished gold Goff fish-scale rags, `no:home` & `beware:danger` seals!
    # =======================================================================================================
    p_goff_fishscale = P("vmt_heir_gold_tarn", 0.04, [
        B("bottom", 0.0, 0.14, "vmt_fish_scale", "vmt_heir_celadon", "vmt_siho_iron", 0.24),
    ], [
        PN(0.06, 0.94, "vmt_fish_scale", "vmt_heir_gold_hi", "vmt_heir_gold_tarn", 0.26),
    ], fabric="armor.scale.squamata")

    gid = f"vmt_{s}_siho_veil_cage_helm"
    dome_sh = _tag_pbr(_spherical_skull_dome(f"{gid}_iron_bell", p_siho_iron, f_brow=0.64, f_low=-0.10, ease=0.0185, crown_lift=0.0195),
                       metallic=0.88, roughness=0.40)
    shutter_sh = _outside_in_faceplate(f"{gid}_lead_shutters", p_siho_lead, f_top=0.65, f_bot=-0.08, span_pi=0.50, clearance=0.0205, solid=True)
    shutter_sh.custom_pbr_fn = _make_siho_seal_pbr_fn(
        ["no:home", "seal", "home"], scheme="garment_white", mirror_x=True, shuttered_iron=True, cyan_cracks=True,
    )
    # Vertical iron cage bars flanking the shuttered veil-visor + padlock staple under chin
    bars_sh = []
    for sgn_b, tag_b in ((-1.0, "R"), (0.0, "C"), (1.0, "L")):
        az_b = sgn_b * 0.32
        d_b = math.cos(az_b) * fwd - math.sin(az_b) * left
        p_top_b = a + (b - a) * 0.66 + d_b * 0.132
        p_bot_b = a + (b - a) * (-0.06) + d_b * 0.126
        bars_sh.append(_tag_pbr(tube(f"{gid}_cage_bar_{tag_b}", [p_top_b, p_bot_b], 0.0065, p_siho_iron, n=8, rigid_joint="Head"),
                                metallic=0.90, roughness=0.38))
    items.append(_vmt_compile(
        gid, "Sealed-House (`si-hò`) Lead-Shuttered Iron Veil-Cage Helm", "head",
        [dome_sh, shutter_sh, *bars_sh], covers_hair=True, covers_face=True,
    ))

    gid = f"vmt_{s}_siho_fishscale_rags"
    trunk_sh = _tag_pbr(torso_tube(
        f"{gid}_scale_tunic", core.TOP - 0.012, core.WAIST - 0.052, 0.022, p_goff_fishscale, n=50, rows=20,
    ), pattern="eternian/fish-scale-court", metallic=0.84, roughness=0.34)
    slv_sh = _tag_pbr(_tapered_sleeves(gid, p_heir_celadon, ease=0.016, ease_end=0.0078),
                      pattern="eternian/fish-scale-court")
    _pre_expand_trunk_for_sleeves(trunk_sh, slv_sh)
    gor_sh = _tag_pbr(_proud_shawl(f"{gid}_iron_cangue_collar", 0.114, p_siho_iron, [trunk_sh], drop=0.090),
                      metallic=0.88, roughness=0.40)
    sa_sh = _tag_pbr(_proud_crossed_sash(f"{gid}_chain_a", p_siho_lead, [trunk_sh, gor_sh], flip_side=False, width=0.048, clearance=0.0098),
                     metallic=0.82, roughness=0.46)
    sb_sh = _tag_pbr(_proud_crossed_sash(f"{gid}_chain_b", p_siho_lead, [trunk_sh, gor_sh, sa_sh], flip_side=True, width=0.048, clearance=0.0112),
                     metallic=0.82, roughness=0.46)
    belt_sh = _tag_pbr(_proud_belt(f"{gid}_padlock_belt", core.WAIST + 0.024, core.WAIST - 0.038, p_siho_iron, [trunk_sh, sa_sh, sb_sh]),
                       metallic=0.88, roughness=0.40)
    plaque_sh = _chest_seal_plaque(f"{gid}_danger_gate_seal", core.CHEST + 0.004, 0.052, 0.036, p_siho_lead, [trunk_sh, gor_sh, sa_sh, sb_sh])
    plaque_sh.custom_pbr_fn = _make_siho_seal_pbr_fn(
        ["beware:danger", "no:home"], scheme="garment_gold", mirror_x=False, with_medallion=False, cyan_cracks=False,
    )
    items.append(_vmt_compile(
        gid, "Tarnished Gold Goff Fish-Scale Rags & `si-hò` Padlocked Containment Chains", "torso",
        [trunk_sh, slv_sh, gor_sh, sa_sh, sb_sh, belt_sh, plaque_sh],
    ))

    gid = f"vmt_{s}_siho_fishscale_claws"
    glv_sh = _sealed_gloves(gid, p_goff_fishscale, p_siho_iron, finger_paint=p_heir_tarn_gold, f0=0.42, ease=0.0160, claw_tips=True)
    items.append(_vmt_compile(gid, "Tarnished Goff Fish-Scale Vambraces & Elder Ghoul Claws", "gloves", glv_sh))

    gid = f"vmt_{s}_siho_fishscale_tatters"
    kilt_sh = _tattered_kilt(gid, p_goff_fishscale, core.KNEE + 0.02, flare=0.086, jagged=0.060)
    _tag_pbr(kilt_sh, pattern="eternian/fish-scale-court", metallic=0.78, roughness=0.36)
    items.append(_vmt_compile(gid, "Shredded Tarnished-Gold Goff Fish-Scale & Celadon Tatters", "legs", kilt_sh, legged=False))

    gid = f"vmt_{s}_siho_leaded_sabatons"
    bt_sh = pf.forged_greaves_and_sabatons(gid, p_siho_iron, trim_paint=p_heir_tarn_gold, boot_leather_paint=p_heir_celadon, poleyn=True, sabatons=True)
    items.append(_vmt_compile(gid, "Lead-Weighted Censorate Containment Greaves & Sabatons", "feet", bt_sh))

    gid = f"vmt_{s}_siho_shuttered_reliquary"
    pad_sh, pm_sh = _dorsal_pad(gid, p_siho_iron, size=(0.20, 0.044, 0.24), host_torso=[trunk_sh, gor_sh, sa_sh, sb_sh])
    door_sh = _dorsal_seal_slab(f"{gid}_sealed_wing_door", pm_sh, 0.095, 0.120, p_siho_iron, y_off=0.015)
    door_sh.custom_pbr_fn = _make_siho_seal_pbr_fn(
        ["no:home", "beware:danger"], scheme="stone", mirror_x=False, with_medallion=True, shuttered_iron=True, cyan_cracks=True,
    )
    items.append(_vmt_compile(gid, "Torn-Off `si-hò` Sealed-Wing Shuttered Iron Door & Quarantine Seal", "back",
                              [*pad_sh, *_lock_dorsal([door_sh])]))

    # =======================================================================================================
    # NET-NEW TIER 15: `valley_fourarm_graft_brute` (`mods: ["mod_arms_surgical"]`, `R: msh_mutant_biogel_cleaver`)
    # 4-Arm surgical cryo-tubing harness (`arms=4`), asymmetrical grafted reactor pauldron, dorsal 4-way cryo manifold!
    # =======================================================================================================
    p_cryo_ti = P("vmt_cryo_titanium", 0.02, [
        B("bottom", 0.0, 0.10, "solid", "vmt_vat_steel"),
    ], fabric="metal.steel.brushed")
    p_cryo_tube = P("vmt_call_cyan", 0.02, [
        B("top", 0.0, 0.10, "solid", "vmt_cryo_titanium"),
    ], fabric="armor.biogel.vat")

    gid = f"vmt_{s}_fourarm_cryo_dome"
    dome_4a = _tag_pbr(_spherical_skull_dome(f"{gid}_surgical_cap", p_cryo_ti, f_brow=0.65, f_low=-0.09, ease=0.0180, crown_lift=0.0185),
                       metallic=0.90, roughness=0.26)
    mask_4a = _tag_pbr(_outside_in_faceplate(f"{gid}_cryo_breather", p_tread, f_top=0.48, f_bot=-0.07, span_pi=0.46, clearance=0.0195, solid=True),
                       metallic=0.84, roughness=0.38)
    optic_4a = _tag_pbr(rosette(f"{gid}_cryo_optic_R", mask_4a.P[2, 8] + fwd * 0.004, fwd, left, 0.019, p_cryo_tube, n=12, thick=0.010, rigid_joint="Head"),
                        emissive="#6ff2ff", emissive_energy=2.4)
    items.append(_vmt_compile(gid, "Surgical Ceramic-Titanium Cranial Cap & Cryo-Intubation Breather", "head",
                              [dome_4a, mask_4a, optic_4a], covers_hair=True, covers_face=True))

    gid = f"vmt_{s}_fourarm_cryo_harness"
    wrap_4a = [torso_tube(f"{gid}_binder", core.CHEST + 0.056, core.CHEST - 0.056, 0.015, p_cryo_ti, n=48, rows=9)] if s == "f" else []
    sa_4a = _tag_pbr(_proud_crossed_sash(f"{gid}_cryo_hose_a", p_cryo_tube, wrap_4a, flip_side=False, width=0.056, clearance=0.0108, bare_trunk=True),
                     emissive="#6ff2ff", emissive_energy=1.6, metallic=0.0, roughness=0.20)
    sb_4a = _tag_pbr(_proud_crossed_sash(f"{gid}_biogel_hose_b", p_biogel, wrap_4a + [sa_4a], flip_side=True, width=0.054, clearance=0.0122, bare_trunk=True),
                     emissive="#58e86c", emissive_energy=1.5, metallic=0.0, roughness=0.22)
    gor_4a = _tag_pbr(_proud_shawl(f"{gid}_surgical_collar", 0.098, p_cryo_ti, wrap_4a + [sa_4a, sb_4a], drop=0.078),
                      metallic=0.92, roughness=0.26)
    belt_4a = _tag_pbr(_proud_belt(f"{gid}_rib_clamp_girdle", core.WAIST + 0.026, core.WAIST - 0.030, p_cryo_ti, wrap_4a + [sa_4a, sb_4a], bare_trunk=True),
                       metallic=0.90, roughness=0.28)
    valve_4a = _tag_pbr(_centerline_disc(f"{gid}_cryo_regulator", core.CHEST + 0.014, 0.034, p_cryo_tube, wrap_4a + [sa_4a, sb_4a, gor_4a]),
                        emissive="#6ff2ff", emissive_energy=2.3)
    # Asymmetrical Grafted Reactor Pauldron on `RightArm` (massive solidified reactor housing + glowing cryo core!)
    sh_r4 = J("RightArm")
    x_in4 = -max(0.106, abs(float(sh_r4[0])) - 0.056)
    x_out4 = -(abs(float(sh_r4[0])) + 0.052)
    z_sh4 = min(float(sh_r4[2]) + 0.022, core.TOP - 0.016)
    Q_p4 = np.zeros((7, 11, 3), dtype=np.float64)
    for ri, xv in enumerate(np.linspace(x_in4, x_out4, 7)):
        u_p = ri / 6.0
        az_p = z_sh4 + 0.044 * math.sin(math.pi * (0.16 + 0.74 * u_p)) - 0.010 * u_p
        for cj, yv in enumerate(np.linspace(-0.074, 0.074, 11)):
            vy = yv / 0.074
            Q_p4[ri, cj] = [xv, yv * (1.0 - 0.12 * u_p), az_p - 0.022 * (vy * vy)]
    pauldron_r4 = _tag_pbr(pf.solidify_plate_grid(
        f"{gid}_reactor_pauldron_R", Q_p4, p_cryo_ti,
        ref_origin=np.array([0.5 * (x_in4 + x_out4), 0.0, z_sh4 - 0.08]),
        thick=0.0052, rim_lip=0.0022, rigid_joint="RightArm", role="band", no_conform=True,
    ), metallic=0.92, roughness=0.26)
    p_rcore = Q_p4[3, 5] + np.array([-0.006, 0.0, 0.010])
    rcore_r4 = _tag_pbr(rosette(f"{gid}_pauldron_core_R", p_rcore, np.array([-0.45, 0.0, 0.89]), np.array([0.0, 1.0, 0.0]),
                                0.030, p_cryo_tube, n=14, thick=0.014, rigid_joint="RightArm"),
                        emissive="#6ff2ff", emissive_energy=2.6)
    rcore_r4.role = "band"
    rcore_r4.no_conform = True
    items.append(_vmt_compile(
        gid, "4-Arm Surgical Cryo-Tubing Harness & Asymmetrical Grafted Reactor Pauldron", "torso",
        [*wrap_4a, sa_4a, sb_4a, gor_4a, belt_4a, valve_4a, pauldron_r4, rcore_r4],
        open_torso=True, arms=4,
    ))

    gid = f"vmt_{s}_fourarm_surgical_clamps"
    glv_4a = _sealed_gloves(gid, p_cryo_ti, p_tread, finger_paint=p_cryo_ti, f0=0.42, ease=0.0165, claw_tips=True)
    items.append(_vmt_compile(gid, "Surgical Ceramic-Titanium & Cryo-Shunt Cleaver Gauntlets", "gloves", glv_4a))

    gid = f"vmt_{s}_fourarm_graft_kilt"
    kilt_4a = pf.forged_pteruges_skirt(gid, p_lead, p_sludge_rag, metal_trim_paint=p_cryo_ti, z_bot=core.KNEE + 0.050, n_straps=14, with_tassets=True, tasset_paint=p_cryo_ti)
    items.append(_vmt_compile(gid, "Cryo-Lab Restraint Breeches & Titanium Graft-Tassets", "legs", kilt_4a, legged=True))

    gid = f"vmt_{s}_fourarm_stanchion_boots"
    bt_4a = pf.forged_greaves_and_sabatons(gid, p_cryo_ti, trim_paint=p_tread, boot_leather_paint=p_lead, poleyn=True, sabatons=True)
    items.append(_vmt_compile(gid, "Surgical Stanchion Greaves & Titanium Clamp-Boots", "feet", bt_4a))

    gid = f"vmt_{s}_fourarm_cryo_manifold"
    pad_4a, pm_4a = _dorsal_pad(gid, p_cryo_ti, size=(0.20, 0.044, 0.24), host_torso=wrap_4a + [sa_4a, sb_4a, gor_4a])
    mbox_4a, cm_4a = _dorsal_box(f"{gid}_quad_manifold", pm_4a, 0.0, 0.0, 0.20, 0.24, 0.075, p_cryo_ti, sink=0.003)
    ctank_l, _ = _mount_blob_on_pad(f"{gid}_cryo_cyl_L", pm_4a, 0.01, -0.064, (0.070, 0.082, 0.20), p_cryo_tube, sink=-0.038)
    ctank_r, _ = _mount_blob_on_pad(f"{gid}_biogel_cyl_R", pm_4a, 0.01, 0.064, (0.070, 0.082, 0.20), p_biogel, sink=-0.038)
    _tag_pbr(ctank_l, emissive="#6ff2ff", emissive_energy=2.3)
    _tag_pbr(ctank_r, emissive="#58e86c", emissive_energy=2.1)
    hub_4a = _tag_pbr(rosette(f"{gid}_quad_valve", cm_4a + BACK_DIR * 0.040, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                              0.042, p_cryo_tube, n=14, thick=0.014, rigid_joint="Spine2"),
                      emissive="#6ff2ff", emissive_energy=2.4)
    items.append(_vmt_compile(gid, "Dorsal 4-Way Surgical Cryo-Manifold & Dual Coolant-Biogel Cylinders", "back",
                              [*pad_4a, *_lock_dorsal([mbox_4a, ctank_l, ctank_r, hub_4a])]))

    return items


# ===========================================================================================================
# 6. 15-TIER `peoples.json` OVERRIDE BUILDER (EXACT `Decimal("1.000000")` SHARE SUM!)
# ===========================================================================================================
VMT_15_TIERS: List[List[Any]] = [
    ["biogel_vat_brute",          0.08],
    ["spore_husk_shambler",       0.07],
    ["valley_feral_ghoul",        0.08],
    ["tethis_drowned_spawn",      0.06],
    ["call_starlight_zealot",     0.06],
    ["stilled_ground_touched",    0.06],
    ["rogue_ai_techcultist",      0.06],
    ["ordinator_sun_heretic",     0.05],
    ["vat_cleaver_abomination",   0.07],
    ["rad_glass_stalker",         0.06],
    ["monolith_chorus_thrall",    0.06],
    ["flesh_spliced_juggernaut",  0.06],
    ["tainted_ex_heir_pariah",    0.08],
    ["sealed_house_elder_ghoul",  0.08],
    ["valley_fourarm_graft_brute",0.07],
]


def _outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        # 1-8: Ported Legacy Tiers (`vmt_{s}_*` 1K PBR + UV2)
        "biogel_vat_brute": {
            "head":   f"vmt_{s}_vat_intubation_helm",
            "torso":  f"vmt_{s}_vat_graft_carapace",
            "gloves": f"vmt_{s}_vat_bone_clamps",
            "legs":   f"vmt_{s}_vat_shredded_kilt",
            "feet":   f"vmt_{s}_vat_ankle_irons",
            "back":   f"vmt_{s}_vat_spine_tank",
            "hold":   {"R": "msh_mutant_biogel_spine_lobber"},
        },
        "spore_husk_shambler": {
            "head":   f"vmt_{s}_spore_polypore_crown",
            "torso":  f"vmt_{s}_spore_mycelium_tunic",
            "gloves": f"vmt_{s}_spore_hyphae_claws",
            "legs":   f"vmt_{s}_spore_rotted_trousers",
            "feet":   f"vmt_{s}_spore_root_boots",
            "back":   f"vmt_{s}_spore_pustule_cluster",
        },
        "valley_feral_ghoul": {
            "head":   f"vmt_{s}_ghoul_bandage_goggles",
            "torso":  f"vmt_{s}_ghoul_rebar_harness",
            "gloves": f"vmt_{s}_ghoul_rag_talons",
            "legs":   f"vmt_{s}_ghoul_vault_tatters",
            "feet":   f"vmt_{s}_ghoul_foot_rags",
            "back":   f"vmt_{s}_ghoul_vent_brace",
        },
        "tethis_drowned_spawn": {
            "head":   f"vmt_{s}_drowned_barnacle_helm",
            "torso":  f"vmt_{s}_drowned_kelp_carapace",
            "gloves": f"vmt_{s}_drowned_coral_claws",
            "legs":   f"vmt_{s}_drowned_seaweed_kilt",
            "feet":   f"vmt_{s}_drowned_reef_sandals",
            "back":   f"vmt_{s}_drowned_ship_timber",
        },
        "call_starlight_zealot": {
            "head":   f"vmt_{s}_call_aerial_mask",
            "torso":  f"vmt_{s}_call_harmonic_robe",
            "gloves": f"vmt_{s}_call_wire_gloves",
            "legs":   f"vmt_{s}_call_indigo_trousers",
            "feet":   f"vmt_{s}_call_felt_boots",
            "back":   f"vmt_{s}_call_parabolic_dish",
            "hold":   {"R": "msh_mutant_rc6_starlight_censer_staff"},
        },
        "stilled_ground_touched": {
            "head":   f"vmt_{s}_stilled_calcified_veil",
            "torso":  f"vmt_{s}_stilled_shroud_tunic",
            "gloves": f"vmt_{s}_stilled_chalk_hands",
            "legs":   f"vmt_{s}_stilled_ash_leggings",
            "feet":   f"vmt_{s}_stilled_salt_boots",
            "back":   f"vmt_{s}_stilled_shard_spire",
        },
        "rogue_ai_techcultist": {
            "head":   f"vmt_{s}_techcult_cyclops_cowl",
            "torso":  f"vmt_{s}_techcult_bus_vestment",
            "gloves": f"vmt_{s}_techcult_datagloves",
            "legs":   f"vmt_{s}_techcult_conduit_pants",
            "feet":   f"vmt_{s}_techcult_crypt_boots",
            "back":   f"vmt_{s}_techcult_wire_halo_pack",
        },
        "ordinator_sun_heretic": {
            "head":   f"vmt_{s}_heretic_defaced_helm",
            "torso":  f"vmt_{s}_heretic_inverted_cuirass",
            "gloves": f"vmt_{s}_heretic_scorched_vambraces",
            "legs":   f"vmt_{s}_heretic_ash_trousers",
            "feet":   f"vmt_{s}_heretic_greave_boots",
            "back":   f"vmt_{s}_heretic_eclipse_icon",
        },
        # 9-12: Quality-Passed Native Expansion Tiers (`vmt_{s}_*`)
        "vat_cleaver_abomination": {
            "head":   f"vmt_{s}_cleaver_vat_crown",
            "torso":  f"vmt_{s}_cleaver_osteoderm_cuirass",
            "gloves": f"vmt_{s}_cleaver_bone_gauntlets",
            "legs":   f"vmt_{s}_cleaver_vat_tassets",
            "feet":   f"vmt_{s}_cleaver_shackle_greaves",
            "back":   f"vmt_{s}_cleaver_amniotic_reservoir",
            "hold":   {"R": "msh_mutant_biogel_cleaver"},
        },
        "rad_glass_stalker": {
            "head":   f"vmt_{s}_radglass_goggle_hood",
            "torso":  f"vmt_{s}_radglass_hazard_coat",
            "gloves": f"vmt_{s}_radglass_shard_bracers",
            "legs":   f"vmt_{s}_radglass_scorched_trews",
            "feet":   f"vmt_{s}_radglass_slag_boots",
            "back":   f"vmt_{s}_radglass_isotope_core",
            "hold":   {"R": "msh_mutant_biogel_spine_lobber"},
        },
        "monolith_chorus_thrall": {
            "head":   f"vmt_{s}_chorus_tuning_halo",
            "torso":  f"vmt_{s}_chorus_monolith_robe",
            "gloves": f"vmt_{s}_chorus_filament_gloves",
            "legs":   f"vmt_{s}_chorus_harmonic_skirt",
            "feet":   f"vmt_{s}_chorus_ash_boots",
            "back":   f"vmt_{s}_chorus_obelisk_shrine",
            "hold":   {"R": "msh_mutant_rc6_starlight_censer_staff"},
        },
        "flesh_spliced_juggernaut": {
            "head":   f"vmt_{s}_juggernaut_vault_helm",
            "torso":  f"vmt_{s}_juggernaut_tread_cuirass",
            "gloves": f"vmt_{s}_juggernaut_clamp_gauntlets",
            "legs":   f"vmt_{s}_juggernaut_plate_tassets",
            "feet":   f"vmt_{s}_juggernaut_stanchion_sabatons",
            "back":   f"vmt_{s}_juggernaut_reactor_hump",
            "hold":   {"R": "msh_mutant_biogel_cleaver"},
        },
        # 13-15: Net-New Tainted Ex-Heir, Sealed-House (`si-hò`) & 4-Arm Graft Tiers (`vmt_{s}_*`)
        "tainted_ex_heir_pariah": {
            "head":   f"vmt_{s}_exheir_calling_visor",
            "torso":  f"vmt_{s}_exheir_shredded_silk",
            "gloves": f"vmt_{s}_exheir_manacle_bracers",
            "legs":   f"vmt_{s}_exheir_tattered_hakama",
            "feet":   f"vmt_{s}_exheir_corroded_calcei",
            "back":   f"vmt_{s}_exheir_quarantine_cangue",
            "skin":   ["#d8b24c", "#b8943c", "#a8b2be", "#94683a"],
            "hold":   {"R": "etn_calling_tuning_stave"},
        },
        "sealed_house_elder_ghoul": {
            "head":   f"vmt_{s}_siho_veil_cage_helm",
            "torso":  f"vmt_{s}_siho_fishscale_rags",
            "gloves": f"vmt_{s}_siho_fishscale_claws",
            "legs":   f"vmt_{s}_siho_fishscale_tatters",
            "feet":   f"vmt_{s}_siho_leaded_sabatons",
            "back":   f"vmt_{s}_siho_shuttered_reliquary",
            "skin":   ["#9c8244", "#828a94", "#785834"],
            "hold":   {"R": "msh_mutant_rc6_starlight_censer_staff"},
        },
        "valley_fourarm_graft_brute": {
            "head":   f"vmt_{s}_fourarm_cryo_dome",
            "torso":  f"vmt_{s}_fourarm_cryo_harness",
            "gloves": f"vmt_{s}_fourarm_surgical_clamps",
            "legs":   f"vmt_{s}_fourarm_graft_kilt",
            "feet":   f"vmt_{s}_fourarm_stanchion_boots",
            "back":   f"vmt_{s}_fourarm_cryo_manifold",
            "mods":   ["mod_arms_surgical"],
            "hold":   {"R": "msh_mutant_biogel_cleaver"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_vm = copy.deepcopy(next(p for p in peoples_data if p["id"] == "valley_mutants"))
    base_vm["godot_native"] = True
    base_vm["note"] = (
        "100% Godot-native v2 (`vmt_*`, 15 symmetric M+F tiers = 180 pieces): Ancient's Valley ruin mutants, "
        "biogel vat-brutes, anomaly cultists, four-armed surgical cryo-graft brutes (`mod_arms_surgical`), and "
        "the Eternal State's darkest secret — metallic-skinned Tainted Ex-Heir Pariahs and Sealed-House (`si-hò`) "
        "Elder Ghouls warped by the Call in shredded celadon/bronze-orange silk, tarnished Goff fish-scale rags, "
        "fractured cyan Calling visors, and Censorate `no:home` / `beware:danger` lead quarantine brands."
    )
    base_vm["tiers"] = VMT_15_TIERS
    base_vm["tier_labels"].update({
        "vat_cleaver_abomination":   "Ruptured Bio-Vat Osteoderm Cleaver Abomination",
        "rad_glass_stalker":         "Ancient's Valley Vitrified Rad-Glass & Isotope Stalker",
        "monolith_chorus_thrall":    "Singing Monolith Resonance-Chorus Thrall",
        "flesh_spliced_juggernaut":  "Flesh-Spliced Tread-Plate & Osteoderm Juggernaut",
        "tainted_ex_heir_pariah":    "Call-Tainted Ex-Heir Pariah (Shredded Celadon Silk & `si-hò` Quarantine Seal)",
        "sealed_house_elder_ghoul":  "Sealed-House (`si-hò`) Elder Ghoul (Shuttered Iron Cage-Helm & Goff Fish-Scale Rags)",
        "valley_fourarm_graft_brute":"Four-Arm Surgical Cryo-Tubing & Reactor-Pauldron Graft Brute",
    })
    base_vm["outfits"] = {
        "male":   _outfits_for_sex("m"),
        "female": _outfits_for_sex("f"),
    }
    return base_vm


def _verify_zero_head_leaks(items: Sequence[Dict[str, Any]]) -> None:
    for it in items:
        gp = GODOT_CHAR_DIR / it["glb"]
        assert gp.exists(), f"Missing GLB {gp}"
        j, b = glbio.read_glb(gp.read_bytes())
        pr = j["meshes"][0]["primitives"][0]
        at = pr["attributes"]
        assert "TEXCOORD_1" in at, f"{it['id']} missing UV2 TEXCOORD_1!"
        if it["slot"] != "head" and j.get("skins"):
            jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in j["skins"][0]["joints"]]
            bad_j = [idx for idx, nm in enumerate(jnames) if nm == "Head" or nm.startswith("Head") or nm.startswith("face_")]
            if bad_j:
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                leaks = int((np.isin(JJ, bad_j) & (WW > 0)).any(axis=1).sum())
                assert leaks == 0, f"{it['id']} ({it['slot']}) has {leaks} Head/face_* leaked vertices!"


def main() -> None:
    t0 = time.perf_counter()
    with vmt_motif_scope():
        print("[valley_mutants_native] Compiling 90 mpfb_male Valley Mutant & Ex-Heir garments (15 tiers x 6 slots, vmt_m_*)...")
        set_body("mpfb_male")
        male_items = _port_legacy_8_tiers_for_sex("m") + build_valley_mutants_native_tiers_for_sex("m")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

        print("[valley_mutants_native] Compiling 90 mpfb_female Valley Mutant & Ex-Heir garments (15 tiers x 6 slots, vmt_f_*)...")
        set_body("mpfb_female")
        female_items = _port_legacy_8_tiers_for_sex("f") + build_valley_mutants_native_tiers_for_sex("f")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

    people_entry = _build_people_entry()
    dec_sum = sum(Decimal(str(w)) for _, w in people_entry["tiers"] if float(w) > 0.0)
    assert len(people_entry["tiers"]) == 15, f"Expected 15 tiers, got {len(people_entry['tiers'])}"
    assert dec_sum == Decimal("1.000000"), f"Tier shares sum to {dec_sum} != 1.000000!"
    assert len(male_items) == 90 and len(female_items) == 90, f"Expected 90M+90F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it for it in male_items}
    f_ids = {it["id"]: it for it in female_items}
    p_ids = {pr["id"] for pr in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for mf in (HERE / "out").glob("*_manifest.json"):
        try:
            for pr in json.loads(mf.read_text(encoding="utf-8")).get("props", []):
                p_ids.add(pr["id"])
        except Exception:
            pass
    # `etn_calling_tuning_stave` is authored in the parallel Eternian manifest
    p_ids.add("etn_calling_tuning_stave")

    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        assert len(people_entry["outfits"][sex_key]) == 15
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid]["slot"] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("vmt_"), f"Non-vmt garment {gid} in {sex_key}.{tid}.{sl}!"
            if tid == "valley_fourarm_graft_brute":
                assert "mod_arms_surgical" in outf.get("mods", []), f"{sex_key}.{tid} missing mod_arms_surgical!"
                assert id_map[outf["torso"]].get("arms") == 4, f"{outf['torso']} missing arms=4!"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in p_ids, f"Missing prop {pid} in {sex_key}.{tid}.{hk}"

    _verify_zero_head_leaks(male_items + female_items)

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="valley_mutants",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
