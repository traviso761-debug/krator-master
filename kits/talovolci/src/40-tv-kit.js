/* prefix: tv */
// ================================================================= TALOVOLCI ARCHITECTURAL TOOLKIT
// Cloud Giant clearances (3.25 m doors, >= 3.8 m vaults), Gaulish hollow 16-gon roundhouses with steep conical thatch roofs
// & smoke-hoods, murus gallicus timber-laced stone ramparts, and Gallo-Izani sandstone/brick-band arcades & pantile roofs.

function tvWireOpeningMats(){
 if(typeof MAT==='undefined'||typeof KMAT==='undefined'||KMAT.mode!=='lib')return;
 const rm=MAT.room,rt=SV_LIBTEX.room||SV_LIBTEX.daub,rl=KMAT.packed(KIT.pack,SV_LIB.room||'daub');
 if(rm&&rt&&rl){
  TILE.room=rl.scale[0];
  rm.map=rt.map;
  rm.normalMap=rt.normalMap||null;
  rm.roughnessMap=rt.roughnessMap||null;
  if(rm.normalMap){const ns=rl.normalScale==null?1:rl.normalScale;rm.normalScale.set(ns,ns);}
  rm.userData.lib=rl;
  matHook(rm,'lib'+KMAT.libKey(rl),sh=>KMAT.libHooks(sh,rl));
 }
 if(typeof svHwMat==='function'){
  const hw=svHwMat(),ht=SV_LIBTEX.bronzeCast,hl=KMAT.packed(KIT.pack,'bronzeCast');
  if(hw&&ht&&hl){
   hw.map=ht.map;
   hw.normalMap=ht.normalMap||null;
   hw.roughnessMap=ht.roughnessMap||null;
   if(hw.normalMap){const ns=hl.normalScale==null?1:hl.normalScale;hw.normalScale.set(ns,ns);}
   hw.roughness=.36;
   hw.metalness=.72;
   hw.userData.lib=hl;
   matHook(hw,'lib'+KMAT.libKey(hl),sh=>KMAT.libHooks(sh,hl));
  }
 }
}
tvWireOpeningMats();

function tvBindRec(d){
 if(!CURREC||!d)return;
 CURREC.giant=d.giant==null?true:!!d.giant;
 CURREC.solidMarker=!!d.solidMarker;
 CURREC.vaultH=d.vaultH==null?TV_GIANT_VAULT:d.vaultH;
 CURREC.walkTargets=[];
 CURREC.sockets=[];
}

function tvWalkTarget(name,x,y,z,o){
 if(!CURREC||PLACE_DRY)return;
 const opt=o||{};
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 if(!CURREC.walkTargets)CURREC.walkTargets=[];
 CURREC.walkTargets.push({name,x:p.x,y:p.y,z:p.z,outside:!!opt.outside});
}

const tvWM=new THREE.Matrix4(),tvWP=new THREE.Vector3(),tvWQ=new THREE.Quaternion(),tvWS=new THREE.Vector3();
function tvWalkPier(cx,y0,cz,w,h,d){
 if((typeof WKOFF!=='undefined'&&WKOFF)||PLACE_DRY||typeof KWALK==='undefined'||typeof KWALKBOX==='undefined'||!CURREC||CURREC.cls!=='building')return;
 tvWM.compose(tvWP.set(cx,y0+h*.5,cz),tvWQ.identity(),tvWS.set(w,h,d));
 tvWM.premultiply(CM);
 KWALKBOX.add(KWALK,tvWM.elements,{tag:'box:'+CURKEY});
}

function tvLamp(x,y,z,big){
 if(PLACE_DRY)return;
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 const c=hc(0xffb858);
 HALOS.push({x:p.x,y:p.y,z:p.z,r:c.r,g:c.g,b:c.b,big:!!big});
}

