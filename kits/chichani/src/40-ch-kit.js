// prefix: ch
// ================================================================= ARCHAIC SHIM & CHICHANI HOMELANDS: 3D ARCHITECTURAL KIT
// [draw]. Reusable builders grounded in the Shim/Chichani reference pack (LORE.md §6.12, settlements/shim/PLAN.md):
//   - chPlinth, chWallPanel, chHollowBlock, chBatteredBlock (hollow rooms cut cleanly around doors & windows + rounded arrises)
//   - chTaperedDrum & chChevronBand (tapered round clan drums banded in slate-and-brass chevrons with horned finials)
//   - chMossDress(x, y, z, w, d, mossAmt, seed) (emerald moss pads, cornice strips & hanging ferns scaled by 0..1 mossAmt)
//   - chKeyholePortal (inward-battered basalt/bronze keyhole collar + vertical sconces + 3-strip Blitrit banner + KDOOR leaf)
//   - chKeyFretBand & chKeyFretWrap (recessed Blitrit blood-crimson backing band overlaid with 3D stone key-fret relief bars)
//   - chCuspedArch & chChaityaArch (moss-streaked Deccan multifoil arch with rosettes & Lomas-Rishi horseshoe arch)
//   - chHoysalaPillar (lathe-turned multi-flanged bell-and-discoid basalt/sandstone column on stepped pedestal + bracket capital)
//   - chHornedRoof (concave-sweeping horned saddle/spire roof with chevron fascia & circular oculus ring)
//   - chScallopVault & chRadialOculus (scalloped verdigris-copper shell vault + giant circular radial stained-glass oculus)
//   - chRekhaSpire (ribbed beehive rekha-deula tower crowned with fluted amalaka Sun-wheel & worn brass Sun-trident)
//   - chKundBasin (stepped stone ritual water-basin with carved bull/makara beast water spout)
//   - chPithosUrn, chSunUrn, chAcroterion, chBloodReedRack, chDyeVat

if(typeof BEVEL_KEYS!=='undefined'){
 BEVEL_KEYS.tuff=.045;
 BEVEL_KEYS.ashlar=.04;
 BEVEL_KEYS.basalt=.035;
 BEVEL_KEYS.sandstone=.035;
}
if(typeof svHwMat==='function'&&typeof MAT!=='undefined'&&MAT.bronze&&MAT.bronze.map){
 const hw=svHwMat();
 hw.map=MAT.bronze.map;
 hw.normalMap=MAT.bronze.normalMap||null;
 hw.roughnessMap=MAT.bronze.roughnessMap||null;
 hw.roughness=.38;
 hw.metalness=.78;
}

function chWalkTarget(name,x,y,z,o){
 if(PLACE_DRY||typeof CURREC==='undefined'||!CURREC)return;
 const opt=o||{};
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 const list=CURREC.walkTargets||(CURREC.walkTargets=[]);
 list.push({name,x:+p.x.toFixed(3),y:+p.y.toFixed(3),z:+p.z.toFixed(3),outside:!!opt.outside});
}

function chWallCol(mk){
 if(mk==='basalt'||mk==='basaltPol')return P('basalt');
 if(mk==='oldwall')return P('basaltWet');
 if(mk==='sandstone')return P('sandstone');
 if(mk==='travertine')return P('travertine');
 if(mk==='stucco')return P('stucco');
 if(mk==='banco')return P('banco');
 if(mk==='ashlar')return P('ashlar');
 return P('tuff');
}

/* Battered damp-proof lakeside podium with walkable stone/mosaic top slab */
function chPlinth(w,d,h,o){
 const opt=o||{};
 if(h<=.02)return;
 const mk=opt.mk||'basalt',col=opt.col||P(mk==='basalt'?'basalt':'ashlar');
 const topMk=opt.topMk||'paving',topCol=opt.topCol||P(topMk==='mosaic'?'travertine':'paving');
 const bat=opt.batter==null?Math.min(.32,h*.38):opt.batter;
 const slabH=Math.min(.14,h*.35);
 svNoWalk(()=>{
  const hw=w*.5,hd=d*.5,bw=hw+bat,bd=hd+bat,sh=Math.max(.04,h-slabH);
  /* Four battered trapezoids forming the spread foot */
  psurf(mk,(u,v)=>[lerp(-bw,bw,u)*lerp(1,hw/bw,v),v*sh,lerp(bd,hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,-bw,u)*lerp(1,hw/bw,v),v*sh,lerp(-bd,-hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,hw,v),v*sh,lerp(bd,-bd,u)*lerp(1,hd/bd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(-bw,-hw,v),v*sh,lerp(-bd,bd,u)*lerp(1,hd/bd,v)],2,1,col);
  box(mk,0,sh-.04,0,w+.08,.06,d+.08,P('basaltDark'));
 });
 /* Walkable floor slab read by KWALKBOX */
 box(topMk,0,h-slabH,0,w,slabH,d,topCol);
}

/* Single hollow wall along local X (width L, foot y0, height h, thickness t centred on z=0) cut cleanly around openings */
function chWallPanel(L,y0,h,ops,o){
 const opt=o||{};
 const t=opt.t==null?.42:opt.t;
 const mk=opt.mk||'tuff',col=opt.col||chWallCol(mk);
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
  if(x0>curX+.04){
   box(mk,(curX+x0)*.5,y0,0,x0-curX,h,t,col);
  }
  const oy0=Math.max(y0,q.y==null?y0:q.y);
  const oy1=Math.min(yTop,oy0+q.h);
  if(oy0>y0+.04){
   box(mk,(x0+x1)*.5,y0,0,x1-x0,oy0-y0,t,col);
  }
  if(oy1<yTop-.04){
   box(mk,(x0+x1)*.5,oy1,0,x1-x0,yTop-oy1,t,col);
  }
  if(q.kind==='window'){
   const ww=x1-x0,wh=oy1-oy0;
   windowAt((x0+x1)*.5,oy0,t*.5,0,ww,wh,oy0-y0);
   svPane((x0+x1)*.5,oy0,0,0,ww,wh,{kind:q.glassKind||'smoked',solid:false,t:.03});
   svNoWalk(()=>{
    box('basalt',(x0+x1)*.5,oy0-.06,.03,ww+.18,.07,t+.08,P('basaltDark'));
    box('basalt',(x0+x1)*.5,oy1,.03,ww+.20,.09,t+.08,P('basalt'));
    if(q.jali){
     const nx=Math.max(2,Math.round(ww/.28));
     for(let k=1;k<nx;k++){
      const bx=x0+k*(ww/nx);
      box('jali',bx,oy0,.02,.035,wh,.04,P('travertine'));
     }
     const ny=Math.max(2,Math.round(wh/.30));
     for(let k=1;k<ny;k++){
      const by=oy0+k*(wh/ny);
      box('jali',(x0+x1)*.5,by,.02,ww,.035,.04,P('travertine'));
     }
    }else if(q.bars){
     const nb=Math.max(2,Math.round(ww/.24));
     for(let k=1;k<nb;k++){
      cyl('iron',x0+k*(ww/nb),oy0,.01,.016,wh,P('iron'),6);
     }
    }
   });
  }
  curX=Math.max(curX,x1);
 }
 if(L*.5>curX+.04){
  box(mk,(curX+L*.5)*.5,y0,0,L*.5-curX,h,t,col);
 }
}

