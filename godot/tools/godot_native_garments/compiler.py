"""Godot-Native 1K PBR Garment & Prop Compiler v2 (`godot/tools/godot_native_garments/compiler.py`).

v2 Upgrades (`GODOT-LOOK-PLAN` C5, M2, M7–M10, R1/R4):
  - Lean, high-fidelity `.glb` encoding (~`360–460 KB`/piece, `3.5x` smaller than v1 triple-PNG):
      * `1024x1024` sRGB Albedo as **JPEG Q95** (RGBA PNG + `alphaMode: MASK` only when `alpha_cut > 0`)
      * `1024x1024` OpenGL Tangent-Space Normal as **JPEG Q95** (library + cultural pattern + procedural relief)
      * `512x512` Packed ORM (`R = Baked 3D Multi-Part AO`, `G = Roughness`, `B = Metallic`) as **JPEG Q95 (4:4:4)**
  - `FABRIC_PBR_SPEC` covering all `95+` fabrics in `garments/paint.py` + automatic cultural motif pattern
    `normal.jpg` / `roughness.png` resolution + `keep >= 0.68` true multi-hue chromaticity preservation
  - Real 3D multi-part self & cavity Ambient Occlusion (`cKDTree` hemisphere occlusion under collars, belts,
    baldrics, pauldrons, tassets, and dorsal packs) baked directly into `ORM.r`
  - Zero-triangle `TEXCOORD_1` (`UV2`) signed `[-1..+1]` strip/band/rim bevel coordinates (`crease_uv2 = true`,
    `edge_bevel = 0.0045..0.0085`) on every `Part`, plus automatic `solidify_plate_grid(..., thick=0.0038,
    rim_lip=0.0016)` on legacy 1-sided open `armor.*` / `metal.*` sheets
  - Precomputed per-mip normal variance (`mip_var_lo` / `mip_var_hi`) for M2 specular anti-aliasing and Forward+
    material lobes (`clearcoat`, `anisotropy`, `backlight`, `detail_layer`) stored in `kit` item metadata
  - Zero files written or modified inside `core/charactermodels/`!
"""
from __future__ import annotations

import base64
import copy
import io
import json
import math
import os
import shutil
import struct
import sys
import tempfile
import time
from pathlib import Path
from types import SimpleNamespace
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import arms2
import glbio
import make_mpfb
import mods
from garments import core as gcore
from garments import paint as gpaint
from garments.types import plate_forge as gplate_forge

# Preserve original `assemble_garment` reference even when `recompile_legacy_cultures.py` monkeypatches `gcore.assemble_garment`!
_ORIG_ASSEMBLE_GARMENT = gcore.assemble_garment

TEX_NATIVE = 1024
TEX_ORM = 512
_PATTERN_PBR_CACHE: Dict[str, Optional[Dict[str, np.ndarray]]] = {}
_LIB_PBR_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}

# ===========================================================================================================
# `FABRIC_PBR_SPEC` — Canonical PBR Material Class Table for All 95+ `paint.py:FABRIC` Entries
# Fields: (rough_base, metallic, clearcoat_k, clearcoat_rough, aniso_k, backlight_rgb, detail_layer, relief, bevel_m)
# detail_layer: -1=none (lacquer/glass), 1=leather/skin pores, 2=bark/straw/wood, 3=metal, 4=cloth weave
# ===========================================================================================================
FABRIC_PBR_SPEC: Dict[str, Dict[str, Any]] = {
    # --- Forged, Hammered, Brushed & Salvage Metals ---
    "metal.gold":                   {"rough": 0.22, "metal": 0.96, "aniso": 0.36, "detail": 3, "bevel": 0.0065},
    "metal.bronze":                 {"rough": 0.30, "metal": 0.92, "aniso": 0.30, "detail": 3, "bevel": 0.0068},
    "metal.bronze.verdigris":       {"rough": 0.44, "metal": 0.78, "aniso": 0.18, "detail": 3, "bevel": 0.0068},
    "metal.brass":                  {"rough": 0.26, "metal": 0.94, "aniso": 0.32, "detail": 3, "bevel": 0.0065},
    "metal.brass.braid":            {"rough": 0.32, "metal": 0.90, "aniso": 0.42, "detail": 3, "bevel": 0.0055},
    "metal.iron":                   {"rough": 0.38, "metal": 0.89, "aniso": 0.24, "detail": 3, "bevel": 0.0070},
    "metal.steel":                  {"rough": 0.28, "metal": 0.94, "aniso": 0.38, "detail": 3, "bevel": 0.0070},
    "metal.steel.hammered":         {"rough": 0.31, "metal": 0.93, "aniso": 0.28, "detail": 3, "bevel": 0.0072},
    "metal.steel.brushed":          {"rough": 0.26, "metal": 0.95, "aniso": 0.52, "detail": 3, "bevel": 0.0070, "relief": "watered_fluted"},
    "metal.paktong.brushed":        {"rough": 0.24, "metal": 0.95, "aniso": 0.50, "detail": 3, "bevel": 0.0068},
    "metal.tin.patchwork":          {"rough": 0.34, "metal": 0.88, "aniso": 0.26, "detail": 3, "bevel": 0.0062},
    # --- Metallic Plate, Mail, Scale & Lamellar Armours ---
    "armor.republic.cuirass_steel": {"rough": 0.27, "metal": 0.94, "aniso": 0.40, "detail": 3, "bevel": 0.0078},
    "armor.lorica.lames":           {"rough": 0.30, "metal": 0.92, "aniso": 0.36, "detail": 3, "bevel": 0.0075, "relief": "kozane_lacquer"},
    "armor.lamellar.bronze":        {"rough": 0.29, "metal": 0.92, "aniso": 0.30, "detail": 3, "bevel": 0.0070, "relief": "kozane_lacquer"},
    "armor.lamellar.iron":          {"rough": 0.36, "metal": 0.89, "aniso": 0.24, "detail": 3, "bevel": 0.0070, "relief": "kozane_lacquer"},
    "armor.mail.hamata":            {"rough": 0.38, "metal": 0.88, "aniso": 0.20, "detail": 3, "bevel": 0.0055},
    "armor.scale.squamata":         {"rough": 0.31, "metal": 0.91, "aniso": 0.28, "detail": 3, "bevel": 0.0065, "relief": "cuneiform_scale"},
    "armor.uruk.slab_iron":         {"rough": 0.42, "metal": 0.88, "aniso": 0.22, "detail": 3, "bevel": 0.0082},
    "armor.salvage.tread_plate":    {"rough": 0.40, "metal": 0.86, "aniso": 0.20, "detail": 3, "bevel": 0.0075},
    "armor.salvage.ark_barnacle":   {"rough": 0.52, "metal": 0.72, "aniso": 0.00, "detail": 0, "bevel": 0.0072},
    "armor.ancient.hex_weave":      {"rough": 0.24, "metal": 0.38, "cc": (0.62, 0.12), "aniso": 0.25, "detail": 3, "bevel": 0.0072},
    # --- Urushi Lacquer, Carapace, Porcelain, Nacre, Glass & Stone (STRICT 0.00 METAL where non-metal!) ---
    "armor.lamellar.urushi":        {"rough": 0.16, "metal": 0.00, "cc": (0.88, 0.08), "detail": -1, "bevel": 0.0068, "relief": "kozane_lacquer"},
    "ceramic.mask.porcelain":       {"rough": 0.15, "metal": 0.00, "cc": (0.86, 0.08), "detail": -1, "bevel": 0.0065},
    "glass.moonglass.leaded":       {"rough": 0.14, "metal": 0.05, "cc": (0.90, 0.07), "detail": -1, "bevel": 0.0060},
    "beads.glass":                  {"rough": 0.18, "metal": 0.04, "cc": (0.82, 0.09), "detail": -1, "bevel": 0.0048},
    "shell.nacre":                  {"rough": 0.20, "metal": 0.06, "cc": (0.80, 0.10), "aniso": 0.34, "detail": -1, "bevel": 0.0055},
    "stone.ammolite.opalshell":     {"rough": 0.19, "metal": 0.04, "cc": (0.84, 0.09), "aniso": 0.30, "detail": -1, "bevel": 0.0060},
    "stone.obsidian.pancake_flaked": {"rough": 0.18, "metal": 0.00, "cc": (0.78, 0.10), "detail": 0, "bevel": 0.0068},
    "leather.chitin.carapace":      {"rough": 0.22, "metal": 0.00, "cc": (0.76, 0.11), "detail": 1, "bevel": 0.0072, "relief": "salamander_scute"},
    "armor.lamellar.chitin":        {"rough": 0.24, "metal": 0.00, "cc": (0.74, 0.12), "detail": 1, "bevel": 0.0070, "relief": "kozane_lacquer"},
    "chitin.shroudant.bronze":      {"rough": 0.25, "metal": 0.00, "cc": (0.72, 0.12), "detail": 1, "bevel": 0.0068},
    "armor.osteoderm.scute":        {"rough": 0.42, "metal": 0.00, "cc": (0.28, 0.22), "detail": 1, "bevel": 0.0072, "relief": "salamander_scute"},
    "armor.lamellar.horn":          {"rough": 0.38, "metal": 0.00, "cc": (0.35, 0.18), "backlight": (0.12, 0.09, 0.05), "detail": 2, "bevel": 0.0065, "relief": "kozane_lacquer"},
    "armor.lamellar.rawhide":       {"rough": 0.54, "metal": 0.00, "detail": 1, "bevel": 0.0065, "relief": "kozane_lacquer"},
    "armor.linothorax.twill":       {"rough": 0.66, "metal": 0.00, "detail": 4, "bevel": 0.0068},
    "armor.biogel.vat":             {"rough": 0.22, "metal": 0.00, "cc": (0.75, 0.11), "backlight": (0.14, 0.22, 0.18), "detail": -1, "bevel": 0.0060},
    "keratin.beak.hornbill":        {"rough": 0.34, "metal": 0.00, "cc": (0.42, 0.16), "backlight": (0.14, 0.10, 0.05), "detail": 2, "bevel": 0.0060},
    "skin.keratin.beak":            {"rough": 0.36, "metal": 0.00, "cc": (0.38, 0.18), "detail": 2, "bevel": 0.0058},
    # --- Shot Silks, Brocades, Damasks & Velvets (Anisotropic Warp/Weft) ---
    "cloth.silk":                   {"rough": 0.38, "metal": 0.00, "aniso": 0.54, "detail": 4, "bevel": 0.0048},
    "cloth.silk.shot":              {"rough": 0.32, "metal": 0.04, "aniso": 0.64, "detail": 4, "bevel": 0.0048},
    "cloth.silk.slub":              {"rough": 0.44, "metal": 0.00, "aniso": 0.46, "detail": 4, "bevel": 0.0050},
    "cloth.silk.spider":            {"rough": 0.34, "metal": 0.00, "aniso": 0.58, "backlight": (0.24, 0.22, 0.20), "detail": 4, "bevel": 0.0045},
    "cloth.silk.beadcone":          {"rough": 0.36, "metal": 0.08, "aniso": 0.50, "detail": 4, "bevel": 0.0052},
    "cloth.silk.golden_cable":      {"rough": 0.30, "metal": 0.32, "aniso": 0.58, "detail": 4, "bevel": 0.0054},
    "cloth.brocade.damask":         {"rough": 0.40, "metal": 0.12, "aniso": 0.50, "detail": 4, "bevel": 0.0054},
    "cloth.bazin":                  {"rough": 0.36, "metal": 0.00, "cc": (0.26, 0.22), "aniso": 0.48, "detail": 4, "bevel": 0.0052},
    "cloth.bazin.damask":           {"rough": 0.35, "metal": 0.00, "cc": (0.28, 0.20), "aniso": 0.52, "detail": 4, "bevel": 0.0052},
    "cloth.velvet":                 {"rough": 0.78, "metal": 0.00, "aniso": 0.24, "detail": 4, "bevel": 0.0055},
    "cloth.velvet.cut":             {"rough": 0.76, "metal": 0.00, "aniso": 0.26, "detail": 4, "bevel": 0.0055},
    "cloth.mylar.foil":             {"rough": 0.18, "metal": 0.88, "aniso": 0.42, "detail": -1, "bevel": 0.0050},
    "cloth.voidsuit.mlis":          {"rough": 0.32, "metal": 0.35, "cc": (0.35, 0.18), "detail": 4, "bevel": 0.0062},
    "cloth.cryo.elastomer":         {"rough": 0.38, "metal": 0.00, "cc": (0.32, 0.20), "detail": 1, "bevel": 0.0062},
    # --- Thin Linens, Muslins, Plumes & Translucent Hides (Subsurface Backlight) ---
    "cloth.cotton.muslin":          {"rough": 0.70, "metal": 0.00, "backlight": (0.30, 0.27, 0.22), "detail": 4, "bevel": 0.0045},
    "cloth.linen.sea":              {"rough": 0.68, "metal": 0.00, "backlight": (0.24, 0.22, 0.18), "detail": 4, "bevel": 0.0048},
    "cloth.ramie.stepped":          {"rough": 0.66, "metal": 0.00, "backlight": (0.20, 0.18, 0.14), "detail": 4, "bevel": 0.0048},
    "cloth.plain":                  {"rough": 0.74, "metal": 0.00, "backlight": (0.16, 0.14, 0.11), "detail": 4, "bevel": 0.0048},
    "cloth.weave.plain":            {"rough": 0.76, "metal": 0.00, "backlight": (0.14, 0.12, 0.10), "detail": 4, "bevel": 0.0048},
    "hide.gut":                     {"rough": 0.34, "metal": 0.00, "cc": (0.45, 0.16), "backlight": (0.32, 0.26, 0.16), "detail": 1, "bevel": 0.0052},
    "plumage.feathers.raptor":      {"rough": 0.56, "metal": 0.00, "aniso": 0.44, "backlight": (0.22, 0.18, 0.14), "detail": 2, "bevel": 0.0045},
    "plumage.contour.corvid":       {"rough": 0.38, "metal": 0.06, "cc": (0.30, 0.18), "aniso": 0.52, "detail": 2, "bevel": 0.0045},
    # --- Oiled Cloths, Waxed Canvases, Leathers & Cuir Bouilli ---
    "cloth.oiled":                  {"rough": 0.44, "metal": 0.00, "cc": (0.34, 0.20), "detail": 4, "bevel": 0.0060},
    "cloth.canvas.oiled":           {"rough": 0.46, "metal": 0.00, "cc": (0.32, 0.22), "detail": 4, "bevel": 0.0062},
    "cloth.oiled.alkali":           {"rough": 0.48, "metal": 0.00, "cc": (0.28, 0.24), "detail": 4, "bevel": 0.0062},
    "cloth.oilskin.tarred_seams":   {"rough": 0.36, "metal": 0.00, "cc": (0.52, 0.16), "detail": 1, "bevel": 0.0068},
    "cloth.kelp.oilskin":           {"rough": 0.34, "metal": 0.00, "cc": (0.56, 0.15), "detail": 1, "bevel": 0.0062},
    "cloth.lead.oiled":             {"rough": 0.42, "metal": 0.18, "cc": (0.30, 0.20), "detail": 1, "bevel": 0.0068},
    "hide.sealslick.oiled":         {"rough": 0.32, "metal": 0.00, "cc": (0.54, 0.15), "detail": 1, "bevel": 0.0062},
    "leather.polished":             {"rough": 0.38, "metal": 0.00, "cc": (0.32, 0.18), "detail": 1, "bevel": 0.0068},
    "leather.cuir_bouilli":         {"rough": 0.42, "metal": 0.00, "cc": (0.28, 0.20), "detail": 1, "bevel": 0.0075},
    "leather.pteruges.studded":     {"rough": 0.48, "metal": 0.12, "detail": 1, "bevel": 0.0072},
    "leather.foundry.pigskin":      {"rough": 0.56, "metal": 0.00, "detail": 1, "bevel": 0.0070},
    "leather.shagreen.rayskin":     {"rough": 0.46, "metal": 0.00, "cc": (0.24, 0.22), "detail": 1, "bevel": 0.0062},
    "leather.reptile.scute":        {"rough": 0.38, "metal": 0.00, "cc": (0.38, 0.18), "detail": 1, "bevel": 0.0068, "relief": "salamander_scute"},
    "leather.buckskin":             {"rough": 0.72, "metal": 0.00, "detail": 1, "bevel": 0.0058},
    "hide.panels.sewn":             {"rough": 0.70, "metal": 0.00, "detail": 1, "bevel": 0.0060},
    "skin.amphibian.warty_toad":    {"rough": 0.40, "metal": 0.00, "cc": (0.42, 0.16), "detail": 1, "bevel": 0.0055},
    "rubber.tyre":                  {"rough": 0.62, "metal": 0.00, "detail": 1, "bevel": 0.0072},
    # --- Quilted Gambesons, Fulled Wools, Boiled Felts, Burlaps, Furs & Bark/Reed ---
    "cloth.quilted":                {"rough": 0.78, "metal": 0.00, "detail": 4, "bevel": 0.0065, "relief": "quilted_kazaghand"},
    "cloth.quilted.diamond":        {"rough": 0.76, "metal": 0.00, "detail": 4, "bevel": 0.0068, "relief": "quilted_kazaghand"},
    "cloth.quilted.channel":        {"rough": 0.77, "metal": 0.00, "detail": 4, "bevel": 0.0065, "relief": "pleated_hakama"},
    "cloth.weave.twill":            {"rough": 0.80, "metal": 0.00, "detail": 4, "bevel": 0.0052},
    "cloth.cotton.coarse":          {"rough": 0.82, "metal": 0.00, "detail": 4, "bevel": 0.0052},
    "cloth.canvas.duck.army":       {"rough": 0.81, "metal": 0.00, "detail": 4, "bevel": 0.0058},
    "cloth.slops.abaca_stripe":     {"rough": 0.80, "metal": 0.00, "detail": 4, "bevel": 0.0054},
    "cloth.gansey.sea_knit":        {"rough": 0.85, "metal": 0.00, "detail": 4, "bevel": 0.0058},
    "cloth.wool":                   {"rough": 0.85, "metal": 0.00, "detail": 4, "bevel": 0.0055},
    "cloth.wool.fulled":            {"rough": 0.86, "metal": 0.00, "detail": 4, "bevel": 0.0060},
    "cloth.wool.hoar_orchil":       {"rough": 0.84, "metal": 0.00, "detail": 4, "bevel": 0.0058},
    "cloth.tent.black":             {"rough": 0.88, "metal": 0.00, "detail": 4, "bevel": 0.0060},
    "cloth.felt":                   {"rough": 0.90, "metal": 0.00, "detail": 4, "bevel": 0.0062},
    "cloth.felt.boiled":            {"rough": 0.91, "metal": 0.00, "detail": 4, "bevel": 0.0068},
    "cloth.weave.burlap":           {"rough": 0.90, "metal": 0.00, "detail": 4, "bevel": 0.0055},
    "cloth.fungal.mycelium":        {"rough": 0.84, "metal": 0.00, "detail": 1, "bevel": 0.0058},
    "cloth.seaweed":                {"rough": 0.52, "metal": 0.00, "cc": (0.28, 0.22), "detail": 2, "bevel": 0.0052},
    "cloth.bark.tapa":              {"rough": 0.82, "metal": 0.00, "detail": 2, "bevel": 0.0058},
    "cloth.bark.cedar":             {"rough": 0.84, "metal": 0.00, "detail": 2, "bevel": 0.0060},
    "straw.plaited":                {"rough": 0.78, "metal": 0.00, "aniso": 0.22, "detail": 2, "bevel": 0.0060},
    "straw.reed.plaited":           {"rough": 0.76, "metal": 0.00, "aniso": 0.24, "detail": 2, "bevel": 0.0062},
    "fur.short":                    {"rough": 0.82, "metal": 0.00, "aniso": 0.28, "detail": 1, "bevel": 0.0060},
    "fur.astrakhan":                {"rough": 0.80, "metal": 0.00, "aniso": 0.24, "detail": 1, "bevel": 0.0062},
    "fur.sable.sheared":            {"rough": 0.74, "metal": 0.00, "aniso": 0.36, "detail": 1, "bevel": 0.0062},
    "fur.wolf":                     {"rough": 0.84, "metal": 0.00, "aniso": 0.30, "detail": 1, "bevel": 0.0065},
    "fur.yak":                      {"rough": 0.88, "metal": 0.00, "aniso": 0.26, "detail": 1, "bevel": 0.0068},
    "fur.caribou":                  {"rough": 0.84, "metal": 0.00, "aniso": 0.28, "detail": 1, "bevel": 0.0062},
    "fur.muskox":                   {"rough": 0.87, "metal": 0.00, "aniso": 0.26, "detail": 1, "bevel": 0.0068},
}


