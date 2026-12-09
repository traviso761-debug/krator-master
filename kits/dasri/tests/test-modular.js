#!/usr/bin/env node
/* Dasri modular-house record & bundle test (kits/dasri/tests/test-modular.js) on tools/ktest.js.
   Verifies 30,000 DSMOD records across all 6 register x wealth combinations (urban & village x poor/middle/rich):
     - 0 rule violations across all 30,000 houses;
     - register height separation: village <= 12.8 m (mini_oasis_qasr <= 12.6 m) vs urban >= 12.0 m (<= 25.0 m);
     - all 12 procedural massing frames and all 3 urban + 3 village masonry traditions exercised;
     - Catch Caravan Crossing detailMix (zeijani & shumari donors across G.awning, G.door_trim, G.light, G.yard) order-free;
     - determinism, JSON round-trip, single-slot edit isolation, T.neg fault/fix pairs, and dasri_bundle.py --modular 3D cliff check. */
'use strict';
const path=require('path');
const vm=require('vm');
const cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);

const HERE=path.join(__dirname,'..');
const ROOT=path.join(HERE,'..','..');
require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const DSMOD=require(path.join(HERE,'extra','88p-ds-mod-record.js'));

const TOTAL=Math.max(6000,+process.argv[2]||30000);
const PER_COMBO=Math.floor(TOTAL/6);
const caravanMix=KMODHOUSE.PRESET_POLICIES.catch_caravan_crossing.detailMix;

const allFramesSeen=new Set();
const allUrbTrads=new Set();
const allVilTrads=new Set();
let totalTested=0;

/* 1. 30,000 DSMOD records across 6 (register x wealth) combinations (5,000 each) */
for(const reg of ['urban','village']){
 for(const wealth of ['poor','middle','rich']){
  const broken=[],sigs=new Set(),frames={},trads={};
  let badHeight=0,badStoreys=0,badQam=0,graftLeaks=0;
  for(let i=0;i<PER_COMBO;i++){
   const seed=(890009*i+reg.charCodeAt(0)*97+wealth.charCodeAt(0)*31+17)>>>0;
   const H=DSMOD.house({register:reg,wealth,seed,id:`ds-${reg}-${wealth}-${i}`});
   totalTested++;
   const v=DSMOD.validate(H);
   if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
   if(i<1000)sigs.add(DSMOD.signature(H));
   frames[H.frame.kind]=(frames[H.frame.kind]||0)+1;
   trads[H.slots.wall_tradition]=(trads[H.slots.wall_tradition]||0)+1;
   allFramesSeen.add(H.frame.kind);
   if(reg==='urban')allUrbTrads.add(H.slots.wall_tradition);
   else allVilTrads.add(H.slots.wall_tradition);
   if(Object.keys(H.grafts||{}).length>0)graftLeaks++;

   if(reg==='urban'){
    if(!(H.frame.totalH>=12.0&&H.frame.totalH<=25.0))badHeight++;
    if(H.frame.storeys<4||H.frame.storeys>7)badStoreys++;
    if(!DSMOD.PARTS[H.slots.window].qamariya)badQam++;
   }else{
    const capH=H.frame.kind==='mini_oasis_qasr'?12.6:12.8;
    if(!(H.frame.totalH>=4.2&&H.frame.totalH<=capH))badHeight++;
    if(H.frame.storeys<1||H.frame.storeys>3)badStoreys++;
    if(DSMOD.PARTS[H.slots.window].qamariya)badQam++;
   }
  }
  console.log(`  ${reg}/${wealth}: ${sigs.size}/1000 distinct; frames=${JSON.stringify(frames)}; trads=${JSON.stringify(trads)}`);
  T.ok(`${reg}/${wealth}: all ${PER_COMBO} houses pass DSMOD.validate (0 violations)`,broken.length===0,broken.join(' | '));
  T.ok(`${reg}/${wealth}: enforce register height, storey & qamariya bounds`,badHeight===0&&badStoreys===0&&badQam===0,
   `badH=${badHeight} badSt=${badStoreys} badQam=${badQam}`);
  T.ok(`${reg}/${wealth}: zero unrequested grafts when detailMix is off`,graftLeaks===0,graftLeaks);
  T.ok(`${reg}/${wealth}: high procedural massing & slot variety`,sigs.size>=180,`${sigs.size}/1000`);
 }
}

T.ok('tested >= 30,000 total DSMOD records across all 6 combinations',totalTested>=30000,`${totalTested} records`);
T.ok('all 6 urban Jabal frames and all 6 Dasri village/oasis frames exercised (12/12)',
 DSMOD.URBAN_FRAMES.every(f=>allFramesSeen.has(f))&&DSMOD.VILLAGE_FRAMES.every(f=>allFramesSeen.has(f))&&allFramesSeen.size===12,
 Array.from(allFramesSeen).sort().join(', '));
