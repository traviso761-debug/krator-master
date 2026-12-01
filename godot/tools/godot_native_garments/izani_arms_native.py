"""Godot-Native Izani Imperial Legion & Talia March Arms-Matched Wardrobe Suite (`izani_arms_native.py`).

Preserves 100% of existing 36 `izani` tiers in `peoples.json`, moves `0.0`-share `pc_legatus` strictly LAST,
and authors 7 bespoke M+F Imperial purple/crimson/brass *lorica* & Talia damascene-niello tiers (`42M + 42F = 84`
v2 1K PBR + `UV2` beveled pieces, prefix `izn_`) equipping ALL 9 remaining `msh_izani_*` & `msh_iziz_talia_*`
weapons & shields symmetrically on M+F:
  - `msh_izani_legion_pilum` + `msh_izani_legion_oval_shield`
  - `msh_izani_pilum` + `msh_izani_legion_clipeus`
  - `msh_izani_plumbata` (+ `msh_izani_legion_parma`)
  - `msh_izani_legion_pugio` (+ `msh_izani_legion_scutum`)
  - `msh_izani_pugio` + `msh_izani_legion_clipeus`
  - `msh_iziz_talia_pilum` (+ `msh_iziz_talia_scutum`)
  - `msh_iziz_talia_baton` (+ `msh_iziz_talia_buckler`)

Writes `godot/tools/godot_native_garments/out/izani_arms_fits_manifest.json`
(DOES NOT overwrite `out/iziz_manifest.json` or `out/iziz_subjects_manifest.json`!).
"""
from __future__ import annotations

import gc
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402

CULTURE_ID = "izani"

IZN_HEX = {
    "izn_crimson":      "#9b2617",
    "izn_scarlet_sun":  "#c14a15",
    "izn_tyrian":       "#4f1a48",
    "izn_imperial_vlt": "#351438",
    "izn_brass":        "#d1941f",
    "izn_gilt_gold":    "#cea749",
    "izn_clipeus_brz":  "#a26e26",
    "izn_lorica_steel": "#8d8b88",
    "izn_dark_iron":    "#3b3836",
    "izn_leather_umb":  "#53391d",
    "izn_talia_niello": "#2a282c",
    "izn_talia_burg":   "#521e12",
    "izn_talia_silver": "#b6b4b0",
    "izn_talia_gilt":   "#d3a863",
    "izn_linen_cream":  "#e6dcc8",
}

IZN_PATTERNS = {
    "izn_clavus":      "iziz/clavus-sun-orb",
    "izn_sun_banner":  "iziz/sun-banner",
    "izn_fresco":      "iziz/fresco-legions",
    "izn_watch_lam":   "iziz/lamellar-ancient-watch",
    "izn_mosaic":      "iziz/mosaic",
    "izn_niello":      "talia/damascene-niello",
    "izn_loros":       "talia/loros-sun-giant",
    "izn_meander":     "talia/meander",
    "izn_rose_star":   "talia/rose-star",
}

REQUIRED_PROPS = [
    "msh_izani_legion_clipeus",
    "msh_izani_legion_oval_shield",
    "msh_izani_legion_pilum",
    "msh_izani_legion_pugio",
    "msh_izani_pilum",
    "msh_izani_plumbata",
    "msh_izani_pugio",
    "msh_iziz_talia_baton",
    "msh_iziz_talia_pilum",
]


def _compile_izn(gid: str, label: str, slot: str, parts: List[Any], covers_hair: bool = True, covers_face: bool = False, legged: bool = False) -> Dict[str, Any]:
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )
    gc.collect()
    return ent