def resolve_fabric_spec(fab: str) -> Dict[str, Any]:
    """Resolve any fabric ID (including aliases and prefix fallbacks) to its `FABRIC_PBR_SPEC` dictionary."""
    f = gpaint.FABRIC_ALIASES.get(fab, fab).lower().strip()
    if f in FABRIC_PBR_SPEC:
        return FABRIC_PBR_SPEC[f]
    if "urushi" in f or "lacquer" in f:
        return FABRIC_PBR_SPEC["armor.lamellar.urushi"]
    if "chitin" in f or "carapace" in f:
        return FABRIC_PBR_SPEC["leather.chitin.carapace"]
    if f.startswith("metal.gold") or "brass" in f:
        return FABRIC_PBR_SPEC["metal.gold"]
    if f.startswith("metal.bronze") or "copper" in f:
        return FABRIC_PBR_SPEC["metal.bronze"]
    if f.startswith(("metal.", "armor.")):
        return FABRIC_PBR_SPEC["metal.steel"]
    if "silk" in f or "brocade" in f or "damask" in f:
        return FABRIC_PBR_SPEC["cloth.silk"]
    if "leather" in f or "cuir" in f:
        return FABRIC_PBR_SPEC["leather.cuir_bouilli"]
    if "fur." in f:
        return FABRIC_PBR_SPEC["fur.wolf"]
    if "felt" in f:
        return FABRIC_PBR_SPEC["cloth.felt.boiled"]
    return FABRIC_PBR_SPEC["cloth.wool"]


def srgb_hex_to_lin(hx: str) -> Tuple[float, float, float]:
    """Convert `#RRGGBB` sRGB hex to linear `(r, g, b)` tuple expected by `garments.paint`."""
    h = hx.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [((c / 12.92) if c <= 0.04045 else (((c + 0.055) / 1.055) ** 2.4)) for c in vals]
    return (round(lin[0], 5), round(lin[1], 5), round(lin[2], 5))


def register_palette(colors_hex_or_lin: Dict[str, Any]) -> None:
    """Register palette keys into `garments.paint.C` (accepts `#hex` strings or linear RGB tuples)."""
    for k, v in colors_hex_or_lin.items():
        if isinstance(v, str):
            gpaint.C[k] = srgb_hex_to_lin(v)
        else:
            gpaint.C[k] = tuple(float(x) for x in v)


def _resolve_lfs_path(p: Path) -> Path:
    if not p.exists():
        return p
    if hasattr(gpaint, "_resolve_lfs"):
        rp = gpaint._resolve_lfs(p)
        if rp:
            return Path(rp)
    return p


def _is_real_file(p: Path) -> bool:
    rp = _resolve_lfs_path(p)
    if not rp.exists() or rp.stat().st_size < 512:
        return False
    with open(rp, "rb") as f:
        head = f.read(64)
    return not head.startswith(b"version https://git-lfs")


def load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    """Load real on-disk `(albedo_lin, normal_xyz, roughness, alpha)` from `core/materials/patterns/<rel_path>`."""
    key = f"{rel_path}@{size}"
    if key in _PATTERN_PBR_CACHE:
        return _PATTERN_PBR_CACHE[key]
    pdir = PATTERNS_ROOT / rel_path
    alb_p = _resolve_lfs_path(pdir / "albedo.jpg")
    if not _is_real_file(alb_p):
        alb_p = _resolve_lfs_path(pdir / "albedo.png")
    if not _is_real_file(alb_p):
        _PATTERN_PBR_CACHE[key] = None
        return None

    raw_im = Image.open(alb_p)
    alpha_arr: Optional[np.ndarray] = None
    if raw_im.mode in ("RGBA", "LA") or (raw_im.mode == "P" and "transparency" in raw_im.info):
        rgba = np.asarray(raw_im.convert("RGBA").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        alb_srgb = rgba[..., :3]
        if float(rgba[..., 3].min()) < 0.92:
            alpha_arr = rgba[..., 3]
    else:
        alb_srgb = np.asarray(raw_im.convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)

    nrm_p = _resolve_lfs_path(pdir / "normal.jpg")
    if not _is_real_file(nrm_p):
        nrm_p = _resolve_lfs_path(pdir / "normal.png")
    if _is_real_file(nrm_p):
        n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        n_xyz = n_raw * 2.0 - 1.0
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    else:
        lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
        dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 2.0
        dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 2.0
        n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)

    rgh_p = _resolve_lfs_path(pdir / "roughness.png")
    if not _is_real_file(rgh_p):
        rgh_p = _resolve_lfs_path(pdir / "roughness.jpg")
    if _is_real_file(rgh_p):
        rgh = np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    else:
        rgh = np.full((size, size), 0.72, dtype=np.float32)

    res: Dict[str, Any] = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh, "alpha": alpha_arr}
    _PATTERN_PBR_CACHE[key] = res
    return res


