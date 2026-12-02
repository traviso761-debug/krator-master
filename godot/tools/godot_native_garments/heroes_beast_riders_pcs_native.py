#!/usr/bin/env python3
"""Godot-Native Beast-Rider Trio Recruitable PC Hero Builder (`heroes_beast_riders_pcs_native.py`).

Builds 3 complete M+F 1K PBR recruitable PC wardrobes (`18M + 18F = 36` garments) + 4 bespoke 1K PBR hero weapons
for the `beast_riders` culture (100% plantigrade human legs & boots, `legged=True`, zero `mod_legs_*`):

  1. `pc_tiger_tribe_huntress` (`beast_riders`, `share: 0.0`, `role: "pc"`, prefix `brt_{m,f}_`):
       - Lithe East-Asian/steppe huntress (`hair_cf_07_high_cascade_ponytail_bangs` / `hair_meso_07_high_bound_flowing_mane`)
       - Dark leather brow-headband set with sculpted 3D golden tiger-head forehead crest (`covers_hair=False`)
       - Midnight-indigo short-sleeved hunting coat (`beast-riders/claw-tapestry`) with crossed crimson silk lapels,
         voluminous plush striped snow-tiger pelt mantle (`beast-riders/tiger-sabercat-pelt`, volumetric `fur="plush"`)
         lined along both deltoid rims with sculpted 3D curved ivory sabercat fangs/claws, diagonal brown leather
         quiver-baldric, wide crimson-inset dark leather belt with golden tiger-fang clasp, & brass scroll-horn cylinder
         with flowing crimson silk tassel at left hip
       - Plush snow-white tiger-fur elbow cuffs over crimson-and-black cross-corded leather archer bracers &
         crimson half-finger shooting gloves (upper biceps bare!)
       - Split knee-length midnight-indigo coat-skirts bordered in silver key-fretwork trim & plush white tiger-fur
         waist-peplum over bloused charcoal hunting trousers (`legged=True`)
       - White-fur-cuffed midnight-indigo & gold-piped archer boots with sculpted golden beast-snout toe-caps
       - Plush snow-tiger dorsal pelt back-drape + angled leather quiver packed with crimson-fletched arrows
       - Bespoke 1K PBR `brt_tiger_fang_bow` (`hand: "L"`, `kind: "bow"`, golden tiger-siyah recurve bow, solo `L` hold)

  2. `pc_styv_mammoth_brawler` (`beast_riders`, `share: 0.0`, `role: "pc"`, prefix `brm_{m,f}_`):
       - Hulking bald muscular Mammoth-Tribe strongman (`open_torso=True`, `beard_cm_03_fine_curled_handlebar`,
         vibrant hot-magenta `#d94c8f` mammoth-dyed mustache & flared 3D bushy brows!)
       - Shaved bald scalp (`covers_hair=True, covers_face=False`) + sculpted 3D flared bushy hot-magenta eyebrows
         + weathered Mammoth-pit brow ridge/scar
       - Bare muscular brawler chest & arms (`open_torso=True`; modest stitched mammoth-hide chest-band on `f` only) +
         wide olive-tan rawhide champion's waist-belt (`beast-riders/scythian-pazyryk-felt`) framed top AND bottom
         by thick shaggy hot-magenta-dyed mammoth-fur ruffs (`#c94082` / `#d94c8f`, volumetric `fur="plush"`)
       - Minimal rawhide wrist-cords leaving massive bare forearms & brawler fists exposed
       - Heavy stitched brown mammoth-hide brawler breeches (`legged=True`) with riveted dark-leather V-groin guard
       - Cross-strapped brown mammoth-hide boots topped below the knee AND ringed above the ankle with thick shaggy
         hot-magenta mammoth-fur cuffs
       - Compact lumbar mammoth-ivory tusk & magenta-cord trophy strap (leaving muscular upper back completely open!)
       - Bespoke dual 1K PBR mammoth-cleaver hatchets: `brm_styv_mammoth_axe_r` (`hand: "R"`, `kind: "axe"`) +
         `brm_styv_mammoth_axe_l` (`hand: "L"`, `kind: "shield"`, `low_turn: 0`, thumb-side `-Y` blade, `+Z` edge)
         with crisscrossing hot-magenta leather cordage & trailing magenta pommel ribbons

  3. `pc_landcrab_trapper` (`beast_riders`, `share: 0.0`, `role: "pc"`, prefix `brc_{m,f}_`):
       - Wiry weathered marsh-trapper (`#8c755e` skin, plantigrade human legs `legged=True`)
       - Wide low-profile spiked woven-reed & crab-carapace conical `kasa` hat (`beast-riders/crab-carapace-lacquer`)
         studded with dark chitin thorns + angled bamboo under-brim struts + draped olive-moss inner cowl +
         cobalt-blue horizontal nose-bridge war-paint (`covers_hair=True, covers_face=False`)
       - Mottled amber & swamp-moss barnacle-encrusted crab-carapace asymmetric chest-plate, draped dark-kelp ragged
         left-shoulder marsh-shawl over exposed wiry right arm, multi-looped marsh-vine cordage & tarnished-brass
         snare-ring waist-belt with curved pale crab-claw spike & skewer-rod at right hip
       - Asymmetric marsh-reed & chitin wrist-guards leaving fingers bare and agile
       - Barnacle-and-shell-studded dark hide front loin-apron with hanging brass snare-ring over mottled swamp-brown
         & olive trapper leggings (`legged=True`)
       - Segmented dark chitin-carapace & oiled marsh-leather wading greave-boots
       - Asymmetric ragged dark-kelp marsh-camo cloak striped with pale ochre tide-lines
       - Bespoke 1K PBR `brc_landcrab_barbed_hoop` (`hand: "R"`, `kind: "sword"`, `~0.86 m` giant spiked chitin &
         dark-bronze snare-wheel with inward pale bone barbs and outer dorsal spines)

Strict Non-Interference:
  - Writes isolated `out/z_heroes_beast_riders_pcs_manifest.json` via `tier_patches` (`people_entry=None`)
  - Zero files written or touched in `core/charactermodels/` or `merge_native_overlay.py`.
"""
from __future__ import annotations

import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, leathery  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, full_gloves  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, hood, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import armor as garmor  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


HERO_HEX: Dict[str, str] = {
    # 1. Tiger Tribe Huntress (`brt_`)
    "brt_midnight":       "#1a2538",
    "brt_indigo_deep":    "#23324a",
    "brt_crimson":        "#b82228",
    "brt_crimson_dark":   "#7d161b",
    "brt_snow_fur":       "#eceae3",
    "brt_tiger_slate":    "#3b3f4a",
    "brt_ivory_fang":     "#ebe3cf",
    "brt_tiger_gold":     "#d9a63c",
    "brt_pale_gold":      "#ebd288",
    "brt_silver_fret":    "#d6dbe3",
    "brt_dark_leather":   "#241f1d",
    "brt_baldric_brown":  "#6b4428",
    "brt_trouser_black":  "#1c1e24",
    # 2. Styv, Mammoth Tribe Brawler (`brm_`)
    "brm_magenta_fur":    "#d94c8f",
    "brm_magenta_deep":   "#a82e69",
    "brm_magenta_bright": "#eb68a6",
    "brm_rawhide_belt":   "#6e5d3e",
    "brm_mammoth_hide":   "#6b4e33",
    "brm_dark_codpiece":  "#3b2a1e",
    "brm_boot_leather":   "#4a3422",
    "brm_mammoth_ivory":  "#e6dcc6",
    "brm_scar_ridge":     "#9e6854",
    "brm_brass_stud":     "#bfa8b0",
    "brm_brass_warm":     "#c49a45",
    # 3. Land-Crab Tribe Trapper (`brc_`)
    "brc_reed_khaki":     "#8f8d58",
    "brc_reed_dark":      "#2e2d23",
    "brc_cowl_moss":      "#575b3d",
    "brc_cobalt_paint":   "#1f5eb8",
    "brc_kelp_shawl":     "#203033",
    "brc_kelp_charcoal":  "#242928",
    "brc_rust_fringe":    "#7a4b2a",
    "brc_amber_shell":    "#8c622b",
    "brc_moss_shell":     "#4b5733",
    "brc_barnacle_pale":  "#dfd7be",
    "brc_vine_cord":      "#a89d76",
    "brc_tarnished_brass":"#9e8240",
    "brc_loin_hide":      "#2e2a25",
    "brc_swamp_legging":  "#594836",
    "brc_crab_boot":      "#381d1a",
    "brc_tide_ochre":     "#cbb17a",
}

HERO_PATTERNS: Dict[str, str] = {
    "brp_claw_tap":     "beast-riders/claw-tapestry",
    "brp_sabercat":     "beast-riders/tiger-sabercat-pelt",
    "brp_pazyryk":      "beast-riders/scythian-pazyryk-felt",
    "brp_crab_lacquer": "beast-riders/crab-carapace-lacquer",
    "brp_bone_inlay":   "beast-riders/bone-inlay",
    "brp_totem":        "beast-riders/totem",
    "brp_plaque":       "beast-riders/plaque",
    "brp_trim":         "beast-riders/trim",
    "brp_saddle":       "beast-riders/saddle",
    "brp_awning":       "beast-riders/awning",
    "brp_cloth_2":      "beast-riders/cloth-2",
    "brp_cloth_5":      "beast-riders/cloth-5",
}


# ===========================================================================================================
# 0. SHARED GEOMETRY, PBR TAGGING & STRICT ZERO-HEAD-BONE VERIFICATION HELPERS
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
    if "pattern" in pbr_kwargs and "pat_albedo_mix" not in pbr_kwargs:
        pbr_kwargs["pat_albedo_mix"] = 0.0
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _palette_faithful_motif(style: Any, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    base = style.split(":")[0] if isinstance(style, str) else ""
    if base in HERO_PATTERNS:
        return lib.sample_pattern_motif(HERO_PATTERNS[base], w, h, fg, bg, aspect=aspect, blend=0.90)
    return None


def _strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0042,
) -> Part:
    """Watertight double-sided 6-col ribbon/lapel/skirt-panel/strap strip."""
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        side = np.cross(n_h, tang)
        side = (side / float(np.linalg.norm(side))) if float(np.linalg.norm(side)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, side)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(widths[i])
        p = c_arr[i]
        Q[i, 0] = p - side * hw + out * (0.5 * thick)
        Q[i, 1] = p + out * (0.80 * thick)
        Q[i, 2] = p + side * hw + out * (0.5 * thick)
        Q[i, 3] = p + side * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.80 * thick)
        Q[i, 5] = p - side * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def _solidify_keep_fabric(
    name: str,
    Q_outer: np.ndarray,
    paint: Dict[str, Any],
    ref_origin: Any = None,
    thick: float = 0.0044,
    rim_lip: float = 0.0018,
    rigid_joint: Optional[str] = None,
    role: Optional[str] = "band",
    no_conform: bool = True,
) -> Part:
    pt = pf.solidify_plate_grid(
        name,
        Q_outer,
        paint,
        ref_origin=ref_origin,
        thick=thick,
        rim_lip=rim_lip,
        rigid_joint=rigid_joint,
        role=role,
        no_conform=no_conform,
    )
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


def _clamp_below_head(parts: Sequence[Any], z_cap: float) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], float(z_cap))
    return flat


