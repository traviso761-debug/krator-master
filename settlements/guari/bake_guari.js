// node settlements/guari/bake_guari.js [--check]: Guari's layout for Godot (stage G6a, settlements/guari/PLAN.md section 4).
// GU_TOWN.make (src/40-gu-town.js, core/city) on the baked ground (godot/data/guari/ground.json) with the canchas' footprints,
// written as plain records to godot/data/guari/guari-laid.json: the compounds (each its kind, variant, bench and people), the
// fixed pieces (the huaca, the Four Benches' halls), the ways (the cancha lanes among them), the roads' ends, the extras (the
// tollhouse), outside the town the canals (segments with their water's level), the terraces and the storehouses, the spring
// (its house, its canal down the north road, the plaza's basin), the census; G6c: the roads out and the hamlets
// (src/42-gu-country.js: core/world's ROADS, core/hamlet).
// --check makes it again and fails when the written file differs.
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./gu-load.js');
const OUT=path.join(L.ROOT,'godot','data','guari','guari-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const X=L.make(),C=L.country(X);
const laid={format:'krator-laid-town',version:1,from:'settlements/guari/src/40-gu-town.js',
 frame:'metres east (x) and south (z) of Guari\'s seat (px '+L.META.px.join(',')+'); y metres above sea level (the ground under the record)',
 ground:'godot/data/guari/ground.json',census:X.census,centre:X.centre,plaza:X.plaza,
 zone:X.zone.map(p=>[r2(p[0]),r2(p[1])]),
 lots:X.lots.map(r=>({id:r.id,kind:r.kind,key:r.key,v:r.v,cls:r.cls,bench:r.bench,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
  w:r2(r.w),d:r2(r.d),people:r.people})),
 fixed:X.fixed.map(f=>Object.assign({},f,{x:r2(f.x),z:r2(f.z),y:r2(f.y),yaw:r4(f.yaw)})),
 extras:X.extras.map(e=>Object.assign({},e,{x:r2(e.x),z:r2(e.z),y:r2(e.y),yaw:r4(e.yaw)})),
 canals:X.canals.map(c=>Object.assign({},c,{x:r2(c.x),z:r2(c.z),y:r2(c.y),yaw:r4(c.yaw),len:r2(c.len),level:r2(c.level)})),
 terraces:X.terraces.map(t=>Object.assign({},t,{x:r2(t.x),z:r2(t.z),y:r2(t.y),yaw:r4(t.yaw)})),
 stores:X.stores.map(q=>Object.assign({},q,{x:r2(q.x),z:r2(q.z),y:r2(q.y),yaw:r4(q.yaw)})),
 spring:X.spring?{house:Object.assign({},X.spring.house,{x:r2(X.spring.house.x),z:r2(X.spring.house.z),y:r2(X.spring.house.y),yaw:r4(X.spring.house.yaw),level:r2(X.spring.house.level)}),
  basin:Object.assign({},X.spring.basin,{x:r2(X.spring.basin.x),z:r2(X.spring.basin.z),y:r2(X.spring.basin.y),level:r2(X.spring.basin.level)})}:null,
 roads_out:C.roads.map(r=>Object.assign({},r,{pts:(r.pts||[]).map(p=>[r2(p[0]),r2(p[1]),r2(p[2])])})),
 hamlets:C.hamlets.map(h=>Object.assign({},h,{site:h.site&&{x:r2(h.site.x),z:r2(h.site.z)},link:h.link&&{x:r2(h.link.x),z:r2(h.link.z)},
  records:(h.records||[]).map(r=>Object.assign({},r,{x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),w:r2(r.w),d:r2(r.d)})),
  lanes:(h.lanes||[]).map(l=>Object.assign({},l,{pts:l.pts.map(q=>[r2(q[0]),r2(q[1])])}))})),
 country:C.census,
 dropped:X.dropped,
 ways:X.ways.map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 roads:X.roads.map(r=>({id:r.id,name:r.name,x:r2(r.x),z:r2(r.z),y:r2(r.y),to:r.to}))};
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/guari/guari-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/guari/guari-laid.json: '+laid.lots.length+' compounds ('+X.dropped.length+' dropped), '+laid.fixed.length+' fixed, '+
 laid.ways.length+' ways, '+laid.extras.length+' extras, '+laid.canals.length+' canal segments, '+laid.terraces.length+' terrace flights, '+laid.stores.length+' storehouses, '+laid.roads_out.length+' roads out, '+laid.hamlets.filter(h=>!h.error).length+' hamlets ('+C.census.people+' people); '+X.census.people+' people; '+(js.length>>10)+' KB');
