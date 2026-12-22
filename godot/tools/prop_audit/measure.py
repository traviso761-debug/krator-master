#!/usr/bin/env python3
"""The prop audit's checks on moving parts (2026-12-22): reads what sweep.gd wrote (every rigged piece's meshes and the poses its own
driver gave it) and measures the travel.

  python godot/tools/prop_audit/measure.py --in=<dir with sweep.json, sweep.bin> --out=<file.json> [--only=<id,id>] [--jobs=6]
  python godot/tools/prop_audit/measure.py --selftest                       a small machine, clean and with one fault at a time
  python godot/tools/prop_audit/measure.py --in=<dir> --faults=<id,id,...>     each check on a real rig with a fault put in

Per mover (metres, radians):
  clip     two solids apart at rest (under 2 mm shared) that share more than CLIP at some point of the travel: depth, extent, share of
           the travel, where. Solids in contact at rest are a joint, and are reported only when they go BITE deeper than they were
  float    the mover touches nothing at rest: gap
  detach   it touches at rest and comes away: the widest gap
  axis     a round part that turns about a line that is not its own: angle, offset
  joint    a mover that turns about a line its joint does not lie on: how far the nearest contact at rest is from the line
  loop     a looping clip whose end is not its start: the jump
  snap     how far the mover jumps when the station goes from idle to work (the rig changes the amplitude in one frame)
  slip     two moving parts in contact whose surfaces run at different speeds: the difference against the faster one
  link     a drum that turns one way while its load goes up and down; a load and counterweight that go the same way
  ground   it goes below the floor
  operator the worker's place (operator_offset) is inside the machine, or in the path of a moving part
"""
import json
import multiprocessing as mp
import os
import re
import sys
import time

import numpy as np

import geom
from geom import gap, solids

CLIP, BITE, EXTENT = 0.010, 0.030, 0.08
FX = re.compile(r'flame|fire(?!clay|brick|wood|_?box|_?pot)|glow|steam|smoke|spark|beam_?light|water|foam|splash|halo|ember|plume|mist|liquid|molten', re.I)
SOFT = re.compile(r'rope|cord|chain|cable|hemp|cloth|canvas|sail|felt|silk|leather|hide|rawhide|net|thread|yarn|wool|strap', re.I)
_B = None


def M(a):
    return np.vstack([np.array(a, float).reshape(3, 4), [0, 0, 0, 1]])


def Ms(a):
    a = np.array(a, float).reshape(-1, 3, 4)
    return np.concatenate([a, np.tile([[[0, 0, 0, 1.]]], (len(a), 1, 1))], 1)


def ap(X, P):
    return P @ X[:3, :3].T + X[:3, 3]


class Body:
    def __init__(self, name, S, poses, rest, mode):
        self.name, self.S, self.poses, self.rest, self.mode = name, S, poses, rest, mode
        self.lo = np.array([s.lo for s in S]).reshape(-1, 3)
        self.hi = np.array([s.hi for s in S]).reshape(-1, 3)

    def pts(self, cap=1500):
        P = np.concatenate([s.samples(0.04, 200) for s in self.S])
        return P if len(P) <= cap else P[np.random.default_rng(0).choice(len(P), cap, replace=False)]


def load(sub, meshes, binf):
    """the piece's bodies: the base first, then a body a mover, each in its own frame; runs {name: (n, 4, 4)} poses"""
    mats = {}
    parts = {}
    rests = {'': np.eye(4)}
    unscale = {}                       # a door is a unit cube stretched by its node: the stretch goes into the geometry, so depths stay in metres
    for m in sub['movers']:
        X = M(m['rest'])
        unscale[m['path']] = np.diag([*(1 / np.maximum(np.linalg.norm(X[:3, :3], axis=0), 1e-6)), 1.0])
        rests[m['path']] = X @ unscale[m['path']]
    for mi in sub['mis']:
        if mi['skin']:
            continue
        X = np.linalg.inv(rests[mi['mover']]) @ M(mi['xf'])
        for s in meshes[mi['mesh']]:
            nm = s['mat'] or mi['path'].split('/')[-1]
            leaf = mi['path'].split('/')[-1]        # a node named after the piece says nothing (a kiln_fire_watch is no fire)
            if FX.search(nm if s['mat'] else '') or (leaf != sub['id'] and FX.search(leaf)) or s['alpha']:
                continue
            V = np.frombuffer(binf, '<f4', s['nv'] * 3, s['v']).reshape(-1, 3).astype(float)
            I = np.frombuffer(binf, '<i4', s['ni'], s['i']).reshape(-1, 3)
            T = ap(X, V)[I]
            parts.setdefault(mi['mover'], []).append((T, mats.setdefault(nm, len(mats))))
    names = list(mats)
    runs = [r['name'] for r in sub['runs']]
    out = []
    for path in [''] + [m['path'] for m in sub['movers']]:
        if path not in parts:
            if path == '':
                out.append(Body('', [], None, np.eye(4), ''))
            continue
        ps = parts[path]
        S, _ = solids(np.concatenate([p[0] for p in ps]), np.concatenate([np.full(len(p[0]), p[1]) for p in ps]))
        S = [s for s in S if s.size > 0.004]
        mv = next((m for m in sub['movers'] if m['path'] == path), None)
        out.append(Body(path, S, {r: Ms(mv['poses'][r]) @ unscale[path] for r in runs} if mv else None, rests[path], (sub.get('modes', {}).get(path) or {}).get('mode', '')))
    return out, names