T.ok('all 3 urban masonry traditions (sanaa_brick, shibam_qadad, haraz_stone) and 3 village traditions exercised',
 DSMOD.URBAN_TRADITIONS.every(t=>allUrbTrads.has(t))&&DSMOD.VILLAGE_TRADITIONS.every(t=>allVilTrads.has(t)),
 `urb=${Array.from(allUrbTrads).join(',')} vil=${Array.from(allVilTrads).join(',')}`);

/* 2. Locked slots & Catch Caravan Crossing detailMix grafts (zeijani & shumari) */
T.ok('DSMOD locks frame, register, F.roof, and wall_tradition',
 ['frame','register','F.roof','wall_tradition'].every(s=>DSMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(DSMOD.LOCKED));

{
 const graftSlotsHit={},donorPartsHit={},broken=[];
 let orderClean=0;
 for(let i=0;i<2400;i++){
  const reg=i%2===0?'urban':'village';
  const wealth=DSMOD.WEALTHS[i%3];
  const seed=(610013*i+53)>>>0;
  const H=DSMOD.house({register:reg,wealth,seed,id:`ds-mix-${i}`,detailMix:caravanMix});
  const v=DSMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id}: ${v.join('; ')}`);
  for(const sl of Object.keys(H.grafts||{})){
   graftSlotsHit[sl]=(graftSlotsHit[sl]||0)+1;
   const pid=H.grafts[sl];
   donorPartsHit[pid]=(donorPartsHit[pid]||0)+1;
  }
  if(i<400){
   const Hpure=DSMOD.house({register:reg,wealth,seed,id:`ds-mix-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
  }
 }
 console.log(`  catch_caravan_crossing: slots=${JSON.stringify(graftSlotsHit)}; donors=${JSON.stringify(donorPartsHit)}`);
 T.ok('catch_caravan_crossing detailMix validates cleanly across 2,400 mixed records',broken.length===0,broken.join(' | '));
 T.ok('catch_caravan_crossing detailMix exercises all 4 graftSlots and both zeijani & shumari donors order-free',
  ['G.awning','G.door_trim','G.light','G.yard'].every(s=>(graftSlotsHit[s]||0)>100)&&
  (donorPartsHit['zeijani:alecap_felt_canopy']||0)>100&&
  (donorPartsHit['zeijani:stepped_tuff_lintel']||0)>50&&
  (donorPartsHit['shumari:ablaq_voussoir']||0)>50&&
  (donorPartsHit['zeijani:slipper_niche_lamp']||0)>100&&
  (donorPartsHit['zeijani:olla_and_drying_tray']||0)>100&&
  orderClean===400,
  `orderClean=${orderClean}/400`);
}

