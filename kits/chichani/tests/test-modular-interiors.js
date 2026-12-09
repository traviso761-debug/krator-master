#!/usr/bin/env node
/* Archaic Shim & Chichani Homelands modular-house & plantation interiors test (kits/chichani) on tools/ktest.js.
   Plans 2,400 modular houses across poor, middle, rich, and shim_old_capital PLUS all 3 Shim plantation
   companions (chic-planter-manor, chic-slave-lines, chic-overseer-post) through KratorInteriors ('voth')
   and furnishes all 11 modular frames + 3 plantation landmarks through KFURN + KratorFurniture:
     - unique interior keys across all 2,400 houses;
     - 0 planner errors, 0 warnings, 0 unreached rooms;
     - every door sits on its room's polygon outline (<= 0.02 m);
     - every modular house plans as a residence;
     - KFURN + KratorFurniture furnishes every frame & plantation landmark with 0 errors and 0 missing keys. */
'use strict';
const fs=require('fs'),path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const CHICMOD=require(path.join(KIT_DIR,'src','88p-ch-mod-record.js'));

const PER_GROUP=Math.max(200,Math.floor((+process.argv[2]||2400)/4));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["voth"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["voth","iziz","post-apoc","scrap","generic","generic-goods","jobs","arms"], tex=False, harvested=True).encode("utf-8"))',
   path.join(ROOT,'kits','catalog')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!ixJs||!furnJs){console.error('FAIL: could not bundle KratorInteriors / KratorFurniture');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
(0,eval)(ixJs+';global.KratorInteriors=KratorInteriors;');
(0,eval)(furnJs+';global.KratorFurniture=KratorFurniture;');
global.KFURN=require(path.join(ROOT,'core','furnish','50-core-furnish.js'));
require(path.join(ROOT,'core','furnish','52-core-furnish-draw.js'));

/* Load the 3 plantation interior helper functions directly from src/50-ch-plantation.js */
const plantSrc=fs.readFileSync(path.join(KIT_DIR,'src','50-ch-plantation.js'),'utf8');
const plantIx=(new Function(plantSrc+'\nreturn {manor:chPlanterManorIx,slave:chSlaveLinesIx,overseer:chOverseerPostIx};'))();

const IX=global.KratorInteriors,S=IX.sets;

function polyEdgeDist(poly,pt){
 let best=Infinity;
 for(let i=0;i<poly.length;i++){
  const a=poly[i],b=poly[(i+1)%poly.length];
  const dx=b[0]-a[0],dz=b[1]-a[1],L2=dx*dx+dz*dz||1e-9;
  const t=Math.max(0,Math.min(1,((pt[0]-a[0])*dx+(pt[1]-a[1])*dz)/L2));
  const d=Math.hypot(pt[0]-(a[0]+dx*t),pt[1]-(a[1]+dz*t));
  if(d<best)best=d;
 }
 return best;
}

const isResidence=kinds=>kinds.includes('cottage')||kinds.includes('dormitory')
 ||((kinds.includes('living')||kinds.includes('voth_throne_hall')||kinds.includes('voth_kitchen'))&&kinds.includes('bedroom'));

const GROUPS=[
 {label:'poor',wealth:'poor',moss:0.45,mix:null},
 {label:'middle',wealth:'middle',moss:0.45,mix:null},
 {label:'rich',wealth:'rich',moss:0.45,mix:null},
 {label:'shim_old_capital',wealth:null,moss:0.80,mix:KMODHOUSE.PRESET_POLICIES.shim_old_capital.detailMix}
];

const keys=new Set();
let dupKeys=0;

for(const G of GROUPS){
 const errs=[],warns=[],unr=[],offDoor=[],notRes=[];
 let totalRooms=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=G.wealth||CHICMOD.WEALTHS[i%3];
  const H=CHICMOD.house({wealth,moss:G.moss,detailMix:G.mix,seed:(610019*i+37)>>>0,id:`ix-${G.label}-${i}`});
  const it=H.interior;
  if(keys.has(it.key))dupKeys++;
  keys.add(it.key);
  for(const r of (it.rooms||[])){
   for(const d of (r.doors||[])){
    if(polyEdgeDist(r.poly,d.at)>0.02&&offDoor.length<5)offDoor.push(`${H.id}:${r.id}`);
   }
  }
  let inst;
  try{
   inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'});
  }catch(e){
   if(errs.length<5)errs.push(`${H.id} (${H.frame.kind}): ${e.message}`);
   continue;
  }
  totalRooms+=inst.rooms.length;
  for(const B of inst.buildings){
   const R=B.report||{};
   if((R.warnings||[]).length&&warns.length<5)warns.push(`${H.id} (${H.frame.kind}): ${R.warnings[0].msg||R.warnings[0]}`);
   if((R.unreached||[]).length&&unr.length<5)unr.push(`${H.id} (${H.frame.kind}): ${R.unreached.join(',')}`);
  }
  const kinds=inst.rooms.map(r=>r.kind);
  if(!isResidence(kinds)&&notRes.length<5)notRes.push(`${H.id} (${H.frame.kind}): ${kinds.join(',')}`);
 }
 console.log(`  ${G.label}: ${PER_GROUP} houses planned -> ${totalRooms} rooms`);
 T.ok(`${G.label}: all ${PER_GROUP} interiors plan with 0 errors, 0 warnings, 0 unreached rooms, outline doors & residence`,
  !errs.length&&!warns.length&&!unr.length&&!offDoor.length&&!notRes.length,
  [errs[0],warns[0],unr[0],offDoor[0],notRes[0]].filter(Boolean).join(' | '));
}

