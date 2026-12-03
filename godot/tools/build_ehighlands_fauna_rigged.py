#!/usr/bin/env python3
"""Deterministic Builder for Eastern Highlands (Guari, Apu's Pasture, Hill Talei) & Stage B3 Rigged Fauna & Tack.

Invoked by `godot/tools/build_esper_solta_fauna_rigged.py` (and runnable standalone) so
`godot/data/vehicles/fauna_rigged.glb` contains BOTH all existing Esper/Solta/Donor fauna AND:

  1. Donkey Stage B3 Water-Round Panniers (`PROPS-NEEDED.md` #35 on rigged `donkey`):
     - `Socket_Halter` (under jaw/noseband halter ring on `Head`, alongside `Socket_LeadRope`)
     - `Slot_Tack_QirbaFull`  : Curved hardwood pack-frame slung across the donkey's back carrying two plump,
                                tautly distended tied goatskin *qirba* water-skins on either flank.
     - `Slot_Tack_QirbaEmpty` : Curved hardwood pack-frame slung across the donkey's back carrying two flat,
                                collapsed, slack-creased empty goatskin *qirba* water-skins on either flank.

  2. Rigged Llama (`llama`, alias `llama_rigged` — Guari & Apu's Pasture):
     - Authentic Andean camelid anatomy (`~1.16 m` withers, `~1.84 m` ear-tips, `min_y = 0.000 m`): tall upright neck,
       alert inward-curving banana ears, woolly camel-brown & silver-cream fleece, slender legs, cloven padded feet.
     - `Socket_Halter` (+ `Socket_LeadRope`) on `Head`, `HitchSocket`.
     - 3 Tack States: bare (all `Slot_Tack_*` hidden — wild royal herd in Apu's Pasture),
       `Slot_Tack_GuariPack` (cochineal-crimson & cream Moche-patterned woven *alforja* blanket + rope-lashed *chuño*
       sacks + sealed carved-stone stirrup-spout honey jars), and
       `Slot_Tack_DoubleDarkOffering` (ceremonial cochineal-red wool ear-tassels, pom-pom neck garland & hammered
       sheet-silver Moche chest breastband with turquoise inlays).
     - Clips: `idle`, `walk`, `graze`, `couch` (`loop: false`), `rise` (`loop: false`), `alert` (+ `couched_idle`, `idle_graze`, `trot`).

  3. Rigged Vicuña (`vicuna`, alias `vicuna_rigged` — Wild Apu's Pasture Grazer):
     - Gracile wild high-puna camelid (`~0.88 m` shoulder, `~1.35 m` head height, `min_y = 0.000 m`) with rich
       cinnamon-gold dorsal coat & long silky snow-white chest bib (*pechera*) + `Socket_Halter`.
     - Clips: `idle`, `walk`, `run`, `graze` (+ `idle_graze`, `trot`, `alert`).

  4. Rigged Hill Talei Mountain Pony (`hill_pony`, alias `pony_rigged`) & Smuggler's Mule (`mule_rigged`):
     - Basque *pottoka*-style dark-bay/charcoal mountain pony (`~1.28 m` withers, thick mane & tail) and long-eared
       sure-footed mountain mule (`~1.38 m` withers) + `Socket_Halter` & `HitchSocket`.
     - Tack slots on both:
       * `Slot_Tack_IronTally`  : Timber-and-oxhide cross-buck pack saddle loaded with rawhide-strapped bundles of
                                  smuggled Hill Talei wrought-iron bars & charcoal sacks.
       * `Slot_Tack_HerderTent` : Rolled felt-and-hide ridge tent cover, lashed tent poles & ewe-cheese pannier baskets.
     - Clips: `idle`, `walk`, `trot`, `graze` (+ `idle_graze`, `run`).

  5. Rigged Pastoral Herding / Mastiff Guard Dog (`herding_dog`, alias `dog_rigged` — Hill Talei & Catch-Bowl #11):
     - Rugged athletic Pyrenean shepherd/mastiff flock hound (`~0.62 m` shoulder, `min_y = 0.000 m`) with expressive
       ears, plumed tail & spiked leather *carlanca* wolf-guard collar.
     - Clips: `idle`, `walk`, `run`, `bark_herd` (+ `trot`, `graze`, `idle_graze`).

  6. Rigged Highland Condor (`condor`, alias `condor_rigged`) & Megabreccia Viscacha (`viscacha`, alias `viscacha_rigged`):
     - `condor`: Giant black-plumaged plateau condor (`2.80 m` wingspan, `min_y = 0.000 m`) with white secondary coverts,
       white downy neck ruff & bare carunculated head; clips: `soar_glide`, `flap`, `perch_idle` (+ `fly`, `idle`).
     - `viscacha`: Plump chinchilla-furred rock-viscacha (`~0.42 m`, `min_y = 0.000 m`) with long rabbit-like ears &
       upward-curled bushy tail; clips: `idle` (sunning upright on haunches, nose/ears twitching), `hop`, `forage`
       (+ `walk`, `idle_graze`).
"""

from __future__ import annotations

import io
import math
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. Math & UV Helpers
# ==============================================================================

def normalize(v) -> np.ndarray:
    arr = np.asarray(v, dtype=np.float64)
    n = float(np.linalg.norm(arr))
    return arr / n if n > 1e-12 else arr


def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float64)


def rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float64)


def rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


def smoothstep(edge0: float, edge1: float, x):
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def mat_quat(m: np.ndarray) -> np.ndarray:
    t = float(np.trace(m))
    if t > 0.0:
        s = math.sqrt(t + 1.0) * 2.0
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m[0, 0] - m[1, 1] - m[2, 2])) * 2.0
            q = np.array([0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m[1, 1] - m[0, 0] - m[2, 2])) * 2.0
            q = np.array([(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m[2, 2] - m[0, 0] - m[1, 1])) * 2.0
            q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s])
    return q / max(1e-12, float(np.linalg.norm(q)))


def catmull_rom(pts, n_samples: int) -> np.ndarray:
    pts = np.asarray(pts, dtype=np.float64)
    m = len(pts) - 1
    ts = np.linspace(0.0, float(m), n_samples)
    out = np.zeros((n_samples, pts.shape[1]), dtype=np.float64)
    for idx, f in enumerate(ts):
        k = min(m - 1, max(0, int(math.floor(f))))
        u = f - k
        p0, p1, p2, p3 = pts[max(0, k - 1)], pts[k], pts[k + 1], pts[min(m, k + 2)]
        u2, u3 = u * u, u * u * u
        out[idx] = 0.5 * (
            2.0 * p1 + (-p0 + p2) * u
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
        )
    return out


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, TRI: np.ndarray) -> np.ndarray:
    tan1 = np.zeros_like(P, dtype=np.float64)
    tan2 = np.zeros_like(P, dtype=np.float64)
    tris = TRI.reshape(-1, 3)
    i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
    e1 = P[i1].astype(np.float64) - P[i0].astype(np.float64)
    e2 = P[i2].astype(np.float64) - P[i0].astype(np.float64)
    duv1 = UV[i1].astype(np.float64) - UV[i0].astype(np.float64)
    duv2 = UV[i2].astype(np.float64) - UV[i0].astype(np.float64)
    denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
    valid = np.abs(denom) > 1e-8
    r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
    sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
    tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
    np.add.at(tan1, i0, sdir); np.add.at(tan1, i1, sdir); np.add.at(tan1, i2, sdir)
    np.add.at(tan2, i0, tdir); np.add.at(tan2, i1, tdir); np.add.at(tan2, i2, tdir)
    n64 = N.astype(np.float64)
    t_ortho = tan1 - n64 * np.einsum("ij,ij->i", n64, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fb_ref = np.where(np.abs(n64[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0])
    fallback = np.cross(n64, fb_ref)
    fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-8)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
    handed = np.where(np.einsum("ij,ij->i", np.cross(n64, t_unit), tan2) < 0.0, -1.0, 1.0)
    T = np.column_stack([t_unit, handed]).astype(np.float32)
    assert np.all(np.isfinite(T)), "Non-finite Lengyel tangent!"
    return T


def chain_weights(t: float, bones: List[str]) -> Dict[str, float]:
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = float(np.clip(t, 0.0, 1.0)) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


# ==============================================================================
# 2. Eastern Highlands 1024x1024 4x4 PBR Texture Atlas (JPEG Q92)
# ==============================================================================

EHIGH_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Highland Mammalian Coats & Fleeces
    "llama_coat":        (0.00, 0.00, 0.25, 0.25),  # Top: warm camel-brown fleece; Mid: silver-cream chest/neck wool; Bot: dark muzzle/leg hair
    "vicuna_coat":       (0.25, 0.00, 0.50, 0.25),  # Top: rich cinnamon-gold puna coat; Bot: silky snow-white chest bib (pechera)
    "pony_mule_coat":    (0.50, 0.00, 0.75, 0.25),  # Top: dark-bay/charcoal pottoka pony; Mid: slate-dun smuggler mule; Bot: coarse black mane/tail
    "dog_viscacha_fur":  (0.75, 0.00, 1.00, 0.25),  # Top: cream & badger-grey pastoral sheepdog; Bot: pearl-ash chinchilla viscacha fur
    # Row 1: Condor Plumage & Guari Moche Textiles / Regalia
    "condor_plumage":    (0.00, 0.25, 0.25, 0.50),  # Top: obsidian primary feathers; Mid: white coverts & downy ruff; Bot: bare carunculated head
    "guari_moche_weave": (0.25, 0.25, 0.50, 0.50),  # Cochineal-crimson & silver-cream Moche frost-scroll & owl-frieze alforja weave
    "guari_ritual_wool": (0.50, 0.25, 0.75, 0.50),  # Top: cochineal-red & sulfur-yellow ear-tassels/garland; Bot: coarse chuño sackcloth
    "silver_turquoise":  (0.75, 0.25, 1.00, 0.50),  # Top: hammered sheet-silver breastband & owl bosses; Bot: Andean turquoise & gilded copper
    # Row 2: Hill Talei Smuggled Iron, Herder Tent, Honey Jars & Ewe-Cheese
    "iron_charcoal":     (0.00, 0.50, 0.25, 0.75),  # Top: forged Hill Talei wrought-iron tally bars; Bot: sooty charcoal sack & lumps
    "talei_felt_tent":   (0.25, 0.50, 0.50, 0.75),  # Rolled cream/charcoal sheep-felt & madder spiral-bordered oxhide ridge tent cover
    "stone_honey_jar":   (0.50, 0.50, 0.75, 0.75),  # Top: carved kaolin/tuff Guari stirrup-spout honey jar; Bot: aged golden ewe-cheese wheel
    "wicker_oak_frame":  (0.75, 0.50, 1.00, 0.75),  # Top: seasoned mountain oak saddle & ash tent poles; Bot: woven hazel cheese basketry
    # Row 3: Oxhide/Qirba Leather, Cordage, Hooves/Beaks & Glossy Eyes
    "oxhide_rawhide":    (0.00, 0.75, 0.25, 1.00),  # Top: oiled brown oxhide saddle/rawhide straps; Bot: greased goatskin qirba waterskin
    "highland_cordage":  (0.25, 0.75, 0.50, 1.00),  # Twisted mountain agave/cairn-nettle pack rope & lashing cord
    "hoof_beak_talon":   (0.50, 0.75, 0.75, 1.00),  # Top: dark keratin hooves & claws; Bot: ivory-tipped condor beak & scaly talons
    "highland_eyes":     (0.75, 0.75, 1.00, 1.00),  # Top: dark liquid camelid/equine/viscacha eye; Bot: golden-amber dog/condor eye
}


def map_ehigh_uv(tile: str, u, v, sub_v=(0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = EHIGH_TILES[tile]
    pu, pv = 0.009, 0.009
    au0, au1 = u0 + pu, u1 - pu
    av0, av1 = v0 + pv, v1 - pv
    sv0 = av0 + (av1 - av0) * sub_v[0]
    sv1 = av0 + (av1 - av0) * sub_v[1]
    uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1)


def _fbm(h: int, w: int, freqs: List[Tuple[int, int, float]], seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w), dtype=np.float64)
    tot = 0.0
    yy = np.linspace(0.0, 1.0, h, endpoint=False)[:, None]
    xx = np.linspace(0.0, 1.0, w, endpoint=False)[None, :]
    for fy, fx, amp in freqs:
        gh, gw = max(2, int(fy)), max(2, int(fx))
        grid = rng.random((gh, gw))
        yi, xi = yy * gh, xx * gw
        y0, x0 = np.floor(yi).astype(int) % gh, np.floor(xi).astype(int) % gw
        y1, x1 = (y0 + 1) % gh, (x0 + 1) % gw
        wy, wx = smoothstep(0.0, 1.0, yi - np.floor(yi)), smoothstep(0.0, 1.0, xi - np.floor(xi))
        val = (
            grid[y0, x0] * (1.0 - wy) * (1.0 - wx)
            + grid[y0, x1] * (1.0 - wy) * wx
            + grid[y1, x0] * wy * (1.0 - wx)
            + grid[y1, x1] * wy * wx
        )
        acc += amp * val
        tot += amp
    return acc / max(tot, 1e-9)


def _load_verified_rgb(rel_dir: str, tw: int, th: int) -> Optional[np.ndarray]:
    for root in (MAT_LIB_DIR, MAT_PAT_DIR):
        d = root / rel_dir
        if d.is_dir():
            for fn in ("albedo.jpg", "albedo.png", "color.jpg", "color.png", "basecolor.jpg", "basecolor.png"):
                fp = d / fn
                if fp.is_file() and fp.stat().st_size > 2048:
                    with Image.open(fp) as im:
                        arr = np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64)
                        return arr / 255.0
    return None


