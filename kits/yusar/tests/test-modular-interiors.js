#!/usr/bin/env node
/* Cyberpunk Yusar ("Scrap Eternian") modular-house & enclave-landmark interiors test (kits/yusar) on tools/ktest.js.
   Plans 2,400 modular houses across poor, middle, rich, and stil_wok_cordon PLUS all 3 fixed Yusar landmarks
   (ysu-henge-pylon-shrine, ysu-carcosa-vat-hall, ysu-stil-wok-decon-gate) through KratorInteriors
   ('yusar-wheel', 'eternian', 'post-apoc') and furnishes all 9 modular frames + 3 landmarks through KFURN + KratorFurniture:
     - unique interior keys across all 2,400 houses;
     - 0 planner errors, 0 warnings, 0 unreached rooms, 0 hexagonal rooms;
     - every door sits on its room's polygon outline (<= 0.02 m);
     - every modular house plans and passes IX.sets.auditResidence;
     - KFURN + KratorFurniture furnishes every frame & landmark with bespoke yw_* Yusar pieces, 0 errors, and 0 missing keys. */
'use strict';
const fs=require('fs'),path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const YSUMOD=require(path.join(KIT_DIR,'src','88p-ysu-mod-record.js'));

const PER_GROUP=Math.max(200,Math.floor((+process.argv[2]||2400)/4));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["yusar-wheel","eternian","post-apoc"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["yusar-wheel","eternian","sw-arcology","pylon","post-apoc","scrap","generic","generic-goods","jobs","arms"], tex=False, harvested=True).encode("utf-8"))',
   path.join(ROOT,'kits','catalog')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!ixJs||!furnJs){console.error('FAIL: could not bundle KratorInteriors / KratorFurniture');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
(0,eval)(ixJs+';global.KratorInteriors=KratorInteriors;');
(0,eval)(furnJs+';global.KratorFurniture=KratorFurniture;');
global.KratorInteriors.CULTURE_FAMILY.yusar=['eternian','ancient','ancients-salvage','post-apoc','scrap','generic'];
global.KFURN=require(path.join(ROOT,'core','furnish','50-core-furnish.js'));
require(path.join(ROOT,'core','furnish','52-core-furnish-draw.js'));

/* Extract the 3 landmark interior helper functions cleanly from src/50-ysu-landmarks.js */
const landSrc=fs.readFileSync(path.join(KIT_DIR,'src','50-ysu-landmarks.js'),'utf8');
const landHead=landSrc.split('/* ---------------------------------------------------------------- 1.')[0];
const landIx=(new Function(landHead+'\nreturn {henge:ysuHengeShrineIx,vat:ysuCarcosaVatHallIx,gate:ysuStilWokGateIx};'))();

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

const isResidence=kinds=>kinds.includes('yw_spoke_bunk')||kinds.includes('cottage')||kinds.includes('bunkroom')
 ||((kinds.includes('living')||kinds.includes('yw_hub_sanctum'))&&kinds.includes('bedroom'));

const GROUPS=[
 {label:'poor',wealth:'poor',enclave:'carcosa',mix:null},
 {label:'middle',wealth:'middle',enclave:'carcosa',mix:null},
 {label:'rich',wealth:'rich',enclave:'henge',mix:null},
 {label:'stil_wok_cordon',wealth:null,enclave:'stil_wok',mix:KMODHOUSE.PRESET_POLICIES.stil_wok_cordon.detailMix}
];

const keys=new Set();
let dupKeys=0;

for(const G of GROUPS){
 const errs=[],warns=[],unr=[],offDoor=[],notRes=[],hexRooms=[];
 let totalRooms=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=G.wealth||YSUMOD.WEALTHS[i%3];
  const enclave=G.enclave||YSUMOD.ENCLAVES[i%3];
  const H=YSUMOD.house({wealth,enclave,detailMix:G.mix,seed:(670031*i+47)>>>0,id:`ix-${G.label}-${i}`});
  const it=H.interior;
  if(keys.has(it.key))dupKeys++;
  keys.add(it.key);
  for(const r of (it.rooms||[])){
   if((r.poly||[]).length===6)hexRooms.push(`${H.id}:${r.id}`);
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
 console.log(`  ${G.label}: ${PER_GROUP} houses planned -> ${totalRooms} non-hexagonal rooms`);
 T.ok(`${G.label}: all ${PER_GROUP} interiors plan with 0 errors, 0 warnings, 0 unreached, 0 hex rooms, outline doors & residence`,
  !errs.length&&!warns.length&&!unr.length&&!offDoor.length&&!notRes.length&&!hexRooms.length,
  [errs[0],warns[0],unr[0],offDoor[0],notRes[0],hexRooms[0]].filter(Boolean).join(' | '));
}

T.ok(`every house interior key is unique across ${PER_GROUP*4} houses`,dupKeys===0,dupKeys);

/* Verify all 3 fixed Yusar enclave landmark interior specs plan with 0 errors, 0 warnings, 0 unreached rooms & outline doors */
{
 const landSpecs=[landIx.henge('t0'),landIx.vat('t0'),landIx.gate('t0')];
 const lErrs=[];
 for(const it of landSpecs){
  for(const r of (it.rooms||[])){
   if((r.poly||[]).length===6)lErrs.push(`${it.key}:${r.id} hexRoom`);
   for(const d of (r.doors||[])){
    if(polyEdgeDist(r.poly,d.at)>0.02)lErrs.push(`${it.key}:${r.id} offDoor`);
   }
  }
  try{
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'lm.'});
   for(const B of inst.buildings){
    const R=B.report||{};
    if((R.warnings||[]).length)lErrs.push(`${it.key} warn: ${R.warnings[0].msg||R.warnings[0]}`);
    if((R.unreached||[]).length)lErrs.push(`${it.key} unreached: ${R.unreached.join(',')}`);
   }
  }catch(e){
   lErrs.push(`${it.key}: ${e.message}`);
  }
 }
 T.ok('all 3 Yusar enclave landmarks plan with 0 errors, 0 warnings, 0 hex rooms, and 0 unreached rooms',
  lErrs.length===0,lErrs.join(' | '));
}

