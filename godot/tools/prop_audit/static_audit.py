#!/usr/bin/env python3
"""The prop audit's checks on a piece standing still (2026-12-22). Reads the GLBs the game loads; needs no Godot and no lane.

  python godot/tools/prop_audit/static_audit.py --out=<file.json> [--groups=a,b] [--only=<id,id>] [--jobs=6]
  python godot/tools/prop_audit/static_audit.py --selftest          each check on a good piece and on the same piece with a fault

Per piece (metres, m2):
  float     a part (a group of touching solids) that touches neither the ground (or its wall, or its ceiling) nor anything that does: gap, size
  base      a floor piece whose lowest point is off y = 0; a wall piece's back off its wall, a ceiling piece's top off its ceiling
  inside    closed solids wound inside out, and faces whose normals point against their winding (lit from the wrong side)
  zfight    two materials in one plane, facing the same way, overlapping (tools/check_coplanar.py's test, 2 mm)
  uv        textured faces whose map is stretched more than 5 to 1, or has no size at all
  mat       no material; or no colour map where the pack should give one
  scale     seat, table, counter and bed heights and door openings against a 1.75 m person
"""
import json
import multiprocessing as mp
import os
import re
import sys
import time

import numpy as np

import geom
from geom import Glb, gap, solids

DATA = os.path.join(geom.ROOT, 'godot', 'data')
TOUCH = 0.008
FX = re.compile(r'flame|fire(?!clay|brick|wood|_?box|_?pot)|glow|steam|smoke|spark|beam_?light|water|foam|splash|halo|ember|plume|mist|jet\b', re.I)


def catalogue_pieces():
    s = json.load(open(os.path.join(DATA, 'vehicles', 'catalog-props.glb.json'), encoding='utf-8'))
    for k, p in s['prototypes'].items():
        yield {'id': p['key'], 'group': 'catalogue', 'glb': 'vehicles/' + p['glb'], 'node': p['node'], 'anchor': p['anchor'],
               'dim': [p['w'], p['h'], p['d']], 'mountY': p.get('mountY', 0)}


def tops(group, rel, anchor='floor', skip=None):
    g = Glb(os.path.join(DATA, rel))
    for i in g.tops():
        nm = g.nodes[i].get('name', '')
        if skip and re.search(skip, nm):
            continue
        yield {'id': nm, 'group': group, 'glb': rel, 'node': nm, 'anchor': anchor}


def whole(group, rel, anchor='floor'):
    return {'id': os.path.basename(rel)[:-4], 'group': group, 'glb': rel, 'node': None, 'anchor': anchor}


