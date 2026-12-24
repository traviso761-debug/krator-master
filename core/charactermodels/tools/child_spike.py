#!/usr/bin/env python3
"""The child-bodies spike (CHILDREN.md, 2026-12-13): two ways to draw a town's children on the kit's bodies, side by side.

    blender -b --python tools/child_age_probe.py -- male <work>/male       # MPFB2's age macro: deltas per child age
    blender -b --python tools/child_age_probe.py -- female <work>/female
    python tools/child_spike.py pack <work> [--pieces <a checkout's core/charactermodels/pieces>]
    python tools/child_spike.py page <work>
    python tools/child_spike.py shots <work> <out dir> [--gpu]

pack: approach B. Appends the probe's ages (child:4, child:8, child:12, child:16) as targets to copies of the pieces'
      morph files (KMR1, make_mpfb.py pack_morphs) and to a copy of each body's kit (kit.morph.targets, morph_joints,
      and kit.morph.child: [[age, target]]). An item the probe fitted in MPFB keeps its own deltas; one it could not load
      (a community item this machine's Blender lacks) moves as its four nearest skin vertices move (inverse distance),
      and the error of that transfer is measured on the items it did fit. Writes <work>/overlay/ and <work>/report.json.
page: <work>/spike.html, the kit's own src/10-rig.js and src/50-figure.js (the figure, with hooks patched in at build
      time: fig.hipsScale scales a clip's hips motion, fig.hipsDrop lowers the hips' rest, fig.headScale sizes the face's
      points; fig.noPasses skips the passes after the clip, for debugging) and tools/child_spike.js.
      Options for shots (--opt JSON, window.SPIKE_OPTS): noPosture, bareTop, noHipsScale, eval (print an expression).
shots: Playwright; the page's pieces are served from the overlay, else from --pieces. A row per age: the adult, the adult
      scaled with a bigger head (approach A), the MPFB child (approach B), in idle, walk, sit and sleep.
Nothing in the kit or its pages changes: this is the evidence for CHILDREN.md.
"""
import asyncio, io, json, os, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
CM = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(CM))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import glbio                                     # noqa: E402
import make_mpfb as MM                           # noqa: E402

PIECES = os.path.join(CM, 'pieces')
CHIN = 732              # the MakeHuman base mesh's menton (chin's underside), by Blender index; the same on every body
OUTFIT = {'male': {'torso': 'elvs_crude_t-shirt_male', 'legs': 'cortu_cargo_pants', 'feet': 'toigo_mj_cloth_shoes', 'hair': 'short02',
                   'kilt': 'voth_m_trade_kilt'},
          'female': {'torso': 'joepal_crude_t-shirt_female', 'legs': 'cortu_cargo_pants', 'feet': 'toigo_flats', 'hair': 'bob02',
                     'kilt': 'voth_f_trade_skirt'}}


def jload(p):
    with io.open(p, encoding='utf-8') as fh:
        return json.load(fh)