/* Hollow 4-wall stone room (w x d, foot y0, height h) with walkable interior floor */
function chHollowBlock(w,d,y0,h,o){
 const opt=o||{};
 const t=opt.t==null?.42:opt.t;
 const mk=opt.mk||'tuff',col=opt.col||chWallCol(mk);
 if(opt.floor!==false){
  const fm=opt.floorMk||'paving',fc=opt.floorCol||P('paving');
  box(fm,0,y0-.10,0,w-t*.4,.10,d-t*.4,fc);
 }
 /* Front (+z) and Back (-z) span full width w; Left (-x) and Right (+x) fit cleanly between them */
 W(0,0,d*.5-t*.5,0,()=>chWallPanel(w,y0,h,opt.front,{t,mk,col}));
 W(0,0,-d*.5+t*.5,PI,()=>chWallPanel(w,y0,h,opt.back,{t,mk,col}));
 const sideLen=Math.max(.4,d-2*t);
 W(-w*.5+t*.5,0,0,-PI*.5,()=>chWallPanel(sideLen,y0,h,opt.left,{t,mk,col}));
 W(w*.5-t*.5,0,0,PI*.5,()=>chWallPanel(sideLen,y0,h,opt.right,{t,mk,col}));
}

/* Archaic Chichani battered rounded-arris masonry block (5cab14102513500e0bd2766f7339cc33.jpg):
   hollow interior walls + rounded cylindrical corner arris piers + battered base skirt + cushion cornice */
function chBatteredBlock(w,d,y0,h,o){
 const opt=o||{};
 const t=opt.t==null?.44:opt.t;
 const mk=opt.mk||'tuff',col=opt.col||chWallCol(mk);
 chHollowBlock(w,d,y0,h,opt);
 const rArris=opt.arrisR==null?.34:opt.arrisR;
 const hw=w*.5-rArris*.32,hd=d*.5-rArris*.32;
 const skirtH=Math.min(.95,h*.30),spread=opt.batter==null?.18:opt.batter;
 const frontDoor=opt.front&&opt.front.find(q=>q&&q.kind==='door');
 svNoWalk(()=>{
  /* Rounded-arris battered corner piers */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   cyl(mk,sx*hw,y0,sz*hd,rArris+spread*.45,h-.06,col,12,rArris*.86);
   sph(mk,sx*hw,y0+h-.08,sz*hd,rArris*.88,col,.42,10);
  }
  /* Lower battered masonry skirt along walls, split around front doorway */
  if(spread>.02){
   if(frontDoor){
    const g0=frontDoor.x-frontDoor.w*.5-.22,g1=frontDoor.x+frontDoor.w*.5+.22;
    if(g0>-w*.5+.25){
     const sw=g0-(-w*.5+.1);
     box(mk,(-w*.5+.1+g0)*.5,y0,d*.5+.04,sw,skirtH*.55,spread,col);
     box(mk,(-w*.5+.1+g0)*.5,y0+skirtH*.55,d*.5+.02,sw,skirtH*.45,spread*.55,col);
    }
    if(w*.5-.1>g1+.15){
     const sw=(w*.5-.1)-g1;
     box(mk,(g1+w*.5-.1)*.5,y0,d*.5+.04,sw,skirtH*.55,spread,col);
     box(mk,(g1+w*.5-.1)*.5,y0+skirtH*.55,d*.5+.02,sw,skirtH*.45,spread*.55,col);
    }
   }else{
    box(mk,0,y0,d*.5+.04,w-.2,skirtH*.55,spread,col);
    box(mk,0,y0+skirtH*.55,d*.5+.02,w-.2,skirtH*.45,spread*.55,col);
   }
   box(mk,0,y0,-d*.5-.04,w-.2,skirtH*.6,spread,col);
   box(mk,-w*.5-.04,y0,0,spread,skirtH*.6,d-.2,col);
   box(mk,w*.5+.04,y0,0,spread,skirtH*.6,d-.2,col);
  }
  /* Rounded cushion cornice & stepped corbel course at top */
  if(opt.cornice!==false){
   box(mk,0,y0+h-.18,0,w+.14,.18,d+.14,col);
   box('basalt',0,y0+h-.28,0,w+.08,.10,d+.08,P('basalt'));
  }
 });
}

/* Slate-and-worn-brass chevron band around a circular drum or straight wall (40babeb35159a35da747c0c1ce5454d1.jpg) */
function chChevronBand(cx,y,cz,r,h,seg,o){
 const opt=o||{};
 const n=seg==null?16:seg;
 svNoWalk(()=>{
  W(cx,y,cz,0,()=>{
   cyl('basalt',0,0,0,r+.04,h,P('slate'),n,r+.03);
   cyl('bronze',0,h-.05,0,r+.06,.05,P('brassWorn'),n);
   cyl('bronze',0,0,0,r+.06,.05,P('brassWorn'),n);
   for(let i=0;i<n;i++){
    const a0=(i/n)*TAU,am=((i+.5)/n)*TAU,a1=((i+1)/n)*TAU;
    const rr=r+.065;
    beam('bronze',[Math.sin(a0)*rr,.06,Math.cos(a0)*rr],[Math.sin(am)*rr,h-.06,Math.cos(am)*rr],.032,P('brassWorn'),false);
    beam('bronze',[Math.sin(am)*rr,h-.06,Math.cos(am)*rr],[Math.sin(a1)*rr,.06,Math.cos(a1)*rr],.032,P('brassWorn'),false);
   }
  });
 });
}

/* Hollow tapered round ashlar/stucco clan drum with chevron bands, basalt pilaster strips & horned conical cap */
function chTaperedDrum(cx,y0,cz,rBot,rTop,h,o){
 const opt=o||{};
 const seg=opt.seg==null?12:opt.seg;
 const mk=opt.mk||'stucco',col=opt.col||chWallCol(mk);
 const doorYaw=opt.doorYaw==null?0:opt.doorYaw;
 const doorH=opt.doorH==null?2.25:opt.doorH;
 const t=.38;
 const ptsFloor=[];
 for(let i=0;i<seg;i++){
  const a0=(i/seg)*TAU,a1=((i+1)/seg)*TAU,am=(a0+a1)*.5;
  ptsFloor.push([cx+Math.sin(a0)*(rBot-t*.5),cz+Math.cos(a0)*(rBot-t*.5)]);
  const chord=2*rBot*Math.sin(PI/seg)+.06;
  const rm=(rBot+rTop)*.5-t*.4;
  const wx=cx+Math.sin(am)*rm,wz=cz+Math.cos(am)*rm;
  /* Angular distance from door bearing */
  const da=Math.abs((((am-doorYaw)%TAU)+TAU+PI)%TAU-PI);
  const isDoor=opt.hasDoor!==false&&da<(PI/seg)*1.05;
  const isWin=!isDoor&&(i%3===1)&&h>=2.8;
  if(isDoor){
   if(h>doorH+.12){
    W(wx,0,wz,am,()=>box(mk,0,y0+doorH,0,chord,h-doorH,t,col));
   }
  }else if(isWin){
   W(wx,0,wz,am,()=>chWallPanel(chord,y0,h,[{x:0,y:y0+1.15,w:Math.min(.85,chord*.52),h:1.15,kind:'window',jali:true,glassKind:'lit'}],{t,mk,col}));
  }else{
   W(wx,0,wz,am,()=>box(mk,0,y0,0,chord,h,t,col));
  }
 }
 svFloor(ptsFloor,y0);
 svNoWalk(()=>{
  /* Exterior tapered skin & grey basalt vertical pilaster ribs */
  for(let i=0;i<seg;i+=2){
   const a=(i/seg)*TAU;
   const da=Math.abs((((a-doorYaw)%TAU)+TAU+PI)%TAU-PI);
   if(opt.hasDoor!==false&&da<.42)continue;
   beam('basalt',[cx+Math.sin(a)*(rBot+.02),y0,cz+Math.cos(a)*(rBot+.02)],
    [cx+Math.sin(a)*(rTop+.02),y0+h-.35,cz+Math.cos(a)*(rTop+.02)],.12,P('basalt'),false,0,.10);
  }
  /* Slate-and-brass chevron cornice band */
  chChevronBand(cx,y0+h-.52,cz,rTop+.02,.46,seg,{});
  if(opt.cap!==false){
   const capH=opt.capH==null?rTop*.92:opt.capH;
   W(cx,y0+h-.04,cz,0,()=>{
    cyl('basalt',0,0,0,rTop+.24,.16,P('basalt'),seg);
    lathe('basalt',0,0,[[rTop+.18,.14],[rTop*.78,capH*.42],[rTop*.38,capH*.82],[.14,capH],[0,capH+.04]],seg,P('slate'),{});
    /* Four horned roof-shoulder finials + central brass spire finial */
    for(let k=0;k<4;k++){
     const ak=k*PI*.5+PI*.25,rk=rTop*.74;
     beam('bronze',[Math.sin(ak)*rk,capH*.28,Math.cos(ak)*rk],[Math.sin(ak)*(rk+.18),capH*.92,Math.cos(ak)*(rk+.18)],.09,P('brassWorn'),false,0,.04);
    }
    cyl('bronze',0,capH-.02,0,.18,.26,P('brassWorn'),10,.06);
    cone('gilt',0,capH+.22,0,.09,.78,P('gilt'),8);
   });
  }
 });
}

