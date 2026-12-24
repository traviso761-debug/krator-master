"""The outlaw bands' shared kit (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, Part 1: W2 rank tiers, W3 heroes).

Every band's tiers live in the `bandits` people, grouped by band (`bf04_*`, `pf07_*`, ...), each outfit carrying
`region` (the band, so `KChar.stranger(..., region)` draws only that band) and `body_from` (the home people the body
is drawn from: KChar.home_people). Garments use W8's `bdt_` prefix, compiler and audit hooks
(bandits_cluster2_native.py); this module adds the palette, the cultural patterns and the small builders the band
modules share: tunics, belts, packs, headgear and each band's MARK, which goes on every tier (plan 2.1 rule 3).

Nothing here writes outside godot/data/characters/pieces and the wave's own out/z_*_manifest.json.
"""
from __future__ import annotations

import math
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np

import arms_wardrobe_lib as lib
import bandits_cluster2_native as b8
import compiler as gnat
from garments import core
from garments.core import Part, J, L, R, spine_at, chest_front
from garments.paint import P, B, PN
from garments.types import plate_forge as pf
from garments.types.torso import torso_tube
from garments.types.headgear import hood, crown_band, horn, brim, head_landmarks_exact
from garments.types.accoutrements import blob, rosette

compile_piece = b8.compile_bdt_piece
faceplate = b8.outside_in_faceplate
chest_plate = b8.sculpted_chest_plate_over_trunk
thigh_tassets = b8.thigh_scrap_tassets
lash_mat = b8.dorsal_lashing_mat
lock_back = b8.lock_dorsal_parts
BACK_DIR = b8.BACK_DIR

