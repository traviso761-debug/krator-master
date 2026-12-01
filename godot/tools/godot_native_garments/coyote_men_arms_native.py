"""Godot-Native Coyote Men Arms-Matched Therian Digitigrade Wardrobe Suite (`coyote_men_arms_native.py`).

Preserves 100% of existing 12 `coyote_men` tiers in `peoples.json` and authors 5 bespoke M+F digitigrade
warrior tiers (`30M + 30F = 60` v2 1K PBR + `UV2` beveled pieces, prefix `cyn_`) equipping ALL 5 remaining
`msh_coyoteman_*` weapons & shields (`msh_coyoteman_short_bow_arrows`, `msh_coyoteman_buffalo_hide_shield`,
`msh_coyoteman_shield_with_cover`, `msh_coyoteman_small_round_shield`, `msh_coyoteman_thick_round_shield`)
with strict `mod_head_coyote` / `mod_legs_coyote` / `mod_tail_coyote` therian geometry & zero-gold taboo.

Writes `godot/tools/godot_native_garments/out/coyote_men_manifest.json`.
"""
from __future__ import annotations

import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import arms2  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, FastBVH, set_body, spine_at, first_hit, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import limb_tube, sleeve  # noqa: E402
from garments.types.headgear import horn  # noqa: E402
from garments.types.accoutrements import blob  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402

CULTURE_ID = "coyote_men"

# Strict Outlands Coyote palette (ZERO yellow/gold!) matched to `msh_coyoteman_*` rawhide/bronze/turquoise sRGB stops
COY_HEX = {
    "cyn_buffalo_dark":  "#6e4322",
    "cyn_buffalo_tan":   "#946338",
    "cyn_buffalo_warm":  "#b17f4d",
    "cyn_rawhide_pale":  "#c59462",
    "cyn_shroud_umber":  "#5d3721",
    "cyn_shroud_ochre":  "#8c5c37",
    "cyn_bow_mesquite":  "#50371f",
    "cyn_buckskin":      "#a37448",
    "cyn_turq":          "#2e9e92",
    "cyn_verdigris":     "#3b9478",
    "cyn_jasper":        "#9e3324",
    "cyn_cochineal":     "#8e1b2c",
    "cyn_indigo":        "#1e2b4f",
    "cyn_impactite":     "#1c1e22",
    "cyn_bronze":        "#9a5c32",
    "cyn_bronze_dark":   "#633a1f",
    "cyn_agave":         "#cfc3a2",
    "cyn_bone_white":    "#ebe4d4",
    "cyn_ostrich_black": "#1c1c20",
}

COY_PATTERNS = {
    "cyn_kilim":       "coyote/kilim",
    "cyn_frieze":      "coyote/frieze",
    "cyn_turq_mosaic": "coyote/turquoise-mosaic",
    "cyn_runner_wv":   "coyote/turquoise-runner-weave",
    "cyn_jasper_brig": "coyote/impactite-jasper-brigandine",
    "cyn_hum_carv":    "korona/hum-carving",
}

REQUIRED_PROPS = [
    "msh_coyoteman_short_bow_arrows",
    "msh_coyoteman_buffalo_hide_shield",
    "msh_coyoteman_shield_with_cover",
    "msh_coyoteman_small_round_shield",
    "msh_coyoteman_thick_round_shield",
]

_COY_HEAD_BVH: Dict[str, FastBVH] = {}
_COY_THIGH_PTS: Dict[str, np.ndarray] = {}


def _coy_custom_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    base = style.split(":")[0] if isinstance(style, str) else ""
    if base != "cyn_ostrich_plume":
        return None
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    barb = 0.85 + 0.15 * np.sin((v * 26.0 - np.abs(u - 0.5) * 14.0) * math.pi)
    tip_blk = v < 0.44
    shaft = np.abs(u - 0.5) < 0.048
    c_pl = np.where(tip_blk[..., None], np.asarray(C["cyn_ostrich_black"]), np.asarray(C["cyn_bone_white"]))
    img = np.clip(c_pl * barb[:, :, None], 0.0, 1.0)
    img[shaft] = C["cyn_bone_white"]
    return img


def _get_coyote_head_bvh(body_id: str) -> FastBVH:
    if body_id in _COY_HEAD_BVH:
        return _COY_HEAD_BVH[body_id]
    glb_p = lib.GODOT_CHAR_DIR / "pieces" / body_id / "mod_head_coyote.glb"
    j, buf = glbio.read_glb(glb_p.read_bytes())
    pts, tris, voff = [], [], 0
    for m in j["meshes"]:
        for pr in m["primitives"]:
            if "POSITION" not in pr["attributes"] or "indices" not in pr:
                continue
            mat_nm = (j["materials"][pr["material"]].get("name", "") if "material" in pr else "").lower()
            if any(skip in mat_nm for skip in ("ears", "eyes", "lids", "nose")):
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr["attributes"]["POSITION"]))
            T_arr = glbio.accessor(j, buf, pr["indices"]).reshape(-1, 3)
            pts.append(P_bl)
            tris.append(T_arr + voff)
            voff += len(P_bl)
    bvh = FastBVH(np.vstack(pts), np.vstack(tris))
    _COY_HEAD_BVH[body_id] = bvh
    return bvh


def _get_coyote_thigh_pts(body_id: str) -> np.ndarray:
    if body_id in _COY_THIGH_PTS:
        return _COY_THIGH_PTS[body_id]
    glb_p = lib.GODOT_CHAR_DIR / "pieces" / body_id / "mod_legs_coyote.glb"
    j, buf = glbio.read_glb(glb_p.read_bytes())
    chunks = []
    for m in j["meshes"]:
        for pr in m["primitives"]:
            if "POSITION" not in pr["attributes"]:
                continue
            mat_nm = (j["materials"][pr["material"]].get("name", "") if "material" in pr else "").lower()
            if "claws" in mat_nm:
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr["attributes"]["POSITION"]))
            chunks.append(P_bl[P_bl[:, 2] >= core.KNEE + 0.04])
    arr = np.vstack(chunks) if chunks else np.zeros((0, 3), dtype=np.float64)
    _COY_THIGH_PTS[body_id] = arr
    return arr


