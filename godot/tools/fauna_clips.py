#!/usr/bin/env python3
"""Clips for the rigged fauna (godot/data/vehicles/fauna_rigged.glb: one 23-joint skeleton for the donkey, mule, horse,
camel, yak, buffalo) retargeted from Mesh2Motion's CC0 horse (core/charactermodels/donors/anims/m2m/horse, LICENSE-CC0).

  python3 godot/tools/fauna_clips.py [donkey bactrian-camel ...]   # -> godot/data/vehicles/fauna_clips/<fauna>.glb

Each output is the fauna's joints (no mesh) and the clips; krator/caravan_spawner.gd adds them to the animal's player.
The trunk, neck, head, ears and tail take the source joint's turn from its rest (so a roll onto the side carries over);
each three-bone leg is aimed along the source leg's hip-knee-foot line, on top of the trunk's turn; the pelvis moves by the
source hips' motion times the ratio of hip heights. `couch` is the horse's lay-to-idle run backwards, `couched` its first
pose held, `rise` the clip itself: what a pack camel needs to be loaded. A fauna in FAUNA_CLIPS takes a clip set of its
own (the pack-glyptodont: walk, trot, idle, idle_graze, halt_kneel, on top of the six).
"""
import json, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'core', 'charactermodels', 'tools'))
import glbio

SRC = os.path.join(HERE, '..', '..', 'core', 'charactermodels', 'donors', 'anims', 'm2m', 'horse')
RIG = os.path.join(HERE, '..', 'data', 'vehicles', 'fauna_rigged.glb')
OUT = os.path.join(HERE, '..', 'data', 'vehicles', 'fauna_clips')
FPS = 30
# target joint -> the source joint whose turn it takes
TRUNK = {'Pelvis': 'hips', 'Spine': 'spine_2', 'Chest': 'spine_3', 'Neck1': 'spine_4', 'Neck2': 'spine_5', 'Head': 'head',
         'EarL': 'ear_1_l', 'EarR': 'ear_1_r', 'Tail1': 'tail_1', 'Tail2': 'tail_2', 'Tail3': 'tail_3'}
# target leg (upper, lower, hoof) -> the source's (top, mid, end, tip) joints, and the trunk joint the leg hangs from
LEGS = {}
for s, S in (('l', 'L'), ('r', 'R')):
    LEGS['Front' + S] = (('front_humerus_' + s, 'front_leg_lower_' + s, 'front_leg_foot_' + s, 'front_leg_leaf_' + s), 'spine_4')
    LEGS['Back' + S] = (('back_leg_upper_' + s, 'back_leg_ankle_' + s, 'back_leg_foot_' + s, 'back_leg_leaf_' + s), 'hips')
# (file, its clip, the name here, loop, reverse, hold the first frame)
CLIPS = [('animations_eating.glb', 'eat', True, False, False), ('animations_sleep.glb', 'sleep', True, False, False),
         ('animations_idle.glb', 'idle_stand', True, False, False), ('animations_lay-to-idle.glb', 'rise', False, False, False),
         ('animations_lay-to-idle.glb', 'couch', False, True, False), ('animations_lay-to-idle.glb', 'couched', True, False, True)]
# a fauna with a clip set of its own (ASSETS-NEEDED.md B, 2026-12-07): the glyptodont's pack. Its dome carapace is one
# rigid shell over short legs, so its clips are the horse's slowed (`slow`), the trunk's turn cut to `trunk` of the
# source's and the legs' swing to `legs`, and the pelvis's bob to `bob`: a heavy, short stride that matches the hitch's pace.
FAUNA_CLIPS = {
    'pack-glyptodont': {
        'clips': [('animations_walk.glb', 'walk', True, False, False), ('animations_trot.glb', 'trot', True, False, False),
                  ('animations_idle.glb', 'idle', True, False, False), ('animations_eating.glb', 'idle_graze', True, False, False),
                  ('animations_lay-to-idle.glb', 'halt_kneel', False, True, False),
                  ('animations_lay-to-idle.glb', 'rise', False, False, False),
                  ('animations_lay-to-idle.glb', 'couched', True, False, True)] + CLIPS,
        'slow': {'walk': 1.45, 'trot': 1.30, 'idle': 1.2, 'idle_graze': 1.2},
        'trunk': 0.45, 'legs': 0.62, 'bob': 0.35,
    },
}


def rot_between(a, b):
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b)
    v, c = np.cross(a, b), float(np.dot(a, b))
    if c < -0.9999:
        return -np.eye(3)
    vx = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + vx + vx @ vx / (1 + c)


