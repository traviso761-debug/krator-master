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
  /* hollow drum doorway: frame jambs, lintel, operable IZDOOR leaf + walk threshold/stoop (or static swung leaf on standalone sheets) */
  const fi=frameItem||'vWood';
  for(const s of[-1,1]){const q=at(c,s*(w/2+.09),.08);vB(fi,q[0],c.y,q[1],.18,h+.16,.22,c.ry,fc);}
  const lp=at(c,0,.08);vB(fi,lp[0],c.y+h+.04,lp[1],w+.44,.2,.26,c.ry,fc);
  if(typeof IZDOOR!=='undefined'){
   const m=at(c,0,-c.wallT/2);
   IZDOOR.leaf(m[0],c.y,m[1],c.ry,w*.96,h-.04,.07,leafC||fc);
   if(typeof vaThreshold==='function')vaThreshold(c.x,c.y,c.z,c.ry,w,c.wallT+.25);
   if(typeof vnStoop==='function')vnStoop(c.x,c.y,c.z,c.ry,w,fi==='vStone'?'vStone':'vWood',fc);
  }else{
   const st=at(c,0,.42);vB(fi==='vStone'?'vStone':'vWood',st[0],c.y-.16,st[1],w+.5,.16,.72,c.ry,fc);
   const lf=at(c,-w/2+.05,-c.wallT-w*.44);
   kput('vWood',[lf[0],c.y+h/2,lf[1]],vQ(c.ry+Math.PI/2,0,0),[w*.9,h-.06,.06],leafC||fc);
  }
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
 DMOD_DRAW.akroterion_crest=c=>{
  const ry=c.ry||0;
  vB('vStone',c.x,c.y-.08,c.z,.56,.22,.44,ry,c.col.stone);
  kput('dAkroterion',[c.x,c.y+.12,c.z],vQ(ry,0,0),[.52,.92,.52],null);
  for(const s of[-1,1]){
   const p=loc(c.x,c.z,s*.36,.04,ry);
   kput('dPeltaCu',[p[0],c.y+.22,p[1]],vQ(ry,0,-s*.24),[.34,.32,.34],null);
  }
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
 DMOD_DRAW.metope_pelta=c=>{
  /* Thracian Doric triglyph blocks alternating with embossed bronze/copper pelta crescent shields */
  if(c.drum){
   const r=c.drum.r+.03,y=c.drum.y+c.drum.h-.62,n=Math.max(8,Math.round(TAU0*r/1.35));
   for(let k=0;k<n;k++){
    const a=(k+.5)/n*TAU0;
    if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a)))<.65/r)continue;
    const p=dnOnRing(c.drum.cx,c.drum.cz,r,a),tp=dnOnRing(c.drum.cx,c.drum.cz,r+.02,a+Math.PI/n);
    vB('vStone',tp[0],y-.04,tp[1],.18,.44,.08,a+Math.PI/n,c.col.stone);
    kput(k%2?'dPeltaCu':'dPeltaGilt',[p[0],y+.18,p[1]],vQ(a,0,0),[.44,.40,.44],null);
    vBall('dGiltBall',p[0]+Math.sin(a)*.06,y+.15,p[1]+Math.cos(a)*.06,.05);
   }
  }else{
   const y=c.y+c.h-.62,w=c.w-.32,n=Math.max(3,Math.round(w/1.35)),sp=w/(n-1),f=at(c,0,.04);
   vB('vStone',f[0],y-.06,f[1],w+.14,.08,.1,c.ry,c.col.stone);
   vB('vStone',f[0],y+.42,f[1],w+.14,.08,.1,c.ry,c.col.stone);
   for(let i=0;i<n;i++){
    const u=-w/2+i*sp,tp=at(c,u,.05);
    vB('vStone',tp[0],y,tp[1],.18,.42,.08,c.ry,c.col.stone);
    if(i<n-1){
     const mp=at(c,u+sp*.5,.05),bp=at(c,u+sp*.5,.10);
     kput(i%2?'dPeltaCu':'dPeltaGilt',[mp[0],y+.21,mp[1]],vQ(c.ry,0,0),[.44,.40,.44],null);
     vBall('dGiltBall',bp[0],y+.18,bp[1],.05);
    }
   }
  }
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
 DMOD_DRAW.thracian_prostas=c=>{
  /* Starosel / Seuthopolis Thracian prostas porch: Doric echinus columns, triglyph-pelta frieze, low pediment & akroteria */
  const pw=2.95,pd=1.42,ch=2.28,rise=.68,m=at(c,0,pd/2+.08),woodCols=c.H&&c.H.wealth==='middle'&&c.H.style.register==='timber';
  vB('vStone',m[0],c.y-.14,m[1],pw+.28,.16,pd+.22,c.ry,c.col.stone);
  for(const s of[-1,1]){
   const q=at(c,s*(pw/2-.22),pd-.12);
   vB(woodCols?'vWood':'vStone',q[0],c.y,q[1],.42,.08,.42,c.ry,woodCols?c.col.wood:c.col.stone);
   kput(woodCols?'dDoricColW':'dDoricCol',[q[0],c.y+.08,q[1]],null,[.175,ch-.24,.175],woodCols?c.col.wood:c.col.stone);
   vB(woodCols?'vWood':'vStone',q[0],c.y+ch-.16,q[1],.48,.16,.48,c.ry,woodCols?c.col.wood:c.col.stone);
  }
  vB('vStone',m[0],c.y+ch,m[1],pw+.22,.34,pd+.18,c.ry,c.col.stone);
  const fp=at(c,0,pd+.14);
  for(const sx of[-1,0,1]){const tp=at(c,sx*(pw*.42),pd+.17);vB('vStone',tp[0],c.y+ch+.04,tp[1],.16,.26,.06,c.ry,c.col.cream);}
  for(const sx of[-.5,.5]){const pp=at(c,sx*(pw*.42),pd+.17);kput('dPeltaGilt',[pp[0],c.y+ch+.17,pp[1]],vQ(c.ry,0,0),[.30,.28,.30],null);}
  kput('dGableTile',[m[0],c.y+ch+.34,m[1]],qEuler(0,(c.ry||0)+Math.PI/2,0),[pd+.24,rise,pw+.30],null);
  kput('vGableSt',[fp[0],c.y+ch+.34,fp[1]],qEuler(0,(c.ry||0)+Math.PI/2,0),[.22,rise,pw+.32],c.col.stone);
  const dev=at(c,0,pd+.27);
  kput('dPeltaCu',[dev[0],c.y+ch+.36+rise*.36,dev[1]],vQ(c.ry,0,0),[.38,.35,.38],null);
  kput('dAkroterion',[fp[0],c.y+ch+.32+rise,fp[1]],vQ(c.ry,0,0),[.34,.56,.34],null);
  for(const s of[-1,1]){const ak=at(c,s*(pw/2+.10),pd+.14);kput('dAkroterionCu',[ak[0],c.y+ch+.34,ak[1]],vQ(c.ry,0,-s*.22),[.24,.38,.24],null);}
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
 function modBough(a,b,r,col,ar){
  const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L=Math.hypot(dx,dy,dz);if(L<.04)return;
  const hd=Math.hypot(dx,dz),ry=hd>1e-4?Math.atan2(-dz,dx):0,rz=Math.atan2(dy,Math.max(1e-4,hd));
  kput('dPleachBough',[(a[0]+b[0])*.5,(a[1]+b[1])*.5,(a[2]+b[2])*.5],vQ(ry,0,rz),[L,ar||Math.max(r*2.2,L*.16),r*2],col);
 }
 const modFol=c=>DPAL.foliage?dCol(DPAL.foliage):c.col.turf;
 const modHum=c=>DPAL.humus?dCol(DPAL.humus):c.col.earthDark;
 DMOD_DRAW.liv_none=()=>{};
 DMOD_DRAW.hedge_fence=c=>{
  const w=Math.min(4.0,c.spanW||3.3),n=Math.max(3,Math.round(w/.8)),sp=w/n,lw=c.col.livingWood;
  for(let i=0;i<=n;i++){
   const u=-w/2+i*sp,p=loc(c.x,c.z,u,0,c.ry);
   kput('dPleachTrunk',[p[0],c.y,p[1]],vQ((c.ry||0)+(i%2?Math.PI:0),0,0),[.06,.92,.06],lw);
   if(i<n){
    const q=loc(c.x,c.z,u+sp,0,c.ry),m=loc(c.x,c.z,u+sp*.5,0,c.ry);
    modBough([p[0],c.y+.38,p[1]],[q[0],c.y+.68,q[1]],.035,lw,.08);
    modBough([p[0],c.y+.70,p[1]],[q[0],c.y+.40,q[1]],.035,lw,.08);
    kput('dLeafClump',[m[0],c.y+.62,m[1]],vQ((c.ry||0)+i*.9,0,0),[.88,.68,.74],modFol(c));
    kput('dLeafClump',[m[0],c.y+.92,m[1]],vQ((c.ry||0)+i*1.7+.5,.08,0),[.78,.56,.68],modFol(c));
   }
  }
 };
 DMOD_DRAW.gourd_arbour=c=>{
  const w=2.35,d=1.45,h=2.15,lw=c.col.livingWood;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const q=loc(c.x,c.z,sx*w/2,sz*d/2,c.ry);
   const inRy=Math.atan2(c.x-q[0],c.z-q[1]);
   kput('dPleachTrunk',[q[0],c.y,q[1]],vQ(inRy,0,0),[.072,h,.072],lw);
  }
  for(let i=-1;i<=1;i++){
   const a0=loc(c.x,c.z,-w*.46,i*d*.36,c.ry),a1=loc(c.x,c.z,w*.46,i*d*.36,c.ry);
   modBough([a0[0],c.y+h,a0[1]],[a1[0],c.y+h+.05,a1[1]],.038,lw,.14);
  }
  for(const [dx,dz,sc] of[[-.72,-.32,1.05],[.72,-.30,1.02],[-.68,.34,1.0],[.68,.32,1.04],[0,0,1.18]]){
   const q=loc(c.x,c.z,dx,dz,c.ry);
   kput('dLeafClump',[q[0],c.y+h+.18,q[1]],vQ((c.ry||0)+dx*1.4,0,0),[sc,sc*.68,sc],modFol(c));
  }
  for(const dx of[-.65,0,.65]){
   const q=loc(c.x,c.z,dx,.15,c.ry);
   vBall('dEarth',q[0],c.y+h-.24,q[1],.16);
   kput('dVineHang',[q[0],c.y+h+.06,q[1]],qEuler(0,(c.ry||0)+dx,0),[.42,.62,.42],modFol(c));
  }
 };
 DMOD_DRAW.glow_garden=c=>{
  /* stone-kerbed humus bed of custom broadleaf rosettes & bioluminescent Dalab flora (#1, #2) */
  vB('vStone',c.x,c.y,c.z,2.2,.24,1.2,c.ry,c.col.stone);
  vB('dEarth',c.x,c.y+.18,c.z,1.96,.10,.98,c.ry,modHum(c));
  for(const [dx,dz,s] of[[-.62,-.22,.92],[0,.18,1.04],[.62,-.16,.95],[-.26,.24,.84],[.34,.22,.88]]){
   const q=loc(c.x,c.z,dx,dz,c.ry);
   kput('dFernRosette',[q[0],c.y+.27,q[1]],qEuler(0,dx*2.3,0),[.46*s,.38*s,.46*s],modFol(c));
   vPst('vPost',q[0],c.y+.30,q[1],.026,.36*s,c.col.livingWood);
   vBall('dGodBall',q[0],c.y+.32+.38*s,q[1],.095*s);
   vBall('dGlassBall',q[0],c.y+.32+.38*s,q[1],.095*s);
  }
  kput('dGodHalo',[c.x,c.y+.55,c.z],qEuler(-Math.PI/2,0,0),[2.6,2.6,1],null);
 };
 DMOD_DRAW.lattice_canopy=c=>{
  /* tightly latticed living pillar-fig canopy (#1): 4 fluted trunks curving inward, woven arched boughs & billowing leaf crown */
  const span=3.0,h=2.75,lw=c.col.livingWood,crY=c.y+h+.05;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const f0=loc(c.x,c.z,sx*span*.42,sz*span*.38,c.ry);
   const inRy=Math.atan2(c.x-f0[0],c.z-f0[1]);
   kput('dPleachTrunk',[f0[0],c.y,f0[1]],vQ(inRy,0,0),[.105,h,.105],lw);
   kput('dFernRosette',[f0[0],c.y+.02,f0[1]],qEuler(0,sx+sz*.5,0),[.44,.34,.44],modFol(c));
  }
  const hw=span*.42,hd=span*.38;
  for(let i=-1;i<=1;i++){
   const a0=loc(c.x,c.z,-hw,i*hd*.72,c.ry),a1=loc(c.x,c.z,hw,-i*hd*.72,c.ry);
   const b0=loc(c.x,c.z,i*hw*.72,-hd,c.ry),b1=loc(c.x,c.z,-i*hw*.72,hd,c.ry);
   modBough([a0[0],crY,a0[1]],[a1[0],crY+.06,a1[1]],.038,lw,.18);
   modBough([b0[0],crY+.03,b0[1]],[b1[0],crY,b1[1]],.038,lw,.18);
  }
  for(let k=0;k<9;k++){
   const a=k/9*TAU0+.24,p=loc(c.x,c.z,Math.cos(a)*span*.39,Math.sin(a)*span*.35,c.ry);
   kput('dLeafClump',[p[0],crY+.16+(k%2)*.09,p[1]],vQ((c.ry||0)+a+k*.8,.1,0),[1.06,.76,1.06],modFol(c));
   if(k%3===0)kput('dVineHang',[p[0],crY+.08,p[1]],qEuler(0,(c.ry||0)+a,0),[.44,.64,.44],modFol(c));
  }
  for(let k=0;k<4;k++){
   const a=k/4*TAU0+.62,p=loc(c.x,c.z,Math.cos(a)*span*.16,Math.sin(a)*span*.15,c.ry);
   kput('dLeafClump',[p[0],crY+.42+(k%2)*.08,p[1]],vQ((c.ry||0)+k*1.3,-.05,0),[1.18,.84,1.18],modFol(c));
  }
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
