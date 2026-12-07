// prefix: ds
/* ================================================================= DASRI: modular houses, 3D drawer & 7 defBuilding keys (88r)
   [draw]. dsModDraw(H, o) builds any DSMOD record (88p) in 3D across all 12 Yemeni urban & oasis/village frames,
   supporting both standalone 4-sided placement (!o.cliff) and flush cliffside / rock-pinnacle placement (o.cliff: true).
   Registers 7 defBuilding modular keys:
     - ds_mod_jabal_poor   (seed: 8151)   Urban Jabal poor (narrow_artisan_tower, souq_arcade_tower)
     - ds_mod_jabal_mid    (seed: 8152)   Urban Jabal middle (burgher_mafraj_tower, souq_arcade_tower, corner_oriel_tower)
     - ds_mod_jabal_rich   (seed: 8153)   Urban Jabal rich (dar_al_hajar_stepped, bridged_twin_shaft, corner_oriel_tower)
     - ds_mod_vil_poor     (seed: 8251)   Dasri Village poor (zabur_oven_cottage, granary_croft)
     - ds_mod_vil_mid      (seed: 8252)   Dasri Village middle (wadi_stepped_house, camel_court_homestead)
     - ds_mod_vil_rich     (seed: 8253)   Dasri Village & Oasis rich (oasis_factor_house, mini_oasis_qasr)
     - ds_mod_caravan_mix  (seed: 8254)   Catch Caravan Crossing showcase (PRESET_POLICIES.catch_caravan_crossing.detailMix) */

function dsModZBounds(bodyD,declD,cliff){
 if(cliff){
  const z0=-declD*.5+.08,z1=z0+bodyD;
  return{z0,z1,zMid:(z0+z1)*.5};
 }
 return{z0:-bodyD*.5,z1:bodyD*.5,zMid:0};
}

function dsModFurnishUrban(x0,z0,x1,z1,doorX,H){
 const w=x1-x0,zBack=z0+1.15,zMid=(z0+z1)*.5;
 const leftX=x0+.95,rightX=x1-.95;
 if(H.wealth==='poor'){
  FURNISH('nomad_water_jars',leftX,.08,zBack,0,{setting:'indoor'});
  FURNISH('generic_sack',rightX,.08,zBack,-.35,{setting:'indoor'});
  FURNISH('nomad_floor_lantern',Math.abs(doorX-leftX)>1.2?leftX:rightX,.08,zMid,0,{setting:'indoor'});
 }else if(H.wealth==='middle'){
  FURNISH('nomad_studded_chest',leftX,.08,zBack,PI*.5,{setting:'indoor'});
  FURNISH('nomad_water_jars',rightX,.08,zBack,0,{setting:'indoor'});
  FURNISH('nomad_floor_lantern',w>=7.2?rightX-.2:leftX+.2,.08,zMid,0,{setting:'indoor'});
 }else{
  FURNISH('generic_strongbox',leftX+.15,.08,zBack+.1,PI*.5,{setting:'indoor'});
  FURNISH('nomad_studded_chest',rightX-.15,.08,zBack+.1,-PI*.5,{setting:'indoor'});
  FURNISH('job_salt_tub',leftX+.2,.08,zMid,0,{setting:'indoor'});
  FURNISH('nomad_lantern_cluster',doorX,.08+2.15,zMid,0,{setting:'indoor'});
 }
}

function dsModFurnishVillage(x0,z0,x1,z1,doorX,H){
 const zBack=z0+1.10,zMid=(z0+z1)*.5;
 const leftX=x0+.90,rightX=x1-.90;
 const bedKey=(typeof KratorFurniture!=='undefined'&&KratorFurniture.FURN_BY_KEY&&('nomad_sleeping_mat' in KratorFurniture.FURN_BY_KEY))?'nomad_sleeping_mat':'generic_poor_straw_bed';
 if(H.wealth==='poor'){
  FURNISH(bedKey,Math.abs(doorX-leftX)>1.1?leftX:rightX,.08,zBack,0,{setting:'indoor'});
  FURNISH('nomad_water_jars',rightX,.08,z1-1.05,0,{setting:'indoor'});
  FURNISH('nomad_quern',leftX,.08,zMid,-PI*.5,{setting:'indoor'});
 }else if(H.wealth==='middle'){
  FURNISH('nomad_kilim',doorX,.08,zMid,0,{setting:'indoor'});
  FURNISH('nomad_bedding_stack',rightX,.08,zBack,-.3,{setting:'indoor'});
  FURNISH('nomad_water_jars',leftX,.08,z1-1.10,0,{setting:'indoor'});
 }else{
  FURNISH('nomad_kilim',doorX,.08,zMid,0,{setting:'indoor'});
  FURNISH('nomad_majlis_mattress',doorX,.08,zBack+.15,0,{setting:'indoor'});
  FURNISH('nomad_studded_chest',rightX-.1,.08,zMid,-PI*.5,{setting:'indoor'});
  FURNISH('nomad_coffee_hearth',leftX+.15,.08,zMid,PI*.5,{setting:'indoor'});
 }
}

/* Yemeni / Hadrami central-stairwell switchback timber/adobe stairs + upper floor slabs with open stairwell cutouts */
function dsModTowerStairs(x0,z0,x1,z1,ys,H,o){
 o=o||{};
 if(!ys||ys.length<2)return null;
 const wt=DS_CFG.WALL_URB+.08;
 const ix0=x0+wt,ix1=x1-wt,iz0=z0+wt,iz1=z1-wt;
 const inW=ix1-ix0,inD=iz1-iz0;
 if(inW<1.1||inD<1.4)return null;
 const cx=(ix0+ix1)*.5,cz=(iz0+iz1)*.5;
 const sw=Math.min(.90,Math.max(.70,Math.min(inW,inD)*.26));
 const dogW=2*sw+.16;
 let stRect,dog=false;
 if(inW>=dogW+.16&&inD>=2.35){
  /* Authentic Yemeni dog-leg switchback climbing along Z around a central qadad pier */
  dog=true;
  const runZ=Math.min(inD-.24,3.45);
  const sz0=iz0+.10,sz1=sz0+runZ;
  stRect={x0:cx-dogW*.5,x1:cx+dogW*.5,z0:sz0,z1:sz1};
 }else if(inD>=dogW+.16&&inW>=2.35){
  /* Dog-leg switchback along X */
  dog=true;
  const runX=Math.min(inW-.24,3.45);
  const sx0=ix0+.10,sx1=sx0+runX;
  stRect={x0:sx0,x1:sx1,z0:cz-dogW*.5,z1:cz+dogW*.5};
 }else if(inD>=inW){
  stRect={x0:ix0+.08,x1:Math.min(ix1-.08,ix0+.08+sw+.08),z0:iz0+.10,z1:iz1-.10};
 }else{
  stRect={x0:ix0+.10,x1:ix1-.10,z0:iz0+.08,z1:Math.min(iz1-.08,iz0+.08+sw+.08)};
 }
 const SC=svStairCase(stRect,ys,{w:sw,mk:'cedar',col:P('cedar'),scol:P('timber'),rail:'right'});
 /* Central Yemeni whitewashed qadad/adobe stair core pier + sloped timber stair carriages */
 svNoWalk(()=>{
  const smx=(stRect.x0+stRect.x1)*.5,smz=(stRect.z0+stRect.z1)*.5;
  const alongX=(stRect.x1-stRect.x0)>(stRect.z1-stRect.z0);
  if(dog){
   const coreH=ys[ys.length-1]-ys[0];
   const coreW=alongX?Math.max(.26,(stRect.x1-stRect.x0)-(sw+.35)):.16;
   const coreD=alongX?.16:Math.max(.26,(stRect.z1-stRect.z0)-(sw+.35));
   box('qadad',smx,ys[0],smz,coreW,coreH,coreD,P('qadadWarm'));
  }
  for(let i=0;i+1<ys.length;i++){
   const ya=ys[i],yb=ys[i+1];
   if(dog){
    const ym=(ya+yb)*.5;
    if(alongX){
     const zA=stRect.z0+sw*.5+.02,zB=stRect.z1-sw*.5-.02;
     beam('timber',[stRect.x0+.06,ya+.04,zA],[stRect.x1-sw-.12,ym-.08,zA],sw-.06,P('timber'),false,0,.10);
     beam('timber',[stRect.x1-sw-.12,ym+.04,zB],[stRect.x0+.06,yb-.08,zB],sw-.06,P('timber'),false,0,.10);
    }else{
     const xA=stRect.x0+sw*.5+.02,xB=stRect.x1-sw*.5-.02;
     beam('timber',[xA,ya+.04,stRect.z0+.06],[xA,ym-.08,stRect.z1-sw-.12],sw-.06,P('timber'),false,0,.10);
     beam('timber',[xB,ym+.04,stRect.z1-sw-.12],[xB,yb-.08,stRect.z0+.06],sw-.06,P('timber'),false,0,.10);
    }
   }else{
    const a=alongX?[stRect.x0+.06,ya+.04,smz]:[smx,ya+.04,stRect.z0+.06];
    const b=alongX?[stRect.x1-.06,yb-.08,smz]:[smx,yb-.08,stRect.z1-.06];
    beam('timber',a,b,sw-.06,P('timber'),false,0,.10);
   }
  }
 });
 /* Upper floor slabs with open stairwell cutouts */
 const slEnd=o.includeTopSlab?ys.length:(ys.length-1);
 for(let i=1;i<slEnd;i++){
  const sb=o.slabFor?o.slabFor(i):{x0:ix0-.06,x1:ix1+.06,z0:iz0-.06,z1:iz1+.06};
  svWell('roof',(sb.x0+sb.x1)*.5,ys[i]-.18,(sb.z0+sb.z1)*.5,sb.x1-sb.x0,.18,sb.z1-sb.z0,P('qadadWarm'),SC.wells[i-1]);
 }
 return SC;
}

