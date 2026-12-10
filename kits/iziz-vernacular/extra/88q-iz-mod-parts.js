/* ================================================================= IZIZ VERNACULAR: modular house parts (88q)
   [draw]. Reusable vernacular architectural parts for IZMOD (88p): Mayan stepped cornices, deco vertical shutter strips,
   orange/striped awnings, thatch/shingle/corrugate/copper roofs, timber galleries, harbour pulley-gable lofts, coopered
   rain-butts, drying racks, and Izani Sun-and-Orb medallions. All top-level names use prefix izmod / IZMOD_. */

function izmodSunMedallion(x,yc,z,ry,r,woodC){
 const p=loc(x,z,0,.14,ry),cOr=vC(VPAL.orange[0]),cGold=vC(0xf2a24a);
 vB('vWood',p[0],yc-r*1.15,p[1],r*2.4,r*2.3,.08,ry,woodC);
 vBall('vBall',p[0],yc+.04,p[1],r*.62,cOr);
 vB('vWood',p[0],yc-r*.52,p[1],r*1.5,r*.28,.12,ry,cGold); /* orb bar beneath sun */
 for(let a=0;a<8;a++){
  const ang=a*Math.PI/4,q=loc(x,z,Math.cos(ang)*r*.95,.17,ry);
  vB('vWood',q[0],yc+Math.sin(ang)*r*.88-.03,q[1],r*.26,r*.2,.07,ry,cGold);
 }
}

function izmodDrawCornice(H,x,y,z,w,d,col,between,wallT){
 const id=H.slots['F.cornice'];
 if(id==='cornice_stone_step'){
  return between?vnCorniceBand('vStone',x,y,z,w,d,0,col.stone,3,true,wallT):vnCornice('vStone',x,y,z,w,d,0,col.stone,3);
 }
 if(id==='cornice_wood_step'){
  if(between)return vnBand('vWood',x,y,z,w+.34,.30,d+.34,0,col.wood,wallT+.17),y+.30;
  return vnCornice('vWood',x,y,z,w,d,0,col.wood,2);
 }
 if(between){vnBand('vWood',x,y,z,w+.28,.30,d+.28,0,col.wood,wallT+.14);return y+.30;}
 vB('vWood',x,y,z,w+.24,.22,d+.24,0,col.wood);
 return y+.22;
}

function izmodDrawRoof(H,x,y,z,w,d,col,gctx){
 const id=H.slots['F.roof'],ov=H.frame.overhang;
 gctx.roof={x,y,z,w,d,ry:0};
 if(id==='roof_thatch_gable'){
  vnGableRoof(x,y,z,w,d,2.55,0,'vGableT',col.thatch,ov,'vGableW',col.wood,.46);
 }else if(id==='roof_corr_shed'){
  vnShedRoof(x,y,z,w,d,1.15,0,'vCorr',null,ov,.13);
  for(let k=0;k<7;k++){
   const zz=rr(-d/2+.55,d/2-.55),xx=x+rr(-w/2+.4,w/2-.4);
   kput('vRock',[xx,y+1.15*(zz+d/2)/d+.14,z+zz],qEuler(rng(),rng(),0),[.28,.2,.26],vC(vPick([0x8a8078,0x6a625a,0x9a9088])));
  }
  vnChimney(x+w/2-.75,y+.65,z-d/2+.85,1.55,.13,true);
 }else if(id==='roof_thatch_hip'){
  vnHipRoof('vHipT',x,y,z,w,d,2.35,0,col.thatch,ov);
 }else if(id==='roof_corr_gable'){
  const endIt=H.style.wall==='sawn_timber'?'vGableW':'vGablePl';
  const endC=H.style.wall==='sawn_timber'?col.wood:col.wall;
  vnGableRoof(x,y,z,w,d,2.35,0,'vGableC',null,ov,endIt,endC,.16);
 }else if(id==='roof_corr_hip'){
  vnHipRoof('vHipC',x,y,z,w,d,2.05,0,null,ov);
 }else if(id==='roof_shingle_hip'){
  vnHipRoof('vHipS',x,y,z,w,d,2.45,0,col.shingle,ov);
 }else if(id==='roof_copper_hip'){
  vnHipRoof('vHipCu',x,y,z,w,d,2.65,0,col.copper,ov);
  vBall('vFinial',x-w*.24,y+2.72,z,.22);vBall('vFinial',x+w*.24,y+2.72,z,.22);
 }else if(id==='roof_copper_dome'){
  vB('vStone',x,y,z,w-.3,.55,d-.3,0,col.stoneDark);
  gctx.roof={x,y:y+.55,z,w:w-.3,d:d-.3,ry:0};
  for(const sx of[-1,1])for(const sz of[-1,1]){
   vB('vStone',x+sx*(w/2-1.1),y+.55,z+sz*(d/2-1.1),1.45,1.05,1.45,0,col.stone);
   kput('vPyrCu',[x+sx*(w/2-1.1),y+1.60,z+sz*(d/2-1.1)],null,[1.75,1.1,1.75],col.copper);
  }
  const dr=Math.min(w,d)*.33;
  vPst('vPostS',x,y+.45,z,dr,1.55,col.stone);
  vB('vStone',x,y+2.0,z,dr*2.15,.28,dr*2.15,0,col.stoneDark);
  for(let k=0;k<10;k++){const a=k/10*TAU;vnPlate(x+Math.cos(a)*dr,y+.88,z+Math.sin(a)*dr,.46,.74,.18,-a+Math.PI/2);}
  kput('vDomeC',[x,y+2.28,z],null,[dr*1.06,dr*.86,dr*1.06],col.copper);
  vBall('vFinial',x,y+2.28+dr*.92,z,.28);
 }
}

