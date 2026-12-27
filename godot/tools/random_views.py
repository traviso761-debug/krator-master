#!/usr/bin/env python3
"""THE RANDOM-VIEW LOOK CHECK: does a world look right from places nobody chose?

Views are drawn by a seed among the places a player can stand (tests/qa/views/view_run.gd), spread over groups (street, near a
settlement, open country, by water, high ground) and hours. Two sets, never mixed in a number:
    fixed   the same poses every run, committed in tests/qa/views/<scene>.fixed.json: a drop means something changed
    fresh   a new draw every run, which nobody has tuned a scene against: how the world looks where nobody looked
A picture that could not be taken (ground that never loaded, nowhere to stand) is "couldn't check" and is counted, never scored.

    python godot/tools/random_views.py run --scene xanadu_open --out <dir>         both sets, on the rtx lane, then sheets and flags
    python godot/tools/random_views.py probe --scene esper --out <dir>             no pictures: are spots known to be bad refused here?
    python godot/tools/random_views.py pin --out <dir>                             commit-ready: this run's fixed views become THE fixed set
    python godot/tools/random_views.py pack --out <dir> [--out <dir2>] --pack <p>  pictures with anonymous ids, anchors mixed in, a rubric
    python godot/tools/random_views.py score --pack <p>                            reads <p>/scores.json; median, minimum, worst five
    python godot/tools/random_views.py replay --records <dir>/records.json --ids <id,id> --out <dir2>     the same poses again

Scoring is by someone who did not build the scene: a fresh subagent given the pack folder and nothing else (its RUBRIC.md says what
to do). The key that says which picture is which stays beside the pack, not in it. No picture leaves this machine.

The idea (a seeded postcard sampler with a replay record, a held-out set and a blind judge) is from the playdreams harness's
documentation (LeanEntropy/playdreams-harness, Apache-2.0); the code here is Krator's own.
"""
import argparse, json, os, random, re, secrets, statistics, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import kresult  # noqa: E402

VIEWS = os.path.join(ROOT, 'godot', 'tests', 'qa', 'views')
SCENE_ARGS = {'xanadu_open': ['--drawn']}
FIXED_SEED = 'krator-fixed-1'
GROUPS = ['street', 'near_settlement', 'open_country', 'water', 'high_ground']
RUBRIC = """# What to do

Each picture in this folder is a view from inside a game world, at a walking person's eye height, at some hour of the day or night.
You are told nothing else about them, and some are there to check the scoring. Look at every picture at full size, one at a time,
in the order of their names. Judge only what you can see.

Score each from 1 to 10 for one question: **if a player stood here, would this look like a finished place?**

| Score | Meaning |
|---|---|
| 9-10 | finished: ground, distance, objects and light all hold up |
| 7-8 | good, with a small fault a player might not notice |
| 5-6 | acceptable at a glance; a fault you would put on a list |
| 3-4 | plainly unfinished: bare or smeared ground, repeated texture, empty distance, things floating or cut |
| 1-2 | broken: missing ground, flat colour, something through the camera, nothing readable |

Look at: the **ground** near the feet (detail, not one flat colour or a visibly repeated tile); the **distance** (shape and haze,
no speckle, no hard edge where detail stops); **plants and buildings** (they stand on the ground, have mass and detail, are not all
one copy); the **light** (matches the hour; dark is fine at night, unreadable is not); the **view as a whole** (is there anything
to see from here).

Do not give credit for what a picture might be meant to show, and do not mark a bare place down for being a desert or a steppe if
its ground is convincing.

Write `scores.json` in this folder, one entry for every picture:

    {"v001": {"score": 6, "worst": "ground", "what": "one plain sentence: what is wrong, and where in the picture"}, ...}

`worst` is one of ground, distance, plants, buildings, light, view, none.
"""


def load(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def save(path, doc):
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent='\t', ensure_ascii=False)
        f.write('\n')