/* Emerald moss pads, cornice moss strips, mortar-joint moss & hanging lakeside ferns scaled by mossAmt in [0, 1] */
function chMossDress(x,y,z,w,d,mossAmt,seed){
 const m=chClampMoss(mossAmt);
 if(m<=.02)return;
 const s0=(seed==null?4409:seed)>>>0;
 const ur=(i,salt)=>KRAND.unit(KRAND.hash(s0,i,salt));
 const hw=w*.5,hd=d*.5;
 svNoWalk(()=>{
  W(x,y,z,0,()=>{
   /* 1. Cornice & ledge cushion moss pads */
   const nPads=Math.max(2,Math.round((w+d)*.55*m));
   for(let i=0;i<nPads;i++){
    const side=i%4;
    const t=.12+.76*ur(i,1);
    const pw=(.45+.85*ur(i,2))*(.65+.55*m);
    const pd=(.22+.26*ur(i,3))*(.7+.4*m);
    const ph=.04+.06*m*ur(i,4);
    let px=0,pz=0;
    if(side===0){px=lerp(-hw+.3,hw-.3,t);pz=hd-.04;}
    else if(side===1){px=lerp(-hw+.3,hw-.3,t);pz=-hd+.04;}
    else if(side===2){px=-hw+.04;pz=lerp(-hd+.3,hd-.3,t);}
    else{px=hw-.04;pz=lerp(-hd+.3,hd-.3,t);}
    const mCol=ur(i,5)<.45?P('mossBright'):P('moss');
    if(side<2)box('moss',px,-.02,pz,Math.min(pw,w*.45),ph,pd,mCol);
    else box('moss',px,-.02,pz,pd,ph,Math.min(pw,d*.45),mCol);
   }
   /* 2. Damp vertical corner & joint moss streaks when moss >= 0.25 */
   if(m>=.25&&y>=1.2){
    const drop=Math.min(y-.2,(.7+1.8*m));
    for(let c=0;c<4;c++){
     if(ur(c+40,6)>m+.18)continue;
     const sx=c%2===0?-1:1,sz=c<2?1:-1;
     const sw=.12+.14*m;
     box('moss',sx*(hw+.01),-drop,sz*(hd+.01),sw,drop,sw,P('mossDark'));
    }
   }
   /* 3. Hanging lakeside fern clusters when moss >= 0.40 */
   if(m>=.40&&y>=1.2){
    const nFern=Math.max(1,Math.round((w+d)*.24*(m-.2)));
    for(let f=0;f<nFern;f++){
     const side=f%4,t=.18+.64*ur(f+80,7);
     let fx=0,fz=0,nx=0,nz=0;
     if(side===0){fx=lerp(-hw+.4,hw-.4,t);fz=hd+.05;nz=1;}
     else if(side===1){fx=lerp(-hw+.4,hw-.4,t);fz=-hd-.05;nz=-1;}
     else if(side===2){fx=-hw-.05;fz=lerp(-hd+.4,hd-.4,t);nx=-1;}
     else{fx=hw+.05;fz=lerp(-hd+.4,hd-.4,t);nx=1;}
     const flen=(.38+.52*m)*(.75+.4*ur(f+80,8));
     for(const k of[-1,0,1]){
      const sp=k*.14;
      const ax=fx+(nz?sp:0),az=fz+(nx?sp:0);
      const bx=ax+nx*flen*.42+(nz?sp*.5:0),bz=az+nz*flen*.42+(nx?sp*.5:0);
      beam('moss',[ax,-.02,az],[bx,-flen,bz],.045,k===0?P('mossBright'):P('moss'),false,0,.015);
     }
    }
   }
  });
 });
}

/* Recessed Blitrit blood-crimson backing band overlaid with 3D geometric stone key-fret relief bars (5cab14102513500e0bd2766f7339cc33.jpg) */
function chKeyFretBand(x,y,z,w,h,ry,o){
 const opt=o||{};
 if(w<.35||h<.18)return;
 const barMk=opt.barMk||'tuff',barCol=opt.barCol||P('tuff');
 const backMk=opt.backMk||'frieze_red',backCol=opt.backCol||P('crimson');
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   /* Deep crimson backing strip + stone top/bottom fillets */
   box(backMk,0,.04,0,w,h-.08,.04,backCol);
   box(barMk,0,0,.015,w+.04,.05,.07,barCol);
   box(barMk,0,h-.05,.015,w+.04,.05,.07,barCol);
   /* 3D geometric labyrinth / key-fret cells */
   const cellW=Math.max(.34,h*.92);
   const n=Math.max(1,Math.floor((w-.08)/cellW));
   const step=w/n,bh=h-.12,y0=.06,zz=.032,bt=.038;
   for(let i=0;i<n;i++){
    const cx=-w*.5+(i+.5)*step,cw=step*.86;
    const flip=(i%2===0)?1:-1;
    /* Outer C-hook + inner interlocking T-hook */
    box(barMk,cx-flip*(cw*.5-bt*.5),y0,zz,bt,bh,bt,barCol);
    box(barMk,cx,flip>0?y0+bh-bt:y0,zz,cw,bt,bt,barCol);
    box(barMk,cx+flip*(cw*.5-bt*.5),flip>0?y0+bh*.38:y0,zz,bt,bh*.62,bt,barCol);
    box(barMk,cx+flip*cw*.10,y0+bh*.5-bt*.5,zz,cw*.52,bt,bt,barCol);
    box(barMk,cx-flip*cw*.16,flip>0?y0:y0+bh*.46,zz,bt,bh*.54,bt,barCol);
   }
  });
 });
}

/* Wrap a Blitrit crimson key-fret frieze around all 4 faces of a rectangular block, skipping a front portal collar */
function chKeyFretWrap(w,d,y,h,o){
 const opt=o||{};
 const hw=w*.5+.02,hd=d*.5+.02;
 const gapW=opt.frontGapW==null?0:opt.frontGapW;
 const gapX=opt.frontGapX==null?0:opt.frontGapX;
 if(gapW>0){
  const lSpan=(gapX-gapW*.5)-(-w*.5+.24);
  if(lSpan>.42)chKeyFretBand((-w*.5+.24+(gapX-gapW*.5))*.5,y,hd,lSpan,h,0,opt);
  const rSpan=(w*.5-.24)-(gapX+gapW*.5);
  if(rSpan>.42)chKeyFretBand(((gapX+gapW*.5)+w*.5-.24)*.5,y,hd,rSpan,h,0,opt);
 }else{
  chKeyFretBand(0,y,hd,w-.42,h,0,opt);
 }
 chKeyFretBand(0,y,-hd,w-.42,h,PI,opt);
 chKeyFretBand(-hw,y,0,d-.42,h,-PI*.5,opt);
 chKeyFretBand(hw,y,0,d-.42,h,PI*.5,opt);
}

