/* TARGET: bandits - the Black Ninth's furnishing pass (dist/xanadu-bandits.html; kits/xanadu/PLAN-BANDITS.md, XB4). [draw]. The
   Atitlan houses' pass (targets/atitlan/94a) on this page's jobs: every hollow house (88zg: the record's interior, 88ze
   XBMOD.interior, drawn round its planned storeys, or the tent's and the cells' explicit rooms; VHOLLOW.jobs, one a placement) is
   instantiated where it stands, its rooms' windows replaced by the ones the slots really drew, furnished from the master catalog
   (KratorFurniture: the xanadu culture through its chain) with the residence rule checked (a bed, food and a chest for each
   household; three seeds tried), and built into one batch. Each piece is registered in core/tags (KTAGS.page) before the batch is
   drawn; the rooms' floors and stairs go into core/walk.
   window._interiors: {on, houses, rooms, pieces, retries, residenceFails, dropped, units}: the units (a house: its levels, its
   inside ladders) are what tools/asbuilt/adapters/xanadu-bandits.js reads, with the rooms (window._xbRooms). */
(function(){
 const S={on:false,houses:0,rooms:0,pieces:0,retries:0,residenceFails:[],dropped:[],units:[]};window._interiors=S;window._xbRooms=[];
 if(!VERN.interiors||typeof KratorFurniture==='undefined'||typeof KratorInteriors==='undefined'||!VHOLLOW.jobs.length)return;
 S.on=true;KratorFurniture.setDetail&&KratorFurniture.setDetail(.5);
 /* the furniture's edges bevelled (Travis, 2026-12-21: "apply some beveling on this furniture"): the catalog's export form
    (core/catalog/krator-furniture-core.js, "THE EXPORT FORM"), set on this page only, so no other page's furniture moves. The
    bevel in metres by family: soft goods rounder, stone and plaster broad, wood fine, metal finest, glass and glow none;
    a part thinner than four bevels stays plain */
 const XB_BEVEL={cloth:.03,rope:.015,hide:.025,fur:.03,leather:.02,reed:.015,thatch:.02,wicker:.01,
  stone:.02,plaster:.02,concrete:.02,jade:.012,terracotta:.015,ceramic:.01,tile:.01,obsidian:.008,roof:.02,dome:.02,
  wood:.012,plank:.012,mahogany:.012,lacquer:.01,bamboo:.008,bark:.012,bone:.008,antler:.008,shell:.006,nacre:.006,
  metal:.005,bronze:.005,gold:.005,rust:.006,plastic:.008,skin:.01};
 KratorFurniture.setForm&&KratorFurniture.setForm({chamfer:f=>XB_BEVEL[f]==null?0:XB_BEVEL[f]});
 const IX=KratorInteriors,batch=KratorFurniture.batch({indexed:true}),adapter=IX.runtimeAdapter(KratorFurniture,batch),build0=adapter.build;
 let curParent=null;
 adapter.build=function(p,room){const E=KratorFurniture.FURN_BY_KEY[p.key]||{},t={setting:'room'};
  if(E.culture)t.culture=E.culture;if(E.tier)t.tier=E.tier;if(room&&room.id!=null)t.room=String(room.id);
  KTAGS.page.add({prefix:'ixf','class':'furniture',kind:E.type||null,key:p.key,name:E.name||null,parent:curParent,
   at:[p.x,p.y||0,p.z],ry:p.ry||0,size:E.w?[E.w,E.d,E.h]:undefined,tags:t,frag:'94b-xabandits-furnish.js'});
  return build0.call(this,p,room);};
 /* a drawn window belongs to a room when it stands on one of the room's walls (within 0.45 m) and inside its storey (95i's rule) */
 const segD=(p,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],L2=dx*dx+dz*dz,t=L2?Math.max(0,Math.min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/L2)):0;return Math.hypot(p[0]-a[0]-dx*t,p[1]-a[1]-dz*t);};
 const patch=(R,J)=>{const P=R.poly,win=[];
  for(const o of J.ops){const y0=J.y+o.y0,y1=J.y+o.y1;if(y1<=R.y+.2||y0>=R.y+R.h-.2)continue;
   let best=1e9,bi=-1;for(let i=0;i<P.length;i++){const d=segD(o.at,P[i],P[(i+1)%P.length]);if(d<best){best=d;bi=i;}}
   if(best>.45)continue;const a=P[bi],b=P[(bi+1)%P.length],L=Math.hypot(b[0]-a[0],b[1]-a[1]),t=((o.at[0]-a[0])*(b[0]-a[0])+(o.at[1]-a[1])*(b[1]-a[1]))/(L*L);
   const tt=Math.max(0,Math.min(1,t));win.push({at:[a[0]+(b[0]-a[0])*tt,a[1]+(b[1]-a[1])*tt],w:o.w,sill:Math.max(0,y0-R.y),h:Math.min(y1,R.y+R.h)-Math.max(y0,R.y)});}
  const R2=IX.normRoom(Object.assign({},R.src,{windows:win}));['setItem','setBody','explicit','level'].forEach(k=>{if(R[k]!==undefined)R2[k]=R[k];});return R2;};
 /* every string (and key) that starts with the plan's prefix, through the instance's plain objects (the item it was made from skipped) */
 const relabel=(o,from,to)=>{const seen=new Set(),f=s=>typeof s==='string'&&s.startsWith(from)?to+s.slice(from.length):s;
  const walk=v=>{if(!v||typeof v!=='object'||seen.has(v)||v.isObject3D||ArrayBuffer.isView(v))return;seen.add(v);
   if(Array.isArray(v)){for(let i=0;i<v.length;i++){v[i]=f(v[i]);walk(v[i]);}return;}
   if(v instanceof Map||v instanceof Set)return;
   for(const k of Object.keys(v)){if(k==='setItem'||k==='item')continue;const nk=f(k),x=f(v[k]);if(nk!==k)delete v[k];v[nk]=x;walk(x);}};
  walk(o);return o;};
 VHOLLOW.jobs.forEach((J,i)=>{
  const id='xbh.'+i,reg=REG[J.r0];curParent=reg&&typeof VSHEET_REG_ID!=='undefined'&&VSHEET_REG_ID.has(reg)?VSHEET_REG_ID.get(reg):null;
  /* planned with the drawn plan's prefix (69e vnIxStructure: 'local.'): the planner seeds its picks (which wall takes the stair) from
     the rooms' ids, so another prefix plans another house than the one drawn (the as-built read found the stairs mirrored, 2026-12-09);
     then every id is renamed to this house's own, and the walk registered under them */
  let inst;try{inst=relabel(IX.sets.instantiate(J.item,J.x,J.z,J.ry,{baseY:J.y,register:false,seed:0,prefix:'local.'}),'local.',id+'.');
   if(IX.walk&&KWALK)inst.walkRecords=IX.walk.register(inst,KWALK,{tag:'interior:'+id});}
  catch(e){reportErr('bandits interior '+J.item.key+': '+(e&&e.message||e));return;}
  inst.buildings.forEach(B=>(B.report.dropped||[]).forEach(d=>S.dropped.push(id+': '+d.kinds.join('+')+' ('+d.why+')')));
  /* a body's upper outside doors (88ze exits: an upper storey's door slots, which the planner leaves to its ground level): each to the
     room on its level whose wall holds it (within 0.6 m), a way out like a street door, so the furniture keeps it clear */
  {const c=Math.cos(J.ry||0),s=Math.sin(J.ry||0),T=p=>[J.x+p[0]*c+p[1]*s,J.z-p[0]*s+p[1]*c];
   for(const b of J.item.bodies)for(const e of b.exits||[]){const at=T(e.at);let best=null,bd=1e9;
    for(const R of inst.rooms){if(R.setBody!==b.id||(R.level|0)!==e.level)continue;for(let k=0;k<R.poly.length;k++){const d=segD(at,R.poly[k],R.poly[(k+1)%R.poly.length]);if(d<bd){bd=d;best=R;}}}
    if(!best||bd>.6){reportErr('bandits interior '+J.item.key+': exit '+e.id+' on no room wall');continue;}
    const D={id:e.id,at,w:e.w,to:'street',swing:'in',hinge:'left'};best.doors.push(D);if(best.src&&best.src.doors&&best.src.doors!==best.doors)best.src.doors.push(D);S.exits=(S.exits||0)+1;}}
  inst.rooms=inst.rooms.map(R=>{try{return patch(R,J);}catch(e){return R;}});
  /* nothing stands over an inside stair's well: the placer can set a piece on the upper room's open hole (the as-built read found a
     chest there, 2026-12-09), so a piece whose foot is over a stair's run (0.1 m round it) in the room it rises into is taken out
     before the residence audit, which then retries the seed if the household lost its bed, food or chest */
  const wells={};inst.buildings.forEach(B=>(B.stairs||[]).forEach(s=>{if(s.rooms&&s.rooms[1]&&s.foot&&s.top)(wells[s.rooms[1]]=wells[s.rooms[1]]||[]).push(s);}));
  const overWell=(s,x,z)=>{const dx=s.top[0]-s.foot[0],dz=s.top[1]-s.foot[1],L=Math.hypot(dx,dz)||1,u=((x-s.foot[0])*dx+(z-s.foot[1])*dz)/L,v=Math.abs((x-s.foot[0])*dz-(z-s.foot[1])*dx)/L;
   return u>-.1&&u<L+.1&&v<(s.w??1)/2+.1;};
  const clearWells=(R,P)=>{const W=wells[R.id];if(W&&P&&P.placements)P.placements=P.placements.filter(p=>{const o=W.some(s=>overWell(s,p.x,p.z));if(o)S.overWell=(S.overWell||0)+1;return!o;});return P;};
  let plans={},res={fails:[]},seed=0;
  for(let att=0;att<3;att++){plans={};inst.rooms.forEach(R=>{plans[R.id]=clearWells(R,IX.furnishRoom(R,adapter,{seed}));});
   res=IX.sets.auditResidence(inst,plans);if(!res.fails.length)break;seed+=101;S.retries++;}
  let n=0;inst.rooms.forEach(R=>{const P=plans[R.id];IX.buildRoom(P,adapter,R);n+=P.placements.length;
   window._xbRooms.push({id:R.id,house:id,item:J.item.key,kind:R.kind,poly:R.poly,y:R.y,h:R.h,area:R.area,level:R.level,
    doors:(R.doors||[]).map(d=>({at:d.at,w:d.w,to:d.to||null,id:d.id||null})),pieces:P.placements.length,
    placed:P.placements.map(p=>({key:p.key,x:p.x,y:p.y||R.y,z:p.z,ry:p.ry||0,w:p.w,d:p.d}))});});
  if(res.fails.length)S.residenceFails=S.residenceFails.concat(res.fails);
  S.houses++;S.rooms+=inst.rooms.length;S.pieces+=n;
  const lv=[];J.levels.slice().sort((a,b)=>a.y-b.y).forEach(L=>{const y=J.y+L.y;if(!lv.length||Math.abs(lv[lv.length-1].y-y)>.5)lv.push({y,h:L.h});});
  S.units.push({id,key:J.item.key,name:J.item.name,x:J.x,z:J.z,ry:J.ry,y:J.y,levels:lv,rooms:inst.rooms.length,pieces:n,
   stairs:inst.buildings.reduce((a,B)=>a.concat((B.stairs||[]).map(s=>({foot:s.foot,top:s.top,y0:s.y0,y1:s.y1,w:s.w,kind:s.kind,rooms:s.rooms}))),[])});});
 curParent=null;
 const grp=new THREE.Group();grp.name='interiors-furniture';grp.userData.inspectLabel='Furniture (interiors)';scene.add(grp);
 batch.flush(grp).traverse(m=>{if(!m.isMesh)return;m.userData.inspectLabel='furniture (catalog)';m.userData.interiors=true;});
 /* the hollow houses' leaves are unlocked doors into their rooms (the sheet's doors check: every other door locked) */
 window._hollowDoors=KDOOR.list.filter(d=>!d.locked).length;
})();
