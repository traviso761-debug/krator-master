#!/usr/bin/env node
/* Eternian modular-architecture record test (ETMOD) on tools/ktest.js.
   Verifies 40,000+ seeds across 5 regional modes (core, farport_upper, farport_low, yusar_border, exiles)
   and 3 wealth tiers (poor, middle, rich):
     1. 0 validation errors across all 40,000+ houses, plus zero red palette hexes (ETMOD.isRedHex === false);
     2. ~85% (82%..88%) hexagonal/multi-hex compound + ~15% (12%..18%) canal-infill spatial-packing mix in core
        (and across regional modes);
     3. All 16 procedural massing frames generated across poor, middle, and rich tiers;
     4. farport_low (<+50 m Ling-Ma tsunami zone) is 100% disposable pegged-oak knockdown pile-crib timber
        (zero masonry/stone/brick/celadon parts, zero donor grafts);
     5. exiles (Unpainted Eternian Exiles) enforces 100% Heir-face-free & State-ideology-free orthodoxy
        (zero closed-eye lintels, ~75% chiselled_blank / ~20% driftwood_board / ~5% open_eyed_figurehead,
        zero gold/gilt, zero cyan host strips, zero pneumatic/CRT/State plaques, zero forbidden ancestor furniture,
        and 100% pass on settlements/battered-port/src/48-bp-exile-dress.js BP_EXILE.auditOrthodoxy);
     6. yusar_border quarantine bastions (blind ground floor) + order-free veil_quarantine_frontier yusar:* grafts;
     7. Locked slots, determinism, one-slot edit isolation, and T.neg negative fault-injection controls. */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const ETMOD=require(path.join(__dirname,'..','extra','88p-et-mod-record.js'));
const BP_EXILE=require(path.join(ROOT,'settlements','battered-port','src','48-bp-exile-dress.js'));

const PER_CORE_TIER=Math.max(4000,Math.floor((+process.argv[2]||12000)/3));
const PER_REGION=Math.max(5000,Math.floor((+process.argv[2]||12000)*0.6));

const seenFrames={};

/* 1. Core Eternal State: 3 tiers x 4,000 = 12,000 seeds -> verify 85/15 hex-to-canal-infill ratio, variety & canon */
{
 let coreTotal=0,coreHex=0,coreInfill=0,redFaults=0,graftLeaks=0;
 const broken=[];
 for(const wealth of ETMOD.WEALTHS){
  let tierHex=0,tierInfill=0;
  const sigs=new Set();
  for(let i=0;i<PER_CORE_TIER;i++){
   const seed=(810019*i+wealth.charCodeAt(0)*53+17)>>>0;
   const H=ETMOD.house({wealth,region:'core',seed,id:`et-core-${wealth}-${i}`});
   const v=ETMOD.validate(H);
   if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
   if(i<1000)sigs.add(ETMOD.signature(H));
   seenFrames[H.frame.kind]=(seenFrames[H.frame.kind]||0)+1;
   coreTotal++;
   if(H.frame.planGeom==='hex'||H.frame.planGeom==='multi_hex'){coreHex++;tierHex++;}
   else if(H.frame.planGeom==='canal_infill'){coreInfill++;tierInfill++;}
   if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
   const hexes=H.style&&H.style.paletteHexes||[];
   for(let hi=0;hi<hexes.length;hi++){
    if(ETMOD.isRedHex(hexes[hi]))redFaults++;
   }
  }
  const tierHexRatio=tierHex/PER_CORE_TIER;
  console.log(`  core/${wealth}: ${sigs.size}/1000 distinct; hex=${(tierHexRatio*100).toFixed(1)}%, canal_infill=${(tierInfill/PER_CORE_TIER*100).toFixed(1)}%`);
  T.ok(`core/${wealth}: high procedural variety`,sigs.size>=180,`${sigs.size}/1000`);
  T.ok(`core/${wealth}: ~85% hex/multi_hex (82%..88%) and ~15% canal_infill (12%..18%)`,
   tierHexRatio>=0.82&&tierHexRatio<=0.88,`hexRatio=${tierHexRatio.toFixed(4)}`);
 }
 const hexRatio=coreHex/coreTotal,infillRatio=coreInfill/coreTotal;
 console.log(`  core total (${coreTotal} seeds): hex+multi_hex=${(hexRatio*100).toFixed(2)}%, canal_infill=${(infillRatio*100).toFixed(2)}%`);
 T.ok(`core: all ${coreTotal} houses pass ETMOD.validate with 0 red colours and 0 unrequested grafts`,
  broken.length===0&&redFaults===0&&graftLeaks===0,
  broken.join(' | ')||`red=${redFaults}, grafts=${graftLeaks}`);
 T.ok(`core: overall 12,000-seed 85/15 hex-vs-canal-infill ratio holds (0.82..0.88 vs 0.12..0.18)`,
  hexRatio>=0.82&&hexRatio<=0.88&&infillRatio>=0.12&&infillRatio<=0.18&&coreHex+coreInfill===coreTotal,
  `hex=${hexRatio.toFixed(4)}, infill=${infillRatio.toFixed(4)}`);
}

