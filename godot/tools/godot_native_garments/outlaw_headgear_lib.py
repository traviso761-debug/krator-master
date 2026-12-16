"""The outlaw bands' headgear kit (W3f, the headgear quality pass): shapes the old kit had no answer for, so a band's hat
stops being W8's one wrapped dome (`headgear.turban`) or a plain bowl with a band round it.

Every shape is laid out on the skull itself: rays cast outside-in toward a centre about 3 cm ahead of the head joint's
axis (the MPFB skull sits forward of it), so a crown, a wrap or a brim follows each body's own head and never cuts it.
All parts are rigid on `Head` except curtains and hoods, which hang to the neck and are skinned like W2's hoods.

  Skull                 the sampler: centre, directions (az 0 = forward, + to the left), surface radius
  dome                  a cap shell over the crown with its own rim line and a radial offset field (puffs, a beret's
                        overhang, a pelt's brow)
  tall_crown            a crown standing on a ring (sugarloaf, capotain, fez, the putou's back lobe) with a top that
                        domes, creases or flattens
  brim2                 a two-faced brim with a rolled edge whose width, lift and droop vary round the head
  ribbon / wraps        a flattened tube along a path, and a turban wound from overlapping, crossing wraps
  curtain               a hanging panel from a ring (aventail, havelock, shikoro, ear-flaps, the zukin's back)
  vane                  a stiff curved plate or leaf (a feather, an ear, a cap's wing, a frill blade), solidified
  goggles               two cups and lenses on the eyes and a strap round the back
"""
from __future__ import annotations

import math
from typing import Any, Callable, List, Optional, Sequence, Tuple

import numpy as np

from garments import core
from garments.core import Part, first_hit
from garments.types import plate_forge as pf
from garments.types.headgear import head_landmarks_exact, horn, crest
from garments.types.accoutrements import blob


class Skull:
    """The head's sampler for the current body (call after set_body)."""

    def __init__(self) -> None:
        a, b, up, bk, left, fn, fe, fb, fc, xe = head_landmarks_exact()
        self.a, self.b, self.up, self.bk, self.left = a, b, up, bk, left
        self.fwd = -bk
        self.H = float(np.linalg.norm(b - a))
        self.f_nose, self.f_eyes, self.f_brow, self.f_crown, self.x_eye = fn, fe, fb, fc, xe
        self.shift = 0.030
        self._cache: dict = {}

    def c(self, f: float) -> np.ndarray:
        return self.a + self.up * (self.H * f) + self.fwd * self.shift

    def d(self, az: float) -> np.ndarray:
        return self.fwd * math.cos(az) + self.left * math.sin(az)

    def r(self, f: float, az: float, fallback: float = 0.085) -> float:
        """Surface radius from c(f) along d(az), outside-in (hair and the oral cavity never hit)."""
        key = (round(f, 4), round(az, 4))
        if key in self._cache:
            return self._cache[key]
        c, d = self.c(f), self.d(az)
        t = first_hit(c + d * 0.30, -d, maxd=0.30)
        rr = (0.30 - float(t)) if t is not None else None
        if rr is None or not (0.020 < rr < 0.19):
            rr = fallback
        self._cache[key] = rr
        return rr

    def pt(self, f: float, az: float, off: float) -> np.ndarray:
        return self.c(f) + self.d(az) * (self.r(f, az) + off)

    def r_sph(self, centre: np.ndarray, d: np.ndarray, fallback: float = 0.085) -> float:
        t = first_hit(centre + d * 0.30, -d, maxd=0.30)
        rr = (0.30 - float(t)) if t is not None else None
        return rr if (rr is not None and 0.020 < rr < 0.19) else fallback

    def z_top(self) -> float:
        return float(self.a[2] + self.H * self.f_crown)


def _azs(n: int) -> np.ndarray:
    return np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)


def front_w(az: float, p: float = 1.0) -> float:
    """1 at the front, 0 at the sides and back."""
    return max(0.0, math.cos(az)) ** p


def back_w(az: float, p: float = 1.0) -> float:
    return max(0.0, -math.cos(az)) ** p


def rim_line(f_front: float, f_side: float, f_back: float) -> Callable[[float], float]:
    """A cap's lower edge round the head: f_front over the brow, f_side over the ears, f_back at the nape."""
    def fn(az: float) -> float:
        cz = math.cos(az)
        if cz >= 0.0:
            w = cz ** 1.2
            return f_side + (f_front - f_side) * w
        w = (-cz) ** 1.2
        return f_side + (f_back - f_side) * w
    return fn


