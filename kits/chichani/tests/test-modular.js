#!/usr/bin/env node
/* Archaic Shim & Chichani Homelands modular-house record test (kits/chichani) on tools/ktest.js.
   Verifies 30,000 seeds across poor, middle, rich, and Shim Old-Capital mix:
     - every canon rule holds across all 30,000 houses (0 validation errors);
     - style.moss stays strictly in [0, 1], defaulting to 0.45 ("a little moss-grown") and clamping out-of-range inputs;
     - poor covers horned_pile_hut, battered_fret_cottage, moss_basalt_cell;
     - middle covers tapered_drum_court, kund_courtyard_house, ribbed_vault_hall, keyhole_rowhouse;
     - rich covers nymphaeum_oculus_manor, mandapa_oculus_compound, rekha_clan_sanctuary, lotus_terrace_villa;
     - flood plinth clearance (>= 0.70 m on horned_pile_hut, >= 0.45 m elsewhere) & navigable exterior KWALK stairs on multi-storey frames;
     - lockedSlots ['frame', 'F.roof', 'portal', 'masonry'] and PRESET_POLICIES.shim_old_capital voth grafts behave order-free;
     - determinism, one-slot edit isolation, and T.neg negative controls. */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const CHICMOD=require(path.join(__dirname,'..','src','88p-ch-mod-record.js'));

const PER_GROUP=Math.max(1000,Math.floor((+process.argv[2]||30000)/4));
const shimMix=KMODHOUSE.PRESET_POLICIES.shim_old_capital.detailMix;

/* 1-3. Pure Archaic Chichani wealth tiers: poor, middle, rich (3 x 7,500 = 22,500 seeds) */
for(const wealth of ['poor','middle','rich']){
 const broken=[],sigs=new Set(),frames={};
 let badMoss=0,badLit=0,graftLeaks=0,multiSt=0;
 for(let i=0;i<PER_GROUP;i++){
  const seed=(890009*i+wealth.charCodeAt(0)*43+17)>>>0;
  const mossOpt=(i%7===0)?undefined:(i%7===1?0:(i%7===2?1:(i%7===3?0.80:undefined)));
  const H=CHICMOD.house({wealth,moss:mossOpt,seed,id:`ch-${wealth}-${i}`});
  const v=CHICMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(i<1000)sigs.add(CHICMOD.signature(H));
  frames[H.frame.kind]=(frames[H.frame.kind]||0)+1;
  if(H.frame.storeys>1)multiSt++;
  if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  if(!(H.style.moss>=0&&H.style.moss<=1))badMoss++;
  if(mossOpt===undefined&&Math.abs(H.style.moss-0.45)>1e-6)badMoss++;
  if(mossOpt===0&&H.style.moss!==0)badMoss++;
  if(mossOpt===1&&H.style.moss!==1)badMoss++;
  if(wealth!=='rich'&&H.style.lit)badLit++;
 }
 console.log(`  chichani/${wealth}: ${sigs.size}/1000 distinct; frames=${JSON.stringify(frames)}; multiSt=${multiSt}`);
 T.ok(`chichani/${wealth}: all ${PER_GROUP} houses pass CHICMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok(`chichani/${wealth}: high procedural variety`,sigs.size>=180,`${sigs.size}/1000`);
 T.ok(`chichani/${wealth}: moss dial defaults to 0.45 and honors 0..1 bounds`,badMoss===0,badMoss);
 T.ok(`chichani/${wealth}: zero unrequested grafts when detailMix is off`,graftLeaks===0,graftLeaks);
 T.ok(`chichani/${wealth}: architectural lamp glow restricted to rich tier`,badLit===0,badLit);

 if(wealth==='poor'){
  T.ok('poor: covers horned_pile_hut, battered_fret_cottage, and moss_basalt_cell',
   frames.horned_pile_hut>1200&&frames.battered_fret_cottage>1200&&frames.moss_basalt_cell>1200,
   JSON.stringify(frames));
 }
 if(wealth==='middle'){
  T.ok('middle: covers tapered_drum_court, kund_courtyard_house, ribbed_vault_hall, and keyhole_rowhouse',
   frames.tapered_drum_court>1000&&frames.kund_courtyard_house>1000&&frames.ribbed_vault_hall>1000&&frames.keyhole_rowhouse>1000&&multiSt>2000,
   JSON.stringify(frames));
 }
 if(wealth==='rich'){
  T.ok('rich: covers nymphaeum_oculus_manor, mandapa_oculus_compound, rekha_clan_sanctuary, and lotus_terrace_villa',
   frames.nymphaeum_oculus_manor>1000&&frames.mandapa_oculus_compound>1000&&frames.rekha_clan_sanctuary>1000&&frames.lotus_terrace_villa>1000,
   JSON.stringify(frames));
 }
}

/* 4. Shim Old-Capital Mix: high moss (0.80) + PRESET_POLICIES.shim_old_capital Vothic donor grafts (7,500 seeds) */
{
 const broken=[];
 const graftCounts={
  'voth:canton_frame_canopy':0,
  'voth:ash_diamond_crest':0,
  'voth:capped_pylon_finial':0,
  'voth:velothi_yard_shrine':0
 };
 let orderClean=0,badMoss80=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=CHICMOD.WEALTHS[i%3];
  const seed=(760013*i+53)>>>0;
  const H=CHICMOD.house({wealth,moss:0.80,seed,id:`ch-shim-${i}`,detailMix:shimMix});
  const v=CHICMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(Math.abs(H.style.moss-0.80)>1e-6)badMoss80++;
  for(const gk of Object.keys(H.grafts||{})){
   const pid=H.grafts[gk];
   graftCounts[pid]=(graftCounts[pid]||0)+1;
  }
  if(i<500){
   const Hpure=CHICMOD.house({wealth,moss:0.80,seed,id:`ch-shim-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
  }
 }
 console.log(`  shim_old_capital: moss=0.80; grafts=${JSON.stringify(graftCounts)}`);
 T.ok(`shim_old_capital: all ${PER_GROUP} houses pass CHICMOD.validate with moss=0.80`,broken.length===0&&badMoss80===0,broken.join(' | '));
 T.ok('shim_old_capital detailMix grafts all 4 Voth donor parts without perturbing host frame/slots (order-free)',
  graftCounts['voth:canton_frame_canopy']>200
   &&graftCounts['voth:ash_diamond_crest']>200
   &&graftCounts['voth:capped_pylon_finial']>200
   &&graftCounts['voth:velothi_yard_shrine']>200
   &&orderClean===500,
  `order=${orderClean}/500, grafts=${JSON.stringify(graftCounts)}`);
}

