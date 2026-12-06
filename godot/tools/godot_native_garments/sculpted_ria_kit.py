"""Reusable Sculpted 3D Garment & Helmet Primitives for Lower Ria & Upper Ria (`sculpted_ria_kit.py`).

Implements the canonical Southeast Asian x African fusion with dynasty-specific
Near Eastern (Lower Ria) vs. Egyptian/Minoan (Upper Ria) flourishes:
  - `wide_brimmed_pinnacle_helm(prefix, rank, dynasty, ..., masked=False)`:
      Rank 1..4 wide-brimmed lacquered war-helmets with escalating pinnacled spires,
      fluted domes, kranok flame coronets, optional gilded war-masks, dynasty nape-drapes
      (Near Eastern under-turban vs. Egyptian striped nemes), and Rank 4 apex 3D crests:
        * `dynasty="lower"` -> 3D Sculpted 5-Headed Naga / Uktena River-Serpent Crest
        * `dynasty="upper"` -> 3D Sculpted Arching Swan (Hamsa/Hongsa) Winged Crest
  - `saloy_winged_mantle(...)`: Upturned scalloped SE Asian lacquered shoulder mantle
  - `chong_kraben_sash_apron(...)`: Knotted waist sash + live-cloth brocade front apron
  - `kente_single_shoulder_drape(...)`: Asymmetric African royal kente drape + sun-disc pectoral
  - `benin_coral_cuirass_addons(...)`: Tall red coral-bead choker + upward ivory-tooth gorget + bronze waist bells
  - `egyptian_usekh_collar(...)`: Radial 3-band beaded Egyptian lotus collar (Upper Ria)
  - `minoan_flounced_skirt(...)`: 4-tiered Minoan flounced court skirt with live cloth sim (Upper Ria)
  - `owa_sculptural_cowl(...)`: High structured African Owa standing cowl & sun-disc shoulder yoke
"""
from __future__ import annotations

import math
from typing import Any, List, Optional

import numpy as np

import arms_wardrobe_lib as lib
from garments import core
from garments.core import Part, J, L, R, spine_at, head_frame
from garments.types.accoutrements import rosette


def _tube(name: str, pts: List[np.ndarray], r0: float, r1: float, paint: Any, n: int = 8, rigid_joint: Optional[str] = None) -> Part:
    p = lib.capped_tube(name, pts, r0, r1, paint, n=n, rigid_joint=rigid_joint)
    p.no_conform = True
    return p


def _naga_serpent_crest(
    prefix: str,
    crown_c: np.ndarray,
    up: np.ndarray,
    fwd: np.ndarray,
    left: np.ndarray,
    p_gold: Any,
    p_accent: Any,
) -> List[Part]:
    """3D Sculpted 5-Headed Naga / Uktena River-Serpent Apex Crest (Lower Ria Rank 4)."""
    parts: List[Part] = []
    # Coiling central gilded Naga body spiraling up around the spire
    coil_pts = []
    for k in range(22):
        u = k / 21.0
        ang = u * 3.1 * math.pi
        rad = 0.056 * (1.0 - 0.55 * u)
        pt = crown_c + up * (0.015 + 0.145 * u) + left * (math.cos(ang) * rad) + fwd * (math.sin(ang) * rad)
        coil_pts.append(pt)
    parts.append(_tube(f"{prefix}_naga_coil", coil_pts, 0.015, 0.008, p_gold, n=10, rigid_joint="Head"))

    # 5 fanned hooded Uktena/Naga serpent necks rising in a dramatic heraldic crown
    fan_angles = [-0.88, -0.44, 0.0, 0.44, 0.88]
    heights = [0.125, 0.165, 0.215, 0.165, 0.125]
    for idx, (ang, ht) in enumerate(zip(fan_angles, heights)):
        lat_d = math.sin(ang)
        fwd_d = math.cos(ang) * 0.55 + 0.45
        s_pts = [
            crown_c + up * 0.035 + left * (lat_d * 0.025) + fwd * 0.020,
            crown_c + up * (ht * 0.45) + left * (lat_d * 0.068) + fwd * (fwd_d * 0.038),
            crown_c + up * (ht * 0.82) + left * (lat_d * 0.055) + fwd * (fwd_d * 0.062),
            crown_c + up * (ht * 0.96) + left * (lat_d * 0.048) + fwd * (fwd_d * 0.085),
            crown_c + up * (ht * 0.88) + left * (lat_d * 0.046) + fwd * (fwd_d * 0.105),
        ]
        parts.append(_tube(f"{prefix}_naga_neck_{idx}", s_pts, 0.013, 0.007, p_gold, n=8, rigid_joint="Head"))
        # Flared cobra hood behind each serpent head
        hood_c = s_pts[3] - fwd * 0.012
        parts.append(rosette(f"{prefix}_naga_hood_{idx}", hood_c, fwd, left, 0.024 if idx == 2 else 0.018, p_accent, n=10, thick=0.009, rigid_joint="Head"))
        # Flame-horn tip rising from each Naga head
        horn_pts = [s_pts[3], s_pts[3] + up * 0.038 - fwd * 0.008, s_pts[3] + up * 0.064 + fwd * 0.004]
        parts.append(_tube(f"{prefix}_naga_flame_{idx}", horn_pts, 0.006, 0.0018, p_gold, n=6, rigid_joint="Head"))
    return parts