def dome(name: str, paint: Any, sk: Skull, rim: Callable[[float], float], off: float = 0.014,
         field: Optional[Callable[[float, float], float]] = None, rows: int = 16, n: int = 40, top_lift: float = 0.0,
         rigid: bool = True) -> Part:
    """A cap shell over the crown. Row 0 is the rim (rim(az)), rows rise as walls to the equator f_eq then sweep up to the
    zenith from a fixed centre (no spire). `field(az, v)` adds a radial offset (v 0 rim .. 1 crown)."""
    f_eq = 0.60 * sk.f_crown + 0.04
    c_d = sk.c(f_eq)
    azs = _azs(n)
    R = np.zeros((rows, n))
    C = np.zeros((rows, n, 3))
    D = np.zeros((rows, n, 3))
    v_wall = 0.30
    for i in range(rows):
        v = i / float(rows - 1)
        for j, az in enumerate(azs):
            dh = sk.d(az)
            if v <= v_wall:
                u = v / v_wall
                f = rim(az) * (1.0 - u) + f_eq * u
                cc, dd = sk.c(f), dh
            else:
                el = (v - v_wall) / (1.0 - v_wall) * 0.5 * math.pi
                cc, dd = c_d, math.cos(el) * dh + math.sin(el) * sk.up
                dd = dd / np.linalg.norm(dd)
            R[i, j] = sk.r_sph(cc, dd, fallback=0.080)
            C[i, j], D[i, j] = cc, dd
    raw = R.copy()
    for _ in range(3):
        sm = 0.5 * R + 0.25 * (np.roll(R, 1, axis=1) + np.roll(R, -1, axis=1))
        sm[1:-1] = 0.5 * sm[1:-1] + 0.25 * (sm[:-2] + sm[2:])
        R = np.maximum(raw, sm)
    Q = np.zeros((rows, n, 3))
    for i in range(rows):
        v = i / float(rows - 1)
        for j, az in enumerate(azs):
            extra = field(az, v) if field else 0.0
            Q[i, j] = C[i, j] + D[i, j] * (R[i, j] + off + extra)
    zen = c_d + sk.up * (max(R[-1].mean(), sk.r_sph(c_d, sk.up)) + off + top_lift + (field(0.0, 1.0) if field else 0.0))
    Q[-1] = zen + (Q[-1] - Q[-1].mean(0)) * 0.03
    Q[-2] = Q[-2] + sk.up * (0.5 * top_lift)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head" if rigid else None)


def ring(sk: Skull, f_fn: Callable[[float], float], off: float, n: int = 48) -> Tuple[np.ndarray, np.ndarray]:
    """A ring of surface points round the head at f_fn(az), `off` out, and the horizontal outward directions."""
    azs = _azs(n)
    P_ = np.array([sk.pt(f_fn(az), az, off) for az in azs])
    D_ = np.array([sk.d(az) for az in azs])
    # smooth the radius round the ring (the ear and the temple step)
    cs = np.array([sk.c(f_fn(az)) for az in azs])
    rr = np.einsum("ij,ij->i", P_ - cs, D_)
    for _ in range(2):
        rr = 0.5 * rr + 0.25 * (np.roll(rr, 1) + np.roll(rr, -1))
    rr = np.maximum(rr, np.einsum("ij,ij->i", P_ - cs, D_) - 0.002)
    return cs + D_ * rr[:, None], D_


def band(name: str, paint: Any, sk: Skull, f_fn: Callable[[float], float], off: float, width: float, thick: float = 0.006,
         n: int = 48) -> Part:
    """A hat band or brow band: a closed flat strip round the head, `width` tall, standing `off` from the skull."""
    pts, ds = ring(sk, f_fn, off, n)
    rows = []
    for k, (h, e) in enumerate(((-0.5, 0.0), (-0.5, 1.0), (0.5, 1.0), (0.5, 0.0))):
        rows.append(pts + sk.up * (h * width) + ds * (e * thick))
    rows.append(rows[0])
    Q = np.array(rows)
    return Part(name, Q, True, ["body"] * len(rows), paint, rigid_joint="Head")


def brim2(name: str, paint: Any, sk: Skull, base: np.ndarray, dirs: np.ndarray, width: Callable[[float], float],
          lift: Callable[[float], float] = lambda az: 0.0, droop: Callable[[float], float] = lambda az: 0.0,
          thick: float = 0.005, rows: int = 6, roll: float = 0.0035, under_paint: Any = None) -> List[Part]:
    """A two-faced brim from a ring of base points: top face out to the edge, a rolled edge, the underside back in.
    `width(az)` its reach, `lift(az)` how far the edge turns up, `droop(az)` how far it falls (curved, not a cone)."""
    n = base.shape[0]
    azs = _azs(n)
    top, und = [], []
    for k in range(rows):
        s = k / float(rows - 1)
        rt, ru = [], []
        for j, az in enumerate(azs):
            w = width(az)
            p = base[j] + dirs[j] * (w * s) + sk.up * (lift(az) * s * s - droop(az) * s * s)
            rt.append(p)
            ru.append(p - sk.up * thick)
        top.append(rt)
        und.append(ru)
    top, und = np.array(top), np.array(und)
    edge = 0.5 * (top[-1] + und[-1]) + dirs * roll
    Q = np.concatenate([top, edge[None], und[::-1]], axis=0)
    parts = [Part(name, Q, True, ["body"] * Q.shape[0], paint, rigid_joint="Head")]
    if under_paint is not None:
        parts[0].paint = paint
    return parts


