#!/usr/bin/env python3
"""100% Godot-Native `ashnomad` ("Ash Nomads of the Plumelands") Wardrobe & Hero Preset Builder
(`godot/tools/godot_native_garments/ashnomad_native.py`).

Builds standalone culture `"ashnomad"` ("Ash Nomads of the Plumelands") with:
  - 10 symmetric M+F social/artisan/cavalry tiers x 6 slots x 2 bodies = 120 1K PBR + `UV2`-beveled
    `.glb` + `.gshapes.bin` pieces (prefix `ash_{m,f}_*`)
  - 4 Named Hero/PC presets (`named_characters`: 2 `ashnomad` + 2 `andaru`, plus `0.0`-share tier presets):
      1. `hero_plumelands_beetle_khan` (`ashnomad`, Plumelands High Beetle-Khan)
      2. `hero_ancestor_triskele_seer` (`ashnomad`, Ancestor-Pole Triskele Seer)
      3. `hero_throne_plume_archon`    (`andaru`, Throne Plume-Archon)
      4. `pc_staghorn_outrider`        (`andaru`, Recruitable Staghorn Outrider PC)

Canonical Visual Identity (`kits/catalog/krator-master-furniture-ashnomad.js`):
  - Distinct from settled `andaru` Throne kingdoms: mobile volcanic ash-plain herders & staghorn-beetle cavalry
    in charcoal-to-ash-grey peaked dust coats (`#24221f`, `#3a3733`, `#77736c`) with bold yellow (`#e6b830`),
    vermilion-red (`#c8401e`), and slate-blue (`#465d7e`) Nazca hummingbird/spiral/beetle panels & Dunmer
    key-and-step-fret borders (`core/materials/patterns/ashnomad/*`), sculpted 3D Gas-Giant & Triskele chest
    medallions, outside-in raycasted ash-screen goggles & breather veils (`_outside_in_litham_veil`), glossy
    lacquered staghorn-beetle & millipede chitin armor (`rough=0.16..0.26`), scaled ash-runner leather boots,
    and carved bone / black-iron hardware (court gilt-chitin & crimson/yellow silk on `ash_chieftain`).

Strict File Ownership & Rig Safety:
  - Clamps all `torso` necklines `z <= core.TOP - 0.008` (zero collar bunching)
  - Verifies `0` `Head` / `face_*` bone weights on all non-`head` slots (`torso`, `back`, `gloves`, `legs`, `feet`)
  - Writes ONLY `godot/tools/godot_native_garments/out/ashnomad_manifest.json` +
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/ash_*`.
  - Does NOT run `merge_native_overlay.py` or edit shared JSONs.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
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


CULTURE_ID = "ashnomad"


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
# 1. CANONICAL ASH NOMAD PALETTE (`krator-master-furniture-ashnomad.js`) & ALL 8 `patterns/ashnomad/*` SHEETS
# ===========================================================================================================

ASH_PALETTE_HEX: Dict[str, str] = {
    "ash_cloth_black":    "#24221f",  # Tent & dust-coat soot black (clothBlack)
    "ash_charcoal":       "#3a3733",  # Peaked nomad dust-coat charcoal felt (clothCharcoal)
    "ash_grey":           "#77736c",  # Weathered volcanic ash-grey cloth (clothAsh)
    "ash_grey_pale":      "#a8a39a",  # Pale pumice-ash trim & dust veil (clothAshPale)
    "ash_ochre":          "#d49a24",  # Warm Nazca ochre-gold textile dye (ochre)
    "ash_yellow":         "#e6b830",  # Bright Nazca & Dunmer step-fret yellow (yellow)
    "ash_vermilion":      "#c8401e",  # Bold tent-interior vermilion-scarlet (vermilion)
    "ash_red":            "#a82a1e",  # Deep step-fret madder-crimson (red)
    "ash_red_dark":       "#6e1a14",  # Grub-wine & court silk shadow crimson (redDark)
    "ash_slate_blue":     "#465d7e",  # Nazca-panel & fret-band indigo-slate (`fret-band.blue`, `nazca-panel.blue`)
    "ash_bone":           "#e2d6bc",  # Carved runner/beetle bone clasps & ancestor poles (bone)
    "ash_bone_dark":      "#b8a888",  # Aged smoked bone & horn (boneDark)
    "ash_chitin":         "#4a3a2a",  # Glossy staghorn-beetle carapace umber (chitin)
    "ash_chitin_dark":    "#2a2018",  # Deep lacquered millipede tergite black-brown (chitinDark)
    "ash_chitin_amber":   "#8a5a24",  # Court lacquered amber-shell elytra (chitinAmber)
    "ash_chitin_green":   "#3a4a30",  # Iridescent olive-green beetle scute (chitinGreen)
    "ash_runner_hide":    "#8a6444",  # Scaled six-legged ash-runner leather (hide)
    "ash_hide_smoked":    "#5a3e28",  # Smoked ash-cured saddle & boot hide (hideDark)
    "ash_iron_black":     "#2a2826",  # Forged black-iron hardware & bosses (ironBlack)
    "ash_court_gold":     "#c89a3a",  # Chieftain's hammered court gold & gilt mandibles (gold)
    "ash_clay_red":       "#9a4a30",  # Fired red-clay amphora & grease-lamp terracotta (clayRed)
    "ash_paper_gold":     "#e8c878",  # Oiled yellow lantern paper & talisman scroll (paper)
    "ash_grub_wine":      "#6a2030",  # Fermented crimson grub-wine stain (grubWine)
    "ash_obsidian":       "#212428",  # Knapped volcanic obsidian glass
}

ASH_PATTERNS: Dict[str, str] = {
    "ash_fret_band":       "ashnomad/fret-band",
    "ash_fret_blue":       "ashnomad/fret-band.blue",
    "ash_lining_crawlers": "ashnomad/lining-crawlers",
    "ash_lining_ember":    "ashnomad/lining-ember",
    "ash_med_giant":       "ashnomad/medallion-giant",
    "ash_med_sun":         "ashnomad/medallion-sun",
    "ash_nazca_panel":     "ashnomad/nazca-panel",
    "ash_nazca_blue":      "ashnomad/nazca-panel.blue",
    "ash_obsidian_scale":  "andaru/obsidian-tachylite-scale",
}
_ASH_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_ashnomad_patterns() -> None:
    for k, rel in ASH_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Ash-Nomad pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_ash_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _ASH_MOTIF_CACHE:
        rel = ASH_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _ASH_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _ASH_MOTIF_CACHE[key]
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
def ashnomad_motif_scope():
    verify_ashnomad_patterns()
    register_palette(ASH_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in ASH_PATTERNS:
            return _sample_ash_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. RIG-SAFE COLLAR/MEDALLION/CHITIN/GOGGLE HELPERS & STRICT `0` HEAD-BONE COMPILER WRAPPER
# ===========================================================================================================

def _low_neckline_band(name: str, paint: Any, host_parts: Any) -> Part:
    """Snug neckline trim strictly on `trunk` (`r <= 0.088 m`, `z <= core.TOP - 0.011`, zero collar bunching)."""
    z_hi = core.TOP - 0.011
    z_lo = core.TOP - 0.030
    trunk_only = [_flat([host_parts])[0]] if _flat([host_parts]) else []
    nb = _proud_belt(name, z_lo, z_hi, paint, trunk_only, clearance=0.0045)
    nb.P[..., 2] = np.minimum(nb.P[..., 2], z_hi)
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


def _safe_peaked_yoke(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.096, v_point: float = 0.030) -> Part:
    """Peaked Ashlander dust-coat shoulder yoke (`role='band'`) clamped `z <= core.TOP - 0.010`."""
    g = _proud_gorget(name, width, paint, host_parts, drop=drop, v_point=v_point)
    g.P[..., 2] = np.minimum(g.P[..., 2], core.TOP - 0.010)
    return g


def _lacquered_chitin_pbr(
    parts_or_part: Any,
    rough: float = 0.19,
    pattern: Optional[str] = None,
    pat_albedo_mix: float = 0.35,
    **extra_pbr: Any,
) -> Any:
    """Apply glossy `rough=0.16..0.26` clearcoated lacquer sheen (`metallic=0.0`) to staghorn/millipede chitin."""
    kw: Dict[str, Any] = {
        "roughness": round(float(np.clip(rough, 0.16, 0.26)), 3),
        "metallic": 0.0,
        "lacquer": True,
        "clearcoat": (0.86, 0.09),
    }
    if pattern:
        kw["pattern"] = pattern
        kw["pat_albedo_mix"] = pat_albedo_mix
    kw.update(extra_pbr)
    return _tag_pbr(parts_or_part, **kw)


def _gas_giant_chest_medallion(gid: str, z_c: float, rim_paint: Any, orb_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D Gas-Giant banded chest medallion + tilted planetary ring snapped to centerline (`+4 mm` proud)."""
    disc = _tag_pbr(_centerline_medallion(f"{gid}_gg_disc", z_c, 0.034, orb_paint, host_parts), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.68)
    ctr = disc.P.reshape(-1, 3).mean(axis=0)
    ring_pts = []
    for k in range(15):
        ang = k * (2.0 * math.pi / 14.0)
        rx = float(ctr[0]) + math.cos(ang) * 0.044
        ry = float(ctr[1]) - 0.004 - 0.005 * abs(math.cos(ang))
        rz = min(float(core.TOP) - 0.012, float(ctr[2]) + math.sin(ang) * 0.022 + 0.010 * math.cos(ang))
        ring_pts.append(np.array([rx, ry, rz], dtype=np.float64))
    halo = tube(f"{gid}_gg_ring", ring_pts, 0.0042, rim_paint, n=8)
    halo.role = "band"
    halo.no_conform = True
    return [disc, halo]


