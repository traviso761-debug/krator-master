// ================================================================= TALOVOLCI MATERIALS: library bindings & PBR tuning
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
if(MAT.ashlar){MAT.ashlar.roughness=.78;}
if(MAT.marble){MAT.marble.roughness=.58;}
if(MAT.pantile){MAT.pantile.roughness=.68;}
if(MAT.slate){MAT.slate.roughness=.56;MAT.slate.metalness=.04;}
if(MAT.thatch){MAT.thatch.roughness=.92;}
if(MAT.oak){MAT.oak.roughness=.78;}
if(MAT.carvedWood){MAT.carvedWood.roughness=.72;}
if(MAT.bronze){MAT.bronze.roughness=.36;MAT.bronze.metalness=.72;}
if(MAT.bronzeCast){MAT.bronzeCast.roughness=.42;MAT.bronzeCast.metalness=.66;}
if(MAT.gold){MAT.gold.roughness=.26;MAT.gold.metalness=.84;}
if(MAT.iron){MAT.iron.roughness=.50;MAT.iron.metalness=.58;}