def jdump(o, p):
    with io.open(p, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(o, fh, indent=1)


def glb_points(path, material=None):
    """{Blender index: rest position} of a piece's meshes (glTF axes), by _VIDX; with material, only the mesh that has it
    (each mesh counts its own indices from 0: the base's lashes are not its skin)"""
    j, b = glbio.read_glb(open(path, 'rb').read())
    out = {}
    for m in j['meshes']:
        if material and not any(j['materials'][p['material']]['name'] == material for p in m['primitives'] if 'material' in p):
            continue
        for p in m['primitives']:
            at = p['attributes']
            k = next((x for x in at if x.upper() == '_VIDX'), None)
            if not k:
                continue
            vid = np.rint(glbio.accessor(j, b, at[k]).reshape(-1)).astype(int)
            pos = glbio.accessor(j, b, at['POSITION']).reshape(-1, 3)
            for i, v in zip(vid, pos):
                out[int(i)] = v
    return out


def transfer(item_pts, skin_rest, skin_d, k=4):
    """an item's deltas per target from the skin's: each vertex moves as its k nearest skin vertices (inverse distance)"""
    n = max(item_pts) + 1
    P = np.zeros((n, 3))
    for i, v in item_pts.items():
        P[i] = v
    idx = np.array(sorted(item_pts))
    out = np.zeros((skin_d.shape[0], n, 3), np.float32)
    for s in range(0, len(idx), 512):
        q = idx[s:s + 512]
        d2 = ((P[q, None, :] - skin_rest[None, :, :]) ** 2).sum(-1)
        nn = np.argpartition(d2, k, axis=1)[:, :k]
        w = 1.0 / (np.sqrt(np.take_along_axis(d2, nn, 1)) + 1e-3)
        w /= w.sum(1, keepdims=True)
        out[:, q] = (skin_d[:, nn] * w[None, :, :, None]).sum(2)
    return out


def append_targets(buf, extra, t0):
    """a KMR1 file with targets t0, t0+1... added per entry: extra(entry index, used) -> targets x used x 3 or None"""
    ents = MM.unpack_morphs(buf)
    out = [b'KMR1', struct.pack('<H', len(ents))]
    q = lambda x: np.clip(np.rint(x / MM.UNIT), -32767, 32767).astype(np.int16).tobytes()
    for e, (mats, used, tg) in enumerate(ents):
        blocks = []
        for t, (idx, d) in sorted(tg.items()):
            if len(idx) == len(used) and np.array_equal(idx, used):
                blocks.append(struct.pack('<HI', t, 0x80000000) + q(d))
            else:
                blocks.append(struct.pack('<HI', t, len(idx)) + idx.astype(np.uint32).tobytes() + q(d))
        D = extra(e, used)
        if D is not None:
            for k in range(D.shape[0]):
                blocks.append(struct.pack('<HI', t0 + k, 0x80000000) + q(D[k]))
        name = '\n'.join(mats).encode()
        out.append(struct.pack('<H', len(name)) + name + struct.pack('<I', len(used)) + used.astype(np.uint32).tobytes()
                   + struct.pack('<H', len(blocks)) + b''.join(blocks))
    return b''.join(out)


def measures(P, J, bones):
    """metres: stature, head (crown to chin), heads tall, hip height, thigh, shin, upper arm, forearm, shoulders"""
    jn = lambda n: J[bones.index('mixamorig:' + n)]
    d = lambda a, b: float(np.linalg.norm(jn(a) - jn(b)))
    S = P[:13380]
    top, low = float(S[:, 1].max()), float(S[:, 1].min())
    return {'stature': top - low, 'head': top - float(P[CHIN, 1]), 'heads_tall': (top - low) / (top - float(P[CHIN, 1])),
            'hip_height': float(jn('LeftUpLeg')[1]) - low, 'leg_share': (float(jn('LeftUpLeg')[1]) - low) / (top - low),
            'thigh': d('LeftUpLeg', 'LeftLeg'), 'shin': d('LeftLeg', 'LeftFoot'), 'upper_arm': d('LeftArm', 'LeftForeArm'),
            'forearm': d('LeftForeArm', 'LeftHand'), 'shoulders': d('LeftArm', 'RightArm'),
            'torso': float(jn('Neck')[1] - jn('Hips')[1])}


def pack(work, pieces):
    report = {}
    for body in ('male', 'female'):
        z = np.load(os.path.join(work, body, 'child_morphs.npz'))
        ages = [int(t.split(':')[1]) for t in z['targets']]
        bones = list(z['bones'])
        kb = 'mpfb_' + body
        kit = jload(os.path.join(CM, 'data', kb, 'kit.json'))
        skel = jload(os.path.join(CM, 'data', kb, 'skeleton.json'))
        T0 = len(kit['morph']['targets'])
        src, dst = os.path.join(pieces, kb), os.path.join(work, 'overlay', kb)
        os.makedirs(dst, exist_ok=True)
        skin_rest, skin_d = z['p_base'][:13380], z['d_base'][:, :13380]
        # does the probe's adult agree with the pieces' base? (the same body: every skin vertex within a millimetre)
        bp = glb_points(os.path.join(src, 'base.glb'), kit['base_material'])
        ii = np.array([i for i in sorted(bp) if i < 13380])
        base_err = float(np.abs(np.array([bp[i] for i in ii]) - skin_rest[ii]).max())
        # the base: skin, brows, lashes, eyes (entries in that order, as the probe's _always)
        keys = ['base', '_always0', '_always1', '_always2']

        def base_extra(e, used):
            return z['d_' + keys[e]][:, used] if e < len(keys) else None
        open(os.path.join(dst, 'base.morph.bin'), 'wb').write(append_targets(open(os.path.join(src, 'base.morph.bin'), 'rb').read(), base_extra, T0))
        fitted = set(z['items'])
        errs = {}
        for slot, iid in OUTFIT[body].items():
            pts = glb_points(os.path.join(src, iid + '.glb'))
            D = transfer(pts, skin_rest, skin_d)
            if iid in fitted:          # MPFB's own fit, and how far the transfer is from it
                true = z['d_' + iid]
                ix = np.array(sorted(pts))
                err = np.linalg.norm(D[:, ix] - true[:, ix], axis=2)
                errs[iid] = {'max_cm': round(float(err.max()) * 100, 2), 'mean_cm': round(float(err.mean()) * 100, 2),
                             'p95_cm': round(float(np.percentile(err, 95)) * 100, 2)}
                D = true
            how = 'mpfb' if iid in fitted else 'transfer'
            open(os.path.join(dst, iid + '.morph.bin'), 'wb').write(
                append_targets(open(os.path.join(src, iid + '.morph.bin'), 'rb').read(), lambda e, used: D[:, used] if e == 0 else None, T0))
            report.setdefault(body, {}).setdefault('items', {})[iid] = how
        # the kit: the targets, the joints they move (skeleton.json order, by name), and the age knots
        names = [j['name'] for j in skel['joints']]
        for k, a in enumerate(ages):
            kit['morph']['targets'].append('child:%d' % a)
            rows = []
            for bi, bn in enumerate(bones):
                n = bn.replace('mixamorig:', '')
                if n in names:
                    d = z['d_joints'][k, bi]
                    if np.abs(d).max() > 1e-5:
                        rows.append([names.index(n)] + [round(float(x), 5) for x in d])
            kit['morph']['morph_joints'][str(T0 + k)] = rows
        kit['morph']['child'] = [[a, T0 + k] for k, a in enumerate(ages)]
        # the capsules the arms, legs and cloth are kept out of (skeleton.json colliders: r + weight x dr per target):
        # the child targets' dr, measured as make_mpfb.py measures every target's. Without them a 4-year-old's trunk
        # keeps the man's capsules and bodyFix holds the arms out from it
        rig = MM.mp.load(os.path.join(src, 'base.glb'))
        fake = {'targets': np.array(['child:%d' % a for a in ages]), 'bones': z['bones'], 'd_base': z['d_base'], 'd_joints': z['d_joints']}
        cols = MM.colliders(rig, {n: i for i, n in enumerate(rig.joints)}, os.path.join(src, 'base.glb'), fake)
        assert len(cols) == len(skel['colliders'])
        for c0, c1 in zip(skel['colliders'], cols):
            assert c0['a'] == c1['a'] and c0['b'] == c1['b'] and abs(c0['r'] - c1['r']) < 1e-3
            c0.setdefault('dr', {}).update({str(T0 + int(t)): v for t, v in c1['dr'].items()})
        jdump(skel, os.path.join(work, 'overlay', kb + '.skeleton.json'))
        # the arms the probe's rig lacks (Left2..., the second pair) follow their mirror on the first pair
        jdump(kit, os.path.join(work, 'overlay', kb + '.kit.json'))
        # proportions per age, MPFB's body
        M = {'25': measures(z['p_base'], z['p_joints'], bones)}
        for k, a in enumerate(ages):
            M[str(a)] = measures(z['p_base'] + z['d_base'][k], z['p_joints'] + z['d_joints'][k], bones)
        report[body].update({'base_vs_pieces_mm': round(base_err * 1000, 2), 'transfer_error': errs, 'measures': M, 'targets_from': T0})
    jdump(report, os.path.join(work, 'report.json'))
    for body in report:
        print(body, 'base vs pieces %.2f mm' % report[body]['base_vs_pieces_mm'], 'transfer error', report[body]['transfer_error'])
        for a, m in report[body]['measures'].items():
            print('  %3s  ' % a + '  '.join('%s %.3f' % (k, v) for k, v in m.items()))


PATCHES = [
    # the clip's hips motion scaled to the legs (a child's sit drops half as far) and the rest lowered (approach A's legs)
    ("      p.addScaledVector(hV.fromArray(it.evaluate(a.time)).sub(hR), w);",
     "      p.addScaledVector(hV.fromArray(it.evaluate(a.time)).sub(hR), w * (self.hipsScale == null ? 1 : self.hipsScale));"),
    # (debugging: fig.noPasses skips the passes after the clip)
    ("  function afterClip(dt){ posture();", "  function afterClip(dt){ if(self.noPasses) return; posture();"),
    ("    hR.fromArray(J[byName.Hips].t); p.copy(hR);",
     "    hR.fromArray(J[byName.Hips].t); p.copy(hR); p.y -= self.hipsDrop || 0;"),
]


# the face's points (the skull's keep-out ball, a cup at the lips) are in the adult's metres from the head joint times
# kit.scale and the group's scale: a morphed child keeps scale 1, so it needs the head's own factor (fig.headScale)
FACE_U = ("    var u = self.group.getWorldScale(cS).x * SCALE;\n    self.headBone.getWorldQuaternion(fQ);",
          "    var u = self.group.getWorldScale(cS).x * SCALE * (self.headScale == null ? 1 : self.headScale);\n    self.headBone.getWorldQuaternion(fQ);")


def page(work):
    rd = lambda p: io.open(p, encoding='utf-8').read()
    fig = rd(os.path.join(CM, 'src', '50-figure.js'))
    for a, b in PATCHES + [FACE_U]:
        assert fig.count(a) == 1, a
        fig = fig.replace(a, b)
    data = {'sliders': jload(os.path.join(CM, 'data', 'sliders.json')), 'posture': jload(os.path.join(CM, 'data', 'posture.json')),
            'clips': jload(os.path.join(CM, 'data', 'clips.json')), 'bodies': {}, 'report': jload(os.path.join(work, 'report.json')),
            'outfit': OUTFIT}
    for body in ('male', 'female'):
        kb = 'mpfb_' + body
        data['bodies'][kb] = {'skeleton': jload(os.path.join(work, 'overlay', kb + '.skeleton.json')),
                              'kit': jload(os.path.join(work, 'overlay', kb + '.kit.json'))}
    html = ['<!DOCTYPE html><html><head><meta charset="utf-8"><title>Child bodies spike</title>',
            '<style>html,body{margin:0;background:#d9d4c8;overflow:hidden}canvas{display:block}#lab{position:fixed;left:0;top:0;width:100%;font:13px sans-serif}'
            '.l{position:absolute;transform:translateX(-50%);text-align:center;white-space:nowrap;color:#222}</style></head><body><div id="lab"></div>',
            '<script>' + rd(os.path.join(CM, 'dist', 'three.min.js')) + '</script>',
            '<script>' + rd(os.path.join(CM, 'tools', 'vendor', 'GLTFLoader.r128.js')) + '</script>',
            '<script>' + rd(os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')) + '\n' + rd(os.path.join(CM, 'src', '10-rig.js')) + '\n'
            + fig + '\nvar SPIKE=' + json.dumps(data) + ';\n' + rd(os.path.join(HERE, 'child_spike.js')) + '</script></body></html>']
    with io.open(os.path.join(work, 'spike.html'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(''.join(html))
    print('page', os.path.join(work, 'spike.html'), os.path.getsize(os.path.join(work, 'spike.html')) // 1024, 'KB')


async def shots(work, out, pieces, gpu, opts=None, only=None):
    from playwright.async_api import async_playwright
    import harness
    os.makedirs(out, exist_ok=True)
    origin = 'http://spike.local/'

    async def route(r):
        rel = r.request.url[len(origin):].split('?')[0]
        if rel == 'spike.html':
            return await r.fulfill(path=os.path.join(work, 'spike.html'), content_type='text/html')
        if rel.startswith('pieces/'):
            k = rel[len('pieces/'):]
            for base in (os.path.join(work, 'overlay'), pieces):
                p = os.path.join(base, *k.split('/'))
                if os.path.exists(p):
                    return await r.fulfill(path=p, content_type='application/octet-stream')
        await r.fulfill(status=404, body='')
    specs = json.load(open(os.path.join(HERE, 'child_spike_shots.json'), encoding='utf-8'))
    async with async_playwright() as p:
        args = harness.GL_ARGS if gpu else ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']
        br = await harness.launch_chromium(p, args)
        pg = await br.new_page(viewport={'width': 1600, 'height': 900})
        pg.on('console', lambda m: print('console', m.text) if m.type in ('error', 'warning') else None)
        pg.on('pageerror', lambda e: print('pageerror', e))
        await pg.route(origin + '**', route)
        if opts:
            await pg.add_init_script('window.SPIKE_OPTS = ' + json.dumps(opts) + ';')
        await pg.goto(origin + 'spike.html')
        await pg.wait_for_function('window.SPIKE_READY === true || window.SPIKE_ERROR', timeout=600000)
        err = await pg.evaluate('window.SPIKE_ERROR || null')
        if err:
            raise SystemExit('page: ' + err)
        if opts and opts.get('eval'):
            print('eval', await pg.evaluate(opts['eval']))
            return await br.close()
        meas = await pg.evaluate('window.SPIKE_MEASURE()')
        jdump(meas, os.path.join(out, 'measures-page.json'))
        for s in specs:
            if only and s['name'] not in only:
                continue
            await pg.evaluate('(s) => window.SPIKE_SHOW(s)', s)
            await pg.screenshot(path=os.path.join(out, s['name'] + '.png'))
            print('shot', s['name'])
        await br.close()


if __name__ == '__main__':
    a = sys.argv[1:]
    pieces = a[a.index('--pieces') + 1] if '--pieces' in a else PIECES
    if a[0] == 'pack':
        pack(a[1], pieces)
    elif a[0] == 'page':
        page(a[1])
    elif a[0] == 'shots':
        asyncio.run(shots(a[1], a[2], pieces, '--gpu' in a, json.loads(a[a.index('--opt') + 1]) if '--opt' in a else None,
                          a[a.index('--only') + 1].split(',') if '--only' in a else None))