/* Rectangular stone plinth (granite drystone for Gaulish, coursed sandstone ashlar for Gallo-Izani) + walkable flagstone slab */
function tvPlinth(w,d,h,o){
 const opt=o||{};
 if(h<=.04)return;
 const iz=opt.style==='izani';
 const mk=iz?'ashlar':(opt.mk||'granite');
 const col=iz?P('ashlarShade'):P(mk==='basalt'?'basalt':'granite');
 svNoWalk(()=>{
  box(mk,0,0,0,w+.24,h*.45,d+.24,iz?P('chiselled'):P('rubble'));
  box(mk,0,h*.42,0,w+.08,h*.58,d+.08,col);
 });
 /* Walkable interior/porch floor slab */
 box('paving',0,0,0,w,h,d,iz?P('mosaic'):P('paving'));
}

/* 16-sided circular Gaulish roundhouse stone plinth + walkable polygonal floor */
function tvRoundPlinth(R,h,o){
 const opt=o||{};
 const sides=opt.sides==null?16:opt.sides;
 const iz=opt.style==='izani';
 svNoWalk(()=>{
  cyl(iz?'ashlar':'rubble',0,0,0,R+.26,h*.48,iz?P('ashlarShade'):P('rubble'),sides,R+.14,false);
  cyl(iz?'ashlar':'granite',0,h*.45,0,R+.12,h*.55,iz?P('ashlar'):P('granite'),sides,R+.04,false);
 });
 /* Walkable floor slab covering the interior circle cleanly */
 const sIn=R*1.42;
 box('paving',0,0,0,sIn,h,sIn,iz?P('mosaic'):P('paving'));
 W(0,0,0,PI*.25,()=>box('paving',0,0,0,sIn,h,sIn,iz?P('mosaic'):P('paving')));
}

/* Cloud Giant stone or oak stair (>= 2.2 m wide) */
function tvStair(x,z,y0,y1,yaw,o){
 const opt=o||{};
 if(y1-y0<=.05)return null;
 const w=Math.max(TV_STAIR_MIN_W,opt.w==null?2.4:opt.w);
 const run=opt.run==null?Math.max(1.1,(y1-y0)*1.65):opt.run;
 return svStair(x,z,y0,y1,yaw==null?PI:yaw,{
  w,run,style:'solid',mk:opt.mk||'granite',col:opt.col==null?P('granite'):opt.col
 });
}

/* Cloud Giant operable doorway (default clear height 3.25 m >= 3.0 m) with Ogham-notched jambs & clockwise spiral lintel */
function tvPortal(x,y0,z,yaw,w,h,o){
 const opt=o||{};
 const dw=w==null?1.85:w;
 const dh=Math.max(TV_GIANT_MIN_DOOR,h==null?TV_GIANT_DOOR:h);
 const iz=opt.style==='izani';
 const jMk=iz?'ashlar':'carvedWood';
 const jCol=iz?P('ashlar'):P('oakDark');
 W(x,y0,z,yaw==null?0:yaw,()=>{
  svNoWalk(()=>{
   for(const sx of [-1,1]){
    box(jMk,sx*(dw*.5+.14),0,0,.28,dh+.18,.38,jCol);
    /* Ogham edge-notches along front jamb arrises */
    for(let k=0;k<4;k++){
     box('bronze',sx*(dw*.5+.14),.65+k*.58,.20,.12,.018,.02,P('bronze'));
    }
   }
   /* Carved lintel beam/architrave + clockwise spiral or triskele boss */
   box(jMk,0,dh,0,dw+.68,.34,.44,iz?P('marble'):P('oak'));
   if(iz){
    box('brickBand',0,dh+.34,0,dw+.80,.14,.48,P('brickBand'));
    tvTriskeleBoss(0,dh+.17,.23,0,.20,{mk:'bronze'});
   }else{
    box('ogham',0,dh+.34,0,dw+.74,.12,.46,P('weld'));
    tvSpiralBoss(0,dh+.17,.23,0,.18,{mk:'bronze',hand:opt.hand==null?1:opt.hand});
   }
  });
  svLeaf(0,0,.02,0,dw,dh,{
   pair:dw>=1.75,
   style:opt.doorStyle||(iz?'panelled':'banded'),
   mk:opt.doorMk||'oak',
   col:opt.doorCol==null?P('oak'):opt.doorCol,
   locked:!!opt.locked,
   open:opt.open==null?0:opt.open,
   name:opt.name||'giant-door'
  });
  door(0,0,.22,0,dw,dh,true);
 });
}

