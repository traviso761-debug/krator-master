// prefix: pr
// ================================================================= RING SEA PIRATE SETTLEMENTS: 3D ARCHITECTURAL & SALVAGE KIT
// [draw]. Reusable builders combining Ring Sea local materials (coral-rag, basalt/tide-crust, mangrove piles, bamboo,
// pandanus mats, black palm thatch), nautical salvage & old boats (upturned clinker/carvel boat hulls with interior ribs,
// sawn galleon stern-castles, bowsprit lantern booms, ship's-wheel oculi, bronze lantaka swivel guns, patched tanja sails,
// capstans, kedge anchors, Gold-on-Black Hooked-Sun jacks), and Marr, Hykkousoi & Islander motifs.

if(typeof BEVEL_KEYS!=='undefined'){
 BEVEL_KEYS.coral=.04;
 BEVEL_KEYS.cantera=.035;
 BEVEL_KEYS.stone=.035;
}
if(typeof svHwMat==='function'&&typeof MAT!=='undefined'&&MAT.bronze&&MAT.bronze.map){
 const hw=svHwMat();
 hw.map=MAT.bronze.map;
 hw.normalMap=MAT.bronze.normalMap||null;
 hw.roughnessMap=MAT.bronze.roughnessMap||null;
 hw.roughness=.36;
 hw.metalness=.78;
}

function prWalkTarget(name,x,y,z,o){
 if(PLACE_DRY||typeof CURREC==='undefined'||!CURREC)return;
 const opt=o||{};
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 const list=CURREC.walkTargets||(CURREC.walkTargets=[]);
 list.push({name,x:+p.x.toFixed(3),y:+p.y.toFixed(3),z:+p.z.toFixed(3),outside:!!opt.outside});
}

function prWallCol(mk,motif){
 if(mk==='coral')return P('coral');
 if(mk==='crust')return P('tideCrust');
 if(mk==='stone')return P('basalt');
 if(mk==='cantera')return P('marrCantera');
 if(mk==='plaster')return P(motif==='marr'?(rng()<.5?'marrOchre':'marrCoral'):'marrLime');
 if(mk==='hkShell')return P(rng()<.25?'hykCoralPink':'hykShell');
 if(mk==='hkBarn')return P('hykBarnacle');
 if(mk==='hull')return P(motif==='hykkousoi'?'hullBlue':'shipTeak');
 if(mk==='tarred')return P('tarTimber');
 if(mk==='paintFlake')return P(motif==='hykkousoi'?'hullBlue':(motif==='marr'?'marrOchre':'hullTeal'));
 if(mk==='bamboo')return P('bamboo');
 if(mk==='patMat')return P('thatchGold');
 return P('driftPlank');
}

/* Calibrated beach-sand, coral-curb & mooring-bollard lot apron so every building matches declared (w, d) within 3% */
function prLotCurb(lotW,lotD,plinthH,seed,o){
 const opt=o||{};
 const hw=lotW*.5-.14,hd=lotD*.5-.14;
 const curbH=Math.min(.26,Math.max(.14,plinthH*.45));
 /* Walkable ground-level beach-sand slab so KWALK has a y~0 floor even beneath overhanging upper galleries */
 box('sand',0,-.05,0,lotW-.10,.06,lotD-.10,P('beachSand'));
 svNoWalk(()=>{
  /* Back & side weathered coral-and-driftwood boundary curbs */
  box('coral',0,.035,-hd,lotW-.14,curbH,.24,P('coralWeathered'));
  box('coral',-hw,.035,0,.24,curbH,lotD-.44,P('coralWeathered'));
  box('coral',hw,.035,0,.24,curbH,lotD-.44,P('coralWeathered'));
  const gap=opt.frontGap==null?3.8:opt.frontGap;
  const segW=(lotW-.14-gap)*.5;
  if(segW>.4){
   box('coral',-(gap*.5+segW*.5),.035,hd,segW,curbH,.24,P('coralWeathered'));
   box('coral',gap*.5+segW*.5,.035,hd,segW,curbH,.24,P('coralWeathered'));
  }
  /* Four corner tarred ship-timber mooring bitts wrapped with hemp hawser */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   cyl('tarred',sx*hw,.035,sz*hd,.14,curbH+.20,P('tarTimber'),8);
   cyl('rope',sx*hw,curbH+.06,sz*hd,.165,.10,P('ropeHemp'),10);
  }
 });
}

