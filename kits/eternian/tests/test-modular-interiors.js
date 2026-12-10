#!/usr/bin/env node
/* Eternian modular-architecture interiors & catalog furnishing test (ETMOD) on tools/ktest.js.
   Plans 2,500 houses across all 5 regional modes (core, farport_upper, farport_low, yusar_border, exiles)
   through KratorInteriors ('eternian') AND furnishes all 16 frames + Exiles through KFURN + KratorFurniture:
     1. Unique interior keys across all 2,500 houses;
     2. 0 planner errors, 0 warnings, 0 unreached rooms;
     3. Every door sits on its body's polygon outline (<= 0.02 m) and every house plans as a valid residence;
     4. KFURN + KratorFurniture furnishes every frame with 0 errors and 0 missing catalog keys;
     5. Unpainted Eternian Exiles ('exiles') interiors place 0 forbidden ancestor/mask/visor/State furniture keys;
     6. T.neg negative controls for off-outline doors and non-residence room programs. */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const ETMOD=require(path.join(__dirname,'..','extra','88p-et-mod-record.js'));

const PER_GROUP=Math.max(250,Math.floor((+process.argv[2]||2500)/5));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["eternian"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["eternian","generic","generic-goods","jobs","scrap","arms"]).encode("utf-8"))',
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
 {label:'core',region:'core'},
 {label:'farport_upper',region:'farport_upper'},
 {label:'farport_low',region:'farport_low'},
 {label:'yusar_border',region:'yusar_border'},
 {label:'exiles',region:'exiles'}
];

const keys=new Set();
let dupKeys=0;

for(const G of GROUPS){
 const errs=[],warns=[],unr=[],offDoor=[],notRes=[];
 let totalRooms=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=G.region==='farport_low'?(i%2===0?'poor':'middle'):ETMOD.WEALTHS[i%3];
  const H=ETMOD.house({wealth,region:G.region,seed:(510019*i+G.label.charCodeAt(0)*23+31)>>>0,id:`ix-${G.label}-${i}`});
  const it=H.interior;
  if(keys.has(it.key))dupKeys++;
  keys.add(it.key);
  for(const b of (it.bodies||[])){
   for(const d of (b.doors||[])){
    if(polyEdgeDist(b.poly,d.at)>0.02&&offDoor.length<5){
     offDoor.push(`${H.id}(${H.frame.kind}):${b.id} dist=${polyEdgeDist(b.poly,d.at).toFixed(3)}`);
    }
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

T.ok(`every house interior key is unique across ${PER_GROUP*GROUPS.length} houses`,dupKeys===0,dupKeys);

/* Full KFURN + KratorFurniture furnishing pass across all 16 frames + Exiles orthodoxy audit */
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
  ['poor','core','hex_silt_cell'],
  ['poor','core','elongated_hex_row'],
  ['poor','core','canal_infill_shophouse'],
  ['poor','farport_low','knockdown_hex_crib'],
  ['middle','farport_low','knockdown_canal_shed'],
  ['middle','core','hex_lantern_house'],
  ['middle','core','twin_hex_siheyuan'],
  ['middle','core','deco_buttress_hex'],
  ['middle','core','canal_arcade_infill'],
  ['middle','farport_upper','farport_qilou_hex'],
  ['middle','yusar_border','quarantine_bastion_hex'],
  ['rich','core','double_eave_hex_palace'],
  ['rich','core','gothic_organ_hex_tower'],
  ['rich','core','tri_hex_mandarin_villa'],
  ['rich','core','ogee_scale_sanctuary'],
  ['rich','core','canal_guild_infill_hall']
 ];
 const furnErrs=[];
 let totalPlaced=0,eternianPieces=0;
 for(let c=0;c<FRAME_CASES.length;c++){
  const[wealth,region,frame]=FRAME_CASES[c];
  for(let k=0;k<3;k++){
   const H=ETMOD.house({wealth,region,frame,seed:900+c*19+k});
   try{
    const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`f${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    totalPlaced+=placed.length;
    for(const p of placed){
     if(String(p.key).indexOf('eternian_')===0)eternianPieces++;
    }
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }

 /* Also furnish 60 Unpainted Exile houses across poor/middle/rich and assert 0 forbidden ancestor/mask/visor pieces */
 const exileFurnLeaks=[];
 let exilePlaced=0;
 for(let k=0;k<60;k++){
  const wealth=ETMOD.WEALTHS[k%3];
  const H=ETMOD.house({wealth,region:'exiles',seed:4400+k});
  try{
   const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`ex_${k}.`,seed:H.seed});
   const plans=fi&&fi.result&&fi.result.plans||{};
   const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
   exilePlaced+=placed.length;
   for(const p of placed){
    if(ETMOD.FORBIDDEN_EXILE_FURN.indexOf(p.key)>=0&&exileFurnLeaks.length<5){
     exileFurnLeaks.push(`${H.id}(${wealth},${H.frame.kind}): ${p.key}`);
    }
   }
  }catch(e){
   furnErrs.push(`exile#${k}: ${e.message}`);
  }
 }

 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${totalPlaced} pieces across 48 state houses (${eternianPieces} eternian_*), ${exilePlaced} pieces across 60 Exile houses`);
 T.ok('KFURN + KratorFurniture furnishes all 16 frames with 0 errors, 0 missing catalog keys, and Eternian pieces',
  furnErrs.length===0&&missKeys.length===0&&totalPlaced>=160&&eternianPieces>=40,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; placed=${totalPlaced}; eternian=${eternianPieces}`);
 T.ok('KFURN furnishes 60 Unpainted Exile interiors with 0 forbidden ancestor/mask/visor/State pieces',
  exileFurnLeaks.length===0&&exilePlaced>=150,
  exileFurnLeaks.join(' | ')||`exilePlaced=${exilePlaced}`);
}

/* T.neg negative controls */
const H0=ETMOD.house({wealth:'middle',region:'core',seed:77});
const badDoorIt=JSON.parse(JSON.stringify(H0.interior));
badDoorIt.bodies[0].doors[0].at[1]+=2.5;
T.neg('door 2.5 m off hexagonal body outline is caught',
 it=>polyEdgeDist(it.bodies[0].poly,it.bodies[0].doors[0].at)<=0.02,
 badDoorIt,H0.interior);

T.neg('non-residence room list without cottage or bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['living','bedroom']);

T.done();