/* Transparent glazed / horn-pane window inside a wall cutout (zero dark voids, zero opaque backing) */
function tvDressWindow(op,t){
 const w=op.w,h=op.h,iz=op.style==='izani';
 const fMk=iz?'ashlar':'oak';
 const fCol=iz?P('ashlar'):P('oakDark');
 W(op.x,op.y,0,0,()=>{
  svNoWalk(()=>{
   box(fMk,0,0,0,w+.16,.11,t+.10,fCol);
   box(fMk,-w*.5+.04,.08,0,.09,h-.16,t+.06,fCol);
   box(fMk,w*.5-.04,.08,0,.09,h-.16,t+.06,fCol);
   box(fMk,0,h-.10,0,w+.20,.16,t+.10,iz?P('brickBand'):P('oak'));
   if(w>=.72){
    pole(iz?'bronze':'oak',[0,.08,0],[0,h-.10,0],.022,iz?P('bronze'):P('oakDark'),6);
   }
  });
  svPane(0,.08,.01,0,Math.max(.18,w-.16),Math.max(.22,h-.18),{
   kind:op.glassKind||'amber',
   solid:false
  });
  windowAt(0,0,t*.5,0,w,h,op.y);
 });
}

/* Coursed hollow wall along local X [-L/2..L/2] from y0 to y0+h:
   modes: 'daub' (half-timber + golden clay daub), 'murus' (murus gallicus stone + oak tie-beam headers + iron spikes),
          'basalt' (Godstep coursed basalt), 'izani' (Gallo-Izani sandstone ashlar + terracotta opus vittatum brick bands) */