/* Battered coral-rag / volcanic basalt / barnacle-crusted seawall plinth with walkable top slab */
function prPlinth(w,d,h,o){
 const opt=o||{};
 if(h<=.02)return;
 const mk=opt.mk||'coral',col=opt.col||prWallCol(mk,opt.motif);
 const topMk=opt.topMk||'deck',topCol=opt.topCol||P(topMk==='deck'?'deckPlank':'coral');
 const bat=opt.batter==null?Math.min(.28,h*.34):opt.batter;
 const slabH=Math.min(.14,h*.34);
 svNoWalk(()=>{
  const hw=w*.5,hd=d*.5,bw=hw+bat,bd=hd+bat,sh=Math.max(.04,h-slabH);
  psurf(mk,(u,v)=>[lerp(-bw,bw,u)*lerp(1,hw/bw,v),v*sh,lerp(bd,hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,-bw,u)*lerp(1,hw/bw,v),v*sh,lerp(-bd,-hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,hw,v),v*sh,lerp(bd,-bd,u)*lerp(1,hd/bd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(-bw,-hw,v),v*sh,lerp(-bd,bd,u)*lerp(1,hd/bd,v)],2,1,col);
  /* Dark tide-crust & barnacle skirt band at the foot */
  box('crust',0,.02,0,w+bat*1.6,.10,d+bat*1.6,P('tideCrust'));
  if(opt.barnacles){
   for(let i=0;i<6;i++){
    const ang=(i+.35)*(TAU/6),rx=(hw+bat*.5)*Math.cos(ang),rz=(hd+bat*.5)*Math.sin(ang);
    cone('hkBarn',rx,.02,rz,.22,.20,P('hykBarnacle'),7);
   }
  }
 });
 /* Walkable floor slab read by KWALKBOX */
 box(topMk,0,h-slabH,0,w,slabH,d,topCol);
}

/* Navigable ship-companionway / beach stair flight (riser <= 0.19 m, going >= 0.27 m) */
function prNavStair(x0,y0,z0,x1,y1,z1,w,o){
 const opt=o||{};
 const rise=y1-y0,absRise=Math.abs(rise);
 if(absRise<.06)return;
 const n=Math.max(2,Math.ceil(absRise/.185));
 const dx=(x1-x0)/n,dz=(z1-z0)/n,dy=rise/n;
 const len=Math.hypot(x1-x0,z1-z0),yaw=Math.atan2(x1-x0,z1-z0);
 const stepD=Math.max(.27,len/n*1.04);
 for(let i=0;i<n;i++){
  const sx=x0+dx*(i+.5),sz=z0+dz*(i+.5),sy=y0+dy*(i+1);
  W(sx,0,sz,yaw,()=>{
   /* Solid step column down to ground/deck for clean visual & KWALKBOX stepping */
   box('deck',0,sy-.08,0,w,.08,stepD,P('deckPlank'));
  });
 }
 svNoWalk(()=>{
  W(0,0,0,0,()=>{
   const nx=-Math.cos(yaw),nz=Math.sin(yaw);
   for(const s of[-1,1]){
    const ox=nx*s*(w*.5-.05),oz=nz*s*(w*.5-.05);
    beam('tarred',[x0+ox,y0+.04,z0+oz],[x1+ox,y1-.04,z1+oz],.09,P('tarTimber'));
    if(opt.rail!==false){
     beam('tarred',[x0+ox,y0,z0+oz],[x0+ox,y0+.92,z0+oz],.06,P('tarTimber'));
     beam('tarred',[x1+ox,y1,z1+oz],[x1+ox,y1+.92,z1+oz],.06,P('tarTimber'));
     beam('rope',[x0+ox,y0+.88,z0+oz],[x1+ox,y1+.88,z1+oz],.035,P('ropeHemp'),true,6);
    }
   }
  });
 });
}

/* Tidewater mangrove & tarred ship-timber pile deck with outrigger cross-beams & navigable front steps */
function prPileDeck(w,d,h,o){
 const opt=o||{};
 const nx=Math.max(2,Math.round(w/2.8))+1,nz=Math.max(2,Math.round(d/2.8))+1;
 svNoWalk(()=>{
  for(let ix=0;ix<nx;ix++){
   const px=lerp(-w*.5+.22,w*.5-.22,ix/(nx-1));
   for(let iz=0;iz<nz;iz++){
    const pz=lerp(-d*.5+.22,d*.5-.22,iz/(nz-1));
    cyl('tarred',px,0,pz,.12,h-.06,P('tarTimber'),8);
    if((ix===0||ix===nx-1)&&(iz===0||iz===nz-1)){
     cyl('hkBarn',px,.02,pz,.16,Math.min(.24,h*.35),P('hykBarnacle'),7);
    }
   }
  }
  /* Diagonal salvage X-braces + projecting bamboo/teak outrigger aka cross-beams */
  beam('tarred',[-w*.5+.25,.08,d*.5-.25],[w*.5-.25,h-.14,d*.5-.25],.07,P('tarTimber'));
  beam('tarred',[w*.5-.25,.08,-d*.5+.25],[-w*.5+.25,h-.14,-d*.5+.25],.07,P('tarTimber'));
  const outExt=opt.outrigger?0.34:0.12;
  for(let iz=0;iz<nz;iz++){
   const pz=lerp(-d*.5+.28,d*.5-.28,iz/(nz-1));
   box('wood',0,h-.18,pz,w+outExt*2,.11,.12,P('shipTeak'));
   if(opt.outrigger&&(iz===0||iz===nz-1)){
    for(const sx of[-1,1]){
     box('rope',sx*(w*.5+.04),h-.20,pz,.16,.15,.16,P('ropeHemp'));
    }
   }
  }
  if(opt.outrigger){
   for(const sx of[-1,1]){
    beam('bamboo',[sx*(w*.5+outExt-.06),h-.12,-d*.5-.08],[sx*(w*.5+outExt-.06),h-.12,d*.5+.08],.065,P('bamboo'),true,8);
   }
  }
 });
 /* Walkable plank deck slab */
 box('deck',0,h-.10,0,w,.10,d,P('deckPlank'));
 if(opt.frontStair!==false){
  const sx=opt.stairX==null?0:opt.stairX;
  const run=Math.max(.85,Math.ceil(h/.18)*.28);
  const zEdge=d*.5;
  prNavStair(sx,0,zEdge+run,sx,h,zEdge-.04,(opt.stairW == null ? 1.45 : opt.stairW),{rail:true});
 }
}

/* Gold-on-Black 8-grapnel Hooked-Sun pirate jack emblem (0% English text!) */
function prHookedSunJack(x,y,z,ry,sz,o){
 const opt=o||{};
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   const w=sz*1.18,h=sz;
   box('tarred',0,-h*.5,0,w+.10,h+.10,.05,P('shipTeak'));
   box('sail',0,-h*.5+.04,.025,w,h-.08,.035,P('jackBlack'));
   /* 8 clockwise boarding-grapnel rays alternating gold & crimson */
   const r=sz*.23;
   for(let i=0;i<8;i++){
    const a=i*(PI*.25);
    const c=i%2===0?P('hookedGold'):P('crimsonSash');
    const x1=Math.cos(a)*r*.65,y1=Math.sin(a)*r*.65;
    const x2=Math.cos(a+.32)*r*1.48,y2=Math.sin(a+.32)*r*1.48;
    const x3=Math.cos(a+.66)*r*1.18,y3=Math.sin(a+.66)*r*1.18;
    beam('bronze',[x1,y1,.05],[x2,y2,.055],sz*.032,c);
    beam('bronze',[x2,y2,.055],[x3,y3,.055],sz*.028,c);
   }
   ring('bronze',0,0,.052,r*.68,sz*.042,P('hookedGold'),0,PI*.5,0,16);
  });
 });
}

/* Islander White Moon roundel shield / gable disc (0% English text!) */
function prWhiteMoonDisc(x,y,z,ry,r,o){
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   beam('carved',[0,0,-.02],[0,0,.03],r*1.14,P('islandRed'),true,16);
   beam('medMoon',[0,0,.025],[0,0,.065],r,P('islandMoon'),true,16);
   ring('tarred',0,0,.045,r*1.08,.025,P('jackBlack'),0,PI*.5,0,16);
   for(let i=-2;i<=2;i++){
    box('rope',i*r*.28,-r*1.18,.02,.028,r*.34,.028,P('islandMoon'));
   }
  });
 });
}

/* Salvaged 8-spoke mahogany & brass ship's-wheel circular oculus */
function prShipsWheelOculus(x,y,z,ry,r,o){
 const opt=o||{};
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   ring('hull',0,0,.03,r,.055,P('mahogany'),0,PI*.5,0,20);
   ring('bronze',0,0,.05,r*.28,.035,P('bronzeLantaka'),0,PI*.5,0,14);
   svPane(0,-r*.85,.01,0,r*1.5,r*1.5,{kind:opt.lit?'amber':'sea',solid:false,t:.025});
   for(let i=0;i<8;i++){
    const a=i*(TAU/8);
    /* Spoke + projecting turned helm grip handle */
    beam('wood',[Math.cos(a)*r*.22,Math.sin(a)*r*.22,.045],[Math.cos(a)*r*1.24,Math.sin(a)*r*1.24,.045],.032,P('shipTeak'));
    sph('bronze',Math.cos(a)*r*1.26,Math.sin(a)*r*1.26,.045,.038,P('bronzeLantaka'),1,6);
   }
  });
 });
}