T.ok(`every house interior key is unique across ${PER_GROUP*4} houses`,dupKeys===0,dupKeys);

/* Verify all 3 Shim plantation interior specs plan with 0 errors, 0 warnings, 0 unreached rooms & outline doors */
{
 const plantSpecs=[plantIx.manor('t0'),plantIx.slave('t0'),plantIx.overseer('t0')];
 const pErrs=[];
 for(const it of plantSpecs){
  for(const r of (it.rooms||[])){
   for(const d of (r.doors||[])){
    if(polyEdgeDist(r.poly,d.at)>0.02)pErrs.push(`${it.key}:${r.id} offDoor`);
   }
  }
  try{
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'pl.'});
   for(const B of inst.buildings){
    const R=B.report||{};
    if((R.warnings||[]).length)pErrs.push(`${it.key} warn: ${R.warnings[0].msg||R.warnings[0]}`);
    if((R.unreached||[]).length)pErrs.push(`${it.key} unreached: ${R.unreached.join(',')}`);
   }
  }catch(e){
   pErrs.push(`${it.key}: ${e.message}`);
  }
 }
 T.ok('all 3 Shim plantation landmarks plan with 0 errors, 0 warnings, and 0 unreached rooms',
  pErrs.length===0,pErrs.join(' | '));
}

/* Full KFURN + KratorFurniture furnishing pass across all 11 modular frames + 3 plantation landmarks */
{
 const R=global.KFURN.create({
  catalog:global.KFURN.catalogOf(global.KratorFurniture),
  interiors:IX,
  on:true,
  interiorsOn:true,
  walk:null,
  seed:(o,ctx)=>ctx.seed,
  draw:()=>({})
 });
 global.KFURN.useBatch(R,global.KratorFurniture,IX,{indexed:true});

 const FRAME_CASES=[
  ['poor','horned_pile_hut'],
  ['poor','battered_fret_cottage'],
  ['poor','moss_basalt_cell'],
  ['middle','tapered_drum_court'],
  ['middle','kund_courtyard_house'],
  ['middle','ribbed_vault_hall'],
  ['middle','keyhole_rowhouse'],
  ['rich','nymphaeum_oculus_manor'],
  ['rich','mandapa_oculus_compound'],
  ['rich','rekha_clan_sanctuary'],
  ['rich','lotus_terrace_villa']
 ];
 const furnErrs=[];
 let totalPlaced=0,vothPieces=0;
 for(let c=0;c<FRAME_CASES.length;c++){
  const[wealth,frame]=FRAME_CASES[c];
  for(let k=0;k<3;k++){
   const H=CHICMOD.house({wealth,frame,seed:800+c*17+k});
   try{
    const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`f${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    totalPlaced+=placed.length;
    for(const p of placed){
     if(String(p.key).startsWith('voth_'))vothPieces++;
    }
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }
 for(const [pi,it] of [plantIx.manor('f0'),plantIx.slave('f0'),plantIx.overseer('f0')].entries()){
  try{
   const fi=R.interior(it,0,0,0,R.adapter,{baseY:0,prefix:`pl${pi}.`,seed:8811+pi});
   const plans=fi&&fi.result&&fi.result.plans||{};
   const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
   totalPlaced+=placed.length;
   for(const p of placed){
    if(String(p.key).startsWith('voth_'))vothPieces++;
   }
  }catch(e){
   furnErrs.push(`${it.key}: ${e.message}`);
  }
 }
 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${totalPlaced} pieces placed across 36 buildings (${vothPieces} voth_* pieces)`);
 T.ok('KFURN + KratorFurniture furnishes all 11 frames + 3 plantation landmarks with 0 errors, 0 missing keys, and Voth pieces',
  furnErrs.length===0&&missKeys.length===0&&totalPlaced>=120&&vothPieces>=30,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; placed=${totalPlaced}; voth=${vothPieces}`);
}

/* T.neg negative controls */
const H0=CHICMOD.house({wealth:'middle',seed:77});
const badDoorIt=JSON.parse(JSON.stringify(H0.interior));
badDoorIt.rooms[0].doors[0].at[1]+=2.5;
T.neg('door 2.5 m off room polygon outline is caught',
 it=>polyEdgeDist(it.rooms[0].poly,it.rooms[0].doors[0].at)<=0.02,
 badDoorIt,H0.interior);

T.neg('non-residence room list without cottage, dormitory, or bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['living','bedroom']);

T.done();
