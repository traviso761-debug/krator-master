/* ================================================================= RING SEA PIRATES: 12-frame 3D modular drawer & defs (88r)
   [draw]. prModDraw(H) draws any PIRMOD record (88p) across all 12 Ring Sea Pirate massings:
     - poor:   upturned_skiff_hovel, outrigger_pile_shack, barnacle_shell_lean_to, barrel_tarp_berth
     - middle: sawn_stern_shophouse, marr_arcade_bodega, hyk_rib_conch_house, lanong_prow_longhouse
     - rich:   catamaran_prow_hall, galleon_poop_manor, tri_fleet_syndicate_villa, boiling_bay_wrecker_keep
   Registers 7 defs (seeds 38001..38007):
     - pir-mod-poor       (38001, 11.6 x 12.0 x 6.6)
     - pir-mod-middle     (38002, 15.2 x 15.8 x 9.6)
     - pir-mod-rich       (38003, 20.4 x 21.2 x 13.6)
     - pir-mod-marr       (38004, 15.2 x 15.8 x 9.6 — Porta Marr smuggler & NOLA gallery bias + marr grafts)
     - pir-mod-hykkousoi  (38005, 15.2 x 15.8 x 9.6 — Hykkousoi shell, bone-rib & galleon bias + hykkousoi grafts)
     - pir-mod-islander   (38006, 15.2 x 15.8 x 9.6 — Islander lanong & gonjong bias + islanders grafts)
     - pir-mod-cove-mix   (38007, 20.4 x 21.2 x 13.6 — Noah's Regret beach full tri-cultural detailMix) */

function prModFurnishFallback(H){
 const F=H.frame,M=F.main,y=F.plinth+.02;
 const hw=Math.max(.9,M.w*.5-1.25),hd=Math.max(.9,M.d*.5-1.25);
 if(H.wealth==='poor'){
  FURNISH('pirates_canvas_hammock_berth_rack',M.cx-hw+.35,y,M.cz-.25,PI*.5);
  FURNISH('pirates_hooked_sun_sea_chest_table',M.cx+hw-.45,y,M.cz-.35,-PI*.5);
  FURNISH('pirates_rope_coil_bollard_seat',M.cx+.15,y,M.cz+.55,0);
  FURNISH('pirates_wreckers_sulfur_lantern_stand',M.cx-hw+.25,y,M.cz+hd-.35,0);
  return 4;
 }
 if(H.wealth==='middle'){
  FURNISH('pirates_hooked_sun_sea_chest_table',M.cx-.85,y,M.cz+.25,0);
  FURNISH('pirates_rope_coil_bollard_seat',M.cx-.85,y,M.cz+1.05,PI);
  FURNISH('pirates_lantaka_cutlass_armory_rack',M.cx+hw-.25,y,M.cz-.65,-PI*.5);
  FURNISH('pirates_canvas_hammock_berth_rack',M.cx-hw+.45,y,M.cz-hd+.55,0);
  FURNISH('pirates_wreckers_sulfur_lantern_stand',M.cx+hw-.35,y,M.cz+hd-.45,0);
  return 5;
 }
 /* rich */
 FURNISH('pirates_ruephus_catamaran_throne',M.cx,y,M.cz-hd+.65,0);
 FURNISH('pirates_ships_wheel_chandelier_table',M.cx-1.35,y,M.cz+.45,0);
 FURNISH('pirates_prize_bullion_steelyard_table',M.cx+1.65,y,M.cz+.35,-PI*.5);
 FURNISH('pirates_smuggler_false_panel_cabinet',M.cx-hw+.45,y,M.cz-.65,PI*.5);
 FURNISH('pirates_lantaka_cutlass_armory_rack',M.cx+hw-.35,y,M.cz-1.15,-PI*.5);
 return 5;
}

function prWinFlags(winKey,lit){
 return{
  gunport:winKey==='gunport_shutter',
  shellLip:winKey==='hyk_shell_porthole',
  reja:winKey==='marr_reja_window',
  glassKind:lit?'amber':'sea'
 };
}