def _triskele_chest_medallion(gid: str, z_c: float, spiral_paint: Any, backing_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D Ash-Nomad `triskele` (three-spirals) emblem over dark chitin/cloth disc."""
    base = _centerline_medallion(f"{gid}_trisk_base", z_c, 0.033, backing_paint, host_parts)
    ctr = base.P.reshape(-1, 3).mean(axis=0)
    out: List[Part] = [base]
    for arm_i in range(3):
        base_a = arm_i * (2.0 * math.pi / 3.0) + 0.5
        s_pts = []
        for st in range(6):
            t = st / 5.0
            rad = 0.005 + 0.021 * t
            ang = base_a + t * 2.1
            px = float(ctr[0]) + math.cos(ang) * rad
            py = float(ctr[1]) - 0.005
            pz = min(float(core.TOP) - 0.012, float(ctr[2]) + math.sin(ang) * rad)
            s_pts.append(np.array([px, py, pz], dtype=np.float64))
        sp = tube(f"{gid}_trisk_sp_{arm_i}", s_pts, [0.0042, 0.0024], spiral_paint, n=7)
        sp.role = "band"
        sp.no_conform = True
        out.append(sp)
    return out


def _outside_in_ash_goggles(gid: str, frame_paint: Any, lens_paint: Any) -> List[Part]:
    """Outside-in raycasted chitin/bone ash-screen slit-goggles (`>= +22 mm` forward of eye/brow skin, zero clipping)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    c_eye_ax = a + up * ((float(f_eyes) + 0.02) * h_span)
    out: List[Part] = []
    for sx, tag in ((-1.0, "L"), (1.0, "R")):
        az = sx * 0.24
        d_r = math.cos(az) * fwd + math.sin(az) * rgt
        t_in = first_hit(c_eye_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
        r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.108
        p_rim = c_eye_ax + d_r * (r_sk + 0.022)
        out.append(rosette(f"{gid}_gog_rim_{tag}", p_rim, d_r, up, 0.024, frame_paint, n=14, thick=0.010, rigid_joint="Head"))
        out.append(rosette(f"{gid}_gog_slit_{tag}", p_rim + d_r * 0.004, d_r, up, 0.017, lens_paint, n=14, thick=0.006, rigid_joint="Head"))
    return out


def _staghorn_mandible_crest(gid: str, paint_mand: Any, scale_h: float = 1.0) -> List[Part]:
    """Sweeping paired bifurcated staghorn-beetle mandibles anchored cleanly on the `Head` brow/crown."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    out: List[Part] = []
    for sx, tg in ((-1.0, "R"), (1.0, "L")):
        main_pts = [
            a + (b - a) * 0.76 + fwd * 0.088 + left * (sx * 0.042),
            a + (b - a) * (0.86 + 0.04 * scale_h) + fwd * 0.122 + left * (sx * 0.056),
            a + (b - a) * (0.98 + 0.08 * scale_h) + fwd * 0.108 + left * (sx * 0.032),
            a + (b - a) * (1.06 + 0.10 * scale_h) + fwd * 0.078 + left * (sx * 0.014),
        ]
        tine_pts = [
            main_pts[1],
            main_pts[1] + up * 0.032 + fwd * 0.026 - left * (sx * 0.018),
        ]
        out.append(horn(f"{gid}_stag_main_{tg}", np.array(main_pts), 0.014, 0.0035, paint_mand, n=10, rows=10, rigid_joint="Head"))
        out.append(horn(f"{gid}_stag_tine_{tg}", np.array(tine_pts), 0.008, 0.0025, paint_mand, n=8, rows=6, rigid_joint="Head"))
    return out


def _strip_head_weights_and_clamp_torso_glb(glb_path: Path, slot: str, z_max_torso: float) -> None:
    """Guarantee `0` `Head` / `face_*` weights on non-`head` slots and glTF `Y <= z_max_torso` on `torso`."""
    raw_bytes = glb_path.read_bytes()
    j, b = glbio.read_glb(raw_bytes)
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    changed = False

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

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

    if slot != "head" and j.get("skins") and "JOINTS_0" in at and "WEIGHTS_0" in at:
        sk_joints = j["skins"][0]["joints"]
        j_names = [
            str(j["nodes"][ni].get("name", "")).replace("mixamorig:", "").replace("mixamorig_", "")
            for ni in sk_joints
        ]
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
            is_u8 = (w_acc["componentType"] == 5121)
            W_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32).copy()
            W_f = (W_raw / 255.0) if is_u8 else W_raw

            bad_mask = np.isin(J0, list(head_set)) & (W_f > 0.0)
            if bad_mask.any():
                for vr in np.nonzero(bad_mask.any(axis=1))[0]:
                    acc_fb = 0.0
                    fb_slot = -1
                    for k in range(4):
                        if int(J0[vr, k]) in head_set:
                            acc_fb += float(W_f[vr, k])
                            J0[vr, k] = fallback_idx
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
                if is_u8:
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
    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_bytes = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )
    glb_path.write_bytes(out_bytes)


def _ash_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("ash_m_", "ash_f_")), f"Unexpected Ash-Nomad GID prefix: {gid}"
    flat_pts = _flat(parts)
    z_torso_cap = float(core.TOP) - 0.0095
    for pt in flat_pts:
        if slot == "torso" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], z_torso_cap)
        elif slot == "back" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], float(core.TOP) + 0.020)
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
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
# 3. TEN SYMMETRIC M+F `ashnomad` TIERS (`10 x 6 x 2 = 120` 1K PBR PIECES, PREFIX `ash_{m,f}_*`)
# ===========================================================================================================

ASHNOMAD_TIER_SPECS: List[Tuple[str, float, str, Dict[str, str]]] = [
    (
        "runner_herder",
        0.160000,
        "Ash-Nomad Six-Legged Runner & Millipede Herder",
        {"R": "ash_beetle_goad_crook", "L": "ash_pickled_egg_bowl"},
    ),
    (
        "grub_vintner",
        0.130000,
        "Ash-Nomad Grub-Wine Brewer & Ash-Egg Tender",
        {"R": "ash_grub_wine_goblet", "L": "ash_chitin_tally_board"},
    ),
    (
        "chitin_wright",
        0.120000,
        "Ash-Nomad Carapace Cutter & Bow-Lathe Artisan",
        {"R": "msh_ash_nomad_hatchet", "L": "ash_chitin_tally_board"},
    ),
    (
        "ash_weaver",
        0.110000,
        "Ash-Nomad Nazca & Step-Fret Tent Weaver",
        {"R": "ash_smoked_runner_skewer", "L": "ash_pickled_egg_bowl"},
    ),
    (
        "plume_scout",
        0.100000,
        "Ash-Nomad Crater-Drylands Ash-Screen Scout",
        {"R": "msh_ash_nomad_herding_staff", "L": "msh_ash_nomad_round_shield"},
    ),
    (
        "millipede_drover",
        0.100000,
        "Ash-Nomad Heavy Draught-Millipede Pack-Master",
        {"R": "ash_beetle_goad_crook", "L": "msh_ash_nomad_oval_shell_shield"},
    ),
    (
        "ancestor_shaman",
        0.080000,
        "Ash-Nomad Triskele & Gas-Giant Ancestor Seer",
        {"R": "ash_gas_giant_censer", "L": "msh_ash_nomad_tall_panel_shield"},
    ),
    (
        "obsidian_skirmisher",
        0.080000,
        "Ash-Nomad Obsidian-Blade & Buckler Skirmisher",
        {"R": "msh_ash_nomad_obsidian_blade", "L": "msh_ash_nomad_buckler"},
    ),
    (
        "staghorn_lancer",
        0.070000,
        "Ash-Nomad Lacquered Beetle-Elytra Staghorn Lancer",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_curved_shield"},
    ),
    (
        "ash_chieftain",
        0.050000,
        "Ash-Nomad Court Gilt-Chitin & Silk Warlord Chieftain",
        {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_scabbard"},
    ),
]


def _tier_01_runner_herder(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """1. `runner_herder` — six-legged ash-runner & millipede drover in charcoal peaked dust coat + step-fret trim."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_coat = P("ash_charcoal", 0.06, [
        B("bottom", 0.0, 0.054, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.05),
    ], [PN(0.0, 1.0, "ash_fret_band", "ash_ochre", "ash_charcoal", 0.18)], fabric="cloth.felt.boiled")
    p_ash = P("ash_grey", 0.06, [
        B("bottom", 0.0, 0.026, "ash_fret_band", "ash_yellow", "ash_cloth_black", 0.04),
    ], fabric="cloth.wool.fulled")
    p_runner = P("ash_runner_hide", 0.05, [
        B("bottom", 0.0, 0.018, "solid", "ash_hide_smoked"),
    ], fabric="leather.reptile.scute")
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")
    p_iron = P("ash_iron_black", 0.03, fabric="metal.iron")

    gid_h = f"ash_{s}_herder_hood"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_coat, f_brow=0.64, ease=0.0188), pattern="ashnomad/fret-band", pat_albedo_mix=0.50)
    band_b = _tag_pbr(_brow_band(gid_h + "_band", p_ash, f0=0.64, f1=0.79, ease=0.0225), pattern="ashnomad/fret-band", pat_albedo_mix=0.58)
    veil = _outside_in_litham_veil(gid_h + "_veil", P("ash_cloth_black", 0.05, fabric="cloth.tent.black"))
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_coat, drop=0.068, flare=0.024)
    items.append(_ash_compile(gid_h, "Ash-Nomad Charcoal Felt Dust-Hood & Breather Veil", "head", [bowl, band_b, veil, nape], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_herder_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.011, WAIST - 0.058, 0.021, p_coat, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/fret-band", pat_albedo_mix=0.52,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ash), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = _tag_pbr(_safe_peaked_yoke(gid_t + "_yoke", 0.118, p_coat, [trunk], drop=0.098, v_point=0.030), pattern="ashnomad/fret-band", pat_albedo_mix=0.62)
    ncol = _low_neckline_band(gid_t + "_neck", p_runner, [trunk, yoke])
    baldric = _proud_baldric(gid_t + "_sling", p_runner, [trunk, yoke], width=0.046, clearance=0.0104)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_runner, [trunk, baldric], clearance=0.0102), pattern="ashnomad/fret-band", pat_albedo_mix=0.48)
    trisk = _triskele_chest_medallion(gid_t, WAIST - 0.004, p_bone, p_iron, [trunk, belt])
    items.append(_ash_compile(gid_t, "Ash-Nomad Peaked Charcoal Felt Runner-Herder Dust Coat", "torso", [trunk, slvs, yoke, ncol, baldric, belt, trisk]))

    gid_g = f"ash_{s}_herder_wraps"
    items.append(_ash_compile(gid_g, "Ash-Nomad Scaled Runner-Hide Herder Wrist-Wraps", "gloves", _sealed_gloves(gid_g, p_runner, p_ash)))

    gid_l = f"ash_{s}_herder_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_ash, bag=0.014), pattern="ashnomad/fret-band", pat_albedo_mix=0.40)
    items.append(_ash_compile(gid_l, "Ash-Nomad Ash-Grey Fulled Wool Herding Breeches", "legs", trw, legged=True))

    gid_f = f"ash_{s}_herder_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Scaled Runner-Leather Gaiter Boots", "feet", _proud_boots(gid_f, P("ash_hide_smoked", 0.04, fabric="leather.cuir_bouilli"), p_runner, cuff_paint=p_coat, top=0.39)))

    gid_b = f"ash_{s}_herder_creel"
    pad_pts, pm = _dorsal_pad(gid_b, p_runner, host_torso=[trunk])
    creel = tube(gid_b + "_egg_creel", [pm + np.array([0.0, 0.040, -0.10]), pm + np.array([0.0, 0.046, 0.11])], [0.066, 0.080], P("ash_bone_dark", 0.06, fabric="straw.reed.plaited"), n=16, rigid_joint="Spine2")
    rope = tube(gid_b + "_tether", [pm + np.array([-0.065, 0.036, -0.04]), pm + np.array([0.065, 0.036, 0.08])], [0.020, 0.020], p_ash, n=10, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Woven Fodder & Runner-Egg Dorsal Creel", "back", _lock_dorsal([pad_pts, creel, rope])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_02_grub_vintner(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """2. `grub_vintner` — grub-wine brewer & ash-egg tender in ember-lined oiled coat + wide ash-paper hat."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_wine = P("ash_grub_wine", 0.05, [
        B("bottom", 0.0, 0.050, "ash_lining_ember", "ash_yellow", "ash_red", 0.05),
    ], [PN(0.0, 1.0, "ash_lining_ember", "ash_ochre", "ash_grub_wine", 0.20)], fabric="cloth.canvas.oiled")
    p_char = P("ash_cloth_black", 0.06, [
        B("bottom", 0.0, 0.032, "ash_fret_band", "ash_yellow", "ash_cloth_black", 0.04),
    ], fabric="cloth.wool.fulled")
    p_clay = P("ash_clay_red", 0.05, fabric="leather.cuir_bouilli")
    p_paper = P("ash_paper_gold", 0.05, [B("bottom", 0.0, 0.022, "solid", "ash_vermilion")], fabric="straw.plaited")
    p_chitin = P("ash_chitin", 0.04, fabric="leather.chitin.carapace")

    gid_h = f"ash_{s}_vintner_hat"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_wine, f_brow=0.64, ease=0.0188), pattern="ashnomad/lining-ember", pat_albedo_mix=0.52)
    b_disc = brim(gid_h + "_brim", 0.65, 0.078, p_paper, droop=0.022, rows=6, n=40)
    b_disc.rigid_joint = "Head"
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_char, drop=0.066, flare=0.024)
    items.append(_ash_compile(gid_h, "Ash-Nomad Oiled-Paper Brim Vintner Hat & Ember Scarf", "head", [bowl, b_disc, nape], covers_hair=True))

    gid_t = f"ash_{s}_vintner_apron"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.021, p_wine, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/lining-ember", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_char), pattern="ashnomad/fret-band", pat_albedo_mix=0.42)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    bib = _lacquered_chitin_pbr(_safe_peaked_yoke(gid_t + "_bib", 0.114, p_chitin, [trunk], drop=0.092, v_point=0.024), rough=0.21)
    ncol = _low_neckline_band(gid_t + "_neck", p_clay, [trunk, bib])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_char, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.56)
    med = _centerline_medallion(gid_t + "_vat_seal", CHEST + 0.012, 0.028, P("ash_bone", 0.03, fabric="armor.lamellar.horn"), [trunk, bib])
    items.append(_ash_compile(gid_t, "Ash-Nomad Grub-Wine Still-Master Oiled Apron Coat", "torso", [trunk, slvs, bib, ncol, belt, med]))

    gid_g = f"ash_{s}_vintner_mitts"
    items.append(_ash_compile(gid_g, "Ash-Nomad Chitin-Cuffed Vat-Tending Gauntlets", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_chitin, p_wine), rough=0.22)))

    gid_l = f"ash_{s}_vintner_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_char, bag=0.015), pattern="ashnomad/lining-ember", pat_albedo_mix=0.44)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_chitin, trim_paint=p_wine, lames=2, ease=0.024), rough=0.21)
    items.append(_ash_compile(gid_l, "Ash-Nomad Ember-Lined Breeches & Chitin Splash-Apron", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_vintner_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Smoked Runner-Hide Cellar Boots", "feet", _proud_boots(gid_f, p_chitin, P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), cuff_paint=p_wine)))

    gid_b = f"ash_{s}_vintner_jars"
    pad_pts, pm = _dorsal_pad(gid_b, p_char, host_torso=[trunk])
    rack_pt, pc = _dorsal_box(gid_b + "_jar_cradle", pm, -0.02, 0.0, 0.16, 0.19, 0.052, p_chitin)
    _lacquered_chitin_pbr(rack_pt, rough=0.20)
    jar_l = tube(gid_b + "_jug_l", [pc + np.array([-0.048, 0.024, -0.08]), pc + np.array([-0.048, 0.028, 0.10])], [0.036, 0.022], p_clay, n=14, rigid_joint="Spine2")
    jar_r = tube(gid_b + "_jug_r", [pc + np.array([0.048, 0.024, -0.08]), pc + np.array([0.048, 0.028, 0.10])], [0.036, 0.022], p_clay, n=14, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Red-Clay Grub-Wine Amphora Rack", "back", _lock_dorsal([pad_pts, rack_pt, jar_l, jar_r])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_03_chitin_wright(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """3. `chitin_wright` — carapace cutter & bow-lathe artisan with chitin-dust goggles & glossy carapace apron."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_chitin = P("ash_chitin", 0.04, [
        B("bottom", 0.0, 0.020, "solid", "ash_ochre"),
    ], fabric="leather.chitin.carapace")
    p_amber = P("ash_chitin_amber", 0.04, fabric="leather.chitin.carapace")
    p_crawl = P("ash_charcoal", 0.05, [
        B("bottom", 0.0, 0.048, "ash_lining_crawlers", "ash_yellow", "ash_vermilion", 0.05),
    ], [PN(0.0, 1.0, "ash_lining_crawlers", "ash_ochre", "ash_charcoal", 0.20)], fabric="leather.buckskin")
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")
    p_iron = P("ash_iron_black", 0.03, fabric="metal.iron")

    gid_h = f"ash_{s}_wright_goggles"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_wrap", p_crawl, f_brow=0.645, ease=0.019), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.54)
    brow = _lacquered_chitin_pbr(_brow_band(gid_h + "_visor_band", p_chitin, f0=0.645, f1=0.80, ease=0.0225), rough=0.19)
    gogs = _outside_in_ash_goggles(gid_h, p_bone, p_iron)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_crawl, drop=0.066, flare=0.022)
    items.append(_ash_compile(gid_h, "Ash-Nomad Bone-Rim Chitin-Dust Goggles & Artisan Wrap", "head", [bowl, brow, gogs, nape], covers_hair=True))

    gid_t = f"ash_{s}_wright_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_jerkin", TOP - 0.011, WAIST - 0.058, 0.022, p_crawl, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, P("ash_grey", 0.05, fabric=WOOL)), pattern="ashnomad/fret-band", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _lacquered_chitin_pbr(_safe_peaked_yoke(gid_t + "_plastron", 0.116, p_chitin, [trunk], drop=0.094, v_point=0.026), rough=0.18)
    ncol = _low_neckline_band(gid_t + "_neck", p_bone, [trunk, gor])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_amber, [trunk, gor]), rough=0.18)
    baldric = _proud_baldric(gid_t + "_tool_baldric", p_iron, [trunk, gor], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_chitin, [trunk, baldric], clearance=0.0104), roughness=0.20, lacquer=True)
    items.append(_ash_compile(gid_t, "Ash-Nomad Carapace-Wright Plastron & Tool-Baldric Jerkin", "torso", [trunk, slvs, gor, ncol, plds, baldric, belt]))

    gid_g = f"ash_{s}_wright_vambraces"
    items.append(_ash_compile(gid_g, "Ash-Nomad Lacquered Chitin-Splint Lathe Vambraces", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_chitin, p_crawl, finger_paint=p_bone), rough=0.19)))

    gid_l = f"ash_{s}_wright_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_crawl, bag=0.013), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.48)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_amber, trim_paint=p_bone, lames=2, ease=0.025), rough=0.19)
    items.append(_ash_compile(gid_l, "Ash-Nomad Buckskin Breeches & Amber-Scute Shop Apron", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_wright_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Chitin-Cap & Runner-Leather Artisan Boots", "feet", _proud_boots(gid_f, p_iron, P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), cuff_paint=p_chitin)))

    gid_b = f"ash_{s}_wright_lathe"
    pad_pts, pm = _dorsal_pad(gid_b, p_crawl, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_scute_chest", pm, -0.02, 0.0, 0.16, 0.20, 0.054, p_chitin)
    _lacquered_chitin_pbr(case_pt, rough=0.18)
    bow_rod = tube(gid_b + "_lathe_bow", [pc + np.array([-0.085, 0.026, -0.10]), pc + np.array([0.085, 0.030, 0.15])], [0.011, 0.008], p_bone, n=10, rigid_joint="Spine2")
    scute_disc = _lacquered_chitin_pbr(rosette(gid_b + "_raw_elytra", pc + np.array([0.0, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068, p_amber, n=16, thick=0.016, rigid_joint="Spine2"), rough=0.17)
    items.append(_ash_compile(gid_b, "Ash-Nomad Bow-Lathe & Uncut Staghorn-Elytra Pack", "back", _lock_dorsal([pad_pts, case_pt, bow_rod, scute_disc])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_04_ash_weaver(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """4. `ash_weaver` — Nazca hummingbird/spiral & Dunmer step-fret felt/silk tent weaver + Triskele medallion."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_nazca = P("ash_vermilion", 0.04, [
        B("bottom", 0.0, 0.056, "ash_fret_band", "ash_yellow", "ash_cloth_black", 0.05),
    ], [PN(0.0, 1.0, "ash_nazca_panel", "ash_yellow", "ash_charcoal", 0.20)], fabric="cloth.brocade.damask")
    p_nazca_b = P("ash_slate_blue", 0.04, [
        B("bottom", 0.0, 0.046, "ash_fret_blue", "ash_yellow", "ash_slate_blue", 0.05),
    ], [PN(0.0, 1.0, "ash_nazca_blue", "ash_ochre", "ash_slate_blue", 0.20)], fabric="cloth.silk.slub")
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")
    p_black = P("ash_cloth_black", 0.05, fabric="cloth.tent.black")

    gid_h = f"ash_{s}_weaver_turban"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_turban", p_nazca, f_brow=0.64, ease=0.0195, bulge=0.012), pattern="ashnomad/nazca-panel", pat_albedo_mix=0.62)
    coil = _tag_pbr(_brow_band(gid_h + "_fret_coil", p_nazca_b, f0=0.635, f1=0.81, ease=0.0235, flare=0.006), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.60)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_drape", bowl, p_nazca_b, drop=0.070, flare=0.024)
    a, b, up, bk, left = head_frame()
    pin = tube(gid_h + "_bone_spindle", [
        a + (b - a) * 0.80 + left * 0.075 + bk * 0.02,
        a + (b - a) * 0.94 - left * 0.065 - bk * 0.03,
    ], [0.006, 0.003], p_bone, n=8, rigid_joint="Head")
    items.append(_ash_compile(gid_h, "Ash-Nomad Nazca-Silk Weaver Turban & Bone Spindle-Pin", "head", [bowl, coil, nape, pin], covers_hair=True))

    gid_t = f"ash_{s}_weaver_robe"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_robe", TOP - 0.011, WAIST - 0.058, 0.021, p_nazca, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/nazca-panel", pat_albedo_mix=0.66,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_nazca_b), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.60)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = _tag_pbr(_safe_peaked_yoke(gid_t + "_shawl", 0.118, p_nazca_b, [trunk], drop=0.096, v_point=0.028), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.60)
    ncol = _low_neckline_band(gid_t + "_neck", p_bone, [trunk, yoke])
    belt = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.042, WAIST + 0.034, p_black, [trunk], clearance=0.0102), pattern="ashnomad/fret-band", pat_albedo_mix=0.64)
    trisk = _triskele_chest_medallion(gid_t, CHEST + 0.012, p_bone, p_black, [trunk, yoke])
    items.append(_ash_compile(gid_t, "Ash-Nomad Nazca Hummingbird & Triskele Weaver Coat", "torso", [trunk, slvs, yoke, ncol, belt, trisk]))

    gid_g = f"ash_{s}_weaver_cuffs"
    items.append(_ash_compile(gid_g, "Ash-Nomad Step-Fret Embroidered Shuttle-Weaver Cuffs", "gloves", _sealed_gloves(gid_g, p_nazca, p_nazca_b, finger_paint=p_bone)))

    gid_l = f"ash_{s}_weaver_skirt_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_nazca_b, bag=0.016), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    items.append(_ash_compile(gid_l, "Ash-Nomad Slate-Blue Nazca-Panel Weaver Trousers", "legs", trw, legged=True))

    gid_f = f"ash_{s}_weaver_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Fret-Cuffed Runner-Hide Tent Boots", "feet", _proud_boots(gid_f, P("ash_hide_smoked", 0.04, fabric="leather.cuir_bouilli"), P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), cuff_paint=p_nazca)))

    gid_b = f"ash_{s}_weaver_loom"
    pad_pts, pm = _dorsal_pad(gid_b, p_black, host_torso=[trunk])
    bundle_pt, pc = _dorsal_box(gid_b + "_yarn_bale", pm, -0.01, 0.0, 0.16, 0.20, 0.054, p_nazca)
    _tag_pbr(bundle_pt, pattern="ashnomad/nazca-panel", pat_albedo_mix=0.65)
    beam_u = tube(gid_b + "_heddle_bar", [pc + np.array([-0.11, 0.024, 0.09]), pc + np.array([0.11, 0.024, 0.09])], 0.012, p_bone, n=10, rigid_joint="Spine2")
    skein = tube(gid_b + "_skein_roll", [pc + np.array([-0.07, 0.030, -0.07]), pc + np.array([0.07, 0.030, -0.07])], [0.028, 0.028], P("ash_yellow", 0.04, fabric="cloth.silk"), n=12, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Ground-Loom Heddle & Dyed Silk-Skein Pack", "back", _lock_dorsal([pad_pts, bundle_pt, beam_u, skein])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_05_plume_scout(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """5. `plume_scout` — ash-screened crater-drylands pathfinder with wrap-around goggles/veil & blue-fret dust cloak."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_dust = P("ash_grey", 0.05, [
        B("bottom", 0.0, 0.048, "ash_fret_blue", "ash_yellow", "ash_slate_blue", 0.05),
    ], [PN(0.0, 1.0, "ash_nazca_blue", "ash_grey_pale", "ash_charcoal", 0.18)], fabric="cloth.canvas.oiled")
    p_blue = P("ash_slate_blue", 0.05, [
        B("bottom", 0.0, 0.046, "ash_fret_blue", "ash_yellow", "ash_cloth_black", 0.05),
    ], [PN(0.0, 1.0, "ash_fret_blue", "ash_ochre", "ash_slate_blue", 0.18)], fabric="cloth.wool.fulled")
    p_chitin = P("ash_chitin_dark", 0.04, fabric="leather.chitin.carapace")
    p_obs = P("ash_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")

    gid_h = f"ash_{s}_scout_screen"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cowl", p_dust, f_brow=0.64, ease=0.0188), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.52)
    brow = _tag_pbr(_brow_band(gid_h + "_band", p_blue, f0=0.64, f1=0.79, ease=0.0225), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.58)
    veil = _outside_in_litham_veil(gid_h + "_ash_screen", P("ash_charcoal", 0.05, fabric="cloth.tent.black"))
    gogs = _outside_in_ash_goggles(gid_h, p_chitin, p_obs)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_dust, drop=0.072, flare=0.026)
    items.append(_ash_compile(gid_h, "Ash-Nomad Wrap-Around Ash-Screen Goggles & Pathfinder Cowl", "head", [bowl, brow, veil, gogs, nape], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_scout_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.020, p_dust, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.55,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_blue), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = _tag_pbr(_safe_peaked_yoke(gid_t + "_yoke", 0.116, p_blue, [trunk], drop=0.092, v_point=0.026), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.58)
    ncol = _low_neckline_band(gid_t + "_neck", p_chitin, [trunk, yoke])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_chitin, [trunk, yoke]), rough=0.20)
    baldric = _proud_baldric(gid_t + "_baldric", P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), [trunk, yoke], width=0.046, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_chitin, [trunk, baldric], clearance=0.0104), roughness=0.21, lacquer=True)
    items.append(_ash_compile(gid_t, "Ash-Nomad Ash-Grey & Slate-Fret Plume-Scout Dust Coat", "torso", [trunk, slvs, yoke, ncol, plds, baldric, belt]))

    gid_g = f"ash_{s}_scout_bracers"
    items.append(_ash_compile(gid_g, "Ash-Nomad Dark-Chitin & Runner-Hide Scout Bracers", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_chitin, p_blue), rough=0.21)))

    gid_l = f"ash_{s}_scout_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_dust, bag=0.013), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.48)
    items.append(_ash_compile(gid_l, "Ash-Nomad Slate-Fret Crater-Runner Breeches", "legs", trw, legged=True))

    gid_f = f"ash_{s}_scout_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Scaled Runner-Leather Ridge-Stalker Boots", "feet", _proud_boots(gid_f, p_obs, P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), cuff_paint=p_blue, top=0.40)))

    gid_b = f"ash_{s}_scout_cloak"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.06, p_blue, [trunk, yoke, baldric, belt]), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.62)
    items.append(_ash_compile(gid_b, "Ash-Nomad Blue-Nazca Ash-Wind Trail Cloak", "back", [cp]))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_06_millipede_drover(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """6. `millipede_drover` — heavy draught-millipede pack-master in segmented glossy olive/umber chitin tergites."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_milli = P("ash_chitin_green", 0.04, [
        B("top", 0.0, 0.012, "solid", "ash_ochre"),
        B("bottom", 0.0, 0.018, "solid", "ash_vermilion"),
    ], fabric="armor.lamellar.chitin")
    p_umber = P("ash_chitin", 0.04, fabric="leather.chitin.carapace")
    p_crawl = P("ash_charcoal", 0.05, [
        B("bottom", 0.0, 0.046, "ash_lining_crawlers", "ash_yellow", "ash_charcoal", 0.05),
    ], [PN(0.0, 1.0, "ash_lining_crawlers", "ash_yellow", "ash_charcoal", 0.18)], fabric="cloth.quilted")
    p_iron = P("ash_iron_black", 0.03, fabric="metal.iron")
    p_bone = P("ash_bone_dark", 0.03, fabric="armor.lamellar.horn")

    gid_h = f"ash_{s}_drover_casque"
    bowl = _lacquered_chitin_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_milli, f_brow=0.645, ease=0.0186), rough=0.19, pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.32)
    brow = _lacquered_chitin_pbr(_brow_band(gid_h + "_tergite_brow", p_umber, f0=0.645, f1=0.79, ease=0.0225), rough=0.18)
    veil = _outside_in_litham_veil(gid_h + "_dust_veil", P("ash_cloth_black", 0.05, fabric="cloth.tent.black"))
    nape = _lacquered_chitin_pbr(_extrude_nape_guard_from_bowl(gid_h + "_segmented_nape", bowl, p_milli, drop=0.072, flare=0.026), rough=0.20)
    items.append(_ash_compile(gid_h, "Ash-Nomad Segmented Millipede-Tergite Drover Casque", "head", [bowl, brow, veil, nape], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_drover_harness"
    trunk = _lacquered_chitin_pbr(
        torso_tube(gid_t + "_laminar", TOP - 0.011, WAIST - 0.058, 0.022, p_milli, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        rough=0.20, pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.35,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crawl), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _lacquered_chitin_pbr(_safe_peaked_yoke(gid_t + "_collar", 0.118, p_umber, [trunk], drop=0.094, v_point=0.025), rough=0.18)
    ncol = _low_neckline_band(gid_t + "_neck", p_iron, [trunk, gor])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_milli, [trunk, gor], reach=0.22), rough=0.19)
    belt = _tag_pbr(_proud_belt(gid_t + "_cinch", WAIST - 0.042, WAIST + 0.034, p_iron, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.38)
    ring_med = _centerline_medallion(gid_t + "_tether_ring", CHEST + 0.012, 0.032, p_iron, [trunk, gor])
    items.append(_ash_compile(gid_t, "Ash-Nomad Segmented Millipede-Chitin Draught Harness", "torso", [trunk, slvs, gor, ncol, plds, belt, ring_med]))

    gid_g = f"ash_{s}_drover_gauntlets"
    items.append(_ash_compile(gid_g, "Ash-Nomad Millipede-Scute & Black-Iron Drover Gauntlets", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_milli, p_umber, finger_paint=p_iron), rough=0.20)))

    gid_l = f"ash_{s}_drover_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_crawl, bag=0.013), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.50)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_milli, trim_paint=p_bone, lames=3, ease=0.025), rough=0.20)
    items.append(_ash_compile(gid_l, "Ash-Nomad Quilted Breeches & Millipede-Plate Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_drover_greaves"
    items.append(_ash_compile(gid_f, "Ash-Nomad Lacquered Millipede-Chitin & Runner-Hide Greaves", "feet", _lacquered_chitin_pbr(_proud_boots(gid_f, p_iron, p_milli, cuff_paint=p_umber, top=0.40), rough=0.20)))

    gid_b = f"ash_{s}_drover_saddlebag"
    pad_pts, pm = _dorsal_pad(gid_b, p_crawl, host_torso=[trunk])
    pack_pt, pc = _dorsal_box(gid_b + "_saddle_chest", pm, -0.01, 0.0, 0.17, 0.21, 0.056, p_umber)
    _lacquered_chitin_pbr(pack_pt, rough=0.19)
    hook_l = tube(gid_b + "_goad_hook_l", [pc + np.array([-0.06, 0.026, 0.08]), pc + np.array([-0.08, 0.042, 0.16])], [0.012, 0.005], p_bone, n=8, rigid_joint="Spine2")
    hook_r = tube(gid_b + "_goad_hook_r", [pc + np.array([0.06, 0.026, 0.08]), pc + np.array([0.08, 0.042, 0.16])], [0.012, 0.005], p_bone, n=8, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Chitin-Plated Draught Saddle-Pack & Bone Hooks", "back", _lock_dorsal([pad_pts, pack_pt, hook_l, hook_r])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_07_ancestor_shaman(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """7. `ancestor_shaman` — triskele & Gas-Giant pole seer with carved bone/mandible crown & Gas-Giant medallion."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_giant = P("ash_cloth_black", 0.04, [
        B("bottom", 0.0, 0.056, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.05),
    ], [PN(0.0, 1.0, "ash_med_giant", "ash_yellow", "ash_cloth_black", 0.22)], fabric="cloth.wool.fulled")
    p_ember = P("ash_red", 0.04, [
        B("bottom", 0.0, 0.048, "ash_lining_ember", "ash_yellow", "ash_red_dark", 0.05),
    ], [PN(0.0, 1.0, "ash_lining_ember", "ash_yellow", "ash_red", 0.20)], fabric="cloth.brocade.damask")
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")
    p_chitin = P("ash_chitin_dark", 0.04, fabric="leather.chitin.carapace")
    p_gold = P("ash_court_gold", 0.02, fabric="metal.brass")

    gid_h = f"ash_{s}_shaman_crown"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cowl", p_giant, f_brow=0.64, ease=0.019), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.58)
    diadem = _brow_band(gid_h + "_bone_diadem", p_bone, f0=0.64, f1=0.81, ease=0.023, flare=0.008)
    veil = _outside_in_litham_veil(gid_h + "_ash_veil", p_ember)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_giant, drop=0.072, flare=0.025)
    mands = _staghorn_mandible_crest(gid_h, p_bone, scale_h=0.95)
    comb = crest(gid_h + "_triskele_crest", 0.032, p_gold, host_part=bowl)
    items.append(_ash_compile(gid_h, "Ash-Nomad Carved Bone-Mandible Ancestor Crown & Ember Veil", "head", [bowl, diadem, veil, nape, mands, comb], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_shaman_vestment"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_vestment", TOP - 0.011, WAIST - 0.058, 0.021, p_giant, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/medallion-giant", pat_albedo_mix=0.64,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ember), pattern="ashnomad/lining-ember", pat_albedo_mix=0.58)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_peaked_yoke(gid_t + "_mantle_yoke", 0.118, p_ember, [trunk], drop=0.098, v_point=0.028), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.52)
    ncol = _low_neckline_band(gid_t + "_neck", p_bone, [trunk, gor])
    baldric = _proud_baldric(gid_t + "_talisman_sash", p_bone, [trunk, gor], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_ember, [trunk, baldric], clearance=0.0104), pattern="ashnomad/fret-band", pat_albedo_mix=0.60)
    gg_med = _gas_giant_chest_medallion(gid_t, CHEST + 0.012, p_gold, p_giant, [trunk, gor, baldric])
    items.append(_ash_compile(gid_t, "Ash-Nomad Gas-Giant Medallion & Bone-Talisman Seer Vestment", "torso", [trunk, slvs, gor, ncol, baldric, belt, gg_med]))

    gid_g = f"ash_{s}_shaman_cuffs"
    items.append(_ash_compile(gid_g, "Ash-Nomad Carved Bone & Chitin Ritual Cuffs", "gloves", _sealed_gloves(gid_g, p_bone, p_giant, finger_paint=p_gold)))

    gid_l = f"ash_{s}_shaman_skirt"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_giant, bag=0.015), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.54)
    tas = hinged_tassets(gid_l, p_bone, trim_paint=p_ember, lames=3, ease=0.025)
    items.append(_ash_compile(gid_l, "Ash-Nomad Gas-Giant Robe-Breeches & Carved Bone-Plaque Apron", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_shaman_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Bone-Buckled Chitin & Ember-Felt Ritual Boots", "feet", _proud_boots(gid_f, p_chitin, p_ember, cuff_paint=p_bone, top=0.40)))

    gid_b = f"ash_{s}_shaman_totem"
    pad_pts, pm = _dorsal_pad(gid_b, p_giant, host_torso=[trunk])
    shrine_pt, pc = _dorsal_box(gid_b + "_ancestor_reliquary", pm, -0.02, 0.0, 0.15, 0.20, 0.054, p_chitin)
    _lacquered_chitin_pbr(shrine_pt, rough=0.19)
    pole = tube(gid_b + "_ancestor_pole", [pc + np.array([0.0, 0.028, -0.10]), pc + np.array([0.0, 0.032, 0.16])], [0.020, 0.014], p_bone, n=12, rigid_joint="Spine2")
    halo_d = rosette(gid_b + "_totem_disc", pc + np.array([0.0, 0.036, 0.08]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_gold, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Dorsal Bone Ancestor-Pole & Triskele Reliquary", "back", _lock_dorsal([pad_pts, shrine_pt, pole, halo_d])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_08_obsidian_skirmisher(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """8. `obsidian_skirmisher` — equipping `msh_ash_nomad_obsidian_blade` + `msh_ash_nomad_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_obs = P("ash_obsidian", 0.03, [
        B("bottom", 0.0, 0.046, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.05),
    ], [PN(0.0, 1.0, "ash_obsidian_scale", "ash_grey_pale", "ash_obsidian", 0.18)], fabric="stone.obsidian.pancake_flaked")
    p_chitin = P("ash_chitin", 0.04, [
        B("bottom", 0.0, 0.016, "solid", "ash_vermilion"),
    ], fabric="leather.chitin.carapace")
    p_char = P("ash_charcoal", 0.05, [
        B("bottom", 0.0, 0.044, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.05),
    ], fabric="cloth.quilted.diamond")
    p_iron = P("ash_iron_black", 0.03, fabric="metal.iron")
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")

    gid_h = f"ash_{s}_skirmisher_helm"
    bowl = _lacquered_chitin_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_chitin, f_brow=0.645, ease=0.0185), rough=0.19)
    brow = _tag_pbr(_brow_band(gid_h + "_brow", p_obs, f0=0.645, f1=0.795, ease=0.0225), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.52)
    veil = _outside_in_litham_veil(gid_h + "_veil", P("ash_cloth_black", 0.05, [B("bottom", 0.0, 0.016, "solid", "ash_vermilion")], fabric="cloth.tent.black"))
    nape = _lacquered_chitin_pbr(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_chitin, drop=0.070, flare=0.024), rough=0.20)
    comb = crest(gid_h + "_obsidian_ridge", 0.028, p_obs, host_part=bowl)
    items.append(_ash_compile(gid_h, "Ash-Nomad Lacquered Chitin & Obsidian-Ridge Skirmisher Casque", "head", [bowl, brow, veil, nape, comb], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_skirmisher_brigandine"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_brig", TOP - 0.011, WAIST - 0.058, 0.022, p_obs, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_char), pattern="ashnomad/fret-band", pat_albedo_mix=0.50)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _lacquered_chitin_pbr(_safe_peaked_yoke(gid_t + "_gorget", 0.116, p_chitin, [trunk], drop=0.092, v_point=0.025), rough=0.18)
    ncol = _low_neckline_band(gid_t + "_neck", p_iron, [trunk, gor])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_chitin, [trunk, gor], reach=0.21), rough=0.18)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_iron, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.45)
    boss = _triskele_chest_medallion(gid_t, CHEST + 0.014, p_bone, p_iron, [trunk, gor])
    items.append(_ash_compile(gid_t, "Ash-Nomad Obsidian-Scale & Lacquered-Chitin Brigandine", "torso", [trunk, slvs, gor, ncol, plds, belt, boss]))

    gid_g = f"ash_{s}_skirmisher_vambraces"
    items.append(_ash_compile(gid_g, "Ash-Nomad Chitin & Flaked-Obsidian Skirmisher Vambraces", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_chitin, p_char, finger_paint=p_iron), rough=0.19)))

    gid_l = f"ash_{s}_skirmisher_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_char, bag=0.012), pattern="ashnomad/fret-band", pat_albedo_mix=0.46)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_chitin, trim_paint=p_bone, lames=3, ease=0.025), rough=0.19)
    items.append(_ash_compile(gid_l, "Ash-Nomad Quilted Ash-Breeches & Chitin Skirmisher Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_skirmisher_greaves"
    items.append(_ash_compile(gid_f, "Ash-Nomad Scaled Runner-Leather & Chitin Skirmisher Greaves", "feet", _lacquered_chitin_pbr(_proud_boots(gid_f, p_iron, p_chitin, cuff_paint=P("ash_runner_hide", 0.05, fabric="leather.reptile.scute"), top=0.40), rough=0.20)))

    gid_b = f"ash_{s}_skirmisher_quiver"
    pad_pts, pm = _dorsal_pad(gid_b, p_char, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_dart_case", pm, -0.02, 0.0, 0.14, 0.19, 0.052, p_chitin)
    _lacquered_chitin_pbr(case_pt, rough=0.19)
    d1 = tube(gid_b + "_obs_jav_1", [pc + np.array([-0.035, 0.028, -0.10]), pc + np.array([0.035, 0.032, 0.16])], [0.0085, 0.0055], p_obs, n=8, rigid_joint="Spine2")
    d2 = tube(gid_b + "_obs_jav_2", [pc + np.array([0.0, 0.030, -0.10]), pc + np.array([0.060, 0.034, 0.15])], [0.0085, 0.0055], p_bone, n=8, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Lacquered Chitin Obsidian-Dart Quiver", "back", _lock_dorsal([pad_pts, case_pt, d1, d2])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_09_staghorn_lancer(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """9. `staghorn_lancer` — lacquered beetle-elytra heavy cavalry (`msh_ash_nomad_crescent_blade` + `msh_ash_nomad_curved_shield`)."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_elytra = P("ash_chitin_amber", 0.03, [
        B("top", 0.0, 0.014, "solid", "ash_iron_black"),
        B("bottom", 0.0, 0.044, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.05),
    ], [PN(0.0, 1.0, "ash_nazca_panel", "ash_yellow", "ash_chitin", 0.16)], fabric="leather.chitin.carapace")
    p_dark_ch = P("ash_chitin_dark", 0.03, fabric="armor.lamellar.chitin")
    p_nazca_b = P("ash_slate_blue", 0.04, [
        B("bottom", 0.0, 0.046, "ash_fret_blue", "ash_yellow", "ash_slate_blue", 0.05),
    ], [PN(0.0, 1.0, "ash_nazca_blue", "ash_yellow", "ash_slate_blue", 0.20)], fabric=WOOL)
    p_bone = P("ash_bone", 0.03, fabric="armor.lamellar.horn")
    p_iron = P("ash_iron_black", 0.03, fabric="metal.iron")

    gid_h = f"ash_{s}_lancer_helm"
    bowl = _lacquered_chitin_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_elytra, f_brow=0.645, ease=0.0185), rough=0.17, pattern="ashnomad/nazca-panel", pat_albedo_mix=0.36)
    brow = _lacquered_chitin_pbr(_brow_band(gid_h + "_brow", p_dark_ch, f0=0.645, f1=0.80, ease=0.0225), rough=0.17)
    gogs = _outside_in_ash_goggles(gid_h, p_iron, p_dark_ch)
    nape = _lacquered_chitin_pbr(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_elytra, drop=0.074, flare=0.026), rough=0.18)
    mands = _lacquered_chitin_pbr(_staghorn_mandible_crest(gid_h, p_dark_ch, scale_h=1.10), rough=0.17)
    items.append(_ash_compile(gid_h, "Ash-Nomad Lacquered Staghorn-Mandible Beetle-Cavalry Helm", "head", [bowl, brow, gogs, nape, mands], covers_hair=True))

    gid_t = f"ash_{s}_lancer_cuirass"
    trunk = _lacquered_chitin_pbr(
        torso_tube(gid_t + "_cuirass", TOP - 0.011, WAIST - 0.058, 0.023, p_elytra, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        rough=0.17, pattern="ashnomad/nazca-panel", pat_albedo_mix=0.40,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_nazca_b), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _lacquered_chitin_pbr(_safe_peaked_yoke(gid_t + "_pronotum", 0.118, p_dark_ch, [trunk], drop=0.095, v_point=0.026), rough=0.17)
    ncol = _low_neckline_band(gid_t + "_neck", p_bone, [trunk, gor])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_elytra, [trunk, gor], reach=0.23), rough=0.17)
    baldric = _proud_baldric(gid_t + "_scabbard_sling", p_iron, [trunk, gor], width=0.050, clearance=0.0108)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_dark_ch, [trunk, baldric], clearance=0.0106), roughness=0.18, lacquer=True)
    gg_med = _gas_giant_chest_medallion(gid_t, CHEST + 0.014, p_bone, p_dark_ch, [trunk, gor, baldric])
    items.append(_ash_compile(gid_t, "Ash-Nomad Lacquered Staghorn-Elytra Heavy Cavalry Cuirass", "torso", [trunk, slvs, gor, ncol, plds, baldric, belt, gg_med]))

    gid_g = f"ash_{s}_lancer_gauntlets"
    items.append(_ash_compile(gid_g, "Ash-Nomad Lacquered Beetle-Carapace Lancer Gauntlets", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_elytra, p_dark_ch, finger_paint=p_bone), rough=0.18)))

    gid_l = f"ash_{s}_lancer_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_nazca_b, bag=0.014), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.56)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_elytra, trim_paint=p_bone, lames=4, ease=0.026), rough=0.17)
    items.append(_ash_compile(gid_l, "Ash-Nomad Blue-Nazca Riding Breeches & Lacquered Elytra Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_lancer_boots"
    items.append(_ash_compile(gid_f, "Ash-Nomad Lacquered Chitin & Runner-Leather Cavalry Greaves", "feet", _lacquered_chitin_pbr(_proud_boots(gid_f, p_dark_ch, p_elytra, cuff_paint=p_bone, top=0.41), rough=0.18)))

    gid_b = f"ash_{s}_lancer_wings"
    pad_pts, pm = _dorsal_pad(gid_b, p_nazca_b, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_elytra_saddle", pm, -0.01, 0.0, 0.16, 0.21, 0.056, p_dark_ch)
    _lacquered_chitin_pbr(case_pt, rough=0.18)
    wing_l = _lacquered_chitin_pbr(rosette(gid_b + "_elytra_l", pc + np.array([-0.042, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068, p_elytra, n=16, thick=0.016, rigid_joint="Spine2"), rough=0.16)
    wing_r = _lacquered_chitin_pbr(rosette(gid_b + "_elytra_r", pc + np.array([0.042, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068, p_elytra, n=16, thick=0.016, rigid_joint="Spine2"), rough=0.16)
    mast = tube(gid_b + "_pennant_mast", [pc + np.array([0.0, 0.028, -0.08]), pc + np.array([0.0, 0.034, 0.17])], [0.010, 0.006], p_bone, n=8, rigid_joint="Spine2")
    items.append(_ash_compile(gid_b, "Ash-Nomad Dorsal Twin Beetle-Elytra & Lancer Standard Pack", "back", _lock_dorsal([pad_pts, case_pt, wing_l, wing_r, mast])))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


def _tier_10_ash_chieftain(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, str]]:
    """10. `ash_chieftain` — court gilt-chitin (`rough=0.16`), crimson/yellow shot silk & mandible-crested warlord."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_court_chitin = P("ash_chitin_amber", 0.03, [
        B("top", 0.0, 0.014, "solid", "ash_court_gold"),
        B("bottom", 0.0, 0.050, "ash_fret_band", "ash_court_gold", "ash_red", 0.05),
    ], [PN(0.0, 1.0, "ash_med_sun", "ash_court_gold", "ash_chitin_dark", 0.18)], fabric="armor.lamellar.urushi")
    p_gold = P("ash_court_gold", 0.02, [
        B("bottom", 0.0, 0.012, "solid", "ash_vermilion"),
    ], fabric="metal.gold")
    p_silk_red = P("ash_vermilion", 0.03, [
        B("bottom", 0.0, 0.054, "ash_fret_band", "ash_yellow", "ash_cloth_black", 0.05),
    ], [PN(0.0, 1.0, "ash_med_sun", "ash_yellow", "ash_red", 0.22)], fabric="cloth.silk.shot")
    p_cape_silk = P("ash_cloth_black", 0.04, [
        B("bottom", 0.0, 0.062, "ash_fret_band", "ash_yellow", "ash_vermilion", 0.06),
    ], [PN(0.0, 1.0, "ash_nazca_panel", "ash_yellow", "ash_red", 0.24)], fabric="cloth.silk.golden_cable")

    gid_h = f"ash_{s}_chieftain_crown"
    bowl = _lacquered_chitin_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_court_chitin, f_brow=0.645, ease=0.0185), rough=0.16, pattern="ashnomad/medallion-sun", pat_albedo_mix=0.42)
    crown = _brow_band(gid_h + "_gilt_diadem", p_gold, f0=0.645, f1=0.815, ease=0.023, flare=0.009)
    mask = _outside_in_litham_veil(gid_h + "_gilt_ash_mask", p_gold)
    nape = _lacquered_chitin_pbr(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_court_chitin, drop=0.076, flare=0.026), rough=0.16)
    mands = _staghorn_mandible_crest(gid_h, p_gold, scale_h=1.18)
    comb = crest(gid_h + "_sun_crest", 0.036, p_gold, host_part=bowl)
    items.append(_ash_compile(gid_h, "Ash-Nomad Gilt-Mandible & Lacquered-Carapace Chieftain Crown", "head", [bowl, crown, mask, nape, mands, comb], covers_hair=True, covers_face=True))

    gid_t = f"ash_{s}_chieftain_cuirass"
    trunk = _lacquered_chitin_pbr(
        torso_tube(gid_t + "_panoply", TOP - 0.011, WAIST - 0.058, 0.023, p_court_chitin, ease_bottom=0.020, n=48, rows=16, hull_from=CHEST + 0.02),
        rough=0.16, pattern="ashnomad/medallion-sun", pat_albedo_mix=0.45,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_silk_red), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.60)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _tag_pbr(_safe_peaked_yoke(gid_t + "_gilt_pectoral", 0.118, p_gold, [trunk], drop=0.098, v_point=0.028), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.36)
    ncol = _low_neckline_band(gid_t + "_neck", p_gold, [trunk, gor])
    plds = _lacquered_chitin_pbr(_proud_pauldrons(gid_t, p_court_chitin, [trunk, gor], reach=0.23), rough=0.16)
    baldric = _proud_baldric(gid_t + "_royal_baldric", p_gold, [trunk, gor], width=0.050, clearance=0.0108)
    belt = _proud_belt(gid_t + "_gilt_belt", WAIST - 0.040, WAIST + 0.034, p_gold, [trunk, baldric], clearance=0.0106)
    med = _gas_giant_chest_medallion(gid_t, CHEST + 0.014, p_gold, p_silk_red, [trunk, gor, baldric])
    items.append(_ash_compile(gid_t, "Ash-Nomad Court Lacquered-Chitin, Gold & Silk Warlord Panoply", "torso", [trunk, slvs, gor, ncol, plds, baldric, belt, med]))

    gid_g = f"ash_{s}_chieftain_gauntlets"
    items.append(_ash_compile(gid_g, "Ash-Nomad Gilt-Inlaid Lacquered Chieftain Gauntlets", "gloves", _lacquered_chitin_pbr(_sealed_gloves(gid_g, p_court_chitin, p_silk_red, finger_paint=p_gold), rough=0.16)))

    gid_l = f"ash_{s}_chieftain_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_silk_red, bag=0.015), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.58)
    tas = _lacquered_chitin_pbr(hinged_tassets(gid_l, p_court_chitin, trim_paint=p_gold, lames=4, ease=0.026), rough=0.16)
    items.append(_ash_compile(gid_l, "Ash-Nomad Crimson Sun-Silk Breeches & Gilt-Chitin Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"ash_{s}_chieftain_sabatons"
    items.append(_ash_compile(gid_f, "Ash-Nomad Gilt-Rimmed Lacquered Carapace Warlord Sabatons", "feet", _lacquered_chitin_pbr(_proud_boots(gid_f, p_court_chitin, p_gold, cuff_paint=p_silk_red, top=0.41), rough=0.17)))

    gid_b = f"ash_{s}_chieftain_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.10, p_cape_silk, [trunk, gor, baldric, belt]), pattern="ashnomad/nazca-panel", pat_albedo_mix=0.64)
    items.append(_ash_compile(gid_b, "Ash-Nomad Court Nazca-Brocade & Gold-Fret Chieftain Mantle", "back", [cp]))

    return items, {"head": gid_h, "torso": gid_t, "gloves": gid_g, "legs": gid_l, "feet": gid_f, "back": gid_b}


_TIER_BUILDERS = [
    _tier_01_runner_herder,
    _tier_02_grub_vintner,
    _tier_03_chitin_wright,
    _tier_04_ash_weaver,
    _tier_05_plume_scout,
    _tier_06_millipede_drover,
    _tier_07_ancestor_shaman,
    _tier_08_obsidian_skirmisher,
    _tier_09_staghorn_lancer,
    _tier_10_ash_chieftain,
]


def _compile_sex_shard(args: Tuple[str, int, int]) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    sex_short, i0, i1 = args
    body_id = "mpfb_male" if sex_short == "m" else "mpfb_female"
    with ashnomad_motif_scope():
        set_body(body_id)
        all_items: List[Dict[str, Any]] = []
        outfits_sex: Dict[str, Dict[str, Any]] = {}
        for (tid, _, _, hold_dict), fn in zip(ASHNOMAD_TIER_SPECS[i0:i1], _TIER_BUILDERS[i0:i1]):
            tier_items, slot_ids = fn(sex_short)
            all_items.extend(tier_items)
            outf: Dict[str, Any] = dict(slot_ids)
            outf["hold"] = dict(hold_dict)
            outf["godot_native"] = True
            outfits_sex[tid] = outf
        return all_items, outfits_sex


# ===========================================================================================================
# 4. FOUR NAMED HERO / PC PRESETS (`named_characters`: 2 `ashnomad` + 2 `andaru` + `0.0`-share tier presets)
# ===========================================================================================================

def _build_named_heroes_and_patches(
    male_outfits: Dict[str, Dict[str, Any]],
    female_outfits: Dict[str, Dict[str, Any]],
) -> Tuple[List[Dict[str, Any]], List[Dict[str, Any]], Dict[str, str]]:
    """Create 4 Named Hero/PC presets (`2 ashnomad` + `2 andaru`) for `named_characters` and `0.0`-share tiers."""
    hero_labels_ash: Dict[str, str] = {}

    # 1. `hero_plumelands_beetle_khan` (`ashnomad`, Important NPC)
    for s, omap in (("m", male_outfits), ("f", female_outfits)):
        omap["hero_plumelands_beetle_khan"] = {
            "head": f"ash_{s}_chieftain_crown",
            "torso": f"ash_{s}_chieftain_cuirass",
            "gloves": f"ash_{s}_chieftain_gauntlets",
            "legs": f"ash_{s}_lancer_tassets",
            "feet": f"ash_{s}_chieftain_sabatons",
            "back": f"ash_{s}_chieftain_mantle",
            "hold": {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_curved_shield"},
            "char_type": "important_npc",
            "skin": ["#6e5849"],
            "hair": "braid01",
            "hair_colors": ["#1e1a18"],
            "eye_colors": ["#c97b28"],
            "morph": {"height": 0.32, "muscle": 0.56, "weight": 0.18, "age": 0.26},
            "godot_native": True,
        }
    hero_labels_ash["hero_plumelands_beetle_khan"] = "Khagan Voryn Staghorn · Plumelands High Beetle-Khan (Hero)"

    # 2. `hero_ancestor_triskele_seer` (`ashnomad`, Important NPC)
    for s, omap in (("m", male_outfits), ("f", female_outfits)):
        omap["hero_ancestor_triskele_seer"] = {
            "head": f"ash_{s}_shaman_crown",
            "torso": f"ash_{s}_shaman_vestment",
            "gloves": f"ash_{s}_weaver_cuffs",
            "legs": f"ash_{s}_shaman_skirt",
            "feet": f"ash_{s}_shaman_boots",
            "back": f"ash_{s}_shaman_totem",
            "hold": {"R": "ash_gas_giant_censer", "L": "ash_chitin_tally_board"},
            "char_type": "important_npc",
            "skin": ["#856d5b"],
            "hair": "fourstrandbraid" if s == "m" else "elvs_reverse_french_braid_bun",
            "hair_colors": ["#2e2723"],
            "eye_colors": ["#d49a24"],
            "morph": {"height": 0.18, "muscle": 0.28, "weight": -0.08, "age": 0.44},
            "godot_native": True,
        }
    hero_labels_ash["hero_ancestor_triskele_seer"] = "Mother Naryu Three-Spirals · Ancestor-Pole Triskele Seer (Hero)"

    # 3. `hero_throne_plume_archon` (`andaru`, Important NPC via non-destructive `tier_patches`)
    archon_m = {
        "head": "and_m_cinder_khan_crown",
        "torso": "and_m_cinder_khan_panoply",
        "gloves": "and_m_cagebulb_guide_gloves",
        "legs": "and_m_rheolith_vanguard_tassets",
        "feet": "and_m_cinder_khan_sabatons",
        "back": "and_m_cagebulb_guide_beacon",
        "hold": {"R": "andaru_plume_barometer_staff", "L": "andaru_cagebulb_lantern"},
        "char_type": "important_npc",
        "skin": ["#755d4b"],
        "hair": "long01",
        "hair_colors": ["#26201c"],
        "eye_colors": ["#c97b28"],
        "morph": {"height": 0.28, "muscle": 0.42, "age": 0.36},
        "godot_native": True,
    }
    archon_f = dict(archon_m, **{
        "head": "and_f_cinder_khan_crown",
        "torso": "and_f_cinder_khan_panoply",
        "gloves": "and_f_cagebulb_guide_gloves",
        "legs": "and_f_rheolith_vanguard_tassets",
        "feet": "and_f_cinder_khan_sabatons",
        "back": "and_f_cagebulb_guide_beacon",
    })

    # 4. `pc_staghorn_outrider` (`andaru`, Recruitable PC via non-destructive `tier_patches`)
    outrider_f = {
        "head": "and_f_nazca_outrider_helm",
        "torso": "and_f_nazca_outrider_coat",
        "gloves": "and_f_fume_scout_bracers",
        "legs": "and_f_nazca_outrider_chaps",
        "feet": "and_f_nazca_outrider_boots",
        "back": "and_f_nazca_outrider_cape",
        "hold": {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_scabbard"},
        "char_type": "pc",
        "role": "pc",
        "skin": ["#8e735d"],
        "hair": "ponytail01",
        "hair_colors": ["#181412"],
        "eye_colors": ["#b35c20"],
        "morph": {"height": 0.20, "muscle": 0.48, "weight": -0.05, "age": -0.06},
        "godot_native": True,
    }
    outrider_m = dict(outrider_f, **{
        "head": "and_m_nazca_outrider_helm",
        "torso": "and_m_nazca_outrider_coat",
        "gloves": "and_m_fume_scout_bracers",
        "legs": "and_m_nazca_outrider_chaps",
        "feet": "and_m_nazca_outrider_boots",
        "back": "and_m_nazca_outrider_cape",
    })

    andaru_tier_patches = [
        {
            "people_id": "andaru",
            "tier_id": "hero_throne_plume_archon",
            "share": 0.0,
            "label": "Archon Sar-Ilum · Throne Plume-Archon (Hero)",
            "male": archon_m,
            "female": archon_f,
        },
        {
            "people_id": "andaru",
            "tier_id": "pc_staghorn_outrider",
            "share": 0.0,
            "label": "Zeyra Ash-Stride · Recruitable Staghorn Outrider (PC)",
            "male": outrider_m,
            "female": outrider_f,
        },
    ]

    named_characters = [
        {
            "id": "hero_plumelands_beetle_khan",
            "name": "Khagan Voryn Staghorn (Plumelands High Beetle-Khan)",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "ashnomad",
            "tier": "hero_plumelands_beetle_khan",
            "body": "mpfb_male",
            "seed": 611,
            "skin": "#6e5849",
            "hair": "braid01",
            "morph": {"height": 0.32, "muscle": 0.56, "weight": 0.18, "age": 0.26},
            "hold": {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_curved_shield"},
            "outfit": {sl: male_outfits["hero_plumelands_beetle_khan"][sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")},
        },
        {
            "id": "hero_ancestor_triskele_seer",
            "name": "Mother Naryu Three-Spirals (Ancestor-Pole Triskele Seer)",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "ashnomad",
            "tier": "hero_ancestor_triskele_seer",
            "body": "mpfb_female",
            "seed": 612,
            "skin": "#856d5b",
            "hair": "elvs_reverse_french_braid_bun",
            "morph": {"height": 0.18, "muscle": 0.28, "weight": -0.08, "age": 0.44},
            "hold": {"R": "ash_gas_giant_censer", "L": "ash_chitin_tally_board"},
            "outfit": {sl: female_outfits["hero_ancestor_triskele_seer"][sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")},
        },
        {
            "id": "hero_throne_plume_archon",
            "name": "Archon Sar-Ilum (Throne Plume-Archon)",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "andaru",
            "tier": "hero_throne_plume_archon",
            "body": "mpfb_male",
            "seed": 613,
            "skin": "#755d4b",
            "hair": "long01",
            "morph": {"height": 0.28, "muscle": 0.42, "age": 0.36},
            "hold": {"R": "andaru_plume_barometer_staff", "L": "andaru_cagebulb_lantern"},
            "outfit": {sl: archon_m[sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")},
        },
        {
            "id": "pc_staghorn_outrider",
            "name": "Zeyra Ash-Stride (Recruitable Staghorn Outrider PC)",
            "char_type": "pc",
            "role": "pc",
            "people": "andaru",
            "tier": "pc_staghorn_outrider",
            "body": "mpfb_female",
            "seed": 614,
            "skin": "#8e735d",
            "hair": "ponytail01",
            "morph": {"height": 0.20, "muscle": 0.48, "weight": -0.05, "age": -0.06},
            "hold": {"R": "msh_ash_nomad_crescent_blade", "L": "msh_ash_nomad_scabbard"},
            "outfit": {sl: outrider_f[sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")},
        },
    ]
    return named_characters, andaru_tier_patches, hero_labels_ash


def verify_ashnomad_outputs(
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    people_entry: Dict[str, Any],
    named_characters: Sequence[Dict[str, Any]],
    tier_patches: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F=120, got {len(male_items)}M+{len(female_items)}F"
    assert len(named_characters) == 4, f"Expected 4 named_characters, got {len(named_characters)}"
    assert sum(1 for nc in named_characters if nc["people"] == "ashnomad") == 2
    assert sum(1 for nc in named_characters if nc["people"] == "andaru") == 2

    # Verify positive crowd shares sum to exact 1.000000 and all 0.0-share heroes sit strictly LAST
    pos_shares = [Decimal(f"{w:.6f}") for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert sum(pos_shares) == Decimal("1.000000"), f"Positive shares sum to {sum(pos_shares)} != 1.000000"
    seen_zero = False
    for tid, w in people_entry["tiers"]:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive tier {tid} placed after 0.0-share tier!"

    # Load all known props (`props.json` + `out/ash_andaru_props_manifest.json`)
    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }
    ash_props_mf = HERE / "out" / "ash_andaru_props_manifest.json"
    if ash_props_mf.exists():
        for p in json.loads(ash_props_mf.read_text(encoding="utf-8")).get("props", []):
            props_map[p["id"]] = p

    # Verify every piece GLB & gshapes, torso z-cap, and 0 Head/face_* weights on non-head slots
    set_body("mpfb_male")
    top_m = float(core.TOP)
    set_body("mpfb_female")
    top_f = float(core.TOP)

    for it in list(male_items) + list(female_items):
        gid = it["id"]
        slot = it["slot"]
        top_z = top_m if gid.startswith("ash_m_") else top_f
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.is_file() and gp.stat().st_size > 4096, f"Missing/empty GLB: {gp}"
        assert gsh.is_file() and gsh.stat().st_size > 64, f"Missing/empty gshapes: {gsh}"

        j, b = glbio.read_glb(gp.read_bytes())
        assert len(j.get("images", [])) >= 3, f"{gid}: <3 PBR textures"
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req in at, f"{gid} missing {req}"

        P_arr = glbio.accessor(j, b, at["POSITION"])
        if slot == "torso":
            y_max = float(P_arr[:, 1].max())
            assert y_max <= top_z - 0.008 + 1e-4, f"{gid} neckline y_max={y_max:.4f} > TOP-0.008 ({top_z - 0.008:.4f})!"

        if slot != "head" and j.get("skins"):
            sk_joints = j["skins"][0]["joints"]
            j_names = [str(j["nodes"][ni].get("name", "")).split(":")[-1] for ni in sk_joints]
            head_set = [
                idx for idx, nm in enumerate(j_names)
                if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
            ]
            if head_set:
                J0 = glbio.accessor(j, b, at["JOINTS_0"])
                W0 = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad_v = int((np.isin(J0, head_set) & (W0 > 0)).any(axis=1).sum())
                assert bad_v == 0, f"{gid} ({slot}) has {bad_v} vertices weighted to Head/face_*!"

    # Verify all outfits & prop hands
    m_map = {it["id"]: it["slot"] for it in male_items}
    f_map = {it["id"]: it["slot"] for it in female_items}
    for sex_k, id_map in (("male", m_map), ("female", f_map)):
        for tid, _ in people_entry["tiers"]:
            outf = people_entry["outfits"][sex_k][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                assert outf[sl] in id_map and id_map[outf[sl]] == sl, f"Invalid {sex_k}.{tid}.{sl}: {outf[sl]}"
            for hk, pid in (outf.get("hold") or {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_k}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch {pid}: expected {props_map[pid]['hand']}, got {hk}"

    for tp in tier_patches:
        for sex_k in ("male", "female"):
            for hk, pid in (tp[sex_k].get("hold") or {}).items():
                assert pid in props_map and props_map[pid]["hand"] == hk, f"Invalid patch hold {tp['tier_id']}.{hk}={pid}"


def main() -> None:
    t0 = time.perf_counter()
    verify_ashnomad_patterns()
    print("[ashnomad_native] Compiling 120 M+F 1K PBR Ash-Nomad garments (60M + 60F) across 4 workers...")
    with ProcessPoolExecutor(max_workers=4) as pool:
        f_m0 = pool.submit(_compile_sex_shard, ("m", 0, 5))
        f_m1 = pool.submit(_compile_sex_shard, ("m", 5, 10))
        f_f0 = pool.submit(_compile_sex_shard, ("f", 0, 5))
        f_f1 = pool.submit(_compile_sex_shard, ("f", 5, 10))
        mi0, mo0 = f_m0.result()
        mi1, mo1 = f_m1.result()
        fi0, fo0 = f_f0.result()
        fi1, fo1 = f_f1.result()
    male_items = mi0 + mi1
    male_outfits = {**mo0, **mo1}
    female_items = fi0 + fi1
    female_outfits = {**fo0, **fo1}

    named_characters, andaru_tier_patches, hero_labels_ash = _build_named_heroes_and_patches(male_outfits, female_outfits)

    tiers_list: List[List[Any]] = [[tid, round(float(w), 6)] for tid, w, _, _ in ASHNOMAD_TIER_SPECS]
    tiers_list.extend([
        ["hero_plumelands_beetle_khan", 0.0],
        ["hero_ancestor_triskele_seer", 0.0],
    ])
    tier_labels = {tid: lbl for tid, _, lbl, _ in ASHNOMAD_TIER_SPECS}
    tier_labels.update(hero_labels_ash)

    people_entry: Dict[str, Any] = {
        "id": CULTURE_ID,
        "name": "Ash Nomads of the Plumelands",
        "aliases": ["plumelands_nomads", "ashlanders"],
        "region": "The Plumelands · Volcanic Ash-Plains & Crater Drylands",
        "godot_native": True,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "Mobile volcanic ash-plain pastoralists and staghorn-beetle cavalry of the Plumelands "
            "(kits/catalog/krator-master-furniture-ashnomad.js): kinsfolk of the Chichani and Dhelv Zeijani "
            "who herd giant millipedes for chitin and grub-wine and six-legged ash-runners for scaled hides, "
            "meat, and ash-incubated eggs, clad in charcoal-to-ash-grey peaked dust coats with yellow, "
            "vermilion, and slate-blue Nazca hummingbird/spiral panels & Dunmer step-frets, wrap-around "
            "ash-screen goggles, and glossy lacquered beetle/millipede carapace armor."
        ),
        "ancestry": {
            "african": [0.12, 0.32],
            "asian": [0.40, 0.65],
            "caucasian": [0.14, 0.36],
        },
        "skin": ["#9e816b", "#856d5b", "#6e5849", "#57453a"],
        "hair": ["#181412", "#241e1b", "#38302a", "#504740"],
        "eyes": ["#c97b28", "#a8521e", "#d49a24", "#472a1c"],
        "grey": 0.48,
        "beard": 0.25,
        "morph": {
            "cheek-bones-decr-incr": [0.15, 0.58],
            "eye-scale-decr-incr": [0.05, 0.32],
            "nose-hump-decr-incr": [0.08, 0.52],
        },
        "styles": {
            "male": [
                "braid01",
                "fourstrandbraid",
                "long01",
                "ponytail01",
                "short02",
            ],
            "female": [
                "braid01",
                "elvs_reverse_french_braid_bun",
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

    verify_ashnomad_outputs(male_items, female_items, people_entry, named_characters, andaru_tier_patches)

    elapsed = time.perf_counter() - t0
    manifest_path = write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem=CULTURE_ID,
        tier_patches=andaru_tier_patches,
    )

    # Inject `named_characters` cleanly into `out/ashnomad_manifest.json`
    doc = json.loads(manifest_path.read_text(encoding="utf-8"))
    doc["named_characters"] = named_characters
    manifest_path.write_text(json.dumps(doc, indent=1), encoding="utf-8", newline="\n")
    print(f"[ashnomad_native] Added {len(named_characters)} named_characters presets -> {manifest_path}")


if __name__ == "__main__":
    main()
