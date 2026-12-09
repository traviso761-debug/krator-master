/* ================================================================= 94m. MODULAR SHEET FURNISHING PASS
   [draw]. Furnishes every hollow modular & fixed dwelling in VHOLLOW.jobs using KratorInteriors + KratorFurniture,
   registering placed furniture in KTAGS.page and unlocking interior walk blocks before 95-vsheet-doors.js runs. */
(function(){
 const S={on:false,total:0,done:0,rooms:0,pieces:0,residenceFails:0,residenceFailList:[]};
 if(!VERN.interiors||typeof KratorFurniture==='undefined'||typeof KratorInteriors==='undefined'||!VHOLLOW.jobs.length){
  window._interiors=S;return;
 }
 S.on=true;
 const IX=KratorInteriors,batch=KratorFurniture.batch({indexed:true}),adapter=IX.runtimeAdapter(KratorFurniture,batch);
 const build0=adapter.build;
 let curParent=null;
 adapter.build=function(p,room){
  const E=KratorFurniture.FURN_BY_KEY[p.key]||{},t={setting:'room'};
  if(E.culture)t.culture=E.culture;if(E.tier)t.tier=E.tier;if(room&&room.id!=null)t.room=String(room.id);
  KTAGS.page.add({prefix:'ixf','class':'furniture',kind:E.type||null,key:p.key,name:E.name||null,parent:curParent,
   at:[p.x,p.y||0,p.z],ry:p.ry||0,size:E.w?[E.w,E.d,E.h]:undefined,tags:t,frag:'94m-vsheet-furnish.js'});
  return build0.call(this,p,room);
 };
 VHOLLOW.jobs.forEach(function(J,i){
  const id='vmod.'+J.key+'.'+i,reg=REG[J.r0];
  curParent=reg&&VSHEET_REG_ID.has(reg)?VSHEET_REG_ID.get(reg):null;
  const inst=IX.sets.instantiate(J.item,J.x,J.z,J.ry,{baseY:J.y,register:false,seed:0,prefix:id+'.',walk:KWALK,walkTag:'interior:'+id});
  S.total++;S.rooms+=inst.rooms.length;
  let plans={},res={fails:[]},seed=0;
  for(let att=0;att<3;att++){
   plans={};inst.rooms.forEach(function(R){plans[R.id]=IX.furnishRoom(R,adapter,{seed});});
   res=IX.sets.auditResidence(inst,plans);if(!res.fails.length)break;seed+=101;
  }
  inst.rooms.forEach(function(R){const P=plans[R.id];IX.buildRoom(P,adapter,R);S.pieces+=P.placements.length;});
  if(res.fails.length){S.residenceFails+=res.fails.length;S.residenceFailList=S.residenceFailList.concat(res.fails);}
  S.done++;
 });
 curParent=null;
 const grp=new THREE.Group();grp.name='interiors-furniture';grp.userData.inspectLabel='Furniture (interiors)';
 scene.add(grp);
 const flushed=batch.flush(grp);
 flushed.traverse(function(m){if(!m.isMesh)return;KFURN.linearColours(m.geometry);m.userData.inspectLabel='furniture (catalog)';m.userData.interiors=true;});
 window._hollowDoors=KDOOR.list.filter(function(d){return !d.locked;}).length;
 window._interiors=S;
})();