function prModDraw(H){
 const F=H.frame,S=H.style,M=F.main;
 const lotW=F.lotW,lotD=F.lotD,targetH=F.targetH,y0=F.plinth;
 const wallPart=PIRMOD.PARTS[H.slots.wall],wMk=wallPart?wallPart.mk:'coral';
 const winKey=H.slots.window,wf=prWinFlags(winKey,S.lit);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 prLotCurb(lotW,lotD,y0,H.seed,{frontGap:Math.max(3.4,F.doorW+1.8)});

 const zFront=M.cz+M.d*.5;
 const zBack=M.cz-M.d*.5;
 const isPile=(F.kind==='outrigger_pile_shack'||F.kind==='lanong_prow_longhouse');

 /* Foundation: either tidewater mangrove/tarred ship-pile deck with outriggers OR battered coral/basalt/cantera plinth */
 W(M.cx,0,M.cz,0,()=>{
  if(isPile){
   prPileDeck(M.w+.90,M.d+1.10,y0,{outrigger:true,frontStair:true,stairW:1.50});
  }else{
   const pMk=S.motif==='marr'?'cantera':(F.kind==='boiling_bay_wrecker_keep'?'stone':'coral');
   prPlinth(M.w+.44,M.d+.44,y0,{mk:pMk,topMk:'deck',motif:S.motif,barnacles:S.motif==='hykkousoi'||S.salvage>.5});
  }
 });
 if(!isPile){
  prNavStair(M.cx,0,zFront+.98,M.cx,y0,zFront+.18,Math.max(1.55,F.doorW+.32),{rail:false});
 }

 /* ================================================================ POOR TIER (4 FRAMES) */
 if(H.wealth==='poor'){
  const wxOff=M.w*.28;
  W(M.cx,0,M.cz,0,()=>{
   PIRMOD_DRAW[H.slots.wall]({
    x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,
    front:[
     {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
     Object.assign({kind:'window',x:F.chir*wxOff,y:y0+.88,w:.86,h:.86},wf)
    ],
    back:[Object.assign({kind:'window',x:0,y:y0+.92,w:.88,h:.86},wf)],
    left:[Object.assign({kind:'window',x:0,y:y0+.92,w:.86,h:.86},wf)],
    right:[Object.assign({kind:'window',x:0,y:y0+.92,w:.86,h:.86},wf)]
   });
   PIRMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
   PIRMOD_DRAW[H.slots['F.roof']]({x:0,y:y0+M.wallH-.04,z:0,w:M.w,d:M.d,h:1.95,H});
  });

  /* Rig, crest, yard & grafts */
  const yEave=y0+M.wallH;
  PIRMOD_DRAW[H.slots.rig]({x:M.cx,y:H.slots.rig==='outrigger_veranda'?y0:yEave-.22,z:zFront+.04,w:Math.min(4.2,M.w*.72),d:1.35,H});
  PIRMOD_DRAW[H.slots.crest]({x:M.cx-F.chir*1.65,y:y0+2.15,z:zFront+.08,sz:.68,r:.34,H});
  PIRMOD_DRAW[H.slots.yard]({x:M.cx+F.chir*(M.w*.5+.95),y:.04,z:M.cz+1.2,H});
  prDrawGrafts(H,{zFront,yBase:y0,yEave,wMain:M.w});
  prPeakPennantMast(M.cx,yEave+.95,M.cz,targetH-.04,{hyk:S.motif==='hykkousoi',islander:S.motif==='islander'});

  prWalkTarget('outside',M.cx,0,lotD*.5-1.05,{outside:true});
  prWalkTarget('shanty_main',M.cx,y0,M.cz);
 }

 /* ================================================================ MIDDLE TIER (4 FRAMES) */
 else if(H.wealth==='middle'){
  const wxOff=M.w*.30;
  W(M.cx,0,M.cz,0,()=>{
   PIRMOD_DRAW[H.slots.wall]({
    x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:F.storeys===2,
    front:[
     {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
     Object.assign({kind:'window',x:-wxOff,y:y0+.88,w:.96,h:1.05},wf),
     Object.assign({kind:'window',x:wxOff,y:y0+.88,w:.96,h:1.05},wf)
    ],
    back:[
     Object.assign({kind:'window',x:-wxOff*.8,y:y0+.95,w:.92,h:.95},wf),
     Object.assign({kind:'window',x:wxOff*.8,y:y0+.95,w:.92,h:.95},wf)
    ],
    left:[Object.assign({kind:'window',x:0,y:y0+.92,w:.95,h:1.00},wf)],
    right:[Object.assign({kind:'window',x:0,y:y0+.92,w:.95,h:1.00},wf)]
   });
   if(F.storeys===1){
    /* Internal partition between front hall & rear berth room */
    prWallPanel(M.w-.72,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.28,h:2.12}],{t:.24,mk:'planks'});
   }
   PIRMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
   if(F.kind==='marr_arcade_bodega'){
    prMarrArcadeFront(M.w,y0,M.wallH,M.d*.5+.02,0,F.doorW,F.doorH);
   }
  });

  const y1=y0+M.wallH+.18;
  if(F.storeys===2){
   const mw=M.w-.84,uw=mw*.66+.84,ud=M.d-.56;
   const ucx=M.cx+F.chir*(M.w-uw)*.5;
   W(M.cx,0,M.cz,0,()=>{
    prStepbackSkirt(M.w,M.d,ucx-M.cx,0,uw,ud,y1,{
     motif:S.motif,walkSide:F.chir,hasGallery:F.kind==='marr_arcade_bodega'
    });
   });
   if(F.kind==='sawn_stern_shophouse'){
    W(ucx,0,M.cz,0,()=>{
     prSawnSternCastle(uw,ud,y1,M.upperH,{
      motif:S.motif,lit:S.lit,
      sideDoor:F.chir,backDoor:false,hullCapped:true
     });
     prDoorPortal(F.chir*uw*.5,y1,0,F.chir*PI*.5,1.18,2.02,'ship_bulkhead',{open:.25});
     prInvertedHullRoof(uw,ud,y1+M.upperH,1.52,{alongX:true,antifoul:S.antifoul,motif:S.motif});
    });
   }else{
    /* marr_arcade_bodega upper loft + NOLA gallery + inverted longboat ridge */
    W(ucx,0,M.cz,0,()=>{
     prHollowBlock(uw,ud,y1,M.upperH,{
      t:.30,mk:'plaster',motif:'marr',quoinMk:'cantera',
      front:[
       Object.assign({kind:'window',x:-uw*.24,y:y1+.68,w:.88,h:1.05},wf),
       Object.assign({kind:'window',x:uw*.24,y:y1+.68,w:.88,h:1.05},wf)
      ],
      back:[Object.assign({kind:'window',x:0,y:y1+.72,w:.95,h:.98},wf)],
      left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.22,h:2.05}]:[Object.assign({kind:'window',x:0,y:y1+.72,w:.88,h:.95},wf)],
      right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.22,h:2.05}]:[Object.assign({kind:'window',x:0,y:y1+.72,w:.88,h:.95},wf)]
     });
     prDoorPortal(F.chir*uw*.5,y1,0,F.chir*PI*.5,1.18,2.02,'marr_cantera_azulejo',{open:.25});
     PIRMOD_DRAW.inverted_longboat_tile({x:0,y:y1+M.upperH-.04,z:0,w:uw,d:ud,h:1.65,H});
    });
    prMarrIronGallery(ucx,y1,M.cz+ud*.5,0,uw-.2,1.25);
   }
   /* Walkable side deck terrace outside M.w*0.5 + unobstructed companionway stair */
   const landX=M.cx+F.chir*(M.w*.5+.88);
   box('deck',landX,y1-.12,M.cz-.55,1.88,.12,2.75,P('deckPlank'));
   prNavStair(landX,0,M.cz+4.55,landX,y1,M.cz+.78,1.28,{rail:true});
   prPeakPennantMast(ucx,y1+M.upperH+1.25,M.cz,targetH-.04,{hyk:S.motif==='hykkousoi',islander:S.motif==='islander'});
   prWalkTarget('outside',M.cx,0,lotD*.5-1.15,{outside:true});
   prWalkTarget('corsair_ground',M.cx,y0,M.cz);
   prWalkTarget('stern_loft',ucx,y1,M.cz);
  }else{
   /* 1-storey monumental middle frames: hyk_rib_conch_house & lanong_prow_longhouse */
   W(M.cx,0,M.cz,0,()=>{
    PIRMOD_DRAW[H.slots['F.roof']]({x:0,y:y0+M.wallH-.04,z:0,w:M.w,d:M.d,h:2.95,H});
   });
   if(F.kind==='hyk_rib_conch_house'){
    prHykBoneRibPorch(M.cx,y0,zFront+.02,3.6,1.45,2.72);
   }
   prPeakPennantMast(M.cx,y0+M.wallH+1.45,M.cz,targetH-.04,{hyk:S.motif==='hykkousoi',islander:S.motif==='islander'});
   prWalkTarget('outside',M.cx,0,lotD*.5-1.15,{outside:true});
   prWalkTarget('hall_front',M.cx,y0,M.cz+(M.d-.84)*.25);
   prWalkTarget('berth_back',M.cx,y0,M.cz-(M.d-.84)*.25);
  }

  const yEave=y0+M.wallH;
  if(H.slots.rig!=='marr_iron_gallery'||F.storeys===1){
   const ryRig=(H.slots.rig==='hyk_bone_rib_porch'||H.slots.rig==='outrigger_veranda')?y0:yEave-.24;
   PIRMOD_DRAW[H.slots.rig]({x:M.cx,y:ryRig,z:zFront+.04,w:Math.min(5.2,M.w*.56),d:1.38,h:2.55,H});
  }
  PIRMOD_DRAW[H.slots.crest]({x:M.cx-F.chir*2.2,y:y0+2.45,z:zFront+.08,sz:.82,r:.42,H});
  PIRMOD_DRAW[H.slots.yard]({x:M.cx-F.chir*(M.w*.5+1.15),y:.04,z:zFront+.75,H});
  prDrawGrafts(H,{zFront,yBase:y0,yEave,wMain:M.w});
 }

 /* ================================================================ RICH TIER (4 FRAMES) */
 else{
  const y1=y0+M.wallH+.20;

  /* 9. CATAMARAN PROW HALL (Bloody Ruephus twin-hull corsair syndicate hall!) */
  if(F.kind==='catamaran_prow_hall'){
   const mw=M.w-.84,wingW=mw*.36,bridgeW=mw-wingW*2;
   const cxL=M.cx-(bridgeW*.5+wingW*.5),cxR=M.cx+(bridgeW*.5+wingW*.5);
   const uw=mw*.58+.68,ud=M.d*.64+.56;
   W(M.cx,0,M.cz,0,()=>{
    PIRMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      Object.assign({kind:'window',x:cxL,y:y0+.95,w:1.05,h:1.15},wf),
      Object.assign({kind:'window',x:cxR,y:y0+.95,w:1.05,h:1.15},wf)
     ],
     back:[
      Object.assign({kind:'window',x:cxL,y:y0+1.0,w:1.0,h:1.05},wf),
      Object.assign({kind:'window',x:cxR,y:y0+1.0,w:1.0,h:1.05},wf)
     ],
     left:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.05},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.05},wf)]
    });
    prStepbackSkirt(M.w,M.d,0,0,uw,ud,y1,{motif:S.motif,walkSide:F.chir,hasGallery:false});
    /* Twin internal catamaran hull partitions with open arched companionway doors */
    W(-bridgeW*.5,0,0,PI*.5,()=>prWallPanel(M.d-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.32,h:2.20}],{t:.26,mk:'hull'}));
    W(bridgeW*.5,0,0,PI*.5,()=>prWallPanel(M.d-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.32,h:2.20}],{t:.26,mk:'hull'}));
    PIRMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
    /* Sculpted twin catamaran war-prows projecting slightly forward of the twin hull wings! */
    svNoWalk(()=>{
     for(const sx of[-1,1]){
      const px=sx*(bridgeW*.5+wingW*.5);
      beam('hull',[px,y0+.35,M.d*.5],[px,y0+M.wallH+.55,M.d*.5+1.35],.24,P('mahogany'),true,8,.11);
      prLantakaSwivel(px,y0+M.wallH+.22,M.d*.5-.35,sx*.15);
     }
    });
   });
   /* Upper command wardroom + soaring upturned main war-hull roof */
   W(M.cx,0,M.cz,0,()=>{
    prSawnSternCastle(uw,ud,y1,M.upperH,{motif:S.motif,lit:true,sideDoor:F.chir,hullCapped:true});
    prDoorPortal(F.chir*uw*.5,y1,0,F.chir*PI*.5,1.20,2.08,'ship_bulkhead',{open:.25});
    prShipsWheelOculus(0,y1+1.55,ud*.5+.05,0,.64,{lit:true});
    prInvertedHullRoof(uw,ud,y1+M.upperH,2.75,{alongX:false,antifoul:true,motif:S.motif});
   });
   const landX=M.cx+F.chir*(uw*.5+.95);
   box('deck',landX,y1-.12,M.cz,1.88,.12,3.20,P('deckPlank'));
   prNavStair(landX,y0,zFront-.45,landX,y1,M.cz+1.58,1.32,{rail:true});
   prPeakPennantMast(M.cx,y1+M.upperH+2.65,M.cz,targetH-.04,{hyk:S.motif==='hykkousoi',islander:S.motif==='islander'});

   prWalkTarget('outside',M.cx,0,lotD*.5-1.25,{outside:true});
   prWalkTarget('cat_bridge_hall',M.cx,y0,M.cz);
   prWalkTarget('cat_port_hull',cxL,y0,M.cz);
   prWalkTarget('cat_starboard_hull',cxR,y0,M.cz);
   prWalkTarget('cat_command_deck',M.cx,y1,M.cz);
  }

  /* 10. SYNDICATE L-PLAN VILLA (One coherent L-plan Straight-Skeleton valley roof style across both wings, + optional upturned longboat hull on main ridge!) */
  else if(F.kind==='tri_fleet_syndicate_villa'){
   const mw=M.w-.84,halfW=mw*.5;
   const cxHall=M.cx-F.chir*halfW*.5,cxQuar=M.cx+F.chir*halfW*.5;
   const WG=F.wing;
   const isIsl=(S.motif==='islander'),isHyk=(S.motif==='hykkousoi'),isHf=(S.motif==='hookfleet');
   const villaPortal=isIsl?'islander_ancestor_posts':(isHyk?'hyk_nacre_lip':(isHf?'ship_bulkhead':'marr_cantera_azulejo'));
   const wingPlinthMk=isIsl?'coral':(isHyk?'coral':'cantera');
   W(M.cx,0,M.cz,0,()=>{
    PIRMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:false,
     front:[
      {kind:'door',x:-F.chir*halfW*.5,y:y0,w:1.52,h:F.doorH},
      Object.assign({kind:'window',x:-F.chir*halfW*.12,y:y0+.95,w:1.02,h:1.12},wf)
     ],
     back:[
      Object.assign({kind:'window',x:-halfW*.5,y:y0+1.0,w:1.05,h:1.05},wf),
      Object.assign({kind:'window',x:halfW*.5,y:y0+1.0,w:1.05,h:1.05},wf)
     ],
     left:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.10},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.10},wf)]
    });
    W(0,0,0,PI*.5,()=>prWallPanel(M.d-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.36,h:2.20}],{t:.26,mk:wMk}));
    prDoorPortal(-F.chir*halfW*.5,y0,M.d*.5,0,1.52,F.doorH,villaPortal,{open:.30});
   });
   /* Re-align front entry steps directly to syndicate_hall courtyard doorway */
   prNavStair(cxHall,0,zFront+.98,cxHall,y0,zFront+.18,1.72,{rail:false});

   /* Projecting front L-wing dressed in the SAME architectural wall & portal style as the main wing! */
   W(WG.cx,0,WG.cz,0,()=>{
    prPlinth(WG.w+.36,WG.d+.36,y0,{mk:wingPlinthMk,topMk:'deck',motif:S.motif,barnacles:isHyk});
    PIRMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:WG.w,d:WG.d,h:WG.wallH,H,ceiling:false,
     front:[Object.assign({kind:'window',x:0,y:y0+.90,w:1.05,h:1.18},wf)],
     back:[],
     left:F.chir>0?[{kind:'door',x:0,y:y0,w:1.32,h:2.18}]:[Object.assign({kind:'window',x:0,y:y0+.95,w:.95,h:1.10},wf)],
     right:F.chir<0?[{kind:'door',x:0,y:y0,w:1.32,h:2.18}]:[Object.assign({kind:'window',x:0,y:y0+.95,w:.95,h:1.10},wf)]
    });
    prDoorPortal(-F.chir*WG.w*.5,y0,0,-F.chir*PI*.5,1.32,2.18,villaPortal,{open:.28});
    if(!isIsl&&!isHyk){
     prMarrArcadeFront(WG.w,y0,WG.wallH,WG.d*.5+.02,0,1.10,2.10);
    }
   });
   prNavStair(WG.cx-F.chir*(WG.w*.5+.78),0,WG.cz,WG.cx-F.chir*(WG.w*.5+.10),y0,WG.cz,1.45,{rail:false});

   /* ONE coherent 6-vertex L-plan Weighted Straight-Skeleton valley roof across M + WG (plus optional upturned boat hull on the main ridge!) */
   const mx0=M.cx-M.w*.5,mx1=M.cx+M.w*.5,mz0=M.cz-M.d*.5,mz1=M.cz+M.d*.5;
   const wz1=WG.cz+WG.d*.5;
   const lPoly=F.chir>0
    ?[[mx0,mz0],[mx1,mz0],[mx1,wz1],[mx1-WG.w,wz1],[mx1-WG.w,mz1],[mx0,mz1]]
    :[[mx0,mz0],[mx1,mz0],[mx1,mz1],[mx0+WG.w,mz1],[mx0+WG.w,wz1],[mx0,wz1]];
   const yRoof=y0+M.wallH-.02;
   const roofMk=isIsl?'palm':(isHyk?'hkShell':'marrTile');
   const roofCol=isIsl?P('thatchGold'):(isHyk?P('hykShell'):(isHf?P('catechuRed'):P('marrTile')));
   const soffitMk=isIsl?'bamboo':'tarred';
   const soffitCol=P(isIsl?'bamboo':'tarTimber');
   const ridgeMk=isHf?'brass':(isIsl?'bamboo':roofMk);
   const ridgeCol=isHf?P('paktongSilver'):(isIsl?P('bamboo'):roofCol);
   const pitch=isIsl?0.62:0.52;
   prStraightSkeletonRoof(lPoly,null,yRoof,pitch,0.30,{
    roofMk,roofCol,soffitMk,soffitCol,ridgeMk,ridgeCol
   });
   const mainRidgeY=yRoof+(M.d*.5)*pitch;
   /* Coherent crown: either ONE upturned ship longboat hull straddling the main ridge (`roofstyle + hull`) OR a matching shell cupola on pure Hykkousoi */
   svNoWalk(()=>{
    if(isHyk){
     W(WG.cx,0,M.cz,0,()=>{
      cyl('hkShell',0,mainRidgeY-.55,0,1.85,.58,P('hykShell'),12);
      prHykShellVault(3.7,3.7,mainRidgeY-.02,1.95,{lit:true});
     });
     prPeakPennantMast(WG.cx,mainRidgeY+1.85,M.cz,targetH-.04,{hyk:true});
    }else{
     const hullCradleY=mainRidgeY-.26;
     W(M.cx,0,M.cz,0,()=>{
      box('tarred',0,hullCradleY-.08,0,6.4,.14,2.4,P('tarTimber'));
      prInvertedHullRoof(7.6,3.4,hullCradleY,1.65,{
       alongX:true,noBaseDeck:true,noSkirt:true,
       antifoul:S.antifoul,motif:S.motif
      });
     });
     prPeakPennantMast(M.cx,hullCradleY+1.55,M.cz,targetH-.04,{islander:isIsl});
    }
   });

   prWalkTarget('outside',cxHall,0,lotD*.5-1.25,{outside:true});
   prWalkTarget('syndicate_hall',cxHall,y0,M.cz);
   prWalkTarget('syndicate_quarters',cxQuar,y0,M.cz);
   prWalkTarget('marr_wing_bodega',WG.cx,y0,WG.cz);
  }

  /* 11 & 12. GALLEON POOP MANOR & BOILING BAY WRECKER KEEP */
  else{
   const mw=M.w-.84,halfW=mw*.5,cxL=M.cx-halfW*.5,cxR=M.cx+halfW*.5;
   const uw=mw*.64+.68,ud=M.d-.56;
   const ucx=M.cx-F.chir*(mw-mw*.64)*.5;
   const isPoop=(F.kind==='galleon_poop_manor');
   const poopMotif=S.motif==='hykkousoi'?'hykkousoi':(S.motif==='hookfleet'?'hookfleet':'marr');
   W(M.cx,0,M.cz,0,()=>{
    PIRMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:-halfW*.5,y:y0,w:F.doorW,h:F.doorH},
      Object.assign({kind:'window',x:halfW*.45,y:y0+.95,w:1.15,h:1.25},wf),
      Object.assign({kind:'window',x:0,y:y0+1.05,w:.95,h:1.05},wf)
     ],
     back:[
      Object.assign({kind:'window',x:-halfW*.45,y:y0+1.0,w:1.05,h:1.05},wf),
      Object.assign({kind:'window',x:halfW*.45,y:y0+1.0,w:1.05,h:1.05},wf)
     ],
     left:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.10},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.05,h:1.10},wf)]
    });
    if(isPoop){
     prStepbackSkirt(M.w,M.d,ucx-M.cx,0,uw,ud,y1,{
      motif:poopMotif,
      mk:poopMotif==='hykkousoi'?'hull':(poopMotif==='marr'?'marrTile':'hull'),
      col:P(poopMotif==='hykkousoi'?'hullBlue':(poopMotif==='marr'?'marrTile':'mahogany')),
      walkSide:F.chir,
      hasGallery:poopMotif==='marr'
     });
    }else{
     /* boiling_bay_wrecker_keep: matching dark basalt-and-iron stepback skirt & bulwark */
     prStepbackSkirt(M.w,M.d,ucx-M.cx,0,uw,ud,y1,{
      motif:'balanced',mk:'stone',col:P('basalt'),
      walkSide:F.chir,hasGallery:false
     });
    }
    W(0,0,0,PI*.5,()=>prWallPanel(M.d-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.36,h:2.20}],{t:.28,mk:wMk}));
    PIRMOD_DRAW[H.slots.portal]({x:-halfW*.5,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
    if(isPoop&&poopMotif==='marr'){
     prMarrArcadeFront(M.w,y0,M.wallH,M.d*.5+.02,-halfW*.5,F.doorW,F.doorH);
    }
   });
   /* Re-align front entry steps to the left wardroom portal (-halfW * 0.5) */
   prNavStair(cxL,0,zFront+1.02,cxL,y0,zFront+.18,1.75,{rail:false});

   if(isPoop){
    if(poopMotif==='marr')prMarrIronGallery(ucx,y1,M.cz+ud*.5,0,uw-.2,1.42);
    W(ucx,0,M.cz,0,()=>{
     prSawnSternCastle(uw,ud,y1,M.upperH,{motif:poopMotif,lit:true,sideDoor:F.chir,hullCapped:poopMotif!=='hykkousoi'});
     prDoorPortal(F.chir*uw*.5,y1,0,F.chir*PI*.5,1.22,2.08,poopMotif==='hykkousoi'?'hyk_nacre_lip':'ship_bulkhead',{open:.25});
     if(poopMotif==='hykkousoi'){
      svNoWalk(()=>prSawnSternCastle(uw*.60,ud*.62,y1+M.upperH+.06,1.90,{motif:'hykkousoi',lit:true}));
     }else{
      /* Coherent stern-castle + upturned galleon hull roof (`roofstyle + hull`) */
      prInvertedHullRoof(uw,ud,y1+M.upperH,2.15,{alongX:true,antifoul:S.antifoul,motif:poopMotif});
     }
    });
    prPeakPennantMast(ucx,y1+M.upperH+2.05,M.cz,targetH-.04,{hyk:poopMotif==='hykkousoi'});
   }else{
    /* boiling_bay_wrecker_keep: iron-clad upper casemate + hipped Straight-Skeleton basalt roof + hooded yellow-sulfur beacon turret */
    W(ucx,0,M.cz,0,()=>{
     prHollowBlock(uw,ud,y1,M.upperH,{
      t:.34,mk:'stone',ceiling:true,
      front:[
       {kind:'window',x:-uw*.26,y:y1+.85,w:.90,h:.90,gunport:true,swivel:true},
       {kind:'window',x:uw*.26,y:y1+.85,w:.90,h:.90,gunport:true,swivel:true}
      ],
      back:[{kind:'window',x:0,y:y1+.90,w:.90,h:.90,gunport:true}],
      left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.22,h:2.08}]:[{kind:'window',x:0,y:y1+.90,w:.90,h:.90,gunport:true}],
      right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.22,h:2.08}]:[{kind:'window',x:0,y:y1+.90,w:.90,h:.90,gunport:true}]
     });
     prDoorPortal(F.chir*uw*.5,y1,0,F.chir*PI*.5,1.22,2.08,'iron_vault_hatch',{open:.25});
     prShipsWheelOculus(0,y1+1.52,ud*.5+.05,0,.62,{lit:true});
     PIRMOD_DRAW.sulfur_beacon_crown({x:0,y:y1+M.upperH,z:0,w:uw,d:ud,h:2.15,H});
    });
    prPeakPennantMast(ucx,y1+M.upperH+4.65,M.cz,targetH-.04,{hyk:false});
   }

   const landX=ucx+F.chir*(uw*.5+.95);
   box('deck',landX,y1-.12,M.cz,1.88,.12,3.20,P('deckPlank'));
   prNavStair(landX,y0,zFront-.55,landX,y1,M.cz+1.58,1.32,{rail:true});

   prWalkTarget('outside',cxL,0,lotD*.5-1.25,{outside:true});
   prWalkTarget('manor_wardroom',cxL,y0,M.cz);
   prWalkTarget('manor_berths',cxR,y0,M.cz);
   prWalkTarget('poop_cabin',ucx,y1,M.cz);
  }

  /* Rich rig, crest, yard & cross-kit grafts */
  const yEave=y0+M.wallH;
  if(H.slots.window==='ships_wheel_rose'&&F.kind==='tri_fleet_syndicate_villa'){
   prShipsWheelOculus(M.cx-F.chir*1.1,y0+2.35,zFront+.05,0,.52,{lit:true});
  }
  if(H.slots.rig!=='marr_iron_gallery'){
   const ryRig=(H.slots.rig==='hyk_bone_rib_porch'||H.slots.rig==='outrigger_veranda')?y0:yEave-.22;
   const rigX=F.kind==='tri_fleet_syndicate_villa'?(M.cx-F.chir*3.3):(M.cx-1.8);
   PIRMOD_DRAW[H.slots.rig]({x:rigX,y:ryRig,z:zFront+.04,w:4.4,d:1.45,h:2.65,H});
  }
  if(F.kind==='tri_fleet_syndicate_villa'){
   PIRMOD_DRAW[H.slots.crest]({x:M.cx-F.chir*5.2,y:y0+2.55,z:zFront+.08,sz:.86,r:.42,H});
  }else{
   PIRMOD_DRAW[H.slots.crest]({x:M.cx+2.4,y:y1+.02,z:zFront-.25,sz:.95,r:.46,H});
  }
  PIRMOD_DRAW[H.slots.yard]({x:M.cx-F.chir*(M.w*.5+1.25),y:.04,z:zFront+.65,H});
  prDrawGrafts(H,{zFront:F.kind==='tri_fleet_syndicate_villa'?(F.wing.cz+F.wing.d*.5):zFront,yBase:y0,yEave,wMain:F.kind==='tri_fleet_syndicate_villa'?F.wing.w:M.w});
 }

 if(!svixOn)prModFurnishFallback(H);
}

