#!/usr/bin/env node
/* Zeijani modular buildings & procedural catacombs interiors, KCAVERN meshing & KratorFurniture test on tools/ktest.js.
   Verifies:
     1. KCAVERN meshing + KWALK registration across carved ZJMOD dwellings (poor, middle, rich tuff & red-oxide basalt)
        AND all 4 ZJCATA catacomb topologies (0 skyLeaks, 0 thin-rock violations < 0.8 m, 0 passage join gaps,
        and 100% route walkability from [0, 3] into every room/ossuary/Keeper cell and back out!);
     2. KratorInteriors ('zeijani') planning across 2,000 ZJMOD houses + 600 ZJCATA catacombs (unique keys, 0 errors,
        0 warnings, 0 unreached rooms, doors on outlines, residence satisfaction on dwellings, funerary programs on catacombs);
     3. KFURN + KratorFurniture furnishing across all 13 ZJMOD frames & all 4 ZJCATA topologies (0 errors, 0 missing keys,
        Zeijani household pieces & Zeijani tomb/ossuary/mummy/funerary_lamp pieces placed);
     4. T.neg negative controls for KCAVERN skyLeaks, KCAVERN thin rock, KWALK joins, outline doors, and residence rules. */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
require(path.join(ROOT,'core','walk','20-core-walk.js'));
global.KWALK=globalThis.KWALK;
require(path.join(ROOT,'core','terrain','39-core-cavern.js'));
global.KCAVERN=globalThis.KCAVERN;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));

const ZJMOD=require(path.join(__dirname,'..','extra','88p-zj-mod-record.js'));
const ZJCATA=require(path.join(__dirname,'..','extra','88s-zj-catacomb-record.js'));

