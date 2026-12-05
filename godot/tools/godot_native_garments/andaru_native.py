#!/usr/bin/env python3
"""100% Godot-Native `andaru` (`Andaru · Throne Ash-Nomads`) Wardrobe Builder (`andaru_native.py`).

Builds the standalone `andaru` culture (`10` symmetric M+F social/martial tiers x `6` slots x `2` bodies
= `120` 1K PBR + `UV2` beveled `.glb` + `.gshapes.bin` pieces, prefix `and_{m,f}_*`), showcasing 100% of:
  - All 10 `msh_ash_nomad_*` held weapons, shields, and crescent-blade scabbard (`people == "andaru"` in `props.json`)
  - All 10 bespoke Andaru & Ash-Nomad 1K PBR pattern sheets on disk (`patterns/andaru/*`, `patterns/ashnomad/*`)
  - Canonical Throne rheolith & ash-plume materials (`biomes/rheolith/PLAN.md` §6.3, `biomes/throne/NOTES.md`,
    `LORE.md` §6.17, `openworld/TRADE-GEMINI.md`): flaked tachylite/obsidian (`stone.obsidian.pancake_flaked`),
    scarab/crawler carapace (`leather.chitin.carapace`, `armor.lamellar.chitin`), smoked camelid/crawler hides,
    acid-proofed brimstone-quilted wool, tarnished volcanic silver/electrum/copper, coiled fume-horns, and
    bioluminescent amber/chartreuse chitin `cagebulb` lanterns (`emissive`!).

Strict Non-Interference & Rig Safety:
  - `torso` pieces strictly clamped `z <= core.TOP - 0.008` (zero collar/neck bunching)
  - `0` `Head` (or `face_*`) bone weights on all non-`head` slots (`torso`, `back`, `gloves`, `legs`, `feet`)
  - Writes ONLY `godot/tools/godot_native_garments/out/andaru_manifest.json` + `pieces/{mpfb_male,mpfb_female}/and_*`
  - `0` files touched in `core/charactermodels/`.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/andaru_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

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

import glbio  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crest, horn, brim  # noqa: E402
from garments.types.accoutrements import tube as _acc_tube, rosette  # noqa: E402

from chichani_native import (  # noqa: E402
    BACK_DIR,
    _flat,
    _tag_pbr,
    _dense_surface_pts,
    _pre_expand_trunk_for_sleeves,
    _tapered_sleeves,
    _proud_gorget,
    _proud_pauldrons,
    _proud_baldric,
    _proud_belt,
    _centerline_medallion,
    _sealed_gloves,
    _tucked_trousers,
    _proud_boots,
    _spherical_skull_bowl,
    _extrude_nape_guard_from_bowl,
    _brow_band,
    _dorsal_pad,
    _dorsal_box,
    _lock_dorsal,
    _dorsal_cape,
)
from tabisti_native import _outside_in_litham_veil  # noqa: E402


CULTURE_ID = "andaru"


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
# 1. ANDARU (`Andaru · Throne Ash-Nomads`) PALETTE & ALL 10 ON-DISK BESPOKE PATTERN SHEETS
# ===========================================================================================================
AND_PALETTE_HEX: Dict[str, str] = {
    "and_tachylite":       "#23262a",  # Flaked obsidian-tachylite volcanic glass (#242b2d / #1f1a18)
    "and_soot_wool":       "#1c1917",  # Soot-black felted ash-wool & breather veil (#1b1815)
    "and_cinder_taupe":    "#6d6055",  # Sun-cured ash-camelid & round-shield rawhide (#6a6560 / #63594d)
    "and_ash_buckskin":    "#8e7659",  # Smoked ash-cured crawler/grazer buckskin (#8b6f52 / #9f8e82)
    "and_carapace_umber":  "#473423",  # Scarab & giant-crawler chitin carapace (#463e34 / #362e24)
    "and_carapace_olive":  "#2b2f26",  # Oval-shell dark olive-black carapace (#1b1f1e)
    "and_brimstone_gold":  "#d9ad2b",  # Rift brimstone sulfur yellow-gold
    "and_electrum_gold":   "#cfa044",  # Throne volcanic gold & alluvial electrum inlay
    "and_volc_silver":     "#b8bec4",  # Tarnished cupelled volcanic silver
    "and_fume_copper":     "#9c5b34",  # Tarnished fumarole native copper / bronze
    "and_ember_rust":      "#b84818",  # Pyre-thistle & Ranj resin ember-rust
    "and_ranj_crimson":    "#8c241b",  # Cured wild Ranj resin cake crimson
    "and_nazca_slate":     "#465d7e",  # Ash-nomad indigo-slate (`fret-band.blue` / `nazca-panel.blue`)
    "and_throat_ochre":    "#b5823c",  # `šrūt-skinni` siloxane fumarole-lip ochre
    "and_cagebulb_amber":  "#ffca28",  # Bioluminescent chitin `cagebulb` warm amber core
    "and_cagebulb_lime":   "#c2f232",  # Bioluminescent chitin `cagebulb` chartreuse-lime lantern glow
}

AND_PATTERNS: Dict[str, str] = {
    "and_brimstone_weave": "andaru/brimstone-plume-weave",
    "and_tachylite_scale": "andaru/obsidian-tachylite-scale",
    "and_fret_band":       "ashnomad/fret-band",
    "and_fret_blue":       "ashnomad/fret-band.blue",
    "and_lining_crawlers": "ashnomad/lining-crawlers",
    "and_lining_ember":    "ashnomad/lining-ember",
    "and_med_giant":       "ashnomad/medallion-giant",
    "and_med_sun":         "ashnomad/medallion-sun",
    "and_nazca_panel":     "ashnomad/nazca-panel",
    "and_nazca_blue":      "ashnomad/nazca-panel.blue",
}
_AND_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_andaru_patterns() -> None:
    for k, rel in AND_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Andaru/Ash-Nomad pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_and_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _AND_MOTIF_CACHE:
        rel = AND_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _AND_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _AND_MOTIF_CACHE[key]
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
def andaru_motif_scope():
    verify_andaru_patterns()
    register_palette(AND_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in AND_PATTERNS:
            return _sample_and_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. NECK/HEAD BUNCHING PREVENTION & CHITIN `CAGEBULB` / FUME-HORN GEOMETRY HELPERS
# ===========================================================================================================
def _low_neckline_band(name: str, paint: Any, host_parts: Any) -> Part:
    """Snug neckline trim strictly on `trunk` (`r <= 0.088 m`, `z <= core.TOP - 0.011`, zero wide shoulder hula-hoop!)."""
    z_hi = core.TOP - 0.011
    z_lo = core.TOP - 0.030
    trunk_only = [ _flat([host_parts])[0] ] if _flat([host_parts]) else []
    nb = _proud_belt(name, z_lo, z_hi, paint, trunk_only, clearance=0.0045)
    nb.P[..., 2] = np.minimum(nb.P[..., 2], z_hi)
    # Clamp radial extent around spine so neckline trim never flares out across wide poncho yokes
    for ri in range(nb.P.shape[0]):
        c2 = spine_at(min(float(nb.P[ri, :, 2].mean()), core.TOP))[:2]
        dx = nb.P[ri, :, 0] - c2[0]
        dy = nb.P[ri, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        r_cap = 0.088
        over = rr > r_cap
        if np.any(over):
            nb.P[ri, over, 0] = c2[0] + dx[over] * (r_cap / rr[over])
            nb.P[ri, over, 1] = c2[1] + dy[over] * (r_cap / rr[over])
    return nb


def _safe_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.090, v_point: float = 0.022) -> Part:
    """Proud `role='band'` pectoral gorget/yoke strictly clamped `z <= core.TOP - 0.010` to eliminate neck bunching."""
    g = _proud_gorget(name, width, paint, host_parts, drop=drop, v_point=v_point)
    g.P[..., 2] = np.minimum(g.P[..., 2], core.TOP - 0.010)
    return g


def _hip_cagebulb_lantern(gid: str, host_parts: Any, frame_paint: Any, bulb_paint: Any, glow_hex: str = "#c2f232", side_x: float = 1.0) -> List[Part]:
    """Bioluminescent chitin `cagebulb` hip/belt lantern (ribbed carapace cap + base + glowing core)."""
    surf = _dense_surface_pts(host_parts)
    z_c = core.WAIST - 0.018
    c2 = spine_at(z_c)[:2]
    ang = side_x * 0.44 * math.pi
    u_xy = np.array([math.sin(ang), -math.cos(ang)], dtype=np.float64)
    r_hit = 0.145
    if surf is not None and len(surf):
        zm = np.abs(surf[:, 2] - z_c) <= 0.028
        if zm.any():
            tv = surf[zm, :2] - c2[None, :]
            tr = np.hypot(tv[:, 0], tv[:, 1])
            sec = (tv @ u_xy) / np.maximum(tr, 1e-6) >= math.cos(0.35)
            if sec.any():
                r_hit = float(tr[sec].max())
    ctr = np.array([c2[0] + u_xy[0] * (r_hit + 0.026), c2[1] + u_xy[1] * (r_hit + 0.026), z_c], dtype=np.float64)
    core_bulb = _tag_pbr(
        tube(f"{gid}_bulb_core", [ctr + np.array([0.0, 0.0, -0.032]), ctr + np.array([0.0, 0.0, 0.032])], [0.020, 0.022], bulb_paint, n=12),
        emissive=glow_hex, emissive_energy=2.4, roughness=0.16,
    )
    cap_top = tube(f"{gid}_cage_top", [ctr + np.array([0.0, 0.0, 0.028]), ctr + np.array([0.0, 0.0, 0.046])], [0.026, 0.010], frame_paint, n=12)
    cap_bot = tube(f"{gid}_cage_bot", [ctr + np.array([0.0, 0.0, -0.044]), ctr + np.array([0.0, 0.0, -0.028])], [0.012, 0.026], frame_paint, n=12)
    pts = [core_bulb, cap_top, cap_bot]
    for k_r in range(4):
        ra = k_r * (0.5 * math.pi)
        off = np.array([math.cos(ra) * 0.023, math.sin(ra) * 0.023, 0.0])
        pts.append(tube(f"{gid}_rib_{k_r}", [ctr + off + np.array([0.0, 0.0, -0.030]), ctr + off + np.array([0.0, 0.0, 0.030])], 0.0038, frame_paint, n=6))
    for pt in pts:
        pt.role = "band"
        pt.no_conform = True
    return pts


def _dorsal_cagebulb_rig(gid: str, pm: np.ndarray, frame_paint: Any, bulb_paint: Any, glow_hex: str = "#ffca28") -> List[Part]:
    """Dorsal chitin lantern-cage housing a glowing bioluminescent `cagebulb` above the pack."""
    c = pm + np.array([0.0, 0.048, 0.035], dtype=np.float64)
    bulb = _tag_pbr(
        tube(f"{gid}_dorsal_bulb", [c + np.array([0.0, 0.0, -0.055]), c + np.array([0.0, 0.0, 0.055])], [0.034, 0.038], bulb_paint, n=14, rigid_joint="Spine2"),
        emissive=glow_hex, emissive_energy=2.5, roughness=0.16,
    )
    top_c = tube(f"{gid}_dorsal_cap_hi", [c + np.array([0.0, 0.0, 0.050]), c + np.array([0.0, 0.0, 0.082])], [0.044, 0.014], frame_paint, n=14, rigid_joint="Spine2")
    bot_c = tube(f"{gid}_dorsal_cap_lo", [c + np.array([0.0, 0.0, -0.078]), c + np.array([0.0, 0.0, -0.050])], [0.018, 0.042], frame_paint, n=14, rigid_joint="Spine2")
    ribs = [bulb, top_c, bot_c]
    for kr in range(4):
        ang = (kr + 0.5) * (0.5 * math.pi)
        off = np.array([math.cos(ang) * 0.039, math.sin(ang) * 0.039, 0.0])
        ribs.append(tube(f"{gid}_dorsal_rib_{kr}", [c + off + np.array([0.0, 0.0, -0.052]), c + off + np.array([0.0, 0.0, 0.052])], 0.0050, frame_paint, n=6, rigid_joint="Spine2"))
    return ribs


def _coiled_fume_horn_shoulder(gid: str, horn_paint: Any, band_paint: Any) -> List[Part]:
    """Coiled crawler/ram acoustic fume-reader horn seated on the left shoulder (`LeftArm`-weighted pauldron space)."""
    piv = J("LeftArm").copy()
    pts = []
    n_pts = 9
    for i in range(n_pts):
        t = i / float(n_pts - 1)
        th = t * 1.65 * math.pi
        rad = 0.052 - 0.022 * t
        px = float(piv[0]) + 0.042 + 0.020 * t
        py = float(piv[1]) + math.sin(th) * rad
        pz = min(core.TOP - 0.014, float(piv[2]) + 0.018 + math.cos(th) * rad * 0.72)
        pts.append(np.array([px, py, pz], dtype=np.float64))
    coil = horn(f"{gid}_fume_coil", np.array(pts), 0.024, 0.006, horn_paint, n=12, rows=16, rigid_joint="LeftArm")
    coil.no_conform = True
    coil.role = "pauldron"
    ferrule = tube(f"{gid}_fume_mouth", [pts[0] - np.array([0.012, 0.0, 0.0]), pts[1]], [0.027, 0.025], band_paint, n=12, rigid_joint="LeftArm")
    ferrule.no_conform = True
    ferrule.role = "pauldron"
    return [coil, ferrule]


def _wide_ash_brim_hood(gid: str, hood_paint: Any, brim_paint: Any, veil_paint: Optional[Any] = None) -> List[Part]:
    """Wide ash-shedding brimmed hood for pyre-thistle & acid-drizzle gathering (`Head`-rigid)."""
    bowl = _spherical_skull_bowl(f"{gid}_hood_bowl", hood_paint, f_brow=0.64, ease=0.0190, bulge=0.008)
    b_disc = brim(f"{gid}_ash_brim", 0.66, 0.076, brim_paint, droop=0.024, rows=6, n=40)
    b_disc.rigid_joint = "Head"
    nape = _extrude_nape_guard_from_bowl(f"{gid}_hood_capelet", bowl, hood_paint, drop=0.076, flare=0.032, span_cols=23)
    out = [bowl, b_disc, nape]
    if veil_paint is not None:
        out.append(_outside_in_litham_veil(f"{gid}_hood_veil", veil_paint))
    return out


def _ash_goggles(gid: str, frame_paint: Any, lens_paint: Any) -> List[Part]:
    """Dual obsidian-slit ash-storm goggles seated cleanly forward of the brow/nose bridge (`>= +20 mm` outside-in)."""
    a, b, up, bk, left, _, f_eyes, _, _, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    c_eye_ax = a + up * ((float(f_eyes) + 0.02) * h_span)
    out: List[Part] = []
    for sx, tag in ((-1.0, "L"), (1.0, "R")):
        az = sx * 0.24
        d_r = math.cos(az) * fwd + math.sin(az) * rgt
        t_in = first_hit(c_eye_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
        r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.04 < (0.30 - float(t_in)) < 0.19) else 0.106
        p_rim = c_eye_ax + d_r * (r_sk + 0.022)
        out.append(rosette(f"{gid}_gog_rim_{tag}", p_rim, d_r, up, 0.024, frame_paint, n=14, thick=0.010, rigid_joint="Head"))
        out.append(rosette(f"{gid}_gog_lens_{tag}", p_rim + d_r * 0.004, d_r, up, 0.017, lens_paint, n=14, thick=0.006, rigid_joint="Head"))
    return out


def _strip_head_weights_and_clamp_torso_glb(glb_path: Path, slot: str, z_max_torso: float) -> None:
    """Guarantee `0` `Head` / `face_*` weights on non-`head` slots and `y_gltf <= z_max_torso` on `torso`."""
    raw_bytes = glb_path.read_bytes()
    j, b = glbio.read_glb(raw_bytes)
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    changed = False

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    # 1. Enforce glTF Y (character Z) <= z_max_torso on `slot == 'torso'`
    if slot == "torso" and "POSITION" in at:
        pos_acc = j["accessors"][at["POSITION"]]
        P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float32).copy()
        if float(P_arr[:, 1].max()) > z_max_torso:
            P_arr[:, 1] = np.minimum(P_arr[:, 1], np.float32(z_max_torso))
            pos_acc["min"] = [float(x) for x in P_arr.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P_arr.max(axis=0)]
            pos_bv = pos_acc["bufferView"]
            j["bufferViews"][pos_bv].pop("byteStride", None)
            bv_blobs[pos_bv] = np.ascontiguousarray(P_arr).tobytes()
            changed = True

    # 2. Strip any `Head` or `face_*` weights on non-`head` slots (`torso`, `back`, `gloves`, `legs`, `feet`)
    if slot != "head" and j.get("skins") and "JOINTS_0" in at and "WEIGHTS_0" in at:
        sk_joints = j["skins"][0]["joints"]
        j_names = [str(j["nodes"][ni].get("name", "")).replace("mixamorig:", "").replace("mixamorig_", "") for ni in sk_joints]
        head_set = {
            idx for idx, nm in enumerate(j_names)
            if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
        }
        if head_set:
            fallback_idx = next((idx for idx, nm in enumerate(j_names) if nm == "Spine2"), 0)
            j_acc = j["accessors"][at["JOINTS_0"]]
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            j_dt = glbio.CT[j_acc["componentType"]]
            J0 = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int32).copy()
            W_f = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32).copy()

            bad_mask = np.isin(J0, list(head_set)) & (W_f > 0.0)
            if bad_mask.any():
                rows_bad = np.nonzero(bad_mask.any(axis=1))[0]
                for vr in rows_bad:
                    acc_fb = 0.0
                    fb_slot = -1
                    for k in range(4):
                        if int(J0[vr, k]) in head_set:
                            acc_fb += float(W_f[vr, k])
                            J0[vr, k] = 0
                            W_f[vr, k] = 0.0
                        elif int(J0[vr, k]) == fallback_idx and fb_slot < 0:
                            fb_slot = k
                    if acc_fb > 0.0:
                        if fb_slot >= 0:
                            W_f[vr, fb_slot] += acc_fb
                        else:
                            zero_k = int(np.argmin(W_f[vr]))
                            J0[vr, zero_k] = fallback_idx
                            W_f[vr, zero_k] += acc_fb

                j_bv = j_acc["bufferView"]
                j["bufferViews"][j_bv].pop("byteStride", None)
                bv_blobs[j_bv] = np.ascontiguousarray(J0.astype(j_dt)).tobytes()

                w_sum = np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6)
                W_n = np.clip(W_f / w_sum, 0.0, 1.0)
                if w_acc["componentType"] == 5121:
                    W_i = np.clip(np.rint(W_n * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    w_bv = w_acc["bufferView"]
                    j["bufferViews"][w_bv].pop("byteStride", None)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    w_bv = w_acc["bufferView"]
                    j["bufferViews"][w_bv].pop("byteStride", None)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_n.astype(np.float32)).tobytes()
                changed = True

    if not changed:
        return

    buf_parts: List[bytes] = []
    off = 0
    for kbv, bv_meta in enumerate(j["bufferViews"]):
        data = bv_blobs[kbv]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_meta["byteOffset"] = off
        bv_meta["byteLength"] = len(data)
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


def _and_compile(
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
    z_torso_cap = float(core.TOP) - 0.0095
    for pt in flat_pts:
        if slot == "torso" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], z_torso_cap)
        elif slot == "back" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], float(core.TOP) + 0.020)
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pnt = getattr(pt, "paint", None) or {}
        if pnt.get("bands") and "pbr_bands" not in pbr_d:
            _, len_m = pt.lengths()
            len_m = max(float(len_m), 1e-4)
            p_bands = []
            for b_tup in pnt.get("bands", []):
                if len(b_tup) >= 5 and isinstance(b_tup[0], str):
                    where_b, f0_b, f1_b, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    is_gold = (fg_arr[0] > 0.32 and fg_arr[1] > 0.16 and fg_arr[0] > fg_arr[2] * 1.55)
                    is_silver = (fg_arr.min() > 0.42 and (fg_arr.max() - fg_arr.min()) < 0.10)
                    if is_gold or is_silver:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f1_b)
                        if z1_b > z0_b:
                            p_bands.append((z0_b, z1_b, 0.90, 0.26))
            if p_bands:
                pbr_d["pbr_bands"] = p_bands
        pt.pbr = pbr_d

    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    glb_disk = GODOT_CHAR_DIR / ent["glb"]
    _strip_head_weights_and_clamp_torso_glb(glb_disk, slot=slot, z_max_torso=float(core.TOP) - 0.0082)
    return ent


# ===========================================================================================================
# 3. TEN SYMMETRIC M/F ANDARU TIERS (`10 x 6 x 2 = 120` 1K PBR PIECES, ALL 10 PROPS & ALL 10 PATTERNS)
# ===========================================================================================================
ANDARU_TIER_SPECS: List[Tuple[str, float, str, Dict[str, str]]] = [
    (
        "cinder_flock_herder",
        0.160000,
        "Andaru Cinder-Savanna Flock Herder",
        {"R": "msh_ash_nomad_herding_staff", "L": "msh_ash_nomad_buckler"},
    ),
    (
        "pyre_thistle_gatherer",
        0.140000,
        "Andaru Pyre-Thistle & Wild Ranj Gatherer",
        {"R": "msh_ash_nomad_hatchet", "L": "msh_ash_nomad_oval_shell_shield"},
    ),
    (
        "sulfur_rift_delver",
        0.120000,
        "Andaru Sulfur-Rift Brimstone & Saltu Delver",
        {"R": "msh_ash_nomad_hatchet", "L": "msh_ash_nomad_round_shield"},
    ),
    (
        "fume_horn_scout",
        0.110000,
        "Andaru Throat-Skin Augur & Fume-Horn Scout",
        {"R": "msh_ash_nomad_obsidian_blade", "L": "msh_ash_nomad_buckler"},
    ),
    (
        "tachylite_scale_skirmisher",
        0.100000,
        "Andaru Tachylite-Scale Rift Skirmisher",
        {"R": "msh_ash_nomad_obsidian_blade", "L": "msh_ash_nomad_oval_shell_shield"},
    ),
    (
        "scarab_carapace_warden",
        0.090000,
        "Andaru Scarab-Carapace Graben Warden",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_curved_shield"},
    ),
    (
        "nazca_plume_outrider",
        0.080000,
        "Andaru Nazca-Plume Ash-Dune Outrider",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_scabbard"},
    ),
    (
        "cagebulb_lantern_guide",
        0.080000,
        "Andaru Cagebulb CO2-Hollow & Plume Guide",
        {"R": "msh_ash_nomad_herding_staff", "L": "msh_ash_nomad_tall_panel_shield"},
    ),
    (
        "rheolith_panel_vanguard",
        0.070000,
        "Andaru Rheolith Obsidian-and-Chitin Vanguard",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_tall_panel_shield"},
    ),
    (
        "throne_cinder_khan",
        0.050000,
        "Andaru Sovereign Cinder-Khan of the Plume",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_curved_shield"},
    ),
]


def _tier_01_cinder_flock_herder(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """1. `cinder_flock_herder` — `msh_ash_nomad_herding_staff` + `msh_ash_nomad_buckler`, `ashnomad/fret-band`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_felt = P("and_cinder_taupe", 0.06, [
        B("bottom", 0.0, 0.052, "and_fret_band", "and_brimstone_gold", "and_soot_wool", 0.05),
    ], [PN(0.0, 1.0, "and_fret_band", "and_ash_buckskin", "and_cinder_taupe", 0.18)], fabric="cloth.wool.fulled")
    p_buck = P("and_ash_buckskin", 0.05, [
        B("bottom", 0.0, 0.024, "solid", "and_carapace_umber"),
    ], fabric="leather.buckskin")
    p_soot = P("and_soot_wool", 0.06, [
        B("bottom", 0.0, 0.018, "solid", "and_ember_rust"),
    ], fabric="cloth.tent.black")
    p_copper = P("and_fume_copper", 0.03, fabric="metal.bronze")

    gid_h = f"and_{s}_cinder_herder_scarf"
    cap = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_felt, f_brow=0.64, ease=0.0185), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    coil = _tag_pbr(_brow_band(gid_h + "_band", p_buck, f0=0.64, f1=0.79, ease=0.022), pattern="ashnomad/fret-band", pat_albedo_mix=0.45)
    scarf = _outside_in_litham_veil(gid_h + "_breather", p_soot)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", cap, p_felt, drop=0.066, flare=0.022)
    items.append(_and_compile(gid_h, "Andaru Fret-Woven Herder Wrap & Ash-Breather Scarf", "head", [cap, coil, scarf, nape], covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_cinder_herder_poncho"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.011, WAIST - 0.058, 0.020, p_felt, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/fret-band", pat_albedo_mix=0.58,
    )
    slvs = _tapered_sleeves(gid_t, p_buck)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    poncho_yoke = _tag_pbr(_safe_gorget(gid_t + "_poncho_yoke", 0.118, p_felt, [trunk], drop=0.098, v_point=0.028), pattern="ashnomad/fret-band", pat_albedo_mix=0.62)
    ncol = _low_neckline_band(gid_t + "_neck", p_buck, [trunk, poncho_yoke])
    baldric = _proud_baldric(gid_t + "_sling", p_buck, [trunk, poncho_yoke], width=0.046, clearance=0.0104)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_soot, [trunk, baldric], clearance=0.0102), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    buckle = _centerline_medallion(gid_t + "_buckle", WAIST - 0.004, 0.024, p_copper, [trunk, belt])
    items.append(_and_compile(gid_t, "Andaru Fret-Band Fulled Ash-Wool Herder Poncho", "torso", [trunk, slvs, poncho_yoke, ncol, baldric, belt, buckle]))

    gid_g = f"and_{s}_cinder_herder_wraps"
    items.append(_and_compile(gid_g, "Andaru Smoked-Buckskin Herder Wrist-Wraps", "gloves", _sealed_gloves(gid_g, p_buck, p_soot)))

    gid_l = f"and_{s}_cinder_herder_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_soot, bag=0.014), pattern="ashnomad/fret-band", pat_albedo_mix=0.38)
    items.append(_and_compile(gid_l, "Andaru Soot-Wool & Fret-Cuffed Savanna Trousers", "legs", trw, legged=True))

    gid_f = f"and_{s}_cinder_herder_gaiters"
    items.append(_and_compile(gid_f, "Andaru Buckskin Ash-Gaiter Herding Boots", "feet", _proud_boots(gid_f, p_soot, p_buck, cuff_paint=p_felt, top=0.39)))

    gid_b = f"and_{s}_cinder_herder_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_buck, host_torso=[trunk])
    bag_pt, pc = _dorsal_box(gid_b + "_scrip", pm, -0.02, 0.0, 0.15, 0.19, 0.054, p_felt)
    _tag_pbr(bag_pt, pattern="ashnomad/fret-band", pat_albedo_mix=0.55)
    gourd = tube(gid_b + "_water_skin", [pc + np.array([-0.075, 0.018, -0.06]), pc + np.array([0.075, 0.018, 0.08])], [0.028, 0.020], p_buck, n=12, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Savanna Herder Ration Scrip & Water-Gourd", "back", _lock_dorsal([pad_pts, bag_pt, gourd])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_02_pyre_thistle_gatherer(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """2. `pyre_thistle_gatherer` — `msh_ash_nomad_hatchet` + `msh_ash_nomad_oval_shell_shield`, `lining-crawlers`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_crawl = P("and_carapace_umber", 0.05, [
        B("bottom", 0.0, 0.048, "and_lining_crawlers", "and_ember_rust", "and_carapace_olive", 0.05),
    ], [PN(0.0, 1.0, "and_lining_crawlers", "and_ember_rust", "and_carapace_umber", 0.18)], fabric="cloth.canvas.oiled")
    p_shell = P("and_carapace_olive", 0.04, [
        B("bottom", 0.0, 0.016, "solid", "and_ember_rust"),
    ], fabric="leather.chitin.carapace")
    p_reed = P("and_ash_buckskin", 0.07, [
        B("top", 0.0, 0.020, "solid", "and_ranj_crimson"),
    ], fabric="straw.reed.plaited")
    p_ranj = P("and_ranj_crimson", 0.04, fabric="leather.cuir_bouilli")

    gid_h = f"and_{s}_pyre_gatherer_hood"
    h_pts = _wide_ash_brim_hood(gid_h, p_crawl, p_reed, veil_paint=P("and_soot_wool", 0.05, fabric=COTTON))
    _tag_pbr(h_pts[0], pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.52)
    items.append(_and_compile(gid_h, "Andaru Wide-Brim Ash-Shedding Gatherer Hood", "head", h_pts, covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_pyre_gatherer_apron"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.021, p_crawl, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.60,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_reed), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = _safe_gorget(gid_t + "_thorn_bib", 0.114, p_shell, [trunk], drop=0.092, v_point=0.024)
    ncol = _low_neckline_band(gid_t + "_neck", p_ranj, [trunk, yoke])
    belt = _tag_pbr(_proud_belt(gid_t + "_apron_cinch", WAIST - 0.042, WAIST + 0.032, p_ranj, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.48)
    vial = _centerline_medallion(gid_t + "_ranj_cake", CHEST + 0.012, 0.028, p_ranj, [trunk, yoke])
    items.append(_and_compile(gid_t, "Andaru Crawler-Lined Pyre-Thistle Harvesting Apron-Coat", "torso", [trunk, slvs, yoke, ncol, belt, vial]))

    gid_g = f"and_{s}_pyre_gatherer_gloves"
    items.append(_and_compile(gid_g, "Andaru Carapace-Backed Pyre-Thorn Harvesting Gloves", "gloves", _sealed_gloves(gid_g, p_shell, p_ranj)))

    gid_l = f"and_{s}_pyre_gatherer_leggings"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_crawl, bag=0.012), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.46)
    tas = hinged_tassets(gid_l, p_shell, trim_paint=p_ranj, lames=2, ease=0.024)
    items.append(_and_compile(gid_l, "Andaru Oiled-Canvas Leggings & Thorn-Guard Apron Flaps", "legs", [trw, tas], legged=True))

    gid_f = f"and_{s}_pyre_gatherer_boots"
    items.append(_and_compile(gid_f, "Andaru Oval-Shell & Buckskin Scrub-Wader Boots", "feet", _proud_boots(gid_f, p_shell, p_crawl, cuff_paint=p_reed)))

    gid_b = f"and_{s}_pyre_gatherer_creel"
    pad_pts, pm = _dorsal_pad(gid_b, p_crawl, host_torso=[trunk])
    creel = tube(gid_b + "_creel", [pm + np.array([0.0, 0.038, -0.10]), pm + np.array([0.0, 0.046, 0.11])], [0.068, 0.082], p_reed, n=16, rigid_joint="Spine2")
    thistle_l = tube(gid_b + "_pyre_sprig_l", [pm + np.array([-0.035, 0.048, 0.09]), pm + np.array([-0.055, 0.058, 0.17])], [0.018, 0.010], p_ranj, n=8, rigid_joint="Spine2")
    thistle_r = tube(gid_b + "_pyre_sprig_r", [pm + np.array([0.035, 0.048, 0.09]), pm + np.array([0.055, 0.058, 0.17])], [0.018, 0.010], P("and_ember_rust", 0.04, fabric="cloth.felt.boiled"), n=8, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Plaited Pyre-Thistle & Wild Ranj Creel", "back", _lock_dorsal([pad_pts, creel, thistle_l, thistle_r])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_03_sulfur_rift_delver(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """3. `sulfur_rift_delver` — `msh_ash_nomad_hatchet` + `msh_ash_nomad_round_shield`, `andaru/brimstone-plume-weave` + `cagebulb`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brim = P("and_carapace_umber", 0.05, [
        B("bottom", 0.0, 0.046, "and_fret_band", "and_brimstone_gold", "and_soot_wool", 0.05),
    ], [PN(0.0, 1.0, "and_brimstone_weave", "and_brimstone_gold", "and_carapace_umber", 0.20)], fabric="cloth.quilted")
    p_alkali = P("and_cinder_taupe", 0.04, [
        B("bottom", 0.0, 0.020, "solid", "and_brimstone_gold"),
    ], fabric="cloth.oiled.alkali")
    p_chitin = P("and_carapace_umber", 0.04, fabric="leather.chitin.carapace")
    p_bulb = P("and_cagebulb_lime", 0.01, fabric="armor.biogel.vat")

    gid_h = f"and_{s}_sulfur_delver_cowl"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cowl", p_brim, f_brow=0.64, ease=0.0188), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.58)
    brow = _brow_band(gid_h + "_band", p_alkali, f0=0.64, f1=0.79, ease=0.0225)
    veil = _outside_in_litham_veil(gid_h + "_fume_veil", p_alkali)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_alkali, drop=0.068, flare=0.024)
    items.append(_and_compile(gid_h, "Andaru Brimstone-Quilted Cowl & Alkali Fume-Filter Veil", "head", [bowl, brow, veil, nape], covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_sulfur_delver_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.022, p_brim, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.62,
    )
    slvs = _tapered_sleeves(gid_t, p_alkali)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _safe_gorget(gid_t + "_acid_capelet", 0.116, p_alkali, [trunk], drop=0.092, v_point=0.022)
    ncol = _low_neckline_band(gid_t + "_neck", p_chitin, [trunk, gor])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.030, p_chitin, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.50)
    lantern_pts = _hip_cagebulb_lantern(gid_t + "_cagebulb", [trunk, belt], p_chitin, p_bulb, glow_hex="#c2f232", side_x=1.0)
    items.append(_and_compile(gid_t, "Andaru Brimstone-Plume Quilted Coat & Chitin Cagebulb Belt-Lantern", "torso", [trunk, slvs, gor, ncol, belt, lantern_pts]))

    gid_g = f"and_{s}_sulfur_delver_mitts"
    items.append(_and_compile(gid_g, "Andaru Alkali-Oiled Brimstone Delver Gauntlets", "gloves", _sealed_gloves(gid_g, p_chitin, p_alkali)))

    gid_l = f"and_{s}_sulfur_delver_trousers"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_alkali, bag=0.012), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.44)
    items.append(_and_compile(gid_l, "Andaru Acid-Proofed Brimstone-Weave Rift Trousers", "legs", trw, legged=True))

    gid_f = f"and_{s}_sulfur_delver_boots"
    sole_p = P("and_tachylite", 0.04, fabric="leather.cuir_bouilli")
    items.append(_and_compile(gid_f, "Andaru Heavy Cuir-Bouilli Fumarole-Crust Delver Boots", "feet", _proud_boots(gid_f, sole_p, p_chitin, cuff_paint=p_brim)))

    gid_b = f"and_{s}_sulfur_delver_hod"
    pad_pts, pm = _dorsal_pad(gid_b, p_alkali, host_torso=[trunk])
    hod_pt, pc = _dorsal_box(gid_b + "_sulfur_hod", pm, -0.02, 0.0, 0.16, 0.20, 0.058, p_chitin)
    cake_l = rosette(gid_b + "_brim_cake_l", pc + np.array([-0.042, 0.032, 0.03]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.038, P("and_brimstone_gold", 0.05, fabric="stone.obsidian.pancake_flaked"), n=12, thick=0.014, rigid_joint="Spine2")
    cake_r = rosette(gid_b + "_saltu_pouch_r", pc + np.array([0.042, 0.032, -0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.036, p_brim, n=12, thick=0.014, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Dorsal Sulfur-Hod & Saltu Gag-Cake Kit", "back", _lock_dorsal([pad_pts, hod_pt, cake_l, cake_r])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_04_fume_horn_scout(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """4. `fume_horn_scout` — `msh_ash_nomad_obsidian_blade` + `msh_ash_nomad_buckler`, coiled horn shoulder, `fret-band.blue`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_blue = P("and_nazca_slate", 0.05, [
        B("bottom", 0.0, 0.046, "and_fret_blue", "and_brimstone_gold", "and_nazca_slate", 0.05),
    ], [PN(0.0, 1.0, "and_fret_blue", "and_ash_buckskin", "and_nazca_slate", 0.18)], fabric=WOOL)
    p_throat = P("and_throat_ochre", 0.05, [
        B("bottom", 0.0, 0.020, "solid", "and_tachylite"),
    ], fabric="leather.buckskin")
    p_horn = P("and_carapace_umber", 0.04, [
        B("top", 0.0, 0.014, "solid", "and_fume_copper"),
    ], fabric="armor.lamellar.horn")
    p_obs = P("and_tachylite", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_cop = P("and_fume_copper", 0.03, fabric="metal.bronze")

    gid_h = f"and_{s}_fume_scout_turban"
    turban_b = _tag_pbr(_spherical_skull_bowl(gid_h + "_turban", p_blue, f_brow=0.65, ease=0.0195, bulge=0.010), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.58)
    wrap_b = _tag_pbr(_brow_band(gid_h + "_coil", p_throat, f0=0.65, f1=0.82, ease=0.0235, flare=0.005), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.52)
    gogs = _ash_goggles(gid_h, p_cop, p_obs)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_tail", turban_b, p_blue, drop=0.068, flare=0.022)
    items.append(_and_compile(gid_h, "Andaru Ash-Turban & Obsidian-Slit Fume Goggles", "head", [turban_b, wrap_b, gogs, nape], covers_hair=True))

    gid_t = f"and_{s}_fume_scout_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_jerkin", TOP - 0.011, WAIST - 0.058, 0.020, p_throat, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.50,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_blue), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.54)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_gorget(gid_t + "_shawl", 0.112, p_blue, [trunk], drop=0.088, v_point=0.020), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.58)
    ncol = _low_neckline_band(gid_t + "_neck", p_cop, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_horn, [trunk, gor])
    fume_horn = _coiled_fume_horn_shoulder(gid_t, p_horn, p_cop)
    baldric = _proud_baldric(gid_t + "_baldric", p_horn, [trunk, gor], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_blue, [trunk, baldric], clearance=0.0104), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.56)
    items.append(_and_compile(gid_t, "Andaru Fume-Horn Shoulder Jerkin & Throat-Skin Augur Baldric", "torso", [trunk, slvs, gor, ncol, plds, fume_horn, baldric, belt]))

    gid_g = f"and_{s}_fume_scout_bracers"
    items.append(_and_compile(gid_g, "Andaru Horn-Splint & Slate-Fret Scout Bracers", "gloves", _sealed_gloves(gid_g, p_horn, p_throat, finger_paint=p_cop)))

    gid_l = f"and_{s}_fume_scout_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_blue, bag=0.014), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.46)
    items.append(_and_compile(gid_l, "Andaru Blue-Fret Wind-Runner Breeches", "legs", trw, legged=True))

    gid_f = f"and_{s}_fume_scout_boots"
    items.append(_and_compile(gid_f, "Andaru Soft-Soled Lava-Ridge Scout Boots", "feet", _proud_boots(gid_f, p_obs, p_throat, cuff_paint=p_blue)))

    gid_b = f"and_{s}_fume_scout_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.12, p_blue, [trunk, gor, baldric, belt]), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.62)
    items.append(_and_compile(gid_b, "Andaru Blue-Fret Plume-Wind Scout Mantle", "back", [cp]))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_05_tachylite_scale_skirmisher(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """5. `tachylite_scale_skirmisher` — `msh_ash_nomad_obsidian_blade` + `msh_ash_nomad_oval_shell_shield`, `obsidian-tachylite-scale`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_tachy = P("and_tachylite", 0.03, [
        B("top", 0.0, 0.012, "solid", "and_ash_buckskin"),
        B("bottom", 0.0, 0.016, "and_fret_band", "and_brimstone_gold", "and_carapace_umber", 0.05),
    ], [PN(0.0, 1.0, "and_tachylite_scale", "and_ash_buckskin", "and_tachylite", 0.16)], fabric="stone.obsidian.pancake_flaked")
    p_shell = P("and_carapace_olive", 0.04, [
        B("bottom", 0.0, 0.014, "solid", "and_brimstone_gold"),
    ], fabric="leather.chitin.carapace")
    p_hide = P("and_ash_buckskin", 0.05, fabric="leather.buckskin")

    gid_h = f"and_{s}_tachylite_skirmisher_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_tachy, f_brow=0.64, ease=0.0185), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.52)
    brow = _tag_pbr(_brow_band(gid_h + "_brow", p_shell, f0=0.64, f1=0.79, ease=0.0225), pattern="ashnomad/fret-band", pat_albedo_mix=0.50)
    veil = _outside_in_litham_veil(gid_h + "_nasal_veil", P("and_soot_wool", 0.05, [B("bottom", 0.0, 0.014, "solid", "and_brimstone_gold")], fabric="cloth.tent.black"))
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_tachy, drop=0.068, flare=0.022)
    items.append(_and_compile(gid_h, "Andaru Tachylite-Scale Casque & Ash Nasal-Veil", "head", [bowl, brow, veil, nape], covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_tachylite_skirmisher_corselet"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_corselet", TOP - 0.011, WAIST - 0.058, 0.022, p_tachy, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.62,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_hide), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.42)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_gorget(gid_t + "_gorget", 0.114, p_shell, [trunk], drop=0.090, v_point=0.024), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.45)
    ncol = _low_neckline_band(gid_t + "_neck", p_shell, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_tachy, [trunk, gor])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_hide, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    disc = _centerline_medallion(gid_t + "_tachy_boss", CHEST + 0.014, 0.032, p_tachy, [trunk, gor])
    items.append(_and_compile(gid_t, "Andaru Flaked Obsidian-Tachylite Lamellar Corselet", "torso", [trunk, slvs, gor, ncol, plds, belt, disc]))

    gid_g = f"and_{s}_tachylite_skirmisher_vambraces"
    items.append(_and_compile(gid_g, "Andaru Tachylite-Splint Skirmisher Vambraces", "gloves", _sealed_gloves(gid_g, p_tachy, p_hide)))

    gid_l = f"and_{s}_tachylite_skirmisher_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_tachy, bag=0.012), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.45)
    tas = _tag_pbr(hinged_tassets(gid_l, p_tachy, trim_paint=p_shell, lames=3, ease=0.025), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.50)
    items.append(_and_compile(gid_l, "Andaru Smoked-Hide Breeches & Tachylite-Scale Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"and_{s}_tachylite_skirmisher_greaves"
    items.append(_and_compile(gid_f, "Andaru Tachylite & Oval-Carapace Skirmisher Greaves", "feet", _proud_boots(gid_f, p_tachy, p_shell, cuff_paint=p_hide)))

    gid_b = f"and_{s}_tachylite_skirmisher_quiver"
    pad_pts, pm = _dorsal_pad(gid_b, p_hide, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_knap_kit", pm, -0.02, 0.0, 0.14, 0.19, 0.052, p_shell)
    jav1 = tube(gid_b + "_dart_1", [pc + np.array([-0.03, 0.028, -0.10]), pc + np.array([0.04, 0.032, 0.16])], [0.008, 0.006], p_tachy, n=8, rigid_joint="Spine2")
    jav2 = tube(gid_b + "_dart_2", [pc + np.array([-0.01, 0.030, -0.10]), pc + np.array([0.06, 0.034, 0.15])], [0.008, 0.006], p_tachy, n=8, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Obsidian-Dart Case & Knapping Kit", "back", _lock_dorsal([pad_pts, case_pt, jav1, jav2])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_06_scarab_carapace_warden(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """6. `scarab_carapace_warden` — `msh_ash_nomad_crescent_blade` + `msh_ash_nomad_curved_shield`, `chitin.carapace` + `lining-ember`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_scarab = P("and_carapace_umber", 0.04, [
        B("top", 0.0, 0.012, "solid", "and_fume_copper"),
        B("bottom", 0.0, 0.016, "solid", "and_ember_rust"),
    ], fabric="leather.chitin.carapace")
    p_ember = P("and_ember_rust", 0.05, [
        B("bottom", 0.0, 0.046, "and_lining_ember", "and_brimstone_gold", "and_ember_rust", 0.05),
    ], [PN(0.0, 1.0, "and_lining_ember", "and_brimstone_gold", "and_carapace_umber", 0.18)], fabric="cloth.quilted.diamond")
    p_cop = P("and_fume_copper", 0.03, fabric="metal.bronze")

    gid_h = f"and_{s}_scarab_warden_casque"
    bowl = _spherical_skull_bowl(gid_h + "_thorax_bowl", p_scarab, f_brow=0.645, ease=0.0185)
    brow = _tag_pbr(_brow_band(gid_h + "_ember_brow", p_ember, f0=0.645, f1=0.79, ease=0.0225), pattern="ashnomad/lining-ember", pat_albedo_mix=0.55)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_chitin_nape", bowl, p_scarab, drop=0.072, flare=0.025)
    comb = crest(gid_h + "_scarab_horn", 0.030, p_scarab, host_part=bowl)
    a, b, up, bk, left = head_frame()
    mandibles = [
        tube(f"{gid_h}_mand_{tg}", [
            a + (b - a) * 0.74 - bk * 0.102 + left * (sx * 0.034),
            a + (b - a) * 0.78 - bk * 0.130 + left * (sx * 0.018) + up * 0.016,
        ], [0.010, 0.004], p_cop, n=8, rigid_joint="Head")
        for sx, tg in ((-1.0, "R"), (1.0, "L"))
    ]
    items.append(_and_compile(gid_h, "Andaru Scarab-Carapace Mandible Warden Casque", "head", [bowl, brow, nape, comb, mandibles], covers_hair=True))

    gid_t = f"and_{s}_scarab_warden_cuirass"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_thorax", TOP - 0.011, WAIST - 0.058, 0.023, p_scarab, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/lining-ember", pat_albedo_mix=0.34,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ember), pattern="ashnomad/lining-ember", pat_albedo_mix=0.54)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _safe_gorget(gid_t + "_pronotum", 0.118, p_scarab, [trunk], drop=0.094, v_point=0.026)
    ncol = _low_neckline_band(gid_t + "_neck", p_cop, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_scarab, [trunk, gor], reach=0.22)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_ember, [trunk]), pattern="ashnomad/lining-ember", pat_albedo_mix=0.56)
    boss = _centerline_medallion(gid_t + "_scarab_seal", CHEST + 0.014, 0.034, p_cop, [trunk, gor])
    items.append(_and_compile(gid_t, "Andaru Sculpted Scarab-Thorax Chitin Cuirass", "torso", [trunk, slvs, gor, ncol, plds, belt, boss]))

    gid_g = f"and_{s}_scarab_warden_gauntlets"
    items.append(_and_compile(gid_g, "Andaru Scarab-Chitin & Copper Graben Gauntlets", "gloves", _sealed_gloves(gid_g, p_scarab, p_ember, finger_paint=p_cop)))

    gid_l = f"and_{s}_scarab_warden_skirt"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_ember, bag=0.014), pattern="ashnomad/lining-ember", pat_albedo_mix=0.56)
    tas = hinged_tassets(gid_l, p_scarab, trim_paint=p_cop, lames=4, ease=0.026)
    items.append(_and_compile(gid_l, "Andaru Ember-Lined Breeches & Elytra Chitin Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"and_{s}_scarab_warden_greaves"
    items.append(_and_compile(gid_f, "Andaru Scarab-Carapace & Copper Warden Greaves", "feet", _proud_boots(gid_f, p_scarab, p_scarab, cuff_paint=p_cop)))

    gid_b = f"and_{s}_scarab_warden_elytra"
    pad_pts, pm = _dorsal_pad(gid_b, p_ember, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_elytra_pack", pm, -0.01, 0.0, 0.16, 0.21, 0.056, p_scarab)
    dome = rosette(gid_b + "_scarab_dome", pc + np.array([0.0, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.076, p_scarab, n=18, thick=0.018, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Dorsal Scarab-Elytra Shield-Pack", "back", _lock_dorsal([pad_pts, case_pt, dome])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_07_nazca_plume_outrider(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """7. `nazca_plume_outrider` — `msh_ash_nomad_crescent_blade` + `msh_ash_nomad_scabbard`, `nazca-panel` & `nazca-panel.blue`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_nazca = P("and_carapace_umber", 0.05, [
        B("bottom", 0.0, 0.048, "and_fret_blue", "and_brimstone_gold", "and_nazca_slate", 0.05),
    ], [PN(0.0, 1.0, "and_nazca_panel", "and_ash_buckskin", "and_soot_wool", 0.18)], fabric="leather.cuir_bouilli")
    p_nazca_b = P("and_nazca_slate", 0.05, [
        B("bottom", 0.0, 0.044, "and_fret_blue", "and_volc_silver", "and_nazca_slate", 0.05),
    ], [PN(0.0, 1.0, "and_nazca_blue", "and_ash_buckskin", "and_nazca_slate", 0.18)], fabric=WOOL)
    p_silv = P("and_volc_silver", 0.02, fabric="metal.paktong.brushed")
    p_plume = P("and_ember_rust", 0.05, [B("top", 0.0, 0.020, "solid", "and_brimstone_gold")], fabric="plumage.feathers.raptor")

    gid_h = f"and_{s}_nazca_outrider_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_nazca, f_brow=0.645, ease=0.0185), pattern="ashnomad/nazca-panel", pat_albedo_mix=0.55)
    brow = _tag_pbr(_brow_band(gid_h + "_band", p_nazca_b, f0=0.645, f1=0.79, ease=0.0225), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_nazca, drop=0.068, flare=0.024)
    plume = crest(gid_h + "_raptor_plume", 0.036, p_plume, host_part=bowl)
    items.append(_and_compile(gid_h, "Andaru Raptor-Plumed Nazca-Panel Outrider Helm", "head", [bowl, brow, nape, plume], covers_hair=True))

    gid_t = f"and_{s}_nazca_outrider_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.021, p_nazca, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/nazca-panel", pat_albedo_mix=0.60,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_nazca_b), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.55)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_gorget(gid_t + "_yoke", 0.114, p_nazca_b, [trunk], drop=0.090, v_point=0.024), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    ncol = _low_neckline_band(gid_t + "_neck", p_silv, [trunk, gor])
    baldric = _proud_baldric(gid_t + "_scabbard_baldric", p_silv, [trunk, gor], width=0.050, clearance=0.0108)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_nazca, [trunk, baldric], clearance=0.0105), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.54)
    concho = _centerline_medallion(gid_t + "_bridle_boss", CHEST + 0.014, 0.030, p_silv, [trunk, gor, baldric])
    items.append(_and_compile(gid_t, "Andaru Nazca-Panel Riding Coat & Silver Scabbard Baldric", "torso", [trunk, slvs, gor, ncol, baldric, belt, concho]))

    gid_g = f"and_{s}_nazca_outrider_gloves"
    items.append(_and_compile(gid_g, "Andaru Silver-Studded Nazca Riding Gauntlets", "gloves", _sealed_gloves(gid_g, p_nazca, p_nazca_b, finger_paint=p_silv)))

    gid_l = f"and_{s}_nazca_outrider_chaps"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_nazca_b, bag=0.014), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    chaps = _tag_pbr(hinged_tassets(gid_l, p_nazca, trim_paint=p_silv, lames=3, ease=0.025), pattern="ashnomad/nazca-panel", pat_albedo_mix=0.52)
    items.append(_and_compile(gid_l, "Andaru Blue-Nazca Breeches & Split Cuir-Bouilli Riding Chaps", "legs", [trw, chaps], legged=True))

    gid_f = f"and_{s}_nazca_outrider_boots"
    items.append(_and_compile(gid_f, "Andaru Silver-Spurred Ash-Dune Riding Boots", "feet", _proud_boots(gid_f, P("and_tachylite", 0.04, fabric="leather.cuir_bouilli"), p_nazca, cuff_paint=p_silv, top=0.40)))

    gid_b = f"and_{s}_nazca_outrider_cape"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, p_nazca_b, [trunk, gor, baldric, belt]), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.60)
    items.append(_and_compile(gid_b, "Andaru Nazca-Panel Blue Outrider Trail-Cloak", "back", [cp]))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_08_cagebulb_lantern_guide(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """8. `cagebulb_lantern_guide` — `msh_ash_nomad_herding_staff` + `msh_ash_nomad_tall_panel_shield`, `cagebulb` + `medallion-sun`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_sun = P("and_cinder_taupe", 0.05, [
        B("bottom", 0.0, 0.048, "and_fret_band", "and_brimstone_gold", "and_soot_wool", 0.05),
    ], [PN(0.0, 1.0, "and_med_sun", "and_brimstone_gold", "and_carapace_umber", 0.18)], fabric="cloth.wool.fulled")
    p_silv = P("and_volc_silver", 0.02, [
        B("bottom", 0.0, 0.010, "solid", "and_brimstone_gold"),
    ], fabric="metal.paktong.brushed")
    p_chitin = P("and_carapace_umber", 0.04, fabric="leather.chitin.carapace")
    p_amber_bulb = P("and_cagebulb_amber", 0.01, fabric="glass.moonglass.leaded")

    gid_h = f"and_{s}_cagebulb_guide_mask"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cowl", p_sun, f_brow=0.64, ease=0.0188), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.54)
    brow = _brow_band(gid_h + "_silver_brow", p_silv, f0=0.64, f1=0.78, ease=0.022)
    resp = _outside_in_litham_veil(gid_h + "_silver_respirator", p_silv)
    gogs = _ash_goggles(gid_h, p_silv, p_amber_bulb)
    for gp in gogs[1::2]:
        _tag_pbr(gp, emissive="#ffca28", emissive_energy=1.8)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_sun, drop=0.068, flare=0.022)
    items.append(_and_compile(gid_h, "Andaru Silvered CO2-Hollow Respirator Mask & Sun-Cowl", "head", [bowl, brow, resp, gogs, nape], covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_cagebulb_guide_tabard"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tabard", TOP - 0.011, WAIST - 0.058, 0.021, p_sun, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/medallion-sun", pat_albedo_mix=0.62,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_chitin), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.44)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _safe_gorget(gid_t + "_silver_collar", 0.114, p_silv, [trunk], drop=0.090, v_point=0.022)
    ncol = _low_neckline_band(gid_t + "_neck", p_silv, [trunk, gor])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_chitin, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    hip_lamp = _hip_cagebulb_lantern(gid_t + "_hip_bulb", [trunk, belt], p_silv, p_amber_bulb, glow_hex="#ffca28", side_x=-1.0)
    sun_med = _tag_pbr(_centerline_medallion(gid_t + "_beacon_lens", CHEST + 0.014, 0.032, p_amber_bulb, [trunk, gor]), emissive="#ffca28", emissive_energy=2.2)
    items.append(_and_compile(gid_t, "Andaru Sun-Medallion Guide Tabard & Hip Cagebulb Lantern", "torso", [trunk, slvs, gor, ncol, belt, hip_lamp, sun_med]))

    gid_g = f"and_{s}_cagebulb_guide_gloves"
    items.append(_and_compile(gid_g, "Andaru Volcanic-Silver & Chitin Lantern-Bearer Gloves", "gloves", _sealed_gloves(gid_g, p_silv, p_chitin)))

    gid_l = f"and_{s}_cagebulb_guide_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_sun, bag=0.013), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.48)
    items.append(_and_compile(gid_l, "Andaru Sun-Medallion Fulled-Wool Guide Trousers", "legs", trw, legged=True))

    gid_f = f"and_{s}_cagebulb_guide_boots"
    items.append(_and_compile(gid_f, "Andaru Silver-Buckled Ash-Drift Guide Boots", "feet", _proud_boots(gid_f, p_chitin, p_sun, cuff_paint=p_silv)))

    gid_b = f"and_{s}_cagebulb_guide_beacon"
    pad_pts, pm = _dorsal_pad(gid_b, p_chitin, host_torso=[trunk])
    cage_pts = _dorsal_cagebulb_rig(gid_b, pm, p_chitin, p_amber_bulb, glow_hex="#ffca28")
    items.append(_and_compile(gid_b, "Andaru Dorsal Chitin Cagebulb Storm-Beacon Rig", "back", _lock_dorsal([pad_pts, cage_pts])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_09_rheolith_panel_vanguard(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """9. `rheolith_panel_vanguard` — `msh_ash_nomad_crescent_blade` + `msh_ash_nomad_tall_panel_shield`, `medallion-giant`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_giant = P("and_nazca_slate", 0.04, [
        B("top", 0.0, 0.012, "solid", "and_electrum_gold"),
        B("bottom", 0.0, 0.046, "and_fret_blue", "and_electrum_gold", "and_tachylite", 0.05),
    ], [PN(0.0, 1.0, "and_med_giant", "and_ash_buckskin", "and_nazca_slate", 0.18)], fabric="armor.lamellar.chitin")
    p_tachy = P("and_tachylite", 0.03, [
        B("bottom", 0.0, 0.014, "solid", "and_electrum_gold"),
    ], fabric="stone.obsidian.pancake_flaked")
    p_cop = P("and_fume_copper", 0.03, fabric="armor.lamellar.bronze")

    gid_h = f"and_{s}_rheolith_vanguard_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_giant, f_brow=0.645, ease=0.0185), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.50)
    brow = _brow_band(gid_h + "_tachy_brow", p_tachy, f0=0.645, f1=0.80, ease=0.0225)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_laminar_nape", bowl, p_giant, drop=0.074, flare=0.025)
    comb = crest(gid_h + "_chitin_crest", 0.032, p_cop, host_part=bowl)
    items.append(_and_compile(gid_h, "Andaru Crested Chitin-Plate & Obsidian Vanguard Helm", "head", [bowl, brow, nape, comb], covers_hair=True))

    gid_t = f"and_{s}_rheolith_vanguard_surcoat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_laminar", TOP - 0.011, WAIST - 0.058, 0.023, p_giant, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/medallion-giant", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_tachy), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.50)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _safe_gorget(gid_t + "_laminar_gorget", 0.118, p_tachy, [trunk], drop=0.094, v_point=0.025)
    ncol = _low_neckline_band(gid_t + "_neck", p_cop, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_giant, [trunk, gor], reach=0.22)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_cop, [trunk]), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.45)
    boss = _centerline_medallion(gid_t + "_giant_seal", CHEST + 0.014, 0.035, p_cop, [trunk, gor])
    items.append(_and_compile(gid_t, "Andaru Giant-Medallion Chitin-and-Obsidian Laminar Surcoat", "torso", [trunk, slvs, gor, ncol, plds, belt, boss]))

    gid_g = f"and_{s}_rheolith_vanguard_gauntlets"
    items.append(_and_compile(gid_g, "Andaru Heavy Chitin-Laminar Vanguard Gauntlets", "gloves", _sealed_gloves(gid_g, p_giant, p_tachy, finger_paint=p_cop)))

    gid_l = f"and_{s}_rheolith_vanguard_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_giant, bag=0.011), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.50)
    tas = hinged_tassets(gid_l, p_tachy, trim_paint=p_cop, lames=4, ease=0.026)
    items.append(_and_compile(gid_l, "Andaru Giant-Medallion Breeches & Obsidian Laminar Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"and_{s}_rheolith_vanguard_sabatons"
    items.append(_and_compile(gid_f, "Andaru Obsidian- & Chitin-Shod Vanguard Sabatons", "feet", _proud_boots(gid_f, p_tachy, p_giant, cuff_paint=p_cop, top=0.40)))

    gid_b = f"and_{s}_rheolith_vanguard_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_giant, host_torso=[trunk])
    plank_pt, pc = _dorsal_box(gid_b + "_panel_rack", pm, -0.01, 0.0, 0.17, 0.22, 0.056, p_giant)
    _tag_pbr(plank_pt, pattern="ashnomad/medallion-giant", pat_albedo_mix=0.60)
    mast = tube(gid_b + "_pennant_rod", [pc + np.array([0.0, 0.024, -0.09]), pc + np.array([0.0, 0.028, 0.16])], [0.010, 0.007], p_cop, n=8, rigid_joint="Spine2")
    items.append(_and_compile(gid_b, "Andaru Rheolith Tall-Panel War-Standard Pack", "back", _lock_dorsal([pad_pts, plank_pt, mast])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_10_throne_cinder_khan(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """10. `throne_cinder_khan` — `msh_ash_nomad_crescent_blade` + `msh_ash_nomad_curved_shield`, gold/silver tachylite + `medallion-sun` + `brimstone-plume-weave`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_khan_tachy = P("and_tachylite", 0.03, [
        B("top", 0.0, 0.014, "solid", "and_electrum_gold"),
        B("bottom", 0.0, 0.048, "and_fret_band", "and_electrum_gold", "and_tachylite", 0.05),
    ], [PN(0.0, 1.0, "and_tachylite_scale", "and_electrum_gold", "and_tachylite", 0.18)], fabric="stone.obsidian.pancake_flaked")
    p_gold = P("and_electrum_gold", 0.02, [
        B("bottom", 0.0, 0.010, "solid", "and_volc_silver"),
    ], fabric="metal.gold")
    p_silv = P("and_volc_silver", 0.02, fabric="metal.paktong.brushed")
    p_sun_broc = P("and_carapace_umber", 0.04, [
        B("bottom", 0.0, 0.052, "and_fret_band", "and_electrum_gold", "and_ranj_crimson", 0.05),
    ], [PN(0.0, 1.0, "and_med_sun", "and_electrum_gold", "and_ranj_crimson", 0.20)], fabric="cloth.brocade.damask")
    p_brim_cape = P("and_soot_wool", 0.04, [
        B("bottom", 0.0, 0.058, "and_fret_band", "and_electrum_gold", "and_ember_rust", 0.06),
    ], [PN(0.0, 1.0, "and_brimstone_weave", "and_electrum_gold", "and_carapace_umber", 0.22)], fabric="cloth.silk.golden_cable")

    gid_h = f"and_{s}_cinder_khan_crown"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_khan_tachy, f_brow=0.645, ease=0.0185), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.52)
    crown = _brow_band(gid_h + "_electrum_diadem", p_gold, f0=0.645, f1=0.81, ease=0.023, flare=0.008)
    mask = _outside_in_litham_veil(gid_h + "_khan_ash_mask", p_gold)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_silv, drop=0.074, flare=0.026)
    comb = crest(gid_h + "_sun_crest", 0.034, p_gold, host_part=bowl)
    items.append(_and_compile(gid_h, "Andaru Crowned Volcanic-Gold & Tachylite Cinder-Khan Mask", "head", [bowl, crown, mask, nape, comb], covers_hair=True, covers_face=True))

    gid_t = f"and_{s}_cinder_khan_panoply"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_panoply", TOP - 0.011, WAIST - 0.058, 0.023, p_khan_tachy, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_sun_broc), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.56)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_gorget(gid_t + "_sun_pectoral", 0.118, p_gold, [trunk], drop=0.096, v_point=0.026), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.38)
    ncol = _low_neckline_band(gid_t + "_neck", p_silv, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_gold, [trunk, gor], reach=0.22)
    baldric = _proud_baldric(gid_t + "_royal_sash", p_silv, [trunk, gor], width=0.050, clearance=0.0108)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_gold, [trunk, baldric], clearance=0.0106)
    sun_disc = _centerline_medallion(gid_t + "_sovereign_sun", CHEST + 0.014, 0.036, p_gold, [trunk, gor, baldric])
    items.append(_and_compile(gid_t, "Andaru Volcanic-Gold & Silver Tachylite Cinder-Khan Panoply", "torso", [trunk, slvs, gor, ncol, plds, baldric, belt, sun_disc]))

    gid_g = f"and_{s}_cinder_khan_gauntlets"
    items.append(_and_compile(gid_g, "Andaru Electrum- & Silver-Inlaid Tachylite Khan Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, p_khan_tachy, finger_paint=p_silv)))

    gid_l = f"and_{s}_cinder_khan_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_sun_broc, bag=0.014), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.56)
    tas = hinged_tassets(gid_l, p_khan_tachy, trim_paint=p_gold, lames=4, ease=0.026)
    items.append(_and_compile(gid_l, "Andaru Sun-Medallion Brocade Breeches & Gilded Tachylite Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"and_{s}_cinder_khan_sabatons"
    items.append(_and_compile(gid_f, "Andaru Volcanic-Gold & Tachylite Sovereign Sabatons", "feet", _proud_boots(gid_f, p_khan_tachy, p_gold, cuff_paint=p_silv, top=0.41)))

    gid_b = f"and_{s}_cinder_khan_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.10, p_brim_cape, [trunk, gor, baldric, belt]), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.60)
    items.append(_and_compile(gid_b, "Andaru Sovereign Brimstone-Plume & Sun-Gold Mantle", "back", [cp]))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


_TIER_BUILDERS = [
    _tier_01_cinder_flock_herder,
    _tier_02_pyre_thistle_gatherer,
    _tier_03_sulfur_rift_delver,
    _tier_04_fume_horn_scout,
    _tier_05_tachylite_scale_skirmisher,
    _tier_06_scarab_carapace_warden,
    _tier_07_nazca_plume_outrider,
    _tier_08_cagebulb_lantern_guide,
    _tier_09_rheolith_panel_vanguard,
    _tier_10_throne_cinder_khan,
]


def build_andaru_for_sex(sex_short: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    all_items: List[Dict[str, Any]] = []
    outfits_sex: Dict[str, Dict[str, Any]] = {}
    for (tid, _, _, hold_dict), fn in zip(ANDARU_TIER_SPECS, _TIER_BUILDERS):
        tier_items, slot_ids = fn(sex_short)
        all_items.extend(tier_items)
        outf: Dict[str, Any] = dict(slot_ids)
        outf["hold"] = dict(hold_dict)
        outf["godot_native"] = True
        outfits_sex[tid] = outf
    return all_items, outfits_sex


def main() -> None:
    t0 = time.perf_counter()
    with andaru_motif_scope():
        print("[andaru_native] Compiling 60 mpfb_male Andaru 1K PBR garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items, male_outfits = build_andaru_for_sex("m")

        print("[andaru_native] Compiling 60 mpfb_female Andaru 1K PBR garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items, female_outfits = build_andaru_for_sex("f")

    tiers_list = [[tid, round(float(w), 6)] for tid, w, _, _ in ANDARU_TIER_SPECS]
    tier_labels = {tid: lbl for tid, _, lbl, _ in ANDARU_TIER_SPECS}
    dec_sum = sum(Decimal(f"{w:.6f}") for _, w in tiers_list)
    assert dec_sum == Decimal("1.000000"), f"Andaru tier shares sum to {dec_sum} != 1.000000!"
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F, got {len(male_items)}M+{len(female_items)}F!"

    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }
    expected_andaru_props = {pid for pid, p in props_map.items() if p.get("people") == "andaru"}
    equipped_props = set()
    for sex_key, id_map, outf_map in (
        ("male", {it["id"]: it["slot"] for it in male_items}, male_outfits),
        ("female", {it["id"]: it["slot"] for it in female_items}, female_outfits),
    ):
        for tid, _, _, _ in ANDARU_TIER_SPECS:
            outf = outf_map[tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_key}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_map[pid]['hand']}, got {hk}"
                equipped_props.add(pid)
    assert expected_andaru_props.issubset(equipped_props), f"Missing Andaru props: {expected_andaru_props - equipped_props}"

    people_entry: Dict[str, Any] = {
        "id": "andaru",
        "name": "Andaru · Throne Ash-Nomads",
        "aliases": ["ash_nomads", "ashnomads", "throne_ash_nomads"],
        "region": "The Throne · Rheolith Ash-Plumes & Sulfur Rifts",
        "godot_native": True,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "The Andarū ('the wanderers' — LORE.md §6.17, biomes/throne/NOTES.md, biomes/rheolith/PLAN.md §6.3, "
            "openworld/TRADE-GEMINI.md): pastoralist ash-nomads, sulfur/brimstone/silver/gold rift-delvers, "
            "pyre-thistle & wild Ranj gatherers, shrūt-skinni fumarole augurs, and bioluminescent chitin cagebulb "
            "lantern-guides roaming The Throne's south-east ash-plumes and rheolith grabens (surface kin to the "
            "Chichani and subterranean Zeijani; 10 symmetric M+F 1K PBR tiers)."
        ),
        "ancestry": {
            "african": [0.15, 0.35],
            "asian": [0.35, 0.60],
            "caucasian": [0.15, 0.38],
        },
        "skin": ["#a88c74", "#8e735d", "#755d4b", "#5c483b"],
        "hair": ["#181412", "#26201c", "#3a322c", "#524942"],
        "eyes": ["#b35c20", "#8f401a", "#c97b28", "#472a1c"],
        "grey": 0.50,
        "beard": 0.28,
        "morph": {
            "cheek-bones-decr-incr": [0.12, 0.55],
            "eye-scale-decr-incr": [0.05, 0.35],
            "nose-hump-decr-incr": [0.05, 0.55],
        },
        "styles": {
            "male": [
                "braid01",
                "fourstrandbraid",
                "long01",
                "ponytail01",
                "culturalibre_hair_02",
                "short02",
            ],
            "female": [
                "braid01",
                "elvs_double_mh_braid",
                "fourstrandbraid",
                "elvs_braid_bun",
                "long01",
                "ponytail01",
                "rehmanpolanski_hair_bun_brown",
            ],
        },
        "tiers": tiers_list,
        "tier_labels": tier_labels,
        "outfits": {
            "male": male_outfits,
            "female": female_outfits,
        },
    }

    def _build_slimmed_ash_nomad_props() -> List[Dict[str, Any]]:
        """Slim overly thick Meshy `msh_ash_nomad_*` blades, staves, scabbard & shields into `pieces/props/and_slim_ash_nomad_*.glb`."""
        import glbio
        import struct as _struct

        slim_scales: Dict[str, Tuple[float, float, float]] = {
            "msh_ash_nomad_crescent_blade":    (0.32, 1.00, 0.84),
            "msh_ash_nomad_obsidian_blade":    (0.35, 1.00, 0.88),
            "msh_ash_nomad_hatchet":           (0.40, 1.00, 0.88),
            "msh_ash_nomad_herding_staff":     (0.34, 0.96, 0.66),
            "msh_ash_nomad_scabbard":          (0.36, 1.00, 0.82),
            "msh_ash_nomad_curved_shield":     (0.40, 1.00, 1.00),
            "msh_ash_nomad_oval_shell_shield": (0.24, 1.00, 1.00),
            "msh_ash_nomad_round_shield":      (0.32, 1.00, 1.00),
            "msh_ash_nomad_buckler":           (0.34, 1.00, 1.00),
            "msh_ash_nomad_tall_panel_shield": (0.32, 1.00, 1.00),
        }

        base_props = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
        out_dir = GODOT_CHAR_DIR / "pieces" / "props"
        out_dir.mkdir(parents=True, exist_ok=True)
        slimmed_entries: List[Dict[str, Any]] = []

        for bp in base_props:
            pid = str(bp.get("id", ""))
            if pid not in slim_scales:
                continue
            sc_vec = np.asarray(slim_scales[pid], dtype=np.float32)
            src_glb = GODOT_CHAR_DIR / str(bp["glb"])
            j_g, b_g = glbio.read_glb(src_glb.read_bytes())
            bin_mut = bytearray(b_g)

            for msh in j_g.get("meshes", []):
                for prim in msh.get("primitives", []):
                    attrs = prim.get("attributes", {})
                    if "POSITION" in attrs:
                        ai_p = int(attrs["POSITION"])
                        acc_p = j_g["accessors"][ai_p]
                        bv_p = j_g["bufferViews"][int(acc_p["bufferView"])]
                        pos = glbio.accessor(j_g, b_g, ai_p).astype(np.float32) * sc_vec[None, :]
                        acc_p["min"] = [float(x) for x in pos.min(axis=0)]
                        acc_p["max"] = [float(x) for x in pos.max(axis=0)]
                        off_p = int(bv_p.get("byteOffset", 0)) + int(acc_p.get("byteOffset", 0))
                        raw_p = np.ascontiguousarray(pos, dtype=np.float32).tobytes()
                        bin_mut[off_p:off_p + len(raw_p)] = raw_p
                    if "NORMAL" in attrs:
                        ai_n = int(attrs["NORMAL"])
                        acc_n = j_g["accessors"][ai_n]
                        if int(acc_n.get("componentType", 0)) == 5126 and int(j_g["bufferViews"][int(acc_n["bufferView"])].get("byteStride", 12)) == 12:
                            bv_n = j_g["bufferViews"][int(acc_n["bufferView"])]
                            nrm = glbio.accessor(j_g, b_g, ai_n).astype(np.float32) / sc_vec[None, :]
                            nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-6)
                            off_n = int(bv_n.get("byteOffset", 0)) + int(acc_n.get("byteOffset", 0))
                            raw_n = np.ascontiguousarray(nrm, dtype=np.float32).tobytes()
                            bin_mut[off_n:off_n + len(raw_n)] = raw_n

            slim_stem = pid.replace("msh_ash_nomad_", "and_slim_ash_nomad_")
            rel_glb = f"pieces/props/{slim_stem}.glb"
            dst_glb = GODOT_CHAR_DIR / rel_glb
            js_b = json.dumps(j_g, separators=(",", ":")).encode("utf-8")
            js_b += b" " * ((-len(js_b)) % 4)
            bin_pad = bytes(bin_mut) + b"\x00" * ((-len(bin_mut)) % 4)
            with open(dst_glb, "wb") as fh:
                fh.write(_struct.pack("<III", 0x46546C67, 2, 28 + len(js_b) + len(bin_pad)))
                fh.write(_struct.pack("<II", len(js_b), 0x4E4F534A) + js_b)
                fh.write(_struct.pack("<II", len(bin_pad), 0x004E4942) + bin_pad)

            p_over = copy.deepcopy(bp)
            p_over["glb"] = rel_glb
            p_over["people"] = "andaru"
            p_over["culture_label"] = "Andaru · Throne Ash-Nomads"
            p_over["godot_native"] = True
            slimmed_entries.append(p_over)

        print(f"[andaru_native] Slimmed {len(slimmed_entries)} Meshy Ash-Nomad weapons & shields -> and_slim_ash_nomad_*.glb")
        return slimmed_entries


    slim_props = _build_slimmed_ash_nomad_props()
    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=slim_props,
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