function tvWall(L,y0,h,opens,o){
 const opt=o||{};
 const mode=opt.mode||'daub';
 const t=opt.t==null?(mode==='murus'?.68:.44):opt.t;
 const ops=(opens||[]).slice().sort((a,b)=>a.x-b.x);
 const nc=Math.max(3,Math.round(h/(mode==='izani'?.42:.52)));
 const ch=h/nc;
 const xMin=-L*.5,xMax=L*.5;

 for(let c=0;c<nc;c++){
  const cy0=y0+c*ch,cy1=cy0+ch;
  let mk='daub',col=P('daub'),dz=0;
  if(mode==='daub'){
   if(c===0){mk='granite';col=P('granite');dz=.02;}
   else if(c===nc-1){mk='oak';col=P('oakDark');dz=.02;}
   else{mk='daub';col=P('daub');}
  }else if(mode==='murus'){
   mk=c%2===0?'granite':'rubble';
   col=P(c%2===0?'granite':'rubble');
  }else if(mode==='basalt'){
   mk=c===nc-1?'granite':(c%3===1?'rubble':'basalt');
   col=P(c===nc-1?'granite':'basalt');
  }else if(mode==='izani'){
   if(c%4===2){mk='brickBand';col=P('brickBand');dz=.012;}
   else if(c===nc-1){mk='chiselled';col=P('marble');dz=.028;}
   else{mk='ashlar';col=P('ashlar');}
  }
  let curX=xMin;
  for(const op of ops){
   const oy0=op.y,oy1=op.y+op.h;
   if(cy1<=oy0+.002||cy0>=oy1-.002)continue;
   const ox0=Math.max(xMin,op.x-op.w*.5),ox1=Math.min(xMax,op.x+op.w*.5);
   if(ox0>curX+.02){
    const segW=ox0-curX;
    svNoWalk(()=>box(mk,curX+segW*.5,cy0,0,segW,ch,t+dz,col));
   }
   curX=Math.max(curX,ox1);
  }
  if(xMax>curX+.02){
   const segW=xMax-curX;
   svNoWalk(()=>box(mk,curX+segW*.5,cy0,0,segW,ch,t+dz,col));
  }
  /* Murus gallicus cross-timber oak headers & iron spike bosses on alternate courses */
  if(mode==='murus'&&c>0&&c<nc-1&&c%2===1){
   const step=1.35,nH=Math.max(2,Math.floor((L-.8)/step));
   for(let i=0;i<=nH;i++){
    const hx=-L*.5+.4+i*((L-.8)/Math.max(1,nH));
    const hitOp=ops.some(op=>cy1>op.y&&cy0<op.y+op.h&&Math.abs(hx-op.x)<op.w*.5+.22);
    if(hitOp)continue;
    svNoWalk(()=>{
     box('endgrain',hx,cy0+ch*.28,0,.20,.20,t+.14,P('oakDark'));
     box('iron',hx,cy0+ch*.34,(t+.16)*.5,.05,.05,.04,P('iron'));
     box('iron',hx,cy0+ch*.34,-(t+.16)*.5,.05,.05,.04,P('iron'));
    });
   }
  }
 }
 /* Half-timber oak studs on 'daub' walls */
 if(mode==='daub'){
  const nS=Math.max(2,Math.round(L/2.1));
  for(let i=0;i<=nS;i++){
   const sx=xMin+i*(L/nS);
   const hitOp=ops.some(op=>Math.abs(sx-op.x)<op.w*.5+.08);
   if(hitOp)continue;
   svNoWalk(()=>box('oak',sx,y0+ch,0,.13,Math.max(.2,h-ch),t+.04,P('oakDark')));
  }
 }
 for(const op of ops){
  if(op.kind==='window')tvDressWindow(Object.assign({style:mode==='izani'?'izani':'gaulish'},op),t);
 }
 /* Structural KWALKBOX wall piers between full-height door openings */
 const doorOps=ops.filter(op=>op.y<=y0+.55).sort((a,b)=>a.x-b.x);
 if(!opt.noWalk){
  let wx=xMin;
  for(const op of doorOps){
   const ox0=Math.max(xMin,op.x-op.w*.5),ox1=Math.min(xMax,op.x+op.w*.5);
   if(ox0>wx+.08){
    const pw=ox0-wx;
    tvWalkPier(wx+pw*.5,y0+.02,0,pw,Math.max(.9,h-.04),t*.78);
   }
   wx=Math.max(wx,ox1);
  }
  if(xMax>wx+.08){
   const pw=xMax-wx;
   tvWalkPier(wx+pw*.5,y0+.02,0,pw,Math.max(.9,h-.04),t*.78);
  }
 }
}

/* Hollow 4-wall rectangular shell */
function tvHollowBox(w,d,y0,h,o){
 const opt=o||{};
 const t=opt.t==null?.44:opt.t;
 const mode=opt.mode||'daub';
 W(0,0,d*.5-t*.5,0,()=>tvWall(w,y0,h,opt.front||[],{t,mode,noWalk:opt.noWalk}));
 W(0,0,-d*.5+t*.5,PI,()=>tvWall(w,y0,h,opt.back||[],{t,mode,noWalk:opt.noWalk}));
 W(-w*.5+t*.5,0,0,-PI*.5,()=>tvWall(d-t*1.9,y0,h,opt.left||[],{t,mode,noWalk:opt.noWalk}));
 W(w*.5-t*.5,0,0,PI*.5,()=>tvWall(d-t*1.9,y0,h,opt.right||[],{t,mode,noWalk:opt.noWalk}));
 /* Corner quoins / oak corner posts */
 const qMk=mode==='izani'?'marble':(mode==='daub'?'oak':'granite');
 const qCol=mode==='izani'?P('marble'):(mode==='daub'?P('oakDark'):P('granite'));
 svNoWalk(()=>{
  for(const sx of [-1,1])for(const sz of [-1,1]){
   box(qMk,sx*(w*.5-.12),y0,sz*(d*.5-.12),.28,h,.28,qCol);
  }
 });
}

/* Hollow 16-sided circular Gaulish roundhouse / Gallo-Izani rotunda shell:
   facet 0 faces +Z (front entrance portal); side/rear facets carry real glazed windows */
