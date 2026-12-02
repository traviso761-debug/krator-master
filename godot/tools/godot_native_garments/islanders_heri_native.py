"""Godot-Native Ring Sea Islanders Hero Build — Heri, Exile King of Hetānini (`islanders_heri_native.py`).

Grounded in `LORE.md` (§§6.12, 9 — Hetānini, the exiled western Sikau Islander kingdom of Zey'danin),
`godot/data/characters/peoples.json` (`islanders`), `core/charactermodels/tools/garments/cultures/islanders.py`,
and the concept reference sheet (`media_1796032650493_3f3e0d4a.jpg`):

  - Preserves 100% of `islanders`'s existing 18 regional tiers & `male`/`female` outfits (`sum(positive) == 1.000000`)
    and appends `["heri_exile_king", 0.0]` (`"Heri · Exile King of Hetānini"`, `"type": "important_npc"`,
    `"region": "hetanini"`, `"godot_native": True`) strictly at the END of `islanders["tiers"]`.
  - Compiles symmetric `mpfb_male` (King Heri) + `mpfb_female` counterpart (`6M + 6F = 12` v2 1K PBR + `UV2` pieces):
      1. `head`   — `isl_{s}_heri_leviathan_crown`: Crimson-saffron-ivory striped `Kautoa Hinggi` headband tied in a
                    wide pleated crimson nape-bow, bleached sea-bull / leviathan frontal skull-bridge with glabella
                    nasal prong & wide swept dark keratin bull-horns (`42 cm` span!), hammered 24k gold & red-coral-eye
                    Ariki brow-diadem, scalloped golden sun-comb finial, embossed gold temple discs with cascading
                    gold/nacre coin-bead curtains, heavy gold hoop ear-discs, and sacred white lime-ash cheek stripes.
      2. `torso`  — `isl_{s}_heri_hinggi_pectoral`: `open_torso=True` (`0.0` `Head` bone weight, `z <= TOP - 0.014`),
                    wide burnished 24k gold concentric Ariki collar-pectoral ringed with graduated solar medallions &
                    gold bead fringe, bold asymmetric right-shoulder pleated `Kautoa Hinggi` royal *selendang* sash
                    sweeping to the front waist tuck, and sacred white `kowhaiwhai` wave & `+ + +` cross-tick markings.
      3. `gloves` — `isl_{s}_heri_gold_wristlets`: Twin wide hammered-gold cuff bracers set with large convex oval gold
                    bosses leaving Islander hands & fingers bare.
      4. `legs`   — `isl_{s}_heri_royal_malo`: `legged=False` snug athletic striped `Hinggi` hip-wrap, stepped right
                    under-panel with white nacre shell-bead fringe, narrow ankle-length pleated vertical-striped `Malo`
                    front banner (`cloth` simulated) with pointed golden chevron hem & coin-discs, plus white wave,
                    ring & cross-tick ceremonial thigh & shin markings on the exposed left leg.
      5. `feet`   — `isl_{s}_heri_shell_anklets`: Barefoot Islander woven `hinggi` & nacre shell royal ankle-cords
                    above the malleolus (`z = 0.092..0.134 m`), leaving feet, heels, and toes 100% bare.
      6. `back`   — `isl_{s}_heri_spine_totem_train`: Articulated 9-vertebra bleached Leviathan / whale-bone dorsal
                    spine-column (`Spine2`/`Spine1`/`Spine`) proud along the entire bare spine + solid royal madder-red
                    `Hinggi` waist-train (`cloth` simulated) edged with sculpted oval 24k gold disc-pendants.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/islanders_heri_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import (  # noqa: E402
    Part, J, L, R, set_body, spine_at, first_hit,
)
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, sleeve  # noqa: E402
from garments.types.headgear import head_landmarks_exact, horn  # noqa: E402
from garments.types.accoutrements import blob, tube, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


CULTURE_ID = "islanders"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. PALETTE & ON-DISK ISLANDER / NACRE / FRINGE 1K PBR PATTERN BINDINGS
# ===========================================================================================================
HERI_PALETTE_HEX: Dict[str, str] = {
    "heri_hinggi_crimson": "#a8261c",  # Royal Sumba/Hetānini madder-mangrove crimson
    "heri_hinggi_deep":    "#5e120e",  # Deep shadowed pleated crimson fold
    "heri_train_crimson":  "#821b14",  # Solid deep madder-crimson inner/outer dorsal train
    "heri_saffron_gold":   "#e5a426",  # Warm turmeric-saffron pandan stripe
    "heri_charcoal_warp":  "#1b1718",  # Charred ironwood & deep indigo warp guard
    "heri_ikat_ivory":     "#f4eee2",  # Bleached moon-ivory ikat dot-stripe
    "heri_ariki_gold":     "#f0b628",  # Rich warm burnished 24k Ariki solar gold (zero green cast!)
    "heri_antique_gold":   "#9e6a14",  # Deep warm bronze-gold chased recess
    "heri_coral_eye":      "#c41914",  # Polished crimson sea-coral cabochon eye
    "heri_leviathan_bone": "#e6d4ca",  # Bleached warm ivory-pink sea-bull skull & whale vertebrae
    "heri_bone_shadow":    "#b3968a",  # Weathered vertebral fossa & suture shadow
    "heri_keratin_horn":   "#1f1a1b",  # Dark polished sea-bull keratin horn
    "heri_lime_ash":       "#f7f4ee",  # Sacred coral-lime & white ash ceremonial markings
    "heri_nacre_pearl":    "#f2efe8",  # Iridescent Ring Sea mother-of-pearl shell
    "heri_coir_cord":      "#785030",  # Braided coconut-coir binding cord
}

REQUIRED_PATTERNS: List[str] = [
    "islander/hinggi",
    "islander/kautoa-hinggi-ikat",
    "islander/hukoa-tapa-bark",
    "islander/kowhaiwhai",
    "islander/tapa",
    "islander/weave",
    "islander/mat-diamond",
    "islander/medallion-moon",
    "nacre/banded-trim",
    "nacre/pearl-mosaic",
    "nacre/shell-inlay",
    "common/trim-bead-fringe",
    "common/trim-feather-fringe",
]

_TEX_LIN_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 1024:
        with open(rp, "rb") as f:
            if f.read(32).startswith(b"version https://git-lfs"):
                return None
        return rp
    return None


def verify_required_patterns() -> None:
    for rel in REQUIRED_PATTERNS:
        pdir = PATTERNS_ROOT / rel
        ap = _lfs_real(pdir / "albedo.jpg") or _lfs_real(pdir / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing required Islander/Nacre pattern sheet: {pdir}")


def _load_pat_lin(rel: str, W: int, H: int) -> np.ndarray:
    if rel not in _TEX_LIN_CACHE:
        pdir = PATTERNS_ROOT / rel
        ap = _lfs_real(pdir / "albedo.jpg") or _lfs_real(pdir / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _TEX_LIN_CACHE[rel] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _TEX_LIN_CACHE[rel]
    sh, sw = src.shape[:2]
    yy = (np.linspace(0.0, 1.0, max(1, H), endpoint=False) * sh).astype(int) % sh
    xx = (np.linspace(0.0, 1.0, max(1, W), endpoint=False) * sw).astype(int) % sw
    return src[np.ix_(yy, xx)].astype(np.float64)


def _synth_hinggi_stripe(W: int, H: int, vertical: bool = False, n_bands: int = 5) -> np.ndarray:
    """Exact Hetānini / Kautoa royal striped `Hinggi` weave from `media_1796032650493_3f3e0d4a.jpg`:
    bold crimson bands with central ivory ikat dot-ticks, bright saffron-gold stripes, charcoal-indigo
    warp guards, and ivory pin-stripes, blended with on-disk `islander/kautoa-hinggi-ikat` grain!"""
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / max(W, 1)
    v = (yy + 0.5) / max(H, 1)
    across = u if vertical else v
    along = v if vertical else u

    crim = np.asarray(C["heri_hinggi_crimson"], dtype=np.float64)
    deep = np.asarray(C["heri_hinggi_deep"], dtype=np.float64)
    saff = np.asarray(C["heri_saffron_gold"], dtype=np.float64)
    char = np.asarray(C["heri_charcoal_warp"], dtype=np.float64)
    ivor = np.asarray(C["heri_ikat_ivory"], dtype=np.float64)

    cyc = (across * float(n_bands)) % 1.0
    ikat_jit = 0.009 * np.sin(along * 2.0 * math.pi * 28.0)
    cs = (cyc + ikat_jit) % 1.0

    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = crim
    img[(cs >= 0.52) & (cs < 0.58)] = char
    img[(cs >= 0.58) & (cs < 0.78)] = saff
    img[(cs >= 0.78) & (cs < 0.84)] = char
    img[(cs >= 0.84) & (cs < 0.92)] = ivor
    img[cs >= 0.92] = deep

    # Crisp white/ivory warp-ikat dots running down the center of each crimson band
    dot_d_across = (cs - 0.26) / 0.068
    n_dots = max(14.0, round(32.0 * (H / max(W, 1) if vertical else W / max(H, 1))))
    dot_phase = ((along * n_dots) % 1.0) - 0.5
    dot_r = np.hypot(dot_d_across, dot_phase / 0.26)
    dot_w = np.clip(1.0 - (dot_r - 0.55) / 0.35, 0.0, 1.0)
    img = img * (1.0 - dot_w[..., None]) + ivor[None, None, :] * dot_w[..., None]

    pat_ikat = _load_pat_lin("islander/kautoa-hinggi-ikat", W, H)
    pat_hing = _load_pat_lin("islander/hinggi", W, H)
    pat_mix = 0.55 * pat_ikat + 0.45 * pat_hing
    lum = 0.299 * pat_mix[..., 0] + 0.587 * pat_mix[..., 1] + 0.114 * pat_mix[..., 2]
    grain = np.clip(0.86 + 0.28 * (lum - float(lum.mean())) / max(float(lum.std()), 0.05) * 0.16, 0.76, 1.22)
    return np.clip(img * grain[..., None] * 0.88 + pat_mix * 0.12, 0.0, 1.0)


def _synth_solid_crimson_train(W: int, H: int) -> np.ndarray:
    """Rich solid madder-crimson woven royal `Hinggi` train with subtle woven border selvedges & 24k gold oval hem medallions!"""
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / max(W, 1)
    v = (yy + 0.5) / max(H, 1)
    crim = np.asarray(C["heri_train_crimson"], dtype=np.float64)
    deep = np.asarray(C["heri_hinggi_deep"], dtype=np.float64)
    gold = np.asarray(C["heri_ariki_gold"], dtype=np.float64)
    anti = np.asarray(C["heri_antique_gold"], dtype=np.float64)

    pat = _load_pat_lin("islander/tapa", W, H)
    lum = 0.299 * pat[..., 0] + 0.587 * pat[..., 1] + 0.114 * pat[..., 2]
    weave_mod = np.clip(0.88 + 0.24 * (lum - float(lum.mean())), 0.74, 1.18)
    fold_shade = 0.86 + 0.18 * np.cos(u * 2.0 * math.pi * 6.0)
    img = crim[None, None, :] * (weave_mod * fold_shade)[..., None]

    # Subtle golden side selvedges
    side_gold = (u < 0.028) | (u > 0.972)
    side_guard = ((u >= 0.028) & (u < 0.042)) | ((u <= 0.972) & (u > 0.958))
    img[side_gold] = gold
    img[side_guard] = deep

    # Bottom 9 oval golden leaf-pendants (`v >= 0.88`)
    ou = ((u * 9.0) % 1.0) - 0.5
    ov = (v - 0.94) / 0.055
    r_ov = np.hypot(ou / 0.38, ov)
    in_oval = (v >= 0.875) & (r_ov <= 1.0)
    oval_rim = (v >= 0.875) & (r_ov > 0.78) & (r_ov <= 1.0)
    img[in_oval] = gold
    img[oval_rim] = anti
    return np.clip(img, 0.0, 1.0)


def _heri_custom_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    if base == "heri_stripe_h":
        return _synth_hinggi_stripe(W, H, vertical=False, n_bands=4)
    if base == "heri_stripe_bow":
        return _synth_hinggi_stripe(W, H, vertical=True, n_bands=4)
    if base == "heri_stripe_v":
        return _synth_hinggi_stripe(W, H, vertical=True, n_bands=5)
    if base == "heri_malo_v":
        return _synth_hinggi_stripe(W, H, vertical=True, n_bands=4)
    if base == "heri_train_solid":
        return _synth_solid_crimson_train(W, H)
    if base == "heri_bone_suture":
        pat = _load_pat_lin("nacre/shell-inlay", W, H)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        bone = np.asarray(C["heri_leviathan_bone"], dtype=np.float64)
        shad = np.asarray(C["heri_bone_shadow"], dtype=np.float64)
        flute = 0.5 + 0.5 * np.cos(u * 2.0 * math.pi * 5.0)
        fossa = np.exp(-(((v - 0.5) / 0.26) ** 2)) * 0.32
        base_c = bone[None, None, :] * (1.0 - fossa[..., None] * 0.50) + shad[None, None, :] * (fossa[..., None] * 0.50)
        base_c *= (0.93 + 0.09 * flute[..., None])
        return np.clip(0.82 * base_c + 0.18 * pat, 0.0, 1.0)
    return None


def _build_lime_tattoo_virtual_patterns() -> Dict[str, Dict[str, Any]]:
    """Crisp `512x512` RGBA virtual PBR pattern sheets for Heri's sacred white coral-lime markings
    with bold, continuous stroke widths that survive mipmapping and 8-bit PNG quantization cleanly!"""
    S = 512
    kw = gnat.load_pattern_pbr("islander/kowhaiwhai", size=S)
    nrm_base = kw["normal_xyz"] if kw is not None else np.dstack([np.zeros((S, S), np.float32), np.zeros((S, S), np.float32), np.ones((S, S), np.float32)])
    lime_rgb = np.asarray(gnat.srgb_hex_to_lin(HERI_PALETTE_HEX["heri_lime_ash"]), dtype=np.float32)

    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    u = (xx + 0.5) / S
    v = (yy + 0.5) / S

    def _pack_virtual(alpha_mask: np.ndarray) -> Dict[str, Any]:
        a = np.clip(alpha_mask, 0.0, 1.0).astype(np.float32)
        # Keep strictly zero margin around all 4 UV borders (`3%` border pad) so bilinear UV wrap NEVER creates stray edge flecks!
        border_ok = (u >= 0.03) & (u <= 0.97) & (v >= 0.05) & (v <= 0.95)
        a *= border_ok.astype(np.float32)
        chalk = 0.94 + 0.06 * np.sin(u * 80.0) * np.cos(v * 74.0)
        alb = np.clip(lime_rgb[None, None, :] * chalk[..., None], 0.0, 1.0).astype(np.float32)
        h_nrm = gnat._sobel_height_to_normal(a * 0.30, 1.5)
        nrm = gnat._blend_rnm(h_nrm, nrm_base, 0.28).astype(np.float32)
        rgh = np.full((S, S), 0.85, dtype=np.float32)
        return {"albedo_lin": alb, "normal_xyz": nrm, "roughness": rgh, "alpha": a}

    # 1) Cheek Markings: 3 vertical white stripes + outer lateral tick-dots
    v_fade = np.clip(np.sin(np.pi * np.clip(v, 0.05, 0.95)) ** 0.40, 0.0, 1.0)
    s1 = np.exp(-(((u - 0.34) / 0.032) ** 2))
    s2 = np.exp(-(((u - 0.50) / 0.034) ** 2))
    s3 = np.exp(-(((u - 0.66) / 0.032) ** 2))
    tv = ((v * 16.0) % 1.0) - 0.5
    tick_y = np.exp(-((tv / 0.20) ** 2))
    t_left = np.exp(-(((u - 0.20) / 0.052) ** 2)) * tick_y
    t_right = np.exp(-(((u - 0.80) / 0.052) ** 2)) * tick_y
    a_cheek = np.maximum.reduce([s1, s2, s3, t_left, t_right]) * v_fade

    # 2) Body Markings (`_heri/body_lime`): bold Polynesian double-wave + dotted line + `+ + +` cross-ticks
    wave = 0.088 * np.sin(u * 2.0 * math.pi * 2.5)
    vc = v - wave
    w_line1 = np.exp(-(((vc - 0.38) / 0.030) ** 2))
    w_line2 = np.exp(-(((vc - 0.50) / 0.030) ** 2))
    du_dot = ((u * 22.0) % 1.0) - 0.5
    dv_dot = (vc - 0.26) / 0.032
    dots_up = np.exp(-(du_dot * du_dot / 0.095 + dv_dot * dv_dot))
    cu_p = ((u * 12.0) % 1.0) - 0.5
    cv_p = (vc - 0.66) * 11.0
    plus_h = (np.abs(cu_p) < 0.28) & (np.abs(cv_p) < 0.105)
    plus_v = (np.abs(cu_p) < 0.105) & (np.abs(cv_p) < 0.28)
    plus_mask = (plus_h | plus_v).astype(np.float32)
    a_body = np.maximum.reduce([w_line1, w_line2, dots_up, plus_mask])

    # 3) Leg Markings (`_heri/leg_lime`): bold sweeping V-waves + open `o o o o` circles + `+ + +` ticks
    vw = 0.105 * np.cos((u - 0.5) * 2.0 * math.pi * 2.0)
    vl = v - vw
    lw1 = np.exp(-(((vl - 0.26) / 0.028) ** 2))
    lw2 = np.exp(-(((vl - 0.36) / 0.026) ** 2))
    ru = ((u * 10.0) % 1.0) - 0.5
    rv = (vl - 0.51) * 10.0
    rad_o = np.hypot(ru, rv)
    rings_o = np.exp(-(((rad_o - 0.25) / 0.085) ** 2))
    lw3 = np.exp(-(((vl - 0.66) / 0.028) ** 2))
    cu_l = ((u * 12.0) % 1.0) - 0.5
    cv_l = (vl - 0.79) * 11.0
    plus_leg = (((np.abs(cu_l) < 0.27) & (np.abs(cv_l) < 0.105)) | ((np.abs(cu_l) < 0.105) & (np.abs(cv_l) < 0.27))).astype(np.float32)
    a_leg = np.maximum.reduce([lw1, lw2, rings_o, lw3, plus_leg])

    return {
        "_heri/cheek_lime": _pack_virtual(a_cheek),
        "_heri/body_lime":  _pack_virtual(a_body),
        "_heri/leg_lime":   _pack_virtual(a_leg),
    }


@contextmanager
def heri_motif_scope():
    verify_required_patterns()
    gnat.register_palette(HERI_PALETTE_HEX)
    orig_motif = paint_mod.motif
    virt = _build_lime_tattoo_virtual_patterns()
    injected_keys: List[str] = []
    for vk, vdata in virt.items():
        for sz in (256, 512, 1024):
            ck = f"{vk}@{sz}"
            gnat._PATTERN_PBR_CACHE[ck] = vdata
            injected_keys.append(ck)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        res = _heri_custom_motif(style, w, h, fg, bg, aspect=aspect)
        if res is not None:
            return res
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for ck in injected_keys:
            gnat._PATTERN_PBR_CACHE.pop(ck, None)


def _tag_pbr(part_or_list: Any, **kwargs: Any) -> Any:
    if isinstance(part_or_list, (list, tuple)):
        for x in part_or_list:
            _tag_pbr(x, **kwargs)
        return part_or_list
    if part_or_list is not None:
        cur = getattr(part_or_list, "pbr", None) or {}
        cur.update(kwargs)
        part_or_list.pbr = cur
    return part_or_list


# ===========================================================================================================
# 2. GEOMETRY, SKIN-CONFORMANCE & POST-COMPILE RIG / TEXTURE SANITIZERS
# ===========================================================================================================

def _bare_body_cloud(z_lo: float, z_hi: float, x_lim: float = 0.45) -> np.ndarray:
    CO = core.CO
    TRIS = core.BT
    v_m = (CO[:, 2] >= z_lo) & (CO[:, 2] <= z_hi) & (np.abs(CO[:, 0]) <= x_lim)
    t_m = v_m[TRIS].all(axis=1)
    if not t_m.any():
        return CO[v_m]
    sub_t = TRIS[t_m]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_m],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
        0.6 * va + 0.2 * vb + 0.2 * vc,
        0.2 * va + 0.6 * vb + 0.2 * vc,
        0.2 * va + 0.2 * vb + 0.6 * vc,
    ])


def _dense_surface_pts(host_parts: Sequence[Any]) -> Optional[np.ndarray]:
    chunks = []
    for hp in host_parts:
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
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            Pr = 0.5 * (Pw[:-1] + Pw[1:])
            chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _skin_flush_patch_cyl(
    name: str,
    z_top: float,
    z_bot: float,
    ang0: float,
    ang1: float,
    rows: int,
    cols: int,
    paint: Any,
    virt_pat: str,
    offset_m: float = 0.0028,
    rep_u: float = 1.0,
    rep_v: float = 1.0,
) -> Part:
    """Build a `+2.8 mm` proud skin-conformed cutout tattoo patch so curved muscle bellies NEVER clip lines!"""
    pts_b = _bare_body_cloud(min(z_bot, z_top) - 0.04, max(z_bot, z_top) + 0.04, x_lim=0.28)
    tree = cKDTree(pts_b)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    zs = np.linspace(z_top, z_bot, rows)
    angs = np.linspace(ang0, ang1, cols)
    for r_i, pz in enumerate(zs):
        pz_safe = min(float(pz), core.TOP - 0.016)
        c_ax = spine_at(max(pz_safe, core.CROTCH))
        for c_i, an in enumerate(angs):
            d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
            ro = np.array([c_ax[0], c_ax[1], pz_safe], dtype=np.float64) + d_xy * 0.32
            hit = first_hit(ro, -d_xy, maxd=0.30, bvh=core.BVH_T)
            if hit is not None and 0.03 < float(hit) < 0.28:
                p_skin = ro - d_xy * float(hit)
            else:
                _, idx = tree.query(np.array([c_ax[0] + d_xy[0] * 0.14, c_ax[1] + d_xy[1] * 0.12, pz_safe]))
                p_skin = pts_b[int(idx)].copy()
            # Ensure local neighborhood triangle chord clearance as well!
            d_nb, i_nb = tree.query(p_skin, k=16)
            nb = pts_b[np.atleast_1d(i_nb)[np.atleast_1d(d_nb) <= 0.024]]
            r_req = float(np.hypot(p_skin[0] - c_ax[0], p_skin[1] - c_ax[1]))
            if len(nb):
                r_req = max(r_req, float(((nb[:, :2] - c_ax[:2][None, :]) @ d_xy[:2]).max()))
            Q[r_i, c_i] = np.array([c_ax[0], c_ax[1], pz_safe]) + d_xy * (r_req + offset_m)

    pt = Part(name, Q, False, ["body"] * rows, paint, role="accessory")
    pt.no_conform = True
    pt.slit_ok = True
    _tag_pbr(
        pt,
        pattern=virt_pat,
        allow_cutout=True,
        alpha_cut=0.44,
        pat_albedo_mix=0.98,
        pat_normal_mix=0.25,
        pat_rep_u=rep_u,
        pat_rep_v=rep_v,
        roughness=0.85,
        metallic=0.0,
        disable_auto_band_metal=True,
    )
    return pt


def _skin_flush_limb_band(
    name: str,
    p_start: np.ndarray,
    p_end: np.ndarray,
    ang0: float,
    ang1: float,
    rows: int,
    cols: int,
    paint: Any,
    virt_pat: str,
    bvh: Any,
    side_char: str,
    is_arm: bool = False,
    offset_m: float = 0.0028,
    rep_u: float = 1.0,
) -> Part:
    """Build a `+2.8 mm` proud cutout tattoo band around an arm or leg so muscle chord curvature never occludes strokes!"""
    ax_v = p_end - p_start
    ax_l = max(float(np.linalg.norm(ax_v)), 1e-6)
    u_ax = ax_v / ax_l
    ref = np.array([0.0, 1.0, 0.0]) if abs(float(u_ax[1])) < 0.85 else np.array([1.0, 0.0, 0.0])
    e1 = np.cross(u_ax, ref)
    e1 /= max(float(np.linalg.norm(e1)), 1e-6)
    e2 = np.cross(u_ax, e1)
    e2 /= max(float(np.linalg.norm(e2)), 1e-6)

    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for r_i in range(rows):
        t = r_i / float(max(rows - 1, 1))
        c_pt = p_start + ax_v * t
        for c_i in range(cols):
            an = ang0 + (ang1 - ang0) * (c_i / float(max(cols - 1, 1)))
            d_rad = e1 * math.cos(an) + e2 * math.sin(an)
            ro = c_pt + d_rad * 0.22
            hit = first_hit(ro, -d_rad, maxd=0.20, bvh=bvh)
            r_skin = (0.22 - float(hit)) if (hit is not None and 0.02 < float(hit) < 0.205) else 0.065
            p_pt = c_pt + d_rad * (r_skin + offset_m)
            if p_pt[2] > core.TOP - 0.016:
                p_pt[2] = core.TOP - 0.016
            Q[r_i, c_i] = p_pt

    pt = Part(name, Q, False, ["body"] * rows, paint, role="accessory", side=side_char)
    pt.is_arm = is_arm
    pt.no_conform = True
    _tag_pbr(
        pt,
        pattern=virt_pat,
        allow_cutout=True,
        alpha_cut=0.44,
        pat_albedo_mix=0.98,
        pat_normal_mix=0.25,
        pat_rep_u=rep_u,
        pat_rep_v=1.0,
        roughness=0.85,
        metallic=0.0,
        disable_auto_band_metal=True,
    )
    return pt


def _sanitize_and_slim_heri_glb(glb_path: Path, slot: str) -> Tuple[float, float]:
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    # 1. Verify & zero `Head` bone weight on all non-`head` slots (strip `mixamorig:` prefix!)
    sk_nodes = j["skins"][0]["joints"]
    j_names = [
        j["nodes"][ni].get("name", "").removeprefix("mixamorig:").removeprefix("mixamorig_")
        for ni in sk_nodes
    ]
    head_idx_set = {i for i, nm in enumerate(j_names) if nm == "Head" or nm.startswith("Head")}
    spine2_idx = j_names.index("Spine2") if "Spine2" in j_names else 0

    JJ = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int32)
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32)
    if w_acc.get("normalized") and w_acc.get("componentType") == 5121 and float(WW_raw.max()) > 1.5:
        WW = WW_raw / 255.0
    else:
        WW = WW_raw.copy()

    if slot != "head" and head_idx_set:
        dirty_w = False
        for vi in range(len(JJ)):
            has_h = any(int(JJ[vi, s_k]) in head_idx_set and float(WW[vi, s_k]) > 0.0 for s_k in range(4))
            if has_h:
                dirty_w = True
                merged: Dict[int, float] = {}
                for s_k in range(4):
                    ji = int(JJ[vi, s_k])
                    wt = float(WW[vi, s_k])
                    if wt <= 0.0:
                        continue
                    dst_j = spine2_idx if ji in head_idx_set else ji
                    merged[dst_j] = merged.get(dst_j, 0.0) + wt
                if not merged:
                    merged[spine2_idx] = 1.0
                top4 = sorted(merged.items(), key=lambda kv: -kv[1])[:4]
                JJ[vi] = 0
                WW[vi] = 0.0
                tot = sum(v for _, v in top4)
                for s_k, (ji, wt) in enumerate(top4):
                    JJ[vi, s_k] = ji
                    WW[vi, s_k] = wt / max(tot, 1e-6)
        if dirty_w:
            j_acc = j["accessors"][at["JOINTS_0"]]
            j_dtype = np.uint16 if j_acc["componentType"] == 5123 else np.uint8
            bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ.astype(j_dtype)).tobytes()

            W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
            diff_w = 255 - W_i.sum(axis=1)
            max_col = np.argmax(W_i, axis=1)
            W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
            w_acc["componentType"] = 5121
            w_acc["normalized"] = True
            j["bufferViews"][w_acc["bufferView"]].pop("byteStride", None)
            bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    # 1b. On `feet` slot, bind upper-leg tattoo vertices (`y > knee_y`) 100% to `LeftUpLeg` so knee bend never lifts thigh tattoos!
    if slot == "feet" and "LeftUpLeg" in j_names and "LeftLeg" in j_names:
        P_pos = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
        lu_i = j_names.index("LeftUpLeg")
        ll_i = j_names.index("LeftLeg")
        y_knee_gl = float(J("LeftLeg")[2])  # garment Z == glTF Y!
        dirty_ft = False
        for vi in range(len(P_pos)):
            py = float(P_pos[vi, 1])
            if py > y_knee_gl - 0.025:
                dirty_ft = True
                t_up = float(np.clip((py - (y_knee_gl - 0.025)) / 0.055, 0.0, 1.0))
                JJ[vi] = [lu_i, ll_i, 0, 0]
                WW[vi] = [t_up, 1.0 - t_up, 0.0, 0.0]
        if dirty_ft:
            j_acc = j["accessors"][at["JOINTS_0"]]
            j_dtype = np.uint16 if j_acc["componentType"] == 5123 else np.uint8
            bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ.astype(j_dtype)).tobytes()
            W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
            diff_w = 255 - W_i.sum(axis=1)
            max_col = np.argmax(W_i, axis=1)
            W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
            w_acc["componentType"] = 5121
            w_acc["normalized"] = True
            j["bufferViews"][w_acc["bufferView"]].pop("byteStride", None)
            bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    max_head_w = 0.0
    if head_idx_set:
        for s_k in range(4):
            mask_h = np.isin(JJ[:, s_k], list(head_idx_set))
            if mask_h.any():
                max_head_w = max(max_head_w, float(WW[mask_h, s_k].max()))

    # 2. Slim RGBA PNG cutout textures (preserving vertical texel resolution `H=768` for crisp horizontal tattoo waves!)
    has_png_cutout = any(im_m.get("mimeType") == "image/png" for im_m in j.get("images", []))
    for im_meta in j.get("images", []):
        nm_im = str(im_meta.get("name", ""))
        if im_meta.get("mimeType") == "image/png":
            ibv = im_meta["bufferView"]
            raw_png = bv_blobs[ibv]
            if len(raw_png) > 90000:
                im_rgba = Image.open(io.BytesIO(raw_png)).convert("RGBA")
                target_sz = (512, 768)
                rgb_s = im_rgba.convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.55)).resize(target_sz, Image.LANCZOS)
                alp_s = im_rgba.getchannel("A").resize(target_sz, Image.BILINEAR)
                alp_np = (np.asarray(alp_s, dtype=np.float32) >= 108.0).astype(np.uint8) * 255
                merged_rgba = Image.merge("RGBA", (*rgb_s.split(), Image.fromarray(alp_np, "L")))
                quant = merged_rgba.quantize(colors=96, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
                buf = io.BytesIO()
                quant.save(buf, "PNG", optimize=True)
                if len(buf.getvalue()) < len(raw_png):
                    bv_blobs[ibv] = buf.getvalue()
        elif im_meta.get("mimeType") == "image/jpeg" and nm_im.endswith("_normal") and (has_png_cutout or len(bv_blobs[im_meta["bufferView"]]) > 95000):
            ibv = im_meta["bufferView"]
            raw_jpg = bv_blobs[ibv]
            im_n = Image.open(io.BytesIO(raw_jpg)).convert("RGB").resize((512, 512), Image.LANCZOS)
            buf_n = io.BytesIO()
            im_n.save(buf_n, "JPEG", quality=78, subsampling=2, optimize=True)
            if len(buf_n.getvalue()) < len(raw_jpg):
                bv_blobs[ibv] = buf_n.getvalue()

    buf_parts, off = [], 0
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        data = bv_blobs[k_bv]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        v_bv["byteOffset"] = off
        v_bv["byteLength"] = len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    out_bytes = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )
    glb_path.write_bytes(out_bytes)
    return len(out_bytes) / 1024.0, max_head_w


def _heri_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    entry = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if slot == "torso" and open_torso:
        entry["open_torso"] = True
        if "hide_parts" in entry:
            hp = [x for x in entry["hide_parts"] if x != "Human.nipple"]
            if hp:
                entry["hide_parts"] = hp
            else:
                entry.pop("hide_parts", None)
    if slot == "feet":
        entry.pop("hide", None)
        entry["hides"] = 0

    glb_p = GODOT_CHAR_DIR / entry["glb"]
    kb, max_hw = _sanitize_and_slim_heri_glb(glb_p, slot)
    if slot != "head":
        assert max_hw == 0.0, f"[RIG FAIL] {gid} ({slot}) has non-zero Head weight {max_hw}!"
    assert kb <= 518.0, f"[SIZE FAIL] {gid} is {kb:.1f} KB > 518 KB budget!"
    print(f"    + {gid:<32} [{slot:<6}] {kb:>5.1f} KB | HeadW={max_hw:.4f}")
    return entry


# ===========================================================================================================
# 3. BESPOKE 6-SLOT KING HERI SCULPTURAL BUILDERS (`mpfb_male` & `mpfb_female` PARITY)
# ===========================================================================================================

def _build_heri_leviathan_crown(sex: str) -> Dict[str, Any]:
    """Slot 1 (`head`): `isl_{s}_heri_leviathan_crown`
    - Crimson-saffron-ivory striped `Kautoa Hinggi` headband + wide pleated crimson occipital bow
    - Sleek bleached sea-bull / leviathan frontal horn-bridge & glabella nasal prong + MASSIVE wide-swept (`42 cm` span!)
      dark keratin bull-horns curving horizontally out from the temples then sweeping upward & inward!
    - Hammered 24k gold & 3 red-coral-eye Ariki brow-diadem + scalloped transverse golden sun-comb finial
    - Twin embossed golden temple medallions + 4-strand gold/nacre coin-bead temple curtains + heavy gold hoop ear-discs
    - Sacred white coral-lime 3-stripe vertical cheek markings (`+1.6 mm` flush cutout over cheekbones)."""
    gid = f"isl_{sex}_heri_leviathan_crown"
    a, b, up, bk, left, f_nose, f_eyes, _fb, _fc, x_eye = head_landmarks_exact()
    a = a.copy()
    b = b.copy()
    a[0] = 0.0
    b[0] = 0.0
    h_span = float(np.linalg.norm(b - a))

    p_headband = P("heri_hinggi_crimson", 0.06, [], [PN(0.0, 1.0, "heri_stripe_h", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_bow = P("heri_hinggi_crimson", 0.06, [], [PN(0.0, 1.0, "heri_stripe_bow", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_bone = P("heri_leviathan_bone", 0.04, [], [PN(0.0, 1.0, "heri_bone_suture", "heri_leviathan_bone", "heri_bone_shadow", 0)], fabric="shell.nacre")
    p_horn = P("heri_keratin_horn", 0.04, fabric="keratin.beak.hornbill")
    p_gold = P("heri_ariki_gold", 0.03, fabric="metal.gold")
    p_coral = P("heri_coral_eye", 0.02, fabric="beads.glass")
    p_nacre = P("heri_nacre_pearl", 0.03, fabric="shell.nacre")
    p_Wrap_dummy = None
    p_lime = P("heri_lime_ash", 0.02, [], [PN(0.0, 1.0, "solid", "heri_lime_ash", "heri_lime_ash", 0)], fabric="cloth.bark.tapa")

    parts: List[Any] = []

    # --- A. Wrapped `Kautoa Hinggi` Headband (`f_brow_safe` above eyebrows, dipping to occipital knot at back) ---
    n_hb, rows_hb = 48, 8
    angs = np.linspace(0.0, 2.0 * math.pi, n_hb, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    f_brow_safe = max(float(f_eyes) + 0.110, 0.635)
    Q_hb = np.zeros((rows_hb, n_hb, 3), dtype=np.float64)
    for j, (an, d) in enumerate(zip(angs, ds)):
        back_w = (0.5 + 0.5 * math.cos(an)) ** 1.35
        fb_j = f_brow_safe * (1.0 - back_w) + 0.28 * back_w
        ft_j = (f_brow_safe + 0.165) * (1.0 - back_w) + 0.54 * back_w
        for i in range(rows_hb):
            u = i / float(rows_hb - 1)
            f_ij = ft_j + (fb_j - ft_j) * u
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.25), 0.86)
            t_in = first_hit(c_ray + d * 0.24, -d, maxd=0.22)
            r_sk = (0.24 - float(t_in)) if (t_in is not None and 0.05 < (0.24 - float(t_in)) < 0.145) else 0.095
            bulge = 0.0032 * math.sin(math.pi * u)
            Q_hb[i, j] = c_ij + d * (r_sk + 0.0145 + bulge)
    hb_pt = Part(f"{gid}_band", Q_hb, True, ["top"] + ["body"] * (rows_hb - 2) + ["bottom"], p_headband, rigid_joint="Head")
    _tag_pbr(hb_pt, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.18, pat_normal_mix=0.82)
    parts.append(hb_pt)

    # --- B. Bold Pleated Crimson-and-Saffron Occipital Nape-Bow ---
    c_nape = a + (b - a) * 0.40
    t_np = first_hit(c_nape + bk * 0.24, -bk, maxd=0.22)
    r_np = (0.24 - float(t_np)) if (t_np is not None and 0.05 < (0.24 - float(t_np)) < 0.145) else 0.098
    p_knot = c_nape + bk * (r_np + 0.025)
    knot_pt = blob(f"{gid}_bow_knot", p_knot, (0.048, 0.034, 0.050), p_bow, n=12, rows=6, out=bk, rigid_joint="Head")
    _tag_pbr(knot_pt, pattern="islander/hinggi", pat_albedo_mix=0.20)
    parts.append(knot_pt)

    for sd, tag in ((-1.0, "R"), (1.0, "L")):
        R_bw, C_bw = 7, 11
        Q_wing = np.zeros((R_bw, C_bw, 3), dtype=np.float64)
        for ri in range(R_bw):
            ur = ri / float(R_bw - 1)
            span_w = 0.016 + 0.094 * ur
            arch_bk = 0.016 * math.sin(math.pi * ur) - 0.010 * (ur ** 1.5)
            half_h = 0.018 + 0.040 * (ur ** 0.78)
            drop_dn = -0.022 * (ur ** 1.3)
            for ci in range(C_bw):
                uc = (ci / float(C_bw - 1)) * 2.0 - 1.0
                pleat = 0.0070 * math.cos(uc * math.pi * 3.5) * (0.35 + 0.65 * ur)
                Q_wing[ri, ci] = (
                    p_knot
                    + left * (sd * span_w)
                    + up * (uc * half_h + drop_dn)
                    + bk * (arch_bk + pleat)
                )
        wing_sol = pf.solidify_plate_grid(f"{gid}_bow_wing_{tag}", Q_wing, p_bow, thick=0.0058, rim_lip=0.0022, rigid_joint="Head")
        wing_sol._solidified_open_cols = C_bw
        _tag_pbr(wing_sol, pattern="islander/hinggi", pat_albedo_mix=0.20, relief="pleated_hakama", roughness=0.76)
        parts.append(wing_sol)

    # --- C. Bleached Sea-Bull / Leviathan Frontal Skull-Plate, Glabella Nasal Prong & Low Dorsal Horn-Bridge ---
    R_sk, C_sk = 9, 17
    Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
    for ri in range(R_sk):
        ur = ri / float(R_sk - 1)
        for ci in range(C_sk):
            uc = (ci / float(C_sk - 1)) * 2.0 - 1.0
            an = math.pi + uc * 0.56 * math.pi * (1.0 - 0.14 * ur)
            d = bk * math.cos(an) + left * math.sin(an)
            # Single central pale-bone glabella nasal prong dipping between eyebrows (`uc == 0`) + arched supraorbital rims!
            nasal_prong = math.exp(-(uc / 0.115) ** 2) * (1.0 - ur) ** 1.65
            brow_arch = 0.032 * math.exp(-((abs(uc) - 0.36) / 0.18) ** 2) * (1.0 - ur)
            f_lo = (f_brow_safe + 0.082) - 0.135 * nasal_prong + brow_arch + 0.030 * (uc * uc)
            f_hi = 1.02 - 0.12 * (uc * uc)
            f_ij = f_lo + (f_hi - f_lo) * ur
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.35), 0.90)
            t_in = first_hit(c_ray + d * 0.24, -d, maxd=0.22)
            r_sk = (0.24 - float(t_in)) if (t_in is not None and 0.04 < (0.24 - float(t_in)) < 0.155) else 0.096
            boss_ridge = 0.0085 * math.exp(-((abs(uc) - 0.72) / 0.24) ** 2) * math.sin(math.pi * ur)
            Q_sk[ri, ci] = c_ij + d * (r_sk + 0.0225 + boss_ridge)
    sk_plate = pf.solidify_plate_grid(f"{gid}_skull_plate", Q_sk, p_bone, thick=0.0058, rim_lip=0.0024, rigid_joint="Head")
    sk_plate._solidified_open_cols = C_sk
    _tag_pbr(sk_plate, pattern="nacre/shell-inlay", pat_albedo_mix=0.22, roughness=0.34, metallic=0.0)
    parts.append(sk_plate)

    # Sleek Low-Profile Anatomical Bull-Skull Horn-Bridge across the rear cranium (`f = 0.54..0.76` right above the bow,
    # exact match to top-right view of `media_1796032650493_3f3e0d4a.jpg` — letting his dark hair crown show cleanly!)
    R_occ, C_occ = 5, 15
    Q_occ = np.zeros((R_occ, C_occ, 3), dtype=np.float64)
    for ri in range(R_occ):
        ur = ri / float(R_occ - 1)
        for ci in range(C_occ):
            uc = (ci / float(C_occ - 1)) * 2.0 - 1.0
            an = uc * 0.54 * math.pi  # spans from Right horn socket across rear cranium to Left horn socket!
            d = bk * math.cos(an) + left * math.sin(an)
            f_lo_o = 0.53 + 0.10 * (uc * uc)
            f_hi_o = 0.75 + 0.08 * (uc * uc)
            f_ij = f_lo_o + (f_hi_o - f_lo_o) * ur
            c_ij = a + (b - a) * f_ij
            t_in = first_hit(c_ij + d * 0.24, -d, maxd=0.22)
            r_sk = (0.24 - float(t_in)) if (t_in is not None and 0.04 < (0.24 - float(t_in)) < 0.145) else 0.096
            ridge_o = 0.0045 * math.sin(math.pi * ur)
            Q_occ[ri, ci] = c_ij + d * (r_sk + 0.022 + ridge_o)
    occ_plate = pf.solidify_plate_grid(f"{gid}_skull_bridge", Q_occ, p_bone, thick=0.0055, rim_lip=0.0022, rigid_joint="Head")
    occ_plate._solidified_open_cols = C_occ
    _tag_pbr(occ_plate, pattern="nacre/shell-inlay", pat_albedo_mix=0.22, roughness=0.34, metallic=0.0)
    parts.append(occ_plate)

    # --- D. Twin MASSIVE Wide-Swept Dark Keratin Sea-Bull Horns (`~44 cm` span, verified outward `±left`!) ---
    # Note: `uc = -1` (`col 0`) has `sin(pi - 0.56*pi) > 0` (`+left` = Left), `uc = +1` (`col C_sk-1`) has `-left` = Right!
    for sd, tag, col_sk in ((-1.0, "R", C_sk - 1), (1.0, "L", 0)):
        p0 = Q_sk[3, col_sk] - left * (sd * 0.008) - up * 0.004
        p1 = p0 + left * (sd * 0.068) - up * 0.012 + bk * 0.004   # Thick horizontal-outward bull-horn sweep
        p2 = p0 + left * (sd * 0.128) + up * 0.016 + bk * 0.008   # Wide lateral elbow (`~22 cm` off midline!)
        p3 = p0 + left * (sd * 0.142) + up * 0.082 + bk * 0.012   # Bold vertical-upward sweep
        p4 = p0 + left * (sd * 0.104) + up * 0.126 + bk * 0.016   # Inward-hooking royal horn tip!
        assert float(np.dot(p2 - a, left * sd)) > 0.18, f"Horn {tag} did not sweep outward!"

        collar_b = horn(f"{gid}_horn_socket_{tag}", [p0 - left * (sd * 0.006), p0 + left * (sd * 0.024)], 0.038, 0.034, p_bone, n=12, rows=4, rigid_joint="Head")
        _tag_pbr(collar_b, roughness=0.36, metallic=0.0)
        parts.append(collar_b)

        hn = horn(f"{gid}_bull_horn_{tag}", [p0, p1, p2, p3, p4], 0.036, 0.0085, p_horn, n=14, rows=12, rigid_joint="Head")
        _tag_pbr(hn, roughness=0.26, metallic=0.0)
        parts.append(hn)

    # --- E. True Semicircular Scalloped 24k Gold Sun-Comb Finial + 3-Arch Coral-Eye Brow-Diadem ---
    R_cb, C_cb = 5, 19
    Q_cb = np.zeros((R_cb, C_cb, 3), dtype=np.float64)
    for ci in range(C_cb):
        uc = (ci / float(C_cb - 1)) * 2.0 - 1.0
        # Narrower central crown span (`75%` of `Q_sk`) tapering smoothly to 0 height at ends -> true semicircular sun-fan!
        sk_col_f = (0.5 + 0.36 * uc) * (C_sk - 1)
        sk_c0 = int(math.floor(sk_col_f))
        sk_c1 = min(C_sk - 1, sk_c0 + 1)
        tw_c = sk_col_f - sk_c0
        base_crown_pt = (1.0 - tw_c) * Q_sk[-1, sk_c0] + tw_c * Q_sk[-1, sk_c1] - up * 0.006
        dome_env = max(0.0, 1.0 - uc * uc) ** 0.72
        for ri in range(R_cb):
            ur = ri / float(R_cb - 1)
            arch_h = (0.042 * ur) * dome_env
            scallop = 0.0068 * abs(math.sin(uc * math.pi * 8.0)) * (ur ** 1.2) * dome_env
            flute_bk = 0.0032 * math.cos(uc * math.pi * 16.0) * ur * dome_env
            Q_cb[ri, ci] = (
                base_crown_pt
                + left * (uc * 0.010 * ur)
                + up * (arch_h + scallop)
                + bk * (0.005 * ur + flute_bk)
            )
    sun_comb = pf.solidify_plate_grid(f"{gid}_sun_comb", Q_cb, p_gold, thick=0.0055, rim_lip=0.0022, rigid_joint="Head")
    sun_comb._solidified_open_cols = C_cb
    _tag_pbr(sun_comb, pattern="islander/medallion-moon", pat_albedo_mix=0.14, metallic=0.96, roughness=0.20, relief="watered_fluted")
    parts.append(sun_comb)

    R_di, C_di = 6, 15
    Q_di = np.zeros((R_di, C_di, 3), dtype=np.float64)
    for ri in range(R_di):
        ur = ri / float(R_di - 1)
        for ci in range(C_di):
            uc = (ci / float(C_di - 1)) * 2.0 - 1.0
            an = math.pi + uc * 0.36 * math.pi
            d = bk * math.cos(an) + left * math.sin(an)
            lobe3 = 0.058 * math.cos(uc * math.pi * 1.5) ** 2
            f_ij = (f_brow_safe + 0.115) + (0.150 + lobe3) * ur
            c_ij = a + (b - a) * f_ij
            t_in = first_hit(c_ij + d * 0.24, -d, maxd=0.22)
            r_sk = (0.24 - float(t_in)) if (t_in is not None and 0.04 < (0.24 - float(t_in)) < 0.155) else 0.096
            Q_di[ri, ci] = c_ij + d * (r_sk + 0.0285)
    diadem = pf.solidify_plate_grid(f"{gid}_gold_diadem", Q_di, p_gold, thick=0.0048, rim_lip=0.0020, rigid_joint="Head")
    diadem._solidified_open_cols = C_di
    _tag_pbr(diadem, pattern="islander/medallion-moon", pat_albedo_mix=0.14, metallic=0.96, roughness=0.20)
    parts.append(diadem)

    c_mid_brow = a + (b - a) * (f_brow_safe + 0.205)
    t_mb = first_hit(c_mid_brow - bk * 0.24, bk, maxd=0.22)
    r_mb = (0.24 - float(t_mb)) if (t_mb is not None and 0.04 < (0.24 - float(t_mb)) < 0.155) else 0.098
    parts.append(rosette(f"{gid}_brow_sun_boss", c_mid_brow - bk * (r_mb + 0.033), -bk, left, 0.023, p_gold, n=14, thick=0.008, rigid_joint="Head"))
    for sd_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        an_e = math.pi + sd_e * 0.21 * math.pi
        d_e = bk * math.cos(an_e) + left * math.sin(an_e)
        c_ey = a + (b - a) * (f_brow_safe + 0.170)
        t_ey = first_hit(c_ey + d_e * 0.24, -d_e, maxd=0.22)
        r_ey = (0.24 - float(t_ey)) if (t_ey is not None and 0.04 < (0.24 - float(t_ey)) < 0.155) else 0.096
        p_eye_cab = c_ey + d_e * (r_ey + 0.032)
        parts.append(rosette(f"{gid}_coral_bezel_{tag_e}", p_eye_cab, d_e, up, 0.016, p_gold, n=12, thick=0.006, rigid_joint="Head"))
        cab = blob(f"{gid}_coral_eye_{tag_e}", p_eye_cab + d_e * 0.0045, (0.016, 0.011, 0.012), p_coral, n=10, rows=5, out=d_e, rigid_joint="Head")
        _tag_pbr(cab, roughness=0.14, metallic=0.0, clearcoat=(0.88, 0.08))
        parts.append(cab)

    # --- F. Twin Large Embossed Gold Temple Discs + 4-Strand Coin-Bead Curtains + Heavy Gold Hoop Ear-Discs ---
    for sd, tag in ((-1.0, "R"), (1.0, "L")):
        d_tm = left * (sd * 0.90) - bk * 0.44
        d_tm /= float(np.linalg.norm(d_tm))
        c_tm = a + (b - a) * (f_brow_safe + 0.085)
        t_tm = first_hit(c_tm + d_tm * 0.24, -d_tm, maxd=0.22)
        r_tm = (0.24 - float(t_tm)) if (t_tm is not None and 0.04 < (0.24 - float(t_tm)) < 0.155) else 0.092
        p_tm = c_tm + d_tm * (r_tm + 0.026)
        t_disc = rosette(f"{gid}_temple_disc_{tag}", p_tm, d_tm, up, 0.032, p_gold, n=16, thick=0.008, rigid_joint="Head")
        _tag_pbr(t_disc, pattern="islander/medallion-moon", pat_albedo_mix=0.14, metallic=0.96, roughness=0.20)
        parts.append(t_disc)

        for si_b, f_bk_off in enumerate((-0.020, -0.006, 0.008, 0.022)):
            drop_len = (0.086 + 0.012 * math.sin(math.pi * si_b / 3.0)) * (h_span / 0.22)
            p_b_top = p_tm - up * 0.022 + bk * f_bk_off
            p_b_bot = p_b_top - up * drop_len
            st_p = p_nacre if (si_b == 2) else p_gold
            strand = horn(f"{gid}_curtain_{tag}_{si_b}", [p_b_top, 0.5 * (p_b_top + p_b_bot), p_b_bot], 0.0052, 0.0046, st_p, n=6, rows=6, rigid_joint="Head")
            for r_bd in range(1, strand.P.shape[0] - 1):
                if r_bd % 2 == 1:
                    c_bd = strand.P[r_bd].mean(axis=0)
                    strand.P[r_bd] = c_bd + (strand.P[r_bd] - c_bd) * 1.42
            parts.append(strand)
            parts.append(rosette(f"{gid}_curtain_coin_{tag}_{si_b}", p_b_bot - up * 0.004, left * sd, up, 0.0080, p_gold, n=8, thick=0.003, rigid_joint="Head"))

        c_ear = a + (b - a) * 0.28 + bk * 0.012
        p_ear = c_ear + left * (sd * 0.090)
        ear_outer = rosette(f"{gid}_ear_hoop_{tag}", p_ear, left * sd, up, 0.023, p_gold, n=16, thick=0.007, rigid_joint="Head")
        ear_inner = rosette(f"{gid}_ear_hole_{tag}", p_ear, left * sd, up, 0.0095, P("heri_charcoal_warp", 0.04), n=12, thick=0.0082, rigid_joint="Head")
        parts.extend([ear_outer, ear_inner])

    # --- G. Sacred White Coral-Lime 3-Stripe Vertical Cheek Markings (`+1.6 mm` outside-in facial raycast!) ---
    for sd, tag in ((-1.0, "R"), (1.0, "L")):
        R_ch, C_ch = 8, 7
        Q_ch = np.zeros((R_ch, C_ch, 3), dtype=np.float64)
        f_top_ch = float(f_eyes) - 0.052
        f_bot_ch = max(0.11, float(f_nose) - 0.22)
        x_in = max(0.020, float(x_eye) * 0.60)
        x_out = float(x_eye) * 1.48
        for ri in range(R_ch):
            ur = ri / float(R_ch - 1)
            f_r = f_top_ch + (f_bot_ch - f_top_ch) * ur
            c_ax = a + (b - a) * f_r
            for ci in range(C_ch):
                uc = ci / float(C_ch - 1)
                x_loc = sd * (x_in + (x_out - x_in) * uc)
                d_ch = -bk * math.cos(0.42 * uc + 0.10) + left * (sd * math.sin(0.42 * uc + 0.10))
                d_ch /= float(np.linalg.norm(d_ch))
                ro = c_ax + left * (x_loc * 0.35) + d_ch * 0.26
                t_in = first_hit(ro, -d_ch, maxd=0.24)
                r_hit = (0.26 - float(t_in)) if (t_in is not None and 0.045 < (0.26 - float(t_in)) < 0.185) else 0.095
                Q_ch[ri, ci] = c_ax + left * (x_loc * 0.35) + d_ch * (r_hit + 0.0016)
        ch_pt = Part(f"{gid}_cheek_lime_{tag}", Q_ch, False, ["body"] * R_ch, p_lime, rigid_joint="Head", role="accessory")
        ch_pt.no_conform = True
        ch_pt.slit_ok = True
        _tag_pbr(
            ch_pt,
            pattern="_heri/cheek_lime",
            allow_cutout=True,
            alpha_cut=0.44,
            pat_albedo_mix=0.98,
            pat_normal_mix=0.25,
            pat_rep_u=1.0,
            pat_rep_v=1.0,
            roughness=0.85,
            metallic=0.0,
            disable_auto_band_metal=True,
        )
        parts.append(ch_pt)

    return _heri_compile(
        gid,
        "Heri's Horned Leviathan-Skull Diadem, Gold Comb & Hinggi Headband",
        "head",
        parts,
        covers_hair=False,
        covers_face=False,
    )


def _build_heri_hinggi_pectoral(sex: str) -> Dict[str, Any]:
    """Slot 2 (`torso`): `isl_{s}_heri_hinggi_pectoral` (`open_torso=True`, `z <= TOP - 0.015`, `0` `Head` weight!)
    - Wide warm 24k gold concentric Ariki collar-pectoral with 9 large circular golden sun-medallions & bead fringes
    - Sculpted Right-Shoulder (`-X`) draped pleated `Kautoa Hinggi` royal *selendang* sash capping the right deltoid/arm
      and sweeping boldly across the right torso into the front `Malo` waist knot!
    - Sacred white `kowhaiwhai` / coral-lime wave & `+ + +` cross-tick markings (`+2.8 mm` proud cutout bands)."""
    gid = f"isl_{sex}_heri_hinggi_pectoral"
    is_f = sex == "f"
    z_ceil = core.TOP - 0.015

    p_gold = P("heri_ariki_gold", 0.03, [
        B("top", 0.0, 0.014, "solid", "heri_antique_gold"),
        B("bottom", 0.0, 0.014, "solid", "heri_antique_gold"),
    ], fabric="metal.gold")
    p_gold_disc = P("heri_ariki_gold", 0.02, fabric="metal.gold")
    p_bezel = P("heri_antique_gold", 0.03, fabric="metal.brass")
    p_sash = P("heri_hinggi_crimson", 0.06, [], [PN(0.0, 1.0, "heri_stripe_v", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_kemban = P("heri_hinggi_crimson", 0.06, [], [PN(0.0, 1.0, "heri_stripe_h", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_Wrap_dummy = None
    p_lime = P("heri_lime_ash", 0.02, [], [PN(0.0, 1.0, "solid", "heri_lime_ash", "heri_lime_ash", 0)], fabric="cloth.bark.tapa")

    parts: List[Any] = []
    host_pts_list: List[np.ndarray] = [_bare_body_cloud(core.WAIST - 0.08, core.TOP + 0.02, x_lim=0.28)]

    if is_f:
        kemban = torso_tube(f"{gid}_kemban", core.CHEST + 0.034, core.CHEST - 0.056, 0.015, p_kemban, n=44, rows=7)
        _tag_pbr(kemban, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.18)
        parts.append(kemban)
        host_pts_list.append(_dense_surface_pts([kemban]))

    surf_cloud = np.vstack([x for x in host_pts_list if x is not None])
    surf_tree = cKDTree(surf_cloud)

    # --- A. Wide Burnished 24k Gold Concentric Ariki Collar-Pectoral (`role='band'`, `z <= TOP - 0.015`) ---
    R_pc, C_pc = 8, 39
    Q_pc = np.zeros((R_pc, C_pc, 3), dtype=np.float64)
    x_acromion = abs(float(J("LeftArm")[0])) - 0.008
    angs_pc = np.linspace(0.24 * math.pi, 1.76 * math.pi, C_pc)
    for ci, an in enumerate(angs_pc):
        front_w = max(0.0, -math.cos(an))
        z_in = min(z_ceil, core.TOP - 0.016 - 0.022 * (front_w ** 1.15))
        drop_z = 0.046 + 0.084 * (front_w ** 1.30)
        for ri in range(R_pc):
            ur = ri / float(R_pc - 1)
            pz = min(z_ceil, z_in - drop_z * ur)
            c_sp = spine_at(max(pz, core.WAIST))
            d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
            ro = np.array([c_sp[0], c_sp[1], pz]) + d_xy * 0.28
            hit = first_hit(ro, -d_xy, maxd=0.26, bvh=core.BVH_T)
            r_sk = (0.28 - float(hit)) if (hit is not None and 0.04 < (0.28 - float(hit)) < 0.24) else 0.115
            p_raw = np.array([c_sp[0], c_sp[1], pz]) + d_xy * (r_sk + 0.0105 + 0.0035 * math.sin(math.pi * ur))
            if abs(float(p_raw[0])) > x_acromion:
                p_raw[0] = math.copysign(x_acromion, float(p_raw[0]))
            d_s, _ = surf_tree.query(p_raw)
            if float(d_s) < 0.0090:
                v_n = p_raw[:2] - c_sp[:2]
                vn_l = max(float(np.hypot(v_n[0], v_n[1])), 1e-6)
                p_raw[:2] += (v_n / vn_l) * (0.0100 - float(d_s))
            p_raw[2] = min(float(p_raw[2]), z_ceil)
            Q_pc[ri, ci] = p_raw

    pec_plate = pf.solidify_plate_grid(f"{gid}_pectoral_collar", Q_pc, p_gold, thick=0.0046, rim_lip=0.0018, role="band", no_conform=True)
    pec_plate._solidified_open_cols = C_pc
    pec_plate.P[..., 2] = np.minimum(pec_plate.P[..., 2], z_ceil)
    _tag_pbr(pec_plate, pattern="islander/medallion-moon", pat_albedo_mix=0.12, metallic=0.96, roughness=0.21, relief="watered_fluted")
    parts.append(pec_plate)

    # 9 Chunky Concentric 24k Gold Solar Medallions (dark bronze bezel + raised bright gold inner boss!) + Bead Fringe
    med_specs = [
        (0.50, 0.028),
        (0.40, 0.023), (0.60, 0.023),
        (0.31, 0.019), (0.69, 0.019),
        (0.22, 0.016), (0.78, 0.016),
        (0.14, 0.013), (0.86, 0.013),
    ]
    for m_idx, (u_col, rad_m) in enumerate(med_specs):
        ci_m = int(round(u_col * (C_pc - 1)))
        p_anc = Q_pc[5, ci_m].copy()
        c_sp = spine_at(float(p_anc[2]))
        n_out = np.array([p_anc[0] - c_sp[0], p_anc[1] - c_sp[1], 0.12], dtype=np.float64)
        n_out /= max(float(np.linalg.norm(n_out)), 1e-6)
        side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
        side_v /= max(float(np.linalg.norm(side_v)), 1e-6)

        bez = rosette(f"{gid}_pec_bez_{m_idx}", p_anc + n_out * 0.0035, n_out, side_v, rad_m, p_bezel, n=14, thick=0.005)
        bez.role = "band"
        bez.no_conform = True
        bez.P[..., 2] = np.minimum(bez.P[..., 2], z_ceil)
        _tag_pbr(bez, metallic=0.92, roughness=0.30)
        parts.append(bez)

        med = rosette(f"{gid}_pec_disc_{m_idx}", p_anc + n_out * 0.0068, n_out, side_v, rad_m * 0.76, p_gold_disc, n=14, thick=0.006)
        med.role = "band"
        med.no_conform = True
        med.P[..., 2] = np.minimum(med.P[..., 2], z_ceil)
        _tag_pbr(med, metallic=0.97, roughness=0.19)
        parts.append(med)

        if 0.18 <= u_col <= 0.82:
            drop_l = 0.052 * math.cos((u_col - 0.5) * math.pi * 1.30) + 0.016
            for sub_d in (-0.42, 0.0, 0.42):
                p_d0 = Q_pc[R_pc - 1, ci_m] + side_v * (sub_d * rad_m) + n_out * 0.002
                p_d1 = p_d0 + np.array([0.0, -0.003, -drop_l * (1.0 - 0.18 * abs(sub_d))])
                drp = horn(f"{gid}_pec_drop_{m_idx}_{int((sub_d+1)*10)}", [p_d0, 0.5 * (p_d0 + p_d1), p_d1], 0.0040, 0.0052, p_gold_disc, n=6, rows=4)
                drp.role = "band"
                drp.no_conform = True
                _tag_pbr(drp, metallic=0.96, roughness=0.21)
                parts.append(drp)

    # --- B. Bold Right-Shoulder (`-X`) Draped Pleated `Kautoa Hinggi` Royal Selendang Sash + Shoulder Shawl-Cap ---
    # 1) Sculpted Pleated Right-Shoulder & Upper-Arm Shawl Cap (`is_arm=True` outer drape capping RightArm!)
    r_sh_j, r_el_j = J("RightArm"), J("RightForeArm")
    R_cap, C_cap = 11, 13
    Q_cap = np.zeros((R_cap, C_cap, 3), dtype=np.float64)
    ax_ra = r_el_j - r_sh_j
    u_ra = ax_ra / max(float(np.linalg.norm(ax_ra)), 1e-6)
    for ri in range(R_cap):
        ur = ri / float(R_cap - 1)  # 0 = medial clavicle edge, 1 = mid-lower bicep fold
        c_arm = r_sh_j - u_ra * 0.035 + ax_ra * (0.72 * ur)
        for ci in range(C_cap):
            uc = (ci / float(C_cap - 1)) * 2.0 - 1.0  # -1 = front chest side, +1 = rear deltoid side
            # Wrap around outer/lateral `-X` hemisphere of right shoulder & upper arm!
            d_rad = np.array([-math.cos(uc * 0.44 * math.pi), uc * 0.88, 0.35 * (1.0 - ur)], dtype=np.float64)
            d_rad /= max(float(np.linalg.norm(d_rad)), 1e-6)
            ro_a = c_arm + d_rad * 0.20
            h_a = first_hit(ro_a, -d_rad, maxd=0.18, bvh=core.BVH_A)
            r_a = (0.20 - float(h_a)) if (h_a is not None and 0.025 < (0.20 - float(h_a)) < 0.145) else 0.064
            billow = 0.016 + 0.018 * math.sin(math.pi * ur) * (1.0 - 0.35 * uc * uc)
            pleat_c = 0.0048 * math.cos(uc * math.pi * 4.0)
            pt_c = c_arm + d_rad * (r_a + billow + pleat_c)
            pt_c[2] = min(float(pt_c[2]), z_ceil)
            Q_cap[ri, ci] = pt_c
    shawl_cap = pf.solidify_plate_grid(f"{gid}_right_shawl_cap", Q_cap, p_sash, thick=0.0058, rim_lip=0.0022, side="R", no_conform=True)
    shawl_cap._solidified_open_cols = C_cap
    shawl_cap.is_arm = True
    shawl_cap.P[..., 2] = np.minimum(shawl_cap.P[..., 2], z_ceil)
    _tag_pbr(shawl_cap, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.18, pat_normal_mix=0.82, relief="pleated_hakama", roughness=0.76)
    parts.append(shawl_cap)

    # 2) Diagonal Pleated Front & Rear-Flank `Hinggi` Sash Band sweeping from Right Clavicle (`-X`) to Front Waist Knot!
    pec_pts = _dense_surface_pts(parts)
    all_host_pts = np.vstack([surf_cloud, pec_pts]) if pec_pts is not None else surf_cloud
    all_host_tree = cKDTree(all_host_pts)

    R_sh, C_sh = 24, 13
    Q_sh = np.zeros((R_sh, C_sh, 3), dtype=np.float64)
    for ri in range(R_sh):
        t = ri / float(R_sh - 1)  # 0 = front waist knot, 0.52 = right clavicle crest, 1.0 = right-rear waist tuck
        if t <= 0.52:
            us = t / 0.52
            # Front sweep: from `x ~ -0.02` (`1.04*pi`) diagonally across right chest/ribs (`1.38*pi`) up to right shoulder (`1.46*pi`)
            an_c = math.pi * (1.04 + 0.42 * (us ** 0.90))
            pz_c = (core.WAIST - 0.024) + ((z_ceil - 0.004) - (core.WAIST - 0.024)) * us
        else:
            us = (t - 0.52) / 0.48
            # Rear-right flank sweep: from right shoulder (`1.46*pi`) down right lateral back (`1.72*pi`), leaving spine bare!
            an_c = math.pi * (1.46 + 0.26 * us)
            pz_c = (z_ceil - 0.004) * (1.0 - us) + (core.WAIST - 0.024) * us

        w_span_ang = 0.22 + 0.08 * math.sin(math.pi * t)
        for ci in range(C_sh):
            uc = (ci / float(C_sh - 1)) * 2.0 - 1.0
            an_ij = an_c + uc * w_span_ang
            pz_ij = min(z_ceil, max(core.WAIST - 0.030, pz_c - uc * 0.028 * math.cos(math.pi * t)))
            c_sp = spine_at(max(pz_ij, core.CROTCH))
            d_xy = np.array([math.sin(an_ij), math.cos(an_ij), 0.0], dtype=np.float64)
            ro = np.array([c_sp[0], c_sp[1], pz_ij]) + d_xy * 0.30
            hit = first_hit(ro, -d_xy, maxd=0.28, bvh=core.BVH_T)
            r_sk = (0.30 - float(hit)) if (hit is not None and 0.04 < (0.30 - float(hit)) < 0.25) else 0.125
            pleat = 0.0048 * math.cos(uc * math.pi * 4.0)
            p_pt = np.array([c_sp[0], c_sp[1], pz_ij]) + d_xy * (r_sk + 0.0155 + pleat)
            if abs(float(p_pt[0])) > x_acromion + 0.012:
                p_pt[0] = math.copysign(x_acromion + 0.012, float(p_pt[0]))
            d_h, _ = all_host_tree.query(p_pt)
            if float(d_h) < 0.0090:
                vp = p_pt[:2] - c_sp[:2]
                vp_l = max(float(np.hypot(vp[0], vp[1])), 1e-6)
                p_pt[:2] += (vp / vp_l) * (0.0105 - float(d_h))
            p_pt[2] = min(float(p_pt[2]), z_ceil)
            Q_sh[ri, ci] = p_pt

    sash_sol = pf.solidify_plate_grid(f"{gid}_hinggi_sash", Q_sh, p_sash, thick=0.0055, rim_lip=0.0020, role="band", no_conform=True)
    sash_sol._solidified_open_cols = C_sh
    sash_sol.P[..., 2] = np.minimum(sash_sol.P[..., 2], z_ceil)
    _tag_pbr(sash_sol, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.18, pat_normal_mix=0.82, relief="pleated_hakama", roughness=0.76)
    parts.append(sash_sol)

    # --- C. Sacred White `Kowhaiwhai` / Coral-Lime Body Markings (`+2.8 mm` proud unbroken cutout bands!) ---
    parts.append(_skin_flush_patch_cyl(
        f"{gid}_tat_scap_L", core.SHOULDER + 0.018, core.CHEST + 0.012,
        0.15 * math.pi, 0.56 * math.pi, 11, 15, p_lime, "_heri/body_lime", rep_u=1.1,
    ))
    parts.append(_skin_flush_patch_cyl(
        f"{gid}_tat_scap_R", core.SHOULDER + 0.012, core.CHEST + 0.012,
        -0.15 * math.pi, -0.42 * math.pi, 10, 13, p_lime, "_heri/body_lime", rep_u=0.9,
    ))
    parts.append(_skin_flush_patch_cyl(
        f"{gid}_tat_ribs_L", core.CHEST - 0.025, core.WAIST + 0.035,
        0.15 * math.pi, 0.84 * math.pi, 11, 17, p_lime, "_heri/body_lime", rep_u=1.3,
    ))
    parts.append(_skin_flush_patch_cyl(
        f"{gid}_tat_ribs_R_back", core.CHEST - 0.028, core.WAIST + 0.038,
        -0.15 * math.pi, -0.46 * math.pi, 9, 12, p_lime, "_heri/body_lime", rep_u=0.9,
    ))
    l_sh_j, l_el_j, l_wr_j = J("LeftArm"), J("LeftForeArm"), J("LeftHand")
    parts.append(_skin_flush_limb_band(
        f"{gid}_tat_deltoid_L",
        l_sh_j + (l_el_j - l_sh_j) * 0.05,
        l_sh_j + (l_el_j - l_sh_j) * 0.36,
        -0.85 * math.pi, 0.85 * math.pi, 9, 17, p_lime, "_heri/body_lime",
        bvh=core.BVH_A, side_char="L", is_arm=True, rep_u=1.1,
    ))
    parts.append(_skin_flush_limb_band(
        f"{gid}_tat_bicep_L",
        l_sh_j + (l_el_j - l_sh_j) * 0.50,
        l_sh_j + (l_el_j - l_sh_j) * 0.86,
        -0.90 * math.pi, 0.90 * math.pi, 9, 17, p_lime, "_heri/body_lime",
        bvh=core.BVH_A, side_char="L", is_arm=True, rep_u=1.1,
    ))
    parts.append(_skin_flush_limb_band(
        f"{gid}_tat_forearm_L",
        l_el_j + (l_wr_j - l_el_j) * 0.38,
        l_el_j + (l_wr_j - l_el_j) * 0.64,
        -0.86 * math.pi, 0.86 * math.pi, 8, 15, p_lime, "_heri/body_lime",
        bvh=core.BVH_A, side_char="L", is_arm=True, rep_u=1.0,
    ))

    return _heri_compile(
        gid,
        "Heri's Gold-Disc Ariki Pectoral, One-Shoulder Hinggi Sash & Lime Tattoos",
        "torso",
        parts,
        open_torso=True,
    )


def _build_heri_gold_wristlets(sex: str) -> Dict[str, Any]:
    """Slot 3 (`gloves`): `isl_{s}_heri_gold_wristlets`
    Twin wide hammered 24k gold cuff bracers set with 6 convex oval gold bosses & raised rims around both wrists."""
    gid = f"isl_{sex}_heri_gold_wristlets"
    p_gold = P("heri_ariki_gold", 0.03, [
        B("top", 0.0, 0.012, "solid", "heri_antique_gold"),
        B("bottom", 0.0, 0.012, "solid", "heri_antique_gold"),
    ], fabric="metal.gold")
    p_boss = P("heri_ariki_gold", 0.02, fabric="metal.gold")

    parts: List[Any] = []
    for s in (L, R):
        cuff = sleeve(f"{gid}_cuff_{s[0]}", s, p_gold, f0=0.66, f1=0.95, ease=0.0095, flare=0.0025, rows=8, n=24)
        for r_rim in (0, cuff.P.shape[0] - 1):
            ctr = cuff.P[r_rim].mean(axis=0)
            cuff.P[r_rim] = ctr + (cuff.P[r_rim] - ctr) * 1.05
        _tag_pbr(cuff, pattern="islander/medallion-moon", pat_albedo_mix=0.12, metallic=0.96, roughness=0.21, relief="watered_fluted")
        parts.append(cuff)

        r_mid = cuff.P.shape[0] // 2
        ring_pts = cuff.P[r_mid]
        ctr_m = ring_pts.mean(axis=0)
        e_j, h_j = J(s + "ForeArm"), J(s + "Hand")
        ax_w = h_j - e_j
        ax_w /= max(float(np.linalg.norm(ax_w)), 1e-6)
        for bi in range(6):
            ci_b = (bi * cuff.P.shape[1]) // 6
            p_b = ring_pts[ci_b].copy()
            n_b = p_b - ctr_m
            n_b -= ax_w * float(np.dot(n_b, ax_w))
            n_b /= max(float(np.linalg.norm(n_b)), 1e-6)
            bs = blob(
                f"{gid}_boss_{s[0]}_{bi}",
                p_b + n_b * 0.0038,
                (0.019, 0.012, 0.034),
                p_boss,
                n=10,
                rows=5,
                out=n_b,
                rigid_joint=s + "ForeArm",
            )
            bs.is_arm = True
            bs.no_conform = True
            _tag_pbr(bs, metallic=0.97, roughness=0.18)
            parts.append(bs)

    return _heri_compile(gid, "Heri's Hammered Gold-Boss Ariki Wristlets", "gloves", parts)


def _build_heri_royal_malo(sex: str) -> Dict[str, Any]:
    """Slot 4 (`legs`): `isl_{s}_heri_royal_malo` (`legged=False`)
    - Snug, athletic horizontal-striped `Hinggi` hip-wrap contoured tightly to waist & iliac crest (ZERO tutu flare!),
      cut high on the left hip (`+X`) so his muscular tattooed left thigh & shin show cleanly!
    - Compact right-side stepped wrap-tab (`z = 0.28 m`) with 4 dangling white nacre shell-bead strands
    - Narrow, crisp ankle-length (`z = 0.095 m`) 3D pleated vertical-striped front `Malo` banner (`cloth` simulated)
      finished with a pointed 24k gold chevron V-hem & 5 sculpted circular golden coin-discs
    - Bold sacred white wave, `o o o o` ring & `+ + +` cross-tick markings (`+2.8 mm`) on the exposed left thigh & shin."""
    gid = f"isl_{sex}_heri_royal_malo"
    WAIST, CROTCH = core.WAIST, core.CROTCH

    p_wrap = P("heri_hinggi_crimson", 0.06, [], [PN(0.0, 1.0, "heri_stripe_h", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_malo = P("heri_hinggi_crimson", 0.06, [
        B("bottom", 0.0, 0.062, "solid", "heri_ariki_gold"),
    ], [PN(0.0, 1.0, "heri_malo_v", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_side_tab = P("heri_hinggi_crimson", 0.06, [
        B("bottom", 0.0, 0.095, "beads", "heri_nacre_pearl", "heri_hinggi_deep", 0.045),
    ], [PN(0.0, 1.0, "heri_malo_v", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="cloth.cotton.coarse")
    p_Wrap_dummy = None
    p_lime = P("heri_lime_ash", 0.02, [], [PN(0.0, 1.0, "solid", "heri_lime_ash", "heri_lime_ash", 0)], fabric="cloth.bark.tapa")

    parts: List[Any] = []

    # --- A. Snug Body-Conformed Horizontal-Striped `Hinggi` Hip-Sarong (ZERO flare, tight Polynesian hip-wrap!) ---
    R_sr, C_sr = 12, 48
    Q_sr = np.zeros((R_sr, C_sr, 3), dtype=np.float64)
    angs_sr = np.linspace(0.0, 2.0 * math.pi, C_sr, endpoint=False)
    for ci, an in enumerate(angs_sr):
        # High athletic cut over left thigh (`sin(an) > 0`, `+X`) so upper thigh tattoo shows just like concept art!
        left_hip_arch = 0.038 * max(0.0, math.sin(an)) ** 1.3
        z_top_c = WAIST + 0.022
        z_bot_c = (CROTCH - 0.015) + left_hip_arch - 0.022 * max(0.0, -math.sin(an))
        d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
        for ri in range(R_sr):
            ur = ri / float(R_sr - 1)
            pz = z_top_c * (1.0 - ur) + z_bot_c * ur
            c_sp = spine_at(max(pz, CROTCH))
            ro = np.array([c_sp[0], c_sp[1], pz]) + d_xy * 0.30
            hit = first_hit(ro, -d_xy, maxd=0.28)
            r_sk = (0.30 - float(hit)) if (hit is not None and 0.04 < (0.30 - float(hit)) < 0.24) else 0.135
            fold_r = 0.0025 * math.sin(ur * math.pi * 3.0)
            Q_sr[ri, ci] = np.array([c_sp[0], c_sp[1], pz]) + d_xy * (r_sk + 0.0115 + fold_r)

    sarong = Part(f"{gid}_hip_wrap", Q_sr, True, ["top"] + ["body"] * (R_sr - 2) + ["bottom"], p_wrap, role="band")
    sarong.no_conform = True
    _tag_pbr(sarong, pattern="islander/hinggi", pat_albedo_mix=0.18, pat_normal_mix=0.82)
    parts.append(sarong)

    # --- B. Compact Stepped Right-Side Wrap-End + White Nacre Shell-Bead Fringe (`x = -0.13..-0.075`, `z = 0.27 m`) ---
    R_sd, C_sd = 15, 7
    Q_sd = np.zeros((R_sd, C_sd, 3), dtype=np.float64)
    for ri in range(R_sd):
        ur = ri / float(R_sd - 1)
        pz = (WAIST + 0.012) * (1.0 - ur) + 0.275 * ur
        c_sp = spine_at(max(pz, CROTCH))
        ro_r = np.array([-0.10, c_sp[1] - 0.30, max(pz, CROTCH)], dtype=np.float64)
        h_r = first_hit(ro_r, np.array([0.0, 1.0, 0.0]), maxd=0.28)
        y_th = (ro_r[1] + float(h_r)) if (h_r is not None and 0.03 < float(h_r) < 0.26) else -0.105
        y_sd = min(y_th - 0.018, -0.125 - 0.008 * ur)
        for ci in range(C_sd):
            uc = (ci / float(C_sd - 1)) * 2.0 - 1.0
            px = -0.098 + uc * 0.028
            bead_scallop = -0.032 * abs(math.sin(uc * math.pi * 3.5)) * max(0.0, (ur - 0.78) / 0.22)
            Q_sd[ri, ci] = [px, y_sd + 0.004 * (uc * uc), pz + bead_scallop]
    grp_sd = ["helper-skirt" if float(Q_sd[k, :, 2].mean()) < CROTCH + 0.02 else "body" for k in range(R_sd)]
    side_tab = Part(f"{gid}_side_fringe_panel", Q_sd, False, grp_sd, p_side_tab, role="drape")
    side_tab.cloth = {"start": 3, "stiff": 0.85, "layer": 1}
    side_tab.no_conform = True
    _tag_pbr(side_tab, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.18, pbr_bands=[(0.0, 0.09, 0.06, 0.22)])
    parts.append(side_tab)

    # --- C. Crisp Narrow (`11.2 cm` wide!) Ankle-Length Pleated Front `Malo` Banner + Pointed Gold Chevron & Coin-Discs ---
    # Leaves BOTH muscular thighs (especially the entire tattooed left leg!) boldly visible on either side!
    R_ml, C_ml = 26, 15
    Q_ml = np.zeros((R_ml, C_ml, 3), dtype=np.float64)
    malo_len = (WAIST + 0.024) - 0.105
    for ri in range(R_ml):
        ur = ri / float(R_ml - 1)
        pz_base = (WAIST + 0.024) - malo_len * ur
        c_sp = spine_at(max(pz_base, CROTCH))
        ro_f = np.array([-0.022, c_sp[1] - 0.30, max(pz_base, CROTCH - 0.01)], dtype=np.float64)
        h_f = first_hit(ro_f, np.array([0.0, 1.0, 0.0]), maxd=0.28)
        y_hip_front = (ro_f[1] + float(h_f)) if (h_f is not None and 0.03 < float(h_f) < 0.26) else -0.112
        y_front = min(y_hip_front - 0.022, -0.132 - 0.008 * ur)
        half_w = 0.054 + 0.004 * ur  # Sleek 11.2 cm royal banner width!
        for ci in range(C_ml):
            uc = (ci / float(C_ml - 1)) * 2.0 - 1.0
            px = -0.022 + uc * half_w
            pleat_y = -0.0042 * math.cos(uc * math.pi * 4.0) * (1.0 - 0.4 * max(0.0, (ur - 0.85) / 0.15))
            arc_y = 0.006 * (uc * uc)
            chev_drop = -0.044 * (1.0 - abs(uc)) * max(0.0, (ur - 0.82) / 0.18)
            coin_lobe = -0.016 * max(0.0, math.cos(uc * math.pi * 4.5)) * max(0.0, (ur - 0.92) / 0.08)
            gold_emboss = -0.0035 * max(0.0, (ur - 0.90) / 0.10)
            Q_ml[ri, ci] = [px, y_front + arc_y + pleat_y + gold_emboss, pz_base + chev_drop + coin_lobe]

    grp_ml = ["helper-skirt" if float(Q_ml[k, :, 2].mean()) < CROTCH + 0.02 else "body" for k in range(R_ml)]
    malo_pt = Part(f"{gid}_malo_banner", Q_ml, False, grp_ml, p_malo, role="drape")
    malo_pt.cloth = {"start": 2, "stiff": 0.84, "layer": 1}
    malo_pt.no_conform = True
    _tag_pbr(
        malo_pt,
        pattern="islander/kautoa-hinggi-ikat",
        pat_albedo_mix=0.18,
        pat_normal_mix=0.82,
        relief="pleated_hakama",
        pbr_bands=[(malo_len - 0.070, malo_len + 0.02, 0.96, 0.20)],
    )
    parts.append(malo_pt)

    return _heri_compile(
        gid,
        "Heri's Striped Hinggi Waist-Wrap & Ankle Malo Banner",
        "legs",
        parts,
        legged=False,
    )


def _build_heri_shell_anklets(sex: str) -> Dict[str, Any]:
    """Slot 5 (`feet`): `isl_{s}_heri_shell_anklets` — Barefoot Islander royal woven & nacre anklets + flush
    `LeftUpLeg`/`LeftLeg`-locked white `kowhaiwhai` thigh & shin tattoo bands (zero skirt-capsule `kc_push` float!)."""
    gid = f"isl_{sex}_heri_shell_anklets"
    p_cord = P("heri_hinggi_crimson", 0.07, [
        B("top", 0.0, 0.010, "solid", "heri_ariki_gold"),
        B("bottom", 0.0, 0.010, "solid", "heri_ariki_gold"),
    ], [PN(0.0, 1.0, "heri_stripe_h", "heri_saffron_gold", "heri_hinggi_crimson", 0)], fabric="straw.plaited")
    p_nacre = P("heri_nacre_pearl", 0.03, fabric="shell.nacre")
    p_gold = P("heri_ariki_gold", 0.03, fabric="metal.gold")
    p_lime = P("heri_lime_ash", 0.02, [], [PN(0.0, 1.0, "solid", "heri_lime_ash", "heri_lime_ash", 0)], fabric="cloth.bark.tapa")

    parts: List[Any] = []
    for s in (L, R):
        foot_j, knee_j = J(s + "Foot"), J(s + "Leg")
        p0 = foot_j + (knee_j - foot_j) * 0.065
        p1 = foot_j + (knee_j - foot_j) * 0.155
        ank = limb_tube(
            f"{gid}_band_{s[0]}", p0, p1, 0.0068, p_cord,
            n=20, rows=5, ease_end=0.0072, rmax=0.085, role="band", side=s[0],
        )
        ank.no_conform = True
        _tag_pbr(ank, pattern="islander/weave", pat_albedo_mix=0.22)
        parts.append(ank)

        ring = ank.P[2]
        ctr_a = ring.mean(axis=0)
        for bi in range(6):
            ci_a = (bi * ank.P.shape[1]) // 6
            p_a = ring[ci_a].copy()
            n_a = p_a - ctr_a
            n_a[2] = 0.0
            n_a /= max(float(np.linalg.norm(n_a)), 1e-6)
            bp = p_nacre if (bi % 2 == 0) else p_gold
            bd = blob(f"{gid}_shell_{s[0]}_{bi}", p_a + n_a * 0.0025, (0.010, 0.007, 0.013), bp, n=8, rows=4, out=n_a, rigid_joint=s + "Leg")
            bd.no_conform = True
            _tag_pbr(bd, metallic=(0.95 if bi % 2 == 1 else 0.04), roughness=(0.21 if bi % 2 == 1 else 0.20))
            parts.append(bd)

    # Sacred White Wave, Ring & Cross-Tick Ceremonial Markings locked 1:1 to bare Left Thigh & Left Shin (`+1.8 mm`)!
    l_hip_j, l_knee_j, l_ank_j = J("LeftUpLeg"), J("LeftLeg"), J("LeftFoot")
    parts.append(_skin_flush_limb_band(
        f"{gid}_tat_thigh_L",
        l_hip_j + (l_knee_j - l_hip_j) * 0.22,
        l_hip_j + (l_knee_j - l_hip_j) * 0.84,
        -0.92 * math.pi, 0.92 * math.pi, 14, 21, p_lime, "_heri/leg_lime",
        bvh=None, side_char="L", is_arm=False, offset_m=0.0018, rep_u=1.2,
    ))
    parts.append(_skin_flush_limb_band(
        f"{gid}_tat_shin_L",
        l_knee_j + (l_ank_j - l_knee_j) * 0.16,
        l_knee_j + (l_ank_j - l_knee_j) * 0.70,
        -0.90 * math.pi, 0.90 * math.pi, 13, 19, p_lime, "_heri/leg_lime",
        bvh=None, side_char="L", is_arm=False, offset_m=0.0018, rep_u=1.0,
    ))

    return _heri_compile(gid, "Heri's Barefoot Woven Hinggi Anklets & Sacred Leg Tattoos", "feet", parts)


def _build_heri_spine_totem_train(sex: str) -> Dict[str, Any]:
    """Slot 6 (`back`): `isl_{s}_heri_spine_totem_train`
    1. Unbroken 9-Vertebra Bleached Leviathan Dorsal Spine-Column (`Spine2`/`Spine1`/`Spine`, `0.0` `Head` weight!)
       measured across paraspinal ridges (`|x| <= 0.05`) + lumbar lordosis compensation so ALL 9 vertebrae stand out in
       bold, rhythmic 3D relief from beneath the crimson nape-bow right down to the waist!
    2. Solid Royal Madder-Crimson `Hinggi` Waist-Train (`cloth` simulated behind legs) edged at the bottom with 9
       sculpted 3D oval 24k gold leaf/disc pendants!"""
    gid = f"isl_{sex}_heri_spine_totem_train"
    WAIST, CROTCH = core.WAIST, core.CROTCH

    p_bone = P("heri_leviathan_bone", 0.0, [], [PN(0.0, 1.0, "heri_bone_suture", "heri_leviathan_bone", "heri_bone_shadow", 0)], fabric="shell.nacre")
    p_cord = P("heri_coir_cord", 0.04, fabric="straw.plaited")
    p_train = P("heri_train_crimson", 0.0, [], [PN(0.0, 1.0, "heri_train_solid", "heri_ariki_gold", "heri_train_crimson", 0)], fabric="cloth.linen")

    parts: List[Any] = []

    # --- A. 9 Articulated 3D Anatomical Bleached Leviathan Vertebrae (`v_i = 0..8`) ---
    n_vert = 9
    z_v_top = core.TOP + 0.008
    z_v_bot = WAIST + 0.036
    z_s2_lo = float(J("Spine2")[2]) - 0.025
    z_s1_lo = float(J("Spine1")[2]) - 0.025

    spine_anchors: List[np.ndarray] = []
    for vi in range(n_vert):
        uv = vi / float(n_vert - 1)
        zv = z_v_top * (1.0 - uv) + z_v_bot * uv
        # Sample paraspinal muscle crests (`|x| <= 0.055`, `y > 0.02`) + posture lordosis pad on lower thoracic/lumbar!
        para_m = (core.CO[:, 1] > 0.02) & (np.abs(core.CO[:, 0]) <= 0.055) & (np.abs(core.CO[:, 2] - min(zv, core.TOP - 0.004)) <= 0.024)
        if para_m.any():
            y_crest = float(np.percentile(core.CO[para_m, 1], 96))
        else:
            y_crest = float(spine_at(min(max(zv, CROTCH), core.TOP))[1]) + 0.092
        # Extra outward arch over lower-T / lumbar lordosis (`uv >= 0.35`) so idle posture NEVER swallows vertebrae 5..8!
        lumbar_boost = 0.034 * (math.sin(math.pi * max(0.0, (uv - 0.32) / 0.68)) ** 0.85)
        p_base = np.array([0.0, y_crest + 0.015 + lumbar_boost, zv], dtype=np.float64)
        spine_anchors.append(p_base)

        if zv >= z_s2_lo:
            rj = "Spine2"
        elif zv >= z_s1_lo:
            rj = "Spine1"
        else:
            rj = "Spine"

        env = 0.84 + 0.26 * math.sin(math.pi * min(1.0, (uv + 0.14) * 0.90))
        span_x = 0.072 * env
        spinous_y = 0.055 * env

        centrum = blob(
            f"{gid}_vert_body_{vi}",
            p_base + np.array([0.0, 0.011, 0.0]),
            (0.054 * env, 0.038 * env, 0.044 * env),
            p_bone,
            n=12,
            rows=6,
            out=BACK_DIR,
            rigid_joint=rj,
        )
        centrum.role = "drape"
        centrum.no_conform = True
        _tag_pbr(centrum, pattern="nacre/shell-inlay", pat_albedo_mix=0.20, roughness=0.35, metallic=0.0)
        parts.append(centrum)

        for sd, tag in ((-1.0, "R"), (1.0, "L")):
            tp0 = p_base + np.array([sd * 0.016, 0.010, -0.002])
            tp1 = p_base + np.array([sd * (span_x * 0.58), 0.025 * env, 0.006])
            tp2 = p_base + np.array([sd * span_x, 0.036 * env, 0.016])
            proc = horn(f"{gid}_vert_tp_{vi}_{tag}", [tp0, tp1, tp2], 0.020 * env, 0.012 * env, p_bone, n=10, rows=5, rigid_joint=rj)
            for r_p in range(proc.P.shape[0]):
                c_p = proc.P[r_p].mean(axis=0)
                proc.P[r_p, :, 2] = c_p[2] + (proc.P[r_p, :, 2] - c_p[2]) * 0.62
                proc.P[r_p, :, 1] = c_p[1] + (proc.P[r_p, :, 1] - c_p[1]) * 1.18
            proc.no_conform = True
            proc.role = "drape"
            _tag_pbr(proc, pattern="nacre/shell-inlay", pat_albedo_mix=0.20, roughness=0.35, metallic=0.0)
            parts.append(proc)

        sp0 = p_base + np.array([0.0, 0.018, 0.004])
        sp1 = p_base + np.array([0.0, 0.018 + spinous_y * 0.62, -0.008])
        sp2 = p_base + np.array([0.0, 0.018 + spinous_y, -0.026])
        n_sp = horn(f"{gid}_vert_sp_{vi}", [sp0, sp1, sp2], 0.017 * env, 0.0080 * env, p_bone, n=10, rows=5, rigid_joint=rj)
        for r_s in range(n_sp.P.shape[0]):
            c_s = n_sp.P[r_s].mean(axis=0)
            n_sp.P[r_s, :, 0] = c_s[0] + (n_sp.P[r_s, :, 0] - c_s[0]) * 0.55
        n_sp.no_conform = True
        n_sp.role = "drape"
        _tag_pbr(n_sp, pattern="nacre/shell-inlay", pat_albedo_mix=0.20, roughness=0.34, metallic=0.0)
        parts.append(n_sp)

    cord_seg = tube(f"{gid}_spine_cord", [p + np.array([0.0, 0.008, 0.0]) for p in spine_anchors], 0.0090, p_cord, n=8, rigid_joint="Spine1")
    cord_seg.no_conform = True
    cord_seg.role = "drape"
    parts.append(cord_seg)

    # --- B. Solid Deep Madder-Crimson Royal `Hinggi` Waist-Train + 9 Sculpted Oval 24k Gold Disc-Pendants ---
    R_tr, C_tr = 26, 23
    Q_tr = np.zeros((R_tr, C_tr, 3), dtype=np.float64)
    z_tr_top = WAIST + 0.018
    z_tr_bot = 0.048
    train_len = z_tr_top - z_tr_bot

    glute_m = (np.abs(core.CO[:, 0]) <= 0.15) & (np.abs(core.CO[:, 2] - CROTCH) <= 0.05) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140

    for ri in range(R_tr):
        ur = ri / float(R_tr - 1)
        pz_base = z_tr_top - train_len * ur
        c_sp = spine_at(max(pz_base, CROTCH))
        ro_w = np.array([0.0, 0.30, max(pz_base, CROTCH)], dtype=np.float64)
        h_w = first_hit(ro_w, np.array([0.0, -1.0, 0.0]), maxd=0.28, bvh=core.BVH_T)
        y_waist_bk = (0.30 - float(h_w)) if (h_w is not None and 0.04 < (0.30 - float(h_w)) < 0.24) else float(c_sp[1]) + 0.095

        if pz_base >= CROTCH:
            t_g = (z_tr_top - pz_base) / max(z_tr_top - CROTCH, 1e-4)
            y_mid = (y_waist_bk + 0.022) * (1.0 - t_g) + (y_glute + 0.052) * t_g
        else:
            t_l = (CROTCH - pz_base) / max(CROTCH - z_tr_bot, 1e-4)
            y_mid = (y_glute + 0.052) + 0.135 * (t_l ** 1.28)

        half_w = 0.118 + 0.195 * (ur ** 0.92)
        for ci in range(C_tr):
            uc = (ci / float(C_tr - 1)) * 2.0 - 1.0
            px = uc * half_w
            # Gentle forward cup behind calves (`-0.028` max so bare thighs & shins stay 100% unobstructed in front!)
            wrap_fwd = -0.028 * (uc * uc) * (0.4 + 0.6 * ur)
            pleat_t = 0.0055 * math.cos(uc * math.pi * 6.0) * (0.3 + 0.7 * ur)
            oval_lobe = -0.028 * max(0.0, math.cos(uc * math.pi * 9.0)) * max(0.0, (ur - 0.88) / 0.12)
            arc_drop = -0.022 * (1.0 - 0.65 * uc * uc) * max(0.0, (ur - 0.82) / 0.18)
            gold_step = 0.0040 * max(0.0, (ur - 0.88) / 0.12)
            Q_tr[ri, ci] = [px, y_mid + wrap_fwd + pleat_t + gold_step, max(0.026, pz_base + arc_drop + oval_lobe)]

    grp_tr = ["helper-skirt" if float(Q_tr[k, :, 2].mean()) < CROTCH + 0.02 else "body" for k in range(R_tr)]
    train_pt = Part(f"{gid}_hinggi_train", Q_tr, False, grp_tr, p_train, role="drape")
    train_pt.cloth = {"start": 2, "stiff": 0.78, "layer": 2}
    train_pt.no_conform = True
    _tag_pbr(
        train_pt,
        pattern="islander/tapa",
        pat_albedo_mix=0.12,
        pat_normal_mix=0.75,
        relief="pleated_hakama",
        pbr_bands=[(train_len - 0.11, train_len + 0.04, 0.96, 0.20)],
    )
    parts.append(train_pt)

    return _heri_compile(
        gid,
        "Heri's Leviathan-Vertebrae Dorsal Totem & Trailing Hinggi Train",
        "back",
        parts,
    )


def build_heri_for_sex(sex: str) -> List[Dict[str, Any]]:
    return [
        _build_heri_leviathan_crown(sex),
        _build_heri_hinggi_pectoral(sex),
        _build_heri_gold_wristlets(sex),
        _build_heri_royal_malo(sex),
        _build_heri_shell_anklets(sex),
        _build_heri_spine_totem_train(sex),
    ]


# ===========================================================================================================
# 4. `islanders` MANIFEST OVERLAY (`18` CORE TIERS PRESERVED 100% + `heri_exile_king` STRICTLY LAST!)
# ===========================================================================================================

def _heri_outfit_for_sex(s: str) -> Dict[str, Any]:
    return {
        "head":        f"isl_{s}_heri_leviathan_crown",
        "torso":       f"isl_{s}_heri_hinggi_pectoral",
        "gloves":      f"isl_{s}_heri_gold_wristlets",
        "legs":        f"isl_{s}_heri_royal_malo",
        "feet":        f"isl_{s}_heri_shell_anklets",
        "back":        f"isl_{s}_heri_spine_totem_train",
        "region":      "hetanini",
        "type":        "important_npc",
        "godot_native": True,
        "hair":        "hair_s2_03_swept_back_medium",
        "beard":       None,
        "scale":       1.04,
        "skin":        ["#584036", "#64483c"],
        "hair_colors": ["#0f0c0a", "#181310"],
        "eye_colors":  ["#e6ae2c", "#d89e2a"],
        "hold": {
            "R": "msh_isl_valapo_war_paddle",
        },
    }


def _build_islanders_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_raw if p["id"] == CULTURE_ID))
    base_entry["godot_native"] = True

    orig_tiers = [[str(tid), float(w)] for tid, w in base_entry["tiers"] if str(tid) != "heri_exile_king"]
    pos_sum = round(sum(w for _, w in orig_tiers if w > 0.0), 6)
    assert abs(pos_sum - 1.0) < 1e-6, f"islanders positive crowd shares sum to {pos_sum} != 1.000000!"
    orig_tiers.append(["heri_exile_king", 0.0])

    seen_zero = False
    for tid, w in orig_tiers:
        if w == 0.0:
            seen_zero = True
        elif seen_zero:
            raise AssertionError(f"Positive tier {tid} placed after 0.0-share tier in islanders!")

    base_entry["tiers"] = orig_tiers
    base_entry.setdefault("tier_labels", {})["heri_exile_king"] = "Heri · Exile King of Hetānini"
    base_entry["outfits"]["male"]["heri_exile_king"] = _heri_outfit_for_sex("m")
    base_entry["outfits"]["female"]["heri_exile_king"] = _heri_outfit_for_sex("f")
    return base_entry


def _verify_compiled_glbs_and_manifest(
    people_entry: Dict[str, Any],
    male_items: List[Dict[str, Any]],
    female_items: List[Dict[str, Any]],
) -> None:
    assert len(people_entry["tiers"]) == 19
    assert people_entry["tiers"][-1] == ["heri_exile_king", 0.0]
    assert len(male_items) == 6 and len(female_items) == 6

    core_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    core_f = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    m_ids = {**core_m, **{it["id"]: it["slot"] for it in male_items}}
    f_ids = {**core_f, **{it["id"]: it["slot"] for it in female_items}}
    props_db = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}

    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        assert len(people_entry["outfits"][sex_key]) == 19
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L", "sheath"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in props_db, f"Missing prop {pid} in {sex_key}.{tid}"
                    if tid == "heri_exile_king":
                        assert props_db[pid].get("people") == "islanders", f"Heri prop {pid} must belong to islanders!"

    for it in male_items + female_items:
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing GLB or GSH1: {gp}"
        j, _ = glbio.read_glb(gp.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        for req_attr in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req_attr in at, f"Missing {req_attr} in {it['id']}"
        assert len(j.get("textures", [])) >= 3
        assert it.get("made_by") == "godot_native_v2" and it.get("crease_uv2") is True


def main() -> None:
    t0 = time.perf_counter()
    with heri_motif_scope():
        print("[islanders_heri_native] Compiling 6 mpfb_male garments for Heri, Exile King of Hetānini...")
        set_body("mpfb_male")
        male_items = build_heri_for_sex("m")

        print("[islanders_heri_native] Compiling 6 mpfb_female counterpart garments (`isl_f_heri_*`)...")
        set_body("mpfb_female")
        female_items = build_heri_for_sex("f")

    people_entry = _build_islanders_people_entry()
    _verify_compiled_glbs_and_manifest(people_entry, male_items, female_items)

    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="islanders",
    )


if __name__ == "__main__":
    main()
