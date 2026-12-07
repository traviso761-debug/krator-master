/* ================================================================= TALIA: Modular Houses — Frame Builder & VERN.defs (88r)
   [draw]. Turns a TALMOD record (88p) into a hollow Talia house with operable arched doors, real glass, classical/Byzantine/
   Indo-Baroque massing, and cross-kit detail grafts (izGraftDraw). Exposes tal_mod_poor, tal_mod_middle, tal_mod_rich (nv: 8).
   Seed block: 39401..39439 (collision-free across Iziz, Vernacular & Talia). */

let talmFitReady=false;
function talmEnsureFit(){
 if(talmFitReady||typeof KratorInteriors==='undefined')return;
 talmFitReady=true;
 TALMOD.setFit(it=>{
  try{
   return KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'})
    .buildings.every(B=>!((B.report||{}).warnings||[]).length&&!((B.report||{}).unreached||[]).length);
  }catch(e){return false;}
 });
}

function talmCols(H){
 const rich=H.wealth==='rich',S=H.style;
 const white=vC(vPick(TAPAL.white)),orange=vC(vPick(TAPAL.orange)),stone=vC(vPick(TAPAL.stone));
 const walnut=vC(vPick(TAPAL.walnut)),iron=vC(vPick(TAPAL.iron)),tile=vC(vPick(TAPAL.tile));
 const burnt=vC(vPick(TAPAL.burnt)),ochre=vC(vPick(TAPAL.ochre));
 const marble=rich?vC(vPick(TAPAL.marble)):white;
 const gilt=rich?vC(vPick(TAPAL.gilt)):null;
 const wall=S.wall==='burnt'?burnt:S.wall==='ochre'?ochre:S.wall==='orange'?orange:S.wall==='marble'?marble:
  S.wall==='cream'?vC(TAPAL.white[3]):white;
 const band=S.wall==='burnt'||S.wall==='orange'?white:orange;
 const sill=rich?marble:white;
 return{wall,white,orange,stone,walnut,iron,tile,burnt,ochre,marble,gilt,band,sill};
}