let ixJs=null,furnJs=null;
for(const py of ['python','python3']){
 try{
  ixJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["zeijani"]).encode("utf-8"))',
   path.join(ROOT,'kits','interiors')
  ],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  furnJs=cp.execFileSync(py,[
   '-c',
   'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["zeijani","nomad","generic","generic-goods","arms"]).encode("utf-8"))',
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

/* Mirror 40-zj-cave.js cvFromItem + cvGroundWalk + 91-probe.js PB.thin / PB.joins / PB.route in pure Node */
function buildCavernForItem(item,o){
 const opt=o||{};
 const W=KWALK.create();
 const C=KCAVERN.create({ground:()=>0,cell:.5,chunk:16,seed:7001,walk:W,minRock:.8});
 const fin=opt.finish||'hewn',rock0=opt.rock||'tuff',site='site';
 const PH={mass:0,trench:0,monolith:1};
 const list=(item.voids||[]).map((v,i)=>({v,i,ph:v.phase!==undefined?v.phase:(PH[v.kind]!==undefined?PH[v.kind]:3)}));
 const doVoid=v=>{
  const k=v.kind,q=JSON.parse(JSON.stringify(v));
  delete q.kind;delete q.phase;
  q.id=site+'.'+q.id;q.owner=site;
  if(q.joins)q.joins=q.joins.map(j=>site+'.'+j);
  if(!q.finish&&k!=='tube'&&k!=='hall')q.finish=fin;
  if(k==='door'){C.opening({id:q.id,kind:'door',c:q.c,y:q.y||0,r:q.r||1.4,h:q.h});}
  else if(k==='well'){C.opening({id:q.id,kind:'well',c:q.c,r:q.r,rim:q.rim});}
  else C[k](q);
 };
 list.filter(e=>e.ph<2).sort((a,b)=>a.ph-b.ph||a.i-b.i).forEach(e=>doVoid(e.v));
 for(const r of (item.rooms||[])){
  if(!(r.carved===true||(item.carved&&r.carved!==false)))continue;
  C.room({
   id:site+'.'+r.id,owner:site,poly:r.poly,y:r.y||0,h:r.h||2.6,
   ceil:r.ceil||'flat',rise:r.rise||0,r:r.round||0,
   finish:r.finish||fin,rock:r.rock||rock0,
   joins:r.joins?r.joins.map(j=>site+'.'+j):undefined
  });
  for(const f of (r.fixtures||[])){
   if(f.kind==='ladder'||f.kind==='sipapu'||f.kind==='stair')continue;
   const hw=f.w/2,hd=f.d/2,q=Math.abs(Math.round((f.ry||0)/(Math.PI/2)))%2===1;
   const ex=q?hd:hw,ez=q?hw:hd;
   C.fixture({id:site+'.'+r.id+'.'+(f.id||f.kind),owner:site,tag:'carved:'+f.kind,
    box:[f.x-ex,f.x+ex,f.z-ez,f.z+ez,r.y||0,(r.y||0)+(f.h||.5)]});
  }
 }
 list.filter(e=>e.ph>=2).sort((a,b)=>a.ph-b.ph||a.i-b.i).forEach(e=>doVoid(e.v));
 C.build();

 /* Sheet ground walk outside every mass block (matching 40-zj-cave.js cvGroundWalk) */
 const M=C.prims.filter(P=>P.kind==='mass').map(P=>{
  const xs=P.poly.map(p=>p[0]),zs=P.poly.map(p=>p[1]);
  return[Math.min(...xs)-.3,Math.max(...xs)+.3,Math.min(...zs)-.3,Math.max(...zs)+.3];
 });
 let rects=[[-80,80,-80,80]];
 for(const m of M){
  const out=[];
  for(const r of rects){
   if(m[0]>=r[1]||m[1]<=r[0]||m[2]>=r[3]||m[3]<=r[2]){out.push(r);continue;}
   if(r[0]<m[0])out.push([r[0],m[0],r[2],r[3]]);
   if(m[1]<r[1])out.push([m[1],r[1],r[2],r[3]]);
   const a=Math.max(r[0],m[0]),b=Math.min(r[1],m[1]);
   if(r[2]<m[2])out.push([a,b,r[2],m[2]]);
   if(m[3]<r[3])out.push([a,b,m[3],r[3]]);
  }
  rects=out;
 }
 rects.forEach((r,i)=>W.floor({rect:r,y:0,name:'ground#'+i,tag:'ground'}));
 return{C,W};
}

function checkThin(C){
 const out=[];
 C.prims.forEach(P=>{
  if(P.kind==='mass'||P.kind==='monolith')return;
  const r=C.roof(P.id);
  if(r<C.minRock)out.push(P.id+'/air '+r.toFixed(2));
 });
 return out;
}

function checkJoins(W){
 const bad=[];
 for(const f of W.floors){
  if(f.kind!=='strip'||!/^(cavern|built):stair/.test(f.tag))continue;
  const dx=f.b[0]-f.a[0],dz=f.b[1]-f.a[1],L=Math.hypot(dx,dz);
  if(L<.05)continue;
  const ux=dx/L,uz=dz/L;
  for(const[e,sg]of[[f.a,-1],[f.b,1]]){
   let hit=false;
   for(let s=0;s<=.4+1e-9&&!hit;s+=.1){
    const x=e[0]+ux*sg*s,z=e[1]+uz*sg*s;
    hit=W.floorsAt(x,z).some(q=>q[1]!==f&&Math.abs(q[0]-e[2])<=.6);
   }
   if(!hit)bad.push(f.name+(sg<0?' (start)':' (end)'));
  }
 }
 return bad;
}

function walkRoute(W,start,way){
 const R={x:start[0],z:start[1],feet:start[2]||0},log=[];
 const tryTo=(nx,nz)=>{
  const f=W.floorBelow(nx,nz,R.feet,.6);
  if(!f||R.feet-f[0]>.6)return false;
  if(W.blocked(nx,f[0],nz,.3,1.7))return false;
  R.x=nx;R.z=nz;R.feet=f[0];return true;
 };
 for(const[name,tx,tz,expect]of way){
  let reached=true,n=0;
  while(n++<5000){
   const dx=tx-R.x,dz=tz-R.z,d=Math.hypot(dx,dz);
   if(d<.15)break;
   const st=Math.min(.2,d);
   if(!tryTo(R.x+dx/d*st,R.z+dz/d*st)){reached=false;break;}
  }
  log.push({name,reached,feet:+R.feet.toFixed(2),expect:expect===undefined?true:expect});
 }
 return log;
}
const routeOk=log=>!!log&&log.every(s=>s.reached===s.expect);

/* ======================== 1. KCAVERN MESHING, SKY LEAKS, ROCK THICKNESS & WALK ROUTES ======================== */
{
 const CAVERN_CASES=[
  {name:'carved/poor/spine',make:k=>ZJMOD.house({style:'carved',wealth:'poor',frame:'cappadocia_cell_spine',seed:1001+k*17})},
  {name:'carved/poor/mushroom',make:k=>ZJMOD.house({style:'carved',wealth:'poor',frame:'mushroom_hood_gallery',seed:1201+k*17})},
  {name:'carved/mid/plastered',make:k=>ZJMOD.house({style:'carved',wealth:'middle',frame:'plastered_cliff_house',seed:1401+k*17})},
  {name:'carved/mid/sunken',make:k=>ZJMOD.house({style:'carved',wealth:'middle',frame:'sunken_hearth_house',seed:1601+k*17})},
  {name:'carved/rich/petra-tuff',make:k=>ZJMOD.house({style:'carved',wealth:'rich',frame:'petra_column_estate',rock:'tuff',seed:1801+k*17})},
  {name:'carved/rich/red-oxide-basalt',make:k=>ZJMOD.house({style:'carved',wealth:'rich',frame:'red_oxide_sanctuary',rock:'basalt',seed:2001+k*17})},
  {name:'catacomb/cross_loculi-2w',make:k=>ZJCATA.catacomb({tier:'minor',topology:'cross_loculi',wings:2,seed:3001+k*19})},
  {name:'catacomb/cross_loculi-3w',make:k=>ZJCATA.catacomb({tier:'minor',topology:'cross_loculi',wings:3,seed:3201+k*19})},
  {name:'catacomb/herringbone-2p',make:k=>ZJCATA.catacomb({tier:'hall',topology:'herringbone_crypt',pairs:2,seed:3401+k*19})},
  {name:'catacomb/herringbone-3p',make:k=>ZJCATA.catacomb({tier:'hall',topology:'herringbone_crypt',pairs:3,seed:3601+k*19})},
  {name:'catacomb/guanche_lava_tube',make:k=>ZJCATA.catacomb({tier:'hall',topology:'guanche_lava_tube',seed:3801+k*19})},
  {name:'catacomb/tiered_hypogeum-tuff',make:k=>ZJCATA.catacomb({tier:'hypogeum',topology:'tiered_hypogeum',rock:'tuff',seed:4001+k*19})},
  {name:'catacomb/tiered_hypogeum-basalt',make:k=>ZJCATA.catacomb({tier:'hypogeum',topology:'tiered_hypogeum',rock:'basalt',seed:4201+k*19})}
 ];

 const leakFails=[],thinFails=[],joinFails=[],routeFails=[],meshFails=[];
 let totalChunks=0,totalTris=0;

 for(const cs of CAVERN_CASES){
  for(let k=0;k<3;k++){
   const rec=cs.make(k);
   const it=rec.interior;
   const rk=rec.frame?rec.frame.rock:rec.rock;
   const fn=rec.frame?rec.frame.finish:rec.finish;
   const{C,W}=buildCavernForItem(it,{rock:rk,finish:fn});
   const leaks=C.skyLeaks(.5);
   if(leaks.length&&leakFails.length<5)leakFails.push(`${cs.name}#${k}: ${leaks.length} leaks`);
   const thin=checkThin(C);
   if(thin.length&&thinFails.length<5)thinFails.push(`${cs.name}#${k}: ${thin[0]}`);
   const jn=checkJoins(W);
   if(jn.length&&joinFails.length<5)joinFails.push(`${cs.name}#${k}: ${jn[0]}`);
   const rt=walkRoute(W,[it.routeFrom[0],it.routeFrom[1],0],it.route);
   if(!routeOk(rt)&&routeFails.length<5){
    const badLeg=rt.find(s=>s.reached!==s.expect);
    routeFails.push(`${cs.name}#${k}: refused at ${badLeg&&badLeg.name} @${badLeg&&badLeg.feet}`);
   }
   if(k===0){
    const meshes=C.meshAll();
    const tris=meshes.reduce((a,m)=>a+m.idx.length/3,0);
    if(!meshes.length||tris<=0)meshFails.push(cs.name);
    totalChunks+=meshes.length;
    totalTris+=tris;
   }
  }
 }
 console.log(`  KCAVERN: 39 carved plans checked, 13 meshed (${totalChunks} chunks, ${totalTris} tris)`);
 T.ok('KCAVERN carved dwellings & all 4 catacomb topologies have 0 skyLeaks',leakFails.length===0,leakFails.join(' | '));
 T.ok('KCAVERN carved dwellings & all 4 catacomb topologies have 0 thin-rock (< 0.8 m) failures',thinFails.length===0,thinFails.join(' | '));
 T.ok('KCAVERN carved dwellings & all 4 catacomb topologies have 0 passage join gaps',joinFails.length===0,joinFails.join(' | '));
 T.ok('KWALK walks every carved dwelling & catacomb route from [0, 3] through every wing/level and back out',
  routeFails.length===0,routeFails.join(' | '));
 T.ok('KCAVERN Surface Nets meshes every carved dwelling & catacomb topology cleanly',
  meshFails.length===0&&totalTris>2000,meshFails.join(','));
}

/* ======================== 2. KRATORINTERIORS PLANNING (2,000 HOUSES + 600 CATACOMBS) ======================== */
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

/* Inset carved rooms by 0.25 m before planning/furnishing, matching src/91f-furnish.js zjFurnishItem */
function furnishItem(it){
 const cv=r=>r.carved===true||(it.carved&&r.carved!==false);
 if(!(it.rooms||[]).some(cv))return it;
 const near=(P,q)=>{
  let b=null,bd=1e9;
  for(let i=0;i<P.length;i++){
   const a=P[i],c=P[(i+1)%P.length],dx=c[0]-a[0],dz=c[1]-a[1],L2=dx*dx+dz*dz||1;
   const t=Math.max(0,Math.min(1,((q[0]-a[0])*dx+(q[1]-a[1])*dz)/L2));
   const x=a[0]+dx*t,z=a[1]+dz*t,d=(x-q[0])*(x-q[0])+(z-q[1])*(z-q[1]);
   if(d<bd){bd=d;b=[x,z];}
  }
  return b;
 };
 return Object.assign({},it,{rooms:it.rooms.map(r=>{
  if(!cv(r))return r;
  const P=KCAVERN.insetPoly(r.poly,.25);
  return Object.assign({},r,{poly:P,doors:(r.doors||[]).map(d=>Object.assign({},d,{at:near(P,d.at)}))});
 })});
}

const isResidence=kinds=>kinds.includes('cottage')||kinds.includes('cell')||
 ((kinds.includes('living')||kinds.includes('kitchen')||kinds.includes('hall'))&&kinds.includes('bedroom'));

{
 const GROUPS=[
  {label:'wooden',style:'wooden',wealths:['poor','middle'],n:500},
  {label:'constructed',style:'constructed',wealths:['poor','middle','rich'],n:750},
  {label:'carved',style:'carved',wealths:['poor','middle','rich'],n:750}
 ];
 const keys=new Set();
 let dupKeys=0;
 for(const G of GROUPS){
  const errs=[],warns=[],unr=[],offDoor=[],notRes=[];
  let roomsTotal=0;
  for(let i=0;i<G.n;i++){
   const wealth=G.wealths[i%G.wealths.length];
   const H=ZJMOD.house({style:G.style,wealth,seed:(610013*i+G.label.charCodeAt(0)*29+7)>>>0,id:`ix-${G.label}-${i}`});
   const it0=H.interior;
   if(keys.has(it0.key))dupKeys++;
   keys.add(it0.key);
   for(const b of (it0.bodies||[])){
    for(const d of (b.doors||[])){
     if(polyEdgeDist(b.poly,d.at)>0.02&&offDoor.length<5)offDoor.push(`${H.id}:${b.id}`);
    }
   }
   for(const r of (it0.rooms||[])){
    for(const d of (r.doors||[])){
     if(polyEdgeDist(r.poly,d.at)>0.06&&offDoor.length<5)offDoor.push(`${H.id}:${r.id}`);
    }
   }
   const it=furnishItem(it0);
   let inst;
   try{
    inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'});
   }catch(e){
    if(errs.length<5)errs.push(`${H.id} (${H.frame.kind}): ${e.message}`);
    continue;
   }
   roomsTotal+=inst.rooms.length;
   for(const B of inst.buildings){
    const R=B.report||{};
    if((R.warnings||[]).length&&warns.length<5)warns.push(`${H.id} (${H.frame.kind}): ${R.warnings[0].msg||R.warnings[0]}`);
    if((R.unreached||[]).length&&unr.length<5)unr.push(`${H.id} (${H.frame.kind}): ${R.unreached.join(',')}`);
   }
   const kinds=inst.rooms.map(r=>r.kind);
   if(!isResidence(kinds)&&notRes.length<5)notRes.push(`${H.id} (${H.frame.kind}): ${kinds.join(',')}`);
  }
  console.log(`  KratorInteriors ${G.label}: ${G.n} houses planned -> ${roomsTotal} rooms`);
  T.ok(`KratorInteriors ${G.label}: all ${G.n} houses plan with 0 errors, 0 warnings, 0 unreached rooms, outline doors & residence`,
   !errs.length&&!warns.length&&!unr.length&&!offDoor.length&&!notRes.length,
   [errs[0],warns[0],unr[0],offDoor[0],notRes[0]].filter(Boolean).join(' | '));
 }

 /* 600 procedural catacombs through KratorInteriors */
 const cErrs=[],cMissingProg=[];
 let cRooms=0;
 for(let i=0;i<600;i++){
  const tp=ZJCATA.TOPOLOGIES[i%4];
  const C=ZJCATA.catacomb({topology:tp,seed:(710023*i+43)>>>0,id:`ix-cata-${i}`});
  if(keys.has(C.interior.key))dupKeys++;
  keys.add(C.interior.key);
  const it=furnishItem(C.interior);
  try{
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'cata.'});
   cRooms+=inst.rooms.length;
   const kinds=inst.rooms.map(r=>r.kind);
   if(!kinds.includes('ossuary')||!kinds.includes('cell'))cMissingProg.push(C.id);
  }catch(e){
   if(cErrs.length<5)cErrs.push(`${C.id}: ${e.message}`);
  }
 }
 console.log(`  KratorInteriors catacombs: 600 catacombs planned -> ${cRooms} rooms`);
 T.ok('KratorInteriors catacombs: all 600 catacombs instantiate cleanly with ossuary + Keeper cell programs',
  cErrs.length===0&&cMissingProg.length===0,cErrs.concat(cMissingProg).slice(0,3).join(' | '));
 T.ok('all 2,600 generated ZJMOD + ZJCATA interior keys are unique per seed',dupKeys===0,dupKeys);
}