/* Helper to build & bind a PIRMOD house on a defBuilding placement */
function prBuildModDef(defSeed,wealth,presetOpts){
 return function(o){
  const opt=o||{};
  const v=opt.v|0;
  const baseSeed=typeof KMODHOUSE_SEED!=='undefined'
   ?KMODHOUSE_SEED.seedFor(defSeed,v,CURREC?CURREC.x:0,CURREC?CURREC.z:0)
   :((defSeed*131+v*977+17)>>>0);
  reseed(baseSeed);
  const H=opt.house||PIRMOD.house(Object.assign({
   wealth,
   seed:baseSeed,
   id:(CURREC&&CURREC.id)?CURREC.id:('pir-'+wealth+'-'+v)
  },presetOpts||{},opt));
  if(CURREC){
   CURREC.xmod=H;
   CURREC.ix=H.interior;
  }
  if(!PLACE_DRY&&typeof WORLD!=='undefined'&&WORLD){
   const mk=new THREE.Object3D();
   mk.position.set(CURREC?CURREC.x:0,0,CURREC?CURREC.z:0);
   mk.userData.xmod=H;
   WORLD.add(mk);
  }
  prModDraw(H);
 };
}

defBuilding({
 key:'pir-mod-poor',
 name:'Ring Sea Pirate Beach Wreck-Shanty (poor)',
 seed:38001,
 cls:'building',kind:'dwelling',
 w:11.6,d:12.0,h:6.6,
 cut:true,variants:6,budget:60000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'poor',types:['dwelling-single'],lit:false},
 build:prBuildModDef(38001,'poor',{motif:'balanced'})
});