def key_of(scene):
    return os.path.splitext(os.path.basename(scene))[0]


def fixed_path(scene):
    return os.path.join(VIEWS, key_of(scene) + '.fixed.json')


# ------------------------------------------------------------------------------------------------ the run
def godot_cmd(a, sets, extra=()):
    harness = os.environ.get('KRATOR_HARNESS') or os.path.join(ROOT, 'tools', 'harness.py')
    lock = [sys.executable, harness, 'lock']
    # the job's name for the queue: in the environment, since a harness from before 2026-12-21 knows no --desc
    os.environ['KRATOR_GPU_DESC'] = a.desc or 'random views: %s (%s)' % (key_of(a.scene), ', '.join(s.split('=')[0] for s in sets))
    # pictures take the front of the rtx lane; a run without any is headless, on either lane, in turn
    dry = '--dry' in extra
    lock += [*(['--lane', 'auto'] if dry else ['--priority', '--lane', 'rtx']), '--stall', str(a.stall), '--']
    return lock + [a.godot, *(['--headless'] if dry else []), '--path', os.path.join(ROOT, 'godot'), '--resolution', a.size, '--script', 'res://tests/qa/random_views.gd', '--',
                   '--view-scene=' + a.scene, *SCENE_ARGS.get(a.scene, []), '--sets=' + ','.join(sets), '--view-out=' + os.path.abspath(a.out).replace(os.sep, '/'),
                   '--settle-s=%d' % a.settle, *extra]


# what a scene says when it runs on without a file it wanted: it still draws, with stand-ins or gaps, and looks wrong for it
GAPS = re.compile(r'LFS pointer|no card texture|its cards are hidden', re.I)


def gaps(lines):
    """the scene's own complaints of missing files, each once"""
    return list(dict.fromkeys(ln.strip()[:240] for ln in lines if GAPS.search(ln) and not ln.startswith(('KRESULT', 'random_views', "COULDN'T"))))


def go(cmd, out):
    """run it, its log to <out>/run.log and to the screen; the shared result's verdict"""
    os.makedirs(out, exist_ok=True)
    lines = []
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace')
    with open(os.path.join(out, 'run.log'), 'w', encoding='utf-8', newline='\n') as f:
        for ln in p.stdout:
            lines.append(ln)
            f.write(ln)
            if ln.startswith(('random_views', 'KRESULT', "COULDN'T", 'harness', 'gpu')):
                print(ln.rstrip(), flush=True)
    got = kresult.classify(p.wait(), ''.join(lines), True)
    gone, rec = gaps(lines), os.path.join(out, 'records.json')
    if gone:
        print("COULDN'T CHECK  the scene ran without files it wanted, so its pictures cannot be judged:\n  " + '\n  '.join(gone))
        if os.path.isfile(rec):
            save(rec, {**load(rec), 'missing': gone})
        if got[0] == 0:
            got = (kresult.COULDNT, 'the scene ran without %d files it wanted: %s' % (len(gone), gone[0]))
    return got


def cmd_run(a):
    sets = []
    if a.set in ('both', 'fixed'):
        f = fixed_path(a.scene)
        sets.append('fixed=@' + f.replace(os.sep, '/') if os.path.isfile(f) else 'fixed=' + FIXED_SEED)
        if not os.path.isfile(f):
            print('no fixed set is committed for %s yet: drawing one from seed %s (then: pin)' % (key_of(a.scene), FIXED_SEED))
    if a.set in ('both', 'fresh'):
        seed = a.seed or secrets.token_hex(6)
        sets.append('fresh=' + seed)
        print('fresh seed:', seed)
    got = go(godot_cmd(a, sets, ['--clusters=%d' % a.clusters]), a.out)
    print('run:', got)
    if os.path.isfile(os.path.join(a.out, 'records.json')):
        look(a.out)
    return got[0] if isinstance(got, tuple) else got