/* Propped ship gunport window with red inner shutter lid & optional swivel muzzle */
function prGunportShutter(x,y,z,ry,w,h,o){
 const opt=o||{};
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   box('tarred',0,-.05,.02,w+.18,.07,.10,P('tarTimber'));
   box('tarred',0,h-.02,.02,w+.18,.07,.10,P('tarTimber'));
   for(const sx of[-1,1])box('tarred',sx*(w*.5+.05),0,.02,.08,h,.10,P('tarTimber'));
   /* Upward-propped red-lined solid gunport shutter lid + rope lanyards (visible from both above and below!) */
   W(0,h-.02,.04,0,()=>{
    const lidD=h*.84;
    box('paintFlake',0,-.08,lidD*.48,w,.045,lidD,P('antifoulRed'),0,.22,0);
    for(const sx of[-.38,.38]){
     beam('rope',[sx*w,.26,.02],[sx*w,-.14,lidD*.88],.018,P('ropeHemp'));
    }
   });
   if(opt.swivel){
    beam('bronze',[0,h*.28,-.06],[0,h*.34,.36],.052,P('bronzeLantaka'));
    ring('bronze',0,h*.34,.36,.062,.02,P('verdigris'),0,PI*.5,0,10);
   }
  });
 });
}

/* Bronze sea-dragon lantaka swivel cannon on iron deck-fork */
function prLantakaSwivel(x,y,z,ry,o){
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   cyl('tarred',0,0,0,.09,.48,P('tarTimber'),8);
   for(const sx of[-1,1])beam('iron',[0,.44,0],[sx*.09,.62,0],.028,P('iron'));
   /* Tapered bronze barrel + flared muzzle + monkey-tail tiller */
   beam('bronze',[0,.60,-.38],[0,.66,.56],.062,P('bronzeLantaka'),true,8,.042);
   ring('bronze',0,.66,.56,.068,.024,P('bronzeLantaka'),0,PI*.5,0,10);
   sph('bronze',0,.59,-.40,.06,P('bronzeLantaka'),1,7);
   beam('wood',[0,.59,-.40],[0,.46,-.74],.032,P('shipTeak'));
  });
 });
}

/* Projecting raked ship bowsprit / cargo boom with pulley block & hooded sulfur storm-lantern */
function prBowspritBoom(x,y,z,ry,len,o){
 const opt=o||{};
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   const tipY=len*.28,tipZ=len;
   beam('hull',[0,0,-.25],[0,tipY,tipZ],.15,P('shipTeak'),true,8,.085);
   /* Iron gammoning collar & bobstay hawser */
   box('iron',0,.02,.12,.22,.22,.10,P('iron'));
   beam('rope',[0,-.55,.08],[0,tipY-.04,tipZ*.88],.026,P('ropeTar'),true,6);
   /* Pulley block & hanging hooded wrecker/storm lantern */
   const lz=tipZ*.82,ly=tipY*.82;
   box('wood',0,ly-.16,lz,.12,.14,.09,P('tarTimber'));
   beam('iron',[0,ly-.16,lz],[0,ly-.52,lz],.018,P('iron'));
   cyl('rust',0,ly-.78,lz,.12,.24,P('rust'),10);
   cone('iron',0,ly-.54,lz,.16,.12,P('iron'),10);
   const lit=!!opt.lit;
   const col=opt.sulfur?P('sulfurGlow'):P('flame');
   sph(lit?'glow':'bronze',0,ly-.68,lz,.075,lit?col:P('glassAmber'),1,8);
   if(lit)haloAt(0,ly-.68,lz,opt.sulfur?0xf4df42:0xffaa3c,false);
  });
 });
}

/* Catenary patched tanja/lateen/square sailcloth awning on raked mast spars */
function prPatchedSailAwning(x,y,z,ry,w,d,o){
 const opt=o||{};
 const motif=opt.motif||'balanced';
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   const drop=opt.drop==null?.42:opt.drop;
   /* Outrigger / yardarm support spars & rope stays */
   for(const sx of[-1,1]){
    const xk=sx*(w*.5-.08);
    beam('wood',[xk,.18,0],[xk,-drop,d],.065,P('shipTeak'),true,6);
    beam('rope',[xk,.68,.04],[xk,-drop+.04,d*.94],.022,P('ropeHemp'));
   }
   beam('bamboo',[-w*.5-.06,-drop,d],[w*.5+.06,-drop,d],.055,P('bamboo'),true,6);
   const baseCol=motif==='hykkousoi'?P('hykShell'):(motif==='marr'?P('marrOchre'):P('sailCanvas'));
   psurf('sail',(u,v)=>{
    const sag=.16*Math.sin(PI*u)*Math.sin(PI*v);
    return[(u-.5)*w,lerp(.16,-drop,v)-sag,v*d];
   },8,5,baseCol,{up:true});
   /* Stitched coloured canvas salvage patches (purple, cobalt, crimson, tarp) */
   const nPatch=opt.patches==null?2:opt.patches;
   const pCols=['hullPatchPurp','hykCobalt','crimsonSash','tarpOchre'];
   for(let p=0;p<nPatch;p++){
    const u0=.16+p*.34,u1=u0+.24,v0=.22+(p%2)*.26,v1=v0+.32;
    const pc=P(pCols[(p+(opt.seed|0))%pCols.length]);
    psurf('tarp',(u,v)=>{
     const uu=lerp(u0,u1,u),vv=lerp(v0,v1,v);
     const sag=.16*Math.sin(PI*uu)*Math.sin(PI*vv);
     return[(uu-.5)*w,lerp(.16,-drop,vv)-sag+.018,vv*d];
    },3,2,pc,{up:true});
   }
  });
 });
}

/* Salvaged ship capstan & forged kedge anchor yard gear */
function prCapstanRig(x,y,z,o){
 svNoWalk(()=>{
  W(x,y,z,0,()=>{
   cyl('tarred',0,0,0,.38,.10,P('tarTimber'),12);
   lathe('wood',0,0,[[.28,.10],[.21,.42],[.24,.76],[.32,.88]],12,P('shipTeak'));
   cyl('rope',0,.14,0,.25,.28,P('ropeTar'),12);
   for(let i=0;i<4;i++){
    const a=i*(PI*.5)+.35;
    beam('wood',[Math.cos(a)*.12,.80,Math.sin(a)*.12],[Math.cos(a)*.86,.82,Math.sin(a)*.86],.045,P('driftPlank'));
   }
  });
 });
}

function prKedgeAnchor(x,y,z,ry,sc){
 const k=sc==null?1:sc;
 svNoWalk(()=>{
  W(x,y,z,ry,()=>{
   /* Forged iron shank, wooden cross-stock & curved flukes */
   beam('iron',[0,.08,-.58*k],[0,.34,.56*k],.055*k,P('iron'));
   beam('wood',[-.46*k,.32,.42*k],[.46*k,.32,.42*k],.075*k,P('tarTimber'));
   ring('iron',0,.36,.62*k,.11*k,.028*k,P('iron'),0,0,0,10);
   for(const sx of[-1,1]){
    beam('iron',[0,.08,-.56*k],[sx*.38*k,.22,-.32*k],.048*k,P('rust'));
    cone('iron',sx*.40*k,.20,-.28*k,.085*k,.16*k,P('iron'),5);
   }
  });
 });
}

