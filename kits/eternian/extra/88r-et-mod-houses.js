// prefix: et
/* ================================================================= ETERNIAN: modular architecture, 3D drawer & 9 defs (88r)
   [draw]. etModDraw(H) builds all 16 procedural massing frames across all 5 Eternal State & Exile regions:
     - Poor:   hex_silt_cell, elongated_hex_row, canal_infill_shophouse, knockdown_hex_crib, knockdown_canal_shed
     - Middle: hex_lantern_house, twin_hex_siheyuan, deco_buttress_hex, canal_arcade_infill, farport_qilou_hex, quarantine_bastion_hex
     - Rich:   double_eave_hex_palace, gothic_organ_hex_tower, tri_hex_mandarin_villa, ogee_scale_sanctuary, canal_guild_infill_hall
   Registers seeds 7021..7029:
     et_mod_poor (7021), et_mod_common (7022), et_mod_ministry (7023),
     et_mod_farport_upper (7024), et_mod_farport_low (7025), et_mod_frontier (7026),
     et_mod_exile_poor (7027), et_mod_exile_common (7028), et_mod_exile_rich (7029). */

function etModFurnishFallback(H){
 const F=H.frame,list=H.style.fallbackFurn||[];
 const y=F.plinth+.03;
 let cx=0,cz=0,rx=1.5,rz=1.5;
 if(F.lozenge){
  cx=F.lozenge.cx;cz=F.lozenge.cz;rx=F.lozenge.fw*.38;rz=F.lozenge.hd*.55;
 }else if(F.rect){
  cx=F.rect.cx;cz=F.rect.cz;rx=F.rect.w*.32;rz=F.rect.d*.34;
 }else if(F.hex){
  const r=(F.hex.coreR||F.hex.R)*.52;
  cx=F.hex.cx;cz=F.hex.cz;rx=r;rz=r;
 }
 const spots=[
  [cx-rx,cz-rz,0],
  [cx+rx,cz-rz,0],
  [cx,cz-.25,0],
  [cx-rx,cz+rz*.45,PI*.5],
  [cx+rx,cz+rz*.45,-PI*.5]
 ];
 let n=0;
 for(let i=0;i<list.length&&i<spots.length;i++){
  const sp=spots[i];
  FURNISH(list[i],sp[0],y,sp[1],sp[2]);
  n++;
 }
 return n;
}

/* Ground plot apron / canal quay podium / timber wharf deck calibrated to H.lot so every variant sits grounded in its lot */
function etModPlotApron(H){
 const F=H.frame,aw=H.lot.w-.55,ad=H.lot.d-.55;
 if(H.region==='farport_low'){
  /* 100% timber wharf boardwalk apron & mooring piles (zero stone/brick/paving/lime!) */
  const tm=P('timber'),bd=P('timberL');
  box('planks',0,0,0,aw,.12,ad,bd);
  svNoWalk(()=>{
   for(const sx of[-1,1])for(const sz of[-1,1]){
    cyl('timber',sx*(aw*.5-.22),0,sz*(ad*.5-.22),.16,.78,tm,8);
   }
  });
  return;
 }
 if(F.pool){
  /* Reflecting water pool for ogee_scale_sanctuary */
  const sd=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
  const pw=aw,pd=ad;
  box('stone',0,0,0,pw-.6,.05,pd-.6,new THREE.Color(sd).multiplyScalar(.62));
  box('water',0,.05,0,pw-.6,.38,pd-.6,new THREE.Color(ET_WATER));
  svNoWalk(()=>{
   for(const[x,z,w,d] of[[0,pd*.5-.22,pw,.44],[0,-pd*.5+.22,pw,.44],[pw*.5-.22,0,.44,pd-.88],[-pw*.5+.22,0,.44,pd-.88]]){
    box('stone',x,0,z,w,.52,d,sd);
   }
  });
  return;
 }
 const pMk=H.wealth==='poor'&&H.region==='core'?'earth':(H.region==='exiles'?'stone':'paving');
 const pCol=H.wealth==='poor'&&H.region==='core'?P('earth'):(H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('paving'));
 const kCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
 box(pMk,0,0,0,aw,.08,ad,pCol);
 svNoWalk(()=>{
  for(const sx of[-1,1]){
   box('stone',sx*(aw*.5-.14),.08,0,.26,.22,ad-.2,kCol);
  }
  box('stone',0,.08,-ad*.5+.14,aw,.24,.26,kCol);
 });
}

/* Approach stair directly on the primary +z portal axis (Pitfall §31: never off-axis into a blind niche) */
function etModApproachStair(doorX,frontZ,y0,doorW,H){
 if(y0<=.16)return;
 if(H.region==='farport_low'){
  etWoodEntryStair(doorX,frontZ+.16,y0,Math.max(1.5,doorW+.45));
  return;
 }
 const run=Math.max(.62,(Math.ceil(y0/.19)-1)*.28);
 const col=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
 svStair(doorX,frontZ+run+.12,0,y0,PI,{style:'solid',w:Math.max(1.55,doorW+.55),run,mk:'stone',col});
}

/* Build window openings for a face of width L at storey s */
function etModFaceWindows(L,s,H,o){
 const opt=o||{};
 const F=H.frame;
 if(s===0&&F.blindGround)return[];
 const wk=H.slots.window;
 const maxW=Math.max(.55,L-1.15);
 if(wk==='plank_dark_shutters'){
  return[{x:0,w:Math.min(.82,maxW),h:1.05,y:.95,dark:true,head:'flat'}];
 }
 if(wk==='frontier_barred_lancets'){
  return[{x:0,w:Math.min(.78,maxW),h:1.38,y:1.05,steel:true,shut:false,head:'step'}];
 }
 if(wk==='farport_storm_shutters'){
  return[{x:0,w:Math.min(1.12,maxW),h:1.36,y:.95,shut:true,head:'step'}];
 }
 if(wk==='gothic_lancet_triplets'||wk==='alabaster_tracery_wheel'){
  return[{x:0,w:Math.min(1.25,maxW),h:1.58,y:.92,steel:true,shut:false,head:'step',lit:opt.lit}];
 }
 return[{x:0,w:Math.min(1.15,maxW),h:1.42,y:.95,shut:true,head:'step'}];
}

