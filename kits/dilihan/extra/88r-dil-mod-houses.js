/* ================================================================= DILIHAN: Modular Houses — Frame Builder & VERN.defs (88r)
   [draw]. Turns a DILMOD record (88p) into a dense-air (1.79 atm) monsoon kiln-brick dwelling over a splash-proof laterite
   plinth with mandatory passive tropical cooling (dogtrot, jali, impluvium + Iziz-orange sails, monitor roof, or malqaf
   wind-catcher towers), hollow rooms, and cross-kit detail grafts (izGraftDraw).
   Exposes dil_mod_poor, dil_mod_middle, dil_mod_rich (nv: 8). Seed block: 39801..39839. */

let dilmFitReady=false;
function dilmEnsureFit(){
 if(dilmFitReady||typeof KratorInteriors==='undefined')return;
 dilmFitReady=true;
 DILMOD.setFit(it=>{
  try{
   return KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'})
    .buildings.every(B=>!((B.report||{}).warnings||[]).length&&!((B.report||{}).unreached||[]).length);
  }catch(e){return false;}
 });
}

function dilmCols(H){
 const bond=H.style.brick_bond;
 const brick=bond==='ochre_kiln'?vC(dlnPick(DL_PAL.brickOchre)):
  bond==='oxblood_band'?vC(dlnPick(DL_PAL.brickDeep)):
  dlnBrickTint(bond==='terracotta_header');
 return{
  brick,brick2:dlnBrickTint(true),mortar:dlnMortarTint(),laterite:vC(dlnPick(DL_PAL.laterite)),
  orange:dlnOrangeTint(),trim:dlnTrimTint(),louver:dlnLouverTint(),tile:dlnTileTint()
 };
}

function dilmRidgeMonitor(x,y,z,mw,md,mh,copper,col){
 const orgC=col.orange,lvC=col.louver,morC=col.mortar;
 const tileC=copper?null:col.tile;
 dlnRingBox('dlMortarB',x,y-.20,z,mw+.16,.24,md+.16,.22,0,morC);
 dlnRingBox('vWood',x,y+.04,z,mw,mh,md,.20,0,lvC);
 const nPosts=Math.max(3,Math.round(mw/.9));
 for(let p=0;p<=nPosts;p++){
  const px=-mw*.5+(mw*p)/nPosts;
  for(const sz of[-1,1]){
   vB('vWood',x+px,y+.02,z+sz*(md*.5+.03),.08,mh+.04,.07,0,orgC);
  }
 }
 const hipItem=copper?'vHipCu':'dlHipTile';
 dlnRingBox('vWood',x,y+mh-.04,z,mw+.96,.12,md+.96,.20,0,orgC);
 kput(hipItem,[x,y+mh+.06,z],null,[mw+.88,.54,md+.88],tileC);
}

function dilmSkeletonRoof(poly,eaveY,pitch,over,o){
 const opt=o||{};
 if(typeof KROOF==='undefined'||typeof KROOF_DRAW==='undefined'||!KROOF||!KROOF_DRAW||!KROOF_DRAW.drawKit)return null;
 const copper=!!opt.copper,col=opt.col;
 const sol=KROOF.straightSkeleton(poly,opt.weights||null,{eaveY,pitch,overhang:over,fasciaH:.16});
 if(!sol||!sol.faces||!sol.faces.length)return null;
 const roofMat=copper?(MAT.verdigris||MAT.dlTile):MAT.dlTile;
 const roofCol=copper?null:col.tile;
 KROOF_DRAW.drawKit(THREE,sol,{
  roof:roofMat,
  soffit:MAT.wood||MAT.dlMortar,
  ridge:roofMat
 },{
  tileM:1.8,
  ridgeR:.085,
  roofCol,
  soffitCol:col.orange,
  ridgeCol:roofCol
 });
 return sol;
}

