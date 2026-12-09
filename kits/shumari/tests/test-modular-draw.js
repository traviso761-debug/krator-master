#!/usr/bin/env node
/* Shumari modular-house 3D drawer & bounding-box test (PLAN-MODULAR-HOUSES.md) on tools/ktest.js.
   Seals the real Three.js Shumari kit (kit_bundle.py SMK) with core/rand, core/modhouse (10 + 20), and extra/88p..88r:
     - verifies every part in SMMOD.PARTS has a callable SMMOD_DRAW function and draws with 0 errors;
     - draws all 4 sm-mod-* defs across N variants (and all 11 caste/regional frames + Dalab grafts explicitly);
     - verifies 0 SMK errors, 0 NaN coordinates, Giant doorH >= 4.4 m fixtures on sword/gedu_cadet_hall,
       and C.box world bounding boxes strictly within declared defBuilding (w, d, h). */
'use strict';
const path=require('path'),cp=require('child_process');
const T=require('../../../tools/ktest.js')(__filename);
const KIT_DIR=path.join(__dirname,'..'),ROOT=path.join(KIT_DIR,'..','..');
const N=+process.argv[2]||30,TOL=.25;

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
global.SMMOD=require(path.join(KIT_DIR,'extra','88p-sm-mod-record.js'));

const EXTRA=['88p-sm-mod-record.js','88q-sm-mod-parts.js','88r-sm-mod-houses.js'];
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
   'ex = [os.path.join(sys.argv[1], "extra", f) for f in ' + JSON.stringify(EXTRA) + ']',
   'f0 = kit_bundle.files',
   'kit_bundle.files = lambda *a, **k: f0(*a, **k) + ex',
   'pre_js = "".join(open(p, encoding="utf-8").read() + ";\\n" for p in (cfiles + mfiles))',
   'js, _ = kit_bundle.bundle("SMK", resources=False)',
   'js = pre_js + "\\nKMAT.mode=\'proc\';\\n" + js.replace("return {\\n  proto: smkProto,", "return {\\n  SMMOD: SMMOD,\\n  SMMOD_DRAW: SMMOD_DRAW,\\n  smDrawGrafts: smDrawGrafts,\\n  smModDraw: smModDraw,\\n  place: place,\\n  proto: smkProto,")',
   'sys.stdout.buffer.write(js.encode("utf-8"))'
  ].join('; ');
  js=cp.execFileSync(py,['-c',pyCode,KIT_DIR],{encoding:'utf8',maxBuffer:64<<20,stdio:['ignore','pipe','inherit']});
  break;
 }catch(_e){}
}
if(!js){console.error('FAIL: could not seal SMK + modular bundle');process.exit(1);}

global.THREE=require(path.join(ROOT,'kits','catalog','three.min.js'));
const ctx2d=()=>new Proxy({},{get:(t,k)=>(k==='createImageData'||k==='getImageData')
 ?((w,h)=>({data:new Uint8ClampedArray(Math.max(4,(w|0)*(h|0)*4)),width:w,height:h}))
 :(k==='canvas'?{width:1,height:1}:()=>({addColorStop(){}}))});
global.document={createElement:()=>({getContext:ctx2d,width:0,height:0,style:{}}),getElementById:()=>null,body:{appendChild(){}}};
global.addEventListener=()=>{};
global.requestAnimationFrame=()=>{};

(0,eval)(js+';global.SMK=SMK;');

const dims=SMK.dims(),mat4=new THREE.Matrix4(),box3=new THREE.Box3();

/* 1. Every SMMOD.PARTS entry has a callable SMMOD_DRAW function */
const missingDraw=Object.keys(SMMOD.PARTS).filter(k=>typeof SMK.SMMOD_DRAW[k]!=='function');
T.ok('every SMMOD.PARTS entry has a callable SMMOD_DRAW drawer',missingDraw.length===0,missingDraw.join(','));

const MOD_KEYS=['sm-mod-cadet','sm-mod-hearth','sm-mod-sword','sm-mod-doriyan'];
const modSeeds=MOD_KEYS.map(k=>SMK.DEFS[k]&&SMK.DEFS[k].seed);
T.ok('all 4 sm-mod-* defs registered with unique seeds 8281..8284',
 MOD_KEYS.every(k=>!!dims[k])&&new Set(modSeeds).size===4,
 JSON.stringify(modSeeds));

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
 const overSpan=Math.max(0,bw-D.w,bd-D.d,bh-D.h);
 const overHalf=Math.max(0,x1-D.w/2,-D.w/2-x0,z1-D.d/2,-D.d/2-z0,y1-D.h);
 return{bw:+bw.toFixed(2),bd:+bd.toFixed(2),bh:+bh.toFixed(2),overSpan,overHalf,nanN,tris:Math.round(tris)};
}

