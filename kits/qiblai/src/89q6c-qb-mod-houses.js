/* ================================================================= QIBLAI: modular houses, the frame and defs (PLAN-MODULAR-HOUSES.md)
   [draw]. qmodDraw(H) draws a QMOD record (89q6a) in the def's local frame: rubble or ashlar plinth, crisp battered storeys
   (qnCube, or vnBody when VERN.interiors is on: hollow by construction, never listed by QB_SHELLREC), string courses, walked
   parapet roof (0.9 m, slab cut under the planned roof step when hollow), roof step(s) flush with the back wall, slots through
   QMOD_DRAW (89q6b), roof tops (including rich small gilt finials / corner victory banners), and rich electric lamps.
   Defs: qb_mod_poor, qb_mod_middle, qb_mod_rich on QB.def. Seeds 33200-33299 (free Qiblai house seed block). */
const QMOD_T={poor:.35,middle:.4,rich:.45};
const QMOD_TRIM={blue:XPAL.blue,red:XPAL.red,turquoise:XPAL.turquoise,green:XPAL.green};
const QMOD_VALC={white:XPAL.white,saffron:XPAL.saffron,red:XPAL.red};

function qmodWall(H,x,y,z,w,h,d,c){const C=VERN.cur;
 if(C&&C.hollow&&H.interior){const k=qnBatK(w,h,d);vnBody('xWashB',x,y,z,w,h,d,0,c,{t:QMOD_T[H.wealth],k:1-k});return k;}
 return qnCube(x,y,z,w,h,d,0,c,'wash');}

function qmodCols(H){const S=H.style,poor=H.wealth==='poor';
 const R=S.sp!=null?qnRingC('lay',{sp:S.sp}):qnRingC('lay');
 const wall=poor&&S.sp==null?R.wall.clone().multiplyScalar(rr(.88,.95)):R.wall;
 const trim=S.sp!=null?R.trim:xC(QMOD_TRIM[S.trim]||XPAL.blue);
 const tim=xC(xPick(poor?XPAL.aged:XPAL.timber));
 return{wall,trim,tim,leaf:poor?tim:xC(xPick(XPAL.dark)),dark:xC(xPick(XPAL.dark)),
  stone:xC(xPick(QSTONE)),rubble:xC(xPick(XPAL.rubble)),cloth:xC(xPick(XPAL.cloth)),
  valC:xC(QMOD_VALC[S.valC]||XPAL.saffron),gold:xC(xPick(XPAL.gold)),band:R.band||xC(XPAL.maroon)};}

/* walked parapet roof (0.9 m), cutting the slab under the planned roof step when hollow */
function qmodRoof(H,T,col){const id=H.slots['F.roof'],cx=T.cx,cz=T.cz,tw=T.w*T.k,td=T.d*T.k,y=T.y+T.h;
 const st0=H.interior&&H.interior.steps&&H.interior.steps[0];
 const C0=VERN.cur,hole=st0&&!st0.closed&&C0&&C0.hollow?[st0.cx-st0.w/2-cx,st0.cx+st0.w/2-cx,st0.cz-st0.d/2-cz,st0.cz+st0.d/2-cz]:null;
 const corner=id==='flagCorner'?'flag':null;
 const top=xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{parapet:.9,corner,hole});
 if(id==='fodder')xnFodder(cx,top-.85,cz+td/2-.35,Math.max(1,tw-1.4),0);
 return{cx,cz,w:tw,d:td,y,deck:y+.3,top};}