function dilmMainRoof(H,col,x,y,z,w,d,ry,gctx){
 const rfId=H.slots['F.roof'],cy=dlnCornice(x,y,z,w,d,ry||0);
 const rise=Math.max(1.65,Math.min(2.85,Math.min(w,d)*.32));
 if(rfId==='roof_tile_gable_mon'){
  dlnMonitorRoof(x,cy,z,w,d,rise,ry||0,{gable:true,over:.72,monW:Math.max(2.6,w*.52),monD:1.45,monH:.56,monRise:.5});
 }else if(rfId==='roof_tile_hip'){
  dlnMonitorRoof(x,cy,z,w,d,rise,ry||0,{monitor:false,over:.68});
 }else if(rfId==='roof_tile_monitor'){
  dlnMonitorRoof(x,cy,z,w,d,rise,ry||0,{over:.74,monW:Math.max(3.2,w*.54),monD:Math.min(2.1,d*.36),monH:.68});
 }else if(rfId==='roof_copper_monitor'){
  dlnMonitorRoof(x,cy,z,w,d,rise,ry||0,{copper:true,over:.88,monW:Math.max(4.6,w*.54),monD:2.0,monH:.82});
 }else{
  /* roof_copper_malqaf: copper monitor roof + twin rooftop brick malqaf wind-catcher towers */
  dlnMonitorRoof(x,cy,z,w,d,rise,ry||0,{copper:true,over:.88,monitor:false});
  for(const sz of[-1,1]){
   const mp=loc(x,z,0,sz*(d*.26),ry||0);
   dlnWindCatcher(mp[0],cy+rise*.62,mp[1],2.8,2.8,3.85,ry||0,{copper:true,c:col.brick2});
  }
 }
 gctx.roof={x,y:cy,z,w,d,ry:ry||0};
 const topId=H.slots['top.0'];
 if(topId&&DILMOD_DRAW[topId])DILMOD_DRAW[topId]({x,y:cy+rise,z,w,d,ry:ry||0,col,H,gctx});
}