def _encode_jpg_bytes(arr_01: np.ndarray, quality: int = 92) -> bytes:
    im = Image.fromarray(np.round(np.clip(arr_01, 0.0, 1.0) * 255.0).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def build_ehighlands_atlas() -> Tuple[bytes, bytes, bytes]:
    """Synthesize crisp 1024x1024 albedo, OpenGL tangent-space normal, and ORM maps sampled from core/materials/."""
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.76, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))

    def put(col: int, row: int, alb, hgt, rgh, met=None, occ=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if occ is not None:
            ao[y0:y0 + th, x0:x0 + tw] = np.clip(occ, 0.25, 1.0)

    f_fur = _fbm(th, tw, [(12, 48, 0.55), (28, 96, 0.35), (6, 12, 0.25)], 8201)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (36, 36, 0.45)], 8202)
    f_fine = _fbm(th, tw, [(26, 26, 0.50), (56, 56, 0.50)], 8203)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 22.0 + 2.6 * f_fur)
    v_strands = 0.5 + 0.5 * np.sin(yy * TAU * 26.0 + 2.4 * f_gen)
    curls = 0.5 + 0.5 * np.sin(xx * 30.0 + 3.8 * f_gen) * np.cos(yy * 30.0 - 3.6 * f_fur)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 40.0) + 0.25 * np.sin(yy * TAU * 56.0)

    lib_fleece = _load_verified_rgb("wool.fleece", tw, th)
    lib_caribou = _load_verified_rgb("fur.caribou", tw, th)
    lib_yak = _load_verified_rgb("fur.yak", tw, th)
    lib_wolf = _load_verified_rgb("fur.wolf", tw, th)
    lib_sable = _load_verified_rgb("fur.sable.sheared", tw, th)
    lib_feather = _load_verified_rgb("feather.flight", tw, th)
    lib_plumage = _load_verified_rgb("feather.plumage", tw, th)
    lib_guari = _load_verified_rgb("guari/tiguantin-puna-weave", tw, th)
    lib_canvas = _load_verified_rgb("cloth.canvas.b", tw, th)
    lib_tent = _load_verified_rgb("cloth.canvas.tent", tw, th)
    lib_silver = _load_verified_rgb("metal.ancient.white", tw, th)
    lib_turq = _load_verified_rgb("stone.amazonite", tw, th)
    lib_iron = _load_verified_rgb("armor.uruk.slab_iron", tw, th)
    lib_ash = _load_verified_rgb("ash.hearth", tw, th)
    lib_stone = _load_verified_rgb("stone.alabaster", tw, th)
    lib_wood = _load_verified_rgb("wood.beam", tw, th)
    lib_plaited = _load_verified_rgb("straw.plaited", tw, th)
    lib_lth = _load_verified_rgb("hide.leather008", tw, th)
    lib_qirba = _load_verified_rgb("hide.leather033c", tw, th)
    lib_rope = _load_verified_rgb("fibre.rope.twist", tw, th)
    lib_horn = _load_verified_rgb("bone.horn", tw, th)

    # (0,0) llama_coat: Warm camel-brown fleece (0..0.52), silver-cream chest/neck wool (0.52..0.82), dark taupe face/leg hair (0.82..1.0)
    w_crm = smoothstep(0.48, 0.56, yy) * (1.0 - smoothstep(0.80, 0.86, yy))
    w_dk = smoothstep(0.81, 0.87, yy)
    w_brn = np.clip(1.0 - w_crm - w_dk, 0.0, 1.0)
    ll_brn = np.array([0.55, 0.36, 0.21])[None, None, :] * (0.80 + 0.34 * (0.65 * curls + 0.35 * strands)[:, :, None])
    ll_crm = np.array([0.89, 0.86, 0.79])[None, None, :] * (0.84 + 0.24 * (0.65 * curls + 0.35 * f_gen)[:, :, None])
    if lib_fleece is not None:
        ll_brn = 0.70 * ll_brn + 0.30 * (lib_fleece * np.array([0.74, 0.52, 0.34])[None, None, :])
        ll_crm = 0.65 * ll_crm + 0.35 * lib_fleece
    ll_dk = np.array([0.24, 0.20, 0.18])[None, None, :] * (0.82 + 0.28 * f_fur[:, :, None])
    ll_alb = ll_brn * w_brn[:, :, None] + ll_crm * w_crm[:, :, None] + ll_dk * w_dk[:, :, None]
    ll_h = (0.78 * curls + 0.22 * strands) * (1.0 - w_dk) + 0.38 * f_fur * w_dk
    put(0, 0, ll_alb, ll_h, 0.89 * (1.0 - w_dk) + 0.74 * w_dk, occ=0.80 + 0.20 * ll_h)

    # (1,0) vicuna_coat: Rich cinnamon-gold dorsal coat (0..0.58) + silky snow-white chest bib (0.58..1.0)
    w_bib = smoothstep(0.55, 0.63, yy)
    vic_gold = np.array([0.76, 0.48, 0.21])[None, None, :] * (0.84 + 0.26 * (0.60 * f_fur + 0.40 * strands)[:, :, None])
    if lib_caribou is not None:
        vic_gold = 0.72 * vic_gold + 0.28 * (lib_caribou * np.array([1.22, 0.88, 0.50])[None, None, :])
    vic_wht = np.array([0.95, 0.94, 0.90])[None, None, :] * (0.86 + 0.20 * strands[:, :, None])
    put(1, 0, vic_gold * (1.0 - w_bib)[:, :, None] + vic_wht * w_bib[:, :, None],
        0.46 * f_fur * (1.0 - w_bib) + 0.72 * strands * w_bib,
        0.74 * (1.0 - w_bib) + 0.82 * w_bib, occ=0.86 + 0.14 * strands)

    # (2,0) pony_mule_coat: Dark-bay/charcoal Basque pottoka pony (0..0.46), slate-dun smuggler mule (0.46..0.78), coarse black mane/tail (0.78..1.0)
    w_mule = smoothstep(0.44, 0.50, yy) * (1.0 - smoothstep(0.76, 0.82, yy))
    w_mane = smoothstep(0.77, 0.83, yy)
    w_pony = np.clip(1.0 - w_mule - w_mane, 0.0, 1.0)
    pottoka_c = np.array([0.17, 0.12, 0.095])[None, None, :] * (0.76 + 0.42 * f_fur[:, :, None])
    if lib_yak is not None:
        pottoka_c = 0.70 * pottoka_c + 0.30 * (lib_yak * 0.45)
    mule_c = np.array([0.44, 0.36, 0.28])[None, None, :] * (0.82 + 0.30 * f_fur[:, :, None])
    mane_c = np.array([0.085, 0.08, 0.08])[None, None, :] * (0.72 + 0.48 * strands[:, :, None])
    pm_alb = pottoka_c * w_pony[:, :, None] + mule_c * w_mule[:, :, None] + mane_c * w_mane[:, :, None]
    pm_h = 0.44 * f_fur * (1.0 - w_mane) + 0.86 * strands * w_mane
    put(2, 0, pm_alb, pm_h, 0.68 * (1.0 - w_mane) + 0.84 * w_mane, occ=0.84 + 0.16 * pm_h)

    # (3,0) dog_viscacha_fur: Cream & badger-grey Pyrenean sheepdog (0..0.52) + pearl-ash chinchilla viscacha fur (0.52..1.0)
    w_visc = smoothstep(0.49, 0.55, yy)
    badger_patch = smoothstep(0.56, 0.78, f_gen) * 0.38
    dog_crm = np.array([0.88, 0.84, 0.75])[None, None, :] * (1.0 - badger_patch[:, :, None]) + np.array([0.48, 0.44, 0.38])[None, None, :] * badger_patch[:, :, None]
    dog_crm = dog_crm * (0.82 + 0.28 * (0.55 * strands + 0.45 * f_fur)[:, :, None])
    if lib_wolf is not None:
        dog_crm = 0.72 * dog_crm + 0.28 * np.clip(lib_wolf * 1.35, 0.0, 0.96)
    agouti = 0.5 + 0.5 * np.sin(xx * 42.0 + 4.0 * f_fine)
    visc_ash = (np.array([0.52, 0.53, 0.55])[None, None, :] * (0.76 + 0.36 * f_fine[:, :, None])
                * (0.86 + 0.22 * agouti[:, :, None]))
    if lib_sable is not None:
        visc_ash = 0.68 * visc_ash + 0.32 * np.clip(lib_sable * 1.25, 0.0, 0.95)
    put(3, 0, dog_crm * (1.0 - w_visc)[:, :, None] + visc_ash * w_visc[:, :, None],
        0.62 * strands * (1.0 - w_visc) + (0.55 * f_fine + 0.45 * strands) * w_visc,
        0.82 * (1.0 - w_visc) + 0.88 * w_visc, occ=0.82 + 0.18 * strands)

    # (0,1) condor_plumage: Obsidian-black primaries (0..0.52), white coverts & downy ruff (0.52..0.78), bare carunculated head skin (0.78..1.0)
    w_wht = smoothstep(0.49, 0.55, yy) * (1.0 - smoothstep(0.76, 0.81, yy))
    w_skn = smoothstep(0.77, 0.82, yy)
    w_blk = np.clip(1.0 - w_wht - w_skn, 0.0, 1.0)
    barbs = 0.5 + 0.5 * np.sin((xx * 32.0 + yy * 14.0) * TAU)
    c_blk = np.array([0.075, 0.078, 0.092])[None, None, :] * (0.78 + 0.42 * (0.65 * barbs + 0.35 * strands)[:, :, None])
    if lib_feather is not None:
        c_blk = 0.72 * c_blk + 0.28 * (lib_feather * 0.28)
    c_wht = np.array([0.93, 0.93, 0.91])[None, None, :] * (0.84 + 0.22 * curls[:, :, None])
    if lib_plumage is not None:
        c_wht = 0.68 * c_wht + 0.32 * np.clip(lib_plumage * 1.20, 0.0, 0.97)
    wrinkles = 0.5 + 0.5 * np.sin(xx * 26.0 + 3.5 * f_gen) * np.cos(yy * 38.0 + 2.8 * f_fur)
    c_skn = np.array([0.58, 0.24, 0.28])[None, None, :] * (0.76 + 0.38 * wrinkles[:, :, None])
    put(0, 1, c_blk * w_blk[:, :, None] + c_wht * w_wht[:, :, None] + c_skn * w_skn[:, :, None],
        0.68 * barbs * w_blk + 0.74 * curls * w_wht + 0.72 * wrinkles * w_skn,
        0.38 * w_blk + 0.86 * w_wht + 0.54 * w_skn, occ=0.84 + 0.16 * barbs)

    # (1,1) guari_moche_weave: Cochineal-crimson & silver-cream Moche frost-scroll & owl-warrior geometric weave
    im_gm = Image.new("RGB", (tw, th), (158, 24, 34))
    dgm = ImageDraw.Draw(im_gm)
    dgm.rectangle([0, 0, tw, 30], fill=(26, 22, 24))
    dgm.rectangle([0, th - 30, tw, th], fill=(26, 22, 24))
    dgm.rectangle([0, 30, tw, 52], fill=(236, 228, 208))
    dgm.rectangle([0, th - 52, tw, th - 30], fill=(236, 228, 208))
    dgm.rectangle([0, 92, tw, 164], fill=(236, 228, 208))
    dgm.rectangle([0, 84, tw, 92], fill=(214, 174, 44))
    dgm.rectangle([0, 164, tw, 172], fill=(214, 174, 44))
    for dx in range(-32, tw + 32, 32):
        # Stepped Moche frost-scroll wave & fanged owl-eye motif in crimson & black on cream band
        dgm.polygon([(dx, 156), (dx, 108), (dx + 18, 108), (dx + 18, 124), (dx + 10, 124), (dx + 10, 140), (dx + 26, 140), (dx + 26, 156)],
                    fill=(158, 24, 34))
        dgm.ellipse([dx + 18, 102, dx + 28, 112], fill=(26, 22, 24))
        dgm.polygon([(dx + 4, 32), (dx + 16, 50), (dx + 28, 32)], fill=(158, 24, 34))
        dgm.polygon([(dx + 4, th - 32), (dx + 16, th - 50), (dx + 28, th - 32)], fill=(158, 24, 34))
    gm_arr = np.asarray(im_gm, dtype=np.float64) / 255.0
    if lib_guari is not None:
        gm_arr = 0.68 * gm_arr + 0.32 * lib_guari
    put(1, 1, gm_arr * (0.86 + 0.22 * weave[:, :, None]), 0.68 * weave, np.full((th, tw), 0.83), occ=0.86 + 0.14 * weave)

    # (2,1) guari_ritual_wool: Top (0..0.52) cochineal-red & sulfur-yellow wool tassels/garland; Bot (0.52..1.0) chuño sackcloth
    w_sck = smoothstep(0.49, 0.55, yy)
    band_r = np.floor(xx * 8.0) % 4.0
    rit_c = (
        np.where((band_r < 2.5)[:, :, None], [0.74, 0.11, 0.16], [0.88, 0.72, 0.16])
        * (0.80 + 0.32 * strands[:, :, None])
    )
    sack_c = np.array([0.63, 0.53, 0.39])[None, None, :] * (0.78 + 0.34 * weave[:, :, None])
    if lib_canvas is not None:
        sack_c = 0.62 * sack_c + 0.38 * lib_canvas
    stripe_s = np.exp(-(((yy - 0.76) / 0.025) ** 2))
    sack_c = sack_c * (1.0 - 0.55 * stripe_s[:, :, None]) + np.array([0.56, 0.12, 0.15])[None, None, :] * (0.55 * stripe_s[:, :, None])
    put(2, 1, rit_c * (1.0 - w_sck)[:, :, None] + sack_c * w_sck[:, :, None],
        0.72 * strands * (1.0 - w_sck) + 0.68 * weave * w_sck, 0.86)

    # (3,1) silver_turquoise: Top (0..0.62) hammered sheet-silver Apu's sweat; Bot (0.62..1.0) Andean turquoise & gilded copper
    w_trq = smoothstep(0.60, 0.66, yy)
    hammer = 0.5 + 0.5 * np.sin(xx * 24.0 + 3.0 * f_gen) * np.cos(yy * 24.0 - 3.0 * f_fine)
    silv_c = np.array([0.86, 0.88, 0.90])[None, None, :] * (0.86 + 0.18 * hammer[:, :, None])
    if lib_silver is not None:
        silv_c = 0.68 * silv_c + 0.32 * np.clip(lib_silver * 1.15, 0.0, 0.97)
    turq_c = np.array([0.16, 0.66, 0.62])[None, None, :] * (0.80 + 0.30 * f_gen[:, :, None])
    if lib_turq is not None:
        turq_c = 0.65 * turq_c + 0.35 * lib_turq
    put(3, 1, silv_c * (1.0 - w_trq)[:, :, None] + turq_c * w_trq[:, :, None],
        0.55 * hammer * (1.0 - w_trq) + 0.35 * f_gen * w_trq,
        0.24 * (1.0 - w_trq) + 0.32 * w_trq,
        met=0.92 * (1.0 - w_trq) + 0.05 * w_trq, occ=0.88 + 0.12 * hammer)

    # (0,2) iron_charcoal: Top (0..0.54) forged Hill Talei wrought-iron tally bars; Bot (0.54..1.0) charcoal sack & lumps
    w_chr = smoothstep(0.51, 0.57, yy)
    scale_i = 0.5 + 0.5 * np.sin(xx * 28.0 + 3.5 * f_fine) * np.cos(yy * 22.0 + 2.5 * f_gen)
    irn_c = np.array([0.28, 0.30, 0.33])[None, None, :] * (0.80 + 0.30 * scale_i[:, :, None])
    if lib_iron is not None:
        irn_c = 0.65 * irn_c + 0.35 * lib_iron
    chr_c = np.array([0.13, 0.12, 0.115])[None, None, :] * (0.72 + 0.48 * (0.6 * weave + 0.4 * f_fine)[:, :, None])
    if lib_ash is not None:
        chr_c = 0.72 * chr_c + 0.28 * (lib_ash * 0.45)
    put(0, 2, irn_c * (1.0 - w_chr)[:, :, None] + chr_c * w_chr[:, :, None],
        0.48 * scale_i * (1.0 - w_chr) + 0.72 * weave * w_chr,
        0.42 * (1.0 - w_chr) + 0.92 * w_chr,
        met=0.86 * (1.0 - w_chr), occ=0.84 + 0.16 * scale_i)

    # (1,2) talei_felt_tent: Rolled Hill Talei cream/charcoal sheep-felt & madder-trimmed oxhide ridge tent cover
    im_ft = Image.new("RGB", (tw, th), (218, 210, 192))
    dft = ImageDraw.Draw(im_ft)
    dft.rectangle([0, 0, tw, 52], fill=(48, 44, 42))
    dft.rectangle([0, th - 52, tw, th], fill=(96, 56, 34))  # Oiled oxhide reinforcement hem
    dft.rectangle([0, 52, tw, 74], fill=(148, 42, 34))       # Iron-red / madder trim band
    dft.rectangle([0, 178, tw, 196], fill=(148, 42, 34))
    for dx in range(8, tw, 32):
        # Basque lauburu / Old European sun-spiral motif along madder border
        dft.ellipse([dx, 96, dx + 20, 116], outline=(148, 42, 34), width=3)
        dft.line([(dx + 10, 92), (dx + 10, 120)], fill=(48, 44, 42), width=2)
        dft.line([(dx - 4, 106), (dx + 24, 106)], fill=(48, 44, 42), width=2)
    ft_arr = np.asarray(im_ft, dtype=np.float64) / 255.0
    if lib_tent is not None:
        ft_arr = 0.70 * ft_arr + 0.30 * lib_tent
    put(1, 2, ft_arr * (0.84 + 0.24 * (0.5 * curls + 0.5 * weave)[:, :, None]),
        0.65 * weave + 0.35 * f_gen, np.full((th, tw), 0.87), occ=0.85 + 0.15 * weave)

    # (2,2) stone_honey_jar: Top (0..0.56) carved kaolin/stone Guari honey jar; Bot (0.56..1.0) golden aged ewe-cheese wheel
    w_chs = smoothstep(0.53, 0.59, yy)
    st_c = np.array([0.84, 0.80, 0.73])[None, None, :] * (0.86 + 0.20 * f_gen[:, :, None])
    if lib_stone is not None:
        st_c = 0.65 * st_c + 0.35 * lib_stone
    frieze_band = np.exp(-(((yy - 0.28) / 0.045) ** 2))
    st_c = st_c * (1.0 - 0.55 * frieze_band[:, :, None]) + np.array([0.58, 0.16, 0.15])[None, None, :] * (0.55 * frieze_band[:, :, None])
    chs_rind = 0.5 + 0.25 * np.sin(xx * TAU * 28.0) + 0.25 * np.cos(yy * TAU * 28.0)
    chs_c = np.array([0.83, 0.68, 0.36])[None, None, :] * (0.84 + 0.24 * chs_rind[:, :, None])
    put(2, 2, st_c * (1.0 - w_chs)[:, :, None] + chs_c * w_chs[:, :, None],
        (0.35 * f_gen + 0.45 * frieze_band) * (1.0 - w_chs) + 0.55 * chs_rind * w_chs,
        0.52 * (1.0 - w_chs) + 0.66 * w_chs)

    # (3,2) wicker_oak_frame: Top (0..0.52) mountain oak saddle & ash tent poles; Bot (0.52..1.0) woven hazel cheese basketry
    w_wck = smoothstep(0.49, 0.55, yy)
    grain_o = 0.5 + 0.5 * np.sin(yy * TAU * 11.0 + 3.0 * f_fur)
    oak_c = np.array([0.42, 0.28, 0.16])[None, None, :] * (0.78 + 0.34 * grain_o[:, :, None])
    if lib_wood is not None:
        oak_c = 0.65 * oak_c + 0.35 * lib_wood
    plait_w = 0.55 * (0.5 + 0.5 * np.sin((xx * 15.0 + 0.4 * np.sin(yy * TAU * 10.0)) * TAU)) + 0.45 * (0.5 + 0.5 * np.cos(yy * TAU * 20.0))
    wck_c = np.array([0.66, 0.52, 0.31])[None, None, :] * (0.74 + 0.42 * plait_w[:, :, None])
    if lib_plaited is not None:
        wck_c = 0.60 * wck_c + 0.40 * lib_plaited
    put(3, 2, oak_c * (1.0 - w_wck)[:, :, None] + wck_c * w_wck[:, :, None],
        0.48 * grain_o * (1.0 - w_wck) + 0.84 * plait_w * w_wck,
        0.52 * (1.0 - w_wck) + 0.74 * w_wck, occ=0.82 + 0.18 * plait_w)

    # (0,3) oxhide_rawhide: Top (0..0.48) oiled oxhide saddle & rawhide straps; Bot (0.48..1.0) greased goatskin qirba waterskin
    w_qrb = smoothstep(0.45, 0.51, yy)
    ox_c = np.array([0.36, 0.21, 0.11])[None, None, :] * (0.80 + 0.30 * f_gen[:, :, None])
    if lib_lth is not None:
        ox_c = 0.68 * ox_c + 0.32 * lib_lth
    qrb_folds = 0.5 + 0.5 * np.sin(xx * TAU * 7.0 + 2.2 * f_gen)
    qrb_c = np.array([0.23, 0.12, 0.075])[None, None, :] * (0.76 + 0.38 * (0.55 * f_gen + 0.45 * qrb_folds)[:, :, None])
    if lib_qirba is not None:
        qrb_c = 0.70 * qrb_c + 0.30 * (lib_qirba * 0.55)
    put(0, 3, ox_c * (1.0 - w_qrb)[:, :, None] + qrb_c * w_qrb[:, :, None],
        0.42 * f_gen * (1.0 - w_qrb) + (0.45 * qrb_folds + 0.35 * f_gen) * w_qrb,
        0.48 * (1.0 - w_qrb) + 0.34 * w_qrb)

    # (1,3) highland_cordage: Twisted mountain agave/cairn-nettle pack rope
    twist_c = 0.5 + 0.5 * np.sin((xx * 18.0 + yy * 30.0) * TAU)
    crd_c = np.array([0.67, 0.56, 0.39])[None, None, :] * (0.76 + 0.36 * twist_c[:, :, None])
    if lib_rope is not None:
        crd_c = 0.65 * crd_c + 0.35 * lib_rope
    put(1, 3, crd_c, 0.80 * twist_c, np.full((th, tw), 0.80), occ=0.80 + 0.20 * twist_c)

    # (2,3) hoof_beak_talon: Top (0..0.52) dark striated keratin hooves; Bot (0.52..1.0) ivory-tipped condor beak & scaly talons
    w_bk = smoothstep(0.49, 0.55, yy)
    hf_c = np.array([0.15, 0.14, 0.13])[None, None, :] * (0.78 + 0.34 * v_strands[:, :, None])
    if lib_horn is not None:
        hf_c = 0.68 * hf_c + 0.32 * (lib_horn * 0.42)
    tip_iv = smoothstep(0.76, 0.92, yy)
    bk_c = (np.array([0.22, 0.21, 0.22])[None, None, :] * (1.0 - tip_iv[:, :, None])
            + np.array([0.84, 0.80, 0.68])[None, None, :] * tip_iv[:, :, None]) * (0.84 + 0.24 * f_gen[:, :, None])
    put(2, 3, hf_c * (1.0 - w_bk)[:, :, None] + bk_c * w_bk[:, :, None],
        0.52 * v_strands * (1.0 - w_bk) + 0.38 * f_gen * w_bk,
        0.46 * (1.0 - w_bk) + 0.36 * w_bk)

    # (3,3) highland_eyes: Top (0..0.52) dark liquid camelid/equine/viscacha eye; Bot (0.52..1.0) amber-gold dog/condor eye
    w_amb = smoothstep(0.50, 0.55, yy)
    er1 = np.sqrt(((xx - 0.50) * 2.4) ** 2 + ((yy - 0.25) * 4.8) ** 2)
    pup1 = 1.0 - smoothstep(0.30, 0.52, er1)
    eye_dk = np.array([0.20, 0.12, 0.07])[None, None, :] * (1.0 - 0.88 * pup1[:, :, None])
    er2 = np.sqrt(((xx - 0.50) * 2.4) ** 2 + ((yy - 0.75) * 4.8) ** 2)
    pup2 = 1.0 - smoothstep(0.24, 0.42, er2)
    limbus = smoothstep(0.56, 0.74, er2)
    eye_am = (np.array([0.78, 0.52, 0.16])[None, None, :] * (1.0 - pup2[:, :, None]) * (1.0 - limbus[:, :, None])
              + np.array([0.07, 0.06, 0.06])[None, None, :] * np.clip(pup2 + limbus, 0.0, 1.0)[:, :, None])
    put(3, 3, eye_dk * (1.0 - w_amb)[:, :, None] + eye_am * w_amb[:, :, None],
        0.08 * limbus * w_amb, np.full((th, tw), 0.08))

    # OpenGL tangent-space normal map (+Y green = up) & ORM (R=AO, G=Roughness, B=Metallic)
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    strength = 2.6
    nx = -dh_dx * strength
    ny = -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    orm_rgb = np.stack([ao, np.clip(rough, 0.04, 1.0), np.clip(metal, 0.0, 1.0)], axis=-1)
    return _encode_jpg_bytes(albedo, 92), _encode_jpg_bytes(nrm_rgb, 91), _encode_jpg_bytes(orm_rgb, 91)


# ==============================================================================
# 3. Highland Skinned Mesh Builder (UV-mapped to `EHIGH_TILES`)
# ==============================================================================