function tvHollowRound(R,y0,h,o){
 const opt=o||{};
 const sides=opt.sides==null?16:opt.sides;
 const mode=opt.mode||'daub';
 const t=opt.t==null?.42:opt.t;
 const doorW=opt.doorW==null?1.88:opt.doorW;
 const doorH=Math.max(TV_GIANT_MIN_DOOR,opt.doorH==null?TV_GIANT_DOOR:opt.doorH);
 const winIndices=opt.winFacets||[3,6,10,13];
 const backDoor=!!opt.backDoor;
 const chord=2*R*Math.sin(PI/sides)+.06;
 const apothem=R*Math.cos(PI/sides);

 for(let i=0;i<sides;i++){
  const ang=i*(TAU/sides);
  const cx=Math.sin(ang)*(apothem-t*.45);
  const cz=Math.cos(ang)*(apothem-t*.45);
  W(cx,0,cz,ang,()=>{
   if(i===0){
    const dw=Math.min(doorW,chord*1.55);
    /* If door spans wider than one chord, lintel over the front bay */
    if(h>doorH+.12){
     svNoWalk(()=>box(mode==='izani'?'ashlar':'oak',0,y0+doorH,0,Math.max(chord,dw+.2),h-doorH,t,mode==='izani'?P('ashlar'):P('oakDark')));
    }
    tvPortal(0,y0,t*.35,0,doorW,doorH,{
     style:mode==='izani'?'izani':'gaulish',
     hand:opt.hand,
     name:opt.doorName||'roundhouse-door'
    });
   }else if(backDoor&&i===sides/2){
    if(h>doorH+.12){
     svNoWalk(()=>box(mode==='izani'?'ashlar':'oak',0,y0+doorH,0,chord,h-doorH,t,mode==='izani'?P('ashlar'):P('oakDark')));
    }
    tvPortal(0,y0,t*.35,0,Math.min(1.65,chord-.18),doorH,{style:mode==='izani'?'izani':'gaulish',name:'rear-door'});
   }else if((i===1||i===sides-1)&&doorW>chord-.16){
    /* Trim adjacent chord edges cleanly around wide Giant roundhouse portal */
    const trim=(doorW-(chord-.24))*.5;
    const rem=Math.max(.22,chord-trim);
    const shift=(i===1?1:-1)*(trim*.5);
    W(shift,0,0,0,()=>tvWall(rem,y0,h,[],{t,mode}));
   }else{
    const hasWin=winIndices.indexOf(i)>=0;
    const ops=hasWin?[{
     x:0,y:y0+Math.min(1.35,h*.34),w:Math.min(.88,chord*.52),h:Math.min(1.32,h*.42),
     kind:'window',glassKind:opt.glassKind||'amber'
    }]:[];
    tvWall(chord,y0,h,ops,{t,mode});
   }
  });
 }
 /* Interior ring of Giant oak roof-posts leaving the central hearth wide open */
 if(opt.posts!==false&&R>=4.6){
  const pR=R*.58,nP=8;
  svNoWalk(()=>{
   for(let k=0;k<nP;k++){
    const a=(k+.5)*(TAU/nP);
    cyl('oak',Math.sin(a)*pR,y0,Math.cos(a)*pR,.14,h+.45,P('oakDark'),10,.12,false);
   }
   ring('oak',0,y0+h-.12,0,pR,.11,P('oak'),PI*.5,0,0,16);
  });
 }
}

