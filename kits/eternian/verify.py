#!/usr/bin/env python3
"""Headless check for the Eternian kit.

  python3 verify.py dist/eternian.html [--views "Opening|Small tents"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
  python3 verify.py dist/eternian-chapters.html --assert   (build.py --chapters: the Order's chapterhouse at Lux, the halls' checks)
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
 const subs=Object.keys(A.DEFS).filter(k=>A.DEFS[k].cls==='building'&&!['host','court','ministry','common','poor'].includes(A.DEFS[k].tags.style));R.push({name:'tier-styled',ok:!subs.length,detail:subs.length?'no style host|court|ministry|common|poor: '+subs.join(', '):'every building has a tier style'});
 const lifeRecs=A.REG.filter(r=>r.cls==='life');const nol=lifeRecs.filter(r=>!A.SV_LIFE.some(l=>l.id===r.tid));R.push({name:'life-records',ok:!nol.length,detail:nol.length?'no life data: '+nol.map(r=>r.key).join(', '):lifeRecs.length+' life records (the kit keeps no beasts)'});
 {const H=[].concat(...A.REG.map(r=>r.heads||[])),faces=H.filter(h=>h.kind!=='mask'&&!h.veiled),open=faces.filter(h=>h.eyes==='open').length,MT={};for(const h of H)MT[h.metal]=(MT[h.metal]||0)+1;
  R.push({name:'closed-eyes',ok:faces.length>0&&open<faces.length*.1,detail:H.length+' heads, figures and masks; '+open+' of '+faces.length+' unveiled faces open-eyed ('+(100*open/Math.max(1,faces.length)).toFixed(1)+'%: the living, under a tenth); by metal: '+Object.keys(MT).sort().map(k=>k+' '+MT[k]).join(', ')});
  /* PLAN.md section 2 (question 4, held as an invariant): the figures stand, sit, fold their hands or carry a lintel, and the cast statues (43b, PLAN.md 'Poses') offer, pray, raise their arms (orans), cross them, lay a hand on the heart, bless or hold a tablet; never stride, never armed */
  const FG=H.filter(h=>h.kind==='figure'),POSES=['stand','seat','lintel','folded','offer','pray','orans','cross','heart','bless','tablet'],bp=FG.filter(h=>!POSES.includes(h.pose)),PC={};for(const h of FG)PC[h.pose]=(PC[h.pose]||0)+1;
  R.push({name:'statue-poses',ok:FG.length>0&&!bp.length,detail:bp.length?'figures in a pose outside '+POSES.join('|')+': '+bp.map(h=>h.pose).join(', '):FG.length+' figures, none striding: '+Object.keys(PC).sort().map(k=>k+' '+PC[k]).join(', ')});}
 const M=A.materials();R.push({name:'material-records',ok:!!(M&&M.records&&M.records.length>15),detail:M?M.records.length+' records, '+M.records.filter(r=>r.lib).length+' from the library':'none'});
 return R;}"""
# build.py --chapters (dist/eternian-chapters.html): the Order's chapterhouse at Lux and the Historians' house; the checks that need
# the whole sheet (every def placed, the statues' eyes and poses) are left to dist/eternian.html, and the halls' checks run
# (kits/iziz-vernacular/hall_verify.py, chapters mode: hall-records, hall-layouts, chapterhouses)
CHAPTERS = any(os.path.basename(x).startswith('eternian-chapters') for x in sys.argv[1:])
CHAPTER_SKIP = {'kit-coverage', 'closed-eyes', 'statue-poses'}
if CHAPTERS:
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
    import hall_verify
# build.py --bandits (dist/eternian-bandits.html): BF-16 the Fourth Dynasty (extra/bandits/74). The whole-sheet checks give way
# as on the chapters page; every fdy_ def placed, and the HQ drawn from the record: KCAMP.fourthDynasty.hq() whole (no fault)
# at every stage, and each of its slots' pieces drawn inside fdy_torque (core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md X2)
BANDITS = any(os.path.basename(x).startswith('eternian-bandits') for x in sys.argv[1:])
BANDITS_JS = r"""()=>{const A=window._api,R=[],F=KCAMP.fourthDynasty;
 const miss=A.kitCoverage().filter(k=>/^fdy_/.test(k));
 R.push({name:'kit-coverage',ok:!miss.length,detail:miss.length?'not placed: '+miss.join(', '):'every fdy_ def placed (the bandits page lays out only those; the sheet is dist/eternian.html)'});
 const bad=['established','foothold','surge','enrolled','shattered'].map(st=>[st,F.hq({id:'fdy-hq',world:0,stage:st})]).filter(x=>x[1].faults.length);
 R.push({name:'hq-record',ok:!bad.length,detail:bad.length?bad.map(x=>x[0]+': '+x[1].faults.join('; ')).join(' | '):'KCAMP.fourthDynasty.hq whole at all five stages'});
 const hq=A.REG.find(r=>r.key==='fdy_torque'),rec=F.hq({id:'fdy-hq',world:0,stage:'established'});
 const want=[...new Set(rec.slots.filter(s=>s.fill&&s.fill.fill==='piece').map(s=>s.fill.key))];
 const inside=new Set(A.REG.filter(r=>hq&&r.parent===hq).map(r=>r.key)),lack=want.filter(k=>!inside.has(k));
 R.push({name:'hq-drawn-from-record',ok:!!hq&&!lack.length,detail:!hq?'no fdy_torque':lack.length?'slot pieces not drawn in the HQ: '+lack.join(', '):want.length+' slot pieces drawn where the record lays them: '+want.join(', ')});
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
                miss = await pg.evaluate("()=>window._api.kitCoverage().filter(k=>/chapter|historians/.test(k))")
                res.append({'name': 'kit-coverage', 'ok': not miss, 'detail': ('not placed: ' + ', '.join(miss)) if miss else 'the chapter and the Historians\' house placed (the chapters page lays out only those; the sheet is dist/eternian.html)'})
                res += await pg.evaluate(hall_verify.hall_js('ETHALL', chapters=True))
            if BANDITS:   # build.py --bandits: the Fourth Dynasty's pieces and its HQ from the record
                res = [r for r in res if r['name'] not in CHAPTER_SKIP] + await pg.evaluate(BANDITS_JS)
            for r in res:
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'][:700]); bad |= not r['ok']
            sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
            from check_trades import trades_check   # the Voth census table (src/68-et-trades.js), checked against the source
            t_ok, t_detail, _ = trades_check(os.path.dirname(os.path.abspath(__file__)))
            print(('PASS ' if t_ok else 'FAIL ') + 'voth-trades - ' + t_detail[:700]); bad |= not t_ok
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
if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('html'); ap.add_argument('--views'); ap.add_argument('--all-views', action='store_true'); ap.add_argument('--only')
    ap.add_argument('--cut', action='store_true'); ap.add_argument('--night', action='store_true')
    ap.add_argument('--cam'); ap.add_argument('--eval'); ap.add_argument('--assert', dest='assert_', action='store_true'); ap.add_argument('--out', default='shots'); ap.add_argument('--size', default='1280x800')
    asyncio.run(run(ap.parse_args()))