def listing(groups=None):
    out = []
    want = lambda g: not groups or g in groups
    ls = lambda d: sorted(f for f in os.listdir(os.path.join(DATA, d)) if f.endswith('.glb'))
    if want('stations'):
        t = open(os.path.join(geom.ROOT, 'godot/krator/hero_station_rig.gd'), encoding='utf-8').read()
        for sid, p, cul in re.findall(r'\n\t"([^"]+)": \{\n\t\t"glb_path": "res://data/([^"]+)",\s*"culture": "([^"]+)"', t):
            out.append(dict(whole('stations', p), id=sid, culture=cul))
    if want('furniture'):
        out += [whole('furniture', 'furniture/' + f) for f in ls('furniture')]
    if want('trade'):
        out += [whole('trade', 'props/trade/' + f) for f in ls('props/trade') if '__' not in f and 'packaging_kit' not in f]
    if want('setpieces'):
        t = open(os.path.join(geom.ROOT, 'godot/krator/trailside_setpieces.gd'), encoding='utf-8').read()
        kits = re.findall(r'"res://data/([^"]+\.glb)"', t[:t.index('SETPIECE_SPECS')])
        for k in kits + ['props/world/xanadu_frontier_props_kit.glb']:
            out += list(tops('setpieces', k))
    if want('ruins'):
        for f in ls('props/ruins'):
            out += list(tops('ruins', 'props/ruins/' + f))
    if want('vehicles'):
        for f in ('motor-vehicles', 'mechs', 'carts-sleds'):
            out += list(tops('vehicles', 'vehicles/%s.glb' % f))
        for f in ('cluster1_wagons', 'fellgang_sledges_and_vardos', 'frontier_barges_wagons_artillery', 'eternia_valley_fleet', 'kulanewa_watercraft',
                  'rift_and_labyrinth_watercraft', 'rift_war_carts', 'ringsea_corsair_and_shoal_vessels', 'voth_fleet_and_barges',
                  'fleetborn_deep_ward_vessels', 'xanadu_palanquin'):
            ps = list(tops('vehicles', 'vehicles/%s.glb' % f, skip='__v0$'))
            if f in ('cluster1_wagons', 'xanadu_palanquin'):
                ps = [whole('vehicles', 'vehicles/%s.glb' % f)]
            boat = re.compile('barge|skiff|trader|lugger|punt|raft|cog|boat|xebec|dugout|flagship|bireme|dhow|ferry|gondola|ark|Proa|proa|fleet')
            for p in ps:
                if boat.search(p['id']):
                    p['anchor'] = 'water'
            out += ps
        for f in ('ringsea', 'port-ships'):
            out += list(tops('vehicles', 'vehicles/%s.glb' % f, anchor='water'))
    if want('catalogue'):
        out += list(catalogue_pieces())
    for p in out:
        p['id'] = re.sub(r'__v0$', '', p['id'])
    return out


# ---- the checks ----

