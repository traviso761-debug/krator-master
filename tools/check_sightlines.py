#!/usr/bin/env python3
"""tools/check_sightlines.py: can the people in a place built for watching see what they came to watch? (ASSET-PACK-NOTES.md,
ideas 33 and 34; HANDOFF-PACK-LESSONS-2026-12-16.md, job A). Ratcheted (tools/ratchet.py).

  python tools/check_sightlines.py                  every piece kits/sightlines.json lists, from godot/data/kits
  python tools/check_sightlines.py --root=<checkout> the same over another checkout's exports
  python tools/check_sightlines.py voth iziz-capital only these kits' pieces
  ... --list | --write-baseline | --sections        every finding | accept today's | print each line's places

A piece is read from its kit's GLB (variant 0, in its own frame, the triangles `check_coplanar.piece_triangles` reads).
The stage (sand, floor, pit: the lowest upward face at the piece's centre, or the `centre` kits/sightlines.json gives,
with 3 m of room over it, never the bottom of a footing sunk under the ground) is found by casting down; its edge, along
each of `lines` lines out from the centre (the first at `angle0`, 10 degrees by default: off the 15, 22.5 and 45 degree
steps a ring's columns and stairs stand on), is where the drawn surface first rises over the stage. Along each line
outwards from that edge, every 0.5 m, every upward face is a place to watch from when it is flat for 0.6 m round it (a
ledge, a parapet's top or a rail is not) and has 1.5 m of room over it; a place at the stage's own level or below it is
not one. From an eye 1.2 m over the place, three rays go to chest height (1.2 m) over the stage: its centre and two
points across it, halfway to its edge to the left and to the right as the watcher faces it. The place sees when one of
them is clear. Faces that blend or mask (glass, mesh fencing, chain) and materials named for netting, chain, grilles or
lattice are clear. A piece with rooms or passages under its stands sets "under": "skip": a place with a face under 60
degrees from level (the stands' underside, seat or rake) within 8 m over it is left out.

A piece fails when fewer than half its places see (`MIN_SEE`). Its key "<kit>/<piece>: blind" counts the places that do not,
so the ratchet holds a failing piece where it is and a fixed one drops out. kits/sightlines.json lists the pieces; a new
place people watch from (an arena, a theatre, a council pit, a dojo's gallery) goes in it.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import check_coplanar  # noqa: E402
import ratchet  # noqa: E402

NAME = 'check_sightlines'
KITS_DIR = os.path.join(ROOT, 'godot', 'data', 'kits')
LIST = os.path.join(ROOT, 'kits', 'sightlines.json')
EYE = 1.2          # m over the place
CHEST = 1.2        # m over the stage
HEADROOM = 1.5     # m clear over a place
STAGE_ROOM = 3.0   # m clear over the stage
UNDER = 8.0        # m: with "under": "skip", a place with a floor-like face this close overhead is under the stands
FLAT = 0.3         # m: the place is flat this far each way (0.6 m across)
FLAT_TOL = 0.06    # m
STEP = 0.5         # m between places along a line
RISE = 0.25        # m: the stage ends where the surface rises this much over it
MIN_SEE = 0.5      # a piece passes when at least this share of its places see
CELL = 0.2         # m: the walk's grid
SAMPLE = 0.1       # m: faces are sampled this finely onto it
WALK_STEP = 0.45   # m: the walker steps up or down this much between cells (core/walk's KWALK.reach)
BODY = 1.7         # m clear over a floor to stand on it
KNEE = 0.3         # m: anything lower than this over a floor (a tread's edge in the same cell) does not stop the walker
MIN_REACH = 0.9    # a piece passes when at least this share of its places are walked to from the street
CLEAR_WORDS = ('chain', 'netting', '_net', 'net_', 'grille', 'lattice', 'mesh_fence', 'fencemesh', 'wire')


class Mesh:
    """Triangles with their bounds, for segment casts (numpy, Moller-Trumbore on the triangles the segment's box meets)."""

    def __init__(self, tris):
        self.t = tris.astype(np.float64)
        self.lo = self.t.min(axis=1)
        self.hi = self.t.max(axis=1)
        self.e1 = self.t[:, 1] - self.t[:, 0]
        self.e2 = self.t[:, 2] - self.t[:, 0]

    def cast(self, o, d, length):
        """(distance to the first hit along d within length, the hit triangle's index) or (None, None)."""
        o = np.asarray(o, float)
        d = np.asarray(d, float)
        end = o + d * length
        blo = np.minimum(o, end) - 1e-4
        bhi = np.maximum(o, end) + 1e-4
        sel = np.nonzero(np.all(self.hi >= blo, axis=1) & np.all(self.lo <= bhi, axis=1))[0]
        if sel.size == 0:
            return None, None
        e1, e2, v0 = self.e1[sel], self.e2[sel], self.t[sel, 0]
        p = np.cross(d, e2)
        det = np.einsum('ij,ij->i', e1, p)
        ok = np.abs(det) > 1e-12
        inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
        s = o - v0
        u = np.einsum('ij,ij->i', s, p) * inv
        q = np.cross(s, e1)
        v = (q @ d) * inv
        t = np.einsum('ij,ij->i', e2, q) * inv
        hit = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-5) & (t <= length)
        if not hit.any():
            return None, None
        k = np.argmin(np.where(hit, t, np.inf))
        return float(t[k]), int(sel[k])

    def normal_y(self, k):
        n = np.cross(self.e1[k], self.e2[k])
        ln = np.linalg.norm(n)
        return abs(n[1] / ln) if ln > 0 else 0.0