/* Decorative Gothic lancet / wheel oculus / storm-shutter trim over a face */
function etModFaceOverlay(L,y0,sh,s,H){
 const wk=H.slots.window;
 if(s===0&&H.frame.blindGround)return;
 svNoWalk(()=>{
  if(wk==='gothic_lancet_triplets'&&L>=3.4){
   const lt=H.region==='exiles'?'glass':(H.wealth==='rich'?'alabaster':'onyx');
   etLancets(0,y0+.72,ET_T*.5+.02,{
    n:3,
    w:Math.min(.52,(L-1.5)/3),
    gap:.16,
    h:Math.min(2.10,sh-.78),
    step:.22,
    light:lt,
    headMk:H.region==='exiles'?'stone':'lime',
    headCol:H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('limeShade')
   });
  }else if(wk==='alabaster_tracery_wheel'&&L>=3.6){
   if(s===H.frame.storeys-1&&H.frame.wheelOculus){
    const r=Math.min(.78,sh*.26);
    etOculus(0,y0+sh*.54,ET_T*.5+.04,r,{mk:'bronze',col:P('bronze'),lit:true});
    for(let k=0;k<6;k++){
     const a=k*PI/6;
     beam('bronze',[-Math.cos(a)*r*.84,y0+sh*.54-Math.sin(a)*r*.84,ET_T*.5+.06],[Math.cos(a)*r*.84,y0+sh*.54+Math.sin(a)*r*.84,ET_T*.5+.06],.032,P('bronze'));
    }
   }else{
    box('alabaster',0,y0+.76,ET_T*.5+.01,Math.min(2.2,L-1.4),sh-1.15,.04,etKeyCol('alabaster'));
    etTracery(0,y0+.76,ET_T*.5+.05,Math.min(2.2,L-1.4),sh-1.15,{head:'pointed',mw:.42,th:.52});
   }
  }
 });
}

