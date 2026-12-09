#!/usr/bin/env python3
"""Headless check for the Islanders kit.

  python3 verify.py dist/islanders-chapters.html --assert   (build.py --chapters: the Order's chapterhouse, the halls' checks)
  python3 verify.py dist/islanders.html [--views "Opening|Small tents"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
                                     [--assert] [--eval "()=>..."] [--out shots] [--size 1280x800] [--only key1,key2] [--all-views]

Serves dist/ over HTTP, routes three.min.js to a local r128 (offline), loads in headless Chromium (SwiftShader), waits for
window._ready and for the inlined library textures to decode (window._texPending), prints the error panel and the build
counters, runs the invariants with --assert, and screenshots each view. --only builds just those def keys (?only=);
--cut opens the buildings (the cut-away) and --night lights the lamps before the shots. The clock is pinned (?t=4).
SwiftShader flakes ~1 run in 7 with a null shader-info-log TypeError: re-run before believing it.
"""
import argparse, asyncio, glob, http.server, json, os, re, socketserver, sys, threading

# --------------------------------------------------------------------------
# Harness helpers: the shared copy is tools/harness.py (launching Chromium, the local three.js, --views parsing,
# the UTF-8 console). A fix there reaches every verify.py that imports it.
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import harness as _harness
from harness import GL_ARGS, LOAD_MS, CHROME_ENV, launch_chromium, parse_views, verify_page
local_three = lambda folder: _harness.local_three(folder, os.path.dirname(os.path.abspath(__file__)))
try: sys.stdout.reconfigure(encoding='utf-8')
except Exception: pass
ASSERT_JS = r"""()=>{const A=window._api;const R=[];const F=A.footprints();
 // footprint: the measured box against the declared w x d x h (guy ropes and stakes are counted in the declaration; 1.6 m slack)
 const over=F.filter(f=>f.ex>1.6||f.ez>1.6);R.push({name:'inside-declared-footprint',ok:!over.length,detail:over.length?over.map(f=>`${f.key} ${f.bw}x${f.bd} vs ${f.w}x${f.d}`).join(' | '):F.length+' sites within their footprint + 0.8 m'});
 const hh=F.filter(f=>f.eh>1.5);R.push({name:'inside-declared-height',ok:!hh.length,detail:hh.length?hh.map(f=>`${f.key} h ${f.bh} vs ${f.h}`).join(' | '):'ok'});
 R.push({name:'no-nan',ok:A.nanSweep()===0,detail:'nan meshes: '+A.nanSweep()});
 const bad=Object.keys(A.DEFS).filter(k=>A.DEFS[k].cls==='building'&&!(A.DEFS[k].tags.types||[]).length);R.push({name:'buildings-typed',ok:!bad.length,detail:bad.length?bad.join(', '):'every building has a culture and types'});
 const T=A.tags().audit;R.push({name:'tags-vocabulary',ok:T.unknown===0&&T.missingCulture===0&&T.missingTypes===0,detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknown '+T.unknown+(T.unknown?' '+JSON.stringify(T.unknownValues)+JSON.stringify(T.unknownKeys):'')});
 R.push({name:'kit-coverage',ok:A.kitCoverage().length===0,detail:A.kitCoverage().join(', ')||'every def placed'});
 const heavy=F.filter(f=>f.tris>(f.budget||120000));R.push({name:'triangle-budget',ok:!heavy.length,detail:heavy.length?heavy.map(f=>f.key+' '+f.tris+' > '+f.budget).join(' | '):'heaviest '+Math.max(...F.map(f=>f.tris))});
 const nf=A.doors().filter(d=>!d.front||![d.front.local.x,d.front.local.z,d.front.local.yaw].every(isFinite)||d.front.source==='default');R.push({name:'front-door',ok:!nf.length,detail:nf.length?nf.map(d=>d.key+' ('+(d.front&&d.front.source)+')').join(', '):A.doors().length+' sites carry a front from a door() or a declared front'});
 const fu=A.furniture();const miss=Object.keys(fu.missing);R.push({name:'furniture-keys',ok:!miss.length,detail:miss.length?'missing from the catalog: '+miss.map(k=>k+' x'+fu.missing[k]).join(', '):fu.placed+' pieces from '+fu.keys+' catalog keys, '+fu.tris+' triangles'});
 const bare=fu.perSite.filter(s=>A.DEFS[s.key].cut&&s.pieces<4);R.push({name:'buildings-furnished',ok:!bare.length,detail:bare.length?bare.map(s=>s.key+' '+s.pieces).join(', '):'every building with a cut-away has 4+ pieces: '+fu.perSite.filter(s=>A.DEFS[s.key].cut).map(s=>s.key+' '+s.pieces).join(', ')});
 {const TR=window.IS_TRADES||[],tb=[];for(const t of TR){if(t.na)continue;for(const st of ['west','east']){const L=(t[st]||[]).filter(k=>A.DEFS[k]&&A.DEFS[k].tags.style===st);if(!L.length)tb.push(t.trade+' ('+st+')');}}
  R.push({name:'voth-trades',ok:TR.length>0&&!tb.length,detail:tb.length?'no building: '+tb.join(', '):TR.filter(t=>!t.na).length+' of the Voth city\'s '+TR.length+' census trades carried in both sets (not on the isles: '+TR.filter(t=>t.na).map(t=>t.trade).join(', ')+')'});}
 {const LK=window.isOreLinks?isOreLinks():{nodes:[],mines:[]},idle=LK.mines.filter(m=>!m.source),T=[];const ok=(c,t)=>{if(!c)T.push(t);};
  const n=(id,kind,grade,x,z)=>({id,kind,grade,x,z}),M={x:0,z:0,works:'mine'};
  ok((resSource(M,[n('a','iron','low',50,0),n('b','copper','high',100,0)])||{}).node==='a','nearest first');
  ok((resSource(M,[n('o','oil','high',10,0),n('s','sulfur','low',60,0)])||{}).node==='s','a mine never takes oil');
  const nk=Object.keys(RES_ORE.kinds).length*Object.keys(RES_ORE.grades).length;ok(LK.nodes.length===nk,'every node placed ('+LK.nodes.length+' of '+nk+')');
  R.push({name:'mine-sources',ok:LK.mines.length>0&&!idle.length&&!T.length,detail:T.length||idle.length?'failed: '+T.concat(idle.map(m=>m.key+' has no node in reach')).join(', '):
   LK.mines.length+' mines, each working its nearest node ('+LK.mines.map(m=>m.key+' -> '+m.source.kind+' '+m.source.grade+' at '+Math.round(m.source.dist)+' m, '+m.source.rate+'/worker-hour').join('; ')+'); '+LK.nodes.length+' nodes from kits/resources, the rule checked'});}
 const subs=Object.keys(A.DEFS).filter(k=>A.DEFS[k].cls==='building'&&!['west','east'].includes(A.DEFS[k].tags.style));R.push({name:'subculture-styled',ok:!subs.length,detail:subs.length?'no style west|east: '+subs.join(', '):'every building is tagged style west or east'});
 const lifeRecs=A.REG.filter(r=>r.cls==='life');const nol=lifeRecs.filter(r=>!A.SV_LIFE.some(l=>l.id===r.tid));R.push({name:'life-records',ok:!nol.length&&lifeRecs.length>0,detail:nol.length?'no life data: '+nol.map(r=>r.key).join(', '):lifeRecs.length+' animals (from kits/fauna), each with faction, sub-faction, job, schedule and the kit\'s traits'});
 const M=A.materials();R.push({name:'material-records',ok:!!(M&&M.records&&M.records.length>15),detail:M?M.records.length+' records, '+M.records.filter(r=>r.lib).length+' from the library':'none'});
 return R;}"""
