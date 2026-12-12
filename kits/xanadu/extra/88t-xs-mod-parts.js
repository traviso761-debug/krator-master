/* ================================================================= SCRAP XANADU: modular parts & hollow tank shell (88t)
   [draw]. XSMOD_DRAW[part](c) + xsTankBody:
   - xsTankBody draws stood-up salvage tanks & corner turrets as 1-instance drums when solid, or as N-gon facet shells cut
     cleanly around doorways and portholes when VERN.cur.hollow is on (zero dark voids).
   - XSMOD_DRAW wraps Scrap Xanadu's helpers (87t, 87u, 87v) so middle/rich houses keep whole panels, bronze jali, dressed
     girders and taut cable, while poor houses use stood-up tanks, unpainted/copper lapped sheets, mud bottle-arcs and tarps. */
function xsTankSegments(n,cuts){
 const TAU0=Math.PI*2,da=TAU0/n,out=[];
 const normA=a=>{a=a%TAU0;return a>Math.PI?a-TAU0:a<-Math.PI?a+TAU0:a;};
 for(let i=0;i<n;i++){
  const a=i*da;let yMin=0,yMax=1e9,blocked=false;
  for(const c of(cuts||[])){
   const d=Math.abs(normA(a-(c.ry||0))),half=((c.w||1)/(2*(c.r||2.5)))+da*.48;
   if(d<=half){
    const cy0=c.y0||0,cy1=cy0+(c.h||2.0);
    if(cy0<=.08){yMin=Math.max(yMin,cy1);if(cy1>=c.wallH-.08)blocked=true;}
    else{yMax=Math.min(yMax,cy0);yMin=Math.max(yMin,cy1);}
   }
  }
  if(blocked)continue;
  if(yMax<1e8){out.push({i,a,kind:'split',sillH:yMax,lintelY:yMin});}
  else out.push({i,a,kind:'span',y0:yMin});
 }
 return out;
}

function xsTankBody(cx,y,cz,r,h,o){
 o=o||{};const C=VERN.cur,verd=!!o.verd,c=o.c||xsFound(70,cx*10,cz*10);
 if(!(C&&C.hollow&&!o.turret)){
  return xnXSTank(cx,y,cz,r,h,{item:verd?'xsDrumV':'xsDrumW',c,cap:o.cap||'dome',rise:o.rise==null?.28:o.rise,band:o.band||2});
 }
 if(typeof VHOLLOW!=='undefined')VHOLLOW.bodies++;
 const n=o.n||16,t=o.t||.26,rm=r-t/2,cw=2*rm*Math.tan(Math.PI/n)+.05;
 const boxIt=verd?'xsVerdB':'xsShellB';
 const cuts=(o.cuts||[]).map(q=>Object.assign({r,wallH:h},q));
 const segs=xsTankSegments(n,cuts);
 for(const s of segs){
  const px=cx+Math.sin(s.a)*rm,pz=cz+Math.cos(s.a)*rm;
  if(s.kind==='span'){
   const sh=h-s.y0;if(sh>.06){vB(boxIt,px,y+s.y0,pz,cw,sh,t,s.a,c);if(typeof VHOLLOW!=='undefined')VHOLLOW.walls++;}
  }else{
   if(s.sillH>.06){vB(boxIt,px,y,pz,cw,s.sillH,t,s.a,c);if(typeof VHOLLOW!=='undefined')VHOLLOW.walls++;}
   const lh=h-s.lintelY;if(lh>.06){vB(boxIt,px,y+s.lintelY,pz,cw,lh,t,s.a,c);if(typeof VHOLLOW!=='undefined')VHOLLOW.walls++;}
  }
 }
 /* steel bands above doorway height + interior timber floor + cap */
 const bc=xC(XS_PLAIN.steel);
 for(let yy=2.25;yy<h-.25;yy+=1.4)kput('xsRing',[cx,y+yy,cz],qEuler(Math.PI/2,0,0),[r+.05,r+.05,r*1.4],bc);
 kput('xDisc',[cx,y+.02,cz],null,[r-t+.04,.06,r-t+.04],xC(XPAL.aged[0]));
 if(o.cap==='dome')kput(verd?'xsDomeV':'xsDomeW',[cx,y+h,cz],null,[r*1.02,r*(o.rise==null?.28:o.rise),r*1.02],c);
 else kput(verd?'xsDrumV':'xsDrumW',[cx,y+h,cz],null,[r*1.05,.14,r*1.05],c);
 return y+h;
}

