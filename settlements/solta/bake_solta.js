// node settlements/solta/bake_solta.js [--check]: Solta's layout for Godot (stage S0, settlements/solta/PLAN.md section 3).
// SO_WORKS.make (src/40-so-works.js, core/city) on the baked ground (godot/data/solta/ground.json) with the Dasri kit's boxes,
// written as plain records to godot/data/solta/solta-laid.json: the lots (each with its kit and role), the ways, the ways out,
// the extras (the pans' sheds, wells and ricks, the loading yard, the quarry), the census. The pans themselves are the ground
// bake's (ground.json pans). --check makes it again and fails when the written file differs.
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./so-load.js');
const OUT=path.join(L.ROOT,'godot','data','solta','solta-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const X=L.make();
const laid={format:'krator-laid-town',version:1,site:'solta',from:'settlements/solta/src/40-so-works.js',
 frame:'metres east (x) and south (z) of the works yard px '+L.META.px.join(',')+'; y metres above sea level (the ground under the record)',
 ground:'godot/data/solta/ground.json',census:X.census,centre:X.centre,
 zone:X.zone.map(p=>[r2(p[0]),r2(p[1])]),
 lots:X.lots.map(r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v,cls:r.cls,civic:r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
  w:r2(r.w),d:r2(r.d),h:r2(r.h),people:r.people,role:r.role},r.seasonal?{seasonal:true}:{},r.holds?{holds:r.holds}:{})),
 dropped:X.dropped,
 ways:X.ways.map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 exits:X.exits.map(g=>({id:g.id,name:g.name,x:r2(g.x),z:r2(g.z),y:r2(g.y),to:g.to})),
 extras:X.extras.map(e=>Object.assign({},e,{x:r2(e.x),z:r2(e.z),y:r2(e.y)},e.key?{kit:L.KIT[e.key]||null}:{}))};
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/solta/solta-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/solta/solta-laid.json: '+laid.lots.length+' lots ('+X.dropped.length+' dropped), '+laid.ways.length+' ways, '+
 laid.extras.length+' extras; '+X.census.total+' people ('+X.census.seasonal+' seasonal); '+(js.length>>10)+' KB');