def cmd_probe(a):
    got = go(godot_cmd(a, ['probe=bad'], ['--dry']), a.out)
    print('probe:', got)
    return got[0] if isinstance(got, tuple) else got


def cmd_replay(a):
    doc = load(a.records)
    a.scene = doc['view_scene']
    got = go(godot_cmd(a, ['replay=@' + os.path.abspath(a.records).replace(os.sep, '/')], ['--ids=' + a.ids] if a.ids else []), a.out)
    print('replay:', got)
    src = os.path.dirname(os.path.abspath(a.records))
    for r in load(os.path.join(a.out, 'records.json'))['views'] if os.path.isfile(os.path.join(a.out, 'records.json')) else []:
        old = os.path.join(src, (r.get('replay_of') or {}).get('file') or '-')
        if r.get('file') and os.path.isfile(old):
            print('%s: feet %.2f m from the record, picture differs by %.1f of 255 on average' % (r['id'], r['moved_m'], differ(old, os.path.join(a.out, r['file']))))
    return got[0] if isinstance(got, tuple) else got


def differ(a, b):
    import numpy as np
    from PIL import Image
    x, y = (np.asarray(Image.open(p).convert('RGB').resize((320, 180)), dtype=float) for p in (a, b))
    return float(abs(x - y).mean())


# ------------------------------------------------------------------------------------------------ the flags
def flags(path, pitch, fov):
    """Cheap signs that a picture deserves a look: [(flag, how strongly)]. They point; they never score."""
    import numpy as np
    from PIL import Image
    rgb = np.asarray(Image.open(path).convert('RGB'), dtype=np.float32)
    h, w, _ = rgb.shape
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    out = []
    if lum.std() < 3.0:
        out.append(('blank', round(float(lum.std()), 1)))
    if float(np.percentile(lum, 95)) < 22.0:
        out.append(('black', round(float(np.percentile(lum, 95)), 1)))
    horizon = h / 2 * (1 + np.tan(pitch) / np.tan(np.radians(fov) / 2))
    # bare: the ground from well under the horizon down, in 24 px cells, has next to no contrast of its own
    top = int(min(max(horizon + h * 0.14, h * 0.45), h * 0.8))
    g = lum[top:]
    ch, cw = g.shape[0] // 24, w // 24
    cells = g[:ch * 24, :cw * 24].reshape(ch, 24, cw, 24).transpose(0, 2, 1, 3).reshape(ch * cw, -1)
    contrast = cells.std(axis=1) / (cells.mean(axis=1) + 8.0)
    bare = float((contrast < 0.022).mean())
    if bare > 0.45 and not any(f in ('blank', 'black') for f, _ in out):
        out.append(('bare ground', round(bare, 2)))
    # speckle: lone pixels far from the middle of their 3x3, in the band where the distance is
    a, b = int(max(horizon - h * 0.10, 1)), int(min(horizon + h * 0.10, h - 1))
    if b - a > 20:
        band = lum[a - 1:b + 1]
        nine = np.stack([band[1 + dy:band.shape[0] - 1 + dy, 1 + dx:w - 1 + dx] for dy in (-1, 0, 1) for dx in (-1, 0, 1)])
        lone = float((abs(nine[4] - np.median(nine, axis=0)) > 26.0).mean())
        if lone > 0.06:
            out.append(('speckle', round(lone, 3)))
    return out


def look(out):
    """flags into the records, and one contact sheet a set"""
    doc = load(os.path.join(out, 'records.json'))
    for r in doc['views']:
        if r.get('file'):
            r['flags'] = flags(os.path.join(out, r['file']), r['pitch'], r['fov'])
    save(os.path.join(out, 'records.json'), doc)
    for s in dict.fromkeys(r['set'] for r in doc['views']):
        print('sheet:', sheet(out, doc, s))
    print(coverage_text(doc))
    return doc


def hhmm(hour):
    return '%02d:%02d' % (int(hour) % 24, int(hour * 60) % 60)


