// The loader shared by test-jb-city.js and bake_jabal.js (Mantis's mn-load.js pattern): core/rand, core/space and core/city in
// node, Jabal's baked ground (godot/data/jabal/near.bin, bilinear; mid beyond), the Dasri kit's boxes from kits/kits-manifest.json
// with the native pieces' boxes (JB_CITY.NATIVE: the mosque, the birkas, the guard's barracks, which Godot draws itself), and
// Jabal's records (src/40-jb-city.js).
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
load('settlements/jabal/src/40-jb-city.js');
const GD=path.join(ROOT,'godot','data','jabal');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const DIMS={},KIT={};
for(const [key,p] of Object.entries(MAN.dasri.pieces)){DIMS[key]={w:p.w,d:p.d,h:p.h||8,fw:p.fw||p.w,fd:p.fd||p.d};KIT[key]='dasri';}
for(const [key,p] of Object.entries(JB_CITY.NATIVE)){DIMS[key]={w:p.w,d:p.d,h:p.h,fw:p.w,fd:p.d};KIT[key]=null;}
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].fw,fd:DIMS[k].fd}:null;
module.exports={ROOT,META,ground,dims,DIMS,KIT,make:o=>JB_CITY.make(Object.assign({dims,ground,meta:META},o||{}))};
if(require.main===module){const t0=Date.now(),T=module.exports.make();
 console.log('Jabal in '+(Date.now()-t0)+' ms: '+T.census.buildings+' buildings ('+T.dropped.length+' dropped), '+T.census.people+' people; '+T.ways.length+' ways, '+
  T.wall.length+' wall runs, '+T.towers.length+' towers, '+T.fields.length+' gardens, '+T.extras.length+' extras');
 console.log(JSON.stringify(T.census.byDistrict),'want',JSON.stringify(T.census.want));
 console.log(JSON.stringify(T.census.byKey));
 const why={};for(const d of T.dropped){const k=d.why.split(' ')[0]+' '+(d.why.indexOf('wall')>0?'wall':'');why[k]=(why[k]||0)+1;}console.log('dropped',JSON.stringify(why));
 console.log('notes:',(T.notes||[]).slice(0,16).join(' | '));}