/* Draw a regular or setback hexagonal building drum (used across single-hex & multi-hex frames) */
function etModDrawHexBody(spec,H,o){
 const opt=o||{};
 const cx=spec.cx||0,cz=spec.cz||0,R0=spec.R,storeys=spec.storeys||1,sh=spec.sh||3.1,y0=spec.y0;
 const isTimber=H.region==='farport_low';
 const doorW=opt.doorW||1.24,doorH=opt.doorH||2.34;
 const hasDoor=opt.hasDoor!==false;

 W(cx,0,cz,0,()=>{
  if(isTimber){
   etWoodHexCrib(R0,y0);
  }else{
   const plCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
   prism('stone',etHex(R0+.36),0,y0,plCol);
   prism('paving',etHex(R0-.10),y0-.03,y0+.03,P('paving'));
   svFloor(etHex(R0-.10),y0+.03);
  }

  for(let s=0;s<storeys;s++){
   const Rs=s===0?R0:(s===1&&spec.R1?spec.R1:(s>=2&&spec.R2?spec.R2:R0));
   const ap=Rs*ET_HEX_AP,fw=Rs,y=y0+s*sh;
   if(s>0&&!isTimber&&Rs<R0){
    const prevR=s===1?R0:(spec.R1||R0);
    svNoWalk(()=>prism('stone',etHex(prevR+.12),y-.18,y+.04,H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('stoneD')));
   }
   const mk=etModWallMk(H,s>0),col=etModWallCol(mk,H,s>0);
   const frCol=isTimber?P('timber'):new THREE.Color(col).multiplyScalar(.88);

   etHexFaces(ap,k=>{
    if(isTimber){
     const op=[];
     if(s===0&&k===1&&hasDoor)op.push({x:0,w:doorW,h:doorH,door:true});
     else op.push({x:0,w:Math.min(1.18,fw-1.1),h:1.30,y:.88});
     etModTimberWall(fw,y,sh,op,{col});
     return;
    }

    /* Qilou recessed sea-arcade on ground front face */
    if(s===0&&k===1&&opt.qilou&&hasDoor){
     svNoWalk(()=>{
      for(const sx of[-1,1]){
       box('stone',sx*(fw*.38),y,0,.44,sh,.46,H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('stoneD'));
       beam('stone',[sx*(fw*.38),y+sh-.65,0],[sx*.18,y+sh-.12,0],.22,H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('stoneD'));
      }
      box('stone',0,y+sh-.22,.06,fw+.16,.24,.48,H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('stoneD'));
     });
     W(0,0,-.58,0,()=>{
      etWall(fw-.4,y,sh,mk,col,[{x:0,w:doorW,h:doorH,door:true,mask:false,leaf:P('bronze')}],{frame:frCol,steps:false});
     });
     return;
    }

    const op=[];
    if(s===0&&k===1&&hasDoor){
     op.push({x:0,w:doorW,h:doorH,door:true,mask:false,leaf:H.wealth==='rich'?P('bronze'):P('timber')});
    }else if(!(opt.passThrough&&s===0&&(k===1||k===4))){
     const wins=etModFaceWindows(fw,s,H,{lit:k===1});
     for(let wi=0;wi<wins.length;wi++)op.push(wins[wi]);
    }else{
     op.push({x:0,w:doorW,h:doorH,y:0,gap:true});
     if(k===1)door(0,y,ET_T*.5,0,doorW,doorH);
    }

    const shutKey=H.region==='farport_upper'||H.region==='exiles'?'gunmetal':'shutter';
    etWall(fw,y,sh,mk,col,op,{frame:frCol,shutKey:'shutter',shutCol:P(shutKey),steps:false});
    if(!(s===0&&k===1&&hasDoor)&&!(opt.passThrough&&s===0&&(k===1||k===4))){
     etModFaceOverlay(fw,y,sh,s,H);
    }
   });

   etModHexButtresses(0,0,Rs,y,sh,H);
  }

  /* Internal multi-storey stair along back face 4 (-z) */
  if(storeys>1&&!opt.passThrough){
   const coreR=spec.R2||spec.R1||R0;
   const apIn=coreR*ET_HEX_AP,sw=.88,zo=-(apIn-.32),zi=zo+sw+.12,run=Math.max(1.6,coreR-.65);
   const ph=PI/6+4*PI/3;
   const fMk=isTimber?'planks':'timber',fCol=isTimber?P('timberL'):P('timber');
   W(0,0,0,Math.atan2(-Math.cos(ph),-Math.sin(ph)),()=>{
    for(let s=1;s<storeys;s++){
     const ya=y0+(s-1)*sh,yb=y0+s*sh;
     svStair(-run*.5,zo+sw*.5+.05,ya,yb,PI*.5,{w:sw,run,mk:'timber',col:P('timberL'),scol:P('timber'),rail:'left'});
     const fl=svClip(etHex(coreR-.20),[0,zi],[0,1]);
     prism(fMk,fl,yb-.18,yb,fCol);
     svFloor(fl,yb);
    }
   });
  }

  /* Projecting fluted Art-Deco gunmetal bay on deco_buttress_hex */
  if(opt.decoBay){
   const bf=opt.decoBay.face,ph=PI/6+bf*PI/3,ap0=R0*ET_HEX_AP;
   const bw=opt.decoBay.w,bp=opt.decoBay.proj,bh=storeys*sh+.35;
   W(ap0*Math.cos(ph),0,ap0*Math.sin(ph),PI*.5-ph,()=>{
    svNoWalk(()=>{
     box('stone',0,0,bp*.5,bw+.24,y0,bp+.24,H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD'));
     box('gunmetal',0,y0,bp*.5,bw,bh,bp,P('gunmetal'));
     for(const sx of[-1,1])etFlutes(sx*(bw*.5-.26)-.18,sx*(bw*.5-.26)+.18,y0,y0+bh,bp+.04,3,P('bronze'));
     for(let s=0;s<storeys;s++){
      svPane(0,y0+s*sh+.95,bp+.02,0,bw-.95,1.45,{kind:'lit',solid:true,t:.04});
      etTracery(0,y0+s*sh+.95,bp+.06,bw-.95,1.45,{head:'stepped',mw:.38,th:.48});
     }
     box('bronze',0,y0+bh,bp*.5,bw+.18,.18,bp+.18,P('bronze'));
    });
   });
  }
 });

 const topR=spec.R2||spec.R1||R0;
 const wallTopY=y0+storeys*sh;
 const rs=etModRoofSpec(H);
 let apexY=wallTopY+spec.roofH;

 W(cx,0,cz,0,()=>{
  if(spec.ogee||rs.ogee){
   /* Raised tambour ring so dome clears eave sightlines (Pitfall §8) */
   const tamH=1.15;
   svNoWalk(()=>{
    prism('stone',etHex(topR+.18),wallTopY-.06,wallTopY+tamH,H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('stoneD'));
    W(0,wallTopY+.14,0,0,()=>{
     etHexFaces((topR+.20)*ET_HEX_AP,()=>etMazeBand(0,0,0,topR*.84,.48,H.style.forbidGold?P('bronze'):P('gold')));
    });
   });
   apexY=etModOgee(topR+.52,wallTopY+tamH,spec.roofH,{mk:rs.mk,col:rs.col,seg:6,a0:0,finialMk:rs.finialMk,finial:1.85});
  }else if(spec.doubleEave||rs.doubleEave){
   etModDoubleHexHip(topR,wallTopY,spec.roofH,{
    mk:rs.mk,col:rs.col,ov:.58,flare:H.frame.flare,cap:rs.cap,under:rs.under,
    drumMk:H.region==='exiles'?'stone':'brick',
    drumCol:H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('brick'),
    forbidGold:H.style.forbidGold
   });
   apexY=wallTopY+spec.roofH;
  }else{
   etModFlaredHexHip(topR,wallTopY,spec.roofH,{
    mk:rs.mk,col:rs.col,ov:.52,flare:H.frame.flare,cap:rs.cap,under:rs.under
   });
   apexY=wallTopY+spec.roofH;
  }
 });

 if(hasDoor){
  const frontZ=cz+R0*ET_HEX_AP+(opt.qilou?-.52:.16);
  /* an ogee's tambour starts .06 under the wall's top; a qilou's door stands back under its arcade */
  const drop=(spec.ogee||rs.ogee)?.10:etModEaveDrop(spec.roofH,topR*ET_HEX_AP);
  etModPortalTrim(cx,y0+doorH,frontZ,doorW,H,opt.qilou?null:etModTrimRoom(wallTopY,y0+doorH,storeys,drop));
 }
 /* eaveK: the eave's drop per metre out from the wall (the hip's pitch; an ogee's tambour leaves the wall's top clear) */
 return{wallTopY,apexY,topR,frontZ:cz+R0*ET_HEX_AP,eaveK:(spec.ogee||rs.ogee)?0:spec.roofH/(topR*ET_HEX_AP)};
}

/* Spire / pennant mast extension so every building reaches a crisp vertical silhouette matched to its tier declaration */
function etModVerticalFinial(cx,apexY,cz,targetH,H){
 const rem=targetH-apexY;
 if(rem<=.25)return;
 const h=Math.min(rem-.22,3.4);
 if(h<=.20)return;
 W(cx,apexY-.08,cz,0,()=>{
  svNoWalk(()=>{
   if(H.region==='farport_low'){
    /* Pegged timber harbour signal mast & wind vane (100% timber/bronze/iron) */
    box('timber',0,0,0,.38,.28,.38,P('timber'));
    cyl('timber',0,.24,0,.07,h-.24,P('timber'),8);
    box('timber',.22,h-.32,0,.44,.16,.04,P('timberL'));
   }else if(H.style.forbidGold||H.region==='exiles'){
    box('bronze',0,0,0,.44,.22,.44,P('bronze'));
    cyl('verdigris',0,.22,0,.16,Math.min(.65,h*.32),P('verdigris'),8);
    cone('verdigris',0,.22+Math.min(.65,h*.32),0,.12,Math.max(.35,h-.22-Math.min(.65,h*.32)),P('verdigris'),6);
   }else{
    const mk=H.wealth==='rich'?'gold':'verdigris';
    const col=mk==='gold'?etKeyCol('gold'):P('verdigris');
    box('bronze',0,0,0,.44,.22,.44,P('bronze'));
    cone(mk,0,.22,0,.15,h-.22,col,6);
   }
  });
 });
}

function etModDraw(H){
 const F=H.frame,y0=F.plinth;
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 let furnCount=0;

 etModPlotApron(H);

 /* ---------------------------------------------------------------- A. STRETCHED LOZENGE-HEX (elongated_hex_row) */
 if(F.lozenge){
  const Lz=F.lozenge,pts=ETMOD.lozengeHexPoly(Lz.hw,Lz.fw,Lz.hd,0,0);
  W(Lz.cx,0,Lz.cz,0,()=>{
   const plCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
   prism('stone',ETMOD.lozengeHexPoly(Lz.hw+.32,Lz.fw+.32,Lz.hd+.32,0,0),0,y0,plCol);
   prism('paving',ETMOD.lozengeHexPoly(Lz.hw-.12,Lz.fw-.12,Lz.hd-.12,0,0),y0-.03,y0+.03,P('paving'));
   svFloor(ETMOD.lozengeHexPoly(Lz.hw-.12,Lz.fw-.12,Lz.hd-.12,0,0),y0+.03);

   for(let s=0;s<F.storeys;s++){
    const y=y0+s*F.sh,mk=etModWallMk(H,s>0),col=etModWallCol(mk,H,s>0),frCol=new THREE.Color(col).multiplyScalar(.88);
    for(let k=0;k<6;k++){
     const a=pts[k],b=pts[(k+1)%6],dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz)||1;
     const nx=dz/L,nz=-dx/L,mx=(a[0]+b[0])*.5,mz=(a[1]+b[1])*.5;
     const op=[];
     if(s===0&&k===1){
      op.push({x:0,w:F.door.w,h:F.door.h,door:true,mask:false,leaf:P('timber')});
     }else{
      const wins=etModFaceWindows(L,s,H,{});
      for(let wi=0;wi<wins.length;wi++)op.push(wins[wi]);
     }
     W(mx-nx*(ET_T*.5),0,mz-nz*(ET_T*.5),Math.atan2(nx,nz),()=>{
      etWall(L,y,F.sh,mk,col,op,{frame:frCol,steps:false});
     });
    }
    svNoWalk(()=>{
     for(let k=0;k<6;k++)box(mk,pts[k][0],y,pts[k][1],.34,F.sh,.34,frCol);
    });
   }

   if(F.storeys>1){
    const run=Math.max(1.6,Lz.fw-1.1),zo=-(Lz.hd-.34),zi=zo+.98;
    svStair(-run*.5,zo+.48,y0,y0+F.sh,PI*.5,{w:.85,run,mk:'timber',col:P('timberL'),scol:P('timber'),rail:'left'});
    const fl=svClip(ETMOD.lozengeHexPoly(Lz.hw-.18,Lz.fw-.18,Lz.hd-.18,0,0),[0,zi],[0,1]);
    prism('timber',fl,y0+F.sh-.18,y0+F.sh,P('timber'));
    svFloor(fl,y0+F.sh);
   }

   const rs=etModRoofSpec(H);
   const wy=y0+F.storeys*F.sh;
   etModLozengeHip(Lz.hw,Lz.fw,Lz.hd,wy,F.roofH,{mk:rs.mk,col:rs.col,ov:.46,flare:F.flare,cap:rs.cap,under:rs.under});
   etModCrest(0,wy+F.roofH,0,Lz.hd,H);
   etModVerticalFinial(0,wy+F.roofH,0,H.lot.h-.35,H);
  });

  etModPortalTrim(Lz.cx,y0+F.door.h,Lz.cz+Lz.hd+.16,F.door.w,H,
   etModTrimRoom(y0+F.storeys*F.sh,y0+F.door.h,F.storeys,etModEaveDrop(F.roofH,Lz.hd)));
  etModApproachStair(Lz.cx,Lz.cz+Lz.hd+.32,y0,F.door.w,H);
  const ctx={
   cx:Lz.cx,cz:Lz.cz,y0,sh:F.sh,wallH:F.storeys*F.sh,roofY:y0+F.storeys*F.sh,
   frontZ:Lz.cz+Lz.hd+.16,doorX:Lz.cx,doorW:F.door.w,doorH:F.door.h,
   sideX:F.chir*(Lz.fw*.5-.35),winX:F.chir*1.2,yardX:-F.chir*3.2,yardZ:Lz.cz+Lz.hd+.95,spanW:Lz.fw,eaveK:F.roofH/Lz.hd
  };
  etModCyberDress(ctx,H);
  etModSignage(ctx,H);
  etDrawGrafts(H,ctx);
  if(!svixOn)furnCount+=etModFurnishFallback(H);
  return{furnCount};
 }

 /* ---------------------------------------------------------------- B. CANAL-FRONTAGE & SPATIAL INFILL (15% rectilinear infill) */
 if(F.planGeom==='canal_infill'){
  const Rc=F.rect,W0=Rc.w,D0=Rc.d,isTimber=H.region==='farport_low';
  const wy=y0+F.storeys*F.sh;

  W(Rc.cx,0,Rc.cz,0,()=>{
   if(isTimber){
    etWoodCrib(W0,D0+.4,y0);
    for(let s=0;s<F.storeys;s++){
     const y=y0+s*F.sh;
     const fOps=s===0
      ?[{x:F.door.x,w:F.door.w,h:F.door.h,door:true},{x:-F.door.x*.9,w:1.55,h:2.15,y:.10,gap:true}]
      :[{x:-W0*.24,w:1.10,h:1.25,y:.88},{x:W0*.24,w:1.10,h:1.25,y:.88}];
     const bOps=[{x:0,w:1.10,h:1.20,y:.95}];
     const sOps=[{x:-D0*.22,w:1.10,h:1.20,y:.95},{x:D0*.22,w:1.10,h:1.20,y:.95}];
     W(0,0,D0*.5-ET_T*.5,0,()=>etModTimberWall(W0,y,F.sh,fOps,{}));
     W(0,0,-D0*.5+ET_T*.5,PI,()=>etModTimberWall(W0,y,F.sh,bOps,{}));
     W(W0*.5-ET_T*.5,0,0,PI*.5,()=>etModTimberWall(D0-2*ET_T,y,F.sh,sOps,{}));
     W(-W0*.5+ET_T*.5,0,0,-PI*.5,()=>etModTimberWall(D0-2*ET_T,y,F.sh,sOps,{}));
     svNoWalk(()=>{
      for(const sx of[-1,1])for(const sz of[-1,1]){
       box('timber',sx*(W0*.5-.14),y,sz*(D0*.5-.14),.30,F.sh,.30,P('timber'));
      }
     });
    }
    /* Sliding plank cargo shutter beside door on ground floor */
    svNoWalk(()=>{
     box('shutter',-F.door.x*.9+.85,y0+.08,D0*.5+.10,1.15,2.10,.07,P('shutterC'));
     etWoodCrown(-F.door.x*.9,y0+2.28,D0*.5+.08,1.75,2,P('timber'));
    });
    if(F.storeys>1){
     const SC=svStairCase({x0:-W0*.5+.34,x1:-W0*.5+1.36,z0:-D0*.5+.42,z1:D0*.5-.42},[y0,y0+F.sh],{w:.90,mk:'timber',col:P('timberL'),scol:P('timber'),rail:'right'});
     svWell('planks',0,y0+F.sh-.18,0,W0-.44,.18,D0-.44,P('timberL'),SC.wells[0]);
    }
    W(0,0,0,PI*.5,()=>etGable(D0,W0,wy,F.roofH,{mk:'planks',col:P('timberL'),ribs:.62,ribCol:P('timber'),ov:.44,gov:.32,wallMk:'planks',wallCol:P('timberL')}));
    svNoWalk(()=>etWoodCrown(0,wy+F.roofH,D0*.5+.12,1.95,3,P('timber')));
    etModCrest(0,wy+F.roofH,0,W0*.5,H);
    etModVerticalFinial(0,wy+F.roofH+.55,0,H.lot.h-.35,H);
   }else{
    const plCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
    box('stone',0,0,0,W0+.36,y0,D0+.36,plCol);
    box('paving',0,y0-.02,0,W0-.44,.05,D0-.44,P('paving'));
    for(let s=0;s<F.storeys;s++){
     const y=y0+s*F.sh,mk=etModWallMk(H,s>0),col=etModWallCol(mk,H,s>0),frCol=new THREE.Color(col).multiplyScalar(.88);
     const fOps=[];
     if(s===0){
      fOps.push({x:F.door.x,w:F.door.w,h:F.door.h,door:true,mask:false,leaf:H.wealth==='rich'?P('bronze'):P('timber')});
      const sideX=Math.abs(F.door.x)>.4?-F.door.x:W0*.28;
      if(Math.abs(sideX-F.door.x)>F.door.w*.5+.65){
       const w0=etModFaceWindows(W0*.42,0,H,{})[0];
       if(w0)fOps.push(Object.assign({},w0,{x:sideX}));
      }
     }else{
      for(const sx of[-1,1]){
       const w1=etModFaceWindows(W0*.44,s,H,{lit:true})[0];
       if(w1)fOps.push(Object.assign({},w1,{x:sx*W0*.24}));
      }
     }
     const bOps=etModFaceWindows(W0*.5,s,H,{});
     const sOps=[];
     for(const sz of[-1,1]){
      const ws=etModFaceWindows(D0*.42,s,H,{})[0];
      if(ws)sOps.push(Object.assign({},ws,{x:sz*D0*.24}));
     }
     etWalls(W0,D0,y,F.sh,mk,col,{front:fOps,back:bOps,left:sOps,right:sOps},{frame:frCol,steps:false});
     /* Stepped Grundtvig brick/stone facade pier mullions on canal frontage */
     svNoWalk(()=>{
      const pMk=H.region==='exiles'?'stone':(H.wealth==='rich'?'brick':'lime');
      const pCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):(pMk==='brick'?new THREE.Color(P('brick')).multiplyScalar(.86):P('limeShade'));
      for(const sx of[-1,1]){
       box(pMk,sx*(W0*.5-.18),y,D0*.5+.08,.34,F.sh,.22,pCol);
       box(pMk,sx*(W0*.5-.18),y,-D0*.5-.08,.34,F.sh,.22,pCol);
      }
      if(F.qilou&&s===0){
       box(pMk,0,y+F.sh-.22,D0*.5+.26,W0+.24,.22,.46,pCol);
       for(const sx of[-1,1])box('stone',sx*(W0*.5-.20),0,D0*.5+.36,.34,y+F.sh-.22,.34,plCol);
      }
     });
     if(s>0&&(H.slots.window==='gothic_lancet_triplets'||H.slots.window==='alabaster_tracery_wheel')){
      W(0,0,D0*.5,0,()=>etModFaceOverlay(W0-.8,y,F.sh,s,H));
     }
    }

    let roofWell=null;
    if(F.storeys>1){
     const ys=[];
     for(let s=0;s<F.storeys;s++)ys.push(y0+s*F.sh);
     if(H.slots['F.roof']==='canal_deco_parapet')ys.push(wy+.20);
     const stRect={x0:-W0*.5+.32,x1:-W0*.5+1.36,z0:Math.max(-D0*.5+.36,D0*.5-4.6),z1:D0*.5-.36};
     const SC=svStairCase(stRect,ys,{w:.92,mk:'timber',col:P('timberL'),scol:P('timber'),rail:'right'});
     /* Sloped timber stair carriage under each flight for structural backing */
     const sxm=(stRect.x0+stRect.x1)*.5;
     svNoWalk(()=>{
      for(let s=0;s+1<ys.length;s++){
       beam('timber',[sxm,ys[s]+.04,stRect.z0+.06],[sxm,ys[s+1]-.10,stRect.z1-.06],.86,P('timber'),false,0,.10);
      }
     });
     for(let s=1;s<F.storeys;s++){
      svWell('timber',0,y0+s*F.sh-.18,0,W0-.56,.18,D0-.56,P('timber'),SC.wells[s-1]);
     }
     if(H.slots['F.roof']==='canal_deco_parapet')roofWell=SC.wells[F.storeys-1];
    }

    const rs=etModRoofSpec(H);
    if(H.slots['F.roof']==='canal_deco_parapet'){
     const upMk=etModWallMk(H,true),upCol=etModWallCol(upMk,H,true);
     svWell(upMk,0,wy,0,W0,.20,D0,P('limeShade'),roofWell);
     etParapet(W0,D0,wy+.20,.75,{crown:true,crownX:F.door.x,crownW:Math.min(2.6,W0*.55),steps:3,col:upCol,cope:P('limeShade')});
     etOculus(F.door.x,wy+1.15,D0*.5+.02,.36,{mk:H.region==='exiles'?'stone':'lime',col:H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('limeShade'),lit:true});
     etModVerticalFinial(0,wy+1.85,0,H.lot.h-.35,H);
    }else{
     if(F.doubleEave){
      /* Lower canal eave hood + upper flared hip */
      svNoWalk(()=>box(rs.mk,0,wy-.12,0,W0+.85,.18,D0+.85,rs.cap));
     }
     etHip(W0,D0,wy,F.roofH,{mk:rs.mk,col:rs.col,ov:.56,flare:F.flare,under:rs.under,cap:rs.cap});
     etModCrest(0,wy+F.roofH,0,W0*.5,H);
     etModVerticalFinial(0,wy+F.roofH+.45,0,H.lot.h-.35,H);
    }
   }

   /* Canal-side quay court wall & mooring ring beside the narrow infill building */
   if(!isTimber){
    const sideX=F.chir*(W0*.5+Math.max(1.2,(H.lot.w-W0)*.24));
    svNoWalk(()=>{
     if(H.wealth!=='poor'){
      W(sideX,0,D0*.22,0,()=>etBlockScreen(Math.min(2.8,(H.lot.w-W0)*.38),1.85,.08,0,{s:.4,col:H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('block')}));
     }
     cyl(H.region==='exiles'?'iron':'bronze',sideX,.08,D0*.5-.35,.15,.52,H.region==='exiles'?P('iron'):P('bronze'),8);
     ring('iron',sideX,.36,D0*.5-.18,.11,.022,P('iron'),0,0);
    });
   }
  });

  const frontZ=Rc.cz+D0*.5+.16;
  /* a deco parapet has no eave (the wall's top is the limit); a hip's eave drops with its pitch over the half-depth */
  const drop=H.slots['F.roof']==='canal_deco_parapet'?.05:etModEaveDrop(F.roofH,D0*.5);
  etModPortalTrim(Rc.cx+F.door.x,y0+F.door.h,frontZ,F.door.w,H,etModTrimRoom(y0+F.storeys*F.sh,y0+F.door.h,F.storeys,drop));
  etModApproachStair(Rc.cx+F.door.x,Rc.cz+D0*.5+.18,y0,F.door.w,H);
  const ctx={
   cx:Rc.cx,cz:Rc.cz,y0,sh:F.sh,wallH:F.storeys*F.sh,roofY:wy,
   frontZ,doorX:Rc.cx+F.door.x,doorW:F.door.w,doorH:F.door.h,
   sideX:Rc.cx+F.chir*(W0*.5-.42),winX:Rc.cx-F.door.x*.6,
   yardX:Rc.cx+F.chir*(W0*.5+1.35),yardZ:Rc.cz+D0*.32,spanW:W0,eaveK:H.slots['F.roof']==='canal_deco_parapet'?0:F.roofH/(D0*.5)
  };
  etModCyberDress(ctx,H);
  etModSignage(ctx,H);
  etDrawGrafts(H,ctx);
  if(!svixOn)furnCount+=etModFurnishFallback(H);
  return{furnCount};
 }

 /* ---------------------------------------------------------------- C. TWIN-HEX SIHEYUAN (linked gate-hex + court + 2 st main hex) */
 if(F.kind==='twin_hex_siheyuan'){
  const Hx=F.hex,GH=F.gateHex;
  const mainRes=etModDrawHexBody({
   cx:Hx.cx,cz:Hx.cz,R:Hx.R,storeys:2,sh:F.sh,y0,roofH:F.roofH
  },H,{doorW:F.hallDoor.w,doorH:F.hallDoor.h,hasDoor:true});

  /* Front pass-through gate-hex pavilion */
  etModDrawHexBody({
   cx:GH.cx,cz:GH.cz,R:GH.R,storeys:1,sh:GH.h,y0:.28,roofH:1.85
  },H,{doorW:F.door.w,doorH:F.door.h,hasDoor:true,passThrough:true});

  /* Pierced Wright pattern-block courtyard screen walls linking gate-hex to rear main hex + courtyard basin */
  const cw=F.court.w;
  svNoWalk(()=>{
   const sCol=H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('block');
   for(const sx of[-1,1]){
    W(sx*(cw*.34),0,GH.cz,0,()=>etBlockScreen(cw*.28,2.20,.08,0,{s:.4,col:sCol}));
    W(sx*(cw*.48),0,(Hx.cz+GH.cz)*.5,PI*.5,()=>etBlockScreen(Math.abs(GH.cz-Hx.cz),2.20,.08,0,{s:.4,col:sCol}));
   }
   etBasin(F.chir*2.15,.08,(Hx.cz+GH.cz)*.5+.35,1.85,1.85,.42,H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD'));
  });

  etModCrest(Hx.cx,mainRes.apexY,Hx.cz,Hx.R,H);
  etModVerticalFinial(Hx.cx,mainRes.apexY+.45,Hx.cz,H.lot.h-.35,H);
  etModApproachStair(GH.cx,GH.cz+GH.ap+.32,.28,F.door.w,H);

  const ctx={
   cx:Hx.cx,cz:Hx.cz,y0,sh:F.sh,wallH:2*F.sh,roofY:mainRes.wallTopY,
   frontZ:GH.cz+GH.ap+.16,doorX:GH.cx,doorW:F.door.w,doorH:F.door.h,
   sideX:F.chir*(GH.R*.72),winX:F.chir*1.8,yardX:-F.chir*2.4,yardZ:GH.cz+GH.ap+.65,spanW:GH.R,eaveK:mainRes.eaveK
  };
  etModCyberDress(ctx,H);
  etModSignage(ctx,H);
  etDrawGrafts(H,ctx);
  if(!svixOn)furnCount+=etModFurnishFallback(H);
  return{furnCount};
 }

 /* ---------------------------------------------------------------- D. TRI-HEX MANDARIN VILLA (3-hex Forbidden-Court compound) */
 if(F.kind==='tri_hex_mandarin_villa'){
  const Hx=F.hex,WL=F.wingL,WR=F.wingR;
  const mainRes=etModDrawHexBody({
   cx:Hx.cx,cz:Hx.cz,R:Hx.R,storeys:2,sh:F.sh,y0,roofH:F.roofH,doubleEave:true
  },H,{doorW:F.door.w,doorH:F.door.h,hasDoor:true});

  etModDrawHexBody({
   cx:WL.cx,cz:WL.cz,R:WL.R,storeys:1,sh:WL.h,y0,roofH:2.25
  },H,{doorW:1.18,doorH:2.25,hasDoor:true});

  etModDrawHexBody({
   cx:WR.cx,cz:WR.cz,R:WR.R,storeys:1,sh:WR.h,y0,roofH:2.25
  },H,{doorW:1.18,doorH:2.25,hasDoor:true});

  /* Reflecting forecourt basin + covered ancestor gallery (or Exile sea-chart bollard court — 0 heads in Exiles!) */
  svNoWalk(()=>{
   const sd=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
   etBasin(0,.08,3.85,4.6,2.6,.44,sd);
   /* Covered colonnade linking wings to central hex */
   for(const sx of[-1,1]){
    const midX=sx*(Hx.R+WL.R)*.52,midZ=(Hx.cz+WL.cz)*.5;
    box('stone',midX,0,midZ,2.2,y0,1.8,sd);
    for(const pz of[-.65,.65])box('bronze',midX,y0,midZ+pz,.22,2.65,.22,P('bronze'));
    box('stone',midX,y0+2.65,midZ,2.4,.22,2.0,sd);
   }
   if(H.region!=='exiles'){
    /* 3 ancestor heads on garden plinths, 1 veiled for a Withdrawn kinsman (strictly closed/veiled eyes) */
    const metals=[H.style.forbidGold?'bronze':'gold','silver','bronze'];
    for(let i=0;i<3;i++){
     etHead(-1.6+i*1.6,.08,5.85,.62,{metal:metals[i],plinth:.78,eyes:'closed',veiled:i===1});
    }
   }
  });

  etModCrest(Hx.cx,mainRes.apexY,Hx.cz,Hx.R,H);
  etModVerticalFinial(Hx.cx,mainRes.apexY+.55,Hx.cz,H.lot.h-.35,H);
  etModApproachStair(Hx.cx,Hx.cz+Hx.ap+.36,y0,F.door.w,H);

  const ctx={
   cx:Hx.cx,cz:Hx.cz,y0,sh:F.sh,wallH:2*F.sh,roofY:mainRes.wallTopY,
   frontZ:Hx.cz+Hx.ap+.16,doorX:Hx.cx,doorW:F.door.w,doorH:F.door.h,
   sideX:F.chir*(Hx.R*.78),winX:WL.cx,yardX:F.chir*3.8,yardZ:5.6,spanW:Hx.R,eaveK:mainRes.eaveK
  };
  etModCyberDress(ctx,H);
  etModSignage(ctx,H);
  etDrawGrafts(H,ctx);
  if(!svixOn)furnCount+=etModFurnishFallback(H);
  return{furnCount};
 }

 /* ---------------------------------------------------------------- E. SINGLE & SETBACK HEXAGONAL HALLS / BASTIONS / TOWERS */
 const Hx=F.hex;
 const res=etModDrawHexBody({
  cx:Hx.cx,cz:Hx.cz,R:Hx.R,R1:Hx.R1,R2:Hx.R2,
  storeys:F.storeys,sh:F.sh,y0,roofH:F.roofH,
  doubleEave:F.doubleEave,ogee:F.ogee
 },H,{
  doorW:F.door.w,doorH:F.door.h,hasDoor:true,
  qilou:F.qilou,decoBay:F.decoBay
 });

 if(F.pool){
  /* Causeway bridge across water basin to sanctuary portal */
  const sd=H.region==='exiles'?new THREE.Color(ETMOD_COL.scoria):P('stoneD');
  const poolFront=(H.lot.d-.55)*.5;
  const cZ0=Hx.cz+Hx.ap+.28,cZ1=poolFront-1.65,cD=Math.max(1.2,cZ1-cZ0);
  box('stone',0,0,(cZ0+cZ1)*.5,2.45,y0,cD,sd);
  etModApproachStair(0,cZ1,y0,F.door.w,H);
 }else{
  etModApproachStair(Hx.cx,Hx.cz+Hx.ap+.36,y0,F.door.w,H);
 }

 if(!F.ogee){
  etModCrest(Hx.cx,res.apexY,Hx.cz,res.topR,H);
 }
 etModVerticalFinial(Hx.cx,res.apexY+(H.slots.crest==='alabaster_hex_lantern'?1.75:.45),Hx.cz,H.lot.h-.35,H);

 const ctx={
  cx:Hx.cx,cz:Hx.cz,y0,sh:F.sh,wallH:F.storeys*F.sh,roofY:res.wallTopY,
  frontZ:Hx.cz+Hx.ap+.16,doorX:Hx.cx,doorW:F.door.w,doorH:F.door.h,
  sideX:F.chir*(Hx.R*.52),winX:F.chir*(Hx.R*.42),
  yardX:-F.chir*(Hx.R*.85),yardZ:Hx.cz+Hx.ap+1.15,spanW:Hx.R,eaveK:res.eaveK
 };
 etModCyberDress(ctx,H);
 etModSignage(ctx,H);
 etDrawGrafts(H,ctx);
 if(!svixOn)furnCount+=etModFurnishFallback(H);
 return{furnCount};
}