/* ======================== 3. KFURN + KRATORFURNITURE FURNISHING PASS ======================== */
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

 const HOUSE_FRAMES=[
  ['wooden','poor','stilt_round_hut'],
  ['wooden','poor','oval_plank_thatch'],
  ['wooden','middle','oval_plank_thatch'],
  ['wooden','middle','twin_drum_wood_house'],
  ['constructed','poor','single_corbel_dome'],
  ['constructed','middle','dome_cluster_court'],
  ['constructed','rich','ziggurat_terrace_house'],
  ['constructed','rich','jali_sanctuary_manor'],
  ['carved','poor','cappadocia_cell_spine'],
  ['carved','poor','mushroom_hood_gallery'],
  ['carved','middle','plastered_cliff_house'],
  ['carved','middle','sunken_hearth_house'],
  ['carved','rich','petra_column_estate'],
  ['carved','rich','red_oxide_sanctuary']
 ];

 const furnErrs=[];
 let housePlaced=0,zjHousePieces=0;
 for(let c=0;c<HOUSE_FRAMES.length;c++){
  const[style,wealth,frame]=HOUSE_FRAMES[c];
  for(let k=0;k<2;k++){
   const H=ZJMOD.house({style,wealth,frame,rock:frame==='red_oxide_sanctuary'?'basalt':undefined,seed:900+c*19+k});
   const it=furnishItem(H.interior);
   try{
    const fi=R.interior(it,0,0,0,R.adapter,{baseY:0,prefix:`hf${c}_${k}.`,seed:H.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    housePlaced+=placed.length;
    for(const p of placed)if(String(p.key).startsWith('zeijani_'))zjHousePieces++;
   }catch(e){
    furnErrs.push(`${frame}#${k}: ${e.message}`);
   }
  }
 }

 let cataPlaced=0,tombPieces=0;
 for(let t=0;t<ZJCATA.TOPOLOGIES.length;t++){
  const tp=ZJCATA.TOPOLOGIES[t];
  for(let k=0;k<3;k++){
   const C=ZJCATA.catacomb({topology:tp,seed:1900+t*23+k});
   const it=furnishItem(C.interior);
   try{
    const fi=R.interior(it,0,0,0,R.adapter,{baseY:0,prefix:`cf${t}_${k}.`,seed:C.seed});
    const plans=fi&&fi.result&&fi.result.plans||{};
    const placed=Object.keys(plans).flatMap(rk=>plans[rk].placements||[]);
    cataPlaced+=placed.length;
    for(const p of placed){
     if(p.key==='zeijani_ossuary_box'||p.key==='zeijani_mummy_bundle'||p.key==='zeijani_bone_stack'||p.key==='zeijani_funerary_lamp'){
      tombPieces++;
     }
    }
   }catch(e){
    furnErrs.push(`${tp}#${k}: ${e.message}`);
   }
  }
 }

 const missKeys=Object.keys(R.missing||{});
 console.log(`  KFURN: ${housePlaced} house pieces (${zjHousePieces} zeijani_*), ${cataPlaced} catacomb pieces (${tombPieces} tomb/funerary pieces)`);
 T.ok('KFURN + KratorFurniture furnishes all 13 ZJMOD frames & all 4 ZJCATA topologies with 0 errors and 0 missing keys',
  furnErrs.length===0&&missKeys.length===0&&housePlaced>=100&&zjHousePieces>=30&&cataPlaced>=50&&tombPieces>=24,
  `errs=${furnErrs.join(',')}; miss=${missKeys.join(',')}; house=${housePlaced}; zj=${zjHousePieces}; cata=${cataPlaced}; tomb=${tombPieces}`);
}

/* ======================== 4. T.NEG NEGATIVE CONTROLS ======================== */
const Cgood=ZJCATA.catacomb({topology:'cross_loculi',seed:4401});
const badNoPortalIt=JSON.parse(JSON.stringify(Cgood.interior));
badNoPortalIt.voids=badNoPortalIt.voids.filter(v=>v.kind!=='door');
T.neg('carved catacomb without portal door opening triggers KCAVERN.skyLeaks',
 it=>buildCavernForItem(it,{rock:'tuff',finish:'hewn'}).C.skyLeaks(.5).length===0,
 badNoPortalIt,Cgood.interior);

const badThinIt=JSON.parse(JSON.stringify(Cgood.interior));
badThinIt.rooms.push({id:'probe_thin',kind:'cell',carved:true,poly:[[-3,-2],[-1,-2],[-1,-0.3],[-3,-0.3]],y:0,h:2.2,finish:'hewn'});
T.neg('carved room 0.3 m behind rock face triggers KCAVERN thin-rock (< 0.8 m)',
 it=>checkThin(buildCavernForItem(it,{rock:'tuff',finish:'hewn'}).C).length===0,
 badThinIt,Cgood.interior);

const badJoinIt=JSON.parse(JSON.stringify(Cgood.interior));
badJoinIt.voids=badJoinIt.voids.map(v=>v.id==='keeper-door'?Object.assign({},v,{b:[v.b[0],v.b[1],-14.2]}):v);
T.neg('shortened passage strip stopping 1.2 m short of Keeper room triggers joins gap',
 it=>checkJoins(buildCavernForItem(it,{rock:'tuff',finish:'hewn'}).W).length===0,
 badJoinIt,Cgood.interior);

const Hplanned=ZJMOD.house({style:'constructed',wealth:'rich',seed:77});
const badDoorBody=JSON.parse(JSON.stringify(Hplanned.interior));
badDoorBody.bodies[0].doors[0].at[1]+=2.5;
T.neg('planned door 2.5 m off body outline is caught',
 it=>polyEdgeDist(it.bodies[0].poly,it.bodies[0].doors[0].at)<=0.02,
 badDoorBody,Hplanned.interior);

T.neg('non-residence room list without cottage/cell/bedroom is caught',
 kinds=>isResidence(kinds),
 ['workshop','store'],['living','bedroom']);

T.done();