const XSMOD_DRAW={};
(function(){
 'use strict';
 const at=(c,u,o)=>loc(c.x,c.z,u,o,c.ry);

 function tankOrBoxDoor(c,w,h,frameItem,fc,leafC){
  if(c.y>.08)xnFlight(c.x,0,c.z,c.ry,w+.36,c.y,'vStone',xC(XS.stone));
  if(c.shape!=='tank'){
   vnDoor(c.x,c.y,c.z,c.ry,w,h,frameItem||'xPaint',fc,leafC,true);
   return;
  }
  if(!c.hollow){
   const p=at(c,0,.03);vnDoor(p[0],c.y,p[1],c.ry,w,h,frameItem||'vWood',fc,leafC,true);
   return;
  }
  /* hollow tank doorway: timber jambs, lintel, walk strip across shell thickness, and swung-open leaf inside */
  if(typeof KWALK!=='undefined'&&typeof IZDOOR!=='undefined'&&IZDOOR._w){
   const pIn=at(c,0,-c.wallT-.45),pOut=at(c,0,.45),wIn=IZDOOR._w(pIn[0],c.y,pIn[1]),wOut=IZDOOR._w(pOut[0],c.y,pOut[1]);
   KWALK.strip({a:[wOut[0],wOut[2],wOut[1]],b:[wIn[0],wIn[2],wIn[1]],w:Math.max(.6,w-.1),name:'xs tank door',tag:'interior:xs-tank-door'});
  }
  const fi=frameItem||'vWood';
  for(const s of[-1,1]){const q=at(c,s*(w/2+.07),.06);vB(fi,q[0],c.y,q[1],.14,h+.14,.22,c.ry,fc);}
  const lp=at(c,0,.06);vB(fi,lp[0],c.y+h,lp[1],w+.34,.16,.24,c.ry,fc);
  const lf=at(c,-w/2+.06,-c.wallT-w*.42);
  kput('vWood',[lf[0],c.y+h/2,lf[1]],qEuler(0,c.ry+Math.PI/2,0),[w*.88,h-.06,.06],leafC||fc);
 }

 /* ---------------------------------------------------------------- doors & workshops */
 XSMOD_DRAW.board_door=c=>{
  tankOrBoxDoor(c,1.0,2.08,'vWood',c.col.tim,c.col.dark);
 };
 XSMOD_DRAW.pointed_bottle_door=c=>{
  tankOrBoxDoor(c,1.02,2.1,'vWood',c.col.tim,c.col.dark);
  const p=at(c,0,.06);
  xnXSBottles(p[0],c.y+2.14,p[1],c.ry,2.1,.78,{s:.18,arcs:[{cu:0,cv:.02,r0:.18}]});
 };
 XSMOD_DRAW.poor_workshop=c=>{
  tankOrBoxDoor(c,1.28,2.15,'vWood',c.col.tim,c.col.dark);
  /* salvage tinker bench + stacked hull offcuts beside opening */
  const b=at(c,.95,.58);
  vB('vWood',b[0],c.y,b[1],1.25,.82,.56,c.ry,c.col.tim);
  vB('xsVerdB',b[0],c.y+.82,b[1],.52,.05,.38,c.ry+.12,xC(XS.verd));
  const s=at(c,-1.05,.46);
  vB('xsPanel',s[0],c.y,s[1],.78,1.15,.08,c.ry+.08,xsFound(91,c.x*10,c.z*10));
  vPst('xsBronzeC',s[0],c.y,s[1]+.24,.05,1.25,xC(XS.bronze));
 };
 XSMOD_DRAW.panel_door=c=>{
  const S=c.sc;
  tankOrBoxDoor(c,1.12,2.28,'xPaint',xC(S.frame[0]),c.col.dark);
  const m=at(c,0,.08);
  vB('xPaint',m[0],c.y+2.28,m[1],1.62,.18,.14,c.ry,xC(S.frame[1]));
  vB('xsBronzeB',m[0],c.y+2.46,m[1],1.78,.08,.16,c.ry,xC(XS.bronze));
 };
 XSMOD_DRAW.girder_porch=c=>{
  const S=c.sc,pd=1.45,pw=2.35;
  XSMOD_DRAW.panel_door(c);
  for(const s of[-1,1]){const q=at(c,s*.95,pd);xnXSCol(q[0],0,q[1],c.y+2.85,c.ry,{S,s:.24});}
  const m=at(c,0,pd/2+.08);
  vB('xsShellB',m[0],c.y+2.85,m[1],pw,.18,pd+.24,c.ry,xC(S.b));
  vB('xsBronzeB',m[0],c.y+3.03,m[1],pw+.08,.07,pd+.3,c.ry,xC(XS.bronze));
 };
 XSMOD_DRAW.salvage_shop=c=>{
  const S=c.sc;
  const d0=at(c,-.62,0),w0=at(c,.66,0),ct=at(c,.66,.42);
  if(c.y>.08)xnFlight(d0[0],0,d0[1],c.ry,1.3,c.y,'vStone',xC(XS.stone));
  vnDoor(d0[0],c.y,d0[1],c.ry,.98,2.22,'xPaint',xC(S.frame[0]),c.col.dark,true);
  xnXSWin(w0[0],c.y+.78,w0[1],c.ry,1.28,1.35,{S,lit:c.H.style.lit});
  vB('xsShellB',ct[0],c.y,ct[1],1.34,.82,.48,c.ry,xC(S.b));
  vB('xsBronzeB',ct[0],c.y+.82,ct[1],1.4,.06,.54,c.ry,xC(XS.bronze));
  const cr=at(c,1.15,.92);vnCrate(cr[0],0,cr[1],.68,.2);
 };
 XSMOD_DRAW.artisan_workshop=c=>{
  const S=c.sc;
  const d0=at(c,-.55,0),pL=at(c,-1.18,.22),pR=at(c,1.18,.22);
  if(c.y>.08)xnFlight(d0[0],0,d0[1],c.ry,1.4,c.y,'vStone',xC(XS.stone));
  vnDoor(d0[0],c.y,d0[1],c.ry,1.08,2.26,'xPaint',xC(S.frame[0]),c.col.dark,true);
  xnXSCol(pL[0],c.y,pL[1],2.58,c.ry,{S,s:.2,cap:false});
  xnXSCol(pR[0],c.y,pR[1],2.58,c.ry,{S,s:.2,cap:false});
  xnXSBeam(pL,pR,c.y+2.76,{S,h:.28,w:.24});
  const wb=at(c,.68,.48);
  vB('xsShellB',wb[0],c.y,wb[1],1.18,.84,.54,c.ry,xC(S.a));
  vB('xsBronzeB',wb[0],c.y+.84,wb[1],1.24,.07,.58,c.ry,xC(XS.bronze));
  const st=at(c,1.22,.85);
  vB('xsPanelV',st[0],0,st[1],.72,1.1,.08,c.ry,xC(XS.verd));
 };
 XSMOD_DRAW.girder_portal=c=>{
  const S=c.sc;
  if(c.y>.08)xnFlight(c.x,0,c.z,c.ry,2.1,c.y,'vStone',xC(XS.stone));
  xnDoorway(c.x,c.y,c.z,c.ry,1.85,2.65,{c:c.col.dark});
  const pL=at(c,-1.28,.52),pR=at(c,1.28,.52),m=at(c,0,.52),w0=at(c,0,.64);
  xnXSCol(pL[0],0,pL[1],c.y+3.05,c.ry,{S,s:.28});
  xnXSCol(pR[0],0,pR[1],c.y+3.05,c.ry,{S,s:.28});
  xnXSBeam(pL,pR,c.y+3.38,{S,h:.34});
  kput('xArcP',[m[0],c.y+3.38,m[1]],qEuler(0,c.ry,0),[2.85,1.05,.2],xC(S.frame[1]));
  xnXSWheel(w0[0],c.y+3.92,w0[1],c.ry,.38);
 };

 /* ---------------------------------------------------------------- windows & upper bays */
 XSMOD_DRAW.blank=()=>{};
 XSMOD_DRAW.covered=()=>{};
 XSMOD_DRAW.porthole=c=>{
  const y=c.y+c.sill+.38,r=.36;
  if(c.hollow){
   if(c.shape!=='tank')xnPane(c.x,y-r*.75,c.z,r*1.5,r*1.5,.16,c.ry,'glass');
   const g=at(c,0,.04),q=qEuler(0,c.ry,0);
   kput('xsGlassDisc',[g[0],y,g[1]],q,[r,r,.04]);
   kput('xsRing',[g[0],y,g[1]],q,[r*1.08,r*1.08,r*2.5],xC(XS.bronze));
  }else{
   const p=at(c,0,.03);xnXSPort(p[0],y,p[1],c.ry,r,false);
  }
 };
 XSMOD_DRAW.board_win=c=>{
  const y=c.y+c.sill;
  if(c.shape==='tank'){
   XSMOD_DRAW.porthole(c);return;
  }
  vnWin(c.x,y,c.z,c.ry,.92,1.05,'glass','vWood',c.col.tim,false);
 };
 XSMOD_DRAW.bottle_arc_win=c=>{
  if(c.shape==='tank'){XSMOD_DRAW.porthole(c);return;}
  const y=c.y+c.sill;
  vnWin(c.x,y,c.z,c.ry,.95,1.05,'glass','vWood',c.col.tim,false);
  const p=at(c,0,.05);
  xnXSBottles(p[0],y+1.1,p[1],c.ry,1.65,.58,{s:.16,arcs:[{cu:0,cv:.02,r0:.14}]});
 };
 XSMOD_DRAW.cholet_win=c=>{
  xnXSWin(c.x,c.y+c.sill,c.z,c.ry,Math.min(1.22,c.bw*.52),1.28,{S:c.sc,arch:false,lit:false});
 };
 XSMOD_DRAW.pointed_win=c=>{
  xnXSWin(c.x,c.y+c.sill,c.z,c.ry,Math.min(1.22,c.bw*.52),1.28,{S:c.sc,arch:true,lit:false});
 };
 XSMOD_DRAW.lit_jali_win=c=>{
  xnXSWin(c.x,c.y+c.sill,c.z,c.ry,Math.min(1.26,c.bw*.54),1.32,{S:c.sc,arch:true,lit:true});
 };
 XSMOD_DRAW.glaze_bay=c=>{
  const S=c.sc,w=Math.min(2.35,c.bw*.86),h=Math.min(2.15,c.h-.55),dp=.95,y=c.y+.32;
  if(!c.hollow){
   xnXSBay(c.x,y,c.z+.06,c.ry,w,h,dp,S,c.H.style.lit);
   return;
  }
  /* hollow bay: cut wall opening via xnPane, then draw transparent bronze-mullioned bay projection with NO opaque inner box */
  xnPane(c.x,y+.08,c.z,w-.24,h-.2,.16,c.ry,'glass');
  const st=xC(S.steel),br=xC(XS.bronze),m=at(c,0,dp/2+.04),f=at(c,0,dp+.04);
  vB('xsShellB',m[0],y-.18,m[1],w+.24,.18,dp+.12,c.ry,xC(S.a));
  for(const s of[-1,1]){const p=at(c,s*(w/2-.24),0);xnBracket(p[0],y-.18,p[1],c.ry,dp,.82,.2,st,'xArm');}
  vB('xsGlassB',f[0],y,f[1],w,h,.05,c.ry);
  for(const s of[-1,1]){const q=at(c,s*w/2,dp/2+.04);vB('xsGlassB',q[0],y,q[1],.05,h,dp,c.ry);}
  for(const u0 of[-w/2,-w/6,w/6,w/2]){const p=at(c,u0,dp+.04);vPst('xsBronzeC',p[0],y,p[1],.045,h,br);}
  vB('xsBronzeB',f[0],y+h*.68,f[1],w,.05,.08,c.ry,br);
  vB('xsShellB',m[0],y+h,m[1],w+.34,.18,dp+.26,c.ry,xC(S.b));
  xnXSFinial(f[0],y+h+.18,f[1],.65,br);
 };
 XSMOD_DRAW.cable_balcony=c=>{
  const S=c.sc,w=Math.min(2.3,c.bw*.84),dp=1.02,st=xC(S.steel);
  vnDoor(c.x,c.y+.05,c.z,c.ry,.96,2.05,'xPaint',xC(S.frame[0]),c.col.dark,false);
  const m=at(c,0,dp/2+.04);
  vB('xsShellB',m[0],c.y-.14,m[1],w,.16,dp+.08,c.ry,xC(S.a));
  for(const s of[-1,1]){const p=at(c,s*(w/2-.22),0);xnBracket(p[0],c.y-.14,p[1],c.ry,dp,.78,.18,st,'xArm');}
  const p0=at(c,-w/2+.06,.08),p1=at(c,-w/2+.06,dp),p2=at(c,w/2-.06,dp),p3=at(c,w/2-.06,.08);
  xnXSRail(p0,p1,c.y+.02,{S});xnXSRail(p1,p2,c.y+.02,{S});xnXSRail(p2,p3,c.y+.02,{S});
 };

 /* ---------------------------------------------------------------- roof tops & awnings */
 XSMOD_DRAW.top_none=()=>{};
 XSMOD_DRAW.rain_dish=c=>{
  kput('xsDomeW',[c.x,c.y+.72,c.z],qEuler(Math.PI+.48,.5,0),[1.05,.28,1.05],xsFound(31,c.x*10,c.z*10));
  vPst('xsBronzeC',c.x,c.y-.05,c.z,.06,.82,xC(XS.bronze));
 };
 XSMOD_DRAW.glint_turret=c=>{
  xnXSGlint(c.x,c.y,c.z,1.15,2.45,{});
 };
 XSMOD_DRAW.lattice_mast=c=>{
  const yb=c.deck!=null?Math.min(c.deck,c.y-.04):c.y-.04;   // its feet on a poor roof's earth deck, not level with the rim over it (.23 m in the air until 2026-12-12)
  xnXSLattice(c.x,yb,c.z,.68,.24,2.85+(c.y-.04-yb),xC(c.sc.steel));
  vBall('xsBall',c.x,c.y+2.92,c.z,.15,xC(XS.bronze));
 };
 XSMOD_DRAW.glass_lantern=c=>{
  xnXSLantern(c.x,c.y,c.z,Math.min(1.45,c.spanR||1.15),1.55,{dome:'glass',lit:c.H.style.lit});
 };
 XSMOD_DRAW.verd_lantern=c=>{
  xnXSLantern(c.x,c.y,c.z,Math.min(1.4,c.spanR||1.1),1.5,{dome:'verd',lit:c.H.style.lit});
 };
 XSMOD_DRAW.girder_pavilion=c=>{
  xnXSPavilion(c.x,c.y,c.z,Math.min(1.75,c.spanR||1.45),2.25,c.sc,c.H.style.lit);
 };
 XSMOD_DRAW.wheel_crest=c=>{
  xnXSWheel(c.x,c.y+.85,c.z,c.ry||0,.58,xC(XS.bronze));
 };

 XSMOD_DRAW.awn_none=()=>{};
 XSMOD_DRAW.ordered_tarp=c=>{
  const pw=2.6,pd=1.35,tc=xC(XS_TARPS[c.H.style.tarpIdx%XS_TARPS.length]);
  const m=at(c,0,pd/2+.08);
  vnAwning(m[0],c.y+2.35,c.z,c.ry,pw,pd,tc);
  for(const s of[-1,1]){const q=at(c,s*(pw/2-.12),pd+.06);vPst('vPost',q[0],0,q[1],.055,c.y+2.05,c.col.tim);}
 };
 XSMOD_DRAW.panel_hood=c=>{
  const S=c.sc,pw=Math.min(2.4,c.bw*.92),pd=.95,m=at(c,0,pd/2+.06);
  vB('xsShellB',m[0],c.y+2.42,m[1],pw,.14,pd,c.ry,xC(S.b));
  vB('xsBronzeB',m[0],c.y+2.56,m[1],pw+.06,.05,pd+.06,c.ry,xC(XS.bronze));
  for(const s of[-1,1]){const p=at(c,s*(pw/2-.18),0);xnBracket(p[0],c.y+2.42,p[1],c.ry,pd*.85,.58,.16,xC(S.steel),'xArm');}
 };
 XSMOD_DRAW.bulb_strand=c=>{
  const a0=at(c,-c.bw*.46,.52),b0=at(c,c.bw*.46,.52),yy=c.y+2.52;
  beam('xsCable',[a0[0],yy,a0[1]],[b0[0],yy,b0[1]],.012,.012,xC(XS.cable));
  for(const t of[.25,.5,.75]){
   const px=a0[0]+(b0[0]-a0[0])*t,pz=a0[1]+(b0[1]-a0[1])*t;
   kput('xsBulbB',[px,yy-.22,pz],qEuler(Math.PI,0,0),[.12,.26,.12],xC(XS.bronze));
   if(c.H.style.lit)vBall('vBulb',px,yy-.28,pz,.065);
  }
 };
})();
if(typeof module!=='undefined')module.exports={XSMOD_DRAW,xsTankBody,xsTankSegments};
