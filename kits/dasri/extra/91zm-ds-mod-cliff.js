// prefix: ds
/* ================================================================= DASRI: modular cliffside escarpment showcase (91zm, --modular)
   [web]. Runs right after 91z-ds-sheet.js (before 92-world.js's initial buildWorld) to sculpt a dedicated Navajo sandstone
   escarpment bench (DS_MOD_CLIFF) separated from DS_VIL_CLIFF by a 52 m flat desert valley, placing all 7 ds_mod_* modular
   building keys in cliff:true mode flush against solid rock, registering KDRAWN, KTAGS, KSPACE, and _dsSheet cliff records. */
const DS_MOD_CLIFF={
 x0:-236,x1:-94,z0:-340,z1:-278,
 ground(x,z){
  if(x<this.x0||x>this.x1||z<this.z0||z>this.z1)return 0;
  const crag=(KRAND.vnoise(x*.13,0,z*.13,913)-.5)*.45;
  /* Bench at y = 4.5 m (z in [-306..-291.5]), sheer sandstone cliff scarp rising sharply north of z = -306.0! */
  let h=0;
  if(z>-286.0)h=0;
  else if(z>-291.5){const t=(-286.0-z)/5.5;h=4.5*(t*t*(3-2*t));}
  else if(z>-306.0)h=4.5+crag*.08;
  else{const dIn=-306.0-z;h=Math.min(28.5,4.5+dIn*2.7+crag*.65);}
  const fx=Math.min(clamp((x-this.x0)/7,0,1),clamp((this.x1-x)/7,0,1));
  return h*fx;
 }
};

function dsBuildModCliffExtras(W){
 const S=window._dsSheet;
 if(!S||typeof dsCliffMesh!=='function'||typeof DASRI==='undefined')return;
 const mModCliff=dsCliffMesh(DS_MOD_CLIFF,1.4,0xc2865c);
 W.add(mModCliff);
 if(typeof KDRAWN!=='undefined')KDRAWN.add(KDRAWN.fromObject(mModCliff,{cell:3.0}));

 const modUrbCliffRecs=[
  {id:'cliff:mod:jrich', key:'ds_mod_jabal_rich',  x:-216.0, z:-298.4, ry:0, y:4.5, lo:-5.6, cliff:true, v:0},
  {id:'cliff:mod:jmid',  key:'ds_mod_jabal_mid',   x:-196.0, z:-301.1, ry:0, y:4.5, lo:-5.6, cliff:true, v:1},
  {id:'cliff:mod:jpoor', key:'ds_mod_jabal_poor',  x:-180.0, z:-301.8, ry:0, y:4.5, lo:-5.6, cliff:true, v:0},
  {id:'cliff:mod:cmix',  key:'ds_mod_caravan_mix', x:-160.0, z:-298.4, ry:0, y:4.5, lo:-5.6, cliff:true, v:2}
 ];
 const modVilCliffRecs=[
  {id:'cliff:mod:vrich', key:'ds_mod_vil_rich',    x:-139.0, z:-298.9, ry:0, y:4.5, lo:-5.6, cliff:true, v:0},
  {id:'cliff:mod:vmid',  key:'ds_mod_vil_mid',     x:-121.0, z:-299.8, ry:0, y:4.5, lo:-5.6, cliff:true, v:1},
  {id:'cliff:mod:vpoor', key:'ds_mod_vil_poor',    x:-106.5, z:-302.2, ry:0, y:4.5, lo:-5.6, cliff:true, v:0}
 ];
 const allModRecs=modUrbCliffRecs.concat(modVilCliffRecs);
 if(typeof dsRegisterCliffSite==='function'){
  allModRecs.forEach(r=>dsRegisterCliffSite(r,r.y||0,'Modular cliffside escarpment'));
 }

 const drawnUrb=DASRI.draw({id:'sheet-mod-jabal-cliff',records:modUrbCliffRecs},{
  scene:W,ground:DS_MOD_CLIFF.ground.bind(DS_MOD_CLIFF),seed:8951,
  label:'Modular Jabal cliff-locked towers'
 });
 const drawnVil=DASRI.draw({id:'sheet-mod-vil-cliff',records:modVilCliffRecs},{
  scene:W,ground:DS_MOD_CLIFF.ground.bind(DS_MOD_CLIFF),seed:8952,
  label:'Modular Dasri oasis cliff-locked dwellings'
 });

 S.modCliff={urb:drawnUrb,vil:drawnVil,recs:drawnUrb.recs.concat(drawnVil.recs)};
 if(S.jabalCliff&&Array.isArray(S.jabalCliff.recs))S.jabalCliff.recs.push(...drawnUrb.recs);
 if(S.vilCliff&&Array.isArray(S.vilCliff.recs))S.vilCliff.recs.push(...drawnVil.recs);

 if(typeof KSPACE!=='undefined'){
  const sp=KSPACE.create({cell:12});
  for(const r of allModRecs){
   const B=DS_BOX[r.key];if(!B)continue;
   const rad=Math.max(B.w,B.d)*.5;
   const hit=sp.query(r.x,r.z,rad).filter(q=>
    Math.abs((q.y||0)-(r.y||0))<2.8&&
    Math.abs(q.x-r.x)<(B.w+q.w)*.5-.4&&
    Math.abs(q.z-r.z)<(B.d+q.d)*.5-.4
   );
   if(hit.length&&Array.isArray(S.overlaps))S.overlaps.push(r.id+'<->'+hit[0].id);
   sp.insert({id:r.id,x:r.x,z:r.z,y:r.y||0,w:B.w,d:B.d},r.x,r.z,rad);
  }
 }
}

(function(){
 const dsPrevModBW=buildWorld;
 buildWorld=function(){
  const W=dsPrevModBW();
  try{dsBuildModCliffExtras(W);}catch(err){reportErr('dsModCliffExtras: '+(err.stack||err));}
  if(typeof nightRebuild==='function')nightRebuild();
  return W;
 };
})();
