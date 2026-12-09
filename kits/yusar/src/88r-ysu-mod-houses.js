/* prefix: ysu */
/* ================================================================= CYBERPUNK YUSAR: 9-frame 3D modular drawer & defs (88r)
   [draw]. ysuModDraw(H) draws any YSUMOD record (88p) across all 9 strictly non-hexagonal Yusar massings:
     - poor:   container_shack_stack, hydro_vat_lean_to, alley_kiosk_bunker
     - middle: shibuya_cantilever_tenement, chopped_gothic_splice, decon_airlock_row
     - rich:   henge_faraday_tower, carcosa_megablock_graft, relic_syndicate_compound
   Registers 4 modular defs (seeds 34501..34504):
     - ysu-mod-poor   (34501, 11.4 x 12.6 x 7.4)
     - ysu-mod-middle (34502, 15.2 x 15.8 x 10.8)
     - ysu-mod-rich   (34503, 20.6 x 21.4 x 14.4)
     - ysu-mod-cordon (34504, 15.2 x 15.8 x 10.8 — Stil-Wok quarantine cordon mix, PRESET_POLICIES.stil_wok_cordon) */

function ysuModFurnishFallback(H){
 const F=H.frame,M=F.main,y=F.plinth+.02;
 const hw=Math.max(.85,M.w*.5-1.25),hd=Math.max(.85,M.d*.5-1.25);
 if(H.wealth==='poor'){
  FURNISH('yw_wheel_cryo_sarcophagus',M.cx-hw+.45,y,M.cz-.25,0);
  FURNISH('yw_alkali_cell_rebuilder',M.cx+hw-.45,y,M.cz-.35,-PI*.5);
  FURNISH('yw_dosimeter_tally_stand',M.cx-hw+.35,y,M.cz+hd-.35,0);
  FURNISH('yw_spek_stak_warning_board',M.cx+hw-.35,y,M.cz+hd-.35,PI);
  return 4;
 }
 if(H.wealth==='middle'){
  FURNISH('yw_cyber_surgical_chair',M.cx-.85,y,M.cz+.15,0);
  FURNISH('yw_alkali_cell_rebuilder',M.cx+hw-.45,y,M.cz-.55,-PI*.5);
  FURNISH('yw_porcelain_chassis_rack',M.cx-hw+.40,y,M.cz-.55,PI*.5);
  FURNISH('yw_carcosa_drone_cradle',M.cx+.85,y,M.cz+.35,PI);
  FURNISH('yw_radiation_lead_baffle',M.cx,y,M.cz-hd+.45,0);
  return 5;
 }
 /* rich */
 FURNISH('yw_phylactery_plinth',M.cx,y,M.cz-.15,0);
 FURNISH('yw_neural_busbar_console',M.cx-1.45,y,M.cz+.35,0);
 FURNISH('yw_faraday_shrine_rack',M.cx+1.55,y,M.cz-.35,-PI*.5);
 FURNISH('yw_biogel_mutagen_vat',M.cx-1.55,y,M.cz-.65,PI*.5);
 FURNISH('yw_siho_sealed_veil_cage',M.cx+1.45,y,M.cz+.55,PI);
 return 5;
}

function ysuWinSpec(winPartKey,S){
 const P0=YSUMOD.PARTS[winPartKey];
 return{
  winStyle:P0&&P0.winStyle?P0.winStyle:'slit',
  lumen:S.lumen,
  lit:!!S.lit
 };
}

