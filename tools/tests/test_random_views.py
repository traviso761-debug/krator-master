#!/usr/bin/env python3
"""godot/tools/random_views.py away from Godot: the flags point at what they name and not at a good picture; a pack is anonymous
and holds the anchors; a score is refused when a picture is unscored or the scorer cannot tell the known pictures apart; a set
with no picture is never a score. (The sampler's own test is godot/tests/qa/random_views_test.gd.)

    python3 tools/tests/test_random_views.py
"""
import contextlib, io, json, os, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [os.path.join(ROOT, 'tools'), os.path.join(ROOT, 'godot', 'tools')]
import kresult, random_views as rv  # noqa: E402

try:
    import numpy as np
    from PIL import Image
except ImportError as e:
    R = kresult.Result('test_random_views')
    R.couldnt('no %s here' % e.name)
    sys.exit(R.finish())

R = kresult.Result('test_random_views')
rng = np.random.default_rng(1)


def scene(ground=18.0, speck=0.0, sky=(140, 170, 205), lum=1.0):
    """a 1280x720 stand-in for a view: sky, a horizon in the middle, ground of a given roughness"""
    a = np.zeros((720, 1280, 3), dtype=np.float32)
    a[:360] = sky
    small = rng.normal(0, ground, (90, 320))
    a[360:] = np.array([120, 105, 80]) + np.kron(small, np.ones((4, 4)))[..., None]
    hit = rng.random((720, 1280)) < speck
    hit[:300] = hit[420:] = False
    a[hit] = 250
    return Image.fromarray(np.clip(a * lum, 0, 255).astype('uint8'))


def quiet(fn, *a):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        code = fn(*a)
    return code, buf.getvalue()


with tempfile.TemporaryDirectory() as tmp:
    def flagged(im):
        p = os.path.join(tmp, 'x.png')
        im.save(p)
        return [f for f, _ in rv.flags(p, 0.0, 66.0)]
    R.ok('a good picture raises no flag', flagged(scene()) == [], str(flagged(scene())))
    R.ok('ground of one flat colour is flagged', flagged(scene(ground=0.3)) == ['bare ground'], str(flagged(scene(ground=0.3))))
    R.ok('speckle at the horizon is flagged', flagged(scene(speck=0.12)) == ['speckle'], str(flagged(scene(speck=0.12))))
    R.ok('a black picture is flagged black', 'black' in flagged(scene(lum=0.05)))
    R.ok('an empty picture is flagged blank', 'blank' in flagged(Image.new('RGB', (1280, 720), (90, 90, 90))))

    # a run of three views, one of them never loaded
    out = os.path.join(tmp, 'run')
    os.makedirs(out)
    views = []
    for i, g in enumerate(['street', 'water', 'high_ground']):
        r = {'id': 'fresh-c0-' + g, 'set': 'fresh', 'group': g, 'hour': 12.5, 'pitch': 0.0, 'yaw': 0.0, 'fov': 66.0, 'tries': 4, 'rejected': [{'at': None, 'why': 'underwater (2 m)'}], 'feet': [0, 0, 0]}
        if i < 2:
            r['file'] = r['id'] + '.png'
            scene().save(os.path.join(out, r['file']))
        else:
            r['unchecked'] = 'never loaded in 600 s: the plants are still being placed'
        views.append(r)
    rv.save(os.path.join(out, 'records.json'), {'format': 'krator-random-views', 'version': 1, 'scene': 'res://esper.tscn', 'view_scene': 'esper', 'commit': 'abc', 'views': views})
    _, said = quiet(rv.look, out)
    R.ok('the coverage table counts what was asked and what was taken', '| fresh | high_ground | 1 | 0 |' in said and '| fresh | water | 1 | 1 |' in said)
    R.ok('a contact sheet is made for the set', os.path.isfile(os.path.join(out, 'sheet-esper-fresh.jpg')))

    # a scene that ran on without its textures: exit 0, every picture there, and nothing to be judged
    gap = os.path.join(tmp, 'gap')
    os.makedirs(gap)
    rv.save(os.path.join(gap, 'records.json'), {'scene': 'res://esper.tscn', 'view_scene': 'esper', 'views': views[:1]})
    fake = "print('%s'); print('KRESULT {\"checked\": 1, \"failed\": 0, \"name\": \"random_views\", \"outcome\": \"pass\", \"why\": []}')"
    warn = 'WARNING: KLPLANT: sheet biomes/x/tex/willow.webp missing (an LFS pointer? git lfs pull)'
    got, said = quiet(rv.go, [sys.executable, '-c', fake % warn], gap)
    R.ok("a scene that ran without a texture is couldn't check, and says which", got[0] == kresult.COULDNT and 'willow' in got[1] and rv.load(os.path.join(gap, 'records.json')).get('missing') == [warn], str(got))
    got, _ = quiet(rv.go, [sys.executable, '-c', fake % 'the plants are up'], os.path.join(tmp, 'nogap'))
    R.ok('negative: a scene with all its files passes', got[0] == 0, str(got))
    code, said = quiet(rv.main, ['pack', '--out', gap, '--pack', os.path.join(tmp, 'gp')])
    R.ok('pack refuses pictures taken without files', code == kresult.COULDNT and 'willow' in said)

    anchors = os.path.join(tmp, 'anchors')
    os.makedirs(anchors)
    pack = os.path.join(tmp, 'pack')
    rv.save(os.path.join(anchors, 'anchors.json'), {'anchors': [{'file': 'g.png', 'expect': 'good', 'why': 'x'}]})
    scene().save(os.path.join(anchors, 'g.png'))
    scene(ground=0.1).save(os.path.join(anchors, 'b.png'))
    R.ok('negative: a pack with no known bad picture is refused', quiet(rv.main, ['pack', '--out', out, '--pack', pack, '--anchors', anchors])[0] == kresult.COULDNT)
    rv.save(os.path.join(anchors, 'anchors.json'), {'anchors': [{'file': 'g.png', 'expect': 'good', 'why': 'x'}, {'file': 'b.png', 'expect': 'bad', 'why': 'y'}]})
    code, _ = quiet(rv.main, ['pack', '--out', out, '--pack', pack, '--anchors', anchors])
    names = sorted(os.listdir(pack))
    R.ok('a pack holds only numbered pictures and the rubric', code == 0 and names == ['RUBRIC.md', 'v001.jpg', 'v002.jpg', 'v003.jpg', 'v004.jpg'], str(names))
    key = rv.load(pack + '.key.json')

    def score(of):
        rv.save(os.path.join(pack, 'scores.json'), of)
        return quiet(rv.main, ['score', '--pack', pack])
    R.ok('negative: no scores yet is couldn\'t check', quiet(rv.main, ['score', '--pack', pack])[0] == kresult.COULDNT)
    s = {k: {'score': {'good': 9, 'bad': 2}.get(v.get('anchor'), 4 if v.get('group') == 'water' else 7), 'worst': 'ground', 'what': 'smeared'} for k, v in key.items()}
    code, said = score(s)
    R.ok('median, minimum and what was not checked are reported', code == 0 and 'Median **5.5**, minimum **4**, over 2 views. Couldn\'t check: 1.' in said, said[:0])
    R.ok('the worst view is named first', said.index('fresh-c0-water') < said.index('fresh-c0-street'))
    part = dict(list(s.items())[1:])
    R.ok('negative: a picture left unscored is refused', score(part)[0] == kresult.COULDNT)
    R.ok('negative: a scorer who likes the known bad picture is refused', score({k: {'score': 8} for k in s})[0] == kresult.COULDNT)
sys.exit(R.finish())
