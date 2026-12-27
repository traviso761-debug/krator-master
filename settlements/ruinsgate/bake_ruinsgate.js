// node settlements/ruinsgate/bake_ruinsgate.js [--check] [--keys]: Ruinsgate's records for Godot (settlements/ruinsgate/PLAN.md
// section 4). RG_SITE.make (src/40-rg-site.js, core/camp) on the baked ground (godot/data/ruinsgate/ground.json), written as
// plain records to godot/data/ruinsgate/ruinsgate-laid.json in Esper's laid-town shape: the lots (the post's and the serai's
// kit pieces, the divers' tents, each with its kit), the camps, the cisterns, the overlook megalith, the muster, the sever
// record and the census. --check fails when the written file differs; --keys prints each kit's pieces (the subset packs').
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./rg-load.js');
const OUT=path.join(L.ROOT,'godot','data','ruinsgate','ruinsgate-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const T=L.make();
const lot=r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v|0,civic:!!r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
 w:r2(r.w),d:r2(r.d),h:r2(r.h||L.DIMS[r.key].h),district:r.district||'camp'},r.role?{role:r.role}:{},r.camp?{camp:r.camp}:{});
// the town's zone for Esper's desert and minimap: the convex hull of every lot's corners, 12 m out from its centroid
const zoneOf=ls=>{const P=[];for(const l of ls){const c=Math.cos(l.ry),s=Math.sin(l.ry);for(const [u,v] of [[-1,-1],[1,-1],[1,1],[-1,1]])P.push([l.x+u*l.w/2*c+v*l.d/2*s,l.z-u*l.w/2*s+v*l.d/2*c]);}
 P.sort((a,b)=>a[0]-b[0]||a[1]-b[1]);const cr=(o,a,b)=>(a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0]);const lo=[],hi=[];
 for(const p of P){while(lo.length>1&&cr(lo[lo.length-2],lo[lo.length-1],p)<=0)lo.pop();lo.push(p);}
 for(const p of P.slice().reverse()){while(hi.length>1&&cr(hi[hi.length-2],hi[hi.length-1],p)<=0)hi.pop();hi.push(p);}
 const H=lo.slice(0,-1).concat(hi.slice(0,-1)),cx=H.reduce((s,p)=>s+p[0],0)/H.length,cz=H.reduce((s,p)=>s+p[1],0)/H.length;
 return {centre:[r2(cx),r2(cz)],zone:H.map(p=>{const d=Math.hypot(p[0]-cx,p[1]-cz)||1;return [r2(p[0]+(p[0]-cx)/d*12),r2(p[1]+(p[1]-cz)/d*12)];})};};
const ZN=zoneOf(T.lots.map(lot).concat(T.tents.map(lot)));
const laid={centre:ZN.centre,zone:ZN.zone,format:'krator-laid-town',version:1,site:'ruinsgate',from:'settlements/ruinsgate/src/40-rg-site.js',
 frame:'metres east (x) and south (z) of the severed Arckibuz\'s centre at px '+L.META.px.join(',')+'; y metres above sea level',
 ground:'godot/data/ruinsgate/ground.json',census:T.census,lots:T.lots.map(lot).concat(T.tents.map(lot)),ways:[],
 camps:T.camps.map(c=>Object.assign({},c,{y:r2(c.y)})),
 cisterns:T.cisterns.map(c=>Object.assign({},c,{y:r2(c.y)})),cistern_litres:Math.round(T.cistern_litres),
 megalith:Object.assign({},T.megalith,{y:r2(T.megalith.y),yaw:r4(T.megalith.yaw)}),muster:T.muster,sever:T.sever,notes:T.notes};
if(process.argv.includes('--keys')){const by={};for(const q of laid.lots)(by[q.kit]=by[q.kit]||new Set()).add(q.key);
 for(const k of Object.keys(by).sort())console.log(k+' '+[...by[k]].sort().join(','));process.exit(0);}
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/ruinsgate/ruinsgate-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/ruinsgate/ruinsgate-laid.json: '+T.lots.length+' kit pieces, '+T.tents.length+' tents in '+T.camps.length+' camps, '+
 T.cisterns.length+' tanks ('+Math.round(T.cistern_litres/1000)+' m3); census '+T.census.total);