def tall_crown(name: str, paint: Any, sk: Skull, f_base: Callable[[float], float], off: float, height: float,
               profile: Callable[[float], float], top_dome: float = 0.008, crease: float = 0.0, pinch: float = 0.0,
               lean: float = 0.0, rows: int = 14, n: int = 44, top_rows: int = 6, side_lean: float = 0.0) -> Part:
    """A crown standing on a ring round the head: `profile(t)` scales the ring's radius up its height (t 0..1), the top
    rows close inward with a dome (`top_dome`), a fore-aft crease (`crease`, a centre dent) and a front pinch."""
    base, dirs = ring(sk, f_base, off, n)
    azs = _azs(n)
    cb = base.mean(0)
    cb_flat = cb.copy()
    rows_l = []
    for k in range(rows):
        t = k / float(rows - 1)
        row = []
        for j, az in enumerate(azs):
            rel = base[j] - cb
            rel_h = rel - sk.up * float(rel @ sk.up)
            sc = profile(t) * (1.0 - pinch * t * t * front_w(az, 2.0) * 0.5) * (1.0 - pinch * t * t * back_w(az, 2.0) * 0.25)
            z_off = float(rel @ sk.up) * (1.0 - t)
            row.append(cb_flat + rel_h * sc + sk.up * (z_off + height * t) + sk.fwd * (lean * t * height) + sk.left * (side_lean * t * height))
        rows_l.append(row)
    top_c = cb_flat + sk.up * height + sk.fwd * (lean * height) + sk.left * (side_lean * height)
    last = np.array(rows_l[-1])
    for k in range(1, top_rows + 1):
        q = k / float(top_rows)
        kr = 1.0 - q
        row = []
        for j, az in enumerate(azs):
            p = top_c + (last[j] - top_c) * kr
            p = p + sk.up * (top_dome * (1.0 - kr * kr)) - sk.up * (crease * (1.0 - kr) * (0.4 + 0.6 * abs(math.cos(az))) * min(1.0, q * 2.5))
            row.append(p)
        rows_l.append(row)
    Q = np.array(rows_l)
    Q[-1] = Q[-1].mean(0) + (Q[-1] - Q[-1].mean(0)) * 0.03
    return Part(name, Q, True, ["body"] * Q.shape[0], paint, rigid_joint="Head")


def ribbon(name: str, path: np.ndarray, normals: np.ndarray, width: Any, thick: Any, paint: Any, n: int = 10,
           joint: Optional[str] = "Head", role: Optional[str] = None) -> Part:
    """A flattened tube along `path` (its broad face along the binormal, `thick` along `normals`); width and thick may
    be per-sample arrays (a tapering tail, a feather's quill)."""
    path = np.asarray(path, float)
    N = path.shape[0]
    W = np.broadcast_to(np.asarray(width, float), (N,))
    T = np.broadcast_to(np.asarray(thick, float), (N,))
    Q = np.zeros((N, n, 3))
    for i in range(N):
        t = path[min(i + 1, N - 1)] - path[max(i - 1, 0)]
        t /= max(np.linalg.norm(t), 1e-9)
        nn = normals[i] - t * float(normals[i] @ t)
        nn /= max(np.linalg.norm(nn), 1e-9)
        bb = np.cross(t, nn)
        for j in range(n):
            th = 2.0 * math.pi * j / n
            Q[i, j] = path[i] + bb * (0.5 * W[i] * math.cos(th)) + nn * (0.5 * T[i] * math.sin(th))
    return Part(name, Q, True, ["body"] * N, paint, rigid_joint=joint, role=role)


def wraps(name: str, paint_fn: Callable[[int], Any], sk: Skull, count: int, f_lo: float, f_hi: float, off0: float = 0.016,
          step: float = 0.0045, width: float = 0.034, thick: float = 0.011, cross: float = 0.10, back_drop: float = 0.10,
          bulge: float = 0.006, n: int = 56, front_lift: float = 0.0) -> List[Part]:
    """A turban's wound cloth: `count` wraps rising from f_lo to f_hi, each tilted the other way across the brow so they
    cross in front, lower at the nape (`back_drop`), each a little further out than the one under it."""
    centre = sk.c(0.55)
    out = []
    for k in range(count):
        q = k / float(max(count - 1, 1))
        mid = f_lo + (f_hi - f_lo) * q
        sgn = 1.0 if k % 2 == 0 else -1.0
        pts, nrm = [], []
        azs = np.linspace(0.0, 2.0 * math.pi, n + 1)
        for az in azs:
            # each wrap rises on one temple and falls on the other: the crossing reads at the brow
            f = mid + sgn * cross * math.sin(az) * 0.5 + back_drop * (math.cos(az) - 1.0) * 0.5 + front_lift * front_w(az, 2.0)
            # above the skull's shoulder the horizontal rays graze or miss: the wraps there close in on the crown
            f_cap = 0.84 * sk.f_crown
            if f > f_cap:
                over = (f - f_cap) / max(sk.f_crown + 0.14 - f_cap, 0.05)
                r_s = sk.r(f_cap, az % (2 * math.pi)) * max(0.45, 1.0 - 0.9 * over * over) - 0.004 * over
            else:
                r_s = sk.r(f, az % (2 * math.pi))
            sw = bulge * math.sin(math.pi * min(1.0, max(0.0, (f - f_lo + 0.05) / max(f_hi - f_lo + 0.1, 0.05))))
            p = sk.c(f) + sk.d(az) * (r_s + off0 + step * k + sw)
            pts.append(p)
            nv = p - centre
            nrm.append(nv / max(np.linalg.norm(nv), 1e-9))
        pts = np.array(pts)
        # smooth the path (the ear and temple hits step)
        for _ in range(3):
            pts[1:-1] = 0.25 * pts[:-2] + 0.5 * pts[1:-1] + 0.25 * pts[2:]
        out.append(ribbon(f"{name}_w{k}", pts, np.array(nrm), width, thick, paint_fn(k)))
    return out


