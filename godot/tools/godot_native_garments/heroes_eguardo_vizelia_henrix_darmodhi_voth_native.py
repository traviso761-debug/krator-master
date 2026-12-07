#!/usr/bin/env python3
"""Godot-Native New Heroes Batch B Quality Punch-Up Builder (`heroes_eguardo_vizelia_henrix_darmodhi_voth_native.py`).

Builds 5 complete, concept-art-faithful M+F 1K PBR Named Heroes / PCs / NPCs (`27M + 27F = 54` garments + `7` bespoke 1K PBR props):
  1. `izani.npc_eguardo_iziz` — `Eguardo · Iziz Veteran Quest-Giver (NPC)` (`important_npc`, M+F, male primary)
       - `egu_{s}_veteran_scarf_collar` (`covers_hair=True`: sculpted dark-espresso boxed beard + mustache + swept-back hair)
       - `egu_{s}_iziz_coat_lamellar` (cream-ivory wool chapan with wide shawl lapels, wide flared bell-sleeves with 3 black
         stripes + chevron frieze, warm taupe quilted undersleeves, dark rust-brown rectangular woven-chevron shoulder `sode`,
         terracotta neck scarf, taupe brigandine/lamellar vest, chevron waist sash, 2 crossed bronze-pommel daggers & lapel ties)
       - `egu_{s}_quilted_cuffs`, `egu_{s}_iziz_coat_skirts`, `egu_{s}_strapped_russet_boots`
       - Prop: `egu_iziz_veteran_greatsword` (`R`, ~1.22m fullered steel arming greatsword)
  2. `izani.npc_vizelia_iziz` — `Vizelia · Iziz Mirror-Cuirass Quest-Giver (NPC)` (`important_npc`, M+F, female primary)
       - `viz_{s}_jade_hoop_earrings` (`covers_hair=True`: sleek tightly pulled-back braided crown & rear bun + turquoise/jade ring earrings)
       - `viz_{s}_char_aina_mirror_panoply` (terracotta tunic, wide plum-slate laminated short oversleeves, large concentric
         circular pale-brass `char-aina` / `krug` mirror-disc cuirass `r ~ 0.106m` with hemispherical boss over scale/maille &
         ribbed leather shoulder harness, multi-corded rust-and-ochre waist sash)
       - `viz_{s}_studded_bracers_wraps`, `viz_{s}_brass_apron_terracotta_skirt` (4-lame pale-brass front apron, asymmetric
         terracotta batik-bordered wrap-skirt, bloused plum-grey trousers, & sculpted left-hip cross-strapped shamshir scabbard),
         `viz_{s}_cross_wrapped_boots`
       - Props: `viz_iziz_mirror_sabre` (`R`, default tier hold) & `viz_iziz_mirror_scabbard` (`L`, exported for Arsenal/presets)
  3. `talovolci.pc_henrix_talovolci` — `Henrix · Gaulish-Talovolci Longbowman (PC)` (`pc`, M+F, male primary)
       - `hnx_{s}_gaulish_fur_cap_mustache` (`covers_hair=True`: dark wool/fur Gaulish cap, golden Celtic penannular brooch,
         large barred hawk/eagle feather at 35 deg, silver-grey temple hair + thick upturned Gaulish handlebar mustache)
       - `hnx_{s}_gaulish_torc_tartan_tunic` (thick coiled slate-blue & sky-blue striped wool neck scarf, twisted golden Gaulish
         torc, slate-indigo wool tunic with wide flared triangle-patterned bell-sleeves over taupe-grey undersleeves, shearling/
         fleece-edged taupe leather jerkin/vest with twin golden Celtic ring-brooches, stitched leather waist pouches)
       - `hnx_{s}_archer_cuffs`, `hnx_{s}_gaulish_braccae_quiver` (asymmetric triangle-bordered indigo tunic-skirt over oatmeal-
         taupe plaid Gaulish `braccae`, saddle-tan stitched cylindrical hip quiver with ochre-fletched arrows + bearded hand-axe),
         `hnx_{s}_cuffed_leather_boots` (warm saddle-tan folded-cuff buckskin boots with cream wool sock tops)
       - Prop: `hnx_gaulish_carved_longbow` (`L`, curved yew stave with silver/ivory Celtic knotwork/spiral grip bands + live string)
  4. `jimjam.pc_darmodhi_jimjam` — `Darmodhi · Jimjam Twin-Spear Mercenary (PC)` (`pc`, M+F, male primary)
       - `drm_{s}_kettle_cap_muttonchops` (`covers_hair=True`: domed riveted steel kettle-sallet with forward peak & contoured
         riveted cheek/nape brim + thick walrus handlebar mustache merging into bushy brown mutton-chop sideburns)
       - `drm_{s}_crimson_laced_surcoat` (generous draped pale-blush woven shawl-scarf with chest tail, madder-crimson tunic +
         dark-leather-laced short-sleeved crimson shoulder-mantle over wide loose muted-lavender embroidered undersleeves,
         sky-blue woven front apron-towel, stitched leather hip pouch + ivory-hilted scabbard knife)
       - `drm_{s}_lilac_embroidered_cuffs`, `drm_{s}_lilac_wide_trousers` (embroidered crimson skirt + long knotted mustard-ochre
         sash over wide cropped lavender trousers), `drm_{s}_shinwraps_buttoned_turnshoes` (crisp white crisscrossed shin-puttees
         above upturned-toe dusty-rose studded Jimjam ankle boots), `drm_{s}_quiver_bow_pack` (tall tan leather `gorytos` bow-case
         holding recurve bow + bright orange-fletched arrows rising proudly behind left shoulder)
       - Props: `drm_darmodhi_twin_spear` (`R`, ~1.95m rosewood double-ended partisan spear) & `drm_darmodhi_clay_pipe` (`L`, pinch + upright)
  5. `voth_arcologies.npc_voth_assassin` — `Voth Assassin · Arcology Veil-Blade Stalker (NPC)` (`important_npc`, M+F)
       - `vth_{s}_teal_braid_tusk_veil` (`covers_hair=True, covers_face=True`: tightly braided deep-viridian crown scalp-lock,
         vertical nose-bridge teal braid, high multi-pleated deep-viridian cloth face-veil leaving ONLY piercing eyes exposed,
         silver hoop ear-cuffs)
       - `vth_{s}_striped_mantle_pectoral` (`open_torso=True`: 7 large sculpted 3D curved pale-bone/ivory beast tusks & horns
         banded in dark iron fanning around collar over ribbed silver crescent pectoral gorget, diagonal deep-viridian &
         chalk-white organic-striped assassin's mantle over left shoulder & flowing left kimono-sleeve, bare ashen right chest/arm)
       - `vth_{s}_silver_arm_bangles`, `vth_{s}_poison_gourd_tattered_skirt` (white fur waist-trim, knotted viridian sash,
         pleated grey leather hip-pouches, twin-bulb dark bronze poison gourd-flasks, ragged pale-ash loin-apron & viridian robes),
         `vth_{s}_assassin_ash_wraps`, `vth_{s}_sea_green_mantle_train`
       - Prop: `vth_assassin_curved_glaive` (`R`, ~1.88m Voth pole-glaive with 0.68m broad curved Damascus scimitar-cleaver blade)

Strict Non-Overlap Contract:
  - Writes ONLY `out/z_heroes_eguardo_vizelia_henrix_darmodhi_voth_manifest.json` + scoped `.glb`/`.gshapes.bin` files.
  - Zero files modified in `core/charactermodels/` or runtime overlay JSONs.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import io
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
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, full_gloves  # noqa: E402
from garments.types.headgear import crown_band, head_landmarks_exact, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


# ===========================================================================================================
# 0. PALETTE & CULTURAL PATTERN REGISTRY
# ===========================================================================================================

HERO_HEX: Dict[str, str] = {
    # 1. Eguardo (`egu_`) — Iziz Veteran Quest-Giver
    "egu_cream_coat":      "#ebe5d5",
    "egu_stripe_black":    "#191a1f",
    "egu_sage_chevron":    "#848d86",
    "egu_hair_espresso":   "#1a1413",
    "egu_scarf_terra":     "#9e4c32",
    "egu_sode_rust":       "#6e3b28",
    "egu_sode_dark":       "#381b11",
    "egu_brig_taupe":      "#8f7e70",
    "egu_quilted_taupe":   "#8e7f72",
    "egu_sash_rust":       "#733d29",
    "egu_trouser_umber":   "#463122",
    "egu_boot_russet":     "#9c563c",
    "egu_strap_dark":      "#452317",
    "egu_brass_buckle":    "#cca44c",

    # 2. Vizelia (`viz_`) — Iziz Mirror-Cuirass Quest-Giver
    "viz_hair_dark":       "#2b1d17",
    "viz_turq_jade":       "#4aa89b",
    "viz_terracotta":      "#a85436",
    "viz_batik_gold":      "#dfc274",
    "viz_batik_cream":     "#ede2cb",
    "viz_plum_sleeve":     "#6c5864",
    "viz_plum_trouser":    "#6e5e68",
    "viz_mirror_brass":    "#d8c682",
    "viz_brass_deep":      "#b5a055",
    "viz_scale_dark":      "#545058",
    "viz_bracer_brown":    "#633d28",
    "viz_wrap_dark":       "#3e281b",
    "viz_scabbard_russet": "#9e5236",
    "viz_boot_russet":     "#a45c3c",
    "viz_hand_wrap":       "#dfd9c8",

    # 3. Henrix (`hnx_`) — Gaulish-Talovolci Longbowman
    "hnx_cap_dark":        "#1e2024",
    "hnx_silver_hair":     "#cfcbc2",
    "hnx_silver_shadow":   "#8b8984",
    "hnx_torc_gold":       "#ddb03c",
    "hnx_scarf_slate":     "#4c6885",
    "hnx_scarf_sky":       "#88adc8",
    "hnx_tunic_indigo":    "#3c4e6c",
    "hnx_tri_gold":        "#d8a238",
    "hnx_tri_sky":         "#8ab0cc",
    "hnx_under_taupe":     "#827874",
    "hnx_vest_leather":    "#7d6c64",
    "hnx_fleece_cream":    "#e6dfc8",
    "hnx_crimson_cord":    "#8c282c",
    "hnx_braccae_oat":     "#9e928a",
    "hnx_braccae_plaid":   "#7d716a",
    "hnx_quiver_tan":      "#b87848",
    "hnx_pouch_brown":     "#7a533a",
    "hnx_boot_tan":        "#b57445",
    "hnx_fletch_ochre":    "#c28636",
    "hnx_axe_iron":        "#9ba2ab",

    # 4. Darmodhi (`drm_`) — Jimjam Twin-Spear Mercenary
    "drm_sallet_steel":    "#7c8288",
    "drm_beard_brown":     "#684735",
    "drm_shawl_blush":     "#e2bfbc",
    "drm_shawl_weave":     "#bf9490",
    "drm_tunic_crimson":   "#993d44",
    "drm_lace_dark":       "#361518",
    "drm_sleeve_violet":   "#8c7ca0",
    "drm_emb_gold":        "#d6b05c",
    "drm_apron_sky":       "#689ec2",
    "drm_sash_mustard":    "#cca652",
    "drm_pouch_brown":     "#7a523c",
    "drm_knife_ivory":     "#e6e0d2",
    "drm_puttee_white":    "#eceae4",
    "drm_boot_rose":       "#b8827e",
    "drm_gorytos_tan":     "#c49e72",
    "drm_fletch_orange":   "#e85a1e",
    "drm_bow_dark":        "#3b271d",

    # 5. Voth Assassin (`vth_`) — Arcology Veil-Blade Stalker
    "vth_ash_skin":        "#464a4e",
    "vth_veil_viridian":   "#185850",
    "vth_mantle_viridian": "#16524a",
    "vth_deep_viridian":   "#0f3b35",
    "vth_chalk_white":     "#eceee9",
    "vth_tusk_ivory":      "#cbc8be",
    "vth_iron_band":       "#262a2e",
    "vth_gorget_silver":   "#aeb4bc",
    "vth_fur_white":       "#d8dedc",
    "vth_loin_ash":        "#8c9294",
    "vth_pouch_grey":      "#5e5862",
    "vth_gourd_bronze":    "#4a3b2c",
    "vth_strap_black":     "#1a1e20",
}

HERO_PATTERNS: Dict[str, str] = {
    "izp_scroll":     "iziz/agbada-scroll-bazin",
    "izp_lamellar":   "iziz/lamellar-ancient-watch",
    "izp_gilt":       "iziz/gilt",
    "tlp_tartan":     "talovolci/gaulish-tartan",
    "tlp_ogham":      "talovolci/ogham-stave-hem",
    "tlp_triskele":   "talovolci/right-spiral-triskele",
    "jjp_chevron":    "jimjam/shaft-chevron",
    "jjp_diamond":    "jimjam/shaft-diamond",
    "jjp_stole":      "jimjam/jamtokku-palm-stole",
    "vtp_jade":       "voth/inlay-jade-gold",
    "vtp_frieze":     "voth/ordinator-emerald-frieze",
    "vtp_kilim":      "voth/kilim-tri",
}


# ===========================================================================================================
# 1. CUSTOM CONCEPT-ART MOTIF SYNTHESIZER + GEOMETRY / COMPILER HELPERS
# ===========================================================================================================

def _hero_motif(style: Any, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Synthesize crisp, concept-art-accurate woven, plated, and painted hero motifs."""
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]

    if base == "egu_speckle":
        # Heavy cream-ivory Iziz chapan wool with scattered dark slub ticks (Concept 1 Left)
        gx = np.floor(u * max(20.0, W / 6.0))
        gy = np.floor(v * max(20.0, H / 6.0))
        hsh = np.mod(np.sin(gx * 127.1 + gy * 311.7) * 43758.5453, 1.0)
        lx = (u * max(20.0, W / 6.0)) % 1.0
        ly = (v * max(20.0, H / 6.0)) % 1.0
        fleck = ((hsh > 0.925) & (lx > 0.28) & (lx < 0.62) & (ly > 0.14) & (ly < 0.82)).astype(np.float64)
        return np.clip(bg_c * (1.0 - 0.78 * fleck[..., None]) + fg_c * (0.78 * fleck[..., None]), 0.0, 1.0)

    if base == "egu_triple_band":
        # Grey geometric chevron/triangle frieze above 3 bold charcoal-black horizontal stripes (Concept 1 Left)
        s_bars = ((v >= 0.46) & (v <= 0.58)) | ((v >= 0.65) & (v <= 0.77)) | ((v >= 0.84) & (v <= 0.96))
        n_ch = max(8.0, round(aspect * 7.0))
        cu = (u * n_ch) % 1.0
        cv = np.clip((v - 0.10) / 0.26, 0.0, 1.0)
        chev = (v >= 0.10) & (v <= 0.36) & (np.abs(cv - np.abs(cu * 2.0 - 1.0)) < 0.22)
        frieze_line = ((v >= 0.05) & (v <= 0.08)) | ((v >= 0.38) & (v <= 0.41))
        sage = np.asarray(gnat.srgb_hex_to_lin("#7f8982"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((chev | frieze_line)[..., None], sage, out)
        out = np.where(s_bars[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "egu_brigandine_grid":
        # Rectangular taupe brigandine/lamellar plates with dark horizontal seams & vertical lacing ticks
        n_rows = max(5.0, round(H / 26.0))
        n_cols = max(10.0, round(W / 24.0))
        rv = (v * n_rows) % 1.0
        cu = (u * n_cols) % 1.0
        h_seam = (rv < 0.11) | (rv > 0.92)
        v_seam = (cu < 0.07)
        lace = (rv > 0.72) & ((np.abs(cu - 0.34) < 0.06) | (np.abs(cu - 0.68) < 0.06))
        shade = 0.90 + 0.16 * (1.0 - rv)
        out = np.clip(bg_c * shade[..., None], 0.0, 1.0)
        out = np.where((h_seam | v_seam | lace)[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "egu_sode_chevron":
        # Dark rust-brown woven herringbone/chevron motif for Eguardo's rectangular `sode` & waist sash
        n_c = max(5.0, round(aspect * 5.0))
        cu = np.abs(((u * n_c) % 1.0) * 2.0 - 1.0)
        wv = ((v * 6.0 + cu * 1.4) % 1.0) < 0.45
        bdr = (u < 0.08) | (u > 0.92) | (v < 0.07) | (v > 0.93)
        hi = np.asarray(gnat.srgb_hex_to_lin("#9c583c"), dtype=np.float64)[None, None, :]
        out = np.where(wv[..., None], fg_c, bg_c)
        out = np.where(bdr[..., None], hi, out)
        return np.clip(out, 0.0, 1.0)

    if base == "viz_batik_border":
        # Rich ochre-gold & cream spiral/diamond batik border on Vizelia's asymmetric terracotta wrap-skirt
        n_c = max(6.0, round(aspect * 6.0))
        cu = ((u * n_c) % 1.0) - 0.5
        cv = ((v * 2.0) % 1.0) - 0.5
        r_d = np.hypot(cu, cv)
        theta = np.arctan2(cv, cu)
        spiral = (r_d < 0.40) & (np.sin(r_d * 20.0 - theta * 2.0) > 0.25)
        diam = np.abs(np.abs(cu) + np.abs(cv) - 0.36) < 0.065
        top_line = (v < 0.09) | (v > 0.91)
        cream = np.asarray(gnat.srgb_hex_to_lin("#ede2cb"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((spiral | top_line)[..., None], fg_c, out)
        out = np.where(diam[..., None], cream, out)
        return np.clip(out, 0.0, 1.0)

    if base == "viz_plum_quilted":
        # Muted plum-slate vertical channel-quilted/laminated short oversleeves with horizontal lacing ticks
        n_ch = max(10.0, round(aspect * 10.0))
        cu = (u * n_ch) % 1.0
        seam = (cu < 0.09) | (cu > 0.93)
        h_band = ((v > 0.46) & (v < 0.53)) | (v > 0.88)
        puff = 0.90 + 0.16 * np.sin(math.pi * cu)
        out = np.clip(bg_c * puff[..., None], 0.0, 1.0)
        out = np.where((seam | h_band)[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "viz_corded_sash":
        # Multi-corded rust-terracotta, ochre, and dark-leather horizontal waist sash
        row_f = v * 6.0
        ri = np.floor(row_f)
        rv = row_f % 1.0
        groove = (rv < 0.16) | (rv > 0.86)
        ochre = np.asarray(gnat.srgb_hex_to_lin("#cfa24e"), dtype=np.float64)[None, None, :]
        dark = np.asarray(gnat.srgb_hex_to_lin("#3e2619"), dtype=np.float64)[None, None, :]
        out = np.where((np.mod(ri, 2.0) < 0.5)[..., None], bg_c, ochre)
        out = np.where(groove[..., None], dark, out)
        return np.clip(out, 0.0, 1.0)

    if base == "hnx_gaul_triangles":
        # Alternating rows of ochre-gold & pale-sky Gaulish geometric triangles/chevrons on slate-indigo wool!
        sky_c = np.asarray(gnat.srgb_hex_to_lin("#8ab0cc"), dtype=np.float64)[None, None, :]
        n_c = max(6.0, round(aspect * 5.5))
        cu = (u * n_c) % 1.0
        row_f = v * 3.0
        ri = np.floor(row_f)
        rv = row_f % 1.0
        tri_up = np.abs(cu - 0.5) * 2.0 < (1.0 - rv * 0.92)
        tri_dn = np.abs(cu - 0.5) * 2.0 < (rv * 0.92)
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((tri_up & (np.mod(ri, 2.0) < 0.5))[..., None], fg_c, out)
        out = np.where((tri_dn & (np.mod(ri, 2.0) >= 0.5))[..., None], sky_c, out)
        border = (v < 0.07) | (v > 0.92)
        out = np.where(border[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "hnx_scarf_stripe":
        # Thick coiled slate-blue & sky-blue striped Gaulish wool neck scarf with dark-navy borders & pale ring-dots
        band_idx = np.floor((u * 6.0 + v * 1.2) % 2.0)
        seam = (((u * 6.0 + v * 1.2) % 1.0) < 0.10)
        du = ((u * 12.0) % 1.0) - 0.5
        dv = ((v * 4.0) % 1.0) - 0.5
        ring = (np.hypot(du, dv) > 0.18) & (np.hypot(du, dv) < 0.29)
        navy = np.asarray(gnat.srgb_hex_to_lin("#25344d"), dtype=np.float64)[None, None, :]
        pale = np.asarray(gnat.srgb_hex_to_lin("#c6d9eb"), dtype=np.float64)[None, None, :]
        out = np.where((band_idx < 0.5)[..., None], bg_c, fg_c)
        out = np.where(ring[..., None], pale, out)
        out = np.where(seam[..., None], navy, out)
        return np.clip(out, 0.0, 1.0)

    if base == "hnx_hawk_feather":
        # Barred brown, cream, and slate-charcoal hawk/eagle feather vanes (Concept 2)
        bar = np.sin(2.0 * math.pi * v * 6.0) > 0.0
        slate_bar = (np.sin(2.0 * math.pi * v * 6.0 + 1.4) > 0.55) | (v > 0.83)
        shaft = np.abs(u - 0.5) < 0.055
        slate_c = np.asarray(gnat.srgb_hex_to_lin("#353740"), dtype=np.float64)[None, None, :]
        cream_c = np.asarray(gnat.srgb_hex_to_lin("#ece5d5"), dtype=np.float64)[None, None, :]
        out = np.where(bar[..., None], fg_c, cream_c)
        out = np.where(slate_bar[..., None], slate_c, out)
        out = np.where(shaft[..., None], cream_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "drm_blush_weave":
        # Pale-blush/cream woven shawl-scarf with subtle longitudinal textured stripes & fringed hem ticks (Concept 3)
        rib = 0.94 + 0.08 * np.sin(2.0 * math.pi * u * 18.0)
        stripe = (((u * 9.0) % 1.0) < 0.16) | ((v > 0.86) & (((u * 26.0) % 1.0) < 0.35))
        out = np.clip(bg_c * rib[..., None], 0.0, 1.0)
        out = np.where(stripe[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "drm_lilac_embroidery":
        # Gold-and-cream geometric diamond & cross cuff/hem embroidery on lavender or crimson (Concept 3)
        n_c = max(8.0, round(aspect * 8.0))
        cu = ((u * n_c) % 1.0) - 0.5
        cv = ((v - 0.5) * 2.2)
        dm = np.abs(np.abs(cu) * 1.6 + np.abs(cv) * 0.65 - 0.42) < 0.11
        dot = np.hypot(cu * 1.4, cv * 0.7) < 0.14
        bdr = (v < 0.12) | (v > 0.86)
        cream = np.asarray(gnat.srgb_hex_to_lin("#eee7d8"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((dm | bdr)[..., None], fg_c, out)
        out = np.where(dot[..., None], cream, out)
        return np.clip(out, 0.0, 1.0)

    if base == "drm_sky_towel":
        # Sky-blue woven/quilted rectangular waist apron-towel with vertical stitch-ticks (Concept 3)
        gx = np.floor(u * 14.0)
        gy = np.floor(v * 18.0)
        tick = (((u * 14.0) % 1.0) < 0.18) & (np.mod(gx + gy, 3.0) < 0.5)
        bdr = (u < 0.05) | (u > 0.95) | (v > 0.93)
        out = np.where((tick | bdr)[..., None], fg_c, bg_c)
        return np.clip(out, 0.0, 1.0)

    if base == "vth_organic_stripes":
        # Bold sweeping chalk-white organic curved tiger/wave stripes across deep-viridian Voth assassin's mantle (Concept 4!)
        arc = v * 5.8 + 0.85 * np.sin(math.pi * u * 1.4) + 0.22 * np.sin(2.0 * math.pi * u * 3.0)
        taper = np.clip(1.15 - 0.55 * np.abs(u - 0.48), 0.35, 1.0)
        white_band = (((arc % 1.0) < (0.36 * taper)) & (v < 0.86))
        return np.where(white_band[..., None], fg_c, bg_c)

    if base == "vth_ash_dots":
        # Painted chalk-white ritual spots along Voth Assassin's dark ashen forearm (Concept 4)
        cu = ((u * 5.0) % 1.0) - 0.5
        cv = v - 0.5
        spot = (np.hypot(cu * 1.15, cv * 1.55) < 0.24)
        return np.where(spot[..., None], fg_c, bg_c)

    if base in HERO_PATTERNS:
        return lib.sample_pattern_motif(HERO_PATTERNS[base], w, h, fg, bg, aspect=aspect, blend=0.82)
    return None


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


def _strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0046,
) -> Part:
    """Watertight double-sided 6-col ribbon/lapel/strap/braid strip."""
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
        Q[i, 1] = p + out * (0.82 * thick)
        Q[i, 2] = p + side * hw + out * (0.5 * thick)
        Q[i, 3] = p + side * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.82 * thick)
        Q[i, 5] = p - side * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def _solidify_keep_fabric(
    name: str,
    Q_outer: np.ndarray,
    paint: Dict[str, Any],
    ref_origin: Any = None,
    thick: float = 0.0046,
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


def _outside_in_head_pt(c_ax: np.ndarray, dir_unit: np.ndarray, clearance: float = 0.019) -> np.ndarray:
    """Outside-in raycast onto head/face avoiding MakeHuman's internal oral-cavity mesh bag (`garments-and-armor.md §3.3`)."""
    d_u = np.asarray(dir_unit, dtype=np.float64)
    d_u /= max(float(np.linalg.norm(d_u)), 1e-8)
    t_in = first_hit(c_ax + d_u * 0.30, -d_u, maxd=0.30)
    if t_in is not None:
        r_skin = 0.30 - float(t_in)
        if 0.035 < r_skin < 0.195:
            return c_ax + d_u * (r_skin + float(clearance))
    return c_ax + d_u * (0.105 + float(clearance))


def _sculpt_mirror_disc(
    name: str,
    center: np.ndarray,
    radius: float,
    paint: Dict[str, Any],
) -> Part:
    """Sculpt a prominent concentric circular `char-aina` / `krug` shield-mirror disc (`r ~ 0.106m`) with hemispherical central boss."""
    n_ang = 36
    # Radial profile from rim back face -> beveled edge -> 3 concentric stepped rings -> raised hemispherical central boss!
    prof = [
        (0.020,  0.006),  # rear anchor
        (1.000,  0.004),  # outer back bevel
        (1.000, -0.004),  # outer front rim
        (0.920, -0.007),  # outer ring step
        (0.680, -0.006),  # mid groove
        (0.650, -0.010),  # inner concentric ring step
        (0.360, -0.009),  # boss moat
        (0.320, -0.016),  # hemispherical boss base
        (0.180, -0.023),  # hemispherical boss mid
        (0.015, -0.026),  # hemispherical boss apex
    ]
    Rn = len(prof)
    Q = np.zeros((Rn, n_ang, 3), dtype=np.float64)
    for ri, (rf, dy) in enumerate(prof):
        rr = float(radius) * rf
        for cj in range(n_ang):
            ang = 2.0 * math.pi * cj / float(n_ang)
            xx = float(center[0]) + rr * math.cos(ang)
            zz = float(center[2]) + rr * math.sin(ang)
            # Gentle spherical chest curvature so outer rim hugs harness while center boss projects proudly forward (-Y)
            dish_y = 0.012 * (rf ** 2)
            Q[ri, cj] = [xx, float(center[1]) + dy + dish_y, zz]
    pt = Part(name, Q, True, ["body"] * Rn, paint, role="band")
    pt.no_conform = True
    return pt


def _pack_glb_bytes(j: Dict[str, Any], bin_new: bytes) -> bytes:
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    return (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(bin_new))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_new), 0x004E4942) + bin_new
    )


def _strip_stray_head_weights(glb_path: Path) -> int:
    """Guarantee zero `Head`/`Jaw` bone weight on any non-`head` garment GLB."""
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
    glb_path.write_bytes(_pack_glb_bytes(j, bin_new))
    return n_fixed


def _reencode_garment_jpegs_q95(glb_path: Path) -> None:
    """Ensure every garment GLB carries crisp `1024x1024` JPEG Q95 Albedo/Normal + `512x512` JPEG Q95 (4:4:4) ORM."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    bv_blobs = []
    for bv_meta in j["bufferViews"]:
        o = bv_meta.get("byteOffset", 0)
        bv_blobs.append(bytes(b[o:o + bv_meta["byteLength"]]))

    changed = False
    for im_m in j.get("images", []):
        if im_m.get("mimeType") != "image/jpeg":
            continue
        ibv = im_m["bufferView"]
        im = Image.open(io.BytesIO(bv_blobs[ibv])).convert("RGB")
        nm = str(im_m.get("name", ""))
        buf = io.BytesIO()
        if nm.endswith("_orm"):
            if im.size != (512, 512):
                im = im.resize((512, 512), Image.LANCZOS)
            im.save(buf, "JPEG", quality=95, subsampling=0)
        else:
            if im.size != (1024, 1024):
                im = im.resize((1024, 1024), Image.LANCZOS)
            im.save(buf, "JPEG", quality=95, subsampling=2)
        bv_blobs[ibv] = buf.getvalue()
        changed = True

    if not changed:
        return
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
    glb_path.write_bytes(_pack_glb_bytes(j, bin_new))


def _compile_hero_piece(
    cid: str,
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
    if slot == "torso":
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                rl = getattr(pt, "role", "")
                if rl not in ("band", "sleeve", "armwear", "cuff"):
                    pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.009)
                if rl not in ("sleeve", "armwear", "cuff"):
                    pt.P[..., 2] = np.maximum(pt.P[..., 2], core.CROTCH - 0.015)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pt.pbr = pbr_d

    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=cid,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if covers_face:
        ent["covers_face"] = True
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    glb_p = lib.GODOT_CHAR_DIR / ent["glb"]
    if slot != "head":
        _strip_stray_head_weights(glb_p)
    _reencode_garment_jpegs_q95(glb_p)
    return ent


# ===========================================================================================================
# 2. 1K PBR BESPOKE PROP EXPORTER & ALL 7 HERO WEAPONS / PROPS (`pieces/props/*.glb`)
# ===========================================================================================================

def _append_swept_tube_to_prop(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Sequence[float]],
    radii_xz: Sequence[Tuple[float, float]],
    mat_slot: int,
    n_seg: int = 14,
) -> None:
    """Append a smooth Frenet-swept elliptical tube along `spine_pts` into `NativePropMesh`."""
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


def export_native_prop_1k_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Export a multi-slot 1K PBR prop `.glb` (`1024x1024` JPEG Q95 Albedo/Normal + `512x512` ORM + Lengyel `TANGENT`s)."""
    out_dir = gnat.GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    HO = WO = 512
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.5, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.55))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.38)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        if sm.get("speckle"):
            v_sp = np.linspace(0.0, 1.0, sh, endpoint=False)[:, None]
            u_sp = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]
            gx = np.floor(u_sp * 46.0)
            gy = np.floor(v_sp * 22.0)
            hsh = np.mod(np.sin(gx * 91.7 + gy * 241.3) * 43758.5453, 1.0)
            spk = (hsh > 0.84).astype(np.float32)
            alb_s = np.clip(alb_s * (1.0 - 0.52 * spk[..., None]), 0.0, 1.0)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.5, 1.8)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.5, 1.8)
                prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.5, 1.8)
                mix_a = float(sm.get("pat_mix", 0.45))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.92)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([ao_512[:HO, :WO], rgh_512[:HO, :WO], met_512[:HO, :WO]]).astype(np.float32)

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(mesh.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0).astype(np.uint16)

    UV_all = UV_raw.copy()
    for si in range(n_slots):
        mask = M_all == si
        v0 = (si * band_h + 3.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 3.0) / H
        UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

    TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))

    bvs, accs, blobs = [], [], []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    ai_pos = _put_arr(P_all, 5126, "VEC3", 34962, minmax=True)
    ai_nrm = _put_arr(N_all, 5126, "VEC3", 34962)
    ai_tan = _put_arr(TAN_all, 5126, "VEC4", 34962)
    ai_uv = _put_arr(UV_all, 5126, "VEC2", 34962)
    ai_uv2 = _put_arr(UV2_all, 5126, "VEC2", 34962)
    ai_idx = _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        im.save(buf, "JPEG", quality=95, subsampling=subsampling)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "albedo", subsampling=2)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0)
    tx_nrm = _put_img(nrm, False, "normal", subsampling=2)

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }
    if em_full is not None and em_max > 1e-4:
        tx_em = _put_img(em_full / em_max, True, "emissive", subsampling=2)
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Godot-Native Prop Compiler v2 (1K)"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": prop_id, "mesh": 0}],
        "meshes": [{
            "name": prop_id,
            "primitives": [{
                "attributes": {
                    "POSITION": ai_pos,
                    "NORMAL": ai_nrm,
                    "TANGENT": ai_tan,
                    "TEXCOORD_0": ai_uv,
                    "TEXCOORD_1": ai_uv2,
                },
                "indices": ai_idx,
                "material": 0,
            }],
        }],
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def build_hero_props() -> List[Dict[str, Any]]:
    props_out: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # 1. `egu_iziz_veteran_greatsword` — Broad Fuller-Grooved Double-Edged Steel Longsword (~1.22 m, R)
    # -------------------------------------------------------------------------------------------------------
    m_gs = gnat.NativePropMesh()
    # Beveled brass disc/wheel pommel (-0.235 .. -0.188 m)
    m_gs.add_lathe(
        [(-0.235, 0.005), (-0.228, 0.027), (-0.205, 0.029), (-0.190, 0.015)],
        n_seg=18, scale_xz=(0.56, 1.08), mat_slot=2,
    )
    # Dark cord-wrapped leather grip (-0.190 .. +0.055 m) with central riser ring
    m_gs.add_lathe(
        [
            (-0.190, 0.015), (-0.130, 0.0165), (-0.070, 0.019),
            (-0.056, 0.0165), (0.000, 0.0175), (0.055, 0.0195),
        ],
        n_seg=16, scale_xz=(0.74, 1.18), mat_slot=1,
    )
    # Brass crossguard (+0.055 .. +0.074 m, spanning z = -0.122 .. +0.122 m) + ricasso langet
    _append_swept_tube_to_prop(
        m_gs,
        [
            [0.0, 0.062, -0.122], [0.0, 0.065, -0.065], [0.0, 0.067, 0.000],
            [0.0, 0.065, 0.065], [0.0, 0.062, 0.122],
        ],
        [(0.011, 0.013), (0.013, 0.015), (0.017, 0.022), (0.013, 0.015), (0.011, 0.013)],
        mat_slot=2, n_seg=12,
    )
    # Broad double-edged steel blade (+0.066 .. +0.985 m -> 1.22 m total!) + dark-burnished fuller channel
    m_gs.add_blade(
        [
            (0.066, 0.0, 0.064, 0.0074),
            (0.240, 0.0, 0.059, 0.0068),
            (0.500, 0.0, 0.052, 0.0060),
            (0.760, 0.0, 0.043, 0.0050),
            (0.905, 0.0, 0.027, 0.0036),
            (0.985, 0.0, 0.002, 0.0012),
        ],
        mat_slot=0,
    )
    for sx_f in (-1.0, 1.0):
        m_gs.add_box((sx_f * 0.0056, 0.44, 0.0), (0.0019, 0.35, 0.0105), mat_slot=3, bevel=0.0012)

    props_out.append(
        export_native_prop_1k_glb(
            "egu_iziz_veteran_greatsword",
            m_gs,
            [
                {"color": "#ccd2da", "metallic": 0.95, "roughness": 0.21, "relief": "watered_fluted"},
                {"color": "#241e1b", "metallic": 0.06, "roughness": 0.60, "relief": "kozane_lacquer"},
                {"color": "#cfa64d", "metallic": 0.93, "roughness": 0.26, "pattern": "iziz/gilt", "pat_mix": 0.32},
                {"color": "#68707a", "metallic": 0.91, "roughness": 0.34},
            ],
            {
                "label": "Eguardo's Iziz Veteran Fullered Greatsword",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "blade": [0.075, 0.985],
                "support": [0.0, -0.13, 0.0, 0.0, -0.13, 0.0],
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `viz_iziz_mirror_sabre` — Curved Iziz Shamshir Sabre with Hooked Pale-Brass Pommel (R, convex +Z!)
    # -------------------------------------------------------------------------------------------------------
    m_sb = gnat.NativePropMesh()
    _append_swept_tube_to_prop(
        m_sb,
        [[0.0, -0.128, 0.028], [0.0, -0.114, 0.008], [0.0, -0.090, 0.000]],
        [(0.009, 0.012), (0.014, 0.018), (0.014, 0.017)],
        mat_slot=2, n_seg=12,
    )
    m_sb.add_lathe(
        [(-0.092, 0.014), (-0.045, 0.016), (0.000, 0.016), (0.048, 0.017)],
        n_seg=14, scale_xz=(0.76, 1.15), mat_slot=1,
    )
    m_sb.add_box((0.0, 0.056, 0.0), (0.013, 0.010, 0.056), mat_slot=2, bevel=0.003)
    m_sb.add_blade(
        [
            (0.062,  0.000, 0.038, 0.0054),
            (0.220,  0.006, 0.038, 0.0050),
            (0.410,  0.002, 0.037, 0.0045),
            (0.585, -0.014, 0.034, 0.0038),
            (0.725, -0.038, 0.027, 0.0030),
            (0.810, -0.062, 0.003, 0.0012),
        ],
        mat_slot=0,
    )
    props_out.append(
        export_native_prop_1k_glb(
            "viz_iziz_mirror_sabre",
            m_sb,
            [
                {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#5e3924", "metallic": 0.0, "roughness": 0.56, "relief": "kozane_lacquer"},
                {"color": "#d8c682", "metallic": 0.92, "roughness": 0.25, "pattern": "iziz/gilt", "pat_mix": 0.34},
            ],
            {
                "label": "Vizelia's Hook-Pommel Iziz Mirror Sabre",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "blade": [0.065, 0.810],
                "sheath": "viz_iziz_mirror_scabbard",
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 3. `viz_iziz_mirror_scabbard` — Cross-Strapped Russet Leather Shamshir Scabbard (L, kept for presets!)
    # -------------------------------------------------------------------------------------------------------
    m_sc = gnat.NativePropMesh()
    sc_pts = [
        [0.0,  0.045, 0.000],
        [0.0, -0.100, 0.002],
        [0.0, -0.280, 0.010],
        [0.0, -0.460, 0.025],
        [0.0, -0.620, 0.046],
        [0.0, -0.735, 0.068],
    ]
    sc_rad = [(0.013, 0.026), (0.013, 0.025), (0.012, 0.024), (0.011, 0.022), (0.010, 0.019), (0.006, 0.012)]
    _append_swept_tube_to_prop(m_sc, sc_pts, sc_rad, mat_slot=0, n_seg=14)
    _append_swept_tube_to_prop(m_sc, [[0.0, 0.048, 0.0], [0.0, 0.012, 0.0]], [(0.015, 0.028), (0.015, 0.028)], mat_slot=1, n_seg=14)
    _append_swept_tube_to_prop(m_sc, [[0.0, -0.16, 0.005], [0.0, -0.20, 0.007]], [(0.015, 0.027), (0.015, 0.027)], mat_slot=1, n_seg=14)
    _append_swept_tube_to_prop(m_sc, [[0.0, -0.65, 0.050], [0.0, -0.74, 0.070]], [(0.012, 0.021), (0.005, 0.010)], mat_slot=1, n_seg=12)
    for y_w, z_w in ((-0.30, 0.012), (-0.42, 0.022), (-0.54, 0.036)):
        m_sc.add_box((0.0, y_w, z_w), (0.0145, 0.018, 0.026), mat_slot=2, bevel=0.003)

    props_out.append(
        export_native_prop_1k_glb(
            "viz_iziz_mirror_scabbard",
            m_sc,
            [
                {"color": "#9e5236", "metallic": 0.0, "roughness": 0.54, "pattern": "iziz/agbada-scroll-bazin", "pat_mix": 0.22},
                {"color": "#d8c682", "metallic": 0.92, "roughness": 0.25, "pattern": "iziz/gilt", "pat_mix": 0.32},
                {"color": "#3d261a", "metallic": 0.0, "roughness": 0.64},
            ],
            {
                "label": "Vizelia's Cross-Strapped Iziz Sabre Scabbard",
                "hand": "L",
                "kind": "sheath",
                "grip": "fist",
                "for_weapon": "viz_iziz_mirror_sabre",
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 4. `hnx_gaulish_carved_longbow` — Curved Stave Gaulish/Celtic Longbow (L, live string [0, ±0.78, -0.10]!)
    # -------------------------------------------------------------------------------------------------------
    m_bow = gnat.NativePropMesh()
    # Central leather riser grip at [0, 0, 0]
    m_bow.add_lathe(
        [(-0.048, 0.017), (-0.024, 0.0185), (0.0, 0.018), (0.024, 0.0185), (0.048, 0.017)],
        n_seg=14, scale_xz=(0.86, 1.14), mat_slot=2,
    )
    for sy in (1.0, -1.0):
        # Authentic curved Gaulish yew stave sweeping to exact live string nocks at [0, ±0.78, -0.10]!
        limb_pts = [
            [0.0, sy * 0.044,  0.000],
            [0.0, sy * 0.185, -0.008],
            [0.0, sy * 0.355, -0.024],
            [0.0, sy * 0.525, -0.050],
            [0.0, sy * 0.675, -0.078],
            [0.0, sy * 0.780, -0.100],  # exact live string nock!
            [0.0, sy * 0.812, -0.108],  # carved horn nock tip
        ]
        limb_rad = [
            (0.015, 0.020), (0.0145, 0.019), (0.0135, 0.0175),
            (0.012, 0.0155), (0.010, 0.013), (0.008, 0.010), (0.004, 0.005),
        ]
        if sy < 0.0:
            limb_pts = list(reversed(limb_pts))
            limb_rad = list(reversed(limb_rad))
        _append_swept_tube_to_prop(m_bow, limb_pts, limb_rad, mat_slot=0, n_seg=14)

        # Prominent carved silver/ivory Celtic knotwork/spiral grip bands above & below the riser (Concept 2!)
        plate_pts = [
            [0.0, sy * 0.046,  0.000],
            [0.0, sy * 0.125, -0.004],
            [0.0, sy * 0.210, -0.010],
        ]
        plate_rad = [(0.0175, 0.0235), (0.017, 0.0225), (0.0155, 0.0205)]
        if sy < 0.0:
            plate_pts = list(reversed(plate_pts))
            plate_rad = list(reversed(plate_rad))
        _append_swept_tube_to_prop(m_bow, plate_pts, plate_rad, mat_slot=1, n_seg=14)

        # Silver end-ferrules framing the Celtic grip sleeves
        for yf_c, zf_c in ((0.048, 0.0), (0.208, -0.010)):
            m_bow.add_box((0.0, sy * yf_c, zf_c), (0.0185, 0.006, 0.0245), mat_slot=3, bevel=0.002)

        # Carved dark horn nock collar at y = ±0.755..±0.814
        nock_pts = [[0.0, sy * 0.755, -0.094], [0.0, sy * 0.785, -0.101], [0.0, sy * 0.814, -0.109]]
        nock_rad = [(0.0095, 0.012), (0.009, 0.011), (0.004, 0.005)]
        if sy < 0.0:
            nock_pts = list(reversed(nock_pts))
            nock_rad = list(reversed(nock_rad))
        _append_swept_tube_to_prop(m_bow, nock_pts, nock_rad, mat_slot=2, n_seg=10)

    props_out.append(
        export_native_prop_1k_glb(
            "hnx_gaulish_carved_longbow",
            m_bow,
            [
                {"color": "#995c38", "metallic": 0.0, "roughness": 0.46},
                {"color": "#e8e3d6", "metallic": 0.42, "roughness": 0.26, "pattern": "talovolci/right-spiral-triskele", "pat_mix": 0.62},
                {"color": "#3d291e", "metallic": 0.0, "roughness": 0.60},
                {"color": "#cfd4da", "metallic": 0.90, "roughness": 0.24},
            ],
            {
                "label": "Henrix's La Tène Spiral-Carved Yew Longbow",
                "hand": "L",
                "kind": "bow",
                "grip": "fist",
                "arrow_arm": 1.65,
                "string": [0, 0.78, -0.10, 0, -0.78, -0.10],
                "arrow": "arrow",
                "people": "talovolci",
                "culture_label": "Talovolci (Gaulish)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 5. `drm_darmodhi_twin_spear` — Rosewood-Shafted Double-Ended Jimjam Partisan Spear (~1.95 m, R)
    # -------------------------------------------------------------------------------------------------------
    m_sp = gnat.NativePropMesh()
    # Rich rosewood shaft (y = -0.66 .. +0.69 m)
    m_sp.add_lathe(
        [(-0.660, 0.015), (-0.320, 0.016), (0.000, 0.0165), (0.340, 0.016), (0.690, 0.015)],
        n_seg=16, mat_slot=0,
    )
    # Socketed faceted steel partisan spearheads at BOTH top (+0.67..+1.00 m) AND bottom (-0.64..-0.95 m -> 1.95 m total!)
    for sy, y_base, tip_len in ((1.0, 0.670, 0.330), (-1.0, -0.640, 0.310)):
        sock_prof = [
            (y_base, 0.0185),
            (y_base + sy * 0.045, 0.0215),
            (y_base + sy * 0.088, 0.0155),
        ]
        if sy < 0.0:
            sock_prof = list(reversed(sock_prof))
        m_sp.add_lathe(sock_prof, n_seg=12, mat_slot=2)
        # Faceted partisan socket lug-wings (+Z / -Z)
        m_sp.add_box((0.0, y_base + sy * 0.054, 0.0), (0.0075, 0.016, 0.042), mat_slot=2, bevel=0.0025)
        # Broad diamond-faceted steel spearhead blade
        bl_prof = [
            (y_base + sy * 0.080, 0.0, 0.044, 0.0082),
            (y_base + sy * 0.155, 0.0, 0.050, 0.0076),
            (y_base + sy * 0.245, 0.0, 0.030, 0.0056),
            (y_base + sy * tip_len, 0.0, 0.002, 0.0014),
        ]
        if sy < 0.0:
            bl_prof = list(reversed(bl_prof))
        m_sp.add_blade(bl_prof, mat_slot=1)

    props_out.append(
        export_native_prop_1k_glb(
            "drm_darmodhi_twin_spear",
            m_sp,
            [
                {"color": "#a8524e", "metallic": 0.0, "roughness": 0.38, "pattern": "jimjam/shaft-chevron", "pat_mix": 0.20},
                {"color": "#cdd3da", "metallic": 0.95, "roughness": 0.21, "relief": "watered_fluted"},
                {"color": "#7c838d", "metallic": 0.90, "roughness": 0.32},
            ],
            {
                "label": "Darmodhi's Rosewood Double-Ended Partisan Spear",
                "hand": "R",
                "kind": "spear",
                "grip": "fist",
                "blade": [0.72, 1.00],
                "support": [0.0, 0.24, 0.0, 0.0, 0.52, 0.0],
                "people": "jimjam",
                "culture_label": "Jimjam",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 6. `drm_darmodhi_clay_pipe` — Carved White Speckled Meerschaum/Clay Bowl Pipe on Curved Dark Stem (L)
    #    `grip: "pinch"`, `upright: [0, 1, 0]` (`kchar_figure.gd` sets `m.rotation.x = PI` + holder `-Y -> UP`,
    #    so mesh local `+Y` points straight UP!)
    # -------------------------------------------------------------------------------------------------------
    m_pp = gnat.NativePropMesh()
    # Upright carved white speckled meerschaum/clay bowl opening along +Y!
    bowl_pts = [
        [0.016, -0.014, -0.036],
        [0.018,  0.004, -0.044],
        [0.018,  0.028, -0.048],
        [0.018,  0.048, -0.048],
    ]
    bowl_rad = [(0.009, 0.009), (0.019, 0.019), (0.023, 0.023), (0.025, 0.025)]
    _append_swept_tube_to_prop(m_pp, bowl_pts, bowl_rad, mat_slot=0, n_seg=16)
    # Recessed smoldering tobacco coal at top of +Y bowl
    _append_swept_tube_to_prop(
        m_pp,
        [[0.018, 0.043, -0.048], [0.018, 0.049, -0.048]],
        [(0.018, 0.018), (0.003, 0.003)],
        mat_slot=2, n_seg=12,
    )
    # Silver ferrule band between white clay shank and curved dark stem
    _append_swept_tube_to_prop(
        m_pp,
        [[0.012, -0.012, -0.026], [0.004, -0.004, -0.010]],
        [(0.009, 0.009), (0.0085, 0.0085)],
        mat_slot=3, n_seg=12,
    )
    # Gracefully curved dark ebonite/rosewood stem rising from pinch [0,0,0] upward (+Y) toward smoker!
    stem_pts = [
        [0.004, -0.004, -0.010],
        [0.000,  0.008,  0.004],
        [-0.002, 0.048,  0.026],
        [-0.004, 0.102,  0.042],
        [-0.004, 0.152,  0.052],
        [-0.004, 0.178,  0.058],
    ]
    stem_rad = [(0.0075, 0.0075), (0.007, 0.007), (0.006, 0.006), (0.0052, 0.0052), (0.0045, 0.0045), (0.004, 0.0055)]
    _append_swept_tube_to_prop(m_pp, stem_pts, stem_rad, mat_slot=1, n_seg=12)

    props_out.append(
        export_native_prop_1k_glb(
            "drm_darmodhi_clay_pipe",
            m_pp,
            [
                {"color": "#ece9e0", "metallic": 0.0, "roughness": 0.34, "speckle": True},
                {"color": "#241915", "metallic": 0.0, "roughness": 0.28},
                {"color": "#382018", "metallic": 0.0, "roughness": 0.78, "emissive": "#ff6a22", "emissive_energy": 1.3},
                {"color": "#c8cfd6", "metallic": 0.90, "roughness": 0.24},
            ],
            {
                "label": "Darmodhi's Carved Speckled Meerschaum Pipe",
                "hand": "L",
                "kind": "tool",
                "grip": "pinch",
                "upright": [0, 1, 0],
                "people": "jimjam",
                "culture_label": "Jimjam",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 7. `vth_assassin_curved_glaive` — Massive Voth Crescent-Blade Pole-Glaive (~1.88 m, 0.68 m blade, R!)
    # -------------------------------------------------------------------------------------------------------
    m_gl = gnat.NativePropMesh()
    # Ringed forged-iron butt-ferrule (-0.86 .. -0.77 m) + dark banded haft (-0.77 .. +0.19 m)
    m_gl.add_lathe(
        [(-0.860, 0.005), (-0.842, 0.021), (-0.785, 0.018), (-0.770, 0.0165)],
        n_seg=14, mat_slot=2,
    )
    m_gl.add_lathe(
        [(-0.770, 0.0165), (-0.360, 0.017), (0.000, 0.0175), (0.190, 0.0195)],
        n_seg=16, mat_slot=3,
    )
    for y_ring in (-0.52, -0.22, 0.08):
        m_gl.add_lathe([(y_ring - 0.012, 0.0195), (y_ring, 0.021), (y_ring + 0.012, 0.0195)], n_seg=14, mat_slot=2)

    # Heavy spiral-ribbed black-iron socket collar & guard bolster (+0.185 .. +0.365 m, Concept 4!)
    m_gl.add_lathe(
        [
            (0.185, 0.023), (0.215, 0.028), (0.260, 0.026),
            (0.315, 0.030), (0.350, 0.035), (0.370, 0.026),
        ],
        n_seg=16, scale_xz=(0.80, 1.24), mat_slot=2,
    )
    # Massive 0.68 m (+0.34 .. +1.02 m -> 1.88 m total!) sweeping Damascus scimitar-cleaver blade (convex edge +Z!)
    m_gl.add_blade(
        [
            (0.340,  0.014, 0.072, 0.0088),
            (0.455,  0.032, 0.098, 0.0084),
            (0.595,  0.044, 0.112, 0.0076),
            (0.745,  0.034, 0.104, 0.0066),
            (0.880,  0.004, 0.078, 0.0052),
            (0.968, -0.030, 0.040, 0.0034),
            (1.020, -0.056, 0.003, 0.0014),
        ],
        mat_slot=0,
    )
    # Dark watered-Damascus fuller flat along the spine side (-Z) so the +Z bevel gleams like razor steel!
    m_gl.add_blade(
        [
            (0.350, -0.006, 0.042, 0.0096),
            (0.495,  0.010, 0.060, 0.0090),
            (0.665,  0.014, 0.062, 0.0080),
            (0.835, -0.008, 0.044, 0.0062),
            (0.950, -0.034, 0.018, 0.0040),
        ],
        mat_slot=1,
    )
    props_out.append(
        export_native_prop_1k_glb(
            "vth_assassin_curved_glaive",
            m_gl,
            [
                {"color": "#c9d3d6", "metallic": 0.96, "roughness": 0.18, "relief": "watered_fluted"},
                {"color": "#1e3233", "metallic": 0.86, "roughness": 0.28, "pattern": "voth/ordinator-emerald-frieze", "pat_mix": 0.34},
                {"color": "#202528", "metallic": 0.88, "roughness": 0.34, "relief": "kozane_lacquer"},
                {"color": "#191c1e", "metallic": 0.14, "roughness": 0.56},
            ],
            {
                "label": "Voth Assassin's Dark-Damascus Curved Pole-Glaive",
                "hand": "R",
                "kind": "spear",
                "grip": "fist",
                "blade": [0.34, 1.02],
                "support": [0.0, -0.26, 0.0, 0.0, 0.14, 0.0],
                "people": "voth_arcologies",
                "culture_label": "Voth Arcologies",
            },
        )
    )

    return props_out


# ===========================================================================================================
# 3. CHARACTER 1: EGUARDO · IZIZ VETERAN QUEST-GIVER (`izani.npc_eguardo_iziz`)
# ===========================================================================================================

def build_eguardo_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "izani"
    items: List[Dict[str, Any]] = []

    p_hair = P("egu_hair_espresso", 0.07, fabric="fur.sable.sheared")
    p_coat_bell = P(
        "egu_cream_coat", 0.06,
        bands=[
            B("top", 0.05, 0.095, "egu_triple_band", "egu_stripe_black", "egu_cream_coat", 0.16),
            B("bottom", 0.0, 0.17, "egu_triple_band", "egu_stripe_black", "egu_cream_coat", 0.16),
        ],
        panels=[PN(0.02, 0.98, "egu_speckle", "egu_stripe_black", "egu_cream_coat", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_coat_skirt = P(
        "egu_cream_coat", 0.06,
        bands=[B("bottom", 0.0, 0.16, "egu_triple_band", "egu_stripe_black", "egu_cream_coat", 0.18)],
        panels=[PN(0.02, 0.98, "egu_speckle", "egu_stripe_black", "egu_cream_coat", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_coat_plain = P(
        "egu_cream_coat", 0.06,
        panels=[PN(0.02, 0.98, "egu_speckle", "egu_stripe_black", "egu_cream_coat", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_brig = P(
        "egu_brig_taupe", 0.06,
        panels=[PN(0.02, 0.98, "egu_brigandine_grid", "egu_stripe_black", "egu_brig_taupe", 0.18)],
        fabric="armor.lamellar.rawhide",
    )
    p_scarf = P("egu_scarf_terra", 0.07, fabric="cloth.wool")
    p_sode = P(
        "egu_sode_rust", 0.06,
        panels=[PN(0.04, 0.96, "egu_sode_chevron", "egu_sode_dark", "egu_sode_rust", 0.14)],
        fabric="leather.cuir_bouilli",
    )
    p_sash = P(
        "egu_sash_rust", 0.06,
        panels=[PN(0.02, 0.98, "egu_sode_chevron", "egu_sode_dark", "egu_sash_rust", 0.14)],
        fabric="cloth.weave.twill",
    )
    p_quilted = P("egu_quilted_taupe", 0.06, fabric="cloth.quilted.channel")
    p_trouser = P("egu_trouser_umber", 0.07, fabric="cloth.wool")
    p_boot = P("egu_boot_russet", 0.05, fabric="leather.polished")
    p_strap = P("egu_strap_dark", 0.05, fabric="leather.cuir_bouilli")
    p_brass = P("egu_brass_buckle", 0.04, fabric="metal.brass")

    # 1. HEAD (`egu_{s}_veteran_scarf_collar`, `covers_hair=True`):
    #    Short swept-back dark-espresso hair + thick, full, dark-espresso boxed beard & prominent mustache!
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    hair_cap = pf.forged_skull_bowl(
        f"egu_{s}_swept_hair",
        p_hair,
        f_brow=max(float(f_brow) + 0.10, 0.72),
        f_low=-0.06,
        high=1.10,
        ease=0.011,
    )
    hair_cap.paint = dict(p_hair)
    head_parts: List[Part] = [hair_cap]

    # Temple hairline sideburns framing upper temples cleanly behind eyebrows
    for sgn_h, tag_h in ((-1.0, "R"), (1.0, "L")):
        sb_pts = [
            _outside_in_head_pt(a_mid + up * (0.72 * h_sp), left * (sgn_h * 0.78) + fwd * 0.48, 0.010),
            _outside_in_head_pt(a_mid + up * (0.52 * h_sp), left * (sgn_h * 0.88) + fwd * 0.34, 0.010),
            _outside_in_head_pt(a_mid + up * (0.34 * h_sp), left * (sgn_h * 0.90) + fwd * 0.24, 0.011),
        ]
        head_parts.append(_strip(f"egu_{s}_temple_hair_{tag_h}", sb_pts, [0.032, 0.026, 0.022], left * sgn_h, p_hair, rigid_joint="Head", thick=0.008))

    if s == "m":
        # Thick, full, dark-espresso boxed beard (`Q_bd` contoured outside-in jaw/cheek/chin block!)
        R_bd, C_bd = 9, 19
        Q_bd = np.zeros((R_bd, C_bd, 3), dtype=np.float64)
        angs_bd = np.linspace(math.radians(-92.0), math.radians(92.0), C_bd)
        f_lip_top = float(f_nose) - 0.055
        for ri in range(R_bd):
            vf = ri / float(R_bd - 1)
            for cj, an in enumerate(angs_bd):
                d_h = fwd * math.cos(an) + left * math.sin(an)
                # Cheek line rises higher on jaw sides and dips below lower lip at front center (`cos(an) ~ 1`)
                mouth_dip = 0.105 * (max(0.0, math.cos(an)) ** 2.6)
                f_top_ang = (f_lip_top + 0.065) - mouth_dip
                f_bot_ang = -0.18 - 0.045 * (max(0.0, math.cos(an)) ** 1.6)
                f_cur = f_top_ang * (1.0 - vf) + f_bot_ang * vf
                c_ax = a_mid + up * (f_cur * h_sp)
                # Boxed beard volume: full square jaw & forward chin projection
                box_pad = 0.014 + 0.016 * math.sin(math.pi * min(1.0, vf * 1.15)) * (0.65 + 0.35 * abs(math.cos(an)))
                pt_b = _outside_in_head_pt(c_ax, d_h, box_pad)
                if vf > 0.55:
                    pt_b = pt_b - up * (0.018 * (vf - 0.55))
                Q_bd[ri, cj] = pt_b
        beard_mass = _solidify_keep_fabric(
            f"egu_{s}_boxed_beard",
            Q_bd,
            p_hair,
            ref_origin=a_mid,
            thick=0.016,
            rim_lip=0.004,
            rigid_joint="Head",
        )
        head_parts.append(beard_mass)

        # Prominent dark-espresso mustache arching across upper lip into cheek beard + soul-patch!
        c_lip = a_mid + up * ((f_lip_top - 0.012) * h_sp)
        p_phil = _outside_in_head_pt(c_lip, fwd, 0.013)
        for sgn_m, tag_m in ((-1.0, "R"), (1.0, "L")):
            st_pts = [
                p_phil,
                _outside_in_head_pt(c_lip - up * 0.008, fwd * 0.92 + left * (sgn_m * 0.24), 0.015),
                _outside_in_head_pt(c_lip - up * 0.022, fwd * 0.78 + left * (sgn_m * 0.44), 0.017),
                _outside_in_head_pt(c_lip - up * 0.040, fwd * 0.64 + left * (sgn_m * 0.56), 0.016),
            ]
            st_p = horn(f"egu_{s}_mustache_{tag_m}", st_pts, 0.0145, 0.0095, p_hair, n=10, rows=8, rigid_joint="Head")
            st_p.no_conform = True
            head_parts.append(st_p)
    else:
        bun_f = blob(
            f"egu_{s}_nape_bun",
            _outside_in_head_pt(a_mid + up * (0.28 * h_sp), bk, 0.022),
            (0.042, 0.036, 0.042),
            p_hair, n=14, rows=6, rigid_joint="Head",
        )
        bun_f.no_conform = True
        head_parts.append(bun_f)

    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_veteran_scarf_collar",
            "Swept-Back Dark Hair & Veteran Boxed Beard",
            "head",
            head_parts,
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`egu_{s}_iziz_coat_lamellar`):
    #    Taupe brigandine vest + terracotta neck scarf + warm taupe quilted undersleeves + wide flared kimono-bell
    #    chapan sleeves + dark rust-brown rectangular woven-chevron `sode` + wide cream shawl lapels + 2 crossed daggers!
    brig_vest = torso_tube(
        f"egu_{s}_brig_vest",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.020,
        paint=p_brig,
        n=48,
        rows=20,
    )
    _tag_pbr(brig_vest, metallic=0.14, roughness=0.62)

    # Warm taupe quilted undersleeves extending cleanly to the wrists!
    under_slvs = lib.tapered_sleeves(f"egu_{s}_quilted_under", p_quilted, end="wrist", ease=0.016, ease_end=0.0078)

    # Wide flared kimono-bell chapan sleeves (`ease_end=0.086` + gravity drop!) with 3 black stripes & chevron frieze!
    bell_slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        p_cuff_end = ej + (hj - ej) * 0.64 + np.array([0.0, 0.0, -0.028])
        bs = limb_tube(
            f"egu_{s}_bell_slv_{side_nm[0]}",
            None, None, 0.038, p_coat_bell,
            n=28, rows=12, ease_end=0.086, start_back=0.052,
            path=[aj, ej + np.array([0.0, 0.0, -0.010]), p_cuff_end],
            bvh=core.BVH_A, rmax=0.175, role="sleeve", side=side_nm[0],
        )
        bell_slvs.append(bs)
    lib.pre_expand_trunk_for_sleeves(brig_vest, under_slvs + bell_slvs)

    # Terracotta neck scarf (`#9e4c32`) coiled warmly inside the open chapan collar!
    terra_scarf = lib.proud_collar_shawl(f"egu_{s}_terra_scarf", 0.098, p_scarf, [brig_vest], drop=0.068, clearance=0.010)
    terra_scarf.P[:, :, 2] += 0.014

    # Open-front heavy cream-ivory wool chapan overcoat body (`-138 .. +138 deg` leaving front brigandine vest open!)
    R_ct, C_ct = 14, 32
    Q_ct = np.zeros((R_ct, C_ct, 3), dtype=np.float64)
    angs_ct = np.linspace(math.radians(-136.0), math.radians(136.0), C_ct)
    t_surf = lib.dense_surface_pts([brig_vest])
    for ri in range(R_ct):
        vf = ri / float(R_ct - 1)
        zz = (core.TOP - 0.018) * (1.0 - vf) + (core.WAIST - 0.046) * vf
        c_sp = spine_at(min(zz, core.TOP))
        zm = t_surf[np.abs(t_surf[:, 2] - zz) <= 0.025]
        for cj, an in enumerate(angs_ct):
            ux, uy = math.sin(an), math.cos(an)
            r_host = 0.148
            if len(zm):
                dv = zm[:, :2] - c_sp[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_host = float(dr[sec].max())
            Q_ct[ri, cj] = [c_sp[0] + ux * (r_host + 0.014), c_sp[1] + uy * (r_host + 0.014), zz]
    coat_shell = _solidify_keep_fabric(
        f"egu_{s}_chapan_shell",
        Q_ct,
        p_coat_plain,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0052,
        rim_lip=0.0022,
        role="band",
    )

    # Wide plush cream-ivory vertical shawl lapels framing the open front from neck to waist!
    fy_ch = float(t_surf[np.abs(t_surf[:, 2] - core.CHEST) <= 0.04, 1].min())
    lapels: List[Part] = []
    for sx_lp, tag_lp in ((-1.0, "R"), (1.0, "L")):
        lp_pts = [
            [sx_lp * 0.068, 0.010, core.TOP - 0.010],
            [sx_lp * 0.078, fy_ch - 0.016, core.SHOULDER - 0.010],
            [sx_lp * 0.082, fy_ch - 0.022, core.CHEST - 0.015],
            [sx_lp * 0.084, fy_ch - 0.020, core.WAIST - 0.038],
        ]
        lapels.append(_strip(f"egu_{s}_shawl_lapel_{tag_lp}", lp_pts, [0.056, 0.068, 0.072, 0.070], [0.0, -1.0, 0.0], p_coat_plain, thick=0.0085))
        # Dark rust-brown woven shoulder-trim flanking the lapels
        sh_trim = [
            [sx_lp * 0.095, 0.005, core.TOP - 0.014],
            [sx_lp * 0.135, fy_ch * 0.55, core.SHOULDER + 0.008],
            [sx_lp * 0.155, fy_ch - 0.010, core.CHEST + 0.035],
        ]
        lapels.append(_strip(f"egu_{s}_sh_trim_{tag_lp}", sh_trim, [0.038, 0.044, 0.032], [sx_lp * 0.3, -0.8, 0.4], p_sode, thick=0.006))

    # Dark rust-brown rectangular woven-chevron shoulder `sode` flaps (`#6e3b28`) hanging cleanly over upper arms!
    sode_parts: List[Part] = []
    for side_nm, sx_sd in ((L, 1.0), (R, -1.0)):
        aj_s, ej_s = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        u_arm = (ej_s - aj_s) / max(float(np.linalg.norm(ej_s - aj_s)), 1e-8)
        out_sd = np.array([sx_sd * 0.86, -0.10, 0.50], dtype=np.float64)
        out_sd /= float(np.linalg.norm(out_sd))
        fwd_sd = np.cross(u_arm, out_sd)
        fwd_sd /= max(float(np.linalg.norm(fwd_sd)), 1e-8)
        R_sd, C_sd = 7, 7
        Q_sd = np.zeros((R_sd, C_sd, 3), dtype=np.float64)
        for ri in range(R_sd):
            vf = ri / float(R_sd - 1)
            p_ax = aj_s + u_arm * (-0.015 + 0.175 * vf)
            lame_step = 0.003 * (ri % 2)
            for cj in range(C_sd):
                uf = (cj / float(C_sd - 1)) * 2.0 - 1.0
                # Slightly arched rectangular sode shield (`width ~ 0.135m`, `height ~ 0.19m`)
                curve_in = -0.014 * (uf * uf)
                Q_sd[ri, cj] = p_ax + out_sd * (0.074 + lame_step + curve_in) + fwd_sd * (uf * 0.068)
        sd_pt = _solidify_keep_fabric(
            f"egu_{s}_rect_sode_{side_nm[0]}",
            Q_sd,
            p_sode,
            ref_origin=aj_s,
            thick=0.0056,
            rim_lip=0.0022,
            role="sleeve",
        )
        sd_pt.side = side_nm[0]
        sode_parts.append(sd_pt)

    # Wide dark rust-brown chevron-woven waist sash + 2 prominent crossed bronze-pommel daggers + right-lapel leather ties!
    sash = lib.proud_waist_belt(f"egu_{s}_chevron_sash", core.WAIST - 0.038, core.WAIST + 0.042, p_sash, [brig_vest])
    fy_s = float(sash.P[:, :, 1].min())

    daggers: List[Part] = []
    # Crossed daggers tucked boldly into the waist sash (primary long dagger + angled companion dagger!)
    for k_d, (p0_d, p1_d, p2_d) in enumerate((
        (
            np.array([-0.045, fy_s - 0.006, core.WAIST + 0.008]),
            np.array([0.025, fy_s - 0.016, core.WAIST + 0.098]),
            np.array([0.072, fy_s - 0.024, core.WAIST + 0.168]),
        ),
        (
            np.array([0.042, fy_s - 0.007, core.WAIST + 0.006]),
            np.array([-0.012, fy_s - 0.018, core.WAIST + 0.082]),
            np.array([-0.048, fy_s - 0.025, core.WAIST + 0.138]),
        ),
    )):
        dg_scab = lib.capped_tube(f"egu_{s}_dagger_scab_{k_d}", [p0_d, p1_d], 0.014, 0.016, p_strap, n=10)
        dg_guard = rosette(f"egu_{s}_dagger_grd_{k_d}", p1_d, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_brass, n=8, thick=0.008)
        dg_hilt = lib.capped_tube(f"egu_{s}_dagger_hilt_{k_d}", [p1_d, p2_d], 0.012, 0.013, p_strap, n=10)
        dg_pom = blob(f"egu_{s}_dagger_pom_{k_d}", p2_d, (0.016, 0.014, 0.016), p_brass, n=10, rows=5, role="band")
        for dp in (dg_scab, dg_guard, dg_hilt, dg_pom):
            dp.role = "band"
            dp.no_conform = True
        daggers.extend([dg_scab, dg_guard, dg_hilt, dg_pom])

    # Twin brown leather tie-straps hanging from his right front lapel (-X)!
    lapel_ties: List[Part] = []
    for kt_i, (dx_t, dz_bot) in enumerate(((-0.088, core.WAIST - 0.035), (-0.104, core.WAIST + 0.015))):
        lapel_ties.append(
            _strip(
                f"egu_{s}_lapel_tie_{kt_i}",
                [
                    [-0.086, fy_ch - 0.026, core.CHEST - 0.045],
                    [dx_t, fy_s - 0.020, core.WAIST + 0.045],
                    [dx_t - 0.006, fy_s - 0.022, dz_bot],
                ],
                [0.014, 0.016, 0.013],
                [0.0, -1.0, 0.0],
                p_scarf,
                thick=0.0045,
            )
        )

    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_iziz_coat_lamellar",
            "Cream-Ivory Chapan Overcoat, Woven Sode, Brigandine Vest & Crossed Sash Daggers",
            "torso",
            [brig_vest, *under_slvs, *bell_slvs, terra_scarf, coat_shell, *lapels, *sode_parts, sash, *daggers, *lapel_ties],
        )
    )

    # 3. GLOVES (`egu_{s}_quilted_cuffs`): Warm taupe quilted inner wrist cuffs!
    glv_cuffs: List[Part] = []
    for side_nm in (L, R):
        cf = sleeve(f"egu_{s}_gamb_cuff_{side_nm[0]}", side_nm, p_quilted, f0=0.56, f1=0.95, ease=0.013, flare=0.003, rows=8, n=26)
        cf.role = "cuff"
        cf.side = side_nm[0]
        glv_cuffs.append(cf)
    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_quilted_cuffs",
            "Warm Taupe Quilted Chapan Inner Cuffs",
            "gloves",
            glv_cuffs,
        )
    )

    # 4. LEGS (`egu_{s}_iziz_coat_skirts`) & 5. FEET (`egu_{s}_strapped_russet_boots`):
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"egu_{s}_iziz_coat_skirts",
        f"egu_{s}_strapped_russet_boots",
        p_trouser,
        p_boot,
        p_boot,
        paint_cuff=p_boot,
        bag=0.032,
        boot_top=0.46,
    )
    brig_skirt = pf.forged_pteruges_skirt(
        f"egu_{s}_brig_skirt",
        p_brig,
        p_trouser,
        metal_trim_paint=p_strap,
        z_bot=core.KNEE - 0.01,
        n_straps=10,
        with_tassets=False,
    )
    for bs_p in brig_skirt:
        bs_p.paint = dict(p_brig)
        _tag_pbr(bs_p, metallic=0.10, roughness=0.64)

    # Knee-length open-front cream chapan coat-skirts (3 bold black stripes + grey chevron frieze at hem!)
    R_sk, C_sk = 13, 34
    Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
    angs_sk = np.linspace(math.radians(-146.0), math.radians(146.0), C_sk)
    leg_surf = lib.dense_surface_pts(tr_l + brig_skirt)
    for ri in range(R_sk):
        vf = ri / float(R_sk - 1)
        zz = (core.WAIST - 0.018) * (1.0 - vf) + (core.KNEE - 0.040) * vf
        zm = leg_surf[np.abs(leg_surf[:, 2] - zz) <= 0.030]
        for cj, an in enumerate(angs_sk):
            ux, uy = math.sin(an), math.cos(an)
            r_h = 0.156 + 0.052 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.015 + 0.020 * vf)
            Q_sk[ri, cj] = [ux * r_h, uy * r_h, zz]
    cream_skirt = _solidify_keep_fabric(
        f"egu_{s}_open_cream_skirt",
        Q_sk,
        p_coat_skirt,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0048,
        rim_lip=0.0020,
        role="drape",
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_iziz_coat_skirts",
            "Striped Cream Chapan Coat-Skirts, Taupe Brigandine Skirt & Bloused Trousers",
            "legs",
            tr_l + brig_skirt + [cream_skirt],
            legged=True,
        )
    )

    # Russet-tan leather cavalier boots (`#9c563c`) with 3 dark-brown horizontal buckled shin straps!
    boot_extras: List[Part] = []
    bt_surf = lib.dense_surface_pts(bt_f)
    for side_nm, sx_b in ((L, 1.0), (R, -1.0)):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        for ks, fs in enumerate((0.56, 0.70, 0.84)):
            p_sh = kj + (aj_k - kj) * fs
            st = limb_tube(
                f"egu_{s}_boot_strap_{side_nm[0]}_{ks}",
                None, None, 0.017, p_strap,
                n=22, rows=3, path=[p_sh + np.array([0.0, 0.0, 0.012]), p_sh - np.array([0.0, 0.0, 0.012])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            st.no_conform = True
            boot_extras.append(st)
            near_b = bt_surf[(np.sign(bt_surf[:, 0]) == sx_b) & (np.abs(bt_surf[:, 2] - p_sh[2]) <= 0.018)]
            fy_bk = float(near_b[:, 1].min()) - 0.006 if len(near_b) else (float(p_sh[1]) - 0.062)
            bk_p = rosette(
                f"egu_{s}_boot_bkl_{side_nm[0]}_{ks}",
                np.array([float(p_sh[0]) + sx_b * 0.010, fy_bk, float(p_sh[2])]),
                np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                0.015, p_brass, n=4, thick=0.008,
            )
            bk_p.role = "band"
            bk_p.no_conform = True
            boot_extras.append(bk_p)

    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_strapped_russet_boots",
            "Russet-Tan Cavalier Boots with Three Buckled Shin Straps",
            "feet",
            bt_f + boot_extras,
        )
    )
    return items


# ===========================================================================================================
# 4. CHARACTER 2: VIZELIA · IZIZ MIRROR-CUIRASS QUEST-GIVER (`izani.npc_vizelia_iziz`)
# ===========================================================================================================

def build_vizelia_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "izani"
    items: List[Dict[str, Any]] = []

    p_hair = P("viz_hair_dark", 0.07, fabric="cloth.gansey.sea_knit")
    p_jade = P("viz_turq_jade", 0.02, fabric="stone.ammolite.opalshell")
    p_terra_plain = P("viz_terracotta", 0.06, fabric="cloth.cotton.coarse")
    p_terra_batik = P(
        "viz_terracotta", 0.06,
        bands=[B("bottom", 0.0, 0.16, "viz_batik_border", "viz_batik_gold", "viz_terracotta", 0.13)],
        fabric="cloth.cotton.coarse",
    )
    p_plum_slv = P(
        "viz_plum_sleeve", 0.05,
        panels=[PN(0.02, 0.98, "viz_plum_quilted", "viz_wrap_dark", "viz_plum_sleeve", 0.16)],
        fabric="cloth.quilted.channel",
    )
    p_scale = P("viz_scale_dark", 0.05, fabric="armor.scale.squamata")
    p_mirror = P(
        "viz_mirror_brass", 0.03,
        bands=[B("bottom", 0.0, 0.05, "izp_gilt", "viz_brass_deep", "viz_mirror_brass", 0.12)],
        fabric="metal.brass",
    )
    p_brass_lame = P("viz_mirror_brass", 0.04, fabric="armor.lamellar.bronze")
    p_sash = P(
        "viz_terracotta", 0.06,
        panels=[PN(0.02, 0.98, "viz_corded_sash", "viz_batik_gold", "viz_terracotta", 0.14)],
        fabric="cloth.weave.twill",
    )
    p_bracer = P("viz_bracer_brown", 0.06, fabric="leather.cuir_bouilli")
    p_wrap = P("viz_wrap_dark", 0.06, fabric="leather.cuir_bouilli")
    p_plum_pants = P("viz_plum_trouser", 0.07, fabric="cloth.wool")
    p_hand = P("viz_hand_wrap", 0.06, fabric="cloth.cotton.muslin")
    p_scabbard = P("viz_scabbard_russet", 0.05, fabric="leather.polished")
    p_boot = P("viz_boot_russet", 0.05, fabric="leather.polished")

    # 1. HEAD (`viz_{s}_jade_hoop_earrings`, `covers_hair=True`):
    #    Sleek tightly pulled-back dark-brown braided crown & coiled rear bun + twin carved turquoise/jade ring earrings!
    a, b, up, bk, left, _, _, f_brow, _, _ = head_landmarks_exact()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]

    sleek_crown = pf.forged_skull_bowl(
        f"viz_{s}_pulled_braid_cap",
        p_hair,
        f_brow=max(float(f_brow) + 0.12, 0.74),
        f_low=-0.06,
        high=1.09,
        ease=0.009,
    )
    sleek_crown.paint = dict(p_hair)
    h_parts: List[Part] = [sleek_crown]

    # Tightly braided longitudinal plaits sweeping straight back from hairline into a neat coiled rear bun!
    for u_x in (-0.52, -0.18, 0.18, 0.52):
        plait_pts = [
            _outside_in_head_pt(a_mid + up * (0.76 * h_sp), fwd * 0.72 + left * u_x + up * 0.45, 0.011),
            _outside_in_head_pt(a_mid + up * (0.88 * h_sp), left * (u_x * 0.85) + up * 0.90, 0.013),
            _outside_in_head_pt(a_mid + up * (0.62 * h_sp), bk * 0.82 + left * (u_x * 0.65) + up * 0.35, 0.013),
            _outside_in_head_pt(a_mid + up * (0.34 * h_sp), bk * 0.96 + left * (u_x * 0.35), 0.014),
        ]
        pl = horn(f"viz_{s}_crown_plait_{int(u_x*100)}", plait_pts, 0.0105, 0.009, p_hair, n=8, rows=8, rigid_joint="Head")
        pl.no_conform = True
        h_parts.append(pl)

    rear_bun = blob(
        f"viz_{s}_braided_bun",
        _outside_in_head_pt(a_mid + up * (0.36 * h_sp), bk, 0.026),
        (0.052, 0.044, 0.052),
        p_hair, n=16, rows=7, rigid_joint="Head",
    )
    rear_bun.no_conform = True
    h_parts.append(rear_bun)

    # Twin carved turquoise/jade ring earrings (`#4aa89b`) on both ears + upper helix studs!
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        q_lobe = a_mid + up * (0.33 * h_sp) + left * (sgn * 0.095) + fwd * 0.006
        ear_pt = head_v[int(np.argmin(np.linalg.norm(head_v - q_lobe[None, :], axis=1)))].copy()
        c_hp = ear_pt - up * 0.014 + left * (sgn * 0.006)
        hoop_pts = [
            c_hp + up * (0.0155 * math.cos(2.0 * math.pi * kh / 14.0)) + fwd * (0.0145 * math.sin(2.0 * math.pi * kh / 14.0))
            for kh in range(15)
        ]
        hoop = horn(f"viz_{s}_turq_hoop_{tag}", hoop_pts, 0.0048, 0.0048, p_jade, n=10, rows=15, rigid_joint="Head")
        hoop.no_conform = True
        h_parts.append(hoop)
        for kc, du in enumerate((0.016, 0.028)):
            cf_e = rosette(
                f"viz_{s}_ear_stud_{tag}_{kc}",
                ear_pt + up * du + left * (sgn * 0.006) - fwd * 0.005,
                left * sgn, fwd, 0.0058, p_jade if kc == 0 else p_mirror, n=8, thick=0.004, rigid_joint="Head",
            )
            cf_e.no_conform = True
            h_parts.append(cf_e)

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_jade_hoop_earrings",
            "Sleek Braided Crown Bun & Carved Turquoise-Jade Ring Earrings",
            "head",
            h_parts,
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`viz_{s}_char_aina_mirror_panoply`):
    #    Terracotta tunic + wide muted plum-slate laminated short oversleeves + dark scale/maille shoulder yoke
    #    + rectangular pale-brass chest/back frame + ribbed leather shoulder straps + LARGE CIRCULAR PALE-BRASS MIRROR DISC!
    tunic = torso_tube(
        f"viz_{s}_terra_tunic",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.019,
        paint=p_terra_plain,
        n=48,
        rows=20,
    )
    under_slvs = lib.tapered_sleeves(f"viz_{s}_terra_slv", p_terra_plain, end="wrist", ease=0.015, ease_end=0.0076)

    # Wide muted plum-slate laminated/quilted short oversleeves (`#6c5864`) flaring cleanly to the elbow!
    plum_overslvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        ov = limb_tube(
            f"viz_{s}_plum_ovslv_{side_nm[0]}",
            None, None, 0.028, p_plum_slv,
            n=26, rows=9, ease_end=0.048, start_back=0.048,
            path=[aj, aj + (ej - aj) * 0.96],
            bvh=core.BVH_A, rmax=0.148, role="sleeve", side=side_nm[0],
        )
        plum_overslvs.append(ov)
    lib.pre_expand_trunk_for_sleeves(tunic, under_slvs + plum_overslvs)

    # Dark scale/maille shoulder & upper-chest harness yoke!
    scale_yoke = lib.proud_collar_shawl(f"viz_{s}_scale_yoke", 0.118, p_scale, [tunic], drop=0.098, clearance=0.009)
    _tag_pbr(scale_yoke, metallic=0.78, roughness=0.38)

    # Rectangular pale-brass chest & back frame (narrower than mirror disc horizontally so the circular mirror dominates!)
    t_dense = lib.dense_surface_pts([tunic])
    fy_chest = float(t_dense[np.abs(t_dense[:, 2] - core.CHEST) <= 0.045, 1].min())
    R_bp, C_bp = 9, 9
    Q_bp = np.zeros((R_bp, C_bp, 3), dtype=np.float64)
    for ri in range(R_bp):
        vf = ri / float(R_bp - 1)
        zz = (core.SHOULDER + 0.008) * (1.0 - vf) + (core.WAIST + 0.042) * vf
        for cj in range(C_bp):
            uf = (cj / float(C_bp - 1)) * 2.0 - 1.0
            xx = uf * 0.072
            arch_y = fy_chest - 0.008 + 0.012 * (uf * uf) + 0.006 * vf
            Q_bp[ri, cj] = [xx, arch_y, zz]
    brass_frame = _solidify_keep_fabric(
        f"viz_{s}_brass_frame",
        Q_bp,
        p_brass_lame,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0042,
        rim_lip=0.0018,
        role="band",
    )
    _tag_pbr(brass_frame, metallic=0.88, roughness=0.28)

    # Ribbed dark-brown leather shoulder harness straps (`#633d28`) flanking the mirror cuirass!
    harness_parts: List[Part] = []
    for sx_h, tag_h in ((-1.0, "R"), (1.0, "L")):
        st_pts = [
            [sx_h * 0.088, 0.022, core.TOP - 0.016],
            [sx_h * 0.092, fy_chest - 0.012, core.SHOULDER - 0.012],
            [sx_h * 0.094, fy_chest - 0.016, core.CHEST - 0.010],
            [sx_h * 0.088, fy_chest - 0.014, core.WAIST + 0.042],
        ]
        harness_parts.append(_strip(f"viz_{s}_ribbed_harness_{tag_h}", st_pts, [0.036, 0.038, 0.036, 0.032], [0.0, -1.0, 0.0], p_bracer, thick=0.0065))

    # ICONIC LARGE CIRCULAR PALE-BRASS MIRROR-DISC CUIRASS (`char-aina` / `krug`, `r = 0.106 m`, `metal=0.88, rough=0.26`)!
    mirror_disc = _sculpt_mirror_disc(
        f"viz_{s}_char_aina_mirror_disc",
        np.array([0.0, fy_chest - 0.018, core.CHEST - 0.008], dtype=np.float64),
        0.106,
        p_mirror,
    )
    _tag_pbr(mirror_disc, metallic=0.88, roughness=0.26)

    # Multi-corded rust-and-ochre waist sash!
    sash_v = lib.proud_waist_belt(f"viz_{s}_multi_cord_sash", core.WAIST - 0.036, core.WAIST + 0.044, p_sash, [tunic, brass_frame])

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_char_aina_mirror_panoply",
            "Large Circular Pale-Brass Mirror-Disc Cuirass, Plum Laminated Oversleeves & Terracotta Tunic",
            "torso",
            [tunic, *under_slvs, *plum_overslvs, scale_yoke, brass_frame, *harness_parts, mirror_disc, sash_v],
        )
    )

    # 3. GLOVES (`viz_{s}_studded_bracers_wraps`):
    #    Studded dark-brown leather forearm bracers (`#633d28`) with gleaming pale-brass rivets over cream/grey hand-wraps!
    glv_v = list(full_gloves(f"viz_{s}_wraps", p_bracer, p_hand, finger_paint=p_hand, f0=0.26, ease=0.014, knuckle_paint=p_hand, ring_paint=p_mirror))
    for side_nm, sx_g in ((L, 1.0), (R, -1.0)):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        for kr, fr in enumerate((0.36, 0.52, 0.68, 0.82)):
            pr_v = ej + (hj - ej) * fr
            stud = rosette(
                f"viz_{s}_bracer_stud_{side_nm[0]}_{kr}",
                pr_v + np.array([sx_g * 0.038, -0.018, 0.0]),
                np.array([sx_g, -0.45, 0.0]), np.array([0.0, 0.0, 1.0]),
                0.0085, p_mirror, n=8, thick=0.006,
            )
            stud.role = "cuff"
            stud.side = side_nm[0]
            stud.no_conform = True
            _tag_pbr(stud, metallic=0.88, roughness=0.26)
            glv_v.append(stud)
    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_studded_bracers_wraps",
            "Brass-Studded Dark-Brown Leather Bracers & Cream Hand-Wraps",
            "gloves",
            glv_v,
        )
    )

    # 4. LEGS (`viz_{s}_brass_apron_terracotta_skirt`) & 5. FEET (`viz_{s}_cross_wrapped_boots`):
    #    4-lame pale-brass front apron + asymmetric batik-bordered terracotta wrap-skirt + bloused plum trousers + LEFT-HIP SCABBARD!
    tr_v, bt_v = lib.tucked_trousers_and_boots(
        f"viz_{s}_brass_apron_terracotta_skirt",
        f"viz_{s}_cross_wrapped_boots",
        p_plum_pants,
        p_boot,
        p_wrap,
        paint_cuff=p_wrap,
        bag=0.042,
        boot_top=0.44,
    )
    # Asymmetric terracotta wrap-skirt sweeping diagonally down to her left shin (+X) with ochre-gold spiral/diamond batik border!
    R_vs, C_vs = 15, 40
    Q_vs = np.zeros((R_vs, C_vs, 3), dtype=np.float64)
    angs_vs = np.linspace(0.0, 2.0 * math.pi, C_vs, endpoint=False)
    tr_surf = lib.dense_surface_pts(tr_v)
    for ri in range(R_vs):
        vf = ri / float(R_vs - 1)
        for cj, an in enumerate(angs_vs):
            ux, uy = math.sin(an), math.cos(an)
            # Sweeps from right mid-thigh (-X: KNEE + 0.08) diagonally down to left mid-shin (+X: ANKLE + 0.14)!
            z_hem_ang = (core.KNEE - 0.04) - 0.125 * ux
            zz = (core.WAIST - 0.016) * (1.0 - vf) + z_hem_ang * vf
            zm = tr_surf[np.abs(tr_surf[:, 2] - zz) <= 0.032]
            r_h = 0.152 + 0.056 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.015 + 0.022 * vf)
            Q_vs[ri, cj] = [ux * r_h, uy * r_h, zz]
    asym_skirt = Part(f"viz_{s}_asym_terra_skirt", Q_vs, True, ["body"] * R_vs, p_terra_batik, role="drape")
    asym_skirt.no_conform = True

    # 4-lame rectangular pale-brass laminar front apron/tasset (`#d8c682`) suspended below waist belt!
    apron_lames: List[Part] = []
    z_ap_top = core.WAIST - 0.016
    z_ap_bot = core.KNEE + 0.025
    for kl in range(4):
        z0_l = z_ap_top - (z_ap_top - z_ap_bot) * (kl / 4.0)
        z1_l = z_ap_top - (z_ap_top - z_ap_bot) * ((kl + 1.06) / 4.0)
        Q_lm = np.zeros((4, 9, 3), dtype=np.float64)
        for ri in range(4):
            vf_l = ri / 3.0
            zz_l = z0_l * (1.0 - vf_l) + z1_l * vf_l
            for cj in range(9):
                uf = (cj / 8.0) * 2.0 - 1.0
                xx = uf * (0.088 - 0.002 * kl)
                pa, _ = lib.anchor_on_part([asym_skirt], [xx, -0.24, zz_l], sink=-0.011 - 0.0025 * kl)
                Q_lm[ri, cj] = [xx, float(pa[1]), zz_l]
        lm_pt = _solidify_keep_fabric(
            f"viz_{s}_brass_lame_{kl}",
            Q_lm,
            p_brass_lame,
            ref_origin=np.array([0.0, 0.0, core.CROTCH]),
            thick=0.0044,
            rim_lip=0.0018,
            role="drape",
        )
        _tag_pbr(lm_pt, metallic=0.88, roughness=0.28)
        apron_lames.append(lm_pt)

    # Diagonal leather suspension sword-belt + hanging leather belt-tongue with brass ring!
    diag_belt = lib.proud_waist_belt(f"viz_{s}_sword_belt", core.WAIST - 0.055, core.WAIST - 0.012, p_bracer, [asym_skirt], sacral_arch=0.028)
    fy_ap = float(apron_lames[0].P[:, :, 1].min())
    belt_tongue = _strip(
        f"viz_{s}_belt_tongue",
        [
            [-0.032, fy_ap - 0.008, core.WAIST - 0.022],
            [-0.036, fy_ap - 0.012, core.CROTCH - 0.035],
            [-0.034, fy_ap - 0.014, core.KNEE + 0.005],
        ],
        [0.020, 0.018, 0.015],
        [0.0, -1.0, 0.0],
        p_bracer,
        role="drape",
    )

    # Sculpted wide cross-strapped russet leather shamshir scabbard mounted on her LEFT HIP (+X, Concept 1 Right!)
    scab_spine = [
        [0.148, -0.105, core.WAIST + 0.022],
        [0.182, -0.048, core.CROTCH + 0.015],
        [0.218,  0.022, core.KNEE + 0.045],
        [0.252,  0.095, core.KNEE - 0.115],
    ]
    hip_scab = _strip(
        f"viz_{s}_hip_shamshir_scabbard",
        scab_spine,
        [0.054, 0.062, 0.058, 0.038],
        [0.88, -0.45, 0.12],
        p_scabbard,
        role="drape",
        thick=0.020,
    )
    scab_xstraps: List[Part] = [hip_scab]
    for ks_c, t_sc in enumerate((0.18, 0.46, 0.74)):
        idx_f = t_sc * 3.0
        i0 = min(2, int(idx_f))
        fr = idx_f - i0
        p_c = (1.0 - fr) * np.asarray(scab_spine[i0]) + fr * np.asarray(scab_spine[i0 + 1])
        band_pt = rosette(
            f"viz_{s}_scab_band_{ks_c}",
            p_c + np.array([0.008, -0.004, 0.0]),
            np.array([0.88, -0.45, 0.0]),
            np.array([0.0, 0.0, 1.0]),
            0.030, p_wrap if ks_c > 0 else p_mirror, n=8, thick=0.016,
        )
        band_pt.role = "drape"
        band_pt.no_conform = True
        if ks_c == 0:
            _tag_pbr(band_pt, metallic=0.88, roughness=0.26)
        scab_xstraps.append(band_pt)

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_brass_apron_terracotta_skirt",
            "Four-Lame Pale-Brass Apron, Batik Terracotta Wrap-Skirt & Hip Shamshir Scabbard",
            "legs",
            tr_v + [asym_skirt, *apron_lames, diag_belt, belt_tongue, *scab_xstraps],
            legged=True,
        )
    )

    # Crisscross dark-brown leather shin-wraps above pointed russet-tan leather ankle boots!
    wrap_rings: List[Part] = []
    for side_nm in (L, R):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        for kw, fw in enumerate((0.50, 0.60, 0.70, 0.80)):
            pw = kj + (aj_k - kj) * fw
            tilt_z = 0.018 if (kw % 2 == 0) else -0.018
            wr = limb_tube(
                f"viz_{s}_xwrap_{side_nm[0]}_{kw}",
                None, None, 0.015, p_wrap,
                n=22, rows=3,
                path=[pw + np.array([0.0, 0.012, 0.014 + tilt_z]), pw - np.array([0.0, 0.012, 0.014 - tilt_z])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            wr.no_conform = True
            wrap_rings.append(wr)
    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_cross_wrapped_boots",
            "Crisscross Dark-Brown Leather Shin-Wraps & Pointed Russet-Tan Ankle Boots",
            "feet",
            bt_v + wrap_rings,
        )
    )
    return items


# ===========================================================================================================
# 5. CHARACTER 3: HENRIX · GAULISH-TALOVOLCI LONGBOWMAN (`talovolci.pc_henrix_talovolci`)
# ===========================================================================================================

def build_henrix_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "talovolci"
    items: List[Dict[str, Any]] = []

    p_cap = P("hnx_cap_dark", 0.08, fabric="fur.sable.sheared")
    p_hair_silv = P("hnx_silver_hair", 0.07, fabric="fur.wolf")
    p_gold = P("hnx_torc_gold", 0.03, fabric="metal.gold")
    p_feather = P(
        "hnx_fleece_cream", 0.06,
        panels=[PN(0.02, 0.98, "hnx_hawk_feather", "hnx_pouch_brown", "hnx_fleece_cream", 0.24)],
        fabric="plumage.feathers.raptor",
    )
    p_tunic_plain = P("hnx_tunic_indigo", 0.06, fabric="cloth.wool.fulled")
    p_bell_slv = P(
        "hnx_tunic_indigo", 0.06,
        bands=[B("bottom", 0.0, 0.15, "hnx_gaul_triangles", "hnx_tri_gold", "hnx_tunic_indigo", 0.065)],
        fabric="cloth.wool.fulled",
    )
    p_skirt_indigo = P(
        "hnx_tunic_indigo", 0.06,
        bands=[B("bottom", 0.0, 0.11, "hnx_gaul_triangles", "hnx_tri_gold", "hnx_tunic_indigo", 0.065)],
        fabric="cloth.wool.fulled",
    )
    p_scarf = P(
        "hnx_scarf_slate", 0.07,
        panels=[PN(0.02, 0.98, "hnx_scarf_stripe", "hnx_scarf_sky", "hnx_scarf_slate", 0.18)],
        fabric="cloth.wool",
    )
    p_vest = P("hnx_vest_leather", 0.06, fabric="leather.buckskin")
    p_fleece = P("hnx_fleece_cream", 0.09, fabric="fur.short")
    p_under = P("hnx_under_taupe", 0.07, fabric="cloth.wool")
    p_crimson = P("hnx_crimson_cord", 0.05, fabric="leather.cuir_bouilli")
    p_braccae = P(
        "hnx_braccae_oat", 0.07,
        panels=[PN(0.02, 0.98, "tlp_tartan", "hnx_braccae_plaid", "hnx_braccae_oat", 0.16)],
        fabric="cloth.wool",
    )
    p_quiver = P("hnx_quiver_tan", 0.05, fabric="leather.cuir_bouilli")
    p_pouch = P("hnx_pouch_brown", 0.06, fabric="leather.buckskin")
    p_boot = P("hnx_boot_tan", 0.06, fabric="leather.buckskin")
    p_fletch = P("hnx_fletch_ochre", 0.06, fabric="plumage.feathers.raptor")
    p_iron = P("hnx_axe_iron", 0.04, fabric="metal.steel.hammered")

    # 1. HEAD (`hnx_{s}_gaulish_fur_cap_mustache`, `covers_hair=True`):
    #    Dark wool/fur Gaulish hunter's cap + golden Celtic penannular brooch + 35° hawk feather + thick upturned handlebar mustache!
    a, b, up, bk, left, f_nose, _, f_brow, _, _ = head_landmarks_exact()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    cap_bowl = pf.forged_skull_bowl(
        f"hnx_{s}_fur_bowl",
        p_cap,
        f_brow=max(float(f_brow) + 0.06, 0.66),
        f_low=-0.04,
        high=1.18,
        ease=0.022,
    )
    cap_bowl.paint = dict(p_cap)
    _tag_pbr(cap_bowl, fur="plush")
    fur_cuff = crown_band(f"hnx_{s}_fur_rim", p_cap, f0=0.62, f1=0.84, ease=0.026, flare=0.015, rows=6, n=38)
    fur_cuff.no_conform = True
    _tag_pbr(fur_cuff, fur="plush")

    # Golden Celtic penannular ring/brooch on left side of cap + large barred hawk/eagle feather sweeping back at 35°!
    brooch_c = a_mid + up * (0.76 * h_sp) + left * 0.100 + bk * 0.015
    brooch = rosette(f"hnx_{s}_celtic_brooch", brooch_c, left * 0.88 + up * 0.32, fwd, 0.025, p_gold, n=14, thick=0.009, rigid_joint="Head")
    brooch.no_conform = True
    _tag_pbr(brooch, metallic=0.94, roughness=0.22)

    # 35-degree backward/upward raptor feather (`cos 35° = 0.819` bk, `sin 35° = 0.574` up)
    feather_dir = bk * 0.819 + up * 0.574 + left * 0.08
    feather_dir /= float(np.linalg.norm(feather_dir))
    feather = _strip(
        f"hnx_{s}_hawk_feather",
        [
            brooch_c + up * 0.006,
            brooch_c + feather_dir * 0.085,
            brooch_c + feather_dir * 0.175 + bk * 0.012,
            brooch_c + feather_dir * 0.255 + bk * 0.024,
        ],
        [0.014, 0.052, 0.058, 0.020],
        left * 0.88 - fwd * 0.30,
        p_feather,
        rigid_joint="Head",
        thick=0.0036,
    )

    # Silver-grey temple hair tufts peeking beneath cap!
    hair_peeks: List[Part] = []
    brow_tuft = _strip(
        f"hnx_{s}_brow_tuft",
        [
            _outside_in_head_pt(a_mid + up * (0.64 * h_sp), fwd * 0.90 + left * 0.26, 0.013),
            _outside_in_head_pt(a_mid + up * (0.61 * h_sp), fwd * 0.96 + left * 0.06, 0.014),
            _outside_in_head_pt(a_mid + up * (0.59 * h_sp), fwd * 0.98 - left * 0.14, 0.014),
        ],
        [0.020, 0.024, 0.014],
        fwd,
        p_hair_silv,
        rigid_joint="Head",
    )
    hair_peeks.append(brow_tuft)
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        temple_lock = _strip(
            f"hnx_{s}_temple_hair_{tag_t}",
            [
                _outside_in_head_pt(a_mid + up * (0.54 * h_sp), left * (sgn_t * 0.85) + fwd * 0.32, 0.012),
                _outside_in_head_pt(a_mid + up * (0.34 * h_sp), left * (sgn_t * 0.88) + bk * 0.22, 0.014),
                _outside_in_head_pt(a_mid + up * (0.12 * h_sp), bk * 0.78 + left * (sgn_t * 0.56), 0.016),
            ],
            [0.028, 0.032, 0.024],
            left * sgn_t + bk * 0.35,
            p_hair_silv,
            rigid_joint="Head",
        )
        hair_peeks.append(temple_lock)

    # Magnificent, thick, upturned silver-grey Gaulish handlebar mustache (`s == 'm'`)!
    stache_parts: List[Part] = []
    if s == "m":
        f_lip = float(f_nose) - 0.052
        c_lip = a_mid + up * (f_lip * h_sp)
        p_mid_st = _outside_in_head_pt(c_lip, fwd, 0.014)
        for sgn_m, tag_m in ((-1.0, "R"), (1.0, "L")):
            m_pts = [
                p_mid_st,
                _outside_in_head_pt(c_lip - up * 0.006, fwd * 0.92 + left * (sgn_m * 0.25), 0.017),
                _outside_in_head_pt(c_lip - up * 0.018, fwd * 0.80 + left * (sgn_m * 0.50), 0.022),
                _outside_in_head_pt(c_lip - up * 0.008, fwd * 0.68 + left * (sgn_m * 0.68), 0.028),
                _outside_in_head_pt(c_lip + up * 0.016, fwd * 0.60 + left * (sgn_m * 0.78), 0.032),
            ]
            st_pt = horn(
                f"hnx_{s}_gaul_stache_{tag_m}",
                m_pts, 0.0165, 0.0055, p_hair_silv, n=12, rows=10, rigid_joint="Head",
            )
            st_pt.no_conform = True
            stache_parts.append(st_pt)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_fur_cap_mustache",
            "Dark Wool-Fur Gaulish Cap, Celtic Hawk-Feather Brooch & Handlebar Mustache",
            "head",
            [cap_bowl, fur_cuff, brooch, feather, *hair_peeks, *stache_parts],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`hnx_{s}_gaulish_torc_tartan_tunic`):
    #    Thick coiled slate/sky striped neck scarf + twisted golden Gaulish torc + slate-indigo wool tunic with wide
    #    triangle-patterned bell-sleeves over taupe-grey undersleeves + fleece-edged taupe leather jerkin/vest + twin Celtic brooches!
    tunic_h = torso_tube(
        f"hnx_{s}_indigo_tunic",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.019,
        paint=p_tunic_plain,
        n=48,
        rows=20,
    )
    under_slvs = lib.tapered_sleeves(f"hnx_{s}_taupe_slv", p_under, end="wrist", ease=0.015, ease_end=0.0076)

    # Wide flared elbow/mid-forearm bell-sleeves patterned with ochre-gold & pale-sky triangles + upper golden pennon badge!
    bell_slvs_h: List[Part] = []
    pennon_badges: List[Part] = []
    for side_nm, sx_sl in ((L, 1.0), (R, -1.0)):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        p_end_b = ej + (hj - ej) * 0.28 + np.array([0.0, 0.0, -0.024])
        ov = limb_tube(
            f"hnx_{s}_gaul_bell_{side_nm[0]}",
            None, None, 0.032, p_bell_slv,
            n=28, rows=10, ease_end=0.076, start_back=0.048,
            path=[aj, ej + np.array([0.0, 0.0, -0.008]), p_end_b],
            bvh=core.BVH_A, rmax=0.168, role="sleeve", side=side_nm[0],
        )
        bell_slvs_h.append(ov)
        # Golden Gaulish swallowtail pennon patch on upper outer sleeve (Concept 2!)
        p_mid_u = aj + (ej - aj) * 0.44 + np.array([sx_sl * 0.068, -0.015, 0.012])
        pennon_badges.append(
            _strip(
                f"hnx_{s}_slv_pennon_{side_nm[0]}",
                [p_mid_u + np.array([0.0, 0.0, 0.022]), p_mid_u, p_mid_u - np.array([0.0, 0.0, 0.022])],
                [0.028, 0.032, 0.022],
                [sx_sl, -0.25, 0.3],
                P("hnx_tri_gold", 0.06, fabric="cloth.wool"),
                role="sleeve",
                thick=0.004,
            )
        )
        pennon_badges[-1].side = side_nm[0]

    lib.pre_expand_trunk_for_sleeves(tunic_h, under_slvs + bell_slvs_h)

    # Taupe-brown shearling/fleece-edged leather jerkin/vest (`#7d6c64` with cream fleece trim `#e6dfc8`) layered over chest!
    R_vt, C_vt = 13, 34
    Q_vt = np.zeros((R_vt, C_vt, 3), dtype=np.float64)
    angs_vt = np.linspace(math.radians(-164.0), math.radians(164.0), C_vt)
    t_surf_h = lib.dense_surface_pts([tunic_h])
    for ri in range(R_vt):
        vf = ri / float(R_vt - 1)
        zz = (core.TOP - 0.020) * (1.0 - vf) + (core.WAIST - 0.038) * vf
        c_sp = spine_at(min(zz, core.TOP))
        zm = t_surf_h[np.abs(t_surf_h[:, 2] - zz) <= 0.024]
        # V-neck opening at upper front (`vf < 0.35`) narrowing to closed/overlapping front below sternum!
        ang_max = math.radians(136.0 + 36.0 * min(1.0, vf * 2.2))
        row_angs = np.linspace(-ang_max, ang_max, C_vt)
        for cj, an in enumerate(row_angs):
            ux, uy = math.sin(an), math.cos(an)
            r_host = 0.145
            if len(zm):
                dv = zm[:, :2] - c_sp[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_host = float(dr[sec].max())
            Q_vt[ri, cj] = [c_sp[0] + ux * (r_host + 0.012), c_sp[1] + uy * (r_host + 0.012), zz]
    leather_vest = _solidify_keep_fabric(
        f"hnx_{s}_leather_jerkin",
        Q_vt,
        p_vest,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0048,
        rim_lip=0.0020,
        role="band",
    )

    # Cream shearling/fleece trim (`#e6dfc8`) along the jerkin bottom hem, V-lapels & armhole edges!
    fleece_hem = torso_tube(f"hnx_{s}_fleece_hem", core.WAIST - 0.028, core.WAIST - 0.050, ease=0.036, paint=p_fleece, n=48, rows=4, role="band")
    fleece_hem.no_conform = True
    _tag_pbr(fleece_hem, fur="short")

    fy_ch_h = float(t_surf_h[np.abs(t_surf_h[:, 2] - core.CHEST) <= 0.04, 1].min())
    fleece_lapels: List[Part] = []
    for sx_fl, tag_fl in ((-1.0, "R"), (1.0, "L")):
        fl_pts = [
            [sx_fl * 0.072, 0.008, core.TOP - 0.016],
            [sx_fl * 0.056, fy_ch_h - 0.016, core.CHEST + 0.035],
            [sx_fl * 0.018, fy_ch_h - 0.020, core.CHEST - 0.030],
        ]
        fl_p = _strip(f"hnx_{s}_fleece_lapel_{tag_fl}", fl_pts, [0.024, 0.026, 0.022], [0.0, -1.0, 0.0], p_fleece, thick=0.009)
        _tag_pbr(fl_p, fur="short")
        fleece_lapels.append(fl_p)

        # Fleece armscye trim peeking around the shoulder cap
        aj_f = J(("Left" if sx_fl > 0 else "Right") + "Arm")
        arm_fl = _strip(
            f"hnx_{s}_fleece_arm_{tag_fl}",
            [
                [sx_fl * 0.128, 0.045, core.SHOULDER + 0.015],
                [float(aj_f[0]) * 0.92, float(aj_f[1]) + 0.055, core.CHEST + 0.020],
                [sx_fl * 0.138, -0.025, core.CHEST - 0.025],
            ],
            [0.024, 0.028, 0.024],
            [sx_fl * 0.7, 0.6, 0.0],
            p_fleece,
            thick=0.009,
        )
        _tag_pbr(arm_fl, fur="short")
        fleece_lapels.append(arm_fl)

    # Thick coiled slate-blue & sky-blue striped wool neck scarf + nape tail!
    scarf_lo = lib.proud_collar_shawl(f"hnx_{s}_scarf_coil_lo", 0.118, p_scarf, [tunic_h, leather_vest], drop=0.078, clearance=0.013)
    scarf_hi = lib.proud_collar_shawl(f"hnx_{s}_scarf_coil_hi", 0.098, p_scarf, [tunic_h, leather_vest], drop=0.046, clearance=0.018)
    scarf_hi.P[:, :, 2] += 0.026
    scarf_nape_tail = _strip(
        f"hnx_{s}_scarf_tail",
        [
            [0.058, 0.095, core.TOP - 0.005],
            [0.105, 0.128, core.SHOULDER - 0.015],
            [0.135, 0.142, core.CHEST + 0.025],
        ],
        [0.048, 0.056, 0.062],
        [0.3, 0.95, 0.0],
        p_scarf,
        thick=0.008,
    )

    # Twisted golden Gaulish buffer-terminal torc (`#ddb03c`, `metal=0.92`) peeking prominently at the front throat!
    z_torc = core.TOP - 0.032
    c_tc = spine_at(z_torc)
    torc_pts = []
    for kt in range(13):
        an_t = math.radians(-125.0 + 250.0 * kt / 12.0)
        ux, uy = math.sin(an_t), -math.cos(an_t)  # centered at front throat (-Y)!
        torc_pts.append([c_tc[0] + ux * 0.076, c_tc[1] + uy * 0.096 - 0.018, z_torc - 0.022 * math.cos(an_t * 0.6)])
    torc_arc = horn(f"hnx_{s}_gold_torc", torc_pts, 0.0095, 0.0095, p_gold, n=10, rows=13, role="band")
    torc_arc.no_conform = True
    term_l = blob(f"hnx_{s}_torc_term_l", np.asarray(torc_pts[-1]) + np.array([-0.018, -0.014, -0.008]), (0.015, 0.015, 0.015), p_gold, n=10, rows=5, role="band")
    term_r = blob(f"hnx_{s}_torc_term_r", np.asarray(torc_pts[0]) + np.array([0.018, -0.014, -0.008]), (0.015, 0.015, 0.015), p_gold, n=10, rows=5, role="band")
    for tp_g in (torc_arc, term_l, term_r):
        tp_g.no_conform = True
        _tag_pbr(tp_g, metallic=0.94, roughness=0.22)

    # Twin circular golden Celtic ring-brooches fastening the leather jerkin!
    cloak_rings: List[Part] = []
    for sx_r, tag_r in ((-1.0, "R"), (1.0, "L")):
        cr = rosette(
            f"hnx_{s}_celtic_ring_{tag_r}",
            np.array([sx_r * 0.056, fy_ch_h - 0.024, core.CHEST + 0.036]),
            np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
            0.021, p_gold, n=14, thick=0.008,
        )
        cr.role = "band"
        cr.no_conform = True
        _tag_pbr(cr, metallic=0.94, roughness=0.22)
        cloak_rings.append(cr)

    # Stitched brown leather belt + 4 sculpted Gaulish waist pouches!
    belt_h = lib.proud_waist_belt(f"hnx_{s}_pouch_belt", core.WAIST - 0.026, core.WAIST + 0.032, p_pouch, [tunic_h, leather_vest])
    pouches_h: List[Part] = []
    for kp, an_p in enumerate((math.radians(122.0), math.radians(88.0), math.radians(52.0), math.radians(-105.0))):
        ux_p, uy_p = math.sin(an_p), math.cos(an_p)
        pch = blob(
            f"hnx_{s}_belt_pouch_{kp}",
            np.array([ux_p * 0.168, uy_p * 0.138, core.WAIST - 0.024]),
            (0.030, 0.038, 0.048),
            p_pouch, n=12, rows=6, role="band",
        )
        pch.no_conform = True
        pouches_h.append(pch)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_torc_tartan_tunic",
            "Striped Scarf, Golden Torc, Fleece-Edged Leather Jerkin & Gaulish Bell-Sleeve Tunic",
            "torso",
            [
                tunic_h, *under_slvs, *bell_slvs_h, *pennon_badges, leather_vest, fleece_hem,
                *fleece_lapels, scarf_lo, scarf_hi, scarf_nape_tail, torc_arc, term_l, term_r,
                *cloak_rings, belt_h, *pouches_h,
            ],
        )
    )

    # 3. GLOVES (`hnx_{s}_archer_cuffs`): Taupe-grey wool undersleeve cuffs with crimson wrist-cords!
    glv_h: List[Part] = []
    for side_nm in (L, R):
        cf_t = sleeve(f"hnx_{s}_taupe_cuff_{side_nm[0]}", side_nm, p_under, f0=0.55, f1=0.92, ease=0.012, flare=0.004, rows=6, n=24)
        cf_t.role = "cuff"
        cf_t.side = side_nm[0]
        cf_r = sleeve(f"hnx_{s}_crimson_cord_{side_nm[0]}", side_nm, p_crimson, f0=0.80, f1=0.95, ease=0.015, flare=0.002, rows=4, n=24)
        cf_r.role = "cuff"
        cf_r.side = side_nm[0]
        glv_h.extend([cf_t, cf_r])
    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_archer_cuffs",
            "Taupe-Grey Fitted Undersleeve Cuffs & Crimson Archer Wrist-Cords",
            "gloves",
            glv_h,
        )
    )

    # 4. LEGS (`hnx_{s}_gaulish_braccae_quiver`) & 5. FEET (`hnx_{s}_cuffed_leather_boots`):
    #    IMPORTANT: `paint_vamp = p_boot` AND `paint_shaft = p_boot` so boots are warm saddle-tan (`#b57445`), NEVER white!
    tr_h, bt_h = lib.tucked_trousers_and_boots(
        f"hnx_{s}_gaulish_braccae_quiver",
        f"hnx_{s}_cuffed_leather_boots",
        p_braccae,
        p_boot,
        p_boot,
        paint_cuff=p_boot,
        bag=0.048,
        boot_top=0.38,
    )
    # Asymmetric slate-indigo wool lower tunic-skirt bordered ONLY along its 11 cm hem in gold & sky-blue triangles!
    R_hs, C_hs = 13, 38
    Q_hs = np.zeros((R_hs, C_hs, 3), dtype=np.float64)
    angs_hs = np.linspace(0.0, 2.0 * math.pi, C_hs, endpoint=False)
    tr_surf_h = lib.dense_surface_pts(tr_h)
    for ri in range(R_hs):
        vf = ri / float(R_hs - 1)
        for cj, an in enumerate(angs_hs):
            ux, uy = math.sin(an), math.cos(an)
            # Diagonal Gaulish tunic hem peaking shorter at front-right (-X/-Y) and sweeping to knee on left (+X)!
            z_hem_h = (core.KNEE + 0.02) - 0.065 * ux + 0.035 * max(0.0, -uy)
            zz = (core.WAIST - 0.016) * (1.0 - vf) + z_hem_h * vf
            zm = tr_surf_h[np.abs(tr_surf_h[:, 2] - zz) <= 0.030]
            r_h = 0.152 + 0.048 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.014 + 0.018 * vf)
            Q_hs[ri, cj] = [ux * r_h, uy * r_h, zz]
    asym_indigo_skirt = Part(f"hnx_{s}_asym_indigo_skirt", Q_hs, True, ["body"] * R_hs, p_skirt_indigo, role="drape")
    asym_indigo_skirt.no_conform = True

    # Warm saddle-tan stitched cylindrical leather arrow quiver (`#b87848`) on left hip (+X) packed with 8 ochre-fletched arrows!
    lx_hip = 0.186
    q_front = np.array([lx_hip, -0.115, core.CROTCH - 0.015], dtype=np.float64)
    q_mid = np.array([lx_hip + 0.014, 0.020, core.WAIST - 0.040], dtype=np.float64)
    q_back = np.array([lx_hip + 0.020, 0.165, core.WAIST + 0.020], dtype=np.float64)
    hip_quiver = lib.capped_tube(f"hnx_{s}_hip_quiver", [q_front, q_mid, q_back], 0.038, 0.046, p_quiver, n=16)
    hip_quiver.role = "band"
    hip_quiver.no_conform = True
    # Dark slate leather suspension rings around the quiver cylinder
    q_rings: List[Part] = []
    for kq_r, t_qr in enumerate((0.25, 0.72)):
        p_qr = (1.0 - t_qr) * q_front + t_qr * q_back
        qr_pt = lib.capped_tube(f"hnx_{s}_quiv_ring_{kq_r}", [p_qr - np.array([0.0, 0.014, 0.005]), p_qr + np.array([0.0, 0.014, 0.005])], 0.044, 0.046, p_cap, n=14)
        qr_pt.role = "band"
        qr_pt.no_conform = True
        q_rings.append(qr_pt)

    q_axis = (q_back - q_front) / max(float(np.linalg.norm(q_back - q_front)), 1e-8)
    arrows_h: List[Part] = []
    for ka in range(8):
        ang_a = 2.0 * math.pi * ka / 8.0
        r_a = 0.016 if ka < 6 else 0.005
        off_a = np.array([r_a * math.cos(ang_a), 0.0, r_a * math.sin(ang_a)], dtype=np.float64)
        ar = lib.capped_tube(f"hnx_{s}_quiv_arr_{ka}", [q_back - q_axis * 0.03 + off_a, q_back + q_axis * 0.125 + off_a], 0.0055, 0.010, p_fletch, n=8)
        ar.role = "band"
        ar.no_conform = True
        arrows_h.append(ar)

    # Tucked Gaulish bearded iron hand-axe at front-left belt (Concept 2!)
    ax_haft = lib.capped_tube(
        f"hnx_{s}_hip_axe_haft",
        [[0.135, -0.135, core.WAIST + 0.025], [0.058, -0.175, core.CROTCH + 0.015]],
        0.012, 0.013, p_pouch, n=8,
    )
    ax_haft.role = "band"
    ax_haft.no_conform = True
    ax_blade = _strip(
        f"hnx_{s}_hip_axe_head",
        [[0.095, -0.160, core.CROTCH + 0.058], [0.058, -0.185, core.CROTCH + 0.022], [0.028, -0.192, core.CROTCH - 0.025]],
        [0.028, 0.056, 0.072],
        [0.45, -0.88, 0.0],
        p_iron,
        thick=0.009,
    )
    _tag_pbr(ax_blade, metallic=0.88, roughness=0.32)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_braccae_quiver",
            "Triangle-Bordered Indigo Skirt, Plaid Gaulish Braccae, Hip Quiver & Bearded Hand-Axe",
            "legs",
            tr_h + [asym_indigo_skirt, hip_quiver, *q_rings, *arrows_h, ax_haft, ax_blade],
            legged=True,
        )
    )

    # Warm saddle-tan folded-cuff buckskin boots (`#b57445`) with cream wool sock tops peeking JUST above the cuffs!
    boot_cuffs_h: List[Part] = []
    for side_nm in (L, R):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_sock = kj + (aj_k - kj) * 0.50
        sock_top = limb_tube(
            f"hnx_{s}_wool_sock_{side_nm[0]}",
            None, None, 0.013, p_fleece,
            n=22, rows=4, ease_end=0.012,
            path=[p_sock + np.array([0.0, 0.0, 0.028]), p_sock - np.array([0.0, 0.0, 0.018])],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        sock_top.no_conform = True
        p_fold = kj + (aj_k - kj) * 0.60
        fold_cuff = limb_tube(
            f"hnx_{s}_boot_fold_{side_nm[0]}",
            None, None, 0.024, p_boot,
            n=24, rows=5, ease_end=0.016,
            path=[p_fold + np.array([0.0, 0.0, 0.036]), p_fold - np.array([0.0, 0.0, 0.038])],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        fold_cuff.no_conform = True
        boot_cuffs_h.extend([sock_top, fold_cuff])

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_cuffed_leather_boots",
            "Warm Saddle-Tan Folded-Cuff Buckskin Boots & Cream Wool Sock Tops",
            "feet",
            bt_h + boot_cuffs_h,
        )
    )
    return items


# ===========================================================================================================
# 6. CHARACTER 4: DARMODHI · JIMJAM TWIN-SPEAR MERCENARY (`jimjam.pc_darmodhi_jimjam`)
# ===========================================================================================================

def build_darmodhi_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "jimjam"
    items: List[Dict[str, Any]] = []

    p_steel = P("drm_sallet_steel", 0.04, fabric="metal.steel.hammered")
    p_beard = P("drm_beard_brown", 0.08, fabric="fur.wolf")
    p_shawl = P(
        "drm_shawl_blush", 0.06,
        panels=[PN(0.02, 0.98, "drm_blush_weave", "drm_shawl_weave", "drm_shawl_blush", 0.18)],
        fabric="cloth.wool",
    )
    p_crimson_plain = P("drm_tunic_crimson", 0.06, fabric="cloth.wool.fulled")
    p_crimson_hem = P(
        "drm_tunic_crimson", 0.06,
        bands=[B("bottom", 0.0, 0.095, "drm_lilac_embroidery", "drm_emb_gold", "drm_tunic_crimson", 0.08)],
        fabric="cloth.wool.fulled",
    )
    p_lace = P("drm_lace_dark", 0.05, fabric="leather.cuir_bouilli")
    p_violet_slv = P(
        "drm_sleeve_violet", 0.06,
        bands=[B("bottom", 0.0, 0.085, "drm_lilac_embroidery", "drm_emb_gold", "drm_sleeve_violet", 0.075)],
        fabric="cloth.cotton.coarse",
    )
    p_violet_tr = P(
        "drm_sleeve_violet", 0.06,
        bands=[B("bottom", 0.0, 0.075, "drm_lilac_embroidery", "drm_emb_gold", "drm_sleeve_violet", 0.08)],
        fabric="cloth.cotton.coarse",
    )
    p_apron = P(
        "drm_apron_sky", 0.06,
        panels=[PN(0.02, 0.98, "drm_sky_towel", "drm_sallet_steel", "drm_apron_sky", 0.14)],
        fabric="cloth.quilted.channel",
    )
    p_mustard = P(
        "drm_sash_mustard", 0.06,
        bands=[B("bottom", 0.0, 0.09, "jjp_chevron", "drm_pouch_brown", "drm_sash_mustard", 0.09)],
        fabric="cloth.weave.twill",
    )
    p_pouch = P("drm_pouch_brown", 0.06, fabric="leather.buckskin")
    p_ivory = P("drm_knife_ivory", 0.04, fabric="armor.lamellar.horn")
    p_puttee = P("drm_puttee_white", 0.06, fabric="cloth.cotton.muslin")
    p_boot = P("drm_boot_rose", 0.05, fabric="leather.buckskin")
    p_gorytos = P("drm_gorytos_tan", 0.06, fabric="leather.cuir_bouilli")
    p_orange = P("drm_fletch_orange", 0.06, fabric="plumage.feathers.raptor")
    p_bow = P("drm_bow_dark", 0.05, fabric="leather.cuir_bouilli")
    p_brass = P("egu_brass_buckle", 0.04, fabric="metal.brass")

    # 1. HEAD (`drm_{s}_kettle_cap_muttonchops`, `covers_hair=True`):
    #    Domed riveted steel kettle-sallet (`#7c8288`, `metal=0.78, rough=0.34`) with forward visor-peak & contoured
    #    riveted cheek/nape brim + thick walrus handlebar mustache merging into bushy brown mutton-chop sideburns!
    a, b, up, bk, left, f_nose, _, f_brow, _, _ = head_landmarks_exact()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    k_bowl = pf.forged_skull_bowl(
        f"drm_{s}_sallet_bowl",
        p_steel,
        f_brow=max(float(f_brow) + 0.04, 0.64),
        f_low=-0.09,
        high=1.15,
        ease=0.019,
        medial_comb=0.0042,
    )
    _tag_pbr(k_bowl, metallic=0.78, roughness=0.34)

    # Contoured sallet forward peak + swept cheek/ear & nape rim (`solidify_plate_grid`, NOT a flat horizontal saucer!)
    R_br, C_br = 5, 40
    Q_br = np.zeros((R_br, C_br, 3), dtype=np.float64)
    angs_br = np.linspace(0.0, 2.0 * math.pi, C_br, endpoint=False)
    for ri in range(R_br):
        vf = ri / float(R_br - 1)
        for cj, an in enumerate(angs_br):
            # an = 0 is front (+fwd), pi/2 is +left, pi is +bk
            d_h = fwd * math.cos(an) + left * math.sin(an)
            front_w = max(0.0, math.cos(an)) ** 2.0
            side_w = abs(math.sin(an)) ** 1.8
            back_w = max(0.0, -math.cos(an)) ** 1.6
            # Rim base tracks brow in front, dips cleanly over ears/temples on sides & nape in back!
            f_base = 0.66 * front_w + 0.44 * side_w + 0.34 * back_w
            span_out = 0.046 * front_w + 0.022 * side_w + 0.036 * back_w
            drop_dn = 0.012 * front_w + 0.048 * side_w + 0.042 * back_w
            p_rim0 = _outside_in_head_pt(a_mid + up * (f_base * h_sp), d_h, 0.0185)
            Q_br[ri, cj] = p_rim0 + d_h * (span_out * vf) - up * (drop_dn * vf)
    sallet_brim = _solidify_keep_fabric(
        f"drm_{s}_sallet_brim",
        Q_br,
        p_steel,
        ref_origin=a_mid + up * (0.5 * h_sp),
        thick=0.0042,
        rim_lip=0.0018,
        rigid_joint="Head",
    )
    _tag_pbr(sallet_brim, metallic=0.78, roughness=0.34)

    # Rivets along brow band & temple/cheek lobes!
    rivet_parts: List[Part] = []
    for k_rv, an_deg in enumerate((-105.0, -88.0, -70.0, 0.0, 70.0, 88.0, 105.0)):
        an_r = math.radians(an_deg)
        d_rv = fwd * math.cos(an_r) + left * math.sin(an_r)
        f_rv = 0.72 if abs(an_deg) < 20.0 else (0.50 - 0.04 * (abs(an_deg) - 70.0) / 35.0)
        p_rv = _outside_in_head_pt(a_mid + up * (f_rv * h_sp), d_rv, 0.024)
        rv = rosette(f"drm_{s}_sallet_riv_{k_rv}", p_rv, d_rv, up, 0.0055, p_brass, n=8, thick=0.004, rigid_joint="Head")
        rv.no_conform = True
        _tag_pbr(rv, metallic=0.90, roughness=0.28)
        rivet_parts.append(rv)

    # Brow hair tuft + on male: thick walrus handlebar mustache merging into bushy brown mutton-chop sideburns!
    hair_d_parts: List[Part] = []
    fringe_d = _strip(
        f"drm_{s}_brow_fringe",
        [
            _outside_in_head_pt(a_mid + up * (0.60 * h_sp), fwd * 0.90 + left * 0.28, 0.012),
            _outside_in_head_pt(a_mid + up * (0.59 * h_sp), fwd, 0.012),
            _outside_in_head_pt(a_mid + up * (0.60 * h_sp), fwd * 0.90 - left * 0.28, 0.012),
        ],
        [0.016, 0.020, 0.016],
        fwd,
        p_beard,
        rigid_joint="Head",
    )
    hair_d_parts.append(fringe_d)

    if s == "m":
        f_lip_d = float(f_nose) - 0.052
        c_lip_d = a_mid + up * (f_lip_d * h_sp)
        p_st_mid = _outside_in_head_pt(c_lip_d - up * 0.006, fwd, 0.016)
        for sgn_d, tag_d in ((-1.0, "R"), (1.0, "L")):
            # Thick overhanging walrus mustache sweeping straight into full bushy mutton-chop sideburns!
            chop_pts = [
                p_st_mid,
                _outside_in_head_pt(c_lip_d - up * 0.018, fwd * 0.90 + left * (sgn_d * 0.30), 0.019),
                _outside_in_head_pt(a_mid + up * (0.08 * h_sp), fwd * 0.66 + left * (sgn_d * 0.66), 0.021),
                _outside_in_head_pt(a_mid + up * (0.20 * h_sp), fwd * 0.38 + left * (sgn_d * 0.86), 0.019),
                _outside_in_head_pt(a_mid + up * (0.38 * h_sp), fwd * 0.20 + left * (sgn_d * 0.92), 0.016),
            ]
            chop = horn(f"drm_{s}_walrus_chop_{tag_d}", chop_pts, 0.0185, 0.0145, p_beard, n=12, rows=12, rigid_joint="Head")
            chop.no_conform = True
            hair_d_parts.append(chop)
    else:
        for sgn_d, tag_d in ((-1.0, "R"), (1.0, "L")):
            lock_f = _strip(
                f"drm_{s}_side_lock_{tag_d}",
                [
                    _outside_in_head_pt(a_mid + up * (0.36 * h_sp), left * (sgn_d * 0.88) + bk * 0.35, 0.013),
                    _outside_in_head_pt(a_mid + up * (0.14 * h_sp), left * (sgn_d * 0.84) + bk * 0.42, 0.015),
                ],
                [0.026, 0.018],
                left * sgn_d,
                p_beard,
                rigid_joint="Head",
            )
            hair_d_parts.append(lock_f)

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_kettle_cap_muttonchops",
            "Domed Riveted Steel Kettle-Sallet & Bushy Walrus Muttonchops",
            "head",
            [k_bowl, sallet_brim, *rivet_parts, *hair_d_parts],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`drm_{s}_crimson_laced_surcoat`):
    #    Generous draped pale-blush woven shawl-scarf + laced short-sleeved crimson shoulder-mantle over wide loose
    #    muted-lavender embroidered undersleeves + sky-blue woven apron-towel + brown leather hip pouch & ivory-hilted knife!
    surcoat = torso_tube(
        f"drm_{s}_crimson_body",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.021,
        paint=p_crimson_plain,
        n=48,
        rows=20,
    )

    # Wide, loose muted-lavender/violet undersleeves (`#8c7ca0`) with gold-and-cream embroidered cuff bands!
    violet_slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        vs = limb_tube(
            f"drm_{s}_violet_slv_{side_nm[0]}",
            None, None, 0.024, p_violet_slv,
            n=26, rows=12, ease_end=0.038, start_back=0.048,
            path=[aj, ej, ej + (hj - ej) * 0.86],
            bvh=core.BVH_A, rmax=0.148, role="sleeve", side=side_nm[0],
        )
        violet_slvs.append(vs)

    # Laced short-sleeved madder-crimson shoulder-mantle + 3D dark leather lacing bars along shoulder seams!
    crimson_caps: List[Part] = []
    lace_bars: List[Part] = []
    for side_nm, sx_l in ((L, 1.0), (R, -1.0)):
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        cap_s = limb_tube(
            f"drm_{s}_crim_mantle_{side_nm[0]}",
            None, None, 0.032, p_crimson_plain,
            n=26, rows=8, ease_end=0.050, start_back=0.050,
            path=[aj, aj + (ej - aj) * 0.62],
            bvh=core.BVH_A, rmax=0.155, role="sleeve", side=side_nm[0],
        )
        crimson_caps.append(cap_s)
        # 5 distinct 3D dark-leather lacing bars crossing the shoulder/upper-arm seam (Concept 3!)
        u_sh_arm = (ej - aj) / max(float(np.linalg.norm(ej - aj)), 1e-8)
        # spread along the mantle's own length (it ends 0.62 of the way to the elbow): 6 cm + 11 cm a bar ran to 50 cm
        # down the arm, the last two past the mantle and the last in mid air (the hero outfit audit, 2026-12-07)
        cap_len = 0.62 * float(np.linalg.norm(ej - aj))
        for kl_b in range(5):
            fl_b = cap_len * (0.12 + 0.19 * kl_b)
            p_bar = aj + u_sh_arm * fl_b + np.array([sx_l * 0.048, -0.038, 0.032 - 0.010 * kl_b])
            bar_pt = _strip(
                f"drm_{s}_lace_bar_{side_nm[0]}_{kl_b}",
                [p_bar + np.array([-sx_l * 0.012, 0.016, 0.012]), p_bar - np.array([-sx_l * 0.012, 0.016, 0.012])],
                [0.011, 0.011],
                [sx_l * 0.5, -0.7, 0.5],
                p_lace,
                role="sleeve",
                thick=0.005,
            )
            bar_pt.side = side_nm[0]
            lace_bars.append(bar_pt)

    lib.pre_expand_trunk_for_sleeves(surcoat, violet_slvs + crimson_caps)

    # Generous draped pale-blush/cream woven shawl-scarf (`#e2bfbc`) wrapped around neck with thick textured chest tail!
    shawl_lo = lib.proud_collar_shawl(f"drm_{s}_blush_shawl_lo", 0.124, p_shawl, [surcoat], drop=0.098, clearance=0.013)
    shawl_hi = lib.proud_collar_shawl(f"drm_{s}_blush_shawl_hi", 0.102, p_shawl, [surcoat], drop=0.052, clearance=0.019)
    shawl_hi.P[:, :, 2] += 0.024
    t_dense_d = lib.dense_surface_pts([surcoat])
    fy_d = float(t_dense_d[np.abs(t_dense_d[:, 2] - core.CHEST) <= 0.05, 1].min())
    shawl_tail = _strip(
        f"drm_{s}_shawl_chest_tail",
        [
            [-0.046, fy_d - 0.018, core.SHOULDER - 0.012],
            [-0.058, fy_d - 0.024, core.CHEST - 0.010],
            [-0.064, fy_d - 0.024, core.WAIST + 0.036],
        ],
        [0.076, 0.088, 0.092],
        [0.0, -1.0, 0.0],
        p_shawl,
        thick=0.008,
    )

    belt_d = lib.proud_waist_belt(f"drm_{s}_mustard_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_mustard, [surcoat])
    fy_bd = float(belt_d.P[:, :, 1].min())

    # Rectangular sky-blue woven apron-towel (`#689ec2`) tucked on the right front!
    apron_d = _strip(
        f"drm_{s}_sky_apron_towel",
        [
            [-0.052, fy_bd - 0.008, core.WAIST + 0.030],
            [-0.056, fy_bd - 0.015, core.WAIST - 0.035],
            [-0.058, fy_bd - 0.018, core.CROTCH + 0.030],
        ],
        [0.118, 0.126, 0.128],
        [0.0, -1.0, 0.0],
        p_apron,
        thick=0.007,
    )

    # Stitched brown leather possibles pouch + ivory-hilted scabbard knife on the left hip (+X, Concept 3!)
    satchel = blob(
        f"drm_{s}_possibles_pouch",
        np.array([0.162, -0.055, core.WAIST - 0.035]),
        (0.040, 0.065, 0.068),
        p_pouch, n=14, rows=7, role="band",
    )
    satchel.no_conform = True
    pouch_btn = rosette(
        f"drm_{s}_pouch_btn",
        np.array([0.198, -0.065, core.WAIST - 0.032]),
        np.array([0.9, -0.4, 0.0]), np.array([0.0, 0.0, 1.0]),
        0.008, p_brass, n=8, thick=0.005,
    )
    pouch_btn.role = "band"
    pouch_btn.no_conform = True

    knife_hilt = lib.capped_tube(
        f"drm_{s}_ivory_knife_hilt",
        [[0.126, -0.105, core.CHEST - 0.025], [0.148, -0.082, core.WAIST + 0.032]],
        0.013, 0.016, p_ivory, n=10,
    )
    knife_hilt.role = "band"
    knife_hilt.no_conform = True
    knife_scab = _strip(
        f"drm_{s}_knife_sheath",
        [[0.148, -0.082, core.WAIST + 0.032], [0.172, -0.048, core.WAIST - 0.028], [0.186, -0.022, core.CROTCH + 0.038]],
        [0.036, 0.042, 0.044],
        [0.85, -0.5, 0.0],
        p_steel,
        thick=0.009,
    )
    _tag_pbr(knife_scab, metallic=0.76, roughness=0.34)

    torso_ent_d = _compile_hero_piece(
        cid,
        f"drm_{s}_crimson_laced_surcoat",
        "Pale-Blush Shawl, Laced Crimson Shoulder-Mantle, Sky-Blue Apron & Hip Pouch",
        "torso",
        [
            surcoat, *violet_slvs, *crimson_caps, *lace_bars, shawl_lo, shawl_hi, shawl_tail,
            belt_d, apron_d, satchel, pouch_btn, knife_hilt, knife_scab,
        ],
    )
    items.append(torso_ent_d)

    # 3. GLOVES (`drm_{s}_lilac_embroidered_cuffs`): Wide muted-lavender embroidered cuffs!
    glv_d: List[Part] = []
    for side_nm in (L, R):
        cf_l = sleeve(f"drm_{s}_lilac_cuff_{side_nm[0]}", side_nm, p_violet_slv, f0=0.52, f1=0.92, ease=0.022, flare=0.016, rows=8, n=26)
        cf_l.role = "cuff"
        cf_l.side = side_nm[0]
        glv_d.append(cf_l)
    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_lilac_embroidered_cuffs",
            "Wide Gold-Embroidered Muted-Lavender Cuffs",
            "gloves",
            glv_d,
        )
    )

    # 4. LEGS (`drm_{s}_lilac_wide_trousers`) & 5. FEET (`drm_{s}_shinwraps_buttoned_turnshoes`):
    tr_d, bt_d = lib.tucked_trousers_and_boots(
        f"drm_{s}_lilac_wide_trousers",
        f"drm_{s}_shinwraps_buttoned_turnshoes",
        p_violet_tr,
        p_boot,
        p_puttee,
        paint_cuff=p_boot,
        bag=0.052,
        boot_top=0.44,
    )
    crim_skirt = pf.forged_pteruges_skirt(
        f"drm_{s}_crimson_hem_skirt",
        p_crimson_hem,
        p_violet_tr,
        metal_trim_paint=p_mustard,
        z_bot=core.KNEE + 0.04,
        n_straps=10,
        with_tassets=False,
    )
    for cs_p in crim_skirt:
        cs_p.paint = dict(p_crimson_hem)

    # Long knotted mustard-ochre sash (`#cca652`) hanging down to his left shin (+X, Concept 3!)
    sash_knot = blob(
        f"drm_{s}_mustard_knot",
        np.array([0.168, -0.048, core.KNEE + 0.025]),
        (0.024, 0.022, 0.024),
        p_mustard, n=10, rows=5, role="drape",
    )
    sash_knot.no_conform = True
    ochre_hang = _strip(
        f"drm_{s}_ochre_hanging_sash",
        [
            [0.148, -0.062, core.WAIST - 0.015],
            [0.162, -0.052, core.CROTCH - 0.045],
            [0.168, -0.046, core.KNEE + 0.025],
            [0.162, -0.042, core.ANKLE + 0.195],
        ],
        [0.062, 0.068, 0.036, 0.074],
        [0.85, -0.5, 0.0],
        p_mustard,
        role="drape",
        thick=0.0065,
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_lilac_wide_trousers",
            "Embroidered Crimson Skirt, Knotted Mustard Sash & Wide Cropped Lavender Trousers",
            "legs",
            tr_d + crim_skirt + [sash_knot, ochre_hang],
            legged=True,
        )
    )

    # Crisp white crisscrossed shin-puttees above upturned-toe dusty-rose/tan studded Jimjam leather ankle boots!
    foot_extras_d: List[Part] = []
    for side_nm, sx_s in ((L, 1.0), (R, -1.0)):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        # White crisscrossed puttee bands along mid/lower shin
        for kp_w, fp_w in enumerate((0.52, 0.62, 0.71)):
            pw_d = kj + (aj_k - kj) * fp_w
            tz_d = 0.016 if (kp_w % 2 == 0) else -0.016
            wr_d = limb_tube(
                f"drm_{s}_puttee_x_{side_nm[0]}_{kp_w}",
                None, None, 0.014, p_puttee,
                n=22, rows=3,
                path=[pw_d + np.array([0.0, 0.010, 0.014 + tz_d]), pw_d - np.array([0.0, 0.010, 0.014 - tz_d])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            wr_d.no_conform = True
            foot_extras_d.append(wr_d)

        # Folded dusty-rose leather ankle boot cuff + 5 brass eyelet studs + upturned pointed Jimjam toe!
        p_ak = kj + (aj_k - kj) * 0.82
        cuff_sh = limb_tube(
            f"drm_{s}_shoe_cuff_{side_nm[0]}",
            None, None, 0.022, p_boot,
            n=24, rows=5, ease_end=0.016,
            path=[p_ak + np.array([0.0, 0.0, 0.032]), p_ak - np.array([0.0, 0.0, 0.030])],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        cuff_sh.no_conform = True
        foot_extras_d.append(cuff_sh)
        for kb_s in range(5):
            ang_b = math.radians(-38.0 + 19.0 * kb_s)
            btn = rosette(
                f"drm_{s}_shoe_stud_{side_nm[0]}_{kb_s}",
                p_ak + np.array([sx_s * 0.056 * math.cos(ang_b), -0.052 * math.sin(ang_b) - 0.014, -0.004]),
                np.array([sx_s, -0.35, 0.0]), np.array([0.0, 0.0, 1.0]),
                0.0055, p_brass, n=8, thick=0.004,
            )
            btn.role = "band"
            btn.no_conform = True
            _tag_pbr(btn, metallic=0.90, roughness=0.26)
            foot_extras_d.append(btn)

        # Upturned pointed Jimjam shoe-tip at ToeBase
        tj_d = J(side_nm + "ToeBase")
        toe_curl = horn(
            f"drm_{s}_toe_curl_{side_nm[0]}",
            [
                tj_d + np.array([0.0, -0.045, 0.008]),
                tj_d + np.array([0.0, -0.088, 0.016]),
                tj_d + np.array([0.0, -0.116, 0.034]),
            ],
            0.024, 0.006, p_boot, n=10, rows=6, role="band",
        )
        toe_curl.side = side_nm[0]
        toe_curl.no_conform = True
        foot_extras_d.append(toe_curl)

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_shinwraps_buttoned_turnshoes",
            "White Crisscrossed Shin-Puttees & Brass-Studded Upturned Dusty-Rose Boots",
            "feet",
            bt_d + foot_extras_d,
        )
    )

    # 6. BACK (`drm_{s}_quiver_bow_pack`):
    #    Tan leather bow-case (`gorytos`) holding a recurve bow + bundle of 7 bright orange-fletched arrows rising
    #    proudly behind his LEFT shoulder (`+X`, `z` rising up to `core.TOP + 0.28 m` matching Concept 3 1:1!)
    pad_d, oc_d = lib.dorsal_pack_pad(
        f"drm_{s}_quiver_bow_pack",
        torso_ent_d,
        p_pouch,
        w_pad=0.17,
        h_pad=0.20,
        z_center=core.CHEST + 0.020,
    )
    g_bot = oc_d + np.array([-0.065, 0.022, -0.14], dtype=np.float64)
    g_mid = oc_d + np.array([0.025, 0.028, 0.03], dtype=np.float64)
    g_top = oc_d + np.array([0.115, 0.034, 0.21], dtype=np.float64)
    gorytos_body = lib.capped_tube(f"drm_{s}_gorytos_case", [g_bot, g_mid, g_top], 0.042, 0.056, p_gorytos, n=16, rigid_joint="Spine2")
    gorytos_rim = lib.capped_tube(
        f"drm_{s}_gorytos_rim",
        [g_top - (g_top - g_bot) * 0.16, g_top + (g_top - g_bot) * 0.02],
        0.058, 0.060, p_pouch, n=16, rigid_joint="Spine2",
    )
    gorytos_body.no_conform = True
    gorytos_rim.no_conform = True

    g_axis = (g_top - g_bot) / max(float(np.linalg.norm(g_top - g_bot)), 1e-8)
    back_parts_d: List[Part] = [pad_d, gorytos_body, gorytos_rim]

    # 7 long arrows with vivid bright-orange fletching fanning proudly above his left shoulder!
    for ka_d in range(7):
        u_fan = (ka_d / 6.0) * 2.0 - 1.0
        fan_off = np.array([0.028 * u_fan, 0.006 * math.cos(ka_d * 1.3), 0.0], dtype=np.float64)
        sh_a = lib.capped_tube(
            f"drm_{s}_arr_shaft_{ka_d}",
            [g_top - g_axis * 0.04 + fan_off * 0.4, g_top + g_axis * 0.22 + fan_off],
            0.0045, 0.0045, p_bow, n=8, rigid_joint="Spine2",
        )
        fl_a = _strip(
            f"drm_{s}_arr_fletch_{ka_d}",
            [
                g_top + g_axis * 0.17 + fan_off * 0.85,
                g_top + g_axis * 0.24 + fan_off * 1.05,
                g_top + g_axis * 0.30 + fan_off * 1.20,
            ],
            [0.014, 0.026, 0.022],
            [0.0, 1.0, 0.0],
            p_orange,
            rigid_joint="Spine2",
            thick=0.006,
        )
        sh_a.no_conform = True
        back_parts_d.extend([sh_a, fl_a])

    # Cord-wrapped dark recurve bow rising alongside the orange-fletched arrows + lilac siyah ribbon!
    bow_top = g_top + g_axis * 0.35 + np.array([0.032, 0.012, 0.02])
    slung_bow = lib.capped_tube(
        f"drm_{s}_slung_recurve",
        [
            g_bot + np.array([-0.02, 0.018, -0.04]),
            g_mid + np.array([0.02, 0.028, 0.00]),
            g_top + np.array([0.04, 0.024, 0.02]),
            g_top + g_axis * 0.20 + np.array([0.048, 0.018, 0.0]),
            bow_top,
        ],
        0.015, 0.010, p_bow, n=12, rigid_joint="Spine2",
    )
    slung_bow.no_conform = True
    bow_ribbon = _strip(
        f"drm_{s}_bow_tassel",
        [bow_top, bow_top + np.array([0.025, 0.008, -0.028]), bow_top + np.array([0.038, 0.012, -0.055])],
        [0.014, 0.022, 0.014],
        [0.0, 1.0, 0.0],
        p_violet_slv,
        rigid_joint="Spine2",
        thick=0.004,
    )
    back_parts_d.extend([slung_bow, bow_ribbon])

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_quiver_bow_pack",
            "Tan Leather Gorytos Bow-Case, Recurve Bow & Orange-Fletched Arrows",
            "back",
            back_parts_d,
        )
    )
    return items


# ===========================================================================================================
# 7. CHARACTER 5: VOTH ASSASSIN · ARCOLOGY VEIL-BLADE STALKER (`voth_arcologies.npc_voth_assassin`)
# ===========================================================================================================

def build_voth_assassin_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "voth_arcologies"
    items: List[Dict[str, Any]] = []

    p_veil = P(
        "vth_veil_viridian", 0.06,
        bands=[B("bottom", 0.0, 0.06, "vtp_frieze", "vth_deep_viridian", "vth_veil_viridian", 0.12)],
        fabric="cloth.cotton.coarse",
    )
    p_braid = P("vth_veil_viridian", 0.07, fabric="cloth.gansey.sea_knit")
    p_mantle_stripe = P(
        "vth_mantle_viridian", 0.06,
        panels=[PN(0.02, 0.98, "vth_organic_stripes", "vth_chalk_white", "vth_mantle_viridian", 0.28)],
        fabric="cloth.wool.fulled",
    )
    p_mantle_solid = P("vth_mantle_viridian", 0.06, fabric="cloth.wool.fulled")
    p_silver = P("vth_gorget_silver", 0.04, fabric="metal.paktong.brushed")
    p_tusk = P("vth_tusk_ivory", 0.04, fabric="armor.lamellar.horn")
    p_iron = P("vth_iron_band", 0.05, fabric="metal.iron")
    p_fur = P("vth_fur_white", 0.09, fabric="fur.wolf")
    p_loin = P("vth_loin_ash", 0.08, fabric="cloth.cotton.coarse")
    p_pouch = P(
        "vth_pouch_grey", 0.06,
        panels=[PN(0.04, 0.96, "vtp_kilim", "vth_loin_ash", "vth_pouch_grey", 0.16)],
        fabric="leather.cuir_bouilli",
    )
    p_gourd = P("vth_gourd_bronze", 0.04, fabric="metal.bronze.verdigris")
    p_strap = P("vth_strap_black", 0.05, fabric="leather.polished")
    p_ash_dots = P(
        "vth_ash_skin", 0.05,
        panels=[PN(0.02, 0.98, "vth_ash_dots", "vth_chalk_white", "vth_ash_skin", 0.16)],
        fabric="leather.buckskin",
    )

    # 1. HEAD (`vth_{s}_teal_braid_tusk_veil`, `covers_hair=True, covers_face=True`):
    #    Tightly braided deep-viridian crown scalp-lock + vertical nose-bridge teal braid + high multi-pleated
    #    deep-viridian cloth face-veil leaving ONLY his piercing eyes exposed + heavy silver hoop ear-cuffs!
    a, b, up, bk, left, f_nose, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]

    # Tightly braided deep-viridian crown scalp-lock arching across the top of his shaved skull (Concept 4!)
    scalp_braids: List[Part] = []
    for u_cr, r_cr in ((-0.26, 0.015), (-0.09, 0.018), (0.09, 0.018), (0.26, 0.015)):
        cr_pts = [
            _outside_in_head_pt(a_mid + up * (0.76 * h_sp), fwd * 0.72 + left * (u_cr * 0.7) + up * 0.45, 0.010),
            _outside_in_head_pt(a_mid + up * (0.94 * h_sp), left * u_cr + up * 0.95, 0.016),
            _outside_in_head_pt(a_mid + up * (0.74 * h_sp), bk * 0.78 + left * (u_cr * 0.85) + up * 0.50, 0.015),
            _outside_in_head_pt(a_mid + up * (0.42 * h_sp), bk * 0.96 + left * (u_cr * 0.65), 0.013),
        ]
        br_c = horn(f"vth_{s}_crown_braid_{int(u_cr*100)}", cr_pts, r_cr, r_cr * 0.78, p_braid, n=10, rows=10, rigid_joint="Head")
        br_c.no_conform = True
        scalp_braids.append(br_c)

    # Single thin teal braid dropping vertically from his front crown lock straight down the bridge of his nose into the veil!
    f_veil_nose = float(f_nose) + 0.025
    f_veil_cheek = float(f_eyes) - 0.058
    nose_braid_pts = [
        _outside_in_head_pt(a_mid + up * (0.82 * h_sp), fwd * 0.65 + up * 0.68, 0.014),
        _outside_in_head_pt(a_mid + up * (0.66 * h_sp), fwd, 0.010),
        _outside_in_head_pt(a_mid + up * ((float(f_eyes) + 0.02) * h_sp), fwd, 0.009),
        _outside_in_head_pt(a_mid + up * (f_veil_nose * h_sp), fwd, 0.024),
        _outside_in_head_pt(a_mid + up * (0.08 * h_sp), fwd, 0.030),
    ]
    nose_braid = horn(f"vth_{s}_nose_braid", nose_braid_pts, 0.0085, 0.0045, p_braid, n=8, rows=10, rigid_joint="Head")
    nose_braid.no_conform = True
    braid_bead = blob(f"vth_{s}_braid_bead", np.asarray(nose_braid_pts[-1]), (0.007, 0.007, 0.008), p_silver, n=8, rows=5, rigid_joint="Head")
    braid_bead.no_conform = True
    _tag_pbr(braid_bead, metallic=0.88, roughness=0.25)

    # High, multi-pleated deep-viridian/teal cloth face-veil (`#185850`) leaving ONLY his piercing eyes exposed!
    R_vl, C_vl = 14, 36
    Q_vl = np.zeros((R_vl, C_vl, 3), dtype=np.float64)
    angs_vl = np.linspace(0.0, 2.0 * math.pi, C_vl, endpoint=False)
    for ri in range(R_vl):
        vf = ri / float(R_vl - 1)
        pleat = 0.0045 * math.sin(6.0 * math.pi * vf)
        for cj, an in enumerate(angs_vl):
            d_h = fwd * math.cos(an) + left * math.sin(an)
            nose_peak = (f_veil_nose - f_veil_cheek) * (max(0.0, math.cos(an)) ** 2.4)
            f_top_v = f_veil_cheek + nose_peak
            f_row = f_top_v * (1.0 - vf) + (-0.22) * vf
            c_ax = a_mid + up * (f_row * h_sp)
            clr_v = 0.020 + 0.012 * vf + pleat
            Q_vl[ri, cj] = _outside_in_head_pt(c_ax, d_h, clr_v)
    veil_tube = Part(f"vth_{s}_pleated_veil", Q_vl, True, ["head"] * R_vl, p_veil, rigid_joint="Head")
    veil_tube.no_conform = True

    # Heavy silver crescent hoop ear-cuffs + upper ear rings!
    ear_silver: List[Part] = []
    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        q_ev = a_mid + up * (0.34 * h_sp) + left * (sgn_e * 0.096)
        ep_v = head_v[int(np.argmin(np.linalg.norm(head_v - q_ev[None, :], axis=1)))].copy()
        c_eh = ep_v - up * 0.010 + left * (sgn_e * 0.008)
        eh_pts = [
            c_eh + up * (0.016 * math.cos(2.0 * math.pi * kh / 12.0)) + fwd * (0.015 * math.sin(2.0 * math.pi * kh / 12.0))
            for kh in range(13)
        ]
        eh = horn(f"vth_{s}_ear_hoop_{tag_e}", eh_pts, 0.0048, 0.0048, p_silver, n=8, rows=13, rigid_joint="Head")
        eh.no_conform = True
        _tag_pbr(eh, metallic=0.88, roughness=0.25)
        ear_silver.append(eh)

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_teal_braid_tusk_veil",
            "Braided Deep-Viridian Crown Lock, Nose Braid, High Pleated Veil & Silver Ear-Cuffs",
            "head",
            [*scalp_braids, nose_braid, braid_bead, veil_tube, *ear_silver],
            covers_hair=True,
            covers_face=True,
        )
    )

    # 2. TORSO (`vth_{s}_striped_mantle_pectoral`, `open_torso=True`!):
    #    7 large sculpted 3D curved pale-bone/ivory beast tusks & horns banded in dark iron fanning around collar
    #    over ribbed silver crescent pectoral gorget + diagonal deep-viridian & chalk-white organic-striped assassin's
    #    mantle over left shoulder & flowing left kimono-sleeve, leaving right/central chest & right arm exposed!
    t_parts_v: List[Part] = []
    bare_v = lib.bare_trunk_surface_pts()

    if s == "f":
        # Sleek viridian chest-wrap for female modesty while keeping right deltoid, abs, and right arm bare (`open_torso=True`)
        f_wrap = torso_tube(f"vth_{s}_chest_band", core.CHEST + 0.042, core.CHEST - 0.052, ease=0.012, paint=p_mantle_solid, n=44, rows=7)
        t_parts_v.append(f_wrap)

    # Ribbed silver crescent pectoral gorget (`#aeb4bc`, `metal=0.86`) resting centered on upper sternum!
    R_pg, C_pg = 8, 17
    Q_pg = np.zeros((R_pg, C_pg, 3), dtype=np.float64)
    for ri in range(R_pg):
        vr = ri / float(R_pg - 1)
        r_rad = 0.044 + 0.058 * vr
        rib_step = -0.0025 * math.sin(3.0 * math.pi * vr)
        for cj in range(C_pg):
            an_g = math.radians(-82.0 + 164.0 * cj / float(C_pg - 1))
            xx = math.sin(an_g) * r_rad
            zz = (core.TOP - 0.022) - math.cos(an_g) * r_rad * 0.95
            near_sk = bare_v[(np.abs(bare_v[:, 0] - xx) <= 0.024) & (np.abs(bare_v[:, 2] - zz) <= 0.024) & (bare_v[:, 1] < 0.0)]
            fy_sk = float(near_sk[:, 1].min()) if len(near_sk) else -0.125
            Q_pg[ri, cj] = [xx, fy_sk - 0.012 + rib_step, zz]
    pectoral_v = _solidify_keep_fabric(
        f"vth_{s}_silver_pectoral",
        Q_pg,
        p_silver,
        ref_origin=np.array([0.0, 0.0, core.CHEST + 0.04]),
        thick=0.0044,
        rim_lip=0.0018,
        role="band",
    )
    _tag_pbr(pectoral_v, metallic=0.86, roughness=0.26, relief="watered_fluted")
    t_parts_v.append(pectoral_v)

    # Diagonal asymmetrical deep-viridian & chalk-white organic-striped assassin's mantle!
    # Notice: instead of a flat 50/50 split down x=0, the front edge sweeps DIAGONALLY from right-neck (`-0.045` at TOP)
    # across the left collarbone (`+0.055` at CHEST) to the left flank (`+0.135` at WAIST), leaving the central & right
    # muscular ashen chest completely bare while draping boldly across his entire left shoulder & back!
    R_mn, C_mn = 14, 26
    Q_mn = np.zeros((R_mn, C_mn, 3), dtype=np.float64)
    for ri in range(R_mn):
        vf = ri / float(R_mn - 1)
        zz = (core.TOP - 0.014) * (1.0 - vf) + (core.WAIST - 0.042) * vf
        c_sp = spine_at(min(zz, core.TOP))
        zm = bare_v[np.abs(bare_v[:, 2] - zz) <= 0.026]
        # Front-left diagonal edge sweeps from +192 deg (just right of throat at TOP) to +118 deg (left hip at WAIST)!
        ang_front_edge = math.radians(192.0 - 74.0 * (vf ** 0.85))
        row_angs = np.linspace(math.radians(-48.0), ang_front_edge, C_mn)
        for cj, an in enumerate(row_angs):
            ux, uy = math.sin(an), math.cos(an)
            r_sk = 0.138
            if len(zm):
                dv = zm[:, :2] - c_sp[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_sk = float(dr[sec].max())
            clr_m = 0.017 + 0.012 * max(0.0, ux)
            Q_mn[ri, cj] = [c_sp[0] + ux * (r_sk + clr_m), c_sp[1] + uy * (r_sk + clr_m), zz]
    mantle_body = _solidify_keep_fabric(
        f"vth_{s}_asym_mantle_body",
        Q_mn,
        p_mantle_stripe,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0048,
        rim_lip=0.0020,
        role="band",
    )
    t_parts_v.append(mantle_body)

    # Flowing wide kimono-draped LEFT mantle sleeve emblazoned with sweeping chalk-white organic stripes!
    aj_l, ej_l, hj_l = J("LeftArm"), J("LeftForeArm"), J("LeftHand")
    left_mantle_slv = limb_tube(
        f"vth_{s}_left_kimono_slv",
        None, None, 0.036, p_mantle_stripe,
        n=28, rows=12, ease_end=0.092, start_back=0.060,
        path=[aj_l, ej_l + np.array([0.0, 0.0, -0.018]), ej_l + (hj_l - ej_l) * 0.56 + np.array([0.0, 0.0, -0.045])],
        bvh=core.BVH_A, rmax=0.185, role="sleeve", side="L",
    )
    t_parts_v.append(left_mantle_slv)

    # Right-side draped cloak edge framing his outer right deltoid/flank while keeping central/right chest & right arm bare!
    aj_r = J("RightArm")
    r_cloak_edge = _strip(
        f"vth_{s}_right_shoulder_drape",
        [
            [-0.082, 0.020, core.TOP - 0.012],
            [float(aj_r[0]) * 0.86, -0.038, core.SHOULDER + 0.005],
            [-0.148, -0.052, core.CHEST - 0.015],
            [-0.156, -0.045, core.WAIST - 0.035],
        ],
        [0.056, 0.072, 0.068, 0.064],
        [-0.65, -0.75, 0.0],
        p_mantle_solid,
        thick=0.006,
    )
    t_parts_v.append(r_cloak_edge)

    # 7 LARGE SCULPTED 3D CURVED PALE-BONE/IVORY BEAST TUSKS & HORNS (`#cbc8be`) BANDED IN DARK IRON fanning around collar!
    fy_top_v = float(bare_v[np.abs(bare_v[:, 2] - (core.SHOULDER - 0.02)) <= 0.035, 1].min())
    tusk_specs = [
        # (x_root, z_root, dx_mid, dy_mid, dz_mid, dx_tip, dy_tip, dz_tip, r_base)
        (-0.095, core.TOP - 0.005, -0.045, -0.045, -0.048, -0.088, -0.062, -0.022, 0.020),  # large outer right horn curving out!
        (-0.075, core.TOP - 0.022, -0.032, -0.052, -0.055, -0.068, -0.070, -0.042, 0.019),  # mid-right tusk curving out/down!
        (-0.038, core.SHOULDER - 0.008, -0.018, -0.042, -0.052, -0.030, -0.052, -0.092, 0.016),  # inner-right fang!
        ( 0.002, core.SHOULDER - 0.012,  0.004, -0.044, -0.054,  0.008, -0.052, -0.096, 0.016),  # central fang over gorget!
        ( 0.042, core.SHOULDER - 0.008,  0.022, -0.044, -0.052,  0.040, -0.054, -0.090, 0.017),  # inner-left fang!
        ( 0.082, core.TOP - 0.018,  0.038, -0.054, -0.056,  0.078, -0.070, -0.038, 0.021),  # massive left tusk!
        ( 0.105, core.TOP + 0.008,  0.048, -0.048, -0.052,  0.096, -0.064, -0.018, 0.022),  # massive upper-left curved horn!
    ]
    for kt_v, (xr, zr, dxm, dym, dzm, dxt, dyt, dzt, rb_t) in enumerate(tusk_specs):
        p0_t = np.array([xr, fy_top_v + 0.028, zr], dtype=np.float64)
        p1_t = np.array([xr + dxm, fy_top_v + dym, zr + dzm], dtype=np.float64)
        p2_t = np.array([xr + dxt, fy_top_v + dyt, zr + dzt], dtype=np.float64)
        tk_pt = horn(f"vth_{s}_collar_tusk_{kt_v}", [p0_t, p1_t, p2_t], rb_t, 0.0032, p_tusk, n=10, rows=9, role="band")
        tk_pt.no_conform = True
        # Dark forged-iron collar band wrapping the root & mid-shaft of each tusk!
        ib_pt = horn(
            f"vth_{s}_tusk_iron_{kt_v}",
            [p0_t + (p1_t - p0_t) * 0.05, p0_t + (p1_t - p0_t) * 0.45],
            rb_t * 1.16, rb_t * 1.08, p_iron, n=10, rows=4, role="band",
        )
        ib_pt.no_conform = True
        _tag_pbr(ib_pt, metallic=0.84, roughness=0.38)
        t_parts_v.extend([tk_pt, ib_pt])

    # Carved bone/silver skull-rosette clasp nestled among the right-center tusks (Concept 4!)
    clasp_v = rosette(
        f"vth_{s}_bone_clasp",
        np.array([-0.034, fy_top_v - 0.036, core.SHOULDER - 0.004]),
        np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
        0.020, p_tusk, n=12, thick=0.010,
    )
    clasp_v.role = "band"
    clasp_v.no_conform = True
    t_parts_v.append(clasp_v)

    torso_ent_v = _compile_hero_piece(
        cid,
        f"vth_{s}_striped_mantle_pectoral",
        "Seven-Tusk Bone Collar, Ribbed Silver Gorget & Diagonal Striped Voth Mantle",
        "torso",
        t_parts_v,
        open_torso=True,
    )
    items.append(torso_ent_v)

    # 3. GLOVES (`vth_{s}_silver_arm_bangles`):
    #    Twin hammered silver bangle-rings on left forearm + white tribal forearm dots + single silver wrist-ring on right wrist!
    glv_vth: List[Part] = []
    ash_band = sleeve(f"vth_{s}_left_ash_dots", L, p_ash_dots, f0=0.20, f1=0.68, ease=0.0055, flare=0.001, rows=6, n=24)
    ash_band.role = "cuff"
    ash_band.side = "L"
    glv_vth.append(ash_band)

    for kb_l, (f0_b, f1_b) in enumerate(((0.58, 0.68), (0.78, 0.88))):
        bg_l = sleeve(f"vth_{s}_silv_bangle_L_{kb_l}", L, p_silver, f0=f0_b, f1=f1_b, ease=0.017, flare=0.002, rows=4, n=24)
        bg_l.role = "cuff"
        bg_l.side = "L"
        _tag_pbr(bg_l, metallic=0.88, roughness=0.25)
        glv_vth.append(bg_l)

    bg_r = sleeve(f"vth_{s}_silv_bangle_R", R, p_silver, f0=0.80, f1=0.90, ease=0.015, flare=0.002, rows=4, n=24)
    bg_r.role = "cuff"
    bg_r.side = "R"
    _tag_pbr(bg_r, metallic=0.88, roughness=0.25)
    glv_vth.append(bg_r)

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_silver_arm_bangles",
            "Twin Hammered Silver Forearm Bangles & White Ritual Forearm Dots",
            "gloves",
            glv_vth,
        )
    )

    # 4. LEGS (`vth_{s}_poison_gourd_tattered_skirt`) & 5. FEET (`vth_{s}_assassin_ash_wraps`):
    p_ash_leg = P("vth_ash_skin", 0.05, fabric="leather.buckskin")
    tr_vth, bt_vth = lib.tucked_trousers_and_boots(
        f"vth_{s}_poison_gourd_tattered_skirt",
        f"vth_{s}_assassin_ash_wraps",
        p_ash_leg,
        p_strap,
        p_mantle_solid,
        paint_cuff=p_silver,
        bag=0.006,
        boot_top=0.34,
    )
    # White fur waist-trim (`#d8dedc`) + knotted deep-viridian waist sash!
    fur_waist = torso_tube(f"vth_{s}_fur_waist", core.WAIST + 0.036, core.WAIST - 0.022, ease=0.030, paint=p_fur, n=48, rows=5, role="band")
    fur_waist.no_conform = True
    _tag_pbr(fur_waist, fur="plush")
    teal_sash = lib.proud_waist_belt(f"vth_{s}_viridian_sash", core.WAIST - 0.040, core.WAIST + 0.016, p_mantle_solid, [fur_waist])
    fy_tv = float(teal_sash.P[:, :, 1].min())

    # Hanging knotted viridian sash ribbons down front-center!
    sash_ribbons = _strip(
        f"vth_{s}_sash_ribbons",
        [
            [-0.018, fy_tv - 0.012, core.WAIST - 0.020],
            [-0.024, fy_tv - 0.020, core.CROTCH - 0.045],
            [-0.016, fy_tv - 0.024, core.KNEE + 0.015],
        ],
        [0.034, 0.028, 0.022],
        [0.0, -1.0, 0.0],
        p_mantle_solid,
        role="drape",
    )

    # Ragged, pointed pale-ash center loin-apron (`#8c9294`) hanging down past the knees!
    R_ln, C_ln = 14, 13
    Q_ln = np.zeros((R_ln, C_ln, 3), dtype=np.float64)
    for ri in range(R_ln):
        vf = ri / float(R_ln - 1)
        for cj in range(C_ln):
            uf = (cj / float(C_ln - 1)) * 2.0 - 1.0
            # Pointed ragged V-hem with weathered notches
            v_point = -0.065 * (1.0 - abs(uf)) * (vf ** 1.4)
            jag = -0.025 * abs(math.sin(cj * 2.1)) * (vf ** 2.0)
            zz = (core.WAIST - 0.026) * (1.0 - vf) + (core.ANKLE + 0.22 + v_point + jag) * vf
            xx = uf * (0.098 - 0.012 * vf)
            Q_ln[ri, cj] = [xx, fy_tv - 0.008 - 0.016 * vf, zz]
    tattered_loin = _solidify_keep_fabric(
        f"vth_{s}_tattered_loin",
        Q_ln,
        p_loin,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0042,
        rim_lip=0.0016,
        role="drape",
    )

    # Flowing deep-viridian outer robe-skirts wrapping flanks & back (`-132 .. +132 deg`, leaving front loin & thighs visible!)
    R_vr, C_vr = 14, 32
    Q_vr = np.zeros((R_vr, C_vr, 3), dtype=np.float64)
    angs_vr = np.linspace(math.radians(-132.0), math.radians(132.0), C_vr)
    tr_surf_v = lib.dense_surface_pts(tr_vth)
    for ri in range(R_vr):
        vf = ri / float(R_vr - 1)
        zz = (core.WAIST - 0.022) * (1.0 - vf) + (core.ANKLE + 0.12) * vf
        zm = tr_surf_v[np.abs(tr_surf_v[:, 2] - zz) <= 0.032]
        for cj, an in enumerate(angs_vr):
            ux, uy = math.sin(an), math.cos(an)
            r_h = 0.156 + 0.072 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.016 + 0.028 * vf)
            Q_vr[ri, cj] = [ux * r_h, uy * r_h, zz]
    viridian_robes = _solidify_keep_fabric(
        f"vth_{s}_viridian_outer_robes",
        Q_vr,
        p_mantle_solid,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0046,
        rim_lip=0.0018,
        role="drape",
    )

    # Black leather thigh-straps visible in the front slit!
    thigh_straps: List[Part] = []
    for side_nm in (L, R):
        uj, kj = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        for kt_s, ft_s in enumerate((0.50, 0.62)):
            pt_th = uj + (kj - uj) * ft_s
            ts = limb_tube(
                f"vth_{s}_thigh_strap_{side_nm[0]}_{kt_s}",
                None, None, 0.014, p_strap,
                n=22, rows=3, path=[pt_th + np.array([0.0, 0.0, 0.010]), pt_th - np.array([0.0, 0.0, 0.010])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            ts.no_conform = True
            thigh_straps.append(ts)

    # Twin-bulb dark bronze poison gourd-flasks on front-left waist (+X) + pleated grey leather hip-pouches on right hip (-X)!
    gourd_hi = blob(f"vth_{s}_gourd_bulb_hi", np.array([0.074, fy_tv - 0.026, core.WAIST - 0.024]), (0.036, 0.032, 0.028), p_gourd, n=14, rows=6, role="band")
    gourd_cord = lib.capped_tube(
        f"vth_{s}_gourd_cord",
        [[0.074, fy_tv - 0.024, core.WAIST - 0.038], [0.080, fy_tv - 0.026, core.WAIST - 0.082]],
        0.020, 0.020, p_braid, n=12,
    )
    gourd_lo = blob(f"vth_{s}_gourd_bulb_lo", np.array([0.082, fy_tv - 0.030, core.WAIST - 0.104]), (0.040, 0.036, 0.032), p_gourd, n=14, rows=6, role="band")
    vial_sub = blob(f"vth_{s}_poison_flask_2", np.array([0.038, fy_tv - 0.026, core.WAIST - 0.128]), (0.026, 0.024, 0.030), p_gourd, n=12, rows=5, role="band")
    box_case = blob(f"vth_{s}_leather_case", np.array([0.026, fy_tv - 0.022, core.WAIST - 0.036]), (0.022, 0.020, 0.032), p_strap, n=10, rows=5, role="band")
    r_pouch_hi = blob(f"vth_{s}_pleat_pouch_hi", np.array([-0.148, -0.072, core.WAIST - 0.055]), (0.036, 0.058, 0.068), p_pouch, n=14, rows=7, role="band")
    r_pouch_lo = blob(f"vth_{s}_pleat_pouch_lo", np.array([-0.168, -0.048, core.CROTCH - 0.035]), (0.034, 0.056, 0.074), p_pouch, n=14, rows=7, role="band")

    for gp in (gourd_hi, gourd_lo, vial_sub):
        gp.role = "band"
        gp.no_conform = True
        _tag_pbr(gp, metallic=0.72, roughness=0.36)
    for lp_p in (gourd_cord, box_case, r_pouch_hi, r_pouch_lo):
        lp_p.role = "band"
        lp_p.no_conform = True

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_poison_gourd_tattered_skirt",
            "White Fur Trim, Twin-Bulb Bronze Poison Gourds, Ragged Ash Loin-Apron & Viridian Robes",
            "legs",
            tr_vth + [
                fur_waist, teal_sash, sash_ribbons, tattered_loin, viridian_robes,
                *thigh_straps, gourd_hi, gourd_cord, gourd_lo, vial_sub, box_case, r_pouch_hi, r_pouch_lo,
            ],
            legged=True,
        )
    )

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_assassin_ash_wraps",
            "Silent Dark-Charcoal & Deep-Viridian Voth Stalker Foot-Wraps",
            "feet",
            bt_vth,
        )
    )

    # 6. BACK (`vth_{s}_sea_green_mantle_train`): Flowing deep-viridian & chalk-white organic-striped asymmetric mantle train!
    cape_v = lib.dorsal_cloth_cape(f"vth_{s}_sea_green_mantle_train", torso_ent_v, p_mantle_stripe, z_hem=core.ANKLE + 0.06)
    cp_v = cape_v[0]
    Rc_v, Cc_v = cp_v.P.shape[:2]
    for ri in range(4, Rc_v):
        vf = (ri - 4) / float(max(Rc_v - 5, 1))
        for cj in range(Cc_v):
            uc = cj / float(max(Cc_v - 1, 1))
            asym_z = -0.048 * vf * max(0.0, uc - 0.32) + 0.015 * math.sin(9.0 * uc * math.pi) * (vf ** 2.2)
            cp_v.P[ri, cj, 2] += asym_z

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_sea_green_mantle_train",
            "Flowing Deep-Viridian & Chalk-White Organic-Striped Voth Mantle Train",
            "back",
            cape_v,
        )
    )
    return items