function talmRoofAndTops(H,col,topY,rx,rz,rw,rd,gctx){
 const S=H.style,F=H.frame,rfId=H.slots['F.roof'],rich=H.wealth==='rich';
 let crownBase=topY;
 if(rfId==='roof_terrace_parapet'){
  tanParapetWall(rx,topY,rz,rw,rd,0,col.wall,.62,col.orange);
 }else if(rfId==='roof_plaster_bal'){
  vB('vPlaster',rx,topY,rz,rw+.2,.18,rd+.2,0,col.orange);
  tanParapet(rx,topY+.18,rz,rw-.24,rd-.24,0,col.white,.92,{plain:true});
  crownBase=topY+.18;
 }else if(rfId==='roof_byz_dome'){
  vB('vPlaster',rx,topY,rz,rw+.2,.2,rd+.2,0,col.orange);
  tanParapetWall(rx,topY+.2,rz,rw,rd,0,col.white,.55,col.orange);
  const dr=Math.min(2.1,Math.min(rw,rd)*.26),dh=dr*.85;
  const yt=tanDrum(rx,topY+.2,rz-.4,dr,dh,8,col.white,{fill:'G',band:col.orange,round:true});
  tanDome(rx,yt,rz-.4,dr+.1,{kind:'egg',item:'taEggT',c:col.tile,ribs:8,ribItem:'taRib',ribC:col.white});
  crownBase=topY+.2;
 }else if(rfId==='roof_orange_hip'){
  vB('vPlaster',rx,topY,rz,rw+.28,.24,rd+.28,0,col.white);
  vnHipRoof('taHipTile',rx,topY+.24,rz,rw,rd,2.25,0,col.tile,.38);
  vnChimney(rx+rw*.26,topY+1.7,rz-rd*.22,1.35,.2,false);
  crownBase=topY+.24;
 }else if(rfId==='roof_marble_bal'){
  crownBase=tanEntablature(rx,topY,rz,rw,rd,0,col.white,col.gilt,{});
  tanParapet(rx,crownBase,rz,rw+.45,rd+.45,0,col.marble,.98,{ball:col.gilt,gilt:col.gilt});
  vB('vPlaster',rx,crownBase,rz,rw-.3,.24,rd-.3,0,col.orange);
  crownBase+=.24;
 }else if(rfId==='roof_stepped_crown'){
  vB('vPlaster',rx,topY,rz,rw+.2,.22,rd+.2,0,col.orange);
  tanParapet(rx,topY+.22,rz,rw-.2,rd-.2,0,col.marble,.88,{ball:col.gilt,gilt:col.gilt});
  for(const[sw,sh]of[[Math.min(rw-.8,8.8),.85],[Math.min(rw-3.2,5.2),1.65]]){
   vB('vPlaster',rx,topY+.22,rz+rd/2-.42,sw,sh,.72,0,col.white);
  }
  tanDrumDome(rx,topY+1.87,rz-.3,Math.min(1.85,Math.min(rw,rd)*.21),{
   drumH:1.35,n:6,kind:'egg',domeC:col.tile,ribs:8,gilt:col.gilt,lit:true,band:col.white
  });
  crownBase=topY+.22;
 }
 gctx.roof={x:rx,y:crownBase,z:rz,w:rw,d:rd,ry:0};

 /* Rooftop tops */
 const tops=Object.keys(H.slots).filter(k=>k.startsWith('top.')).sort().map(k=>H.slots[k]);
 for(const tid of tops){
  if(tid==='top_pots_vine'){
   tanPot(rx+rw*.32,crownBase,rz+rd*.26,.31,col.tile);
   tanPot(rx-rw*.30,crownBase,rz-rd*.24,.28,col.tile);
   tanTrail(rx+rw*.24,topY+.45,rz+rd/2+.02,0,1.6,2);
  }else if(tid==='top_plain_kiosk'&&rfId!=='roof_orange_hip'){
   talmPlainKiosk(rx-rw*.24,crownBase,rz-rd*.18,1.15,2.15,6,col.white,col.tile);
  }else if(tid==='top_corner_turret'&&F.kind==='orange_quarter_tenement'){
   const tx=rx-rw/2+.22,tz=rz+rd/2-.22,ty=F.plinth+F.hs[0];
   kput('taEchinusP',[tx,ty-.8,tz],null,[1.15,.8,1.15],col.wall);
   vPst('vPostS',tx,ty,tz,1.15,topY+.5-ty,col.wall);
   kput('taRing',[tx,topY+.5,tz],null,[1.25,1.25,1.1],col.white);
   kput('taCone',[tx,topY+.5,tz],null,[1.4,2.3,1.4],col.tile);
  }else if(tid==='top_scroll_gable'&&rich){
   tanScrollGable(rx,crownBase-.18,rz+rd/2+.35,0,Math.min(5.2,rw*.42),1.75,col.white,.14,col.gilt);
  }else if(tid==='top_drum_dome_gilt'&&rich&&rfId!=='roof_stepped_crown'){
   tanDrumDome(rx,crownBase,rz-.45,Math.min(2.35,Math.min(rw,rd)*.24),{
    drumH:2.0,n:8,domeC:col.tile,ribs:12,gilt:col.gilt,lit:true,band:col.white,pil:true,pilC:col.white,kind:'melon'
   });
  }else if(tid==='top_chhatri_pair'&&rich){
   for(const sx of[-1,1]){
    tanKiosk(rx+sx*(rw/2-1.45),crownBase,rz-rd/2+1.55,.92,1.85,6,col.white,{
     order:S.orders==='none'?'corinthian':S.orders,capC:col.gilt,domeC:col.tile,ribC:col.gilt,ribItem:'taRibGi',finial:col.gilt,fr:.06
    });
   }
  }else if(tid==='top_cobalt_lantern'&&rich){
   const lr=Math.min(1.55,Math.min(rw,rd)*.19),ly=crownBase;
   vPst('taDrumM',rx,ly,rz+.35,lr,1.65,col.marble);
   for(let k=0;k<4;k++){
    const a=k*Math.PI/2;
    tanOculus(rx+Math.sin(a)*lr,ly+.85,rz+.35+Math.cos(a)*lr,a,.38,'C',col.gilt,true);
   }
   tanDome(rx,ly+1.65,rz+.35,lr+.08,{kind:'melon',item:'taDomeCu',ribs:8,ribItem:'taRibGi',ribC:col.gilt,finial:col.gilt,fr:.07});
  }
 }
}

