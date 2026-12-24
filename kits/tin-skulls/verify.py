#!/usr/bin/env python3
"""Headless check for the Tin-Skulls kit (modular shanties on core/modhouse, the Launch wreck, the band's pieces, the HQ
programme on core/camp).

  python3 verify.py dist/tin-skulls.html [--views "Opening"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
                                [--assert] [--eval "()=>..."] [--out shots] [--size 1280x800] [--only key1,key2] [--all-views]

Taken from kits/archmen/verify.py (2026-12-14): the shared harness (tools/harness.py) serves the page, waits for window._ready,
prints the error panel and the build counters, runs the invariants with --assert (each kit check with its negative), and
screenshots each view. The clock is pinned (?t=4).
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
 const over=F.filter(f=>f.ex>1.6||f.ez>1.6);R.push({name:'inside-declared-footprint',ok:!over.length,detail:over.length?over.map(f=>`${f.key} ${f.bw}x${f.bd} vs ${f.w}x${f.d}`).join(' | '):F.length+' sites within their footprint + 0.8 m'});
 const hh=F.filter(f=>f.eh>1.5);R.push({name:'inside-declared-height',ok:!hh.length,detail:hh.length?hh.map(f=>`${f.key} h ${f.bh} vs ${f.h}`).join(' | '):'ok'});
 R.push({name:'no-nan',ok:A.nanSweep()===0,detail:'nan meshes: '+A.nanSweep()});
 const T=A.tags().audit;R.push({name:'tags-vocabulary',ok:T.unknown===0&&T.missingCulture===0,detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknown '+T.unknown+(T.unknown?' '+JSON.stringify(T.unknownValues)+JSON.stringify(T.unknownKeys):'')});
 R.push({name:'kit-coverage',ok:A.kitCoverage().length===0,detail:A.kitCoverage().join(', ')||'every def placed'});
 const heavy=F.filter(f=>f.tris>(f.budget||120000));R.push({name:'triangle-budget',ok:!heavy.length,detail:heavy.length?heavy.map(f=>f.key+' '+f.tris+' > '+f.budget).join(' | '):'heaviest '+Math.max(...F.map(f=>f.tris))});
 const nf=A.doors().filter(d=>!d.front||d.front.source==='default');R.push({name:'front-declared',ok:!nf.length,detail:nf.length?nf.map(d=>d.key).join(', '):A.doors().length+' houses carry a declared front'});
 /* the shanties: every record keeps every rule, every planned door was cut and given a leaf; the negative: the same record
    with a door left an open hole fails the rules */
 const H=A.REG.filter(r=>r.ts&&!r.parent),E=[];const ok=(c,t)=>{if(!c)E.push(t);};
 for(const r of H){const h=r.ts;const v=TSMOD.validate(h);ok(!v.length,h.id+': '+v.join('; '));ok(r.bbox.mx[1]-r.bbox.mn[1]>(h.state==='shattered'?.8:1.8),h.id+' drawn height');}
 const DC=(globalThis.KDOORCUT||{}).tinskull||{planned:0,cut:0,uncut:0};
 const plannedDoors=A.REG.filter(r=>!r.parent&&r.ix&&!r.ix.skip&&(r.ts||r.tsf||r.tsw)).reduce((n,r)=>n+r.ix.rooms.reduce((m,q)=>m+q.doors.length,0),0);
 ok(DC.planned===plannedDoors&&DC.uncut===0,'doors cut '+DC.cut+' of '+DC.planned+', planned '+plannedDoors);
 const kinds={};for(const d of TSK.drawn)kinds[d.site+'/'+d.kind]=(kinds[d.site+'/'+d.kind]||0)+1;
 ok(TSMOD.FRAMES.every(k=>Object.keys(kinds).some(q=>q.endsWith('/'+k))),'frames drawn '+JSON.stringify(kinds));
 ok(TSK.drawn.some(d=>d.state==='shattered'),'no shattered shanty drawn');
 const h0=H.find(r=>r.ts.state!=='shattered'),dk=h0?Object.keys(h0.ts.slots).find(k=>k.indexOf('door.')===0):null;
 const negOk=h0&&dk?TSMOD.validate(TSMOD.edit(h0.ts,{slot:dk,part:'openDoor'})).length>0:false;
 /* the band's pieces and the wreck: every one placed and drawn, each keeps its rules, each with rooms gave its item */
 const FX=A.REG.filter(r=>(r.tsf||r.tsw)&&!r.parent),FE=[];
 for(const id of TSFIX.ids.concat(TSFIX.wreckIds)){const w=id.indexOf('tsw-')===0,r=FX.find(q=>(w?q.tsw:q.tsf)===id);if(!r){FE.push(id+' not placed');continue;}
  const c=TSFIX.check(w?id:id);if(c.length)FE.push(c.join('; '));if(!(r.bbox.mx[1]-r.bbox.mn[1]>.3))FE.push(id+' drawn height');
  const P=TSFIX.PIECES[id];if((P&&P.room||id==='tsw-segment')&&!(r.ix&&r.ix.rooms&&r.ix.rooms.length))FE.push(id+' has no rooms');}
 R.push({name:'tinskull-fixed',ok:!FE.length,detail:FE.length?'FAILED '+FE.join(' | '):FX.length+' pieces ('+FX.map(r=>r.tsf||r.tsw).join(', ')+')'});
 /* the HQ: the shared outlaw HQ programme laid into the segment's bays; the boss, the vault and the cages each a room; the
    cistern holds the store's water (the CARGO rule) */
 const Q=tsHQrec(),seg=A.REG.find(r=>r.tsw==='tsw-segment'&&!r.parent),HE=[];
 if(Q.error)HE.push('hq: '+Q.error);else{const vk=Object.values(Q.kinds);for(const k of['audience','cell','guard'])if(vk.indexOf(k)<0)HE.push('no '+k+' bay');if(!Object.values(Q.byBay).some(v=>v.indexOf('vault')>=0))HE.push('no vault bay');
  const cw=TSFIX.cisternHolds(Q);if(!cw.ok)HE.push('the cistern holds '+cw.holds+' kg, the store needs '+cw.need);
  if(seg&&seg.ix&&seg.ix.rooms){const rk={};for(const r of seg.ix.rooms)rk[r.id]=r.kind;for(const b in Q.kinds){const id=Q.kinds[b]==='cell'?b+'a':b;if(rk[id]!==Q.kinds[b])HE.push(b+' drawn '+rk[id]+' not '+Q.kinds[b]);}}}
 R.push({name:'tinskull-hq',ok:!HE.length,detail:HE.length?'FAILED '+HE.join(' | '):'bays '+JSON.stringify(Q.byBay)+', water '+JSON.stringify(TSFIX.cisternHolds(Q))});
 R.push({name:'tinskull-shanties',ok:H.length>=24&&!E.length&&negOk,detail:(E.length?'FAILED '+E.slice(0,6).join(' | '):H.length+' shanties, '+DC.cut+' planned doors cut with leaves, '+JSON.stringify(kinds))+(negOk?'  (negative fails: a door left an open hole)':'  NEGATIVE DID NOT FAIL')});
 return R;}"""