# ===========================================================================================================
# 8. OUTFIT RECORDS (`M+F` FULL PARITY) & STRICT SELF-VERIFICATION
# ===========================================================================================================

def eguardo_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"egu_{s}_veteran_scarf_collar",
        "torso": f"egu_{s}_iziz_coat_lamellar",
        "gloves": f"egu_{s}_quilted_cuffs",
        "legs": f"egu_{s}_iziz_coat_skirts",
        "feet": f"egu_{s}_strapped_russet_boots",
        "hold": {"R": "egu_iziz_veteran_greatsword"},
        "role": "important_npc",
        "char_type": "important_npc",
        "beard": None,
        "beard_chance": 0.0,
        "ancestry": {"caucasian": 0.62, "asian": 0.24, "african": 0.14},
        "skin": ["#d49e84"],
        "hair": "short02" if s == "m" else "short03",
        "hair_colors": ["#1a1413"],
        "eye_colors": ["#2e231c"],
        "morph": {"muscle": 0.62, "weight": 0.26, "age": 0.28},
    }


def vizelia_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"viz_{s}_jade_hoop_earrings",
        "torso": f"viz_{s}_char_aina_mirror_panoply",
        "gloves": f"viz_{s}_studded_bracers_wraps",
        "legs": f"viz_{s}_brass_apron_terracotta_skirt",
        "feet": f"viz_{s}_cross_wrapped_boots",
        "hold": {"R": "viz_iziz_mirror_sabre"},
        "role": "important_npc",
        "char_type": "important_npc",
        "beard": None,
        "beard_chance": 0.0,
        "ancestry": {"asian": 0.52, "caucasian": 0.32, "african": 0.16},
        "skin": ["#c28f6c"],
        "hair": "hair_f3_01_high_coiled_top_bun" if s == "f" else "ponytail01",
        "hair_colors": ["#2b1d17"],
        "eye_colors": ["#2b1f19"],
        "morph": {"muscle": 0.56, "weight": 0.30, "proportion": 0.54},
    }


