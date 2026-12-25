#!/usr/bin/env python3
"""100% Godot-Native Ring Sea Islanders Full Wardrobe Suite (`islanders_full_native.py`).

Builds all 22 M+F 1K PBR + `UV2`-beveled Islander tiers (`22 x 6 slots x 2 bodies = 264` `.glb`s, prefix `isl2_`):
  - Rebuilds all 19 existing Islander tiers in `godot_native_peoples.json` (`16` regional crowd tiers across
    Eastern `Sikau` / `Kautoa`, Western `Hikau`, exiled `Hetānini`, `Hook` `Hukoa`, and `Noah's Regret` `Lanong`
    + `3` `0.0`-share Islander rulers including King Heri of Hetānini upgraded to crisp 1024x1024 JPEG albedo +
    512x512 normal/ORM + `TEXCOORD_1`).
  - Adds 3 Net-New Canonical Islander Tiers (`isl2_*`):
      20. `valapo_charcoal_ironwright` (Valapo twin-bellows bloomery charcoal ironwright, holding `isl_valapo_bloomery_tongs`)
      21. `tauranga_free_rumah_warden` (S5 Free South-Throne Hikau highland Rumah defender, holding `msh_isl_shark_knuckle_trident` & `msh_isl_kapkap_shield`)
      22. `hero_taikoro_rumah_matriarch` (Sovereign Matriarch of Western Taikoro Great Horned Rumah, holding `isl_hikau_wave_stick_chart` / `isl_triton_conch_trumpet`)
  - Preserves standalone hero patch tiers (`npc_matu_smuggler_chief`, `npc_jona_battered_isle_leader`) untouched
    when staging `islanders` into `_stage_r2_peoples.json`.

STRICT ISOLATION:
  - Writes ONLY `godot/data/characters/pieces/{mpfb_male,mpfb_female}/isl2_*` (`.glb` + `.gshapes.bin`)
    and stages ready-to-merge data into `godot/tools/godot_native_garments/_stage_r2_peoples.json`.
  - ZERO Meshy API calls, ZERO headless Godot runs, ZERO touches to `godot_native_peoples.json`, `props.json`,
    or `core/charactermodels/`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
from decimal import Decimal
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
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
STAGE_R2_PATH = HERE / "_stage_r2_peoples.json"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import sleeve, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

CULTURE_ID = "islanders"
PREFIX = "isl2"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# 1. EASTERN `SIKAU` / `KAUTOA`, WESTERN `HIKAU` / `TAIKORO` / `TAURANGA`, `HETANINI`, `HUKOA` & `LANONG` PALETTE
# ===========================================================================================================
ISL2_PALETTE_HEX: Dict[str, str] = {
    # Eastern Sikau / Kautoa (Sumba Hinggi Ikat, Mamuli Gold, Nacre Shell-Money, Valapo Bloomery Iron)
    "isl_hinggi_indigo":   "#1b2d4d",  # Deep Sumba warp-ikat morinda/indigo
    "isl_hinggi_rust":     "#962c20",  # Mangrove-madder crimson-rust ikat field
    "isl_hinggi_crimson":  "#b0281c",  # Royal Kautoa / Hetānini madder crimson
    "isl_turmeric_ochre":  "#dc9c28",  # Turmeric & saffron pandan warp accent
    "isl_ikat_ivory":      "#f2ece0",  # Bleached shell-lime & moon-ivory ikat guard
    "isl_mamuli_gold":     "#ebb42a",  # Beaten 24k Kautoan mamuli & Ariki solar gold
    "isl_antique_brass":   "#b5832c",  # Cast Bipo bronze / antique brass bell & stud
    "isl_valapo_iron":     "#3b3f46",  # Valapo twin-bellows charcoal-forged bloomery iron
    "isl_char_hide":       "#28211e",  # Heat-charred bloomery pigskin & forge soot
    "isl_slag_amber":      "#cf6820",  # Smoky-amber bloomery mica goggle lens
    "isl_kiln_terracotta": "#9e482b",  # Fired Uma beehive kiln-shaman clay
    # Western Hikau / Taikoro / Tauranga (Tapa Barkcloth, Horned Rumah, Sennit, White Island Moon)
    "isl_tapa_warm":       "#d6bf96",  # Beaten paper-mulberry tapa barkcloth
    "isl_tapa_chalk":      "#ebe7de",  # Bleached marae oracle moon-white tapa
    "isl_pandan_straw":    "#c9b482",  # Plaited pandanus leaf & highland ash-rain cape
    "isl_pandan_oiled":    "#7c6d46",  # Oiled volcanic-ash shedding highland pandan
    "isl_coir_sennit":     "#8c6239",  # Knotted coconut-coir tebutebu & sennit cordage
    "isl_rattan_split":    "#b8894c",  # Split golden rattan laminar strip
    "isl_tortoise_dark":   "#452816",  # Polished hawksbill tortoiseshell plate
    "isl_buffalo_horn":    "#211d1e",  # Curved dark water-buffalo & sea-bull keratin horn
    "isl_taikoro_crimson": "#9e1e24",  # Western Taikoro Great Rumah songket crimson
    "isl_reef_teal":       "#1c6e73",  # Pelagic lagoon & sea-slug dye teal
    "isl_nacre_pearl":     "#f2efe8",  # Iridescent mother-of-pearl kapkap & shell-talent
    "isl_coral_red":       "#c82019",  # Polished red sea-coral cabochon & tropicbird plume
    # Hetānini Exiles, Hook Hukoa Salvage & Noah's Regret Lanong Freebooters
    "isl_het_murex":       "#5c2668",  # Exiled Hetānini court sea-snail purple
    "isl_abalone_teal":    "#3b8c88",  # Ys abalone nacre inlay sheen
    "isl_leviathan_bone":  "#e6d4ca",  # Bleached Hetānini sea-bull skull & whalebone
    "isl_shagreen_grey":   "#44494e",  # Cured grey tiger-shark & stingray hide
    "isl_hukoa_tarp":      "#265888",  # Hook salvaged poly-tarp & painted hull blue
    "isl_salvage_tin":     "#8a9298",  # Riveted Hukoa freighter-stack tin-plate
    "isl_ark_white":       "#e4e8ec",  # Salvaged Noah's Regret Ancient catamaran hull plate
    "isl_pirate_black":    "#1c1b1f",  # Hooked-Sun freebooter tarred sailcloth black
    "isl_tar_hemp":        "#2d2823",  # Caulking-pitch tarred hemp rigging
}

ISL2_PATTERNS: Dict[str, str] = {
    "isl2_p_hinggi":       "islander/hinggi",
    "isl2_p_kautoa_ikat":  "islander/kautoa-hinggi-ikat",
    "isl2_p_tapa":         "islander/tapa",
    "isl2_p_hukoa_tapa":   "islander/hukoa-tapa-bark",
    "isl2_p_kowhaiwhai":   "islander/kowhaiwhai",
    "isl2_p_mat_diamond":  "islander/mat-diamond",
    "isl2_p_moon":         "islander/medallion-moon",
    "isl2_p_storyboard":   "islander/storyboard",
    "isl2_p_weave":        "islander/weave",
    "isl2_p_shell_inlay":  "nacre/shell-inlay",
    "isl2_p_pearl_mosaic": "nacre/pearl-mosaic",
    "isl2_p_nacre_trim":   "nacre/banded-trim",
    "isl2_p_bead_fringe":  "common/trim-bead-fringe",
    "isl2_p_feather":      "common/trim-feather-fringe",
    "isl2_p_lanong":       "maritime/lanong-patched-prize",
    "isl2_p_blood_jack":   "maritime/ruephus-blood-jack",
    "isl2_p_smuggler":     "maritime/smuggler-cove-tapa",
    "isl2_p_hooked_sun":   "pirates/hooked-sun-jack",
}

EXTRA_ISL_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "armor.coir.tebutebu": (
        0.22,
        {"rough": 0.78, "metal": 0.00, "aniso": 0.28, "detail": 2, "bevel": 0.0068, "relief": "kozane_lacquer"},
    ),
    "armor.rattan.sennit": (
        0.22,
        {"rough": 0.56, "metal": 0.00, "cc": (0.28, 0.20), "aniso": 0.30, "detail": 2, "bevel": 0.0066, "relief": "kozane_lacquer"},
    ),
    "organic.leviathan_bone": (
        0.22,
        {"rough": 0.38, "metal": 0.00, "cc": (0.32, 0.18), "backlight": (0.10, 0.08, 0.06), "detail": 2, "bevel": 0.0060},
    ),
}


def verify_islander_patterns() -> Dict[str, str]:
    out: Dict[str, str] = {}
    for k, rel in ISL2_PATTERNS.items():
        ap = lib.lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing required Islander pattern sheet for '{k}': {PATTERNS_ROOT / rel}")
        out[k] = rel
    return out


VERIFIED_ISL2_PATTERNS = verify_islander_patterns()
gnat.register_palette(ISL2_PALETTE_HEX)
for _fk, (_fsc, _fsp) in EXTRA_ISL_FABRICS.items():
    paint_mod.FABRIC[_fk] = _fsc
    gnat.FABRIC_PBR_SPEC[_fk] = _fsp


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def make_islander_pattern_pbr_fn(
    rel_pattern: str,
    rep_u: float = 3.0,
    rep_v: float = 2.0,
    tint_hex: Optional[str] = None,
    tint_mix: float = 0.0,
    gold_brocade: bool = False,
    nacre_inlay: bool = False,
    ash_oiled: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """Sample real `core/materials/patterns/<rel_pattern>` at 1K and synthesize per-pixel mixed ORM
    (preserving `keep >= 0.72` Sumba ikat / tapa / kowhaiwhai chromaticity + gold songket / nacre inlays!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        pat = lib.lfs_load_pattern_pbr(rel_pattern, size=512)
        if pat is None:
            raise FileNotFoundError(f"Pattern missing: {rel_pattern}")
        alb = gnat._tile_sample_2d(pat["albedo_lin"], H_c, W, rep_u, rep_v).astype(np.float32)
        nrm = gnat._tile_sample_2d(pat["normal_xyz"], H_c, W, rep_u, rep_v).astype(np.float32)
        rgh = gnat._tile_sample_2d(pat["roughness"], H_c, W, rep_u, rep_v).astype(np.float32)

        if tint_hex and tint_mix > 0.01:
            tc = lin_c(tint_hex)
            lum = np.maximum(alb.mean(axis=-1, keepdims=True), 0.04)
            rel_l = np.clip(lum / max(float(lum.mean()), 0.06), 0.42, 1.60)
            alb = np.clip((1.0 - tint_mix) * alb + tint_mix * (tc[None, None, :] * rel_l), 0.0, 1.0)

        srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
        r_ch, g_ch, b_ch = srgb[..., 0], srgb[..., 1], srgb[..., 2]
        met = np.zeros((H_c, W), dtype=np.float32)
        ao = np.ones((H_c, W), dtype=np.float32)

        if gold_brocade:
            # Warm golden songket / mamuli threads become true metallic=0.90, roughness=0.24
            warm_hi = (r_ch > 0.62) & (g_ch > 0.44) & (r_ch > b_ch * 1.38)
            met = np.where(warm_hi, 0.90, 0.0).astype(np.float32)
            rgh = np.where(warm_hi, 0.24, np.clip(rgh, 0.62, 0.86)).astype(np.float32)
            # Crisp golden selvedge borders
            bh = max(3, int(H_c * 0.08))
            g_lin = lin_c("#ebb42a")
            alb[:bh // 2] = g_lin
            alb[-bh:] = g_lin
            met[:bh // 2] = 0.92
            met[-bh:] = 0.92
            rgh[:bh // 2] = 0.22
            rgh[-bh:] = 0.22
        elif nacre_inlay:
            bright_shell = (r_ch > 0.68) & (g_ch > 0.68) & (b_ch > 0.64)
            rgh = np.where(bright_shell, 0.20, np.clip(rgh, 0.58, 0.84)).astype(np.float32)
        elif ash_oiled:
            rgh = np.clip(rgh * 0.68, 0.36, 0.64).astype(np.float32)
        else:
            rgh = np.clip(rgh, 0.56, 0.88).astype(np.float32)

        return {
            "albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32),
            "normal_xyz": nrm,
            "roughness": rgh,
            "metallic": met,
            "ao": ao,
        }

    return _fn


# ===========================================================================================================
# 2. STRICT v2 COMPILER SCOPE: EXACT 1024x1024 JPEG ALBEDO + 512x512 NORMAL & ORM + `TEXCOORD_1` + 0 HEAD LEAKS
# ===========================================================================================================
def _enforce_exact_1k_jpeg_512_norm_orm(glb_path: Path) -> None:
    """Guarantee every compiled `.glb` embeds:
      - `_albedo`: exact `(1024, 1024)` `image/jpeg` (opaque C5 depth-prepass compliant)
      - `_orm`:    exact `(512, 512)`   `image/jpeg` (`subsampling=0` 4:4:4)
      - `_normal`: exact `(512, 512)`   `image/jpeg`
      - `TEXCOORD_1`, `TANGENT`, `JOINTS_0`, `WEIGHTS_0` present, and `_VIDX` stripped!
    """
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    prim["attributes"].pop("_VIDX", None)

    mat = j["materials"][0]
    mat.pop("alphaMode", None)
    mat.pop("alphaCutoff", None)

    blobs: Dict[int, bytes] = {}
    for im_meta in j.get("images", []):
        ibv = int(im_meta["bufferView"])
        bv = j["bufferViews"][ibv]
        raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
        nm = str(im_meta.get("name", ""))
        pil_im = Image.open(io.BytesIO(raw))

        buf = io.BytesIO()
        if nm.endswith("_albedo") or nm.endswith("_alb"):
            if pil_im.mode == "RGBA":
                bg = Image.new("RGB", pil_im.size, (38, 30, 26))
                bg.paste(pil_im, mask=pil_im.getchannel("A"))
                rgb = bg
            else:
                rgb = pil_im.convert("RGB")
            if rgb.size != (1024, 1024):
                rgb = rgb.resize((1024, 1024), Image.LANCZOS)
            rgb.save(buf, "JPEG", quality=88, subsampling=2, optimize=True)
            im_meta["mimeType"] = "image/jpeg"
            blobs[ibv] = buf.getvalue()
        elif nm.endswith("_orm"):
            rgb = pil_im.convert("RGB")
            if rgb.size != (512, 512):
                rgb = rgb.resize((512, 512), Image.LANCZOS)
            rgb.save(buf, "JPEG", quality=88, subsampling=0, optimize=True)
            im_meta["mimeType"] = "image/jpeg"
            blobs[ibv] = buf.getvalue()
        elif nm.endswith("_normal") or nm.endswith("_nrm"):
            rgb = pil_im.convert("RGB")
            if rgb.size != (512, 512):
                rgb = rgb.resize((512, 512), Image.LANCZOS)
            rgb.save(buf, "JPEG", quality=85, subsampling=2, optimize=True)
            im_meta["mimeType"] = "image/jpeg"
            blobs[ibv] = buf.getvalue()
        elif nm.endswith("_emissive") or nm.endswith("_em"):
            rgb = pil_im.convert("RGB")
            if rgb.size != (512, 512):
                rgb = rgb.resize((512, 512), Image.LANCZOS)
            rgb.save(buf, "JPEG", quality=88, subsampling=2, optimize=True)
            im_meta["mimeType"] = "image/jpeg"
            blobs[ibv] = buf.getvalue()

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


def sanitize_non_head_weights(glb_path: Path, slot: str) -> None:
    """Transfer any `Head*`, `face_*`, `Jaw*`, `Eye*` weights on non-`head` slots cleanly onto `Spine2`."""
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [str(j["nodes"][k].get("name", "")).split(":")[-1].removeprefix("mixamorig_") for k in skin["joints"]]
    bad_set = {
        idx for idx, nm in enumerate(jnames)
        if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
    }
    if not bad_set or "Spine2" not in jnames:
        return
    sp2_idx = jnames.index("Spine2")
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
    has_bad = np.isin(JJ, list(bad_set)) & (WW_raw > 0)
    if not has_bad.any():
        return

    blobs: Dict[int, bytes] = {}
    is_u8 = w_acc.get("componentType") == 5121
    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
    for r_i in np.nonzero(has_bad.any(axis=1))[0]:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0:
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
    WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
    blobs[j_bv] = np.ascontiguousarray(
        JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)
    ).tobytes()
    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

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


def clamp_non_head_parts_z(parts: Sequence[Any], slot: str) -> None:
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.012
    for pt in parts:
        if isinstance(pt, (list, tuple)):
            clamp_non_head_parts_z(pt, slot)
            continue
        if pt is None or getattr(pt, "P", None) is None:
            continue
        if getattr(pt, "role", None) == "collar":
            pt.role = "band"
            pt.no_conform = True
        rj = getattr(pt, "rigid_joint", None)
        lim_x = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.125
        med = np.abs(pt.P[..., 0]) <= lim_x
        pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])


@contextmanager
def islander_pbr_scope(palette_extra: Optional[Dict[str, str]] = None, pattern_extra: Optional[Dict[str, str]] = None, custom_motif_fn: Any = None):
    pal = dict(ISL2_PALETTE_HEX)
    if palette_extra:
        pal.update(palette_extra)
    pats = dict(VERIFIED_ISL2_PATTERNS)
    if pattern_extra:
        pats.update(pattern_extra)

    for fk, (fsc, fsp) in EXTRA_ISL_FABRICS.items():
        paint_mod.FABRIC[fk] = fsc
        gnat.FABRIC_PBR_SPEC[fk] = fsp
    gnat.register_palette(pal)

    orig_synth = gnat.synthesize_godot_native_pbr_atlas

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
        em_accum: Optional[np.ndarray] = None
        em_peak = float(em_factor[0]) if (em_tex01 is not None and em_factor) else 0.0
        if em_tex01 is not None and em_peak > 0.0:
            em_accum = em_tex01.astype(np.float32) * em_peak

        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[..., Any]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)

                def _fit_h(arr: np.ndarray) -> np.ndarray:
                    a = arr.astype(np.float32)
                    if a.shape[0] == sh_h:
                        return a
                    idx_y = np.linspace(0, a.shape[0] - 1, sh_h, dtype=int)
                    return a[idx_y]

                alb[y0:y0 + sh_h] = np.clip(_fit_h(res["albedo_lin"]), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["roughness"]), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["metallic"]), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * _fit_h(res["ao"]), 0.24, 1.0)
                if res.get("normal_xyz") is not None:
                    nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(
                        nrm_xyz[y0:y0 + sh_h], _fit_h(res["normal_xyz"]), float(res.get("normal_blend", 0.85))
                    )
                if res.get("height") is not None:
                    c_nrm = gnat._sobel_height_to_normal(
                        _fit_h(res["height"]), strength=float(res.get("normal_strength", 3.0))
                    )
                    nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(
                        nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("height_blend", 0.70))
                    )
                if res.get("emissive_lin") is not None:
                    if em_accum is None:
                        em_accum = np.zeros((H, W, 3), dtype=np.float32)
                    em_part = _fit_h(res["emissive_lin"])
                    em_accum[y0:y0 + sh_h] = em_part
                    em_peak = max(em_peak, float(em_part.max()))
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
            if em_accum is not None and em_peak > 1e-4:
                em_tex01 = np.clip(em_accum / em_peak, 0.0, 1.0)
                em_factor = (round(em_peak, 4), round(em_peak, 4), round(em_peak, 4))
                meta["has_emissive"] = True

        # Always keep opaque depth-prepass C5 clean (`alpha_full=None`, `alpha_cut=0`)
        meta.pop("alpha_cut", None)
        return alb, None, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    with lib.cultural_motif_scope(pal, pats, custom_fn=custom_motif_fn):
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        try:
            yield
        finally:
            gnat.synthesize_godot_native_pbr_atlas = orig_synth


