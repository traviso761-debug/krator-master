// The loader shared by test-gu-town.js and bake_guari.js (Esper's shape, settlements/esper/es-load.js): core/rand, core/space and
// core/city in node, the baked ground (godot/data/guari/near.bin, bilinear; mid.bin beyond it), the compounds' footprints (the
// canchas of godot/guari/gu_arch.gd: CANCHA there, the same numbers here), and Guari's town.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
load('settlements/guari/src/40-gu-town.js');
const GD=path.join(ROOT,'godot','data','guari');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
/* the compounds' footprints (gu_arch.gd CANCHA): w the frontage, d the depth; h the houses' ridge */
const DIMS={gu_cancha_lord:{w:28,d:22,h:6.2},gu_cancha_mid:{w:20,d:16,h:5.4},gu_cancha_small:{w:14,d:12,h:5.0}};
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].w,fd:DIMS[k].d}:null;
module.exports={ROOT,META,ground,dims,DIMS,make:o=>GU_TOWN.make(Object.assign({dims,ground,streams:META.streams_lines,lakes:META.lakes,springs:META.springs||[]},o||{}))};
if(require.main===module){const t0=Date.now(),T=module.exports.make();
 console.log('Guari in '+(Date.now()-t0)+' ms: '+T.census.buildings+' compounds, '+T.census.people+' people; '+T.ways.length+' ways; '+
  T.dropped.length+' dropped');
 console.log(JSON.stringify(T.census.byKey),JSON.stringify(T.census.byBench));console.log('notes:',(T.notes||[]).slice(0,14).join(' | '));}