# ---------------------------------------------------------------------------------------------------------------
# Palette: one block per band (its colour, read at 30 m, first), W8's stops kept
# ---------------------------------------------------------------------------------------------------------------
OUT_HEX: Dict[str, str] = dict(b8.BDT_HEX)
OUT_HEX.update({
    # BF-04 Red-Chalk Reivers: smoked grey wool with the sett cut away, red raddle (bole chalk), clan bronze
    "rv_smoke": "#5a5751", "rv_smoke_dk": "#3b3935", "rv_oatmeal": "#c6b998", "rv_raddle": "#b0331f",
    "rv_raddle_dk": "#7c2215", "rv_bronze": "#a8743a", "rv_bronze_dk": "#6b4a24", "rv_oxblood": "#5c1e1a",
    "rv_fir": "#3d5638", "rv_leather": "#4a3324",
    # PF-07 Lake Reavers: lye-grey, lye-white hands, oilskin and tar, bronze worn face-up, the white fir
    "lr_lyegrey": "#9b9a90", "lr_lyewhite": "#e4e0d2", "lr_oilskin": "#3a3a2b", "lr_tar": "#1e1b16",
    "lr_bronze": "#bb853f", "lr_verdigris": "#4e8a77", "lr_firwhite": "#ecebe3", "lr_rope": "#a38a5e",
    "lr_wool": "#6f6c62",
    # PF-08 Bargewreckers: fisher's wool and tarred canvas by day, the wrecker's black by night; hemp net, oar wood
    "bw_fisher": "#566672", "bw_fisher_dk": "#38434b", "bw_canvas": "#7b715d", "bw_tar": "#25231f",
    "bw_night": "#1b1d20", "bw_hemp": "#8e7852", "bw_oar": "#76563a", "bw_iron": "#4a4b4c",
    "bw_rep_red": "#7a2a23",
    # BF-12 Dust-Devils: buckskin, black goat-hair headcloth, red ochre (the horns over the open hand)
    "dd_buck": "#a77e54", "dd_buck_dk": "#6e4f31", "dd_goathair": "#2a2522", "dd_ochre": "#a63a22",
    "dd_ochre_hi": "#c8552f", "dd_horn": "#d9cdb2", "dd_indigo": "#28364f", "dd_wool": "#8a5a3a",
    # BF-11 Black Ninth: black-dyed silk, black yak hair, shrine gilt, crimson lacquer, the blacked wheel
    "xb_black": "#141316", "xb_black_silk": "#1d1c22", "xb_yak": "#231e1b", "xb_gilt": "#c8a046",
    "xb_lac": "#8a1f1c", "xb_ash": "#58534d", "xb_pilgrim": "#8c7457", "xb_pilgrim_red": "#7e2d22",
    "xb_warden": "#2f3a44",
    # BF-06 Glass-Eaters: soot, sulfur, tarred oilskin, copper, the black retort with the white crack
    "ge_soot": "#2a2623", "ge_sulfur": "#c9b23a", "ge_oilskin": "#36332a", "ge_fireclay": "#a6643d",
    "ge_cullet": "#6aa59a", "ge_crack_white": "#e8e0cc", "ge_canvas": "#8d836c",
    # BF-08 Fellgangs: megafauna fur, Ancient white plate, soot, daub red, the Feather's red ochre
    "fg_fur": "#5a4632", "fg_fur_lt": "#8b7155", "fg_white_plate": "#dfe2dc", "fg_soot": "#1f1d1b",
    "fg_daub": "#9d3a26", "fg_hide": "#7a5a3c", "fg_bone": "#e2d6bc", "fg_wool": "#5d5a4a",
    # BF-13 Goldclaws: bone white, reed ochre, black lacquer, verdigris, turquoise; oxblood the only warm colour
    "lf_bone": "#e5dcc6", "lf_reed": "#b99a52", "lf_lac": "#141214", "lf_verdigris": "#3f8a72",
    "lf_turq": "#3fb0a6", "lf_oxblood": "#5e1c1a", "lf_bronze": "#9c6b34",
    # BF-14 Ifrilen: crimson abyss-lac, tin mirrors, Tabisti indigo and undyed wool
    "if_crimson": "#a3141d", "if_crimson_dk": "#5f0d12", "if_tin": "#b8bcbd", "if_indigo": "#202c4a",
    "if_wool": "#c4b393", "if_hide": "#5b3d27", "if_black": "#1b1817",
    # BF-16 Fourth Dynasty: struck court silk gone dull, verdigris glaze, pale lime, seal-wax red
    "fd_court": "#3c4a5a", "fd_court_dk": "#26303b", "fd_verdigris": "#4b9a80", "fd_lime": "#d9d4c4",
    "fd_wax": "#8e1f1f", "fd_bronze": "#9a7440", "fd_ink": "#16161a", "fd_hemp": "#a6977a",
    # BF-17 the Halved: Yonni plum and gold gone to ash and slate, the halved finial's bronze
    "kh_slate": "#4b4e56", "kh_ash": "#8b8680", "kh_plum": "#4a2a3c", "kh_bronze": "#a5793c",
    "kh_ivory": "#dcd2bc", "kh_nitre": "#e8e4d6", "kh_soot": "#262224",
    # PF-02 Tei Lete: the White Moon with a red tail; tapa, pandanus, red-lacquered rattan
    "tl_white": "#efece2", "tl_red": "#b4231d", "tl_red_dk": "#6e1612", "tl_tapa": "#b89a6c",
    "tl_tapa_dk": "#5a3b22", "tl_indigo": "#1f2c45", "tl_shell": "#e8e2d2", "tl_rattan": "#a47a45",
})

OUT_PATTERNS: Dict[str, str] = dict(b8.BDT_PATTERNS)
OUT_PATTERNS.update({
    "ob_tartan": "free-clans/ardent-tartan-plaid",
    "ob_fircheck": "free-clans/falu-fir-check",
    "ob_rep_braid": "republic/streltsy-ryasy-braid",
    "ob_sadu": "nomad/sadu-band",
    "ob_xan_wheel": "xanadu/khalat-wheel-brocade",
    "ob_xan_cholet": "xanadu/cholet-pangden-stripe",
    "ob_leiwen": "lizardmen/leiwen",
    "ob_tocapu": "tabisti/chakana-tocapu-uncu",
    "ob_tinmirror": "tabisti/tin-mirror-tizerzai",
    "ob_fishscale": "eternian/fish-scale-court",
    "ob_et_maze": "eternian/circuit-maze",
    "ob_dyad": "yonni/dyad-bronze-slate-scale",
    "ob_sister_kilim": "yonni/sister-cup-kilim",
    "ob_daub": "fellgang/daub",
    "ob_ikat": "islanders/kautoa-hinggi-ikat",
    "ob_tapa": "islander/tapa",
    "ob_yuni_bazin": "yuni/eucalyptus-opal-bazin",
    "ob_mudcloth": "common/mudcloth",
})


# kinds the game lets the left hand take whatever the prop's default `hand` (character_lab/studio_helpers.gd, the hand
# dropdowns; KItems.equip_slots offers hand_l to an R item; KCharFigure flips the upright for L)
L_HAND_KINDS = ("shield", "bow", "lantern", "tool", "drink", "food")


