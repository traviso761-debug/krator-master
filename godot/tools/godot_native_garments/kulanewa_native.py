#!/usr/bin/env python3
"""Godot-Native Kulanewa Free-Towns (`"kulanewa"`) — 12 Symmetric M+F 1K PBR Tiers (`144` Pieces) & 3 Named Heroes/PCs
(`godot/tools/godot_native_garments/kulanewa_native.py`).

Implements the canonical 3-style Kulanewa cultural gradient (`kits/kulanewa/PLAN.md` & `kits/kulanewa/src/26k-kit.js`):
  1. `karum` (*Kaarum-Linna Suurgild* Syndicates — 4 Tiers, `0.35` share):
       - `karum_wharf_rigger`    (*Kiyomizu* crane-wharf stevedore & timber raftsman)
       - `karum_ampala_scribe`   (64-sign `ampala-kiri` clay-envelope notary & `raha` factor)
       - `karum_suurgild_syndic` (joint-stock *osakott* merchant-banker alderman in Baltic amber *sõlg* & marten *šuba*)
       - `karum_pavise_captain`  (hired syndicate keep-guard equipping `kur_rep_*` arms)
  2. `ikki` (*Ilma-Kuluuna Talku-Küla* Covenant-Communes — 4 Tiers, `0.36` share):
       - `ikki_talku_communard`  (zero-usury *Talku-Ait* granary & sanctuary steward)
       - `ikki_sampo_bellfounder`(`valge-vask` dual-wheel *Sampo* hydro-forge & *Kellakoda* bell-founder)
       - `ikki_vanem_elder`      (elected *Vanem* lay-elder in *Uncrowned Bell* covenant stole & `kl_ikki_uncrowned_bell`)
       - `ikki_maleva_pikeman`   (`MC-12` *Uncrowned Bell* foundry pikeman/naginata & petardier equipping `kur_ikki_*`)
  3. `suudme` (*Suudme-Kaarum / Sūmi-Kārum* Assimilated Estuary Towns — 4 Tiers, `0.29` share):
       - `suudme_tide_pilot`     (*Tooka-Hoov* pontoon-ward boatman & estuary pilot)
       - `suudme_clearing_broker`(*Suudme-Kaarum* bimetallic `paktong` & lapis-silk treaty factor)
       - `suudme_kellakoda_cantor`(octagonal *Bell-Mondop* liturgical timekeeper & truce witness)
       - `suudme_treaty_marine`  (estuary *Uktena*-crested heavy guard equipping `kur_suud_*`)
  + 3 Named Hero/PC Presets (`named_characters` + `0.0`-share preset tiers strictly last):
       - `hero_suurgild_high_syndic`   (*Suurgild* High Syndic — Alderman Lembit Merevaik)
       - `hero_uncrowned_bell_marshal` (*Talku-Küla* *Uncrowned Bell* *Vanem* Marshal `MC-12` — Ilmar Raudkell)
       - `pc_suudme_treaty_envoy`      (*Suudme-Kaarum* Treaty Envoy PC — Aino Tooka-Vanem)

Strict Rig, PBR & File Ownership Guarantees:
  - Clamp `torso` `z <= core.TOP - 0.008`, `0` `Head`/`face_*` bone weights on all non-`head` slots
  - Two-surface `_dorsal_pad` + `5x7` open patch (`has_back_cape = True`) on rigid packs, monotonic `_dorsal_cape` on cloaks
  - Spherical `forged_skull_bowl` + `solidify_plate_grid` on helmets & hats (zero ogive spires, zero paper-thin metal)
  - `1024x1024` JPEG Q95 Albedo + `1024x1024` JPEG Q95 Normal + `512x512` 4:4:4 JPEG Q95 ORM across all 144 `.glb`s
  - Writes ONLY `godot/data/characters/pieces/{mpfb_male,mpfb_female}/kln_*` and `out/kulanewa_manifest.json`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor, as_completed
from contextlib import contextmanager
import copy
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as gpaint  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import full_gloves, sleeve, trousers  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import crown_band, brim, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402


CULTURE_ID = "kulanewa"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# 1. CANONICAL KULANEWA 3-ZONE PALETTE, REAL ON-DISK PATTERNS & CUSTOM MIXED-ORM PBR HOOKS
# ===========================================================================================================

KLN_PALETTE_HEX: Dict[str, str] = {
    # --- Zone 1: `karum` (*Kaarum-Linna Suurgild* Syndicates — Baltic Indigo, Charcoal, Madder, Amber, Marten, Paktong) ---
    "kln_karum_indigo":    "#1f3564",  # Deep Finnic-Baltic woad/indigo fulled wool (`SVPAL.silkIndigo` / wool)
    "kln_karum_navy":      "#152447",  # Dark storm-reach indigo shadow
    "kln_karum_charcoal":  "#2c3038",  # Soot-stone charcoal wool (`SVPAL.sootstone`)
    "kln_karum_madder":    "#982622",  # Baltic madder-crimson alderman broadcloth & velvet (`SVPAL.crimson`)
    "kln_karum_crimson":   "#b02e28",  # Rich Suurgild banner crimson
    "kln_baltic_amber":    "#dc962c",  # Translucent fossil Baltic amber *merevaik* (`SVPAL.amber`)
    "kln_amber_cognac":    "#b86218",  # Deep cognac amber cabochon core
    "kln_marten_fur":      "#4f3524",  # Sheared pine-marten / sable *šuba* fur trim
    "kln_marten_cream":    "#cbb696",  # Pale birch-bark & throat-fur highlight
    "kln_paktong":         "#cfd3d8",  # Brushed `valge-vask` / `paktong` nickel-brass (`SVPAL.paktong` / `nickel`)
    "kln_syndic_steel":    "#8e98a4",  # Kaarum keep-guard brushed steel plate
    "kln_willow_sage":     "#689454",  # Kuruneva Republican `kur_rep_*` willow-stream livery match
    "kln_makie_gold":      "#ddb24a",  # Kuruneva `kur_rep_*` maki-e sun-umbo gold match
    # --- Zone 2: `ikki` (*Ilma-Kuluuna Talku-Küla* Communes — Oat Linen, Slate, Bog-Rust, Foundry Pigskin, Valge-Vask) ---
    "kln_talku_oat":       "#d6ccb8",  # Austere undyed *Talku* flax-linen (`SVPAL.plain`)
    "kln_talku_ecru":      "#ebe4d4",  # Bleached parish covenant stole linen (`SVPAL.kura`)
    "kln_ikki_slate":      "#434b56",  # *Musta-Jõgi* slate-dyed commune wool (`SVPAL.slate`)
    "kln_ikki_soot":       "#23262c",  # *Sampo* coal & bog-iron soot black (`SVPAL.coal`)
    "kln_ikki_rust":       "#8f3f29",  # Bog-iron rust / kiln-brick madder (`SVPAL.kilnbrick`)
    "kln_foundry_leather": "#4a3020",  # Heavy *Sampo* hydro-forge pigskin apron leather
    "kln_birch_tan":       "#b89664",  # Woven birch-bark *toht* & hemp cordage
    "kln_valge_vask":      "#dce2e8",  # Bright cast white-bronze / Arch-nickel *Uncrowned Bell* metal (`SVPAL.nickel`)
    "kln_bell_bronze":     "#9e743c",  # Cast *Kellakoda* bell-bronze (`SVPAL.bronze`)
    # --- Zone 3: `suudme` (*Suudme-Kaarum* Estuary Towns — Lapis Glaze, Celadon-Emerald, Saffron Silk, Gilt, Teak) ---
    "kln_suud_lapis":      "#1b498c",  # Lower-Ria Babylonian glazed Ishtar-cobalt silk (`SVPAL.cobalt`)
    "kln_suud_cobalt_dk":  "#122e5e",  # Deep Ria Sound lapis shadow
    "kln_suud_celadon":    "#4e987e",  # *Piliika* celadon glazed border (`SVPAL.celadon`)
    "kln_suud_emerald":    "#248c68",  # `kur_suud_*` emerald shield/arrow livery match (`SVPAL.emerald`)
    "kln_suud_saffron":    "#e4a428",  # Shimmering *Suudme* saffron treaty-silk (`SVPAL.saffron`)
    "kln_suud_gilt":       "#e6b83c",  # Bimetallic *Uktena-Kell* repoussé gilt (`SVPAL.gilt`)
    "kln_suud_travertine": "#ded3ba",  # *Saunakoda-Sala* warm travertine cream (`SVPAL.travertine`)
    "kln_suud_teak":       "#52321c",  # *Ruan-Thai* dark teak & oiled deck leather (`SVPAL.teak`)
}

KLN_PATTERNS: Dict[str, str] = {
    "kln_paktong_wave":   "fleet-born/paktong-wave-scale",
    "kln_catechu_ring":   "fleet-born/catechu-three-ring-border",
    "kln_seve_batik":     "fleet-born/seve-bleue-batik",
    "kln_rep_form_a":     "republic/folk-formline-a",
    "kln_rep_form_b":     "republic/folk-formline-b",
    "kln_rep_borten":     "republic/saxon-borten-festive",
    "kln_rep_ryasy":      "republic/streltsy-ryasy-braid",
    "kln_rep_triskelion": "republic/sword-triskelion-wool",
    "kln_shum_kattu":     "shumari/kattu-frieze",
    "kln_shum_tiraz":     "shumari/sumaru-kattu-tiraz",
    "kln_shum_ablaq":     "shumari/ablaq-mamluk-silk",
    "kln_shum_urushi":    "shumari/urushi-crimson-lamellar",
    "kln_hl_cloud_lotus": "highlands/frieze-cloud-lotus",
    "kln_hl_teal_gold":   "highlands/frieze-teal-gold",
    "kln_hkn_lamellar":   "hueru-kuran/baleen-nephrite-lamellar",
}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _custom_kln_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Synthesize bespoke Kulanewa Finnic-Rian motifs (`1.0 - u` handedness safe, zero cross-cultural glyph borrowing)."""
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    v = (np.arange(H, dtype=np.float64)[:, None] + 0.5) / H
    u_raw = (np.arange(W, dtype=np.float64)[None, :] + 0.5) / W
    u = 1.0 - u_raw
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if base == "kln_kaheksakand_solg":
        # Finnic-Baltic 8-pointed morning-star (*kaheksakand* / *auseklis*) woven belt & *sõlg* amber-dot frieze
        nx = max(4.0, round(7.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        cv = v - 0.5
        ax, ay = np.abs(cu) * 2.2, np.abs(cv) * 2.2
        oct_star = ((ax < 0.72) & (ay < 0.24)) | ((ay < 0.72) & (ax < 0.24)) | ((ax + ay) < 0.76)
        hole = (ax + ay) < 0.26
        amber_core = np.hypot(cu * 2.2, cv * 2.2) < 0.16
        rail = (v < 0.10) | (v > 0.90)
        c_amb = np.asarray(gnat.srgb_hex_to_lin("#dc962c"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(((oct_star & (~hole)) | rail)[..., None], fg_c, out)
        out = np.where(amber_core[..., None], c_amb, out)
        return np.clip(out, 0.0, 1.0)

    if base == "kln_uncrowned_bell_crest":
        # *Ilma-Kuluuna Kell* (The Uncrowned Bell): shorn flat-topped bell silhouette + runo chevron waves
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        flare_w = 0.12 + 0.20 * np.clip((v - 0.26) / 0.48, 0.0, 1.0) ** 1.35
        bell = (v >= 0.26) & (v <= 0.74) & (np.abs(cu) <= flare_w)
        # Deliberately flat shorn top bar (`v = 0.20..0.25`) — NO crown!
        shorn_bar = (v >= 0.19) & (v <= 0.25) & (np.abs(cu) <= 0.16)
        clapper = np.hypot(cu * 1.8, (v - 0.79) * 1.8) < 0.075
        chev = np.abs((v - 0.10) - 0.04 * (1.0 - 2.0 * np.abs(((u * nx * 2.0) % 1.0) - 0.5))) < 0.025
        rail = (v > 0.90) | chev
        m = (bell | shorn_bar | clapper | rail)
        return np.clip(np.where(m[..., None], fg_c, bg_c), 0.0, 1.0)

    if base == "kln_uktena_mondop_frieze":
        # *Suudme-Kaarum* syncretic 5-headed *Uktena* river-serpent & *Bell-Mondop* glazed lotus border
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        c_em = np.asarray(gnat.srgb_hex_to_lin("#248c68"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        coil = (v >= 0.42) & (v <= 0.86) & (np.abs(cu - 0.12 * np.sin(v * 10.0)) < 0.075)
        out = np.where(coil[..., None], c_em, out)
        for ang_h in (-0.42, -0.21, 0.0, 0.21, 0.42):
            hx = ang_h * 0.65
            hy = 0.26 + 0.16 * (ang_h * ang_h)
            hd = np.hypot((cu - hx) * 1.7, (v - hy) * 1.5) < 0.070
            nk = (v >= hy) & (v <= 0.46) & (np.abs(cu - hx * (1.0 - 0.5 * (v - hy) / 0.22)) < 0.028)
            out = np.where((hd | nk)[..., None], fg_c, out)
        out = np.where(((v < 0.08) | (v > 0.92))[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    return None


def pbr_maleva_valgevask_brigandine() -> Callable[[int, int], Dict[str, Any]]:
    """Single-wall mixed ORM for `ikki` *Maleva* brigandine: matte bog-slate wool/pigskin (`rough=0.82, metal=0.0`)
    riveted with overlapping `valge-vask` white-bronze & blued-iron lames (`metal=0.92, rough=0.25`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        n_rows = 8.0
        rv = (v * n_rows) % 1.0
        ri = np.floor(v * n_rows)
        cu = ((u * 16.0) + 0.5 * (ri % 2.0)) % 1.0
        in_lame = (rv > 0.16) & (rv < 0.86) & (cu > 0.07) & (cu < 0.93)
        rivet = np.hypot(cu - 0.5, rv - 0.30) < 0.085
        is_trim = (ri == 0) | (ri == n_rows - 1)

        c_cloth = _lin("#3c444e")
        c_iron = _lin("#343a44")
        c_vask = _lin("#d6dce2")
        c_cord = _lin("#8f3f29")
        lace = (~in_lame) & (np.abs(cu - 0.5) < 0.12)

        plate_c = np.where(is_trim[..., None], c_vask[None, None, :], c_iron[None, None, :])
        alb = np.where(in_lame[..., None], plate_c, c_cloth[None, None, :])
        alb = np.where(lace[..., None], c_cord[None, None, :], alb)
        alb = np.where(rivet[..., None], c_vask[None, None, :], alb)

        rgh = np.where(rivet | (in_lame & is_trim), 0.23, np.where(in_lame, 0.31, 0.84)).astype(np.float32)
        met = np.where(rivet | in_lame, 0.93, 0.00).astype(np.float32)
        hgt = np.where(rivet, 0.94, np.where(in_lame, 0.68 - 0.12 * rv, 0.28)).astype(np.float32)
        ao = np.where((~in_lame) & (rv <= 0.18), 0.62, 0.95).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def pbr_suudme_paktong_lapis_scale() -> Callable[[int, int], Dict[str, Any]]:
    """Single-wall mixed ORM for `suudme_treaty_marine`: bimetallic `paktong` (`metal=0.95, rough=0.22`) & gilt
    wave-scales alternating with glossy Babylonian lapis-cobalt & emerald glazed registers (`metal=0.0, rough=0.15, cc=0.88`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        n_rows = 9.0
        rv = (v * n_rows) % 1.0
        ri = np.floor(v * n_rows).astype(np.int32)
        cu = ((u * 18.0) + 0.5 * (ri % 2)) % 1.0
        d_sc = np.hypot((cu - 0.5) / 0.46, (rv - 0.42) / 0.48)
        in_sc = d_sc <= 1.0
        rim_sc = in_sc & (d_sc > 0.80)
        is_glaze_row = (ri % 3) == 1

        c_pak = _lin("#d6dce2")
        c_glt = _lin("#e6b83c")
        c_lap = _lin("#18448a")
        c_emr = _lin("#248c68")
        c_silk = _lin("#122a54")

        glz_c = np.where(((ri // 3) % 2 == 0)[..., None], c_lap[None, None, :], c_emr[None, None, :])
        sc_col = np.where(rim_sc[..., None], c_glt[None, None, :], np.where(is_glaze_row[..., None], glz_c, c_pak[None, None, :]))
        alb = np.where(in_sc[..., None], sc_col, c_silk[None, None, :])

        rgh = np.where(~in_sc, 0.68, np.where(rim_sc, 0.21, np.where(is_glaze_row, 0.15, 0.23))).astype(np.float32)
        met = np.where(~in_sc, 0.00, np.where(rim_sc, 0.95, np.where(is_glaze_row, 0.02, 0.95))).astype(np.float32)
        hgt = np.where(rim_sc, 0.86, np.where(in_sc, 0.72, 0.26)).astype(np.float32)
        ao = np.where(~in_sc, 0.64, 0.96).astype(np.float32)
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "ao": ao,
            "normal_strength": 3.1,
            "clearcoat": [0.86, 0.08],
        }
    return _fn


@contextmanager
def kln_compiler_scope():
    """Install Kulanewa palette, on-disk patterns, `custom_pbr_fn` mixed-ORM support, AND strict `1024x1024` JPEG Q95
    Albedo + Normal + `512x512` 4:4:4 JPEG Q95 ORM encoding (preserving full `1024x1024` across all 6 slots!)."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_solid = gnat._auto_solidify_legacy_open_armor
    orig_slim = gnat.compact_and_slim_v2_glb

    def _wrapped_solid(parts, slot, culture):
        out_p, n_sol = orig_solid(parts, slot, culture)
        for src_p, dst_p in zip(parts, out_p):
            if hasattr(src_p, "custom_pbr_fn") and not hasattr(dst_p, "custom_pbr_fn"):
                dst_p.custom_pbr_fn = getattr(src_p, "custom_pbr_fn")
        return out_p, n_sol

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        touched = False
        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.0)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, 0.85)
                if res.get("clearcoat"):
                    meta["clearcoat"] = list(res["clearcoat"])
            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    def _no_downscale_slim(glb_path: Path, recompress_bloated_jpegs: bool = False, slot: str = "") -> int:
        # Keep full 1024x1024 Albedo/Normal on all slots (`recompress_bloated_jpegs=False`) while still stripping `_VIDX`
        # and quantizing `WEIGHTS_0`/`TEXCOORD_0`!
        return orig_slim(glb_path, recompress_bloated_jpegs=False, slot=slot)

    with lib.cultural_motif_scope(KLN_PALETTE_HEX, KLN_PATTERNS, custom_fn=_custom_kln_motif):
        gnat._auto_solidify_legacy_open_armor = _wrapped_solid
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        gnat.compact_and_slim_v2_glb = _no_downscale_slim
        try:
            yield
        finally:
            gnat._auto_solidify_legacy_open_armor = orig_solid
            gnat.synthesize_godot_native_pbr_atlas = orig_synth
            gnat.compact_and_slim_v2_glb = orig_slim


# ===========================================================================================================
# 2. RIG-SAFE & LAYER-SAFE GEOMETRY PRIMITIVES (`z <= core.TOP - 0.008`, `0` Head/Face Weights, Two-Surface Back)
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
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _rewrite_glb_blobs(glb_path: Path, j: Dict[str, Any], b: bytes, blobs: Dict[int, bytes]) -> None:
    buf_parts, off = [], 0
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        o = v_bv.get("byteOffset", 0)
        data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def _enforce_glb_rig_and_q95(glb_path: Path, slot: str, top_z: float) -> None:
    """Post-compile enforcer on every `kln_*` `.glb`:
      1. Clamps `slot == 'torso'` GLB `Y` (`build Z`) strictly `<= top_z - 0.008`
      2. Strips 100% of `Head` and `face_*` bone weights on all non-`head` slots (`-> Spine2`)
      3. Re-encodes `1024x1024` Albedo/Normal as JPEG Q95 and `512x512` ORM as 4:4:4 JPEG Q95.
    """
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    blobs: Dict[int, bytes] = {}

    # 1. Clamp `torso` build-space Z (`GLB Y`) <= top_z - 0.0082
    if slot == "torso":
        pos_acc_i = at["POSITION"]
        P_arr = glbio.accessor(j, b, pos_acc_i).astype(np.float32).copy()
        y_cap = float(top_z) - 0.0082
        if float(P_arr[:, 1].max()) > y_cap:
            P_arr[:, 1] = np.minimum(P_arr[:, 1], y_cap)
            pos_acc = j["accessors"][pos_acc_i]
            pos_acc["min"] = [float(x) for x in P_arr.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P_arr.max(axis=0)]
            blobs[pos_acc["bufferView"]] = np.ascontiguousarray(P_arr).tobytes()

    # 2. Strip 100% of `Head` and `face_*` bone weights on non-`head` slots
    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
        forbid_indices = {
            idx for idx, nm in enumerate(jnames)
            if nm == "Head" or nm.startswith("face_") or nm in ("LeftEye", "RightEye", "Jaw")
        }
        if forbid_indices and "Spine2" in jnames:
            sp2_idx = jnames.index("Spine2")
            JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
            bad_mask = np.isin(JJ, list(forbid_indices)) & (WW_raw > 0)
            if bad_mask.any():
                is_u8 = (w_acc.get("componentType") == 5121)
                WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                for r_i in np.nonzero(bad_mask.any(axis=1))[0]:
                    add_sp2 = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) in forbid_indices and WW[r_i, c_i] > 0.0:
                            add_sp2 += float(WW[r_i, c_i])
                            WW[r_i, c_i] = 0.0
                            JJ[r_i, c_i] = sp2_idx
                    sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
                    if sp2_cols:
                        tot = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
                        for c_i in sp2_cols:
                            WW[r_i, c_i] = 0.0
                        WW[r_i, sp2_cols[0]] = tot
                    else:
                        mc = int(np.argmin(WW[r_i]))
                        JJ[r_i, mc] = sp2_idx
                        WW[r_i, mc] = add_sp2
                # Also scrub any zero-weight slot still pointing at a forbidden joint index!
                for r_i in np.nonzero(np.isin(JJ, list(forbid_indices)).any(axis=1))[0]:
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) in forbid_indices:
                            JJ[r_i, c_i] = sp2_idx
                WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
                j_acc = j["accessors"][at["JOINTS_0"]]
                blobs[j_acc["bufferView"]] = np.ascontiguousarray(
                    JJ.astype(np.uint16 if j_acc["componentType"] == 5123 else np.uint8)
                ).tobytes()
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    # 3. Ensure `1024x1024` JPEG Q95 Albedo + Normal and `512x512` 4:4:4 JPEG Q95 ORM
    for im_meta in j.get("images", []):
        if im_meta.get("mimeType") == "image/jpeg":
            ibv = im_meta["bufferView"]
            bv = j["bufferViews"][ibv]
            raw = blobs.get(ibv, bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))
            nm = str(im_meta.get("name", ""))
            im = Image.open(io.BytesIO(raw)).convert("RGB")
            buf = io.BytesIO()
            if nm.endswith("_orm"):
                if im.size != (512, 512):
                    im = im.resize((512, 512), Image.LANCZOS)
                im.save(buf, "JPEG", quality=95, subsampling=0, optimize=True)
            else:
                if im.size != (1024, 1024):
                    im = im.resize((1024, 1024), Image.LANCZOS)
                im.save(buf, "JPEG", quality=95, subsampling=1, optimize=True)
            blobs[ibv] = buf.getvalue()

    _rewrite_glb_blobs(glb_path, j, b, blobs)


import tempfile

_KLN_CACHE_DIR = Path(tempfile.gettempdir()) / "krator_kln_v2_cache_r1"


def compile_kln_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("kln_m_", "kln_f_")), f"Invalid Kulanewa GID prefix: {gid}"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _KLN_CACHE_DIR / f"{body_id}_{gid}.json"
    if "--rebuild" not in sys.argv and cache_f.exists() and glb_expected.exists() and gsh_expected.exists():
        if glb_expected.stat().st_size > 8192 and gsh_expected.stat().st_size > 128:
            try:
                return json.loads(cache_f.read_text(encoding="utf-8"))
            except Exception:
                pass

    flat_pts = _flat(parts)
    top_z = float(core.TOP)

    if slot == "torso":
        z_cap = top_z - 0.009
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                pt.P[..., 2] = np.minimum(pt.P[..., 2], z_cap)
    elif slot not in ("head", "back"):
        z_cap = top_z - 0.009
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                med = np.abs(pt.P[..., 0]) <= 0.115
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])

    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    _enforce_glb_rig_and_q95(GODOT_CHAR_DIR / ent["glb"], slot=slot, top_z=top_z)
    try:
        _KLN_CACHE_DIR.mkdir(parents=True, exist_ok=True)
        tmp_cf = cache_f.with_suffix(".tmp")
        tmp_cf.write_text(json.dumps(ent), encoding="utf-8")
        tmp_cf.replace(cache_f)
    except Exception:
        pass
    return ent


def _spherical_cloth_bowl(name: str, paint: Any, f_brow: float = 0.63, f_low: float = -0.08, ease: float = 0.0185, bulge: float = 0.0) -> Part:
    """Spherical mid-cranium cloth/felt/velvet skull-cap (`pf.forged_skull_bowl` geometry while preserving exact cloth/fur `paint`!)."""
    bowl = pf.forged_skull_bowl(name, paint, f_brow=f_brow, f_low=f_low, ease=ease, medial_comb=0.0012)
    bowl.paint = dict(paint)
    if abs(bulge) > 1e-4:
        hc = bowl.P.mean(axis=(0, 1))
        for ri in range(1, bowl.P.shape[0] - 1):
            uf = math.sin((ri / float(bowl.P.shape[0] - 1)) * math.pi)
            dv = bowl.P[ri] - hc[None, :]
            dv[:, 2] *= 0.35
            dl = np.maximum(np.linalg.norm(dv, axis=1, keepdims=True), 1e-6)
            bowl.P[ri] += (dv / dl) * (bulge * uf)
    return bowl


def _extrude_nape_drape(name: str, bowl: Part, paint: Any, drop: float = 0.056, flare: float = 0.022) -> Part:
    """Extrude posterior occipital cloth/fur nape-curtain from `bowl.P[0]` (stays cleanly above `core.TOP` / scapulae)."""
    base_ring = bowl.P[0]
    Cn = base_ring.shape[0]
    angs = np.linspace(0.0, 2.0 * math.pi, Cn, endpoint=False)
    d_bk = ((angs - 1.5 * math.pi + math.pi) % (2.0 * math.pi)) - math.pi
    cols = np.nonzero(np.abs(d_bk) <= 0.35 * math.pi)[0]
    cols = cols[np.argsort(d_bk[cols])]
    arc = base_ring[cols].copy()
    hc = bowl.P.mean(axis=(0, 1))
    Q = np.zeros((5, len(cols), 3), dtype=np.float64)
    for ri, fr in enumerate(np.linspace(0.0, 1.0, 5)):
        for ji in range(len(cols)):
            um = math.sin((ji / float(max(len(cols) - 1, 1))) * math.pi)
            rv = np.array([arc[ji, 0] - hc[0], arc[ji, 1] - hc[1], 0.0])
            rv /= max(float(np.linalg.norm(rv)), 1e-6)
            Q[ri, ji] = arc[ji] + np.array([0.0, 0.0, -drop * fr * (0.65 + 0.35 * um)]) + rv * (flare * (fr ** 1.25))
    pt = Part(name, Q, False, ["body"] * 5, paint, rigid_joint="Head")
    return pt


def _head_crown_finial(name: str, bowl: Part, paint: Any, radius: float = 0.022, thick: float = 0.012, n: int = 12) -> Part:
    """Seat a crown finial rosette directly onto `bowl`'s zenith ring (`+2.5 mm` proud -> zero float on M & F!)."""
    a, _, up, bk, _ = head_frame()
    fwd = -bk
    zen = bowl.P[-1].mean(axis=0).copy()
    return rosette(name, zen + up * 0.0025, up, fwd, radius=radius, paint=paint, n=n, thick=thick, rigid_joint="Head")


def _head_brow_badge(name: str, host_parts: Any, paint: Any, radius: float = 0.021, thick: float = 0.008, n: int = 12) -> Part:
    """Seat a forehead badge/jewel directly onto the front surface of `host_parts` (`+3.0 mm` proud -> zero float!)."""
    a, b, up, bk, _ = head_frame()
    fwd = -bk
    tgt = a + (b - a) * 0.72 + fwd * 0.14
    p_hit, _ = lib.anchor_on_part(host_parts, tgt, sink=-0.0030)
    # Force exact sagittal symmetry (`x == a[0]`)
    p_sym = np.array([float(a[0]), float(p_hit[1]), float(p_hit[2])], dtype=np.float64)
    return rosette(name, p_sym, fwd, up, radius=radius, paint=paint, n=n, thick=thick, rigid_joint="Head")


def _solg_sternum_brooch(name: str, host_parts: Any, rim_paint: Any, gem_paint: Any, z_frac: float = 0.72, radius: float = 0.028) -> List[Part]:
    """Snap a circular Finnic-Baltic *sõlg* brooch or *Uktena-Kell* medallion directly onto midline chest surface (`+4 mm` proud)."""
    surf = lib.dense_surface_pts(host_parts)
    z_tgt = core.WAIST + z_frac * ((core.TOP - 0.02) - core.WAIST)
    c_sp = spine_at(z_tgt)
    y_front = float(c_sp[1]) - 0.14
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 2] - z_tgt) <= 0.022) & (np.abs(surf[:, 0] - c_sp[0]) <= 0.022) & (surf[:, 1] < c_sp[1])
        if m.any():
            y_front = float(surf[m, 1].min())
    p_ctr = np.array([float(c_sp[0]), y_front - 0.0042, z_tgt], dtype=np.float64)
    out_n = np.array([0.0, -1.0, 0.06], dtype=np.float64)
    out_n /= np.linalg.norm(out_n)
    side_x = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    rim = rosette(f"{name}_rim", p_ctr, out_n, side_x, radius=radius, paint=rim_paint, n=16, thick=0.007)
    gem = rosette(f"{name}_gem", p_ctr + out_n * 0.0045, out_n, side_x, radius=radius * 0.56, paint=gem_paint, n=14, thick=0.007)
    for pt in (rim, gem):
        pt.role = "band"
        pt.no_conform = True
    return [rim, gem]


def _hip_pouch(name: str, host_belt: Part, paint: Any, side_sgn: float = -1.0) -> Part:
    """Sculpted belt pouch / ledger case seated `+10 mm` proud on hip flank (`side_sgn=-1` right hip, `+1` left hip)."""
    ring = host_belt.P[host_belt.P.shape[0] // 2]
    c2 = spine_at(core.WAIST)[:2]
    udir = np.array([side_sgn * 0.88, -0.46], dtype=np.float64)
    udir /= np.linalg.norm(udir)
    rel = ring[:, :2] - c2[None, :]
    idx = int(np.argmax((rel @ udir) / np.maximum(np.hypot(rel[:, 0], rel[:, 1]), 1e-6)))
    p_hip = ring[idx].copy()
    out_v = np.array([udir[0], udir[1], 0.0], dtype=np.float64)
    pch = blob(name, p_hip + out_v * 0.011 + np.array([0.0, 0.0, -0.028]), (0.062, 0.028, 0.072), paint, n=14, rows=7, out=out_v)
    pch.role = "band"
    pch.no_conform = True
    return pch


def _build_single_wall_coat(
    gid: str,
    label: str,
    trunk_paint: Any,
    sleeve_paint: Any,
    collar_paint: Any,
    belt_paint: Any,
    yoke_paint: Any = None,
    sash_paint: Any = None,
    brooch_paints: Optional[Tuple[Any, Any]] = None,
    pouch_paint: Any = None,
    z_bot: Optional[float] = None,
    flare: float = 0.065,
    fur_collar: bool = False,
) -> Dict[str, Any]:
    """Rule-A-safe single-wall Kulanewa tunic/coat (`z_top = core.TOP - 0.012`, armscyes pre-expanded before overlays)."""
    zt = float(core.TOP) - 0.012
    zb = float(z_bot) if z_bot is not None else (core.WAIST - 0.056)
    trunk = torso_tube(
        f"{gid}_trunk", zt, zb, 0.022, trunk_paint, n=52, rows=20,
        hang_from=core.WAIST - 0.020, flare=flare,
    )
    slv = lib.tapered_sleeves(gid, sleeve_paint, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(trunk, slv)

    col = stand_collar(f"{gid}_collar", collar_paint, high=0.018)
    col.P[..., 2] = np.minimum(col.P[..., 2], float(core.TOP) - 0.009)
    parts: List[Any] = [trunk, slv, col]

    host_list: List[Part] = [trunk]
    if yoke_paint is not None:
        yk = lib.proud_collar_shawl(f"{gid}_yoke", 0.118, yoke_paint, host_list, drop=0.092, clearance=0.0102)
        yk.P[..., 2] = np.minimum(yk.P[..., 2], float(core.TOP) - 0.009)
        if fur_collar:
            _tag_pbr(yk, fur="trim")
        parts.append(yk)
        host_list.append(yk)

    if sash_paint is not None:
        sash = lib.proud_sash_baldric(f"{gid}_sash", sash_paint, host_list, width=0.064)
        sash.P[..., 2] = np.minimum(sash.P[..., 2], float(core.TOP) - 0.009)
        parts.append(sash)
        host_list.append(sash)

    blt = lib.proud_waist_belt(f"{gid}_belt", core.WAIST - 0.040, core.WAIST + 0.028, belt_paint, host_list)
    parts.append(blt)

    if brooch_paints is not None:
        parts.extend(_solg_sternum_brooch(f"{gid}_solg", host_list, brooch_paints[0], brooch_paints[1]))
    if pouch_paint is not None:
        parts.append(_hip_pouch(f"{gid}_pouch", blt, pouch_paint))

    return compile_kln_piece(gid, label, "torso", parts)


def _sealed_cuff_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, fur_cuff: bool = False) -> List[Part]:
    """Articulated `full_gloves()` with `+7.0 mm` wrist-over-sleeve tuck clearance (`< 17.5 mm` Gate 7)."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint or hand_paint, f0=0.44, ease=0.0165))
    for pt in pts:
        nm = str(getattr(pt, "name", ""))
        if "_cuff_" in nm:
            Rc = pt.P.shape[0]
            for ri in range(Rc):
                ur = ri / float(max(Rc - 1, 1))
                ctr = pt.P[ri].mean(axis=0)
                dv = pt.P[ri] - ctr
                rn = np.linalg.norm(dv, axis=1, keepdims=True)
                flare = 0.0065 * ((1.0 - ur) ** 1.2) + 0.0020
                pt.P[ri] = ctr + dv * ((rn + flare) / np.maximum(rn, 1e-6))
            if fur_cuff:
                _tag_pbr(pt, fur="trim")
    return pts


def _two_surface_dorsal_pack(
    gid: str,
    torso_ent: Dict[str, Any],
    pad_paint: Any,
    w_pad: float = 0.165,
    h_pad: float = 0.195,
) -> Tuple[List[Part], np.ndarray]:
    """Strict `garments-and-armor.md` §2.3 Two-Surface `_dorsal_pad` + `5x7` Open Lashing Patch (`has_back_cape = True`):
      - Inner face contoured at `+12 mm` off bare skin (`< 18 mm` float cap!)
      - Outer mounting face contoured at `max(y_bare + 52 mm, y_torso_back + 6 mm)` (`Rule D_back` safe!)
      - Flush `5x7` `closed=False` lashing-mat patch on outer face (`role='drape'`, `.no_conform=True`).
    """
    zc = float(core.CHEST) + 0.012
    c_sp = spine_at(zc)
    hw, hh = 0.5 * float(w_pad), 0.5 * float(h_pad)

    bare_bk = core.CO[(~core.ARM) & (core.CO[:, 1] > 0.01) & (np.abs(core.CO[:, 0]) <= hw + 0.05) & (np.abs(core.CO[:, 2] - zc) <= hh + 0.05)]
    torso_bk = None
    if torso_ent is not None and "glb" in torso_ent:
        tglb = GODOT_CHAR_DIR / torso_ent["glb"]
        if tglb.exists():
            tj, tb = glbio.read_glb(tglb.read_bytes())
            pr_t = tj["meshes"][0]["primitives"][0]
            Pt = arms2.from_gl(glbio.accessor(tj, tb, pr_t["attributes"]["POSITION"]).astype(np.float64))
            Tt = glbio.accessor(tj, tb, pr_t["indices"]).reshape(-1, 3)
            va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
            T_sub = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            tb_cand = T_sub[(T_sub[:, 1] > 0.01) & (np.abs(T_sub[:, 0]) <= hw + 0.05) & (np.abs(T_sub[:, 2] - zc) <= hh + 0.05)]
            if len(tb_cand):
                torso_bk = tb_cand

    def _y_surfaces(qx: float, qz: float) -> Tuple[float, float]:
        nb = bare_bk[(np.abs(bare_bk[:, 0] - qx) <= 0.032) & (np.abs(bare_bk[:, 2] - qz) <= 0.032)]
        if len(nb):
            yb = float(nb[:, 1].max())
        else:
            hb = first_hit(spine_at(qz), BACK_DIR, bvh=core.BVH_T) or 0.105
            yb = float(spine_at(qz)[1]) + float(hb)
        y_in = yb + 0.0120
        y_out = yb + 0.0530
        if torso_bk is not None:
            nt = torso_bk[(np.abs(torso_bk[:, 0] - qx) <= 0.032) & (np.abs(torso_bk[:, 2] - qz) <= 0.032)]
            if len(nt):
                y_out = max(y_out, float(nt[:, 1].max()) + 0.0065)
        return y_in, y_out

    rows_p, cols_p = 12, 20
    angs = np.linspace(0.0, 2.0 * math.pi, cols_p, endpoint=False)
    Q = np.zeros((rows_p, cols_p, 3), dtype=np.float64)
    for i in range(rows_p):
        v = i / float(rows_p - 1)
        z_i = (zc + hh) - 2.0 * hh * v
        taper = 0.22 if i in (0, rows_p - 1) else (0.80 if i in (1, rows_p - 2) else 1.0)
        for j, an in enumerate(angs):
            px = float(c_sp[0]) + math.cos(an) * hw * taper
            y_in, y_out = _y_surfaces(px, z_i)
            u_depth = 0.5 * (1.0 + math.sin(an))
            py = y_in + (y_out - y_in) * taper * u_depth
            Q[i, j] = [px, py, z_i]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    # Flush `5x7` `closed=False` lashing-mat patch on outer face (`has_back_cape = True`)
    Qp = np.zeros((5, 7, 3), dtype=np.float64)
    for ri, vf in enumerate(np.linspace(-0.72, 0.72, 5)):
        zi = zc - vf * hh
        for cj, uf in enumerate(np.linspace(-0.72, 0.72, 7)):
            xi = float(c_sp[0]) + uf * hw
            _, yo = _y_surfaces(xi, zi)
            Qp[ri, cj] = [xi, yo + 0.0015, zi]
    mat_patch = Part(f"{gid}_lashing_mat", Qp, False, ["body"] * 5, pad_paint, rigid_joint="Spine2", role="drape")
    mat_patch.no_conform = True

    _, yo_ctr = _y_surfaces(float(c_sp[0]), zc)
    outer_center = np.array([float(c_sp[0]), yo_ctr, zc], dtype=np.float64)
    return [pad, mat_patch], outer_center


def _sculpted_coffer(
    name: str,
    center: Sequence[float],
    width: float,
    height: float,
    depth: float,
    paint: Any,
    arch_lid: float = 0.016,
    n_ring: int = 24,
) -> Part:
    """Sculpted 24-col x 11-row chamfered chest/coffer/hod welded onto dorsal pad (`rigid_joint='Spine2'`, `.no_conform=True`)."""
    cx, cy, cz = float(center[0]), float(center[1]), float(center[2])
    hw, hh, hd = 0.5 * float(width), 0.5 * float(height), 0.5 * float(depth)
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    ring_xy = np.zeros((n_ring, 2), dtype=np.float64)
    for j, an in enumerate(angs):
        ca, sa = math.cos(an), math.sin(an)
        denom = max((abs(ca) ** 4.5 + abs(sa) ** 4.5) ** (1.0 / 4.5), 1e-6)
        ring_xy[j] = ((ca / denom) * hw, (sa / denom) * hd)

    prof = [
        (-hh, 0.03, 0.0), (-hh, 0.94, 0.0), (-hh * 0.86, 1.03, 0.0), (-hh * 0.45, 1.00, 0.0),
        (0.0, 1.00, 0.0), (hh * 0.45, 1.00, 0.0), (hh * 0.78, 1.04, 0.0), (hh * 0.88, 1.02, arch_lid * 0.55),
        (hh, 0.92, arch_lid), (hh, 0.35, arch_lid * 1.12), (hh, 0.03, arch_lid * 1.15),
    ]
    Q = np.zeros((len(prof), n_ring, 3), dtype=np.float64)
    for i, (dz, sc, dome) in enumerate(prof):
        for j in range(n_ring):
            xr, yr = ring_xy[j, 0] * sc, ring_xy[j, 1] * sc
            lid_z = dome * max(0.0, 1.0 - (xr / max(hw, 1e-4)) ** 2)
            Q[i, j] = (cx + xr, cy + yr, cz + dz + lid_z)
    pt = Part(name, Q, True, ["body"] * len(prof), paint, rigid_joint="Spine2", role="accessory")
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 3. ALL 12 KULANEWA TIERS BUILDER (`karum` 1–4, `ikki` 5–8, `suudme` 9–12)
# ===========================================================================================================

KLN_TIER_ORDER: List[Tuple[str, float, str, str]] = [
    # Zone 1: `karum` (*Kaarum-Linna Suurgild* Syndicates)
    ("karum_wharf_rigger",      0.11, "karum",  "Kaarum-Linna Kiyomizu Crane-Wharf Stevedore & Timber Raftsman"),
    ("karum_ampala_scribe",     0.09, "karum",  "Suurgild 64-Sign Ampala-Kiri Clay-Envelope Notary & Raha Factor"),
    ("karum_suurgild_syndic",   0.07, "karum",  "Kaarum-Linna Osakott Joint-Stock Merchant-Banker Alderman"),
    ("karum_pavise_captain",    0.08, "karum",  "Suurgild Hired Keep-Guard & Willow-Pavise Captain"),
    # Zone 2: `ikki` (*Ilma-Kuluuna Talku-Küla* Covenant-Communes)
    ("ikki_talku_communard",    0.11, "ikki",   "Talku-Küla Zero-Usury Granary & Sanctuary Communard"),
    ("ikki_sampo_bellfounder",  0.09, "ikki",   "Sampo Dual-Wheel Valge-Vask Hydro-Forge & Kellakoda Bell-Founder"),
    ("ikki_vanem_elder",        0.07, "ikki",   "Ilma-Kuluuna Elected Vanem Lay-Elder of the Uncrowned Bell"),
    ("ikki_maleva_pikeman",     0.09, "ikki",   "MC-12 Uncrowned Bell Maleva Foundry Pikeman & Petardier"),
    # Zone 3: `suudme` (*Suudme-Kaarum / Sūmi-Kārum* Assimilated Estuary Towns)
    ("suudme_tide_pilot",       0.09, "suudme", "Tooka-Hoov Pontoon-Ward Boatman & Ria Sound Estuary Pilot"),
    ("suudme_clearing_broker",  0.07, "suudme", "Suudme-Kaarum Bimetallic Paktong & Lapis-Silk Treaty Factor"),
    ("suudme_kellakoda_cantor", 0.06, "suudme", "Suudme Bell-Mondop Liturgical Timekeeper & Truce Witness"),
    ("suudme_treaty_marine",    0.07, "suudme", "Suudme-Kaarum Uktena-Crested Estuary Heavy Treaty Marine"),
]


def build_kln_tier(tid: str, s: str) -> List[Dict[str, Any]]:
    """Compile all 6 slots (`head`, `torso`, `gloves`, `legs`, `feet`, `back`) for one tier & sex (`m` or `f`)."""
    out: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    # Shared canonical paints across the 3 zones
    p_paktong = P("kln_paktong", 0.03, panels=[PN(0.0, 1.0, "kln_paktong_wave", "kln_paktong", "kln_karum_charcoal", 0.18)], fabric="metal.paktong.brushed")
    p_amber = P("kln_baltic_amber", 0.02, fabric="glass.moonglass.leaded")
    p_marten = P("kln_marten_fur", 0.06, fabric="fur.sable.sheared")
    p_valgevask = P("kln_valge_vask", 0.02, panels=[PN(0.0, 1.0, "kln_paktong_wave", "kln_valge_vask", "kln_ikki_slate", 0.16)], fabric="metal.paktong.brushed")
    p_bell_brz = P("kln_bell_bronze", 0.03, fabric="metal.bronze")
    p_foundry_lth = P("kln_foundry_leather", 0.05, fabric="leather.foundry.pigskin")
    p_dark_lth = P("kln_ikki_soot", 0.04, fabric="leather.cuir_bouilli")
    p_suud_gilt = P("kln_suud_gilt", 0.02, fabric="metal.gold")

    # =======================================================================================================
    # ZONE 1: `karum` (*Kaarum-Linna Suurgild* Syndicates)
    # =======================================================================================================
    if tid == "karum_wharf_rigger":
        p_ind_wool = P("kln_karum_indigo", 0.06, [
            B("bottom", 0.0, 0.055, "kln_rep_form_a", "kln_marten_cream", "kln_karum_navy", 0.05),
        ], fabric="cloth.wool.fulled")
        p_tar_canvas = P("kln_karum_charcoal", 0.05, [
            B("bottom", 0.0, 0.045, "kln_kaheksakand_solg", "kln_baltic_amber", "kln_karum_charcoal", 0.05),
        ], fabric="cloth.oilskin.tarred_seams")
        p_birch = P("kln_birch_tan", 0.06, fabric="cloth.bark.cedar")

        h_b = _spherical_cloth_bowl(f"kln_{s}_wharf_cap_b", p_ind_wool, f_brow=0.63)
        h_r = crown_band(f"kln_{s}_wharf_cap_r", p_birch, 0.62, 0.74, ease=0.022, flare=0.005, rows=4, n=42)
        out.append(compile_kln_piece(f"kln_{s}_wharf_rigger_cap", "Kaarum Wharfman Fulled-Indigo & Birch-Bark Müts Cap", "head", [h_b, h_r], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_wharf_rigger_jerkin", "Kiyomizu Crane-Wharf Tarred-Seam Vammus & Winch Yoke",
            trunk_paint=p_tar_canvas, sleeve_paint=p_ind_wool, collar_paint=p_birch, belt_paint=p_foundry_lth,
            yoke_paint=p_foundry_lth, brooch_paints=(p_paktong, p_amber), pouch_paint=p_birch,
            z_bot=core.WAIST - 0.055, flare=0.055,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_wharf_rigger_mitts", "Tarred-Hide & Hemp Crane-Hawser Gauntlets", "gloves", _sealed_cuff_gloves(f"kln_{s}_wharf_mitts", p_foundry_lth, p_dark_lth, finger_paint=p_birch)))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_wharf_breeches", f"kln_{s}_wharf_boots", p_ind_wool, p_dark_lth, p_foundry_lth, paint_cuff=p_paktong, bag=0.012, boot_top=0.44)
        out.append(compile_kln_piece(f"kln_{s}_wharf_rigger_breeches", "Suur-Neva Timber-Raftsman Indigo Wool Breeches", "legs", tr_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_wharf_rigger_boots", "Tarred Wharf-Quay Wading Boots w/ Paktong Buckles", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_wharf_tackle", t_ent, p_foundry_lth)
        blk = _sculpted_coffer(f"kln_{s}_wharf_pulley", oc + np.array([0.0, 0.036, 0.02]), 0.18, 0.22, 0.076, p_foundry_lth)
        coil = horn(f"kln_{s}_wharf_rope", [oc + np.array([math.cos(an) * 0.088, 0.082, math.sin(an) * 0.092]) for an in np.linspace(0.0, 2.0 * math.pi, 16)], 0.016, 0.016, p_birch, n=10, rows=16, rigid_joint="Spine2")
        coil.no_conform = True
        hook = lib.capped_tube(f"kln_{s}_wharf_hook", [oc + np.array([-0.10, 0.048, -0.15]), oc + np.array([0.10, 0.048, 0.16])], 0.012, 0.006, p_paktong, n=10, rigid_joint="Spine2")
        hook.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_wharf_rigger_tackle", "Kiyomizu Cedar Pulley-Block & Coiled Hemp Hawser Pack", "back", pads + [blk, coil, hook]))

    elif tid == "karum_ampala_scribe":
        p_kuub = P("kln_karum_indigo", 0.04, [
            B("bottom", 0.0, 0.075, "kln_rep_borten", "kln_baltic_amber", "kln_karum_madder", 0.06),
        ], panels=[PN(0.10, 0.90, "kln_kaheksakand_solg", "kln_paktong", "kln_karum_indigo", 0.18)], fabric="cloth.wool.fulled")
        p_mad_trim = P("kln_karum_madder", 0.04, [B("bottom", 0.0, 0.035, "kln_kaheksakand_solg", "kln_baltic_amber", "kln_karum_madder", 0.04)], fabric="cloth.wool.fulled")
        p_char_tr = P("kln_karum_charcoal", 0.05, fabric="cloth.wool.fulled")

        h_b = _spherical_cloth_bowl(f"kln_{s}_scribe_hat_b", p_kuub, f_brow=0.63, bulge=0.010)
        h_r = crown_band(f"kln_{s}_scribe_hat_r", p_mad_trim, 0.62, 0.78, ease=0.023, flare=0.008, rows=4, n=42)
        h_n = _extrude_nape_drape(f"kln_{s}_scribe_hat_n", h_b, p_mad_trim, drop=0.058, flare=0.022)
        h_med = _head_brow_badge(f"kln_{s}_scribe_seal", [h_b, h_r], p_paktong, radius=0.020, thick=0.007, n=14)
        out.append(compile_kln_piece(f"kln_{s}_ampala_scribe_hat", "Suurgild Ampala-Notary Chaperon Cap & Paktong Seal Badge", "head", [h_b, h_r, h_n, h_med], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_ampala_scribe_coat", "Suurgild Indigo Fulled-Wool Notary Kuub, Paktong Chain & Amber Sõlg",
            trunk_paint=p_kuub, sleeve_paint=p_char_tr, collar_paint=p_mad_trim, belt_paint=p_paktong,
            yoke_paint=p_mad_trim, sash_paint=p_paktong, brooch_paints=(p_paktong, p_amber), pouch_paint=p_foundry_lth,
            z_bot=core.WAIST - 0.056, flare=0.068,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_ampala_scribe_cuffs", "Clearing-Court Kidskin Ink-Cuffs & Paktong Signet Rings", "gloves", _sealed_cuff_gloves(f"kln_{s}_scribe_glv", p_mad_trim, p_dark_lth, finger_paint=p_paktong)))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_scribe_tr", f"kln_{s}_scribe_bt", p_char_tr, p_dark_lth, p_foundry_lth, paint_cuff=p_paktong, bag=0.009, boot_top=0.40)
        out.append(compile_kln_piece(f"kln_{s}_ampala_scribe_trousers", "Tailored Charcoal Clearing-Court Notary Trousers", "legs", tr_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_ampala_scribe_shoes", "Polished Cedar-Leather Guild-Court Boots", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_scribe_case", t_ent, p_dark_lth)
        safe = _sculpted_coffer(f"kln_{s}_scribe_box", oc + np.array([0.0, 0.040, -0.01]), 0.22, 0.25, 0.088, P("kln_talku_ecru", 0.03, [B("top", 0.0, 0.025, "solid", "kln_paktong"), B("bottom", 0.0, 0.025, "solid", "kln_paktong")], fabric="leather.polished"))
        scrl = lib.capped_tube(f"kln_{s}_scribe_tube", [oc + np.array([-0.11, 0.044, 0.148]), oc + np.array([0.11, 0.044, 0.148])], 0.024, 0.024, P("kln_birch_tan", 0.05, fabric="cloth.bark.cedar"), n=14, rigid_joint="Spine2")
        scrl.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_ampala_scribe_case", "Nickel-Banded Kivi-Ait Tablet Satchel & Raha Scroll Tube", "back", pads + [safe, scrl]))

    elif tid == "karum_suurgild_syndic":
        p_suba = P("kln_karum_madder", 0.04, [
            B("bottom", 0.0, 0.088, "kln_rep_ryasy", "kln_makie_gold", "kln_karum_indigo", 0.07),
        ], panels=[PN(0.08, 0.92, "kln_rep_borten", "kln_makie_gold", "kln_karum_madder", 0.22)], fabric="cloth.brocade.damask")
        p_ind_broc = P("kln_karum_indigo", 0.04, [
            B("bottom", 0.0, 0.050, "kln_kaheksakand_solg", "kln_makie_gold", "kln_karum_indigo", 0.05),
        ], fabric="cloth.velvet.cut")

        h_b = _spherical_cloth_bowl(f"kln_{s}_syndic_kal_b", p_suba, f_brow=0.63, bulge=0.014)
        h_f = _tag_pbr(crown_band(f"kln_{s}_syndic_kal_f", p_marten, 0.61, 0.82, ease=0.026, flare=0.010, rows=5, n=44), fur="trim")
        h_j = _head_brow_badge(f"kln_{s}_syndic_kal_j", [h_b, h_f], p_amber, radius=0.022, thick=0.009, n=14)
        out.append(compile_kln_piece(f"kln_{s}_suurgild_syndic_kalpak", "Suurgild Alderman Marten-Brimmed Velvet Kalpak & Amber Jewel", "head", [h_b, h_f, h_j], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_suurgild_syndic_suba", "Suurgild Marten-Trimmed Alderman Shuba, Amber Sõlg & Osakott Chain",
            trunk_paint=p_suba, sleeve_paint=p_ind_broc, collar_paint=p_marten, belt_paint=p_paktong,
            yoke_paint=p_marten, sash_paint=p_paktong, brooch_paints=(p_paktong, p_amber), pouch_paint=p_suba,
            z_bot=core.WAIST - 0.056, flare=0.082, fur_collar=True,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_suurgild_syndic_gloves", "Marten-Cuffed Crimson Velvet & Amber-Ringed Alderman Gloves", "gloves", _sealed_cuff_gloves(f"kln_{s}_syndic_glv", p_marten, p_suba, finger_paint=p_amber, fur_cuff=True)))

        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_syndic_skirts", p_suba, p_ind_broc, metal_trim_paint=p_paktong, n_straps=18, with_tassets=False)
        out.append(compile_kln_piece(f"kln_{s}_suurgild_syndic_hose", "Suurgild Brocade Alderman Coat-Skirts & Indigo Court Hose", "legs", legs_p, legged=True))

        _, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_syndic_tmp", f"kln_{s}_syndic_bt", p_ind_broc, p_paktong, p_suba, paint_cuff=p_marten, boot_top=0.42)
        out.append(compile_kln_piece(f"kln_{s}_suurgild_syndic_boots", "Crimson-Morocco & Paktong-Heeled Suurgild Alderman Boots", "feet", bt_p))

        cape_p = lib.dorsal_cloth_cape(f"kln_{s}_syndic_mantle", t_ent, p_ind_broc, z_hem=core.KNEE + 0.02)
        out.append(compile_kln_piece(f"kln_{s}_suurgild_syndic_mantle", "Suurgild Indigo-Velvet & Kaheksakand Alderman Mantle", "back", cape_p))

    elif tid == "karum_pavise_captain":
        p_steel = P("kln_syndic_steel", 0.03, fabric="metal.steel.brushed")
        p_willow = P("kln_willow_sage", 0.04, [
            B("bottom", 0.0, 0.065, "kln_rep_ryasy", "kln_makie_gold", "kln_karum_indigo", 0.06),
        ], fabric="cloth.wool.fulled")
        p_ind_arm = P("kln_karum_indigo", 0.05, fabric="cloth.quilted.diamond")
        p_gold_tr = P("kln_makie_gold", 0.02, fabric="metal.gold")

        helm = pf.forged_galea(
            f"kln_{s}_pavise_kettle", bowl_paint=p_steel, trim_paint=p_paktong,
            crest_paint=p_gold_tr, cheek_guards=True, neck_guard=True, brow_peak=False, brim_w=0.052,
        )
        out.append(compile_kln_piece(f"kln_{s}_pavise_captain_kettle", "Kaarum Syndicate Brushed-Steel & Paktong Kettle-Sallet", "head", helm, covers_hair=True))

        cuir, ov_fn = pf.forged_cuirass(f"kln_{s}_pavise_cuir", p_steel, trim_paint=p_paktong, style="talia_plate", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.050, plackart=True)
        slv = lib.tapered_sleeves(f"kln_{s}_pavise_slv", p_ind_arm, end="wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        ov_pts = ov_fn(cuir)
        gor = pf.forged_gorget(f"kln_{s}_pavise_gor", p_paktong, p_gold_tr, [cuir])
        for gp_i in _flat(gor):
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.009)
        pld = pf.forged_pauldrons(f"kln_{s}_pavise_pld", p_steel, trim_paint=p_paktong, lames=3, haute_piece=False, besagew=True)
        sash = lib.proud_sash_baldric(f"kln_{s}_pavise_sash", p_willow, [cuir] + ov_pts, width=0.062)
        sash.P[..., 2] = np.minimum(sash.P[..., 2], float(core.TOP) - 0.009)
        blt = lib.proud_waist_belt(f"kln_{s}_pavise_blt", core.WAIST - 0.042, core.WAIST + 0.028, p_gold_tr, [cuir, sash] + ov_pts)
        solg = _solg_sternum_brooch(f"kln_{s}_pavise_boss", [cuir] + ov_pts, p_gold_tr, p_amber, z_frac=0.68, radius=0.024)
        t_ent = compile_kln_piece(f"kln_{s}_pavise_captain_cuirass", "Suurgild Fluted Steel & Amber-Boss Syndicate Keep Cuirass", "torso", [cuir, slv, ov_pts, gor, pld, sash, blt, solg])
        out.append(t_ent)

        out.append(compile_kln_piece(f"kln_{s}_pavise_captain_gauntlets", "Syndicate Brushed-Steel & Paktong Articulated Gauntlets", "gloves", pf.forged_plate_gauntlets(f"kln_{s}_pav_glv", p_steel, p_paktong, finger_paint=p_steel, couter=True)))
        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_pav_legs", p_willow, p_ind_arm, metal_trim_paint=p_gold_tr, n_straps=16, with_tassets=True, tasset_paint=p_steel)
        out.append(compile_kln_piece(f"kln_{s}_pavise_captain_tassets", "Willow-Sage Syndicate Pteruges & Articulated Steel Tassets", "legs", legs_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_pavise_captain_sabatons", "Syndicate Keep-Captain Steel Greaves, Poleyns & Sabatons", "feet", pf.forged_greaves_and_sabatons(f"kln_{s}_pav_ft", p_steel, trim_paint=p_paktong, boot_leather_paint=p_dark_lth, poleyn=True, sabatons=True)))
        out.append(compile_kln_piece(f"kln_{s}_pavise_captain_cape", "Suurgild Willow-and-Indigo Keep-Captain Half-Cloak", "back", lib.dorsal_cloth_cape(f"kln_{s}_pav_cape", t_ent, p_willow, z_hem=core.KNEE + 0.06)))

    # =======================================================================================================
    # ZONE 2: `ikki` (*Ilma-Kuluuna Talku-Küla* Covenant-Communes)
    # =======================================================================================================
    elif tid == "ikki_talku_communard":
        p_oat = P("kln_talku_oat", 0.06, [
            B("bottom", 0.0, 0.065, "kln_uncrowned_bell_crest", "kln_ikki_slate", "kln_talku_oat", 0.06),
        ], panels=[PN(0.12, 0.88, "kln_rep_form_b", "kln_ikki_rust", "kln_talku_oat", 0.16)], fabric="cloth.linen.sea")
        p_slate = P("kln_ikki_slate", 0.06, fabric="cloth.quilted.channel")
        p_birch = P("kln_birch_tan", 0.06, fabric="straw.plaited")

        h_b = _spherical_cloth_bowl(f"kln_{s}_comm_cowl_b", p_oat, f_brow=0.63)
        h_r = crown_band(f"kln_{s}_comm_cowl_r", p_slate, 0.62, 0.74, ease=0.022, flare=0.005, rows=4, n=42)
        h_n = _extrude_nape_drape(f"kln_{s}_comm_cowl_n", h_b, p_oat, drop=0.062, flare=0.024)
        h_pin = _head_brow_badge(f"kln_{s}_comm_pin", [h_b, h_r], p_valgevask, radius=0.018, thick=0.006, n=12)
        out.append(compile_kln_piece(f"kln_{s}_talku_communard_cowl", "Talku-Küla Undyed Flax Zukin-Kerchief & Uncrowned Bell Pin", "head", [h_b, h_r, h_n, h_pin], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_talku_communard_vammus", "Talku-Ait Linen Jinbaori-Vammus Surcoat & Three-Lock Mujinzo Belt",
            trunk_paint=p_oat, sleeve_paint=p_slate, collar_paint=p_slate, belt_paint=p_birch,
            yoke_paint=p_slate, brooch_paints=(p_valgevask, p_bell_brz), pouch_paint=p_foundry_lth,
            z_bot=core.WAIST - 0.056, flare=0.062,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_talku_communard_wraps", "Coarse Flax & Buckskin Granary Forearm Wraps", "gloves", _sealed_cuff_gloves(f"kln_{s}_comm_glv", p_oat, p_foundry_lth, finger_paint=p_birch)))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_comm_hak", f"kln_{s}_comm_bt", p_slate, p_birch, p_foundry_lth, paint_cuff=p_oat, bag=0.018, boot_top=0.42)
        out.append(compile_kln_piece(f"kln_{s}_talku_communard_hakama", "Pleated Musta-Jõgi Slate-Wool Commune Hakama-Breeches", "legs", tr_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_talku_communard_boots", "Birch-Bark Viisud & Rawhide-Gaiter Commune Boots", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_comm_hod", t_ent, p_birch)
        hod = _sculpted_coffer(f"kln_{s}_comm_tub", oc + np.array([0.0, 0.040, -0.01]), 0.22, 0.25, 0.088, p_birch, arch_lid=0.008)
        sack = blob(f"kln_{s}_comm_rye", oc + np.array([0.0, 0.042, 0.138]), (0.15, 0.070, 0.068), p_oat, n=14, rows=6, out=np.array([0.0, 0.0, 1.0]), rigid_joint="Spine2")
        sack.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_talku_communard_hod", "Coopered Talku-Ait Zero-Usury Grain Measure & Rye Sack", "back", pads + [hod, sack]))

    elif tid == "ikki_sampo_bellfounder":
        p_rust_w = P("kln_ikki_rust", 0.05, [
            B("bottom", 0.0, 0.045, "kln_uncrowned_bell_crest", "kln_valge_vask", "kln_ikki_soot", 0.05),
        ], fabric="cloth.wool.fulled")
        p_apron = P("kln_foundry_leather", 0.05, [
            B("bottom", 0.0, 0.060, "solid", "kln_valge_vask"),
        ], fabric="leather.foundry.pigskin")
        p_soot_q = P("kln_ikki_soot", 0.05, fabric="cloth.quilted")
        p_slag_lens = P("kln_amber_cognac", 0.02, fabric="glass.moonglass.leaded")

        helm = pf.forged_galea(
            f"kln_{s}_sampo_cap", bowl_paint=p_valgevask, trim_paint=p_bell_brz,
            cheek_guards=False, neck_guard=True, brow_peak=True, goggles_lens_paint=p_slag_lens,
        )
        out.append(compile_kln_piece(f"kln_{s}_sampo_founder_cap", "Sampo Hydro-Forge Valge-Vask Cap & Amber Slag-Goggles", "head", helm, covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_sampo_founder_apron", "Sampo Scorched Pigskin Bell-Founder Apron-Jerkin & Valge-Vask Yoke",
            trunk_paint=p_apron, sleeve_paint=p_rust_w, collar_paint=p_dark_lth, belt_paint=p_valgevask,
            yoke_paint=p_valgevask, sash_paint=p_bell_brz, brooch_paints=(p_valgevask, p_bell_brz), pouch_paint=p_dark_lth,
            z_bot=core.WAIST - 0.054, flare=0.058,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_sampo_founder_gauntlets", "Heat-Shielded Pigskin & Valge-Vask Crucible Gauntlets", "gloves", pf.forged_plate_gauntlets(f"kln_{s}_sampo_glv", p_valgevask, p_foundry_lth, finger_paint=p_bell_brz, couter=False)))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_sampo_tr", f"kln_{s}_sampo_bt", p_soot_q, p_valgevask, p_dark_lth, paint_cuff=p_bell_brz, bag=0.012, boot_top=0.44)
        out.append(compile_kln_piece(f"kln_{s}_sampo_founder_trews", "Soot-Quilted Spark-Resistant Hydro-Forge Trews", "legs", tr_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_sampo_founder_boots", "Valge-Vask Toe-Capped Sampo Foundry Boots", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_sampo_mold", t_ent, p_foundry_lth)
        mold = _sculpted_coffer(f"kln_{s}_sampo_core", oc + np.array([0.0, 0.042, 0.0]), 0.21, 0.24, 0.086, p_bell_brz, arch_lid=0.022)
        tongs = lib.capped_tube(
            f"kln_{s}_sampo_tongs",
            [oc + np.array([-0.08, 0.080, -0.11]), oc + np.array([0.0, 0.082, 0.0]), oc + np.array([0.08, 0.080, 0.11])],
            0.012, 0.008, p_valgevask, n=10, rigid_joint="Spine2",
        )
        tongs.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_sampo_founder_mold", "Kellakoda Cast Bell-Core Mold & Crucible Tongs Pack", "back", pads + [mold, tongs]))

    elif tid == "ikki_vanem_elder":
        p_elder_robe = P("kln_ikki_slate", 0.04, [
            B("bottom", 0.0, 0.080, "kln_uncrowned_bell_crest", "kln_talku_ecru", "kln_ikki_rust", 0.07),
        ], panels=[PN(0.10, 0.90, "kln_rep_triskelion", "kln_talku_oat", "kln_ikki_slate", 0.18)], fabric="cloth.wool.fulled")
        p_stole = P("kln_talku_ecru", 0.04, [
            B("bottom", 0.0, 0.045, "kln_uncrowned_bell_crest", "kln_ikki_rust", "kln_talku_ecru", 0.05),
        ], fabric="cloth.linen.sea")
        p_rust_sl = P("kln_ikki_rust", 0.05, fabric="cloth.wool.fulled")

        h_b = _spherical_cloth_bowl(f"kln_{s}_vanem_mit_b", p_elder_robe, f_brow=0.63, bulge=0.012)
        h_r = crown_band(f"kln_{s}_vanem_mit_r", p_stole, 0.62, 0.80, ease=0.024, flare=0.007, rows=5, n=42)
        h_n = _extrude_nape_drape(f"kln_{s}_vanem_mit_n", h_b, p_stole, drop=0.064, flare=0.024)
        h_em = _head_brow_badge(f"kln_{s}_vanem_bell", [h_b, h_r], p_valgevask, radius=0.022, thick=0.008, n=8)
        out.append(compile_kln_piece(f"kln_{s}_vanem_elder_mitre", "Elected Vanem Pleated Covenant Cap & Shorn-Bell Badge", "head", [h_b, h_r, h_n, h_em], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_vanem_elder_robe", "Vanem Slate-Wool Parish Koromo-Kuub & Uncrowned-Bell Covenant Stole",
            trunk_paint=p_elder_robe, sleeve_paint=p_rust_sl, collar_paint=p_stole, belt_paint=p_valgevask,
            yoke_paint=p_stole, sash_paint=p_stole, brooch_paints=(p_valgevask, p_bell_brz), pouch_paint=p_foundry_lth,
            z_bot=core.WAIST - 0.056, flare=0.075,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_vanem_elder_cuffs", "Bleached Parish-Linen & Brushed Valge-Vask Covenant Cuffs", "gloves", _sealed_cuff_gloves(f"kln_{s}_vanem_glv", p_stole, p_elder_robe, finger_paint=p_valgevask)))

        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_vanem_skirts", p_elder_robe, p_rust_sl, metal_trim_paint=p_valgevask, n_straps=16, with_tassets=False)
        out.append(compile_kln_piece(f"kln_{s}_vanem_elder_trousers", "Pleated Slate-Wool Vanem Assembly Robe-Skirt & Trousers", "legs", legs_p, legged=True))

        _, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_vanem_tmp", f"kln_{s}_vanem_bt", p_elder_robe, p_foundry_lth, p_dark_lth, paint_cuff=p_valgevask, boot_top=0.40)
        out.append(compile_kln_piece(f"kln_{s}_vanem_elder_boots", "Bog-Oak Leather & Valge-Vask Buckled Parish Elder Boots", "feet", bt_p))
        out.append(compile_kln_piece(f"kln_{s}_vanem_elder_cloak", "Ilma-Kuluuna Regilaul Covenant Lay-Elder Mantle", "back", lib.dorsal_cloth_cape(f"kln_{s}_vanem_cloak", t_ent, p_stole, z_hem=core.KNEE + 0.02)))

    elif tid == "ikki_maleva_pikeman":
        p_iron_lam = P("kln_ikki_soot", 0.03, fabric="armor.lamellar.iron")
        p_jinbaori = P("kln_talku_oat", 0.05, [
            B("bottom", 0.0, 0.065, "kln_uncrowned_bell_crest", "kln_ikki_soot", "kln_ikki_rust", 0.06),
        ], fabric="cloth.wool.fulled")
        p_rust_q = P("kln_ikki_rust", 0.05, fabric="cloth.quilted.diamond")

        helm = pf.forged_galea(
            f"kln_{s}_maleva_jingasa", bowl_paint=p_iron_lam, trim_paint=p_valgevask,
            cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=False, brim_w=0.066,
        )
        out.append(compile_kln_piece(f"kln_{s}_maleva_pikeman_jingasa", "MC-12 Maleva Iron & Valge-Vask Conical Jingasa-Kettle Helm", "head", helm, covers_hair=True))

        cuir, ov_fn = pf.forged_cuirass(f"kln_{s}_maleva_cuir", p_iron_lam, trim_paint=p_valgevask, style="lamellar", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.050)
        cuir.custom_pbr_fn = pbr_maleva_valgevask_brigandine()
        slv = lib.tapered_sleeves(f"kln_{s}_maleva_slv", p_rust_q, end="wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        ov_pts = ov_fn(cuir)
        yk = lib.proud_collar_shawl(f"kln_{s}_maleva_jin", 0.118, p_jinbaori, [cuir] + ov_pts, drop=0.094)
        yk.P[..., 2] = np.minimum(yk.P[..., 2], float(core.TOP) - 0.009)
        pld = pf.forged_pauldrons(f"kln_{s}_maleva_sode", p_iron_lam, trim_paint=p_valgevask, lames=4, haute_piece=False)
        sash = lib.proud_sash_baldric(f"kln_{s}_maleva_fuse", p_foundry_lth, [cuir, yk] + ov_pts, width=0.058)
        sash.P[..., 2] = np.minimum(sash.P[..., 2], float(core.TOP) - 0.009)
        blt = lib.proud_waist_belt(f"kln_{s}_maleva_blt", core.WAIST - 0.042, core.WAIST + 0.028, p_valgevask, [cuir, yk, sash] + ov_pts)
        bell_b = _solg_sternum_brooch(f"kln_{s}_maleva_crest", [cuir, yk] + ov_pts, p_valgevask, p_bell_brz, z_frac=0.66, radius=0.025)
        t_ent = compile_kln_piece(f"kln_{s}_maleva_pikeman_brigandine", "MC-12 Uncrowned Bell Laced Do-Maru Brigandine & Jinbaori Yoke", "torso", [cuir, slv, ov_pts, yk, pld, sash, blt, bell_b])
        out.append(t_ent)

        out.append(compile_kln_piece(f"kln_{s}_maleva_pikeman_kote", "Maleva Splinted Iron & Valge-Vask Kote Gauntlets", "gloves", pf.forged_plate_gauntlets(f"kln_{s}_mal_kote", p_iron_lam, p_valgevask, finger_paint=p_iron_lam, couter=True)))
        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_mal_kusa", p_jinbaori, p_rust_q, metal_trim_paint=p_valgevask, n_straps=14, with_tassets=True, tasset_paint=p_iron_lam)
        out.append(compile_kln_piece(f"kln_{s}_maleva_pikeman_kusazuri", "Maleva Laced Kusazuri Tassets & Bog-Rust Levy Breeches", "legs", legs_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_maleva_pikeman_greaves", "Maleva Splinted Iron & Valge-Vask Suneate Greave-Boots", "feet", pf.forged_greaves_and_sabatons(f"kln_{s}_mal_ft", p_iron_lam, trim_paint=p_valgevask, boot_leather_paint=p_foundry_lth, poleyn=True, sabatons=False)))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_mal_pack", t_ent, p_foundry_lth)
        csk = _sculpted_coffer(f"kln_{s}_mal_ammo", oc + np.array([0.0, 0.038, -0.02]), 0.20, 0.22, 0.080, p_iron_lam)
        pole = lib.capped_tube(
            f"kln_{s}_mal_mast",
            [oc + np.array([0.0, 0.072, -0.11]), oc + np.array([0.0, 0.074, 0.0]), oc + np.array([0.0, 0.076, 0.18])],
            0.011, 0.009, p_valgevask, n=10, rigid_joint="Spine2",
        )
        pole.no_conform = True
        bell_top = rosette(f"kln_{s}_mal_btop", oc + np.array([0.0, 0.076, 0.18]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_bell_brz, n=12, thick=0.010, rigid_joint="Spine2")
        bell_top.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_maleva_pikeman_sashimono", "MC-12 Petard Munition Box & Uncrowned-Bell Dorsal Standard", "back", pads + [csk, pole, bell_top]))

    # =======================================================================================================
    # ZONE 3: `suudme` (*Suudme-Kaarum / Sūmi-Kārum* Assimilated Estuary Towns)
    # =======================================================================================================
    elif tid == "suudme_tide_pilot":
        p_pilot_jkt = P("kln_suud_lapis", 0.05, [
            B("bottom", 0.0, 0.065, "kln_shum_kattu", "kln_suud_celadon", "kln_suud_lapis", 0.06),
        ], panels=[PN(0.10, 0.90, "kln_paktong_wave", "kln_suud_celadon", "kln_karum_indigo", 0.20)], fabric="cloth.oiled")
        p_cel_silk = P("kln_suud_celadon", 0.04, [
            B("bottom", 0.0, 0.040, "kln_uktena_mondop_frieze", "kln_suud_gilt", "kln_suud_celadon", 0.05),
        ], fabric="cloth.silk")
        p_reed = P("kln_birch_tan", 0.06, fabric="straw.reed.plaited")
        p_teak_lth = P("kln_suud_teak", 0.04, fabric="leather.polished")

        h_b = _spherical_cloth_bowl(f"kln_{s}_pilot_hat_b", p_cel_silk, f_brow=0.63)
        h_br = pf.solidify_plate_grid(
            f"kln_{s}_pilot_hat_br",
            brim(f"kln_{s}_pilot_raw_br", 0.63, 0.078, p_reed, ease=0.020, rows=5, n=42, droop=0.014).P,
            p_reed, thick=0.0036, rim_lip=0.0014, rigid_joint="Head",
        )
        h_br.paint = dict(p_reed)
        h_fin = _head_crown_finial(f"kln_{s}_pilot_fin", h_b, p_paktong, radius=0.020, thick=0.010, n=12)
        out.append(compile_kln_piece(f"kln_{s}_tide_pilot_hat", "Tooka-Hoov Plaited-Reed & Celadon-Silk Estuary Bell-Brim Hat", "head", [h_b, h_br, h_fin], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_tide_pilot_jacket", "Suudme Oiled Sea-Wool & Celadon Wave-Scale Pontoon Pilot Jacket",
            trunk_paint=p_pilot_jkt, sleeve_paint=p_cel_silk, collar_paint=p_paktong, belt_paint=p_teak_lth,
            yoke_paint=p_cel_silk, sash_paint=p_paktong, brooch_paints=(p_paktong, p_suud_gilt), pouch_paint=p_teak_lth,
            z_bot=core.WAIST - 0.055, flare=0.060,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_tide_pilot_bracers", "Oiled Teak-Leather & Paktong Pontoon Hawser Bracers", "gloves", _sealed_cuff_gloves(f"kln_{s}_pilot_glv", p_teak_lth, p_teak_lth, finger_paint=p_paktong)))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_pilot_tr", f"kln_{s}_pilot_bt", p_pilot_jkt, p_paktong, p_teak_lth, paint_cuff=p_cel_silk, bag=0.016, boot_top=0.43)
        out.append(compile_kln_piece(f"kln_{s}_tide_pilot_breeches", "Ria Sound Wave-Bordered Estuary Pilot Breeches", "legs", tr_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_tide_pilot_boots", "Teak-Dyed Leather & Paktong-Cuffed Pontoon Deck Boots", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_pilot_pack", t_ent, p_teak_lth)
        reel = _sculpted_coffer(f"kln_{s}_pilot_reel", oc + np.array([0.0, 0.038, 0.0]), 0.19, 0.21, 0.076, p_teak_lth)
        line_c = horn(f"kln_{s}_pilot_line", [oc + np.array([math.cos(an) * 0.084, 0.082, math.sin(an) * 0.088]) for an in np.linspace(0.0, 2.0 * math.pi, 16)], 0.014, 0.014, p_reed, n=10, rows=16, rigid_joint="Spine2")
        line_c.no_conform = True
        out.append(compile_kln_piece(f"kln_{s}_tide_pilot_coil", "Tooka-Hoov Teak Sounding-Reel & Treaty-Slip Line Pack", "back", pads + [reel, line_c]))

    elif tid == "suudme_clearing_broker":
        p_kaftan = P("kln_suud_lapis", 0.03, [
            B("bottom", 0.0, 0.085, "kln_uktena_mondop_frieze", "kln_suud_gilt", "kln_suud_cobalt_dk", 0.07),
        ], panels=[PN(0.08, 0.92, "kln_shum_tiraz", "kln_suud_saffron", "kln_suud_lapis", 0.22)], fabric="cloth.brocade.damask")
        p_saffron = P("kln_suud_saffron", 0.03, [
            B("bottom", 0.0, 0.045, "kln_hl_teal_gold", "kln_suud_lapis", "kln_suud_saffron", 0.05),
        ], fabric="cloth.silk.golden_cable")
        p_trav = P("kln_suud_travertine", 0.04, fabric="cloth.silk")
        p_teak_lth = P("kln_suud_teak", 0.04, fabric="leather.polished")

        h_b = _spherical_cloth_bowl(f"kln_{s}_broker_mon_b", p_kaftan, f_brow=0.63, bulge=0.010)
        h_r1 = crown_band(f"kln_{s}_broker_mon_r1", p_paktong, 0.62, 0.74, ease=0.023, flare=0.008, rows=4, n=42)
        h_r2 = crown_band(f"kln_{s}_broker_mon_r2", p_saffron, 0.76, 0.88, ease=0.020, flare=0.004, rows=4, n=42)
        h_sp = _head_crown_finial(f"kln_{s}_broker_mon_sp", h_b, p_suud_gilt, radius=0.022, thick=0.012, n=12)
        out.append(compile_kln_piece(f"kln_{s}_clearing_broker_mondop", "Tooka-Vanem Two-Tier Lapis-Silk & Paktong Mondop Cap", "head", [h_b, h_r1, h_r2, h_sp], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_clearing_broker_kaftan", "Suudme-Kaarum Lapis-Brocade & Saffron Sabai Treaty-Factor Kaftan",
            trunk_paint=p_kaftan, sleeve_paint=p_trav, collar_paint=p_paktong, belt_paint=p_paktong,
            yoke_paint=p_paktong, sash_paint=p_saffron, brooch_paints=(p_paktong, p_suud_gilt), pouch_paint=p_kaftan,
            z_bot=core.WAIST - 0.056, flare=0.076,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_clearing_broker_cuffs", "Bimetallic Paktong-Gilt & Lapis-Silk Factor Cuffs", "gloves", _sealed_cuff_gloves(f"kln_{s}_broker_glv", p_paktong, p_trav, finger_paint=p_suud_gilt)))

        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_broker_sampot", p_kaftan, p_saffron, metal_trim_paint=p_paktong, n_straps=18, with_tassets=False)
        out.append(compile_kln_piece(f"kln_{s}_clearing_broker_sampot_trews", "Suudme Pleated Lapis-and-Saffron Silk Sampot-Breeches", "legs", legs_p, legged=True))

        _, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_broker_tmp", f"kln_{s}_broker_bt", p_trav, p_suud_gilt, p_trav, paint_cuff=p_paktong, boot_top=0.40)
        out.append(compile_kln_piece(f"kln_{s}_clearing_broker_boots", "Saunakoda-Sala Travertine-Leather & Gilt Court Boots", "feet", bt_p))

        pads, oc = _two_surface_dorsal_pack(f"kln_{s}_broker_cof", t_ent, p_teak_lth)
        cof = _sculpted_coffer(f"kln_{s}_broker_chest", oc + np.array([0.0, 0.042, 0.0]), 0.23, 0.26, 0.092, P("kln_suud_lapis", 0.02, [B("top", 0.0, 0.026, "solid", "kln_paktong"), B("bottom", 0.0, 0.026, "solid", "kln_suud_gilt")], fabric="armor.lamellar.urushi"))
        out.append(compile_kln_piece(f"kln_{s}_clearing_broker_coffer", "Lapis-Glazed & Paktong-Hooped Bilingual Ampala Treaty Coffer", "back", pads + [cof]))

    elif tid == "suudme_kellakoda_cantor":
        p_vest = P("kln_suud_saffron", 0.03, [
            B("bottom", 0.0, 0.085, "kln_uktena_mondop_frieze", "kln_suud_lapis", "kln_suud_emerald", 0.07),
        ], panels=[PN(0.10, 0.90, "kln_hl_cloud_lotus", "kln_suud_gilt", "kln_suud_saffron", 0.22)], fabric="cloth.silk.golden_cable")
        p_em_glaze = P("kln_suud_emerald", 0.03, [
            B("bottom", 0.0, 0.045, "kln_uktena_mondop_frieze", "kln_suud_gilt", "kln_suud_lapis", 0.05),
        ], fabric="armor.lamellar.urushi")
        p_ecru_sl = P("kln_talku_ecru", 0.04, fabric="cloth.silk")

        # Octagonal *Bell-Mondop* (`Pyatthat`-tiered paktong, emerald glaze & gilt) liturgical mitre-lantern hat!
        h_b = pf.forged_skull_bowl(f"kln_{s}_cantor_cr_b", p_paktong, f_brow=0.63, f_low=-0.08, n=32)
        h_t1 = crown_band(f"kln_{s}_cantor_t1", p_em_glaze, 0.62, 0.76, ease=0.024, flare=0.012, rows=4, n=32)
        h_t2 = crown_band(f"kln_{s}_cantor_t2", p_suud_gilt, 0.80, 0.94, ease=0.019, flare=0.008, rows=4, n=24)
        h_lan = _head_crown_finial(f"kln_{s}_cantor_bell", h_b, p_bell_brz, radius=0.026, thick=0.015, n=8)
        out.append(compile_kln_piece(f"kln_{s}_kellakoda_cantor_crown", "Octagonal Bell-Mondop Glazed-Emerald, Paktong & Gilt Mitre", "head", [h_b, h_t1, h_t2, h_lan], covers_hair=True))

        t_ent = _build_single_wall_coat(
            f"kln_{s}_kellakoda_cantor_vestment", "Bell-Mondop Saffron-Silk & Uktena-Kell Liturgical Vestment",
            trunk_paint=p_vest, sleeve_paint=p_ecru_sl, collar_paint=p_suud_gilt, belt_paint=p_bell_brz,
            yoke_paint=p_em_glaze, sash_paint=p_paktong, brooch_paints=(p_suud_gilt, p_amber),
            z_bot=core.WAIST - 0.056, flare=0.080,
        )
        out.append(t_ent)
        out.append(compile_kln_piece(f"kln_{s}_kellakoda_cantor_bangles", "Bimetallic Paktong & Repoussé-Gilt Cantor Wrist-Cuffs", "gloves", _sealed_cuff_gloves(f"kln_{s}_cantor_glv", p_suud_gilt, p_ecru_sl, finger_paint=p_paktong)))

        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_cantor_skirts", p_vest, p_em_glaze, metal_trim_paint=p_suud_gilt, n_straps=18, with_tassets=False)
        out.append(compile_kln_piece(f"kln_{s}_kellakoda_cantor_robeskirt", "Pleated Saffron-and-Emerald Uktena-Kell Liturgical Skirt", "legs", legs_p, legged=True))

        _, bt_p = lib.tucked_trousers_and_boots(f"kln_{s}_cantor_tmp", f"kln_{s}_cantor_bt", p_ecru_sl, p_suud_gilt, p_em_glaze, paint_cuff=p_paktong, boot_top=0.39)
        out.append(compile_kln_piece(f"kln_{s}_kellakoda_cantor_shoes", "Gilt & Celadon-Enamel Sanctuary Cantor Boots", "feet", bt_p))
        out.append(compile_kln_piece(f"kln_{s}_kellakoda_cantor_mantle", "Flowing Saffron & Ishtar-Lapis Truce-Witness Silk Mantle", "back", lib.dorsal_cloth_cape(f"kln_{s}_cantor_cape", t_ent, p_vest, z_hem=core.KNEE + 0.02)))

    elif tid == "suudme_treaty_marine":
        p_em_cloth = P("kln_suud_emerald", 0.04, [
            B("bottom", 0.0, 0.065, "kln_uktena_mondop_frieze", "kln_suud_gilt", "kln_suud_lapis", 0.06),
        ], fabric="cloth.silk")
        p_lap_q = P("kln_suud_lapis", 0.04, fabric="cloth.quilted.diamond")
        p_saf_sash = P("kln_suud_saffron", 0.03, fabric="cloth.silk.golden_cable")
        p_teak_lth = P("kln_suud_teak", 0.04, fabric="leather.cuir_bouilli")

        helm = pf.forged_galea(
            f"kln_{s}_marine_casque", bowl_paint=p_paktong, trim_paint=p_suud_gilt,
            crest_paint=p_suud_gilt, cheek_guards=True, neck_guard=True, brow_peak=True,
        )
        # Add 5-headed miniature bimetallic *Uktena* brow fan seated onto casque front!
        uk_fan = _head_brow_badge(f"kln_{s}_marine_uktena", helm[:2], p_suud_gilt, radius=0.024, thick=0.008, n=10)
        out.append(compile_kln_piece(f"kln_{s}_treaty_marine_casque", "Suudme Bimetallic Paktong-Gilt & Five-Headed Uktena Casque", "head", list(helm) + [uk_fan], covers_hair=True))

        cuir, ov_fn = pf.forged_cuirass(f"kln_{s}_marine_cuir", p_paktong, trim_paint=p_suud_gilt, style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.050, plackart=True)
        cuir.custom_pbr_fn = pbr_suudme_paktong_lapis_scale()
        slv = lib.tapered_sleeves(f"kln_{s}_marine_slv", p_lap_q, end="wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        ov_pts = ov_fn(cuir)
        gor = pf.forged_gorget(f"kln_{s}_marine_gor", p_suud_gilt, p_paktong, [cuir])
        for gp_i in _flat(gor):
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.009)
        pld = pf.forged_pauldrons(f"kln_{s}_marine_pld", p_paktong, trim_paint=p_suud_gilt, lames=3, haute_piece=False, besagew=True)
        sash = lib.proud_sash_baldric(f"kln_{s}_marine_sash", p_saf_sash, [cuir] + ov_pts, width=0.062)
        sash.P[..., 2] = np.minimum(sash.P[..., 2], float(core.TOP) - 0.009)
        blt = lib.proud_waist_belt(f"kln_{s}_marine_blt", core.WAIST - 0.042, core.WAIST + 0.028, p_suud_gilt, [cuir, sash] + ov_pts)
        uk_med = _solg_sternum_brooch(f"kln_{s}_marine_med", [cuir] + ov_pts, p_suud_gilt, p_paktong, z_frac=0.68, radius=0.026)
        t_ent = compile_kln_piece(f"kln_{s}_treaty_marine_cuirass", "Suudme Paktong Wave-Scale, Lapis-Glaze & Uktena Treaty Cuirass", "torso", [cuir, slv, ov_pts, gor, pld, sash, blt, uk_med])
        out.append(t_ent)

        out.append(compile_kln_piece(f"kln_{s}_treaty_marine_gauntlets", "Bimetallic Paktong & Gilt Estuary Marine Gauntlets", "gloves", pf.forged_plate_gauntlets(f"kln_{s}_mar_glv", p_paktong, p_suud_gilt, finger_paint=p_paktong, couter=True)))
        legs_p = pf.forged_pteruges_skirt(f"kln_{s}_mar_legs", p_em_cloth, p_lap_q, metal_trim_paint=p_suud_gilt, n_straps=16, with_tassets=True, tasset_paint=p_paktong)
        out.append(compile_kln_piece(f"kln_{s}_treaty_marine_tassets", "Emerald-Silk Pteruges & Bimetallic Paktong-Gilt Tassets", "legs", legs_p, legged=True))
        out.append(compile_kln_piece(f"kln_{s}_treaty_marine_sabatons", "Suudme Paktong & Repoussé-Gilt Marine Greaves & Sabatons", "feet", pf.forged_greaves_and_sabatons(f"kln_{s}_mar_ft", p_paktong, trim_paint=p_suud_gilt, boot_leather_paint=p_teak_lth, poleyn=True, sabatons=True)))
        out.append(compile_kln_piece(f"kln_{s}_treaty_marine_cloak", "Suudme-Kaarum Emerald & Saffron Treaty-Marine Boarding Cloak", "back", lib.dorsal_cloth_cape(f"kln_{s}_mar_cloak", t_ent, p_em_cloth, z_hem=core.KNEE + 0.05)))

    else:
        raise ValueError(f"Unknown Kulanewa tier_id: {tid!r}")

    assert len(out) == 6, f"Tier {tid}.{s} emitted {len(out)} items instead of 6!"
    return out


# ===========================================================================================================
# 4. CANONICAL `"kulanewa"` PEOPLE ENTRY + 3 NAMED HERO / PC PRESETS
# ===========================================================================================================

def build_kulanewa_people_and_heroes() -> Tuple[Dict[str, Any], List[Dict[str, Any]]]:
    """Assemble standalone `"kulanewa"` people dictionary (`sum(positive shares) == 1.000000` across 12 tiers,
    3 `0.0`-share Hero/PC preset tiers strictly LAST) plus the 3 `named_characters` records."""

    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        is_m = (s == "m")
        out: Dict[str, Dict[str, Any]] = {
            # --- 1–4: `karum` (*Kaarum-Linna Suurgild* Syndicates) ---
            "karum_wharf_rigger": {
                "head":   f"kln_{s}_wharf_rigger_cap",
                "torso":  f"kln_{s}_wharf_rigger_jerkin",
                "gloves": f"kln_{s}_wharf_rigger_mitts",
                "legs":   f"kln_{s}_wharf_rigger_breeches",
                "feet":   f"kln_{s}_wharf_rigger_boots",
                "back":   f"kln_{s}_wharf_rigger_tackle",
                "region": "karum",
                "hold":   {"R": "kl_kalja_birch_tankard" if is_m else "kl_smoked_lamprey_rye_board", "L": "kl_raha_bark_draft_scroll"},
            },
            "karum_ampala_scribe": {
                "head":   f"kln_{s}_ampala_scribe_hat",
                "torso":  f"kln_{s}_ampala_scribe_coat",
                "gloves": f"kln_{s}_ampala_scribe_cuffs",
                "legs":   f"kln_{s}_ampala_scribe_trousers",
                "feet":   f"kln_{s}_ampala_scribe_shoes",
                "back":   f"kln_{s}_ampala_scribe_case",
                "region": "karum",
                "hold":   {"R": "kl_suurgild_amber_balance", "L": "kl_ampala_clay_tablet"},
            },
            "karum_suurgild_syndic": {
                "head":   f"kln_{s}_suurgild_syndic_kalpak",
                "torso":  f"kln_{s}_suurgild_syndic_suba",
                "gloves": f"kln_{s}_suurgild_syndic_gloves",
                "legs":   f"kln_{s}_suurgild_syndic_hose",
                "feet":   f"kln_{s}_suurgild_syndic_boots",
                "back":   f"kln_{s}_suurgild_syndic_mantle",
                "region": "karum",
                "hold":   {"R": "kl_suurgild_amber_balance", "L": "kl_raha_bark_draft_scroll"},
            },
            "karum_pavise_captain": {
                "head":   f"kln_{s}_pavise_captain_kettle",
                "torso":  f"kln_{s}_pavise_captain_cuirass",
                "gloves": f"kln_{s}_pavise_captain_gauntlets",
                "legs":   f"kln_{s}_pavise_captain_tassets",
                "feet":   f"kln_{s}_pavise_captain_sabatons",
                "back":   f"kln_{s}_pavise_captain_cape",
                "region": "karum",
                "hold":   {"R": "kur_rep_longsword" if is_m else "kur_rep_glaive", "L": "kur_rep_pavise_shield"},
            },
            # --- 5–8: `ikki` (*Ilma-Kuluuna Talku-Küla* Covenant-Communes) ---
            "ikki_talku_communard": {
                "head":   f"kln_{s}_talku_communard_cowl",
                "torso":  f"kln_{s}_talku_communard_vammus",
                "gloves": f"kln_{s}_talku_communard_wraps",
                "legs":   f"kln_{s}_talku_communard_hakama",
                "feet":   f"kln_{s}_talku_communard_boots",
                "back":   f"kln_{s}_talku_communard_hod",
                "region": "ikki",
                "hold":   {"R": "kl_smoked_lamprey_rye_board" if is_m else "kl_kalja_birch_tankard", "L": "kl_ampala_clay_tablet"},
            },
            "ikki_sampo_bellfounder": {
                "head":   f"kln_{s}_sampo_founder_cap",
                "torso":  f"kln_{s}_sampo_founder_apron",
                "gloves": f"kln_{s}_sampo_founder_gauntlets",
                "legs":   f"kln_{s}_sampo_founder_trews",
                "feet":   f"kln_{s}_sampo_founder_boots",
                "back":   f"kln_{s}_sampo_founder_mold",
                "region": "ikki",
                "hold":   {"R": "kl_ikki_foundry_petard", "L": "kur_ikki_buckler"},
            },
            "ikki_vanem_elder": {
                "head":   f"kln_{s}_vanem_elder_mitre",
                "torso":  f"kln_{s}_vanem_elder_robe",
                "gloves": f"kln_{s}_vanem_elder_cuffs",
                "legs":   f"kln_{s}_vanem_elder_trousers",
                "feet":   f"kln_{s}_vanem_elder_boots",
                "back":   f"kln_{s}_vanem_elder_cloak",
                "region": "ikki",
                "hold":   {"R": "kl_ikki_uncrowned_bell", "L": "kl_raha_bark_draft_scroll"},
            },
            "ikki_maleva_pikeman": {
                "head":   f"kln_{s}_maleva_pikeman_jingasa",
                "torso":  f"kln_{s}_maleva_pikeman_brigandine",
                "gloves": f"kln_{s}_maleva_pikeman_kote",
                "legs":   f"kln_{s}_maleva_pikeman_kusazuri",
                "feet":   f"kln_{s}_maleva_pikeman_greaves",
                "back":   f"kln_{s}_maleva_pikeman_sashimono",
                "region": "ikki",
                "hold":   {"R": "kur_ikki_naginata" if is_m else "kur_ikki_yari", "L": "kur_ikki_tate_shield"},
            },
            # --- 9–12: `suudme` (*Suudme-Kaarum / Sūmi-Kārum* Assimilated Estuary Towns) ---
            "suudme_tide_pilot": {
                "head":   f"kln_{s}_tide_pilot_hat",
                "torso":  f"kln_{s}_tide_pilot_jacket",
                "gloves": f"kln_{s}_tide_pilot_bracers",
                "legs":   f"kln_{s}_tide_pilot_breeches",
                "feet":   f"kln_{s}_tide_pilot_boots",
                "back":   f"kln_{s}_tide_pilot_coil",
                "region": "suudme",
                "hold":   {"R": "kur_suud_spear", "L": "kl_suudme_uktena_lantern"},
            },
            "suudme_clearing_broker": {
                "head":   f"kln_{s}_clearing_broker_mondop",
                "torso":  f"kln_{s}_clearing_broker_kaftan",
                "gloves": f"kln_{s}_clearing_broker_cuffs",
                "legs":   f"kln_{s}_clearing_broker_sampot_trews",
                "feet":   f"kln_{s}_clearing_broker_boots",
                "back":   f"kln_{s}_clearing_broker_coffer",
                "region": "suudme",
                "hold":   {"R": "kl_suurgild_amber_balance", "L": "kl_ampala_clay_tablet"},
            },
            "suudme_kellakoda_cantor": {
                "head":   f"kln_{s}_kellakoda_cantor_crown",
                "torso":  f"kln_{s}_kellakoda_cantor_vestment",
                "gloves": f"kln_{s}_kellakoda_cantor_bangles",
                "legs":   f"kln_{s}_kellakoda_cantor_robeskirt",
                "feet":   f"kln_{s}_kellakoda_cantor_shoes",
                "back":   f"kln_{s}_kellakoda_cantor_mantle",
                "region": "suudme",
                "hold":   {"R": "kl_ikki_uncrowned_bell", "L": "kl_suudme_uktena_lantern"},
            },
            "suudme_treaty_marine": {
                "head":   f"kln_{s}_treaty_marine_casque",
                "torso":  f"kln_{s}_treaty_marine_cuirass",
                "gloves": f"kln_{s}_treaty_marine_gauntlets",
                "legs":   f"kln_{s}_treaty_marine_tassets",
                "feet":   f"kln_{s}_treaty_marine_sabatons",
                "back":   f"kln_{s}_treaty_marine_cloak",
                "region": "suudme",
                "hold":   {"R": "kur_suud_dha_sword", "L": "kur_suud_rectangular_shield" if is_m else "kur_suud_curved_shield"},
            },
            # --- 3 Named Hero/PC `0.0`-share presets (strictly LAST in `tiers`!) ---
            "hero_suurgild_high_syndic": {
                "head":       f"kln_{s}_suurgild_syndic_kalpak",
                "torso":      f"kln_{s}_suurgild_syndic_suba",
                "gloves":     f"kln_{s}_pavise_captain_gauntlets",
                "legs":       f"kln_{s}_suurgild_syndic_hose",
                "feet":       f"kln_{s}_suurgild_syndic_boots",
                "back":       f"kln_{s}_suurgild_syndic_mantle",
                "region":     "karum",
                "role":       "important_npc",
                "char_type":  "important_npc",
                "hold":       {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"},
            },
            "hero_uncrowned_bell_marshal": {
                "head":       f"kln_{s}_maleva_pikeman_jingasa",
                "torso":      f"kln_{s}_maleva_pikeman_brigandine",
                "gloves":     f"kln_{s}_sampo_founder_gauntlets",
                "legs":       f"kln_{s}_maleva_pikeman_kusazuri",
                "feet":       f"kln_{s}_maleva_pikeman_greaves",
                "back":       f"kln_{s}_vanem_elder_cloak",
                "region":     "ikki",
                "role":       "important_npc",
                "char_type":  "important_npc",
                "hold":       {"R": "kur_ikki_katana", "L": "kur_ikki_katana_scabbard"},
            },
            "pc_suudme_treaty_envoy": {
                "head":       f"kln_{s}_clearing_broker_mondop",
                "torso":      f"kln_{s}_clearing_broker_kaftan",
                "gloves":     f"kln_{s}_treaty_marine_gauntlets",
                "legs":       f"kln_{s}_treaty_marine_tassets",
                "feet":       f"kln_{s}_clearing_broker_boots",
                "back":       f"kln_{s}_kellakoda_cantor_mantle",
                "region":     "suudme",
                "role":       "pc",
                "char_type":  "pc",
                "hold":       {"R": "kur_suud_dha_sword", "L": "kur_suud_dha_scabbard"},
            },
        }
        if is_m:
            out["karum_suurgild_syndic"]["beard"] = "beard_s5_04_burgher_round"
            out["ikki_sampo_bellfounder"]["beard"] = "beard_s4_04_square_spade"
            out["ikki_vanem_elder"]["beard"] = "beard_s4_08_long_patriarch"
            out["suudme_clearing_broker"]["beard"] = "beard_s1_07_babylonian_curls"
            out["hero_suurgild_high_syndic"]["beard"] = "beard_s5_03_french_fork"
            out["hero_uncrowned_bell_marshal"]["beard"] = "beard_s4_03_sharp_ducktail"
        return out

    tiers_list: List[List[Any]] = [[tid, share] for tid, share, _, _ in KLN_TIER_ORDER] + [
        ["hero_suurgild_high_syndic", 0.0],
        ["hero_uncrowned_bell_marshal", 0.0],
        ["pc_suudme_treaty_envoy", 0.0],
    ]
    tier_labels: Dict[str, str] = {tid: lbl for tid, _, _, lbl in KLN_TIER_ORDER}
    tier_labels.update({
        "hero_suurgild_high_syndic":   "Alderman Lembit Merevaik · Kaarum-Linna Suurgild High Syndic",
        "hero_uncrowned_bell_marshal": "Vanem-Marshal Ilmar Raudkell (MC-12) · Talku-Küla Uncrowned Bell",
        "pc_suudme_treaty_envoy":      "Aino Tooka-Vanem · Suudme-Kaarum Bilingual Treaty Envoy (PC)",
    })

    m_out = _outfits_for("m")
    f_out = _outfits_for("f")

    def _slot_only_outfit(od: Dict[str, Any]) -> Dict[str, str]:
        return {sl: str(od[sl]) for sl in ("head", "torso", "gloves", "legs", "feet", "back")}

    named_characters: List[Dict[str, Any]] = [
        {
            "id": "kulanewa_suurgild_high_syndic",
            "name": "Alderman Lembit Merevaik (Suurgild High Syndic)",
            "title": "Kaarum-Linna Suurgild · High Syndic of the Osakott Clearing-House",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "kulanewa",
            "tier": "hero_suurgild_high_syndic",
            "region": "karum",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 8101,
            "ancestry": {"asian": 0.45, "caucasian": 0.48, "african": 0.07},
            "skin": "#cba177",
            "hair": "short02",
            "hair_color": "#4d3321",
            "eye_color": "#486682",
            "beard": "beard_s5_03_french_fork",
            "morph": {"height": 0.16, "muscle": 0.28, "weight": 0.18, "age": 0.38},
            "outfit": _slot_only_outfit(m_out["hero_suurgild_high_syndic"]),
            "hold": {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"},
        },
        {
            "id": "kulanewa_uncrowned_bell_marshal",
            "name": "Vanem-Marshal Ilmar Raudkell (MC-12 · The Uncrowned Bell)",
            "title": "Talku-Küla Covenant-Communes · Elected Vanem Marshal of the Maleva",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "kulanewa",
            "tier": "hero_uncrowned_bell_marshal",
            "region": "ikki",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 8122,
            "ancestry": {"asian": 0.58, "caucasian": 0.35, "african": 0.07},
            "skin": "#b68658",
            "hair": "ponytail01",
            "hair_color": "#241811",
            "eye_color": "#727b86",
            "beard": "beard_s4_03_sharp_ducktail",
            "morph": {"height": 0.22, "muscle": 0.56, "weight": 0.12, "age": 0.30},
            "outfit": _slot_only_outfit(m_out["hero_uncrowned_bell_marshal"]),
            "hold": {"R": "kur_ikki_katana", "L": "kur_ikki_katana_scabbard"},
        },
        {
            "id": "pc_suudme_treaty_envoy",
            "name": "Aino Tooka-Vanem (Suudme-Kaarum Treaty Envoy)",
            "title": "Suudme-Kaarum & Tooka-Hoov · Bilingual Finnic-Rian Treaty Factor (PC)",
            "char_type": "pc",
            "role": "pc",
            "people": "kulanewa",
            "tier": "pc_suudme_treaty_envoy",
            "region": "suudme",
            "body": "mpfb_female",
            "sex": "f",
            "seed": 8143,
            "ancestry": {"asian": 0.46, "caucasian": 0.28, "african": 0.26},
            "skin": "#9c6c42",
            "hair": "elvs_reverse_french_braid_bun",
            "hair_color": "#332318",
            "eye_color": "#396963",
            "beard": None,
            "morph": {"height": 0.08, "muscle": 0.32, "weight": -0.06, "age": 0.12},
            "outfit": _slot_only_outfit(f_out["pc_suudme_treaty_envoy"]),
            "hold": {"R": "kur_suud_dha_sword", "L": "kur_suud_dha_scabbard"},
        },
    ]

    people_entry: Dict[str, Any] = {
        "id": CULTURE_ID,
        "name": "Kulanewa Free-Towns",
        "aliases": ["kulaneva", "suur_neva", "free_towns"],
        "region": "Arcflow · Suur-Neva, Mere-Upe & Ria Sound Estuary",
        "godot_native": True,
        "scale": 1.0,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "The Kulanewa Free-Towns ('Kaks Kuluunat, Üks Raamat' / 'Two Crowns, One Ledger', ~125,000 souls across the "
            "Suur-Neva, Mere-Upe, Musta-Jõgi, and Helme-Koski basin to Ria Sound — kits/kulanewa/PLAN.md): Finnic-Baltic "
            "Kulaneva-keel mercantile & foundry towns spanning all three cultural zones: (1) Kaarum-Linna Suurgild joint-stock "
            "merchant-banker syndicates, (2) Ilma-Kuluuna Talku-Küla egalitarian communes of The Uncrowned Bell, and "
            "(3) Suudme-Kaarum / Tooka-Hoov Rian-assimilated estuary towns (12 symmetric M+F 1K PBR tiers + 3 Named Heroes/PCs)."
        ),
        "ancestry": {
            "asian":     [0.35, 0.72],
            "caucasian": [0.22, 0.58],
            "african":   [0.05, 0.25],
        },
        "skin": ["#dfc09e", "#cba177", "#b68658", "#9c6c42", "#7d5133"],
        "hair": ["#1e1611", "#332318", "#4d3321", "#6b472b", "#8a5e36", "#a87c44"],
        "eyes": ["#3b2414", "#6b4722", "#946b28", "#4d6b3b", "#396963", "#486682", "#727b86"],
        "grey": 0.48,
        "beard": 0.52,
        "morph": {
            "muscle": [0.08, 0.58],
            "weight": [-0.12, 0.36],
        },
        "styles": {
            "male": [
                "short02", "long01", "ponytail01", "braid01",
                "fourstrandbraid", "culturalibre_hair_02", "Short_Hair_B", "Low_Fade",
            ],
            "female": [
                "braid01", "fourstrandbraid", "elvs_double_mh_braid",
                "elvs_reverse_french_braid_bun", "rehmanpolanski_hair_bun_brown",
                "long01", "ponytail01", "bob02",
            ],
        },
        "tiers": tiers_list,
        "tier_shares": {t[0]: t[1] for t in tiers_list},
        "tier_labels": tier_labels,
        "outfits": {"male": m_out, "female": f_out},
        "named_characters": named_characters,
    }
    return people_entry, named_characters


# ===========================================================================================================
# 5. PARALLEL SHARD COMPILER & COMPREHENSIVE RIG / WEIGHT / PBR / BOUNDS AUDIT
# ===========================================================================================================

def _compile_shard(task: Tuple[str, List[str]]) -> Tuple[str, List[Dict[str, Any]], float]:
    sex, tids = task
    t0 = time.perf_counter()
    with kln_compiler_scope():
        set_body("mpfb_male" if sex == "m" else "mpfb_female")
        items: List[Dict[str, Any]] = []
        for tid in tids:
            items.extend(build_kln_tier(tid, sex))
    return sex, items, round(time.perf_counter() - t0, 2)


def audit_kulanewa_wardrobe(
    manifest_path: Path,
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> None:
    """Comprehensive automated audit across all 144 garment `.glb`s, 8 `kl_*` props, and `kur_{rep,ikki,suud}_*` arms."""
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F=144, got {len(male_items)}M+{len(female_items)}F!"

    # 1. Verify positive shares sum to 1.000000 and all 0.0-share presets sit strictly LAST
    pos_sum = round(sum(float(w) for _, w in people_entry["tiers"] if float(w) > 0.0), 6)
    assert abs(pos_sum - 1.0) < 1e-9, f"Positive tier shares sum to {pos_sum} != 1.000000!"
    seen_zero = False
    for tid, w in people_entry["tiers"]:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive tier {tid} placed after 0.0-share tier!"

    # 2. Load prop manifests (`kur_rep_*`, `kur_ikki_*`, `kur_suud_*`, and `kl_*`) to verify `R` vs `L` hand compatibility
    known_props: Dict[str, Dict[str, Any]] = {}
    for m_fn in (
        "kuruneva_republican_arms_manifest.json",
        "kuruneva_ikki_arms_manifest.json",
        "kuruneva_suudme_arms_manifest.json",
        "kulanewa_props_manifest.json",
    ):
        mp = OUT_MANIFEST_DIR / m_fn
        assert mp.exists(), f"Required prop manifest missing: {mp}"
        for pr in json.loads(mp.read_text(encoding="utf-8")).get("props", []):
            known_props[pr["id"]] = pr

    # 3. Verify every outfit slot & hold prop on both male & female
    m_map = {it["id"]: it for it in male_items}
    f_map = {it["id"]: it for it in female_items}
    for sk, imap in (("male", m_map), ("female", f_map)):
        kit_doc = json.loads((GODOT_CHAR_DIR / ("mpfb_male" if sk == "male" else "mpfb_female") / "kit.json").read_text(encoding="utf-8"))
        valid_hairs = {it["id"] for it in kit_doc["items"] if it.get("slot") == "hair"}
        valid_beards = {it["id"] for it in kit_doc["items"] if it.get("slot") == "beard"}
        for h_st in people_entry["styles"][sk]:
            assert h_st in valid_hairs, f"Invalid {sk} hair style: {h_st}"
        for tid, _ in people_entry["tiers"]:
            outf = people_entry["outfits"][sk][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in imap and imap[gid]["slot"] == sl, f"Slot mismatch {sk}.{tid}.{sl}: {gid}"
            if sk == "male" and outf.get("beard"):
                assert outf["beard"] in valid_beards, f"Invalid beard {outf['beard']} on {tid}"
            for hk, pid in (outf.get("hold") or {}).items():
                assert pid in known_props, f"Unknown hold prop {pid} in {sk}.{tid}.{hk}"
                assert known_props[pid]["hand"] == hk, f"Hand mismatch {pid}: expected {known_props[pid]['hand']}, got {hk}"

    # 4. Inspect every single one of the 144 `.glb`s + `.gshapes.bin`s (rig weights, torso z-cap, 1K Q95 PBR, bounds, NaNs)
    top_by_body: Dict[str, float] = {}
    for b_id in ("mpfb_male", "mpfb_female"):
        set_body(b_id)
        top_by_body[b_id] = float(core.TOP)

    n_checked = 0
    for body_id, items_seq in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        top_z = top_by_body[body_id]
        for it in items_seq:
            gid = it["id"]
            sl = it["slot"]
            glb_p = GODOT_CHAR_DIR / it["glb"]
            gsh_p = glb_p.with_suffix(".gshapes.bin")
            assert glb_p.exists() and gsh_p.exists() and gsh_p.stat().st_size > 128, f"Missing GLB/GSH1 for {gid}"
            j, b = glbio.read_glb(glb_p.read_bytes())
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            assert "COLOR_0" not in at, f"{gid} has bare vertex-color surface!"
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid} missing {req}!"

            # Texture resolution & JPEG check (`1024x1024` Albedo/Normal + `512x512` ORM)
            imgs = j.get("images", [])
            assert len(imgs) >= 3, f"{gid} has <3 PBR images!"
            for im_m in imgs:
                assert im_m.get("mimeType") == "image/jpeg", f"{gid} image {im_m.get('name')} is not JPEG!"
                bv = j["bufferViews"][im_m["bufferView"]]
                pil_im = Image.open(io.BytesIO(bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])))
                nm_i = str(im_m.get("name", ""))
                if nm_i.endswith("_orm"):
                    assert pil_im.size == (512, 512), f"{gid} ORM size {pil_im.size} != (512, 512)"
                else:
                    assert pil_im.size == (1024, 1024), f"{gid} {nm_i} size {pil_im.size} != (1024, 1024)"

            # Geometry bounds & `torso` `z <= core.TOP - 0.008` check (`GLB Y == build Z`)
            P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
            assert np.isfinite(P_arr).all(), f"{gid} contains NaN/Inf positions!"
            span = P_arr.max(axis=0) - P_arr.min(axis=0)
            assert (span > 0.01).all() and (span < 2.2).all(), f"{gid} implausible bounds span={span}"
            if sl == "torso":
                max_y_gl = float(P_arr[:, 1].max())
                assert max_y_gl <= top_z - 0.008 + 1e-4, f"{gid} torso exceeds core.TOP - 0.008 ({max_y_gl:.4f} > {top_z - 0.008:.4f})!"

            # Zero `Head` / `face_*` bone weights on non-`head` slots
            if sl != "head":
                skin = j["skins"][0]
                jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
                forbid = {idx for idx, nm in enumerate(jnames) if nm == "Head" or nm.startswith("face_") or nm in ("LeftEye", "RightEye", "Jaw")}
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad = np.isin(JJ, list(forbid)) & (WW > 0)
                assert not bad.any(), f"{gid} ({sl}) has forbidden Head/face_* weights on {int(bad.any(axis=1).sum())} verts!"
            n_checked += 1

    # 5. Cross-slot outfit clearance check (`feet` sole >= -0.008 m, `torso` vs `back` dorsal clearance)
    for sk, b_id in (("male", "mpfb_male"), ("female", "mpfb_female")):
        for tid, _ in people_entry["tiers"]:
            outf = people_entry["outfits"][sk][tid]
            ft_glb = GODOT_CHAR_DIR / "pieces" / b_id / f"{outf['feet']}.glb"
            jf, bf = glbio.read_glb(ft_glb.read_bytes())
            Pf = glbio.accessor(jf, bf, jf["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
            assert float(Pf[:, 1].min()) >= -0.008, f"{outf['feet']} sole sinks below floor ({Pf[:, 1].min():.4f} m)!"

            tr_glb = GODOT_CHAR_DIR / "pieces" / b_id / f"{outf['torso']}.glb"
            bk_glb = GODOT_CHAR_DIR / "pieces" / b_id / f"{outf['back']}.glb"
            jt, bt = glbio.read_glb(tr_glb.read_bytes())
            jb, bb = glbio.read_glb(bk_glb.read_bytes())
            Pt = arms2.from_gl(glbio.accessor(jt, bt, jt["meshes"][0]["primitives"][0]["attributes"]["POSITION"]).astype(np.float64))
            Pb = arms2.from_gl(glbio.accessor(jb, bb, jb["meshes"][0]["primitives"][0]["attributes"]["POSITION"]).astype(np.float64))
            # Outer rear face of `back` item at mid-thorax must sit cleanly behind `torso` back!
            t_mid = Pt[(Pt[:, 1] > 0.04) & (np.abs(Pt[:, 0]) < 0.08) & (Pt[:, 2] > 1.05) & (Pt[:, 2] < 1.30)]
            b_mid = Pb[(Pb[:, 1] > 0.04) & (np.abs(Pb[:, 0]) < 0.08) & (Pb[:, 2] > 1.05) & (Pb[:, 2] < 1.30)]
            if len(t_mid) and len(b_mid):
                assert float(b_mid[:, 1].max()) >= float(t_mid[:, 1].max()) + 0.004, (
                    f"{sk}.{tid}: back {outf['back']} buried inside torso {outf['torso']}!"
                )

    print(
        f"[KULANEWA AUDIT PASS] {n_checked}/144 garment GLBs + 15 M/F tier/hero outfits verified: "
        f"0 Head/face_* leaks, 100% torso z <= TOP - 0.008, 100% 1024x1024 Q95 Albedo+Normal + 512 ORM, "
        f"0 floor-sinks, 0 buried dorsal packs/capes!"
    )


def main() -> None:
    t0 = time.perf_counter()
    all_tids = [t[0] for t in KLN_TIER_ORDER]
    print(f"[kulanewa_native] Compiling 12 Kulanewa M+F tiers (144 1K PBR garments) in low-RAM single-process mode...")
    m_by_id: Dict[str, Dict[str, Any]] = {}
    f_by_id: Dict[str, Dict[str, Any]] = {}

    with kln_compiler_scope():
        import gc
        for sex, body_id, target in (("m", "mpfb_male", m_by_id), ("f", "mpfb_female", f_by_id)):
            t_b = time.perf_counter()
            set_body(body_id)
            for tid in all_tids:
                for it in build_kln_tier(tid, sex):
                    target[it["id"]] = it
                gc.collect()
            gnat._PATTERN_PBR_CACHE.clear()
            gnat._LIB_PBR_CACHE.clear()
            gc.collect()
            print(f"  [BODY OK] {body_id}: +{len(target)} garments in {time.perf_counter() - t_b:.2f}s")

    people_entry, named_chars = build_kulanewa_people_and_heroes()

    # Order male_items & female_items deterministically following `KLN_TIER_ORDER` x 6 slots!
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    for tid, _, _, _ in KLN_TIER_ORDER:
        for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
            male_items.append(m_by_id[people_entry["outfits"]["male"][tid][sl]])
            female_items.append(f_by_id[people_entry["outfits"]["female"][tid][sl]])

    elapsed = time.perf_counter() - t0
    manifest_p = gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="kulanewa",
    )
    # Attach top-level `named_characters` to `kulanewa_manifest.json` as well for direct manifest consumers
    doc = json.loads(manifest_p.read_text(encoding="utf-8"))
    doc["named_characters"] = named_chars
    manifest_p.write_text(json.dumps(doc, indent=1), encoding="utf-8", newline="\n")

    audit_kulanewa_wardrobe(manifest_p, people_entry, male_items, female_items)


if __name__ == "__main__":
    main()