def henrix_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"hnx_{s}_gaulish_fur_cap_mustache",
        "torso": f"hnx_{s}_gaulish_torc_tartan_tunic",
        "gloves": f"hnx_{s}_archer_cuffs",
        "legs": f"hnx_{s}_gaulish_braccae_quiver",
        "feet": f"hnx_{s}_cuffed_leather_boots",
        "hold": {"L": "hnx_gaulish_carved_longbow"},
        "role": "pc",
        "char_type": "pc",
        "beard": None,
        "beard_chance": 0.0,
        "ancestry": {"caucasian": 0.90, "asian": 0.10},
        "skin": ["#e6bfa4"],
        "hair": "ponytail01",
        "hair_colors": ["#cfcbc2"],
        "eye_colors": ["#4a5d6e"],
        "morph": {"muscle": 0.64, "weight": 0.38, "age": 0.42},
    }


def darmodhi_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"drm_{s}_kettle_cap_muttonchops",
        "torso": f"drm_{s}_crimson_laced_surcoat",
        "gloves": f"drm_{s}_lilac_embroidered_cuffs",
        "legs": f"drm_{s}_lilac_wide_trousers",
        "feet": f"drm_{s}_shinwraps_buttoned_turnshoes",
        "back": f"drm_{s}_quiver_bow_pack",
        "hold": {"R": "drm_darmodhi_twin_spear", "L": "drm_darmodhi_clay_pipe"},
        "role": "pc",
        "char_type": "pc",
        "beard": None,
        "beard_chance": 0.0,
        "ancestry": {"caucasian": 0.56, "asian": 0.24, "african": 0.20},
        "skin": ["#d2a384"],
        "hair": "short02" if s == "m" else "short03",
        "hair_colors": ["#684735"],
        "eye_colors": ["#3b2a1e"],
        "morph": {"muscle": 0.62, "weight": 0.36, "age": 0.34},
    }