/* Single hollow wall along local X cut cleanly around doors, gunports, shell portholes & windows */
function prWallPanel(L,y0,h,ops,o){
 const opt=o||{};
 const t=opt.t==null?.34:opt.t;
 const mk=opt.mk||'coral',col=opt.col||prWallCol(mk,opt.motif);
 const list=(ops||[]).filter(q=>q&&q.w>0&&q.h>0).slice().sort((a,b)=>a.x-b.x);
 if(!list.length){
  box(mk,0,y0,0,L,h,t,col);
  return;
 }
 let curX=-L*.5;
 const yTop=y0+h;
 for(let i=0;i<list.length;i++){
  const q=list[i];
  const x0=Math.max(-L*.5,q.x-q.w*.5),x1=Math.min(L*.5,q.x+q.w*.5);
  if(x1<=x0+.04)continue;
  if(x0>curX+.04)box(mk,(curX+x0)*.5,y0,0,x0-curX,h,t,col);
  const oy0=Math.max(y0,q.y==null?y0:q.y);
  const oy1=Math.min(yTop,oy0+q.h);
  if(oy0>y0+.04)box(mk,(x0+x1)*.5,y0,0,x1-x0,oy0-y0,t,col);
  if(oy1<yTop-.04)box(mk,(x0+x1)*.5,oy1,0,x1-x0,yTop-oy1,t,col);
  if(q.kind==='window'){
   const ww=x1-x0,wh=oy1-oy0,cx=(x0+x1)*.5;
   windowAt(cx,oy0,t*.5,0,ww,wh,oy0-y0);
   svPane(cx,oy0,0,0,ww,wh,{kind:q.glassKind||'amber',solid:false,t:.028});
   if(q.gunport){
    prGunportShutter(cx,oy0,t*.5,0,ww,wh,{swivel:!!q.swivel});
   }else if(q.shellLip){
    svNoWalk(()=>{
     ring('hkShell',cx,oy0+wh*.5,t*.5+.02,Math.max(ww,wh)*.54,.075,P('hykShell'),0,PI*.5,0,14);
     ring('hkNacre',cx,oy0+wh*.5,t*.5+.04,Math.max(ww,wh)*.46,.032,P('hykNacre'),0,PI*.5,0,14);
    });
   }else if(q.reja){
    svNoWalk(()=>{
     box('cantera',cx,oy0-.07,.03,ww+.20,.08,t+.10,P('marrCantera'));
     box('cantera',cx,oy1,.03,ww+.22,.09,t+.10,P('marrCantera'));
     const nb=Math.max(3,Math.round(ww/.20));
     for(let k=0;k<=nb;k++){
      const bx=x0+k*(ww/nb);
      cyl('iron',bx,oy0-.04,t*.5+.08,.015,wh+.08,P('marrIron'),6);
     }
     box('iron',cx,oy0+.04,t*.5+.08,ww+.06,.03,.12,P('marrIron'));
     box('iron',cx,oy1-.04,t*.5+.08,ww+.06,.03,.12,P('marrIron'));
    });
   }else{
    svNoWalk(()=>{
     box('tarred',cx,oy0-.05,.02,ww+.16,.06,t+.06,P('tarTimber'));
     box('tarred',cx,oy1,.02,ww+.18,.07,t+.06,P('tarTimber'));
    });
   }
  }
  curX=x1;
 }
 if(curX<L*.5-.04)box(mk,(curX+L*.5)*.5,y0,0,L*.5-curX,h,t,col);
}

/* Four-wall hollow room block centred at (0, y0, 0) with ship-timber / coral corner posts */
function prHollowBlock(w,d,y0,h,spec){
 const s=spec||{};
 const t=s.t==null?.34:s.t;
 const mk=s.mk||'coral',col=s.col||prWallCol(mk,s.motif);
 W(0,0,d*.5-t*.5,0,()=>prWallPanel(w,y0,h,s.front,{t,mk,col,motif:s.motif}));
 W(0,0,-d*.5+t*.5,PI,()=>prWallPanel(w,y0,h,s.back,{t,mk,col,motif:s.motif}));
 W(w*.5-t*.5,0,0,PI*.5,()=>prWallPanel(d-t*2,y0,h,s.right,{t,mk,col,motif:s.motif}));
 W(-w*.5+t*.5,0,0,-PI*.5,()=>prWallPanel(d-t*2,y0,h,s.left,{t,mk,col,motif:s.motif}));
 svNoWalk(()=>{
  const qMk=s.quoinMk||(s.motif==='marr'?'cantera':'tarred');
  const qCol=P(qMk==='cantera'?'marrCantera':'tarTimber');
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box(qMk,sx*(w*.5-.08),y0,sz*(d*.5-.08),.20,h,.20,qCol);
  }
  /* Horizontal ship-strake / cornice tie-beam */
  box('tarred',0,y0+h-.10,0,w+.12,.12,d+.12,P('tarTimber'));
 });
 if(s.ceiling){
  box('deck',0,y0+h,0,w+.08,.18,d+.08,P('deckPlank'));
 }
}

/* Culturally distinct front doorway portals + unlocked KDOOR leaf */
function prDoorPortal(x,y0,z,ry,dw,dh,style,o){
 const opt=o||{};
 W(x,y0,z,ry,()=>{
  door(0,0,.04,0,dw,dh);
  if(opt.leaf!==false){
   svLeaf(0,0,.02,0,dw-.10,dh-.06,'wood',P(style==='iron_vault_hatch'?'iron':'shipTeak'),{style:'plank',open:opt.open==null?.22:opt.open});
  }
  svNoWalk(()=>{
   if(style==='marr_cantera_azulejo'){
    for(const sx of[-1,1]){
     box('cantera',sx*(dw*.5+.14),0,.05,.24,dh+.12,.22,P('marrCantera'));
     box('azulejo',sx*(dw*.5+.36),0,.04,.22,Math.min(1.15,dh*.52),.08,P('marrLime'));
    }
    box('cantera',0,dh,.06,dw+.62,.26,.26,P('marrCantera'));
    box('zellige',0,dh+.26,.05,dw+.44,.18,.12,P('marrOchre'));
   }else if(style==='hyk_nacre_lip'){
    /* Grown flared shell & mother-of-pearl lip surrounding the portal */
    for(const sx of[-1,1]){
     cyl('hkShell',sx*(dw*.5+.12),0,.06,.18,dh+.08,P('hykShell'),10);
     cyl('hkNacre',sx*(dw*.5+.06),.08,.09,.09,dh-.06,P('hykNacre'),10);
    }
    ring('hkShell',0,dh*.78,.07,dw*.58,.14,P('hykShell'),0,PI*.5,0,14);
    ring('hkAbalone',0,dh*.78,.10,dw*.50,.055,P('hykNacre'),0,PI*.5,0,14);
   }else if(style==='islander_ancestor_posts'){
    /* Red-black-white carved Islander ancestor jambs + white moon lintel */
    for(const sx of[-1,1]){
     box('carved',sx*(dw*.5+.14),0,.06,.22,dh+.22,.22,P('islandRed'));
     box('tarred',sx*(dw*.5+.14),dh*.48,.08,.24,.10,.24,P('jackBlack'));
    }
    box('patGableW',0,dh+.02,.07,dw+.64,.26,.24,P('islandRed'));
    prWhiteMoonDisc(0,dh+.34,.12,0,.22);
   }else if(style==='iron_vault_hatch'){
    for(const sx of[-1,1])box('iron',sx*(dw*.5+.12),0,.05,.20,dh+.14,.20,P('iron'));
    box('rust',0,dh,.06,dw+.52,.24,.22,P('rust'));
   }else{
    /* Default 'ship_bulkhead': heavy tarred ship-knee portal + brass ship's bell */
    for(const sx of[-1,1]){
     box('tarred',sx*(dw*.5+.12),0,.05,.20,dh+.14,.20,P('tarTimber'));
     beam('hull',[sx*(dw*.5+.08),dh-.35,.06],[sx*(dw*.32),dh+.06,.06],.09,P('shipTeak'));
    }
    box('hull',0,dh+.02,.06,dw+.54,.22,.24,P('mahogany'));
    cone('bronze',dw*.5+.26,dh-.28,.16,.09,.14,P('bronzeLantaka'),10);
   }
  });
 });
}

