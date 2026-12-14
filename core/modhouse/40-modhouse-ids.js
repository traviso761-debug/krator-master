/* ================================================================= CORE: stable ids for the sim, NPCs and quests (KMODHOUSE.exportHouse; PROPOSALS.md P2)
   [G data], opt-in. The naming rule and the export a town hands to the sim (sphere 03), to quests (04) and to Godot:
     a house      '<town sim_id>/<lot id>'                         KMODHOUSE.houseId (30-modhouse-lot.js)
     a room       '<house>/<body>.<room>'                          from the planner's own room id (kits/interiors names a room
                                                                   '<prefix><item key>.<body>.<kind>[n]': the prefix and key go)
     a fixture    '<room>/<need>.<n>'                              a required need of the room's programme (IX.PROGRAMS: bed,
                                                                   chest, hearth, food, ...), n its count in that need; an
                                                                   optional piece is '<room>/<kind>.<n>' after them
   Nothing is named by draw order: the fixtures come from the programme, and a furnished plan only fills them (its placements
   of one need sorted by key, then x, then z). So a rebuild, a reseeded furnishing or another catalogue keeps every id.

     KMODHOUSE.roomId(house, plannerRoomId, itemKey)   the room's stable id
     KMODHOUSE.exportHouse(H, o)   {id, kit, key, wealth, seed, world, signature, edits, meta, interior: {rooms, beds, work,
                                   stores, seats}, errors}
       o: IX (KratorInteriors: plans H.interior's rooms; without it the export has no rooms), E (the kit's engine: key, signature),
          plans ({planner room id: a furnishRoom plan}: fills the fixtures), holds (placement -> {cap_kg, cap_m3}: what a
          container holds, CARGO.md; a store container with none is an error, never a guess), meta ({town, district, trade, ...})
     KMODHOUSE.storeHolds(store, kg_m3)   what a store holds of a good: the sum over its containers of min(cap_kg, cap_m3 x density)
     KMODHOUSE.editLog(E, H, d) / replay(E, base, edits)   an edit that is kept: E.edit plus H.edits (the deltas by slot id, the
                                   house's save); replay redoes a house from {wealth, seed, id, world} and its edits
     KMODHOUSE.index(exports) / query(index, q) / queryOne(index, q, seed)   a quest names a house by a query
       q: {town, district, wealth, trade, kit, has: a room kind or a fixture need}; query returns the matching ids sorted; queryOne
       picks one order-free by seed. A quest written today finds its house after a rebuild because the ids are the lots'. */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 if(!KMH.houseId)(typeof require!=='undefined')&&require('./30-modhouse-lot.js');
 const WORK=new Set(['workstation','forge','anvil','counter','loom','kiln','press','bench','tool','altar']);
 const STORE_ROLES=new Set(['store','larder','pantry','sacks','pots','crates','bin','barrel','basket','cold','chest','cabinet','cupboard','trunk','locker','coffer','strongbox','wardrobe','footlocker']);
 function roomId(house,rid,key){let s=String(rid);const i=s.indexOf(key+'.');if(key&&i>=0)s=s.slice(i+key.length+1);return house+'/'+s;}
 const r3=x=>Math.round(x*1000)/1000;
 function holdsOf(o,p){const h=o.holds?o.holds(p):null;return h&&(h.cap_kg>0||h.cap_m3>0)?{cap_kg:+nz(h.cap_kg,0),cap_m3:+nz(h.cap_m3,0)}:null;}
 /* a placement's bucket: bed, seat, work, store or other */
 function bucket(p){const t=String(p.type||''),need=String(p.need||''),role=String(p.role||'');
  if(t==='bed'||need==='bed')return'beds';
  if(STORE_ROLES.has(role)||t==='storage'||need==='food'||need==='chest')return'stores';
  if(WORK.has(t)||WORK.has(need)||need==='hearth')return'work';
  if(t==='chair'||t==='stool'||t==='bench'||role==='seat')return'seats';
  return null;}
 function exportHouse(H,o){o=o||{};const E=o.E||null,id=String(H.id),errors=[];
  const out={id,kit:E?E.kitId||E.name:null,wealth:H.wealth,seed:H.seed,world:H.world,signature:E?E.signature(H):null,
   edits:(H.edits||[]).slice(),meta:Object.assign({},o.meta||{}),
   interior:{rooms:[],beds:[],work:[],stores:[],seats:[]},errors};
  const it=H.interior;if(!it||!o.IX)return out;out.key=it.key;
  const inst=o.IX.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'});
  const P=o.IX.PROGRAMS||{},plans=o.plans||{};
  const rooms=inst.rooms.slice().sort((a,b)=>a.id<b.id?-1:a.id>b.id?1:0);
  const byPlanner={};
  for(const R of rooms){const rid=roomId(id,R.id,it.key);byPlanner[R.id]=rid;}
  for(const R of rooms){const rid=byPlanner[R.id];
   out.interior.rooms.push({id:rid,kind:R.kind,level:R.level==null?0:R.level,y:r3(nz(R.y,0)),
    doors:(R.doors||[]).map(d=>({to:d.to==='street'?'street':byPlanner[d.to]||d.to})).sort((a,b)=>a.to<b.to?-1:a.to>b.to?1:0)});
   const prog=P[R.kind]||{},plan=plans[R.id],pl=plan?plan.placements.slice():[];
   const taken=new Set(),cnt={};
   const sortP=L=>L.sort((a,b)=>(a.key<b.key?-1:a.key>b.key?1:0)||(a.x-b.x)||(a.z-b.z));
   /* the programme's required needs: ids whether furnished or not */
   for(const req of prog.require||[]){const mine=sortP(pl.filter(p=>p.need===req.need));
    for(let n=0;n<(nz(req.n,1));n++){const p=mine[n]||null;if(p)taken.add(p);
     const f={id:rid+'/'+req.need+'.'+n,room:rid,need:req.need,planned:!!p};if(p)Object.assign(f,{key:p.key,at:[r3(p.x),r3(nz(p.y,0)),r3(p.z)]});
     const b=p?bucket(p):bucket({need:req.need,type:(req.types||[])[0],role:(req.roles||[])[0]});
     if(b==='stores'){f.containers=p?[{key:p.key,holds:holdsOf(o,p)}]:[];if(p&&!f.containers[0].holds)errors.push(f.id+': container '+p.key+' holds nothing (give it its holds, CARGO.md)');}
     if(b)out.interior[b].push(f);cnt[req.need]=n+1;}}
   /* optional pieces of a bucket after them */
   for(const p of sortP(pl.filter(p=>!taken.has(p)))){const b=bucket(p);if(!b)continue;const k=String(p.type||b);const n=nz(cnt[k],0);cnt[k]=n+1;
    const f={id:rid+'/'+k+'.'+n,room:rid,need:null,planned:true,key:p.key,at:[r3(p.x),r3(nz(p.y,0)),r3(p.z)]};
    if(b==='stores'){f.containers=[{key:p.key,holds:holdsOf(o,p)}];if(!f.containers[0].holds)errors.push(f.id+': container '+p.key+' holds nothing (give it its holds, CARGO.md)');}
    out.interior[b].push(f);}}
  for(const b of['beds','work','stores','seats'])out.interior[b].sort((a,c)=>a.id<c.id?-1:a.id>c.id?1:0);
  return out;}
 function storeHolds(s,kg_m3){let t=0;for(const c of s.containers||[]){const h=c.holds;if(!h)continue;t+=Math.min(h.cap_kg>0?h.cap_kg:Infinity,h.cap_m3>0?h.cap_m3*kg_m3:Infinity);}return t===Infinity?0:t;}
 function editLog(E,H,d){const N=E.edit(H,d);N.edits=(H.edits||[]).concat([JSON.parse(JSON.stringify(d))]);return N;}
 function replay(E,base,edits){let H=E.house(base);for(const d of edits||[])H=editLog(E,H,d);return H;}
 function index(exps){const I={houses:{},ids:[]};for(const x of exps){I.houses[x.id]=x;I.ids.push(x.id);}I.ids.sort();return I;}
 function hasThing(x,k){const R=x.interior;if(R.rooms.some(r=>r.kind===k))return true;
  for(const b of['beds','work','stores','seats'])if(R[b].some(f=>f.need===k||(f.id.split('/').pop().split('.')[0]===k)))return true;return false;}
 function query(I,q){q=q||{};const town=q.town==null?null:String(q.town)+'/';
  return I.ids.filter(id=>{const x=I.houses[id],m=x.meta||{};
   if(town&&id.indexOf(town)!==0)return false;
   for(const k of['district','trade'])if(q[k]!=null&&m[k]!==q[k])return false;
   if(q.wealth!=null&&x.wealth!==q.wealth)return false;if(q.kit!=null&&x.kit!==q.kit)return false;
   if(q.has!=null&&!hasThing(x,q.has))return false;return true;});}
 function queryOne(I,q,seed){const L=query(I,q);if(!L.length)return null;return L[Math.floor(KMH.u(seed>>>0,'quest:'+JSON.stringify(q),0)*L.length)];}
 Object.assign(KMH,{roomId,exportHouse,storeHolds,editLog,replay,index,query,queryOne});
 if(typeof module!=='undefined')module.exports=KMH;
})();
