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
         A take goes up the floor advancing and comes back down it RETREATING, the same technique stepping backward:
         only the advancing repetitions are cut.

Of each side's repetitions the middle one is kept (the performer is warm and not at the end of the floor).
`hit_t` is the measured moment the strike arrives, in seconds into the cut. A technique marked `home` is a strike for
the fight: its cut ends back over its origin (mocap_clean, HOME).

--links (after the pack is built) writes the strikes into godot/data/characters/combat-links.json as unarmed links,
one a side: hit_t from the record, hit_y and dist_m the striking joint's height and its distance ahead of the origin at
that moment, measured off the built clips and averaged over the two bodies; the target zone follows the height. The
damage, poise and skill of a technique are LINK_STATS below. A link already there is measured again, its other fields
kept.

    python3 tools/mocap_cuts.py cmu-karate            # writes the record; then: python3 tools/make_mpfb.py clip-pack cmu-karate
    python3 tools/mocap_cuts.py cmu-karate --print    # the cuts only, nothing written
    python3 tools/mocap_cuts.py cmu-karate --links    # after the build: the strikes into combat-links.json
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
LEAD, TAIL = 0.25, 0.40
HOLD_V, HOLD_S = 0.30, 0.33

# the takes of a pack: take clip, the technique's key and label, its kind, whether the hands are fists, whether it homes
TAKES = {
    'cmu-karate': [
        ('cmu_front_kick_take', 'mae_geri', 'Front kick (mae geri)', 'kick', True, True),
        ('cmu_mawashi_geri_take', 'mawashi_geri', 'Roundhouse kick (mawashi geri)', 'kick', True, True),
        ('cmu_yoko_geri_take', 'yoko_geri', 'Side kick (yoko geri)', 'kick', True, True),
        ('cmu_oi_zuki_take', 'oi_zuki', 'Lunge punch (oi zuki)', 'hand', True, True),
        ('cmu_gedan_barai_take', 'gedan_barai', 'Low block (gedan barai)', 'hand', True, False),
        ('cmu_shuto_uke_take', 'shuto_uke', 'Knife-hand block (shuto uke)', 'hand', False, False),
    ],
}
JOINTS = ('LeftHand', 'RightHand', 'LeftFoot', 'RightFoot', 'Hips')
# every cut ends settling into the guard a fighter goes back to (make_pieces.mocap_clean SETTLE): from SETTLE_GAP after
# the hit, over at least SETTLE_S (the cut is lengthened into the take for it where it must be)
SETTLE_INTO = 'unarmed_guard'
SETTLE_GAP = 0.12
SETTLE_S = 0.42
# a technique's link: short name, skill it takes (the martial arts tiers: 0, 25, 50, 75), damage, poise damage
LINK_STATS = {
    'oi_zuki': ('Lunge Punch', 20, 20, 22),
    'mae_geri': ('Front Kick', 30, 24, 30),
    'yoko_geri': ('Side Kick', 40, 28, 34),
    'mawashi_geri': ('Roundhouse', 50, 32, 32),
}


def flat(v):
    return np.linalg.norm(v[..., [0, 2]], axis=-1)


def kick_reps(t, P):
    """[(side, t0, t1, hit, aim)] one per rise of a foot over KICK_Y, in time order"""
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
        out.append((side, float(t[i0]), float(t[i1]), float(t[hit]), float(t[hit])))
    return out


def hand_reps(t, P, home=False):
    """[(side, t0, t1, hit, aim)] one per ADVANCING movement between two holds; `home` keeps more of the hold after"""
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
        i0 = max(a0, a1 - int(0.12 * FPS))
        i1 = min(b1, b0 + int((0.60 if home else 0.30) * FPS))
        e = min(b0 + 3, len(t) - 1)
        rl, rr = (float(flat(P[n][e] - P['Hips'][e])) for n in ('LeftHand', 'RightHand'))
        if max(rl, rr) < 0.4:
            continue                       # (the walk back to the start of the floor, the bow)
        side = 'l' if rl > rr else 'r'
        hand = P['LeftHand' if side == 'l' else 'RightHand']
        d = (hand[e] - P['Hips'][e]) * np.array([1.0, 0.0, 1.0])
        d /= np.linalg.norm(d)
        if float((P['Hips'][e] - P['Hips'][i0]) @ d) < 0.3:
            continue                       # (retreating, or on the spot)
        along = hand[i0:e + 1] @ d
        hit = i0 + int(np.argmax(along >= along[-1] - 0.04))        # the hand arrives: within 4 cm of where it ends
        out.append((side, float(t[i0]), float(t[i1]), float(t[hit]), float(t[e])))
    return out