def _build_izani_arms_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_brass = P("izn_brass", 0.05, bands=[B("bottom", 0.0, 0.25, "izn_clavus", "izn_crimson", "izn_brass", 0.14)], fabric="metal.brass")
    p_gilt = P("izn_gilt_gold", 0.05, bands=[B("bottom", 0.0, 0.24, "izn_sun_banner", "izn_tyrian", "izn_gilt_gold", 0.14)], fabric="metal.gold")
    p_steel = P("izn_lorica_steel", 0.05, bands=[B("bottom", 0.0, 0.22, "izn_clavus", "izn_brass", "izn_lorica_steel", 0.14)], fabric="armor.lorica.lames")
    p_bronze = P("izn_clipeus_brz", 0.06, bands=[B("bottom", 0.0, 0.24, "izn_mosaic", "izn_gilt_gold", "izn_clipeus_brz", 0.14)], fabric="metal.bronze")
    p_crimson = P("izn_crimson", 0.08, bands=[B("bottom", 0.0, 0.24, "izn_clavus", "izn_gilt_gold", "izn_crimson", 0.14)], panels=[PN(0.08, 0.92, "izn_sun_banner", "izn_gilt_gold", "izn_crimson", 0.22)], fabric="cloth.wool.fulled")
    p_tyrian = P("izn_tyrian", 0.07, bands=[B("bottom", 0.0, 0.24, "izn_clavus", "izn_gilt_gold", "izn_tyrian", 0.14)], panels=[PN(0.08, 0.92, "izn_fresco", "izn_gilt_gold", "izn_tyrian", 0.22)], fabric="cloth.silk.golden_cable")
    p_leather = P("izn_leather_umb", 0.08, bands=[B("bottom", 0.0, 0.24, "izn_mosaic", "izn_brass", "izn_leather_umb", 0.14)], fabric="leather.pteruges.studded")

    p_niello_plate = P("izn_talia_niello", 0.05, bands=[B("bottom", 0.0, 0.26, "izn_niello", "izn_talia_gilt", "izn_talia_niello", 0.14)], panels=[PN(0.08, 0.92, "izn_niello", "izn_talia_silver", "izn_talia_niello", 0.18)], fabric="metal.steel.hammered")
    p_talia_gilt = P("izn_talia_gilt", 0.05, bands=[B("bottom", 0.0, 0.26, "izn_meander", "izn_talia_niello", "izn_talia_gilt", 0.14)], fabric="metal.gold")
    p_talia_burg = P("izn_talia_burg", 0.08, bands=[B("bottom", 0.0, 0.25, "izn_meander", "izn_talia_gilt", "izn_talia_burg", 0.14)], panels=[PN(0.08, 0.92, "izn_rose_star", "izn_talia_gilt", "izn_talia_burg", 0.22)], fabric="cloth.brocade.damask")
    p_talia_loros = P("izn_talia_burg", 0.07, bands=[B("bottom", 0.0, 0.26, "izn_meander", "izn_talia_gilt", "izn_talia_burg", 0.14)], panels=[PN(0.06, 0.94, "izn_loros", "izn_talia_gilt", "izn_talia_burg", 0.20)], fabric="cloth.silk.golden_cable")

    # --- 1. `izn_legion_pilum_oval_hastatus` (`msh_izani_legion_pilum` + `msh_izani_legion_oval_shield`) ---
    items.append(_compile_izn(f"izn_{s}_hastatus_galea", "Imperial Brass-Browed Hastatus Galea", "head",
                              pf.forged_galea(f"izn_{s}_hastatus_galea", p_steel, p_brass, crest_paint=p_crimson, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui1, fn1 = pf.forged_cuirass(f"izn_{s}_hastatus_lorica", p_steel, trim_paint=p_brass, style="segmentata")
    slv1 = lib.tapered_sleeves(f"izn_{s}_hastatus_lorica", p_crimson, end="elbow", ease=0.014, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(cui1, slv1)
    pau1 = pf.forged_pauldrons(f"izn_{s}_hastatus_pauldrons", p_steel, trim_paint=p_brass, lames=4)
    blt1 = lib.proud_waist_belt(f"izn_{s}_hastatus_cingulum", core.WAIST - 0.020, core.WAIST + 0.024, p_brass, [cui1])
    t1 = _compile_izn(f"izn_{s}_hastatus_lorica", "Imperial Crimson & Brass Lorica Segmentata", "torso", [cui1] + slv1 + fn1(cui1) + pau1 + [blt1])
    items.append(t1)
    items.append(_compile_izn(f"izn_{s}_hastatus_manica", "Brass-Edged Steel Hastatus Vambraces", "gloves",
                              pf.forged_vambraces(f"izn_{s}_hastatus_manica", p_steel, trim_paint=p_brass, laminated_manica=True)))
    items.append(_compile_izn(f"izn_{s}_hastatus_pteruges", "Crimson & Studded Leather Hastatus Pteruges", "legs",
                              pf.forged_pteruges_skirt(f"izn_{s}_hastatus_pteruges", p_leather, p_crimson, metal_trim_paint=p_brass), legged=False))
    items.append(_compile_izn(f"izn_{s}_hastatus_caligae", "Brass Ocreae & Hobnailed Legionary Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"izn_{s}_hastatus_caligae", p_brass, trim_paint=p_steel, boot_leather_paint=p_leather, sabatons=False)))
    items.append(_compile_izn(f"izn_{s}_hastatus_sarcina", "Legionary Marching Sarcina & Spare Pilum Rack", "back",
                              lib.build_quiver_or_case_back(f"izn_{s}_hastatus_sarcina", t1, p_leather, p_crimson, p_brass, fletch_paint=p_steel, n_projectiles=2)))

    # --- 2. `izn_pilum_clipeus_princeps` (`msh_izani_pilum` + `msh_izani_legion_clipeus`) ---
    p_squam = P("izn_clipeus_brz", 0.06, bands=[B("bottom", 0.0, 0.24, "izn_clavus", "izn_tyrian", "izn_clipeus_brz", 0.14)], panels=[PN(0.08, 0.92, "izn_watch_lam", "izn_gilt_gold", "izn_clipeus_brz", 0.20)], fabric="armor.scale.squamata")
    items.append(_compile_izn(f"izn_{s}_princeps_galea", "Attic-Imperial Bronze & Purple Princeps Galea", "head",
                              pf.forged_galea(f"izn_{s}_princeps_galea", p_bronze, p_gilt, crest_paint=p_tyrian, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui2, fn2 = pf.forged_cuirass(f"izn_{s}_princeps_squamata", p_squam, trim_paint=p_gilt, style="musculata")
    slv2 = lib.tapered_sleeves(f"izn_{s}_princeps_squamata", p_tyrian, end="elbow", ease=0.014, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(cui2, slv2)
    gor2 = pf.forged_gorget(f"izn_{s}_princeps_gorget", p_gilt, p_bronze, [cui2])
    blt2 = lib.proud_waist_belt(f"izn_{s}_princeps_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_gilt, [cui2])
    t2 = _compile_izn(f"izn_{s}_princeps_squamata", "Tyrian-Purple & Bronze Scale Princeps Cuirass", "torso", [cui2] + slv2 + fn2(cui2) + [gor2, blt2])
    items.append(t2)
    items.append(_compile_izn(f"izn_{s}_princeps_vambraces", "Embossed Bronze Clipeus-Bearer Vambraces", "gloves",
                              pf.forged_vambraces(f"izn_{s}_princeps_vambraces", p_bronze, trim_paint=p_gilt)))
    items.append(_compile_izn(f"izn_{s}_princeps_pteruges", "Tyrian-Purple & Bronze Tasset Pteruges", "legs",
                              pf.forged_pteruges_skirt(f"izn_{s}_princeps_pteruges", p_tyrian, p_crimson, metal_trim_paint=p_gilt, with_tassets=True, tasset_paint=p_bronze), legged=False))
    items.append(_compile_izn(f"izn_{s}_princeps_greaves", "Bronze Shin Ocreae & Tyrian Buskins", "feet",
                              pf.forged_greaves_and_sabatons(f"izn_{s}_princeps_greaves", p_bronze, trim_paint=p_gilt, boot_leather_paint=p_leather, sabatons=False)))
    items.append(_compile_izn(f"izn_{s}_princeps_sagum", "Tyrian-Purple & Gold-Clavus Princeps Sagum", "back",
                              lib.dorsal_cloth_cape(f"izn_{s}_princeps_sagum", t2, p_tyrian)))

    # --- 3. `izn_plumbata_martiobarbulus` (`msh_izani_plumbata` + `msh_izani_legion_parma`) ---
    p_hamata = P("izn_dark_iron", 0.06, bands=[B("bottom", 0.0, 0.24, "izn_clavus", "izn_scarlet_sun", "izn_dark_iron", 0.14)], panels=[PN(0.08, 0.92, "izn_watch_lam", "izn_lorica_steel", "izn_dark_iron", 0.20)], fabric="armor.mail.hamata")
    items.append(_compile_izn(f"izn_{s}_plumbata_helm", "Ridged Intercisa Plumbata Dart-Skirmisher Helm", "head",
                              pf.forged_galea(f"izn_{s}_plumbata_helm", p_hamata, p_brass, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=False)))
    tr3 = torso_tube(f"izn_{s}_plumbata_hamata_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.024, p_hamata, n=48, rows=16)
    col3 = stand_collar(f"izn_{s}_plumbata_hamata", p_crimson, high=0.017)
    slv3 = lib.tapered_sleeves(f"izn_{s}_plumbata_hamata", p_crimson, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr3, slv3)
    sash3 = lib.proud_sash_baldric(f"izn_{s}_plumbata_baldric", p_leather, [tr3])
    blt3 = lib.proud_waist_belt(f"izn_{s}_plumbata_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_brass, [tr3, sash3])
    t3 = _compile_izn(f"izn_{s}_plumbata_hamata", "Lorica Hamata & Dart-Baldric Skirmisher Corselet", "torso", [tr3, col3] + slv3 + [sash3, blt3])
    items.append(t3)
    items.append(_compile_izn(f"izn_{s}_plumbata_bracers", "Brass-Studded Leather Dart-Thrower Bracers", "gloves",
                              pf.forged_vambraces(f"izn_{s}_plumbata_bracers", p_brass, trim_paint=p_steel, couter=False)))
    tr_l3, bt_f3 = lib.tucked_trousers_and_boots(f"izn_{s}_plumbata_braccae", f"izn_{s}_plumbata_boots", p_crimson, p_leather, p_leather, paint_cuff=p_brass)
    items.append(_compile_izn(f"izn_{s}_plumbata_braccae", "Crimson Wool Military Braccae", "legs", tr_l3, legged=True))
    items.append(_compile_izn(f"izn_{s}_plumbata_boots", "Strapped Marching Campagi Boots", "feet", bt_f3))
    items.append(_compile_izn(f"izn_{s}_plumbata_quiver", "Five-Dart Lead-Weighted Plumbata Quiver Case", "back",
                              lib.build_quiver_or_case_back(f"izn_{s}_plumbata_quiver", t3, p_leather, p_brass, p_crimson, fletch_paint=P("izn_linen_cream", 0.07, fabric="plumage.feathers.raptor"), n_projectiles=5)))

    # --- 4. `izn_legion_pugio_optio` (`msh_izani_legion_pugio` + `msh_izani_legion_scutum`) ---
    items.append(_compile_izn(f"izn_{s}_optio_galea", "Transverse-Crested Gilt-Brass Optio Galea", "head",
                              pf.forged_galea(f"izn_{s}_optio_galea", p_brass, p_gilt, crest_paint=p_crimson, transverse=True, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui4, fn4 = pf.forged_cuirass(f"izn_{s}_optio_cuirass", p_brass, trim_paint=p_gilt, style="musculata", plackart=True)
    slv4 = lib.tapered_sleeves(f"izn_{s}_optio_cuirass", p_tyrian, end="elbow", ease=0.014, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(cui4, slv4)
    pau4 = pf.forged_pauldrons(f"izn_{s}_optio_pauldrons", p_brass, trim_paint=p_gilt, lames=3)
    blt4 = lib.proud_waist_belt(f"izn_{s}_optio_cingulum", core.WAIST - 0.020, core.WAIST + 0.024, p_gilt, [cui4])
    t4 = _compile_izn(f"izn_{s}_optio_cuirass", "Gilded-Brass Musculata & Phalerae Optio Cuirass", "torso", [cui4] + slv4 + fn4(cui4) + pau4 + [blt4])
    items.append(t4)
    items.append(_compile_izn(f"izn_{s}_optio_gauntlets", "Gilded-Brass Legion Pugio Officer Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"izn_{s}_optio_gauntlets", p_brass, p_gilt)))
    items.append(_compile_izn(f"izn_{s}_optio_pteruges", "Double-Row Crimson & Gold Optio Pteruges", "legs",
                              pf.forged_pteruges_skirt(f"izn_{s}_optio_pteruges", p_crimson, p_tyrian, metal_trim_paint=p_gilt, with_tassets=True, tasset_paint=p_brass), legged=False))
    items.append(_compile_izn(f"izn_{s}_optio_greaves", "Embossed Gilt-Brass Optio Ocreae Greaves", "feet",
                              pf.forged_greaves_and_sabatons(f"izn_{s}_optio_greaves", p_brass, trim_paint=p_gilt, boot_leather_paint=p_leather)))
    items.append(_compile_izn(f"izn_{s}_optio_cape", "Crimson Sun-Banner Optio Paludamentum", "back",
                              lib.dorsal_cloth_cape(f"izn_{s}_optio_cape", t4, p_crimson)))

    # --- 5. `izn_pugio_explorator` (`msh_izani_pugio` + `msh_izani_legion_clipeus`) ---
    p_dark_iron = P("izn_dark_iron", 0.06, bands=[B("bottom", 0.0, 0.24, "izn_mosaic", "izn_clipeus_brz", "izn_dark_iron", 0.14)], fabric="metal.iron")
    p_expl_vlt = P("izn_imperial_vlt", 0.08, bands=[B("bottom", 0.0, 0.24, "izn_mosaic", "izn_clipeus_brz", "izn_imperial_vlt", 0.14)], panels=[PN(0.08, 0.92, "izn_mosaic", "izn_gilt_gold", "izn_imperial_vlt", 0.22)], fabric="cloth.wool.fulled")
    items.append(_compile_izn(f"izn_{s}_explorator_helm", "Darkened-Bronze Recon Explorator Barbute", "head",
                              pf.forged_galea(f"izn_{s}_explorator_helm", p_dark_iron, p_bronze, visor_style="barbute_t", visor_paint=p_bronze, cheek_guards=False, neck_guard=True), covers_face=True))
    cui5, fn5 = pf.forged_cuirass(f"izn_{s}_explorator_lorica", p_dark_iron, trim_paint=p_bronze, style="musculata")
    slv5 = lib.tapered_sleeves(f"izn_{s}_explorator_lorica", p_expl_vlt, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui5, slv5)
    shw5 = lib.proud_collar_shawl(f"izn_{s}_explorator_hood_collar", 0.116, p_expl_vlt, [cui5])
    blt5 = lib.proud_waist_belt(f"izn_{s}_explorator_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_bronze, [cui5])
    t5 = _compile_izn(f"izn_{s}_explorator_lorica", "Bronzed-Iron & Violet Explorator Recon Cuirass", "torso", [cui5] + slv5 + fn5(cui5) + [shw5, blt5])
    items.append(t5)
    items.append(_compile_izn(f"izn_{s}_explorator_vambraces", "Darkened-Bronze Pugio Explorator Vambraces", "gloves",
                              pf.forged_vambraces(f"izn_{s}_explorator_vambraces", p_dark_iron, trim_paint=p_bronze)))
    tr_l5, bt_f5 = lib.tucked_trousers_and_boots(f"izn_{s}_explorator_braccae", f"izn_{s}_explorator_boots", p_expl_vlt, p_dark_iron, p_leather, paint_cuff=p_bronze)
    items.append(_compile_izn(f"izn_{s}_explorator_braccae", "Imperial Violet Explorator Recon Braccae", "legs", tr_l5, legged=True))
    items.append(_compile_izn(f"izn_{s}_explorator_boots", "Muffled Leather & Bronze Explorator Boots", "feet", bt_f5))
    items.append(_compile_izn(f"izn_{s}_explorator_case", "Imperial Dispatch Cipher-Tube & Cloak Pack", "back",
                              lib.build_quiver_or_case_back(f"izn_{s}_explorator_case", t5, p_expl_vlt, p_bronze, p_gilt, fletch_paint=None, n_projectiles=0)))

    # --- 6. `izn_talia_pilum_lanciar` (`msh_iziz_talia_pilum` + `msh_iziz_talia_scutum`) ---
    items.append(_compile_izn(f"izn_{s}_talia_pilum_helm", "Talia Damascene-Niello Highland Lanciar Helm", "head",
                              pf.forged_galea(f"izn_{s}_talia_pilum_helm", p_niello_plate, p_talia_gilt, crest_paint=p_talia_burg, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui6, fn6 = pf.forged_cuirass(f"izn_{s}_talia_pilum_cuirass", p_niello_plate, trim_paint=p_talia_gilt, style="segmentata", plackart=True)
    slv6 = lib.tapered_sleeves(f"izn_{s}_talia_pilum_cuirass", p_talia_burg, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui6, slv6)
    pau6 = pf.forged_pauldrons(f"izn_{s}_talia_pilum_pauldrons", p_niello_plate, trim_paint=p_talia_gilt, lames=3)
    blt6 = lib.proud_waist_belt(f"izn_{s}_talia_pilum_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_talia_gilt, [cui6])
    t6 = _compile_izn(f"izn_{s}_talia_pilum_cuirass", "Talia Silver-Niello & Burgundy Lanciar Cuirass", "torso", [cui6] + slv6 + fn6(cui6) + pau6 + [blt6])
    items.append(t6)
    items.append(_compile_izn(f"izn_{s}_talia_pilum_vambraces", "Damascene-Niello Highland Lanciar Vambraces", "gloves",
                              pf.forged_vambraces(f"izn_{s}_talia_pilum_vambraces", p_niello_plate, trim_paint=p_talia_gilt)))
    items.append(_compile_izn(f"izn_{s}_talia_pilum_kilt", "Talia Meander-Brocade & Niello Tasset Kilt", "legs",
                              pf.forged_pteruges_skirt(f"izn_{s}_talia_pilum_kilt", p_talia_burg, p_leather, metal_trim_paint=p_talia_gilt, with_tassets=True, tasset_paint=p_niello_plate), legged=False))
    items.append(_compile_izn(f"izn_{s}_talia_pilum_greaves", "Niello-Inlaid Steel Highland Greave-Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"izn_{s}_talia_pilum_greaves", p_niello_plate, trim_paint=p_talia_gilt, boot_leather_paint=p_talia_burg)))
    items.append(_compile_izn(f"izn_{s}_talia_pilum_sagum", "Talia Rose-Star Burgundy Highland Sagum", "back",
                              lib.dorsal_cloth_cape(f"izn_{s}_talia_pilum_sagum", t6, p_talia_burg)))

    # --- 7. `izn_talia_baton_prefect` (`msh_iziz_talia_baton` + `msh_iziz_talia_buckler`) ---
    items.append(_compile_izn(f"izn_{s}_talia_baton_helm", "Crowned Talia Gilt-Niello Pass-Prefect Casque", "head",
                              pf.forged_galea(f"izn_{s}_talia_baton_helm", p_talia_gilt, p_niello_plate, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True)))
    cui7, fn7 = pf.forged_cuirass(f"izn_{s}_talia_baton_panoply", p_niello_plate, trim_paint=p_talia_gilt, style="musculata", plackart=True)
    slv7 = lib.tapered_sleeves(f"izn_{s}_talia_baton_panoply", p_talia_loros, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui7, slv7)
    gor7 = pf.forged_gorget(f"izn_{s}_talia_baton_gorget", p_talia_gilt, p_niello_plate, [cui7])
    sash7 = lib.proud_sash_baldric(f"izn_{s}_talia_baton_loros", p_talia_loros, [cui7])
    blt7 = lib.proud_waist_belt(f"izn_{s}_talia_baton_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_talia_gilt, [cui7, sash7])
    t7 = _compile_izn(f"izn_{s}_talia_baton_panoply", "Talia Sun-Giant Loros & Gilt-Niello Prefect Panoply", "torso", [cui7] + slv7 + fn7(cui7) + [gor7, sash7, blt7])
    items.append(t7)
    items.append(_compile_izn(f"izn_{s}_talia_baton_gauntlets", "Gilt-Damascene Talia Baton-Officer Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"izn_{s}_talia_baton_gauntlets", p_talia_gilt, p_niello_plate)))
    tr_l7, bt_f7 = lib.tucked_trousers_and_boots(f"izn_{s}_talia_baton_breeches", f"izn_{s}_talia_baton_boots", p_talia_loros, p_talia_gilt, p_niello_plate, paint_cuff=p_talia_gilt)
    items.append(_compile_izn(f"izn_{s}_talia_baton_breeches", "Sun-Giant Brocade Talia Officer Breeches", "legs", tr_l7, legged=True))
    items.append(_compile_izn(f"izn_{s}_talia_baton_boots", "Gilt-Cuffed Niello Pass-Prefect Riding Boots", "feet", bt_f7))
    items.append(_compile_izn(f"izn_{s}_talia_baton_mantle", "Talia Sun-Giant Gold-Brocade Prefect Mantle", "back",
                              lib.dorsal_cloth_cape(f"izn_{s}_talia_baton_mantle", t7, p_talia_loros)))

    return items


NEW_TIERS = [
    ("izn_legion_pilum_oval_hastatus", 0.018),
    ("izn_pilum_clipeus_princeps", 0.016),
    ("izn_plumbata_martiobarbulus", 0.015),
    ("izn_legion_pugio_optio", 0.013),
    ("izn_pugio_explorator", 0.012),
    ("izn_talia_pilum_lanciar", 0.014),
    ("izn_talia_baton_prefect", 0.012),
]

NEW_LABELS = {
    "izn_legion_pilum_oval_hastatus": "Imperial Legion Pilum & Oval-Shield Hastatus",
    "izn_pilum_clipeus_princeps": "Imperial Heavy Pilum & Bronze Clipeus Princeps",
    "izn_plumbata_martiobarbulus": "Imperial Plumbata Dart-Skirmisher (Martiobarbulus)",
    "izn_legion_pugio_optio": "Gilded-Brass Legion Pugio & Scutum Optio",
    "izn_pugio_explorator": "Imperial Recon Pugio & Clipeus Explorator",
    "izn_talia_pilum_lanciar": "Talia Highland March Niello Pilum Lanciar",
    "izn_talia_baton_prefect": "Talia Pass Damascene-Baton Provost-Prefect",
}


def _new_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "izn_legion_pilum_oval_hastatus": {
            "head": f"izn_{s}_hastatus_galea",
            "torso": f"izn_{s}_hastatus_lorica",
            "gloves": f"izn_{s}_hastatus_manica",
            "legs": f"izn_{s}_hastatus_pteruges",
            "feet": f"izn_{s}_hastatus_caligae",
            "back": f"izn_{s}_hastatus_sarcina",
            "hold": {"R": "msh_izani_legion_pilum", "L": "msh_izani_legion_oval_shield"},
        },
        "izn_pilum_clipeus_princeps": {
            "head": f"izn_{s}_princeps_galea",
            "torso": f"izn_{s}_princeps_squamata",
            "gloves": f"izn_{s}_princeps_vambraces",
            "legs": f"izn_{s}_princeps_pteruges",
            "feet": f"izn_{s}_princeps_greaves",
            "back": f"izn_{s}_princeps_sagum",
            "hold": {"R": "msh_izani_pilum", "L": "msh_izani_legion_clipeus"},
        },
        "izn_plumbata_martiobarbulus": {
            "head": f"izn_{s}_plumbata_helm",
            "torso": f"izn_{s}_plumbata_hamata",
            "gloves": f"izn_{s}_plumbata_bracers",
            "legs": f"izn_{s}_plumbata_braccae",
            "feet": f"izn_{s}_plumbata_boots",
            "back": f"izn_{s}_plumbata_quiver",
            "hold": {"R": "msh_izani_plumbata", "L": "msh_izani_legion_parma"},
        },
        "izn_legion_pugio_optio": {
            "head": f"izn_{s}_optio_galea",
            "torso": f"izn_{s}_optio_cuirass",
            "gloves": f"izn_{s}_optio_gauntlets",
            "legs": f"izn_{s}_optio_pteruges",
            "feet": f"izn_{s}_optio_greaves",
            "back": f"izn_{s}_optio_cape",
            "hold": {"R": "msh_izani_legion_pugio", "L": "msh_izani_legion_scutum"},
        },
        "izn_pugio_explorator": {
            "head": f"izn_{s}_explorator_helm",
            "torso": f"izn_{s}_explorator_lorica",
            "gloves": f"izn_{s}_explorator_vambraces",
            "legs": f"izn_{s}_explorator_braccae",
            "feet": f"izn_{s}_explorator_boots",
            "back": f"izn_{s}_explorator_case",
            "hold": {"R": "msh_izani_pugio", "L": "msh_izani_legion_clipeus"},
        },
        "izn_talia_pilum_lanciar": {
            "head": f"izn_{s}_talia_pilum_helm",
            "torso": f"izn_{s}_talia_pilum_cuirass",
            "gloves": f"izn_{s}_talia_pilum_vambraces",
            "legs": f"izn_{s}_talia_pilum_kilt",
            "feet": f"izn_{s}_talia_pilum_greaves",
            "back": f"izn_{s}_talia_pilum_sagum",
            "hold": {"R": "msh_iziz_talia_pilum", "L": "msh_iziz_talia_scutum"},
        },
        "izn_talia_baton_prefect": {
            "head": f"izn_{s}_talia_baton_helm",
            "torso": f"izn_{s}_talia_baton_panoply",
            "gloves": f"izn_{s}_talia_baton_gauntlets",
            "legs": f"izn_{s}_talia_baton_breeches",
            "feet": f"izn_{s}_talia_baton_boots",
            "back": f"izn_{s}_talia_baton_mantle",
            "hold": {"R": "msh_iziz_talia_baton", "L": "msh_iziz_talia_buckler"},
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(IZN_HEX, IZN_PATTERNS):
        set_body("mpfb_male")
        male_items = _build_izani_arms_for_sex("m")
        set_body("mpfb_female")
        female_items = _build_izani_arms_for_sex("f")

    people_entry = lib.merge_people_with_new_tiers(
        culture_id=CULTURE_ID,
        new_tier_weights=NEW_TIERS,
        new_tier_labels=NEW_LABELS,
        new_male_outfits=_new_outfits("m"),
        new_female_outfits=_new_outfits("f"),
        new_share_total=0.10,
    )
    assert people_entry["tiers"][-1] == ["pc_legatus", 0.0], f"Expected pc_legatus (0.0) strictly LAST, got {people_entry['tiers'][-1]}"
    lib.verify_props_and_outfits(CULTURE_ID, people_entry, male_items, female_items, REQUIRED_PROPS)

    # CRITICAL: Write `out/izani_arms_fits_manifest.json`, NEVER overwrite `out/iziz_manifest.json`!
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="izani_arms_fits",
    )


if __name__ == "__main__":
    main()
