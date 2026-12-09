#!/usr/bin/env python3
"""Headless check for the Warden cliff-town kit (the seven pieces of openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3).

  python3 verify.py dist/warden-cliff.html [--views "Opening"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
                                [--assert] [--eval "()=>..."] [--out shots] [--size 1280x800] [--only key1,key2] [--all-views]

Taken from kits/kimr/verify.py (2026-12-05; it from kits/resources): the shared harness (tools/harness.py) serves the page, waits for window._ready,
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
 /* the pieces: every def placed in each variant, and each drew what its record holds */
 const E=[],ok=(c,t)=>{if(!c)E.push(t);},by=k=>A.REG.filter(r=>r.key===k&&!r.parent);
 const O=by('wd-octagon');ok(O.length===4,'octagons placed '+O.length);
 for(const r of O){const Q=WD.oct(r.v),S=r.wd||{};ok(S.columns===8&&S.brackets===8&&S.roofs===Q.tiers&&S.knobs===8*Q.tiers,'octagon v'+r.v+' '+JSON.stringify(S));
  ok(S.roofKey===(Q.civic?'tileG':'shingle'),'octagon v'+r.v+' roof '+S.roofKey);ok(Q.rise>.15&&Q.rise<.2,'octagon v'+r.v+' stair rise '+Q.rise);}
 const Ch=by('wd-chaitya');ok(Ch.length===2,'chaityas placed '+Ch.length);
 for(const r of Ch){const C=WD.chaitya(r.v),S=r.wd||{};ok(S.gavaksas===C.gav.length&&S.gavaksas>=8&&S.pillars===2+C.hallPillars.length&&S.bands===2*C.rows.length,'chaitya v'+r.v+' '+JSON.stringify(S));
  ok(C.hallH>C.crown&&C.ls>C.door.h&&C.door.h>=2.1,'chaitya v'+r.v+' hall/screen/door heights');}
 const Al=by('wd-alcove');ok(Al.length===2,'alcoves placed '+Al.length);
 for(const r of Al){const P=WD.alcovePlan(r.v),S=r.wd||{},C=KPUEBLO.checkAll(P),bad=Object.keys(C).filter(k=>!C[k].ok),Ac=WD.alcove(r.v,P);
  ok(!bad.length&&!P.errors.length,P.id+' core/pueblo checks: '+bad.join(','));ok(S.cells===P.cells.length,P.id+' cells drawn '+S.cells);
  ok(S.doors===P.rooms.filter(q=>q.face==='door').length,P.id+' doors drawn '+S.doors);ok(S.hatches===P.hatches.length&&S.ladders===P.ladders.length,P.id+' hatches/ladders');
  ok(Ac.yB>P.bounds.h+1.9,P.id+' the overhang clears the ladder poles');
  const kids=SVTAGS?SVTAGS.query({parent:r.tid}):[];ok(kids.filter(k=>k.kind==='room').length===P.rooms.length,P.id+' rooms registered '+kids.filter(k=>k.kind==='room').length);}
 const Kv=by('wd-kiva');ok(Kv.length===2,'kivas placed '+Kv.length);
 for(const r of Kv){const S=r.wd||{},D=WD.kiva(r.v);ok(S.kiva===1&&S.niche===16&&S.radius===D.K.rad&&D.niche>D.K.rad+.35,'kiva v'+r.v+' '+JSON.stringify(S));}
 const Ga=by('wd-gallery');ok(Ga.length===2,'galleries placed '+Ga.length);
 for(const r of Ga){const S=r.wd||{},G=WD.gallery(r.v);ok(S.stilts===G.nb+1&&S.struts===G.nb+1&&S.planks>=8,'gallery v'+r.v+' '+JSON.stringify(S));}
 const Br=by('wd-bridge');ok(Br.length===2,'bridges placed '+Br.length);
 for(const r of Br){const S=r.wd||{},B=WD.bridge(r.v);ok(Math.abs(S.planks-B.span/B.plank)<2&&S.hangers>=2*(B.span-2),'bridge v'+r.v+' '+JSON.stringify(S));
  ok(Math.abs(wdDeckY(B,B.span/2)-B.yA)<1e-9&&Math.abs(wdDeckY(B,0)-(B.yA-B.sag))<1e-9,'bridge v'+r.v+' deck curve');}
 const Ho=by('wd-hoist');ok(Ho.length===2,'hoists placed '+Ho.length);
 for(const r of Ho){const S=r.wd||{};ok(S.sheaves===2&&S.baskets===2&&S.ropes===4,'hoist v'+r.v+' '+JSON.stringify(S));}
 /* the Hall's shape: the kiva is round_kiva's (its clamps); the negative: a plan with a front room raised over the cell behind */
 const k9=kmKivaRec({radius:9,wall_h:1}),shape=k9.rad===7&&k9.wallH===2.2&&k9.tiers.length===4&&Math.abs(k9.tiers[3].ri1-.9)<1e-9;
 const P2=JSON.parse(JSON.stringify(WD.alcovePlan(0)));Object.defineProperty(P2,'byId',{value:KPUEBLO.link(P2.cells),enumerable:false});
 const fc=P2.cells.find(c=>c.row===0);if(fc)fc.storeys=9;const neg=KPUEBLO.check.terraces(P2);
 R.push({name:'warden-pieces',ok:!E.length&&shape&&!neg.ok,detail:(E.length?'FAILED '+E.join(' | '):[...O,...Ch,...Al,...Kv,...Ga,...Br,...Ho].map(r=>r.key+'/'+r.v+' '+r.tris).join(', '))+(shape?'':'  [kmKivaRec lost round_kiva\'s clamps]')+(neg.ok?'  [its negative did not fail]':'  (negative fails: a front room raised to nine storeys)')});
 const MW=A.REG.filter(r=>r.key.indexOf('wd-mod-')===0&&!r.parent);
 if(MW.length){const ME=[],wok=(c,t)=>{if(!c)ME.push(t);};
  for(const r of MW){const S=r.wd||{},Hr=r.wdmod;wok(!!Hr,r.key+' missing wdmod');if(!Hr)continue;
   const built=WDMOD.planOf(Hr,Hr.frame.cliffDrawn?{}:{cliff:{drawn:false}}),P=built.plan,C=KPUEBLO.checkAll(P),bad=Object.keys(C).filter(k=>!C[k].ok);
   wok(!bad.length&&!P.errors.length,P.id+' pueblo checks: '+bad.join(','));
   wok(S.cells===P.cells.length&&S.rooms===P.rooms.length,P.id+' hollow rooms '+S.rooms+'/'+P.rooms.length);
   wok(S.furnished>=P.rooms.length,P.id+' furnished '+S.furnished+'/'+P.rooms.length);
   if(Hr.wealth!=='civic')wok(S.eave!=='eaveTileG',P.id+' non-civic carried glazed tile eave');}
  const fu=A.furniture(),miss=Object.keys(fu.missing||{});wok(!miss.length,'missing catalog keys: '+miss.join(','));
  R.push({name:'warden-modular-pueblos',ok:!ME.length&&MW.length>=12,detail:ME.length?'FAILED '+ME.join(' | '):MW.length+' modular cliff-pueblos, '+fu.placed+' pieces placed'});}
 return R;}"""
async def run(a):
    os.makedirs(a.out, exist_ok=True); bad = False
    q = ['t=4']
    if a.only: q.append('only=' + a.only)
    async with verify_page(a.html, here=os.path.dirname(os.path.abspath(__file__)), size=a.size, query='?' + '&'.join(q), settle_ms=0, checks=_harness.SURVEY) as V:   # items 27, 28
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
    ap.add_argument('--cut', action='store_true'); ap.add_argument('--night', action='store_true')
    ap.add_argument('--cam'); ap.add_argument('--eval'); ap.add_argument('--assert', dest='assert_', action='store_true'); ap.add_argument('--out', default='shots'); ap.add_argument('--size', default='1280x800')
    sys.exit(asyncio.run(run(ap.parse_args())))