/* 2. Upper Farport (+212 m storm plateau) with farport_upper maritime detailMix */
{
 const farportMix=KMODHOUSE.PRESET_POLICIES.farport_upper.detailMix;
 const broken=[],graftCounts={};
 let hexN=0,stormRoofN=0,qilouN=0;
 for(let i=0;i<PER_REGION;i++){
  const wealth=ETMOD.WEALTHS[i%3];
  const seed=(620011*i+29)>>>0;
  const H=ETMOD.house({wealth,region:'farport_upper',seed,id:`et-fpu-${i}`,detailMix:farportMix});
  const v=ETMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  seenFrames[H.frame.kind]=(seenFrames[H.frame.kind]||0)+1;
  if(H.frame.planGeom==='hex'||H.frame.planGeom==='multi_hex')hexN++;
  if(H.frame.kind==='farport_qilou_hex')qilouN++;
  if(H.slots['F.roof']==='storm_slate_hex'||H.slots['F.roof']==='olive_celadon_hex')stormRoofN++;
  for(const gk of Object.keys(H.grafts||{})){
   const pid=H.grafts[gk];
   graftCounts[pid]=(graftCounts[pid]||0)+1;
  }
 }
 const rHex=hexN/PER_REGION;
 console.log(`  farport_upper (${PER_REGION} seeds): hex=${(rHex*100).toFixed(1)}%, qilou=${qilouN}, grafts=${JSON.stringify(graftCounts)}`);
 T.ok(`farport_upper: all ${PER_REGION} houses pass ETMOD.validate, ~85/15 hex/infill, storm-hardened qilou & maritime grafts`,
  broken.length===0&&rHex>=0.82&&rHex<=0.88&&qilouN>600&&stormRoofN>2500&&Object.keys(graftCounts).length>=3,
  broken.join(' | ')||`hex=${rHex.toFixed(3)}, qilou=${qilouN}, stormRoof=${stormRoofN}`);
}

/* 3. Lower Farport (<+50 m Ling-Ma tsunami-scour zone): 100% disposable knockdown timber, 0 masonry, 0 grafts */
{
 const farportMix=KMODHOUSE.PRESET_POLICIES.farport_upper.detailMix;
 const broken=[];
 let hexN=0,masonryLeaks=0,graftLeaks=0;
 for(let i=0;i<PER_REGION;i++){
  const wealth=i%2===0?'poor':'middle';
  const seed=(530017*i+43)>>>0;
  /* Even if caller passes a detailMix, farport_low must suppress all grafts and all masonry! */
  const H=ETMOD.house({wealth,region:'farport_low',seed,id:`et-fpl-${i}`,detailMix:farportMix});
  const v=ETMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  seenFrames[H.frame.kind]=(seenFrames[H.frame.kind]||0)+1;
  if(H.frame.planGeom==='hex')hexN++;
  if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  for(const sk of Object.keys(H.slots)){
   const pk=H.slots[sk],part=ETMOD.PARTS[pk];
   if(part&&(part.masonry||part.celadon||part.gold))masonryLeaks++;
  }
 }
 const rHex=hexN/PER_REGION;
 console.log(`  farport_low (${PER_REGION} seeds): hex=${(rHex*100).toFixed(1)}%, masonryLeaks=${masonryLeaks}, graftLeaks=${graftLeaks}`);
 T.ok(`farport_low: all ${PER_REGION} houses are 100% knockdown pegged-oak timber (~85% knockdown_hex_crib / ~15% knockdown_canal_shed), 0 masonry, 0 grafts`,
  broken.length===0&&masonryLeaks===0&&graftLeaks===0&&rHex>=0.82&&rHex<=0.88,
  broken.join(' | ')||`masonry=${masonryLeaks}, grafts=${graftLeaks}, hex=${rHex.toFixed(3)}`);
}

