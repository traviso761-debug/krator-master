"""python3 tools/append_clips.py [--pieces <dir>] [--kinds <module>] [<key> ...]: made clips (data/clips.json entries with derive
{'trade': kind, 'from': base}) built and written into each body's existing anims.glb, every other clip kept byte for byte,
and the bodies' skeleton.json clip lists updated (the giant takes the man's). For adding a few made clips where a full
`make_mpfb.py anims` rebuild cannot run: the sources it retargets (donors, the Meshy and UAL packs) are not on this
machine, or anims.glb holds clips other tools wrote straight into it (godot/tools/build_*_character_clips.py), which a
rebuild from clips.json alone would drop. The base clip is read from the anims.glb itself, already retargeted.

--pieces: the folder holding mpfb_male/ and mpfb_female/ (base.glb, anims.glb); default godot/data/characters/pieces,
the copy the Godot twin loads (core/charactermodels/pieces where the browser labs' pieces are). Then bring the Godot side's
data in step: python3 godot/tools/sync_core.py --take core skeleton clips.

--kinds <m>: every clips.json entry whose derive 'trade' kind is in tools/<m>_clips.py's <M>_KINDS, so one command brings a
fresh checkout's pieces up to the committed clips. The Xanadu build's ten (2026-12-05), after the pieces are linked
(godot/tools/link_pieces.py):
    python3 core/charactermodels/tools/append_clips.py --kinds xanadu
It rebuilds clips already there in place, so it can be run again; the skeleton.json it writes comes out the same.

A clip made by a builder of its own (godot/tools/build_*_character_clips.py) is made again here by its key too, in its place:
the builder's own run makes all of its clips again and moves them to the end of clips.json and the skeleton.json files."""
import glob
import importlib.util
import json
import os
import struct
import sys

import numpy as np

import glbio
import make_pieces as mp
import trade_clips

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO = os.path.dirname(os.path.dirname(HERE))


def read_clip(j, b, name):
    """a clip of an anims.glb as make_pieces holds one: (times, {joint: quaternions}, hips positions)"""
    nodes = j['nodes']
    a = next((x for x in j['animations'] if x['name'] == name), None)
    if a is None:
        raise KeyError(f'{name} is not in anims.glb')
    times, rots, hips = None, {}, None
    for ch in a['channels']:
        s = a['samplers'][ch['sampler']]
        if times is None:
            times = glbio.accessor(j, b, s['input']).astype(np.float64).reshape(-1)
        v = glbio.accessor(j, b, s['output']).astype(np.float64)
        nm = nodes[ch['target']['node']]['name']
        if ch['target']['path'] == 'rotation':
            rots[nm] = v
        elif nm == 'Hips':
            hips = v
    return times, rots, hips


def load_builders(kinds):
    """the kinds of a builder under godot/tools, each a function of the builder named after its clip, into trade_clips.KINDS"""
    for p in sorted(glob.glob(os.path.join(REPO, 'godot', 'tools', 'build_*_character_clips.py'))):
        with open(p, encoding='utf-8') as f:
            src = f.read()
        mine = [k for k in kinds if f'\ndef {k}(' in src]
        if mine:
            spec = importlib.util.spec_from_file_location(os.path.basename(p)[:-3], p)
            mod = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(mod)
            trade_clips.KINDS.update({k: getattr(mod, k) for k in mine})


def build(c, entry, j, b):
    spec = entry['derive']
    if 'trade' not in spec:
        raise ValueError(f"{entry['key']}: only derive 'trade' clips are appended here")
    times, rots, hips = trade_clips.make(c, spec['trade'], read_clip(j, b, spec.get('from', 'idle')))
    speed = None
    if entry['loop'] and len(times) > 1 and times[-1] > 0:
        drift = hips[-1] - hips[0]
        if np.linalg.norm(drift) > 0.02:                       # in place, its drift kept as a speed (as write_anims does)
            hips = hips - np.outer(times / times[-1], drift)
            speed = [round(float(x), 3) for x in drift / times[-1]]
    assert len(times) >= 2 and np.all(np.diff(times) > 0), entry['key']
    for nm, q in rots.items():
        assert np.all(np.isfinite(q)) and np.all(np.abs(np.linalg.norm(q, axis=1) - 1) < 1e-3), (entry['key'], nm)
    assert np.all(np.isfinite(hips)), entry['key']
    return times, rots, hips, speed


