/* prefix: sm */
/* ================================================================= SHUMARI: modular houses, drawer & defs (88r)
   [draw]. smModDraw(H) draws any SMMOD record (88p) across all 11 caste/regional frames:
     - cadet  (-ko): basalt_cell, ishigaki_split, gedu_cadet_hall
     - hearth (-ra): hearth_townhouse, gorge_cantilever, artisan_ell_court, sabil_corner_house
     - sword  (-su): domed_qa_a_villa, twin_qubba_compound, mamluk_bayt_court, kars_tower_house (all Giant-cleared)
     - doriyan / south_dalab regional mode: overhanging tile eaves, travertine arcaded loggias, mirror (-1) qubbas & Dalab grafts
   Registers sm-mod-cadet (8281), sm-mod-hearth (8282), sm-mod-sword (8283), and sm-mod-doriyan (8284), binding CURREC.ix = H.interior
   for core/engine/91i-interiors.js (?interiors=1) and placing Shumari / Giant Gedu-su fallback catalog furniture otherwise. */

function smModFurnishFallback(H){
 const F=H.frame,M=F.main,y=F.plinth+.02;
 const wx=M.cx,wz=M.cz,hw=M.w*.5-.95,hd=M.d*.5-.95;
 if(H.caste==='sword'){
  /* Giant-scale Gedu-su & Sword-caste furniture along walls leaving center walk clear */
  FURNISH('shumari_giant_divan',wx-Math.max(1.2,hw-.4),y,wz-.35,PI*.5);
  FURNISH('shumari_giant_board',wx+Math.max(1.2,hw-.4),y,wz+.25,-PI*.5);
  FURNISH('shumari_ancestor_niche',wx,y,wz-hd,0);
  FURNISH('shumari_standard_rack',wx-Math.max(1.2,hw-.3),y,wz-hd+.25,0);
  FURNISH('shumari_brass_kursi',wx+1.35,y,wz-1.25,0);
  return 5;
 }
 if(H.caste==='hearth'){
  FURNISH('shumari_masonry_stove',wx+hw,y,wz-hd+.2,-PI*.5);
  FURNISH('shumari_apricot_chest',wx-hw,y,wz-hd+.2,PI*.5);
  FURNISH('shumari_lacquer_table',wx+Math.min(1.4,hw*.6),y,wz+.4,0);
  FURNISH('shumari_samovar_brazier',wx-Math.min(1.3,hw*.55),y,wz-.5,0);
  FURNISH('shumari_cushion_divan',wx,y,wz-hd+.05,0);
  return 5;
 }
 /* cadet (-ko) */
 if(F.giant){
  FURNISH('shumari_giant_divan',wx-hw+.2,y,wz-.4,PI*.5);
 }else{
  FURNISH('shumari_suffa_bed',wx-hw+.15,y,wz-.35,PI*.5);
 }
 FURNISH('shumari_cadet_rack',wx+hw-.05,y,wz-.45,-PI*.5);
 FURNISH('shumari_cadet_chest',wx+hw-.05,y,wz+.95,-PI*.5);
 FURNISH('shumari_millet_jar',wx-hw+.25,y,wz+hd-.25,0);
 FURNISH('shumari_fuel_basket',wx+hw-.25,y,wz-hd+.35,0);
 return 5;
}

function smModEntryStair(doorX,plinthFrontZ,H){
 const F=H.frame;
 if(F.stair.compound){
  const hm=Math.max(2,Math.ceil(F.plinth/.20-1e-9));
  const evenN=hm%2===0?hm:hm+1;
  const run=evenN*F.stair.going;
  const footZ=plinthFrontZ+run;
  smCompoundStair(doorX,footZ,0,F.plinth,PI,{w:F.stair.w,going:F.stair.going});
  smWalkTarget('approach',doorX,0,footZ+.48,{outside:true});
  return{footZ,run};
 }
 const run=Math.max(.92,Math.ceil(F.plinth/.19)*F.stair.going);
 const footZ=plinthFrontZ+run;
 svStair(doorX,footZ,0,F.plinth,PI,{w:F.stair.w,run,style:'solid',mk:'basalt',col:P('basalt')});
 smWalkTarget('approach',doorX,0,footZ+.48,{outside:true});
 return{footZ,run};
}