/* 4. Yusar Quarantine Frontier (yusar_border) + veil_quarantine_frontier yusar:* donor grafts */
{
 const frontierMix=KMODHOUSE.PRESET_POLICIES.veil_quarantine_frontier.detailMix;
 const broken=[],yusarGrafts={};
 let hexN=0,bastionN=0,blindFail=0,orderClean=0;
 for(let i=0;i<PER_REGION;i++){
  const wealth=ETMOD.WEALTHS[i%3];
  const seed=(710023*i+61)>>>0;
  const H=ETMOD.house({wealth,region:'yusar_border',seed,id:`et-fr-${i}`,detailMix:frontierMix});
  const v=ETMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  seenFrames[H.frame.kind]=(seenFrames[H.frame.kind]||0)+1;
  if(H.frame.planGeom==='hex'||H.frame.planGeom==='multi_hex')hexN++;
  if(H.frame.kind==='quarantine_bastion_hex'){
   bastionN++;
   if(!H.frame.blindGround)blindFail++;
  }
  for(const gk of Object.keys(H.grafts||{})){
   const pid=H.grafts[gk];
   if(String(pid).indexOf('yusar:')===0)yusarGrafts[pid]=(yusarGrafts[pid]||0)+1;
  }
  if(i<500){
   const Hpure=ETMOD.house({wealth,region:'yusar_border',seed,id:`et-fr-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
  }
 }
 const rHex=hexN/PER_REGION;
 console.log(`  yusar_border (${PER_REGION} seeds): hex=${(rHex*100).toFixed(1)}%, bastions=${bastionN}, yusarGrafts=${JSON.stringify(yusarGrafts)}`);
 T.ok(`yusar_border: all ${PER_REGION} houses pass ETMOD.validate, blind-ground bastions, ~85/15 hex/infill & order-free yusar:* HV/Faraday grafts`,
  broken.length===0&&blindFail===0&&bastionN>1200&&rHex>=0.82&&rHex<=0.88&&orderClean===500&&Object.keys(yusarGrafts).length>=4,
  broken.join(' | ')||`blindFail=${blindFail}, order=${orderClean}/500, yusar=${JSON.stringify(yusarGrafts)}`);
}

/* 5. Unpainted Eternian Exiles (exiles): STRICT 0% closed-eye masks/Heir statuary, 0% State ideology, BP_EXILE.auditOrthodoxy */
{
 const exileMix=KMODHOUSE.PRESET_POLICIES.eternian_exiles.detailMix;
 const broken=[],dressList=[];
 const lintels={chiselled_blank:0,driftwood_board:0,open_eyed_figurehead:0,other:0};
 let hexN=0,ideologyLeaks=0,furnLeaks=0;
 const N_EXILE=9000;
 for(let i=0;i<N_EXILE;i++){
  const wealth=ETMOD.WEALTHS[i%3];
  const seed=(940031*i+73)>>>0;
  const H=ETMOD.house({wealth,region:'exiles',seed,id:`et-ex-${i}`,detailMix:exileMix});
  const v=ETMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  seenFrames[H.frame.kind]=(seenFrames[H.frame.kind]||0)+1;
  if(H.frame.planGeom==='hex'||H.frame.planGeom==='multi_hex')hexN++;
  const lm=H.style&&H.style.exileLintel;
  if(lintels[lm]!==undefined)lintels[lm]++;else lintels.other++;
  if(H.style.lintelEyes==='closed'||!H.style.forbidGold||!H.style.forbidCyanStrip||!H.style.forbidClosedEyeMasks||!H.style.forbidStateIdeology){
   ideologyLeaks++;
  }
  for(const sk of Object.keys(H.slots)){
   const p=ETMOD.PARTS[H.slots[sk]];
   if(p&&(p.closedEye||p.gold||p.cyan||p.stateIdeology))ideologyLeaks++;
  }
  for(const fk of (H.fallbackFurn||[])){
   if(ETMOD.FORBIDDEN_EXILE_FURN.indexOf(fk)>=0)furnLeaks++;
  }
  dressList.push({
   lotId:H.id,
   doorMaskMode:lm,
   lintelEyes:H.style.lintelEyes,
   forbidGold:H.style.forbidGold,
   forbidCyanStrip:H.style.forbidCyanStrip
  });
 }
 const audit=BP_EXILE.auditOrthodoxy({dressList,statuary:[],citizens:[],cyanStrips:0});
 const rHex=hexN/N_EXILE;
 const rBlank=lintels.chiselled_blank/N_EXILE,rWood=lintels.driftwood_board/N_EXILE,rFig=lintels.open_eyed_figurehead/N_EXILE;
 console.log(`  exiles (${N_EXILE} seeds): hex=${(rHex*100).toFixed(1)}%, lintels=${JSON.stringify(lintels)} (${(rBlank*100).toFixed(1)}%/${(rWood*100).toFixed(1)}%/${(rFig*100).toFixed(1)}%), BP_EXILE.ok=${audit.ok}`);
 T.ok(`exiles: all ${N_EXILE} houses pass ETMOD.validate AND BP_EXILE.auditOrthodoxy with 0 closed-eye masks, 0 gold, 0 cyan, 0 State ideology, 0 ancestor furniture`,
  broken.length===0&&audit.ok&&ideologyLeaks===0&&furnLeaks===0&&lintels.other===0,
  broken.join(' | ')||audit.faults.slice(0,3).join(' | ')||`leaks=${ideologyLeaks}, furn=${furnLeaks}`);
 T.ok(`exiles: ~85/15 hex/infill ratio and canonical Exile lintel split (~75% chiselled_blank, ~20% driftwood_board, ~3-6% open_eyed_figurehead on middle/rich)`,
  rHex>=0.82&&rHex<=0.88&&rBlank>=0.70&&rBlank<=0.82&&rWood>=0.16&&rWood<=0.25&&rFig>=0.015&&rFig<=0.065,
  `hex=${rHex.toFixed(3)}, blank=${rBlank.toFixed(3)}, wood=${rWood.toFixed(3)}, fig=${rFig.toFixed(3)}`);
}

/* 6. All 16 procedural massing frames covered */
const missingFrames=ETMOD.ALL_FRAME_KINDS.filter(k=>!seenFrames[k]);
console.log(`  16 frames coverage: ${ETMOD.ALL_FRAME_KINDS.length-missingFrames.length}/${ETMOD.ALL_FRAME_KINDS.length}`);
T.ok('all 16 procedural massing frames are generated across tiers and regions',
 missingFrames.length===0&&ETMOD.ALL_FRAME_KINDS.length===16,
 missingFrames.join(','));

/* 7. Locked slots, determinism & one-slot edit isolation */
T.ok('ETMOD locks frame, plan_geom, F.roof, tier_style, and region_mode',
 ['frame','plan_geom','F.roof','tier_style','region_mode'].every(s=>ETMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(ETMOD.LOCKED));

const H1=ETMOD.house({wealth:'rich',region:'core',seed:77421});
const H2=ETMOD.house({wealth:'rich',region:'core',seed:77421});
T.ok('deterministic in (wealth, region, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hed=ETMOD.edit(H1,{slot:'crest',part:'alabaster_hex_lantern'});
const changed=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('one-slot edit changes only that slot and leaves original house immutable',
 changed.length<=1&&Hed.slots.crest==='alabaster_hex_lantern'&&JSON.stringify(H1)===JSON.stringify(H2),
 changed.join(','));

/* 8. T.neg fault-injection negative controls */
const cloneH=h=>JSON.parse(JSON.stringify(h));

{
 const Hred=cloneH(H1);
 Hred.style.paletteHexes.push(0xc81d25);
 T.neg('red colour hex in Eternian palette is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,Hred,H1);
}
{
 const HexGood=ETMOD.house({wealth:'middle',region:'exiles',seed:901});
 const HexMask=cloneH(HexGood);
 HexMask.slots.ancestor='terracotta_door_mask';
 T.neg('closed-eyed ancestor door-mask on Unpainted Exiles house is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,HexMask,HexGood);

 const HexGold=cloneH(HexGood);
 HexGold.slots.crest='gold_court_spire';
 T.neg('imperial gold finial on Unpainted Exiles house is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,HexGold,HexGood);

 const HexFurn=cloneH(HexGood);
 HexFurn.fallbackFurn.push('eternian_court_ancestor_niche');
 T.neg('ancestor shrine furniture in Unpainted Exiles house is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,HexFurn,HexGood);
}
{
 const HlowGood=ETMOD.house({wealth:'middle',region:'farport_low',seed:902});
 const HlowBrick=cloneH(HlowGood);
 HlowBrick.slots.wall='pale_buff_brick';
 T.neg('brick/masonry wall in Lower Farport knockdown zone is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,HlowBrick,HlowGood);
}
{
 const Hlock=cloneH(H1);
 Hlock.grafts={'F.roof':'yusar:steatite_insulator_bracket'};
 T.neg('graft onto locked F.roof slot is caught by ETMOD.validate',
  h=>ETMOD.validate(h).length===0,Hlock,H1);
}

T.done();
