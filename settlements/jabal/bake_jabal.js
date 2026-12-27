// node settlements/jabal/bake_jabal.js [--check] [--keys]: Jabal's layout for Godot (settlements/jabal/PLAN.md section 7).
// JB_CITY.make (src/40-jb-city.js, core/city) on the baked ground (godot/data/jabal/ground.json) with the Dasri kit's boxes,
// written as plain records to godot/data/jabal/jabal-laid.json: the lots (each with its kit, district and role), the ways,
// the wall and the citadel's ring with their gates and towers, the date gardens, the extras (the mosque, the birkas, the
// guard's barracks, the bands' market pitch, the Hmm bridge: drawn by godot/jabal), the census. --check makes it again and
// fails when the written file differs; --keys prints the Dasri pieces the layout uses (the subset pack's --only list).
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./jb-load.js');
const OUT=path.join(L.ROOT,'godot','data','jabal','jabal-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const T=L.make();
const lot=r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v,cls:r.cls,civic:r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
 w:r2(r.w),d:r2(r.d),h:r2(r.h),people:r.people,holds:r.holds,district:r.district},r.role?{role:r.role}:{});
const laid={format:'krator-laid-town',version:1,site:'jabal',from:'settlements/jabal/src/40-jb-city.js',
 frame:'metres east (x) and south (z) of the souq px '+L.META.px.join(',')+'; y metres above sea level (the ground under the record)',
 ground:'godot/data/jabal/ground.json',census:T.census,centre:T.centre,citadel:T.citadel,
 zone:T.zone.map(p=>[r2(p[0]),r2(p[1])]),
 lots:T.lots.map(lot),dropped:T.dropped,
 ways:T.ways.map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 wall:T.wall.map(w=>Object.assign({id:w.id,a:w.a.map(r2),b:w.b.map(r2),ya:r2(w.ya),yb:r2(w.yb),built:w.built,gate:w.gate},w.brk?{brk:true}:{})),
 towers:T.towers.map(t=>Object.assign({id:t.id,x:r2(t.x),z:r2(t.z),y:r2(t.y),built:t.built,key:t.key,w:t.w,d:t.d},t.from?{from:t.from}:{})),
 gates:T.gates.map(g=>Object.assign({id:g.id,name:g.name,x:r2(g.x),z:r2(g.z),y:r2(g.y),to:g.to,role:g.role},g.port?{port:g.port}:{},g.from?{from:g.from}:{})),
 fields:T.fields.map(f=>({id:f.id,x:r2(f.x),z:r2(f.z),y:r2(f.y),ry:r4(f.ry),w:f.w,d:f.d,crop:f.crop,burnt:f.burnt})),
 extras:T.extras.map(e=>Object.assign({},e,{x:r2(e.x),z:r2(e.z),y:r2(e.y)},e.ry!=null?{ry:r4(e.ry)}:{},e.w!=null?{w:r2(e.w),d:r2(e.d)}:{}))};
if(process.argv.includes('--keys')){const k=new Set(laid.lots.map(q=>q.key));['ds_jabal_bazaar_gate','ds_jabal_corner_tower'].forEach(x=>k.add(x));
 console.log([...k].filter(x=>L.KIT[x]==='dasri').sort().join(','));process.exit(0);}
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/jabal/jabal-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/jabal/jabal-laid.json: '+laid.lots.length+' lots ('+T.dropped.length+' dropped), '+laid.ways.length+' ways, '+
 laid.wall.length+' wall runs, '+laid.towers.length+' towers, '+laid.fields.length+' gardens, '+laid.extras.length+' extras; '+
 T.census.people+' people (room for '+T.census.holds+'); '+(js.length>>10)+' KB');
