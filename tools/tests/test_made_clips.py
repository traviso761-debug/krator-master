#!/usr/bin/env python3
"""Every made clip of the characters' library has its builder in the repository, and the fourteen written anew are sound.

A made clip (core/charactermodels/data/clips.json, derive {'trade': <kind>}) is baked by the function its kind names, in a
*_clips.py of core/charactermodels/tools or a godot/tools/build_*_character_clips.py. Fourteen came into clips.json on
2026-12-03 without theirs: they played only where they had been baked, and nothing said so until 2026-12-25. Here, with no
character pieces needed:
  - each made clip finds its builder, as append_clips.py looks for it, and each prop a clip holds is in the props' data;
  - the fourteen (ringsea_throne_clips.py), made on the man's and the woman's committed skeleton.json from the rest pose, are
    as long as skeleton.json says, with the head over the hips, a foot on the floor and none under it, no joint that jumps
    from one frame to the next, and a loop's ends together.
Each check is shown a fault it must catch. The drawn figure's check, where the pieces are, is
godot/tests/character/clip_upright_test.gd.

    python3 tools/tests/test_made_clips.py
"""
import concurrent.futures, json, os, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_clip_root_turn as rig_test  # noqa: E402  (its load(), and make_pieces where there is no scipy)
import append_clips  # noqa: E402
import ringsea_throne_clips as rtc  # noqa: E402

mp, trade_clips = rig_test.mp, rig_test.trade_clips
ROOT = rig_test.ROOT
DATA = os.path.join(ROOT, 'core', 'charactermodels', 'data')
FEET = ('RightFoot', 'RightToeBase', 'LeftFoot', 'LeftToeBase')


def read(*path):
    with open(os.path.join(*path), encoding='utf-8') as f:
        return json.load(f)


def orphans(clips):
    """the made clips no builder in the repository makes"""
    kinds = {c['key']: c['derive']['trade'] for c in clips if 'trade' in (c.get('derive') or {})}
    try:
        trade_clips.make(None, '', None)                       # a kind it has not: make() reads every *_clips.py for it first
    except KeyError:
        pass
    append_clips.load_builders([k for k in kinds.values() if k not in trade_clips.KINDS])
    return [key for key, k in kinds.items() if k not in trade_clips.KINDS]


def unknown_props(clips, props):
    """what a clip's 'hold' and 'two_hands' name that is no prop"""
    held = [(c['key'], p) for c in clips for ps in list((c.get('hold') or {}).values()) + [c.get('two_hands') or []] for p in ps]
    return sorted({f'{key}: {p}' for key, p in held if p not in props})


def measure(c, base, made):
    """how a clip stands: its length, the head's least height over the hips, how far a foot goes under the floor and both leave
    it (the floor is where the base clip's feet are), the most a joint turns in a frame, and how far apart the ends are"""
    def heights(clip, f):
        rig = mp._Rig(c, clip, f)
        P = rig.fk(rig.loc0)[1]
        return P[c.J['Head']][1] - P[c.J['Hips']][1], np.array([P[c.J[n]][1] for n in FEET])

    def turned(a, b):
        return float(np.degrees(2 * np.arccos(np.clip(np.abs((a * b).sum(-1)), 0, 1))).max())
    times, rots, hips = made
    q, floor = np.stack(list(rots.values())), heights(base, 0)[1]
    at = [heights(made, f) for f in range(len(times))]
    rise = np.array([feet - floor for _, feet in at])
    return {'seconds': float(times[-1]), 'head': min(h for h, _ in at), 'under': -rise.min(), 'off': rise.min(1).max(),
            'step': turned(q[:, 1:], q[:, :-1]), 'ends': turned(q[:, 0], q[:, -1]), 'gap': float(np.linalg.norm(hips[-1] - hips[0]))}


def wrong(m, loop, seconds):
    """what is not right about a clip so measured: {how it is wrong: the measure in words}"""
    return {what: words for what, ok, words in (
        ('too long', abs(m['seconds'] - seconds) < 0.02, f"it lasts {m['seconds']:.2f} s, not {seconds}"),
        ('head down', m['head'] > 0.35, f"the head comes to {m['head']:.2f} m over the hips"),
        ('under the floor', m['under'] < 0.03, f"a foot goes {m['under']:.3f} m under the floor"),
        ('off the floor', m['off'] < 0.03, f"both feet leave the floor by {m['off']:.3f} m"),
        ('with a joint flipped', m['step'] < 30, f"a joint turns {m['step']:.0f} degrees in a frame"),
        ('with its ends apart', not loop or (m['ends'] < 0.5 and m['gap'] < 0.002),
         f"its ends are {m['ends']:.1f} degrees and {m['gap']:.3f} m apart")) if not ok}