defBuilding({
 key:'pir-mod-middle',
 name:'Ring Sea Pirate Corsair House and Bodega (middle)',
 seed:38002,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:9.6,
 cut:true,variants:6,budget:90000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'middle',types:['dwelling-single','shop'],lit:true},
 build:prBuildModDef(38002,'middle',{motif:'balanced'})
});

defBuilding({
 key:'pir-mod-rich',
 name:'Ring Sea Pirate Captain Hall and Prize Manor (rich)',
 seed:38003,
 cls:'building',kind:'dwelling',
 w:20.4,d:21.2,h:13.6,
 cut:true,variants:6,budget:130000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'rich',types:['dwelling-multi','civic'],lit:true},
 build:prBuildModDef(38003,'rich',{motif:'balanced'})
});

defBuilding({
 key:'pir-mod-marr',
 name:'Pirate Enclave — Porta Marr Smuggler and Iron-Gallery Strand',
 seed:38004,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:9.6,
 cut:true,variants:4,budget:90000,
 tags:{culture:'post-apoc',style:'ringsea-pirates-marr',state:'salvage',wealth:'middle',types:['dwelling-single','shop'],lit:true},
 build:prBuildModDef(38004,'middle',{
  motif:'marr',
  detailMix:{rate:0.55,donors:{marr:0.75,'iziz-vernacular':0.25}}
 })
});