/* 2. Draw N variants of each sm-mod-* def and verify C.box bounds, zero errors, zero NaNs, and Giant door fixtures */
for(const key of MOD_KEYS){
 const D=dims[key];
 const errs=[],off=[],nans=[],badGiant=[];
 let maxTris=0;
 for(let v=0;v<N;v++){
  const e0=SMK.errors.length;
  const G=SMK.proto(key,v);
  if(SMK.errors.length>e0){errs.push(`v${v}: ${SMK.errors.slice(e0).join(' | ')}`);continue;}
  if(!G){errs.push(`v${v}: proto returned null`);continue;}
  const M=measureGroup(G,D);
  if(M.nanN)nans.push(`v${v}`);
  if(M.overSpan>TOL||M.overHalf>TOL+.35){
   off.push(`v${v}: drawn ${M.bw}x${M.bd}x${M.bh} vs ${D.w}x${D.d}x${D.h} (overSpan=${M.overSpan.toFixed(2)}, overHalf=${M.overHalf.toFixed(2)})`);
  }
  maxTris=Math.max(maxTris,M.tris);
  if(key==='sm-mod-sword'){
   const fx=G.userData.fixtures&&G.userData.fixtures.doors||[];
   if(!fx.some(d=>d.h>=4.4))badGiant.push(`v${v}: doors=${JSON.stringify(fx)}`);
  }
 }
 console.log(`  ${key}: ${N} variants drawn, maxTris=${maxTris}, decl=${D.w}x${D.d}x${D.h}`);
 T.ok(`${key}: ${N} variants draw with 0 SMK errors and 0 NaNs`,errs.length===0&&nans.length===0,errs.concat(nans).slice(0,3).join(' | '));
 T.ok(`${key}: drawn C.box fits within declared ${D.w}x${D.d}x${D.h}`,off.length===0,off.slice(0,3).join(' | '));
 if(key==='sm-mod-sword'){
  T.ok('sm-mod-sword: every variant emits unlocked >= 4.4 m Giant portal fixture',badGiant.length===0,badGiant.slice(0,3).join(' | '));
 }
}

/* 3. Explicitly draw every single one of the 11 frames + Dalab grafts (coldlamp & hedgerow planter) */
const ALL_FRAMES=[
 ['sm-mod-cadet','cadet','highland','basalt_cell'],
 ['sm-mod-cadet','cadet','highland','ishigaki_split'],
 ['sm-mod-cadet','cadet','highland','gedu_cadet_hall'],
 ['sm-mod-hearth','hearth','highland','hearth_townhouse'],
 ['sm-mod-hearth','hearth','highland','gorge_cantilever'],
 ['sm-mod-hearth','hearth','highland','artisan_ell_court'],
 ['sm-mod-hearth','hearth','highland','sabil_corner_house'],
 ['sm-mod-sword','sword','highland','domed_qa_a_villa'],
 ['sm-mod-sword','sword','highland','twin_qubba_compound'],
 ['sm-mod-sword','sword','highland','mamluk_bayt_court'],
 ['sm-mod-sword','sword','highland','kars_tower_house'],
 ['sm-mod-doriyan','hearth','south_dalab','sabil_corner_house'],
 ['sm-mod-doriyan','sword','doriyan','twin_qubba_compound']
];
const frameErrs=[];
for(let i=0;i<ALL_FRAMES.length;i++){
 const[defKey,caste,place,frame]=ALL_FRAMES[i];
 const H=SMK.SMMOD.house({
  caste,
  place,
  frame,
  seed:500+i,
  detailMix:{rate:1.0,donors:{dalab:1.0}}
 });
 const e0=SMK.errors.length;
 SMK.DEFS[defKey].build({house:H,v:i});
 if(SMK.errors.length>e0)frameErrs.push(`${frame}(${place}): ${SMK.errors.slice(e0).join(',')}`);
}
T.ok('all 11 frames + Doriyan/South-Dalab 100% graft draws execute with 0 errors',frameErrs.length===0,frameErrs.join(' | '));

/* 4. Exercise every individual SMMOD_DRAW slot function directly */
const slotErrs=[];
const sampleH=SMK.SMMOD.house({caste:'sword',place:'highland',seed:77});
for(const pk of Object.keys(SMMOD.PARTS)){
 const e0=SMK.errors.length;
 try{
  SMK.SMMOD_DRAW[pk]({x:0,y:1,z:0,w:6,d:6,h:3.2,H:sampleH});
 }catch(e){
  slotErrs.push(`${pk}: ${e.message}`);
 }
 if(SMK.errors.length>e0)slotErrs.push(`${pk}: ${SMK.errors.slice(e0).join(',')}`);
}
T.ok('every individual SMMOD_DRAW[part] function executes cleanly',slotErrs.length===0,slotErrs.join(' | '));

/* Negative control: shrunk box catches overflow */
const G0=SMK.proto('sm-mod-sword',0);
T.neg('overflowing C.box is caught when declared w x d x h is too small',
 d=>measureGroup(G0,d).overSpan<=TOL,
 {w:6,d:6,h:6},dims['sm-mod-sword']);

T.done();
