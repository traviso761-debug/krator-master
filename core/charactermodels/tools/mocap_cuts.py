#!/usr/bin/env python3
"""Cut single techniques out of whole motion-capture takes (the CMU karate takes, donors/anims/cmu), by measurement.

A take holds several repetitions of one technique walked up and down the floor. This reads the takes as they stand on our
body (the pack's own `*_take` clips, built once by `make_mpfb.py clip-pack <pack>`), finds each repetition, and writes
one right and one left cut of each technique into the pack's record (godot/data/characters/clip-packs/<pack>.json) as
`trim` windows with `mocap` clean-up (make_pieces.mocap_clean). Then build the pack again.

  kick   a repetition is one rise of a foot over KICK_Y: from the moment that foot leaves the floor to the moment it is
         back on it, with LEAD seconds before and TAIL after (never into the neighbouring kick). The cut is aimed where
         the foot reaches farthest from the hips.
  hand   a repetition is the movement between two holds (every joint slower than HOLD_V for HOLD_S): the performer steps,
         strikes or blocks, and holds. The cut is aimed where the working hand ends, the hand that ends farther out.

Of each side's repetitions the middle one is kept (the performer is warm and not at the end of the floor).
`hit_t` is the measured moment of full extension, in seconds into the cut (nothing reads it yet: for the combat links).

    python3 tools/mocap_cuts.py cmu-karate            # writes the record; then: python3 tools/make_mpfb.py clip-pack cmu-karate
    python3 tools/mocap_cuts.py cmu-karate --print    # the cuts only, nothing written
"""
import io
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'godot', 'tools'))
import fauna_clips as fc  # noqa: E402
import glbio  # noqa: E402

FPS = 30.0
KICK_Y = 0.45          # a foot this far over its floor height is kicking, metres
FLOOR_Y = 0.06         # a foot within this of its floor height is on the floor
LEAD, TAIL = 0.45, 0.40
HOLD_V, HOLD_S = 0.30, 0.33

# the takes of a pack: take clip, the technique's key and label, its kind, whether the hands are fists
TAKES = {
    'cmu-karate': [
        ('cmu_front_kick_take', 'mae_geri', 'Front kick (mae geri)', 'kick', True),
        ('cmu_mawashi_geri_take', 'mawashi_geri', 'Roundhouse kick (mawashi geri)', 'kick', True),
        ('cmu_yoko_geri_take', 'yoko_geri', 'Side kick (yoko geri)', 'kick', True),
        ('cmu_oi_zuki_take', 'oi_zuki', 'Lunge punch (oi zuki)', 'hand', True),
        ('cmu_gedan_barai_take', 'gedan_barai', 'Low block (gedan barai)', 'hand', True),
        ('cmu_shuto_uke_take', 'shuto_uke', 'Knife-hand block (shuto uke)', 'hand', False),
    ],
}
JOINTS = ('LeftHand', 'RightHand', 'LeftFoot', 'RightFoot', 'Hips')


def flat(v):
    return np.linalg.norm(v[..., [0, 2]], axis=-1)


def kick_reps(t, P):
    """[(side, t0, t1, hit)] one per rise of a foot over KICK_Y, in time order"""
    found = []
    for side, n in (('l', 'LeftFoot'), ('r', 'RightFoot')):
        y = P[n][:, 1] - np.percentile(P[n][:, 1], 5)
        down = y < FLOOR_Y
        i = 0
        while i < len(y):
            if y[i] > KICK_Y:
                j = i
                while j < len(y) and y[j] > KICK_Y:
                    j += 1
                a = i
                while a > 0 and not down[a]:
                    a -= 1
                b = j
                while b < len(y) - 1 and not down[b]:
                    b += 1
                reach = flat(P[n][a:b + 1] - P['Hips'][a:b + 1])
                found.append([side, a, b, a + int(np.argmax(reach))])
                i = b + 1
            else:
                i += 1
    found.sort(key=lambda r: r[1])
    out = []
    for k, (side, a, b, hit) in enumerate(found):
        lo = found[k - 1][2] if k else 0
        hi = found[k + 1][1] if k + 1 < len(found) else len(t) - 1
        i0 = max(lo, a - int(LEAD * FPS))
        i1 = min(hi, b + int(TAIL * FPS))
        out.append((side, float(t[i0]), float(t[i1]), float(t[hit])))
    return out