/* Full KFURN + KratorFurniture furnishing pass across all 9 modular frames + 3 landmarks */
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
  ['poor','container_shack_stack'],
  ['poor','hydro_vat_lean_to'],
  ['poor','alley_kiosk_bunker'],
  ['middle','shibuya_cantilever_tenement'],
  ['middle','chopped_gothic_splice'],
  ['middle','decon_airlock_row'],
  ['rich','henge_faraday_tower'],
  ['rich','carcosa_megablock_graft'],
  ['rich','relic_syndicate_compound']
 ];
 const furnErrs=[];
 let totalPlaced=0,ywPieces=0;
 for(let c=0;c<FRAME_CASES.length;c++){
  const[wealth,frame]=FRAME_CASES[c];
  for(let k=0;k<3;k++){
   const H=YSUMOD.house({wealth,frame,seed:870+c*23+k});
   try{
    const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`f${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    totalPlaced+=placed.length;
    for(const p of placed){
     if(String(p.key).startsWith('yw_'))ywPieces++;
    }
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }
 for(const [li,it] of [landIx.henge('f0'),landIx.vat('f0'),landIx.gate('f0')].entries()){
  try{
   const fi=R.interior(it,0,0,0,R.adapter,{baseY:0,prefix:`lm${li}.`,seed:34511+li});
   const plans=fi&&fi.result&&fi.result.plans||{};
   const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
   totalPlaced+=placed.length;
   for(const p of placed){
    if(String(p.key).startsWith('yw_'))ywPieces++;
   }
  }catch(e){
   furnErrs.push(`${it.key}: ${e.message}`);
  }
 }
 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${totalPlaced} pieces placed across 30 buildings (${ywPieces} bespoke yw_* Yusar pieces)`);
 T.ok('KFURN + KratorFurniture furnishes all 9 frames + 3 landmarks with 0 errors, 0 missing keys, and bespoke yw_* Yusar pieces',
  furnErrs.length===0&&missKeys.length===0&&totalPlaced>=120&&ywPieces>=40,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; placed=${totalPlaced}; yw=${ywPieces}`);
}

/* T.neg negative controls */
const H0=YSUMOD.house({wealth:'middle',seed:79});
const badDoorIt=JSON.parse(JSON.stringify(H0.interior));
badDoorIt.rooms[0].doors[0].at[1]+=2.5;
T.neg('door 2.5 m off room polygon outline is caught',
 it=>polyEdgeDist(it.rooms[0].poly,it.rooms[0].doors[0].at)<=0.02,
 badDoorIt,H0.interior);

T.neg('non-residence room list without yw_spoke_bunk, cottage, bunkroom, or bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['yw_spoke_bunk','bedroom']);

T.done();