/* roof steps (hut, room, room2): flush with the back wall, hollow when planned, door facing front terrace */
function qmodSteps(H,R,col){const steps=(H.interior&&H.interior.steps)||[],out=[];
 const C=VERN.cur,hollow=!!(C&&C.hollow);
 for(let i=0;i<steps.length;i++){const st=steps[i],open=hollow&&!st.closed;
  vnReg('roof step '+i+' (step.0)',st.cx,st.cz,Math.max(st.w,st.d)/2,st.y+st.h+.6);
  const k=open?qnBatK(st.w,st.h,st.d):qnCube(st.cx,st.y,st.cz,st.w,st.h,st.d,0,col.wall,'wash');
  if(open)vnBody('xWashB',st.cx,st.y,st.cz,st.w,st.h,st.d,0,col.wall,{t:QMOD_T[H.wealth],k:1-k,floor:false});
  const next=steps[i+1];
  const hole=next&&open?[next.cx-next.w/2-st.cx,next.cx+next.w/2-st.cx,next.cz-next.d/2-st.cz,next.cz+next.d/2-st.cz]:null;
  const top=xnFlatRoof(st.cx,st.y+st.h,st.cz,st.w*k,st.d*k,0,col.wall,{parapet:.5,hole});
  qnDoor(st.door[0],st.y,st.door[1],0,.88,1.8,{c:col.trim,leaf:col.leaf,val:false,step:false});
  if(H.wealth!=='poor'&&st.w>=4.4){
   const wxOff=Math.min(st.w*.28,Math.max(0,st.w*k*.5-(.55*.5+.57)-.10));
   if(wxOff>.55)for(const sd of[-1,1])xnTibWin(st.cx+sd*wxOff,st.y+.8,st.cz+st.d/2-.04,0,.55,.72,H.style.lit&&xLit()?'lit':'glass',col.trim,{noVal:true});}
  out.push({cx:st.cx,cz:st.cz,w:st.w*k,d:st.d*k,y:st.y,top});}
 return out;}

/* roof tops: flag mast, prayer flags, firewood, planter, incense burner, and rich small gilt ornament */
function qmodTops(H,R,steps,col){const y=R.deck,tops=Object.keys(H.slots).filter(k=>k.startsWith('top.')).sort();
 const stTop=steps.length?steps[steps.length-1]:null;
 let usedFL=false,usedFR=false,usedBL=false;
 for(const slot of tops){const id=H.slots[slot];
  if(id==='mast'){const mx=R.cx-R.w/2+.45,mz=R.cz-R.d/2+.45;vnReg('flag mast ('+slot+')',mx,mz,.4,R.top+3.2);
   vPst('vPost',mx,R.top,mz,.05,3.0,col.tim);qnFlags([mx,R.top+2.9,mz],[R.cx+R.w/2-.4,R.top+.15,R.cz+R.d/2-.4]);}
  else if(id==='flags'){vnReg('prayer flags ('+slot+')',R.cx,R.cz,R.w/2,R.top+2.4);
   const ay=stTop?stTop.top:R.top+1.8,az=stTop?stTop.cz:R.cz-R.d/2+.4;
   for(const s of[-1,1])qnFlags([R.cx+s*(stTop?stTop.w*.25:.5),ay,az],[R.cx+s*(R.w/2-.35),R.top,R.cz+R.d/2-.35]);}
  else if(id==='woodpile'&&!usedBL){usedBL=true;const wx=R.cx-R.w/2+.9,wz=R.cz+R.d/2-.9;vnReg('woodpile ('+slot+')',wx,wz,.6,y+.9);
   for(let i=0;i<3;i++)vB('vWood',wx+i*.42,y,wz,.34,.75,1.0,0,col.tim);}
  else if(id==='planter'&&!usedFR){usedFR=true;const px=R.cx+R.w/2-.95,pz=R.cz+R.d/2-.85;vnReg('planter ('+slot+')',px,pz,.6,y+.6);
   vnPlanter(px,y,pz,1.1,.48,0,col.tim);}
  else if(id==='burner'&&!usedFL){usedFL=true;const bx=R.cx-R.w/2+1.0,bz=R.cz+R.d/2-.95;vnReg('incense burner ('+slot+')',bx,bz,.5,y+1.4);
   kput('xDrumS',[bx,y,bz],null,[.38,.82,.38],col.stone);kput('xBulbG',[bx,y+.82,bz],null,[.32,.42,.32],col.gold);}
  else if(id==='giltFinial'){const T=stTop||R,fy=T.top;vnReg('gilt roof finials ('+slot+')',T.cx,T.cz,T.w/2,fy+.9);
   for(const sx of[-1,1]){const fx=T.cx+sx*(T.w/2-.22),fz=T.cz+T.d/2-.22;
    kput('xConeG',[fx,fy,fz],null,[.14,.48,.14],col.gold);vBall('xGold',fx,fy+.52,fz,.09,col.gold);}}
  else if(id==='victoryBanner'){vnReg('corner victory banners ('+slot+')',R.cx,R.cz,R.w/2,R.top+1.6);
   for(const sx of[-1,1]){const bx=R.cx+sx*(R.w/2-.3),bz=R.cz+R.d/2-.3;qnBanner(bx,R.top,bz,1.4,col.gold);}}}}

