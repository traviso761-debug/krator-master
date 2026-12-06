/* ================================================================= DALAB: modular houses, the parts (PLAN-REVAMP.md D-R1 & D-R4)
   [draw]. DMOD_DRAW[part](c) draws each Dalab modular part in the local house frame:
   - Doors & windows cut cleanly into hollow drums (dnDrumBody) and hollow boxes (vnBody) with zero dark backing voids.
   - Simplified commoner painted letters ('simple_letters', ruling #9), radiating all-seeing Eye sun-discs ('eye_disc', #11),
     everyday sun-basking benches/pergolas/terraces/loggias (#12), living hedgerows, gourd arbours, bioluminescent plant beds
     ('glow_garden', #1/#2), and tightly latticed living tree canopies ('lattice_canopy', #1). */
const DMOD_DRAW={};
(function(){
 'use strict';
 const TAU0=Math.PI*2;
 const at=(c,u,o)=>loc(c.x,c.z,u,o,c.ry);

 /* helper: draw an open or closed door on a drum facet (where vnBody's 4-wall matcher doesn't apply) or delegate to vnDoor on boxes */
 function drumOrBoxDoor(c,w,h,frameItem,fc,leafC){
  if(c.shape==='box'){
   vnDoor(c.x,c.y,c.z,c.ry,w,h,frameItem||'vWood',fc,leafC,true);
   return;
  }
  if(!c.hollow){
   const p=at(c,0,.05);
   vnDoor(p[0],c.y,p[1],c.ry,w,h,frameItem||'vWood',fc,leafC,true);
   return;
  }
  /* hollow drum doorway: frame jambs, lintel, threshold step, and swung-open leaf inside the drum (zero dark recess) */
  const fi=frameItem||'vWood';
  for(const s of[-1,1]){const q=at(c,s*(w/2+.09),.08);vB(fi,q[0],c.y,q[1],.18,h+.16,.22,c.ry,fc);}
  const lp=at(c,0,.08);vB(fi,lp[0],c.y+h+.04,lp[1],w+.44,.2,.26,c.ry,fc);
  const st=at(c,0,.42);vB(fi==='vStone'?'vStone':'vWood',st[0],c.y-.16,st[1],w+.5,.16,.72,c.ry,fc);
  const lf=at(c,-w/2+.05,-c.wallT-w*.44);
  kput('vWood',[lf[0],c.y+h/2,lf[1]],vQ(c.ry+Math.PI/2,0,0),[w*.9,h-.06,.06],leafC||fc);
 }

 function drumOrBoxWin(c,w,h,kind,frameItem,fc,shutters){
  if(c.shape==='box'){
   vnWin(c.x,c.y+c.sill,c.z,c.ry,w,h,kind,frameItem||'vWood',fc,!!shutters);
   return;
  }
  if(!c.hollow){
   const p=at(c,0,.05);
   vnWin(p[0],c.y+c.sill,p[1],c.ry,w,h,kind,frameItem||'vWood',fc,!!shutters);
   return;
  }
  /* hollow drum window: frame + optional clear glazing, no dark backing card */
  const fi=frameItem||'vWood',y=c.y+c.sill;
  for(const s of[-1,1]){const q=at(c,s*(w/2+.07),.08);vB(fi,q[0],y-.06,q[1],.14,h+.14,.18,c.ry,fc);}
  const p=at(c,0,.08);vB(fi,p[0],y+h,p[1],w+.28,.14,.2,c.ry,fc);vB(fi,p[0],y-.1,p[1],w+.32,.1,.24,c.ry,fc);
  if(kind==='glass'){const g=at(c,0,-c.wallT*.3);vB('vWinGlass',g[0],y,g[1],w,h,.05,c.ry);}
  if(shutters){for(const s of[-1,1]){const q=at(c,s*(w/2+.26),.16);vB('vWood',q[0],y,q[1],w*.42,h,.05,c.ry,fc);}}
 }

 /* civilian turquoise stepped-fret inlay (never priest-only dReliefRd; ruling #9) */
 function dnTqFret(x,y,z,ry,w,h){const f=loc(x,z,0,.1,ry);vB('dReliefTq',f[0],y,f[1],w,h,.16,ry);}

 /* ---------------------------------------------------------------- doors */
 DMOD_DRAW.earth_arch=c=>{
  drumOrBoxDoor(c,1.0,2.0,'dEarth',c.col.earthDark,c.col.wood);
  const a=at(c,0,.14);vB('dEarth',a[0],c.y+2.02,a[1],1.48,.28,.28,c.ry,c.col.turq);
 };
 DMOD_DRAW.post_door=c=>drumOrBoxDoor(c,1.05,2.05,'vWood',c.col.wood,c.col.woodDark);
 DMOD_DRAW.scrap_leaf=c=>drumOrBoxDoor(c,.95,1.95,'vWood',c.col.woodGrey,vC(0xc8c2b4));
 DMOD_DRAW.double_timber=c=>{
  drumOrBoxDoor(c,1.5,2.15,'vWood',c.col.wood,c.col.woodDark);
  const a=at(c,0,.16);dnTqFret(a[0],c.y+2.2,a[1],c.ry,1.7,.34);
 };
 DMOD_DRAW.shop_front=c=>{
  drumOrBoxDoor(c,1.05,2.1,'vWood',c.col.wood,c.col.woodDark);
  const ct=at(c,.82,.38);vB('vWood',ct[0],c.y,ct[1],1.05,.88,.48,c.ry,c.col.wood);
  const aw=at(c,.35,.68);vB('dHideBox',aw[0],c.y+2.22,aw[1],2.3,.08,1.15,c.ry,c.col.hide);
 };
 DMOD_DRAW.trilithon_door=c=>{
  drumOrBoxDoor(c,1.65,2.35,'vStone',c.col.stone,c.col.woodDark);
  for(const s of[-1,1]){const p=at(c,s*1.08,.18);vB('vStone',p[0],c.y,p[1],.48,2.45,.42,c.ry,c.col.stone);}
  const lp=at(c,0,.2);vB('vStone',lp[0],c.y+2.42,lp[1],2.8,.48,.48,c.ry,c.col.stone);
  dnTqFret(lp[0],c.y+2.48,lp[1],c.ry,2.3,.36);
 };

 /* ---------------------------------------------------------------- windows */
 DMOD_DRAW.win_none=()=>{};
 DMOD_DRAW.hearth_win=c=>{
  drumOrBoxWin(c,.75,.7,'open','vWood',c.col.wood,false);
  /* when hollow, recess the warm fire glow inside the room so the window opening stays clear */
  const fp=at(c,0,c.hollow?-c.wallT-.22:.04);
  dnHearth(fp[0],c.y+c.sill,fp[1],c.ry,.68,.62);
 };
 DMOD_DRAW.slit_win=c=>drumOrBoxWin(c,.42,.85,'open','vStone',c.col.stone,false);
 DMOD_DRAW.lattice_win=c=>{
  drumOrBoxWin(c,.85,.8,'open','vWood',c.col.wood,false);
  const g=at(c,0,c.hollow?-c.wallT*.25:.08),y=c.y+c.sill;
  for(const dx of[-.2,0,.2])vB('vWood',g[0]+Math.cos(c.ry)*dx,y+.04,g[1]-Math.sin(c.ry)*dx,.04,hOr(.72),.04,c.ry,c.col.thatch);
  for(const dy of[.24,.48])vB('vWood',g[0],y+dy,g[1],.78,.04,.04,c.ry,c.col.thatch);
 };
 function hOr(v){return v;}
 DMOD_DRAW.shutter_win=c=>drumOrBoxWin(c,.92,.9,'open','vWood',c.col.wood,true);
 DMOD_DRAW.glazed_win=c=>drumOrBoxWin(c,.95,.95,'glass','vWood',c.col.wood,true);
 DMOD_DRAW.god_pane=c=>{
  if(c.hollow){
   drumOrBoxWin(c,1.0,1.05,'glass','vStone',c.col.stone,false);
   const g=at(c,0,.35);kput('dGodHalo',[g[0],c.y+c.sill+.52,g[1]],vQ(c.ry,0,0),[2.1,2.0,1],null);
  }else{
   const p=at(c,0,.05);dnGodWin(p[0],c.y+c.sill,p[1],c.ry,1.0,1.05,'vStone',c.col.stone);
  }
 };

 /* ---------------------------------------------------------------- crowns (sculpted radiating Eye sun-disc totem #11) */
 function drawRadiatingEye(x,y,z,ry,s,col){
  /* Sculpted Tiwanaku / Cahokian gilded sun-eye medallion:
     - bevel-rimmed round beaten-gold medallion (dGiltDisc) + concentric bronze & gold torus nimbus (dRing, dGiltRing)
     - 16 alternating sculpted diamond-tapered sun-rays (dGiltRay) + solar bead tips on cardinal rays
     - 3D double-sided cabochon Eye: convex cream sclera dome, curved gold upper & lower almond eyelids,
       glazed turquoise iris cabochon, and mirror-obsidian pupil lens */
  const qFace=vQ(ry,0,0),qHoriz=qEuler(Math.PI/2,0,0);
  /* neck socket & bronze astragal collar */
  kput('dBronzeDisc',[x,y-s*.50,z],qHoriz,[s*.20,s*.16,s*.12],null);
  kput('dGiltRing',[x,y-s*.44,z],qHoriz,[s*.16,s*.16,s*.22],null);
  /* concentric outer solar halo & inner bronze bezel */
  kput('dGiltRing',[x,y,z],qFace,[s*.68,s*.68,s*.75],null);
  kput('dRing',[x,y,z],qFace,[s*.44,s*.44,s*.95],null);
  /* 16 alternating primary & secondary sculpted tapered sun-rays */
  for(let k=0;k<16;k++){
   const a=k/16*TAU0,major=(k%2)===0,r0=s*(major?.39:.41),len=s*(major?.50:.31),rw=s*(major?.115:.078);
   const p=loc(x,z,Math.cos(a)*r0,0,ry);
   kput('dGiltRay',[p[0],y+Math.sin(a)*r0,p[1]],vQ(ry,0,a-Math.PI/2),[rw,len,rw],null);
   if((k%4)===0){
    const tip=loc(x,z,Math.cos(a)*(r0+len+.03*s),0,ry);
    vBall('dGiltBall',tip[0],y+Math.sin(a)*(r0+len+.03*s),tip[1],s*.052);
   }
  }
  /* bevel-rimmed beaten-gold central sun medallion */
  kput('dGiltDisc',[x,y,z],qFace,[s*.43,s*.43,s*.09],null);
  /* double-sided 3D cabochon Eye & curved almond eyelids (+Z and -Z) */
  for(const sg of[1,-1]){
   const qSide=vQ(ry+(sg<0?Math.PI:0),0,0);
   const pScl=loc(x,z,0,sg*s*.036,ry);
   const pIris=loc(x,z,0,sg*s*.068,ry);
   const pPup=loc(x,z,0,sg*s*.096,ry);
   const pLid=loc(x,z,0,sg*s*.048,ry);
   kput('dEyeSclera',[pScl[0],y,pScl[1]],qSide,[s*.31,s*.26,s*.22],col.cream);
   kput('dEyeLid',[pLid[0],y-s*.025,pLid[1]],vQ(ry+(sg<0?Math.PI:0),0,Math.PI*.08),[s*.29,s*.19,s*.26],null);
   kput('dEyeLid',[pLid[0],y+s*.025,pLid[1]],vQ(ry+(sg<0?Math.PI:0),0,Math.PI+Math.PI*.08),[s*.29,s*.19,s*.26],null);
   kput('dEyeIris',[pIris[0],y,pIris[1]],qSide,[s*.145,s*.21,s*.18],null);
   kput('dEyePupil',[pPup[0],y,pPup[1]],qSide,[s*.072,s*.135,s*.16],null);
  }
 }
 DMOD_DRAW.crown_none=()=>{};
 DMOD_DRAW.pot_finial=c=>{vPst('vPostB',c.x,c.y-.2,c.z,.075,.72,c.col.wood);vBall('dEarth',c.x,c.y+.46,c.z,.22);};
 DMOD_DRAW.copper_finial=c=>{
  vPst('vPipe',c.x,c.y-.15,c.z,.06,.95,vC(0x3a6a5e));
  kput('dConeCu',[c.x,c.y+.2,c.z],null,[.48,.55,.48],null);
  vBall('dGiltBall',c.x,c.y+.85,c.z,.14);
 };
 DMOD_DRAW.eye_disc=c=>{
  vB('vStone',c.x,c.y-.08,c.z,.42,.22,.36,c.ry||0,c.col.stone);
  vPst('vPostB',c.x,c.y+.1,c.z,.075,.58,c.col.wood);
  drawRadiatingEye(c.x,c.y+.94,c.z,c.ry||0,.58,c.col);
 };
 DMOD_DRAW.banner_pole=c=>dnBannerPole(c.x,c.y-.1,c.z,c.ry||0,2.4,c.col.turq);
 DMOD_DRAW.zig_crest=c=>{
  const w=Math.min(4.2,c.spanW||3.6),ry=c.ry||0,tr=dCol(DPAL.trim),W=[w,w*.62,w*.3],H0=[.9,.8,.7];
  let yy=c.y;
  for(let k=0;k<3;k++){
   vB('vStone',c.x,yy,c.z,W[k],H0[k],1.2,ry,c.col.wall);
   vB('vStone',c.x,yy+H0[k]-.16,c.z,W[k]+.24,.16,1.44,ry,tr);
   const f=loc(c.x,c.z,0,.6,ry);
   if(k<2)dnTqFret(f[0],yy+.2,f[1],ry,W[k]-.6,.5);
   yy+=H0[k];
  }
  vBall('dGiltBall',c.x,yy+.2,c.z,.22);
 };

 /* ---------------------------------------------------------------- bands (including simplified commoner letters #9) */
 /* simplified folk letter strokes: 5 geometric block glyphs (D, A, L, O, H / bars) painted in cream/turquoise */
 function drawSimpleLetters(x,y,z,ry,w,h,seed,col){
  const n=Math.max(3,Math.min(8,Math.floor(w/.48))),gw=h*.62,sp=Math.min(.46,(w-.2)/n);
  vB('dEarth',x,y,z,w,h,.05,ry,col.earthDark);
  for(let i=0;i<n;i++){
   const u=-(n-1)*sp/2+i*sp,g=((seed>>>0)+i*7)%5,p=loc(x,z,u,.035,ry),ink=i%3===0?col.turq:col.cream;
   /* left stem */
   const L=loc(p[0],p[1],-gw*.36,0,ry),R0=loc(p[0],p[1],gw*.36,0,ry);
   vB('dEarth',L[0],y+h*.18,L[1],.06,h*.64,.04,ry,ink);
   if(g===0||g===1||g===3)vB('dEarth',R0[0],y+h*.18,R0[1],.06,h*.64,.04,ry,ink);
   if(g===0||g===1||g===3)vB('dEarth',p[0],y+h*.74,p[1],gw*.78,.06,.04,ry,ink);
   if(g===0||g===2||g===3)vB('dEarth',p[0],y+h*.18,p[1],gw*.78,.06,.04,ry,ink);
   if(g===1||g===4)vB('dEarth',p[0],y+h*.46,p[1],gw*.72,.06,.04,ry,ink);
  }
 }
 DMOD_DRAW.band_none=()=>{};
 DMOD_DRAW.paint_foot=c=>{
  if(c.drum){
   /* perimeter-only painted foot facets so hollow round drums keep their interior wood/earth floor clear */
   const n=Math.max(16,c.H&&c.H.frame&&c.H.frame.facets||16),r=c.drum.r+.025,w=TAU0*r/n+.03;
   for(let k=0;k<n;k++){
    const a=(k+.5)/n*TAU0;
    if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a)))<.6/r)continue; /* skip front door threshold */
    const p=dnOnRing(c.drum.cx,c.drum.cz,r,a);
    vB('dEarth',p[0],c.drum.y+.08,p[1],w,.32,.05,a,c.col.turq);
   }
  }else{const p=at(c,0,.03);vB('dEarth',p[0],c.y+.12,p[1],c.w,.26,.05,c.ry,c.col.turq);}
 };
 DMOD_DRAW.simple_letters=c=>{
  if(c.drum){
   for(const a of[-Math.PI/3,Math.PI/3]){
    const p=dnOnRing(c.drum.cx,c.drum.cz,c.drum.r+.04,a);
    drawSimpleLetters(p[0],c.drum.y+c.drum.h-.58,p[1],a,Math.min(2.2,c.drum.r*.65),.38,c.H.seed,c.col);
   }
  }else{
   const p=at(c,0,.04);
   drawSimpleLetters(p[0],c.y+c.h-.62,p[1],c.ry,Math.min(3.6,c.w-.6),.4,c.H.seed,c.col);
  }
 };
 DMOD_DRAW.mural_band=c=>{
  const mv=['eye','heroes','eye','lizards','harvest'].indexOf(c.H.style.mural);
  const vi=mv>=0?mv:0;
  if(c.drum)dnMuralRing(c.drum.cx,c.drum.y+c.drum.h-1.2,c.drum.cz,c.drum.r,.95,null,vi);
  else dnMuralBand(c.x,c.y+c.h-1.15,c.z,c.ry,c.w-.4,.95,vi);
 };
 DMOD_DRAW.fret_relief=c=>{
  if(c.drum)dnDrum('dReliefDrum',c.drum.cx,c.drum.y+c.drum.h-1.0,c.drum.cz,c.drum.r+.05,.75,c.col.stone);
  else dnReliefBand(c.x,c.y+c.h-.95,c.z,c.ry,c.w-.3,.72,c.col.stone);
 };
 DMOD_DRAW.relic_frieze=c=>{
  if(c.drum)dnDrum('dReliefDrum',c.drum.cx,c.drum.y+c.drum.h-1.0,c.drum.cz,c.drum.r+.06,.78,c.col.turq);
  else dnTqFret(c.x,c.y+c.h-.95,c.z,c.ry,c.w-.4,.72);
 };

 /* ---------------------------------------------------------------- porches */
 DMOD_DRAW.porch_none=()=>{};
 DMOD_DRAW.reed_shade=c=>{
  const pw=2.3,pd=1.25,y=c.y+2.18,m=at(c,0,pd/2+.1);
  for(let i=0;i<6;i++){const q=at(c,0,.18+i*.19);vB('vWood',q[0],y,q[1],pw,.05,.09,c.ry,c.col.thatch);}
  for(const s of[-1,1]){const q=at(c,s*(pw/2-.1),pd);vPst('vPost',q[0],c.y-.1,q[1],.06,2.3,c.col.wood);}
 };
 DMOD_DRAW.hide_awning=c=>{
  const pw=2.4,pd=1.3,m=at(c,0,pd/2+.12);
  vB('dHideBox',m[0],c.y+2.2,m[1],pw,.07,pd,c.ry,c.col.hide);
  for(const s of[-1,1]){const q=at(c,s*(pw/2-.12),pd+.05);vPst('vPost',q[0],c.y-.1,q[1],.06,2.32,c.col.wood);}
 };
 DMOD_DRAW.timber_porch=c=>{
  const pw=2.8,pd=1.45,m=at(c,0,pd/2+.1);
  vB('vWood',m[0],c.y-.12,m[1],pw+.2,.14,pd+.2,c.ry,c.col.stone);
  vB('dTile',m[0],c.y+2.32,m[1],pw+.24,.14,pd+.24,c.ry,c.col.shingle);
  for(const s of[-1,1]){const q=at(c,s*(pw/2-.12),pd);vPst('vPost',q[0],c.y,q[1],.09,2.34,c.col.wood);}
 };
 DMOD_DRAW.stone_portico=c=>{
  const pw=3.4,pd=1.6,m=at(c,0,pd/2+.12);
  vB('vStone',m[0],c.y-.16,m[1],pw+.3,.18,pd+.25,c.ry,c.col.stone);
  vB('vStone',m[0],c.y+2.55,m[1],pw+.36,.28,pd+.3,c.ry,c.col.stone);
  dnTqFret(m[0],c.y+2.6,m[1],c.ry,pw,.22);
  for(const s of[-1,1]){const q=at(c,s*(pw/2-.18),pd);vB('vStone',q[0],c.y,q[1],.34,2.56,.34,c.ry,c.col.stone);}
 };

 /* ---------------------------------------------------------------- sun-basking (#12) */
 DMOD_DRAW.sun_bench=c=>{
  vB('dEarth',c.x,c.y,c.z,2.1,.46,.72,c.ry,c.col.wall);
  vB('dHideBox',c.x,c.y+.46,c.z,1.9,.05,.62,c.ry,c.col.thatch);
 };
 DMOD_DRAW.slatted_pergola=c=>{
  const w=2.6,d=1.8,h=2.25;
  DMOD_DRAW.sun_bench(c);
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const q=loc(c.x,c.z,sx*(w/2-.1),sz*(d/2-.1),c.ry);
   vPst('vPost',q[0],c.y,q[1],.065,h,c.col.wood);
  }
  for(let i=-3;i<=3;i++){
   const q=loc(c.x,c.z,0,i*.24,c.ry);
   vB('vWood',q[0],c.y+h,q[1],w+.16,.05,.07,c.ry,c.col.wood);
  }
 };
 DMOD_DRAW.roof_terrace=c=>{
  vB('dEarth',c.x,c.y,c.z,2.2,.44,.75,c.ry,c.col.wall);
  vB('dHideBox',c.x,c.y+.44,c.z,2.0,.05,.65,c.ry,c.col.cream);
  for(const sx of[-1,1]){const q=loc(c.x,c.z,sx*1.15,0,c.ry);vPst('vPost',q[0],c.y,q[1],.06,1.95,c.col.wood);}
  for(let i=-2;i<=2;i++){const q=loc(c.x,c.z,0,i*.28,c.ry);vB('vWood',q[0],c.y+1.95,q[1],2.5,.04,.07,c.ry,c.col.thatch);}
 };
 DMOD_DRAW.sun_loggia=c=>{
  const w=3.2,d=1.6,h=2.2;
  vB('vStone',c.x,c.y,c.z,w,.14,d,c.ry,c.col.stone);
  vB('dEarth',c.x,c.y+.14,c.z,2.1,.44,.7,c.ry,c.col.cream);
  for(const sx of[-1,0,1]){const q=loc(c.x,c.z,sx*(w/2-.16),d/2-.14,c.ry);vB('vStone',q[0],c.y+.14,q[1],.22,h,.22,c.ry,c.col.stone);}
  for(let i=-2;i<=2;i++){const q=loc(c.x,c.z,0,i*.3,c.ry);vB('vWood',q[0],c.y+h+.14,q[1],w+.2,.06,.09,c.ry,c.col.wood);}
 };

 /* ---------------------------------------------------------------- living & bioluminescent (#1, #2) */
 DMOD_DRAW.liv_none=()=>{};
 DMOD_DRAW.hedge_fence=c=>{
  const w=Math.min(4.2,c.spanW||3.4);
  vB('dTurf',c.x,c.y,c.z,w,.92,.48,c.ry,c.col.turf);
  for(let i=-2;i<=2;i++){
   const q=loc(c.x,c.z,i*(w/5),0,c.ry);
   vPst('vPost',q[0],c.y,q[1],.055,1.05,c.col.livingWood);
  }
 };
 DMOD_DRAW.gourd_arbour=c=>{
  const w=2.4,d=1.5,h=2.15;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const q=loc(c.x,c.z,sx*w/2,sz*d/2,c.ry);vPst('vPost',q[0],c.y,q[1],.06,h,c.col.livingWood);
  }
  vB('dTurf',c.x,c.y+h-.05,c.z,w+.3,.22,d+.3,c.ry,c.col.turf);
  for(const dx of[-.65,0,.65]){
   const q=loc(c.x,c.z,dx,.15,c.ry);vBall('dEarth',q[0],c.y+h-.28,q[1],.17);
  }
 };
 DMOD_DRAW.glow_garden=c=>{
  /* stone-kerbed bed of bioluminescent Dalab flora (#1, #2) */
  vB('vStone',c.x,c.y,c.z,2.2,.24,1.2,c.ry,c.col.stone);
  vB('dTurf',c.x,c.y+.2,c.z,1.96,.18,.98,c.ry,c.col.turf);
  for(const [dx,dz] of[[-.6,-.2],[0,.18],[.62,-.14],[-.25,.25],[.35,.22]]){
   const q=loc(c.x,c.z,dx,dz,c.ry);
   vPst('vPost',q[0],c.y+.32,q[1],.03,.38,c.col.turq);
   vBall('dGodBall',q[0],c.y+.74,q[1],.1);
   vBall('dGlassBall',q[0],c.y+.74,q[1],.1);
  }
  kput('dGodHalo',[c.x,c.y+.55,c.z],qEuler(-Math.PI/2,0,0),[2.6,2.6,1],null);
 };
 DMOD_DRAW.lattice_canopy=c=>{
  /* tightly latticed living tree canopy (#1): four trained trunks leaning into a woven diamond branch lattice & leaf crown */
  const span=3.2,h=2.85,lw=c.col.livingWood;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const f0=loc(c.x,c.z,sx*span*.46,sz*span*.42,c.ry);
   const f1=loc(c.x,c.z,sx*span*.34,sz*span*.30,c.ry);
   vBeam([f0[0],c.y,f0[1]],[f1[0],c.y+h,f1[1]],.11,lw,'vWood');
  }
  /* tightly woven crisscross branch lattice */
  for(let i=-2;i<=2;i++){
   const a0=loc(c.x,c.z,-span*.44,i*span*.18,c.ry),a1=loc(c.x,c.z,span*.44,i*span*.18,c.ry);
   const b0=loc(c.x,c.z,i*span*.18,-span*.4,c.ry),b1=loc(c.x,c.z,i*span*.18,span*.4,c.ry);
   vBeam([a0[0],c.y+h,a0[1]],[a1[0],c.y+h+.06,a1[1]],.055,lw,'vWood');
   vBeam([b0[0],c.y+h+.04,b0[1]],[b1[0],c.y+h+.1,b1[1]],.055,lw,'vWood');
  }
  /* dense flat canopy pad of living foliage above the lattice */
  vB('dTurf',c.x,c.y+h+.1,c.z,span*1.04,.24,span*.96,c.ry,c.col.turf);
  vB('dTurf',c.x,c.y+h+.3,c.z,span*.76,.18,span*.7,c.ry,c.col.turf);
 };

 /* ---------------------------------------------------------------- yard & rough patches */
 DMOD_DRAW.yard_none=()=>{};
 DMOD_DRAW.granary_basket=c=>{
  vB('vStone',c.x,c.y,c.z,1.35,.28,1.35,c.ry,c.col.stone);
  dnDrum('dStaveDrum',c.x,c.y+.28,c.z,.62,1.25,c.col.thatch);
  kput('dConeT',[c.x,c.y+1.48,c.z],null,[.82,.65,.82],c.col.thatch);
 };
 DMOD_DRAW.olla_stand=c=>{
  vB('vWood',c.x,c.y,c.z,1.3,.42,.55,c.ry,c.col.wood);
  for(const dx of[-.38,0,.38]){const q=loc(c.x,c.z,dx,0,c.ry);dnDrum('dEarthDrum',q[0],c.y+.42,q[1],.18,.44,c.col.glaze);}
 };
 DMOD_DRAW.eye_board=c=>{
  /* carved household Eye standard on stepped stone plinth & tapered shaft (#11) */
  vB('vStone',c.x,c.y,c.z,.58,.20,.58,c.ry||0,c.col.stone);
  vB('vStone',c.x,c.y+.20,c.z,.40,.14,.40,c.ry||0,c.col.stone);
  vPst('vPostB',c.x,c.y+.34,c.z,.08,1.35,c.col.wood);
  drawRadiatingEye(c.x,c.y+1.94,c.z,c.ry||0,.48,c.col);
 };
 DMOD_DRAW.lizard_stall=c=>{
  vB('vStone',c.x,c.y,c.z,1.8,.42,.68,c.ry,c.col.stone);
  for(const sx of[-.85,.85]){const q=loc(c.x,c.z,sx,.45,c.ry);vPst('vPost',q[0],c.y,q[1],.07,1.35,c.col.wood);}
  const a=loc(c.x,c.z,-.85,.45,c.ry),b=loc(c.x,c.z,.85,.45,c.ry);
  vBeam([a[0],c.y+1.15,a[1]],[b[0],c.y+1.15,b[1]],.07,c.col.wood,'vWood');
 };
 DMOD_DRAW.patch_none=()=>{};
 DMOD_DRAW.corrugate_patch=c=>{
  const p=at(c,0,.05);
  kput('vCorr',[p[0],c.y+1.15,p[1]],vQ(c.ry,0,.09),[1.1,.85,.05],null);
 };
 DMOD_DRAW.panel_patch=c=>{
  /* crooked salvaged Ancient white panel (#3: copies/repairs stay rough, tilted off-plumb) */
  const p=at(c,0,.05);
  kput('vPanelB',[p[0],c.y+1.2,p[1]],vQ(c.ry,0,-.08),[1.15,.9,.05],vC(0xe2ded2));
 };
})();
if(typeof module!=='undefined')module.exports=DMOD_DRAW;
