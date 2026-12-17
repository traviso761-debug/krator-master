/* ================================================================= SCRAP XANADU: modular houses, drawer & defs (88u)
   [draw]. xsmodDraw(H) draws an XSMOD record (88s) in the running def's frame:
   - Hollow by construction when VERN.cur.hollow is on (?interiors=1):
     * Battered whitewash ground storeys and upper panel blocks draw hollow walls through vnBody while laying whole coursed
       Ancient panels (xsPanel), bronze storey bands and dressed girder quoins around the exterior faces, skipping window/bay
       bays so real clear glass opens straight into furnished rooms.
     * Stood-up poor tanks draw hollow N-gon shells through xsTankBody (88t), and poor box shacks trim lapped unpainted/copper
       sheets (xnXSRough) or mud bottle-end arcs (xnXSBottles) cleanly around every opening.
   - Registers xa_scrap_mod_poor, xa_scrap_mod_middle, xa_scrap_mod_rich (seeds 33221-33259). */

/* exterior panel courses around a block (hollow-safe: no solid interior cube when hollow=true; skips openSlots on each face) */
function xsPanelCourses(cx,y,cz,w,h,d,o){
 o=o||{};const S=o.S||XS_SCHEMES[0],pat=o.pat||'checker',t=.08,gap=.05;
 const hollow=!!(VERN.cur&&VERN.cur.hollow);
 if(hollow){
  vnBody('xWashB',cx,y,cz,w,h,d,0,xC(XS.joint),{t:o.wallT||.32,floor:false});
 }else{
  vB('xPaint',cx,y,cz,w-.02,h,d-.02,0,xC(XS.joint));
 }
 const rs=Math.max(3,Math.round(h/.74)),ph=h/rs,baysF=o.bays||Math.max(1,Math.round(w/2.8));
 const skipF=o.skipF||{},skipE=o.skipE||false,skipW=o.skipW||false;
 const faces=[[0,w+2*t,baysF],[1,d,Math.max(1,Math.round(d/2.8))],[2,w+2*t,baysF],[3,d,Math.max(1,Math.round(d/2.8))]];
 for(const [f,fw,nb] of faces){
  const fy=XS_YAW[f],fc=xsFace(cx,cz,w,d,0,f);
  const nx=Math.max(nb*2,Math.round(fw/1.45)),pw=fw/nx;
  for(let i=0;i<nx;i++){
   const u=-fw/2+pw*(i+.5);
   const bayIdx=Math.min(nb-1,Math.max(0,Math.floor((i+.5)/nx*nb)));
   for(let j=0;j<rs;j++){
    const midRow=j>=1&&j<=rs-2;
    if(f===0&&midRow&&skipF[bayIdx]){
     /* leave central panel column(s) of that bay open for the window/balcony/glaze_bay */
     const bayU=-fw/2+(fw/nb)*(bayIdx+.5);
     if(Math.abs(u-bayU)<(fw/nb)*.36)continue;
    }
    if(((f===1&&skipE)||(f===3&&skipW))&&midRow&&Math.abs(u)<.82)continue;
    const p=loc(fc[0],fc[1],u,t/2,fy),col=xC(xsPat(pat,i,j,S,nx,rs)).multiplyScalar(.93+.1*xsU(f+o.salt|0,i,j));
    vB('xsPanel',p[0],y+j*ph+gap/2,p[1],pw-gap,ph-gap,t,fy,col);
   }
  }
 }
 /* perimeter bronze band at base of panel storey (hollow-safe: 4 strips, not a room-bisecting slab!) */
 const br=xC(XS.bronze),bw=w+2*t+.08,bd=d+2*t+.08;
 for(const s of[-1,1]){
  vB('xsBronzeB',cx,y-.05,cz+s*(bd/2-.06),bw,.1,.12,0,br);
  vB('xsBronzeB',cx+s*(bw/2-.06),y-.05,cz,.12,.1,bd-.24,0,br);
 }
 if(o.quoins!==false){
  const st=xC(S.steel);
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const p=[cx+sx*(w/2+t),cz+sz*(d/2+t)];
   kput('xsGirder',[p[0],y+h/2,p[1]],qEuler(0,Math.PI/4,0),[.26,h,.26],st);
  }
 }
}