/* 5. Out-of-range moss clamping, locked slots, determinism & one-slot edit isolation */
const HclampLo=CHICMOD.house({wealth:'poor',moss:-2.5,seed:99});
const HclampHi=CHICMOD.house({wealth:'rich',moss:4.2,seed:99});
T.ok('out-of-range o.moss inputs clamp cleanly to [0, 1]',HclampLo.style.moss===0&&HclampHi.style.moss===1,
 `${HclampLo.style.moss}, ${HclampHi.style.moss}`);

T.ok('CHICMOD locks frame, F.roof, portal, and masonry',
 ['frame','F.roof','portal','masonry'].every(s=>CHICMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(CHICMOD.LOCKED));

const H1=CHICMOD.house({wealth:'rich',seed:88321}),H2=CHICMOD.house({wealth:'rich',seed:88321});
T.ok('deterministic in (wealth, moss, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hed=CHICMOD.edit(H1,{slot:'acroterion',part:'sun_wheel_crest'});
const changed=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('one-slot edit changes only that slot and preserves original',
 changed.length<=1&&Hed.slots.acroterion==='sun_wheel_crest'&&JSON.stringify(H1)===JSON.stringify(H2),
 changed.join(','));

/* 6. T.neg negative controls */
const badMossRec=JSON.parse(JSON.stringify(H1));
badMossRec.style.moss=1.45;
T.neg('corrupted style.moss > 1.0 fails moss-bounds validation',
 h=>CHICMOD.validate(h).length===0,badMossRec,H1);

const Hpoor=CHICMOD.house({wealth:'poor',seed:412});
const badPoorLit=JSON.parse(JSON.stringify(Hpoor));
badPoorLit.style.lit=true;
T.neg('poor house with architectural lamp glow (lit: true) is rejected',
 h=>CHICMOD.validate(h).length===0,badPoorLit,Hpoor);

const badRichPartOnPoor=CHICMOD.edit(Hpoor,{slot:'F.roof',part:'rekha_amalaka_spire'});
T.neg('rich rekha-amalaka spire on poor dwelling is rejected',
 h=>CHICMOD.validate(h).length===0,badRichPartOnPoor,Hpoor);

const badLowPlinth=JSON.parse(JSON.stringify(Hpoor));
badLowPlinth.frame.plinth=0.10;
T.neg('flood-unsafe 0.10 m plinth fails plinth-flood-clearance',
 h=>CHICMOD.validate(h).length===0,badLowPlinth,Hpoor);

const goodGraft=CHICMOD.edit(H1,{graft:'G.yard',part:'voth:velothi_yard_shrine'});
const badLockedGraft=CHICMOD.edit(H1,{graft:'F.roof',part:'voth:capped_pylon_finial'});
const badLockedPortal=CHICMOD.edit(H1,{graft:'portal',part:'voth:canton_frame_canopy'});
const badPylonDonor=CHICMOD.edit(H1,{graft:'G.yard',part:'pylon:solar_dish'});
T.neg('grafting locked slot F.roof is rejected',h=>CHICMOD.validate(h).length===0,badLockedGraft,goodGraft);
T.neg('grafting locked slot portal is rejected',h=>CHICMOD.validate(h).length===0,badLockedPortal,goodGraft);
T.neg('grafting futuristic pylon donor onto Chichani house is rejected',h=>CHICMOD.validate(h).length===0,badPylonDonor,goodGraft);

T.done();