# cmu-moves: takes with no hold between moves (punch and block sequences, kicks). A hand's move is a rise of its
# reach from the chest to a peak and back; a kick is a foot's rise (kick_reps). take key, technique, kind, joints, best n
MOVES = [
    ('cmu_punch_sequence', 'punch', 'reach', ('RightHand', 'LeftHand'), 3),
    ('cmu_left_punches', 'jab', 'reach', ('LeftHand',), 2),
    ('cmu_punching', 'punch_b', 'reach', ('RightHand', 'LeftHand'), 2),
    ('cmu_left_blocks', 'block', 'reach', ('LeftHand',), 3),
    ('cmu_right_blocks', 'block', 'reach', ('RightHand',), 3),
    ('cmu_kicking', 'kick_b', 'kick', (), 2),
    ('cmu_punch_kick', 'kick_c', 'kick', (), 1),
    ('cmu_jump_kick', 'jump_kick', 'whole', ('RightFoot',), 1),
]
MOVE_LABEL = {'punch': 'Punch', 'jab': 'Jab', 'punch_b': 'Punch, second boxer', 'block': 'Block',
              'kick_b': 'Kick', 'kick_c': 'Kick', 'jump_kick': 'Jump kick', 'spin_kick': 'Jumping spin kick'}


def reach_reps(t, P, joint, min_prom=0.14):
    """[(t0, t1, peak t, prominence)] one per peak of the joint's reach from the chest: from the low before it to the
    low after it"""
    e = np.linalg.norm(P[joint] - P['Spine2'], axis=1)
    k = np.ones(5) / 5.0
    e = np.convolve(np.pad(e, 2, mode='edge'), k, mode='valid')
    peaks = [i for i in range(3, len(e) - 3) if e[i] >= e[i - 3:i + 4].max()]
    out = []
    for n, i in enumerate(peaks):
        lo = peaks[n - 1] if n else 0
        hi = peaks[n + 1] if n + 1 < len(peaks) else len(e) - 1
        a = lo + int(np.argmin(e[lo:i + 1]))
        b = i + int(np.argmin(e[i:hi + 1]))
        prom = float(e[i] - max(e[a], e[b]))
        if prom >= min_prom and 0.35 <= t[b] - t[a] <= 1.6:
            out.append((float(t[a]), float(t[b]), float(t[i]), prom))
    return out


