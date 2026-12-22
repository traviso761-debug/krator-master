// node settlements/eidolon/bake_eidolon.js [--check] [--keys]: Eidolon's layout for Godot (settlements/eidolon/PLAN.md section 8).
// EID_TOWN.make (src/40-eid-town.js, core/city and core/camp) on the baked ground (godot/data/eidolon/ground.json) with the
// three vassal kits' and the Tents kit's boxes, written as plain records to godot/data/eidolon/eidolon-laid.json: the lots (the
// town's, each with its kit, quarter and role; the curtain's wall pieces, towers and gates; the faubourg's tents, each with its
// camp), the ways, the gates (as `portals`: Esper's town module draws a Dasri gate-house for every `gates` record), the camps,
// the census. --check makes it again and fails when the written file differs; --keys prints each kit's pieces the layout uses
// (the subset packs' --only lists, one line a kit).
'use strict';
const fs=require('fs'),path=require('path');
const L=require('./eid-load.js');
const OUT=path.join(L.ROOT,'godot','data','eidolon','eidolon-laid.json');
const r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;
const T=L.make();
const lot=r=>Object.assign({id:r.id,kit:L.KIT[r.key]||null,key:r.key,v:r.v|0,cls:r.cls||null,civic:!!r.civic,x:r2(r.x),z:r2(r.z),y:r2(r.y),ry:r4(r.ry),
 w:r2(r.w),d:r2(r.d),h:r2(r.h||L.DIMS[r.key].h),people:r.people|0,holds:r.holds|0,district:r.district},r.role?{role:r.role}:{},r.camp?{camp:r.camp}:{});
const lots=T.lots.map(lot).concat(T.curtain.map(lot)).concat(T.tents.map(t=>lot(Object.assign({district:'faubourg',cls:'camp.'+t.kind},t))));
const laid={format:'krator-laid-town',version:1,site:'eidolon',from:'settlements/eidolon/src/40-eid-town.js',
 frame:'metres along the Citadel\'s axes (x east, z south; turned '+L.META.yaw_deg+' deg from the map\'s) from its centre px '+L.META.px.join(',')+'; y metres above sea level',
 ground:'godot/data/eidolon/ground.json',census:T.census,centre:T.centre,curtain:T.curtainPoly,
 zone:T.zone.map(p=>[r2(p[0]),r2(p[1])]),lots,dropped:T.dropped,
 ways:T.ways.map(w=>({id:w.id,cls:w.cls,w:w.w,tag:w.tag,pts:w.pts.map(p=>[r2(p[0]),r2(p[1])])})),
 portals:T.gates.map(g=>({id:g.id,name:g.name,x:r2(g.x),z:r2(g.z),y:r2(g.y),to:g.to})),
 camps:T.camps.map(c=>Object.assign({},c,{x:r2(c.x),z:r2(c.z),y:r2(c.y)})),
 garrison:T.garrison.map(v=>({id:v.id,proto:v.proto,x:r2(v.x),z:r2(v.z),y:r2(v.y),ry:r4(v.ry)}))};
if(process.argv.includes('--keys')){const by={};for(const q of lots){(by[q.kit]=by[q.kit]||new Set()).add(q.key);}
 for(const k of Object.keys(by).sort())console.log(k+' '+[...by[k]].sort().join(','));process.exit(0);}
const js=JSON.stringify(laid,null,0).replace(/\},\{"id"/g,'},\n{"id"')+'\n';
if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
 console.log((old===js?'fresh':'STALE')+': godot/data/eidolon/eidolon-laid.json');process.exit(old===js?0:1);}
fs.writeFileSync(OUT,js);
console.log('wrote godot/data/eidolon/eidolon-laid.json: '+T.lots.length+' town lots ('+T.dropped.length+' dropped), '+T.curtain.length+' curtain pieces, '+
 T.tents.length+' tents in '+T.camps.length+' camps, '+laid.ways.length+' ways; '+T.census.walled+' walled, '+T.census.faubourg+' in the faubourg, '+
 T.census.citadel+' in the Citadel: '+T.census.town+'; '+(js.length>>10)+' KB');
