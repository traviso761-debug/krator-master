#!/usr/bin/env python3
"""Headless Playwright + GPU verification for the Free Giants / Vrivolci kit (`kits/vrivolci/PLAN.md`)."""
import argparse, asyncio, json, os, sys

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

 const over=F.filter(f=>f.ex>1.8||f.ez>1.8);
 R.push({name:'inside-declared-footprint',ok:!over.length,
  detail:over.length?over.map(f=>`${f.key} ${f.bw}x${f.bd} vs ${f.w}x${f.d}`).join(' | '):F.length+' sites within declared footprint'});

 const hh=F.filter(f=>f.eh>1.8);
 R.push({name:'inside-declared-height',ok:!hh.length,
  detail:hh.length?hh.map(f=>`${f.key} h ${f.bh} vs ${f.h}`).join(' | '):'all sites within declared height'});

 R.push({name:'no-nan',ok:A.nanSweep()===0,detail:'nan meshes '+A.nanSweep()});

 const badType=Object.keys(A.DEFS).filter(k=>A.DEFS[k].cls==='building'&&!(A.DEFS[k].tags.types||[]).length);
 R.push({name:'buildings-typed',ok:!badType.length,
  detail:badType.length?badType.join(', '):'every building carries culture and types'});

 const T=A.tags().audit;
 const ukKeys=Object.keys(T.unknownKeys||{});
 const uvKeys=Object.keys(T.unknownValues||{});
 R.push({name:'tags-vocabulary',
  ok:T.missingCulture===0&&T.missingTypes===0&&ukKeys.length===0&&uvKeys.length===0,
  detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknownKeys='+ukKeys.length+', unknownValues='+uvKeys.length});

 R.push({name:'kit-coverage',ok:A.kitCoverage().length===0,
  detail:A.kitCoverage().join(', ')||'every def placed on sheet ('+Object.keys(A.DEFS).length+' defs)'});

 const heavy=F.filter(f=>f.tris>(f.budget||180000));
 R.push({name:'triangle-budget',ok:!heavy.length,
  detail:heavy.length?heavy.map(f=>f.key+' '+f.tris).join(' | '):'heaviest site '+Math.max(...F.map(f=>f.tris))+' tris'});

 const nf=A.doors().filter(d=>!A.DEFS[d.key].solidMarker&&(!d.front||![d.front.local.x,d.front.local.z,d.front.local.yaw].every(isFinite)||d.front.source==='default'));
 R.push({name:'front-door',ok:!nf.length,
  detail:nf.length?nf.map(d=>d.key).join(', '):A.doors().length+' sites carry explicit door() or solidMarker'});

 const fu=A.furniture();
 const miss=Object.keys(fu.missing);
 R.push({name:'furniture-keys',ok:!miss.length,
  detail:miss.length?'missing '+miss.join(', '):fu.placed+' catalog pieces from '+fu.keys+' keys ('+fu.tris+' tris)'});

 const ix=A.interiors&&A.interiors();
 R.push({name:'default-on-interiors',
  ok:!!(ix&&ix.sets&&ix.sets.includes('vrivolci')&&(ix.on?(ix.buildings>=45&&ix.rooms>=55&&ix.pieces>=450&&!ix.errors.length):ix.units>=45)),
  detail:ix?('on='+ix.on+', buildings='+ix.buildings+', rooms='+ix.rooms+', pieces='+ix.pieces+', units='+ix.units+', errors='+ix.errors.length+(ix.errors.length?' ['+ix.errors.join(' | ')+']':'')):'SVIX missing'});

 /* Dual-scale Giant (>= 4.2 m door, >= 5.0 m vault) + human runaway freedman (2.0-2.95 m door) + negative controls */
 {
  const blds=A.REG.filter(r=>!r.parent&&r.cls==='building');
  const summaries=blds.map(r=>{
   const prefix=r.key+'.'+(r._doorOrd==null?0:r._doorOrd)+'.';
   const doors=KDOOR.list.filter(d=>d.id.indexOf(prefix)===0).map(d=>({id:d.id,h:d.h,w:d.w,locked:d.locked}));
   return {key:r.key,v:r.v,giant:!!r.giant,dualScale:!!r.dualScale,solidMarker:!!r.solidMarker,vaultH:r.vaultH,doors};
  });
  const duals=summaries.filter(s=>s.dualScale);
  const humans=summaries.filter(s=>!s.giant&&!s.solidMarker);
  const badD=summaries.filter(s=>!vrDualScaleValid(s));
  R.push({
   name:'dual-scale-clearance',
   ok:duals.length>=30&&humans.length>=2&&badD.length===0,
   detail:badD.length?'failed '+JSON.stringify(badD.slice(0,5)):duals.length+' dual-scale Giant+freedman sites, '+humans.length+' freedman-only cots, 0 clearance failures'
  });
  const negOk=!vrDualScaleValid({key:'vr_unchained_hall',giant:true,dualScale:true,vaultH:6.4,doors:[{h:4.5,locked:false}]})
   &&!vrDualScaleValid({key:'vr_unchained_hall',giant:true,dualScale:true,vaultH:6.4,doors:[{h:2.2,locked:false}]})
   &&!vrDualScaleValid({key:'vr_runaway_freedman_cot',giant:false,dualScale:false,vaultH:3.4,doors:[{h:4.5,locked:false}]})
   &&vrDualScaleValid({key:'vr_unchained_hall',giant:true,dualScale:true,vaultH:6.4,doors:[{h:4.5,locked:false},{h:2.2,locked:false}]});
  R.push({name:'dual-scale-clearance-neg',ok:negOk,detail:'negative controls rejected missing freedman door on dualScale site and 4.5 m door on human cot'});
 }

 /* Warm firelight rule (100% warm hearth/forge/oil halos, 0 cold teal Dalab God-light) + negative control */
 {
  const hs=typeof HALOS!=='undefined'?HALOS:[];
  const badL=hs.filter(h=>!vrLightValid(h));
  R.push({
   name:'warm-firelight-only',
   ok:hs.length>=40&&badL.length===0,
   detail:badL.length?'cold lights '+JSON.stringify(badL.slice(0,4)):hs.length+' warm hearth/rille-forge/oil lamps verified (0 cold teal God-lights)'
  });
  const negL=!vrLightValid({r:.25,g:.92,b:.88})&&vrLightValid({r:1.0,g:.65,b:.24});
  R.push({name:'warm-firelight-neg',ok:negL,detail:'negative control rejected cyan/teal God-light'});
 }

 /* Clockwise (+1) spiral handedness */
 {
  const sp=typeof VR_SPIRALS!=='undefined'?VR_SPIRALS:[];
  const badS=sp.filter(s=>!vrSpiralValid(s));
  R.push({
   name:'spiral-handedness',
   ok:sp.length>=35&&badS.length===0,
   detail:badS.length?'bad spirals '+JSON.stringify(badS.slice(0,4)):sp.length+' clockwise (+1) Unchained spirals verified'
  });
 }

 /* Modular houses & host reroll bar */
 {
  const modRecs=A.REG.filter(r=>!r.parent&&/^vr_mod_/.test(r.key));
  const hasBar=!!document.querySelector('button')&&/Randomize seed/.test(document.body.textContent||'');
  R.push({
   name:'modular-houses-wired',
   ok:modRecs.length===9&&modRecs.every(r=>r.ix&&r.ix.culture==='vrivolci')&&hasBar,
   detail:modRecs.length+' VRMOD modular houses placed with H.interior and Randomize/Copy seed bar'
  });
 }

 /* 100% textured opaque surfaces & furniture */
 {
  const libOn=typeof KMAT!=='undefined'&&KMAT.mode==='lib';
  if(!libOn){
   R.push({name:'surfaces-and-furniture-textured',ok:true,detail:'procedural mode'});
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
      if(!fMats.has(mt)){fMats.add(mt);if(!hasTex)fUntex.push((mt.userData&&mt.userData.family)||'furn');}
     }else{
      if(!sMats.has(mt)){sMats.add(mt);if(!hasTex)sUntex.push(mt.name||o.name||mt.type);}
     }
    }
   });
   const ok=sMats.size>=20&&fMats.size>=8&&sUntex.length===0&&fUntex.length===0;
   R.push({
    name:'surfaces-and-furniture-textured',
    ok,
    detail:ok?('100% textured: '+sMats.size+' surface/flora and '+fMats.size+' furniture/interior materials'):('untextured surf=['+sUntex.join(',')+'] furn=['+fUntex.join(',')+']')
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
            print(('PASS ' if t_ok else 'FAIL ') + 'voth-trades - ' + t_detail[:700])
            bad |= not t_ok
        if a.cut:
            await pg.evaluate("cutSet(true)")
        if a.night:
            await pg.evaluate("nightSet(true)")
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
    ap.add_argument('html', nargs='?', default=os.path.join(HERE, 'dist', 'vrivolci.html'))
    ap.add_argument('--views', default='Overview|Tallwalls rille street and Hall of the Unchained|Hall of the Unchained and Torc portal|Modular Dalab-Shumari and Gaulish houses|Torc-captain bayt and trilithon chieftain dun|Council of Torcs dual-scale moot hall|Tallwalls twin-drum basalt-murus gate|Hollow-Way four-arm waterwheel rille-forge|Lava-tube millipede barn and paddy mills')
    ap.add_argument('--all-views', action='store_true')
    ap.add_argument('--cut', action='store_true')
    ap.add_argument('--night', action='store_true')
    ap.add_argument('--cam', default='')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--eval', default='')
    ap.add_argument('--out', default=os.path.join(HERE, 'shots'))
    ap.add_argument('--size', default='1280x800')
    ap.add_argument('--only', default='')
    ap.add_argument('--query', default='')
    sys.exit(asyncio.run(run(ap.parse_args())))
