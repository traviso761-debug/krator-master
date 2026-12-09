#!/usr/bin/env python3
"""Verify settlements/fulcrum (the first ward, PLAN.md step F3): the page's own checks (window._api.fuChecks: the fill
against the kit's footprints, every site drawn, nothing on the water, the grammars, the tower, the waters, bridges,
landing and craft), the kit's sweeps (NaN, furniture keys, tags), then tools/harness.py's SURVEY checks and the views.

    python3 verify.py dist/fulcrum.html --assert [--views "Overview,A comb street"] [--out shots] [--size 1280x800]
"""
import argparse
import asyncio
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness  # noqa: E402


async def main(a):
    os.makedirs(a.out, exist_ok=True)
    async with harness.verify_page(a.html, here=HERE, checks=harness.SURVEY, size=a.size) as V:
        fails = V.fails
        try:
            await V.page.wait_for_function(
                "(window._ready===true && (window._texPending||0)===0) || !!(document.getElementById('errs') && document.getElementById('errs').textContent)",
                timeout=240000)
        except Exception:
            print('  note: textures still decoding after 240 s')
        await V.page.wait_for_timeout(400)
        res = await V.page.evaluate("""() => {
            if (!window._api || !_api.fuChecks) return null;
            const fu = _api.furniture(), T = _api.tags().audit;
            return { checks: _api.fuChecks(), nan: _api.nanSweep(), build: window._build || null,
                furn: { placed: fu.placed, keys: fu.keys, tris: fu.tris, missing: Object.keys(fu.missing) },
                tags: { records: T.records, unknown: T.unknown, missingCulture: T.missingCulture, missingTypes: T.missingTypes },
                count: _api.fu.F.count, exp: typeof EXPORT !== 'undefined' && typeof EXPORT.world === 'function',
                render: typeof renderer !== 'undefined' ? { calls: renderer.info.render.calls, triangles: renderer.info.render.triangles } : null };
        }""")
        err_panel = await V.page.evaluate("() => { const el = document.getElementById('errs'); return el ? el.textContent : ''; }")
        print('  ERROR PANEL:', err_panel.strip() or '(clean)')
        if err_panel.strip():
            fails.append('error panel')
        if not res:
            for e in V.errs:
                print('  PAGE ERROR:', e)
            fails.append('missing window._api.fuChecks')
        else:
            ri, c = res.get('render') or {}, res['count']
            print('  fulcrum  build=%s' % (res['build'],))
            print('  ward     sites=%d  yards=%d  people=%d  jobs=%d  furniture=%d (%d keys, %d tris)  calls=%s  tris=%s' % (
                c['sites'], c['yards'], c['people'], c['jobs'], res['furn']['placed'], res['furn']['keys'], res['furn']['tris'],
                ri.get('calls', '?'), ri.get('triangles', '?')))
            print('  pieces   ' + ', '.join('%s %d' % kv for kv in sorted(c['keys'].items(), key=lambda kv: -kv[1])))
            for r in res['checks']:
                print(('  PASS  ' if r['ok'] else '  FAIL  ') + r['name'] + ' : ' + r['detail'][:500])
                if a.assert_ and not r['ok']:
                    fails.append(r['name'])
            if a.assert_:
                if res['nan'] != 0:
                    fails.append('nanSweep found %d bad geometries' % res['nan'])
                if res['furn']['missing']:
                    fails.append('furniture keys missing from the catalog: ' + ', '.join(res['furn']['missing']))
                if res['tags']['unknown'] or res['tags']['missingCulture'] or res['tags']['missingTypes']:
                    fails.append('core/tags audit: %s' % (res['tags'],))
                if not res['exp']:
                    fails.append('core/export EXPORT.world missing')
        views = harness.parse_views(a.views)
        if a.all_views:
            views = await V.page.evaluate("() => Object.keys(FU_VIEWS)")
        for v in views:
            ok = await V.page.evaluate('(v) => !!(window._api && FU_VIEWS[v] && (window._api.view(v), true))', v)
            if not ok:
                print('  no view', v)
                continue
            await V.page.wait_for_timeout(600)
            await V.shot(os.path.join(a.out, 'view_%s.png' % v.replace(' ', '_')), view=v)
    return V.exit()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('html')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--views', default='')
    ap.add_argument('--all-views', action='store_true')
    ap.add_argument('--size', default='1280x800')
    ap.add_argument('--out', default=os.path.join(HERE, 'shots'))
    sys.exit(asyncio.run(main(ap.parse_args())))
