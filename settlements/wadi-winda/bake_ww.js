// node settlements/wadi-winda/bake_ww.js [--check] [--keys]: W5's village for Godot (settlements/wadi-winda/PLAN.md section 4).
// WW_VILLAGE.make (src/40-ww-village.js on core/hamlet) on the baked ground, written as plain records to
// godot/data/wadi-winda/wadi-winda-laid.json in Esper's laid-town shape: the lots (Dasri pieces), the lanes as ways, the garden
// beds as fields (Esper's gardens draw them), the winter pitch and the census. --check fails when the written file differs;
// --keys prints the Dasri pieces the village uses (the subset pack's --only list).
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./ww-load.js');
const OUT=path.join(L.ROOT,'godot','data','wadi-winda','wadi-winda-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const T=L.make();
const lots=T.lots.map(r=>Object.assign({id:r.id,kit:'dasri',key:r.key,v:0,cls:r.cls,civic:r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),w:r2(r.w),d:r2(r.d),
 h:r2(r.h||L.DIMS[r.key].h),people:r.people,district:r.district},r.role?{role:r.role}:{},r.vacant?{vacant:true}:{}));
// the town's zone for Esper's desert and minimap: the convex hull of every lot's corners, 12 m out from its centroid
const zoneOf=ls=>{const P=[];for(const l of ls){const c=Math.cos(l.ry),s=Math.sin(l.ry);for(const [u,v] of [[-1,-1],[1,-1],[1,1],[-1,1]])P.push([l.x+u*l.w/2*c+v*l.d/2*s,l.z-u*l.w/2*s+v*l.d/2*c]);}
 P.sort((a,b)=>a[0]-b[0]||a[1]-b[1]);const cr=(o,a,b)=>(a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0]);const lo=[],hi=[];
 for(const p of P){while(lo.length>1&&cr(lo[lo.length-2],lo[lo.length-1],p)<=0)lo.pop();lo.push(p);}
 for(const p of P.slice().reverse()){while(hi.length>1&&cr(hi[hi.length-2],hi[hi.length-1],p)<=0)hi.pop();hi.push(p);}
 const H=lo.slice(0,-1).concat(hi.slice(0,-1)),cx=H.reduce((s,p)=>s+p[0],0)/H.length,cz=H.reduce((s,p)=>s+p[1],0)/H.length;
 return {centre:[r2(cx),r2(cz)],zone:H.map(p=>{const d=Math.hypot(p[0]-cx,p[1]-cz)||1;return [r2(p[0]+(p[0]-cx)/d*12),r2(p[1]+(p[1]-cz)/d*12)];})};};
const ZN=zoneOf(lots);
const laid={centre:ZN.centre,zone:ZN.zone,format:'krator-laid-town',version:1,site:'wadi-winda',from:'settlements/wadi-winda/src/40-ww-village.js',
 frame:'metres east (x) and south (z) of the village\'s well-head (px '+L.META.px.join(',')+'); y metres above sea level',
 ground:'godot/data/wadi-winda/ground.json',census:T.census,lots,
 ways:T.lanes.map(w=>({id:w.id,cls:'side',w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 fields:T.fields.map(f=>Object.assign({},f,{x:r2(f.x),z:r2(f.z),y:r2(f.y),ry:r4(f.ry)})),pitch:T.pitch,notes:T.notes};
if(process.argv.includes('--keys')){console.log('dasri '+[...new Set(lots.map(l=>l.key))].sort().join(','));process.exit(0);}
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/wadi-winda/wadi-winda-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/wadi-winda/wadi-winda-laid.json: '+lots.length+' buildings, '+laid.ways.length+' lanes, '+laid.fields.length+' beds; '+T.census.people+' people');
