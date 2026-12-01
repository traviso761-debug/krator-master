// ================================================================= OPEN WORLD — the small streams' water on core/water (relief P3)
// [draw] A relief region's wet streams (region.json `streams`, 44-world-streams.js; 41 carves them and holds their water in
// WORLD.water) drawn as core/water's flow: each stream cut into pieces of about a kilometre (WORLD.streamPieces), and a
// piece's ribbon (WATER.flow + WATER.drawFlow, as 83-world-water.js draws the named rivers) built when the camera comes
// within NEAR of it and dropped when it is past FAR. Oidong's 1,116 wet streams run thousands of kilometres: drawn at
// load, as the named rivers are, they would be thousands of meshes. A ribbon's water is WORLD.streamWaterLine's: the
// carved ground at the stream's centre (its roughness under 90 m left out) plus 60 % of its depth, held from climbing
// downstream, 85 % of the bed's width, a point every 8 m.
// core/water keeps every flow it makes in WATER.surfaces (and has no way to take one out); a streamed piece is drawn,
// not a surface the world asks about (WORLD.water already answers for it), so it is taken back out at once, or the list
// would grow as the camera walks. START.pump drives STREAMW.update(ms); settle waits for STREAMW.pending().
// Needs 83-world-water.js before it (core/atmos bound).
var STREAMW;LATE.push(()=>{STREAMW=(function(){'use strict';
const scene=HOST.scene,camera=HOST.camera,NEAR=1800,FAR=2400,GC=2048,STEP=8;
/* white water from a 6 % fall, full at 30 %: core/water's band for a river (1.5 to 12 %) whitened nearly every stream, which
   run down slopes of a few percent */
const RAPIDS=[.06,.3];
const P=WORLD.streamPieces?WORLD.streamPieces():[],drawn=new Map(),stats={pieces:P.length,drawn:0,built:0,dropped:0,ms:0};
// the pieces in a grid of GC cells, each in every cell its circle touches
const G=new Map(),key=(i,j)=>(i+4096)*8192+(j+4096);
P.forEach((p,n)=>{for(let j=Math.floor((p.z-p.r)/GC);j<=Math.floor((p.z+p.r)/GC);j++)for(let i=Math.floor((p.x-p.r)/GC);i<=Math.floor((p.x+p.r)/GC);i++){
 const k=key(i,j);let a=G.get(k);if(!a){a=[];G.set(k,a);}a.push(n);}});
const dist=(p,x,z)=>Math.max(0,Math.hypot(p.x-x,p.z-z)-p.r);
// the pieces within NEAR of the camera not yet drawn, nearest first; the drawn ones past FAR dropped
let want=[];
function scan(){const x=camera.position.x,z=camera.position.z,seen=new Set();want=[];
 for(let j=Math.floor((z-NEAR)/GC);j<=Math.floor((z+NEAR)/GC);j++)for(let i=Math.floor((x-NEAR)/GC);i<=Math.floor((x+NEAR)/GC);i++){
  const a=G.get(key(i,j));if(!a)continue;for(const n of a){if(seen.has(n))continue;seen.add(n);if(!drawn.has(n)&&dist(P[n],x,z)<NEAR)want.push(n);}}
 want.sort((a,b)=>dist(P[a],x,z)-dist(P[b],x,z)||a-b);
 for(const n of [...drawn.keys()])if(dist(P[n],x,z)>FAR)drop(n);}
function build(n){const L=WORLD.streamWaterLine(P[n],STEP);if(L.pts.length<2){drawn.set(n,null);return;}
 const F=WATER.flow({name:'stream '+P[n].line+'.'+n,pts:L.pts,width:L.w,speed:L.v});
 if(WATER.surfaces[WATER.surfaces.length-1]===F)WATER.surfaces.pop();   /* drawn, not asked about: see the header */
 const D=WATER.drawFlow(F,Object.assign({shallow:0x557f74,deep:0x1f3a3e,roughness:.16,metalness:.06,envMapIntensity:.45,step:STEP,across:4,margin:1,origin:true,renderOrder:L.orderAfter?3:2,rapids:RAPIDS},L.endFade>0?{endFade:{len:L.endFade,keepFoam:false}}:{}));
 D.line=L;drawn.set(n,D);stats.built++;}
function drop(n){const D=drawn.get(n);drawn.delete(n);if(!D)return;scene.remove(D.mesh);D.mesh.geometry.dispose();D.material.dispose();stats.dropped++;}
// build for up to ms milliseconds (at least one piece a call while any is wanted)
function update(ms){if(!P.length)return;   /* the streams' pieces (the tarns: pscan, below) */const t0=performance.now();scan();
 let k=0;while(want.length&&(k===0||performance.now()-t0<ms)){build(want.shift());k++;}
 stats.ms=Math.round(performance.now()-t0);stats.drawn=[...drawn.values()].filter(Boolean).length;}
// the check (91's probe): every piece within NEAR drawn, and every drawn ribbon's water in its bed: at the stream's centre
// no more than 0.8 m under the ground (the ground's 13 m grain stands through it as stones) and under 3 m above it. With none near the camera, the nearest piece's water is read instead (not drawn).
// sunk: read the water 2 m lower (the negative)
function check(sunk){if(!P.length)return{ok:true,detail:'no wet streams in this region'};scan();
 const x=camera.position.x,z=camera.position.z,lines=[...drawn.values()].filter(Boolean).map(D=>D.line);let alt='';
 if(!lines.length){let b=0;for(let n=1;n<P.length;n++)if(dist(P[n],x,z)<dist(P[b],x,z))b=n;lines.push(WORLD.streamWaterLine(P[b],STEP));
  alt=' (none near the camera: the nearest piece, '+Math.round(dist(P[b],x,z))+' m off, read instead)';}
 let n=0,bad=0,first=null,culv=0;
 for(const L of lines)for(let i=0;i<L.pts.length;i+=6){const p=L.pts[i],g=WORLD.H(p[0],p[1]),y=p[2]-(sunk?2:0);n++;
  if(!(y>g-.8&&y<g+3)){if(y<g&&WORLD.Hland){const gl=WORLD.Hland(p[0],p[1]);if(g>gl+.3&&y>gl-.8){culv++;continue;}}   /* under a road's fill (the ground with the roads over the land
     without them, the water in the land's bed): a culvert (a track's level fill over the stream, 2026-11-17: pinnacle's band tracks cross wet streams on the micro-relief's land), counted, not a fault; never with the water standing over the road */
   bad++;first=first||[Math.round(p[0]),Math.round(p[1]),+(y-g).toFixed(2)];}}
 return{ok:want.length===0&&n>0&&bad===0,detail:P.length+' pieces of wet stream, '+stats.drawn+' drawn near the camera'+(want.length?', '+want.length+' WITHIN '+NEAR+' m NOT DRAWN':'')+alt+
  '; '+n+' points of their water, '+bad+' out of the bed'+(first?' (first at '+first[0]+','+first[1]+': '+first[2]+' m over the ground)':'')+(culv?', '+culv+' under a road (culverts)':'')};}
// THE TARNS (relief P7): each a core/water still surface at its level over its outline (WORLD.ponds), drawn within NEAR, dropped
// past FAR, taken back out of WATER.surfaces as a stream's piece is; the ground over the level hides it past the shore
const PO=WORLD.ponds?WORLD.ponds():[],pdrawn=new Map(),pdry=new Set();stats.ponds=PO.length;stats.pondsDrawn=0;stats.pondsDry=0;
/* a tarn's lowest drawn ground: the basin's cells (the trace's rows) sampled every 50 m. The trace fills its basins on the
   250 m land form; the drawn ground's own hills can stand over the whole basin (oidong-highrift's tarn 363: its level 2131.2,
   the drawn basin 2131.4 at its lowest), and such a tarn holds no water to draw: it is left out (stats.pondsDry) */
const SR=WORLD_DATA.meta&&WORLD_DATA.meta.streams;
function plow(p){if(p.lowDrawn)return p.lowDrawn;let b=[p.low[0],p.low[1],WORLD.H(p.low[0],p.low[1])];
 const raw=SR&&SR.ponds&&SR.ponds[p.id];if(raw&&typeof WSTREAMS!=='undefined'&&WSTREAMS.pondRows){const c=SR.cell,n=Math.max(1,Math.round(c/50));
  for(const [j,i0,i1] of WSTREAMS.pondRows(raw))for(let i=i0;i<=i1;i++)for(let b2=0;b2<n;b2++)for(let a=0;a<n;a++){
   const px=SR.x0+(i-.5+(a+.5)/n)*c,pz=SR.z0+(j-.5+(b2+.5)/n)*c,h=WORLD.H(px,pz);if(h<b[2])b=[px,pz,h];}}
 return(p.lowDrawn=b);}
function pscan(){const x=camera.position.x,z=camera.position.z;
 for(const p of PO){const d=Math.max(0,Math.hypot(p.x-x,p.z-z)-p.r),has=pdrawn.has(p.id);
  if(!has&&d<NEAR&&!pdry.has(p.id)&&!(p.level>plow(p)[2]+.2)){pdry.add(p.id);stats.pondsDry=pdry.size;continue;}
  if(!has&&d<NEAR&&!pdry.has(p.id)){const S=WATER.still({name:'tarn '+p.id,level:p.level,poly:p.poly});if(WATER.surfaces[WATER.surfaces.length-1]===S)WATER.surfaces.pop();
   pdrawn.set(p.id,WATER.drawStill(S,{color:0x2c4f52,roughness:.1,metalness:.08,envMapIntensity:.5}));}
  else if(has&&d>FAR){const D=pdrawn.get(p.id);pdrawn.delete(p.id);scene.remove(D.mesh);D.mesh.geometry.dispose();D.material.dispose();}}
 stats.pondsDrawn=pdrawn.size;}
const update0=update;
// a tarn's check: each drawn holds water over its lowest point (the ground there under its level)
function pcheck(sunk){let n=0,dry=0,first=null;for(const [id] of pdrawn){const p=PO[id],L=plow(p),g=WORLD.H(L[0],L[1]),y=p.level-(sunk?50:0);n++;if(!(y>g+.2)){dry++;first=first||p;}}
 return{n,dry,first,left:pdry.size};}
return{update:ms=>{update0(ms);pscan();},pending:()=>{if(!P.length)return 0;scan();return want.length;},
 check:sunk=>{const r=check(sunk),q=pcheck(sunk);r.ok=r.ok&&q.dry===0;r.detail+='; '+PO.length+' tarns, '+q.n+' drawn near the camera, '+q.dry+' with no water over their lowest point'+(q.first?' (tarn '+q.first.id+')':'')+(q.left?', '+q.left+' left out (their basin dry on the drawn ground)':'');return r;},
 stats:()=>Object.assign({},stats)};
})();});