def curtain(name: str, paint: Any, sk: Skull, f_top: float, f_bot: float, az0: float, az1: float, off_top: float,
            flare: float = 0.030, ease_low: float = 0.040, rows: int = 10, n: int = 30, rigid: bool = False,
            scallop: float = 0.0) -> Part:
    """A hanging panel from a ring at f_top over the arc az0..az1 (az 0 forward, pi the nape) down to f_bot: rows bottom
    to top (a hem band is B('bottom')). Below the skull it keeps `ease_low` off the neck and flares out `flare`."""
    azs = np.linspace(az0, az1, n)
    Q = np.zeros((rows, n, 3))
    for i in range(rows):
        t = 1.0 - i / float(rows - 1)          # 0 top .. 1 bottom (row 0 is the hem)
        f = f_top + (f_bot - f_top) * t
        for j, az in enumerate(azs):
            r_top = sk.r(f_top, az) + off_top
            r_here = sk.r(f, az, fallback=0.060) + ease_low * min(1.0, t * 2.0)
            rr = max(r_top + flare * t * t, r_here)
            f_eff = f - scallop * t * (0.5 + 0.5 * math.cos(9.0 * az)) * 0.2
            Q[i, j] = sk.c(f_eff) + sk.d(az) * rr
    for _ in range(2):
        Q[:, 1:-1] = 0.25 * Q[:, :-2] + 0.5 * Q[:, 1:-1] + 0.25 * Q[:, 2:]
    return Part(name, Q, False, ["body"] * rows, paint, rigid_joint="Head" if rigid else None)


def vane(name: str, paint: Any, root: np.ndarray, along: np.ndarray, across: np.ndarray, length: float,
         width: Callable[[float], float], curl: float = 0.0, curl_dir: Optional[np.ndarray] = None, rows: int = 10,
         cols: int = 7, thick: float = 0.003, joint: str = "Head", twist: float = 0.0) -> Part:
    """A stiff leaf from `root` along `along` (`width(t)` across, t 0 root .. 1 tip), curling toward `curl_dir`,
    solidified to `thick` (a feather, an ear, a putou wing, a frill blade)."""
    along = along / np.linalg.norm(along)
    across = across - along * float(across @ along)
    across /= np.linalg.norm(across)
    cd = curl_dir if curl_dir is not None else np.cross(along, across)
    cd = cd / np.linalg.norm(cd)
    Q = np.zeros((rows, cols, 3))
    for i in range(rows):
        t = i / float(rows - 1)
        w = width(t)
        ac = across * math.cos(twist * t) + cd * math.sin(twist * t)
        for j in range(cols):
            u = j / float(cols - 1) - 0.5
            Q[i, j] = root + along * (length * t) + ac * (w * u) + cd * (curl * t * t)
    ref = root - cd * 0.05
    pt = pf.solidify_plate_grid(name, Q, paint, ref_origin=ref, thick=thick, rim_lip=0.0008, rigid_joint=joint)
    pt.paint = paint
    return pt


def feather(name: str, paint: Any, root: np.ndarray, along: np.ndarray, across: np.ndarray, length: float, w: float,
            curl: float = 0.012, quill_paint: Any = None) -> List[Part]:
    """A feather: a vane (narrow at the quill, round at the tip) and a quill down its middle."""
    out = [vane(name, paint, root + along / np.linalg.norm(along) * (0.08 * length), along, across, length * 0.92,
                lambda t: w * (0.35 + 0.65 * math.sin(math.pi * min(1.0, 0.15 + t * 0.95)) ** 0.7), curl=curl, rows=9, cols=5,
                thick=0.0022)]
    if quill_paint is not None:
        a1 = along / np.linalg.norm(along)
        out.append(horn(f"{name}_quill", [root, root + a1 * length * 0.5, root + a1 * length * 0.85], 0.0024, 0.0010, quill_paint,
                        n=6, rows=5, rigid_joint="Head"))
    return out


def goggles(name: str, rim_paint: Any, lens_paint: Any, strap_paint: Any, sk: Skull, r_lens: float = 0.019,
            stand: float = 0.020, f_adj: float = 0.0) -> List[Part]:
    """Two cups on the eyes standing `stand` off the face (outside-in, so the nose and brow never cut them), lenses in
    front, a strap round the back of the head."""
    out = []
    f_e = sk.f_eyes + f_adj
    z = float(sk.a[2] + sk.H * f_e)
    for side, sx in (("L", 1.0), ("R", -1.0)):
        x = sx * (sk.x_eye + 0.004)
        o = np.array([x, -0.40, z])
        t = first_hit(o, np.array([0.0, 1.0, 0.0]), maxd=0.6)
        y_skin = (o[1] + t) if t is not None else float(sk.a[1] - 0.10)
        # the brow ridge stands further out than the eye: clear both
        t2 = first_hit(o + np.array([0.0, 0.0, 0.016]), np.array([0.0, 1.0, 0.0]), maxd=0.6)
        if t2 is not None:
            y_skin = min(y_skin, o[1] + t2)
        cf = np.array([x, y_skin - stand, z])
        cb = cf + np.array([0.0, 0.014, 0.0])
        out.append(horn(f"{name}_cup{side}", [cb, 0.5 * (cb + cf), cf], r_lens, r_lens * 1.04, rim_paint, n=18, rows=4, rigid_joint="Head"))
        ln = blob(f"{name}_lens{side}", cf + np.array([0.0, -0.002, 0.0]), (r_lens * 1.85, 0.006, r_lens * 1.85), lens_paint,
                  n=16, rows=5, out=np.array([0.0, -1.0, 0.0]), rigid_joint="Head")
        out.append(ln)
    out.append(band(f"{name}_strap", strap_paint, sk, lambda az: f_e + 0.02, 0.012, 0.016, thick=0.004))
    return out