defBuilding({
 key:'pir-mod-hykkousoi',
 name:'Pirate Enclave — Hykkousoi Shell, Bone-Rib and Galleon Strand',
 seed:38005,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:9.6,
 cut:true,variants:4,budget:90000,
 tags:{culture:'post-apoc',style:'ringsea-pirates-hykkousoi',state:'salvage',wealth:'middle',types:['dwelling-single','religious'],lit:true},
 build:prBuildModDef(38005,'middle',{
  motif:'hykkousoi',
  detailMix:{rate:0.55,donors:{hykkousoi:1.0}}
 })
});

defBuilding({
 key:'pir-mod-islander',
 name:'Pirate Enclave — Islander Lanong, Gonjong and White Moon Strand',
 seed:38006,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:9.6,
 cut:true,variants:4,budget:90000,
 tags:{culture:'post-apoc',style:'ringsea-pirates-islander',state:'salvage',wealth:'middle',types:['dwelling-single'],lit:false},
 build:prBuildModDef(38006,'middle',{
  motif:'islander',
  detailMix:{rate:0.55,donors:{islanders:1.0}}
 })
});

defBuilding({
 key:'pir-mod-cove-mix',
 name:'Noahs Regret Beach Syndicate Mix (Marr + Hykkousoi + Islander)',
 seed:38007,
 cls:'building',kind:'dwelling',
 w:20.4,d:21.2,h:13.6,
 cut:true,variants:4,budget:130000,
 tags:{culture:'post-apoc',style:'ringsea-pirates-syndicate',state:'salvage',wealth:'rich',types:['dwelling-multi','civic'],lit:true},
 build:prBuildModDef(38007,'rich',{
  motif:'balanced',
  detailMix:KMODHOUSE.PRESET_POLICIES.noahs_regret_beach.detailMix
 })
});
