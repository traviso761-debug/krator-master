#!/usr/bin/env node
/* Archaic Shim & Chichani Homelands 3D drawer & C.box bounding-box test (kits/chichani) on tools/ktest.js.
   Seals the real Three.js Chichani kit (kit_bundle.py CHK) with core/rand & core/modhouse:
     - verifies every part in CHICMOD.PARTS has a callable CHICMOD_DRAW function and draws with 0 errors;
     - draws all 4 chic-mod-* defs across N variants AND all 3 Shim plantation defs across variants;
     - explicitly draws all 11 Archaic Chichani frames + 100% Voth donor grafts;
     - verifies 0 CHK errors, 0 NaN coordinates, G.userData.xmod presence, and drawn C.box matching
       declared defBuilding (w, d, h) within 5% on every axis (neither overflowing nor underfilling!). */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');
const N=+process.argv[2]||30;

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
global.CHICMOD=require(path.join(KIT_DIR,'src','88p-ch-mod-record.js'));

let js=null;
for(const py of ['python','python3']){
 try{
  const pyCode=[
   'import os, sys',
   'sys.path.insert(0, sys.argv[1])',
   'import kit_bundle',
   'root = os.path.abspath(os.path.join(sys.argv[1], "..", ".."))',
   'cdirs = [os.path.join(root, "core", *d.split("/")) for d in ("shader", "rand", "drawn", "materials/record", "tags", "door", "walk", "walk/box", "space", "mask")]',
   'cfiles = [os.path.join(d, f) for d in cdirs if os.path.isdir(d) for f in sorted(os.listdir(d)) if f[0].isdigit() and f.endswith(".js")]',
   'mfiles = [os.path.join(root, "core", "modhouse", "10-core-modhouse.js"), os.path.join(root, "core", "modhouse", "20-modhouse-donors.js")]',
   'pre_js = "".join(open(p, encoding="utf-8").read() + ";\\n" for p in (cfiles + mfiles))',
   'js, _ = kit_bundle.bundle("CHK")',
   'js = pre_js + "\\nKMAT.mode=\'proc\';\\n" + js',
   'sys.stdout.buffer.write(js.encode("utf-8"))'
  ].join('; ');
  js=cp.execFileSync(py,['-c',pyCode,KIT_DIR],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!js){console.error('FAIL: could not seal CHK bundle');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
const ctx2d=()=>new Proxy({},{get:(t,k)=>(k==='createImageData'||k==='getImageData')
 ?((w,h)=>({data:new Uint8ClampedArray(Math.max(4,(w|0)*(h|0)*4)),width:w,height:h}))
 :(k==='canvas'?{width:1,height:1}:()=>({addColorStop(){}}))});
global.document={createElement:()=>({getContext:ctx2d,width:0,height:0,style:{}}),getElementById:()=>null,body:{appendChild(){}}};
global.addEventListener=()=>{};
global.requestAnimationFrame=()=>{};

(0,eval)(js+';global.CHK=CHK;');

const dims=CHK.dims(),mat4=new THREE.Matrix4(),box3=new THREE.Box3();

/* 1. Every CHICMOD.PARTS entry has a callable CHICMOD_DRAW function */
const missingDraw=Object.keys(CHICMOD.PARTS).filter(k=>typeof CHK.CHICMOD_DRAW[k]!=='function');
T.ok('every CHICMOD.PARTS entry has a callable CHICMOD_DRAW drawer',missingDraw.length===0,missingDraw.join(','));

const MOD_KEYS=['chic-mod-poor','chic-mod-middle','chic-mod-rich','chic-mod-moss-shrine'];
const PLANT_KEYS=['chic-planter-manor','chic-slave-lines','chic-overseer-post'];
const ALL_KEYS=MOD_KEYS.concat(PLANT_KEYS);
const allSeeds=ALL_KEYS.map(k=>CHK.DEFS[k]&&CHK.DEFS[k].seed);
T.ok('all 7 kits/chichani defs registered with unique seeds (8801..8804, 8811..8813)',
 ALL_KEYS.every(k=>!!dims[k])&&new Set(allSeeds).size===7,
 JSON.stringify(allSeeds));

function measureGroup(G,D){
 G.updateMatrixWorld(true);
 let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9,nanN=0,tris=0;
 G.traverse(o=>{
  if(!o.geometry)return;
  const g=o.geometry,pos=g.attributes&&g.attributes.position;
  if(!pos||pos.count===0)return;
  for(let i=0;i<pos.array.length;i++){if(!isFinite(pos.array[i])){nanN++;break;}}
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
 const relErr=Math.max(Math.abs(bw-D.w)/D.w,Math.abs(bd-D.d)/D.d,Math.abs(bh-D.h)/D.h);
 const overHalf=Math.max(0,x1-D.w/2-.25,-D.w/2-x0-.25,z1-D.d/2-.25,-D.d/2-z0-.25,y1-D.h-.20);
 return{bw:+bw.toFixed(2),bd:+bd.toFixed(2),bh:+bh.toFixed(2),relErr,overHalf,nanN,tris:Math.round(tris)};
}

/* 2. Draw N variants of each chic-mod-* def + all 3 plantation defs, checking 5% C.box match, xmod, and doors */
for(const key of ALL_KEYS){
 const D=dims[key];
 const isMod=MOD_KEYS.indexOf(key)>=0;
 const count=isMod?N:6;
 const errs=[],off=[],nans=[],missingXmod=[],missingDoor=[];
 let maxTris=0;
 for(let v=0;v<count;v++){
  const e0=CHK.errors.length;
  const G=CHK.proto(key,v);
  if(CHK.errors.length>e0){errs.push(`v${v}: ${CHK.errors.slice(e0).join(' | ')}`);continue;}
  if(!G){errs.push(`v${v}: proto returned null`);continue;}
  const M=measureGroup(G,D);
  if(M.nanN)nans.push(`v${v}`);
  if(M.relErr>0.05||M.overHalf>0){
   off.push(`v${v}: drawn ${M.bw}x${M.bd}x${M.bh} vs ${D.w}x${D.d}x${D.h} (relErr=${(M.relErr*100).toFixed(1)}%, overHalf=${M.overHalf.toFixed(2)})`);
  }
  if(isMod&&!G.userData.xmod)missingXmod.push(`v${v}`);
  if(!(G.userData.doors>=1))missingDoor.push(`v${v}`);
  maxTris=Math.max(maxTris,M.tris);
 }
 console.log(`  ${key}: ${count} variants drawn, maxTris=${maxTris}, decl=${D.w}x${D.d}x${D.h}`);
 T.ok(`${key}: ${count} variants draw with 0 CHK errors, 0 NaNs, and registered door()`,
  errs.length===0&&nans.length===0&&missingDoor.length===0&&missingXmod.length===0,
  errs.concat(nans,missingDoor,missingXmod).slice(0,3).join(' | '));
 T.ok(`${key}: drawn C.box matches declared ${D.w}x${D.d}x${D.h} within 5%`,
  off.length===0,off.slice(0,4).join(' | '));
}

/* 3. Explicitly draw every single one of the 11 frames + 100% Voth donor grafts and check 5% C.box match */
const ALL_FRAMES=[
 ['chic-mod-poor','poor','horned_pile_hut'],
 ['chic-mod-poor','poor','battered_fret_cottage'],
 ['chic-mod-poor','poor','moss_basalt_cell'],
 ['chic-mod-middle','middle','tapered_drum_court'],
 ['chic-mod-middle','middle','kund_courtyard_house'],
 ['chic-mod-middle','middle','ribbed_vault_hall'],
 ['chic-mod-middle','middle','keyhole_rowhouse'],
 ['chic-mod-rich','rich','nymphaeum_oculus_manor'],
 ['chic-mod-rich','rich','mandapa_oculus_compound'],
 ['chic-mod-rich','rich','rekha_clan_sanctuary'],
 ['chic-mod-rich','rich','lotus_terrace_villa']
];
const frameErrs=[];
for(let i=0;i<ALL_FRAMES.length;i++){
 const[defKey,wealth,frame]=ALL_FRAMES[i];
 const H=CHK.CHICMOD.house({
  wealth,
  frame,
  moss:0.80,
  seed:900+i*19,
  detailMix:{rate:1.0,donors:{voth:1.0}}
 });
 const e0=CHK.errors.length;
 const G=CHK.proto(defKey,i,{house:H});
 if(CHK.errors.length>e0){frameErrs.push(`${frame}: ${CHK.errors.slice(e0).join(',')}`);continue;}
 const M=measureGroup(G,dims[defKey]);
 if(M.relErr>0.05||M.overHalf>0){
  frameErrs.push(`${frame}: ${M.bw}x${M.bd}x${M.bh} vs ${dims[defKey].w}x${dims[defKey].d}x${dims[defKey].h} (${(M.relErr*100).toFixed(1)}%)`);
 }
}
T.ok('all 11 frames + 100% Voth donor grafts draw cleanly within 5% of declared C.box',
 frameErrs.length===0,frameErrs.join(' | '));

/* 4. Exercise every individual CHICMOD_DRAW[part] function directly */
const slotErrs=[];
const sampleH=CHK.CHICMOD.house({wealth:'rich',seed:77});
for(const pk of Object.keys(CHICMOD.PARTS)){
 const e0=CHK.errors.length;
 try{
  CHK.CHICMOD_DRAW[pk]({x:0,y:1,z:0,w:6,d:6,h:3.2,H:sampleH});
 }catch(e){
  slotErrs.push(`${pk}: ${e.message}`);
 }
 if(CHK.errors.length>e0)slotErrs.push(`${pk}: ${CHK.errors.slice(e0).join(',')}`);
}
T.ok('every individual CHICMOD_DRAW[part] function executes cleanly',slotErrs.length===0,slotErrs.join(' | '));

/* 5. Negative controls: both shrunk box (overflow) and bloated box (>5% underfill) are caught */
const G0=CHK.proto('chic-mod-rich',0);
T.neg('overflowing C.box is caught when declared w x d x h is too small',
 d=>measureGroup(G0,d).relErr<=0.05,
 {w:8,d:8,h:6},dims['chic-mod-rich']);
T.neg('underfilled C.box (>5% slack) is caught when declared w x d x h is too large',
 d=>measureGroup(G0,d).relErr<=0.05,
 {w:26,d:26,h:20},dims['chic-mod-rich']);

T.done();