def rel(A, B, run, n):
    """A's points into B's frame, at rest and at each sample"""
    a0, b0 = A.rest, B.rest
    Pa = A.poses[run] if A.poses else np.tile(a0, (n, 1, 1))
    Pb = B.poses[run] if B.poses else np.tile(b0, (n, 1, 1))
    return np.linalg.inv(b0) @ a0, np.linalg.inv(Pb) @ Pa


def boxes(lo, hi, R):
    """axis boxes of the boxes lo..hi moved by each of R: (len(R), n, 3) twice"""
    c, h = (lo + hi) / 2, (hi - lo) / 2
    C = np.einsum('rij,nj->rni', R[:, :3, :3], c) + R[:, None, :3, 3]
    H = np.einsum('rij,nj->rni', np.abs(R[:, :3, :3]), h)
    return C - H, C + H


def shared(a, b, R):
    """(depth, point in b's frame, extent) of solid a moved by R against solid b"""
    best, at, ext = 0.0, None, 0.0
    P = ap(R, a.samples(0.02, 500))
    d = b.depth(P)
    if d.max(initial=0) > 1e-4:
        i = int(d.argmax())
        q = P[d > 1e-4]
        best, at, ext = float(d[i]), P[i], float(np.linalg.norm(q.max(0) - q.min(0)))
    Q = b.samples(0.02, 500)
    d = a.depth(ap(np.linalg.inv(R), Q))
    if d.max(initial=0) > 1e-4:
        i = int(d.argmax())
        q = Q[d > 1e-4]
        ext = max(ext, float(np.linalg.norm(q.max(0) - q.min(0))))
        if d[i] > best:
            best, at = float(d[i]), Q[i]
    return best, at, ext


def clips(A, B, run, n, names):
    R0, R = rel(A, B, run, n)
    lo0, hi0 = boxes(A.lo, A.hi, R0[None])
    lo, hi = boxes(A.lo, A.hi, R)
    hit = ((lo[:, :, None] < B.hi[None, None]) & (hi[:, :, None] > B.lo[None, None])).all(3)      # (n, a, b)
    out = []
    ph = np.nonzero(hit.any(0))
    for ia, ib in zip(*ph):
        a, b = A.S[ia], B.S[ib]
        rest = shared(a, b, R0)[0] if ((lo0[0, ia] < B.hi[ib]) & (hi0[0, ia] > B.lo[ib])).all() else 0.0
        idx = np.nonzero(hit[:, ia, ib])[0]
        coarse = idx[::3] if len(idx) > 12 else idx
        row = {int(i): shared(a, b, R[i]) for i in coarse}
        if max(v[0] for v in row.values()) < 0.4 * CLIP:
            continue
        k = max(row, key=lambda i: row[i][0])
        for i in idx:
            if abs(i - k) <= 3 and int(i) not in row:
                row[int(i)] = shared(a, b, R[i])
        k = max(row, key=lambda i: row[i][0])
        dep, at, ext = row[k]
        joint = rest > 0.002
        if (joint and dep - rest < BITE) or (not joint and (dep < 0.004 or (dep < CLIP and ext < EXTENT))):
            continue
        thick = lambda s: float((s.hi - s.lo).min())
        w = ap((B.poses[run][k] if B.poses else B.rest), at[None])[0]
        out.append({'k': 'bite' if joint else 'clip', 'a': A.name, 'b': B.name or 'base', 'depth': dep, 'rest': rest, 'extent': ext, 'run': run, 'at_sample': k,
                    'share': sum(v[0] > 0.004 for v in row.values()) / len(row) * len(idx) / n, 'at': w.tolist(), 'mat_a': names[a.mat], 'mat_b': names[b.mat],
                    'through': dep > 0.4 * min(thick(a), thick(b)), 'soft': bool(SOFT.search(names[a.mat]) or SOFT.search(names[b.mat]))})
    return out