function xsPoorBox(B,H,col,holesByFace){
 const C=VERN.cur,hollow=!!(C&&C.hollow&&H.interior),mud=H.style.skin==='mud_bottle';
 let y=B.y;
 for(let s=0;s<B.storeys;s++){
  const h=B.hs[s],baseIt=mud?'xEarthB':'xWashB',baseC=mud?col.mud:xC(XS_PLAIN.steel);
  if(hollow)vnBody(baseIt,B.cx,y,B.cz,B.W,h,B.D,0,baseC,{t:H.frame.wallT,floor:s===0?undefined:false});
  else vB(baseIt,B.cx,y,B.cz,B.W,h,B.D,0,baseC);
  /* exterior salvage cladding (trimmed cleanly around holes) */
  const faces=[[0,B.W,'F.'+s],[1,B.D,'E.'+s],[2,B.W,'B.'+s],[3,B.D,'W.'+s]];
  for(const [fi,fw,fk] of faces){
   const fc=xsFace(B.cx,B.cz,B.W,B.D,0,fi),fy=XS_YAW[fi],holes=holesByFace[fk]||[];
   if(mud){
    if(fi===0||holes.length)xnXSBottles(fc[0],y,fc[1],fy,fw-.2,h-.15,{s:.2,holes,arcs:fi===0?[{cu:0,cv:h*.58,r0:.24}]:[]});
   }else{
    xnXSRough(fc[0],y,fc[1],fy,fw,h,{id:s*10+fi,holes});
   }
  }
  y+=h;
 }
 return y;
}

function xsBoxRoof(B,topY,w,d,cz,H,S,col){
 const roofId=H.slots['F.roof'],C=VERN.cur,hollow=!!(C&&C.hollow&&H.interior);
 if(H.wealth==='poor'){
  vB('xEarthB',B.cx,topY-.16,cz,w+.16,.2,d+.16,0,col.mud);
  for(const s of[-1,1]){
   vB('vWood',B.cx,topY+.04,cz+s*(d/2),.98*w,.28,.16,0,col.tim);
   vB('vWood',B.cx+s*(w/2),topY+.04,cz,.16,.28,.98*d,0,col.tim);
  }
  if(roofId==='glint_cap')xnXSGlint(B.cx,topY+.1,cz,Math.min(w,d)*.36,1.95,{});
  else if(B.id==='main')vnWaterButt(B.cx-w/2-.38,0,cz-d/2+.6,.42,1.05);
  return topY+.32;
 }
 /* middle / rich whole-panel roof */
 xnXSRoof(B.cx,topY,cz,w+.56,d+.56,0,.32,S);
 if(roofId==='cable_terrace'||roofId==='bronze_cornice'){
  xnXSRoofRails(B.cx,topY+.32,cz,w+.56,d+.56,0,.28,S);
 }
 if(roofId==='bronze_cornice'){
  const br=xC(XS.bronze);
  for(const sx of[-1,1])for(const sz of[-1,1])xnXSFinial(B.cx+sx*(w/2+.16),topY+.32,cz+sz*(d/2+.16),.85,br);
 }
 return topY+.32;
}

/* dress planned KratorInteriors stairs with side stringers, handrails, and solid ship-stair treads on ladders */
function xsmodDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.tim,rlC=xC(XS.bronze);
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

