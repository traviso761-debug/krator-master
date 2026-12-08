// tools/asbuilt/adapters/xanadu.init.js: runs before the page's own scripts on any page built on Xanadu's (settlements/xanadu
// build.py, its --kit targets: Erewhon, the Order houses on the Qiblai kit). Those pages plan and furnish their rooms through
// kits/interiors and keep only counts (89y-xa-interiors.js, kits/qiblai 89q5f qnFurnishRooms, 89q5s qnIxType), so this keeps a
// compact copy of each as it is made:
//   window.__ASB_SETS   [{key, x, z, ry, baseY, rooms:[room], plans:{roomId:[piece]}}]: KratorInteriors.sets.furnish, one per
//                       placed building (rooms and pieces in world metres)
//   window.__ASB_ROOMS  [{room, pieces, building, frame}]: every KratorInteriors.furnishRoom call (a room in whatever frame
//                       its caller planned it: world for the sheet and the sets, a building type's own for qnIxType)
//   window.__ASB_TYPES  [{key, rooms}]: KratorInteriors.planBuilding results (a type's rooms, its own frame)
// room: {id, building, kind, name, y, h, poly, doors:[{id, at, w, to}], level}; piece: {key, x, y, z, ry}.
// window.__ASB_CFG (asbuilt.py sets it from the adapter's `// asbuilt-keep:` line) may hold keep: a regex source on the
// building key or room id; nothing else is kept. The interiors core opens with
// `var KratorInteriors = (typeof KratorInteriors !== 'undefined' && KratorInteriors) || {}`, so it fills the object made here;
// the setters wrap each function as the core assigns it. The page runs exactly as it would: each wrapper calls the page's own.
(function(){'use strict';
 const C=window.__ASB_CFG||{},KEEP=C.keep?new RegExp(C.keep):null,ok=s=>!KEEP||KEEP.test(String(s||''));
 window.__ASB_SETS=[];window.__ASB_ROOMS=[];window.__ASB_TYPES=[];
 const R3=v=>v==null?v:Math.round(v*1000)/1000;
 const room=r=>({id:r.id,building:r.building,kind:r.kind,name:r.name||null,y:R3(r.y),h:R3(r.h),level:r.level||0,
  poly:(r.poly||[]).map(p=>[R3(p[0]),R3(p[1])]),doors:(r.doors||[]).map(d=>({id:d.id||null,at:[R3(d.at[0]),R3(d.at[1])],w:R3(d.w),to:d.to}))});
 // a planned stair (kits/interiors planBuilding's stairs): centre, dir (up), run, w, y0, y1; the probe leaves its faces out of
 // "shell inside" (K5)
 const stair=s=>({centre:[R3(s.centre[0]),R3(s.centre[1])],dir:s.dir?[R3(s.dir[0]),R3(s.dir[1])]:[1,0],run:R3(s.run||0),w:R3(s.w||1),y0:R3(s.y0),y1:R3(s.y1)});
 const piece=p=>({key:p.key,x:R3(p.x),y:R3(p.y==null?0:p.y),z:R3(p.z),ry:R3(p.ry||0)});
 function hook(obj,name,wrap){let f=obj[name];const W=g=>typeof g==='function'&&!g.__asb?Object.assign(wrap(g),{__asb:true}):g;
  Object.defineProperty(obj,name,{configurable:true,enumerable:true,get(){return f;},set(v){f=W(v);}});if(f)f=W(f);}
 const IX=window.KratorInteriors||{};
 hook(IX,'furnishRoom',f0=>function(R){const plan=f0.apply(this,arguments);
  try{if(R&&(ok(R.building)||ok(R.id)))window.__ASB_ROOMS.push({room:room(R),pieces:(plan&&plan.placements||[]).map(piece)});}catch(e){}
  return plan;});
 /* the plan's stairs and ladders join a room to the one above (rooms: [lower, upper], planner ids): kept as pairs so the
    reach check can climb them (the first governor's palace run left every upper storey cut off) */
 window.__ASB_STAIRS=[];const stairs=B=>{(B&&B.stairs||[]).forEach(s=>{if(s&&s.rooms&&s.rooms[0]&&s.rooms[1])window.__ASB_STAIRS.push([s.rooms[0],s.rooms[1],s.kind||'stair']);});};
 hook(IX,'planBuilding',f0=>function(){const B=f0.apply(this,arguments);
  try{if(B&&B.rooms)window.__ASB_TYPES.push({key:B.key||B.id||null,rooms:B.rooms.map(room)});stairs(B);}catch(e){}
  return B;});
 let sets=IX.sets||null;
 const wrapSets=S=>{if(S&&!S.__asbSets){hook(S,'furnish',f0=>function(item,x,z,ry,adapter,opt){const r=f0.apply(this,arguments);
   try{if(item&&ok(item.key)){const P={};Object.keys(r.plans||{}).forEach(k=>{P[k]=r.plans[k].placements.map(piece);});
    stairs(r.inst);window.__ASB_SETS.push({key:item.key,name:item.name||null,x,z,ry:ry||0,baseY:(opt&&opt.baseY)||0,rooms:r.inst.rooms.map(room),plans:P,stairs:(r.inst.stairs||[]).filter(s=>s&&s.centre).map(stair)});}}catch(e){}
   return r;});
  /* IX.sets.instantiate (the Iziz-lineage pages' hollow buildings, 95i): its buildings' stairs name the plan's rooms, which
     the instance may prefix; each is matched to the instance's room by id or by its id's end */
  hook(S,'instantiate',f0=>function(){const inst=f0.apply(this,arguments);
   try{const ids=(inst&&inst.rooms||[]).map(r=>r.id),full=x=>ids.includes(x)?x:ids.find(i=>i.endsWith('.'+x))||null;
    (inst&&inst.buildings||[]).forEach(B=>(B&&B.stairs||[]).forEach(s=>{if(!s||!s.rooms)return;const a=full(s.rooms[0]),b=full(s.rooms[1]);if(a&&b)window.__ASB_STAIRS.push([a,b,s.kind||'stair']);}));}catch(e){}
   return inst;});
  Object.defineProperty(S,'__asbSets',{value:true});}return S;};
 Object.defineProperty(IX,'sets',{configurable:true,enumerable:true,get(){return sets;},set(v){sets=wrapSets(v);}});
 if(sets)wrapSets(sets);
 window.KratorInteriors=IX;
})();