const IZMOD_DRAW={
 blank:function(){},

 win_open:function(c){
  const w=Math.min(1.05,c.bw*.52),h=c.H.wealth==='poor'?.78:1.15,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'open',c.frameIt,c.col.trim,c.H.wealth!=='poor');
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_shut:function(c){
  const w=Math.min(1.0,c.bw*.50),h=c.H.wealth==='poor'?.72:1.08,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'shut',c.frameIt,c.col.wood);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_shutter:function(c){
  const w=Math.min(1.20,c.bw*.54),h=1.28,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'glass',c.frameIt,c.col.trim,true);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_strip:function(c){
  const w=.68,h=Math.min(2.35,c.h-.95),wy=c.y+.52;
  vnStrip(c.x,wy,c.z,c.ry,w,h,c.frameIt,c.col.trim);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_glass:function(c){
  const w=Math.min(1.18,c.bw*.54),h=1.35,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'glass',c.frameIt,c.col.trim);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_lit:function(c){
  const w=Math.min(1.22,c.bw*.54),h=1.55,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,vLit()?'lit':'glass',c.frameIt,c.col.stone);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 gallery_bay:function(c){
  const bw=Math.min(2.5,c.bw-.2),bd=1.08,p=loc(c.x,c.z,0,bd/2,c.ry);
  vB('vWood',p[0],c.y-.18,p[1],bw,.18,bd,c.ry,c.col.wood);
  for(const sx of[-1,1]){
   const a=loc(c.x,c.z,sx*(bw*.42),.08,c.ry),b=loc(c.x,c.z,sx*(bw*.42),bd-.12,c.ry);
   vBeam([a[0],c.y-.75,a[1]],[b[0],c.y-.12,b[1]],.11,c.col.wood);
   const pr=loc(c.x,c.z,sx*(bw/2-.08),bd-.08,c.ry);
   vPst('vPost',pr[0],c.y,pr[1],.07,c.h-.15,c.col.wood);
  }
  const rl=loc(c.x,c.z,0,bd-.08,c.ry);
  vB('vWood',rl[0],c.y+.88,rl[1],bw,.09,.09,c.ry,c.col.trim);
  for(let k=-2;k<=2;k++){const bal=loc(c.x,c.z,k*(bw*.18),bd-.08,c.ry);vB('vWood',bal[0],c.y,bal[1],.05,.88,.05,c.ry,c.col.wood);}
  vnShedRoof(p[0],c.y+c.h-.18,p[1],bw+.2,bd,.38,c.ry,'vShingleB',c.col.shingle,.18,.1);
  vnWin(c.x,c.y+.45,c.z,c.ry,1.05,1.65,vLit()?'lit':'glass','vWood',c.col.trim);
 },

 loft_hoist:function(c){
  const w=1.08,h=1.68,wy=c.y+.38;
  vnOpening(c.x,wy,c.z,c.ry,w,h,'shut',c.col.wood);
  const jb=loc(c.x,c.z,0,.12,c.ry);
  vB('vWood',jb[0],wy+h,jb[1],w+.36,.16,.22,c.ry,c.col.trim);
  const a=loc(c.x,c.z,0,-.1,c.ry),b=loc(c.x,c.z,0,1.05,c.ry);
  vBeam([a[0],wy+h+.28,a[1]],[b[0],wy+h+.32,b[1]],.13,c.col.wood);
  vBq('vHoop',b[0],wy+h+.12,b[1],.16,.16,1,qEuler(0,c.ry+Math.PI/2,0),vC(0x2e2a26));
  vPst('vRope',b[0],wy-.45,b[1],.02,h+.55,vC(0xb8a27c));
  kput('vSack',[b[0],wy-.52,b[1]],qEuler(0,.4,0),[.38,.3,.34],vC(0xb89d76));
 },

 door_board:function(c){
  const dw=.95,dh=1.92;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.wood,c.col.leaf,c.step);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_framed:function(c){
  const dw=c.dw==null?1.10:c.dw,dh=2.22;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,c.frameIt,c.col.trim,c.col.leaf,c.step);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_shop:function(c){
  const dw=1.10,dh=2.20;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.trim,c.col.leaf,c.step);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
  /* shop counter & display shutter in adjacent bay direction */
  const dir=c.b===0?1:-1,sx=c.x+dir*c.bw*.95;
  const cnt=loc(sx,c.z,0,.38,c.ry);
  vB('vWood',cnt[0],c.y+.82,cnt[1],1.65,.12,.58,c.ry,c.col.wood);
  for(const u of[-.65,.65]){const leg=loc(sx,c.z,u,.35,c.ry);vB('vWood',leg[0],c.y,leg[1],.14,.82,.42,c.ry,c.col.wood);}
  vBall('vGourd',cnt[0]-.35,c.y+1.02,cnt[1],.14,vC(VPAL.orange[0]),.18);
  vnCrate(cnt[0]+.38,c.y+.94,cnt[1],.34,c.ry+.15,c.col.trim);
 },

 door_perron:function(c){
  const dw=1.50,dh=2.65;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.stone,c.col.leaf,false);
  const lnd=loc(c.x,c.z,0,.58,c.ry);
  vB('vStone',lnd[0],0,lnd[1],dw+1.3,c.y,1.16,c.ry,c.col.stone);
  const steps=Math.max(2,Math.round(c.y/.22)),stPos=loc(c.x,c.z,0,1.16+steps*.16,c.ry);
  vnStairs(stPos[0],0,stPos[1],c.ry,dw+.9,c.y,steps,'vStone',c.col.stone);
  if(!(c.H.grafts&&c.H.grafts['G.door_trim']))izmodSunMedallion(c.x,c.y+dh+.48,c.z,c.ry,.24,c.col.wood);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 awn_tarp:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning']&&c.b===c.H.style.doorBay)return;
  const p=loc(c.x,c.z,0,.46,c.ry),w=Math.min(2.1,c.bw-.15);
  kput('vTarpB',[p[0],c.y+2.18,p[1]],vQ(c.ry,.34,0),[w,.05,.96],vC(0xb69e74));
  for(const s of[-1,1]){const q=loc(c.x,c.z,s*(w*.44),.86,c.ry);vPst('vPost',q[0],0,q[1],.045,c.y+1.88,c.col.wood);}
 },

 awn_gourds:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning']&&c.b===c.H.style.doorBay)return;
  const w=Math.min(2.2,c.bw-.1),p=loc(c.x,c.z,0,.34,c.ry),yy=c.y+2.26;
  vB('vWood',p[0],yy,p[1],w,.13,.18,c.ry,c.col.wood);
  for(let i=-2;i<=2;i++){
   const q=loc(c.x,c.z,i*(w*.18),.36,c.ry);
   vBall('vGourd',q[0],yy-.02,q[1],.09,vC(i%2?0xc47e38:0x949a3a),.13);
  }
 },

 awn_striped:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning']&&c.b===c.H.style.doorBay)return;
  vnAwning(c.x,c.y+2.45,c.z,c.ry,Math.min(2.3,c.bw-.1),1.2,c.col.awning);
 },

 awn_veranda:function(c){
  const F=c.H.frame,vd=1.85,vw=F.W-.3,vz=F.cz+F.D/2+vd/2;
  vnVeranda(F.cx,0,vz,vw,vd,0,F.plinth,2.55,c.col.wood,c.col.trim);
  const rIt=c.H.wealth==='poor'?'vThatchB':'vShingleB',rC=c.H.wealth==='poor'?c.col.thatch:c.col.shingle;
  vnShedRoof(F.cx,F.plinth+2.55,vz,vw,vd,.52,0,rIt,rC,.38,.16);
  if(F.plinth>.25){
   const stSteps=Math.max(2,Math.round(F.plinth/.2));
   vnStairs(c.x,0,vz+vd/2+stSteps*.16,0,1.25,F.plinth,stSteps,'vWood',c.col.wood);
  }
 },

 awn_loggia:function(c){
  const F=c.H.frame,ld=2.15,lw=F.W-.8,lz=F.cz+F.D/2+ld/2;
  vB('vStone',F.cx,0,lz,lw,F.plinth,ld,0,c.col.stoneDark);
  const nc=Math.max(3,F.bays);
  for(let i=0;i<=nc;i++){
   const lx=F.cx-(lw-.5)/2+(lw-.5)*i/nc;
   if(Math.abs(lx-c.x)<.85)continue; /* keep perron clear */
   vPst('vPostS',lx,F.plinth,lz+ld*.36,.21,F.hs[0]-.22,c.col.stone);
   vB('vStone',lx,F.plinth+F.hs[0]-.22,lz+ld*.36,.58,.22,.58,0,c.col.stoneDark);
  }
  vB('vStone',F.cx,F.plinth+F.hs[0],lz,lw+.2,.28,ld+.1,0,c.col.stone);
 },

 yard_butt:function(c){
  const F=c.H.frame,yx=F.cx+F.W/2+.95,yz=F.cz+F.D/2-.9;
  c.gctx.yard={x:yx,y:0,z:yz-.9,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vnWaterButt(yx,0,yz,.42,1.08);
  vnCrate(yx+.1,0,yz-1.25,.76,.24,c.col.wood);
 },

 yard_rack:function(c){
  const F=c.H.frame,yx=F.cx-F.W/2-1.2,yz=F.cz;
  c.gctx.yard={x:yx,y:0,z:yz+1.2,ry:Math.PI/2};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vnDryingRack(yx,0,yz,Math.PI/2,3.0);
  vnWaterButt(F.cx+F.W/2+.9,0,F.cz+F.D/2-.8,.38,1.0);
 },

 yard_leanto:function(c){
  const F=c.H.frame,lx=F.cx+F.W/2+1.15;
  for(const sz of[-F.D/2+.25,F.D/2-.25])vPst('vPost',lx+.95,0,F.cz+sz,.07,2.05,c.col.wood);
  kput('vTarpB',[lx,F.plinth+F.hs[0]-.48,F.cz],vQ(0,0,.28),[2.35,.06,F.D-.3],vC(0xb0a080));
  c.gctx.yard={x:lx+.25,y:0,z:F.cz+.8,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vnBarrel(lx+.2,0,F.cz-.95,.40,.98,c.col.wood);
  vnCrate(lx+.45,0,F.cz+.55,.75,.2,c.col.wood);
  vnSacks(lx-.1,0,F.cz+1.35,3);
 },

 yard_craft:function(c){
  const F=c.H.frame;
  if(F.wing){
   const Wg=F.wing,yw=Wg.W,yd=Math.max(2.2,(F.cz+F.D/2)-(Wg.cz+Wg.D/2));
   const yz=Wg.cz+Wg.D/2+yd/2;
   vnFence(Wg.cx,0,yz,yw,yd,0,c.col.wood,1.2,1.15);
   vnPaving(Wg.cx,.02,yz,yw-.4,yd-.4,0,c.col.stoneDark,5);
   c.gctx.yard={x:Wg.cx-.6,y:0,z:yz,ry:0};
   if(!(c.H.grafts&&c.H.grafts['G.yard_dress'])){
    vnBarrel(Wg.cx-.9,0,yz-.35,.38,.95,c.col.wood);
    vnCrate(Wg.cx+.85,0,yz-.3,.72,.2,c.col.wood);
   }
  }else{
   const yz=F.cz+F.D/2+1.9;
   vnFence(F.cx,0,yz,F.W+1.2,2.8,0,c.col.wood,1.5,1.1);
   c.gctx.yard={x:F.cx+F.W/2-.9,y:0,z:yz,ry:0};
   if(!(c.H.grafts&&c.H.grafts['G.yard_dress']))vnBarrel(F.cx-F.W/2+.9,0,yz-.4,.38,.95,c.col.wood);
  }
 },

 yard_planter:function(c){
  const F=c.H.frame,zf=F.cz+F.D/2+1.15;
  c.gctx.yard={x:F.cx+F.W/2-1.2,y:0,z:zf,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  for(const sx of[-1,1])vnPlanter(F.cx+sx*(F.W/2-1.15),0,zf,1.5,.62,0,c.col.wood);
  vnPaving(F.cx,.02,zf+.85,2.4,1.8,0,c.col.stoneDark,5);
 },

 yard_lamp_court:function(c){
  const F=c.H.frame,CT=F.court||{W:F.W+7.6,D:F.D+8.4,h:2.2};
  const CW=CT.W,CD=CT.D,h=CT.h,zc=0;
  for(const sx of[-1,1]){
   vB('vStone',sx*CW/2,0,zc,.52,h,CD,0,c.col.stoneDark);
   vB('vStone',sx*CW/2,h,zc,.78,.26,CD+.24,0,c.col.stone);
  }
  vB('vStone',0,0,zc-CD/2,CW,h,.52,0,c.col.stoneDark);
  vB('vStone',0,h,zc-CD/2,CW+.24,.26,.78,0,c.col.stone);
  const segL=CW/2-1.9;
  for(const sx of[-1,1]){
   vB('vStone',sx*(1.9+segL/2),0,zc+CD/2,segL,h,.52,0,c.col.stoneDark);
   vB('vStone',sx*(1.9+segL/2),h,zc+CD/2,segL+.24,.26,.78,0,c.col.stone);
   vB('vStone',sx*2.1,0,zc+CD/2,.88,h+.75,.88,0,c.col.stone);
   kput('vPyrCu',[sx*2.1,h+.75,zc+CD/2],null,[1.08,.65,1.08],c.col.copper);
   if(vLit())vnLampPost(sx*3.1,0,zc+CD/2+.95,2.95);
  }
  for(let k=-2;k<=2;k++)vB('vIron',k*.56,0,zc+CD/2,.055,h-.25,.055,0,vC(0x2e2a26));
  vB('vIron',0,h-.38,zc+CD/2,3.4,.075,.075,0,vC(0x2e2a26));
  c.gctx.yard={x:-CW/2+2.2,y:0,z:zc+CD/2-1.6,ry:0};
  if(!(c.H.grafts&&c.H.grafts['G.yard_dress'])){
   for(const sx of[-1,1])vnPlanter(sx*(CW/2-2.4),0,zc+CD/2-1.6,2.1,.78,0,c.col.wood);
  }
 },

 emb_patch:function(c){
  const F=c.H.frame;
  vnPatch(F.cx+F.W/2-.08,F.plinth,F.cz,Math.PI/2,F.D-.3,F.hs[0],2);
  vnPatch(F.cx,F.plinth,F.cz-F.D/2+.08,Math.PI,F.W-.3,F.hs[0],2);
 },

 emb_sun_orb:function(c){
  if(c.H.grafts&&c.H.grafts['G.door_trim'])return;
  const F=c.H.frame,yy=F.plinth+F.hs[0]-.52;
  izmodSunMedallion(F.cx,yy,F.cz+F.D/2,0,.22,c.col.wood);
 },

 emb_banner:function(c){
  const F=c.H.frame,bx=F.cx+F.W/2-.35,bz=F.cz+F.D/2+.22;
  vnBannerPole(bx,F.plinth+.4,bz,0,3.6,vC(vPick(VPAL.orange)));
 },

 emb_turret:function(c){
  const F=c.H.frame,tx=F.cx-F.W/2-.85,tz=F.cz-F.D/2+.85,tw=3.1;
  const th=F.plinth+F.hs[0]+F.hs[1]+2.6;
  vB('vStone',tx,0,tz,tw,th,tw,0,c.col.stone);
  vnCornice('vStone',tx,th,tz,tw,tw,0,c.col.stone,2);
  for(let k=0;k<4;k++){
   const a=k*Math.PI/2,p=loc(tx,tz,0,tw/2,a);
   vnPlate(p[0],th-2.1,p[1],.68,1.25,.14,a);
  }
  kput('vPyrCu',[tx,th+.85,tz],null,[tw+.55,2.25,tw+.55],c.col.copper);
  vBall('vFinial',tx,th+3.2,tz,.25);
 }
};