def sheet(out, doc, set_name, scores=None):
    from PIL import Image, ImageDraw, ImageFont
    recs = [r for r in doc['views'] if r['set'] == set_name]
    groups = [g for g in GROUPS if any(r['group'] == g for r in recs)]
    cols = max([sum(r['group'] == g for r in recs) for g in groups] + [1])
    tw, th, cap = 480, 270, 44
    try:
        font = ImageFont.truetype('arial.ttf', 15)
    except OSError:
        font = ImageFont.load_default()
    im = Image.new('RGB', (cols * (tw + 6) + 6, 34 + len(groups) * (th + cap + 6)), (24, 24, 26))
    d = ImageDraw.Draw(im)
    d.text((8, 8), '%s, %s set, %s: %s' % (key_of(doc['scene']), set_name, doc['commit'] + (' + %d edited' % len(doc['edited']) if doc.get('edited') else ''), ' / '.join(groups)), (235, 235, 235), font)
    for row, g in enumerate(groups):
        for col, r in enumerate([r for r in recs if r['group'] == g]):
            x, y = 6 + col * (tw + 6), 34 + row * (th + cap + 6)
            if r.get('file'):
                im.paste(Image.open(os.path.join(out, r['file'])).convert('RGB').resize((tw, th)), (x, y))
            else:
                d.rectangle((x, y, x + tw, y + th), (60, 40, 40))
                why = r.get('unchecked', '')
                d.multiline_text((x + 10, y + 10), "COULDN'T CHECK\n" + '\n'.join(why[i:i + 58] for i in range(0, min(len(why), 400), 58)), (240, 210, 200), font)
            s = (scores or {}).get(r['id'])
            d.text((x + 2, y + th + 3), '%s%s  %s' % ('%s/10  ' % s['score'] if s else '', r['id'], hhmm(r['hour'])), (235, 235, 235), font)
            d.text((x + 2, y + th + 22), ('flag: ' + ', '.join(f for f, _ in r['flags']) if r.get('flags') else ('eclipse %d%%, ' % round(100 * r['eclipse']) if r.get('eclipse') else '') + str(r.get('near') or r.get('cluster_at', '')))[:62],
                   (240, 200, 90) if r.get('flags') else (165, 165, 165), font)
    path = os.path.join(out, 'sheet-%s-%s.jpg' % (key_of(doc['scene']), set_name))
    im.save(path, quality=86)
    return path


def coverage_text(doc):
    lines = ['| set | group | asked | taken | spots tried | spots refused |', '|---|---|---|---|---|---|']
    for s in dict.fromkeys(r['set'] for r in doc['views']):
        for g in GROUPS:
            rs = [r for r in doc['views'] if r['set'] == s and r['group'] == g]
            if rs:
                lines.append('| %s | %s | %d | %d | %d | %d |' % (s, g, len(rs), sum('file' in r for r in rs), sum(int(r.get('tries', 0)) for r in rs), sum(len(r.get('rejected', [])) for r in rs)))
    return '\n'.join(lines)


def cmd_pin(a):
    doc = load(os.path.join(a.out, 'records.json'))
    keep = ('id', 'scene', 'seed', 'cluster', 'group', 'band', 'hour', 'cluster_at', 'commit', 'scene_args', 'feet', 'eye', 'yaw', 'pitch', 'fov', 'near', 'set')
    recs = [{k: r[k] for k in keep if k in r} for r in doc['views'] if r['set'] == 'fixed' and r.get('file')]
    if not recs:
        print("couldn't pin: no fixed view was taken in", a.out)
        return kresult.COULDNT
    path = fixed_path(doc['view_scene'])
    save(path, {'format': doc['format'], 'version': doc['version'], 'view_scene': doc['view_scene'], 'views': recs})
    print('%d views pinned in %s' % (len(recs), os.path.relpath(path, ROOT).replace(os.sep, '/')))
    return 0