def compile_v2_piece(
    culture: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    bare_feet: bool = False,
) -> Dict[str, Any]:
    clamp_non_head_parts_z(parts, slot)
    orig_gsh = gnat._write_direct_gshapes

    def _pre_sanitized_gsh(glb_path: Path, gsh_out: Path, g_id: str, **kw: Any) -> int:
        sanitize_non_head_weights(glb_path, slot)
        return orig_gsh(glb_path, gsh_out, g_id, **kw)

    gnat._write_direct_gshapes = _pre_sanitized_gsh
    try:
        ent = gnat.compile_godot_garment(
            gid=gid,
            label=label,
            slot=slot,
            culture=culture,
            parts=list(parts),
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
        )
    finally:
        gnat._write_direct_gshapes = orig_gsh

    if covers_hair:
        ent["covers_hair"] = True
    if covers_face:
        ent["covers_face"] = True
    if slot == "torso" and open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            hp = [x for x in ent["hide_parts"] if x != "Human.nipple"]
            if hp:
                ent["hide_parts"] = hp
            else:
                ent.pop("hide_parts", None)
    if slot == "feet" and bare_feet:
        ent.pop("hide", None)
        ent["hides"] = 0
    ent.pop("alpha_cut", None)

    glb_disk = GODOT_CHAR_DIR / ent["glb"]
    sanitize_non_head_weights(glb_disk, slot)
    _enforce_exact_1k_jpeg_512_norm_orm(glb_disk)
    return ent


# ===========================================================================================================
# 3. AUSTRONESIAN / SIKAU / HIKAU BESPOKE 3D SILHOUETTE PRIMITIVES
# ===========================================================================================================
def sym_head_basis():
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = max(float(np.linalg.norm(b_s - a_s)), 0.16)
    fwd = -bk / max(float(np.linalg.norm(bk)), 1e-9)
    rgt = -left / max(float(np.linalg.norm(left)), 1e-9)
    up_u = up / max(float(np.linalg.norm(up)), 1e-9)
    return a_s, b_s, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, f_crown, x_eye


def build_outside_in_face_grid(
    f_top: float,
    f_bot: float,
    az_max: float = 0.46 * math.pi,
    rows: int = 14,
    cols: int = 25,
    clearance: float = 0.0195,
) -> Tuple[np.ndarray, np.ndarray]:
    a_s, _, up_u, fwd, rgt, h_ab, _, _, _, _, _ = sym_head_basis()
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
            n_rel = 0.010 * math.exp(-(((vf - 0.48) / 0.18) ** 2)) * (u_mid ** 5.0)
            Q[ri, cj] = c_ax + d_r * (r_sk + clearance + n_rel)
    return Q, hc


