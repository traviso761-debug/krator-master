#!/usr/bin/env python3
"""The Black Ninth's outfits (BF-11), every tier and the props made for them. The one source for this band: the W2, W3a and
W3f builders no longer make any of it.

The design is godot/black_ninth/PLAN.md, section 6 ("What they wear"): **rank is counted in dyes**. Undyed wool goes through eight
vats, one for each Order's colour, and comes out black; whoever has all eight keeps a thread of each in the hem. The bones are
Persian, Mughal, Tibetan and cholet: the jama's fitted crossed bodice and full pleated skirt, the chuba worn off one shoulder,
the heavy pleated cloak of the big monasteries, a wound turban. Japan is a mood (lacquer, a demon's face), never a cut.
The house does everything against the hand, so every robe here is closed the wrong way, right over left.

Eleven tiers of the `bandits` people, region `bf11_black_ninth`:

  bf11_undyed          raw wool, a shawl over the left shoulder, a wrapped skirt, a rope, a wooden tally
  bf11_novice          four dyes, and bf11_novice_two and bf11_novice_six at two and six: a long robe, a scapular, a cloth over the mouth
  bf11_ronin_warden    a road warden's coat dipped to the ribs, one lamellar shoulder, a yak-felt half cloak, no badge
  bf11_sworn           eight dyes: a pleated robe, lacquer at the throat and forearms, a monk's cloak, an iron half-mask
  bf11_shadow          matt black, close, a scarf-cloak, a yak-hair veil
  bf11_shadow_pilgrim  the kora pilgrim to the life, but for a cord of eight threads on the wrong side
  bf11_lieutenant      the Purse, the Tongue and the Hand: black silk shot with violet, lamellar, a tall veiled turban
  boss_shadow_abbot_bf11   the leader: two robes, armour on the bare sword side, the great cloak, the mask, the ninth spoke
  bf11_sweeper         the leader on the other six days, in patched raw wool with his own face

**The cloth step moves every tier** (krator/character/kchar_skirt.gd, kchar_cape.gd; read their heads for what they take). So a robe
is a torso piece to the waist, a sash over the join and one closed skirt tube in the legs slot that reads as the same garment
(`robe_skirt`); a cloak or a shawl is one open sheet, the only part of its back piece (`back_sheet`). Neither carries a chain
(`Part.cloth` stays None), and nothing hangs in front of a skirt: a sash's ends and an outer robe's hem are painted on the tube,
because the step lets no ring stand out past the rings under it and moves no loose panel yet.
What hangs to the heels, robe or cloak, carries `feet_out` in its kit entry: the step then keeps it off the feet as well as the legs
(_feet_out in kchar_figure.gd), or the heel lifted in a stride comes out through the hem. A sheet wide enough to hang over the arms
carries `over_arms` (_arms_under there): left and right, how much thicker the sleeve under it is than the forearm the step knows, in
metres; 0 for an arm it leaves bare, or that a scarf hangs beside, whose wrist and hand alone take the sheet's edge along. Without it a
cuff and a hand stood out of the cloak each time the arm swung back.
**A crowd's figure runs no cloth step** (most towns set the crowd's `cloth_hero_dist` to 0): there a robe goes with the legs as it is
skinned, and in a stride its hem swings out a hand and more through the cloak or the shawl over it. Every back sheet therefore carries
`over_robe` (OVER_ROBE): while it is not simulated, a viewer behind it is shown the sheet in front of the robe.
**An inside is a lining**: every piece carries `true_inside`, or the inside of a black cloak or hem shows as a pale sheet (kchar_push_body).
**Wool is matt**: every piece carries `matt` there too. What is rougher than about 0.7 gives back almost no glancing light, or a fold's edge
draws a pale line on black wool with the light behind it; silk, lacquer and iron are smoother than that and keep their shine. The same key
squares the tangents to the normal: a fold that the cloth step had bent caught the light in a white streak before.

Colours, threads, woven wheels and mends are painted straight on a part's strip of the textures, measured in metres
(`Strip`, `paint_scope`), over the library's cloth: `Part.bn_paint` is a function that takes the strip.

    python godot/tools/godot_native_garments/black_ninth_native.py              build both bodies, audit, write the manifest
    python ... --only abbot --sex m                                             a tier or two while working on them (no manifest)
    python ... --props                                                          the props alone
    python godot/tools/godot_native_garments/patch_native_overlay.py out/z_outlaw_w9_black_ninth_manifest.json
"""
from __future__ import annotations

import argparse
import base64
import contextlib
import json
import math
import struct
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib
import compiler as gnat  # noqa: E402  (it puts core/charactermodels/tools on the path: glbio, garments)
import glbio
import outlaw_bands_lib as ob
import outlaw_headgear_lib as hg
import outlaw_bands_props_a as pra
from garments import core
from garments.core import J, L, R, Part, first_hit, set_body, spine_at
from garments.paint import B, P, PN
from garments.types.accoutrements import blob
from garments.types.footwear import boots
from garments.types.limbs import limb_tube, trousers
from garments.types.torso import torso_tube

BAND = "bf11_black_ninth"
MANIFEST_STEM = "z_outlaw_w9_black_ninth"
TAU = 2.0 * math.pi

# ---------------------------------------------------------------------------------------------------------------
# Palette. The mud a robe goes through on its way to black, the eight Orders' colours (threads only: a hue is never on
# more than a thread, a cord or a hem), and four blacks that do not read alike: wool, silk, lacquer, iron.
# A black cloth's albedo stays at #151418 or above: under it folds vanish and the figure is a hole (PLAN.md, law 2)
# ---------------------------------------------------------------------------------------------------------------
BN_HEX: Dict[str, str] = {
    "bn_raw": "#a2927a", "bn_raw_dk": "#786a55", "bn_raw_lt": "#b8a98e", "bn_rope": "#8f7b58",
    "bn_two": "#7a6149", "bn_two_dk": "#574332", "bn_four": "#4f4339", "bn_four_dk": "#372e28",
    "bn_six": "#36302f", "bn_six_dk": "#262222",
    "bn_wool": "#1c1a1e", "bn_wool_dk": "#171519", "bn_wool_lt": "#29262c", "bn_matt": "#151418",
    "bn_turban": "#19171b", "bn_turban_hi": "#1f1d22",
    "bn_silk": "#1e182b", "bn_silk_hi": "#35274f", "bn_silk_dk": "#17121f",
    "bn_lac": "#141216", "bn_lac_hi": "#2b262e", "bn_lac_red": "#3a1512",
    "bn_iron": "#3c3b3e", "bn_iron_dk": "#262528", "bn_felt": "#33302f", "bn_yak": "#241f1c",
    "bn_gilt": "#c49a45", "bn_gilt_dk": "#7d5f2b", "bn_bone": "#cfc3a6", "bn_wood": "#7b5a37", "bn_wood_dk": "#4c3621",
    "bn_warden": "#404a53", "bn_warden_dk": "#2d353c", "bn_under": "#211d1b",
}
# the Orders in the order of the vats, crimson to white: Flashing Eye, History Monks, Beacon, Viridian Thought, Iridescent,
# Azure Dream, Violet Storm, White Lily (PLAN.md section 1). Yarn colours: a little dull, never pure
ORDER_HEX = ["#a3202c", "#d98a1f", "#d6b23c", "#3f7d43", "#2f9d94", "#2f55a8", "#6a3aa0", "#e6e0d0"]
ob.OUT_HEX.update(BN_HEX)
ob.OUT_HEX.update({f"bn_t{k}": h for k, h in enumerate(ORDER_HEX)})


def lin(c: Any) -> np.ndarray:
    """A palette name, a hex or a linear triple as a linear RGB array."""
    if isinstance(c, str):
        return np.asarray(gnat.srgb_hex_to_lin(c if c.startswith("#") else ob.OUT_HEX[c]), dtype=np.float32)
    return np.asarray(c, dtype=np.float32)


# ===============================================================================================================
# 1. PAINT: one part's strip of the piece's textures, in metres
# ===============================================================================================================
class Strip:
    """A part's strip of the albedo, roughness, metal, AO and height, to be drawn on in metres.

    `u` runs round (or across) the part 0..1, `y` is metres down from its first row, `x(u0)` metres round from the line u0
    (the near way round on a closed part). Draw with `put(mask, ...)`; masks come from the distance helpers below. `h` is
    a height in metres: the normal map is taken from it at the end, over the library cloth's own."""

    def __init__(self, part: Part, alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray) -> None:
        self.part, self.alb, self.rgh, self.met, self.ao = part, alb, rgh, met, ao
        self.H, self.W = alb.shape[:2]
        G = np.asarray(part.P, float)
        self.closed = bool(part.closed)
        Gw = np.concatenate([G, G[:, :1]], 1) if self.closed else G
        down = np.linalg.norm(np.diff(Gw, axis=0), axis=2).mean(1)
        yr = np.concatenate([[0.0], np.cumsum(down)])
        cr = np.linalg.norm(np.diff(Gw, axis=1), axis=2).sum(1)
        v = (np.arange(self.H) + 0.5) / self.H
        rr = np.linspace(0.0, 1.0, len(yr))
        self.v = v[:, None].astype(np.float32)
        self.y = np.interp(v, rr, yr)[:, None].astype(np.float32)
        self.circ = np.maximum(np.interp(v, rr, cr), 1e-4)[:, None].astype(np.float32)
        self.L = float(yr[-1])
        self.u = ((np.arange(self.W) + 0.5) / self.W)[None, :].astype(np.float32)
        self.py = self.L / self.H
        self.pu = self.circ / self.W
        self.h = np.zeros((self.H, self.W), dtype=np.float32)
        self.gx: Any = 0.0                                  # slopes (metres a metre) added to the height's own, along +u and +v
        self.gy: Any = 0.0
        self.threads = 1.0                                  # how much of the library cloth's own normal stays (0 for polished lacquer)
        lum = alb.mean(-1)
        self.weave = np.clip(lum / max(float(lum.mean()), 1e-5), 0.45, 1.8)[..., None]

    # ---- coordinates and masks
    def x(self, u0: float) -> np.ndarray:
        d = self.u - u0
        if self.closed:
            d = (d + 0.5) % 1.0 - 0.5
        return d * self.circ

    @property
    def yb(self) -> np.ndarray:
        """metres up from the last row (a hem)"""
        return self.L - self.y

    def aa(self, d: np.ndarray, soft: float = 0.0) -> np.ndarray:
        """A signed distance in metres to a 0..1 mask, a pixel soft (or `soft` metres)."""
        s = max(soft, float(max(self.py, float(self.pu.mean()))))
        return np.clip(0.5 - d / s, 0.0, 1.0)

    def grid(self, g: np.ndarray) -> np.ndarray:
        """Values on the part's own rows and columns, spread over the strip."""
        g = np.asarray(g, float)
        if self.closed:
            g = np.concatenate([g, g[:, :1]], 1)
        r, c = g.shape
        fy, fx = np.clip(self.v[:, 0], 0, 1) * (r - 1), self.u[0] * (c - 1)
        y0, x0 = np.clip(fy.astype(int), 0, r - 2), np.clip(fx.astype(int), 0, c - 2)
        ty, tx = (fy - y0)[:, None], (fx - x0)[None, :]
        a, b = g[y0][:, x0], g[y0][:, x0 + 1]
        d, e = g[y0 + 1][:, x0], g[y0 + 1][:, x0 + 1]
        return ((a * (1 - tx) + b * tx) * (1 - ty) + (d * (1 - tx) + e * tx) * ty).astype(np.float32)

    def noise(self, seed: int, nu: int, nv: int) -> np.ndarray:
        """Smooth noise 0..1, `nu` cells round and `nv` down (it closes round a closed part)."""
        rng = np.random.default_rng(seed)
        g = rng.random((nv + 1, nu))
        g = np.concatenate([g, g[:, :1] if self.closed else rng.random((nv + 1, 1))], 1)
        fy, fx = self.v[:, 0] * nv, self.u[0] * nu
        y0, x0 = np.clip(fy.astype(int), 0, nv - 1), np.clip(fx.astype(int), 0, nu - 1)
        ty, tx = fy - y0, fx - x0
        ty, tx = (ty * ty * (3 - 2 * ty))[:, None], (tx * tx * (3 - 2 * tx))[None, :]
        a, b = g[y0][:, x0], g[y0][:, x0 + 1]
        c, d = g[y0 + 1][:, x0], g[y0 + 1][:, x0 + 1]
        return ((a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty).astype(np.float32)

    def fbm(self, seed: int, nu: int, nv: int, octaves: int = 4) -> np.ndarray:
        out, amp, tot = np.zeros((self.H, self.W), np.float32), 1.0, 0.0
        for k in range(octaves):
            out += amp * self.noise(seed + 17 * k, nu << k, max(1, nv << k))
            tot += amp
            amp *= 0.55
        return out / tot

    # ---- drawing
    def put(self, m: np.ndarray, col: Any = None, rough: Optional[float] = None, metal: Optional[float] = None,
            h: Optional[float] = None, ao: Optional[float] = None, weave: float = 0.6, tint: Optional[float] = None) -> None:
        """Lay a colour, a roughness, a metalness, a height (metres, added) or an occlusion where the mask is. `weave` is how
        much of the cloth's own light and dark stays in the new colour (0 for metal and lacquer); `tint` multiplies instead."""
        m = np.broadcast_to(np.asarray(m, np.float32), (self.H, self.W))
        m3 = m[..., None]
        if tint is not None:
            self.alb *= 1.0 + m3 * (tint - 1.0)
        if col is not None:
            c = lin(col)[None, None, :] * (1.0 + weave * (self.weave - 1.0))
            self.alb[:] = self.alb * (1.0 - m3) + c * m3
        if rough is not None:
            self.rgh[:] = self.rgh * (1.0 - m) + rough * m
        if metal is not None:
            self.met[:] = self.met * (1.0 - m) + metal * m
        if ao is not None:
            self.ao *= 1.0 + m * (ao - 1.0)
        if h is not None:
            self.h += h * m

    def normal(self) -> np.ndarray:
        """The height as a tangent-space normal: rows run down +v, columns along +u (the compiler's own signs)."""
        hx = (np.roll(self.h, -1, 1) - np.roll(self.h, 1, 1)) / (2.0 * self.pu)
        if not self.closed:
            hx[:, 0] = hx[:, -1] = 0.0
        hy = np.zeros_like(self.h)
        hy[1:-1] = (self.h[2:] - self.h[:-2]) / (2.0 * self.py)
        n = np.dstack([-(hx + self.gx), -(hy + self.gy), np.ones_like(hx)])
        return (n / np.linalg.norm(n, axis=-1, keepdims=True)).astype(np.float32)


def seg(x: np.ndarray, y: np.ndarray, a: Tuple[float, float], b: Tuple[float, float]) -> np.ndarray:
    """Distance to the segment a-b."""
    ax, ay, bx, by = a[0], a[1], b[0] - a[0], b[1] - a[1]
    t = np.clip(((x - ax) * bx + (y - ay) * by) / max(bx * bx + by * by, 1e-12), 0.0, 1.0)
    return np.hypot(x - ax - t * bx, y - ay - t * by)


def poly(x: np.ndarray, y: np.ndarray, pts: Sequence[Tuple[float, float]]) -> np.ndarray:
    """Distance to a broken line."""
    d = None
    for a, b in zip(pts[:-1], pts[1:]):
        s = seg(x, y, a, b)
        d = s if d is None else np.minimum(d, s)
    return d


@contextlib.contextmanager
def paint_scope():
    """Run each part's `bn_paint(strip)` over the atlas the compiler makes (inside `ob.scope()`, whose own hook runs first)."""
    synth, solid = gnat.synthesize_godot_native_pbr_atlas, gnat._auto_solidify_legacy_open_armor

    def _solid(parts: Any, slot: str, culture: str):
        # a shell of this file has its edges turned in already: the rule that makes a solid of an open armour sheet passes it by
        own = [getattr(p, "bn_open", False) for p in parts]
        done, n = solid([p for p, k in zip(parts, own) if not k], slot, culture)
        rest = iter(done)
        out = [p if k else next(rest) for p, k in zip(parts, own)]
        for a, b in zip(parts, out):
            for at in ("bn_paint", "follow", "even_w", "fold_f", "skin_w", "droop", "nods", "is_roll", "twin", "wall"):
                if hasattr(a, at) and not hasattr(b, at):
                    setattr(b, at, getattr(a, at))
        return out, n

    def _synth(parts: Any, lens: Any, share: Any, base: Any, ao_3d_512: Any = None, culture: str = ""):
        alb, alpha, orm, nrm01, em, emf, meta = synth(parts, lens, share, base, ao_3d_512=ao_3d_512, culture=culture)
        H = alb.shape[0]
        up = lambda a: np.repeat(np.repeat(a, 2, 0), 2, 1).astype(np.float32)
        ao, rgh, met = up(orm[:, :, 0]), up(orm[:, :, 1]), up(orm[:, :, 2])
        nrm = nrm01.astype(np.float32) * 2.0 - 1.0
        nrm /= np.maximum(np.linalg.norm(nrm, axis=-1, keepdims=True), 1e-6)
        alb = alb.astype(np.float32).copy()
        y0 = 0
        for k, p in enumerate(parts):
            sh = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh > H:
                sh = max(1, H - y0)
            fn = getattr(p, "bn_paint", None)
            if fn is not None:
                s = slice(y0, y0 + sh)
                st = Strip(p, alb[s], rgh[s], met[s], ao[s])
                # the library cloth's threads, at a millimetre or two a pixel, come out as ribs: they fade as the strip gets coarser
                keep = min(1.0, max(0.12, 0.0006 / max(st.py, float(st.pu.mean()))))
                st.alb[:] = st.alb.mean((0, 1), keepdims=True) * (1.0 - keep) + st.alb * keep
                st.weave = 1.0 + (st.weave - 1.0) * keep
                fn(st)
                base_n = nrm[s] * np.array([keep * st.threads, keep * st.threads, 1.0], np.float32)
                base_n /= np.linalg.norm(base_n, axis=-1, keepdims=True)
                nrm[s] = gnat._blend_rnm(base_n, st.normal(), 1.0)
            y0 = min(H - 1, y0 + sh)
        np.clip(alb, 0.0, 1.0, out=alb)
        # Black cloth. The garment shader gives any cloth a fixed specular of 0.036 and a rim light that falls off as (1 - roughness) x 16: on
        # wool as rough as wool is that is a grey bloom eight times as bright as the cloth, and black reads as slate. So black wool is written
        # a little smoother (the rim draws in to a line at the edge) and partly metal, which is this shader's one way to say that a
        # thing throws back less of the light: its own colour, not white
        k = smooth(0.045, 0.018, alb.mean(-1)) * (1.0 - smooth(0.2, 0.6, met)) * smooth(0.40, 0.50, rgh)
        w = smooth(0.60, 0.70, rgh)                                     # wool 1, silk (which keeps its gloss) 0
        m = smooth(0.885, 0.915, rgh)                                   # and what is painted matt (0.92: a Shadow's muslin) gives back least of all
        met += (k * np.maximum(0.32 + 0.14 * w + 0.24 * m - met, 0.0)).astype(np.float32)
        rgh += (k * w * (np.minimum(rgh, 0.76 + 0.08 * m) - rgh)).astype(np.float32)
        half = lambda a: 0.25 * (a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2])
        orm = np.dstack([np.clip(half(ao), 0.22, 1.0), np.clip(half(rgh), 0.08, 1.0), np.clip(half(met), 0.0, 1.0)])
        meta["mip_var_lo"], meta["mip_var_hi"] = gnat._compute_normal_mip_variance(nrm)
        return alb, alpha, orm, np.clip(nrm * 0.5 + 0.5, 0.0, 1.0), em, emf, meta

    gnat.synthesize_godot_native_pbr_atlas, gnat._auto_solidify_legacy_open_armor = _synth, _solid
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas, gnat._auto_solidify_legacy_open_armor = synth, solid


@contextlib.contextmanager
def scope():
    with ob.scope(), paint_scope():
        yield


def paint(part: Part, *fns: Callable[[Strip], None]) -> Part:
    """Give a part its painter(s), run in order."""
    def run(s: Strip) -> None:
        for f in fns:
            f(s)
    part.bn_paint = run
    return part


EARS = ("Human.ears",)
FACE = EARS + ("Human.lips", "Human.eyebrow001", "Human.eyebrow002", "Human.eyelashes01", "Human.eyelashes02")      # all of it but the eyes
RIGGED: List[Any] = []                          # the robe compiled last: its joints' names, points of its surface and their weights (_rig)
HANG = 0.72                                     # how much of a cloak's fall goes straight from the chest to the hips (see _rig)
OVER_ROBE = 0.35                                # metres nearer a viewer behind it that a long back sheet is drawn while no cloth step runs (kcape_over in kchar_push_body)


def _right_way_out(j: Dict[str, Any], b: bytes, parts: Sequence[Part], st: np.ndarray, VI: np.ndarray, P0: np.ndarray, PG: np.ndarray) -> List[Tuple[Dict[str, Any], np.ndarray]]:
    """The accessors to write again, so that every closed part faces out, and every lining (`twin`) in. The assembler turns a part by a vote: away from the
    nearest skin. On a thin tube that hangs off the body (a rope's end, a tally) as many of its faces look back at the body as away from it, and the vote is
    a coin's toss: some came out inside out, drawn as their own dark lining. Asked here from the middle of the part's own rings. A lining is laid on its
    cloth's own grid, so that both are cut into the same triangles: one laid the other way round, to face in, was cut along the other diagonals, and
    came through the cloth in small teeth wherever a hem was twisted. It is turned here instead."""
    pr = j["meshes"][0]["primitives"][0]
    ia, na, ta = j["accessors"][pr["indices"]], j["accessors"][pr["attributes"]["NORMAL"]], None
    F = glbio.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(np.int64)
    N = glbio.accessor(j, b, pr["attributes"]["NORMAL"]).astype(np.float32).copy()
    T = None
    if "TANGENT" in pr["attributes"]:
        ta = j["accessors"][pr["attributes"]["TANGENT"]]
        T = glbio.accessor(j, b, pr["attributes"]["TANGENT"]).astype(np.float32).copy()
    X, C, V = np.cross(P0[F[:, 1]] - P0[F[:, 0]], P0[F[:, 2]] - P0[F[:, 0]]), P0[F].mean(1), VI[F]
    hit = False

    def turn(own: np.ndarray) -> None:
        vs = np.unique(F[own])
        F[own] = F[own][:, [0, 2, 1]]
        N[vs] *= -1.0
        if T is not None:
            T[vs, 3] *= -1.0

    for k, p in enumerate(parts):
        if not p.closed or getattr(p, "bn_open", False):
            continue
        r, c = p.P.shape[:2]
        own = np.nonzero((V.min(1) >= st[k]) & (V.max(1) < st[k + 1]))[0]
        if not len(own):
            continue
        mid = PG[st[k]:st[k + 1]].reshape(r, c, 3).mean(1)
        row = ((V[own] - st[k]) // c).mean(1)
        o = np.stack([np.interp(row, np.arange(r), mid[:, q]) for q in range(3)], 1)
        if float((X[own] * (C[own] - o)).sum()) >= 0.0:
            continue
        hit = True
        turn(own)
    NG = np.zeros((st[-1], 3))
    NG[VI] = N
    byname = {p.name: k for k, p in enumerate(parts)}
    for k, p in enumerate(parts):
        host, i, jj = getattr(p, "twin", None) or (None, (), ())
        if host is None or host.name not in byname:
            continue
        h, c = byname[host.name], p.P.shape[1]
        own = np.nonzero((V.min(1) >= st[k]) & (V.max(1) < st[k + 1]))[0]
        vs = np.unique(F[own])
        g = VI[vs] - st[k]
        if float((N[vs] * NG[st[h] + np.asarray(i)[g // c] * host.P.shape[1] + np.asarray(jj)[g % c]]).sum()) > 0.0:
            hit = True
            turn(own)
    if not hit:
        return []
    return [(ia, F.reshape(-1)), (na, N)] + ([(ta, T)] if T is not None else [])


def _rig(path: Path, parts: Sequence[Part], slot: str) -> None:
    """The bones' weights set right in a garment just assembled, before its shapes are written.

    * What the collar and the neck line took of the head's bone goes to the chest: a robe must not nod.
      (bandits_cluster2_native.strip_non_head_bone_weights_and_slim does this for the other outlaws, but it divides weights that
      glbio.accessor has already normalised by 255 once more: every vertex WITHOUT head weight then rounds to its one strongest bone,
      and the coat tears between two rows as soon as the spine bends. So this file does it here.)
    * A part with `follow` (the parts it lies on) takes their weights at the nearest point of their surface: a lapel or a plate then
      moves as the coat under it does, where weights read off the skin let the coat come up through it.
    * `even_w`: that many rounds of smoothing over the part's own grid.
    * `sewn` (the part it is sewn to, a share for each of its first rows): a sleeve's head goes with the robe's body, not with the arm.
    * `twin` (a plate, which of its rows and of its columns): a lining bends exactly as its plate does, or it comes out through the face.
    * `droop` (a veil): what of the head's turning its hem leaves to the chest, 0..1, growing down the part.
    * `nods` (a hood; face_wrap): the heights, a column each, down to which it goes with the head alone. From there to its hem it passes to the neck and the
      chest evenly. Weights read off the skin change from the one to the other in a single row under the jaw, and the hood folds over itself there.
    * A back piece's upper rows take the weights of the robe they lie on (the torso piece compiled before it, in RIGGED); where a roll lies over them
      (`rolled`; the roll is the part with `is_roll`) the roll's own, or a corner of the sheet comes out through it when the back turns."""
    from scipy.spatial import cKDTree
    j, b = glbio.read_glb(path.read_bytes())
    at = j["meshes"][0]["primitives"][0]["attributes"]
    names = [j["nodes"][k].get("name", "").split(":")[-1] for k in j["skins"][0]["joints"]]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int64)
    WW = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float64)
    P0 = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
    VI = np.rint(glbio.accessor(j, b, at["_VIDX"]).reshape(-1)).astype(np.int64)
    WW /= np.maximum(WW.sum(1, keepdims=True), 1e-9)
    D = np.zeros((len(JJ), len(names)))
    np.add.at(D, (np.repeat(np.arange(len(JJ)), JJ.shape[1]), JJ.ravel()), WW.ravel())
    if slot != "head":
        hd, sp = names.index("Head"), names.index("Spine2")
        D[:, sp] += D[:, hd]
        D[:, hd] = 0.0
    sizes = [int(np.prod(p.P.shape[:-1])) for p in parts]
    st = np.concatenate([[0], np.cumsum(sizes)])
    assert int(VI.max()) < st[-1], (path.name, int(VI.max()), int(st[-1]))
    DG, PG = np.zeros((st[-1], len(names))), np.zeros((st[-1], 3))
    DG[VI], PG[VI] = D, P0
    turned = _right_way_out(j, b, parts, st, VI, P0, PG)
    byname = {p.name: k for k, p in enumerate(parts)}
    if slot == "back":
        # a cloak hangs from the shoulders and clears the seat: its places go with the chest and the hips, and only a little with the two
        # joints between, which a walk bends 40 degrees against each other (a sheet two hands behind them folds up there like a bellows)
        z = PG[:, 1]
        up, lo = names.index("Spine2"), names.index("Hips")
        t = smooth(core.CHEST - 0.02, core.CROTCH + 0.07, z)
        H = np.zeros_like(DG)
        H[:, up], H[:, lo] = 1.0 - t, t
        k_hang = (HANG * smooth(core.CHEST + 0.03, core.CHEST - 0.05, z))[:, None]
        DG = DG * (1.0 - k_hang) + H * k_hang
        if RIGGED and RIGGED[0] == names and RIGGED[3] == core.BODY_ID:
            row = np.concatenate([np.repeat(np.arange(p.P.shape[0]), p.P.shape[1]) for p in parts])
            near = np.nonzero(row < 6)[0]
            dist, idx = cKDTree(RIGGED[1]).query(PG[near], k=4)
            w = 1.0 / np.maximum(dist, 1e-4) ** 2
            w /= w.sum(1, keepdims=True)
            share = [1.0, 1.0, 0.95, 0.80, 0.50, 0.20] if getattr(parts[0], "rolled", False) else [1.0, 1.0, 0.75, 0.45, 0.20, 0.0]
            on = np.array(share)[row[near]] * smooth(0.075, 0.035, dist[:, 0])
            DG[near] = DG[near] * (1.0 - on[:, None]) + (RIGGED[2][idx] * w[..., None]).sum(1) * on[:, None]
            if getattr(parts[0], "rolled", False) and RIGGED[4] is not None:
                dist, idx = cKDTree(RIGGED[4][0]).query(PG[near], k=4)
                w = 1.0 / np.maximum(dist, 1e-4) ** 2
                w /= w.sum(1, keepdims=True)
                on = np.array([1.0, 1.0, 1.0, 0.9, 0.55, 0.25])[row[near]] * smooth(0.045, 0.025, dist[:, 0])
                DG[near] = DG[near] * (1.0 - on[:, None]) + (RIGGED[4][1][idx] * w[..., None]).sum(1) * on[:, None]
    for k, p in enumerate(parts):
        side = getattr(p, "skin_w", None)
        if side:
            # a glove bends as the hand in it does: each point takes the weights of the skin it covers, on its own arm
            own = np.zeros((len(core.BASE_JJ), len(names) + 1))           # the last column: joints the garment's rig has not (a second pair of arms)
            to = np.array([names.index(q) if q in names else len(names) for q in (nd.get("name", "").split(":")[-1] for nd in _base_joints())])
            np.add.at(own, (np.repeat(np.arange(len(core.BASE_JJ)), core.BASE_JJ.shape[1]), to[core.BASE_JJ.ravel()]), core.BASE_WW.ravel().astype(np.float64))
            lim = [i for i, nm in enumerate(names) if nm.startswith(side) and ("Hand" in nm or "ForeArm" in nm)]
            ix = np.nonzero(own[:, lim].sum(1) > 0.6)[0]
            dist, nn = cKDTree(np.asarray(core.BP_GL)[ix]).query(PG[st[k]:st[k + 1]], k=3)
            w = 1.0 / np.maximum(dist, 1e-4) ** 2
            w /= w.sum(1, keepdims=True)
            DG[st[k]:st[k + 1]] = (own[ix][nn] * w[..., None]).sum(1)[:, :-1]
    for k, p in enumerate(parts):
        n = int(getattr(p, "even_w", 0) or 0)
        if n:
            G = DG[st[k]:st[k + 1]].reshape(p.P.shape[0], p.P.shape[1], -1)
            DG[st[k]:st[k + 1]] = grid_blur(G, bool(p.closed), n).reshape(-1, len(names))

    def spread(hosts: Sequence[int]) -> Tuple[np.ndarray, np.ndarray]:
        """Points all over some parts' surfaces, and the weights there."""
        Ps, Ds = [], []
        for h in hosts:
            r, c = parts[h].P.shape[:2]
            for F, out in ((PG, Ps), (DG, Ds)):
                G = F[st[h]:st[h + 1]].reshape(r, c, -1)
                if parts[h].closed:
                    G = np.concatenate([G, G[:, :1]], 1)
                q00, q01, q10, q11 = G[:-1, :-1], G[:-1, 1:], G[1:, :-1], G[1:, 1:]
                for s in (0.0, 0.2, 0.4, 0.6, 0.8, 1.0):
                    for t in (0.0, 0.2, 0.4, 0.6, 0.8, 1.0):
                        out.append(((1 - s) * ((1 - t) * q00 + t * q01) + s * ((1 - t) * q10 + t * q11)).reshape(-1, G.shape[2]))
        return np.concatenate(Ps), np.concatenate(Ds)

    for k, p in enumerate(parts):
        host, share = getattr(p, "sewn", None) or (None, ())
        if host is None or host.name not in byname:
            continue
        Ps, Ds = spread([byname[host.name]])
        c = p.P.shape[1]
        for i, f in enumerate(share):
            row = slice(st[k] + i * c, st[k] + (i + 1) * c)
            dist, idx = cKDTree(Ps).query(PG[row], k=4)
            w = 1.0 / np.maximum(dist, 1e-4) ** 2
            w /= w.sum(1, keepdims=True)
            DG[row] = DG[row] * (1.0 - f) + (Ds[idx] * w[..., None]).sum(1) * f
    if slot == "torso":
        base = [k for k, p in enumerate(parts) if p.name.endswith("_trunk") or p.role == "sleeve"]
        RIGGED[:] = [names, *spread(base), core.BODY_ID] if base else []
    for k, p in enumerate(parts):
        dr = float(getattr(p, "droop", 0.0) or 0.0)
        if dr > 0.0:
            t = np.repeat(smooth(0.15, 1.0, np.linspace(0.0, 1.0, p.P.shape[0])), p.P.shape[1])[:, None] * dr
            hd, ch = names.index("Head"), names.index("Spine2")
            G = DG[st[k]:st[k + 1]]                                  # not the skin's: from the chin to the neck they change in one row
            G[:] = 0.0
            G[:, hd], G[:, ch] = 1.0 - t[:, 0], t[:, 0]
        jaw = getattr(p, "nods", None)
        if jaw is not None:
            r, c = p.P.shape[:2]
            z = PG[st[k]:st[k + 1], 1].reshape(r, c)
            low = z.min(0)
            t = smooth(0.0, 1.0, (np.asarray(jaw, float)[None, :] - z) / np.maximum(np.asarray(jaw, float) - low, 0.02)[None, :]).ravel()
            G = DG[st[k]:st[k + 1]]
            G[:] = 0.0
            G[:, names.index("Head")] = (1.0 - t) ** 2
            G[:, names.index("Neck")] = 2.0 * t * (1.0 - t) + 0.30 * t ** 2
            G[:, names.index("Spine2")] = 0.70 * t ** 2
    for k, p in enumerate(parts):
        hosts = [byname[q.name] for q in (getattr(p, "follow", None) or []) if q.name in byname]
        if not hosts:
            continue
        Ps, Ds = spread(hosts)
        dist, idx = cKDTree(Ps).query(PG[st[k]:st[k + 1]], k=4)
        w = 1.0 / np.maximum(dist, 1e-4) ** 2
        w /= w.sum(1, keepdims=True)
        DG[st[k]:st[k + 1]] = (Ds[idx] * w[..., None]).sum(1)
        if getattr(p, "even_w", 0):
            G = DG[st[k]:st[k + 1]].reshape(p.P.shape[0], p.P.shape[1], -1)
            DG[st[k]:st[k + 1]] = grid_blur(G, bool(p.closed), int(p.even_w)).reshape(-1, len(names))
    for k, p in enumerate(parts):
        host, i, jj = getattr(p, "twin", None) or (None, (), ())
        if host is None or host.name not in byname:
            continue
        h = byname[host.name]
        if parts[h].P.shape == host.P.shape:
            DG[st[k]:st[k + 1]] = DG[st[h]:st[h + 1]].reshape(host.P.shape[0], host.P.shape[1], -1)[np.ix_(i, jj)].reshape(-1, len(names))
    if slot == "torso" and RIGGED:
        roll = [k for k, p in enumerate(parts) if getattr(p, "is_roll", False)]
        RIGGED.append(spread(roll) if roll else None)
    D = DG[VI]
    o = np.argsort(-D, axis=1)[:, :4]
    w = np.take_along_axis(D, o, 1)
    w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
    out = bytearray(b)
    for a, arr in turned:
        v = j["bufferViews"][a["bufferView"]]
        dt = np.dtype(glbio.CT[a["componentType"]])
        assert v.get("byteStride") in (None, arr.shape[1] * dt.itemsize if arr.ndim == 2 else dt.itemsize), (path.name, a, v)
        off = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        out[off:off + arr.size * dt.itemsize] = np.ascontiguousarray(arr.astype(dt)).tobytes()
    for key, arr in (("JOINTS_0", o), ("WEIGHTS_0", w)):
        a = j["accessors"][at[key]]
        v = j["bufferViews"][a["bufferView"]]
        dt = np.dtype(glbio.CT[a["componentType"]])
        assert v.get("byteStride") in (None, 4 * dt.itemsize) and (key == "JOINTS_0" or a["componentType"] == 5126), (path.name, a, v)
        off = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        out[off:off + 4 * dt.itemsize * len(arr)] = np.ascontiguousarray(arr.astype(dt)).tobytes()
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    path.write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(out)) + struct.pack("<II", len(js), 0x4E4F534A) + js
                     + struct.pack("<II", len(out), 0x004E4942) + bytes(out))


def _hang_shapes(path: Path, parts: Sequence[Part], slot: str) -> np.ndarray:
    """What each of the body's shape targets does to a cloak's or a skirt's points (targets, points, 3).

    The library gives every point the change of the NEAREST skin. That is right for cloth that lies on the body. Where it hangs clear, the
    nearest skin jumps from the seat to the calf, or from one leg to the other, between two neighbours of the cloth's grid: the height targets
    then put 11 to 13 cm into one row of 4, and a short person's cloak had a crease straight across, a tall one's a band of stretched cloth.
    So below its first rows the piece's cloth (its largest part, as cloth_of finds it) takes the mean of the skin at about its own height and
    side, which changes evenly down a leg. Its first rows, and the piece's other parts, stay with the skin they lie on."""
    j, b = glbio.read_glb(path.read_bytes())
    at = j["meshes"][0]["primitives"][0]["attributes"]
    P0 = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
    VI = np.rint(glbio.accessor(j, b, at["_VIDX"]).reshape(-1)).astype(np.int32)
    D = core.compute_mhclo_morph_deltas(P_arr=P0, VI_arr=VI, slot=slot)
    sizes = [int(np.prod(p.P.shape[:-1])) for p in parts]
    k = int(np.argmax(sizes))
    s0, (r, c) = int(sum(sizes[:k])), parts[k].P.shape[:2]
    P = np.zeros((D.shape[1], 3))
    P[VI] = P0
    Q = P[s0:s0 + r * c]
    pool = core.MHCLO_POOL_TRUNK                          # the skin without the arms, as triangles
    skin = np.moveaxis(core.BASE_MORPH_D[:, core.BASE_VIDX[pool["T"]]].mean(2), 0, 1).reshape(len(pool["T"]), -1).astype(np.float32)
    G = np.zeros((r * c, skin.shape[1]), np.float32)
    for i in range(0, r * c, 256):
        off = Q[i:i + 256, None] - pool["ctr"][None]
        e = 0.5 * (off[..., 1] / 0.04) ** 2 + 0.5 * (off[..., 0] ** 2 + off[..., 2] ** 2) / 0.08 ** 2
        w = np.exp(-np.minimum(e - e.min(1, keepdims=True), 60.0)) * pool["area"][None]
        G[i:i + 256] = (w / w.sum(1, keepdims=True)).astype(np.float32) @ skin
    G = grid_blur(G.reshape(r, c, -1), bool(parts[k].closed), 6)
    row = np.arange(r, dtype=float)
    if Q[:c, 1].mean() < Q[-c:, 1].mean():
        row = row[::-1]
    a, z = (1.5, 6.0) if slot == "legs" else (5.0, 10.0) if getattr(parts[k], "rolled", False) else (2.0, 8.0)
    t = smooth(a, z, row)[None, :, None, None].astype(np.float32)
    own = D[:, s0:s0 + r * c].reshape(-1, r, c, 3)
    D[:, s0:s0 + r * c] = (own * (1.0 - t) + np.moveaxis(G.reshape(r, c, -1, 3), 2, 0) * t).reshape(-1, r * c, 3)
    return D


def conceal(ent: Dict[str, Any], where: Callable[[np.ndarray], np.ndarray]) -> None:
    """More of the skin not drawn under a garment than the compiler's own rays find (they look out of a neck's opening and call the
    shoulder beside it bare): every triangle of the body whose middle `where` (n x 3, z up) says is always under this cloth."""
    c = core.CO[core.BT].mean(1)
    n = len(core.BT)
    bits = np.zeros((n + 7) // 8 * 8, np.uint8)
    if ent.get("hide"):
        old = np.unpackbits(np.frombuffer(base64.b64decode(ent["hide"]), np.uint8), bitorder="little")
        assert len(old) == len(bits), (ent["id"], len(old), n)
        bits |= old
    bits[:n] |= np.asarray(where(c), bool).astype(np.uint8)
    ent["hide"] = base64.b64encode(np.packbits(bits, bitorder="little").tobytes()).decode()
    ent["hides"] = int(bits.sum())
    ent.setdefault("hide_by", "rays")


def piece(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False, covers_face: bool = False, legged: bool = False,
          under: Optional[Callable[[np.ndarray], np.ndarray]] = None, gone: Sequence[str] = (), **meta: Any) -> Dict[str, Any]:
    """Compile one garment of the band (a kit entry, the .glb and its shapes written). `under`: see conceal. `gone`: the face's own small meshes this
    piece covers whole (EARS, FACE), which no hide mask reaches: an ear came out between a turban and a scarf. `meta` goes into the entry
    (the shader's keys)."""
    assert gid.startswith("bdt_"), gid
    write, synth = gnat._write_direct_gshapes, gnat.synthesize_godot_native_pbr_atlas
    made: List[Part] = []
    weave: List[float] = [10.0, 10.0]

    def _synth(ps: Any, lens: Any, share: Any, *a: Any, **k: Any):
        made[:] = list(ps)
        # the shader's close-up weave (32 threads a tile) repeats over the whole atlas: set so its threads are square on the piece's largest
        # part and a millimetre wide. (At two they stood out as ribs on a turban seen from as near as one talks to somebody.)
        dims = [q.lengths() for q in ps]
        b = int(np.argmax([x * y for x, y in dims]))
        weave[:] = [round(max(4.0, dims[b][1] / 0.034), 2), round(max(4.0, dims[b][0] / (0.034 * max(float(share[b]), 0.02))), 2)]
        return synth(ps, lens, share, *a, **k)

    def _write(glb: Path, *a: Any, **k: Any) -> int:
        _rig(glb, made, slot)
        if slot in ("back", "legs"):
            k["precomputed_D"] = _hang_shapes(glb, made, slot)
        return write(glb, *a, **k)

    gnat._write_direct_gshapes, gnat.synthesize_godot_native_pbr_atlas = _write, _synth
    try:
        ent = gnat.compile_godot_garment(gid=gid, label=label, slot=slot, parts=parts, culture="bandits", covers_hair=covers_hair,
                                         covers_face=covers_face, legged=legged, open_torso=False)
    finally:
        gnat._write_direct_gshapes, gnat.synthesize_godot_native_pbr_atlas = write, synth
    if under is not None:
        conceal(ent, under)
    if gone:
        ent["hide_parts"] = sorted(set(ent.get("hide_parts") or []) | set(gone))
    ent["role"] = "outlaw"
    ent["true_inside"] = True                           # an inside is a lining: black cloth is partly metal here (see _synth), and that glowed on a back face
    ent["matt"] = 1.0                                   # wool and felt: no pale line along a fold, no white streak where the cloth step bends it
    ent["detail_scale"] = list(weave)
    if slot in ("head", "torso"):
        ent["detail_layer"] = -1.0                      # twenty strips, each its own size: the weave would lie true on one and in ribs on the rest
    ent.update(meta)
    return ent


# ===============================================================================================================
# 2. SURFACES: sections of the body, meshes of parts
# ===============================================================================================================
def smooth(e0: float, e1: float, v: Any) -> Any:
    t = np.clip((np.asarray(v, float) - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def interp(z: float, table: Sequence[Tuple[float, float]]) -> float:
    """A value read from (height, value) pairs."""
    tb = sorted(table)
    return float(np.interp(z, [t[0] for t in tb], [t[1] for t in tb]))


_TRUNK_V: Dict[str, np.ndarray] = {}


def section(z: float, angles: np.ndarray) -> np.ndarray:
    """The radius from the spine's line to the convex hull of trunk and both legs at height z, at each angle (0 the back,
    pi/2 the figure's left, pi the front): cloth lies on the hull, it does not follow the gap between the thighs."""
    V = _TRUNK_V.get(core.BODY_ID)
    if V is None:
        V = _TRUNK_V[core.BODY_ID] = core.CO[core.TRUNK_IDX]
    band = V[np.abs(V[:, 2] - z) < 0.014]
    if len(band) < 8:
        band = V[np.argsort(np.abs(V[:, 2] - z))[:40]]
    c = spine_at(z)[:2]
    H = core.hull2(band[:, :2])
    E = np.roll(H, -1, 0) - H
    out = np.zeros(len(angles))
    for k, a in enumerate(angles):
        d = np.array([math.sin(a), math.cos(a)])
        den = d[0] * E[:, 1] - d[1] * E[:, 0]
        w = H - c
        ok = np.abs(den) > 1e-12
        t = np.where(ok, (w[:, 0] * E[:, 1] - w[:, 1] * E[:, 0]) / np.where(ok, den, 1.0), -1.0)
        s = np.where(ok, (w[:, 0] * d[1] - w[:, 1] * d[0]) / np.where(ok, den, 1.0), -1.0)
        good = (t > 0) & (s >= -1e-9) & (s <= 1 + 1e-9)
        out[k] = t[good].max() if good.any() else 0.10
    return out


def mesh_of(parts: Sequence[Part]) -> Tuple[np.ndarray, np.ndarray]:
    """Vertices and triangles of grid parts."""
    Vs, Ts, off = [], [], 0
    for p in parts:
        G = np.asarray(p.P, float)
        r, c = G.shape[:2]
        idx = np.arange(r * c).reshape(r, c) + off
        if p.closed:
            idx = np.concatenate([idx, idx[:, :1]], 1)
        a, b, d, e = idx[:-1, :-1], idx[:-1, 1:], idx[1:, :-1], idx[1:, 1:]
        Ts.append(np.concatenate([np.stack([a, b, d], -1).reshape(-1, 3), np.stack([b, e, d], -1).reshape(-1, 3)]))
        Vs.append(G.reshape(-1, 3))
        off += r * c
    return np.concatenate(Vs), np.concatenate(Ts)


def surf(parts: Sequence[Part]) -> core.FastBVH:
    return core.FastBVH(*mesh_of(parts))


def outer(bvh: core.FastBVH, z: float, a: float, fallback: float, reach: float = 0.6) -> float:
    """The outermost radius of a surface at height z and angle a, from the spine's line, cast from outside in."""
    c = spine_at(z)
    d = np.array([math.sin(a), math.cos(a), 0.0])
    t = bvh.ray_cast(c + d * reach, -d, maxd=reach)
    return reach - t if t is not None else fallback


def ring_smooth(r: np.ndarray, n: int = 2) -> np.ndarray:
    for _ in range(n):
        r = 0.5 * r + 0.25 * (np.roll(r, 1, -1) + np.roll(r, -1, -1))
    return r


# ===============================================================================================================
# 3. CLOTH: the robe's top, its lapels and sash, the skirt tube, the sheet down the back
# ===============================================================================================================
def grid_blur(F: np.ndarray, closed: bool, n: int = 1) -> np.ndarray:
    """A field on a part's grid (rows, columns, values) smoothed along both, the first and last rows kept."""
    for _ in range(n):
        if closed:
            F = 0.5 * F + 0.25 * (np.roll(F, 1, 1) + np.roll(F, -1, 1))
        else:
            G = F.copy()
            G[:, 1:-1] = 0.5 * F[:, 1:-1] + 0.25 * (F[:, :-2] + F[:, 2:])
            F = G
        G = F.copy()
        G[1:-1] = 0.5 * F[1:-1] + 0.25 * (F[:-2] + F[2:])
        F = G
    return F


def over_shoulder(tr: Part, clear: float = 0.0085, passes: int = 8) -> None:
    """The trunk's rows are cast from the spine, all but level with the skin on top of a shoulder, and dip under it there: lifted straight
    up in one swell. In front of the arm's root and behind it the fold of the breast into the arm stands out past a close-cut trunk: it is
    brought straight out over that."""
    P0 = np.asarray(tr.P, float)
    need = np.zeros(P0.shape[:2])
    top = core.TOP + 0.3
    for i in range(P0.shape[0]):
        for j in range(P0.shape[1]):
            q = P0[i, j]
            if abs(q[0]) < 0.085 * tall() or q[2] < core.SHOULDER - 0.01:
                continue
            up = [b.ray_cast(np.array([q[0], q[1], top]), np.array([0.0, 0.0, -1.0]), maxd=0.6) for b in (core.BVH_T, core.BVH_A)]
            up = [top - t for t in up if t is not None]
            if up and 0.0 < max(up) + clear - q[2] < 0.05:
                need[i, j] = max(up) + clear - q[2]
    def swell(q: np.ndarray, n: int) -> np.ndarray:
        D = q
        for _ in range(n):
            D = np.maximum(grid_blur(D[..., None], True, 1)[..., 0], q)
        return D

    P1 = P0 + swell(need, passes)[..., None] * np.array([0.0, 0.0, 1.0])
    a, k = J("LeftArm"), tall()
    need = np.zeros(P0.shape[:2])
    way = np.where(P1[..., 1] < float(a[1]), -1.0, 1.0)
    for i, j in np.argwhere((np.abs(np.abs(P1[..., 0]) - float(a[0]) + 0.0325 * k) < 0.0525 * k) & (np.abs(P1[..., 2] - float(a[2]) + 0.065 * k) < 0.085 * k)):
        q, w = P1[i, j], float(way[i, j])
        out = [b.ray_cast(np.array([q[0], w * 0.45, q[2]]), np.array([0.0, -w, 0.0]), maxd=0.45) for b in (core.BVH_T, core.BVH_A)]
        out = [0.45 - t for t in out if t is not None]
        if out and 0.0 < max(out) + 0.0060 - w * q[1] < 0.024:         # (more than that is the arm itself, past the armhole)
            need[i, j] = max(out) + 0.0060 - w * q[1]
    tr.P = P1 + (swell(need, 6) * way)[..., None] * np.array([0.0, 1.0, 0.0])


def _spread(p: Part, m: int = 6) -> Tuple[np.ndarray, np.ndarray]:
    """Points all over a closed part's surface, and which way is out there."""
    P1 = np.concatenate([p.P, p.P[:, :1]], 1)
    q00, q01, q10, q11 = P1[:-1, :-1], P1[:-1, 1:], P1[1:, :-1], P1[1:, 1:]
    n = np.cross(q11 - q00, q10 - q01)
    n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
    c = P1.mean(1)[:, None, :]
    n *= np.where(((0.25 * (q00 + q01 + q10 + q11) - 0.5 * (c[:-1] + c[1:])) * n).sum(2, keepdims=True) < 0.0, -1.0, 1.0)
    t = np.linspace(0.0, 1.0, m, endpoint=False)
    pts = [((1 - a) * ((1 - b) * q00 + b * q01) + a * ((1 - b) * q10 + b * q11)).reshape(-1, 3) for a in t for b in t]
    return np.concatenate(pts), np.concatenate([n.reshape(-1, 3)] * len(pts))


def set_in(tr: Part, sl: Part, clear: float = 0.0032, root: float = 0.100, under: float = 0.010, ease: float = 0.013) -> None:
    """A sleeve sewn into the body of a robe as a tailor sets it in: its head is a loop that LIES on the trunk all round the armhole, on a
    slanted plane from the point of the shoulder to the armpit, and the trunk's cloth past the loop goes down inside the sleeve. (A sleeve
    that only runs through the trunk meets it in a crossing, and two coarse meshes crossing at a shallow slope make a saw's edge.)
    `root`: how far down the arm, in metres on the man, the sleeve is as it was cut. `_rig` gives the loop the trunk's own weights."""
    from scipy.spatial import cKDTree
    side = L if sl.side == "L" else R
    a, e = J(side + "Arm"), J(side + "ForeArm")
    s, k = (1.0 if a[0] > 0 else -1.0), tall()
    ax = (e - a) / np.linalg.norm(e - a)
    bt = surf([tr])
    y = float(a[1])
    # the armhole's plane: from the top of the shoulder to a hand's breadth under the joint
    xt = s * (abs(float(a[0])) - 0.026 * k)
    top = np.array([xt, y, core.TOP + 0.3 - bt.ray_cast(np.array([xt, y, core.TOP + 0.3]), np.array([0.0, 0.0, -1.0]), maxd=0.6)])
    zb = float(a[2]) - 0.112 * k
    low = np.array([s * (0.6 - bt.ray_cast(np.array([s * 0.6, y + 0.004, zb]), np.array([-s, 0.0, 0.0]), maxd=0.6)), y + 0.004, zb])
    e1 = (top - low) / np.linalg.norm(top - low)
    e2 = np.array([0.0, -1.0, 0.0])
    m = np.cross(e2, e1)
    m *= (1.0 if m[0] * s > 0 else -1.0) / np.linalg.norm(m)
    C = 0.5 * (top + low)
    h1 = 0.5 * float(np.linalg.norm(top - low))
    h2 = [bt.ray_cast(C, d, maxd=0.3) or 0.07 for d in (e2, -e2)]
    # each of the sleeve's columns where it stands round the arm, `root` down it; half way to equal steps, so that no two crowd
    P0 = np.asarray(sl.P, float)
    along = (P0 - a) @ ax
    rows, cols = P0.shape[:2]
    K, last = np.zeros((cols, 3)), 0
    for j in range(cols):
        i = int(np.nonzero(along[:, j] > root * k)[0][0])
        K[j] = P0[i - 1, j] + (P0[i, j] - P0[i - 1, j]) * (root * k - along[i - 1, j]) / (along[i, j] - along[i - 1, j])
        last = max(last, i)
    while along[last].min() < root * k + 0.022:
        last += 1
    cK = K.mean(0)
    un = np.unwrap([math.atan2(float((q - cK) @ e2), float((q - cK) @ e1)) for q in K])
    st = np.linspace(0.0, math.copysign(TAU, un[-1] - un[0]), cols, endpoint=False)
    th = 0.5 * un + 0.5 * (st + float(np.mean(un - st)))
    loop = np.array([C + e1 * h1 * math.cos(q) + e2 * (h2[0] if math.sin(q) > 0 else h2[1]) * math.sin(q) for q in th])
    pts, nrm = _spread(tr)
    near = np.abs(pts[:, 0] - a[0]) < 0.14
    pts, nrm = pts[near], nrm[near]
    tree = cKDTree(pts)
    for _ in range(3):
        loop = pts[tree.query(loop)[1]]
        loop = 0.5 * loop + 0.25 * (np.roll(loop, 1, 0) + np.roll(loop, -1, 0))
    ix = tree.query(loop, k=12)[1]
    n = nrm[ix].mean(1)
    n = 0.5 * n + 0.25 * (np.roll(n, 1, 0) + np.roll(n, -1, 0))
    n /= np.linalg.norm(n, axis=1, keepdims=True)
    on = loop + n * ((pts[ix[:, 0]] - loop) * n).sum(1)[:, None]
    L0 = on + n * clear
    # from there out over the shoulder to the sleeve as it was cut: straight, but nowhere nearer to the arm than that sleeve, nor to the skin
    mid = []
    for f in (0.24, 0.48, 0.74):
        Q = L0 + (K - L0) * f
        for j in range(cols):
            z = float((Q[j] - a) @ ax)
            i = int(np.clip(np.searchsorted(along[:, j], z), 1, rows - 1))
            g = P0[i - 1, j] + (P0[i, j] - P0[i - 1, j]) * np.clip((z - along[i - 1, j]) / max(along[i, j] - along[i - 1, j], 1e-6), 0.0, 1.0)
            c = a + ax * z
            r, rg = float(np.linalg.norm(Q[j] - c)), float(np.linalg.norm(g - c))
            if rg > r and z > 0.0:
                Q[j] = c + (Q[j] - c) * (rg / r)
        mid.append(Q)
    G = np.concatenate([[L0], mid, [K], P0[last:]])

    def off_skin() -> None:
        for i, f in ((1, 0.24), (2, 0.48), (3, 0.74), (4, 1.0)):
            c = C + (cK - C) * (0.10 + 0.90 * f)
            for j in range(cols):
                w = G[i, j] - c
                r = float(np.linalg.norm(w))
                hit = core.BVH.ray_cast(c, w / r, maxd=0.24)
                if hit is not None and hit < r + 0.045 and hit + ease > r:
                    G[i, j] = c + w / r * (hit + ease)

    off_skin()
    for _ in range(3):
        H = 0.5 * G + 0.25 * (np.roll(G, 1, 1) + np.roll(G, -1, 1))
        H[1:-1] = 0.5 * H[1:-1] + 0.25 * (H[:-2] + H[2:])
        G[1:5] = H[1:5]
        off_skin()
    sl.P = np.concatenate([(on - n * 0.006)[None], G])               # its very edge turned under, into the trunk
    sl.group = [sl.group[0]] * len(sl.P)
    sl.sewn = (tr, (1.0, 1.0, 0.75, 0.50, 0.25))
    # the trunk's cloth past the armhole goes down inside the sleeve
    bs = surf([sl])
    o = np.argsort(th % TAU)
    tq, hq = (th % TAU)[o], ((L0 - C) @ m)[o]
    line = [C - m * 0.02, C + (cK - C) * 0.5, cK, a + ax * 0.24 * k]
    seg = [(line[i], line[i + 1] - line[i]) for i in range(3)]
    for q in tr.P.reshape(-1, 3):
        if (q[0] - a[0]) * s < -0.10:
            continue
        v = q - C
        past = float(v @ m) - float(np.interp(math.atan2(float(v @ e2), float(v @ e1)) % TAU, tq, hq, period=TAU))
        if past < 0.0:
            continue
        c = min((p + d * float(np.clip((q - p) @ d / (d @ d), 0.0, 1.0)) for p, d in seg), key=lambda w: float(np.linalg.norm(q - w)))
        r = float(np.linalg.norm(q - c))
        w = (q - c) / max(r, 1e-6)
        hit = bs.ray_cast(c, w, maxd=0.3)
        # and well down: at a hand's breadth past it, half way to the bone, or it comes up through the sleeve when the arm is let down
        want = 9.0 if hit is None else hit - (0.004 + (under - 0.004) * float(smooth(0.0, 0.020, past)) + 0.034 * float(smooth(0.016, 0.060, past)))
        if r > want:
            q[:] = c + w * max(want, 0.004)


def robe_top(gid: str, p: Any, ease: float = 0.024, blouse: float = 0.012, sleeve: Any = "tight", p_sleeve: Any = None,
             sides: Sequence[str] = (L, R), f_end: float = 0.90, cuff_ease: float = 0.044, z_bot: Optional[float] = None,
             ease_end: float = 0.0078, neck: float = 0.0) -> Tuple[Part, List[Part]]:
    """The robe to the waist: a closed trunk bloused over the sash, and sleeves (`tight` ones end inside a bracer or a glove,
    `wide` ones hang open at the wrist, `elbow` ones stop there; {"L": .., "R": ..} for a robe with one of each)."""
    tr = torso_tube(f"{gid}_trunk", core.TOP - 0.008, core.WAIST - 0.052 if z_bot is None else z_bot, ease, p, n=48)
    # the armhole's rows are cast past the arm and come out uneven, now and then with a dent: a point well inside the median of its
    # neighbours is brought out to it, the rows are evened, then the blouse over the sash
    c2 = np.array([spine_at(float(z))[:2] for z in tr.P[:, :, 2].mean(1)])[:, None, :]
    d2 = tr.P[:, :, :2] - c2
    r2 = np.linalg.norm(d2, axis=2)
    nb = np.stack([np.roll(np.pad(r2, ((1, 1), (0, 0)), mode="edge"), k, 1)[1 + i:1 + i + r2.shape[0] if i < 1 else None] for i in (-1, 0, 1)
                   for k in (-2, -1, 0, 1, 2)])
    med = np.median(nb, axis=0)
    r3 = np.where(r2 < med - 0.004, med, r2)
    tr.P[:, :, :2] = c2 + d2 * (r3 / np.maximum(r2, 1e-6))[..., None]
    # over the shoulders and round the neck the tube stands 3 to 5 cm off: a barrel. Drawn in to a robe's ease
    bt = core.BVH_T
    for i in range(tr.P.shape[0]):
        z = float(tr.P[i, :, 2].mean())
        w = float(smooth(core.SHOULDER - 0.030, core.SHOULDER + 0.030, z))
        if w <= 0.0:
            continue
        e = 0.022 - 0.011 * float(smooth(core.SHOULDER + 0.02, core.TOP - 0.02, z)) + neck
        o = np.array([c2[i, 0, 0], c2[i, 0, 1], z])
        for j in range(tr.P.shape[1]):
            d = np.array([*(tr.P[i, j, :2] - o[:2]), 0.0])
            r = float(np.linalg.norm(d))
            d /= max(r, 1e-6)
            t = bt.ray_cast(o + d * 0.4, -d, maxd=0.4)
            if t is not None and 0.4 - t + e < r:
                tr.P[i, j, :2] = o[:2] + d[:2] * (r + (0.4 - t + e - r) * w)
    P0 = tr.P.copy()
    zr = P0[:, :, 2].mean(1)
    k = np.clip((np.abs(P0[:, :, 0]) - 0.085) / 0.05, 0.0, 1.0) * (zr > core.CHEST - 0.12)[:, None]
    tr.P = P0 + (grid_blur(P0, True, 5) - P0) * k[..., None]
    for i in range(tr.P.shape[0]):
        z = float(tr.P[i, :, 2].mean())
        w = math.sin(math.pi * min(1.0, max(0.0, (z - (core.WAIST + 0.010)) / 0.20))) ** 1.2 if z > core.WAIST + 0.010 else 0.0
        c = spine_at(z)
        d = tr.P[i, :, :2] - c[:2]
        rr = np.linalg.norm(d, axis=1, keepdims=True)
        tr.P[i, :, :2] = c[:2] + d * (1.0 + blouse * w / np.maximum(rr, 1e-6))
    slv: List[Part] = []
    for s in sides:
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        kind = sleeve[s[0]] if isinstance(sleeve, dict) else sleeve
        ps = (p_sleeve[s[0]] if p_sleeve is not None and s[0] in p_sleeve else p_sleeve) or p     # one paint, or {"L": .., "R": ..}
        if kind == "tight":
            slv += [q for q in lib.tapered_sleeves(gid, ps, end="wrist", ease_end=ease_end) if q.side == s[0]]
        elif kind == "elbow":
            slv += [q for q in lib.tapered_sleeves(gid, ps, end="elbow", ease_end=0.012) if q.side == s[0]]
        else:
            slv.append(limb_tube(f"{gid}_sleeve_{s[0]}", None, None, 0.016, ps, n=26, rows=12, ease_end=cuff_ease, start_back=0.052,
                                 path=[a, e, e + (h - e) * f_end], bvh=core.BVH_A, rmax=0.150, role="sleeve", side=s[0], wide=True))
    if slv:
        over_shoulder(tr)
        tr.P = np.ascontiguousarray(tr.P)
        for q in slv:
            set_in(tr, q)
    # the neck's edge turned in to the skin: looking down between the collar and the neck there is cloth, not a gap
    top = tr.P[0].copy()
    z = float(top[:, 2].mean()) + 0.004
    o = np.array([*spine_at(min(z, core.TOP))[:2], z])
    for j in range(len(top)):
        d = np.array([*(top[j, :2] - o[:2]), 0.0])
        r = float(np.linalg.norm(d))
        d /= max(r, 1e-6)
        t = bt.ray_cast(o + d * 0.3, -d, maxd=0.3)
        q = (0.3 - t + 0.0015) if t is not None else 0.6 * r
        top[j] = o + d * min(q, r - 0.001)
    tr.P = np.concatenate([top[None], tr.P])
    tr.group = [tr.group[0]] + list(tr.group)
    # fitted here: the assembly's own rule for a shoulder over a sleeve moves each vertex alone and leaves it ragged
    for q in [tr] + slv:
        q.no_conform = True
    tr.cloth = None
    tr.even_w = 2
    return tr, slv


def cut_short(sl: Part, f: float) -> None:
    """A tight sleeve that ends `f` of the way down the forearm: what is bound over it covers its end."""
    side = L if sl.side == "L" else R
    e, h = J(side + "ForeArm"), J(side + "Hand")
    P0 = np.asarray(sl.P, float)
    t = (P0.mean(1) - e) @ (h - e) / float((h - e) @ (h - e))
    i = int(np.nonzero(t > f)[0][0])
    sl.P = np.concatenate([P0[:i], (P0[i - 1] + (P0[i] - P0[i - 1]) * (f - t[i - 1]) / (t[i] - t[i - 1]))[None]])
    sl.group = [sl.group[0]] * len(sl.P)


def neck_skin() -> Tuple[np.ndarray, np.ndarray]:
    """The skin of the neck, from under a collar up to the jaw's level: what a band lies on where the garment ends."""
    c = core.CO[core.BT][:, :, 2].mean(1)
    return core.CO, core.BT[(c > core.TOP - 0.09) & (c < core.TOP + 0.05)]


def strip_on(name: str, path: Sequence[Tuple[float, float]], width: Any, p: Any, hosts: Sequence[Part], n: int = 40, lift: Any = 0.005,
             rows: int = 5, neck: float = 0.0, joint: Optional[str] = None, pleats: float = 0.0, pleat: float = 0.006, shift: float = 0.0, heavy: int = 0,
             within: Optional[float] = None) -> Part:
    """A band of cloth laid on the garment along a path of (angle, height) points: its rows run across the band (so a pattern
    along it has the strip's full width of texture), its long edges tucked 2 mm into the cloth under it. `width` and `lift` may be lists
    spread evenly along the path. From its middle line the band is walked over the cloth to both sides, so a wide one bends over the
    shoulder instead of standing off it like a board. `neck`: how far it stands off the skin of the neck, above the robe. `pleats`: that many
    long folds of depth `pleat` run along it, each lapped over the next. `shift`: the band lies that far beside the path, on the neck's
    side of it (a collar inside another). `heavy`: a thick roll does not sink behind an edge that lies under it but bridges it, over
    about that many of its columns. `within`: over the shoulder the path keeps this near to the middle of the body (metres). A woman's
    shoulder is nearly level there, and a height does not say where on it a collar lies: it lay on the arm's own joint."""
    V, T0 = mesh_of(hosts)
    Vn, Tn = neck_skin()
    bvh = core.FastBVH(np.concatenate([V, Vn]), np.concatenate([T0, Tn + len(V)]))
    pa = np.array([q[0] for q in path], float)
    pz = np.array([q[1] for q in path], float)
    t = np.concatenate([[0.0], np.cumsum(np.hypot(np.diff(pa) * 0.13, np.diff(pz)))])
    tt = np.linspace(0.0, t[-1], n)

    def spl(vals: np.ndarray) -> np.ndarray:
        out = np.interp(tt, t, vals)
        for _ in range(6):                       # the corners of the path rounded, its ends kept
            out[1:-1] = 0.25 * out[:-2] + 0.5 * out[1:-1] + 0.25 * out[2:]
        return out

    def along(vals: Any) -> np.ndarray:
        v = np.atleast_1d(np.asarray(vals, float))
        return np.interp(tt / t[-1], np.linspace(0, 1, len(v)), v) if len(v) > 1 else np.full(n, v[0])

    aa, zz = spl(pa), spl(pz)
    ztop = min(float(q.P[0, :, 2].mean()) for q in hosts[:1])

    def on(a: float, z: float) -> np.ndarray:
        c = spine_at(min(z, core.TOP + 0.03))
        d = np.array([math.sin(a), math.cos(a), 0.0])
        r = 0.0
        for dz in (-0.004, 0.0, 0.002):
            o = np.array([c[0], c[1], z + dz])
            h = bvh.ray_cast(o + d * 0.6, -d, maxd=0.6)
            r = max(r, 0.6 - h if h is not None else 0.0)
        if within is not None and z > core.SHOULDER - 0.02 and r * abs(d[0]) > within:
            q = np.array([c[0], c[1], core.TOP + 0.12]) + d * (within / abs(d[0]))
            h = bvh.ray_cast(q, np.array([0.0, 0.0, -1.0]), maxd=0.3)
            if h is not None:
                level.append(len(level_of))
                return q - np.array([0.0, 0.0, h])
        return np.array([c[0], c[1], z]) + d * (r or 0.068)

    level, level_of = [], []                                     # the points the shoulder's top was asked for, not its side
    for a, z in zip(aa, zz):
        level_of.append(on(a, z))
    S = np.array(level_of)
    upward = np.zeros(n)
    upward[level] = 1.0
    for _ in range(2):
        S[1:-1] = 0.25 * S[:-2] + 0.5 * S[1:-1] + 0.25 * S[2:]
    for _ in range(4 if level else 0):
        S[1:-1] = 0.25 * S[:-2] + 0.5 * S[1:-1] + 0.25 * S[2:]
        upward[1:-1] = 0.25 * upward[:-2] + 0.5 * upward[1:-1] + 0.25 * upward[2:]
    W, LF = along(width), along(lift)
    to_neck = -shift if pa[0] > pa[-1] else shift                 # which side of a collar's path the neck is on goes by the way it runs
    Q, NN = np.zeros((rows, n, 3)), np.zeros((rows, n, 3))
    # a band is cut like felt: its face runs to the edge and the edge stands square to the cloth, so where the two meet is a line, not
    # the ragged crossing of two shallow slopes
    crisp = rows >= 5
    tv = np.linspace(-1.0, 1.0, rows)
    if crisp:
        tv[1:-1] = np.linspace(-0.93, 0.93, rows - 2)
    ds = 0.006
    for j in range(n):
        T = S[min(j + 1, n - 1)] - S[max(j - 1, 0)]
        T /= np.linalg.norm(T)
        c = spine_at(min(S[j][2], core.TOP))
        N = np.array([S[j][0] - c[0], S[j][1] - c[1], 0.036 * max(0.0, S[j][2] - core.SHOULDER + 0.06) / 0.10])
        if upward[j] > 0.0:
            N = N / np.linalg.norm(N) * (1.0 - 0.6 * upward[j]) + np.array([0.0, 0.0, 1.1 * upward[j]])
        N -= T * float(N @ T)
        N /= np.linalg.norm(N)
        X = np.cross(T, N)
        off = 0.5 * W[j] * tv + to_neck
        # the outline of what lies there, cut square to the band, walked a step at a time from its middle line to each side
        h = bvh.ray_cast(S[j] + N * 0.05, -N, maxd=0.09)
        mid = S[j] + N * (0.05 - h) if h is not None else S[j]
        line = {0.0: (mid, N)}
        for sg in (-1.0, 1.0):
            far = float((off * sg).max())
            p0, nn, dr, m = mid, N, X * sg, 0
            while m * ds < far + ds:
                m += 1
                q = p0 + dr * ds
                h = bvh.ray_cast(q + nn * 0.045, -nn, maxd=0.075)
                drop = (h - 0.045) if h is not None else 0.35 * ds
                q = q - nn * min(max(drop, -1.6 * ds), 0.9 * ds)     # cloth goes over an edge, it does not fall into a gap
                dr = 0.45 * dr + 0.55 * (q - p0) / max(float(np.linalg.norm(q - p0)), 1e-6)
                dr = dr - T * float(dr @ T)
                dr /= np.linalg.norm(dr)
                nn = np.cross(dr, T)
                nn *= 1.0 if sg * float(np.cross(X, T) @ N) > 0.0 else -1.0
                p0 = q
                line[sg * m * ds] = (q, nn)
        ks = np.array(sorted(line))
        PP, NP = np.array([line[k][0] for k in ks]), np.array([line[k][1] for k in ks])
        for ax in range(3):
            Q[:, j, ax], NN[:, j, ax] = np.interp(off, ks, PP[:, ax]), np.interp(off, ks, NP[:, ax])
    raw = Q.copy()
    for _ in range(2):
        Q, NN = grid_blur(Q, False, 1), grid_blur(NN, False, 1)
    NN /= np.maximum(np.linalg.norm(NN, axis=2, keepdims=True), 1e-9)
    Q = Q + NN * np.maximum(((raw - Q) * NN).sum(2), 0.0)[..., None]
    for _ in range(3 * heavy):
        B = Q.copy()
        B[:, 1:-1] = 0.5 * Q[:, 1:-1] + 0.25 * (Q[:, :-2] + Q[:, 2:])
        Q = Q + NN * np.clip(((B - Q) * NN).sum(2), 0.0, 0.003)[..., None]
    e = np.abs(tv[:, None]) ** (40 if crisp else 6)
    fd = np.zeros((rows, 1))
    if pleats > 0.0:
        ph = (np.linspace(0.0, 1.0, rows) * pleats) % 1.0
        fd = (pleat * np.where(ph < 0.72, np.sin(0.5 * math.pi * ph / 0.72), np.cos(0.5 * math.pi * (ph - 0.72) / 0.28)))[:, None]
    off_neck = neck * smooth(ztop - 0.045, ztop - 0.005, Q[:, :, 2]) if neck else 0.0
    deep = 0.0055 if crisp else 0.002                       # far enough in that a shoulder's turning does not bring the edge out ragged
    Q = Q + NN * ((LF[None, :] + fd) * (1.0 - e) - deep * e + off_neck)[..., None]
    pt = Part(name, Q, False, ["body"] * rows, p, rigid_joint=joint, role="yoke")
    pt.no_conform = True
    pt.follow = list(hosts)
    if crisp:
        pt.wall = deep + float(LF.mean())                    # how much of the strip is that edge: a painter measures from the face
    return pt


def crossed(z_nape: float = 0.002, deep: float = 0.0, over_end: Optional[Tuple[float, float]] = None) -> List[Tuple[float, float]]:
    """The path of a crossed robe's one long collar: from the under panel's edge at the breast up over the left shoulder, round the
    nape, over the right shoulder and down across to the left hip: right over left, the wrong way. `deep` lowers the crossing."""
    A = math.pi
    oe = over_end or (0.66 * A, core.WAIST + 0.030)
    return [(0.99 * A, core.CHEST - 0.010 - deep), (0.84 * A, core.SHOULDER - 0.030 - 0.5 * deep), (0.66 * A, core.TOP - 0.036), (0.42 * A, core.TOP - 0.002),
            (0.18 * A, core.TOP + z_nape + 0.002), (0.0, core.TOP + z_nape + 0.004), (-0.18 * A, core.TOP + z_nape + 0.002), (-0.42 * A, core.TOP - 0.002),
            (-0.66 * A, core.TOP - 0.036), (-0.84 * A, core.SHOULDER - 0.030 - 0.5 * deep), (-1.0 * A, core.CHEST - 0.032 - deep),
            (-1.20 * A, core.WAIST + 0.125 - 0.4 * deep), (oe[0] - 2.0 * A, oe[1])]


def lapels(name: str, p: Any, hosts: Sequence[Part], path: Sequence[Tuple[float, float]], width: Any = (0.044, 0.046, 0.050, 0.046, 0.050, 0.048),
           lift: float = 0.0050, n: int = 84, over: float = 0.0045, shift: float = 0.0, neck: float = 0.0, within: Optional[float] = None) -> Part:
    """That collar as one band; its last part lies `over` its first where they cross."""
    lf = np.full(n, lift)
    lf[int(0.60 * n):] += over * smooth(0.60, 0.72, np.linspace(0.60, 1.0, n - int(0.60 * n)))
    return strip_on(name, path, width, p, hosts, n=n, lift=lf, rows=7, shift=shift, neck=neck, within=within)


def split_path(path: Sequence[Tuple[float, float]]) -> Tuple[List[Tuple[float, float]], List[Tuple[float, float]]]:
    """A crossed collar's path as its two lapels, (over, under), with angles 0..2 pi: what `inner_robe` takes."""
    under = [q for q in path if q[0] >= 0.0]
    over = [(q[0] + TAU, q[1]) for q in path if q[0] <= 0.0]
    return over, under


def sash(name: str, p: Any, hosts: Sequence[Part], z0: float, z1: float, turns: int = 3, depth: float = 0.007, clear: float = 0.007,
         n: int = 56, skew: float = 0.0) -> Part:
    """A girdle wound round the waist: `turns` rolls of cloth, one lead, so they climb round the body; its edges run in under the
    robe's blouse above and the skirt below. `skew` drops its front (metres)."""
    bvh = surf(hosts)
    rows = 4 * turns + 1
    ang = np.linspace(0.0, TAU, n, endpoint=False)
    zs = np.linspace(z1, z0, rows)
    bare = np.array([section(z, ang) for z in zs])
    base = np.array([[max(outer(bvh, z + dz, a, 0.0) for dz in (-0.010, 0.0, 0.010)) for a in ang] for z in zs])
    base = np.maximum(base, bare + 0.012)
    # one girdle has one girth: the rolls lie on the widest of what they cross, eased up and down
    base = 0.45 * base + 0.55 * base.max(0, keepdims=True)
    base = ring_smooth(base, 3)
    Q = np.zeros((rows, n, 3))
    for i, z in enumerate(zs):
        v = i / float(rows - 1)
        for j, a in enumerate(ang):
            ph = (turns * v + a / TAU) % 1.0
            roll = math.sqrt(max(0.0, 1.0 - (2.0 * ph - 1.0) ** 2))
            edge = min(1.0, min(v, 1.0 - v) * rows / 1.2)
            r = base[i, j] + (clear + depth * roll) * edge - 0.004 * (1.0 - edge)
            zz = z - skew * max(0.0, -math.cos(a)) ** 1.5
            c = spine_at(z)
            Q[i, j] = [c[0] + math.sin(a) * r, c[1] + math.cos(a) * r, zz]
    pt = Part(name, Q, True, ["body"] * rows, p, role="band")
    pt.no_conform = True
    pt.follow = list(hosts[:1])
    return pt


def knot(name: str, p: Any, sa: Part, a: float, size: float = 0.050, lean: float = 0.10) -> Part:
    """How a sash is made fast: its end brought up over the turns and tucked in behind them, a broad flat loop at angle a."""
    z1, z0 = float(sa.P[0, :, 2].mean()), float(sa.P[-1, :, 2].mean())
    st = strip_on(name, [(a + lean, z1 + 0.003), (a + 0.6 * lean, z1 - 0.010), (a, 0.5 * (z0 + z1)), (a - 0.6 * lean, z0 + 0.012), (a - lean, z0 + 0.003)],
                  [0.7 * size, size, 1.06 * size, size, 0.7 * size], p, [sa], n=16, lift=[-0.004, 0.007, 0.010, 0.007, -0.004], rows=9, pleats=2.0, pleat=0.004)
    paint(st, long_pleats(2.0))
    return st


def robe_skirt(name: str, p: Any, z_bot: float, z_top: Optional[float] = None, cols: int = 64, rows: int = 17, ease: float = 0.012,
               flare: Tuple[float, float, float] = (0.045, 0.075, 0.085), folds: int = 16, fold: Tuple[float, float] = (0.002, 0.011),
               kind: str = "knife", hand: float = 1.0, seed: int = 5, lap: Optional[Tuple[float, float]] = None,
               hem: Tuple[int, float] = (2, 0.078), slant: Optional[Callable[[float], float]] = None) -> Part:
    """The robe below the waist as one closed tube the cloth step takes (KCharSkirt): cols + 1 columns by `rows` even rows in UV,
    each ring at least as wide as the one above it all round (the step draws a ring in to the rings under it), clear of both legs in
    the rest pose with their boots on. `flare`: what it opens by at the hem over the hang from the hips (sides, front, back).
    `folds` pleats grow from `fold[0]` at the waist to `fold[1]` at the hem: `knife` ones all lie one way (against the hand), `soft`
    ones are rounded, `wrap` is a few long folds from the hip where the cloth is drawn. `lap`: (angle, depth) of the outer panel's
    edge, a step in the cloth where the robe is closed. `hem`: the last rows and the height they share: a strip's v goes by its rows,
    so closer rows give the hem's threads more of the texture. `slant`: how far above `z_bot` the hem lies at each angle."""
    z_top = core.WAIST + 0.012 if z_top is None else z_top
    ang = np.linspace(0.0, TAU, cols, endpoint=False)
    zs = np.concatenate([np.linspace(z_top, z_bot + hem[1], rows - hem[0]), np.linspace(z_bot + hem[1], z_bot, hem[0] + 1)[1:]])
    t = (z_top - zs) / (z_top - z_bot)
    dense = np.linspace(z_top, z_bot, 48)
    r, out = np.zeros(cols), np.zeros(cols)
    prof = []
    for k, z in enumerate(dense):
        # over the bare hull: the trousers and the boot shafts (2.4 cm) below the crotch, a shirt's ease above it
        pad = ease + 0.006 * float(smooth(core.WAIST - 0.10, core.CROTCH, z)) if z > core.CROTCH else ease + 0.006 + (0.020 - ease) * float(smooth(core.CROTCH, core.KNEE + 0.10, z))
        want = section(z, ang) + max(pad, ease)
        if k:
            # cloth that comes out over the hip does not turn a corner there: it goes on out, less and less
            dz = float(dense[k - 1] - z)
            want = np.maximum(want, r + np.maximum(np.minimum(out, 0.45) * math.exp(-dz / 0.085), 0.03) * dz)
            out = (want - r) / dz
        r = want
        prof.append(r)
    prof = ring_smooth(np.array(prof), 4)
    ca = np.cos(ang)
    fl = np.where(ca >= 0.0, flare[0] + (flare[2] - flare[0]) * ca ** 2, flare[0] + (flare[1] - flare[0]) * ca ** 2)
    rng = np.random.default_rng(seed)
    ph = (hand * ang / TAU * folds) % 1.0
    if kind == "knife":
        f = np.where(ph < 0.76, ph / 0.76, (1.0 - ph) / 0.24)
    elif kind == "soft":
        f = 0.5 - 0.5 * np.cos(TAU * ph)
        f = f * (0.72 + 0.28 * np.repeat(rng.random(folds), cols // folds + 1)[:cols])
    else:
        f = 0.5 - 0.5 * np.cos(TAU * ph + 1.1 * np.sin(2.0 * ang + 0.7))
        f = f ** 1.4 * (0.55 + 0.45 * (0.5 - 0.5 * np.cos(ang - 0.6)))
    Q = np.zeros((rows, cols, 3))
    prev = None
    for i, z in enumerate(zs):
        base = np.array([np.interp(-z, -dense, prof[:, j]) for j in range(cols)])
        rr = base + fl * t[i] ** 1.35 + (fold[0] + (fold[1] - fold[0]) * t[i] ** 0.75) * f
        if lap is not None:
            # the outer panel lies on the under one up to its edge, then the cloth drops the lap's depth
            da = (ang - lap[0]) % TAU
            rr = rr + lap[1] * (0.35 + 0.65 * t[i]) * np.clip(1.0 - da / 2.2, 0.0, 1.0)
        if prev is not None:
            rr = np.maximum(rr, prev + 0.0012)
        prev = rr
        c = spine_at(z)
        Q[i, :, 0] = c[0] + np.sin(ang) * rr
        Q[i, :, 1] = c[1] + np.cos(ang) * rr
        Q[i, :, 2] = z if slant is None else [z + slant(a) * t[i] ** 1.5 for a in ang]
    grp = ["helper-skirt" if z < core.CROTCH + 0.02 else "body" for z in zs]
    pt = Part(name, Q, True, grp, p, role="trunk")
    pt.no_conform = True
    pt.fold_f = f
    return pt


def over_instep(up: float) -> Callable[[float], float]:
    """A long hem cut shorter in front (robe_skirt, `slant`), as one is that somebody walks in: it lay on the boot, and the boot came through."""
    return lambda a: up * max(0.0, -math.cos(a)) ** 1.5


def back_sheet(name: str, p: Any, host: core.FastBVH, z_hem: Any, top: Sequence[Tuple[float, float, float]], half: Sequence[Tuple[float, float]],
               depth: Sequence[Tuple[float, float]], edge: Sequence[Tuple[float, float]], cols: int = 45, rows: int = 30, folds: float = 11.0,
               fold: Tuple[float, float] = (0.0, 0.016), clear: float = 0.017, hem_curve: float = 0.0, hug: float = 0.0,
               gap: Sequence[Tuple[float, float]] = ((0.0, 0.10), (0.75, 0.05), (1.10, 0.020), (1.60, 0.016)),
               calm: Optional[Tuple[float, float, float]] = None, uneven: int = 0, line: Optional[Callable[[float], float]] = None) -> Part:
    """A cloak, a shawl's fall or a scapular as the one open sheet the cape step takes (KCharCape): `cols` (odd, at most 47) by
    `rows` in UV, u from the figure's right to its left, v down.

    `top`: the line it hangs from, (s, x, drop) with s -1 (right) .. 1 (left): x across, and how far under the shoulder's ridge the line
    lies there (0: over the ridge, its first row folded forward 3 cm; more: a line down the back). `half`, `depth`, `edge`: (height,
    metres) tables of the fall's plan at each height: half width, how far behind the spine's line the middle stands, and the y of its two
    front edges. The step only ever pushes the cloth out from here, so this is the cloak at its closest: it keeps off `host` (the
    compiled coat, and the skirt) by `gap` (height, metres) and slopes out all the way down. `folds` over the width grow from
    fold[0] at the shoulders to fold[1] at the hem; with cols = 4 x folds + 1 every fold is a crest and a hollow on the particles.
    `calm`: (half width, from height, to height) of a panel in the middle that hangs almost flat, for what is woven in it. `uneven`: a
    seed; no two folds then have the same width or depth. `line`: the height of the line it hangs from at each x, in place of the
    drops in `top` (roll_line: a sheet whose edge is under a roll of cloth)."""
    s = np.linspace(-1.0, 1.0, cols)
    ts = np.array([q[0] for q in top], float)
    xt = np.interp(s, ts, [q[1] for q in top])
    dt = np.interp(s, ts, [q[2] for q in top])
    y0 = float(core.J("Neck")[1])

    def ridge(x: float, y: float) -> float:
        t = host.ray_cast(np.array([x, y, core.TOP + 0.35]), np.array([0.0, 0.0, -1.0]), maxd=0.8)
        return core.TOP + 0.35 - t if t is not None else core.TOP

    def back_y(x: float, z: float) -> Optional[float]:
        best = None
        for dx in (-0.008, 0.0, 0.008):
            t = host.ray_cast(np.array([x + dx, 0.60, z]), np.array([0.0, -1.0, 0.0]), maxd=0.75)
            if t is not None:
                best = max(best, 0.60 - t) if best is not None else 0.60 - t
        return best

    hemz = np.array([z_hem(q) if callable(z_hem) else float(z_hem) for q in s]) + hem_curve * s ** 2
    Q = np.zeros((rows, cols, 3))
    # the line it hangs from: the crest of the shoulder is the highest point of the coat over a short run of y
    TOPP = np.zeros((cols, 3))
    for j in range(cols):
        ys = np.linspace(y0 - 0.045, y0 + 0.075, 9)
        zsr = np.array([ridge(xt[j], y) for y in ys])
        k = int(np.argmax(zsr + 0.02 * np.linspace(0.0, 1.0, 9)))
        zr, yr = float(zsr[k]), float(ys[k])
        if line is not None:
            dt[j] = max(0.020, zr - line(float(xt[j])))
        if dt[j] > 0.012:
            z = zr - dt[j]
            by = back_y(xt[j], z)
            TOPP[j] = [xt[j], (by if by is not None else yr) + clear, z]
        else:
            TOPP[j] = [xt[j], yr, zr + clear]
    for ax in (1, 2):
        for _ in range(3):
            TOPP[1:-1, ax] = 0.25 * TOPP[:-2, ax] + 0.5 * TOPP[1:-1, ax] + 0.25 * TOPP[2:, ax]
    phi = s * 0.5 * math.pi
    for j in range(cols):
        T = TOPP[j]
        if dt[j] > 0.012:
            Q[0, j] = T + np.array([0.0, -0.012, 0.018])
        else:
            # the first row lies forward of the crest, its edge down on the coat (check 16: within 36 mm of the skin)
            yf = T[1] - 0.026
            Q[0, j] = [T[0], yf, ridge(T[0], yf) - 0.007]
        Q[1, j] = T
        for i in range(2, rows):
            v = (i - 1) / float(rows - 2)
            z = T[2] + (hemz[j] - T[2]) * v
            X, Yb, Ye = interp(z, half), interp(z, depth), interp(z, edge)
            x_f = X * math.sin(phi[j])
            y_f = Ye + (Yb - Ye) * max(0.0, math.cos(phi[j])) ** 0.72
            # from the line it hangs from into the fall over the first 22 cm
            w = float(smooth(0.0, 0.22 + hug, T[2] - z))
            Q[i, j] = [T[0] + (x_f - T[0]) * w, T[1] + (y_f - T[1]) * w, z]
    # keep it off the coat and the skirt, sloping out all the way down, and even across
    for i in range(1, rows):
        z = float(Q[i, :, 2].mean())
        g = interp(z, gap)
        for j in range(cols):
            by = back_y(Q[i, j, 0], Q[i, j, 2])
            if by is not None and i > 1:
                Q[i, j, 1] = max(Q[i, j, 1], by + g)
        if i > 2:
            Q[i, :, 1] = np.maximum(Q[i, :, 1], Q[i - 1, :, 1] + 0.10 * (Q[i - 1, :, 2] - Q[i, :, 2]) * np.cos(phi) ** 0.5)
    for _ in range(3):
        Q[2:, 1:-1, 1] = np.maximum(Q[2:, 1:-1, 1], 0.25 * Q[2:, :-2, 1] + 0.5 * Q[2:, 1:-1, 1] + 0.25 * Q[2:, 2:, 1])
    for _ in range(2):
        Q[2:-1] = 0.25 * Q[1:-2] + 0.5 * Q[2:-1] + 0.25 * Q[3:]
    # the folds, along each point's own way out
    u01 = s * 0.5 + 0.5
    ph, big = folds * u01, np.ones(cols)
    if uneven:
        rng = np.random.default_rng(uneven)
        kx = np.linspace(0.0, 1.0, int(round(folds)) + 1)
        ph = ph + np.interp(u01, kx, np.concatenate([[0.0], rng.uniform(-0.26, 0.26, len(kx) - 2), [0.0]]))
        big = np.interp(u01, kx, rng.uniform(0.45, 1.35, len(kx)))
    wave = (0.5 - 0.5 * np.cos(TAU * ph)) * big
    if fold[1] > 0.0:
        for i in range(2, rows):
            v = (i - 1) / float(rows - 2)
            amp: Any = fold[0] + (fold[1] - fold[0]) * v ** 0.9
            if calm is not None:
                z = Q[i, :, 2]
                inside = smooth(calm[0] + 0.07, calm[0] - 0.01, np.abs(Q[i, :, 0])) * smooth(calm[1] - 0.16, calm[1] + 0.04, z) * smooth(calm[2] + 0.06, calm[2] - 0.02, z)
                amp = amp * (1.0 - inside)
            tng = np.gradient(Q[i], axis=0)
            nrm = np.stack([-tng[:, 1], tng[:, 0], np.zeros(cols)], 1)
            nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-9)
            nrm *= np.sign(np.where(np.abs(nrm[:, 1:2]) > 1e-6, nrm[:, 1:2], 1.0))
            Q[i] += nrm * (amp * wave * (0.35 + 0.65 * np.sin(math.pi * np.clip(s * 0.5 + 0.5, 0.0, 1.0)) ** 0.5))[:, None]
    pt = Part(name, Q, False, ["body"] * rows, p, role="drape")
    pt.no_conform = True
    pt.fold_f = np.clip(wave, 0.0, 1.0)
    pt.rolled = line is not None                                    # a roll of cloth lies over its upper rows: they move with the robe (_rig)
    return pt


# ===============================================================================================================
# 4. PAINTERS shared by the tiers
# ===============================================================================================================
def drape(seed: int = 1, n: int = 22, amp: float = 0.0045, lift: float = 1.35, sink: float = 0.62, start: float = 0.0, slack: float = 0.35) -> Callable[[Strip], None]:
    """Hanging folds finer than the grid can carry: soft ridges down the cloth, wandering a little, deeper toward the hem, with the
    ridge's light and the hollow's shade in the cloth's own colour (a black robe with even colour is a hole)."""
    def fn(s: Strip) -> None:
        w = s.fbm(seed, 5, 2, 3) - 0.5
        q = s.fbm(seed + 91, 9, 3, 3)
        lean = slack * 3.0 * w * s.v
        a = TAU * (n * s.u + lean)
        half = max(1, n // 2) if s.closed else 0.5 * n                # a whole number of the broad ones too, or a sleeve shows its seam
        f = np.sin(a) * 0.62 + np.sin(TAU * (half * s.u + 0.5 * lean) + 1.3 + 2.0 * w) * 0.38
        f = np.sign(f) * np.abs(f) ** 0.85
        k = (start + (1.0 - start) * np.clip(s.v * 1.15, 0.0, 1.0) ** 0.8) * (0.55 + 0.9 * q)
        s.h += (amp * k * f).astype(np.float32)
        t = k * f
        s.alb *= (1.0 + np.where(t > 0, (lift - 1.0) * t, (1.0 - sink) * t))[..., None].astype(np.float32)
        s.ao *= np.clip(1.0 + 0.30 * np.minimum(t, 0.0), 0.5, 1.0).astype(np.float32)
    return fn


def grid_folds(lift: float = 1.30, sink: float = 0.55) -> Callable[[Strip], None]:
    """The grid's own pleats told to the paint: their crests a little lighter, their hollows darker and occluded."""
    def fn(s: Strip) -> None:
        f = getattr(s.part, "fold_f", None)
        if f is None:
            return
        g = s.grid(np.repeat(np.asarray(f)[None, :], 2, 0))
        k = np.clip(0.25 + 0.75 * s.v, 0.0, 1.0)
        s.alb *= (1.0 + k * ((lift - 1.0) * np.clip(g - 0.5, 0, 1) * 2.0 - (1.0 - sink) * np.clip(0.5 - g, 0, 1) * 2.0))[..., None]
        s.ao *= 1.0 - 0.38 * k * np.clip(0.55 - g, 0.0, 1.0) / 0.55
    return fn


def stitch(s: Strip, y: np.ndarray, at: float, k: int, m: Any = 1.0, w: float = 0.0023, run: Tuple[float, float] = (0.0135, 0.0065)) -> None:
    """One dye's thread, sewn by hand along the line y = at: a running stitch, a little proud, a little off the line. k: which Order's.
    The yarn went through the later vats with the cloth and only its resist kept the colour: every hue is half drowned."""
    wob = (s.noise(33 + k, 60, 1) - 0.5) * 0.0016
    d = np.abs(y - at + wob) - 0.5 * w
    c = s.circ.mean() if np.ndim(s.circ) else s.circ
    n = max(4, int(round(float(c) / (run[0] + run[1]))))
    x = (s.u * n + 0.37 * k) % 1.0 * float(c) / n
    d = np.maximum(d, np.abs(x - 0.5 * run[0]) - 0.5 * run[0])
    q = s.aa(d) * m
    s.put(q, lin(f"bn_t{k}") * (0.62 if k < 7 else 0.42), rough=0.66, metal=0.0, weave=0.0, h=0.0009)
    s.put(s.aa(np.abs(d) - 0.0007) * m, tint=0.6)


def threads(count: int = 8, up: float = 0.018, pitch: float = 0.0155, w: float = 0.0023, first: int = 0, ends: Any = None, k: float = 1.0) -> Callable[[Strip], None]:
    """The dyes a hem has been through, a thread of each, crimson uppermost and the last dye nearest the hem: eight for the sworn,
    fewer for a novice; `k` under 1: rubbed down with soot. Each is a line of stitches on its own, two fingers from the next: counted, not a stripe."""
    def fn(s: Strip) -> None:
        for i in range(count):
            stitch(s, s.yb, up + (count - 1 - i) * pitch, first + i, k * (1.0 if ends is None else ends(s, i)), w)
        # the hem itself, turned up and sewn
        s.put(s.aa(np.abs(s.yb - 0.5 * up) - 0.0007), tint=0.6, h=-0.0006)
    return fn


def lap_edge(a0: float, a1: float, w: float = 0.030, col: Any = "bn_wool_lt", rough: float = 0.6, gilt: Any = None, side: float = 1.0) -> Callable[[Strip], None]:
    """The outer panel's edge down a skirt, from angle a0 at the waist to a1 at the hem: a faced border, a shadow where it lies on the
    panel under it."""
    def fn(s: Strip) -> None:
        u = (a0 + (a1 - a0) * s.v) / TAU
        d = ((s.u - u + 0.5) % 1.0 - 0.5) * s.circ * side          # metres past the edge, toward the under panel when > 0
        s.put(s.aa(np.maximum(d, -w - d)), col, rough=rough, weave=0.7)
        s.put(s.aa(np.maximum(d, -0.060 - d), soft=0.004), h=0.0022)
        s.put(np.clip(1.0 - d / 0.030, 0.0, 1.0) * (d > 0.0), tint=0.42, ao=0.5)
        s.put(s.aa(np.abs(d + w) - 0.0009), tint=0.55, h=-0.0005)
        if gilt is not None:
            s.put(s.aa(np.abs(d + 0.0045) - 0.0016), gilt, rough=0.36, metal=0.85, h=0.0007, weave=0.0)
    return fn


def border(at: float, w: float, col: Any, from_top: bool = False, rough: Optional[float] = None, metal: Optional[float] = None, h: float = 0.0008,
           weave: float = 0.5) -> Callable[[Strip], None]:
    """A line of trim along a part, `at` metres from its last row (or its first), `w` wide."""
    def fn(s: Strip) -> None:
        y = s.y if from_top else s.yb - getattr(s.part, "wall", 0.0)
        s.put(s.aa(np.abs(y - at) - 0.5 * w), col, rough=rough, metal=metal, h=h, weave=weave)
    return fn


def path_z(path: Sequence[Tuple[float, float]], a: np.ndarray, outside: float = -9.0) -> np.ndarray:
    """The height of a lapel's path at each angle; `outside` where the path does not go."""
    q = sorted(path)
    A = np.array([k[0] for k in q])
    Z = np.array([k[1] for k in q])
    return np.where((a >= A[0]) & (a <= A[-1]), np.interp(a, A, Z), outside)


def inner_robe(over: Sequence[Tuple[float, float]], under: Sequence[Tuple[float, float]], col: Any, rough: float = 0.42, collar: Any = None,
               w: float = 0.020, line: Any = None) -> Callable[[Strip], None]:
    """What shows in the opening of a crossed robe: the robe under it, its own collar lying inside the outer one's. `over` and `under`
    are the two lapels' paths as strip_on takes them."""
    def fn(s: Strip) -> None:
        z = s.grid(np.concatenate([s.part.P[:, :, 2], s.part.P[:, :1, 2]], 1))
        a = TAU * s.u
        edge = np.maximum(path_z(over, a), path_z(under, a))
        d = edge - z                                    # < 0 inside the opening
        m = s.aa(d, soft=0.002)
        s.put(m, col, rough=rough, weave=0.5)
        s.put(s.aa(np.abs(d + 0.030) - 0.5 * w), collar if collar is not None else col, rough=rough * 0.9, h=0.0012, weave=0.4)
        for e in (0.030 - 0.5 * w, 0.030 + 0.5 * w):
            s.put(s.aa(np.abs(d + e) - 0.0010), tint=0.45, h=-0.0008)
        if line is not None:
            s.put(s.aa(np.abs(d + 0.030 + 0.5 * w - 0.0040) - 0.0011), line, rough=0.4, metal=0.6, h=0.0005, weave=0.0)
        s.put(m * np.clip(1.0 + d / 0.028, 0.0, 1.0), tint=0.45, ao=0.55)
    return fn


def worn(seed: int, amount: float = 0.35, col: Any = None, near_hem: float = 0.0) -> Callable[[Strip], None]:
    """Patches rubbed pale (or stained `col`), more toward the hem."""
    def fn(s: Strip) -> None:
        n = s.fbm(seed, 7, 5, 4)
        m = np.clip((n - 0.52) * 4.5, 0.0, 1.0) * amount
        if near_hem > 0.0:
            m = m * np.clip(1.0 - s.yb / near_hem, 0.0, 1.0)
        if col is None:
            s.put(m, tint=1.35)
        else:
            s.put(m, col)
    return fn


def wheel(x: np.ndarray, y: np.ndarray, r: float) -> Dict[str, np.ndarray]:
    """The house's wheel as signed distances, centred on (0, 0) with y down: the one that hangs in the monastery, measure for measure
    (godot/black_ninth/bn_orn.gd, `wheel` and `sword`). A broad beaded rim; eight straight spokes like blades from the hub to the rim, always, and a
    petal where each arrives; and the ninth, which goes through it from below: an iron sword, point up, its pommel under the rim and its point over it."""
    rr = np.hypot(x, y)
    out: Dict[str, np.ndarray] = {}
    out["rim"] = np.abs(rr - 0.90 * r) - 0.10 * r
    # the spokes stand at half steps, so that the ninth has the upright to itself. (a, b): across the nearest one, and out along it
    q = ((np.arctan2(x, -y) / TAU * 8.0) % 1.0 - 0.5) * TAU / 8.0
    a, b = np.abs(rr * np.sin(q)), rr * np.cos(q)
    w = np.interp(b / r, [0.10, 0.17, 0.26, 0.36, 0.40, 0.44, 0.60, 0.76, 0.85, 0.92], [0.040, 0.030, 0.052, 0.030, 0.046, 0.030, 0.060, 0.038, 0.040, 0.040]) * r
    out["spokes"] = np.maximum(a - w, np.maximum(0.08 * r - b, b - 0.90 * r))
    w = np.interp(b / r, [0.76, 0.86, 0.94, 1.075], [0.035, 0.085, 0.060, 0.0]) * r
    out["petals"] = np.maximum(a - w, np.maximum(0.76 * r - b, b - 1.075 * r))
    out["hub"] = rr - 0.13 * r
    out["eye"] = np.abs(rr - 0.095 * r) - 0.010 * r
    s = 40.0 * (np.arctan2(x, -y) / TAU) % 1.0 - 0.5
    out["bead"] = np.hypot(rr - 0.90 * r, s * TAU / 40.0 * 0.90 * r) - 0.030 * r
    up = -y / r
    blade = np.interp(up, [-0.915, 0.651, 1.077, 1.26], [0.058, 0.072, 0.085, 0.0]) * r
    blade = np.maximum(np.abs(x) - blade, np.maximum(-0.915 - up, up - 1.26) * r)
    guard = np.maximum(np.abs(x) - 0.150 * r, np.abs(up + 0.937) * r - 0.042 * r)
    grip = np.interp(up, [-1.36, -1.335, -1.302, -1.253, -1.226, -1.10, -0.97], [0.025, 0.055, 0.068, 0.038, 0.032, 0.046, 0.036]) * r
    grip = np.maximum(np.abs(x) - grip, np.maximum(-1.36 - up, up + 0.96) * r)
    out["ninth"] = np.minimum(blade, np.minimum(guard, grip))
    out["ridge"] = np.maximum(np.abs(x) - 0.010 * r, np.maximum(-0.88 - up, up - 1.05) * r)
    return out


def furrows(seed: int, n: float = 5.0, amp: float = 0.0016, lift: float = 1.25, sink: float = 0.62, wander: float = 0.9) -> Callable[[Strip], None]:
    """Cloth drawn round something (a turban's wrap, a sash, a cowl): creases that run along the band, not down it."""
    def fn(s: Strip) -> None:
        w = s.fbm(seed, 7, 2, 3) - 0.5
        q = s.fbm(seed + 51, 11, 3, 2)
        a = TAU * (n * s.v + wander * w * 2.0)
        f = 0.65 * np.sin(a) + 0.35 * np.sin(1.7 * a + 2.0 + 3.0 * w)
        k = 0.45 + 0.9 * q
        s.h += (amp * k * f).astype(np.float32)
        t = k * f
        s.alb *= (1.0 + np.where(t > 0, (lift - 1.0) * t, (1.0 - sink) * t))[..., None].astype(np.float32)
        s.ao *= np.clip(1.0 + 0.30 * np.minimum(t, 0.0), 0.5, 1.0).astype(np.float32)
    return fn


# ===============================================================================================================
# 5. HEADS: turbans, wraps, veils, masks. All in the skull's own frame (hg.Skull: c(f) the axis, az 0 the face, + to the figure's left)
# ===============================================================================================================
def head_r(sk: hg.Skull, z: float, az: float) -> float:
    """The radius of the head, or of the neck under it, from the skull's axis at height z."""
    c = sk.c((z - float(sk.a[2])) / sk.H)
    d = sk.d(az)
    t = first_hit(c + d * 0.30, -d, maxd=0.30)
    r = 0.30 - float(t) if t is not None else 0.07
    return min(r, 0.128)


def head_rings(sk: hg.Skull, zs: np.ndarray, azs: np.ndarray, hull: bool = True) -> np.ndarray:
    """head_r on a grid of heights and angles; `hull`: what a cloth drawn round it would touch (each level's convex hull, no sharper
    than a scarf lies)."""
    R = np.array([[head_r(sk, z, a) for a in azs] for z in zs])
    med = np.median(np.stack([np.roll(R, k, 1) for k in (-2, -1, 0, 1, 2)]), axis=0)
    R = np.where(np.abs(R - med) > 0.012, med, R)
    if hull:
        sa, ca = np.sin(azs), np.cos(azs)
        V = np.asarray(core.CO, float)                       # the ears are thin: rays pass them, their points do not
        V = V[(np.abs(V[:, 0]) < 0.12) & (V[:, 2] > float(np.min(zs)) - 0.02)]
        for i in range(len(zs)):
            ring = np.stack([sa * R[i], ca * R[i]], 1)
            c = sk.c((zs[i] - float(sk.a[2])) / sk.H)
            E = V[np.abs(V[:, 2] - zs[i]) < 0.007][:, :2] - c[:2]
            r = np.hypot(E[:, 0], E[:, 1])
            E = E[(np.abs(E[:, 0]) > 0.062) & (r < 0.100)]
            H = core.hull2(np.concatenate([ring, np.stack([E[:, 0], -E[:, 1]], 1)]) if len(E) else ring)
            E = np.roll(H, -1, 0) - H
            for j in range(len(azs)):
                den = sa[j] * E[:, 1] - ca[j] * E[:, 0]
                ok = np.abs(den) > 1e-12
                t = np.where(ok, (H[:, 0] * E[:, 1] - H[:, 1] * E[:, 0]) / np.where(ok, den, 1.0), -1.0)
                u = np.where(ok, (H[:, 0] * ca[j] - H[:, 1] * sa[j]) / np.where(ok, den, 1.0), -1.0)
                g = (t > 0) & (u >= -1e-9) & (u <= 1 + 1e-9)
                if g.any():
                    R[i, j] = max(R[i, j], float(t[g].max()))
    return R


def turban(gid: str, sk: hg.Skull, paints: Sequence[Any], n: int = 6, lift: float = 0.004, height: float = 0.105, width: Optional[float] = None,
           base: float = 0.012, bulge: float = 0.028, cross: float = 0.85, back: float = 0.020, thick: float = 0.007, crown: float = 0.030,
           p_crown: Any = None, cols: int = 60, rows: int = 7, seed: int = 3, waist: float = 0.0, fine: float = 4.0, over: float = 0.0032, dull: Optional[float] = None) -> List[Part]:
    """A wound turban: `n` wraps of cloth from the brow up, leaning alternately to one side and the other (`cross`, in steps), each lying
    over the one under it, so they fan out over the forehead and close up over the ears; a pleated crown shuts it, its cloth going down
    inside to the brow. `base` and `bulge` are how far it stands off the skull at the brow and at its widest, `lift` how far over the
    brow it starts, `waist` draws the top in. The last part is its underside, from its lower edge in to the head: from below one looked up into it, at the
    bright backs of its own wraps. `dull`: as rough as that all over (cloth that must not catch the light)."""
    rng = np.random.default_rng(seed)
    zb = float(sk.c(sk.f_brow)[2])
    azs = np.linspace(0.0, TAU, cols, endpoint=False)
    lz = np.array([zb - 0.04, zb - 0.02, zb, zb + 0.015, zb + 0.03])
    lo = head_rings(sk, lz, azs)
    form = lo[1:].max(0)                               # above the skull's widest the wraps stand on each other
    for _ in range(4):
        form = 0.5 * form + 0.25 * (np.roll(form, 1) + np.roll(form, -1))
    w = width if width is not None else 2.3 * height / (n + 1.3)
    step = (height - w) / max(1.0, n - 1.0)
    cx, cy = float(sk.c(sk.f_brow)[0]), float(sk.c(sk.f_brow)[1])
    z0 = zb + lift
    parts: List[Part] = []

    def off(z: float) -> float:
        t = (z - z0) / height
        return base + bulge * math.sin(math.pi * min(1.0, max(0.0, 0.04 + 0.82 * t))) ** 0.85 - waist * max(0.0, t - 0.55) / 0.45

    def R(z: float, j: int) -> float:
        m = float(smooth(zb - 0.005, zb + 0.030, z))
        return float(np.interp(z, lz, lo[:, j])) * (1.0 - m) + form[j] * m

    def drop(z: float, az: float) -> float:
        return back * max(0.0, 1.0 - 0.75 * (z - z0) / height) * 0.5 * (1.0 - math.cos(az))

    for k in range(n):
        side = 1.0 if k % 2 == 0 else -1.0
        ph = rng.uniform(0, TAU)
        Q = np.zeros((rows, cols, 3))
        for j, az in enumerate(azs):
            zk = z0 + 0.5 * w + step * k
            zc = zk + side * cross * step * (1.0 - 0.4 * k / n) * math.sin(az) + 0.0018 * math.sin(2.0 * az + ph)
            for i in range(rows):
                q = 1.0 - 2.0 * i / (rows - 1.0)
                z = zc + 0.5 * w * q
                r = R(z, j) + off(z) + over * k * 0.35 + thick * (1.0 - abs(q) ** 2.2) - 0.0065 * abs(q) ** 6 + 0.0014 * math.sin(3.0 * az + 1.7 * ph)
                Q[i, j] = [cx + math.sin(az) * r, cy - math.cos(az) * r, z - drop(z, az)]
        pt = Part(f"{gid}_wrap{k}", Q, True, ["head"] * rows, paints[k % len(paints)], rigid_joint="Head", role="headgear")
        pt.no_conform = True
        paint(pt, *([flat(dull)] if dull else []), furrows(seed + 7 * k, fine, 0.0015, 1.30, 0.55))
        parts.append(pt)
    # the crown: from inside the wraps at the brow, up behind them, and in to the middle in pleats
    rc = 14
    zt = z0 + height - 0.004
    Q = np.zeros((rc, cols, 3))
    for j, az in enumerate(azs):
        for i in range(rc):
            if i < 6:
                z = z0 + 0.004 + (zt - z0 - 0.010) * i / 5.0
                r = R(z, j) + off(z) - 0.0025
                Q[i, j] = [cx + math.sin(az) * r, cy - math.cos(az) * r, z - drop(z, az)]
            else:
                e = (i - 5) / (rc - 6.0)
                r = (R(zt, j) + off(zt) - 0.0025) * (math.cos(e * 0.5 * math.pi) ** 0.75 if i < rc - 1 else 0.02)
                Q[i, j] = [cx + math.sin(az) * r, cy - math.cos(az) * r, zt - 0.006 + crown * math.sin(e * 0.5 * math.pi) - drop(zt, az) * (1.0 - e)]
    pt = Part(f"{gid}_crown", Q[::-1], True, ["head"] * rc, p_crown or paints[0], rigid_joint="Head", role="headgear")
    pt.no_conform = True
    XY = pt.P[:, :, :2] - np.array([cx, cy])

    def across(s: Strip) -> None:
        x, y = s.grid(XY[:, :, 0]), s.grid(XY[:, :, 1])
        r2 = np.hypot(x, y)
        a = 0.6 + 0.3 * seed
        t = x * math.cos(a) + y * math.sin(a) + 7.0 * (x * math.sin(a) - y * math.cos(a)) ** 2 * (1 if seed % 2 else -1)
        w = np.sin(TAU * t / 0.034 + 1.3 * np.sin(TAU * t / 0.090)) * np.clip(r2 / 0.02, 0.0, 1.0)
        s.h += (0.0016 * w).astype(np.float32)
        s.alb *= np.clip(1.0 + 0.34 * w, 0.4, 1.6)[..., None].astype(np.float32)
        s.put(s.aa(np.abs(s.y - s.L), soft=0.03), rough=0.85)

    paint(pt, across, *([lambda s: s.put(np.ones_like(s.h), rough=dull)] if dull else []))
    # its underside
    E = np.zeros((3, cols, 3))
    low = np.stack([q.P for q in parts])                                 # wraps, rows, columns
    for j, az in enumerate(azs):
        at = low[:, :, j].reshape(-1, 3)
        e = at[int(np.argmin(at[:, 2]))]
        d = np.array([math.sin(az), -math.cos(az), 0.0])
        zi = float(e[2]) + 0.012
        c = sk.c((zi - float(sk.a[2])) / sk.H)
        inner = np.array([c[0], c[1], zi]) + d * (head_r(sk, zi, az) - 0.004)
        E[0, j] = e - d * 0.0015 + np.array([0.0, 0.0, 0.0035])
        E[2, j] = inner
        E[1, j] = 0.5 * (E[0, j] + inner) + np.array([0.0, 0.0, 0.001])
    under = Part(f"{gid}_under", E, True, ["head"] * 3, P("bn_lac", 0.02, fabric="cloth.wool.fulled"), rigid_joint="Head", role="headgear")
    under.no_conform, under.bn_open = True, True
    paint(under, dark)
    return [pt] + parts + [under]


def face_wrap(name: str, p: Any, sk: hg.Skull, front: float, side: float, back: float, bot: float, off: float = 0.009, fall: float = 0.35, loose: float = 0.016,
              rows: int = 14, cols: int = 56, rolls: int = 3, roll: float = 0.0035, seed: int = 9, own: bool = False, chin: Optional[float] = None, shut: float = 1.3) -> Part:
    """A scarf wound round the lower face and the neck: its top edge `front` (metres from the eyes) under the eyes, `side` over the ears
    and `back` at the nape, down to height `bot`. It spans the hollows of the face and falls from the nose and the chin: `fall` is how fast it
    comes in again under what it hangs from (metres a metre), `chin` the same from the chin down, for one drawn tight to the neck to go into a
    collar. `own`: it hangs only from what it covers itself (a hood that begins under the chin does not hang from the nose). `shut`: how far its
    edge comes round over the cheeks before it drops (1.3 frames the face, 2.2 leaves only its middle)."""
    ze = float(sk.c(sk.f_eyes)[2])
    azs = np.linspace(0.0, TAU, cols, endpoint=False)
    ca = np.cos(azs)
    top = np.where(ca >= 0.0, side + (front - side) * np.clip(ca, 0, 1) ** shut, side + (back - side) * np.clip(-ca, 0, 1) ** 1.2) + ze
    lv = np.linspace(ze + 0.05, bot, 48)
    R = head_rings(sk, lv, azs)
    R0 = R.copy()
    for i in range(1, len(lv)):
        dz = lv[i - 1] - lv[i]
        f = fall if chin is None or lv[i] > ze - 0.100 * float(sk.H) / 0.21 else chin
        hang = R[i - 1] - (f + 0.9 * np.clip(-ca, 0, 1) + 0.5 * np.clip(1 - np.abs(ca), 0, 1)) * dz
        R[i] = np.maximum(R[i], np.where(lv[i - 1] <= top + 0.004, hang, 0.0) if own else hang)
    # under the jaw it goes straight down into whatever lies round the neck. Following the body from there it ran out over the shoulders, and a corner
    # of it came through the cloth when one of them moved
    k0 = int(np.nonzero(lv < ze - 0.100 * float(sk.H) / 0.21)[0][0])
    for F in (R0, R):
        for i in range(k0 + 1, len(lv)):
            F[i] = np.minimum(F[i], F[i - 1] + 0.25 * (lv[i - 1] - lv[i]))
    # where it falls from the jaw to the neck each column would let go at its own level: a hem of teeth. Evened round the head, never into the skin
    for _ in range(6):
        R = np.maximum(R0, 0.5 * R + 0.25 * (np.roll(R, 1, 1) + np.roll(R, -1, 1)))
    for _ in range(2):
        R = np.maximum(R, grid_blur(np.maximum(R, grid_blur(R[..., None], True, 2)[..., 0])[..., None], True, 1)[..., 0])
    Q = np.zeros((rows, cols, 3))
    c = sk.c(sk.f_eyes)
    for i in range(rows):
        v = i / (rows - 1.0)
        for j, az in enumerate(azs):
            z = top[j] + (bot - top[j]) * v
            r = float(np.interp(-z, -lv, R[:, j])) + off + (loose - off) * v
            ph = (rolls * v + 0.5 * az / TAU) % 1.0
            r += roll * math.sqrt(max(0.0, 1.0 - (2.0 * ph - 1.0) ** 2)) * min(1.0, 4.0 * v) * min(1.0, 5.0 * (1.0 - v))
            Q[i, j] = [c[0] + math.sin(az) * r, c[1] - math.cos(az) * r, z]
    # its upper edge is turned over: it stands on the skin instead of running out into it, which leaves a saw's teeth
    dn = np.stack([-np.sin(azs), np.cos(azs), np.full(cols, 0.12)], 1)
    Q = np.concatenate([(Q[0] + dn * (off + 0.006))[None], Q])
    pt = Part(name, Q, True, ["head"] * (rows + 1), p, role="headgear")
    pt.no_conform = True
    # it goes with the head down to the point of the chin before and to the corner of the jaw behind (_rig)
    pt.nods = ze + (-0.100 + (-0.118 + 0.100) * np.clip(ca, 0.0, 1.0) + 0.018 * np.clip(-ca, 0.0, 1.0)) * float(sk.H) / 0.21
    paint(pt, furrows(seed, 7.0, 0.0018, 1.30, 0.55, 1.2))
    return pt


def hang_veil(name: str, p: Any, sk: hg.Skull, top: float, z_bot: float, half: float, off: float = 0.012, away: float = 0.10, rows: int = 14, cols: int = 41,
              folds: float = 9.0, fold: Tuple[float, float] = (0.0, 0.006), side_z: float = 0.0, ragged: float = 0.0, seed: int = 4, tuck: float = 0.006,
              rigid: bool = True, sides: float = 1.0, plumb: float = -9.0, on: Sequence[Part] = ()) -> Part:
    """A veil that hangs in front of the face from under a turban: `top` metres over the eyes, down to height `z_bot`, `half` the angle it
    goes round to on each side. It falls plumb from whatever stands furthest out (the brow, the nose) and swings `away` a little
    more (below nought it clings: it comes in again under the nose and lies on the chin). `ragged`: the hem's ends of hair or thread, uneven by
    that much. `sides`: how deep the folds are in the middle, against those at the sides. `plumb`: from that height down (from the eyes: the
    chin) it hangs straight whatever `away` says. `on`: other cloth it hangs before."""
    ze = float(sk.c(sk.f_eyes)[2])
    azs = np.linspace(-half, half, cols)
    lv = np.linspace(ze + top, z_bot, 22)
    R = head_rings(sk, lv, np.linspace(0.0, TAU, 48, endpoint=False))
    full = np.linspace(0.0, TAU, 49)
    R = np.array([np.interp(azs % TAU, full, np.concatenate([q, q[:1]])) for q in R])
    if on:
        bv, o = surf(on), sk.c(sk.f_eyes)
        for i, z in enumerate(lv):
            for k, az in enumerate(azs):
                d = np.array([math.sin(az), -math.cos(az), 0.0])
                t = bv.ray_cast(np.array([o[0], o[1], z]) + d * 0.25, -d, maxd=0.25)
                if t is not None:
                    R[i, k] = max(R[i, k], 0.25 - t)
    for i in range(1, len(lv)):
        R[i] = np.maximum(R[i], R[i - 1] + (away if lv[i] > ze + plumb else 0.02) * (lv[i - 1] - lv[i]) * np.cos(np.clip(azs, -1.5, 1.5)))
    R = grid_blur(R[..., None], False, 2)[..., 0]
    rng = np.random.default_rng(seed)
    jag = rng.uniform(0.0, 1.0, cols) * ragged
    Q = np.zeros((rows, cols, 3))
    c = sk.c(sk.f_eyes)
    wave = 0.5 - 0.5 * np.cos(TAU * folds * (azs / (2.0 * half) + 0.5))
    for i in range(rows):
        v = i / (rows - 1.0)
        for j, az in enumerate(azs):
            z = ze + top + (z_bot + side_z * (az / half) ** 2 + jag[j] - ze - top) * v
            f = (fold[0] + (fold[1] - fold[0]) * v) * wave[j] * (sides + (1.0 - sides) * abs(az / half))
            r = float(np.interp(-z, -lv, R[:, j])) + off + f - (tuck if i == 0 else 0.0)
            Q[i, j] = [c[0] + math.sin(az) * r, c[1] - math.cos(az) * r, z]
    pt = Part(name, Q, False, ["head"] * rows, p, rigid_joint="Head" if rigid else None, role="headgear")
    pt.no_conform = True
    pt.fold_f = wave
    return pt


class Face:
    """A mask's ground: a shell standing off the face, laid out by height and by the arc round it from the middle (metres, + to the
    figure's left), so a feature keeps its size round the cheek. Heights are from the eyes. `reach` is the arc to its border at each
    height; `even` a smoother line the inner columns keep to when the border is jagged; `dense` crowds columns to the middle."""

    def __init__(self, sk: hg.Skull, z_top: float, z_bot: float, plan: Callable[[float], Tuple[float, float]], reach: Callable[[float], float], cols: int, rows: int,
                 even: Optional[Callable[[float], float]] = None, dense: float = 0.0) -> None:
        self.sk, self.zt, self.zb, self.cols, self.rows = sk, z_top, z_bot, cols, rows
        self.ze = float(sk.c(sk.f_eyes)[2])
        self.z = np.linspace(z_top, z_bot, rows)
        self.u = np.linspace(-1.0, 1.0, cols)
        self.u = (1.0 - dense) * self.u + dense * self.u ** 3
        self.S, self.Z = np.zeros((rows, cols)), np.zeros((rows, cols))
        self.P, self.N = np.zeros((rows, cols, 3)), np.zeros((rows, cols, 3))
        c = sk.c(sk.f_eyes)
        ph = np.linspace(-1.9, 1.9, 381)
        for i, z in enumerate(self.z):
            a, b = plan(z)                                   # the shell's half width, and how far it stands before the skull's axis
            X, Y = a * np.sin(ph), np.where(np.abs(ph) < 0.5 * math.pi, b * np.cos(ph), 0.45 * b * np.cos(ph))
            s = np.concatenate([[0.0], np.cumsum(np.hypot(np.diff(X), np.diff(Y)))])
            s -= np.interp(0.0, ph, s)
            r1 = reach(z)
            r0 = even(z) if even is not None else r1
            sj = self.u * r0 + np.sign(self.u) * (r1 - r0) * smooth(0.70, 1.0, np.abs(self.u))
            x, y = np.interp(sj, s, X), np.interp(sj, s, Y)
            self.S[i], self.Z[i] = sj, z
            self.P[i] = np.stack([c[0] + x, c[1] - y, np.full(cols, self.ze + z)], 1)
        dv, du = np.gradient(self.P, axis=0), np.gradient(self.P, axis=1)
        n = np.cross(du, dv)
        n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
        n *= np.sign((n * (self.P - (c + np.array([0.0, 0.02, 0.0])))).sum(2, keepdims=True))
        self.N = n

    def part(self, name: str, p: Any, H: np.ndarray, lip: float = 0.012, chin: bool = False) -> Part:
        """The shell raised by the heights H, its border turned back toward the head. `chin`: it ends in a point below, whose edge is turned
        up inside: straight back it would stand under the chin like a blade."""
        self.H = np.asarray(H, float)
        Q = self.P + self.N * self.H[..., None]
        back = np.repeat(np.array([[0.0, 1.0, 0.0]]) * lip, self.rows, axis=0)
        if chin:
            t = np.clip((self.rows - 1 - np.arange(self.rows)) / 7.0, 0.0, 1.0)[:, None]
            back = back * (0.30 + 0.70 * t) + np.array([[0.0, 0.0, 0.45 * lip]]) * (1.0 - t)
        for sl, nb, b in ((np.s_[0], np.s_[1], back[0]), (np.s_[-1], np.s_[-2], back[-1]), (np.s_[:, 0], np.s_[:, 1], back), (np.s_[:, -1], np.s_[:, -2], back)):
            Q[sl] = Q[nb] + 0.25 * (Q[sl] - Q[nb]) + b - self.N[sl] * 0.004
        pt = Part(name, Q, False, ["head"] * self.rows, p, rigid_joint="Head", role="headgear")
        pt.no_conform = True
        pt.bn_open = True
        pt.face = self
        return pt

    def lining(self, name: str, p: Any, of: Part, gap: float = 0.005, every: int = 6) -> Part:
        """The mask's inside, which is seen past its border from behind: a plain dull sheet facing the head, sewn to the very edge of `of` (lacquer
        and iron shine on their back faces too)."""
        Q = self.P + self.N * (np.minimum(0.4 * self.H, 0.0) - gap)[..., None]
        for sl in (np.s_[0], np.s_[-1], np.s_[:, 0], np.s_[:, -1]):
            Q[sl] = of.P[sl] + np.array([0.0, 0.0006, 0.0])
        i = np.unique(np.concatenate([np.arange(0, self.rows - 1, 1 if self.rows > 60 else 2), [1, self.rows - 2, self.rows - 1]]))
        j = np.unique(np.concatenate([[0, 1, 2], np.arange(3, self.cols - 3, every), [self.cols - 3, self.cols - 2, self.cols - 1]]))
        Q = Q[np.ix_(i, j)][:, ::-1]
        pt = Part(name, Q, False, ["head"] * len(i), p, rigid_joint="Head", role="headgear")
        pt.no_conform = True
        pt.bn_open = True
        pt.seat = False
        return pt

    def on(self, s: Strip) -> Tuple[np.ndarray, np.ndarray]:
        """The strip's pixels in the mask's own coordinates (arc, height)."""
        return s.grid(self.S), s.grid(self.Z)

    def shade(self, s: Strip, HH: np.ndarray) -> None:
        """Light the strip by the true slopes of the heights HH (one a pixel), whatever the grid makes of them: what is left over
        after the slopes the grid's own smooth normals carry goes to the normal map."""
        S, Z, H = self.S, self.Z, self.H
        vx, vy = np.zeros_like(H), np.zeros_like(H)
        vx[:, 1:-1] = (H[:, 2:] - H[:, :-2]) / (S[:, 2:] - S[:, :-2])
        vy[1:-1] = (H[2:] - H[:-2]) / (Z[:-2] - Z[2:])
        ds, dz = np.gradient(s.grid(S), axis=1), -np.gradient(s.grid(Z), axis=0)
        for true, seen, key in ((np.gradient(HH, axis=1) / np.maximum(ds, 1e-6), s.grid(vx), "gx"), (np.gradient(HH, axis=0) / np.maximum(dz, 1e-6), s.grid(vy), "gy")):
            g = (true - seen) / np.maximum(1.0 + true * seen, 0.35)
            setattr(s, key, np.clip(g, -2.2, 2.2).astype(np.float32))


def ridge(d: np.ndarray, w: Any, p: float = 0.5) -> np.ndarray:
    """A rounded ridge over a line at distance d, half width w."""
    return np.clip(1.0 - (d / np.maximum(w, 1e-6)) ** 2, 0.0, 1.0) ** p


def oval(x: np.ndarray, y: np.ndarray, cx: float, cy: float, rx: float, ry: float, tilt: float = 0.0) -> np.ndarray:
    """0 at the centre of an ellipse, 1 on it, more outside."""
    c, s = math.cos(tilt), math.sin(tilt)
    dx, dy = x - cx, y - cy
    return np.hypot((dx * c + dy * s) / rx, (-dx * s + dy * c) / ry)


# ===============================================================================================================
# 6. OVER THE ROBE: mantles and gorgets, scale on the body, lames on a shoulder, bracers. Each lies on named parts and moves with them
# ===============================================================================================================
def mantle(name: str, p: Any, hosts: Sequence[Part], reach: Any, rows: int = 8, cols: int = 60, clear: Any = 0.008, arc: Optional[Tuple[float, float]] = None,
           z_neck: Optional[float] = None, neck: float = 0.012, lames: int = 0, step: float = 0.004, start: float = 0.0, folds: float = 0.0, fold: float = 0.0,
           smoothing: int = 3, follow: Optional[Sequence[Part]] = None, role: str = "yoke", z_from: Optional[Callable[[float], float]] = None, span: int = 0) -> Part:
    """What lies round the neck and over the shoulders, as wide as `reach` (metres, or a function of the angle), measured down the cloth
    from the neck: a cloak's shoulder, a shawl collar, a lacquer gorget. In the plane of each angle the garment's outline is taken from a
    point in the chest, then walked from the neck outward, so the piece goes over the shoulder's edge instead of standing off it.
    `lames`: that many plates, each lower edge `step` proud of the next. `arc`: from, to (angles) for one that is open. One row more than
    `rows` (and a column at either end of an open one) stands on edge down to the cloth; a painter starts from `wall` metres off the lower end. `z_from`: it
    begins not at the neck but where the outline first comes down to that height (a function of the angle). `span`: how many columns it bridges
    either way without bending (0 for soft cloth, which goes down into every pleat under it)."""
    bvh = surf(hosts)
    C = spine_at(core.SHOULDER - 0.055)
    zn = core.TOP + 0.018 if z_neck is None else z_neck
    closed = arc is None
    ang = np.linspace(0.0, TAU, cols, endpoint=False) if closed else np.linspace(arc[0], arc[1], cols)
    fan = np.radians(np.linspace(84.0, -52.0, 110))
    PR, PZ, NR, NZ = (np.zeros((rows, cols)) for _ in range(4))
    rc = np.array([reach(a) if callable(reach) else reach for a in ang], float)
    for j, a in enumerate(ang):
        d = np.array([math.sin(a), math.cos(a), 0.0])
        cz = spine_at(core.TOP)
        # the neck, not the jaw over it: whatever the neck's own radius is a little lower down, and 4 mm
        h = min((first_hit(np.array([cz[0], cz[1], q]), d, bvh=core.BVH_T) or 0.058) + e for q, e in ((min(zn, core.TOP + 0.03), 0.0), (core.TOP - 0.004, 0.004)))
        # everything in this plane as (r, z), r from the chest's axis
        ox, oy = cz[0] - C[0], cz[1] - C[1]
        r0 = float((np.array([ox, oy]) @ d[:2])) + h + neck
        prof = [(r0, zn)]
        for f in fan:
            D = d * math.cos(f) + np.array([0.0, 0.0, 1.0]) * math.sin(f)
            t = bvh.ray_cast(C + D * 0.62, -D, maxd=0.62)
            if t is None:
                continue
            q = (0.62 - t)
            r, z = q * math.cos(f), C[2] + q * math.sin(f)
            if r > r0 + 0.004 and z < zn and r >= prof[-1][0] - 0.05:
                prof.append((r, z))
        G = np.array(prof)
        for _ in range(3):
            G[1:-1] = 0.25 * G[:-2] + 0.5 * G[1:-1] + 0.25 * G[2:]
        L = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(G, axis=0), axis=1))])
        s0 = start
        if z_from is not None:
            low = np.nonzero(G[:, 1] <= z_from(a))[0]
            s0 = float(L[low[0]]) if len(low) else 0.0
        s = s0 + (rc[j] - start) * np.linspace(0.0, 1.0, rows)
        PR[:, j], PZ[:, j] = np.interp(s, L, G[:, 0]), np.interp(s, L, G[:, 1])
        T = np.stack([np.interp(s + 0.012, L, G[:, 0]) - np.interp(s - 0.012, L, G[:, 0]), np.interp(s + 0.012, L, G[:, 1]) - np.interp(s - 0.012, L, G[:, 1])], 1)
        T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9)
        NR[:, j], NZ[:, j] = -T[:, 1], T[:, 0]
    F = grid_blur(np.stack([PR, PZ, NR, NZ], -1), closed, smoothing)
    PR, PZ, NR, NZ = (F[..., k] for k in range(4))
    nl = np.maximum(np.hypot(NR, NZ), 1e-6)
    v = np.linspace(0.0, 1.0, rows)
    cl = np.array([clear(q) if callable(clear) else clear for q in v], float)[:, None] * np.ones((1, cols))
    if lames:
        cl = cl + step * ((v * lames) % 1.0001)[:, None] * (v < 1.0)[:, None] + step * (v >= 1.0)[:, None]
    wave = 0.5 - 0.5 * np.cos(TAU * folds * np.arange(cols) / float(cols if closed else cols - 1))
    if fold > 0.0:
        cl = cl + fold * v[:, None] * wave[None, :]
    # evening the outline out cuts corners (where a scapular's side stands up from the back): what came nearer than that to the cloth under it
    # is raised again, and the raising evened, never below what is needed
    out = np.stack([np.sin(ang)[None, :] * NR / nl, np.cos(ang)[None, :] * NR / nl, NZ / nl], -1)
    base = np.stack([C[0] + np.sin(ang)[None, :] * PR, C[1] + np.cos(ang)[None, :] * PR, PZ], -1)
    need = np.zeros((rows, cols))
    for i in range(rows):
        for j in range(cols):
            t = bvh.ray_cast(base[i, j] + out[i, j] * 0.045, -out[i, j], maxd=0.045)
            if t is not None:
                need[i, j] = 0.045 - t
    if span:
        wide_ = lambda q: np.stack([np.roll(q, k, 1) if closed else q[:, np.clip(np.arange(cols) - k, 0, cols - 1)] for k in range(-span, span + 1)])
        need = np.maximum(wide_(need).max(0), need)
        need = np.maximum(need, wide_(need).mean(0))
        up = grid_blur(wide_(need).mean(0)[..., None], closed, 2)[..., 0]
        need = np.zeros_like(need)
    up = np.maximum(need, up if span else need)
    for _ in range(0 if span else 6):
        up = np.maximum(grid_blur(up[..., None], closed, 1)[..., 0], need)
    Q = base + out * (up + cl)[..., None]
    # its edges stand square to the cloth, as a band's do (strip_on)
    down = lambda q, n, h: q - n * (h + 0.006)[..., None]
    Q = np.concatenate([Q, down(Q[-1], out[-1], cl[-1])[None]])
    if not closed:
        o2, c2 = np.concatenate([out, out[-1:]]), np.concatenate([cl, cl[-1:]])
        Q = np.concatenate([down(Q[:, 0], o2[:, 0], c2[:, 0])[:, None], Q, down(Q[:, -1], o2[:, -1], c2[:, -1])[:, None]], 1)
        wave = np.concatenate([wave[:1], wave, wave[-1:]])
    pt = Part(name, Q, closed, ["body"] * (rows + 1), p, role=role)
    pt.no_conform = True
    pt.bn_open = True
    pt.wall = float(cl[-1].mean()) + 0.006
    pt.follow = list(follow if follow is not None else hosts)
    pt.fold_f = wave
    return pt


def shell_on(name: str, p: Any, hosts: Sequence[Part], a0: float, a1: float, top: Any, bot: Any, rows: int = 14, cols: int = 26, clear: float = 0.008,
             lames: int = 0, step: float = 0.004, edge: float = 0.006, follow: Optional[Sequence[Part]] = None, stiff: int = 3) -> Part:
    """A plate or a skin of scales on the trunk between two angles, from `top` to `bot` (heights, or functions of the angle): its four
    edges turned in on the coat; `lames` as in `mantle`. `stiff`: how far it bridges what is uneven under it (a collar's edge, a fold)."""
    bvh = surf(hosts)
    ang = np.linspace(a0, a1, cols)
    Q = np.zeros((rows, cols, 3))
    R = np.zeros((rows, cols))
    Zs = np.zeros((rows, cols))
    for j, a in enumerate(ang):
        zt, zb = (top(a) if callable(top) else top), (bot(a) if callable(bot) else bot)
        for i in range(rows):
            z = zt + (zb - zt) * i / (rows - 1.0)
            Zs[i, j] = z
            R[i, j] = max(outer(bvh, z + dz, a, 0.0) for dz in (-0.006, 0.0, 0.006))
    for _ in range(stiff):
        R = np.maximum(R, grid_blur(R[..., None], False, 1)[..., 0])
    for i in range(rows):
        v = i / (rows - 1.0)
        for j, a in enumerate(ang):
            o = clear + (step * ((v * lames) % 1.0001 if v < 1.0 else 1.0) if lames else 0.0)
            if i in (0, rows - 1) or j in (0, cols - 1):
                o -= edge
            c = spine_at(Zs[i, j])
            Q[i, j] = [c[0] + math.sin(a) * (R[i, j] + o), c[1] + math.cos(a) * (R[i, j] + o), Zs[i, j]]
    pt = Part(name, Q, False, ["body"] * rows, p, role="yoke")
    pt.no_conform = True
    pt.bn_open = True
    pt.follow = list(follow if follow is not None else hosts)
    return pt


def sink(under: Sequence[Part], covers: Sequence[Part], depth: float = 0.008, reach: float = 0.045, bare: bool = True) -> None:
    """The cloth under a plate, a roll of cloth or the top of a cloak pulled in toward the body, `depth` metres, so that it does not come up through
    what lies on it when a shoulder turns or the back bends. A point next to the cover's edge stays where it is. `bare`: the skin under it is drawn
    (the root of the neck), and it stops short of that."""
    bvh = surf(covers)
    for p in under:
        P0 = np.asarray(p.P, float)
        du = 0.5 * (np.roll(P0, -1, 1) - np.roll(P0, 1, 1)) if p.closed else np.gradient(P0, axis=1)
        n = np.cross(np.gradient(P0, axis=0), du)
        n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
        n *= np.where(((P0 - P0.mean(1, keepdims=True)) * n).sum(2, keepdims=True) < 0.0, -1.0, 1.0)
        on = np.array([[float(bvh.ray_cast(P0[i, j] - n[i, j] * 0.003, n[i, j], maxd=reach) is not None) for j in range(P0.shape[1])] for i in range(P0.shape[0])])
        a = on[np.clip(np.arange(-1, P0.shape[0] + 1), 0, P0.shape[0] - 1)]
        a = np.concatenate([a[:, -1:], a, a[:, :1]], 1) if p.closed else np.concatenate([a[:, :1], a, a[:, -1:]], 1)
        e = np.minimum.reduce([a[1:-1, 1:-1], a[:-2, 1:-1], a[2:, 1:-1], a[1:-1, :-2], a[1:-1, 2:]])
        far = depth * on * grid_blur(e[..., None], p.closed, 1)[..., 0]
        for i, j in np.argwhere(far > 0.0005) if bare else ():      # and never nearer to the skin than 2.5 mm: at the root of the neck it came through
            t = core.BVH.ray_cast(P0[i, j], -n[i, j], maxd=0.04)
            if t is not None:
                far[i, j] = min(far[i, j], max(0.0, t - 0.0025))
        p.P = P0 - n * far[..., None]


def tuck(sheet: Part, covers: Sequence[Part], rows: int = 8, gap: float = 0.0040, deep: float = 0.0100) -> None:
    """The top of a back sheet drawn in under what lies on the line it hangs from. A collar or a roll is laid over an evened outline of what is under
    it, so here and there a corner of the sheet stood out through it: each point is brought `gap` under its face, `deep` where the rows below it are
    still covered (the first ones, and the corners, which move most), and its neighbours part of the way."""
    C = spine_at(core.SHOULDER - 0.055)
    P = np.asarray(sheet.P, float)
    need, D = np.zeros(P.shape[:2]), np.zeros_like(P)
    for cv in covers:
        bvh = surf([cv])
        past = np.full((min(rows, P.shape[0]) + 2, P.shape[1]), -9.0)         # how far each point stands out past the cover's face
        for i in range(past.shape[0] - 2):
            for j in range(P.shape[1]):
                v = P[i, j] - C
                r = float(np.linalg.norm(v))
                D[i, j] = v / max(r, 1e-6)
                t = bvh.ray_cast(C + D[i, j] * 0.7, -D[i, j], maxd=0.7)
                if t is not None:
                    past[i, j] = r - (0.7 - t)
        for i in range(past.shape[0] - 2):
            well = past[i + 2] > -8.0
            need[i] = np.maximum(need[i], np.where(past[i] > -8.0, past[i] + np.where(well, deep, gap), 0.0))
    out = need.copy()
    for _ in range(3):
        out = np.maximum(grid_blur(out[..., None], False, 1)[..., 0], need)
    sheet.P = P - D * out[..., None]


def laid_over(sheet: Part, hosts: Sequence[Part], lay: Callable[[List[Part]], Part], gap: float = 0.0055, ramp: float = 0.13) -> Part:
    """What goes round the neck over the top of a back sheet: `lay(hosts)` makes it. The sheet stands a hand's breadth off the back and ends at a corner, and
    a scarf laid over the two of them as they were stood up there in a point. So it is laid once on the coat alone; the sheet is pressed down to `gap` over
    the coat wherever that covers it, and less and less over the `ramp` metres below; then it is laid again over both."""
    first = surf([lay(list(hosts))])
    on = surf(list(hosts))
    P = np.asarray(sheet.P, float).copy()
    rows, cols = P.shape[:2]
    down = np.concatenate([np.zeros((1, cols)), np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=2), axis=0)])
    A, D, r, h = np.zeros_like(P), np.zeros_like(P), np.zeros((rows, cols)), np.full((rows, cols), np.nan)
    last = np.zeros(cols)                                                    # how far down each column it covers
    n = min(rows, 14)
    for i in range(n):
        for j in range(cols):
            A[i, j] = spine_at(min(P[i, j, 2], core.SHOULDER - 0.055))
            v = P[i, j] - A[i, j]
            r[i, j] = np.linalg.norm(v)
            D[i, j] = v / max(r[i, j], 1e-6)
            t = on.ray_cast(A[i, j] + D[i, j] * 0.7, -D[i, j], maxd=0.7)
            if t is not None:
                h[i, j] = 0.7 - t
            if first.ray_cast(A[i, j] + D[i, j] * 0.7, -D[i, j], maxd=0.7) is not None and down[i, j] < last[j] + 0.08:
                last[j] = down[i, j]
    for _ in range(3):
        last[1:-1] = np.maximum(last[1:-1], 0.25 * last[:-2] + 0.5 * last[1:-1] + 0.25 * last[2:])
    w = smooth(last[None, :] + 0.020 + ramp, last[None, :] + 0.020, down)
    over = np.where(np.isnan(h), 0.0, r - (h + gap)) * w
    over[1] = grid_blur(over[..., None], False, 1)[1, :, 0]
    over = np.maximum(over, 0.0)
    over[2:] = grid_blur(over[..., None], False, 1)[2:, :, 0]
    sheet.P = P - D * over[..., None]
    out = lay([*hosts, sheet_top(sheet, 7)])
    tuck(sheet, [out])
    return out


def clear_of(ring: Part, inner: Part, gap: float = 0.0045) -> None:
    """A cuff or a strap round a boot widened wherever the boot's shaft came out through it (a round ring on a leg that is not round)."""
    bvh = surf([inner])
    mid = np.asarray(inner.P, float).mean(1)
    mid = mid[np.argsort(mid[:, 2])]
    P = np.asarray(ring.P, float).copy()
    d, r, need = np.zeros_like(P), np.zeros(P.shape[:2]), np.zeros(P.shape[:2])
    for i in range(P.shape[0]):
        for j in range(P.shape[1]):
            x = P[i, j]
            c = np.array([np.interp(x[2], mid[:, 2], mid[:, 0]), np.interp(x[2], mid[:, 2], mid[:, 1]), x[2]])
            v = x - c
            r[i, j] = np.linalg.norm(v[:2])
            d[i, j] = np.array([v[0], v[1], 0.0]) / max(r[i, j], 1e-6)
            # the widest the shaft gets on a hand's breadth round this point: between two corners a ring is a chord
            for a in (-0.16, 0.0, 0.16):
                e = np.array([d[i, j, 0] * math.cos(a) - d[i, j, 1] * math.sin(a), d[i, j, 0] * math.sin(a) + d[i, j, 1] * math.cos(a), 0.0])
                t = bvh.ray_cast(c + e * 0.25, -e, maxd=0.25)
                if t is not None:
                    need[i, j] = max(need[i, j], 0.25 - t + gap - r[i, j])
    out = need.copy()
    for _ in range(2):
        out = np.maximum(ring_smooth(out, 1), need)
    ring.P = P + d * out[..., None]


def lining(pt: Part, p: Any = None, gap: float = 0.0025, every: Optional[int] = None) -> Part:
    """The inside of an open plate, a dull black sheet facing in. (The shader makes a garment's inside matte but leaves the lacquer's
    clear coat on it, so the back of a bare lacquered plate shines like glass.)"""
    P0 = pt.P
    every = every or (1 if P0.shape[0] * P0.shape[1] < 300 else 2)
    dv, du = np.gradient(P0, axis=0), np.gradient(P0, axis=1)
    n = np.cross(dv, du)
    n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
    i = np.unique(np.concatenate([np.arange(0, P0.shape[0], every), [P0.shape[0] - 1]]))
    j = np.unique(np.concatenate([np.arange(0, P0.shape[1], every), [P0.shape[1] - 1]]))
    mid = P0.reshape(-1, 3).mean(0)
    for h in (getattr(pt, "follow", None) or [])[:1]:
        mid = h.P.reshape(-1, 3).mean(0)
    s = 1.0 if float((n * (P0 - mid)).sum()) > 0.0 else -1.0
    Q = (P0 - s * n * gap)[np.ix_(i, j)]
    q = Part(pt.name + "_lining", Q, False, ["body"] * len(i), p or P("bn_lac", 0.02, fabric="cloth.wool.fulled"), role=pt.role, side=pt.side)
    q.no_conform, q.bn_open, q.seat = True, True, False
    q.follow = getattr(pt, "follow", None)
    q.twin = (pt, i, j)
    paint(q, dark)
    return q


def dark(s: Strip) -> None:
    """The inside of a thing: all metal, all rough, all but black, which in this shader is what throws back least. (Painted as black cloth a mask's
    lining stood pale grey round the head from behind, by the rim light the shader gives every cloth.)"""
    s.put(np.ones_like(s.h), "#060506", rough=1.0, metal=1.0, weave=0.0)


def sleeve_lining(q: Part, col: Any = "bn_wool_dk", rows: int = 5, gap: float = 0.0020) -> Part:
    """The inside of a hanging sleeve for as far up as one can see: its own cloth, facing in, sewn to the sleeve at the wrist."""
    P0 = q.P[-rows:]
    c = P0.mean(1, keepdims=True)
    d = P0 - c
    r = np.linalg.norm(d, axis=2, keepdims=True)
    k = np.linspace(1.0, 0.0, rows)[:, None, None]
    Q = (c + d * (1.0 - gap * (0.4 + 1.6 * k) / np.maximum(r, 1e-6)))
    Q[-1] = P0[-1]
    pt = Part(q.name + "_lining", Q, True, ["body"] * rows, silk(col), role="sleeve", side=q.side)
    pt.no_conform, pt.bn_open, pt.seat = True, True, False
    pt.follow = [q]
    pt.twin = (q, np.arange(q.P.shape[0] - rows, q.P.shape[0]), np.arange(q.P.shape[1]))
    paint(pt, lambda st: st.put(np.ones_like(st.h), col, rough=0.90, metal=0.0, weave=0.4))
    return pt


def limb_ring(bvh: core.FastBVH, o: np.ndarray, dirs: np.ndarray, fallback: float = 0.05, reach: float = 0.22) -> np.ndarray:
    out = np.zeros(len(dirs))
    for k, d in enumerate(dirs):
        t = bvh.ray_cast(o + d * reach, -d, maxd=reach)
        out[k] = reach - t if t is not None else fallback
    return out


def shoulder_lames(name: str, p: Any, side: str, hosts: Sequence[Part], n: int = 5, t0: float = -0.060, t1: float = 0.150, spread: Tuple[float, float] = (1.55, 1.25),
                   clear: float = 0.010, step: float = 0.0055, grow: float = 0.010, cols: int = 24, follow: Optional[Sequence[Part]] = None) -> List[Part]:
    """A lamellar shoulder: `n` lames laced one under the other over the shoulder's cap and down the upper arm, from `t0` (toward the neck)
    to `t1` metres down it, each hanging a little proud of the next. It bends with the cloth it is laced to."""
    bvh = surf(hosts)
    A, E = J(side + "Arm"), J(side + "ForeArm")
    u = (E - A) / np.linalg.norm(E - A)
    up = np.array([0.0, 0.0, 1.0])
    n0 = up - u * float(up @ u)
    n0 /= np.linalg.norm(n0)
    b = np.cross(u, n0)
    if b[1] > 0:
        b = -b                                                      # + : the front
    rows = 5
    st = np.linspace(t0, t1, n + 1)
    dense = np.linspace(t0 - 0.02, t1 + 0.02, 20)
    be = np.linspace(-1.0, 1.0, cols)
    RR = np.zeros((len(dense), cols))
    for i, t in enumerate(dense):
        sp = float(np.interp(t, [t0, t1], spread))
        RR[i] = limb_ring(bvh, A + u * t, np.array([n0 * math.cos(q * sp) + b * math.sin(q * sp) for q in be]), 0.06)
    RR = grid_blur(RR[..., None], False, 3)[..., 0]
    out: List[Part] = []
    for k in range(n):
        a0, a1 = st[k] - 0.008, st[k + 1] + 0.004
        Q = np.zeros((rows, cols, 3))
        for i in range(rows):
            v = i / (rows - 1.0)
            t = a0 + (a1 - a0) * min(1.0, v / 0.92)
            sp = float(np.interp(t, [t0, t1], spread))
            for j, q in enumerate(be):
                r = float(np.interp(t, dense, RR[:, j])) + clear + grow * k / max(1, n - 1) + step * v
                if i == rows - 1:
                    r -= 0.004
                if j in (0, cols - 1):
                    r -= 0.007
                Q[i, j] = A + u * t + (n0 * math.cos(q * sp) + b * math.sin(q * sp)) * r
        pt = Part(f"{name}_{k}", Q, False, ["body"] * rows, p, role="pauldron", side=side[0])
        pt.no_conform = True
        pt.bn_open = True
        pt.seat = False
        pt.follow = list(follow if follow is not None else hosts)
        out.append(pt)
    return out


def bracer(name: str, p: Any, side: str, hosts: Sequence[Part], f0: float = 0.22, f1: float = 0.93, clear: float = 0.0065, flare: float = 0.003, rows: int = 12,
           cols: int = 28) -> Part:
    """A forearm guard as a closed tube over the sleeve, from f0 to f1 of the way from the elbow to the wrist, both rims rolled."""
    bvh = surf(hosts)
    E, H = J(side + "ForeArm"), J(side + "Hand")
    u = (H - E) / np.linalg.norm(H - E)
    n0 = np.array([0.0, 0.0, 1.0]) - u * u[2]
    n0 /= np.linalg.norm(n0)
    b = np.cross(u, n0)
    an = np.linspace(0.0, TAU, cols, endpoint=False)
    dirs = np.array([n0 * math.cos(q) + b * math.sin(q) for q in an])
    fs = np.linspace(f0, f1, rows)
    R = np.array([limb_ring(bvh, E + (H - E) * f, dirs, 0.042) for f in fs])
    R = np.minimum(R, np.median(R, axis=1, keepdims=True) * 1.35)
    R = grid_blur(R[..., None], True, 3)[..., 0]
    Q = np.zeros((rows, cols, 3))
    for i, f in enumerate(fs):
        v = i / (rows - 1.0)
        o = clear + flare * abs(2.0 * v - 1.0) ** 3 + (0.0022 if i in (1, rows - 2) else 0.0) - (0.006 if i in (0, rows - 1) else 0.0)
        Q[i] = E + (H - E) * f + dirs * (R[i] + o)[:, None]
    pt = Part(name, Q, True, [side + "ForeArm"] * rows, p, role="armwear", side=side[0])
    pt.no_conform = True
    pt.bn_open = True
    pt.follow = list(hosts)
    return pt


def bore(b: Part, gap: float = 0.0028) -> Part:
    """The inside of a forearm guard, dull and dark: one looks into it at the wrist, and the lacquer's clear coat threw the sky back from in there."""
    P0 = np.asarray(b.P, float)
    d = P0 - P0.mean(1, keepdims=True)
    r = np.linalg.norm(d, axis=2, keepdims=True)
    Q = P0 - d * gap / np.maximum(r, 1e-6)
    Q[0], Q[-1] = P0[0], P0[-1]
    q = Part(b.name + "_bore", Q, True, list(b.group), P("bn_lac", 0.02, fabric="cloth.wool.fulled"), role=b.role, side=b.side)
    q.no_conform, q.bn_open, q.seat = True, True, False
    q.follow = b.follow
    q.twin = (b, np.arange(P0.shape[0]), np.arange(P0.shape[1]))
    paint(q, dark)
    return q


def lacquer(col: Any = "bn_lac", rough: float = 0.17, under: Any = "bn_lac_red", wear: float = 0.5, seed: int = 21) -> Callable[[Strip], None]:
    """Black lacquer over red, as the old work is: the gloss even, the red coming through where a hand or a strap has rubbed."""
    def fn(s: Strip) -> None:
        s.put(np.ones_like(s.h), col, rough=rough, metal=0.0, weave=0.0)
        n = s.fbm(seed, 9, 7, 4)
        s.put(np.clip((n - 0.60) * 6.0, 0.0, 1.0) * wear * 0.5, under, rough=rough + 0.10, weave=0.0)
        s.rgh += (0.05 * (s.fbm(seed + 3, 14, 11, 3) - 0.5)).astype(np.float32)
    return fn


def lamellae(cw: float = 0.015, rh: float = 0.030, face: Any = "bn_lac", rough: float = 0.18, lace: Any = "bn_silk_hi", metal: float = 0.0, under: Any = "bn_lac_red",
             rows: Optional[int] = None, edge: Any = None, seed: int = 31) -> Callable[[Strip], None]:
    """Tibetan lamellar: narrow upright plates with round heads, each over the next one round, laced in rows (`rows`: that many, or as
    many as `rh` fits). `edge`: a hairline of that colour along each head."""
    def fn(s: Strip) -> None:
        nr = rows or max(1, int(round(s.L / rh)))
        n = max(4, int(round(float(s.circ.mean()) / cw)))
        cx = (s.u * n) % 1.0
        ry = (s.v * nr) % 1.0
        idx = np.floor(s.u * n) + 57.0 * np.floor(s.v * nr)
        rnd = np.modf(np.abs(np.sin(idx * 12.9898) * 43758.5453))[0].astype(np.float32)
        w, h = s.circ / n, s.L / nr
        # a plate: rounded across, stepping down onto its neighbour, its head (the lower edge here) round
        hx = np.clip(np.sin(np.clip(cx * 1.06, 0, 1) * math.pi), 0.0, 1.0) ** 0.6
        xx, yy = (cx - 0.5) * w, (1.0 - ry) * h
        rr = 0.5 * w
        head = np.where(yy < rr, np.hypot(xx, rr - yy) - 0.98 * rr, np.abs(xx) - 0.98 * rr)
        on = s.aa(head)
        s.put(np.ones_like(s.h), under, rough=0.6, metal=0.0, weave=0.0)
        s.put(np.ones_like(s.h), tint=0.28, ao=0.55)
        s.put(on, face, rough=rough, metal=metal, weave=0.0)
        s.alb *= (1.0 + on * (0.55 * rnd - 0.20))[..., None].astype(np.float32)
        s.h += (on * (0.0010 + 0.0012 * hx + 0.0016 * cx + 0.0014 * ry)).astype(np.float32)
        s.put(on * np.clip(1.0 - ry / 0.22, 0, 1), tint=0.35, ao=0.5)              # under the row above
        if edge is not None:
            s.put(s.aa(np.abs(head + 0.0012) - 0.0006) * (yy < 1.4 * rr), edge, rough=0.34, metal=0.85, weave=0.0, h=0.0003)
        for y0 in (0.30, 0.46):                                                    # the lacing
            d = np.maximum(np.abs(xx) - 0.24 * w, np.abs(ry - y0) * h - 0.0013)
            s.put(s.aa(d), lace, rough=0.7, metal=0.0, h=0.0008, weave=0.0)
    return fn


def scales(cw: float = 0.022, rh: float = 0.017, face: Any = "bn_lac", rough: float = 0.16, under: Any = "bn_lac_red", rim: Any = "bn_lac_hi", metal: float = 0.0,
           gilt: Any = None, line: Any = None, seed: int = 37, at: Optional[Callable[[Strip], Tuple[np.ndarray, np.ndarray]]] = None) -> Callable[[Strip], None]:
    """Lacquered scales: rows of tongues, each covering the join of two under it, the lacquer thick on the face and rubbed on the lip.
    `line`: a hairline of that colour round every lip, half worn off. `gilt`: a few of them have been mended or paid for, and shine.
    `at`: how far round and how far down (metres) each pixel is, for a piece whose upper edge goes up and down: the rows then lie level
    and every scale has one size, where the strip's own rows would be squeezed under the arm and stretched on the breast."""
    def fn(s: Strip) -> None:
        if at is None:
            nr = max(2, int(round(s.L / rh)))
            n = max(4, int(round(float(s.circ.mean()) / cw)))
            w, h = s.circ / n, s.L / nr
            U, V = s.u * n, s.v * nr
        else:
            X, Y = at(s)
            w, h = cw, rh
            U, V = X / cw, Y / rh
        best = np.zeros_like(s.h)
        alb_t, h_t = np.zeros_like(s.h), np.zeros_like(s.h) - 0.001
        lip = np.zeros_like(s.h)
        gm = np.zeros_like(s.h)
        for back in (0, 1, 2):                                   # the rows that reach this pixel, the lowest first, the top one last
            r = np.floor(V) - back
            y = (V - r) * h                                      # metres below that row's head
            sh = 0.5 * (r % 2.0)
            cx = (U + sh) % 1.0
            xx = (cx - 0.5) * w
            ln = 1.95 * h
            d = np.where(y > ln - 0.5 * w, np.hypot(xx, y - (ln - 0.5 * w)) - 0.5 * w, np.abs(xx) - 0.5 * w)
            on = s.aa(d) * (r >= -1)
            idx = np.floor(U + sh) + 71.0 * r
            rnd = np.modf(np.abs(np.sin(idx * 12.9898 + 4.1) * 43758.5453))[0].astype(np.float32)
            hh = 0.0008 + 0.0028 * np.clip(y / ln, 0, 1) + 0.0024 * np.sqrt(np.clip(1.0 - (2.0 * xx / w) ** 2, 0, 1)) + (rnd - 0.5) * 0.10 * xx
            h_t = h_t * (1 - on) + hh * on
            alb_t = alb_t * (1 - on) + (0.70 + 0.75 * rnd) * on
            shade = np.clip((y - ln + 1.25 * h) / (0.8 * h), 0.0, 1.0)              # dark under the row above it
            best = best * (1 - on) + shade * on
            lp = s.aa(np.abs(d + 0.0011) - 0.0008) * (y > ln - 0.80 * w)
            lip = lip * (1 - on) + lp * on
            gm = gm * (1 - on) + lp * on * (rnd > 0.86)
        s.put(np.ones_like(s.h), face, rough=rough, metal=metal, weave=0.0)
        s.alb *= (alb_t * (0.30 + 0.70 * best))[..., None].astype(np.float32)
        s.ao *= (0.45 + 0.55 * best).astype(np.float32)
        s.put(np.clip(0.45 - best, 0, 1) * 0.6, under, rough=0.5, weave=0.0)
        s.put(lip * 0.75, rim, rough=rough + 0.08, metal=metal, weave=0.0)
        if line is not None:
            s.put(lip * smooth(0.40, 0.56, s.fbm(seed, 22, 9, 3)) * 0.9, line, rough=0.36, metal=0.85, weave=0.0)
        if gilt is not None:
            s.put(gm, gilt, rough=0.33, metal=0.85, weave=0.0)
        s.h += h_t.astype(np.float32)
    return fn


def splints(n: int = 9, face: Any = "bn_lac", rough: float = 0.17, lace: Any = "bn_silk_hi", line: Any = "bn_gilt_dk", metal: float = 0.0) -> Callable[[Strip], None]:
    """A bracer of long lacquered splints side by side, a rim at each end, laced across in three places."""
    def fn(s: Strip) -> None:
        cx = (s.u * n) % 1.0
        w = s.circ / n
        xx = (cx - 0.5) * w
        rnd = np.modf(np.abs(np.sin(np.floor(s.u * n) * 12.9898 + 2.3) * 43758.5453))[0].astype(np.float32)
        gap = s.aa(np.abs(np.abs(xx) - 0.5 * w) - 0.0011)
        s.put(np.ones_like(s.h), face, rough=rough, metal=metal, weave=0.0)
        s.alb *= (0.85 + 0.45 * rnd)[..., None]
        s.h += (0.0022 * np.sqrt(np.clip(1.0 - (2.0 * xx / w) ** 2, 0, 1)) ** 0.8).astype(np.float32)
        s.put(gap, "bn_lac_red", rough=0.7, metal=0.0, h=-0.0012, ao=0.4, weave=0.0)
        s.put(gap, tint=0.35)
        for k in (0.24, 0.50, 0.76):
            y = np.abs(s.v - k) * s.L
            on = s.aa(y - 0.0042)
            tw = 0.65 + 0.5 * (0.5 + 0.5 * np.sin(TAU * (s.u * s.circ + 0.6 * y) / 0.0042))
            s.put(on, lace, rough=0.62, metal=0.0, h=0.0012, weave=0.0)
            s.alb *= (1.0 + on * (tw - 1.0))[..., None].astype(np.float32)
            s.put(s.aa(np.abs(y - 0.0050) - 0.0008), tint=0.35, ao=0.6)
        for y in (s.y, s.yb):
            s.put(s.aa(y - 0.0100), "bn_lac_hi", rough=rough, h=0.0012, weave=0.0)
            if line is not None:
                s.put(s.aa(np.abs(y - 0.0118) - 0.0010), line, rough=0.34, metal=0.9, h=0.0006, weave=0.0)
    return fn


# ===============================================================================================================
# 7. THE ABBOT'S MASK: a full demon's face in black lacquer, bigger than the head behind it, shut-mouthed and still
# ===============================================================================================================
ONI_K = 1.20                                   # how much bigger than a man's its features are
ONI_UP = 0.014                                 # and how far its eyes stand over his (he looks out under the lids)
ONI_TOP, ONI_BOT = 0.098, -0.152               # its own height above and below its eyes, before ONI_K


def soft_max(a: np.ndarray, b: np.ndarray, k: float = 0.003) -> np.ndarray:
    return 0.5 * (a + b + np.sqrt((a - b) ** 2 + k * k)) - 0.5 * k


def bead(d: np.ndarray, p: float = 1.5) -> np.ndarray:
    """1 at d = 0, falling to 0 at d = 1 without an edge."""
    return np.clip(1.0 - d * d, 0.0, 1.0) ** p


def curl(x: np.ndarray, y: np.ndarray, pts: Sequence[Tuple[float, float]], w: Sequence[float], p: float = 1.1) -> np.ndarray:
    """A carved tongue of flame along a smooth line: `w` its half widths at equal steps along it (a thin root, full, a point). 0..1,
    the height going with the width."""
    P0 = np.array(pts, float)
    t = np.linspace(0, len(P0) - 1, 41)
    Q = np.concatenate([[2 * P0[0] - P0[1]], P0, [2 * P0[-1] - P0[-2]]])          # Catmull-Rom through the points
    k = np.clip(t.astype(int), 0, len(P0) - 2)
    f = (t - k)[:, None]
    a, b, c, d = Q[k], Q[k + 1], Q[k + 2], Q[k + 3]
    C = 0.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f ** 2 + (3 * b - a - 3 * c + d) * f ** 3)
    L = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))])
    L /= L[-1]
    e = np.linspace(0, 1, len(w))
    ws = np.interp(L, e, w)
    ws = 0.25 * np.concatenate([ws[:1], ws[:-1]]) + 0.5 * ws + 0.25 * np.concatenate([ws[1:], ws[-1:]])
    top = max(w)
    out = np.zeros(np.broadcast(x, y).shape)
    near = (x > C[:, 0].min() - top) & (x < C[:, 0].max() + top) & (y > C[:, 1].min() - top) & (y < C[:, 1].max() + top)
    if not near.any():
        return out
    xx, yy = np.broadcast_to(x, out.shape)[near], np.broadcast_to(y, out.shape)[near]
    best = np.zeros_like(xx)
    for i in range(len(C) - 1):
        bx, by = C[i + 1] - C[i]
        g = np.clip(((xx - C[i, 0]) * bx + (yy - C[i, 1]) * by) / max(bx * bx + by * by, 1e-12), 0.0, 1.0)
        dd = np.hypot(xx - C[i, 0] - g * bx, yy - C[i, 1] - g * by)
        ww = ws[i] + (ws[i + 1] - ws[i]) * g
        best = np.maximum(best, np.clip(1.0 - (dd / ww) ** 2, 0.0, 1.0) ** p * (ww / top) ** 0.8)
    out[near] = best
    return out


# the flames of the brows and of the beard (the figure's left half): points, half widths
ONI_BROWS = [([(0.0095, 0.0080), (0.026, 0.0215), (0.050, 0.0300), (0.074, 0.0330), (0.097, 0.0440), (0.113, 0.0660), (0.111, 0.0900)], (0.0074, 0.0118, 0.0132, 0.0124, 0.0106, 0.0072, 0.0012)),
             ([(0.047, 0.0300), (0.068, 0.0455), (0.083, 0.0660), (0.080, 0.0900)], (0.0060, 0.0098, 0.0084, 0.0012)),
             ([(0.022, 0.0205), (0.039, 0.0400), (0.051, 0.0610), (0.047, 0.0840)], (0.0060, 0.0090, 0.0074, 0.0012))]
ONI_BEARD = [([(0.000, -0.1180), (0.000, -0.1300), (0.000, -0.1400), (0.000, -0.1500)], (0.0090, 0.0100, 0.0070, 0.0012)),
             ([(0.012, -0.1130), (0.018, -0.1290), (0.030, -0.1375), (0.046, -0.1340)], (0.0030, 0.0082, 0.0072, 0.0012)),
             ([(0.030, -0.0990), (0.043, -0.1160), (0.062, -0.1240), (0.083, -0.1170)], (0.0024, 0.0092, 0.0084, 0.0012)),
             ([(0.052, -0.0780), (0.066, -0.0970), (0.088, -0.1040), (0.112, -0.0930)], (0.0020, 0.0098, 0.0092, 0.0012)),
             ([(0.071, -0.0540), (0.087, -0.0720), (0.111, -0.0765), (0.135, -0.0620)], (0.0018, 0.0098, 0.0094, 0.0012)),
             ([(0.086, -0.0250), (0.103, -0.0420), (0.127, -0.0445), (0.149, -0.0260)], (0.0018, 0.0096, 0.0090, 0.0012)),
             ([(0.095, 0.0040), (0.111, -0.0110), (0.133, -0.0095), (0.150, 0.0110)], (0.0016, 0.0088, 0.0080, 0.0012)),
             ([(0.097, 0.0280), (0.112, 0.0160), (0.130, 0.0235), (0.139, 0.0460)], (0.0014, 0.0074, 0.0066, 0.0012))]
ONI_TIPS = [(-0.150, 0.004), (-0.134, 0.046), (-0.117, 0.083), (-0.093, 0.112), (-0.062, 0.135), (-0.026, 0.149), (0.011, 0.150), (0.046, 0.139)]


def oni(x: np.ndarray, z: np.ndarray) -> Dict[str, np.ndarray]:
    """The face as a height over its shell (metres) and where each feature is, at (x, z): x round the face from its middle, + to the
    figure's left, z up from the eyes. It is asleep or it is waiting: the brows weigh on half-shut eyes, the corners of the mouth
    hang, the jaw is set. All the threat is in the size of it and in the things that grow from it."""
    q = np.abs(x)
    o: Dict[str, np.ndarray] = {}
    G = lambda cx, cz, rx, rz: np.exp(-(((q - cx) / rx) ** 2 + ((z - cz) / rz) ** 2))
    # the masses: forehead, temples hollow, cheekbones, muzzle, jaw
    H = 0.012 * np.exp(-((q / 0.060) ** 2 + ((z - 0.066) / 0.034) ** 2)) - 0.005 * G(0.102, 0.018, 0.020, 0.030)
    H = H + 0.012 * G(0.076, -0.036, 0.034, 0.026) + 0.0165 * bead(oval(q, z, 0.0745, -0.0310, 0.0370, 0.0205, 0.42), 1.0) + 0.013 * np.exp(-((q / 0.050) ** 2 + ((z + 0.088) / 0.034) ** 2)) + 0.007 * G(0.070, -0.094, 0.026, 0.026)
    # the sockets, and in each a half-shut eye: `ex` along the lids (rising outward), `ey` across them
    tl = 0.27
    dx, dz = q - 0.0475, z + 0.0035
    ex, ey = dx * math.cos(tl) + dz * math.sin(tl), -dx * math.sin(tl) + dz * math.cos(tl)
    H = H - 0.0145 * np.exp(-((ex / 0.036) ** 2 + ((ey - 0.007) / 0.0175) ** 2) ** 1.5)
    f = np.clip(1.0 - (ex / 0.0300) ** 2, 0.0, 1.0)
    up, lo = 0.0034 * f - 0.0004, -0.0112 * f ** 0.85
    # a lid is a fold of the face round the ball; the upper one is heavy
    H = H + 0.0105 * bead((ey - up - 0.0078) / 0.0098, 1.2) * np.clip(1.12 - (ex / 0.036) ** 2, 0, 1) ** 0.8
    H = H + 0.0055 * bead((ey - lo + 0.0042) / 0.0062, 1.2) * np.clip(1.10 - (ex / 0.034) ** 2, 0, 1) ** 0.8
    H = H + 0.0040 * bead((ey - lo + 0.0150) / 0.0060, 1.2) * np.clip(1.0 - (ex / 0.032) ** 2, 0, 1)           # the pouch under it
    ins = np.minimum(np.minimum(up - ey, ey - lo), 0.030 - np.abs(ex))                                        # metres inside the opening
    m = smooth(-0.0006, 0.0010, ins)
    ball = -0.0065 + 0.0075 * np.clip(1.0 - (ex / 0.031) ** 2 - ((ey + 0.003) / 0.017) ** 2, 0.0, 1.0)
    H = H * (1.0 - m) + ball * m
    o["eye"] = m
    o["pupil"] = 1.0 - smooth(0.0066, 0.0074, np.hypot(ex + 0.0035, ey + 0.0035))
    o["rim"] = smooth(0.0022, 0.0004, ins) * m
    # the knot of the frown: two folds that rise out of the nose
    for a, h, w in ((0.0055, 0.0060, 0.0050), (0.0165, 0.0038, 0.0046)):
        H = H + h * bead((q - a - 0.16 * np.clip(z - 0.018, 0.0, 1.0)) / w, 1.2) * smooth(0.006, 0.020, z) * (1.0 - smooth(0.040, 0.066, z))
    # the brows: bars of flame, low over the eyes at the nose
    br = np.zeros_like(x)
    for pts, w in ONI_BROWS:
        br = np.maximum(br, curl(q, z, pts, w))
    H = soft_max(H, 0.40 * H + 0.0245 * br, 0.002)
    o["brow"] = br
    # the nose: a short bridge with two wrinkles, a broad ball, wings, dark nostrils
    w = np.interp(z, [-0.052, -0.034, -0.012, 0.012], [0.0190, 0.0165, 0.0125, 0.0110])
    hn = np.interp(z, [-0.060, -0.050, -0.040, -0.020, 0.002, 0.020], [0.014, 0.026, 0.0305, 0.0240, 0.0160, 0.0070])
    nz = bead(q / (1.55 * w), 1.1) * hn * smooth(-0.066, -0.050, z) * (1.0 - smooth(0.010, 0.032, z))
    nz = soft_max(nz, 0.0345 * bead(oval(q, z, 0.0, -0.0430, 0.0230, 0.0190), 0.9), 0.003)
    nz = soft_max(nz, 0.0245 * bead(oval(q, z, 0.0235, -0.0480, 0.0175, 0.0145, -0.25), 0.9), 0.003)
    H = soft_max(H, nz, 0.003)
    for k in (0.003, -0.009):
        H = H + 0.0022 * bead((z - k + 0.22 * q) / 0.0045, 1.2) * bead(q / 0.019, 1.0)
    nos = 1.0 - smooth(0.70, 1.10, oval(q, z, 0.0130, -0.0580, 0.0086, 0.0048, 0.35))
    H = H - 0.0115 * nos
    o["nostril"] = nos
    # the cheek ends in a fold that runs from the nose's wing round the corner of the mouth to the jaw
    fold = [(0.0300, -0.0290), (0.0390, -0.0370), (0.0500, -0.0480), (0.0595, -0.0650), (0.0640, -0.0850), (0.0610, -0.1040), (0.0520, -0.1170)]
    d = poly(q, z, fold)
    side = np.interp(z, [p[1] for p in fold[::-1]], [p[0] for p in fold[::-1]]) - q                            # > 0 toward the mouth
    k = smooth(-0.112, -0.092, z) * (1.0 - smooth(-0.047, -0.033, z))                                          # it rises and dies away
    H = H + k * (0.0075 * np.exp(-(d / 0.0125) ** 2) * smooth(0.0050, -0.0060, side) - 0.0050 * np.exp(-((d - 0.0020) / 0.0062) ** 2) * smooth(-0.0040, 0.0040, side))
    o["fold"] = k * np.exp(-(d / 0.0026) ** 2) * (side > -0.001)
    # the mouth: wide, shut, its corners hanging; two hard lips with an edge to them, the line between them deep
    zm = -0.0830 - 0.0190 * (q / 0.050) ** 2.0
    lx = np.clip(1.0 - (q / 0.0535) ** 3, 0.0, 1.0)
    tu, tl_ = 0.0052 + 0.0062 * lx - 0.0022 * bead(q / 0.0070), 0.0050 + 0.0078 * lx
    a, b = (z - zm) / tu, (zm - z) / tl_
    lip = np.where(z > zm, np.clip(a, 0, 1), np.clip(b, 0, 1))
    prof = np.clip(np.sin(math.pi * np.clip(0.18 + 0.82 * (1.0 - lip) , 0, 1) ** 0.75), 0, 1) * (lip < 1.0)
    H = H + 0.0095 * prof * lx ** 0.5
    ln = np.maximum(np.abs(z - zm), 1.2 * np.clip(q - 0.0530, 0, 1))
    H = H - 0.0095 * np.exp(-(ln / 0.0023) ** 2)
    o["line"] = np.exp(-(ln / 0.0017) ** 2)
    o["lip"] = np.clip(prof * 3.0, 0, 1) * (lx > 0.05)
    H = H - 0.0050 * bead(oval(q, z, 0.0, -0.1055, 0.0230, 0.0050), 1.2)                                       # the dip under the lip
    # the chin, split, and the beard: flames that start at the jaw and curl out past its edge
    H = soft_max(H, 0.0235 * bead(oval(q, z, 0.0, -0.1185, 0.0270, 0.0150), 0.9), 0.003) - 0.0035 * np.exp(-(q / 0.0032) ** 2) * smooth(-0.106, -0.114, z)
    fl = np.zeros_like(x)
    for pts, w in ONI_BEARD:
        fl = np.maximum(fl, curl(q, z, pts, w))
    H = soft_max(H, 0.60 * H + 0.0175 * fl, 0.002)
    o["flame"] = fl
    o["H"] = H
    return o


def cracks() -> List[List[Tuple[float, float]]]:
    """Where it broke and was mended with gilt: eight lines from two blows, one over the figure's right brow and one on the left jaw
    (never from one centre: that would be a wheel with crooked spokes), and a ninth line that iron staples hold."""
    a, b = (-0.055, 0.052), (0.071, -0.071)
    return [
        [a, (-0.046, 0.066), (-0.050, 0.080), (-0.041, 0.104)],
        [a, (-0.076, 0.058), (-0.090, 0.050), (-0.114, 0.062), (-0.150, 0.056)],
        [a, (-0.060, 0.033), (-0.083, 0.016), (-0.086, -0.012), (-0.112, -0.026), (-0.135, -0.022), (-0.180, -0.034)],
        [a, (-0.031, 0.037), (-0.016, 0.019), (-0.009, 0.003), (0.004, -0.012), (0.012, -0.031)],
        [b, (0.054, -0.062), (0.043, -0.046), (0.026, -0.038), (0.012, -0.031)],
        [b, (0.079, -0.049), (0.072, -0.027), (0.085, -0.007), (0.109, 0.004), (0.118, 0.021), (0.170, 0.027)],
        [b, (0.093, -0.083), (0.108, -0.079), (0.127, -0.093), (0.160, -0.090)],
        [b, (0.066, -0.091), (0.049, -0.104), (0.046, -0.119), (0.034, -0.131), (0.036, -0.156)],
        [(-0.070, -0.052), (-0.064, -0.074), (-0.072, -0.093), (-0.063, -0.112), (-0.069, -0.146)],
    ]


def oni_mask(name: str, p: Any, p_in: Any, sk: hg.Skull, cols: int = 97, rows: int = 85) -> List[Part]:
    """The mask and its lining. Its shell is an ellipse in plan, wider than the head and well before it; the border is the flames'
    own, a tooth for each tip."""
    K, up = ONI_K, ONI_UP
    plan = lambda z: (interp(z, [(0.14, 0.116), (0.07, 0.132), (0.0, 0.140), (-0.06, 0.140), (-0.11, 0.128), (-0.17, 0.104)]),
                      interp(z, [(0.14, 0.137), (0.07, 0.149), (0.0, 0.152), (-0.06, 0.153), (-0.11, 0.150), (-0.17, 0.143)]))

    def even(z: float) -> float:
        return K * interp((z - up) / K, [(0.098, 0.108), (0.046, 0.128), (0.0, 0.137), (-0.045, 0.134), (-0.085, 0.113), (-0.117, 0.076), (-0.136, 0.046), (-0.152, 0.018)])

    def reach(z: float) -> float:
        q = (z - up) / K
        if q >= ONI_TIPS[-1][0]:
            return K * interp(q, [(0.098, 0.117), (0.060, 0.121), (0.0475, 0.124), (0.046, 0.141)])
        for (z0, r0), (z1, r1) in zip(ONI_TIPS[:-1], ONI_TIPS[1:]):
            if q <= z1:
                t = min(1.0, max(0.0, (q - z0) / (z1 - z0)))
                notch = r0 + 0.35 * (r1 - r0) - 0.010          # above a tip the border drops back to the root of the next flame
                return K * (notch + (r1 + 0.002 - notch) * t ** 1.3 if t > 0.08 else r0 + 0.002 + (notch - r0 - 0.002) * t / 0.08)
        return K * 0.018

    f = Face(sk, K * ONI_TOP + up, K * ONI_BOT + up, plan, reach, cols, rows, even=even, dense=0.20)
    # the grid takes the mean height round each of its points, so a narrow ridge does not fall between two columns
    dS, dZ = np.gradient(f.S, axis=1), np.gradient(f.Z, axis=0)
    H = np.zeros_like(f.S)
    off = (-0.33, 0.0, 0.33)
    for a in off:
        for b in off:
            H += K * oni((f.S + a * dS) / K, (f.Z + b * dZ - up) / K)["H"] / 9.0
    edge = np.minimum(np.minimum(np.arange(cols), np.arange(cols)[::-1])[None, :] / 2.0, np.minimum(np.arange(rows), np.arange(rows)[::-1])[:, None] / 2.0)
    pt = f.part(name, p, H * np.clip(edge, 0.3, 1.0), lip=0.016, chin=True)

    def fn(s: Strip) -> None:
        sx, sz = f.on(s)
        x, z = sx / K, (sz - up) / K
        m = oni(x, z)
        HH = (K * m["H"]).astype(np.float32)
        one = np.ones_like(s.h)
        s.put(one, "bn_lac", rough=0.14, metal=0.0, weave=0.0)
        s.h[:] = 0.0
        s.threads = 0.0
        f.shade(s, HH)
        # ridges and hollows, at the size of a finger
        blur = HH
        for ax, px in ((0, s.py), (1, float(s.pu.mean()))):
            k = max(3, int(0.0070 / px))
            c = np.cumsum(np.pad(blur, [(k, k) if a == ax else (0, 0) for a in (0, 1)], mode="edge"), axis=ax)
            n = blur.shape[ax]
            blur = (np.take(c, np.arange(2 * k - 1, 2 * k - 1 + n), ax) - np.take(c, np.arange(0, n), ax)) / (2 * k - 1)
        cav = HH - blur
        hi, lo = smooth(0.0010, 0.0042, cav), smooth(0.0002, 0.0075, -cav)
        n = s.fbm(71, 9, 8, 4)
        # old lacquer, polished by hands on what stands out: the red under it comes through there, dust lies dull in the hollows
        s.put(hi * smooth(0.46, 0.66, n) * 0.85, "bn_lac_red", rough=0.22, weave=0.0)
        s.put(lo, "#0d0b0e", rough=0.34, weave=0.0, ao=0.45)
        s.rgh += (0.05 * (s.fbm(75, 8, 7, 2) - 0.5)).astype(np.float32)
        s.put(m["fold"] * 0.7, "#0a080b", rough=0.55, weave=0.0, ao=0.6)
        # the eyes: gilt, dirty, half under the lids, a hole in each to see by
        s.put(m["eye"], "bn_gilt", rough=0.36, metal=0.92, weave=0.0)
        s.put(m["eye"] * smooth(0.35, 0.75, s.fbm(77, 30, 26, 3)) * 0.55, "#4a3616", rough=0.55, metal=0.6, weave=0.0)
        s.put(m["rim"], "#0b080a", rough=0.6, metal=0.0, weave=0.0, ao=0.45)
        s.put(m["eye"] * m["pupil"], "#040304", rough=0.9, metal=0.0, weave=0.0, ao=0.3)
        s.put(np.maximum(m["nostril"], m["line"]), "#060407", rough=0.80, metal=0.0, weave=0.0, ao=0.35)
        # the mends: a hairline of gilt, a little proud, with a dark seam each side
        wx, wz = (s.fbm(81, 40, 36, 2) - 0.5) * 0.0060, (s.fbm(82, 40, 36, 2) - 0.5) * 0.0060
        keep = 1.0 - np.maximum(m["eye"], m["nostril"])
        for i, line in enumerate(cracks()):
            d = poly(x + wx, z + wz, line)
            w = 0.00060 + 0.00050 * s.fbm(90 + i, 26, 24, 2)
            s.put(s.aa(d - 2.4 * w) * keep, tint=0.55, ao=0.8)
            if i < 8:
                s.put(s.aa(d - w) * keep, "bn_gilt", rough=0.24, metal=0.96, h=0.00045, weave=0.0)
            else:
                s.put(s.aa(d - 0.0008) * keep, "#050406", rough=0.7, weave=0.0, h=-0.0006)
                for t in np.linspace(0.12, 0.88, 5):                  # the ninth is not mended: five iron staples hold it
                    zz = line[0][1] + (line[-1][1] - line[0][1]) * t
                    xx = np.interp(-zz, [-v[1] for v in line], [v[0] for v in line])
                    st = np.maximum(np.abs(z - zz + 0.12 * (x - xx)) - 0.0010, np.abs(x - xx) - 0.0060)
                    s.put(s.aa(st), "bn_iron", rough=0.42, metal=1.0, h=0.0009, weave=0.0)
        # its border, turned back to the head, has no polish
        i, j = s.v * (rows - 1), s.u * (cols - 1)
        rim = np.minimum(np.minimum(i, rows - 1 - i), np.minimum(j, cols - 1 - j))
        s.put(np.clip(1.6 - rim, 0.0, 1.0), "#0d0b0e", rough=0.92, metal=0.0, weave=0.0, ao=0.5)

    paint(pt, fn)
    back = f.lining(name + "_lining", p_in, pt)
    paint(back, dark)
    return [pt, back]


def horn_stub(name: str, p: Any, at: np.ndarray, way: np.ndarray, bend: np.ndarray, length: float, r0: float, r1: float, rows: int = 9, n: int = 16) -> Part:
    """A short horn: a tapering tube that bends as it goes, its root sunk in the brow, closed at the end."""
    Q = np.zeros((rows + 1, n, 3))
    way = way / np.linalg.norm(way)
    for i in range(rows):
        t = i / (rows - 1.0)
        c = at + way * length * t + bend * length * t * t
        T = way + 2.0 * bend * t
        T /= np.linalg.norm(T)
        a = np.cross(T, np.array([1.0, 0.0, 0.0]))
        a /= np.linalg.norm(a)
        b = np.cross(T, a)
        r = r0 + (r1 - r0) * t ** 0.9
        for j in range(n):
            f = TAU * j / n
            Q[i, j] = c + (a * math.cos(f) + b * math.sin(f)) * r
    Q[rows] = Q[rows - 1].mean(0) + (Q[rows - 1] - Q[rows - 1].mean(0)) * 0.02 + (Q[rows - 1].mean(0) - Q[rows - 2].mean(0)) * 0.12
    pt = Part(name, Q[::-1], True, ["head"] * (rows + 1), p, rigid_joint="Head", role="headgear")
    pt.no_conform = True
    pt.seat = False
    return pt


# ===============================================================================================================
# 8. THE TIERS
# ===============================================================================================================
def wool(c: Any = "bn_wool", weave: float = 0.05) -> Dict[str, Any]:
    return P(c, weave, fabric="cloth.wool.fulled")


def felt(c: Any = "bn_wool") -> Dict[str, Any]:
    return P(c, 0.05, fabric="cloth.felt.boiled")


def silk(c: Any = "bn_silk") -> Dict[str, Any]:
    return P(c, 0.04, fabric="cloth.silk.shot")


def lac(c: Any = "bn_lac") -> Dict[str, Any]:
    return P(c, 0.02, fabric="armor.lamellar.urushi")


def iron(c: Any = "bn_iron") -> Dict[str, Any]:
    return P(c, 0.03, fabric="metal.iron")


def wide(p: Dict[str, Any], big: bool = False) -> Dict[str, Any]:
    """The same paint, given more of the piece's texture: a strip's share goes by its length, five times as much with a band on it,
    nine with a panel (the band and the panel have no size, the part's own painter draws)."""
    q = dict(p)
    if big:
        q["panels"] = [PN(0.0, 0.0001, "solid", p["base"], p["base"], 0.1)]
    else:
        q["bands"] = [B("top", 0.0, 0.0001, "solid", p["base"])]
    return q


def flat(rough: float, metal: Optional[float] = None, col: Any = None) -> Callable[[Strip], None]:
    """An even roughness (and colour) under whatever is painted next."""
    def fn(s: Strip) -> None:
        s.put(np.ones_like(s.h), col, rough=rough, metal=metal, weave=0.5)
    return fn


def still(k: float = 0.12) -> Callable[[Strip], None]:
    """The library cloth's own threads left out of the normal map but for `k`: at a narrow strip's few pixels they are glitter."""
    def fn(s: Strip) -> None:
        s.threads = k
    return fn


def fit(name: str, p: Any, hosts: Sequence[Part], path: Sequence[Tuple[float, float]], r: float, lift: float = 0.004, n: int = 40, joint: Optional[str] = None) -> Part:
    """A cord laid on the coat along (angle, height) points."""
    st = strip_on(name + "_way", path, 0.004, p, hosts, n=n, lift=lift + 0.5 * r, rows=3)
    c = st.P[1]
    k = 8
    Q = np.zeros((n, k, 3))
    for i in range(n):
        T = c[min(i + 1, n - 1)] - c[max(i - 1, 0)]
        T /= np.linalg.norm(T)
        a = np.cross(T, np.array([0.0, 0.0, 1.0]))
        a /= max(np.linalg.norm(a), 1e-6)
        b = np.cross(T, a)
        rr = r * (0.05 if i in (0, n - 1) else 1.0)
        Q[i] = c[i] + np.array([a * math.cos(TAU * j / k) + b * math.sin(TAU * j / k) for j in range(k)]) * rr
    pt = Part(name, Q, True, ["body"] * n, p, rigid_joint=joint, role="trinket")
    pt.no_conform = True
    pt.seat = False
    pt.follow = list(hosts)
    return pt


def in_sleeves(c: np.ndarray, f1: float = 0.80) -> np.ndarray:
    """The shoulder, the armpit and the upper arm as far down as `f1` of the way to the elbow: inside a sleeve whatever the arm does."""
    m = np.zeros(len(c), bool)
    for side in (L, R):
        a, e = core.J(side + "Arm"), core.J(side + "ForeArm")
        f = (c - a) @ (e - a) / float((e - a) @ (e - a))
        off = np.linalg.norm(c - a - f[:, None] * (e - a), axis=1)
        m |= (f > -0.20) & (f < f1) & (off < 0.120 * tall()) & (np.sign(c[:, 0]) == np.sign(a[0])) & (c[:, 2] < core.TOP - 0.02)
    return m


def under_robe(c: np.ndarray) -> np.ndarray:
    """The trunk and the root of the neck, under a robe that closes on the skin there, and the arms in its sleeves."""
    return in_sleeves(c) | (c[:, 2] > core.WAIST - 0.10) & (c[:, 2] < core.TOP - 0.002) & (np.abs(c[:, 0]) < abs(core.J("LeftArm")[0]) - 0.02)


def under_open(neck: np.ndarray, deep: float = 0.034, slope: float = 0.013) -> Callable[[np.ndarray], np.ndarray]:
    """The same under a robe with a bare neck in it: the skin goes on `deep` metres inside the robe's own neck edge (`neck`, its points). (Its end is a row of the body's
    triangles, a line of teeth: a head that turns and a back that bends bring up what lies a centimetre down.) On the slope to the shoulder, outside the
    neck's own column, only `slope`: the shoulder's turning brings it up through the robe there."""
    from scipy.spatial import cKDTree
    rim = np.array(neck, float)
    rim = np.concatenate([rim + (np.roll(rim, -1, 0) - rim) * f for f in (0.0, 0.25, 0.5, 0.75)])
    o = spine_at(core.TOP)

    def fn(c: np.ndarray) -> np.ndarray:
        d, k = cKDTree(rim).query(c)
        side = smooth(0.060, 0.080, np.hypot(c[:, 0] - o[0], c[:, 1] - o[1]) / tall()) * smooth(0.55, 0.80, np.abs(c[:, 0] - o[0]) / np.maximum(np.hypot(c[:, 0] - o[0], c[:, 1] - o[1]), 1e-6))
        in_ = (c[:, 2] > core.WAIST - 0.10) & (c[:, 2] < core.TOP + 0.02) & (np.abs(c[:, 0]) < abs(core.J("LeftArm")[0]) - 0.02)
        return in_sleeves(c) | in_ & (d > deep + (slope - deep) * side) & (c[:, 2] < rim[k, 2] + 0.004)
    return fn


def under_glove(f0: float) -> Callable[[np.ndarray], np.ndarray]:
    """The hands and the wrists, under gloves that start `f0` down the forearm."""
    def fn(c: np.ndarray) -> np.ndarray:
        m = np.zeros(len(c), bool)
        for side in (L, R):
            E, W = core.J(side + "ForeArm"), core.J(side + "Hand")
            d = (c - E) @ (W - E) / float((W - E) @ (W - E))
            m |= (d > f0 + 0.10) & (np.linalg.norm(c - W, axis=1) < 0.30) & (np.sign(c[:, 0]) == np.sign(W[0])) & (np.abs(c[:, 0]) > 0.6 * abs(W[0]))
        return m
    return fn


def under_hood(c: np.ndarray) -> np.ndarray:
    """The whole head and the neck, under a hood and a mask (or a scarf and a veil) that leave nothing bare."""
    return c[:, 2] > core.TOP - 0.07


def flesh_ring(c: np.ndarray, t: np.ndarray, x: np.ndarray, n: int, reach: float, fall: float, turns: int = 3) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """The arm's skin cut square to t near c: the middle of the flesh there (the joints lie near the back of a hand, not in its middle), n
    directions round it from x on, and the skin's distance in each (`fall` where nothing is met within `reach`)."""
    t = t / np.linalg.norm(t)
    x = x - t * float(x @ t)
    x /= np.linalg.norm(x)
    y = np.cross(t, x)
    D = np.array([x * math.cos(TAU * j / n) + y * math.sin(TAU * j / n) for j in range(n)])
    for k in range(turns + 1):
        far = reach * (1.35 if k < turns else 1.0)
        r = np.array([(lambda h: h if h is not None else fall)(core.BVH_A.ray_cast(c, d, maxd=far)) for d in D])
        if k < turns:
            c = c + 1.6 * (D * r[:, None]).mean(0)
    return c, D, r


_JOINTS: Dict[str, List[Dict[str, Any]]] = {}


def _base_joints() -> List[Dict[str, Any]]:
    """The body's joint nodes in the order its weights count them."""
    if core.BODY_ID not in _JOINTS:
        j, _ = glbio.read_glb(Path(core.BASE_GLB).read_bytes())
        _JOINTS[core.BODY_ID] = [j["nodes"][k] for k in j["skins"][0]["joints"]]
    return _JOINTS[core.BODY_ID]


def glove(gid: str, side: str, p: Any, p_fing: Any = None, f0: float = 0.60, off: float = 0.0019, ease: float = 0.0042, fingers: bool = True, end: float = 1.03,
          rows_arm: int = 5, n: int = 20, on: Optional[Part] = None) -> List[Part]:
    """A glove (or, without fingers, a wrap round the hand and the wrist) measured on the hand itself: one tube from `f0` down the forearm
    over the ball of the thumb to the knuckles, and a sheath a finger, each `off` clear of the skin and weighted as the skin under it is.
    `on`: a sleeve whose end it goes over.
    (The library's gloves run on the joints, which lie at the back of the hand: the palm and the root of the thumb stay outside them, and
    once the skin under a glove is hidden there is a hole.)"""
    W, E = core.J(side + "Hand"), core.J(side + "ForeArm")
    k1 = {f: core.J(f"{side}Hand{f}1") for f in ("Index", "Middle", "Ring", "Pinky")}
    K = np.mean(list(k1.values()), axis=0)
    across = k1["Index"] - k1["Pinky"]
    out: List[Part] = []
    arm = [E + (W - E) * f for f in np.linspace(f0, 0.97, rows_arm)]
    palm = [W + (K - W) * q for q in (0.14, 0.30, 0.46, 0.62, 0.78, 0.92, 1.03) if q <= end + 1e-6]
    pts = arm + palm
    R, C, DD = [], [], []
    for i, c in enumerate(pts):
        t = (W - E) if i < len(arm) - 1 else (K - W) if i > len(arm) else (W - E) / np.linalg.norm(W - E) + (K - W) / np.linalg.norm(K - W)
        cc, D, r = flesh_ring(c, t, across, n, 0.085, 0.030)
        R.append(r)
        C.append(cc)
        DD.append(D)
    R2 = np.array(R)
    R2 = np.maximum(R2, grid_blur(R2[..., None], True, 1)[..., 0]) + off
    w = np.array([1.0 - smooth(0.0, 1.0, i / max(1.0, len(arm) - 1.0)) for i in range(len(pts))])
    R2 += (ease - off) * w[:, None]
    if on is not None:
        bv = surf([on])
        for _ in range(2):
            for i in range(len(arm)):
                for k, d in enumerate(DD[i]):
                    t = bv.ray_cast(C[i] + d * 0.15, -d, maxd=0.15)
                    if t is not None:
                        R2[i, k] = max(R2[i, k], 0.15 - t + 0.0036)
            R2[:len(arm)] = np.maximum(R2[:len(arm)], grid_blur(R2[:len(arm), :, None], True, 1)[..., 0])
    if fingers:
        R2[-1] -= 0.0022                                             # its edge tucked between the fingers' roots
    Q = np.array(C)[:, None, :] + np.array(DD) * R2[..., None]
    pt = Part(f"{gid}_palm_{side[0]}", Q, True, ["helper-tights"] * len(Q), p, role="cuff", side=side[0])
    pt.rows_wrist = len(arm)
    out.append(pt)
    if fingers:
        joints = [nd.get("name", "").split(":")[-1] for nd in _base_joints()]
        for f, rb in (("Thumb", 0.0125), ("Index", 0.0106), ("Middle", 0.0108), ("Ring", 0.0102), ("Pinky", 0.0092)):
            p1, p2, p3 = (core.J(f"{side}Hand{f}{k}") for k in (1, 2, 3))
            mine = [i for i, nm in enumerate(joints) if nm.startswith(f"{side}Hand{f}")]
            V = core.CO[(np.isin(core.BASE_JJ, mine) * core.BASE_WW).sum(1) > 0.55]

            def middle(c: np.ndarray, t: np.ndarray, x: np.ndarray) -> np.ndarray:
                """The middle of the finger's own skin near the cut through c (its joints lie on its back, at places outside it)."""
                t = t / np.linalg.norm(t)
                x = x - t * float(x @ t)
                x /= np.linalg.norm(x)
                y = np.cross(t, x)
                q = V - c
                q = q[np.abs(q @ t) < 0.0055]
                if len(q) < 6:
                    return c
                return c + x * 0.5 * float((q @ x).min() + (q @ x).max()) + y * 0.5 * float((q @ y).min() + (q @ y).max())

            line = [p1 - (0.42 if f != "Thumb" else 0.15) * (p2 - p1), p1 + 0.10 * (p2 - p1), 0.5 * (p1 + p2), p2, 0.5 * (p2 + p3), p3]
            ref = across if f != "Thumb" else (K - W)
            rr, cc, dd = [], [], []
            for i, c in enumerate(line):
                t = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]
                c2, D, r = flesh_ring(middle(c, t, ref) if i > 1 else c, t, ref, 10, rb * 1.60, rb * 1.08, turns=1 if i > 1 else 3)
                cc.append(c2)
                dd.append(D)
                rr.append(r)
            t = p3 - p2
            t = t / np.linalg.norm(t)
            L = float(((V - cc[5]) @ t).max())
            for q in (0.36, 0.66, 0.88):
                c2, D, r = flesh_ring(middle(cc[5] + t * L * q, t, ref), t, ref, 10, rb * 1.45, rb * 0.8, turns=1)
                cc.append(c2)
                dd.append(D)
                rr.append(r)
            cc.append(cc[-1] + t * (L * 0.12 + off + 0.0004))
            dd.append(dd[-1])
            rr.append(np.full(10, 0.0022 - off))
            Rf = np.array(rr)
            Rf[:-1] = np.maximum(Rf[:-1], grid_blur(Rf[:-1][..., None], True, 1)[..., 0])
            q = Part(f"{gid}_finger_{side[0]}_{f}", np.array(cc)[:, None, :] + np.array(dd) * (Rf + off)[..., None], True, ["helper-tights"] * len(cc), p_fing or p,
                     role="cuff", side=side[0])
            out.append(q)
    for q in out:
        q.is_arm, q.no_conform, q.seat = True, True, False
        q.skin_w = side
    return out


def glove_pair(gid: str, p: Any, f0: float = 0.60, rough: float = 0.66, col: Any = None, seams: bool = True, **kw: Any) -> List[Part]:
    """A plain pair of gloves, sewn: three points on the back of the hand, a dark crease at each joint."""
    def palm(s: Strip) -> None:
        s.put(np.ones_like(s.h), col, rough=rough, metal=0.0, weave=0.5)
        v = s.v
        if seams:
            for k in (-1, 0, 1):
                d = np.abs(((s.u - 0.25 - 0.045 * k) + 0.5) % 1.0 - 0.5) * s.circ - 0.0010
                m = s.aa(np.maximum(d, (0.62 - v) * s.L)) * (v < 0.93)
                s.put(m, tint=0.62, h=0.0008)

    def fing(s: Strip) -> None:
        s.put(np.ones_like(s.h), col, rough=rough, metal=0.0, weave=0.5)
        for v0 in (0.40, 0.66):
            s.put(np.exp(-((s.v - v0) * s.L / 0.0016) ** 2) * 0.7, tint=0.55, h=-0.0005)

    out = []
    for side in (L, R):
        g = glove(gid, side, p, f0=f0, **kw)
        paint(g[0], palm)
        for q in g[1:]:
            paint(q, fing)
        out += g
    return out


# ---- the Abbot ------------------------------------------------------------------------------------------------
ABBOT = "bdt_m_bf11_abbot"
# where the outer robe's edge runs: from the right hip in front up over the left shoulder, down across the back and round under the sword
# arm to the hip again. It is worn off the right shoulder, as a chuba is to work and a monk's shawl always (angles from the back, + to
# his left; one whole turn)
_ABBOT_EDGE = lambda: [(1.32 * math.pi, core.WAIST + 0.020), (1.18 * math.pi, core.WAIST + 0.105), (1.02 * math.pi, core.CHEST - 0.030), (0.86 * math.pi, core.SHOULDER - 0.024),
                       (0.71 * math.pi, core.TOP - 0.092), (0.52 * math.pi, core.TOP - 0.080), (0.30 * math.pi, core.TOP - 0.084), (0.10 * math.pi, core.SHOULDER - 0.004),
                       (-0.08 * math.pi, core.CHEST + 0.030), (-0.25 * math.pi, core.CHEST - 0.040), (-0.42 * math.pi, core.CHEST - 0.105), (-0.55 * math.pi, core.WAIST + 0.090),
                       (-0.66 * math.pi, core.WAIST + 0.035)]


def _edge_z(path: Sequence[Tuple[float, float]], a: Any) -> np.ndarray:
    """The height of the outer robe's edge at each angle (it goes once round)."""
    q = sorted(path)
    A, Z = np.array([k[0] for k in q]), np.array([k[1] for k in q])
    a = np.asarray(a, float)
    a = A[0] + (a - A[0]) % TAU
    return np.interp(a, A, Z, right=0.5 * (Z[0] + Z[-1]))


def damask(s: Strip, m: np.ndarray, cell: float = 0.075, base: float = 0.46, up: float = 0.22, tint: float = 1.0) -> None:
    """The figure in the Abbot's silk, seen only when the light runs over it: the turned wheel, small, in staggered rows."""
    n = max(2, int(round(float(s.circ.mean()) / cell)))
    w = s.circ / n
    r = s.y / cell
    row = np.floor(r)
    x = ((s.u * n + 0.5 * (row % 2.0)) % 1.0 - 0.5) * w
    y = (r - row - 0.42) * cell
    d = wheel(x, y, 0.021)
    k = np.minimum(np.minimum(d["rim"], d["spokes"] - 0.0005), np.minimum(d["hub"], d["ninth"] - 0.0004))      # woven this small, a thread more to each spoke
    on = s.aa(k) * m
    s.put(m, rough=base)
    s.put(on, rough=base + up, h=-0.0003)
    s.put(on, tint=0.72 * tint)


def abbot_head() -> Dict[str, Any]:
    sk = hg.Skull()
    g = ABBOT + "_mask"
    # a hood of black wool over the whole head and down inside the robe's neck: no skin shows between the mask and the cloth
    cowl = face_wrap(f"{g}_cowl", wide(wool("bn_wool_dk")), sk, 0.090, 0.075, 0.030, core.TOP - 0.030, off=0.0085, loose=0.0050, chin=2.4, rows=18, rolls=5, roll=0.0028)
    face, lining = oni_mask(f"{g}_oni", wide(lac(), True), P("bn_lac", 0.02, fabric="cloth.wool.fulled"), sk)
    f: Face = face.face
    tb = turban(f"{g}_turban", sk, [wide(wool("bn_turban")), wide(wool("bn_turban_hi"))], n=9, height=0.182, lift=0.058, base=0.013, bulge=0.036, cross=1.05, back=0.062,
                thick=0.0085, crown=0.026, p_crown=wide(wool("bn_turban")), over=0.0024, seed=11, fine=3.2)

    def root(x: float, z: float) -> Tuple[np.ndarray, np.ndarray]:
        k = np.unravel_index(int(np.argmin((f.S - x * ONI_K) ** 2 + (f.Z - z * ONI_K - ONI_UP) ** 2)), f.S.shape)
        return face.P[k], f.N[k]

    # what grows out of it: two horns before the turban, the right one broken off short and capped with gilt; two old tusks, shut in the lips
    grown: List[Part] = []
    for x, length, r1 in ((0.0290, 0.112, 0.0030), (-0.0290, 0.050, 0.0125)):
        at, nn = root(x, 0.0640)
        sg = 1.0 if x > 0 else -1.0
        h = horn_stub(f"{g}_horn_{'L' if x > 0 else 'R'}", wide(lac()), at - nn * 0.016, nn * 0.95 + np.array([0.22 * sg, 0.0, 0.42]), np.array([0.02 * sg, 0.34, 0.62]), length, 0.0172, r1)
        paint(h, lacquer("bn_lac", 0.15, wear=0.7, seed=43), horn_rings)
        grown.append(h)
        if x < 0:
            a, b = h.P[1].mean(0), h.P[3].mean(0)
            ax = (a - b) / np.linalg.norm(a - b)
            cap = horn_stub(f"{g}_horn_cap", P("bn_gilt", 0.02, fabric="metal.gold"), a - ax * 0.0110, ax, np.zeros(3), 0.0140, 0.0146, 0.0138, rows=4)
            paint(cap, flat(0.32, 1.0, "bn_gilt"), worn(6, 0.5, "#6d4f22"))
            grown.append(cap)
    for sg in (1.0, -1.0):
        at, nn = root(0.0400 * sg, -0.0975)
        t = horn_stub(f"{g}_tusk_{'L' if sg > 0 else 'R'}", wide(P("bn_bone", 0.02, fabric="ceramic.mask.porcelain")), at - nn * 0.0155 + np.array([0.0, 0.0, 0.0015]), nn * 0.36 + np.array([0.20 * sg, 0.0, 0.92]),
                      np.array([0.20 * sg, 0.0, 0.0]) - nn * 0.10, 0.045, 0.0072, 0.0014, rows=8, n=12)
        paint(t, flat(0.38, 0.0, "bn_bone"), old_bone)
        grown.append(t)
    # the ninth spoke: an iron pin run through the turban aslant, from low on his right to high on his left
    c = sk.c(sk.f_brow) + np.array([0.0, -0.010, 0.150])
    ax = np.array([0.94, -0.06, 0.33])
    ax /= np.linalg.norm(ax)
    e1 = np.cross(ax, np.array([0.0, 1.0, 0.0]))
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(ax, e1)
    st = [(-0.232, 0.0004), (-0.231, 0.0125), (-0.218, 0.0132), (-0.216, 0.0066), (-0.150, 0.0060), (0.0, 0.0060), (0.150, 0.0056), (0.205, 0.0050), (0.250, 0.0003)]
    Q = np.array([[c + ax * t + (e1 * math.cos(TAU * (j + 0.5) / 4) + e2 * math.sin(TAU * (j + 0.5) / 4)) * r for j in range(4)] for t, r in st])
    Q = np.repeat(Q, 2, axis=1)                                      # square, as a wheel's spokes are: each edge twice, so it stays sharp
    pin = Part(f"{g}_ninth_spoke", Q, True, ["head"] * len(st), wide(iron()), rigid_joint="Head", role="headgear")
    pin.no_conform, pin.seat = True, False
    paint(pin, flat(0.36, 1.0, "bn_iron"), worn(5, 0.5, "#5a4a3c"))
    return hero(f"{g}", "the Shadow Abbot's Mask, Black Lacquer Mended with Gilt, under Nine Turns of Black and the Ninth Spoke", "head",
                [cowl, lining] + tb + [pin] + grown + [face], sig=True, covers_hair=True, covers_face=True, clearcoat=[0.95, 0.10], under=under_hood, gone=FACE)


def old_bone(s: Strip) -> None:
    """Stained in the grain and at the root, rubbed pale at the point."""
    n = s.fbm(61, 5, 3, 3)
    s.put(np.clip(1.0 - s.yb / 0.016, 0.0, 1.0) * 0.8, "#6b5433", rough=0.5, weave=0.0)
    s.put(smooth(0.50, 0.75, n) * 0.5, "#8d7448", rough=0.45, weave=0.0)
    g = np.sin(TAU * (s.u * 7.0 + 0.5 * n))
    s.h += (0.0002 * g).astype(np.float32)


def horn_rings(s: Strip) -> None:
    f = np.sin(TAU * s.y / 0.0085 + 1.2 * np.sin(TAU * s.u))
    s.h += (0.0009 * f * np.clip(s.yb / 0.05, 0.0, 1.0)).astype(np.float32)
    s.put(np.clip(-f - 0.3, 0, 1) * 0.6, tint=0.5, rough=0.5)


def abbot_body() -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    A = math.pi
    g = ABBOT
    ed = _ABBOT_EDGE()
    p_wool, p_silk, p_lac = wool("bn_wool"), silk("bn_silk"), lac()
    tr, slv = robe_top(f"{g}_robe", wide(p_wool), ease=0.021, sleeve={"L": "wide", "R": "tight"}, p_sleeve={"L": wide(p_wool), "R": wide(p_silk)}, f_end=0.93, cuff_ease=0.060)
    sl, sr = [q for q in slv if q.side == "L"][0], [q for q in slv if q.side == "R"][0]

    def robes(s: Strip) -> None:
        z = s.grid(tr.P[:, :, 2])
        d = z - _edge_z(ed, TAU * s.u)                              # > 0: the inner silk, on the bare side
        m = s.aa(-d, soft=0.004)
        s.put(m, "bn_silk", weave=0.35)
        damask(s, m)
        s.put(m * np.clip(1.0 - d / 0.05, 0.0, 1.0), tint=0.4, ao=0.5)

    paint(tr, drape(3, 13, 0.0030, 1.28, 0.62, start=0.5), robes)
    paint(sl, drape(5, 9, 0.0042, 1.35, 0.55, start=0.25), border(0.012, 0.024, "bn_wool_lt", rough=0.72, h=0.0012), border(0.0275, 0.0020, "bn_gilt_dk", rough=0.4, metal=0.8, h=0.0006))
    paint(sr, flat(0.54), drape(8, 6, 0.0032, 1.34, 0.56, start=0.30))
    inn = strip_on(f"{g}_robe_neck", crossed(-0.004, deep=-0.062)[1:-2], 0.030, wide(silk("bn_silk")), [tr], n=84, lift=0.0070, rows=7, heavy=2)
    paint(inn, flat(0.62, 0.0, "#2b2041"), furrows(14, 1.2, 0.0004, 1.12, 0.80))

    # the light armour, on the bare side only: a skin of lacquered scales from the breastbone round under the arm to the spine
    def s_top(a: float) -> float:
        hole = math.exp(-((a - 1.5 * A) / 0.52) ** 4)               # cut out for the arm
        return core.TOP - 0.052 - 0.020 * abs(math.cos(a)) ** 2 - 0.150 * hole

    def s_bot(a: float) -> float:
        e = float(_edge_z(ed, a))
        return min(max(core.WAIST - 0.004, e - 0.020), s_top(a) - 0.006)

    def rubbed(s: Strip) -> None:
        """Under the arm the sleeve has worn the lacquer dull, and the arm shades it. As bright as the rest it mirrored the sky there,
        past an arm that stands in the way: a white rag in the armpit."""
        side = smooth(0.24, 0.38, s.u) * (1.0 - 0.6 * smooth(0.70, 0.84, s.u))
        s.put(0.9 * side, rough=0.85, ao=0.45)

    cu = shell_on(f"{g}_scales", wide(p_lac, True), [tr], 0.80 * A, 2.14 * A, s_top, s_bot, rows=20, cols=58, clear=0.0075, edge=0.007, stiff=8)
    paint(cu, scales(0.0320, 0.0215, under="#1d0c10", gilt="bn_gilt", line="bn_gilt_dk", at=lambda q: ((0.80 + 1.34 * q.u) * A * 0.165, core.TOP - 0.040 - q.grid(cu.P[:, :, 2]))), rubbed, rim_line(0.0075, "bn_lac_hi", "bn_gilt_dk"))
    la = shoulder_lames(f"{g}_shoulder", wide(p_lac), R, [tr, cu, sr], n=6, t0=-0.088, t1=0.152, spread=(1.72, 1.34), clear=0.0125, step=0.0075, grow=0.016,
                        cols=26, follow=[tr, sr])
    for k, q in enumerate(la):
        paint(q, lamellae(0.0165, 0.05, rows=1, lace="bn_silk_hi", edge="bn_gilt_dk", seed=k), rim_line(0.0045, "bn_lac_hi", None, only="bottom"))
    la = la + [lining(q) for q in la]

    # below the waist one tube carries both robes: the outer's hem slants, the inner silk goes on to the floor
    sk = robe_skirt(f"{g}_skirt_tube", wide(p_silk, True), core.ANKLE - 0.034, cols=96, rows=21, ease=0.014, flare=(0.070, 0.085, 0.105), folds=24, fold=(0.002, 0.015),
                    kind="knife", hem=(3, 0.15))
    paint(sk, two_robes, grid_folds(1.35, 0.5), drape(17, 30, 0.0022, 1.20, 0.72, start=0.2))
    bt = long_boots(f"{g}_boots", felt("bn_lac_hi"), felt("bn_wool_dk"))
    trs = legs_under(g, wool("bn_wool_dk"), sk, bt, bag=0.008)

    # the great cloak hangs from under that fold: over the left shoulder, across the back, to the ribs under the sword arm
    host = surf([tr, cu, sl, sr, sk] + la)
    ck = back_sheet(f"{g}_cloak_sheet", wide(matt(), True), host, core.ANKLE + 0.012,          # (the matt black of a Shadow's scarf: no cloth in the order is blacker than his)
                    top=SLUNG, line=roll_line(ed, [tr, sl, cu]),
                    half=[(1.6, 0.17), (1.35, 0.205), (1.05, 0.285), (0.8, 0.335), (0.05, 0.410)], depth=[(1.6, 0.08), (1.3, 0.13), (1.0, 0.19), (0.6, 0.295), (0.05, 0.435)],
                    edge=[(1.6, 0.05), (1.3, 0.085), (1.0, 0.105), (0.6, 0.09), (0.05, 0.05)], cols=47, rows=36, folds=11.5, fold=(0.001, 0.024), clear=0.009,
                    gap=((0.0, 0.09), (0.75, 0.05), (1.05, 0.045), (1.20, 0.040), (1.29, 0.014), (1.60, 0.009)), calm=(0.20, 0.66, 1.24), uneven=5)
    paint(ck, flat(0.92), great_cloak(ck), grid_folds(1.34, 0.50), drape(19, 16, 0.0030, 1.17, 0.74, start=0.1))

    top_of = Part(ck.name + "_top", ck.P[:9], False, ["body"] * 9, ck.paint)
    # the robe's edge, let down and folded over on itself: a thick pleated swathe from the hip over the shoulder, all of it, and round under
    # the sword arm; the cloak comes out from under it
    nc = neck_cloth(f"{g}_robe_neckcloth", wide(wool("bn_turban")), [tr, sl, sr, inn, cu, top_of] + la, [tr], reach=0.050, rise=0.018, neck=0.008, seed=16, front=0.016, thick=0.0065)
    band = strip_on(f"{g}_robe_edge", ed, [0.066, 0.088, 0.112, 0.134, 0.154, 0.166, 0.158, 0.136, 0.112, 0.094, 0.082, 0.070, 0.060], wide(wool("bn_wool_lt")),
                    [tr, sl, cu, top_of, nc], n=120, lift=[0.0075, 0.0080, 0.0100, 0.0135, 0.0165, 0.0175, 0.0165, 0.0135, 0.0100, 0.0080, 0.0075, 0.0075, 0.0075], rows=17,
                    pleats=4.0, pleat=0.0085, heavy=3)
    band.follow = [tr, sl, cu]
    band.even_w, band.is_roll = 2, True
    paint(band, long_pleats(4.0), furrows(12, 2.5, 0.0008, 1.10, 0.85))
    sa = sash(f"{g}_robe_sash", wide(p_wool), [tr, cu, band], core.WAIST - 0.062, core.WAIST + 0.050, turns=3, depth=0.0085, clear=0.0085)
    paint(sa, flat(0.80, 0.0, "bn_wool_lt"), furrows(15, 10.0, 0.0018, 1.3, 0.55), border(0.050, 0.0030, "bn_silk_hi", rough=0.50))
    sa.follow = [tr]
    kn = knot(f"{g}_robe_knot", wide(wool("bn_wool_lt")), sa, 0.72 * A)
    tuck(ck, [band])
    sink([tr, sr], [band] + la)
    sink([sl], [band], depth=0.018, bare=False)                     # the arm turns under that fold, and its sleeve came out on the shoulder's cap
    sink([tr], [cu, ck_top(ck)])

    robe = hero(f"{g}_robe", "the Shadow Abbot's Robe off the Sword Shoulder, Lacquered Scales and one Lamellar Shoulder", "torso",
                [tr, sr, sl, sleeve_lining(sl, "bn_silk", rows=9), inn, cu, nc, band] + la + [sa, kn], clearcoat=[0.70, 0.22], anisotropy=[0.20, 1.0, 0.0], under=under_robe)
    skirt = hero(f"{g}_skirt", "the Shadow Abbot's Two Robes, Violet-Black Silk to the Floor", "legs", [sk] + trs, legged=True, feet_out=True, under=in_shoes(bt, True), anisotropy=[0.25, 1.0, 0.0])
    cloak = hero(f"{g}_cloak", "the Shadow Abbot's Great Cloak, the Turned Wheel Black on Black", "back", [ck], feet_out=True, over_robe=OVER_ROBE, over_arms=[0.038, 0.0], detail_layer=-1.0)

    gl = glove_pair(f"{g}_hands", P("bn_wool_dk", 0.04, fabric="leather.polished"), f0=0.60)
    br = bracer(f"{g}_bracer", wide(p_lac), R, [sr], f0=0.20, f1=0.96, clear=0.0075)
    paint(br, splints(9))
    hands = hero(f"{g}_hands", "the Shadow Abbot's Gloves and one Lacquered Bracer", "gloves", gl + [br, bore(br)], clearcoat=[0.85, 0.12], under=under_glove(0.60))
    feet = hero(f"{g}_boots", "the Shadow Abbot's Black Felt Boots", "feet", bt, under=in_shoes(bt))
    return [robe, skirt, cloak, hands, feet], {"torso": f"{g}_robe", "legs": f"{g}_skirt", "back": f"{g}_cloak", "gloves": f"{g}_hands", "feet": f"{g}_boots"}


def long_pleats(n: float, rough: float = 0.84) -> Callable[[Strip], None]:
    """The light on a band folded lengthwise: each fold bright on its crest, dark where it goes in under the next."""
    def fn(s: Strip) -> None:
        ph = (s.v * n) % 1.0
        s.put(np.ones_like(s.h), rough=rough)
        s.alb *= (0.62 + 0.62 * np.clip(np.sin(math.pi * np.clip(ph / 0.95, 0.0, 1.0)), 0.0, 1.0) ** 0.8)[..., None].astype(np.float32)
        dk = smooth(0.80, 0.98, ph) * (s.v < 1.0 - 0.5 / n)
        s.put(np.broadcast_to(dk, s.h.shape), tint=0.35, ao=0.45)
    return fn


def stitched_edge(line: Any = "bn_gilt_dk", at: float = 0.0065) -> Callable[[Strip], None]:
    """A faced border: a hairline along both its long edges, a row of small stitches inside each."""
    def fn(s: Strip) -> None:
        d = np.minimum(s.y, s.yb) - getattr(s.part, "wall", 0.0)
        s.put(s.aa(np.abs(d - at) - 0.0010), line, rough=0.36, metal=0.85, h=0.0006, weave=0.0)
        st = np.maximum(np.abs(d - at - 0.0055) - 0.0006, np.abs((s.u * s.circ / 0.0075) % 1.0 - 0.5) * 0.0075 - 0.0024)
        s.put(s.aa(st), "bn_silk_hi", rough=0.45, h=0.0004, weave=0.0)
        s.put(s.aa(d - 0.0022), tint=0.6)
    return fn


def rim_line(w: float, col: Any = "bn_lac_hi", line: Any = None, only: Optional[str] = None) -> Callable[[Strip], None]:
    """The binding round an open plate."""
    def fn(s: Strip) -> None:
        x = np.minimum(s.u, 1.0 - s.u) * s.circ
        d = (np.minimum(np.minimum(s.y, s.yb), x) if only is None else s.yb) - getattr(s.part, "wall", 0.0)
        s.put(s.aa(d - w), col, rough=0.22, metal=0.0, weave=0.0, h=0.0012)
        s.put(s.aa(np.abs(d - w) - 0.0007), tint=0.3)
        if line is not None:
            s.put(s.aa(np.abs(d - w + 0.0026) - 0.0008), line, rough=0.34, metal=0.9, h=0.0004, weave=0.0)
    return fn


def two_robes(s: Strip) -> None:
    """The Abbot's skirt. The outer robe is black wool, its hem slanting from the left shin up to the right knee, its front edge open from
    the right hip; under it the inner robe's silk goes to the floor. The eight threads follow the outer hem."""
    a = TAU * s.u
    hem = 0.265 - 0.115 * np.sin(a)                                 # low on his left, high on his right
    slit = (((s.u - 0.645) + 0.5) % 1.0 - 0.5) * s.circ
    half = 0.004 + 0.105 * np.clip(s.y / np.maximum(s.L, 1e-6), 0.0, 1.0) ** 1.3
    d_hem, d_slit = hem - s.yb, half - np.abs(slit)
    d = np.maximum(d_hem, d_slit)                                   # < 0 on the outer robe
    o = s.aa(d)
    s.put(1.0 - o, "bn_silk", weave=0.30)
    damask(s, 1.0 - o)
    s.put((1.0 - o) * np.clip(1.0 - d / 0.055, 0.0, 1.0), tint=0.38, ao=0.5)
    s.put(o, "bn_wool", rough=0.84, weave=0.8, h=0.0045)
    e = -d                                                          # metres in from the outer robe's edge
    s.put(s.aa(np.maximum(d, e - 0.034)), "bn_wool_lt", rough=0.58, weave=0.5, h=0.0008)
    s.put(s.aa(np.maximum(d, np.abs(e - 0.0055) - 0.0011)), "bn_gilt_dk", rough=0.36, metal=0.85, h=0.0006, weave=0.0)
    s.put(s.aa(np.abs(e - 0.035) - 0.0009) * o, tint=0.5)
    up = -d_hem
    for k in range(8):
        stitch(s, up, 0.052 + (7 - k) * 0.0165, k, s.aa(d_slit + 0.040) * o)
    # the inner hem: turned up, a hairline of gilt at the floor
    s.put(s.aa(np.abs(s.yb - 0.030) - 0.0012) * (1.0 - o), "bn_gilt_dk", rough=0.36, metal=0.85, h=0.0006, weave=0.0)
    s.put(s.aa(s.yb - 0.028) * (1.0 - o), "bn_silk_hi", rough=0.48, weave=0.3)


def great_cloak(pt: Part, zc: float = 1.004, r: float = 0.182) -> Callable[[Strip], None]:
    """The turned wheel in silk on matt wool, black on black, from one shoulder blade to the other and more; the ninth spoke, the sword that goes
    through it from below, in iron thread. Drawn on the cloth as it hangs, seen square from behind, so the rim is round and the spokes are straight
    whatever the folds do. A plain silk border round the sheet."""
    def fn(s: Strip) -> None:
        x, y = s.grid(pt.P[:, :, 0]), zc * core.WAIST / 1.117 - s.grid(pt.P[:, :, 2])
        near = s.grid(pt.P[:, :, 1])                                       # only the back's middle, not the edges that come forward
        d = wheel(x, y, r)
        k = np.minimum(np.minimum(d["rim"], d["spokes"]), np.minimum(d["hub"], d["petals"]))
        m = s.aa(k) * (near > 0.0)
        tw = 0.5 + 0.5 * np.sin(TAU * (x + y) / 0.0042)
        s.put(m, "#1e1a26", rough=0.62, weave=0.2, h=0.0011)
        s.alb *= (1.0 + m * (0.35 * tw - 0.05))[..., None].astype(np.float32)
        s.put(s.aa(np.abs(k) - 0.0009) * (near > 0.0), tint=0.35, h=-0.0004)
        s.put(s.aa(np.maximum(np.abs(np.hypot(x, y) - 0.90 * r) - 0.052 * r, -d["petals"])) * (near > 0.0) * 0.5, tint=0.55, h=-0.0004)
        s.put(s.aa(np.maximum(d["bead"], -d["petals"])) * (near > 0.0) * 0.45, "bn_silk_hi", rough=0.60, weave=0.1, h=0.0006)
        s.put(s.aa(np.minimum(np.abs(d["petals"]), np.maximum(d["eye"], d["hub"])) - 0.0008) * (near > 0.0), tint=0.42, h=-0.0004)
        s.put(s.aa(d["ninth"] - 0.0030) * (near > 0.0), tint=0.30, h=-0.0006)
        s.put(s.aa(d["ninth"]) * (near > 0.0), "bn_iron_dk", rough=0.62, metal=0.60, h=0.0014, weave=0.1)
        s.put(s.aa(d["ridge"]) * (near > 0.0), tint=1.7, h=0.0005)
        ex = np.minimum(np.minimum(s.u, 1.0 - s.u) * s.circ, s.yb)
        s.put(s.aa(np.maximum(ex - 0.026, 0.003 - ex)), "bn_wool_lt", rough=0.80, weave=0.3, h=0.0008)
        s.put(s.aa(np.abs(ex - 0.029) - 0.0010) * smooth(0.55, 0.20, s.yb), "bn_gilt_dk", rough=0.40, metal=0.85, h=0.0006, weave=0.0)
    return fn


def hero(gid: str, label: str, slot: str, parts: Sequence[Any], sig: bool = False, **kw: Any) -> Dict[str, Any]:
    """A leader's piece; the one signature piece at 2K."""
    if sig:
        old = gnat.TEX_NATIVE, gnat.TEX_ORM
        gnat.TEX_NATIVE, gnat.TEX_ORM = 2048, 1024
        try:
            ent = piece(gid, label, slot, parts, **kw)
        finally:
            gnat.TEX_NATIVE, gnat.TEX_ORM = old
        ent["signature"] = True
        return ent
    return piece(gid, label, slot, parts, **kw)


# ---- what the ranks share --------------------------------------------------------------------------------------
A = math.pi


def tall() -> float:
    """This body's shoulder height against the man's: the tables of heights in this file were drawn on him."""
    return float(core.SHOULDER) / 1.428


def broad() -> float:
    """And how wide a cloak is cut for it: half way between his width and the body's own (the hips are not narrower)."""
    return 0.5 + 0.5 * abs(float(J("LeftArm")[0])) / 0.190


def spans(q: float) -> float:
    """How far a cowl or a scarf reaches at angle q, against the man's: over her narrower shoulders one of his length lay on the arm's own joint, and its
    edge stood up in points when the arm hung down."""
    s = abs(float(J("LeftArm")[0])) / 0.190
    return tall() + (s - tall()) * math.sin(q) ** 2


def on_him(table: Sequence[Tuple[float, float]], k: float = 1.0) -> List[Tuple[float, float]]:
    return [(z * tall(), q * k) for z, q in table]


def robe(g: str, p: Any, p_col: Any, shirt: Any = "bn_raw", inner: Any = "bn_under", deep: float = 0.0, width: Any = (0.044, 0.046, 0.050, 0.046, 0.050, 0.048), mirror: bool = False,
         lift: float = 0.0062, over_end: Optional[Tuple[float, float]] = None, hood: float = 0.0, **kw: Any) -> Dict[str, Any]:
    """The robe every rank wears to the waist: body, sleeves and one crossed collar, right over left (`mirror`: the way the rest of the
    world closes a coat). `shirt`: raw undyed wool worn next to the skin, whatever the rank: a pale edge inside the collar, so the black
    has something to end against at the neck. `inner`: the colour of the robe under this one, which shows between them. `hood`: the collar stands that much further off the neck, for the cloth that goes down inside it.
    `neck` paints what shows in the opening on the body's own cloth, `edge` the shirt's line on the collar."""
    tr, slv = robe_top(f"{g}_robe", p, **kw)
    path = crossed(deep=deep, over_end=over_end)
    if mirror:
        path = [(-a, z) for a, z in path]
    near = abs(float(J("LeftArm")[0])) / 0.190                       # her collar as near to the neck as his, for the width of her shoulders
    col = lapels(f"{g}_robe_collar", p_col, [tr], path, width=width if near > 0.99 else tuple(q * 0.92 for q in width), lift=lift, neck=0.002 + hood,
                 within=None if near > 0.99 else 0.123 * near)
    parts = [tr] + slv + [col]
    over, under = split_path(path)
    return {"tr": tr, "slv": slv, "col": col, "parts": parts, "path": path, "neck": inner_robe(over, under, inner, rough=0.72, w=0.022),
            "edge": piping(shirt, first=not mirror) if shirt is not None else (lambda st: None)}


def piping(col: Any, w: float = 0.0075, first: bool = True) -> Callable[[Strip], None]:
    """A shirt's edge showing all along a collar's neck side: a rolled line of paler cloth, a dark one where the collar lies on it."""
    def fn(s: Strip) -> None:
        d = (s.y if first else s.yb) - getattr(s.part, "wall", 0.0) - w
        s.put(s.aa(np.maximum(d, -w - 0.004 - d)), col, rough=0.84, weave=0.6)
        s.put(s.aa(d + w + 0.004), tint=0.45, ao=0.6)
        s.h += (0.0012 * np.clip(1.0 - (2.0 * (d + 0.5 * w) / w) ** 2, 0.0, 1.0)).astype(np.float32)
        s.put(s.aa(np.abs(d - 0.0008) - 0.0009), tint=0.30, h=-0.0006, ao=0.6)
    return fn


def neck_cloth(name: str, p: Any, hosts: Sequence[Part], follow: Sequence[Part], reach: float = 0.062, rise: float = 0.030, neck: float = 0.006, seed: int = 343,
               turns: float = 2.0, thick: float = 0.0085, front: float = 0.0) -> Part:
    """A cloth wound round the neck over the collar. Whatever comes down from the head, a hood, a scarf, a veil, goes in behind it, so that nothing ends
    in the middle of a chest. `front`: how much lower it hangs there."""
    nc = mantle(name, p, hosts, lambda q: reach + 0.010 * math.cos(q) ** 2 + front * max(0.0, -math.cos(q)) ** 2, rows=int(4 + 4 * turns), cols=56, neck=neck, z_neck=core.TOP + rise,
                clear=lambda v: 0.0075 + thick * abs(math.sin(math.pi * (turns * v + 0.02))) ** 0.8, smoothing=3, follow=follow)
    nc.even_w = 2
    paint(nc, furrows(seed, 5.0, 0.0018, 1.36, 0.50, 1.1))
    return nc


# the cloak's cut on the man: half its width, how far behind the spine its middle stands, where its front edges are, what it keeps off the robe
CLOAK = {"half": [(1.60, 0.172), (1.35, 0.205), (1.05, 0.280), (0.80, 0.330), (0.05, 0.400)], "depth": [(1.60, 0.08), (1.30, 0.13), (1.00, 0.19), (0.60, 0.290), (0.05, 0.425)],
         "edge": [(1.60, 0.05), (1.30, 0.085), (1.00, 0.105), (0.60, 0.090), (0.05, 0.050)],
         "gap": [(0.0, 0.09), (0.75, 0.05), (1.05, 0.045), (1.20, 0.040), (1.29, 0.020), (1.60, 0.010)]}
# the line it hangs from: round the back of the neck, its corners half way to the shoulder's joint (nearer to that they go with the arm, and stand up like
# a pair of ears when it moves), or slung over the left shoulder and down the back to the ribs under the right arm: there a roll of cloth covers the line,
# and gives its height (roll_line)
BOTH = [(-1.0, -0.124, 0.0), (-0.5, -0.070, 0.0), (0.0, 0.0, 0.0), (0.5, 0.070, 0.0), (1.0, 0.124, 0.0)]
SLUNG = [(-1.0, -0.165, 0.1), (-0.62, -0.112, 0.1), (-0.25, -0.045, 0.1), (0.05, 0.015, 0.1), (0.32, 0.066, 0.1), (0.55, 0.106, 0.1), (1.0, 0.168, 0.1)]


def roll_line(path: Sequence[Tuple[float, float]], hosts: Sequence[Part], down: float = 0.008) -> Callable[[float], float]:
    """The height, at each x across the back, of the middle of the roll laid along `path` (strip_on): a sheet hung from there comes out from under
    the roll's lower edge, and its own upper edge is never seen."""
    bv = surf(hosts)
    t = np.linspace(0.0, 1.0, 160)
    k = np.linspace(0.0, 1.0, len(path))
    a = (np.interp(t, k, [q[0] for q in path]) + math.pi) % TAU - math.pi
    z = np.interp(t, k, [q[1] for q in path])
    on = np.abs(a) < 0.54 * math.pi
    x = np.array([math.sin(p) * outer(bv, q, p, 0.15) for p, q in zip(a[on], z[on])])
    o = np.argsort(x)
    x, z = x[o], z[on][o]
    for _ in range(8):
        z[1:-1] = 0.25 * z[:-2] + 0.5 * z[1:-1] + 0.25 * z[2:]
    return lambda q: float(np.interp(q, x, z)) - down


def cloak(name: str, p: Any, hosts: Sequence[Part], z_hem: Any, top: Sequence[Tuple[float, float, float]] = tuple(BOTH), cut: Optional[Dict[str, Any]] = None, **kw: Any) -> Part:
    """A sheet down the back on this body, cut as CLOAK unless `cut` changes a table. (`line`: see back_sheet.)"""
    c, b = dict(CLOAK, **(cut or {})), broad()
    a: Dict[str, Any] = dict(cols=45, rows=32, folds=11.0, fold=(0.001, 0.022), clear=0.009)
    a.update(kw)
    if a.get("calm"):
        a["calm"] = (a["calm"][0] * b, a["calm"][1] * tall(), a["calm"][2] * tall())
    return back_sheet(name, p, surf(hosts), z_hem, [(s, x * b, d * tall()) for s, x, d in top], half=on_him(c["half"], b), depth=on_him(c["depth"], b),
                      edge=on_him(c["edge"], b), gap=on_him(c["gap"]), **a)


def swathe(name: str, p: Any, on: Sequence[Part], sheet: Optional[Part], path: Sequence[Tuple[float, float]], k: float = 1.0, pleats: float = 4.0, pleat: float = 0.0085,
           n: int = 120, rows: int = 17, high: float = 1.0) -> Part:
    """The edge of a cloth worn off one shoulder, let down and folded over on itself: a thick pleated roll from the hip up over the shoulder, all of it,
    down across the back and round under the other arm. The sheet comes out from under it. `k`: its width against the Abbot's."""
    hosts = list(on)
    if sheet is not None:
        hosts.append(sheet_top(sheet))
    w = [0.066, 0.088, 0.112, 0.134, 0.154, 0.166, 0.158, 0.136, 0.112, 0.094, 0.082, 0.070, 0.060]
    l = [0.0075, 0.0075, 0.0085, 0.0105, 0.0125, 0.0135, 0.0125, 0.0105, 0.0085, 0.0075, 0.0075, 0.0075, 0.0075]
    st = strip_on(name, path, [q * k for q in w], p, hosts, n=n, lift=[q * high for q in l], rows=rows, pleats=pleats, pleat=pleat, heavy=3)
    st.follow = list(on)
    st.even_w, st.is_roll = 2, True
    return st


def slab(name: str, p: Any, at: np.ndarray, out: np.ndarray, up: np.ndarray, w: float, h: float, d: float, joint: Optional[str]) -> Part:
    """A small flat block, its broad face to `out`: a tally, a tablet, a buckle's bar."""
    out = np.asarray(out, float) / np.linalg.norm(out)
    up = np.asarray(up, float) - out * float(np.asarray(up, float) @ out)
    up /= np.linalg.norm(up)
    side = np.cross(up, out)
    q = [(-0.5, -0.36), (-0.40, -0.5), (0.0, -0.5), (0.40, -0.5), (0.5, -0.36), (0.5, 0.36), (0.40, 0.5), (0.0, 0.5), (-0.40, 0.5), (-0.5, 0.36)]
    rows = [(0.5, 0.04), (0.5, 0.90), (0.47, 1.0), (0.16, 1.0), (-0.16, 1.0), (-0.47, 1.0), (-0.5, 0.90), (-0.5, 0.04)]
    Q = np.array([[at + up * (h * z) + side * (w * x * k) + out * (d * y * k) for x, y in q] for z, k in rows])
    pt = Part(name, Q, True, ["body"] * len(rows), p, rigid_joint=joint, role="trinket")
    pt.no_conform, pt.seat = True, False
    return pt


def plaque(name: str, p: Any, at: np.ndarray, out: np.ndarray, r: float, thick: float = 0.006, joint: Optional[str] = "Hips", n: int = 32) -> Part:
    """A round plate standing on the cloth. `xy`: each point's place on its face as one looks at it (metres, + right, + down), for the painter."""
    out = np.asarray(out, float) / np.linalg.norm(out)
    up = np.array([0.0, 0.0, 1.0]) - out * out[2]
    up /= np.linalg.norm(up)
    side = np.cross(up, out)
    prof = [(0.96, -0.6), (1.0, 0.2), (0.985, 0.85), (0.93, 1.0), (0.70, 1.0), (0.45, 1.0), (0.22, 1.0), (0.02, 1.0)]
    an = np.linspace(0.0, TAU, n, endpoint=False)
    x, y = np.array([[r * k * math.sin(a) for a in an] for k, _ in prof]), np.array([[r * k * math.cos(a) for a in an] for k, _ in prof])
    Q = at + side * x[..., None] - up * y[..., None] + out * (np.array([h for _, h in prof]) * thick)[:, None, None]
    pt = Part(name, Q, True, ["body"] * len(prof), p, rigid_joint=joint, role="trinket")
    pt.no_conform, pt.seat = True, False
    pt.xy = (x, y)
    return pt


def wheel_plate(metal: Any = "bn_iron", ground: Any = "bn_lac", ninth: Any = "bn_iron", rough: float = 0.36) -> Callable[[Strip], None]:
    """The turned wheel on a plaque: rim, eight straight spokes and the hub raised, and the ninth laid through them, as much of the sword as there is room for."""
    def fn(s: Strip) -> None:
        x, y = s.grid(s.part.xy[0]), s.grid(s.part.xy[1])
        r = float(np.abs(s.part.xy[0]).max()) * 0.99
        d = wheel(x, y, r)
        s.put(np.ones_like(s.h), ground, rough=0.30, metal=0.0, weave=0.0)
        k = np.minimum(np.minimum(d["rim"] - 0.02 * r, d["spokes"] - 0.018 * r), d["hub"])
        s.put(s.aa(k), metal, rough=rough, metal=1.0, weave=0.0, h=0.0012)
        s.put(s.aa(np.abs(k) - 0.0006), tint=0.45)
        nn = np.maximum(d["ninth"] - 0.020 * r, np.hypot(x, y) - 0.97 * r)
        s.put(s.aa(nn), ninth, rough=0.42, metal=1.0, weave=0.0, h=0.0012)
        s.put(s.aa(np.abs(nn) - 0.0005), tint=0.30)
    return fn


def twisted(turns: int, pitch: float = 0.014, col: Any = "bn_rope") -> Callable[[Strip], None]:
    """A sash's rolls as so many turns of laid rope."""
    def fn(s: Strip) -> None:
        ph = (turns * s.v + s.u) % 1.0
        s.put(np.ones_like(s.h), col, rough=0.86, metal=0.0, weave=0.5)
        t = (s.u * s.circ / pitch + 0.75 * ph) % 1.0
        strand = np.sin(math.pi * t) ** 0.7
        s.h += (0.0020 * strand).astype(np.float32)
        s.alb *= (0.55 + 0.62 * strand)[..., None].astype(np.float32)
        s.put(np.clip(1.0 - np.minimum(ph, 1.0 - ph) / 0.13, 0.0, 1.0), tint=0.30, ao=0.4)
        fib = np.sin(TAU * (s.u * s.circ / 0.0021 + 3.0 * ph))
        s.alb *= (1.0 + 0.10 * fib)[..., None].astype(np.float32)
    return fn


def bandage(width: float = 0.026, seed: int = 3, edge: float = 0.0013) -> Callable[[Strip], None]:
    """A strip of cloth wound up a limb: each turn laps the one before it."""
    def fn(s: Strip) -> None:
        n = max(2, int(round(s.L / width)))
        w = s.fbm(seed, 5, 3, 3) - 0.5
        ph = (n * s.v + s.u + 0.35 * w) % 1.0
        s.h += (edge * ph).astype(np.float32)
        s.alb *= (0.80 + 0.30 * ph)[..., None].astype(np.float32)
        s.put(np.clip(1.0 - ph / 0.12, 0.0, 1.0), tint=0.45, ao=0.5)
        s.put(np.clip((ph - 0.93) / 0.07, 0.0, 1.0), tint=1.18)
    return fn


def grain(col: Any = "bn_wood", dk: Any = "bn_wood_dk", rough: float = 0.55, seed: int = 9, notch: int = 0) -> Callable[[Strip], None]:
    """Worn wood, its grain down the part; `notch`: that many cuts across one edge (a tally)."""
    def fn(s: Strip) -> None:
        n = s.fbm(seed, 4, 3, 3)
        g = 0.5 + 0.5 * np.sin(TAU * (s.u * 9.0 + 1.6 * n))
        s.put(np.ones_like(s.h), col, rough=rough, metal=0.0, weave=0.0)
        s.put(g * 0.55, dk, weave=0.0)
        s.h += (0.0004 * g).astype(np.float32)
        s.put(np.clip(1.0 - np.minimum(s.y, s.yb) / 0.006, 0.0, 1.0) * 0.6, dk, weave=0.0)
        for k in range(notch):
            d = np.maximum(np.abs(s.v - (0.24 + 0.52 * k / max(1, notch - 1))) * s.L - 0.0011, np.abs(((s.u - 0.70) + 0.5) % 1.0 - 0.5) * s.circ - 0.0095)
            s.put(s.aa(d), "#1d1410", rough=0.8, weave=0.0, h=-0.0012, ao=0.5)
    return fn


def dye(seed: int, dk: Any, amount: float = 0.5, pale: float = 1.22) -> Callable[[Strip], None]:
    """How mud takes on wool: in clouds, darker where the cloth was tied and where it stood in the vat, paler on what the sun and the hand rubbed."""
    def fn(s: Strip) -> None:
        n = s.fbm(seed, 5, 4, 4)
        s.put(smooth(0.46, 0.74, n) * amount, dk, weave=0.7)
        s.put(smooth(0.54, 0.26, n) * 0.5, tint=pale)
    return fn


def dips(count: int, col: Any, first: float = 0.170, step: float = 0.074, raw: Any = "bn_raw", seed: int = 51) -> Callable[[Strip], None]:
    """Rank as a tide line: the cloth goes into each vat a hand less deep than into the last, so from its top it steps down from raw wool to the full
    colour, one step a dye. Whoever stands behind a novice can count them."""
    def fn(s: Strip) -> None:
        a, b = lin(raw), lin(col)
        w = (s.fbm(seed, 6, 1, 3) - 0.5) * 0.020
        y = s.y + w
        c = np.repeat(np.repeat(a[None, None, :], s.H, 0), s.W, 1).astype(np.float32)
        for k in range(count):
            f = ((k + 1.0) / count) ** 0.62
            t = a * (1.0 - f) + b * f
            m = np.clip(0.5 + (y - first - k * step - 0.004 * np.sin(TAU * (s.u * 3.0 + 0.31 * k))) / 0.005, 0.0, 1.0)
            c = c * (1.0 - m[..., None]) + t * m[..., None]
            # where the vat's surface stood the mud dried thick
            e = np.exp(-((y - first - k * step - 0.004) / 0.0035) ** 2)
            c = c * (1.0 - 0.35 * e[..., None])
        s.alb[:] = c * (1.0 + 0.9 * (s.weave - 1.0))
    return fn


def brink(line: Callable[[Strip], np.ndarray], col: Any = "bn_wool", seed: int = 61, wave: float = 0.026) -> Callable[[Strip], None]:
    """Cloth that was dipped once and not washed: black below a wandering line, a crust where it dried, the dye creeping up the threads above it.
    `line(strip)`: how many metres each point lies above the line (< 0: under it)."""
    def fn(s: Strip) -> None:
        d = line(s) + (s.fbm(seed, 6, 2, 4) - 0.5) * wave * 2.0
        s.put(np.clip(0.5 - d / 0.006, 0.0, 1.0), col, rough=0.86, weave=0.8)
        s.put(np.clip(1.0 - d / 0.050, 0.0, 1.0) * (d > 0.0) * smooth(0.40, 0.65, s.fbm(seed + 9, 60, 3, 2)) * 0.75, col, weave=0.8)
        s.put(np.exp(-((d + 0.002) / 0.0032) ** 2) * 0.8, tint=0.42, h=0.0004)
    return fn


def patches(at: Sequence[Tuple[float, float, float, float, float, Any]], big: float = 0.0085) -> Callable[[Strip], None]:
    """Mended places: (u, metres down, width, height, tilt, colour), each sewn on with long uneven stitches in dark thread."""
    def fn(s: Strip) -> None:
        for k, (u0, y0, w, h, tilt, col) in enumerate(at):
            x, y = s.x(u0), s.y - y0
            c, q = math.cos(tilt), math.sin(tilt)
            X, Y = x * c + y * q, -x * q + y * c
            wob = (s.fbm(300 + k, 14, 14, 2) - 0.5) * 0.010
            d = np.maximum(np.abs(X) - 0.5 * w, np.abs(Y) - 0.5 * h) + wob
            m = s.aa(d)
            s.put(m, col, rough=0.9, weave=0.9, h=0.0014)
            s.put(s.aa(np.abs(d) - 0.0010), tint=0.5)
            run = np.where(np.abs(X) / w > np.abs(Y) / h, Y, X)
            t = np.abs((run / big) % 1.0 - 0.5) * big
            s.put(s.aa(np.maximum(np.abs(d + 0.0030) - 0.0042, t - 0.0011)), "#2a211b", rough=0.8, weave=0.0, h=0.0008)
    return fn


def ragged(z: float, by: float, seed: int, bow: float = 0.0) -> Callable[[float], float]:
    """A hem worn uneven: its height at each place across the sheet (-1 .. 1)."""
    rng = np.random.default_rng(seed)
    kx, kz = np.linspace(-1.0, 1.0, 19), rng.uniform(-1.0, 1.0, 19)
    return lambda q: z + by * float(np.interp(q, kx, kz)) + bow * q * q


def girdled(r: Dict[str, Any], p: Any, z0: float = -0.056, z1: float = 0.046, knot_at: Optional[float] = 0.70, p_knot: Any = None, extra: Sequence[Part] = (), **kw: Any) -> List[Part]:
    """The sash over the join of robe and skirt (heights from the waist), and its knot at that angle (of pi) from the back."""
    tr = r["tr"]
    a: Dict[str, Any] = dict(turns=3, depth=0.0085, clear=0.0080)
    a.update(kw)
    g = tr.name.rsplit("_trunk", 1)[0]
    sa = sash(f"{g}_sash", p, [tr, r["col"], *extra], core.WAIST + z0, core.WAIST + z1, **a)
    sa.follow = [tr]
    out = [sa]
    if knot_at is not None:
        out.append(knot(f"{g}_knot", p_knot or p, sa, knot_at * A))
    return out


def _shins() -> List[Tuple[float, np.ndarray, np.ndarray, float, float]]:
    """Each shin as the cloth step has it (skeleton.json, `colliders`): its side, the knee, the ankle, the radius at either end."""
    d = json.loads((gnat.GODOT_CHAR_DIR / str(core.BODY_ID) / "skeleton.json").read_text(encoding="utf-8"))
    at = [q["name"].split(":")[-1] for q in d["joints"]]
    cp = [q for q in d["colliders"] if at[q["a"]] == "LeftLeg" and at[q["b"]] == "LeftFoot"][0]
    return [(1.0 if J(s + "Leg")[0] > 0 else -1.0, np.asarray(J(s + "Leg"), float), np.asarray(J(s + "Foot"), float), float(cp.get("ra", cp["r"])), float(cp.get("rb", cp["r"]))) for s in (L, R)]


def slim(parts: Sequence[Part], spare: float = 0.008) -> None:
    """Boots and trousers under a long skirt drawn in to `spare` metres over the line the skirt's cloth is kept off: a calf stands out behind that line
    by three fingers on the woman, and a boot's shaft over it came out through the back of every skirt she stood in. The skin in them is not drawn
    (in_shoes), so they may lie closer than it."""
    for sg, K, F, ra, rb in _shins():
        ab = F - K
        for p in parts:
            x = p.P.reshape(-1, 3)
            t = ((x - K) @ ab) / float(ab @ ab)
            ax = K + t[:, None] * ab
            d = x - ax
            r = np.linalg.norm(d, axis=1)
            lim = ra + (rb - ra) * np.clip(t, 0.0, 1.0) + spare
            w = smooth(-0.30, -0.08, t) * smooth(0.84, 0.70, t) * (x[:, 0] * sg > 0.0) * (r < 0.16)
            r1 = np.where(r > lim, lim + 0.18 * (r - lim), r)
            p.P = (ax + d * (1.0 + (r1 / np.maximum(r, 1e-6) - 1.0) * w)[:, None]).reshape(p.P.shape)


def in_shoes(shoes: Sequence[Part], knee: bool = False) -> Callable[[np.ndarray], np.ndarray]:
    """The skin inside the shafts of these, or (`knee`) from a hand above the knee down into them, inside the trousers."""
    top = min(float(b.P[:, :, 2].max()) for b in shoes if "_shaft_" in b.name)

    def fn(c: np.ndarray) -> np.ndarray:
        m = np.zeros(len(c), bool)
        for sg, K, F, _, _ in _shins():
            ab = F - K
            t = ((c - K) @ ab) / float(ab @ ab)
            near = (np.linalg.norm(c - K - t[:, None] * ab, axis=1) < 0.14) & (c[:, 0] * sg > 0.0)
            m |= near & ((t > -0.30) & (c[:, 2] > top - 0.045) if knee else (c[:, 2] < top - 0.020) & (t < 0.96))
        return m
    return fn


def legs_under(g: str, p: Any, sk: Part, shoes: Sequence[Part] = (), cuff: float = 0.024, bag: float = 0.010, clear: float = 0.007, ease: float = 0.012,
               spare: Optional[float] = 0.008) -> List[Part]:
    """The trousers under a skirt, drawn in wherever they would stand out through it, ending inside the tops of `shoes`. (A
    skirt's hem flies up in a run and the cloth step drops what a long skirt hides, so the shoes of whoever wears one go up to the knee.)
    `spare`: see slim."""
    tops = [float(b.P[:, :, 2].max()) for b in shoes if "_shaft_" in b.name]
    out = trousers(f"{g}_skirt", p, ease=ease, ease_end=0.0076, bag=bag, cuff=min(tops) - 0.050 if tops else core.ANKLE + cuff)
    bvh = surf([sk])
    z1, z0 = float(sk.P[0, :, 2].mean()), float(sk.P[-1, :, 2].max())
    for q in out:
        for i in range(q.P.shape[0]):
            for j in range(q.P.shape[1]):
                x = q.P[i, j]
                c = spine_at(float(x[2]))
                d = np.array([x[0] - c[0], x[1] - c[1], 0.0])
                r = float(np.linalg.norm(d))
                if r < 0.05 or not z0 < x[2] < z1 - 0.004:
                    continue
                d /= r
                t = bvh.ray_cast(np.array([c[0], c[1], x[2]]) + d * 0.5, -d, maxd=0.5)
                if t is not None and 0.5 - t - clear < r:
                    q.P[i, j, :2] = c[:2] + d[:2] * (0.5 - t - clear)
    for b in shoes:
        if "_shaft_" not in b.name:
            continue
        sg = 1.0 if b.side == "L" else -1.0
        bs, zt = surf([b]), float(b.P[:, :, 2].max())
        mid = b.P.mean(1)
        mid = mid[np.argsort(mid[:, 2])]
        for q in out:
            for i in range(q.P.shape[0]):
                for j in range(q.P.shape[1]):
                    x = q.P[i, j]
                    if x[0] * sg <= 0.0 or x[2] > zt - 0.004:
                        continue
                    c = np.array([np.interp(x[2], mid[:, 2], mid[:, 0]), np.interp(x[2], mid[:, 2], mid[:, 1]), x[2]])
                    d = np.array([x[0] - c[0], x[1] - c[1], 0.0])
                    r = float(np.linalg.norm(d))
                    d /= max(r, 1e-6)
                    t = bs.ray_cast(c + d * 0.25, -d, maxd=0.25)
                    if t is not None and 0.25 - t - 0.0030 < r:
                        q.P[i, j, :2] = c[:2] + d[:2] * (0.25 - t - 0.0030)
    if spare is not None:
        slim(out, spare)
    for q in out:
        q.no_conform = True                                         # fitted: the assembler's own rule brings the seat out again, through the skirt
    return out


def sheet_top(ck: Part, rows: int = 9) -> Part:
    """The upper rows of a sheet, for what is laid over the line it hangs from."""
    return Part(ck.name + "_top", ck.P[:rows], False, ["body"] * rows, ck.paint)


def long_boots(gid: str, p: Any, p_shaft: Any) -> List[Part]:
    """Felt boots to the knee, for under a long skirt."""
    out = boots(gid, p, p_shaft, top=0.90, ease_top=0.0095)
    slim([q for q in out if "_shaft_" in q.name])
    return out


def ck_top(ck: Part) -> Part:
    """And the part of it, below that line, that lies on the shoulder blades: what is under it is pulled in (`sink`)."""
    return Part(ck.name + "_blades", ck.P[1:13], False, ["body"] * 12, ck.paint)


def mitts(gid: str, p: Any, f0: float = 0.66, end: float = 0.78, seed: int = 3, stain: Any = None) -> List[Part]:
    """Hands bound with strips of cloth, the fingers and the thumb bare. `stain`: a dyer's hands."""
    out = []
    for k, side in enumerate((L, R)):
        g = glove(gid, side, wide(p), f0=f0, off=0.0030, ease=0.0062, fingers=False, end=end, rows_arm=7)[0]
        fns = [flat(0.88), bandage(0.024, seed + k)]
        if stain is not None:
            fns.append(lambda s, c=stain: s.put(smooth(0.25, 0.75, s.v + 0.5 * (s.fbm(71, 5, 4, 3) - 0.5)), c, weave=0.8))
        paint(g, *fns)
        out.append(g)
    return out


# ---- the undyed, and the sweeper who is one of them ------------------------------------------------------------
def raw_clothes(g: str, label: str, shoes: Sequence[Part], mended: bool = False) -> List[Dict[str, Any]]:
    """Raw yak wool, nothing dyed: a short crossed robe, a rope three times round, a skirt wrapped and tucked, a shawl over the left
    shoulder, worn as the Abbot wears his outer robe, and a wooden tally at the hip. `mended`: the same clothes, forty years old."""
    a, b = "bn_raw", "bn_raw_dk"
    r = robe(g, wide(wool(a, 0.10)), wide(wool(b, 0.10)), shirt=None, inner=b, deep=0.004, ease=0.024, blouse=0.018, ease_end=0.0085, z_bot=core.WAIST - 0.044, neck=0.0 if mended else 0.004, hood=0.0 if mended else 0.004)
    tr, slv, col = r["tr"], r["slv"], r["col"]
    old = [patches([(0.40, 0.20, 0.090, 0.075, 0.12, "#a08c6c"), (0.13, 0.25, 0.110, 0.090, -0.10, "#7d6d55"), (0.62, 0.27, 0.070, 0.060, 0.2, "#c8b99b")])] if mended else []
    paint(tr, drape(23, 11, 0.0034, 1.14, 0.70, start=0.5), worn(24, 0.55, b), r["neck"], *old)
    for k, q in enumerate(slv):
        fix = [patches([(0.02 + 0.5 * k, 0.24, 0.085, 0.080, 0.1, "#9a866a")])] if mended else []
        paint(q, drape(26 + k, 7, 0.0034, 1.15, 0.68, start=0.35), worn(27 + k, 0.5, "#74644d", near_hem=0.30), *fix)
    paint(col, flat(0.90), worn(28, 0.5, "#74644d"), stitched_wool())
    sk = robe_skirt(f"{g}_skirt_tube", wide(wool(a, 0.10), True), core.ANKLE + 0.048, cols=96, rows=21, folds=5, fold=(0.003, 0.021), kind="wrap", lap=(0.86 * A, 0.0075), flare=(0.066, 0.098, 0.096),
                    seed=8, slant=lambda q: 0.018 * math.sin(q + 0.6) + 0.010 * math.sin(3.0 * q))
    fix = [patches([(0.42, 0.36, 0.120, 0.110, 0.08, "#a08c6c"), (0.30, 0.55, 0.100, 0.130, -0.12, "#7d6d55"), (0.66, 0.46, 0.130, 0.100, 0.05, "#c2b08d"), (0.86, 0.62, 0.110, 0.090, 0.1, "#8b7a5e"),
                    (0.06, 0.40, 0.120, 0.110, -0.06, "#a3916f")])] if mended else []
    paint(sk, grid_folds(1.14, 0.70), drape(29, 14, 0.0042, 1.16, 0.66, start=0.35), worn(30, 0.6, b), lap_edge(0.86 * A, 0.80 * A, 0.020, b, rough=0.9), hem_dirt(0.24, "#5d4d3a"), *fix)
    trs = legs_under(g, wool(b, 0.10), sk, shoes, bag=0.016)
    rope = sash(f"{g}_robe_rope", wide(P("bn_rope", 0.05, fabric="straw.plaited")), [tr, col], core.WAIST - 0.050, core.WAIST + 0.018, turns=3, depth=0.0105, clear=0.0040)
    paint(rope, twisted(3, 0.017))
    rope.follow = [tr]
    ck = cloak(f"{g}_shawl_sheet", wide(wool(b if not mended else a, 0.12), True), [tr, *slv, sk], ragged(core.KNEE + 0.10 * tall(), 0.012, 31), top=SLUNG, line=roll_line(_ABBOT_EDGE(), [tr, slv[0]]), cols=43, rows=26, folds=8.0,
               fold=(0.002, 0.022), uneven=7, cut={"half": [(1.60, 0.168), (1.35, 0.190), (1.05, 0.232), (0.80, 0.285), (0.05, 0.360)], "edge": [(1.60, 0.055), (1.30, 0.098), (1.00, 0.128), (0.60, 0.115), (0.05, 0.080)]})
    fix = [patches([(0.30, 0.42, 0.13, 0.12, 0.1, "#7d6d55"), (0.68, 0.58, 0.12, 0.13, -0.08, "#a08c6c"), (0.52, 0.24, 0.09, 0.09, 0.2, "#c8b99b")])] if mended else []
    paint(ck, grid_folds(1.18, 0.66), drape(33, 13, 0.0040, 1.14, 0.70, start=0.2), worn(34, 0.5, "#6f604a"), shawl_ends(b), *fix)
    sw = swathe(f"{g}_robe_swathe", wide(wool(b if not mended else a, 0.12)), [tr, slv[0]], ck, _ABBOT_EDGE(), k=0.86, pleats=3.0, pleat=0.0085, n=96, rows=13)
    paint(sw, long_pleats(3.0, 0.90), furrows(35, 2.0, 0.0010, 1.10, 0.80), worn(36, 0.4, "#6f604a"))
    nk = [] if mended else [neck_cloth(f"{g}_robe_neckcloth", wide(wool(a, 0.12)), [tr, *slv, col, sw], [tr], reach=0.070, neck=0.010, rise=0.026, seed=38, front=0.010)]
    # what every one of them is given on the first day: a cut stick on a string, one notch a season
    at, out = on_grid(rope, 0.55 * A, -1)
    tag = slab(f"{g}_robe_tally", wide(P("bn_wood", 0.04, fabric="straw.plaited")), at + out * 0.014 + np.array([0.0, 0.0, -0.052]), out, np.array([0.0, 0.0, 1.0]), 0.024, 0.086, 0.0075, "Hips")
    paint(tag, grain(notch=5))
    cord = lib.capped_tube(f"{g}_robe_tally_cord", [at + out * 0.004 + np.array([0.0, 0.0, 0.016]), at + out * 0.013 + np.array([0.0, 0.0, 0.002]), at + out * 0.0145 + np.array([0.0, 0.0, -0.014])],
                           0.0022, 0.0022, P("bn_rope", 0.05, fabric="straw.plaited"), n=6, rigid_joint="Hips")
    cord.no_conform, cord.seat, cord.role = True, False, "trinket"
    ends = rope_ends(f"{g}_robe_rope_end", P("bn_rope", 0.05, fabric="straw.plaited"), rope, 0.72 * A)
    tuck(ck, [sw])
    sink([tr, slv[0]], [sw, ck_top(ck)], depth=0.010)
    old = "Mended " if mended else ""
    return [piece(f"{g}_robe", f"{label} {old}Raw-Wool Robe, a Shawl over the Left Shoulder, a Rope and a Wooden Tally", "torso", [tr, *slv, col, sw, rope, *ends, tag, cord, *nk], under=under_open(tr.P[0]) if mended else under_robe),
            piece(f"{g}_skirt", f"{label} {old}Wrapped Skirt of Raw Wool", "legs", [sk] + trs, legged=True, feet_out=True, under=in_shoes(shoes, True)),
            piece(f"{g}_shawl", f"{label} {old}Raw-Wool Shawl", "back", [ck], over_robe=OVER_ROBE, over_arms=[0.008, 0.0])]


def raw_head(g: str, label: str, hood: bool = True) -> Dict[str, Any]:
    """A felt dome (the Persian herdsman's) over a cloth wound under the chin; or, for one old man, the felt alone."""
    sk = hg.Skull()
    up = float(sk.H) / 0.21
    rim = hg.rim_line(sk.f_brow + 0.085, sk.f_eyes + (0.17 if hood else 0.10), sk.f_eyes + (0.05 if hood else -0.06))
    cap = hg.dome(f"{g}_cap_dome", wide(felt("bn_raw_dk")), sk, rim, off=0.0165 if hood else 0.0090, rows=15, n=44, top_lift=0.012)
    cap.no_conform, cap.role = True, "headgear"
    paint(cap, felted(), border(0.0060, 0.0120, "#857660", from_top=True, rough=0.95, h=0.0014))
    if not hood:
        # felt that has taken the shape of one head: its edge lies on the temples
        rim_first = float(cap.P[0, :, 2].mean()) < float(cap.P[-1, :, 2].mean())
        for m in range(7):
            i = m if rim_first else cap.P.shape[0] - 1 - m
            for j in range(cap.P.shape[1]):
                q = cap.P[i, j]
                c = sk.c((float(q[2]) - float(sk.a[2])) / sk.H)
                r = math.hypot(q[0] - c[0], q[1] - c[1])
                r1 = min(r, head_r(sk, float(q[2]), math.atan2(q[0] - c[0], c[1] - q[1])) + 0.0045)
                w = float(smooth(7.0, 1.0, m))
                cap.P[i, j, :2] = c[:2] + (q[:2] - c[:2]) * (1.0 + (r1 / max(r, 1e-6) - 1.0) * w)
    parts = [cap]
    if hood:
        wm = face_wrap(f"{g}_cap_wimple", wide(wool("bn_raw", 0.10)), sk, -0.086 * up, 0.062 * up, 0.050 * up, core.TOP - 0.024 * up, off=0.0055, loose=0.0060, fall=0.80, chin=2.6, rows=18, rolls=4, roll=0.0030, seed=37, own=True)
        paint(wm, flat(0.88), furrows(38, 6.0, 0.0020, 1.10, 0.68, 1.4), worn(39, 0.4, "bn_raw_dk"))
        parts = [wm, cap]
    return piece(f"{g}_cap", f"{label} Felt Dome Cap" + (" over a Wound Cloth" if hood else ""), "head", parts, covers_hair=hood, gone=EARS if hood else (),
                 under=under_wound(face_length()) if hood else None)


def felted(rough: float = 0.94) -> Callable[[Strip], None]:
    """Beaten felt: no thread in it, only lumps and the hand's hollows."""
    def fn(s: Strip) -> None:
        n, m = s.fbm(41, 12, 6, 4), s.fbm(42, 40, 20, 3)
        s.put(np.ones_like(s.h), rough=rough)
        s.h += (0.0016 * (n - 0.5) + 0.0007 * (m - 0.5)).astype(np.float32)
        s.alb *= (0.80 + 0.40 * n * (0.8 + 0.4 * m))[..., None].astype(np.float32)
    return fn


def stitched_wool(col: Any = "#5d4d3a", at: float = 0.0060) -> Callable[[Strip], None]:
    """A plain edge turned over and sewn: one line of stitches inside each long side."""
    def fn(s: Strip) -> None:
        d = np.minimum(s.y, s.yb) - getattr(s.part, "wall", 0.0)
        st = np.maximum(np.abs(d - at) - 0.0008, np.abs((s.u * s.circ / 0.0110) % 1.0 - 0.5) * 0.0110 - 0.0034)
        s.put(s.aa(st), col, rough=0.8, h=0.0005, weave=0.0)
        s.put(np.exp(-((d - at) / 0.0030) ** 2) * 0.35, tint=0.65, h=-0.0004)
    return fn


def hem_dirt(up: float, col: Any, seed: int = 44, k: float = 0.85) -> Callable[[Strip], None]:
    """What a hem picks up off the ground, higher in some folds than in others."""
    def fn(s: Strip) -> None:
        e = up * (0.35 + 1.1 * s.fbm(seed, 9, 2, 3))
        s.put(np.clip(1.0 - s.yb / np.maximum(e, 1e-3), 0.0, 1.0) ** 1.4 * k, col, weave=0.8)
    return fn


def shawl_ends(col: Any) -> Callable[[Strip], None]:
    """The shawl's border: three woven bars at the hem, the warp left loose below them."""
    def fn(s: Strip) -> None:
        for y, w in ((0.060, 0.010), (0.082, 0.004), (0.094, 0.004)):
            s.put(s.aa(np.abs(s.yb - y) - 0.5 * w), "#5d4d3a", rough=0.9, weave=0.8)
        f = np.sin(TAU * s.u * s.circ / 0.0070 + 2.0 * s.noise(45, 30, 2))
        m = s.aa(s.yb - 0.034, soft=0.004)
        s.put(m * np.clip(0.2 - f, 0.0, 1.0), tint=0.30, h=-0.0012, ao=0.5)
        s.put(s.aa(np.abs(s.yb - 0.037) - 0.0020), col, rough=0.9, h=0.0008)
    return fn


def ties(pitch: float, col: Any, w: float = 0.0085) -> Callable[[Strip], None]:
    """String wound up a boot's shaft, crossing itself: two leads, one each way round, and the felt drawn in under them."""
    def fn(s: Strip) -> None:
        for sg in (1.0, -1.0):
            t = s.y / (2.0 * pitch) + sg * s.u + 0.25
            d = np.abs((t % 1.0) - 0.5) * 2.0 * pitch
            on = s.aa(d - 0.5 * w)
            s.put(np.exp(-(d / (1.1 * w)) ** 2) * 0.8, tint=0.55, h=-0.0012, ao=0.7)
            s.put(on, col, rough=0.86, h=0.0022, weave=0.0)
            s.alb *= (1.0 + on * (0.35 * np.sin(TAU * (s.u * s.circ + sg * 0.5 * s.y) / 0.0062) - 0.10))[..., None].astype(np.float32)
    return fn


def on_grid(pt: Part, a: float, row: int) -> Tuple[np.ndarray, np.ndarray]:
    """The point of a closed part's row nearest to angle a, and the level way out there."""
    Q = pt.P[row]
    c = Q.mean(0)
    d = np.array([math.sin(a), math.cos(a), 0.0])
    q = Q - c
    k = int(np.argmax((q @ d) / np.maximum(np.linalg.norm(q[:, :2], axis=1), 1e-6)))
    return Q[k].copy(), d


def rope_ends(name: str, p: Any, rope: Part, a: float, r: float = 0.0062, drop: Sequence[float] = (0.105, 0.080), knot_r: float = 0.0125, paints: Sequence[Any] = ()) -> List[Part]:
    """Where a rope or a cord is tied: the knot on the girdle, and its two short ends hanging from it, each whipped against fraying."""
    top, out = on_grid(rope, a, rope.P.shape[0] // 2)
    side = np.cross(np.array([0.0, 0.0, 1.0]), out)
    at = top + out * 0.007
    kn = blob(f"{name}_knot", at, (knot_r * 2.3, knot_r * 1.7, knot_r * 2.0), p, n=12, rows=6, out=out, rigid_joint="Hips", role="trinket")
    paint(kn, twisted(1, 0.012, p["base"]))
    res = [kn]
    for k, L_ in enumerate(drop):
        sg = 1.0 if k == 0 else -1.0
        q0 = at + side * (0.004 * sg) + out * 0.003
        pts = [q0, q0 + side * (0.012 * sg) + out * 0.006 - np.array([0, 0, 0.3 * L_]), q0 + side * (0.014 * sg) + out * 0.010 - np.array([0, 0, 0.7 * L_]),
               q0 + side * (0.011 * sg) + out * 0.014 - np.array([0, 0, L_])]
        t = lib.capped_tube(f"{name}_{k}_tail", pts, r, r * 0.95, paints[k] if paints else p, n=8, rigid_joint="Hips")
        paint(t, laid(0.012, None if paints else "bn_rope"))
        res.append(t)
    for q in res:
        q.no_conform, q.seat, q.role = True, False, "trinket"
    return res


def laid(pitch: float, col: Any = None) -> Callable[[Strip], None]:
    """A cord's lay along a thin tube."""
    def fn(s: Strip) -> None:
        if col is not None:
            s.put(np.ones_like(s.h), col, rough=0.86, metal=0.0, weave=0.4)
        t = (s.y / pitch + 2.0 * s.u) % 1.0
        st = np.sin(math.pi * t) ** 0.7
        s.alb *= (0.50 + 0.65 * st)[..., None].astype(np.float32)
        s.h += (0.0012 * st).astype(np.float32)
        s.put(np.clip(1.0 - np.abs(s.yb - 0.010) / 0.004, 0.0, 1.0), "#5d4d3a", weave=0.0)
    return fn


def build_undyed(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    g = f"bdt_{s}_bf11_undyed"
    lb = "Black Ninth Undyed:"
    bts = long_boots(f"{g}_boots", felt("bn_felt"), felt("bn_raw_dk"))
    for q in bts:                                                # tied up with string, painted: rope standing on the shin comes through the skirt
        if "_shaft_" in q.name:
            paint(q, felted(0.88), ties(0.046, "bn_rope"))
        elif "_sole_" not in q.name:
            paint(q, felted(0.88), hem_dirt(0.05, "#4a3d2f"))
    ents = raw_clothes(g, lb, bts) + [raw_head(g, lb)]
    ents.append(piece(f"{g}_wraps", f"{lb} Hands Bound for the Rope and the Broom", "gloves", mitts(f"{g}_wraps", wool("bn_raw_dk", 0.10))))
    ents.append(piece(f"{g}_boots", f"{lb} Felt Boots Tied Up the Shin", "feet", bts, under=in_shoes(bts)))
    outs = {"bf11_undyed": {"head": f"{g}_cap", "torso": f"{g}_robe", "gloves": f"{g}_wraps", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{g}_shawl"}}
    if s == "m":
        # the other six days: the same clothes, mended, and his own face
        w = "bdt_m_bf11_sweeper"
        ents += raw_clothes(w, "the Sweeper's", bts, mended=True) + [raw_head(w, "the Sweeper's", hood=False)]
        outs["bf11_sweeper"] = {"head": f"{w}_cap", "torso": f"{w}_robe", "gloves": f"{g}_wraps", "legs": f"{w}_skirt", "feet": f"{g}_boots", "back": f"{w}_shawl"}
    return ents, outs


# ---- the novices: the same clothes at two, four and six dyes ---------------------------------------------------
NOVICE = {"bf11_novice_two": (2, "bn_two", "bn_two_dk"), "bf11_novice": (4, "bn_four", "bn_four_dk"), "bf11_novice_six": (6, "bn_six", "bn_six_dk")}


def novice_clothes(g: str, label: str, shoes: Sequence[Part], count: int, col: Any, dk: Any, seed: int) -> List[Dict[str, Any]]:
    """A long robe to the ankle in soft folds, a scapular down the back that shows the dyes one below the other, its cowl round the neck over its
    upper edge, a thread in the hem for every vat."""
    r = robe(g, wide(wool(col, 0.08)), wide(wool(dk, 0.08)), inner="bn_raw_dk", ease=0.022, blouse=0.014, neck=0.004, hood=0.004)
    tr, slv, cl = r["tr"], r["slv"], r["col"]
    paint(tr, drape(seed, 12, 0.0032, 1.20, 0.66, start=0.5), dye(seed + 1, dk), r["neck"])
    for k, q in enumerate(slv):
        paint(q, drape(seed + 2 + k, 7, 0.0032, 1.20, 0.64, start=0.35), dye(seed + 4 + k, dk))
    paint(cl, flat(0.86), stitched_wool(dk), r["edge"])
    sk = robe_skirt(f"{g}_skirt_tube", wide(wool(col, 0.08), True), core.ANKLE + 0.045, cols=96, rows=21, folds=8, fold=(0.002, 0.019), kind="soft", flare=(0.064, 0.082, 0.094), seed=seed, slant=over_instep(0.026))
    paint(sk, grid_folds(1.24, 0.60), drape(seed + 6, 17, 0.0036, 1.18, 0.66, start=0.3), dye(seed + 7, dk, 0.6), threads(count))
    trs = legs_under(g, wool(dk, 0.08), sk, shoes)
    gir = girdled(r, wide(wool(dk, 0.08)), knot_at=0.66)
    paint(gir[0], flat(0.86), furrows(seed + 8, 9.0, 0.0018, 1.28, 0.58))
    # (its hem hangs over the height a walking heel comes up to, 0.375 m on the man: where it hung lower the foot folded its corner back)
    ck = cloak(f"{g}_scapular_sheet", wide(wool(col, 0.08), True), [tr, *slv, sk], core.KNEE - 0.055 * tall(), top=[(-1.0, -0.106, 0.0), (-0.5, -0.055, 0.0), (0.0, 0.0, 0.0), (0.5, 0.055, 0.0), (1.0, 0.106, 0.0)],
               cut={"half": [(1.60, 0.142), (1.30, 0.150), (0.90, 0.168), (0.05, 0.200)], "depth": [(1.60, 0.08), (1.30, 0.125), (1.00, 0.165), (0.60, 0.235), (0.05, 0.330)],
                    "edge": [(1.60, 0.065), (1.30, 0.100), (1.00, 0.138), (0.60, 0.205), (0.05, 0.295)]},
               cols=27, rows=30, folds=3.0, fold=(0.001, 0.010), uneven=seed, clear=0.007)
    paint(ck, drape(seed + 9, 7, 0.0028, 1.12, 0.80, start=0.15), dips(count, col), scapular_edge(dk))
    yk = laid_over(ck, [tr, *slv, cl], lambda on: mantle(f"{g}_robe_cowl", wide(wool(dk, 0.08)), on, lambda q: spans(q) * (0.098 + 0.046 * max(0.0, math.cos(q)) ** 1.5 + 0.012 * max(0.0, -math.cos(q)) + 0.010 * math.sin(q)), rows=13, cols=58,
                clear=lambda v: 0.0120 + 0.0085 * abs(math.sin(math.pi * 2.86 * v)) - 0.0050 * v, neck=0.010, z_neck=core.TOP + 0.022, smoothing=3 if broad() > 0.99 else 7,
                follow=[tr, *slv]))                      # (its last roll goes down again before the edge: ending on the crest, it turned up on her shoulder in a point)
    paint(yk, flat(0.86), furrows(seed + 12, 6.0, 0.0022, 1.26, 0.58, 1.0), dye(seed + 11, col, 0.4))
    sink([tr, *slv], [yk, ck_top(ck)])
    return [piece(f"{g}_robe", f"{label} Long Robe, Mud-Dyed, and a Cowl", "torso", r["parts"] + [yk] + gir, under=under_robe),
            piece(f"{g}_skirt", f"{label} Robe Skirt, a Thread in the Hem for Each of {('Two', 'Four', 'Six')[count // 2 - 1]} Dyes", "legs", [sk] + trs, legged=True, feet_out=True, under=in_shoes(shoes, True)),
            piece(f"{g}_scapular", f"{label} Scapular, Stepped by Its Dips", "back", [ck], over_robe=OVER_ROBE)]


def scapular_edge(col: Any) -> Callable[[Strip], None]:
    """A narrow binding down both sides and along the foot."""
    def fn(s: Strip) -> None:
        d = np.minimum(np.minimum(s.u, 1.0 - s.u) * s.circ, s.yb)
        s.put(s.aa(d - 0.0120), col, rough=0.88, weave=0.8, h=0.0010)
        s.put(s.aa(np.abs(d - 0.0128) - 0.0008), tint=0.45, h=-0.0004)
        st = np.maximum(np.abs(d - 0.0100) - 0.0006, np.abs(((s.y + s.u * s.circ) / 0.0100) % 1.0 - 0.5) * 0.0100 - 0.0030)
        s.put(s.aa(st), "bn_raw_dk", rough=0.8, weave=0.0, h=0.0004)
    return fn


def novice_head(g: str, label: str) -> Dict[str, Any]:
    """A low turban of undyed cloth gone brown at the vats, its end brought down across the mouth and the nose against the fumes and tucked in behind."""
    sk = hg.Skull()
    up = float(sk.H) / 0.21
    a, b = wool("bn_four", 0.08), wool("bn_two", 0.08)
    fw = face_wrap(f"{g}_wrap_mouth", wide(a), sk, -0.024 * up, 0.008 * up, 0.020 * up, core.TOP - 0.052, off=0.0048, loose=0.0060, fall=0.35, chin=2.2, rows=19, rolls=5, roll=0.0032, seed=47)
    paint(fw, flat(0.88), furrows(48, 7.0, 0.0019, 1.25, 0.60, 1.3), dye(49, "bn_four_dk", 0.6))
    tb = turban(f"{g}_wrap", sk, [wide(b), wide(a), wide(b)], n=5, height=0.098, lift=0.006, base=0.0135, bulge=0.024, cross=1.0, back=0.030, thick=0.0085, crown=0.030, p_crown=wide(a), seed=6, fine=3.0)
    for k, q in enumerate(tb[1:-1]):
        paint(q, furrows(6 + 7 * k, 3.0, 0.0015, 1.26, 0.58), dye(52 + k, "bn_four_dk", 0.55))
    return piece(f"{g}_wrap", f"{label} Low Turban, Its End across the Mouth", "head", [fw] + tb, covers_hair=True, covers_face=True, under=under_mask(face_length()), gone=EARS + ("Human.lips",))


def build_novice(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Head, hands and feet are the same three pieces at every depth: it is the robe that is dipped."""
    k = f"bdt_{s}_bf11_novice"
    lb = "Black Ninth Novice's"
    bts = long_boots(f"{k}_boots", felt("bn_six"), felt("bn_four"))
    ents = [novice_head(k, lb),
            piece(f"{k}_wraps", f"{lb} Arms Bound to the Elbow, Black from the Vats", "gloves", mitts(f"{k}_wraps", wool("bn_raw_dk", 0.10), f0=0.30, end=0.92, seed=13, stain="bn_six_dk")),
            piece(f"{k}_boots", f"{lb} Mud-Dyed Felt Boots", "feet", bts, under=in_shoes(bts))]
    outs = {}
    for i, (tid, (count, col, dk)) in enumerate(NOVICE.items()):
        g = f"bdt_{s}_{tid}"
        ents += novice_clothes(g, f"{lb} ({('Two', 'Four', 'Six')[i]} Dyes)", bts, count, col, dk, 101 + 20 * i)
        outs[tid] = {"head": f"{k}_wrap", "torso": f"{g}_robe", "gloves": f"{k}_wraps", "legs": f"{g}_skirt", "feet": f"{k}_boots", "back": f"{g}_scapular"}
    return ents, outs


# ---- the sworn: a monk's robe, black for the first time ---------------------------------------------------------
class Visor(Face):
    """A Face whose upper and lower borders are curves: `top` and `bot` give their heights at each arc from the middle, `reach` how far round it
    goes at each step down (0 the top .. 1 the foot)."""

    def __init__(self, sk: hg.Skull, top: Callable[[float], float], bot: Callable[[float], float], plan: Callable[[float], Tuple[float, float]], reach: Callable[[float], float],
                 cols: int, rows: int, dense: float = 0.0) -> None:
        self.sk, self.cols, self.rows = sk, cols, rows
        self.ze = float(sk.c(sk.f_eyes)[2])
        u = np.linspace(-1.0, 1.0, cols)
        u = (1.0 - dense) * u + dense * u ** 3
        self.S, self.Z, self.P, self.N = np.zeros((rows, cols)), np.zeros((rows, cols)), np.zeros((rows, cols, 3)), np.zeros((rows, cols, 3))
        c = sk.c(sk.f_eyes)
        ph = np.linspace(-1.9, 1.9, 381)
        for i in range(rows):
            v = i / (rows - 1.0)
            for j in range(cols):
                sj = u[j] * reach(v)
                z = top(sj) + (bot(sj) - top(sj)) * v
                a, b = plan(z)
                X, Y = a * np.sin(ph), np.where(np.abs(ph) < 0.5 * math.pi, b * np.cos(ph), 0.45 * b * np.cos(ph))
                l = np.concatenate([[0.0], np.cumsum(np.hypot(np.diff(X), np.diff(Y)))])
                l -= np.interp(0.0, ph, l)
                self.S[i, j], self.Z[i, j] = sj, z
                self.P[i, j] = [c[0] + float(np.interp(sj, l, X)), c[1] - float(np.interp(sj, l, Y)), self.ze + z]
        dv, du = np.gradient(self.P, axis=0), np.gradient(self.P, axis=1)
        n = np.cross(du, dv)
        n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
        n *= np.sign((n * (self.P - (c + np.array([0.0, 0.02, 0.0])))).sum(2, keepdims=True))
        self.N = n


def half_face(x: np.ndarray, z: np.ndarray, nose_h: Callable[[np.ndarray], np.ndarray]) -> Dict[str, np.ndarray]:
    """The sworn's iron: the lower half of a face with nothing on it. A straight nose (`nose_h`: how far its ridge stands over the shell at each
    height), a mouth that is one closed line, a square chin; on each cheek eight holes to breathe by in a ring round a ninth of iron that lets nothing
    through. Heights in metres over the shell."""
    ax = np.abs(x)
    H = np.zeros_like(x)
    # nose: a straight ridge from between the eyes to a blunt tip, turned under below
    t = np.clip((0.006 - z) / 0.045, 0.0, 1.0)
    w = 0.0085 + 0.0100 * t
    nose = np.clip(1.0 - (ax / w) ** 1.6, 0.0, 1.0) ** 0.75 * nose_h(z) * smooth(-0.0480, -0.0385, z)
    wing = np.clip(1.0 - np.hypot((ax - 0.0125) / 0.0085, (z + 0.0385) / 0.0085) ** 2, 0.0, 1.0) ** 0.5 * 0.0062
    H = np.maximum(nose, wing)
    # the cheekbone: one long plane that turns under
    yb = -0.0230 - 0.10 * (ax - 0.02)
    H = H + 0.0042 * smooth(0.016, 0.036, ax) * np.exp(-((z - yb) / 0.0130) ** 2)
    # upper lip and lower lip: two flat bars, the line between them shut
    mouth = -0.0715
    lip = smooth(0.0330, 0.0270, ax)
    H = H + 0.0038 * lip * (smooth(mouth - 0.0125, mouth - 0.0085, z) * smooth(mouth + 0.0125, mouth + 0.0085, z))
    line = np.maximum(np.abs(z - mouth) - 0.0011, ax - 0.0310)
    H = H - 0.0030 * np.clip(1.0 - np.maximum(line, 0.0) / 0.0016, 0.0, 1.0)
    # chin
    H = H + 0.0070 * np.clip(1.0 - np.maximum(np.abs(ax / 0.0210), np.abs((z + 0.1010) / 0.0150)) ** 4, 0.0, 1.0)
    out = {"line": line}
    cx, cz = 0.0525, -0.0640
    r = np.hypot(ax - cx, z - cz)
    holes = None
    for k in range(8):
        a = TAU * k / 8.0
        d = np.hypot(ax - cx - 0.0125 * math.sin(a), z - cz - 0.0125 * math.cos(a)) - 0.0026
        holes = d if holes is None else np.minimum(holes, d)
    out["holes"] = holes
    out["ninth"] = r - 0.0036
    out["ring"] = np.abs(r - 0.0185) - 0.0008
    H = H + 0.0016 * np.clip(1.0 - (r / 0.0036) ** 2, 0.0, 1.0) ** 0.5
    out["H"] = H
    return out


def face_length() -> float:
    """From the eyes to the point of the chin, against the man the masks are drawn on (1.0): his is 11.6 cm, a woman's 9.7."""
    c = hg.Skull().c(hg.Skull().f_eyes)
    front = lambda z: core.BVH.ray_cast(np.array([0.012, c[1] - 0.30, c[2] - z]), np.array([0.0, 1.0, 0.0]), maxd=0.30)
    zs = np.arange(0.078, 0.140, 0.001)
    r = np.array([0.30 - (front(z) or 0.30) for z in zs])
    low = np.nonzero(r < 0.75 * r[:6].max())[0]
    return float(np.clip(zs[low[0]] / 0.1165, 0.75, 1.1)) if len(low) else 1.0


def iron_half_mask(name: str, sk: hg.Skull) -> List[Part]:
    # everything about it is as much smaller as the face it is for, and its nose follows the wearer's own: one length for all stood four
    # centimetres off a woman's face, and on a man had a nose on top of his nose
    k = face_length()
    plan = lambda z: (k * interp(z / k, [(0.02, 0.0870), (-0.02, 0.0875), (-0.06, 0.0830), (-0.10, 0.070), (-0.13, 0.058)]), k * interp(z / k, [(0.02, 0.112), (-0.02, 0.114), (-0.06, 0.117), (-0.10, 0.117), (-0.13, 0.112)]))
    # its upper edge comes down from the bridge of the nose under each eye and goes up again to the temple; its foot follows the jaw
    top = lambda x: k * interp(abs(x) / k, [(0.0, 0.004), (0.010, 0.000), (0.020, -0.0145), (0.034, -0.0200), (0.052, -0.0155), (0.070, -0.0030), (0.088, 0.0100), (0.105, 0.0200)])
    bot = lambda x: k * interp(abs(x) / k, [(0.0, -0.1260), (0.030, -0.1225), (0.060, -0.1080), (0.085, -0.0850), (0.105, -0.0560)])
    f = Visor(sk, top, bot, plan, lambda v: k * (0.104 - 0.010 * v), 47, 31, dense=0.10)

    def short_of(P: np.ndarray, gap: float) -> np.ndarray:
        """How much further out each point has to be to stand `gap` before the face."""
        need = np.zeros(P.shape[:2])
        for i in range(f.rows):
            for j in range(f.cols):
                t = core.BVH.ray_cast(P[i, j] + f.N[i, j] * 0.030, -f.N[i, j], maxd=0.045)
                need[i, j] = max(0.0, 0.030 - t + gap) if t is not None else 0.0
        return need

    # it is beaten to clear the face everywhere (the temple is wider than an ellipse), except the nose, which has its own ridge
    ax = np.abs(f.S) / k
    need = short_of(f.P, 0.0050) * (1.0 - smooth(0.030, 0.022, ax) * smooth(-0.054, -0.047, f.Z / k))
    out = need.copy()
    for _ in range(10):
        out = np.maximum(grid_blur(out[..., None], False, 1)[..., 0], need)
    f.P = f.P + f.N * out[..., None]
    # and at the bridge it is brought in to the wearer's own: the shell is an oval, and there it stood two centimetres off, a tube seen from the side
    jm = f.cols // 2
    back = np.zeros(f.rows)
    for i in range(f.rows):
        t = core.BVH.ray_cast(f.P[i, jm] + f.N[i, jm] * 0.002, -f.N[i, jm], maxd=0.045)
        back[i] = max(0.0, t - 0.0025) if t is not None else 0.0
    back *= smooth(-0.036, -0.018, f.Z[:, jm] / k)
    for _ in range(3):
        back[1:-1] = 0.25 * back[:-2] + 0.5 * back[1:-1] + 0.25 * back[2:]
    f.P = f.P - f.N * (back[:, None] * smooth(0.034, 0.006, ax))[..., None]
    own = short_of(f.P, 0.0055)[:, jm] / k
    zm = f.Z[:, jm] / k
    least = 0.0050 + 0.0050 * np.clip((0.006 - zm) / 0.045, 0.0, 1.0)
    ridge_h = np.where(zm > -0.0385, np.maximum(own, least), 0.0)
    ridge_h = np.where(zm > -0.0385, ridge_h, ridge_h.max())
    for _ in range(4):
        ridge_h[1:-1] = 0.25 * ridge_h[:-2] + 0.5 * ridge_h[1:-1] + 0.25 * ridge_h[2:]
    nose_h = lambda z: np.interp(-z, -zm, ridge_h)
    m = half_face(f.S / k, f.Z / k, nose_h)
    H = m["H"] * k
    # what still comes too near beside the ridge (the wings of a broad nose)
    rest = short_of(f.P + f.N * H[..., None], 0.0030)
    more = rest.copy()
    for _ in range(3):
        more = np.maximum(grid_blur(more[..., None], False, 1)[..., 0], rest)
    f.P = f.P + f.N * more[..., None]
    pt = f.part(name, wide(iron("bn_iron"), True), H, lip=0.010)

    def fn(s: Strip) -> None:
        x, z = f.on(s)
        q = half_face(x / k, z / k, nose_h)
        q = {key: v * k for key, v in q.items()}
        s.put(np.ones_like(s.h), "bn_iron", rough=0.40, metal=1.0, weave=0.0)
        s.h[:] = 0.0
        s.threads = 0.15
        f.shade(s, q["H"].astype(np.float32))
        # forge black in the hollows, bare where cloth and fingers rub it
        n = s.fbm(91, 9, 7, 4)
        hi = smooth(0.0035, 0.0140, q["H"])
        s.put(smooth(0.42, 0.70, n) * (1.0 - 0.8 * hi) * 0.8, "bn_iron_dk", rough=0.56, weave=0.0)
        s.put(hi * 0.55, "#77757a", rough=0.30, weave=0.0)
        s.put(smooth(0.60, 0.78, s.fbm(93, 14, 11, 3)) * 0.35, "#4a2f22", rough=0.70, metal=0.45, weave=0.0)
        s.put(s.aa(q["line"]), "#070608", rough=0.8, metal=0.0, weave=0.0, ao=0.4)
        s.put(s.aa(q["ring"]), tint=0.45, h=-0.0005)
        s.put(s.aa(q["holes"]), "#060507", rough=0.9, metal=0.0, weave=0.0, ao=0.3, h=-0.0008)
        s.put(s.aa(np.abs(q["holes"]) - 0.0007), tint=1.35)
        s.put(s.aa(q["ninth"]), "bn_iron_dk", rough=0.34, metal=1.0, weave=0.0)
        # the border: a raised band, a rivet every three fingers
        d = np.minimum(np.minimum(s.y, s.yb), np.minimum(s.u, 1.0 - s.u) * s.circ)
        s.put(s.aa(np.abs(d - 0.0110) - 0.0008), tint=0.40, h=-0.0006)
        s.put(s.aa(d - 0.0105), tint=1.12, h=0.0008)
    paint(pt, fn)
    return [paint(f.lining(f"{name}_in", P("bn_lac", 0.02, fabric="cloth.wool.fulled"), pt), dark), pt]


def sworn_head(g: str, label: str) -> Dict[str, Any]:
    sk = hg.Skull()
    up = float(sk.H) / 0.21
    dk, tb_, hi = wool("bn_wool_dk"), wool("bn_turban"), wool("bn_turban_hi")
    hood = face_wrap(f"{g}_mask_hood", wide(dk), sk, -0.070 * up, 0.020 * up, 0.030 * up, core.TOP - 0.050, off=0.0045, loose=0.0060, fall=0.80, chin=2.6, rows=18, rolls=4, roll=0.0028, seed=57, own=True, shut=2.2)
    paint(hood, flat(0.88), furrows(58, 7.0, 0.0017, 1.30, 0.58, 1.2))
    tb = turban(f"{g}_mask_turban", sk, [wide(tb_), wide(hi)], n=6, height=0.112, lift=0.010, base=0.0135, bulge=0.030, cross=1.0, back=0.034, thick=0.0085, crown=0.030, p_crown=wide(tb_), seed=8, fine=3.0)
    mask = iron_half_mask(f"{g}_mask_iron", sk)
    up = face_length()
    return piece(f"{g}_mask", f"{label} Iron Half-Mask and Low Black Turban", "head", [hood, mask[0]] + tb + [mask[1]], covers_hair=True, covers_face=True, under=under_mask(up), gone=EARS + ("Human.lips",))


def under_mask(up: float) -> Callable[[np.ndarray], np.ndarray]:
    """The nose, the mouth and the chin under a half-mask, the back of the head and the neck under a hood. The sides of the jaw stay drawn: the figure's
    own mouth, a red ball behind the lips, shows in the slit between mask and hood when he turns his head and nothing stands before it."""
    def fn(c: np.ndarray) -> np.ndarray:
        z = c[:, 2] - float(hg.Skull().c(hg.Skull().f_eyes)[2])
        y = c[:, 1] - float(core.J("Head")[1])
        return (c[:, 2] > core.TOP - 0.07) & (((z < -0.034 * up) & (z > -0.110 * up) & (y < -0.080 * up)) | (y > -0.020) | (c[:, 2] < core.TOP + 0.004) | (z < -0.105 * up) & (y > -0.062 * up))
    return fn


def under_wound(up: float) -> Callable[[np.ndarray], np.ndarray]:
    """The back of the head and the neck under a cloth wound round a bare face."""
    def fn(c: np.ndarray) -> np.ndarray:
        z = c[:, 2] - float(hg.Skull().c(hg.Skull().f_eyes)[2])
        y = c[:, 1] - float(core.J("Head")[1])
        return (c[:, 2] > core.TOP - 0.07) & ((y > -0.016) | (z < -0.132 * up) | (z < -0.105 * up) & (y > -0.050 * up))
    return fn


def build_sworn(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    g = f"bdt_{s}_bf11_sworn"
    lb = "Black Ninth Sworn Monk's"
    w, wd, wl = wool("bn_wool"), wool("bn_wool_dk"), wool("bn_wool_lt")
    r = robe(g, wide(w), wide(wl), ease=0.022, blouse=0.015, neck=0.004, hood=0.004)
    tr, slv, cl = r["tr"], r["slv"], r["col"]
    paint(tr, drape(201, 12, 0.0032, 1.28, 0.62, start=0.5), r["neck"])
    for k, q in enumerate(slv):
        paint(q, flat(0.86), drape(203 + k, 7, 0.0034, 1.30, 0.58, start=0.35))
    paint(cl, flat(0.74), stitched_wool("bn_wool_dk"), r["edge"])
    sk = robe_skirt(f"{g}_skirt_tube", wide(w, True), core.ANKLE + 0.050, cols=96, rows=21, folds=24, fold=(0.002, 0.018), kind="knife", flare=(0.076, 0.092, 0.106), slant=over_instep(0.026))
    paint(sk, grid_folds(1.36, 0.46), drape(207, 26, 0.0026, 1.18, 0.72), threads(8))
    bts = long_boots(f"{g}_boots", felt("bn_lac_hi"), felt("bn_wool_dk"))
    trs = legs_under(g, wd, sk, bts)
    gir = girdled(r, wide(wl), knot_at=None)
    paint(gir[0], flat(0.82), furrows(209, 10.0, 0.0018, 1.30, 0.55))
    at, out = on_grid(gir[0], A, 6)
    pl = plaque(f"{g}_robe_plaque", wide(iron()), at + out * 0.004, out, 0.034)
    paint(pl, wheel_plate("#6a676c"))
    ck = cloak(f"{g}_cloak_sheet", wide(wd, True), [tr, *slv, sk], core.ANKLE + 0.150, cols=47, rows=34, folds=15.0, fold=(0.004, 0.024), uneven=9)
    paint(ck, flat(0.92), grid_folds(1.34, 0.50), drape(213, 20, 0.0028, 1.16, 0.76, start=0.15), cloak_edge())
    # the collar of lacquer: three rings of plates laced one under the other, a finger lower in front
    go = laid_over(ck, [tr, *slv, cl], lambda on: mantle(f"{g}_robe_gorget", wide(lac(), True), on, lambda q: 0.116 + 0.024 * math.cos(q) ** 2, rows=16, cols=64, clear=0.0080, neck=0.016, lames=3, step=0.0066,
                start=0.034, smoothing=6, span=4, follow=[tr, *slv]))
    paint(go, hoops(3, 15.0 / 16.0))
    nc = neck_cloth(f"{g}_robe_neckcloth", wide(wool("bn_turban")), [tr, *slv, cl, sheet_top(ck, 4), go], [tr], reach=0.052, rise=0.026, neck=0.008, seed=215)
    gl = glove_pair(f"{g}_guards", P("bn_wool_dk", 0.04, fabric="leather.polished"), f0=0.62)
    br = [bracer(f"{g}_guards_bracer_{q.side}", wide(lac()), L if q.side == "L" else R, [q], f0=0.24, f1=0.96, clear=0.0070) for q in slv]
    for b in br:
        paint(b, splints(9, line=None))
    sink([tr, *slv], [go, ck_top(ck)])
    ents = [sworn_head(g, lb),
            piece(f"{g}_robe", f"{lb} Black Robe, a Collar of Lacquer and the Turned Wheel in Iron", "torso", r["parts"] + gir + [go, nc, pl], clearcoat=[0.85, 0.12], under=under_robe),
            piece(f"{g}_skirt", f"{lb} Robe Skirt, Eight Threads in the Hem", "legs", [sk] + trs, legged=True, feet_out=True, under=in_shoes(bts, True)),
            piece(f"{g}_cloak", f"{lb} Pleated Black Cloak", "back", [ck], feet_out=True, over_robe=OVER_ROBE, over_arms=[0.010, 0.010], detail_layer=-1.0),
            piece(f"{g}_guards", f"{lb} Lacquered Forearms", "gloves", gl + br + [bore(b) for b in br], clearcoat=[0.85, 0.12], under=under_glove(0.62)),
            piece(f"{g}_boots", f"{lb} Black Felt Boots", "feet", bts, under=in_shoes(bts))]
    return ents, {"bf11_sworn": {"head": f"{g}_mask", "torso": f"{g}_robe", "gloves": f"{g}_guards", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{g}_cloak"}}


def cloak_edge(col: Any = "bn_wool_lt", w: float = 0.022, line: Any = None) -> Callable[[Strip], None]:
    """A plain band of closer cloth round a cloak."""
    def fn(s: Strip) -> None:
        d = np.minimum(np.minimum(s.u, 1.0 - s.u) * s.circ, s.yb)
        s.put(s.aa(np.maximum(d - w, 0.003 - d)), col, rough=0.78, weave=0.4, h=0.0008)
        s.put(s.aa(np.abs(d - w) - 0.0008), tint=0.45)
        if line is not None:
            s.put(s.aa(np.abs(d - w - 0.0035) - 0.0010), line, rough=0.40, metal=0.85, h=0.0006, weave=0.0)
    return fn


def hoops(n: int, body: float = 1.0, lace: Any = "bn_silk_hi", line: Any = "bn_gilt_dk", pitch: float = 0.052) -> Callable[[Strip], None]:
    """Lames bent all the way round and lacquered smooth, each hung from the one over it on short cords: a throat guard that is three black lines of
    light. `body`: how much of the strip is lames (the rest is the last one's edge)."""
    def fn(s: Strip) -> None:
        q = s.v / body * n
        k = np.minimum(np.floor(q), n - 1)
        t = q - k                                                   # 0 under the lame above .. 1 its own lower edge
        h = s.L * body / n
        yb = (1.0 - t) * h
        lacquer("bn_lac", 0.15, wear=0.15, seed=211)(s)
        s.threads = 0.0
        s.h += (0.0011 * np.sqrt(np.clip(1.0 - ((yb - 0.0045) / 0.0045) ** 2, 0.0, 1.0)) * (yb < 0.009)).astype(np.float32)          # a rolled lip
        s.put(s.aa(yb - 0.0090), "bn_lac_hi", rough=0.14, weave=0.0)
        s.put(s.aa(np.abs(yb - 0.0105) - 0.0009), line, rough=0.34, metal=0.9, weave=0.0, h=0.0004)
        s.put(np.clip(1.0 - t * h / 0.0055, 0.0, 1.0) * (k > 0), tint=0.18, ao=0.4)
        m = max(8, int(round(float(s.circ.mean()) / pitch)))
        x = np.abs(((s.u * m + 0.5 * (k % 2.0)) % 1.0) - 0.5) * s.circ / m
        for off in (0.0030,):
            d = np.maximum(np.abs(x - off) - 0.0015, np.abs(t * h - 0.0085) - 0.0085)
            s.put(s.aa(d) * (k > 0), lace, rough=0.62, metal=0.0, weave=0.0, h=0.0011)
    return fn


# ---- the ronin: a road warden nobody paid ----------------------------------------------------------------------
def build_ronin(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Strongbow's own coat, closed the way the world closes one, dipped once to the ribs and hung up wet; the badge cut out of the breast; one
    lamellar shoulder of the road's iron; half a cloak of yak felt slung from the other."""
    g = f"bdt_{s}_bf11_ronin"
    lb = "Black Ninth Ronin Warden's"
    blue, blue_dk, blk = wool("bn_warden", 0.08), wool("bn_warden_dk", 0.08), wool("bn_wool")
    r = robe(g, wide(blue, True), wide(blue_dk), shirt="bn_raw_dk", inner="#24292e", mirror=True, ease=0.023, blouse=0.012)
    tr, slv, cl = r["tr"], r["slv"], r["col"]
    z_dip = core.CHEST - 0.075 * tall()

    def tide(pt: Part) -> Callable[[Strip], np.ndarray]:
        return lambda q: q.grid(pt.P[:, :, 2]) - z_dip - 0.018 * np.sin(q.grid(np.arctan2(pt.P[:, :, 0], pt.P[:, :, 1] - 0.02)) * 2.0 + 0.8)

    paint(tr, drape(301, 11, 0.0030, 1.18, 0.68, start=0.5), worn(302, 0.4), r["neck"], badge_hole(tr, 0.835 * A, core.CHEST - 0.004 * tall(), 0.0275), brink(tide(tr)))
    for k, q in enumerate(slv):
        paint(q, drape(303 + k, 7, 0.0032, 1.18, 0.66, start=0.35), worn(305 + k, 0.4), brink(lambda t: t.yb - 0.120, seed=307 + k))
    paint(cl, flat(0.84), stitched_wool("#1f262d"), brink(tide(cl), seed=309), r["edge"])
    sk = robe_skirt(f"{g}_skirt_tube", wide(blk, True), core.KNEE - 0.045 * tall(), cols=80, rows=19, folds=10, fold=(0.002, 0.017), kind="soft", flare=(0.044, 0.066, 0.078), seed=31, lap=(1.12 * A, 0.0065))
    paint(sk, grid_folds(1.24, 0.60), drape(311, 18, 0.0034, 1.18, 0.66, start=0.35), dye(312, "bn_warden_dk", 0.55), lap_edge(1.12 * A, 1.10 * A, 0.024, "bn_wool_lt", rough=0.84, side=-1.0),
          border(0.012, 0.0016, "#0f0e11", h=-0.0006), hem_dirt(0.12, "#3b342c"))
    bts = boots(f"{g}_boots", P("bn_lac", 0.04, fabric="leather.polished"), P("bn_wood_dk", 0.06, fabric="leather.polished"), top=0.86, ease_top=0.0120,
                                                                        cuff_paint=felt("bn_yak"), wraps=2, wrap_paint=P("bn_lac", 0.04, fabric="leather.polished"))
    for q in bts:
        if "_shaft_" in q.name or "_foot_" in q.name:
            paint(q, boot_leather())
        elif "_cuff_" in q.name or "_wrap" in q.name:
            clear_of(q, [b for b in bts if "_shaft_" in b.name and b.side == q.side][0])
    trs = legs_under(g, wool("bn_warden_dk"), sk, bts, bag=0.018)
    be = sash(f"{g}_robe_belt", wide(P("bn_lac", 0.04, fabric="leather.polished")), [tr, cl], core.WAIST - 0.056, core.WAIST + 0.012, turns=1, depth=0.0030, clear=0.0105)
    be.follow = [tr]
    paint(be, belt_leather())
    at, out = on_grid(be, A, 2)
    bk = slab(f"{g}_robe_buckle", wide(iron()), at + out * 0.0055, out, np.array([0.0, 0.0, 1.0]), 0.054, 0.060, 0.0075, "Hips")
    paint(bk, buckle())
    # the shoulder that takes the blows: iron plates on the left, a strap across the breast to the other side
    sl = [q for q in slv if q.side == "L"][0]
    la = shoulder_lames(f"{g}_robe_shoulder", wide(iron()), L, [tr, sl], n=5, t0=-0.082, t1=0.150, spread=(1.66, 1.30), clear=0.0115, step=0.0070, grow=0.014, cols=24, follow=[tr, sl])
    for k, q in enumerate(la):
        paint(q, lamellae(0.0170, 0.05, rows=1, face="bn_iron", rough=0.40, lace="bn_raw_dk", metal=1.0, under="bn_iron_dk", seed=320 + k), rust(330 + k))
    st = strip_on(f"{g}_robe_strap", [(0.66 * A, core.CHEST + 0.070 * tall()), (0.80 * A, core.CHEST + 0.054 * tall()), (1.00 * A, core.CHEST + 0.048 * tall()), (1.16 * A, core.CHEST + 0.052 * tall()),
                                      (1.30 * A, core.CHEST + 0.040 * tall())], 0.022, wide(P("bn_lac", 0.04, fabric="leather.polished")), [tr, cl], n=30, lift=0.0052, rows=5)
    paint(st, belt_leather(studs=False))
    way = [(1.15 * A, core.CHEST + 0.030), (1.22 * A, core.SHOULDER - 0.034), (1.34 * A, core.TOP - 0.092), (1.50 * A, core.TOP - 0.080), (1.70 * A, core.TOP - 0.084), (1.90 * A, core.SHOULDER - 0.004),
           (2.08 * A, core.CHEST + 0.030), (2.25 * A, core.CHEST - 0.040), (2.42 * A, core.CHEST - 0.105 - 0.2 * (1.0 - tall())), (2.52 * A, core.WAIST + 0.105 - 0.5 * (1.0 - tall()))]
    ck = cloak(f"{g}_felt_sheet", wide(felt("bn_yak"), True), [tr, *slv, sk], ragged(core.KNEE + 0.035 * tall(), 0.010, 33), top=[(-q, -x, d) for q, x, d in reversed(SLUNG)], line=roll_line(way, [tr, slv[1]]), cols=41, rows=26, folds=6.0,
               fold=(0.001, 0.021), uneven=12)
    paint(ck, grid_folds(1.20, 0.62), felted(), shag(341), cloak_edge("bn_felt", 0.016))
    ro = strip_on(f"{g}_robe_roll", way, [0.044, 0.084, 0.112, 0.122, 0.118, 0.104, 0.090, 0.080, 0.070, 0.052], wide(felt("bn_yak")), [tr, slv[1], sheet_top(ck)], n=96,
                  lift=[0.006, 0.010, 0.013, 0.014, 0.013, 0.011, 0.010, 0.009, 0.008, 0.006], rows=13, pleats=2.0, pleat=0.0110, heavy=4)
    ro.follow, ro.even_w, ro.is_roll = [tr, slv[1]], 2, True
    paint(ro, long_pleats(2.0, 0.93), felted(), shag(342))
    # against the road's dust: the same black cloth as the cap's, twice round the neck
    nc = neck_cloth(f"{g}_robe_neckcloth", wide(wool("bn_turban")), [tr, slv[0], slv[1], cl, sheet_top(ck, 4)], [tr])
    cd = fit(f"{g}_robe_cord", P("bn_rope", 0.05, fabric="straw.plaited"), [tr, cl], [(1.16 * A, core.CHEST + 0.030), (1.00 * A, core.CHEST - 0.036), (0.84 * A, core.CHEST - 0.074), (0.66 * A, core.WAIST + 0.105), (0.54 * A, core.WAIST + 0.095)],
             0.0046, lift=0.0065, n=44)
    paint(cd, laid(0.012, "bn_rope"))
    tuck(ck, [ro])
    sink([tr, *slv], la + [ro, ck_top(ck)])
    ents = [ronin_head(g, lb),
            piece(f"{g}_coat", f"{lb} Coat, Dipped Once, the Badge Cut Out; One Lamellar Shoulder", "torso", r["parts"] + [be, bk] + la + [st, ro, cd, nc], under=under_robe),
            piece(f"{g}_skirt", f"{lb} Coat Skirts, Blacked, and Riding Trousers", "legs", [sk] + trs, legged=True),
            piece(f"{g}_felt", f"{lb} Half Cloak of Yak Felt", "back", [ck], over_robe=OVER_ROBE, over_arms=[0.0, 0.008]),
            piece(f"{g}_gloves", f"{lb} Riding Gloves", "gloves", glove_pair(f"{g}_gloves", P("bn_wood_dk", 0.05, fabric="leather.polished"), f0=0.56, rough=0.58), under=under_glove(0.56)),
            piece(f"{g}_boots", f"{lb} Tall Riding Boots", "feet", bts)]
    return ents, {"bf11_ronin_warden": {"head": f"{g}_cap", "torso": f"{g}_coat", "gloves": f"{g}_gloves", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{g}_felt"}}


def badge_hole(tr: Part, a0: float, z0: float, r: float) -> Callable[[Strip], None]:
    """Where the badge was: the cloth it kept the sun off still blue round a hole hacked with a knife, the raw lining in it, the old stitches' holes."""
    def fn(s: Strip) -> None:
        x, y = s.x(a0 / TAU), z0 - s.grid(tr.P[:, :, 2])
        rr = np.hypot(x / r, y / (1.22 * r))
        jag = (s.fbm(351, 90, 40, 2) - 0.5) * 0.36
        d = (rr - 1.0 + jag) * r
        s.put(s.aa((rr - 1.42) * r, soft=0.003), "#31475f", weave=0.8)
        for k in range(16):
            q = TAU * (k + 0.3) / 16.0
            s.put(s.aa(np.hypot(x - 1.27 * r * math.sin(q), y - 1.27 * 1.22 * r * math.cos(q)) - 0.0013), "#0d0c0e", weave=0.0, h=-0.0006)
        m = s.aa(d)
        s.put(m, "bn_raw", rough=0.92, weave=0.9, h=-0.0022)
        s.put(m * np.clip(1.0 + d / 0.0055, 0.0, 1.0), tint=0.40, ao=0.5)
        fr = s.aa(np.abs(d) - 0.0016) * (np.sin(np.arctan2(y, x) * 44.0) > 0.0)
        s.put(fr, "#7d8a96", rough=0.9, weave=0.0)
    return fn


def rust(seed: int, amount: float = 0.55) -> Callable[[Strip], None]:
    def fn(s: Strip) -> None:
        m = smooth(0.56, 0.80, s.fbm(seed, 11, 6, 4)) * amount
        s.put(m, "#5a3422", rough=0.80, metal=0.25, weave=0.0)
    return fn


def shag(seed: int) -> Callable[[Strip], None]:
    """Yak hair standing out of a felt: coarse locks, all one way down, none as long or as wide as the next."""
    def fn(s: Strip) -> None:
        n = max(8, int(float(s.circ.mean()) / 0.013))
        f = np.zeros_like(s.h)
        for k, (a, b) in enumerate(((n, 9), (int(1.7 * n), 15), (int(2.9 * n), 22))):
            f += (s.noise(seed + 3 * k, a, b) - 0.5) * (1.0, 0.8, 0.6)[k]
        s.h += (0.0016 * f).astype(np.float32)
        s.alb *= np.clip(1.0 + 0.62 * f, 0.4, 1.7)[..., None].astype(np.float32)
    return fn


def boot_leather(col: Any = "bn_wood_dk", seed: int = 365) -> Callable[[Strip], None]:
    """Boots that have walked a road for six years: sunk into broad folds over the ankle, creased where the toes bend, rubbed pale, earth up from the
    sole. (Fine cracks drew themselves as the borders of a map: a boot has few pixels to a hand.)"""
    def fn(s: Strip) -> None:
        n, m = s.fbm(seed, 5, 5, 3), s.fbm(seed + 1, 3, 4, 2) - 0.5
        y, z = s.grid(s.part.P[:, :, 1]), s.grid(s.part.P[:, :, 2])
        s.put(np.ones_like(s.h), col, rough=0.50, metal=0.0, weave=0.15)
        s.put(smooth(0.42, 0.72, n) * 0.5, "#6b5038", rough=0.66, weave=0.0)
        if "_shaft_" in s.part.name:
            on = smooth(core.ANKLE - 0.005, core.ANKLE + 0.045, z) * smooth(core.ANKLE + 0.230, core.ANKLE + 0.110, z)
            w = np.sin(TAU * (z / 0.040 + 1.3 * m + 0.12 * np.sin(TAU * s.u + 0.8)))
        else:
            yt = float(core.J("LeftToeBase")[1])
            on = np.exp(-((y - yt - 0.006) / 0.020) ** 2) * smooth(0.022, 0.050, z)
            w = np.sin(TAU * ((y - yt) / 0.015 + 0.7 * m))
        s.put(np.clip(-w, 0.0, 1.0) * on * 0.38, tint=0.50, rough=0.66)
        s.put(np.clip(w, 0.0, 1.0) * on * 0.24, "#7a5c40", rough=0.46)
        s.h += (0.0016 * w * on).astype(np.float32)
        s.put(smooth(0.058, 0.010, z) * smooth(0.25, 0.65, n) * 0.8, "#5d4d3a", rough=0.92, weave=0.0)
    return fn


def belt_leather(studs: bool = True) -> Callable[[Strip], None]:
    """A broad old belt: edges beaded and rubbed brown, iron studs in a row."""
    def fn(s: Strip) -> None:
        n = s.fbm(361, 14, 4, 4)
        s.put(np.ones_like(s.h), "#1c1917", rough=0.42, metal=0.0, weave=0.0)
        s.put(smooth(0.50, 0.76, n) * 0.6, "#3d2b20", rough=0.55, weave=0.0)
        d = np.minimum(s.y, s.yb) - getattr(s.part, "wall", 0.0)
        s.put(s.aa(d - 0.0045), "#4a3527", rough=0.55, h=0.0010, weave=0.0)
        s.put(s.aa(np.abs(d - 0.0075) - 0.0007), tint=0.4, h=-0.0006)
        if studs:
            pitch = 0.030
            k = max(4, int(round(float(s.circ.mean()) / pitch)))
            x = ((s.u * k) % 1.0 - 0.5) * s.circ / k
            r = np.hypot(x, s.y - 0.5 * s.L)
            s.put(s.aa(r - 0.0062), "bn_iron", rough=0.38, metal=1.0, weave=0.0, h=0.0014)
            s.h += (0.0014 * np.clip(1.0 - (r / 0.0062) ** 2, 0.0, 1.0)).astype(np.float32)
            s.put(s.aa(np.abs(r - 0.0072) - 0.0008), tint=0.35)
    return fn


def buckle() -> Callable[[Strip], None]:
    """A plain iron buckle seen from in front: a frame, a tongue."""
    def fn(s: Strip) -> None:
        s.put(np.ones_like(s.h), "bn_iron", rough=0.40, metal=1.0, weave=0.0)
        # the block's face is the part of the strip whose way out is forward: a hollow between frame and tongue
        x = np.abs(((s.u - 0.70) + 0.5) % 1.0 - 0.5) * s.circ
        y = np.abs(s.v - 0.5) * s.L
        d = np.maximum(x - 0.0165, y - 0.0195)
        s.put(s.aa(d), "#131113", rough=0.7, metal=0.0, weave=0.0, h=-0.0015, ao=0.5)
        s.put(s.aa(np.maximum(x - 0.0200, np.abs(y) - 0.0032)), "#5b595d", rough=0.34, metal=1.0, weave=0.0, h=0.0010)
        rust(363, 0.35)(s)
    return fn


def ronin_head(g: str, label: str) -> Dict[str, Any]:
    """The warden's own spired cap of iron, eight plates and a spike, with three yards of black wound round it. His face is bare: he has not
    earned a mask."""
    sk = hg.Skull()
    k = float(sk.H) / 0.21
    c = sk.c(sk.f_brow)
    n, rows = 48, 19
    az = np.linspace(0.0, TAU, n, endpoint=False)
    z0, z1 = float(c[2]) + 0.030 * k, float(sk.c(1.0)[2]) + 0.128 * k
    base = head_rings(sk, np.array([float(c[2]) + 0.012 * k]), az)[0]
    prof = [(0.0, 1.00), (0.10, 1.010), (0.22, 0.985), (0.34, 0.91), (0.45, 0.79), (0.55, 0.63), (0.63, 0.47), (0.70, 0.32), (0.76, 0.205), (0.815, 0.135), (0.835, 0.115), (0.850, 0.185), (0.872, 0.205), (0.894, 0.180),
            (0.908, 0.105), (0.94, 0.075), (0.97, 0.045), (0.99, 0.018), (1.0, 0.004)]
    Q = np.zeros((rows, n, 3))
    for i, (t, q) in enumerate(prof):
        rr = (base + 0.0150) * min(1.0, q)
        round_ = float(np.mean(base)) + 0.0150
        w = float(smooth(0.25, 0.72, t))
        rr = rr * (1.0 - w) + round_ * q * w
        fl = 1.0 + 0.016 * (np.abs(np.cos(4.0 * az)) - 0.6) * (1.0 - w)
        Q[i] = np.stack([c[0] + np.sin(az) * rr * fl, c[1] - 0.010 * t - np.cos(az) * rr * fl, np.full(n, z0 + (z1 - z0) * t)], 1)
    cap = Part(f"{g}_cap_iron", Q[::-1], True, ["head"] * rows, wide(iron(), True), rigid_joint="Head", role="headgear")
    cap.no_conform, cap.seat = True, False

    def plates(s: Strip) -> None:
        x = (((s.u * 8.0 + 0.5) % 1.0) - 0.5) * s.circ / 8.0
        s.put(np.ones_like(s.h), "bn_iron", rough=0.40, metal=1.0, weave=0.0)
        s.put(smooth(0.45, 0.70, s.fbm(371, 9, 7, 4)) * 0.7, "bn_iron_dk", rough=0.55, weave=0.0)
        body = (s.v > 0.42).astype(np.float32)
        rib = s.aa(np.abs(x) - 0.0058) * body
        s.put(rib, "#5b5046", rough=0.36, metal=1.0, weave=0.0, h=0.0014)
        s.put(s.aa(np.abs(np.abs(x) - 0.0064) - 0.0007) * body, tint=0.35)
        rv = np.hypot(x, ((s.y / 0.022) % 1.0 - 0.5) * 0.022) - 0.0023
        s.put(s.aa(rv) * body, "#8a8078", rough=0.32, metal=1.0, weave=0.0, h=0.0012)
        rust(373, 0.6)(s)

    paint(cap, plates)
    p1, p2 = wool("bn_turban"), wool("bn_turban_hi")
    tb = turban(f"{g}_cap", sk, [wide(p1), wide(p2)], n=4, height=0.074, lift=0.004, base=0.0165, bulge=0.020, cross=1.15, back=0.022, thick=0.0090, crown=0.010, p_crown=p1, seed=17, fine=3.0)[1:]
    # the end of it hangs down behind, over the neck
    return piece(f"{g}_cap", f"{label} Spired Iron Cap, Wound with Black", "head", [cap] + tb, covers_hair=True)


# ---- the Shadow --------------------------------------------------------------------------------------------------
def matt(c: Any = "bn_matt") -> Dict[str, Any]:
    return P(c, 0.05, fabric="cloth.cotton.muslin")


def strands(seed: int = 5, col: Any = "bn_yak", pale: Any = "#4c423a") -> Callable[[Strip], None]:
    """Combed yak hair, let hang: it takes the light in single hairs."""
    def fn(s: Strip) -> None:
        n = s.noise(seed, 9, 1)
        x = s.u * float(s.circ.mean())                      # not the width at this height: the hairs would run aslant where the sheet widens
        f = np.sin(TAU * (x / 0.0060 + 0.5 * n)) * 0.45 + np.sin(TAU * (x / 0.0145 + 0.8 * s.noise(seed + 1, 7, 1) + 0.3)) * 0.70
        s.threads = 0.0
        s.put(np.ones_like(s.h), col, rough=0.84, metal=0.0, weave=0.0)
        s.put(np.clip(f - 0.35, 0.0, 1.0) * 0.40, pale, rough=0.74, weave=0.0)
        s.put(np.clip(-f - 0.10, 0.0, 1.0) * 0.8, "#0c0b0a", rough=0.9, weave=0.0, ao=0.6)
        s.h += (0.0005 * f).astype(np.float32)
    return fn


def shadow_head(g: str, label: str) -> Dict[str, Any]:
    sk = hg.Skull()
    up = float(sk.H) / 0.21
    sc = face_wrap(f"{g}_veil_scarf", wide(matt()), sk, -0.026 * up, 0.036 * up, 0.036 * up, core.TOP - 0.044 * up, off=0.0055, loose=0.0110, fall=0.42, chin=1.5, rows=18, rolls=5, roll=0.0046, seed=67)
    paint(sc, flat(0.92), furrows(68, 8.0, 0.0020, 1.34, 0.52, 1.3))
    tb = turban(f"{g}_veil_turban", sk, [wide(matt("bn_turban")), wide(matt("bn_matt"))], n=6, height=0.094, lift=0.012, base=0.0105, bulge=0.017, cross=1.05, back=0.032, thick=0.0062, crown=0.030,
                p_crown=wide(matt("bn_turban")), seed=21, fine=3.0, over=0.0026, dull=0.93)
    vl = hang_veil(f"{g}_veil_hair", wide(P("bn_yak", 0.06, fabric="cloth.tent.black")), sk, 0.034 * up, float(sk.c(sk.f_eyes)[2]) - 0.060 * up, 1.30, off=0.0085, away=0.02, rows=9, cols=81, on=[sc], folds=19.0, fold=(0.0004, 0.0030),
                   side_z=0.018, ragged=0.013, seed=23, tuck=0.004)
    paint(vl, strands(5))
    return piece(f"{g}_veil", f"{label} Yak-Hair Veil under a Tight Turban", "head", [sc] + tb + [vl], covers_hair=True, covers_face=True, under=under_hood, gone=FACE)


def build_shadow(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Matt black, close, nothing on it that rings or shines: a short tight coat, legs and arms bound, a scarf wound twice round the neck
    and long enough to be a cloak."""
    g = f"bdt_{s}_bf11_shadow"
    lb = "Black Ninth Shadow's"
    m, m2 = matt(), matt("bn_wool_lt")
    r = robe(g, wide(m), wide(m2), shirt=None, inner="bn_matt", ease=0.0200, blouse=0.004, z_bot=core.WAIST - 0.046)
    tr, slv, cl = r["tr"], r["slv"], r["col"]
    for q in slv:
        cut_short(q, 0.40)
    paint(tr, flat(0.92), drape(401, 10, 0.0024, 1.34, 0.55, start=0.6), r["neck"])
    for k, q in enumerate(slv):
        paint(q, flat(0.92), drape(403 + k, 7, 0.0026, 1.30, 0.58, start=0.35))
    paint(cl, flat(0.90), stitched_wool("bn_wool_dk"))
    sk = robe_skirt(f"{g}_skirt_tube", wide(m, True), core.KNEE + 0.155 * tall(), cols=80, rows=17, folds=10, fold=(0.002, 0.014), kind="soft", flare=(0.034, 0.050, 0.058), seed=41)
    paint(sk, flat(0.92), grid_folds(1.36, 0.48), drape(405, 18, 0.0030, 1.24, 0.62, start=0.4), threads(8, up=0.012, pitch=0.0105, w=0.0015, k=0.50))
    bts = bound_boots(f"{g}_boots", m, felt("bn_wool_dk"))
    trs = legs_under(g, m, sk, bts, bag=0.002, ease=0.0068, spare=None)      # close: a thigh lifted in a fighting stance came through the short skirt
    for q in trs[1:]:
        paint(q, flat(0.92), drape(407, 6, 0.0026, 1.26, 0.60, start=0.45))
    gir = sash(f"{g}_coat_sash", wide(m2), [tr, cl], core.WAIST - 0.052, core.WAIST + 0.030, turns=4, depth=0.0062, clear=0.0062)
    gir.follow = [tr]
    paint(gir, flat(0.90), furrows(409, 8.0, 0.0014, 1.28, 0.58))
    kn = knot(f"{g}_coat_knot", wide(m2), gir, 0.62 * A, size=0.040)
    # (just under the knee: a hand lower, the heel of every step caught its hem and crumpled it)
    ck = cloak(f"{g}_scarf_sheet", wide(m, True), [tr, *slv, sk], ragged(core.KNEE - 0.075 * tall(), 0.026, 43), top=[(-1.0, -0.116, 0.0), (-0.5, -0.060, 0.0), (0.0, 0.0, 0.0), (0.5, 0.060, 0.0), (1.0, 0.116, 0.0)],
               cut={"half": [(1.60, 0.118), (1.35, 0.130), (1.05, 0.165), (0.80, 0.205), (0.30, 0.265), (0.05, 0.285)], "depth": [(1.60, 0.08), (1.30, 0.120), (1.00, 0.165), (0.60, 0.250), (0.05, 0.370)],
                    "edge": [(1.60, 0.060), (1.30, 0.092), (1.00, 0.125), (0.60, 0.150), (0.05, 0.175)]},
               cols=41, rows=32, folds=8.0, fold=(0.002, 0.021), uneven=14)
    paint(ck, flat(0.92), grid_folds(1.36, 0.48), drape(411, 14, 0.0034, 1.18, 0.72, start=0.2), scarf_end())
    # the scarf's turns round the neck, down over the points of the shoulders
    nk = laid_over(ck, [tr, *slv, cl], lambda on: mantle(f"{g}_coat_scarf", wide(m), on, lambda q: spans(q) * (0.100 + 0.042 * math.cos(q) ** 2 + 0.012 * math.sin(q)), rows=13, cols=56, clear=lambda v: 0.0125 + 0.0075 * abs(math.sin(math.pi * 3.0 * v)) - 0.004 * v,
                smoothing=3, follow=[tr, *slv]))
    paint(nk, flat(0.92), furrows(413, 7.0, 0.0024, 1.34, 0.50, 1.0))
    arms = [glove(f"{g}_gloves", side, wide(m), P("bn_wool_dk", 0.04, fabric="leather.polished"), f0=0.18, off=0.0028, ease=0.0100, rows_arm=12, on=q) for side, q in zip((L, R), slv)]
    for k, q in enumerate(arms):
        paint(q[0], flat(0.92), bandage(0.027, 415 + k, edge=0.0017))
        for f in q[1:]:
            paint(f, flat(0.72, 0.0, "bn_wool_dk"))
    sink([tr, *slv], [nk, ck_top(ck)])
    ents = [shadow_head(g, lb),
            piece(f"{g}_coat", f"{lb} Close Coat and Wound Scarf, Matt Black", "torso", r["parts"] + [gir, kn, nk], under=under_robe),
            piece(f"{g}_skirt", f"{lb} Short Skirts, Eight Threads in the Hem, over Close Trousers", "legs", [sk] + trs, legged=True),
            piece(f"{g}_scarf", f"{lb} Scarf, as Long as a Cloak", "back", [ck], feet_out=True, over_robe=OVER_ROBE, over_arms=[0.0, 0.0], detail_layer=-1.0),
            piece(f"{g}_gloves", f"{lb} Bound Arms and Thin Gloves", "gloves", arms[0] + arms[1], under=under_glove(0.40)),
            piece(f"{g}_boots", f"{lb} Soft Boots, Bound", "feet", bts)]
    return ents, {"bf11_shadow": {"head": f"{g}_veil", "torso": f"{g}_coat", "gloves": f"{g}_gloves", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{g}_scarf"}}


def scarf_end() -> Callable[[Strip], None]:
    """The scarf's selvedges, and its hem let go to threads."""
    def fn(s: Strip) -> None:
        d = np.minimum(s.u, 1.0 - s.u) * s.circ
        s.put(s.aa(np.abs(d - 0.0075) - 0.0009), tint=0.5, h=-0.0004)
        f = np.sin(TAU * s.u * float(s.circ.mean()) / 0.0062 + 2.5 * s.noise(431, 40, 1))
        m = np.clip(1.0 - s.yb / (0.035 + 0.05 * s.fbm(432, 12, 1, 2)), 0.0, 1.0)
        s.put(m * np.clip(0.3 - f, 0.0, 1.0), tint=0.25, h=-0.0012, ao=0.5)
    return fn


def bound_boots(gid: str, p: Any, p_sole: Any, top: float = 0.82) -> List[Part]:
    """Split-less soft boots with the shin bound over them, ankle to calf."""
    out = boots(gid, p_sole, p, top=top, ease_top=0.0095)
    for q in out:
        if q.role == "shaft" or "shaft" in q.name:
            paint(q, flat(0.92), bandage(0.028, 441, edge=0.0019))
    return out


# ---- the Shadow as a pilgrim -------------------------------------------------------------------------------------
def eight_lay(pitch: float = 0.034, along: bool = False) -> Callable[[Strip], None]:
    """The cord of eight threads: one yarn of each Order's colour laid round each other. `along`: the cord runs down the strip, not across it."""
    def fn(s: Strip) -> None:
        t = (s.y / pitch + s.u) if along else (s.u * s.circ / pitch + s.v)
        k = np.floor((t % 1.0) * 8.0).astype(int) % 8
        f = (t * 8.0) % 1.0
        c = np.array([lin(f"bn_t{i}") * (0.95 if i < 7 else 0.80) for i in range(8)], np.float32)
        s.alb[:] = c[np.broadcast_to(k, s.h.shape)] * (0.45 + 0.65 * np.broadcast_to(np.sin(math.pi * f) ** 0.7, s.h.shape))[..., None]
        s.rgh[:], s.met[:] = 0.72, 0.0
        s.h += (0.0010 * np.sin(math.pi * f) ** 0.7).astype(np.float32)
        s.threads = 0.2
    return fn


def build_pilgrim(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """The kora pilgrim (qib_kora_pilgrim, yuni_qiblai_native.py) to the life: it wears that tier's own hat, hand wraps and pack, the same kit pieces, so
    it stays right if they change. The chuba is made here: the same wool, shawl, sash and gau, cut as a top and a skirt the cloth step can move, and the
    one thing wrong with it, the cord of eight threads knotted on the left. The boots are the pilgrim's own make too, to the thread, but for the red ring
    at their top, which the man's leg came through: widened here."""
    import yuni_qiblai_native as yq
    g = f"bdt_{s}_bf11_pilgrim"
    q = f"qbf_{s}_pilgrim"
    lb = "Black Ninth Shadow, a Pilgrim's"
    used = {k: v for k, v in yq.YQ_PATTERNS.items() if k in ("qbf_cholet", "qbf_prism_wheel", "qbf_khalat_wheel", "qbf_soundgrid", "qbf_peacock", "qbf_damsel_tap")}
    with lib.cultural_motif_scope(yq.YQ_HEX, used, custom_fn=yq.custom_yq_motif):
        white = P("qbf_kora_wool", 0.08, bands=[B("bottom", 0.0, 0.07, "qbf_cholet", "qbf_zen_saffron", "qbf_monk_maroon", 0.08)], fabric="cloth.wool.fulled")
        plain = P("qbf_kora_wool", 0.08, fabric="cloth.wool.fulled")
        maroon = P("qbf_monk_maroon", 0.06, bands=[B("bottom", 0.0, 0.08, "qbf_prism_wheel", "qbf_gilt_gold", "qbf_monk_maroon", 0.12)],
                   panels=[PN(0.08, 0.92, "qbf_khalat_wheel", "qbf_gilt_gold", "qbf_monk_maroon", 0.20)], fabric="cloth.brocade.damask")
        saffron = P("qbf_zen_saffron", 0.06, bands=[B("bottom", 0.0, 0.06, "qbf_soundgrid", "qbf_gilt_gold", "qbf_monk_maroon", 0.08)], fabric="cloth.silk.golden_cable")
        turq = P("qbf_prism_turq", 0.05, bands=[B("bottom", 0.0, 0.08, "qbf_peacock", "qbf_gilt_gold", "qbf_prism_turq", 0.12)], fabric="cloth.silk.shot")
        tr, slv = robe_top(f"{g}_chuba", wide(plain), ease=0.023, blouse=0.010, p_sleeve=white, z_bot=core.WAIST - 0.016)
        paint(tr, drape(501, 11, 0.0030, 1.08, 0.80, start=0.5), worn(502, 0.35, "#cdbf9f"))
        sk = robe_skirt(f"{g}_skirt_tube", wide(white, True), core.KNEE - 0.060, cols=80, rows=19, folds=10, fold=(0.002, 0.015), kind="soft", flare=(0.044, 0.066, 0.078), seed=51, hem=(3, 0.090))
        paint(sk, grid_folds(1.08, 0.78), drape(503, 16, 0.0030, 1.07, 0.80, start=0.3), worn(504, 0.35, "#cdbf9f"), hem_dirt(0.055, "#8a7452", k=0.40))
        shawl = mantle(f"{g}_chuba_shawl", maroon, [tr, *slv], lambda a: 0.116 + 0.014 * abs(math.cos(a)), rows=9, cols=60, clear=lambda v: 0.0120 - 0.003 * v, neck=0.014, folds=9.0, fold=0.004, follow=[tr, *slv])
        paint(shawl, grid_folds(1.10, 0.78))
        zen = strip_on(f"{g}_chuba_zen", [(1.30 * A, core.WAIST + 0.030), (1.16 * A, core.WAIST + 0.115), (1.00 * A, core.CHEST - 0.020), (0.85 * A, core.SHOULDER - 0.022), (0.70 * A, core.TOP - 0.088), (0.50 * A, core.TOP - 0.078),
                                          (0.28 * A, core.TOP - 0.080), (0.08 * A, core.SHOULDER - 0.004), (-0.10 * A, core.CHEST + 0.020), (-0.30 * A, core.CHEST - 0.060), (-0.50 * A, core.WAIST + 0.090), (-0.66 * A, core.WAIST + 0.035)],
                       0.064, wide(saffron), [tr, *[q_ for q_ in slv if q_.side == "L"], shawl], n=96, lift=0.0055, rows=9, pleats=2.0, pleat=0.0040)
        zen.even_w = 2
        paint(zen, long_pleats(2.0, 0.42))
        be = sash(f"{g}_chuba_belt", wide(maroon), [tr, zen], core.WAIST - 0.040, core.WAIST + 0.024, turns=2, depth=0.0055, clear=0.0070)
        be.follow = [tr]
        at, out = lib.anchor_on_part([tr, shawl, zen], [0.0, -0.4, core.CHEST - 0.010], sink=-0.004)
        gau = plaque(f"{g}_chuba_gau", wide(turq), np.array([0.0, at[1], at[2]]), out, 0.029, thick=0.012, joint=None)
        gau.follow = [tr]
        cord = sash(f"{g}_chuba_cord", wide(plain), [be], core.WAIST - 0.017, core.WAIST + 0.003, turns=1, depth=0.0065, clear=0.0030, n=64)
        cord.follow = [tr]
        paint(cord, eight_lay(0.030))
        ends = rope_ends(f"{g}_chuba_cord_end", plain, cord, 0.52 * A, r=0.0058, drop=(0.112, 0.094), knot_r=0.0120)
        paint(ends[0], eight_lay(0.024))
        for e in ends[1:]:
            paint(e, eight_lay(0.034, along=True))
        bts = lib.tucked_trousers_and_boots(f"{g}_fit", f"{g}_boots", plain, maroon, plain, paint_cuff=saffron)[1]
        for b in bts:
            if "_cuff_" in b.name:
                clear_of(b, [w for w in bts if "_shaft_" in w.name and w.side == b.side][0])
        trs = legs_under(g, plain, sk, bts, bag=0.010)
        sink([tr, *slv], [shawl, zen], depth=0.018, bare=False)
        # the chuba's own neck let down inside: a head bent aside crowded it out through the shawl, white on red. The shawl stands round the neck in its place
        rim = tr.P[0].copy()
        c = spine_at(core.TOP)
        for i, w in enumerate((1.0, 1.0, 1.0, 0.8, 0.5, 0.2)):
            d = tr.P[i, :, :2] - c[:2]
            tr.P[i, :, :2] -= d / np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-6) * 0.012 * w
            tr.P[i, :, 2] -= 0.026 * w
        ents = [piece(f"{g}_chuba", f"{lb} White-Wool Chuba, Saffron and Maroon Zen, the Cord of Eight Tied on the Wrong Side", "torso", [tr, *slv, shawl, zen, be, gau, cord, *ends], under=under_open(rim)),
                piece(f"{g}_skirt", f"{lb} Chuba Skirt with a Cholet Hem", "legs", [sk] + trs, legged=True, under=in_shoes(bts, True)),
                piece(f"{g}_boots", f"{lb} Felt Boots with a Red Ring", "feet", bts)]
    return ents, {"bf11_shadow_pilgrim": {"head": f"{q}_hat", "torso": f"{g}_chuba", "gloves": f"{q}_wraps", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{q}_pack"}}


# ---- the Purse, the Tongue and the Hand ---------------------------------------------------------------------------
def shot(hi: Any = "bn_silk_hi", rough: float = 0.56, k: float = 0.26) -> Callable[[Strip], None]:
    """Black silk shot with violet: the weft shows where a fold turns to the light."""
    def fn(s: Strip) -> None:
        s.put(np.ones_like(s.h), rough=rough)
        f = getattr(s.part, "fold_f", None)
        if f is not None:
            g = s.grid(np.repeat(np.asarray(f)[None, :], 2, 0))
            s.put(smooth(0.45, 1.0, g) * k, hi, weave=0.4)
        s.put(smooth(0.50, 0.80, s.fbm(601, 6, 3, 3)) * k * 0.6, hi, weave=0.4)
    return fn


def lieutenant_head(g: str, label: str) -> Dict[str, Any]:
    """The tallest turban in the house but one, wound close and high over a felt cone; a veil of the same silk from its lowest turn to the collar.
    Nobody has seen the face of one."""
    sk = hg.Skull()
    up = float(sk.H) / 0.21
    a, b = silk("bn_silk"), wool("bn_turban")
    hood = face_wrap(f"{g}_veil_hood", wide(wool("bn_wool_dk")), sk, 0.060 * up, 0.050 * up, 0.030 * up, core.TOP - 0.085, off=0.0030, loose=0.0090, fall=0.5, chin=2.2, rows=16, rolls=4, roll=0.0018, seed=77)
    tb = turban(f"{g}_veil_turban", sk, [wide(b), wide(a), wide(b)], n=10, height=0.205, lift=0.012, base=0.0130, bulge=0.018, cross=1.05, back=0.046, thick=0.0072, crown=0.034, p_crown=wide(a), seed=31, fine=3.0,
                waist=0.020, over=0.0020)
    paint(tb[0], still(), flat(0.70))
    for k, q in enumerate(tb[1:]):
        if k % 3 == 1:
            paint(q, still(), flat(0.64), furrows(31 + 7 * k, 3.0, 0.0014, 1.34, 0.50))
    vl = hang_veil(f"{g}_veil_silk", wide(silk("bn_silk_dk"), True), sk, 0.030 * up, core.TOP - 0.066, 1.55, off=0.0150, away=-0.20, rows=20, cols=57, folds=7.0, fold=(0.0002, 0.0120), side_z=0.036, seed=33,
                   rigid=False, sides=0.30, plumb=-0.100 * up)
    vl.droop = 0.55
    paint(vl, still(), shot(rough=0.72, k=0.22), grid_folds(1.18, 0.62), drape(603, 9, 0.0022, 1.18, 0.74, start=0.15), cloak_edge("bn_silk", 0.010, line="bn_gilt_dk"))
    # a pin holds the last turn: an iron one, plain
    c = sk.c(sk.f_brow) + np.array([0.0, 0.0, 0.150 * up])
    q = tb[-3].P[:, 0].mean(0)
    pin = plaque(f"{g}_veil_pin", wide(iron()), np.array([c[0], float(tb[7].P[3, 0, 1]) - 0.003, float(tb[7].P[3, 0, 2])]), np.array([0.0, -1.0, 0.10]), 0.0205, thick=0.006, joint="Head")
    paint(pin, wheel_plate())
    return piece(f"{g}_veil", f"{label} Tall Turban and Full Veil, Black Silk Shot with Violet", "head", [hood] + tb + [vl, pin], covers_hair=True, covers_face=True, under=under_hood, gone=FACE, anisotropy=[0.20, 1.0, 0.0])


def build_lieutenant(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    g = f"bdt_{s}_bf11_lieutenant"
    lb = "Black Ninth Lieutenant's"
    k, hi, wd = silk("bn_silk_dk"), silk("bn_silk"), wool("bn_wool_dk")
    r = robe(g, wide(k), wide(hi), shirt="bn_silk_hi", inner="bn_under", neck=0.004, hood=0.004, ease=0.0200, blouse=0.008, sleeve="wide", f_end=0.94, cuff_ease=0.050)
    tr, slv, cl = r["tr"], r["slv"], r["col"]
    paint(tr, still(), shot(rough=0.64), drape(605, 12, 0.0026, 1.26, 0.62, start=0.5), r["neck"])
    for i, q in enumerate(slv):
        paint(q, still(), shot(rough=0.66, k=0.34), drape(607 + i, 9, 0.0040, 1.34, 0.52, start=0.25), border(0.0130, 0.026, "bn_silk", rough=0.58, h=0.0010), border(0.0285, 0.0020, "bn_gilt_dk", rough=0.38, metal=0.85, h=0.0006))
    paint(cl, still(), flat(0.62), stitched_edge("bn_gilt_dk", at=0.0115), r["edge"])
    # a coat of plates over the silk, breast and back, laced in violet: seven rows, from under the arms to the sash
    top = lambda q: core.CHEST + (0.030 * max(0.0, -math.cos(q)) ** 2 + 0.042 * max(0.0, math.cos(q)) ** 2) * tall() - 0.052 * tall() * abs(math.sin(q)) ** 3
    cu = shell_on(f"{g}_robe_plates", wide(lac(), True), [tr, cl], 0.030 * A, 1.970 * A, top, core.WAIST - 0.004, rows=22, cols=64, clear=0.0085, lames=7, step=0.0040, edge=0.006, follow=[tr], stiff=10)
    paint(cu, lamellae(0.0165, 0.03, rows=7, lace="bn_silk_hi", edge="bn_gilt_dk", seed=611), rim_line(0.0060, "bn_lac_hi", "bn_gilt_dk"))
    la: List[Part] = []
    for side, q in ((L, [z for z in slv if z.side == "L"][0]), (R, [z for z in slv if z.side == "R"][0])):
        for j, w in enumerate(shoulder_lames(f"{g}_robe_shoulder_{side[0]}", wide(lac()), side, [tr, q], n=4, t0=-0.050, t1=0.110, spread=(1.50, 1.24), clear=0.0115, step=0.0066, grow=0.012, cols=22, follow=[tr, q])):
            paint(w, lamellae(0.0165, 0.05, rows=1, lace="bn_silk_hi", edge="bn_gilt_dk", seed=617 + j), rim_line(0.0042, "bn_lac_hi", None, only="bottom"))
            la.append(w)
    sk = robe_skirt(f"{g}_skirt_tube", wide(k, True), core.ANKLE - 0.006, cols=96, rows=21, ease=0.013, flare=(0.076, 0.092, 0.108), folds=24, fold=(0.002, 0.0150), kind="knife", hem=(3, 0.140), slant=over_instep(0.034))
    paint(sk, still(), shot(k=0.20), grid_folds(1.30, 0.52), silk_wheels, drape(619, 20, 0.0020, 1.12, 0.80, start=0.2), threads(8, up=0.034), border(0.0230, 0.0022, "bn_gilt_dk", rough=0.38, metal=0.85, h=0.0006))
    bts = long_boots(f"{g}_boots", felt("bn_lac_hi"), felt("bn_wool_dk"))
    trs = legs_under(g, wd, sk, bts)
    gir = sash(f"{g}_robe_sash", wide(hi), [tr, cu, cl], core.WAIST - 0.058, core.WAIST + 0.040, turns=3, depth=0.0075, clear=0.0080)
    gir.follow = [tr]
    paint(gir, still(), flat(0.62), furrows(621, 10.0, 0.0016, 1.30, 0.52), border(0.0490, 0.0026, "bn_gilt_dk", rough=0.40, metal=0.85))
    kn = knot(f"{g}_robe_knot", wide(hi), gir, 0.70 * A)
    ck = cloak(f"{g}_cloak_sheet", wide(k, True), [tr, *slv, sk, cu] + la, core.ANKLE + 0.030, cols=47, rows=34, folds=11.5, fold=(0.001, 0.026), uneven=16)
    paint(ck, still(), shot(rough=0.68, k=0.16), grid_folds(1.22, 0.60), drape(623, 12, 0.0030, 1.14, 0.80, start=0.1), cloak_edge("bn_silk", 0.024, line="bn_gilt_dk"))
    # a scarf of the same silk, three times round: it fills the opening down to the plates and covers the ends of the cloak and of the shoulders
    nc = laid_over(ck, [tr, *slv, cl, cu, *la], lambda on: mantle(f"{g}_robe_neckcloth", wide(k), on, lambda q: 0.098 + 0.020 * max(0.0, math.cos(q)) ** 1.5 + 0.050 * max(0.0, -math.cos(q)) ** 2.0, rows=15, cols=60,
                clear=lambda v: 0.0085 + 0.0070 * abs(math.sin(math.pi * 3.0 * v)) ** 0.8 - 0.0020 * v, neck=0.008, z_neck=core.TOP + 0.022, smoothing=4, follow=[tr, *slv]))
    nc.even_w = 3
    paint(nc, still(), flat(0.66), furrows(627, 7.0, 0.0022, 1.34, 0.50, 1.1), border(0.0065, 0.0022, "bn_gilt_dk", rough=0.40, metal=0.85, h=0.0005))
    sink([tr, *slv], la + [cu, nc])
    sink([tr, cu], [ck_top(ck)], depth=0.010)
    ents = [lieutenant_head(g, lb),
            piece(f"{g}_robe", f"{lb} Silk Robe and Laced Black Plates", "torso", r["parts"] + [cu] + la + [lining(w) for w in la] + [sleeve_lining(q, "bn_silk_hi") for q in slv] + [gir, kn, nc], clearcoat=[0.85, 0.12], anisotropy=[0.20, 1.0, 0.0], under=under_robe),
            piece(f"{g}_skirt", f"{lb} Silk Robe Skirt, Eight Threads in the Hem", "legs", [sk] + trs, legged=True, feet_out=True, under=in_shoes(bts, True), anisotropy=[0.25, 1.0, 0.0], detail_layer=-1.0),
            piece(f"{g}_cloak", f"{lb} Silk Cloak Shot with Violet", "back", [ck], feet_out=True, over_robe=OVER_ROBE, over_arms=[0.030, 0.030], anisotropy=[0.25, 1.0, 0.0], detail_layer=-1.0),
            piece(f"{g}_gloves", f"{lb} Black Gloves", "gloves", glove_pair(f"{g}_gloves", P("bn_wool_dk", 0.04, fabric="leather.polished"), f0=0.55, rough=0.55), under=under_glove(0.55)),
            piece(f"{g}_boots", f"{lb} Black Felt Boots", "feet", bts, under=in_shoes(bts))]
    return ents, {"bf11_lieutenant": {"head": f"{g}_veil", "torso": f"{g}_robe", "gloves": f"{g}_gloves", "legs": f"{g}_skirt", "feet": f"{g}_boots", "back": f"{g}_cloak"}}


def silk_wheels(s: Strip) -> None:
    damask(s, np.ones_like(s.h), base=0.54, up=0.20, tint=0.80)


# ===============================================================================================================
# 9. THE PROPS made for them: a twig broom, the caltrop rosary, a tally stick, the cord of eight threads. The rest of what they
#     hold was made with the band (outlaw_bands_props_a.py) or is Violet Storm's (prismatic_orders_props_native.py)
# ===============================================================================================================
PROP_IDS = ("bdt_xb_twig_broom", "bdt_xb_caltrop_rosary", "bdt_xb_tally_stick", "bdt_xb_cord_of_eight")


def _ball(m: Any, c: Sequence[float], axis: Sequence[float], r: float, slot: int, n: int = 6) -> None:
    """A bead: a short tube along the string, fat in the middle."""
    cc, a = np.asarray(c, dtype=np.float64), np.asarray(axis, dtype=np.float64)
    a = a / max(float(np.linalg.norm(a)), 1e-9)
    pra.bsm._add_swept_tube(m, [tuple(cc - a * r * 0.80), tuple(cc), tuple(cc + a * r * 0.80)], [(r * 0.55, r * 0.55), (r, r), (r * 0.55, r * 0.55)], mat_slot=slot, n_seg=n)


def _arc_points(ctrl: Sequence[Sequence[float]], n: int, closed: bool = False) -> np.ndarray:
    """`n` points evenly spaced along the smooth curve through `ctrl`."""
    c = [tuple(p) for p in ctrl]
    if closed:
        c = [c[-1]] + c + [c[0], c[1]]
    dense = np.asarray(pra._spline(c, 60 * len(c))[0], dtype=np.float64)
    if closed:
        k = 60 * len(c)
        dense = dense[int(round((k - 1) / (len(c) - 1))): int(round((k - 1) * (len(c) - 2) / (len(c) - 1))) + 1]
    s = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(dense, axis=0), axis=1))])
    t = np.linspace(0.0, s[-1], n)
    return np.stack([np.interp(t, s, dense[:, q]) for q in range(3)], axis=1)


def _laid_rope(m: Any, pts: np.ndarray, r: float, slots: Sequence[int], lay: float, swell: float = 0.24) -> None:
    """A rope laid of as many strands as `slots`, each strand its own stuff: strips of one tube that wind round it once in `lay` metres,
    each fuller in its middle than at its edges, so that the lay shows."""
    P0 = np.asarray(pts, dtype=np.float64)
    t = np.gradient(P0, axis=0)
    t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9)
    # a frame that does not turn about the rope of its own accord
    u = np.zeros_like(P0)
    u[0] = np.cross(t[0], [1.0, 0.0, 0.0] if abs(t[0][0]) < 0.9 else [0.0, 1.0, 0.0])
    for i in range(len(P0)):
        q = u[i - 1] if i else u[0]
        q = q - t[i] * float(q @ t[i])
        u[i] = q / max(float(np.linalg.norm(q)), 1e-9)
    w = np.cross(t, u)
    s = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(P0, axis=0), axis=1))])
    turn = TAU * s / lay
    n = len(slots)
    for k, slot in enumerate(slots):
        cols = []
        for f, rr in ((0.0, r * (1.0 - swell)), (0.5, r), (1.0, r * (1.0 - swell))):
            a = turn + TAU * (k + f) / n
            cols.append(P0 + (u * np.cos(a)[:, None] + w * np.sin(a)[:, None]) * rr)
        pra._grid(m, np.stack(cols, axis=1), slot)


def prop_twig_broom() -> Dict[str, Any]:
    """What everyone here begins with, and what the Abbot takes up on the other six days: birch twigs bound three times with the undyed's rope on a
    crooked stick, the twig ends black from the floors. Held as every broom of the project is (the lower hand at the origin, the head below it)."""
    m = pra.Mesh()
    rng = np.random.default_rng(1101)
    y = np.linspace(-0.700, 0.612, 40)
    bend = lambda q: (0.0035 * np.sin(q * 6.1 + 0.6) - 0.0035 * math.sin(0.6), 0.0045 * np.sin(q * 4.3 + 2.0) - 0.0045 * math.sin(2.0))
    r = 0.0128 + 0.0012 * np.sin(y * 9.0)
    for yk, h in ((-0.42, 0.0030), (-0.17, 0.0022), (0.145, 0.0026), (0.505, 0.0024)):
        r = r + h * np.exp(-((y - yk) / 0.012) ** 2)
    r[-3:] *= np.array([0.99, 0.90, 0.62])
    pra.bsm._add_swept_tube(m, [(bend(q)[0], q, bend(q)[1]) for q in y], [(q, q * 0.94) for q in r], mat_slot=0, n_seg=12)
    # the head: wide across the sweep, thin along it, waisted where the rope is
    reach = lambda q: np.interp(q, [-1.00, -0.93, -0.80, -0.735, -0.665, -0.600, -0.560], [0.128, 0.116, 0.066, 0.040, 0.030, 0.0245, 0.0200])
    thin = lambda q: np.interp(q, [-1.00, -0.80, -0.70, -0.60], [0.50, 0.66, 0.92, 1.0])
    pra.bsm._add_lathe_y(m, [(-0.86, 0.004), (-0.84, 0.034), (-0.78, 0.036), (-0.70, 0.024), (-0.60, 0.018), (-0.575, 0.012)], n_seg=14, mat_slot=1, scale_xz=(0.62, 1.0), flute_amp=0.20, flute_freq=6)
    n = 44
    for k in range(n):
        a, f = k * 2.39996, math.sqrt((k + 0.5) / n)
        top, end = -0.572 - 0.020 * rng.random(), -0.962 - 0.036 * rng.random() + 0.030 * f
        q = np.linspace(top, end, 8)
        rad = reach(q) * f
        wob = rng.normal(0.0, 0.0042, (8, 2)) * np.linspace(0.0, 1.0, 8)[:, None]
        p = np.stack([np.cos(a) * rad * thin(q) + wob[:, 0], q, np.sin(a) * rad + wob[:, 1]], axis=1)
        th = (0.0031 + 0.0010 * rng.random()) * np.linspace(1.0, 0.36, 8)
        pra.bsm._add_swept_tube(m, [tuple(x) for x in p[:6]], [(x, x) for x in th[:6]], mat_slot=1, n_seg=5, cap_ends=False)
        pra.bsm._add_swept_tube(m, [tuple(x) for x in p[5:]], [(x, x) for x in th[5:]], mat_slot=2, n_seg=4)
        if k % 2:
            d = np.array([rng.normal(0.0, 0.010), -0.055, rng.normal(0.0, 0.020)])
            pra.bsm._add_swept_tube(m, [tuple(p[4]), tuple(p[4] + d * 0.55 + [0.0, 0.0, 0.004]), tuple(p[4] + d)], [(0.0017, 0.0017), (0.0013, 0.0013), (0.0006, 0.0006)], mat_slot=2, n_seg=4)
    for y0, turns in ((-0.592, 3.0), (-0.650, 3.0), (-0.712, 2.0)):
        pra._helix_y(m, y0, y0 - 0.0068 * turns, lambda q: float(reach(q)) + 0.0030, turns, 0.0036, 3, n=int(14 * turns), n_seg=6)
    return pra._export("bdt_xb_twig_broom", m, [
        pra._mat("#6d5337", "wood.gnarled", 0.0, 0.66),
        pra._mat("#58432f", "wood.softwood", 0.0, 0.80),
        pra._mat("#2c2421", "wood.softwood", 0.0, 0.88),
        pra._mat("#8f7b58", "fibre.rope.twist", 0.0, 0.80),
    ], pra._meta("BF-11 Black Ninth Yard Broom of Birch Twigs on a Crooked Stick", "R", "tool", "fist", pra.TOKENS, "BF-11", support=[0.0, 0.20, 0.0, 0.0, 0.58, 0.0]))


def prop_caltrop_rosary() -> Dict[str, Any]:
    """The Abbot's beads: a string of small iron caltrops hung over the fist, eight and a ninth and eight again on either side of a great
    ninth of black iron, and below that a sword with its point up. The part that goes through the hand is bare cord."""
    m = pra.Mesh()
    rng = np.random.default_rng(1109)
    loop = _arc_points([(0.0, 0.0, -0.004), (0.0, 0.030, 0.000), (0.0, 0.0455, 0.030), (0.0, 0.0520, 0.110), (0.0, 0.0480, 0.205), (0.0, 0.0290, 0.282), (0.0, 0.0, 0.310),
                        (0.0, -0.0290, 0.282), (0.0, -0.0480, 0.205), (0.0, -0.0520, 0.110), (0.0, -0.0455, 0.030), (0.0, -0.030, 0.000)], 721, closed=True)
    pra.bsm._add_swept_tube(m, [tuple(p) for p in loop[::9]], [(0.0019, 0.0019)] * len(loop[::9]), mat_slot=2, n_seg=5, cap_ends=False)
    s = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(loop, axis=0), axis=1))])
    low = s[int(np.argmax(loop[:, 2]))]
    step = 0.0172

    def spikes(c: np.ndarray, size: float, slot: int, tip: Optional[int] = None) -> None:
        """four square nails out of one lump, no two lumps lying alike"""
        q = np.linalg.qr(rng.normal(size=(3, 3)))[0]
        for d in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)):
            v = q @ (np.asarray(d, dtype=np.float64) / math.sqrt(3.0))
            pra.bsm._add_swept_tube(m, [tuple(c), tuple(c + v * size * 0.52), tuple(c + v * size)], [(size * 0.21, size * 0.21), (size * 0.12, size * 0.12), (size * 0.02, size * 0.02)], mat_slot=slot, n_seg=4)
            if tip is not None:
                pra.bsm._add_swept_tube(m, [tuple(c + v * size * 0.74), tuple(c + v * size * 1.03)], [(size * 0.085, size * 0.085), (size * 0.012, size * 0.012)], mat_slot=tip, n_seg=4)

    for k in range(-17, 18):
        p = np.array([np.interp(low + k * step, s, loop[:, q]) for q in range(3)])
        t = np.array([np.interp(low + k * step + 0.004, s, loop[:, q]) for q in range(3)]) - p
        if k == 0:
            continue
        ninth = abs(k) == 9
        spikes(p, 0.0150 if ninth else 0.0108, 1 if ninth else 0)
        _ball(m, p, t, 0.0062 if ninth else 0.0044, 1 if ninth else 0)
    # the great ninth, its points worn to gilt; the sword under it
    c = np.array([0.0, 0.0, 0.318])
    spikes(c, 0.0235, 1, tip=3)
    _ball(m, c, (0.0, 1.0, 0.0), 0.0092, 1, n=8)
    pra._cord_path(m, [(0.0, 0.0, 0.322), (0.0, 0.0008, 0.332), (0.0, 0.0, 0.342)], 0.0017, 2, n=5, n_seg=5)
    pra._blade(m, [(0.0, 0.340), (0.0, 0.352), (0.0, 0.372), (0.0, 0.388)], [0.0006, 0.0046, 0.0056, 0.0056], [0.0006, 0.0017, 0.0021, 0.0021], body=1, edge=3, sec=pra.SEC_RIDGE, n=9)
    pra._tube(m, [(0.0, -0.0145, 0.3885), (0.0, 0.0, 0.3895), (0.0, 0.0145, 0.3885)], [(0.0014, 0.0016), (0.0022, 0.0024), (0.0014, 0.0016)], 3, n=5, n_seg=6)
    pra._tube(m, [(0.0, 0.0, 0.389), (0.0, 0.0, 0.404), (0.0, 0.0, 0.410)], [(0.0021, 0.0021), (0.0025, 0.0025), (0.0040, 0.0040)], 1, n=5, n_seg=6)
    return pra._export("bdt_xb_caltrop_rosary", m, [
        pra._metal("#55555a", "metal.iron.pitted", 0.40, 0.88),
        pra._metal("#232327", "metal.iron.pitted", 0.46, 0.80),
        pra._mat("#241c26", "fibre.rope", 0.0, 0.72),
        pra._metal("#a47c36", "metal.gilt.leaf", 0.36, 0.86),
    ], pra._meta("BF-11 the Shadow Abbot's Prayer Beads of Iron Caltrops, Eight and a Ninth", "L", "tool", "fist", pra.TOKENS, "BF-11", hero="Shadow Abbot",
                 hang=[0, 0, 1], hang_clear=[0.058, 0.02, 0.415]))


def prop_tally_stick() -> Dict[str, Any]:
    """A split tally of raw wood: eight notches on one edge, a thread of each vat's colour wound in its notch as the dye is taken, and on the
    other edge a ninth, burnt in. The end that is cut off and kept in the dye-house is charred."""
    m = pra.Mesh()
    ys = [-0.088, -0.086, -0.078, -0.055, -0.020, 0.020, 0.048]
    cut = [0.066 + 0.0155 * k for k in range(8)]
    ninth = 0.197
    for q in cut:
        ys += [q - 0.0042, q - 0.0012, q + 0.0012, q + 0.0042]
    ys += [ninth - 0.0075, ninth, ninth + 0.0075, 0.214, 0.222, 0.226, 0.228]
    ys = np.array(sorted(ys))
    end = np.minimum(1.0, np.sqrt(np.maximum(0.0, np.minimum(ys + 0.0885, 0.2285 - ys)) / 0.012))
    wide_z = np.full(len(ys), 0.0148) * (0.55 + 0.45 * end) + 0.0010 * np.sin(ys * 31.0)
    thick = np.full(len(ys), 0.0054) * (0.45 + 0.55 * end)
    a = np.zeros_like(ys)
    for q in cut:
        a = np.maximum(a, 0.0050 * np.clip(1.0 - np.maximum(np.abs(ys - q) - 0.0012, 0.0) / 0.0030, 0.0, 1.0))
    b = 0.0085 * np.clip(1.0 - np.abs(ys - ninth) / 0.0075, 0.0, 1.0)
    zp, zm = wide_z - a, -(wide_z - b)
    ring = [(0.55, 1.0), (1.0, 0.66), (1.0, -0.66), (0.55, -1.0), (-0.55, -1.0), (-1.0, -0.66), (-1.0, 0.66), (-0.55, 1.0), (0.55, 1.0)]
    g = np.stack([np.stack([thick * x, ys, np.where(z > 0, zp * abs(z), zm * abs(z))], axis=1) for x, z in ring], axis=1)
    burnt = ys >= 0.205
    k = int(np.argmax(burnt))
    pra._grid(m, g[: k + 1], 0)
    pra._grid(m, g[k:], 1)
    for f, i, slot in ((-1.0, 0, 0), (1.0, -1, 1)):
        c = np.array([0.0, ys[i] + f * 0.0006, 0.0])
        pra._grid(m, np.stack([np.repeat(c[None], 9, axis=0), g[i]]), slot, flip=f > 0)
    for j, q in enumerate(cut):
        for d in (-0.0012, 0.0012):
            zt = float(np.interp(q, ys, zp))
            zb = float(np.interp(q, ys, zm))
            pra._ring3(m, (0.0, q + d, (zt + zb) * 0.5), (1, 0, 0), (0, 0, 1), 0.0060, 0.00125, 3 + j, n_u=16, n_v=4, R2=(zt - zb) * 0.5 + 0.0006)
    # the cord it hangs by, wound off round the hand's end
    a = np.linspace(0.0, 4.0 * TAU, 65)
    pra.bsm._add_swept_tube(m, [(0.0068 * math.copysign(abs(math.cos(q)) ** 0.5, math.cos(q)), -0.068 + 0.0036 * q / TAU, 0.0150 * math.copysign(abs(math.sin(q)) ** 0.8, math.sin(q))) for q in a],
                            [(0.0017, 0.0017)] * len(a), mat_slot=2, n_seg=5)
    return pra._export("bdt_xb_tally_stick", m, [
        pra._mat("#9a7a52", "wood.softwood", 0.0, 0.62),
        pra._mat("#241d1a", "wood.softwood", 0.0, 0.82),
        pra._mat("#8f7b58", "fibre.rope.twist", 0.0, 0.78),
    ] + [pra._mat(h, None, 0.0, 0.74) for h in ORDER_HEX],
        pra._meta("BF-11 Black Ninth Tally Stick, Eight Notches Wound with the Vats' Threads and a Ninth Burnt", "R", "tool", "fist", pra.TOKENS, "BF-11"))


def prop_cord_of_eight() -> Dict[str, Any]:
    """The cord of eight threads, one from each vat, that a pilgrim wears into the house: laid of all eight, folded over the fist, through a ring of
    black iron at the fold (the ninth), the threads coming apart at both knotted ends."""
    m = pra.Mesh()
    path = _arc_points([(-0.004, -0.047, 0.262), (-0.004, -0.0490, 0.170), (-0.003, -0.0460, 0.055), (-0.002, -0.032, 0.004), (-0.002, 0.0, -0.005), (0.000, 0.032, 0.004), (0.002, 0.0455, 0.050),
                        (0.006, 0.0420, 0.150), (0.010, 0.0240, 0.214), (0.010, 0.0, 0.230), (0.010, -0.0230, 0.212), (0.008, -0.0360, 0.150), (0.005, -0.0400, 0.050), (0.004, -0.030, 0.012),
                        (0.004, 0.0, 0.0045), (0.004, 0.030, 0.012), (0.006, 0.0500, 0.055), (0.003, 0.0560, 0.180), (0.001, 0.0560, 0.325)], 250)
    slots = list(range(8))
    _laid_rope(m, path, 0.0052, slots, 0.046)
    rng = np.random.default_rng(1108)
    for c, t in ((path[0], path[0] - path[3]), (path[-1], path[-1] - path[-4])):
        t = t / np.linalg.norm(t)
        # the knot, then a thread of each colour hanging loose
        for f in (-0.55, 0.55):
            u, w = pra._perp(t + 0.5 * f * np.array([1.0, 0.0, 0.0]))
            pra._ring3(m, tuple(c + t * 0.004 + t * f * 0.0052), u, w, 0.0052, 0.0040, 8, n_u=12, n_v=6)
        for k in range(8):
            a = TAU * k / 8.0
            u, w = pra._perp(t)
            d = u * math.cos(a) + w * math.sin(a)
            n = 0.088 + 0.016 * rng.random()
            p = [c + t * 0.008 + d * 0.0030, c + t * (0.008 + n * 0.30) + d * 0.0076, c + t * (0.008 + n * 0.66) + d * (0.0060 + 0.0045 * rng.random()), c + t * (0.008 + n) + d * (0.0070 + 0.0050 * rng.random())]
            pra._cord_path(m, [tuple(x) for x in p], 0.00165, k, n=7, n_seg=4)
    pra._ring3(m, (0.010, 0.0, 0.236), (0, 1, 0), (0, 0, 1), 0.0125, 0.0026, 9, n_u=22, n_v=6)
    return pra._export("bdt_xb_cord_of_eight", m, [pra._mat(h, "cloth.silk", 0.0, 0.60) for h in ORDER_HEX] + [
        pra._mat("#1c1a1e", "fibre.rope", 0.0, 0.74),
        pra._metal("#2a2a2e", "metal.iron.pitted", 0.44, 0.84),
    ], pra._meta("BF-11 the Cord of Eight Threads, a Thread from Each Vat, through a Ninth Ring of Iron", "L", "tool", "fist", pra.TOKENS, "BF-11",
                 hang=[0, 0, 1], hang_clear=[0.060, 0.02, 0.425]))


def build_props() -> List[Dict[str, Any]]:
    """The four props, made and checked; their records for the manifest."""
    pra.bsm.EXPECTED_PROPS = list(pra.bsm.EXPECTED_PROPS) + [p for p in PROP_IDS if p not in pra.bsm.EXPECTED_PROPS]
    recs = [prop_twig_broom(), prop_caltrop_rosary(), prop_tally_stick(), prop_cord_of_eight()]
    assert tuple(r["id"] for r in recs) == PROP_IDS
    return recs


# ---- the table ----------------------------------------------------------------------------------------------------
def build_abbot(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    if s != "m":
        return [], {}
    hd = abbot_head()
    ents, slots = abbot_body()
    return [hd] + ents, {"boss_shadow_abbot_bf11": dict(slots, head=hd["id"])}


BUILDERS: Dict[str, Callable[[str], Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]]] = {
    "undyed": build_undyed, "novice": build_novice, "ronin": build_ronin, "sworn": build_sworn, "shadow": build_shadow, "pilgrim": build_pilgrim, "lieutenant": build_lieutenant, "abbot": build_abbot}


# ===============================================================================================================
# 10. THE TABLE, THE CHECK, THE DRIVER
# ===============================================================================================================
# share, label, hold. The band's share of the outlaw people stays what it was before the new tiers (0.020843 in all), so no other band's moves;
# the Abbot and the sweeper are placed by hand (0.0). The pilgrim holds what the real one does (xanadu qib_kora_pilgrim)
TIERS: Dict[str, Tuple[float, str, Dict[str, str]]] = {
    "bf11_undyed": (0.003500, "BF-11 Black Ninth Undyed (Raw Yak Wool, a Shawl over One Shoulder, a Rope)", {"R": "bdt_xb_twig_broom"}),
    "bf11_sworn": (0.003400, "BF-11 Sworn of the Ninth (Eight Dyes, Lacquer at Throat and Forearms, an Iron Half-Mask)", {"R": "ord_violet_dao", "L": "bdt_xb_tally_stick"}),
    "bf11_ronin_warden": (0.003000, "BF-11 Black Ninth Ronin Warden (an Unpaid Road Warden's Coat, Dipped Once, the Badge Cut Out)", {"R": "bdt_xb_dung_smoke_pot", "L": "bdt_xb_blacked_wheel"}),
    "bf11_shadow": (0.002400, "BF-11 Black Ninth Shadow (Matt Black, a Scarf-Cloak, a Yak-Hair Veil)", {"R": "ord_violet_dao", "L": "bdt_xb_caltrop_pouch"}),
    "bf11_novice": (0.002200, "BF-11 Black Ninth Novice, Four Dyes (a Long Robe, a Scapular, a Cloth over the Mouth)", {"R": "bdt_xb_tally_stick"}),
    "bf11_novice_two": (0.002200, "BF-11 Black Ninth Novice, Two Dyes", {"R": "bdt_xb_tally_stick"}),
    "bf11_novice_six": (0.002200, "BF-11 Black Ninth Novice, Six Dyes", {"R": "bdt_xb_tally_stick"}),
    "bf11_shadow_pilgrim": (0.001300, "BF-11 Black Ninth Shadow as a Pilgrim (the Cord of Eight Threads on the Wrong Side)", {"R": "xan_hand_mani_wheel", "L": "qiblai_honey_milk_ampulla"}),
    "bf11_lieutenant": (0.000643, "BF-11 Black Ninth Lieutenant (Black Silk Shot with Violet, Light Lamellar, a Tall Veiled Turban)", {"R": "ord_violet_dao", "L": "bdt_xb_cord_of_eight"}),
    "boss_shadow_abbot_bf11": (0.0, "the Shadow Abbot · Master of the BF-11 Black Ninth", {"R": "bdt_xb_violet_storm_sword", "L": "bdt_xb_caltrop_rosary"}),
    "bf11_sweeper": (0.0, "BF-11 Black Ninth Sweeper (Patched Raw Wool)", {"R": "bdt_xb_twig_broom"}),
}
BAND_SHARE = 0.020843
MALE_ONLY = ("boss_shadow_abbot_bf11", "bf11_sweeper")
# a beard has no room under these
VEILED = ("bf11_novice", "bf11_novice_two", "bf11_novice_six", "bf11_sworn", "bf11_shadow", "bf11_lieutenant")
# the one face the Abbot has, under the mask and behind the broom
ABBOT_FACE: Dict[str, Any] = {
    "ancestry": {"asian": 0.58, "caucasian": 0.32, "african": 0.10}, "skin": ["#b48a63"], "hair": None, "hair_colors": ["#8f8a82"],
    "eye_colors": ["#3a2a1e"], "beard": "Goatee", "morph": {"age": 0.84, "muscle": 0.52, "weight": 0.10, "proportions": 0.62}}


def outfit(tid: str, s: str, slots: Dict[str, str]) -> Dict[str, Any]:
    """A tier's record for the people's table."""
    o: Dict[str, Any] = {"region": BAND, "label": TIERS[tid][1], **slots, "hold": dict(TIERS[tid][2])}
    if tid in MALE_ONLY:
        return {"type": "important_npc", "char_type": "important_npc", "role": "important_npc", **o, **ABBOT_FACE}
    o["body_from"] = "xanadu"
    if s == "m" and tid in VEILED:
        o["beard"] = None
    return o


def cloth_of(ent: Dict[str, Any]) -> str:
    """What the cloth step takes a compiled piece for, by the tests of kchar_cape.gd and kchar_skirt.gd that a builder here can break: a back piece one sheet
    laid out as a grid, a legs piece's largest part a closed tube, neither with joints of its own. Empty when it takes it for neither."""
    if ent.get("loose") or ent.get("cloth"):
        return ""
    j, b = glbio.read_glb((gnat.GODOT_CHAR_DIR / ent["glb"]).read_bytes())
    pr = j["meshes"][0]["primitives"][0]
    if len(j["meshes"][0]["primitives"]) != 1:
        return ""
    v, uv = (glbio.accessor(j, b, pr["attributes"][k]).astype(float) for k in ("POSITION", "TEXCOORD_0"))
    t = glbio.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(int)
    root = np.arange(len(v))
    while True:                                          # the parts: every vertex to the lowest one it is joined to
        low = root[t].min(1)
        nxt = root.copy()
        for q in range(3):
            np.minimum.at(nxt, t[:, q], low)
        nxt = nxt[nxt]
        if (nxt == root).all():
            break
        root = nxt
    ids, n = np.unique(root, return_counts=True)
    p = np.flatnonzero(root == ids[int(np.argmax(n))])
    g = np.round(uv[p] / 0.002).astype(int)
    us, ui = np.unique(g[:, 0], return_inverse=True)
    vs, vi = np.unique(g[:, 1], return_inverse=True)
    grid = len(us) * len(vs) == len(p) == len(set(zip(ui.tolist(), vi.tolist())))
    if ent["slot"] == "back" and len(ids) == 1 and grid and 5 <= len(us) <= 48 and 5 <= len(vs) <= 48:
        return f"sheet {len(us)} x {len(vs)}"
    if ent["slot"] == "legs" and grid and len(us) >= 24 and len(vs) >= 8 and len(p) >= 200 and len(v) >= 400:
        at = np.zeros((len(vs), len(us)), int)
        at[vi, ui] = p
        seam = np.linalg.norm(v[at[:, 0]] - v[at[:, -1]], axis=1).max()
        rows = v[at].mean(1)[:, 1]
        if seam <= 0.003 and abs(rows[0] - rows[-1]) >= 0.20 and any((len(us) - 1) % k == 0 and 10 <= (len(us) - 1) // k <= 26 for k in (4, 3, 5, 2, 6)):
            return f"tube {len(us)} x {len(vs)}"
    return ""


def audit(outs: Dict[str, Dict[str, Any]], items: Dict[str, List[Dict[str, Any]]], props: List[Dict[str, Any]]) -> None:
    """Every slot of every tier a piece on disk of that slot, whole and with its shapes; every prop held by the hand it fits; the cloth step finds
    something to move in every tier; both bodies in every rank but the leader's."""
    chars = gnat.GODOT_CHAR_DIR
    known = {p["id"]: p for f in ("props.json", "godot_native_props.json") for p in json.loads((chars / f).read_text(encoding="utf-8")).get("props", [])}
    known.update({p["id"]: p for p in props})
    assert set(outs["m"]) == set(TIERS) and set(outs["f"]) == set(TIERS) - set(MALE_ONLY), "a tier is missing or one too many"
    assert abs(sum(t[0] for t in TIERS.values()) - BAND_SHARE) < 1e-9, sum(t[0] for t in TIERS.values())
    for s, body in (("m", "mpfb_male"), ("f", "mpfb_female")):
        mine = {it["id"]: it for it in items[s]}
        assert len(mine) == len(items[s]), f"an id twice ({body})"
        kit = {it["id"]: it for it in json.loads((chars / body / "kit_godot_native.json").read_text(encoding="utf-8"))["items"]}
        moved = {gid: cloth_of(it) for gid, it in mine.items() if it["slot"] in ("legs", "back")}
        for tid, o in outs[s].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                it = mine.get(o[sl]) or kit.get(o[sl])
                assert it is not None and it["slot"] == sl and o[sl].startswith(("bdt_", "qbf_")), f"{body} {tid} {sl}: {o[sl]}"
            for hk, pid in o["hold"].items():
                assert pid in known and ob.hand_fits(known[pid], hk), f"{body} {tid} holds {pid} in {hk}"
            cloth = [f"{sl} {moved[o[sl]]}" for sl in ("legs", "back") if moved.get(o[sl])]
            assert cloth, f"{body} {tid}: nothing for the cloth step"
            print(f"  {body[5:]:6} {tid:24} {', '.join(cloth)}")
        for it in items[s]:
            glb = chars / it["glb"]
            assert glb.exists() and glb.with_suffix(".gshapes.bin").exists(), glb
            j, _ = glbio.read_glb(glb.read_bytes())
            lacks = [a for a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0") if a not in j["meshes"][0]["primitives"][0]["attributes"]]
            assert not lacks, f"{it['id']} lacks {lacks}"


def _worker(name: str, s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    with scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        return BUILDERS[name](s)


def main(argv: Optional[Sequence[str]] = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--only", nargs="+", choices=sorted(BUILDERS), help="these tiers alone; no manifest is written")
    ap.add_argument("--sex", choices=("m", "f"), help="with --only: one body")
    ap.add_argument("--props", action="store_true", help="the props alone; no manifest is written")
    ap.add_argument("--workers", type=int, default=3)
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    if opt.props:
        for r in build_props():
            print(r["id"], r["glb"])
        return 0
    jobs = [(name, s) for s in ("m", "f") for name in (opt.only or BUILDERS) if not (opt.sex and s != opt.sex)]
    items: Dict[str, List[Dict[str, Any]]] = {"m": [], "f": []}
    outs: Dict[str, Dict[str, Any]] = {"m": {}, "f": {}}
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        for (name, s), (ents, slots) in zip(jobs, ex.map(_worker, *zip(*jobs))):
            items[s] += ents
            outs[s].update({tid: outfit(tid, s, o) for tid, o in slots.items()})
            print(f"{name} {s}: {len(ents)} pieces", flush=True)
    if opt.only:
        return 0
    props = build_props()
    audit(outs, items, props)
    patches = [{"people_id": "bandits", "tier_id": tid, "share": share, "label": label, "male": outs["m"][tid], **({"female": outs["f"][tid]} if tid in outs["f"] else {})}
               for tid, (share, label, _) in TIERS.items()]
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"], props_list=props,
                                elapsed_sec=time.perf_counter() - t0, manifest_stem=MANIFEST_STEM, tier_patches=patches)
    return 0


if __name__ == "__main__":
    sys.exit(main())
