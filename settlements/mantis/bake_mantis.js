// node settlements/mantis/bake_mantis.js [--check]: Mantis's layout for Godot (stage M0, settlements/mantis/PLAN.md section 3).
// MN_TOWN.make (src/40-mn-town.js, core/city) and MN_INCENSE.make (src/45-mn-incense.js, core/hamlet) on the baked ground
// (godot/data/mantis/ground.json) with the three kits' boxes, written as plain records to godot/data/mantis/mantis-laid.json:
// the lots (each with its kit, district and role; Resinmonger Estates' among them, district 'village'), the ways, the wall
// and its gates, the garden plots, the extras, the woodland patches, the estate's two settlements, its factor, its groves and
// trees, its lane and its books, the census. --check makes it again and fails when the written file differs.
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./mn-load.js');
const OUT=path.join(L.ROOT,'godot','data','mantis','mantis-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const X=L.make(),T=X.town,V=X.incense;
const lot=r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v,cls:r.cls,civic:r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
 w:r2(r.w),d:r2(r.d),h:r2(r.h),people:r.people,district:r.district},r.role?{role:r.role}:{},r.house?{house:r.house}:{},r.village?{village:r.village}:{});
const green=p=>({x:r2(p.village.green.x),z:r2(p.village.green.z),w:p.village.green.w,d:p.village.green.d,ry:r4(p.village.green.ry)});
const census=Object.assign({},T.census,{town:T.census.people,village:V.census.people,buildings:T.census.buildings+V.census.buildings,
 ring:L.TUNE_PLACE.ring.people,tune:L.TUNE_PLACE.people});
const laid={format:'krator-laid-town',version:1,site:'mantis',from:'settlements/mantis/src/40-mn-town.js, 45-mn-incense.js',
 frame:'metres east (x) and south (z) of the town\'s datum px '+L.META.px.join(',')+'; y metres above sea level (the ground under the record)',
 ground:'godot/data/mantis/ground.json',census,centre:T.centre,
 zone:T.zone.map(p=>[r2(p[0]),r2(p[1])]),
 lots:T.lots.map(lot).concat(V.lots.map(lot)),
 dropped:T.dropped,
 ways:T.ways.concat(V.lanes).map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 wall:T.wall.map(w=>Object.assign({id:w.id,a:w.a.map(r2),b:w.b.map(r2),ya:r2(w.ya),yb:r2(w.yb),built:w.built,gate:w.gate},w.wing?{wing:true}:{})),
 towers:T.towers.map(t=>({id:t.id,x:r2(t.x),z:r2(t.z),y:r2(t.y),built:t.built})),
 gates:T.gates.map(g=>({id:g.id,name:g.name,x:r2(g.x),z:r2(g.z),y:r2(g.y),to:g.to,role:g.role,port:g.port})),
 strand:{id:T.strand.id,name:T.strand.name,x:r2(T.strand.x),z:r2(T.strand.z),y:r2(T.strand.y)},
 fields:T.fields.map(f=>({id:f.id,x:r2(f.x),z:r2(f.z),y:r2(f.y),ry:r4(f.ry),w:f.w,d:f.d,crop:f.crop,burnt:f.burnt})),
 extras:T.extras.concat(V.extras).map(e=>Object.assign({},e,{x:r2(e.x),z:r2(e.z),y:r2(e.y)})),
 woodland:T.woodland,houses:T.houses,
 village:{id:V.id,name:V.name,holder:V.holder,x:r2(V.site.x),z:r2(V.site.z),y:r2(L.ground(V.site.x,V.site.z)),census:V.census,
  green:green(V.parts[0]),factor:V.factor,
  parts:V.parts.map(p=>({id:p.id,name:p.name,x:r2(p.x),z:r2(p.z),y:r2(L.ground(p.x,p.z)),r:p.r,census:p.census,green:green(p)})),
  crops:V.crops,window:V.window,tappers:V.tappers,yield:V.yield,lane:V.lane,books:V.books,
  groves:V.groves.map(g=>Object.assign({},g,{y:r2(g.y)})),trees:V.trees}};
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"').replace(/\},\{"grove"/g,'},\n{"grove"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/mantis/mantis-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/mantis/mantis-laid.json: '+laid.lots.length+' lots ('+T.dropped.length+' dropped), '+laid.ways.length+' ways, '+
 laid.wall.length+' wall runs, '+laid.fields.length+' plots, '+laid.extras.length+' extras, '+V.groves.length+' groves ('+V.trees.reduce((s,t)=>s+t.pts.length,0)+
 ' trees); '+census.town+' in the town, '+census.village+' in '+V.name+'; '+(js.length>>10)+' KB');