def hand_reps(t, P):
    """[(side, t0, t1, hit)] one per movement between two holds"""
    pts = np.stack([P[n] for n in JOINTS], axis=1)
    sp = np.linalg.norm(np.diff(pts, axis=0), axis=2).max(axis=1) * FPS
    still = sp < HOLD_V
    holds, s0 = [], None
    for i, v in enumerate(still):
        if v and s0 is None:
            s0 = i
        if (not v or i == len(still) - 1) and s0 is not None:
            if i - s0 >= int(HOLD_S * FPS):
                holds.append((s0, i))
            s0 = None
    out = []
    for (a0, a1), (b0, b1) in zip(holds[:-1], holds[1:]):
        i0 = max(a0, a1 - int(0.25 * FPS))
        i1 = min(b1, b0 + int(0.30 * FPS))
        e = min(b0 + 3, len(t) - 1)
        rl, rr = (float(flat(P[n][e] - P['Hips'][e])) for n in ('LeftHand', 'RightHand'))
        if max(rl, rr) < 0.4:
            continue                       # (the walk back to the start of the floor, the bow)
        out.append(('l' if rl > rr else 'r', float(t[i0]), float(t[i1]), float(t[e])))
    return out


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    pack = args[0] if args else 'cmu-karate'
    rec_path = os.path.join(ROOT, 'godot', 'data', 'characters', 'clip-packs', pack + '.json')
    rec = json.load(io.open(rec_path, encoding='utf-8'))
    by_key = {c['key']: c for c in rec['clips']}
    j, b = glbio.read_glb(open(os.path.join(ROOT, 'godot', 'data', 'characters', 'mpfb_male', 'clip-packs', pack + '.glb'), 'rb').read())
    cuts = []
    for take, key, label, kind, fist in TAKES[pack]:
        t, F = fc.sample(j, b, take)
        P = {n: np.array([f[n][:3, 3] for f in F]) for n in JOINTS}
        reps = kick_reps(t, P) if kind == 'kick' else hand_reps(t, P)
        print(key, [(s, round(a, 2), round(z, 2)) for s, a, z, _ in reps])
        for side in ('r', 'l'):
            mine = [r for r in reps if r[0] == side]
            if not mine:
                continue
            _, t0, t1, hit = mine[len(mine) // 2]
            limb = ('Right' if side == 'r' else 'Left') + ('Foot' if kind == 'kick' else 'Hand')
            c = {'key': 'cmu_%s_%s' % (key, side), 'glb': by_key[take]['glb'],
                 'label': '%s, %s' % (label, 'right' if side == 'r' else 'left'), 'group': 'unarmed', 'loop': False,
                 'trim': [round(t0, 2), round(t1, 2)], 'mocap': {'aim': [limb, round(hit - t0, 2)]},
                 'hit_t': round(hit - t0, 2)}
            if fist:
                c['fist'] = ['R', 'L']
            cuts.append(c)
    made = set(c['key'] for c in cuts)
    keep = [c for c in rec['clips'] if c['key'] not in made and not (c.get('trim') and c.get('mocap'))]
    for c in cuts:
        print('  %-22s %5.2f..%5.2f  %.2f s  hit %.2f  aim %s' % (c['key'], c['trim'][0], c['trim'][1], c['trim'][1] - c['trim'][0], c['hit_t'], c['mocap']['aim'][0]))
    if '--print' in sys.argv:
        return
    rec['clips'] = cuts + keep
    io.open(rec_path, 'w', encoding='utf-8', newline='\n').write(json.dumps(rec, indent=1, ensure_ascii=False) + '\n')
    print('wrote', os.path.relpath(rec_path, ROOT).replace(os.sep, '/'), len(cuts), 'cuts,', len(keep), 'kept')


if __name__ == '__main__':
    main()
