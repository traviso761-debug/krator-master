// The loader shared by test-so-works.js and bake_solta.js (Esper's es-load.js pattern): core/rand, core/space and core/city in
// node, Solta's baked ground (godot/data/solta/near.bin, bilinear; mid beyond), the Dasri kit's boxes from kits/kits-manifest.json,
// and Solta's works (src/40-so-works.js).
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
load('settlements/solta/src/40-so-works.js');
const GD=path.join(ROOT,'godot','data','solta');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const bytes=(s,f)=>{const b=fs.readFileSync(path.join(GD,f));return {s,a:b};};
const NEAR=grid(META.near),MID=grid(META.mid),NCR=bytes(META.near,META.near.crust);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
/* the crust (0..1) under a point, the near grid's nearest cell */
const crust=(x,z)=>{const s=META.near,n=s.n,i=Math.round((x+s.half)/s.cell),j=Math.round((z+s.half)/s.cell);
 return i<0||j<0||i>=n||j>=n?0:NCR.a[j*n+i]/255;};
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const DIMS={},KIT={};
for(const k of ['dasri'])for(const [key,p] of Object.entries(MAN[k].pieces)){DIMS[key]={w:p.w,d:p.d,h:p.h||8,fw:p.fw||p.w,fd:p.fd||p.d};KIT[key]=k;}
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].fw,fd:DIMS[k].fd}:null;
module.exports={ROOT,META,ground,crust,dims,DIMS,KIT,make:o=>SO_WORKS.make(Object.assign({dims,ground,meta:META},o||{}))};
if(require.main===module){const t0=Date.now(),T=module.exports.make();
 console.log('Solta in '+(Date.now()-t0)+' ms: '+T.census.buildings+' buildings, '+T.census.people+' people in the works + '+T.census.seasonal+
  ' seasonal = '+T.census.total+'; '+T.ways.length+' ways, '+T.extras.length+' extras, '+T.dropped.length+' dropped');
 console.log(JSON.stringify(T.census.byKey));console.log(JSON.stringify(T.census.byRole));console.log('notes:',(T.notes||[]).slice(0,14).join(' | '));}
