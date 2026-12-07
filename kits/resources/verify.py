#!/usr/bin/env python3
"""Headless check for the Resources kit (the ore nodes).

  python3 verify.py dist/resources.html [--views "Opening|Small tents"] [--cut] [--night] [--cam cx,cy,cz,tx,ty,tz]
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
 const over=F.filter(f=>f.ex>1.6||f.ez>1.6);R.push({name:'inside-declared-footprint',ok:!over.length,detail:over.length?over.map(f=>`${f.key} ${f.bw}x${f.bd} vs ${f.w}x${f.d}`).join(' | '):F.length+' sites within their footprint + 0.8 m'});
 const hh=F.filter(f=>f.eh>1.5);R.push({name:'inside-declared-height',ok:!hh.length,detail:hh.length?hh.map(f=>`${f.key} h ${f.bh} vs ${f.h}`).join(' | '):'ok'});
 R.push({name:'no-nan',ok:A.nanSweep()===0,detail:'nan meshes: '+A.nanSweep()});
 const T=A.tags().audit;R.push({name:'tags-vocabulary',ok:T.unknown===0&&T.missingCulture===0,detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknown '+T.unknown+(T.unknown?' '+JSON.stringify(T.unknownValues)+JSON.stringify(T.unknownKeys):'')});
 R.push({name:'kit-coverage',ok:A.kitCoverage().length===0,detail:A.kitCoverage().join(', ')||'every def placed'});
 const heavy=F.filter(f=>f.tris>(f.budget||120000));R.push({name:'triangle-budget',ok:!heavy.length,detail:heavy.length?heavy.map(f=>f.key+' '+f.tris+' > '+f.budget).join(' | '):'heaviest '+Math.max(...F.map(f=>f.tris))});
 const nf=A.doors().filter(d=>!d.front||d.front.source==='default');R.push({name:'front-declared',ok:!nf.length,detail:nf.length?nf.map(d=>d.key).join(', '):A.doors().length+' nodes carry a declared front'});
 {const N=A.REG.filter(r=>r.kind==='res-node'),E=[];const ok=(c,t)=>{if(!c)E.push(t);};
  for(const k of Object.keys(RES_ORE.kinds))for(const g of Object.keys(RES_ORE.grades)){const r=N.find(x=>x.key===resNodeKey(k,g));
   ok(r,'no node '+resNodeKey(k,g));if(r){const K=RES_ORE.kinds[k],h=r.tags.harvest||{};ok(r.tags.rock===k&&r.tags.level===g,r.key+' tags');
    ok(h.item===K.item&&h.efficiency===RES_ORE.grades[g].yield&&h.works===K.works,r.key+' harvest');ok(r.tags.culture==='generic',r.key+' culture');}}
  let srcTotal=0;
  for(const k of Object.keys(RES_ORE.kinds)){
   const srcs=typeof RES_SOURCES!=='undefined'&&RES_SOURCES[k];
   ok(Array.isArray(srcs)&&srcs.length>=2,'missing >=2 natural sources for '+k);
   if(srcs){srcTotal+=srcs.length;for(let v=0;v<srcs.length;v++){ok(N.some(x=>x.tags.rock===k&&x.v===v),'missing showcase variant v='+v+' for '+k);}}}
  ok(resSourceVariant('gold',{placer:true})===1&&resSourceVariant('tin',{placer:true})===1,'placer variant resolves to alluvial bar');
  ok(resSourceVariant('copper',{province:'basalt'})===1&&resSourceVariant('copper',{province:'rift'})===2,'copper province variants');
  ok(resSourceVariant('silica',{ruin:true})===2,'silica ruin trinitite variant');
  const n=(id,kind,grade,x,z)=>({id,kind,grade,x,z}),M={x:0,z:0,works:'mine'},D={x:0,z:0,works:'derrick'};
  ok((resSource(M,[n('a','iron','low',50,0),n('b','copper','high',100,0)])||{}).node==='a','nearest first');
  ok((resSource(M,[n('a','coal','low',80,0),n('b','gold','medium',0,80)])||{}).node==='b','a tie goes to the higher grade');
  ok(resSource(M,[n('a','iron','high',RES_ORE.works.mine.radius+1,0)])===null,'nothing beyond the radius');
  ok((resSource(M,[n('o','oil','high',10,0),n('s','sulfur','low',60,0)])||{}).node==='s','a mine never takes oil');
  ok((resSource(D,[n('s','sulfur','high',10,0),n('o','oil','low',90,0)])||{}).node==='o','a derrick takes only oil');
  ok(resSource(D,[n('c','coal','high',10,0)])===null,'a derrick with no oil in reach stands idle');
  ok(resWorksOf({key:'ind_pumpjack'})==='derrick'&&resWorksOf({tags:{role:'mine'}})==='mine'&&resWorksOf({key:'iw-house-rumah',tags:{}})===null,'which works a building is');
  ok(resRate('low','mine')*2===resRate('medium','mine')&&resRate('medium','mine')*2===resRate('high','mine'),'yield x0.5, x1, x2');
  const nk=Object.keys(RES_ORE.kinds).length*Object.keys(RES_ORE.grades).length;
  const wantSites=nk+(srcTotal-Object.keys(RES_ORE.kinds).length);
  R.push({name:'resource-nodes',ok:N.length===wantSites&&!E.length,detail:E.length?E.join(', '):N.length+' placed sites across '+Object.keys(RES_ORE.kinds).length+' kinds ('+nk+' grade defs, '+srcTotal+' natural geological sources), tagged rock, level, harvest; rules checked'});}
 {const bare=[],sampled=new Set(['ground']);let meshes=0;
  WORLD.traverse(m=>{if(!m.isMesh||!m.visible||!m.material)return;const mt=m.material,mk=m.userData&&m.userData.mk||'';
   if(mt.isMeshBasicMaterial||mt.transparent||mk==='glow'||mk==='glass'||mk==='water')return;
   meshes++;if(mt.map&&mt.map.image){if(SV_LIB[mk])sampled.add(SV_LIB[mk]);}else bare.push(mk||m.name||'mesh');});
  const packed=Object.keys((typeof KMAT_SIDE!=='undefined'&&KMAT_SIDE.resources)||{}),unsampled=packed.filter(f=>!sampled.has(f));
  R.push({name:'pbr-textures-and-pack',ok:meshes>=35&&!bare.length&&!unsampled.length,detail:bare.length||unsampled.length?'bare: '+bare.join(',')+' | unsampled: '+unsampled.join(','):meshes+' opaque meshes, 0 bare; '+sampled.size+'/'+packed.length+' packed PBR families sampled'});}
 {const E=[];const ok=(c,t)=>{if(!c)E.push(t);};const G=window.RES_GEO,D=G&&G.data();ok(D&&D.format==='krator-geology','no geology data');
  let st=null;if(D){const dx=D.grid.fullW===1549?0:272,dz=D.grid.fullW===1549?0:330,t={x0:(662+dx)*2000,z0:(365+dz)*2000,x1:(722+dx)*2000,z1:(425+dz)*2000},a=G.nodesIn(t),b=G.nodesIn(t);
   ok(a.length>50&&JSON.stringify(a.map(n=>n.id))===JSON.stringify(b.map(n=>n.id)),'the field is not deterministic or is empty');
   ok(a.every(n=>RES_ORE.kinds[n.kind]&&RES_ORE.grades[n.grade]),'a node of an unknown kind');
   ok(typeof RES_LEDGERDATA!=='undefined'&&RES_LEDGERDATA&&Object.keys(RES_LEDGERDATA.polities).length>=20,'no ledger');
   st=window._geomap&&window._geomap.open();ok(st&&st.nodes>0,'the geology map drew no nodes');if(window._geomap)window._geomap.close();}
  const au=typeof RES_LEDGERDATA!=='undefined'&&RES_LEDGERDATA?RES_LEDGERDATA.audit:{ok:false,failures:[]};
  R.push({name:'node-field',ok:!E.length,detail:E.length?E.join(', '):'geology '+D.source+'; '+(st?st.nodes+' nodes in the Kautoa window ('+Object.entries(st.byKind).map(e=>e.join(' ')).join(', ')+'), '+st.placers+' placers':'')+'; fairness audit '+(au.ok?'ok':au.failures.length+' findings (data/ledger.json audit)')});}
 return R;}"""
async def run(a):
    os.makedirs(a.out, exist_ok=True); bad = False
    q = ['t=4']
    if a.only: q.append('only=' + a.only)
    async with verify_page(a.html, here=os.path.dirname(os.path.abspath(__file__)), size=a.size, query='?' + '&'.join(q), settle_ms=0) as V:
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