class HighlandMeshBuilder:
    def __init__(self, bone_names: List[str]):
        self.bidx = {nm: i for i, nm in enumerate(bone_names)}
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.jt: List[np.ndarray] = []
        self.wt: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def _pack_w(self, wspec) -> Tuple[np.ndarray, np.ndarray]:
        wdict = {wspec: 1.0} if isinstance(wspec, str) else wspec
        items = [(self.bidx[k], float(v)) for k, v in wdict.items() if v > 1e-5]
        if not items:
            items = [(0, 1.0)]
        items.sort(key=lambda x: -x[1])
        items = items[:4]
        tot = sum(w for _, w in items)
        ws = [w / tot for _, w in items]
        while len(items) < 4:
            items.append((0, 0.0))
            ws.append(0.0)
        j4 = np.array([bi for bi, _ in items], dtype=np.uint8)
        q4 = np.round(np.array(ws) * 255.0).astype(np.int32)
        q4[0] += 255 - int(q4.sum())
        return j4, q4.astype(np.uint8)

    def add_grid(self, P: np.ndarray, UV: np.ndarray, weights_grid, closed_u: bool = False, flip: bool = False):
        nr, nc, _ = P.shape
        base = self.v_count
        self.v_count += nr * nc
        dP_dr = np.zeros_like(P)
        dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]
        dP_dr[0] = P[1] - P[0]
        dP_dr[-1] = P[-1] - P[-2]
        if closed_u:
            ring = P[:, :-1, :]
            d_ring = np.roll(ring, -1, axis=1) - np.roll(ring, 1, axis=1)
            dP_dc[:, :-1, :] = d_ring
            dP_dc[:, -1, :] = d_ring[:, 0, :]
            dP_dr[:, -1, :] = dP_dr[:, 0, :]
        else:
            dP_dc[:, 1:-1] = P[:, 2:] - P[:, :-2]
            dP_dc[:, 0] = P[:, 1] - P[:, 0]
            dP_dc[:, -1] = P[:, -1] - P[:, -2]

        N = np.cross(dP_dc, dP_dr)
        if flip:
            N = -N
        nlen = np.linalg.norm(N, axis=-1, keepdims=True)
        pole_mask = nlen[..., 0] < 1e-9
        if np.any(pole_mask):
            for r in range(nr):
                if np.all(pole_mask[r]):
                    axis_dir = normalize(P[min(nr - 1, r + 1), 0] - P[max(0, r - 1), 0])
                    if r == 0:
                        axis_dir = -axis_dir
                    N[r, :] = axis_dir if not flip else -axis_dir
            nlen = np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        N = N / np.maximum(nlen, 1e-9)

        self.pos.append(P.reshape(-1, 3))
        self.nrm.append(N.reshape(-1, 3))
        self.uv.append(UV.reshape(-1, 2))

        j_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        w_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        if isinstance(weights_grid, (str, dict)):
            j4, w4 = self._pack_w(weights_grid)
            j_arr[:] = j4
            w_arr[:] = w4
        else:
            idx = 0
            for r in range(nr):
                for c in range(nc):
                    wd = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                    j4, w4 = self._pack_w(wd)
                    j_arr[idx] = j4
                    w_arr[idx] = w4
                    idx += 1
        self.jt.append(j_arr)
        self.wt.append(w_arr)

        tris = []
        for r in range(nr - 1):
            for c in range(nc - 1):
                i00 = base + r * nc + c
                i01 = base + r * nc + (c + 1)
                i10 = base + (r + 1) * nc + c
                i11 = base + (r + 1) * nc + (c + 1)
                p00, p01, p10, p11 = P[r, c], P[r, c + 1], P[r + 1, c], P[r + 1, c + 1]
                if np.linalg.norm(np.cross(p01 - p00, p11 - p00)) > 1e-9:
                    tris.append((i00, i11, i01) if flip else (i00, i01, i11))
                if np.linalg.norm(np.cross(p11 - p00, p10 - p00)) > 1e-9:
                    tris.append((i00, i10, i11) if flip else (i00, i11, i10))
        if tris:
            self.tri.append(np.array(tris, dtype=np.uint32))

    def add_tube(self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0), n_seg: int = 12,
                 cap_start: bool = True, cap_end: bool = True, profile_fn=None, v_fn=None, up_hint=(0.0, 1.0, 0.0)):
        centers = np.asarray(centers, dtype=np.float64)
        radii_xy = np.asarray(radii_xy, dtype=np.float64)
        if radii_xy.ndim == 1:
            radii_xy = np.stack([radii_xy, radii_xy], axis=-1)
        m = len(centers)
        tangents = np.zeros_like(centers)
        if m == 2:
            tangents[0] = tangents[1] = normalize(centers[1] - centers[0])
        else:
            tangents[1:-1] = centers[2:] - centers[:-2]
            tangents[0] = centers[1] - centers[0]
            tangents[-1] = centers[-1] - centers[-2]
            for i in range(m):
                tangents[i] = normalize(tangents[i])

        normals = np.zeros_like(centers)
        binormals = np.zeros_like(centers)
        up0 = normalize(up_hint)
        if abs(float(np.dot(tangents[0], up0))) > 0.94:
            up0 = np.array([0.0, 0.0, 1.0]) if abs(tangents[0][2]) < 0.8 else np.array([1.0, 0.0, 0.0])
        b0 = normalize(np.cross(up0, tangents[0]))
        n0 = normalize(np.cross(tangents[0], b0))
        normals[0], binormals[0] = n0, b0

        for i in range(1, m):
            tp, tc = tangents[i - 1], tangents[i]
            ax = np.cross(tp, tc)
            al = float(np.linalg.norm(ax))
            if al > 1e-7:
                ang = math.acos(float(np.clip(np.dot(tp, tc), -1.0, 1.0)))
                k = ax / al
                ca, sa = math.cos(ang), math.sin(ang)
                np_v = normals[i - 1]
                nc_v = np_v * ca + np.cross(k, np_v) * sa + k * np.dot(k, np_v) * (1.0 - ca)
            else:
                nc_v = normals[i - 1]
            if abs(tc[0]) < 1e-4 and abs(up_hint[0]) < 1e-4:
                b_sym = np.array([1.0 if b0[0] >= 0 else -1.0, 0.0, 0.0])
                nc_v = normalize(np.cross(tc, b_sym))
            normals[i] = normalize(nc_v)
            binormals[i] = normalize(np.cross(normals[i], tc))

        rows_c, rows_r, rows_n, rows_b, rows_u = [], [], [], [], []
        if cap_start:
            d0 = 0.40 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.45 * d0)); rows_r.append(radii_xy[0] * 0.70)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.40 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.45 * d1)); rows_r.append(radii_xy[-1] * 0.70)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1); rows_r.append(radii_xy[-1] * 0.01)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr, nc = len(rows_c), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        W_grid = []
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr, nn, bb = rows_c[r], rows_n[r], rows_b[r]
            w_row = {weight_fn: 1.0} if isinstance(weight_fn, str) else (weight_fn if isinstance(weight_fn, dict) else weight_fn(s))
            row_w = []
            for c_i, a in enumerate(angs):
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = map_ehigh_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
                row_w.append(w_row(a, pt) if callable(w_row) else w_row)
            W_grid.append(row_w)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_ellipsoid(self, center, radii, bone_w, tile: str, sub_v=(0.0, 1.0),
                      n_lat: int = 8, n_lon: int = 12, rot3: Optional[np.ndarray] = None):
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1); phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        Wg = []
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            row_w = []
            for j, ph in enumerate(phis):
                pt = ctr + R @ np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                P[i, j] = pt
                UV[i, j] = map_ehigh_uv(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
                row_w.append(bone_w(pt) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_box(self, center, half_xyz, rot3, bone_w, tile: str, sub_v=(0.0, 1.0), bevel: float = 0.14):
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.96, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.96, 0.90), (1.0, 0.002)]
        P = np.zeros((len(rows_y), len(c_pts), 3), dtype=np.float64)
        UV = np.zeros((len(rows_y), len(c_pts), 2), dtype=np.float64)
        Wg = []
        for r_i, (yf, sf) in enumerate(rows_y):
            row_w = []
            for c_i, (xf, zf) in enumerate(c_pts):
                wp = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = wp
                UV[r_i, c_i] = map_ehigh_uv(tile, c_i / float(len(c_pts) - 1), (yf + 1.0) * 0.5, sub_v=sub_v)
                row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_torus(self, center, normal_axis, major_r: float, minor_r: float, bone_w,
                  tile: str, sub_v=(0.04, 0.48), n_maj: int = 12, n_min: int = 6):
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        ref = np.array([0.0, 1.0, 0.0]) if abs(n_ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u_ax = normalize(np.cross(ref, n_ax))
        v_ax = normalize(np.cross(n_ax, u_ax))
        nr, nc = n_maj + 1, n_min + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        a_maj = np.linspace(0.0, TAU, nr); a_maj[-1] = 0.0
        a_min = np.linspace(0.0, TAU, nc); a_min[-1] = 0.0
        for i, th in enumerate(a_maj):
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            rc = ctr + major_r * radial
            for j, ph in enumerate(a_min):
                P[i, j] = rc + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
                UV[i, j] = map_ehigh_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=True)

    def add_harness_band(self, ring_fn, width: float, thick: float, weight_fn, tile: str, sub_v=(0.04, 0.48), n_u: int = 16):
        us = np.linspace(0.0, TAU, n_u + 1); us[-1] = 0.0
        prof = [(-0.5, -0.2), (-0.5, 1.0), (0.5, 1.0), (0.5, -0.2), (-0.5, -0.2)]
        nr, nc = n_u + 1, len(prof)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        pts = np.array([ring_fn(a) for a in us], dtype=np.float64)
        tang = np.roll(pts[:-1], -1, axis=0) - np.roll(pts[:-1], 1, axis=0)
        tang = np.vstack([tang, tang[0:1]])
        for i in range(nr):
            t_vec = normalize(tang[i])
            p0 = pts[i]
            out_n = normalize(np.array([math.sin(us[i]), math.cos(us[i]) * 0.75, 0.22]))
            out_n = normalize(out_n - t_vec * np.dot(out_n, t_vec))
            side_b = normalize(np.cross(t_vec, out_n))
            wd = weight_fn(us[i], p0) if callable(weight_fn) else weight_fn
            Wg.append([wd] * nc)
            for j, (sw, st) in enumerate(prof):
                P[i, j] = p0 + side_b * (sw * width) + out_n * (st * thick)
                UV[i, j] = map_ehigh_uv(tile, (i / float(n_u)) * 2.0 % 1.0, sw + 0.5, sub_v=sub_v)
        self.add_grid(P, UV, Wg, closed_u=False, flip=False)

    def add_drape_sheet(self, z_vals, u_vals, surf_fn, thick: float, weight_fn, tile: str, sub_v=(0.02, 0.98)):
        nz, nu = len(z_vals), len(u_vals)
        for is_bot in (False, True):
            P = np.zeros((nz, nu, 3), dtype=np.float64)
            UV = np.zeros((nz, nu, 2), dtype=np.float64)
            Wg = []
            for i, z in enumerate(z_vals):
                sz = i / max(1.0, float(nz - 1))
                row_w = []
                for j, u in enumerate(u_vals):
                    pt, out_n = surf_fn(z, u, sz)
                    p_fin = pt + out_n * (-thick if is_bot else 0.0)
                    P[i, j] = p_fin
                    UV[i, j] = map_ehigh_uv(tile, (u + 1.0) * 0.5, sz, sub_v=sub_v)
                    row_w.append(weight_fn(p_fin) if callable(weight_fn) else weight_fn)
                Wg.append(row_w)
            self.add_grid(P, UV, Wg, closed_u=False, flip=(not is_bot))

    def add_open_basket(self, center, top_rx: float, top_rz: float, bot_rx: float, bot_rz: float,
                        height: float, wall_t: float, rot3, bone_w, tile: str, sub_v=(0.54, 0.98), n_seg: int = 12):
        ctr = np.asarray(center, dtype=np.float64)
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        prof = [
            (0.002 * bot_rx, 0.002 * bot_rz, -0.5 * height, 0.0),
            (bot_rx,         bot_rz,         -0.5 * height, 0.15),
            (0.5 * (bot_rx + top_rx), 0.5 * (bot_rz + top_rz), 0.0, 0.55),
            (top_rx,         top_rz,          0.5 * height, 0.92),
            (top_rx - wall_t, top_rz - wall_t, 0.5 * height, 0.98),
            (bot_rx * 0.84,  bot_rz * 0.84,  -0.30 * height, 0.30),
            (0.002 * bot_rx, 0.002 * bot_rz, -0.32 * height, 0.05),
        ]
        nr, nc = len(prof), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r_i, (rx, rz, yy_l, vv) in enumerate(prof):
            for c_i, a in enumerate(angs):
                lp = np.array([rx * math.sin(a), yy_l, rz * math.cos(a)])
                P[r_i, c_i] = ctr + R @ lp
                UV[r_i, c_i] = map_ehigh_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
        self.add_grid(P, UV, bone_w, closed_u=True, flip=True)

    def finalize(self, ground_snap: bool = False):
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI = np.concatenate(self.tri, axis=0).astype(np.uint32)
        if ground_snap:
            P[:, 1] -= float(P[:, 1].min())
        T = compute_lengyel_tangents(P, N, UV, TRI)
        return P, N, T, UV, JT, WT, TRI


def _add_3seg_highland_limb(acc: HighlandMeshBuilder, joints_3, radii_4, top_bone: str, limb_bones: List[str],
                            coat_tile: str, coat_sub_v, cloven: bool = False, paw: bool = False, feather_fetlock: bool = False):
    p0, p1, p2 = [np.asarray(p, dtype=np.float64) for p in joints_3]
    r0, r1, r2, r_hf = radii_4
    rings = []
    for k in range(5):
        u = k / 4.0
        c = p0 * (1.0 - u) + p1 * u
        sw = 1.0 + 0.12 * math.sin(math.pi * u)
        w_top = max(0.0, 0.40 * (1.0 - u / 0.45))
        w_lo = max(0.0, 0.35 * (u - 0.65) / 0.35)
        rings.append((c, (r0[0] * (1 - u) + r1[0] * u) * sw, (r0[1] * (1 - u) + r1[1] * u) * sw,
                      {top_bone: w_top, limb_bones[0]: 1.0 - w_top - w_lo, limb_bones[1]: w_lo}))
    for k in range(1, 5):
        u = k / 4.0
        c = p1 * (1.0 - u) + p2 * u
        fth = 1.24 if (feather_fetlock and k == 4) else 1.0
        w_up = max(0.0, 0.25 * (1.0 - u / 0.35))
        w_hf = max(0.0, 0.42 * (u - 0.65) / 0.35)
        rings.append((c, (r1[0] * (1 - u) + r2[0] * u) * fth, (r1[1] * (1 - u) + r2[1] * u) * fth,
                      {limb_bones[0]: w_up, limb_bones[1]: 1.0 - w_up - w_hf, limb_bones[2]: w_hf}))

    n_seg = 10
    nc = n_seg + 1
    angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
    P = np.zeros((len(rings), nc, 3), dtype=np.float64)
    UV = np.zeros((len(rings), nc, 2), dtype=np.float64)
    Wg = []
    for r_i, (ctr, rx, rz, wd) in enumerate(rings):
        Wg.append([wd] * nc)
        for c_i, a in enumerate(angs):
            P[r_i, c_i] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
            UV[r_i, c_i] = map_ehigh_uv(coat_tile, c_i / float(n_seg), r_i / float(len(rings) - 1), sub_v=coat_sub_v)
    acc.add_grid(P, UV, Wg, closed_u=True, flip=True)

    z_fwd = 0.028 if paw else 0.020
    f_tile = coat_tile if paw else "hoof_beak_talon"
    f_sub = coat_sub_v if paw else (0.04, 0.48)
    f_rings = [
        (p2, r2[0] * 0.96, r2[1] * 0.96, 0.0, {limb_bones[1]: 0.25, limb_bones[2]: 0.75}),
        (np.array([p2[0], 0.024, p2[2] + z_fwd * 0.6]), r_hf[0], r_hf[1], z_fwd * 0.4, {limb_bones[2]: 1.0}),
        (np.array([p2[0], 0.000, p2[2] + z_fwd * 0.85]), r_hf[0] * 1.02, r_hf[1] * 1.06, z_fwd * 0.4, {limb_bones[2]: 1.0}),
        (np.array([p2[0], 0.000, p2[2] + z_fwd * 0.85]), 0.002, 0.002, 0.0, {limb_bones[2]: 1.0}),
    ]
    Pf = np.zeros((len(f_rings), nc, 3), dtype=np.float64)
    UVf = np.zeros((len(f_rings), nc, 2), dtype=np.float64)
    Wgf = []
    for r_i, (ctr, rx, rz, zt, wd) in enumerate(f_rings):
        Wgf.append([wd] * nc)
        for c_i, a in enumerate(angs):
            sa, ca = math.sin(a), math.cos(a)
            cleft = 1.0 - (0.28 * math.exp(-((sa / 0.26) ** 2)) if (cloven and ca > 0.35 and r_i in (1, 2)) else 0.0)
            Pf[r_i, c_i] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (zt if ca > 0 else 0.0)) * cleft])
            UVf[r_i, c_i] = map_ehigh_uv(f_tile, c_i / float(n_seg), r_i / 3.0, sub_v=f_sub)
    acc.add_grid(Pf, UVf, Wgf, closed_u=True, flip=True)


# ==============================================================================
# 4. Deliverable #1: Stage B3 Donkey Qirba Panniers (`Slot_Tack_QirbaFull` / `Empty`)
# ==============================================================================

DONKEY_BONE_NAMES_25 = [
    "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "EarL", "EarR",
    "Tail1", "Tail2", "Tail3",
    "FrontL_Upper", "FrontL_Lower", "FrontL_Hoof",
    "FrontR_Upper", "FrontR_Lower", "FrontR_Hoof",
    "BackL_Upper", "BackL_Lower", "BackL_Hoof",
    "BackR_Upper", "BackR_Lower", "BackR_Hoof",
    "Socket_LeadRope",
    "Socket_Halter",
]


def _build_donkey_curved_pack_frame(t: HighlandMeshBuilder):
    """Curved hardwood pack-frame slung across the rigged donkey's back (`withers = 1.08 m`)."""
    S = 1.08 / 1.32
    L_sc = 0.83
    bw = 1.06
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    zs = np.linspace(-0.41 * L_sc, 0.24 * L_sc, 9)
    us = np.linspace(-1.0, 1.0, 13)

    def pad_surf(z, u, sz):
        ang = u * 1.26
        pt = np.array([0.278 * S * bw * math.sin(ang), 1.03 * S + 0.268 * S * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t.add_drape_sheet(zs, us, pad_surf, 0.018, w_sad, "guari_ritual_wool", sub_v=(0.54, 0.98))

    # Curved seasoned hardwood pack-frame arches (fore & aft) + longitudinal side bars
    for zc in (-0.25, 0.13):
        arch_pts = catmull_rom([
            [-0.255, 0.92, zc], [-0.18, 1.11, zc], [0.0, 1.19, zc], [0.18, 1.11, zc], [0.255, 0.92, zc]
        ], 9)
        t.add_tube(arch_pts, [[0.018, 0.016]] * 9, w_sad, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)
    for s in (-1.0, 1.0):
        for yh, xh in ((0.96, 0.245), (1.09, 0.195)):
            t.add_tube([[s * xh, yh, -0.32], [s * xh, yh, 0.20]],
                       [[0.016, 0.016], [0.016, 0.016]], w_sad, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)

    # Leather girth & halter noseband + ring at Socket_Halter
    t.add_harness_band(
        lambda a: [0.278 * S * bw * math.sin(a), 1.02 * S + 0.272 * S * math.cos(a), -0.05],
        width=0.052, thick=0.013, weight_fn=w_sad, tile="oxhide_rawhide", sub_v=(0.04, 0.44), n_u=14,
    )
    t.add_torus([0.0, 1.026, 0.922], [1.0, 0.0, 0.0], 0.020, 0.005, "Head", "iron_charcoal", sub_v=(0.04, 0.48), n_maj=8, n_min=5)


def _add_goatskin_qirba(t: HighlandMeshBuilder, top_pos, axis_dir, side_sign: float, full: bool, bone_w):
    """Sculpted whole-goatskin *qirba* water-skin: plump distended when `full=True`, flat collapsed slack hide when `full=False`."""
    p0 = np.asarray(top_pos, dtype=np.float64)
    ax = normalize(axis_dir)
    if full:
        length = 0.41
        w = 0.118
        hs = [0.0, 0.05 * length, 0.18 * length, 0.46 * length, 0.78 * length, 0.95 * length, 1.00 * length]
        rs = [
            [0.016, 0.016],
            [0.024, 0.022],
            [0.46 * w, 0.40 * w],
            [0.92 * w, 0.82 * w],
            [1.04 * w, 0.92 * w],
            [0.68 * w, 0.60 * w],
            [0.14 * w, 0.12 * w],
        ]
        t.add_tube([p0 + ax * h for h in hs], rs, bone_w, "oxhide_rawhide", sub_v=(0.52, 0.98), n_seg=10, up_hint=(0.0, 0.0, 1.0))
        # Tied goatskin leg-stump nubs at lower corners + cord-tied neck & wooden bung plug
        for dz_leg in (-0.065, 0.065):
            stump = p0 + ax * (0.84 * length) + np.array([side_sign * 0.045, -0.02, dz_leg])
            t.add_tube([stump, stump + np.array([side_sign * 0.035, -0.042, dz_leg * 0.35])],
                       [[0.024, 0.022], [0.010, 0.010]], bone_w, "oxhide_rawhide", sub_v=(0.52, 0.98), n_seg=6)
        t.add_torus(p0 + ax * 0.024, ax, 0.024, 0.006, bone_w, "highland_cordage", sub_v=(0.05, 0.95), n_maj=8, n_min=5)
        t.add_tube([p0 - ax * 0.024, p0 + ax * 0.018], [[0.012, 0.012], [0.015, 0.015]],
                   bone_w, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)
    else:
        # Flat, deflated, slack-creased empty goatskin qirba hanging limp against saddle flank!
        length = 0.43
        hs = np.linspace(0.0, length, 8)
        centers = [p0 + ax * h + np.array([-side_sign * 0.028 * math.sin(math.pi * (h / length)), 0.0, 0.0]) for h in hs]
        # Thin pancake cross-section (rx ~ 0.018m across flank normal, rz ~ 0.105m broad slack hide width!)
        rs = [
            [0.013, 0.015],
            [0.016, 0.038],
            [0.019, 0.078],
            [0.021, 0.108],
            [0.020, 0.118],
            [0.018, 0.106],
            [0.015, 0.072],
            [0.008, 0.026],
        ]

        def crease_prof(s, a, dx, dy):
            # Soft longitudinal slack-hide folds on deflated skin
            fold = 1.0 + 0.22 * math.cos(3.0 * a) * math.sin(math.pi * s)
            return dx * fold, dy

        t.add_tube(centers, rs, bone_w, "oxhide_rawhide", sub_v=(0.52, 0.98), n_seg=10,
                   profile_fn=crease_prof, up_hint=(0.0, 0.0, 1.0))
        # Limp empty leg-tabs & loose neck cord
        for dz_leg in (-0.068, 0.068):
            stump = centers[-2] + np.array([0.0, -0.01, dz_leg])
            t.add_tube([stump, stump + np.array([0.0, -0.045, dz_leg * 0.2])],
                       [[0.010, 0.018], [0.006, 0.010]], bone_w, "oxhide_rawhide", sub_v=(0.52, 0.98), n_seg=6)
        t.add_torus(p0 + ax * 0.022, ax, 0.018, 0.005, bone_w, "highland_cordage", sub_v=(0.05, 0.95), n_maj=8, n_min=5)


def build_donkey_qirba_panniers(full: bool):
    """Build `Slot_Tack_QirbaFull` (`full=True`) or `Slot_Tack_QirbaEmpty` (`full=False`) on `donkey_Skeleton`."""
    t = HighlandMeshBuilder(DONKEY_BONE_NAMES_25)
    _build_donkey_curved_pack_frame(t)
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    for s in (-1.0, 1.0):
        # Two goatskin qirba water-skins slung fore & aft on either flank of the curved wooden pack-frame!
        for z_off, tilt_z in ((-0.20, -0.05), (0.08, 0.05)):
            q_top = np.array([s * 0.225, 1.055, z_off])
            q_dir = np.array([s * (0.30 if full else 0.14), -0.94, tilt_z])
            _add_goatskin_qirba(t, q_top, q_dir, side_sign=s, full=full, bone_w=w_sad)
            # Rope sling over top cross-bar
            t.add_tube([[s * 0.16, 1.13, z_off], q_top + np.array([s * 0.01, -0.02, 0.0])],
                       [[0.009, 0.009], [0.009, 0.009]], w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_seg=5)

    return t.finalize()


# ==============================================================================
# 5. Deliverable #2: Rigged Llama (`llama` / `llama_rigged` — Guari & Apu's Pasture)
# ==============================================================================

LLAMA_BONES: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
    ("Pelvis",          None,             ( 0.000, 0.980, -0.460)),
    ("Spine",           "Pelvis",         ( 0.000, 1.000, -0.030)),
    ("Chest",           "Spine",          ( 0.000, 0.980,  0.370)),
    ("Neck1",           "Chest",          ( 0.000, 1.070,  0.470)),
    ("Neck2",           "Neck1",          ( 0.000, 1.290,  0.535)),
    ("Neck3",           "Neck2",          ( 0.000, 1.500,  0.575)),
    ("Head",            "Neck3",          ( 0.000, 1.640,  0.615)),
    ("Jaw",             "Head",           ( 0.000, 1.585,  0.680)),
    ("EarL",            "Head",           ( 0.062, 1.705,  0.590)),
    ("EarR",            "Head",           (-0.062, 1.705,  0.590)),
    ("Socket_Halter",   "Head",           ( 0.000, 1.545,  0.745)),
    ("Socket_LeadRope", "Head",           ( 0.000, 1.540,  0.755)),
    ("Tail1",           "Pelvis",         ( 0.000, 1.010, -0.660)),
    ("Tail2",           "Tail1",          ( 0.000, 0.870, -0.760)),
    # 4-segment couching forelegs
    ("FrontL_Upper",    "Chest",          ( 0.135, 0.880,  0.380)),
    ("FrontL_Forearm",  "FrontL_Upper",   ( 0.132, 0.620,  0.340)),
    ("FrontL_Carpus",   "FrontL_Forearm", ( 0.128, 0.330,  0.375)),
    ("FrontL_Foot",     "FrontL_Carpus",  ( 0.128, 0.065,  0.395)),
    ("FrontR_Upper",    "Chest",          (-0.135, 0.880,  0.380)),
    ("FrontR_Forearm",  "FrontR_Upper",   (-0.132, 0.620,  0.340)),
    ("FrontR_Carpus",   "FrontR_Forearm", (-0.128, 0.330,  0.375)),
    ("FrontR_Foot",     "FrontR_Carpus",  (-0.128, 0.065,  0.395)),
    # 4-segment couching hindlegs
    ("BackL_Thigh",     "Pelvis",         ( 0.145, 0.900, -0.450)),
    ("BackL_Stifle",    "BackL_Thigh",    ( 0.142, 0.620, -0.370)),
    ("BackL_Hock",      "BackL_Stifle",   ( 0.136, 0.340, -0.495)),
    ("BackL_Foot",      "BackL_Hock",     ( 0.136, 0.065, -0.455)),
    ("BackR_Thigh",     "Pelvis",         (-0.145, 0.900, -0.450)),
    ("BackR_Stifle",    "BackR_Thigh",    (-0.142, 0.620, -0.370)),
    ("BackR_Hock",      "BackR_Stifle",   (-0.136, 0.340, -0.495)),
    ("BackR_Foot",      "BackR_Hock",     (-0.136, 0.065, -0.455)),
]


def _add_4seg_llama_limb(acc: HighlandMeshBuilder, joints_4, radii_4, top_bone: str, limb_bones: List[str]):
    p0, p1, p2, p3 = [np.asarray(p, dtype=np.float64) for p in joints_4]
    r0, r1, r2, r3 = radii_4
    rings = []
    for k in range(5):
        u = k / 4.0
        c = p0 * (1.0 - u) + p1 * u
        fleece_fluff = 1.18 * (1.0 - u * 0.55)
        w_top = max(0.0, 0.42 * (1.0 - u / 0.45))
        w_b1 = max(0.0, 0.35 * (u - 0.65) / 0.35)
        rings.append((c, (r0[0] * (1 - u) + r1[0] * u) * fleece_fluff, (r0[1] * (1 - u) + r1[1] * u) * fleece_fluff,
                      {top_bone: w_top, limb_bones[0]: 1.0 - w_top - w_b1, limb_bones[1]: w_b1}, 0.25 + 0.30 * u))
    for k in range(1, 5):
        u = k / 4.0
        c = p1 * (1.0 - u) + p2 * u
        w_b0 = max(0.0, 0.28 * (1.0 - u / 0.35))
        w_b2 = max(0.0, 0.42 * (u - 0.65) / 0.35)
        rings.append((c, r1[0] * (1 - u) + r2[0] * u, r1[1] * (1 - u) + r2[1] * u,
                      {limb_bones[0]: w_b0, limb_bones[1]: 1.0 - w_b0 - w_b2, limb_bones[2]: w_b2}, 0.60 + 0.26 * u))
    for k in range(1, 5):
        u = k / 4.0
        c = p2 * (1.0 - u) + p3 * u
        w_b1 = max(0.0, 0.25 * (1.0 - u / 0.35))
        w_b3 = max(0.0, 0.45 * (u - 0.65) / 0.35)
        rings.append((c, r2[0] * (1 - u) + r3[0] * u, r2[1] * (1 - u) + r3[1] * u,
                      {limb_bones[1]: w_b1, limb_bones[2]: 1.0 - w_b1 - w_b3, limb_bones[3]: w_b3}, 0.86 + 0.10 * u))

    n_seg = 10
    nc = n_seg + 1
    angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
    P = np.zeros((len(rings), nc, 3), dtype=np.float64)
    UV = np.zeros((len(rings), nc, 2), dtype=np.float64)
    Wg = []
    for r_i, (ctr, rx, rz, wd, vv) in enumerate(rings):
        Wg.append([wd] * nc)
        for c_i, a in enumerate(angs):
            P[r_i, c_i] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
            UV[r_i, c_i] = map_ehigh_uv("llama_coat", c_i / float(n_seg), vv, sub_v=(0.02, 0.98))
    acc.add_grid(P, UV, Wg, closed_u=True, flip=True)

    # Cloven 2-toed Andean camelid padded foot resting flush on y = 0.000 m
    zc = p3[2] + 0.022
    pad_rings = [
        (p3,                             r3[0] * 0.96, r3[1] * 0.96, 0.00,  {limb_bones[2]: 0.25, limb_bones[3]: 0.75}),
        (np.array([p3[0], 0.026, zc]),   0.044,        0.056,        0.016, {limb_bones[3]: 1.0}),
        (np.array([p3[0], 0.000, zc]),   0.046,        0.060,        0.018, {limb_bones[3]: 1.0}),
        (np.array([p3[0], 0.000, zc]),   0.002,        0.002,        0.00,  {limb_bones[3]: 1.0}),
    ]
    Pf = np.zeros((len(pad_rings), nc, 3), dtype=np.float64)
    UVf = np.zeros((len(pad_rings), nc, 2), dtype=np.float64)
    Wgf = []
    for r_i, (ctr, rx, rz, zt, wd) in enumerate(pad_rings):
        Wgf.append([wd] * nc)
        for c_i, a in enumerate(angs):
            sa, ca = math.sin(a), math.cos(a)
            cleft = 1.0 - (0.30 * math.exp(-((sa / 0.25) ** 2)) if (ca > 0.35 and r_i in (1, 2)) else 0.0)
            Pf[r_i, c_i] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (zt if ca > 0 else 0.0)) * cleft])
            UVf[r_i, c_i] = map_ehigh_uv("hoof_beak_talon", c_i / float(n_seg), r_i / 3.0, sub_v=(0.04, 0.48))
    acc.add_grid(Pf, UVf, Wgf, closed_u=True, flip=True)