function ysuModDraw(H){
 const F=H.frame,S=H.style,M=F.main;
 const lotW=F.lotW,lotD=F.lotD,targetH=F.targetH,y0=F.plinth;
 const wf=ysuWinSpec(H.slots.window,S);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 ysuLotCurb(lotW,lotD,y0,H.seed,{frontGap:Math.max(3.6,F.doorW+1.9)});

 /* ================================================================ POOR TIER (3 NON-HEXAGONAL FRAMES) */
 if(H.wealth==='poor'){
  const zFront=M.cz+M.d*.5;

  /* 1. CONTAINER SHACK STACK — offset 2-box cantilevered container stack on vitrified slag plinth */
  if(F.kind==='container_shack_stack'){
   const U=F.upper,y1=y0+M.wallH+.20;
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.40,M.d+.40,y0,{mk:'slag',topMk:'planks',enclave:S.enclave});
    YSUMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      Object.assign({kind:'window',x:F.chir*M.w*.28,y:y0+.85,w:.95,h:.92},wf)
     ],
     back:[Object.assign({kind:'window',x:0,y:y0+.88,w:1.05,h:.90},wf)],
     left:[Object.assign({kind:'window',x:0,y:y0+.88,w:.95,h:.88},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.88,w:.95,h:.88},wf)]
    });
    YSUMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
   });
   ysuNavStair(M.cx,0,zFront+.96,M.cx,y0,zFront+.18,1.52,{rail:false});

   /* Offset cantilevered upper container pod with solid underside soffit & steel I-beams! */
   W(U.cx,0,U.cz,0,()=>{
    YSUMOD_DRAW.corrugated_pod({
     x:0,y:y1,z:0,w:U.w,d:U.d,h:U.wallH,H,soffit:true,ceiling:true,
     front:[Object.assign({kind:'window',x:0,y:y1+.68,w:1.25,h:.95},wf)],
     back:[Object.assign({kind:'window',x:0,y:y1+.72,w:.95,h:.88},wf)],
     left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.10,h:1.98}]:[Object.assign({kind:'window',x:0,y:y1+.72,w:.92,h:.88},wf)],
     right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.10,h:1.98}]:[Object.assign({kind:'window',x:0,y:y1+.72,w:.92,h:.88},wf)]
    });
    ysuDoorPortal(F.chir*U.w*.5,y1,0,F.chir*PI*.5,1.08,1.98,'arcology_collar',{open:.24});
    YSUMOD_DRAW.stacked_container_deck({x:0,y:y1+U.wallH-.02,z:0,w:U.w,d:U.d,H});
    /* External forged-iron safety ladder up the opposite container end to the roof deck */
    ysuIronLadder(-F.chir*(U.w*.5+.04),y1,y1+U.wallH+.30,0,-F.chir*PI*.5,.48,{cage:true});
   });
   /* Navigable exterior steel stair strictly outside both ground & upper containers up to +chir landing */
   const edgeX=Math.max(F.chir*M.cx+M.w*.5,F.chir*U.cx+U.w*.5);
   const stairX=F.chir*(edgeX+.78);
   const doorEdgeX=U.cx+F.chir*U.w*.5;
   box('steel',(stairX+doorEdgeX)*.5,y1-.10,U.cz,Math.abs(stairX-doorEdgeX)+1.24,.10,2.50,P('anodizedGunmetal'));
   ysuNavStair(stairX,0,U.cz+5.05,stairX,y1,U.cz+.85,1.12,{rail:true});

   /* Chopped celadon door-hood + vulcanized pH 2.5 acid-rain rubber apron + Latin fascia */
   ysuChoppedCeladonHood(M.cx,y0+M.wallH-.18,zFront+.04,0,2.65,1.05,{chir:F.chir});
   ysuAcidRainApron(U.cx,y1+U.wallH-.16,U.cz+U.d*.5+.04,0,U.w*.72,.92);
   YSUMOD_DRAW[H.slots.faraday]({x:M.cx,y:y0,z:M.cz,w:M.w,d:M.d,h:M.wallH,H});
   YSUMOD_DRAW[H.slots.signage]({x:M.cx+F.chir*1.75,y:y0+1.15,z:zFront+.05,w:2.2,h:2.1,H});
   YSUMOD_DRAW[H.slots.yard]({x:M.cx+F.chir*(M.w*.5+.88),y:.04,z:M.cz+1.4,H});
   ysuDrawGrafts(H,{zFront,yBase:y0,yEave:y0+M.wallH,doorX:M.cx,wMain:M.w});
   ysuCoronaSpire(U.cx+F.chir*.85,y1+U.wallH+.12,U.cz,targetH-.06,{lumen:S.lumen});

   ysuWalkTarget('outside',M.cx,0,lotD*.5-1.05,{outside:true});
   ysuWalkTarget('pod_ground',M.cx,y0,M.cz);
   ysuWalkTarget('pod_upper',U.cx,y1,U.cz);
  }

  /* 2. HYDRO-VAT LEAN-TO — gutted Metropolis concrete rib wall + corrugated lean-to shed & alkaliGreen tanks */
  else if(F.kind==='hydro_vat_lean_to'){
   const LN=F.lean;
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.38,M.d+.38,y0,{mk:'concrete',topMk:'pave',enclave:S.enclave});
    YSUMOD_DRAW.metro_concrete_rib({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:false,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      {kind:'window',x:-F.chir*M.w*.29,y:y0+.82,w:1.35,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}
     ],
     back:[{kind:'window',x:0,y:y0+.88,w:1.55,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
     left:F.chir<0?[]:[{kind:'window',x:0,y:y0+.88,w:1.35,h:1.10,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
     right:F.chir>0?[]:[{kind:'window',x:0,y:y0+.88,w:1.35,h:1.10,winStyle:'hydro_vat',lumen:'alkali',lit:true}]
    });
    YSUMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
    YSUMOD_DRAW.corrugated_hydro_shed({x:0,y:y0+M.wallH-.02,z:0,w:M.w,d:M.d,h:1.35,H});
   });
   ysuNavStair(M.cx,0,zFront+.96,M.cx,y0,zFront+.18,1.52,{rail:false});

   /* Side corrugated hydroponic sump lean-to shed with solid roof & gable closure + glowing tank */
   svNoWalk(()=>{
    W(LN.cx,0,LN.cz,0,()=>{
     box('bunker',0,0,0,LN.w+.20,y0,LN.d+.20,P('bunkerConcrete'));
     ysuHollowBlock(LN.w,LN.d,y0,LN.wallH,{
      t:.24,mk:'corr',
      front:[{kind:'window',x:0,y:y0+.62,w:1.25,h:1.08,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
      back:[{kind:'window',x:0,y:y0+.72,w:.95,h:.88,winStyle:'slit',lit:true}]
     });
     W(0,0,0,F.chir>0?PI*.5:-PI*.5,()=>{
      ysuMonoPitchRoof(LN.d,LN.w,y0+LN.wallH-.02,.68,{mk:'corr',highFront:false});
     });
    });
    ysuHydroVatUnit(LN.cx,0.04,LN.cz+LN.d*.5+.58,0,1.75,1.45,{d:.58,lit:true});
    ysuCatenaryCables([M.cx+F.chir*M.w*.45,y0+M.wallH+.15,zFront],[LN.cx,y0+LN.wallH+.05,LN.cz+LN.d*.5],.28,3);
   });
   YSUMOD_DRAW[H.slots.canopy]({x:M.cx,y:y0+M.wallH-.22,z:zFront+.04,w:2.65,d:1.05,H});
   YSUMOD_DRAW[H.slots.signage]({x:M.cx-F.chir*2.15,y:y0+2.35,z:zFront+.05,w:2.2,h:1.95,H});
   YSUMOD_DRAW[H.slots.faraday]({x:M.cx,y:y0,z:M.cz,w:M.w,d:M.d,h:M.wallH,H});
   ysuDrawGrafts(H,{zFront,yBase:y0,yEave:y0+M.wallH,doorX:M.cx,wMain:M.w});
   ysuScrubberStack(M.cx-F.chir*1.4,y0+M.wallH+.45,M.cz-.8,2.10,{lumen:'alkali'});
   ysuCoronaSpire(M.cx+F.chir*1.2,y0+M.wallH+.65,M.cz+.6,targetH-.06,{lumen:'alkali'});

   ysuWalkTarget('outside',M.cx,0,lotD*.5-1.05,{outside:true});
   ysuWalkTarget('pod_ground',M.cx,y0,M.cz);
  }

  /* 3. ALLEY KIOSK BUNKER — narrow deep cyber-tinker / spore-broth shophouse with street counter & Shibuya totem */
  else{
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.38,M.d+.38,y0,{mk:'bunker',topMk:'pave',enclave:S.enclave});
    YSUMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:-F.chir*0.95,y:y0,w:F.doorW,h:F.doorH},
      {kind:'window',x:F.chir*1.35,y:y0+.92,w:1.65,h:1.12,winStyle:'hydro_vat',lumen:'amber',lit:true}
     ],
     back:[Object.assign({kind:'window',x:0,y:y0+.92,w:1.15,h:.95},wf)],
     left:[Object.assign({kind:'window',x:-1.2,y:y0+.92,w:1.05,h:.95},wf),Object.assign({kind:'window',x:1.4,y:y0+.92,w:1.05,h:.95},wf)],
     right:[Object.assign({kind:'window',x:-1.2,y:y0+.92,w:1.05,h:.95},wf),Object.assign({kind:'window',x:1.4,y:y0+.92,w:1.05,h:.95},wf)]
    });
    ysuDoorPortal(-F.chir*0.95,y0,M.d*.5,0,F.doorW,F.doorH,'shutter_counter',{open:.26});
    /* Street-front anodized steel spore-broth / cyber-tinker counter under chopped celadon eave slice! */
    svNoWalk(()=>{
     box('titanium',F.chir*1.35,y0+.02,M.d*.5+.32,1.92,.88,.54,P('arcologyTitanium'));
     box('copper',F.chir*1.35,y0+.90,M.d*.5+.34,2.04,.07,.62,P('faradayCopper'));
    });
    YSUMOD_DRAW.kiosk_insulator_deck({x:0,y:y0+M.wallH-.02,z:0,w:M.w,d:M.d,H});
   });
   ysuNavStair(M.cx-F.chir*0.95,0,zFront+.98,M.cx-F.chir*0.95,y0,zFront+.18,1.55,{rail:false});
   ysuChoppedCeladonHood(M.cx,y0+M.wallH-.24,zFront+.04,0,M.w-.20,1.28,{chir:F.chir});
   ysuShibuyaTotem(M.cx+F.chir*(M.w*.5+.02),y0+.85,zFront-.85,F.chir*PI*.5,2.55,'amber');
   ysuLatinFascia(M.cx,y0+M.wallH+.10,zFront+.12,0,M.w-.45,.36,'SPEK STAK','teal');
   YSUMOD_DRAW[H.slots.yard]({x:M.cx+F.chir*(M.w*.5+.95),y:.04,z:M.cz-1.2,H});
   ysuDrawGrafts(H,{zFront,yBase:y0,yEave:y0+M.wallH,doorX:M.cx-F.chir*0.95,wMain:M.w});
   ysuCoronaSpire(M.cx+F.chir*.9,y0+M.wallH+.12,M.cz-.8,targetH-.06,{lumen:'amber'});

   ysuWalkTarget('outside',M.cx-F.chir*0.95,0,lotD*.5-1.05,{outside:true});
   ysuWalkTarget('pod_ground',M.cx,y0,M.cz);
  }
 }

 /* ================================================================ MIDDLE TIER (3 NON-HEXAGONAL FRAMES) */
 else if(H.wealth==='middle'){
  const zFront=M.cz+M.d*.5;

  /* 6. DECON AIRLOCK ROW — L-plan workshop + cylindrical pressurized steel airlock vestibule */
  if(F.kind==='decon_airlock_row'){
   const WG=F.wing,AL=F.airlock;
   const mw=M.w-.76,halfW=mw*.5,cxA=-F.chir*halfW*.5,cxB=F.chir*halfW*.5;
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.44,M.d+.44,y0,{mk:'bunker',topMk:'pave',enclave:S.enclave});
    YSUMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:false,
     front:[
      {kind:'door',x:AL.cx,y:y0,w:F.doorW,h:F.doorH},
      {kind:'door',x:WG.cx,y:y0,w:1.22,h:2.12},
      {kind:'window',x:0,y:y0+.92,w:1.05,h:1.18,winStyle:'lancet',lumen:'alkali',lit:true}
     ],
     back:[
      Object.assign({kind:'window',x:-M.w*.26,y:y0+.95,w:1.10,h:1.12},wf),
      Object.assign({kind:'window',x:M.w*.26,y:y0+.95,w:1.10,h:1.12},wf)
     ],
     left:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.15,h:1.12},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.95,w:1.15,h:1.12},wf)]
    });
    /* Internal partition between decon clinic and bunk quarters */
    W(0,0,0,PI*.5,()=>ysuWallPanel(M.d-.72,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.28,h:2.15}],{t:.26,mk:'alloy'}));
    YSUMOD_DRAW.airlock_scrubber_stack({x:0,y:y0+M.wallH-.02,z:0,w:M.w,d:M.d,H});
   });

   /* L-plan projecting workshop wing */
   W(WG.cx,0,WG.cz,0,()=>{
    ysuPlinth(WG.w+.34,WG.d+.34,y0,{mk:'bunker',topMk:'pave',enclave:S.enclave});
    ysuHollowBlock(WG.w,WG.d,y0,WG.wallH,{
     t:.30,mk:'titanium',
     front:[{kind:'window',x:0,y:y0+.88,w:1.45,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
     back:[{kind:'door',x:0,y:y0,w:1.22,h:2.12}],
     left:[Object.assign({kind:'window',x:0,y:y0+.92,w:.95,h:1.00},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.92,w:.95,h:1.00},wf)],
     ceiling:true
    });
    ysuFlatTechRoof(WG.w,WG.d,y0+WG.wallH-.02,{mk:'titanium',parapetH:.34});
   });

   /* Projecting cylindrical pressurized steel decon airlock vestibule directly on entry axis! */
   ysuDeconAirlock(AL.cx,y0,AL.cz,0,AL.w,AL.d,AL.h,{doorW:F.doorW,doorH:F.doorH});
   ysuNavStair(AL.cx,0,AL.cz+AL.d*.5+1.05,AL.cx,y0,AL.cz+AL.d*.5+.12,1.65,{rail:false});

   /* Alkali wash tank + sensor mask + grafts + calibrated corona mast */
   ysuHydroVatUnit(AL.cx-F.chir*2.05,0.04,AL.cz-.15,0,1.65,1.48,{d:.62,lit:true});
   YSUMOD_DRAW[H.slots.canopy]({x:WG.cx,y:y0+WG.wallH-.22,z:WG.cz+WG.d*.5+.04,w:2.6,d:.95,H});
   YSUMOD_DRAW[H.slots.signage]({x:WG.cx,y:y0+WG.wallH+.04,z:WG.cz+WG.d*.5+.08,w:2.6,h:2.1,H});
   YSUMOD_DRAW[H.slots.faraday]({x:M.cx,y:y0,z:M.cz,w:M.w,d:M.d,h:M.wallH,H});
   ysuDrawGrafts(H,{zFront:WG.cz+WG.d*.5,yBase:y0,yEave:y0+WG.wallH,doorX:WG.cx,wMain:WG.w});
   ysuCoronaSpire(M.cx-F.chir*2.6,y0+M.wallH+1.26,M.cz-.6,targetH-.06,{lumen:'alkali'});

   ysuWalkTarget('outside',AL.cx,0,lotD*.5-1.10,{outside:true});
   ysuWalkTarget('decon_clinic',cxA,y0,M.cz);
   ysuWalkTarget('bunk_quarters',cxB,y0,M.cz);
   ysuWalkTarget('airlock_store',WG.cx,y0,WG.cz);
  }

  /* 4 & 5. SHIBUYA CANTILEVER TENEMENT & CHOPPED GOTHIC SPLICE */
  else{
   const U=F.upper,y1=y0+M.wallH+.20;
   const isGothic=(F.kind==='chopped_gothic_splice');
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.44,M.d+.44,y0,{mk:isGothic?'cutStone':'concrete',topMk:'pave',enclave:S.enclave});
    YSUMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      Object.assign({kind:'window',x:-M.w*.30,y:y0+.88,w:1.05,h:1.18},wf),
      Object.assign({kind:'window',x:M.w*.30,y:y0+.88,w:1.05,h:1.18},wf)
     ],
     back:[
      Object.assign({kind:'window',x:-M.w*.26,y:y0+.92,w:1.02,h:1.08},wf),
      Object.assign({kind:'window',x:M.w*.26,y:y0+.92,w:1.02,h:1.08},wf)
     ],
     left:[Object.assign({kind:'window',x:0,y:y0+.92,w:1.08,h:1.10},wf)],
     right:[Object.assign({kind:'window',x:0,y:y0+.92,w:1.08,h:1.10},wf)]
    });
    YSUMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
   });
   ysuNavStair(M.cx,0,zFront+1.02,M.cx,y0,zFront+.18,1.68,{rail:false});

   /* Upper cantilevered dark-alloy tenement OR spliced petrol-slate arcology pod over blown-out Gothic piers! */
   W(U.cx,0,U.cz,0,()=>{
    const upMk=isGothic?'alloy':'gunmetal';
    ysuHollowBlock(U.w,U.d,y1,U.wallH,{
     t:.30,mk:upMk,enclave:S.enclave,soffit:true,ceiling:true,
     front:[
      Object.assign({kind:'window',x:-U.w*.27,y:y1+.72,w:1.05,h:1.08},wf),
      Object.assign({kind:'window',x:U.w*.27,y:y1+.72,w:1.05,h:1.08},wf)
     ],
     back:[Object.assign({kind:'window',x:0,y:y1+.76,w:1.15,h:1.02},wf)],
     left:F.chir>0?[{kind:'door',x:0,y:y1,w:1.18,h:2.04}]:[Object.assign({kind:'window',x:0,y:y1+.76,w:1.02,h:1.02},wf)],
     right:F.chir<0?[{kind:'door',x:0,y:y1,w:1.18,h:2.04}]:[Object.assign({kind:'window',x:0,y:y1+.76,w:1.02,h:1.02},wf)]
    });
    ysuDoorPortal(-F.chir*U.w*.5,y1,0,-F.chir*PI*.5,1.16,2.04,isGothic?'decon_bulkhead':'arcology_collar',{open:.24});
    YSUMOD_DRAW[H.slots['F.roof']]({x:0,y:y1+U.wallH-.02,z:0,w:U.w,d:U.d,H});
    if(isGothic){
     ysuFaradayExocage(U.w,U.d,y1,U.wallH,{pad:.20,doorGapW:0,roofGrid:true});
    }else{
     /* Caged condenser scrubbers & catenary trunk-cables on Shibuya cantilever tenement */
     ysuScrubberCage(F.chir*(U.w*.5+.02),y1+.85,1.2,F.chir*PI*.5,.92);
     ysuLatinFascia(0,y1+.14,U.d*.5+.06,0,Math.min(4.2,U.w-.8),.40,'SPEK STAK',S.lumen);
    }
   });

   /* Navigable exterior steel fire-stair strictly outside BOTH M and U on -chir side, bridged across M's roof to U's door */
   const edgeMidX=Math.max(M.w*.5,-F.chir*U.cx+U.w*.5);
   const stairMidX=-F.chir*(edgeMidX+.86);
   const doorMidX=U.cx-F.chir*U.w*.5;
   box('steel',(stairMidX+doorMidX)*.5,y1-.10,U.cz,Math.abs(stairMidX-doorMidX)+1.32,.10,2.75,P('anodizedGunmetal'));
   ysuNavStair(stairMidX,0,U.cz+5.75,stairMidX,y1,U.cz+.95,1.20,{rail:true});

   /* Signature Scrap-Eternian chopped celadon hood, catenary cables, Shibuya totem & yard gear */
   YSUMOD_DRAW[H.slots.canopy]({x:M.cx,y:y0+M.wallH-.24,z:zFront+.04,w:3.10,d:1.18,H});
   if(isGothic){
    ysuSensorMask(M.cx+F.chir*2.3,y0+2.65,zFront+.06,0,.52,S.maskMode);
   }
   ysuShibuyaTotem(U.cx+F.chir*(U.w*.5+.02),y1+.35,U.cz+U.d*.5-.85,F.chir*PI*.5,2.45,S.lumen);
   ysuCatenaryCables([M.cx-F.chir*M.w*.45,y0+M.wallH,zFront],[U.cx+F.chir*U.w*.42,y1+.2,U.cz+U.d*.5],.36,3);
   YSUMOD_DRAW[H.slots.yard]({x:M.cx+F.chir*(M.w*.5+.92),y:.04,z:zFront+.55,H});
   ysuDrawGrafts(H,{zFront,yBase:y0,yEave:y0+M.wallH,doorX:M.cx,wMain:M.w});

   const roofBaseY=isGothic?(y1+U.wallH+1.12):(y1+U.wallH+1.45);
   ysuCoronaSpire(U.cx-F.chir*U.w*.18,roofBaseY,U.cz-.4,targetH-.06,{lumen:S.lumen});

   ysuWalkTarget('outside',M.cx,0,lotD*.5-1.10,{outside:true});
   ysuWalkTarget('tenement_ground',M.cx,y0,M.cz);
   ysuWalkTarget('tenement_upper',U.cx,y1,U.cz);
  }
 }

 /* ================================================================ RICH TIER (3 NON-HEXAGONAL FRAMES) */
 else{
  /* 7. HENGE FARADAY TOWER — 3 st rectilinear archaeotech broker tower inside full exterior faradayCopper exocage! */
  if(F.kind==='henge_faraday_tower'){
   const U=F.upper,TP=F.top;
   const y1=y0+M.wallH+.20,y2=y1+U.wallH+.20;
   const zFront=M.cz+M.d*.5;

   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.52,M.d+.52,y0,{mk:'bunker',topMk:'pave',enclave:'henge'});
    /* Ground storey with backlit stained-alabaster / violet lancet bays & internal partition */
    YSUMOD_DRAW[H.slots.wall]({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      {kind:'window',x:-M.w*.31,y:y0+.85,w:1.18,h:1.48,winStyle:'lancet',lumen:'violet',lit:true},
      {kind:'window',x:M.w*.31,y:y0+.85,w:1.18,h:1.48,winStyle:'lancet',lumen:'violet',lit:true}
     ],
     back:[
      {kind:'window',x:-M.w*.28,y:y0+.92,w:1.12,h:1.35,winStyle:'lancet',lumen:'teal',lit:true},
      {kind:'window',x:M.w*.28,y:y0+.92,w:1.12,h:1.35,winStyle:'lancet',lumen:'teal',lit:true}
     ],
     left:[{kind:'window',x:0,y:y0+.92,w:1.18,h:1.35,winStyle:'faraday',lit:true}],
     right:[{kind:'window',x:0,y:y0+.92,w:1.18,h:1.35,winStyle:'faraday',lit:true}]
    });
    ysuWallPanel(M.w-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.35,h:2.22}],{t:.26,mk:'alloy'});
    YSUMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});

    /* Level 1 setback rectilinear deck */
    ysuHollowBlock(U.w,U.d,y1,U.wallH,{
     t:.30,mk:'alloy',enclave:'henge',ceiling:true,
     front:[
      {kind:'window',x:0,y:y1+.68,w:1.55,h:1.45,winStyle:'lancet',lumen:'violet',lit:true},
      {kind:'window',x:-U.w*.32,y:y1+.76,w:.95,h:1.15,winStyle:'faraday',lit:true},
      {kind:'window',x:U.w*.32,y:y1+.76,w:.95,h:1.15,winStyle:'faraday',lit:true}
     ],
     back:[{kind:'window',x:0,y:y1+.78,w:1.35,h:1.18,winStyle:'lancet',lumen:'teal',lit:true}],
     left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.20,h:2.06}]:[{kind:'window',x:0,y:y1+.78,w:1.05,h:1.10,winStyle:'faraday',lit:true}],
     right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.20,h:2.06}]:[{kind:'window',x:0,y:y1+.78,w:1.05,h:1.10,winStyle:'faraday',lit:true}]
    });
    ysuDoorPortal(F.chir*U.w*.5,y1,0,F.chir*PI*.5,1.18,2.06,'decon_bulkhead',{open:.25});

    /* Level 2 top telemetry archive deck + Faraday corona crown */
    ysuHollowBlock(TP.w,TP.d,y2,TP.wallH,{
     t:.28,mk:'titanium',enclave:'henge',ceiling:true,
     front:[{kind:'window',x:0,y:y2+.62,w:1.65,h:1.35,winStyle:'lancet',lumen:'teal',lit:true}],
     back:[{kind:'window',x:0,y:y2+.68,w:1.25,h:1.15,winStyle:'faraday',lit:true}],
     left:F.chir>0?[{kind:'door',x:0,y:y2,w:1.16,h:2.00}]:[{kind:'window',x:0,y:y2+.70,w:.95,h:1.00,winStyle:'faraday',lit:true}],
     right:F.chir<0?[{kind:'door',x:0,y:y2,w:1.16,h:2.00}]:[{kind:'window',x:0,y:y2+.70,w:.95,h:1.00,winStyle:'faraday',lit:true}]
    });
    ysuDoorPortal(-F.chir*TP.w*.5,y2,0,-F.chir*PI*.5,1.14,2.00,'arcology_collar',{open:.25});
    YSUMOD_DRAW.faraday_corona_crown({x:0,y:y2+TP.wallH-.02,z:0,w:TP.w,d:TP.d,H});

    /* Full exterior faradayCopper lightning-mesh exocage enveloping all 3 tiers! */
    ysuFaradayExocage(M.w,M.d,y0,M.wallH,{pad:.24,doorGapW:2.4,doorGapH:2.85,doorX:0,roofGrid:false});
    ysuFaradayExocage(U.w,U.d,y1,U.wallH,{pad:.22,doorGapW:0,roofGrid:false});
    ysuFaradayExocage(TP.w,TP.d,y2,TP.wallH,{pad:.20,doorGapW:0,roofGrid:true});
   });

   /* Approach stair + 2-stage navigable exterior steel stair flights (y0 -> y1 on +chir, rear y1 catwalk, y1 -> y2 on -chir) */
   ysuNavStair(M.cx,0,zFront+1.10,M.cx,y0,zFront+.22,1.82,{rail:false});
   const xSt1=M.cx+F.chir*(M.w*.5+1.15);
   const xLand1=M.cx+F.chir*(U.w*.5+.95);
   const zRearCat=M.cz-M.d*.5-1.05;
   /* Continuous y1 side deck from Flight 1 top (M.cz + 0.45) back to zRearCat + bridge to Level 1 side door */
   box('steel',xSt1,y1-.12,(zRearCat+M.cz+.55)*.5,1.85,.12,(M.cz+.55-zRearCat)+1.65,P('anodizedGunmetal'));
   box('steel',(xSt1+xLand1)*.5,y1-.12,M.cz,Math.abs(xSt1-xLand1)+1.85,.12,2.40,P('anodizedGunmetal'));
   ysuNavStair(xSt1,0,M.cz+5.75,xSt1,y1,M.cz+.52,1.26,{rail:true});
   /* Rear linking steel catwalk at y1 -> Flight 2 on -chir side up to y2 */
   const xSt2=M.cx-F.chir*(M.w*.5+1.15);
   box('steel',0,y1-.12,zRearCat,Math.abs(xSt1-xSt2)+1.85,.12,1.65,P('anodizedGunmetal'));
   const xLand2=M.cx-F.chir*(TP.w*.5+.95);
   box('steel',(xSt2+xLand2)*.5,y2-.12,M.cz+.15,Math.abs(xSt2-xLand2)+1.85,.12,2.50,P('anodizedGunmetal'));
   ysuNavStair(xSt2,y1,zRearCat+.72,xSt2,y2,M.cz-1.05,1.22,{rail:true});

   ysuChoppedCeladonHood(M.cx,y0+M.wallH-.20,zFront+.28,0,3.35,1.18,{chir:F.chir});
   ysuLatinFascia(M.cx,y1+.12,M.cz+U.d*.5+.26,0,3.6,.40,'HV-BUS 44KV','violet');
   ysuShibuyaTotem(M.cx-F.chir*(M.w*.5+.28),y0+1.4,zFront-1.2,-F.chir*PI*.5,2.75,'violet');
   YSUMOD_DRAW[H.slots.yard]({x:M.cx-F.chir*3.8,y:.04,z:zFront+1.15,H});
   ysuDrawGrafts(H,{zFront:zFront+.28,yBase:y0,yEave:y0+M.wallH,doorX:M.cx,wMain:M.w});
   ysuCoronaSpire(M.cx,y2+TP.wallH+.12,M.cz,targetH-.06,{lumen:'violet'});

   ysuWalkTarget('outside',M.cx,0,lotD*.5-1.20,{outside:true});
   ysuWalkTarget('henge_sanctum',M.cx,y0,M.cz+M.d*.22);
   ysuWalkTarget('henge_bunk_hall',M.cx,y0,M.cz-M.d*.22);
   ysuWalkTarget('henge_clinic_deck',M.cx,y1,M.cz);
   ysuWalkTarget('henge_telemetry_loft',M.cx,y2,M.cz);
  }

  /* 8. CARCOSA MEGABLOCK GRAFT — U-court of twin Metropolis dark-alloy rib wings + enclosed skybridge & chopped celadon skirts */
  else if(F.kind==='carcosa_megablock_graft'){
   const WL=F.leftWing,WR=F.rightWing,SB=F.skybridge;
   const y1=y0+M.wallH+.22;
   const zCourtDoor=M.cz+M.d*.5;

   /* Rear concourse linking Left & Right Metropolis rib wings around the central hydro-court */
   W(0,0,M.cz,0,()=>{
    ysuPlinth(5.6,M.d+.40,y0,{mk:'concrete',topMk:'pave',enclave:'carcosa'});
    ysuHollowBlock(5.4,M.d,y0,M.wallH,{
     t:.32,mk:'alloy',enclave:'carcosa',ceiling:true,
     front:[{kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH}],
     back:[{kind:'window',x:0,y:y0+.95,w:1.55,h:1.25,winStyle:'lancet',lumen:'teal',lit:true}],
     left:[{kind:'door',x:0,y:y0,w:1.30,h:2.18}],
     right:[{kind:'door',x:0,y:y0,w:1.30,h:2.18}]
    });
    YSUMOD_DRAW[H.slots.portal]({x:0,y:y0,z:M.d*.5,ry:0,w:F.doorW,h:F.doorH});
    ysuFlatTechRoof(5.4,M.d,y0+M.wallH-.02,{mk:'alloy',parapetH:.36});
   });
   ysuNavStair(0,0,zCourtDoor+1.05,0,y0,zCourtDoor+.18,1.75,{rail:false});

   for(const [ sgn,WG ] of[[-1,WL],[1,WR]]){
    W(WG.cx,0,WG.cz,0,()=>{
     ysuPlinth(WG.w+.40,WG.d+.40,y0,{mk:'concrete',topMk:'pave',enclave:'carcosa'});
     ysuHollowBlock(WG.w,WG.d,y0,WG.wallH,{
      t:.32,mk:'concrete',metroRibs:true,enclave:'carcosa',ceiling:true,
      front:[{kind:'window',x:0,y:y0+.88,w:1.45,h:1.25,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
      back:[{kind:'window',x:0,y:y0+.92,w:1.25,h:1.15,winStyle:'faraday',lit:true}],
      left:sgn>0
       ?[{kind:'door',x:M.cz-WG.cz,y:y0,w:1.30,h:2.18},{kind:'window',x:2.2,y:y0+.92,w:1.25,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}]
       :[{kind:'window',x:-2.0,y:y0+.92,w:1.15,h:1.15,winStyle:'faraday',lit:true},{kind:'window',x:2.0,y:y0+.92,w:1.15,h:1.15,winStyle:'faraday',lit:true}],
      right:sgn<0
       ?[{kind:'door',x:-(M.cz-WG.cz),y:y0,w:1.30,h:2.18},{kind:'window',x:-2.2,y:y0+.92,w:1.25,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}]
       :[{kind:'window',x:-2.0,y:y0+.92,w:1.15,h:1.15,winStyle:'faraday',lit:true},{kind:'window',x:2.0,y:y0+.92,w:1.15,h:1.15,winStyle:'faraday',lit:true}]
     });
     YSUMOD_DRAW.skybridge_celadon_crown({x:0,y:y0+WG.wallH-.02,z:0,w:WG.w,d:WG.d,H});
     /* Double chopped celadon eave skirts bolted onto the front of both Metropolis rib wings! */
     ysuChoppedCeladonHood(0,y0+WG.wallH-.18,WG.d*.5+.04,0,WG.w-.20,1.15,{chir:sgn});
     ysuChoppedCeladonHood(0,y0+2.35,WG.d*.5+.04,0,WG.w*.78,.88,{chir:-sgn});
    });
   }

   /* Enclosed steel-and-glass skybridge spanning high over the central hydro-court (solid soffit underneath!) */
   W(SB.cx,0,SB.cz,0,()=>{
    ysuHollowBlock(SB.w,SB.d,y1,SB.wallH,{
     t:.28,mk:'titanium',enclave:'carcosa',soffit:true,ceiling:true,
     front:[
      {kind:'window',x:-SB.w*.26,y:y1+.58,w:1.65,h:1.45,winStyle:'faraday',lit:true},
      {kind:'window',x:SB.w*.26,y:y1+.58,w:1.65,h:1.45,winStyle:'faraday',lit:true}
     ],
     back:[
      {kind:'window',x:-SB.w*.24,y:y1+.62,w:1.45,h:1.35,winStyle:'lancet',lumen:'teal',lit:true},
      {kind:'window',x:SB.w*.24,y:y1+.62,w:1.45,h:1.35,winStyle:'lancet',lumen:'teal',lit:true}
     ],
     left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.20,h:2.05}]:[],
     right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.20,h:2.05}]:[]
    });
    ysuDoorPortal(F.chir*SB.w*.5,y1,0,F.chir*PI*.5,1.18,2.05,'arcology_collar',{open:.25});
    ysuFlatTechRoof(SB.w,SB.d,y1+SB.wallH-.02,{mk:'titanium',parapetH:.38});
    ysuLatinFascia(0,y1+.10,SB.d*.5+.06,0,4.2,.42,'CARCOSA 04','teal');
   });

   /* Wing rooftop walkway & exterior steel stair up to the skybridge door */
   const wingX=F.chir*WR.cx;
   const outStairX=F.chir*(WR.cx+WR.w*.5+.92);
   box('steel',(wingX+outStairX)*.5,y1-.12,SB.cz,Math.abs(outStairX-wingX)+WR.w*.8,.12,2.60,P('anodizedGunmetal'));
   ysuNavStair(outStairX,0,SB.cz+5.20,outStairX,y1,SB.cz+1.28,1.26,{rail:true});

   /* Sunken/court transformer & glowing hydro-vat flanking the central court walk (keeping x=0 axis clear!) */
   ysuHydroVatUnit(-1.85,0.04,3.85,PI*.5,1.85,1.42,{d:.55,lit:true});
   YSUMOD_DRAW.steatite_transformer({x:1.85,y:.04,z:3.85,ry:-PI*.5});
   ysuShibuyaTotem(-F.chir*(WR.cx+WR.w*.5+.02),y0+1.35,WL.cz+WL.d*.5-1.1,-F.chir*PI*.5,2.85,'amber');
   ysuCatenaryCables([WL.cx+WL.w*.45,y0+WL.wallH,WL.cz+WL.d*.5],[WR.cx-WR.w*.45,y0+WR.wallH,WR.cz+WR.d*.5],.44,3);
   ysuDrawGrafts(H,{zFront:WL.cz+WL.d*.5,yBase:y0,yEave:y0+WL.wallH,doorX:WL.cx,wMain:WL.w});
   ysuCoronaSpire(SB.cx,y1+SB.wallH+.12,SB.cz,targetH-.06,{lumen:'teal'});

   ysuWalkTarget('outside',0,0,lotD*.5-1.20,{outside:true});
   ysuWalkTarget('megablock_concourse',0,y0,M.cz);
   ysuWalkTarget('megablock_left_wing',WL.cx,y0,WL.cz);
   ysuWalkTarget('megablock_right_wing',WR.cx,y0,WR.cz);
   ysuWalkTarget('skybridge_gallery',SB.cx,y1,SB.cz);
  }

  /* 9. RELIC SYNDICATE COMPOUND — walled bunkerConcrete compound + 2 st blackened Deco-Gothic hall & 44kV substation */
  else{
   const U=F.upper,CP=F.compound;
   const y1=y0+M.wallH+.22;
   const zFront=M.cz+M.d*.5;

   /* Orthogonal bunkerConcrete perimeter blast-wall with wide open front blast-gate on x=0 entry axis! */
   const gateW=3.40;
   svNoWalk(()=>{
    const cw=CP.w,cd=CP.d,ch=CP.wallH;
    box('bunker',0,0,-cd*.5,cw,ch,.34,P('bunkerConcrete'));
    box('bunker',-cw*.5,0,0,.34,ch,cd-.34,P('bunkerConcrete'));
    box('bunker',cw*.5,0,0,.34,ch,cd-.34,P('bunkerConcrete'));
    const segW=(cw-gateW)*.5;
    box('bunker',-(gateW*.5+segW*.5),0,cd*.5,segW,ch,.36,P('bunkerConcrete'));
    box('bunker',gateW*.5+segW*.5,0,cd*.5,segW,ch,.36,P('bunkerConcrete'));
    /* Armoured compound blast-gate portal frame & ISNESLAY Latin lintel */
    for(const sx of[-1,1]){
     box('lead',sx*(gateW*.5+.18),0,cd*.5,.40,ch+.65,.52,P('leadApron'));
     ysuSteatiteInsulator(sx*(gateW*.5+.18),ch+.65,cd*.5,.55,{r:.11,corona:'amber'});
    }
    box('steel',0,ch+.12,cd*.5,gateW+.76,.48,.48,P('vulcanBlack'));
    ysuLatinFascia(0,ch+.18,cd*.5+.25,0,gateW+.48,.38,'ISNESLAY','amber');
    box('copper',0,ch-.04,-cd*.5,cw+.08,.06,.40,P('faradayCopper'));
   });

   /* 2-storey soot-blackened Deco-Gothic main hall inside the compound */
   W(M.cx,0,M.cz,0,()=>{
    ysuPlinth(M.w+.48,M.d+.48,y0,{mk:'cutStone',topMk:'pave',enclave:S.enclave});
    YSUMOD_DRAW.soot_gothic_brick({
     x:0,y:y0,z:0,w:M.w,d:M.d,h:M.wallH,H,ceiling:true,
     front:[
      {kind:'door',x:0,y:y0,w:F.doorW,h:F.doorH},
      {kind:'window',x:-M.w*.30,y:y0+.88,w:1.18,h:1.42,winStyle:'lancet',lumen:'amber',lit:true},
      {kind:'window',x:M.w*.30,y:y0+.88,w:1.18,h:1.42,winStyle:'lancet',lumen:'amber',lit:true}
     ],
     back:[
      {kind:'window',x:-M.w*.26,y:y0+.92,w:1.12,h:1.30,winStyle:'lancet',lumen:'violet',lit:true},
      {kind:'window',x:M.w*.26,y:y0+.92,w:1.12,h:1.30,winStyle:'lancet',lumen:'violet',lit:true}
     ],
     left:[{kind:'window',x:0,y:y0+.92,w:1.15,h:1.30,winStyle:'faraday',lit:true}],
     right:[{kind:'window',x:0,y:y0+.92,w:1.15,h:1.30,winStyle:'faraday',lit:true}]
    });
    ysuWallPanel(M.w-.76,y0,M.wallH-.04,[{kind:'door',x:0,y:y0,w:1.36,h:2.22}],{t:.26,mk:'sootBrick'});
    ysuDoorPortal(0,y0,M.d*.5,0,F.doorW,F.doorH,'salvaged_lancet_portal',{open:.28});
   });
   ysuNavStair(M.cx,0,zFront+1.10,M.cx,y0,zFront+.20,1.80,{rail:false});

   /* Upper capacitor reliquary vault + 44kV steatite HV substation roof rack */
   W(U.cx,0,U.cz,0,()=>{
    ysuHollowBlock(U.w,U.d,y1,U.wallH,{
     t:.32,mk:'sootBrick',gothicPiers:true,enclave:S.enclave,soffit:true,ceiling:true,
     front:[
      {kind:'window',x:-U.w*.26,y:y1+.68,w:1.08,h:1.32,winStyle:'lancet',lumen:'violet',lit:true},
      {kind:'window',x:U.w*.26,y:y1+.68,w:1.08,h:1.32,winStyle:'lancet',lumen:'violet',lit:true}
     ],
     back:[{kind:'window',x:0,y:y1+.72,w:1.25,h:1.22,winStyle:'lancet',lumen:'amber',lit:true}],
     left:F.chir<0?[{kind:'door',x:0,y:y1,w:1.20,h:2.06}]:[{kind:'window',x:0,y:y1+.75,w:1.02,h:1.10,winStyle:'faraday',lit:true}],
     right:F.chir>0?[{kind:'door',x:0,y:y1,w:1.20,h:2.06}]:[{kind:'window',x:0,y:y1+.75,w:1.02,h:1.10,winStyle:'faraday',lit:true}]
    });
    ysuDoorPortal(F.chir*U.w*.5,y1,0,F.chir*PI*.5,1.18,2.06,'decon_bulkhead',{open:.25});
    YSUMOD_DRAW.hv_substation_crown({x:0,y:y1+U.wallH-.02,z:0,w:U.w,d:U.d,H});
   });

   /* Navigable exterior steel stair in side courtyard alley (outside M.w*0.5, inside compound blast-wall!), bridged to U's door */
   const stairCompX=F.chir*(M.w*.5+.86);
   const doorCompX=U.cx+F.chir*U.w*.5;
   box('steel',(stairCompX+doorCompX)*.5,y1-.12,U.cz,Math.abs(stairCompX-doorCompX)+1.32,.12,2.85,P('anodizedGunmetal'));
   ysuNavStair(stairCompX,0,U.cz+6.35,stairCompX,y1,U.cz+1.05,1.22,{rail:true});

   ysuChoppedCeladonHood(M.cx,y0+M.wallH-.20,zFront+.04,0,3.45,1.20,{chir:F.chir});
   YSUMOD_DRAW.decon_lime_sluice({x:-3.8,y:.04,z:5.8});
   YSUMOD_DRAW.optic_mask_shrine({x:3.8,y:.04,z:5.8,H});
   ysuDrawGrafts(H,{zFront,yBase:y0,yEave:y0+M.wallH,doorX:M.cx,wMain:M.w});
   ysuCoronaSpire(U.cx,y1+U.wallH+1.25,U.cz,targetH-.06,{lumen:'amber'});

   ysuWalkTarget('outside',0,0,lotD*.5-1.15,{outside:true});
   ysuWalkTarget('syndicate_hall',M.cx,y0,M.cz+M.d*.22);
   ysuWalkTarget('syndicate_bunks',M.cx,y0,M.cz-M.d*.22);
   ysuWalkTarget('capacitor_reliquary',U.cx,y1,U.cz);
  }
 }

 if(!svixOn)ysuModFurnishFallback(H);
}