def body_gap(A, others, run, i, limit=0.4):
    """how far mover A is from the nearest other body at sample i (None: at rest)"""
    g, near = np.inf, None
    for B in others:
        if not B.S:
            continue
        R0, R = rel(A, B, run, len(A.poses[run]))
        X = R0 if i is None else R[i]
        lo, hi = boxes(A.lo, A.hi, X[None])
        d = np.linalg.norm(np.maximum(np.maximum(lo[0][:, None] - B.hi[None], B.lo[None] - hi[0][:, None]), 0), axis=2)
        for q in np.argsort(d, axis=None)[:60]:
            ia, ib = np.unravel_index(q, d.shape)
            if d[ia, ib] >= min(g, limit):
                break
            a, b = A.S[ia], B.S[ib]
            P = ap(X, a.samples(0.02, 500))
            v = float(b.dist(P).min())
            if v > 1e-3:
                v = min(v, float(a.dist(ap(np.linalg.inv(X), b.samples(0.02, 500))).min()))
            if v < g:
                g, near = v, B.name or 'base'
            if g <= 1e-3:
                return 0.0, near
    return g, near


def screw(R):
    """(angle, axis, a point on the axis) of a rigid turn"""
    r = R[:3, :3] / np.cbrt(max(1e-12, np.linalg.det(R[:3, :3])))
    c = np.clip((np.trace(r) - 1) / 2, -1, 1)
    an = float(np.arccos(c))
    if an < 1e-4:
        return 0.0, None, None
    if an > np.pi - 1e-3:
        w, v = np.linalg.eigh((r + r.T) / 2)
        ax = v[:, 2]
    else:
        ax = np.array([r[2, 1] - r[1, 2], r[0, 2] - r[2, 0], r[1, 0] - r[0, 1]]) / (2 * np.sin(an))
    ax = ax / np.linalg.norm(ax)
    p = np.linalg.lstsq(np.eye(3) - R[:3, :3], R[:3, 3], rcond=None)[0]
    return an, ax, p


# a drum that rightly turns one way beside a part that rises and falls: a core drill by a gas bell, a wheel that lifts an endless chain
ONE_WAY = {'gills_pipe_corer_gashouse_rig', 'xau_rag_and_chain_pump'}


def motion(A, run, parent=None):
    """what kind of motion: spin (it goes round), swing, slide; its axis in the piece's frame at rest; rate rad/s a sample"""
    P = A.poses[run]
    if parent is not None and parent.poses:
        P = np.linalg.inv(parent.poses[run]) @ P
        P = parent.rest @ P
    X = P @ np.linalg.inv(A.rest)
    ang, axis, pt, best = [], None, None, 0
    for x in X:
        a, u, p = screw(x)
        ang.append((a, u))
        if u is not None and 0.05 < a < np.pi - 0.05 and a > best:
            best, axis, pt = a, u, p
    if axis is None:
        t = np.linalg.norm(X[:, :3, 3] - X[0, :3, 3], axis=1).max()
        return {'kind': 'slide' if t > 1e-4 else 'still', 'dy': X[:, 1, 3], 'travel': float(t)}
    step = [screw(X[i + 1] @ np.linalg.inv(X[i])) for i in range(len(X) - 1)]
    s = np.array([a * np.sign(u @ axis) if u is not None else 0.0 for a, u, _ in step])
    tot = abs(s.sum())
    return {'kind': 'spin' if tot > 5.5 and abs(s).sum() < 1.15 * tot else 'swing', 'axis': axis, 'pt': pt, 'steps': s, 'total': float(tot), 'amp': float(best),
            'steady': all(u is None or abs(u @ axis) > 0.98 for a, u, _ in step if a > 1e-3)}


def own_axis(S):
    """the axis of the biggest round solid (or of the whole body) from its area's spread: (axis, centre, radius) or None"""
    def fit(T):
        c = T.mean(1)
        w = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1)
        if w.sum() < 1e-6:
            return None
        o = (c * w[:, None]).sum(0) / w.sum()
        # second moment of the triangles themselves, not of their middles
        q = (T - o)
        C = (np.einsum('tia,tib,t->ab', q, q, w) + 9 * np.einsum('ta,tb,t->ab', c - o, c - o, w)) / (12 * w.sum())
        l, v = np.linalg.eigh(C)
        l = np.maximum(l, 1e-12)
        r = None
        if l[2] / l[1] < 1.06 and l[1] / l[0] > 1.3:
            r = v[:, 0]
        elif l[1] / l[0] < 1.06 and l[2] / l[1] > 1.3:
            r = v[:, 2]
        if r is None:
            return None
        P = T.reshape(-1, 3) - o
        d = np.linalg.norm(P - (P @ r)[:, None] * r, axis=1)
        return r, o, float(d.max())
    allT = np.concatenate([s.T for s in S])
    f = fit(allT)
    if f:
        return f + ('whole',)
    best = None
    for s in sorted(S, key=lambda s: -s.area)[:12]:
        if len(s.V) < 12:
            continue
        f = fit(s.T)
        if f and f[2] > 0.05 and (best is None or f[2] > best[2] * 1.3):
            best = f + ('part',)
    return best


