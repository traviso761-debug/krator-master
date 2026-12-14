#!/usr/bin/env python3
"""Headless check for the Islanders kit.

  python3 verify.py dist/islanders-chapters.html --assert   (build.py --chapters: the Order's chapterhouse, the halls' checks)
  python3 verify.py dist/islanders-modular.html --assert [--interiors]   (build.py --modular: the ISMOD houses, their rules, doors and rooms)
  python3 verify.py dist/islanders-rovers.html --assert [--interiors]    (build.py --rovers: Tei Lete's cove, PF-02: pieces, houses, the cove record)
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
# build.py --modular (dist/islanders-modular.html): the ISMOD houses (PLAN-MODULAR-HOUSES.md). Every house's record keeps every rule,
# every planned door is cut with a leaf (KDOORCUT.islanders), every frame of both styles is drawn, Hook's hulls stand over the water;
# the negative: the same record with its door left an open hole fails the rules
MOD_JS = r"""()=>{const A=window._api,E=[];const ok=(c,t)=>{if(!c)E.push(t);};
 const H=A.REG.filter(r=>r.key.indexOf('is-mod-')===0&&!r.parent);
 for(const r of H){const h=r.ism;ok(!!h,r.key+' has no record');if(!h)continue;const v=ISMOD.validate(h);ok(!v.length,h.id+': '+v.join('; '));
  ok(r.bbox.mx[1]-r.bbox.mn[1]>2,h.id+' drawn height');}
 const DC=(globalThis.KDOORCUT||{}).islanders||{planned:0,cut:0,uncut:0};
 const plannedDoors=H.filter(r=>r.ix&&!r.ix.skip).reduce((n,r)=>n+r.ix.rooms.reduce((m,q)=>m+q.doors.length,0),0);
 ok(DC.planned===plannedDoors&&DC.uncut===0,'doors cut '+DC.cut+' of '+DC.planned+', planned '+plannedDoors);
 const kinds={};for(const d of ISMK.drawn)kinds[d.style+'/'+d.kind]=(kinds[d.style+'/'+d.kind]||0)+1;
 ok(['west/hut','west/longhut','west/rumah','west/batak','west/tongkonan','west/gadang','west/hull','east/hut','east/longhut','east/uma','east/hipped','east/twin','east/clan','east/compound'].every(k=>kinds[k]),'frames drawn '+JSON.stringify(kinds));
 ok(ISMK.drawn.some(d=>d.setting==='water'),'nothing stands over the water');
 const states={};for(const d of ISMK.drawn)states[d.state]=1;ok(['new','kept','worn','patched','abandoned'].every(k=>states[k]),'states drawn '+Object.keys(states).join(','));
 const h0=H.find(r=>r.ism&&r.ism.state!=='abandoned'),dk=h0?Object.keys(h0.ism.slots).find(k=>k.indexOf('door')===0):null;
 const negOk=h0&&dk?ISMOD.validate(ISMOD.edit(h0.ism,{slot:dk,part:'openHole'})).length>0:false;
 return [{name:'islanders-modular',ok:H.length>=30&&!E.length&&negOk,detail:(E.length?'FAILED '+E.slice(0,6).join(' | '):H.length+' houses, '+DC.cut+' planned doors cut with leaves, '+JSON.stringify(kinds))+(negOk?'  (negative fails: a door left an open hole)':'  [its negative did not fail]')}];}"""
# build.py --rovers (dist/islanders-rovers.html): Tei Lete, the Red Tails' cove (PF-02, PLAN-SEA-ROVERS.md). Every rover house keeps
# ISMOD's rules and KRMOD's, every planned door is cut with a leaf, the cove's record keeps KCAMP.pirateCove's contract and the
# drawn cove has a berth for each hull; the negatives: a hull with its berth taken away, and a house's door left an open hole, fail
ROV_JS = r"""()=>{const A=window._api,E=[];const ok=(c,t)=>{if(!c)E.push(t);};
 const H=A.REG.filter(r=>r.key.indexOf('kr-mod-')===0&&!r.parent);
 for(const r of H){const h=r.ism;ok(!!h,r.key+' has no record');if(!h)continue;const v=KRMOD.validate(h);ok(!v.length,h.id+': '+v.join('; '));
  ok(r.bbox.mx[1]-r.bbox.mn[1]>2,h.id+' drawn height');}
 const DC=(globalThis.KDOORCUT||{}).islanders||{planned:0,cut:0,uncut:0};
 const dn=ix=>ix&&!ix.skip&&ix.rooms?ix.rooms.reduce((m,q)=>m+q.doors.length,0):0;
 const plannedDoors=A.REG.filter(r=>!r.parent).reduce((n,r)=>n+dn(r.ix),0)+KRK.rec.houses.filter(h=>h.state!=='abandoned').reduce((n,h)=>n+dn(h.interior),0);   /* the cove's houses are drawn in the cove's record */
 ok(DC.planned===plannedDoors&&DC.uncut===0,'doors cut '+DC.cut+' of '+DC.planned+', planned '+plannedDoors);
 const st={},ss={};for(const d of KRK.drawn){st[d.standing]=1;ss[d.state]=1;}
 ok(['oar','hand','kapitan'].every(k=>st[k]),'standings drawn '+Object.keys(st).join(','));
 ok(['new','kept','patched','abandoned'].every(k=>ss[k]),'states drawn '+Object.keys(ss).join(','));
 const C=KRK.rec,R=C.cove;ok(!C.faults.length,'cove faults: '+C.faults.slice(0,4).join('; '));
 const cv=KCAMP.pirateCove.validate(R);ok(!cv.length,'contract: '+cv.slice(0,4).join('; '));
 ok(KRK.cove&&!KRK.cove.error&&KRK.cove.berths===C.hulls.length&&KRK.cove.houses===C.houses.length,'drawn cove '+JSON.stringify(KRK.cove));
 ok(C.beds>=R.census.total-R.census.roles.captives,'beds '+C.beds+' for '+R.census.total);
 const lost=JSON.parse(JSON.stringify(R));lost.berths.pop();const negB=KCAMP.pirateCove.validate(lost).length>0;
 const h0=H.find(r=>r.ism&&r.ism.state!=='abandoned'),dk=h0?Object.keys(h0.ism.slots).find(k=>k.indexOf('door')===0):null;
 const negD=h0&&dk?KRMOD.validate(ISMOD.edit(h0.ism,{slot:dk,part:'openHole'})).length>0:false;
 return [{name:'rovers-cove',ok:H.length>=8&&!E.length&&negB&&negD,detail:(E.length?'FAILED '+E.slice(0,6).join(' | '):H.length+' rover houses, '+DC.cut+' planned doors cut with leaves; the cove: '+R.census.total+' rovers, '+C.houses.length+' houses ('+C.beds+' beds), '+R.berths.length+' berths for '+C.hulls.map(h=>h.kind).join('+'))+
  (negB?'  (negative fails: a hull without its berth)':'  [the berth negative did not fail]')+(negD?'  (negative fails: a door left an open hole)':'  [the door negative did not fail]')}];}"""
IX_JS = r"""()=>{if(typeof SVIX==='undefined'||!SVIX||!SVIX.on)return {name:'islanders-modular-interiors',ok:false,detail:'interiors not on'};
 const H=REG.filter(r=>!r.parent&&r.ism),live=H.filter(r=>r.ism.state!=='abandoned').length,dead=H.length-live;
 const empty=H.filter(r=>r.ism.state!=='abandoned'&&!(r.interior&&r.interior.rooms)).map(r=>r.key+'#'+r.v);
 const ok=SVIX.buildings===live&&!SVIX.errors.length&&SVIX.rooms>=live&&SVIX.pieces>=live*4&&!empty.length;
 return {name:'islanders-modular-interiors',ok,detail:SVIX.buildings+'/'+live+' houses planned ('+dead+' abandoned, none), '+SVIX.rooms+' rooms, '+SVIX.pieces+' pieces'+
  (SVIX.errors.length?' ERRORS '+SVIX.errors.slice(0,4).join(' | '):'')+(empty.length?' NO ROOMS '+empty.join(','):'')};}"""
async def run(a):
    os.makedirs(a.out, exist_ok=True); bad = False
    q = ['t=4']
    if getattr(a, 'interiors', False): q.append('interiors=1')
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
            if MODULAR:   # build.py --modular: the page lays out the modular houses only; the sheet's whole-kit checks are dist/islanders.html's
                res = [r for r in res if r['name'] not in MODULAR_SKIP]
                miss = await pg.evaluate("()=>window._api.kitCoverage().filter(k=>/^is-mod-/.test(k))")
                res.append({'name': 'kit-coverage', 'ok': not miss, 'detail': ('not placed: ' + ', '.join(miss)) if miss else 'every modular def placed (the modular page lays out only those; the sheet is dist/islanders.html)'})
                res += await pg.evaluate(MOD_JS)
                if a.interiors: res.append(await pg.evaluate(IX_JS))
            if ROVERS:    # build.py --rovers: the cove's pieces, its houses and the whole cove only
                res = [r for r in res if r['name'] not in MODULAR_SKIP]
                miss = await pg.evaluate("()=>window._api.kitCoverage().filter(k=>/^kr-/.test(k))")
                res.append({'name': 'kit-coverage', 'ok': not miss, 'detail': ('not placed: ' + ', '.join(miss)) if miss else 'every rovers def placed (the rovers page lays out only those; the sheet is dist/islanders.html)'})
                res += await pg.evaluate(ROV_JS)
                if a.interiors: res.append(await pg.evaluate(IX_JS))   # the rover houses carry their ISMOD record (r.ism) as the modular page's do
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
MODULAR = any(os.path.basename(x).startswith('islanders-modular') for x in sys.argv[1:])
ROVERS = any(os.path.basename(x).startswith('islanders-rovers') for x in sys.argv[1:])
MODULAR_SKIP = {'kit-coverage', 'mine-sources', 'life-records', 'voth-trades', 'buildings-furnished'}
if CHAPTERS:
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
    import hall_verify
if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('html'); ap.add_argument('--views'); ap.add_argument('--all-views', action='store_true'); ap.add_argument('--only')
    ap.add_argument('--cut', action='store_true'); ap.add_argument('--night', action='store_true'); ap.add_argument('--interiors', action='store_true')
    ap.add_argument('--cam'); ap.add_argument('--eval'); ap.add_argument('--assert', dest='assert_', action='store_true'); ap.add_argument('--out', default='shots'); ap.add_argument('--size', default='1280x800')
    asyncio.run(run(ap.parse_args()))