function talModDraw(H){
 reseed(39401+(H.seed%9973));
 const F=H.frame,S=H.style,col=talmCols(H),rich=H.wealth==='rich';
 const C=VERN.cur,snap0=C&&C.hollow?KIT.order.filter(n=>KIT.defs[n].geo===VBOX).map(n=>[n,KIT.items[n].length]):null;
 if(C&&C.hollow&&H.interior)C.ixItem=H.interior;

 const hSum=F.plinth+F.hs.reduce((a,b)=>a+b,0);
 const regZ=F.kind==='peristyle_courtyard'?0:F.cz;
 const regR=F.kind==='peristyle_courtyard'?Math.max(H.lot.w,H.lot.d)*.48:Math.max(F.W,F.D)*.58+2.2;
 vnReg('Talia modular house ('+H.wealth+', '+F.kind+')',F.cx,regZ,regR,hSum+5.5,{
  style:F.kind==='orange_quarter_tenement'?'orange':F.kind==='byzantine_dome_house'?'byzantine':
   F.kind==='jharokha_chhatri_villa'?'indic':rich?'baroque':'whitewash'
 });

 const gctx={door:null,wins:[],roof:null,yard:{x:F.cx-F.W/2+.6,y:0,z:F.cz+F.D/2+.9,ry:0}};
 const dw=H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]?H.interior.bodies[0].doors[0].w:1.0;

 /* ---- Stepped poor whitewash cubes & hill terrace stacks ---- */
 if(F.kind==='cycladic_cubes'||F.kind==='hill_terrace_stack'){
  const zf=F.cz+F.D/2,U=F.upper,uzf=U.cz+U.D/2,y1=F.plinth+F.hs[0];
  vB('vStone',F.cx,-.1,F.cz,F.W+.32,F.plinth+.1,F.D+.32,0,col.stone);
  tanRoundBox(F.cx,F.plinth,F.cz,F.W,F.hs[0],F.D,0,col.wall,.32);
  tanParapetWall(F.cx,y1,F.cz,F.W,F.D,0,col.wall,.55,col.orange);

  if(F.kind==='hill_terrace_stack'){
   vB('vStone',U.cx,-.1,U.cz,U.W+.3,y1+.1,U.D+.3,0,col.stone);
  }
  tanRoundBox(U.cx,y1,U.cz,U.W,U.h,U.D,0,col.white,.28);

  /* Ground slots */
  for(let b=0;b<F.bays;b++){
   const bx=F.cx-F.W/2+F.bayW*(b+.5),pid=H.slots['F.0.'+b];
   const fn=TALMOD_DRAW[pid];
   if(fn)fn({x:bx,y:F.plinth,z:zf,ry:0,bw:F.bayW,h:F.hs[0],s:0,b,top:false,face:'F',dw,col,H,gctx});
  }
  /* Upper terrace door + arched window */
  const uDoorX=H.interior.bodies[1].doors[0].at[0];
  tanArch(uDoorX,y1,uzf,0,.9,2.05,{kind:'round',door:true,band:col.orange,bw:.11,leafC:col.walnut});
  const uWinX=uDoorX>U.cx?U.cx-U.W*.26:U.cx+U.W*.26;
  tanArch(uWinX,y1+.82,uzf,0,.85,1.45,{kind:'round',fill:'G',band:col.orange,bw:.10,sill:col.white});

  /* Side windows on ground cube (opposite stair flank) */
  const freeSide=-F.stairSide;
  tanArch(F.cx+freeSide*F.W/2,F.plinth+.88,F.cz,freeSide*Math.PI/2,.85,1.45,{kind:'round',fill:'G',band:col.orange,bw:.10});
  tanArch(F.cx,F.plinth+.88,F.cz-F.D/2,Math.PI,.9,1.45,{kind:'round',fill:'G',band:col.orange,bw:.10});

  /* Outside whitewashed wall stair with Iziz-orange treads */
  tanWallStair(F.cx+F.stairSide*F.W/2,0,zf-.4,F.stairSide>0?Math.PI/2:-Math.PI/2,F.stairSide,y1,10,.88,col.white,col.orange);
  vnPaving(F.cx,.04,zf+1.2,F.W+1.2,1.8,0,col.stone,6);
  talmRoofAndTops(H,col,y1+U.h,U.cx,U.cz,U.W,U.D,gctx);
 }else{
  /* ---- Multi-storey stacked body frames ---- */
  const zf=F.cz+F.D/2;
  /* Plinth / podium */
  if(F.kind==='baroque_palazzo'){
   vB('taMarble',F.cx,0,F.cz,F.W+1.4,F.plinth,F.D+1.4,0,col.marble);
   vB('taMarble',F.cx,F.plinth,F.cz,F.W+1.6,.12,F.D+1.6,0,col.white);
   tanImperialStair(F.cx,0,zf+.7,0,3.2,F.plinth,col.marble,col.orange,{gilt:col.gilt});
   for(const sx of[-1,1]){
    tanBalustrade(F.cx+sx*(F.W/2+.7),F.plinth+.12,F.cz,sx*Math.PI/2,F.D+1.4,col.marble,.95,{ball:col.gilt,gilt:col.gilt});
   }
   for(const sx of[-1,1])vnLampPost(F.cx+sx*2.8,0,zf+F.stairOut+.9,3.0);
   gctx.yard={x:F.cx-F.W/2+.8,y:0,z:zf+F.stairOut+.6,ry:0};
  }else if(F.kind==='peristyle_courtyard'){
   const cw=F.courtW,cd=F.courtD,czC=zf+cd/2,zGate=zf+cd;
   vB('taMarble',F.cx,-.1,F.cz,F.W+.8,F.plinth+.1,F.D+.8,0,col.marble);
   vnStairs(F.cx,0,zf+.55,0,3.4,F.plinth,3,'taMarble',col.marble);
   /* Peristyle enclosure walls, gilt cusped portal & colonnaded court gallery */
   vB('taMarble',0,0,czC,cw-.4,.12,cd-.2,0,col.marble);
   for(const sx of[-1,1]){
    vB('vPlaster',sx*(cw/2-.2),0,czC,.38,2.55,cd,0,col.white);
    vB('vPlaster',sx*(cw/2-.2),2.55,czC,.52,.14,cd+.16,0,col.orange);
    vB('vPlaster',sx*(cw/4+1.3),0,zGate-.2,cw/2-2.6,2.55,.38,0,col.white);
    vB('vPlaster',sx*(cw/4+1.3),2.55,zGate-.2,cw/2-2.5,.14,.52,0,col.orange);
    /* Cobalt stained oculi set into front courtyard screen walls */
    tanOculus(sx*(cw/4+1.4),1.45,zGate,0,.42,'C',col.gilt,true);
   }
   vB('vPlaster',0,0,zGate-.24,5.2,3.65,.54,0,col.white);
   tanArch(0,0,zGate+.04,0,2.4,3.05,{kind:'cusp',fill:'G',gate:true,door:true,band:col.orange,bw:.15,gilt:true,lobes:5,key:col.gilt});
   tanFinial(0,3.65,zGate-.24,.12,col.gilt);
   tanCourtGallery(0,.12,czC,cw-.8,cd-.8,3.2,1.55,col.white,col.orange,{
    order:S.orders==='none'?'ionic':S.orders,cc:col.marble,capC:col.gilt,fill:'G',gate:1.6
   });
   tanMosaicRing(0,.13,czC,1.25,col.orange,col.white);
   tanMeander(0,.13,czC,cw-4.2,cd-4.2,0,col.orange,.3);
   for(const sx of[-1,1])vnLampPost(sx*2.4,0,zGate+.8,2.9);
   gctx.yard={x:-cw/2+1.6,y:.12,z:czC,ry:0};
  }else if(rich){
   vB('taMarble',F.cx,-.1,F.cz,F.W+.6,F.plinth+.1,F.D+.6,0,col.marble);
   const dx=H.interior.bodies[0].doors[0].at[0];
   vnStairs(dx,0,zf+.55,0,3.4,F.plinth,Math.max(2,Math.round(F.plinth/.18)),'taMarble',col.marble);
   for(const sx of[-1,1])vnLampPost(F.cx+sx*(F.W*.34),0,zf+1.4,2.9);
  }else{
   vB('vStone',F.cx,-.1,F.cz,F.W+.36,F.plinth+.1,F.D+.36,0,col.stone);
   if(F.rill){
    vB('vPlaster',F.cx,0,zf+1.45,F.W+.4,.24,.56,0,col.orange);
    vB('vWinGlass',F.cx,.12,zf+1.45,F.W+.2,.08,.36,0,null);
    const dx=H.interior.bodies[0].doors[0].at[0];
    vB('vStone',dx,.24,zf+1.45,1.35,.08,.78,0,col.stone);
   }
  }

  /* Storey bodies & architectural fronts */
  let y=F.plinth;
  const bodyItem=(F.kind==='orange_quarter_tenement'&&typeof TAL_MATLIB!=='undefined'&&TAL_MATLIB.taRenderW)?'taRenderW':'vPlaster';
  const bodyCol=bodyItem==='taRenderW'?null:col.wall;
  const wt=rich?.35:.30;

  for(let s=0;s<F.storeys;s++){
   const h=F.hs[s];
   if(F.kind==='groin_loggia_house')tanRoundBox(F.cx,y,F.cz,F.W,h,F.D,0,col.wall,.28);
   else vnBody(bodyItem,F.cx,y,F.cz,F.W,h,F.D,0,bodyCol,{t:wt});

   if(s>0)vnBand('vPlaster',F.cx,y-.08,F.cz,F.W+.16,.14,F.D+.16,0,rich?col.white:col.band,.32);

   /* Recessed groin-vaulted loggia across front */
   if(F.kind==='groin_loggia_house'){
    const ld=F.loggiaD,lw=Math.max(4.4,F.W-1.8),zfL=zf+ld;
    tanLoggia(F.cx,y,zfL,0,lw,h,Math.max(2,F.bays-1),ld,col.wall,col.orange,col.iron,{plants:s>0});
    for(const sx of[-1,1])vB('vPlaster',F.cx+sx*(F.W/2-.45),y,zf+ld/2,.9,h,ld,0,col.wall);
    if(s===0){
     const dx=H.interior.bodies[0].doors[0].at[0];
     vnStairs(dx,0,zfL+.42,0,1.7,F.plinth,2,'vStone',col.stone);
    }
   }

   /* Classical pilasters on baroque_palazzo & peristyle_courtyard */
   if(rich&&(F.kind==='baroque_palazzo'||F.kind==='peristyle_courtyard')){
    for(let j=0;j<=F.bays;j++){
     const px=F.cx-F.W/2+j*F.bayW;
     tanPilaster(px,y,zf,0,.44,h,col.white,col.gilt);
    }
   }

   /* Lane-row party pilasters */
   if(F.kind==='lane_row'&&F.bays>=2){
    for(let j=1;j<F.bays;j++)vB('vPlaster',F.cx-F.W/2+j*F.bayW,y,zf+.04,.16,h,.12,0,col.orange);
   }

   /* Front bay slots */
   for(let b=0;b<F.bays;b++){
    const pid=H.slots['F.'+s+'.'+b],fn=TALMOD_DRAW[pid];
    if(!fn)continue;
    const bx=F.cx-F.W/2+F.bayW*(b+.5);
    const noStep=F.kind==='baroque_palazzo'||F.kind==='groin_loggia_house'||F.kind==='stoa_shopfront'||F.kind==='peristyle_courtyard'||F.kind==='byzantine_dome_house';
    fn({x:bx,y,z:zf,ry:0,bw:F.bayW,h,s,b,top:s===F.storeys-1,face:'F',dw,noStep,col,H,gctx});
   }

   /* Side & rear arched windows */
   if(!F.party){
    const sb=F.D>=8.2?2:1,dbw=F.D/sb;
    for(const[side,sx]of[['E',1],['W',-1]]){
     for(let b=0;b<sb;b++){
      const pid=H.slots[side+'.'+s+'.'+b],fn=TALMOD_DRAW[pid];
      if(!fn)continue;
      const bz=F.cz-F.D/2+dbw*(b+.5);
      fn({x:F.cx+sx*F.W/2,y,z:bz,ry:sx*Math.PI/2,bw:dbw,h,s,b,top:s===F.storeys-1,face:side,dw,col,H,gctx});
     }
    }
    tanArch(F.cx,y+.82,F.cz-F.D/2,Math.PI,1.05,1.65,{
     kind:'round',fill:rich?'L':'G',band:col.band,bw:.11,sill:col.sill
    });
   }
   y+=h;
  }

  /* Frame-specific street arcades / porches */
  if(F.kind==='stoa_shopfront'){
   const sd=F.stoaD,gh=F.hs[0],zfS=zf+sd;
   vB('vStone',F.cx,-.1,zf+sd/2,F.W+.3,F.plinth+.1,sd+.2,0,col.stone);
   for(let j=0;j<=F.bays;j++){
    const px=F.cx-F.W/2+j*F.bayW;
    if(j===0||j===F.bays)vB('vPlaster',px+(j===0?.24:-.24),F.plinth,zf+sd-.3,.48,gh,.6,0,col.wall);
    else talmPlasterCol(px,F.plinth,zfS-.18,gh-1.05,.17,col.white);
   }
   for(let j=0;j<F.bays;j++){
    const bx=F.cx-F.W/2+F.bayW*(j+.5),r=F.bayW/2-.24;
    tanArcBand(bx,F.plinth+gh-1.05+.08,zfS-.18,0,r,.15,.44,.04,col.orange,0,Math.PI,10);
   }
   vB('vPlaster',F.cx,F.plinth+gh-.18,zf+sd/2,F.W+.2,.24,sd+.18,0,col.orange);
   tanBalustrade(F.cx,F.plinth+gh+.06,zfS-.14,0,F.W-.4,col.white,.9,{plain:true});
   const dx=H.interior.bodies[0].doors[0].at[0];
   vnStairs(dx,0,zfS+.38,0,2.2,F.plinth,2,'vStone',col.stone);
   gctx.yard={x:F.cx-F.W/2+.7,y:0,z:zfS+.8,ry:0};
  }else if(F.kind==='byzantine_dome_house'){
   const dx=H.interior.bodies[0].doors[0].at[0],pd=F.porchD,gh=F.hs[0];
   vB('vStone',dx,-.1,zf+pd/2,3.4,F.plinth+.1,pd+.2,0,col.stone);
   for(const sx of[-1,1])talmPlasterCol(dx+sx*1.25,F.plinth,zf+pd-.18,gh-.55,.18,col.white);
   vB('vPlaster',dx,F.plinth+gh-.55,zf+pd/2,3.2,.26,pd+.15,0,col.white);
   tanPediment(dx,F.plinth+gh-.29,zf+pd-.05,0,3.4,.85,col.white,.08,pd+.1,col.orange);
   vnStairs(dx,0,zf+pd+.42,0,2.6,F.plinth,2,'vStone',col.stone);
   /* Round Byzantine corner turret with terracotta melon dome */
   const tx=F.cx+F.turretSide*(F.W/2-.35),tz=zf-.35,tr=1.45,th=F.hs[0]+F.hs[1]+.8;
   vPst('vPostS',tx,F.plinth,tz,tr,th,col.white);
   kput('taRing',[tx,F.plinth+th,tz],null,[tr+.08,tr+.08,1.1],col.orange);
   tanDome(tx,F.plinth+th+.06,tz,tr+.08,{kind:'melon',item:'taDome',c:col.tile,ribs:10,ribItem:'taRib',ribC:col.white});
   gctx.yard={x:F.cx-F.turretSide*(F.W/2-.8),y:0,z:zf+1.1,ry:0};
  }

  talmRoofAndTops(H,col,y,F.cx,F.cz,F.W,F.D,gctx);
 }

 /* Cross-kit detail grafts (Axis 2: detailMix) */
 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 /* Flush hollow walls & planned interiors cleanly before 69u/69e post-hooks */
 if(C&&C.hollow&&C.hollow.length&&H.interior){
  if(typeof tanHollowTidy==='function'&&snap0)tanHollowTidy(C,snap0);
  if(C.bands&&typeof vnBandsDraw==='function')vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  talModDressIxStairs(H,col);
  C.hollow.length=0;
 }
}

function talModDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.wood||col.stone,rlC=col.iron||col.orange;
 for(const Bd of inst.buildings){
  for(const S of Bd.stairs||[]){
   if(!S.foot||!S.top||!S.dir)continue;
   const d=S.dir,side=[-d[1],d[0]],hw=S.w*.5+.04;
   for(const sg of[-1,1]){
    const ox=side[0]*sg*hw,oz=side[1]*sg*hw;
    vBeam([S.foot[0]+ox,S.y0+.12,S.foot[1]+oz],[S.top[0]+ox,S.y1-.06,S.top[1]+oz],.14,stC,'vWood');
    vBeam([S.foot[0]+ox,S.y0+.96,S.foot[1]+oz],[S.top[0]+ox,S.y1+.88,S.top[1]+oz],.06,rlC,'vWood');
    vB('vWood',S.foot[0]+ox,S.y0,S.foot[1]+oz,.07,.96,.07,0,stC);
    vB('vWood',S.top[0]+ox,S.y1,S.top[1]+oz,.07,.88,.07,0,stC);
   }
   if(S.kind!=='stair'){
    const rise=S.y1-S.y0,n=Math.max(10,Math.round(rise/.22));
    for(let i=1;i<n;i++){
     const f=i/n;
     vB('vWood',S.foot[0]+(S.top[0]-S.foot[0])*f,S.y0+rise*f-.04,S.foot[1]+(S.top[1]-S.foot[1])*f,S.w,.05,.18,S.ry,stC);
    }
   }
  }
 }
}