def floats(S, anchor, d_back, top):
    """groups of touching solids that hang on nothing"""
    n = len(S)
    par = list(range(n))

    def find(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    lo = np.array([s.lo for s in S])
    hi = np.array([s.hi for s in S])
    held = np.zeros(n, bool)
    if anchor in ('floor', 'surface', 'water'):
        held |= lo[:, 1] < (0.02 if anchor != 'water' else 0.02)
    if anchor == 'wall':
        held |= lo[:, 2] < d_back + 0.02
    if anchor == 'ceiling':
        held |= hi[:, 1] > top - 0.02
    if anchor == 'water':   # a hull is what carries it: its biggest solid
        held[int(np.argmax((hi - lo).prod(1)))] = True
    order = np.argsort(lo[:, 0])
    pairs = []
    for ai, a in enumerate(order):
        b = order[ai + 1:]
        b = b[lo[b, 0] <= hi[a, 0] + TOUCH]
        k = ((lo[b] <= hi[a] + TOUCH) & (lo[a] <= hi[b] + TOUCH)).all(1)
        pairs += [(a, x) for x in b[k]]
    # the small box overlaps first: likeliest to touch, and a joined pair is not tested again
    pairs.sort(key=lambda p: S[p[0]].size + S[p[1]].size)
    left = []
    for sp in (0.03, 0.006):
        todo = pairs if sp == 0.03 else left
        left = []
        for a, b in todo:
            ra, rb = find(a), find(b)
            if ra == rb:
                continue
            if sp == 0.006 and held_root(held, par, find, ra) and held_root(held, par, find, rb):
                continue
            if gap(S[a], S[b], sp, TOUCH) <= TOUCH:
                par[ra] = rb
                held[rb] |= held[ra]
            else:
                left.append((a, b))
    groups = {}
    for i in range(n):
        groups.setdefault(find(i), []).append(i)
    if not any(held[r] for r in groups):
        r = max(groups, key=lambda r: sum(S[i].area for i in groups[r]))
        held[r] = True
    out = []
    loose = sorted((r for r in groups if not held[r]), key=lambda r: -sum(S[i].area for i in groups[r]))
    for r in loose[:40]:          # the biggest forty: a ship has hundreds of small ones
        g = groups[r]
        glo, ghi = lo[g].min(0), hi[g].max(0)
        size = float(np.linalg.norm(ghi - glo))
        if size < 0.03:
            continue
        # the gap to the nearest solid that is not its own: the closest pairs by their boxes, then exactly
        rest = np.setdiff1d(np.arange(n), g)
        if not len(rest):
            continue
        bx = np.linalg.norm(np.maximum(np.maximum(lo[rest][:, None] - hi[g][None], lo[g][None] - hi[rest][:, None]), 0), axis=2)
        gm = 9.9
        for q in np.argsort(bx, axis=None)[:40]:
            i, j = np.unravel_index(q, bx.shape)
            if bx[i, j] >= gm:
                break
            gm = min(gm, gap(S[rest[i]], S[g[j]], 0.015))
        out.append({'gap': gm, 'size': size, 'at': ((glo + ghi) / 2).tolist(), 'dim': (ghi - glo).tolist(), 'solids': len(g), 'mats': sorted({S[i].mat for i in g})})
    return out


def held_root(held, par, find, r):
    return held[r]


def uv_check(P, textured, scale):
    T, UV = P['T'], P['UV']
    e1, e2 = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
    ar = 0.5 * np.linalg.norm(np.cross(e1, e2), axis=1)
    ok = textured[P['mat']] & (ar > 2e-5) & np.isfinite(UV).all((1, 2))
    if not ok.any():
        return None
    e1, e2, ar2 = e1[ok], e2[ok], ar[ok]
    x = np.linalg.norm(e1, axis=1)
    ux = e1 / x[:, None]
    y0 = (e2 * ux).sum(1)
    y1 = np.sqrt(np.maximum((e2 * e2).sum(1) - y0 ** 2, 1e-18))
    s = scale[P['mat'][ok]]
    du1, du2 = (UV[ok][:, 1] - UV[ok][:, 0]) * s, (UV[ok][:, 2] - UV[ok][:, 0]) * s
    J1 = du1 / x[:, None]
    J2 = (du2 - J1 * y0[:, None]) / y1[:, None]
    a, b, c = (J1 * J1).sum(1), (J1 * J2).sum(1), (J2 * J2).sum(1)
    tr, det = a + c, np.sqrt(np.maximum((a - c) ** 2 / 4 + b * b, 0))
    s1, s2 = np.sqrt(np.maximum(tr / 2 + det, 0)), np.sqrt(np.maximum(tr / 2 - det, 0))
    flat = s1 < 0.02                       # a map 50 m to the tile: one texel over the face
    st = (s1 > 5 * np.maximum(s2, 1e-9)) & ~flat
    tot = float(ar.sum())
    mk = P['mat'][ok]
    per = {int(m): float(ar2[(st | flat) & (mk == m)].sum()) for m in np.unique(mk[st | flat])} if (st | flat).any() else {}
    return {'stretched': float(ar2[st].sum()), 'flat': float(ar2[flat].sum()), 'area': tot, 'worst': float(np.median((s1 / np.maximum(s2, 1e-6))[st])) if st.any() else 0.0,
            'mats': sorted(per, key=lambda m: -per[m])[:3], 'density': float(np.average(np.sqrt(s1 * s2), weights=ar2))}


SEAT = re.compile(r'(^|_)(stool|chair|armchair|bench|settle|divan|couch|throne|seat|sofa|pew)($|_)')
NOT_SEAT = re.compile(r'work_?bench|works|loom|anvil|lathe|press|tool|joiner|assay|vice|glaz|forge|altar|carv|bench_(saw|grind)|weav|cobbl|repair|craft|optic|lens|cutting|jewel|butcher|low|floor|cushion|potter|tack|bath|training|weapon|armou?r')
TABLE = re.compile(r'(^|_)(table|desk|dining|trestle)($|_)')
COUNTER = re.compile(r'(^|_)(counter|workbench|work_bench|bar)($|_)')
NOT_TABLE = re.compile(r'low|tea|floor|coffee|sand|map|model|orrery|chart|relief|gimbal|sacred|altar|lamp|book|rack|screen|scroll|side|kneel|lectern|billiard|game')
BED = re.compile(r'(^|_)(bed|bunk|cot|berth|sickbed)($|_)')
NOT_BED = re.compile(r'plant|garden|seed|flower|herb|oyster|hot_bed|mat|river|test|rack|warmer|curtain|screen')


def flat_top(T, lo, hi):
    """heights of the piece's up-facing flats, [(height, m2)], biggest first; 2 cm bins"""
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    ln = np.linalg.norm(n, axis=1)
    up = (np.abs(n[:, 1]) > 0.94 * ln) & (ln > 1e-7)
    h = T[up][:, :, 1].mean(1)
    a = ln[up] * 0.5
    k = (h > lo) & (h < hi)
    if not k.any():
        return []
    b = np.round(h[k] / 0.02).astype(int)
    s = np.bincount(b, a[k])
    s = s + np.r_[s[1:], 0]
    o = np.argsort(-s)[:4]
    return [(float(i * 0.02), float(s[i])) for i in o if s[i] > 0]


def scale_check(pid, P, dim):
    T = P['T']
    out = []
    foot = max(1e-6, dim[0] * dim[2])
    if BED.search(pid) and not NOT_BED.search(pid):
        ln = max(dim[0], dim[2])
        if ln < 1.70 or ln > 2.9:
            out.append(('bed length', ln, '1.8-2.4'))
        return out
    if SEAT.search(pid) and not NOT_SEAT.search(pid):
        f = [x for x in flat_top(T, 0.12, 1.3) if x[1] > 0.05]
        if f:
            h = f[0][0]
            if h < 0.33 or h > 0.62:
                out.append(('seat height', h, '0.38-0.55'))
        return out
    for rx, name, a, b, lab in ((COUNTER, 'counter height', 0.72, 1.22, '0.8-1.1'), (TABLE, 'table height', 0.60, 1.05, '0.68-0.80')):
        if rx.search(pid) and not NOT_TABLE.search(pid):
            f = [x for x in flat_top(T, 0.2, 1.6) if x[1] > 0.12 * foot]
            if f:
                h = max(x[0] for x in f if x[1] > 0.5 * f[0][1])
                if h < a or h > b:
                    out.append((name, h, lab))
            return out
    return out


ONLY = os.environ.get('PROP_AUDIT_ONLY', '')       # 'zfight' skips the slow float search


def audit(P, mats, anchor, pid, dim=None):
    """P as Glb.piece gives it; mats: [{'name', 'two', 'tex', 'fx', 'scale', 'blend'}] by material index, one more for 'none' at the end"""
    T = P['T']
    n_m = len(mats)
    mk = np.where(P['mat'] < 0, n_m - 1, P['mat'])
    P = dict(P, mat=mk)
    fx = np.array([m['fx'] for m in mats])
    two = np.array([m['two'] for m in mats])
    textured = np.array([m['tex'] for m in mats])
    scale = np.array([m['scale'] for m in mats], float)
    lo, hi = T.reshape(-1, 3).min(0), T.reshape(-1, 3).max(0)
    dim = dim or (hi - lo).tolist()
    r = {'dim': [round(x, 3) for x in (hi - lo).tolist()], 'tris': len(T), 'f': []}
    add = lambda k, **kw: r['f'].append(dict(kw, k=k))

    solid = ~fx[mk]
    S, of = solids(T[solid], mk[solid]) if solid.any() else ([], None)
    r['solids'] = len(S)
    r['closed'] = round(sum(s.area for s in S if s.closed) / max(1e-9, sum(s.area for s in S)), 3)

    # base
    if anchor in ('floor', 'surface') and S:
        y = min(s.lo[1] for s in S)
        if abs(y) > 0.01:
            add('base', off=float(y), what='hovers' if y > 0 else 'sunk')
    if anchor == 'wall':
        z = float(lo[2]) + dim[2] / 2
        if z > 0.015 or z < -0.03:
            add('base', off=z, what='stands off its wall' if z > 0 else 'goes into its wall')
    # float
    if ONLY != 'zfight' and S and len(S) < 4000:
        for g in floats(S, anchor, -dim[2] / 2, float(hi[1])):
            if g['gap'] > TOUCH:
                add('float', gap=g['gap'], size=g['size'], at=g['at'], dim=g['dim'], solids=g['solids'], mats=[mats[m]['name'] for m in g['mats']][:4])
    elif len(S) >= 4000:
        r['skipped'] = 'float: %d solids' % len(S)
    # inside out
    bad = [s for s in S if s.closed and s.vol < -1e-7 and s.area > 1e-3]
    if bad:
        a1 = sum(s.area for s in bad if not two[s.mat])
        a2 = sum(s.area for s in bad if two[s.mat])
        b = max(bad, key=lambda s: s.area)
        add('inside', area=a1, area_two=a2, n=len(bad), at=((b.lo + b.hi) / 2).tolist(), mats=sorted({mats[s.mat]['name'] for s in bad})[:4])
    if np.isfinite(P['N']).all():
        fn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        a = np.linalg.norm(fn, axis=1)
        nm = P['N'].mean(1)
        nm /= np.maximum(np.linalg.norm(nm, axis=1), 1e-9)[:, None]
        dot = (fn * nm).sum(1) / np.maximum(a, 1e-12)
        w = (dot < -0.3) & solid & (a > 1e-7)
        ar = float(a[w].sum() * 0.5)
        if ar > 0.01 and ar > 0.01 * float(a.sum() * 0.5):
            add('normals', area=ar, share=ar / float(a.sum() * 0.5), mats=[mats[m]['name'] for m in np.unique(mk[w])][:4])
    # z-fighting
    blend = np.array([m['blend'] or m['fx'] for m in mats])
    geom.cop.PLANE_TOL = 0.0003        # 0.3 mm: at 2 mm (the kits' lint) nothing showed in the close-ups; the depth buffer parts them
    ny = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    ny = ny / np.maximum(np.linalg.norm(ny, axis=1), 1e-12)[:, None]
    seen = ny[:, 1] > -0.9                                     # undersides are not looked at
    if anchor == 'wall':
        seen &= ny[:, 2] > -0.9                                # nor a wall piece's back
    pr, _ = geom.cop.audit(T[seen], mk[seen], blend)
    pr = {k: v for k, v in pr.items() if not (fx[k[0]] or fx[k[1]])}
    if sum(pr.values()) > 0.0025:
        add('zfight', area=float(sum(pr.values())), pairs=[[mats[a]['name'], mats[b]['name'], round(v, 4)] for (a, b), v in sorted(pr.items(), key=lambda x: -x[1])[:3]])
    # texture
    u = uv_check(P, textured, scale)
    if u:
        r['density'] = u['density']
        if u['stretched'] + u['flat'] > max(0.01, 0.04 * u['area']):
            add('uv', stretched=u['stretched'], flat=u['flat'], share=(u['stretched'] + u['flat']) / u['area'], worst=u['worst'], mats=[mats[m]['name'] for m in u['mats']])
    # materials
    A = 0.5 * np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1)
    for m in np.unique(mk):
        if m == n_m - 1:
            add('mat', what='no material', area=float(A[mk == m].sum()))
        elif not textured[m] and not fx[m] and mats[m]['flat']:
            add('mat', what='no colour map', area=float(A[mk == m].sum()), share=float(A[mk == m].sum() / A.sum()), mats=[mats[m]['name']])
    for w, v, ref in scale_check(pid, P, dim):
        add('scale', what=w, value=v, ref=ref)
    return r