/* ================================================================ SIGNATURE BOAT-HULL & SALVAGE ROOFS */

/* Helper: 4-sided hipped roof skirt from outer eave (w0, d0) at y0 to upper saddle (w1, d1) at y1, 100% outward normals */
function prHipSkirt(mk,w0,d0,y0,w1,d1,y1,col){
 const hw0=w0*.5,hd0=d0*.5,hw1=w1*.5,hd1=d1*.5;
 /* Front (+Z) & Back (-Z) hip slopes */
 psurf(mk,(u,v)=>[(u*2-1)*lerp(hw0,hw1,v),lerp(y0,y1,v),lerp(hd0,hd1,v)],6,2,col,{up:true});
 psurf(mk,(u,v)=>[(1-u*2)*lerp(hw0,hw1,v),lerp(y0,y1,v),lerp(-hd0,-hd1,v)],6,2,col,{up:true});
 /* Right (+X) & Left (-X) hip slopes */
 psurf(mk,(u,v)=>[lerp(hw0,hw1,v),lerp(y0,y1,v),(1-u*2)*lerp(hd0,hd1,v)],6,2,col,{up:true});
 psurf(mk,(u,v)=>[lerp(-hw0,-hw1,v),lerp(y0,y1,v),(u*2-1)*lerp(hd0,hd1,v)],6,2,col,{up:true});
 /* Solid eave fascia box sealing the underside of the overhang */
 box('tarred',0,y0-.04,0,w0,.08,d0,P('tarTimber'));
}

/* Inverted clinker/carvel boat hull roof:
   - Seals 100% of the rectangular wall top (w x d) with an overhanging tarred-timber eave deck & low hipped cradle skirt;
   - Seats a full upturned boat hull (double-layered: outer hull strakes + inner plank lining -> zero backface culling!)
     flush into the cradle with zero gap, matching end transom bulkheads to the exact hull curve, plus interior bent ribs! */
function prInvertedHullRoof(w,d,y0,h,o){
 const opt=o||{};
 const alongX=!!opt.alongX;
 const L=alongX?w:d,B=alongX?d:w;
 const ry=alongX?PI*.5:0;
 const hullCol=opt.col||P(opt.motif==='hykkousoi'?'hullBlue':(opt.antifoul?'antifoulRed':'shipTeak'));
 const innerCol=P('driftPlank');
 const keelCol=P('tarTimber');
 svNoWalk(()=>{
  /* 1. Rectangular eave fascia & low hipped shingle/plank cradle sealing all 4 corners of the rectangular walls below */
  if(!opt.noBaseDeck){
   const skirtMk=opt.skirtMk||'tarred';
   const skirtCol=P(skirtMk==='marrTile'?'marrTile':'tarTimber');
   prHipSkirt(skirtMk,w+.42,d+.42,y0-.04,w*.72,d*.72,y0+h*.22,skirtCol);
   box('deck',0,y0+h*.16,0,w*.74,.08,d*.74,P('tarTimber'));
  }
  W(0,y0,0,ry,()=>{
   const halfL=L*.5+.24,halfB=B*.5+.18;
   const yBase=opt.noBaseDeck?0:h*.14;
   const hHull=h-yBase;
   /* Full-bodied workboat/skiff beam taper so the hull generously covers the cradle */
   const beamAt=u=>{
    const s=Math.sin(PI*clamp(u,.06,.94));
    return halfB*(.68+.32*Math.pow(s,.52));
   };
   const sheerAt=u=>yBase+Math.pow(Math.abs(u-.5)*2,2.4)*hHull*.06;
   const keelAt=u=>{
    const arch=Math.sin(PI*u)*hHull*.06;
    const prow=Math.pow(Math.abs(u-.5)*2,2.2)*hHull*.10;
    return yBase+hHull*.86+arch+prow;
   };
   const profX=(bm,v)=>bm*Math.pow(1-v,.68);
   const profY=(sy,ky,v)=>lerp(sy,ky,Math.pow(v,.76));

   for(const side of[-1,1]){
    /* Outer hull skin: side=-1 has du x dv = (-X, +Y) outward; side=+1 flipped to (+X, +Y) outward */
    psurf('hull',(u,v)=>{
     const bm=beamAt(u),sy=sheerAt(u),ky=keelAt(u);
     return[side*profX(bm,v),profY(sy,ky,v),lerp(-halfL,halfL,u)];
    },14,6,hullCol,side>0?{flip:true}:undefined);
    /* Inner hull plank lining (inset 4 cm, opposite facing) so underside & X-cutaway never backface-cull! */
    psurf('planks',(u,v)=>{
     const bm=Math.max(.2,beamAt(u)-.05),sy=sheerAt(u),ky=keelAt(u)-.05;
     return[side*profX(bm,v),profY(sy,ky,v),lerp(-halfL*.98,halfL*.98,u)];
    },12,5,innerCol,side<0?{flip:true}:undefined);

    /* Gunwale rubbing strake & mid-hull antifouling/gilt wale band */
    const walePts=[],gunPts=[];
    for(let i=0;i<=10;i++){
     const u=i/10,bm=beamAt(u),sy=sheerAt(u),ky=keelAt(u),z=lerp(-halfL,halfL,u);
     gunPts.push([side*bm,sy+.02,z]);
     walePts.push([side*profX(bm,.36),profY(sy,ky,.36),z]);
    }
    for(let i=0;i<10;i++){
     beam('tarred',gunPts[i],gunPts[i+1],.09,keelCol);
     beam('paintFlake',walePts[i],walePts[i+1],.065,P(opt.motif==='hykkousoi'?'hookedGold':'antifoulRed'));
    }
   }
   /* Upturned keel spine + raked stem & sternpost horns */
   for(let i=0;i<10;i++){
    const u0=i/10,u1=(i+1)/10;
    beam('tarred',[0,keelAt(u0)+.03,lerp(-halfL,halfL,u0)],[0,keelAt(u1)+.03,lerp(-halfL,halfL,u1)],.13,keelCol);
   }
   beam('hull',[0,keelAt(.96),halfL*.94],[0,yBase+hHull*1.02,halfL*1.03],.12,P('mahogany'));
   beam('hull',[0,keelAt(.04),-halfL*.94],[0,yBase+hHull*1.00,-halfL*1.03],.12,P('mahogany'));

   /* Exposed bent oak/teak ship-ribs & thwarts inside the upturned hull (visible in X cutaway!) */
   const nRibs=Math.max(4,Math.round(L/1.45));
   for(let r=1;r<nRibs;r++){
    const u=r/nRibs,bm=beamAt(u)-.09,z=lerp(-halfL,halfL,u),ky=keelAt(u)-.09,sy=sheerAt(u)+.02;
    for(const side of[-1,1]){
     const p0=[side*bm,sy,z],p1=[side*profX(bm,.45),profY(sy,ky,.45),z],p2=[0,ky,z];
     beam('wood',p0,p1,.065,P('shipTeak'));
     beam('wood',p1,p2,.065,P('shipTeak'));
    }
    if(r%2===1){
     box('tarred',0,sy+.04,z,bm*1.86,.08,.10,keelCol);
    }
   }
   /* Double-sided end transom bulkheads parameterized with the EXACT same (profX, profY) curve -> 0.000 m gap! */
   for(const [uEnd,sgn] of[[.02,-1],[.98,1]]){
    const bm=beamAt(uEnd),sy=sheerAt(uEnd),ky=keelAt(uEnd),z=lerp(-halfL,halfL,uEnd);
    /* Outer face: du=(+X,0,0), dv=(0,+Y,0) -> du x dv = +Z; flip when sgn < 0 (-Z) */
    psurf('planks',(u,v)=>{
     const wAt=profX(bm,v);
     return[(u*2-1)*wAt,lerp(0,profY(sy,ky,v),v>.02?1:v*50),z];
    },6,5,innerCol,sgn<0?{flip:true}:undefined);
    /* Inner face (inset 4 cm) so cutaway / rear views are solid too */
    psurf('planks',(u,v)=>{
     const wAt=profX(Math.max(.15,bm-.04),v);
     return[(u*2-1)*wAt,lerp(0,profY(sy,ky-.04,v),v>.02?1:v*50),z-sgn*.04];
    },6,5,innerCol,sgn>0?{flip:true}:undefined);
    /* Curved transom frame arch beams along both edges of the bulkhead */
    for(const side of[-1,1]){
     for(let k=0;k<4;k++){
      const v0=k/4,v1=(k+1)/4;
      beam('tarred',[side*profX(bm,v0),profY(sy,ky,v0),z+sgn*.02],[side*profX(bm,v1),profY(sy,ky,v1),z+sgn*.02],.085,keelCol);
     }
    }
   }
  });
 });
}