function talModBuild(wealth,G,o){
 o=o||{};
 talmEnsureFit();
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(39401,wi,v);
 const H=o.house||TALMOD.house({
  wealth,seed,id:o.id!=null?o.id:'tal_mod_'+wealth+'#'+v,world:o.world,detailMix:o.detailMix
 });
 G.userData.xmod=H;
 talModDraw(H);
}

function buildTalModPoor(G,o){reseed(39411+(o.v|0));talModBuild('poor',G,o);}
function buildTalModMiddle(G,o){reseed(39421+(o.v|0));talModBuild('middle',G,o);}
function buildTalModRich(G,o){reseed(39431+(o.v|0));talModBuild('rich',G,o);}

VERN.def({key:'tal_mod_poor',name:'Talia modular house (poor)',family:'dwelling',tags:TA_TAG('whitewash','poor'),w:14,d:14,h:9,nv:8,build:buildTalModPoor});
VERN.def({key:'tal_mod_middle',name:'Talia modular house (middle)',family:'dwelling',tags:TA_TAG('byzantine','middle'),w:16,d:15,h:15,nv:8,build:buildTalModMiddle});
VERN.def({key:'tal_mod_rich',name:'Talia modular house (rich)',family:'dwelling',tags:TA_TAG('baroque','rich',null,true),w:26,d:24,h:21,nv:8,build:buildTalModRich});