/* ================================================================ 1. URBAN JABAL DRAWER (6 procedural archetypes) */
function dsModDrawUrban(H,o,declD){
 const frm=H.frame,cliff=!!o.cliff,shibam=!!H.style.shibam;
 const gm=dsModGroundWallMk(H);
 const Wd=frm.bodyW,Dd=frm.bodyD;
 const{z0,z1,zMid}=dsModZBounds(Dd,declD,cliff);
 const x0=-Wd*.5,x1=Wd*.5;
 const screenOn=H.slots['F.roof']==='shurfat_pierced_parapet';
 const twinDrn=H.slots.drainage==='twin_mizab_chutes';

 W(0,0,zMid,0,()=>dsPlinth(Wd,Dd,{cliff,lo:o.lo,register:'urban',mk:gm.mk,anchorH:2.2}));

 /* ---- A. BRIDGED TWIN SHAFT (rich, 6 storeys: unequal twin towers + high arched skybridge over gated entry court) ---- */
 if(frm.kind==='bridged_twin_shaft'){
  const tw=frm.twin,tallLeft=tw.tallSide<0;
  const wL=tallLeft?tw.wA:tw.wB,wR=tallLeft?tw.wB:tw.wA;
  const xCourtL=x0+wL,xCourtR=x1-wR,courtCx=(xCourtL+xCourtR)*.5;
  const gh=frm.groundH,dw=frm.doorW,dh=frm.doorH;

  /* Gated central stone entry court */
  dsWall(xCourtL,z1-.22,xCourtR,z1-.22,0,gh,{
   t:DS_CFG.WALL_URB,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,
   holes:[{at:tw.gap*.5,w:dw,y:0,h:dh}]
  });
  dsModPortal(courtCx,0,z1,0,dw,dh,H,{ablaq:true,split:true,name:H.id+' court gate'});
  dsWall(xCourtR,z0+.22,xCourtL,z0+.22,0,gh,{
   t:DS_CFG.WALL_URB,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,flushOut:cliff
  });
  dsJussFace(tw.gap,gh-.32,z1,0,{h:.30,kind:dsModFriezeKind(H,0)});

  /* Left & right shaft ground storeys (inner court doorway enters tall primary shaft) */
  const innerW=1.12,innerH=2.05;
  dsRing(x0,z0,xCourtL,z1,0,gh,{
   mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,cliffRear:cliff,
   holes:{
    s:[{at:wL*.5,w:.68,y:1.55,h:.88}],
    w:[{at:Dd*.5,w:.68,y:1.55,h:.88}],
    e:tallLeft?[{at:Dd*.5,w:innerW,y:0,h:innerH}]:[]
   }
  });
  dsModWin((x0+xCourtL)*.5,1.55,z1,0,.68,.88,H,{solid:false,shutters:false});
  dsModWin(x0,1.55,zMid,-PI*.5,.68,.88,H,{solid:false,shutters:false});

  dsRing(xCourtR,z0,x1,z1,0,gh,{
   mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,cliffRear:cliff,
   holes:{
    s:[{at:wR*.5,w:.68,y:1.55,h:.88}],
    e:[{at:Dd*.5,w:.68,y:1.55,h:.88}],
    w:!tallLeft?[{at:Dd*.5,w:innerW,y:0,h:innerH}]:[]
   }
  });
  dsModWin((xCourtR+x1)*.5,1.55,z1,0,.68,.88,H,{solid:false,shutters:false});
  dsModWin(x1,1.55,zMid,PI*.5,.68,.88,H,{solid:false,shutters:false});

  if(tallLeft){
   dsArchPortal(xCourtL,0,zMid,PI*.5,innerW,innerH,{stoneMk:'ashlar',fanlight:false,name:H.id+' primary shaft door'});
   dsModFurnishUrban(x0,z0,xCourtL,z1,(x0+xCourtL)*.5,H);
   dsTarget((x0+xCourtL)*.5,.08,zMid,'primary shaft room');
  }else{
   dsArchPortal(xCourtR,0,zMid,-PI*.5,innerW,innerH,{stoneMk:'ashlar',fanlight:false,name:H.id+' primary shaft door'});
   dsModFurnishUrban(xCourtR,z0,x1,z1,(xCourtR+x1)*.5,H);
   dsTarget((xCourtR+x1)*.5,.08,zMid,'primary shaft room');
  }
  FURNISH('nomad_floor_lantern',courtCx,.08,z0+1.35,0,{setting:'outdoor'});
  dsTarget(courtCx,.08,zMid,'gated entry court');

  dsJussRing(x0,z0,xCourtL,z1,gh-.32,{h:.30,kind:dsModFriezeKind(H,0),cliffRear:cliff,skip:'e'});
  dsJussRing(xCourtR,z0,x1,z1,gh-.32,{h:.30,kind:dsModFriezeKind(H,0),cliffRear:cliff,skip:'w'});

  /* Upper storeys on both unequal shafts + arched skybridge at floor 4/5 */
  let yL=gh,yR=gh;
  const nShaft=4;
  for(let f=0;f<nShaft;f++){
   const fh=frm.levels[f+1],ins=(f+1)*.04;
   dsModTowerStorey(x0+ins,cliff?z0:z0+ins,xCourtL-ins*.5,z1-ins,yL,fh,f,H,{
    cliffRear:cliff,whiteFrom:frm.whiteFrom,bays:2,
    mashAt:(tallLeft&&f===frm.mashFloor)?0:-1,
    skipSides:'e',vertBands:false
   });
   dsModTowerStorey(xCourtR+ins*.5,cliff?z0:z0+ins,x1-ins,z1-ins,yR,fh,f,H,{
    cliffRear:cliff,whiteFrom:frm.whiteFrom,bays:2,
    mashAt:(!tallLeft&&f===frm.mashFloor)?1:-1,
    skipSides:'w',vertBands:false
   });
   yL+=fh;yR+=fh;
  }

  /* Yemeni central-stairwell switchback stairs & upper floor slabs inside the primary tall shaft */
  {
   const px0=tallLeft?x0:xCourtR,px1=tallLeft?xCourtL:x1;
   const ys=[.08,gh];
   let cy=gh;
   for(let f=0;f<nShaft;f++){cy+=frm.levels[f+1];ys.push(cy);}
   dsModTowerStairs(px0,z0,px1,z1,ys,H,{});
  }

  /* High arched skybridge linking left & right shafts across the entry court */
  dsModSkybridge(xCourtL-.08,xCourtR+.08,frm.bridge.y0,frm.bridge.h,zMid,frm.bridge.d,H);

  /* Crowning 6th-storey mafraj on tall shaft; horned parapet on secondary shaft */
  const topL=dsRoof(x0+.18,cliff?z0:z0+.18,xCourtL-.08,z1-.18,yL,{style:'urban',walk:false});
  const topR=dsRoof(xCourtR+.08,cliff?z0:z0+.18,x1-.18,z1-.18,yR,{style:'urban',walk:false});
  if(tallLeft){
   dsParapet(x0+.18,cliff?z0:z0+.18,xCourtL-.08,z1-.18,topL,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.88});
   const mz1=(cliff?z0:z0+.18)+(z1-.18-(cliff?z0:z0+.18))*frm.mafraj.depthFrac;
   dsMafraj(x0+.32,cliff?z0:z0+.26,xCourtL-.22,mz1,topL,{h:frm.mafraj.h,shibam,cliffRear:cliff,hollow:false});
   dsParapet(xCourtR+.08,cliff?z0:z0+.18,x1-.18,z1-.18,topR,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.85});
  }else{
   dsParapet(xCourtR+.08,cliff?z0:z0+.18,x1-.18,z1-.18,topR,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.88});
   const mz1=(cliff?z0:z0+.18)+(z1-.18-(cliff?z0:z0+.18))*frm.mafraj.depthFrac;
   dsMafraj(xCourtR+.22,cliff?z0:z0+.26,x1-.32,mz1,topR,{h:frm.mafraj.h,shibam,cliffRear:cliff,hollow:false});
   dsParapet(x0+.18,cliff?z0:z0+.18,xCourtL-.08,z1-.18,topL,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.85});
  }
  dsMizab(x1-.20,topR,.5,zMid,PI*.5,{});
  if(twinDrn)dsMizab(x0+.20,topL,.5,zMid,-PI*.5,{});
  dsDrawGrafts(H,{
   door:{x:courtCx,y:0,z:z1,ry:0,w:dw,h:dh},
   yard:{x:courtCx+frm.chir*1.85,y:0,z:z1+.38,ry:0}
  });
  return;
 }

 /* ---- B. DAR AL-HAJAR STEPPED MANSION (rich, 3 -> 5 -> 7 stepped rear-high cascading terraces) ---- */
 if(frm.kind==='dar_al_hajar_stepped'){
  const P0=dsStepPlan({
   w:Wd,d:Dd,
   tiers:frm.tiers.map(t=>({back:0,front:t.frontFrac,wFrac:t.wFrac,xOff:t.xOff,y0:0,h:t.h}))
  });
  const T0=P0.tiers[0],T1=P0.tiers[1],T2=P0.tiers[2];
  const zShift=z0-T0.z0;
  const Z=z=>z+zShift;

  const gh=frm.groundH,dw=frm.doorW,dh=frm.doorH,doorX=frm.doorX;
  const wA=doorX<0?T0.w*.68:T0.w*.22,wB=doorX<0?T0.w*.86:T0.w*.40;
  dsRing(T0.x0,Z(T0.z0),T0.x1,Z(T0.z1),0,gh,{
   mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,cliffRear:cliff,
   holes:{
    s:[{at:doorX-T0.x0,w:dw,y:0,h:dh},{at:wA,w:.78,y:1.45,h:.98},{at:wB,w:.78,y:1.45,h:.98}],
    e:[{at:T0.d*.32,w:.74,y:1.5,h:.94},{at:T0.d*.70,w:.74,y:1.5,h:.94}],
    w:[{at:T0.d*.32,w:.74,y:1.5,h:.94},{at:T0.d*.70,w:.74,y:1.5,h:.94}]
   }
  });
  dsModPortal(doorX,0,Z(T0.z1),0,dw,dh,H,{ablaq:true,split:true,name:H.id+' mansion gate'});
  dsModWin(T0.x0+wA,1.45,Z(T0.z1),0,.78,.98,H,{solid:false});
  dsModWin(T0.x0+wB,1.45,Z(T0.z1),0,.78,.98,H,{solid:false});
  for(const fz of[.32,.70]){
   dsModWin(T0.x1,1.5,Z(T0.z1)-T0.d*fz,PI*.5,.74,.94,H,{solid:false});
   dsModWin(T0.x0,1.5,Z(T0.z1)-T0.d*fz,-PI*.5,.74,.94,H,{solid:false});
  }
  dsModFurnishUrban(T0.x0,Z(T0.z0),T0.x1,Z(T0.z1),doorX,H);
  dsTarget(doorX,.08,Z(T0.z1)-2.1,'mansion entry hall');

  /* 2nd floor of Tier 0 */
  const m2h=T0.h-gh;
  dsModTowerStorey(T0.x0+.06,cliff?Z(T0.z0):Z(T0.z0)+.06,T0.x1-.06,Z(T0.z1)-.06,gh,m2h,0,H,{
   cliffRear:cliff,whiteFrom:frm.whiteFrom,bays:5,mashAt:-1
  });
  const t0Top=dsRoof(T0.x0+.06,cliff?Z(T0.z0):Z(T0.z0)+.06,T0.x1-.06,Z(T0.z1)-.06,T0.h,{style:'urban',walk:false});
  dsParapet(T0.x0+.06,Z(T1.z1)-.10,T0.x1-.06,Z(T0.z1)-.06,t0Top,{style:'urban',h:.88,shibam,screen:screenOn,skip:'n'});
  W((T1.x0+T1.x1)*.5,t0Top+.02,(Z(T1.z1)+Z(T0.z1))*.5,0,()=>{
   FURNISH('nomad_floor_lantern',-2.2,0,0,0,{setting:'outdoor'});
   FURNISH('nomad_date_baskets',2.0,0,0,0,{setting:'outdoor'});
  });

  /* Tier 1: 2 middle storeys stepping back from front terrace */
  const f1h=T1.h*.5;
  for(let f=0;f<2;f++){
   dsModTowerStorey(T1.x0,cliff?Z(T1.z0):Z(T1.z0)+.08,T1.x1,Z(T1.z1),t0Top+f*f1h,f1h,f+1,H,{
    cliffRear:cliff,whiteFrom:frm.whiteFrom,bays:4,
    mashAt:f===1?(frm.chir>0?2:1):-1
   });
  }
  const t1Top=dsRoof(T1.x0,cliff?Z(T1.z0):Z(T1.z0)+.08,T1.x1,Z(T1.z1),t0Top+T1.h,{style:'urban',walk:false});
  dsParapet(T1.x0,Z(T2.z1)-.10,T1.x1,Z(T1.z1),t1Top,{style:'urban',h:.86,shibam,screen:screenOn,skip:'n'});

  /* Tier 2: 2 upper rear-spine tower storeys + 7th-storey crowning mafraj belvedere */
  const f2h=T2.h*.5;
  for(let f=0;f<2;f++){
   dsModTowerStorey(T2.x0,cliff?Z(T2.z0):Z(T2.z0)+.12,T2.x1,Z(T2.z1),t1Top+f*f2h,f2h,f+3,H,{
    cliffRear:cliff,whiteFrom:frm.whiteFrom,bays:3,
    mashAt:f===0?1:-1
   });
  }
  const t2Top=dsRoof(T2.x0,cliff?Z(T2.z0):Z(T2.z0)+.12,T2.x1,Z(T2.z1),t1Top+T2.h,{style:'urban',walk:false});
  /* Continuous Yemeni switchback stair climbing through all 3 stepped tiers (ground -> 2F -> T1 -> T2 roof) */
  {
   const wt=DS_CFG.WALL_URB;
   const ys=[.08,gh,t0Top,t0Top+f1h,t1Top,t1Top+f2h,t2Top];
   dsModTowerStairs(T2.x0,Z(T2.z0),T2.x1,Z(T2.z1),ys,H,{
    slabFor(i){
     const T=i<=1?T0:(i<=3?T1:T2);
     return{x0:T.x0+wt,x1:T.x1-wt,z0:Z(T.z0)+wt,z1:Z(T.z1)-wt};
    }
   });
  }
  dsParapet(T2.x0,cliff?Z(T2.z0):Z(T2.z0)+.12,T2.x1,Z(T2.z1),t2Top,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff});
  dsMafraj(T2.x0+.42,cliff?Z(T2.z0):Z(T2.z0)+.22,T2.x1-.42,Z(T2.z1)-.95,t2Top,{
   h:frm.mafraj.h,shibam,cliffRear:cliff,hollow:false
  });

  dsMizab(T0.x1-.12,t0Top,.5,Z(T0.z1)-1.8,PI*.5,{});
  dsMizab(T1.x0+.12,t1Top,t0Top+.2,Z(T1.z1)-1.5,-PI*.5,{});
  dsDrawGrafts(H,{
   door:{x:doorX,y:0,z:Z(T0.z1),ry:0,w:dw,h:dh},
   yard:{x:doorX+frm.chir*2.1,y:0,z:Z(T0.z1)+.38,ry:0}
  });
  return;
 }

 /* ---- C. SINGLE-TOWER URBAN FRAMES (narrow_artisan_tower, souq_arcade_tower, burgher_mafraj_tower, corner_oriel_tower) ---- */
 const gh=frm.groundH,dw=frm.doorW,dh=frm.doorH,doorX=frm.doorX;
 const isSouq=frm.kind==='souq_arcade_tower';
 const isCorner=frm.kind==='corner_oriel_tower';
 const shopX=isSouq?(frm.chir*(Wd*.22)):0,shopW=1.68,shopH=2.18;

 const sHoles=[{at:doorX-x0,w:dw,y:0,h:dh}];
 if(isSouq){
  sHoles.push({at:shopX-x0,w:shopW,y:.74,h:shopH-.74});
 }else if(frm.kind==='narrow_artisan_tower'){
  sHoles.push({at:Wd*.18,w:.38,y:2.05,h:.54},{at:Wd*.82,w:.38,y:2.05,h:.54});
 }else{
  const wxSide=doorX<=0?Wd*.76:Wd*.24;
  sHoles.push({at:wxSide,w:.68,y:1.52,h:.88});
 }

 const eHoles=isCorner&&frm.orielCorner>0?[{at:Dd*.45,w:1.18,y:0,h:2.10},{at:Dd*.80,w:.68,y:1.50,h:.88}]:[{at:Dd*.5,w:.56,y:1.65,h:.78}];
 const wHoles=isCorner&&frm.orielCorner<0?[{at:Dd*.45,w:1.18,y:0,h:2.10},{at:Dd*.80,w:.68,y:1.50,h:.88}]:[{at:Dd*.5,w:.56,y:1.65,h:.78}];

 dsRing(x0,z0,x1,z1,0,gh,{
  mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,cliffRear:cliff,
  holes:{s:sHoles,e:eHoles,w:wHoles}
 });

 dsModPortal(doorX,0,z1,0,dw,dh,H,{name:H.id+' street door'});
 if(isSouq){
  dsModSouqFront(shopX,z1,shopW,shopH,H);
 }else if(frm.kind==='narrow_artisan_tower'){
  for(const fx of[.18,.82])svPane(x0+Wd*fx,2.05,z1-.06,0,.36,.50,{kind:'frosted',solid:false});
 }else{
  const wxSide=doorX<=0?Wd*.76:Wd*.24;
  dsModWin(x0+wxSide,1.52,z1,0,.68,.88,H,{solid:false,shutters:false});
 }

 if(isCorner){
  const cs=frm.orielCorner;
  const flankX=cs>0?x1:x0,flankYaw=cs>0?PI*.5:-PI*.5;
  dsModPortal(flankX,0,z1-Dd*.45,flankYaw,1.18,2.10,H,{name:H.id+' corner door'});
  dsModWin(flankX,1.50,z1-Dd*.80,flankYaw,.68,.88,H,{solid:false});
  svPane(cs>0?x0+.06:x1-.06,1.65,zMid,-flankYaw,.52,.74,{kind:'frosted',solid:false});
 }else{
  svPane(x1-.06,1.65,zMid,PI*.5,.52,.74,{kind:'frosted',solid:false});
  svPane(x0+.06,1.65,zMid,-PI*.5,.52,.74,{kind:'frosted',solid:false});
 }

 dsModFurnishUrban(x0,z0,x1,z1,doorX,H);
 dsTarget(doorX,.08,zMid,'ground room');
 dsJussRing(x0,z0,x1,z1,gh-.32,{h:.30,kind:dsModFriezeKind(H,0),cliffRear:cliff});

 /* Corbelled timber overhang brackets under upper floors on souq_arcade_tower */
 const zFrontUpper=isSouq?(z1+frm.corbel):z1;
 if(isSouq){
  svNoWalk(()=>{
   const nb=Math.max(5,Math.round(Wd/1.15));
   for(let i=0;i<=nb;i++){
    const bx=x0+.22+i*((Wd-.44)/nb);
    beam('cedar',[bx,gh-.34,z1-.04],[bx,gh+.02,zFrontUpper],.075,P('cedar'),false,0,.10);
   }
   box('cedar',0,gh-.04,(z1+zFrontUpper)*.5,Wd,.10,frm.corbel+.12,P('cedar'));
  });
 }

 /* Upper shaft storeys */
 const nUpper=frm.mafraj?(frm.levels.length-2):(frm.levels.length-1);
 let y=gh,orielY=0,orielTwoH=0;
 for(let f=0;f<nUpper;f++){
  const fh=frm.levels[f+1],ins=isSouq?(f*.04):((f+1)*.05);
  const inOriel=isCorner&&(f===frm.orielStartFloor||f===frm.orielStartFloor+1);
  if(isCorner&&f===frm.orielStartFloor)orielY=y+.36;
  if(inOriel)orielTwoH+=fh;
  dsModTowerStorey(x0+ins,cliff?z0:z0+ins,x1-ins,zFrontUpper-ins,y,fh,f,H,{
   cliffRear:cliff,
   whiteFrom:frm.whiteFrom,
   bays:frm.bays,
   mashAt:(!isCorner&&f===frm.mashFloor)?(frm.bays>=3?1:(frm.chir>0?1:0)):-1,
   sideMash:!isCorner&&frm.bays>=3,
   sideMashFloor:nUpper-1,
   sideMashSide:frm.chir,
   skipCornerFront:inOriel,
   skipCornerSide:inOriel,
   cornerSide:frm.orielCorner,
   vertBands:frm.bays>=3
  });
  if(isCorner){
   const cx=frm.orielCorner>0?(x1-ins-.20):(x0+ins+.20);
   dsVertBand(cx,y+.05,y+fh-.38,zFrontUpper-ins,0,{w:.20});
  }
  y+=fh;
 }

 /* Yemeni central-stairwell switchback stairs & upper floor slabs climbing through every tower storey */
 {
  const ys=[.08,gh];
  let cy=gh;
  for(let f=0;f<nUpper;f++){cy+=frm.levels[f+1];ys.push(cy);}
  dsModTowerStairs(x0,z0,x1,z1,ys,H,{});
 }

 /* Two-storey corner cedar mashrabiya oriel on corner_oriel_tower */
 if(isCorner&&orielTwoH>0){
  const cIns=(frm.orielStartFloor+1)*.05;
  const cornerX=frm.orielCorner>0?(x1-cIns):(x0+cIns);
  dsModCornerOriel(cornerX,orielY,zFrontUpper-cIns,frm.orielCorner,orielTwoH-.52,H);
 }

 const rx0=x0+.20,rx1=x1-.20,rz0=cliff?z0:z0+.20,rz1=zFrontUpper-.20;
 const roofY=dsRoof(rx0,rz0,rx1,rz1,y,{style:'urban',walk:false});

 if(frm.mafraj){
  const mz1=rz0+(rz1-rz0)*frm.mafraj.depthFrac;
  if(isCorner){
   dsParapet(rx0,rz0,rx1,rz1,roofY,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.90});
   const mw=(rx1-rx0)*frm.mafraj.wFrac;
   const mx0=frm.mafraj.cornerSide<0?rx0+.16:(rx1-mw-.16);
   dsMafraj(mx0,rz0+(cliff?0:.14),mx0+mw,mz1,roofY,{h:frm.mafraj.h,shibam,cliffRear:cliff,hollow:true});
  }else{
   dsParapet(rx0,mz1-.10,rx1,rz1,roofY,{style:'urban',h:frm.paraH,shibam,screen:screenOn,skip:'n',hornScale:.92});
   dsMafraj(rx0+.16,rz0,rx1-.16,mz1,roofY,{h:frm.mafraj.h,shibam,cliffRear:cliff,hollow:true});
  }
 }else{
  dsParapet(rx0,rz0,rx1,rz1,roofY,{style:'urban',h:frm.paraH,shibam,screen:screenOn,cliffRear:cliff,hornScale:.88});
 }

 dsMizab(rx1-.12,roofY,.45,zMid+.6,PI*.5,{});
 if(twinDrn)dsMizab(rx0+.12,roofY,.45,zMid-.4,-PI*.5,{});
 if(!cliff&&!frm.mafraj)dsMizab(0,roofY,.45,rz0,PI,{});

 dsDrawGrafts(H,{
  door:{x:doorX,y:0,z:z1,ry:0,w:dw,h:dh},
  yard:{x:isSouq?doorX:(doorX+frm.chir*1.55),y:0,z:z1+.36,ry:0}
 });
}

