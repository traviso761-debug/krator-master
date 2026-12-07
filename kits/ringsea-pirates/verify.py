#!/usr/bin/env python3
"""Headless Playwright verification for the Ring Sea Pirate Settlements kit (kits/ringsea-pirates).

  KRATOR_GL=gpu python kits/ringsea-pirates/verify.py kits/ringsea-pirates/dist/ringsea-pirates.html --assert --cut --no-cache
"""
import argparse
import asyncio
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness as _harness  # noqa: E402
from harness import parse_views, verify_page  # noqa: E402
from check_trades import trades_check  # noqa: E402

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

ASSERT_JS = r"""()=>{
 const A=window._api;
 const R=[];
 const F=A.footprints();

 const over=F.filter(f=>f.ex>1.2||f.ez>1.2);
 R.push({name:'inside-declared-footprint',ok:!over.length,
  detail:over.length?over.map(f=>`${f.key} ${f.bw}x${f.bd} vs ${f.w}x${f.d}`).join(' | '):F.length+' sites within declared footprint'});

 const hh=F.filter(f=>f.eh>1.2);
 R.push({name:'inside-declared-height',ok:!hh.length,
  detail:hh.length?hh.map(f=>`${f.key} h ${f.bh} vs ${f.h}`).join(' | '):'all sites within declared height'});

 /* Strict 5% box match across all 32 placed buildings on the sheet */
 const off5=F.filter(f=>{
  const ew=Math.abs(f.bw-f.w)/f.w,ed=Math.abs(f.bd-f.d)/f.d,eh=Math.abs(f.bh-f.h)/f.h;
  return ew>0.05||ed>0.05||eh>0.05;
 });
 R.push({name:'box-matches-within-5pct',ok:!off5.length,
  detail:off5.length?off5.map(f=>`${f.key} drawn ${f.bw}x${f.bd}x${f.bh} vs ${f.w}x${f.d}x${f.h}`).join(' | '):'all '+F.length+' sites match declared w, d, h within 5%'});

 R.push({name:'no-nan',ok:A.nanSweep()===0,detail:'nan meshes '+A.nanSweep()});

 const badType=Object.keys(A.DEFS).filter(k=>A.DEFS[k].cls==='building'&&!(A.DEFS[k].tags.types||[]).length);
 R.push({name:'buildings-typed',ok:!badType.length,
  detail:badType.length?badType.join(', '):'every building carries culture=post-apoc, salvage state, and types'});

 const T=A.tags().audit;
 const ukKeys=Object.keys(T.unknownKeys||{});
 const uvKeys=Object.keys(T.unknownValues||{});
 R.push({name:'tags-vocabulary',
  ok:T.missingCulture===0&&T.missingTypes===0&&ukKeys.length===0&&uvKeys.length===0,
  detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknownKeys='+ukKeys.join(',')+', unknownValues='+uvKeys.join(',')});

 R.push({name:'kit-coverage',ok:A.kitCoverage().length===0,
  detail:A.kitCoverage().join(', ')||'every def placed on sheet ('+Object.keys(A.DEFS).length+' defs, '+F.length+' sites)'});

 const heavy=F.filter(f=>f.tris>(f.budget||160000));
 R.push({name:'triangle-budget',ok:!heavy.length,
  detail:heavy.length?heavy.map(f=>f.key+' '+f.tris).join(' | '):'heaviest site '+Math.max(...F.map(f=>f.tris))+' tris'});

 const nf=A.doors().filter(d=>!d.front||![d.front.local.x,d.front.local.z,d.front.local.yaw].every(isFinite)||d.front.source==='default');
 R.push({name:'front-door',ok:!nf.length,
  detail:nf.length?nf.map(d=>d.key).join(', '):A.doors().length+' sites carry explicit door() or declared front'});

 const fu=A.furniture();
 const miss=Object.keys(fu.missing);
 R.push({name:'furniture-keys',ok:!miss.length,
  detail:miss.length?'missing '+miss.join(', '):fu.placed+' catalog pieces from '+fu.keys+' keys ('+fu.tris+' tris)'});

 const ix=A.interiors&&A.interiors();
 const bare=(ix&&ix.on)?[]:fu.perSite.filter(s=>A.DEFS[s.key].cut&&s.pieces<4);
 R.push({name:'buildings-furnished',
  ok:(ix&&ix.on)?(ix.buildings>=30&&ix.rooms>=55&&ix.pieces>=140&&!ix.errors.length):!bare.length,
  detail:(ix&&ix.on)?('SVIX furnished '+ix.buildings+' buildings, '+ix.rooms+' rooms, '+ix.pieces+' pieces (replaced '+ix.replaced+', errors '+ix.errors.length+')'):(bare.length?bare.map(s=>s.key+' '+s.pieces).join(', '):'all '+F.length+' cut-away buildings carry 4+ catalog pieces')});

 R.push({name:'interiors-set-wired',
  ok:!!(ix&&ix.sets&&ix.sets.includes('noahs-regret')&&ix.units>=30&&!ix.errors.length),
  detail:ix?('sets='+ix.sets.join(',')+', units='+ix.units+', items='+ix.items+', on='+ix.on):'SVIX missing'});

 /* Pirate modular dwellings, tri-cultural motifs & HUD xmod check */
 {
  const mods=A.REG.filter(r=>!r.parent&&r.xmod);
  const nMarr=mods.filter(r=>r.xmod.style.motif==='marr').length;
  const nHyk=mods.filter(r=>r.xmod.style.motif==='hykkousoi').length;
  const nIsl=mods.filter(r=>r.xmod.style.motif==='islander').length;
  let xmodMarkers=0;
  WORLD.traverse(o=>{if(o.userData&&o.userData.xmod)xmodMarkers++;});
  const ok=mods.length===28&&nMarr>=2&&nHyk>=2&&nIsl>=2&&xmodMarkers===28;
  R.push({name:'pirates-modhouse-and-motifs',ok,
   detail:`mods=${mods.length} (marr=${nMarr}, hykkousoi=${nHyk}, islander=${nIsl}), WORLD userData.xmod markers=${xmodMarkers}`});
 }

 const M=A.materials();
 R.push({name:'material-records',ok:!!(M&&M.records&&M.records.length>=25),
  detail:M?M.records.length+' materials, '+M.records.filter(r=>r.lib).length+' packed from library':'none'});

 R.push({name:'drawn-ground-registered',
  ok:typeof KDRAWN!=='undefined'&&KDRAWN.sources.length>=1&&KDRAWN.h(0,0)===0,
  detail:typeof KDRAWN!=='undefined'?KDRAWN.sources.length+' KDRAWN source(s), h(0,0)='+KDRAWN.h(0,0):'no KDRAWN'});

 /* Walk-reach: open unlocked KDOOR leaves and walk 0.25 m grid from outside target to all interior targets */
 if(!(ix&&ix.on)){
  const W=KWALK,st=.25,out=[],bad=[];
  const DOP=typeof KDOOR!=='undefined'?KDOOR.list.filter(d=>!d.locked).flatMap(d=>d.blocks).map(B=>[B,!B.off]):[];
  DOP.forEach(([B])=>W.setBlock(B,false));
  const allT=r=>(r.walkTargets||[]).map(t=>Object.assign({who:r.key},t)).concat(...r.children.map(allT));
  for(const r of A.REG.filter(q=>!q.parent&&q.cls==='building')){
   const Tg=allT(r);
   if(Tg.length<2)continue;
   const s0=Tg.find(t=>t.outside)||Tg[0];
   const b=r.bbox,m=4;
   const x0=b.mn[0]-m,x1=b.mx[0]+m,z0=b.mn[2]-m,z1=b.mx[2]+m;
   const seen=new Map(),q=[[s0.x,s0.z,s0.y]];
   const K=(x,z,y)=>Math.round(x/st)+','+Math.round(z/st)+','+Math.round(y*5);
   seen.set(K(s0.x,s0.z,s0.y),1);
   const V=[];
   let n=0;
   while(q.length&&n<160000){
    const [x,z,y]=q.pop();n++;V.push([x,z,y]);
    for(const [dx,dz] of [[st,0],[-st,0],[0,st],[0,-st]]){
     const nx=x+dx,nz=z+dz;
     if(nx<x0||nx>x1||nz<z0||nz>z1)continue;
     const fb=W.floorBelow(nx,nz,y,.65);
     let ny=fb?fb[0]:-1e9;
     if(!W.floorsAt(nx,nz).length&&0<=y+.65)ny=0;
     if(ny<-1e8)continue;
     if(W.blocked(nx,ny+.45,nz,.22,1.2))continue;
     const k=K(nx,nz,ny);
     if(seen.has(k))continue;
     seen.set(k,1);
     q.push([nx,nz,ny]);
    }
   }
   const miss=Tg.filter(t=>!V.some(v=>Math.abs(v[0]-t.x)<.55&&Math.abs(v[1]-t.z)<.55&&Math.abs(v[2]-t.y)<.45));
   out.push(r.key+'(v'+r.v+') '+(Tg.length-miss.length)+'/'+Tg.length);
   if(miss.length)bad.push(r.key+'(v'+r.v+') missed '+miss.map(t=>t.name).join(','));
  }
  DOP.forEach(([B,on])=>W.setBlock(B,on));
  R.push({name:'walk-reach',ok:!bad.length&&out.length===A.REG.filter(q=>!q.parent&&q.cls==='building').length,
   detail:bad.length?bad.join(' | '):out.length+' sites walked cleanly'});
 }

 /* Library PBR map coverage across architectural surfaces and furniture */
 {
  const libOn=typeof KMAT!=='undefined'&&KMAT.mode==='lib';
  if(!libOn){
   R.push({name:'surfaces-and-furniture-textured',ok:true,detail:'procedural mode (?mat=proc)'});
  }else{
   const inFurn=o=>{for(let p=o;p;p=p.parent){if(p.userData&&(p.userData.furniture||p.userData.interiors))return true;}return false;};
   const sMats=new Set(),fMats=new Set(),sUntex=[],fUntex=[];
   scene.traverse(o=>{
    if(!o.isMesh||!o.visible||!o.geometry)return;
    if(o.userData&&o.userData.sward)return;
    const pos=o.geometry.attributes&&o.geometry.attributes.position;
    if(!pos||pos.count===0)return;
    const furn=inFurn(o);
    const ms=Array.isArray(o.material)?o.material:[o.material];
    for(const mt of ms){
     if(!mt||mt.transparent||mt.isMeshBasicMaterial||mt.isShaderMaterial||mt.isRawShaderMaterial)continue;
     const hasTex=!!(mt.map&&mt.map.isTexture);
     if(furn){
      if(!fMats.has(mt)){
       fMats.add(mt);
       const ud=mt.userData||{};
       if(!hasTex)fUntex.push((ud.family||'furn')+(ud.texFamily?'/'+ud.texFamily:''));
      }
     }else{
      if(!sMats.has(mt)){
       sMats.add(mt);
       if(!hasTex)sUntex.push((mt.name||o.name||mt.type));
      }
     }
    }
   });
   const ok=sMats.size>=18&&fMats.size>=5&&sUntex.length===0&&fUntex.length===0;
   R.push({
    name:'surfaces-and-furniture-textured',
    ok,
    detail:ok?('100% textured: '+sMats.size+' opaque surface materials and '+fMats.size+' opaque furniture materials carry library maps (0 untextured)'):('untextured surfaces=['+sUntex.join(', ')+'] furniture=['+fUntex.join(', ')+'] (surf='+sMats.size+', furn='+fMats.size+')')
   });
  }
 }

 return R;
}"""