DOWN = np.array([0.0, -1.0, 0.0])
UP = np.array([0.0, 1.0, 0.0])


def tops(m, x, z, y_top, y_floor):
    """Every upward face under (x, z), from the top down to y_floor: [(y, triangle)]."""
    out = []
    y = y_top
    for _ in range(64):
        t, k = m.cast((x, y, z), DOWN, y - y_floor + 0.5)
        if t is None:
            break
        hy = y - t
        if m.normal_y(k) > 0.8:
            out.append(hy)
        y = hy - 0.01
    return out


def surface_at(m, x, z, y, tol=FLAT_TOL):
    """Is there an upward face within tol of y at (x, z)?"""
    t, k = m.cast((x, y + tol, z), DOWN, 2 * tol)
    return t is not None


def piece_sightlines(tris, clear_mask, spec, door_mask=None):
    """{'places', 'see', 'stage', 'sections'} for one piece; tris in the piece's frame (y up)."""
    solid = Mesh(tris[~clear_mask]) if (~clear_mask).any() else Mesh(tris[:1] * 0 - 1e6)
    lo = tris.reshape(-1, 3).min(axis=0)
    hi = tris.reshape(-1, 3).max(axis=0)
    cx, cz = spec.get('centre') or [(lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2]
    top = hi[1] + 1.0
    # the stage: the lowest upward face at the centre with STAGE_ROOM clear over it (not a canopy or roof over the middle,
    # not a cellar under the sand)
    ys = None
    for y in tops(solid, cx, cz, top, lo[1] - 0.5):
        ht, _ = solid.cast((cx, y + 0.02, cz), UP, STAGE_ROOM)
        if ht is None and (y > lo[1] + 0.05 or y > -0.5):   # the bottom of a footing or skirt sunk under the ground is not a stage
            ys = y
    if ys is None:
        return {'places': 0, 'see': 0, 'stage': None, 'sections': [], 'error': 'no open floor under the centre'}
    reach = math.hypot(hi[0] - lo[0], hi[2] - lo[2]) / 2 + 1.0
    lines = int(spec.get('lines', 8))
    skip_under = spec.get('under') == 'skip'
    within = spec.get('within')
    a0 = math.radians(float(spec.get('angle0', 10.0)))
    places = see = 0
    sections, pts = [], []
    for li in range(lines):
        a = a0 + 2 * math.pi * li / lines
        dx, dz = math.cos(a), math.sin(a)
        # the stage's edge on this line
        edge = None
        r = 0.25
        while r < reach:
            hs = tops(solid, cx + dx * r, cz + dz * r, top, ys - 1.0)
            if hs and hs[0] > ys + RISE:
                edge = r
                break
            r += 0.25
        if edge is None:
            sections.append((math.degrees(a), None, []))
            continue
        sr = float(spec.get('stage_r') or edge)
        targets = [np.array([cx, ys + CHEST, cz]),
                   np.array([cx - dz * sr * 0.5, ys + CHEST, cz + dx * sr * 0.5]),
                   np.array([cx + dz * sr * 0.5, ys + CHEST, cz - dx * sr * 0.5])]
        row = []
        r = edge
        while r <= reach:
            px, pz = cx + dx * r, cz + dz * r
            if within and ((px - cx) / within[0]) ** 2 + ((pz - cz) / within[1]) ** 2 > 1.0:
                break   # past the stands (the spec's ellipse): a roof behind them, not a seat
            for y in tops(solid, px, pz, top, ys + 0.3):
                if y < ys + 0.3:
                    continue   # the stage's own level, or the ground under the stands
                ht, _ = solid.cast((px, y + 0.02, pz), UP, HEADROOM)
                if ht is not None:
                    continue
                if skip_under:
                    ht, hk = solid.cast((px, y + 0.02, pz), UP, UNDER)
                    if ht is not None and solid.normal_y(hk) > 0.5:
                        continue   # under the stands: a room or a passage, not a place to watch from
                flat = all(surface_at(solid, px + ox, pz + oz, y)
                           for ox, oz in ((dx * FLAT, dz * FLAT), (-dx * FLAT, -dz * FLAT), (-dz * FLAT, dx * FLAT), (dz * FLAT, -dx * FLAT)))
                if not flat:
                    continue
                eye = np.array([px, y + EYE, pz])
                ok = False
                for tg in targets:
                    v = tg - eye
                    ln = float(np.linalg.norm(v))
                    ht, _ = solid.cast(eye, v / ln, ln - 0.05)
                    if ht is None:
                        ok = True
                        break
                places += 1
                see += ok
                pts.append((px, y, pz))
                row.append((round(r, 1), round(y - ys, 1), ok))
            r += STEP
        sections.append((math.degrees(a), round(edge, 2), row))
    walk_tris = tris if door_mask is None else tris[~door_mask]   # doors stand open for the walk; glass and netting do not
    walked = walk_reach(walk_tris, pts) if spec.get('walk', True) and pts else None
    return {'places': places, 'see': see, 'stage': round(float(ys), 2), 'sections': sections,
            'reached': None if walked is None else int(sum(walked)), 'walked': walked}


def _sample(tris):
    """Points over every triangle at SAMPLE spacing (float32, (N, 3)) and whether each lies on a level face (either side)."""
    t = tris.astype(np.float32)
    e1, e2 = t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]
    n = np.cross(e1, e2)
    ln = np.linalg.norm(n, axis=1)
    level = np.abs(n[:, 1]) > 0.9 * np.maximum(ln, 1e-12)   # within 26 degrees of level: a tread, a floor, a ramp, not a roof
    L = np.max(np.stack([np.linalg.norm(e1, axis=1), np.linalg.norm(e2, axis=1), np.linalg.norm(t[:, 2] - t[:, 1], axis=1)]), axis=0)
    m = np.clip(np.ceil(L / SAMPLE).astype(np.int64), 1, 600)
    pts, lev = [], []
    for mv in np.unique(m):
        sel = np.nonzero(m == mv)[0]
        i, j = np.meshgrid(np.arange(mv + 1), np.arange(mv + 1), indexing='ij')
        keep = i + j <= mv
        a = (i[keep] / mv).astype(np.float32)
        b = (j[keep] / mv).astype(np.float32)
        for c0 in range(0, len(sel), max(1, 2000000 // len(a))):
            T = t[sel[c0:c0 + max(1, 2000000 // len(a))]]
            P = T[:, None, 0, :] + a[None, :, None] * (T[:, None, 1, :] - T[:, None, 0, :]) + b[None, :, None] * (T[:, None, 2, :] - T[:, None, 0, :])
            pts.append(P.reshape(-1, 3))
            lev.append(np.repeat(level[sel[c0:c0 + len(T)]], len(a)))
    return np.concatenate(pts), np.concatenate(lev)


def walk_reach(tris, places, margin=2.0):
    """For each place (x, y, z): is it walked to from the open ground round the piece? A floor is a level face (or the
    ground, y 0) in a CELL with nothing from KNEE to BODY over it; the walker goes to a neighbouring cell's floor within
    WALK_STEP up or down. Returns [bool] in the places' order."""
    from collections import deque
    P, lev = _sample(tris)
    lo = P.min(axis=0) - margin
    hi = P.max(axis=0) + margin
    nx = int(math.ceil((hi[0] - lo[0]) / CELL)) + 1
    nz = int(math.ceil((hi[2] - lo[2]) / CELL)) + 1
    ix = np.clip(((P[:, 0] - lo[0]) / CELL).astype(np.int64), 0, nx - 1)
    iz = np.clip(((P[:, 2] - lo[2]) / CELL).astype(np.int64), 0, nz - 1)
    key = ix * nz + iz
    order = np.lexsort((P[:, 1], key))
    key, ys, lev = key[order], P[order, 1], lev[order]
    uk, st = np.unique(key, return_index=True)
    en = np.append(st[1:], len(key))
    floors = {}
    for k, a, b in zip(uk.tolist(), st.tolist(), en.tolist()):
        y = ys[a:b]
        cand = np.concatenate([[0.0], y[lev[a:b]]])
        cand = np.unique(np.round(cand / 0.05) * 0.05)
        ok = []
        for h in cand.tolist():
            if np.searchsorted(y, h + KNEE) == np.searchsorted(y, h + BODY):
                ok.append(h)
        floors[int(k)] = ok
    ground = [0.0]
    fl = lambda k: floors.get(k, ground)
    seen = set()
    q = deque()
    for i in range(nx):
        for j in (0, nz - 1):
            q.append((i * nz + j, 0.0))
    for j in range(nz):
        for i in (0, nx - 1):
            q.append((i * nz + j, 0.0))
    while q:
        k, h = q.popleft()
        if (k, h) in seen or h not in fl(k):
            continue
        seen.add((k, h))
        i, j = divmod(k, nz)
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ii, jj = i + di, j + dj
            if 0 <= ii < nx and 0 <= jj < nz:
                kk = ii * nz + jj
                for h2 in fl(kk):
                    if abs(h2 - h) <= WALK_STEP + 1e-6 and (kk, h2) not in seen:
                        q.append((kk, h2))
    out = []
    for x, y, z in places:
        k = int(min(nx - 1, max(0, (x - lo[0]) // CELL))) * nz + int(min(nz - 1, max(0, (z - lo[2]) // CELL)))
        out.append(any((k, h) in seen for h in fl(k) if abs(h - y) <= 0.12))
    return out


def seats_see(tris, clear_mask, seats, stage, stage_r, eye=EYE, chest=CHEST):
    """For a list of seats (x, y, z: the seat's surface, the piece's frame, y up): does each see the stage? stage is
    (x, y, z) of the stage's centre on its surface, stage_r its radius. The same eye, targets and clear faces as the check.
    Returns [bool] in the seats' order."""
    solid = Mesh(tris[~clear_mask])
    c = np.asarray(stage, float)
    out = []
    for sx, sy, sz in seats:
        e = np.array([sx, sy + eye, sz])
        d = c[[0, 2]] - e[[0, 2]]
        ln = float(np.linalg.norm(d)) or 1.0
        dx, dz = d[0] / ln, d[1] / ln
        ok = False
        for tg in (c + (0, chest, 0), c + (-dz * stage_r * 0.5, chest, dx * stage_r * 0.5),
                   c + (dz * stage_r * 0.5, chest, -dx * stage_r * 0.5)):
            v = tg - e
            n = float(np.linalg.norm(v))
            if solid.cast(e, v / n, n - 0.05)[0] is None:
                ok = True
                break
        out.append(ok)
    return out


def piece_mesh(path, key):
    """(tris, clear_mask) of a kit GLB's piece `key` (its variant 0), in the piece's own frame: for seats_see."""
    js, binc = check_coplanar._split(glb.view(path))
    i = {n.get('name'): k for k, n in enumerate(js.get('nodes', []))}[key + '__v0']
    tris, parts, names, blend = check_coplanar.piece_triangles(js, binc, i)
    return tris, clear_parts(names, blend, js)[parts]


def clear_parts(names, blend, js):
    mats = js.get('materials') or []
    masked = [m.get('alphaMode') in ('BLEND', 'MASK') for m in mats] + [False]
    out = []
    for k, n in enumerate(names):
        low = n.lower()
        out.append(bool(blend[k]) or (k < len(masked) and masked[k]) or any(w in low for w in CLEAR_WORDS))
    return np.array(out, bool)


def load_list():
    with open(LIST, encoding='utf-8') as fh:
        d = json.load(fh)
    return {k: v for k, v in d.items() if not k.startswith('_')}


def kit_pieces(kid, path, specs):
    """{piece: result} for the listed pieces of one kit."""
    data = glb.view(path)
    js, binc = check_coplanar._split(data)
    idx = {n.get('name'): i for i, n in enumerate(js.get('nodes', []))}
    out = {}
    for key, spec in specs.items():
        i = idx.get(key + '__v0')
        if i is None:
            out[key] = {'error': 'no %s__v0 in %s' % (key, os.path.basename(path))}
            continue
        tris, parts, names, blend = check_coplanar.piece_triangles(js, binc, i)
        clear = clear_parts(names, blend, js)[parts]
        door = np.array(['door' in n.lower() for n in names], bool)[parts] if len(names) else None
        out[key] = piece_sightlines(tris, clear, spec, door)
    return out


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]
    kits_dir = os.path.join(roots[0], 'godot', 'data', 'kits') if roots else KITS_DIR
    show = '--sections' in argv
    flags = [a for a in argv if a in ('--list', '--write-baseline')]
    only = [a for a in argv if not a.startswith('--')]
    by_kit = {}
    for k, spec in load_list().items():
        kid, key = k.split('/', 1)
        if only and kid not in only:
            continue
        by_kit.setdefault(kid, {})[key] = spec
    findings, detail, pres = {}, {}, set()
    for kid in sorted(by_kit):
        path = os.path.join(kits_dir, kid + '.glb')
        if not os.path.isfile(path):
            print('check_sightlines: no %s (export it: python tools/kit_pack.py --export-glb %s)' % (path, kid))
            continue
        try:
            res = kit_pieces(kid, path, by_kit[kid])
        except MemoryError:
            print('check_sightlines: %s not checked, out of memory' % kid)
            continue
        for key, r in res.items():
            pres.add('%s/%s: ' % (kid, key))
            if 'error' in r:
                print('check_sightlines: %s/%s: %s' % (kid, key, r['error']))
                continue
            n, s = r['places'], r['see']
            share = s / n if n else 0.0
            print('  %-40s %4d of %4d places see the stage (%3.0f%%), stage at y %.2f' % (
                kid + '/' + key, s, n, 100 * share, r['stage']))
            if r.get('reached') is not None:
                print('  %-40s %4d of %4d places walked to from the street (%3.0f%%)' % (
                    '', r['reached'], n, 100 * r['reached'] / n))
                if r['reached'] < MIN_REACH * n:
                    k = '%s/%s: unreached' % (kid, key)
                    findings[k] = n - r['reached']
                    detail[k] = ['%d of %d places walked to from the street' % (r['reached'], n)]
            if show:
                wi = iter(r.get('walked') or [])
                for ang, edge, row in r['sections']:
                    print('      %5.1f deg, stage edge %s m: %s' % (ang, edge, ' '.join(
                        '%.1f:%.1f%s%s' % (rr, yy, '' if ok else 'x', '' if next(wi, True) else 'u') for rr, yy, ok in row)))
            if n == 0 or share < MIN_SEE:
                k = '%s/%s: blind' % (kid, key)
                findings[k] = max(1, n - s)
                detail[k] = ['%d of %d places see the stage' % (s, n)]
    return ratchet.main(NAME, findings, flags, detail, what='blind or unreached place',
                        scope=lambda k: k[:k.find(': ') + 2] in pres)


if __name__ == '__main__':
    sys.exit(main())