/* 3. Determinism, JSON round-trip & order-free single-slot edits */
const H1=DSMOD.house({register:'urban',wealth:'rich',seed:77401});
const H2=DSMOD.house({register:'urban',wealth:'rich',seed:77401});
T.ok('DSMOD.house is deterministic in (register, wealth, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hrt=JSON.parse(JSON.stringify(H1));
T.ok('JSON round-trip preserves exact record and passes DSMOD.validate',
 JSON.stringify(Hrt)===JSON.stringify(H1)&&DSMOD.validate(Hrt).length===0);

const Hed=DSMOD.edit(H1,{slot:'drainage',part:'qadad_mizab_chute'});
const diffSlots=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('DSMOD.edit mutates only the target slot without altering sibling slots or source record',
 diffSlots.length<=1&&Hed.slots.drainage==='qadad_mizab_chute'&&DSMOD.validate(Hed).length===0&&JSON.stringify(H1)===JSON.stringify(H2),
 diffSlots.join(','));

/* 4. T.neg fault/fix pairs for architectural & donor invariants */
const badLowUrban=JSON.parse(JSON.stringify(H1));
badLowUrban.frame.totalH=9.4;
T.neg('urban Jabal house below 12.0 m fails register-height-and-storeys',
 h=>DSMOD.validate(h).length===0,badLowUrban,H1);

const Hvil=DSMOD.house({register:'village',wealth:'middle',seed:33219});
const badTallVillage=JSON.parse(JSON.stringify(Hvil));
badTallVillage.frame.totalH=13.5;
T.neg('Dasri village house exceeding 12.8 m fails register-height-and-storeys',
 h=>DSMOD.validate(h).length===0,badTallVillage,Hvil);

const Hqasr=DSMOD.house({register:'village',wealth:'rich',frame:'mini_oasis_qasr',seed:8812});
const badTallQasr=JSON.parse(JSON.stringify(Hqasr));
badTallQasr.frame.totalH=12.75;
T.neg('mini_oasis_qasr exceeding 12.6 m fails register-height-and-storeys',
 h=>DSMOD.validate(h).length===0,badTallQasr,Hqasr);

const badVilQamariya=DSMOD.edit(Hvil,{slot:'window',part:'qamariya_round_arch'});
T.neg('village house with urban stained-glass qamariya window fails register-ornament-restraint',
 h=>DSMOD.validate(h).length===0,badVilQamariya,Hvil);

const badVilMash=DSMOD.edit(Hvil,{slot:'oriel',part:'mashrabiya_single'});
T.neg('village house with urban mashrabiya cooling box fails register-ornament-restraint',
 h=>DSMOD.validate(h).length===0,badVilMash,Hvil);

const badUrbTrad=DSMOD.edit(H1,{slot:'wall_tradition',part:'zabur_earth'});
T.neg('urban house with village zabur_earth tradition fails register-frame-and-tradition-coherence',
 h=>DSMOD.validate(h).length===0,badUrbTrad,H1);

const goodShumariGraft=DSMOD.edit(H1,{graft:'G.door_trim',part:'shumari:ablaq_voussoir'});
const badLockedRoofGraft=DSMOD.edit(H1,{graft:'F.roof',part:'zeijani:alecap_felt_canopy'});
const badLockedTradGraft=DSMOD.edit(H1,{graft:'wall_tradition',part:'shumari:ablaq_voussoir'});
const badForeignDonor=DSMOD.edit(H1,{graft:'G.light',part:'pylon:cage_bulkhead'});
T.neg('grafting locked slot F.roof is rejected',h=>DSMOD.validate(h).length===0,badLockedRoofGraft,goodShumariGraft);
T.neg('grafting locked slot wall_tradition is rejected',h=>DSMOD.validate(h).length===0,badLockedTradGraft,goodShumariGraft);
T.neg('grafting disallowed futuristic donor pylon:cage_bulkhead is rejected',
 h=>DSMOD.validate(h).length===0,badForeignDonor,goodShumariGraft);

/* 5. Sealed dasri_bundle.py --modular 3D execution & dual cliff-lock verification */
const THREE=require(path.join(ROOT,'kits','ancients','three.min.js'));
const modBundleJs=cp.execSync('python "'+path.join(HERE,'dasri_bundle.py')+'" --modular --no-tex --js',{encoding:'utf8',maxBuffer:32*1024*1024});
const ctx={THREE,console,Math,Object,Array,Number,String,Boolean,Set,Map,Float32Array,Float64Array,Uint16Array,Uint32Array,Int32Array,performance:{now:()=>0}};
ctx.globalThis=ctx;
vm.createContext(ctx);
vm.runInContext(modBundleJs,ctx,{filename:'dasri_bundle_modular.js'});

const DASRI=ctx.DASRI;
T.ok('dasri_bundle.py --modular exposes DASRI.MOD and seals all 35 defs (28 static + 7 modular) with 0 errors',
 DASRI&&DASRI.MOD&&Object.keys(DASRI.DEFS).length===35&&DASRI.errors.length===0,
 DASRI?`defs=${Object.keys(DASRI.DEFS).length} errs=${DASRI.errors.length}`:'no DASRI');

const cliffGround=(x,z)=>(z<-4?15:z<4?4.5:0);
const scene=new THREE.Group();
const modDrawn=DASRI.draw({
 records:[
  {id:'m1',key:'ds_mod_jabal_poor',x:0,z:0,ry:0,cliff:true,v:0},
  {id:'m2',key:'ds_mod_jabal_mid',x:18,z:0,ry:0,cliff:true,v:1},
  {id:'m3',key:'ds_mod_jabal_rich',x:38,z:0,ry:0,cliff:true,v:2},
  {id:'m4',key:'ds_mod_vil_poor',x:60,z:0,ry:0,cliff:true,v:0},
  {id:'m5',key:'ds_mod_vil_mid',x:78,z:0,ry:0,cliff:true,v:1},
  {id:'m6',key:'ds_mod_vil_rich',x:98,z:0,ry:0,cliff:true,v:0},
  {id:'m7',key:'ds_mod_caravan_mix',x:120,z:0,ry:0,cliff:false,v:3}
 ]
},{scene,ground:cliffGround,seed:99});

T.ok('DASRI.draw builds all 7 ds_mod_* defs and passes both box and cliff-lock contracts',
 modDrawn.recs.length===7&&modDrawn.tris>8000&&DASRI.errors.length===0&&
 DASRI.check.box(modDrawn.recs,1.0).ok&&
 DASRI.check.cliff(modDrawn.recs.filter(r=>r.ds&&r.ds.cliff)).ok,
 `tris=${modDrawn.tris} box=${JSON.stringify(DASRI.check.box(modDrawn.recs,1.0).bad)} cliff=${JSON.stringify(DASRI.check.cliff(modDrawn.recs.filter(r=>r.ds&&r.ds.cliff)).bad)}`);

T.done();