def hand_fits(prop: Dict[str, Any], hk: str) -> bool:
    """A prop may be held in hand `hk`: its default hand, or the left hand for the kinds above."""
    return str(prop.get("hand", "R")) == hk or (hk == "L" and str(prop.get("kind", "")) in L_HAND_KINDS)


def scope():
    """The palette, patterns and W8's PBR hooks for a build (use as `with lib_scope():` inside a worker)."""
    import contextlib

    @contextlib.contextmanager
    def _cm():
        with b8._protect_core_writes(), lib.cultural_motif_scope(OUT_HEX, OUT_PATTERNS), b8.bdt_pbr_hook():
            yield
    return _cm()


# ---------------------------------------------------------------------------------------------------------------
# Body garments
# ---------------------------------------------------------------------------------------------------------------
def tunic(gid: str, paint: Any, hem: str = "knee", sleeves: Optional[str] = "wrist", ease: float = 0.024,
          flare: float = 0.10, sleeve_paint: Any = None, rows: Optional[int] = None) -> Tuple[Part, List[Part]]:
    """A single-wall trunk (Rule A) with tapered sleeves, armscyes pre-expanded: `hem` knee (a coat or a long shirt,
    hung from the waist and flared), thigh, or waist (a jerkin, under a belt)."""
    if hem == "knee":
        tr = torso_tube(f"{gid}_trunk", core.TOP - 0.008, core.KNEE + 0.04, ease, paint, n=44, rows=rows or 20,
                        hang_from=core.WAIST - 0.02, flare=flare)
    elif hem == "thigh":
        tr = torso_tube(f"{gid}_trunk", core.TOP - 0.008, core.CROTCH - 0.075, ease, paint, n=44, rows=rows or 17,
                        hang_from=core.WAIST - 0.02, flare=0.5 * flare)
    else:
        tr = torso_tube(f"{gid}_trunk", core.TOP - 0.008, core.WAIST - 0.052, max(0.022, ease - 0.002), paint, n=42, rows=rows or 15)
    slv: List[Part] = []
    if sleeves:
        slv = lib.tapered_sleeves(gid, sleeve_paint or paint, end=sleeves, ease_end=0.0078 if sleeves == "wrist" else 0.012)
        lib.pre_expand_trunk_for_sleeves(tr, slv)
    return tr, slv


def belt(gid: str, paint: Any, hosts: Sequence[Part], hi: float = 0.030, lo: float = 0.036) -> Part:
    return lib.proud_waist_belt(gid, core.WAIST - lo, core.WAIST + hi, paint, list(hosts))


def on_surface(hosts: Sequence[Part], target: np.ndarray, sink: float = -0.004) -> Tuple[np.ndarray, np.ndarray]:
    p, n = lib.anchor_on_part(list(hosts), np.asarray(target, dtype=np.float64), sink=sink)
    n = np.asarray(n, dtype=np.float64)
    return p, n / max(float(np.linalg.norm(n)), 1e-6)


def seated_blob(name: str, at: np.ndarray, n: np.ndarray, size: Tuple[float, float, float], paint: Any, joint: str) -> Any:
    """A blob (a purse, a box, a skin) whose flat back lies on the surface at `at` facing `n` (blob's back face is a
    quarter of its depth behind its centre), so the compiler's float check (18 mm) never trips."""
    n = np.asarray(n, dtype=np.float64)
    n = n / max(float(np.linalg.norm(n)), 1e-6)
    b = blob(name, np.asarray(at, dtype=np.float64) + n * (0.125 * size[1] - 0.003), size, paint, n=12, rows=6, out=n, rigid_joint=joint)
    b.no_conform = True
    return b


def on_pack(name: str, oc: np.ndarray, dx: float, dz: float, size: Tuple[float, float, float], paint: Any) -> Any:
    """A blob seated on a dorsal pad's outer face (`oc` from `pack`)."""
    return seated_blob(name, oc + np.array([dx, 0.0, dz]), BACK_DIR, size, paint, "Spine2")