function etModMakeDef(key,name,seedNum,defaultWealth,defaultRegion,w,d,h,styleTag,defaultDetailMix){
 defBuilding({
  key,
  name,
  seed:seedNum,
  variants:6,
  cls:'building',
  cut:true,
  w,
  d,
  h,
  budget:145000,
  tags:{types:[defaultWealth==='poor'?'dwelling-single':'dwelling-multi'],wealth:defaultWealth,style:styleTag},
  note:'Modular Eternian '+defaultWealth+' building ('+defaultRegion+'): ETMOD KMODHOUSE record engine, 85/15 hexagonal & canal-infill plans, hollow KratorInteriors rooms, and strict regional orthodoxy.',
  build(o){
   const opt=o||{};
   const v=opt.v|0;
   const wealth=opt.wealth||(defaultRegion==='farport_low'?(v%2===0?'poor':'middle'):defaultWealth);
   const region=opt.region||defaultRegion;
   const rIdx=ETMOD.REGIONS.indexOf(ETMOD.normRegion(region))+1;
   const hSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,rIdx,v):KRAND.hash(seedNum,rIdx,v));
   const id=opt.id!=null?opt.id:(key+'#'+v);
   const dm=opt.detailMix!==undefined?opt.detailMix:(defaultDetailMix||null);
   const H=opt.house||ETMOD.house({
    wealth,
    region,
    frame:opt.frame,
    seed:hSeed,
    id,
    world:opt.world,
    detailMix:dm
   });
   if(typeof CURREC!=='undefined'&&CURREC){
    CURREC.ix=H.interior;
    CURREC.etmod=H;
   }
   etModDraw(H);
  }
 });
}