def audit(sub, bodies, names):
    F = []
    runs = {r['name']: r for r in sub['runs']}
    main_run = 'active' if 'active' in runs else (sub.get('active_clip') or next(iter(runs)))
    if main_run not in runs:
        main_run = next(iter(runs))
    base, movers = bodies[0], bodies[1:]
    by = {b.name: b for b in bodies}
    par = {m['path']: m['parent'] for m in sub['movers']}
    mot = {}
    for A in movers:
        P = by.get(par.get(A.name) or '')
        mot[A.name] = motion(A, main_run, P if P is not None and P.poses else None)
    n = runs[main_run]['n']
    # which runs to sweep: the working one; a clip rig's others as well
    sweep_runs = [main_run] + [r for r in runs if r not in (main_run, 'idle', 'stopped', 'switch')]
    for run in sweep_runs:
        k = runs[run]['n']
        for i, A in enumerate(movers):
            for B in [base] + movers[i + 1:]:
                if B.S and A.S:
                    F += clips(A, B, run, k, names)
    for A in movers:
        others = [B for B in bodies if B is not A]
        g0, near = body_gap(A, others, main_run, None)
        if g0 > 0.02:
            F.append({'k': 'float', 'a': A.name, 'gap': min(g0, 9.0), 'near': near})
        else:
            worst, wi, wr = 0, 0, main_run
            for run in sweep_runs:
                for i in range(0, runs[run]['n'], 4):
                    g, _ = body_gap(A, others, run, i)
                    if g > worst:
                        worst, wi, wr = g, i, run
            if worst > 0.03 and worst - g0 > 0.02:
                F.append({'k': 'detach', 'a': A.name, 'gap': min(worst, 9.0), 'rest': g0, 'run': wr, 'at_sample': wi})
        m = mot[A.name]
        if m['kind'] in ('spin', 'swing') and m['steady']:
            oa = own_axis([s for s in A.S]) if m['kind'] == 'spin' else None
            if oa:
                r, o, rad, how = oa
                r, o = A.rest[:3, :3] @ r, ap(A.rest, o[None])[0]
                ang = float(np.degrees(np.arccos(min(1, abs(r @ m['axis'])))))
                off = o - m['pt']
                off = float(np.linalg.norm(off - (off @ m['axis']) * m['axis']))
                if ang > 12:
                    F.append({'k': 'axis', 'a': A.name, 'angle': ang, 'radius': rad, 'how': how})
                elif off > max(0.02, 0.06 * rad):
                    F.append({'k': 'axis', 'a': A.name, 'offset': off, 'radius': rad, 'how': how})
            # where it is held, against the line it turns about
            P = ap(A.rest, np.concatenate([s.samples(0.02, 400) for s in A.S]))
            con = np.zeros(len(P), bool)
            for B in others:
                Q = ap(np.linalg.inv(B.rest), P)
                for s in B.S:
                    k = s.near(Q, 0.012) & ~con
                    if k.any():
                        con[k] = s.dist(Q[k]) < 0.012
            if con.any():
                q = P[con] - m['pt']
                d = np.linalg.norm(q - (q @ m['axis'])[:, None] * m['axis'], axis=1)
                if d.min() > 0.05:
                    F.append({'k': 'joint', 'a': A.name, 'off': float(d.min()), 'slide': float(2 * d.min() * np.sin(min(m['amp'], np.pi) / 2))})
        lo = min(float(ap(X, np.concatenate([s.V for s in A.S]))[:, 1].min()) for X in A.poses[main_run])
        b0 = float(base.lo[:, 1].min()) if len(base.lo) else 0.0
        if lo < min(0.0, b0) - 0.01 and sub['group'] not in ('boats', 'lifts'):
            F.append({'k': 'ground', 'a': A.name, 'below': -lo})
        # loops
        for rn, r in runs.items():
            if r['loop']:
                P0, P1 = A.poses[rn][0], A.poses[rn][-1]
                p = A.pts(700)
                from scipy.spatial import cKDTree
                jump = float(np.percentile(cKDTree(ap(P0, p)).query(ap(P1, p))[0], 98))
                st = max(float(np.linalg.norm(ap(A.poses[rn][i], p) - ap(A.poses[rn][i + 1], p), axis=1).max()) for i in range(r['n'] - 1))
                direct = float(np.linalg.norm(ap(P0, p) - ap(P1, p), axis=1).max())
                if direct > 0.01 and jump > 0.03:
                    F.append({'k': 'loop', 'a': A.name, 'jump': direct, 'step': st, 'run': rn})
        if 'active' in runs and 'idle' in runs or 'moving' in runs:
            a, b = ('active', 'idle') if 'active' in runs else ('moving', 'stopped')
            a = 'switch' if 'switch' in runs else a      # one frame of the switch; the two settled poses where a sweep has no such run
            if m['kind'] != 'spin':
                p = A.pts(300)
                d = [float(np.linalg.norm(ap(x, p) - ap(y, p), axis=1).max()) for x, y in zip(A.poses[a], A.poses[b])]
                if max(d) > 0.03 and not (sub.get('id') == 'xau_rag_and_chain_pump' and A.name.endswith('Pivot_Chain')):   # its chain steps back a pitch, ball for ball
                    F.append({'k': 'snap', 'a': A.name, 'jump': max(d), 'mean': float(np.mean(d))})
    # parts in contact that should run together
    dt = runs[main_run]['dt'] or 1
    for i, A in enumerate(movers):
        for B in movers[i + 1:]:
            if par.get(A.name) == B.name or par.get(B.name) == A.name:
                continue
            ka, kb = mot[A.name], mot[B.name]
            if 'spin' not in (ka['kind'], kb['kind']):
                continue
            R0, _ = rel(A, B, main_run, n)
            lo, hi = boxes(A.lo, A.hi, R0[None])
            if ((lo[0].min(0) - 0.05 > B.hi.max(0)) | (hi[0].max(0) + 0.05 < B.lo.min(0))).any():
                continue
            best = None
            for j in range(0, n - 1, 7):
                Xa, Xb = A.poses[main_run], B.poses[main_run]
                P = ap(Xa[j], np.concatenate([s.samples(0.03, 150) for s in A.S]))
                Q = ap(np.linalg.inv(Xb[j]), P)
                d = np.full(len(P), 9.0)
                for s in B.S:
                    k = s.near(Q, 0.03)
                    if k.any():
                        d[k] = np.minimum(d[k], s.dist(Q[k]))
                k = d < 0.025
                if not k.any():
                    continue
                va = (ap(Xa[j + 1] @ np.linalg.inv(Xa[j]), P[k]) - P[k]) / dt
                vb = (ap(Xb[j + 1] @ np.linalg.inv(Xb[j]), P[k]) - P[k]) / dt
                sp = np.maximum(np.linalg.norm(va, axis=1), np.linalg.norm(vb, axis=1))
                df = np.linalg.norm(va - vb, axis=1)
                q = int(np.argmin(np.where(sp > 0.04, df / np.maximum(sp, 1e-6), 9)))
                if sp[q] > 0.04:
                    c = (float(df[q] / sp[q]), float(np.linalg.norm(va[q])), float(np.linalg.norm(vb[q])), P[k][q].tolist())
                    best = c if best is None or c[0] < best[0] else best
            if best and best[0] > 0.35:
                F.append({'k': 'slip', 'a': A.name, 'b': B.name, 'slip': best[0], 'va': best[1], 'vb': best[2], 'at': best[3]})
    leaf = lambda b: b.name.split('/')[-1]      # the rig's own name may say 'hoist' or 'counterweight'
    drum = [A for A in movers if mot[A.name]['kind'] == 'spin' and re.search(r'drum|windlass|winch|capstan|whim|sheave|pulley|crank', leaf(A), re.I)]
    load_ = [A for A in movers if mot[A.name]['kind'] == 'slide' and re.search(r'cage|kibble|bucket|rope|hoist|chain|load|basket|chair|slab|bell|block|weight|gate|hook|counter', leaf(A), re.I)
             and np.ptp(mot[A.name]['dy']) > 0.02]
    if drum and load_ and sub.get('id') not in ONE_WAY:
        F.append({'k': 'link', 'what': 'one-way drum', 'a': drum[0].name, 'b': load_[0].name, 'travel': float(np.ptp(mot[load_[0].name]['dy'])), 'turns': mot[drum[0].name]['total'] / 2 / np.pi})
    cw = [A for A in movers if re.search(r'counterweight', leaf(A), re.I) and mot[A.name]['kind'] == 'slide']
    for c in cw:
        for o in load_:
            if o is not c and not re.search('counterweight', leaf(o), re.I):
                x, y = mot[c.name]['dy'], mot[o.name]['dy']
                if x.std() > 1e-4 and y.std() > 1e-4:
                    r = float(np.corrcoef(x, y)[0, 1])
                    if r > -0.5:
                        F.append({'k': 'link', 'what': 'counterweight with its load', 'a': c.name, 'b': o.name, 'corr': r})
    # the worker's place: a body 0.36 m wide from knee to crown
    if 'op' in sub and base.S:
        o = np.array(sub['op'])
        th = np.linspace(0, 2 * np.pi, 8, endpoint=False)
        C = np.array([[o[0] + r * np.cos(t), y, o[2] + r * np.sin(t)] for y in np.arange(0.45, 1.75, 0.1) for r in (0, .18) for t in th])
        d = max(((float(s.depth(C).max()), s) for s in base.S), key=lambda x: x[0])
        inside = np.zeros(len(C), bool)
        for s in base.S:
            inside |= s.depth(C) > 0
        # thin things pass between the test points: the base's own points in the body's column
        V = np.concatenate([s.samples(0.04, 200) for s in base.S])
        col = (np.hypot(V[:, 0] - o[0], V[:, 2] - o[2]) < 0.18) & (V[:, 1] > 0.45) & (V[:, 1] < 1.75)
        if inside.mean() > 0.04 or col.sum() > 12:
            F.append({'k': 'operator', 'what': 'inside the machine', 'share': float(inside.mean()), 'pts': int(col.sum())})
        for A in movers:
            p = A.pts(1200)
            c = 0
            for X in A.poses[main_run]:
                q = ap(X, p)
                c = max(c, int(((np.hypot(q[:, 0] - o[0], q[:, 2] - o[2]) < 0.18) & (q[:, 1] > 0.45) & (q[:, 1] < 1.75)).sum()))
            if c > 6:
                F.append({'k': 'operator', 'what': 'hit by a moving part', 'a': A.name, 'pts': c})
        dist = min(float(np.hypot(*(ap(A.rest, A.pts(600))[:, [0, 2]] - o[[0, 2]]).T).min()) for A in movers) if movers else 0
        if dist > 1.6:
            F.append({'k': 'operator', 'what': 'out of reach', 'dist': dist})
    return F, {k: {'kind': v['kind'], 'amp': v.get('amp', v.get('travel', 0)), 'turns': v.get('total', 0) / 2 / np.pi, 'mode': by[k].mode,
                   'axis': [round(float(x), 2) for x in v['axis']] if 'axis' in v else None} for k, v in mot.items()}