def cut_moves(pack, rec):
    by_key = {c['key']: c for c in rec['clips']}
    j, b = glbio.read_glb(open(os.path.join(ROOT, 'godot', 'data', 'characters', 'mpfb_male', 'clip-packs', pack + '.glb'), 'rb').read())
    cuts = []
    for take, tech, kind, joints, best in MOVES:
        t, F = fc.sample(j, b, take)
        P = {n: np.array([f[n][:3, 3] for f in F]) for n in JOINTS + ('Spine2',)}
        off = float((by_key[take].get('trim') or [0.0])[0])
        found = []
        if kind == 'reach':
            for jn in joints:
                for r in reach_reps(t, P, jn):
                    found.append((jn, r[0], r[1], r[2], r[3]))
        elif kind == 'whole':
            # (a jump leaves both feet off the floor at once: the take is the move, struck where the foot is highest)
            jn = joints[0]
            found.append((jn, float(t[0]), float(t[-1]), float(t[int(np.argmax(P[jn][:, 1]))]), 1.0))
        else:
            for side, a, z, hit, _ in kick_reps(t, P):
                found.append(('RightFoot' if side == 'r' else 'LeftFoot', a, z, hit, float(max(P['LeftFoot'][:, 1].max(), P['RightFoot'][:, 1].max()))))
        found.sort(key=lambda r: -r[4])
        taken = []
        for r in found:
            if len(taken) >= best:
                break
            if any(not (r[2] <= q[1] or r[1] >= q[2]) for q in taken):
                continue                  # (no two cuts overlapping)
            taken.append(r)
        taken.sort(key=lambda r: r[1])
        for n, (jn, a, z, hit, _) in enumerate(taken):
            side = 'l' if jn.startswith('Left') else 'r'
            key = 'cmu_%s_%s%d' % (tech, side, n + 1)
            z = max(z, min(float(t[-1]), hit + SETTLE_GAP + SETTLE_S))      # (room after the hit to settle into the guard)
            strike = tech != 'block'
            c = {'key': key, 'glb': by_key[take]['glb'], 'label': '%s, %s (%s)' % (MOVE_LABEL[tech], 'left' if side == 'l' else 'right', by_key[take]['label'].split('(')[-1].rstrip(')')),
                 'group': 'combat', 'loop': False, 'cut': True, 'trim': [round(a + off, 2), round(z + off, 2)],
                 'mocap': {'aim': [jn, round(hit - a, 2)], 'settle': SETTLE_INTO, 'settle_from': round(hit - a + SETTLE_GAP, 2)},
                 'hit_t': round(hit - a, 2)}
            if strike:
                c['mocap']['home'] = round(hit - a + 0.06, 2)
            if kind == 'reach':
                c['fist'] = ['R', 'L']
            cuts.append(c)
            print('  %-24s %6.2f..%6.2f  %.2f s  hit %.2f  %s' % (key, a + off, z + off, z - a, hit - a, jn))
    made = set(c['key'] for c in cuts)
    rec['clips'] = [c for c in rec['clips'] if c['key'] not in made and not c.get('cut')] + cuts
    return cuts