def _llama_body_weights(pt: np.ndarray, s_hint: float) -> Dict[str, float]:
    z = float(pt[2])
    if s_hint > 0.78:
        return {"Head": 1.0}
    if s_hint > 0.66:
        u = float(smoothstep(0.66, 0.78, s_hint))
        return {"Neck3": 1.0 - u, "Head": u}
    if s_hint > 0.54:
        u = float(smoothstep(0.54, 0.66, s_hint))
        return {"Neck2": 1.0 - u, "Neck3": u}
    if s_hint > 0.43:
        u = float(smoothstep(0.43, 0.54, s_hint))
        return {"Neck1": 1.0 - u, "Neck2": u}
    if s_hint > 0.34:
        u = float(smoothstep(0.34, 0.43, s_hint))
        return {"Chest": 1.0 - u, "Neck1": u}
    if z < -0.25:
        u = float(smoothstep(-0.62, -0.25, z))
        return {"Pelvis": 1.0 - u, "Spine": u}
    if z < 0.20:
        u = float(smoothstep(-0.25, 0.20, z))
        return {"Spine": 1.0 - u, "Chest": u}
    return {"Chest": 1.0}


def build_llama() -> Dict:
    bnames = [b[0] for b in LLAMA_BONES]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in LLAMA_BONES}
    acc = HighlandMeshBuilder(bnames)

    # Tall upright Andean camelid neck & woolly fleece back (withers = 0.98 + 0.185 = 1.165 m, straight humpless back!)
    knots = [
        [0.0, 0.99, -0.66, 0.10, 0.11],
        [0.0, 1.00, -0.46, 0.19, 0.19],
        [0.0, 1.00, -0.06, 0.22, 0.21],
        [0.0, 0.99,  0.34, 0.20, 0.21],  # Plush woolly chest/withers (~1.17 m)
        [0.0, 1.08,  0.48, 0.145, 0.165],
        [0.0, 1.28,  0.54, 0.115, 0.130], # Tall upright woolly neck column!
        [0.0, 1.50,  0.58, 0.098, 0.112],
        [0.0, 1.64,  0.62, 0.088, 0.098], # Poll / cranium
        [0.0, 1.65,  0.71, 0.066, 0.074],
        [0.0, 1.60,  0.79, 0.044, 0.050],
        [0.0, 1.57,  0.84, 0.032, 0.036], # Split camelid upper lip!
    ]
    sp = catmull_rom(knots, 30)

    def llama_v(s, a, pt):
        ca = math.cos(a)
        # Map muzzle (s > 0.80) to dark short hair (v~0.90); chest/neck/belly (ca < -0.15 or neck) to silver-cream wool (v~0.66); dorsal saddle to camel-brown (v~0.24)!
        if s > 0.81:
            return 0.88
        w_cream = float(smoothstep(0.38, 0.56, s)) * 0.75 + float(smoothstep(-0.05, -0.55, ca)) * 0.85
        w_cream = min(1.0, w_cream)
        return 0.22 * (1.0 - w_cream) + 0.66 * w_cream

    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: (lambda a, pt, sh=s: _llama_body_weights(pt, sh)),
                 "llama_coat", sub_v=(0.02, 0.98), n_seg=16, v_fn=llama_v)

    # Articulated lower jaw (`Jaw`)
    acc.add_tube([[0.0, 1.585, 0.66], [0.0, 1.555, 0.76], [0.0, 1.545, 0.825]],
                 [[0.044, 0.034], [0.032, 0.026], [0.022, 0.018]],
                 "Jaw", "llama_coat", sub_v=(0.84, 0.98), n_seg=6)

    # Characteristic tall inward-curved BANANA EARS (`EarL`, `EarR`) + large dark camelid eyes!
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.068, 1.655, 0.695], [0.016, 0.018, 0.022], "Head", "highland_eyes", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        # Banana curve: flares slightly outward mid-shaft then curves gracefully inward at tip!
        ear_pts = catmull_rom([
            ep,
            ep + np.array([s * 0.028, 0.065, -0.005]),
            ep + np.array([s * 0.024, 0.125,  0.005]),
            ep + np.array([s * 0.004, 0.172,  0.016]),
        ], 8)
        acc.add_tube(ear_pts, [[0.022, 0.014], [0.026, 0.014], [0.028, 0.014], [0.026, 0.013],
                               [0.022, 0.012], [0.017, 0.010], [0.011, 0.008], [0.006, 0.005]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 3.0), b: min(1.0, u * 3.0)},
                     "llama_coat", sub_v=(0.15, 0.48), n_seg=8)

    # Fluffy curved llama tail (`Tail1`, `Tail2`)
    t_pts = catmull_rom([
        [0.0, 1.01, -0.66, 0.055, 0.055],
        [0.0, 0.94, -0.75, 0.062, 0.058],
        [0.0, 0.84, -0.78, 0.054, 0.050],
        [0.0, 0.77, -0.76, 0.026, 0.024],
    ], 8)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2"]),
                 "llama_coat", sub_v=(0.08, 0.46), n_seg=8)

    # 4 Articulated 4-segment couching legs
    for pre in ("FrontL", "FrontR"):
        _add_4seg_llama_limb(
            acc,
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Forearm"], jmap[f"{pre}_Carpus"], jmap[f"{pre}_Foot"]],
            [(0.085, 0.096), (0.048, 0.055), (0.032, 0.036), (0.028, 0.032)],
            top_bone="Chest",
            limb_bones=[f"{pre}_Upper", f"{pre}_Forearm", f"{pre}_Carpus", f"{pre}_Foot"],
        )
    for pre in ("BackL", "BackR"):
        _add_4seg_llama_limb(
            acc,
            [jmap[f"{pre}_Thigh"], jmap[f"{pre}_Stifle"], jmap[f"{pre}_Hock"], jmap[f"{pre}_Foot"]],
            [(0.098, 0.115), (0.056, 0.066), (0.032, 0.038), (0.028, 0.032)],
            top_bone="Pelvis",
            limb_bones=[f"{pre}_Thigh", f"{pre}_Stifle", f"{pre}_Hock", f"{pre}_Foot"],
        )

    # --- Tack 1: `Slot_Tack_GuariPack` (Moche alforja blanket + rope-lashed chuño sacks + sealed stone stirrup-spout honey jars) ---
    t_pack = HighlandMeshBuilder(bnames)
    w_sad = {"Spine": 0.65, "Chest": 0.35}
    zs_g = np.linspace(-0.38, 0.30, 10)
    us_g = np.linspace(-1.0, 1.0, 13)

    def alforja_surf(z, u, sz):
        ang = u * 1.30
        pt = np.array([0.232 * math.sin(ang), 0.99 + 0.222 * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    t_pack.add_drape_sheet(zs_g, us_g, alforja_surf, 0.018, w_sad, "guari_moche_weave", sub_v=(0.02, 0.98))

    # Braided Guari cochineal-red head-halter + silver halter ring at Socket_Halter
    t_pack.add_harness_band(
        lambda a: [0.050 * math.sin(a), 1.595 + 0.058 * math.cos(a), 0.745],
        width=0.020, thick=0.007, weight_fn={"Head": 0.8, "Jaw": 0.2}, tile="guari_moche_weave", sub_v=(0.10, 0.90), n_u=10,
    )
    t_pack.add_torus([0.0, 1.545, 0.745], [1.0, 0.0, 0.0], 0.018, 0.0045, "Head", "silver_turquoise", sub_v=(0.04, 0.55), n_maj=8, n_min=5)

    for s in (-1.0, 1.0):
        # Woven Moche *alforja* side saddlebag pocket + crimson wool fringe tassels
        t_pack.add_box([s * 0.245, 0.92, -0.04], [0.068, 0.145, 0.22], rot_z(-s * 0.14),
                       w_sad, "guari_moche_weave", sub_v=(0.04, 0.96), bevel=0.22)
        for dz_t in (-0.15, 0.0, 0.15):
            t_pack.add_tube([[s * 0.265, 0.78, -0.04 + dz_t], [s * 0.28, 0.68, -0.04 + dz_t]],
                            [[0.012, 0.012], [0.020, 0.020]], w_sad, "guari_ritual_wool", sub_v=(0.04, 0.46), n_seg=6)

        # Rope-lashed plump burlap *chuño* sack perched high on upper flank!
        sx, sy, sz = s * 0.185, 1.15, -0.13
        R_s = rot_z(-s * 0.36)
        t_pack.add_box([sx, sy, sz], [0.105, 0.088, 0.175], R_s, w_sad, "guari_ritual_wool", sub_v=(0.54, 0.98), bevel=0.34)
        for dz_l in (-0.08, 0.08):
            t_pack.add_torus(np.array([sx, sy, sz + dz_l]), [0.0, 0.0, 1.0], 0.102, 0.008, w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_maj=10, n_min=5)

        # Sealed carved-stone Moche stirrup-spout tower-honey jar lashed forward of the chuño sack!
        jx, jy, jz = s * 0.235, 1.04, 0.14
        j_ax = normalize([s * 0.22, 1.0, 0.0])
        j_base = np.array([jx, jy - 0.10, jz])
        hs_j = [0.0, 0.02, 0.08, 0.15, 0.20, 0.22]
        rs_j = [[0.045, 0.045], [0.072, 0.072], [0.085, 0.085], [0.074, 0.074], [0.042, 0.042], [0.010, 0.010]]
        t_pack.add_tube([j_base + j_ax * h for h in hs_j], rs_j, w_sad, "stone_honey_jar", sub_v=(0.04, 0.50), n_seg=10)
        # Signature Moche stirrup-arch handle & wax-sealed top spout!
        arch_j = catmull_rom([
            j_base + j_ax * 0.17 + np.array([0.0, 0.0, -0.048]),
            j_base + j_ax * 0.26 + np.array([0.0, 0.0, -0.032]),
            j_base + j_ax * 0.28,
            j_base + j_ax * 0.26 + np.array([0.0, 0.0,  0.032]),
            j_base + j_ax * 0.17 + np.array([0.0, 0.0,  0.048]),
        ], 9)
        t_pack.add_tube(arch_j, [[0.011, 0.011]] * 9, w_sad, "stone_honey_jar", sub_v=(0.04, 0.50), n_seg=6)
        t_pack.add_tube([j_base + j_ax * 0.27, j_base + j_ax * 0.33], [[0.016, 0.016], [0.018, 0.018]],
                        w_sad, "stone_honey_jar", sub_v=(0.04, 0.50), n_seg=8)
        t_pack.add_torus(j_base + j_ax * 0.10, j_ax, 0.086, 0.008, w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_maj=10, n_min=5)

    # Transverse cairn-nettle cinch rope binding the Guari load
    cinch = catmull_rom([[-0.29, 0.96, -0.06], [-0.20, 1.25, -0.06], [0.0, 1.24, -0.06], [0.20, 1.25, -0.06], [0.29, 0.96, -0.06]], 11)
    t_pack.add_tube(cinch, [[0.011, 0.011]] * 11, w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_seg=6)

    # --- Tack 2: `Slot_Tack_DoubleDarkOffering` (Ceremonial cochineal ear-tassels, wool neck garland & hammered sheet-silver chest breastband) ---
    t_off = HighlandMeshBuilder(bnames)
    # 1. Ceremonial cochineal-red & sulfur-yellow wool ear-tassels (*tikas*) weighted directly to `EarL` & `EarR`!
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        ep = jmap[eb]
        for u_ear, drop in ((0.48, 0.095), (0.82, 0.085)):
            p_att = ep + np.array([s * 0.024 * (1.0 - 0.5 * u_ear), 0.165 * u_ear, 0.01 * u_ear])
            t_off.add_ellipsoid(p_att, [0.018, 0.018, 0.018], eb, "guari_ritual_wool", sub_v=(0.04, 0.46), n_lat=6, n_lon=8)
            t_off.add_tube([p_att, p_att + np.array([s * 0.018, -drop, 0.0])],
                           [[0.012, 0.012], [0.024, 0.024]], eb, "guari_ritual_wool", sub_v=(0.04, 0.46), n_seg=6)

    # 2. Lush ceremonial cochineal-red & yellow wool pom-pom neck garland around `Neck1`/`Neck2`
    for yn, zn, rx_n, rz_n, wb_n in (
        (1.38, 0.555, 0.125, 0.140, {"Neck2": 0.65, "Neck3": 0.35}),
        (1.20, 0.515, 0.145, 0.162, {"Neck1": 0.60, "Neck2": 0.40}),
    ):
        t_off.add_harness_band(
            lambda a, rx=rx_n, yn_=yn, zn_=zn, rz=rz_n: [rx * math.sin(a), yn_ - 0.03 * math.cos(a), zn_ + rz * math.cos(a)],
            width=0.034, thick=0.014, weight_fn=wb_n, tile="guari_ritual_wool", sub_v=(0.04, 0.46), n_u=14,
        )
        for ang_p in np.linspace(-2.2, 2.2, 7):
            px = (rx_n + 0.018) * math.sin(ang_p)
            py = yn - 0.03 * math.cos(ang_p) - 0.025
            pz = zn + (rz_n + 0.018) * math.cos(ang_p)
            t_off.add_ellipsoid([px, py, pz], [0.026, 0.028, 0.026], wb_n, "guari_ritual_wool", sub_v=(0.04, 0.46), n_lat=6, n_lon=8)

    # 3. Hammered sheet-silver Moche chest breastband (*Apu's sweat*) + embossed owl-warrior pectoral roundel & turquoise inlays!
    w_chest_band = {"Chest": 0.65, "Neck1": 0.35}
    br_pts = catmull_rom([
        [-0.215, 1.06, 0.22], [-0.185, 0.97, 0.44], [0.0, 0.92, 0.565], [0.185, 0.97, 0.44], [0.215, 1.06, 0.22]
    ], 13)
    t_off.add_tube(br_pts, [[0.014, 0.046]] * 13, w_chest_band, "silver_turquoise", sub_v=(0.04, 0.56), n_seg=8)
    # Central hammered sheet-silver owl-warrior disc & dangling crescent plaques + turquoise bosses!
    t_off.add_ellipsoid([0.0, 0.915, 0.578], [0.072, 0.072, 0.018], w_chest_band, "silver_turquoise", sub_v=(0.04, 0.56), n_lat=8, n_lon=12)
    t_off.add_ellipsoid([0.0, 0.915, 0.592], [0.026, 0.026, 0.012], w_chest_band, "silver_turquoise", sub_v=(0.66, 0.96), n_lat=6, n_lon=8)
    for dx_p in (-0.11, -0.055, 0.0, 0.055, 0.11):
        pz_p = 0.565 - 0.45 * abs(dx_p)
        py_p = 0.855 + 0.22 * abs(dx_p)
        t_off.add_box([dx_p, py_p - 0.035, pz_p], [0.020, 0.032, 0.006], rot_y(dx_p * 1.8),
                      w_chest_band, "silver_turquoise", sub_v=(0.04, 0.56), bevel=0.20)
    # Ceremonial Moche altar back-cloth & silver halter nose-crescent
    zs_o = np.linspace(-0.28, 0.20, 7)
    us_o = np.linspace(-1.0, 1.0, 11)
    t_off.add_drape_sheet(
        zs_o, us_o,
        lambda z, u, sz: (np.array([0.228 * math.sin(u * 1.05), 0.99 + 0.220 * math.cos(u * 1.05), z]),
                          normalize([math.sin(u * 1.05), math.cos(u * 1.05), 0.0])),
        0.015, w_sad, "guari_moche_weave", sub_v=(0.04, 0.96),
    )
    t_off.add_harness_band(
        lambda a: [0.050 * math.sin(a), 1.595 + 0.058 * math.cos(a), 0.745],
        width=0.022, thick=0.008, weight_fn="Head", tile="silver_turquoise", sub_v=(0.04, 0.56), n_u=10,
    )

    return {
        "name": "llama",
        "kind": "llama",
        "aliases": ["llama_rigged"],
        "bones": LLAMA_BONES,
        "sockets": ["Socket_Halter", "Socket_LeadRope"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {
            "Slot_Tack_GuariPack":          t_pack.finalize(),
            "Slot_Tack_DoubleDarkOffering": t_off.finalize(),
        },
        "hitch": [0.0, 1.02, 0.48],
        "walk_speed": 1.35,
    }


# ==============================================================================
# 6. Deliverable #3: Rigged Vicuña (`vicuna` / `vicuna_rigged` — Wild Apu's Pasture)
# ==============================================================================

def build_vicuna() -> Dict:
    """Gracile wild high-puna camelid (~0.88 m shoulder, ~1.35 m head height) with cinnamon-gold coat & silky white chest bib."""
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Pelvis",        None,     ( 0.000, 0.760, -0.340)),
        ("Spine",         "Pelvis", ( 0.000, 0.770, -0.020)),
        ("Chest",         "Spine",  ( 0.000, 0.760,  0.280)),
        ("Neck1",         "Chest",  ( 0.000, 0.840,  0.360)),
        ("Neck2",         "Neck1",  ( 0.000, 1.040,  0.415)),
        ("Neck3",         "Neck2",  ( 0.000, 1.200,  0.455)),
        ("Head",          "Neck3",  ( 0.000, 1.300,  0.495)),
        ("Jaw",           "Head",   ( 0.000, 1.255,  0.545)),
        ("EarL",          "Head",   ( 0.046, 1.350,  0.475)),
        ("EarR",          "Head",   (-0.046, 1.350,  0.475)),
        ("Socket_Halter", "Head",   ( 0.000, 1.225,  0.595)),
        ("Tail1",         "Pelvis", ( 0.000, 0.780, -0.490)),
        ("Tail2",         "Tail1",  ( 0.000, 0.670, -0.560)),
        ("FrontL_Upper",  "Chest",  ( 0.095, 0.690,  0.290)),
        ("FrontL_Lower",  "FrontL_Upper", ( 0.092, 0.360, 0.280)),
        ("FrontL_Hoof",   "FrontL_Lower", ( 0.092, 0.050, 0.295)),
        ("FrontR_Upper",  "Chest",  (-0.095, 0.690,  0.290)),
        ("FrontR_Lower",  "FrontR_Upper", (-0.092, 0.360, 0.280)),
        ("FrontR_Hoof",   "FrontR_Lower", (-0.092, 0.050, 0.295)),
        ("BackL_Upper",   "Pelvis", ( 0.102, 0.710, -0.330)),
        ("BackL_Lower",   "BackL_Upper",  ( 0.098, 0.370, -0.400)),
        ("BackL_Hoof",    "BackL_Lower",  ( 0.098, 0.050, -0.365)),
        ("BackR_Upper",   "Pelvis", (-0.102, 0.710, -0.330)),
        ("BackR_Lower",   "BackR_Upper",  (-0.098, 0.370, -0.400)),
        ("BackR_Hoof",    "BackR_Lower",  (-0.098, 0.050, -0.365)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = HighlandMeshBuilder(bnames)

    # Shoulder apex = 0.76 + 0.12 = 0.88 m exact! Head crown = 1.35 m (+ alert ears to 1.45 m)!
    knots = [
        [0.0, 0.77, -0.49, 0.070, 0.078],
        [0.0, 0.78, -0.34, 0.125, 0.130],
        [0.0, 0.77, -0.02, 0.135, 0.138],
        [0.0, 0.76,  0.28, 0.120, 0.122],  # y_top = 0.882 m shoulder!
        [0.0, 0.85,  0.37, 0.082, 0.092],
        [0.0, 1.04,  0.42, 0.062, 0.070],
        [0.0, 1.21,  0.46, 0.055, 0.062],
        [0.0, 1.30,  0.50, 0.056, 0.062],  # y_top = 1.36 m crown!
        [0.0, 1.29,  0.58, 0.042, 0.046],
        [0.0, 1.25,  0.65, 0.025, 0.028],
    ]
    sp = catmull_rom(knots, 26)
    body_chain = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Neck3", "Head", "Head"]

    def vic_v(s, a, pt):
        ca = math.cos(a)
        # White underbelly & throat, rich cinnamon-gold dorsal/flank coat
        w_belly = float(smoothstep(-0.18, -0.68, ca))
        return 0.24 * (1.0 - w_belly) + 0.80 * w_belly

    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_chain),
                 "vicuna_coat", sub_v=(0.02, 0.98), n_seg=14, v_fn=vic_v)

    # Signature long, flowing silky snow-white chest bib (*pechera*) draping below brisket!
    bib_pts = catmull_rom([
        [0.0, 0.92, 0.40, 0.068, 0.045],
        [0.0, 0.80, 0.41, 0.098, 0.058],
        [0.0, 0.67, 0.39, 0.105, 0.055],
        [0.0, 0.55, 0.36, 0.082, 0.042],
        [0.0, 0.47, 0.34, 0.036, 0.020],
    ], 10)
    acc.add_tube(bib_pts[:, :3], bib_pts[:, 3:5],
                 lambda u: {"Neck1": max(0.0, 0.55 * (1.0 - u)), "Chest": 1.0 - max(0.0, 0.55 * (1.0 - u))},
                 "vicuna_coat", sub_v=(0.64, 0.98), n_seg=10)

    acc.add_tube([[0.0, 1.255, 0.53], [0.0, 1.23, 0.635]], [[0.028, 0.022], [0.016, 0.014]],
                 "Jaw", "vicuna_coat", sub_v=(0.65, 0.95), n_seg=6)

    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.048, 1.31, 0.545], [0.013, 0.014, 0.017], "Head", "highland_eyes", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        e_pts = catmull_rom([ep, ep + [s * 0.022, 0.055, 0.0], ep + [s * 0.010, 0.115, 0.010]], 7)
        acc.add_tube(e_pts, [[0.015, 0.010], [0.018, 0.010], [0.018, 0.009], [0.015, 0.008],
                             [0.012, 0.007], [0.008, 0.006], [0.004, 0.004]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.8), b: min(1.0, u * 2.8)},
                     "vicuna_coat", sub_v=(0.12, 0.52), n_seg=8)

    t_pts = catmull_rom([[0.0, 0.78, -0.49, 0.032, 0.032], [0.0, 0.70, -0.55, 0.036, 0.034], [0.0, 0.61, -0.57, 0.018, 0.016]], 7)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2"]),
                 "vicuna_coat", sub_v=(0.15, 0.60), n_seg=8)

    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_highland_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
                                [(0.052, 0.062), (0.024, 0.028), (0.018, 0.021), (0.022, 0.028)],
                                tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
                                "vicuna_coat", (0.14, 0.54), cloven=True)

    return {
        "name": "vicuna",
        "kind": "vicuna",
        "aliases": ["vicuna_rigged"],
        "bones": bones,
        "sockets": ["Socket_Halter"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.45,
    }


# ==============================================================================
# 7. Deliverable #4: Hill Talei Mountain Pony (`hill_pony`) & Smuggler's Mule (`mule_rigged`)
# ==============================================================================

def _build_talei_pack_saddle_base(t: HighlandMeshBuilder, withers_h: float, barrel_rx: float, barrel_ry: float, spine_y: float):
    """Timber-and-oxhide cross-buck pack saddle (*basto*) tailored to Hill Talei pony or smuggler mule."""
    w_sad = {"Spine": 0.68, "Chest": 0.32}
    zs = np.linspace(-0.40, 0.28, 9)
    us = np.linspace(-1.0, 1.0, 13)

    def wool_pad(z, u, sz):
        ang = u * 1.25
        pt = np.array([(barrel_rx + 0.022) * math.sin(ang), spine_y + (barrel_ry + 0.022) * math.cos(ang), z])
        return pt, normalize([math.sin(ang), math.cos(ang), 0.0])

    # Thick undyed wool under-blanket + stitched brown oxhide skirt
    t.add_drape_sheet(zs, us, wool_pad, 0.022, w_sad, "dog_viscacha_fur", sub_v=(0.04, 0.44))
    t.add_drape_sheet(
        np.linspace(-0.34, 0.22, 8), np.linspace(-0.88, 0.88, 11),
        lambda z, u, sz: (np.array([(barrel_rx + 0.032) * math.sin(u * 1.15), spine_y + (barrel_ry + 0.032) * math.cos(u * 1.15), z]),
                          normalize([math.sin(u * 1.15), math.cos(u * 1.15), 0.0])),
        0.014, w_sad, "oxhide_rawhide", sub_v=(0.04, 0.44),
    )

    # Seasoned mountain oak cross-buck sawbuck X-trees (fore & aft) + side rails
    y_top = withers_h + 0.14
    for zc in (-0.24, 0.16):
        for s in (-1.0, 1.0):
            t.add_tube([[s * (barrel_rx + 0.035), spine_y + 0.02, zc], [-s * 0.055, y_top, zc]],
                       [[0.022, 0.018], [0.019, 0.016]], w_sad, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)
        t.add_torus([0.0, y_top - 0.055, zc], [0.0, 0.0, 1.0], 0.036, 0.009, w_sad, "oxhide_rawhide", sub_v=(0.04, 0.44), n_maj=8, n_min=5)
    for s in (-1.0, 1.0):
        for yf, xf in ((0.08, barrel_rx + 0.02), (0.20, barrel_rx - 0.04)):
            t.add_tube([[s * xf, spine_y + yf, -0.32], [s * xf, spine_y + yf, 0.24]],
                       [[0.018, 0.018], [0.018, 0.018]], w_sad, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)

    # Oxhide girth & breaststrap
    t.add_harness_band(
        lambda a: [(barrel_rx + 0.028) * math.sin(a), spine_y + (barrel_ry + 0.028) * math.cos(a), 0.06],
        width=0.062, thick=0.015, weight_fn=w_sad, tile="oxhide_rawhide", sub_v=(0.04, 0.44), n_u=14,
    )


def _build_talei_tack_slots(bnames: List[str], withers_h: float, barrel_rx: float, barrel_ry: float, spine_y: float, is_mule: bool) -> Dict[str, Tuple]:
    w_sad = {"Spine": 0.68, "Chest": 0.32}

    # 1. Iron Tally Pack: Cross-buck pack saddle + rawhide-strapped smuggled wrought-iron bar bundles + charcoal sacks
    t_iron = HighlandMeshBuilder(bnames)
    _build_talei_pack_saddle_base(t_iron, withers_h, barrel_rx, barrel_ry, spine_y)
    for s in (-1.0, 1.0):
        # Heavy rawhide-strapped bundle of 5 forged Hill Talei wrought-iron tally bars slung low on flank for mountain stability!
        bx, by, bz = s * (barrel_rx + 0.085), spine_y + 0.02, 0.04
        R_b = rot_z(-s * 0.22)
        bar_offsets = [(-0.022, -0.024), (0.022, -0.024), (-0.022, 0.008), (0.022, 0.008), (0.0, 0.036)]
        for ox, oy in bar_offsets:
            bp = np.array([bx, by, bz]) + R_b @ np.array([ox, oy, 0.0])
            t_iron.add_box(bp, [0.020, 0.014, 0.31], R_b, w_sad, "iron_charcoal", sub_v=(0.04, 0.48), bevel=0.12)
        # Oiled rawhide strap bindings + suspension loops to sawbuck horns
        for dz_s in (-0.18, 0.0, 0.18):
            sp_c = np.array([bx, by, bz + dz_s])
            t_iron.add_torus(sp_c, [0.0, 0.0, 1.0], 0.058, 0.009, w_sad, "oxhide_rawhide", sub_v=(0.04, 0.44), n_maj=10, n_min=5)
        for dz_h in (-0.16, 0.16):
            t_iron.add_tube([[s * 0.04, withers_h + 0.08, dz_h], [bx, by + 0.045, bz + dz_h]],
                            [[0.012, 0.008], [0.012, 0.008]], w_sad, "oxhide_rawhide", sub_v=(0.04, 0.44), n_seg=5)

        # Plump tied charcoal sack lashed high aft on flank!
        cx, cy, cz = s * (barrel_rx - 0.01), spine_y + barrel_ry + 0.06, -0.20
        R_c = rot_z(-s * 0.38) @ rot_x(-0.12)
        t_iron.add_box([cx, cy, cz], [0.115, 0.105, 0.195], R_c, w_sad, "iron_charcoal", sub_v=(0.56, 0.98), bevel=0.35)
        # Tied sack neck & cord choke
        neck_p = np.array([cx, cy, cz]) + R_c @ np.array([0.0, 0.0, -0.21])
        t_iron.add_torus(neck_p, R_c @ np.array([0.0, 0.0, 1.0]), 0.042, 0.009, w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_maj=8, n_min=5)

    # 2. Herder Tent Pack: Rolled felt-and-hide ridge tent cover + lashed ash tent poles + ewe-cheese pannier baskets!
    t_tent = HighlandMeshBuilder(bnames)
    _build_talei_pack_saddle_base(t_tent, withers_h, barrel_rx, barrel_ry, spine_y)

    # Rolled felt-and-oxhide ridge tent cover strapped transversely across top sawbuck crown!
    y_roll = withers_h + 0.16
    roll_pts = catmull_rom([
        [-0.44, y_roll - 0.08, -0.04], [-0.22, y_roll, -0.04], [0.0, y_roll + 0.03, -0.04],
        [ 0.22, y_roll, -0.04],        [ 0.44, y_roll - 0.08, -0.04],
    ], 11)
    t_tent.add_tube(roll_pts, [[0.115, 0.110], [0.130, 0.122], [0.138, 0.128], [0.138, 0.128], [0.140, 0.130],
                               [0.142, 0.132], [0.140, 0.130], [0.138, 0.128], [0.138, 0.128], [0.130, 0.122], [0.115, 0.110]],
                    w_sad, "talei_felt_tent", sub_v=(0.02, 0.98), n_seg=12)
    for xr in (-0.24, 0.0, 0.24):
        t_tent.add_torus([xr, y_roll + 0.01 - 0.08 * abs(xr), -0.04], [1.0, 0.0, 0.0], 0.138, 0.010, w_sad, "oxhide_rawhide", sub_v=(0.04, 0.44), n_maj=10, n_min=5)

    # Bundle of 5 peeled mountain ash tent poles (~1.96 m) lashed along left (+X) upper arch, raked slightly nose-up
    pole_pitch = rot_x(-0.09)
    p_ctr = np.array([barrel_rx + 0.06, spine_y + barrel_ry - 0.02, 0.02])
    for ox, oy in ((0.0, 0.0), (0.032, 0.020), (-0.030, 0.022), (0.028, -0.022), (-0.028, -0.020)):
        t_tent.add_tube([p_ctr + pole_pitch @ np.array([ox, oy, -0.98]), p_ctr + pole_pitch @ np.array([ox, oy, 0.98])],
                        [[0.018, 0.018], [0.015, 0.015]], w_sad, "wicker_oak_frame", sub_v=(0.04, 0.48), n_seg=6)
    for zl in (-0.52, 0.0, 0.52):
        lc = p_ctr + pole_pitch @ np.array([0.0, 0.0, zl])
        t_tent.add_torus(lc, pole_pitch @ np.array([0.0, 0.0, 1.0]), 0.052, 0.009, w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_maj=10, n_min=5)

    # Woven hazel/wicker pannier baskets on BOTH flanks filled with stacked golden aged ewe-cheese wheels (*ardi-gazta*)!
    for s in (-1.0, 1.0):
        bx, by, bz = s * (barrel_rx + 0.115), spine_y - 0.04, -0.06
        R_b = rot_z(-s * 0.14)
        t_tent.add_open_basket([bx, by, bz], top_rx=0.135, top_rz=0.235, bot_rx=0.098, bot_rz=0.185,
                               height=0.28, wall_t=0.020, rot3=R_b, bone_w=w_sad, tile="wicker_oak_frame", sub_v=(0.54, 0.98), n_seg=12)
        # 3 golden aged ewe-cheese wheels nestled proudly in each pannier basket!
        for dz_c, dy_c, tilt_c in ((-0.10, 0.09, 0.18), (0.02, 0.115, -0.14), (0.11, 0.085, 0.22)):
            c_ctr = np.array([bx, by, bz]) + R_b @ np.array([0.0, dy_c, dz_c])
            c_ax = R_b @ rot_x(tilt_c) @ np.array([0.0, 1.0, 0.0])
            t_tent.add_tube([c_ctr - c_ax * 0.036, c_ctr + c_ax * 0.036],
                            [[0.082, 0.082], [0.080, 0.080]], w_sad, "stone_honey_jar", sub_v=(0.58, 0.98), n_seg=10)
        for z_h in (-0.15, 0.15):
            t_tent.add_tube([[s * 0.10, withers_h + 0.06, bz + z_h * 0.8], [bx - s * 0.04, by + 0.13, bz + z_h]],
                            [[0.010, 0.010], [0.010, 0.010]], w_sad, "highland_cordage", sub_v=(0.05, 0.95), n_seg=5)

    # Give primary canonical `Slot_Tack_IronTally` to Smuggler's Mule & `Slot_Tack_HerderTent` to Herder's Pony
    # (plus distinct companion slots so Godot GLTFDocument never appends `2` to duplicate GLTFNode names!)
    if is_mule:
        return {
            "Slot_Tack_IronTally":      t_iron.finalize(),
            "Slot_Tack_MuleHerderTent": t_tent.finalize(),
        }
    return {
        "Slot_Tack_HerderTent":    t_tent.finalize(),
        "Slot_Tack_PonyIronTally": t_iron.finalize(),
    }


def _build_equid_rig(name: str, aliases: List[str], is_mule: bool) -> Dict:
    """Build Basque *pottoka* mountain pony (`~1.28 m` withers) or Hill Talei smuggler's mule (`~1.38 m` withers)."""
    withers_h = 1.38 if is_mule else 1.28
    S = withers_h / 1.28
    barrel_rx = 0.225 if is_mule else 0.245  # Pony is stockier/rounder; mule is deeper & slab-sided
    barrel_ry = 0.255 if is_mule else 0.245
    spine_y = 1.045 * S

    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Pelvis",          None,     ( 0.000, 1.050 * S, -0.500 * S)),
        ("Spine",           "Pelvis", ( 0.000, spine_y,   -0.040 * S)),
        ("Chest",           "Spine",  ( 0.000, 1.035 * S,  0.380 * S)),
        ("Neck1",           "Chest",  ( 0.000, 1.120 * S,  0.480 * S)),
        ("Neck2",           "Neck1",  ( 0.000, 1.280 * S,  0.630 * S)),
        ("Head",            "Neck2",  ( 0.000, 1.430 * S,  0.770 * S)),
        ("Jaw",             "Head",   ( 0.000, 1.360 * S,  0.830 * S)),
        ("EarL",            "Head",   ( 0.062 * S, 1.505 * S, 0.745 * S)),
        ("EarR",            "Head",   (-0.062 * S, 1.505 * S, 0.745 * S)),
        ("Socket_Halter",   "Head",   ( 0.000, 1.240 * S,  0.960 * S)),
        ("Socket_LeadRope", "Head",   ( 0.000, 1.235 * S,  0.965 * S)),
        ("Tail1",           "Pelvis", ( 0.000, 1.090 * S, -0.720 * S)),
        ("Tail2",           "Tail1",  ( 0.000, 0.860 * S, -0.810 * S)),
        ("Tail3",           "Tail2",  ( 0.000, 0.580 * S, -0.840 * S)),
        ("FrontL_Upper",    "Chest",  ( 0.145 * S, 0.890 * S,  0.400 * S)),
        ("FrontL_Lower",    "FrontL_Upper", ( 0.140 * S, 0.460 * S,  0.390 * S)),
        ("FrontL_Hoof",     "FrontL_Lower", ( 0.140 * S, 0.080 * S,  0.405 * S)),
        ("FrontR_Upper",    "Chest",  (-0.145 * S, 0.890 * S,  0.400 * S)),
        ("FrontR_Lower",    "FrontR_Upper", (-0.140 * S, 0.460 * S,  0.390 * S)),
        ("FrontR_Hoof",     "FrontR_Lower", (-0.140 * S, 0.080 * S,  0.405 * S)),
        ("BackL_Upper",     "Pelvis", ( 0.155 * S, 0.930 * S, -0.490 * S)),
        ("BackL_Lower",     "BackL_Upper",  ( 0.150 * S, 0.480 * S, -0.585 * S)),
        ("BackL_Hoof",      "BackL_Lower",  ( 0.150 * S, 0.080 * S, -0.535 * S)),
        ("BackR_Upper",     "Pelvis", (-0.155 * S, 0.930 * S, -0.490 * S)),
        ("BackR_Lower",     "BackR_Upper",  (-0.150 * S, 0.480 * S, -0.585 * S)),
        ("BackR_Hoof",      "BackR_Lower",  (-0.150 * S, 0.080 * S, -0.535 * S)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = HighlandMeshBuilder(bnames)

    coat_sub = (0.48, 0.76) if is_mule else (0.04, 0.44)

    # Anatomical equine/mular barrel, prominent withers (exact 1.28 m pony / 1.38 m mule!), muscular neck & head
    knots = [
        [0.0, 1.06 * S, -0.72 * S, 0.12 * S, 0.13 * S],
        [0.0, 1.07 * S, -0.50 * S, barrel_rx * 0.96, barrel_ry * 0.96],
        [0.0, spine_y,  -0.06 * S, barrel_rx, barrel_ry],
        [0.0, 1.04 * S,  0.34 * S, barrel_rx * 0.92, barrel_ry * 0.98],  # Withers crest rises to withers_h!
        [0.0, 1.15 * S,  0.50 * S, 0.135 * S, 0.175 * S],
        [0.0, 1.31 * S,  0.65 * S, 0.105 * S, 0.145 * S],
        [0.0, 1.44 * S,  0.77 * S, 0.098 * S, 0.115 * S],
        [0.0, 1.38 * S,  0.90 * S, 0.075 * S, 0.088 * S],
        [0.0, 1.29 * S,  1.01 * S, 0.055 * S, 0.062 * S],
        [0.0, 1.24 * S,  1.07 * S, 0.042 * S, 0.048 * S],
    ]
    sp = catmull_rom(knots, 28)
    body_chain = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]

    def equid_profile(s, a, dx, dy):
        ca = math.cos(a)
        # Sculpted withers peak around s = 0.34
        w_env = math.exp(-(((s - 0.34) / 0.08) ** 2))
        if ca > 0.0:
            dy += 0.042 * S * w_env * (ca ** 1.8)
        return dx, dy

    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_chain),
                 "pony_mule_coat", sub_v=coat_sub, n_seg=16, profile_fn=equid_profile)

    acc.add_tube([[0.0, 1.35 * S, 0.82 * S], [0.0, 1.22 * S, 1.04 * S]],
                 [[0.052 * S, 0.038 * S], [0.032 * S, 0.026 * S]],
                 "Jaw", "pony_mule_coat", sub_v=coat_sub, n_seg=6)

    # Ears: Short neat pony ears (0.11 m) vs tall unmistakable smuggler's mule ears (0.24 m)!
    ear_len = 0.245 if is_mule else 0.115
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.078 * S, 1.425 * S, 0.855 * S], [0.016, 0.018, 0.022], "Head", "highland_eyes", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        ed = normalize([s * 0.32, 0.92, 0.14])
        e_pts = catmull_rom([ep, ep + ed * (0.48 * ear_len), ep + ed * ear_len], 7)
        acc.add_tube(e_pts, [[0.022, 0.015], [0.028, 0.016], [0.030, 0.016], [0.028, 0.015],
                             [0.022, 0.013], [0.015, 0.010], [0.007, 0.006]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.8), b: min(1.0, u * 2.8)},
                     "pony_mule_coat", sub_v=coat_sub, n_seg=8)

    # Mane & Tail: Pottoka pony has thick cascading winter mane, forelock & full tail; Mule has upright roached mane & tufted switch tail!
    if is_mule:
        mane_pts = catmull_rom([
            [0.0, 1.26 * S, 0.38 * S], [0.0, 1.38 * S, 0.54 * S], [0.0, 1.51 * S, 0.71 * S]
        ], 9)
        acc.add_tube(mane_pts, [[0.018, 0.042]] * 9, lambda u: chain_weights(u, ["Chest", "Neck1", "Neck2", "Head"]),
                     "pony_mule_coat", sub_v=(0.80, 0.98), n_seg=6)
        t_pts = catmull_rom([
            [0.0, 1.09 * S, -0.72 * S, 0.030, 0.030],
            [0.0, 0.88 * S, -0.81 * S, 0.024, 0.024],
            [0.0, 0.66 * S, -0.85 * S, 0.052, 0.048],
            [0.0, 0.48 * S, -0.85 * S, 0.022, 0.020],
        ], 10)
    else:
        # Thick cascading Basque pottoka pony crest mane + shaggy forelock!
        mane_pts = catmull_rom([
            [0.025, 1.24, 0.34], [0.048, 1.34, 0.50], [0.045, 1.45, 0.66], [0.020, 1.52, 0.77]
        ], 10)
        acc.add_tube(mane_pts, [[0.042, 0.075]] * 10, lambda u: chain_weights(u, ["Chest", "Neck1", "Neck2", "Head"]),
                     "pony_mule_coat", sub_v=(0.80, 0.98), n_seg=8)
        acc.add_tube([[0.0, 1.51, 0.78], [0.0, 1.44, 0.88], [0.0, 1.37, 0.93]],
                     [[0.038, 0.022], [0.032, 0.018], [0.014, 0.010]], "Head", "pony_mule_coat", sub_v=(0.80, 0.98), n_seg=6)
        t_pts = catmull_rom([
            [0.0, 1.09, -0.72, 0.052, 0.052],
            [0.0, 0.88, -0.82, 0.072, 0.068],
            [0.0, 0.62, -0.86, 0.078, 0.072],
            [0.0, 0.36, -0.85, 0.042, 0.038],
        ], 11)

    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2", "Tail3"]),
                 "pony_mule_coat", sub_v=(0.80, 0.98), n_seg=8)

    # Legs + mountain leather head-halter & forged iron halter ring at Socket_Halter!
    leg_r = [(0.082 * S, 0.098 * S), (0.042 * S, 0.048 * S), (0.034 * S, 0.038 * S), (0.044 * S, 0.050 * S)]
    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_highland_limb(
            acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
            leg_r, tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
            "pony_mule_coat", coat_sub, cloven=False, feather_fetlock=(not is_mule),
        )

    # Permanent stitched oxhide head-halter + forged iron lead ring right at Socket_Halter!
    acc.add_harness_band(
        lambda a: [0.062 * S * math.sin(a), 1.295 * S + 0.068 * S * math.cos(a), 0.960 * S],
        width=0.024, thick=0.008, weight_fn={"Head": 0.75, "Jaw": 0.25}, tile="oxhide_rawhide", sub_v=(0.04, 0.44), n_u=12,
    )
    acc.add_harness_band(
        lambda a: [0.092 * S * math.sin(a), 1.430 * S + 0.102 * S * math.cos(a), 0.770 * S],
        width=0.024, thick=0.008, weight_fn="Head", tile="oxhide_rawhide", sub_v=(0.04, 0.44), n_u=12,
    )
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.064 * S, 1.295 * S, 0.960 * S], [s * 0.094 * S, 1.430 * S, 0.775 * S]],
                     [[0.009, 0.012], [0.009, 0.012]], "Head", "oxhide_rawhide", sub_v=(0.04, 0.44), n_seg=5)
    acc.add_torus([0.0, 1.240 * S, 0.960 * S], [1.0, 0.0, 0.0], 0.024, 0.006,
                  {"Head": 0.75, "Jaw": 0.25}, "iron_charcoal", sub_v=(0.04, 0.48), n_maj=8, n_min=5)

    tack_slots = _build_talei_tack_slots(bnames, withers_h=withers_h, barrel_rx=barrel_rx, barrel_ry=barrel_ry, spine_y=spine_y, is_mule=is_mule)

    return {
        "name": name,
        "kind": "equid",
        "aliases": aliases,
        "bones": bones,
        "sockets": ["Socket_Halter", "Socket_LeadRope"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": tack_slots,
        "hitch": [0.0, round(1.06 * S, 3), round(0.46 * S, 3)],
        "walk_speed": 1.55 if is_mule else 1.48,
    }


def build_hill_pony() -> Dict:
    return _build_equid_rig("hill_pony", ["pony_rigged", "pottoka"], is_mule=False)


def build_smuggler_mule() -> Dict:
    return _build_equid_rig("mule_rigged", ["hill_mule", "smuggler_mule"], is_mule=True)


# ==============================================================================
# 8. Deliverable #5: Pastoral Herding / Mastiff Guard Dog (`herding_dog` / `dog_rigged`)
# ==============================================================================

def build_pastoral_dog() -> Dict:
    """Rugged athletic Pyrenean shepherd/mastiff flock guard dog (~0.62 m shoulder, spiked leather carlanca collar)."""
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Pelvis",        None,     ( 0.000, 0.510, -0.320)),
        ("Spine",         "Pelvis", ( 0.000, 0.520, -0.040)),
        ("Chest",         "Spine",  ( 0.000, 0.495,  0.220)),
        ("Neck1",         "Chest",  ( 0.000, 0.565,  0.315)),
        ("Neck2",         "Neck1",  ( 0.000, 0.640,  0.395)),
        ("Head",          "Neck2",  ( 0.000, 0.695,  0.470)),
        ("Jaw",           "Head",   ( 0.000, 0.650,  0.520)),
        ("EarL",          "Head",   ( 0.068, 0.725,  0.445)),
        ("EarR",          "Head",   (-0.068, 0.725,  0.445)),
        ("Tail1",         "Pelvis", ( 0.000, 0.530, -0.450)),
        ("Tail2",         "Tail1",  ( 0.000, 0.450, -0.600)),
        ("Tail3",         "Tail2",  ( 0.000, 0.510, -0.730)),
        ("FrontL_Upper",  "Chest",  ( 0.092, 0.440,  0.230)),
        ("FrontL_Lower",  "FrontL_Upper", ( 0.088, 0.230, 0.225)),
        ("FrontL_Hoof",   "FrontL_Lower", ( 0.088, 0.050, 0.245)),
        ("FrontR_Upper",  "Chest",  (-0.092, 0.440,  0.230)),
        ("FrontR_Lower",  "FrontR_Upper", (-0.088, 0.230, 0.225)),
        ("FrontR_Hoof",   "FrontR_Lower", (-0.088, 0.050, 0.245)),
        ("BackL_Upper",   "Pelvis", ( 0.098, 0.460, -0.310)),
        ("BackL_Lower",   "BackL_Upper",  ( 0.094, 0.240, -0.380)),
        ("BackL_Hoof",    "BackL_Lower",  ( 0.094, 0.050, -0.340)),
        ("BackR_Upper",   "Pelvis", (-0.098, 0.460, -0.310)),
        ("BackR_Lower",   "BackR_Upper",  (-0.094, 0.240, -0.380)),
        ("BackR_Hoof",    "BackR_Lower",  (-0.094, 0.050, -0.340)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = HighlandMeshBuilder(bnames)

    # Shoulder apex = 0.495 + 0.128 = 0.623 m (~0.62 m exact!), thick neck ruff & strong mastiff-shepherd head
    knots = [
        [0.0, 0.52, -0.45, 0.075, 0.085],
        [0.0, 0.53, -0.30, 0.118, 0.122],
        [0.0, 0.52, -0.05, 0.122, 0.125],
        [0.0, 0.495, 0.22, 0.132, 0.145],  # Deep muscular chest + thick shoulder coat!
        [0.0, 0.58,  0.34, 0.115, 0.125],  # Thick protective neck ruff!
        [0.0, 0.66,  0.42, 0.088, 0.096],
        [0.0, 0.70,  0.48, 0.076, 0.082],  # Broad shepherd/mastiff cranium
        [0.0, 0.67,  0.57, 0.052, 0.056],
        [0.0, 0.65,  0.64, 0.036, 0.040],  # Strong square muzzle
    ]
    sp = catmull_rom(knots, 24)
    body_chain = ["Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, body_chain),
                 "dog_viscacha_fur", sub_v=(0.02, 0.48), n_seg=14)

    # Moist black nose + articulated barking lower jaw (`Jaw`)
    acc.add_ellipsoid([0.0, 0.660, 0.655], [0.022, 0.018, 0.020], "Head", "hoof_beak_talon", sub_v=(0.04, 0.46), n_lat=6, n_lon=8)
    acc.add_tube([[0.0, 0.645, 0.50], [0.0, 0.625, 0.625]], [[0.038, 0.026], [0.024, 0.018]],
                 "Jaw", "dog_viscacha_fur", sub_v=(0.06, 0.46), n_seg=6)

    # Expressive pastoral V-drop ears (`EarL`, `EarR`) + amber-brown eyes
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.054, 0.695, 0.525], [0.011, 0.012, 0.015], "Head", "highland_eyes", sub_v=(0.54, 0.96), n_lat=6, n_lon=8)
        ep = jmap[eb]
        e_pts = catmull_rom([ep, ep + [s * 0.042, -0.038, 0.012], ep + [s * 0.036, -0.105, 0.022]], 7)
        acc.add_tube(e_pts, [[0.026, 0.012], [0.034, 0.012], [0.036, 0.011], [0.032, 0.010],
                             [0.024, 0.009], [0.016, 0.008], [0.008, 0.006]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "dog_viscacha_fur", sub_v=(0.18, 0.48), n_seg=8)

    # Thick plumed shepherd wheel-tail (`Tail1`, `Tail2`, `Tail3`)
    t_pts = catmull_rom([
        [0.0, 0.53, -0.45, 0.036, 0.038],
        [0.0, 0.44, -0.58, 0.046, 0.052],
        [0.0, 0.46, -0.70, 0.050, 0.056],
        [0.0, 0.55, -0.77, 0.036, 0.042],
        [0.0, 0.62, -0.76, 0.016, 0.018],
    ], 10)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2", "Tail3"]),
                 "dog_viscacha_fur", sub_v=(0.04, 0.48), n_seg=8)

    for pre, tb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_3seg_highland_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]],
                                [(0.062, 0.074), (0.034, 0.038), (0.026, 0.030), (0.032, 0.038)],
                                tb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"],
                                "dog_viscacha_fur", (0.04, 0.46), cloven=False, paw=True, feather_fetlock=True)

    # Traditional Pyrenean/Basque iron-spiked leather wolf-guard collar (*carlanca*)!
    w_col = {"Neck1": 0.55, "Neck2": 0.45}
    acc.add_harness_band(
        lambda a: [0.106 * math.sin(a), 0.605 + 0.112 * math.cos(a), 0.365 - 0.03 * math.cos(a)],
        width=0.042, thick=0.012, weight_fn=w_col, tile="oxhide_rawhide", sub_v=(0.04, 0.44), n_u=14,
    )
    for ang_s in np.linspace(0.4, TAU - 0.4, 8):
        p_in = np.array([0.110 * math.sin(ang_s), 0.605 + 0.116 * math.cos(ang_s), 0.365 - 0.03 * math.cos(ang_s)])
        d_out = normalize([math.sin(ang_s), math.cos(ang_s), 0.15])
        acc.add_tube([p_in, p_in + d_out * 0.028], [[0.008, 0.008], [0.002, 0.002]],
                     w_col, "iron_charcoal", sub_v=(0.04, 0.48), n_seg=5)

    return {
        "name": "herding_dog",
        "kind": "pastoral_dog",
        "aliases": ["dog_rigged", "pyrenean_sheepdog"],
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.45,
    }