def _hongsa_swan_crest(
    prefix: str,
    crown_c: np.ndarray,
    up: np.ndarray,
    fwd: np.ndarray,
    left: np.ndarray,
    p_gold: Any,
    p_silver: Any,
) -> List[Part]:
    """3D Sculpted Arching Swan (Hamsa / Hongsa) Winged Apex Crest (Upper Ria Rank 4)."""
    parts: List[Part] = []
    # Graceful S-curved Swan neck rising from the front of the crown & arching forward
    neck_pts = [
        crown_c + up * 0.015 + fwd * 0.045,
        crown_c + up * 0.068 + fwd * 0.072,
        crown_c + up * 0.135 + fwd * 0.056,
        crown_c + up * 0.185 + fwd * 0.078,
        crown_c + up * 0.195 + fwd * 0.108,
        crown_c + up * 0.175 + fwd * 0.128,
    ]
    parts.append(_tube(f"{prefix}_swan_neck", neck_pts, 0.016, 0.009, p_silver, n=10, rigid_joint="Head"))
    # Gilded swan beak & forehead crest plume
    beak_pts = [neck_pts[-1], neck_pts[-1] + fwd * 0.032 - up * 0.014]
    parts.append(_tube(f"{prefix}_swan_beak", beak_pts, 0.0065, 0.0018, p_gold, n=6, rigid_joint="Head"))
    crest_pts = [neck_pts[4], neck_pts[4] + up * 0.042 - fwd * 0.022, neck_pts[4] + up * 0.056 - fwd * 0.048]
    parts.append(_tube(f"{prefix}_swan_plume", crest_pts, 0.0055, 0.0015, p_gold, n=6, rigid_joint="Head"))

    # Paired swept-back multi-feather layered Swan wings framing the central prang spire
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        # Primary leading-edge wing arch
        arch_pts = [
            crown_c + up * 0.030 + left * (sgn * 0.052) + fwd * 0.035,
            crown_c + up * 0.088 + left * (sgn * 0.095) + fwd * 0.005,
            crown_c + up * 0.165 + left * (sgn * 0.128) - fwd * 0.038,
            crown_c + up * 0.228 + left * (sgn * 0.112) - fwd * 0.078,
        ]
        parts.append(_tube(f"{prefix}_swan_wing_arch_{tag}", arch_pts, 0.014, 0.006, p_gold, n=8, rigid_joint="Head"))
        # 5 swept layered silver-and-gold primary flight feathers per wing
        for fi in range(5):
            u = fi / 4.0
            base_pt = crown_c + up * (0.042 + 0.095 * u) + left * (sgn * (0.068 + 0.038 * u)) + fwd * (0.018 - 0.032 * u)
            tip_pt = base_pt + up * (0.072 + 0.045 * u) + left * (sgn * (0.042 - 0.010 * u)) - fwd * (0.068 + 0.025 * u)
            mid_pt = 0.5 * (base_pt + tip_pt) + left * (sgn * 0.012) + up * 0.014
            fp = p_silver if fi % 2 == 0 else p_gold
            parts.append(_tube(f"{prefix}_swan_feather_{tag}_{fi}", [base_pt, mid_pt, tip_pt], 0.011, 0.0025, fp, n=6, rigid_joint="Head"))
    return parts