def load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
    """Load `(chroma_mul, normal_xyz, roughness, ao)` from `core/materials/library/<lib_id>` preserving `keep >= 0.68` hue drift."""
    if not lib_id:
        return None
    lid = gpaint.FABRIC_ALIASES.get(lib_id, lib_id)
    key = f"{lid}@{size}"
    if key in _LIB_PBR_CACHE:
        return _LIB_PBR_CACHE[key]
    ldir = LIBRARY_ROOT / lid
    if not ldir.is_dir():
        _LIB_PBR_CACHE[key] = None
        return None

    met = None
    for fn in ("metallic.png", "metallic.jpg"):
        mp_p = _resolve_lfs_path(ldir / fn)
        if _is_real_file(mp_p):
            met = np.asarray(Image.open(mp_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            break
    orm_p = _resolve_lfs_path(ldir / "orm.png")
    if _is_real_file(orm_p):
        orm_arr = np.asarray(Image.open(orm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        ao = orm_arr[..., 0]
        rgh = orm_arr[..., 1]
        if met is None:
            met = orm_arr[..., 2]

    chroma_mul = None
    for afn in ("albedo.jpg", "albedo.png"):
        ap = _resolve_lfs_path(ldir / afn)
        if _is_real_file(ap):
            a_srgb = np.asarray(Image.open(ap).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            a_lin = np.power(np.clip(a_srgb, 0.0, 1.0), 2.2)
            # M8 Policy (`keep = 0.72 >= 0.65`): neutralize mean chromaticity while preserving local multi-hue variation!
            mean_rgb = np.maximum(a_lin.mean(axis=(0, 1), keepdims=True), 0.04)
            if met is not None:
                # Multi-material Material Maker PBR set (e.g. bronze lames + leather laces + verdigris): preserve full multi-material chroma & luminance relief!
                chroma_mul = np.clip(a_lin / mean_rgb, 0.28, 1.95).astype(np.float32)
            else:
                rgb_ratio = np.clip(a_lin / mean_rgb, 0.58, 1.55)
                lum = a_lin @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
                lum_ratio = np.clip(lum / max(float(lum.mean()), 0.04), 0.58, 1.55)[..., None]
                # Remove scalar luminance (already applied by paint.py grain) to isolate pure chromatic hue drift at keep=0.72
                chroma_mul = np.clip(1.0 + 0.72 * (rgb_ratio / np.maximum(lum_ratio, 0.25) - 1.0), 0.76, 1.28).astype(np.float32)
            break

    n_xyz = None
    for nfn in ("normal.jpg", "normal.png"):
        np_p = _resolve_lfs_path(ldir / nfn)
        if _is_real_file(np_p):
            n_raw = np.asarray(Image.open(np_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            n_xyz = n_raw * 2.0 - 1.0
            n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
            break

    if n_xyz is None and chroma_mul is None:
        _LIB_PBR_CACHE[key] = None
        return None

    if rgh is None if "rgh" in locals() else True:
        rgh = None
        for fn in ("roughness.png", "roughness.jpg"):
            rp = _resolve_lfs_path(ldir / fn)
            if _is_real_file(rp):
                rgh = np.asarray(Image.open(rp).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
                break
    if ao is None if "ao" in locals() else True:
        ao = None
        for fn in ("ao.jpg", "ao.png"):
            ap = _resolve_lfs_path(ldir / fn)
            if _is_real_file(ap):
                ao = np.asarray(Image.open(ap).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
                break

    res = {"chroma_mul": chroma_mul, "normal_xyz": n_xyz, "roughness": rgh, "ao": ao, "metallic": met}
    _LIB_PBR_CACHE[key] = res
    return res


def _infer_motif_pattern_relpath(p_spec: Dict[str, Any]) -> Optional[str]:
    """Automatically resolve any `paint.py` cultural motif in `bands`/`panels` to its `core/materials/patterns/<rel>` PBR folder!"""
    candidates: List[str] = []
    for pn in p_spec.get("panels", []):
        if len(pn) >= 3 and isinstance(pn[2], str):
            candidates.append(pn[2])
    for bd in p_spec.get("bands", []):
        if len(bd) >= 4 and isinstance(bd[3], str):
            candidates.append(bd[3])
    for st in candidates:
        pack = gpaint.CULTURAL_MOTIF_PACK_MAP.get(st)
        if not pack:
            # Strip common scoped prefixes like `iziz_`, `subj_`
            for pref in ("iziz_", "subj_", "npc_"):
                if st.startswith(pref) and st[len(pref):] in gpaint.CULTURAL_MOTIF_PACK_MAP:
                    pack = gpaint.CULTURAL_MOTIF_PACK_MAP[st[len(pref):]]
                    break
        if pack:
            tex_key = pack[0]
            p_full = gpaint.CULTURAL_TEX_PATHS.get(tex_key)
            if p_full is not None:
                try:
                    rel = p_full.parent.relative_to(PATTERNS_ROOT)
                    return rel.as_posix()
                except ValueError:
                    pass
    return None


def _tile_sample_2d(arr: np.ndarray, out_h: int, out_w: int, rep_u: float, rep_v: float) -> np.ndarray:
    """Fast bilinear periodic tile sampler for `(H_src, W_src[, C])` into `(out_h, out_w[, C])`."""
    sh, sw = arr.shape[:2]
    u = ((np.arange(out_w, dtype=np.float32) + 0.5) / max(out_w, 1) * max(rep_u, 0.25)) % 1.0
    v = ((np.arange(out_h, dtype=np.float32) + 0.5) / max(out_h, 1) * max(rep_v, 0.25)) % 1.0
    fx = u * sw - 0.5
    fy = v * sh - 0.5
    x0 = np.floor(fx).astype(np.int32) % sw
    y0 = np.floor(fy).astype(np.int32) % sh
    x1 = (x0 + 1) % sw
    y1 = (y0 + 1) % sh
    wx = (fx - np.floor(fx))[None, :]
    wy = (fy - np.floor(fy))[:, None]
    if arr.ndim == 3:
        wx = wx[..., None]
        wy = wy[..., None]
    c00 = arr[np.ix_(y0, x0)]
    c10 = arr[np.ix_(y0, x1)]
    c01 = arr[np.ix_(y1, x0)]
    c11 = arr[np.ix_(y1, x1)]
    return (1.0 - wy) * ((1.0 - wx) * c00 + wx * c10) + wy * ((1.0 - wx) * c01 + wx * c11)


def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
    """Convert `(H, W)` heightfield in `[0, 1]` to unit tangent-space `xyz` normal array."""
    hl = np.roll(hgt, 1, axis=1)
    hr = np.roll(hgt, -1, axis=1)
    hu = np.roll(hgt, 1, axis=0)
    hd = np.roll(hgt, -1, axis=0)
    dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0))
          - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * strength)
    dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1))
          - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * strength)
    n = np.dstack([-dx, -dy, np.ones_like(dx)])
    return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)


def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.65) -> np.ndarray:
    """Reoriented normal blending between two unit `xyz` normal maps."""
    d = n2.copy()
    d[..., 0] *= weight
    d[..., 1] *= weight
    rx = n1[..., 0] + d[..., 0]
    ry = n1[..., 1] + d[..., 1]
    rz = np.maximum(0.2, n1[..., 2] * np.maximum(0.3, d[..., 2]))
    out = np.dstack([rx, ry, rz])
    return out / np.maximum(np.linalg.norm(out, axis=-1, keepdims=True), 1e-6)


def _compute_normal_mip_variance(nrm_xyz: np.ndarray) -> Tuple[List[float], List[float]]:
    """Precompute M2 Toksvig/normal variance across mips `0..7` from `1024x1024` unit normals."""
    cur = nrm_xyz.astype(np.float32)
    variances = [0.0]
    for _ in range(1, 8):
        h, w = cur.shape[:2]
        if h < 2 or w < 2:
            variances.append(variances[-1])
            continue
        cur = 0.25 * (cur[0::2, 0::2] + cur[1::2, 0::2] + cur[0::2, 1::2] + cur[1::2, 1::2])
        lengths = np.linalg.norm(cur, axis=-1)
        mean_r = float(np.clip(lengths.mean(), 0.25, 1.0))
        var_m = (1.0 - mean_r) / max(mean_r, 0.25)
        variances.append(round(min(var_m, 0.35), 5))
    return variances[:4], variances[4:8]


def bake_3d_multipart_ao_atlas(
    parts: Sequence[Any],
    share: Sequence[float],
    P_glb: np.ndarray,
    N_glb: np.ndarray,
    orm_h: int = TEX_ORM,
    orm_w: int = TEX_ORM,
) -> np.ndarray:
    """Bake real 3D multi-part self & overlap Ambient Occlusion (`cKDTree` hemisphere occlusion) into `(orm_h, orm_w)`!"""
    ao_atlas = np.ones((orm_h, orm_w), dtype=np.float32)
    part_slices: List[Tuple[int, int, int, int]] = []
    cur = 0
    for p in parts:
        R_cnt, C_cnt = p.P.shape[:2]
        cols_uv = C_cnt + 1 if getattr(p, "closed", False) else C_cnt
        nv = R_cnt * cols_uv
        part_slices.append((cur, cur + nv, R_cnt, cols_uv))
        cur += nv

    if cur != len(P_glb) or len(P_glb) < 8:
        return ao_atlas

    part_id = np.empty(len(P_glb), dtype=np.int32)
    for k, (s0, s1, _, _) in enumerate(part_slices):
        part_id[s0:s1] = k

    tree = cKDTree(P_glb)
    k_q = min(24, len(P_glb))
    dists, idxs = tree.query(P_glb, k=k_q, distance_upper_bound=0.068)
    if k_q == 1:
        return ao_atlas

    # Exclude self (col 0)
    d_nb = dists[:, 1:]
    i_nb = idxs[:, 1:]
    valid = np.isfinite(d_nb) & (d_nb > 1e-4) & (i_nb < len(P_glb))
    safe_i = np.where(valid, i_nb, 0)

    diff = P_glb[safe_i] - P_glb[:, None, :]
    inv_d = np.where(valid, 1.0 / np.maximum(d_nb, 1e-4), 0.0)
    dir_nb = diff * inv_d[..., None]
    cos_up = np.sum(dir_nb * N_glb[:, None, :], axis=-1)
    n_dot = np.sum(N_glb[safe_i] * N_glb[:, None, :], axis=-1)
    diff_part = part_id[safe_i] != part_id[:, None]

    # Cross-part shadow (collars, belts, sashes, pauldrons, pouches sitting proud over host cloth/plate)
    occ_cross = np.where(
        valid & diff_part & (cos_up > 0.10),
        np.clip(cos_up, 0.0, 1.0) * np.exp(-d_nb / 0.026),
        0.0,
    )
    # Same-part fold / crease / cavity occlusion (pleats, armscye pits, rolled plate rims)
    occ_self = np.where(
        valid & (~diff_part) & (cos_up > 0.22) & (n_dot < 0.72),
        np.clip(cos_up - 0.18, 0.0, 1.0) * np.exp(-d_nb / 0.020) * 0.65,
        0.0,
    )
    occ_tot = np.sort(occ_cross + occ_self, axis=1)[:, -min(8, k_q - 1):]
    v_ao = np.clip(1.0 - 0.62 * occ_tot.mean(axis=1), 0.34, 1.0).astype(np.float32)

    y0 = 0
    for k, (s0, s1, R_cnt, cols_uv) in enumerate(part_slices):
        sh_h = orm_h - y0 if k == len(parts) - 1 else max(2, int(round(share[k] * orm_h)))
        if y0 + sh_h > orm_h:
            sh_h = max(1, orm_h - y0)
        grid_ao = v_ao[s0:s1].reshape(R_cnt, cols_uv)
        # Smooth bilinear upsample from `(R_cnt, cols_uv)` vertex grid to `(sh_h, orm_w)` strip
        u_f = np.linspace(0.0, max(cols_uv - 1, 0), orm_w, dtype=np.float32)
        v_f = np.linspace(0.0, max(R_cnt - 1, 0), sh_h, dtype=np.float32)
        x0 = np.floor(u_f).astype(np.int32)
        y0_g = np.floor(v_f).astype(np.int32)
        x1 = np.minimum(x0 + 1, cols_uv - 1)
        y1_g = np.minimum(y0_g + 1, R_cnt - 1)
        wx = (u_f - x0)[None, :]
        wy = (v_f - y0_g)[:, None]
        strip_ao = (
            (1.0 - wy) * ((1.0 - wx) * grid_ao[np.ix_(y0_g, x0)] + wx * grid_ao[np.ix_(y0_g, x1)])
            + wy * ((1.0 - wx) * grid_ao[np.ix_(y1_g, x0)] + wx * grid_ao[np.ix_(y1_g, x1)])
        )
        ao_atlas[y0:y0 + sh_h] = strip_ao
        y0 = min(orm_h - 1, y0 + sh_h)

    return ao_atlas


def build_part_uv2_bevel_coords(parts: Sequence[Any], total_verts: int) -> np.ndarray:
    """Build `TEXCOORD_1` (`UV2`) signed `[-1..+1]` strip/band/rim bevel coordinates matching `kchar_push_body.gdshaderinc`!"""
    uv2_chunks: List[np.ndarray] = []
    for p in parts:
        R_cnt, C_cnt = p.P.shape[:2]
        is_closed = bool(getattr(p, "closed", False))
        cols_uv = C_cnt + 1 if is_closed else C_cnt
        uv2 = np.zeros((R_cnt, cols_uv, 2), dtype=np.float32)

        # `UV2.y` in `[-1..+1]` bevels every physical top & bottom rim (collars, belts, cuffs, boot welts, lames, hems)
        if R_cnt >= 2:
            v_lin = np.linspace(-1.0, 1.0, R_cnt, dtype=np.float32)
            uv2[:, :, 1] = v_lin[:, None]

        # `UV2.x` in `[-1..+1]` bevels physical open side edges (straps, lapels, pteruges, capes) AND solidified plate edges,
        # while staying `0.0` on smooth closed tubes so back UV seams never show a false crease!
        orig_open_c = getattr(p, "_solidified_open_cols", None)
        if not is_closed and cols_uv >= 2:
            uv2[:, :, 0] = np.linspace(-1.0, 1.0, cols_uv, dtype=np.float32)[None, :]
        elif orig_open_c is not None and orig_open_c >= 2 and C_cnt == 2 * orig_open_c:
            # Solidified 2-sided forged plate: cols `0..orig_open_c-1` = outer face, `orig_open_c..2*orig_open_c-1` = inner face
            x_outer = np.linspace(-1.0, 1.0, orig_open_c, dtype=np.float32)
            x_inner = x_outer[::-1]
            x_ring = np.concatenate([x_outer, x_inner, x_outer[:1]])[:cols_uv]
            uv2[:, :, 0] = x_ring[None, :]

        uv2_chunks.append(uv2.reshape(-1, 2))

    if not uv2_chunks:
        return np.zeros((total_verts, 2), dtype=np.float32)
    out = np.concatenate(uv2_chunks, axis=0)
    if len(out) != total_verts:
        return np.zeros((total_verts, 2), dtype=np.float32)
    return out


def _procedural_relief(
    relief_kind: str, h: int, w: int, circ: float, length: float
) -> Tuple[np.ndarray, np.ndarray, Optional[np.ndarray]]:
    """Generate crisp micro-relief `(height_01, ao_mul, optional_metal_boost)` for Godot-native surface styles."""
    v = (np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1)
    u = (np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1)
    TAU = 2.0 * math.pi

    if relief_kind == "kozane_lacquer":
        n_rows = max(3, int(round(length / 0.042)))
        n_cols = max(12, int(round(circ / 0.024)))
        rv = (v * n_rows) % 1.0
        cu = (u * n_cols + 0.5 * np.floor(v * n_rows)) % 1.0
        lame_step = 0.72 * (1.0 - rv)
        seam_u = np.exp(-((np.minimum(cu, 1.0 - cu) / 0.08) ** 2))
        cord_v = np.exp(-(((rv - 0.22) / 0.09) ** 2)) * (0.5 + 0.5 * np.cos(TAU * cu * 2.0))
        hgt = np.clip(0.38 + 0.42 * lame_step - 0.22 * seam_u + 0.24 * cord_v, 0.0, 1.0)
        ao = np.clip(1.0 - 0.34 * np.exp(-((rv / 0.14) ** 2)) - 0.18 * seam_u, 0.52, 1.0)
        return hgt, ao, None

    if relief_kind == "salamander_scute":
        n_rows = max(4, int(round(length / 0.036)))
        n_cols = max(10, int(round(circ / 0.034)))
        rv = (v * n_rows) % 1.0
        row_i = np.floor(v * n_rows)
        cu = ((u * n_cols + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
        d = np.sqrt((cu * 1.35) ** 2 + ((rv - 0.35) * 1.1) ** 2)
        keel = np.exp(-((cu / 0.11) ** 2)) * (1.0 - np.clip(d * 1.6, 0.0, 1.0))
        rim = np.clip(1.0 - np.abs(d - 0.44) / 0.10, 0.0, 1.0)
        hgt = np.clip(0.62 - 0.40 * np.clip(d * 1.4, 0.0, 1.0) + 0.25 * keel - 0.12 * rim, 0.0, 1.0)
        ao = np.clip(1.0 - 0.36 * np.clip((d - 0.34) / 0.18, 0.0, 1.0), 0.50, 1.0)
        return hgt, ao, None

    if relief_kind == "quilted_kazaghand":
        nu = max(8, int(round(circ / 0.048)))
        nv = max(3, int(round(length / 0.048)))
        d1 = np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0
        stitch = np.minimum(d1, d2)
        puff = np.clip(stitch ** 0.55, 0.0, 1.0)
        cx = ((u * nu + v * nv) % 1.0) - 0.5
        cy = ((u * nu - v * nv) % 1.0) - 0.5
        stud = np.clip(1.0 - np.hypot(cx, cy) / 0.11, 0.0, 1.0)
        hgt = np.clip(0.24 + 0.58 * puff + 0.28 * stud, 0.0, 1.0)
        ao = np.clip(0.66 + 0.34 * puff, 0.55, 1.0)
        met_boost = (stud > 0.35).astype(np.float32) * 0.86
        return hgt, ao, met_boost

    if relief_kind == "pleated_hakama":
        n_pl = max(10, int(round(circ / 0.042)))
        pu = (u * n_pl) % 1.0
        saw = 1.0 - np.abs(pu * 2.0 - 1.0)
        hgt = np.clip(0.25 + 0.62 * saw, 0.0, 1.0)
        ao = np.clip(0.68 + 0.32 * saw, 0.58, 1.0)
        return hgt, ao, None

    if relief_kind == "cuneiform_scale":
        n_rows = max(4, int(round(length / 0.032)))
        n_cols = max(12, int(round(circ / 0.028)))
        rv = (v * n_rows) % 1.0
        row_i = np.floor(v * n_rows)
        cu = ((u * n_cols + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
        arch = np.maximum(np.abs(cu) * 1.6, np.abs(rv - 0.42) * 1.4)
        step = np.where(arch < 0.42, 0.72, 0.32)
        rib = np.exp(-((cu / 0.09) ** 2)) * (arch < 0.38)
        hgt = np.clip(step + 0.20 * rib - 0.15 * rv, 0.0, 1.0)
        ao = np.clip(1.0 - 0.35 * (arch >= 0.42), 0.54, 1.0)
        return hgt, ao, None

    if relief_kind == "watered_fluted":
        n_fl = max(12, int(round(circ / 0.022)))
        fu = (u * n_fl) % 1.0
        flute = np.abs(np.sin(math.pi * fu)) ** 0.75
        damascus = 0.06 * np.sin(TAU * (u * 22.0 + 0.35 * np.sin(TAU * v * 9.0)) + TAU * v * 14.0)
        hgt = np.clip(0.28 + 0.58 * flute + damascus, 0.0, 1.0)
        ao = np.clip(0.72 + 0.28 * flute, 0.62, 1.0)
        return hgt, ao, None

    # Smooth macro drape + border welt relief (fine arm's-length thread weave comes from M9 `k_detail_arr`!)
    drape = 0.025 * np.sin(TAU * u * 12.0) + 0.020 * np.sin(TAU * v * 8.0)
    edge_welt = np.exp(-((np.minimum(v, 1.0 - v) / 0.035) ** 2)) * 0.18
    hgt = np.clip(0.50 + drape + edge_welt, 0.0, 1.0)
    ao = np.clip(0.96 - 0.14 * np.exp(-((np.minimum(v, 1.0 - v) / 0.022) ** 2)), 0.72, 1.0)
    return hgt, ao, None


def synthesize_godot_native_pbr_atlas(
    parts: Sequence[Any],
    lens: Sequence[Tuple[float, float]],
    share: Sequence[float],
    base_albedo_lin: np.ndarray,
    ao_3d_512: Optional[np.ndarray] = None,
    culture: str = "",
) -> Tuple[np.ndarray, Optional[np.ndarray], np.ndarray, np.ndarray, Optional[np.ndarray], Optional[Tuple[float, float, float]], Dict[str, Any]]:
    """Build v2 `1024x1024` Albedo + `512x512` ORM + `1024x1024` Normal + optional Alpha/Emissive + Shader Lobe Metadata."""
    H = W = TEX_NATIVE
    alb = base_albedo_lin.astype(np.float32).copy()
    alpha_full: Optional[np.ndarray] = None
    ao_full = np.ones((H, W), dtype=np.float32)
    rgh_full = np.full((H, W), 0.80, dtype=np.float32)
    met_full = np.zeros((H, W), dtype=np.float32)
    nrm_xyz_full = np.dstack([
        np.zeros((H, W), dtype=np.float32),
        np.zeros((H, W), dtype=np.float32),
        np.ones((H, W), dtype=np.float32),
    ])
    emissive_full: Optional[np.ndarray] = None
    max_emissive = np.zeros(3, dtype=np.float32)

    # Enforce strict lore material taboos (`kimr` = 0.00 metal)
    forbid_metal = (culture.lower() == "kimr")

    # Weighted shader lobe accumulators across `Part` shares
    cc_k_max, cc_r_best = 0.0, 0.10
    aniso_max = 0.0
    backlight_acc = np.zeros(3, dtype=np.float32)
    bevel_acc = 0.0
    detail_votes: Dict[int, float] = {}
    alpha_cut_out = 0.0

    y0 = 0
    for k, (p, (circ, length)) in enumerate(zip(parts, lens)):
        sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
        if y0 + sh_h > H:
            sh_h = max(1, H - y0)
        w_share = float(share[k])
        p_spec = getattr(p, "paint", None) or {}
        pbr_cfg: Dict[str, Any] = getattr(p, "pbr", None) or {}
        fab = str(p_spec.get("fabric") or "cloth.wool").lower()
        f_spec = resolve_fabric_spec(fab)

        is_lacquer = bool(pbr_cfg.get("lacquer", False)) or ("cc" in f_spec and f_spec["cc"][0] >= 0.70)
        def_met = 0.0 if forbid_metal else float(f_spec.get("metal", 0.0))
        def_rgh = 0.18 if is_lacquer else float(f_spec.get("rough", 0.82))
        base_met = 0.0 if forbid_metal else float(pbr_cfg.get("metallic", def_met))
        base_rgh = float(pbr_cfg.get("roughness", def_rgh))

        # Accumulate Forward+ material lobes
        if is_lacquer:
            cc_pair = pbr_cfg.get("clearcoat", f_spec.get("cc", (0.85, 0.09)))
            if float(cc_pair[0]) > cc_k_max:
                cc_k_max, cc_r_best = float(cc_pair[0]), float(cc_pair[1])
        elif "cc" in f_spec:
            cc_pair = f_spec["cc"]
            if float(cc_pair[0]) > cc_k_max:
                cc_k_max, cc_r_best = float(cc_pair[0]), float(cc_pair[1])

        an_val = float(pbr_cfg.get("anisotropy", f_spec.get("aniso", 0.0)))
        aniso_max = max(aniso_max, an_val)

        if "backlight" in pbr_cfg or "backlight" in f_spec:
            bl = np.asarray(pbr_cfg.get("backlight", f_spec.get("backlight", (0.0, 0.0, 0.0))), dtype=np.float32)
            backlight_acc = np.maximum(backlight_acc, bl)

        bev_part = float(pbr_cfg.get("edge_bevel", f_spec.get("bevel", 0.006)))
        bevel_acc += w_share * bev_part
        det_id = int(pbr_cfg.get("detail_layer", f_spec.get("detail", 4)))
        detail_votes[det_id] = detail_votes.get(det_id, 0.0) + w_share

        relief_kind = str(pbr_cfg.get("relief", f_spec.get("relief", "")))
        hgt_s, ao_s, met_boost = _procedural_relief(relief_kind, sh_h, W, max(circ, 0.04), max(length, 0.04))
        nrm_s = _sobel_height_to_normal(hgt_s, float(pbr_cfg.get("relief_strength", 3.0)))
        rgh_s = np.full((sh_h, W), base_rgh, dtype=np.float32)
        met_s = np.full((sh_h, W), base_met, dtype=np.float32)
        if met_boost is not None and not forbid_metal:
            # Only apply brass stud boost when no explicit cultural pattern overrides quilted cloth
            if relief_kind == "quilted_kazaghand" and pbr_cfg.get("studs", False):
                met_s = np.maximum(met_s, met_boost)
                rgh_s = np.where(met_boost > 0.3, 0.28, rgh_s)

        # 2. Blend library surface chromaticity (`keep = 0.72 >= 0.65`) + normal + roughness + AO
        lib_pbr = load_library_pbr(fab)
        if lib_pbr is not None:
            tile_m = max(float(gpaint.FABRIC.get(gpaint.FABRIC_ALIASES.get(fab, fab), 0.18)), 0.05)
            rep_u = max(1.0, round(max(circ, 0.05) / tile_m))
            rep_v = max(1.0, max(length, 0.05) / tile_m)
            has_mm_met = lib_pbr.get("metallic") is not None
            if lib_pbr.get("chroma_mul") is not None:
                cmul = _tile_sample_2d(lib_pbr["chroma_mul"], sh_h, W, rep_u, rep_v)
                alb[y0:y0 + sh_h] = np.clip(alb[y0:y0 + sh_h] * cmul, 0.0, 1.0)
            if lib_pbr.get("normal_xyz") is not None:
                lnrm = _tile_sample_2d(lib_pbr["normal_xyz"], sh_h, W, rep_u, rep_v)
                nrm_s = _blend_rnm(nrm_s, lnrm, 0.88 if has_mm_met else 0.58)
            if lib_pbr.get("roughness") is not None:
                lrgh = _tile_sample_2d(lib_pbr["roughness"], sh_h, W, rep_u, rep_v)
                rgh_s = np.clip(lrgh, 0.08, 0.96) if has_mm_met else np.clip(base_rgh + 0.36 * (lrgh - float(lrgh.mean())), 0.10, 0.96)
            if has_mm_met and not forbid_metal:
                lmet = _tile_sample_2d(lib_pbr["metallic"], sh_h, W, rep_u, rep_v)
                met_s = np.clip(lmet, 0.0, 1.0)
            if lib_pbr.get("ao") is not None:
                lao = _tile_sample_2d(lib_pbr["ao"], sh_h, W, rep_u, rep_v)
                ao_s = np.clip(ao_s * (0.52 + 0.48 * lao if has_mm_met else 0.76 + 0.24 * lao), 0.32, 1.0)

        # 3. Blend explicit `pbr['pattern']` OR auto-inferred cultural motif pattern PBR (`normal.jpg` + `roughness.png`)!
        pat_rel = pbr_cfg.get("pattern")
        auto_motif_pat = False
        if not pat_rel:
            pat_rel = _infer_motif_pattern_relpath(p_spec)
            auto_motif_pat = pat_rel is not None
        if pat_rel:
            pat = load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                rep_u = float(pbr_cfg.get("pat_rep_u", max(1.0, round(max(circ, 0.12) / 0.22))))
                rep_v = float(pbr_cfg.get("pat_rep_v", max(0.5, max(length, 0.08) / 0.22)))
                pnrm = _tile_sample_2d(pat["normal_xyz"], sh_h, W, rep_u, rep_v)
                prgh = _tile_sample_2d(pat["roughness"], sh_h, W, rep_u, rep_v)
                if not auto_motif_pat:
                    # Explicit Godot-native pattern: also blend 1K pattern albedo with `keep >= 0.68`
                    palb = _tile_sample_2d(pat["albedo_lin"], sh_h, W, rep_u, rep_v)
                    albedo_mix = float(pbr_cfg.get("pat_albedo_mix", 0.65))
                    tint_col = pbr_cfg.get("pat_tint")
                    if tint_col is not None:
                        tc = np.asarray(srgb_hex_to_lin(tint_col) if isinstance(tint_col, str) else tint_col, dtype=np.float32)
                        lum_p = palb.mean(axis=-1, keepdims=True)
                        rel_l = np.clip(lum_p / max(float(lum_p.mean()), 0.06), 0.35, 1.75)
                        palb_tinted = 0.68 * palb + 0.32 * (tc[None, None, :] * rel_l)
                    else:
                        palb_tinted = palb
                    alb[y0:y0 + sh_h] = np.clip(
                        alb[y0:y0 + sh_h] * (1.0 - albedo_mix) + palb_tinted * albedo_mix,
                        0.0, 1.0,
                    )
                nrm_s = _blend_rnm(nrm_s, pnrm, float(pbr_cfg.get("pat_normal_mix", 0.72 if auto_motif_pat else 0.82)))
                rgh_s = np.clip(0.58 * rgh_s + 0.42 * prgh, 0.10, 0.95)

                # Optional cutout alpha on open non-skin-hiding trim/apron overlays
                is_open_overlay = (not bool(getattr(p, "closed", True))) and (
                    bool(pbr_cfg.get("allow_cutout", False))
                    or str(getattr(p, "role", "") or "") in ("accessory", "trinket", "drape")
                    or "apron" in str(getattr(p, "name", "") or "").lower()
                    or "veil" in str(getattr(p, "name", "") or "").lower()
                    or "fringe" in str(getattr(p, "name", "") or "").lower()
                )
                if pat.get("alpha") is not None and is_open_overlay:
                    if alpha_full is None:
                        alpha_full = np.ones((H, W), dtype=np.float32)
                    alpha_full[y0:y0 + sh_h] = _tile_sample_2d(pat["alpha"], sh_h, W, rep_u, rep_v)
                    alpha_cut_out = max(alpha_cut_out, float(pbr_cfg.get("alpha_cut", 0.42)))

        if float(pbr_cfg.get("alpha_cut", 0.0)) > 0.001:
            alpha_cut_out = max(alpha_cut_out, float(pbr_cfg["alpha_cut"]))

        # 4. Per-band metallic/lacquer/embossed PBR overrides on single-wall garments
        len_m = max(length, 1e-4)
        for mb in pbr_cfg.get("pbr_bands", []):
            f0_b, f1_b, b_met, b_rgh = float(mb[0]), float(mb[1]), float(mb[2]), float(mb[3])
            if forbid_metal:
                b_met = 0.0
            r0_b = int(np.clip(round(f0_b / len_m * sh_h), 0, sh_h))
            r1_b = int(np.clip(round(f1_b / len_m * sh_h), 0, sh_h))
            if r1_b > r0_b:
                met_s[r0_b:r1_b, :] = b_met
                rgh_s[r0_b:r1_b, :] = b_rgh
                bh_sub = np.zeros((sh_h, W), dtype=np.float32)
                bh_sub[r0_b:r1_b, :] = 0.35
                nrm_s = _blend_rnm(nrm_s, _sobel_height_to_normal(bh_sub, 2.6), 0.65)
                if r0_b > 1:
                    ao_s[max(0, r0_b - 2):r0_b, :] *= 0.78
                if r1_b < sh_h - 1:
                    ao_s[r1_b:min(sh_h, r1_b + 2), :] *= 0.78

        # Automatically detect bright metallic gold/silver/brass painted `bands` & raised stitch borders
        if not forbid_metal and not pbr_cfg.get("disable_auto_band_metal", False):
            for b_tup in p_spec.get("bands", []):
                if len(b_tup) >= 5:
                    where_b, f0_raw, f1_raw, _, fg_c = b_tup[:5]
                    f0_b, f1_b = float(f0_raw), float(f1_raw)
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    is_goldish = (fg_arr[0] > 0.32 and fg_arr[1] > 0.18 and fg_arr[0] > fg_arr[2] * 1.6)
                    is_silverish = (fg_arr.min() > 0.42 and (fg_arr.max() - fg_arr.min()) < 0.12 and base_met < 0.2 and pbr_cfg.get("silver_trim", False))
                    if where_b == "bottom":
                        r0_b = int(np.clip(round((1.0 - f1_b / len_m) * sh_h), 0, sh_h))
                        r1_b = int(np.clip(round((1.0 - f0_b / len_m) * sh_h), 0, sh_h))
                    else:
                        r0_b = int(np.clip(round(f0_b / len_m * sh_h), 0, sh_h))
                        r1_b = int(np.clip(round(f1_b / len_m * sh_h), 0, sh_h))
                    if r1_b < r0_b:
                        r0_b, r1_b = r1_b, r0_b
                    if r1_b - r0_b >= 2:
                        # Subtle embossed seam relief along every painted trim band!
                        bh_band = np.zeros((sh_h, W), dtype=np.float32)
                        bh_band[r0_b:r1_b, :] = 0.22
                        nrm_s = _blend_rnm(nrm_s, _sobel_height_to_normal(bh_band, 2.0), 0.45)
                        if is_goldish or is_silverish:
                            strip_sub = alb[y0 + r0_b:y0 + r1_b]
                            dist_fg = np.linalg.norm(strip_sub - fg_arr[None, None, :], axis=-1)
                            fg_mask = np.clip(1.0 - dist_fg / 0.28, 0.0, 1.0)
                            met_s[r0_b:r1_b] = np.maximum(met_s[r0_b:r1_b], fg_mask * 0.88)
                            rgh_s[r0_b:r1_b] = np.where(fg_mask > 0.35, 0.26, rgh_s[r0_b:r1_b])

        # 5. Optional Emissive channel
        em_col = pbr_cfg.get("emissive")
        if em_col is not None:
            if emissive_full is None:
                emissive_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(srgb_hex_to_lin(em_col) if isinstance(em_col, str) else em_col, dtype=np.float32)
            strength_e = float(pbr_cfg.get("emissive_energy", 1.8))
            em_val = ec * strength_e
            max_emissive = np.maximum(max_emissive, em_val)
            emissive_full[y0:y0 + sh_h] = em_val[None, None, :] * (0.75 + 0.25 * hgt_s[..., None])

        ao_full[y0:y0 + sh_h] = ao_s
        rgh_full[y0:y0 + sh_h] = rgh_s
        met_full[y0:y0 + sh_h] = met_s
        nrm_xyz_full[y0:y0 + sh_h] = nrm_s
        y0 = min(H - 1, y0 + sh_h)

    # Downsample 1024 -> 512 for lean Packed ORM (`512x512`) and multiply by baked 3D multi-part AO!
    ao_512 = 0.25 * (ao_full[0::2, 0::2] + ao_full[1::2, 0::2] + ao_full[0::2, 1::2] + ao_full[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_full[0::2, 0::2] + rgh_full[1::2, 0::2] + rgh_full[0::2, 1::2] + rgh_full[1::2, 1::2])
    met_512 = 0.25 * (met_full[0::2, 0::2] + met_full[1::2, 0::2] + met_full[0::2, 1::2] + met_full[1::2, 1::2])
    if ao_3d_512 is not None and ao_3d_512.shape == ao_512.shape:
        ao_512 = np.clip(ao_512 * ao_3d_512, 0.25, 1.0)

    orm_rgb = np.dstack([
        np.clip(ao_512, 0.0, 1.0),
        np.clip(rgh_512, 0.06, 1.0),
        np.clip(met_512, 0.0, 1.0),
    ])
    nrm_rgb01 = np.clip(nrm_xyz_full * 0.5 + 0.5, 0.0, 1.0)

    em_tex01: Optional[np.ndarray] = None
    em_factor: Optional[Tuple[float, float, float]] = None
    if emissive_full is not None and float(max_emissive.max()) > 1e-4:
        scale_e = float(max_emissive.max())
        em_tex01 = np.clip(emissive_full / scale_e, 0.0, 1.0)
        em_factor = (round(scale_e, 4), round(scale_e, 4), round(scale_e, 4))

    mip_lo, mip_hi = _compute_normal_mip_variance(nrm_xyz_full)
    best_det = max(detail_votes.items(), key=lambda kv: kv[1])[0] if detail_votes else 4
    meta: Dict[str, Any] = {
        "crease_uv2": True,
        "edge_bevel": round(float(np.clip(bevel_acc, 0.004, 0.009)), 4),
        "mesh_tangents": True,
        "mip_var_lo": mip_lo,
        "mip_var_hi": mip_hi,
        "detail_layer": best_det,
        "detail_scale": [10.0, 10.0],
    }
    if cc_k_max > 0.02:
        meta["clearcoat"] = [round(cc_k_max, 3), round(cc_r_best, 3)]
    if aniso_max > 0.02:
        meta["anisotropy"] = [round(aniso_max, 3), 1.0, 0.0]
    if float(backlight_acc.max()) > 0.01:
        meta["backlight"] = [round(float(x), 3) for x in backlight_acc]
    if alpha_cut_out > 0.001 and alpha_full is not None:
        meta["alpha_cut"] = round(alpha_cut_out, 3)

    return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> np.ndarray:
    """Compute exact Lengyel `VEC4` (`tx, ty, tz, sign`) vertex tangents for glTF 2.0 / Godot 4.7.2."""
    n_v = len(P)
    tan1 = np.zeros((n_v, 3), dtype=np.float64)
    tan2 = np.zeros((n_v, 3), dtype=np.float64)

    i0, i1, i2 = T[:, 0], T[:, 1], T[:, 2]
    v0, v1, v2 = P[i0].astype(np.float64), P[i1].astype(np.float64), P[i2].astype(np.float64)
    w0, w1, w2 = UV[i0].astype(np.float64), UV[i1].astype(np.float64), UV[i2].astype(np.float64)

    e1 = v1 - v0
    e2 = v2 - v0
    du1 = w1[:, 0] - w0[:, 0]
    dv1 = w1[:, 1] - w0[:, 1]
    du2 = w2[:, 0] - w0[:, 0]
    dv2 = w2[:, 1] - w0[:, 1]

    det = du1 * dv2 - du2 * dv1
    valid = np.abs(det) > 1e-10
    r = np.where(valid, 1.0 / np.where(valid, det, 1.0), 0.0)[:, None]
    sdir = (dv2[:, None] * e1 - dv1[:, None] * e2) * r
    tdir = (du1[:, None] * e2 - du2[:, None] * e1) * r

    for idx_arr in (i0, i1, i2):
        np.add.at(tan1, idx_arr, sdir)
        np.add.at(tan2, idx_arr, tdir)

    n_f64 = N.astype(np.float64)
    t_ortho = tan1 - n_f64 * np.sum(n_f64 * tan1, axis=1, keepdims=True)
    t_len = np.linalg.norm(t_ortho, axis=1, keepdims=True)
    fallback = np.where(np.abs(n_f64[:, 1:2]) < 0.9, np.array([[0.0, 1.0, 0.0]]), np.array([[1.0, 0.0, 0.0]]))
    fb_tan = np.cross(fallback, n_f64)
    fb_tan /= np.maximum(np.linalg.norm(fb_tan, axis=1, keepdims=True), 1e-8)
    t_unit = np.where(t_len > 1e-7, t_ortho / np.maximum(t_len, 1e-8), fb_tan)
    handed = np.where(np.sum(np.cross(n_f64, t_unit) * tan2, axis=1) < 0.0, -1.0, 1.0)
    return np.hstack([t_unit, handed[:, None]]).astype(np.float32)


def _upgrade_glb_with_godot_pbr(
    glb_path: Path,
    gid: str,
    alb_lin: np.ndarray,
    alpha_01: Optional[np.ndarray],
    alpha_cut: float,
    orm_rgb: np.ndarray,
    nrm_rgb01: np.ndarray,
    em_tex01: Optional[np.ndarray],
    em_factor: Optional[Tuple[float, float, float]],
    uv2_bevel: Optional[np.ndarray] = None,
    override_PN: Optional[Tuple[np.ndarray, np.ndarray]] = None,
    promote_joints_u16: bool = False,
) -> None:
    """Upgrade an assembled `.glb` in-place with v2 lean JPEG-Q95 1K Albedo/Normal + 512 ORM + `TANGENT` + `TEXCOORD_1`."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]

    P = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
    N = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
    UV = glbio.accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
    T = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3).astype(np.int32)

    blobs: Dict[int, bytes] = {}
    if override_PN is not None:
        P_ov, N_ov = override_PN
        if len(P_ov) == len(P) and len(N_ov) == len(N):
            P = P_ov.astype(np.float32)
            N = N_ov.astype(np.float32)
            pos_acc = j["accessors"][at["POSITION"]]
            nrm_acc = j["accessors"][at["NORMAL"]]
            pos_acc["min"] = [float(x) for x in P.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P.max(axis=0)]
            blobs[pos_acc["bufferView"]] = np.ascontiguousarray(P).tobytes()
            blobs[nrm_acc["bufferView"]] = np.ascontiguousarray(N).tobytes()

    tangents = compute_lengyel_tangents(P, N, UV, T)

    if promote_joints_u16:
        j_acc = j["accessors"][at["JOINTS_0"]]
        if j_acc["componentType"] == 5121:
            JJ_u16 = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.uint16)
            j_acc["componentType"] = 5123
            j["bufferViews"][j_acc["bufferView"]].pop("byteStride", None)
            blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ_u16).tobytes()

    # Add TANGENT attribute
    tan_bv = len(j["bufferViews"])
    j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": 0, "target": 34962})
    blobs[tan_bv] = np.ascontiguousarray(tangents).tobytes()
    tan_acc = len(j["accessors"])
    j["accessors"].append({
        "bufferView": tan_bv,
        "componentType": 5126,
        "count": len(tangents),
        "type": "VEC4",
    })
    at["TANGENT"] = tan_acc

    # Add TEXCOORD_1 (`UV2`) signed `[-1..+1]` procedural bevel attribute
    if uv2_bevel is not None and len(uv2_bevel) == len(P):
        uv2_f32 = np.ascontiguousarray(uv2_bevel.astype(np.float32))
        uv2_bv = len(j["bufferViews"])
        j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": 0, "target": 34962})
        blobs[uv2_bv] = uv2_f32.tobytes()
        uv2_acc = len(j["accessors"])
        j["accessors"].append({
            "bufferView": uv2_bv,
            "componentType": 5126,
            "count": len(uv2_f32),
            "type": "VEC2",
        })
        at["TEXCOORD_1"] = uv2_acc

    # Lean v2 texture encoding:
    #   [0] Albedo 1024x1024 JPEG Q95 (or RGBA PNG ONLY when alpha_cut > 0.001)
    #   [1] ORM    512x512   JPEG Q95 4:4:4 (`subsampling=0` so R=AO, G=Rough, B=Metal stay crisp at ~48 KB!)
    #   [2] Normal 1024x1024 JPEG Q95
    srgb = np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    use_cutout = alpha_cut > 0.001 and alpha_01 is not None
    if use_cutout:
        rgba_u8 = np.dstack([
            np.rint(srgb * 255.0).astype(np.uint8),
            np.rint(np.clip(alpha_01, 0.0, 1.0) * 255.0).astype(np.uint8),
        ])
        Image.fromarray(rgba_u8, "RGBA").save(alb_buf, "PNG", optimize=True)
        alb_mime = "image/png"
    else:
        im_alb = Image.fromarray(np.rint(srgb * 255.0).astype(np.uint8), "RGB").filter(ImageFilter.GaussianBlur(radius=0.58))
        im_alb.save(alb_buf, "JPEG", quality=88, optimize=True)
        alb_mime = "image/jpeg"

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_rgb, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        orm_buf, "JPEG", quality=88, subsampling=0, optimize=True
    )

    nrm_buf = io.BytesIO()
    im_nrm = Image.fromarray(np.rint(np.clip(nrm_rgb01, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").filter(ImageFilter.GaussianBlur(radius=0.55))
    im_nrm.save(nrm_buf, "JPEG", quality=86, optimize=True)

    if not j.get("samplers"):
        j["samplers"] = [{}]

    im0_bv = j["images"][0]["bufferView"]
    blobs[im0_bv] = alb_buf.getvalue()
    j["images"] = [{"bufferView": im0_bv, "mimeType": alb_mime, "name": f"{gid}_albedo"}]
    j["textures"] = [{"sampler": 0, "source": 0}]

    def _add_tex(raw_bytes: bytes, mime: str, tag: str) -> int:
        bv_i = len(j["bufferViews"])
        j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": 0})
        blobs[bv_i] = raw_bytes
        im_i = len(j["images"])
        j["images"].append({"bufferView": bv_i, "mimeType": mime, "name": f"{gid}_{tag}"})
        tx_i = len(j["textures"])
        j["textures"].append({"sampler": 0, "source": im_i})
        return tx_i

    orm_tx = _add_tex(orm_buf.getvalue(), "image/jpeg", "orm")
    nrm_tx = _add_tex(nrm_buf.getvalue(), "image/jpeg", "normal")

    mat = j["materials"][0]
    mat["name"] = gid
    mat["doubleSided"] = True
    mat.pop("extensions", None)
    if use_cutout:
        mat["alphaMode"] = "MASK"
        mat["alphaCutoff"] = round(alpha_cut, 3)
    else:
        mat.pop("alphaMode", None)
        mat.pop("alphaCutoff", None)

    pbr = {
        "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
        "baseColorTexture": {"index": 0},
        "metallicFactor": 1.0,
        "roughnessFactor": 1.0,
        "metallicRoughnessTexture": {"index": orm_tx},
    }
    mat["pbrMetallicRoughness"] = pbr
    mat["occlusionTexture"] = {"index": orm_tx, "strength": 0.90}
    mat["normalTexture"] = {"index": nrm_tx, "scale": 0.92}

    if em_tex01 is not None and em_factor is not None:
        em_srgb = np.power(np.clip(em_tex01, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=94)
        em_tx = _add_tex(em_buf.getvalue(), "image/jpeg", "emissive")
        mat["emissiveTexture"] = {"index": em_tx}
        mat["emissiveFactor"] = list(em_factor)
    else:
        mat.pop("emissiveTexture", None)
        mat.pop("emissiveFactor", None)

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
    with open(glb_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)


def _drop_degenerate_tris_and_orphan_verts(glb_path: Path) -> int:
    """Drop zero-area triangles and then every vertex no triangle uses, BEFORE the piece's `.gshapes.bin` is written.

    Godot's glTF reader drops unreferenced vertices, and KCharFigure._build gives a surface its blend shapes only when its
    vertex count matches the shapes file's `n`: one orphan (a hood's peak apex, used only by the degenerate triangles that
    compact_and_slim_v2_glb removes after the shapes were written) left the whole piece without its body shapes, so it
    kept the neutral height, build and age (found 2026-12-14 by the outlaw-bands RGB layer audit at the height slider's
    ends). Returns how many vertices were dropped."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    if "indices" not in prim or prim.get("targets"):
        return 0
    at = prim["attributes"]
    n_verts = int(j["accessors"][at["POSITION"]]["count"])
    i_acc = j["accessors"][prim["indices"]]
    T_i = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3).astype(np.int64)
    P_i = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
    area = 0.5 * np.linalg.norm(np.cross(P_i[T_i[:, 1]] - P_i[T_i[:, 0]], P_i[T_i[:, 2]] - P_i[T_i[:, 0]]), axis=1)
    keep_t = (area >= DEGENERATE_M2) & (T_i[:, 0] != T_i[:, 1]) & (T_i[:, 1] != T_i[:, 2]) & (T_i[:, 0] != T_i[:, 2])
    if not keep_t.any():
        return 0
    T_k = T_i[keep_t]
    used = np.zeros(n_verts, dtype=bool)
    used[T_k.reshape(-1)] = True
    if keep_t.all() and used.all():
        return 0
    remap = np.full(n_verts, -1, dtype=np.int64)
    remap[used] = np.arange(int(used.sum()))
    new_blobs: List[bytes] = []

    def _new_view(data: bytes) -> int:
        j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": len(data)})
        new_blobs.append(data)
        return len(j["bufferViews"]) - 1

    for name, ai in list(at.items()):
        a = j["accessors"][ai]
        if int(a["count"]) != n_verts:
            continue
        v = j["bufferViews"][a["bufferView"]]
        dt, nc = glbio.CT[a["componentType"]], glbio.NC[a["type"]]
        isz = np.dtype(dt).itemsize * nc
        off = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = v.get("byteStride", 0) or isz
        raw = np.frombuffer(b, np.uint8, stride * (n_verts - 1) + isz, off)
        rows = np.lib.stride_tricks.as_strided(raw, shape=(n_verts, isz), strides=(stride, 1))
        data = np.ascontiguousarray(rows[used]).tobytes()
        na = dict(a)
        na["count"] = int(used.sum())
        na.pop("byteOffset", None)
        na["bufferView"] = _new_view(data)
        if "min" in na or name == "POSITION":
            vals = np.frombuffer(data, dt).reshape(-1, nc)
            na["min"] = [float(x) for x in vals.min(axis=0)]
            na["max"] = [float(x) for x in vals.max(axis=0)]
        j["accessors"].append(na)
        at[name] = len(j["accessors"]) - 1
    dt_i = np.uint16 if int(used.sum()) < 65536 else np.uint32
    ni = dict(i_acc)
    ni["count"] = int(T_k.size)
    ni["componentType"] = 5123 if dt_i == np.uint16 else 5125
    ni.pop("byteOffset", None)
    ni.pop("min", None)
    ni.pop("max", None)
    ni["bufferView"] = _new_view(np.ascontiguousarray(remap[T_k].reshape(-1).astype(dt_i)).tobytes())
    j["accessors"].append(ni)
    prim["indices"] = len(j["accessors"]) - 1

    # serialise: the old views stay (compact_and_slim_v2_glb collects orphaned accessors and views afterwards)
    buf_parts, off = [], 0
    n_old = len(j["bufferViews"]) - len(new_blobs)
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        if k_bv < n_old:
            o = v_bv.get("byteOffset", 0)
            data = bytes(b[o:o + v_bv["byteLength"]])
        else:
            data = new_blobs[k_bv - n_old]
            v_bv.pop("byteStride", None)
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
    with open(glb_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)
    return int(n_verts - used.sum())


def _replace_file(path: Path, data: bytes) -> None:
    """Write `data` under a temporary name and move it into `path`'s place. A piece can be a hard link shared by several
    worktrees (`godot/tools/link_pieces.py`): a write in place would change theirs too. What rewrites `path` later in the
    same compile then writes to this worktree's own file."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_bytes(data)
    os.replace(tmp, path)


def _write_direct_gshapes(
    glb_path: Path,
    gsh_out: Path,
    gid: str,
    precomputed_D: Optional[np.ndarray] = None,
    slot: str = "torso",
) -> int:
    """Emit Godot `GSH1` `.gshapes.bin` using `.mhclo` 3-vertex barycentric + normal-tilt & `*rigid` triad morph deltas."""
    _drop_degenerate_tris_and_orphan_verts(glb_path)
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    VI_arr = np.rint(glbio.accessor(j, b, prim["attributes"]["_VIDX"]).reshape(-1)).astype(np.int32)
    P_arr = glbio.accessor(j, b, prim["attributes"]["POSITION"]).astype(np.float64)

    max_vi = int(VI_arr.max()) if len(VI_arr) else 0
    if precomputed_D is not None and precomputed_D.shape[1] > max_vi:
        D_garment = precomputed_D
    else:
        D_garment = gcore.compute_mhclo_morph_deltas(P_arr=P_arr, VI_arr=VI_arr, slot=slot)
    gsh_bytes = make_mpfb.godot_shapes(str(glb_path), lambda _n: gid, {"d_" + gid: D_garment})
    _replace_file(gsh_out, gsh_bytes)
    return len(gsh_bytes)


def _make_lower_arm_parts(upper_arm_parts: Sequence[Any]) -> List[Any]:
    """Transform upper-arm sleeve/cuff `Part`s onto the lower-arm pair (`Left2Arm`/`Right2Arm`) for `arms=4` tops!"""
    body_obj = mods.Body(str(gcore.BASE_GLB))
    out_parts = []
    for p in upper_arm_parts:
        P_gl = arms2.to_gl(p.P.reshape(-1, 3)).reshape(p.P.shape)
        sx = 1.0 if float(P_gl[..., 0].mean()) >= 0.0 else -1.0
        side = "Left" if sx > 0 else "Right"
        drop = arms2.drop_of(body_obj.bind, body_obj.jidx)
        off = np.array([-sx * arms2.INSET, -drop, arms2.fwd(drop)], dtype=np.float64)
        pv, R_mat = mods.hang(side, sx, body_obj.bind, body_obj.jidx)
        v_flat = P_gl.reshape(-1, 3) + off[None, :]
        v_rot = (v_flat - pv[None, :]) @ R_mat.T + pv[None, :]
        P_char = arms2.from_gl(v_rot).reshape(p.P.shape)
        p_low = copy.deepcopy(p)
        p_low.name = p.name + "_low2"
        p_low.P = P_char
        out_parts.append(p_low)
    return out_parts


def _auto_solidify_legacy_open_armor(parts: Sequence[Any], slot: str, culture: str) -> Tuple[List[Any], int]:
    """Automatically solidify legacy 1-sided open `armor.*` / `metal.*` plate sheets (`thick=0.0038, rim_lip=0.0016`)
    while preserving dorsal lashing patches (`slot='back'`), straps/bands, and cloth drapes!"""
    if culture.lower() == "extraplanar":
        return list(parts), 0
    out: List[Any] = []
    n_solidified = 0
    for p in parts:
        if (
            p is not None
            and getattr(p, "P", None) is not None
            and p.P.ndim == 3
            and not bool(getattr(p, "closed", True))
            and getattr(p, "cloth", None) is None
            and slot != "back"
        ):
            R_cnt, C_cnt = p.P.shape[:2]
            pnt = getattr(p, "paint", None) or {}
            fab = str(pnt.get("fabric") or "").lower()
            nm = str(getattr(p, "name", "") or "").lower()
            rl = str(getattr(p, "role", "") or "").lower()
            is_rigid_plate_fab = (
                fab.startswith(("armor.", "metal.", "leather.chitin", "chitin."))
                and not any(t in fab for t in ("mail", "linothorax", "quilted", "braid"))
            )
            is_cloth_or_strap = any(
                w in nm or w in rl for w in ("strap", "band", "sash", "cape", "cloak", "skirt", "tabard", "veil", "fringe", "plume")
            )
            if is_rigid_plate_fab and not is_cloth_or_strap and 3 <= R_cnt <= 36 and 3 <= C_cnt <= 40:
                p_sol = gplate_forge.solidify_plate_grid(
                    p.name,
                    p.P,
                    pnt,
                    thick=0.0038,
                    rim_lip=0.0016,
                    rigid_joint=getattr(p, "rigid_joint", None),
                    role=getattr(p, "role", None),
                    side=getattr(p, "side", None),
                    no_conform=bool(getattr(p, "no_conform", False)),
                )
                p_sol._solidified_open_cols = C_cnt
                if hasattr(p, "pbr"):
                    p_sol.pbr = getattr(p, "pbr")
                if hasattr(p, "is_arm"):
                    p_sol.is_arm = getattr(p, "is_arm")
                if hasattr(p, "row_joints"):
                    p_sol.row_joints = getattr(p, "row_joints")
                out.append(p_sol)
                n_solidified += 1
                continue
        out.append(p)
    return out, n_solidified


# ---- small ornaments seated on the garment (the hero outfit audit, 2026-12-07) ----
# A builder places a clasp, button, medallion or plaque at the garment's most forward point measured BEFORE the
# assembly conforms the garment to the body (`fy = coat.P[:, :, 1].min()`), or at a fixed radius; the conformed surface
# then lies 1-4 cm behind it, and the ornament floats (core/charactermodels/tools/outfit_audit.py: Kamal's nazar 3.4 cm,
# the diver's buttons 3 cm, Yuri's shoulder boss 3.3 cm off the coat). After the assembly, each small part that stands
# SEAT_MIN..SEAT_MAX (6 cm) off every other part's surface is moved straight onto it, SEAT_KEEP proud. A part meant to hang
# free (a tassel, a ribbon's tail) is left by its name, or by `p.seat = False`; a part nearer the skin than the rest of
# the piece (face paint, a lace round the shin) is left where it is.
DEGENERATE_M2 = 1e-9           # 0.001 mm2: under it a triangle is dropped (compact_and_slim_v2_glb)
SEAT_MIN = 0.005
SEAT_MAX = 0.060
SEAT_KEEP = 0.0015
SEAT_EXTENT = 0.18
SEAT_FREE_WORDS = ("tassel", "tail", "ribbon", "fringe", "dangle", "chain", "cord", "lace_end", "aiglet", "lens", "glass", "visor")


def _grid_samples(G: np.ndarray, closed: bool) -> np.ndarray:
    """Points over a part's grid surface: its vertices and 3 x 3 inside each quad (an ornament's nearest point to a
    coarse coat lies inside a quad, not on its corners)."""
    if G.ndim != 3 or G.shape[0] < 2 or G.shape[1] < 2:
        return G.reshape(-1, 3)
    H = np.concatenate([G, G[:, :1]], 1) if closed else G
    a, b_, c, d = H[:-1, :-1], H[1:, :-1], H[1:, 1:], H[:-1, 1:]
    out = [G.reshape(-1, 3)]
    for s in (0.2, 0.5, 0.8):
        for t in (0.2, 0.5, 0.8):
            out.append(((1 - s) * (1 - t) * a + s * (1 - t) * b_ + s * t * c + (1 - s) * t * d).reshape(-1, 3))
    return np.concatenate(out, 0)


def _with_the_rest(full_parts: List[Any], grids: List[np.ndarray], k: int) -> Tuple[SimpleNamespace, List[SimpleNamespace]]:
    """part k and the others as the assembler's rules take them, but where the .glb has them"""
    now = [SimpleNamespace(P=g, closed=bool(getattr(p, "closed", False))) for g, p in zip(grids, full_parts)]
    return now[k], [o for i, o in enumerate(now) if i != k and o.P.ndim == 3 and min(o.P.shape[:2]) >= 2]


def _seat_floating_ornaments(full_parts: List[Any], P_glb: np.ndarray, VI: np.ndarray, gid: str, hide: Optional[str] = None,
                             back: bool = False) -> Tuple[np.ndarray, List[str]]:
    """Move small parts that float off the garment onto its surface; the moved parts' names (with how far). `back`: a back
    piece, judged surface to surface as the assembler does (`_way_to_pack`): here a bolt 6 mm inside its quiver looks loose."""
    from scipy.spatial import cKDTree

    sizes = [int(np.prod(p.P.shape[:-1])) for p in full_parts]
    if len(VI) != len(P_glb) or int(VI.max()) + 1 != sum(sizes):
        print(f"  [seat] {gid}: skipped ({sum(sizes)} part vertices, _VIDX up to {int(VI.max()) + 1})")
        return P_glb, []
    # the GLB repeats a closed part's seam column (its UVs): _VIDX names each vertex's grid vertex, parts in order
    P = P_glb.astype(np.float64).copy()
    starts = np.concatenate([[0], np.cumsum(sizes)])
    G_all = np.zeros((sum(sizes), 3))
    G_all[VI] = P
    part_of = np.searchsorted(starts, VI, side="right") - 1
    grids = [G_all[starts[k]:starts[k + 1]].reshape(p.P.shape) for k, p in enumerate(full_parts)]
    samp = [_grid_samples(g, bool(getattr(p, "closed", False))) for g, p in zip(grids, full_parts)]
    ext = [float(np.linalg.norm(g.reshape(-1, 3).max(0) - g.reshape(-1, 3).min(0))) for g in grids]
    order = sorted(range(len(full_parts)), key=lambda k: -ext[k])
    moved: List[str] = []
    for k in order:
        p = full_parts[k]
        nm = (getattr(p, "name", "") or "").lower()
        if ext[k] > SEAT_EXTENT or getattr(p, "seat", True) is False or any(w in nm for w in SEAT_FREE_WORDS):
            continue
        rest = [samp[i] for i in range(len(full_parts)) if i != k]
        if not rest:
            continue
        tree = cKDTree(np.concatenate(rest, 0))
        V = grids[k].reshape(-1, 3)
        dist, idx = tree.query(V)
        j = int(np.argmin(dist))
        gap = float(dist[j])
        if gap < SEAT_MIN or gap > SEAT_MAX:
            continue
        # a part on the skin (a face's warpaint, a sandal's lace round the shin) is nearer the body than the rest of
        # the piece: it is seated already (the trapper's warpaint was pulled 3.3 cm onto his hat before this)
        if gcore.BASE_TREE_GL is not None and float(gcore.BASE_TREE_GL.query(V)[0].min()) < gap:
            continue
        t = tree.data[idx[j]] - V[j]
        if back:
            t = gcore._way_to_pack(*_with_the_rest(full_parts, grids, k), touch=SEAT_MIN)
            if t is None:
                continue
            gap = float(np.linalg.norm(t))
        t = t * (1.0 - SEAT_KEEP / gap)
        P[part_of == k] += t
        grids[k] = grids[k] + t
        samp[k] = samp[k] + t
        moved.append(f"{getattr(p, 'name', '?')} {gap * 100:.1f} cm")
    if moved:
        print(f"  [seat] {gid}: " + "; ".join(moved))
    _check_ornaments(full_parts, grids, samp, ext, gid, hide, back)
    return P.astype(P_glb.dtype), moved


# ---- the geometry check after the seat (outfit audit, during the build) ----
# What the seat could not mend is reported, not silently written: a small part still standing more than CHECK_FLOAT
# off both the rest of its piece and the skin (it was more than SEAT_MAX off), or sunk under the skin (most of its
# vertices more than CHECK_SUNK inside the body: Ogadei's headband studs were drawn inside his forehead). The lines read
# "[check] piece: part ..."; write_culture_manifest repeats them as a summary and, with KRATOR_GARMENT_CHECK=fail,
# fails the build. A part that hangs free by design is left out as in the seat (its name, or `p.seat = False`).
CHECK_FLOAT = 0.010
CHECK_SUNK = 0.005
CHECK_SUNK_SHARE = 0.6
CHECK_FLAGS: List[str] = []


def _check_ornaments(full_parts: List[Any], grids: List[np.ndarray], samp: List[np.ndarray], ext: List[float], gid: str,
                     hide: Optional[str] = None, back: bool = False) -> List[str]:
    from scipy.spatial import cKDTree

    bvh = getattr(gcore, "BVH", None)
    # the skin the piece hides is not drawn: a part sunk under it is out of sight (the diver's shoulder bulbs, a knot
    # at the waist), as the audit reads it. bvh.T is the body's triangles in order (BT), the bits' order
    hidden = None
    if bvh is not None and hide:
        bits = np.unpackbits(np.frombuffer(base64.b64decode(hide), np.uint8), bitorder="little").astype(bool)
        hidden = np.zeros(len(bvh.T), bool)
        hidden[:min(len(bits), len(hidden))] = bits[:len(hidden)]
        if getattr(bvh, "_ctr_tree", None) is None:
            bvh._ctr_tree = cKDTree(bvh.ctr)
    flags: List[str] = []
    for k, p in enumerate(full_parts):
        nm = getattr(p, "name", "?") or "?"
        if ext[k] > SEAT_EXTENT or getattr(p, "seat", True) is False or any(w in nm.lower() for w in SEAT_FREE_WORDS):
            continue
        V = grids[k].reshape(-1, 3)
        if len(V) < 8:
            continue
        if bvh is not None:
            Vco = arms2.from_gl(V)
            _, idx = bvh.vtree.query(Vco)
            vi = bvh.used[idx]
            sgn = ((Vco - bvh.V[vi]) * bvh.vn[vi]).sum(1)
            deep = sgn < -CHECK_SUNK
            if hidden is not None and deep.any():
                deep &= ~hidden[bvh._ctr_tree.query(Vco)[1]]
            if deep.mean() >= CHECK_SUNK_SHARE:
                flags.append(f"{nm} sunk {-100 * float(np.median(sgn[deep])):.1f} cm into the body")
                continue
        rest = [samp[i] for i in range(len(full_parts)) if i != k]
        if not rest:
            continue
        gap = float(cKDTree(np.concatenate(rest, 0)).query(V)[0].min())
        if back and gap > CHECK_FLOAT:
            way = gcore._way_to_pack(*_with_the_rest(full_parts, grids, k), touch=CHECK_FLOAT, reach=np.inf)
            gap = 0.0 if way is None else float(np.linalg.norm(way))
        skin = float(gcore.BASE_TREE_GL.query(V)[0].min()) if gcore.BASE_TREE_GL is not None else np.inf
        if min(gap, skin) > CHECK_FLOAT:
            flags.append(f"{nm} floats {100 * min(gap, skin):.1f} cm off the piece and the skin")
    if flags:
        print(f"  [check] {gid}: " + "; ".join(flags))
        CHECK_FLAGS.extend(f"{gid}: {f}" for f in flags)
    return flags


def _flatten_parts(parts: Sequence[Any]) -> List[Any]:
    flat: List[Any] = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(_flatten_parts(item))
        elif item is not None:
            flat.append(item)
    return flat


def _only_what_the_outfit_pass_bent(P_ref: np.ndarray, P_new: np.ndarray, VI: np.ndarray, parts: List[Any], gid: str) -> np.ndarray:
    """A back piece's core positions, but with each rigid part of its pack where it was assembled just now.

    The outfit pass bends straps and capes. A pack's part that only stands elsewhere in the core piece was slid there by
    the assembler of before 2026-12-25 (`_seat_small_parts` in core.py)."""
    P = P_ref.copy()
    pack = {id(p) for p in gcore._pack_parts(parts, gid)[0]}
    ends = np.cumsum([0] + [int(np.prod(p.P.shape[:-1])) for p in parts])
    for p, first, end in zip(parts, ends[:-1], ends[1:]):
        own = (VI >= first) & (VI < end)
        if id(p) in pack and own.any() and np.ptp(P_ref[own] - P_new[own], axis=0).max() < 1e-4:
            P[own] = P_new[own]
    return P


def compile_godot_garment(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    culture: str,
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    allow_floating: bool = False,
    arms: int = 2,
    auto_clone_lower_sleeves: bool = True,
    lower_parts: Optional[List[Any]] = None,
) -> Dict[str, Any]:
    """Compile a single garment piece natively into `godot/data/characters/pieces/{BODY_ID}/` with v2 1K PBR + `UV2` Bevels + `GSH1`."""
    body_id = gcore.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    out_dir.mkdir(parents=True, exist_ok=True)

    full_parts, n_solidified = _auto_solidify_legacy_open_armor(_flatten_parts(parts), slot, culture)
    lower_vi_ranges: List[List[int]] = []
    if arms == 4 and slot == "torso":
        if lower_parts is None and auto_clone_lower_sleeves:
            src_arm_parts = [
                p for p in full_parts
                if getattr(p, "is_arm", False) or "sleeve" in (getattr(p, "name", "") or "").lower() or "arm" in (getattr(p, "name", "") or "").lower()
            ]
            lower_parts = _make_lower_arm_parts(src_arm_parts)
        if lower_parts:
            vi_cur = sum(int(p.P.shape[0] * p.P.shape[1]) for p in full_parts)
            for lp in lower_parts:
                n_vi = int(lp.P.shape[0] * lp.P.shape[1])
                lower_vi_ranges.append([vi_cur, vi_cur + n_vi])
                vi_cur += n_vi
                full_parts.append(lp)

    dst_glb = out_dir / f"{gid}.glb"

    # Stage `assemble_garment`'s temporary `.glb` + `.morph.bin` in an isolated temp directory so `core/charactermodels/`
    # is NEVER touched or dirtied — even when recompiling legacy cultures whose `.glb`s exist in `core/charactermodels/pieces/`!
    orig_root = gcore.ROOT
    precomputed_D: Optional[np.ndarray] = None
    with tempfile.TemporaryDirectory(prefix="krator_gnat_v2_") as tmp_dir:
        tmp_root = Path(tmp_dir)
        (tmp_root / "pieces" / body_id).mkdir(parents=True, exist_ok=True)
        gcore.ROOT = tmp_root
        try:
            entry = _ORIG_ASSEMBLE_GARMENT(
                gid=gid,
                label=label,
                slot=slot,
                culture=culture,
                parts=full_parts,
                covers_hair=covers_hair,
                covers_face=covers_face,
                open_torso=open_torso,
                legged=legged,
                allow_floating=allow_floating,
            )
            _replace_file(dst_glb, (tmp_root / "pieces" / body_id / f"{gid}.glb").read_bytes())
            tmp_morph = tmp_root / "pieces" / body_id / f"{gid}.morph.bin"
            if tmp_morph.exists():
                m_ents = make_mpfb.unpack_morphs(tmp_morph.read_bytes())
                if m_ents:
                    precomputed_D = make_mpfb.dense_morphs(m_ents[0], gcore.BASE_MORPH_D.shape[0])
        finally:
            gcore.ROOT = orig_root

    # Recompute exact part lengths & shares matching `assemble_garment` (`core.py:1326-1337`)
    lens = [p.lengths() for p in full_parts]
    raw_w = []
    for p_item, l_item in zip(full_parts, lens):
        pnt = getattr(p_item, "paint", None) or {}
        if pnt.get("panels"):
            raw_w.append(2.2 * max(0.10, l_item[1]))
        elif pnt.get("bands"):
            raw_w.append(max(0.05, l_item[1]))
        else:
            raw_w.append(max(0.015, 0.25 * l_item[1]))
    tot_w = sum(raw_w)
    share = [rw / tot_w for rw in raw_w]

    # Inspect assembled `.glb` geometry & base albedo; if a pre-conformed `core/charactermodels` mesh exists with identical
    # topology (`n_solidified == 0`), preserve any cross-slot `conform_outfit_back_straps()` clearance deltas automatically!
    j_tmp, b_tmp = glbio.read_glb(dst_glb.read_bytes())
    prim_tmp = j_tmp["meshes"][0]["primitives"][0]
    P_glb = glbio.accessor(j_tmp, b_tmp, prim_tmp["attributes"]["POSITION"]).astype(np.float32)
    N_glb = glbio.accessor(j_tmp, b_tmp, prim_tmp["attributes"]["NORMAL"]).astype(np.float32)

    VI_tmp = np.rint(glbio.accessor(j_tmp, b_tmp, prim_tmp["attributes"]["_VIDX"]).reshape(-1)).astype(np.int64) if "_VIDX" in prim_tmp["attributes"] else np.zeros(0, np.int64)

    override_PN: Optional[Tuple[np.ndarray, np.ndarray]] = None
    if n_solidified == 0 and arms == 2:
        core_ref_glb = CORE_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
        if core_ref_glb.exists():
            try:
                j_ref, b_ref = glbio.read_glb(core_ref_glb.read_bytes())
                p_ref_prim = j_ref["meshes"][0]["primitives"][0]
                P_ref = glbio.accessor(j_ref, b_ref, p_ref_prim["attributes"]["POSITION"]).astype(np.float32)
                N_ref = glbio.accessor(j_ref, b_ref, p_ref_prim["attributes"]["NORMAL"]).astype(np.float32)
                if P_ref.shape == P_glb.shape and N_ref.shape == N_glb.shape:
                    if slot == "back" and len(VI_tmp):
                        # the pass writes no normals, and an older core piece has parts inside out: they face as assembled now
                        P_ref, N_ref = _only_what_the_outfit_pass_bent(P_ref, P_glb, VI_tmp, full_parts, gid), N_glb
                    max_d = float(np.abs(P_ref - P_glb).max())
                    if 0.0004 < max_d < 0.085:
                        P_glb, N_glb = P_ref, N_ref
                        override_PN = (P_ref, N_ref)
            except Exception:
                pass

    P_seat, seated = _seat_floating_ornaments(full_parts, P_glb, VI_tmp, gid, entry.get("hide"), slot == "back") if len(VI_tmp) else (P_glb, [])
    if seated:
        P_glb = P_seat
        override_PN = (P_glb, N_glb)

    im0 = j_tmp["images"][0]
    bv0 = j_tmp["bufferViews"][im0["bufferView"]]
    raw_im0 = bytes(b_tmp[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
    base_srgb = np.asarray(Image.open(io.BytesIO(raw_im0)).convert("RGB").resize((TEX_NATIVE, TEX_NATIVE), Image.LANCZOS), dtype=np.float32) / 255.0
    base_lin = np.power(np.clip(base_srgb, 0.0, 1.0), 2.2)

    # Bake 3D multi-part self/cavity AO & signed `UV2` bevel coordinates
    ao_3d_512 = bake_3d_multipart_ao_atlas(full_parts, share, P_glb, N_glb, TEX_ORM, TEX_ORM)
    uv2_bevel = build_part_uv2_bevel_coords(full_parts, len(P_glb))

    alb_lin, alpha_01, orm_rgb, nrm_rgb01, em_tex01, em_factor, pbr_meta = synthesize_godot_native_pbr_atlas(
        full_parts, lens, share, base_lin, ao_3d_512=ao_3d_512, culture=culture
    )
    _upgrade_glb_with_godot_pbr(
        dst_glb,
        gid,
        alb_lin,
        alpha_01,
        float(pbr_meta.get("alpha_cut", 0.0)),
        orm_rgb,
        nrm_rgb01,
        em_tex01,
        em_factor,
        uv2_bevel=uv2_bevel,
        override_PN=override_PN,
        promote_joints_u16=(arms == 4),
    )

    # Extract volumetric `fur` strips (`kchar_fur.gdshader`) if any Part declares `p.pbr['fur']` or `fur.*` fabric on cuffs/collars
    fur_rows = []
    y0_f = 0
    for k_f, (p_f, (circ_f, len_f)) in enumerate(zip(full_parts, lens)):
        sh_f = TEX_NATIVE - y0_f if k_f == len(full_parts) - 1 else max(4, int(round(share[k_f] * TEX_NATIVE)))
        if y0_f + sh_f > TEX_NATIVE:
            sh_f = max(1, TEX_NATIVE - y0_f)
        fur_kind = (getattr(p_f, "pbr", None) or {}).get("fur")
        if fur_kind in ("short", "plush", "pelt", "astrakhan", "trim"):
            v0_uv = round(y0_f / float(TEX_NATIVE), 5)
            v1_uv = round((y0_f + sh_f) / float(TEX_NATIVE), 5)
            fur_rows.append([v0_uv, v1_uv, fur_kind, round(max(circ_f, 0.08), 4), round(max(len_f, 0.04), 4)])
        y0_f = min(TEX_NATIVE - 1, y0_f + sh_f)
    if fur_rows:
        entry["fur"] = fur_rows

    # 4-Arm `Gēdu-šu` support (`mods.fit_four` + `mods.split_lower`)
    if arms == 4 and slot == "torso" and lower_vi_ranges:
        entry["arms"] = 4
        flesh_glb = GODOT_CHAR_DIR / "pieces" / body_id / "mod_arms_flesh.glb"
        mods.fit_four(str(dst_glb), str(flesh_glb), lower_vi_ranges)
        slv2_glb = out_dir / f"{gid}.sleeves2.glb"
        if mods.split_lower(str(dst_glb), str(slv2_glb), lower_vi_ranges):
            entry["sleeves2"] = f"pieces/{body_id}/{gid}.sleeves2.glb"
            _write_direct_gshapes(slv2_glb, out_dir / f"{gid}.sleeves2.gshapes.bin", gid, precomputed_D=precomputed_D, slot=slot)
            compact_and_slim_v2_glb(slv2_glb)

    _write_direct_gshapes(dst_glb, out_dir / f"{gid}.gshapes.bin", gid, precomputed_D=precomputed_D, slot=slot)
    compact_and_slim_v2_glb(dst_glb, recompress_bloated_jpegs=True, slot=slot)
    entry.update(pbr_meta)
    entry["made_by"] = "godot_native_v2"
    entry["godot_native"] = True
    entry["_body"] = body_id
    return entry


def compact_and_slim_v2_glb(glb_path: Path, recompress_bloated_jpegs: bool = False, slot: str = "") -> int:
    """Strip build-only `_VIDX`, quantize `WEIGHTS_0` (`u8`) & `TEXCOORD_0` (`u16`), GC orphaned bufferViews & slim JPEGs."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    at.pop("_VIDX", None)
    n_verts = int(j["accessors"][at["POSITION"]]["count"])

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    # Quantize VEC4 float32 WEIGHTS_0 -> exact-sum-255 normalized UNSIGNED_BYTE (saves 75% weight bytes cleanly!)
    if "WEIGHTS_0" in at:
        w_acc = j["accessors"][at["WEIGHTS_0"]]
        if w_acc.get("componentType") == 5126 and w_acc.get("type") == "VEC4":
            W_f = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32)
            w_sum = np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6)
            W_n = np.clip(W_f / w_sum, 0.0, 1.0)
            W_i = np.clip(np.rint(W_n * 255.0), 0, 255).astype(np.int32)
            diff_w = 255 - W_i.sum(axis=1)
            max_col = np.argmax(W_i, axis=1)
            W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
            w_acc["componentType"] = 5121
            w_acc["normalized"] = True
            w_bv = w_acc["bufferView"]
            j["bufferViews"][w_bv].pop("byteStride", None)
            bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    # Quantize [0..1] VEC2 float32 TEXCOORD_0 -> normalized UNSIGNED_SHORT (0.015 texel precision on 1024px, saves 50% UV bytes!)
    if "TEXCOORD_0" in at:
        uv_acc = j["accessors"][at["TEXCOORD_0"]]
        if uv_acc.get("componentType") == 5126 and uv_acc.get("type") == "VEC2":
            UV_f = glbio.accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
            if float(UV_f.min()) >= -1e-4 and float(UV_f.max()) <= 1.0001:
                UV_u16 = np.rint(np.clip(UV_f, 0.0, 1.0) * 65535.0).astype(np.uint16)
                uv_acc["componentType"] = 5123
                uv_acc["normalized"] = True
                uv_bv = uv_acc["bufferView"]
                j["bufferViews"][uv_bv].pop("byteStride", None)
                bv_blobs[uv_bv] = np.ascontiguousarray(UV_u16).tobytes()

    # Drop zero-area triangles (a cone's apex ring, a strip's collapsed end): they draw nothing, and the outfit audit
    # (core/charactermodels/tools/outfit_audit.py) reports them as degenerate. Vertices stay: only the index list shrinks
    if "indices" in prim:
        i_acc = j["accessors"][prim["indices"]]
        T_i = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3).astype(np.int64)
        P_i = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
        area = 0.5 * np.linalg.norm(np.cross(P_i[T_i[:, 1]] - P_i[T_i[:, 0]], P_i[T_i[:, 2]] - P_i[T_i[:, 0]]), axis=1)
        keep = (area >= DEGENERATE_M2) & (T_i[:, 0] != T_i[:, 1]) & (T_i[:, 1] != T_i[:, 2]) & (T_i[:, 0] != T_i[:, 2])
        if not keep.all() and keep.any():
            dt = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32}[int(i_acc["componentType"])]
            i_acc["count"] = int(keep.sum() * 3)
            i_acc.pop("byteOffset", None)
            i_bv = i_acc["bufferView"]
            j["bufferViews"][i_bv].pop("byteStride", None)
            bv_blobs[i_bv] = np.ascontiguousarray(T_i[keep].reshape(-1).astype(dt)).tobytes()

    if recompress_bloated_jpegs:
        is_small_acc = slot in ("head", "gloves", "feet") or (slot == "back" and n_verts < 1600)
        for im_meta in j.get("images", []):
            if im_meta.get("mimeType") == "image/jpeg":
                ibv = im_meta["bufferView"]
                raw = bv_blobs[ibv]
                nm = str(im_meta.get("name", ""))
                if len(raw) > 28000:
                    im = Image.open(io.BytesIO(raw)).convert("RGB")
                    buf = io.BytesIO()
                    if nm.endswith("_orm"):
                        im.save(buf, "JPEG", quality=85, subsampling=0, optimize=True)
                    elif nm.endswith("_normal"):
                        if is_small_acc and im.size == (1024, 1024):
                            im = im.resize((512, 1024), Image.LANCZOS)
                        else:
                            im = im.filter(ImageFilter.GaussianBlur(radius=0.55))
                        im.save(buf, "JPEG", quality=82, subsampling=2, optimize=True)
                    else:
                        if is_small_acc and im.size == (1024, 1024):
                            im = im.resize((512, 1024), Image.LANCZOS)
                        else:
                            im = im.filter(ImageFilter.GaussianBlur(radius=0.58))
                        im.save(buf, "JPEG", quality=84, subsampling=2, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        bv_blobs[ibv] = buf.getvalue()

    # Garbage-collect unused accessors & bufferViews and remap indices cleanly
    used_accs: List[int] = []
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            for acc_i in p_obj.get("attributes", {}).values():
                if acc_i not in used_accs:
                    used_accs.append(acc_i)
            if "indices" in p_obj and p_obj["indices"] not in used_accs:
                used_accs.append(p_obj["indices"])
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj and sk_obj["inverseBindMatrices"] not in used_accs:
            used_accs.append(sk_obj["inverseBindMatrices"])

    used_accs.sort()
    acc_map = {old_i: new_i for new_i, old_i in enumerate(used_accs)}
    new_accs = [copy.deepcopy(j["accessors"][old_i]) for old_i in used_accs]
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            p_obj["attributes"] = {k: acc_map[v] for k, v in p_obj["attributes"].items()}
            if "indices" in p_obj:
                p_obj["indices"] = acc_map[p_obj["indices"]]
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj:
            sk_obj["inverseBindMatrices"] = acc_map[sk_obj["inverseBindMatrices"]]
    j["accessors"] = new_accs

    used_bvs: List[int] = []
    for a_obj in j["accessors"]:
        if "bufferView" in a_obj and a_obj["bufferView"] not in used_bvs:
            used_bvs.append(a_obj["bufferView"])
    for im_obj in j.get("images", []):
        if "bufferView" in im_obj and im_obj["bufferView"] not in used_bvs:
            used_bvs.append(im_obj["bufferView"])
    used_bvs.sort()
    bv_map = {old_b: new_b for new_b, old_b in enumerate(used_bvs)}

    new_bvs = []
    buf_parts = []
    off = 0
    for old_b in used_bvs:
        bv_c = copy.deepcopy(j["bufferViews"][old_b])
        data = bv_blobs[old_b]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_c["byteOffset"] = off
        bv_c["byteLength"] = len(data)
        new_bvs.append(bv_c)
        buf_parts.append(data)
        off += len(data)

    for a_obj in j["accessors"]:
        if "bufferView" in a_obj:
            a_obj["bufferView"] = bv_map[a_obj["bufferView"]]
    for im_obj in j.get("images", []):
        if "bufferView" in im_obj:
            im_obj["bufferView"] = bv_map[im_obj["bufferView"]]
    j["bufferViews"] = new_bvs

    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    out_bytes = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )
    glb_path.write_bytes(out_bytes)
    return len(out_bytes)


# ===========================================================================================================
# GODOT-NATIVE HELD WEAPON & SHIELD COMPILER (`godot/data/characters/pieces/props/<prop_id>.glb`)
# ===========================================================================================================

class NativePropMesh:
    """Fast procedural 3D weapon/shield builder in `skeleton.json` hand grip space (`+Y` shaft/blade, `+Z` edge/front, `+X` palm out)."""

    def __init__(self) -> None:
        self.P: List[np.ndarray] = []
        self.N: List[np.ndarray] = []
        self.UV: List[np.ndarray] = []
        self.UV2: List[np.ndarray] = []
        self.T: List[np.ndarray] = []
        self.MAT_ID: List[int] = []
        self._v_off = 0

    def add_lathe(
        self,
        yz_profile: Sequence[Tuple[float, ...]],
        n_seg: int = 18,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        mat_slot: int = 0,
    ) -> None:
        """Revolve `(y, r)` or `(y, rx, rz)` profile around `+Y` axis."""
        prof = [(p[0], p[1], p[1]) if len(p) == 2 else p for p in yz_profile]
        R_cnt = len(prof)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        uv2s = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        ox, oy, oz = offset
        sx, sz = scale_xz
        for i, (yv, rx, rz) in enumerate(prof):
            v_c = i / max(R_cnt - 1, 1)
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts[i, j] = (ox + math.cos(ang) * rx * sx, oy + yv, oz + math.sin(ang) * rz * sz)
                uvs[i, j] = (j / float(n_seg), v_c)
                uv2s[i, j] = (0.0, 2.0 * v_c - 1.0)
        self._append_grid(pts, uvs, mat_slot, uv2s=uv2s)

    def add_blade(
        self,
        spine_yz: Sequence[Tuple[float, float, float, float]],
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        mat_slot: int = 0,
    ) -> None:
        """Build a sharp diamond-section curved or straight blade from `(y, z_center, width_z, half_thick_x)` stations."""
        R_cnt = len(spine_yz)
        C_cnt = 5
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        uv2s = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        ox, oy, oz = offset
        for i, (yv, zc, wz, tx) in enumerate(spine_yz):
            v_c = i / max(R_cnt - 1, 1)
            ring = [
                (ox, oy + yv, oz + zc + wz * 0.5),
                (ox + tx, oy + yv, oz + zc),
                (ox, oy + yv, oz + zc - wz * 0.5),
                (ox - tx, oy + yv, oz + zc),
                (ox, oy + yv, oz + zc + wz * 0.5),
            ]
            for j in range(C_cnt):
                pts[i, j] = ring[j]
                uvs[i, j] = (j / 4.0, v_c)
                uv2s[i, j] = (2.0 * (j / 4.0) - 1.0, 2.0 * v_c - 1.0)
        self._append_grid(pts, uvs, mat_slot, uv2s=uv2s)

    def add_shield_dish(
        self,
        radius_y: float,
        radius_z: float,
        dome_x: float = 0.055,
        thick: float = 0.012,
        n_rings: int = 7,
        n_seg: int = 28,
        center: Tuple[float, float, float] = (0.045, 0.0, 0.0),
        mat_front: int = 0,
        mat_rim: int = 1,
    ) -> None:
        """Build a double-sided domed shield dish facing `+X` (out of left palm in `skeleton.json` grip space!)."""
        cx, cy, cz = center
        for sign_face, dx_off, m_id in ((1.0, thick * 0.5, mat_front), (-1.0, -thick * 0.5, mat_rim)):
            pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
            uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
            uv2s = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
            for i in range(n_rings):
                t = i / max(n_rings - 1, 1)
                r_f = max(0.004, t)
                arch = dome_x * (1.0 - t * t)
                for j in range(n_seg + 1):
                    ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                    py = cy + math.cos(ang) * radius_y * r_f
                    pz = cz + math.sin(ang) * radius_z * r_f
                    px = cx + arch + dx_off
                    pts[i, j] = (px, py, pz)
                    uvs[i, j] = (0.5 + 0.48 * t * math.cos(ang), 0.5 + 0.48 * t * math.sin(ang))
                    uv2s[i, j] = (0.0, 2.0 * t - 1.0)
            self._append_grid(pts, uvs, m_id, flip=(sign_face < 0), uv2s=uv2s)

    def add_box(
        self,
        center: Tuple[float, float, float],
        half_extents: Tuple[float, float, float],
        mat_slot: int = 0,
        bevel: float = 0.0035,
    ) -> None:
        """44-tri / beveled rigid box (`GODOT-LOOK-PLAN R1`) with signed `[-1..+1]` `UV2` arris bevels!"""
        cx, cy, cz = center
        hx, hy, hz = half_extents
        bv = min(bevel, 0.28 * min(hx, hy, hz))
        axes = [np.array([hx, 0, 0]), np.array([0, hy, 0]), np.array([0, 0, hz])]
        c = np.array([cx, cy, cz], dtype=np.float32)
        for fi in range(3):
            ua, va = axes[(fi + 1) % 3], axes[(fi + 2) % 3]
            lu = max(float(np.linalg.norm(ua)), 1e-6)
            lv = max(float(np.linalg.norm(va)), 1e-6)
            su = max(0.55, (lu - bv) / lu)
            sv = max(0.55, (lv - bv) / lv)
            for sgn in (1.0, -1.0):
                out_v = sgn * axes[fi]
                u_ax, v_ax = ua * su, va * sv
                if np.cross(u_ax, v_ax).dot(out_v) < 0:
                    u_ax, v_ax = v_ax, u_ax
                fc = c + out_v
                quad = np.array([
                    [fc - u_ax - v_ax, fc + u_ax - v_ax],
                    [fc - u_ax + v_ax, fc + u_ax + v_ax],
                ], dtype=np.float32)
                uv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                uv2 = np.array([[[-1.0, -1.0], [1.0, -1.0]], [[-1.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                self._append_grid(quad, uv, mat_slot, uv2s=uv2)

    def _append_grid(
        self,
        pts: np.ndarray,
        uvs: np.ndarray,
        mat_slot: int,
        flip: bool = False,
        uv2s: Optional[np.ndarray] = None,
    ) -> None:
        R_cnt, C_cnt = pts.shape[:2]
        flat_p = pts.reshape(-1, 3)
        flat_uv = uvs.reshape(-1, 2)
        flat_uv2 = uv2s.reshape(-1, 2) if uv2s is not None else np.zeros_like(flat_uv)
        tris = []
        for i in range(R_cnt - 1):
            for j in range(C_cnt - 1):
                a = i * C_cnt + j
                b = (i + 1) * C_cnt + j
                c = (i + 1) * C_cnt + (j + 1)
                d = i * C_cnt + (j + 1)
                if flip:
                    tris.append((a, c, b))
                    tris.append((a, d, c))
                else:
                    tris.append((a, b, c))
                    tris.append((a, c, d))
        t_arr = np.array(tris, dtype=np.int32)
        va, vb, vc = flat_p[t_arr[:, 0]], flat_p[t_arr[:, 1]], flat_p[t_arr[:, 2]]
        fn = np.cross(vb - va, vc - va)
        vn = np.zeros_like(flat_p, dtype=np.float64)
        for k in range(3):
            np.add.at(vn, t_arr[:, k], fn)
        vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)

        self.P.append(flat_p)
        self.N.append(vn.astype(np.float32))
        self.UV.append(flat_uv)
        self.UV2.append(flat_uv2)
        self.T.append(t_arr + self._v_off)
        self.MAT_ID.append(np.full(len(flat_p), mat_slot, dtype=np.int32))
        self._v_off += len(flat_p)


def export_native_prop_glb(
    prop_id: str,
    mesh: NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Export a multi-slot PBR weapon/shield `.glb` directly to `godot/data/characters/pieces/props/<prop_id>.glb`."""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 512
    alb = np.zeros((H, W, 3), dtype=np.float32)
    orm = np.dstack([np.ones((H, W), np.float32), np.full((H, W), 0.5, np.float32), np.zeros((H, W), np.float32)])
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        col_lin = np.asarray(srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.55))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
        hgt_s, ao_s, _ = _procedural_relief(relief, sh, W, 0.25, 0.35)
        nrm_s = _sobel_height_to_normal(hgt_s, 2.8)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                palb = _tile_sample_2d(pat["albedo_lin"], sh, W, 2.0, 1.5)
                pnrm = _tile_sample_2d(pat["normal_xyz"], sh, W, 2.0, 1.5)
                prgh = _tile_sample_2d(pat["roughness"], sh, W, 2.0, 1.5)
                mix_a = float(sm.get("pat_mix", 0.65))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = _blend_rnm(nrm_s, pnrm, 0.75)
                rgh_arr = np.clip(0.5 * rgh + 0.5 * prgh, 0.12, 0.92)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        orm[y0:y1, :, 0] = ao_s
        orm[y0:y1, :, 1] = rgh_arr
        orm[y0:y1, :, 2] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(mesh.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0).astype(np.uint16)

    UV_all = UV_raw.copy()
    for si in range(n_slots):
        mask = M_all == si
        v0 = (si * band_h + 2.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
        UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

    TAN_all = compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))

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

    def _put_img(rgb01: np.ndarray, is_srgb: bool, fmt: str, tag: str, subsampling: int = 2) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        if fmt == "PNG":
            im.save(buf, "PNG", optimize=True)
            mime = "image/png"
        else:
            im.save(buf, "JPEG", quality=95, subsampling=subsampling)
            mime = "image/jpeg"
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "JPEG", "alb")
    tx_orm = _put_img(orm, False, "JPEG", "orm", subsampling=0)
    tx_nrm = _put_img(nrm, False, "JPEG", "nrm")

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
        tx_em = _put_img(em_full / em_max, True, "JPEG", "em")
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
        "asset": {"version": "2.0", "generator": "Krator Godot-Native Prop Compiler v2"},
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


def write_culture_manifest(
    culture_id: str,
    people_entry: Optional[Dict[str, Any]],
    male_items: List[Dict[str, Any]],
    female_items: List[Dict[str, Any]],
    props_list: List[Dict[str, Any]],
    elapsed_sec: float,
    manifest_stem: Optional[str] = None,
    tier_patches: Optional[List[Dict[str, Any]]] = None,
    giant_items: Optional[List[Dict[str, Any]]] = None,
    delete_outfits: Optional[List[Dict[str, Any]]] = None,
) -> Path:
    """Save isolated per-culture/module Godot-native v2 manifest to `godot/tools/godot_native_garments/out/<stem>_manifest.json`."""
    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    if people_entry is not None:
        people_entry = dict(people_entry)
        people_entry["godot_native"] = True
    stem = manifest_stem or culture_id
    out_path = OUT_MANIFEST_DIR / f"{stem}_manifest.json"

    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    clean_g = [{k: v for k, v in it.items() if k != "_body"} for it in (giant_items or [])]

    m_glb_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_m if (GODOT_CHAR_DIR / it["glb"]).exists())
    f_glb_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_f if (GODOT_CHAR_DIR / it["glb"]).exists())
    g_glb_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_g if (GODOT_CHAR_DIR / it["glb"]).exists())
    p_glb_bytes = sum((GODOT_CHAR_DIR / p["glb"]).stat().st_size for p in props_list if (GODOT_CHAR_DIR / p["glb"]).exists())
    tot_garments = max(1, len(clean_m) + len(clean_f) + len(clean_g))
    avg_kb = (m_glb_bytes + f_glb_bytes + g_glb_bytes) / 1024.0 / tot_garments

    payload: Dict[str, Any] = {
        "compiler_version": 2,
        "culture": culture_id,
        "module": stem,
        "compile_seconds": round(elapsed_sec, 2),
        "male_count": len(clean_m),
        "female_count": len(clean_f),
        "prop_count": len(props_list),
        "avg_garment_kb": round(avg_kb, 1),
        "total_glb_mb": round((m_glb_bytes + f_glb_bytes + g_glb_bytes + p_glb_bytes) / (1024.0 * 1024.0), 2),
        "people": people_entry,
        "male_items": clean_m,
        "female_items": clean_f,
        "props": props_list,
    }
    if clean_g:
        payload["giant_count"] = len(clean_g)
        payload["giant_items"] = clean_g
    if tier_patches:
        payload["tier_patches"] = tier_patches
    if delete_outfits:
        payload["delete_outfits"] = delete_outfits
    out_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    g_tag = f" + {len(clean_g)}G" if clean_g else ""
    print(
        f"[GODOT-NATIVE v2 OK] {stem} ({culture_id}): {len(clean_m)}M + {len(clean_f)}F{g_tag} garments (avg {avg_kb:.1f} KB) + {len(props_list)} props "
        f"({payload['total_glb_mb']} MiB) compiled in {elapsed_sec:.2f}s -> {out_path}"
    )
    if CHECK_FLAGS:
        print(f"[GODOT-NATIVE v2 CHECK] {stem}: {len(CHECK_FLAGS)} part(s) the seat could not mend:")
        for f in CHECK_FLAGS:
            print(f"  {f}")
        if os.environ.get("KRATOR_GARMENT_CHECK", "") == "fail":
            raise SystemExit(f"{stem}: {len(CHECK_FLAGS)} floating or sunk part(s) (KRATOR_GARMENT_CHECK=fail)")
    return out_path