# ------------------------------------------------------------------------------------------------ the judge
def cmd_pack(a):
    """anonymous, shuffled, one size, no metadata; the key beside the pack"""
    from PIL import Image
    items = []
    for out in a.out:
        doc = load(os.path.join(out, 'records.json'))
        if doc.get('missing'):
            print("couldn't pack: %s was taken without files the scene wanted: %s" % (out, doc['missing'][0]))
            return kresult.COULDNT
        items += [{'file': os.path.abspath(os.path.join(out, r['file'])).replace(os.sep, '/'), 'id': r['id'], 'set': r['set'], 'group': r['group'], 'scene': key_of(doc['scene']),
                   'run': os.path.abspath(out).replace(os.sep, '/')} for r in doc['views'] if r.get('file')]
    views = len(items)
    anchors = load(os.path.join(a.anchors, 'anchors.json'))['anchors'] if a.anchors else []
    if {'good', 'bad'} - {x['expect'] for x in anchors}:
        print("couldn't pack: a pack needs known good and known bad pictures (--anchors <folder with anchors.json>)")
        return kresult.COULDNT
    items += [{'file': os.path.join(a.anchors, x['file']).replace(os.sep, '/'), 'anchor': x['expect'], 'why': x['why']} for x in anchors]
    if not views:
        print("couldn't pack: no picture was taken")
        return kresult.COULDNT
    if os.path.isdir(a.pack) and os.listdir(a.pack):
        print('the pack folder is not empty: ' + a.pack)
        return 2
    os.makedirs(a.pack, exist_ok=True)
    random.SystemRandom().shuffle(items)
    key = {}
    for i, it in enumerate(items, 1):
        name = 'v%03d' % i
        im = Image.open(it['file']).convert('RGB').resize((1280, 720), Image.LANCZOS)
        Image.frombytes('RGB', im.size, im.tobytes()).save(os.path.join(a.pack, name + '.jpg'), quality=92)
        key[name] = it
    with open(os.path.join(a.pack, 'RUBRIC.md'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(RUBRIC)
    save(a.pack.rstrip('/\\') + '.key.json', key)
    print('%d views and %d anchors in %s; the key is beside it' % (views, len(anchors), a.pack))
    return 0


def judge(key, scores):
    """(what is wrong with the scoring or None, {scene: {set: [entry]}}): every picture scored, and the anchors told apart"""
    missing = [k for k in key if not isinstance((scores.get(k) or {}).get('score'), (int, float)) or not 1 <= scores[k]['score'] <= 10]
    if missing:
        return 'not scored from 1 to 10: ' + ', '.join(missing), {}
    good = [scores[k]['score'] for k, v in key.items() if v.get('anchor') == 'good']
    bad = [scores[k]['score'] for k, v in key.items() if v.get('anchor') == 'bad']
    if not good or not bad:
        return 'no known good or no known bad picture was in the pack', {}
    if min(good) <= max(bad) or max(bad) > 5:
        return 'the scorer did not tell the known pictures apart (good %s, bad %s): score again with a fresh one' % (sorted(good), sorted(bad)), {}
    out = {}
    for k, v in key.items():
        if 'anchor' not in v:
            out.setdefault(v['scene'], {}).setdefault(v['set'], []).append({**v, 'pack_id': k, **{x: scores[k].get(x, '') for x in ('score', 'worst', 'what')}})
    return None, out


def cmd_score(a):
    pack = a.pack.rstrip('/\\')
    if not os.path.isfile(os.path.join(pack, 'scores.json')):
        print("couldn't score: %s/scores.json is not there yet" % pack)
        return kresult.COULDNT
    key, scores = load(pack + '.key.json'), load(os.path.join(pack, 'scores.json'))
    why, by = judge(key, scores)
    if why:
        print("couldn't score:", why)
        return kresult.COULDNT
    lines = ['# Random views: scores', '', 'Scored blind, 1 to 10. Known good pictures got %s, known bad %s.' % tuple(
        ', '.join(str(s) for s in sorted(scores[k]['score'] for k, v in key.items() if v.get('anchor') == w)) for w in ('good', 'bad')), '']
    for scene, sets in by.items():
        for s, es in sorted(sets.items()):
            es.sort(key=lambda e: (e['score'], e['id']))
            vals = [e['score'] for e in es]
            doc = load(os.path.join(es[0]['run'], 'records.json'))
            recs = {r['id']: r for r in doc['views']}
            unchecked = [r for r in doc['views'] if r['set'] == s and not r.get('file')]
            lines += ['## %s, %s set' % (scene, s), '', "Median **%g**, minimum **%g**, over %d views. Couldn't check: %d." % (statistics.median(vals), vals[0], len(vals), len(unchecked)), '',
                      '| group | views | median | minimum |', '|---|---|---|---|']
            for g in GROUPS:
                gv = [e['score'] for e in es if e['group'] == g]
                lines.append('| %s | %d | %s | %s |' % (g, len(gv), '%g' % statistics.median(gv) if gv else '-', min(gv) if gv else '-'))
            lines += ['', 'Worst five:', '', '| score | view | hour | what is wrong | flags |', '|---|---|---|---|---|']
            for e in es[:5]:
                r = recs[e['id']]
                lines.append('| %g | %s | %s | %s: %s | %s |' % (e['score'], e['id'], hhmm(r['hour']), e['worst'], e['what'].replace('|', '/'), ', '.join(f for f, _ in r.get('flags', [])) or '-'))
            lines += [''] + ["- couldn't check %s: %s" % (r['id'], r.get('unchecked')) for r in unchecked] + ['']
            sheet(es[0]['run'], doc, s, {e['id']: e for e in es})
    out = pack + '.report.md'
    with open(out, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(lines))
    save(pack + '.scores.json', by)
    print('\n'.join(lines))
    print('written:', out)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest='cmd', required=True)
    for n in ('run', 'replay', 'probe'):
        p = sub.add_parser(n)
        p.add_argument('--out', required=True)
        p.add_argument('--godot', default=os.environ.get('GODOT', 'godot'))
        p.add_argument('--size', default='1280x720')
        p.add_argument('--settle', type=int, default=600, help='seconds a place may take to load before it is "couldn\'t check"')
        p.add_argument('--stall', type=int, default=30, help='minutes without progress before the harness stops the run')
        p.add_argument('--desc', default='')
        if n == 'probe':
            p.add_argument('--scene', required=True)
        elif n == 'run':
            p.add_argument('--scene', required=True, help='xanadu_open, esper, or res://<town>.tscn')
            p.add_argument('--set', choices=('both', 'fixed', 'fresh'), default='both')
            p.add_argument('--seed', default='', help='a fresh set drawn before (its records.json names it)')
            p.add_argument('--clusters', type=int, default=3, help='places the views are gathered round: 5 views each')
        else:
            p.add_argument('--records', required=True)
            p.add_argument('--ids', default='')
    p = sub.add_parser('look')
    p.add_argument('--out', required=True)
    p = sub.add_parser('pin')
    p.add_argument('--out', required=True)
    p = sub.add_parser('pack')
    p.add_argument('--out', required=True, action='append')
    p.add_argument('--pack', required=True)
    p.add_argument('--anchors', default=os.path.join(VIEWS, 'anchors'))
    p = sub.add_parser('score')
    p.add_argument('--pack', required=True)
    a = ap.parse_args(argv)
    if a.cmd == 'look':
        look(a.out)
        return 0
    return {'run': cmd_run, 'probe': cmd_probe, 'replay': cmd_replay, 'pin': cmd_pin, 'pack': cmd_pack, 'score': cmd_score}[a.cmd](a)


if __name__ == '__main__':
    sys.exit(main())