def merge(F):
    """one row a pair of parts: the deepest place, how many places"""
    out, seen = [], {}
    for f in F:
        if f['k'] in ('clip', 'bite'):
            k = (f['k'], f['a'], f['b'])
            if k in seen:
                s = seen[k]
                s['places'] += 1
                if (f['through'], not f['soft'], f['depth']) > (s['through'], not s['soft'], s['depth']):
                    p = s['places']
                    s.update(f)
                    s['places'] = p
                continue
            f['places'] = 1
            seen[k] = f
        out.append(f)
    return out


def one(sub):
    t0 = time.time()
    r = {k: sub.get(k) for k in ('id', 'group', 'src', 'node', 'culture', 'title', 'family', 'idle_clip', 'active_clip')}
    try:
        bodies, names = load(sub, _B[0], _B[1])
        if len(bodies) < 2:
            r['f'] = []
            r['motion'] = {}
            r['note'] = 'nothing moves' if not sub['movers'] else 'only effects or skinned meshes move'
        else:
            F, r['motion'] = audit(sub, bodies, names)
            r['f'] = merge(F)
    except Exception as e:  # noqa: BLE001
        import traceback
        r['f'], r['error'] = [], traceback.format_exc()[-600:]
    r['sec'] = round(time.time() - t0, 1)
    return r