/* Sawn ship stern-castle / quarter-gallery upper cabin with raked transom windows & stern lanterns */
function prSawnSternCastle(w,d,y0,h,o){
 const opt=o||{};
 const hyk=opt.motif==='hykkousoi';
 const wallMk=hyk?'paintFlake':'hull';
 const wallCol=P(hyk?'hullBlue':'mahogany');
 const trimCol=P(hyk?'hookedGold':'bronzeLantaka');
 /* Hollow habitable cabin body */
 const nWin=Math.max(2,Math.min(4,Math.round((w-1.2)/1.35)));
 const frontOps=[];
 for(let i=0;i<nWin;i++){
  const wx=lerp(-w*.34,w*.34,nWin===1?.5:i/(nWin-1));
  frontOps.push({kind:'window',x:wx,y:y0+.68,w:.76,h:1.08,glassKind:opt.lit?'amber':'sea'});
 }
 const sideOpsL=opt.sideDoor===-1?[{kind:'door',x:0,y:y0,w:1.22,h:2.05}]:[{kind:'window',x:0,y:y0+.78,w:.78,h:.78,gunport:!hyk,shellLip:hyk,glassKind:opt.lit?'amber':'sea'}];
 const sideOpsR=opt.sideDoor===1?[{kind:'door',x:0,y:y0,w:1.22,h:2.05}]:[{kind:'window',x:0,y:y0+.78,w:.78,h:.78,gunport:!hyk,shellLip:hyk,glassKind:opt.lit?'amber':'sea'}];
 prHollowBlock(w,d,y0,h,{
  t:.28,mk:wallMk,col:wallCol,motif:opt.motif,
  front:frontOps,
  back:opt.backDoor?[{kind:'door',x:opt.backDoorX||0,y:y0,w:1.15,h:2.05}]:frontOps,
  left:sideOpsL,right:sideOpsR,ceiling:true
 });
 svNoWalk(()=>{
  /* Canted ship quarter-badges, gilded/bronze taffrail mouldings & poop-deck balustrade */
  const zF=d*.5+.04;
  box('bronze',0,y0+.58,zF,w+.30,.12,.16,trimCol);
  box('bronze',0,y0+h-.14,zF,w+.36,.16,.18,trimCol);
  for(const sx of[-1,1]){
   /* Swept carved quarter-gallery cheek knees */
   beam('hull',[sx*(w*.5+.04),y0,zF-.15],[sx*(w*.5+.18),y0+h,zF+.10],.16,P(hyk?'hookedGold':'mahogany'));
   box('bronze',sx*(w*.5+.08),y0+h*.45,0,.14,.10,d+.20,trimCol);
  }
  /* Poop-deck taffrail posts & rail around flat stern-castles; when hullCapped, lanterns sit on the stern fascia */
  const ryTop=y0+h+.18;
  const lxs=w>=6.2?[-w*.34,0,w*.34]:[-w*.28,w*.28];
  if(!opt.hullCapped){
   for(const sx of[-1,1]){
    beam('wood',[sx*(w*.5-.08),ryTop,-d*.5+.1],[sx*(w*.5-.08),ryTop+.68,-d*.5+.1],.06,trimCol);
    beam('wood',[sx*(w*.5-.08),ryTop,d*.5-.1],[sx*(w*.5-.08),ryTop+.68,d*.5-.1],.06,trimCol);
    box('wood',sx*(w*.5-.08),ryTop+.64,0,.07,.07,d-.16,P(hyk?'hullBlue':'tarTimber'));
   }
   box('wood',0,ryTop+.64,d*.5-.1,w-.12,.07,.07,P(hyk?'hullBlue':'tarTimber'));
   for(const lx of lxs){
    cyl('bronze',lx,ryTop+.68,d*.5-.08,.05,.24,trimCol,8);
    sph(opt.lit?'glow':'bronze',lx,ryTop+1.02,d*.5-.08,.16,opt.lit?P('flame'):P('glassAmber'),1.2,8);
    if(opt.lit)haloAt(lx,ryTop+1.02,d*.5-.08,0xffaa3c,false);
   }
  }else{
   for(const lx of[lxs[0],lxs[lxs.length-1]]){
    beam('bronze',[lx,y0+h-.26,d*.5+.06],[lx,y0+h-.14,d*.5+.34],.04,trimCol);
    sph(opt.lit?'glow':'bronze',lx,y0+h-.02,d*.5+.36,.13,opt.lit?P('flame'):P('glassAmber'),1.15,8);
    if(opt.lit)haloAt(lx,y0+h-.02,d*.5+.36,0xffaa3c,false);
   }
  }
 });
}