def mat_list(g, group):
    out = []
    for m in g.js.get('materials') or []:
        ex = m.get('extras') or {}
        nm = str(ex.get('fam') or m.get('name') or '?')
        pbr = m.get('pbrMetallicRoughness', {})
        fam = ex.get('fam') is not None or ex.get('genTex')
        tex = 'baseColorTexture' in pbr or bool(fam and in_pack(ex))
        fx = bool(FX.search(nm)) or bool(ex.get('foam')) or bool(ex.get('emissive')) or bool(FX.search(str(m.get('name', ''))))
        glass = bool(ex.get('glass')) or m.get('alphaMode') == 'BLEND' or 'glass' in nm.lower()
        sc = ex.get('uvScale') or [1, 1]
        t = (pbr.get('baseColorTexture') or {}).get('extensions', {}).get('KHR_texture_transform', {}).get('scale')
        out.append({'name': nm, 'two': bool(ex.get('doubleSided', m.get('doubleSided', False))) if 'texDir' not in ex else bool(ex.get('doubleSided', True)),
                    'tex': tex and not ex.get('triplanar'), 'fx': fx, 'scale': t or [float(sc[0]), float(sc[-1])], 'blend': glass, 'flat': not tex and not glass and not m.get('emissiveFactor', [0])[0]})
    out.append({'name': '(none)', 'two': False, 'tex': False, 'fx': False, 'scale': [1, 1], 'blend': False, 'flat': True})
    return out


