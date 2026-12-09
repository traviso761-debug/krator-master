// ================================================================= SOUTHERN HIGHLANDS CLOUD-FOREST & PARAMO FLORA BAND: BUILD
// Runs SHIGH.build (coilbark, volute, crozier tree-fern, screwpine, groundsel, lobelia) and binds library detail maps so
// 100% of opaque flora materials carry real library textures.
window._flora=null;
if(TV_FLORA&&new URLSearchParams(location.search).get('flora')!=='0'){
 const t0=performance.now();
 try{
  const Lp=typeof KMAT!=='undefined'&&KMAT.mode==='lib'?KMAT.packed(KIT.pack,'f_plant'):null;
  if(Lp&&Lp.map&&typeof KHOOK!=='undefined'&&SHIGH.MAT){
   const Tp=KMAT.textures(Lp,{aniso:TEXANISO}),pgain=1/Math.max(.05,Math.pow(Lp.mean==null?.52:Lp.mean,2.2)),ptile=1/((Lp.scale&&Lp.scale[0])==null?.6:Lp.scale[0]);
   for(const mk of ['vcol','vsway','vhang']){
    const m=SHIGH.MAT[mk];
    if(!m||m.map)continue;
    m.map=Tp.map;
    KHOOK.add(m,'tv-bio-vdet',{
     uniforms:{uTvBioTile:{value:ptile},uTvBioGain:{value:pgain}},
     fragment:{
      head:'uniform float uTvBioTile;\nuniform float uTvBioGain;\n',
      at:[{at:'map_fragment',replace:'#ifdef USE_MAP\nvec4 texelColor=texture2D(map,vFlWP.xz*uTvBioTile)*.5+texture2D(map,(vFlWP.xy+vFlWP.zy)*.5*uTvBioTile)*.5;texelColor=mapTexelToLinear(texelColor);diffuseColor.rgb*=texelColor.rgb*uTvBioGain;\n#endif'}]
     }
    });
   }
  }
  const Ls=typeof KMAT!=='undefined'&&KMAT.mode==='lib'?KMAT.packed(KIT.pack,'f_fruitSkin'):null;
  if(Ls&&Ls.map&&typeof KHOOK!=='undefined'&&SHIGH.MAT&&SHIGH.MAT.solid&&!SHIGH.MAT.solid.map){
   const Ts=KMAT.textures(Ls,{aniso:TEXANISO}),sgain=1/Math.max(.05,Math.pow(Ls.mean==null?.58:Ls.mean,2.2)),stile=1/((Ls.scale&&Ls.scale[0])==null?.2:Ls.scale[0]);
   SHIGH.MAT.solid.map=Ts.map;
   KHOOK.add(SHIGH.MAT.solid,'tv-bio-sdet',{
    uniforms:{uTvSolTile:{value:stile},uTvSolGain:{value:sgain}},
    vertex:{
     head:'varying vec3 vTvSolWP;\n',
     at:[{at:'begin_vertex',after:'vec4 _tvSolP=vec4(transformed,1.0);\n#ifdef USE_INSTANCING\n_tvSolP=instanceMatrix*_tvSolP;\n#endif\nvTvSolWP=(modelMatrix*_tvSolP).xyz;'}]
    },
    fragment:{
     head:'varying vec3 vTvSolWP;\nuniform float uTvSolTile;\nuniform float uTvSolGain;\n',
     at:[{at:'map_fragment',replace:'#ifdef USE_MAP\nvec4 texelColor=texture2D(map,vTvSolWP.xz*uTvSolTile)*.5+texture2D(map,(vTvSolWP.xy+vTvSolWP.zy)*.5*uTvSolTile)*.5;texelColor=mapTexelToLinear(texelColor);diffuseColor.rgb*=texelColor.rgb*uTvBioGain;\n#endif'.replace('uTvBioGain','uTvSolGain')}]
    }
   });
  }
  SHIGH.IMPOSTORS=false;
  const out=SHIGH.build({R:TV_FLORA.R,quality:1.25});
  const speciesCounts={};
  if(out.bySpecies){
   for(const part of out.bySpecies.split(' ')){
    const kv=part.split(':');
    if(kv.length===2)speciesCounts[kv[0]]=+kv[1];
   }
  }
  const anchors=[
   {key:'coilbark',xs:[-68,-52],salt:9381},
   {key:'crozier',xs:[-28,-14],salt:9382},
   {key:'screwpine',xs:[24,38],salt:9383},
   {key:'groundsel',xs:[62,76],salt:9384}
  ];
  let addedHeroes=0;
  for(let i=0;i<anchors.length;i++){
   const a=anchors[i];
   if((speciesCounts[a.key]==null?0:speciesCounts[a.key])>=1)continue;
   const kb=BIO.kitBuilder('shigh',a.key);
   if(!kb)continue;
   for(let j=0;j<a.xs.length;j++){
    const ax=a.xs[j]+(KRAND.unit(KRAND.hash(a.salt,j,1))-.5)*2.5;
    const az=TV_FLORA.zMid+(KRAND.unit(KRAND.hash(a.salt,j,2))-.5)*7.0;
    if(TV_FLORA.mask(ax,az)<=0)continue;
    if(TV_FLORA.space&&TV_FLORA.space.query(ax,az,2.6).length>0)continue;
    BIO.fn.reseed(KRAND.hash(a.salt,j,3));
    const tr=kb.make(ax,0,az);
    BIO.fn.reseed(tr.seed*7919+17);
    kb.grow(tr,2);
    speciesCounts[a.key]=(speciesCounts[a.key]==null?0:speciesCounts[a.key])+1;
    addedHeroes++;
   }
  }
  const baked=BIO.bake();
  FRAME_HOOKS.push(()=>{
   camera.updateMatrixWorld();
   BIO.lodTick(camera);
  });
  window._flora={
   kit:'shighlands',
   trees:(out.trees||0)+addedHeroes,
   species:speciesCounts,
   under:out.under||{},
   instances:baked?baked.inst:0,
   records:TV_FLORA.tags?TV_FLORA.tags.records.length:0,
   spaceCount:TV_FLORA.regs.length,
   ms:Math.round(performance.now()-t0)
  };
 }catch(e){
  reportErr('flora '+(e.stack||e));
 }
}