def _strip_stray_head_weights(glb_path: Path) -> int:
    """Guarantee strictly 0 `Head` bone weight on any non-`head` garment GLB (transferring any residual neck-seam bleed to `Neck`/`Spine2`)."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return 0
    skin = j["skins"][0]
    node_names = [nd.get("name", "") for nd in j.get("nodes", [])]
    joint_names = [node_names[ji] for ji in skin.get("joints", [])]
    head_slots = [idx for idx, nm in enumerate(joint_names) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
    if not head_slots:
        return 0
    fallback_idx = next(
        (idx for idx, nm in enumerate(joint_names) if nm == "Neck"),
        next((idx for idx, nm in enumerate(joint_names) if nm == "Spine2"), 0),
    )

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    if "JOINTS_0" not in at or "WEIGHTS_0" not in at:
        return 0
    J_arr = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    W_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    is_u8 = (w_acc.get("componentType") == 5121)
    W_f = (W_raw.astype(np.float32) / 255.0) if is_u8 else W_raw.astype(np.float32)

    bleed_mask = np.isin(J_arr, head_slots) & (W_f > 0.0)
    n_fixed = int(bleed_mask.any(axis=1).sum())
    if n_fixed == 0:
        return 0

    for vi in np.where(bleed_mask.any(axis=1))[0]:
        moved_w = 0.0
        for ci in range(4):
            if int(J_arr[vi, ci]) in head_slots and W_f[vi, ci] > 0.0:
                moved_w += float(W_f[vi, ci])
                W_f[vi, ci] = 0.0
                J_arr[vi, ci] = fallback_idx
        placed = False
        for ci in range(4):
            if int(J_arr[vi, ci]) == fallback_idx:
                W_f[vi, ci] += moved_w
                placed = True
                break
        if not placed:
            min_ci = int(np.argmin(W_f[vi]))
            J_arr[vi, min_ci] = fallback_idx
            W_f[vi, min_ci] += moved_w
        s_w = float(W_f[vi].sum())
        if s_w > 1e-6:
            W_f[vi] /= s_w
        else:
            J_arr[vi, 0] = fallback_idx
            W_f[vi] = [1.0, 0.0, 0.0, 0.0]

    bv_blobs = []
    for bv_meta in j["bufferViews"]:
        o = bv_meta.get("byteOffset", 0)
        bv_blobs.append(bytes(b[o:o + bv_meta["byteLength"]]))

    j_acc = j["accessors"][at["JOINTS_0"]]
    j_dtype = np.uint8 if j_acc.get("componentType") == 5121 else np.uint16
    bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(J_arr.astype(j_dtype)).tobytes()

    if is_u8:
        W_i = np.clip(np.rint(W_f * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_f.astype(np.float32)).tobytes()

    off = 0
    packed = []
    for bi, raw in enumerate(bv_blobs):
        pad = (-off) % 4
        packed.append(b"\0" * pad)
        off += pad
        j["bufferViews"][bi]["byteOffset"] = off
        j["bufferViews"][bi]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    bin_new = b"".join(packed) + b"\0" * ((-off) % 4)
    j["buffers"][0]["byteLength"] = len(bin_new)
    glb_path.write_bytes(glbio.write_glb(j, bin_new))
    return n_fixed


def _compile_pc_piece(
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
    if slot != "head":
        _clamp_below_head(flat_pts, core.TOP - 0.012)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="beast_riders",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if slot != "head":
        glb_p = lib.GODOT_CHAR_DIR / ent["glb"]
        _strip_stray_head_weights(glb_p)
    return ent


def _fur_collar_ruff(
    name: str,
    z_bot: float,
    z_top: float,
    paint: Any,
    host_parts: Any,
    clearance: float = 0.0145,
    jagged_amp: float = 0.016,
    fur_kind: str = "plush",
) -> Part:
    """Sculpted shaggy 3D fur ruff band with jagged fur-lock silhouette + volumetric `kchar_fur.gdshader` shell tag."""
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    pt = torso_tube(name, z0, z1, 0.036, paint, n=56, rows=7, hull_from=z0, role="band")
    surf = lib.dense_surface_pts(host_parts) if host_parts else None
    bare = lib.bare_trunk_surface_pts()
    Rb, Cb = pt.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, Cb, endpoint=False)
    for ri in range(Rb):
        vr = ri / float(max(Rb - 1, 1))
        loft = 0.0085 * math.sin(math.pi * vr)
        for ci, an in enumerate(angs):
            jag = jagged_amp * (0.55 * math.sin(9.0 * an + 0.7) + 0.45 * math.cos(15.0 * an - 0.4))
            dz_edge = jag * (1.0 if ri == Rb - 1 else (-0.65 if ri == 0 else 0.0))
            pz = (z0 + (z1 - z0) * vr) + dz_edge
            pt.P[ri, ci, 2] = pz
            c_sp = spine_at(min(pz, core.TOP - 0.015))
            c2 = c_sp[:2]
            dx = float(pt.P[ri, ci, 0] - c2[0])
            dy = float(pt.P[ri, ci, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc <= 1e-6:
                continue
            u_dir = np.array([dx / rc, dy / rc])
            h_sk = first_hit(c_sp, np.array([u_dir[0], u_dir[1], 0.0]), bvh=core.BVH_T) or 0.125
            r_req = float(h_sk) + clearance + loft + 0.0035 * math.sin(13.0 * an)
            bm = np.abs(bare[:, 2] - pz) <= 0.022
            if bm.any():
                bv = bare[bm][:, :2] - c2[None, :]
                br = np.hypot(bv[:, 0], bv[:, 1])
                bsec = (bv @ u_dir) / np.maximum(br, 1e-6) >= math.cos(0.30)
                if bsec.any():
                    r_req = max(r_req, float(br[bsec].max()) + clearance + loft)
            if surf is not None and len(surf) >= 16:
                zm = np.abs(surf[:, 2] - pz) <= 0.024
                if zm.any():
                    tv = surf[zm]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + 0.0075 + loft)
            pt.P[ri, ci, 0] = c2[0] + u_dir[0] * r_req
            pt.P[ri, ci, 1] = c2[1] + u_dir[1] * r_req
    pt.role = "band"
    pt.no_conform = True
    _tag_pbr(pt, fur=fur_kind)
    return pt


# ===========================================================================================================
# 1. BESPOKE 1K PBR HERO WEAPONS (`4` PROPS -> `pieces/props/*.glb`)
# ===========================================================================================================

def _append_swept_tube_to_prop(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Sequence[float]],
    radii_xz: Sequence[Tuple[float, float]],
    mat_slot: int,
    n_seg: int = 14,
) -> None:
    """Append a smooth 3D Frenet-swept elliptical tube along `spine_pts` into `NativePropMesh`."""
    c_arr = np.asarray(spine_pts, dtype=np.float64)
    Rn = len(c_arr)
    Cn = n_seg + 1
    pts = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)

    ref_up = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        if abs(float(np.dot(tang, ref_up))) > 0.94:
            e1 = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        else:
            e1 = ref_up - tang * float(np.dot(ref_up, tang))
            e1 /= max(float(np.linalg.norm(e1)), 1e-8)
        e2 = np.cross(tang, e1)
        e2 /= max(float(np.linalg.norm(e2)), 1e-8)
        rx, rz = radii_xz[i]
        vc = i / max(Rn - 1, 1)
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            p = c_arr[i] + e1 * (math.cos(ang) * rx) + e2 * (math.sin(ang) * rz)
            pts[i, j] = p.astype(np.float32)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(pts, uvs, mat_slot, uv2s=uv2s)


def _build_styv_mammoth_axe(prop_id: str, hand: str) -> Dict[str, Any]:
    """Build Styv's Mammoth-Cleaver Bearded Axe (`R`: `+Y` thumb-side; `L`: `-Y` thumb-side, cutting edge `+Z` on both!).
    Watertight single-piece forged crescent-bearded steel axe head wrapping around the socket eye (`z = 0`), with etched
    totem cheek plates, bone socket cross-peg, tight crisscrossing hot-magenta leather lashings, and pommel thongs."""
    sy = 1.0 if hand == "R" else -1.0
    m = gnat.NativePropMesh()

    # 1. Gently contoured dark weathered ironwood haft (-0.23 m below grip to +0.43 m at top eye cap = 0.66 m)
    haft_prof = [
        (sy * -0.235, 0.004),
        (sy * -0.212, 0.024),
        (sy * -0.182, 0.0165),
        (sy * 0.000,  0.0160),
        (sy * 0.180,  0.0175),
        (sy * 0.285,  0.0205),
        (sy * 0.385,  0.0220),
        (sy * 0.422,  0.0195),
        (sy * 0.435,  0.005),
    ]
    if sy < 0.0:
        haft_prof = list(reversed(haft_prof))
    m.add_lathe(haft_prof, n_seg=18, scale_xz=(0.86, 1.12), mat_slot=0)

    # Forged dark-steel butt-cap & socket eye sleeve wrapping cleanly around the shaft
    pom_prof = [(sy * -0.238, 0.003), (sy * -0.212, 0.0255), (sy * -0.186, 0.0175)]
    eye_prof = [(sy * 0.262, 0.0225), (sy * 0.285, 0.0255), (sy * 0.375, 0.0265), (sy * 0.398, 0.0235)]
    if sy < 0.0:
        pom_prof = list(reversed(pom_prof))
        eye_prof = list(reversed(eye_prof))
    m.add_lathe(pom_prof, n_seg=12, scale_xz=(0.90, 1.12), mat_slot=2)
    m.add_lathe(eye_prof, n_seg=18, scale_xz=(0.92, 1.22), mat_slot=2)

    # Mammoth-ivory/bone cross-peg wedging the socket eye + sculpted rear poll hammer-lug (-Z)
    _append_swept_tube_to_prop(
        m,
        [[-0.030, sy * 0.335, -0.006], [0.0, sy * 0.335, -0.006], [0.030, sy * 0.335, -0.006]],
        [(0.0085, 0.0085), (0.0090, 0.0090), (0.0085, 0.0085)],
        mat_slot=0,
        n_seg=10,
    )
    m.add_box((0.0, sy * 0.330, -0.036), (0.015, 0.042, 0.018), mat_slot=2, bevel=0.004)

    # 2. Snug crisscrossing hot-magenta leather cordage wraps on lower grip & figure-eight lashings around the socket neck!
    for y_c in (-0.172, -0.148, -0.124, -0.100, -0.076):
        ring_p = [(sy * (y_c - 0.009), 0.0175), (sy * y_c, 0.0195), (sy * (y_c + 0.009), 0.0175)]
        if sy < 0.0:
            ring_p = list(reversed(ring_p))
        m.add_lathe(ring_p, n_seg=16, scale_xz=(0.88, 1.14), mat_slot=3)

    for y_n in (0.195, 0.222, 0.248):
        ring_n = [(sy * (y_n - 0.009), 0.0192), (sy * y_n, 0.0215), (sy * (y_n + 0.009), 0.0192)]
        if sy < 0.0:
            ring_n = list(reversed(ring_n))
        m.add_lathe(ring_n, n_seg=16, scale_xz=(0.90, 1.15), mat_slot=3)

    # Diagonal X-straps binding the forged socket eye onto the upper cheek (hugging tight against the metal!)
    for sgn_x in (-1.0, 1.0):
        for (y0_l, z0_l, y1_l, z1_l) in ((0.255, -0.026, 0.355, 0.048), (0.378, -0.026, 0.278, 0.048)):
            _append_swept_tube_to_prop(
                m,
                [
                    [0.0, sy * y0_l, z0_l],
                    [sgn_x * 0.0245, sy * (0.5 * (y0_l + y1_l)), 0.5 * (z0_l + z1_l)],
                    [0.0, sy * y1_l, z1_l],
                ],
                [(0.0042, 0.0072), (0.0045, 0.0080), (0.0042, 0.0072)],
                mat_slot=3,
                n_seg=8,
            )

    # Compact twin hot-magenta leather pommel thongs
    for rx_s, rz_s in ((0.008, -0.014), (-0.008, -0.020)):
        _append_swept_tube_to_prop(
            m,
            [
                [rx_s, sy * -0.205, rz_s],
                [rx_s * 1.4, sy * -0.240, rz_s - 0.018],
                [rx_s * 1.6, sy * -0.282, rz_s - 0.028],
            ],
            [(0.0032, 0.0085), (0.0030, 0.0095), (0.0018, 0.0055)],
            mat_slot=3,
            n_seg=8,
        )

    # 3. Continuous Watertight Viking-Style Crescent-Bearded Steel Axe Head (`z_back` joins socket at `z = 0.010`!)
    axe_stations = [
        (sy * 0.115, 0.140, 0.156, 0.0025),  # hooked lower beard tip
        (sy * 0.155, 0.112, 0.178, 0.0068),
        (sy * 0.205, 0.078, 0.196, 0.0105),
        (sy * 0.258, 0.036, 0.208, 0.0135),  # bearded throat sweeping cleanly into socket
        (sy * 0.295, 0.010, 0.214, 0.0155),  # lower socket bridge
        (sy * 0.340, 0.008, 0.216, 0.0160),  # broad central web at socket eye
        (sy * 0.382, 0.012, 0.208, 0.0145),  # upper socket bridge
        (sy * 0.418, 0.068, 0.192, 0.0095),
        (sy * 0.452, 0.132, 0.168, 0.0030),  # swept upper horn tip
    ]
    if sy < 0.0:
        axe_stations = list(reversed(axe_stations))

    Rn_s, Cn_s = len(axe_stations), 9
    P_axe = np.zeros((Rn_s, Cn_s, 3), dtype=np.float32)
    UV_axe = np.zeros((Rn_s, Cn_s, 2), dtype=np.float32)
    UV2_axe = np.zeros((Rn_s, Cn_s, 2), dtype=np.float32)
    for ia, (ya, zb, ze, txa) in enumerate(axe_stations):
        va = ia / float(Rn_s - 1)
        sp_z = max(0.014, ze - zb)
        z_bev = ze - min(0.044, 0.35 * sp_z)
        z_mid = zb + 0.42 * sp_z
        ring_s = [
            (0.0, ya, ze),
            (txa * 0.48, ya, z_bev),
            (txa, ya, z_mid),
            (txa * 0.85, ya, zb + 0.006),
            (0.0, ya, zb),
            (-txa * 0.85, ya, zb + 0.006),
            (-txa, ya, z_mid),
            (-txa * 0.48, ya, z_bev),
            (0.0, ya, ze),
        ]
        for ja in range(Cn_s):
            P_axe[ia, ja] = ring_s[ja]
            UV_axe[ia, ja] = (ja / float(Cn_s - 1), va)
            UV2_axe[ia, ja] = (2.0 * (ja / float(Cn_s - 1)) - 1.0, 2.0 * va - 1.0)
    m._append_grid(P_axe, UV_axe, mat_slot=4, uv2s=UV2_axe)

    # Etched dark-steel totem inner cheek panels (`±X` sides, framed cleanly inside the bright polished cutting bevel!)
    inlay_st = axe_stations[1:-1]
    for sgn_c in (1.0, -1.0):
        P_ch = np.zeros((len(inlay_st), 4, 3), dtype=np.float32)
        UV_ch = np.zeros((len(inlay_st), 4, 2), dtype=np.float32)
        for ic, (yc, zbc, zec, txc) in enumerate(inlay_st):
            vc = ic / float(len(inlay_st) - 1)
            spc = max(0.014, zec - zbc)
            z0c = zbc + 0.012
            z1c = zec - min(0.046, 0.37 * spc)
            zmc = 0.5 * (z0c + z1c)
            P_ch[ic, 0] = (sgn_c * (txc * 0.84 + 0.0010), yc, z0c)
            P_ch[ic, 1] = (sgn_c * (txc + 0.0014), yc, zmc - 0.15 * (z1c - z0c))
            P_ch[ic, 2] = (sgn_c * (txc * 0.80 + 0.0014), yc, zmc + 0.22 * (z1c - z0c))
            P_ch[ic, 3] = (sgn_c * (txc * 0.50 + 0.0010), yc, z1c)
            for jc in range(4):
                UV_ch[ic, jc] = (jc / 3.0, vc)
        m._append_grid(P_ch, UV_ch, mat_slot=1, flip=(sgn_c < 0))

    slot_mats = [
        {"color": "#3d281a", "metallic": 0.0, "roughness": 0.68, "relief": "leather_grain"},
        {"color": "#5d646e", "metallic": 0.88, "roughness": 0.34, "pattern": "beast-riders/totem", "pat_mix": 0.42},
        {"color": "#2f333a", "metallic": 0.90, "roughness": 0.38},
        {"color": "#d94c8f", "metallic": 0.0, "roughness": 0.58, "pattern": "beast-riders/scythian-pazyryk-felt", "pat_mix": 0.28},
        {"color": "#c9d1db", "metallic": 0.96, "roughness": 0.19, "relief": "watered_fluted"},
    ]
    meta: Dict[str, Any] = {
        "label": f"Styv's Magenta-Lashed Mammoth Cleaver ({'Right' if hand == 'R' else 'Offhand'})",
        "hand": hand,
        "kind": "axe",
        "grip": "fist",
        "people": "beast_riders",
        "culture_label": "Beast Riders (Mammoth Tribe)",
    }
    if hand == "L":
        meta["low_turn"] = 0
    return gnat.export_native_prop_glb(prop_id, m, slot_mats, meta)


def build_hero_props() -> List[Dict[str, Any]]:
    props_out: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # PROP 1: `brt_tiger_fang_bow` — Golden-Tiger-Limbed Composite Recurve Bow (`hand: "L"`, `kind: "bow"`)
    # -------------------------------------------------------------------------------------------------------
    m_bow = gnat.NativePropMesh()
    # Crimson cord-wrapped central riser grip (y = -0.10 .. +0.10)
    m_bow.add_lathe(
        [(-0.10, 0.017), (-0.05, 0.019), (0.0, 0.018), (0.05, 0.019), (0.10, 0.017)],
        n_seg=14,
        scale_xz=(0.86, 1.15),
        mat_slot=1,
    )
    # Symmetrical recurve composite limbs + golden flame/claw riser mounts + golden roaring tiger-head siyahs!
    for sy in (1.0, -1.0):
        # Black-lacquered horn composite limb (curves -Z, recurves forward +Z, then sweeps to siyah tip at z=-0.155)
        limb_pts = [
            [0.0, sy * 0.08,  0.002],
            [0.0, sy * 0.18, -0.022],
            [0.0, sy * 0.30, -0.072],
            [0.0, sy * 0.42, -0.088],
            [0.0, sy * 0.53, -0.058],
            [0.0, sy * 0.62, -0.086],
            [0.0, sy * 0.69, -0.148],
        ]
        limb_rad = [
            (0.014, 0.021),
            (0.015, 0.023),
            (0.013, 0.021),
            (0.012, 0.019),
            (0.011, 0.018),
            (0.011, 0.017),
            (0.010, 0.015),
        ]
        if sy < 0.0:
            limb_pts = list(reversed(limb_pts))
            limb_rad = list(reversed(limb_rad))
        _append_swept_tube_to_prop(m_bow, limb_pts, limb_rad, mat_slot=0, n_seg=14)

        # Sculpted 24k gold claw/flame riser mount (y = ±0.09 .. ±0.26)
        mount_pts = [
            [0.0, sy * 0.085, 0.010],
            [0.0, sy * 0.145, -0.004],
            [0.0, sy * 0.215, -0.026],
            [0.0, sy * 0.275, -0.042],
        ]
        mount_rad = [(0.017, 0.025), (0.018, 0.027), (0.015, 0.023), (0.007, 0.011)]
        if sy < 0.0:
            mount_pts = list(reversed(mount_pts))
            mount_rad = list(reversed(mount_rad))
        _append_swept_tube_to_prop(m_bow, mount_pts, mount_rad, mat_slot=2, n_seg=12)

        # Sculpted 24k gold roaring tiger-head siyah tip (nock at [0, ±0.70, -0.155])
        siyah_pts = [
            [0.0, sy * 0.605, -0.076],
            [0.0, sy * 0.655, -0.118],
            [0.0, sy * 0.702, -0.155],
            [0.0, sy * 0.742, -0.172],
            [0.0, sy * 0.764, -0.162],
        ]
        siyah_rad = [(0.013, 0.019), (0.018, 0.025), (0.021, 0.029), (0.016, 0.022), (0.006, 0.009)]
        if sy < 0.0:
            siyah_pts = list(reversed(siyah_pts))
            siyah_rad = list(reversed(siyah_rad))
        _append_swept_tube_to_prop(m_bow, siyah_pts, siyah_rad, mat_slot=2, n_seg=12)

    props_out.append(
        gnat.export_native_prop_glb(
            "brt_tiger_fang_bow",
            m_bow,
            [
                {"color": "#191b22", "metallic": 0.12, "roughness": 0.20, "relief": "kozane_lacquer"},
                {"color": "#a81e24", "metallic": 0.0, "roughness": 0.56, "pattern": "beast-riders/trim", "pat_mix": 0.35},
                {"color": "#dca63a", "metallic": 0.95, "roughness": 0.22, "pattern": "beast-riders/plaque", "pat_mix": 0.45},
            ],
            {
                "label": "Golden-Tiger Siyah Recurve Hunting Bow",
                "hand": "L",
                "kind": "bow",
                "grip": "fist",
                "arrow_arm": 1.65,
                "string": [0.0, 0.70, -0.155, 0.0, -0.70, -0.155],
                "arrow": "msh_talovolci_celtic_arrow",
                "people": "beast_riders",
                "culture_label": "Beast Riders (Tiger Tribe)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # PROPS 2 & 3: Styv's Dual Mammoth-Cleaver Hatchets (`R` + `L`)
    # -------------------------------------------------------------------------------------------------------
    props_out.append(_build_styv_mammoth_axe("brm_styv_mammoth_axe_r", "R"))
    props_out.append(_build_styv_mammoth_axe("brm_styv_mammoth_axe_l", "L"))

    # -------------------------------------------------------------------------------------------------------
    # PROP 4: `brc_landcrab_barbed_hoop` — Giant Spiked Chitin & Bronze Barbed Snare-Wheel (`~0.86 m` dia)
    # -------------------------------------------------------------------------------------------------------
    m_hoop = gnat.NativePropMesh()
    # Cross-lashed chitin & reed hand grip bar along +Y at [0,0,0] (jutting past fist like the ref's top tang!)
    m_hoop.add_lathe(
        [(-0.18, 0.005), (-0.14, 0.015), (-0.06, 0.017), (0.0, 0.018), (0.07, 0.017), (0.16, 0.014), (0.21, 0.004)],
        n_seg=12,
        mat_slot=2,
    )

    # Giant circular barbed chitin wheel (radius R_w = 0.43 m -> 0.86 m diameter!)
    # Centered at (x = 0.014, y = -0.35, z = +0.23) so the top-back arc passes directly through [0, 0, 0]
    # while the great barbed wheel sweeps forward (+Z = +0.66 m) and downward (-Y = -0.78 m) clear of forearm & legs!
    cx_w, cy_w, cz_w = 0.014, -0.350, 0.230
    R_w = 0.430
    n_arc = 52
    ring_pts = []
    ring_rad = []
    for k in range(n_arc + 1):
        th = 2.0 * math.pi * k / float(n_arc)
        py = cy_w + R_w * math.cos(th)
        pz = cz_w + R_w * math.sin(th)
        ring_pts.append([cx_w, py, pz])
        ring_rad.append((0.011, 0.022))
    _append_swept_tube_to_prop(m_hoop, ring_pts, ring_rad, mat_slot=0, n_seg=12)

    # Grip gusset bracket welding [0,0,0] cleanly into the top-back arc of the wheel
    _append_swept_tube_to_prop(
        m_hoop,
        [[0.0, -0.05, 0.00], [cx_w, -0.02, 0.04], [cx_w, 0.04, 0.12]],
        [(0.013, 0.018), (0.012, 0.020), (0.010, 0.016)],
        mat_slot=1,
        n_seg=10,
    )

    # 18 inward-pointing curved pale bone/crab-chela snare barbs (skipping the fist grip zone around th ~ -0.58)
    grip_th = math.atan2(-cz_w, -cy_w)
    for kb in range(20):
        th = -math.pi + 2.0 * math.pi * kb / 20.0
        d_th = abs((th - grip_th + math.pi) % (2.0 * math.pi) - math.pi)
        if d_th < 0.42:
            continue
        ry, rz = math.cos(th), math.sin(th)
        ty, tz = -math.sin(th), math.cos(th)
        p_base = [cx_w, cy_w + (R_w - 0.012) * ry, cz_w + (R_w - 0.012) * rz]
        p_mid = [cx_w, cy_w + (R_w - 0.042) * ry + 0.014 * ty, cz_w + (R_w - 0.042) * rz + 0.014 * tz]
        p_tip = [cx_w, cy_w + (R_w - 0.072) * ry + 0.032 * ty, cz_w + (R_w - 0.072) * rz + 0.032 * tz]
        _append_swept_tube_to_prop(
            m_hoop,
            [p_base, p_mid, p_tip],
            [(0.0065, 0.011), (0.0045, 0.0075), (0.0015, 0.0022)],
            mat_slot=3,
            n_seg=8,
        )

    # 5 long swept outer dorsal chitin spines around the perimeter (matching concept art!)
    for th_s in (0.35, 1.18, 2.05, 2.88, -1.65):
        ry, rz = math.cos(th_s), math.sin(th_s)
        ty, tz = -math.sin(th_s), math.cos(th_s)
        s0 = [cx_w, cy_w + (R_w + 0.008) * ry, cz_w + (R_w + 0.008) * rz]
        s1 = [cx_w, cy_w + (R_w + 0.075) * ry - 0.035 * ty, cz_w + (R_w + 0.075) * rz - 0.035 * tz]
        s2 = [cx_w, cy_w + (R_w + 0.148) * ry - 0.088 * ty, cz_w + (R_w + 0.148) * rz - 0.088 * tz]
        _append_swept_tube_to_prop(
            m_hoop,
            [s0, s1, s2],
            [(0.0085, 0.016), (0.0055, 0.010), (0.0016, 0.0025)],
            mat_slot=0,
            n_seg=8,
        )

    props_out.append(
        gnat.export_native_prop_glb(
            "brc_landcrab_barbed_hoop",
            m_hoop,
            [
                {"color": "#2f332e", "metallic": 0.35, "roughness": 0.30, "pattern": "beast-riders/crab-carapace-lacquer", "pat_mix": 0.38},
                {"color": "#7d6838", "metallic": 0.82, "roughness": 0.38, "pattern": "beast-riders/plaque", "pat_mix": 0.45},
                {"color": "#4f4632", "metallic": 0.0, "roughness": 0.72, "relief": "leather_grain"},
                {"color": "#dfd4b8", "metallic": 0.0, "roughness": 0.36, "pattern": "beast-riders/bone-inlay", "pat_mix": 0.40},
            ],
            {
                "label": "Land-Crab Giant Barbed Chitin Snare-Hoop",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "people": "beast_riders",
                "culture_label": "Beast Riders (Land-Crab Tribe)",
            },
        )
    )
    return props_out


# ===========================================================================================================
# 2. HERO 1: `pc_tiger_tribe_huntress` (`brt_{m,f}_*`)
# ===========================================================================================================

def build_tiger_huntress_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_coat = P(
        "brt_midnight", 0.05,
        bands=[B("bottom", 0.0, 0.18, "brp_trim", "brt_crimson", "brt_midnight", 0.30)],
        panels=[PN(0.08, 0.92, "brp_claw_tap", "brt_indigo_deep", "brt_midnight", 0.22)],
        fabric="cloth.wool.fine",
    )
    p_slv_short = P(
        "brt_midnight", 0.05,
        bands=[
            B("bottom", 0.0, 0.10, "solid", "brt_midnight"),
            B("bottom", 0.10, 0.28, "solid", "brt_crimson"),
        ],
        fabric="cloth.wool.fine",
    )
    p_crimson = P(
        "brt_crimson", 0.04,
        panels=[PN(0.05, 0.95, "brp_trim", "brt_crimson_dark", "brt_crimson", 0.18)],
        fabric="cloth.silk",
    )
    p_snow_pelt = P(
        "brt_snow_fur", 0.06,
        bands=[B("bottom", 0.0, 0.26, "brp_sabercat", "brt_tiger_slate", "brt_snow_fur", 0.34)],
        panels=[PN(0.0, 1.0, "brp_sabercat", "brt_tiger_slate", "brt_snow_fur", 0.32)],
        fabric="fur.wolf",
    )
    p_white_fur = P("brt_snow_fur", 0.05, fabric="fur.caribou")
    p_fang = P(
        "brt_ivory_fang", 0.03,
        panels=[PN(0.0, 1.0, "brp_bone_inlay", "brt_baldric_brown", "brt_ivory_fang", 0.14)],
        fabric="armor.osteoderm.scute",
    )
    p_gold = P(
        "brt_tiger_gold", 0.03,
        panels=[PN(0.05, 0.95, "brp_plaque", "brt_pale_gold", "brt_tiger_gold", 0.24)],
        fabric="metal.gold",
    )
    p_headband = leathery(P(
        "brt_dark_leather", 0.05,
        bands=[
            B("top", 0.0, 0.12, "solid", "brt_tiger_gold"),
            B("bottom", 0.0, 0.12, "solid", "brt_tiger_gold"),
        ],
        fabric="leather.polished",
    ))
    p_baldric = leathery(P(
        "brt_baldric_brown", 0.05,
        panels=[PN(0.0, 1.0, "brp_saddle", "brt_dark_leather", "brt_baldric_brown", 0.20)],
        fabric="leather.calf.tooled",
    ))
    p_belt = leathery(P(
        "brt_dark_leather", 0.04,
        bands=[
            B("top", 0.0, 0.18, "solid", "brt_dark_leather"),
            B("bottom", 0.0, 0.18, "solid", "brt_dark_leather"),
            B("bottom", 0.24, 0.76, "brp_trim", "brt_crimson", "brt_crimson_dark", 0.22),
        ],
        fabric="leather.cuir_bouilli",
    ))
    p_skirt = P(
        "brt_midnight", 0.05,
        bands=[
            B("bottom", 0.0, 0.12, "brp_trim", "brt_silver_fret", "brt_midnight", 0.42),
            B("top", 0.0, 0.10, "solid", "brt_indigo_deep"),
        ],
        panels=[PN(0.08, 0.92, "brp_claw_tap", "brt_indigo_deep", "brt_midnight", 0.20)],
        fabric="cloth.wool.fine",
    )
    p_fret = P("brt_silver_fret", 0.04, panels=[PN(0.0, 1.0, "brp_trim", "brt_midnight", "brt_silver_fret", 0.35)], fabric="cloth.silk")
    p_trouser = P("brt_trouser_black", 0.06, panels=[PN(0.0, 1.0, "brp_cloth_5", "brt_midnight", "brt_trouser_black", 0.16)], fabric="cloth.weave.twill")

    # --- 1. HEAD (`brt_{s}_huntress_headband`, `covers_hair=False, covers_face=False`) ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    hb = crown_band(f"brt_{s}_hb_band", p_headband, f0=0.60, f1=0.73, ease=0.0165, flare=0.002, rows=5, n=42)
    # Sculpted 3D golden tiger-head forehead badge (zeroed sagittal x=0!)
    p_brow_c = a_mid + up * (0.665 * h_sp)
    t_bhit = first_hit(p_brow_c + fwd * 0.28, -fwd, maxd=0.28, bvh=core.BVH)
    r_brow = (0.28 - float(t_bhit)) if (t_bhit is not None and 0.04 < (0.28 - float(t_bhit)) < 0.18) else 0.108
    badge_ctr = p_brow_c + fwd * (r_brow + 0.0195)
    tiger_boss = rosette(f"brt_{s}_tiger_badge", badge_ctr, fwd, left, 0.020, p_gold, n=14, thick=0.010, rigid_joint="Head")
    snout_boss = blob(f"brt_{s}_tiger_snout", badge_ctr + fwd * 0.006 - up * 0.003, (0.016, 0.012, 0.014), p_gold, n=10, rows=5, out=fwd, rigid_joint="Head")
    ear_l = horn(f"brt_{s}_tiger_ear_l", [badge_ctr + left * 0.011 + up * 0.008, badge_ctr + left * 0.017 + up * 0.019], 0.0055, 0.0018, p_gold, n=6, rows=4, rigid_joint="Head")
    ear_r = horn(f"brt_{s}_tiger_ear_r", [badge_ctr - left * 0.011 + up * 0.008, badge_ctr - left * 0.017 + up * 0.019], 0.0055, 0.0018, p_gold, n=6, rows=4, rigid_joint="Head")
    items.append(
        _compile_pc_piece(
            f"brt_{s}_huntress_headband",
            "Golden Tiger-Crest Dark Leather Brow-Headband",
            "head",
            [hb, tiger_boss, snout_boss, ear_l, ear_r],
            covers_hair=False,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`brt_{s}_huntress_coat`) ---
    coat_tr = torso_tube(f"brt_{s}_coat_tr", core.TOP - 0.014, core.WAIST - 0.052, ease=0.021, paint=p_coat, n=48, rows=20)
    _tag_pbr(coat_tr, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.0)
    # Short upper-deltoid sleeves with crimson band trim (exposing athletic bare biceps above the elbow fur cuffs!)
    coat_slvs = lib.tapered_sleeves(f"brt_{s}_coat_slv", p_slv_short, end="0.34", ease=0.019, ease_end=0.016)
    lib.pre_expand_trunk_for_sleeves(coat_tr, coat_slvs)

    # Crossed crimson silk inner V-lapels + crisp white inner collar trim
    lapel_pts_r: List[List[float]] = []
    lapel_pts_l: List[List[float]] = []
    for k_l in range(9):
        u_l = k_l / 8.0
        zz = (core.TOP - 0.022) * (1.0 - u_l) + (core.WAIST + 0.020) * u_l
        xr = -0.068 * (1.0 - u_l) + 0.032 * u_l
        xl = 0.068 * (1.0 - u_l) - 0.018 * u_l
        pr, nr = lib.anchor_on_part(coat_tr, [xr, -0.18, zz], sink=-0.0055)
        pl, nl = lib.anchor_on_part(coat_tr, [xl, -0.18, zz], sink=-0.0040)
        lapel_pts_r.append(pr.tolist())
        lapel_pts_l.append(pl.tolist())
    lapel_r = _strip(f"brt_{s}_crimson_lapel_r", lapel_pts_r, [0.036] * 9, [0.0, -1.0, 0.0], p_crimson, thick=0.0050)
    lapel_l = _strip(f"brt_{s}_crimson_lapel_l", lapel_pts_l, [0.034] * 9, [0.0, -1.0, 0.0], p_crimson, thick=0.0045)

    # Voluminous plush striped snow-tiger pelt mantle + front fur lapel rolls + 10 sculpted ivory sabercat claws!
    pelt_mantle = lib.proud_collar_shawl(f"brt_{s}_snow_tiger_mantle", 0.125, p_snow_pelt, [coat_tr], drop=0.102, clearance=0.0145)
    _tag_pbr(pelt_mantle, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.0, fur="trim")

    fur_rolls: List[Part] = []
    for sgn_s, tag_s in ((-1.0, "r"), (1.0, "l")):
        f_pts = []
        for k_f in range(8):
            uf = k_f / 7.0
            zz = (core.TOP - 0.028) * (1.0 - uf) + (core.WAIST + 0.024) * uf
            xx = sgn_s * (0.095 * (1.0 - uf) + 0.056 * uf)
            pf_pt, nf_v = lib.anchor_on_part([coat_tr, pelt_mantle], [xx, -0.18, zz], sink=-0.010)
            f_pts.append(pf_pt.tolist())
        f_roll = _strip(f"brt_{s}_fur_lapel_{tag_s}", f_pts, [0.052] * 8, [sgn_s * 0.25, -1.0, 0.0], p_snow_pelt, thick=0.015)
        _tag_pbr(f_roll, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.0, fur="trim")
        fur_rolls.append(f_roll)

    # 5 curved ivory sabercat fangs/claws along each outer deltoid rim of the snow-tiger mantle
    claws: List[Part] = []
    R_m, C_m = pelt_mantle.P.shape[:2]
    angs_m = np.linspace(0.0, 2.0 * math.pi, C_m, endpoint=False)
    for side_sgn, side_tag in ((1.0, "l"), (-1.0, "r")):
        # Front-to-lateral deltoid arc
        for kc, target_ang in enumerate((1.15, 1.48, 1.82, 2.15, 2.48)):
            ang_use = target_ang if side_sgn > 0 else (2.0 * math.pi - target_ang)
            ci = int(np.argmin(np.abs((angs_m - ang_use + math.pi) % (2.0 * math.pi) - math.pi)))
            p_rim = pelt_mantle.P[R_m - 2, ci].copy()
            c_sp = spine_at(min(float(p_rim[2]), core.TOP - 0.02))
            u_rad = p_rim - c_sp
            u_rad[2] = 0.0
            u_rad /= max(float(np.linalg.norm(u_rad)), 1e-6)
            c0 = p_rim - u_rad * 0.002 + np.array([0.0, 0.0, 0.004])
            c1 = p_rim + u_rad * 0.022 + np.array([0.0, -0.005, -0.026])
            c2 = p_rim + u_rad * 0.016 + np.array([0.0, -0.008, -0.058])
            cl = horn(f"brt_{s}_claw_{side_tag}_{kc}", [c0, c1, c2], 0.0125, 0.0022, p_fang, n=8, rows=6, role="band")
            cl.no_conform = True
            claws.append(cl)

    # Diagonal brown leather quiver-baldric + wide crimson-inset belt + golden tiger-fang buckle + left-hip brass scroll cylinder & crimson tassel
    baldric = lib.proud_sash_baldric(f"brt_{s}_baldric", p_baldric, [coat_tr, pelt_mantle], width=0.052)
    belt = lib.proud_waist_belt(f"brt_{s}_belt", core.WAIST - 0.036, core.WAIST + 0.034, p_belt, [coat_tr, lapel_r, lapel_l, baldric, *fur_rolls])
    p_bkl, n_bkl = lib.anchor_on_part(belt, [0.0, -0.22, core.WAIST - 0.001], sink=-0.006)
    belt_clasp = rosette(f"brt_{s}_tiger_clasp", p_bkl, n_bkl, np.array([1.0, 0.0, 0.0]), 0.028, p_gold, n=12, thick=0.014)
    belt_clasp.role = "band"
    belt_clasp.no_conform = True

    p_hip_l, n_hip_l = lib.anchor_on_part(belt, [0.16, -0.05, core.WAIST - 0.025], sink=-0.018)
    scroll_cyl = lib.capped_tube(
        f"brt_{s}_scroll_cyl",
        [p_hip_l + np.array([-0.010, -0.055, -0.022]), p_hip_l + np.array([0.018, 0.065, 0.026])],
        0.024,
        0.024,
        p_gold,
        n=12,
    )
    scroll_cyl.role = "band"
    scroll_cyl.no_conform = True
    tassel_strip = _strip(
        f"brt_{s}_scroll_tassel",
        [
            (p_hip_l + np.array([0.008, -0.025, -0.030])).tolist(),
            (p_hip_l + np.array([0.020, -0.035, -0.105])).tolist(),
            (p_hip_l + np.array([0.028, -0.030, -0.185])).tolist(),
        ],
        [0.014, 0.026, 0.034],
        [1.0, -0.3, 0.0],
        p_crimson,
        thick=0.006,
    )

    torso_ent = _compile_pc_piece(
        f"brt_{s}_huntress_coat",
        "Snow-Tiger Pelt Mantle, Fang-Rimmed Indigo Coat & Scroll Belt",
        "torso",
        [
            coat_tr,
            stand_collar(f"brt_{s}_inner_col", p_white_fur, high=0.020),
            *coat_slvs,
            lapel_l,
            lapel_r,
            pelt_mantle,
            *fur_rolls,
            *claws,
            baldric,
            belt,
            belt_clasp,
            scroll_cyl,
            tassel_strip,
        ],
    )
    items.append(torso_ent)

    # --- 3. GLOVES (`brt_{s}_huntress_bracers`) ---
    p_bracer = leathery(P(
        "brt_crimson", 0.04,
        bands=[
            B("top", 0.0, 0.10, "solid", "brt_dark_leather"),
            B("bottom", 0.0, 0.12, "solid", "brt_dark_leather"),
            B("bottom", 0.34, 0.42, "solid", "brt_dark_leather"),
            B("bottom", 0.64, 0.72, "solid", "brt_dark_leather"),
        ],
        panels=[PN(0.0, 1.0, "brp_trim", "brt_crimson_dark", "brt_crimson", 0.18)],
        fabric="leather.cuir_bouilli",
    ))
    glv_parts: List[Part] = []
    # Articulated crimson leather archer gloves + cross-strapped crimson/black bracers + plush white elbow fur cuffs!
    raw_glv = list(full_gloves(f"brt_{s}_glv_base", p_bracer, p_crimson, finger_paint=p_crimson, f0=0.30, ease=0.0135))
    for pt in raw_glv:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side_nm = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side_nm, p_bracer, f0=0.30, f1=1.00, ease=0.0135, flare=0.004, rows=10, n=28)
            c28.role = "cuff"
            c28.side = side_nm[0]
            Rc = c28.P.shape[0]
            for ri in range(Rc):
                ctr = c28.P[ri].mean(axis=0)
                d = c28.P[ri] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if ri == Rc - 1:
                    c28.P[ri] = ctr + d * 0.62
                else:
                    c28.P[ri] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
            glv_parts.append(c28)
            # Plush snow-white tiger-fur cuff at upper forearm (below elbow so bare biceps show cleanly!)
            fcuff = sleeve(f"brt_{s}_fur_cuff_{side_nm[0]}", side_nm, p_white_fur, f0=0.22, f1=0.38, ease=0.022, flare=0.007, rows=6, n=28)
            fcuff.role = "cuff"
            fcuff.side = side_nm[0]
            fcuff.no_conform = True
            _tag_pbr(fcuff, fur="trim")
            glv_parts.append(fcuff)
        else:
            glv_parts.append(pt)
    items.append(
        _compile_pc_piece(
            f"brt_{s}_huntress_bracers",
            "Snow-Fur Elbow Cuffs & Cross-Corded Crimson Archer Bracers",
            "gloves",
            glv_parts,
        )
    )

    # --- 4. LEGS (`brt_{s}_huntress_skirts`, `legged=True`) & 5. FEET (`brt_{s}_huntress_boots`) ---
    p_boot_shaft = leathery(P(
        "brt_midnight", 0.04,
        bands=[
            B("top", 0.0, 0.18, "brp_plaque", "brt_tiger_gold", "brt_midnight", 0.35),
            B("bottom", 0.22, 0.32, "solid", "brt_dark_leather"),
        ],
        fabric="leather.polished",
    ))
    tr_legs, bt_feet = lib.tucked_trousers_and_boots(
        f"brt_{s}_huntress_skirts",
        f"brt_{s}_huntress_boots",
        p_trouser,
        p_boot_shaft,
        p_boot_shaft,
        paint_cuff=p_white_fur,
        bag=0.010,
        boot_top=0.44,
    )
    for bp in bt_feet:
        if "_cuff_" in getattr(bp, "name", ""):
            _tag_pbr(bp, fur="trim")
        elif "_shaft_" in getattr(bp, "name", ""):
            # Slight +3mm upper-calf boost so trousers never peek in Walk!
            Rs_h = bp.P.shape[0]
            for ri_s in range(max(0, Rs_h - 3)):
                ctr_s = bp.P[ri_s].mean(axis=0)
                d_s = bp.P[ri_s] - ctr_s
                nrm_s = np.linalg.norm(d_s, axis=1, keepdims=True)
                bp.P[ri_s] = ctr_s + d_s * ((nrm_s + 0.0032) / np.maximum(nrm_s, 1e-6))

    # Split knee-length midnight-indigo coat-skirts with silver key-fretwork trim + snow-tiger fur waist-peplum!
    fur_peplum = _fur_collar_ruff(
        f"brt_{s}_fur_peplum",
        core.CROTCH + 0.015,
        core.WAIST + 0.018,
        p_snow_pelt,
        tr_legs,
        clearance=0.015,
        jagged_amp=0.018,
        fur_kind="trim",
    )
    _tag_pbr(fur_peplum, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.0)

    # Build wide left & right split archer coat-skirt panels (leaving front & back center split open!)
    skirt_parts: List[Part] = [fur_peplum]
    z_sk_top = core.WAIST - 0.010
    z_sk_bot = core.KNEE - 0.035
    R_sk, C_sk = 12, 18
    for side_sgn, side_tag in ((1.0, "l"), (-1.0, "r")):
        # Azimuth sweep from front-split edge (an = ±0.26 rad from -Y front) around hip to rear-split (an = ±(pi - 0.24))
        Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
        az_seq = np.linspace(0.24, math.pi - 0.20, C_sk) * side_sgn
        if side_sgn < 0:
            az_seq = az_seq[::-1]
        for ri in range(R_sk):
            vf = ri / float(R_sk - 1)
            zz = z_sk_top * (1.0 - vf) + z_sk_bot * vf
            c2 = spine_at(max(zz, core.CROTCH))[:2]
            flare_r = 0.022 + 0.072 * (vf ** 1.15)
            for cj, az in enumerate(az_seq):
                ux, uy = math.sin(az), -math.cos(az)
                # Query underlying trouser radius at zz
                r_base = 0.135 + 0.025 * abs(ux)
                for tp in tr_legs:
                    pts_t = tp.P.reshape(-1, 3)
                    m_z = np.abs(pts_t[:, 2] - zz) <= 0.035
                    if m_z.any():
                        dv = pts_t[m_z][:, :2] - c2[None, :]
                        dr = np.hypot(dv[:, 0], dv[:, 1])
                        cs = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6)
                        if (cs >= math.cos(0.35)).any():
                            r_base = max(r_base, float(dr[cs >= math.cos(0.35)].max()))
                rr = r_base + flare_r
                Q_sk[ri, cj] = [c2[0] + ux * rr, c2[1] + uy * rr, zz]
        sk_pt = _solidify_keep_fabric(
            f"brt_{s}_split_skirt_{side_tag}",
            Q_sk,
            p_skirt,
            ref_origin=np.array([0.0, 0.0, 0.5 * (z_sk_top + z_sk_bot)]),
            thick=0.0042,
            rim_lip=0.0016,
            role="band",
        )
        _tag_pbr(sk_pt, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.0)
        skirt_parts.append(sk_pt)

        # Crisp silver-white key-fretwork vertical front border strip along the split edge!
        f_col = 0 if side_sgn > 0 else (C_sk - 1)
        fret_pts = [(Q_sk[ri, f_col] + np.array([side_sgn * 0.002, -0.004, 0.0])).tolist() for ri in range(R_sk)]
        fret_st = _strip(f"brt_{s}_fret_border_{side_tag}", fret_pts, [0.022] * R_sk, [side_sgn * 0.25, -1.0, 0.0], p_fret, role="band", thick=0.0040)
        skirt_parts.append(fret_st)

    # Central dark charcoal hanging belt-tab between the split skirts
    tab_pts = []
    for kt in range(6):
        ut = kt / 5.0
        zz = (core.WAIST - 0.020) * (1.0 - ut) + (core.KNEE + 0.11) * ut
        tab_pts.append([0.0, -0.145 - 0.018 * ut, zz])
    skirt_parts.append(_strip(f"brt_{s}_center_tab", tab_pts, [0.036] * 6, [0.0, -1.0, 0.0], p_trouser, role="band", thick=0.004))

    items.append(
        _compile_pc_piece(
            f"brt_{s}_huntress_skirts",
            "Fret-Bordered Split Indigo Coat-Skirts, Fur Peplum & Hunting Trews",
            "legs",
            tr_legs + skirt_parts,
            legged=True,
        )
    )

    # Add sculpted 3D golden beast-snout toe-caps + vertical gold shin piping onto `brt_{s}_huntress_boots`!
    for s_tag, s_full in (("L", "Left"), ("R", "Right")):
        foot_pt = next((p for p in bt_feet if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
        if foot_pt is not None:
            v_ft = foot_pt.P.reshape(-1, 3)
            i_toe = int(np.argmin(v_ft[:, 1]))
            p_tip = v_ft[i_toe].copy()
            cap_blob = blob(
                f"brt_{s}_gold_toecap_{s_tag}",
                np.array([p_tip[0], p_tip[1] + 0.022, max(0.024, p_tip[2] + 0.010)]),
                (0.056, 0.054, 0.036),
                p_gold,
                n=12,
                rows=6,
                out=np.array([0.0, -1.0, 0.25]),
                rigid_joint=s_full + "ToeBase",
                role="cuff",
            )
            cap_blob.side = s_tag
            bt_feet.append(cap_blob)
    items.append(
        _compile_pc_piece(
            f"brt_{s}_huntress_boots",
            "Snow-Fur-Cuffed Indigo & Gold-Piped Beast-Toe Archer Boots",
            "feet",
            bt_feet,
        )
    )

    # --- 6. BACK (`brt_{s}_huntress_quiver`) ---
    # Snow-tiger dorsal pelt back-drape + angled leather quiver packed with 6 crimson-fletched arrows!
    q_parts = lib.build_quiver_or_case_back(
        f"brt_{s}_huntress_quiver",
        torso_ent,
        p_snow_pelt,
        p_baldric,
        p_gold,
        fletch_paint=p_crimson,
        n_projectiles=6,
        tilt_x=-0.13,
    )
    _tag_pbr(q_parts[0], pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.0, fur="trim")
    # Add lush tapered dorsal snow-tiger pelt tail hanging behind lumbar below the quiver pad!
    pad_c = q_parts[0].P.reshape(-1, 3).mean(axis=0)
    pelt_tail = _strip(
        f"brt_{s}_dorsal_pelt_tail",
        [
            [0.0, float(pad_c[1]) + 0.012, float(pad_c[2]) + 0.05],
            [0.0, float(pad_c[1]) + 0.022, core.WAIST + 0.04],
            [0.0, float(pad_c[1]) + 0.032, core.WAIST - 0.08],
        ],
        [0.19, 0.21, 0.14],
        [0.0, 1.0, 0.0],
        p_snow_pelt,
        rigid_joint="Spine2",
        role="drape",
        thick=0.016,
    )
    _tag_pbr(pelt_tail, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.0, fur="trim")
    q_parts.append(pelt_tail)
    items.append(
        _compile_pc_piece(
            f"brt_{s}_huntress_quiver",
            "Snow-Tiger Dorsal Pelt & Crimson-Fletched Hunting Quiver",
            "back",
            q_parts,
        )
    )
    return items


# ===========================================================================================================
# 3. HERO 2: `pc_styv_mammoth_brawler` (`brm_{m,f}_*`)
# ===========================================================================================================

def build_styv_brawler_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_magenta_fur = P(
        "brm_magenta_fur", 0.06,
        bands=[B("bottom", 0.0, 0.28, "brp_sabercat", "brm_magenta_deep", "brm_magenta_bright", 0.26)],
        panels=[PN(0.0, 1.0, "brp_sabercat", "brm_magenta_deep", "brm_magenta_fur", 0.22)],
        fabric="fur.yak",
    )
    p_champ_belt = leathery(P(
        "brm_rawhide_belt", 0.05,
        panels=[PN(0.0, 1.0, "brp_pazyryk", "brm_dark_codpiece", "brm_rawhide_belt", 0.24)],
        fabric="leather.cuir_bouilli",
    ))
    p_breeches = leathery(P(
        "brm_mammoth_hide", 0.06,
        panels=[PN(0.05, 0.95, "brp_saddle", "brm_dark_codpiece", "brm_mammoth_hide", 0.22)],
        fabric="leather.calf.tooled",
    ))
    p_codpiece = leathery(P(
        "brm_dark_codpiece", 0.05,
        bands=[B("top", 0.0, 0.16, "solid", "brm_brass_warm")],
        panels=[PN(0.0, 1.0, "brp_plaque", "brm_mammoth_hide", "brm_dark_codpiece", 0.18)],
        fabric="leather.cuir_bouilli",
    ))
    p_boot = leathery(P(
        "brm_boot_leather", 0.05,
        bands=[
            B("bottom", 0.30, 0.44, "solid", "brm_dark_codpiece"),
            B("bottom", 0.56, 0.70, "solid", "brm_dark_codpiece"),
        ],
        panels=[PN(0.0, 1.0, "brp_saddle", "brm_dark_codpiece", "brm_boot_leather", 0.22)],
        fabric="leather.boot",
    ))
    p_ivory = P("brm_mammoth_ivory", 0.03, panels=[PN(0.0, 1.0, "brp_bone_inlay", "brm_rawhide_belt", "brm_mammoth_ivory", 0.16)], fabric="armor.osteoderm.scute")
    p_scar = leathery(P("brm_scar_ridge", 0.04, fabric="leather.buckskin"))

    # --- 1. HEAD (`brm_{s}_styv_brows`, `covers_hair=True, covers_face=False`) ---
    # Shaved bald scalp (`covers_hair=True` hides hair while preserving his giant magenta handlebar `beard`!)
    # + sculpted 3D flared bushy hot-magenta eyebrows + Mammoth-pit brow scar!
    a, b, up, bk, left, _, f_eyes, f_brow, _, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = max(0.16, float(np.linalg.norm(b - a)))

    head_parts: List[Part] = []
    f_b_use = max(float(f_eyes) + 0.065, float(f_brow) - 0.010)
    for side_sgn, side_tag in ((-1.0, "l"), (1.0, "r")):
        # Outside-in raycast across the supraorbital ridge from medial glabella to flared lateral temple!
        brow_pts = []
        for kb, (x_frac, dz_f, flare_out) in enumerate((
            (0.16, -0.008, 0.005),
            (0.45,  0.002, 0.008),
            (0.82,  0.010, 0.011),
            (1.18,  0.020, 0.015),
            (1.42,  0.032, 0.020),
        )):
            px_lat = side_sgn * max(float(x_eye), 0.031) * x_frac
            c_ax = a_mid + up * ((f_b_use + dz_f) * h_sp) + rgt * px_lat
            d_ray = (fwd + rgt * (side_sgn * 0.28 * x_frac))
            d_ray /= np.linalg.norm(d_ray)
            t_in = first_hit(c_ax + d_ray * 0.28, -d_ray, maxd=0.28, bvh=core.BVH)
            r_sk = (0.28 - float(t_in)) if (t_in is not None and 0.035 < (0.28 - float(t_in)) < 0.185) else 0.105
            brow_pts.append(c_ax + d_ray * (r_sk + flare_out))

        main_brow = horn(
            f"brm_{s}_magenta_brow_{side_tag}",
            brow_pts,
            0.0110,
            0.0045,
            p_magenta_fur,
            n=10,
            rows=9,
            rigid_joint="Head",
        )
        head_parts.append(main_brow)

        # Secondary upper flared tuft spike at lateral brow tip (gives that unmistakable fierce anime/concept wing!)
        tuft = horn(
            f"brm_{s}_brow_tuft_{side_tag}",
            [
                brow_pts[2] + up * 0.003,
                brow_pts[3] + up * 0.010 + rgt * (side_sgn * 0.005),
                brow_pts[4] + up * 0.018 + rgt * (side_sgn * 0.008),
            ],
            0.0080,
            0.0022,
            p_magenta_fur,
            n=8,
            rows=6,
            rigid_joint="Head",
        )
        head_parts.append(tuft)

    # Diagonal Mammoth-pit battle scar ridge across left forehead
    sc_pts = []
    for ks, (xf, zf) in enumerate(((-0.020, f_b_use + 0.045), (-0.036, f_b_use + 0.105), (-0.048, f_b_use + 0.160))):
        c_sc = a_mid + up * (zf * h_sp) + rgt * xf
        d_sc = fwd - rgt * 0.22
        d_sc /= np.linalg.norm(d_sc)
        th = first_hit(c_sc + d_sc * 0.26, -d_sc, maxd=0.26, bvh=core.BVH)
        r_s = (0.26 - float(th)) if (th is not None and 0.04 < (0.26 - float(th)) < 0.18) else 0.106
        sc_pts.append((c_sc + d_sc * (r_s + 0.0018)).tolist())
    head_parts.append(_strip(f"brm_{s}_brow_scar", sc_pts, [0.005, 0.006, 0.004], [0.0, -1.0, 0.2], p_scar, rigid_joint="Head", thick=0.0026))

    items.append(
        _compile_pc_piece(
            f"brm_{s}_styv_brows",
            "Shaved Bald Brawler Crown & Flared Hot-Magenta Mammoth Brows",
            "head",
            head_parts,
            covers_hair=True,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`brm_{s}_styv_belt`, `open_torso=True`) ---
    # Completely bare muscular upper torso & arms on `m` (modest stitched mammoth-hide chest-wrap on `f` only)
    # + wide olive-tan rawhide champion's belt framed TOP and BOTTOM by shaggy hot-magenta mammoth-fur ruffs!
    torso_parts: List[Part] = []
    if s == "f":
        p_f_wrap = leathery(P(
            "brm_dark_codpiece", 0.05,
            bands=[B("top", 0.0, 0.022, "solid", "brm_magenta_fur")],
            fabric="leather.cuir_bouilli",
        ))
        chest_band = torso_tube(f"brm_{s}_chest_wrap", core.CHEST + 0.056, core.CHEST - 0.068, 0.019, p_f_wrap, n=48, rows=9)
        torso_parts.append(chest_band)

    champ_belt = lib.proud_waist_belt(f"brm_{s}_champ_belt", core.WAIST - 0.032, core.WAIST + 0.036, p_champ_belt, None)
    _tag_pbr(champ_belt, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.0)
    top_ruff = _fur_collar_ruff(
        f"brm_{s}_belt_fur_top",
        core.WAIST + 0.026,
        core.WAIST + 0.068,
        p_magenta_fur,
        [champ_belt],
        clearance=0.016,
        jagged_amp=0.019,
        fur_kind="trim",
    )
    bot_ruff = _fur_collar_ruff(
        f"brm_{s}_belt_fur_bot",
        core.WAIST - 0.074,
        core.WAIST - 0.024,
        p_magenta_fur,
        [champ_belt],
        clearance=0.016,
        jagged_amp=0.021,
        fur_kind="trim",
    )
    torso_parts.extend([top_ruff, bot_ruff, champ_belt])
    torso_ent = _compile_pc_piece(
        f"brm_{s}_styv_belt",
        "Magenta-Mammoth-Fur-Rimmed Rawhide Brawler Champion Belt",
        "torso",
        torso_parts,
        open_torso=True,
    )
    items.append(torso_ent)

    # --- 3. GLOVES (`brm_{s}_styv_knuckles`) ---
    # Ultra-low rawhide wrist-cords leaving his huge muscular bare forearms & bare brawler fists 100% exposed!
    wrist_cords: List[Part] = []
    for side_nm in (L, R):
        wc = sleeve(f"brm_{s}_wrist_cord_{side_nm[0]}", side_nm, p_codpiece, f0=0.85, f1=0.95, ease=0.0075, flare=0.001, rows=4, n=24)
        wc.role = "cuff"
        wc.side = side_nm[0]
        wrist_cords.append(wc)
    items.append(
        _compile_pc_piece(
            f"brm_{s}_styv_knuckles",
            "Minimal Rawhide Pit-Brawler Wrist Thongs",
            "gloves",
            wrist_cords,
        )
    )

    # --- 4. LEGS (`brm_{s}_styv_breeches`, `legged=True`) & 5. FEET (`brm_{s}_styv_boots`) ---
    tr_b, bt_b = lib.tucked_trousers_and_boots(
        f"brm_{s}_styv_breeches",
        f"brm_{s}_styv_boots",
        p_breeches,
        p_boot,
        p_boot,
        paint_cuff=p_magenta_fur,
        bag=0.016,
        boot_top=0.40,
    )
    _tag_pbr(tr_b, pattern="beast-riders/saddle", pat_albedo_mix=0.0)

    # Riveted dark-leather V-shaped groin/codpiece guard + diagonal thigh harness straps!
    R_cd, C_cd = 9, 13
    Q_cd = np.zeros((R_cd, C_cd, 3), dtype=np.float64)
    for ri in range(R_cd):
        vf = ri / float(R_cd - 1)
        zz = (core.WAIST - 0.015) * (1.0 - vf) + (core.CROTCH - 0.012) * vf
        half_w = 0.088 * (1.0 - 0.62 * vf)
        c2 = spine_at(max(zz, core.CROTCH))[:2]
        for cj in range(C_cd):
            uf = (cj / float(C_cd - 1)) * 2.0 - 1.0
            xx = uf * half_w
            p_anch, _ = lib.anchor_on_part(tr_b, [xx, -0.20, zz], sink=-0.0065)
            cup_bulge = -0.010 * math.sin(math.pi * vf) * (1.0 - uf * uf)
            Q_cd[ri, cj] = [xx, float(p_anch[1]) + cup_bulge, zz]
    cod_pt = _solidify_keep_fabric(
        f"brm_{s}_v_codpiece",
        Q_cd,
        p_codpiece,
        ref_origin=np.array([0.0, 0.0, 0.5 * (core.WAIST + core.CROTCH)]),
        thick=0.0050,
        rim_lip=0.0020,
        role="band",
    )
    legs_extra: List[Part] = [cod_pt]
    for sgn_t, tag_t in ((-1.0, "r"), (1.0, "l")):
        st_pts = []
        for kt in range(5):
            ut = kt / 4.0
            zz = (core.WAIST - 0.025) * (1.0 - ut) + (core.CROTCH + 0.005) * ut
            xx = sgn_t * (0.125 * (1.0 - ut) + 0.042 * ut)
            pa, _ = lib.anchor_on_part(tr_b, [xx, -0.18, zz], sink=-0.0055)
            st_pts.append(pa.tolist())
        legs_extra.append(_strip(f"brm_{s}_hip_strap_{tag_t}", st_pts, [0.024] * 5, [sgn_t * 0.3, -1.0, 0.0], p_codpiece, thick=0.0045))

    items.append(
        _compile_pc_piece(
            f"brm_{s}_styv_breeches",
            "Stitched Mammoth-Hide Brawler Breeches & Riveted Codpiece Guard",
            "legs",
            tr_b + legs_extra,
            legged=True,
        )
    )

    # Boost knee magenta-fur cuffs + add second shaggy hot-magenta mammoth-fur ankle ruff on `brm_{s}_styv_boots`!
    for bp in bt_b:
        nm = getattr(bp, "name", "")
        if "_cuff_" in nm:
            _tag_pbr(bp, fur="trim")
            # Flair & jag the knee fur cuff so it bursts out shaggy like the painting!
            Rc, Cc = bp.P.shape[:2]
            angs_c = np.linspace(0.0, 2.0 * math.pi, Cc, endpoint=False)
            for ri in range(Rc):
                ctr = bp.P[ri].mean(axis=0)
                d = bp.P[ri] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                flare_k = 0.012 + 0.008 * (1.0 - ri / max(Rc - 1, 1))
                bp.P[ri] = ctr + d * ((nrm + flare_k) / np.maximum(nrm, 1e-6))
                if ri in (0, Rc - 1):
                    for cj, an in enumerate(angs_c):
                        bp.P[ri, cj, 2] += 0.011 * math.sin(8.0 * an)
            bp.no_conform = True

    for s_tag, s_full in (("L", "Left"), ("R", "Right")):
        sh_pt = next((p for p in bt_b if getattr(p, "name", "").endswith(f"_shaft_{s_tag}")), None)
        if sh_pt is not None:
            Rs, Cs = sh_pt.P.shape[:2]
            # Rows above the malleolus (strictly above z = 0.065 m so lower vamp/sole welt is untouched)
            r_lo = max(1, Rs - 5)
            r_hi = max(r_lo + 2, Rs - 1)
            Q_ank = sh_pt.P[r_lo:r_hi].copy()
            angs_a = np.linspace(0.0, 2.0 * math.pi, Cs, endpoint=False)
            for ri in range(Q_ank.shape[0]):
                ctr = Q_ank[ri].mean(axis=0)
                d = Q_ank[ri] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                loft_a = 0.014 * math.sin(math.pi * (ri + 0.4) / max(Q_ank.shape[0], 1)) + 0.008
                Q_ank[ri] = ctr + d * ((nrm + loft_a) / np.maximum(nrm, 1e-6))
                for cj, an in enumerate(angs_a):
                    Q_ank[ri, cj, 2] += 0.007 * math.cos(7.0 * an)
            ank_ruff = Part(f"brm_{s}_ankle_fur_{s_tag}", Q_ank, True, ["body"] * len(Q_ank), p_magenta_fur, role="cuff", side=s_tag)
            ank_ruff.no_conform = True
            _tag_pbr(ank_ruff, fur="trim")
            bt_b.append(ank_ruff)

    items.append(
        _compile_pc_piece(
            f"brm_{s}_styv_boots",
            "Double-Magenta-Fur-Cuffed Cross-Strapped Mammoth Boots",
            "feet",
            bt_b,
        )
    )

    # --- 6. BACK (`brm_{s}_styv_trophy`) ---
    # Compact lumbar belt-level mammoth-ivory clasp & magenta cord knot (keeps his huge muscular upper back 100% open!)
    pad_l, oc_l = lib.dorsal_pack_pad(
        f"brm_{s}_styv_trophy",
        torso_ent,
        p_champ_belt,
        w_pad=0.14,
        h_pad=0.068,
        z_center=core.WAIST + 0.004,
        gap=0.012,
        thick=0.020,
    )
    pad_l.rigid_joint = "Spine"
    tusk_l = horn(
        f"brm_{s}_lumbar_tusk_l",
        [oc_l + np.array([0.01, 0.010, 0.0]), oc_l + np.array([-0.055, 0.018, 0.012]), oc_l + np.array([-0.105, 0.010, 0.036])],
        0.016,
        0.004,
        p_ivory,
        n=10,
        rows=7,
        rigid_joint="Spine",
        role="drape",
    )
    tusk_r = horn(
        f"brm_{s}_lumbar_tusk_r",
        [oc_l + np.array([-0.01, 0.010, 0.0]), oc_l + np.array([0.055, 0.018, 0.012]), oc_l + np.array([0.105, 0.010, 0.036])],
        0.016,
        0.004,
        p_ivory,
        n=10,
        rows=7,
        rigid_joint="Spine",
        role="drape",
    )
    knot_m = blob(f"brm_{s}_lumbar_knot", oc_l + np.array([0.0, 0.014, 0.0]), (0.065, 0.038, 0.052), p_magenta_fur, n=12, rows=6, out=np.array([0.0, 1.0, 0.0]), rigid_joint="Spine", role="drape")
    for dp in (tusk_l, tusk_r, knot_m):
        dp.no_conform = True
    _tag_pbr(knot_m, fur="trim")
    items.append(
        _compile_pc_piece(
            f"brm_{s}_styv_trophy",
            "Lumbar Mammoth-Ivory Tusk Clasp & Magenta Fur Knot",
            "back",
            [pad_l, tusk_l, tusk_r, knot_m],
        )
    )
    return items


# ===========================================================================================================
# 4. HERO 3: `pc_landcrab_trapper` (`brc_{m,f}_*`)
# ===========================================================================================================

def build_landcrab_trapper_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_kasa = P(
        "brc_reed_khaki", 0.06,
        bands=[
            B("bottom", 0.0, 0.10, "solid", "brc_reed_dark"),
            B("top", 0.0, 0.14, "solid", "brc_reed_dark"),
        ],
        panels=[PN(0.0, 1.0, "brp_awning", "brc_reed_dark", "brc_reed_khaki", 0.28)],
        fabric="straw.reed.plaited",
    )
    p_chitin_dark = P(
        "brc_reed_dark", 0.04,
        panels=[PN(0.0, 1.0, "brp_crab_lacquer", "brc_crab_boot", "brc_reed_dark", 0.22)],
        fabric="leather.chitin.carapace",
    )
    p_cowl = P("brc_cowl_moss", 0.07, fabric="cloth.weave.burlap")
    p_cobalt = P("brc_cobalt_paint", 0.04, fabric="cloth.plain")
    p_carapace_chest = P(
        "brc_amber_shell", 0.05,
        bands=[B("top", 0.0, 0.16, "solid", "brc_moss_shell")],
        panels=[PN(0.0, 1.0, "brp_crab_lacquer", "brc_moss_shell", "brc_amber_shell", 0.34)],
        fabric="leather.chitin.carapace",
    )
    p_kelp_shawl = P(
        "brc_kelp_shawl", 0.06,
        bands=[B("bottom", 0.0, 0.24, "brp_claw_tap", "brc_rust_fringe", "brc_kelp_shawl", 0.30)],
        panels=[PN(0.06, 0.94, "brp_cloth_2", "brc_kelp_charcoal", "brc_kelp_shawl", 0.22)],
        fabric="cloth.kelp.oilskin",
    )
    p_under_wrap = P("brc_kelp_charcoal", 0.06, fabric="cloth.seaweed")
    p_barnacle = P("brc_barnacle_pale", 0.04, panels=[PN(0.0, 1.0, "brp_bone_inlay", "brc_amber_shell", "brc_barnacle_pale", 0.18)], fabric="armor.osteoderm.scute")
    p_cord = P("brc_vine_cord", 0.06, fabric="straw.plaited")
    p_brass = P("brc_tarnished_brass", 0.04, panels=[PN(0.0, 1.0, "brp_plaque", "brc_reed_dark", "brc_tarnished_brass", 0.20)], fabric="metal.bronze.verdigris")
    p_loin = leathery(P("brc_loin_hide", 0.06, fabric="leather.cuir_bouilli"))
    p_legging = P(
        "brc_swamp_legging", 0.06,
        panels=[PN(0.0, 1.0, "brp_cloth_2", "brc_cowl_moss", "brc_swamp_legging", 0.26)],
        fabric="cloth.kelp.oilskin",
    )
    p_crab_boot = P(
        "brc_crab_boot", 0.04,
        bands=[B("top", 0.0, 0.14, "solid", "brc_tarnished_brass")],
        panels=[PN(0.0, 1.0, "brp_crab_lacquer", "brc_reed_dark", "brc_crab_boot", 0.28)],
        fabric="leather.chitin.carapace",
    )
    p_cloak = P(
        "brc_kelp_charcoal", 0.06,
        bands=[
            B("bottom", 0.0, 0.12, "solid", "brc_kelp_charcoal"),
            B("bottom", 0.16, 0.22, "solid", "brc_tide_ochre"),
            B("bottom", 0.28, 0.33, "solid", "brc_tide_ochre"),
            B("bottom", 0.40, 0.44, "solid", "brc_tide_ochre"),
        ],
        panels=[PN(0.08, 0.92, "brp_awning", "brc_kelp_shawl", "brc_kelp_charcoal", 0.20)],
        fabric="cloth.weave.burlap",
    )

    # --- 1. HEAD (`brc_{s}_trapper_kasa`, `covers_hair=True, covers_face=False`) ---
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = max(0.16, float(np.linalg.norm(b - a)))

    # Draped olive-moss inner cowl framing temples & neck (open face!)
    cowl_pt = hood(f"brc_{s}_moss_cowl", p_cowl, ease=0.024, ease_low=0.042, open_front=0.92, low=-0.24, rows=12, n=36, peak=0.008, high=0.96)

    # Wide low-profile conical woven-reed `kasa` hat (~0.54 m diameter = 0.27 m radius, shallow marsh slope!)
    z_brim_base = a_mid + up * (max(float(f_brow) + 0.08, 0.72) * h_sp)
    z_apex = z_brim_base + up * 0.095
    R_k, C_k = 9, 44
    Q_kasa = np.zeros((R_k, C_k, 3), dtype=np.float64)
    angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
    for ri in range(R_k):
        uf = ri / float(R_k - 1)
        r_ring = 0.006 + (0.272 - 0.006) * (uf ** 0.92)
        drop_z = 0.095 * (uf ** 0.86)
        ctr_r = z_apex - up * drop_z
        for cj, an in enumerate(angs_k):
            d_rad = fwd * math.cos(an) + rgt * math.sin(an)
            weave_wobble = 0.003 * math.sin(4.0 * an) * uf
            Q_kasa[ri, cj] = ctr_r + d_rad * (r_ring + weave_wobble)
    kasa_cone = _solidify_keep_fabric(
        f"brc_{s}_spiked_kasa",
        Q_kasa,
        p_kasa,
        ref_origin=z_brim_base - up * 0.05,
        thick=0.0052,
        rim_lip=0.0022,
        rigid_joint="Head",
    )
    _tag_pbr(kasa_cone, pattern="beast-riders/awning", pat_albedo_mix=0.0)

    # 4 dark radially lashed reed-bark straps across top of the kasa + 12 dark chitin thorns/spikes!
    kasa_extras: List[Part] = []
    for k_lsh, an_l in enumerate((0.42, 1.95, 3.55, 5.10)):
        d_l = fwd * math.cos(an_l) + rgt * math.sin(an_l)
        st_pts = []
        for ri in range(1, R_k):
            uf = ri / float(R_k - 1)
            r_ring = 0.006 + (0.272 - 0.006) * (uf ** 0.92)
            drop_z = 0.095 * (uf ** 0.86)
            st_pts.append((z_apex - up * drop_z + d_l * r_ring + up * 0.0045).tolist())
        kasa_extras.append(_strip(f"brc_{s}_kasa_lash_{k_lsh}", st_pts, [0.018 + 0.016 * (i / 7.0) for i in range(R_k - 1)], up.tolist(), p_chitin_dark, rigid_joint="Head", thick=0.0035))

    for ks_i, (u_sp, an_sp) in enumerate((
        (0.32, 0.25), (0.34, 1.50), (0.32, 2.75), (0.34, 4.00), (0.32, 5.25),
        (0.62, 0.85), (0.64, 1.75), (0.62, 2.65), (0.64, 3.55), (0.62, 4.45), (0.64, 5.35), (0.62, 6.10),
    )):
        d_sp = fwd * math.cos(an_sp) + rgt * math.sin(an_sp)
        p_sp = z_apex - up * (0.095 * (u_sp ** 0.86)) + d_sp * (0.272 * (u_sp ** 0.92))
        n_sp = up * 0.86 + d_sp * 0.35
        n_sp /= np.linalg.norm(n_sp)
        kasa_extras.append(horn(f"brc_{s}_kasa_thorn_{ks_i}", [p_sp - n_sp * 0.002, p_sp + n_sp * 0.024], 0.0075, 0.0015, p_chitin_dark, n=7, rows=5, rigid_joint="Head"))

    # Angled bamboo/chitin under-brim support struts (visible beneath left & right brim in ref!)
    for sgn_st, tag_st in ((-1.0, "l"), (1.0, "r")):
        p_temple = a_mid + up * (0.56 * h_sp) + rgt * (sgn_st * 0.082) + fwd * 0.020
        p_brim_f = z_brim_base + rgt * (sgn_st * 0.185) + fwd * 0.115 - up * 0.012
        p_brim_b = z_brim_base + rgt * (sgn_st * 0.185) - fwd * 0.095 - up * 0.012
        kasa_extras.append(lib.capped_tube(f"brc_{s}_strut_f_{tag_st}", [p_temple, p_brim_f], 0.0055, 0.0045, p_chitin_dark, n=8, rigid_joint="Head"))
        kasa_extras.append(lib.capped_tube(f"brc_{s}_strut_b_{tag_st}", [p_temple, p_brim_b], 0.0055, 0.0045, p_chitin_dark, n=8, rigid_joint="Head"))

    # Cobalt-blue horizontal war-paint stripe across nose bridge & under-eyes (`+2.2 mm` outside-in facial raycast!)
    wp_pts = []
    f_wp = 0.5 * (float(f_nose) + float(f_eyes)) + 0.012
    for kw, az_w in enumerate(np.linspace(-0.46, 0.46, 11)):
        c_w = a_mid + up * (f_wp * h_sp)
        d_w = fwd * math.cos(az_w) + rgt * math.sin(az_w)
        th_w = first_hit(c_w + d_w * 0.28, -d_w, maxd=0.28, bvh=core.BVH)
        r_w = (0.28 - float(th_w)) if (th_w is not None and 0.035 < (0.28 - float(th_w)) < 0.190) else 0.112
        wp_pts.append((c_w + d_w * (r_w + 0.0024)).tolist())
    warpaint = _strip(f"brc_{s}_cobalt_warpaint", wp_pts, [0.014] * 11, fwd.tolist(), p_cobalt, rigid_joint="Head", thick=0.0022)

    items.append(
        _compile_pc_piece(
            f"brc_{s}_trapper_kasa",
            "Spiked Woven-Reed & Crab-Chitin Kasa, Moss Cowl & Cobalt War-Paint",
            "head",
            [cowl_pt, kasa_cone, *kasa_extras, warpaint],
            covers_hair=True,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`brc_{s}_trapper_mantle`) ---
    # Dark marsh-seaweed fitted bodice + asymmetric left-arm ragged kelp shawl (leaving wiry right arm bare!)
    under_tr = torso_tube(f"brc_{s}_marsh_bodice", core.TOP - 0.015, core.WAIST - 0.050, ease=0.018, paint=p_under_wrap, n=48, rows=19)
    a_l, e_l = J("LeftArm"), J("LeftForeArm")
    slv_left = limb_tube(
        f"brc_{s}_kelp_slv_L",
        None,
        None,
        0.024,
        p_kelp_shawl,
        n=24,
        rows=10,
        ease_end=0.018,
        start_back=0.055,
        path=[a_l, a_l + (e_l - a_l) * 0.78],
        bvh=core.BVH_A,
        rmax=0.138,
        role="sleeve",
        side="L",
    )
    # Thin marsh-reed cord band on upper right deltoid (leaving rest of wiry right arm bare!)
    a_r, e_r = J("RightArm"), J("RightForeArm")
    slv_right_band = limb_tube(
        f"brc_{s}_reed_armband_R",
        None,
        None,
        0.009,
        p_cord,
        n=22,
        rows=4,
        ease_end=0.008,
        start_back=0.015,
        path=[a_r + (e_r - a_r) * 0.06, a_r + (e_r - a_r) * 0.16],
        bvh=core.BVH_A,
        rmax=0.115,
        role="sleeve",
        side="R",
    )
    lib.pre_expand_trunk_for_sleeves(under_tr, [slv_left])

    # Mottled amber & swamp-moss barnacle-encrusted crab-carapace asymmetric chest-plate!
    R_cp, C_cp = 11, 17
    Q_cp = np.zeros((R_cp, C_cp, 3), dtype=np.float64)
    az_cp = np.linspace(-0.56, 0.72, C_cp)  # Asymmetric bias across front sternum & left ribs
    for ri in range(R_cp):
        vf = ri / float(R_cp - 1)
        zz = (core.TOP - 0.036) * (1.0 - vf) + (core.WAIST + 0.024) * vf
        c2 = spine_at(zz)[:2]
        pts_u = under_tr.P.reshape(-1, 3)
        mz = np.abs(pts_u[:, 2] - zz) <= 0.028
        sub_u = pts_u[mz] if mz.any() else pts_u
        for cj, az in enumerate(az_cp):
            ux, uy = math.sin(az), -math.cos(az)
            dv = sub_u[:, :2] - c2[None, :]
            dr = np.hypot(dv[:, 0], dv[:, 1])
            cs = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6)
            r_tr = float(dr[cs >= math.cos(0.32)].max()) if (cs >= math.cos(0.32)).any() else 0.135
            ridge = 0.006 * math.sin(math.pi * vf) * (0.6 + 0.4 * math.cos(5.0 * az))
            Q_cp[ri, cj] = [c2[0] + ux * (r_tr + 0.010 + ridge), c2[1] + uy * (r_tr + 0.010 + ridge), zz]
    carapace_plate = _solidify_keep_fabric(
        f"brc_{s}_crab_chestplate",
        Q_cp,
        p_carapace_chest,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0052,
        rim_lip=0.0020,
    )
    _tag_pbr(carapace_plate, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.18)

    # Sculpted pale barnacles encrusted across the crab-carapace chest-plate
    chest_barnacles: List[Part] = []
    for kb_i, (ri_b, cj_b) in enumerate(((2, 5), (3, 10), (5, 4), (6, 9), (7, 12), (8, 6))):
        pb_c = Q_cp[ri_b, cj_b].copy()
        n_b = np.array([pb_c[0], pb_c[1], 0.0])
        n_b /= max(float(np.linalg.norm(n_b)), 1e-6)
        b_cone = rosette(f"brc_{s}_chest_barnacle_{kb_i}", pb_c + n_b * 0.004, n_b, np.array([0.0, 0.0, 1.0]), 0.012, p_barnacle, n=8, thick=0.009)
        b_cone.role = "band"
        b_cone.no_conform = True
        chest_barnacles.append(b_cone)

    # Asymmetric draped dark-kelp left-shoulder shawl/pauldron (sweeping from neck across left shoulder & chest!)
    kelp_shawl = lib.proud_sash_baldric(f"brc_{s}_kelp_drape", p_kelp_shawl, [under_tr, carapace_plate], width=0.095, high=math.pi * 0.46)
    _tag_pbr(kelp_shawl, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.0)
    left_pauldron = pf.forged_pauldrons(f"brc_{s}_kelp_shld", p_kelp_shawl, trim_paint=p_cord, sides=("Left",), lames=3, haute_piece=False, ease=0.026)
    for lp in left_pauldron:
        lp.paint = dict(p_kelp_shawl)

    # Multi-looped marsh-vine cordage waist-belt + large tarnished-brass snare-ring + curved crab-claw spike & skewer at right hip!
    vine_belt = lib.proud_waist_belt(f"brc_{s}_vine_belt", core.WAIST - 0.036, core.WAIST + 0.032, p_loin, [under_tr, carapace_plate, kelp_shawl])
    cord_coils: List[Part] = []
    for kc_r, (zb_c, zt_c) in enumerate(((core.WAIST + 0.012, core.WAIST + 0.028), (core.WAIST - 0.012, core.WAIST + 0.004), (core.WAIST - 0.034, core.WAIST - 0.018))):
        coil = lib.proud_waist_belt(f"brc_{s}_vine_coil_{kc_r}", zb_c, zt_c, p_cord, [vine_belt])
        cord_coils.append(coil)

    # Snug posterior dorsal profile of bodice, shawl & cord-belt (+12..15mm off bare back) so dorsal marsh-cloak clears 100% cleanly!
    for bk_tuck_pt, clr_bk in ((under_tr, 0.012), (kelp_shawl, 0.0135), (vine_belt, 0.0145), *[(c_pt, 0.0165) for c_pt in cord_coils]):
        for ri_t in range(bk_tuck_pt.P.shape[0]):
            for cj_t in range(bk_tuck_pt.P.shape[1]):
                px_t, py_t, pz_t = float(bk_tuck_pt.P[ri_t, cj_t, 0]), float(bk_tuck_pt.P[ri_t, cj_t, 1]), float(bk_tuck_pt.P[ri_t, cj_t, 2])
                if py_t > 0.040 and abs(px_t) <= 0.155:
                    c_sp_t = spine_at(min(pz_t, core.TOP - 0.015))
                    d_xy = np.array([px_t - c_sp_t[0], py_t - c_sp_t[1], 0.0])
                    r_cur = math.hypot(d_xy[0], d_xy[1])
                    if r_cur > 1e-6:
                        h_b = first_hit(c_sp_t, d_xy / r_cur, bvh=core.BVH_T)
                        if h_b is not None and h_b < 0.22:
                            r_cap = float(h_b) + clr_bk
                            if r_cur > r_cap:
                                bk_tuck_pt.P[ri_t, cj_t, 0] = c_sp_t[0] + d_xy[0] * (r_cap / r_cur)
                                bk_tuck_pt.P[ri_t, cj_t, 1] = c_sp_t[1] + d_xy[1] * (r_cap / r_cur)

    p_ring, n_ring = lib.anchor_on_part(vine_belt, [-0.032, -0.20, core.WAIST - 0.004], sink=-0.010)
    snare_buckle = rosette(f"brc_{s}_snare_ring_bkl", p_ring, n_ring, np.array([1.0, 0.0, 0.0]), 0.034, p_brass, n=16, thick=0.009)
    snare_buckle.role = "band"
    snare_buckle.no_conform = True

    p_rhip, _ = lib.anchor_on_part(vine_belt, [-0.145, -0.06, core.WAIST - 0.022], sink=-0.012)
    claw_horn = horn(
        f"brc_{s}_hip_crab_claw",
        [
            p_rhip + np.array([0.005, 0.010, 0.008]),
            p_rhip + np.array([-0.042, -0.035, -0.045]),
            p_rhip + np.array([-0.088, -0.065, -0.068]),
        ],
        0.020,
        0.0035,
        p_barnacle,
        n=10,
        rows=7,
        role="band",
    )
    claw_horn.no_conform = True
    skewer_rod = lib.capped_tube(
        f"brc_{s}_hip_skewer",
        [p_rhip + np.array([0.04, -0.05, 0.05]), p_rhip + np.array([-0.14, -0.10, -0.09])],
        0.0045,
        0.0025,
        p_chitin_dark,
        n=8,
    )
    skewer_rod.role = "band"
    skewer_rod.no_conform = True

    torso_ent = _compile_pc_piece(
        f"brc_{s}_trapper_mantle",
        "Barnacle Crab-Carapace Chestplate, Asymmetric Kelp Shawl & Snare-Cord Belt",
        "torso",
        [
            under_tr,
            slv_left,
            slv_right_band,
            carapace_plate,
            *chest_barnacles,
            kelp_shawl,
            *left_pauldron,
            vine_belt,
            *cord_coils,
            snare_buckle,
            claw_horn,
            skewer_rod,
        ],
    )
    items.append(torso_ent)

    # --- 3. GLOVES (`brc_{s}_trapper_wraps`) ---
    glv_trapper: List[Part] = []
    for side_nm, p_wr, f0_w in ((L, p_chitin_dark, 0.44), (R, p_kasa, 0.56)):
        cw = sleeve(f"brc_{s}_wrist_{side_nm[0]}", side_nm, p_wr, f0=f0_w, f1=0.95, ease=0.011, flare=0.003, rows=8, n=26)
        cw.role = "cuff"
        cw.side = side_nm[0]
        glv_trapper.append(cw)
        cord_b = sleeve(f"brc_{s}_wcord_{side_nm[0]}", side_nm, p_cord, f0=0.72, f1=0.82, ease=0.0155, flare=0.001, rows=4, n=26)
        cord_b.role = "cuff"
        cord_b.side = side_nm[0]
        glv_trapper.append(cord_b)
    items.append(
        _compile_pc_piece(
            f"brc_{s}_trapper_wraps",
            "Asymmetric Marsh-Reed & Chitin Trapper Wrist-Guards",
            "gloves",
            glv_trapper,
        )
    )

    # --- 4. LEGS (`brc_{s}_trapper_loin`, `legged=True`) & 5. FEET (`brc_{s}_trapper_boots`) ---
    tr_c, bt_c = lib.tucked_trousers_and_boots(
        f"brc_{s}_trapper_loin",
        f"brc_{s}_trapper_boots",
        p_legging,
        p_crab_boot,
        p_crab_boot,
        paint_cuff=p_brass,
        bag=0.012,
        boot_top=0.42,
    )
    _tag_pbr(tr_c, pattern="beast-riders/cloth-2", pat_albedo_mix=0.0)
    _tag_pbr(bt_c, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.0)

    # Pointed barnacle-and-shell-studded dark hide front loin-apron + hanging brass snare-ring at the hem!
    R_ln, C_ln = 11, 11
    Q_ln = np.zeros((R_ln, C_ln, 3), dtype=np.float64)
    for ri in range(R_ln):
        vf = ri / float(R_ln - 1)
        zz = (core.WAIST - 0.012) * (1.0 - vf) + (core.KNEE + 0.045) * vf
        hw_l = 0.095 * (1.0 - 0.72 * (vf ** 1.25))
        for cj in range(C_ln):
            uf = (cj / float(C_ln - 1)) * 2.0 - 1.0
            xx = uf * hw_l
            pa, _ = lib.anchor_on_part(tr_c, [xx, -0.20, max(zz, core.KNEE + 0.02)], sink=-0.010 - 0.012 * vf)
            Q_ln[ri, cj] = [xx, min(float(pa[1]), -0.135 - 0.014 * vf), zz]
    loin_apron = _solidify_keep_fabric(
        f"brc_{s}_barnacle_loin",
        Q_ln,
        p_loin,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0044,
        rim_lip=0.0016,
        role="band",
    )
    loin_extras: List[Part] = [loin_apron]
    for kb_l, (ri_l, cj_l) in enumerate(((2, 3), (2, 7), (4, 2), (4, 6), (6, 4), (6, 8), (8, 5))):
        p_bl = Q_ln[ri_l, cj_l].copy()
        bc = rosette(f"brc_{s}_loin_barnacle_{kb_l}", p_bl + np.array([0.0, -0.006, 0.0]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.011, p_barnacle, n=8, thick=0.009)
        bc.role = "band"
        bc.no_conform = True
        loin_extras.append(bc)

    # Tarnished brass snare-ring hanging from the pointed bottom tip of the loin-apron!
    p_tip_l = Q_ln[-1, C_ln // 2].copy()
    hem_ring = rosette(f"brc_{s}_hem_snare_ring", p_tip_l + np.array([0.0, -0.006, -0.022]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.028, p_brass, n=16, thick=0.007)
    hem_ring.role = "band"
    hem_ring.no_conform = True
    loin_extras.append(hem_ring)

    # Segmented chitin thigh-plates on left/right outer hips consistent with Land-Crab tribe
    chitin_tass = garmor.hinged_tassets(f"brc_{s}_crab_hip_tass", p_chitin_dark, trim_paint=p_brass, lames=2, ease=0.024)
    for ct in chitin_tass:
        ct.paint = dict(p_chitin_dark)
    _tag_pbr(chitin_tass, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.0)

    items.append(
        _compile_pc_piece(
            f"brc_{s}_trapper_loin",
            "Barnacle-Studded Snare-Ring Loin-Apron & Oiled Marsh Leggings",
            "legs",
            tr_c + loin_extras + list(chitin_tass),
            legged=True,
        )
    )
    items.append(
        _compile_pc_piece(
            f"brc_{s}_trapper_boots",
            "Segmented Dark Crab-Carapace & Oiled Marsh Wading Boots",
            "feet",
            bt_c,
        )
    )

    # --- 6. BACK (`brc_{s}_trapper_cloak`) ---
    # Asymmetric ragged dark-kelp marsh-camo cloak striped with pale ochre tide-lines!
    # Pass `None` for `torso_ent` so `dorsal_cloth_cape` uses exact `core.CO` coordinates (`y ~ 0.14..0.23m`), then clear `t_dense` directly!
    cape_pts = lib.dorsal_cloth_cape(f"brc_{s}_trapper_cloak", None, p_cloak, z_hem=core.ANKLE + 0.16)
    cp = cape_pts[0]
    Rc, Cc = cp.P.shape[:2]
    cp.cloth = None
    t_dense = lib.dense_surface_pts([under_tr, kelp_shawl, vine_belt, *cord_coils, *tr_c, *chitin_tass])
    if t_dense is not None and len(t_dense):
        tb_back = t_dense[(t_dense[:, 1] > 0.020) & (t_dense[:, 1] < 0.24) & (np.abs(t_dense[:, 0]) <= 0.22)]
        if len(tb_back):
            tb_tree = cKDTree(tb_back[:, [0, 2]])
            for ri in range(1, Rc):
                w_ramp = min(1.0, ri / 2.0)
                for cj in range(Cc):
                    px_c, py_c, pz_c = float(cp.P[ri, cj, 0]), float(cp.P[ri, cj, 1]), float(cp.P[ri, cj, 2])
                    if pz_c <= core.SHOULDER - 0.022:
                        d_n, i_n = tb_tree.query([px_c, pz_c], k=min(24, len(tb_back)))
                        near_m = np.atleast_1d(i_n)[np.atleast_1d(d_n) <= 0.038]
                        if len(near_m):
                            y_req = min(float(tb_back[near_m, 1].max()) + 0.018, 0.245)
                            if py_c < y_req:
                                cp.P[ri, cj, 1] = py_c * (1.0 - w_ramp) + y_req * w_ramp
            for ri in range(1, Rc):
                cp.P[ri, :, 1] = np.minimum(np.maximum(cp.P[ri, :, 1], cp.P[ri - 1, :, 1] + 0.0008), 0.265)

    # Give asymmetric marsh-drape bias toward left side (+X) & tattered reed-hem jagging along bottom rows!
    for ri in range(4, Rc):
        vf = (ri - 4) / float(max(Rc - 5, 1))
        for cj in range(Cc):
            u_col = cj / float(max(Cc - 1, 1))  # 0..1 across width
            asym_drop = -0.055 * vf * max(0.0, u_col - 0.35)
            jag_hem = 0.022 * math.sin(11.0 * u_col * math.pi) * (vf ** 2.2)
            cp.P[ri, cj, 2] += asym_drop + jag_hem
    _tag_pbr(cp, pattern="beast-riders/awning", pat_albedo_mix=0.0)
    items.append(
        _compile_pc_piece(
            f"brc_{s}_trapper_cloak",
            "Asymmetric Ragged Dark-Kelp & Ochre Tide-Line Marsh Cloak",
            "back",
            cape_pts,
        )
    )
    return items


# ===========================================================================================================
# 5. TIER PATCH OUTFIT RECORDS (`peoples.json` -> `beast_riders`, `share: 0.0`, `"role": "pc"`)
# ===========================================================================================================

def tiger_huntress_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"brt_{s}_huntress_headband",
        "torso": f"brt_{s}_huntress_coat",
        "gloves": f"brt_{s}_huntress_bracers",
        "legs": f"brt_{s}_huntress_skirts",
        "feet": f"brt_{s}_huntress_boots",
        "back": f"brt_{s}_huntress_quiver",
        "hold": {"L": "brt_tiger_fang_bow"},
        "role": "pc",
        "ancestry": {"asian": 0.78, "caucasian": 0.22},
        "skin": ["#e3baa0"],
        "hair": "hair_cf_07_high_cascade_ponytail_bangs" if s == "f" else "hair_meso_07_high_bound_flowing_mane",
        "hair_colors": ["#181920"],
        "eye_colors": ["#4a2e1b"],
        "morph": {"muscle": 0.74, "weight": 0.44, "proportion": 0.56},
    }


def styv_brawler_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"brm_{s}_styv_brows",
        "torso": f"brm_{s}_styv_belt",
        "gloves": f"brm_{s}_styv_knuckles",
        "legs": f"brm_{s}_styv_breeches",
        "feet": f"brm_{s}_styv_boots",
        "back": f"brm_{s}_styv_trophy",
        "hold": {"R": "brm_styv_mammoth_axe_r", "L": "brm_styv_mammoth_axe_l"},
        "role": "pc",
        "ancestry": {"caucasian": 0.82, "asian": 0.18},
        "skin": ["#cfa084"],
        "hair": "ponytail01",
        "hair_colors": ["#d94c8f"],
        "eye_colors": ["#4a3525"],
        "sliders": {
            "shoulders": 1.15,
            "chest": 1.10,
            "build": 1.22,
            "belly": 0.45,
            "neckgirth": 1.15,
        },
        "morph": {"muscle": 1.38, "weight": 0.96, "age": 0.62},
    }
    if s == "m":
        out["beard"] = "beard_cm_03_fine_curled_handlebar"
    return out


def landcrab_trapper_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"brc_{s}_trapper_kasa",
        "torso": f"brc_{s}_trapper_mantle",
        "gloves": f"brc_{s}_trapper_wraps",
        "legs": f"brc_{s}_trapper_loin",
        "feet": f"brc_{s}_trapper_boots",
        "back": f"brc_{s}_trapper_cloak",
        "hold": {"R": "brc_landcrab_barbed_hoop"},
        "role": "pc",
        "ancestry": {"asian": 0.55, "caucasian": 0.30, "african": 0.15},
        "skin": ["#8c755e"],
        "hair": "elvs_unkempt_french_braid",
        "hair_colors": ["#24221e"],
        "eye_colors": ["#2e3828"],
        "morph": {"muscle": 0.78, "weight": 0.42, "proportion": 0.54},
    }


def _verify_all_outputs(male_items: Sequence[Dict[str, Any]], female_items: Sequence[Dict[str, Any]], props_list: Sequence[Dict[str, Any]]) -> None:
    assert len(male_items) == 18 and len(female_items) == 18, f"Expected 18M+18F, got {len(male_items)}M+{len(female_items)}F"
    assert len(props_list) == 4, f"Expected 4 bespoke props, got {len(props_list)}"

    for it in list(male_items) + list(female_items):
        glb_p = lib.GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.is_file() and glb_p.stat().st_size > 1024, f"Missing/empty GLB: {glb_p}"
        assert gsh_p.is_file() and gsh_p.stat().st_size > 64, f"Missing/empty gshapes: {gsh_p}"
        if it["slot"] != "head":
            j, b = glbio.read_glb(glb_p.read_bytes())
            if j.get("skins"):
                skin = j["skins"][0]
                n_names = [nd.get("name", "") for nd in j.get("nodes", [])]
                j_names = [n_names[ji] for ji in skin.get("joints", [])]
                h_slots = [idx for idx, nm in enumerate(j_names) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
                if h_slots:
                    at = j["meshes"][0]["primitives"][0]["attributes"]
                    Ja = glbio.accessor(j, b, at["JOINTS_0"])
                    Wa = glbio.accessor(j, b, at["WEIGHTS_0"])
                    bad = int((np.isin(Ja, h_slots) & (Wa > 0)).any(axis=1).sum())
                    assert bad == 0, f"{it['id']} ({it['slot']}) has {bad} vertices with Head bone weight!"

    for pr in props_list:
        p_glb = lib.GODOT_CHAR_DIR / pr["glb"]
        assert p_glb.is_file() and p_glb.stat().st_size > 1024, f"Missing/empty prop GLB: {p_glb}"


def main() -> None:
    t0 = time.perf_counter()
    for mk, rel in HERO_PATTERNS.items():
        ap = lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None, f"Missing pattern sheet for {mk}: {rel}"
    with lib.cultural_motif_scope(HERO_HEX, {}, custom_fn=_palette_faithful_motif):
        if hasattr(gnat, "_MOTIF_TO_PATTERN_REL"):
            gnat._MOTIF_TO_PATTERN_REL.update(HERO_PATTERNS)
        print("[heroes_beast_riders_pcs_native] Building 4 bespoke 1K PBR Beast-Rider PC weapons...")
        props_list = build_hero_props()

        print("[heroes_beast_riders_pcs_native] Compiling 18 mpfb_male Beast-Rider PC garments...")
        set_body("mpfb_male")
        male_items = (
            build_tiger_huntress_for_sex("m")
            + build_styv_brawler_for_sex("m")
            + build_landcrab_trapper_for_sex("m")
        )

        print("[heroes_beast_riders_pcs_native] Compiling 18 mpfb_female Beast-Rider PC garments...")
        set_body("mpfb_female")
        female_items = (
            build_tiger_huntress_for_sex("f")
            + build_styv_brawler_for_sex("f")
            + build_landcrab_trapper_for_sex("f")
        )

    _verify_all_outputs(male_items, female_items, props_list)

    tier_patches = [
        {
            "people_id": "beast_riders",
            "tier_id": "pc_tiger_tribe_huntress",
            "share": 0.0,
            "label": "Tiger Tribe Snow-Pelt Huntress (PC)",
            "male": tiger_huntress_outfit("m"),
            "female": tiger_huntress_outfit("f"),
        },
        {
            "people_id": "beast_riders",
            "tier_id": "pc_styv_mammoth_brawler",
            "share": 0.0,
            "label": "Styv · Mammoth Tribe Dual-Cleaver Brawler (PC)",
            "male": styv_brawler_outfit("m"),
            "female": styv_brawler_outfit("f"),
        },
        {
            "people_id": "beast_riders",
            "tier_id": "pc_landcrab_trapper",
            "share": 0.0,
            "label": "Land-Crab Tribe Barbed-Hoop Marsh Trapper (PC)",
            "male": landcrab_trapper_outfit("m"),
            "female": landcrab_trapper_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="beast_riders",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_beast_riders_pcs",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