def build_flush_sweatband(
    gid: str,
    band_paint: Any,
    with_slag_goggles: bool = False,
    rim_paint: Any = None,
    lens_paint: Any = None,
    badge_paint: Any = None,
) -> List[Part]:
    """Skull-hugging sennit/coir headband (`covers_hair=False, covers_face=False`, `<= 7.5 mm` skull gap)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.635)
    R_b, C_b = 5, 42
    angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
    for ri in range(R_b):
        fc = (bf - 0.008) + 0.080 * (ri / float(R_b - 1))
        c_ax = a_s + up_u * (fc * h_ab)
        for cj, an in enumerate(angs):
            d_r = math.cos(an) * (-fwd) + math.sin(an) * (-rgt)
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.28, -d_r, maxd=0.28, bvh=core.BVH)
            r_hit = (0.28 - float(t_in)) if t_in is not None else None
            r_sk = float(r_hit) if (r_hit is not None and 0.040 < r_hit < 0.165) else 0.098
            Q[ri, cj] = c_ax + d_r * (r_sk + 0.0044)
    band_pt = Part(f"{gid}_band", Q, True, ["body"] * R_b, band_paint, rigid_joint="Head")
    band_pt.no_conform = True
    pts: List[Part] = [band_pt]

    p_front = Q[R_b // 2, C_b // 2].copy()
    if badge_paint is not None:
        bd = rosette(f"{gid}_badge", p_front + fwd * 0.003, fwd, rgt, radius=0.015, paint=badge_paint, n=14, thick=0.006, rigid_joint="Head")
        bd.no_conform = True
        pts.append(bd)

    if with_slag_goggles:
        rp = rim_paint or P("isl_valapo_iron", 0.03, fabric="metal.iron")
        lp = lens_paint or P("isl_slag_amber", 0.02, fabric="glass.moonglass.leaded")
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.94 + rgt * (sgn * 0.30)
            d_g /= np.linalg.norm(d_g)
            c_g = a_s + up_u * ((bf + 0.030) * h_ab)
            t_g = first_hit(c_g + d_g * 0.28, -d_g, maxd=0.28, bvh=core.BVH)
            r_g = (0.28 - float(t_g)) if (t_g is not None and 0.04 < (0.28 - float(t_g)) < 0.165) else 0.100
            pg = c_g + d_g * (r_g + 0.0058)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            cup = rosette(f"{gid}_gog_rim_{tg}", pg, d_g, sg, radius=0.017, paint=rp, n=14, thick=0.009, rigid_joint="Head")
            lns = rosette(f"{gid}_gog_lns_{tg}", pg + d_g * 0.004, d_g, sg, radius=0.012, paint=lp, n=12, thick=0.005, rigid_joint="Head")
            cup.no_conform = lns.no_conform = True
            pts.extend([cup, lns])
        br = lib.capped_tube(f"{gid}_gog_bridge", [p_front + up_u * 0.004 - rgt * 0.015 + fwd * 0.004, p_front + up_u * 0.004 + rgt * 0.015 + fwd * 0.004], 0.0034, 0.0034, rp, n=6, rigid_joint="Head")
        br.no_conform = True
        pts.append(br)
    return pts


def build_islander_head(culture: str, gid: str, label: str, spec: Dict[str, Any]) -> Dict[str, Any]:
    style = spec["head_style"]
    p_main = spec["p_head_main"]
    p_trim = spec["p_head_trim"]
    p_acc = spec.get("p_badge", p_trim)
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.635)

    if style in ("shipwright_band", "bloomery_goggles"):
        pts = build_flush_sweatband(
            gid, p_main,
            with_slag_goggles=(style == "bloomery_goggles"),
            rim_paint=p_trim,
            lens_paint=spec.get("p_lens"),
            badge_paint=spec.get("p_badge"),
        )
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "pandan_conical":
        bowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf, f_low=-0.10, ease=0.0175, rows=14, n=38, medial_comb=0.001)
        bowl.paint = p_main
        z_zen = float(bowl.P[:, :, 2].max())
        y_zen = float(bowl.P[-1, :, 1].mean())
        z_rim = float(a_s[2]) + (bf + 0.028) * h_ab
        r_hat = float(spec.get("r_hat", 0.245))
        R_k, C_k = 7, 38
        angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
        Q_k = np.zeros((R_k, C_k, 3), dtype=np.float64)
        for ri in range(R_k):
            vf = ri / float(R_k - 1)
            rad_k = 0.006 + r_hat * (vf ** 0.92)
            pz_k = (z_zen + 0.008) * (1.0 - vf) + z_rim * vf
            for cj, an in enumerate(angs_k):
                Q_k[ri, cj] = [math.cos(an) * rad_k, y_zen + math.sin(an) * rad_k * 1.03, pz_k]
        cone = pf.solidify_plate_grid(f"{gid}_cone", Q_k, p_trim, ref_origin=a_s, thick=0.0044, rim_lip=0.0018, rigid_joint="Head", no_conform=True)
        cone.paint = p_trim
        p_fb, _ = lib.anchor_on_part(cone, a_s + up_u * ((bf + 0.05) * h_ab) + fwd * 0.16, sink=0.002)
        bd = rosette(f"{gid}_nacre_pin", p_fb + fwd * 0.003, fwd, rgt, radius=0.017, paint=p_acc, n=12, thick=0.006, rigid_joint="Head")
        bd.no_conform = True
        return compile_v2_piece(culture, gid, label, "head", [bowl, cone, bd], covers_hair=True, covers_face=False)

    if style == "sumba_katipa":
        bowl = pf.forged_skull_bowl(f"{gid}_katipa", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_wrap", p_trim, bf - 0.01, bf + 0.095, ease=0.022, flare=0.006, rows=5, n=40)
        if spec.get("head_pbr_fn") is not None:
            bowl.custom_pbr_fn = spec["head_pbr_fn"]
        pts: List[Part] = [bowl, cb]
        # Asymmetric right-brow knotted katipa peak
        pk_p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.06) * h_ab) + fwd * 0.10 + rgt * 0.065, sink=0.003)
        pk_p1 = pk_p0 + up_u * float(spec.get("peak_h", 0.065)) + rgt * 0.024 + fwd * 0.012
        pk = lib.capped_tube(f"{gid}_katipa_knot", [pk_p0, 0.5 * (pk_p0 + pk_p1), pk_p1], 0.019, 0.007, p_trim, n=10, rigid_joint="Head")
        pk.no_conform = True
        pts.append(pk)
        if spec.get("with_mamuli", False):
            for sgn, tg in ((-1.0, "L"), (1.0, "R")):
                p_ear, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf - 0.01) * h_ab) + rgt * (sgn * 0.105), sink=0.002)
                p_drop = p_ear - up_u * 0.032 + rgt * (sgn * 0.004)
                st = lib.capped_tube(f"{gid}_mam_stem_{tg}", [p_ear, p_drop], 0.004, 0.004, p_acc, n=6, rigid_joint="Head")
                om = rosette(f"{gid}_mamuli_{tg}", p_drop, rgt * sgn, fwd, radius=0.018, paint=p_acc, n=12, thick=0.007, rigid_joint="Head")
                st.no_conform = om.no_conform = True
                pts.extend([st, om])
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "hinggi_turban":
        bowl = pf.forged_skull_bowl(f"{gid}_turban_core", p_main, f_brow=bf, f_low=-0.10, ease=0.019, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        coil1 = crown_band(f"{gid}_coil_lo", p_trim, bf - 0.01, bf + 0.085, ease=0.0235, flare=0.009, rows=5, n=42)
        coil2 = crown_band(f"{gid}_coil_hi", p_main, bf + 0.06, bf + 0.155, ease=0.0255, flare=0.006, rows=5, n=42)
        if spec.get("head_pbr_fn") is not None:
            coil1.custom_pbr_fn = spec["head_pbr_fn"]
        p_fb, _ = lib.anchor_on_part(coil1, a_s + up_u * ((bf + 0.04) * h_ab) + fwd * 0.145, sink=0.002)
        brooch = rosette(f"{gid}_mamuli_pin", p_fb + fwd * 0.004, fwd, rgt, radius=0.019, paint=p_acc, n=14, thick=0.008, rigid_joint="Head")
        brooch.no_conform = True
        return compile_v2_piece(culture, gid, label, "head", [bowl, coil1, coil2, brooch], covers_hair=True, covers_face=False)

    if style == "minang_tengkuluk":
        # Iconic Western Hikau / Taikoro two-horn Minangkabau *tengkuluk tanduak* saddle-roof headdress!
        bowl = pf.forged_skull_bowl(f"{gid}_base", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_diadem", p_trim, bf - 0.01, bf + 0.095, ease=0.0225, flare=0.008, rows=5, n=42)
        if spec.get("head_pbr_fn") is not None:
            bowl.custom_pbr_fn = spec["head_pbr_fn"]
        pts = [bowl, cb]
        horn_span = float(spec.get("horn_span", 0.135))
        horn_lift = float(spec.get("horn_lift", 0.095))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.055) * h_ab) + rgt * (sgn * 0.068) + fwd * 0.025, sink=0.004)
            p1 = p0 + rgt * (sgn * horn_span * 0.52) + up_u * (horn_lift * 0.36) + fwd * 0.010
            p2 = p0 + rgt * (sgn * horn_span) + up_u * horn_lift + fwd * 0.014
            hn = lib.capped_tube(f"{gid}_tanduak_{tg}", [p0, p1, p2], 0.028, 0.007, p_trim, n=12, rigid_joint="Head")
            hn.no_conform = True
            if spec.get("head_pbr_fn") is not None:
                hn.custom_pbr_fn = spec["head_pbr_fn"]
            pts.append(hn)
            if spec.get("royal_pendants", False):
                pd_top = p1 - up_u * 0.010
                pd_bot = pd_top - up_u * 0.048
                ch = lib.capped_tube(f"{gid}_pend_ch_{tg}", [pd_top, pd_bot], 0.0038, 0.0038, p_acc, n=6, rigid_joint="Head")
                dc = rosette(f"{gid}_pend_disc_{tg}", pd_bot, fwd, rgt, radius=0.014, paint=p_acc, n=12, thick=0.005, rigid_joint="Head")
                ch.no_conform = dc.no_conform = True
                pts.extend([ch, dc])
        p_ctr, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.035) * h_ab) + fwd * 0.145, sink=0.002)
        moon = rosette(f"{gid}_moon_crest", p_ctr + fwd * 0.004, fwd, rgt, radius=0.020, paint=p_acc, n=14, thick=0.007, rigid_joint="Head")
        moon.no_conform = True
        pts.append(moon)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "buffalo_horn_cap":
        # Tauranga S5 Free South-Throne Hikau Highland Rumah Warden: rattan war cap + swept water-buffalo horns!
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.11, ease=0.0195, rows=15, n=40, medial_comb=0.003)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_rim", p_trim, bf - 0.01, bf + 0.085, ease=0.0225, flare=0.005, rows=5, n=40)
        p_horn_mat = P("isl_buffalo_horn", 0.03, fabric="keratin.beak.hornbill")
        pts = [bowl, cb]
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.035) * h_ab) + rgt * (sgn * 0.095) + fwd * 0.015, sink=0.004)
            p1 = p0 + rgt * (sgn * 0.085) + up_u * 0.015 + fwd * 0.018
            p2 = p0 + rgt * (sgn * 0.145) + up_u * 0.082 + fwd * 0.024
            p3 = p0 + rgt * (sgn * 0.118) + up_u * 0.132 + fwd * 0.018
            bh = lib.capped_tube(f"{gid}_buf_horn_{tg}", [p0, p1, p2, p3], 0.022, 0.005, p_horn_mat, n=12, rigid_joint="Head")
            bh.no_conform = True
            pts.append(bh)
        p_ctr, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.025) * h_ab) + fwd * 0.142, sink=0.002)
        cr_d = rosette(f"{gid}_hikau_moon", p_ctr + fwd * 0.004, fwd, rgt, radius=0.019, paint=p_acc, n=14, thick=0.007, rigid_joint="Head")
        cr_d.no_conform = True
        pts.append(cr_d)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "tebutebu_crest_helm":
        bowl = pf.forged_skull_bowl(f"{gid}_helm", p_main, f_brow=bf, f_low=-0.12, ease=0.020, rows=16, n=40, medial_comb=0.004)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_brow", p_trim, bf - 0.01, bf + 0.085, ease=0.023, flare=0.005, rows=5, n=40)
        cr_h = float(spec.get("crest_h", 0.068))
        cr = crest(f"{gid}_shark_crest", cr_h, p_acc, a0=-0.48, a1=0.78, base_ease=0.020, host_part=bowl)
        pts = [bowl, cb, cr]
        if spec.get("royal_rays", False):
            for ang in (-0.34, -0.17, 0.0, 0.17, 0.34):
                d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
                p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.05) * h_ab) + d_p * 0.135, sink=0.003)
                p1 = p0 + up_u * (0.068 - 0.04 * abs(ang)) + d_p * 0.012
                ry = lib.capped_tube(f"{gid}_ray_{ang:+.2f}", [p0, 0.5 * (p0 + p1), p1], 0.0085, 0.0035, p_trim, n=8, rigid_joint="Head")
                ry.no_conform = True
                pts.append(ry)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "kiln_beehive_mask":
        # Fired terracotta Uma beehive kiln-spirit mask + cowrie/nacre eye rings (`covers_face=True`)
        cowl = pf.forged_skull_bowl(f"{gid}_kiln_dome", p_main, f_brow=bf + 0.02, f_low=-0.12, ease=0.022, rows=16, n=40, medial_comb=0.002)
        cowl.paint = p_main
        ring1 = crown_band(f"{gid}_tier1", p_trim, bf + 0.02, bf + 0.11, ease=0.025, flare=0.006, rows=4, n=40)
        ring2 = crown_band(f"{gid}_tier2", p_acc, bf + 0.12, bf + 0.20, ease=0.024, flare=0.004, rows=4, n=40)
        Q_m, hc = build_outside_in_face_grid(bf + 0.02, -0.08, rows=15, cols=25, clearance=0.0205)
        mask = pf.solidify_plate_grid(f"{gid}_kiln_face", Q_m, p_main, ref_origin=hc, thick=0.0044, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
        mask.paint = p_main
        pts = [cowl, ring1, ring2, mask]
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_e = fwd * 0.94 + rgt * (sgn * 0.28)
            d_e /= np.linalg.norm(d_e)
            pe, _ = lib.anchor_on_part(mask, a_s + up_u * (float(f_eyes) * h_ab) + d_e * 0.14, sink=0.001)
            se = np.cross(up_u, d_e)
            se /= max(float(np.linalg.norm(se)), 1e-9)
            ey = rosette(f"{gid}_eye_cowrie_{tg}", pe + d_e * 0.003, d_e, se, radius=0.016, paint=p_acc, n=12, thick=0.007, rigid_joint="Head")
            ey.no_conform = True
            pts.append(ey)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=True)

    if style == "korakora_morion":
        bowl = pf.forged_skull_bowl(f"{gid}_morion", p_main, f_brow=bf, f_low=-0.10, ease=0.019, rows=15, n=40, medial_comb=0.003)
        bowl.paint = p_main
        brm = brim(f"{gid}_brim", bf + 0.01, 0.052, p_trim, ease=0.019, lift=0.018, droop=0.004)
        cr = crest(f"{gid}_comb", 0.052, p_trim, a0=-0.42, a1=0.72, base_ease=0.019, host_part=bowl)
        p_fb, _ = lib.anchor_on_part(brm, a_s + up_u * ((bf + 0.02) * h_ab) + fwd * 0.145, sink=0.002)
        bd = rosette(f"{gid}_moon_seal", p_fb + fwd * 0.003, fwd, rgt, radius=0.018, paint=p_acc, n=14, thick=0.006, rigid_joint="Head")
        bd.no_conform = True
        return compile_v2_piece(culture, gid, label, "head", [bowl, brm, cr, bd], covers_hair=True, covers_face=False)

    if style in ("marae_moon_halo", "hetanini_abalone_coronet"):
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.090, ease=0.022, flare=0.007, rows=5, n=42)
        pts = [bowl, cb]
        # Upright crescent-moon / abalone-fan arch seated on brow band
        arc_pts = []
        for th in np.linspace(-0.62 * math.pi, 0.62 * math.pi, 13):
            p_base, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.055) * h_ab) + (fwd * math.cos(th * 0.45) + rgt * math.sin(th * 0.45)) * 0.135, sink=0.003)
            lift = 0.068 * max(0.0, math.cos(th * 0.72)) + 0.012
            arc_pts.append(p_base + up_u * lift + fwd * (0.008 * math.cos(th * 0.5)))
        halo = lib.capped_tube(f"{gid}_moon_arch", arc_pts, 0.013, 0.013, p_acc, n=10, rigid_joint="Head")
        halo.no_conform = True
        pts.append(halo)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "guerrilla_ash_hood":
        cowl = pf.forged_skull_bowl(f"{gid}_hood", p_main, f_brow=bf + 0.01, f_low=-0.12, ease=0.0205, rows=15, n=40, medial_comb=0.001)
        cowl.paint = p_main
        cb = crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.075, ease=0.0225, flare=0.004, rows=4, n=40)
        Q_v, hc = build_outside_in_face_grid(float(f_nose) + 0.03, -0.09, az_max=0.44 * math.pi, rows=10, cols=23, clearance=0.0195)
        veil = pf.solidify_plate_grid(f"{gid}_ash_veil", Q_v, p_trim, ref_origin=hc, thick=0.0036, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
        veil.paint = p_trim
        return compile_v2_piece(culture, gid, label, "head", [cowl, cb, veil], covers_hair=True, covers_face=True)

    if style == "hooked_sun_cocked_hat":
        bowl = pf.forged_skull_bowl(f"{gid}_crown", p_main, f_brow=bf, f_low=-0.09, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        brm = brim(f"{gid}_cocked_brim", bf + 0.01, float(spec.get("brim_w", 0.078)), p_trim, ease=0.019, lift=0.034, droop=-0.006)
        if spec.get("head_pbr_fn") is not None:
            bowl.custom_pbr_fn = spec["head_pbr_fn"]
        pts = [bowl, brm]
        p_fb, _ = lib.anchor_on_part(brm, a_s + up_u * ((bf + 0.045) * h_ab) + fwd * 0.155, sink=0.002)
        sun = rosette(f"{gid}_hooked_sun", p_fb + fwd * 0.004, fwd, rgt, radius=0.022, paint=p_acc, n=14, thick=0.008, rigid_joint="Head")
        sun.no_conform = True
        pts.append(sun)
        if spec.get("admiral_plume", False):
            cr = crest(f"{gid}_admiral_plume", 0.066, P("isl_coral_red", 0.04, fabric="plumage.feathers.raptor"), a0=-0.35, a1=0.75, base_ease=0.019, host_part=bowl)
            pts.append(cr)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    # Default (`proa_moon_cap`, `hukoa_salvage_cap`, `lanong_bandana`): cap/bandana + visor/knot + badge
    bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
    bowl.paint = p_main
    if spec.get("head_pbr_fn") is not None:
        bowl.custom_pbr_fn = spec["head_pbr_fn"]
    pts = [bowl]
    if spec.get("with_brim", False):
        pts.append(brim(f"{gid}_visor", bf + 0.01, float(spec.get("brim_w", 0.048)), p_trim, ease=0.019, droop=0.010))
    else:
        pts.append(crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.080, ease=0.0215, flare=0.005, rows=5, n=40))
    if style == "lanong_bandana":
        p_bk, _ = lib.anchor_on_part(pts[-1], a_s + up_u * ((bf + 0.01) * h_ab) - fwd * 0.135, sink=0.002)
        kn = blob(f"{gid}_knot", p_bk - fwd * 0.012, (0.032, 0.026, 0.032), p_trim, n=10, rows=6, out=-fwd, rigid_joint="Head")
        pts.append(kn)
    p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.142, sink=0.002)
    bd = rosette(f"{gid}_badge", p_fb + fwd * 0.003, fwd, rgt, radius=0.016, paint=p_acc, n=12, thick=0.006, rigid_joint="Head")
    bd.no_conform = True
    pts.append(bd)
    return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)


def build_kapkap_pectoral(gid: str, host_trunk: Part, nacre_paint: Any, tortoise_paint: Any, gold_paint: Any = None) -> List[Part]:
    """Carved mother-of-pearl `kapkap` disc overlaid with pierced dark tortoiseshell / gold sunburst fretwork."""
    surf = lib.dense_surface_pts([host_trunk])
    zc = float(core.CHEST) + 0.020
    near = surf[(np.abs(surf[:, 0]) <= 0.030) & (np.abs(surf[:, 2] - zc) <= 0.028) & (surf[:, 1] < 0.0)]
    py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.010
    ctr = np.array([0.0, py, zc], dtype=np.float64)
    base_d = rosette(f"{gid}_kapkap_nacre", ctr, FRONT, np.array([1.0, 0.0, 0.0]), radius=0.044, paint=nacre_paint, n=18, thick=0.008, rigid_joint="Spine2")
    fret_d = rosette(f"{gid}_kapkap_fret", ctr + FRONT * 0.004, FRONT, np.array([1.0, 0.0, 0.0]), radius=0.030, paint=tortoise_paint, n=16, thick=0.006, rigid_joint="Spine2")
    base_d.role = fret_d.role = "band"
    base_d.no_conform = fret_d.no_conform = True
    out = [base_d, fret_d]
    if gold_paint is not None:
        boss = rosette(f"{gid}_kapkap_boss", ctr + FRONT * 0.007, FRONT, np.array([1.0, 0.0, 0.0]), radius=0.014, paint=gold_paint, n=12, thick=0.006, rigid_joint="Spine2")
        boss.role = "band"
        boss.no_conform = True
        out.append(boss)
    return out


def build_foundry_bib_plaque(name: str, expanded_trunk: Part, z_center: float, half_w: float, half_h: float, paint: Any, pbr_fn: Any = None) -> Part:
    surf = lib.dense_surface_pts([expanded_trunk])
    R_p, C_p = 9, 13
    xs = np.linspace(-half_w, half_w, C_p)
    zs = np.linspace(z_center + half_h, z_center - half_h, R_p)
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    for ri, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = (np.abs(surf[:, 2] - pz) <= 0.022) & (surf[:, 1] < c2[1])
        sub = surf[zm] if zm.any() else surf
        near_x = sub[np.abs(sub[:, 0]) <= max(half_w + 0.02, 0.08)]
        y_pec = float(np.percentile(near_x[:, 1], 8)) if len(near_x) else -0.14
        for cj, px in enumerate(xs):
            arch_y = 0.008 * ((px / max(half_w, 1e-4)) ** 2)
            Q[ri, cj] = [px, y_pec - 0.010 + arch_y, pz]
    pt = pf.solidify_plate_grid(
        name, Q, paint, ref_origin=spine_at(z_center), thick=0.0055, rim_lip=0.0016,
        rigid_joint="Spine2", role="band", no_conform=True,
    )
    pt.paint = paint
    if pbr_fn is not None:
        pt.custom_pbr_fn = pbr_fn
    return pt


def build_islander_dorsal_rig(
    gid: str,
    torso_ent: Dict[str, Any],
    pad_paint: Any,
    body_paint: Any,
    accent_paint: Any,
    style: str = "basket_creel",
) -> List[Part]:
    """Watertight `Spine2` dorsal rigs welded onto two-surface `dorsal_pack_pad`."""
    if style == "quiver":
        return lib.build_quiver_or_case_back(
            gid, torso_ent, pad_paint, body_paint, accent_paint, fletch_paint=accent_paint, n_projectiles=4, tilt_x=0.11
        )

    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.175, h_pad=0.205, z_center=core.CHEST + 0.012)
    parts: List[Part] = [pad]

    def _box_part(nm: str, cx: float, dy: float, dz: float, hw: float, hd_y: float, hh: float, pnt: Any) -> Part:
        R_b, C_b = 8, 20
        angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
        Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
        for ri in range(R_b):
            vf = ri / float(R_b - 1)
            pz = float(oc[2]) + dz + hh - 2.0 * hh * vf
            cap_s = 0.05 if ri in (0, R_b - 1) else (0.94 if ri in (1, R_b - 2) else 1.0)
            for cj, an in enumerate(angs):
                ca, sa = math.cos(an), math.sin(an)
                rx = math.copysign(abs(ca) ** 0.50, ca) * hw * cap_s
                ry = (0.5 + 0.5 * math.copysign(abs(sa) ** 0.50, sa)) * hd_y * cap_s
                Q[ri, cj] = [float(oc[0]) + cx + rx, float(oc[1]) - 0.004 + dy + ry, pz]
        pt = Part(nm, Q, True, ["body"] * R_b, pnt, rigid_joint="Spine2", role="drape")
        pt.no_conform = True
        return pt

    if style == "tebutebu_backshield":
        # High-necked Kiribati/Kautoan woven coconut-coir dorsal neck-screen (`z <= TOP + 0.08` on `back` slot)
        parts.append(_box_part(f"{gid}_coir_screen", 0.0, 0.0, 0.045, 0.135, 0.032, 0.165, body_paint))
        rim_bar = lib.capped_tube(
            f"{gid}_top_rattan",
            [oc + np.array([-0.14, 0.018, 0.205]), oc + np.array([0.0, 0.024, 0.215]), oc + np.array([0.14, 0.018, 0.205])],
            0.014, 0.014, accent_paint, n=10, rigid_joint="Spine2",
        )
        rim_bar.no_conform = True
        parts.append(rim_bar)

    elif style == "twin_bellows":
        # Valapo Twin-Cylinder Bamboo & Forged-Iron Tuyere Bloomery Bellows + Charcoal Hod
        parts.append(_box_part(f"{gid}_charcoal_frame", 0.0, 0.0, -0.015, 0.098, 0.042, 0.105, pad_paint))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = oc + np.array([sgn * 0.052, 0.028, -0.105], dtype=np.float64)
            p1 = oc + np.array([sgn * 0.052, 0.034, 0.115], dtype=np.float64)
            cyl = lib.capped_tube(f"{gid}_bellow_cyl_{tg}", [p0, 0.5 * (p0 + p1), p1], 0.034, 0.034, body_paint, n=12, rigid_joint="Spine2")
            cap = lib.capped_tube(f"{gid}_piston_cap_{tg}", [p1 - np.array([0, 0, 0.015]), p1 + np.array([0, 0, 0.028])], 0.037, 0.016, accent_paint, n=12, rigid_joint="Spine2")
            cyl.no_conform = cap.no_conform = True
            parts.extend([cyl, cap])

    elif style == "stick_chart":
        # Kautono / Hikau Lashed Split-Rattan Wave Stick-Chart & Cowrie Swell Nodes
        parts.append(_box_part(f"{gid}_chart_board", 0.0, 0.0, 0.0, 0.105, 0.026, 0.122, body_paint))
        for xo in (-0.075, 0.0, 0.075):
            r_v = lib.capped_tube(f"{gid}_rib_v_{xo:+.2f}", [oc + np.array([xo, 0.024, -0.118]), oc + np.array([xo, 0.026, 0.118])], 0.0085, 0.0085, accent_paint, n=8, rigid_joint="Spine2")
            r_v.no_conform = True
            parts.append(r_v)
        arc = lib.capped_tube(f"{gid}_swell_arc", [oc + np.array([-0.095, 0.028, -0.06]), oc + np.array([0.0, 0.032, 0.08]), oc + np.array([0.095, 0.028, -0.06])], 0.0085, 0.0085, accent_paint, n=8, rigid_joint="Spine2")
        arc.no_conform = True
        parts.append(arc)

    elif style == "spirit_chimes":
        # Uma Bell-Shaman Bamboo & Cast-Bronze Spirit-Chime Frame
        parts.append(_box_part(f"{gid}_chime_yoke", 0.0, 0.0, 0.03, 0.110, 0.028, 0.090, body_paint))
        cross_b = lib.capped_tube(f"{gid}_chime_bar", [oc + np.array([-0.125, 0.026, 0.115]), oc + np.array([0.0, 0.030, 0.120]), oc + np.array([0.125, 0.026, 0.115])], 0.012, 0.012, body_paint, n=10, rigid_joint="Spine2")
        cross_b.no_conform = True
        parts.append(cross_b)
        for xo, tg in ((-0.075, "L"), (0.0, "C"), (0.075, "R")):
            bl = lib.capped_tube(f"{gid}_bell_{tg}", [oc + np.array([xo, 0.028, 0.112]), oc + np.array([xo, 0.030, -0.035])], 0.012, 0.022, accent_paint, n=10, rigid_joint="Spine2")
            bl.no_conform = True
            parts.append(bl)

    elif style == "rigging_coil":
        # Coiled Salvage Cable / Boarding Grapnel / Shipwright Pitch Pack
        parts.append(_box_part(f"{gid}_rig_plate", 0.0, 0.0, 0.0, 0.092, 0.032, 0.102, pad_paint))
        coil_pts = [
            oc + np.array([0.084 * math.sin(th), 0.034, 0.084 * math.cos(th)], dtype=np.float64)
            for th in np.linspace(0.0, 2.0 * math.pi, 19)
        ]
        coil = lib.capped_tube(f"{gid}_hawser_coil", coil_pts, 0.022, 0.022, body_paint, n=10, rigid_joint="Spine2")
        hook = lib.capped_tube(f"{gid}_grapnel_shank", [oc + np.array([0.0, 0.038, -0.088]), oc + np.array([0.0, 0.042, 0.088])], 0.018, 0.014, accent_paint, n=10, rigid_joint="Spine2")
        coil.no_conform = hook.no_conform = True
        parts.extend([coil, hook])

    else:  # "basket_creel"
        p0 = oc + np.array([0.0, 0.030, -0.110], dtype=np.float64)
        p1 = oc + np.array([0.0, 0.040, 0.108], dtype=np.float64)
        cr = lib.capped_tube(f"{gid}_creel", [p0, 0.5 * (p0 + p1), p1], 0.066, 0.084, body_paint, n=14, rigid_joint="Spine2")
        rim = lib.capped_tube(f"{gid}_creel_rim", [p1 - np.array([0, 0, 0.020]), p1 + np.array([0, 0, 0.014])], 0.088, 0.088, accent_paint, n=14, rigid_joint="Spine2")
        cr.no_conform = rim.no_conform = True
        parts.extend([cr, rim])

    return parts


def build_islander_6slot_tier(
    sex: str,
    tier_id: str,
    spec: Dict[str, Any],
) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Compile all 6 bespoke 1K PBR + `UV2`-beveled Islander pieces (`isl2_{m,f}_*`)."""
    slug = spec["slug"]
    base_gid = f"{PREFIX}_{sex}_{slug}"

    # 1. HEAD
    head_ent = build_islander_head(CULTURE_ID, f"{base_gid}_head", spec["head_label"], spec)

    # 2. TORSO
    t_style = spec["torso_style"]
    p_torso = spec["p_torso"]
    p_slv = spec["p_sleeve"]
    p_trim = spec["p_trim"]
    p_belt = spec["p_belt"]
    p_nacre = P("isl_nacre_pearl", 0.02, fabric="shell.nacre")
    p_tort = P("isl_tortoise_dark", 0.03, fabric="armor.lamellar.horn")
    p_gold = P("isl_mamuli_gold", 0.02, fabric="metal.gold")

    if t_style == "cuirass":
        cuir, ov_fn = pf.forged_cuirass(
            f"{base_gid}_cuir", p_torso, trim_paint=p_trim,
            style=spec.get("cuirass_style", "lamellar"),
            z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.022,
            plackart=True,
        )
        if spec.get("torso_pbr_fn") is not None:
            cuir.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "elbow")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.014, ease_end=0.0076)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(cuir, slvs)
        gorg_pts = pf.forged_gorget(f"{base_gid}_gorget", p_trim, p_belt, [cuir], width=0.110, drop=0.080, v_point=True)
        for gp_i in gorg_pts:
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
            gp_i.role = "band"
            gp_i.no_conform = True
        t_parts: List[Part] = [cuir] + slvs + ov_fn(cuir) + gorg_pts
        if spec.get("with_pauldrons", True):
            t_parts.extend(pf.forged_pauldrons(
                f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt,
                lames=int(spec.get("pauldron_lames", 3)),
            ))
        if spec.get("with_kapkap", False):
            t_parts.extend(build_kapkap_pectoral(f"{base_gid}_kp", cuir, p_nacre, p_tort, gold_paint=p_gold if spec.get("royal_kapkap") else None))
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=[cuir])
        t_parts.append(belt)
    else:
        z_bot = core.WAIST - 0.048 if t_style == "vest" else (core.WAIST - 0.055)
        ease_t = 0.0165 if t_style == "vest" else 0.020
        trunk = torso_tube(f"{base_gid}_trunk", core.TOP - 0.013, z_bot, ease_t, p_torso, n=52, rows=22)
        if spec.get("torso_pbr_fn") is not None:
            trunk.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "none" if t_style == "vest" else "elbow")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=float(spec.get("slv_ease", 0.0155)), ease_end=0.0078)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(trunk, slvs)
        t_parts = [trunk] + slvs
        host_ov: List[Part] = [trunk]

        if spec.get("with_shawl", True):
            shawl = lib.proud_collar_shawl(f"{base_gid}_stole", float(spec.get("shawl_w", 0.112)), spec.get("p_shawl", p_trim), [trunk], drop=float(spec.get("shawl_drop", 0.088)))
            shawl.P[..., 2] = np.minimum(shawl.P[..., 2], float(core.TOP) - 0.012)
            if spec.get("shawl_pbr_fn") is not None:
                shawl.custom_pbr_fn = spec["shawl_pbr_fn"]
            t_parts.append(shawl)
            host_ov.append(shawl)

        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.058)
            if spec.get("baldric_pbr_fn") is not None:
                bald.custom_pbr_fn = spec["baldric_pbr_fn"]
            t_parts.append(bald)
            host_ov.append(bald)

        if spec.get("with_foundry_bib", False):
            bib = build_foundry_bib_plaque(f"{base_gid}_apron_bib", trunk, core.CHEST - 0.024, 0.086, 0.095, spec.get("p_bib", p_trim))
            t_parts.append(bib)

        if spec.get("with_kapkap", False):
            t_parts.extend(build_kapkap_pectoral(f"{base_gid}_kp", trunk, p_nacre, p_tort, gold_paint=p_gold if spec.get("royal_kapkap") else None))

        if spec.get("with_pauldrons", False):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=2))

        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        t_parts.append(belt)

    torso_ent = compile_v2_piece(CULTURE_ID, f"{base_gid}_torso", spec["torso_label"], "torso", t_parts)

    # 3. GLOVES
    if spec.get("plate_gauntlets", False):
        g_parts = pf.forged_plate_gauntlets(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_belt),
            couter=bool(spec.get("couter", False)), f0=0.34,
        )
    else:
        g_parts = list(full_gloves(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_slv),
            f0=0.36, ease=0.0125,
        ))
    gloves_ent = compile_v2_piece(CULTURE_ID, f"{base_gid}_gloves", spec["gloves_label"], "gloves", g_parts)

    # 4. LEGS & 5. FEET
    l_style = spec.get("legs_style", "sarong")
    p_legs = spec["p_legs"]
    p_boot = spec["p_feet"]
    if l_style == "sarong":
        l_parts = pf.forged_pteruges_skirt(
            f"{base_gid}_sarong", p_legs, spec.get("p_underlegs", p_slv),
            metal_trim_paint=p_belt if spec.get("with_tassets", False) else None,
            z_bot=float(spec.get("skirt_z_bot", core.KNEE - 0.06)),
            n_straps=12, with_tassets=bool(spec.get("with_tassets", False)),
            tasset_paint=spec.get("p_tasset", p_trim),
        )
        if spec.get("legs_pbr_fn") is not None:
            l_parts[-1].custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("sandals", True):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=False)
        else:
            f_parts = list(boots(f"{base_gid}_bt", p_boot, spec.get("p_boot_shaft", p_boot), top=0.38, cuff_paint=p_trim, ease_top=0.0095))
    else:
        tr_pts, bt_pts = lib.tucked_trousers_and_boots(
            f"{base_gid}_tr", f"{base_gid}_bt", p_legs, p_boot,
            spec.get("p_boot_shaft", p_boot), paint_cuff=p_trim, bag=float(spec.get("bag", 0.012)),
        )
        l_parts = list(tr_pts)
        if spec.get("legs_pbr_fn") is not None:
            for lp in l_parts:
                lp.custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("with_tassets", False):
            l_parts.extend(pf.forged_tassets(f"{base_gid}_tas", spec.get("p_tasset", p_trim), trim_paint=p_belt, lames=int(spec.get("tasset_lames", 2)), ease=0.028))
        if spec.get("sandals", False):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=False)
        else:
            f_parts = bt_pts

    legs_ent = compile_v2_piece(CULTURE_ID, f"{base_gid}_legs", spec["legs_label"], "legs", l_parts, legged=True)
    feet_ent = compile_v2_piece(CULTURE_ID, f"{base_gid}_feet", spec["feet_label"], "feet", f_parts)

    # 6. BACK
    b_style = spec["back_style"]
    p_back = spec["p_back"]
    p_b_acc = spec.get("p_back_accent", p_trim)
    if b_style == "cape":
        b_parts = lib.dorsal_cloth_cape(f"{base_gid}_cape", torso_ent, p_back, z_hem=float(spec.get("cape_hem", core.KNEE + 0.04)))
        for _ri in range(b_parts[0].P.shape[0]):
            b_parts[0].P[_ri, :, 1] += 0.008 + 0.022 * (_ri / float(max(b_parts[0].P.shape[0] - 1, 1)))
        if spec.get("back_pbr_fn") is not None:
            b_parts[0].custom_pbr_fn = spec["back_pbr_fn"]
    else:
        b_parts = build_islander_dorsal_rig(f"{base_gid}_pack", torso_ent, p_belt, p_back, p_b_acc, style=b_style)

    back_ent = compile_v2_piece(CULTURE_ID, f"{base_gid}_back", spec["back_label"], "back", b_parts)

    outfit: Dict[str, Any] = {
        "head": head_ent["id"],
        "torso": torso_ent["id"],
        "gloves": gloves_ent["id"],
        "legs": legs_ent["id"],
        "feet": feet_ent["id"],
        "back": back_ent["id"],
        "region": spec["region"],
        "godot_native": True,
    }
    if spec.get("hold"):
        outfit["hold"] = copy.deepcopy(spec["hold"])
    for opt_k in ("type", "char_type", "role", "beard", "hair", "scale", "skin", "hair_colors", "eye_colors"):
        if opt_k in spec:
            outfit[opt_k] = copy.deepcopy(spec[opt_k])

    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# 4. BESPOKE TIER 19: KING HERI OF HETĀNINI (`isl2_{m,f}_heri_*`, UPGRADED TO OPAQUE 1K JPEG + 512 ORM + UV2!)
