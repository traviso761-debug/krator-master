#!/usr/bin/env python3
"""Verify the Eastern Highlands plateau open-world region (openworld/ehighlands).

    python3 openworld/ehighlands/verify.py openworld/ehighlands/dist/ehighlands.html --assert [--views 0,1] [--out DIR]
    python3 openworld/ehighlands/verify.py openworld/ehighlands/dist/ehighlands.html --list

On the GPU (KRATOR_GL=gpu, under tools/harness.py lock) the harness's universal asserts name the renderer. The checks:
  - the page builds and its error panel stays empty;
  - the region's towns and villages (data/region.json "settlements": Guari and the Hill Talei clans') are the sites the
    world carries (WORLD_DATA.meta.sites);
  - the world's own probe checks (core/world/91-world-probe.js, _api.hostChecks()); the two road checks are n/a while the
    cut carries no roads.
First run (2026-12-08, merge-1205): the probe found no flora records and no shore points round the start view; those
stay FAIL for the region's owner.
Uses tools/harness.py (verify_page: the Chromium launcher, the local three.js, the universal asserts).
"""
import argparse, asyncio, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness  # noqa: F401
from harness import verify_page, Abort

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass


def region():
    with open(os.path.join(HERE, 'data', 'region.json'), encoding='utf-8') as fh:
        return json.load(fh)


SITE_TYPES = ('city', 'town', 'village')   # the outposts (the Apu's shrine and clay pits) and the ruin (Tumak) are not sites
ROADLESS = ('the highways lie on the land and keep their grade', 'nothing grows on a highway or in a town')


async def run(a):
    os.makedirs(a.out, exist_ok=True)
    async with verify_page(a.html, here=HERE, size=a.size, settle_ms=0,
                           ready_js="typeof CAM==='object'&&CAM&&window._api") as V:
        pg, errs, fails = V.page, V.errs, V.fails
        pg.set_default_timeout(600000)
        if not V.ready:
            print('timed out waiting for the page to build')
            fails.append('build timeout')
        panel = await pg.evaluate("document.getElementById('errs').textContent")
        if panel:
            print('ERROR PANEL:', panel[:1500])
            fails.append('error panel')
            raise Abort(1)
        if a.list:
            print('\n'.join(await pg.evaluate('_api.views()')))
            raise Abort(0)
        print('settle:', json.dumps(await pg.evaluate('_api.settle(180000)')))
        if a.assert_:
            R = region()
            sites = await pg.evaluate("((WORLD_DATA.meta||{}).sites||[]).map(s=>s.name)")
            need = [s['name'] for s in R.get('settlements', []) if s.get('type') in SITE_TYPES]
            miss = [n for n in need if n not in sites]
            ok = bool(need) and not miss
            print(('  PASS  ' if ok else '  FAIL  ') + 'ehighlands-sites : %d of the region\'s %d towns and villages are sites%s'
                  % (len(need) - len(miss), len(need), '' if not miss else ', missing ' + str(miss)))
            if not ok:
                fails.append('ehighlands-sites')
            roadless = not any(k for k in R if 'road' in k or 'highway' in k)
            for r in await pg.evaluate('_api.hostChecks()'):
                if roadless and r['name'] in ROADLESS:   # the cut carries no roads (data/region.json), as east-abyss's
                    print('  n/a   ' + r['name'] + ' : ' + r['detail'])
                    continue
                print(('  PASS  ' if r['ok'] else '  FAIL  ') + r['name'] + ' : ' + r['detail'])
                if not r['ok']:
                    fails.append(r['name'])
        for v in [int(t) for t in a.views.split(',') if t.strip()]:
            await pg.evaluate('_api.go(%d)' % v)
            s = await pg.evaluate('_api.settle(180000)')
            out = os.path.join(a.out, 'view%02d.png' % v)
            await V.shot(out, view='view%02d' % v)
            print('view %d: %s  settle %s' % (v, out, s.get('ms') if isinstance(s, dict) else s))
        panel = await pg.evaluate("document.getElementById('errs').textContent")
        if panel:
            print('ERROR PANEL:', panel[:1500])
            fails.append('error panel')
        if errs:
            print('CONSOLE/PAGE ERRORS:', errs[:5])
        if fails:
            print('\nFAILED:', '; '.join(fails))
            raise Abort(1)
        print('\nALL PASSED')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('html')
    p.add_argument('--assert', dest='assert_', action='store_true')
    p.add_argument('--views', default='')
    p.add_argument('--list', action='store_true')
    p.add_argument('--size', default='1280x720')
    p.add_argument('--out', default=os.path.join(HERE, 'shots'))
    a = p.parse_args()
    try:
        asyncio.run(run(a))
    except Abort as e:
        sys.exit(e.code)


if __name__ == '__main__':
    main()