/* ================================================================ MARR, HYKKOUSOI & ISLANDER MOTIF BUILDERS */

/* Marr Spanish-Colonial arched coral-and-cantera ground facade + azulejo dado + barrel clay tile hood */
function prMarrArcadeFront(w,y0,h,zFront,doorX,dw,dh,o){
 svNoWalk(()=>{
  W(0,y0,zFront,0,()=>{
   /* Azulejo tile splash dado flanking the arched bays */
   const segL=(w*.5-Math.abs(doorX)-dw*.5-.28);
   if(segL>.45){
    box('azulejo',-(w*.5-segL*.5-.14),.06,.04,segL,.78,.06,P('marrLime'));
    box('azulejo',(w*.5-segL*.5-.14),.06,.04,segL,.78,.06,P('marrLime'));
   }
   /* Sculpted vertical 7-voussoir Spanish-Colonial stone arch springing above the doorway */
   const rArch=dw*.52;
   for(let i=0;i<7;i++){
    const a0=PI*(i/7),a1=PI*((i+1)/7),am=(a0+a1)*.5;
    const vx=doorX+Math.cos(am)*rArch,vy=dh+.06+Math.sin(am)*rArch*.58;
    box('cantera',vx,vy-.08,.09,.22,.18,.14,P('marrCantera'),0,0,am-PI*.5);
   }
   psurf('marrTile',(u,v)=>[(u-.5)*(w+.36),lerp(h+.06,h-.24,v),lerp(.02,.56,v)],6,2,P('marrTile'),{up:true});
  });
 });
}

/* Salvaged New Orleans wrought-iron lacework upper gallery (walkable plank balcony + scroll brackets) */
function prMarrIronGallery(x,y,z,ry,w,d,o){
 W(x,y,z,ry,()=>{
  box('deck',0,-.10,d*.5,w,.10,d,P('deckPlank'));
  svNoWalk(()=>{
   const nBr=Math.max(2,Math.round(w/2.2))+1;
   for(let i=0;i<nBr;i++){
    const bx=lerp(-w*.5+.18,w*.5-.18,i/(nBr-1));
    beam('iron',[bx,-.58,.04],[bx,-.08,d-.08],.045,P('marrIron'));
    cyl('iron',bx,0,d-.06,.024,.94,P('marrIron'),6);
    /* Lacework scroll ring between posts */
    if(i<nBr-1){
     const mx=(bx+lerp(-w*.5+.18,w*.5-.18,(i+1)/(nBr-1)))*.5;
     ring('iron',mx,.46,d-.06,.22,.02,P('marrIron'),0,PI*.5,0,10);
    }
   }
   /* Top & bottom carriage-green wrought-iron rails */
   box('iron',0,.06,d-.06,w,.035,.04,P('marrIron'));
   box('iron',0,.90,d-.06,w,.045,.05,P('marrIron'));
   for(const sx of[-1,1]){
    box('iron',sx*(w*.5-.03),.06,d*.5,.04,.035,d,P('marrIron'));
    box('iron',sx*(w*.5-.03),.90,d*.5,.045,.045,d,P('marrIron'));
    cyl('iron',sx*(w*.5-.03),0,.06,.024,.94,P('marrIron'),6);
   }
   const np=Math.max(6,Math.round(w/.22));
   for(let k=1;k<np;k++){
    cyl('iron',-w*.5+k*(w/np),.06,d-.06,.012,.84,P('marrIron'),5);
   }
  });
 });
}

/* Hykkousoi grown cream shell lens-dome / conch vault with rectangular shell-fillet parapet & outward normals */
function prHykShellVault(w,d,y0,h,o){
 const opt=o||{};
 const rx=w*.48,rz=d*.48;
 const domeCol=P('hykShell');
 svNoWalk(()=>{
  W(0,y0,0,0,()=>{
   /* 1. Sculpted shell-and-coral roof deck & low organic parapet curb covering 100% of the rectangular wall top! */
   box('hkShell',0,-.04,0,w+.28,.14,d+.28,domeCol);
   const pw=w+.24,pd=d+.24,ph=.34;
   box('hkShell',0,.08,pd*.5-.12,pw,ph,.24,domeCol);
   box('hkShell',0,.08,-pd*.5+.12,pw,ph,.24,domeCol);
   box('hkShell',pw*.5-.12,.08,0,.24,ph,pd-.48,domeCol);
   box('hkShell',-pw*.5+.12,.08,0,.24,ph,pd-.48,domeCol);
   /* 2. Convex outward-facing shell dome ({flip:true} makes du x dv strictly +X,+Y,+Z outward!) + inner shell lining */
   psurf('hkShell',(u,v)=>{
    const ang=u*TAU,rad=Math.cos(v*PI*.5);
    const flute=1+.045*Math.cos(ang*10)*(1-v);
    return[Math.cos(ang)*rx*rad*flute,.08+Math.sin(v*PI*.5)*(h-.08),Math.sin(ang)*rz*rad*flute];
   },20,8,domeCol,{flip:true});
   psurf('hkShell',(u,v)=>{
    const ang=u*TAU,rad=Math.cos(v*PI*.5);
    return[Math.cos(ang)*(rx-.06)*rad,.06+Math.sin(v*PI*.5)*(h-.14),Math.sin(ang)*(rz-.06)*rad];
   },16,6,domeCol);
   /* Mother-of-pearl crown collar & sea-glass hammam lenses */
   ring('hkNacre',0,h*.95,0,Math.min(rx,rz)*.24,.065,P('hykNacre'),0,0,0,14);
   for(let i=0;i<6;i++){
    const a=i*(TAU/6)+.25,lr=.64;
    const lx=Math.cos(a)*rx*lr,lz=Math.sin(a)*rz*lr,ly=.08+(h-.08)*.75;
    ring('hkAbalone',lx,ly,lz,.22,.038,P('hykNacre'),-a+PI*.5,PI*.24,0,10);
    sph(opt.lit?'glow':'hkNacre',lx,ly+.02,lz,.15,opt.lit?P('pearlGlow'):P('glassSea'),1,8);
    if(opt.lit&&i%2===0)haloAt(lx,ly+.08,lz,0x82e6dc,false);
   }
   /* Clustered barnacle cones around the shell rim & corners */
   for(let i=0;i<8;i++){
    const a=i*(TAU/8);
    cone('hkBarn',Math.cos(a)*rx*.96,.10,Math.sin(a)*rz*.96,.26,.30,P('hykBarnacle'),7);
   }
   for(const sx of[-1,1])for(const sz of[-1,1]){
    cone('hkBarn',sx*(w*.46),.10,sz*(d*.46),.28,.36,P('hykBarnacle'),7);
   }
  });
 });
}