# ==============================================================================
# 9. Deliverable #6A: Rigged Highland Condor (`condor` / `condor_rigged`, 2.80m wingspan)
# ==============================================================================

CONDOR_BONES: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
    ("Pelvis",          None,             ( 0.000, 0.360, -0.060)),
    ("Spine",           "Pelvis",         ( 0.000, 0.460,  0.040)),
    ("Chest",           "Spine",          ( 0.000, 0.550,  0.140)),
    ("Neck1",           "Chest",          ( 0.000, 0.620,  0.200)),  # Fluffy white downy neck ruff here!
    ("Neck2",           "Neck1",          ( 0.000, 0.690,  0.250)),
    ("Head",            "Neck2",          ( 0.000, 0.745,  0.295)),
    ("Jaw",             "Head",           ( 0.000, 0.715,  0.345)),
    ("Tail1",           "Pelvis",         ( 0.000, 0.300, -0.180)),
    ("Tail2",           "Tail1",          ( 0.000, 0.210, -0.350)),
    # Articulated 4-segment wings spanning x = [-1.400 .. +1.400] m = 2.800 m exact!
    ("WingL_Shoulder",  "Chest",          ( 0.140, 0.565,  0.120)),
    ("WingL_Elbow",     "WingL_Shoulder", ( 0.470, 0.580,  0.070)),
    ("WingL_Wrist",     "WingL_Elbow",    ( 0.860, 0.590,  0.115)),
    ("WingL_Primaries", "WingL_Wrist",    ( 1.150, 0.590,  0.095)),
    ("WingR_Shoulder",  "Chest",          (-0.140, 0.565,  0.120)),
    ("WingR_Elbow",     "WingR_Shoulder", (-0.470, 0.580,  0.070)),
    ("WingR_Wrist",     "WingR_Elbow",    (-0.860, 0.590,  0.115)),
    ("WingR_Primaries", "WingR_Wrist",    (-1.150, 0.590,  0.095)),
    # Raptor legs & talons at min_y = 0.000 m
    ("LegL_Thigh",      "Pelvis",         ( 0.095, 0.320, -0.020)),
    ("LegL_Tarsus",     "LegL_Thigh",     ( 0.095, 0.160, -0.050)),
    ("LegL_Foot",       "LegL_Tarsus",    ( 0.095, 0.028,  0.010)),
    ("LegR_Thigh",      "Pelvis",         (-0.095, 0.320, -0.020)),
    ("LegR_Tarsus",     "LegR_Thigh",     (-0.095, 0.160, -0.050)),
    ("LegR_Foot",       "LegR_Tarsus",    (-0.095, 0.028,  0.010)),
]