def _compile_coy(gid: str, label: str, slot: str, parts: List[Any], open_torso: bool = False) -> Dict[str, Any]:
    """Compile a `coyote_men` v2 garment and enforce strict beast/digitigrade runtime flags."""
    is_head = slot == "head"
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=is_head,
        covers_face=False,
        legged=False,
        open_torso=open_torso,
    )
    if is_head:
        ent["fits_beast"] = True
        ent["covers_hair"] = True
        ent.pop("covers_face", None)
    if slot == "torso" and open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
            if not ent["hide_parts"]:
                ent.pop("hide_parts", None)
    if slot == "legs":
        ent["fits_beast"] = True
        ent["loose"] = True
        ent.pop("legged", None)
    if slot == "feet":
        ent["fits_beast"] = True
        ent["digitigrade"] = True
    return ent


# ===========================================================================================================
# THERIAN HEAD, TORSO, DIGITIGRADE KILT & PAW-OPEN HOCK GREAVE BUILDERS
# ===========================================================================================================

def _coyote_brow_circlet(name: str, paint: Any, f0: float = 0.64, f1: float = 0.74, ease: float = 0.007, flare: float = 0.003) -> Part:
    a, b, up, bk, left = head_frame()
    coy_bvh = _get_coyote_head_bvh(core.BODY_ID)
    is_f = core.BODY_ID == "mpfb_female"
    rows, n = 7, 40
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    f_ear_cap = 0.60 if is_f else 0.69
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for j, (an, d) in enumerate(zip(angs, ds)):
        ear_l = math.exp(-((math.atan2(math.sin(an - 2.18), math.cos(an - 2.18)) / 0.52) ** 2))
        ear_r = math.exp(-((math.atan2(math.sin(an + 2.18), math.cos(an + 2.18)) / 0.52) ** 2))
        ear_w = min(1.0, ear_l + ear_r)
        back_w = max(0.0, math.cos(an)) ** 1.6
        fb_j = float(f0) - 0.24 * back_w - (0.06 if is_f else 0.03) * ear_w
        ft_j = (1.0 - ear_w) * (float(f1) - 0.04 * back_w) + ear_w * min(float(f1), f_ear_cap)
        fb_j = min(fb_j, ft_j - 0.065)
        for i in range(rows):
            u = i / float(rows - 1)
            f_ij = ft_j + (fb_j - ft_j) * u
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.36), 0.86)
            h_hum = first_hit(c_ray, d) or 0.092
            h_coy = coy_bvh.ray_cast(c_ray, d, maxd=0.26)
            r_base = max(float(h_hum) + 0.008, (float(h_coy) + max(ease, 0.006)) if h_coy is not None else 0.0)
            r_ij = min(r_base, float(h_hum) + 0.023) + float(flare) * (1.0 - u)
            Q[i, j] = c_ij + d * r_ij
    for _ in range(2):
        Q = 0.54 * Q + 0.23 * (np.roll(Q, 1, axis=1) + np.roll(Q, -1, axis=1))
    return Part(name, Q, True, ["top"] + ["body"] * (rows - 2) + ["bottom"], paint, rigid_joint="Head")


def _coyote_ear_notched_casque(name: str, paint: Any, ease: float = 0.008, rows: int = 11, n: int = 44) -> Part:
    a, b, up, bk, left = head_frame()
    coy_bvh = _get_coyote_head_bvh(core.BODY_ID)
    is_f = core.BODY_ID == "mpfb_female"
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    f_ear_notch = 0.56 if is_f else 0.68
    ear_sig = 0.58 if is_f else 0.50
    f_bot = np.zeros(n, dtype=np.float64)
    f_top = np.zeros(n, dtype=np.float64)
    for j, an in enumerate(angs):
        front_w = 0.5 + 0.5 * math.cos(an - math.pi)
        ear_l = math.exp(-((math.atan2(math.sin(an - 2.18), math.cos(an - 2.18)) / ear_sig) ** 2))
        ear_r = math.exp(-((math.atan2(math.sin(an + 2.18), math.cos(an + 2.18)) / ear_sig) ** 2))
        ear_w = min(1.0, ear_l + ear_r)
        f_top[j] = (1.0 - ear_w) * 0.95 + ear_w * f_ear_notch
        fb_raw = 0.30 + 0.35 * (front_w ** 0.85) - (0.07 if is_f else 0.02) * ear_w
        f_bot[j] = min(fb_raw, f_top[j] - 0.060)
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(rows - 1)
        for j, d in enumerate(ds):
            f_ij = f_top[j] + (f_bot[j] - f_top[j]) * u
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.34), 0.88)
            h_hum = first_hit(c_ray, d) or 0.094
            h_coy = coy_bvh.ray_cast(c_ray, d, maxd=0.26)
            r_base = max(float(h_hum) + 0.009, (float(h_coy) + max(ease, 0.007)) if h_coy is not None else 0.0)
            Q[i, j] = c_ij + d * min(r_base, float(h_hum) + 0.024)
    return Part(name, Q, True, ["top"] + ["body"] * (rows - 2) + ["bottom"], paint, rigid_joint="Head")


