#!/usr/bin/env python3
"""W3f of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, the headgear quality pass (the owner's review of 2026-12-15:
"that basic legacy turban is so overused. give everyone high quality custom headgear").

Every band tier whose head was W8's wrapped dome (`headgear.turban`), a plain hood or a bowl with a band round it gets a
head of its own from outlaw_headgear_lib: a reiver's bonnet and a steel bonnet, a capotain, turbans wound wrap over wrap
(the Ifrilen's tagelmust, the Ostler's), a komuso's basket for the Black Ninth's pilgrim, kasa and a kabuto for its
sworn, pelts with ears and eyes for the Fellbands, kiln masks and goggles for the Glass-Eaters, a putou with its wings
for the Fourth Dynasty's failed candidate, a sou'wester, a liberty cap... The sculpted hero helms of W3 keep theirs
(the Shadow Abbot is rebuilt in W3a, the ceremonial ronin). Only the `head` slot changes: each tier's outfit is read
from the merged peoples file and patched with the new head (share and label kept), so apply this after W2 and W3
(`z_outlaw_w3f_*` sorts after them) and rerun it after either is rebuilt.

Writes only `bdt_*_hg_*` pieces and `out/z_outlaw_w3f_headgear_manifest.json` (apply with patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_headgear_w3f_native.py [--only bf04_reiver ...] [--preview DIR]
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
import outlaw_heroes_w3a_native as w3a  # noqa: E402  (sets sys.path, the heroes' palette)
import outlaw_bands_lib as ob  # noqa: E402
import outlaw_headgear_lib as hg  # noqa: E402
import compiler as gnat  # noqa: E402
from garments.core import set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.headgear import horn  # noqa: E402
from garments.types.accoutrements import rosette, blob  # noqa: E402

GCD = w3a.GCD
PIECE = ob.compile_piece

ob.OUT_HEX.update({
    "hg_grouse": "#2a2420",         # black grouse tail feather (BF-04 badge)
    "hg_heron": "#9aa0a4",
    "hg_ochre_feather": "#b0502a",
    "hg_eagle": "#5a4128",
    "hg_eagle_tip": "#e8e0d0",
    "hg_lynx": "#a08560",
    "hg_lynx_dk": "#4a3a28",
    "hg_amber_eye": "#c8901c",
    "hg_frigate_red": "#b01c18",
    "hg_frigate_blk": "#17151a",
    "hg_putou_gauze": "#14141a",
    "hg_cork": "#6b4f35",
    "hg_lens_smoke": "#2a2e30",
    "hg_lens_cullet": "#3f8f86",
    "hg_snow_bone": "#e6dfcc",
    "hg_turq": "#2aa198",
    "hb_stable_wool": "#d9ccb2",  # the Ostler's undyed caravanserai wool (W3c's stop)
})


def _paints() -> Dict[str, Any]:
    return {}


def sk() -> hg.Skull:
    return hg.Skull()


# =================================================================================================================
# the designs: fn(S, px) -> (parts, covers_face)
# =================================================================================================================
def d_bf04_reiver(S: hg.Skull, px: str):
    felt = P("rv_smoke", 0.06, [B("bottom", 0.0, 0.10, "solid", "rv_smoke_dk")], fabric="cloth.felt")
    dice = P("rv_raddle", 0.05, [], [PN(0.0, 1.0, "checks", "rv_raddle", "rv_oatmeal", 0.06)], fabric="cloth.wool.fulled")
    red = P("rv_raddle", 0.06, fabric="cloth.wool.fulled")
    parts = hg.tam(f"{px}_tam", felt, dice, red, S, puff=0.036)
    # the clan badge on the left of the band, a black grouse feather standing from it
    az = 1.20
    at = S.pt(S.f_brow + 0.11 + 0.03, az, 0.020)
    parts.append(rosette(f"{px}_badge", at, S.d(az), S.up, 0.016, P("rv_bronze", 0.02, fabric="metal.bronze"), n=14, thick=0.006, rigid_joint="Head"))
    parts += hg.feather(f"{px}_grouse", P("hg_grouse", 0.03, [B("top", 0.0, 0.18, "solid", "rv_oatmeal")], fabric="plumage.feathers.raptor"),
                        at + S.d(az) * 0.006, S.up * 0.85 + S.bk * 0.55 + S.d(az) * 0.10, S.bk, 0.13, 0.022, curl=0.016)
    return parts, False


def d_bf04_sergeant(S: hg.Skull, px: str):
    steel = P("rv_smoke_dk", 0.03, [B("bottom", 0.0, 0.05, "solid", "rv_bronze")], fabric="metal.steel.hammered")
    parts = hg.morion(f"{px}_bonnet", steel, P("rv_smoke_dk", 0.03, fabric="metal.steel.hammered"), S)
    # a raddle-red plume from a holder at the back of the comb
    root = S.pt(0.62 * S.f_crown, math.pi * 0.92, 0.024)
    parts.append(horn(f"{px}_holder", [root - S.up * 0.004, root + S.up * 0.020], 0.005, 0.004, P("rv_bronze", 0.02, fabric="metal.bronze"),
                      n=8, rows=4, rigid_joint="Head"))
    for k, (dl, ln) in enumerate(((-0.25, 0.15), (0.0, 0.17), (0.25, 0.14))):
        parts += hg.feather(f"{px}_plume{k}", P("rv_raddle", 0.03, fabric="plumage.feathers.raptor"), root + S.up * 0.016,
                            S.up * 0.7 + S.bk * 0.8 + S.left * dl, S.left, ln, 0.030, curl=0.030)
    return parts, False


def d_bf04_tollman(S: hg.Skull, px: str):
    felt = P("rv_leather", 0.05, fabric="cloth.felt.boiled")
    band_p = P("rv_raddle_dk", 0.04, fabric="leather.polished")
    parts = hg.capotain(f"{px}_capotain", felt, band_p, P("rv_bronze", 0.02, fabric="metal.bronze"), S)
    # the toll tokens: three bronze discs tucked in the band on the right
    for k in range(3):
        az = -0.9 - 0.22 * k
        p = S.pt(S.f_brow + 0.10 + 0.11, az, 0.026)
        parts.append(rosette(f"{px}_token{k}", p, S.d(az), S.up, 0.010, P("rv_bronze", 0.02, fabric="metal.bronze"), n=12, thick=0.004,
                             rigid_joint="Head"))
    return parts, False


# ---- BF-05 the Salt-Thirsters -----------------------------------------------------------------------------------
def d_bf05_raider(S: hg.Skull, px: str):
    cloth = P("bdt_dust_bleached", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_dust_ochre")], fabric="cloth.oiled.alkali")
    wrapc = P("bdt_salt_crust", 0.05, [B("bottom", 0.0, 0.25, "solid", "bdt_dust_ochre")], fabric="cloth.oiled.alkali")
    parts = hg.wound_turban(f"{px}_shemagh", cloth, [cloth, wrapc], S, count=6, width=0.048, cross=0.16, back_drop=0.06)
    parts.append(hg.face_veil(f"{px}_litham", P("bdt_dust_bleached", 0.05, [B("top", 0.0, 0.05, "solid", "bdt_dust_ochre")], fabric="cloth.oiled.alkali")))
    parts += hg.goggles(f"{px}_salt_gog", P("bdt_tasa_brass", 0.03, fabric="metal.brass"), P("hg_lens_smoke", 0.02, fabric="glass.moonglass"),
                        P("bdt_rawhide_grease", 0.05, fabric="leather.buckskin"), S, stand=0.030, f_adj=0.0)
    return parts, True


def d_bf05_deserter(S: hg.Skull, px: str):
    straw = P("bdt_dust_ochre", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_salt_crust")], fabric="straw.plaited")
    parts = hg.kasa(f"{px}_raker_hat", straw, P("bdt_futa_indigo", 0.05, fabric="cloth.cotton.coarse"), S, r_out=0.205, rise=0.085,
                    f_seat=0.10, dome_k=0.45, thick=0.006)
    # the havelock: brine linen over the nape and ears against the glare
    parts.append(hg.curtain(f"{px}_havelock", P("bdt_sabkha_brine", 0.06, [B("bottom", 0.0, 0.10, "solid", "bdt_salt_crust")],
                                                fabric="cloth.oiled.alkali"),
                            S, S.f_brow + 0.10, -0.12, 1.25, 2.0 * math.pi - 1.25, 0.020, flare=0.040, ease_low=0.040))
    parts.append(hg.dome(f"{px}_skullcap", P("bdt_futa_ecru", 0.05, fabric="cloth.cotton.coarse"), S, hg.cap_rim(S, 0.10, 0.46, 0.30), off=0.010))
    return parts, False


def d_bf05_lieutenant(S: hg.Skull, px: str):
    plate = P("bdt_culvert_steel", 0.03, [B("bottom", 0.0, 0.06, "solid", "bdt_salt_crust")], fabric="metal.steel.hammered")
    rib = P("bdt_tasa_brass", 0.02, fabric="metal.brass")
    mail = P("bdt_culvert_steel", 0.04, [B("bottom", 0.0, 0.06, "solid", "bdt_salt_crust")], fabric="armor.mail.hamata")
    parts = hg.spangenhelm(f"{px}_spangen", plate, rib, S, ribs=6, nasal=True, finial=rib, aventail=mail, brow_paint=rib)
    parts.append(hg.face_veil(f"{px}_litham", P("bdt_lithamindigo", 0.05, [B("top", 0.0, 0.04, "solid", "bdt_salt_crust")], fabric="cloth.cotton.coarse")))
    return parts, True


def d_bf05_drytongue(S: hg.Skull, px: str):
    plate = P("bdt_culvert_steel", 0.03, [B("bottom", 0.0, 0.05, "solid", "bdt_tasa_brass")], fabric="metal.steel.hammered")
    brass = P("bdt_tasa_brass", 0.02, fabric="metal.brass")
    silk = P("bdt_pelisse_crim", 0.04, [], [PN(0.0, 1.0, "bdt_suzani", "bdt_pelisse_gold", "bdt_pelisse_crim", 0.20)], fabric="cloth.silk.shot")
    gold = P("bdt_pelisse_gold", 0.04, fabric="cloth.silk.shot")
    mail = P("bdt_culvert_steel", 0.04, [B("bottom", 0.0, 0.05, "solid", "bdt_salt_crust")], fabric="armor.mail.hamata")
    parts = hg.spangenhelm(f"{px}_kulah", plate, brass, S, ribs=8, nasal=True, finial=None, aventail=mail, off=0.020)
    # the looted merchant's silk wound round the casque below the ribs, crossing at the brow
    parts += hg.wraps(f"{px}_turban", lambda k: silk if k % 2 == 0 else gold, S, 4, S.f_brow + 0.10, S.f_brow + 0.24, off0=0.032,
                      step=0.005, width=0.032, thick=0.012, cross=0.12, back_drop=0.08)
    z = parts[0].P[-1].mean(0)
    parts.append(horn(f"{px}_spike", [z - S.up * 0.004, z + S.up * 0.030, z + S.up * 0.075], 0.010, 0.0015, brass, n=10, rows=8, rigid_joint="Head"))
    at = S.pt(S.f_brow + 0.17, 0.0, 0.050)
    parts.append(rosette(f"{px}_medallion", at, S.fwd, S.up, 0.020, brass, n=14, thick=0.007, rigid_joint="Head"))
    return parts, False


# ---- BF-06 the Glass-Eaters -------------------------------------------------------------------------------------
def d_bf06_apprentice(S: hg.Skull, px: str):
    hide = P("ge_soot", 0.05, [B("bottom", 0.0, 0.05, "solid", "ge_fireclay")], fabric="leather.foundry.pigskin")
    parts = [hg.dome(f"{px}_coif", hide, S, hg.cap_rim(S, 0.10, 0.20, -0.02), off=0.012)]
    parts.append(hg.curtain(f"{px}_neck", hide, S, 0.22 * S.f_crown, -0.16, 1.4, 2.0 * math.pi - 1.4, 0.014, flare=0.020, ease_low=0.034))
    # the smoked lenses pushed up on the brow
    parts += hg.goggles(f"{px}_lenses", P("bdt_retort_copper", 0.03, fabric="metal.copper.mantra"), P("hg_lens_smoke", 0.02, fabric="glass.moonglass"),
                        P("ge_oilskin", 0.05, fabric="leather.polished"), S, r_lens=0.017, stand=0.022, f_adj=0.16)
    parts.append(hg.band(f"{px}_rag", P("ge_sulfur", 0.06, fabric="cloth.weave.burlap"), S, lambda az: S.f_brow + 0.07 + 0.04 * hg.back_w(az), 0.022, 0.020))
    return parts, False


def d_bf06_lieutenant(S: hg.Skull, px: str):
    clay = P("ge_fireclay", 0.06, [B("bottom", 0.0, 0.05, "solid", "ge_soot")], fabric="leather.cuir_bouilli")
    copper = P("bdt_retort_copper", 0.03, fabric="metal.copper.mantra")
    parts = [hg.dome(f"{px}_kiln", clay, S, hg.cap_rim(S, 0.02, 0.30, 0.02), off=0.020)]
    mask, _q = ob.faceplate(f"{px}_mask", clay, f_top=S.f_brow + 0.06, f_bot=-0.06, az_max=0.46 * math.pi, offset_m=0.022)
    parts.append(mask)
    parts += hg.goggles(f"{px}_eyes", copper, P("hg_lens_cullet", 0.02, fabric="glass.moonglass"), P("ge_soot", 0.05, fabric="leather.polished"),
                        S, r_lens=0.018, stand=0.034)
    # the breathing grille: a copper boss over the mouth
    at = S.pt(S.f_nose - 0.10, 0.0, 0.030)
    parts.append(blob(f"{px}_grille", at, (0.050, 0.016, 0.034), copper, n=14, rows=6, out=S.fwd, rigid_joint="Head"))
    parts.append(hg.band(f"{px}_seam", copper, S, lambda az: S.f_brow + 0.02 + 0.08 * hg.back_w(az), 0.024, 0.014))
    return parts, True


def d_bf06_retort(S: hg.Skull, px: str):
    oil = P("ge_oilskin", 0.05, [B("bottom", 0.0, 0.05, "solid", "ge_sulfur")], fabric="cloth.oilskin.tarred_seams")
    copper = P("bdt_retort_copper", 0.03, fabric="metal.copper.mantra")
    parts = [ob.hood_up(f"{px}_cowl", oil, open_front=0.84, low=-0.18, ease=0.024, ease_low=0.040)]
    parts.append(hg.face_veil(f"{px}_mask", P("bdt_char_leather", 0.05, fabric="leather.foundry.pigskin")))
    parts += hg.goggles(f"{px}_gog", copper, P("hg_lens_cullet", 0.02, fabric="glass.moonglass"), P("bdt_char_leather", 0.05, fabric="leather.polished"),
                        S, r_lens=0.018, stand=0.030)
    # the bellows snout: a ribbed leather cone out from the mouth to a copper filter can
    m0 = S.pt(S.f_nose - 0.11, 0.0, 0.026)
    m1 = m0 + S.fwd * 0.030 - S.up * 0.012
    m2 = m1 + S.fwd * 0.022 - S.up * 0.010
    parts.append(horn(f"{px}_snout", [m0, m1, m2], 0.022, 0.014, P("bdt_char_leather", 0.05, [], [PN(0.0, 1.0, "stripes", "ge_soot", "bdt_char_leather", 0.20)],
                                                                    fabric="leather.foundry.pigskin"), n=14, rows=6, rigid_joint="Head"))
    parts.append(horn(f"{px}_can", [m2 - S.fwd * 0.004, m2 + S.fwd * 0.024], 0.017, 0.017, copper, n=14, rows=4, rigid_joint="Head"))
    return parts, True


# ---- BF-07 the Tin-Skulls ---------------------------------------------------------------------------------------
def d_bf07_sniper(S: hg.Skull, px: str):
    felt = P("bdt_yak_rime", 0.06, [B("bottom", 0.0, 0.07, "solid", "bdt_frost_white")], fabric="cloth.felt.boiled")
    fur = P("bdt_frost_white", 0.07, fabric="fur.yak")
    bone = P("hg_snow_bone", 0.04, fabric="organic.bone")
    parts = [ob.hood_up(f"{px}_hood", felt, open_front=0.86, low=-0.18, ease=0.030, ease_low=0.046)]
    parts.append(hg.face_ruff(f"{px}_ruff", fur, S, off=0.034, width=0.040, thick=0.026, f_mid=S.f_eyes - 0.05, f_amp=0.36, az_amp=1.05))
    # bone snow-goggles: a carved band across the eyes with a slit, tied round the hood
    sl, _q = ob.faceplate(f"{px}_slit", bone, f_top=S.f_eyes + 0.05, f_bot=S.f_eyes - 0.05, az_max=0.38 * math.pi, offset_m=0.022, solid_thick=0.005)
    parts.append(sl)
    a = S.pt(S.f_eyes, -0.42, 0.028)
    b = S.pt(S.f_eyes, 0.42, 0.028)
    parts.append(horn(f"{px}_slit_cut", [a, S.pt(S.f_eyes, 0.0, 0.032), b], 0.0032, 0.0032, P("bdt_stalker_dark", 0.02, fabric="leather.polished"),
                      n=8, rows=7, rigid_joint="Head"))
    return parts, False


# ---- BF-08 the Fellbands (each sub-band its own beast) ------------------------------------------------------------
def d_bf08_wildcat_hand(S: hg.Skull, px: str):
    fur = P("hg_lynx", 0.06, [], [PN(0.0, 1.0, "leopard_spots", "hg_lynx_dk", "hg_lynx", 0.14)], fabric="fur.pelt")
    parts = hg.pelt_hood(f"{px}_lynx", fur, S, brow_reach=0.030, ears=fur, ear_len=0.046, tuft_paint=P("fg_soot", 0.04, fabric="fur.short"),
                         eye_paint=P("hg_amber_eye", 0.02, fabric="beads.glass"))
    return parts, False


def d_bf08_hornbairn_hand(S: hg.Skull, px: str):
    fur = P("fg_fur", 0.07, [B("bottom", 0.0, 0.05, "solid", "fg_soot")], fabric="fur.muskox")
    hornp = P("fg_bone", 0.04, [B("top", 0.0, 0.25, "solid", "fg_soot")], fabric="armor.lamellar.horn")
    parts = hg.horned_cap(f"{px}_aurochs", fur, hornp, S, span=0.12, rise=0.085, r0=0.018, fwd_curl=0.060,
                          band_paint=P("fg_daub", 0.05, [], [PN(0.0, 1.0, "ob_daub", "fg_soot", "fg_daub", 0.20)], fabric="leather.buckskin"))
    return parts, False


def d_bf08_crag_hand(S: hg.Skull, px: str):
    felt = P("fg_wool", 0.06, [B("bottom", 0.0, 0.06, "solid", "fg_soot")], fabric="cloth.felt.boiled")
    flap = P("fg_fur_lt", 0.07, [B("bottom", 0.0, 0.10, "solid", "fg_fur")], fabric="fur.sheepskin")
    parts = hg.earflap_cap(f"{px}_crag", felt, flap, S, flap_bot=0.04)
    # the drove's stone beads strung across the brow
    for k in range(7):
        az = -0.75 + 1.5 * k / 6.0
        p = S.pt(S.f_brow + 0.11 + 0.012 * math.cos(az * 2.0), az, 0.030)
        parts.append(hg.bead(f"{px}_stone{k}", P("fg_white_plate" if k % 2 else "fg_daub", 0.03, fabric="stone.tuff.polished"), p, S.d(az), 0.007))
    return parts, False


def d_bf08_deeds(S: hg.Skull, px: str):
    hide = P("fg_hide", 0.05, [B("bottom", 0.0, 0.06, "ob_daub", "fg_daub", "fg_hide", 0.12)], fabric="leather.buckskin")
    parts = [ob.hood_up(f"{px}_hood", hide, open_front=0.90, low=-0.20, ease=0.026, ease_low=0.042)]
    # the deeds-holder's antler crown: four tines rising from a daub-red band
    parts.append(hg.band(f"{px}_band", P("fg_daub", 0.05, fabric="leather.buckskin"), S, lambda az: S.f_brow + 0.12 + 0.05 * hg.back_w(az), 0.034, 0.026))
    tine = P("fg_bone", 0.04, [B("top", 0.0, 0.20, "solid", "fg_soot")], fabric="bone.horn")
    for k, az in enumerate((-0.95, -0.45, 0.45, 0.95)):
        root = S.pt(S.f_brow + 0.13, az, 0.034)
        tip = root + S.up * (0.080 - 0.018 * abs(az)) + S.d(az) * 0.030
        parts.append(horn(f"{px}_tine{k}", [root - S.d(az) * 0.006, 0.5 * (root + tip) + S.d(az) * 0.012, tip], 0.0075, 0.0018, tine,
                          n=10, rows=8, rigid_joint="Head"))
    return parts, False


# ---- BF-11 the Black Ninth --------------------------------------------------------------------------------------
def _xb_wheel(px: str, S: hg.Skull, f: float, off: float, r: float = 0.020) -> List[Any]:
    """The blacked wheel worn on a hat: a black lacquer disc with a gilt rim and boss (the band's mark)."""
    at = S.pt(f, 0.0, off)
    return [rosette(f"{px}_wheel", at, S.fwd, S.up, r, P("xb_black", 0.03, [B("bottom", 0.0, 0.006, "solid", "xb_gilt")], fabric="armor.lamellar.urushi"),
                    n=16, thick=0.006, rigid_joint="Head"),
            rosette(f"{px}_wheel_boss", at + S.fwd * 0.005, S.fwd, S.up, r * 0.32, P("xb_gilt", 0.02, fabric="metal.gold"), n=12, thick=0.005,
                    rigid_joint="Head")]


def d_bf11_shadow(S: hg.Skull, px: str):
    silk = P("xb_black_silk", 0.04, [B("bottom", 0.0, 0.03, "solid", "xb_lac")], fabric="cloth.silk.slub")
    yak = P("xb_yak", 0.07, fabric="fur.yak")
    parts = hg.zukin(f"{px}_zukin", silk, P("xb_yak", 0.06, [B("top", 0.0, 0.04, "solid", "xb_lac")], fabric="cloth.tent.black"), S)
    # the yak-hair veil hanging from a crimson cord round the brow, the wheel knotted in it
    parts.append(hg.band(f"{px}_cord", P("xb_lac", 0.04, fabric="cloth.silk.slub"), S, lambda az: S.f_brow + 0.10 + 0.08 * hg.back_w(az), 0.032, 0.012))
    parts.append(hg.curtain(f"{px}_yakveil", yak, S, 0.62 * S.f_crown, -0.10, 1.6, 2.0 * math.pi - 1.6, 0.040, flare=0.020, ease_low=0.050, rows=8, n=24))
    parts += _xb_wheel(px, S, S.f_brow + 0.10, 0.040, r=0.016)
    return parts, True


def d_bf11_pilgrim(S: hg.Skull, px: str):
    straw = P("xb_pilgrim", 0.05, [B("bottom", 0.0, 0.05, "solid", "xb_pilgrim_red")], [PN(0.0, 1.0, "checks", "xb_pilgrim", "xb_ash", 0.035)],
              fabric="straw.reed.plaited")
    parts = hg.tengai(f"{px}_tengai", straw, S, off=0.046, rim_paint=P("xb_pilgrim_red", 0.04, fabric="cloth.silk.slub"))
    return parts, True


def d_bf11_warden(S: hg.Skull, px: str):
    lac = P("xb_warden", 0.03, [B("bottom", 0.0, 0.04, "solid", "xb_gilt")], fabric="armor.lamellar.urushi")
    parts = hg.kasa(f"{px}_ichimonji", lac, P("xb_black", 0.03, fabric="armor.lamellar.urushi"), S, r_out=0.210, rise=0.040, f_seat=0.09,
                    dome_k=0.85, thick=0.006)
    parts.append(hg.dome(f"{px}_hachimaki", P("xb_ash", 0.05, fabric="cloth.weave.plain"), S, hg.cap_rim(S, 0.06, 0.44, 0.30), off=0.010))
    # the unpaid road warden's seal: a lacquer tablet hung from the kasa's cords at the chin
    for side, sg in (("L", 1.0), ("R", -1.0)):
        a = S.pt(S.f_brow + 0.10, sg * 1.45, 0.020)
        b = S.pt(S.f_nose - 0.18, sg * 0.95, 0.024)
        parts.append(horn(f"{px}_cord{side}", [a, 0.5 * (a + b) + S.d(sg * 1.2) * 0.010, b], 0.0022, 0.0022, P("xb_lac", 0.04, fabric="cloth.silk.slub"),
                          n=6, rows=6, rigid_joint="Head"))
    return parts, False


def d_bf11_sworn(S: hg.Skull, px: str):
    lac = P("xb_black", 0.03, [B("bottom", 0.0, 0.03, "solid", "xb_gilt")], [PN(0.0, 1.0, "fluted", "xb_black_silk", "xb_black", 0.06)],
            fabric="armor.lamellar.urushi")
    laced = P("xb_black", 0.03, [B("bottom", 0.0, 0.04, "solid", "xb_gilt")], [PN(0.0, 1.0, "lamellar_scale", "xb_lac", "xb_black", 0.08)],
              fabric="armor.lamellar.urushi")
    gilt = P("xb_gilt", 0.02, fabric="metal.gold")
    parts = hg.spangenhelm(f"{px}_kabuto", lac, gilt, S, ribs=8, nasal=False, finial=None, aventail=None, off=0.020)
    # the shikoro: crimson-laced black lamellar flaring over the nape and shoulders
    parts.append(hg.curtain(f"{px}_shikoro", laced, S, 0.36 * S.f_crown, -0.24, 1.10, 2.0 * math.pi - 1.10, 0.024, flare=0.060, ease_low=0.050, rows=10, n=32))
    # the fore-crest: the blacked wheel in a gilt crescent; a black yak-hair plume from the tehen
    parts += _xb_wheel(px, S, S.f_brow + 0.16, 0.034, r=0.022)
    c0 = S.pt(S.f_brow + 0.12, 0.0, 0.032)
    for side, sg in (("L", 1.0), ("R", -1.0)):
        parts.append(horn(f"{px}_kuwagata{side}", [c0, c0 + S.up * 0.040 + S.left * (sg * 0.030) + S.fwd * 0.008,
                                                    c0 + S.up * 0.085 + S.left * (sg * 0.045) + S.fwd * 0.004], 0.005, 0.0016, gilt,
                          n=8, rows=8, rigid_joint="Head"))
    z = parts[0].P[-1].mean(0)
    for k in range(5):
        ang = (k - 2) * 0.22
        tip = z + S.up * 0.050 + S.bk * 0.090 + S.left * (math.sin(ang) * 0.05)
        parts.append(horn(f"{px}_plume{k}", [z + S.up * 0.004, z + S.up * 0.040 + S.bk * 0.030 + S.left * (math.sin(ang) * 0.02), tip,
                                              tip + S.bk * 0.040 - S.up * 0.030], 0.0065, 0.0015, P("xb_yak", 0.07, fabric="fur.yak"),
                          n=8, rows=9, rigid_joint="Head"))
    return parts, False


# ---- BF-12 the Dust-Devils --------------------------------------------------------------------------------------
def d_bf12_raider(S: hg.Skull, px: str):
    goat = P("dd_goathair", 0.07, [B("bottom", 0.0, 0.05, "solid", "dd_ochre")], fabric="cloth.tent.black")
    sadu = P("dd_wool", 0.05, [], [PN(0.0, 1.0, "ob_sadu", "dd_ochre", "dd_goathair", 0.16)], fabric="cloth.wool.fulled")
    parts = [ob.hood_up(f"{px}_kef", goat, open_front=0.90, low=-0.20, ease=0.024, ease_low=0.042)]
    # the rolled war band (sadu weave) worn thick over the headcloth, its ends hanging at the left temple
    parts += hg.wraps(f"{px}_roll", lambda k: sadu, S, 2, S.f_brow + 0.12, S.f_brow + 0.15, off0=0.034, step=0.010, width=0.024, thick=0.014,
                      cross=0.02, back_drop=0.06)
    az = 1.35
    for k in range(2):
        pts = [S.pt(S.f_brow + 0.12 - 0.02 * k, az, 0.050)]
        for q in (0.3, 0.65, 1.0):
            pts.append(S.c(S.f_brow + 0.12 - q * 0.45) + S.d(az + 0.15 * k) * (0.105 + 0.010 * q))
        parts.append(hg.ribbon(f"{px}_end{k}", np.array(pts), np.array([S.d(az)] * 4), np.linspace(0.024, 0.018, 4), 0.006, sadu))
    parts += hg.feather(f"{px}_eagle", P("hg_eagle", 0.03, [B("top", 0.0, 0.22, "solid", "hg_eagle_tip")], fabric="plumage.feathers.raptor"),
                        S.pt(0.75 * S.f_crown, math.pi * 0.85, 0.046), S.up * 0.4 + S.bk * 0.8 - S.left * 0.2, S.left, 0.15, 0.026, curl=0.010)
    return parts, False


def d_bf12_scout(S: hg.Skull, px: str):
    fox = P("dd_ochre_hi", 0.06, [B("bottom", 0.0, 0.08, "solid", "dd_buck_dk")], fabric="fur.pelt")
    parts = hg.pelt_hood(f"{px}_fox", fox, S, brow_reach=0.040, ears=P("dd_ochre_hi", 0.06, [B("top", 0.0, 0.30, "solid", "dd_goathair")], fabric="fur.short"),
                         ear_len=0.052, eye_paint=P("hb_crow", 0.02, fabric="beads.glass"), hood_low=-0.22)
    parts.append(hg.face_veil(f"{px}_litham", P("dd_indigo", 0.05, [B("top", 0.0, 0.04, "solid", "dd_ochre")], fabric="cloth.weave.plain")))
    return parts, True


def d_bf12_warleader(S: hg.Skull, px: str):
    hide = P("dd_buck_dk", 0.05, [B("bottom", 0.0, 0.05, "solid", "dd_ochre")], fabric="leather.buckskin")
    hornp = P("dd_horn", 0.04, [B("top", 0.0, 0.30, "solid", "dd_ochre")], fabric="armor.lamellar.horn")
    parts = hg.horned_cap(f"{px}_bison", hide, hornp, S, span=0.10, rise=0.060, r0=0.015, fwd_curl=0.030,
                          band_paint=P("dd_ochre", 0.04, [], [PN(0.0, 1.0, "ob_sadu", "dd_horn", "dd_ochre", 0.16)], fabric="leather.buckskin"))
    # the crow-feather trailer down the back
    fe = P("hb_crow", 0.03, [B("top", 0.0, 0.12, "solid", "hb_crow_sheen")], fabric="plumage.feathers.raptor")
    for k in range(6):
        f = 0.82 * S.f_crown - k * 0.09
        root = S.pt(f, math.pi, 0.030 + 0.004 * k)
        parts += hg.feather(f"{px}_trail{k}", fe, root, -S.up * 0.6 + S.bk * 0.8, S.left, 0.10, 0.024, curl=0.008)
    return parts, False


# ---- BF-13 the Goldclaws: lizardmen heads (mod_head_lizard) carry no human skull, so their casques and the drover's
# reed band (W2, through the lizardmen compiler) stay; a hat on the human skull sat inside the snout (render 2026-12-16)


# ---- BF-14 the Ifrilen (Red Frills) -----------------------------------------------------------------------------
def _if_mirror(px: str, S: hg.Skull, f: float, off: float, r: float = 0.016) -> List[Any]:
    at = S.pt(f, 0.0, off)
    return [rosette(f"{px}_mirror", at, S.fwd, S.up, r, P("if_tin", 0.02, fabric="metal.tin.patchwork"), n=16, thick=0.005, rigid_joint="Head"),
            rosette(f"{px}_mirror_rim", at - S.fwd * 0.002, S.fwd, S.up, r * 1.25, P("if_crimson", 0.03, fabric="leather.polished"), n=16, thick=0.004,
                    rigid_joint="Head")]


def d_bf14_breaker(S: hg.Skull, px: str):
    lac = P("if_crimson", 0.03, [B("bottom", 0.0, 0.04, "solid", "if_crimson_dk")], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_crimson", 0.14)],
            fabric="armor.lamellar.urushi")
    parts = [hg.dome(f"{px}_cap", lac, S, hg.cap_rim(S, 0.09, 0.42, 0.22), off=0.018)]
    parts += hg.frill(f"{px}_frill", P("if_crimson", 0.03, [B("top", 0.0, 0.20, "solid", "if_crimson_dk")], fabric="leather.polished"), S, blades=7,
                      length=0.090, spread=1.5, off=0.022, tilt=0.45)
    parts += _if_mirror(px, S, S.f_brow + 0.12, 0.024)
    return parts, False


def d_bf14_rider(S: hg.Skull, px: str):
    ind = P("if_indigo", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_tin")], fabric="cloth.weave.plain")
    ind2 = P("if_indigo", 0.04, [], [PN(0.0, 1.0, "ob_tocapu", "if_tin", "if_indigo", 0.18)], fabric="cloth.weave.plain")
    parts = hg.wound_turban(f"{px}_tagelmust", ind, [ind, ind2], S, count=10, cross=0.14, back_drop=0.12,
                            f_hi=0.96 * S.f_crown, front_lift=0.03)
    parts.append(hg.face_veil(f"{px}_veil", P("if_indigo", 0.04, [B("top", 0.0, 0.03, "solid", "if_crimson")], fabric="cloth.weave.plain"),
                              top=S.f_eyes - 0.04))
    parts += _if_mirror(px, S, S.f_brow + 0.14, 0.050, r=0.012)
    return parts, True


def d_bf14_lieutenant(S: hg.Skull, px: str):
    parts, cf = d_bf14_rider(S, px)
    parts += hg.frill(f"{px}_frill", P("if_crimson", 0.03, [B("top", 0.0, 0.20, "solid", "if_crimson_dk")], fabric="leather.polished"), S, blades=9,
                      length=0.110, spread=1.7, f_root=0.66 * S.f_crown, off=0.050, tilt=0.40, tip_paint=P("if_tin", 0.02, fabric="metal.tin.patchwork"))
    return parts, cf


def d_ostler_day(S: hg.Skull, px: str):
    wool = P("hb_stable_wool", 0.05, [B("bottom", 0.0, 0.02, "solid", "if_indigo")], fabric="cloth.weave.plain")
    ind = P("if_indigo", 0.05, fabric="cloth.weave.plain")
    parts = hg.wound_turban(f"{px}_turban", wool, [wool, wool, ind], S, count=7, cross=0.10, back_drop=0.08,
                            f_hi=0.84 * S.f_crown, tail_paint=ind, tail_len=0.14)
    return parts, False


def d_ostler_night(S: hg.Skull, px: str):
    ind = P("if_indigo", 0.04, [], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_indigo", 0.16)], fabric="cloth.wool.fulled")
    blk = P("if_black", 0.04, fabric="cloth.weave.plain")
    parts = hg.wound_turban(f"{px}_turban", blk, [blk, ind], S, count=10, cross=0.16, back_drop=0.12, f_hi=0.98 * S.f_crown,
                            front_lift=0.04)
    parts.append(hg.face_veil(f"{px}_veil", P("if_indigo", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_tin")], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_indigo", 0.14)],
                                                fabric="cloth.wool.fulled"), top=S.f_eyes - 0.04))
    parts += hg.frill(f"{px}_frill", P("if_crimson", 0.03, [B("top", 0.0, 0.20, "solid", "if_crimson_dk")], fabric="leather.polished"), S, blades=11,
                      length=0.130, spread=1.9, f_root=0.66 * S.f_crown, off=0.052, tilt=0.35, tip_paint=P("if_tin", 0.02, fabric="metal.tin.patchwork"))
    parts += _if_mirror(px, S, S.f_brow + 0.15, 0.055, r=0.018)
    return parts, True


# ---- BF-16 the Fourth Dynasty -----------------------------------------------------------------------------------
def _putou(px: str, S: hg.Skull, gauze: Any, wing_paint: Any, wing_len: float, broken: bool = False) -> List[Any]:
    """The court scholar's black gauze cap: a low cap, a raised back lobe, two long flat wings out from its back."""
    parts = [hg.dome(f"{px}_cap", gauze, S, hg.cap_rim(S, 0.10, 0.46, 0.30), off=0.014)]
    lobe_f = lambda az: 0.62 * S.f_crown + 0.16 * hg.front_w(az)
    parts.append(hg.tall_crown(f"{px}_lobe", gauze, S, lobe_f, 0.020, 0.062, lambda t: 0.72 - 0.10 * t, top_dome=0.016, lean=-0.30, rows=8))
    root_c = S.pt(0.60 * S.f_crown, math.pi, 0.012)
    for side, sg in (("L", 1.0), ("R", -1.0)):
        if broken and side == "R":
            # struck from the rolls: the right wing snapped short and hanging
            parts.append(hg.vane(f"{px}_wing{side}", wing_paint, root_c + S.left * (sg * 0.030), S.left * sg * 0.6 - S.up * 0.8, S.up, 0.050,
                                 lambda t: 0.024, curl=0.004, rows=6, cols=5, thick=0.003))
            continue
        parts.append(hg.vane(f"{px}_wing{side}", wing_paint, root_c + S.left * (sg * 0.030), S.left * sg + S.bk * 0.08, S.up, wing_len,
                             lambda t: 0.024 + 0.006 * (t > 0.85), curl=0.0, rows=8, cols=5, thick=0.003))
    return parts


def d_bf16_candidate(S: hg.Skull, px: str):
    gauze = P("hg_putou_gauze", 0.04, [B("bottom", 0.0, 0.05, "solid", "fd_ink")], fabric="cloth.silk.slub")
    return _putou(px, S, gauze, P("hg_putou_gauze", 0.03, [B("top", 0.0, 0.10, "solid", "fd_wax")], fabric="cloth.silk.slub"), 0.19), False


def d_bf16_preceptor(S: hg.Skull, px: str):
    gauze = P("fd_court_dk", 0.04, [B("bottom", 0.0, 0.05, "solid", "fd_verdigris")], fabric="cloth.silk.slub")
    parts = _putou(px, S, gauze, P("fd_court_dk", 0.03, [B("top", 0.0, 0.10, "solid", "fd_verdigris")], fabric="cloth.silk.slub"), 0.17, broken=True)
    # the seal-wax strike across the brow, and the struck seal hung at the temple
    parts.append(hg.band(f"{px}_strike", P("fd_wax", 0.03, fabric="leather.polished"), S, lambda az: S.f_brow + 0.13 + 0.08 * hg.back_w(az), 0.020, 0.012))
    at = S.pt(S.f_brow + 0.12, 1.2, 0.024)
    parts.append(rosette(f"{px}_seal", at, S.d(1.2), S.up, 0.014, P("fd_wax", 0.03, fabric="leather.polished"), n=12, thick=0.006, rigid_joint="Head"))
    return parts, False


def d_bf16_officer(S: hg.Skull, px: str):
    bronze = P("fd_verdigris", 0.03, [B("bottom", 0.0, 0.05, "solid", "fd_bronze")], [PN(0.0, 1.0, "ob_fishscale", "fd_bronze", "fd_verdigris", 0.10)],
               fabric="metal.bronze.verdigris")
    lam = P("fd_court_dk", 0.04, [B("bottom", 0.0, 0.05, "solid", "fd_verdigris")], [PN(0.0, 1.0, "lamellar_scale", "fd_verdigris", "fd_court_dk", 0.10)],
            fabric="armor.lamellar.bronze")
    parts = hg.spangenhelm(f"{px}_helm", bronze, P("fd_bronze", 0.02, fabric="metal.bronze"), S, ribs=6, nasal=False, finial=None, aventail=lam,
                           brow_paint=P("fd_bronze", 0.02, fabric="metal.bronze"), av_low=-0.22)
    z = parts[0].P[-1].mean(0)
    # the plume tube and its tassel of seal-red horsehair
    parts.append(horn(f"{px}_tube", [z - S.up * 0.004, z + S.up * 0.050], 0.008, 0.007, P("fd_bronze", 0.02, fabric="metal.bronze"), n=10, rows=4, rigid_joint="Head"))
    top = z + S.up * 0.050
    for k in range(7):
        ang = 2.0 * math.pi * k / 7
        d = S.fwd * math.cos(ang) + S.left * math.sin(ang)
        parts.append(horn(f"{px}_tassel{k}", [top, top + d * 0.020 + S.up * 0.008, top + d * 0.040 - S.up * 0.030, top + d * 0.048 - S.up * 0.075],
                          0.0040, 0.0012, P("fd_wax", 0.06, fabric="fur.short"), n=6, rows=8, rigid_joint="Head"))
    return parts, False


# ---- BF-17 the Halved -------------------------------------------------------------------------------------------
def d_bf17_halved_spear(S: hg.Skull, px: str):
    slate = P("kh_slate", 0.04, [B("bottom", 0.0, 0.05, "solid", "kh_bronze")], [PN(0.0, 1.0, "ob_dyad", "kh_ash", "kh_slate", 0.12)], fabric="cloth.felt.boiled")
    bronze = P("kh_bronze", 0.02, fabric="metal.bronze")
    parts = [hg.dome(f"{px}_cap", slate, S, hg.cap_rim(S, 0.08, 0.40, 0.20), off=0.018)]
    parts.append(hg.band(f"{px}_brow", bronze, S, lambda az: S.f_brow + 0.10 + 0.05 * hg.back_w(az), 0.022, 0.022))
    # the halved finial: the front half of a bronze crest, cut off square at the crown
    parts.append(hg.crest(f"{px}_half_crest", 0.046, bronze, rows=5, cols=11, sweep=0.0, a0=-1.15, a1=0.05, thick=0.006, host_part=parts[0]))
    return parts, False


def d_bf17_powder(S: hg.Skull, px: str):
    quilt = P("kh_ash", 0.05, [B("bottom", 0.0, 0.05, "solid", "kh_soot")], [PN(0.0, 1.0, "quilt", "kh_slate", "kh_ash", 0.12)], fabric="cloth.quilted.diamond")
    parts = [ob.hood_up(f"{px}_hood", quilt, open_front=0.84, low=-0.20, ease=0.030, ease_low=0.046)]
    parts.append(hg.face_veil(f"{px}_rag", P("kh_nitre", 0.06, [B("top", 0.0, 0.05, "solid", "kh_soot")], fabric="cloth.cotton.coarse")))
    # the cook's leather nose guard and the brass match-case at the temple
    a = S.pt(S.f_eyes + 0.03, 0.0, 0.030)
    b = S.pt(S.f_nose - 0.02, 0.0, 0.034)
    parts.append(hg.ribbon(f"{px}_noseguard", np.array([a, 0.5 * (a + b) + S.fwd * 0.004, b]), np.array([S.fwd] * 3), 0.020, 0.004,
                           P("kh_soot", 0.05, fabric="leather.polished")))
    parts.append(hg.band(f"{px}_strap", P("kh_soot", 0.05, fabric="leather.polished"), S, lambda az: S.f_eyes + 0.03, 0.046, 0.012))
    m = S.pt(S.f_brow + 0.06, 1.45, 0.046)
    parts.append(horn(f"{px}_matchcase", [m - S.up * 0.020, m + S.up * 0.020], 0.008, 0.008, P("kh_bronze", 0.02, fabric="metal.brass"), n=10, rows=4,
                      rigid_joint="Head"))
    return parts, True


# ---- PF-02 Tei Lete (the Red Tails) -----------------------------------------------------------------------------
def _red_tails(px: str, S: hg.Skull, n: int, f: float, off: float, length: float) -> List[Any]:
    """Frigatebird tail feathers, red-dyed, standing in a fan at the back of the head."""
    out = []
    fe = P("hg_frigate_red", 0.03, [B("top", 0.0, 0.15, "solid", "hg_frigate_blk")], fabric="plumage.feathers.raptor")
    for k in range(n):
        t = k / float(max(n - 1, 1)) - 0.5
        az = math.pi + t * 1.2
        root = S.pt(f, az, off)
        out += hg.feather(f"{px}_tail{k}", fe, root, S.up * 0.9 + S.d(az) * 0.35 + S.left * (-t * 0.5), S.d(az), length * (1.0 - 0.3 * abs(t)), 0.024,
                          curl=0.014)
    return out


def d_pf02_rover(S: hg.Skull, px: str):
    tapa = P("tl_tapa", 0.05, [], [PN(0.0, 1.0, "ob_tapa", "tl_tapa_dk", "tl_tapa", 0.14)], fabric="cloth.bark.tapa")
    parts = [hg.band(f"{px}_band", P("tl_red", 0.05, fabric="cloth.bark.tapa"), S, lambda az: S.f_brow + 0.08 + 0.10 * hg.back_w(az), 0.016, 0.034, thick=0.008)]
    parts.append(hg.dome(f"{px}_wrap", tapa, S, hg.cap_rim(S, 0.10, 0.50, 0.36), off=0.012))
    at = S.pt(S.f_brow + 0.08, 0.0, 0.026)
    parts.append(rosette(f"{px}_moon", at, S.fwd, S.up, 0.022, P("tl_shell", 0.02, fabric="shell.nacre"), n=16, thick=0.005, rigid_joint="Head"))
    parts += _red_tails(px, S, 5, 0.60 * S.f_crown, 0.024, 0.16)
    return parts, False


def d_pf02_pilot(S: hg.Skull, px: str):
    pand = P("tl_rattan", 0.05, [B("bottom", 0.0, 0.05, "solid", "tl_red")], [PN(0.0, 1.0, "checks", "tl_rattan", "tl_tapa_dk", 0.04)], fabric="straw.plaited")
    parts = hg.kasa(f"{px}_hat", pand, P("tl_red", 0.04, fabric="cloth.bark.tapa"), S, r_out=0.200, rise=0.130, f_seat=0.10, dome_k=0.0, peak_r=0.006)
    # the red tail streamer from the peak
    z = parts[0].P[0].mean(0)
    pts = [z + S.up * 0.004, z + S.bk * 0.06 + S.up * 0.010, z + S.bk * 0.14 - S.up * 0.010, z + S.bk * 0.21 - S.up * 0.050]
    parts.append(hg.ribbon(f"{px}_streamer", np.array(pts), np.array([S.up] * 4), np.linspace(0.026, 0.018, 4), 0.003, P("tl_red", 0.04, fabric="cloth.bark.tapa")))
    return parts, False


def d_pf02_lieutenant(S: hg.Skull, px: str):
    rattan = P("tl_red", 0.03, [B("bottom", 0.0, 0.05, "solid", "tl_red_dk")], [PN(0.0, 1.0, "checks", "tl_red", "tl_red_dk", 0.04)], fabric="armor.rattan.sennit")
    parts = hg.spangenhelm(f"{px}_helm", rattan, P("tl_shell", 0.02, fabric="shell.nacre"), S, ribs=4, nasal=False, finial=None, aventail=None, off=0.020)
    parts += _red_tails(px, S, 7, 0.86 * S.f_crown, 0.020, 0.20)
    at = S.pt(S.f_brow + 0.12, 0.0, 0.028)
    parts.append(rosette(f"{px}_moon", at, S.fwd, S.up, 0.024, P("tl_white", 0.02, fabric="shell.nacre"), n=16, thick=0.006, rigid_joint="Head"))
    return parts, False


# ---- PF-07 the Lake Reavers -------------------------------------------------------------------------------------
def d_pf07_oarsman(S: hg.Skull, px: str):
    knit = P("lr_lyewhite", 0.06, [B("bottom", 0.0, 0.18, "solid", "lr_wool")], fabric="cloth.gansey.sea_knit")
    rim = hg.cap_rim(S, 0.08, 0.46, 0.30)
    # a long stocking cap: the crown flops back and to the side, a bronze ring holding the tip
    parts = [hg.dome(f"{px}_cap", knit, S, rim, off=0.012)]
    z = parts[0].P[-1].mean(0)
    pts = [z - S.up * 0.020 + S.bk * 0.010, z + S.up * 0.010 + S.bk * 0.040, z - S.up * 0.010 + S.bk * 0.090 + S.left * 0.020,
           z - S.up * 0.060 + S.bk * 0.120 + S.left * 0.035]
    parts.append(horn(f"{px}_sock", pts, 0.050, 0.014, knit, n=18, rows=10, rigid_joint="Head"))
    parts.append(horn(f"{px}_ring", [pts[-1] + (pts[-1] - pts[-2]) * 0.05, pts[-1] + (pts[-1] - pts[-2]) * 0.20], 0.017, 0.017,
                      P("lr_bronze", 0.02, fabric="metal.bronze"), n=12, rows=3, rigid_joint="Head"))
    return parts, False


def d_pf07_steersman(S: hg.Skull, px: str):
    oil = P("lr_oilskin", 0.04, [B("bottom", 0.0, 0.04, "solid", "lr_tar")], fabric="cloth.oilskin.tarred_seams")
    rim = hg.cap_rim(S, 0.09, 0.44, 0.28)
    parts = [hg.dome(f"{px}_crown", oil, S, rim, off=0.016)]
    base, dirs = hg.ring(S, lambda az: rim(az) + 0.010, 0.018, 48)
    parts += hg.brim2(f"{px}_brim", oil, S, base, dirs, lambda az: 0.030 + 0.075 * hg.back_w(az, 1.5), droop=lambda az: 0.050 * hg.back_w(az, 1.5) + 0.010,
                      thick=0.005)
    for side, sg in (("L", 1.0), ("R", -1.0)):
        a = S.pt(S.f_brow + 0.05, sg * 1.55, 0.020)
        b = S.pt(S.f_nose - 0.17, sg * 0.75, 0.022)
        parts.append(horn(f"{px}_tie{side}", [a, 0.5 * (a + b) + S.d(sg * 1.2) * 0.008, b], 0.0026, 0.0026, P("lr_rope", 0.04, fabric="straw.plaited"),
                          n=6, rows=6, rigid_joint="Head"))
    return parts, False


def d_pf07_thane(S: hg.Skull, px: str):
    bronze = P("lr_bronze", 0.03, [B("bottom", 0.0, 0.05, "solid", "lr_verdigris")], fabric="metal.bronze")
    mail = P("lr_lyegrey", 0.04, [B("bottom", 0.0, 0.05, "solid", "lr_bronze")], fabric="armor.mail.hamata")
    parts = hg.spangenhelm(f"{px}_helm", bronze, P("lr_verdigris", 0.03, fabric="metal.bronze.verdigris"), S, ribs=4, nasal=False, finial=None,
                           aventail=mail, brow_paint=P("lr_verdigris", 0.03, fabric="metal.bronze.verdigris"), av_low=-0.24)
    # the eye guard (the compiler reads "spectacle" in a name as eyeglasses): two bronze rings round the eyes from the brow band, a nasal between
    for side, sg in (("L", 1.0), ("R", -1.0)):
        c = S.pt(S.f_eyes + 0.01, sg * 0.30, 0.030)
        pts = []
        for k in range(17):
            th = 2.0 * math.pi * k / 16
            pts.append(c + S.left * (sg * 0.024 * math.cos(th)) + S.up * (0.019 * math.sin(th)))
        parts.append(hg.ribbon(f"{px}_eyering{side}", np.array(pts), np.array([S.fwd] * 17), 0.010, 0.004, bronze))
    a = S.pt(S.f_brow + 0.10, 0.0, 0.026)
    b = S.pt(S.f_nose - 0.02, 0.0, 0.026)
    parts.append(hg.ribbon(f"{px}_nasal", np.array([a, 0.5 * (a + b) + S.fwd * 0.004, b]), np.array([S.fwd] * 3), 0.014, 0.004, bronze))
    # the white fir sprig the thanes wear
    parts += hg.feather(f"{px}_fir", P("lr_firwhite", 0.04, fabric="plumage.feathers.raptor"), S.pt(0.70 * S.f_crown, 1.3, 0.028),
                        S.up * 0.8 + S.bk * 0.6, S.bk, 0.09, 0.020, curl=0.008)
    return parts, False


# ---- PF-08 the Bargewreckers ------------------------------------------------------------------------------------
def d_pf08_fisher(S: hg.Skull, px: str):
    knit = P("bw_fisher", 0.06, [], [PN(0.0, 1.0, "stripes", "bw_fisher_dk", "bw_fisher", 0.05)], fabric="cloth.gansey.sea_knit")
    rim = hg.cap_rim(S, 0.07, 0.44, 0.28)
    parts = [hg.dome(f"{px}_cap", knit, S, rim, off=0.012, field=lambda az, v: 0.010 * math.sin(math.pi * v))]
    # the rolled cuff, two rolls thick, and the lures hooked through it
    parts += hg.wraps(f"{px}_cuff", lambda k: knit, S, 2, S.f_brow + 0.06, S.f_brow + 0.10, off0=0.024, step=0.008, width=0.030, thick=0.016, cross=0.0,
                      back_drop=0.06)
    for k in range(3):
        az = 1.0 + 0.25 * k
        p = S.pt(S.f_brow + 0.09, az, 0.046)
        parts.append(horn(f"{px}_lure{k}", [p, p - S.up * 0.016 + S.d(az) * 0.004, p - S.up * 0.024 - S.fwd * 0.004], 0.0028, 0.0012,
                          P("bw_rep_red" if k == 1 else "bw_iron", 0.03, fabric="metal.iron"), n=6, rows=5, rigid_joint="Head"))
    return parts, False


def d_pf08_hookman(S: hg.Skull, px: str):
    tar = P("bdt_souwester", 0.04, [B("bottom", 0.0, 0.04, "solid", "bw_tar")], fabric="cloth.oilskin.tarred_seams")
    rim = hg.cap_rim(S, 0.08, 0.44, 0.28)
    parts = [hg.dome(f"{px}_crown", tar, S, rim, off=0.016, field=lambda az, v: 0.006 * math.sin(math.pi * v))]
    base, dirs = hg.ring(S, lambda az: rim(az) + 0.010, 0.018, 48)
    parts += hg.brim2(f"{px}_brim", tar, S, base, dirs, lambda az: 0.035 + 0.070 * hg.back_w(az, 1.2), lift=lambda az: 0.022 * hg.front_w(az, 2.0),
                      droop=lambda az: 0.045 * hg.back_w(az, 1.2), thick=0.005)
    return parts, False


def d_pf08_night(S: hg.Skull, px: str):
    blk = P("bw_night", 0.05, [B("bottom", 0.0, 0.06, "net_mesh", "bw_hemp", "bw_night", 0.10)], fabric="cloth.canvas.oiled")
    net = P("bw_night", 0.05, [], [PN(0.0, 1.0, "net_mesh", "bw_hemp", "bw_night", 0.06)], fabric="cloth.canvas.oiled")
    parts = [ob.hood_up(f"{px}_hood", blk, open_front=0.82, low=-0.18, ease=0.024, ease_low=0.040)]
    parts.append(hg.face_veil(f"{px}_tarmask", P("bw_tar", 0.03, fabric="cloth.oilskin.tarred_seams"), top=S.f_eyes - 0.04))
    # the net hung over the brow to the eyes and rope wound round the crown
    parts.append(hg.curtain(f"{px}_netveil", net, S, S.f_brow + 0.12, S.f_eyes + 0.02, -1.25, 1.25, 0.036, flare=0.006, ease_low=0.036, rows=6, n=24,
                            rigid=True))
    parts += hg.wraps(f"{px}_rope", lambda k: P("bw_hemp", 0.05, fabric="straw.plaited"), S, 2, S.f_brow + 0.13, S.f_brow + 0.16, off0=0.040, step=0.008,
                      width=0.012, thick=0.012, cross=0.03, back_drop=0.06)
    return parts, True


def d_pf08_speaker(S: hg.Skull, px: str):
    red = P("bw_rep_red", 0.05, [B("bottom", 0.0, 0.08, "solid", "bw_fisher_dk")], fabric="cloth.felt")
    rim = hg.cap_rim(S, 0.08, 0.44, 0.28)
    # the liberty cap: its crown rises and folds forward over the brow
    parts = [hg.dome(f"{px}_cap", red, S, rim, off=0.014)]
    z = parts[0].P[-1].mean(0)
    pts = [z - S.up * 0.030, z + S.up * 0.020 + S.fwd * 0.010, z + S.up * 0.030 + S.fwd * 0.060, z + S.up * 0.005 + S.fwd * 0.100]
    parts.append(horn(f"{px}_fold", pts, 0.055, 0.016, red, n=20, rows=10, rigid_joint="Head"))
    parts.append(hg.band(f"{px}_band", P("bw_fisher_dk", 0.05, fabric="cloth.wool.fulled"), S, lambda az: rim(az) + 0.018, 0.016, 0.022))
    at = S.pt(S.f_brow + 0.12, 1.25, 0.022)
    parts.append(rosette(f"{px}_cockade", at, S.d(1.25), S.up, 0.018, P("bw_canvas", 0.04, [], [PN(0.0, 1.0, "rays", "bw_rep_red", "bw_canvas", 0.5)],
                                                                         fabric="cloth.wool.fulled"), n=16, thick=0.006, rigid_joint="Head"))
    return parts, False


# =================================================================================================================
# tier -> (piece key, label, design)
# =================================================================================================================
DESIGNS: Dict[str, Tuple[str, str, Callable]] = {
    "bf04_reiver": ("bf04_bonnet", "Reiver's Smoke-Grey Bonnet, Raddle Dice Band & Grouse Feather", d_bf04_reiver),
    "bf04_sergeant": ("bf04_steel_bonnet", "Reiver Sergeant's Steel Bonnet & Raddle Plume", d_bf04_sergeant),
    "bf04_tollman": ("bf04_capotain", "Tollman's Tall Capotain, Buckle & Toll Tokens", d_bf04_tollman),
    "bf05_salt_thirster_raider": ("bf05_shemagh", "Salt-Thirster's Wound Shemagh, Litham & Brass Salt-Goggles", d_bf05_raider),
    "bf05_solta_pan_deserter": ("bf05_raker_hat", "Solta Deserter's Peaked Raker Hat & Brine Havelock", d_bf05_deserter),
    "bf05_salt_thirster_lieutenant": ("bf05_spangen", "Salt-Thirster Lieutenant's Brass-Ribbed Spangenhelm, Mail & Litham", d_bf05_lieutenant),
    "boss_dry_tongue_bf05": ("bf05_drytongue_kulah", "Dry-Tongue's Spiked Kulah, Wound Crimson Silk & Brass Medallion", d_bf05_drytongue),
    "bf06_apprentice": ("bf06_coif", "Glass-Eater Apprentice's Leather Coif & Pushed-Up Smoked Lenses", d_bf06_apprentice),
    "bf06_lieutenant": ("bf06_kiln_mask", "Glass-Eater Lieutenant's Fire-Clay Kiln Mask & Cullet Eyes", d_bf06_lieutenant),
    "bf_retort_raider": ("bf06_bellows_cowl", "Retort Raider's Oilskin Cowl, Goggles & Bellows Snout", d_bf06_retort),
    "bf07_godsgate_scrap_sniper": ("bf07_snow_hood", "Scrap-Sniper's Rime Hood, Yak Ruff & Bone Snow-Goggles", d_bf07_sniper),
    "bf08_wildcat_hand": ("bf08_lynx_hood", "Wildcat's Lynx-Pelt Hood with Ears & Amber Eyes", d_bf08_wildcat_hand),
    "bf08b_hornbairn_hand": ("bf08_aurochs_cap", "Hornbairn's Muskox Cap & Aurochs Horns", d_bf08_hornbairn_hand),
    "bf08c_crag_drove_hand": ("bf08_crag_cap", "Crag Drove's Ear-Flapped Felt Cap & Brow Stones", d_bf08_crag_hand),
    "bf08_wildcat_deeds_holder": ("bf08_deeds_tines", "Deeds-Holder's Daubed Hood & Antler Crown", d_bf08_deeds),
    "bf08b_hornbairn_deeds_holder": ("bf08_deeds_tines", "Deeds-Holder's Daubed Hood & Antler Crown", d_bf08_deeds),
    "bf08c_crag_drove_deeds_holder": ("bf08_deeds_tines", "Deeds-Holder's Daubed Hood & Antler Crown", d_bf08_deeds),
    "bf11_shadow": ("bf11_zukin", "Black Ninth Shadow's Silk Zukin, Yak-Hair Veil & the Blacked Wheel", d_bf11_shadow),
    "bf11_shadow_pilgrim": ("bf11_tengai", "Black Ninth Pilgrim's Rush Tengai Basket", d_bf11_pilgrim),
    "bf11_ronin_warden": ("bf11_ichimonji", "Ronin Warden's Lacquered Ichimonji-Gasa & Seal Cords", d_bf11_warden),
    "bf11_sworn": ("bf11_kabuto", "Sworn of the Ninth's Black Kabuto, Crimson-Laced Shikoro, Wheel & Yak Plume", d_bf11_sworn),
    "bf12_raider": ("bf12_war_roll", "Dust-Devil's Headcloth, Rolled Sadu War-Band & Eagle Feather", d_bf12_raider),
    "bf12_scout": ("bf12_fox_hood", "Dust-Devil Scout's Fox-Pelt Hood & Indigo Litham", d_bf12_scout),
    "bf12_war_party_leader": ("bf12_bison_cap", "War-Party Leader's Bison-Horn Cap & Crow Trailer", d_bf12_warleader),
    "bf14_breaker": ("bf14_frill_cap", "Ifrilen Breaker's Crimson Lacquer Cap, Frill & Tin Mirror", d_bf14_breaker),
    "bf14_rider": ("bf14_tagelmust", "Ifrilen Rider's Wound Indigo Tagelmust, Veil & Tin Mirror", d_bf14_rider),
    "bf14_lieutenant": ("bf14_tagelmust_frill", "Ifrilen Lieutenant's Tagelmust & Crimson War-Frill", d_bf14_lieutenant),
    "boss_ostler_bf14": ("bf14_ostler_day", "the Ostler's Undyed Turban, Wound Low, the Indigo Tail Hanging (as Mungo Knows Him)", d_ostler_day),
    "boss_ostler_night_bf14": ("bf14_ostler_night", "the Ostler's Night Tagelmust, Mirror Veil & the Great Red Frill", d_ostler_night),
    "bf16_failed_candidate": ("bf16_putou", "Failed Candidate's Black Gauze Putou & Long Wings", d_bf16_candidate),
    "bf16_struck_preceptor": ("bf16_struck_putou", "Struck Preceptor's Putou, One Wing Snapped, the Wax Strike", d_bf16_preceptor),
    "bf16_court_officer": ("bf16_plume_helm", "Court Officer's Verdigris Helm, Lamellar Neck & Wax-Red Tassel", d_bf16_officer),
    "bf17_halved_spear": ("bf17_half_crest", "Halved Spear's Slate Felt Cap & the Half Crest", d_bf17_halved_spear),
    "bf17_powder_cook": ("bf17_powder_hood", "Powder Cook's Quilted Hood, Nitre Rag & Match-Case", d_bf17_powder),
    "pf02_rover": ("pf02_red_tails", "Red Tail Rover's Tapa Wrap, Moon Disc & Frigate Feathers", d_pf02_rover),
    "pf02_pilot": ("pf02_peak_hat", "Tei Lete Pilot's Peaked Pandanus Hat & Red Streamer", d_pf02_pilot),
    "pf02_lieutenant": ("pf02_tail_helm", "Tei Lete Lieutenant's Red Rattan Helm & Tail Crest", d_pf02_lieutenant),
    "pf07_oarsman": ("pf07_stocking_cap", "Lake Reaver's Lye-White Stocking Cap & Bronze Ring", d_pf07_oarsman),
    "pf07_steersman": ("pf07_storm_hat", "Steersman's Oilskin Storm Hat & Rope Ties", d_pf07_steersman),
    "pf07_oar_thane": ("pf07_eyering_helm", "Oar-Thane's Bronze Eye-Ringed Helm, Mail & White Fir", d_pf07_thane),
    "pf08_fisher": ("pf08_watch_cap", "Bargewrecker's Rolled Watch Cap & Lures", d_pf08_fisher),
    "pf08_hookman": ("pf08_souwester", "Hookman's Long-Backed Sou'wester", d_pf08_hookman),
    "pf08_hookman_night": ("pf08_night_hood", "Wrecker's Night Hood, Tar Mask & Net Veil", d_pf08_night),
    "pf08_speaker_night": ("pf08_night_hood", "Wrecker's Night Hood, Tar Mask & Net Veil", d_pf08_night),
    "pf08_wrecker": ("pf08_night_hood", "Wrecker's Night Hood, Tar Mask & Net Veil", d_pf08_night),
    "pf08_speaker": ("pf08_liberty_cap", "Lake-Speaker's Red Liberty Cap & Cockade", d_pf08_speaker),
}


def _peoples() -> Dict[str, Any]:
    return json.loads((GCD / "godot_native_peoples.json").read_text(encoding="utf-8"))


def _bandits() -> Dict[str, Any]:
    return next(p for p in _peoples()["peoples"] if p["id"] == "bandits")


def jobs() -> List[Tuple[str, str]]:
    """(piece key, sex) to build: one per key and sex any of its tiers is worn in."""
    Bn = _bandits()
    out = []
    for tid, (key, _l, _fn) in DESIGNS.items():
        for sex in ("male", "female"):
            if tid in Bn["outfits"][sex] and (key, sex[0]) not in out:
                out.append((key, sex[0]))
    return out


def _design_for(key: str) -> Tuple[str, Callable]:
    for tid, (k, label, fn) in DESIGNS.items():
        if k == key:
            return label, fn
    raise KeyError(key)


def build_parts(key: str, s: str) -> Tuple[List[Any], bool, str]:
    label, fn = _design_for(key)
    px = f"bdt_{s}_hg_{key}"
    S = hg.Skull()
    parts, cf = fn(S, px)
    return parts, cf, label


def _worker(job: Tuple[str, str]) -> Dict[str, Any]:
    key, s = job
    with ob.scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        parts, cf, label = build_parts(key, s)
        role = "important_npc" if key in ("bf14_ostler_day", "bf14_ostler_night", "bf05_drytongue_kulah") else "outlaw"
        ent = PIECE(f"bdt_{s}_hg_{key}", label, "head", parts, covers_hair=True, covers_face=cf, role=role)
    return ent


RESTORED = {"bf13_drover": "bf13_reed_band"}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--workers", type=int, default=6)
    ap.add_argument("--only", nargs="*", default=None, help="piece keys to build as a trial (writes no manifest)")
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    js = jobs()
    res: Dict[Tuple[str, str], Dict[str, Any]] = {}
    ap_only = [j for j in js if not opt.only or j[0] in opt.only]
    fails = []
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        futs = {ex.submit(_worker, j): j for j in ap_only}
        for fu, j in futs.items():
            try:
                res[j] = fu.result()
            except Exception as e:  # every failure in one pass, then stop
                fails.append(f"{j}: {str(e).splitlines()[0][:300]}")
    if fails:
        print("[w3f] FAILED:\n  " + "\n  ".join(fails))
        return 1
    if opt.only:
        print(f"[w3f] --only: {len(res)} pieces built, no manifest written")
        return 0
    Bn = _bandits()
    shares = {str(tw[0]): tw[1] for tw in Bn.get("tiers", [])}
    items = {"m": [], "f": []}
    for (key, s), ent in sorted(res.items()):
        gp = GCD / ent["glb"]
        assert gp.exists() and gp.with_suffix(".gshapes.bin").exists(), gp
        items[s].append(ent)
    patches = []
    for tid, (key, _label, _fn) in DESIGNS.items():
        # the tier's share and label as merged now (a patch with the shares it already has moves no other tier's)
        pt = {"people_id": "bandits", "tier_id": tid, "share": shares.get(tid, 0.0), "label": (Bn.get("tier_labels") or {}).get(tid, tid)}
        for sex in ("male", "female"):
            if tid in Bn["outfits"][sex]:
                o = dict(Bn["outfits"][sex][tid])
                old = o.get("head")
                o["head"] = f"bdt_{sex[0]}_hg_{key}"
                pt[sex] = o
                print(f"[audit] {tid} ({sex[0]}): head {old} -> {o['head']}")
        patches.append(pt)
    # tiers an earlier W3f run re-hatted and this one hands back to their W2 heads
    for tid, key in RESTORED.items():
        pt = {"people_id": "bandits", "tier_id": tid, "share": shares.get(tid, 0.0), "label": (Bn.get("tier_labels") or {}).get(tid, tid)}
        for sex in ("male", "female"):
            if tid in Bn["outfits"][sex]:
                o = dict(Bn["outfits"][sex][tid])
                old = o.get("head")
                o["head"] = f"bdt_{sex[0]}_{key}"
                pt[sex] = o
                print(f"[audit] {tid} ({sex[0]}): head {old} -> {o['head']} (restored)")
        patches.append(pt)
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem="z_outlaw_w3f_headgear", tier_patches=patches)
    print(f"[w3f] {len(res)} pieces, {len(patches)} tiers in {time.perf_counter() - t0:.0f}s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