if(typeof defBuilding==='function'){
 const etFrontierMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.veil_quarantine_frontier)
  ?KMODHOUSE.PRESET_POLICIES.veil_quarantine_frontier.detailMix:null;
 const etFarportMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.farport_upper)
  ?KMODHOUSE.PRESET_POLICIES.farport_upper.detailMix:null;
 const etExileMix=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES&&KMODHOUSE.PRESET_POLICIES.eternian_exiles)
  ?KMODHOUSE.PRESET_POLICIES.eternian_exiles.detailMix:null;

 etModMakeDef('et_mod_poor','Modular Eternal State poor dwelling',7021,'poor','core',10.4,10.8,8.2,ET_STYLES.poor,null);
 etModMakeDef('et_mod_common','Modular Eternal State common house',7022,'middle','core',14.2,15.6,13.4,ET_STYLES.common,null);
 etModMakeDef('et_mod_ministry','Modular Eternal State ministry and court villa',7023,'rich','core',22.4,19.6,19.2,ET_STYLES.ministry,null);
 etModMakeDef('et_mod_farport_upper','Modular Upper Farport storm-plateau house',7024,'middle','farport_upper',14.2,15.6,13.4,ET_STYLES.common,etFarportMix);
 etModMakeDef('et_mod_farport_low','Modular Lower Farport knockdown pile-crib house',7025,'middle','farport_low',11.6,12.2,10.6,ET_STYLES.common,null);
 etModMakeDef('et_mod_frontier','Modular Yusar quarantine frontier bastion',7026,'middle','yusar_border',14.2,15.6,13.4,ET_STYLES.common,etFrontierMix);
 etModMakeDef('et_mod_exile_poor','Modular Unpainted Exile poor cottage',7027,'poor','exiles',10.4,10.8,8.2,ET_STYLES.poor,null);
 etModMakeDef('et_mod_exile_common','Modular Unpainted Exile common house',7028,'middle','exiles',14.2,15.6,13.4,ET_STYLES.common,etExileMix);
 etModMakeDef('et_mod_exile_rich','Modular Unpainted Exile syndicate villa',7029,'rich','exiles',22.4,19.6,19.2,ET_STYLES.ministry,etExileMix);
}

if(typeof module!=='undefined'){
 module.exports={etModDraw,etModMakeDef,etModFurnishFallback};
}