/* Three-strip hanging Chichani blood-reed doorway banner (5cab14102513500e0bd2766f7339cc33.jpg) */
function chClanTriBanner(x,topY,z,ry,spanW,dropH){
 const sw=Math.max(.18,spanW*.28),gap=spanW*.04;
 svNoWalk(()=>{
  W(x,topY,z,ry||0,()=>{
   beam('bronze',[-(sw*1.5+gap+.06),0,0],[sw*1.5+gap+.06,0,0],.032,P('brassWorn'),true,8);
   withCloth(clothHang(dropH,.06),()=>{
    /* Outer crimson Blitrit glyph strips + central bleached ochre strip */
    for(const s of[-1,1]){
     const bx=s*(sw+gap);
     box('banner',bx,-dropH,0,sw,dropH,.018,P('crimson'));
     box('cloth',bx,-dropH+.06,.012,sw*.56,dropH-.14,.008,P('ochre'));
    }
    box('cloth',0,-dropH*.94,0,sw*.92,dropH*.94,.018,P('ochre'));
    box('crimson',0,-dropH*.88,.012,sw*.48,dropH*.78,.008,P('crimson'));
   });
  });
 });
}

/* Monumental inward-battered basalt/bronze keyhole/horseshoe portal collar + vertical slit-sconces + 3-strip banner + KDOOR */
function chKeyholePortal(x,y0,z,ry,o){
 const opt=o||{};
 const dw=opt.doorW==null?1.45:opt.doorW;
 const dh=opt.doorH==null?2.35:opt.doorH;
 const mk=opt.collarMk||'basalt',col=opt.collarCol||P(mk==='bronze'?'bronze':'basalt');
 const lit=!!opt.lit;
 if(opt.registerDoor!==false){
  door(x,y0,z,ry||0,dw,dh);
 }
 if(!opt.openOnly){
  svLeaf(x,y0,z-.06,ry||0,dw,dh,{
   mk:'carved',
   col:0x3c3228,
   hwCol:0x9a7d3b,
   style:'banded',
   locked:!!opt.locked,
   name:opt.name||'chichani-keyhole-door'
  });
 }
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   /* Threshold basalt sill step */
   box('basalt',0,-.08,.16,dw+1.18,.12,.46,P('basaltDark'));
   /* Battered stone plinth blocks + inward-leaning jamb piers */
   const baseH=Math.min(.88,dh*.36),jambTop=dh*.88;
   for(const s of[-1,1]){
    const bx=s*(dw*.5+.28),tx=s*(dw*.5+.19);
    box('tuff',bx,0,.12,.52,baseH,.34,P('tuffWarm'));
    beam(mk,[bx*.98,baseH-.02,.13],[tx,jambTop+.08,.13],.34,col,false,0,.28);
    /* Vertical slotted sconce lantern on jamb */
    const sx=s*(dw*.5+.23),sy=baseH+.18,sh=Math.min(.62,(jambTop-baseH)*.65);
    box('bronze',sx,sy,.26,.14,sh,.10,P('bronzeDark'));
    if(lit){
     box('glow',sx,sy+.08,.30,.04,sh-.16,.04,P('flame'));
     haloAt(sx,sy+sh*.5,.36,0xffaa42,false);
    }else{
     box('ochre' in MAT?'ochre':'travertine',sx,sy+.08,.30,.04,sh-.16,.03,P('ochre'));
    }
   }
   /* Horseshoe / keyhole arch ring springing outward then curving over apex */
   const archCy=jambTop+.14,rIn=dw*.5+.06,rOut=dw*.5+.44,nSeg=11;
   const aStart=-PI*.14,aEnd=PI*1.14;
   for(let i=0;i<nSeg;i++){
    const a0=lerp(aStart,aEnd,i/nSeg),a1=lerp(aStart,aEnd,(i+1)/nSeg),am=(a0+a1)*.5;
    const rm=(rIn+rOut)*.5,segLen=(a1-a0)*rm+.04,radW=rOut-rIn;
    const px=-Math.cos(am)*rm,py=archCy+Math.sin(am)*rm;
    WX(px,py-.5*radW,.13,0,0,am-PI*.5,()=>box(mk,0,0,0,segLen,radW,.30,col));
   }
   /* Hanging central bronze lantern + 3-strip Chichani clan banner under arch crown */
   if(opt.banner!==false){
    chClanTriBanner(0,dh+.26,.08,0,dw*.86,Math.min(.92,dh*.38));
   }
   cyl('bronze',0,archCy+rIn-.34,.22,.07,.28,P('brassWorn'),8);
   if(lit)box('glow',0,archCy+rIn-.28,.22,.05,.14,.05,P('flame'));
   /* Flanking carved solar seal-medallion on upper wall shoulder */
   if(opt.seal!==false){
    const ms=opt.sealSide||-1;
    WX(ms*(dw*.5+.74),dh+.32,.05,0,PI*.5,0,()=>{});
    W(ms*(dw*.5+.76),dh+.36,.06,0,()=>{
     WX(0,0,0,0,PI*.5,0,()=>cyl('basalt',0,0,0,.32,.07,P('basalt'),16));
     WX(0,0,.04,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,.54,{round:true,seg:20}));
    });
   }
  });
 });
}

/* Moss-streaked Deccan/Maratha multifoil cusped arch with rosette spandrels (2bff2abea569835fb6f2739743826d7e.jpg) */
function chCuspedArch(x,y0,z,ry,spanW,clearH,o){
 const opt=o||{};
 const mk=opt.mk||'basalt',col=opt.col||P('basalt');
 const pierW=opt.pierW==null?.38:opt.pierW,depth=opt.depth==null?.42:opt.depth;
 const springY=clearH*.62,apexY=clearH;
 if(opt.registerDoor){
  door(x,y0,z,ry||0,spanW,clearH*.92);
 }
 if(opt.leaf){
  svLeaf(x,y0,z-.04,ry||0,spanW,clearH*.88,{
   mk:'wood',
   col:0x2e2620,
   hwCol:0x7e683e,
   style:'banded',
   locked:!!opt.locked,
   name:opt.name||'chichani-cusped-gate'
  });
 }
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   for(const s of[-1,1]){
    box(mk,s*(spanW*.5+pierW*.5),0,0,pierW,clearH+.38,depth,col);
    box(mk,s*(spanW*.5+pierW*.42),0,0,pierW+.10,.26,depth+.10,P('basaltDark'));
    /* Carved lotus-rosette spandrel boss */
    WX(s*(spanW*.40),clearH+.06,depth*.5+.02,0,PI*.5,0,()=>cyl('carved',0,0,0,.15,.06,P('ashlar'),12));
   }
   /* Rectangular hood molding & stepped corbels above arch */
   box(mk,0,clearH+.18,0,spanW+2*pierW+.10,.22,depth+.06,col);
   const nCorb=Math.max(3,Math.round((spanW+2*pierW)/.68));
   for(let k=0;k<nCorb;k++){
    const cx=-((spanW+2*pierW)*.44)+k*((spanW+2*pierW)*.88/Math.max(1,nCorb-1));
    box(mk,cx,clearH+.38,.08,.18,.16,depth+.16,P('basaltDark'));
   }
   /* 5-cusp multifoil intrados segments */
   const cusps=5;
   for(let i=0;i<cusps;i++){
    const u0=i/cusps,u1=(i+1)/cusps,um=(u0+u1)*.5;
    const ax0=-spanW*.5+spanW*u0,ax1=-spanW*.5+spanW*u1;
    const ay0=springY+(apexY-springY)*Math.sin(u0*PI),ay1=springY+(apexY-springY)*Math.sin(u1*PI);
    const cuspDip=.09*Math.cos((um-.5)*PI);
    const mx=(ax0+ax1)*.5,my=(ay0+ay1)*.5+cuspDip;
    beam(mk,[ax0,ay0,0],[mx,my+.10,0],.20,col,false,0,depth-.04);
    beam(mk,[mx,my+.10,0],[ax1,ay1,0],.20,col,false,0,depth-.04);
    /* Spandrel fill up to lintel */
    const spH=Math.max(.08,clearH+.20-my);
    box(mk,mx,my,0,(spanW/cusps)+.04,spH,depth-.06,col);
   }
  });
 });
}