def _sagittal_ostrich_plume(gid: str, host_head: Part, paint_plume: Any, height: float = 0.14, tilt_bk: float = 0.05) -> Part:
    a, b, up, bk, _ = head_frame()
    p0, _ = lib.anchor_on_part(host_head, a + (b - a) * 0.70 + bk * 0.11, sink=0.003)
    p1 = p0 + up * (height * 0.55) + bk * (tilt_bk * 0.5)
    p2 = p0 + up * height + bk * tilt_bk
    return horn(f"{gid}_plume", [p0, p1, p2], 0.018, 0.005, paint_plume, n=10, rows=7, rigid_joint="Head")


def _coyote_sacral_tunic(gid: str, paint_body: Any, paint_collar: Any = None, ease: float = 0.024) -> Tuple[Part, Part]:
    trunk = torso_tube(f"{gid}_trunk", core.TOP - 0.004, core.WAIST - 0.056, ease, paint_body, n=48, rows=16)
    R_t, C_t = trunk.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_t, endpoint=False)
    for r_i in range(R_t):
        for c_i, an in enumerate(angs):
            pz = float(trunk.P[r_i, c_i, 2])
            if pz < core.WAIST - 0.003:
                sac_w = max(0.0, math.cos(an)) ** 3.6
                if sac_w > 1e-4:
                    trunk.P[r_i, c_i, 2] = pz + ((core.WAIST - 0.003) - pz) * sac_w
    col = stand_collar(gid, paint_collar or paint_body, high=0.016)
    return trunk, col


def _coyote_open_pelt_harness(gid: str, sash_paint: Any, belt_paint: Any, boss_paint: Any, bandeau_paint: Any) -> List[Part]:
    """Open-chest pelt-displaying Coyote harness (`open_torso=True`) with female chest bandeau & crossed baldrics."""
    parts: List[Part] = []
    host_list: List[Part] = []
    if core.BODY_ID == "mpfb_female":
        bd = torso_tube(f"{gid}_bandeau", core.CHEST + 0.058, core.CHEST - 0.052, 0.016, bandeau_paint, n=44, rows=8)
        parts.append(bd)
        host_list.append(bd)
    s1 = lib.proud_sash_baldric(f"{gid}_sash_a", sash_paint, host_parts=host_list, width=0.068, high=math.pi * 0.45)
    s2 = lib.proud_sash_baldric(f"{gid}_sash_b", sash_paint, host_parts=host_list + [s1], width=0.064, high=-math.pi * 0.45)
    blt = lib.proud_waist_belt(f"{gid}_belt", core.WAIST - 0.018, core.WAIST + 0.022, belt_paint, host_parts=host_list + [s1, s2], sacral_arch=0.024)
    anch, out_n = lib.anchor_on_part([s1, s2], chest_front(core.CHEST + 0.015, 0.032), sink=0.002)
    med = blob(f"{gid}_pectoral", anch, (0.056, 0.018, 0.056), boss_paint, n=14, rows=6, out=out_n, role="trinket")
    med.no_conform = True
    parts.extend([s1, s2, blt, med])
    return parts


def _dine_tail_clear_kilt(gid: str, paint_band: Any, paint_wrap: Any, paint_apron: Any, boss_paint: Any = None, flare: float = 0.080) -> List[Part]:
    """Digitigrade-safe open-seat split-kilt (`legged=False`, `fits_beast=True`, `arc=(0.26*pi, 1.74*pi)`)."""
    z_top = core.WAIST + 0.018
    z_bot = max(core.CROTCH - (0.140 if core.BODY_ID == "mpfb_male" else 0.118), core.KNEE + 0.078)
    wrap = torso_tube(
        f"{gid}_wrap", z_top, z_bot, 0.022, paint_wrap,
        n=56, rows=18, arc=(0.26 * math.pi, 1.74 * math.pi),
        hang_from=core.WAIST - 0.018, flare=flare, group_below=core.CROTCH + 0.02, hull_from=z_top, stiff=0.16,
    )
    coy_th = _get_coyote_thigh_pts(core.BODY_ID)
    if len(coy_th):
        R_w, C_w = wrap.P.shape[:2]
        for r_i in range(R_w):
            pz = float(np.median(wrap.P[r_i, :, 2]))
            if pz > core.CROTCH + 0.06:
                continue
            sub_th = coy_th[np.abs(coy_th[:, 2] - pz) <= 0.024]
            if not len(sub_th):
                continue
            c2 = spine_at(pz)[:2]
            th_d = sub_th[:, :2] - c2[None, :]
            th_r = np.hypot(th_d[:, 0], th_d[:, 1])
            for c_i in range(C_w):
                dx = float(wrap.P[r_i, c_i, 0] - c2[0])
                dy = float(wrap.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc <= 1e-6:
                    continue
                u_xy = np.array([dx / rc, dy / rc])
                sec = (th_d @ u_xy) / np.maximum(th_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_req = float(th_r[sec].max()) + 0.013
                    if rc < r_req:
                        wrap.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                        wrap.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        for r_i in range(1, R_w):
            c2_prev = spine_at(float(np.median(wrap.P[r_i - 1, :, 2])))[:2]
            c2_cur = spine_at(float(np.median(wrap.P[r_i, :, 2])))[:2]
            r_prev = np.hypot(wrap.P[r_i - 1, :, 0] - c2_prev[0], wrap.P[r_i - 1, :, 1] - c2_prev[1])
            dx_c = wrap.P[r_i, :, 0] - c2_cur[0]
            dy_c = wrap.P[r_i, :, 1] - c2_cur[1]
            r_cur = np.hypot(dx_c, dy_c)
            need = (r_cur < r_prev) & (r_cur > 1e-6)
            if need.any():
                sc = r_prev[need] / r_cur[need]
                wrap.P[r_i, need, 0] = c2_cur[0] + dx_c[need] * sc
                wrap.P[r_i, need, 1] = c2_cur[1] + dy_c[need] * sc

    R_w, C_w = wrap.P.shape[:2]
    angs_w = np.linspace(0.26 * math.pi, 1.74 * math.pi, C_w)
    C_ap = 19
    angs_ap = np.linspace(0.83 * math.pi, 1.17 * math.pi, C_ap)
    Q_ap = np.zeros((R_w, C_ap, 3), dtype=np.float64)
    for r_i in range(R_w):
        u_r = r_i / float(max(R_w - 1, 1))
        proud_r = 0.0030 + 0.0058 * min(1.0, r_i / 2.5)
        for j_a, an_a in enumerate(angs_ap):
            px_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 0]))
            py_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 1]))
            pz_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 2])) - 0.022 * (u_r ** 1.3)
            c2 = spine_at(max(pz_i, core.CROTCH))[:2]
            dx, dy = px_i - float(c2[0]), py_i - float(c2[1])
            rc = math.hypot(dx, dy)
            u_xy = np.array([dx / rc, dy / rc]) if rc > 1e-6 else np.array([0.0, -1.0])
            Q_ap[r_i, j_a] = [c2[0] + u_xy[0] * (rc + proud_r), c2[1] + u_xy[1] * (rc + proud_r), pz_i]
    grp_ap = ["helper-skirt" if float(Q_ap[k, :, 2].mean()) < core.CROTCH + 0.02 else "body" for k in range(R_w)]
    apron = Part(f"{gid}_apron", Q_ap, False, grp_ap, paint_apron, role="drape")
    apron.cloth = {"start": int(np.argmin(np.abs(Q_ap[:, :, 2].mean(axis=1) - (core.WAIST - 0.018)))), "stiff": 0.16, "layer": 2}
    apron.no_conform = True

    girdle = lib.proud_waist_belt(f"{gid}_girdle", core.WAIST - 0.020, core.WAIST + 0.024, paint_band, [wrap, apron], sacral_arch=0.024)
    out = [girdle, wrap, apron]
    if boss_paint is not None:
        anch, out_n = lib.anchor_on_part(girdle, chest_front(core.WAIST + 0.004, 0.032), sink=0.002)
        b_pt = blob(f"{gid}_buckle", anch, (0.056, 0.018, 0.050), boss_paint, n=14, rows=6, out=out_n, role="trinket")
        b_pt.no_conform = True
        out.append(b_pt)
    return out


