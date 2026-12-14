/* ================================================================= 94f. LAKE PIRATES FURNISHING PASS
   [draw]. Furnishes the rooms of every Lake Reaver and Bargewrecker house drawn on dist/highlands-lake-pirates.html (88r's HLF_JOBS: the house's
   interior item from HLFR_MOD.interior, placed where the sheet put the house) through KratorInteriors and KratorFurniture,
   as the Vernacular's modular sheet does (kits/iziz-vernacular/targets/modular/94m-vsheet-furnish.js): each room furnished
   to the residence rule (three tries on the seed), every piece registered in KTAGS.page under its house's record, the walk
   floors registered for core/walk. window._interiors reports the pass (verify.py reads it). */
(function(){
 const S={on:false,total:0,done:0,rooms:0,pieces:0,residenceFails:0,residenceFailList:[]};
 if(typeof KratorFurniture==='undefined'||typeof KratorInteriors==='undefined'||!HLF_JOBS.length){window._interiors=S;return;}
 S.on=true;
 const IX=KratorInteriors,batch=KratorFurniture.batch({indexed:true}),adapter=IX.runtimeAdapter(KratorFurniture,batch);
 const build0=adapter.build;
 let curParent=null;
 adapter.build=function(p,room){
  const E=KratorFurniture.FURN_BY_KEY[p.key]||{},t={setting:'room'};
  if(E.culture)t.culture=E.culture;if(E.tier)t.tier=E.tier;if(room&&room.id!=null)t.room=String(room.id);
  KTAGS.page.add({prefix:'ixf','class':'furniture',kind:E.type||null,key:p.key,name:E.name||null,parent:curParent,
   at:[p.x,p.y||0,p.z],ry:p.ry||0,size:E.w?[E.w,E.d,E.h]:undefined,tags:t,frag:'94f-lp-furnish.js'});
  return build0.call(this,p,room);
 };
 HLF_JOBS.forEach(function(J,i){
  const id='lp.'+J.key+'.'+i,reg=REG[J.r0];
  curParent=reg&&LP_REG_ID.has(reg)?LP_REG_ID.get(reg):null;
  const inst=IX.sets.instantiate(J.item,J.x,J.z,J.ry,{baseY:J.y,register:false,seed:0,prefix:id+'.',walk:KWALK,walkTag:'interior:'+id});
  S.total++;S.rooms+=inst.rooms.length;
  /* a tower's storeys are joined by a ladder fixture in each (88p): tools/asbuilt's reach check climbs them as [lower, upper]
     pairs in window.__ASB_STAIRS, which only its init script defines */
  if(Array.isArray(window.__ASB_STAIRS)){
   const L=inst.rooms.map(function(R){const f=(R.fixtures||[]).find(function(q){return q.kind==='ladder';});return f?{R,f}:null;}).filter(Boolean);
   L.forEach(function(a){L.forEach(function(b){if(b.R.y>a.R.y+.5&&Math.hypot(a.f.x-b.f.x,a.f.z-b.f.z)<1)window.__ASB_STAIRS.push([a.R.id,b.R.id,'ladder']);});});
  }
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
 if(typeof KIT!=='undefined'&&KIT.meshes&&KIT.meshes.hlf_box_ladder)KIT.meshes.hlf_box_ladder.userData.probeSkip=true;   /* the towers' ladders are fixtures, not walls */
 window._hollowDoors=KDOOR.list.filter(function(d){return !d.locked;}).length;   /* the leaves into furnished rooms open (sheet_verify's doors assert) */
 window._interiors=S;
})();