/* Lomas-Rishi chaitya horseshoe arch with carved stone rafter-ends & pierced lattice tympanum */
function chChaityaArch(x,y0,z,ry,spanW,clearH,o){
 const opt=o||{};
 const mk=opt.mk||'tuff',col=opt.col||chWallCol(mk);
 if(opt.registerDoor){
  door(x,y0,z,ry||0,spanW,clearH*.86);
 }
 if(opt.leaf){
  svLeaf(x,y0,z-.05,ry||0,spanW,clearH*.84,{
   mk:'wood',col:0x433324,hwCol:0x8a7346,style:'plank',locked:!!opt.locked,name:opt.name||'chaitya-door'
  });
 }
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   const springY=clearH*.56,r=spanW*.56,n=10;
   for(const s of[-1,1]){
    beam(mk,[s*(spanW*.5+.22),0,.08],[s*(spanW*.5+.14),springY+.06,.08],.28,col,false,0,.32);
   }
   for(let i=0;i<=n;i++){
    const a=lerp(-PI*.12,PI*1.12,i/n);
    const px=-Math.cos(a)*r,py=springY+Math.sin(a)*r*1.18;
    if(i<n){
     const a2=lerp(-PI*.12,PI*1.12,(i+1)/n);
     const qx=-Math.cos(a2)*r,qy=springY+Math.sin(a2)*r*1.18;
     beam(mk,[px,py,.12],[qx,qy,.12],.24,col,false,0,.36);
    }
    /* Projecting stone rafter-end purlins under horseshoe hood */
    box('basalt',px*.88,py-.08,.18,.09,.09,.22,P('basalt'));
   }
   /* Finial urn at ogee crest */
   cone('bronze',0,springY+r*1.18+.10,.14,.12,.38,P('brassWorn'),8);
  });
 });
}

/* Lathe-turned Hoysala/Solanki multi-ring basalt/sandstone pillar on stepped pedestal + 4-way bracket capital */
function chHoysalaPillar(x,y0,z,h,o){
 const opt=o||{};
 const mk=opt.mk||'basaltPol',col=opt.col||P(mk==='sandstone'?'sandstone':'basalt');
 const r=opt.r==null?.24:opt.r;
 const pedH=Math.min(.48,h*.16),capH=Math.min(.42,h*.14),shH=Math.max(.6,h-pedH-capH);
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   /* Stepped square pedestal */
   box(mk,0,0,0,r*3.0,pedH*.52,r*3.0,P('basaltDark'));
   box(mk,0,pedH*.52,0,r*2.4,pedH*.48,r*2.4,col);
   /* Lathe-turned bell, sharp discoid rings & necking */
   const prof=[
    [r*1.05,pedH],
    [r*.82,pedH+shH*.10],
    [r*1.18,pedH+shH*.22],
    [r*.74,pedH+shH*.32],
    [r*1.22,pedH+shH*.44],
    [r*.68,pedH+shH*.54],
    [r*1.14,pedH+shH*.66],
    [r*.64,pedH+shH*.78],
    [r*1.26,pedH+shH*.88],
    [r*.72,pedH+shH*.96],
    [r*1.08,pedH+shH]
   ];
   lathe(mk,0,0,prof,14,col,{uv:'arc'});
   /* Cushion abacus + cruciform corbel brackets */
   const cy=pedH+shH;
   box(mk,0,cy,0,r*2.5,capH*.42,r*2.5,col);
   box(mk,0,cy+capH*.42,0,r*3.4,capH*.58,r*1.4,col);
   box(mk,0,cy+capH*.42,0,r*1.4,capH*.58,r*3.4,col);
  });
 });
}

/* Swooping concave horned saddle/spire roof in weathered thatch or mossed stone with chevron fascia & circular oculus crest */
function chHornedRoof(w,d,y0,rise,o){
 const opt=o||{};
 const mk=opt.mk||'thatch',col=opt.col||P(mk==='basalt'?'basalt':mk==='ashlar'?'ashlar':'reed');
 const gMk=opt.gableMk||(mk==='basalt'?'basalt':mk==='verdigris'?'basalt':'banco');
 const gCol=opt.gableCol||chWallCol(gMk);
 const ovX=opt.overX==null?.65:opt.overX,ovZ=opt.overZ==null?.75:opt.overZ;
 const hornLift=opt.hornLift==null?rise*.42:opt.hornLift;
 const hw=w*.5+ovX,hd=d*.5+ovZ;
 const sagAmp=Math.min(.24,rise*.11),eaveWave=Math.min(.14,rise*.07);
 const surfPt=(s,u,v,yOff)=>{
  const zc=lerp(-hd,hd,u);
  const endFlare=Math.pow(Math.abs(u*2-1),2.2);
  const zOut=zc+Math.sign(zc||1)*endFlare*.42*v;
  const rY=y0+rise+hornLift*endFlare;
  const eY=y0-.06+eaveWave*Math.sin(u*PI);
  const sag=sagAmp*Math.sin(v*PI)*(1-.35*endFlare);
  const yy=lerp(eY,rY,Math.pow(v,.88))-sag+(yOff||0);
  const xx=s*hw*(1-v)*(1+.06*endFlare);
  return[xx,yy,zOut];
 };
 svNoWalk(()=>{
  /* Outer roof skin + full timber underside soffit (zero backface culling from ground or eye level) */
  for(const s of[-1,1]){
   psurf(mk,(u,v)=>surfPt(s,u,v,0),12,8,col,{flip:s>0});
   psurf('wood',(u,v)=>surfPt(s,u,v,-.045),12,8,P('woodDark'),{flip:s<0});
  }
  /* Side eave wall-plates & rafter-tails seating roof onto wall top */
  for(const sx of[-1,1]){
   box('beam',sx*(w*.5-.06),y0-.08,0,.16,.14,d+.12,P('woodDark'));
   const nR=Math.max(4,Math.round(d/1.15));
   for(let r=0;r<nR;r++){
    const rz=lerp(-d*.46,d*.46,r/(nR-1));
    const ru=(rz+hd)/(2*hd);
    const pe=surfPt(sx,Math.max(0,Math.min(1,ru)),0,-.03);
    beam('beam',[sx*(w*.5-.10),y0-.02,rz],[pe[0]*.96,pe[1]-.02,pe[2]],.065,P('woodDark'),false);
   }
  }
  /* Full-height double-sided curved gable walls matching exact roof profile at z = +-(d*0.5 - 0.10) */
  const gwHalf=Math.max(.35,w*.5-.10);
  for(const sz of[-1,1]){
   const gzWall=sz*(d*.5-.10);
   const uWall=Math.max(0,Math.min(1,(gzWall+hd)/(2*hd)));
   const gSurf=(u,t)=>{
    const xRel=u*2-1;
    const xx=xRel*gwHalf;
    const sSide=xRel<0?-1:1;
    const vMatch=Math.max(0,Math.min(1,1-Math.abs(xx)/hw));
    const topY=surfPt(sSide,uWall,vMatch,-.02)[1];
    return[xx,lerp(y0-.06,Math.max(y0+.04,topY),t),gzWall];
   };
   psurf(gMk,gSurf,12,4,gCol,{flip:sz<0});
   psurf(gMk,gSurf,12,4,gCol,{flip:sz>0});
   /* Timber tie-beam across gable base */
   box('beam',0,y0-.06,gzWall,gwHalf*2+.16,.12,.18,P('woodDark'));
  }
  /* Ridge spine beam + projecting horned finials + exact-curve chevron fascia bargeboards */
  const endY=y0+rise+hornLift,midY=surfPt(1,.5,1,0)[1];
  beam('beam',[0,endY,-.96*hd],[0,midY,0],.11,P('woodDark'),true,8);
  beam('beam',[0,midY,0],[0,endY,.96*hd],.11,P('woodDark'),true,8);
  for(const sz of[-1,1]){
   const uEnd=sz<0?0:1;
   const apexPt=surfPt(1,uEnd,1,0);
   /* Horned apex prongs anchored directly into ridge end */
   for(const sx of[-1,1]){
    beam('carved',[sx*.10,apexPt[1]-.12,apexPt[2]-sz*.16],[sx*.58,apexPt[1]+.58,apexPt[2]+sz*.26],.085,P('ochre'),true,7,.03);
   }
   /* Arched chevron fascia bargeboards hugging exact surfPt(sx, uEnd, v) roof edge */
   for(const sx of[-1,1]){
    const nCh=7;
    for(let k=0;k<nCh;k++){
     const v0=k/nCh,v1=(k+1)/nCh;
     const p0=surfPt(sx,uEnd,v0,-.015);
     const p1=surfPt(sx,uEnd,v1,-.015);
     beam('carved',p0,p1,.095,P('ochre'),false,0,.14);
     /* Brass chevron tooth directly under bargeboard */
     box('bronze',(p0[0]+p1[0])*.5,(p0[1]+p1[1])*.5-.09,(p0[2]+p1[2])*.5,.11,.13,.11,P('brassWorn'));
    }
   }
  }
  /* Sculpted circular Sun-eye oculus crest seated on front horn-ridge */
  const frontApex=surfPt(1,1,.88,0);
  W(0,frontApex[1]+.10,frontApex[2]-.06,0,()=>{
   ring('bronze',0,0,0,.36,.065,P('brassWorn'),0,PI*.5,0,16);
   WX(0,0,0,0,PI*.5,0,()=>cyl('crimson',0,0,0,.29,.08,P('crimson'),14));
  });
 });
}