/* Steep conical Gaulish thatch / turf / Gallo-Izani pantile roof with gabled entrance porch, smoke-hood & clockwise spiral finial */
function tvConicalRoof(R,y0,roofH,o){
 const opt=o||{};
 const sides=opt.sides==null?16:opt.sides;
 const mk=opt.mk||'thatch';
 const col=opt.col==null?P(mk==='pantile'?'pantile':(mk==='slate'?'slate':(mk==='turf'?'turf':'thatch'))):opt.col;
 const eaveR=R+(opt.overhang==null?.68:opt.overhang);
 svNoWalk(()=>{
  /* Tiered conical thatch/tile courses with generous vertical overlap so zero sky seam shows */
  cyl(mk,0,y0-.14,0,eaveR,.28,mk==='thatch'?P('thatchMoss'):col,sides,eaveR-.12,false);
  cyl(mk,0,y0+.10,0,eaveR-.12,roofH*.48,col,sides,eaveR*.54,false);
  cone(mk,0,y0+.08+roofH*.48,0,eaveR*.56,roofH*.52,col,sides);
  /* Radiating oak rafter tails around the eave soffit */
  for(let i=0;i<sides;i++){
   const a=i*(TAU/sides);
   pole('oak',[Math.sin(a)*(R-.15),y0+.06,Math.cos(a)*(R-.15)],[Math.sin(a)*(eaveR+.08),y0-.16,Math.cos(a)*(eaveR+.08)],.055,P('oakDark'),6);
  }
  /* Apex smoke-vent collar & cast-bronze clockwise spirla finial */
  const topY=y0+roofH;
  cyl('oak',0,topY-.32,0,.56,.34,P('oakDark'),10,.44,false);
  cone('bronze',0,topY+.02,0,.64,.24,P('bronze'),10);
  pole('bronze',[0,topY+.24,0],[0,topY+.88,0],.035,P('bronze'),8);
  tvSpiralBoss(0,topY+.98,0,0,.26,{mk:opt.finialMk||'bronze',hand:opt.hand==null?1:opt.hand,backing:false});
  if(opt.smoke!==false&&typeof addSmoke==='function'){
   const sp=new THREE.Vector3(0,topY+.35,0).applyMatrix4(CM);
   SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.65});
  }
  /* Projecting gabled front porch canopy over +Z doorway */
  if(opt.porch!==false){
   const pw=opt.porchW==null?2.85:opt.porchW;
   const pd=opt.porchD==null?1.45:opt.porchD;
   const py=opt.porchY==null?y0+.35:opt.porchY;
   for(const sx of [-1,1]){
    cyl('carvedWood',sx*(pw*.5-.16),y0-TV_GIANT_VAULT*.02-(opt.postDrop==null?0:opt.postDrop),R+pd-.18,.12,0,P('oakDark'),8,.11,false);
    pole('carvedWood',[sx*(pw*.5-.16),opt.plinthY==null?0:opt.plinthY,R+pd-.18],[sx*(pw*.5-.16),py,R+pd-.18],.11,P('oakDark'),8);
   }
   box('oak',0,py-.10,R+pd*.5-.10,pw,.16,pd+.30,P('oak'));
   /* Extend porch roof depth back into the main cone (-0.42 m) so the porch ridge tucks cleanly into the conical thatch */
   WX(0,py+.06,R+pd*.5-.32,0,0,0,()=>{
    const prd=pd+1.05,ph=.62,ptilt=Math.atan2(ph,pw*.5);
    const pdDrop=.20*(ph/(pw*.5));
    const psl=Math.hypot(pw*.5+.20,ph+pdDrop)+.04;
    for(const sx of [-1,1]){
     WX(sx*(pw*.5+.20)*.5,(ph-pdDrop)*.5,0,0,0,-sx*ptilt,()=>box(mk,0,0,0,psl,.14,prd,col));
    }
    WX(0,0,prd*.5-.18,0,-PI*.5,0,()=>{
     prism('daub',[[-pw*.46,0],[pw*.46,0],[0,ph-.03]],-.09,.09,P('daub'));
    });
    /* Crossed Gaulish horse/boar gable horns with bone tusk-tips + spiral boss on porch gable */
    pole('carvedWood',[-.45,ph-.06,prd*.5-.02],[.22,ph+.48,prd*.5-.02],.042,P('oakPale'),6);
    pole('carvedWood',[.45,ph-.06,prd*.5-.02],[-.22,ph+.48,prd*.5-.02],.042,P('oakPale'),6);
    sph('bone',.24,ph+.50,prd*.5-.02,.038,P('bone'),1,8);
    sph('bone',-.24,ph+.50,prd*.5-.02,.038,P('bone'),1,8);
    tvSpiralBoss(0,ph*.42,prd*.5+.02,0,.17,{mk:'bronze',hand:opt.hand==null?1:opt.hand});
   });
  }
 });
}