/* ================================================================ 2. DASRI VILLAGE & OASIS DRAWER (6 vernacular archetypes) */
function dsModDrawVillage(H,o,declD){
 const frm=H.frame,cliff=!!o.cliff;
 const gm=dsModGroundWallMk(H);
 const madamikOn=H.slots.frieze==='madamik_courses'||gm.madamik;
 const lintelWash=H.slots.frieze==='qadad_lintel_wash';
 const crenelOn=H.slots['F.roof']==='crenel_mud_parapet'||H.slots['F.roof']==='oasis_dome_and_parapet';
 const Wd=frm.bodyW,Dd=frm.bodyD;
 const{z0,z1,zMid}=dsModZBounds(Dd,declD,cliff);
 const x0=-Wd*.5,x1=Wd*.5;

 W(0,0,zMid,0,()=>dsPlinth(Wd,Dd,{cliff,lo:o.lo,register:'village',mk:'rubble',anchorH:2.0}));

 /* ---- 1. ZABUR OVEN COTTAGE (poor, 1 storey + exterior solid-stone stair + smoking roof tabun oven) ---- */
 if(frm.kind==='zabur_oven_cottage'){
  const stSide=frm.stairSide,rw=frm.roomW;
  const rx0=stSide>0?x0:(x1-rw),rx1=rx0+rw;
  const gh=frm.groundH,dw=frm.doorW,dh=frm.doorH,doorX=frm.doorX;
  const winAt=doorX-(rx0+rw*.5)<=0?rw*.76:rw*.24;

  dsRing(rx0,z0,rx1,z1,0,gh,{
   t:DS_CFG.WALL_VIL,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,madamik:madamikOn,cliffRear:cliff,
   holes:{
    s:[{at:doorX-rx0,w:dw,y:0,h:dh},{at:winAt,w:.56,y:1.28,h:.68}],
    e:stSide<0?[{at:Dd*.5,w:.56,y:1.32,h:.68}]:[],
    w:stSide>0?[{at:Dd*.5,w:.56,y:1.32,h:.68}]:[]
   }
  });
  dsModPortal(doorX,0,z1,0,dw,dh,H,{name:H.id+' zabur door'});
  dsModWin(rx0+winAt,1.28,z1,0,.56,.68,H,{solid:false,lit:true});
  if(stSide<0)dsModWin(rx1,1.32,zMid,PI*.5,.56,.68,H,{solid:false});
  else dsModWin(rx0,1.32,zMid,-PI*.5,.56,.68,H,{solid:false});
  if(!cliff)dsModWin((rx0+rx1)*.5+.5,1.35,z0,PI,.52,.62,H,{solid:false});

  dsModFurnishVillage(rx0,z0,rx1,z1,doorX,H);
  dsTarget(doorX,.08,zMid,'zabur cottage room');

  const roofY=dsRoof(rx0,z0,rx1,z1,gh,{style:'village',cliffRear:cliff,walk:true});
  dsParapet(rx0,z0,rx1,z1,roofY,{style:'village',h:frm.paraH,cliffRear:cliff,skip:stSide>0?'e':'w'});
  const stX=stSide>0?(rx1+.40):(rx0-.40);
  svStair(stX,z1-.55,0,roofY,PI,{style:'solid',w:.76,run:3.65,mk:'rubble',col:P('rubble')});

  /* Smoking clay tabun bread oven & fuel brushwood stack on flat earth roof */
  const ox=stSide>0?(rx0+.95):(rx1-.95),oz=z0+1.15;
  svNoWalk(()=>{
   lathe('banco',ox,oz,[[.44,roofY],[.42,roofY+.34],[.25,roofY+.64],[.12,roofY+.76]],12,P('bancoL'));
   sph('glow',ox,roofY+.15,oz+.10,.055,new THREE.Color(1,.42,.12),.5,6);
   for(let b=0;b<4;b++){
    pole('timber',[ox+(stSide>0?.65:-.65),roofY+.05+b*.05,oz-.28],[ox+(stSide>0?.65:-.65),roofY+.05+b*.05,oz+.36],.032,P('timber'),5);
   }
  });
  smokeAt(ox,roofY+.82,oz,{r:.15,kind:'fire'});
  dsMizab(stSide>0?rx0+.05:rx1-.05,roofY,.5,zMid,stSide>0?-PI*.5:PI*.5,{wood:true,chute:false});
  dsDrawGrafts(H,{
   door:{x:doorX,y:0,z:z1,ry:0,w:dw,h:dh},
   yard:{x:doorX-stSide*1.25,y:0,z:z1+.34,ry:0}
  });
  return;
 }

 /* ---- 2. GRANARY CROFT (poor, 1 storey zabur dwelling + 1-2 battered mudbrick beehive silos on shared plinth) ---- */
 if(frm.kind==='granary_croft'){
  const cx0=frm.cotCx-frm.cotW*.5,cx1=frm.cotCx+frm.cotW*.5;
  const gh=frm.groundH,dw=frm.doorW,dh=frm.doorH,doorX=frm.doorX;
  const winX=doorX<frm.cotCx?(cx1-.85):(cx0+.85);

  dsRing(cx0,z0,cx1,z1,0,gh,{
   t:DS_CFG.WALL_VIL,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,madamik:madamikOn,cliffRear:cliff,
   holes:{
    s:[{at:doorX-cx0,w:dw,y:0,h:dh},{at:winX-cx0,w:.54,y:1.28,h:.66}],
    e:frm.chir<0?[{at:Dd*.5,w:.54,y:1.30,h:.66}]:[],
    w:frm.chir>0?[{at:Dd*.5,w:.54,y:1.30,h:.66}]:[]
   }
  });
  dsModPortal(doorX,0,z1,0,dw,dh,H,{name:H.id+' croft door'});
  dsModWin(winX,1.28,z1,0,.54,.66,H,{solid:false,lit:true});
  if(frm.chir<0)dsModWin(cx1,1.30,zMid,PI*.5,.54,.66,H,{solid:false});
  else dsModWin(cx0,1.30,zMid,-PI*.5,.54,.66,H,{solid:false});

  dsModFurnishVillage(cx0,z0,cx1,z1,doorX,H);
  dsTarget(doorX,.08,zMid,'croft dwelling');

  const roofY=dsRoof(cx0,z0,cx1,z1,gh,{style:'village',cliffRear:cliff,walk:false});
  dsParapet(cx0,z0,cx1,z1,roofY,{style:'village',h:frm.paraH,cliffRear:cliff});
  dsMizab(frm.chir>0?cx0+.05:cx1-.05,roofY,.5,zMid,frm.chir>0?-PI*.5:PI*.5,{wood:true,chute:false});

  /* Raised rubble rat-plinth + 1 or 2 battered beehive granary silos capped in whitewashed qadad */
  const sxMid=frm.siloCx,szSilo=z0+2.05;
  svNoWalk(()=>{
   box('rubble',sxMid,0,szSilo,frm.padW-.12,.66,3.45,P('rubble'));
   box('qadad',sxMid,.64,szSilo,frm.padW-.06,.05,3.50,P('qadadWarm'));
   if(frm.silos===2){
    dsModBeehiveSilo(sxMid-.82,szSilo,.68,.84,frm.siloH);
    dsModBeehiveSilo(sxMid+.82,szSilo-.10,.68,.88,frm.siloH+.12);
   }else{
    dsModBeehiveSilo(sxMid,szSilo,.68,1.06,frm.siloH);
   }
   /* Juniper-pole winnowing shade canopy in front of silos */
   const az0=z0+3.85,az1=z1-.32;
   for(const px of[sxMid-frm.padW*.42,sxMid+frm.padW*.42]){
    pole('timber',[px,0,az1],[px,2.30,az1],.05,P('timber'),6);
   }
   pole('timber',[sxMid-frm.padW*.46,2.28,az1],[sxMid+frm.padW*.46,2.28,az1],.048,P('timber'),6);
   box('roof',sxMid,2.32,(az0+az1)*.5,frm.padW-.10,.06,Math.max(.8,az1-az0),P('roofVil'));
  });
  FURNISH('job_winnowing_mat',sxMid-.35,.08,z1-1.15,0,{setting:'outdoor'});
  FURNISH('nomad_grain_sacks',sxMid+.45,.08,z1-1.10,-.25,{setting:'outdoor'});
  dsDrawGrafts(H,{
   door:{x:doorX,y:0,z:z1,ry:0,w:dw,h:dh},
   yard:{x:doorX,y:0,z:z1+.34,ry:0}
  });
  return;
 }

 /* ---- 3. WADI STEPPED HOUSE (middle, 2 storeys: 1-storey front hall + pergola terrace + 2-storey rear sleeping block) ---- */
 if(frm.kind==='wadi_stepped_house'){
  const gh=frm.groundH,uh=frm.levels[1],dw=frm.doorW,dh=frm.doorH,doorX=frm.doorX;
  const zStep=z0+Dd*frm.stepFrac;
  const winX=doorX<=0?(x1-1.45):(x0+1.45);

  dsRing(x0,z0,x1,z1,0,gh,{
   t:DS_CFG.WALL_VIL,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,madamik:madamikOn,cliffRear:cliff,
   holes:{
    s:[{at:doorX-x0,w:dw,y:0,h:dh},{at:winX-x0,w:.60,y:1.30,h:.72}],
    e:[{at:Dd*.35,w:.58,y:1.34,h:.70},{at:Dd*.74,w:.58,y:1.34,h:.70}],
    w:[{at:Dd*.35,w:.58,y:1.34,h:.70},{at:Dd*.74,w:.58,y:1.34,h:.70}]
   }
  });
  dsModPortal(doorX,0,z1,0,dw,dh,H,{name:H.id+' wadi door'});
  dsModWin(winX,1.30,z1,0,.60,.72,H,{solid:false,lit:true});
  for(const fz of[.35,.74]){
   dsModWin(x1,1.34,z1-Dd*fz,PI*.5,.58,.70,H,{solid:false});
   dsModWin(x0,1.34,z1-Dd*fz,-PI*.5,.58,.70,H,{solid:false});
  }
  if(lintelWash){
   svNoWalk(()=>box('qadad',0,gh-.11,zMid,Wd+.04,.11,Dd+(cliff?0:.04),P('qadadWarm')));
  }
  dsModFurnishVillage(x0,z0,x1,z1,doorX,H);
  dsTarget(doorX,.08,zMid,'wadi ground hall');

  const t1=dsRoof(x0,z0,x1,z1,gh,{style:'village',cliffRear:cliff,walk:false});
  dsParapet(x0,zStep-.10,x1,z1,t1,{style:'village',h:.60,crenel:crenelOn,skip:'n'});

  /* 2nd-storey rear sleeping block on [z0..zStep] */
  dsSolidTier(x0+.12,cliff?z0:z0+.12,x1-.12,zStep,t1,uh,{mk:'banco',madamik:madamikOn,cliffRear:cliff});
  for(const bx of[-Wd*.28,0,Wd*.28]){
   dsModWin(bx,t1+.82,zStep,0,.60,.74,H,{solid:true,lit:bx===0});
   if(!cliff&&bx!==0)dsModWin(bx,t1+.82,z0+.12,PI,.56,.68,H,{solid:true});
  }
  dsModWin(x1-.12,t1+.82,(z0+zStep)*.5,PI*.5,.58,.70,H,{solid:true});
  dsModWin(x0+.12,t1+.82,(z0+zStep)*.5,-PI*.5,.58,.70,H,{solid:true});
  const t2=dsRoof(x0+.12,cliff?z0:z0+.12,x1-.12,zStep,t1+uh,{style:'village',cliffRear:cliff,walk:false});
  dsParapet(x0+.12,cliff?z0:z0+.12,x1-.12,zStep,t2,{style:'village',h:frm.paraH,crenel:crenelOn,cliffRear:cliff});

  /* Juniper-pole & reed shade pergola over front roof terrace */
  svNoWalk(()=>{
   const pz=(zStep+z1)*.5,pw=Wd-2.2;
   for(const sx of[-pw*.5,pw*.5])pole('timber',[sx,t1,z1-.60],[sx,t1+2.00,z1-.60],.052,P('timber'),6);
   pole('timber',[-pw*.5-.15,t1+1.98,z1-.60],[pw*.5+.15,t1+1.98,z1-.60],.048,P('timber'),6);
   for(let i=0;i<5;i++){
    const rx=-pw*.44+i*(pw*.88/4);
    pole('timber',[rx,t1+2.02,zStep+.05],[rx,t1+2.02,z1-.48],.036,P('timber'),5);
   }
   box('roof',0,t1+2.06,pz,pw,.05,Math.max(.9,z1-zStep-.60),P('roofVil'));
  });
  dsMizab(x1-.18,t1,.5,z1-1.4,PI*.5,{wood:true,chute:false});
  dsDrawGrafts(H,{
   door:{x:doorX,y:0,z:z1,ry:0,w:dw,h:dh},
   yard:{x:doorX+frm.chir*1.55,y:0,z:z1+.34,ry:0}
  });
  return;
 }

 /* ---- 4. CAMEL COURT HOMESTEAD (middle, 1-2 storeys: walled courtyard + beast sablah & trough + rear house) ---- */
 if(frm.kind==='camel_court_homestead'){
  const zHouse=z0+frm.houseD,gh=frm.groundH,gateX=frm.doorX,gw=frm.doorW,ghDoor=frm.doorH;
  const sabSide=frm.court.sablahSide;
  const skipCourt=frm.court.wallShape==='L'?(sabSide>0?'nw':'ne'):'n';

  dsRing(x0,zHouse-.18,x1,z1,0,frm.court.wallH,{
   t:.40,mk:'banco',socle:.62,socleMk:'rubble',skip:skipCourt,
   holes:{s:[{at:gateX-x0,w:gw,y:0,h:ghDoor}]}
  });
  dsModPortal(gateX,0,z1,0,gw,ghDoor,H,{name:H.id+' court gate'});
  dsParapet(x0,zHouse-.18,x1,z1,frm.court.wallH,{style:'village',h:.30,skip:skipCourt});

  /* Open juniper-post caravan beast shade sablah & stone watering trough along sabSide wall */
  const sxIn=sabSide*(Wd*.5-2.65),sxWall=sabSide*(Wd*.5-.22);
  const sz0=zHouse+.35,sz1=z1-.55,szMid=(sz0+sz1)*.5;
  svNoWalk(()=>{
   for(const pz of[sz0+.35,szMid,sz1-.35]){
    pole('timber',[sxIn,0,pz],[sxIn,2.38,pz],.06,P('timber'),7);
   }
   pole('timber',[sxIn,2.35,sz0+.15],[sxIn,2.35,sz1-.15],.055,P('timber'),7);
   box('roof',(sxIn+sxWall)*.5,2.40,szMid,Math.abs(sxWall-sxIn)+.20,.07,sz1-sz0,P('roofVil'));
   const trX=sxIn+sabSide*.65;
   box('rubble',trX,0,szMid,.78,.48,2.85,P('rubble'));
   box('water',trX,.43,szMid,.56,.04,2.55,new THREE.Color(.24,.44,.46));
  });
  const propX=-sabSide*(Wd*.5-1.25);
  FURNISH('nomad_camel_saddle_rack',propX,.08,z1-1.45,sabSide>0?PI*.5:-PI*.5,{setting:'outdoor'});
  FURNISH('nomad_water_jars',propX,.08,zHouse+1.05,0,{setting:'outdoor'});
  dsTarget(gateX,.08,(zHouse+z1)*.5,'homestead camel court');

  /* Rear 1- or 2-storey mudbrick family house on [z0..zHouse] */
  const hDoorW=1.08,hDoorH=1.95;
  const hWinX=gateX<=0?(x1-1.85):(x0+1.85);
  dsRing(x0,z0,x1,zHouse,0,gh,{
   t:DS_CFG.WALL_VIL,mk:gm.mk,socle:gm.socle,socleMk:gm.socleMk,madamik:madamikOn,cliffRear:cliff,
   holes:{
    s:[{at:gateX-x0,w:hDoorW,y:0,h:hDoorH},{at:hWinX-x0,w:.58,y:1.28,h:.70}],
    e:[{at:frm.houseD*.5,w:.56,y:1.32,h:.68}],
    w:[{at:frm.houseD*.5,w:.56,y:1.32,h:.68}]
   }
  });
  dsModPortal(gateX,0,zHouse,0,hDoorW,hDoorH,H,{name:H.id+' house door'});
  dsModWin(hWinX,1.28,zHouse,0,.58,.70,H,{solid:false,lit:true});
  dsModWin(x1,1.32,(z0+zHouse)*.5,PI*.5,.56,.68,H,{solid:false});
  dsModWin(x0,1.32,(z0+zHouse)*.5,-PI*.5,.56,.68,H,{solid:false});
  dsModFurnishVillage(x0,z0,x1,zHouse,gateX,H);
  dsTarget(gateX,.08,(z0+zHouse)*.5,'homestead house room');

  const r1=dsRoof(x0,z0,x1,zHouse,gh,{style:'village',cliffRear:cliff,walk:false});
  if(frm.storeys===2){
   const uh=frm.levels[1];
   const ux0=sabSide>0?x0+.12:(x0+Wd*.32),ux1=sabSide>0?(x1-Wd*.32):(x1-.12);
   if(sabSide>0)dsParapet(ux1-.10,z0,x1,zHouse,r1,{style:'village',h:.56,cliffRear:cliff,skip:'w'});
   else dsParapet(x0,z0,ux0+.10,zHouse,r1,{style:'village',h:.56,cliffRear:cliff,skip:'e'});
   dsSolidTier(ux0,cliff?z0:z0+.12,ux1,zHouse-.12,r1,uh,{mk:'banco',madamik:madamikOn,cliffRear:cliff});
   for(const s of[-1,1])dsModWin((ux0+ux1)*.5+s*1.05,r1+.80,zHouse-.12,0,.58,.70,H,{solid:true,lit:s<0});
   const r2=dsRoof(ux0,cliff?z0:z0+.12,ux1,zHouse-.12,r1+uh,{style:'village',cliffRear:cliff,walk:false});
   dsParapet(ux0,cliff?z0:z0+.12,ux1,zHouse-.12,r2,{style:'village',h:frm.paraH,crenel:crenelOn,cliffRear:cliff});
  }else{
   dsParapet(x0,z0,x1,zHouse,r1,{style:'village',h:frm.paraH,crenel:crenelOn,cliffRear:cliff});
  }
  dsMizab(x0+.12,r1,.5,(z0+zHouse)*.5,-PI*.5,{wood:true,chute:false});
  dsDrawGrafts(H,{
   door:{x:gateX,y:0,z:z1,ry:0,w:gw,h:ghDoor},
   yard:{x:gateX-sabSide*1.65,y:0,z:z1+.34,ry:0}
  });
  return;
 }

 /* ---- 5. OASIS FACTOR HOUSE (rich, 2-3 storeys: forecourt halite salt store + stepped horned elder tower) ---- */
 if(frm.kind==='oasis_factor_house'){
  const foreD=frm.court.foreD,zFore=z1-foreD,gh=frm.groundH;
  const gateX=frm.doorX,gw=frm.doorW,ghDoor=frm.doorH,stSide=frm.court.storeSide;

  /* Forecourt enclosure + shaded open-pier halite salt-block pallet store */
  dsRing(x0,zFore-.18,x1,z1,0,2.45,{
   t:.42,mk:'banco',socle:.72,socleMk:'rubble',skip:'n',
   holes:{s:[{at:gateX-x0,w:gw,y:0,h:ghDoor}]}
  });
  dsModPortal(gateX,0,z1,0,gw,ghDoor,H,{name:H.id+' factor gate'});
  dsParapet(x0,zFore-.18,x1,z1,2.45,{style:'village',h:.34,crenel:crenelOn,skip:'n'});

  const halX=stSide*(Wd*.5-1.95),halZ=(zFore+z1)*.5;
  svNoWalk(()=>{
   for(const pz of[zFore+.45,z1-.45]){
    pole('timber',[halX-stSide*1.1,0,pz],[halX-stSide*1.1,2.42,pz],.058,P('timber'),6);
   }
   box('roof',halX,2.44,halZ,2.55,.07,foreD-.55,P('roofVil'));
   box('timber',halX,.08,halZ,1.55,.10,1.20,P('timber'));
   for(let lv=0;lv<3;lv++)for(let c=0;c<2;c++){
    box('halite',halX-.34+c*.68,.18+lv*.28,halZ,.52,.26,.96,P('halite'));
   }
  });
  FURNISH('job_salt_tub',-stSide*(Wd*.5-1.25),.08,z1-1.15,0,{setting:'outdoor'});
  FURNISH('nomad_date_baskets',-stSide*(Wd*.5-1.25),.08,zFore+.95,0,{setting:'outdoor'});
  dsTarget(gateX,.08,halZ,'factor forecourt');

  /* Rear 2- or 3-storey stone-and-mudbrick elder/factor house on [z0..zFore] */
  const hDoorW=1.14,hDoorH=1.98;
  const hWinX=gateX<=0?(x1-1.75):(x0+1.75);
  dsRing(x0,z0,x1,zFore,0,gh,{
   t:DS_CFG.WALL_VIL,mk:'rubble',socle:0,cliffRear:cliff,
   holes:{
    s:[{at:gateX-x0,w:hDoorW,y:0,h:hDoorH},{at:hWinX-x0,w:.60,y:1.38,h:.72}],
    e:[{at:(zFore-z0)*.5,w:.58,y:1.42,h:.72}],
    w:[{at:(zFore-z0)*.5,w:.58,y:1.42,h:.72}]
   }
  });
  dsModPortal(gateX,0,zFore,0,hDoorW,hDoorH,H,{name:H.id+' factor hall door'});
  dsModWin(hWinX,1.38,zFore,0,.60,.72,H,{solid:false,lit:true});
  dsModWin(x1,1.42,(z0+zFore)*.5,PI*.5,.58,.72,H,{solid:false});
  dsModWin(x0,1.42,(z0+zFore)*.5,-PI*.5,.58,.72,H,{solid:false});
  svNoWalk(()=>box('qadad',0,gh-.12,(z0+zFore)*.5,Wd+.04,.12,(zFore-z0)+(cliff?0:.04),P('qadadWarm')));

  dsModFurnishVillage(x0,z0,x1,zFore,gateX,H);
  dsTarget(gateX,.08,(z0+zFore)*.5,'factor hall');

  const t1=dsRoof(x0,z0,x1,zFore,gh,{style:'village',cliffRear:cliff,walk:false});
  const z2=zFore-1.35,u1=frm.levels[1];
  dsParapet(x0,z2-.10,x1,zFore,t1,{style:'village',h:.58,skip:'n'});
  dsSolidTier(x0+.14,cliff?z0:z0+.14,x1-.14,z2,t1,u1,{mk:'banco',madamik:madamikOn,cliffRear:cliff});
  for(const bx of[-Wd*.28,0,Wd*.28]){
   dsModWin(bx,t1+.80,z2,0,.62,.76,H,{solid:true,lit:true});
   if(!cliff&&bx!==0)dsModWin(bx,t1+.80,z0+.14,PI,.56,.70,H,{solid:true});
  }
  dsModWin(x1-.14,t1+.80,(z0+z2)*.5,PI*.5,.60,.72,H,{solid:true});
  dsModWin(x0+.14,t1+.80,(z0+z2)*.5,-PI*.5,.60,.72,H,{solid:true});
  const t2=dsRoof(x0+.14,cliff?z0:z0+.14,x1-.14,z2,t1+u1,{style:'village',cliffRear:cliff,walk:false});

  if(frm.storeys===3){
   const z3=z2-1.55,u2=frm.levels[2];
   dsParapet(x0+.14,z3-.10,x1-.14,z2,t2,{style:'village',h:.58,skip:'n'});
   dsSolidTier(x0+.72,cliff?z0:z0+.22,x1-.72,z3,t2,u2,{mk:'banco',madamik:madamikOn,cliffRear:cliff});
   for(const bx of[-1.85,0,1.85])dsModWin(bx,t2+.78,z3,0,.62,.74,H,{solid:true,lit:bx===0});
   dsModWin(x1-.72,t2+.78,(z0+z3)*.5,PI*.5,.58,.70,H,{solid:true});
   dsModWin(x0+.72,t2+.78,(z0+z3)*.5,-PI*.5,.58,.70,H,{solid:true});
   const t3=dsRoof(x0+.72,cliff?z0:z0+.22,x1-.72,z3,t2+u2,{style:'village',cliffRear:cliff,walk:false});
   dsParapet(x0+.72,cliff?z0:z0+.22,x1-.72,z3,t3,{style:'village',h:frm.paraH,crenel:true,cliffRear:cliff});
  }else{
   dsParapet(x0+.14,cliff?z0:z0+.14,x1-.14,z2,t2,{style:'village',h:frm.paraH,crenel:true,cliffRear:cliff});
  }
  dsMizab(x1-.18,t1,.5,(z0+zFore)*.5,PI*.5,{wood:true,chute:false});
  dsDrawGrafts(H,{
   door:{x:gateX,y:0,z:z1,ry:0,w:gw,h:ghDoor},
   yard:{x:gateX-stSide*1.55,y:0,z:z1+.34,ry:0}
  });
  return;
 }

 /* ---- 6. MINI OASIS QASR (rich, 3 storeys <= 12.6 m: curtain walls, corner burj drum tower, cedar gate & dome) ---- */
 const cH=frm.curtainH,gw=frm.doorW,ghDoor=frm.doorH;
 dsRing(x0,z0,x1,z1,0,cH,{
  t:.52,mk:'banco',socle:1.10,socleMk:'rubble',madamik:true,cliffRear:cliff,
  holes:{
   s:[{at:Wd*.5,w:gw,y:0,h:ghDoor},{at:Wd*.24,w:.30,y:2.85,h:.70},{at:Wd*.76,w:.30,y:2.85,h:.70}],
   e:[{at:Dd*.45,w:.30,y:2.85,h:.70}],
   w:[{at:Dd*.45,w:.30,y:2.85,h:.70}]
  }
 });
 dsParapet(x0,z0,x1,z1,cH,{style:'village',h:.62,crenel:true,cliffRear:cliff});

 /* Projecting machicolated gatehouse barbican & studded double cedar gate at (0, z1) */
 svNoWalk(()=>{
  for(const sx of[-1,1])box('banco',sx*1.65,0,z1+.24,.72,cH+1.15,.52,P('banco'));
  box('banco',0,ghDoor+.28,z1+.24,4.02,cH+1.15-(ghDoor+.28),.52,P('banco'));
  box('qadad',0,cH+1.05,z1+.24,4.10,.10,.58,P('qadadWarm'));
  for(let i=0;i<5;i++)cone('qadad',-1.56+i*.78,cH+1.15,z1+.24,.15,.22,P('qadadWarm'),4);
 });
 dsModPortal(0,0,z1+.08,0,gw,ghDoor,H,{name:H.id+' qasr gate'});

 /* Cylindrical corner burj drum tower with triangular crenellations */
 const bSide=frm.burj.side;
 const bxBurj=bSide*(Wd*.5-1.35),bzBurj=z1-1.35;
 dsModBurjTower(bxBurj,bzBurj,frm.burj.rBase,frm.burj.rTop,frm.burj.h,cliff);
 dsMizab(bxBurj+bSide*frm.burj.rTop,frm.burj.h,1.1,bzBurj,bSide>0?PI*.5:-PI*.5,{wood:true,chute:false});

 /* Rear 3-storey fortified keeper's residence on [z0..zKeep] */
 const zKeep=z0+frm.keepD,gh=frm.groundH,u1=frm.levels[1],u2=frm.levels[2];
 dsRing(x0+.45,z0+(cliff?0:.45),x1-.45,zKeep,0,gh,{
  t:.44,mk:'banco',socle:.75,socleMk:'rubble',madamik:true,cliffRear:cliff,
  holes:{s:[{at:(Wd-.9)*.5,w:1.18,y:0,h:2.00},{at:(Wd-.9)*.22,w:.58,y:1.30,h:.70},{at:(Wd-.9)*.78,w:.58,y:1.30,h:.70}]}
 });
 dsModPortal(0,0,zKeep,0,1.18,2.00,H,{name:H.id+' qasr keep door'});
 dsModWin(-(Wd*.26),1.30,zKeep,0,.58,.70,H,{solid:false,lit:true});
 dsModWin(Wd*.26,1.30,zKeep,0,.58,.70,H,{solid:false});
 dsModFurnishVillage(x0+.5,z0+.5,x1-.5,zKeep,0,H);
 dsTarget(0,.08,(z0+zKeep)*.5,'qasr keep hall');

 const k1=dsRoof(x0+.45,z0+(cliff?0:.45),x1-.45,zKeep,gh,{style:'village',cliffRear:cliff,walk:false});
 dsSolidTier(x0+.65,z0+(cliff?0:.52),x1-.65,zKeep-.35,k1,u1,{mk:'banco',madamik:true,cliffRear:cliff});
 for(const wx of[-3.2,-1.1,1.1,3.2])dsModWin(wx,k1+.76,zKeep-.35,0,.60,.72,H,{solid:true,lit:Math.abs(wx)<1.5});
 const k2=dsRoof(x0+.65,z0+(cliff?0:.52),x1-.65,zKeep-.35,k1+u1,{style:'village',cliffRear:cliff,walk:false});
 dsParapet(x0+.65,z0+(cliff?0:.52),x1-.65,zKeep-.35,k2,{style:'village',h:.56,cliffRear:cliff});

 /* 3rd-storey rear watch room (total apex <= 12.2 m, strictly <= 12.6 m!) */
 dsSolidTier(-3.1,z0+(cliff?0:.60),3.1,zKeep-1.15,k2,u2,{mk:'banco',madamik:true,cliffRear:cliff});
 for(const wx of[-1.65,0,1.65])dsModWin(wx,k2+.74,zKeep-1.15,0,.60,.72,H,{solid:true,lit:wx===0});
 const k3=dsRoof(-3.1,z0+(cliff?0:.60),3.1,zKeep-1.15,k2+u2,{style:'village',cliffRear:cliff,walk:false});
 dsParapet(-3.1,z0+(cliff?0:.60),3.1,zKeep-1.15,k3,{style:'village',h:frm.paraH,crenel:true,cliffRear:cliff});

 /* Whitewashed courtyard dome chamber on opposite front corner (dSide = -bSide) */
 const dSide=frm.dome.side;
 const dx0=dSide<0?(x0+.55):(x1-4.35),dx1=dx0+3.80;
 const dz0=zKeep+.25,dz1=dz0+3.80;
 dsSolidTier(dx0,dz0,dx1,dz1,0,3.65,{mk:'banco',madamik:true});
 const dRoof=dsRoof(dx0,dz0,dx1,dz1,3.65,{style:'village',poles:false,walk:false});
 dsDome((dx0+dx1)*.5,dRoof,(dz0+dz1)*.5,frm.dome.r,frm.dome.h,{style:'village',col:P('qadadWarm'),drumH:.32,pegs:true});

 /* Inner oasis courtyard well & caravan supplies (off-axis from x = 0 walk path!) */
 const wellX=bSide*2.45,wellZ=(zKeep+z1-2.2)*.5;
 svNoWalk(()=>{
  cyl('rubble',wellX,0,wellZ,.92,.72,P('rubble'),14);
  cyl('water',wellX,.38,wellZ,.68,.04,new THREE.Color(.16,.42,.48),12);
 });
 FURNISH('nomad_supply_bales',bSide*(Wd*.5-1.55),.08,zKeep+1.35,.2,{setting:'outdoor'});
 FURNISH('nomad_floor_lantern',-1.45,.08,z1-2.45,0,{setting:'outdoor'});
 dsTarget(0,.08,(zKeep+z1)*.5,'qasr courtyard');

 dsDrawGrafts(H,{
  door:{x:0,y:0,z:z1+.08,ry:0,w:gw,h:ghDoor},
  yard:{x:-bSide*2.55,y:0,z:z1+.36,ry:0}
 });
}