def init(d):
    global _B
    j = json.load(open(os.path.join(d, 'sweep.json'), encoding='utf-8'))
    _B = (j['meshes'], np.memmap(os.path.join(d, 'sweep.bin'), np.uint8, 'r'))
    return j


# ---- faults put into real rigs ----

def turn(ax, a):
    ax = np.array(ax, float) / np.linalg.norm(ax)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    X = np.eye(4)
    X[:3, :3] = np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
    return X


def shift(v):
    X = np.eye(4)
    X[:3, 3] = v
    return X


def faults(sub, bodies, names):
    """[(what, check expected, bodies)]: one fault each, on copies of the poses"""
    import copy
    base, mv = bodies[0], bodies[1:]
    run = 'active' if 'active' in mv[0].poses else next(iter(mv[0].poses))
    mot = {b.name: motion(b, run) for b in mv}
    out = []

    def edit(b, fn):
        c = copy.copy(b)
        c.poses = {k: np.array([fn(i, X) for i, X in enumerate(P)]) for k, P in b.poses.items()}
        return [c if x is b else x for x in bodies]
    m0 = mv[0]
    n = len(m0.poses[run])
    touch = [b for b in mv if body_gap(b, [x for x in bodies if x is not b], run, None)[0] <= 0.02]      # one that floats already cannot come away
    # straight through the middle of the base's biggest solid
    big = max(base.S, key=lambda s: s.area)
    p0 = ap(m0.rest, m0.pts(300)).mean(0)
    d = 1.3 * ((big.lo + big.hi) / 2 - p0)
    out.append(('slid into the housing', 'clip', edit(m0, lambda i, X: shift(d * (i / n)) @ X)))
    if touch:
        out.append(('lifted off 0.5 m', 'detach', edit(touch[0], lambda i, X: shift([0, 0.5 * i / n + (0 if i == 0 else 5), 0]) @ X)))
    out.append(('dropped through the floor', 'ground', edit(m0, lambda i, X: shift([0, -4.0 * i / n, 0]) @ X)))
    for b in mv:
        if mot[b.name]['kind'] == 'spin' and own_axis(b.S):
            ax = mot[b.name]['axis']
            o = np.cross(ax, [0.3, 0.5, 0.8])
            p = b.rest[:3, 3]
            out.append(('turned about the wrong axis', 'axis', edit(b, lambda i, X: shift(p) @ turn(o, 0.3 * i) @ shift(-p) @ b.rest)))
            off = 0.3 * o / np.linalg.norm(o)
            out.append(('pivot 0.3 m off', 'axis', edit(b, lambda i, X: shift(p + off) @ turn(ax, 0.3 * i) @ shift(-p - off) @ b.rest)))
            break
    return out