_PACK = {}


def in_pack(ex):
    if ex.get('genTex'):
        return os.path.exists(os.path.join(DATA, 'vehicles', 'gen_tex', ex['genTex']))
    d = ex.get('texDir') or ''
    if d not in _PACK:
        try:
            _PACK[d] = json.load(open(os.path.join(geom.ROOT, d, 'pack.json'), encoding='utf-8')).get('families', {})
        except OSError:
            _PACK[d] = {}
    f = _PACK[d].get(ex.get('fam')) or {}
    m = (f.get('files') or {}).get('map')
    return bool(m) and os.path.exists(os.path.join(geom.ROOT, d, m))


_G = {}


def one(p):
    t0 = time.time()
    try:
        if p['glb'] not in _G:
            _G.clear()
            g = Glb(os.path.join(DATA, p['glb']))
            _G[p['glb']] = (g, mat_list(g, p['group']))
        g, ml = _G[p['glb']]
        if p['node'] is None:
            P = None
            for i in g.js['scenes'][0]['nodes']:
                q = g.piece(i)
                if q is not None and geom.glb.node_matrix(g.nodes[i]) != [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]:
                    X = np.array(geom.glb.node_matrix(g.nodes[i]), float).reshape(4, 4)
                    q['T'] = q['T'] @ X[:3, :3].T + X[:3, 3]
                    q['N'] = q['N'] @ np.linalg.inv(X[:3, :3])
                P = q if P is None else ({k: np.concatenate([P[k], q[k]]) for k in P} if q else P)
        else:
            P = g.piece(g.byname[p['node']])
        if P is None:
            return dict(p, f=[{'k': 'empty'}])
        r = audit(P, ml, p['anchor'], p['id'], p.get('dim'))
        if p['group'] not in ('catalogue', 'furniture'):       # a machine's or a sack's name says 'press_bench' or 'throne': judged by eye
            r['f'] = [x for x in r['f'] if x['k'] != 'scale']
        return dict(p, **r, sec=round(time.time() - t0, 2))
    except Exception as e:  # noqa: BLE001
        return dict(p, f=[], error='%s: %s' % (type(e).__name__, e))