function dsModDraw(H,o){
 o=o||{};
 const declD=o.declD==null?H.lot.d:o.declD;
 if(H.register==='urban'){
  dsModDrawUrban(H,o,declD);
 }else{
  dsModDrawVillage(H,o,declD);
 }
}

function dsModMakeDef(key,name,seedNum,tierIdx,defaultReg,defaultWealth,isMix){
 const boxSpec=DSMOD.MOD_BOX[key];
 const tags=defaultReg==='urban'?
  DS_URB_TAGS(defaultWealth,boxSpec.types,'house',isMix?'trading':null):
  DS_VIL_TAGS(defaultWealth,boxSpec.types,'house',null);
 defBuilding({
  key,
  name,
  seed:seedNum,
  variants:6,
  cls:'building',
  kind:'house',
  frag:'kits/dasri',
  tags,
  w:boxSpec.w,
  d:boxSpec.d,
  h:boxSpec.h,
  budget:boxSpec.register==='urban'?120000:95000,
  cut:true,
  note:'Modular Dasri '+defaultReg+' '+defaultWealth+' dwelling powered by DSMOD on KMODHOUSE with dual standalone and cliff-locked massing.',
  build(o){
   const opt=o||{};
   const v=opt.v|0;
   const reg=opt.register||(isMix?(['urban','village','urban','village','urban','village'][v%6]):defaultReg);
   const wealth=opt.wealth||(isMix?(['poor','middle','middle','rich','rich','poor'][v%6]):defaultWealth);
   const hSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,tierIdx,v):KRAND.hash(seedNum,tierIdx,v));
   const id=opt.id!=null?opt.id:(key+'#'+v);
   const defaultMix=(isMix&&typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.catch_caravan_crossing)?
    KMODHOUSE.PRESET_POLICIES.catch_caravan_crossing.detailMix:null;
   const dm=opt.detailMix!==undefined?opt.detailMix:defaultMix;
   const H=opt.house||DSMOD.house({
    register:reg,
    wealth,
    frame:opt.frame,
    wall_tradition:opt.wall_tradition,
    seed:hSeed,
    id,
    world:opt.world,
    detailMix:dm
   });
   const D=dsInitRec(opt,H.register);
   if(D){
    D.shibam=!!H.style.shibam;
    D.wallTradition=H.slots.wall_tradition;
    D.modFrame=H.frame.kind;
   }
   if(typeof CURREC!=='undefined'&&CURREC){
    CURREC.dsmod=H;
   }
   dsModDraw(H,Object.assign({},opt,{declD:boxSpec.d}));
  }
 });
}

if(typeof defBuilding==='function'){
 dsModMakeDef('ds_mod_jabal_poor','Modular Jabal urban poor tower house',8151,1,'urban','poor',false);
 dsModMakeDef('ds_mod_jabal_mid','Modular Jabal urban middle burgher tower',8152,2,'urban','middle',false);
 dsModMakeDef('ds_mod_jabal_rich','Modular Jabal urban rich merchant tower',8153,3,'urban','rich',false);
 dsModMakeDef('ds_mod_vil_poor','Modular Dasri village poor zabur cottage',8251,4,'village','poor',false);
 dsModMakeDef('ds_mod_vil_mid','Modular Dasri village middle wadi house',8252,5,'village','middle',false);
 dsModMakeDef('ds_mod_vil_rich','Modular Dasri oasis rich factor and qasr',8253,6,'village','rich',false);
 dsModMakeDef('ds_mod_caravan_mix','Modular Catch caravan crossing mixed house',8254,7,'urban','middle',true);
}

if(typeof module!=='undefined'){
 module.exports={dsModDraw,dsModDrawUrban,dsModDrawVillage,dsModMakeDef};
}