def build_condor() -> Dict:
    bnames = [b[0] for b in CONDOR_BONES]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in CONDOR_BONES}
    acc = HighlandMeshBuilder(bnames)

    # 1. Powerful black-plumaged condor torso, crop & bare carunculated head + fleshy comb + hooked raptor beak
    body_knots = [
        [0.0, 0.31, -0.19, 0.085, 0.080],
        [0.0, 0.38, -0.05, 0.145, 0.140],
        [0.0, 0.48,  0.07, 0.175, 0.168],
        [0.0, 0.56,  0.16, 0.158, 0.155],
        [0.0, 0.63,  0.21, 0.088, 0.092],  # Base of neck ruff
    ]
    sp_b = catmull_rom(body_knots, 16)
    acc.add_tube(sp_b[:, :3], sp_b[:, 3:5], lambda s: chain_weights(s, ["Pelvis", "Spine", "Chest", "Neck1"]),
                 "condor_plumage", sub_v=(0.04, 0.46), n_seg=14)

    # Fluffy snow-white downy neck ruff (*collar*) circling `Neck1`!
    acc.add_torus([0.0, 0.625, 0.205], normalize([0.0, 0.72, 0.69]), 0.095, 0.044,
                  {"Chest": 0.35, "Neck1": 0.65}, "condor_plumage", sub_v=(0.54, 0.75), n_maj=14, n_min=8)

    # Bare wrinkled purplish-rose carunculated neck & head + fleshy dorsal comb (*caruncle*) + hooked beak!
    head_knots = [
        [0.0, 0.64, 0.22, 0.058, 0.062],
        [0.0, 0.70, 0.26, 0.052, 0.056],
        [0.0, 0.75, 0.30, 0.054, 0.058],
        [0.0, 0.75, 0.35, 0.040, 0.044],
    ]
    sp_h = catmull_rom(head_knots, 10)
    acc.add_tube(sp_h[:, :3], sp_h[:, 3:5], lambda s: chain_weights(s, ["Neck1", "Neck2", "Head"]),
                 "condor_plumage", sub_v=(0.80, 0.98), n_seg=12)
    # Fleshy dorsal condor comb/crest (`caruncle`) & throat wattle
    acc.add_box([0.0, 0.795, 0.345], [0.012, 0.032, 0.044], rot_x(0.18), "Head", "condor_plumage", sub_v=(0.80, 0.98), bevel=0.35)
    acc.add_ellipsoid([0.0, 0.675, 0.295], [0.018, 0.032, 0.026], {"Neck2": 0.6, "Head": 0.4}, "condor_plumage", sub_v=(0.80, 0.98), n_lat=6, n_lon=8)

    # Hooked ivory-tipped raptor beak + lower mandible (`Jaw`) + golden-amber eyes
    beak_pts = catmull_rom([
        [0.0, 0.745, 0.35, 0.028, 0.030],
        [0.0, 0.742, 0.40, 0.020, 0.024],
        [0.0, 0.722, 0.435, 0.012, 0.016],
        [0.0, 0.695, 0.442, 0.004, 0.005],
    ], 8)
    acc.add_tube(beak_pts[:, :3], beak_pts[:, 3:5], "Head", "hoof_beak_talon", sub_v=(0.55, 0.96), n_seg=8)
    acc.add_tube([[0.0, 0.715, 0.345], [0.0, 0.708, 0.415]], [[0.018, 0.014], [0.008, 0.007]],
                 "Jaw", "hoof_beak_talon", sub_v=(0.55, 0.85), n_seg=6)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid([s * 0.044, 0.752, 0.325], [0.010, 0.011, 0.013], "Head", "highland_eyes", sub_v=(0.54, 0.96), n_lat=6, n_lon=8)

    # Broad wedge-shaped black tail fan (`Tail1`, `Tail2`)
    for k_f in range(-3, 4):
        ang_t = k_f * 0.11
        r_dir = rot_y(ang_t) @ normalize([0.0, -0.34, -0.94])
        p_t0 = np.array([k_f * 0.018, 0.31, -0.17])
        p_t1 = p_t0 + r_dir * 0.34
        acc.add_tube([p_t0, 0.5 * (p_t0 + p_t1), p_t1],
                     [[0.028, 0.008], [0.042, 0.007], [0.032, 0.004]],
                     lambda u: chain_weights(u, ["Tail1", "Tail2"]),
                     "condor_plumage", sub_v=(0.04, 0.46), n_seg=6, up_hint=(0.0, 1.0, 0.0))

    # 2. Giant 2.80 m Wings (`WingL_*` & `WingR_*`): Cambered wing-spar, silvery-white dorsal coverts, black secondaries & 6 splayed primary finger-feathers!
    for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
        w_bones = [f"{side}_Shoulder", f"{side}_Elbow", f"{side}_Wrist", f"{side}_Primaries"]
        lead_pts = catmull_rom([
            [s * 0.14, 0.565, 0.12],
            [s * 0.47, 0.580, 0.08],
            [s * 0.86, 0.590, 0.125],
            [s * 1.15, 0.590, 0.105],
        ], 14)

        def wing_w_by_x(x_abs: float) -> Dict[str, float]:
            if x_abs < 0.18:
                u = float(smoothstep(0.10, 0.18, x_abs))
                return {"Chest": 1.0 - u, w_bones[0]: u}
            if x_abs < 0.47:
                u = float(smoothstep(0.18, 0.47, x_abs))
                return {w_bones[0]: 1.0 - u, w_bones[1]: u}
            if x_abs < 0.86:
                u = float(smoothstep(0.47, 0.86, x_abs))
                return {w_bones[1]: 1.0 - u, w_bones[2]: u}
            u = float(smoothstep(0.86, 1.15, x_abs))
            return {w_bones[2]: 1.0 - u, w_bones[3]: u}

        # Leading-edge muscular wing arm + silvery-white secondary covert panel + black trailing flight-feather airfoil!
        acc.add_tube(lead_pts, [[0.046, 0.036]] * 14,
                     lambda u: (lambda a, pt: wing_w_by_x(abs(float(pt[0])))),
                     "condor_plumage", sub_v=(0.04, 0.46), n_seg=8)

        # Double-sided airfoil feather chord grid (x = 0.14 .. 1.16 m)
        xs = np.linspace(0.14, 1.16, 15)
        cs = np.linspace(0.0, 1.0, 7)  # 0 = leading edge, 1 = trailing edge
        for is_under in (False, True):
            Pw = np.zeros((len(xs), len(cs), 3), dtype=np.float64)
            UVw = np.zeros((len(xs), len(cs), 2), dtype=np.float64)
            Wgw = []
            for ix, xv in enumerate(xs):
                ux = (xv - 0.14) / 1.02
                z_le = 0.115 - 0.035 * math.sin(math.pi * ux)
                chord = 0.42 * (1.0 - 0.36 * (ux ** 1.5))
                y_le = 0.565 + 0.025 * math.sin(math.pi * 0.65 * ux)
                wd = wing_w_by_x(xv)
                Wgw.append([wd] * len(cs))
                for ic, cv in enumerate(cs):
                    camber = 0.022 * math.sin(math.pi * cv)
                    thick = -0.012 * (1.0 - 0.7 * cv) if is_under else 0.006 * (1.0 - 0.7 * cv)
                    Pw[ix, ic] = np.array([s * xv, y_le + camber + thick, z_le - cv * chord])
                    # Dorsal inner/mid coverts (cv < 0.58, xv < 0.92) carry the iconic Andean condor white wing-panel!
                    is_white_panel = (not is_under) and (0.08 < ux < 0.78) and (0.12 < cv < 0.62)
                    vv = 0.64 if is_white_panel else 0.24
                    UVw[ix, ic] = map_ehigh_uv("condor_plumage", ux, vv, sub_v=(0.02, 0.98))
            flip_w = (s > 0) ^ is_under
            acc.add_grid(Pw, UVw, Wgw, closed_u=False, flip=flip_w)

        # 6 Splayed Slotted Primary "Finger-Feathers" at outer wingtip reaching exact x = +-1.400 m (2.800 m total span!)
        p_wrist = np.array([s * 1.12, 0.590, 0.095])
        finger_specs = [
            (0.255,  0.075,  0.025),  # P10 outermost leading finger
            (0.280,  0.025,  0.032),  # P9  max-span finger -> s*(1.12 + 0.280) = +-1.400 m exact!
            (0.272, -0.035,  0.024),  # P8
            (0.252, -0.095,  0.012),  # P7
            (0.225, -0.155,  0.000),  # P6
            (0.195, -0.215, -0.010),  # P5
        ]
        for dx_f, dz_f, dy_f in finger_specs:
            p_tip = p_wrist + np.array([s * dx_f, dy_f, dz_f])
            p_mid = 0.5 * (p_wrist + p_tip) + np.array([0.0, 0.008, 0.008])
            acc.add_tube([p_wrist, p_mid, p_tip],
                         [[0.020, 0.005], [0.024, 0.004], [0.010, 0.002]],
                         w_bones[3], "condor_plumage", sub_v=(0.04, 0.46), n_seg=6, up_hint=(0.0, 1.0, 0.0))

    # 3. Feathered drumsticks (`Thigh`), scaly slate-grey `Tarsus` & 4-toed raptor talons planted on y = 0.000 m!
    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        p_th, p_ta, p_ft = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]
        acc.add_tube([p_th, p_ta], [[0.056, 0.062], [0.026, 0.028]],
                     lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Tarsus": {b0: 1.0 - u, b1: u},
                     "condor_plumage", sub_v=(0.04, 0.46), n_seg=8)
        acc.add_tube([p_ta, p_ft], [[0.020, 0.022], [0.016, 0.018]],
                     lambda u, b0=f"{pre}_Tarsus", b1=f"{pre}_Foot": {b0: 1.0 - u, b1: u},
                     "hoof_beak_talon", sub_v=(0.55, 0.85), n_seg=8)
        # 3 forward toes + 1 rear hallux resting flat at y = 0.000 m
        for tx_d, tz_d in ((0.0, 0.085), (s * 0.036, 0.075), (-s * 0.032, 0.075), (0.0, -0.055)):
            t0 = np.array([p_ft[0], 0.014, p_ft[2]])
            t1 = np.array([p_ft[0] + tx_d, 0.010, p_ft[2] + tz_d])
            t2 = np.array([p_ft[0] + tx_d * 1.15, 0.002, p_ft[2] + tz_d * 1.18])
            acc.add_tube([t0, t1, t2], [[0.012, 0.010], [0.009, 0.008], [0.003, 0.003]],
                         f"{pre}_Foot", "hoof_beak_talon", sub_v=(0.55, 0.96), n_seg=6)

    return {
        "name": "condor",
        "kind": "condor",
        "aliases": ["condor_rigged", "highland_condor"],
        "bones": CONDOR_BONES,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 3.20,
    }