def wide_brimmed_pinnacle_helm(
    prefix: str,
    rank: int,
    dynasty: str,
    p_lacquer: Any,
    p_gold: Any,
    p_accent: Any,
    p_drape: Any,
    masked: bool = False,
) -> List[Part]:
    """Rank-escalating SE Asian wide-brimmed pinnacled war-helmet (Rank 1..4).

    rank=1: Levy wide-brimmed lacquered sun-helm + short ferrule finial
    rank=2: Regular/Arquebusier ribbed brimmed Mala helm + lotus collar + medium spire + nape-drape
    rank=3: Officer/Guard fluted dome + 8-leaf kranok flame coronet + tall stupa spire (+ optional gold war-mask)
    rank=4: Supreme Official imperial helm + 3D Sculpted Naga (lower) or Swan/Hamsa (upper) apex crest
    """
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    parts: List[Part] = []

    brim_flare = {1: 0.215, 2: 0.235, 3: 0.252, 4: 0.268}.get(rank, 0.235)
    dome_h = {1: 0.42, 2: 0.48, 3: 0.56, 4: 0.62}.get(rank, 0.48) * h_sp
    spire_h = {1: 0.055, 2: 0.115, 3: 0.185, 4: 0.245}.get(rank, 0.115)
    z_brim = 0.72 * h_sp

    # 1. Wide flared lacquered brim (slightly curved downward sun-shield)
    n_r, n_c = 7, 40
    Q_brim = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        u = ri / float(n_r - 1)
        r_lat = 0.106 + (brim_flare - 0.106) * u
        r_fb = 0.114 + (brim_flare * 1.04 - 0.114) * u
        # Gentle bell-droop at brim edge
        z_off = z_brim - 0.028 * (u ** 1.4)
        for ci in range(n_c):
            phi = 2.0 * math.pi * (ci / float(n_c))
            Q_brim[ri, ci] = a_mid + up * z_off + left * (math.cos(phi) * r_lat) + fwd * (math.sin(phi) * r_fb - 0.008)
    pt_brim = Part(f"{prefix}_brim", Q_brim, True, ["body"] * n_r, p_lacquer, rigid_joint="Head", role="band")
    pt_brim.no_conform = True
    parts.append(pt_brim)

    # Gold/metal outer brim rim ring
    rim_pts = [Q_brim[-1, ci] for ci in range(n_c)] + [Q_brim[-1, 0]]
    parts.append(_tube(f"{prefix}_brim_rim", rim_pts, 0.0065 if rank >= 2 else 0.0045, 0.0065 if rank >= 2 else 0.0045, p_gold, n=6, rigid_joint="Head"))

    # 2. Ribbed / fluted lacquered crown dome
    n_dr, n_dc = 12, 36
    Q_dome = np.zeros((n_dr, n_dc, 3), dtype=np.float64)
    for ri in range(n_dr):
        t = ri / float(n_dr - 1)
        ang_el = t * 0.50 * math.pi
        r_lat = 0.110 * math.cos(ang_el * 0.94)
        r_fb = 0.118 * math.cos(ang_el * 0.94)
        z_off = z_brim + dome_h * math.sin(ang_el)
        flute_amp = 0.0045 if rank >= 3 else 0.0022
        for ci in range(n_dc):
            phi = 2.0 * math.pi * (ci / float(n_dc))
            flute = 1.0 + flute_amp * math.sin(12.0 * phi) * math.sin(math.pi * t)
            Q_dome[ri, ci] = a_mid + up * z_off + left * (math.cos(phi) * r_lat * flute) + fwd * (math.sin(phi) * r_fb * flute - 0.008)
    pt_dome = Part(f"{prefix}_dome", Q_dome, True, ["body"] * n_dr, p_lacquer, rigid_joint="Head", role="band")
    pt_dome.no_conform = True
    parts.append(pt_dome)

    crown_top = a_mid + up * (z_brim + dome_h) - fwd * 0.008

    # 3. Embossed lotus-petal / kranok flame coronet around the dome base (Rank 2..4)
    if rank >= 2:
        n_petals = 8 if rank == 2 else 10
        p_ht = {2: 0.042, 3: 0.068, 4: 0.084}.get(rank, 0.055)
        for pi in range(n_petals):
            phi = 2.0 * math.pi * (pi / float(n_petals)) + 0.5 * math.pi
            d_rad = left * math.cos(phi) + fwd * math.sin(phi)
            p_base = a_mid + up * (z_brim + 0.008) + d_rad * 0.114 - fwd * 0.008
            p_mid = p_base + up * (p_ht * 0.55) + d_rad * 0.012
            p_tip = p_base + up * p_ht + d_rad * 0.004
            parts.append(_tube(f"{prefix}_kranok_{pi}", [p_base, p_mid, p_tip], 0.014 if rank >= 3 else 0.010, 0.0025, p_gold, n=6, rigid_joint="Head"))

    # 4. Ringed stepped stupa / prang pinnacle spire
    spire_pts = []
    n_sp = 10
    for k in range(n_sp):
        u = k / float(n_sp - 1)
        spire_pts.append(crown_top + up * (spire_h * u))
    parts.append(_tube(f"{prefix}_spire", spire_pts, 0.024 if rank >= 3 else 0.016, 0.0025, p_gold, n=10, rigid_joint="Head"))
    # Stepped golden rings along spire
    n_rings = {1: 1, 2: 2, 3: 3, 4: 4}.get(rank, 2)
    for ri in range(n_rings):
        u = 0.14 + 0.20 * ri
        rc = crown_top + up * (spire_h * u)
        rad_r = (0.026 if rank >= 3 else 0.019) * (1.0 - 0.45 * u)
        parts.append(rosette(f"{prefix}_spire_ring_{ri}", rc, up, left, rad_r, p_accent if ri % 2 == 1 else p_gold, n=12, thick=0.008, rigid_joint="Head"))

    # 5. Dynasty-specific under-brim nape/cheek drape
    if dynasty == "lower":
        # Near Eastern pleated silk under-turban & cheek-drape tucked beneath the wide brim
        n_tr, n_tc = 6, 26
        Q_tr = np.zeros((n_tr, n_tc, 3), dtype=np.float64)
        for ri in range(n_tr):
            u = ri / float(n_tr - 1)
            z_off = (0.72 - 0.52 * u) * h_sp
            for ci in range(n_tc):
                # Sweep around back and cheeks (-0.25*pi .. 1.25*pi where 0=left, pi/2=fwd, -pi/2=back)
                phi = -1.15 * math.pi + 1.30 * math.pi * (ci / float(n_tc - 1))
                r_lat = 0.106 + 0.014 * u
                r_fb = 0.112 + 0.014 * u
                Q_tr[ri, ci] = a_mid + up * z_off + left * (math.cos(phi) * r_lat) + fwd * (math.sin(phi) * r_fb - 0.008)
        pt_tr = Part(f"{prefix}_ne_nape", Q_tr, False, ["body"] * n_tr, p_drape, rigid_joint="Head")
        pt_tr.no_conform = True
        parts.append(pt_tr)
    else:
        # Upper Ria: Egyptian striped nemes nape-cloth flaring down behind the ears & shoulders
        n_nr, n_nc = 8, 28
        Q_nm = np.zeros((n_nr, n_nc, 3), dtype=np.float64)
        for ri in range(n_nr):
            u = ri / float(n_nr - 1)
            z_off = (0.70 - 0.78 * u) * h_sp
            flare_w = 1.0 + 0.38 * math.sin(math.pi * min(1.0, u * 1.15))
            for ci in range(n_nc):
                phi = -1.18 * math.pi + 1.36 * math.pi * (ci / float(n_nc - 1))
                r_lat = 0.108 * flare_w
                r_fb = 0.114 * (1.0 + 0.15 * u)
                Q_nm[ri, ci] = a_mid + up * z_off + left * (math.cos(phi) * r_lat) + fwd * (math.sin(phi) * r_fb - 0.012)
        pt_nm = Part(f"{prefix}_nemes_drape", Q_nm, False, ["body"] * n_nr, p_drape, rigid_joint="Head")
        pt_nm.no_conform = True
        parts.append(pt_nm)

    # 6. Optional 3D Sculpted Gilded War-Mask (Rank 3 Royal Guards — ref #5!)
    if masked:
        n_mr, n_mc = 8, 16
        Q_mk = np.zeros((n_mr, n_mc, 3), dtype=np.float64)
        for ri in range(n_mr):
            u = ri / float(n_mr - 1)  # 0=brow, 1=chin point
            z_off = (0.70 - 0.64 * u) * h_sp
            taper = 1.0 - 0.42 * (u ** 1.3)
            for ci in range(n_mc):
                v = (ci / float(n_mc - 1)) * 2.0 - 1.0  # -1..+1 left-right
                phi = 0.5 * math.pi + v * 0.46 * math.pi
                ridge = 0.014 * (1.0 - abs(v))
                Q_mk[ri, ci] = (
                    a_mid
                    + up * z_off
                    + left * (math.cos(phi) * 0.096 * taper)
                    + fwd * (math.sin(phi) * (0.104 + ridge) + 0.008)
                )
        pt_mk = Part(f"{prefix}_war_mask", Q_mk, False, ["body"] * n_mr, p_gold, rigid_joint="Head")
        pt_mk.no_conform = True
        parts.append(pt_mk)

    # 7. Rank 4 Supreme Official 3D Sculpted Apex Crest (Naga vs. Swan)
    if rank >= 4:
        if dynasty == "lower":
            parts.extend(_naga_serpent_crest(prefix, crown_top, up, fwd, left, p_gold, p_accent))
        else:
            parts.extend(_hongsa_swan_crest(prefix, crown_top, up, fwd, left, p_gold, p_accent))

    return parts