def write_links(pack, rec):
    gch = os.path.join(ROOT, 'godot', 'data', 'characters')
    path = os.path.join(gch, 'combat-links.json')
    doc = json.load(io.open(path, encoding='utf-8'))
    packs = {}
    for body in ('mpfb_male', 'mpfb_female'):
        packs[body] = glbio.read_glb(open(os.path.join(gch, body, 'clip-packs', pack + '.glb'), 'rb').read())
    have = {l['attack']: l for l in doc['links']}
    last_unarmed = max(k for k, l in enumerate(doc['links']) if l.get('style') == 'unarmed')
    new = []
    for c in rec['clips']:
        tech = c['key'][len('cmu_'):-2]
        if not isinstance(c.get('mocap'), dict) or tech not in LINK_STATS:
            continue
        joint = c['mocap']['aim'][0]
        ys, zs = [], []
        for body, (j, b) in packs.items():
            t, F = fc.sample(j, b, c['key'])
            k = min(len(F) - 1, int(round(c['hit_t'] * FPS)))
            ys.append(float(F[k][joint][1, 3]))
            zs.append(float(F[k][joint][2, 3]))
        y, z = float(np.mean(ys)), float(np.mean(zs))
        short, skill, dmg, poise = LINK_STATS[tech]
        side = 'R' if c['key'].endswith('_r') else 'L'
        link = have.get(c['key'], {})
        fresh = not link
        link.update({'attack': c['key']})
        link.setdefault('label', c['label'])
        link.setdefault('short', '%s %s' % (short, side))
        link.setdefault('style', 'unarmed')
        link.setdefault('skill_min', skill)
        link.setdefault('base_dmg', dmg)
        link.setdefault('poise_dmg', poise)
        link.setdefault('dmg_type', 'blunt')
        link.update({'target_zone': 'head' if y >= 1.31 else ('stomach' if y < 1.10 else 'chest'),
                     'hit_t': c['hit_t'], 'hit_y': round(y, 2), 'dist_m': round(z, 2),
                     'note': 'CMU motion capture (clip pack %s, tools/mocap_cuts.py --links); hit_t, hit_y and dist_m measured off the '
                             'retargeted clips, the two bodies averaged (male %.2f m, female %.2f m ahead)' % (pack, zs[0], zs[1])})
        if fresh:
            new.append(link)
        print('  %-20s %-13s hit %.2f s  y %.2f (%s)  dist %.2f  skill %d' % (c['key'], link['short'], link['hit_t'], link['hit_y'], link['target_zone'], link['dist_m'], link['skill_min']))
    doc['links'][last_unarmed + 1:last_unarmed + 1] = new
    io.open(path, 'w', encoding='utf-8', newline='\n').write(json.dumps(doc, indent=2, ensure_ascii=True) + '\n')   # (as the file is kept)
    print('wrote', os.path.relpath(path, ROOT).replace(os.sep, '/'), len(new), 'new links')


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    pack = args[0] if args else 'cmu-karate'
    rec_path = os.path.join(ROOT, 'godot', 'data', 'characters', 'clip-packs', pack + '.json')
    rec = json.load(io.open(rec_path, encoding='utf-8'))
    if '--links' in sys.argv:
        write_links(pack, rec)
        return
    if pack in ('cmu-moves',):
        cuts = cut_moves(pack, rec)
        if '--print' not in sys.argv:
            io.open(rec_path, 'w', encoding='utf-8', newline='\n').write(json.dumps(rec, indent=1, ensure_ascii=False) + '\n')
            print('wrote', len(cuts), 'cuts')
        return
    by_key = {c['key']: c for c in rec['clips']}
    j, b = glbio.read_glb(open(os.path.join(ROOT, 'godot', 'data', 'characters', 'mpfb_male', 'clip-packs', pack + '.glb'), 'rb').read())
    cuts = []
    for take, key, label, kind, fist, home in TAKES[pack]:
        t, F = fc.sample(j, b, take)
        P = {n: np.array([f[n][:3, 3] for f in F]) for n in JOINTS}
        reps = kick_reps(t, P) if kind == 'kick' else hand_reps(t, P, home)
        print(key, [(r[0], round(r[1], 2), round(r[2], 2)) for r in reps])
        for side in ('r', 'l'):
            mine = [r for r in reps if r[0] == side]
            if not mine:
                continue
            _, t0, t1, hit, aim = mine[len(mine) // 2]
            limb = ('Right' if side == 'r' else 'Left') + ('Foot' if kind == 'kick' else 'Hand')
            c = {'key': 'cmu_%s_%s' % (key, side), 'glb': by_key[take]['glb'],
                 'label': '%s, %s' % (label, 'right' if side == 'r' else 'left'), 'group': 'unarmed', 'loop': False,
                 'trim': [round(t0, 2), round(max(t1, hit + SETTLE_GAP + SETTLE_S), 2)],
                 'mocap': {'aim': [limb, round(aim - t0, 2)], 'settle': SETTLE_INTO, 'settle_from': round(hit - t0 + SETTLE_GAP, 2)},
                 'hit_t': round(hit - t0, 2)}
            if home:
                c['mocap']['home'] = round(hit - t0 + 0.06, 2)
            if fist:
                c['fist'] = ['R', 'L']
            cuts.append(c)
    made = set(c['key'] for c in cuts)
    keep = [c for c in rec['clips'] if c['key'] not in made and not (c.get('trim') and c.get('mocap'))]
    for c in cuts:
        print('  %-22s %5.2f..%5.2f  %.2f s  hit %.2f  aim %s%s' % (c['key'], c['trim'][0], c['trim'][1], c['trim'][1] - c['trim'][0], c['hit_t'], c['mocap']['aim'][0], '  home' if 'home' in c['mocap'] else ''))
    if '--print' in sys.argv:
        return
    rec['clips'] = cuts + keep
    io.open(rec_path, 'w', encoding='utf-8', newline='\n').write(json.dumps(rec, indent=1, ensure_ascii=False) + '\n')
    print('wrote', os.path.relpath(rec_path, ROOT).replace(os.sep, '/'), len(cuts), 'cuts,', len(keep), 'kept')


if __name__ == '__main__':
    main()