/* Scalloped verdigris-copper nymphaeum shell barrel-vault (2aff4c426ae6f59df00c862f27a73458.jpg) */
function chScallopVault(w,d,y0,rise,o){
 const opt=o||{};
 const hw=w*.5,hd=d*.5;
 const mk=opt.mk||'verdigris',col=opt.col||P('verdigris');
 const backMk=opt.backMk||'tuff',backCol=chWallCol(backMk);
 const ocR=opt.oculusR==null?0:opt.oculusR;
 const ocCy=opt.oculusCy==null?y0+.08:opt.oculusCy;
 svNoWalk(()=>{
  /* Outer verdigris barrel shell + inner coffered warm-stucco vault ceiling (zero sky bleed through stained glass) */
  const fOut=(u,v)=>{
   const a=u*PI;
   return[-Math.cos(a)*hw,y0+Math.sin(a)*rise,lerp(-hd,hd,v)];
  };
  const fIn=(u,v)=>{
   const a=u*PI;
   return[-Math.cos(a)*Math.max(.4,hw-.12),y0+Math.sin(a)*Math.max(.4,rise-.12),lerp(-hd+.10,hd-.10,v)];
  };
  psurf(mk,fOut,20,8,col,{flip:true});
  psurf('stucco',fIn,20,8,P('travertine'),{flip:false});
  /* Base cornice curbs seating barrel shell cleanly onto wall top */
  for(const sx of[-1,1]){
   box('basalt',sx*(hw-.14),y0-.08,0,.32,.22,d+.08,P('basalt'));
  }
  /* Ribbed bronze standing-seam straps along vault length + interior coffer ribs */
  const nRibs=5;
  for(let r=0;r<nRibs;r++){
   const zz=lerp(-hd+.14,hd-.14,r/(nRibs-1));
   for(let s=0;s<16;s++){
    const a0=(s/16)*PI,a1=((s+1)/16)*PI;
    beam('bronze',[-Math.cos(a0)*(hw+.03),y0+Math.sin(a0)*(rise+.03),zz],
     [-Math.cos(a1)*(hw+.03),y0+Math.sin(a1)*(rise+.03),zz],.06,P('verdigrisLight'),false);
   }
  }
  /* Front (+z) elliptical-to-circular spandrel arch tympanum sealing gap around chRadialOculus (or full front wall if ocR<=0) */
  const fzOut=hd-.02,fzIn=hd-.14;
  const frontAnnulus=zPlane=>(u,v)=>{
   const a=u*PI;
   const ix=ocR>0?-Math.cos(a)*ocR:lerp(-hw+.10,hw-.10,u);
   const iy=ocR>0?ocCy+Math.sin(a)*ocR:y0;
   const ox=-Math.cos(a)*hw;
   const oy=y0+Math.sin(a)*rise;
   return[lerp(ix,ox,v),lerp(iy,oy,v),zPlane];
  };
  psurf(backMk,frontAnnulus(fzOut),24,3,backCol,{flip:false});
  psurf(backMk,frontAnnulus(fzIn),24,3,backCol,{flip:true});
  /* Solid outer archivolts hood ring supporting all scallop petals + inner bronze oculus collar */
  for(let s=0;s<18;s++){
   const a0=(s/18)*PI,a1=((s+1)/18)*PI;
   beam('verdigris',[-Math.cos(a0)*(hw-.02),y0+Math.sin(a0)*(rise-.02),hd+.04],
    [-Math.cos(a1)*(hw-.02),y0+Math.sin(a1)*(rise-.02),hd+.04],.24,P('verdigris'),false,0,.26);
   if(ocR>0){
    beam('bronze',[-Math.cos(a0)*ocR,ocCy+Math.sin(a0)*ocR,hd-.06],
     [-Math.cos(a1)*ocR,ocCy+Math.sin(a1)*ocR,hd-.06],.14,P('bronze'),false,0,.22);
   }
  }
  if(ocR>0){
   box('basalt',0,y0-.06,hd-.08,w-.12,Math.max(.16,ocCy-y0+.10),.20,P('basalt'));
  }
  /* Radiating scalloped verdigris copper shell-petals anchored directly into outer arch hood */
  const nPetals=opt.petals==null?17:opt.petals;
  for(let i=0;i<nPetals;i++){
   const am=((i+.5)/nPetals)*PI;
   const rInX=hw-.12,rInY=rise-.12;
   const rOutX=hw+.46,rOutY=rise+.46;
   const px=-Math.cos(am)*((rInX+rOutX)*.5);
   const py=y0+Math.sin(am)*((rInY+rOutY)*.5);
   const ang=Math.atan2(Math.sin(am)*rOutY,-Math.cos(am)*rOutX);
   WX(px,py-.26,hd+.08,0,0,ang-PI*.5,()=>{
    boxBevel('verdigris',0,0,0,.38,.56,.18,.05,i%2===0?P('verdigrisLight'):P('verdigris'));
    box('gilt',0,.48,.04,.24,.06,.14,P('brassWorn'));
   });
  }
  /* Symmetric double-sided rear semicircular gable wall closing back (-z) of barrel vault */
  const rz=-hd+.12;
  const rearSurf=(u,v)=>{
   const a=u*PI;
   const bx=lerp(hw-.08,-hw+.08,u);
   const ox=-Math.cos(a)*(hw-.06);
   const oy=y0+Math.sin(a)*(rise-.06);
   return[lerp(bx,ox,v),lerp(y0-.04,oy,v),rz];
  };
  psurf(backMk,rearSurf,20,3,backCol,{flip:false});
  psurf(backMk,rearSurf,20,3,backCol,{flip:true});
  for(let s=0;s<16;s++){
   const a0=(s/16)*PI,a1=((s+1)/16)*PI;
   beam('basalt',[-Math.cos(a0)*(hw-.02),y0+Math.sin(a0)*(rise-.02),-hd+.04],
    [-Math.cos(a1)*(hw-.02),y0+Math.sin(a1)*(rise-.02),-hd+.04],.20,P('basalt'),false,0,.22);
  }
 });
}

