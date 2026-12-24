#!/usr/bin/env python3
"""Headless check for the Dust-Devils kit (the fourteen camp pieces standing and shattered, the two HQs
laid by core/camp's outlaw HQ programme on their canyons).

  python3 verify.py dist/dust-devils.html [--views "Opening"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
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
 const nf=A.doors().filter(d=>!d.front||d.front.source==='default');R.push({name:'front-declared',ok:!nf.length,detail:nf.length?nf.map(d=>d.key).join(', '):A.doors().length+' pieces carry a declared front'});
 /* the pieces: every DDVFIX piece placed standing and drawn, each keeps its rules, each with rooms gave its item; every planned
    door was cut and given a leaf; the shattered ones carry no rooms and are watched as ruins */
 const PX=A.REG.filter(r=>r.ddv&&!r.parent),E=[];const ok=(c,t)=>{if(!c)E.push(t);};
 for(const id of DDVFIX.ids){const r=PX.find(q=>q.ddv===id&&q.ddvState==='standing');if(!r){E.push(id+' not placed standing');continue;}
  const c=DDVFIX.check(id);if(c.length)E.push(c.join('; '));if(!(r.bbox.mx[1]-r.bbox.mn[1]>.9))E.push(id+' drawn height');
  if(DDVFIX.PIECES[id].room&&!(r.ix&&r.ix.rooms&&r.ix.rooms.length))E.push(id+' has no rooms');}
 const DC=(globalThis.KDOORCUT||{}).dustdevil||{planned:0,cut:0,uncut:0};
 const plannedDoors=PX.filter(r=>r.ix&&!r.ix.skip).reduce((n,r)=>n+r.ix.rooms.reduce((m,q)=>m+q.doors.length,0),0);
 ok(DC.planned===plannedDoors&&DC.uncut===0,'doors cut '+DC.cut+' of '+DC.planned+', planned '+plannedDoors);
 const sh=PX.filter(r=>r.ddvState==='shattered');ok(sh.length>=6&&sh.every(r=>r.ix&&r.ix.skip),'shattered pieces '+sh.length);
 const ru=typeof KRUINS!=='undefined'&&KRUINS.watched?KRUINS.watched.length:-1;ok(ru<0||ru>=sh.length,'ruins watched '+ru+' for '+sh.length+' shattered');
 /* the opening rule on the page's own record, and its negative: a door with no closer fails */
 const neg=DDVFIX.openings(Object.assign({},DDVFIX.PIECES.wickiup,{openings:[{at:'door',closer:null}]})).length>0&&DDVFIX.openings(DDVFIX.PIECES.wickiup).length===0;
 R.push({name:'dustdevil-pieces',ok:!E.length&&neg,detail:(E.length?'FAILED '+E.slice(0,6).join(' | '):PX.length+' pieces, '+DC.cut+' planned doors cut with leaves, '+sh.length+' shattered watched')+(neg?'  (negative fails: a door with no closer)':'  NEGATIVE DID NOT FAIL')});
 /* the HQs: laid by core/camp's outlaw HQ programme on both canyons, every required slot a piece, no lot over another, water held */
 const HE=[];for(const s of['summer','winter']){const L=DDV_HQ_LAST[s];if(!L){HE.push(s+' not drawn');continue;}if(L.error){HE.push(s+': '+L.error);continue;}
  const by={};for(const p of L.pl.pieces)by[p.slot]=1;for(const k of KCAMP.outlawHQ.REQUIRED)if(!by[k])HE.push(s+': no '+k);
  const ov=DDVFIX.overlaps(L.pl);if(ov.length)HE.push(s+' overlap '+ov[0]);if(!DDVFIX.tinajaHolds(L.rec).ok)HE.push(s+' water');}
 R.push({name:'dustdevil-hq',ok:!HE.length,detail:HE.length?'FAILED '+HE.join(' | '):['summer','winter'].map(s=>s+' '+DDV_HQ_LAST[s].rec.stage+' '+DDV_HQ_LAST[s].rec.census.total+' people, '+DDV_HQ_LAST[s].pl.pieces.length+' pieces').join('; ')});
 return R;}"""
# with --interiors: every standing piece with rooms is planned into rooms and furnished, with no error; the shattered and the open
# pieces (an item with skip) have none
IX_JS = r"""()=>{if(typeof SVIX==='undefined'||!SVIX||!SVIX.on)return {name:'dustdevil-interiors',ok:false,detail:'interiors not on'};
 const H=REG.filter(r=>!r.parent&&r.ddv&&r.ix&&!r.ix.skip),live=H.length;
 const empty=H.filter(r=>!(r.interior&&r.interior.rooms)).map(r=>r.key+'#'+r.v);
 const ok=SVIX.buildings===live&&!SVIX.errors.length&&SVIX.rooms>=live&&SVIX.pieces>=live*3&&!empty.length;
 return {name:'dustdevil-interiors',ok,detail:SVIX.buildings+'/'+live+' pieces planned, '+SVIX.rooms+' rooms, '+SVIX.pieces+' pieces'+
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
