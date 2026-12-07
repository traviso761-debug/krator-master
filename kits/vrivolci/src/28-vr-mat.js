// ================================================================= VRIVOLCI MATERIALS: library bindings & PBR tuning
for(const k of ['plain','brass','bone','flag','stone','wood','sand','room']){
 const m=MAT[k],T=SV_LIBTEX[k],fam=SV_LIB[k],L=fam&&KMAT.mode==='lib'?KMAT.packed(KIT.pack,fam):null;
 if(m&&T&&L){
  TILE[k]=L.scale[0];
  m.map=T.map;
  m.normalMap=T.normalMap||null;
  m.roughnessMap=T.roughnessMap||null;
  if(m.normalMap){const ns=L.normalScale==null?1:L.normalScale;m.normalScale.set(ns,ns);}
  m.userData.lib=L;
  matHook(m,'lib'+KMAT.libKey(L),sh=>KMAT.libHooks(sh,L));
 }
}
for(const k of ['tartan','flag']){
 const m=MAT[k];
 if(m){m.side=THREE.DoubleSide;m.roughness=.86;m.needsUpdate=true;}
}
if(MAT.basalt){MAT.basalt.roughness=.66;MAT.basalt.metalness=.05;}
if(MAT.travertine){MAT.travertine.roughness=.76;}
if(MAT.ironstone){MAT.ironstone.roughness=.74;}
if(MAT.rammed){MAT.rammed.roughness=.88;}
if(MAT.cedar){MAT.cedar.roughness=.74;}
if(MAT.thatch){MAT.thatch.roughness=.92;}
if(MAT.chitin){MAT.chitin.roughness=.38;MAT.chitin.metalness=.12;}
if(MAT.bronze){MAT.bronze.roughness=.34;MAT.bronze.metalness=.74;}
if(MAT.bronzeCast){MAT.bronzeCast.roughness=.40;MAT.bronzeCast.metalness=.68;}
if(MAT.gold){MAT.gold.roughness=.25;MAT.gold.metalness=.85;}
if(MAT.iron){MAT.iron.roughness=.48;MAT.iron.metalness=.60;}