def saloy_winged_mantle(
    prefix: str,
    p_lacquer: Any,
    p_gold: Any,
    tiers: int = 2,
) -> List[Part]:
    """Scalloped upturned SE Asian Saloy / Inthathanu lacquered shoulder mantle."""
    parts: List[Part] = []
    c_sh = spine_at(core.SHOULDER)
    sh_l = J("LeftArm")
    sh_r = J("RightArm")
    sh_w = max(0.18, float(abs(sh_l[0] - sh_r[0])) * 0.5)

    for ti in range(tiers):
        z_in = core.TOP - 0.015 - 0.026 * ti
        z_out = core.SHOULDER + 0.022 - 0.032 * ti
        flare_lat = sh_w + 0.115 + 0.025 * ti
        flare_fb = 0.145 + 0.018 * ti
        n_r, n_c = 6, 40
        Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
        for ri in range(n_r):
            u = ri / float(n_r - 1)
            r_x = 0.088 + (flare_lat - 0.088) * u
            r_y = 0.082 + (flare_fb - 0.082) * u
            for ci in range(n_c):
                phi = 2.0 * math.pi * (ci / float(n_c))
                # Upturned shoulder wings at left/right (cos(phi) ~ +-1) + pointed front/back V
                wing_up = 0.042 * (abs(math.cos(phi)) ** 2.2) * (u ** 1.3)
                front_drop = -0.055 * (abs(math.sin(phi)) ** 2.0) * u
                scallop = 1.0 + 0.045 * abs(math.sin(6.0 * phi)) * u
                z = z_in + (z_out - z_in) * u + wing_up + front_drop
                Q[ri, ci] = np.array([
                    float(c_sh[0]) + math.cos(phi) * r_x * scallop,
                    float(c_sh[1]) + math.sin(phi) * r_y * scallop,
                    z,
                ], dtype=np.float64)
        pt = Part(f"{prefix}_saloy_{ti}", Q, True, ["body"] * n_r, p_lacquer if ti == 0 else p_gold, role="band")
        pt.no_conform = True
        parts.append(pt)
        # Beveled gold rim around outer edge
        rim = [Q[-1, ci] for ci in range(n_c)] + [Q[-1, 0]]
        parts.append(_tube(f"{prefix}_saloy_rim_{ti}", rim, 0.0055, 0.0055, p_gold, n=6))
    return parts