# ---- the checks checked ----

def box(lo, hi, flip=False):
    lo, hi = np.array(lo, float), np.array(hi, float)
    v = np.array([[(hi if (i >> a) & 1 else lo)[a] for a in range(3)] for i in range(8)])
    q = [(0, 4, 6, 2), (1, 3, 7, 5), (0, 1, 5, 4), (2, 6, 7, 3), (0, 2, 3, 1), (4, 5, 7, 6)]
    f = [t for a, b, c, d in q for t in ((a, b, c), (a, c, d))]
    T = v[np.array(f)]
    return T[:, ::-1] if flip else T


def selftest():
    M = [{'name': 'wood', 'two': False, 'tex': True, 'fx': False, 'scale': [1, 1], 'blend': False, 'flat': False},
         {'name': 'iron', 'two': False, 'tex': True, 'fx': False, 'scale': [1, 1], 'blend': False, 'flat': False},
         {'name': '(none)', 'two': False, 'tex': False, 'fx': False, 'scale': [1, 1], 'blend': False, 'flat': True}]

    def mk(parts):
        T = np.concatenate([t for t, _ in parts])
        n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        n /= np.linalg.norm(n, axis=1)[:, None]
        ax = np.abs(n).argmax(1)
        UV = np.stack([np.stack([T[i][:, (ax[i] + 1) % 3], T[i][:, (ax[i] + 2) % 3]], 1) for i in range(len(T))])
        return {'T': T, 'UV': UV, 'N': np.repeat(n[:, None], 3, 1), 'mat': np.concatenate([np.full(len(t), m) for t, m in parts]), 'node': np.zeros(len(T), int)}
    legs = lambda y=0.0: [(box([x, y, z], [x + .06, .70, z + .06]), 0) for x in (-.6, .54) for z in (-.4, .34)]
    top = (box([-.65, .70, -.45], [.65, .75, .45]), 1)
    good = mk(legs() + [top])
    cases = {
        'float': mk(legs() + [(box([-.65, .73, -.45], [.65, .78, .45]), 1)]),
        'base': mk(legs(-.05) + [top]),
        'inside': mk(legs() + [(box([-.65, .70, -.45], [.65, .75, .45], True), 1)]),
        'zfight': mk(legs() + [top, (box([-.2, .72, -.2], [.2, .75, .2]), 0)]),
        'uv': dict(good, UV=good['UV'] * [1, 0.05]),
        'mat': dict(good, mat=np.where(good['mat'] == 1, -1, 0)),
        'normals': dict(good, N=-good['N']),
        'scale': mk([(box([x, 0, z], [x + .06, 1.40, z + .06]), 0) for x in (-.6, .54) for z in (-.4, .34)] + [(box([-.65, 1.40, -.45], [.65, 1.45, .45]), 1)]),
    }
    bad = 0
    g = audit(good, M, 'floor', 'test_common_table')
    print('good', g['f'])
    bad += bool(g['f'])
    for k, P in cases.items():
        r = audit(P, M, 'floor', 'test_common_table')
        hit = [f for f in r['f'] if f['k'] == k]
        print('%-8s %s %s' % (k, 'caught' if hit else 'MISSED', {a: (round(b, 3) if isinstance(b, float) else b) for a, b in (hit[0] if hit else {}).items()}))
        bad += not hit
    print('%d passed, %d failed' % (len(cases) + 1 - bad, bad))
    return 1 if bad else 0


