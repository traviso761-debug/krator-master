#!/usr/bin/env python3
"""Headless Playwright + GPU verification for Tallwalls / Talodunon / Da-Talwal (settlements/tallwalls/PLAN.md)."""
import argparse, asyncio, datetime, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import harness as _harness  # noqa: E402
from harness import parse_views, verify_page  # noqa: E402

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

ASSERT_JS = r"""()=>{
 const A = window._api;
 const TW_INFO = window._tallwalls;
 const R = [];

 R.push({name:'no-nan', ok:A.nanSweep()===0, detail:'nan meshes '+A.nanSweep()});

 /* 1. Drawn ground & 4-layer KGROUND terrain (<= 15 samplers on ANGLE/Arc) */
 {
  const dh = typeof KDRAWN!=='undefined' ? KDRAWN.h(0, 60) : NaN;
  const th = typeof tallwallsH!=='undefined' ? tallwallsH(0, 60) : NaN;
  const diff = Math.abs(dh - th);
  const gl = TW_INFO && TW_INFO.groundLayers ? TW_INFO.groundLayers.length : 0;
  R.push({
   name:'drawn-ground-and-layers',
   ok:typeof KDRAWN!=='undefined' && KDRAWN.sources.length>=2 && isFinite(diff) && diff<2.5 && gl===4,
   detail:typeof KDRAWN!=='undefined'
    ? (KDRAWN.sources.length+' KDRAWN grid(s), |KDRAWN.h-tallwallsH|='+diff.toFixed(2)+' m, kground layers='+gl)
    : 'KDRAWN missing'
  });
 }

 /* 2. Twin 494 m Great Veil waterfalls + 4 slot rilles/leats + Veil Basin plunge pool */
 {
  const wBad = typeof WATER!=='undefined' ? WATER.checkPrograms(renderer, scene) : ['WATER missing'];
  const flows = TW_INFO ? TW_INFO.riversCount : 0;
  const falls = TW_INFO ? TW_INFO.fallsCount : 0;
  const stills = TW_INFO ? TW_INFO.stillCount : 0;
  const fallDrops = typeof WATER!=='undefined' ? WATER.surfaces.filter(s=>s.kind==='fall').map(s=>s.drop) : [];
  const dropsOk = fallDrops.length===2 && fallDrops.every(d=>d>=480);
  R.push({
   name:'great-veil-water-clean',
   ok:wBad.length===0 && flows===4 && falls===2 && stills===1 && dropsOk,
   detail:wBad.length
    ? ('shader errs: '+wBad.join('; '))
    : (falls+' Great Veil curtain falls (drops='+fallDrops.join(',')+' m), '+flows+' rille/leat ribbons, '+stills+' plunge basin compiled cleanly')
  });
 }

 /* 3. Core/tags vocabulary across all surface, Undergate & construction sites */
 {
  const T = A.tags().audit;
  const ukKeys = Object.keys(T.unknownKeys||{});
  const uvKeys = Object.keys(T.unknownValues||{});
  R.push({
   name:'tags-vocabulary',
   ok:T.records>=170 && T.missingCulture===0 && T.missingTypes===0 && ukKeys.length===0 && uvKeys.length===0,
   detail:T.records+' records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), unknownKeys='+ukKeys.length+', unknownValues='+uvKeys.length
  });
 }

 /* 4. Greater Tallwalls 3,000 census (stallwalls01=1720, vrinemeton=420, undergate=360, veilbasin=500) + negative controls */
 {
  const lots = typeof TW_ALL_LOTS!=='undefined' ? TW_ALL_LOTS : [];
  const bySim = {};
  let total = 0;
  for(const b of lots){
   if(b.vacant) continue;
   bySim[b.simId] = (bySim[b.simId]||0) + (b.people||0);
   total += (b.people||0);
  }
  const checkCensus = (tot, s) => tot===3000
   && s['stallwalls01']===1720
   && s['tallwalls.vrinemeton']===420
   && s['tallwalls.undergate']===360
   && s['tallwalls.veilbasin']===500;
  const ok = checkCensus(total, bySim) && TW_INFO && TW_INFO.totalBuildings>=175;
  const negOk = !checkCensus(2640, {'stallwalls01':1720,'tallwalls.vrinemeton':420,'tallwalls.undergate':0,'tallwalls.veilbasin':500})
   && !checkCensus(3000, {'stallwalls01':1820,'tallwalls.vrinemeton':320,'tallwalls.undergate':360,'tallwalls.veilbasin':500});
  R.push({
   name:'greater-tallwalls-census',
   ok:ok && negOk,
   detail:'Greater Tallwalls='+total+' (city='+bySim['stallwalls01']+', vrinemeton='+bySim['tallwalls.vrinemeton']+', undergate='+bySim['tallwalls.undergate']+', veilbasin='+bySim['tallwalls.veilbasin']+'), lots='+lots.length+', neg='+negOk
  });
 }

 /* 5. Captured Dalab Biogel Vats & Sanctuary Genepriest Hormone Synthesis + Live Economy Sim */
 {
  const s = TW_INFO && TW_INFO.sim;
  const biogelHero = A.REG.filter(r=>!r.parent && r.key==='vr_captured_biogel_sanctuary');
  const embargo = (s && s.sanctuaryEmbargo) || [];
  const vriMade = (s && s.vrinemeton && s.vrinemeton.made && s.vrinemeton.made.biogel_hormone) || 0;
  const ugSalt = (s && s.undergate && s.undergate.made && s.undergate.made.saltpeter) || 0;
  const checkBio = (nHero, medMade, emb) => nHero>=2 && medMade>500 && emb.includes('biogel_hormone') && emb.includes('saltpeter');
  const ok = !!(s && s.problems===0 && s.settlementsCount>=7 && checkBio(biogelHero.length, vriMade, embargo) && ugSalt>1000);
  const negOk = !checkBio(0, vriMade, embargo) && !checkBio(2, 0, embargo) && !checkBio(2, vriMade, ['saltpeter']);
  R.push({
   name:'captured-biogel-and-economy-sim',
   ok:ok && negOk,
   detail:s
    ? ('biogelSanctuaries='+biogelHero.length+' (Vrinemeton + Undergate), day='+s.day+', problems='+s.problems+', biogel_hormone_made='+Math.round(vriMade)+' kg, saltpeter_made='+Math.round(ugSalt)+' kg, embargo=['+embargo.join(',')+'], neg='+negOk)
    : 'TW_SIM missing'
  });
 }

 /* 6. Undergate Lava Tube (KCAVERN + KCITY.cavern audit + KCAVELIGHT skylight shaft & warm forge lamps) */
 {
  const ok = !!(TW_INFO && TW_INFO.cavernAuditOk===true && TW_INFO.cavernTris>=5000 && TW_INFO.cavelightOpenings===2 && TW_INFO.cavelightLamps>=15 && TW_INFO.undergateBuildings>=16);
  R.push({
   name:'undergate-cavern-and-skylight',
   ok,
   detail:TW_INFO
    ? ('cavernAuditOk='+TW_INFO.cavernAuditOk+', cavernTris='+TW_INFO.cavernTris+', openings='+TW_INFO.cavelightOpenings+', warmLamps='+TW_INFO.cavelightLamps+', undergateLots='+TW_INFO.undergateBuildings)
    : '_tallwalls missing'
  });
 }

 /* 7. Dual-scale Giant + Freedman portals, warm firelight rule, & clockwise (+1) Unchained spirals */
 {
  const blds = A.REG.filter(r=>!r.parent && r.cls==='building');
  const summaries = blds.map(r=>{
   const prefix = r.key+'.'+(r._doorOrd==null?0:r._doorOrd)+'.';
   const doors = KDOOR.list.filter(d=>d.id.indexOf(prefix)===0).map(d=>({id:d.id,h:d.h,w:d.w,locked:d.locked}));
   return {key:r.key,v:r.v,giant:!!r.giant,dualScale:!!r.dualScale,solidMarker:!!r.solidMarker,vaultH:r.vaultH,doors};
  });
  const duals = summaries.filter(s=>s.dualScale);
  const humans = summaries.filter(s=>!s.giant && !s.solidMarker);
  const badD = summaries.filter(s=>!vrDualScaleValid(s));
  const negD = !vrDualScaleValid({key:'vr_unchained_hall',giant:true,dualScale:true,vaultH:6.4,doors:[{h:4.5,locked:false}]})
   && !vrDualScaleValid({key:'vr_nazari_freedman_bayt',giant:false,dualScale:false,vaultH:3.4,doors:[{h:4.5,locked:false}]});
  R.push({
   name:'dual-scale-clearance',
   ok:duals.length>=25 && humans.length>=4 && badD.length===0 && negD,
   detail:badD.length ? ('failed '+JSON.stringify(badD.slice(0,4))) : (duals.length+' dual-scale Giant+freedman hero sites, '+humans.length+' freedman-only hero sites, neg='+negD)
  });

  const hs = typeof HALOS!=='undefined' ? HALOS : [];
  const badL = hs.filter(h=>!vrLightValid(h));
  const negL = !vrLightValid({r:.25,g:.92,b:.88}) && vrLightValid({r:1.0,g:.65,b:.24});
  R.push({
   name:'warm-firelight-only',
   ok:hs.length>=30 && badL.length===0 && negL,
   detail:badL.length ? ('cold lights '+JSON.stringify(badL.slice(0,4))) : (hs.length+' warm hearth/rille-forge/oil halos (0 cold teal Dalab Eye lights), neg='+negL)
  });

  const sp = typeof VR_SPIRALS!=='undefined' ? VR_SPIRALS : [];
  const badS = sp.filter(s=>!vrSpiralValid(s));
  R.push({
   name:'spiral-handedness',
   ok:sp.length>=25 && badS.length===0,
   detail:badS.length ? ('bad spirals '+JSON.stringify(badS.slice(0,4))) : (sp.length+' clockwise (+1) Unchained spirals verified')
  });
 }

 /* 8. Spiral cloud-terrace flora, rigged fauna, active KCONS sites, default-ON interiors & exporter */
 {
  const FL = window._flora;
  const flOff = new URLSearchParams(location.search).get('flora')==='0';
  const flOk = flOff || !!(FL && FL.kit==='shighlands' && FL.trees>=20 && FL.records>=40);
  R.push({
   name:'greenstep-spiral-flora-and-fauna',
   ok:flOk && TW_INFO && TW_INFO.faunaCount>=6 && TW_INFO.vacantCount>=4,
   detail:flOff ? 'skipped (?flora=0)' : (FL ? ('trees='+FL.trees+', records='+FL.records+', fauna='+TW_INFO.faunaCount+', kcons='+TW_INFO.vacantCount) : 'missing _flora')
  });

  const fu = A.furniture();
  const miss = Object.keys(fu.missing||{});
  const ix = A.interiors && A.interiors();
  const ixOk = !!(ix && ix.sets && ix.sets.includes('vrivolci') && !ix.errors.length && (!ix.on || (ix.buildings>=28 && ix.rooms>=40 && ix.pieces>=350)));
  R.push({
   name:'furniture-and-interiors',
   ok:miss.length===0 && ixOk,
   detail:miss.length ? ('missing furn: '+miss.join(', ')) : ('furn placed='+fu.placed+' ('+fu.keys+' keys), SVIX on='+(ix&&ix.on)+', blds='+(ix&&ix.buildings)+', rooms='+(ix&&ix.rooms)+', pieces='+(ix&&ix.pieces))
  });

  const parts = A.exportParts ? A.exportParts() : [];
  const expOk = ['terrain','city','buckets','materials'].every(k=>parts.includes(k));
  R.push({name:'exporter-wired', ok:expOk, detail:'export parts: '+parts.join(', ')});
 }

 /* 9. 100% Surface & Furniture Textures Wired (excluding procedural GLSL water/sward/cavelight shafts) */
 {
  const libOn = typeof KMAT!=='undefined' && KMAT.mode==='lib';
  if(!libOn){
   R.push({name:'surfaces-and-furniture-textured', ok:true, detail:'procedural mode (?mat=proc)'});
  } else {
   const inFurn = o => { for(let p=o;p;p=p.parent){ if(p.userData&&(p.userData.furniture||p.userData.interiors)) return true; } return false; };
   const inSkip = o => { for(let p=o;p;p=p.parent){ if(p.userData&&(p.userData.sward||p.userData.probeSkip||p.userData.cavelight)) return true; } return false; };
   const isWater = (o, mt) => !!((mt.userData && mt.userData.water) || (o.userData && o.userData.water) || (o.name && o.name.indexOf('water:')===0));
   const sMats=new Set(), fMats=new Set(), sUntex=[], fUntex=[];
   scene.traverse(o=>{
    if(!o.isMesh || !o.visible || !o.geometry) return;
    if(inSkip(o)) return;
    const pos = o.geometry.attributes && o.geometry.attributes.position;
    if(!pos || pos.count===0) return;
    const furn = inFurn(o);
    const ms = Array.isArray(o.material) ? o.material : [o.material];
    for(const mt of ms){
     if(!mt || mt.transparent || mt.isMeshBasicMaterial || mt.isShaderMaterial || mt.isRawShaderMaterial || isWater(o, mt)) continue;
     const hasTex = !!(mt.map && mt.map.isTexture);
     if(furn){
      if(!fMats.has(mt)){
       fMats.add(mt);
       const ud = mt.userData||{};
       if(!hasTex) fUntex.push((ud.family||'furn')+(ud.texFamily?'/'+ud.texFamily:''));
      }
     } else {
      if(!sMats.has(mt)){
       sMats.add(mt);
       if(!hasTex) sUntex.push(mt.name || o.name || mt.type);
      }
     }
    }
   });
   const ok = sMats.size>=20 && fMats.size>=8 && sUntex.length===0 && fUntex.length===0;
   R.push({
    name:'surfaces-and-furniture-textured',
    ok,
    detail:ok
     ? ('100% textured: '+sMats.size+' opaque surface/terrain/cavern/flora materials and '+fMats.size+' opaque furniture/interior materials carry library maps (0 untextured)')
     : ('untextured surfaces=['+sUntex.join(', ')+'] furniture=['+fUntex.join(', ')+'] (surf='+sMats.size+', furn='+fMats.size+')')
   });
  }
 }

 return R;
}"""