def chong_kraben_sash_apron(
    prefix: str,
    p_sash: Any,
    p_gold: Any,
    z_waist: Optional[float] = None,
    z_hem: Optional[float] = None,
) -> List[Part]:
    """Wide knotted SE Asian waist sash + live-cloth hanging central brocade apron."""
    parts: List[Part] = []
    zw = core.WAIST if z_waist is None else z_waist
    zh = core.KNEE - 0.03 if z_hem is None else z_hem
    c_w = spine_at(zw)
    cx, cy = float(c_w[0]), float(c_w[1])

    # Thick knotted waist sash belt
    n_r, n_c = 5, 34
    Q_sash = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        u = ri / float(n_r - 1)
        z = zw + 0.042 - 0.088 * u
        rx = 0.162 + 0.010 * math.sin(math.pi * u)
        ry = 0.132 + 0.010 * math.sin(math.pi * u)
        for ci in range(n_c):
            phi = 2.0 * math.pi * (ci / float(n_c))
            Q_sash[ri, ci] = np.array([cx + math.cos(phi) * rx, cy + math.sin(phi) * ry, z], dtype=np.float64)
    pt_sash = Part(f"{prefix}_waist_sash", Q_sash, True, ["body"] * n_r, p_sash, role="band")
    parts.append(pt_sash)

    # Central sash knot rosette at -Y front
    knot_c = np.array([cx, cy - 0.145, zw], dtype=np.float64)
    parts.append(rosette(f"{prefix}_sash_knot", knot_c, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.038, p_gold, n=12, thick=0.022))

    # Hanging central brocade apron panel with stiff, arm-clear live cloth sim
    n_ar, n_ac = 10, 10
    Q_ap = np.zeros((n_ar, n_ac, 3), dtype=np.float64)
    for ri in range(n_ar):
        u = ri / float(n_ar - 1)
        z = zw - 0.02 + (zh - (zw - 0.02)) * u
        half_w = 0.052 + 0.016 * u
        y_fwd = cy - (0.126 + 0.018 * u)
        for ci in range(n_ac):
            v = (ci / float(n_ac - 1)) * 2.0 - 1.0
            Q_ap[ri, ci] = np.array([cx + v * half_w, y_fwd + 0.010 * (v * v), z], dtype=np.float64)
    pt_ap = Part(f"{prefix}_front_apron", Q_ap, False, ["body"] * n_ar, p_sash)
    pt_ap.no_conform = True
    pt_ap.cloth = {"start": 2, "stiff": 0.42, "layer": 0}
    parts.append(pt_ap)
    return parts