def main():
    a = dict(x[2:].split('=', 1) if '=' in x else (x[2:], '1') for x in sys.argv[1:])
    if 'selftest' in a:
        return selftest()
    ps = listing(a['groups'].split(',') if 'groups' in a else None)
    if 'only' in a:
        w = set(a['only'].split(','))
        ps = [p for p in ps if p['id'] in w]
    if 'every' in a:
        ps = ps[::int(a['every'])]
    ps.sort(key=lambda p: p['glb'])
    t0 = time.time()
    with mp.Pool(int(a.get('jobs', 6))) as pool:
        res = []
        for r in pool.imap_unordered(one, ps, chunksize=4):
            res.append(r)
            if r.get('sec', 0) > 40:
                print('  slow', r['id'], r['sec'], flush=True)
    with open(a['out'], 'w', encoding='utf-8', newline='\n') as f:
        json.dump(res, f)
    import collections
    c = collections.Counter((r['group'], k) for r in res for k in {x['k'] for x in r['f']})
    print('%d pieces in %.0f s, %d errors' % (len(res), time.time() - t0, sum('error' in r for r in res)))
    for r in res:
        if 'error' in r:
            print('  ERR', r['id'], r['error'])
    for k, v in sorted(c.items()):
        print('  %-10s %-8s %d' % (k[0], k[1], v))
    return 0


if __name__ == '__main__':
    sys.exit(main())