def disc(name: str, hosts: Sequence[Part], target: np.ndarray, radius: float, paint: Any, joint: str = "Spine2",
         thick: float = 0.008, boss_paint: Any = None, boss_r: float = 0.0, lift: float = 0.003) -> List[Part]:
    """A flat disc (a medallion, a badge) seated on `hosts` facing out, with an optional raised boss."""
    p, n = on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    if np.linalg.norm(side) < 1e-6:
        side = np.array([1.0, 0.0, 0.0])
    side /= np.linalg.norm(side)
    out = [rosette(name, p + n * lift, n, side, radius, paint, n=16, thick=thick, rigid_joint=joint)]
    if boss_paint is not None and boss_r > 0.0:
        out.append(rosette(f"{name}_boss", p + n * (lift + 0.5 * thick + 0.002), n, side, boss_r, boss_paint, n=12, thick=0.006, rigid_joint=joint))
    for o in out:
        o.no_conform = True
    return out


def shoulder_front(side: str, dz: float = -0.055) -> np.ndarray:
    """A point on the front of the chest under a shoulder (L is +X): where the Free-Clans wear the bronze disc."""
    sx = 1.0 if side == "L" else -1.0
    return chest_front(core.SHOULDER + dz, 0.03, x=sx * 0.105)


def legs_and_boots(gid: str, p_legs: Any, p_vamp: Any, p_shaft: Any, p_cuff: Any = None, boot_top: float = 0.42,
                   tassets: Any = None, tasset_fn: Any = None) -> Tuple[List[Part], List[Part]]:
    legs, boots = lib.tucked_trousers_and_boots(f"{gid}_legs", f"{gid}_boots", p_legs, p_vamp, p_shaft, paint_cuff=p_cuff, boot_top=boot_top)
    if tassets is not None:
        legs = legs + thigh_tassets(gid, legs, tassets, custom_fn=tasset_fn)
    return legs, boots


def kilt(gid: str, paint: Any, length: float = 0.03, flare: float = 0.08) -> Part:
    """A wrapped kilt or skirt hung from the waist (legs slot, `legged=False`)."""
    return torso_tube(f"{gid}_kilt", core.WAIST - 0.042, core.KNEE + length, 0.025, paint, n=42, rows=15,
                      hang_from=core.WAIST - 0.042, flare=flare)


def pack(gid: str, torso_ent: Dict[str, Any], p_pad: Any, p_mat: Any, w: float = 0.17, h: float = 0.19) -> Tuple[List[Part], np.ndarray]:
    """W8's two-surface dorsal pad and its lashing mat (Rule D_back); returns the parts and the outer centre."""
    pad, oc = lib.dorsal_pack_pad(f"{gid}_pad", torso_ent, p_pad, w_pad=w, h_pad=h)
    return [pad, lash_mat(f"{gid}_pad", oc, p_mat)], oc


def cape_over(gid: str, torso_ent: Dict[str, Any], paint: Any, z_hem: Optional[float] = None,
              clearance: float = 0.012, clearance_hem: float = 0.040) -> List[Part]:
    """lib.dorsal_cloth_cape, then every row pushed out past the torso garment's back (the cape clears the torso only
    at the shoulders; below it sat a set distance off the seat, inside a knee coat's flared skirt, and the coat showed
    through it from behind: the W2 layer audit's back views). The gap grows from `clearance` at the waist to
    `clearance_hem` at the knee: the coat's skirt follows the hips and thighs while the cape hangs from the back, so
    in the idle sway and on the tall body (height shapes taken from different body points) the skirt moves back
    against the cape by a few centimetres; 1 cm left it showing through."""
    import arms2
    import glbio
    # Hip length by default: below the hips a knee coat's skirt is pushed out of the legs at run time (the leg push
    # flares it behind the thighs in idle and walk, and on the tall body) and nothing pushes the cape with it, so a
    # knee-long cape over a skirted coat shows the coat through it whatever its rest clearance (W2 layer audit, the
    # Sworn of the Ninth). A mantle ending above the flare stays clear.
    if z_hem is None:
        z_hem = core.CROTCH + 0.10
    parts = lib.dorsal_cloth_cape(gid, torso_ent, paint, z_hem=z_hem)
    tj, tb = glbio.read_glb((gnat.GODOT_CHAR_DIR / torso_ent["glb"]).read_bytes())
    pr = tj["meshes"][0]["primitives"][0]
    Pt = arms2.from_gl(glbio.accessor(tj, tb, pr["attributes"]["POSITION"]).astype(np.float64))
    Tt = glbio.accessor(tj, tb, pr["indices"]).reshape(-1, 3)
    va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
    surf = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
    back = surf[surf[:, 1] > 0.0]
    for pt in parts:
        Q = pt.P
        for k in range(Q.shape[0]):
            z_r = float(Q[k, :, 2].mean())
            if z_r > core.SHOULDER - 0.10:
                continue  # the shoulder rows: dorsal_cloth_cape seats them on the torso already
            band = back[np.abs(back[:, 2] - z_r) <= 0.018]
            if not len(band):
                continue
            z_waist = core.CROTCH + 0.18
            w = float(np.clip((z_waist - z_r) / max(0.05, z_waist - core.KNEE), 0.0, 1.0))
            gap = clearance + (clearance_hem - clearance) * w
            for j in range(Q.shape[1]):
                near = band[np.abs(band[:, 0] - Q[k, j, 0]) <= 0.022]
                if len(near):
                    y_need = float(near[:, 1].max()) + gap
                    if Q[k, j, 1] < y_need:
                        Q[k, j, 1] = y_need
        # keep the rows monotone outward below the shoulders so the push leaves no fold
        for k in range(1, Q.shape[0]):
            if float(Q[k, :, 2].mean()) <= core.SHOULDER - 0.10:
                Q[k, :, 1] = np.maximum(Q[k, :, 1], Q[k - 1, :, 1] - 0.004)
    return parts