def benin_coral_cuirass_addons(
    prefix: str,
    p_coral: Any,
    p_ivory: Any,
    p_bronze: Any,
) -> List[Part]:
    """Benin/Edo-inspired tall red coral-bead neck choker + upward ivory-tooth gorget + waist bells."""
    parts: List[Part] = []
    c_nk = spine_at(core.TOP)
    cx, cy, cz = float(c_nk[0]), float(c_nk[1]), float(c_nk[2])

    # 5 stacked red coral-bead neck rings
    for ri in range(5):
        z = cz - 0.030 + 0.015 * ri
        rad = 0.088 - 0.004 * ri
        pts = [np.array([cx + math.cos(2 * math.pi * k / 20) * rad, cy + math.sin(2 * math.pi * k / 20) * rad, z]) for k in range(21)]
        parts.append(_tube(f"{prefix}_coral_ring_{ri}", pts, 0.009, 0.009, p_coral, n=8))

    # 7 upward-curving ivory/leopard-tooth fangs around front collar (refs #11 & #12!)
    for fi in range(7):
        ang = -0.5 * math.pi + (fi - 3) * 0.28
        bx = cx + math.cos(ang) * 0.098
        by = cy + math.sin(ang) * 0.098
        bz = cz - 0.038
        t_pts = [
            np.array([bx, by, bz]),
            np.array([bx + math.cos(ang) * 0.018, by + math.sin(ang) * 0.018, bz + 0.028]),
            np.array([bx + math.cos(ang) * 0.024, by + math.sin(ang) * 0.024, bz + 0.062]),
        ]
        parts.append(_tube(f"{prefix}_ivory_tooth_{fi}", t_pts, 0.0095, 0.0022, p_ivory, n=7))

    # Waist belt of 8 cast bronze Benin bells
    c_w = spine_at(core.WAIST)
    wx, wy, wz = float(c_w[0]), float(c_w[1]), float(c_w[2])
    for bi in range(8):
        phi = -0.5 * math.pi + (bi - 3.5) * 0.34
        bc = np.array([wx + math.cos(phi) * 0.168, wy + math.sin(phi) * 0.142, wz - 0.032])
        parts.append(_tube(f"{prefix}_bell_{bi}", [bc + np.array([0, 0, 0.024]), bc - np.array([0, 0, 0.026])], 0.009, 0.018, p_bronze, n=8))
    return parts


