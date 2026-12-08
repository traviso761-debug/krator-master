#!/usr/bin/env python3
"""Headless Playwright + GPU verification of Blakhed (`settlements/blakhed/dist/blakhed.html`).

Built directly on `tools/harness.py` (`verify_page`, graduated off `settlements/xanadu/verify.py`), verifying:
  1. `no-nan`                   zero NaN geometry across all meshes
  2. `on-the-model-and-kground` bicubic Scale Model 5.1 ground (`|drawn - model| < 3 m`), 4 KDRAWN extents, 8 KGROUND layers
  3. `water-and-hazards`        Blak Riba + Icegarth leat falling monotonically, 6 ice ponds, KHAZ (`drown` + `fall`) + negative
  4. `tags-vocabulary`          SVTAGS audit clean across all Fellgang, Dalab, Xanadu, village, piece & hazard records
  5. `blakhed-laid-and-scaled`  4-ring town laid cleanly (~1,445 records, ~8,500 core pop within 15%), Double Meeting Hall 72/48
  6. `villages-and-winterings`  18 ring villages (5 steadings, Stairhead, 12 hamlets) + 9 Winterings Traveller circles (~575 pop)
  7. `tri-kit-modular`          `FGMOD` (`place:'blakhed'`) in town + all 18 villages, `DMOD` in Dalab Mission + Toll, `XMOD` in Tears
  8. `dalab-mission-and-toll`   20 revamped Dalab + DMOD Mission buildings + 6 Toll Post buildings (~280 pop), 3 gin wheels, >200 steps
  9. `golden-tears`             19 Xanadui + XMOD compound buildings (~280 pop), compound wall >20 bays
 10. `ix-fellgang`              town Fellgang buildings furnished, operable KDOOR plate leaves, KWALK room entry + negative
 11. `ix-golden-tears`          Golden Tears Xanadui + XMOD buildings hollowed, furnished, podiums & rooms walked + negative
 12. `ix-dalab`                 Dalab Mission + Stairhead Toll Post (revamped `kits/dalab` + `DMOD`) hollowed, furnished & walked
 13. `biome-flora-zero-standins-and-sim` Rift Rim veiled-rim `w` biome flora + courtyard/planter plantings, zero stand-in citizens/fauna/flora, `BK_SIM` state
 14. `exporter-wired`           `EXPORT.world` sections (`terrain`, `city`, `buckets`, `materials`, `water`, `registry`, `atmos`, `hazards`)

Usage:
  KRATOR_GL=gpu python3 settlements/blakhed/verify.py --assert --all-views
  python3 settlements/blakhed/verify.py settlements/blakhed/dist/blakhed-chapter.html --assert [--views "..."] [--out shots]
      the Order's chapterhouse (build.py --chapter): the Vernacular's kit sheet checks (kits/iziz-vernacular/sheet_verify.py)
      and the halls' checks in their chapters-only mode (kits/iziz-vernacular/hall_verify.py: hall-records, hall-layouts,
      chapterhouses)
"""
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
 const Q = window._blakhed || {};
 const P = typeof BK_PLAN !== 'undefined' && BK_PLAN ? BK_PLAN : {records:[], pieces:[], camps:[]};
 const R = [];

 /* 1. Zero NaN geometry */
 R.push({name:'no-nan', ok:A.nanSweep()===0, detail:'nan meshes '+A.nanSweep()});

 /* 2. Scale Model 5.1 bicubic ground, KDRAWN grids & 8-layer KGROUND */
 {
  const pin = Q.pin || {};
  const d1 = Math.abs((pin.drawn||0) - (pin.model||0));
  const d2 = Math.abs((pin.model||0) - (pin.cell||0));
  const kdN = typeof KDRAWN !== 'undefined' ? KDRAWN.sources.length : 0;
  const kgN = typeof BK_GROUND_TEX !== 'undefined' ? Object.keys(BK_GROUND_TEX).length : 0;
  R.push({
   name:'on-the-model-and-kground',
   ok:d1<3 && d2<25 && kdN>=4 && kgN===8,
   detail:'pin model='+pin.model+' m, drawn='+pin.drawn+' m (cell='+pin.cell+' m, |drawn-model|='+d1.toFixed(2)+' m), KDRAWN='+kdN+' grids, KGROUND='+kgN+' layers'
  });
 }

 /* 3. Core Water (Blak Riba, Icegarth leat, 6 ice ponds) & KHAZ Hazards + negative control */
 {
  const wBad = typeof WATER !== 'undefined' ? WATER.checkPrograms(renderer, scene) : ['WATER missing'];
  const W = window._bkWater || {};
  const RP = BK_GROUND.river.pts, L = BK_GROUND.leat;
  let falls = RP.length > 100, lf = L.length > 4;
  for(let i=1;i<RP.length;i++) if(!(RP[i].bed < RP[i-1].bed)) falls = false;
  for(let i=1;i<L.length;i++) if(!(L[i][2] < L[i-1][2])) lf = false;
  const hzList = typeof KHAZ !== 'undefined' ? KHAZ.list(SVTAGS) : [];
  const p0 = BK_GROUND.ponds[0];
  const hzPond = (typeof KHAZ !== 'undefined' && p0) ? KHAZ.at(p0.x, p0.z, 0, p0.level, SVTAGS) : [];
  const hzSafe = typeof KHAZ !== 'undefined' ? KHAZ.at(0, 0, 0, terrainH(0, 0), SVTAGS) : [{kind:'bad'}];
  const sp = BK_RINGS && BK_RINGS.stair && BK_RINGS.stair.pts[0];
  const hzStair = (typeof KHAZ !== 'undefined' && sp) ? KHAZ.at(sp[0], sp[1], 0, sp[2], SVTAGS) : [];
  const hzOk = hzList.length>=8 && hzPond.some(h=>h.kind==='drown') && hzStair.some(h=>h.kind==='fall') && hzSafe.length===0;
  R.push({
   name:'water-and-hazards',
   ok:wBad.length===0 && W.flows===2 && W.stills===6 && falls && lf && hzOk,
   detail:wBad.length ? ('water shader errs: '+wBad.join('; ')) : (W.flows+' flows (Blak Riba '+W.riverPts+' pts falling='+falls+', leat falling='+lf+'), '+W.stills+' ice ponds, '+hzList.length+' KHAZ zones (pond drown='+hzPond.length+', stair fall='+hzStair.length+', Peace Stone neg='+hzSafe.length+')')
  });
 }

 /* 4. Core/tags vocabulary across all Fellgang, Dalab, Xanadu, village, piece & hazard records */
 {
  const T = A.tags().audit;
  const ukKeys = Object.keys(T.unknownKeys||{});
  const uvKeys = Object.keys(T.unknownValues||{});
  R.push({
   name:'tags-vocabulary',
   ok:T.records>=1800 && T.missingCulture===0 && T.missingTypes===0 && ukKeys.length===0 && uvKeys.length===0,
   detail:T.records+' SVTAGS records ('+Object.entries(T.byClass).map(e=>e.join(' ')).join(', ')+'), missingCulture='+T.missingCulture+', missingTypes='+T.missingTypes+', unknownKeys='+ukKeys.length+', unknownValues='+uvKeys.length
  });
 }

 /* 5. Scaled-up 4-ring Blakhed town laid & drawn cleanly (~8,500 core pop within 15%) + negative */
 {
  const K = {}, keys = new Set(P.records.map(r=>r.key)), pkeys = new Set(P.pieces.map(p=>p.key));
  for(const r of P.records) K[r.kind] = (K[r.kind]||0) + 1;
  const fg = P.records.filter(r=>r.set==='fg').length + (Q.villages||[]).filter(v=>v.drawn).reduce((n,v)=>n+v.records, 0);
  const need = {hall:1, markethall:2, head:1, icehouse:14, dugout:6, ropewalk:6, cairnhall:1, halting:4, fairstand:1, booth:16};
  const short = Object.keys(need).filter(k=>(K[k]||0) < need[k]);
  const townKeys = ['fg-doublehall','fg-markethall','fg-halting-house','fg-booth','fg-great-icehouse','fg-dugout-icehouse','fg-ropewalk','fg-smithy','fg-tannery','fg-granary','fg-fair-stand'];
  const pieceKeys = ['fg-cairn','fg-truce-post','fg-stone-sign','fg-fair-hurdle','fg-wagon','fg-bender','fg-camp-hearth','fg-tinsmith','fg-halt','fg-lantern-post','fg-ice-tools'];
  const truceN = P.pieces.filter(p=>p.key==='fg-truce-post' && p.quarter==='market').length;
  const dh = (Q.halls||[])[0];
  const hsD = P.records.filter(r=>r.quarter==='houses').map(r=>Math.hypot(r.x, r.z)).sort((a,b)=>a-b);
  const medD = hsD.length ? hsD[hsD.length>>1] : 1e9;
  const pp = Q.people || {};
  const coreCheck = c => Math.abs(c - 8500) <= 0.15 * 8500;
  const popOk = coreCheck(pp.core||0) && !coreCheck(4850) && !coreCheck(12000);
  R.push({
   name:'blakhed-laid-and-scaled',
   ok:!Q.err && P.records.length>=1350 && medD<315 && !short.length && truceN>=16 && ((Q.page||{}).truceKerb||0)>20
    && townKeys.every(k=>keys.has(k)) && pieceKeys.every(k=>pkeys.has(k)) && !(Q.refused||[]).length
    && (K.folds||0)>=10 && (K.fairpens||0)>=10 && Q.drawn===fg && !Object.keys(Q.missing||{}).length && !(Q.errors||[]).length
    && !!(dh && dh.variant==='double' && dh.pegs===72 && dh.slats===48) && popOk,
   detail:Q.err ? ('site error: '+Q.err)
    : (P.records.length+' town records (median house '+Math.round(medD)+' m), core pop '+pp.core+' (town '+pp.town+' + stairhead '+pp.stairhead+' + steadings '+pp.steadings+'), '+Q.drawn+'/'+fg+' Fellgang drawn, '+Q.tris+' tris'
       +(short.length?'; SHORT '+short.join(','):'')+(Object.keys(Q.missing||{}).length?'; MISSING '+JSON.stringify(Q.missing):'')+((Q.errors||[]).length?'; ERRORS '+Q.errors.join('; '):''))
  });
 }

 /* 6. 18 Ring Villages (5 river steadings, Stairhead, 12 bench hamlets) & 9 Winterings Traveller Circles */
 {
  const V = Q.villages || [], pp = Q.people || {}, wp = P.pieces.filter(p=>p.quarter==='winterings');
  const vOk = V.length===18 && V.every(v=>!v.error && v.records>=24) && V.filter(v=>v.kind==='steading').length===5 && V.filter(v=>v.kind==='hamlet').length===12;
  const cOk = (Q.camps||0)===9 && pp.travellers>=500 && pp.travellers<=750 && wp.filter(p=>p.key==='fg-wagon').length>=60 && wp.filter(p=>p.key==='fg-bender').length>=18 && wp.filter(p=>p.key==='fg-camp-hearth').length>=9 && wp.some(p=>p.key==='fg-tinsmith');
  R.push({
   name:'villages-and-winterings',
   ok:vOk && cOk,
   detail:V.length+' villages ('+V.filter(v=>v.kind==='steading').length+' steadings, Stairhead, '+V.filter(v=>v.kind==='hamlet').length+' hamlets; hamlets pop='+pp.hamlets+') + '+(Q.camps||0)+' Winterings circles ('+pp.travellers+' Travellers, '+wp.filter(p=>p.key==='fg-wagon').length+' vardos)'
  });
 }

 /* 7. Tri-Kit KMODHOUSE (`FGMOD` + `DMOD` + `XMOD`) mixed alongside fixed houses & landmarks */
 {
  const fgMod = P.records.filter(r=>/^fg-mod-/.test(r.key));
  const fgFixed = P.records.filter(r=>r.quarter==='houses' && !/^fg-mod-/.test(r.key));
  const daAll = P.records.filter(r=>r.quarter==='dalab').concat(typeof BK_TOLL!=='undefined'?BK_TOLL:[]);
  const dMod = daAll.filter(r=>/^dalab_mod_/.test(r.key));
  const xMod = P.records.filter(r=>r.quarter==='tears' && /^xa_mod_/.test(r.key));
  const vilMod = (typeof BK_VILLAGES!=='undefined'?BK_VILLAGES:[]).every(v=>(v.records||[]).some(r=>/^fg-mod-/.test(r.key)));
  const hasAllTiers = ['fg-mod-small','fg-mod-common','fg-mod-welloff'].every(k=>fgMod.some(r=>r.key===k))
   && ['dalab_mod_poor','dalab_mod_middle','dalab_mod_rich'].every(k=>dMod.some(r=>r.key===k))
   && ['xa_mod_poor','xa_mod_middle','xa_mod_rich'].every(k=>xMod.some(r=>r.key===k));
  R.push({
   name:'tri-kit-modular',
   ok:fgMod.length>=250 && fgFixed.length>=200 && fgMod.every(r=>r.place==='blakhed') && vilMod && dMod.length>=6 && xMod.length>=8 && hasAllTiers,
   detail:'FGMOD='+fgMod.length+' (with '+fgFixed.length+' fixed town houses, all 18 villages='+vilMod+'), DMOD='+dMod.length+', XMOD='+xMod.length+', all 9 tiers present='+hasAllTiers
  });
 }

 /* 8. Revamped Dalab Mission (20 buildings) & Stairhead Toll Post (6 buildings) */
 {
  const dk = Q.dalab || [], tk = Q.toll || [], allD = dk.concat(tk), dd = Q.ddims || [], pp = Q.people || {};
  const totDalab = (pp.dalab||0) + (pp.toll||0);
  const needD = ['dalab_temple','dalab_healers','dalab_seed_bank','dalab_giant_hall','dalab_priest_house','dalab_noble_c','dalab_scribes','dalab_inn','dalab_warehouse','dalab_shops','dalab_rowhouse','dalab_tenement','dalab_compound','dalab_well','dalab_watchtower'];
  R.push({
   name:'dalab-mission-and-toll',
   ok:dk.length===20 && tk.length===6 && needD.every(k=>allD.includes(k)) && totDalab>=240 && totDalab<=320 && dd.length>0 && dd.every(d=>d[1]) && ((Q.page||{}).dalabWall||0)>10 && Q.hoists===3 && ((Q.page||{}).steps||0)>200,
   detail:dk.length+' Mission + '+tk.length+' Toll Post Dalab buildings (total pop '+totDalab+'), '+Q.hoists+' Stairhead gin wheels, '+(Q.page||{}).steps+' gorge steps, wall '+(Q.page||{}).dalabWall+' bays'
  });
 }

 /* 9. Golden Tears Compound (19 Xanadu + XMOD buildings) */
 {
  const tk = Q.tears || [], xd = Q.xdims || [], pp = Q.people || {};
  R.push({
   name:'golden-tears',
   ok:tk.length===19 && ['xa_serai','xa_rich_c','xa_temple','xa_barracks','xa_teahouse','xa_warehouse','xa_bath'].every(k=>tk.includes(k)) && pp.tears>=240 && pp.tears<=320 && xd.length>0 && xd.every(d=>d[1]) && ((Q.page||{}).wall||0)>20,
   detail:tk.length+' Golden Tears buildings (pop '+pp.tears+'), compound wall '+(Q.page||{}).wall+' bays'
  });
 }

 /* 10. Hollow Fellgang Interiors (`FGMOD` + fixed `fg-*`): catalog furniture, operable KDOOR plate leaves, KWALK climb + negative */
 {
  const IX = window._bkInteriors || {};
  const walkOk = (p, h) => !KWALK.blocked(p[0], p[1]+0.08, p[2], 0.26, h==null ? 1.45 : h);
  const wd = (typeof KDOOR!=='undefined' ? KDOOR.list : []).find(d=>d.key==='fg-halting-house' && !d.locked && d.open===0)
   || (typeof KDOOR!=='undefined' ? KDOOR.list : []).find(d=>/^fg-/.test(d.key||'') && !d.locked && d.open===0);
  let doorPass = false, shutBlk = false, wallBlk = false, climbOk = false, climbNeg = false;
  if(wd){
   const ux = Math.cos(wd.yaw), uz = -Math.sin(wd.yaw), wall = [wd.at[0]+ux*2, wd.at[1], wd.at[2]+uz*2];
   shutBlk = !walkOk(wd.at);
   KDOOR.open(wd.id, {by:'verify'}); for(let k=0;k<40;k++) KDOOR.step(0.1);
   doorPass = walkOk(wd.at);
   wallBlk = !walkOk(wall);
   KDOOR.close(wd.id, {by:'verify'}); for(let k=0;k<40;k++) KDOOR.step(0.1);
  }
  const stRec = (typeof BK_DRAW!=='undefined' && BK_DRAW.stairs || []).find(r=>r.key==='fg-house' || r.key==='fg-halting-house' || /^fg-mod-/.test(r.key||''))
   || (typeof BK_DRAW!=='undefined' && BK_DRAW.stairs || [])[0];
  if(stRec){
   const S = stRec.stair, openDs = KDOOR.list.filter(d=>!d.locked && Math.hypot(d.at[0]-stRec.x, d.at[2]-stRec.z) < Math.max(stRec.decl.w, stRec.decl.d));
   openDs.forEach(d=>KWALK.setBlock(d.blocks, false));
   const Reach = dy => KWALK.reach([[S.x0, S.y0+0.06+dy, S.z0]], {ground:dy?null:terrainH, box:[stRec.x-18, stRec.x+18, stRec.z-18, stRec.z+18], cell:0.22}).reached.some(F=>F.tag==='step:'+stRec.key);
   climbOk = Reach(0);
   climbNeg = Reach(40);
   openDs.forEach(d=>KWALK.setBlock(d.blocks, true));
  }
  R.push({
   name:'ix-fellgang',
   ok:!!IX.on && IX.fgFurn>3500 && IX.fgDoors>1000 && IX.fgStairs>40 && IX.cutUnits>1200 && shutBlk && doorPass && wallBlk && climbOk && !climbNeg,
   detail:IX.fgFurn+' Fellgang catalog pieces, '+IX.fgDoors+' operable plate leaves, '+IX.fgStairs+' stair flights, '+IX.cutUnits+' total cutaway units; shutBlk='+shutBlk+', openPass='+doorPass+', wallBlk='+wallBlk+', climbOk='+climbOk+' (40m neg='+climbNeg+')'
  });
 }

 /* 11 & 12. Hollow Foreign Mission Interiors (`ix-golden-tears` + NEW `ix-dalab` across Mission & Stairhead Toll Post) */
 {
  const IX = window._bkInteriors || {}, XA = IX.xa || {}, DA = IX.da || {};
  const openDs = (typeof KDOOR!=='undefined' ? KDOOR.list : []).filter(d=>!d.locked && d.blocks && d.blocks.length);
  openDs.forEach(d=>KWALK.setBlock(d.blocks, false));
  const enterVern = (B, dy) => {
   const D = BK_VERN.VERN.defs[B.key] || {}, rr = Math.max(D.w||30, D.d||30)/2 + 8, pre = 'built:' + B.prefix, st = [];
   for(const d of KDOOR.list){
    if(d.locked || Math.abs(d.at[0]-B.x)>rr || Math.abs(d.at[2]-B.z)>rr) continue;
    for(const sgn of [1, -1]){
     for(const dist of [0.72, 1.45]){
      const ox = d.at[0] + Math.sin(d.yaw)*dist*sgn, oz = d.at[2] + Math.cos(d.yaw)*dist*sgn;
      const fl = KWALK.floorsAt(ox, oz), fy = fl.length ? Math.max(...fl.map(q=>q[0])) : d.at[1];
      st.push([ox, fy+0.05+dy, oz]);
     }
    }
   }
   if(!st.length) return false;
   const r = KWALK.reach(st, {ground:dy?null:terrainH, box:[B.x-rr, B.x+rr, B.z-rr, B.z+rr], cell:Math.max(0.28, rr/75)});
   return r.reached.some(F=>String(F.tag||'').indexOf(pre)===0 && F.kind!=='strip');
  };
  const xb = XA.list || [], xOk = xb.filter(B=>enterVern(B, 0)), xNeg = xb.slice(0, 4).filter(B=>enterVern(B, 40));
  const db = DA.list || [], dOk = db.filter(B=>enterVern(B, 0)), dNeg = db.slice(0, 4).filter(B=>enterVern(B, 40));
  const podStairs = typeof BK_XA_STAIRS !== 'undefined' ? BK_XA_STAIRS : [];
  const podOk = podStairs.filter(S=>KWALK.reach([[S.x0, S.y0+0.06, S.z0]], {ground:terrainH, box:[S.x1-16, S.x1+16, S.z1-16, S.z1+16], cell:0.28}).reached.some(F=>F.tag==='blakhed:podium:'+S.id));
  openDs.forEach(d=>KWALK.setBlock(d.blocks, true));

  R.push({
   name:'ix-golden-tears',
   ok:!!IX.on && (XA.buildings||0)>=16 && (XA.hollow||0)>=14 && (XA.rooms||0)>=45 && (XA.pieces||0)>=250 && xOk.length===xb.length && podOk.length===podStairs.length && xNeg.length===0,
   detail:(XA.buildings||0)+' Golden Tears + XMOD buildings furnished ('+(XA.hollow||0)+' hollow bodies, '+(XA.rooms||0)+' rooms, '+(XA.pieces||0)+' pieces), '+xOk.length+'/'+xb.length+' entered onto built floors, '+podOk.length+'/'+podStairs.length+' podium flights climbed (40m neg='+xNeg.length+')'
  });

  R.push({
   name:'ix-dalab',
   ok:!!IX.on && (DA.buildings||0)>=22 && (DA.hollow||0)>=18 && (DA.rooms||0)>=45 && (DA.pieces||0)>=250 && dOk.length>=Math.max(18, db.length-2) && dNeg.length===0,
   detail:(DA.buildings||0)+' Dalab Mission & Toll Post + DMOD buildings furnished ('+(DA.hollow||0)+' hollow bodies, '+(DA.rooms||0)+' rooms, '+(DA.pieces||0)+' pieces), '+dOk.length+'/'+db.length+' entered onto built floors (40m neg='+dNeg.length+')'
  });
 }

 /* 13. Rift Rim Veiled-Rim Biome Flora, Zero Stand-In Citizens/Fauna/Flora, & BK_SIM State */
 {
  const fl = window._bkFlora || {};
  const fb = fl.build || {}, fu = fb.under || {};
  const floorTot = (fu.sponge||0) + (fu.cups||0) + (fu.heath||0) + (fu.sedge||0) + (fu.grass||0) + (fu.crops||0);
  let peopleMeshes = 0, standinItems = [];
  scene.traverse(o=>{ if(o.isMesh && o.userData && o.userData.people) peopleMeshes++; });
  if(typeof BK_VERN !== 'undefined' && BK_VERN.KIT && BK_VERN.KIT.meshes){
   for(const k of ['figB','figH','vLeaf','xLeaf','xConeL','xHedgeB','dLeafClump','dFernRosette','dVineHang','dPleachTrunk','dPleachBough']){
    const m = BK_VERN.KIT.meshes[k];
    if(m && (m.count||0) > 0) standinItems.push(k+':'+m.count);
   }
  }
  const L = typeof BK_LIFE !== 'undefined' ? BK_LIFE : {on:false};
  if(L.on && typeof L.run === 'function' && typeof BK_SIM !== 'undefined'){
   L.run(15); BK_SIM.callDoubleMeeting(60); L.syncSummary();
  }
  const S = window._bkSim || {}, dh = S.doubleHall || {};
  R.push({
   name:'biome-flora-zero-standins-and-sim',
   ok:!!(fl.ok && (fb.trees||0)>=40 && (fb.far||0)===0 && floorTot>=400 && (fl.plantedSites||0)>=8 && peopleMeshes===0 && standinItems.length===0
    && L.on && S.on && !(S.problems||[]).length && (S.actors||0)>=400 && (S.places||0)>=1200 && (S.truceChecked||0)>0
    && (dh.ropeSide||0)>30 && (dh.tallySide||0)>30 && (S.happy||0)>=60),
   detail:'Rift Rim w biome flora='+(fl.ok?'ok':'FAIL')+' (trees='+(fb.trees||0)+', farBlobs='+(fb.far||0)+', floorPlants='+floorTot+', courtyardPlantings='+(fl.plantedSites||0)+'); stand-ins: peopleMeshes='+peopleMeshes+', vernStandins=['+standinItems.join(',')+']; BK_SIM: '+(S.actors||0)+' sim actors (0 stand-in meshes), Double Meeting '+(dh.ropeSide||0)+'/'+(dh.tallySide||0)+', happy='+(S.happy||0)+((S.problems||[]).length?'; PROBLEMS '+S.problems.join('; '):'')
  });
 }

 /* 14. Godot Exporter Wired (`core/export`) */
 {
  const parts = A.exportParts ? A.exportParts() : [];
  const need = ['terrain','city','buckets','materials','water','registry','atmos','hazards'];
  const city = A.export ? A.export('city') : null;
  const ok = need.every(k=>parts.includes(k)) && !!(city && city.lots && city.lots.length>=1350 && city.villages && city.villages.length===18);
  R.push({
   name:'exporter-wired',
   ok,
   detail:'parts=['+parts.join(', ')+'], city lots='+(city&&city.lots?city.lots.length:0)+', villages='+(city&&city.villages?city.villages.length:0)
  });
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
        if V.ready:
            try:
                await pg.wait_for_function('(window._texPending||0)===0', timeout=150000)
            except Exception:
                print('textures still decoding after 150 s', flush=True)
            await pg.evaluate("""()=>new Promise(res=>{
                let tries = 0;
                window._origRAF = window.requestAnimationFrame;
                window._khostFrame = null;
                window.requestAnimationFrame = fn => { window._khostFrame = fn; return 0; };
                const poll = () => {
                    if (window._khostFrame) { window._khostFrame(); res(); }
                    else if (++tries > 60) { res(); }
                    else setTimeout(poll, 50);
                };
                setTimeout(poll, 50);
            })""")
        e = await pg.evaluate("document.getElementById('errs').textContent")
        errs = list(V.errs) + ['console ' + t for k, t in pg.krator_console if k == 'error']
        print('ERROR PANEL:', e.strip() or '(clean)', flush=True)
        print('build:', json.dumps(await pg.evaluate('window._build||null')), flush=True)
        print('render:', json.dumps(await pg.evaluate('({calls:renderer.info.render.calls,tris:renderer.info.render.triangles})')), flush=True)
        print('blakhed:', json.dumps(await pg.evaluate('window._blakhed||null'))[:3000], flush=True)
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
                    'case': 'blakhed',
                    'page': 'settlements/blakhed/dist/blakhed.html',
                    'kind': 'data',
                    'query': '&'.join(q),
                    'files': files,
                    'page_errors': errs[:20],
                    'exported': datetime.date.today().isoformat()
                }, fh, indent=2)
        if a.cut:
            await pg.evaluate('()=>{if(typeof KHOST!=="undefined"&&KHOST.cut){const u=KHOST.cut.pick();if(u)KHOST.cut.to(u,0);}else if(typeof cutSet==="function")cutSet(true);}')
        if a.night:
            await pg.evaluate('nightSet(true)')
        if a.eval:
            print(json.dumps(await pg.evaluate(a.eval), indent=1)[:12000], flush=True)
        if a.cam:
            v = [float(t) for t in a.cam.split(',')]
            await pg.evaluate('v=>{if(typeof KHOST!=="undefined"&&KHOST.setView)KHOST.setView(...v);else setView(...v);if(window._khostFrame)window._khostFrame();}', v)
            if a.cut:
                await pg.evaluate('()=>{if(typeof KHOST!=="undefined"&&KHOST.cut){const u=KHOST.cut.pick();if(u)KHOST.cut.to(u,0);}if(window._khostFrame)window._khostFrame();}')
            await V.shot(os.path.join(a.out, 'cam.png'), view='cam')
            print('shot cam.png', flush=True)
        all_v = await pg.evaluate('Object.keys(VIEWS)')
        views = [] if a.views == 'none' else (all_v if a.all_views else parse_views(a.views.replace('|', ','), all_v))
        for i, vn in enumerate(views):
            found = await pg.evaluate('n=>{if(!VIEWS[n])return false;if(typeof KHOST!=="undefined"&&KHOST.go)KHOST.go(n);else setView(...VIEWS[n]);if(window._khostFrame)window._khostFrame();return true;}', vn)
            if not found:
                print('no view', vn, flush=True)
                continue
            if a.cut:
                await pg.evaluate('()=>{if(typeof KHOST!=="undefined"&&KHOST.cut){const u=KHOST.cut.pick();if(u)KHOST.cut.to(u,0);}else if(typeof cutSet==="function"){cutSet(false);cutSet(true);}if(window._khostFrame)window._khostFrame();}')
            fn = os.path.join(a.out, ('%02d-' % i) + ''.join(c if c.isalnum() else '_' for c in vn)[:48] + '.png')
            await V.shot(fn, view=vn)
            print('shot', fn, flush=True)
        e2 = await pg.evaluate("document.getElementById('errs').textContent")
        if e2.strip() and e2 != e:
            print('ERROR PANEL after views:', e2, flush=True)
            bad = True
        if bad:
            fails.append('blakhed checks (error panel, page errors or an assert)')
    return V.exit()


if __name__ == '__main__':
    if any(os.path.basename(x).startswith('blakhed-chapter') for x in sys.argv[1:]):   # build.py --chapter
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
        import sheet_verify, hall_verify
        sheet_verify.run('iziz-vernacular', extra=hall_verify.hall_js('BKHALL', chapters=True))
        sys.exit(0)
    ap = argparse.ArgumentParser()
    ap.add_argument('html', nargs='?', default=os.path.join(HERE, 'dist', 'blakhed.html'))
    ap.add_argument('--views', default='Overview,The Market,The Dalab mission,Dalab healers and biogel court,The Golden Tears,Inside the caravanserai court,Inside the double hall,The Winterings,The Icegarth,The Stairhead,The toll post')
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
    ap.add_argument('--no-cache', action='store_true')
    sys.exit(asyncio.run(run(ap.parse_args())))