function smModDrawStackedBody(M,y0,H,o){
 const opt=o||{};
 const F=H.frame,t=F.giant?.50:.46;
 const mode=smModWallMode(H.slots.masonry);
 let SC=null;
 if(M.levels.length>1){
  const ys=[y0];
  for(let lv=0;lv<M.levels.length-1;lv++)ys.push(ys[lv]+M.levels[lv]);
  const inW=M.w-2*t,inD=M.d-2*t;
  const sw=Math.min(1.04,Math.max(.84,Math.min(inW,inD)*.26));
  const alongX=inW>=inD;
  const stRect=alongX
   ?{x0:-M.w*.5+t+.10,x1:M.w*.5-t-.10,z0:-M.d*.5+t+.06,z1:-M.d*.5+t+.06+sw+.08}
   :{x0:-M.w*.5+t+.06,x1:-M.w*.5+t+.06+sw+.08,z0:-M.d*.5+t+.10,z1:M.d*.5-t-.10};
  W(M.cx,0,M.cz,0,()=>{
   SC=svStairCase(stRect,ys,{w:sw,mk:'cedar',col:P('cedar'),scol:P('timber'),rail:'right'});
   svNoWalk(()=>{
    const xm=(stRect.x0+stRect.x1)*.5,zm=(stRect.z0+stRect.z1)*.5;
    for(let lv=0;lv+1<ys.length;lv++){
     const wll=SC.wells[lv]||stRect;
     const a=alongX?[wll.x0+.06,ys[lv]+.04,zm]:[xm,ys[lv]+.04,wll.z0+.06];
     const b=alongX?[wll.x1-.06,ys[lv+1]-.10,zm]:[xm,ys[lv+1]-.10,wll.z1-.06];
     beam('timber',a,b,sw-.06,P('timber'),false,0,.10);
    }
   });
  });
 }
 let curY=y0;
 for(let lv=0;lv<M.levels.length;lv++){
  const lh=M.levels[lv];
  if(lv>0){
   W(M.cx,0,M.cz,0,()=>{
    svWell('paving',0,curY-.18,0,M.w-.24,.18,M.d-.24,P('paving'),SC&&SC.wells[lv-1]);
   });
  }
  const frontOps=[];
  const winY=curY+(lv===0&&F.giant?1.75:1.02);
  if(lv===0&&opt.frontDoor!==false){
   const dx=opt.doorLocalX==null?0:opt.doorLocalX;
   frontOps.push({x:dx,y:curY,w:F.doorW+.20,h:F.doorH+.20,kind:'door'});
   if(M.w>=7.2){
    for(const sx of[-1,1]){
     const wx=sx*(M.w*.33);
     if(Math.abs(wx-dx)>F.doorW*.5+.85){
      frontOps.push(smModWindowOpen(wx,winY,H,{bars:true}));
     }
    }
   }else{
    const side=dx<=0?1:-1;
    frontOps.push(smModWindowOpen(side*(M.w*.28),winY,H,{bars:true}));
   }
  }else if(lv===M.levels.length-1&&opt.topGallery){
   frontOps.push({x:0,y:curY+.78,w:Math.min(M.w-1.8,2.65),h:Math.min(1.85,lh-.95),kind:'window',glassKind:'lit',jali:false});
  }else{
   const nw=Math.max(2,Math.min(3,F.bays||2));
   for(let bi=0;bi<nw;bi++){
    const bx=(bi-(nw-1)*.5)*(M.w/(nw+.6));
    frontOps.push(smModWindowOpen(bx,winY,H,{}));
   }
  }
  const backOps=[smModWindowOpen(-M.w*.24,winY,H,{}),smModWindowOpen(M.w*.24,winY,H,{})];
  const leftOps=opt.leftDoor&&lv===0?[{x:opt.leftDoorX||0,y:curY,w:F.doorW+.16,h:F.doorH+.16,kind:'door'}]:[smModWindowOpen(0,winY,H,{})];
  const rightOps=opt.rightDoor&&lv===0?[{x:opt.rightDoorX||0,y:curY,w:F.doorW+.16,h:F.doorH+.16,kind:'door'}]:[smModWindowOpen(0,winY,H,{})];

  W(M.cx,0,M.cz,0,()=>{
   smHollowAblaq(M.w,M.d,curY,lh,{
    t,
    mode,
    floor:lv===0,
    front:frontOps,
    back:backOps,
    left:leftOps,
    right:rightOps
   });
   smModDressMasonry(M.w,M.d,curY,lh,H);
   for(let fi=0;fi<frontOps.length;fi++){
    const op=frontOps[fi];
    if(op.kind==='window'&&op.jali!==false){
     smModWindowTrim(op.x,op.y,M.d*.5+.02,0,H,{w:op.w,h:op.h});
    }
   }
  });
  curY+=lh;
 }
 return curY;
}