/* Helper to build & bind a YSUMOD house on a defBuilding placement */
function ysuBuildModDef(defSeed,wealth,presetOpts){
 return function(o){
  const opt=o||{};
  const v=opt.v|0;
  const baseSeed=typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor
   ?KMODHOUSE.seedFor(defSeed,v,v*37+11)
   :((defSeed*131+v*977+17)>>>0);
  reseed(baseSeed);
  /* Guarantee all 3 frames of the tier appear across default sheet variants v=0..5 when batchSeed===0 & no explicit frame */
  const tierFrames=YSUMOD.FRAMES_BY_WEALTH[wealth];
  const sheetFrame=(opt.frame==null&&opt.house==null&&typeof KMODHOUSE!=='undefined'&&KMODHOUSE.batchSeed()===0&&v<3)
   ?tierFrames[v%tierFrames.length]
   :opt.frame;
  const H=opt.house||YSUMOD.house(Object.assign({
   wealth,
   frame:sheetFrame,
   seed:baseSeed,
   id:(CURREC&&CURREC.id)?CURREC.id:('ysu-'+wealth+'-'+v)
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
  ysuModDraw(H);
 };
}

defBuilding({
 key:'ysu-mod-poor',
 name:'Yusar Scrap-Container Stack and Hydro-Vat Shanty (poor)',
 seed:34501,
 cls:'building',kind:'dwelling',
 w:11.4,d:12.6,h:7.4,
 cut:true,variants:6,budget:65000,
 tags:{culture:'yusar',style:'yusar-carcosa',state:'salvage',wealth:'poor',types:['dwelling-single','shop'],lit:true},
 build:ysuBuildModDef(34501,'poor',{
  enclave:'carcosa',
  detailMix:KMODHOUSE.PRESET_POLICIES.carcosa_core.detailMix
 })
});

defBuilding({
 key:'ysu-mod-middle',
 name:'Yusar Dark-Shibuya Cantilever Tenement and Decon Row (middle)',
 seed:34502,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:10.8,
 cut:true,variants:6,budget:95000,
 tags:{culture:'yusar',style:'yusar-carcosa',state:'salvage',wealth:'middle',types:['dwelling-single','industry'],lit:true},
 build:ysuBuildModDef(34502,'middle',{
  enclave:'carcosa',
  detailMix:KMODHOUSE.PRESET_POLICIES.carcosa_core.detailMix
 })
});

defBuilding({
 key:'ysu-mod-rich',
 name:'Yusar Faraday Broker Tower and Carcosa Skybridge Compound (rich)',
 seed:34503,
 cls:'building',kind:'dwelling',
 w:20.6,d:21.4,h:14.4,
 cut:true,variants:6,budget:140000,
 tags:{culture:'yusar',style:'yusar-henge',state:'salvage',wealth:'rich',types:['dwelling-multi','civic'],lit:true},
 build:ysuBuildModDef(34503,'rich',{
  enclave:'henge',
  detailMix:KMODHOUSE.PRESET_POLICIES.henge_core.detailMix
 })
});

defBuilding({
 key:'ysu-mod-cordon',
 name:'Stil-Wok Quarantine Cordon Mix (Yusar + Scavenged Eternian)',
 seed:34504,
 cls:'building',kind:'dwelling',
 w:15.2,d:15.8,h:10.8,
 cut:true,variants:6,budget:95000,
 tags:{culture:'yusar',style:'yusar-stil-wok',state:'salvage',wealth:'middle',types:['dwelling-single','market','shop'],lit:true},
 build:ysuBuildModDef(34504,'middle',{
  enclave:'stil_wok',
  detailMix:KMODHOUSE.PRESET_POLICIES.stil_wok_cordon.detailMix
 })
});