def bedroll(name: str, oc: np.ndarray, paint: Any, r: float = 0.048, half: float = 0.12, dz: float = 0.11) -> Part:
    """A rolled blanket or hide across the top of a pack."""
    return lib.capped_tube(name, [oc + np.array([-half, 0.030, dz]), oc + np.array([half, 0.030, dz])], r, r, paint, n=14, rigid_joint="Spine2")


def coil(name: str, oc: np.ndarray, paint: Any, r_ring: float = 0.075, r_rope: float = 0.011, dz: float = -0.02,
         y: float = 0.024, turns: int = 2) -> Part:
    """A coiled rope hung on a pack (a grapnel line, a mooring rope)."""
    pts = []
    for k in range(18 * turns + 1):
        a = 2.0 * math.pi * k / 18.0
        pts.append(oc + np.array([r_ring * math.cos(a), y + 0.006 * (k / (18.0 * turns)), dz + r_ring * math.sin(a)]))
    return lib.capped_tube(name, pts, r_rope, r_rope, paint, n=6, rigid_joint="Spine2")


# ---------------------------------------------------------------------------------------------------------------
# Headgear
# ---------------------------------------------------------------------------------------------------------------
def cap(name: str, paint: Any, f_brow: float = 0.66, ease: float = 0.016) -> Part:
    """A close round cap (felt bonnet, coif, skull cap): the spherical bowl in cloth (forged_skull_bowl tags any paint
    metal, so the cloth paint is put back)."""
    bowl = pf.forged_skull_bowl(name, paint, f_brow=f_brow, f_low=-0.06, ease=ease, rows=14, n=36, medial_comb=0.0)
    bowl.paint = paint
    return bowl


def helm(name: str, paint: Any, comb: float = 0.0) -> Part:
    return pf.forged_skull_bowl(name, paint, f_brow=0.63, f_low=-0.09, ease=0.018, rows=16, n=40, medial_comb=comb)


def head_band(name: str, paint: Any, f0: float = 0.58, f1: float = 0.74, ease: float = 0.022) -> Part:
    b_ = crown_band(name, paint, f0=f0, f1=f1, ease=ease, flare=0.006, rows=6, n=40)
    b_.rigid_joint = "Head"
    return b_


def hood_up(name: str, paint: Any, open_front: float = 0.88, low: float = -0.18, ease: float = 0.028, ease_low: float = 0.044) -> Part:
    return hood(name, paint, ease=ease, ease_low=ease_low, open_front=open_front, low=low, rows=13, n=36)


def veil(name: str, paint: Any, top: Optional[float] = None) -> Tuple[Part, np.ndarray]:
    """A face cloth below the eyes (outside-in raycast, `covers_face=True`)."""
    f_eyes = head_landmarks_exact()[6]
    return faceplate(name, paint, f_top=top if top is not None else max(f_eyes - 0.05, 0.44), f_bot=-0.06, az_max=0.42 * math.pi, offset_m=0.0195)


def head_front(f: float = 0.86, out: float = 0.0) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """A point at the front of the head at height fraction `f` (0 chin .. 1 crown), the forward and left vectors."""
    a, b, up, bk, left, *_ = head_landmarks_exact()
    fwd = -bk
    return a + (b - a) * f + fwd * (0.12 + out), fwd, left
