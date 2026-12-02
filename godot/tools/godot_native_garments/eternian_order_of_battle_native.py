"""Eternian Order of Battle & State Officials — Complete Sumptuary Revamp (`eternian_order_of_battle_native.py`).

Implements the user's Eternian military & governmental sumptuary architecture:
  - Yellow / 24k Gold is the sacred mark of the True Heirs and their Eternal State:
    **the higher the rank and more elite the unit, the more yellow/gold is permitted (0% -> 100%!)**.
  - Retains existing civilian guilds (0% gold) and re-designates existing low-gold military tiers
    (`canal_gendarme`, `hayrant_soldier`, `farport_guard`, `valley_warden`, `warden`,
    `etn_rounded_tate_citadel_guard`) as **Low-Gold Auxiliary Mercenaries, Garrison Guards & Border Levies**.
  - Fixes `msh_eternian_naginata` (flipped 180° upright to `+Y` `[+0.83..+1.268m]` with `+Z` razor edge,
    shaft slimmed from `7.6-9.9cm` -> `~2.9cm`), `msh_eternian_yari` (shaft slimmed `7.8cm` -> `~2.96cm`),
    and `msh_eternian_porcelain_monk_spade` (shaft slimmed to `~2.94cm`, upright `28.4cm` shovel head)
    via `pieces/props/etn_fixed_{naginata,yari,monk_spade}.glb` + manifest `"props"` overrides
    (0 files touched in `core/charactermodels/`!).
  - Sculpts 10 Sumptuary-Graded M+F Outfits (`120` 1K PBR `.glb` + `.gshapes.bin` pieces, `etno_{m,f}_*`)
    + 10 Bespoke Eternian 1K PBR Hand Props matching all 10 uploaded reference designs under strict
    `0%` Red Law and `0.000` `Head` bone weight on non-`head` slots.
  - Preserves 100% of `etn_{m,f}_citadel_tate_*` and `etn_{m,f}_primarch_*` items in
    `out/eternian_manifest.json` with positive crowd shares summing to `1.000000` and
    `["eternian_primarch", 0.0]` strictly LAST!
"""
from __future__ import annotations

import copy
from decimal import Decimal, ROUND_HALF_UP
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import _eternian_oob_props_and_pbr as ep  # noqa: E402
import _eternian_oob_ranks_1_to_5 as r15  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, full_gloves, trousers  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import crown_band, brim  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402


# ===========================================================================================================
# RANK 6 (~65% SAFFRON-GOLD & BRASS): `archivist` (Ref #5 `4f96a3f0` — Kasa, Prayer Beads & Giant Scroll-Rack!)
# ===========================================================================================================

