// The loader shared by test-gu-town.js and bake_guari.js (Esper's shape, settlements/esper/es-load.js): core/rand, core/space and
// core/city in node, the baked ground (godot/data/guari/near.bin, bilinear; mid.bin beyond it; wide.bin beyond that), its wet
// field, the compounds' footprints (the canchas of godot/guari/gu_arch.gd: CANCHA there, the same numbers here), and Guari's town.
// G6c: core/world's road router (42-world-roads.js) on a WORLD made of the baked ground (box, Hland, water: all it reads), and
// core/hamlet with the Guari's row (ext/21-hamlet-guari.js), for the roads out and the hamlets (src/42-gu-country.js).
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host|squares|radial|covered/.test(f)).sort().forEach(f=>load('core/city/'+f));
KCITY.lib={SL,plan:()=>PLAN,tune:()=>TUNE,KSPACE,Raster,OCC,obb,obbCorners,segDist,polySegDist,resample,clamp,inPoly,cg:()=>CG};
load('settlements/guari/src/40-gu-town.js');
fs.readdirSync(path.join(ROOT,'core','hamlet')).filter(f=>/^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f=>load('core/hamlet/'+f));
load('core/hamlet/ext/21-hamlet-guari.js');
load('core/world/42-world-roads.js');
load('settlements/guari/src/42-gu-country.js');
const GD=path.join(ROOT,'godot','data','guari');
const META=JSON.parse(fs.readFileSync(path.join(GD,'ground.json'),'utf8'));
const grid=s=>{const b=fs.readFileSync(path.join(GD,s.file));return {s,a:new Float32Array(b.buffer,b.byteOffset,b.byteLength/4)};};
const NEAR=grid(META.near),MID=grid(META.mid),WIDE=grid(META.wide);
const wgrid=(s,file)=>{const b=fs.readFileSync(path.join(GD,file));return {s,a:b};};
const NEARW=wgrid(META.near,META.near.wet),MIDW=wgrid(META.mid,META.mid.wet);
const sample=(G,x,z)=>{const s=G.s,n=s.n,fx=(x+s.half)/s.cell,fz=(z+s.half)/s.cell;
 const i=Math.max(0,Math.min(n-2,Math.floor(fx))),j=Math.max(0,Math.min(n-2,Math.floor(fz))),tx=Math.max(0,Math.min(1,fx-i)),tz=Math.max(0,Math.min(1,fz-j));
 const a=G.a[j*n+i],b=G.a[j*n+i+1],c=G.a[(j+1)*n+i],d=G.a[(j+1)*n+i+1];return (a+(b-a)*tx)*(1-tz)+(c+(d-c)*tx)*tz;};
const inside=(s,x,z,m)=>Math.abs(x)<s.half-m&&Math.abs(z)<s.half-m;
const ground=(x,z)=>inside(META.near,x,z,4)?sample(NEAR,x,z):inside(META.mid,x,z,32)?sample(MID,x,z):sample(WIDE,x,z);
/* the wet field (0..1), the near ring's then the mid's; none beyond */
const wet=(x,z)=>inside(META.near,x,z,4)?sample(NEARW,x,z)/255:inside(META.mid,x,z,32)?sample(MIDW,x,z)/255:0;
/* the lagunas' water level at a point, else far below */
const water=(x,z)=>{for(const L of META.lakes)if(x>L.box[0]&&x<L.box[2]&&z>L.box[1]&&z<L.box[3]&&ground(x,z)<L.level)return L.level;return -1e9;};
/* ROADS' WORLD: the bake's box (the wide ring, 4 km in from its edge) and the ground; the smoothing radius ROADS asks for
   is the ground's own (the rings are already as smooth as their cells) */
global.WORLD={box:()=>[-META.wide.half+4000,-META.wide.half+4000,META.wide.half-4000,META.wide.half-4000],Hland:(x,z)=>ground(x,z),water};
/* the compounds' footprints (gu_arch.gd CANCHA): w the frontage, d the depth; h the houses' ridge */
const DIMS={gu_cancha_lord:{w:28,d:22,h:6.2},gu_cancha_mid:{w:20,d:16,h:5.4},gu_cancha_small:{w:14,d:12,h:5.0}};
const dims=(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h,fw:DIMS[k].w,fd:DIMS[k].d}:null;
module.exports={ROOT,META,ground,wet,water,dims,DIMS,make:o=>GU_TOWN.make(Object.assign({dims,ground,streams:META.streams_lines,lakes:META.lakes,springs:META.springs||[]},o||{})),
 country:T=>GU_COUNTRY.make({ground,wet,lakes:META.lakes,roads:T.roads})};
if(require.main===module){const t0=Date.now(),T=module.exports.make();
 console.log('Guari in '+(Date.now()-t0)+' ms: '+T.census.buildings+' compounds, '+T.census.people+' people; '+T.ways.length+' ways; '+
  T.dropped.length+' dropped');
 console.log(JSON.stringify(T.census.byKey),JSON.stringify(T.census.byBench));console.log('notes:',(T.notes||[]).slice(0,14).join(' | '));}