/* built-in walkable interior floors with stairwell openings + solid timber stairs when KratorInteriors is not bundled */
function xsmodDrawFallbackStairs(H,boxStoreys,col){
 for(const bid in boxStoreys){
  const ST=boxStoreys[bid];if(!ST||ST.length<2)continue;
  const t=H.frame.wallT||.32,sw=1.05;
  for(let i=0;i<ST.length-1;i++){
   const s0=ST[i],s1=ST[i+1],iw=Math.max(2.4,s1.w-2*t),id=Math.max(2.4,s1.d-2*t);
   const run=Math.min(3.1,Math.max(2.0,id-1.3)),rise=s1.y-s0.y,n=Math.max(10,Math.round(rise/.22));
   const sx=s1.cx-iw*.5+sw*.5+.26,sz0=s1.cz-id*.5+.36,sz1=sz0+run;
   const wx0=sx-sw*.5-.08,wx1=sx+sw*.5+.08,wz0=sz0-.08,wz1=sz1+.08;
   const xL=s1.cx-iw*.5,xR=s1.cx+iw*.5,zB=s1.cz-id*.5,zF=s1.cz+id*.5;
   const slab=(ax,az,bx,bz)=>{const w=bx-ax,d=bz-az;if(w>.08&&d>.08)vB('vWood',(ax+bx)*.5,s1.y-.16,(az+bz)*.5,w,.18,d,0,col.tim);};
   slab(wx1,zB,xR,zF);slab(xL,wz1,wx1,zF);slab(xL,zB,wx0,wz1);slab(xL,zB,wx1,wz0);
   const tread=run/n,rh=rise/n;
   for(let k=0;k<n;k++){
    const stY=s0.y+(k+1)*rh,stZ=sz1-(k+.5)*tread;
    vB('vWood',sx,s0.y,stZ,sw,stY-s0.y,tread+.03,0,col.tim);
   }
   for(const sg of[-1,1]){
    const ox=sx+sg*(sw*.5+.04);
    vBeam([ox,s0.y+.12,sz1],[ox,s1.y-.06,sz0],.14,col.tim,'vWood');
    vBeam([ox,s0.y+.96,sz1],[ox,s1.y+.88,sz0],.06,xC(XS.bronze),'vWood');
   }
  }
 }
}