/* Hykkousoi parabolic sea-beast bone-rib porch arch */
function prHykBoneRibPorch(x,y0,z,w,d,h,o){
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   const nRibs=3;
   for(let r=0;r<nRibs;r++){
    const rz=lerp(0,d,r/(nRibs-1));
    let prev=null;
    for(let k=0;k<=8;k++){
     const u=k/8,px=lerp(-w*.5,w*.5,u),py=h*(1-Math.pow(u*2-1,2));
     const cur=[px,py,rz];
     if(prev)beam('hkBone',prev,cur,.085-.025*Math.abs(u-.5),P('hykBone'),true,7);
     prev=cur;
    }
   }
   /* Stretched translucent/cream shell-sail canopy over the bone ribs */
   psurf('hkShell',(u,v)=>{
    const px=lerp(-w*.48,w*.48,u),py=h*(1-Math.pow(u*2-1,2))+.03;
    return[px,py,v*d];
   },8,3,P('hykShell'),{up:true});
  });
 });
}

/* Islander upswept horned rumah / gonjong saddle roof (double-sided slopes + strictly outward painted gables!) */
function prIslanderGonjongRoof(w,d,y0,h,o){
 const opt=o||{};
 const alongX=opt.alongX!==false;
 const L=alongX?w:d,B=alongX?d:w;
 const ry=alongX?0:PI*.5;
 const thMk=opt.east?'palm':'thatch';
 const thCol=P(opt.east?'thatchGold':'thatchBlack');
 const soffitCol=P('bamboo');
 svNoWalk(()=>{
  W(0,y0,0,ry,()=>{
   const halfL=L*.5+.34,halfB=B*.5+.36;
   const wallHalfL=L*.5,wallHalfB=B*.5;
   box('tarred',0,-.06,0,L+.16,.10,B+.16,P('tarTimber'));
   const ridgeAt=u=>{
    const horn=Math.pow(Math.abs(u-.5)*2,2.25)*(h*.42);
    return h*.58+horn;
   };
   const spanAt=(u,v)=>halfL*(1+.11*v*Math.pow(Math.abs(u-.5)*2,1.5));
   const slopeY=(ryU,v)=>lerp(-.10,ryU,v)-.10*Math.sin(PI*v);

   for(const sz of[-1,1]){
    /* Outer thatch slope (+Y, +-Z outward) */
    psurf(thMk,(u,v)=>{
     const ryU=ridgeAt(u);
     return[(u*2-1)*spanAt(u,v),slopeY(ryU,v),sz*halfB*(1-v)];
    },12,5,thCol,sz<0?{flip:true}:undefined);
    /* Underside bamboo soffit lining (-Y, -+Z) so upswept eaves never backface-cull from below! */
    psurf('bamboo',(u,v)=>{
     const ryU=ridgeAt(u)-.04;
     return[(u*2-1)*spanAt(u,v)*.99,slopeY(ryU,v)-.03,sz*(halfB-.04)*(1-v)];
    },10,4,soffitCol,sz>0?{flip:true}:undefined);
   }
   /* Ridge pole & bargeboards */
   for(let i=0;i<10;i++){
    const u0=i/10,u1=(i+1)/10;
    beam('tarred',[(u0*2-1)*spanAt(u0,1),ridgeAt(u0)+.02,0],[(u1*2-1)*spanAt(u1,1),ridgeAt(u1)+.02,0],.09,P('tarTimber'));
   }
   /* Double-sided painted Islander gable triangles matching exact slopeY & raked horn profile -> ZERO invisible gables! */
   for(const sx of[-1,1]){
    const uEnd=sx<0?0:1,ryEnd=ridgeAt(uEnd),xBase=sx*wallHalfL,xPeak=sx*spanAt(uEnd,1);
    /* du = (0,0,+Z), dv = (sx*dx,+Y,0) -> du x dv points -X! So sx<0 is outward unflipped; sx>0 needs {flip:true}! */
    psurf('patGableW',(u,v)=>{
     const wZ=wallHalfB*(1-v);
     return[lerp(xBase,xPeak,v),lerp(0,ryEnd-.04,v)-.08*Math.sin(PI*v),(u*2-1)*wZ];
    },4,4,P('islandRed'),sx>0?{flip:true}:undefined);
    /* Inner plank backing facing inward for cutaway & overhang views */
    psurf('planks',(u,v)=>{
     const wZ=Math.max(.05,(wallHalfB-.06)*(1-v));
     return[lerp(xBase-sx*.05,xPeak-sx*.05,v),lerp(0,ryEnd-.08,v)-.08*Math.sin(PI*v),(u*2-1)*wZ];
    },4,4,P('driftPlank'),sx<0?{flip:true}:undefined);
    /* Heavy carved gable bargeboards on both slopes + upswept horn finial + White Moon medallion */
    for(const sz of[-1,1]){
     beam('carved',[xBase,0,sz*wallHalfB],[xPeak,ryEnd-.02,0],.095,P('tarTimber'));
    }
    beam('carved',[sx*halfL*.92,ryEnd-.14,0],[xPeak+sx*.18,ryEnd+.22,0],.09,P('tarTimber'));
    prWhiteMoonDisc(lerp(xBase,xPeak,.46),ryEnd*.42,0,sx*PI*.5,.24);
   }
   /* Optional corrugated-iron salvage patches lashed onto poor/pirate thatch */
   if(opt.tinPatch){
    for(const [u0,sz] of[[.22,1],[.68,-1]]){
     psurf('corr',(u,v)=>{
      const uu=u0+u*.20,vv=.18+v*.42,ryU=ridgeAt(uu);
      return[(uu*2-1)*spanAt(uu,vv),slopeY(ryU,vv)+.03,sz*halfB*(1-vv)];
     },3,2,P('corrTin'),sz<0?{flip:true}:undefined);
    }
   }
  });
 });
}

/* Calibrated mast / signal-flagstaff reaching exact targetY so every defBuilding matches declared h within 2% */
function prPeakPennantMast(x,y0,z,targetY,o){
 const opt=o||{};
 const h=targetY-y0;
 if(h<=.08)return;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   cyl('wood',0,0,0,.055,h-.06,P('tarTimber'),8);
   sph('bronze',0,h-.06,0,.06,P('hookedGold'),1,7);
   if(h>=.85){
    const fh=Math.min(.72,h*.48),fw=fh*1.45;
    /* Split-tail corsair pennant + Hooked-Sun / White Moon badge */
    psurf('sail',(u,v)=>[u*fw,h-.12-v*fh,.03*Math.sin(PI*u*2)],5,2,P(opt.hyk?'hykCobalt':'jackBlack'),{up:true});
    ring('bronze',fw*.34,h-.12-fh*.5,.025,fh*.24,.022,P(opt.islander?'islandMoon':'hookedGold'),0,PI*.5,0,12);
   }
  });
 });
}