function dilModDraw(H){
 reseed(39801+(H.seed%9973));
 const F=H.frame,S=H.style,col=dilmCols(H),bItem=dilmBrickItem(S.brick_bond);
 const hSum=F.plinth+F.hs.reduce((a,b)=>a+b,0);
 vnReg('Dilihan modular house ('+H.wealth+', '+F.kind+')',0,0,Math.max(H.lot.w,H.lot.d)*.48,hSum+5.8);

 const gctx={door:null,wins:[],roof:null,yard:{x:-F.W*.35,y:0,z:F.cz+F.D/2+1.0,ry:0}};

 /* ---- 1. POOR: Dogtrot Cottage ---- */
 if(F.kind==='dogtrot_cottage'){
  const FL=F.plinth,H0=F.hs[0],offX=F.breezewayW/2+F.cabW/2,zf=F.cz+F.D/2;
  for(const lx of[-offX-F.cabW*.32,-F.breezewayW/2-.2,F.breezewayW/2+.2,offX+F.cabW*.32]){
   for(const lz of[F.cz-F.D*.38,F.cz,F.cz+F.D*.38]){
    vB('dlLateriteB',lx,-.12,lz,.54,.24,.54,0,col.laterite);
    vB('dlBrickDeepB',lx,.12,lz,.42,FL-.24,.42,0,vC(dlnPick(DL_PAL.brickDeep)));
   }
  }
  vB('dlMortarB',0,FL-.12,F.cz,F.W+.3,.12,F.D+.3,0,col.mortar);
  vB('vWood',0,FL-.04,F.cz,F.breezewayW+.1,.05,F.D+.1,0,col.louver);

  for(const sx of[-1,1]){
   const wx=sx*offX;
   dilmHollowWing(wx,FL,F.cz,F.cabW,H0,F.D,0,{item:bItem,c:col.brick,quoins:false});
   vnDoor(sx*(F.breezewayW/2),FL,F.cz,-sx*Math.PI/2,.92,2.0,'vWood',col.louver,col.trim,false);
   const wpid=H.slots[sx<0?'F.0.0':'F.0.1'];
   const wfn=DILMOD_DRAW[(wpid&&wpid.startsWith('door_'))?S.gwin:wpid];
   if(wfn)wfn({x:wx,y:FL,z:zf,ry:0,bw:F.cabW,h:H0,face:'F',col,H,gctx});
   dlnOpenWin(sx*(F.W/2),FL+.88,F.cz,sx*Math.PI/2,1.05,1.1,{kind:'glass',hoodOut:.56});
   dlnOpenWin(wx,FL+.92,F.cz-F.D/2,Math.PI,.95,1.05,{kind:'glass',hood:false});
  }
  dilmMainRoof(H,col,0,FL+H0,F.cz,F.W,F.D,0,gctx);
  /* Shaded breezeway entry porch + zeer evaporative cooling jars */
  vB('dlMortarB',0,0,zf+.65,F.breezewayW+.8,FL,1.2,0,col.mortar);
  vnStairs(0,0,zf+1.35,0,1.6,FL,3,'vStone',col.mortar);
  for(const sx of[-1,1])vPst('vPost',sx*(F.breezewayW/2+.22),FL,zf+1.1,.08,H0-.15,col.louver);
  vnShedRoof(0,FL+H0-.32,zf+.65,F.breezewayW+1.1,1.35,.42,0,'dlTileB',col.tile,.22,.12);
  dlnZeerCluster(-offX,0,zf+.85,2,0);
  gctx.door={x:0,y:FL,z:zf+.65,ry:0,w:1.2,h:2.1};
  gctx.yard={x:offX,y:0,z:zf+.85,ry:0};
 }

 /* ---- 2. POOR: Jali Workyard L-Wing (Unified 6-vertex KROOF L-plan valley roof!) ---- */
 else if(F.kind==='jali_workyard'){
  const Y0=F.plinth,H0=F.hs[0],Wg=F.wing,ys=F.yardSide,zfM=F.cz+F.D/2;
  dlnPlinth(F.cx,0,F.cz,F.W,F.D,Y0,0);
  dilmHollowWing(F.cx,Y0,F.cz,F.W,H0,F.D,0,{item:bItem,c:col.brick});

  dlnPlinth(Wg.cx,0,Wg.cz,Wg.W,Wg.D,Y0,0);
  dilmHollowWing(Wg.cx,Y0,Wg.cz,Wg.W,H0,Wg.D,0,{item:bItem,c:col.brick,quoins:false});

  const cyL=dlnCornice(F.cx,Y0+H0,F.cz,F.W,F.D,0);
  dlnCornice(Wg.cx,Y0+H0,Wg.cz,Wg.W,Wg.D,0);
  const mx0=F.cx-F.W*.5,mx1=F.cx+F.W*.5,mz0=F.cz-F.D*.5,mz1=F.cz+F.D*.5,wz1=Wg.cz+Wg.D*.5;
  const lPoly=ys<0
   ?[[mx0,mz0],[mx1,mz0],[mx1,wz1],[mx1-Wg.W,wz1],[mx1-Wg.W,mz1],[mx0,mz1]]
   :[[mx0,mz0],[mx1,mz0],[mx1,mz1],[mx0+Wg.W,mz1],[mx0+Wg.W,wz1],[mx0,wz1]];
  const lSol=dilmSkeletonRoof(lPoly,cyL,.56,.56,{col,copper:false});
  if(lSol){
   const rRise=F.D*.5*.56;
   if(H.slots['F.roof']==='roof_tile_monitor'){
    dilmRidgeMonitor(F.cx,cyL+rRise*.68,F.cz,Math.max(2.6,F.W*.46),Math.min(1.65,F.D*.34),.58,false,col);
   }
   gctx.roof={x:F.cx,y:cyL,z:F.cz,w:F.W,d:F.D,ry:0};
   const topId=H.slots['top.0'];
   if(topId&&DILMOD_DRAW[topId])DILMOD_DRAW[topId]({x:F.cx,y:lSol.apexY,z:F.cz,w:F.W,d:F.D,ry:0,col,H,gctx});
  }else{
   dilmMainRoof(H,col,F.cx,Y0+H0,F.cz,F.W,F.D,0,gctx);
   dlnMonitorRoof(Wg.cx,cyL,Wg.cz,Wg.W,Wg.D,1.42,0,{monitor:false,over:.56});
  }

  /* Main door & wing door into the breeze yard */
  const dx=H.interior.bodies[0].doors[0].at[0],dfn=DILMOD_DRAW[S.door]||DILMOD_DRAW.door_teak_porch;
  dfn({x:dx,y:Y0,z:zfM,ry:0,dw:1.0,h:H0,col,H,gctx});
  vnDoor(Wg.cx+ys*Wg.W/2,Y0,Wg.cz,ys*Math.PI/2,.92,2.0,'vWood',col.louver,col.trim,false);
  dlnOpenWin(Wg.cx,Y0+.85,Wg.cz+Wg.D/2,0,1.1,1.15,{kind:'glass',canvasHood:true});
  dlnOpenWin(F.cx,Y0+.9,F.cz-F.D/2,Math.PI,1.2,1.1,{kind:'glass',hoodOut:.55});

  /* Honeycomb brick jali enclosure wall + slatted bamboo pergola + zeer jars */
  const yx=ys*(F.W/2-2.1),yz=Wg.cz,yw=F.W-Wg.W-.2,yd=Wg.D;
  vB('dlBrickOchreB',yx,0,yz,yw,.07,yd,0,vC(dlnPick(DL_PAL.brickOchre)));
  const zfY=Wg.cz+Wg.D/2;
  vB('dlBrickB',yx+ys*.55,0,zfY-.14,yw-1.2,1.85,.28,0,col.brick);
  dlnJali(yx+ys*.55,.52,zfY+.02,0,Math.max(1.4,yw-1.6),1.05,{openBack:true,c:col.brick});
  vB('dlMortarB',yx+ys*.55,1.85,zfY-.14,yw-1.08,.12,.36,0,col.mortar);

  vB('dlBrickB',ys*(F.W/2-.14),0,yz,.28,1.85,yd,0,col.brick);
  dlnJali(ys*(F.W/2+.02),.52,yz,ys*Math.PI/2,Math.max(1.8,yd-.8),1.05,{openBack:true,c:col.brick});
  vB('dlMortarB',ys*(F.W/2-.14),1.85,yz,.36,.12,yd+.12,0,col.mortar);

  dlnPergola(yx,.07,yz,Math.max(2.2,yw-.7),Math.max(2.2,yd-.7),2.35,0,{});
  dlnZeerCluster(yx-ys*.5,.07,yz,2,Math.PI/2);
  gctx.yard={x:Wg.cx,y:0,z:zfY+.75,ry:0};
 }

 /* ---- 3. MIDDLE / RICH: Courtyard & Wind-Well U/O-Plan Houses (Unified 8-vertex KROOF U-plan valley roof!) ---- */
 else if(F.kind==='impluvium_courtyard'||F.kind==='windwell_tenement'||F.kind==='peristyle_impluvium_villa'){
  const rich=H.wealth==='rich',Y0=F.plinth,Htot=F.hs.reduce((a,b)=>a+b,0),zfRear=F.cz+F.D/2;
  const cd=F.courtD||F.wellD,czCourt=zfRear+cd/2,zFront=zfRear+cd,ww=F.wingW;
  /* Full monsoon plinth + rear hollow residence wing */
  dlnPlinth(0,0,(F.cz-F.D/2+zFront+.6)/2,F.W,F.D+cd+.6,Y0,0);
  dilmHollowWing(F.cx,Y0,F.cz,F.W,Htot,F.D,0,{item:bItem,c:col.brick,beltY:F.hs[0],orangeBelt:true});
  const cyU=dlnCornice(F.cx,Y0+Htot,F.cz,F.W,F.D,0);

  /* Flanking side wings enclosing the evaporative basin */
  for(const sx of[-1,1]){
   const wx=sx*(F.W/2-ww/2);
   dlnBrickWing(wx,Y0,czCourt,ww,Htot,cd,0,{item:bItem,c:col.brick,beltY:F.hs[0],orangeBelt:true,quoins:false});
   dlnCornice(wx,Y0+Htot,czCourt,ww,cd,0);
   for(let s=0;s<F.storeys;s++){
    const wy=Y0+s*F.hs[0]+.82;
    dlnOpenWin(wx,wy,zFront,0,1.2,1.25,{kind:rich?'lit':'glass',canvasHood:s===0&&!rich,hoodOut:.66});
    if(F.kind==='windwell_tenement'&&s>0)dlnJali(sx*(F.W/2),wy-.1,czCourt,sx*Math.PI/2,1.75,1.45,{c:col.brick2});
    else dlnOpenWin(sx*(F.W/2),wy,czCourt,sx*Math.PI/2,1.25,1.25,{kind:rich?'lit':'glass',hoodOut:.62});
   }
  }

  /* Unified 8-vertex U-plan Weighted Straight-Skeleton valley roof over rear hall + left/right wings */
  const ux0=-F.W*.5,ux1=F.W*.5,uz0=F.cz-F.D*.5;
  const uPoly=[[ux0,uz0],[ux1,uz0],[ux1,zFront],[ux1-ww,zFront],[ux1-ww,zfRear],[ux0+ww,zfRear],[ux0+ww,zFront],[ux0,zFront]];
  const uPitch=rich?.52:.56,uOver=rich?.72:.58;
  const uSol=dilmSkeletonRoof(uPoly,cyU,uPitch,uOver,{col,copper:rich});
  if(uSol){
   const rRise=F.D*.5*uPitch;
   dilmRidgeMonitor(F.cx,cyU+rRise*.68,F.cz,Math.max(3.2,F.W*.44),Math.min(2.0,F.D*.34),rich?.76:.64,rich,col);
   gctx.roof={x:F.cx,y:cyU,z:F.cz,w:F.W,d:F.D,ry:0};
   const topId=H.slots['top.0'];
   if(topId&&DILMOD_DRAW[topId])DILMOD_DRAW[topId]({x:F.cx,y:uSol.apexY,z:F.cz,w:F.W,d:F.D,ry:0,col,H,gctx});
  }else{
   dilmMainRoof(H,col,F.cx,Y0+Htot,F.cz,F.W,F.D,0,gctx);
   for(const sx of[-1,1]){
    const wx=sx*(F.W/2-ww/2);
    dlnMonitorRoof(wx,cyU,czCourt,ww,cd,rich?2.1:1.6,0,{copper:rich,monitor:false,over:uOver});
   }
  }

  /* Rear main hall door & courtyard arcades */
  const dx=H.interior.bodies[0].doors[0].at[0],dw=H.interior.bodies[0].doors[0].w;
  vnDoor(dx,Y0,zfRear,0,dw,rich?2.65:2.25,rich?'vStone':'vWood',rich?col.mortar:col.louver,col.trim,false);
  const cwIn=F.W-2*ww;
  dlnArcade(0,Y0,zfRear+.28,0,cwIn-.2,F.hs[0]-.1,rich?4:3,{c:col.brick,band:true});
  dlnArcade(0,Y0+F.hs[0]+.16,zfRear+.28,0,cwIn-.2,F.hs[1]-.24,rich?4:3,{c:col.brick,rail:true,jaliRail:true});

  /* Central evaporative impluvium basin & taut Iziz-orange / silk shade-sails */
  dlnCourtyard(0,Y0-.04,czCourt,cwIn-.2,cd-.2,0,{
   pool:true,poolW:Math.min(5.8,cwIn*.52),poolD:Math.min(6.2,cd*.52),
   sail:false
  });
  /* the middle house's court sail (the courtyard's own, same size and tilt) stands on four masts from the court floor: with
     the wing roofs now aligned to the wings (ry 0) no eave reaches over the court to hold it, and it hung 0.37 m clear */
  if(!rich)dlnShadeSail(0,Y0+Htot-.25,czCourt,(cwIn-.2)*.76,(cd-.2)*.68,0,{tiltX:.09,tiltZ:-.05,posts:true,postH:Htot-.25});
  if(rich){
   dlnShadeSail(-1.8,Y0+Htot-.35,czCourt-1.4,cwIn*.54,cd*.42,.08,{orange:true,tiltX:.11});
   dlnShadeSail(1.8,Y0+Htot-.10,czCourt+1.5,cwIn*.54,cd*.42,-.08,{orange:false,tiltX:-.09});
  }

  /* Street gateway / front portal range (raised zaguan gatehouse pavilion into the evaporative impluvium court) */
  if(rich){
   const gw=2.2,segW=(cwIn-gw)*.5,gateH=Htot+.68;
   for(const sx of[-1,1]){
    dlnBrickWing(sx*(gw*.5+segW*.5),Y0,zFront-1.3,segW,gateH,2.6,0,{item:'dlBrickBandB',c:col.brick2,beltY:F.hs[0],orangeBelt:true,quoins:false});
   }
   vB('dlBrickBandB',0,Y0+3.0,zFront-1.3,gw+.2,gateH-3.0,2.6,0,col.brick2);
   kput('dlArchMortar',[0,Y0+3.0,zFront+.02],null,[gw+.32,.62,.28],col.mortar);
   const cyF=dlnCornice(0,Y0+gateH,zFront-1.3,cwIn,2.6,0);
   dlnMonitorRoof(0,cyF,zFront-1.3,cwIn,2.6,1.85,0,{copper:true,over:.62,monW:cwIn*.52,monD:1.3,monH:.62});
   dlnSunOrb(0,Y0+gateH-.65,zFront+.04,0,.48);
   vnStairs(0,0,zFront+.85,0,3.6,Y0,4,'vStone',col.mortar);
   for(const sx of[-1,1])vnBannerPole(sx*3.6,Y0,zFront+.55,0,5.8,col.orange);
   gctx.door={x:0,y:Y0,z:zFront+.04,ry:0,w:gw,h:3.0};
  }else{
   const gw=1.7,segW=(cwIn-gw)*.5;
   for(const sx of[-1,1]){
    vB('dlBrickBandB',sx*(gw*.5+segW*.5),Y0,zFront-.24,segW,3.35,.48,0,col.brick2);
    dlnJali(sx*(cwIn*.32),Y0+1.4,zFront+.02,0,Math.min(1.25,segW-.5),1.2,{openBack:true,c:col.brick2});
   }
   vB('dlBrickBandB',0,Y0+2.45,zFront-.24,gw+.16,.90,.48,0,col.brick2);
   kput('dlArchMortar',[0,Y0+2.45,zFront+.02],null,[gw+.26,.48,.22],col.mortar);
   vB('dlMortarB',0,Y0+3.35,zFront-.24,cwIn+.2,.20,.62,0,col.mortar);
   vB('vWood',0,Y0+3.55,zFront-.24,cwIn+.28,.14,.68,0,col.orange);
   vnStairs(0,0,zFront+.68,0,2.2,Y0,3,'vStone',col.mortar);
   gctx.door={x:0,y:Y0,z:zFront+.02,ry:0,w:gw,h:2.45};
  }
  gctx.yard={x:-F.W/2+1.2,y:0,z:zFront+.85,ry:0};
 }

 /* ---- 4. MIDDLE: Sleeping Veranda Townhouse ---- */
 else if(F.kind==='sleeping_veranda_house'){
  const Y0=F.plinth,H1=F.hs[0],H2=F.hs[1],vd=F.verandaD,zf=F.cz+F.D/2,zVer=zf+vd;
  dlnPlinth(0,0,F.cz+vd/2,F.W+.2,F.D+vd,Y0,0);
  dilmHollowWing(F.cx,Y0,F.cz,F.W,H1+H2,F.D,0,{item:bItem,c:col.brick,beltY:H1,orangeBelt:true});

  /* Ground brick shade arcade + upper jali/louvered sleeping veranda */
  dlnArcade(0,Y0,zVer-.24,0,F.W-.2,H1-.08,F.bays,{c:col.brick,band:true,depth:.46});
  for(const sx of[-1,1])dlnArcade(sx*(F.W/2-.1),Y0,zf+vd/2,sx*Math.PI/2,vd-.2,H1-.08,1,{c:col.brick,depth:.42});

  vB('dlMortarB',0,Y0+H1,zf+vd/2,F.W+.2,.22,vd+.1,0,col.mortar);
  for(let i=0;i<=F.bays;i++){
   const lx=-F.W/2+F.bayW*i;
   vPst('vPost',lx,Y0+H1+.22,zVer-.14,.10,H2-.22,col.louver);
   if(i<F.bays){
    const cx=-F.W/2+F.bayW*(i+.5),bw=F.bayW-.24;
    dlnJali(cx,Y0+H1+.26,zVer-.14,0,bw,.82,{openBack:true,c:col.brick});
    kput('vClothB',[cx,Y0+H1+H2-.42,zVer-.12],vQ(0,.08,0),[bw,.68,.04],i%2===0?col.orange:vC(dlnPick(DL_PAL.linen)));
   }
  }
  dilmMainRoof(H,col,0,Y0+H1+H2,F.cz+vd/2,F.W+.2,F.D+vd,0,gctx);

  /* Front slots on core wall + entry stairs */
  const dw=H.interior.bodies[0].doors[0].w;
  for(let s=0;s<2;s++){
   const y=Y0+(s?H1:0);
   for(let b=0;b<F.bays;b++){
    const bx=-F.W/2+F.bayW*(b+.5),pid=H.slots['F.'+s+'.'+b],fn=DILMOD_DRAW[pid];
    if(fn)fn({x:bx,y,z:zf,ry:0,bw:F.bayW,h:F.hs[s],dw,hood:false,noHood:true,face:'F',col,H,gctx});
   }
   for(const sx of[-1,1])dlnOpenWin(sx*(F.W/2),y+.88,F.cz,sx*Math.PI/2,1.2,1.2,{kind:'glass',hoodOut:.62});
  }
  vnStairs(0,0,zVer+.55,0,2.4,Y0,3,'vStone',col.mortar);
  dlnZeerCluster(-F.W/2+1.2,Y0,zf+vd*.55,2,0);
  gctx.yard={x:F.W/2-1.2,y:0,z:zVer+.85,ry:0};
 }

 /* ---- 5. RICH: Malqaf Factor Manor (ry=0 aligned roofs over F.W x F.D and F.pavW x F.pavD!) ---- */
 else{
  const Y0=F.plinth,H1=F.hs[0],H2=F.hs[1],zf=F.cz+F.D/2,totW=F.W+2*F.pavW+4.0;
  dlnPlinth(0,0,F.cz,totW,F.D+.4,Y0,0);
  dilmHollowWing(0,Y0,F.cz,F.W,H1+H2,F.D,0,{item:'dlBrickBandB',c:col.brick2,beltY:H1,orangeBelt:true});
  dilmMainRoof(H,col,0,Y0+H1+H2,F.cz,F.W,F.D,0,gctx);

  /* Flanking pavilions + side impluvium pergola water-courts */
  for(const sx of[-1,1]){
   const px=sx*(totW/2-F.pavW/2),pz=F.cz-F.D/2+F.pavD/2;
   dlnBrickWing(px,Y0,pz,F.pavW,H1+H2-.35,F.pavD,0,{item:bItem,c:col.brick,beltY:H1,orangeBelt:true});
   const cyP=dlnCornice(px,Y0+H1+H2-.35,pz,F.pavW,F.pavD,0);
   dlnMonitorRoof(px,cyP,pz,F.pavW,F.pavD,2.05,0,{copper:true,monitor:false,over:.76});

   const remD=F.D-F.pavD-.4,czC=zf-remD/2,cxC=sx*(F.W/2+(totW/2-F.W/2)/2);
   vB('dlBrickB',cxC,Y0,zf-.2,totW/2-F.W/2-.2,2.25,.38,0,col.brick);
   dlnJali(cxC,Y0+.6,zf+.02,0,Math.max(2.2,totW/2-F.W/2-1.2),1.25,{openBack:true,c:col.brick});
   vB('dlMortarB',cxC,Y0+2.25,zf-.2,totW/2-F.W/2,.15,.48,0,col.mortar);
   dlnCourtyard(cxC,Y0-.02,czC,totW/2-F.W/2-.6,remD-.6,0,{pool:true,poolW:2.4,poolD:2.8});
   dlnPergola(cxC,Y0+.04,czC,Math.max(2.4,totW/2-F.W/2-1.6),Math.max(2.6,remD-1.8),2.85,0,{brickPiers:true});

   dlnOpenWin(sx*(totW/2),Y0+1.05,pz,sx*Math.PI/2,1.25,1.45,{kind:'lit',hoodOut:.68});
   dlnOpenWin(sx*(totW/2),Y0+H1+.65,pz,sx*Math.PI/2,1.25,1.35,{kind:'lit',hoodOut:.65});
   vnBannerPole(sx*3.6,Y0,zf+1.1,0,5.8,col.orange);
  }

  /* Projecting mirador jali loggia & breezeway portal */
  dlnArcade(0,Y0,zf+.34,0,F.W-.3,H1-.08,3,{c:col.brick2,band:true,depth:.5});
  vB('vWood',0,Y0+H1-.08,zf+.68,F.W+.2,.22,1.45,0,col.louver);
  for(let i=-2;i<=2;i++)vPst('vPost',i*(F.W*.23),Y0+H1+.14,zf+1.32,.085,H2-.2,col.louver);
  dlnJali(0,Y0+H1+.2,zf+1.32,0,F.W-.4,.88,{openBack:true,c:col.brick2});
  vnShedRoof(0,Y0+H1+H2-.12,zf+.68,F.W+.4,1.65,.48,0,'dlTileB',col.tile,.32,.14);
  dlnSunOrb(0,Y0+H1+H2+.42,zf+.08,0,.42);

  const dw=H.interior.bodies[0].doors[0].w,dfn=DILMOD_DRAW[S.door]||DILMOD_DRAW.door_portico_rich;
  dfn({x:0,y:Y0,z:zf,ry:0,dw,h:H1,col,H,gctx});
  vnStairs(0,0,zf+1.05,0,3.4,Y0,4,'vStone',col.mortar);
  for(const sx of[-1,1]){
   dlnOpenWin(sx*(F.W*.32),Y0+1.05,zf,0,1.2,1.45,{kind:'lit',hood:false});
   dlnOpenWin(sx*(F.W*.32),Y0+H1+.68,zf,0,1.2,1.4,{kind:'lit',hood:false});
  }
  gctx.yard={x:-totW/2+1.5,y:0,z:zf+1.1,ry:0};
 }

 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){
  if(C.bands&&typeof vnBandsDraw==='function')vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  C.hollow.length=0;
 }
}

