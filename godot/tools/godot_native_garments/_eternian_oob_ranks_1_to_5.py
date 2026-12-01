"""Eternian Order of Battle & State Officials — Ranks 1 to 5 Wardrobe Sculptors (`_eternian_oob_ranks_1_to_5.py`).

Implements graded Sumptuary Gold Progression (0% red anywhere!):
  - Rank 1 (~10% Brass Trim — `aux_arquebus_lancer`, Ref #10 `.avif`):
      Fur-crowned goggle-respirator helm, slate-grey & rawhide-tan studded `kozane` lamellar armor,
      5-pouch cartridge bandolier, splinted kote/greaves, drab bloused breeches.
  - Rank 2 (~20% Imperial Yellow — upgrades `clock_auditor`, Ref #7 `109cb6c9`):
      Tall black-and-yellow striped `guan` cap, deep slate-indigo trigram-lapel robe, smoking 3-pillar
      bronze dorsal incense-censer box (`back`), split trigram overskirt & gaiters.
  - Rank 3 (~35% Imperial Yellow — `cordon_trigram_enforcer`, Ref #6 `299aa939`):
      Tall black-and-yellow `guan` cap + bone pin + angular slate half-mask, obsidian-and-yellow trigram
      ordinance sash, golden glyphic forearm wraps, black-and-yellow trigram martial skirt, dorsal 4-pennant rack.
  - Rank 4 (~45% Ochre-Gold Brocade — `wandering_censor_blade`, Ref #2 `2a9ec821`):
      High samurai topknot + brow band, asymmetric one-shoulder golden-ochre cloud/tiger brocade kimono-toga
      over dark Sanctum silk sleeve, asymmetric bracers, two-tone ochre-and-charcoal flowing hakama.
  - Rank 5 (~55% Ochre-Gold — upgrades `prefect`, Ref #4 `f79687de`):
      Topknot + celadon-jade hairpin, wide billowing golden-ochre trigram-striped bell-sleeve robe,
      upturned square trigram shoulder-wings with brass coin-charms, celadon-jade chest `bi` disc,
      slate-teal diviner front apron.
"""
from __future__ import annotations

import math
from typing import Any, Dict, List, Sequence, Tuple

import numpy as np

import arms_wardrobe_lib as lib
import _eternian_oob_props_and_pbr as ep
from garments import core
from garments.core import Part, J, L, R, spine_at, first_hit
from garments.paint import P, B, PN
from garments.types import plate_forge as pf
from garments.types.torso import torso_tube
from garments.types.limbs import limb_tube, full_gloves, trousers
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim
from garments.types.accoutrements import rosette


# ===========================================================================================================
# SHARED GEOMETRY HELPERS (OUTSIDE-IN VISOR/MASK, GUAN CAP, TOPKNOT, BELL SLEEVES, FRONT APRON)
# ===========================================================================================================

def _sym_head_basis():
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = max(float(np.linalg.norm(b_s - a_s)), 0.16)
    fwd = -bk / max(float(np.linalg.norm(bk)), 1e-9)
    rgt = -left / max(float(np.linalg.norm(left)), 1e-9)
    up_u = up / max(float(np.linalg.norm(up)), 1e-9)
    return a_s, b_s, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, f_crown, x_eye


def build_outside_in_mask_grid(
    f_top: float,
    f_bot: float,
    az_max: float = 0.46 * math.pi,
    rows: int = 16,
    cols: int = 27,
    clearance: float = 0.0185,
    nose_ridge: float = 0.008,
    brow_ridge: float = 0.005,
) -> Tuple[np.ndarray, np.ndarray]:
    """Build an outside-in raycast facial visor/mask grid `(Q_outer, hc_ref)` immune to oral-cavity hits."""
    a_s, _, up_u, fwd, rgt, h_ab, _, _, _, _, _ = _sym_head_basis()
    hc = a_s + up_u * (0.50 * h_ab)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    az_vals = np.linspace(-az_max, az_max, cols)
    for ri in range(rows):
        vf = ri / float(max(rows - 1, 1))
        fc = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a_s + up_u * (fc * h_ab)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            r_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_sk = float(r_hit) if (r_hit is not None and 0.038 < r_hit < 0.195) else 0.112
            u_mid = max(0.0, math.cos(az))
            b_rel = brow_ridge * math.exp(-(((vf - 0.18) / 0.10) ** 2)) * (u_mid ** 2.0)
            n_rel = nose_ridge * math.exp(-(((vf - 0.48) / 0.18) ** 2)) * (u_mid ** 5.5)
            chin_taper = -0.004 * max(0.0, (vf - 0.72) / 0.28) * (1.0 - u_mid)
            Q[ri, cj] = c_ax + d_r * (r_sk + clearance + b_rel + n_rel + chin_taper)
    return Q, hc