async def run(a):
    os.makedirs(a.out, exist_ok=True); bad = False
    q = ['t=4']
    if a.only: q.append('only=' + a.only)
    async with verify_page(a.html, here=os.path.dirname(os.path.abspath(__file__)), size=a.size, query='?' + '&'.join(q), settle_ms=0) as V:
        pg, fails = V.page, V.fails
        if not V.ready: print('never ready'); fails.append('build timeout')
        try: await pg.wait_for_function("(window._texPending||0)===0", timeout=120000)
        except Exception: print('textures still decoding after 120 s')
        await pg.wait_for_timeout(800)
        e = await pg.evaluate("document.getElementById('errs').textContent")
        # page errors, and the console errors the old listener collected (the harness has watched the console since before the load)
        errs = list(V.errs) + ['console: ' + t for k, t in pg.krator_console if k == 'error']
        print('ERROR PANEL:', e.strip() or '(clean)'); print('build:', json.dumps(await pg.evaluate("window._build||null")))
        if e.strip() or errs: bad = True
        for x in errs[:8]: print('pageerror:', x)
        if a.assert_:
            res = await pg.evaluate(ASSERT_JS)
            if CHAPTERS:   # build.py --chapters: the page lays out the chapter only, so the whole-sheet checks give way to the halls' own
                res = [r for r in res if r['name'] not in CHAPTER_SKIP]
                miss = await pg.evaluate("()=>window._api.kitCoverage().filter(k=>/chapter/.test(k))")
                res.append({'name': 'kit-coverage', 'ok': not miss, 'detail': ('not placed: ' + ', '.join(miss)) if miss else 'every chapter def placed (the chapters page lays out only those; the sheet is dist/islanders.html)'})
                res += await pg.evaluate(hall_verify.hall_js('ISHALL', chapters=True))
            for r in res:
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'][:700]); bad |= not r['ok']
        if a.cut: await pg.evaluate("cutSet(true)")
        if a.night: await pg.evaluate("nightSet(true)")
        if a.eval: print(json.dumps(await pg.evaluate(a.eval), indent=1)[:6000])
        if a.cam:
            v = [float(t) for t in a.cam.split(',')]; await pg.evaluate("v=>setView(...v)", v); await pg.wait_for_timeout(900); await V.shot(os.path.join(a.out, 'cam.png'), view='cam'); print('shot cam.png')
        views = parse_views(a.views, await pg.evaluate("Object.keys(VIEWS)"))
        if a.all_views: views = await pg.evaluate("Object.keys(VIEWS)")
        for i, vn in enumerate(views):
            ok = await pg.evaluate("n=>{if(!VIEWS[n])return false;setView(...VIEWS[n]);return true;}", vn)
            if not ok: print('no view', vn); continue
            await pg.wait_for_timeout(900); fn = os.path.join(a.out, ('%02d-' % i) + ''.join(c if c.isalnum() else '_' for c in vn)[:44] + '.png'); await V.shot(fn, view=vn); print('shot', fn)
        e2 = await pg.evaluate("document.getElementById('errs').textContent")
        if e2.strip() and e2 != e: print('ERROR PANEL after views:', e2); bad = True
        if bad: fails.append('kit checks (error panel, page errors or an assert)')
    sys.exit(V.exit())
# build.py --chapters (dist/islanders-chapters.html): the Order's chapterhouse at Kautoa alone; the checks that need the whole sheet
# (every def placed, the mines on their nodes, the fauna) are left to dist/islanders.html, and the halls' checks run
# (kits/iziz-vernacular/hall_verify.py, chapters mode: hall-records, hall-layouts, chapterhouses)
CHAPTERS = any(os.path.basename(x).startswith('islanders-chapters') for x in sys.argv[1:])
CHAPTER_SKIP = {'kit-coverage', 'mine-sources', 'life-records'}
if CHAPTERS:
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
    import hall_verify
if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('html'); ap.add_argument('--views'); ap.add_argument('--all-views', action='store_true'); ap.add_argument('--only')
    ap.add_argument('--cut', action='store_true'); ap.add_argument('--night', action='store_true')
    ap.add_argument('--cam'); ap.add_argument('--eval'); ap.add_argument('--assert', dest='assert_', action='store_true'); ap.add_argument('--out', default='shots'); ap.add_argument('--size', default='1280x800')
    asyncio.run(run(ap.parse_args()))