def mat_quat(m):
    t = np.trace(m)
    if t > 0:
        s = np.sqrt(t + 1.0) * 2
        q = [(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s]
    else:
        i = int(np.argmax(np.diag(m)))
        j, k = (i + 1) % 3, (i + 2) % 3
        s = np.sqrt(max(1e-12, 1.0 + m[i, i] - m[j, j] - m[k, k])) * 2
        q = [0, 0, 0, 0]
        q[i] = 0.25 * s
        q[j] = (m[j, i] + m[i, j]) / s
        q[k] = (m[k, i] + m[i, k]) / s
        q[3] = (m[k, j] - m[j, k]) / s
    q = np.array(q)
    return q / np.linalg.norm(q)


def slerp(a, b, t):
    a, b = np.asarray(a, float), np.asarray(b, float)
    if np.dot(a, b) < 0:
        b = -b
    d = min(1.0, float(np.dot(a, b)))
    if d > 0.9995:
        q = a + (b - a) * t
    else:
        th = np.arccos(d)
        q = (np.sin((1 - t) * th) * a + np.sin(t * th) * b) / np.sin(th)
    return q / np.linalg.norm(q)


class Tree:
    def __init__(self, j):
        self.nodes = j['nodes']
        self.parent = {}
        for i, n in enumerate(self.nodes):
            for c in n.get('children', []):
                self.parent[c] = i

    def world(self, override=None):
        W = {}

        def w(i):
            if i not in W:
                n = dict(self.nodes[i])
                if override and i in override:
                    n.update(override[i])
                m = glbio.node_matrix(n)
                W[i] = (w(self.parent[i]) @ m) if i in self.parent else m
            return W[i]
        for i in range(len(self.nodes)):
            w(i)
        return W


def rot(m):
    return m[:3, :3] / np.linalg.norm(m[:3, :3], axis=0)


def sample(j, b, clip):
    """the source's joints' world matrices per frame: (times, [ {name: 4x4} ])"""
    a = [x for x in j['animations'] if x['name'] == clip][0] if clip else j['animations'][0]
    chans = {}
    for ch in a['channels']:
        chans.setdefault(ch['target']['node'], {})[ch['target']['path']] = a['samplers'][ch['sampler']]
    dur = max(float(glbio.accessor(j, b, s['input']).max()) for d in chans.values() for s in d.values())
    times = np.arange(0, dur + 1e-6, 1.0 / FPS)
    data = {nd: {p: (glbio.accessor(j, b, s['input']).reshape(-1), glbio.accessor(j, b, s['output']).astype(float), s.get('interpolation', 'LINEAR'))
                 for p, s in d.items()} for nd, d in chans.items()}
    tr = Tree(j)
    frames = []
    for t in times:
        ov = {}
        for nd, d in data.items():
            o = {}
            for p, (inp, out, mode) in d.items():
                if t <= inp[0] or len(inp) == 1:
                    v = out[0]
                elif t >= inp[-1]:
                    v = out[-1]
                else:
                    k = int(np.searchsorted(inp, t, side='right') - 1)
                    f = 0.0 if mode == 'STEP' else (t - inp[k]) / max(inp[k + 1] - inp[k], 1e-9)
                    v0, v1 = out[k], out[k + 1]
                    if p == 'rotation' and np.dot(v0, v1) < 0:
                        v1 = -v1
                    v = v0 * (1 - f) + v1 * f
                    if p == 'rotation':
                        v = v / np.linalg.norm(v)
                o[p] = [float(x) for x in v]
            ov[nd] = o
        W = tr.world(ov)
        frames.append({tr.nodes[i].get('name', ''): W[i] for i in range(len(tr.nodes))})
    return times, frames


def build(fauna):
    j, b = glbio.read_glb(open(RIG, 'rb').read())
    tr = Tree(j)
    skin = [s for s in j['skins'] if s.get('name') == fauna + '_Skeleton'][0]
    W0 = tr.world()
    names = [tr.nodes[i]['name'] for i in skin['joints']]
    idx = {tr.nodes[i]['name']: i for i in skin['joints']}
    par = {n: tr.nodes[tr.parent[idx[n]]]['name'] if tr.parent.get(idx[n]) in skin['joints'] else None for n in names}
    Rt = {n: rot(W0[idx[n]]) for n in names}
    Pt = {n: W0[idx[n]][:3, 3] for n in names}
    root_inv = np.linalg.inv(W0[tr.parent[idx['Pelvis']]]) if idx['Pelvis'] in tr.parent else np.eye(4)
    sj, sb = glbio.read_glb(open(os.path.join(SRC, 'animations_rest-pose.glb'), 'rb').read())
    st = Tree(sj)
    S0 = {st.nodes[i].get('name', ''): m for i, m in st.world().items()}
    k = Pt['Pelvis'][1] / S0['hips'][1, 3]
    g = glbio.GlbWriter()
    nodes = []
    for n in names:
        src = tr.nodes[idx[n]]
        nd = {'name': n}
        for key in ('translation', 'rotation', 'scale'):
            if key in src:
                nd[key] = src[key]
        nodes.append(nd)
    for n in names:
        if par[n]:
            nodes[names.index(par[n])].setdefault('children', []).append(names.index(n))
    shape = FAUNA_CLIPS.get(fauna, {})
    clip_set = shape.get('clips', CLIPS)
    seen = set()
    clip_set = [c for c in clip_set if not (c[1] in seen or seen.add(c[1]))]
    trunk_k, legs_k, bob_k = shape.get('trunk', 1.0), shape.get('legs', 1.0), shape.get('bob', 1.0)
    # each joint's rest turn in its parent: what a damped clip leans back towards
    rest_q = {n: mat_quat((Rt[par[n]].T @ Rt[n]) if par[n] else (rot(root_inv) @ Rt[n])) for n in names}
    anims, meta = [], []
    for f, name, loop, rev, hold in clip_set:
        cj, cb = glbio.read_glb(open(os.path.join(SRC, f), 'rb').read())
        times, frames = sample(cj, cb, None)
        if rev:
            frames = frames[::-1]
        if hold:
            times, frames = np.array([0.0, 1.0]), [frames[0], frames[0]]
        rots = {n: [] for n in names}
        hips = []
        for F in frames:
            Wt = {}
            D = {s: rot(F[s]) @ rot(S0[s]).T for s in set(TRUNK.values()) | {'spine_4'}}
            for n in names:
                if n in TRUNK:
                    Wt[n] = D[TRUNK[n]] @ Rt[n]
            for leg, ((top, mid, end, tip), hang) in LEGS.items():
                up, lo, hoof = leg + '_Upper', leg + '_Lower', leg + '_Hoof'
                base = D[hang]
                for bone, a, c, ta, tc in ((up, top, mid, up, lo), (lo, mid, end, lo, hoof)):
                    rest_dir = base @ (Pt[tc] - Pt[ta])
                    Wt[bone] = rot_between(rest_dir, F[c][:3, 3] - F[a][:3, 3]) @ base @ Rt[bone]
                # the hoof keeps to the ground's line: the source foot's turn from its rest
                Wt[hoof] = rot(F[end]) @ rot(S0[end]).T @ Rt[hoof]
            for n in names:
                p = par[n]
                loc = (Wt[p].T @ Wt[n]) if p else (rot(root_inv) @ Wt[n])
                rots[n].append(mat_quat(loc))
            pw = Pt['Pelvis'] + (F['hips'][:3, 3] - S0['hips'][:3, 3]) * k
            hips.append((root_inv @ np.append(pw, 1.0))[:3])
        hips = np.array(hips)
        if shape:
            rest_hip = (root_inv @ np.append(Pt['Pelvis'], 1.0))[:3]
            hips = rest_hip + (hips - rest_hip) * np.array([1.0, bob_k, 1.0])
            for n in names:
                kk = legs_k if n.startswith(('Front', 'Back')) else (trunk_k if n not in ('Head', 'EarL', 'EarR') else 1.0)
                if kk < 1.0:
                    rots[n] = [slerp(rest_q[n], q, kk) for q in rots[n]]
            times = times * float(shape.get('slow', {}).get(name, 1.0))
        if loop and not hold:
            hips = hips - np.outer(times / times[-1], hips[-1] - hips[0])
        ia = g.acc(times.astype(np.float32), 'SCALAR', minmax=True)
        chans, samps = [], []
        for n in names:
            q = np.array(rots[n])
            for i in range(1, len(q)):
                if np.dot(q[i - 1], q[i]) < 0:
                    q[i] = -q[i]
            samps.append({'input': ia, 'output': g.acc(q.astype(np.float32), 'VEC4'), 'interpolation': 'LINEAR'})
            chans.append({'sampler': len(samps) - 1, 'target': {'node': names.index(n), 'path': 'rotation'}})
        samps.append({'input': ia, 'output': g.acc(hips.astype(np.float32), 'VEC3'), 'interpolation': 'LINEAR'})
        chans.append({'sampler': len(samps) - 1, 'target': {'node': names.index('Pelvis'), 'path': 'translation'}})
        anims.append({'name': name, 'channels': chans, 'samplers': samps})
        meta.append((name, round(float(times[-1]), 2)))
    g.j['nodes'] = nodes + [{'name': fauna + '_clips', 'children': [i for i, n in enumerate(names) if not par[n]]}]
    g.j['animations'] = anims
    g.j['scenes'], g.j['scene'] = [{'nodes': [len(nodes)]}], 0
    os.makedirs(OUT, exist_ok=True)
    out = os.path.join(OUT, fauna + '.glb')
    open(out, 'wb').write(g.bytes())
    print(fauna, meta, os.path.getsize(out) // 1024, 'KB')


if __name__ == '__main__':
    for fa in (sys.argv[1:] or ['donkey', 'bactrian-camel', 'horse', 'mule']):
        build(fa)