function smModDraw(H){
 const F=H.frame,M=F.main,y0=F.plinth;
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 const mode=smModWallMode(H.slots.masonry);
 let furnCount=0;

 /* ---------------------------------------------------------------- 1. ISHIGAKI SPLIT (stepped cadet gorge cottage) */
 if(F.kind==='ishigaki_split'){
  const S=F.shed;
  const lowCx=F.chir*1.65,lowCz=-0.35,lowW=3.8,lowD=M.d+.8;
  W(lowCx,0,lowCz,0,()=>smPlinth(lowW,lowD,F.lowPlinth,{batter:F.batter*.7,ablaqQuoins:H.slots.masonry!=='basalt_rubble'}));
  W(M.cx,0,M.cz,0,()=>smPlinth(M.w+.6,M.d+.8,y0,{batter:F.batter,ablaqQuoins:H.slots.masonry!=='basalt_rubble'}));

  const stRun=1.05,stFootZ=lowCz+lowD*.5+stRun;
  svStair(lowCx,stFootZ,0,F.lowPlinth,PI,{w:1.35,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});
  const midX=M.cx+F.chir*(M.w*.5+.30)+F.chir*1.35;
  svStair(midX,M.cz+1.10,F.lowPlinth,y0,-F.chir*PI*.5,{w:1.25,run:1.35,style:'solid',mk:'basalt',col:P('basalt')});

  const roofY=smModDrawStackedBody(M,y0,H,{
   frontDoor:false,
   leftDoor:F.chir<0,
   leftDoorX:-1.10,
   rightDoor:F.chir>0,
   rightDoorX:-1.10
  });
  const doorX=M.cx+F.chir*(M.w*.5),doorZ=M.cz+1.10,doorYaw=F.chir*PI*.5;
  smModPortal(doorX,y0,doorZ,doorYaw,H,{name:'split-cot-door'});
  W(M.cx,0,M.cz,0,()=>smModRoof(M.w+.2,M.d+.2,roofY,H,{}));
  if(H.slots.gallery!=='gallery_none'){
   smModGallery(M.cx,y0+.55,M.cz+M.d*.5,Math.min(3.2,M.w-.8),2.15,.78,0,H);
  }
  smModChimneys(M,roofY,H);

  /* Lower basalt-and-slate fuel / goat-tack lean-to shed */
  W(S.cx,S.y,S.cz,0,()=>{
   svNoWalk(()=>{
    box('rubble',0,0,-S.d*.5+.16,S.w,S.h,.30,P('rubble'));
    box('rubble',F.chir*(S.w*.5-.15),0,0,.30,S.h-.15,S.d,P('rubble'));
    for(const sz of[-1,1])box('timber',-F.chir*(S.w*.5-.12),0,sz*(S.d*.5-.12),.15,S.h-.10,.15,P('timber'));
    psurf('slate',(u,v)=>[lerp(-S.w*.55,S.w*.55,u),lerp(S.h+.25,S.h-.22,F.chir>0?u:1-u),lerp(-S.d*.55,S.d*.55,v)],3,2,P('slate'));
   });
  });

  if(!svixOn)furnCount+=smModFurnishFallback(H);
  smDrawGrafts(H,{
   door:{x:doorX,y:y0,z:doorZ,ry:doorYaw,w:F.doorW,h:F.doorH},
   yard:{x:lowCx+F.chir*.85,y:F.lowPlinth,z:lowCz+lowD*.5-.55,ry:0}
  });
  smWalkTarget('approach',lowCx,0,stFootZ+.45,{outside:true});
  smWalkTarget('cot-room',M.cx,y0,M.cz,{});
  return{furnCount};
 }

 /* ---------------------------------------------------------------- 2. ARTISAN ELL COURT (hearth L-wing + craft court) */
 if(F.kind==='artisan_ell_court'){
  const C=F.court,E=F.wingL||F.wingR;
  W(0,0,C.cz,0,()=>smPlinth(C.w+.6,C.d+.6,y0,{batter:F.batter,ablaqQuoins:true,topMk:'cobble',topPal:'cobble'}));
  const frontWallZ=C.cz+C.d*.5-.22;
  const gateX=-F.chir*1.85;
  W(0,0,frontWallZ,0,()=>smAblaqWall(C.w,y0,C.wallH,[
   {x:gateX,y:y0,w:F.doorW+.22,h:F.doorH+.22,kind:'door'},
   smModWindowOpen(F.chir*2.35,y0+1.05,H,{bars:true})
  ],{t:.44,mode}));
  smModPortal(gateX,y0,frontWallZ+.22,0,H,{name:'ell-court-gate'});

  /* Side perimeter wall opposite the craft ell */
  const openSide=-F.chir;
  const sideSpan=C.d-M.d-.4;
  W(openSide*(C.w*.5-.22),0,C.cz+C.d*.5-sideSpan*.5,openSide*PI*.5,()=>smAblaqWall(sideSpan,y0,C.wallH,[],{t:.42,mode}));
  if(!H.style.lowland){
   svNoWalk(()=>{
    const nm=Math.max(4,Math.round(C.w/1.05));
    for(let i=0;i<=nm;i++)smShurafatMerlon(-C.w*.5+.2+i*((C.w-.4)/nm),y0+C.wallH,frontWallZ,0,.76);
   });
  }

  /* Rear 2-storey dwelling wing (door on open -chir courtyard side opposite craft ell) */
  const rearDoorLocalX=-F.chir*1.75;
  const roofY=smModDrawStackedBody(M,y0,H,{
   frontDoor:true,
   doorLocalX:rearDoorLocalX,
   topGallery:H.slots.gallery!=='gallery_none'
  });
  smHumanDoor(M.cx+rearDoorLocalX,y0,M.cz+M.d*.5,0,F.doorW,F.doorH,{
   mk:'cedar',style:'banded',front:false,name:'ell-rear-door'
  });
  if(H.slots.gallery!=='gallery_none'){
   smModGallery(M.cx+F.chir*1.25,y0+M.levels[0]+.38,M.cz+M.d*.5,Math.min(3.15,M.w*.42),2.30,.84,0,H);
  }
  W(M.cx,0,M.cz,0,()=>smModRoof(M.w+.2,M.d+.2,roofY,H,{}));
  smModChimneys(M,roofY,H);

  /* Side 1-storey craft ell (copper still / smithy / ash cistern) */
  if(E){
   const faceSign=F.wingL?1:-1;
   W(E.cx,0,E.cz,0,()=>{
    smHollowAblaq(E.w,E.d,y0,E.wallH,{
     t:.44,
     mode,
     front:[smModWindowOpen(0,y0+1.05,H,{})],
     back:[smModWindowOpen(0,y0+1.05,H,{})],
     left:faceSign<0?[{x:0,y:y0,w:1.30,h:2.20,kind:'door'}]:[smModWindowOpen(0,y0+1.05,H,{})],
     right:faceSign>0?[{x:0,y:y0,w:1.30,h:2.20,kind:'door'}]:[smModWindowOpen(0,y0+1.05,H,{})]
    });
    smModDressMasonry(E.w,E.d,y0,E.wallH,H);
    const hole=F.domes.length?{x0:-1.25,x1:1.25,z0:-1.25,z1:1.25}:null;
    smModRoof(E.w+.16,E.d+.16,y0+E.wallH,H,{hole});
   });
   smHumanDoor(E.cx+faceSign*(E.w*.5),y0,E.cz,faceSign*PI*.5,1.18,2.12,{
    mk:'timber',style:'plank',front:false,name:'ell-craft-door'
   });
   if(F.domes.length){
    smModDomeUnit(F.domes[0],y0+E.wallH,H);
   }
  }

  /* Courtyard craft centerpiece & snowmelt basin */
  const courtMidX=-F.chir*1.35,courtMidZ=C.cz+1.75;
  if(C.craft==='copper_still'){
   smCopperAlembic(F.chir*.85,y0,C.cz+2.05,1.35,PI,1.65);
  }else{
   smModFountain({x:F.chir*.75,y:y0,z:C.cz+2.05},H);
  }
  smModSockets(gateX,y0+F.doorH*.82,frontWallZ+.26,F.doorW+1.2,H);

  if(!svixOn){
   furnCount+=smModFurnishFallback(H);
   if(E)FURNISH('shumari_copper_alembic',E.cx,y0+.02,E.cz-.4,0);
  }
  const plinthFrontZ=C.cz+(C.d+.6)*.5;
  smModEntryStair(gateX,plinthFrontZ,H);
  smDrawGrafts(H,{
   door:{x:gateX,y:y0,z:frontWallZ+.24,ry:0,w:F.doorW,h:F.doorH},
   yard:{x:F.chir*2.45,y:0,z:plinthFrontZ+.45,ry:0}
  });
  smWalkTarget('work-court',courtMidX,y0,courtMidZ,{});
  smWalkTarget('main-hall',M.cx+rearDoorLocalX*.5,y0,M.cz,{});
  return{furnCount};
 }

 /* ---------------------------------------------------------------- 3. MAMLUK BAYT COURT (Giant-cleared sword compound) */
 if(F.kind==='mamluk_bayt_court'){
  const C=F.court,E=F.wingL||F.wingR,P0=F.pishtaq;
  const plinthD=C.d+1.4;
  W(0,0,C.cz,0,()=>smPlinth(C.w+.8,plinthD,y0,{batter:F.batter,ablaqQuoins:true,topMk:'paving',topPal:'paving'}));
  const frontWallZ=C.cz+C.d*.5-.25;
  W(0,0,frontWallZ,0,()=>smAblaqWall(C.w,y0,C.wallH,[
   {x:0,y:y0,w:F.doorW+.24,h:F.doorH+.24,kind:'door'},
   smModWindowOpen(-C.w*.34,y0+1.55,H,{bars:true}),
   smModWindowOpen(C.w*.34,y0+1.55,H,{bars:true})
  ],{t:.50,mode}));
  smModPortal(0,y0,frontWallZ+.24,0,H,{name:'bayt-pishtaq'});
  smModSockets(0,y0+F.doorH*.78,frontWallZ+.24+P0.d+.04,P0.w-.8,H);

  /* Side curtain wall opposite the domed blade-shrine wing */
  const openSide=-F.chir;
  const sideSpan=C.d-M.d-.4;
  W(openSide*(C.w*.5-.24),0,C.cz+C.d*.5-sideSpan*.5,openSide*PI*.5,()=>smAblaqWall(sideSpan,y0,C.wallH,[
   smModWindowOpen(0,y0+1.55,H,{})
  ],{t:.48,mode}));
  if(!H.style.lowland){
   svNoWalk(()=>{
    for(const sx of[-1,1]){
     for(let i=0;i<4;i++)smShurafatMerlon(sx*(P0.w*.5+.65+i*1.05),y0+C.wallH,frontWallZ,0,.86);
    }
   });
  }

  /* Rear Giant reception hall + crimson upper gallery + ancestor blade-niche */
  const roofY=smModDrawStackedBody(M,y0,H,{frontDoor:true,doorLocalX:0});
  smGiantPortal(M.cx,y0,M.cz+M.d*.5,0,F.doorW,F.doorH,{
   kattu:H.style.kattuFrieze,mk:'lacquer',col:0xb83234,style:'banded',front:false,ajar:.85,name:'bayt-reception-portal'
  });
  smModGallery(M.cx+F.chir*2.65,y0+2.45,M.cz+M.d*.5,2.95,2.35,.82,0,H);
  W(M.cx,0,M.cz,0,()=>smModRoof(M.w+.24,M.d+.24,roofY,H,{}));
  smModChimneys(M,roofY,H);

  /* Domed regimental blade-shrine side wing */
  if(E){
   const faceSign=F.wingL?1:-1;
   W(E.cx,0,E.cz,0,()=>{
    smHollowAblaq(E.w,E.d,y0,E.wallH,{
     t:.48,
     mode,
     front:[smModWindowOpen(0,y0+1.65,H,{})],
     back:[smModWindowOpen(0,y0+1.65,H,{})],
     left:faceSign<0?[{x:0,y:y0,w:2.35,h:4.50,kind:'door'}]:[smModWindowOpen(0,y0+1.65,H,{})],
     right:faceSign>0?[{x:0,y:y0,w:2.35,h:4.50,kind:'door'}]:[smModWindowOpen(0,y0+1.65,H,{})]
    });
    smModDressMasonry(E.w,E.d,y0,E.wallH,H);
    const hole=F.domes.length?{x0:-1.55,x1:1.55,z0:-1.55,z1:1.55}:null;
    smModRoof(E.w+.20,E.d+.20,y0+E.wallH,H,{hole});
   });
   smGiantPortal(E.cx+faceSign*(E.w*.5),y0,E.cz,faceSign*PI*.5,2.25,SM_GIANT_DOOR,{
    mk:'bronzeCast',col:0x9a7432,style:'grille',ajar:.95,front:false,name:'bayt-shrine-gate'
   });
   if(F.domes.length){
    smModDomeUnit(F.domes[0],y0+E.wallH,H);
   }
  }

  smModFountain({x:-F.chir*1.15,y:y0,z:C.cz+2.15},H);
  if(!svixOn)furnCount+=smModFurnishFallback(H);

  const plinthFrontZ=C.cz+plinthD*.5;
  smModEntryStair(0,plinthFrontZ,H);
  smDrawGrafts(H,{
   door:{x:0,y:y0,z:frontWallZ+.24+P0.d,ry:0,w:P0.w,h:F.doorH},
   yard:{x:F.chir*(P0.w*.5+1.65),y:0,z:plinthFrontZ+.35,ry:0}
  });
  smWalkTarget('bayt-court',-F.chir*1.15,y0,C.cz+.55,{});
  smWalkTarget('reception-hall',M.cx,y0,M.cz,{});
  return{furnCount};
 }

 /* ---------------------------------------------------------------- 4. ALL SINGLE-BLOCK & WINGED FRAMES */
 const pExtraFront=F.pishtaq?2.1:.85;
 const spanW=M.w+(F.wingL?F.wingL.w:0)+(F.wingR?F.wingR.w:0);
 const plinthW=spanW+.9;
 const plinthD=M.d+pExtraFront;
 const plinthCx=((F.wingR?F.wingR.w:0)-(F.wingL?F.wingL.w:0))*.5;
 const plinthCz=M.cz+(pExtraFront-.85)*.5;
 W(plinthCx,0,plinthCz,0,()=>smPlinth(plinthW,plinthD,y0,{
  batter:F.batter,
  ablaqQuoins:H.slots.masonry!=='basalt_rubble'
 }));

 const doorLocalX=F.sabil?-F.sabil.side*1.55:0;
 const doorX=M.cx+doorLocalX;
 const frontFaceZ=M.cz+M.d*.5;
 const hasTopGal=H.slots.gallery!=='gallery_none'&&F.storeys>=2&&!F.sabil;

 const roofY=smModDrawStackedBody(M,y0,H,{
  frontDoor:true,
  doorLocalX,
  topGallery:hasTopGal
 });

 /* Unequal side wings on domed_qa_a_villa */
 for(const Wg of[F.wingL,F.wingR]){
  if(!Wg)continue;
  const wRoofY=y0+Wg.wallH;
  W(Wg.cx,0,Wg.cz,0,()=>{
   smHollowAblaq(Wg.w,Wg.d,y0,Wg.wallH,{
    t:.44,
    mode,
    floor:true,
    front:[smModWindowOpen(0,y0+1.55,H,{w:Math.min(.92,Wg.w*.45)})],
    back:[smModWindowOpen(0,y0+1.55,H,{w:Math.min(.92,Wg.w*.45)})],
    left:Wg===F.wingL?[smModWindowOpen(0,y0+1.55,H,{})]:[],
    right:Wg===F.wingR?[smModWindowOpen(0,y0+1.55,H,{})]:[]
   });
   smModDressMasonry(Wg.w,Wg.d,y0,Wg.wallH,H);
   smModRoof(Wg.w+.16,Wg.d+.16,wRoofY,H,{});
  });
 }

 /* Portal, corner sabil, galleries, roof, domes & turrets */
 smModPortal(doorX,y0,frontFaceZ,0,H,{name:H.id+'-portal'});
 const sockZ=frontFaceZ+(F.pishtaq?F.pishtaq.d+.04:.10);
 const sockSpan=F.pishtaq?F.pishtaq.w-.8:F.doorW+1.4;
 smModSockets(doorX,y0+F.doorH*.78,sockZ,sockSpan,H);

 if(F.sabil){
  const sx=F.sabil.side*(M.w*.5-.95);
  smModFountain({x:sx,y:y0,z:frontFaceZ+.02,ry:0,w:F.sabil.w,h:F.sabil.h},H);
  smModGallery(sx,y0+M.levels[0]+.38,frontFaceZ,2.75,2.35,.86,0,H);
 }else if(F.cantilever){
  const topBaseY=roofY-M.levels[M.levels.length-1];
  smModGallery(M.cx,topBaseY+.36,frontFaceZ,F.cantilever.span,2.40,F.cantilever.proj,0,H);
 }else if(hasTopGal){
  const topBaseY=roofY-M.levels[M.levels.length-1];
  smModGallery(M.cx+(F.bays>=3?F.chir*.85:0),topBaseY+.38,frontFaceZ,Math.min(3.4,M.w*.48),2.35,.88,0,H);
 }else if(H.slots.gallery!=='gallery_none'&&F.storeys===1&&H.caste==='sword'){
  const baySide=F.wingL&&(!F.wingR||F.wingL.w>=F.wingR.w)?-1:1;
  const edgeX=baySide<0?(F.wingL?F.wingL.cx-F.wingL.w*.5:-M.w*.5):(F.wingR?F.wingR.cx+F.wingR.w*.5:M.w*.5);
  smModGallery(edgeX,y0+1.85,M.cz+.35,3.05,2.45,.84,baySide*PI*.5,H);
 }

 let roofHole=null;
 if(F.domes.length===1){
  const d0=F.domes[0],hr=d0.span*.36;
  roofHole={x0:(d0.cx-M.cx)-hr,x1:(d0.cx-M.cx)+hr,z0:(d0.cz-M.cz)-hr,z1:(d0.cz-M.cz)+hr};
 }
 W(M.cx,0,M.cz,0,()=>smModRoof(M.w+.22,M.d+.22,roofY,H,{
  hole:roofHole,
  skipFrontW:F.pishtaq?F.pishtaq.w+.15:0
 }));

 for(let di=0;di<F.domes.length;di++){
  smModDomeUnit(F.domes[di],roofY,H);
 }
 if(F.turrets){
  smModTowerTurrets(M,roofY,H);
 }
 smModChimneys(M,roofY,H);

 if(!svixOn)furnCount+=smModFurnishFallback(H);

 const plinthFrontZ=plinthCz+plinthD*.5;
 smModEntryStair(doorX,plinthFrontZ,H);
 smDrawGrafts(H,{
  door:{x:doorX,y:y0,z:frontFaceZ+(F.pishtaq?F.pishtaq.d:0),ry:0,w:F.pishtaq?F.pishtaq.w:F.doorW,h:F.doorH},
  yard:{x:doorX+F.chir*(F.pishtaq?F.pishtaq.w*.5+1.45:2.35),y:0,z:plinthFrontZ+.35,ry:0}
 });
 smWalkTarget('hall',M.cx,y0,M.cz,{});
 return{furnCount};
}