/* Lean-to / pentice / portico shed roof sloping smoothly along Z from (zBack, yBack) down to (zFront, yFront) */
function tvLeanToRoof(w,zBack,zFront,yBack,yFront,o){
 const opt=o||{};
 const mk=opt.mk||'pantile';
 const col=opt.col==null?P(mk):opt.col;
 const th=opt.th==null?.16:opt.th;
 const eave=opt.eave==null?.38:opt.eave;
 const backPad=.08;
 const x=opt.x==null?0:opt.x;
 const dz=zFront-zBack,dy=yBack-yFront;
 const L0=Math.hypot(dz,dy);
 const tilt=Math.atan2(dy,dz);
 const span=L0+backPad+eave;
 const sMid=(L0+eave-backPad)*.5;
 const cz=zBack+Math.cos(tilt)*sMid;
 const cy=yBack-Math.sin(tilt)*sMid;
 svNoWalk(()=>{
  WX(x,cy,cz,0,tilt,0,()=>box(mk,0,0,0,w,th,span,col));
 });
}

/* Gabled roof for Gaulish long-halls, murus gatehouses, and Gallo-Izani urban/civic halls (flush triangular prism gable) */
function tvPitchedRoof(w,d,y0,rise,o){
 const opt=o||{};
 const mk=opt.mk||'pantile';
 const col=opt.col==null?P(mk):opt.col;
 const ov=opt.overhang==null?.56:opt.overhang;
 const rd=d+ov*2;
 const halfWall=w*.5;
 const tilt=Math.atan2(rise,halfWall);
 const dropEave=ov*(rise/halfWall);
 const halfSpan=halfWall+ov;
 const slopeLen=Math.hypot(halfSpan,rise+dropEave)+.06;
 svNoWalk(()=>{
  /* Flush triangular prism gable end tympana along +Z and -Z (zero stepped sawtooth spandrels peeking through roof!) */
  const gMk=opt.gableMk||(mk==='pantile'?'ashlar':'daub');
  const gCol=P(gMk==='ashlar'?'ashlar':'daub');
  const bMk=mk==='pantile'?'chiselled':'oak';
  const bCol=mk==='pantile'?P('marble'):P('oakDark');
  for(const sz of [-1,1]){
   const gz=sz*(d*.5-.18);
   WX(0,y0,gz,0,-PI*.5,0,()=>{
    prism(gMk,[[-halfWall+.03,0],[halfWall-.03,0],[0,rise-.03]],-.16,.16,gCol);
   });
   /* Raking bargeboards along both verge edges */
   const bz=sz*(rd*.5-.09);
   for(const sx of [-1,1]){
    beam(bMk,[sx*halfSpan,y0-dropEave+.02,bz],[0,y0+rise+.04,bz],.12,bCol,false,4,.16);
   }
   if(opt.gableSpiral!==false){
    tvSpiralBoss(0,y0+rise*.40,gz+sz*.20,sz>0?0:PI,Math.min(.28,rise*.17),{
     mk:mk==='pantile'?'bronze':'carvedWood',hand:opt.hand==null?1:opt.hand
    });
   }
  }
  /* Left & right sloped roof planes: base-anchored box underside passes strictly through (±w/2, y0) and (0, y0+rise) */
  const midY=y0+(rise-dropEave)*.5;
  for(const sx of [-1,1]){
   WX(sx*halfSpan*.5,midY,0,0,0,-sx*tilt,()=>{
    box(mk,0,0,0,slopeLen,.17,rd,col);
   });
  }
  /* Ridge beam + bronze spiral finials at both gable peaks */
  box(mk==='pantile'?'brickBand':'oak',0,y0+rise+.02,0,.28,.18,rd+.08,mk==='pantile'?P('brickBand'):P('oakDark'));
  for(const sz of [-1,1]){
   pole('bronze',[0,y0+rise+.16,sz*(rd*.5-.14)],[0,y0+rise+.68,sz*(rd*.5-.14)],.032,P('bronze'),8);
   tvSpiralBoss(0,y0+rise+.78,sz*(rd*.5-.14),sz>0?0:PI,.18,{mk:'bronze',hand:opt.hand==null?1:opt.hand,backing:false});
  }
 });
}