def build_tall_striped_guan_cap(gid: str, paint_cap: Any, paint_band: Any, with_bone_pin: bool = False) -> List[Part]:
    """Tall rectangular-crowned black-and-yellow striped Eternian official `guan` cap (Refs #6 & #7)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, _, f_brow, f_crown, _ = _sym_head_basis()
    bf = max(f_brow + 0.02, 0.63)
    skull_cap = pf.forged_skull_bowl(f"{gid}_skullcap", paint_band, f_brow=bf, f_low=-0.06, ease=0.0155, rows=14, n=40, medial_comb=0.001)
    brow_b = crown_band(f"{gid}_browband", paint_band, bf - 0.02, bf + 0.08, ease=0.019, flare=0.004, rows=4, n=40)

    # Tall squared-oval `guan` crown box rising 14.5 cm above crown with slight dignified forward-and-lateral flare
    base_c = a_s + up_u * ((f_crown - 0.08) * h_ab) + fwd * 0.006
    R_g, C_g = 10, 36
    angs = np.linspace(0.0, 2.0 * math.pi, C_g, endpoint=False)
    Q_guan = np.zeros((R_g, C_g, 3), dtype=np.float64)
    for ri in range(R_g):
        vf = ri / float(R_g - 1)
        hz = 0.150 * min(vf / 0.86, 1.0)
        cap_close = 0.04 if ri == R_g - 1 else (0.94 if ri == R_g - 2 else 1.0)
        wx = (0.060 + 0.014 * vf) * cap_close
        wy = (0.070 + 0.010 * vf) * cap_close
        tilt_f = 0.014 * vf
        for cj, an in enumerate(angs):
            # Rounded-rectangular superellipse cross-section
            ca, sa = math.cos(an), math.sin(an)
            rx = math.copysign(abs(ca) ** 0.62, ca) * wx
            ry = math.copysign(abs(sa) ** 0.62, sa) * wy
            Q_guan[ri, cj] = base_c + rgt * rx + fwd * (ry + tilt_f) + up_u * hz

    guan_pt = Part(f"{gid}_guan_tower", Q_guan, True, ["body"] * R_g, paint_cap, rigid_joint="Head")
    guan_pt.no_conform = True

    def _guan_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_blk = ep.lin_c("#12141b")
        c_yel = ep.lin_c("#ebb928")
        # 3 bold vertical Imperial-Yellow stripes on front (`u ~ 0.25`) and back (`u ~ 0.75`) faces!
        du_f = np.minimum(np.abs(u - 0.25), np.abs(u - 0.75))
        stripe = ((np.abs(du_f - 0.00) < 0.016) | (np.abs(du_f - 0.045) < 0.015)) & (v > 0.06) & (v < 0.90)
        rim = (v < 0.07) | (v > 0.88)
        is_yel = stripe | (rim & (np.abs(((u * 24.0) % 1.0) - 0.5) < 0.35))
        alb = np.where(is_yel[..., None], c_yel[None, None, :], c_blk[None, None, :])
        rgh = np.where(is_yel, 0.34, 0.24).astype(np.float32)
        met = np.where(is_yel, 0.22, 0.02).astype(np.float32)
        hgt = np.where(is_yel, 0.74, 0.36).astype(np.float32)
        ao = np.full((sh_h, W), 0.94, dtype=np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}

    guan_pt.custom_pbr_fn = _guan_pbr

    # Front silver-celadon brow merit plaque seated on browband
    p_plq = a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.112
    plaque = rosette(f"{gid}_plaque", p_plq, fwd, rgt, radius=0.015, paint=P("etno_celadon_hi", 0.02, fabric="ceramic.mask.porcelain"), n=4, thick=0.006, rigid_joint="Head")
    parts = [skull_cap, brow_b, guan_pt, plaque]

    if with_bone_pin:
        p_pin_l = base_c + up_u * 0.095 - rgt * 0.115 + fwd * 0.012
        p_pin_m = base_c + up_u * 0.082 + fwd * 0.012
        p_pin_r = base_c + up_u * 0.095 + rgt * 0.115 + fwd * 0.012
        pin_pt = lib.capped_tube(f"{gid}_bonepin", [p_pin_l, p_pin_m, p_pin_r], 0.0055, 0.0055, P("etno_ivory", 0.03, fabric="ceramic.mask.porcelain"), n=10, rigid_joint="Head")
        pin_pt.no_conform = True
        parts.append(pin_pt)
    return parts


def build_sculpted_topknot_head(gid: str, hair_paint: Any, tie_paint: Any, jade_pin: bool = False) -> List[Part]:
    """Sculpted taut samurai/magistrate hair cranium + high coiled topknot bun + optional jade hairpin (Refs #2 & #4)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, _, f_brow, f_crown, _ = _sym_head_basis()
    bf = max(f_brow + 0.04, 0.65)
    hair_dome = pf.forged_skull_bowl(f"{gid}_hairdome", hair_paint, f_brow=bf, f_low=-0.08, ease=0.0135, rows=15, n=38, medial_comb=0.002)
    hair_dome.paint = hair_paint  # keep matte hair spec, not metal!
    band_pt = crown_band(f"{gid}_headband", tie_paint, bf - 0.015, bf + 0.038, ease=0.0158, flare=0.002, rows=3, n=38)

    # High coiled topknot (`mage`) seated `-3mm` into crown zenith
    top_c = a_s + up_u * ((f_crown + 0.01) * h_ab) - fwd * 0.018
    knot_stem = lib.capped_tube(f"{gid}_knot_tie", [top_c - up_u * 0.006, top_c + up_u * 0.026], 0.024, 0.021, tie_paint, n=14, rigid_joint="Head")
    knot_bun = lib.capped_tube(
        f"{gid}_topknot",
        [top_c + up_u * 0.020, top_c + up_u * 0.055 + fwd * 0.008, top_c + up_u * 0.082 + fwd * 0.016],
        0.034, 0.024, hair_paint, n=16, rigid_joint="Head",
    )
    knot_stem.no_conform = True
    knot_bun.no_conform = True
    pts = [hair_dome, band_pt, knot_stem, knot_bun]

    if jade_pin:
        p0 = top_c + up_u * 0.038 - rgt * 0.085 + fwd * 0.005
        p1 = top_c + up_u * 0.046 + rgt * 0.075 + fwd * 0.008
        pin = lib.capped_tube(f"{gid}_jadepin", [p0, p1], 0.0055, 0.0030, P("etno_celadon", 0.02, fabric="ceramic.mask.porcelain"), n=10, rigid_joint="Head")
        disc = rosette(f"{gid}_jadehead", p0, -rgt, fwd, radius=0.014, paint=P("etno_celadon_hi", 0.02, fabric="ceramic.mask.porcelain"), n=12, thick=0.006, rigid_joint="Head")
        pin.no_conform = True
        disc.no_conform = True
        pts.extend([pin, disc])
    return pts


def build_front_sternum_plaque(
    name: str,
    expanded_trunk: Part,
    z_center: float,
    half_w: float,
    half_h: float,
    thick: float,
    paint: Any,
    clearance: float = 0.006,
) -> Part:
    """Watertight 2-sided rectangular plaque/stele conformed proudly to the front sternum of `expanded_trunk`."""
    surf = lib.dense_surface_pts([expanded_trunk])
    R_p, C_p = 7, 9
    xs = np.linspace(-half_w, half_w, C_p)
    zs = np.linspace(z_center + half_h, z_center - half_h, R_p)
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    for ri, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = (np.abs(surf[:, 2] - pz) <= 0.022) & (surf[:, 1] < c2[1])
        sub = surf[zm] if zm.any() else surf
        # Smoothly bridge across sternum so stele stays planar/gently curved
        y_pec = float(np.percentile(sub[np.abs(sub[:, 0]) <= max(half_w + 0.02, 0.08), 1], 10)) if len(sub) else -0.14
        for cj, px in enumerate(xs):
            arch_y = 0.008 * ((px / max(half_w, 1e-4)) ** 2)
            Q[ri, cj] = [px, y_pec - clearance + arch_y, pz]
    pt = pf.solidify_plate_grid(name, Q, paint, ref_origin=spine_at(z_center), thick=thick, rim_lip=0.0012, rigid_joint="Spine2", role="band", no_conform=True)
    pt.paint = paint
    return pt


# ===========================================================================================================
# RANK 1 (~10% BRASS TRIM): `aux_arquebus_lancer` (Ref #10 `.avif`)
# ===========================================================================================================

def build_rank1_auxiliary(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r1"
    p_grey_koz = P("etno_ash_grey", 0.05, fabric="armor.lamellar.iron")
    p_tan_koz = P("etno_drab_tan", 0.05, fabric="armor.lamellar.rawhide")
    p_brass = P("etno_dark_bronze", 0.03, fabric="metal.bronze")
    p_fur = P("etno_fur_brown", 0.08, fabric="fur.wolf")
    p_leather = P("etno_walnut", 0.05, fabric="leather.cuir_bouilli")
    p_drab = P("etno_olive_earth", 0.06, fabric="cloth.canvas.duck.army")

    # 1. HEAD: Fur-domed helm + short bronze apex spike + bronze-and-leather optic-goggle respirator mask!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, x_eye = _sym_head_basis()
    bf = max(f_brow + 0.01, 0.62)
    h_parts = pf.forged_galea(
        f"{pref}_helm", p_grey_koz, p_brass, visor_style=None, cheek_guards=True, squared_cheeks=True,
        neck_guard=True, brow_peak=False, brow_f=bf, fur_band_paint=None,
    )
    # Shaggy mountain-fur upper dome shell + bronze stud bosses + short conical apex finial (Ref #10!)
    fur_dome = pf.forged_skull_bowl(f"{pref}_furdome", p_fur, f_brow=bf + 0.06, f_low=0.18, ease=0.0235, rows=12, n=36, medial_comb=0.001)
    fur_dome.paint = p_fur
    apex_c = a_s + up_u * ((f_crown + 0.025) * h_ab)
    finial = lib.capped_tube(f"{pref}_spike", [apex_c - up_u * 0.005, apex_c + up_u * 0.052], 0.016, 0.003, p_brass, n=12, rigid_joint="Head")
    finial.no_conform = True
    # Outside-in respirator mask + twin dark-glass brass optic goggles
    Q_resp, hc = build_outside_in_mask_grid(f_eyes + 0.06, -0.05, az_max=0.42 * math.pi, rows=13, cols=23, clearance=0.0195, nose_ridge=0.012, brow_ridge=0.004)
    resp_pt = pf.solidify_plate_grid(f"{pref}_respirator", Q_resp, p_leather, ref_origin=hc, thick=0.0038, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
    resp_pt.paint = p_leather
    h_parts.extend([fur_dome, finial, resp_pt])
    for sgn_g, tag_g in ((-1.0, "L"), (1.0, "R")):
        z_g = float(a_s[2]) + f_eyes * h_ab
        c_g = a_s + up_u * (f_eyes * h_ab)
        d_g = fwd * 0.92 + rgt * (sgn_g * 0.34)
        d_g /= np.linalg.norm(d_g)
        t_g = first_hit(c_g + d_g * 0.28, -d_g, maxd=0.28, bvh=core.BVH)
        rg = (0.28 - float(t_g)) if t_g is not None else 0.11
        pg = c_g + d_g * (rg + 0.024)
        sg = np.cross(up_u, d_g)
        sg /= np.linalg.norm(sg)
        h_parts.append(rosette(f"{pref}_gog_rim_{tag_g}", pg, d_g, sg, radius=0.019, paint=p_brass, n=14, thick=0.008, rigid_joint="Head"))
        h_parts.append(rosette(f"{pref}_gog_lens_{tag_g}", pg + d_g * 0.005, d_g, sg, radius=0.013, paint=P("etno_obsidian", 0.01, fabric="glass.moonglass.leaded"), n=14, thick=0.005, rigid_joint="Head"))
    head_ent = ep.compile_etno_piece(f"{pref}_kozane_goggle_helm", "Auxiliary Fur-Crowned Respirator Helm", "head", h_parts, covers_hair=True, covers_face=True)

    # 2. TORSO: Grey & Tan Studded Kozane Brigandine + Pauldrons + 5-Pouch Cartridge Bandolier
    cuir, ov_fn = pf.forged_cuirass(f"{pref}_body", p_grey_koz, trim_paint=p_tan_koz, style="lamellar", z_top=core.TOP - 0.014, z_bot=core.WAIST - 0.048, ease=0.022)

    def _r1_kozane_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        hgt, stud, ao = ep.kozane_stud_field(u, v, cols=26, rows=11)
        c_gry = ep.lin_c("#69707a")
        c_tan = ep.lin_c("#9b845e")
        c_brz = ep.lin_c("#7a5c2e")
        tan_panel = ((v > 0.25) & (v < 0.72) & (np.abs(u - 0.50) < 0.22)) | (v > 0.82)
        base_c = np.where(tan_panel[..., None], c_tan[None, None, :], c_gry[None, None, :])
        alb = base_c * (0.78 + 0.30 * hgt[..., None])
        alb = alb * (1.0 - stud[..., None]) + c_brz[None, None, :] * stud[..., None]
        rgh = np.where(stud > 0.4, 0.32, np.where(tan_panel, 0.54, 0.42)).astype(np.float32)
        met = np.where(stud > 0.4, 0.88, np.where(tan_panel, 0.04, 0.72)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.6}

    cuir.custom_pbr_fn = _r1_kozane_pbr
    slvs = lib.tapered_sleeves(f"{pref}_slv", p_drab, end="wrist", ease=0.013, ease_end=0.0076)
    lib.pre_expand_trunk_for_sleeves(cuir, slvs)
    gorg = lib.proud_collar_shawl(f"{pref}_gorget", 0.105, p_tan_koz, [cuir], drop=0.075)
    baldric = lib.proud_sash_baldric(f"{pref}_bandolier", p_leather, host_parts=[cuir], width=0.056)
    belt = lib.proud_waist_belt(f"{pref}_obi", core.WAIST - 0.036, core.WAIST + 0.024, P("etno_cream", 0.06, fabric="cloth.cotton.coarse"), host_parts=[cuir, baldric])
    pauld = pf.forged_pauldrons(f"{pref}_sode", p_grey_koz, trim_paint=p_tan_koz, lames=4, haute_piece=False)
    # 4 physical tan-leather cartridge pouches seated along the front diagonal of `baldric`!
    pouches: List[Part] = []
    b_front = baldric.P[baldric.P.shape[0] // 2]
    f_idx = np.nonzero((b_front[:, 1] < -0.06) & (np.abs(b_front[:, 0]) < 0.12))[0]
    if len(f_idx) >= 4:
        for pi_k, idx_v in enumerate(np.linspace(0, len(f_idx) - 1, 4, dtype=int)):
            pt_b = b_front[f_idx[idx_v]]
            n_out = np.array([pt_b[0] * 0.35, -1.0, 0.10], dtype=np.float64)
            n_out /= np.linalg.norm(n_out)
            pch = lib.capped_tube(f"{pref}_pouch_{pi_k}", [pt_b + n_out * 0.006 + np.array([0, 0, 0.022]), pt_b + n_out * 0.012 - np.array([0, 0, 0.022])], 0.019, 0.018, p_tan_koz, n=8, rigid_joint="Spine2")
            pch.no_conform = True
            pouches.append(pch)
    torso_ent = ep.compile_etno_piece(f"{pref}_kozane_brigandine", "Auxiliary Studded Kozane & Pouch Bandolier", "torso", [cuir] + slvs + ov_fn(cuir) + [gorg, baldric, belt] + pauld + pouches)

    # 3. GLOVES, 4. LEGS, 5. FEET, 6. BACK
    gloves_ent = ep.compile_etno_piece(f"{pref}_splint_gauntlets", "Auxiliary Tan Cuir-Bouilli & Splint Kote", "gloves", pf.forged_plate_gauntlets(f"{pref}_glv", p_tan_koz, p_leather, couter=False, f0=0.35))
    tr_pts, _ = lib.tucked_trousers_and_boots(f"{pref}_tr", f"{pref}_bt_tmp", P("etno_drab_tan", 0.07, fabric="cloth.wool.fulled"), p_tan_koz, p_grey_koz, bag=0.024)
    tas_pts = pf.forged_tassets(f"{pref}_kusazuri", p_grey_koz, trim_paint=p_tan_koz, lames=4, ease=0.028)
    legs_ent = ep.compile_etno_piece(f"{pref}_kozane_trousers", "Auxiliary Studded Kusazuri & Bloused Trousers", "legs", tr_pts + tas_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_splint_greaves", "Auxiliary Slate-Grey Splinted Suneate & Boots", "feet", pf.forged_greaves_and_sabatons(f"{pref}_grv", p_grey_koz, trim_paint=p_brass, boot_leather_paint=p_tan_koz, poleyn=False, sabatons=False))
    back_pts = lib.build_quiver_or_case_back(f"{pref}_pack", torso_ent, p_leather, p_tan_koz, p_brass, n_projectiles=0, tilt_x=-0.09)
    back_ent = ep.compile_etno_piece(f"{pref}_powder_pack", "Auxiliary Field Powder & Ration Case", "back", back_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "canal_core", "hold": {"R": "etno_auxiliary_bayonet_rifle"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 2 (~20% IMPERIAL YELLOW): `clock_auditor` (Ref #7 `109cb6c9` — Smoking 3-Pillar Dorsal Censer!)
# ===========================================================================================================

def build_rank2_time_auditor(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r2"
    p_indigo = P("etno_slate_indigo", 0.05, fabric="cloth.silk.slub")
    p_jet = P("etno_jet", 0.04, fabric="cloth.silk")
    p_yel = P("etno_imp_yellow", 0.04, fabric="cloth.brocade.damask")
    p_brz = P("etno_dark_bronze", 0.03, fabric="metal.bronze")

    # 1. HEAD: Tall black-and-yellow striped `guan` cap
    head_ent = ep.compile_etno_piece(f"{pref}_auditor_guan", "Time-Auditor's Striped Censorate Guan Cap", "head", build_tall_striped_guan_cap(f"{pref}_guan", p_jet, p_jet, with_bone_pin=False), covers_hair=True, covers_face=False)

    # 2. TORSO: Slate-indigo official robe with bold yellow trigram cross-lapel + obsidian-celadon rope girdle + brass bell
    trunk = torso_tube(f"{pref}_robe", core.TOP - 0.013, core.WAIST - 0.052, 0.019, p_indigo, n=52, rows=22)

    def _r2_robe_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_ind = ep.lin_c("#222f45")
        c_yel = ep.lin_c("#ebb826")
        c_blk = ep.lin_c("#12151e")
        # Diagonal cross-collar lapel across front (`u ~ 0.50`) with yellow trigram blocks!
        lapel = np.abs(u - (0.44 + 0.14 * v)) < 0.042
        trig = ep.trigram_bar_mask(u, v, 0.42, 0.56, 0.20, 0.46, 3, (False, True, False)) + ep.trigram_bar_mask(u, v, 0.46, 0.60, 0.54, 0.80, 3, (True, False, True))
        fold = 0.5 + 0.5 * np.sin(u * 38.0 + 0.6 * np.sin(v * 12.0))
        alb = c_ind[None, None, :] * (0.86 + 0.20 * fold[..., None])
        alb = np.where(lapel[..., None], c_blk[None, None, :], alb)
        is_y = (trig > 0.5) | (np.abs(u - (0.44 + 0.14 * v) - 0.038) < 0.008)
        alb = np.where(is_y[..., None], c_yel[None, None, :], alb)
        rgh = np.where(is_y, 0.36, 0.62).astype(np.float32)
        met = np.where(is_y, 0.16, 0.0).astype(np.float32)
        hgt = np.where(is_y, 0.72, 0.35 + 0.18 * fold).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    trunk.custom_pbr_fn = _r2_robe_pbr
    # Flared slate-indigo & yellow-piped wide forearm sleeves
    slvs = lib.tapered_sleeves(f"{pref}_slv", P("etno_slate_indigo", 0.05, bands=[B("bottom", 0.0, 0.16, "etno_p_maze", "etno_imp_yellow", "etno_jet", 0.25)], fabric="cloth.silk.slub"), end="wrist", ease=0.022, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    collar = lib.proud_collar_shawl(f"{pref}_collar", 0.098, P("etno_jet", 0.04, bands=[B("bottom", 0.0, 0.35, "etno_p_maze", "etno_imp_yellow", "etno_jet", 0.2)], fabric="cloth.silk"), [trunk], drop=0.076)
    # Braided obsidian-and-celadon silk waist girdle (translating Ref #7's red waist cords -> 0% red!)
    belt = lib.proud_waist_belt(f"{pref}_ropebelt", core.WAIST - 0.038, core.WAIST + 0.024, P("etno_jet", 0.05, bands=[B("top", 0.25, 0.75, "etno_p_maze", "etno_celadon", "etno_jet", 0.25)], fabric="cloth.silk.golden_cable"), host_parts=[trunk])
    torso_ent = ep.compile_etno_piece(f"{pref}_auditor_robe", "Time-Auditor's Slate-Indigo & Yellow Trigram Robe", "torso", [trunk] + slvs + [collar, belt])

    # 3. GLOVES: Linen tally forearm wraps
    gloves_ent = ep.compile_etno_piece(f"{pref}_auditor_wraps", "Time-Auditor's Pale Linen Tally Wraps", "gloves", list(full_gloves(f"{pref}_glv", P("etno_cream", 0.06, fabric="cloth.cotton.coarse"), P("etno_charcoal", 0.05, fabric="leather.buckskin"), f0=0.28, ease=0.012)))

    # 4. LEGS: Split Slate-Indigo Overskirt with 3 Bold Vertical Imperial-Yellow Trigram Blocks over Grey Trousers!
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_kilt", p_indigo, P("etno_ash_grey", 0.06, fabric="cloth.cotton.coarse"), z_bot=core.ANKLE + 0.14, n_straps=8, with_tassets=False)
    kilt_main = legs_pts[-1]

    def _r2_skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_ind = ep.lin_c("#202c42")
        c_yel = ep.lin_c("#edb926")
        t1 = ep.trigram_bar_mask(u, v, 0.42, 0.58, 0.14, 0.36, 3, (False, False, True))
        t2 = ep.trigram_bar_mask(u, v, 0.42, 0.58, 0.44, 0.66, 3, (True, False, True))
        t3 = ep.trigram_bar_mask(u, v, 0.42, 0.58, 0.72, 0.93, 3, (False, True, True))
        is_y = (t1 + t2 + t3) > 0.4
        alb = np.where(is_y[..., None], c_yel[None, None, :], c_ind[None, None, :])
        rgh = np.where(is_y, 0.35, 0.64).astype(np.float32)
        met = np.where(is_y, 0.18, 0.0).astype(np.float32)
        hgt = np.where(is_y, 0.74, 0.38).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.93, np.float32)}

    kilt_main.custom_pbr_fn = _r2_skirt_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_auditor_skirt", "Time-Auditor's Yellow-Trigram Slate Overskirt", "legs", legs_pts, legged=True)

    # 5. FEET: Slate-and-ivory official boots
    feet_ent = ep.compile_etno_piece(f"{pref}_auditor_shoes", "Time-Auditor's Bound Gaiters & Court Shoes", "feet", list(boots(f"{pref}_bt", P("etno_jet", 0.04, fabric="leather.polished"), P("etno_ash_grey", 0.06, fabric="cloth.weave.twill"), top=0.38, cuff_paint=p_indigo, ease_top=0.0092)))

    # 6. BACK: Signature Ref #7 3-Pillar Smoking Bronze Dorsal Incense-Censer Box!
    pad, oc = lib.dorsal_pack_pad(f"{pref}_censer", torso_ent, p_jet, w_pad=0.18, h_pad=0.22, z_center=core.CHEST + 0.02)
    # Rectangular bronze censer chest (`22cm wide x 28cm tall x 11cm deep`) welded `-3mm` into `oc`
    R_bx, C_bx = 8, 24
    angs_bx = np.linspace(0.0, 2.0 * math.pi, C_bx, endpoint=False)
    Q_box = np.zeros((R_bx, C_bx, 3), dtype=np.float64)
    for ri in range(R_bx):
        vf = ri / float(R_bx - 1)
        pz = float(oc[2]) + 0.14 - 0.28 * vf
        cap_s = 0.06 if ri in (0, R_bx - 1) else (0.96 if ri in (1, R_bx - 2) else 1.0)
        lip_s = 1.08 if ri in (1, 2) else 1.0
        for cj, an in enumerate(angs_bx):
            ca, sa = math.cos(an), math.sin(an)
            rx = math.copysign(abs(ca) ** 0.45, ca) * 0.112 * cap_s * lip_s
            ry = (0.5 + 0.5 * math.copysign(abs(sa) ** 0.45, sa)) * 0.115 * cap_s * lip_s
            Q_box[ri, cj] = [float(oc[0]) + rx, float(oc[1]) - 0.003 + ry, pz]
    box_pt = Part(f"{pref}_censer_chest", Q_box, True, ["body"] * R_bx, P("etno_dark_bronze", 0.04, panels=[PN(0.05, 0.95, "etno_p_maze", "etno_brass", "etno_dark_bronze", 0.28)], fabric="metal.bronze.verdigris"), rigid_joint="Spine2")
    box_pt.no_conform = True

    # 3 Tall Angled Time-Stick Incense Pillars rising from top of censer box with glowing golden-celadon tips!
    incense_pts: List[Part] = [pad, box_pt]
    p_stick = P("etno_drab_tan", 0.04, fabric="straw.reed.plaited")
    p_glow = P("etno_gold_hi", 0.02, fabric="beads.glass")
    for k_st, x_off in enumerate((-0.058, 0.0, 0.058)):
        p_base = np.array([float(oc[0]) + x_off, float(oc[1]) + 0.055, float(oc[2]) + 0.11], dtype=np.float64)
        p_tip = p_base + np.array([x_off * 0.35, 0.055, 0.235], dtype=np.float64)
        st = lib.capped_tube(f"{pref}_incense_{k_st}", [p_base, 0.5 * (p_base + p_tip), p_tip], 0.015, 0.014, p_stick, n=10, rigid_joint="Spine2")
        st.no_conform = True
        tip = lib.capped_tube(f"{pref}_ember_{k_st}", [p_tip - np.array([0, 0.006, 0.022]), p_tip + np.array([0, 0.006, 0.018])], 0.0155, 0.0145, p_glow, n=10, rigid_joint="Spine2")
        tip.no_conform = True

        def _ember_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            c_ash = ep.lin_c("#d8d5cc")
            c_em = ep.lin_c("#f5ce5b")
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            glow = np.broadcast_to(np.clip(1.0 - np.abs(v - 0.55) / 0.35, 0.0, 1.0), (sh_h, W))
            alb = c_ash[None, None, :] * (1.0 - glow[..., None]) + c_em[None, None, :] * glow[..., None]
            em_l = c_em[None, None, :] * (glow[..., None] * 2.2)
            return {
                "albedo_lin": alb, "roughness": np.full((sh_h, W), 0.55, np.float32),
                "metallic": np.zeros((sh_h, W), np.float32), "height": np.full((sh_h, W), 0.5, np.float32),
                "ao": np.ones((sh_h, W), np.float32), "emissive_lin": em_l,
            }

        tip.custom_pbr_fn = _ember_pbr
        incense_pts.extend([st, tip])

    back_ent = ep.compile_etno_piece(f"{pref}_censer_box", "Time-Auditor's 3-Pillar Smoking Bronze Incense Box", "back", incense_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "ministries", "hold": {"R": "etno_canopy_audit_staff"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 3 (~35% IMPERIAL YELLOW): `cordon_trigram_enforcer` (Ref #6 `299aa939` — 4-Pennant Rack & Glyph Wraps!)
# ===========================================================================================================

def build_rank3_cordon_enforcer(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r3"
    p_jet = P("etno_jet", 0.04, fabric="cloth.silk")
    p_char = P("etno_charcoal", 0.05, fabric="cloth.weave.twill")
    p_yel = P("etno_imp_yellow", 0.04, fabric="cloth.brocade.damask")
    p_mask = P("etno_ash_grey", 0.03, fabric="metal.steel.hammered")

    # 1. HEAD: Tall black-and-yellow `guan` cap + horizontal bone pin + sculpted angular slate-grey face mask!
    a_s, _, up_u, fwd, _, h_ab, _, f_eyes, _, _, _ = _sym_head_basis()
    h_pts = build_tall_striped_guan_cap(f"{pref}_guan", p_jet, p_jet, with_bone_pin=True)
    Q_m, hc = build_outside_in_mask_grid(f_eyes - 0.02, -0.06, az_max=0.40 * math.pi, rows=12, cols=21, clearance=0.0185, nose_ridge=0.011, brow_ridge=0.002)
    mask_pt = pf.solidify_plate_grid(f"{pref}_halfmask", Q_m, p_mask, ref_origin=hc, thick=0.0038, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
    h_pts.append(mask_pt)
    head_ent = ep.compile_etno_piece(f"{pref}_enforcer_mask_guan", "Relic-Cordon Enforcer's Bone-Pinned Guan & Mask", "head", h_pts, covers_hair=True, covers_face=True)

    # 2. TORSO: Tailored charcoal martial tunic + Wide Obsidian-and-Yellow Trigram Ordinance Baldric + Yellow Hip Flaps
    trunk = torso_tube(f"{pref}_tunic", core.TOP - 0.014, core.WAIST - 0.050, 0.015, p_char, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"{pref}_slv", p_char, end="wrist", ease=0.012, ease_end=0.0074)
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    sash = lib.proud_sash_baldric(f"{pref}_trigram_sash", p_yel, host_parts=[trunk], width=0.088)

    def _r3_sash_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_obs = ep.lin_c("#101219")
        c_yel = ep.lin_c("#f0be28")
        border = (v < 0.14) | (v > 0.86)
        trig = ep.trigram_bar_mask(u, v, 0.18, 0.34, 0.22, 0.78, 3, (False, True, False)) + ep.trigram_bar_mask(u, v, 0.62, 0.78, 0.22, 0.78, 3, (True, False, False))
        is_y = border | (trig > 0.4)
        alb = np.where(is_y[..., None], c_yel[None, None, :], c_obs[None, None, :])
        rgh = np.where(is_y, 0.32, 0.44).astype(np.float32)
        met = np.where(is_y, 0.25, 0.02).astype(np.float32)
        hgt = np.where(is_y, 0.76, 0.34).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    sash.custom_pbr_fn = _r3_sash_pbr
    belt = lib.proud_waist_belt(f"{pref}_belt", core.WAIST - 0.036, core.WAIST + 0.024, P("etno_jet", 0.04, bands=[B("bottom", 0.0, 0.38, "etno_p_maze", "etno_imp_yellow", "etno_jet", 0.22)], fabric="leather.cuir_bouilli"), host_parts=[trunk, sash])
    torso_ent = ep.compile_etno_piece(f"{pref}_enforcer_harness", "Relic-Cordon Enforcer's Obsidian-and-Yellow Trigram Sash", "torso", [trunk] + slvs + [sash, belt])

    # 3. GLOVES: Golden-Yellow Glyph-Wrapped Forearms + Martial Hand-Wraps (Ref #6 signature!)
    glv_pts = list(full_gloves(f"{pref}_glv", p_yel, P("etno_ash_grey", 0.05, fabric="cloth.cotton.coarse"), f0=0.18, ease=0.0135))
    for gp in glv_pts:
        if "_cuff_" in getattr(gp, "name", ""):
            def _r3_wrap_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                c_y = ep.lin_c("#edc02c")
                c_b = ep.lin_c("#181920")
                wrap_seam = np.abs(((v * 7.0 + u * 0.6) % 1.0) - 0.5) > 0.43
                glyph = (np.abs(np.sin(u * 26.0) * np.cos(v * 34.0)) > 0.78) & (~wrap_seam)
                alb = np.where((wrap_seam | glyph)[..., None], c_b[None, None, :], c_y[None, None, :])
                hgt = np.where(wrap_seam, 0.18, np.where(glyph, 0.45, 0.70)).astype(np.float32)
                return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.56, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": np.where(wrap_seam, 0.68, 0.96).astype(np.float32)}
            gp.custom_pbr_fn = _r3_wrap_pbr
    gloves_ent = ep.compile_etno_piece(f"{pref}_glyph_wraps", "Enforcer's Imperial-Yellow Glyphic Forearm Wraps", "gloves", glv_pts)

    # 4. LEGS: Black-and-Yellow Trigram-Bordered Split Martial Apron-Skirt
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_skirt", p_jet, p_char, z_bot=core.KNEE - 0.04, n_straps=6, with_tassets=False)
    sk_pt = legs_pts[-1]

    def _r3_skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_blk = ep.lin_c("#14161e")
        c_yel = ep.lin_c("#efb926")
        hem_y = (v > 0.88) | (v < 0.08) | (np.abs(((u * 6.0) % 1.0) - 0.5) > 0.42)
        trig = ep.trigram_bar_mask(u, v, 0.41, 0.59, 0.58, 0.84, 3, (False, True, False))
        talisman = (v > 0.12) & (v < 0.48) & ((np.abs(u - 0.42) < 0.032) | (np.abs(u - 0.58) < 0.032))
        is_y = hem_y | (trig > 0.4) | talisman
        alb = np.where(is_y[..., None], c_yel[None, None, :], c_blk[None, None, :])
        rgh = np.where(is_y, 0.36, 0.58).astype(np.float32)
        met = np.where(is_y, 0.18, 0.0).astype(np.float32)
        hgt = np.where(is_y, 0.72, 0.36).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    sk_pt.custom_pbr_fn = _r3_skirt_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_trigram_kilt", "Enforcer's Black-and-Yellow Trigram Martial Skirt", "legs", legs_pts, legged=True)

    # 5. FEET: Cross-wrapped shin-gaiters & tabi shoes
    feet_ent = ep.compile_etno_piece(f"{pref}_enforcer_gaiters", "Enforcer's Cross-Wrapped Shin Gaiters & Tabi", "feet", list(boots(f"{pref}_bt", p_jet, P("etno_olive_earth", 0.06, fabric="cloth.weave.twill"), top=0.40, cuff_paint=p_yel, ease_top=0.0092)))

    # 6. BACK: Signature Ref #6 Dorsal 4-Pennant Command & Relic-Cordon Rack!
    pad, oc = lib.dorsal_pack_pad(f"{pref}_rack", torso_ent, p_jet, w_pad=0.17, h_pad=0.20, z_center=core.CHEST + 0.015)
    rack_pts: List[Part] = [pad]
    p_pole = P("etno_walnut", 0.04, fabric="leather.cuir_bouilli")
    p_cap = P("etno_silver_grey", 0.03, fabric="metal.steel.brushed")
    for k_p, (sx_p, z_ang, len_p) in enumerate(((-1.0, 0.22, 0.34), (1.0, 0.22, 0.34), (-1.0, 0.05, 0.30), (1.0, 0.05, 0.30))):
        p0 = oc + np.array([sx_p * 0.03, 0.012, -0.02], dtype=np.float64)
        p1 = p0 + np.array([sx_p * len_p, 0.045, z_ang], dtype=np.float64)
        pole = lib.capped_tube(f"{pref}_pole_{k_p}", [p0, 0.5 * (p0 + p1), p1], 0.013, 0.015, p_pole, n=10, rigid_joint="Spine2")
        cap = lib.capped_tube(f"{pref}_finial_{k_p}", [p1 - (p1 - p0) * 0.12, p1 + (p1 - p0) * 0.16], 0.022, 0.006, p_cap, n=10, rigid_joint="Spine2")
        # Hanging Imperial-Yellow silk cordon pennant beneath each pole tip!
        pen = lib.capped_tube(f"{pref}_pennant_{k_p}", [p1 - np.array([0, 0, 0.01]), p1 - np.array([0, -0.01, 0.17])], 0.024, 0.028, p_yel, n=8, rigid_joint="Spine2")
        for x_pt in (pole, cap, pen):
            x_pt.no_conform = True
        rack_pts.extend([pole, cap, pen])
    back_ent = ep.compile_etno_piece(f"{pref}_four_pennant_rack", "Enforcer's Dorsal 4-Pennant Relic-Cordon Rack", "back", rack_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "valley_cordon", "hold": {"R": "msh_eternian_katana", "L": "etno_enforcer_twin_scabbard"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 4 (~45% OCHRE-GOLD BROCADE): `wandering_censor_blade` (Ref #2 `2a9ec821` — One-Shoulder Brocade!)
# ===========================================================================================================

def build_rank4_censor_blade(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r4"
    p_ochre = P("etno_ochre_gold", 0.04, fabric="cloth.brocade.damask")
    p_jet = P("etno_jet", 0.04, fabric="cloth.silk")
    p_char = P("etno_charcoal", 0.05, fabric="cloth.silk.slub")
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")

    # 1. HEAD: High Samurai Topknot + Gold-and-Obsidian Cord
    head_ent = ep.compile_etno_piece(f"{pref}_topknot_band", "Wandering Censor-Blade's High Topknot & Merit Cord", "head", build_sculpted_topknot_head(f"{pref}_tk", P("etno_obsidian", 0.05, fabric="fur.sable.sheared"), p_gold, jade_pin=False), covers_hair=True, covers_face=False)

    # 2. TORSO: Asymmetric One-Shoulder Golden-Ochre Tiger/Cloud Brocade Kimono-Toga over Dark Sanctum Inner Tunic!
    trunk = torso_tube(f"{pref}_kimono", core.TOP - 0.014, core.WAIST - 0.052, 0.018, p_ochre, n=52, rows=22)

    def _r4_toga_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        mask_c, emb_c = ep.cloud_brocade_field(u, v, scale_u=4.0, scale_v=4.0)
        c_och = ep.lin_c("#d49828")
        c_gld = ep.lin_c("#f0c64c")
        c_drk = ep.lin_c("#1a1c24")
        # In torso_tube, u=0.25 is +X (Left), u=0.50 is -Y (Front), u=0.75 is -X (Right):
        # Drape rich golden-ochre brocade across Left shoulder & lower-right waist (`u < 0.52 + 0.20*v`)!
        on_brocade = (u < (0.46 + 0.24 * v)) | (v > 0.78)
        broc_rgb = c_och[None, None, :] * (1.0 - 0.55 * mask_c[..., None]) + c_gld[None, None, :] * (0.55 * mask_c[..., None])
        alb = np.where(on_brocade[..., None], broc_rgb, c_drk[None, None, :])
        rgh = np.where(on_brocade, 0.36 - 0.10 * mask_c, 0.56).astype(np.float32)
        met = np.where(on_brocade, 0.14 + 0.52 * mask_c, 0.02).astype(np.float32)
        hgt = np.where(on_brocade, 0.44 + 0.38 * emb_c, 0.30).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    trunk.custom_pbr_fn = _r4_toga_pbr
    # Left sleeve = wide golden-ochre brocade kimono bell; Right sleeve = sleek dark Sanctum arm-wrap!
    a_l, e_l, h_l = J("LeftArm"), J("LeftForeArm"), J("LeftHand")
    slv_l = limb_tube(f"{pref}_slv_L", None, None, 0.026, p_ochre, n=24, rows=11, ease_end=0.0080, start_back=0.052, path=[a_l, e_l, e_l + (h_l - e_l) * 0.85], bvh=core.BVH_A, rmax=0.135, role="sleeve", side="L")
    a_r, e_r, h_r = J("RightArm"), J("RightForeArm"), J("RightHand")
    slv_r = limb_tube(f"{pref}_slv_R", None, None, 0.011, p_jet, n=24, rows=11, ease_end=0.0074, start_back=0.052, path=[a_r, e_r, e_r + (h_r - e_r) * 0.85], bvh=core.BVH_A, rmax=0.120, role="sleeve", side="R")
    slvs = [slv_l, slv_r]
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    lapel = lib.proud_sash_baldric(f"{pref}_dark_lapel", p_jet, host_parts=[trunk], width=0.072)
    belt = lib.proud_waist_belt(f"{pref}_obi", core.WAIST - 0.038, core.WAIST + 0.026, P("etno_walnut", 0.04, bands=[B("top", 0.0, 0.30, "etno_p_maze", "etno_gold_24k", "etno_jet", 0.25)], fabric="leather.cuir_bouilli"), host_parts=[trunk, lapel])
    # Sculpted 24k-gold buckle clasp on front-right hip (`Ref #2`!)
    b_buckle = build_front_sternum_plaque(f"{pref}_gold_clasp", belt, core.WAIST - 0.008, 0.028, 0.024, 0.006, p_gold, clearance=0.005)
    torso_ent = ep.compile_etno_piece(f"{pref}_asymmetric_brocade", "Censor-Blade's One-Shoulder Ochre Brocade Kimono", "torso", [trunk] + slvs + [lapel, belt, b_buckle])

    # 3. GLOVES: Ochre cord-wrapped sword bracers & dark gloves
    gloves_ent = ep.compile_etno_piece(f"{pref}_asymmetric_bracers", "Censor-Blade's Cord-Wrapped Bracer & Sword-Glove", "gloves", list(full_gloves(f"{pref}_glv", P("etno_mustard_ochre", 0.06, fabric="leather.buckskin"), p_jet, f0=0.25, ease=0.0135)))

    # 4. LEGS: Two-Tone Split Golden-Ochre Brocade & Charcoal-Black Flowing Hakama!
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_hakama", p_ochre, p_char, z_bot=core.ANKLE + 0.08, n_straps=10, with_tassets=False)
    hk_pt = legs_pts[-1]

    def _r4_hakama_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        mc, ec = ep.cloud_brocade_field(u, v, scale_u=3.5, scale_v=4.5)
        c_och = ep.lin_c("#d69a28")
        c_tan = ep.lin_c("#a87e3c")
        c_chr = ep.lin_c("#1e2028")
        # Split front-center (`u = 0.50`): right side (`u >= 0.48`) golden-ochre tiger/cloud brocade, left side (`u < 0.48`) pleated charcoal!
        pleat = 0.5 + 0.5 * np.cos(u * 48.0)
        och_rgb = np.where((v > 0.72)[..., None], c_tan[None, None, :], c_och[None, None, :] * (0.85 + 0.35 * mc[..., None]))
        chr_rgb = c_chr[None, None, :] * (0.82 + 0.24 * pleat[..., None])
        is_r = u >= 0.48
        alb = np.where(is_r[..., None], och_rgb, chr_rgb)
        rgh = np.where(is_r, 0.38, 0.58).astype(np.float32)
        met = np.where(is_r, 0.22 * mc, 0.0).astype(np.float32)
        hgt = np.where(is_r, 0.45 + 0.35 * ec, 0.35 + 0.25 * pleat).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    hk_pt.custom_pbr_fn = _r4_hakama_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_split_hakama", "Censor-Blade's Split Ochre-Brocade & Charcoal Hakama", "legs", legs_pts, legged=True)

    # 5. FEET & 6. BACK
    feet_ent = ep.compile_etno_piece(f"{pref}_ronin_boots", "Censor-Blade's Strapped Dark Leather Boots", "feet", list(boots(f"{pref}_bt", P("etno_walnut", 0.04, fabric="leather.polished"), p_char, top=0.34, cuff_paint=p_jet, ease_top=0.0092)))
    r4_cape_pts = lib.dorsal_cloth_cape(f"{pref}_drp", torso_ent, P("etno_ochre_gold", 0.04, panels=[PN(0.05, 0.95, "etno_p_maze", "etno_gold_24k", "etno_jet", 0.25)], fabric="cloth.brocade.damask"), z_hem=core.ANKLE + 0.06)
    r4_cape_pts[0].P[:, :, 1] += 0.016
    back_ent = ep.compile_etno_piece(f"{pref}_brocade_scarf", "Censor-Blade's Trailing Ochre-and-Charcoal Obi Sash", "back", r4_cape_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "ministries", "hold": {"R": "msh_eternian_katana", "L": "etno_censor_wakizashi_scabbard"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 5 (~55% OCHRE-GOLD): `prefect` (Ref #4 `f79687de` — Upturned Trigram Shoulder-Wings & Jade Bi Disc!)
# ===========================================================================================================

def build_rank5_magistrate_prefect(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r5"
    p_ochre = P("etno_imp_yellow", 0.04, fabric="cloth.silk.shot")
    p_cuir = P("etno_walnut", 0.04, fabric="leather.cuir_bouilli")
    p_brass = P("etno_brass", 0.02, fabric="metal.brass")
    p_teal = P("etno_diviner_teal", 0.05, fabric="cloth.silk")
    p_jade = P("etno_celadon", 0.02, fabric="ceramic.mask.porcelain")

    # 1. HEAD: High Topknot skewered with Celadon-Jade Hairpin!
    head_ent = ep.compile_etno_piece(f"{pref}_jade_pin_topknot", "Circuit Magistrate's Jade-Pinned Topknot", "head", build_sculpted_topknot_head(f"{pref}_tk", P("etno_obsidian", 0.04, fabric="fur.sable.sheared"), p_jade, jade_pin=True), covers_hair=True, covers_face=False)

    # 2. TORSO: Golden-Ochre Trigram Bell-Sleeve Robe + Upturned Square Trigram Shoulder-Wings + Celadon Jade Bi Disc!
    trunk = torso_tube(f"{pref}_robe", core.TOP - 0.014, core.WAIST - 0.052, 0.019, p_ochre, n=52, rows=22)
    slvs = lib.tapered_sleeves(f"{pref}_bellslv", p_ochre, end="wrist", ease=0.032, ease_end=0.0082)
    # Sculpt wide ceremonial bell-flare along mid-forearm (`rows 3..8`) while keeping wrist row tucked for Gate 7!
    for sp in slvs:
        R_s = sp.P.shape[0]
        for ri in range(2, R_s - 2):
            bell_w = math.sin(((ri - 1) / float(R_s - 3)) * math.pi)
            sp.P[ri, :, 2] -= 0.055 * bell_w

        def _bell_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            c_y = ep.lin_c("#e8b428")
            c_b = ep.lin_c("#26242a")
            c_br = ep.lin_c("#755236")
            bars = ep.trigram_bar_mask(u, v, 0.08, 0.92, 0.56, 0.88, 3, (False, True, False))
            cuff = v > 0.91
            alb = np.where((bars > 0.4)[..., None], c_b[None, None, :], np.where(cuff[..., None], c_br[None, None, :], c_y[None, None, :]))
            return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.42, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(bars > 0.4, 0.65, 0.40).astype(np.float32), "ao": np.full((sh_h, W), 0.95, np.float32)}

        sp.custom_pbr_fn = _bell_pbr

    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = lib.proud_collar_shawl(f"{pref}_yoke", 0.112, p_cuir, [trunk], drop=0.088)
    belt = lib.proud_waist_belt(f"{pref}_sash", core.WAIST - 0.038, core.WAIST + 0.026, P("etno_jet", 0.04, bands=[B("top", 0.15, 0.85, "etno_p_maze", "etno_brass", "etno_jet", 0.25)], fabric="cloth.silk.golden_cable"), host_parts=[trunk])

    # Upturned Square Trigram-Inlaid Shoulder-Wings (`LeftShoulder` / `RightShoulder`) + Brass Corner Rings (Ref #4!)
    wing_parts: List[Part] = []
    for side_nm, sgn_x in (("Left", 1.0), ("Right", -1.0)):
        a_j = J(side_nm + "Arm")
        Q_w = np.zeros((5, 7, 3), dtype=np.float64)
        for ri, xf in enumerate(np.linspace(0.0, 1.0, 5)):
            px = sgn_x * (abs(float(a_j[0])) - 0.035 + 0.135 * xf)
            pz = float(a_j[2]) + 0.032 + 0.036 * (xf ** 1.25)
            for cj, yf in enumerate(np.linspace(-0.078, 0.078, 7)):
                Q_w[ri, cj] = [px, float(a_j[1]) + yf, pz - 0.008 * ((yf / 0.078) ** 2)]
        w_pt = pf.solidify_plate_grid(f"{pref}_shwing_{side_nm[0]}", Q_w, p_cuir, ref_origin=a_j, thick=0.0050, rim_lip=0.0020, rigid_joint=side_nm + "Shoulder", role="pauldron", side=side_nm[0], no_conform=True)
        w_pt.paint = p_cuir

        def _wing_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            c_br = ep.lin_c("#5e4028")
            c_iv = ep.lin_c("#f0ebe0")
            c_gd = ep.lin_c("#d8a838")
            trig = ep.trigram_bar_mask(u, v, 0.10, 0.44, 0.16, 0.84, 3, (False, True, False))
            rim = (v < 0.08) | (v > 0.92) | (u < 0.04) | (u > 0.48) & (u < 0.52)
            alb = np.where((trig > 0.4)[..., None], c_iv[None, None, :], np.where(rim[..., None], c_gd[None, None, :], c_br[None, None, :]))
            met = np.where(rim, 0.88, 0.0).astype(np.float32)
            rgh = np.where(rim, 0.26, 0.48).astype(np.float32)
            hgt = np.where(trig > 0.4, 0.78, 0.42).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32)}

        w_pt.custom_pbr_fn = _wing_pbr
        wing_parts.append(w_pt)
        # Dangling brass coin-rings beneath outer wing edge
        for yc_off in (-0.045, 0.045):
            p_coin = np.array([sgn_x * (abs(float(a_j[0])) + 0.085), float(a_j[1]) + yc_off, float(a_j[2]) + 0.030], dtype=np.float64)
            wing_parts.append(rosette(f"{pref}_coin_{side_nm[0]}_{int(yc_off*100)}", p_coin, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), radius=0.014, paint=p_brass, n=12, thick=0.004, rigid_joint=side_nm + "Shoulder"))

    # 3D Celadon-Jade `Bi` Chest Disc seated on front sternum!
    surf_t = lib.dense_surface_pts([trunk])
    zc_bi = core.CHEST + 0.025
    zm_bi = (np.abs(surf_t[:, 2] - zc_bi) <= 0.020) & (np.abs(surf_t[:, 0]) <= 0.025) & (surf_t[:, 1] < 0.0)
    y_bi = float(surf_t[zm_bi, 1].min()) if zm_bi.any() else -0.145
    bi_disc = rosette(f"{pref}_jade_bi", np.array([0.0, y_bi - 0.005, zc_bi]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), radius=0.024, paint=p_jade, n=16, thick=0.007, rigid_joint="Spine2")
    bi_disc.no_conform = True

    torso_ent = ep.compile_etno_piece(f"{pref}_magistrate_wing_robe", "Magistrate's Trigram Shoulder-Wing & Ochre Bell-Robe", "torso", [trunk] + slvs + [yoke, belt, bi_disc] + wing_parts)

    # 3. GLOVES, 4. LEGS (Slate-Teal Diviner Front Apron + Indigo Trousers), 5. FEET, 6. BACK
    gloves_ent = ep.compile_etno_piece(f"{pref}_magistrate_cuffs", "Magistrate's Brass-Coin Ochre Cuffs", "gloves", list(full_gloves(f"{pref}_glv", p_cuir, P("etno_charcoal", 0.05, fabric="leather.buckskin"), f0=0.45, ease=0.013)))
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_apron", p_teal, P("etno_slate_indigo", 0.05, fabric="cloth.weave.twill"), z_bot=core.KNEE - 0.03, n_straps=8, with_tassets=False)
    ap_pt = legs_pts[-1]

    def _r5_apron_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_tl = ep.lin_c("#265862")
        c_hi = ep.lin_c("#8eb8b8")
        c_yl = ep.lin_c("#f0c02c")
        c_in = ep.lin_c("#1e293d")
        is_front = np.abs(u - 0.50) < 0.22
        stripes = is_front & ((np.abs(v - 0.84) < 0.022) | (np.abs(v - 0.91) < 0.022))
        talisman = (np.abs(u - 0.57) < 0.026) & (v > 0.25) & (v < 0.86)
        alb = np.where(talisman[..., None], c_yl[None, None, :], np.where(stripes[..., None], c_hi[None, None, :], np.where(is_front[..., None], c_tl[None, None, :], c_in[None, None, :])))
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.48, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(talisman, 0.72, 0.40).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    ap_pt.custom_pbr_fn = _r5_apron_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_diviner_apron_trousers", "Magistrate's Slate-Teal Diviner Apron & Indigo Breeches", "legs", legs_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_magistrate_shoes", "Magistrate's Bound Indigo Gaiters & Two-Tone Court Shoes", "feet", list(boots(f"{pref}_bt", P("etno_silver_grey", 0.04, fabric="leather.polished"), P("etno_slate_indigo", 0.06, fabric="cloth.weave.twill"), top=0.38, cuff_paint=p_cuir, ease_top=0.0092)))

    cape_pts = lib.dorsal_cloth_cape(f"{pref}_mantle", torso_ent, p_ochre, z_hem=core.KNEE - 0.08)
    cp_main = cape_pts[0]

    def _r5_cape_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_y = ep.lin_c("#ebb628")
        c_b = ep.lin_c("#26242c")
        t_l = ep.trigram_bar_mask(u, v, 0.08, 0.42, 0.58, 0.90, 3, (False, False, True))
        t_r = ep.trigram_bar_mask(u, v, 0.58, 0.92, 0.58, 0.90, 3, (True, False, False))
        is_b = (t_l + t_r) > 0.4
        alb = np.where(is_b[..., None], c_b[None, None, :], c_y[None, None, :])
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.42, np.float32), "metallic": np.where(is_b, 0.0, 0.12).astype(np.float32), "height": np.where(is_b, 0.65, 0.40).astype(np.float32), "ao": np.full((sh_h, W), 0.95, np.float32)}

    cp_main.custom_pbr_fn = _r5_cape_pbr
    back_ent = ep.compile_etno_piece(f"{pref}_trigram_mantle", "Magistrate's Ochre-Gold & Trigram Ceremonial Mantle", "back", cape_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "ministries", "hold": {"R": "etno_prefect_ritual_bell"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit
