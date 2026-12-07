// prefix: ds
/* ================================================================= DASRI: modular parts, traditions & caravan grafts (88q)
   [draw]. Built directly on src/40-ds-kit.js, src/42-ds-ornament.js, src/50-ds-jabal-dwell.js, src/54-ds-jabal-trade.js,
   and src/62-ds-village-dwell.js (dsPlinth, dsRing, dsSolidTier, dsRoof, dsArchPortal, dsVilDoor, dsJussRing, dsVertBand,
   dsQamariyaWin, dsVilWin, dsMashrabiya, dsParapet, dsMafraj, dsDome, dsMizab, dsAwning).
   Provides:
     - DSMOD_DRAW[partId](c): socketed drawers for every part in DSMOD.PARTS;
     - dsModGroundWallMk, dsModUpperWallMk, dsModFriezeKind, dsModPortal, dsModWin, dsModTowerStorey,
       dsModCornerOriel, dsModSkybridge, dsModSouqFront, dsModBeehiveSilo, dsModBurjTower;
     - dsDrawGrafts(H, ctx): 3D cross-kit accent drawer for Catch Caravan Crossing grafts
       (zeijani:alecap_felt_canopy, zeijani:stepped_tuff_lintel, shumari:ablaq_voussoir,
        zeijani:slipper_niche_lamp, zeijani:olla_and_drying_tray). */

function dsModGroundWallMk(H){
 const tr=H.slots.wall_tradition;
 if(H.register==='urban'){
  if(tr==='shibam_qadad')return{mk:'ashlar',socle:.65,socleMk:'basalt'};
  if(tr==='haraz_stone')return{mk:'basalt',socle:.75,socleMk:'basalt'};
  if(H.wealth==='poor')return{mk:'basalt',socle:0,socleMk:'basalt'};
  if(H.wealth==='middle')return{mk:'ashlar',socle:.55,socleMk:'basalt'};
  return{mk:'basalt',socle:.70,socleMk:'ashlar'};
 }
 if(tr==='wadi_rubble_banco')return{mk:'rubble',socle:0,socleMk:'rubble',madamik:false};
 if(tr==='oasis_lime_banco')return{mk:'banco',socle:.80,socleMk:'rubble',madamik:true};
 return{mk:'banco',socle:.95,socleMk:'rubble',madamik:true};
}

function dsModUpperWallMk(H,flIdx,whiteFrom){
 const tr=H.slots.wall_tradition;
 if(H.register==='urban'){
  if(tr==='shibam_qadad'){
   return flIdx>=(whiteFrom==null?2:whiteFrom)?'qadad':'banco';
  }
  if(tr==='haraz_stone'){
   return flIdx%3===2?'basalt':'ashlar';
  }
  return'brick';
 }
 return'banco';
}

function dsModFriezeKind(H,flIdx){
 const fk=H.slots.frieze;
 if(fk==='juss_diamond')return'diamond';
 if(fk==='juss_interlocking')return flIdx%2===0?'chevron':(flIdx%3===1?'diamond':'dentil');
 return'chevron';
}

/* Street / courtyard portal dispatcher across urban & village registers */
function dsModPortal(x,y,zf,yaw,w,h,H,o){
 o=o||{};
 const pk=H.slots.portal;
 if(H.register==='urban'){
  const ablaq=pk==='ablaq_voussoir_arch'||H.slots.wall_tradition==='haraz_stone'||!!o.ablaq;
  const stoneMk=H.slots.wall_tradition==='haraz_stone'&&!ablaq?'basalt':'ashlar';
  dsArchPortal(x,y,zf,yaw,w,h,{
   stoneMk,
   ablaq,
   hollow:o.hollow!==false,
   open:!!o.open,
   split:o.split!=null?o.split:w>1.42,
   name:o.name||(H.id+' street door')
  });
  return;
 }
 const archEyebrow=pk==='lime_arch_eyebrow_door'||pk==='studded_qasr_gate'||H.slots.wall_tradition==='oasis_lime_banco';
 dsVilDoor(x,y,zf,yaw,w,h,{
  hollow:o.hollow!==false,
  open:!!o.open,
  archEyebrow,
  name:o.name||(H.id+' door')
 });
 if(H.slots.wall_tradition==='oasis_lime_banco'){
  W(x,y,zf,yaw,()=>{
   svNoWalk(()=>box('qadad',0,h+.22,.016,w+.62,.12,.024,P('qadadWarm')));
  });
 }
}

/* Window dispatcher: urban qamariya arches (with Haraz deep juss hoods or flanking lancets) vs village shuttered windows */
function dsModWin(x,y,zf,yaw,w,h,H,o){
 o=o||{};
 if(H.register==='urban'){
  const wk=H.slots.window;
  const flank=!!(o.flank||(wk==='qamariya_flanked_lancet'&&w>=.92&&o.allowFlank));
  dsQamariyaWin(x,y,zf,yaw,w,h,{
   solid:o.solid!==false,
   lit:!!o.lit,
   shutters:o.shutters!==false,
   flank
  });
  if(wk==='haraz_juss_hood_win'){
   W(x,y,zf,yaw,()=>{
    svNoWalk(()=>{
     box('basalt',0,-.10,.035,w+.30,.06,.09,P('basalt'));
     box('qadad',0,h+w*.52+.16,.028,w+.34,.07,.045,P('qadad'));
    });
   });
  }
  return;
 }
 dsVilWin(x,y,zf,yaw,w==null?.58:w,h==null?.72:h,{
  solid:o.solid!==false,
  lit:!!o.lit
 });
 if(H.slots.window==='vil_deep_reveal_win'){
  W(x,y,zf,yaw,()=>{
   svNoWalk(()=>box('qadad',0,-.06,.02,w+.22,.05,.05,P('qadadWarm')));
  });
 }
}

/* Populate a 4-sided urban storey respecting wall_tradition (sanaa_brick | shibam_qadad | haraz_stone) & o.cliffRear */
function dsModTowerStorey(x0,z0,x1,z1,y0,fh,flIdx,H,o){
 o=o||{};
 const w=x1-x0,d=z1-z0,cliff=!!o.cliffRear;
 const tr=H.slots.wall_tradition,shibam=tr==='shibam_qadad',haraz=tr==='haraz_stone';
 const whiteFrom=o.whiteFrom==null?2:o.whiteFrom;
 const mk=dsModUpperWallMk(H,flIdx,whiteFrom);
 const ablaqTier=haraz&&flIdx===0;

 if(o.hollow===false){
  dsSolidTier(x0,z0,x1,z1,y0,fh,{
   mk,
   ablaq:ablaqTier,
   cliffRear:cliff,
   quoins:!shibam&&(haraz||flIdx===0),
   quoinMk:haraz?'qadad':'ashlar'
  });
 }else{
  /* Hollow perimeter tower walls so Yemeni central-stairwell stairs & upper floor slabs sit cleanly inside */
  dsRing(x0,z0,x1,z1,y0,fh,{
   t:DS_CFG.WALL_URB,
   mk:ablaqTier?'ashlar':mk,
   cliffRear:cliff,
   plaster:true
  });
  svNoWalk(()=>{
   if(ablaqTier){
    const ch=.38,n=Math.max(2,Math.round(fh/ch)),step=fh/n;
    const cw=w+.024,cd=cliff?d:d+.024,cz=(z0+z1)*.5+(cliff?.012:0);
    for(let i=0;i<n;i+=2){
     box('basalt',(x0+x1)*.5,y0+i*step,cz,cw,step*.52,cd,P('basalt'));
    }
   }
   if(!shibam&&(haraz||flIdx===0)){
    const qmk=haraz?'qadad':'ashlar',qcol=P(qmk),ch=.44,n=Math.floor(fh/ch);
    for(let i=0;i<n;i++){
     const longX=i%2===0,qw=longX?.38:.24,qd=longX?.24:.38;
     for(const sx of[-1,1])for(const sz of[-1,1]){
      if(cliff&&sz<0)continue;
      const qx=sx>0?x1-qw*.5+.015:x0+qw*.5-.015,qz=sz>0?z1-qd*.5+.015:z0+qd*.5-.015;
      box(qmk,qx,y0+i*ch+.02,qz,qw,ch-.04,qd,qcol);
     }
    }
   }
  });
 }

 /* Highland Haraz dark basalt binder course at sill level */
 if(haraz&&!ablaqTier){
  svNoWalk(()=>{
   const cw=w+.03,cd=cliff?d:d+.03,cz=(z0+z1)*.5+(cliff?.015:0);
   box('basalt',(x0+x1)*.5,y0+.46,cz,cw,.11,cd,P('basalt'));
  });
 }

 /* Crisp white juss geometric frieze wrapping the storey top */
 dsJussRing(x0,z0,x1,z1,y0+fh-.36,{
  h:.34,
  kind:dsModFriezeKind(H,flIdx),
  cliffRear:cliff,
  skip:o.skipJuss||''
 });

 const wy=y0+.56,wh=Math.min(1.16,fh*.39);
 const nBays=o.bays==null?Math.max(2,Math.min(5,Math.floor((w-.8)/2.05))):o.bays;
 for(let i=0;i<nBays;i++){
  const bx=x0+.58+(i+.5)*(w-1.16)/nBays;
  const isMid=nBays>=3&&i===Math.floor(nBays/2);
  const bw=isMid?Math.min(1.24,(w-1.3)/nBays*.72):.80;
  if(o.skipCornerFront&&((o.cornerSide>0&&i===nBays-1)||(o.cornerSide<0&&i===0)))continue;
  if(o.mashAt===i||o.mashAt2===i){
   dsMashrabiya(bx,wy-.04,z1,0,Math.min(1.26,bw+.28),wh+.34,{solid:true,depth:.38});
  }else{
   dsModWin(bx,wy,z1,0,bw,wh,H,{
    solid:true,
    lit:(i+flIdx)%2===0,
    allowFlank:isMid&&w>=8.2,
    shutters:!shibam||flIdx<whiteFrom
   });
  }
  if(isMid&&!shibam&&o.vertBands!==false&&w>=7.0){
   const vxOff=bw*.5+.34;
   for(const s of[-1,1])dsVertBand(bx+s*vxOff,y0+.06,y0+fh-.38,z1,0,{w:.19});
  }
 }

 /* Side (+x, -x) plumb window columns */
 const skipE=o.skipSides&&o.skipSides.indexOf('e')>=0;
 const skipW=o.skipSides&&o.skipSides.indexOf('w')>=0;
 const nSide=Math.max(1,Math.min(3,Math.floor((d-1.2)/2.85)));
 for(let j=0;j<nSide;j++){
  const bz=z0+.8+(j+.5)*(d-1.6)/nSide;
  const nearFront=j===nSide-1;
  if(!skipE&&!(o.skipCornerSide&&o.cornerSide>0&&nearFront)){
   if(o.sideMash&&o.sideMashSide>0&&j===0&&flIdx===o.sideMashFloor){
    dsMashrabiya(x1,wy-.04,bz,PI*.5,1.14,wh+.32,{solid:true,depth:.36});
   }else{
    dsModWin(x1,wy,bz,PI*.5,.78,wh,H,{solid:true,lit:(j+flIdx)%2===1});
   }
  }
  if(!skipW&&!(o.skipCornerSide&&o.cornerSide<0&&nearFront)){
   if(o.sideMash&&o.sideMashSide<0&&j===0&&flIdx===o.sideMashFloor){
    dsMashrabiya(x0,wy-.04,bz,-PI*.5,1.14,wh+.32,{solid:true,depth:.36});
   }else{
    dsModWin(x0,wy,bz,-PI*.5,.78,wh,H,{solid:true,lit:(j+flIdx)%2===0});
   }
  }
 }

 /* Rear (-z) windows — complete 4-sided architecture standalone; suppressed when cliff-locked! */
 if(!cliff){
  const nRear=Math.max(2,nBays-1);
  for(let i=0;i<nRear;i++){
   const bx=x0+.75+(i+.5)*(w-1.5)/nRear;
   dsModWin(bx,wy,z0,PI,.76,wh*.94,H,{solid:true,lit:(i+flIdx)%3===0,shutters:false});
  }
 }
}

/* Two-storey carved cedar street-corner mashrabiya oriel wrapping (+z, +/-x) on corner_oriel_tower */
function dsModCornerOriel(cornerX,y0,frontZ,sideSign,hTwo,H){
 void H;
 const wBox=1.36,dBox=1.36,cx=cornerX-sideSign*.32,cz=frontZ-.32;
 const cWood=P('cedar'),cTim=P('timber');
 svNoWalk(()=>{
  /* Heavy stepped cedar corbel brackets beneath the corner box */
  for(const off of[-.38,.38]){
   beam('cedar',[cornerX-sideSign*.48,y0-.42,cz+off],[cx+sideSign*(wBox*.5-.08),y0+.02,cz+off],.085,cWood,false,0,.11);
   beam('cedar',[cx+off,y0-.42,frontZ-.48],[cx+off,y0+.02,cz+(dBox*.5-.08)],.085,cWood,false,0,.11);
  }
  box('cedar',cx,y0,cz,wBox,.12,dBox,cWood);
  box('cedar',cx,y0+hTwo*.5-.05,cz,wBox+.06,.12,dBox+.06,cWood);
  box('cedar',cx,y0+hTwo-.10,cz,wBox+.10,.12,dBox+.10,cWood);
  /* Crisp whitewashed qadad pyramidal weather hood */
  box('qadad',cx,y0+hTwo+.02,cz,wBox+.18,.12,dBox+.18,P('qadad'));
  cone('qadad',cx,y0+hTwo+.14,cz,.78,.36,P('qadad'),4);
  /* Interior glowing glass core + carved latticework mullions on exposed corner faces */
  box(svGlass('lit'),cx,y0+.14,cz,wBox-.18,hTwo-.28,dBox-.18,0xffffff);
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box('cedar',cx+sx*(wBox*.5-.04),y0+.10,cz+sz*(dBox*.5-.04),.08,hTwo-.20,.08,cWood);
  }
  for(let k=1;k<7;k++){
   const f=-wBox*.5+k*(wBox/7);
   box('timber',cx+f,y0+.12,cz+dBox*.5-.02,.025,hTwo-.24,.028,cTim);
   box('timber',cx+sideSign*(wBox*.5-.02),y0+.12,cz+f,.028,hTwo-.24,.025,cTim);
  }
  for(let j=1;j<10;j++){
   const ly=y0+.12+j*(hTwo-.24)/10;
   box('timber',cx,ly,cz+dBox*.5-.02,wBox-.06,.024,.028,cTim);
   box('timber',cx+sideSign*(wBox*.5-.02),ly,cz,.028,.024,dBox-.06,cTim);
  }
  /* Projecting shurbah cooling-jar niche at mid-height */
  box('cedar',cx,y0+.22,cz+dBox*.5+.10,.36,.40,.18,cWood);
  cyl('banco',cx,y0+.26,cz+dBox*.5+.10,.095,.26,P('bancoL'),8,.06);
 });
 if(CURREC&&CURREC.ds)CURREC.ds.mashrabiya+=2;
}

/* High arched stone-and-timber skybridge linking the twin tower shafts on bridged_twin_shaft */
function dsModSkybridge(xL,xR,y0,bh,zMid,bd,H){
 const span=xR-xL,cx=(xL+xR)*.5,archR=span*.5;
 const tr=H.slots.wall_tradition,mk=tr==='shibam_qadad'?'qadad':(tr==='haraz_stone'?'ashlar':'brick');
 svNoWalk(()=>{
  /* Semicircular stone voussoir arch ribs supporting the bridge soffit */
  const nSeg=10,springY=y0-.55;
  for(const sz of[-bd*.42,bd*.42]){
   for(let i=0;i<nSeg;i++){
    const a0=PI*i/nSeg,a1=PI*(i+1)/nSeg;
    const vmk=i%2===1?'basalt':'ashlar';
    beam(vmk,
     [cx-Math.cos(a0)*archR,springY+Math.sin(a0)*archR*.62,zMid+sz],
     [cx-Math.cos(a1)*archR,springY+Math.sin(a1)*archR*.62,zMid+sz],
     .24,P(vmk),false,0,.28);
   }
  }
  /* Bridge deck, enclosed gallery walls, qamariya windows & horned parapet */
  box('ashlar',cx,y0-.12,zMid,span+.16,.16,bd+.12,P('ashlar'));
  box(mk,cx,y0+.04,zMid,span+.08,bh,bd,P(mk==='qadad'?'qadad':mk==='ashlar'?'ashlar':'brick'));
 });
 dsJussFace(span,y0+bh-.30,zMid+bd*.5,0,{h:.26,kind:dsModFriezeKind(H,1)});
 W(cx,0,zMid-bd*.5,PI,()=>dsJussFace(span,y0+bh-.30,0,0,{h:.26,kind:dsModFriezeKind(H,1)}));
 dsModWin(cx,y0+.48,zMid+bd*.5,0,.86,1.02,H,{solid:true,lit:true,shutters:false});
 dsModWin(cx,y0+.48,zMid-bd*.5,PI,.82,.96,H,{solid:true,lit:false,shutters:false});
 const rTop=dsRoof(xL,zMid-bd*.5,xR,zMid+bd*.5,y0+bh,{style:'urban',walk:false});
 dsParapet(xL,zMid-bd*.5,xR,zMid+bd*.5,rTop,{style:'urban',h:.62,shibam:H.style.shibam,skip:'ew',hornScale:.72});
}