def egyptian_usekh_collar(
    prefix: str,
    p_gold: Any,
    p_lapis: Any,
    p_carnelian: Any,
) -> List[Part]:
    """Broad 3-band radial beaded Egyptian usekh lotus collar (Upper Ria flourish)."""
    parts: List[Part] = []
    c_nk = spine_at(core.TOP)
    cx, cy, cz = float(c_nk[0]), float(c_nk[1]), float(c_nk[2])
    bands = [
        (0.088, 0.125, cz - 0.018, cz - 0.048, p_gold),
        (0.122, 0.158, cz - 0.045, cz - 0.078, p_lapis),
        (0.154, 0.188, cz - 0.075, cz - 0.106, p_carnelian),
    ]
    for idx, (r0, r1, z0, z1, paint) in enumerate(bands):
        n_r, n_c = 4, 34
        Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
        for ri in range(n_r):
            u = ri / float(n_r - 1)
            r = r0 + (r1 - r0) * u
            z = z0 + (z1 - z0) * u
            for ci in range(n_c):
                phi = 2.0 * math.pi * (ci / float(n_c))
                # Deeper dip at front chest (-Y)
                dip = -0.032 * max(0.0, -math.sin(phi)) * (idx + 1) * 0.35
                Q[ri, ci] = np.array([cx + math.cos(phi) * r, cy + math.sin(phi) * (r * 0.90), z + dip], dtype=np.float64)
        pt = Part(f"{prefix}_usekh_{idx}", Q, True, ["body"] * n_r, paint, role="band")
        pt.no_conform = True
        parts.append(pt)
    return parts


