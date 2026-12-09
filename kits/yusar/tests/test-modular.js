#!/usr/bin/env node
/* Cyberpunk Yusar ("Scrap Eternian") modular-house record test (kits/yusar) on tools/ktest.js.
   Verifies 30,000 seeds across poor, middle, rich, and Stil-Wok / Carcosa / Henge mixing presets:
     - 100% strictly non-hexagonal plans across all 30,000 houses (0 hex plans, 0 6-sided polygons, 0 validation errors);
     - style.salvage stays strictly in [0, 1], defaulting to 0.72 and clamping out-of-range inputs;
     - poor covers container_shack_stack, hydro_vat_lean_to, alley_kiosk_bunker;
     - middle covers shibuya_cantilever_tenement, chopped_gothic_splice, decon_airlock_row;
     - rich covers henge_faraday_tower, carcosa_megablock_graft, relic_syndicate_compound;
     - lockedSlots ['frame', 'plan_geom', 'F.roof', 'faraday'] & PRESET_POLICIES.stil_wok_cordon / henge_core grafts behave order-free;
     - determinism, one-slot edit isolation, and T.neg fault-injection tests (explicitly rejecting plan_geom: 'hex' & 6-sided outlines). */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const YSUMOD=require(path.join(__dirname,'..','src','88p-ysu-mod-record.js'));

const PER_GROUP=Math.max(1000,Math.floor((+process.argv[2]||30000)/4));
const cordonMix=KMODHOUSE.PRESET_POLICIES.stil_wok_cordon.detailMix;
const hengeMix=KMODHOUSE.PRESET_POLICIES.henge_core.detailMix;