/* Souq ground shopfront stall arch + merchant counter + striped awning for souq_arcade_tower */
function dsModSouqFront(shopX,z1,shopW,shopH,H){
 W(shopX,0,z1,0,()=>{
  svNoWalk(()=>{
   for(const s of[-1,1])box('ashlar',s*(shopW*.5+.13),0,-.02,.26,shopH+.16,.50,P('ashlar'));
   box('cedar',0,shopH,-.02,shopW+.30,.13,.50,P('cedar'));
   /* Alternating ablaq stone arch & qamariya fanlight lunette above stall */
   const R=shopW*.52,nV=9;
   for(let i=0;i<nV;i++){
    const a=PI*(i+.5)/nV,odd=i%2===1;
    box(odd?'basalt':'ashlar',Math.cos(a)*(R+.10),shopH+.06+Math.sin(a)*(R+.10),.03,.19,.20,.12,P(odd?'basalt':'ashlar'),0,0,a-PI*.5);
   }
   const pts=[];
   for(let i=0;i<=8;i++){const a=PI*i/8;pts.push([-Math.cos(a)*(R-.03),shopH+.13+Math.sin(a)*(R-.03),-.02]);}
   svPanePoly(pts,{kind:'stained',color:0xd88c24,solid:false});
   /* Waist-high cedar merchant counter & open fold-up shutter leaf */
   box('cedar',0,.02,.18,shopW-.10,.74,.44,P('cedar'));
   box('timber',0,.76,.20,shopW-.04,.06,.50,P('timber'));
  });
  if(CURREC&&CURREC.ds)CURREC.ds.qamariya++;
 });
 dsAwning(shopX,shopH+.58,z1,0,shopW+.42,.58,.76,P('awning'));
 FURNISH('generic_spice_box',shopX-.30,.82,z1+.18,0,{setting:'outdoor'});
 FURNISH('nomad_date_baskets',shopX+.36,.08,z1-.45,0,{setting:'indoor'});
}

/* Single battered mudbrick beehive silo with whitewashed qadad rain dome & climbing pegs */
function dsModBeehiveSilo(sx,sz,y0,r,sh){
 svNoWalk(()=>{
  lathe('banco',sx,sz,[
   [r,y0],[r*.97,y0+sh*.35],[r*.84,y0+sh*.68],[r*.56,y0+sh*.90],[.20,y0+sh]
  ],16,P('banco'));
  lathe('qadad',sx,sz,[
   [r*.60,y0+sh*.88],[r*.40,y0+sh*.96],[.06,y0+sh+.22]
  ],14,P('qadadWarm'));
  W(sx,y0+1.55,sz+r*.88,0,()=>{
   box('cedar',0,0,0,.54,.64,.12,P('cedar'));
   box('qadad',0,.64,.02,.68,.08,.05,P('qadadWarm'));
   for(let p=0;p<3;p++){
    pole('timber',[(p%2?-.18:.18),-1.15+p*.38,-.04],[(p%2?-.18:.18),-1.15+p*.38,.20],.03,P('timber'),5);
   }
  });
 });
}

/* Cylindrical battered corner burj drum tower with triangular crenellations for mini_oasis_qasr */
function dsModBurjTower(tx,tz,r0,r1,th,cliff){
 svNoWalk(()=>{
  cyl('rubble',tx,0,tz,r0+.08,1.35,P('rubble'),20,r0);
  cyl('banco',tx,1.35,tz,r0,th-1.35,P('banco'),20,r1);
  for(let yy=2.4;yy<th-.7;yy+=1.25){
   cyl('banco',tx,yy,tz,lerp(r0,r1,(yy-1.35)/(th-1.35))+.025,.065,P('bancoL'),20);
  }
  cyl('qadad',tx,th-.15,tz,r1+.05,.15,P('qadadWarm'),20);
  cyl('roof',tx,th-.10,tz,r1-.14,.10,P('roofVil'),18);
  const nMer=12;
  for(let k=0;k<nMer;k++){
   const a=k*TAU/nMer;
   if(cliff&&Math.sin(a)<-.80)continue;
   W(tx+Math.cos(a)*(r1-.10),th,tz+Math.sin(a)*(r1-.10),-a+PI*.5,()=>{
    box('banco',0,0,0,.44,.50,.22,P('banco'));
    cone('qadad',0,.50,0,.18,.24,P('qadadWarm'),4);
   });
  }
  for(let k=0;k<4;k++){
   const a=k*PI*.5+PI*.25;
   if(cliff&&Math.sin(a)<-.70)continue;
   const rm=lerp(r0,r1,.56);
   W(tx+Math.cos(a)*rm,th*.56,tz+Math.sin(a)*rm,-a+PI*.5,()=>{
    svPane(0,0,.02,0,.16,.68,{kind:'smoked',solid:true});
    box('qadad',0,.70,.03,.28,.07,.04,P('qadadWarm'));
   });
  }
 });
 if(CURREC&&CURREC.ds)CURREC.ds.horns+=4;
}

/* 3D Cross-Kit Caravan Graft Drawer (Catch Caravan Crossing: zeijani & shumari accents) */
function dsDrawGrafts(H,ctx){
 if(!H||!H.grafts||!ctx)return 0;
 const G=H.grafts,ks=Object.keys(G).sort();
 if(!ks.length)return 0;
 let drawn=0;
 const d=ctx.door;
 for(let i=0;i<ks.length;i++){
  const sl=ks[i],id=G[sl];

  /* 1. G.awning -> zeijani:alecap_felt_canopy */
  if(id==='zeijani:alecap_felt_canopy'&&d){
   const cw=(d.w==null?1.3:d.w)+.72,vy=(d.y==null?0:d.y)+(d.h==null?2.1:d.h)+.48;
   W(d.x,vy,d.z,d.ry==null?0:d.ry,()=>{
    svNoWalk(()=>{
     withCloth(clothHang(.52,.04),()=>{
      plane4('awning',[-cw*.5,0,.04],[cw*.5,0,.04],[-cw*.5,-.32,.74],.026,0x6e2c4b);
      box('awning',0,-.40,.74,cw,.16,.024,0xb87c38);
     });
     for(const s of[-1,1]){
      pole('timber',[s*(cw*.5-.05),-.48,.04],[s*(cw*.5-.05),-.32,.72],.028,P('timber'),6);
      sph('bronze',s*(cw*.34),-.49,.74,.038,P('bronze'),1,6);
     }
    });
   });
   drawn++;
  }

  /* 2. G.door_trim -> zeijani:stepped_tuff_lintel */
  else if(id==='zeijani:stepped_tuff_lintel'&&d){
   const dw=d.w==null?1.3:d.w,dh=d.h==null?2.1:d.h;
   W(d.x,d.y==null?0:d.y,d.z,d.ry==null?0:d.ry,()=>{
    svNoWalk(()=>{
     box('ashlar',0,dh+.10,.05,dw+.52,.11,.14,P('ashlar'));
     box('stucco',0,dh+.21,.07,dw+.68,.11,.17,P('stucco'));
     box('brick',0,dh+.32,.08,dw+.78,.08,.18,0xa63428);
     const gk=svGlass('stained',{color:0x249490});
     for(let k=-2;k<=2;k++){
      box(gk,k*(dw*.20),dh+.23,.16,.11,.07,.02,0xffffff);
     }
    });
   });
   drawn++;
  }

  /* 3. G.door_trim -> shumari:ablaq_voussoir */
  else if(id==='shumari:ablaq_voussoir'&&d){
   const dw=d.w==null?1.3:d.w,dh=d.h==null?2.1:d.h;
   W(d.x,d.y==null?0:d.y,d.z,d.ry==null?0:d.ry,()=>{
    svNoWalk(()=>{
     const nV=7,span=dw+.56,vw=span/nV;
     for(let v=0;v<nV;v++){
      const vx=-span*.5+(v+.5)*vw,odd=v%2===1;
      box(odd?'qadad':'basalt',vx,dh+.12,.06,vw-.015,.24,.14,P(odd?'qadadWarm':'basalt'));
     }
     for(const s of[-1,1]){
      cyl('bronze',s*(dw*.5+.26),dh*.72,.08,.11,.04,P('bronze'),10);
      sph('bronze',s*(dw*.5+.26),dh*.72,.10,.045,P('bronze'),1,8);
     }
    });
   });
   drawn++;
  }

  /* 4. G.light -> zeijani:slipper_niche_lamp */
  else if(id==='zeijani:slipper_niche_lamp'&&d){
   const side=H.frame.chir,offX=side*((d.w==null?1.3:d.w)*.5+.48);
   const ly=(d.y==null?0:d.y)+Math.min(1.85,(d.h==null?2.1:d.h)*.78);
   W(d.x,ly,d.z,d.ry==null?0:d.ry,()=>{
    svNoWalk(()=>{
     box('ashlar',offX,0,.04,.32,.40,.12,P('ashlar'));
     box('basalt',offX,.06,.08,.20,.26,.08,P('basalt'));
     box('qadad',offX,.38,.05,.36,.06,.14,P('qadadWarm'));
     cyl('banco',offX,.08,.11,.075,.055,P('bancoL'),10,.055);
     sph('glow',offX,.16,.13,.042,0xffa638,1.0,6);
    });
    haloAt(offX,.18,.18,0xffa844,false);
   });
   drawn++;
  }

  /* 5. G.yard -> zeijani:olla_and_drying_tray */
  else if(id==='zeijani:olla_and_drying_tray'&&ctx.yard){
   const yd=ctx.yard;
   W(yd.x,yd.y==null?0:yd.y,yd.z,yd.ry==null?0:yd.ry,()=>{
    svNoWalk(()=>{
     /* Painted Zeijani globular water olla on stone collar */
     cyl('rubble',-.38,0,0,.20,.12,P('rubble'),10);
     lathe('banco',-.38,0,[[.12,.10],[.24,.28],[.23,.48],[.11,.62],[.14,.68]],12,P('bancoL'));
     cyl('awning',-.38,.46,0,.235,.045,0x286870,12);
     /* Raised juniper-leg drying rack with ochre/crimson spice & fungus mounds */
     for(const sx of[-.38,.38])for(const sz of[-.22,.22]){
      pole('timber',[.32+sx,0,sz],[.32+sx,.44,sz],.026,P('timber'),5);
     }
     box('timber',.32,.42,0,.84,.05,.52,P('timber'));
     box('roof',.32,.46,0,.76,.03,.44,P('roofVil'));
     for(const mx of[.12,.32,.52]){
      sph('awning',mx,.50,-.06,.085,mx<.25?0xb2382c:0xc88828,.55,8);
      sph('awning',mx,.50,.09,.075,0x6e2c4b,.55,8);
     }
    });
   });
   drawn++;
  }
 }
 return drawn;
}

