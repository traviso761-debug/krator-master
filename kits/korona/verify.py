#!/usr/bin/env python3
"""Headless browser verification for the Korona & Silkhead Building Kit sheet (dist/korona.html).

    python3 verify.py dist/korona.html --assert [--shots DIR]
    python3 verify.py dist/korona-chapters.html --assert [--shots DIR]   # build.py --chapters: the chapterhouse at Silkhead, with
                                                                          # the halls' checks (hall_verify, chapters mode)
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

CHECKS_JS = r"""()=>{const K=window._kit,R=[],tol=1.6,X=K.expect||{keys:20,built:40,families:35};
 R.push({name:X.keys===20?'all-20-assets-build':'chapter-views-build',ok:K.errors.length===0&&K.keys.length===X.keys&&K.built.length===X.built,
   detail:`${K.keys.length} ASSETs, ${K.built.length} variant builds`+(K.errors.length?'; '+K.errors.join('; '):'')});
 R.push({name:'no-nan-and-textured',ok:K.nanMeshes===0&&K.untextured.length===0,
   detail:`nanMeshes=${K.nanMeshes}, untextured=${K.untextured.length}`});
 const badGround=K.built.filter(b=>!b.min||Math.abs(b.min[1])>0.02);
 R.push({name:'grounded-min-y-zero',ok:badGround.length===0,
   detail:badGround.length?badGround.map(b=>b.key+'#v'+b.v+':'+b.min[1]).join(', '):'all '+K.built.length+' builds at min_y = 0.00 m'});
 const over=K.built.filter(b=>b.w>b.decl.w+tol||b.d>b.decl.d+tol||b.h>b.decl.h+tol);
 R.push({name:'fits-declared-box',ok:over.length===0,
   detail:over.length?over.map(b=>`${b.key}#v${b.v} ${b.w}x${b.d}x${b.h} > ${b.decl.w}x${b.decl.d}x${b.decl.h}`).join('; '):'all '+K.built.length+' within +'+tol+' m'});
 R.push({name:'subtradition-material-taboos',ok:K.badMetals.length===0,
   detail:K.badMetals.length?K.badMetals.join(', '):(X.keys===20?'KT7 0 metal & sh_magnet_assay 0 iron fasteners':'the chapter\'s structure 0 ferrous families (Silkhead is iron-poor)')});
 const fams=KF_API.textureInfo();
 R.push({name:'detail-maps-loaded',ok:fams.pending===0&&fams.families.length>=X.families,
   detail:`${fams.families.length} families attached, ${fams.pending} pending`});
 const tools=['insp','hoverBtn','polyBtn'].filter(id=>!document.getElementById(id));
 R.push({name:'dev-tools-present',ok:tools.length===0,detail:tools.length?'missing '+tools.join(', '):'inspector, hover T, polygon P'});
 return R;}"""


# the chapters page's close views (camera target in a row's frame: o(i) its centre; the record's z is the world's less 11.3, its oz)
CHAPTER_VIEWS = [
    ('gate-and-palisade', "const c=o(0);ctl.target.set(c[0]-4,3,c[1]+28.3);ctl.dist=34;ctl.az=0.35;ctl.el=0.28"),
    ('court-and-drum', "const c=o(0);ctl.target.set(c[0],5,c[1]-4.5);ctl.dist=44;ctl.az=0.6;ctl.el=0.62"),
    ('watch-tower', "const c=o(0);ctl.target.set(c[0]-19.8,10,c[1]-24.3);ctl.dist=30;ctl.az=-2.3;ctl.el=0.25"),
    ('expedition-yard', "const c=o(0);ctl.target.set(c[0]+31,2,c[1]+23.7);ctl.dist=26;ctl.az=0.5;ctl.el=0.45"),
    ('press-house', "const c=o(0);ctl.target.set(c[0]-21,2,c[1]+21.8);ctl.dist=14;ctl.az=0.9;ctl.el=0.35"),
    ('ground-cut', "const c=o(1);ctl.target.set(c[0],0,c[1]+0.3);ctl.dist=72;ctl.az=0.3;ctl.el=1.05"),
    ('upper-cut', "const c=o(2);ctl.target.set(c[0],4,c[1]-3.7);ctl.dist=62;ctl.az=0.5;ctl.el=0.95"),
]


async def run(a):
    bad = False
    chapters = os.path.basename(a.html).startswith('korona-chapters')
    if chapters:   # the halls' checks (hall-records, hall-layouts, chapterhouses) on the chapters page
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
        import hall_verify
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
            res = await pg.evaluate(CHECKS_JS)
            if chapters:
                res += await pg.evaluate(hall_verify.hall_js('SHHALL', chapters=True))
            for r in res:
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
            if chapters:   # close views of the whole chapter: the gate and the palisade, the court, the tower, the yard; the cuts from above
                for name, js in CHAPTER_VIEWS:
                    await pg.evaluate("(()=>{const R=window._kit.rows,o=(i)=>[(R[i].x0+R[i].x1)/2,R[i].d/2];" + js + ";updateCamera();})()")
                    await pg.wait_for_timeout(500)
                    fn = os.path.join(a.shots, 'view-' + name + '.png')
                    await V.shot(fn, view=name)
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
