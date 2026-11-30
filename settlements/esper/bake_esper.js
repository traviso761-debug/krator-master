// node settlements/esper/bake_esper.js [--check]: Esper's layout for Godot (stage E0, settlements/esper/PLAN.md section 3).
// ES_TOWN.make (src/40-es-town.js, core/city) on the baked ground (godot/data/esper/ground.json) with the kits' boxes, written
// as plain records to godot/data/esper/esper-laid.json: the lots (each with its kit), the ways, the wall's runs and towers,
// the gates, the fields, the extras, the census. --check makes it again and fails when the written file differs.
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./es-load.js');
const OUT=path.join(L.ROOT,'godot','data','esper','esper-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const X=L.make();
const laid={format:'krator-laid-town',version:1,from:'settlements/esper/src/40-es-town.js',
 frame:'metres east (x) and south (z) of the pin px '+L.META.px.join(',')+'; y metres above sea level (the ground under the record)',
 ground:'godot/data/esper/ground.json',census:X.census,centre:X.centre,
 zone:X.zone.map(p=>[r2(p[0]),r2(p[1])]),
 lots:X.lots.map(r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v,cls:r.cls,civic:r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
  w:r2(r.w),d:r2(r.d),h:r2(r.h),people:r.people},r.damage?{damage:r.damage}:{})),
 dropped:X.dropped,
 ways:X.ways.map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 wall:X.wall.map(w=>({id:w.id,a:w.a.map(r2),b:w.b.map(r2),ya:r2(w.ya),yb:r2(w.yb),built:w.built,gate:w.gate})),
 towers:X.towers.map(t=>({id:t.id,x:r2(t.x),z:r2(t.z),y:r2(t.y),built:t.built})),
 gates:X.gates.map(g=>({id:g.id,name:g.name,x:r2(g.x),z:r2(g.z),y:r2(g.y),to:g.to,role:g.role})),
 fields:X.fields.map(f=>({id:f.id,x:r2(f.x),z:r2(f.z),y:r2(f.y),ry:r4(f.ry),w:f.w,d:f.d,crop:f.crop,burnt:f.burnt})),
 extras:X.extras.map(e=>Object.assign({},e,{x:r2(e.x),z:r2(e.z),y:r2(e.y)})),
 raiders:raiders()};
/* the raiders (stage E4): BOWL_TUNE.raiders' row for Esper with its outlaw template's appetite and shares, read from
   core/simulation (77-sim-6-outlaws.js), so the Godot town's raids and the region's outlaws are one band */
function raiders(){const rd=p=>fs.readFileSync(path.join(L.ROOT,p),'utf8');
 if(typeof globalThis.SIM==='undefined')globalThis.SIM={};
 (0,eval)(rd('core/simulation/77-sim-6-outlaws.js'));(0,eval)(rd('core/region/data/bowl-tune.js'));
 return BOWL_TUNE.raiders.filter(r=>r.of==='sq11desertw7').map(r=>{const t=SIM.OUTLAW_TEMPLATES[r.template];
  if(!t)throw new Error('no outlaw template '+r.template);
  return Object.assign(JSON.parse(JSON.stringify(r)),{templateName:t.name,bossTitle:t.bossTitle,wants:t.wants,fenceSell:t.fenceSell,
   bribeGoods:t.bribeGoods,tollShare:t.tollShare,maulShare:t.maulShare,strength:t.strength,ethos:t.ethos});});}
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/esper/esper-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/esper/esper-laid.json: '+laid.lots.length+' lots ('+X.dropped.length+' dropped), '+laid.ways.length+' ways, '+
 laid.wall.length+' wall runs, '+laid.fields.length+' plots, '+laid.extras.length+' extras; '+X.census.permanent+' permanent people; '+(js.length>>10)+' KB');