/* Socketed part drawer map covering every key in DSMOD.PARTS */
const dsD=(v,d)=>v==null?d:v;
const DSMOD_DRAW={
 reg_urban:()=>{},
 reg_village:()=>{},
 sanaa_brick:c=>dsModTowerStorey(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.3),dsD(c.h,3.0),0,c.H,c),
 shibam_qadad:c=>dsModTowerStorey(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.3),dsD(c.h,3.0),2,c.H,c),
 haraz_stone:c=>dsModTowerStorey(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.3),dsD(c.h,3.0),0,c.H,c),
 zabur_earth:c=>dsSolidTier(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,0),dsD(c.h,3.1),{mk:'banco',madamik:true}),
 wadi_rubble_banco:c=>dsSolidTier(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,0),dsD(c.h,3.1),{mk:'rubble'}),
 oasis_lime_banco:c=>dsSolidTier(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,0),dsD(c.h,3.1),{mk:'banco',madamik:true}),
 shurfat_pierced_parapet:c=>dsParapet(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,12),{style:'urban',h:.84}),
 qadad_horned_parapet:c=>dsParapet(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,12),{style:'urban',h:.84,shibam:true}),
 mafraj_belvedere_crown:c=>dsMafraj(dsD(c.x0,-2.5),dsD(c.z0,-3),dsD(c.x1,2.5),dsD(c.z1,1),dsD(c.y,12),{h:3.35,shibam:!!(c.H&&c.H.style.shibam)}),
 pole_earth_parapet:c=>dsParapet(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.3),{style:'village',h:.60}),
 crenel_mud_parapet:c=>dsParapet(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,6.4),{style:'village',h:.64,crenel:true}),
 oasis_dome_and_parapet:c=>dsDome(dsD(c.x,0),dsD(c.y,4.4),dsD(c.z,0),1.65,1.75,{style:'village',col:P('qadadWarm')}),
 ashlar_qamariya_arch:c=>dsModPortal(dsD(c.x,0),dsD(c.y,0),dsD(c.z,3),dsD(c.ry,0),1.25,2.15,c.H,c),
 ablaq_voussoir_arch:c=>dsModPortal(dsD(c.x,0),dsD(c.y,0),dsD(c.z,3),dsD(c.ry,0),1.45,2.25,c.H,c),
 souq_shutter_arcade:c=>dsModSouqFront(dsD(c.x,0),dsD(c.z,3),1.85,2.25,c.H),
 timber_eyebrow_door:c=>dsModPortal(dsD(c.x,0),dsD(c.y,0),dsD(c.z,3),dsD(c.ry,0),1.06,1.95,c.H,c),
 lime_arch_eyebrow_door:c=>dsModPortal(dsD(c.x,0),dsD(c.y,0),dsD(c.z,3),dsD(c.ry,0),1.15,2.00,c.H,c),
 studded_qasr_gate:c=>dsModPortal(dsD(c.x,0),dsD(c.y,0),dsD(c.z,5),dsD(c.ry,0),2.15,2.35,c.H,c),
 qamariya_round_arch:c=>dsModWin(dsD(c.x,0),dsD(c.y,4),dsD(c.z,3),dsD(c.ry,0),.82,1.08,c.H,c),
 qamariya_flanked_lancet:c=>dsModWin(dsD(c.x,0),dsD(c.y,4),dsD(c.z,3),dsD(c.ry,0),1.08,1.12,c.H,{allowFlank:true}),
 haraz_juss_hood_win:c=>dsModWin(dsD(c.x,0),dsD(c.y,4),dsD(c.z,3),dsD(c.ry,0),.84,1.08,c.H,c),
 vil_shutter_eyebrow:c=>dsModWin(dsD(c.x,0),dsD(c.y,1.3),dsD(c.z,3),dsD(c.ry,0),.58,.72,c.H,c),
 vil_deep_reveal_win:c=>dsModWin(dsD(c.x,0),dsD(c.y,1.3),dsD(c.z,3),dsD(c.ry,0),.58,.72,c.H,c),
 oriel_none:()=>{},
 mashrabiya_single:c=>dsMashrabiya(dsD(c.x,0),dsD(c.y,6.5),dsD(c.z,3),dsD(c.ry,0),1.22,1.48,{solid:true}),
 mashrabiya_pair:c=>{
  dsMashrabiya(dsD(c.x,0)-1.8,dsD(c.y,6.5),dsD(c.z,3),dsD(c.ry,0),1.18,1.45,{solid:true});
  dsMashrabiya(dsD(c.x,0)+1.8,dsD(c.y,6.5)+3.0,dsD(c.z,3),dsD(c.ry,0),1.18,1.45,{solid:true});
 },
 corner_two_storey_oriel:c=>dsModCornerOriel(dsD(c.x,4),dsD(c.y,6.5),dsD(c.z,4),1,5.8,c.H),
 juniper_shade_pergola:()=>{},
 juss_chevron:c=>dsJussRing(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.0),{kind:'chevron'}),
 juss_diamond:c=>dsJussRing(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.0),{kind:'diamond'}),
 juss_interlocking:c=>dsJussRing(dsD(c.x0,-3),dsD(c.z0,-3),dsD(c.x1,3),dsD(c.z1,3),dsD(c.y,3.0),{kind:'dentil'}),
 madamik_courses:()=>{},
 qadad_lintel_wash:()=>{},
 qadad_mizab_chute:c=>dsMizab(dsD(c.x,2.5),dsD(c.yTop,12),dsD(c.yBot,.5),dsD(c.z,0),PI*.5,{}),
 twin_mizab_chutes:c=>{
  dsMizab(dsD(c.x,2.5),dsD(c.yTop,12),dsD(c.yBot,.5),dsD(c.z,0),PI*.5,{});
  dsMizab(-dsD(c.x,2.5),dsD(c.yTop,12),dsD(c.yBot,.5),dsD(c.z,0),-PI*.5,{});
 },
 timber_mizab_spout:c=>dsMizab(dsD(c.x,2.5),dsD(c.yTop,3.5),.5,dsD(c.z,0),PI*.5,{wood:true,chute:false}),
 yard_none:()=>{},
 souq_awning_counter:c=>dsModSouqFront(dsD(c.x,0),dsD(c.z,3),1.85,2.25,c.H),
 tabun_roof_oven:()=>{},
 beehive_silos:c=>dsModBeehiveSilo(dsD(c.x,0),dsD(c.z,0),.68,1.08,4.0),
 sablah_beast_trough:()=>{},
 halite_factor_store:()=>{},
 burj_and_well:c=>dsModBurjTower(dsD(c.x,-4),dsD(c.z,4),2.05,1.62,9.8,false)
};

if(typeof module!=='undefined'){
 module.exports={
  DSMOD_DRAW,
  dsDrawGrafts,
  dsModGroundWallMk,
  dsModUpperWallMk,
  dsModFriezeKind,
  dsModPortal,
  dsModWin,
  dsModTowerStorey,
  dsModCornerOriel,
  dsModSkybridge,
  dsModSouqFront,
  dsModBeehiveSilo,
  dsModBurjTower
 };
}