function xsmodDraw(H){
 const seed0=33220+(H.seed%9973);
 reseed(seed0);XS_SEED=H.seed;
 const F=H.frame,St=H.style,S=H.wealth==='poor'?XS_PLAIN:XS_SCHEMES[St.scheme%3];
 const C0=VERN.cur,ownHollow=!!(C0&&!C0.hollow&&H.interior);if(ownHollow)C0.hollow=[];
 const C=VERN.cur,hollow=!!(C&&C.hollow&&H.interior);
 const col={
  wash:xC(xPick(XPAL.wash)),
  mud:xC(xPick(XPAL.earth)),
  tim:xC(xPick(H.wealth==='poor'?XPAL.aged:XPAL.timber)),
  dark:xC(xPick(XPAL.dark)),
  stone:xC(XS.stone)
 };
 let apexY=6,topSpot={x:0,y:4,z:0,r:1.2};

 /* 0. The undercroft (a slope form, 88s DROPS): salvage stone under the main body from the terrace below (F.yU) to the street
    floor (the main body's floor), its back wall onto the lower terrace with the store's door (and a window on a second undercroft
    storey); a cellar is solid with iron grilles. The main body's plinth is the undercroft's top, so it is not drawn twice */
 const UND=F.lower&&F.lower.length&&F.boxes.length?F.boxes[0]:null;
 if(UND){
  const B=UND,uItem=H.wealth==='poor'?'xRubB':'vStone',z0=B.cz-B.D/2,dx=XSMOD.underDoorX(F);
  if(F.nd>0&&hollow){let y=F.yU;F.lower.forEach((h,s)=>{vnBody(uItem,B.cx,y,B.cz,B.W,h,B.D,0,col.stone,{t:F.wallT,floor:s===0?undefined:false});y+=h;});}
  else vB(uItem,B.cx,F.yU,B.cz,B.W,F.plinth-F.yU,B.D,0,col.stone);
  /* a footing a hand wider than the walls, where the terrace meets them */
  vB(uItem,B.cx,F.yU-.3,B.cz,B.W+.3,.32,B.D+.3,0,col.stone);
  if(F.nd>0){
   vnDoor(dx,F.yU,z0,Math.PI,1.05,2.1,'vStone',col.dark,col.tim,false);
   if(F.nd>1){const wy=F.yU+F.lower[0]+.95;vnWin(B.cx-dx+B.cx,wy,z0,Math.PI,.9,1.0,H.wealth==='poor'?'shut':'glass','vStone',col.dark);}
  }else{
   /* the cellar's grilles: two low openings barred with salvaged rod */
   const gy=F.yU+.35,gh=Math.max(.3,F.lower[0]-.75);
   for(const s of[-1,1]){const gx=B.cx+s*B.W*.25;vB('vDarkB',gx,gy,z0-.02,.7,gh,.04,0,xC(0x141414));
    for(let k=0;k<4;k++)vB('vDarkB',gx-.27+k*.18,gy,z0-.06,.04,gh,.04,0,xC(XS.bronze));}
  }
 }

 /* 1. Rectangular bodies (poor salvage shacks, or whitewash ground + coursed panel upper storeys) */
 const boxStoreys={};
 for(let bi=0;bi<F.boxes.length;bi++){
  const B=F.boxes[bi];
  if(B!==UND)vB(H.wealth==='poor'?'xRubB':'vStone',B.cx,0,B.cz,B.W+.45,B.y+.02,B.D+.45,0,col.stone);
  const stList=[];
  if(H.wealth==='poor'){
   /* gather opening holes so xnXSRough / xnXSBottles trim cleanly around doors & windows */
   const holes={};
   if(bi===0){
    const bw=B.W/B.bays;
    for(let s=0;s<B.storeys;s++){
     holes['F.'+s]=[];
     for(let b=0;b<B.bays;b++){
      const pid=H.slots['F.'+s+'.'+b];if(!pid||pid==='blank')continue;
      const u=-B.W/2+bw*(b+.5);
      if(s===0&&b===St.doorBay)holes['F.'+s].push([u-.65,u+.65,0,2.2]);
      else holes['F.'+s].push([u-.55,u+.55,.85,2.0]);
     }
    }
    holes['E.0']=[[-.5,.5,.85,2.0]];holes['W.0']=[[-.5,.5,.85,2.0]];
   }else{
    holes['F.0']=[[-.65,.65,0,2.18]];
   }
   const topY=xsPoorBox(B,H,col,holes);
   for(let s=0;s<B.storeys;s++)stList.push({cx:B.cx,cz:B.cz,y:B.y+(s?B.hs[0]:0),h:B.hs[s],w:B.W,d:B.D,k:1});
   const rTop=xsBoxRoof(B,topY,B.W,B.D,B.cz,H,S,col);
   if(bi===0)topSpot={x:B.cx,y:rTop,z:B.cz,r:Math.min(B.W,B.D)*.28,deck:H.wealth==='poor'?topY+.04:null};   // deck: a poor roof's earth, .28 under its timber rim (rTop)
   if(rTop+2>apexY)apexY=rTop+2;
  }else{
   /* middle / rich: battered whitewash ground storey + bronze/twig band + coursed Ancient panel upper storeys */
   let w=B.W,d=B.D,cz=B.cz,y=B.y,k0=1;
   if(B.flat){
    if(hollow)vnBody('xWashB',B.cx,y,cz,w,B.hs[0],d,0,col.wash,{t:F.wallT});
    else vB('xWashB',B.cx,y,cz,w,B.hs[0],d,0,col.wash);
   }else{
    if(hollow){k0=xnBatterK(w,B.hs[0],d);vnBody('xWashB',B.cx,y,cz,w,B.hs[0],d,0,col.wash,{t:F.wallT,k:1-k0});}
    else k0=xnWall(B.cx,y,cz,w,B.hs[0],d,0,col.wash,'wash');
   }
   stList.push({cx:B.cx,cz,y,h:B.hs[0],w,d,k:k0});
   const wu0=B.flat?w-.12:w*k0-.2,du0=B.flat?d-.12:d*k0-.2;
   xnBand(B.cx,y+B.hs[0]-.36,cz,B.flat?w:w*k0,B.flat?d:d*k0,0,.38);
   y+=B.hs[0];
   let curW=wu0,curD=du0,curCz=cz;
   for(let s=1;s<B.storeys;s++){
    if(s===1&&B.stepDepth){
     const sd=Math.min(B.stepDepth,du0-.6),frontD=du0-sd,frontCz=cz+du0/2-frontD/2;
     /* cable-railed terrace over the stepped-back front portion */
     xnXSRoof(B.cx,y,frontCz,wu0+.4,frontD+.3,0,.28,S);
     const pL=[B.cx-wu0/2-.05,frontCz+frontD/2],pR=[B.cx+wu0/2+.05,frontCz+frontD/2];
     xnXSRail(pL,pR,y+.28,{S});
     curD=sd;curCz=cz-du0/2+sd/2;
    }
    const skipF={};
    if(bi===0){for(let b=0;b<B.bays;b++){const pid=H.slots['F.'+s+'.'+b];if(pid&&pid!=='blank'&&pid!=='covered')skipF[b]=true;}}
    xsPanelCourses(B.cx,y,curCz,curW,B.hs[s],curD,{
     S,pat:St.pat,bays:B.bays,skipF,skipE:bi===0&&s===1,skipW:bi===0&&s===1,wallT:F.wallT,quoins:bi===0,salt:bi*20+s*5
    });
    stList.push({cx:B.cx,cz:curCz,y,h:B.hs[s],w:curW,d:curD,k:1});
    y+=B.hs[s];
   }
   const rTop=xsBoxRoof(B,y,curW,curD,curCz,H,S,col);
   if(bi===0)topSpot={x:B.cx,y:rTop,z:curCz,r:Math.min(curW,curD)*.28};
   if(rTop+2.5>apexY)apexY=rTop+2.5;
  }
  boxStoreys[B.id]=stList;
 }

 /* 2. Tanks & Corner Turret Drums */
 for(let ti=0;ti<F.tanks.length;ti++){
  const T0=F.tanks[ti];
  vB(H.wealth==='poor'?'xRubB':'vStone',T0.cx,0,T0.cz,T0.r*2+.55,T0.y+.02,T0.r*2+.55,0,col.stone);
  if(T0.turret){
   const top=xnXSDrumFace(T0.cx,T0.y,T0.cz,T0.r,T0.h,{
    S,item:T0.verd?'xsPanelV':'xsPanel',pat:T0.verd?null:St.pat,glaze:[0,F.sideSign*Math.PI/2],lit:St.lit
   });
   kput('xsBronzeOct',[T0.cx,top,T0.cz],null,[T0.r*1.14,.18,T0.r*1.14],xC(XS.bronze));
   const dTop=xnXSDome(T0.cx,top+.18,T0.cz,T0.r*1.02,H.wealth==='rich'?'glass':'verd',{lit:St.lit});
   if(dTop+1.5>apexY)apexY=dTop+1.5;
   continue;
  }
  const pre=ti===0?'T.0.':'T1.0.';
  const dA=T0.doorA||0,cuts=[{ry:dA,y0:0,w:1.18,h:2.18}];
  if(H.slots[pre+'1'])cuts.push({ry:dA+1.05,y0:1.25,w:.82,h:.82});
  if(H.slots[pre+'2'])cuts.push({ry:dA-1.05,y0:1.25,w:.82,h:.82});
  const shellC=T0.verd?xC(XS.verd).multiplyScalar(.9):xsFound(11+ti,H.seed%97,0);
  const top=xsTankBody(T0.cx,T0.y,T0.cz,T0.r,T0.h,{
   n:T0.facets,t:F.wallT,verd:T0.verd,c:shellC,cuts,cap:H.slots['F.roof']==='glint_cap'?'flat':'dome'
  });
  if(ti===0&&F.upperPod){
   const P0=F.upperPod;
   kput('xDisc',[T0.cx,top+.06,T0.cz],null,[T0.r+.65,.1,T0.r+.65],col.tim);
   const upT=xnXSTank(T0.cx,top+.14,T0.cz-.35,P0.r,P0.h,{item:'xsDrumV',c:xC(XS.verd).multiplyScalar(.9),cap:'dome',rise:.35});
   if(upT+1>apexY)apexY=upT+1;
  }
  if(ti===0&&!F.boxes.length)topSpot={x:T0.cx,y:top+(H.slots['F.roof']==='glint_cap'?.15:T0.r*.28),z:T0.cz,r:T0.r*.45};
  if(top+2>apexY)apexY=top+2;
 }

 /* 3. Courtyard mosaic pool & girder portal (court_ranges) */
 if(F.pool){
  xnXSPool(F.pool.cx,0,F.pool.cz,F.pool.w,F.pool.d,0,{S});
  const gz=H.lot.d/2-1.2;
  for(const s of[-1,1])xnXSCol(s*1.55,0,gz,3.15,0,{S,s:.26});
  xnXSBeam([-1.95,gz],[1.95,gz],3.48,{S,h:.32});
  xnXSWheel(0,4.05,gz,0,.38,xC(XS.bronze));
 }

 vnReg('Modular Scrap Xanadu house, '+H.wealth+' ('+F.kind+')',0,0,Math.max(H.lot.w,H.lot.d)/2,apexY);

 /* 4. Draw face & tank slots */
 if(F.boxes.length){
  const B0=F.boxes[0],ST0=boxStoreys[B0.id];
  if(B0.id==='wing'){
   const fn=XSMOD_DRAW[H.slots['L.0.0']];
   if(fn)fn({shape:'box',x:B0.cx,y:B0.y,z:B0.cz+B0.D/2,ry:0,bw:B0.W,h:B0.hs[0],sill:.9,wallT:F.wallT,hollow,col,sc:S,H});
  }else{
   const bw=B0.W/B0.bays;
   for(let s=0;s<B0.storeys;s++){
    const st=ST0[s],f=1-(1-st.k)*.45,wt=st.w*f,bws=wt/B0.bays;
    for(let b=0;b<B0.bays;b++){
     const id=H.slots['F.'+s+'.'+b],fn=XSMOD_DRAW[id];if(!fn)continue;
     const x=st.cx-wt/2+bws*(b+.5),z=st.cz+(s===0?st.d*f/2:st.d/2);
     fn({shape:'box',x,y:st.y,z,ry:0,bw:bws,h:st.h,sill:.92,wallT:F.wallT,hollow,col,sc:S,H});
    }
   }
   /* side windows */
   for(const [face,sd] of[['E',1],['W',-1]]){
    for(let s=0;s<Math.min(2,B0.storeys);s++){
     const id=H.slots[face+'.'+s+'.0'],fn=XSMOD_DRAW[id];if(!fn)continue;
     const st=ST0[s],f=1-(1-st.k)*.45;
     fn({shape:'box',x:st.cx+sd*st.w*f/2,y:st.y,z:st.cz,ry:sd*Math.PI/2,bw:Math.min(2.8,st.d*.5),h:st.h,sill:.92,wallT:F.wallT,hollow,col,sc:S,H});
    }
   }
   /* awning */
   const awnId=H.slots['F.awn.'+St.doorBay],awnFn=XSMOD_DRAW[awnId];
   if(awnFn){
    const st=ST0[0],x=st.cx-B0.W/2+bw*(St.doorBay+.5),z=st.cz+st.d/2;
    awnFn({shape:'box',x,y:st.y,z,ry:0,bw,h:st.h,wallT:F.wallT,hollow,col,sc:S,H});
   }
  }
  /* secondary wings */
  if(F.boxes[1]){
   const B1=F.boxes[1],fn=XSMOD_DRAW[H.slots['L.0.0']];
   if(fn){
    const df=B1.doorFace;
    const dx=df==='E'?B1.cx+B1.W/2:df==='W'?B1.cx-B1.W/2:B1.cx;
    const dz=df?B1.cz:B1.cz+B1.D/2,dry=df==='E'?Math.PI/2:df==='W'?-Math.PI/2:0;
    fn({shape:'box',x:dx,y:B1.y,z:dz,ry:dry,bw:B1.W,h:B1.hs[0],sill:.9,wallT:F.wallT,hollow,col,sc:S,H});
   }
  }
  if(F.boxes[2]){
   const B2=F.boxes[2],fn=XSMOD_DRAW[H.slots['R.0.0']];
   if(fn)fn({shape:'box',x:B2.cx-B2.W/2,y:B2.y,z:B2.cz,ry:-Math.PI/2,bw:B2.W,h:B2.hs[0],sill:.9,wallT:F.wallT,hollow,col,sc:S,H});
  }
 }

 for(let ti=0;ti<F.tanks.length;ti++){
  const T0=F.tanks[ti];if(T0.turret)continue;
  const pre=ti===0?'T.0.':'T1.0.',dA=T0.doorA||0;
  const dFn=XSMOD_DRAW[H.slots[pre+'0']];
  if(dFn){const p=[T0.cx+Math.sin(dA)*T0.r,T0.cz+Math.cos(dA)*T0.r];
   dFn({shape:'tank',x:p[0],y:T0.y,z:p[1],ry:dA,bw:1.8,h:T0.h,sill:.95,wallT:F.wallT,hollow,col,sc:S,H});}
  for(const [si,da] of[['1',1.05],['2',-1.05]]){
   const wFn=XSMOD_DRAW[H.slots[pre+si]];if(!wFn)continue;
   const a=dA+da,p=[T0.cx+Math.sin(a)*T0.r,T0.cz+Math.cos(a)*T0.r];
   wFn({shape:'tank',x:p[0],y:T0.y,z:p[1],ry:a,bw:1.4,h:T0.h,sill:.95,wallT:F.wallT,hollow,col,sc:S,H});
  }
  if(ti===0&&!F.boxes.length){
   const awnFn=XSMOD_DRAW[H.slots['F.awn.0']];
   if(awnFn)awnFn({shape:'tank',x:T0.cx+Math.sin(dA)*T0.r,y:T0.y,z:T0.cz+Math.cos(dA)*T0.r,ry:dA,bw:2.4,h:T0.h,wallT:F.wallT,hollow,col,sc:S,H});
  }
 }

 /* 5. Roof top feature */
 {const tFn=XSMOD_DRAW[H.slots['top.0']];
  if(tFn){
   const tz=H.slots['top.0']==='wheel_crest'&&F.boxes[0]?F.boxes[0].cz+F.boxes[0].D/2-.15:topSpot.z;
   tFn({x:topSpot.x,y:topSpot.y,z:tz,ry:0,spanR:topSpot.r,deck:topSpot.deck,col,sc:S,H});
  }}

 /* 6. Flush hollow walls & planned interior structure (with fallback stairs when KratorInteriors is absent) */
 if(hollow){
  if(C.hollow.length)vnHollowFlush(C);
  if(typeof KratorInteriors!=='undefined'&&KratorInteriors&&KratorInteriors.sets){
   vnIxStructure(C,H.interior);
   xsmodDressIxStairs(H,col);
  }else{
   xsmodDrawFallbackStairs(H,boxStoreys,col);
  }
  C.hollow.length=0;
 }else{
  xsmodDrawFallbackStairs(H,boxStoreys,col);
 }
 if(ownHollow&&C0)C0.hollow=null;
}