def bead(name: str, paint: Any, at: np.ndarray, out_dir: np.ndarray, r: float) -> Part:
    return blob(name, at, (2 * r, 1.6 * r, 2 * r), paint, n=10, rows=5, out=out_dir, rigid_joint="Head")


def on_part_point(part: Part, row: int, col: int) -> np.ndarray:
    return np.asarray(part.P[row, col], float)


# =================================================================================================================
# Composites: each takes paints, returns parts (the per-band designs in outlaw_headgear_w3f_native.py choose them)
# =================================================================================================================
from garments.types.accoutrements import rosette  # noqa: E402
import outlaw_bands_lib as ob  # noqa: E402


def cap_rim(sk: Skull, front: float = 0.10, side: float = 0.40, back: float = 0.18) -> Callable[[float], float]:
    """A cap's rim: `front` above the brow, `side` and `back` as fractions of the crown height."""
    return rim_line(sk.f_brow + front, side * sk.f_crown, back * sk.f_crown)


def face_veil(name: str, paint: Any, top: Optional[float] = None) -> Part:
    return ob.veil(name, paint, top=top)[0]


def face_ruff(name: str, paint: Any, sk: Skull, off: float = 0.034, width: float = 0.040, thick: float = 0.026,
              f_mid: Optional[float] = None, f_amp: float = 0.42, az_amp: float = 1.15, n: int = 40) -> Part:
    """A fur ruff round the face opening of a hood: an oval loop over the brow, down the cheeks, under the chin."""
    fm = sk.f_eyes - 0.08 if f_mid is None else f_mid
    pts, nrm = [], []
    centre = sk.c(0.40)
    for k in range(n + 1):
        th = 2.0 * math.pi * k / n
        f = fm + f_amp * math.cos(th)
        az = az_amp * math.sin(th)
        p = sk.pt(f, az, off + 0.010 * (1.0 - abs(math.cos(th))))
        pts.append(p)
        nv = p - centre
        nrm.append(nv / np.linalg.norm(nv))
    pts = np.array(pts)
    for _ in range(3):
        pts[1:-1] = 0.25 * pts[:-2] + 0.5 * pts[1:-1] + 0.25 * pts[2:]
    return ribbon(name, pts, np.array(nrm), width, thick, paint, n=12)


def tam(name: str, felt: Any, band_paint: Any, toorie_paint: Any, sk: Skull, puff: float = 0.034, lean_right: float = 0.45) -> List[Part]:
    """A Border bonnet: a tight headband, a wide flat crown overhanging toward the right, a toorie on top."""
    rim = cap_rim(sk, 0.11, 0.50, 0.34)

    def field(az: float, v: float) -> float:
        lean = 1.0 - lean_right * math.sin(az)
        return puff * lean * math.sin(math.pi * min(1.0, max(0.0, (v - 0.16) / 0.66))) ** 1.2
    d = dome(f"{name}_crown", felt, sk, rim, off=0.010, field=field, rows=18, n=44, top_lift=-0.010)
    b = band(f"{name}_band", band_paint, sk, lambda az: rim(az) + 0.028, 0.012, 0.030, thick=0.005)
    top = d.P[-1].mean(0)
    t = bead(f"{name}_toorie", toorie_paint, top + sk.up * 0.008, sk.up, 0.013)
    return [d, b, t]


def morion(name: str, steel: Any, comb_paint: Any, sk: Skull, comb_h: float = 0.032, brim_w: float = 0.040,
           peak: float = 0.040) -> List[Part]:
    """A steel bonnet: a bowl to the brow, a tall comb front to back, a boat-shaped brim turned up front and back."""
    rim = cap_rim(sk, 0.08, 0.46, 0.40)
    bowl = dome(f"{name}_bowl", steel, sk, rim, off=0.018, rows=18, n=44)
    bowl.paint = steel
    comb = crest(f"{name}_comb", comb_h, comb_paint, rows=5, cols=17, sweep=0.0, a0=-1.25, a1=1.65, thick=0.006, host_part=bowl)
    base, dirs = ring(sk, lambda az: rim(az) + 0.012, 0.020, 48)
    br = brim2(f"{name}_brim", steel, sk, base, dirs, lambda az: brim_w + 0.020 * abs(math.cos(az)) ** 2 - 0.012 * abs(math.sin(az)),
               lift=lambda az: peak * abs(math.cos(az)) ** 2 + 0.004, droop=lambda az: 0.0, thick=0.004)
    out = [bowl] + br
    if comb is not None:
        out.append(comb)
    return out


def capotain(name: str, felt: Any, band_paint: Any, buckle_paint: Any, sk: Skull, height: float = 0.150, taper: float = 0.20,
             brim_w: float = 0.048) -> List[Part]:
    """A tall tapering hat, flat-topped, a narrow brim, a band with a buckle at the front."""
    f_base = lambda az: sk.f_brow + 0.10 - 0.06 * back_w(az) + 0.0 * az
    crown = tall_crown(f"{name}_crown", felt, sk, f_base, 0.016, height, lambda t: 1.0 - taper * t, top_dome=0.004, lean=-0.06)
    base, dirs = ring(sk, f_base, 0.017, 48)
    br = brim2(f"{name}_brim", felt, sk, base, dirs, lambda az: brim_w, lift=lambda az: 0.006 * abs(math.sin(az)),
               droop=lambda az: 0.010 * front_w(az, 2.0), thick=0.005)
    bd = band(f"{name}_band", band_paint, sk, lambda az: f_base(az) + 0.11, 0.0185, 0.022, thick=0.004)
    bf = sk.pt(f_base(0.0) + 0.11, 0.0, 0.0185 + 0.006)
    bk = blob(f"{name}_buckle", bf, (0.026, 0.006, 0.022), buckle_paint, n=12, rows=5, out=sk.fwd, rigid_joint="Head")
    return [crown, bd, bk] + br


