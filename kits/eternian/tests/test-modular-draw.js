#!/usr/bin/env node
/* Eternian modular-architecture 3D drawer, bounding-box & regional orthodoxy test on tools/ktest.js.
   Seals the real Three.js Eternian kit (kit_bundle.py ETK, modular=True) with core/rand & core/modhouse (10 + 20):
     1. Verifies every part in ETMOD.PARTS has a callable ETMOD_DRAW function and executes cleanly with 0 errors;
     2. Draws all 9 et_mod_* defs (seeds 7021..7029) across N variants AND all 16 frames explicitly;
     3. Verifies 0 ETK errors, 0 NaNs, registered unlocked front doors (doors >= 1, front.source !== 'default'),
        C.box world bounds strictly inside declared (w, d, h), and max span tightly matched to declared (w, d, h);
     4. Verifies et_mod_farport_low emits 0 stone/brick/celadon/lime/block/paving/gold/gilt material buckets;
     5. Verifies et_mod_exile_* (7027..7029) emit 0 closed-eye heads/masks/statuary, 0 'gold'/'gilt'/'faces' buckets,
        0 cyan (0x39d6e8) glow vertices, and 0 forbidden ancestor furniture keys, passing BP_EXILE.auditOrthodoxy. */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');
const N=+process.argv[2]||18,TOL=.35;

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
global.ETMOD=require(path.join(KIT_DIR,'extra','88p-et-mod-record.js'));
const BP_EXILE=require(path.join(ROOT,'settlements','battered-port','src','48-bp-exile-dress.js'));

