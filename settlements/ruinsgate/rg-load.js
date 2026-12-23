// The loader shared by test-rg-site.js and bake_ruinsgate.js (Eidolon's eid-load.js pattern): core/rand, core/space and core/camp in node,
// Ruinsgate's baked ground (godot/data/ruinsgate/near.bin, bilinear; mid beyond), the Iziz Vernacular's, Talia's and the Tents
// kit's boxes from kits/kits-manifest.json, and Ruinsgate's records (src/40-rg-site.js).
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
global.KCAMP=global.KCAMP||{};
['core/camp/10-camp-cultures.js','core/camp/20-camp-census.js','core/camp/30-camp-pitch.js','core/camp/50-camp-tents.js'].forEach(load);
load('settlements/ruinsgate/src/40-rg-site.js');
const GD=path.join(ROOT,'godot','data','ruinsgate');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const DIMS={},KIT={};
for(const kit of ['iziz-vernacular','talia','tents'])for(const [key,p] of Object.entries(MAN[kit].pieces)){DIMS[key]={w:p.w,d:p.d,h:p.h||8,fw:p.fw||p.w,fd:p.fd||p.d};KIT[key]=kit;}
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].fw,fd:DIMS[k].fd}:null;
module.exports={ROOT,META,ground,dims,DIMS,KIT,make:o=>RG_SITE.make(Object.assign({dims,ground,meta:META},o||{}))};
if(require.main===module){const T=module.exports.make();
 console.log('Ruinsgate: '+T.lots.length+' kit pieces, '+T.tents.length+' tents ('+T.short.length+' short), '+T.cisterns.length+' tanks ('+Math.round(T.cistern_litres/1000)+' m3), census '+JSON.stringify(T.census));
 console.log(T.notes.join('; '));console.log('megalith',T.megalith.x,T.megalith.z,T.megalith.y.toFixed(1));}