/* 1-3. Pure Yusar wealth tiers: poor, middle, rich (3 x 7,500 = 22,500 seeds) */
for(const wealth of ['poor','middle','rich']){
 const broken=[],sigs=new Set(),frames={},plans={};
 let badSalv=0,hexHits=0,graftLeaks=0,multiSt=0;
 for(let i=0;i<PER_GROUP;i++){
  const seed=(945017*i+wealth.charCodeAt(0)*53+23)>>>0;
  const salvOpt=(i%7===0)?undefined:(i%7===1?0:(i%7===2?1:(i%7===3?0.88:undefined)));
  const enclave=YSUMOD.ENCLAVES[i%3];
  const H=YSUMOD.house({wealth,salvage:salvOpt,enclave,seed,id:`ysu-${wealth}-${i}`});
  const v=YSUMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(i<1000)sigs.add(YSUMOD.signature(H));
  frames[H.frame.kind]=(frames[H.frame.kind]||0)+1;
  plans[H.slots.plan_geom]=(plans[H.slots.plan_geom]||0)+1;
  if(H.frame.storeys>1)multiSt++;
  if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  if(H.slots.plan_geom==='hex'||String(H.slots.plan_geom).indexOf('hex')>=0||(H.frame.outline||[]).length===6)hexHits++;
  for(const rm of (H.interior&&H.interior.rooms||[])){
   if((rm.poly||[]).length===6)hexHits++;
  }
  if(!(H.style.salvage>=0&&H.style.salvage<=1))badSalv++;
  if(salvOpt===undefined&&Math.abs(H.style.salvage-0.72)>1e-6)badSalv++;
  if(salvOpt===0&&H.style.salvage!==0)badSalv++;
  if(salvOpt===1&&H.style.salvage!==1)badSalv++;
 }
 console.log(`  yusar/${wealth}: ${sigs.size}/1000 distinct; frames=${JSON.stringify(frames)}; plans=${JSON.stringify(plans)}`);
 T.ok(`yusar/${wealth}: all ${PER_GROUP} houses pass YSUMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok(`yusar/${wealth}: 100% strictly non-hexagonal plans and room polygons (0% hex)`,hexHits===0,hexHits);
 T.ok(`yusar/${wealth}: high procedural signature diversity`,sigs.size>=180,`${sigs.size}/1000`);
 T.ok(`yusar/${wealth}: salvage dial defaults to 0.72 and honors 0..1 bounds`,badSalv===0,badSalv);
 T.ok(`yusar/${wealth}: zero unrequested grafts when detailMix is off`,graftLeaks===0,graftLeaks);

 if(wealth==='poor'){
  T.ok('poor: covers container_shack_stack, hydro_vat_lean_to, and alley_kiosk_bunker',
   frames.container_shack_stack>1800&&frames.hydro_vat_lean_to>1800&&frames.alley_kiosk_bunker>1800&&multiSt>1800,
   JSON.stringify(frames));
 }
 if(wealth==='middle'){
  T.ok('middle: covers shibuya_cantilever_tenement, chopped_gothic_splice, and decon_airlock_row',
   frames.shibuya_cantilever_tenement>1800&&frames.chopped_gothic_splice>1800&&frames.decon_airlock_row>1800&&multiSt>3600,
   JSON.stringify(frames));
 }
 if(wealth==='rich'){
  T.ok('rich: covers henge_faraday_tower, carcosa_megablock_graft, and relic_syndicate_compound',
   frames.henge_faraday_tower>1800&&frames.carcosa_megablock_graft>1800&&frames.relic_syndicate_compound>1800&&multiSt===PER_GROUP,
   JSON.stringify(frames));
 }
}

/* 4. Stil-Wok Cordon & Henge Core two-axis detailMix order-independence (7,500 seeds) */
{
 const broken=[],donorHits={eternian:0,pylon:0};
 let orderClean=0,selfGrafts=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=YSUMOD.WEALTHS[i%3];
  const mix=(i%2===0)?cordonMix:hengeMix;
  const seed=(810037*i+73)>>>0;
  const H=YSUMOD.house({wealth,enclave:i%2===0?'stil_wok':'henge',seed,id:`ysu-mix-${i}`,detailMix:mix});
  const v=YSUMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  for(const gk of Object.keys(H.grafts||{})){
   const dk=H.grafts[gk].split(':')[0];
   if(dk==='yusar')selfGrafts++;
   donorHits[dk]=(donorHits[dk]||0)+1;
  }
  if(i<500){
   const Hpure=YSUMOD.house({wealth,enclave:i%2===0?'stil_wok':'henge',seed,id:`ysu-mix-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
  }
 }
 console.log(`  stil_wok_and_henge_mix: donors=${JSON.stringify(donorHits)}; orderClean=${orderClean}/500`);
 T.ok(`stil_wok_and_henge_mix: all ${PER_GROUP} houses pass YSUMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok('detailMix grafts scavenged Eternian and Pylon donors order-free with 0 self-grafts',
  donorHits.eternian>800&&donorHits.pylon>200&&selfGrafts===0&&orderClean===500,
  `order=${orderClean}/500, selfGrafts=${selfGrafts}, donors=${JSON.stringify(donorHits)}`);
}

/* 5. Out-of-range salvage clamping, locked slots, determinism & one-slot edit isolation */
const Hlo=YSUMOD.house({wealth:'poor',salvage:-2.5,seed:109});
const Hhi=YSUMOD.house({wealth:'rich',salvage:4.5,seed:109});
T.ok('out-of-range o.salvage inputs clamp cleanly to [0, 1]',Hlo.style.salvage===0&&Hhi.style.salvage===1,
 `${Hlo.style.salvage}, ${Hhi.style.salvage}`);

T.ok('YSUMOD locks frame, plan_geom, F.roof, and faraday',
 ['frame','plan_geom','F.roof','faraday'].every(s=>YSUMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(YSUMOD.LOCKED));

const H1=YSUMOD.house({wealth:'rich',seed:34521}),H2=YSUMOD.house({wealth:'rich',seed:34521});
T.ok('deterministic in (wealth, enclave, salvage, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hed=YSUMOD.edit(H1,{slot:'signage',part:'latin_hv_fascia'});
const changed=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('one-slot edit changes only that slot and preserves original',
 changed.length<=1&&Hed.slots.signage==='latin_hv_fascia'&&JSON.stringify(H1)===JSON.stringify(H2),
 changed.join(','));

/* 6. T.neg fault-injection negative controls (strictly rejecting hexagonal plans & rule violations!) */
const badHexSlot=YSUMOD.edit(H1,{slot:'plan_geom',part:'hex'});
T.neg('fault-injected plan_geom: hex is strictly rejected by non-hexagonal-orthodoxy',
 h=>YSUMOD.validate(h).length===0,badHexSlot,H1);

const badHexFrame=JSON.parse(JSON.stringify(H1));
badHexFrame.frame.planGeom='hex';
T.neg('fault-injected frame.planGeom = hex is rejected',
 h=>YSUMOD.validate(h).length===0,badHexFrame,H1);

const badHexOutline=JSON.parse(JSON.stringify(H1));
badHexOutline.frame.outline=[[4,0],[2,3.46],[-2,3.46],[-4,0],[-2,-3.46],[2,-3.46]];
T.neg('fault-injected 6-sided regular hexagon outline is rejected',
 h=>YSUMOD.validate(h).length===0,badHexOutline,H1);

const badHexRoom=JSON.parse(JSON.stringify(H1));
badHexRoom.interior.rooms[0].poly=[[3,0],[1.5,2.6],[-1.5,2.6],[-3,0],[-1.5,-2.6],[1.5,-2.6]];
T.neg('fault-injected 6-sided hexagonal interior room polygon is rejected',
 h=>YSUMOD.validate(h).length===0,badHexRoom,H1);

const Hpoor=YSUMOD.house({wealth:'poor',seed:419});
const badExocageOnPoor=YSUMOD.edit(Hpoor,{slot:'faraday',part:'full_faraday_exocage'});
T.neg('full exterior Faraday exocage on poor shanty is rejected',
 h=>YSUMOD.validate(h).length===0,badExocageOnPoor,Hpoor);

const badLowPlinth=JSON.parse(JSON.stringify(Hpoor));
badLowPlinth.frame.plinth=0.12;
T.neg('acid-runoff unsafe 0.12 m plinth fails acid-rain-plinth-clearance',
 h=>YSUMOD.validate(h).length===0,badLowPlinth,Hpoor);

const goodGraft=YSUMOD.edit(H1,{graft:'G.awning',part:'eternian:celadon_flare_hood'});
const badLockedPlanGraft=YSUMOD.edit(H1,{graft:'plan_geom',part:'eternian:celadon_flare_hood'});
const badLockedFaradayGraft=YSUMOD.edit(H1,{graft:'faraday',part:'eternian:pneumatic_dispatch_drop'});
const badDesertDonor=YSUMOD.edit(H1,{graft:'G.yard',part:'dasri:halite_and_water_jars'});
T.neg('grafting locked slot plan_geom is rejected',h=>YSUMOD.validate(h).length===0,badLockedPlanGraft,goodGraft);
T.neg('grafting locked slot faraday is rejected',h=>YSUMOD.validate(h).length===0,badLockedFaradayGraft,goodGraft);
T.neg('grafting disallowed desert dasri donor onto Yusar building is rejected',h=>YSUMOD.validate(h).length===0,badDesertDonor,goodGraft);

T.done();