def wound_turban(name: str, cap_paint: Any, wrap_paints: Sequence[Any], sk: Skull, count: int = 8, f_lo: Optional[float] = None,
                 f_hi: Optional[float] = None, width: float = 0.044, thick: float = 0.0075, cross: float = 0.12, back_drop: float = 0.10,
                 off0: float = 0.0135, step: float = 0.0034, cap_front: float = 0.10, tail_paint: Any = None, tail_len: float = 0.16,
                 front_lift: float = 0.0) -> List[Part]:
    """A turban wound as it is worn: a close cap and `count` wraps of cloth, each crossing the last at the brow."""
    lo = sk.f_brow + 0.05 if f_lo is None else f_lo
    hi = 0.86 * sk.f_crown if f_hi is None else f_hi
    ws = wraps(name, lambda k: wrap_paints[k % len(wrap_paints)], sk, count, lo, hi, off0=off0, step=step, width=width, thick=thick,
               cross=cross, back_drop=back_drop, front_lift=front_lift)
    # the crown cloth domes up to close the top of the last wrap (a tall tagelmust has cloth over its crown, not a dip)
    capp = dome(f"{name}_cap", cap_paint, sk, cap_rim(sk, cap_front, 0.50, 0.30), off=0.012, rows=16, n=40)
    z_w = max(float(w.P[..., 2].max()) for w in ws)
    z_c = float(capp.P[..., 2].max())
    if z_w - 0.006 > z_c:
        lift = z_w - 0.006 - z_c
        capp = dome(f"{name}_cap", cap_paint, sk, cap_rim(sk, cap_front, 0.50, 0.30), off=0.012, rows=16, n=40,
                    field=lambda az, v: lift * max(0.0, (v - 0.35) / 0.65) ** 1.5)
    out = [capp] + ws
    if tail_paint is not None:
        # the loose end tucked under the last wrap at the back, falling to the nape on the left
        az0 = math.pi * 0.86
        pts, nrm = [], []
        for k in range(9):
            q = k / 8.0
            f = lo - back_drop * 0.9 + 0.02 - q * (tail_len / sk.H)
            p = sk.c(f) + sk.d(az0) * (sk.r(f, az0, fallback=0.055) + off0 + 0.012 + 0.010 * q)
            pts.append(p)
            nrm.append(sk.d(az0))
        out.append(ribbon(f"{name}_tail", np.array(pts), np.array(nrm), np.linspace(0.040, 0.034, 9), np.linspace(0.008, 0.004, 9), tail_paint))
    return out


def kasa(name: str, paint: Any, rim_paint: Any, sk: Skull, r_out: float = 0.20, rise: float = 0.075, f_seat: float = 0.10,
         dome_k: float = 0.55, peak_r: float = 0.010, thick: float = 0.006, rows: int = 10, n: int = 48) -> List[Part]:
    """A kasa (jingasa, sandogasa): a shallow cone or dome hat standing on a small inner ring (the head cushion).
    `rise` its height over the seat, `dome_k` 0 a straight cone .. 1 a round dome, `f_seat` above the brow."""
    f_seat_abs = sk.f_brow + f_seat
    seat, dirs = ring(sk, lambda az: f_seat_abs + 0.04 * back_w(az), 0.016, n)
    cz = float(np.mean(seat[:, 2]))
    c0 = sk.c(f_seat_abs) + sk.fwd * (-0.004)
    apex_z = max(cz + rise, sk.z_top() + 0.022)
    azs = _azs(n)
    top, und = [], []
    for k in range(rows):
        q = k / float(rows - 1)          # 0 apex .. 1 rim
        rr = peak_r + (r_out - peak_r) * q
        z_cone = apex_z - (apex_z - (cz - 0.012)) * q
        z_dome = apex_z - (apex_z - (cz - 0.012)) * (q * q)
        z = z_cone * (1.0 - dome_k) + z_dome * dome_k
        rt = [np.array([c0[0], c0[1], z]) + sk.d(az) * rr for az in azs]
        top.append(rt)
        und.append([p - sk.up * thick for p in rt])
    top, und = np.array(top), np.array(und)
    edge = 0.5 * (top[-1] + und[-1]) + np.array([sk.d(az) for az in azs]) * 0.004
    Q = np.concatenate([top, edge[None], und[::-1]], axis=0)
    hat = Part(f"{name}_hat", Q, True, ["body"] * Q.shape[0], paint, rigid_joint="Head")
    # the rim's lacquered edge
    rim_pts = np.array([np.array([c0[0], c0[1], float(top[-1][j][2]) - 0.5 * thick]) + sk.d(az) * (r_out + 0.002) for j, az in enumerate(azs)] + [None][:0])
    rp = np.vstack([rim_pts, rim_pts[:1]])
    rim_ring = ribbon(f"{name}_rim", rp, np.array([sk.d(az) for az in list(azs) + [azs[0]]]), 0.012, 0.010, rim_paint, n=8)
    # the seat cushion under it
    cush = band(f"{name}_seat", rim_paint, sk, lambda az: f_seat_abs + 0.04 * back_w(az) + 0.010, 0.012, 0.026, thick=0.006)
    return [hat, rim_ring, cush]


