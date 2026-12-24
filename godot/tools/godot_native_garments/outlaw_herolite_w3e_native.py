#!/usr/bin/env python3
"""W3 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, the named lieutenants as hero-lite (plan 2.2, question 5's
default): each is the band's lieutenant-rank tier, a fixed face and one signature piece of their own (1K, as the rank's
pieces). Every one is a 0.0-share tier in `bandits` with the band's region and body_from, recorded in the registry's
`hero_lite_tiers`.

  hl_old_jud_inkfinger_bf08   Old Jud Inkfinger (m), Bookman of Wildcat's Deeds       the Deeds-book pack and ink-horn
  hl_hwyl_bonesinger_bf08     Hwyl Bonesinger, bigun of the Hornbairns (sex unset)    the bone helm of pipes, the ivory ring
  hl_ninefingers_hob_bf08     Ninefingers Hob (g), Dalab giant bigun of Crag Drove    the notched drove-horn rack & barricade boss
  hl_millstone_bf13           Millstone, the Goldclaws' Bulwark (sex unset)           the great round shield, the millstone
  hl_tally_bone_bf13          the Tally-Bone, a Tender (sex unset)                    the rack of face-down oracle bones
  hl_sixth_bf14               Sixth (m), the one rider of a Geomancer six             the scorched helm, six studs, five black
  hl_lacquer_nails_bf14       Lacquer-Nails (f), the Ifrilen's fence in Mungo         the lac merchant's crimson headdress
  hl_marta_ninefinger_pf08    Marta Ninefinger (f), PF-08                             the speaker's oar across the hung net

Where the lore gives no sex (Hwyl, and the two Goldclaws, as their Interdictor) the tier is built in both, as the band's
ranks are. Ninefingers Hob (BF-08c, a Dalab giant) compiles his Crag Drove lieutenant base slots and signature piece onto
`mpfb_giant` (`bdt_g_*`). Writes `bdt_*` pieces and `out/z_outlaw_w3e_herolite_manifest.json` (apply with
patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_herolite_w3e_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import json
import math
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Callable, Dict, List, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import outlaw_heroes_w3a_native as w3a  # noqa: E402  (sets sys.path, the heroes' palette, holds)
import outlaw_bands_lib as ob  # noqa: E402
import outlaw_bands_w2_native as w2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import chest_front, set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import horn, turban  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402

GCD = w3a.GCD
PIECE = ob.compile_piece
SEX_TO_KEY = {"m": "male", "f": "female", "g": "giant"}
SEX_TO_BODY = {"m": "mpfb_male", "f": "mpfb_female", "g": "mpfb_giant"}

ob.OUT_HEX.update({
    "hl_ink": "#1c1a22",          # Jud's ink
    "hl_vellum": "#d8c9a4",
    "hl_ivory": "#e8dcc0",        # the Hornbairns' ivory ring
    "hl_scorch": "#3a3330",       # Sixth's heat-blacked bronze
    "hl_scorch_hi": "#8a6a3e",
    "hl_obsidian": "#181a20",     # the Notch's obsidian & carapace barricade
})

# tier -> (band code, sexes, label, base lieutenant tier, slot of the signature piece)
HL: Dict[str, Tuple[str, str, str, str, str]] = {
    "hl_old_jud_inkfinger_bf08": ("BF-08", "m", "Old Jud Inkfinger · Bookman of Wildcat's Deeds (BF-08)", "bf08_wildcat_lieutenant", "back"),
    "hl_hwyl_bonesinger_bf08": ("BF-08", "mf", "Hwyl Bonesinger · Bigun of the Hornbairns (BF-08b)", "bf08b_hornbairn_lieutenant", "head"),
    "hl_ninefingers_hob_bf08": ("BF-08", "g", "Ninefingers Hob · Bigun of the Crag Drove (BF-08c)", "bf08c_crag_drove_lieutenant", "back"),
    "hl_millstone_bf13": ("BF-13", "mf", "Millstone · the Goldclaws' Bulwark (BF-13)", "bf13_line_warrior", "back"),
    "hl_tally_bone_bf13": ("BF-13", "mf", "the Tally-Bone · Tender of the Goldclaws (BF-13)", "bf13_tender", "back"),
    "hl_sixth_bf14": ("BF-14", "m", "Sixth · Holder of the Clutch (BF-14 Ifrilen)", "bf14_lieutenant", "head"),
    "hl_lacquer_nails_bf14": ("BF-14", "f", "Lacquer-Nails · the Ifrilen's Fence in Mungo (BF-14)", "bf14_lieutenant", "head"),
    "hl_marta_ninefinger_pf08": ("PF-08", "f", "Marta Ninefinger · PF-08 Bargewreckers", "pf08_speaker", "back"),
}
NAMES = {"hl_old_jud_inkfinger_bf08": "Old Jud Inkfinger", "hl_hwyl_bonesinger_bf08": "Hwyl Bonesinger",
         "hl_ninefingers_hob_bf08": "Ninefingers Hob", "hl_millstone_bf13": "Millstone (Bulwark)",
         "hl_tally_bone_bf13": "the Tally-Bone (Tender)", "hl_sixth_bf14": "Sixth", "hl_lacquer_nails_bf14": "Lacquer-Nails",
         "hl_marta_ninefinger_pf08": "Marta Ninefinger"}

FACES: Dict[Tuple[str, str], Dict[str, Any]] = {
    ("hl_old_jud_inkfinger_bf08", "m"): {"ancestry": {"caucasian": 0.86, "asian": 0.10, "african": 0.04}, "skin": ["#d6ad8e"], "hair_colors": ["#c9c4bb"],
                                         "eye_colors": ["#5a6470"], "beard": "rehmanpolanski_beard_viking",
                                         "morph": {"age": 0.86, "muscle": 0.30, "weight": 0.28, "proportions": 0.45}},
    ("hl_hwyl_bonesinger_bf08", "m"): {"ancestry": {"caucasian": 0.82, "asian": 0.12, "african": 0.06}, "skin": ["#cfa283"], "hair_colors": ["#3a2a1c"],
                                       "eye_colors": ["#3a4a3a"], "beard": "Goatee", "morph": {"age": 0.50, "muscle": 0.62, "weight": 0.24, "proportions": 0.55}},
    ("hl_hwyl_bonesinger_bf08", "f"): {"ancestry": {"caucasian": 0.82, "asian": 0.12, "african": 0.06}, "skin": ["#cfa283"], "hair_colors": ["#3a2a1c"],
                                       "eye_colors": ["#3a4a3a"], "morph": {"age": 0.50, "muscle": 0.62, "weight": 0.24, "proportions": 0.55}},
    ("hl_ninefingers_hob_bf08", "g"): {"ancestry": {"african": 0.35, "asian": 0.35, "caucasian": 0.30}, "skin": ["#6a8a4c"], "hair": "short02",
                                       "hair_colors": ["#24301c"], "eye_colors": ["#6b5a2e"], "beard": "wdg_scruffy_beard",
                                       "morph": {"age": 0.56, "muscle": 0.88, "weight": 0.42, "proportions": 0.56}},
    ("hl_sixth_bf14", "m"): {"ancestry": {"asian": 0.72, "caucasian": 0.16, "african": 0.12}, "skin": ["#8a603e"], "hair_colors": ["#110e0c"],
                             "eye_colors": ["#24180f"], "beard": None, "morph": {"age": 0.36, "muscle": 0.66, "weight": 0.12, "proportions": 0.58}},
    ("hl_lacquer_nails_bf14", "f"): {"ancestry": {"asian": 0.66, "caucasian": 0.24, "african": 0.10}, "skin": ["#c69870"], "hair_colors": ["#1b1612"],
                                     "eye_colors": ["#2a1e14"], "morph": {"age": 0.30, "muscle": 0.30, "weight": 0.22, "proportions": 0.55}},
    ("hl_marta_ninefinger_pf08", "f"): {"ancestry": {"caucasian": 0.90, "asian": 0.06, "african": 0.04}, "skin": ["#dcb595"], "hair_colors": ["#8a6a48"],
                                        "eye_colors": ["#5a7484"], "morph": {"age": 0.56, "muscle": 0.56, "weight": 0.34, "proportions": 0.50}},
}


def _lock(parts: List[Any]) -> List[Any]:
    for o in parts:
        o.no_conform = True
        o.role = "drape"
        o.rigid_joint = "Spine2"
    return parts


def _kit_item(s: str, gid: str) -> Dict[str, Any]:
    """A W2 piece's kit entry (its GLB is what a back piece seats on)."""
    sex = SEX_TO_KEY[s]
    for it in json.loads((GCD / f"mpfb_{sex}" / "kit_godot_native.json").read_text(encoding="utf-8"))["items"]:
        if it["id"] == gid:
            return it
    raise KeyError(gid)