# ==============================================================================
# 10. Deliverable #6B: Megabreccia Rock-Viscacha (`viscacha` / `viscacha_rigged`)
# ==============================================================================

VISCACHA_BONES: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
    ("Pelvis",       None,            ( 0.000, 0.115, -0.080)),
    ("Spine",        "Pelvis",        ( 0.000, 0.185,  0.000)),
    ("Chest",        "Spine",         ( 0.000, 0.240,  0.065)),
    ("Neck1",        "Chest",         ( 0.000, 0.275,  0.100)),
    ("Head",         "Neck1",         ( 0.000, 0.305,  0.135)),
    ("Jaw",          "Head",          ( 0.000, 0.280,  0.165)),
    ("EarL",         "Head",          ( 0.032, 0.335,  0.120)),
    ("EarR",         "Head",          (-0.032, 0.335,  0.120)),
    # Characteristic upward-curled fern-plume bushy tail!
    ("Tail1",        "Pelvis",        ( 0.000, 0.115, -0.155)),
    ("Tail2",        "Tail1",         ( 0.000, 0.205, -0.235)),
    ("Tail3",        "Tail2",         ( 0.000, 0.305, -0.200)),
    # Short nimble forelimbs tucked near chest
    ("FrontL_Upper", "Chest",         ( 0.044, 0.215,  0.080)),
    ("FrontL_Lower", "FrontL_Upper",  ( 0.042, 0.145,  0.125)),
    ("FrontR_Upper", "Chest",         (-0.044, 0.215,  0.080)),
    ("FrontR_Lower", "FrontR_Upper",  (-0.042, 0.145,  0.125)),
    # Strong hopping hindlegs & plantigrade soles on y = 0.000 m
    ("BackL_Thigh",  "Pelvis",        ( 0.056, 0.120, -0.065)),
    ("BackL_Leg",    "BackL_Thigh",   ( 0.058, 0.060, -0.105)),
    ("BackL_Foot",   "BackL_Leg",     ( 0.056, 0.016, -0.025)),
    ("BackR_Thigh",  "Pelvis",        (-0.056, 0.120, -0.065)),
    ("BackR_Leg",    "BackR_Thigh",   (-0.058, 0.060, -0.105)),
    ("BackR_Foot",   "BackR_Leg",     (-0.056, 0.016, -0.025)),
]