def selftest():
    """a small machine with nothing wrong (a wheel on an axle between posts, a roller it drives, a load and its counterweight, a lever), then
    one fault at a time: each check must catch its own, and the good machine must be clean"""
    import trimesh
    n, dt = 64, 12.0 / 64
    t = dt * np.arange(n)
    bx = lambda s, c: (trimesh.creation.box(s).triangles + np.array(c), 0)
    cy = lambda r, h, c: (trimesh.creation.cylinder(r, h, sections=32).triangles + np.array(c), 0)
    hub, rol = np.array([0, 1.0, 0]), np.array([0, 1.75, 0])
    frame = [bx([.1, 2.4, .1], [0, 1.2, .3]), bx([.1, 2.4, .1], [0, 1.2, -.3]), bx([.7, .1, .7], [0, .05, 0]), bx([1.7, .1, .1], [.75, 2.35, .3]),
             bx([.1, 2.3, .1], [1.55, 1.2, .3]), bx([.06, 2.3, .06], [1.0, 1.25, .2]), bx([.06, 2.3, .06], [1.35, 1.25, .2]), bx([1.7, .1, .5], [.75, .05, .3])]

    def build(**f):
        def body(name, parts, rest, pose, idle=None):
            S, _ = solids(np.concatenate([p[0] for p in parts]), np.zeros(sum(len(p[0]) for p in parts), int))
            return Body(name, S, {'active': np.array([pose(i) for i in range(n)]), 'idle': np.array([(idle or pose)(i) for i in range(n)])}, rest, '')
        w = 1.0
        spin = lambda o, ax, s, off=(0, 0, 0): lambda i: shift(o + np.array(off)) @ turn(ax, s * t[i]) @ shift(-np.array(off))
        up = 0.25 * np.sin(1.0 * t)
        hop = f.get('hop', 0.0)
        return [Body('', solids(np.concatenate([p[0] for p in frame]), np.zeros(sum(len(p[0]) for p in frame), int))[0], None, np.eye(4), ''),
                body('Pivot_Wheel', [cy(.5, .1, [0, 0, 0]), cy(.04, .6, [0, 0, 0])], shift(hub), f.get('wheel') or spin(hub, f.get('axis', [0, 0, 1]), w, f.get('off', (0, 0, 0)))),
                body('Pivot_Roller', [cy(.25, .1, [0, 0, 0]), cy(.03, .6, [0, 0, 0])], shift(rol), spin(rol, [0, 0, 1], f.get('roll', -2.0))),
                body('Pivot_Load', [bx([.2, .2, .2], [0, 0, 0])], shift([1.0, 1.2, .3]), lambda i: shift([1.0 + f.get('drift', 0) * i / n, 1.2 + up[i] - f.get('sink', 0) * i / n, .3]),
                     lambda i: shift([1.0, 1.2 + (1 - hop) * up[i], .3])),
                body('Pivot_Counterweight', [bx([.1, .2, .2], [0, 0, 0])], shift([1.35, 1.2, .3 + f.get('away', 0)]), lambda i: shift([1.35, 1.2 + f.get('cw', -1) * up[i], .3 + f.get('away', 0)]))]
    sub = {'group': 'stations', 'runs': [{'name': 'active', 'n': n, 'loop': False, 'dt': dt}, {'name': 'idle', 'n': n, 'loop': False, 'dt': dt}],
           'movers': [{'path': 'Pivot_' + k, 'parent': ''} for k in ('Wheel', 'Roller', 'Load', 'Counterweight')], 'op': [-1.0, 0, 0]}
    ok = bad = 0
    for what, want, f, so in [('nothing wrong', None, {}, {}), ('wheel about x', 'axis', {'axis': [1, 0, 0]}, {}), ('wheel pivot 10 cm off', 'axis', {'off': (.1, 0, 0)}, {}),
                              ('wheel hinged 0.4 m off its axle', 'joint', {'off': (.4, 0, 0)}, {}), ('roller turning the wrong way', 'slip', {'roll': 2.0}, {}),
                              ('load drifting into the post', 'clip', {'drift': .35}, {}), ('load carried away', 'detach', {'drift': -.6}, {}), ('load through the floor', 'ground', {'sink': 2.0}, {}),
                              ('counterweight going with the load', 'link', {'cw': 1}, {}), ('counterweight held by nothing', 'float', {'away': .8}, {}),
                              ('idle amplitude a tenth', 'snap', {'hop': .9}, {}), ('a loop that does not close', 'loop', {'sink': .3}, {'loop': True}), ('worker in the frame', 'operator', {}, {'op': [0, 0, .3]})]:
        s = dict(sub, **{k: v for k, v in so.items() if k == 'op'})
        s['runs'] = [dict(r, loop=so.get('loop', False)) for r in sub['runs']]
        got_all = audit(s, build(**f), ['wood'])[0]
        got = {x['k'] for x in got_all}
        good = not got if want is None else want in got
        ok += good
        bad += not good
        print('%-36s %-9s %s  %s' % (what, want or 'clean', 'ok' if good else 'FAIL', sorted(got) if good else got_all[:4]))
    # a unit cube stretched to a 1 x 2 x 0.07 m leaf by its node, 0.03 m into a jamb: the depth must come out in metres
    cube = trimesh.creation.box([1, 1, 1]).triangles.astype('<f4')
    raw = cube.tobytes() + np.arange(36, dtype='<i4').tobytes()
    xf = lambda s, o: [s[0], 0, 0, o[0], 0, s[1], 0, o[1], 0, 0, s[2], o[2]]
    leaf = lambda dx: xf([1, 2, .07], [dx, 1, 0])
    s = {'id': 'x', 'runs': [{'name': 'active'}], 'movers': [{'path': 'leaf', 'rest': leaf(0), 'poses': {'active': [leaf(0), leaf(.03)]}}],
         'mis': [{'path': 'jamb', 'mover': '', 'xf': xf([.2, 2, .2], [.6, 1, 0]), 'mesh': 0, 'skin': False}, {'path': 'leaf', 'mover': 'leaf', 'xf': leaf(0), 'mesh': 0, 'skin': False}]}
    B, _ = load(s, [[{'mat': 'wood', 'alpha': False, 'nv': 36, 'v': 0, 'ni': 36, 'i': len(raw) - 144}]], raw)
    d = shared(B[1].S[0], B[0].S[0], rel(B[1], B[0], 'active', 2)[1][1])[0]
    good = abs(d - .03) < .002
    ok += good
    bad += not good
    print('%-36s %-9s %s  %.3f m' % ('a leaf stretched by its node', 'clip', 'ok' if good else 'FAIL', d))
    print('%d passed, %d failed' % (ok, bad))
    return 1 if bad else 0


