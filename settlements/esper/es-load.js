// The loader shared by test-es-town.js and bake_esper.js: core/rand, core/space and core/city in node (Gihon's pattern,
// settlements/gihon/test-gh-load.js), the baked ground (godot/data/esper/near.bin, bilinear), the kits' boxes from
// kits/kits-manifest.json (dasri, iziz-vernacular, tents, desert-nomads), and Esper's town.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
load('settlements/esper/src/40-es-town.js');
/* the ground: the near grid, bilinear (4 m cells), the mid grid beyond it */
const GD=path.join(ROOT,'godot','data','esper');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
/* the kits' boxes: every piece of the four kits Esper draws from */
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const DIMS={},KIT={};
for(const k of ['dasri','iziz-vernacular','tents','desert-nomads'])for(const [key,p] of Object.entries(MAN[k].pieces)){
 DIMS[key]={w:p.w,d:p.d,h:p.h||8,fw:p.fw||p.w,fd:p.fd||p.d};KIT[key]=k;}
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].fw,fd:DIMS[k].fd}:null;
module.exports={ROOT,META,ground,dims,DIMS,KIT,make:o=>ES_TOWN.make(Object.assign({dims,ground,leat:META.leat.pts,tracks:Object.values(META.tracks)},o||{}))};
if(require.main===module){const t0=Date.now(),T=module.exports.make();
 console.log('Esper in '+(Date.now()-t0)+' ms: '+T.census.buildings+' buildings, '+T.census.people+' people in houses + '+T.census.refugees+
  ' refugees = '+T.census.permanent+'; '+T.ways.length+' ways, '+T.wall.length+' wall runs ('+T.wall.filter(w=>w.built).length+' built), '+
  T.fields.length+' plots ('+T.fields.filter(f=>f.burnt).length+' burnt)');
 console.log(JSON.stringify(T.census.byKey));console.log('notes:',(T.notes||[]).slice(0,14).join(' | '));}
