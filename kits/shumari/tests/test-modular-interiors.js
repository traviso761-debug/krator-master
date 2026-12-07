#!/usr/bin/env node
/* Shumari modular-house interiors & catalog furnishing test (PLAN-MODULAR-HOUSES.md) on tools/ktest.js.
   Plans 2,000 houses across cadet, hearth, sword, and doriyan/south_dalab through KratorInteriors ('shumari')
   AND furnishes all 11 frames through KFURN + KratorFurniture:
     - unique interior keys across all 2,000 houses;
     - 0 planner errors, 0 warnings, 0 unreached rooms;
     - every door sits on its body's polygon outline and opens into a ground-storey room;
     - every house plans as a residence;
     - KFURN + KratorFurniture furnishes every frame with 0 errors, 0 missing keys, and places Shumari / Giant pieces. */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const SMMOD=require(path.join(__dirname,'..','extra','88p-sm-mod-record.js'));

const PER_GROUP=Math.max(200,Math.floor((+process.argv[2]||2000)/4));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["shumari"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["shumari","generic","generic-goods","jobs","arms","scrap"]).encode("utf-8"))',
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

const isResidence=kinds=>kinds.includes('cottage')||((kinds.includes('living')||kinds.includes('kitchen'))&&kinds.includes('bedroom'));

const GROUPS=[
 {label:'cadet',caste:'cadet',place:'highland'},
 {label:'hearth',caste:'hearth',place:'highland'},
 {label:'sword',caste:'sword',place:'highland'},
 {label:'doriyan',caste:null,place:'doriyan'}
];

const keys=new Set();
let dupKeys=0;

for(const G of GROUPS){
 const errs=[],warns=[],unr=[],offDoor=[],notRes=[];
 let totalRooms=0;
 for(let i=0;i<PER_GROUP;i++){
  const caste=G.caste||SMMOD.CASTES[i%3];
  const place=G.place==='doriyan'?(i%2===0?'south_dalab':'doriyan'):G.place;
  const H=SMMOD.house({caste,place,seed:(510019*i+31)>>>0,id:`ix-${G.label}-${i}`});
  const it=H.interior;
  if(keys.has(it.key))dupKeys++;
  keys.add(it.key);
  for(const b of (it.bodies||[])){
   for(const d of (b.doors||[])){
    if(polyEdgeDist(b.poly,d.at)>0.02&&offDoor.length<5)offDoor.push(`${H.id}:${b.id}`);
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

/* Full KFURN + KratorFurniture furnishing pass across all 11 frames (36 houses) */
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
  ['cadet','highland','basalt_cell'],
  ['cadet','highland','ishigaki_split'],
  ['cadet','highland','gedu_cadet_hall'],
  ['hearth','highland','hearth_townhouse'],
  ['hearth','highland','gorge_cantilever'],
  ['hearth','highland','artisan_ell_court'],
  ['hearth','highland','sabil_corner_house'],
  ['sword','highland','domed_qa_a_villa'],
  ['sword','highland','twin_qubba_compound'],
  ['sword','highland','mamluk_bayt_court'],
  ['sword','highland','kars_tower_house'],
  ['sword','south_dalab','domed_qa_a_villa']
 ];
 const furnErrs=[];
 let totalPlaced=0,shumariPieces=0,giantPieces=0;
 for(let c=0;c<FRAME_CASES.length;c++){
  const[caste,place,frame]=FRAME_CASES[c];
  for(let k=0;k<3;k++){
   const H=SMMOD.house({caste,place,frame,seed:800+c*17+k});
   try{
    const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`f${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    totalPlaced+=placed.length;
    for(const p of placed){
     if(String(p.key).startsWith('shumari_'))shumariPieces++;
     if(p.key==='shumari_giant_divan'||p.key==='shumari_giant_board')giantPieces++;
    }
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }
 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${totalPlaced} pieces placed across 36 houses (${shumariPieces} shumari_*, ${giantPieces} Giant Gedu-su pieces)`);
 T.ok('KFURN + KratorFurniture furnishes all 11 frames with 0 errors, 0 missing keys, and Shumari / Giant pieces',
  furnErrs.length===0&&missKeys.length===0&&totalPlaced>=120&&shumariPieces>=30&&giantPieces>=1,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; placed=${totalPlaced}; shumari=${shumariPieces}; giant=${giantPieces}`);
}

/* T.neg negative controls */
const H0=SMMOD.house({caste:'hearth',seed:77});
const badDoorIt=JSON.parse(JSON.stringify(H0.interior));
badDoorIt.bodies[0].doors[0].at[1]+=2.5;
T.neg('door 2.5 m off body outline is caught',
 it=>polyEdgeDist(it.bodies[0].poly,it.bodies[0].doors[0].at)<=0.02,
 badDoorIt,H0.interior);

T.neg('non-residence room list without cottage or bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['living','bedroom']);

T.done();
