#!/usr/bin/env python3
"""Headless browser verification for the Korona & Silkhead Building Kit sheet (dist/korona.html).

    python3 verify.py dist/korona.html --assert [--shots DIR]
"""
import argparse, asyncio, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
READY_JS = 'window._kit && _kit.ready && KF_API.textureInfo().pending===0 && !(window._texPending>0)'
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness                                      # noqa: E402
try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

CHECKS_JS = r"""()=>{const K=window._kit,R=[],tol=1.6;
 R.push({name:'all-20-assets-build',ok:K.errors.length===0&&K.keys.length===20&&K.built.length===40,
   detail:`${K.keys.length} ASSETs, ${K.built.length} variant builds`+(K.errors.length?'; '+K.errors.join('; '):'')});
 R.push({name:'no-nan-and-textured',ok:K.nanMeshes===0&&K.untextured.length===0,
   detail:`nanMeshes=${K.nanMeshes}, untextured=${K.untextured.length}`});
 const badGround=K.built.filter(b=>!b.min||Math.abs(b.min[1])>0.02);
 R.push({name:'grounded-min-y-zero',ok:badGround.length===0,
   detail:badGround.length?badGround.map(b=>b.key+'#v'+b.v+':'+b.min[1]).join(', '):'all 40 builds at min_y = 0.00 m'});
 const over=K.built.filter(b=>b.w>b.decl.w+tol||b.d>b.decl.d+tol||b.h>b.decl.h+tol);
 R.push({name:'fits-declared-box',ok:over.length===0,
   detail:over.length?over.map(b=>`${b.key}#v${b.v} ${b.w}x${b.d}x${b.h} > ${b.decl.w}x${b.decl.d}x${b.decl.h}`).join('; '):'all 40 within +'+tol+' m'});
 R.push({name:'subtradition-material-taboos',ok:K.badMetals.length===0,
   detail:K.badMetals.length?K.badMetals.join(', '):'KT7 0 metal & sh_magnet_assay 0 iron fasteners'});
 const fams=KF_API.textureInfo();
 R.push({name:'detail-maps-loaded',ok:fams.pending===0&&fams.families.length>=35,
   detail:`${fams.families.length} families attached, ${fams.pending} pending`});
 const tools=['insp','hoverBtn','polyBtn'].filter(id=>!document.getElementById(id));
 R.push({name:'dev-tools-present',ok:tools.length===0,detail:tools.length?'missing '+tools.join(', '):'inspector, hover T, polygon P'});
 return R;}"""


async def run(a):
    bad = False
    async with harness.verify_page(a.html, here=HERE, size=a.size, root=ROOT, settle_ms=0, ready_js=READY_JS) as V:
        pg, fails = V.page, V.fails
        try:
            await pg.wait_for_function(READY_JS, timeout=120000, polling=400)
        except Exception:
            print('timed out waiting for _kit and textures')
            fails.append('ready timeout')
        e = (await pg.evaluate("document.getElementById('errs').textContent")).strip()
        print('ERROR PANEL:', e or '(clean)')
        errs = list(V.errs) + ['console: ' + t for k, t in pg.krator_console if k == 'error']
        if e or errs:
            bad = True
        for x in errs[:8]:
            print('pageerror:', x)
        if a.assert_:
            for r in await pg.evaluate(CHECKS_JS):
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'])
                bad |= not r['ok']
        if a.shots:
            os.makedirs(a.shots, exist_ok=True)
            rows = await pg.evaluate("window._kit.rows")
            for i, row in enumerate(rows):
                await pg.evaluate(f"document.getElementById('rowSel').value='{i}';document.getElementById('rowSel').onchange();")
                await pg.wait_for_timeout(500)
                fn = os.path.join(a.shots, f"row-{i}-{row['id']}.png")
                await V.shot(fn, view=row['title'])
                print('shot', fn)
        if bad:
            fails.append('kit assertions or page errors failed')
    return V.exit()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('html')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--shots')
    ap.add_argument('--size', default='1280x800')
    sys.exit(asyncio.run(run(ap.parse_args())))