# with --interiors: every house that is not abandoned is planned into rooms and furnished, with no error; the abandoned
# houses (an item with skip) have none
IX_JS = r"""()=>{if(typeof SVIX==='undefined'||!SVIX||!SVIX.on)return {name:'tinskull-interiors',ok:false,detail:'interiors not on'};
 const H=REG.filter(r=>!r.parent&&(r.ts||((r.tsf||r.tsw)&&r.ix&&!r.ix.skip))),liveOf=r=>r.ts?r.ts.state!=='shattered':true,live=H.filter(liveOf).length,dead=H.length-live;
 const empty=H.filter(r=>liveOf(r)&&!(r.interior&&r.interior.rooms)).map(r=>r.key+'#'+r.v);
 const ok=SVIX.buildings===live&&!SVIX.errors.length&&SVIX.rooms>=live&&SVIX.pieces>=live*4&&!empty.length;
 return {name:'tinskull-interiors',ok,detail:SVIX.buildings+'/'+live+' houses and pieces planned ('+dead+' abandoned, none), '+SVIX.rooms+' rooms, '+SVIX.pieces+' pieces'+
  (SVIX.errors.length?' ERRORS '+SVIX.errors.slice(0,4).join(' | '):'')+(empty.length?' NO ROOMS '+empty.join(','):'')};}"""
async def run(a):
    os.makedirs(a.out, exist_ok=True); bad = False
    q = ['t=4']
    if a.only: q.append('only=' + a.only)
    if a.interiors: q.append('interiors=1')
    async with verify_page(a.html, here=os.path.dirname(os.path.abspath(__file__)), size=a.size, query='?' + '&'.join(q), settle_ms=0, checks=_harness.SURVEY) as V:
        pg, fails = V.page, V.fails
        # page errors, then console errors: the harness has watched the console since before the load; take what the build
        # already logged, then listen on
        cons = ['console: ' + t for k, t in pg.krator_console if k == 'error']
        pg.on("console", lambda m: cons.append('console: ' + m.text) if m.type == 'error' else None)
        if not V.ready: print('never ready')
        try: await pg.wait_for_function("(window._texPending||0)===0", timeout=120000)
        except Exception: print('textures still decoding after 120 s')
        await pg.wait_for_timeout(800)
        e = await pg.evaluate("document.getElementById('errs').textContent")
        print('ERROR PANEL:', e.strip() or '(clean)'); print('build:', json.dumps(await pg.evaluate("window._build||null")))
        errs = V.errs + cons
        if e.strip() or errs: bad = True
        for x in errs[:8]: print('pageerror:', x)
        if a.assert_:
            for r in await pg.evaluate(ASSERT_JS):
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'][:700]); bad |= not r['ok']
        if a.assert_ and a.interiors:
            r = await pg.evaluate(IX_JS)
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
        if bad: fails.append('error panel, page errors or an invariant')
    return V.exit()
if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('html'); ap.add_argument('--views'); ap.add_argument('--all-views', action='store_true'); ap.add_argument('--only')
    ap.add_argument('--cut', action='store_true'); ap.add_argument('--night', action='store_true'); ap.add_argument('--interiors', action='store_true')
    ap.add_argument('--cam'); ap.add_argument('--eval'); ap.add_argument('--assert', dest='assert_', action='store_true'); ap.add_argument('--out', default='shots'); ap.add_argument('--size', default='1280x800')
    sys.exit(asyncio.run(run(ap.parse_args())))