def build_viscacha() -> Dict:
    """Plump chinchilla-furred puna rock-viscacha (~0.42 m height) with long rabbit-like ears & upward-curled bushy tail."""
    bnames = [b[0] for b in VISCACHA_BONES]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in VISCACHA_BONES}
    acc = HighlandMeshBuilder(bnames)

    # Plump, round chinchilla-furred haunch-sitting body & rounded whiskered head
    knots = [
        [0.0, 0.10, -0.15, 0.062, 0.065],
        [0.0, 0.13, -0.08, 0.098, 0.095],  # Plump furry haunches!
        [0.0, 0.19,  0.00, 0.094, 0.090],
        [0.0, 0.24,  0.065, 0.082, 0.080],
        [0.0, 0.28,  0.105, 0.065, 0.064],
        [0.0, 0.31,  0.140, 0.058, 0.056], # Chinchilla head
        [0.0, 0.30,  0.185, 0.040, 0.042],
        [0.0, 0.29,  0.215, 0.022, 0.024], # Blunt twitching nose!
    ]
    sp = catmull_rom(knots, 22)
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_weights(s, ["Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "dog_viscacha_fur", sub_v=(0.54, 0.98), n_seg=14)

    # Twitching nose tip & lower jaw (`Jaw`)
    acc.add_ellipsoid([0.0, 0.292, 0.220], [0.012, 0.010, 0.010], "Head", "hoof_beak_talon", sub_v=(0.04, 0.45), n_lat=6, n_lon=8)
    acc.add_tube([[0.0, 0.278, 0.155], [0.0, 0.272, 0.205]], [[0.024, 0.018], [0.014, 0.012]],
                 "Jaw", "dog_viscacha_fur", sub_v=(0.54, 0.96), n_seg=6)

    # Long rabbit-like upright puna ears (`EarL`, `EarR`) reaching y = 0.425 m (~0.42 m exact!) + large dark eyes
    for s, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([s * 0.040, 0.315, 0.172], [0.011, 0.012, 0.013], "Head", "highland_eyes", sub_v=(0.04, 0.48), n_lat=6, n_lon=8)
        ep = jmap[eb]
        ed = normalize([s * 0.26, 0.95, -0.14])
        e_pts = catmull_rom([ep, ep + ed * 0.048, ep + ed * 0.096], 7)
        acc.add_tube(e_pts, [[0.014, 0.009], [0.020, 0.010], [0.022, 0.010], [0.020, 0.009],
                             [0.016, 0.008], [0.011, 0.006], [0.005, 0.004]],
                     lambda u, b=eb: {"Head": max(0.0, 1.0 - u * 2.5), b: min(1.0, u * 2.5)},
                     "dog_viscacha_fur", sub_v=(0.54, 0.96), n_seg=8)

    # Signature UPWARD-CURLED bushy fern-plume viscacha tail (`Tail1`, `Tail2`, `Tail3`)!
    tail_pts = catmull_rom([
        [0.0, 0.115, -0.155, 0.028, 0.030],
        [0.0, 0.155, -0.225, 0.042, 0.046],
        [0.0, 0.235, -0.250, 0.048, 0.054],
        [0.0, 0.315, -0.215, 0.042, 0.048],
        [0.0, 0.345, -0.165, 0.030, 0.034],
        [0.0, 0.315, -0.140, 0.014, 0.016],  # Tight dorsal curl tip!
    ], 14)
    acc.add_tube(tail_pts[:, :3], tail_pts[:, 3:5], lambda u: chain_weights(u, ["Tail1", "Tail2", "Tail3"]),
                 "dog_viscacha_fur", sub_v=(0.54, 0.98), n_seg=10)

    # Nimble forepaws (`FrontL_*`, `FrontR_*`) + strong hopping hindlegs & plantigrade feet on y = 0.000 m!
    for s, pre in ((1.0, "FrontL"), (-1.0, "FrontR")):
        pu, pl = jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"]
        acc.add_tube([pu, pl, pl + np.array([0.0, -0.018, 0.028])],
                     [[0.026, 0.028], [0.016, 0.016], [0.014, 0.012]],
                     lambda u, b0=f"{pre}_Upper", b1=f"{pre}_Lower": {b0: max(0.0, 1.0 - u * 1.6), b1: min(1.0, u * 1.6)},
                     "dog_viscacha_fur", sub_v=(0.54, 0.98), n_seg=8)

    for s, pre in ((1.0, "BackL"), (-1.0, "BackR")):
        pt, pl, pf = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Leg"], jmap[f"{pre}_Foot"]
        acc.add_tube([pt, pl], [[0.048, 0.054], [0.024, 0.028]],
                     lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Leg": {b0: 1.0 - u, b1: u},
                     "dog_viscacha_fur", sub_v=(0.54, 0.98), n_seg=8)
        # Long dark-soled hopping hind foot resting flush on y = 0.000 m
        acc.add_box([pf[0], 0.012, -0.020], [0.020, 0.012, 0.062], None,
                    f"{pre}_Foot", "hoof_beak_talon", sub_v=(0.04, 0.48), bevel=0.30)

    return {
        "name": "viscacha",
        "kind": "viscacha",
        "aliases": ["viscacha_rigged", "rock_viscacha"],
        "bones": VISCACHA_BONES,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.10,
    }


# ==============================================================================
# 11. Kinematics & Animation Generators for All Highland & Pastoral Species
# ==============================================================================

def _llama_couch_pose(u_couch: float, breath: float = 0.0, chew_phase: float = 0.0, look_phase: float = 0.0):
    """Two-stage anatomical Andean camelid sternal couch (`u=0` standing -> `u=0.48` fore-kneel -> `u=1.0` sternal rest)."""
    u = float(np.clip(u_couch, 0.0, 1.0))
    w_fore = float(smoothstep(0.00, 0.52, u))
    w_hind = float(smoothstep(0.42, 1.00, u))
    w_pitch = math.sin(math.pi * float(smoothstep(0.04, 0.96, u)))

    # Standing Pelvis y=0.980; drops by -0.555 m in sternal rest so belly/chest wool & folded legs rest cleanly on y ~ 0.000 m!
    dy_pelvis = -0.12 * w_fore * (1.0 - w_hind) - 0.555 * w_hind + 0.003 * breath * w_hind
    dz_pelvis = 0.04 * w_fore * (1.0 - w_hind)

    R: Dict[str, np.ndarray] = {b[0]: np.eye(3) for b in LLAMA_BONES}
    pitch_torso = 0.28 * w_pitch
    R["Pelvis"] = rot_x(pitch_torso)
    R["Spine"]  = rot_x(0.02 * w_pitch - 0.006 * breath)
    R["Chest"]  = rot_x(0.02 * w_pitch + 0.008 * breath)
    R["Neck1"]  = rot_x(0.16 * w_pitch - 0.04 * w_hind - 0.010 * breath) @ rot_y(0.06 * math.sin(look_phase) * w_hind)
    R["Neck2"]  = rot_x(-0.08 * w_pitch + 0.03 * w_hind)
    R["Neck3"]  = rot_x(-0.18 * w_pitch + 0.02 * w_hind)
    R["Head"]   = rot_x(-0.12 * w_pitch) @ rot_y(0.08 * math.sin(look_phase) * w_hind)
    if w_hind > 0.85:
        R["Jaw"] = rot_x(0.055 * (0.5 + 0.5 * math.sin(chew_phase))) @ rot_y(0.065 * math.cos(chew_phase))
    R["EarL"]  = rot_z(0.08 * math.sin(look_phase * 2.0))
    R["EarR"]  = rot_z(-0.08 * math.cos(look_phase * 2.0))
    R["Tail1"] = rot_x(0.28 * w_hind)
    R["Tail2"] = rot_x(0.24 * w_hind)

    for pre in ("FrontL", "FrontR"):
        R[f"{pre}_Upper"]   = rot_x(0.58 * w_fore - pitch_torso * 0.95)
        R[f"{pre}_Forearm"] = rot_x(-2.06 * w_fore)
        R[f"{pre}_Carpus"]  = rot_x(2.92 * w_fore)
        R[f"{pre}_Foot"]    = rot_x(0.16 * w_fore)

    w_h_pre = w_fore * (1.0 - w_hind)
    for pre in ("BackL", "BackR"):
        R[f"{pre}_Thigh"]  = rot_x(-0.30 * w_h_pre - 0.26 * w_hind - pitch_torso * 0.85)
        R[f"{pre}_Stifle"] = rot_x(0.62 * w_h_pre + 1.40 * w_hind)
        R[f"{pre}_Hock"]   = rot_x(-0.38 * w_h_pre - 2.54 * w_hind)
        R[f"{pre}_Foot"]   = rot_x(-0.10 * w_hind)

    return np.array([0.0, dy_pelvis, dz_pelvis], dtype=np.float64), R


def make_llama_tracks(mode: str, dur: float, n_frames: int):
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    bnames = [b[0] for b in LLAMA_BONES]
    p_rest = np.array(LLAMA_BONES[0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []
    loop = mode not in ("couch", "rise")

    for t in times:
        u = float(t) / max(dur, 1e-6)
        ul = u % 1.0
        a1, a2 = TAU * ul, TAU * 2.0 * ul
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if mode in ("walk", "trot"):
            fast = (mode == "trot")
            amp_sw = 0.38 if fast else 0.27
            amp_kn = 0.46 if fast else 0.32
            d_pos[1] = (0.020 if fast else 0.010) * math.cos(a2)
            R["Pelvis"] = rot_z(0.026 * math.sin(a1))
            R["Chest"]  = rot_z(-0.024 * math.sin(a1))
            R["Neck1"]  = rot_x(0.045 * math.sin(a2))
            R["Neck3"]  = rot_x(-0.035 * math.sin(a2))
            R["Head"]   = rot_x(-0.030 * math.sin(a2))
            R["Tail1"]  = rot_z(0.14 * math.sin(a1))
            for side_pre, ph0 in ((("FrontL", "BackL"), 0.0), (("FrontR", "BackR"), 0.5)):
                ph = (ul + ph0) % 1.0
                sw = math.sin(TAU * ph)
                lift = max(0.0, math.cos(TAU * ph))
                fp, bp = side_pre
                R[f"{fp}_Upper"]   = rot_x(-amp_sw * 0.65 * sw)
                R[f"{fp}_Forearm"] = rot_x(-amp_sw * 0.45 * sw + amp_kn * 0.45 * lift)
                R[f"{fp}_Carpus"]  = rot_x(amp_kn * 0.75 * lift)
                R[f"{fp}_Foot"]    = rot_x(amp_sw * 0.85 * sw - amp_kn * 0.90 * lift)
                R[f"{bp}_Thigh"]   = rot_x(-amp_sw * 0.75 * sw)
                R[f"{bp}_Stifle"]  = rot_x(amp_kn * 0.55 * lift - amp_sw * 0.25 * sw)
                R[f"{bp}_Hock"]    = rot_x(-amp_kn * 0.75 * lift)
                R[f"{bp}_Foot"]    = rot_x(amp_sw * 0.85 * sw + amp_kn * 0.20 * lift)

        elif mode == "idle":
            br = math.sin(a1)
            d_pos[1] = 0.005 * br
            R["Spine"] = rot_x(-0.007 * br)
            R["Neck1"] = rot_y(0.06 * math.sin(a1)) @ rot_x(-0.015 * br)
            R["Head"]  = rot_y(0.09 * math.sin(a1)) @ rot_x(0.02 * math.cos(a2))
            R["Jaw"]   = rot_x(0.03 * max(0.0, math.sin(a2)))
            R["EarL"]  = rot_z(0.12 * math.sin(a2))
            R["EarR"]  = rot_z(-0.12 * math.cos(a2))
            R["Tail1"] = rot_z(0.12 * math.sin(a1))

        elif mode == "alert":
            # Alert high-puna sentinel stance: neck stretched tall, head raised, banana ears rotated sharply forward!
            br = math.sin(a2)
            scan = math.sin(a1)
            d_pos[1] = 0.012 + 0.004 * br
            R["Chest"] = rot_x(-0.04)
            R["Neck1"] = rot_x(-0.10) @ rot_y(0.10 * scan)
            R["Neck2"] = rot_x(-0.06) @ rot_y(0.08 * scan)
            R["Neck3"] = rot_x(0.04)
            R["Head"]  = rot_x(0.08) @ rot_y(0.14 * scan)
            # Banana ears pitched crisply forward (+X rot pitches +Y tip toward +Z!)
            R["EarL"]  = rot_x(0.28 + 0.04 * br) @ rot_z(-0.06)
            R["EarR"]  = rot_x(0.28 + 0.04 * br) @ rot_z( 0.06)
            R["Tail1"] = rot_x(-0.22)  # Alert raised tail!

        elif mode in ("graze", "idle_graze"):
            gw = float(smoothstep(0.08, 0.28, ul) * (1.0 - smoothstep(0.72, 0.92, ul))) if mode == "graze" else \
                 float(smoothstep(0.15, 0.36, ul) * (1.0 - smoothstep(0.68, 0.88, ul)))
            nib = gw * 0.06 * math.sin(TAU * 4.0 * ul)
            sweep = gw * 0.14 * math.sin(a2)
            d_pos[1] = -0.025 * gw
            R["Chest"] = rot_x(0.10 * gw)
            # Deep Andean camelid neck dip down to low puna ichu/bofedal turf!
            R["Neck1"] = rot_y(sweep * 0.55) @ rot_x(0.88 * gw)
            R["Neck2"] = rot_y(sweep * 0.45) @ rot_x(0.64 * gw + nib * 0.4)
            R["Neck3"] = rot_x(0.46 * gw + nib * 0.5)
            R["Head"]  = rot_x(-0.24 * gw - nib * 0.8)
            R["Jaw"]   = rot_x(0.07 * gw * (0.5 + 0.5 * math.sin(TAU * 5.0 * ul)))
            R["EarL"]  = rot_z(0.10 * math.sin(a2))
            R["EarR"]  = rot_z(-0.10 * math.cos(a2))

        elif mode == "couch":
            d_pos, R = _llama_couch_pose(u)
        elif mode == "rise":
            d_pos, R = _llama_couch_pose(1.0 - u)
        elif mode == "couched_idle":
            env = math.sin(math.pi * ul) ** 0.75
            d_pos, R = _llama_couch_pose(1.0, breath=math.sin(a1) * env, chew_phase=TAU * 4.0 * ul, look_phase=a1)

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    if loop:
        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        ptr[-1] = ptr[0].copy()
    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


def make_quadruped_highland_tracks(sp: Dict, mode: str, dur: float, n_frames: int):
    """Synthesize `idle`, `walk`, `trot`, `run`, `graze`, `idle_graze`, `alert`, `bark_herd` for vicuna, equids & dogs."""
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    kind = sp["kind"]
    bnames = [b[0] for b in sp["bones"]]
    bset = set(bnames)
    p_rest = np.array(sp["bones"][0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []

    for t in times:
        u = (float(t) / max(dur, 1e-6)) % 1.0
        a1, a2 = TAU * u, TAU * 2.0 * u
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if mode == "run":
            # Graceful bounding gallop (especially airy stotting puna bound for vicuna, athletic gallop for dog/pony)
            air_h = 0.085 if kind == "vicuna" else (0.055 if "dog" in kind else 0.045)
            d_pos[1] = air_h * math.sin(a1) + 0.02
            pitch_g = 0.14 * math.cos(a1)
            R["Pelvis"] = rot_x(pitch_g)
            R["Spine"]  = rot_x(-0.10 * math.sin(a1))
            R["Chest"]  = rot_x(-0.06 * math.cos(a1))
            R["Neck1"]  = rot_x(0.14 + 0.10 * math.sin(a1))
            R["Head"]   = rot_x(-0.12 - 0.08 * math.sin(a1))
            R["EarL"]   = rot_x(-0.22)
            R["EarR"]   = rot_x(-0.22)
            if "Tail1" in bset:
                R["Tail1"] = rot_x(-0.35 + 0.14 * math.sin(a1))
            if "Tail2" in bset:
                R["Tail2"] = rot_x(0.16 * math.cos(a1))
            # Asymmetric gallop lead phases: Forelegs (0.0, 0.14), Hindlegs (0.50, 0.64)
            for pre, ph0 in (("FrontL", 0.0), ("FrontR", 0.14), ("BackL", 0.50), ("BackR", 0.64)):
                ph = (u + ph0) % 1.0
                sw = math.sin(TAU * ph)
                lift = max(0.0, math.cos(TAU * ph))
                R[f"{pre}_Upper"] = rot_x(-0.56 * sw - pitch_g * 0.6)
                R[f"{pre}_Lower"] = rot_x(0.68 * lift)
                R[f"{pre}_Hoof"]  = rot_x(0.45 * sw - 0.55 * lift)

        elif mode in ("walk", "trot"):
            is_trot = (mode == "trot")
            sw_amp = 0.40 if is_trot else 0.28
            kn_amp = 0.48 if is_trot else 0.34
            d_pos[1] = (0.020 if is_trot else 0.010) * math.cos(a2)
            R["Pelvis"] = rot_z(0.024 * math.sin(a1))
            R["Spine"]  = rot_x(-0.018 * math.cos(a2))
            R["Chest"]  = rot_z(-0.024 * math.sin(a1))
            R["Neck1"]  = rot_x(0.055 * math.sin(a2))
            R["Head"]   = rot_x(-0.045 * math.sin(a2))
            R["EarL"]   = rot_z(0.08 * math.sin(a2))
            R["EarR"]   = rot_z(-0.08 * math.sin(a2))
            if "Tail1" in bset:
                R["Tail1"] = rot_y(0.16 * math.sin(a1)) if "dog" in kind else rot_z(0.14 * math.sin(a1))
            if "Tail2" in bset:
                R["Tail2"] = rot_y(0.22 * math.sin(a1 - 0.5)) if "dog" in kind else rot_z(0.18 * math.sin(a1 - 0.5))
            phases = (("FrontL", 0.0), ("BackR", 0.0), ("FrontR", 0.5), ("BackL", 0.5)) if is_trot else \
                     (("FrontL", 0.0), ("BackR", 0.25), ("FrontR", 0.5), ("BackL", 0.75))
            for pre, ph0 in phases:
                ph = (u + ph0) % 1.0
                sw = math.sin(TAU * ph)
                lift = max(0.0, math.cos(TAU * ph))
                R[f"{pre}_Upper"] = rot_x(-sw_amp * sw)
                R[f"{pre}_Lower"] = rot_x(kn_amp * lift)
                R[f"{pre}_Hoof"]  = rot_x(sw_amp * sw - kn_amp * lift)

        elif mode == "bark_herd":
            # Play-bow / barking herd-drive stance: forequarters bow low, hindquarters stay high, double bark snap & brisk tail wag!
            bow = float(smoothstep(0.06, 0.22, u) * (1.0 - smoothstep(0.78, 0.94, u)))
            bark1 = math.exp(-(((u - 0.34) / 0.06) ** 2))
            bark2 = math.exp(-(((u - 0.58) / 0.06) ** 2))
            bark = max(bark1, bark2)
            d_pos[1] = -0.055 * bow
            d_pos[2] = -0.03 * bow + 0.035 * bark
            R["Pelvis"] = rot_x(0.26 * bow)   # Pitches chest down into play-bow while rump stays high!
            R["Spine"]  = rot_x(-0.08 * bow)
            R["Neck1"]  = rot_x(-0.32 * bow - 0.12 * bark) @ rot_y(0.08 * math.sin(a2))
            R["Neck2"]  = rot_x(-0.14 * bow)
            R["Head"]   = rot_x(-0.08 * bow - 0.14 * bark)
            if "Jaw" in bset:
                R["Jaw"] = rot_x(0.42 * bark)  # Wide barking jaw snap!
            R["EarL"]   = rot_x(0.24 * bow + 0.12 * bark)
            R["EarR"]   = rot_x(0.24 * bow + 0.12 * bark)
            if "Tail1" in bset:
                R["Tail1"] = rot_x(-0.28 * bow) @ rot_y(0.32 * math.sin(TAU * 4.0 * u))
            if "Tail2" in bset:
                R["Tail2"] = rot_y(0.38 * math.sin(TAU * 4.0 * u - 0.5))
            if "Tail3" in bset:
                R["Tail3"] = rot_y(0.40 * math.sin(TAU * 4.0 * u - 1.0))
            for pre in ("FrontL", "FrontR"):
                R[f"{pre}_Upper"] = rot_x(-0.52 * bow)
                R[f"{pre}_Lower"] = rot_x(0.68 * bow)
                R[f"{pre}_Hoof"]  = rot_x(-0.42 * bow)
            for pre in ("BackL", "BackR"):
                R[f"{pre}_Upper"] = rot_x(-0.22 * bow)
                R[f"{pre}_Lower"] = rot_x(0.10 * bow)
                R[f"{pre}_Hoof"]  = rot_x(-0.14 * bow)

        elif mode == "alert":
            br = math.sin(a2)
            scan = math.sin(a1)
            d_pos[1] = 0.008 + 0.003 * br
            R["Neck1"] = rot_x(-0.10) @ rot_y(0.12 * scan)
            if "Neck3" in bset:
                R["Neck3"] = rot_x(0.05)
            R["Head"]  = rot_x(0.06) @ rot_y(0.14 * scan)
            R["EarL"]  = rot_x(0.26)
            R["EarR"]  = rot_x(0.26)

        elif mode == "idle":
            br = math.sin(a1)
            d_pos[1] = 0.004 * br
            R["Spine"] = rot_x(-0.008 * br)
            R["Neck1"] = rot_y(0.08 * math.sin(a1)) @ rot_x(-0.018 * br)
            R["Head"]  = rot_y(0.11 * math.sin(a1)) @ rot_x(0.03 * math.cos(a2))
            if "Jaw" in bset:
                R["Jaw"] = rot_x(0.04 * (0.5 + 0.5 * math.sin(TAU * 3.0 * u)))
            R["EarL"]  = rot_z(0.14 * math.sin(a2))
            R["EarR"]  = rot_z(-0.14 * math.cos(a2))
            if "Tail1" in bset:
                R["Tail1"] = rot_y(0.18 * math.sin(a2)) if "dog" in kind else rot_z(0.14 * math.sin(a1))
            if "Tail2" in bset:
                R["Tail2"] = rot_y(0.24 * math.sin(a2 - 0.5)) if "dog" in kind else rot_z(0.18 * math.sin(a1 - 0.5))

        else:
            # `graze` or `idle_graze`
            gw = float(smoothstep(0.08, 0.28, u) * (1.0 - smoothstep(0.72, 0.92, u))) if mode == "graze" else \
                 float(smoothstep(0.15, 0.36, u) * (1.0 - smoothstep(0.68, 0.88, u)))
            nib = gw * 0.06 * math.sin(TAU * 5.0 * u)
            sweep = gw * 0.16 * math.sin(a2)
            d_pos[1] = -0.02 * gw
            R["Chest"] = rot_x(0.10 * gw)
            R["Neck1"] = rot_y(sweep * 0.55) @ rot_x((0.76 if kind == "vicuna" else 0.66) * gw)
            R["Neck2"] = rot_y(sweep * 0.45) @ rot_x((0.56 if kind == "vicuna" else 0.48) * gw + nib * 0.5)
            if "Neck3" in bset:
                R["Neck3"] = rot_x(0.38 * gw + nib * 0.5)
            R["Head"]  = rot_x(-0.22 * gw - nib)
            if "Jaw" in bset:
                R["Jaw"] = rot_x(0.06 * gw * (0.5 + 0.5 * math.sin(TAU * 6.0 * u)))
            R["EarL"]  = rot_z(0.10 * math.sin(a2))
            R["EarR"]  = rot_z(-0.10 * math.cos(a2))
            if "Tail1" in bset:
                R["Tail1"] = rot_z(0.18 * math.sin(TAU * 2.0 * u))

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    ptr[-1] = ptr[0].copy()
    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


def _condor_pose_frame(mode: str, u: float):
    """Synthesize `soar_glide`, `flap`, or `perch_idle` for the 2.80 m Highland Condor."""
    a1, a2 = TAU * u, TAU * 2.0 * u
    bnames = [b[0] for b in CONDOR_BONES]
    R = {nm: np.eye(3) for nm in bnames}
    d_pos = np.zeros(3, dtype=np.float64)

    if mode in ("perch_idle", "idle"):
        # Proud crag perch: talons stay planted on y = 0.000 m, wings Z-folded neatly back against body flanks!
        br = math.sin(a1)
        look = math.sin(a1)
        R["Spine"] = rot_x(-0.015 * br)
        R["Neck1"] = rot_y(0.14 * look) @ rot_x(-0.02 * br)
        R["Neck2"] = rot_y(0.18 * look)
        R["Head"]  = rot_y(0.26 * look) @ rot_x(0.05 * math.cos(a2))
        R["Jaw"]   = rot_x(0.03 * max(0.0, math.sin(a2)))
        R["Tail1"] = rot_x(0.04 * br)

        # Clean avian Z-fold: Shoulder sweeps wing backward along flank & slightly down, Elbow folds forearm up/forward, Wrist sweeps primaries back along tail!
        for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
            R[f"{side}_Shoulder"]  = rot_y(s * (1.42 + 0.01 * br)) @ rot_z(-s * 0.52) @ rot_x(-0.18)
            R[f"{side}_Elbow"]     = rot_y(-s * 2.28) @ rot_z(s * 0.34)
            R[f"{side}_Wrist"]     = rot_y(s * 2.34) @ rot_z(-s * 0.16)
            R[f"{side}_Primaries"] = rot_y(s * 0.14)

    elif mode in ("soar_glide", "fly"):
        # Outspread 2.80 m wings banking gently on puna thermals with subtle primary finger-feather aero-twist!
        bank = 0.19 * math.sin(a1)
        lift = 0.055 * math.cos(a1)
        d_pos[1] = 0.22 + lift
        d_pos[0] = 0.12 * math.cos(a1)
        R["Pelvis"] = rot_z(bank) @ rot_x(0.46)  # Streamlined horizontal flight pitch
        R["Spine"]  = rot_x(0.08)
        R["Neck1"]  = rot_x(-0.32)
        R["Head"]   = rot_x(-0.18) @ rot_y(-0.14 * math.sin(a1))
        R["Tail1"]  = rot_x(0.32) @ rot_z(-0.14 * math.sin(a1))
        # Tuck raptor legs smoothly back under tail coverts
        for pre in ("LegL", "LegR"):
            R[f"{pre}_Thigh"]  = rot_x(0.95)
            R[f"{pre}_Tarsus"] = rot_x(-1.35)
            R[f"{pre}_Foot"]   = rot_x(0.85)
        for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
            flutter = 0.028 * math.sin(TAU * 3.0 * u + s * 0.7)
            R[f"{side}_Shoulder"]  = rot_z(s * (0.09 + 0.025 * math.cos(a1))) @ rot_x(-0.46)
            R[f"{side}_Elbow"]     = rot_z(s * 0.04)
            R[f"{side}_Wrist"]     = rot_z(s * (0.05 + flutter))
            R[f"{side}_Primaries"] = rot_z(s * (0.09 + 1.6 * flutter)) @ rot_x(-0.06 + flutter)

    elif mode == "flap":
        # Powerful deep slow condor wingbeat across full 2.80 m span
        beat = math.sin(a1)
        lag1 = math.sin(a1 - 0.55)
        lag2 = math.sin(a1 - 1.05)
        d_pos[1] = 0.24 - 0.075 * beat
        R["Pelvis"] = rot_x(0.44 + 0.05 * beat)
        R["Spine"]  = rot_x(0.08)
        R["Neck1"]  = rot_x(-0.30 - 0.04 * beat)
        R["Head"]   = rot_x(-0.18)
        R["Tail1"]  = rot_x(0.30 + 0.08 * beat)
        for pre in ("LegL", "LegR"):
            R[f"{pre}_Thigh"]  = rot_x(0.95)
            R[f"{pre}_Tarsus"] = rot_x(-1.35)
            R[f"{pre}_Foot"]   = rot_x(0.85)
        for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
            up_cup = max(0.0, beat)
            R[f"{side}_Shoulder"]  = rot_x(-0.44) @ rot_z(s * 0.48 * beat)
            R[f"{side}_Elbow"]     = rot_z(s * 0.24 * lag1) @ rot_y(s * 0.20 * up_cup)
            R[f"{side}_Wrist"]     = rot_z(s * 0.28 * lag2) @ rot_y(-s * 0.18 * up_cup)
            R[f"{side}_Primaries"] = rot_z(s * 0.26 * lag2) @ rot_x(-0.10 * beat)

    return d_pos, R


def make_condor_tracks(mode: str, dur: float, n_frames: int):
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    bnames = [b[0] for b in CONDOR_BONES]
    p_rest = np.array(CONDOR_BONES[0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []
    for t in times:
        u = (float(t) / max(dur, 1e-6)) % 1.0
        d_pos, R = _condor_pose_frame(mode, u)
        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)
    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    ptr[-1] = ptr[0].copy()
    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


def make_viscacha_tracks(mode: str, dur: float, n_frames: int):
    """Synthesize `idle` (sunning upright, nose/ear twitch), `hop` (`walk`), and `forage` (`idle_graze`) for Viscacha."""
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    bnames = [b[0] for b in VISCACHA_BONES]
    p_rest = np.array(VISCACHA_BONES[0][2], dtype=np.float64)
    rots = {nm: [] for nm in bnames}
    ptr = []

    for t in times:
        u = (float(t) / max(dur, 1e-6)) % 1.0
        a1, a2 = TAU * u, TAU * 2.0 * u
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if mode == "idle":
            # Sunning upright on haunches: hind soles planted on y=0, forepaws tucked politely, rapid nose & ear twitches!
            br = math.sin(a1)
            twitch = math.sin(TAU * 6.0 * u) * max(0.0, math.sin(a2))
            R["Spine"] = rot_x(-0.14 - 0.015 * br)
            R["Chest"] = rot_x(-0.08 + 0.015 * br)
            R["Neck1"] = rot_y(0.10 * math.sin(a1))
            R["Head"]  = rot_x(0.16 + 0.03 * twitch) @ rot_y(0.12 * math.sin(a1))
            R["Jaw"]   = rot_x(0.06 * abs(twitch))
            # Independent expressive rabbit-ear radar flicks!
            R["EarL"]  = rot_z(0.18 * math.sin(TAU * 3.0 * u)) @ rot_x(0.12 * math.cos(a2))
            R["EarR"]  = rot_z(-0.18 * math.cos(TAU * 2.0 * u)) @ rot_x(0.10 * math.sin(a2))
            R["Tail1"] = rot_x(0.05 * br) @ rot_z(0.06 * math.sin(a1))
            R["Tail2"] = rot_x(0.06 * math.cos(a1))
            for pre in ("FrontL", "FrontR"):
                R[f"{pre}_Upper"] = rot_x(-0.22)
                R[f"{pre}_Lower"] = rot_x(-0.35 + 0.06 * br)

        elif mode in ("hop", "walk"):
            # Agile rock-to-rock bounding hop!
            air = max(0.0, math.sin(math.pi * u))
            crouch = math.sin(TAU * u)
            d_pos[1] = 0.135 * (air ** 1.35)
            pitch_h = -0.26 * crouch
            R["Pelvis"] = rot_x(pitch_h)
            R["Spine"]  = rot_x(0.22 * air)
            R["Head"]   = rot_x(-0.18 * air - pitch_h * 0.5)
            R["EarL"]   = rot_x(-0.28 * air)
            R["EarR"]   = rot_x(-0.28 * air)
            # Upward-curled plume tail uncurls slightly for mid-air balance!
            R["Tail1"]  = rot_x(-0.32 * air)
            R["Tail2"]  = rot_x(-0.24 * air)
            for pre in ("FrontL", "FrontR"):
                R[f"{pre}_Upper"] = rot_x(-0.55 * air)
                R[f"{pre}_Lower"] = rot_x(0.30 * air)
            for pre in ("BackL", "BackR"):
                R[f"{pre}_Thigh"] = rot_x(0.65 * air - pitch_h * 0.8)
                R[f"{pre}_Leg"]   = rot_x(-0.75 * air)
                R[f"{pre}_Foot"]  = rot_x(0.45 * air)

        else:
            # `forage` or `idle_graze`: pitching down to nibble puna moss & cushion plants between boulders
            fw = float(smoothstep(0.10, 0.28, u) * (1.0 - smoothstep(0.74, 0.92, u)))
            nib = fw * 0.08 * math.sin(TAU * 6.0 * u)
            d_pos[1] = -0.022 * fw
            R["Spine"] = rot_x(0.42 * fw)
            R["Chest"] = rot_x(0.28 * fw)
            R["Neck1"] = rot_x(0.24 * fw) @ rot_y(0.14 * fw * math.sin(a2))
            R["Head"]  = rot_x(-0.18 * fw + nib * 0.5)
            R["Jaw"]   = rot_x(0.14 * fw * (0.5 + 0.5 * math.sin(TAU * 7.0 * u)))
            R["EarL"]  = rot_x(0.18 * fw) @ rot_z(0.14 * math.sin(a2))
            R["EarR"]  = rot_x(0.18 * fw) @ rot_z(-0.14 * math.cos(a2))
            R["Tail1"] = rot_z(0.12 * math.sin(a2))
            for pre in ("FrontL", "FrontR"):
                R[f"{pre}_Upper"] = rot_x(-0.38 * fw)
                R[f"{pre}_Lower"] = rot_x(0.22 * fw)

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    for nm in bnames:
        rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
    ptr[-1] = ptr[0].copy()
    return "Pelvis", np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


# ==============================================================================
# 12. Mathematical Forward-Kinematics LBS Self-Audit & Bundle Export
# ==============================================================================

def _eval_lbs_bounds(sp: Dict, d_root: np.ndarray, R_loc: Dict[str, np.ndarray]) -> Tuple[np.ndarray, np.ndarray]:
    bones = sp["bones"]
    bidx = {b[0]: i for i, b in enumerate(bones)}
    jpos = [np.array(b[2], dtype=np.float64) for b in bones]
    P, _, _, _, JT, WT_u8, _ = sp["mesh"]
    WT = WT_u8.astype(np.float64) / 255.0
    Rw, Pw = {}, {}
    for i, (bn, pa, _) in enumerate(bones):
        rl = R_loc[bn]
        if pa is None:
            Rw[i] = rl
            Pw[i] = jpos[i] + d_root
        else:
            pi = bidx[pa]
            Rw[i] = Rw[pi] @ rl
            Pw[i] = Pw[pi] + Rw[pi] @ (jpos[i] - jpos[pi])
    V = np.zeros_like(P, dtype=np.float64)
    for s_i in range(4):
        ji = JT[:, s_i]
        wi = WT[:, s_i][:, None]
        for bi in np.unique(ji):
            m = ji == bi
            if np.any(m):
                V[m] += wi[m] * ((P[m].astype(np.float64) - jpos[bi]) @ Rw[bi].T + Pw[bi])
    return V.min(axis=0), V.max(axis=0)


def build_ehighlands_bundle() -> Dict:
    """Build atlas, Stage B3 donkey Qirba tack, and all 7 rigged Eastern Highlands & Pastoral species + self-audits."""
    print("=== Building Eastern Highlands (Guari, Apu's Pasture, Hill Talei) & Stage B3 Rigged Fauna ===")
    eh_alb, eh_nrm, eh_orm = build_ehighlands_atlas()

    qirba_full = build_donkey_qirba_panniers(full=True)
    qirba_empty = build_donkey_qirba_panniers(full=False)

    llama = build_llama()
    vicuna = build_vicuna()
    hill_pony = build_hill_pony()
    mule_rigged = build_smuggler_mule()
    herding_dog = build_pastoral_dog()
    condor = build_condor()
    viscacha = build_viscacha()

    # 1. Verify Llama stand / kneel / sternal couch LBS bounds
    l0_min, l0_max = _eval_lbs_bounds(llama, *_llama_couch_pose(0.0))
    lk_min, lk_max = _eval_lbs_bounds(llama, *_llama_couch_pose(0.48))
    lc_min, lc_max = _eval_lbs_bounds(llama, *_llama_couch_pose(1.0))
    print(f"  [LBS Audit] llama stand      (u=0.00): y = [{l0_min[1]:+.4f} .. {l0_max[1]:.3f}] m")
    print(f"  [LBS Audit] llama kneel      (u=0.48): y = [{lk_min[1]:+.4f} .. {lk_max[1]:.3f}] m")
    print(f"  [LBS Audit] llama couched    (u=1.00): y = [{lc_min[1]:+.4f} .. {lc_max[1]:.3f}] m")
    assert abs(float(l0_min[1])) < 1e-4, f"llama not flush on y=0 ({l0_min[1]})!"
    assert -0.05 <= float(lc_min[1]) <= 0.06, f"llama couched min_y out of range ({lc_min[1]:.3f})!"

    # 2. Verify Condor 2.80 m wingspan & folded perch_idle LBS bounds
    c_p = condor["mesh"][0]
    span_x = float(c_p[:, 0].max() - c_p[:, 0].min())
    cp_min, cp_max = _eval_lbs_bounds(condor, *_condor_pose_frame("perch_idle", 0.0))
    fold_w = float(cp_max[0] - cp_min[0])
    print(f"  [LBS Audit] condor soar span : W = {span_x:.3f} m | perch_idle folded W = {fold_w:.3f} m, y = [{cp_min[1]:+.4f} .. {cp_max[1]:.3f}] m")
    assert 2.75 <= span_x <= 2.86, f"condor wingspan out of ~2.8m spec ({span_x:.3f}m)!"
    assert fold_w < 0.95 and float(cp_min[1]) >= -0.02, f"condor perch_idle fold invalid: W={fold_w:.3f}, min_y={cp_min[1]:.3f}"

    species_list = [llama, vicuna, hill_pony, mule_rigged, herding_dog, condor, viscacha]
    for sp in species_list:
        P, _, _, _, _, WT, _ = sp["mesh"]
        assert abs(float(P[:, 1].min())) < 1e-4, f"{sp['name']} min_y != 0!"
        assert np.all(WT.astype(np.int32).sum(axis=-1) == 255), f"{sp['name']} skin weights != 255!"
        for tn, tt in sp["tack_slots"].items():
            assert np.all(tt[5].astype(np.int32).sum(axis=-1) == 255), f"{tn} skin weights != 255!"

    return {
        "atlas_jpgs": (eh_alb, eh_nrm, eh_orm),
        "donkey_qirba_tack": {
            "Slot_Tack_QirbaFull":  qirba_full,
            "Slot_Tack_QirbaEmpty": qirba_empty,
        },
        "species": species_list,
    }


if __name__ == "__main__":
    from build_esper_solta_fauna_rigged import build_and_merge
    build_and_merge()