def _digitigrade_hock_wraps(gid: str, paint_main: Any, paint_trim: Any, f_bot: float = 0.16, f_top: float = 0.60, ease: float = 0.010) -> List[Part]:
    """Paw-open digitigrade ankle/shin wraps (`z >= core.ANKLE + 0.038`, `hides <= 40`, `fits_beast=True, digitigrade=True`)."""
    pts: List[Part] = []
    z_floor = float(core.ANKLE) + 0.038
    for s in (L, R):
        foot_j, knee_j = J(s + "Foot"), J(s + "Leg")
        p0 = foot_j + (knee_j - foot_j) * float(f_bot)
        p1 = foot_j + (knee_j - foot_j) * float(f_top)
        sh = limb_tube(f"{gid}_shin_{s[0]}", p0, p1, ease, paint_main, n=20, rows=8, ease_end=ease + 0.002, rmax=0.125, role="band", side=s[0])
        sh.P[:, :, 2] = np.maximum(sh.P[:, :, 2], z_floor)
        pts.append(sh)
        c_top = p1 - (p1 - p0) * 0.16
        tr = limb_tube(f"{gid}_cuff_{s[0]}", c_top, p1, ease + 0.004, paint_trim, n=20, rows=3, rmax=0.130, role="band", side=s[0])
        tr.P[:, :, 2] = np.maximum(tr.P[:, :, 2], z_floor + 0.004)
        pts.append(tr)
    return pts


def _coyote_vambraces(gid: str, paint_main: Any, boss_paint: Any = None, ease: float = 0.014) -> List[Part]:
    pts: List[Part] = []
    for s in (L, R):
        br = sleeve(f"{gid}_bracer_{s[0]}", s, paint_main, f0=0.34, f1=0.90, ease=ease, flare=0.002, rows=9, n=24)
        pts.append(br)
        if boss_paint is not None:
            mid_r = br.P[br.P.shape[0] // 2]
            idx_top = int(np.argmax(mid_r[:, 2]))
            anch = mid_r[idx_top].copy()
            out_v = anch - mid_r.mean(axis=0)
            out_v /= max(float(np.linalg.norm(out_v)), 1e-6)
            gem = blob(f"{gid}_gem_{s[0]}", anch - out_v * 0.002, (0.026, 0.014, 0.030), boss_paint, n=12, rows=5, out=out_v, rigid_joint=s + "ForeArm")
            gem.is_arm = True
            pts.append(gem)
    return pts


def _coyote_ostrich_standards_back(gid: str, torso_ent: Dict[str, Any], pad_paint: Any, pole_paint: Any, plume_paint: Any) -> List[Part]:
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.16, h_pad=0.18)
    parts: List[Part] = [pad]
    for sx, nm in ((-0.055, "L"), (0.055, "R")):
        p0 = oc + np.array([sx, 0.014, -0.06], dtype=np.float64)
        p1 = oc + np.array([sx * 1.35, 0.032, 0.24], dtype=np.float64)
        pole = lib.capped_tube(f"{gid}_mast_{nm}", [p0, p1], 0.010, 0.008, pole_paint, n=10, rigid_joint="Spine2")
        pole.no_conform = True
        pl = horn(f"{gid}_plume_{nm}", [p1 - np.array([0.0, 0.0, 0.02]), p1 + np.array([sx * 0.3, 0.02, 0.14]), p1 + np.array([sx * 0.5, 0.04, 0.26])], 0.026, 0.008, plume_paint, n=10, rows=7, rigid_joint="Spine2")
        pl.no_conform = True
        parts.extend([pole, pl])
    return parts