/* built-in walkable interior floors with stairwell openings + solid timber stairs when KratorInteriors is not bundled */
function qmodDrawFallbackStairs(H,ST,col){
 if(!ST||ST.length<2)return;
 const t=QMOD_T[H.wealth]||.4,sw=1.15;
 for(let i=0;i<ST.length-1;i++){
  const s0=ST[i],s1=ST[i+1],iw=Math.max(2.4,s1.w*s1.k-2*t),id=Math.max(2.4,s1.d*s1.k-2*t);
  const run=Math.min(3.2,Math.max(2.1,id-1.6)),rise=s1.y-s0.y,n=Math.max(8,Math.round(rise/.22));
  const sx=s0.cx-iw*.5+sw*.5+.28,sz0=s0.cz-id*.5+.45,sz1=sz0+run;
  /* upper floor slab split cleanly around the stairwell opening [sx-sw/2-.08 .. sx+sw/2+.08, sz0-.08 .. sz1+.08] */
  const wx0=sx-sw*.5-.08,wx1=sx+sw*.5+.08,wz0=sz0-.08,wz1=sz1+.08;
  const xL=s1.cx-iw*.5,xR=s1.cx+iw*.5,zB=s1.cz-id*.5,zF=s1.cz+id*.5;
  const slab=(ax,az,bx,bz)=>{const w=bx-ax,d=bz-az;if(w>.08&&d>.08)vB('qPlankB',(ax+bx)*.5,s1.y-.16,(az+bz)*.5,w,.18,d,0,col.tim);};
  slab(wx1,zB,xR,zF);          /* main right floor beside stairwell */
  slab(xL,wz1,wx1,zF);         /* front landing strip past stair foot */
  slab(xL,zB,wx0,wz1);         /* thin left margin if any */
  slab(xL,zB,wx1,wz0);         /* back landing strip behind stair head */
  /* walkable solid timber stair steps rising from s0.y to s1.y (climbing toward -z back wall) */
  const tread=run/n,rh=rise/n;
  for(let k=0;k<n;k++){
   const stY=s0.y+(k+1)*rh,stZ=sz1-(k+.5)*tread;
   vB('vWood',sx,s0.y,stZ,sw,stY-s0.y,tread+.03,0,col.tim);
  }
  /* side stringers, handrails & upper stairwell guard */
  for(const sg of[-1,1]){
   const ox=sx+sg*(sw*.5+.04);
   vBeam([ox,s0.y+.12,sz1],[ox,s1.y-.06,sz0],.14,col.tim,'vWood');
   vBeam([ox,s0.y+.96,sz1],[ox,s1.y+.88,sz0],.06,col.trim||col.tim,'vWood');
   vB('vWood',ox,s0.y,sz1,.07,.96,.07,0,col.tim);
   vB('vWood',ox,s1.y,sz0,.07,.88,.07,0,col.tim);
  }
  vB('vWood',wx1+.04,s1.y,(wz0+wz1)*.5,.08,.92,wz1-wz0,0,col.tim);
 }
}

/* one slot's context on face F (+z), E (+x) or W (-x): plumb columns use the top storey's plan width */
function qmodSlotCtx(H,ST,topPlan,slot,col){const F=H.frame,m=slot.split('.'),face=m[0],s=+m[1],b=+m[2];
 const st=ST[s];if(!st)return null;const sill=s?.85:.9,t=sill+.55,f=1-(1-st.k)*t/st.h;
 if(face==='F'){const wt=topPlan.w,bw=wt/F.bays,u=-wt/2+bw*(b+.5);
  return{x:st.cx+u,z:st.cz+st.d*f/2,zb:st.cz+st.d/2,ry:0,y:st.y,h:st.h,bw,s,sill,top:s===ST.length-1,col,H,slot,P:F.plinth,face,b,st,wallW:st.w*f,wallU:u};}
 const fc=F.faces.find(q=>q.id===face);if(!fc)return null;const sd=fc.side,dt=topPlan.d,bw=dt/fc.bays,v=-dt/2+bw*(b+.5);
 return{x:st.cx+sd*st.w*f/2,z:st.cz+v,zb:st.cx+sd*st.w/2,ry:sd*Math.PI/2,y:st.y,h:st.h,bw,s,sill,top:s===ST.length-1,col,H,slot,P:F.plinth,face,b,st,wallW:st.d*f,wallU:v};}