/* Giant circular radial stained-glass & wrought-iron/bronze Sun oculus window (2aff4c426ae6f59df00c862f27a73458.jpg) */
function chRadialOculus(x,cy,z,ry,radius,o){
 const opt=o||{};
 const nSeg=opt.spokes==null?12:opt.spokes;
 const semi=!!opt.semicircle;
 const aMax=semi?PI:TAU;
 windowAt(x,cy-(semi?0:radius),z,ry||0,radius*2,semi?radius:radius*2,0);
 W(x,cy,z,ry||0,()=>{
  /* Stained-glass pie sectors in teal, solar gold & Blitrit crimson */
  const cols=[0x3c8c96,0xd89e3a,0x489aa4,0xa8323c];
  for(let i=0;i<nSeg;i++){
   const a0=(i/nSeg)*aMax,a1=((i+1)/nSeg)*aMax;
   const p0=[0,0,0],p1=[-Math.cos(a0)*radius*.96,Math.sin(a0)*radius*.96,0],p2=[-Math.cos(a1)*radius*.96,Math.sin(a1)*radius*.96,0];
   svPanePoly([p0,p2,p1],{kind:'stained',color:cols[i%cols.length],solid:false,depth:0});
  }
  svNoWalk(()=>{
   /* Outer bronze bezel, concentric middle ring & radial wrought-iron spokes */
   for(let i=0;i<nSeg;i++){
    const a0=(i/nSeg)*aMax,a1=((i+1)/nSeg)*aMax;
    beam('bronze',[-Math.cos(a0)*radius,Math.sin(a0)*radius,.04],[-Math.cos(a1)*radius,Math.sin(a1)*radius,.04],.09,P('bronze'),false);
    const ri=radius*.52;
    beam('iron',[-Math.cos(a0)*ri,Math.sin(a0)*ri,.03],[-Math.cos(a1)*ri,Math.sin(a1)*ri,.03],.045,P('iron'),false);
    beam('iron',[0,0,.035],[-Math.cos(a0)*radius,Math.sin(a0)*radius,.035],.04,P('iron'),false);
   }
   if(semi){
    beam('bronze',[-radius,0,.04],[radius,0,.04],.10,P('bronze'),false);
   }
   /* Solar medallion hub */
   WX(0,0,.05,0,PI*.5,0,()=>cyl('gilt',0,0,0,radius*.16,.06,P('gilt'),14));
  });
 });
}

/* Curvilinear ribbed rekha-deula sanctuary tower crowned with fluted amalaka Sun-wheel & worn brass trident (3cea9fb38fefedb4127decfe0e9e4562.jpg) */
function chRekhaSpire(x,y0,z,baseW,h,o){
 const opt=o||{};
 const mk=opt.mk||'sandstone',col=opt.col||P('sandstone');
 const tiers=opt.tiers==null?9:opt.tiers;
 const bodyH=h*.72,amalH=h*.11,finH=h*.17;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   const th=bodyH/tiers;
   for(let i=0;i<tiers;i++){
    const u=(i+.5)/tiers;
    const f=chRekhaProfile(u);
    const cw=baseW*f;
    const yy=i*th;
    /* Core tier block + cruciform ratha central projections */
    box(mk,0,yy,0,cw,th+.02,cw,col);
    box(mk,0,yy,0,cw*1.08,th*.88,cw*.46,P('sandstoneRed'));
    box(mk,0,yy,0,cw*.46,th*.88,cw*1.08,P('sandstoneRed'));
    /* Corner bhumi-amalaka ridged cog cushions every 2nd tier */
    if(i%2===1){
     const cr=cw*.46;
     for(const sx of[-1,1])for(const sz of[-1,1]){
      cyl('carved',sx*cr,yy+th*.18,sz*cr,cw*.11,th*.52,col,10);
     }
    }
   }
   /* Sculpted front Vajramastaka solar-lion medallion at mid-spire */
   W(0,bodyH*.36,baseW*.52,0,()=>{
    box('carved',0,0,0,baseW*.42,bodyH*.26,.16,P('sandstone'));
    WX(0,bodyH*.12,.10,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,baseW*.30,{round:true,seg:18}));
   });
   /* Necking (beki) + heavy fluted amalaka stone Sun-wheel */
   const topW=baseW*chRekhaProfile(1);
   const neckY=bodyH;
   cyl(mk,0,neckY,0,topW*.42,amalH*.32,P('basalt'),14);
   const amalY=neckY+amalH*.28,amalR=topW*.72,nLobes=20;
   cyl(mk,0,amalY,0,amalR*.88,amalH*.72,col,18);
   for(let k=0;k<nLobes;k++){
    const a=(k/nLobes)*TAU;
    W(Math.sin(a)*amalR*.84,amalY+amalH*.06,Math.cos(a)*amalR*.84,a,()=>{
     box(mk,0,0,0,.13,amalH*.60,.22,P('ochre'));
    });
   }
   /* Khapuri bell cap + kalasha urn + worn brass Sun-trident & Blitrit pennant */
   const kalY=amalY+amalH*.72;
   cone(mk,0,kalY,0,amalR*.64,finH*.32,col,16);
   cyl('bronze',0,kalY+finH*.28,0,.20,finH*.28,P('brassWorn'),12,.08);
   sph('gilt',0,kalY+finH*.58,0,.15,P('gilt'),1,10);
   /* Brass trident (trisula / solar fork) */
   const trY=kalY+finH*.66,trH=finH*.44;
   cyl('gilt',0,trY,0,.03,trH,P('gilt'),8);
   ring('gilt',0,trY+trH*.35,0,.18,.025,P('gilt'),0,PI*.5,0,12);
   for(const sx of[-1,1]){
    beam('gilt',[sx*.18,trY+trH*.35,0],[sx*.20,trY+trH*.88,0],.024,P('gilt'),true,6);
   }
   withCloth(clothFlag(.85,.14),()=>{
    poly('banner',[[.03,trY+trH*.85,0],[.88,trY+trH*.68,0],[.03,trY+trH*.44,0]],P('crimson'),true);
   });
  });
 });
}