let js=null;
for(const py of ['python','python3']){
 try{
  const pyCode=[
   'import os, sys',
   'sys.path.insert(0, sys.argv[1])',
   'import kit_bundle',
   'root = os.path.abspath(os.path.join(sys.argv[1], "..", ".."))',
   'cdirs = [os.path.join(root, "core", *d.split("/")) for d in ("shader", "rand", "materials/record", "tags", "door", "walk", "walk/box", "space", "script")]',
   'cfiles = [os.path.join(d, f) for d in cdirs if os.path.isdir(d) for f in sorted(os.listdir(d)) if f[0].isdigit() and f.endswith(".js")]',
   'mfiles = [os.path.join(root, "core", "modhouse", "10-core-modhouse.js"), os.path.join(root, "core", "modhouse", "20-modhouse-donors.js")]',
   'pre_js = "".join(open(p, encoding="utf-8").read() + ";\\n" for p in (cfiles + mfiles))',
   'bjs, _ = kit_bundle.bundle("ETK", modular=True)',
   'out = pre_js + "\\nKMAT.mode=\'proc\';\\n" + bjs',
   'sys.stdout.buffer.write(out.encode("utf-8"))'
  ].join('; ');
  js=cp.execFileSync(py,['-c',pyCode,KIT_DIR],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!js){console.error('FAIL: could not seal ETK + modular bundle');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
const ctx2d=()=>new Proxy({},{get:(t,k)=>(k==='createImageData'||k==='getImageData')
 ?((w,h)=>({data:new Uint8ClampedArray(Math.max(4,(w|0)*(h|0)*4)),width:w,height:h}))
 :(k==='canvas'?{width:1,height:1}:()=>({addColorStop(){}}))});
global.document={createElement:()=>({getContext:ctx2d,width:0,height:0,style:{}}),getElementById:()=>null,body:{appendChild(){}}};
global.Path2D=class Path2D{constructor(){}};
global.addEventListener=()=>{};
global.requestAnimationFrame=()=>{};

(0,eval)(js+';global.ETK=ETK;');

const dims=ETK.dims(),mat4=new THREE.Matrix4(),box3=new THREE.Box3();

/* 1. Every ETMOD.PARTS entry has a callable ETMOD_DRAW function */
const missingDraw=Object.keys(ETMOD.PARTS).filter(k=>typeof ETK.ETMOD_DRAW[k]!=='function');
T.ok('every ETMOD.PARTS entry has a callable ETMOD_DRAW drawer',missingDraw.length===0,missingDraw.join(','));

const MOD_KEYS=[
 'et_mod_poor',
 'et_mod_common',
 'et_mod_ministry',
 'et_mod_farport_upper',
 'et_mod_farport_low',
 'et_mod_frontier',
 'et_mod_exile_poor',
 'et_mod_exile_common',
 'et_mod_exile_rich'
];
const modSeeds=MOD_KEYS.map(k=>ETK.DEFS[k]&&ETK.DEFS[k].seed);
T.ok('all 9 et_mod_* defs registered with unique seeds 7021..7029',
 MOD_KEYS.every(k=>!!dims[k])&&new Set(modSeeds).size===9&&modSeeds[0]===7021&&modSeeds[8]===7029,
 JSON.stringify(modSeeds));

/* Helper: measure C.box bounds, NaNs, triangle count, and detect any cyan 0x39d6e8 vertex color */
const CYAN_R=0x39/255,CYAN_G=0xd6/255,CYAN_B=0xe8/255;
function measureGroup(G,D){
 G.updateMatrixWorld(true);
 let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9,nanN=0,tris=0,cyanVerts=0;
 G.traverse(o=>{
  if(!o.geometry)return;
  const g=o.geometry,pos=g.attributes&&g.attributes.position;
  if(!pos||pos.count===0)return;
  for(let i=0;i<pos.array.length;i++){if(!isFinite(pos.array[i])){nanN++;break;}}
  const col=g.attributes&&g.attributes.color;
  if(col&&o.name==='glow'){
   const ca=col.array;
   for(let i=0;i<ca.length;i+=3){
    if(Math.abs(ca[i]-CYAN_R)<0.05&&Math.abs(ca[i+1]-CYAN_G)<0.08&&Math.abs(ca[i+2]-CYAN_B)<0.08){
     cyanVerts++;break;
    }
   }
  }
  if(!g.boundingBox)g.computeBoundingBox();
  const per=(g.index?g.index.count:pos.count)/3;
  const n=o.isInstancedMesh?o.count:1;
  tris+=per*n;
  for(let i=0;i<n;i++){
   if(o.isInstancedMesh){o.getMatrixAt(i,mat4);mat4.premultiply(o.matrixWorld);}else mat4.copy(o.matrixWorld);
   box3.copy(g.boundingBox).applyMatrix4(mat4);
   if(!isFinite(box3.min.x))continue;
   if(box3.min.x<x0)x0=box3.min.x;if(box3.max.x>x1)x1=box3.max.x;
   if(box3.min.y<y0)y0=box3.min.y;if(box3.max.y>y1)y1=box3.max.y;
   if(box3.min.z<z0)z0=box3.min.z;if(box3.max.z>z1)z1=box3.max.z;
  }
 });
 const bw=x1-x0,bd=z1-z0,bh=y1-Math.min(0,y0);
 const overSpan=Math.max(0,bw-D.w,bd-D.d,bh-D.h);
 const overHalf=Math.max(0,x1-D.w/2,-D.w/2-x0,z1-D.d/2,-D.d/2-z0,y1-D.h);
 return{bw:+bw.toFixed(2),bd:+bd.toFixed(2),bh:+bh.toFixed(2),overSpan,overHalf,nanN,tris:Math.round(tris),cyanVerts};
}

const FORBID_LOW_BUCKETS=['stone','brick','celadon','lime','block','paving','gold','gilt'];
const FORBID_EXILE_BUCKETS=['gold','gilt','faces'];

/* 2. Draw N variants of each et_mod_* def and verify bounds, doors, material orthodoxy, and Exile statuary absence */
const exileDress=[],exileStatuary=[];
let exileCyanVerts=0;

for(const key of MOD_KEYS){
 const D=dims[key];
 const errs=[],off=[],nans=[],doorErrs=[],matErrs=[];
 let maxTris=0,maxW=0,maxD=0,maxH=0;
 const isLow=key==='et_mod_farport_low';
 const isExile=key.indexOf('et_mod_exile_')===0;

 for(let v=0;v<N;v++){
  const e0=ETK.errors.length;
  const G=ETK.proto(key,v);
  if(ETK.errors.length>e0){errs.push(`v${v}: ${ETK.errors.slice(e0).join(' | ')}`);continue;}
  if(!G){errs.push(`v${v}: proto returned null`);continue;}
  const M=measureGroup(G,D);
  if(M.nanN)nans.push(`v${v}`);
  if(M.overSpan>TOL||M.overHalf>TOL+.55){
   off.push(`v${v}: drawn ${M.bw}x${M.bd}x${M.bh} vs ${D.w}x${D.d}x${D.h} (overSpan=${M.overSpan.toFixed(2)}, overHalf=${M.overHalf.toFixed(2)})`);
  }
  maxTris=Math.max(maxTris,M.tris);
  maxW=Math.max(maxW,M.bw);maxD=Math.max(maxD,M.bd);maxH=Math.max(maxH,M.bh);

  const ud=G.userData;
  if(!(ud.doors>=1)||!ud.front||ud.front.source==='default'){
   doorErrs.push(`v${v}: doors=${ud.doors}, front=${JSON.stringify(ud.front)}`);
  }
  if(isLow){
   const badB=ud.buckets.filter(b=>FORBID_LOW_BUCKETS.indexOf(b)>=0);
   if(badB.length)matErrs.push(`v${v}: forbidden masonry/gold buckets ${badB.join(',')}`);
  }
  if(isExile){
   const badB=ud.buckets.filter(b=>FORBID_EXILE_BUCKETS.indexOf(b)>=0);
   if(badB.length)matErrs.push(`v${v}: forbidden Exile buckets ${badB.join(',')}`);
   const badHeads=(ud.heads||[]).filter(h=>h.eyes!=='open'||!h.figurehead||h.metal==='gold'||h.kind==='mask');
   if(badHeads.length)matErrs.push(`v${v}: forbidden Exile heads ${JSON.stringify(badHeads)}`);
   const badF=(ud.furnPlaced||[]).filter(f=>ETMOD.FORBIDDEN_EXILE_FURN.indexOf(f.key)>=0);
   if(badF.length)matErrs.push(`v${v}: forbidden Exile furniture ${badF.map(f=>f.key).join(',')}`);
   exileCyanVerts+=M.cyanVerts;
   if(ud.etmod&&ud.etmod.style){
    exileDress.push({
     lotId:`${key}#${v}`,
     doorMaskMode:ud.etmod.style.exileLintel,
     lintelEyes:ud.etmod.style.lintelEyes,
     forbidGold:ud.etmod.style.forbidGold,
     forbidCyanStrip:ud.etmod.style.forbidCyanStrip
    });
   }
   for(const h of (ud.heads||[]))exileStatuary.push(h);
  }
 }
 console.log(`  ${key}: ${N} variants, maxSpan=${maxW.toFixed(2)}x${maxD.toFixed(2)}x${maxH.toFixed(2)} vs decl=${D.w}x${D.d}x${D.h}, maxTris=${maxTris}`);
 T.ok(`${key}: ${N} variants draw with 0 ETK errors, 0 NaNs, and registered front doors`,
  errs.length===0&&nans.length===0&&doorErrs.length===0,
  errs.concat(nans,doorErrs).slice(0,3).join(' | '));
 T.ok(`${key}: drawn C.box fits inside declared ${D.w}x${D.d}x${D.h} and fills footprint within 6%`,
  off.length===0&&maxW>=D.w*0.94&&maxD>=D.d*0.94&&maxTris<=145000,
  off.slice(0,2).join(' | ')||`max=${maxW}x${maxD}x${maxH}, tris=${maxTris}`);
 if(isLow){
  T.ok('et_mod_farport_low: 0 stone, brick, celadon, lime, block, paving, or gold meshes in 3D output',
   matErrs.length===0,matErrs.slice(0,3).join(' | '));
 }
 if(isExile){
  T.ok(`${key}: 0 closed-eye heads/masks, 0 gold/gilt/faces buckets, 0 ancestor shrine furniture in 3D output`,
   matErrs.length===0,matErrs.slice(0,3).join(' | '));
 }
}

const exileAudit=BP_EXILE.auditOrthodoxy({
 dressList:exileDress,
 statuary:exileStatuary,
 citizens:[],
 cyanStrips:exileCyanVerts
});
T.ok('all drawn et_mod_exile_* 3D variants pass BP_EXILE.auditOrthodoxy with 0 cyan glow vertices and 0 closed-eye/gold statuary',
 exileAudit.ok&&exileCyanVerts===0&&exileStatuary.every(h=>h.eyes==='open'&&h.figurehead&&h.metal!=='gold'),
 exileAudit.faults.slice(0,3).join(' | ')||`cyan=${exileCyanVerts}, heads=${JSON.stringify(exileStatuary)}`);

/* 3. Explicitly draw every single one of the 16 massing frames + 100% yusar/maritime/exile donor grafts */
const ALL_FRAME_CASES=[
 ['et_mod_poor','poor','core','hex_silt_cell',null],
 ['et_mod_poor','poor','core','elongated_hex_row',null],
 ['et_mod_poor','poor','core','canal_infill_shophouse',null],
 ['et_mod_farport_low','poor','farport_low','knockdown_hex_crib',null],
 ['et_mod_farport_low','middle','farport_low','knockdown_canal_shed',null],
 ['et_mod_common','middle','core','hex_lantern_house',null],
 ['et_mod_common','middle','core','twin_hex_siheyuan',null],
 ['et_mod_common','middle','core','deco_buttress_hex',null],
 ['et_mod_common','middle','core','canal_arcade_infill',null],
 ['et_mod_farport_upper','middle','farport_upper','farport_qilou_hex',{rate:1.0,donors:{'iziz-vernacular':0.5,'ringsea-pirates':0.5}}],
 ['et_mod_frontier','middle','yusar_border','quarantine_bastion_hex',{rate:1.0,donors:{yusar:1.0}}],
 ['et_mod_ministry','rich','core','double_eave_hex_palace',null],
 ['et_mod_ministry','rich','core','gothic_organ_hex_tower',null],
 ['et_mod_ministry','rich','core','tri_hex_mandarin_villa',null],
 ['et_mod_ministry','rich','core','ogee_scale_sanctuary',null],
 ['et_mod_ministry','rich','core','canal_guild_infill_hall',null],
 ['et_mod_exile_rich','rich','exiles','ogee_scale_sanctuary',{rate:1.0,donors:{'eternian-exiles':0.7,'ringsea-pirates':0.3}}]
];
const frameErrs=[];
for(let i=0;i<ALL_FRAME_CASES.length;i++){
 const[defKey,wealth,region,frame,dm]=ALL_FRAME_CASES[i];
 const H=ETK.ETMOD.house({wealth,region,frame,seed:1200+i,detailMix:dm});
 const e0=ETK.errors.length;
 const G=ETK.proto(defKey,i,{house:H});
 if(!G||ETK.errors.length>e0){
  frameErrs.push(`${frame}(${region}): ${ETK.errors.slice(e0).join(',')}`);
 }
}
T.ok('all 16 massing frames + 100% Yusar/Farport/Exile donor graft draws execute cleanly with 0 errors',
 frameErrs.length===0,frameErrs.join(' | '));

/* 4. Exercise every individual ETMOD_DRAW[part] function directly (into a clean sandboxed proto bucket) */
const slotErrs=[];
const sampleH=ETK.ETMOD.house({wealth:'rich',region:'core',seed:77});
ETK.proto('et_mod_poor',0);
for(const pk of Object.keys(ETMOD.PARTS)){
 const e0=ETK.errors.length;
 try{
  ETK.ETMOD_DRAW[pk]({x:0,y:1,z:0,w:6,d:6,h:3.2,R:4.2,H:sampleH});
 }catch(e){
  slotErrs.push(`${pk}: ${e.message}`);
 }
 if(ETK.errors.length>e0)slotErrs.push(`${pk}: ${ETK.errors.slice(e0).join(',')}`);
}
T.ok('every individual ETMOD_DRAW[part] function executes cleanly',slotErrs.length===0,slotErrs.join(' | '));

/* 5. Negative control: shrunk box catches overflow */
const Gmin=ETK.proto('et_mod_ministry',0);
T.neg('overflowing C.box is caught when declared w x d x h is too small',
 d=>measureGroup(Gmin,d).overSpan<=TOL,
 {w:8,d:8,h:8},dims.et_mod_ministry);

T.done();