def _base(s: str, tid: str) -> Dict[str, Any]:
    sex = SEX_TO_KEY[s]
    peoples = json.loads((GCD / "godot_native_peoples.json").read_text(encoding="utf-8"))
    B_ = next(p for p in peoples["peoples"] if p["id"] == "bandits")
    return B_["outfits"][sex][HL[tid][3]]


# ---- the signature pieces ----------------------------------------------------------------------------------------
def sig_jud(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    p_hide = P("fg_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="leather.buckskin")
    p_vel = P("hl_vellum", 0.04, [B("bottom", 0.0, 0.05, "solid", "hl_ink")], fabric="leather.buckskin")
    p_board = P("fg_soot", 0.04, [B("top", 0.0, 0.04, "solid", "rv_bronze")], fabric="leather.cuir_bouilli")
    pk, oc = ob.pack(f"{px}_pack", _kit_item(s, base["torso"]), p_hide, P("fg_wool", 0.06, fabric="cloth.wool.fulled"))
    book = ob.on_pack(f"{px}_deeds", oc, 0.0, 0.01, (0.110, 0.060, 0.140), p_board)
    leaves = ob.on_pack(f"{px}_leaves", oc, 0.0, 0.01, (0.100, 0.072, 0.128), p_vel)
    ink = horn(f"{px}_inkhorn", [oc + np.array([0.10, 0.030, -0.06]), oc + np.array([0.12, 0.040, 0.0]), oc + np.array([0.115, 0.045, 0.05])],
               0.018, 0.010, P("fg_bone", 0.03, [B("top", 0.0, 0.05, "solid", "hl_ink")], fabric="armor.lamellar.horn"), n=10, rows=7, rigid_joint="Spine2")
    quill = lib.capped_tube(f"{px}_quill", [oc + np.array([0.115, 0.046, 0.04]), oc + np.array([0.15, 0.060, 0.17])], 0.0022, 0.0014,
                            P("hl_vellum", 0.02, fabric="leather.buckskin"), n=6, rigid_joint="Spine2")
    return PIECE(f"{px}_deeds_book", "Old Jud's Book of the Deeds, Bone Ink-Horn & Quill", "back", ob.lock_back(pk + _lock([leaves, book, ink, quill])),
                 role="important_npc")


def sig_hwyl(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    p_bone = P("fg_bone", 0.03, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="armor.lamellar.horn")
    helm = ob.helm(f"{px}_helm", P("fg_white_plate", 0.03, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="armor.lamellar.rawhide"), comb=0.004)
    band = ob.head_band(f"{px}_band", P("fg_fur", 0.07, fabric="fur.wolf"), f0=0.68, f1=0.75, ease=0.034)
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    pipes = []
    for k, ang in enumerate((-1.30, -0.70, 0.0, 0.70, 1.30)):          # bone pipes standing round the back of the helm
        d = bk * math.cos(ang) + left * math.sin(ang)
        base_p = a + (b - a) * 0.80 + d * 0.098
        tall = 0.070 + 0.025 * (2 - abs(k - 2))
        pipes.append(lib.capped_tube(f"{px}_pipe{k}", [base_p, base_p + up * tall + d * 0.018], 0.0075, 0.0065, p_bone, n=8, rigid_joint="Head"))
    ring_c = a + (b - a) * 0.72 - bk * 0.122
    fwd = -bk
    side = np.cross(fwd, up)
    ring = lib.capped_tube(f"{px}_ivory_ring", [ring_c + (side * math.cos(t) + up * math.sin(t)) * 0.016 for t in np.linspace(0.0, 2.0 * math.pi, 17)],
                           0.0040, 0.0040, P("hl_ivory", 0.02, fabric="armor.lamellar.horn"), n=8, rigid_joint="Head")
    ring.no_conform = True
    return PIECE(f"{px}_bone_pipes", "Hwyl Bonesinger's Helm of Bone Pipes & the Hornbairns' Ivory Ring", "head", [helm, band, ring] + pipes,
                 covers_hair=True, role="important_npc")


def sig_millstone(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    lzm = w2._lzm()
    p_hide = P("lf_reed", 0.05, [], [PN(0.0, 1.0, "lzn_glyph_band", "lf_bronze", "lf_reed", 0.22)], fabric="leather.reptile.scute")
    # a plain black-lacquer field, broad bone rim and bone glyphs: in the lamellar's own reed stripes, and 6 cm deep, the
    # first turntables lost it against the cuirass (only the rim and the boss read)
    p_lac = P("lf_lac", 0.03, [B("bottom", 0.0, 0.16, "solid", "lf_bone"), B("top", 0.0, 0.16, "solid", "lf_bone")],
              [PN(0.0, 1.0, "lzn_glyph_band", "lf_bone", "lf_lac", 0.30)], fabric="armor.lamellar.urushi")
    pad, pm = lzm._dorsal_pad(f"{px}_pad", p_hide, size=(0.18, 0.044, 0.22))
    stone, _ = lzm._mount_blob_on_pad(f"{px}_stone", pm, 0.0, 0.0, (0.36, 0.090, 0.36), p_lac)
    boss, _ = lzm._mount_blob_on_pad(f"{px}_boss", pm + np.array([0.0, 0.072, 0.0]), 0.0, 0.0, (0.07, 0.030, 0.07),
                                     P("lf_bronze", 0.03, fabric="metal.bronze"))
    return w2.liz_piece(f"{px}_millstone", "Millstone's Great Round Lacquered Shield, Bone-Rimmed (the Millstone)", "back",
                        lzm._lock_dorsal([*pad, stone, boss])) | {"role": "important_npc"}


def sig_tally(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    lzm = w2._lzm()
    p_hide = P("lf_reed", 0.05, [], [PN(0.0, 1.0, "lzn_glyph_band", "lf_bronze", "lf_reed", 0.22)], fabric="leather.reptile.scute")
    p_reed = P("lf_reed", 0.05, fabric="straw.reed.plaited")
    p_bone = P("lf_bone", 0.03, [B("top", 0.0, 0.01, "solid", "lf_oxblood")], fabric="armor.osteoderm.scute")
    pad, pm = lzm._dorsal_pad(f"{px}_pad", p_hide, size=(0.16, 0.040, 0.19))
    y = 0.014          # the rails just over the bones, the posts on the pad
    rack = [lib.capped_tube(f"{px}_rail{k}", [pm + np.array([-0.11, y, z]), pm + np.array([0.11, y, z])], 0.0050, 0.0050, p_reed, n=6, rigid_joint="Spine2")
            for k, z in enumerate((0.13, -0.05))]
    rack += [lib.capped_tube(f"{px}_post{k}", [pm + np.array([x, y, -0.07]), pm + np.array([x, y, 0.15])], 0.0050, 0.0050, p_reed, n=6, rigid_joint="Spine2")
             for k, x in enumerate((-0.11, 0.11))]
    # the bones seated on the pad, the reed rails across them (bones hung on the rails alone read as floating)
    bones = [lzm._mount_blob_on_pad(f"{px}_bone{k}", pm, 0.04, x, (0.030, 0.012, 0.090), p_bone)[0]
             for k, x in enumerate((-0.060, -0.020, 0.020, 0.060))]
    return w2.liz_piece(f"{px}_tally_rack", "the Tally-Bone's Reed Rack of Face-Down Oracle Bones", "back",
                        lzm._lock_dorsal([*pad, *_lock(rack + bones)])) | {"role": "important_npc"}


def sig_sixth(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    p_helm = P("hl_scorch", 0.03, [B("bottom", 0.0, 0.04, "solid", "hl_scorch_hi")], fabric="metal.bronze")
    helm = ob.helm(f"{px}_helm", p_helm, comb=0.006)
    band = ob.head_band(f"{px}_band", P("if_indigo", 0.05, fabric="cloth.weave.plain"), f0=0.66, f1=0.71, ease=0.030)
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    fwd = -bk
    studs = []
    for k, ang in enumerate(np.linspace(-0.75, 0.75, 6)):            # the six, five blacked; his own left bright
        d = fwd * math.cos(ang) + left * math.sin(ang)
        c = a + (b - a) * 0.685 + d * 0.116
        p = P("if_tin", 0.02, fabric="metal.bronze") if k == 5 else P("hl_scorch", 0.02, fabric="metal.bronze")
        st = ob.seated_blob(f"{px}_stud{k}", c, d, (0.0085, 0.0085, 0.0060), p, "Head")
        st.no_conform = True
        studs.append(st)
    return PIECE(f"{px}_six_helm", "Sixth's Heat-Blacked Geomancer Helm (Six Studs, Five Black)", "head", [helm, band] + studs, covers_hair=True,
                 role="important_npc")


def sig_lacquer(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    trb = turban(f"{px}_turban", P("if_crimson", 0.03, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk")], fabric="cloth.silk.slub"),
                 wrap_paint=P("if_indigo", 0.04, [], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_indigo", 0.14)], fabric="cloth.weave.plain"),
                 jewel_paint=P("if_crimson", 0.02, fabric="armor.scale.squamata"), f0=0.60, f1=1.10, bulge=0.030, ease=0.020)
    return PIECE(f"{px}_lac_headdress", "Lacquer-Nails's Crimson Lac Merchant's Headdress, Tin-Mirror Wrap", "head",
                 list(trb) if isinstance(trb, list) else [trb], covers_hair=True, role="important_npc")


def sig_marta(s: str, px: str, base: Dict[str, Any]) -> Dict[str, Any]:
    p_tar = P("bw_tar", 0.04, fabric="leather.polished")
    p_oar = P("bw_oar", 0.04, [B("top", 0.0, 0.06, "solid", "bw_rep_red")], fabric="cloth.bark.cedar")
    pk, oc = ob.pack(f"{px}_pack", _kit_item(s, base["torso"]), p_tar, P("bw_canvas", 0.06, fabric="cloth.canvas.oiled"))
    mark = w2.oar_net_mark(f"{px}_mark", oc)
    speak = lib.capped_tube(f"{px}_speaking_oar", [oc + np.array([0.14, 0.034, -0.30]), oc + np.array([-0.07, 0.040, 0.36])], 0.011, 0.010, p_oar, n=10,
                            rigid_joint="Spine2")
    blade = ob.seated_blob(f"{px}_speaking_blade", oc + np.array([-0.085, 0.040, 0.42]), ob.BACK_DIR, (0.045, 0.010, 0.090), p_oar, "Spine2")
    return PIECE(f"{px}_speaking_oar", "Marta Ninefinger's Speaking-Oar across the Hung Net", "back", ob.lock_back(pk + _lock(mark + [speak, blade])),
                 role="important_npc")


def build_hob_giant(px: str, label: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Ninefingers Hob (`mpfb_giant`): compiles the Crag Drove lieutenant base slots (`head`, `torso`, `gloves`, `legs`,
    `feet`) onto `mpfb_giant` (`bdt_g_bf08_*`) plus Hob's signature dorsal trophy rack of notched Crag Drove beast-horns
    and obsidian barricade carapace boss (`bdt_g_hl_ninefingers_hob_drove_horns`)."""
    base_px = "bdt_g_bf08"
    p_hide = P("fg_hide", 0.05, [B("bottom", 0.0, 0.06, "ob_daub", "fg_daub", "fg_hide", 0.12), B("top", 0.10, 0.13, "solid", "fg_soot")], fabric="leather.buckskin")
    p_hide_plain = P("fg_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="leather.buckskin")
    p_fur = P("fg_fur", 0.07, fabric="fur.wolf")
    p_wool = P("fg_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "fg_soot")], fabric="cloth.wool.fulled")
    p_leather = P("fg_soot", 0.04, fabric="leather.polished")
    p_white = P("fg_white_plate", 0.04, [B("bottom", 0.0, 0.03, "ob_daub", "fg_daub", "fg_white_plate", 0.10)], fabric="armor.lamellar.rawhide")
    p_bone = P("fg_bone", 0.03, [B("top", 0.0, 0.05, "solid", "fg_soot")], fabric="armor.lamellar.horn")
    p_obs = P("hl_obsidian", 0.02, [B("bottom", 0.0, 0.05, "solid", "rv_bronze")], fabric="leather.chitin.carapace")

    g_items: List[Dict[str, Any]] = []
    g_items.append(PIECE(f"{base_px}_bone_helm", "Fellband Giant Lieutenant's Bone-Combed Hide Helm", "head",
                         [ob.helm(f"{base_px}_helm", P("fg_white_plate", 0.03, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="armor.lamellar.rawhide"), comb=0.004),
                          ob.head_band(f"{base_px}_helm_band", p_fur, f0=0.68, f1=0.74, ease=0.032)], covers_hair=True))

    tr3, slv3 = ob.tunic(f"{base_px}_crag_drove_lt", p_hide, hem="thigh")
    plate = ob.chest_plate(f"{base_px}_crag_drove_lt_plate", tr3, p_white, core.TOP - 0.028, core.WAIST + 0.016,
                           ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    fur = lib.proud_collar_shawl(f"{base_px}_crag_drove_lt_fur", 0.122, p_fur, [tr3, plate], drop=0.098)
    bl3 = ob.belt(f"{base_px}_crag_drove_lt_belt", p_leather, [tr3, plate])
    torso_ent = PIECE(f"{base_px}_crag_drove_lt_plates", "Crag Drove Giant Lieutenant's Whitened Hide Plates & Fur Mantle (Horn Token)", "torso",
                      [tr3, slv3, plate, fur, bl3] + w2.fell_token(f"{base_px}_crag_drove_lt_tok", "horn", [plate], chest_front(core.CHEST - 0.01, 0.03, x=0.0)))
    g_items.append(torso_ent)

    g_items.append(PIECE(f"{base_px}_hide_mitts", "Fellband Giant Fur-Cuffed Hide Mitts", "gloves",
                         full_gloves(f"{base_px}_glv", p_fur, p_hide_plain, f0=0.60, ease=0.014)))
    legs, feet = w2.legs_boots(base_px, p_wool, p_hide_plain, p_hide_plain, p_fur, top=0.40)
    g_items.append(PIECE(f"{base_px}_wool_trews", "Fellband Giant Sooted Wool Trews", "legs", legs, legged=True))
    g_items.append(PIECE(f"{base_px}_fur_brogues", "Fellband Giant Fur-Topped Hide Brogues", "feet", feet))

    # Signature piece (`back`): Wolf-fur & hide pack + obsidian-and-carapace Notch barricade boss + twin notched drove-horns
    pk, oc = ob.pack(f"{px}_pack", torso_ent, p_hide_plain, p_wool, w=0.19, h=0.21)
    boss = ob.on_pack(f"{px}_barricade_boss", oc, 0.0, 0.0, (0.130, 0.048, 0.145), p_obs)
    horns = []
    for sx, tag in ((-1.0, "R"), (1.0, "L")):
        b0 = oc + np.array([sx * 0.065, 0.024, 0.03])
        horns.append(horn(f"{px}_horn_{tag}",
                          [b0, b0 + np.array([sx * 0.095, 0.030, 0.085]), b0 + np.array([sx * 0.070, 0.040, 0.195])],
                          0.022, 0.005, p_bone, n=10, rows=8, rigid_joint="Spine2"))
    roll = ob.bedroll(f"{px}_roll", oc, p_fur, dz=-0.12, r=0.048)
    sig_ent = PIECE(f"{px}_drove_horns", "Ninefingers Hob's Notched Drove-Horn Tally Rack & Obsidian Barricade Boss", "back",
                    ob.lock_back(pk + _lock([boss, roll] + horns)), role="important_npc")
    sig_ent["signature_lite"] = True
    g_items.append(sig_ent)

    band = w3a._band("BF-08")
    o: Dict[str, Any] = {
        "type": "important_npc",
        "char_type": "important_npc",
        "role": "important_npc",
        "region": band["id"],
        "body_from": "giants",
        "label": label,
        "head": f"{base_px}_bone_helm",
        "torso": f"{base_px}_crag_drove_lt_plates",
        "gloves": f"{base_px}_hide_mitts",
        "legs": f"{base_px}_wool_trews",
        "feet": f"{base_px}_fur_brogues",
        "back": sig_ent["id"],
        "hold": {"R": "msh_fell_icecutter_war_pick", "L": "bdt_fg_crag_drove_horn_tip"},
    }
    o.update(FACES[("hl_ninefingers_hob_bf08", "g")])
    return g_items, o


SIG: Dict[str, Callable[[str, str, Dict[str, Any]], Dict[str, Any]]] = {
    "hl_old_jud_inkfinger_bf08": sig_jud, "hl_hwyl_bonesinger_bf08": sig_hwyl, "hl_millstone_bf13": sig_millstone, "hl_tally_bone_bf13": sig_tally,
    "hl_sixth_bf14": sig_sixth, "hl_lacquer_nails_bf14": sig_lacquer, "hl_marta_ninefinger_pf08": sig_marta,
}


def _worker(job: Tuple[str, str]) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    tid, s = job
    code, _sx, label, _base_tid, slot = HL[tid]
    px = f"bdt_{s}_hl_{tid[3:].rsplit('_', 1)[0]}"
    if s == "g":
        with ob.scope():
            set_body("mpfb_giant")
            return build_hob_giant(px, label)
    base = _base(s, tid)
    with ob.scope():
        set_body(SEX_TO_BODY[s])
        if code == "BF-13":
            with w2._lzm().lizardmen_motif_scope():
                ent = SIG[tid](s, px, base)
        else:
            ent = SIG[tid](s, px, base)
    assert ent["slot"] == slot, f"{tid}: signature slot {ent['slot']} != {slot}"
    ent["signature_lite"] = True
    o = {k: v for k, v in base.items() if k not in ("label",)}
    o.update({"type": "important_npc", "char_type": "important_npc", "role": "important_npc", "label": label, slot: ent["id"]})
    o.update(FACES.get((tid, s), {}))
    return [ent], o


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--workers", type=int, default=4)
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    jobs = [(t, s) for t in HL for s in HL[t][1]]
    res: Dict[Tuple[str, str], Any] = {}
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        futs = {ex.submit(_worker, j): j for j in jobs}
        for fu, j in futs.items():
            res[j] = fu.result()
    props = w3a._props()
    items: Dict[str, List[Dict[str, Any]]] = {"m": [], "f": [], "g": []}
    patches = []
    for tid, (code, sexes, label, base_tid, slot) in HL.items():
        band = w3a._band(code)
        assert base_tid in sum((band["ranks"][r] for r in band["ranks"]), []), f"{tid}: {base_tid} is not a {code} rank"
        pt: Dict[str, Any] = {"people_id": "bandits", "tier_id": tid, "share": 0.0, "label": label}
        for s in sexes:
            ents, o = res[(tid, s)]
            bf_ok = (o.get("body_from") in (band.get("body_from"), None)) or (s == "g" and o.get("body_from") == "giants")
            assert o["region"] == band["id"] and bf_ok, tid
            for hk, pid in (o.get("hold") or {}).items():
                assert pid in props and ob.hand_fits(props[pid], hk), f"hold {tid}.{hk}={pid}"
            sig_ents = [e for e in ents if e.get("signature_lite")]
            assert len(sig_ents) == 1 and sig_ents[0]["slot"] == slot, f"{tid}: signature_lite"
            for ent in ents:
                gp = GCD / ent["glb"]
                assert gp.exists() and gp.with_suffix(".gshapes.bin").exists(), gp
                items[s].append(ent)
            pt[SEX_TO_KEY[s]] = o
            print(f"[audit] {tid} ({s}): {slot} {sig_ents[0]['id']} over {base_tid} ({len(ents)} pieces)")
        patches.append(pt)
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem="z_outlaw_w3e_herolite", tier_patches=patches,
                                giant_items=items["g"])
    write_registry()
    return 0


def write_registry() -> None:
    """Each band's named hero-lite and their tiers as `hero_lite_tiers`, written into the registry's own layout (one
    band a few lines; the file is laid out by hand, not re-serialized)."""
    import re
    reg_p = w3a.REGISTRY
    text = reg_p.read_text(encoding="utf-8")
    rows_by: Dict[str, List[Dict[str, Any]]] = {}
    for tid, (code, sexes, _label, base_tid, slot) in HL.items():
        rows_by.setdefault(code, []).append({
            "name": NAMES[tid],
            "tier": tid,
            "sex": SEX_TO_KEY.get(sexes),
            "base": base_tid,
            "signature": slot,
        })
    for code, rows in rows_by.items():
        pat = re.compile(r'("code": "%s",.*?"hero_lite": \[[^\]]*\])(,\n   "hero_lite_tiers": \[.*?\}\])?' % re.escape(code), re.S)
        text, n = pat.subn(lambda m: m.group(1) + ',\n   "hero_lite_tiers": ' + json.dumps(rows, ensure_ascii=False), text, count=1)
        assert n == 1, code
    note = ("`hero_lite_tiers` lists the named lieutenants at hero-lite: their tier (the band's lieutenant-rank outfit, a fixed face and one "
            "signature piece), sex (null: built in both), base rank tier and the slot of the signature piece. ")
    if "`hero_lite_tiers`" not in text:
        text = text.replace("`status`: built", note + "`status`: built", 1)
    reg = json.loads(text)
    assert sum(len(b.get("hero_lite_tiers") or []) for b in reg["bands"]) == len(HL)
    reg_p.write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    sys.exit(main())