/* Sunken/curbed stepped stone kund ritual water-basin with carved four-legged beast/bull water spout (56d8c7f9b199b85bd850a65fab881a96.jpg) */
function chKundBasin(x,y0,z,w,d,o){
 const opt=o||{};
 const mk=opt.mk||'basalt',col=opt.col||P('basaltWet');
 const curbH=.42,steps=3;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   /* Outer mossed curb ring */
   const t=.32;
   box(mk,0,0,d*.5-t*.5,w,curbH,t,col);
   box(mk,0,0,-d*.5+t*.5,w,curbH,t,col);
   box(mk,-w*.5+t*.5,0,0,t,curbH,d-2*t,col);
   box(mk,w*.5-t*.5,0,0,t,curbH,d-2*t,col);
   /* Concentric descending stone steps inside curb */
   for(let s=1;s<steps;s++){
    const sw=w-2*t-s*.56,sd=d-2*t-s*.56;
    const sh=curbH*(1-s*.28);
    if(sw>.8&&sd>.8){
     const st=.28;
     box('paving',0,0,sd*.5-st*.5,sw,sh,st,P('paving'));
     box('paving',0,0,-sd*.5+st*.5,sw,sh,st,P('paving'));
     box('paving',-sw*.5+st*.5,0,0,st,sh,sd-2*st,P('paving'));
     box('paving',sw*.5-st*.5,0,0,st,sh,sd-2*st,P('paving'));
    }
   }
   /* Lustral water surface */
   const pw=Math.max(.7,w-2*t-1.15),pd=Math.max(.7,d-2*t-1.15);
   box('water',0,.14,0,pw,.06,pd,P('water'));
   /* Sculpted stone bull/makara water spout on rear (-z) ledge pouring into basin! */
   const bz=-d*.5+t+.22,by=curbH-.06;
   box(mk,0,by-.18,bz,.54,.20,.64,P('basaltDark'));
   /* Four legs + barrel torso + horned head + water stream */
   for(const lx of[-.12,.12])for(const lz of[-.16,.14]){
    cyl('basaltPol',lx,by,bz+lz,.04,.22,P('basalt'),8);
   }
   ellip('basaltPol',0,by+.28,bz,.16,.13,.26,P('basalt'),0,10);
   ellip('basaltPol',0,by+.34,bz+.28,.11,.10,.14,P('basalt'),0,10);
   for(const hx of[-1,1])beam('bronze',[hx*.08,by+.40,bz+.26],[hx*.15,by+.52,bz+.32],.022,P('brassWorn'),true,6);
   /* Arcing water jet & splash ring */
   beam('water',[0,by+.30,bz+.40],[0,.18,bz+.88],.028,P('waterJet'),true,8);
   ring('water',0,.20,bz+.88,.14,.02,P('waterJet'),0,0,0,12);
   chMossDress(0,curbH,0,w,d,opt.moss==null?.75:opt.moss,771);
  });
 });
}

/* Ribbed terracotta/stone threshold pithos urn with reed sheaf (5cab14102513500e0bd2766f7339cc33.jpg) */
function chPithosUrn(x,y0,z,h,o){
 const opt=o||{};
 const r=h*.38;
 const prof=[
  [r*.46,0],[r*.82,h*.22],[r*1.0,h*.48],[r*.92,h*.72],[r*.62,h*.88],[r*.72,h*.96],[r*.66,h]
 ];
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   lathe('relief',0,0,prof,12,P('ceramic'),{uv:'arc'});
   /* Horizontal ribbed cordons */
   for(const f of[.28,.44,.60,.76]){
    ring('carved',0,h*f,0,r*(f<.55?.98:.88),.022,P('tuffWarm'),0,0,0,12);
   }
   if(opt.reeds!==false){
    const rCol=opt.bloodReed?P('reedBlood'):P('moss');
    for(let i=0;i<7;i++){
     const a=(i/7)*TAU+.3,lean=.18+(i%3)*.07;
     beam('moss',[Math.cos(a)*.06,h-.06,Math.sin(a)*.06],
      [Math.cos(a)*lean*h,h*(1.45+(i%2)*.18),Math.sin(a)*lean*h],.018,rCol,true,5);
    }
   }
  });
 });
}

/* Verdigris & gilt Sun-mask pedestal urn for nymphaeum cascades (2aff4c426ae6f59df00c862f27a73458.jpg) */
function chSunUrn(x,y0,z,h){
 const r=h*.36;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   cyl('verdigris',0,0,0,r*.62,h*.18,P('verdigris'),12,r*.46);
   lathe('verdigris',0,0,[[r*.44,h*.18],[r*.98,h*.52],[r*.84,h*.82],[r*.94,h*.94],[r*.86,h]],14,P('verdigrisLight'),{uv:'arc'});
   WX(0,h*.54,r*.96,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,r*.78,{round:true,seg:16}));
  });
 });
}

/* Winged bull / guardian shoulder acroterion (f1c1b39ea1d21e2a0620c2d346330113.jpg) */
function chAcroterion(x,y0,z,ry,o){
 const opt=o||{};
 const sc=opt.scale==null?1:opt.scale;
 const mk=opt.mk||'sandstone',col=opt.col||P('tuffWarm');
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   box(mk,0,0,0,.48*sc,.22*sc,.56*sc,col);
   ellip(mk,0,.44*sc,.06*sc,.20*sc,.24*sc,.26*sc,col,0,10);
   ellip(mk,0,.62*sc,.26*sc,.14*sc,.13*sc,.16*sc,col,0,8);
   /* Swept stone wings + horns */
   for(const sx of[-1,1]){
    beam(mk,[sx*.16*sc,.42*sc,-.04*sc],[sx*.42*sc,.96*sc,-.22*sc],.10*sc,col,false,0,.26*sc);
    beam('bronze',[sx*.10*sc,.70*sc,.28*sc],[sx*.22*sc,.88*sc,.34*sc],.03*sc,P('brassWorn'),true,6);
   }
  });
 });
}

/* Drying rack of crimson-purple Blitrit blood-reed sheaves (settlements/shim/PLAN.md §1) */
function chBloodReedRack(x,y0,z,ry,o){
 const opt=o||{};
 const L=opt.L==null?2.4:opt.L,h=opt.h==null?1.85:opt.h;
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   for(const sx of[-L*.46,L*.46]){
    beam('beam',[sx,0,-.48],[sx,h,0],.07,P('wood'),true,6);
    beam('beam',[sx,0,.48],[sx,h,0],.07,P('wood'),true,6);
   }
   beam('beam',[-L*.52,h-.04,0],[L*.52,h-.04,0],.065,P('woodDark'),true,7);
   /* Hung sheaves of red-purple Blitrit dye-reeds */
   const n=Math.max(4,Math.round(L/.42));
   for(let i=0;i<n;i++){
    const bx=lerp(-L*.38,L*.38,i/(n-1));
    cone('blitrit',bx,h-.96,0,.16,.94,i%2===0?P('reedBlood'):P('blitrit'),8);
    ring('cloth',bx,h-.22,0,.09,.02,P('ochre'),0,0,0,8);
   }
  });
 });
}

/* Stone steeping vat filled with deep purple Blitrit blood-reed dye & ground stain */
function chDyeVat(x,y0,z,o){
 const opt=o||{};
 const r=opt.r==null?.95:opt.r,h=opt.h==null?.78:opt.h;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   /* Purple dye splash apron on ground around vat */
   cyl('blitrit',0,.005,0,r*1.42,.015,P('blitritDeep'),14);
   /* Battered basalt vat ring + purple dye liquor + stirring paddle */
   cyl('basalt',0,0,0,r+.08,h,P('basalt'),14,r);
   cyl('basalt',0,0,0,r-.12,h+.01,P('basaltDark'),14);
   cyl('blitrit',0,h-.14,0,r-.13,.08,P('blitrit'),14);
   beam('wood',[-r*.35,.15,-.15],[r*.65,h+.52,.25],.045,P('woodDark'),true,6);
  });
 });
}