let XSMOD_FIT_SET=false;
function xsEnsureDrumPrograms(){
 if(typeof KratorInteriors==='undefined'||!KratorInteriors.PROGRAMS||KratorInteriors.PROGRAMS.xs_drum)return;
 const IX=KratorInteriors,ITEM=IX.ITEM_ROLES,FOOD=IX.FOOD_ROLES,SEATS=IX.SEAT_TYPES,SURFACE=IX.SURFACE_GROUP;
 IX.PROGRAMS.xs_drum={
  require:[{need:'chest',types:['storage'],roles:ITEM,n:1},{need:'food',types:['storage','vessel','stack'],roles:FOOD,anchors:['floor','wall'],n:1},{need:'hearth',types:['stove','brazier'],n:1}],
  optional:[{types:SEATS,max:1},{types:['shelf','rack'],max:1},{types:['lamp'],max:1},{types:['rug'],max:1},SURFACE],extra:5
 };
 IX.PROGRAMS.xs_bunk={
  require:[{need:'chest',types:['storage'],roles:ITEM,n:1}],
  optional:[{types:['lamp'],max:1},{types:['rug'],max:1},{types:['shelf'],max:1}],extra:4
 };
 IX.KIND_ALIAS.xs_drum=['cottage','living','bedroom'];
 IX.KIND_ALIAS.xs_bunk=['bedroom'];
}
function xsmodBuild(wealth,G,o){
 o=o||{};const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 xsEnsureDrumPrograms();
 if(!XSMOD_FIT_SET&&typeof KratorInteriors!=='undefined'&&KratorInteriors.sets&&VERN.interiors){
  XSMOD_FIT_SET=true;
  XSMOD.setFit(it=>KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'})
   .buildings.every(B=>{const R=B.report||{};return!(R.warnings||[]).length&&!(R.unreached||[]).length;}));
 }
 const seed=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(33221,wi,v):KRAND.hash(33221,wi,v));
 /* a packer's town options for this proto (tools/kit_pack.py's _xProto sets XMOD_PROTO_OPTS around one XAK.proto call: the
    menu's entries, kits/xanadu/scrap-mod-menu.json): the slope form and the frame; the def's own o wins */
 const P=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;
 if(P){o=Object.assign({},o);for(const k of['frame','drop'])if(o[k]==null&&P[k]!=null)o[k]=P[k];}
 const H=o.house||XSMOD.house({wealth,seed,id:o.id!=null?o.id:'xa_scrap_mod_'+wealth+'#'+v,world:o.world,drop:o.drop||undefined,frame:o.frame||undefined});
 if(G&&G.userData)G.userData.xmod=H;
 if(VERN.cur&&VERN.interiors)VERN.cur.ixItem=H.interior;
 xsmodDraw(H);
}
function buildXaScrapModPoor(G,o){reseed(33221+((o&&o.v)|0));xsmodBuild('poor',G,o);}
function buildXaScrapModMiddle(G,o){reseed(33231+((o&&o.v)|0));xsmodBuild('middle',G,o);}
function buildXaScrapModRich(G,o){reseed(33241+((o&&o.v)|0));xsmodBuild('rich',G,o);}

if(typeof XA!=='undefined'&&XA.def){
 XA.def({key:'xa_scrap_mod_poor',name:'Modular Scrap House (poor)',family:'Scrap modular — poor',
  tags:{type:['single-family dwelling'],wealth:'poor',lit:false,culture:'xanadu-scrap'},w:14,d:14,h:11,fw:13,fd:13,nv:6,build:buildXaScrapModPoor});
 XA.def({key:'xa_scrap_mod_middle',name:'Modular Scrap House (middle)',family:'Scrap modular — middle',
  tags:{type:['single-family dwelling'],wealth:'common',lit:false,culture:'xanadu-scrap'},w:17,d:17,h:15,fw:16,fd:16,nv:6,build:buildXaScrapModMiddle});
 XA.def({key:'xa_scrap_mod_rich',name:'Modular Scrap House (rich)',family:'Scrap modular — rich',
  tags:{type:['single-family dwelling'],wealth:'rich',lit:true,culture:'xanadu-scrap'},w:24,d:23,h:19,fw:23,fd:22,nv:6,build:buildXaScrapModRich});
}
if(typeof module!=='undefined')module.exports={xsmodDraw,xsmodBuild};