def main():
    a = dict(x[2:].split('=', 1) if '=' in x else (x[2:], '1') for x in sys.argv[1:])
    if 'selftest' in a:
        return selftest()
    j = init(a['in'])
    subs = j['subjects']
    if 'faults' in a:
        ok = bad = 0
        for s in subs:
            if s['id'] not in a['faults'].split(','):
                continue
            B, names = load(s, _B[0], _B[1])
            was = {f['k'] for f in audit(s, B, names)[0]}
            for what, want, FB in faults(s, B, names):
                got = audit(s, FB, names)[0]
                hit = [f for f in got if f['k'] == want and (want != 'clip' or f['depth'] > 0.01)]
                print('%-42s %-30s %-7s %s%s' % (s['id'], what, want, 'caught' if hit else 'MISSED', ' (also there before)' if want in was else ''))
                ok += bool(hit)
                bad += not hit
        print('%d passed, %d failed' % (ok, bad))
        return 1 if bad else 0
    if 'only' in a:
        subs = [s for s in subs if s['id'] in a['only'].split(',')]
    subs.sort(key=lambda s: -len(s['movers']) * len(s['mis']))
    t0 = time.time()
    with mp.Pool(int(a.get('jobs', 6)), init, (a['in'],)) as pool:
        res = pool.map(one, subs, chunksize=1)
    json.dump(res, open(a['out'], 'w', encoding='utf-8', newline='\n'))
    import collections
    c = collections.Counter((r['group'], k) for r in res for k in {f['k'] for f in r['f']})
    print('%d rigs in %.0f s; slowest %s' % (len(res), time.time() - t0, sorted([(r['sec'], r['id']) for r in res])[-3:]))
    for r in res:
        if 'error' in r:
            print('ERR', r['id'], r['error'])
    for k, v in sorted(c.items()):
        print('  %-10s %-9s %d' % (k + (v,)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