def tengai(name: str, straw: Any, sk: Skull, off: float = 0.045, f_rim: float = -0.16, rim_paint: Any = None) -> List[Part]:
    """The komuso's basket: a deep woven hood of rush over the whole head to the chin, a rolled rim."""
    rim = lambda az: f_rim + 0.05 * back_w(az)
    field = lambda az, v: 0.010 * math.sin(math.pi * v) + 0.010 * front_w(az, 2.0) * (1.0 - v)
    b = dome(f"{name}_basket", straw, sk, rim, off=off, field=field, rows=20, n=44, top_lift=-0.004)
    out = [b]
    if rim_paint is not None:
        rp = np.vstack([b.P[0], b.P[0][:1]])
        cn = b.P[0].mean(0)
        nrm = [(p - cn) / np.linalg.norm(p - cn) for p in rp]
        out.append(ribbon(f"{name}_rim", rp, np.array(nrm), 0.012, 0.012, rim_paint, n=8))
    return out


def zukin(name: str, cloth: Any, mask_paint: Any, sk: Skull, back_drop: float = -0.16, mask_top: Optional[float] = None) -> List[Part]:
    """The shinobi's hood: a close cloth hood to the shoulders with the face cloth over nose and mouth, eyes left bare."""
    hd = ob.hood_up(f"{name}_hood", cloth, open_front=0.82, low=back_drop, ease=0.020, ease_low=0.036)
    out = [hd]
    if mask_paint is not None:
        out.append(face_veil(f"{name}_mask", mask_paint, top=mask_top))
    return out


def pelt_hood(name: str, fur: Any, sk: Skull, brow_reach: float = 0.034, ears: Optional[Any] = None, ear_len: float = 0.045,
              tuft_paint: Any = None, eye_paint: Any = None, hood_low: float = -0.20, open_front: float = 0.88) -> List[Part]:
    """A beast's pelt worn as a hood: the hood, the animal's skull cap over the crown jutting forward over the brow, its
    ears, and glass eyes where the animal's were."""
    hd = ob.hood_up(f"{name}_hood", fur, open_front=open_front, low=hood_low, ease=0.030, ease_low=0.046)
    rim = cap_rim(sk, 0.06, 0.56, 0.56)

    def field(az: float, v: float) -> float:
        return brow_reach * front_w(az, 3.0) * math.sin(math.pi * min(1.0, v / 0.55)) ** 0.8
    skull = dome(f"{name}_scalp", fur, sk, rim, off=0.031, field=field, rows=16, n=40)
    out = [hd, skull]
    if ears is not None:
        for side, sg in (("L", 1.0), ("R", -1.0)):
            az = sg * 0.95
            root = sk.pt(0.84 * sk.f_crown, az, 0.030)
            along = sk.up * 0.9 + sk.d(az) * 0.35 + sk.bk * 0.15
            out.append(vane(f"{name}_ear{side}", ears, root, along, sk.d(az + sg * math.pi / 2), ear_len,
                            lambda t: 0.046 * (1.0 - t) ** 0.85 + 0.003, curl=0.008, rows=8, cols=6, thick=0.005))
            if tuft_paint is not None:
                tip = root + along / np.linalg.norm(along) * ear_len
                out.append(horn(f"{name}_tuft{side}", [tip - sk.up * 0.004, tip + sk.up * 0.012, tip + sk.up * 0.022 + sk.d(az) * 0.006],
                                0.0035, 0.0008, tuft_paint, n=6, rows=5, rigid_joint="Head"))
    if eye_paint is not None:
        for side, sg in (("L", 1.0), ("R", -1.0)):
            az = sg * 0.34
            p = sk.pt(sk.f_brow + 0.16, az, 0.031 + brow_reach * front_w(az, 3.0) * 0.85 + 0.006)
            out.append(bead(f"{name}_eye{side}", eye_paint, p, sk.d(az) + sk.up * 0.3, 0.008))
    return out


def horned_cap(name: str, fur: Any, horn_paint: Any, sk: Skull, span: float = 0.13, rise: float = 0.08, r0: float = 0.016,
               fwd_curl: float = 0.05, band_paint: Any = None, off: float = 0.020) -> List[Part]:
    """A fur cap with a pair of horns springing from the temples, out, up and forward at the tip."""
    rim = cap_rim(sk, 0.08, 0.40, 0.18)
    cap = dome(f"{name}_cap", fur, sk, rim, off=off, rows=16, n=40)
    out = [cap]
    for side, sg in (("L", 1.0), ("R", -1.0)):
        az = sg * 1.15
        f0 = 0.78 * sk.f_crown
        root = sk.pt(f0, az, off - 0.004)
        out_d = sk.d(sg * math.pi / 2)
        p1 = root + out_d * (span * 0.45) + sk.up * (rise * 0.15)
        p2 = root + out_d * (span * 0.85) + sk.up * (rise * 0.55) + sk.fwd * (fwd_curl * 0.3)
        p3 = root + out_d * span + sk.up * rise + sk.fwd * fwd_curl
        out.append(horn(f"{name}_horn{side}", [root - out_d * 0.008, p1, p2, p3], r0, 0.0025, horn_paint, n=12, rows=12, rigid_joint="Head"))
    if band_paint is not None:
        out.append(band(f"{name}_band", band_paint, sk, lambda az: rim(az) + 0.020, off + 0.003, 0.022, thick=0.005))
    return out