def append(pieces, body, entries):
    pd = os.path.join(pieces, 'mpfb_' + body)
    c = mp.load(os.path.join(pd, 'base.glb'))
    path = os.path.join(pd, 'anims.glb')
    j, b = glbio.read_glb(open(path, 'rb').read())
    keys = {e['key'] for e in entries}
    g = glbio.GlbWriter()
    nodes = j['nodes']
    by = {n.get('name', ''): i for i, n in enumerate(nodes) if i > 0}
    anims = []
    for a in j['animations']:                                  # every other clip copied as it is
        if a['name'] in keys:
            continue
        chans, samps, ins = [], [], {}
        for ch in a['channels']:
            so = a['samplers'][ch['sampler']]
            if so['input'] not in ins:
                ins[so['input']] = g.acc(glbio.accessor(j, b, so['input']).astype(np.float32).reshape(-1), 'SCALAR', minmax=True)
            v = glbio.accessor(j, b, so['output']).astype(np.float32)
            samps.append({'input': ins[so['input']], 'output': g.acc(v, 'VEC4' if ch['target']['path'] == 'rotation' else 'VEC3'),
                          'interpolation': so.get('interpolation', 'LINEAR')})
            chans.append({'sampler': len(samps) - 1, 'target': dict(ch['target'])})
        anims.append({'name': a['name'], 'channels': chans, 'samplers': samps})
    meta = []
    for e in entries:
        times, rots, hips, speed = build(c, e, j, b)
        ia = g.acc(times.astype(np.float32), 'SCALAR', minmax=True)
        chans, samps = [], []
        for nm, q in rots.items():
            samps.append({'input': ia, 'output': g.acc(q.astype(np.float32), 'VEC4'), 'interpolation': 'LINEAR'})
            chans.append({'sampler': len(samps) - 1, 'target': {'node': by[nm], 'path': 'rotation'}})
        samps.append({'input': ia, 'output': g.acc(hips.astype(np.float32), 'VEC3'), 'interpolation': 'LINEAR'})
        chans.append({'sampler': len(samps) - 1, 'target': {'node': by['Hips'], 'path': 'translation'}})
        anims.append({'name': e['key'], 'channels': chans, 'samplers': samps})
        m = {'name': e['key'], 'label': e['label'], 'group': e['group'], 'seconds': round(float(times[-1]), 2), 'loop': e['loop']}
        if speed:
            m['root_speed'] = speed
        meta.append(m)
    g.j['nodes'], g.j['animations'] = nodes, anims
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    out = g.bytes()
    assert struct.unpack_from('<III', out, 0)[0] == 0x46546C67
    tmp = path + '.tmp'
    open(tmp, 'wb').write(out)
    os.replace(tmp, path)                                      # a new file, never a write through a hard link
    for sk_body in (['mpfb_male', 'mpfb_giant'] if body == 'male' else ['mpfb_' + body]):
        sp = os.path.join(HERE, 'data', sk_body, 'skeleton.json')
        if not os.path.exists(sp):
            continue
        sk = json.load(open(sp, encoding='utf-8'))
        old = {x['name']: i for i, x in enumerate(sk['clips'])}
        for m in meta:
            if m['name'] in old:
                sk['clips'][old[m['name']]] = m
            else:
                sk['clips'].append(m)
        with open(sp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(json.dumps(sk, indent=1, ensure_ascii=False) + '\n')     # the file's own form: a rewrite moves no byte
    print(f'mpfb_{body}: {len(anims)} clips, {len(out) / 2 ** 20:.1f} MiB; wrote {[m["name"] for m in meta]}')


def main(argv):
    pieces = os.path.join(REPO, 'godot', 'data', 'characters', 'pieces')
    if '--pieces' in argv:
        k = argv.index('--pieces')
        pieces = argv[k + 1]
        argv = argv[:k] + argv[k + 2:]
    clips = {d['key']: d for d in json.load(open(os.path.join(HERE, 'data', 'clips.json'), encoding='utf-8'))['clips']}
    if '--kinds' in argv:                                      # every made clip of a kinds module, e.g. --kinds xanadu
        k = argv.index('--kinds')
        mod = __import__(argv[k + 1] + '_clips')
        table = getattr(mod, argv[k + 1].upper() + '_KINDS')
        argv = argv[:k] + argv[k + 2:] + [d['key'] for d in clips.values()
                                          if d.get('derive', {}).get('trade') in table and d['key'] not in argv]
    missing = [k for k in argv if k not in clips]
    if missing or not argv:
        sys.exit(f'append_clips: no clips.json entry for {missing}' if missing else __doc__)
    load_builders([clips[k].get('derive', {}).get('trade') for k in argv])
    for body in ('male', 'female'):
        append(pieces, body, [clips[k] for k in argv])


if __name__ == '__main__':
    main(sys.argv[1:])