def build_rank6_scroll_inquisitor(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r6"
    p_saffron = P("etno_saffron_gold", 0.04, fabric="cloth.brocade.damask")
    p_cream = P("etno_cream", 0.05, fabric="cloth.silk.slub")
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")
    p_jet = P("etno_jet", 0.03, fabric="armor.lamellar.urushi")
    p_walnut = P("etno_walnut", 0.05, fabric="leather.cuir_bouilli")

    # 1. HEAD: Wide Flat Black-and-24k-Gold Geometric `Kasa` Hat + Dark Cowl + Skeletal Brass Half-Mask!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, _ = r15._sym_head_basis()
    bf = max(f_brow + 0.01, 0.62)
    cowl_dome = pf.forged_skull_bowl(f"{pref}_cowl", P("etno_walnut", 0.06, fabric="cloth.wool.fulled"), f_brow=bf, f_low=-0.09, ease=0.0155, rows=14, n=38, medial_comb=0.001)
    cowl_dome.paint = P("etno_walnut", 0.06, fabric="cloth.wool.fulled")

    # Flat geometric `kasa` cone (`r = 0.03 -> 0.255m` seated cleanly on brow/crown!)
    kasa_apex = a_s + up_u * ((f_crown + 0.085) * h_ab)
    kasa_rim_z = float(a_s[2]) + (bf + 0.045) * h_ab
    R_k, C_k = 7, 40
    angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
    Q_kasa = np.zeros((R_k, C_k, 3), dtype=np.float64)
    for ri in range(R_k):
        vf = ri / float(R_k - 1)
        rad_k = 0.006 + 0.252 * (vf ** 0.92)
        pz_k = float(kasa_apex[2]) * (1.0 - vf) + kasa_rim_z * vf
        for cj, an in enumerate(angs_k):
            Q_kasa[ri, cj] = [math.cos(an) * rad_k, float(a_s[1]) + math.sin(an) * rad_k * 1.04, pz_k]
    kasa_pt = pf.solidify_plate_grid(f"{pref}_kasa", Q_kasa, p_jet, ref_origin=a_s, thick=0.0045, rim_lip=0.0020, rigid_joint="Head", no_conform=True)
    kasa_pt.paint = p_jet

    def _kasa_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_blk = ep.lin_c("#181c22")
        c_gld = ep.lin_c("#ebc044")
        # Radial gold chevrons & golden rim + bold gold front brow triangle (`u ~ 0.375` or front sector)!
        chev = np.abs(((u * 8.0 + v * 0.65) % 1.0) - 0.5) < 0.055
        rim_g = (v > 0.88) | (v < 0.16)
        tri_front = (np.abs(u - 0.75) < 0.06 * v) & (v > 0.35)
        is_g = chev | rim_g | tri_front
        alb = np.where(is_g[..., None], c_gld[None, None, :], c_blk[None, None, :])
        rgh = np.where(is_g, 0.20, 0.18).astype(np.float32)
        met = np.where(is_g, 0.95, 0.02).astype(np.float32)
        hgt = np.where(is_g, 0.78, 0.40).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32)}

    kasa_pt.custom_pbr_fn = _kasa_pbr

    # Sculpted pale-brass skeletal lower half-mask (`Ref #5`!)
    Q_sk, hc = r15.build_outside_in_mask_grid(f_eyes - 0.01, -0.06, az_max=0.40 * math.pi, rows=12, cols=23, clearance=0.0185, nose_ridge=0.010, brow_ridge=0.002)
    sk_mask = pf.solidify_plate_grid(f"{pref}_skelmask", Q_sk, P("etno_cream", 0.03, fabric="ceramic.mask.porcelain"), ref_origin=hc, thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
    head_ent = ep.compile_etno_piece(f"{pref}_inquisitor_kasa", "Scroll-Inquisitor's Gold-Inlaid Kasa & Skeletal Mask", "head", [cowl_dome, kasa_pt, sk_mask], covers_hair=True, covers_face=True)

    # 2. TORSO: Saffron-Gold Asymmetric Monk-Official Robe + Cream Right Sleeve + Gold Lion Pauldron + 9 Giant Gold Prayer Beads!
    trunk = torso_tube(f"{pref}_robe", core.TOP - 0.013, core.WAIST - 0.052, 0.019, p_saffron, n=52, rows=22)

    def _r6_robe_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        mc, ec = ep.cloud_brocade_field(u, v, scale_u=4.5, scale_v=4.5)
        c_saf = ep.lin_c("#dfa528")
        c_gld = ep.lin_c("#f5d264")
        c_crm = ep.lin_c("#dcd2ba")
        c_brn = ep.lin_c("#47362a")
        # Cream under-tunic visible on upper-right chest (`0.58 < u < 0.86, v < 0.45`), dark brown collar band, saffron-gold brocade main body!
        in_cream = (u > 0.58) & (u < 0.86) & (v < 0.44 * (1.0 - (u - 0.58) / 0.35))
        in_lapel = np.abs(u - (0.58 - 0.22 * v)) < 0.032
        saf_rgb = c_saf[None, None, :] * (1.0 - 0.45 * mc[..., None]) + c_gld[None, None, :] * (0.45 * mc[..., None])
        alb = np.where(in_lapel[..., None], c_brn[None, None, :], np.where(in_cream[..., None], c_crm[None, None, :], saf_rgb))
        rgh = np.where(in_cream, 0.62, 0.36).astype(np.float32)
        met = np.where(in_cream | in_lapel, 0.0, 0.25 * mc).astype(np.float32)
        hgt = np.where(in_lapel, 0.68, 0.42 + 0.32 * ec).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    trunk.custom_pbr_fn = _r6_robe_pbr
    a_l, e_l, h_l = J("LeftArm"), J("LeftForeArm"), J("LeftHand")
    slv_l = limb_tube(f"{pref}_slv_L", None, None, 0.025, p_saffron, n=24, rows=11, ease_end=0.0080, start_back=0.052, path=[a_l, e_l, e_l + (h_l - e_l) * 0.85], bvh=core.BVH_A, rmax=0.135, role="sleeve", side="L")
    a_r, e_r, h_r = J("RightArm"), J("RightForeArm"), J("RightHand")
    slv_r = limb_tube(f"{pref}_slv_R", None, None, 0.016, p_cream, n=24, rows=11, ease_end=0.0078, start_back=0.052, path=[a_r, e_r, e_r + (h_r - e_r) * 0.85], bvh=core.BVH_A, rmax=0.130, role="sleeve", side="R")
    slvs = [slv_l, slv_r]
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    cowl_yoke = lib.proud_collar_shawl(f"{pref}_yoke", 0.108, p_walnut, [trunk], drop=0.086)
    belt = lib.proud_waist_belt(f"{pref}_belt", core.WAIST - 0.040, core.WAIST + 0.026, p_walnut, host_parts=[trunk])
    # Sculpted 24k-Gold Lion/Cloud Pauldron on Right Shoulder ONLY (`sides=(R,)`, Ref #5!)
    r_pauld = pf.forged_pauldrons(f"{pref}_lion_pauld", p_gold, trim_paint=p_gold, sides=(R,), lames=3, haute_piece=True)
    # 9 Oversized 3D Gleaming 24k-Gold Prayer Beads (`juzu`) draped around `cowl_yoke`!
    beads: List[Part] = []
    yk_ring = cowl_yoke.P[min(6, cowl_yoke.P.shape[0] - 1)]
    front_cols = np.nonzero(yk_ring[:, 1] < 0.01)[0]
    if len(front_cols) >= 9:
        front_cols = front_cols[np.argsort(yk_ring[front_cols, 0])]
        for bi_k, ci_v in enumerate(np.linspace(1, len(front_cols) - 2, 9, dtype=int)):
            pb = yk_ring[front_cols[ci_v]].copy()
            pb[2] = min(float(pb[2]), float(core.TOP) - 0.028)
            n_b = np.array([pb[0] * 0.4, -1.0, 0.15], dtype=np.float64)
            n_b /= np.linalg.norm(n_b)
            bd = lib.capped_tube(f"{pref}_bead_{bi_k}", [pb - n_b * 0.002 + np.array([0, 0, 0.017]), pb + n_b * 0.012 - np.array([0, 0, 0.017])], 0.019, 0.019, p_gold, n=12, rigid_joint="Spine2")
            bd.no_conform = True
            beads.append(bd)
    # Waist scroll-jar & tally-lantern cylinder on front-left belt (`Ref #5`)
    b_mid = belt.P[belt.P.shape[0] // 2]
    fl_i = int(np.argmin(np.linalg.norm(b_mid[:, :2] - np.array([0.075, -0.12]), axis=1)))
    p_jar = b_mid[fl_i]
    jar = lib.capped_tube(f"{pref}_waist_jar", [p_jar + np.array([0, -0.018, 0.01]), p_jar + np.array([0, -0.022, -0.095])], 0.024, 0.022, P("etno_celadon", 0.03, fabric="ceramic.mask.porcelain"), n=12, rigid_joint="Hips")
    jar.no_conform = True

    torso_ent = ep.compile_etno_piece(f"{pref}_inquisitor_robe", "Scroll-Inquisitor's Saffron-Gold Robe, Lion Pauldron & Gold Beads", "torso", [trunk] + slvs + [cowl_yoke, belt, jar] + r_pauld + beads)

    # 3. GLOVES, 4. LEGS, 5. FEET
    gloves_ent = ep.compile_etno_piece(f"{pref}_inquisitor_bracers", "Scroll-Inquisitor's Gold-Laced Leather Bracers", "gloves", list(full_gloves(f"{pref}_glv", P("etno_walnut", 0.04, bands=[B("top", 0.1, 0.9, "etno_p_maze", "etno_gold_24k", "etno_walnut", 0.3)], fabric="leather.cuir_bouilli"), P("etno_cream", 0.05, fabric="leather.buckskin"), f0=0.26, ease=0.0135)))
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_skirt", p_saffron, P("etno_walnut", 0.06, fabric="cloth.wool.fulled"), z_bot=core.ANKLE + 0.10, n_straps=10, with_tassets=False)
    sk_m = legs_pts[-1]

    def _r6_skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        mc, ec = ep.cloud_brocade_field(u, v, scale_u=3.0, scale_v=3.5)
        c_sf = ep.lin_c("#d89e28")
        c_dk = ep.lin_c("#261f1a")
        in_gap = np.abs(u - 0.50) < (0.06 + 0.10 * v)
        saf = c_sf[None, None, :] * (0.84 + 0.32 * mc[..., None])
        alb = np.where(in_gap[..., None], c_dk[None, None, :], saf)
        return {"albedo_lin": alb, "roughness": np.where(in_gap, 0.65, 0.38).astype(np.float32), "metallic": np.where(in_gap, 0.0, 0.22 * mc).astype(np.float32), "height": np.where(in_gap, 0.30, 0.45 + 0.35 * ec).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    sk_m.custom_pbr_fn = _r6_skirt_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_inquisitor_robeskirt", "Scroll-Inquisitor's Saffron Wave-Brocade Split Robe-Skirt", "legs", legs_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_inquisitor_boots", "Scroll-Inquisitor's Oiled Road Boots", "feet", list(boots(f"{pref}_bt", p_walnut, P("etno_jet", 0.05, fabric="leather.cuir_bouilli"), top=0.36, cuff_paint=p_gold, ease_top=0.0092)))

    # 6. BACK: Signature Ref #5 Giant Horizontal Dorsal Scroll-Rack (Twin 56cm Imperial Census Scrolls!)
    pad, oc = lib.dorsal_pack_pad(f"{pref}_scrollrack", torso_ent, p_walnut, w_pad=0.18, h_pad=0.20, z_center=core.CHEST + 0.025)
    scroll_pts: List[Part] = [pad]
    for si_k, (dz_sc, dy_sc, r_sc, hw_sc) in enumerate(((0.065, 0.032, 0.048, 0.275), (-0.025, 0.036, 0.042, 0.245))):
        p_l = np.array([-hw_sc, float(oc[1]) + dy_sc, float(oc[2]) + dz_sc - 0.015], dtype=np.float64)
        p_m = np.array([0.0, float(oc[1]) + dy_sc + 0.008, float(oc[2]) + dz_sc], dtype=np.float64)
        p_r = np.array([hw_sc, float(oc[1]) + dy_sc, float(oc[2]) + dz_sc + 0.015], dtype=np.float64)
        sc_body = lib.capped_tube(f"{pref}_scroll_{si_k}", [p_l, p_m, p_r], r_sc, r_sc, p_cream, n=16, rigid_joint="Spine2")
        sc_body.no_conform = True
        # Gold roller caps at both ends + dark-celadon lashing straps
        for tag_e, pe, dir_x in (("L", p_l, -1.0), ("R", p_r, 1.0)):
            roller = lib.capped_tube(f"{pref}_roller_{si_k}_{tag_e}", [pe - np.array([dir_x * 0.01, 0, 0]), pe + np.array([dir_x * 0.042, 0, 0])], r_sc * 0.52, r_sc * 0.42, p_gold, n=12, rigid_joint="Spine2")
            strap_r = lib.capped_tube(f"{pref}_strap_{si_k}_{tag_e}", [pe - np.array([dir_x * 0.075, 0, 0]), pe - np.array([dir_x * 0.045, 0, 0])], r_sc + 0.004, r_sc + 0.004, p_walnut, n=14, rigid_joint="Spine2")
            roller.no_conform = True
            strap_r.no_conform = True
            scroll_pts.extend([roller, strap_r])
        scroll_pts.append(sc_body)
    back_ent = ep.compile_etno_piece(f"{pref}_giant_scroll_rack", "Scroll-Inquisitor's Twin Imperial Census Scroll-Rack", "back", scroll_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "ministries", "hold": {"R": "etno_khakkhara_ring_staff", "L": "etno_celadon_censor_lantern"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 7 (~75% 24K GOLD PLATE + OCHRE CLOAK): `heir_sentinel` (Ref #9 `ae8bc9a5` — Disc-Helm & Fixed Naginata!)
# ===========================================================================================================

def build_rank7_tech_sentinel(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r7"
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")
    p_gun = P("etno_gunmetal", 0.03, fabric="metal.steel.brushed")
    p_ochre = P("etno_ochre_gold", 0.04, fabric="cloth.wool.fulled")
    p_indigo = P("etno_slate_indigo", 0.05, fabric="cloth.weave.twill")

    # 1. HEAD: Flat Rectangular-Beveled Gunmetal/Basalt Disc-Helm + Cyber-Visor with Glowing Cyan Optic Slit!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, _ = r15._sym_head_basis()
    bf = max(f_brow + 0.01, 0.62)
    inner_skull = pf.forged_skull_bowl(f"{pref}_cybercranium", p_gun, f_brow=bf, f_low=-0.09, ease=0.014, rows=12, n=36, medial_comb=0.001)
    Q_vis, hc = r15.build_outside_in_mask_grid(bf + 0.02, -0.06, az_max=0.45 * math.pi, rows=14, cols=25, clearance=0.0180, nose_ridge=0.004, brow_ridge=0.003)
    vis_pt = pf.solidify_plate_grid(f"{pref}_cybervisor", Q_vis, P("etno_obsidian", 0.02, fabric="metal.steel"), ref_origin=hc, thick=0.0040, rim_lip=0.0015, rigid_joint="Head", no_conform=True)

    def _r7_visor_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_obs = ep.lin_c("#12151c")
        c_cyn = ep.lin_c("#44ecff")
        # Crisp glowing cyan cybernetic smile/chevron optic slits across outer face (`u < 0.50`, `v ~ 0.28`)!
        du = np.abs(u - 0.25)
        slit = (u < 0.48) & (du > 0.015) & (du < 0.13) & (np.abs(v - (0.30 - 0.18 * du)) < 0.026)
        alb = np.where(slit[..., None], c_cyn[None, None, :], c_obs[None, None, :])
        em = np.where(slit[..., None], c_cyn[None, None, :] * 2.8, 0.0).astype(np.float32)
        return {"albedo_lin": alb, "roughness": np.where(slit, 0.12, 0.26).astype(np.float32), "metallic": np.where(slit, 0.0, 0.88).astype(np.float32), "height": np.where(slit, 0.30, 0.55).astype(np.float32), "ao": np.ones((sh_h, W), np.float32), "emissive_lin": em}

    vis_pt.custom_pbr_fn = _r7_visor_pbr

    # Monolithic Flat Beveled Gunmetal Disc-Slab (`36cm wide x 33cm deep x 6.8cm thick`, Ref #9 iconic silhouette!)
    z_disc_lo = float(a_s[2]) + (bf + 0.03) * h_ab
    z_disc_hi = z_disc_lo + 0.068
    R_d, C_d = 6, 40
    angs_d = np.linspace(0.0, 2.0 * math.pi, C_d, endpoint=False)
    Q_disc = np.zeros((R_d, C_d, 3), dtype=np.float64)
    for ri, (zf, r_mul) in enumerate(((0.0, 0.04), (0.05, 0.94), (0.15, 1.00), (0.85, 1.00), (0.95, 0.94), (1.0, 0.04))):
        pz_d = z_disc_lo + (z_disc_hi - z_disc_lo) * zf
        for cj, an in enumerate(angs_d):
            ca, sa = math.cos(an), math.sin(an)
            # Squared-disc bevel matching Ref #9's thick monolithic cylinder/tablet hat!
            rx = math.copysign(abs(ca) ** 0.72, ca) * 0.182 * r_mul
            ry = math.copysign(abs(sa) ** 0.72, sa) * 0.168 * r_mul
            Q_disc[ri, cj] = [rx, float(a_s[1]) + ry, pz_d]
    disc_pt = Part(f"{pref}_dischelm", Q_disc, True, ["body"] * R_d, P("etno_gunmetal", 0.03, bands=[B("bottom", 0.35, 0.65, "etno_p_maze", "etno_silver_grey", "etno_gunmetal", 0.22)], fabric="metal.steel.hammered"), rigid_joint="Head")
    disc_pt.no_conform = True
    head_ent = ep.compile_etno_piece(f"{pref}_sentinel_dischelm", "Sanctum Tech-Sentinel's Monolithic Disc-Helm & Cyan Visor", "head", [inner_skull, vis_pt, disc_pt], covers_hair=True, covers_face=True)

    # 2. TORSO: Sculpted 24k-Gold Segmented Abdominal/Chest Armor + Ochre Cowl + Chest-Holstered Sanctum Sidearm!
    cuir, ov_fn = pf.forged_cuirass(f"{pref}_chassis", p_gold, trim_paint=p_gun, style="ancient_hex", z_top=core.TOP - 0.014, z_bot=core.WAIST - 0.048, ease=0.022, plackart=True)
    slvs = lib.tapered_sleeves(f"{pref}_slv", p_gun, end="wrist", ease=0.013, ease_end=0.0076)
    lib.pre_expand_trunk_for_sleeves(cuir, slvs)
    ochre_cowl = lib.proud_collar_shawl(f"{pref}_ochre_cowl", 0.112, p_ochre, [cuir], drop=0.072, clearance=0.0085)
    strap = lib.proud_sash_baldric(f"{pref}_holster_strap", p_gun, host_parts=[cuir], width=0.044)
    belt = lib.proud_waist_belt(f"{pref}_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_gold, host_parts=[cuir, strap])
    # Angled Chest-Holstered Sanctum Sidearm (`Ref #9`!) + Golden Hip Utility Pouch
    holster = r15.build_front_sternum_plaque(f"{pref}_chest_pistol", cuir, core.CHEST - 0.015, 0.045, 0.055, 0.014, p_gun, clearance=0.012)
    torso_ent = ep.compile_etno_piece(f"{pref}_sentinel_gold_chassis", "Tech-Sentinel's 24k-Gold Segmented Armor & Sidearm Rig", "torso", [cuir] + slvs + ov_fn(cuir) + [ochre_cowl, strap, belt, holster])

    # 3. GLOVES, 4. LEGS, 5. FEET, 6. BACK (Sweeping Imperial Ochre-Yellow Cloak!)
    gloves_ent = ep.compile_etno_piece(f"{pref}_sentinel_cyberhands", "Tech-Sentinel's Gunmetal & Gold Cyber-Gauntlets", "gloves", pf.forged_plate_gauntlets(f"{pref}_glv", p_gun, p_gold, couter=True, f0=0.38))
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_skirt", p_indigo, p_gun, metal_trim_paint=p_gold, z_bot=core.KNEE - 0.05, n_straps=12, with_tassets=True, tasset_paint=p_ochre)
    legs_ent = ep.compile_etno_piece(f"{pref}_sentinel_skirt", "Tech-Sentinel's Slate-Indigo Skirt & Ochre Tassets", "legs", legs_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_sentinel_cyberboots", "Tech-Sentinel's Gunmetal & 24k-Gold Cyber-Greaves", "feet", pf.forged_greaves_and_sabatons(f"{pref}_grv", p_gun, trim_paint=p_gold, boot_leather_paint=p_gun, poleyn=True, sabatons=True))
    r7_cape_pts = lib.dorsal_cloth_cape(f"{pref}_cloak", torso_ent, P("etno_ochre_gold", 0.04, panels=[PN(0.04, 0.96, "etno_p_maze_rank", "etno_gold_24k", "etno_ochre_gold", 0.14)], fabric="cloth.wool.fulled"), z_hem=core.ANKLE + 0.12)
    for _ri_c7 in range(r7_cape_pts[0].P.shape[0]):
        r7_cape_pts[0].P[_ri_c7, :, 1] += 0.007 + 0.022 * (_ri_c7 / float(max(r7_cape_pts[0].P.shape[0] - 1, 1)))
    back_ent = ep.compile_etno_piece(f"{pref}_sentinel_ochre_cloak", "Tech-Sentinel's Sweeping Imperial Ochre-Yellow Cloak", "back", r7_cape_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "sanctum", "type": "important_npc",
        "hold": {"R": "msh_eternian_naginata", "L": "etno_tech_sentinel_buckler"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 8 (~85% HAMMERED 24K GOLD & OCHRE SHROUD): `withdrawn_proxy` (Ref #3 `2f27496c` — Split Mask & Stele!)
# ===========================================================================================================

def build_rank8_masked_proxy(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r8"
    p_ochre = P("etno_mustard_ochre", 0.05, fabric="cloth.linen.sea")
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")
    p_obs = P("etno_obsidian", 0.02, fabric="cloth.velvet")
    p_jet = P("etno_jet", 0.04, fabric="cloth.silk")
    p_rope = P("etno_ash_grey", 0.06, fabric="cloth.silk.golden_cable")

    # 1. HEAD: Hammered 24k-Gold & Matte-Obsidian Vertical-Split Visage Mask + Mustard-Ochre Cowl + 9 Grey Rope-Spheres!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, _ = r15._sym_head_basis()
    bf = max(f_brow + 0.03, 0.64)
    # Draped mustard-ochre outer hood-cowl enveloping top, sides, and back of head (`Ref #3`)
    hood_dome = pf.forged_skull_bowl(f"{pref}_cowlhood", p_ochre, f_brow=bf + 0.03, f_low=-0.10, ease=0.025, rows=16, n=42, medial_comb=0.002)
    hood_dome.paint = p_ochre

    def _r8_cowl_linen_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_och = ep.lin_c("#aa8834")
        c_gry = ep.lin_c("#585a62")
        rim_lines = (v < 0.14) & ((np.abs(v - 0.05) < 0.014) | (np.abs(v - 0.10) < 0.014))
        weave = 0.5 + 0.5 * np.sin(u * 110.0) * np.cos(v * 110.0)
        alb = np.where(rim_lines[..., None], c_gry[None, None, :], c_och[None, None, :] * (0.92 + 0.14 * weave[..., None]))
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.74, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(rim_lines, 0.64, 0.42 + 0.14 * weave).astype(np.float32), "ao": np.full((sh_h, W), 0.95, np.float32)}

    hood_dome.custom_pbr_fn = _r8_cowl_linen_pbr

    # Sculpted full-face visage (`outside-in` raycast) with custom 1K Hammered 24k-Gold + Matte-Obsidian Split PBR!
    Q_vm, hc = r15.build_outside_in_mask_grid(bf + 0.03, -0.07, az_max=0.45 * math.pi, rows=18, cols=29, clearance=0.0185, nose_ridge=0.014, brow_ridge=0.007)
    visage = pf.solidify_plate_grid(f"{pref}_split_mask", Q_vm, p_gold, ref_origin=hc, thick=0.0040, rim_lip=0.0014, rigid_joint="Head", no_conform=True)

    def _r8_split_mask_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Outer face occupies `u in [0.0, 0.50]` (`u = 0.25` is sagittal midline!)
        ham = ep.hammered_metal_field(u * 2.0, v, freq=22.0)
        c_gld = ep.lin_c("#f2c644")
        c_ghi = ep.lin_c("#fae38c")
        c_obs = ep.lin_c("#08090d")
        du = np.abs(u - 0.25)
        # Signature Ref #3 vertical black stripe bisecting forehead & nose (`du < 0.024`), widening over lips/chin (`v > 0.66, du < 0.052`),
        # plus matte-black upper forehead arch (`v < 0.13`) and lateral temple borders (`du > 0.175`)!
        mid_blk = (du < 0.023) | ((v > 0.65) & (du < (0.023 + 0.055 * np.clip((v - 0.65) / 0.15, 0.0, 1.0))))
        frame_blk = (v < 0.12) | (du > 0.172) | (u >= 0.50)
        eye_hole = (u < 0.50) & (np.hypot((du - 0.082) / 0.038, (v - 0.37) / 0.052) < 1.0)
        is_blk = mid_blk | frame_blk | eye_hole
        g_rgb = c_gld[None, None, :] * (0.76 + 0.34 * ham[..., None]) + c_ghi[None, None, :] * (0.14 * ham[..., None])
        alb = np.where(is_blk[..., None], c_obs[None, None, :], g_rgb)
        rgh = np.where(eye_hole, 0.08, np.where(is_blk, 0.82, 0.17 + 0.08 * (1.0 - ham))).astype(np.float32)
        met = np.where(is_blk, 0.02, 0.97).astype(np.float32)
        hgt = np.where(eye_hole, 0.08, np.where(is_blk, 0.34, 0.52 + 0.42 * ham)).astype(np.float32)
        ao = np.where(eye_hole, 0.35, 0.96).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.8}

    visage.custom_pbr_fn = _r8_split_mask_pbr

    # Collar of 9 Sculpted 3D Knotted Ash-Grey Silk Rope-Spheres framing the lower mask jaw (`Ref #3`!)
    rope_balls: List[Part] = []
    for k_rb, ang_rb in enumerate(np.linspace(-0.56 * math.pi, 0.56 * math.pi, 9)):
        u_jaw = abs(ang_rb) / (0.56 * math.pi)
        z_rb = float(a_s[2]) + (-0.075 + 0.17 * (u_jaw ** 1.25)) * h_ab
        rad_rb = 0.098 + 0.018 * (1.0 - u_jaw)
        p_rb = np.array([math.sin(ang_rb) * rad_rb, float(a_s[1]) - math.cos(ang_rb) * (rad_rb + 0.016), z_rb], dtype=np.float64)
        rb_pt = lib.capped_tube(f"{pref}_ropeball_{k_rb}", [p_rb + np.array([0, 0, 0.022]), p_rb - np.array([0, 0, 0.022])], 0.024, 0.024, p_rope, n=12, rigid_joint="Head")
        rb_pt.no_conform = True
        rope_balls.append(rb_pt)

    head_ent = ep.compile_etno_piece(f"{pref}_split_gold_mask", "Proxy's Hammered 24k-Gold & Obsidian Split Mask & Rope-Sphere Cowl", "head", [hood_dome, visage] + rope_balls, covers_hair=True, covers_face=True)

    # 2. TORSO: Mustard-Ochre Geometric Poncho-Vestment + Monolithic Matte-Obsidian Rectangular Chest-Stele (`Ref #3`!)
    trunk = torso_tube(f"{pref}_vestment", core.TOP - 0.013, core.WAIST - 0.055, 0.024, p_ochre, n=52, rows=22)

    def _r8_vest_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_och = ep.lin_c("#aa8834")
        c_gry = ep.lin_c("#585a62")
        # Subtle woven grey geometric triple-line framing flanks (`u ~ 0.36` and `u ~ 0.64`) like Ref #3!
        du_l = np.minimum(np.abs(u - 0.35), np.abs(u - 0.65))
        lines = (np.abs(du_l - 0.00) < 0.005) | (np.abs(du_l - 0.016) < 0.005) | (np.abs(du_l - 0.032) < 0.005)
        weave = 0.5 + 0.5 * np.sin(u * 120.0) * np.cos(v * 120.0)
        alb = np.where(lines[..., None], c_gry[None, None, :], c_och[None, None, :] * (0.92 + 0.14 * weave[..., None]))
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.72, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(lines, 0.64, 0.42 + 0.14 * weave).astype(np.float32), "ao": np.full((sh_h, W), 0.95, np.float32)}

    trunk.custom_pbr_fn = _r8_vest_pbr
    slvs = lib.tapered_sleeves(f"{pref}_slv", P("etno_mustard_ochre", 0.05, bands=[B("bottom", 0.0, 0.18, "etno_p_maze", "etno_ash_grey", "etno_mustard_ochre", 0.22)], fabric="cloth.linen.sea"), end="wrist", ease=0.028, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = lib.proud_collar_shawl(f"{pref}_shawl", 0.108, p_ochre, [trunk], drop=0.072)
    # Monolithic Matte-Obsidian Rectangular Chest-Stele (`14cm wide x 21cm tall` void slab cleanly below collar on sternum!)
    stele = r15.build_front_sternum_plaque(f"{pref}_obsidian_stele", trunk, core.CHEST - 0.048, 0.070, 0.105, 0.007, p_obs, clearance=0.015)
    torso_ent = ep.compile_etno_piece(f"{pref}_stele_vestment", "Proxy's Ochre Vestment & Monolithic Obsidian Chest-Stele", "torso", [trunk] + slvs + [shawl, stele])

    # 3. GLOVES, 4. LEGS (Ochre-Gold over Deep Charcoal-Indigo Court Robes — 0% Red!), 5. FEET, 6. BACK
    gloves_ent = ep.compile_etno_piece(f"{pref}_proxy_cuffs", "Proxy's Charcoal Silk Cuffs & Kidskin Gloves", "gloves", list(full_gloves(f"{pref}_glv", p_jet, p_obs, f0=0.42, ease=0.013)))
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_robeskirt", p_ochre, p_jet, z_bot=core.ANKLE + 0.06, n_straps=12, with_tassets=False)
    sk_p = legs_pts[-1]

    def _r8_skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_och = ep.lin_c("#a98734")
        c_drk = ep.lin_c("#161924")
        # Diagonal swept ochre over-drape (`v < 0.52 + 0.28 * sin(u*2pi)`) over deep charcoal-indigo court skirt!
        over = v < (0.52 + 0.24 * np.cos((u - 0.35) * 2.0 * math.pi))
        alb = np.where(over[..., None], c_och[None, None, :], c_drk[None, None, :])
        return {"albedo_lin": alb, "roughness": np.where(over, 0.70, 0.52).astype(np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(over, 0.62, 0.36).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    sk_p.custom_pbr_fn = _r8_skirt_pbr
    legs_ent = ep.compile_etno_piece(f"{pref}_proxy_robeskirt", "Proxy's Draped Ochre & Charcoal-Indigo Court Skirt", "legs", legs_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_proxy_boots", "Proxy's Obsidian-and-Gold Sanctum Boots", "feet", list(boots(f"{pref}_bt", p_obs, p_jet, top=0.35, cuff_paint=p_gold, ease_top=0.0092)))
    shroud_pts = lib.dorsal_cloth_cape(f"{pref}_shroud", torso_ent, p_ochre, z_hem=core.ANKLE + 0.10)
    for _ri_sh in range(shroud_pts[0].P.shape[0]):
        shroud_pts[0].P[_ri_sh, :, 1] += 0.015 + 0.026 * (_ri_sh / float(max(shroud_pts[0].P.shape[0] - 1, 1)))
    shroud_pts[0].custom_pbr_fn = _r8_vest_pbr
    back_ent = ep.compile_etno_piece(f"{pref}_proxy_shroud", "Proxy's Geometric Mustard-Ochre Dorsal Shroud", "back", shroud_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "sanctum", "type": "important_npc", "hold": {},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 9A (~95% FULL IMPERIAL YELLOW & 24K GOLD): `heir_golden_yoroi_paladin` (Ref #1 `b544dd5f`!)
# ===========================================================================================================

def build_rank9a_golden_yoroi_paladin(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r9a"
    p_imp_lac = P("etno_imp_yellow", 0.02, fabric="armor.lamellar.urushi")
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")
    p_ivory = P("etno_ivory", 0.04, fabric="cloth.silk")
    p_emerald = P("etno_emerald", 0.02, fabric="beads.glass")

    # 1. HEAD: Imperial-Yellow & 24k-Gold Kabuto Helm + Twin Kuwagata Horns + Emerald Brow Jewel + Golden Menpo!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, _ = r15._sym_head_basis()
    bf = max(f_brow + 0.01, 0.62)
    h_pts = pf.forged_galea(f"{pref}_kabuto", p_imp_lac, p_gold, visor_style="praetorian_mask", visor_paint=p_gold, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=bf)
    # Twin Sweeping 24k-Gold `Kuwagata` Antler-Crescents + Faceted Emerald-Jade Forehead Jewel!
    brow_c = a_s + up_u * ((bf + 0.07) * h_ab) + fwd * 0.105
    for sgn_k, tag_k in ((-1.0, "L"), (1.0, "R")):
        k_pts = [
            brow_c + rgt * (sgn_k * 0.014),
            brow_c + rgt * (sgn_k * 0.068) + up_u * 0.055 + fwd * 0.008,
            brow_c + rgt * (sgn_k * 0.105) + up_u * 0.125 + fwd * 0.012,
        ]
        kw = lib.capped_tube(f"{pref}_kuwagata_{tag_k}", k_pts, 0.014, 0.003, p_gold, n=8, rigid_joint="Head")
        kw.no_conform = True
        h_pts.append(kw)
    h_pts.append(rosette(f"{pref}_brow_emerald", brow_c + fwd * 0.008, fwd, rgt, radius=0.015, paint=p_emerald, n=12, thick=0.008, rigid_joint="Head"))
    head_ent = ep.compile_etno_piece(f"{pref}_golden_kabuto", "True-Heir Imperial Golden O-Yoroi Kabuto & Emerald Crest", "head", h_pts, covers_hair=True, covers_face=True)

    # 2. TORSO: Mirror-Gloss Imperial-Yellow & 24k-Gold O-Yoroi Cuirass + Emerald Throat Jewel + Multi-Lame Sode + White Silk Obi!
    cuir, ov_fn = pf.forged_cuirass(f"{pref}_yoroi_do", p_imp_lac, trim_paint=p_gold, style="talia_plate", z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.023, plackart=False)

    def _r9a_do_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        mc, ec = ep.cloud_brocade_field(u, v, scale_u=6.0, scale_v=5.0)
        c_yl = ep.lin_c("#f2c224")
        c_gd = ep.lin_c("#f5ce52")
        # Mirror-gloss imperial yellow urushi chest (`v < 0.56`) + embossed 24k-gold dragon/cloud waist-band (`0.56 <= v <= 0.78`)!
        gold_band = ((v >= 0.54) & (v <= 0.78)) | (v < 0.12) | (v > 0.90)
        alb = np.where(gold_band[..., None], c_gd[None, None, :] * (0.82 + 0.28 * mc[..., None]), c_yl[None, None, :])
        rgh = np.where(gold_band, 0.20, 0.15).astype(np.float32)
        met = np.where(gold_band, 0.96, 0.18).astype(np.float32)
        hgt = np.where(gold_band, 0.55 + 0.38 * ec, 0.45).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.96, np.float32)}

    cuir.custom_pbr_fn = _r9a_do_pbr
    slvs = lib.tapered_sleeves(f"{pref}_slv", P("etno_gold_24k", 0.04, fabric="cloth.brocade.damask"), end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cuir, slvs)
    gorg_pts = pf.forged_gorget(f"{pref}_nodowa", p_gold, p_gold, [cuir], width=0.114, drop=0.084, v_point=True)
    # Clamp stand_collar strictly below `core.TOP - 0.012`
    for gp_i in gorg_pts:
        gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
    # Signature Ref #1 Faceted Emerald-Jade Teardrop Jewel at the throat!
    surf_c = lib.dense_surface_pts([cuir])
    zc_em = core.TOP - 0.068
    zm_em = (np.abs(surf_c[:, 2] - zc_em) <= 0.020) & (np.abs(surf_c[:, 0]) <= 0.022) & (surf_c[:, 1] < 0.0)
    y_em = float(surf_c[zm_em, 1].min()) if zm_em.any() else -0.138
    em_jewel = lib.capped_tube(f"{pref}_throat_emerald", [np.array([0.0, y_em - 0.012, zc_em + 0.014]), np.array([0.0, y_em - 0.015, zc_em - 0.016])], 0.010, 0.015, p_emerald, n=12, rigid_joint="Spine2")
    em_jewel.no_conform = True

    # Multi-lame Golden `O-Sode` Shoulder Shields + Crisp Ivory-White Knotted Silk Waist-Obi (`Ref #1`!)
    sode = pf.forged_pauldrons(f"{pref}_osode", p_imp_lac, trim_paint=p_gold, lames=5, haute_piece=True)
    white_obi = lib.proud_waist_belt(f"{pref}_white_obi", core.WAIST - 0.036, core.WAIST + 0.028, p_ivory, host_parts=[cuir])
    obi_knot = r15.build_front_sternum_plaque(f"{pref}_obi_knot", white_obi, core.WAIST - 0.004, 0.068, 0.024, 0.012, p_ivory, clearance=0.008)
    torso_ent = ep.compile_etno_piece(f"{pref}_golden_yoroi_do", "Paladin's Imperial Golden O-Yoroi Cuirass, Emerald & White Obi", "torso", [cuir] + slvs + gorg_pts + [em_jewel, white_obi, obi_knot] + sode)

    # 3. GLOVES: Golden Kote Vambraces + Winged Elbow Couters
    gloves_ent = ep.compile_etno_piece(f"{pref}_golden_kote", "Paladin's Imperial Golden Kote & Winged Couters", "gloves", pf.forged_plate_gauntlets(f"{pref}_glv", p_imp_lac, p_gold, couter=True, f0=0.28))

    # 4. LEGS: Multi-Lame Golden Kusazuri Tassets over Golden Floral-Brocade Hakama!
    tr_pts = list(trousers(f"{pref}_hakama", P("etno_imp_yellow", 0.04, fabric="cloth.brocade.damask"), ease=0.016, ease_end=0.0078, bag=0.022, cuff=core.ANKLE + 0.024))
    for tp in tr_pts:
        def _r9a_brocade_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            mc, ec = ep.cloud_brocade_field(u, v, scale_u=9.0, scale_v=9.0)
            c_yl = ep.lin_c("#dca620")
            c_gd = ep.lin_c("#f6d664")
            c_iv = ep.lin_c("#f5eed6")
            c_cl = ep.lin_c("#7ec29e")
            # Rich golden silk base woven with 24k gold brocade clouds & delicate small blossom accents (`mc > 0.86`)!
            flr = (mc > 0.86) & (np.cos(v * 52.0) > 0.35)
            leaf = (mc > 0.72) & (mc <= 0.86) & (np.sin(u * 48.0) > 0.55)
            base_g = c_yl[None, None, :] * (1.0 - 0.55 * mc[..., None]) + c_gd[None, None, :] * (0.55 * mc[..., None])
            alb = np.where(flr[..., None], c_iv[None, None, :], np.where(leaf[..., None], c_cl[None, None, :], base_g))
            return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.32, np.float32), "metallic": np.where(flr, 0.12, 0.45 * mc + 0.15).astype(np.float32), "height": (0.42 + 0.38 * ec).astype(np.float32), "ao": np.full((sh_h, W), 0.95, np.float32)}
        tp.custom_pbr_fn = _r9a_brocade_pbr
    kusazuri = pf.forged_tassets(f"{pref}_kusazuri", p_imp_lac, trim_paint=p_gold, lames=5, ease=0.032)
    legs_ent = ep.compile_etno_piece(f"{pref}_golden_kusazuri_hakama", "Paladin's 5-Lame Golden Kusazuri & Floral-Gold Hakama", "legs", tr_pts + kusazuri, legged=True)

    # 5. FEET: Domed Golden Poleyns + Golden Suneate Shin-Greaves & Sabatons
    feet_ent = ep.compile_etno_piece(f"{pref}_golden_suneate", "Paladin's Golden Poleyns, Suneate Greaves & Sabatons", "feet", pf.forged_greaves_and_sabatons(f"{pref}_grv", p_imp_lac, trim_paint=p_gold, boot_leather_paint=p_gold, poleyn=True, sabatons=True))

    # 6. BACK: Long Flowing Ivory-White Silk Obi Streamers (`Ref #1`!)
    r9a_cape_pts = lib.dorsal_cloth_cape(f"{pref}_streamers", torso_ent, P("etno_ivory", 0.03, bands=[B("bottom", 0.0, 0.08, "etno_p_maze", "etno_gold_24k", "etno_ivory", 0.20)], fabric="cloth.silk"), z_hem=core.ANKLE + 0.14)
    for _ri_c9 in range(r9a_cape_pts[0].P.shape[0]):
        r9a_cape_pts[0].P[_ri_c9, :, 1] += 0.007 + 0.020 * (_ri_c9 / float(max(r9a_cape_pts[0].P.shape[0] - 1, 1)))
    back_ent = ep.compile_etno_piece(f"{pref}_ivory_silk_streamers", "Paladin's Trailing Ivory-White Silk Obi Streamers", "back", r9a_cape_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "sanctum", "caste": "true_heir", "type": "important_npc",
        "hold": {"R": "msh_eternian_katana", "L": "etno_paladin_gold_scabbard"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# RANK 9B (100% SUPREME TRUE-HEIR GOLD & LAPIS): `heir_juggernaut` (Ref #8 `641eb32c` — Sarcophagus Archon!)
# ===========================================================================================================

def build_rank9b_sarcophagus_archon(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    pref = f"etno_{s}_r9b"
    p_gold = P("etno_gold_24k", 0.02, fabric="metal.gold")
    p_lapis = P("etno_lapis", 0.03, fabric="ceramic.mask.porcelain")
    p_obs = P("etno_obsidian", 0.02, fabric="armor.lamellar.urushi")

    # 1. HEAD: Pharaonic Striped 24k-Gold & Lapis-Lazuli `Nemes` War-Helm + Barred Golden Visor + Lapis Beard-Stele!
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, f_crown, _ = r15._sym_head_basis()
    bf = max(f_brow + 0.01, 0.62)
    # Wide flared `Nemes` headcloth canopy (`R=14, C=40`)
    R_n, C_n = 14, 40
    angs_n = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
    Q_nem = np.zeros((R_n, C_n, 3), dtype=np.float64)
    for ri in range(R_n):
        vf = ri / float(R_n - 1)  # 0 = top crown -> 1 = flared shoulder-clearing nemes wings
        pz_n = float(a_s[2]) + (f_crown + 0.05 - 1.05 * vf) * h_ab
        cap_s = 0.06 if ri == 0 else 1.0
        wing_w = (0.105 + 0.075 * math.sin(min(vf * 1.15, 1.0) * math.pi)) * cap_s
        depth_y = (0.110 + 0.022 * (1.0 - vf)) * cap_s
        for cj, an in enumerate(angs_n):
            ca, sa = math.cos(an), math.sin(an)
            # Carve open front face window (`sa < -0.35, vf > 0.25`) so barred golden visor shines inside nemes wings!
            front_pull = -0.022 if (sa < -0.45 and vf > 0.28) else 0.0
            Q_nem[ri, cj] = [ca * wing_w, float(a_s[1]) + sa * (depth_y + front_pull), pz_n]
    nemes_pt = Part(f"{pref}_nemes", Q_nem, True, ["body"] * R_n, p_gold, rigid_joint="Head")
    nemes_pt.no_conform = True

    def _nemes_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_gd = ep.lin_c("#f2c43e")
        c_lp = ep.lin_c("#2264b4")
        stripe = ((v * 11.0) % 1.0) < 0.48
        alb = np.where(stripe[..., None], c_gd[None, None, :], c_lp[None, None, :])
        rgh = np.where(stripe, 0.19, 0.22).astype(np.float32)
        met = np.where(stripe, 0.97, 0.12).astype(np.float32)
        hgt = np.where(stripe, 0.76, 0.42).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32)}

    nemes_pt.custom_pbr_fn = _nemes_pbr

    # Barred 24k-Gold Furnace-Visor (`outside-in` raycast) + Solar-Lion Brow Boss + Lapis Chin-Beard!
    Q_bv, hc = r15.build_outside_in_mask_grid(bf + 0.03, -0.06, az_max=0.42 * math.pi, rows=14, cols=25, clearance=0.0195, nose_ridge=0.008, brow_ridge=0.008)
    bvis = pf.solidify_plate_grid(f"{pref}_barred_visor", Q_bv, p_gold, ref_origin=hc, thick=0.0042, rim_lip=0.0018, rigid_joint="Head", no_conform=True)

    def _bvis_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_gd = ep.lin_c("#f2c642")
        c_ob = ep.lin_c("#0d0f16")
        bars = (u < 0.48) & (v > 0.26) & (v < 0.62) & (((u * 38.0) % 1.0) < 0.42)
        alb = np.where(bars[..., None], c_ob[None, None, :], c_gd[None, None, :])
        return {"albedo_lin": alb, "roughness": np.where(bars, 0.45, 0.19).astype(np.float32), "metallic": np.where(bars, 0.10, 0.97).astype(np.float32), "height": np.where(bars, 0.18, 0.78).astype(np.float32), "ao": np.where(bars, 0.45, 0.96).astype(np.float32)}

    bvis.custom_pbr_fn = _bvis_pbr
    brow_lion = rosette(f"{pref}_solar_lion", a_s + up_u * ((bf + 0.10) * h_ab) + fwd * 0.118, fwd, rgt, radius=0.022, paint=p_gold, n=14, thick=0.009, rigid_joint="Head")
    chin_p = a_s + up_u * (-0.04 * h_ab) + fwd * 0.112
    beard_st = lib.capped_tube(f"{pref}_lapis_beard", [chin_p, chin_p - up_u * 0.085 + fwd * 0.010], 0.016, 0.012, p_lapis, n=8, rigid_joint="Head")
    beard_st.no_conform = True
    head_ent = ep.compile_etno_piece(f"{pref}_nemes_warhelm", "Archon's Striped 24k-Gold & Lapis Nemes War-Helm", "head", [nemes_pt, bvis, brow_lion, beard_st], covers_hair=True, covers_face=True)

    # 2. TORSO: Ribbed Obsidian-Lapis Sarcophagus Chassis + Broad Gold-and-Lapis Pectoral Collar + Winged Spiked Pauldrons!
    cuir, ov_fn = pf.forged_cuirass(f"{pref}_sarc_body", p_obs, trim_paint=p_gold, style="segmentata", z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.024)
    slvs = lib.tapered_sleeves(f"{pref}_slv", p_obs, end="wrist", ease=0.014, ease_end=0.0076)
    lib.pre_expand_trunk_for_sleeves(cuir, slvs)
    wesekh = lib.proud_collar_shawl(f"{pref}_wesekh_collar", 0.122, P("etno_gold_24k", 0.02, bands=[B("bottom", 0.15, 0.55, "etno_p_maze_rank", "etno_lapis_hi", "etno_gold_24k", 0.35)], fabric="metal.gold"), [cuir], drop=0.098, clearance=0.011)
    belt = lib.proud_waist_belt(f"{pref}_girdle", core.WAIST - 0.040, core.WAIST + 0.028, p_gold, host_parts=[cuir])
    pauld = pf.forged_pauldrons(f"{pref}_winged_pauld", p_gold, trim_paint=p_lapis, lames=4, haute_piece=True)
    # 3 Curved Obsidian Shoulder Spines per side (`LeftShoulder` / `RightShoulder`, Ref #8!)
    sh_spines: List[Part] = []
    for side_nm, sgn_x in (("Left", 1.0), ("Right", -1.0)):
        a_j = J(side_nm + "Arm")
        for k_sp, (xf_s, z_h) in enumerate(((0.02, 0.11), (0.06, 0.13), (0.10, 0.09))):
            p0 = a_j + np.array([sgn_x * xf_s, 0.01, 0.035], dtype=np.float64)
            p1 = p0 + np.array([sgn_x * 0.055, 0.025, z_h], dtype=np.float64)
            sp_pt = lib.capped_tube(f"{pref}_shspine_{side_nm[0]}_{k_sp}", [p0, 0.5 * (p0 + p1) + np.array([sgn_x * 0.015, 0, 0]), p1], 0.018, 0.003, p_obs, n=8, rigid_joint=side_nm + "Shoulder")
            sp_pt.no_conform = True
            sh_spines.append(sp_pt)
    torso_ent = ep.compile_etno_piece(f"{pref}_sarcophagus_cuirass", "Archon's Gold-and-Lapis Wesekh Sarcophagus Armor & Spined Pauldrons", "torso", [cuir] + slvs + ov_fn(cuir) + [wesekh, belt] + pauld + sh_spines)

    # 3. GLOVES: Heavy 24k-Gold Glyph-Inlaid Sarcophagus Vambraces + Obsidian Claw Gauntlets!
    glv_pts = pf.forged_plate_gauntlets(f"{pref}_glv", p_gold, p_obs, couter=False, f0=0.18)
    for gp in glv_pts:
        if "_cuff_" in getattr(gp, "name", ""):
            def _r9b_vamb_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                c_gd = ep.lin_c("#f4c842")
                c_ob = ep.lin_c("#10131b")
                # Bold recessed black labyrinth glyphs on gleaming 24k gold vambrace (`Ref #8`!)
                maze = ((np.abs(((v * 4.0) % 1.0) - 0.5) > 0.38) | ((np.abs(((u * 8.0) % 1.0) - 0.5) > 0.38) & (((np.floor(v * 4.0) + np.floor(u * 8.0)) % 2.0) == 0.0))) & (v > 0.08) & (v < 0.92)
                alb = np.where(maze[..., None], c_ob[None, None, :], c_gd[None, None, :])
                return {"albedo_lin": alb, "roughness": np.where(maze, 0.42, 0.19).astype(np.float32), "metallic": np.where(maze, 0.10, 0.97).astype(np.float32), "height": np.where(maze, 0.22, 0.78).astype(np.float32), "ao": np.where(maze, 0.58, 0.97).astype(np.float32)}
            gp.custom_pbr_fn = _r9b_vamb_pbr
    gloves_ent = ep.compile_etno_piece(f"{pref}_glyph_vambraces", "Archon's 24k-Gold Labyrinth-Glyph Vambraces", "gloves", glv_pts)

    # 4. LEGS, 5. FEET
    legs_pts = pf.forged_pteruges_skirt(f"{pref}_kilt", p_obs, p_lapis, metal_trim_paint=p_gold, z_bot=core.KNEE - 0.04, n_straps=12, with_tassets=True, tasset_paint=p_gold)
    legs_ent = ep.compile_etno_piece(f"{pref}_archon_kilt", "Archon's Obsidian, Lapis & 24k-Gold Sarcophagus War-Kilt", "legs", legs_pts, legged=True)
    feet_ent = ep.compile_etno_piece(f"{pref}_archon_sabatons", "Archon's 24k-Gold Glyph-Greaves & Juggernaut Sabatons", "feet", pf.forged_greaves_and_sabatons(f"{pref}_grv", p_gold, trim_paint=p_obs, boot_leather_paint=p_obs, poleyn=True, sabatons=True))

    # 6. BACK: Pure Rigid `Spine2` 24k-Gold Sarcophagus Dorsal Pylon + 6 Sweeping Obsidian Dorsal Spines (`Ref #8`!)
    pad, oc = lib.dorsal_pack_pad(f"{pref}_pylon", torso_ent, p_gold, w_pad=0.19, h_pad=0.23, z_center=core.CHEST + 0.02)
    pylon_body = lib.capped_tube(f"{pref}_sarc_slab", [oc + np.array([0, 0.025, 0.13]), oc + np.array([0, 0.032, 0.0]), oc + np.array([0, 0.022, -0.14])], 0.075, 0.058, P("etno_gold_24k", 0.02, panels=[PN(0.05, 0.95, "etno_p_maze_rank", "etno_lapis_hi", "etno_gold_24k", 0.35)], fabric="metal.gold"), n=8, rigid_joint="Spine2")
    pylon_body.no_conform = True
    back_pts: List[Part] = [pad, pylon_body]
    for k_d, (sx_d, z_off, x_out, z_up) in enumerate((
        (-1.0, 0.09, 0.19, 0.19), (1.0, 0.09, 0.19, 0.19),
        (-1.0, 0.01, 0.22, 0.12), (1.0, 0.01, 0.22, 0.12),
        (-1.0, -0.07, 0.18, 0.04), (1.0, -0.07, 0.18, 0.04),
    )):
        p0_d = oc + np.array([sx_d * 0.05, 0.025, z_off], dtype=np.float64)
        p1_d = p0_d + np.array([sx_d * x_out, 0.065, z_up], dtype=np.float64)
        sp_d = lib.capped_tube(f"{pref}_dspine_{k_d}", [p0_d, 0.5 * (p0_d + p1_d) + np.array([0, 0.02, 0.03]), p1_d], 0.024, 0.004, p_obs, n=8, rigid_joint="Spine2")
        sp_d.no_conform = True
        back_pts.append(sp_d)
    back_ent = ep.compile_etno_piece(f"{pref}_sarcophagus_spines", "Archon's Golden Sarcophagus Dorsal Pylon & Obsidian Spines", "back", back_pts)

    outfit = {
        "head": head_ent["id"], "torso": torso_ent["id"], "gloves": gloves_ent["id"],
        "legs": legs_ent["id"], "feet": feet_ent["id"], "back": back_ent["id"],
        "region": "sanctum", "caste": "true_heir", "type": "important_npc",
        "hold": {"R": "etno_archon_sarcophagus_cleaver"},
    }
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# FULL 10-RANK M+F BUILDER, SUMPTUARY ROSTER MERGE & IDEMPOTENT MANIFEST WRITER
# ===========================================================================================================

RANK_BUILDERS = [
    ("aux_arquebus_lancer",       True,  0.0340, "Contract Kozane Arquebusier-Lancer · Rank I (~10% Brass)",        r15.build_rank1_auxiliary),
    ("clock_auditor",             False, 0.0160, "Anker-Clock Time-Auditor & Censer-Bearer · Rank II (~20% Yellow)", r15.build_rank2_time_auditor),
    ("cordon_trigram_enforcer",   True,  0.0220, "Relic-Cordon Trigram Enforcer & Examiner · Rank III (~35% Yellow)", r15.build_rank3_cordon_enforcer),
    ("wandering_censor_blade",    True,  0.0180, "Wandering Censor-Blade & Sword-Inspector · Rank IV (~45% Ochre)",  r15.build_rank4_censor_blade),
    ("prefect",                   False, 0.0260, "Circuit Magistrate & Trigram Diviner-Prefect · Rank V (~55% Ochre)", r15.build_rank5_magistrate_prefect),
    ("archivist",                 False, 0.0200, "Censorate Grand Scroll-Inquisitor & Archivist · Rank VI (~65% Saffron-Gold)", build_rank6_scroll_inquisitor),
    ("heir_sentinel",             False, 0.0045, "Sanctum Tech-Sentinel & Naginata Warden · Rank VII (~75% Gold Plate)", build_rank7_tech_sentinel),
    ("withdrawn_proxy",           False, 0.0055, "Masked Voice of the Withdrawn · Rank VIII (~85% Hammered Gold)",  build_rank8_masked_proxy),
    ("heir_golden_yoroi_paladin", True,  0.0035, "True-Heir Imperial Golden O-Yoroi Paladin · Rank IX-A (~95% 24k Gold)", build_rank9a_golden_yoroi_paladin),
    ("heir_juggernaut",           False, 0.0030, "True-Heir Sarcophagus War-Archon · Rank IX-B (100% Gold & Lapis)", build_rank9b_sarcophagus_archon),
]

RETAINED_AUXILIARY_LABELS: Dict[str, str] = {
    "canal_gendarme":                 "Lock-Town Contract Auxiliary Guard · Levy (0% Gold)",
    "hayrant_soldier":                "Outer-Wall Hayrant Levy Bowman · Auxiliary (0% Gold)",
    "farport_guard":                  "Farport Customs Mercenary Pikeman · Auxiliary (~2% Brass)",
    "valley_warden":                  "Valley-March Salvage Cordon Auxiliary · Levy (~4% Bronze)",
    "warden":                         "Kiln-Quarter Porcelain Garrison Guard · Auxiliary (~5% Bronze)",
    "etn_rounded_tate_citadel_guard": "Citadel Gate Contract Shield-Guard · Auxiliary (~5% Bronze)",
}


def build_all_for_sex(s: str, only_tids: set | None = None) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    items_sex: List[Dict[str, Any]] = []
    outfits_sex: Dict[str, Dict[str, Any]] = {}
    for tier_id, _is_new, _w, _lbl, builder_fn in RANK_BUILDERS:
        if only_tids is not None and tier_id not in only_tids:
            continue
        its, outf = builder_fn(s)
        items_sex.extend(its)
        outfits_sex[tier_id] = outf
    return items_sex, outfits_sex


def compile_eternian_order_of_battle(only_tids: set | None = None) -> Path:
    t0 = time.perf_counter()
    print("=== Eternian Order of Battle & State Officials Sumptuary Builder ===")

    # 1. Fix the 3 Eternian Polearms (`naginata`, `yari`, `porcelain_monk_spade`) + build 10 Bespoke 1K PBR Props!
    fixed_polearms = ep.fix_eternian_polearms()
    bespoke_props = ep.build_eternian_bespoke_props()
    all_props = fixed_polearms + bespoke_props

    # 2. Build Sumptuary Ranks (`60M + 60F = 120` 1K PBR garments, or incremental `only_tids` subset!)
    with lib.cultural_motif_scope(ep.ETNO_HEX, ep.ETNO_PATTERNS), ep.etno_pbr_hook():
        set_body("mpfb_male")
        new_m_items, new_m_outfits = build_all_for_sex("m", only_tids=only_tids)
        set_body("mpfb_female")
        new_f_items, new_f_outfits = build_all_for_sex("f", only_tids=only_tids)

    manifest_p = gnat.OUT_MANIFEST_DIR / "eternian_manifest.json"
    assert manifest_p.exists(), f"Expected {manifest_p} on disk!"
    prev_doc = json.loads(manifest_p.read_text(encoding="utf-8"))

    if only_tids is not None:
        rebuilt_m_ids = {it["id"] for it in new_m_items}
        rebuilt_f_ids = {it["id"] for it in new_f_items}
        prev_etno_m = [it for it in prev_doc.get("male_items", []) if str(it["id"]).startswith("etno_") and it["id"] not in rebuilt_m_ids]
        prev_etno_f = [it for it in prev_doc.get("female_items", []) if str(it["id"]).startswith("etno_") and it["id"] not in rebuilt_f_ids]
        new_m_items = prev_etno_m + new_m_items
        new_f_items = prev_etno_f + new_f_items

    # 3. Hard Canon Verification Gate across ALL 120 `etno_*` garments + 13 props!
    audit_rep = ep.audit_eternian_oob_assets(new_m_items + new_f_items, all_props)
    print(f"  [AUDIT OK] {audit_rep}")

    kept_m = [it for it in prev_doc.get("male_items", []) if not str(it["id"]).startswith("etno_")]
    kept_f = [it for it in prev_doc.get("female_items", []) if not str(it["id"]).startswith("etno_")]
    assert any(it["id"].startswith("etn_m_primarch_") for it in kept_m), "Missing etn_m_primarch_* items in baseline!"
    assert any(it["id"].startswith("etn_m_citadel_tate_") for it in kept_m), "Missing etn_m_citadel_tate_* items in baseline!"

    # Reconstruct clean idempotent `people` entry from `prev_doc["people"]` removing any prior `etno` net-new tiers before re-adding
    net_new_ids = {tid for tid, is_new, _, _, _ in RANK_BUILDERS if is_new}
    revamp_weights = {tid: w for tid, _, w, _, _ in RANK_BUILDERS}
    revamp_labels = {tid: lbl for tid, _, _, lbl, _ in RANK_BUILDERS}

    ppl = copy.deepcopy(prev_doc["people"])
    ppl["note"] = (
        "Deco-Gothic + Qing-Imperial bureaucratic paper state ruled from the Sanctum by metallic-skinned True Heirs "
        "over sumptuary-graded State Officials, Censorate Inquisitors, Sanctum Tech-Sentinels, Golden Yoroi Paladins, "
        "Contract Auxiliary Mercenaries, and Canal/Kiln/Farside guilds (strict sumptuary yellow/gold rank progression "
        "and strict 0% red law; godot/tools/godot_native_garments/eternian_order_of_battle_native.py)."
    )

    raw_pos_tiers: List[Tuple[str, float]] = []
    seen_tids = set()
    for tid_r, w_r in ppl["tiers"]:
        tid = str(tid_r)
        if tid == "eternian_primarch" or tid in net_new_ids or float(w_r) <= 0.0:
            continue
        seen_tids.add(tid)
        raw_pos_tiers.append((tid, float(revamp_weights.get(tid, w_r))))

    for tid, is_new, w_new, _, _ in RANK_BUILDERS:
        if is_new and tid not in seen_tids:
            raw_pos_tiers.append((tid, float(w_new)))

    # Normalize positive crowd shares to exact `1.000000` using Decimal, then append `["eternian_primarch", 0.0]` STRICTLY LAST!
    q6 = Decimal("0.000001")
    tot_raw = sum(w for _, w in raw_pos_tiers)
    dec_shares = [Decimal(str(w / tot_raw)).quantize(q6, rounding=ROUND_HALF_UP) for _, w in raw_pos_tiers]
    diff = Decimal("1.000000") - sum(dec_shares)
    max_i = max(range(len(dec_shares)), key=lambda i: dec_shares[i])
    dec_shares[max_i] += diff
    assert sum(dec_shares) == Decimal("1.000000"), "Positive shares must sum to exact 1.000000!"

    ppl["tiers"] = [[raw_pos_tiers[i][0], float(dec_shares[i])] for i in range(len(raw_pos_tiers))] + [["eternian_primarch", 0.0]]
    assert ppl["tiers"][-1] == ["eternian_primarch", 0.0], "eternian_primarch 0.0 share must be strictly LAST!"

    ppl.setdefault("tier_labels", {}).update(RETAINED_AUXILIARY_LABELS)
    ppl["tier_labels"].update(revamp_labels)
    ppl["outfits"]["male"].update(new_m_outfits)
    ppl["outfits"]["female"].update(new_f_outfits)
    ppl["godot_native"] = True

    merged_m = kept_m + new_m_items
    merged_f = kept_f + new_f_items

    # Verify all outfit gids & props (temporarily registering `all_props` alongside `props.json`)
    props_check_map = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for pr in all_props:
        props_check_map[pr["id"]] = pr
    for sex_k, items_k in (("male", merged_m), ("female", merged_f)):
        slot_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / f"mpfb_{sex_k}" / "kit.json").read_text(encoding="utf-8"))["items"]}
        for it in items_k:
            slot_m[it["id"]] = it["slot"]
        for tid, _ in ppl["tiers"]:
            o = ppl["outfits"][sex_k][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                if gid is not None:
                    assert gid in slot_m and slot_m[gid] == sl, f"{sex_k}.{tid}.{sl}: invalid {gid}"
            for hk, pid in (o.get("hold") or {}).items():
                assert pid in props_check_map and props_check_map[pid].get("hand") == hk, f"{sex_k}.{tid}.hold.{hk}: invalid {pid}"

    return gnat.write_culture_manifest(
        "eternian",
        ppl,
        merged_m,
        merged_f,
        all_props,
        time.perf_counter() - t0,
        manifest_stem="eternian",
    )


if __name__ == "__main__":
    _only = None
    for _a in sys.argv[1:]:
        if _a.startswith("--only-ranks="):
            _only = {x.strip() for x in _a.split("=", 1)[1].split(",") if x.strip()}
    compile_eternian_order_of_battle(only_tids=_only)