def voth_assassin_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"vth_{s}_teal_braid_tusk_veil",
        "torso": f"vth_{s}_striped_mantle_pectoral",
        "gloves": f"vth_{s}_silver_arm_bangles",
        "legs": f"vth_{s}_poison_gourd_tattered_skirt",
        "feet": f"vth_{s}_assassin_ash_wraps",
        "back": f"vth_{s}_sea_green_mantle_train",
        "hold": {"R": "vth_assassin_curved_glaive"},
        "role": "important_npc",
        "char_type": "important_npc",
        "beard": None,
        "beard_chance": 0.0,
        "ancestry": {"asian": 0.42, "caucasian": 0.38, "african": 0.20},
        "skin": ["#484c50", "#3e4246"],
        "hair": "ponytail01",
        "hair_colors": ["#16524a"],
        "eye_colors": ["#b8c6c8"],
        "morph": {"muscle": 0.78, "weight": 0.34, "proportion": 0.58},
    }


def _verify_all_outputs(
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 27 and len(female_items) == 27, (
        f"Expected 27M + 27F garments, got {len(male_items)}M + {len(female_items)}F"
    )
    assert len(props_list) == 7, f"Expected 7 bespoke props, got {len(props_list)}"

    for it in list(male_items) + list(female_items):
        glb_p = lib.GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.is_file() and glb_p.stat().st_size > 1024, f"Missing/empty garment GLB: {glb_p}"
        assert gsh_p.is_file() and gsh_p.stat().st_size > 64, f"Missing/empty gshapes: {gsh_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        assert "TANGENT" in at and "TEXCOORD_1" in at, f"{it['id']} missing TANGENT or TEXCOORD_1!"
        imgs = j.get("images", [])
        assert len(imgs) >= 3, f"{it['id']} has fewer than 3 PBR textures!"
        for im_m in imgs:
            assert im_m.get("mimeType") == "image/jpeg", f"{it['id']} image {im_m.get('name')} is not JPEG!"
            bv = j["bufferViews"][im_m["bufferView"]]
            sz = Image.open(io.BytesIO(bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))).size
            nm = str(im_m.get("name", ""))
            if nm.endswith("_orm"):
                assert sz == (512, 512), f"{it['id']} ORM size {sz} != (512, 512)"
            else:
                assert sz == (1024, 1024), f"{it['id']} {nm} size {sz} != (1024, 1024)"
        if it["id"].endswith("_striped_mantle_pectoral"):
            assert it.get("open_torso") is True, f"{it['id']} missing open_torso=True!"
            assert "Human.nipple" not in it.get("hide_parts", []), f"{it['id']} hides Human.nipple despite open_torso!"
        if it["id"].endswith("_teal_braid_tusk_veil"):
            assert it.get("covers_hair") is True and it.get("covers_face") is True, f"{it['id']} missing covers_hair/covers_face!"
        if it["slot"] != "head" and j.get("skins"):
            skin = j["skins"][0]
            n_names = [nd.get("name", "") for nd in j.get("nodes", [])]
            j_names = [n_names[ji] for ji in skin.get("joints", [])]
            h_slots = [idx for idx, nm in enumerate(j_names) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
            if h_slots:
                Ja = glbio.accessor(j, b, at["JOINTS_0"])
                Wa = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad = int((np.isin(Ja, h_slots) & (Wa > 0)).any(axis=1).sum())
                assert bad == 0, f"{it['id']} ({it['slot']}) has {bad} vertices with Head bone weight!"

    bow_checked = False
    pipe_checked = False
    for pr in props_list:
        p_glb = lib.GODOT_CHAR_DIR / pr["glb"]
        assert p_glb.is_file() and p_glb.stat().st_size > 1024, f"Missing/empty prop GLB: {p_glb}"
        j, b = glbio.read_glb(p_glb.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        assert "TANGENT" in at and "TEXCOORD_1" in at, f"{pr['id']} missing TANGENT or TEXCOORD_1!"
        for im_m in j.get("images", []):
            assert im_m.get("mimeType") == "image/jpeg", f"{pr['id']} image {im_m.get('name')} is not JPEG!"
            bv = j["bufferViews"][im_m["bufferView"]]
            sz = Image.open(io.BytesIO(bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))).size
            nm = str(im_m.get("name", ""))
            if nm.endswith("_orm"):
                assert sz == (512, 512), f"{pr['id']} ORM size {sz} != (512, 512)"
            else:
                assert sz == (1024, 1024), f"{pr['id']} {nm} size {sz} != (1024, 1024)"
        if pr["id"] == "hnx_gaulish_carved_longbow":
            assert pr.get("string") == [0, 0.78, -0.10, 0, -0.78, -0.10], f"Bad bow string: {pr.get('string')}"
            assert pr.get("arrow") == "arrow" and pr.get("arrow_arm") == 1.65, f"Bad bow arrow meta: {pr}"
            P_bow = glbio.accessor(j, b, at["POSITION"])
            chord_verts = int(((np.abs(P_bow[:, 1]) < 0.45) & (P_bow[:, 2] < -0.065)).sum())
            assert chord_verts == 0, f"Static bowstring vertices detected on hnx_gaulish_carved_longbow ({chord_verts})!"
            bow_checked = True
        if pr["id"] == "drm_darmodhi_clay_pipe":
            assert pr.get("grip") == "pinch" and pr.get("upright") == [0, 1, 0], f"Bad pipe meta: {pr}"
            pipe_checked = True
    assert bow_checked, "hnx_gaulish_carved_longbow missing from props_list!"
    assert pipe_checked, "drm_darmodhi_clay_pipe missing from props_list!"


def main() -> None:
    t0 = time.perf_counter()
    for mk, rel in HERO_PATTERNS.items():
        ap = lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None, f"Missing pattern sheet for {mk}: {rel}"

    orig_slim = gnat.compact_and_slim_v2_glb

    def _slim_keep_1k(glb_path: Path, recompress_bloated_jpegs: bool = False, slot: str = "") -> int:
        return orig_slim(glb_path, recompress_bloated_jpegs=False, slot=slot)

    gnat.compact_and_slim_v2_glb = _slim_keep_1k
    try:
        with lib.cultural_motif_scope(HERO_HEX, {}, custom_fn=_hero_motif):
            if hasattr(gnat, "_MOTIF_TO_PATTERN_REL"):
                gnat._MOTIF_TO_PATTERN_REL.update(HERO_PATTERNS)

            print("[Batch B Heroes] Building 7 bespoke 1K PBR hero weapons & props...")
            props_list = build_hero_props()

            print("[Batch B Heroes] Compiling 27 mpfb_male hero garments...")
            set_body("mpfb_male")
            male_items = (
                build_eguardo_for_sex("m")
                + build_vizelia_for_sex("m")
                + build_henrix_for_sex("m")
                + build_darmodhi_for_sex("m")
                + build_voth_assassin_for_sex("m")
            )

            print("[Batch B Heroes] Compiling 27 mpfb_female hero garments...")
            set_body("mpfb_female")
            female_items = (
                build_eguardo_for_sex("f")
                + build_vizelia_for_sex("f")
                + build_henrix_for_sex("f")
                + build_darmodhi_for_sex("f")
                + build_voth_assassin_for_sex("f")
            )
    finally:
        gnat.compact_and_slim_v2_glb = orig_slim

    _verify_all_outputs(male_items, female_items, props_list)

    tier_patches = [
        {
            "people_id": "izani",
            "tier_id": "npc_eguardo_iziz",
            "share": 0.0,
            "char_type": "important_npc",
            "beard_chance": 0.0,
            "label": "Eguardo · Iziz Veteran Quest-Giver (NPC)",
            "male": eguardo_outfit("m"),
            "female": eguardo_outfit("f"),
        },
        {
            "people_id": "izani",
            "tier_id": "npc_vizelia_iziz",
            "share": 0.0,
            "char_type": "important_npc",
            "primary_sex": "female",
            "beard_chance": 0.0,
            "label": "Vizelia · Iziz Mirror-Cuirass Quest-Giver (NPC)",
            "male": vizelia_outfit("m"),
            "female": vizelia_outfit("f"),
        },
        {
            "people_id": "talovolci",
            "tier_id": "pc_henrix_talovolci",
            "share": 0.0,
            "char_type": "pc",
            "beard_chance": 0.0,
            "label": "Henrix · Gaulish-Talovolci Longbowman (PC)",
            "male": henrix_outfit("m"),
            "female": henrix_outfit("f"),
        },
        {
            "people_id": "jimjam",
            "tier_id": "pc_darmodhi_jimjam",
            "share": 0.0,
            "char_type": "pc",
            "beard_chance": 0.0,
            "label": "Darmodhi · Jimjam Twin-Spear Mercenary (PC)",
            "male": darmodhi_outfit("m"),
            "female": darmodhi_outfit("f"),
        },
        {
            "people_id": "voth_arcologies",
            "tier_id": "npc_voth_assassin",
            "share": 0.0,
            "char_type": "important_npc",
            "beard_chance": 0.0,
            "skin": ["#484c50", "#3e4246"],
            "label": "Voth Assassin · Arcology Veil-Blade Stalker (NPC)",
            "male": voth_assassin_outfit("m"),
            "female": voth_assassin_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="izani",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_eguardo_vizelia_henrix_darmodhi_voth",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
