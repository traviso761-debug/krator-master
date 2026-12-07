/* ================================================================= SHELL: modular brutalist & clamshell parts (88q)
   [draw]. Reusable Shell parts for SHLMOD (88p): spiked slab-iron embrasures, riveted blast shutters, machicolated
   casemate bays, slag-chain hoists, redlead hazard-chevron blast doors, scavenged clamshell rib-shields, full fluted
   clamshell valve vaults, universal anti-flyer roof spikes/blades/pintles, Anvil-Sun bosses, and Goto-coal cressets. */

function shlmodDrawRoof(H,x,y,z,w,d,col,gctx){
 const rf=H.slots['F.roof'],af=H.slots['roof.antiflyer'];
 gctx.roof={x,y,z,w,d,ry:0};
 if(rf==='roof_ziggurat_bunker'){
  /* Stepped brutalist command penthouse / war-lantern over armored slab-iron casemate deck */
  vB('shlSlab',x,y-.08,z,w+.42,.34,d+.42,0,col.iron);
  shnAntiFlyerRoof(x,y+.26,z,w+.38,d+.38,0,af==='af_harpoon_pintle'?'af_chevaux_spikes':af,col.iron,col.dark,col.bronze);
  const pw=w*.62,pd=d*.58,ph=2.55;
  kput('shlBatterC',[x,y+.24,z-.25],null,[pw+.65,ph,pd+.65],col.wall);
  vB('shlSlab',x,y+ph+.12,z-.25,pw+.42,.30,pd+.42,0,col.iron);
  vB('shlBronze',x,y+ph+.16,z-.25,pw+.46,.08,pd+.46,0,col.bronze);
  shnHazardChevrons(x,y+1.82,z-.25+pd*.5+.18,0,pw*.72,.26,col.accent,col.dark);
  for(const sx of[-1,0,1])vnGlowPlate(x+sx*(pw*.27),y+1.18,z-.25+pd*.5+.22,.92,.44,.16,0);
  shnAntiFlyerRoof(x,y+ph+.42,z-.25,pw+.36,pd+.36,0,af,col.iron,col.dark,col.bronze);
 }else if(rf==='roof_forge_monitor'){
  /* Dark parkerized slab-iron raked blast-deck + raised clerestory forge monitor & bronze-ribbed armor */
  vB('shlSlab',x,y-.08,z,w+.44,.34,d+.44,0,col.iron);
  for(const sz of[-1,1]){
   kput('shlSlab',[x,y+.58,z+sz*(d*.27)],vQ(0,sz*.24,0),[w+.24,.18,d*.46],col.dark);
   for(let i=-2;i<=2;i++)vB('shlBronze',x+i*(w*.20),y+.64,z+sz*(d*.27),.14,.16,d*.44,0,col.bronze);
  }
  const mw=w*.74,md=d*.36,mh=1.75;
  vB('shlSlab',x,y+.26,z,mw,mh,md,0,col.iron);
  vB('shlSlab',x,y+.26+mh,z,mw+.36,.24,md+.36,0,col.dark);
  for(let i=-2;i<=2;i++){
   for(const sz of[-1,1])vnGlowPlate(x+i*(mw*.18),y+.95,z+sz*(md/2+.08),.72,.42,.12,sz>0?0:Math.PI);
  }
  shnAntiFlyerRoof(x,y+.50+mh,z,mw+.32,md+.32,0,af,col.iron,col.dark,col.bronze);
  shnSulfurFlue(x+w*.34,y+.26,z-d*.28,3.2,.34,col.iron,col.brick,col.wall);
 }else if(rf==='roof_slab_deck'){
  vB('shlSlab',x,y-.08,z,w+.36,.32,d+.36,0,col.iron);
  shnAntiFlyerRoof(x,y+.24,z,w+.32,d+.32,0,af,col.iron,col.dark,col.bronze);
 }else{
  vB('shlConc',x,y-.08,z,w+.28,.28,d+.28,0,col.wall);
  shnAntiFlyerRoof(x,y+.20,z,w+.24,d+.24,0,af,col.iron,col.dark,col.bronze);
 }
}