# ===========================================================================================================
# 5 BESPOKE ARMS-MATCHED COYOTE WARRIOR TIERS (M+F)
# ===========================================================================================================

def _build_coyote_arms_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    p_ostrich = P("cyn_bone_white", 0.08, panels=[PN(0.0, 1.0, "cyn_ostrich_plume", "cyn_ostrich_black", "cyn_bone_white", 0.24)], fabric="plumage.feathers.raptor")
    p_turq = P("cyn_turq", 0.05, bands=[B("bottom", 0.0, 0.34, "cyn_turq_mosaic", "cyn_jasper", "cyn_turq", 0.14)], panels=[PN(0.08, 0.92, "cyn_turq_mosaic", "cyn_jasper", "cyn_turq", 0.20)], fabric="stone.ammolite.opalshell")
    p_bronze = P("cyn_bronze", 0.06, bands=[B("bottom", 0.0, 0.28, "cyn_frieze", "cyn_verdigris", "cyn_bronze", 0.14)], fabric="metal.bronze")

    # --- Tier 13: `cyn_shortbow_mesa_raider` (`msh_coyoteman_short_bow_arrows`) ---
    p_bow_hide = P("cyn_buckskin", 0.08, bands=[B("bottom", 0.0, 0.26, "cyn_runner_wv", "cyn_turq", "cyn_buckskin", 0.15)], fabric="leather.buckskin")
    p_bow_kilim = P("cyn_agave", 0.09, bands=[B("bottom", 0.0, 0.22, "cyn_runner_wv", "cyn_turq", "cyn_agave", 0.14)], panels=[PN(0.08, 0.92, "cyn_kilim", "cyn_cochineal", "cyn_agave", 0.22)], fabric="cloth.cotton.coarse")
    h1 = _coyote_brow_circlet(f"cyn_{s}_shortbow_fillet_ring", p_bow_hide, f0=0.65, f1=0.74)
    pl1 = _sagittal_ostrich_plume(f"cyn_{s}_shortbow_fillet", h1, p_ostrich, height=0.13)
    items.append(_compile_coy(f"cyn_{s}_shortbow_fillet", "Pronghorn & Turquoise Shortbow Raider Brow-Fillet", "head", [h1, pl1]))
    t1 = _compile_coy(f"cyn_{s}_shortbow_harness", "Tong-Hau Buckskin & Turquoise Archer Pelt-Harness", "torso",
                      _coyote_open_pelt_harness(f"cyn_{s}_shortbow_harness", p_bow_hide, p_bow_kilim, p_turq, p_bow_kilim), open_torso=True)
    items.append(t1)
    items.append(_compile_coy(f"cyn_{s}_shortbow_bracers", "Sinew-Bound Mesquite Bowyer Wrist-Guards", "gloves",
                              _coyote_vambraces(f"cyn_{s}_shortbow_bracers", p_bow_hide, boss_paint=p_turq, ease=0.013)))
    items.append(_compile_coy(f"cyn_{s}_shortbow_kilt", "Tail-Clear Turquoise-Runner Archer Split-Kilt", "legs",
                              _dine_tail_clear_kilt(f"cyn_{s}_shortbow_kilt", p_bow_hide, p_bow_kilim, p_turq, boss_paint=p_bronze)))
    items.append(_compile_coy(f"cyn_{s}_shortbow_wraps", "Open-Paw Pronghorn Digitigrade Hock-Wraps", "feet",
                              _digitigrade_hock_wraps(f"cyn_{s}_shortbow_wraps", p_bow_hide, p_turq)))
    items.append(_compile_coy(f"cyn_{s}_shortbow_quiver", "Fire-Hardened Mesquite Shortbow Quiver", "back",
                              lib.build_quiver_or_case_back(f"cyn_{s}_shortbow_quiver", t1, p_bow_hide,
                                                            P("cyn_bow_mesquite", 0.08, fabric="leather.cuir_bouilli"), p_turq, fletch_paint=p_ostrich)))

    # --- Tier 14: `cyn_buffalo_shield_lancer` (`msh_coyoteman_buffalo_hide_shield` + `msh_coyoteman_lance`) ---
    p_buf_main = P("cyn_buffalo_tan", 0.08, bands=[B("bottom", 0.0, 0.24, "cyn_frieze", "cyn_turq", "cyn_buffalo_dark", 0.14)], panels=[PN(0.10, 0.90, "cyn_frieze", "cyn_buffalo_dark", "cyn_buffalo_tan", 0.20)], fabric="armor.lamellar.rawhide")
    p_buf_trim = P("cyn_buffalo_warm", 0.07, bands=[B("bottom", 0.0, 0.26, "cyn_kilim", "cyn_turq", "cyn_buffalo_warm", 0.15)], fabric="hide.panels.sewn")
    h2 = _coyote_ear_notched_casque(f"cyn_{s}_buffalo_casque_bowl", p_buf_main)
    pl2 = _sagittal_ostrich_plume(f"cyn_{s}_buffalo_casque", h2, p_ostrich, height=0.15)
    items.append(_compile_coy(f"cyn_{s}_buffalo_casque", "Brine-Hardened Buffalo Rawhide Ear-Notched Casque", "head", [h2, pl2]))
    tr2, col2 = _coyote_sacral_tunic(f"cyn_{s}_buffalo_corselet", p_buf_main, p_buf_trim, ease=0.025)
    slv2 = lib.tapered_sleeves(f"cyn_{s}_buffalo_corselet", p_buf_trim, end="elbow", ease=0.015, ease_end=0.009)
    lib.pre_expand_trunk_for_sleeves(tr2, slv2)
    gor2 = lib.proud_collar_shawl(f"cyn_{s}_buffalo_gorget", 0.112, p_turq, [tr2])
    blt2 = lib.proud_waist_belt(f"cyn_{s}_buffalo_belt", core.WAIST - 0.018, core.WAIST + 0.024, p_bronze, [tr2], sacral_arch=0.024)
    t2 = _compile_coy(f"cyn_{s}_buffalo_corselet", "Buffalo-Hide Lamellar & Turquoise Lancer Corselet", "torso", [tr2, col2] + slv2 + [gor2, blt2])
    items.append(t2)
    items.append(_compile_coy(f"cyn_{s}_buffalo_vambraces", "Thick Buffalo-Rawhide & Bronze Lance Vambraces", "gloves",
                              _coyote_vambraces(f"cyn_{s}_buffalo_vambraces", p_buf_main, boss_paint=p_bronze)))
    items.append(_compile_coy(f"cyn_{s}_buffalo_kilt", "Tail-Clear Buffalo-Hide & Kilim Lancer Kilt", "legs",
                              _dine_tail_clear_kilt(f"cyn_{s}_buffalo_kilt", p_bronze, p_buf_trim, p_buf_main, boss_paint=p_turq)))
    items.append(_compile_coy(f"cyn_{s}_buffalo_greaves", "Hardened Buffalo-Hide Digitigrade Hock-Greaves", "feet",
                              _digitigrade_hock_wraps(f"cyn_{s}_buffalo_greaves", p_buf_main, p_bronze, f_bot=0.16, f_top=0.64, ease=0.011)))
    items.append(_compile_coy(f"cyn_{s}_buffalo_standards", "Twin Ostrich-Plume Prairie Lancer Standards", "back",
                              _coyote_ostrich_standards_back(f"cyn_{s}_buffalo_standards", t2, p_buf_trim, P("cyn_bow_mesquite", 0.07, fabric="straw.reed.plaited"), p_ostrich)))

    # --- Tier 15: `cyn_shrouded_shield_stalker` (`msh_coyoteman_shield_with_cover` + `msh_coyoteman_impactite_macana`) ---
    p_shr_ochre = P("cyn_shroud_ochre", 0.09, bands=[B("bottom", 0.0, 0.24, "cyn_runner_wv", "cyn_turq", "cyn_shroud_ochre", 0.15)], panels=[PN(0.10, 0.90, "cyn_kilim", "cyn_cochineal", "cyn_shroud_ochre", 0.22)], fabric="cloth.wool.fulled")
    p_shr_hide = P("cyn_shroud_umber", 0.08, bands=[B("bottom", 0.0, 0.28, "cyn_hum_carv", "cyn_bone_white", "cyn_shroud_umber", 0.14)], fabric="leather.buckskin")
    h3 = _coyote_brow_circlet(f"cyn_{s}_shroud_brow_ring", p_shr_hide, f0=0.64, f1=0.75)
    items.append(_compile_coy(f"cyn_{s}_shroud_brow", "Incised Bone & Canyon-Ochre Shield-Stalker Fillet", "head", [h3]))
    t3_parts = _coyote_open_pelt_harness(f"cyn_{s}_shroud_serape", p_shr_ochre, p_shr_hide, p_turq, p_shr_ochre)
    shawl3 = lib.proud_collar_shawl(f"cyn_{s}_shroud_mantle", 0.118, p_shr_ochre, t3_parts)
    t3 = _compile_coy(f"cyn_{s}_shroud_serape", "Si-Hau Shrouded-Shield Canyon Stalker Harness", "torso", t3_parts + [shawl3], open_torso=True)
    items.append(t3)
    items.append(_compile_coy(f"cyn_{s}_shroud_bracers", "Smoke-Tanned Umber & Jasper Stalker Bracers", "gloves",
                              _coyote_vambraces(f"cyn_{s}_shroud_bracers", p_shr_hide, boss_paint=P("cyn_jasper", 0.05, fabric="beads.glass"))))
    items.append(_compile_coy(f"cyn_{s}_shroud_kilt", "Tail-Clear Sunset-Ochre & Indigo Breech-Kilt", "legs",
                              _dine_tail_clear_kilt(f"cyn_{s}_shroud_kilt", p_shr_hide, p_shr_ochre, P("cyn_indigo", 0.08, bands=[B("bottom", 0.0, 0.26, "cyn_runner_wv", "cyn_turq", "cyn_indigo", 0.15)], fabric="cloth.weave.twill"))))
    items.append(_compile_coy(f"cyn_{s}_shroud_wraps", "Silent Canyon Buckskin Digitigrade Anklets", "feet",
                              _digitigrade_hock_wraps(f"cyn_{s}_shroud_wraps", p_shr_hide, p_shr_ochre)))
    items.append(_compile_coy(f"cyn_{s}_shroud_pack", "Shrouded Shield-Cover & Desert Canteen Pack", "back",
                              lib.build_quiver_or_case_back(f"cyn_{s}_shroud_pack", t3, p_shr_hide, p_shr_ochre, p_turq, fletch_paint=None, n_projectiles=0)))

    # --- Tier 16: `cyn_buckler_impactite_skirmisher` (`msh_coyoteman_small_round_shield` + `msh_coyoteman_impactite_macana`) ---
    p_imp_brig = P("cyn_impactite", 0.06, bands=[B("bottom", 0.0, 0.22, "cyn_turq_mosaic", "cyn_turq", "cyn_impactite", 0.14)], panels=[PN(0.08, 0.92, "cyn_jasper_brig", "cyn_jasper", "cyn_impactite", 0.20)], fabric="stone.obsidian.pancake_flaked")
    p_coch_kilt = P("cyn_cochineal", 0.08, panels=[PN(0.10, 0.90, "cyn_kilim", "cyn_turq", "cyn_cochineal", 0.22)], fabric="cloth.wool.fulled")
    h4 = _coyote_ear_notched_casque(f"cyn_{s}_buckler_helm_bowl", p_imp_brig)
    pl4 = _sagittal_ostrich_plume(f"cyn_{s}_buckler_helm", h4, p_ostrich, height=0.14)
    items.append(_compile_coy(f"cyn_{s}_buckler_helm", "Impactite-Glass & Red-Jasper Ear-Clear Casquetel", "head", [h4, pl4]))
    tr4, col4 = _coyote_sacral_tunic(f"cyn_{s}_buckler_brigandine", p_imp_brig, p_bronze, ease=0.024)
    slv4 = lib.tapered_sleeves(f"cyn_{s}_buckler_brigandine", p_coch_kilt, end="elbow", ease=0.014, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(tr4, slv4)
    sash4 = lib.proud_sash_baldric(f"cyn_{s}_buckler_sash", p_turq, [tr4])
    blt4 = lib.proud_waist_belt(f"cyn_{s}_buckler_belt", core.WAIST - 0.018, core.WAIST + 0.024, p_bronze, [tr4, sash4], sacral_arch=0.024)
    t4 = _compile_coy(f"cyn_{s}_buckler_brigandine", "Crater-Impactite & Jasper Buckler-Duelist Brigandine", "torso", [tr4, col4] + slv4 + [sash4, blt4])
    items.append(t4)
    items.append(_compile_coy(f"cyn_{s}_buckler_vambraces", "Outlands Bronze & Impactite Buckler Vambraces", "gloves",
                              _coyote_vambraces(f"cyn_{s}_buckler_vambraces", p_bronze, boss_paint=p_imp_brig)))
    items.append(_compile_coy(f"cyn_{s}_buckler_kilt", "Tail-Clear Cochineal & Impactite Duelist War-Kilt", "legs",
                              _dine_tail_clear_kilt(f"cyn_{s}_buckler_kilt", p_bronze, p_coch_kilt, p_imp_brig, boss_paint=p_turq)))
    items.append(_compile_coy(f"cyn_{s}_buckler_greaves", "Impactite-Studded Bronze Digitigrade Splints", "feet",
                              _digitigrade_hock_wraps(f"cyn_{s}_buckler_greaves", p_bronze, p_imp_brig, f_bot=0.16, f_top=0.62, ease=0.011)))
    items.append(_compile_coy(f"cyn_{s}_buckler_darts", "Mesquite Throwing-Dart & Macana Case", "back",
                              lib.build_quiver_or_case_back(f"cyn_{s}_buckler_darts", t4, p_coch_kilt, p_bronze, p_turq, fletch_paint=p_ostrich, n_projectiles=3)))

    # --- Tier 17: `cyn_heavy_shield_phalanx` (`msh_coyoteman_thick_round_shield` + `msh_coyoteman_lance`) ---
    p_phx_bronze = P("cyn_bronze", 0.06, bands=[B("bottom", 0.0, 0.24, "cyn_frieze", "cyn_verdigris", "cyn_bronze", 0.14)], panels=[PN(0.10, 0.90, "cyn_frieze", "cyn_verdigris", "cyn_bronze", 0.20)], fabric="armor.lamellar.bronze")
    p_phx_raw = P("cyn_bronze_dark", 0.07, bands=[B("bottom", 0.0, 0.26, "cyn_turq_mosaic", "cyn_turq", "cyn_bronze_dark", 0.15)], fabric="leather.cuir_bouilli")
    h5 = _coyote_ear_notched_casque(f"cyn_{s}_phalanx_helm_bowl", p_phx_bronze)
    pl5 = _sagittal_ostrich_plume(f"cyn_{s}_phalanx_helm", h5, p_ostrich, height=0.17)
    items.append(_compile_coy(f"cyn_{s}_phalanx_helm", "Cast Outlands Bronze & Verdigris Phalanx War-Helm", "head", [h5, pl5]))
    tr5, col5 = _coyote_sacral_tunic(f"cyn_{s}_phalanx_cuirass", p_phx_bronze, p_turq, ease=0.025)
    slv5 = lib.tapered_sleeves(f"cyn_{s}_phalanx_cuirass", p_phx_raw, end="elbow", ease=0.015, ease_end=0.009)
    lib.pre_expand_trunk_for_sleeves(tr5, slv5)
    gor5 = lib.proud_collar_shawl(f"cyn_{s}_phalanx_gorget", 0.118, p_turq, [tr5])
    blt5 = lib.proud_waist_belt(f"cyn_{s}_phalanx_belt", core.WAIST - 0.018, core.WAIST + 0.024, p_phx_raw, [tr5], sacral_arch=0.024)
    t5 = _compile_coy(f"cyn_{s}_phalanx_cuirass", "Heavy Outlands Bronze Lamellar & Turquoise Cuirass", "torso", [tr5, col5] + slv5 + [gor5, blt5])
    items.append(t5)
    items.append(_compile_coy(f"cyn_{s}_phalanx_vambraces", "Cast Bronze & Verdigris Heavy Shield Vambraces", "gloves",
                              _coyote_vambraces(f"cyn_{s}_phalanx_vambraces", p_phx_bronze, boss_paint=p_turq, ease=0.015)))
    items.append(_compile_coy(f"cyn_{s}_phalanx_kilt", "Tail-Clear Bronze-Lamellar & Turquoise Phalanx Kilt", "legs",
                              _dine_tail_clear_kilt(f"cyn_{s}_phalanx_kilt", p_phx_bronze, p_phx_raw, p_turq, boss_paint=p_phx_bronze)))
    items.append(_compile_coy(f"cyn_{s}_phalanx_greaves", "Fluted Outlands Bronze Digitigrade Hock-Greaves", "feet",
                              _digitigrade_hock_wraps(f"cyn_{s}_phalanx_greaves", p_phx_bronze, p_turq, f_bot=0.16, f_top=0.66, ease=0.012)))
    items.append(_compile_coy(f"cyn_{s}_phalanx_cape", "Tail-Clear Verdigris & Cochineal Phalanx Standards", "back",
                              _coyote_ostrich_standards_back(f"cyn_{s}_phalanx_cape", t5, p_phx_raw, p_phx_bronze, p_ostrich)))

    return items


NEW_TIERS = [
    ("cyn_shortbow_mesa_raider", 0.032),
    ("cyn_buffalo_shield_lancer", 0.030),
    ("cyn_shrouded_shield_stalker", 0.026),
    ("cyn_buckler_impactite_skirmisher", 0.024),
    ("cyn_heavy_shield_phalanx", 0.022),
]

NEW_LABELS = {
    "cyn_shortbow_mesa_raider": "Tong-Hau Shortbow & Pronghorn-Harness Raider",
    "cyn_buffalo_shield_lancer": "Outlands Buffalo-Hide Shield & Lance Skirmisher",
    "cyn_shrouded_shield_stalker": "Si-Hau Shrouded-Shield Canyon War-Stalker",
    "cyn_buckler_impactite_skirmisher": "Kam-Hau Small-Buckler & Impactite Macana Duelist",
    "cyn_heavy_shield_phalanx": "Lok-Hau Thick-Shield Outlands Bronze Phalangite",
}


def _new_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "cyn_shortbow_mesa_raider": {
            "head": f"cyn_{s}_shortbow_fillet",
            "torso": f"cyn_{s}_shortbow_harness",
            "gloves": f"cyn_{s}_shortbow_bracers",
            "legs": f"cyn_{s}_shortbow_kilt",
            "feet": f"cyn_{s}_shortbow_wraps",
            "back": f"cyn_{s}_shortbow_quiver",
            "hold": {"L": "msh_coyoteman_short_bow_arrows"},
        },
        "cyn_buffalo_shield_lancer": {
            "head": f"cyn_{s}_buffalo_casque",
            "torso": f"cyn_{s}_buffalo_corselet",
            "gloves": f"cyn_{s}_buffalo_vambraces",
            "legs": f"cyn_{s}_buffalo_kilt",
            "feet": f"cyn_{s}_buffalo_greaves",
            "back": f"cyn_{s}_buffalo_standards",
            "hold": {"R": "msh_coyoteman_lance", "L": "msh_coyoteman_buffalo_hide_shield"},
        },
        "cyn_shrouded_shield_stalker": {
            "head": f"cyn_{s}_shroud_brow",
            "torso": f"cyn_{s}_shroud_serape",
            "gloves": f"cyn_{s}_shroud_bracers",
            "legs": f"cyn_{s}_shroud_kilt",
            "feet": f"cyn_{s}_shroud_wraps",
            "back": f"cyn_{s}_shroud_pack",
            "hold": {"R": "msh_coyoteman_impactite_macana", "L": "msh_coyoteman_shield_with_cover"},
        },
        "cyn_buckler_impactite_skirmisher": {
            "head": f"cyn_{s}_buckler_helm",
            "torso": f"cyn_{s}_buckler_brigandine",
            "gloves": f"cyn_{s}_buckler_vambraces",
            "legs": f"cyn_{s}_buckler_kilt",
            "feet": f"cyn_{s}_buckler_greaves",
            "back": f"cyn_{s}_buckler_darts",
            "hold": {"R": "msh_coyoteman_impactite_macana", "L": "msh_coyoteman_small_round_shield"},
        },
        "cyn_heavy_shield_phalanx": {
            "head": f"cyn_{s}_phalanx_helm",
            "torso": f"cyn_{s}_phalanx_cuirass",
            "gloves": f"cyn_{s}_phalanx_vambraces",
            "legs": f"cyn_{s}_phalanx_kilt",
            "feet": f"cyn_{s}_phalanx_greaves",
            "back": f"cyn_{s}_phalanx_cape",
            "hold": {"R": "msh_coyoteman_lance", "L": "msh_coyoteman_thick_round_shield"},
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(COY_HEX, COY_PATTERNS, custom_fn=_coy_custom_motif):
        set_body("mpfb_male")
        male_items = _build_coyote_arms_for_sex("m")
        set_body("mpfb_female")
        female_items = _build_coyote_arms_for_sex("f")

    people_entry = lib.merge_people_with_new_tiers(
        culture_id=CULTURE_ID,
        new_tier_weights=NEW_TIERS,
        new_tier_labels=NEW_LABELS,
        new_male_outfits=_new_outfits("m"),
        new_female_outfits=_new_outfits("f"),
        new_share_total=0.14,
    )
    lib.verify_props_and_outfits(CULTURE_ID, people_entry, male_items, female_items, REQUIRED_PROPS)

    # Extra strict therian assertions
    for it in male_items + female_items:
        sl = it["slot"]
        if sl == "head":
            assert it.get("fits_beast") is True and it.get("covers_hair") is True and not it.get("covers_face"), f"Bad beast head flags: {it['id']}"
        elif sl == "legs":
            assert it.get("fits_beast") is True and it.get("loose") is True and not it.get("legged"), f"Bad beast legs flags: {it['id']}"
        elif sl == "feet":
            assert it.get("fits_beast") is True and it.get("digitigrade") is True and int(it.get("hides", 0)) <= 40, f"Bad beast feet flags: {it['id']} hides={it.get('hides')}"

    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="coyote_men",
    )


if __name__ == "__main__":
    main()
