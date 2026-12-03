// The loader shared by test-mn-town.js and bake_mantis.js (Esper's es-load.js pattern): core/rand, core/space, core/city and
// core/hamlet (with the Dasri row, core/hamlet/ext/24-hamlet-dasri.js) in node, Mantis's baked ground (godot/data/mantis/near.bin,
// bilinear; mid beyond), the three kits' boxes from kits/kits-manifest.json, the tune's village diet (core/region/data/bowl-tune.js),
// the crops kit's records (kits/crops/src: frankincense and myrrh, read in place in a context of their own), and Mantis's
// records (src/40-mn-town.js, src/45-mn-incense.js).
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
fs.readdirSync(path.join(ROOT,'core','hamlet')).filter(f=>/^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f=>load('core/hamlet/'+f));
load('core/hamlet/ext/24-hamlet-dasri.js');
load('settlements/mantis/src/40-mn-town.js');
load('settlements/mantis/src/45-mn-incense.js');
load('core/region/data/bowl-tune.js');
const GD=path.join(ROOT,'godot','data','mantis');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const ground=(x,z)=>Math.abs(x)<META.near.half-4&&Math.abs(z)<META.near.half-4?sample(NEAR,x,z):sample(MID,x,z);
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const DIMS={},KIT={};
for(const k of ['dasri','iziz-vernacular','yuni'])for(const [key,p] of Object.entries(MAN[k].pieces)){
 DIMS[key]={w:p.w,d:p.d,h:p.h||8,fw:p.fw||p.w,fd:p.fd||p.d};KIT[key]=k;}
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].fw,fd:DIMS[k].fd}:null;
const TUNE_PLACE=BOWL_TUNE.places.find(P=>P.id==='slw9dufqfs');
/* kits/crops, read in place: its core and its records in their own context (its R() and tables are its own globals) */
const CX={console,Math};CX.globalThis=CX;CX.window=CX;vm.createContext(CX);
for(const f of ['10-crop-core.js','20-crop-records.js'])vm.runInContext(fs.readFileSync(path.join(ROOT,'kits','crops','src',f),'utf8'),CX,{filename:f});
const CROPS=CX.CROPS;
const DIET=Object.assign({},BOWL_TUNE.diet.village,{cloth:BOWL_TUNE.diet.town.cloth});
const town=o=>MN_TOWN.make(Object.assign({dims,ground,meta:META},o||{}));
const incense=(T,o)=>MN_INCENSE.make(Object.assign({dims,ground,meta:META,town:T,diet:DIET,crops:CROPS.BY_ID},o||{}));
module.exports={ROOT,META,ground,dims,DIMS,KIT,TUNE_PLACE,DIET,CROPS,town,incense,make:o=>{const T=town(o);return {town:T,incense:incense(T,o)};}};
if(require.main===module){const t0=Date.now(),X=module.exports.make(),T=X.town,V=X.incense;
 console.log('Mantis in '+(Date.now()-t0)+' ms: '+T.census.buildings+' buildings ('+T.dropped.length+' dropped), '+T.census.people+' people; '+T.ways.length+' ways, '+
  T.wall.length+' wall runs, '+T.fields.length+' plots, '+T.extras.length+' extras');
 console.log(JSON.stringify(T.census.byDistrict),'want',JSON.stringify(T.census.want));
 console.log(JSON.stringify(T.census.byKey));
 console.log(V.name+': '+JSON.stringify(V.census)+'; groves '+V.groves.length+', trees '+JSON.stringify(V.yield.trees)+' tapped, kg '+JSON.stringify(V.yield.kg)+
  '; lane '+JSON.stringify(V.lane)+'; books '+JSON.stringify(V.books));
 console.log('notes:',(T.notes||[]).slice(0,14).join(' | '));}
