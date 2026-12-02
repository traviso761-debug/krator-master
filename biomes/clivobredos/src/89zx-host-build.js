// ================================================================= HOST — build
// The order a world follows: the southern highlands' pass (read in place: the cloud forest on the face, the paramo behind the lip), then the lungs'
// pass (72: the rings, the mouths, the bells, the breath meadows), then one bake. The trees keep off the lungs' lines and the collars (45: rootMask
// on KSPACE) and off the fall-out lawns' cores, so the lungs are the one thing that roots on the face's cliff (PLAN.md section 7).
window._biome=null;window._lungs=null;
(function(){const t0=performance.now(),Q=new URLSearchParams(location.search),q=Q.has('q')?+Q.get('q'):STN.q;
 if(Q.get('diet')==='0'&&typeof SHIGH!=='undefined')SHIGH.IMPOSTORS=false;
 if(typeof SHIGH!=='undefined'&&STN.shigh!==false){try{window._biome=SHIGH.build({R:TERR.R-150,quality:q});}catch(e){reportErr('shighlands (read in place): '+e.stack);}}
 /* THE CANOPY (the Bells): the hyperjungle read in place, its heroes inside 1.5 km, its far crowns as impostors; nothing roots on the face's rock (STN.rootRock) */
 if(typeof HYPERJUNGLE!=='undefined'&&STN.jungle){if(Q.get('diet')!=='0')Object.assign(HYPERJUNGLE.LOD,{tree:1200,sap:1800,floor:800,mid:1800,far:2600});
  /* the canopy stands on the ground as drawn (84: DRAWN_H, the 480-cell mesh the audit and the eye read): the hyperjungle places on BIO.terrainH,
     the land, which over the scarp's shoulders lies up to ~2 m above the drawn chords, so its floor cards hung in the air there (the stem audit:
     31 of 235 stem-held clumps off every structure). The host's ground is lent for the build only; the fauna's ticks read the land as before */
  const hostH=BIO.host.terrainH;if(typeof DRAWN_H!=='undefined')BIO.host.terrainH=(x,z)=>DRAWN_H(x,z);
  try{window._jungle=HYPERJUNGLE.build({R:TERR.R-200,quality:q,heroR:1500,fauna:STN.fauna!==false});   /* its fauna read in place: the fang gliders and the sky rays (PLAN.md section 8) */}catch(e){reportErr('hyperjungle (read in place): '+e.stack);}
  finally{BIO.host.terrainH=hostH;}}
 const gd=typeof DRAWN_H!=='undefined'?DRAWN_H:terrainH;
 try{window._lungs=LUNG.build({layout:LUNG_L,ground:gd,station:STN.key,clip:TERR.R-60,walk:typeof KWALK!=='undefined'?KWALK:null,normal:(x,z)=>FIELDK.normal(x,z),deckY:CLIP_Y,quality:Math.min(1,q*1.3)});}catch(e){reportErr('lungs: '+e.stack);}
 if(LUNG.buildStair&&STN.stair){try{window._stair=LUNG.buildStair(LUNG_L,{walk:typeof KWALK!=='undefined'?KWALK:null,ground:gd,normal:(x,z)=>FIELDK.normal(x,z),scarp:SCARP,y0:1500,y1:2700});}catch(e){reportErr('stair: '+e.stack);}}
 if(Q.has('nobake')){window._instances=0;window._bakeCalls=0;return;}
 const b=BIO.bake();
 if(typeof SHIGH!=='undefined'&&SHIGH.MAT&&typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed){
  const live=new Set();scene.traverse(m=>{if(m.material)(Array.isArray(m.material)?m.material:[m.material]).forEach(x=>live.add(x));});
  [['lichen',['lichen']],['leaf.groundsel',['gleaf','gsilver']],['fern',['fern']],['strap',['strap']],['daisy',['disc']],['tussock',['bunch']],['escargot',['shell']]].forEach(pair=>{
   if(pair[1].some(k=>live.has(SHIGH.MAT[k]))){const pk=KMAT.packed('shigh',pair[0]);if(pk&&pk.map)(KMAT.imaged=KMAT.imaged||[]).push(pk.map);}
  });
 }
 if(BIO.sootItems){const so=BIO.sootItems();if(so.length){const wt=new THREE.DataTexture(new Uint8Array([255,255,255,255]),1,1,THREE.RGBAFormat);wt.needsUpdate=true;
  const sn=new Set(so.map(x=>x.name));scene.traverse(m=>{if(m.isMesh&&m.material&&!Array.isArray(m.material)&&!m.material.map&&sn.has(m.name||(m.userData&&m.userData.inspectLabel))){
   if(m.geometry&&m.geometry.attributes&&!m.geometry.attributes.uv){const n=m.geometry.attributes.position.count;m.geometry.setAttribute('uv',new THREE.BufferAttribute(new Float32Array(n*2),2));}
   m.material.map=wt;m.material.needsUpdate=true;}});}}
 if(BIO.impostorLook)BIO.impostorLook({gain:2.6,wrap:1});
 if(BIO.bakeImpostors){try{BIO.bakeImpostors(renderer,{wait:180});}catch(e){reportErr('impostors: '+e.stack);}}
 if(BIO.setA2C)BIO.setA2C(renderer);
 if(typeof GROUND_HZ!=='undefined'&&GROUND_HZ){try{window._horizon.mats=KHORIZON.shadeScene(scene,GROUND_HZ,{filter:m=>!m.userData.farField&&m!==MAT_GROUND});}catch(e){reportErr('horizon: '+e.stack);}}
 window._instances=b.inst;window._bakeCalls=b.calls;window._buildMs=Math.round(performance.now()-t0);
 /* the region's volume holds the land: the deck's band widened to the ground's sampled range over the disc */
 {let lo=Infinity,hi=-Infinity;const N=48,R0=TERR.R*.7;for(let i=0;i<=N;i++)for(let j=0;j<=N;j++){const x=(i/N*2-1)*R0,z=(j/N*2-1)*R0;if(x*x+z*z>R0*R0)continue;const h=terrainH(x,z);if(h<lo)lo=h;if(h>hi)hi=h;}
  REGISTER({name:'The Cliff Lungs: '+STN.name+' (ideal type)',x:0,z:0,y:Math.floor(Math.min(lo,CLOUD_Y-80)),r:TERR.R,h:Math.ceil(hi-Math.min(lo,CLOUD_Y-80)+20)});}
})();