async def run(a):
    os.makedirs(a.out, exist_ok=True)
    bad = False
    q = ['t=4']
    if a.query:
        q.append(a.query.lstrip('?'))
    async with verify_page(a.html, here=HERE, size=a.size, query='?' + '&'.join(q), settle_ms=0, checks=_harness.SURVEY) as V:
        pg, fails = V.page, V.fails
        if not V.ready:
            print('never ready', flush=True)
            fails.append('build timeout')
        try:
            await pg.wait_for_function('(window._texPending||0)===0', timeout=150000)
        except Exception:
            print('textures still decoding after 150 s', flush=True)
        await pg.evaluate("""()=>new Promise(res=>{
            window._origRAF = window.requestAnimationFrame;
            window._khostFrame = null;
            window.requestAnimationFrame = fn => { window._khostFrame = fn; return 0; };
            const poll = () => {
                if (window._khostFrame) { window._khostFrame(); res(); }
                else setTimeout(poll, 50);
            };
            setTimeout(poll, 50);
        })""")
        e = await pg.evaluate("document.getElementById('errs').textContent")
        errs = list(V.errs) + ['console ' + t for k, t in pg.krator_console if k == 'error']
        print('ERROR PANEL:', e.strip() or '(clean)', flush=True)
        print('build:', json.dumps(await pg.evaluate('window._build||null')), flush=True)
        print('render:', json.dumps(await pg.evaluate('({calls:renderer.info.render.calls,tris:renderer.info.render.triangles})')), flush=True)
        print('tallwalls:', json.dumps(await pg.evaluate('window._tallwalls||null'))[:3000], flush=True)
        if e.strip() or errs:
            bad = True
        for x in errs[:8]:
            print('pageerror:', x, flush=True)
        if a.assert_:
            for r in await pg.evaluate(ASSERT_JS):
                print(('PASS ' if r['ok'] else 'FAIL ') + r['name'] + ' - ' + r['detail'][:4000], flush=True)
                bad |= not r['ok']
        if a.export:
            os.makedirs(a.export, exist_ok=True)
            parts = await pg.evaluate('()=>window._api.exportParts()')
            for k in parts:
                data = await pg.evaluate('k=>JSON.stringify(window._api.export(k))', k)
                with open(os.path.join(a.export, k + '.json'), 'w', encoding='utf-8', newline='\n') as fh:
                    fh.write(data)
                print('export %-10s %8d KB' % (k, len(data) // 1024), flush=True)
            files = {f: os.path.getsize(os.path.join(a.export, f)) for f in sorted(os.listdir(a.export)) if f.endswith('.json') and f != 'meta.json'}
            with open(os.path.join(a.export, 'meta.json'), 'w', encoding='utf-8', newline='\n') as fh:
                json.dump({
                    'case': 'tallwalls',
                    'page': 'settlements/tallwalls/dist/tallwalls.html',
                    'kind': 'data',
                    'query': '&'.join(q),
                    'files': files,
                    'page_errors': errs[:20],
                    'exported': datetime.date.today().isoformat()
                }, fh, indent=2)
        if a.cut:
            await pg.evaluate('cutSet(true)')
        if a.night:
            await pg.evaluate('nightSet(true)')
        if a.eval:
            print(json.dumps(await pg.evaluate(a.eval), indent=1)[:12000], flush=True)
        if a.cam:
            v = [float(t) for t in a.cam.split(',')]
            await pg.evaluate('v=>{if(typeof KHOST!=="undefined"&&KHOST.setView)KHOST.setView(...v);else setView(...v);if(window._khostFrame)window._khostFrame();}', v)
            await V.shot(os.path.join(a.out, 'cam.png'), view='cam')
            print('shot cam.png', flush=True)
        all_v = await pg.evaluate('Object.keys(VIEWS)')
        views = [] if a.views == 'none' else (all_v if a.all_views else parse_views(a.views, all_v))
        for i, vn in enumerate(views):
            found = await pg.evaluate('n=>{if(!VIEWS[n])return false;if(typeof KHOST!=="undefined"&&KHOST.go)KHOST.go(n);else setView(...VIEWS[n]);if(window._khostFrame)window._khostFrame();return true;}', vn)
            if not found:
                print('no view', vn, flush=True)
                continue
            fn = os.path.join(a.out, ('%02d-' % i) + ''.join(c if c.isalnum() else '_' for c in vn)[:48] + '.png')
            await V.shot(fn, view=vn)
            print('shot', fn, flush=True)
        e2 = await pg.evaluate("document.getElementById('errs').textContent")
        if e2.strip() and e2 != e:
            print('ERROR PANEL after views:', e2, flush=True)
            bad = True
        if bad:
            fails.append('tallwalls checks (error panel, page errors or an assert)')
    return V.exit()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('html', nargs='?', default=os.path.join(HERE, 'dist', 'tallwalls.html'))
    ap.add_argument('--views', default='Opening|Overview|Great Veil Twin Waterfalls and Plunge Basin|Vrinemeton Hall of the Unchained and Skylight|Captured Biogel and Genepriest Sanctuary|Undergate Skylight Vault and Reserve Biogel|Undergate Waterfall Wheel Smithies')
    ap.add_argument('--all-views', action='store_true')
    ap.add_argument('--cut', action='store_true')
    ap.add_argument('--night', action='store_true')
    ap.add_argument('--cam', default='')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--eval', default='')
    ap.add_argument('--export', default='')
    ap.add_argument('--out', default=os.path.join(HERE, 'shots'))
    ap.add_argument('--size', default='1280x800')
    ap.add_argument('--query', default='')
    sys.exit(asyncio.run(run(ap.parse_args())))