const SHLMOD_DRAW={
 blank:function(){},

 win_slit:function(c){
  const w=.74,h=.92,wy=c.y+c.sill+.12;
  vnWin(c.x,wy,c.z,c.ry,w,h,'open','shlSlab',c.col.iron);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_barred:function(c){
  const w=Math.min(1.08,c.bw*.48),h=1.05,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'open','shlSlab',c.col.iron);
  if(!(c.H.grafts&&c.H.grafts['G.window_grill']&&c.face==='F')){
   for(let i=-1;i<=1;i++){
    const q=loc(c.x,c.z,i*w*.30,.15,c.ry);
    vB('shlSlab',q[0],wy-.04,q[1],.055,h+.08,.07,c.ry,c.col.dark);
    kput('shlSpike',[q[0],wy+h+.04,q[1]],null,[.045,.16,.045],c.col.iron);
   }
  }
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_shutter:function(c){
  const w=Math.min(1.18,c.bw*.52),h=1.28,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,'glass','shlSlab',c.col.iron);
  for(const sx of[-1,1]){
   const q=loc(c.x,c.z,sx*(w/2+.28),.18,c.ry);
   kput('shlSlab',[q[0],wy+h/2,q[1]],vQ(c.ry,0,0).multiply(qEuler(0,-sx*.48,0)),[w*.44,h,.05],c.col.dark);
  }
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_lit:function(c){
  const w=Math.min(1.22,c.bw*.52),h=1.48,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,vLit()?'lit':'glass','shlSlab',c.col.iron);
  const jb=loc(c.x,c.z,0,.16,c.ry);
  vB('shlBronze',jb[0],wy+h+.12,jb[1],w+.38,.08,.18,c.ry,c.col.bronze);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 casemate_bay:function(c){
  const bw=Math.min(2.4,c.bw-.2),bd=1.06,p=loc(c.x,c.z,0,bd/2,c.ry);
  vB('shlSlab',p[0],c.y-.16,p[1],bw,.22,bd,c.ry,c.col.dark);
  for(const sx of[-1,1]){
   const g=loc(c.x,c.z,sx*(bw*.38),.42,c.ry);
   kput('shlGusset',[g[0],c.y-.72,g[1]],vQ(c.ry,Math.PI,0),[.12,.58,.68],c.col.iron);
  }
  const fr=loc(c.x,c.z,0,bd-.09,c.ry);
  vB('shlSlab',fr[0],c.y,fr[1],bw,1.05,.16,c.ry,c.col.iron);
  shnHazardChevrons(fr[0],c.y+.68,fr[1],c.ry,bw-.2,.24,c.col.accent,c.col.dark);
  for(let i=-2;i<=2;i++){
   const sp=loc(c.x,c.z,i*(bw*.19),bd,c.ry);
   kput('shlSpike',[sp[0],c.y+1.02,sp[1]],vQ(c.ry,.45,0),[.045,.42,.045],c.col.dark);
  }
  vnWin(c.x,c.y+.45,c.z,c.ry,1.05,1.55,vLit()?'lit':'glass','shlSlab',c.col.iron);
 },

 hoist_hatch:function(c){
  const w=1.08,h=1.62,wy=c.y+.38;
  vnOpening(c.x,wy,c.z,c.ry,w,h,'shut',c.col.dark);
  shnHazardChevrons(c.x,wy+h+.06,c.z,c.ry,w+.48,.28,c.col.accent,c.col.dark);
  const a=loc(c.x,c.z,0,-.1,c.ry),b=loc(c.x,c.z,0,1.12,c.ry);
  vBeam([a[0],wy+h+.42,a[1]],[b[0],wy+h+.46,b[1]],.14,c.col.iron,'shlSlab');
  vB('shlBronze',b[0],wy+h+.22,b[1],.24,.24,.24,c.ry,c.col.bronze);
  vPst('vPipe',b[0],wy-.45,b[1],.03,h+.68,c.col.dark);
  vB('shlSlab',b[0],wy-.68,b[1],.58,.36,.52,c.ry,c.col.iron);
 },

 door_iron:function(c){
  const dw=1.00,dh=2.05;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'shlSlab',c.col.iron,c.col.dark,true);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_chevron:function(c){
  const dw=1.15,dh=2.22;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'shlSlab',c.col.iron,c.col.dark,true);
  if(!(c.H.grafts&&c.H.grafts['G.door_trim']))shnHazardChevrons(c.x,c.y+dh+.12,c.z,c.ry,dw+.55,.28,c.col.accent,c.col.dark);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_foundry:function(c){
  const dw=1.15,dh=2.22;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'shlSlab',c.col.iron,c.col.dark,true);
  shnHazardChevrons(c.x,c.y+dh+.12,c.z,c.ry,dw+.6,.30,c.col.accent,c.col.dark);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
  /* Pit-foundry outdoor anvil hearth & quench trough beside the door */
  const dir=c.b===0?1:-1,fx=c.x+dir*c.bw*.88,fp=loc(fx,c.z,0,.62,c.ry);
  vB('shlBrick',fp[0],0,fp[1],1.45,.92,.95,c.ry,c.col.brick);
  vBall('vEmber',fp[0],.98,fp[1],.26,null,.65);
  const ap=loc(fx,c.z,dir*.85,.72,c.ry);
  vB('shlSlag',ap[0],0,ap[1],.55,.52,.45,c.ry,c.col.slag);
  vB('shlBronze',ap[0],.52,ap[1],.68,.26,.28,c.ry,c.col.bronze);
 },

 door_keep:function(c){
  const dw=1.55,dh=2.65;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'shlSlab',c.col.iron,c.col.dark,false);
  const lnd=loc(c.x,c.z,0,.58,c.ry);
  vB('shlSlag',lnd[0],0,lnd[1],dw+1.4,c.y,1.16,c.ry,c.col.slag);
  const steps=Math.max(3,Math.round(c.y/.22)),stPos=loc(c.x,c.z,0,1.16+steps*.16,c.ry);
  vnStairs(stPos[0],0,stPos[1],c.ry,dw+1.0,c.y,steps,'shlSlag',c.col.slag);
  if(!(c.H.grafts&&c.H.grafts['G.door_trim'])){
   shnHazardChevrons(c.x,c.y+dh+.10,c.z,c.ry,dw+.8,.30,c.col.accent,c.col.dark);
   shnAnvilSunBoss(c.x,c.y+dh+.82,c.z,c.ry,.92,c.col.iron,c.col.bronze,c.col.oxblood,c.col.lime);
  }
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 awn_visor:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning'])return;
  const w=Math.min(2.1,c.bw-.1),p=loc(c.x,c.z,0,.46,c.ry),yy=c.y+2.36;
  kput('shlSlab',[p[0],yy,p[1]],vQ(c.ry,.34,0),[w,.09,.94],c.col.iron);
  for(const sx of[-1,1]){
   const g=loc(c.x,c.z,sx*(w*.43),.26,c.ry);
   kput('shlGusset',[g[0],yy-.38,g[1]],vQ(c.ry,Math.PI,0),[.09,.38,.52],c.col.dark);
  }
 },

 awn_chain:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning'])return;
  const w=Math.min(2.35,c.bw),p=loc(c.x,c.z,0,.56,c.ry),yy=c.y+2.48;
  vB('shlSlab',p[0],yy,p[1],w,.11,1.12,c.ry,c.col.iron);
  vB('shlBronze',p[0],yy+.02,p[1],w+.04,.06,1.16,c.ry,c.col.bronze);
  for(const sx of[-1,1]){
   const a=loc(c.x,c.z,sx*(w*.42),.05,c.ry),b=loc(c.x,c.z,sx*(w*.42),1.02,c.ry);
   vBeam([a[0],yy+.68,a[1]],[b[0],yy+.08,b[1]],.045,c.col.dark,'shlSlab');
  }
 },

 awn_casemate:function(c){
  const F=c.H.frame,pw=3.6,pd=1.85,pz=F.cz+F.D/2+pd/2;
  for(const sx of[-1,1]){
   kput('shlBatterC',[c.x+sx*(pw/2-.32),0,pz],null,[.72,F.plinth+F.hs[0]-.2,.72],c.col.wall);
   vB('shlSlab',c.x+sx*(pw/2-.32),F.plinth,pz+.3,.32,F.hs[0]-.3,.28,0,c.col.iron);
  }
  vB('shlSlab',c.x,F.plinth+F.hs[0]-.25,pz,pw+.24,.32,pd+.15,0,c.col.iron);
  for(let i=-2;i<=2;i++)kput('shlSpike',[c.x+i*.72,F.plinth+F.hs[0]+.07,pz+pd/2-.08],vQ(0,.48,0),[.05,.52,.05],c.col.dark);
 },

 yard_slag_bin:function(c){
  const F=c.H.frame,yx=F.cx+F.W/2+1.05,yz=F.cz+F.D/2-.85;
  c.gctx.yard={x:yx,y:0,z:yz-1.0,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vB('shlSlab',yx,0,yz,.98,.62,.76,0,c.col.dark);
  vBall('vRock',yx,0.62,yz,.36,c.col.slag,.55);
  vnBarrel(yx-.05,0,yz-1.15,.40,.98,c.col.iron);
 },

 yard_cresset:function(c){
  const F=c.H.frame,zf=F.cz+F.D/2+1.05;
  c.gctx.yard={x:F.cx+F.W/2-.85,y:0,z:zf+.5,ry:0};
  for(const sx of[-1,1]){
   const bx=F.cx+sx*(F.W/2-.45);
   vPst('vPipe',bx,0,zf,.11,1.65,c.col.dark);
   vPst('vConeI',bx,1.62,zf,.22,.32,c.col.iron);
   vBall('vEmber',bx,1.95,zf,.15);
  }
 },

 yard_stockade:function(c){
  const F=c.H.frame;
  if(F.wing){
   const Wg=F.wing,yw=Wg.W,yd=Math.max(2.2,(F.cz+F.D/2)-(Wg.cz+Wg.D/2)),yz=Wg.cz+Wg.D/2+yd/2;
   vnPaving(Wg.cx,.02,yz,yw-.3,yd-.3,0,c.col.slag,6);
   for(let i=0;i<=4;i++){
    if(i===2)continue;
    const xx=Wg.cx-yw/2+yw*i/4;
    vB('shlSlab',xx,0,yz+yd/2,.12,1.95,.12,0,c.col.iron);
    kput('shlSpike',[xx,1.95,yz+yd/2],null,[.05,.38,.05],c.col.dark);
   }
   vB('shlSlab',Wg.cx,1.65,yz+yd/2,yw,.09,.09,0,c.col.dark);
   c.gctx.yard={x:Wg.cx-.55,y:0,z:yz,ry:0};
  }
 },

 yard_bastion_wall:function(c){
  const F=c.H.frame,CT=F.court||{W:F.W+8,D:F.D+8.5,h:2.3};
  const CW=CT.W,CD=CT.D,h=CT.h;
  for(const sx of[-1,1]){
   vB('shlConc',sx*CW/2,0,0,.56,h,CD,0,c.col.wall);
   vB('shlSlab',sx*CW/2,h,0,.74,.18,CD+.2,0,c.col.iron);
   for(let k=-3;k<=3;k++)kput('shlSpike',[sx*CW/2,h+.18,k*(CD*.13)],vQ(sx*Math.PI/2,.42,0),[.05,.48,.05],c.col.dark);
  }
  vB('shlConc',0,0,-CD/2,CW,h,.56,0,c.col.wall);
  vB('shlSlab',0,h,-CD/2,CW+.2,.18,.74,0,c.col.iron);
  const segL=CW/2-2.0;
  for(const sx of[-1,1]){
   vB('shlConc',sx*(2.0+segL/2),0,CD/2,segL,h,.56,0,c.col.wall);
   vB('shlSlab',sx*(2.0+segL/2),h,CD/2,segL+.2,.18,.74,0,c.col.iron);
   kput('shlBatterC',[sx*2.15,0,CD/2],null,[1.15,h+.85,1.15],c.col.wall);
   shnCoalCresset(sx*2.15,h+.55,CD/2+.52,0,c.col.iron,c.col.dark);
   if(vLit())vnLampPost(sx*3.35,0,CD/2+1.05,3.0);
  }
  for(let k=-3;k<=3;k++)vB('shlSlab',k*.48,0,CD/2,.065,h-.2,.065,0,c.col.dark);
  vB('shlSlab',0,h-.32,CD/2,3.6,.09,.09,0,c.col.iron);
  c.gctx.yard={x:-CW/2+2.3,y:0,z:CD/2-1.8,ry:0};
 },

 emb_cohort:function(c){
  const F=c.H.frame;
  shnCohortStencil(F.cx+F.W*.28,F.plinth+F.hs[0]-.58,F.cz+F.D/2,0,c.H.style.cohort,c.col.lime,c.col.oxblood);
 },

 emb_anvil_sun:function(c){
  const F=c.H.frame;
  shnAnvilSunBoss(F.cx-F.W*.28,F.plinth+F.hs[0]-.62,F.cz+F.D/2,0,.78,c.col.iron,c.col.bronze,c.col.oxblood,c.col.lime);
 },

 emb_flue:function(c){
  const F=c.H.frame,hTot=F.plinth+F.hs.reduce((a,b)=>a+b,0)+2.4;
  shnSulfurFlue(F.cx-F.W/2-.55,0,F.cz-F.D*.25,hTot,.38,c.col.iron,c.col.brick,c.col.wall);
 },

 emb_turret:function(c){
  const F=c.H.frame,tx=F.cx-F.W/2-.85,tz=F.cz-F.D/2+.85,tw=3.2;
  const th=F.plinth+F.hs[0]+F.hs[1]+2.4;
  kput('shlBatterC',[tx,0,tz],null,[tw+.5,th,tw+.5],c.col.wall);
  vB('shlSlab',tx,th-.12,tz,tw+.35,.28,tw+.35,0,c.col.iron);
  shnAntiFlyerRoof(tx,th+.16,tz,tw+.3,tw+.3,0,'af_chevaux_spikes',c.col.iron,c.col.dark,c.col.bronze);
  for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(tx,tz,0,tw*.46,a);vnGlowPlate(p[0],th-1.85,p[1],.72,.52,.14,a);}
 }
};