def faults(made):
    """the clip spoiled in each of the ways wrong() looks for"""
    times, rots, hips = made
    over, jump, half = dict(rots), dict(rots), len(times) // 2
    x, y, z, w = rots['Hips'].T
    over['Hips'] = np.stack([-y, x, w, -z], 1)                 # the whole body head down
    x, y, z, w = rots['LeftArm'][half]
    jump['LeftArm'] = rots['LeftArm'].copy()
    jump['LeftArm'][half] = w, z, -y, -x                       # one frame of the arm half a turn off
    return {'too long': (times * 1.1, rots, hips), 'head down': (times, over, hips), 'under the floor': (times, rots, hips - (0, 0.05, 0)),
            'off the floor': (times, rots, hips + (0, 0.05, 0)), 'with a joint flipped': (times, jump, hips),
            'with its ends apart': (times, {n: np.vstack([q[:-1], q[half:half + 1]]) for n, q in rots.items()}, hips)}


def one(job):
    """a clip made on a body, in a process of its own -> the clip, the body, what was measured, and the same for each fault"""
    body, key = job
    mp._curl = lambda c, S, style='fist': {}                   # the fingers' curl needs the body builder; nothing here reads it
    c, base = rig_test.load(body)
    made = trade_clips.make(c, key, base)
    return body, key, measure(c, base, made), {name: measure(c, base, bad) for name, bad in faults(made).items()}


def main():
    fails = []

    def check(ok, what):
        print(('ok   ' if ok else 'FAIL ') + what)
        if not ok:
            fails.append(what)

    clips = read(DATA, 'clips.json')['clips']
    lost = orphans(clips)
    check(not lost, f"clips.json: each of {sum('trade' in (c.get('derive') or {}) for c in clips)} made clips has its builder {lost or ''}".rstrip())
    mine = {k: trade_clips.KINDS.pop(k) for k in rtc.RINGSEA_THRONE_KINDS}
    lost = [c['key'] for c in clips if (c.get('derive') or {}).get('trade') in mine and c['derive']['trade'] not in trade_clips.KINDS]
    trade_clips.KINDS.update(mine)
    check(len(lost) == len(mine) == 14, f'clips.json: without ringsea_throne_clips.py the {len(lost)} it makes are missed')
    props = {p['id'] for p in read(DATA, 'props.json')['props']}
    native = read(ROOT, 'godot', 'data', 'characters', 'godot_native_props.json')
    props |= {p['id'] for p in native['props']}
    bad = unknown_props(clips, props)
    check(not bad, f"clips.json: every prop a clip holds is one of {len(props)} {bad or ''}".rstrip())
    check(len(unknown_props([{'key': 'x', 'hold': {'R': ['no_such_prop']}}], props)) == 1, 'clips.json: a prop that is none is caught')

    entries = {c['key']: c for c in clips if (c.get('derive') or {}).get('trade') in mine}
    seconds = {b: {m['name']: m['seconds'] for m in read(DATA, b, 'skeleton.json')['clips']} for b in rig_test.BODIES}
    caught = {}
    with concurrent.futures.ProcessPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
        for body, key, m, spoiled in pool.map(one, [(b, k) for k in entries for b in rig_test.BODIES]):
            loop, s = entries[key]['loop'], seconds[body][key]
            bad = wrong(m, loop, s)
            check(not bad, f"{body} {key}: {'; '.join(bad.values())}" if bad else f"{body} {key}: {s} s, the head {m['head']:.2f} m over the hips "
                  f"or more, the feet within {max(m['under'], m['off']):.3f} m of the floor, no joint turning over {m['step']:.0f} degrees a frame")
            for what, f in spoiled.items():
                if what != 'with its ends apart' or loop:      # only a loop's ends have to meet
                    caught.setdefault(what, []).append(what in wrong(f, loop, s))
    for what, got in caught.items():
        check(all(got), f'a clip {what} is caught, {sum(got)} of {len(got)}')
    print(f'test_made_clips: {len(fails)} failed' if fails else 'test_made_clips: all passed')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
