#!/usr/bin/env node
/* Ring Sea Pirate Settlements modular-house & landmark interiors test (kits/ringsea-pirates) on tools/ktest.js.
   Plans 2,400 modular houses across poor, middle, rich, and noahs_regret_beach PLUS all 4 fixed pirate landmarks
   (pir-grog-tavern, pir-careening-slip, pir-smuggler-vault, pir-wrecker-beacon) through KratorInteriors
   ('noahs-regret', 'islanders', 'marr') and furnishes all 12 modular frames + 4 landmarks through KFURN + KratorFurniture:
     - unique interior keys across all 2,400 houses;
     - 0 planner errors, 0 warnings, 0 unreached rooms;
     - every door sits on its room's polygon outline (<= 0.02 m);
     - every modular house plans as a residence;
     - KFURN + KratorFurniture furnishes every frame & landmark with bespoke pirates_* pieces, 0 errors, and 0 missing keys. */
'use strict';
const fs=require('fs'),path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const PIRMOD=require(path.join(KIT_DIR,'src','88p-pr-mod-record.js'));

const PER_GROUP=Math.max(200,Math.floor((+process.argv[2]||2400)/4));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["noahs-regret","hookfleet","islanders","marr"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["pirates","hookfleet","islander","hykkousoi","iziz","post-apoc","scrap","generic","generic-goods","jobs","arms"], tex=False, harvested=True).encode("utf-8"))',
   path.join(ROOT,'kits','catalog')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!ixJs||!furnJs){console.error('FAIL: could not bundle KratorInteriors / KratorFurniture');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
(0,eval)(ixJs+';global.KratorInteriors=KratorInteriors;');
(0,eval)(furnJs+';global.KratorFurniture=KratorFurniture;');
global.KratorInteriors.CULTURE_FAMILY.pirates=['hykkousoi','iziz','islander','post-apoc','scrap','generic'];
global.KratorInteriors.CULTURE_FAMILY.hookfleet=['islander','iziz','post-apoc','generic','scrap'];
global.KFURN=require(path.join(ROOT,'core','furnish','50-core-furnish.js'));
require(path.join(ROOT,'core','furnish','52-core-furnish-draw.js'));

/* Extract the 4 landmark interior helper functions cleanly from src/50-pr-landmarks.js */
const landSrc=fs.readFileSync(path.join(KIT_DIR,'src','50-pr-landmarks.js'),'utf8');
const landHead=landSrc.split('/* ---------------------------------------------------------------- 1.')[0];
const landIx=(new Function(landHead+'\nreturn {tavern:prGrogTavernIx,slip:prCareeningSlipIx,vault:prSmugglerVaultIx,beacon:prWreckerBeaconIx};'))();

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

const isResidence=kinds=>kinds.includes('cottage')||kinds.includes('bunkroom')||kinds.includes('crew')
 ||kinds.includes('hf_factor_home')||kinds.includes('hf_salvage_barracks')
 ||((kinds.includes('living')||kinds.includes('mess')||kinds.includes('pir_captain_cabin')||kinds.includes('hf_prize_court')||kinds.includes('hf_chart_house'))&&kinds.includes('bedroom'));

const GROUPS=[
 {label:'poor',wealth:'poor',motif:'balanced',mix:null},
 {label:'middle',wealth:'middle',motif:'balanced',mix:null},
 {label:'rich',wealth:'rich',motif:'balanced',mix:null},
 {label:'noahs_regret_beach',wealth:null,motif:'balanced',mix:KMODHOUSE.PRESET_POLICIES.noahs_regret_beach.detailMix},
 {label:'hookfleet_truce',wealth:null,motif:'hookfleet',mix:null}
];

const keys=new Set();
let dupKeys=0;

for(const G of GROUPS){
 const errs=[],warns=[],unr=[],offDoor=[],notRes=[];
 let totalRooms=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=G.wealth||PIRMOD.WEALTHS[i%3];
  const motif=G.motif==='hookfleet'?'hookfleet':PIRMOD.MOTIFS[i%4];
  const H=PIRMOD.house({wealth,motif,detailMix:G.mix,seed:(630017*i+41)>>>0,id:`ix-${G.label}-${i}`});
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

/* Verify all 4 fixed pirate landmark interior specs plan with 0 errors, 0 warnings, 0 unreached rooms & outline doors */
{
 const landSpecs=[landIx.tavern('t0'),landIx.slip('t0'),landIx.vault('t0'),landIx.beacon('t0')];
 const lErrs=[];
 for(const it of landSpecs){
  for(const r of (it.rooms||[])){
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
 T.ok('all 4 Ring Sea Pirate landmarks plan with 0 errors, 0 warnings, and 0 unreached rooms',
  lErrs.length===0,lErrs.join(' | '));
}

/* Full KFURN + KratorFurniture furnishing pass across all 12 modular frames + 4 landmarks */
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
  ['poor','upturned_skiff_hovel'],
  ['poor','outrigger_pile_shack'],
  ['poor','barnacle_shell_lean_to'],
  ['poor','barrel_tarp_berth'],
  ['middle','sawn_stern_shophouse'],
  ['middle','marr_arcade_bodega'],
  ['middle','hyk_rib_conch_house'],
  ['middle','lanong_prow_longhouse'],
  ['rich','catamaran_prow_hall'],
  ['rich','galleon_poop_manor'],
  ['rich','tri_fleet_syndicate_villa'],
  ['rich','boiling_bay_wrecker_keep']
 ];
 const furnErrs=[];
 let totalPlaced=0,pirPieces=0;
 for(let c=0;c<FRAME_CASES.length;c++){
  const[wealth,frame]=FRAME_CASES[c];
  for(let k=0;k<3;k++){
   const H=PIRMOD.house({wealth,frame,seed:850+c*19+k});
   try{
    const fi=R.interior(H.interior,0,0,0,R.adapter,{baseY:0,prefix:`f${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    totalPlaced+=placed.length;
    for(const p of placed){
     if(String(p.key).startsWith('pirates_'))pirPieces++;
    }
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }
 for(const [li,it] of [landIx.tavern('f0'),landIx.slip('f0'),landIx.vault('f0'),landIx.beacon('f0')].entries()){
  try{
   const fi=R.interior(it,0,0,0,R.adapter,{baseY:0,prefix:`lm${li}.`,seed:38011+li});
   const plans=fi&&fi.result&&fi.result.plans||{};
   const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
   totalPlaced+=placed.length;
   for(const p of placed){
    if(String(p.key).startsWith('pirates_'))pirPieces++;
   }
  }catch(e){
   furnErrs.push(`${it.key}: ${e.message}`);
  }
 }
 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${totalPlaced} pieces placed across 40 buildings (${pirPieces} pirates_* pieces)`);
 T.ok('KFURN + KratorFurniture furnishes all 12 frames + 4 landmarks with 0 errors, 0 missing keys, and bespoke pirates_* pieces',
  furnErrs.length===0&&missKeys.length===0&&totalPlaced>=140&&pirPieces>=40,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; placed=${totalPlaced}; pirates=${pirPieces}`);
}

/* T.neg negative controls */
const H0=PIRMOD.house({wealth:'middle',seed:77});
const badDoorIt=JSON.parse(JSON.stringify(H0.interior));
badDoorIt.rooms[0].doors[0].at[1]+=2.5;
T.neg('door 2.5 m off room polygon outline is caught',
 it=>polyEdgeDist(it.rooms[0].poly,it.rooms[0].doors[0].at)<=0.02,
 badDoorIt,H0.interior);

T.neg('non-residence room list without cottage, bunkroom, crew, or bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['living','bedroom']);

T.done();