function dilModBuild(wealth,G,o){
 o=o||{};
 dilmEnsureFit();
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(39801,wi,v);
 const H=o.house||DILMOD.house({
  wealth,seed,id:o.id!=null?o.id:'dil_mod_'+wealth+'#'+v,world:o.world,detailMix:o.detailMix
 });
 G.userData.xmod=H;
 dilModDraw(H);
}

function buildDilModPoor(G,o){reseed(39811+(o.v|0));dilModBuild('poor',G,o);}
function buildDilModMiddle(G,o){reseed(39821+(o.v|0));dilModBuild('middle',G,o);}
function buildDilModRich(G,o){reseed(39831+(o.v|0));dilModBuild('rich',G,o);}

VERN.def({key:'dil_mod_poor',name:'Dilihan Modular Cottage (Poor)',family:'dwellings-modular',w:12,d:12,h:7.2,nv:8,
 tags:{culture:'iziz',style:'dilihan',wealth:'poor',type:['dwelling-single']},build:buildDilModPoor});
VERN.def({key:'dil_mod_middle',name:'Dilihan Modular House (Middle)',family:'dwellings-modular',w:16,d:17,h:13.5,nv:8,
 tags:{culture:'iziz',style:'dilihan',wealth:'middle',type:['dwelling-single']},build:buildDilModMiddle});
VERN.def({key:'dil_mod_rich',name:'Dilihan Modular Villa (Rich)',family:'dwellings-modular',w:26,d:26,h:16.5,nv:8,
 tags:{culture:'iziz',style:'dilihan',wealth:'rich',lit:true,type:['dwelling-single']},build:buildDilModRich});