def kente_single_shoulder_drape(
    prefix: str,
    p_kente: Any,
    p_gold: Any,
    p_gem: Any,
) -> List[Part]:
    """Asymmetric African royal Kente single-shoulder ceremonial drape + sun-disc pectoral (ref #15)."""
    parts: List[Part] = []
    c_sh = spine_at(core.SHOULDER)
    c_w = spine_at(core.WAIST)
    cx, cy = float(c_w[0]), float(c_w[1])

    # Diagonal draped kente sash sweeping over left shoulder down to right hip
    n_r, n_c = 12, 24
    Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        u = ri / float(n_r - 1)
        z = (core.SHOULDER + 0.035) * (1.0 - u) + ((core.CROTCH + 0.06) - 0.04) * u
        rx = 0.165 + 0.025 * u
        ry = 0.135 + 0.022 * u
        for ci in range(n_c):
            phi = 2.0 * math.pi * (ci / float(n_c))
            # Diagonal neckline cut: high over left (+X), dipping below right (-X) chest
            z_cut = z - 0.145 * max(0.0, -math.cos(phi)) * (1.0 - u)
            pleat = 1.0 + 0.025 * math.sin(9.0 * phi + 3.0 * u)
            Q[ri, ci] = np.array([cx + math.cos(phi) * rx * pleat, cy + math.sin(phi) * ry * pleat, z_cut], dtype=np.float64)
    pt = Part(f"{prefix}_kente_drape", Q, True, ["body"] * n_r, p_kente, role="band")
    parts.append(pt)

    # Graduated gold-bead necklace + hammered sun-disc pectoral (ref #15!)
    nk_c = spine_at(core.TOP)
    loop_pts = []
    for k in range(21):
        t = k / 20.0
        phi = -math.pi + 2.0 * math.pi * t
        drop = -0.145 * max(0.0, -math.sin(phi))
        loop_pts.append(np.array([
            float(nk_c[0]) + math.cos(phi) * 0.095,
            float(nk_c[1]) + math.sin(phi) * 0.112 - 0.015,
            float(nk_c[2]) - 0.02 + drop,
        ]))
    parts.append(_tube(f"{prefix}_gold_bead_chain", loop_pts, 0.012, 0.012, p_gold, n=8))
    disc_c = np.array([float(c_sh[0]), float(c_sh[1]) - 0.148, core.SHOULDER - 0.125], dtype=np.float64)
    parts.append(rosette(f"{prefix}_sun_pectoral", disc_c, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.052, p_gold, n=16, thick=0.014))
    parts.append(rosette(f"{prefix}_sun_gem", disc_c + np.array([0.0, -0.008, 0.0]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_gem, n=10, thick=0.008))
    return parts


def minoan_flounced_skirt(
    prefix: str,
    z_top: float,
    z_bot: float,
    p_main: Any,
    p_trim: Any,
    p_accent: Any,
) -> List[Part]:
    """4-tiered horizontal flounced Minoan court skirt with live cloth sim (Upper Ria flourish)."""
    parts: List[Part] = []
    c_w = spine_at(min(max(z_top, core.CROTCH), core.TOP))
    cx, cy = float(c_w[0]), float(c_w[1])
    n_tiers = 4
    span = z_top - z_bot
    for ti in range(n_tiers):
        u0 = ti / float(n_tiers)
        u1 = (ti + 1.05) / float(n_tiers)
        zt = z_top - span * u0
        zb = max(z_bot, z_top - span * u1)
        r_top = 0.168 + 0.075 * u0
        r_bot = 0.205 + 0.115 * min(1.0, u1)
        n_r, n_c = 6, 38
        Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
        for ri in range(n_r):
            v = ri / float(n_r - 1)
            z = zt + (zb - zt) * v
            r = r_top + (r_bot - r_top) * v
            for ci in range(n_c):
                phi = 2.0 * math.pi * (ci / float(n_c))
                ruffle = 1.0 + 0.038 * math.sin(14.0 * phi) * v
                Q[ri, ci] = np.array([cx + math.cos(phi) * r * ruffle, cy + math.sin(phi) * (r * 0.94) * ruffle, z], dtype=np.float64)
        paint = p_main if ti % 2 == 0 else p_accent
        pt = Part(f"{prefix}_flounce_{ti}", Q, True, ["body"] * n_r, paint, role="band")
        pt.cloth = {"start": 1, "stiff": 0.20, "layer": 1 + ti}
        parts.append(pt)
    # Wasp-waisted gilded Minoan belt at top
    belt_pts = [np.array([cx + math.cos(2 * math.pi * k / 28) * 0.166, cy + math.sin(2 * math.pi * k / 28) * 0.142, z_top]) for k in range(29)]
    parts.append(_tube(f"{prefix}_minoan_belt", belt_pts, 0.018, 0.018, p_trim, n=8))
    return parts


def owa_sculptural_cowl(
    prefix: str,
    p_main: Any,
    p_lining: Any,
    p_gold: Any,
) -> List[Part]:
    """Tall structured African Owa standing cowl & concentric gold pectoral disc (ref #13)."""
    parts: List[Part] = []
    c_nk = spine_at(core.TOP)
    cx, cy, cz = float(c_nk[0]), float(c_nk[1]), float(c_nk[2])
    n_r, n_c = 7, 32
    Q = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        u = ri / float(n_r - 1)
        z = cz - 0.055 + 0.145 * u
        rx = 0.142 + 0.022 * u
        ry = 0.128 + 0.024 * u
        for ci in range(n_c):
            phi = 2.0 * math.pi * (ci / float(n_c))
            # Slightly dipped at front chin (-Y), taller architectural frame behind head (+Y)
            arch = 0.032 * max(0.0, math.sin(phi)) * u
            Q[ri, ci] = np.array([cx + math.cos(phi) * rx, cy + math.sin(phi) * ry, z + arch], dtype=np.float64)
    pt = Part(f"{prefix}_owa_cowl", Q, True, ["body"] * n_r, p_main, role="band")
    pt.no_conform = True
    parts.append(pt)
    rim = [Q[-1, ci] for ci in range(n_c)] + [Q[-1, 0]]
    parts.append(_tube(f"{prefix}_owa_cowl_trim", rim, 0.008, 0.008, p_lining, n=8))
    disc_c = np.array([cx, cy - 0.148, core.SHOULDER - 0.115], dtype=np.float64)
    parts.append(rosette(f"{prefix}_owa_disc", disc_c, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.044, p_gold, n=14, thick=0.012))
    return parts