/* The house dress of a modular house (40-sm-kit.js smDressPick; owner 2026-12-22): the Sword caste keeps the ablaq;
   a cadet or Hearth house takes one body stone and one trim, read from its masonry slot where the slot already says
   one stone (rubble; black basalt with pale quoins), else a middle dress by the house seed. A placement's
   tags.dress still wins. */
function smModDress(H,seedNum){
 const tg=(CURREC&&CURREC.tags)||{};
 if(tg.dress!=null)return smDressOf(tg.dress);
 if(H.caste==='sword')return null;
 const mas=H.slots.masonry,h=KRAND.hash(0x5d7f,seedNum|0,H.seed|0)>>>0;
 if(mas==='basalt_rubble')return smDressOf(['rubble/lime','rubble/tuff'][h%2]);
 if(mas==='kars_quoins')return smDressOf(['basalt/lime','basalt/tuff'][h%2]);
 return smDressPick(null,{wealth:H.caste==='cadet'?'poor':'middle',role:'dwelling',seed:h|0});
}

function smModMakeDef(key,name,seedNum,defaultCaste,defaultPlace,w,d,h,wealthTag,styleTag){
 defBuilding({
  key,
  name,
  seed:seedNum,
  variants:6,
  cls:'building',
  cut:true,
  giant:defaultCaste==='sword',
  caste:defaultCaste,
  vaultH:defaultCaste==='sword'?5.6:3.3,
  w,
  d,
  h,
  budget:140000,
  tags:{types:['dwelling-single'],wealth:wealthTag,style:styleTag,role:'dwelling',lit:true},
  note:'Modular Shumari '+defaultCaste+' dwelling ('+defaultPlace+'): KMODHOUSE record engine, socketed basalt/ablaq masonry, hollow KratorInteriors rooms, and Free Giant / regional Doriyan invariants.',
  build(o){
   const opt=o||{};
   const v=opt.v|0;
   const caste=opt.caste||(defaultPlace==='doriyan'?(['hearth','sword','hearth','cadet','sword','hearth'][v%6]):defaultCaste);
   const place=opt.place||(defaultPlace==='doriyan'?(v%2===0?'south_dalab':'doriyan'):defaultPlace);
   const cIdx=caste==='cadet'?1:(caste==='hearth'?2:3);
   const hSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,cIdx,v):KRAND.hash(seedNum,cIdx,v));
   const id=opt.id!=null?opt.id:(key+'#'+v);
   const dm=opt.detailMix!==undefined?opt.detailMix:null;
   const H=opt.house||SMMOD.house({
    caste,
    place,
    frame:opt.frame,
    seed:hSeed,
    id,
    world:opt.world,
    detailMix:dm
   });
   smBindRec({giant:H.frame.giant,solidMarker:false,caste:H.caste,vaultH:H.frame.vaultH});
   if(typeof CURREC!=='undefined'&&CURREC)CURREC.smDress=smModDress(H,seedNum);
   if(typeof CURREC!=='undefined'&&CURREC){
    CURREC.ix=H.interior;
    CURREC.smmod=H;
   }
   smModDraw(H);
  }
 });
}

if(typeof defBuilding==='function'){
 smModMakeDef('sm-mod-cadet','Modular cadet and upland dwelling',8281,'cadet','highland',12.6,13.8,10.6,'poor',SM_STYLES.cadet);
 smModMakeDef('sm-mod-hearth','Modular Hearth-Commons house',8282,'hearth','highland',15.2,15.8,15.2,'middle',SM_STYLES.hearth);
 smModMakeDef('sm-mod-sword','Modular Sword-caste Giant compound',8283,'sword','highland',19.6,20.4,19.8,'rich',SM_STYLES.sword);
 smModMakeDef('sm-mod-doriyan','Modular Doriyan and south-Dalab house',8284,'hearth','doriyan',19.6,20.4,19.8,'middle',SM_STYLES.hearth);
}

if(typeof module!=='undefined'){
 module.exports={smModDraw,smModMakeDef,smModFurnishFallback};
}