/* Gallo-Roman / Izani round-arched stone arcade along local X [-L/2..L/2], strictly contained in y0..y0+h */
function tvIzaniArcade(L,y0,h,bays,o){
 const opt=o||{};
 const n=Math.max(2,bays|0);
 const bayW=L/n;
 const entabH=.32;
 const colH=Math.max(2.30,Math.min(h-1.05,h*.63));
 const spH=Math.max(.55,h-colH-entabH);
 const rIn=Math.max(.32,Math.min((bayW-.54)*.5,spH-.22));
 const rOut=rIn+.18;
 const capY=y0+colH;
 svNoWalk(()=>{
  for(let i=0;i<=n;i++){
   const px=-L*.5+i*bayW;
   box('ashlar',px,y0,0,.46,.32,.46,P('ashlarShade'));
   cyl('marble',px,y0+.32,0,.19,colH-.56,P('marble'),12,.17,false);
   box('chiselled',px,capY-.24,0,.48,.24,.48,P('marble'));
   /* Solid spandrel pier over each column capital between adjacent arch rings */
   const pierW=Math.max(.44,bayW-rOut*2+.06);
   const pShift=i===0?.08:(i===n?-.08:0);
   box('ashlar',px+pShift,capY,0,i===0||i===n?pierW*.68:pierW,spH+.02,.40,P('ashlar'));
  }
  /* Semicircular voussoir arch rings + curved-bottom ashlar spandrel masonry in every bay */
  for(let i=0;i<n;i++){
   const cx=-L*.5+(i+.5)*bayW;
   WX(cx,capY,0,0,-PI*.5,0,()=>{
    sector('brickBand',0,0,rIn,rOut,0,PI,-.23,.23,P('brickBand'),14);
    sector('ashlar',0,0,Math.max(.14,rIn-.05),rIn+.01,0,PI,-.21,.21,P('ashlar'),14);
    const nS=12;
    for(let s=0;s<nS;s++){
     const a0=PI*s/nS,a1=PI*(s+1)/nS;
     const x0=Math.cos(a1)*(rOut-.01),z0=Math.sin(a1)*(rOut-.01);
     const x1=Math.cos(a0)*(rOut-.01),z1=Math.sin(a0)*(rOut-.01);
     if(x1>x0+.005){
      prism('ashlar',[[x0,z0],[x1,z1],[x1,spH+.01],[x0,spH+.01]],-.20,.20,P('ashlar'));
     }
    }
   });
  }
  /* Continuous architrave + opus vittatum terracotta cornice topped strictly at y0 + h */
  box('ashlar',0,y0+h-entabH,0,L+.44,.18,.44,P('ashlar'));
  box('brickBand',0,y0+h-.14,0,L+.50,.14,.48,P('brickBand'));
  for(let i=1;i<n;i++){
   tvSpiralBoss(-L*.5+i*bayW,capY+spH*.56,.22,0,.12,{mk:'bronze',backing:false});
  }
 });
 /* Register column bases as small walk blockers so walkers pass cleanly through every arch bay */
 for(let i=0;i<=n;i++){
  tvWalkPier(-L*.5+i*bayW,y0+.02,0,.44,colH,.44);
 }
}

/* Stone chimney stack with warm hearth smoke */
function tvChimney(x,y0,z,h,o){
 const opt=o||{};
 const iz=opt.style==='izani';
 svNoWalk(()=>{
  box(iz?'brickBand':'granite',x,y0,z,.68,h,.68,P(iz?'brickBand':'granite'));
  box('chiselled',x,y0+h,z,.80,.14,.80,P('ashlarShade'));
  if(typeof SMOKES!=='undefined'){
   const sp=new THREE.Vector3(x,y0+h+.25,z).applyMatrix4(CM);
   SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.55});
  }
 });
}
