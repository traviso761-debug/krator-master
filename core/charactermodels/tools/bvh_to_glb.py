#!/usr/bin/env python3
"""A motion-capture .bvh as a .glb the retarget reads (make_pieces.retarget, make_mpfb.py clip-pack): the skeleton as
nodes with a skin and no mesh, one clip at 30 frames a second.

  python3 tools/bvh_to_glb.py <in.bvh> <out.glb> [clip name] [t0 t1]      # seconds of the take to keep (all of it)

Written for the Carnegie Mellon motion capture database's BVH conversion (github.com/una-dinosauria/cmu-mocap; free
for research and commercial use, CREDITS.md). Its joints are renamed to the canonical ones where they differ (LowerBack,
Spine, Spine1 -> Spine, Spine1, Spine2), the take is moved to start over the origin and turned to face +Z at its first
frame (a capture starts anywhere on the floor, facing anywhere), and the hips' rest is put at standing height, so the
retarget's "hips' motion from their rest" is the motion from standing.
"""
import os, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glbio

FPS = 30
RENAME = {'LowerBack': 'Spine', 'Spine': 'Spine1', 'Spine1': 'Spine2'}


def _rot(axis, deg):
    a = np.radians(deg)
    c, s = np.cos(a), np.sin(a)
    if axis == 'X':
        return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    if axis == 'Y':
        return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def read_bvh(path):
    """joints: [{name, parent, offset, chans}], frames (F, total channels), frame time"""
    tok = open(path, encoding='utf-8', errors='replace').read().split()
    joints, stack, i = [], [], 0
    while tok[i] != 'MOTION':
        t = tok[i]
        if t in ('ROOT', 'JOINT'):
            joints.append({'name': tok[i + 1], 'parent': stack[-1] if stack else -1, 'offset': np.zeros(3), 'chans': [], 'end': None})
            stack.append(len(joints) - 1)
            i += 2
        elif t == 'End':
            stack.append(-2)                      # an end site: its offset is the bone's tip
            i += 2
        elif t == 'OFFSET':
            v = np.array([float(tok[i + 1]), float(tok[i + 2]), float(tok[i + 3])])
            if stack[-1] == -2:
                joints[stack[-2]]['end'] = v
            else:
                joints[stack[-1]]['offset'] = v
            i += 4
        elif t == 'CHANNELS':
            n = int(tok[i + 1])
            joints[stack[-1]]['chans'] = tok[i + 2:i + 2 + n]
            i += 2 + n
        elif t == '}':
            stack.pop()
            i += 1
        else:
            i += 1
    assert tok[i + 1] == 'Frames:' and tok[i + 3] == 'Frame' and tok[i + 4] == 'Time:'
    nf, dt = int(tok[i + 2]), float(tok[i + 5])
    nch = sum(len(j['chans']) for j in joints)
    data = np.array(tok[i + 6:i + 6 + nf * nch], dtype=float).reshape(nf, nch)
    return joints, data, dt


def convert(src, out, clip=None, t0=None, t1=None):
    joints, data, dt = read_bvh(src)
    step = max(1, int(round((1.0 / FPS) / dt)))
    f0 = 0 if t0 is None else int(round(t0 / dt))
    f1 = len(data) if t1 is None else min(len(data), int(round(t1 / dt)) + 1)
    data = data[f0:f1:step]
    nf = len(data)
    # per joint: local rotation matrices per frame, and the root's positions
    col = 0
    R = []
    root_pos = None
    for j in joints:
        m = np.tile(np.eye(3), (nf, 1, 1))
        pos = np.zeros((nf, 3))
        for ch in j['chans']:
            v = data[:, col]
            col += 1
            if ch.endswith('position'):
                pos[:, 'XYZ'.index(ch[0])] = v
            else:
                m = np.einsum('fij,fjk->fik', m, np.stack([_rot(ch[0], x) for x in v]))
        if j['parent'] < 0:
            root_pos = pos
        R.append(m)
    names = [RENAME.get(j['name'], j['name']) for j in joints]
    J = {n: k for k, n in enumerate(names)}
    # the way the figure faces at the first frame: its left (the hips to the left thigh) crossed with up
    left = R[0][0] @ joints[J['LeftUpLeg']]['offset']
    left[1] = 0.0
    fwd = np.cross(left / np.linalg.norm(left), np.array([0.0, 1.0, 0.0]))
    yaw = np.degrees(np.arctan2(fwd[0], fwd[2]))
    T = _rot('Y', -yaw)
    R[0] = np.einsum('ij,fjk->fik', T, R[0])
    p0 = root_pos[0].copy()
    root_pos = (root_pos - np.array([p0[0], 0.0, p0[2]])) @ T.T
    # standing height: the hips over the lowest joint at rest
    rest = []
    for k, j in enumerate(joints):
        rest.append(j['offset'] + (rest[j['parent']] if j['parent'] >= 0 else 0.0) if j['parent'] >= 0 else np.zeros(3))
    stand = -min(r[1] for r in rest)
    g = glbio.GlbWriter()
    nodes = [{'name': 'Mocap', 'children': [1]}]
    for k, j in enumerate(joints):
        tr = [0.0, float(stand), 0.0] if j['parent'] < 0 else [float(x) for x in j['offset']]
        nodes.append({'name': names[k], 'translation': tr})
    for k, j in enumerate(joints):
        if j['parent'] >= 0:
            nodes[1 + j['parent']].setdefault('children', []).append(1 + k)
    ibm = []
    for k in range(len(joints)):
        m = np.eye(4)
        m[:3, 3] = -(rest[k] + np.array([0.0, stand, 0.0]))
        ibm.append(m.T)
    g.j['skins'] = [{'joints': list(range(1, 1 + len(joints))), 'inverseBindMatrices': g.acc(np.array(ibm, dtype=np.float32), 'MAT4'), 'skeleton': 1}]
    times = (np.arange(nf) * dt * step).astype(np.float32)
    ia = g.acc(times, 'SCALAR', minmax=True)
    chans, samps = [], []
    for k in range(len(joints)):
        if not joints[k]['chans']:
            continue
        q = np.array([glbio.mat_quat(m) for m in R[k]])
        for f in range(1, nf):
            if np.dot(q[f - 1], q[f]) < 0:
                q[f] = -q[f]
        samps.append({'input': ia, 'output': g.acc(q.astype(np.float32), 'VEC4'), 'interpolation': 'LINEAR'})
        chans.append({'sampler': len(samps) - 1, 'target': {'node': 1 + k, 'path': 'rotation'}})
    samps.append({'input': ia, 'output': g.acc(root_pos.astype(np.float32), 'VEC3'), 'interpolation': 'LINEAR'})
    chans.append({'sampler': len(samps) - 1, 'target': {'node': 1, 'path': 'translation'}})
    g.j['nodes'] = nodes
    g.j['animations'] = [{'name': clip or os.path.splitext(os.path.basename(src))[0], 'channels': chans, 'samplers': samps}]
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    open(out, 'wb').write(g.bytes())
    return nf, float(times[-1]), stand, names


if __name__ == '__main__':
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    a = sys.argv
    nf, dur, stand, names = convert(a[1], a[2], a[3] if len(a) > 3 else None, float(a[4]) if len(a) > 4 else None, float(a[5]) if len(a) > 5 else None)
    print('%s: %d frames, %.2f s, the hips stand at %.2f (its units), %d joints' % (a[2], nf, dur, stand, len(names)))