def earflap_cap(name: str, felt: Any, flap_paint: Any, sk: Skull, flap_bot: float = 0.02, off: float = 0.016) -> List[Part]:
    """A felt cap with ear-flaps hanging to the jaw and a back flap over the nape."""
    rim = cap_rim(sk, 0.09, 0.46, 0.30)
    cap = dome(f"{name}_cap", felt, sk, rim, off=off, rows=16, n=40)
    out = [cap]
    for side, sg in (("L", 1.0), ("R", -1.0)):
        a0, a1 = (0.95, 2.05) if sg > 0 else (-2.05, -0.95)
        out.append(curtain(f"{name}_flap{side}", flap_paint, sk, 0.46 * sk.f_crown, flap_bot, a0, a1, off + 0.002, flare=0.006,
                           ease_low=0.018, rows=7, n=12, rigid=True))
    return out


def spangenhelm(name: str, plate: Any, rib_paint: Any, sk: Skull, ribs: int = 4, nasal: bool = True, finial: Any = None,
                aventail: Any = None, av_low: float = -0.26, brow_paint: Any = None, off: float = 0.019) -> List[Part]:
    """A segmented helm: a bowl in plates, `ribs` bands over it to a finial, a brow band, a nasal, a mail or cloth
    aventail hanging from the rim round the back and sides."""
    rim = cap_rim(sk, 0.10, 0.44, 0.26)
    bowl = dome(f"{name}_bowl", plate, sk, rim, off=off, rows=18, n=48, top_lift=0.004)
    bowl.paint = plate
    out = [bowl]
    rows = bowl.P.shape[0]
    n = bowl.P.shape[1]
    centre = sk.c(0.62 * sk.f_crown)
    for k in range(ribs):
        j = int(round(k * n / ribs)) % n
        pts = bowl.P[2:rows - 1, j]
        nrm = [(p - centre) / np.linalg.norm(p - centre) for p in pts]
        pts = np.array([p + nv * 0.003 for p, nv in zip(pts, nrm)])
        out.append(ribbon(f"{name}_rib{k}", pts, np.array(nrm), 0.016, 0.004, rib_paint, n=8))
    if brow_paint is not None:
        out.append(band(f"{name}_brow", brow_paint, sk, lambda az: rim(az) + 0.016, off + 0.004, 0.026, thick=0.004))
    if nasal:
        top = sk.pt(sk.f_brow + 0.14, 0.0, off + 0.006)
        bot = sk.pt(sk.f_nose + 0.05, 0.0, 0.020)
        nrm = np.array([sk.fwd, sk.fwd, sk.fwd])
        out.append(ribbon(f"{name}_nasal", np.array([top, 0.5 * (top + bot) + sk.fwd * 0.004, bot]), nrm, 0.016, 0.004, rib_paint, n=8))
    if finial is not None:
        z = bowl.P[-1].mean(0)
        out.append(horn(f"{name}_finial", [z - sk.up * 0.004, z + sk.up * 0.018, z + sk.up * 0.040], 0.007, 0.0015, finial, n=10, rows=6,
                        rigid_joint="Head"))
    if aventail is not None:
        # round the back and sides from cheek to cheek (az 1.30 .. 2pi-1.30), open at the face
        out.append(curtain(f"{name}_aventail", aventail, sk, 0.40 * sk.f_crown, av_low, 1.30, 2.0 * math.pi - 1.30, off + 0.002,
                           flare=0.036, ease_low=0.040, rows=10, n=32))
    return out


def frill(name: str, paint: Any, sk: Skull, blades: int = 9, length: float = 0.11, spread: float = 1.25, f_root: Optional[float] = None,
          off: float = 0.030, tilt: float = 0.35, w: float = 0.034, tip_paint: Any = None, r0: float = 0.030) -> List[Part]:
    """A stiff pleated frill fanning behind the head (the Red Frills): one fan of `blades` pleats in the plane behind the
    crown, radiating from `r0` to `length` over +-`spread` rad from upright, leaning back by `tilt`, its edge scalloped
    between the ribs; `tip_paint` beads each rib's end (the tin)."""
    fr = 0.70 * sk.f_crown if f_root is None else f_root
    C = sk.pt(fr, math.pi, off)
    cols = 2 * blades + 1
    rows = 8
    Q = np.zeros((rows, cols, 3))
    for i in range(rows):
        q = i / float(rows - 1)
        for j in range(cols):
            th = -spread + 2.0 * spread * j / float(cols - 1)
            rib = (j % 2 == 0)
            r1 = length * (1.0 - 0.22 * abs(th) / max(spread, 1e-6)) * (1.0 if rib else 0.86)
            r = r0 + (r1 - r0) * q
            d = sk.up * math.cos(th) + sk.left * math.sin(th)
            pleat = (0.006 if rib else -0.006) * q
            Q[i, j] = C + d * r + sk.bk * (tilt * (r - r0) + pleat)
    fan = pf.solidify_plate_grid(f"{name}_fan", Q, paint, ref_origin=C - sk.bk * 0.05, thick=0.0028, rim_lip=0.0008, rigid_joint="Head")
    fan.paint = paint
    out = [fan]
    if tip_paint is not None:
        for j in range(0, cols, 2):
            out.append(bead(f"{name}_tip{j // 2}", tip_paint, Q[-1, j] + sk.bk * 0.002, Q[-1, j] - C, 0.0055))
    return out
