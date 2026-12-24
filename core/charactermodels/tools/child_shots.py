#!/usr/bin/env python3
"""The children's shots (CHILDREN.md, "Wired"): the kit's own figure and records, at each age, in idle, walk, sit and sleep.

    python tools/child_shots.py <out dir> [--gpu] [--pieces <a checkout's core/charactermodels/pieces>]

Builds <out>/kids.html from src/10-rig.js, src/50-figure.js (unpatched: rec.age and the figure's stature, hips and head
hooks are the kit's) and tools/child_shots.js, serves the pieces to it, and writes a shot per spec in SHOTS, plus
<out>/feet.json: per figure and clip the lowest skin point over the clip's length (feet on the floor: about 0; a sit or
a sleep lowers the body to the floor, so its lowest point is the seat of it) and each shot's measures.
"""
import asyncio, io, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
CM = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(CM))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

PIECES = os.path.join(CM, 'pieces')
OUTFIT = {'male': {'torso': 'beast_m_peasant_shirt', 'legs': 'beast_m_peasant_trousers', 'feet': 'beast_m_peasant_moccasins', 'hair': 'short02'},
          'female': {'torso': 'beast_f_peasant_shirt', 'legs': 'toigo_long_full_skirt', 'feet': 'toigo_flats', 'hair': 'ponytail01'}}
SHOTS = [
    {'name': '01-male-idle', 'title': 'Boys, idle: grown | 12, 8, 4 (rec.age: the kit\'s child targets, stature, hips, head)', 'body': 'mpfb_male', 'clip': 'idle', 't': 0.5},
    {'name': '02-female-idle', 'title': 'Girls, idle: grown | 12, 8, 4', 'body': 'mpfb_female', 'clip': 'idle', 't': 0.5},
    {'name': '03-male-walk', 'title': 'Boys, walk (0.3 s)', 'body': 'mpfb_male', 'clip': 'walk', 't': 0.3, 'yaw': 1.5708},
    {'name': '04-female-walk', 'title': 'Girls, walk (0.3 s): the long skirt', 'body': 'mpfb_female', 'clip': 'walk', 't': 0.3, 'yaw': 1.5708},
    {'name': '05-male-sit', 'title': 'Boys, sit on the ground: the hips motion scaled by the legs', 'body': 'mpfb_male', 'clip': 'sit', 't': 2.5, 'yaw': 1.5708},
    {'name': '06-female-sit', 'title': 'Girls, sit on the ground', 'body': 'mpfb_female', 'clip': 'sit', 't': 2.5, 'yaw': 1.5708},
    {'name': '07-male-sleep', 'title': 'Boys, sleep', 'body': 'mpfb_male', 'clip': 'sleep', 't': 3.0, 'yaw': 1.5708, 'height': 1.4, 'gap': 2.0},
    {'name': '08-female-sleep', 'title': 'Girls, sleep', 'body': 'mpfb_female', 'clip': 'sleep', 't': 3.0, 'yaw': 1.5708, 'height': 1.4, 'gap': 2.0},
]


def jload(p):
    with io.open(p, encoding='utf-8') as f:
        return json.load(f)


def page(out):
    rd = lambda p: io.open(p, encoding='utf-8').read()
    data = {'sliders': jload(os.path.join(CM, 'data', 'sliders.json')), 'posture': jload(os.path.join(CM, 'data', 'posture.json')),
            'clips': jload(os.path.join(CM, 'data', 'clips.json')), 'bodies': {}, 'outfit': OUTFIT}
    for kb in ('mpfb_male', 'mpfb_female'):
        data['bodies'][kb] = {'skeleton': jload(os.path.join(CM, 'data', kb, 'skeleton.json')), 'kit': jload(os.path.join(CM, 'data', kb, 'kit.json'))}
    html = ['<!DOCTYPE html><html><head><meta charset="utf-8"><title>Children</title>',
            '<style>html,body{margin:0;background:#d9d4c8;overflow:hidden}canvas{display:block}#lab{position:fixed;left:0;top:0;width:100%;font:13px sans-serif}'
            '.l{position:absolute;transform:translateX(-50%);text-align:center;white-space:nowrap;color:#222}</style></head><body><div id="lab"></div>',
            '<script>' + rd(os.path.join(CM, 'dist', 'three.min.js')) + '</script>',
            '<script>' + rd(os.path.join(CM, 'tools', 'vendor', 'GLTFLoader.r128.js')) + '</script>',
            '<script>' + rd(os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')) + '\n' + rd(os.path.join(CM, 'src', '10-rig.js')) + '\n'
            + rd(os.path.join(CM, 'src', '50-figure.js')) + '\nvar KIDS=' + json.dumps(data) + ';\n' + rd(os.path.join(HERE, 'child_shots.js')) + '</script></body></html>']
    os.makedirs(out, exist_ok=True)
    with io.open(os.path.join(out, 'kids.html'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(''.join(html))


async def shots(out, pieces, gpu):
    from playwright.async_api import async_playwright
    import harness
    origin = 'http://kids.local/'

    async def route(r):
        rel = r.request.url[len(origin):].split('?')[0]
        if rel == 'kids.html':
            return await r.fulfill(path=os.path.join(out, 'kids.html'), content_type='text/html')
        if rel.startswith('pieces/'):
            p = os.path.join(pieces, *rel[len('pieces/'):].split('/'))
            if os.path.exists(p):
                return await r.fulfill(path=p, content_type='application/octet-stream')
        await r.fulfill(status=404, body='')
    report = {'shots': {}, 'feet': {}}
    async with async_playwright() as p:
        args = harness.GL_ARGS if gpu else ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']
        br = await harness.launch_chromium(p, args)
        pg = await br.new_page(viewport={'width': 1600, 'height': 900})
        pg.on('console', lambda m: print('console', m.text) if m.type in ('error', 'warning') else None)
        pg.on('pageerror', lambda e: print('pageerror', e))
        await pg.route(origin + '**', route)
        await pg.goto(origin + 'kids.html')
        await pg.wait_for_function('window.KIDS_READY === true || window.KIDS_ERROR', timeout=600000)
        err = await pg.evaluate('window.KIDS_ERROR || null')
        if err:
            raise SystemExit('page: ' + err)
        for s in SHOTS:
            report['shots'][s['name']] = await pg.evaluate('(s) => window.KIDS_SHOW(s)', s)
            await pg.screenshot(path=os.path.join(out, s['name'] + '.png'))
            print('shot', s['name'])
        for clip in ('idle', 'walk', 'sit', 'sleep'):
            report['feet'][clip] = await pg.evaluate('(s) => window.KIDS_FEET(s)', {'clip': clip, 'body': 'both', 'n': 12})
            print('feet', clip)
        await br.close()
    with io.open(os.path.join(out, 'feet.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(report, f, indent=1)


if __name__ == '__main__':
    a = sys.argv[1:]
    out = a[0]
    page(out)
    asyncio.run(shots(out, a[a.index('--pieces') + 1] if '--pieces' in a else PIECES, '--gpu' in a))