# ===========================================================================================================
def build_heri_v2_for_sex(sex: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Sculptural 6-piece King Heri panoply (`isl2_{m,f}_heri_*`) with 42 cm swept sea-bull horns,
    24k Ariki solar pectoral, royal Hinggi selendang & Malo banner, barefoot shell anklets, and
    9-vertebra Leviathan spine totem + crimson train — 100% opaque C5 1024x1024 JPEG albedo + 512x512 normal/ORM!"""
    import islanders_heri_native as heri_mod

    with heri_mod.heri_motif_scope():
        # Reuse Heri's sculpted geometry builders while routing through `compile_v2_piece` with `isl2_{sex}_heri_*` IDs
        # and stripping cutout tattoo overlays so all 6 pieces stay 100% opaque C5 1024x1024 JPEG Q88!
        orig_compile = heri_mod._heri_compile
        captured_items: List[Dict[str, Any]] = []

        def _v2_heri_compile(
            gid: str,
            label: str,
            slot: str,
            parts: Sequence[Any],
            covers_hair: bool = False,
            covers_face: bool = False,
            legged: bool = False,
            open_torso: bool = False,
        ) -> Dict[str, Any]:
            new_gid = gid.replace(f"isl_{sex}_heri_", f"isl2_{sex}_heri_")
            clean_parts = []
            for pt in parts:
                if pt is None:
                    continue
                pbr_d = dict(getattr(pt, "pbr", None) or {})
                # Drop alpha-cutout skin decal patches so C5 opaque depth-prepass & 1K JPEG Q88 stay 100% pure!
                if pbr_d.get("allow_cutout") or float(pbr_d.get("alpha_cut", 0.0)) > 0.0:
                    continue
                clean_parts.append(pt)
            ent = compile_v2_piece(
                CULTURE_ID, new_gid, label, slot, clean_parts,
                covers_hair=covers_hair, covers_face=covers_face,
                legged=legged, open_torso=open_torso,
                bare_feet=(slot == "feet"),
            )
            captured_items.append(ent)
            return ent

        heri_mod._heri_compile = _v2_heri_compile
        try:
            heri_mod.build_heri_for_sex(sex)
        finally:
            heri_mod._heri_compile = orig_compile

    outfit: Dict[str, Any] = {
        "head":        f"isl2_{sex}_heri_leviathan_crown",
        "torso":       f"isl2_{sex}_heri_hinggi_pectoral",
        "gloves":      f"isl2_{sex}_heri_gold_wristlets",
        "legs":        f"isl2_{sex}_heri_royal_malo",
        "feet":        f"isl2_{sex}_heri_shell_anklets",
        "back":        f"isl2_{sex}_heri_spine_totem_train",
        "region":      "hetanini",
        "type":        "important_npc",
        "char_type":   "important_npc",
        "godot_native": True,
        "hair":        "hair_s2_03_swept_back_medium",
        "beard":       None,
        "scale":       1.04,
        "skin":        ["#584036", "#64483c"],
        "hair_colors": ["#0f0c0a", "#181310"],
        "eye_colors":  ["#e6ae2c", "#d89e2a"],
        "hold": {
            "R": "msh_isl_valapo_war_paddle",
        },
    }
    return captured_items, outfit


# ===========================================================================================================
# 5. ALL 22 `islanders` TIER SPECIFICATIONS (`18` CROWD TIERS SUM=1.000000 + `4` `0.0` HEROES)
# ===========================================================================================================
def get_islanders_22_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    p_hinggi_ind = P("isl_hinggi_indigo", 0.04, bands=[B("bottom", 0.0, 0.20, "isl2_p_kautoa_ikat", "isl_ikat_ivory", "isl_hinggi_indigo", 0.22)], fabric="cloth.cotton.coarse")
    p_hinggi_red = P("isl_hinggi_rust", 0.04, panels=[PN(0.05, 0.95, "isl2_p_hinggi", "isl_turmeric_ochre", "isl_hinggi_rust", 0.22)], fabric="cloth.weave.twill")
    p_hinggi_crimson = P("isl_hinggi_crimson", 0.04, fabric="cloth.weave.twill")
    p_royal_ikat = P("isl_hinggi_crimson", 0.04, panels=[PN(0.05, 0.95, "isl2_p_kautoa_ikat", "isl_mamuli_gold", "isl_hinggi_crimson", 0.20)], fabric="cloth.brocade.damask")
    p_turmeric = P("isl_turmeric_ochre", 0.05, fabric="cloth.linen.sea")
    p_tapa = P("isl_tapa_warm", 0.05, panels=[PN(0.05, 0.95, "isl2_p_tapa", "isl_hinggi_rust", "isl_tapa_warm", 0.24)], fabric="cloth.bark.tapa")
    p_kowhai = P("isl_taikoro_crimson", 0.04, panels=[PN(0.05, 0.95, "isl2_p_kowhaiwhai", "isl_ikat_ivory", "isl_taikoro_crimson", 0.22)], fabric="cloth.bark.tapa")
    p_mat_diam = P("isl_tapa_warm", 0.05, panels=[PN(0.05, 0.95, "isl2_p_mat_diamond", "isl_tortoise_dark", "isl_tapa_warm", 0.22)], fabric="straw.plaited")
    p_oracle_wht = P("isl_tapa_chalk", 0.03, bands=[B("bottom", 0.0, 0.22, "isl2_p_moon", "isl_reef_teal", "isl_tapa_chalk", 0.22)], fabric="cloth.bark.tapa")
    p_pandan = P("isl_pandan_straw", 0.05, fabric="straw.plaited")
    p_pandan_oil = P("isl_pandan_oiled", 0.05, fabric="straw.reed.plaited")
    p_coir = P("isl_coir_sennit", 0.05, fabric="armor.coir.tebutebu")
    p_rattan = P("isl_rattan_split", 0.04, fabric="armor.rattan.sennit")
    p_tortoise = P("isl_tortoise_dark", 0.03, fabric="armor.lamellar.horn")
    p_nacre = P("isl_nacre_pearl", 0.02, fabric="shell.nacre")
    p_abalone = P("isl_abalone_teal", 0.02, fabric="shell.nacre")
    p_gold = P("isl_mamuli_gold", 0.02, fabric="metal.gold")
    p_brass = P("isl_antique_brass", 0.03, fabric="metal.brass")
    p_valapo_iron = P("isl_valapo_iron", 0.03, fabric="metal.iron")
    p_char_hide = P("isl_char_hide", 0.05, fabric="leather.foundry.pigskin")
    p_shagreen = P("isl_shagreen_grey", 0.04, fabric="leather.shagreen.rayskin")
    p_reef_teal = P("isl_reef_teal", 0.04, fabric="cloth.linen.sea")
    p_kiln_clay = P("isl_kiln_terracotta", 0.04, fabric="ceramic.mask.porcelain")
    p_het_murex = P("isl_het_murex", 0.04, panels=[PN(0.05, 0.95, "isl2_p_pearl_mosaic", "isl_abalone_teal", "isl_het_murex", 0.24)], fabric="cloth.silk.shot")
    p_huk_tarp = P("isl_hukoa_tarp", 0.05, panels=[PN(0.05, 0.95, "isl2_p_hukoa_tapa", "isl_tapa_warm", "isl_hukoa_tarp", 0.25)], fabric="cloth.canvas.oiled")
    p_salv_tin = P("isl_salvage_tin", 0.04, fabric="metal.tin.patchwork")
    p_ark_plate = P("isl_ark_white", 0.03, fabric="armor.salvage.tread_plate")
    p_lanong = P("isl_hinggi_rust", 0.05, panels=[PN(0.05, 0.95, "isl2_p_lanong", "isl_turmeric_ochre", "isl_hinggi_rust", 0.22)], fabric="cloth.canvas.oiled")
    p_hooked_blk = P("isl_pirate_black", 0.04, panels=[PN(0.05, 0.95, "isl2_p_hooked_sun", "isl_mamuli_gold", "isl_pirate_black", 0.20)], fabric="cloth.wool.fulled")
    p_tar_hemp = P("isl_tar_hemp", 0.05, fabric="cloth.oilskin.tarred_seams")

    fn_kautoa_ikat = make_islander_pattern_pbr_fn("islander/kautoa-hinggi-ikat", rep_u=3.0, rep_v=2.0)
    fn_hinggi = make_islander_pattern_pbr_fn("islander/hinggi", rep_u=3.0, rep_v=2.0)
    fn_royal_songket = make_islander_pattern_pbr_fn("islander/kautoa-hinggi-ikat", rep_u=3.0, rep_v=2.2, gold_brocade=True)
    fn_shell_mint = make_islander_pattern_pbr_fn("nacre/shell-inlay", rep_u=3.5, rep_v=2.0, nacre_inlay=True)
    fn_tapa_kowhai = make_islander_pattern_pbr_fn("islander/kowhaiwhai", rep_u=3.0, rep_v=2.0)
    fn_taikoro_brocade = make_islander_pattern_pbr_fn("islander/kowhaiwhai", rep_u=3.0, rep_v=2.2, tint_hex="#9e1e24", tint_mix=0.26, gold_brocade=True)
    fn_mat_diamond = make_islander_pattern_pbr_fn("islander/mat-diamond", rep_u=3.2, rep_v=2.2)
    fn_storyboard = make_islander_pattern_pbr_fn("islander/storyboard", rep_u=2.6, rep_v=1.8)
    fn_moon_tapa = make_islander_pattern_pbr_fn("islander/medallion-moon", rep_u=2.8, rep_v=2.0, nacre_inlay=True)
    fn_ash_rain = make_islander_pattern_pbr_fn("islander/weave", rep_u=3.5, rep_v=2.5, tint_hex="#6b5e3c", tint_mix=0.35, ash_oiled=True)
    fn_smuggler = make_islander_pattern_pbr_fn("maritime/smuggler-cove-tapa", rep_u=2.8, rep_v=2.0, ash_oiled=True)
    fn_hukoa = make_islander_pattern_pbr_fn("islander/hukoa-tapa-bark", rep_u=2.8, rep_v=2.0)
    fn_lanong = make_islander_pattern_pbr_fn("maritime/lanong-patched-prize", rep_u=2.6, rep_v=2.0)
    fn_hooked_sun = make_islander_pattern_pbr_fn("pirates/hooked-sun-jack", rep_u=2.4, rep_v=1.8, gold_brocade=True)

    return [
        # --- 18 POSITIVE-SHARE CROWD TIERS (SUM == 1.000000) ---
        ("kau_fisher_diver", "0.105000", "Kautoan Pearl Diver & Oruwa Paddler (Wai-Kautoa)", {
            "slug": "kau_diver", "region": "kautoa",
            "hold": {"R": "Bite_IslanderPandanTaroParcel"},
            "head_style": "pandan_conical", "r_hat": 0.245, "p_head_main": p_hinggi_ind, "p_head_trim": p_pandan, "p_badge": p_nacre,
            "head_label": "Wai-Kautoa Woven Pandanus Sun-Hat & Nacre Shell Pin",
            "torso_style": "vest", "slv_end": "none", "with_shawl": False,
            "p_torso": p_tapa, "p_sleeve": p_tapa, "p_trim": p_hinggi_ind, "p_belt": p_coir, "p_baldric": p_coir,
            "torso_pbr_fn": fn_hinggi,
            "torso_label": "Beaten Tapa & Indigo Hinggi Pearl-Diver Wrap Vest",
            "p_glove_cuff": p_coir, "p_glove_hand": p_nacre,
            "gloves_label": "Braided Coconut-Coir & Shell-Lime Reef Dive Wrist-Cords",
            "legs_style": "sarong", "skirt_z_bot": core.KNEE + 0.03, "p_legs": p_hinggi_ind, "p_underlegs": p_tapa, "legs_pbr_fn": fn_hinggi,
            "legs_label": "Kautoan Indigo Hinggi Reef Maro Wrap",
            "p_feet": p_pandan, "sandals": True,
            "feet_label": "Plaited Pandan Coral-Reef Sandals",
            "back_style": "basket_creel", "p_back": p_pandan, "p_back_accent": p_nacre,
            "back_label": "Drained Coir-Mesh Pearl & Taro Harvest Creel",
        }),
        ("kau_salt_weaver", "0.070000", "NW Glasswort Soda-Burner & Indigo Hinggi Weaver", {
            "slug": "kau_weaver", "region": "kautoa",
            "hold": {"L": "isl_kautoa_shell_money_string"},
            "head_style": "sumba_katipa", "peak_h": 0.055, "with_mamuli": True, "p_head_main": p_hinggi_ind, "p_head_trim": p_hinggi_red, "p_badge": p_brass,
            "head_pbr_fn": fn_kautoa_ikat,
            "head_label": "Folded Sumba Katipa Indigo-Ikat Headcloth & Brass Mamuli",
            "torso_style": "tunic", "slv_end": "elbow",
            "p_torso": p_hinggi_ind, "p_sleeve": p_turmeric, "p_trim": p_hinggi_red, "p_shawl": p_turmeric, "p_belt": p_hinggi_red,
            "torso_pbr_fn": fn_kautoa_ikat,
            "torso_label": "Indigo Warp-Ikat Hinggi Weaver Tunic & Turmeric Stole",
            "p_glove_cuff": p_hinggi_ind, "p_glove_hand": p_turmeric,
            "gloves_label": "Morinda & Indigo Dye-Stained Shuttle Wrist-Wraps",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.08, "p_legs": p_hinggi_red, "p_underlegs": p_hinggi_ind, "legs_pbr_fn": fn_kautoa_ikat,
            "legs_label": "Pleated Kautoan Hinggi Ikat Lavalava Skirt",
            "p_feet": p_pandan, "sandals": True,
            "feet_label": "Soda-Pan Braided Pandan Weaver Sandals",
            "back_style": "basket_creel", "p_back": p_hinggi_ind, "p_back_accent": p_turmeric,
            "back_label": "Dorsal Indigo-Dyed Yarn Skein & Backstrap Loom Pack",
        }),
        ("kau_valapo_smith", "0.055000", "Valapo Drua & Outrigger Iron-Adze Builder", {
            "slug": "kau_shipwright", "region": "kautoa",
            "hold": {"R": "msh_isl_valapo_war_paddle"},
            "head_style": "shipwright_band", "p_head_main": p_coir, "p_head_trim": p_brass, "p_badge": p_brass,
            "head_label": "Knotted Coir & Brass-Studded Valapo Shipwright Brow-Band",
            "torso_style": "tunic", "slv_end": "elbow", "with_foundry_bib": True, "p_bib": p_shagreen,
            "p_torso": p_hinggi_ind, "p_sleeve": p_tapa, "p_trim": p_brass, "p_belt": p_valapo_iron, "p_baldric": p_coir,
            "torso_pbr_fn": fn_hinggi,
            "torso_label": "Rayskin-Bibbed Valapo Drua Shipwright Smock & Adze Belt",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_shagreen, "p_glove_hand": p_char_hide,
            "gloves_label": "Rayskin & Bronze-Splinted Ironwood Adze Bracers",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_shagreen, "p_legs": p_hinggi_ind, "legs_pbr_fn": fn_hinggi,
            "legs_label": "Heavy Indigo Hinggi & Rayskin Boatyard Kilt-Breeches",
            "p_feet": p_char_hide, "p_boot_shaft": p_coir, "sandals": False,
            "feet_label": "Thick-Soled Valapo Slipway Leather Work-Boots",
            "back_style": "rigging_coil", "p_back": p_coir, "p_back_accent": p_valapo_iron,
            "back_label": "Coiled Sennit Lashing-Cable & Caulking-Pitch Pack",
        }),
        ("kau_shell_factor", "0.070000", "Royal Shell-Mint Assessor & Izanitown Talent Broker", {
            "slug": "kau_factor", "region": "kautoa",
            "hold": {"L": "isl_kautoa_shell_money_string", "R": "Sip_IslanderCoconutKavaCup"},
            "head_style": "hinggi_turban", "p_head_main": p_royal_ikat, "p_head_trim": p_hinggi_ind, "p_badge": p_gold,
            "head_pbr_fn": fn_kautoa_ikat,
            "head_label": "Coiled Royal Hinggi Factor Turban & Mamuli Gold Pin",
            "torso_style": "tunic", "slv_end": "wrist", "with_kapkap": True,
            "p_torso": p_royal_ikat, "p_sleeve": p_hinggi_ind, "p_trim": p_nacre, "p_shawl": p_hinggi_ind,
            "p_baldric": p_nacre, "baldric_pbr_fn": fn_shell_mint, "p_belt": p_gold,
            "torso_pbr_fn": fn_kautoa_ikat,
            "torso_label": "Kautoa Hinggi Broker Coat & 20-Shell Nacre Talent Bandolier",
            "p_glove_cuff": p_nacre, "p_glove_hand": p_hinggi_ind,
            "gloves_label": "Mother-of-Pearl Inlaid Shell-Assessor Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.07, "p_legs": p_hinggi_ind, "p_underlegs": p_turmeric, "legs_pbr_fn": fn_kautoa_ikat,
            "legs_label": "Royal Shell-Mint Indigo & Gold-Selvedge Hinggi Sarong",
            "p_feet": p_gold, "sandals": True,
            "feet_label": "Gilt-Strapped Kautoan Court Broker Sandals",
            "back_style": "stick_chart", "p_back": p_tortoise, "p_back_accent": p_nacre,
            "back_label": "Carved Shell-Talent Assay Board & Tally Frame",
        }),
        ("kau_tebutebu_guard", "0.075000", "Royal Kautoan Coconut-Coir Cuirassier & Koa Warrior (MC-05)", {
            "slug": "kau_guard", "region": "kautoa",
            "hold": {"R": "msh_isl_tebutebu_sword", "L": "msh_isl_kapkap_shield"},
            "head_style": "tebutebu_crest_helm", "crest_h": 0.068, "p_head_main": p_coir, "p_head_trim": p_hinggi_red, "p_badge": p_nacre,
            "head_label": "Crested Coconut-Coir & Shark-Tooth Tebutebu War Helm",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "elbow", "with_pauldrons": True, "with_kapkap": True,
            "p_torso": p_coir, "p_sleeve": p_hinggi_red, "p_trim": p_rattan, "p_pauldron": p_coir, "p_belt": p_brass,
            "torso_label": "Knotted Coconut-Coir Tebutebu Cuirass & Kapkap Sternum Disc",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_coir, "p_glove_hand": p_shagreen,
            "gloves_label": "Sharkskin & Knotted-Coir Tebutebu Vambraces",
            "legs_style": "sarong", "with_tassets": True, "p_tasset": p_coir, "p_legs": p_hinggi_red, "p_underlegs": p_hinggi_ind, "legs_pbr_fn": fn_kautoa_ikat,
            "legs_label": "Layered Coir Tassets over Crimson Hinggi War-Kilt",
            "plate_greaves": True, "sandals": False, "p_feet": p_coir,
            "feet_label": "Knotted Coconut-Coir & Rattan Royal Koa Shin-Greaves",
            "back_style": "tebutebu_backshield", "p_back": p_coir, "p_back_accent": p_rattan,
            "back_label": "High-Necked Woven Coconut-Coir Dorsal Tebutebu Guard-Screen",
        }),
        ("shaman", "0.035000", "Kiln-Mask Bell-Shaman (Ash-Spirit Caller)", {
            "slug": "kau_shaman", "region": "kautoa", "beard": None,
            "hold": {"R": "isl_triton_conch_trumpet"},
            "head_style": "kiln_beehive_mask", "p_head_main": p_kiln_clay, "p_head_trim": p_oracle_wht, "p_badge": p_nacre,
            "head_label": "Fired Terracotta Beehive Kiln-Mask & Cowrie Spirit-Eyes",
            "torso_style": "tunic", "slv_end": "wrist", "with_kapkap": True,
            "p_torso": p_oracle_wht, "p_sleeve": p_tapa, "p_trim": p_brass, "p_shawl": p_hinggi_red, "p_baldric": p_brass, "p_belt": p_brass,
            "torso_pbr_fn": fn_tapa_kowhai,
            "torso_label": "Kowhaiwhai-Painted Tapa Ritual Mantle & Bronze Bell-Gorget",
            "p_glove_cuff": p_nacre, "p_glove_hand": p_tapa,
            "gloves_label": "Cowrie-Shell & Cast-Bronze Rattle Wristlets",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.06, "p_legs": p_hinggi_red, "p_underlegs": p_oracle_wht, "legs_pbr_fn": fn_tapa_kowhai,
            "legs_label": "Fringed Ceremonial Tapa & Madder-Hinggi Shaman Skirt",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Plaited Coir & Bronze-Anklet Ritual Sandals",
            "back_style": "spirit_chimes", "p_back": p_rattan, "p_back_accent": p_brass,
            "back_label": "Dorsal Bamboo & Cast-Bronze Ash-Spirit Chime Rack",
        }),
        ("kau_marapu_noble", "0.045000", "Uma Megalithic Patrician & Mamuli Ariki High Chief", {
            "slug": "kau_noble", "region": "kautoa",
            "hold": {"R": "Sip_IslanderCoconutKavaCup"},
            "head_style": "sumba_katipa", "peak_h": 0.082, "with_mamuli": True, "p_head_main": p_royal_ikat, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_pbr_fn": fn_royal_songket,
            "head_label": "Peaked Sumba Gold-Songket Katipa & Twin 24k Mamuli Pendants",
            "torso_style": "tunic", "slv_end": "wrist", "with_kapkap": True, "royal_kapkap": True,
            "p_torso": p_royal_ikat, "p_sleeve": p_hinggi_ind, "p_trim": p_gold, "p_shawl": p_royal_ikat, "p_baldric": p_gold, "p_belt": p_gold,
            "torso_pbr_fn": fn_royal_songket, "shawl_pbr_fn": fn_royal_songket,
            "torso_label": "Uma Patrician Crimson-and-Gold Hinggi Robe & Mamuli Pectoral",
            "p_glove_cuff": p_gold, "p_glove_hand": p_hinggi_ind,
            "gloves_label": "Beaten 24k Mamuli-Gold Patrician Bangle Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.07, "p_legs": p_royal_ikat, "p_underlegs": p_hinggi_ind, "legs_pbr_fn": fn_royal_songket,
            "legs_label": "Ankle-Length Ceremonial Sumba Gold-Ikat Hinggi",
            "p_feet": p_gold, "sandals": True,
            "feet_label": "Gold-Embossed Uma Patrician Court Sandals",
            "back_style": "cape", "cape_hem": core.KNEE - 0.04, "p_back": p_royal_ikat, "back_pbr_fn": fn_royal_songket,
            "back_label": "Sweeping Madder-and-Gold Kautoan Hinggi Patrician Cape",
        }),
        ("west_rumah_planter", "0.080000", "Hikau Horned-Roof Clove Planter & Stilt Weaver", {
            "slug": "west_planter", "region": "west_isles",
            "hold": {"R": "Bite_IslanderPandanTaroParcel"},
            "head_style": "minang_tengkuluk", "horn_span": 0.125, "horn_lift": 0.075, "p_head_main": p_tapa, "p_head_trim": p_kowhai, "p_badge": p_nacre,
            "head_pbr_fn": fn_mat_diamond,
            "head_label": "Hikau Two-Pointed Tengkuluk Horned Barkcloth Headdress",
            "torso_style": "tunic", "slv_end": "wrist",
            "p_torso": p_tapa, "p_sleeve": p_mat_diam, "p_trim": p_kowhai, "p_shawl": p_kowhai, "p_belt": p_rattan,
            "torso_pbr_fn": fn_mat_diamond,
            "torso_label": "Beaten Tapa & Diamond-Mat Hikau Baju Jacket",
            "p_glove_cuff": p_rattan, "p_glove_hand": p_tapa,
            "gloves_label": "Split-Rattan Clove & Sago Harvest Wrist-Wraps",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.08, "p_legs": p_mat_diam, "p_underlegs": p_tapa, "legs_pbr_fn": fn_mat_diamond,
            "legs_label": "Patterned Diamond-Weave & Tapa Hikau Sarong",
            "p_feet": p_rattan, "sandals": True,
            "feet_label": "Split-Rattan Stilt-Rumah Planter Sandals",
            "back_style": "basket_creel", "p_back": p_rattan, "p_back_accent": p_kowhai,
            "back_label": "Woven Rattan Clove-Bud & Sago-Pith Pannier",
        }),
        ("west_master_carver", "0.055000", "Kautono Proa Mariner & Wave Stick-Chart Navigator", {
            "slug": "west_carver", "region": "west_isles",
            "hold": {"L": "isl_hikau_wave_stick_chart"},
            "head_style": "proa_moon_cap", "with_brim": False, "p_head_main": p_reef_teal, "p_head_trim": p_tapa, "p_badge": p_nacre,
            "head_pbr_fn": fn_storyboard,
            "head_label": "Kowhaiwhai Barkcloth Proa Cap & White Island-Moon Badge",
            "torso_style": "vest", "slv_end": "elbow", "with_shawl": True,
            "p_torso": p_reef_teal, "p_sleeve": p_tapa, "p_trim": p_tapa, "p_shawl": p_tapa, "p_baldric": p_nacre, "p_belt": p_coir,
            "torso_pbr_fn": fn_storyboard,
            "torso_label": "Oiled Storyboard-Paneled Navigator Vest & Cowrie Baldric",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_coir,
            "gloves_label": "Stingray-Hide Outrigger Sheet & Carving Cuffs",
            "legs_style": "trousers", "bag": 0.014, "p_legs": p_tapa, "legs_pbr_fn": fn_tapa_kowhai,
            "legs_label": "Salt-Bleached Tapa & Sea-Linen Proa Breeches",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Braided Sennit Outrigger-Beam Mariner Sandals",
            "back_style": "stick_chart", "p_back": p_rattan, "p_back_accent": p_nacre,
            "back_label": "Dorsal Lashed-Rattan Swell Stick-Chart & Plummet Frame",
        }),
        ("west_korakora_marine", "0.065000", "Kora-Kora Galley Marine & Pencak Bladesman", {
            "slug": "west_marine", "region": "west_isles",
            "hold": {"R": "msh_isl_shark_knuckle_trident", "L": "msh_isl_kapkap_shield"},
            "head_style": "korakora_morion", "p_head_main": p_tortoise, "p_head_trim": p_rattan, "p_badge": p_nacre,
            "head_label": "Hawksbill Tortoiseshell & Rattan-Comb Kora-Kora War Morion",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "elbow", "with_pauldrons": True, "with_kapkap": True,
            "p_torso": p_rattan, "p_sleeve": p_kowhai, "p_trim": p_tortoise, "p_pauldron": p_tortoise, "p_belt": p_coir,
            "torso_label": "Laced Rattan-and-Tortoiseshell Sennit Corselet",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_tortoise, "p_glove_hand": p_shagreen,
            "gloves_label": "Tortoiseshell-Splinted Pencak Forearm Bracers",
            "legs_style": "sarong", "with_tassets": True, "p_tasset": p_rattan, "p_legs": p_kowhai, "p_underlegs": p_tapa, "legs_pbr_fn": fn_tapa_kowhai,
            "legs_label": "Crimson Kowhaiwhai Marine Kilt & Laced Rattan Tassets",
            "plate_greaves": True, "sandals": False, "p_feet": p_rattan,
            "feet_label": "Split-Rattan & Sharkskin Outrigger Boarding Greaves",
            "back_style": "quiver", "p_back": p_tortoise, "p_back_accent": p_rattan,
            "back_label": "Dorsal Barbed Trident-Dart Quiver & Boarding Line",
        }),
        ("west_moon_oracle", "0.035000", "Marae White-Moon Tapa Medium & Spirit-Caller", {
            "slug": "west_oracle", "region": "west_isles",
            "hold": {"R": "isl_triton_conch_trumpet"},
            "head_style": "marae_moon_halo", "p_head_main": p_oracle_wht, "p_head_trim": p_reef_teal, "p_badge": p_nacre,
            "head_label": "Bleached Marae Tapa & Mother-of-Pearl Crescent Halo Crown",
            "torso_style": "tunic", "slv_end": "wrist", "with_kapkap": True,
            "p_torso": p_oracle_wht, "p_sleeve": p_oracle_wht, "p_trim": p_nacre, "p_shawl": p_reef_teal, "p_baldric": p_nacre, "p_belt": p_nacre,
            "torso_pbr_fn": fn_moon_tapa,
            "torso_label": "Chalk-White & Lagoon-Teal Medallion-Moon Oracle Vestment",
            "p_glove_cuff": p_nacre, "p_glove_hand": p_oracle_wht,
            "gloves_label": "Iridescent Nacre Cowrie-Strand Spirit-Caller Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.06, "p_legs": p_oracle_wht, "p_underlegs": p_reef_teal, "legs_pbr_fn": fn_moon_tapa,
            "legs_label": "Tiered Bleached White-Moon Tapa Marae Skirt",
            "p_feet": p_nacre, "sandals": True,
            "feet_label": "Mother-of-Pearl Strapped Sacred Marae Sandals",
            "back_style": "cape", "cape_hem": core.KNEE - 0.02, "p_back": p_oracle_wht, "back_pbr_fn": fn_moon_tapa,
            "back_label": "Streaming White-Moon Tapa & Lagoon-Teal Oracle Mantle",
        }),
        ("het_exile_envoy", "0.035000", "Exiled Kingdom of Hetanini Datu Chief & Ys Courtier", {
            "slug": "het_envoy", "region": "hetanini",
            "hold": {"R": "Sip_IslanderCoconutKavaCup"},
            "head_style": "hetanini_abalone_coronet", "p_head_main": p_het_murex, "p_head_trim": p_gold, "p_badge": p_abalone,
            "head_label": "Hetānini Murex-Violet & Ys Abalone-Nacre Court Coronet",
            "torso_style": "tunic", "slv_end": "wrist", "with_kapkap": True, "royal_kapkap": True,
            "p_torso": p_het_murex, "p_sleeve": p_royal_ikat, "p_trim": p_abalone, "p_shawl": p_abalone, "p_baldric": p_gold, "p_belt": p_gold,
            "torso_pbr_fn": fn_royal_songket,
            "torso_label": "Exiled Hetānini Murex-Silk & Hinggi-Brocade Datu Surcoat",
            "p_glove_cuff": p_abalone, "p_glove_hand": p_het_murex,
            "gloves_label": "Ys Abalone-Mosaic & Gold Filigree Envoy Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.07, "p_legs": p_het_murex, "p_underlegs": p_royal_ikat, "legs_pbr_fn": fn_kautoa_ikat,
            "legs_label": "Pleated Murex-Purple & Hetānini Hinggi Court Sarong",
            "p_feet": p_het_murex, "p_boot_shaft": p_abalone, "sandals": False,
            "feet_label": "Abalone-Buckled Exiled Courtier Shoes",
            "back_style": "cape", "cape_hem": core.KNEE, "p_back": p_het_murex,
            "back_label": "Murex-Violet & Hinggi-Bordered Hetānini Envoy Mantle",
        }),
        ("het_shore_guerrilla", "0.035000", "SW Throne Hetanini Shore Guerrilla & Ranj Runner", {
            "slug": "het_guerrilla", "region": "hetanini", "beard": None,
            "hold": {"L": "msh_isl_stingray_longbow"},
            "head_style": "guerrilla_ash_hood", "p_head_main": p_char_hide, "p_head_trim": p_hinggi_red,
            "head_label": "Lava-Ash Camouflaged Smuggler-Tapa Hood & Breather Veil",
            "torso_style": "vest", "slv_end": "elbow", "with_pauldrons": True, "p_pauldron": p_shagreen,
            "p_torso": p_shagreen, "p_sleeve": p_char_hide, "p_trim": p_hinggi_red, "p_shawl": p_pandan_oil, "p_baldric": p_coir, "p_belt": p_char_hide,
            "torso_pbr_fn": fn_smuggler,
            "torso_label": "Oiled Stingray-Shagreen & Tapa SW-Throne Ambush Harness",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_shagreen, "p_glove_hand": p_char_hide,
            "gloves_label": "Stingray-Shagreen Longbow Draw-Guard Bracers",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_shagreen, "p_legs": p_char_hide, "legs_pbr_fn": fn_smuggler,
            "legs_label": "Basalt-Ash Dyed Shore-Guerrilla Breeches",
            "p_feet": p_char_hide, "p_boot_shaft": p_shagreen, "sandals": False,
            "feet_label": "Silent Oiled-Leather Lava-Reef Guerrilla Boots",
            "back_style": "quiver", "p_back": p_rattan, "p_back_accent": p_hinggi_red,
            "back_label": "Bamboo Poison-Arrow Quiver & Covert Ranj-Gourd Pack",
        }),
        ("huk_salvage_wright", "0.055000", "Hook Hukoa Freighter-Stack Boatwright & Tin-Tarp Rigger", {
            "slug": "huk_wright", "region": "hukoa_hook",
            "hold": {"R": "Bite_IslanderPandanTaroParcel"},
            "head_style": "hukoa_salvage_cap", "with_brim": True, "brim_w": 0.048, "p_head_main": p_huk_tarp, "p_head_trim": p_salv_tin, "p_badge": p_nacre,
            "head_pbr_fn": fn_hukoa,
            "head_label": "Riveted Salvage-Tin & Blue Poly-Tarp Hukoa Rigger Cap",
            "torso_style": "tunic", "slv_end": "elbow", "with_pauldrons": True, "p_pauldron": p_salv_tin, "with_foundry_bib": True, "p_bib": p_tar_hemp,
            "p_torso": p_huk_tarp, "p_sleeve": p_tapa, "p_trim": p_salv_tin, "p_belt": p_tar_hemp, "p_baldric": p_coir,
            "torso_pbr_fn": fn_hukoa,
            "torso_label": "Hook Poly-Tarp & Hukoa-Tapa Salvage Stevedore Jerkin",
            "p_glove_cuff": p_salv_tin, "p_glove_hand": p_tar_hemp,
            "gloves_label": "Heavy Pitch-Stained Freighter-Hull Rigger Gloves",
            "legs_style": "trousers", "bag": 0.016, "p_legs": p_tar_hemp, "legs_pbr_fn": fn_hukoa,
            "legs_label": "Tarred-Hemp & Patched Tapa Hook Dockyard Slops",
            "p_feet": p_salv_tin, "p_boot_shaft": p_tar_hemp, "sandals": False,
            "feet_label": "Tin-Capped Freighter-Deck Salvage Boots",
            "back_style": "rigging_coil", "p_back": p_tar_hemp, "p_back_accent": p_salv_tin,
            "back_label": "Salvaged Winch-Cable Hank & Hull-Caulking Iron Pack",
        }),
        ("lan_sweep_raider", "0.055000", "Noah's Regret Lanong Sweep-Corsair", {
            "slug": "lan_raider", "region": "lanong_pirate",
            "hold": {"R": "msh_isl_valapo_war_paddle"},
            "head_style": "lanong_bandana", "p_head_main": p_lanong, "p_head_trim": p_hinggi_crimson, "p_badge": p_gold,
            "head_pbr_fn": fn_lanong,
            "head_label": "Ruephus-Blood & Patched-Prize Lanong Corsair Bandana",
            "torso_style": "vest", "slv_end": "elbow", "with_pauldrons": True, "p_pauldron": p_ark_plate,
            "p_torso": p_lanong, "p_sleeve": p_tapa, "p_trim": p_ark_plate, "p_shawl": p_coir, "p_baldric": p_coir, "p_belt": p_brass,
            "torso_pbr_fn": fn_lanong,
            "torso_label": "Salvaged Ark-Hull Pauldron & Patched-Prize Corsair Vest",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_shagreen, "p_glove_hand": p_coir,
            "gloves_label": "Brass-Studded Rayskin Sweep-Oar & Boarding Bracers",
            "legs_style": "trousers", "bag": 0.018, "p_legs": p_lanong, "legs_pbr_fn": fn_lanong,
            "legs_label": "Striped Abaca & Patched-Prize Corsair Deck Slops",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Braided Coir & Leather Catamaran Boarding Sandals",
            "back_style": "rigging_coil", "p_back": p_coir, "p_back_accent": p_valapo_iron,
            "back_label": "Dorsal Iron Boarding-Grapnel & Sweep-Lashing Coil",
        }),
        ("lan_hooked_captain", "0.030000", "Hooked-Sun Freebooter Quartermaster (Noah's Regret)", {
            "slug": "lan_captain", "region": "lanong_pirate",
            "hold": {"R": "msh_izani_gladius", "L": "msh_izani_legion_parma"},
            "head_style": "hooked_sun_cocked_hat", "brim_w": 0.076, "p_head_main": p_hooked_blk, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_pbr_fn": fn_hooked_sun,
            "head_label": "Hooked-Sun Black-and-Gold Freebooter Cocked Hat",
            "torso_style": "cuirass", "cuirass_style": "plate", "slv_end": "wrist", "with_pauldrons": True,
            "p_torso": p_hooked_blk, "p_sleeve": p_hinggi_crimson, "p_trim": p_gold, "p_pauldron": p_ark_plate, "p_belt": p_gold,
            "torso_pbr_fn": fn_hooked_sun,
            "torso_label": "Hooked-Sun Brocade & Salvaged Ark-Plate Quartermaster Jack",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_brass, "p_glove_hand": p_hooked_blk,
            "gloves_label": "Brass-Cuffed Freebooter Dueling Gauntlets",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_ark_plate, "p_legs": p_hooked_blk,
            "legs_label": "Gold-Piped Freebooter Breeches & Salvaged Ark Tassets",
            "p_feet": p_hooked_blk, "p_boot_shaft": p_char_hide, "sandals": False,
            "feet_label": "Bucket-Cuffed Noah's Regret Sea-Captain Boots",
            "back_style": "cape", "cape_hem": core.KNEE, "p_back": p_hooked_blk, "back_pbr_fn": fn_hooked_sun,
            "back_label": "Sweeping Black-and-Gold Hooked-Sun Quartermaster Cape",
        }),
        # --- NET-NEW CROWD TIER #20 (`valapo_charcoal_ironwright`) ---
        ("valapo_charcoal_ironwright", "0.050000", "Valapo Twin-Bellows Bloomery Charcoal Ironwright", {
            "slug": "valapo_ironwright", "region": "kautoa",
            "hold": {"R": "isl_valapo_bloomery_tongs"},
            "head_style": "bloomery_goggles", "p_head_main": p_coir, "p_head_trim": p_valapo_iron, "p_lens": P("isl_slag_amber", 0.02, fabric="glass.moonglass.leaded"),
            "head_label": "Sennit Sweat-Band & Forged Valapo Iron Mica Slag-Goggles",
            "torso_style": "tunic", "slv_end": "elbow", "with_foundry_bib": True, "p_bib": p_char_hide, "with_pauldrons": True, "p_pauldron": p_valapo_iron,
            "p_torso": p_hinggi_ind, "p_sleeve": p_char_hide, "p_trim": p_valapo_iron, "p_shawl": p_char_hide, "p_belt": p_valapo_iron, "p_baldric": p_char_hide,
            "torso_pbr_fn": fn_kautoa_ikat,
            "torso_label": "Heat-Charred Hide Bloomery Apron over Valapo Indigo Hinggi",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_valapo_iron, "p_glove_hand": p_char_hide,
            "gloves_label": "Heavy Forged-Iron & Fireclay-Leather Bloomery Wrist-Bracers",
            "legs_style": "sarong", "with_tassets": True, "p_tasset": p_char_hide, "p_legs": p_hinggi_ind, "p_underlegs": p_char_hide, "legs_pbr_fn": fn_kautoa_ikat,
            "legs_label": "Indigo Kautoan Hinggi Kilt & Charred-Hide Spark Tassets",
            "p_feet": p_valapo_iron, "p_boot_shaft": p_char_hide, "sandals": False,
            "feet_label": "Iron-Shod Charcoal-Slag Bloomery Forge Boots",
            "back_style": "twin_bellows", "p_back": p_rattan, "p_back_accent": p_valapo_iron,
            "back_label": "Valapo Twin-Cylinder Bamboo & Iron-Tuyere Bloomery Bellows",
        }),
        # --- NET-NEW CROWD TIER #21 (`tauranga_free_rumah_warden`) ---
        ("tauranga_free_rumah_warden", "0.050000", "Tauranga Free South-Throne Highland Rumah Warden (S5)", {
            "slug": "tauranga_warden", "region": "west_isles",
            "hold": {"R": "msh_isl_shark_knuckle_trident", "L": "msh_isl_kapkap_shield"},
            "head_style": "buffalo_horn_cap", "p_head_main": p_rattan, "p_head_trim": p_kowhai, "p_badge": p_nacre,
            "head_label": "Horned Water-Buffalo Crest War Cap & White Hikau Moon-Plate",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "with_pauldrons": True, "with_kapkap": True,
            "p_torso": p_coir, "p_sleeve": p_kowhai, "p_trim": p_rattan, "p_pauldron": p_rattan, "p_belt": p_tortoise,
            "torso_label": "Laced Sennit-and-Rattan Laminar Highland Rumah Corselet",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_rattan, "p_glove_hand": p_tortoise,
            "gloves_label": "Rattan & Buffalo-Horn Splinted Highland Warden Vambraces",
            "legs_style": "sarong", "with_tassets": True, "p_tasset": p_coir, "p_legs": p_tapa, "p_underlegs": p_kowhai, "legs_pbr_fn": fn_tapa_kowhai,
            "legs_label": "Beaten Tapa & Kowhaiwhai Highland Kilt w/ Sennit Tassets",
            "plate_greaves": True, "sandals": False, "p_feet": p_rattan,
            "feet_label": "Laced Bark-and-Sennit South-Throne Scree Greave-Boots",
            "back_style": "cape", "cape_hem": core.KNEE - 0.03, "p_back": p_pandan_oil, "back_pbr_fn": fn_ash_rain,
            "back_label": "Tiered Oiled-Pandan South-Throne Volcanic-Ash Rain-Cloak",
        }),

        # --- 4 ZERO-SHARE NAMED RULERS & SOVEREIGN HEROES (`0.0` STRICTLY AT END!) ---
        ("isl_hero_ariki", "0.0", "Ariki Nui of the Twin Drua (King of Kautoa)", {
            "slug": "hero_ariki", "region": "kautoa", "type": "important_npc", "char_type": "important_npc",
            "hold": {"R": "msh_isl_tebutebu_sword", "L": "msh_isl_kapkap_shield"},
            "head_style": "tebutebu_crest_helm", "crest_h": 0.088, "royal_rays": True,
            "p_head_main": p_coir, "p_head_trim": p_gold, "p_badge": P("isl_coral_red", 0.03, fabric="plumage.feathers.raptor"),
            "head_label": "Ariki Nui 24k Solar-Ray & Red-Tropicbird Tebutebu Crown-Helm",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "elbow", "with_pauldrons": True, "with_kapkap": True, "royal_kapkap": True,
            "p_torso": p_royal_ikat, "p_sleeve": p_hinggi_ind, "p_trim": p_gold, "p_pauldron": p_gold, "p_belt": p_gold,
            "torso_pbr_fn": fn_royal_songket,
            "torso_label": "Golden Plaque-Inlaid Tebutebu & Royal Hinggi Sovereign Cuirass",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_gold, "p_glove_hand": p_shagreen,
            "gloves_label": "Chased 24k Mamuli-Gold & Rayskin Royal Vambraces",
            "legs_style": "sarong", "with_tassets": True, "p_tasset": p_gold, "skirt_z_bot": core.ANKLE + 0.08,
            "p_legs": p_royal_ikat, "p_underlegs": p_hinggi_ind, "legs_pbr_fn": fn_royal_songket,
            "legs_label": "Royal Crimson-Indigo-Gold Kautoan Hinggi Lavalava & Tassets",
            "plate_greaves": True, "sandals": False, "p_feet": p_gold,
            "feet_label": "Gold-Chased Coir & Nacre-Inlaid Ariki Nui Greaves",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.12, "p_back": P("isl_coral_red", 0.04, fabric="plumage.feathers.raptor"), "back_pbr_fn": fn_royal_songket,
            "back_label": "Sovereign Red-Tropicbird & Golden-Crescent Feather Cloak",
        }),
        ("lan_hero_admiral", "0.0", "Hooked-Sun Catamaran Admiral (Noah's Regret)", {
            "slug": "hero_admiral", "region": "lanong_pirate", "type": "important_npc", "char_type": "important_npc",
            "hold": {"R": "msh_isl_tebutebu_sword", "L": "msh_isl_kapkap_shield"},
            "head_style": "hooked_sun_cocked_hat", "brim_w": 0.084, "admiral_plume": True,
            "p_head_main": p_hooked_blk, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_pbr_fn": fn_hooked_sun,
            "head_label": "Plumed Black-and-24k-Gold Hooked-Sun Catamaran Admiral Bicorne",
            "torso_style": "cuirass", "cuirass_style": "plate", "slv_end": "wrist", "with_pauldrons": True,
            "p_torso": p_ark_plate, "p_sleeve": p_hooked_blk, "p_trim": p_gold, "p_pauldron": p_gold, "p_belt": p_gold,
            "torso_pbr_fn": fn_hooked_sun,
            "torso_label": "Gleaming Salvaged Ark-Hull & Gold Hooked-Sun Admiral Cuirass",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_gold, "p_glove_hand": p_hooked_blk,
            "gloves_label": "Articulated Gilt-Brass & Shagreen Catamaran Admiral Gauntlets",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_gold, "p_legs": p_hooked_blk, "legs_pbr_fn": fn_hooked_sun,
            "legs_label": "Gold-Laced Hooked-Sun Admiral Breeches & Ark-Plate Tassets",
            "plate_greaves": True, "sandals": False, "p_feet": p_ark_plate,
            "feet_label": "Gilded Salvage-Plate & Sea-Leather Admiral Sabaton-Boots",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.14, "p_back": p_hooked_blk, "back_pbr_fn": fn_hooked_sun,
            "back_label": "Crimson-Lined Sovereign Hooked-Sun Catamaran Admiral Mantle",
        }),
        # Tier 19 (`heri_exile_king`) uses dedicated sculptural builder `build_heri_v2_for_sex`!
        ("heri_exile_king", "0.0", "Heri · Exile King of Hetānini", {
            "slug": "heri", "region": "hetanini", "bespoke_heri": True,
        }),
        # --- NET-NEW HERO TIER #22 (`hero_taikoro_rumah_matriarch`) ---
        ("hero_taikoro_rumah_matriarch", "0.0", "Sovereign Matriarch of Western Taikoro Great Horned Rumah", {
            "slug": "hero_taikoro_matriarch", "region": "west_isles", "type": "important_npc", "char_type": "important_npc",
            "hold": {"L": "isl_hikau_wave_stick_chart", "R": "isl_triton_conch_trumpet"},
            "head_style": "minang_tengkuluk", "horn_span": 0.165, "horn_lift": 0.118, "royal_pendants": True,
            "p_head_main": p_kowhai, "p_head_trim": p_gold, "p_badge": p_nacre,
            "head_pbr_fn": fn_taikoro_brocade,
            "head_label": "Taikoro Gilded Two-Horn Minang Ceremonial Crown & Nacre Pendants",
            "torso_style": "tunic", "slv_end": "wrist", "slv_ease": 0.020,
            "with_shawl": True, "shawl_w": 0.122, "shawl_drop": 0.098,
            "with_kapkap": True, "royal_kapkap": True,
            "p_torso": p_kowhai, "p_sleeve": p_tapa, "p_trim": p_gold, "p_shawl": p_royal_ikat,
            "p_baldric": p_gold, "p_belt": p_gold,
            "torso_pbr_fn": fn_taikoro_brocade, "shawl_pbr_fn": fn_royal_songket,
            "torso_label": "Crimson-and-Tapa Gold-Songket Shoulder-Stole & Royal Nacre Kapkap Gown",
            "p_glove_cuff": p_gold, "p_glove_hand": p_nacre,
            "gloves_label": "Chased 24k Gold & Mother-of-Pearl Matriarch Bangle Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.05, "with_tassets": True, "p_tasset": p_gold,
            "p_legs": p_kowhai, "p_underlegs": p_tapa, "legs_pbr_fn": fn_taikoro_brocade,
            "legs_label": "Floor-Sweeping Taikoro Crimson-Gold-and-Tapa Songket Wrap-Skirt",
            "p_feet": p_gold, "sandals": True,
            "feet_label": "Gilded Mother-of-Pearl Inlaid Great-Rumah Ceremonial Sandals",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.12, "p_back": p_kowhai, "back_pbr_fn": fn_taikoro_brocade,
            "back_label": "Sovereign Taikoro Horned-Rumah Crimson-and-Gold Brocade Mantle",
        }),
    ]


# ===========================================================================================================
# 6. PARALLEL SHARD WORKERS, R1 PROP-HAND AUTO-ALIGNMENT, & STAGE MERGE HELPER
# ===========================================================================================================
SHARD_RANGES: Dict[str, Tuple[str, str, int, int]] = {
    "isl2_m_0": ("mpfb_male", "m", 0, 6),
    "isl2_m_1": ("mpfb_male", "m", 6, 12),
    "isl2_m_2": ("mpfb_male", "m", 12, 17),
    "isl2_m_3": ("mpfb_male", "m", 17, 22),
    "isl2_f_0": ("mpfb_female", "f", 0, 6),
    "isl2_f_1": ("mpfb_female", "f", 6, 12),
    "isl2_f_2": ("mpfb_female", "f", 12, 17),
    "isl2_f_3": ("mpfb_female", "f", 17, 22),
}


def _run_isl2_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    body_id, sex_ch, i0, i1 = SHARD_RANGES[shard_id]
    set_body(body_id)
    specs = get_islanders_22_specs()[i0:i1]
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}
    with islander_pbr_scope():
        for tid, _, _, sp in specs:
            if sp.get("bespoke_heri"):
                its, outf = build_heri_v2_for_sex(sex_ch)
            else:
                its, outf = build_islander_6slot_tier(sex_ch, tid, sp)
            items_out.extend(its)
            outfits_out[tid] = outf
    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def discover_prop_hands() -> Dict[str, str]:
    """Load known prop `hand` ('R' or 'L') from `props.json`, `godot_native_props.json`, and any R1 staged manifests."""
    hands: Dict[str, str] = {
        # Fallback defaults for R1's newly built Islander/Throne/Zeijani/Andaru props if R1 hasn't flushed yet
        "isl_hikau_wave_stick_chart":     "L",
        "isl_kautoa_shell_money_string":  "L",
        "isl_triton_conch_trumpet":       "R",
        "isl_valapo_bloomery_tongs":      "R",
        "Sip_IslanderCoconutKavaCup":     "R",
        "Bite_IslanderPandanTaroParcel":  "R",
        "tk_ranj_resin_spile_knife":      "R",
        "tk_windward_gold_batea_pan":     "L",
        "Sip_ThroneSpicedRanjGourd":      "R",
        "zj_bronze_skylight_mirror":      "L",
        "zj_co2_canary_wicker_cage":      "L",
        "Sip_ZeijaniAlecapGlassGoblet":   "R",
        "Bite_ZeijaniAshrootFungiSkewer": "R",
        "and_brimstone_gag_cake_pot":     "L",
        "and_blue_ink_hide_scroll":       "L",
    }
    for jf in (GODOT_CHAR_DIR / "props.json", GODOT_CHAR_DIR / "godot_native_props.json"):
        if jf.is_file():
            for p in json.loads(jf.read_text(encoding="utf-8")).get("props", []):
                if p.get("id") and p.get("hand"):
                    hands[str(p["id"])] = str(p["hand"])
    for r1_cand in list(HERE.glob("*r1*.json")) + list((HERE / "out").glob("*_manifest.json")):
        try:
            doc = json.loads(r1_cand.read_text(encoding="utf-8"))
            for p in doc.get("props", []):
                if isinstance(p, dict) and p.get("id") and p.get("hand"):
                    hands[str(p["id"])] = str(p["hand"])
        except Exception:
            pass
    return hands


def normalize_outfit_holds(outfit: Dict[str, Any], prop_hands: Dict[str, str]) -> None:
    """Ensure every prop in `outfit['hold']` sits on its exact `prop_hands[pid]` ('R' vs 'L') without collisions."""
    hold = outfit.get("hold")
    if not isinstance(hold, dict) or not hold:
        return
    clean_hold: Dict[str, Any] = {}
    for hk in ("R", "L"):
        pid = hold.get(hk)
        if not pid:
            continue
        true_h = prop_hands.get(pid, hk)
        if true_h not in clean_hold:
            clean_hold[true_h] = pid
    if "L" in clean_hold and "bow" in clean_hold["L"]:
        clean_hold.pop("R", None)
    outfit["hold"] = clean_hold


def build_islanders_people_dict(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    gnp = json.loads((GODOT_CHAR_DIR / "godot_native_peoples.json").read_text(encoding="utf-8"))
    base_isl = copy.deepcopy(next(p for p in gnp["peoples"] if p["id"] == "islanders"))
    prop_hands = discover_prop_hands()

    specs = get_islanders_22_specs()
    our_ids = {t[0] for t in specs}

    # Preserve standalone hero patches (`npc_matu_smuggler_chief`, `npc_jona_battered_isle_leader`) untouched!
    extra_zero_tiers: List[List[Any]] = []
    for tid, w in base_isl.get("tiers", []):
        if str(tid) not in our_ids and float(w) == 0.0:
            extra_zero_tiers.append([str(tid), 0.0])

    tiers_list: List[List[Any]] = [[tid, float(Decimal(w_str))] for tid, w_str, _, _ in specs] + extra_zero_tiers
    pos_shares = [Decimal(w_str) for _, w_str, _, _ in specs if Decimal(w_str) > 0]
    assert sum(pos_shares) == Decimal("1.000000"), f"Positive shares sum to {sum(pos_shares)} != 1.000000!"

    tier_labels = dict(base_isl.get("tier_labels", {}))
    for tid, _, lbl, _ in specs:
        tier_labels[tid] = lbl

    m_full = dict(base_isl["outfits"]["male"])
    f_full = dict(base_isl["outfits"]["female"])
    for tid in our_ids:
        normalize_outfit_holds(m_outfits[tid], prop_hands)
        normalize_outfit_holds(f_outfits[tid], prop_hands)
        m_full[tid] = m_outfits[tid]
        f_full[tid] = f_outfits[tid]

    base_isl["godot_native"] = True
    base_isl["note"] = (
        "Austronesian-Polynesian & Sumba maritime peoples of the southern Ring Sea (1.93-2.0 atm; LORE.md §6.2, §6.12, §6.17, §9): "
        "Eastern Sikau / Kautoan royal shell-mint kingdoms (Sumba hinggi ikat, katipa headcloths, mamuli gold, coconut-coir tebutebu "
        "cuirassiers, beehive kiln-shamans & Valapo twin-bellows charcoal ironwrights), Western Hikau horned-rumah chiefdoms (Taikoro "
        "Great Horned Rumah matriarchs, Tauranga S5 free highland Rumah wardens, beaten tapa, sennit corselets & wave stick-charts), "
        "exiled Hetānini King Heri & shore guerrillas, Hook Hukoa salvage boatwrights, and Noah's Regret Hooked-Sun Lanong freebooters "
        "(22 full v2 1K PBR M+F tiers = 264 `isl2_*` pieces + standalone hero overlays)."
    )
    base_isl["tiers"] = tiers_list
    base_isl["tier_labels"] = tier_labels
    base_isl["outfits"] = {"male": m_full, "female": f_full}
    return base_isl


def verify_compiled_batch(items: Sequence[Dict[str, Any]], expected_count: int, expected_prefix: str) -> None:
    assert len(items) == expected_count, f"Expected {expected_count} items, got {len(items)}!"
    for it in items:
        gid = it["id"]
        assert gid.startswith(expected_prefix), f"Bad prefix on {gid} (expected {expected_prefix})"
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.is_file() and gp.stat().st_size > 4096, f"Missing/empty GLB: {gp}"
        assert gsh.is_file() and gsh.stat().st_size > 64, f"Missing/empty gshapes: {gsh}"
        j, b = glbio.read_glb(gp.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        assert "TEXCOORD_1" in at and "TANGENT" in at and "_VIDX" not in at, f"Attr check failed on {gid}: {list(at.keys())}"
        imgs = {str(im.get("name", "")): im for im in j.get("images", [])}
        alb_im = imgs.get(f"{gid}_albedo")
        orm_im = imgs.get(f"{gid}_orm")
        nrm_im = imgs.get(f"{gid}_normal")
        assert alb_im and orm_im and nrm_im, f"Missing PBR textures in {gid}: {list(imgs.keys())}"
        assert alb_im["mimeType"] == "image/jpeg" and orm_im["mimeType"] == "image/jpeg" and nrm_im["mimeType"] == "image/jpeg"

        def _sz(im_m: Dict[str, Any]) -> Tuple[int, int]:
            bv = j["bufferViews"][im_m["bufferView"]]
            return Image.open(io.BytesIO(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])).size

        assert _sz(alb_im) == (1024, 1024), f"{gid} albedo size {_sz(alb_im)} != (1024, 1024)"
        assert _sz(orm_im) == (512, 512), f"{gid} orm size {_sz(orm_im)} != (512, 512)"
        assert _sz(nrm_im) == (512, 512), f"{gid} normal size {_sz(nrm_im)} != (512, 512)"


def update_stage_r2_json(
    people_updates: Dict[str, Dict[str, Any]],
    new_male_items: Sequence[Dict[str, Any]],
    new_female_items: Sequence[Dict[str, Any]],
) -> None:
    """Atomically stage ready-to-merge R2 peoples + compiled kit item metadata into `_stage_r2_peoples.json`."""
    cur: Dict[str, Any] = {}
    if STAGE_R2_PATH.is_file():
        try:
            cur = json.loads(STAGE_R2_PATH.read_text(encoding="utf-8"))
        except Exception:
            cur = {}

    by_id: Dict[str, Dict[str, Any]] = {}
    for p in cur.get("peoples", []):
        if isinstance(p, dict) and p.get("id"):
            by_id[str(p["id"])] = p
    for k_p in ("islanders", "throne_kipuka", "zeijani", "andaru"):
        if isinstance(cur.get(k_p), dict) and cur[k_p].get("id"):
            by_id[k_p] = cur[k_p]
    for pid, pdict in people_updates.items():
        by_id[pid] = pdict

    m_by_id = {it["id"]: {k: v for k, v in it.items() if k != "_body"} for it in cur.get("male_items", [])}
    f_by_id = {it["id"]: {k: v for k, v in it.items() if k != "_body"} for it in cur.get("female_items", [])}
    for it in new_male_items:
        c_it = {k: v for k, v in it.items() if k != "_body"}
        m_by_id[c_it["id"]] = c_it
    for it in new_female_items:
        c_it = {k: v for k, v in it.items() if k != "_body"}
        f_by_id[c_it["id"]] = c_it

    ordered_ids = [k for k in ("islanders", "throne_kipuka", "zeijani", "andaru") if k in by_id]
    payload: Dict[str, Any] = {
        "peoples": [by_id[k] for k in ordered_ids],
        **{k: by_id[k] for k in ordered_ids},
        "male_items": list(m_by_id.values()),
        "female_items": list(f_by_id.values()),
    }
    STAGE_R2_PATH.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")


def main() -> None:
    t0 = time.perf_counter()
    shards = list(SHARD_RANGES.keys())
    print(f"[islanders_full_native] Compiling 264 M+F 1K PBR Islander garments (22 tiers x 6 slots x 2) across {len(shards)} shards...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(6, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_isl2_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<9}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = sum((shard_items[f"isl2_m_{k}"] for k in range(4)), [])
    female_items = sum((shard_items[f"isl2_f_{k}"] for k in range(4)), [])
    m_outfits: Dict[str, Dict[str, Any]] = {}
    f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(4):
        m_outfits.update(shard_outfits[f"isl2_m_{k}"])
        f_outfits.update(shard_outfits[f"isl2_f_{k}"])

    verify_compiled_batch(male_items, 132, "isl2_m_")
    verify_compiled_batch(female_items, 132, "isl2_f_")

    isl_people = build_islanders_people_dict(m_outfits, f_outfits)
    update_stage_r2_json({"islanders": isl_people}, male_items, female_items)
    dt = time.perf_counter() - t0
    tot_kb = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in male_items + female_items) / 1024.0
    print(
        f"[islanders_full_native OK] 132M + 132F = 264 `isl2_*` 1K PBR UV2 GLBs "
        f"(avg {tot_kb / 264.0:.1f} KB, total {tot_kb / 1024.0:.2f} MiB) staged -> {STAGE_R2_PATH} in {dt:.2f}s"
    )


if __name__ == "__main__":
    main()