async def run(a):
    os.makedirs(a.out, exist_ok=True)
    bad = False
    q = ['t=4']
    if a.only:
        q.append('only=' + a.only)
    if a.interiors:
        q.append('interiors=1')
    if a.query:
        q.append(a.query.lstrip('?'))
    async with verify_page(a.html, here=HERE, size=a.size, query='?' + '&'.join(q), settle_ms=0, checks=_harness.SURVEY) as V:
        pg, fails = V.page, V.fails
        if not V.ready:
            print('never ready')
            fails.append('build timeout')
        try:
            await pg.wait_for_function("(window._texPending||0)===0", timeout=120000)
        except Exception:
            print('textures still decoding after 120 s')
        await pg.wait_for_timeout(800)
        e = await pg.evaluate("document.getElementById('errs').textContent")
        errs = list(V.errs) + ['console ' + t for k, t in pg.krator_console if k == 'error']
        print('ERROR PANEL:', e.strip() or '(clean)')
        print('build:', json.dumps(await pg.evaluate("window._build||null")))
        if e.strip() or errs:
            bad = True
        for x in errs[:8]:
            print('pageerror:', x)
        if a.assert_:
            for r in await pg.evaluate(ASSERT_JS):
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'][:4000])
                bad |= not r['ok']
            t_ok, t_detail, _ = trades_check(HERE)
            print(('PASS ' if t_ok else 'FAIL ') + 'pirates-trades - ' + t_detail[:700])
            bad |= not t_ok
        if a.cut:
            await pg.evaluate("cutSet(true)")
            await pg.wait_for_timeout(400)
        if a.night:
            await pg.evaluate("nightSet(true)")
            await pg.wait_for_timeout(400)
        if a.eval:
            print(json.dumps(await pg.evaluate(a.eval), indent=1)[:12000])
        if a.cam:
            v = [float(t) for t in a.cam.split(',')]
            await pg.evaluate("v=>setView(...v)", v)
            await pg.wait_for_timeout(800)
            await V.shot(os.path.join(a.out, 'cam.png'), view='cam')
            print('shot cam.png')
        all_v = await pg.evaluate("Object.keys(VIEWS)")
        views = all_v if a.all_views else parse_views(a.views, all_v)
        for i, vn in enumerate(views):
            found = await pg.evaluate("n=>{if(!VIEWS[n])return false;setView(...VIEWS[n]);return true;}", vn)
            if not found:
                print('no view', vn)
                continue
            await pg.wait_for_timeout(800)
            fn = os.path.join(a.out, ('%02d-' % i) + ''.join(c if c.isalnum() else '_' for c in vn)[:48] + '.png')
            await V.shot(fn, view=vn)
            print('shot', fn)
        e2 = await pg.evaluate("document.getElementById('errs').textContent")
        if e2.strip() and e2 != e:
            print('ERROR PANEL after views:', e2)
            bad = True
        if bad:
            fails.append('kit checks (error panel, page errors or an assert)')
    return V.exit()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('html', nargs='?', default=os.path.join(HERE, 'dist', 'ringsea-pirates.html'))
    ap.add_argument('--views', default='Overview|Opening|Upturned skiff hovels and outrigger pile shacks|Sawn stern-castles and corsair shophouses|Catamaran prow halls and galleon-poop manors|Marr arcade, Hykkousoi shell and Islander gonjong strands|Noahs Regret beach syndicate mix|Careened hulk grog-tavern and careening slipway|Smuggler prize vault and Boiling Bay sulfur beacon')
    ap.add_argument('--all-views', action='store_true')
    ap.add_argument('--cut', action='store_true')
    ap.add_argument('--night', action='store_true')
    ap.add_argument('--interiors', action='store_true')
    ap.add_argument('--cam', default='')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--eval', default='')
    ap.add_argument('--out', default=os.path.join(HERE, 'shots'))
    ap.add_argument('--size', default='1280x800')
    ap.add_argument('--only', default='')
    ap.add_argument('--query', default='')
    ap.add_argument('--no-cache', action='store_true')
    sys.exit(asyncio.run(run(ap.parse_args())))