function qmodDraw(H){reseed(33201+(H.seed%97));const F=H.frame,S=H.style,col=qmodCols(H),P=F.plinth;
 const C0=VERN.cur,ownHollow=!!(C0&&!C0.hollow&&H.interior);if(ownHollow)C0.hollow=[];
 const hAll=P+F.hs.reduce((a,b)=>a+b,0)+3.2;
 vnReg('Modular house, '+H.wealth+' ('+F.kind+', '+F.bays+' bays, '+F.storeys+' storeys)',F.cx,F.cz,Math.max(F.W,F.D)/2,hAll);
 /* a slope form (89q6a DROPS): the undercroft in coursed stone from the terrace below (F.yU) up to the street floor, under the
    whole house, its back wall (z-) onto the lower terrace with the store's door (a window on a second storey); a cellar is solid,
    lit by iron grilles. It is the house's plinth, so the plinth is not drawn over it */
 if(F.lower&&F.lower.length){const uItem=F.plinthKind==='rubble'?'xRubB':'qAshB',uC=F.plinthKind==='rubble'?col.rubble:col.stone,z0=F.cz-F.D/2,dx=QMOD.underDoorX(F);
  const C1=VERN.cur;
  if(F.nd>0&&C1&&C1.hollow&&H.interior){let y=F.yU;F.lower.forEach((h,s)=>{vnBody(uItem,F.cx,y,F.cz,F.W,h,F.D,0,uC,{t:QMOD_T[H.wealth],floor:s===0?undefined:false});y+=h;});}
  else vB(uItem,F.cx,F.yU,F.cz,F.W,P-F.yU,F.D,0,uC);
  vB(uItem,F.cx,F.yU-.3,F.cz,F.W+.3,.32,F.D+.3,0,uC);
  vB('qAshB',F.cx,P-.12,F.cz,F.W,.12,F.D+.16,0,col.stone.clone().multiplyScalar(1.06));
  if(F.nd>0){vnDoor(dx,F.yU,z0,Math.PI,1.05,2.1,'vWood',col.dark,col.tim,false);
   if(F.nd>1){const wy=F.yU+F.lower[0]+.9;for(const sx of[-1,1])vnWin(F.cx+sx*F.W*.3,wy,z0,Math.PI,.7,.9,'shut','vWood',col.trim);}}
  else{const gy=F.yU+.35,gh=Math.max(.3,F.lower[0]-.75);
   for(const sd of[-1,1]){const gx=F.cx+sd*F.W*.25;vB('vDarkB',gx,gy,z0-.02,.7,gh,.04,0,xC(0x141414));
    for(let k=0;k<4;k++)vB('vDarkB',gx-.27+k*.18,gy,z0-.06,.04,gh,.04,0,col.dark);}}}
 else if(F.plinthKind==='rubble')vB('xRubB',F.cx,0,F.cz,F.W,P,F.D,0,col.rubble);
 else qnPlinth(F.cx,F.cz,F.W,F.D,P,0,col.stone);
 /* stacked battered storeys (hollow when VERN.interiors is on; never qnStack) */
 const ST=[];let y=P,w=F.W,d=F.D;
 const lineC=S.course==='brown'?xC(0x6a5a4a):xC(XPAL.black);
 for(let i=0;i<F.storeys;i++){const h=F.hs[i],k=qmodWall(H,F.cx,y,F.cz,w,h,d,col.wall);
  ST.push({cx:F.cx,cz:F.cz,y,h,w,d,k});y+=h;w*=k;d*=k;
  if(i<F.storeys-1&&S.course!=='none')vB('xPaint',F.cx,y-.07,F.cz,w,0.09,d+.06,0,lineC);}
 const topPlan={w,d};
 const R=qmodRoof(H,ST[ST.length-1],col);
 const steps=qmodSteps(H,R,col);
 /* every slot through QMOD_DRAW */
 for(const slot of Object.keys(H.slots)){const id=H.slots[slot];
  if(slot==='F.roof'||slot==='step.0'||slot==='U.0.0'||slot.startsWith('top.'))continue;
  const fn=QMOD_DRAW[id];if(!fn){reportErr('qmod: no part '+id+' for '+slot);continue;}
  let c;if(slot.indexOf('.awn.')>0){c=qmodSlotCtx(H,ST,topPlan,'F.0.'+slot.split('.')[2],col);if(c)c.slot=slot;}
  else c=qmodSlotCtx(H,ST,topPlan,slot,col);
  if(!c)continue;
  /* side faces (E/W): c.zb is the face x at base, swap into (x,z) properly for doors/shop on E */
  if(c.face==='E'||c.face==='W'){const xBase=c.zb;c.zb=c.z;if(QMOD.PARTS[id].slot==='door')c.x=xBase;}
  fn(c);}
 qmodTops(H,R,steps,col);
 /* electric lamps beside rich front door */
 if(S.lit&&xLit()){const dc=qmodSlotCtx(H,ST,topPlan,'F.0.'+S.doorBay,col);
  if(dc){const off=Math.min(dc.bw*.42,1.6);vnLamp(dc.x-off,P+2.4,dc.zb,0);vnLamp(dc.x+off,P+2.4,dc.zb,0);}}
 /* hollow: flush cut walls and plan record's rooms inside; fallback draws walkable upper floor slabs with stairwells + solid timber stairs when KratorInteriors is absent */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){vnHollowFlush(C);if(typeof KratorInteriors!=='undefined'&&KratorInteriors&&KratorInteriors.sets){vnIxStructure(C,H.interior);qmodDressIxStairs(H,col);}else qmodDrawFallbackStairs(H,ST,col);C.hollow.length=0;}
 else{qmodDrawFallbackStairs(H,ST,col);}
 if(ownHollow&&C0)C0.hollow=null;}

function qmodDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.tim||col.stone,rlC=col.trim||stC;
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

let QMOD_FIT_SET=false;
function qmodBuild(wealth,G,o){o=o||{};const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 if(!QMOD_FIT_SET&&typeof KratorInteriors!=='undefined'&&KratorInteriors.sets&&VERN.interiors){QMOD_FIT_SET=true;
  QMOD.setFit(it=>KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'}).buildings.every(B=>{const R=B.report||{};return!(R.warnings||[]).length&&!(R.unreached||[]).length;}));}
 const seed=o.seed!=null?o.seed:KMODHOUSE.seedFor(33201,wi,v);
 /* a packer's town options for this proto (tools/kit_pack.py's _xProto sets XMOD_PROTO_OPTS around one XAK.proto call: the menu's
    entries, kits/qiblai/mod-menu.json): the slope form; the def's own o wins */
 const PO=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;
 const drop=o.drop!=null?o.drop:(PO&&PO.drop)||undefined;
 const H=o.house||QMOD.house({wealth,seed,id:o.id!=null?o.id:'qb_mod_'+wealth+'#'+v,world:o.world,ends:o.ends,sp:o.sp,kind:o.kind,run:o.run,drop});
 G.userData.xmod=H;qmodDraw(H);}
function buildQbModPoor(G,o){reseed(33211+(o.v|0));qmodBuild('poor',G,o);}
function buildQbModMiddle(G,o){reseed(33221+(o.v|0));qmodBuild('middle',G,o);}
function buildQbModRich(G,o){reseed(33231+(o.v|0));qmodBuild('rich',G,o);}

QB.def({key:'qb_mod_poor',name:'Modular house (poor)',family:'Modular houses — poor',tags:QTAG('poor',['single-family dwelling']),w:7.2,d:10,h:11,fw:7.2,fd:10,nv:8,build:buildQbModPoor});
QB.def({key:'qb_mod_middle',name:'Modular house (middle)',family:'Modular houses — middle',tags:QTAG('middle',['single-family dwelling']),w:9,d:12,h:15,fw:9,fd:12,nv:8,build:buildQbModMiddle});
QB.def({key:'qb_mod_rich',name:'Modular house (rich)',family:'Modular houses — rich',tags:QTAG('rich',['single-family dwelling']),w:13,d:16,h:19,fw:13,fd:16,nv:8,build:buildQbModRich});
