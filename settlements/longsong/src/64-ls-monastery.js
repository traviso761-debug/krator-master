// ================================================================= LONGSONG — the monastery, drawn from the plan's records
// [draw] Every building in LS.BUILDINGS is first a core/tags record (class building, culture order, its types), then
// drawn by its kind with the kit (62-ls-arch.js). Nothing here decides where a thing goes: the plan (40) does.
// The order: the records; the outer wall and its gate; the ward's terraces and rows; the Great Stair and the White
// Palace's base; the White Palace round the Debate Court; the Assembly drum; the Red Palace and its roof; the Eastern
// Watch; the Closed Ward; the hermits' cells; the chortens, the prayer-wheel rows, the lamps, the flags.
const gY=(x,z)=>terrainH(x,z);
const minG=(x,z,w,d)=>{let m=1e9;for(const a of [-.5,0,.5])for(const b of [-.5,0,.5])m=Math.min(m,gY(x+a*w,z+b*d));return m;};
const WELL_Y={};   // a court's paving height, for its well (LS.WELLS)
const BREC={};   // id -> the building's registered volume
LS.BUILDINGS.forEach(B=>{const y=LS.baseY(B),r=B.r!=null?B.r:Math.hypot(B.w,B.d)/2,yg=Math.min(y,minG(B.x,B.z,B.w||2*B.r,B.d||2*B.r));
 const top=LS.topY(B)+(B.cone||0)+(B.kind==='louvre'?20:B.kind==='roofhall'?8:B.kind==='drum'?9:B.kind==='archive'?7:B.kind==='school'?5:3);
 const tags={culture:'order',types:B.types.slice()};if(B.wealth)tags.wealth=B.wealth;
 const rec={name:B.name,cls:'building',kind:B.kind,key:'longsong_'+B.id,x:B.x,z:B.z,y:yg,r,h:top-yg,tags,note:B.note||(B.sheet?'the blueprint\'s sheet '+B.sheet:null)};
 if(B.contain)rec.note=(rec.note?rec.note+' · ':'')+'containment: '+B.contain;
 REGISTER(rec);BREC[B.id]=rec;});

// ---------------------------------------------------------------- the outer wall, its towers and gates
(function(){const W=LS.WALL,G=LS.GROUNDS,h=W.h,t=W.t,gaps=[],waterGates=[];
 /* the Great Gate's gap is its pylons' (they stand 15.7 to 16.1 m out; the gate's own width is the arch's): the wall ends in
    each pylon's outer face (2026-12-07, the as-built run: at the arch's 14 m the wall ran on through both pylons, a 3 m
    slab of lime render across the guard room and the stair) */
 W.gates.forEach(g=>{if(g.side==='n'){const hw=g.id==='gate-great'?15.3:g.w/2;gaps.push(['n',g.x-hw,g.x+hw]);}if(g.side==='s')gaps.push(['s',g.x-g.w/2,g.x+g.w/2]);
  if(g.side==='w')gaps.push(['w',g.z-g.w/2,g.z+g.w/2]);if(g.side==='e')gaps.push(['e',g.z-g.w/2,g.z+g.w/2]);});
 // Real open dressed-granite water-gate portals where the leat and tail race pass through the north outer wall (no black void boxes!)
 if(typeof CANAL!=='undefined'){
  for(const [P,cw,nm] of [[CANAL.leat,CANAL.w,'leat'],[CANAL.tail,CANAL.wt,'tail']]){
   for(let i=1;i<P.length;i++){const a=P[i-1],b=P[i];
    if((a[1]-G.z0)*(b[1]-G.z0)<0){
     const f=(G.z0-a[1])/(b[1]-a[1]),cx=lerp(a[0],b[0],f),yw=lerp(a[3],b[3],f),spanW=cw+1.72;
     gaps.push(['n',cx-spanW/2,cx+spanW/2]);
     waterGates.push({cx,yw,cw,spanW,nm});
    }
   }
  }
 }
 // Continuous shared-vertex battered prism along a gap-free wall span (battered across thickness only — zero 6 m longitudinal V-gaps!)
 const prismSpan=(x0,z0,x1,z1)=>{
  const L=Math.hypot(x1-x0,z1-z0);if(L<.2)return;
  const n=Math.max(1,Math.ceil(L/5)),tx=(x1-x0)/L,tz=(z1-z0)/L,nx=-tz,nz=tx;
  const hwP0=t/2+.4,hwP1=t/2+.2,hwW0=t/2,hwW1=t/2-.35,hwC=t/2-.28;
  const st=[];
  for(let i=0;i<=n;i++){
   const u=i/n,x=lerp(x0,x1,u),z=lerp(z0,z1,u);
   const g0=Math.min(gY(x,z),gY(x+nx*hwP0,z+nz*hwP0),gY(x-nx*hwP0,z-nz*hwP0));
   const g1=Math.max(gY(x,z),g0);
   st.push({x,z,yP0:g0-1.6,yP1:g0+1.1,yW1:g1+h,yC1:g1+h+1});
  }
  const P=(s,hw,yy)=>[s.x+nx*hw,yy,s.z+nz*hw];
  for(let i=0;i<n;i++){
   const a=st[i],b=st[i+1];
   // Granite plinth (both sides + top shoulder)
   for(const sd of [-1,1]){const nOut=[nx*sd,0,nz*sd];
    ARCH.face('ashlar',P(a,sd*hwP0,a.yP0),P(b,sd*hwP0,b.yP0),P(b,sd*hwP1,b.yP1),P(a,sd*hwP1,a.yP1),nOut,LSP.granite);
    ARCH.face('ashlar',P(a,sd*hwP1,a.yP1),P(b,sd*hwP1,b.yP1),P(b,sd*hwW0,b.yP1),P(a,sd*hwW0,a.yP1),[0,1,0],LSP.granite2);
    // Battered whitewashed stone wall
    ARCH.face('wall',P(a,sd*hwW0,a.yP1),P(b,sd*hwW0,b.yP1),P(b,sd*hwW1,b.yW1),P(a,sd*hwW1,a.yW1),nOut,LSP.white);
    // Maroon parapet coping + underside overhang soffit
    ARCH.face('wall',P(a,sd*hwC,a.yW1),P(b,sd*hwC,b.yW1),P(b,sd*hwC,b.yC1),P(a,sd*hwC,a.yC1),nOut,LSP.order);
    ARCH.face('wall',P(a,sd*hwW1,a.yW1),P(b,sd*hwW1,b.yW1),P(b,sd*hwC,b.yW1),P(a,sd*hwC,a.yW1),[0,-1,0],LSP.order);}
   ARCH.face('wall',P(a,-hwC,a.yC1),P(b,-hwC,b.yC1),P(b,hwC,b.yC1),P(a,hwC,a.yC1),[0,1,0],LSP.roof);
  }
  // Cap the two span ends cleanly (at gate jambs or tower junctions)
  for(const [s,dir] of [[st[0],-1],[st[n],1]]){const nEnd=[tx*dir,0,tz*dir];
   ARCH.face('ashlar',P(s,-hwP0,s.yP0),P(s,hwP0,s.yP0),P(s,hwP1,s.yP1),P(s,-hwP1,s.yP1),nEnd,LSP.granite);
   ARCH.face('wall',P(s,-hwW0,s.yP1),P(s,hwW0,s.yP1),P(s,hwW1,s.yW1),P(s,-hwW1,s.yW1),nEnd,LSP.white);
   ARCH.face('wall',P(s,-hwC,s.yW1),P(s,hwC,s.yW1),P(s,hwC,s.yC1),P(s,-hwC,s.yC1),nEnd,LSP.order);}
 };
 const run=(side,x0,z0,x1,z1)=>{
  const horiz=side==='n'||side==='s',a0=horiz?x0:z0,a1=horiz?x1:z1,lo=Math.min(a0,a1),hi=Math.max(a0,a1),sgn=a1>=a0?1:-1;
  const gs=gaps.filter(q=>q[0]===side&&q[2]>lo&&q[1]<hi).map(q=>[Math.max(lo,q[1]),Math.min(hi,q[2])]).sort((p,q)=>sgn>0?p[0]-q[0]:q[1]-p[1]);
  const ptAt=v=>{const u=(v-a0)/(a1-a0);return [lerp(x0,x1,u),lerp(z0,z1,u)];};
  let cur=a0;
  for(const g of gs){
   const gStart=sgn>0?g[0]:g[1],gEnd=sgn>0?g[1]:g[0];
   if(Math.abs(gStart-cur)>.15){const pA=ptAt(cur),pB=ptAt(gStart);prismSpan(pA[0],pA[1],pB[0],pB[1]);}
   cur=gEnd;
  }
  if(Math.abs(a1-cur)>.15){const pA=ptAt(cur),pB=ptAt(a1);prismSpan(pA[0],pA[1],pB[0],pB[1]);}
 };
 run('n',G.x0,G.z0,G.x1,G.z0);run('e',G.x1,G.z0,G.x1,G.z1);run('s',G.x1,G.z1,G.x0,G.z1);run('w',G.x0,G.z1,G.x0,G.z0);
 // Frame each canal water-gate portal through the north wall: dressed granite jambs, lintel/arch soffit, wrought-bronze grille, and continuous battered wall above!
 waterGates.forEach(wg=>{
  const {cx,yw,cw,spanW}=wg,openW=cw+.08,jambW=(spanW-openW)/2,yBed=yw-.66,yLint=yw+1.16,dp=t+.76;
  const gSide=Math.max(gY(cx-spanW/2-.3,G.z0),gY(cx+spanW/2+.3,G.z0),yw+.42),yW1=gSide+h,yC1=yW1+1;
  for(const sd of [-1,1]){
   ARCH.box('ashlar',cx+sd*(openW/2+jambW/2),yBed-.6,G.z0,jambW+.08,yLint-(yBed-.6),dp,{col:LSP.granite,top:false});
   // Curved stone corbel haunches under the water-gate lintel
   ARCH.box('ashlar',cx+sd*(openW/2-.16),yLint-.28,G.z0,.36,.28,dp-.08,{col:LSP.granite2,bottom:true});
  }
  ARCH.box('ashlar',cx,yLint,G.z0,spanW+.14,.52,dp,{col:LSP.granite2,bottom:true,botCol:LSP.granite});
  // Wrought-bronze security portcullis grille (open bars so canal water & daylight pass cleanly right through!)
  const nb=Math.max(5,Math.round(openW/.34));
  for(const zGr of [G.z0-t*.34,G.z0+t*.34]){
   for(let b=1;b<nb;b++){const bx=cx-openW/2+b*openW/nb;
    ARCH.box('bronze',bx,yBed+.05,zGr,.055,yLint-(yBed+.05),.055,{col:0x52402c});}
   ARCH.box('bronze',cx,yw+.68,zGr,openW+.1,.06,.065,{col:0x52402c,bottom:true});
  }
  // Battered whitewashed wall & maroon coping bridging seamlessly over the granite water-gate lintel
  const yOver=yLint+.52,hwW0=t/2-.06,hwW1=t/2-.35,hwC=t/2-.28,xa=cx-spanW/2-.04,xb=cx+spanW/2+.04;
  for(const sd of [-1,1]){const nOut=[0,0,-sd];
   ARCH.face('wall',[xa,yOver,G.z0-sd*hwW0],[xb,yOver,G.z0-sd*hwW0],[xb,yW1,G.z0-sd*hwW1],[xa,yW1,G.z0-sd*hwW1],nOut,LSP.white);
   ARCH.face('wall',[xa,yW1,G.z0-sd*hwC],[xb,yW1,G.z0-sd*hwC],[xb,yC1,G.z0-sd*hwC],[xa,yC1,G.z0-sd*hwC],nOut,LSP.order);
   ARCH.face('wall',[xa,yW1,G.z0-sd*hwW1],[xb,yW1,G.z0-sd*hwW1],[xb,yW1,G.z0-sd*hwC],[xa,yW1,G.z0-sd*hwC],[0,-1,0],LSP.order);}
  ARCH.face('wall',[xa,yC1,G.z0-hwC],[xb,yC1,G.z0-hwC],[xb,yC1,G.z0+hwC],[xa,yC1,G.z0+hwC],[0,1,0],LSP.roof);
 });
 // The 6 wardens' corner/wall towers (ROOMS.md 2.2: "wardens' posts"): walkable inward courtyard doorways, 2-storey floors, stairs & guard furnishings!
 W.towers.forEach(([x,z],i)=>{
  const isCorner=Math.abs(z)>10,tw=isCorner?12:10,td=isCorner?12:10;
  const g=minG(x,z,tw,td),y0=g+1,top=Math.max(gY(x,z),g)+h+6,st=(top-y0)/2;
  const exDoors={n:[],s:[],e:[],w:[]};
  let dx=x,dz=z,dnx=0,dnz=0;
  if(isCorner){
   const sx=Math.sign(x),sz=Math.sign(z),doorX=x-sx*3.8;
   if(sz<0){const u=doorX-(x-tw/2);exDoors.s.push({u0:u-.75,u1:u+.75,v0:y0-.04,v1:y0+2.55,ry:y0,depth:.95});dx=doorX;dz=z+td/2+.05;dnz=1;}
   else{const u=(x+tw/2)-doorX;exDoors.n.push({u0:u-.75,u1:u+.75,v0:y0-.04,v1:y0+2.55,ry:y0,depth:.95});dx=doorX;dz=z-td/2-.05;dnz=-1;}
  }else{
   const sx=Math.sign(x);
   if(sx<0){exDoors.e.push({u0:td/2-.75,u1:td/2+.75,v0:y0-.04,v1:y0+2.55,ry:y0,depth:.95});dx=x+tw/2+.05;dnx=1;}
   else{exDoors.w.push({u0:td/2-.75,u1:td/2+.75,v0:y0-.04,v1:y0+2.55,ry:y0,depth:.95});dx=x-tw/2-.05;dnx=-1;}
  }
  lsBlock(x,z,tw,td,g,y0,2,st,{batter:.6,winSides:'nesw',win:{spacing:4.6,from:0},extraDoors:exDoors});
  lsDoor(dx,y0,dz,dnx,dnz,1.5,2.55,{curtain:LSP.saffron});
  // Interior paved threshold step + ground floor, upper timber watch deck (with stair opening), wooden stair flight, staves rack, watch table & lantern
  const gOut=gY(dx+dnx*1.4,dz+dnz*1.4),nSteps=Math.max(1,Math.ceil(Math.max(.1,y0-gOut)/.22));
  for(let s=0;s<nSteps;s++){const f=(s+.5)/nSteps;
   ARCH.box('ashlar',dx+dnx*(1.4*(1-f)),gOut-.25,dz+dnz*(1.4*(1-f)),dnx?1.5/nSteps+.08:2.2,(s+1)*(y0-gOut)/nSteps+.25,dnz?1.5/nSteps+.08:2.2,{col:LSP.granite2});}
  const iw=tw-1.7,id2=td-1.7;
  ARCH.box('paving',x,y0-.2,z,iw,.22,id2,{col:LSP.granite});
  ARCH.box('wall',x,y0,z,iw-.04,2*st-.12,id2-.04,{col:0xebe4d6,inside:true,top:true,topCol:LSP.woodDark,
   faceHoles:{n:exDoors.n.map(q=>({u0:q.u0-.85,u1:q.u1-.85,v0:q.v0,v1:q.v1})),s:exDoors.s.map(q=>({u0:q.u0-.85,u1:q.u1-.85,v0:q.v0,v1:q.v1})),
    e:exDoors.e.map(q=>({u0:q.u0-.85,u1:q.u1-.85,v0:q.v0,v1:q.v1})),w:exDoors.w.map(q=>({u0:q.u0-.85,u1:q.u1-.85,v0:q.v0,v1:q.v1}))}});
  // Upper watch floor leaving 1.5 m stair slot along outer wall
  const stSign=x<0?-1:1;
  ARCH.box('wood',x-stSign*.8,y0+st-.22,z,iw-1.7,.22,id2,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
  for(let k=0;k<16;k++)ARCH.box('wood',x+stSign*(iw/2-.72),y0,z-id2/2+.8+k*(id2-1.8)/16,1.25,(k+1)*st/16,(id2-1.8)/16+.03,{col:LSP.wood});
  // Wardens' post table, bench, weapon/stave rack & warm lantern
  ARCH.box('wood',x-stSign*1.2,y0,z,1.8,.76,.95,{col:LSP.woodDark});
  ARCH.box('wood',x-stSign*1.2,y0,z+1.05,1.5,.46,.42,{col:LSP.wood});
  ARCH.cyl('glow',x-stSign*1.2,y0+.77,z,.11,.11,.24,{seg:8,col:0xffe8b0});
  for(let s=0;s<5;s++)ARCH.cyl('wood',x-stSign*(iw/2-.38),y0+.05,z-1.2+s*.6,.035,.03,2.1,{seg:5,col:LSP.wood});
  ARCH.box('wood',x-stSign*1.1,y0+st,z,1.6,.76,.9,{col:LSP.woodDark});
  ARCH.cyl('glow',x-stSign*1.1,y0+st+.77,z,.11,.11,.24,{seg:8,col:0xffe8b0});
  REGISTER({name:'A corner tower of the outer wall (wardens\' post)',cls:'building',kind:'tower',key:'longsong_tower_'+i,x,z,y:g,r:7.5,h:top-g+3,tags:{culture:'order',types:['military','infrastructure']}});});
 REGISTER({name:'The outer wall (7 m of whitewashed stone on a granite plinth)',cls:'building',kind:'wall',key:'longsong_wall',x:0,z:0,y:-14,r:290,h:70,tags:{culture:'order',types:['infrastructure','military']}});
 // the posterns: walkable stone-lintelled gateways through the wall on the west, east and south sides
 W.gates.filter(g=>g.side!=='n').forEach(g=>{const x=g.side==='w'?G.x0:g.side==='e'?G.x1:g.x,z=g.side==='s'?G.z1:g.z,nx=g.side==='w'?-1:g.side==='e'?1:0,nz=g.side==='s'?1:0;
  const gy=Math.max(gY(x+nx*2.5,z+nz*2.5),gY(x-nx*2.5,z-nz*2.5)),ryP=Math.atan2(nx,nz),dh=3.4;
  ARCH.box('paving',x,gy-.35,z,nx?t+1.4:g.w+.4,.38,nz?t+1.4:g.w+.4,{col:LSP.granite});
  ARCH.box('wall',x,gy+dh,z,nx?t-.4:g.w+.4,h-dh,nz?t-.4:g.w+.4,{col:LSP.white,bottom:true,botCol:LSP.granite2});
  ARCH.box('wall',x,gy+h,z,nx?t-.56:g.w+.4,1,nz?t-.56:g.w+.4,{col:LSP.order,topCol:LSP.roof,bottom:true,botCol:LSP.order});
  lsDoor(x+nx*(t/2+.05),gy,z+nz*(t/2+.05),nx,nz,g.w-.6,dh,{curtain:LSP.saffron,ry:ryP});});})();

// ---------------------------------------------------------------- the Great Gate: the parabolic arch between two pylons
(function(){const B=LS.building('gatehouse'),y=LS.baseY(B),z=B.z,span=12,H=16,th=B.d,yg=minG(0,z,B.w,th)-.5;
 // the pylons: battered granite & carved glyph towers banded in the Order's blue, with walkable south court portals & upper bridge doorway
 for(const s of [-1,1]){const px=s*(span/2+5.2),Hp=y-yg+30,wAt=k=>9.6-2*1.4*(y-yg+k)/Hp,dAt=k=>th+2-2*1.4*(y-yg+k)/Hp;
  const w0=9.8,w2=wAt(2),sDoorAsh=[{u0:w0/2-.9,u1:w0/2+.9,v0:y-.05,v1:y+2.6}],sDoorGly=[{u0:w2/2-.85,u1:w2/2+.85,v0:y+2,v1:y+2.85}];
  /* the gatehouse hall runs into both pylons (its block is 20 m wide, the arch 12): each pylon's face toward the arch is
     open where the hall passes through it (2026-12-07, the as-built run: 404 m2 of glyph panels stood across the hall,
     2 m from each end, the west one with no doorway) */
  const hallGly=[{u0:dAt(2)/2-th/2+.45,u1:dAt(2)/2+th/2-.45,v0:y+H+3.22,v1:y+H+3.2+4.4}];
  ARCH.box('ashlar',px,yg,z,w0,y-yg+2.2,th+2.2,{col:LSP.granite,batter:.2,top:false,faceHoles:{s:sDoorAsh}});
  /* no bottom cap (2026-12-07: it was a ceiling of glyph panels 2 m over the guard room's floor, 2.45 m under its own) */
  ARCH.box('glyph',px,y+2,z,w2,28,dAt(2),{col:0xffffff,batter:1.4*(28/Hp),topCol:0xe0d4cc,bottom:false,faceHoles:s>0?{s:sDoorGly,w:hallGly}:{s:sDoorGly,e:hallGly}});
  lsDoorReveal(px-w0/2,z+(th+2.2)/2,px+w0/2,z+(th+2.2)/2,0,1,{u0:w0/2-.85,u1:w0/2+.85,v0:y,v1:y+2.65,ry:y,depth:1.9},'ashlar',LSP.granite);
  lsDoor(px,y,z+(th+2.2)/2+.04,0,1,1.7,2.65,{curtain:LSP.saffron});
  for(const k of [9,17,27])ARCH.bandBox('mosaic',px,y+k,z,wAt(k)+.3,.7,dAt(k)+.3,{});
  ARCH.cyl('gilt',px,y+30,z,.5,.1,2.6,{seg:8,col:LSP.gold});}
 // the arch: the voussoir ring on both faces and its soffit, the spandrels filled to the gatehouse floor
 const N=22,yT=y+H+3.2,par=(u,R)=>[u*R*span/2,y+H*R*(1-u*u)];
 for(const zf of [z-th/2,z+th/2]){const sgn=zf<z?-1:1;
  for(let i=0;i<N;i++){const u0=-1+2*i/N,u1=-1+2*(i+1)/N,a0=par(u0,1),a1=par(u1,1),b0=[a0[0]*1.18,y+(a0[1]-y)*1.13+.6],b1=[a1[0]*1.18,y+(a1[1]-y)*1.13+.6];
   const P=(q)=>[q[0],q[1],zf+sgn*.05];
   if(sgn<0){ARCH.quad('ashlar',P(a0),P(a1),P(b1),P(b0),LSP.granite2);ARCH.quad('wall',P(b0),P(b1),P([b1[0],yT]),P([b0[0],yT]),LSP.white);}
   else{ARCH.quad('ashlar',P(a1),P(a0),P(b0),P(b1),LSP.granite2);ARCH.quad('wall',P(b1),P(b0),P([b0[0],yT]),P([b1[0],yT]),LSP.white);}
   ARCH.quad('ashlar',[a1[0],a1[1],z-th/2],[a0[0],a0[1],z-th/2],[a0[0],a0[1],z+th/2],[a1[0],a1[1],z+th/2],LSP.granite);}}
 // Paved level carriageway right through the Great Gate archway into the Chapterhouse Court
 ARCH.box('paving',0,y-.45,z,span+.8,.47,th+3.6,{col:LSP.granite,topCol:LSP.granite2});
 // the gatehouse over it: white, the red band, the Order's sigil over the arch, the windows (and underside floor soffit over arch spandrels)
 const yH=lsBlock(0,z,span+8,th,yT,yT,1,4.8,{rich:true,roundels:true,blueCourse:true,win:{spacing:4.6},winSides:'ns'});
 ARCH.face('wood',[-(span+8)/2,yT-.02,z-th/2],[(span+8)/2,yT-.02,z-th/2],[(span+8)/2,yT-.02,z+th/2],[-(span+8)/2,yT-.02,z+th/2],[0,-1,0],LSP.woodDark);
 lsGiltRoof(0,yH,z,12,9,3.6);
 lsDecal(SIGNS.SIGIL,0,y+H+1.6,z-th/2-.12,3.2,3.2,0,-1,{label:"The Order's sigil (the wheel round the hourglass) over the Great Gate"});
 // the leaves, swung open clear of the carriageway
 for(const s of [-1,1])ARCH.box('wood',s*(span/2-1.15),y,z+th/2-.5,.35,H*.62,4.2,{col:LSP.wood,ry:s*.28});
 // the bridge before it: a granite causeway on three arches over the stream, with smooth approach ramp on the north bank
 const Bd=BRIDGE,dz0=Bd.z-Bd.L/2,dz1=Bd.z+Bd.L/2,yd=Bd.deck,bw=LS.BRIDGE.w;
 ARCH.box('ashlar',0,yd-1.2,Bd.z,bw,1.2,Bd.L,{col:LSP.granite,bottom:true,botCol:LSP.granite2});
 for(const s of [-1,1])ARCH.box('ashlar',s*(bw/2-.3),yd,Bd.z,.6,1.1,Bd.L,{col:LSP.granite2});
 for(let k=-1;k<=1;k++)ARCH.box('ashlar',0,Bd.water-4,Bd.z+k*Bd.L*.3,bw-.4,yd-1.2-(Bd.water-4),3,{col:LSP.granite2,batter:.3});
 // North bank approach ramp up onto bridge deck
 {const zn0=dz0-14,yn0=gY(0,zn0);
  ARCH.face('paving',[-bw/2,yn0,zn0],[bw/2,yn0,zn0],[bw/2,yd,dz0],[-bw/2,yd,dz0],[0,1,0],LSP.granite2);
  for(const s of [-1,1])ARCH.face('ashlar',[s*bw/2,yn0-2,zn0],[s*bw/2,yd-2,dz0],[s*bw/2,yd,dz0],[s*bw/2,yn0,zn0],[s,0,0],LSP.granite);}
 REGISTER({name:LS.BRIDGE.name,cls:'infrastructure',kind:'bridge',key:'longsong_bridge',x:0,z:Bd.z,y:Bd.water-4,r:Bd.L/2+2,h:yd-Bd.water+7,tags:{culture:'order',types:['infrastructure']}});
 // Smooth continuous sloped granite causeway from the bridge south end (dz1, yd) straight into the Great Gate threshold (z - th/2, y)
 {const za=dz1,zb=z-th/2,ya=yd,yb=y,cw=(bw+2)/2,n=12;
  for(let i=0;i<n;i++){const t0=i/n,t1=(i+1)/n,zz0=lerp(za,zb,t0),zz1=lerp(za,zb,t1),y0=lerp(ya,yb,t0),y1=lerp(ya,yb,t1),gmin=Math.min(gY(0,zz0),gY(0,zz1),y0,y1)-2;
   ARCH.face('paving',[-cw,y0+.02,zz0],[cw,y0+.02,zz0],[cw,y1+.02,zz1],[-cw,y1+.02,zz1],[0,1,0],LSP.granite2);
   for(const s of [-1,1]){
    ARCH.face('ashlar',[s*cw,gmin,zz0],[s*cw,gmin,zz1],[s*cw,y1+.45,zz1],[s*cw,y0+.45,zz0],[s,0,0],LSP.granite);
    ARCH.face('ashlar',[s*(cw-.45),y0,zz0],[s*(cw-.45),y1,zz1],[s*(cw-.45),y1+.45,zz1],[s*(cw-.45),y0+.45,zz0],[-s,0,0],LSP.granite2);
    ARCH.face('ashlar',[s*(cw-.45),y0+.45,zz0],[s*cw,y0+.45,zz0],[s*cw,y1+.45,zz1],[s*(cw-.45),y1+.45,zz1],[0,1,0],LSP.granite2);}}}})();

// ---------------------------------------------------------------- the ward: the terraces' retaining walls, the avenue, the rows
(function(){const W=LS.WARD;
 W.terraces.forEach((T,i)=>{if(i===W.terraces.length-1)return;const nx=W.terraces[i+1],z=T.z1,hi=nx.y,lo=T.y;
  /* the retaining wall stops at a building that stands over the step (2026-12-07, the as-built run: the wall ran through
     the ward houses' ground-floor rooms, a granite face half a metre over their floors) */
  const over=LS.BUILDINGS.filter(B=>B.base==='ward'&&B.z-B.d/2<z+.2&&B.z+B.d/2>z-1).map(B=>[B.x-B.w/2-.3,B.x+B.w/2+.3]).sort((p,q)=>p[0]-q[0]);
  for(const [xa,xb] of [[W.x0,LS.AVENUE.x0-4],[LS.AVENUE.x1+4,W.x1]]){let x0=xa;const seg=[];
   for(const [b0,b1] of over){if(b1<=x0||b0>=xb)continue;if(b0>x0)seg.push([x0,b0]);x0=Math.max(x0,b1);}
   if(x0<xb)seg.push([x0,xb]);
   for(const [s0,s1] of seg)if(s1-s0>.4)ARCH.box('ashlar',(s0+s1)/2,lo-.5,z-.4,s1-s0,hi-lo+1.1,.8,{col:LSP.granite});}
  // Broad walkable processional steps between the terraces (18 gentle 0.47 m treads x 0.167 m risers across 8.4 m run)
  const sw=LS.AVENUE.x1-LS.AVENUE.x0+8,runS=8.4,n=18;
  for(let k=0;k<n;k++)ARCH.box('ashlar',0,lo-.2,z-runS/2+(k+.5)*runS/n,sw,(k+1)*(hi-lo)/n+.2,runS/n+.03,{col:LSP.granite2});
  for(const s of [-1,1])ARCH.slab('ashlar',s*(sw/2+.25)-.25,s*(sw/2+.25)+.25,z-runS/2,z+runS/2,lo+.55,hi+.55,lo-.2,lo-.2,LSP.granite);});
 // the rows: Tibetan houses and courtyard buildings; their doors face the avenue
 LS.BUILDINGS.filter(B=>B.base==='ward'&&(B.kind==='house'||B.kind==='court')).forEach(B=>{const y=LS.baseY(B),yg=minG(B.x,B.z,B.w,B.d),nx=B.x<0?1:-1;
  const rich=B.wealth==='rich'||B.id==='printing-house';
  if(B.kind==='house'){lsBlock(B.x,B.z,B.w,B.d,yg,y,B.floors,B.storey,{rich,roundels:rich});
   lsDoor(B.x+nx*(B.w/2+.05),y,B.z,nx,0,1.8,2.9,{curtain:LSP.saffron});}
  else{const dp=Math.min(10,B.d*.3),R=[[B.x,B.z-B.d/2+dp/2,B.w,dp],[B.x,B.z+B.d/2-dp/2,B.w,dp],[B.x-B.w/2+dp/2,B.z,dp,B.d-2*dp],[B.x+B.w/2-dp/2,B.z,dp,B.d-2*dp]];
   R.forEach(([x,z,w,d],k)=>lsBlock(x,z,w,d,yg,y,B.floors,B.storey,{rich,roundels:rich,win:{spacing:4.6}}));
   // the court: paved, a gallery round it on lacquered posts (the deck 1.6 m deep at each upper storey, its rail, the
   // eaves over the top one; 40c records the decks as the galleries the upper rooms open on), a stair from its
   // north-west corner down the west side, a chorten or a well in the middle
   ARCH.box('paving',B.x,y-.4,B.z,B.w-2*dp,.52,B.d-2*dp,{col:LSP.granite,sides:''});
   const GD=1.6,ix=B.w/2-dp-GD,iz=B.d/2-dp-GD,S=B.storey,H=B.floors*S,cx0=B.x-B.w/2+dp,cz0=B.z-B.d/2+dp;
   for(let a=-ix;a<=ix+.01;a+=3.2)for(const s of [-1,1])ARCH.cyl('wood',B.x+a,y,B.z+s*iz,.18,.16,H,{seg:6,col:LSP.wood});
   for(let a=-iz+3.2;a<=iz-3.19;a+=3.2)for(const s of [-1,1])ARCH.cyl('wood',B.x+s*ix,y,B.z+a,.18,.16,H,{seg:6,col:LSP.wood});
   for(let k=1;k<=B.floors;k++){const yk=y+k*S,top=k===B.floors,th=top?.3:.22;
    ARCH.box('wood',B.x,yk-th,B.z-iz-GD/2,2*ix+2*GD,th,GD,{col:LSP.woodDark});ARCH.box('wood',B.x,yk-th,B.z+iz+GD/2,2*ix+2*GD,th,GD,{col:LSP.woodDark});
    ARCH.box('wood',B.x-ix-GD/2,yk-th,B.z,GD,th,2*iz,{col:LSP.woodDark});ARCH.box('wood',B.x+ix+GD/2,yk-th,B.z,GD,th,2*iz,{col:LSP.woodDark});
    if(top)continue;
    // the rail along the deck's inner edge (a gap at the stair's head)
    ARCH.box('wood',B.x+.6,yk+.92,B.z-iz,2*ix-1.2,.08,.08,{col:LSP.wood});ARCH.box('wood',B.x,yk+.92,B.z+iz,2*ix,.08,.08,{col:LSP.wood});
    ARCH.box('wood',B.x-ix,yk+.92,B.z,.08,.08,2*iz,{col:LSP.wood});ARCH.box('wood',B.x+ix,yk+.92,B.z,.08,.08,2*iz,{col:LSP.wood});
    // the stair: down the west side from the north-west corner, a step every ~20 cm, on a solid stringer
    const run=S/.62,n=Math.ceil(S/.2),y0=yk-S;
    for(let i=0;i<n;i++)ARCH.box('wood',cx0+GD+.6,y0,cz0+GD+(i+.5)*run/n,1,S*(n-i)/n,run/n+.01,{col:LSP.wood});}
   if(LS.WELLS.some(W=>W.court===B.id))WELL_Y[B.id]=y+.12;else lsChorten(B.x,y,B.z,.35);   // a well (drawn below) or a chorten
   lsDoor(B.x+nx*(B.w/2+.05),y,B.z,nx,0,3,3.6,{curtain:LSP.saffron});}});
 // the Geomancers' lodge carries Yuni's colours on its door (the Order's friends)
 {const B=LS.building('geomancers');lsDecal(SIGNS.sign('The Geomancers\' Lodge','Guests of the Order, from Yuni. Knock; wait.'),B.x-B.w/2-.06,LS.baseY(B)+2.2,B.z+2.8,1.1,.55,-1,0,{label:'The Geomancers\' lodge\'s sign'});}
 // the drill ground: beaten earth inside a low granite kerb; the raked court: a kerb and three standing stones
 {const D=LS.DRILL,y=LS.wardY(D.z);ARCH.box('ashlar',D.x,y-.3,D.z,D.w+1,.5,D.d+1,{col:LSP.granite2,sides:'nesw',top:false});ARCH.box('paving',D.x,y-.25,D.z,D.w,.46,D.d,{col:0xa89878,sides:''});
  REGISTER({name:D.name,cls:'feature',kind:'drill',key:'longsong_drill',x:D.x,z:D.z,y:y-1,r:Math.hypot(D.w,D.d)/2,h:8,tags:{culture:'order'}});}
 {const R=LS.RAKED,y=LS.wardY((R.z0+R.z1)/2),cx=(R.x0+R.x1)/2,cz=(R.z0+R.z1)/2;
  ARCH.box('ashlar',cx,y-.2,cz,R.x1-R.x0,.35,R.z1-R.z0,{col:LSP.granite,topCol:0xece6d6});
  [[-8,-6,2.6],[5,3,1.8],[9,-7,1.2]].forEach(([dx,dz,h])=>ARCH.cyl('ashlar',cx+dx,y,cz+dz,1.1*h/2,.6*h/2,h,{seg:7,col:LSP.granite2}));
  REGISTER({name:R.name,cls:'feature',kind:'garden',key:'longsong_raked',x:cx,z:cz,y:y-1,r:24,h:6,tags:{culture:'order',types:['park']}});}
 // the reservoir on the rock's rear terrace
 {const R=LS.RESERVOIR,rb=Math.min(minG(R.x,R.z,R.w+2,R.d+2),R.y)-1;ARCH.box('ashlar',R.x,rb,R.z,R.w+2,R.y+6.1-rb,R.d+2,{col:LSP.granite,top:false,batter:.5});ARCH.box('paving',R.x,R.y+3.6,R.z,R.w,.1,R.d,{col:0x4a5a5e,sides:''});   // its floor (its water: core/water, 89w)
  REGISTER({name:R.name,cls:'infrastructure',kind:'reservoir',key:'longsong_reservoir',x:R.x,z:R.z,y:R.y-1,r:26,h:9,tags:{culture:'order',types:['infrastructure']}});}})();

// ---------------------------------------------------------------- the Great Stair and the White Palace's base (L1)
(function(){const WP=LS.building('white-palace'),B0=WP.base0,T=LS.ROCK.top,zA=LS.STAIR_Z[0],zB=LS.STAIR_Z[1];
 // the ramps' top over the face at x (a landing's level where one stands): no window is cut where a ramp covers it
 const LW=LS.LANDING,ZW=B0.z0+3.6;
 const rampTop=x=>{let t=-1e9;LS.STAIR.forEach(S=>{const dir=Math.sign(S.x1-S.x0),lo=Math.min(S.x0,S.x1),hi=Math.max(S.x0,S.x1);
   if(x>=lo&&x<=hi)t=Math.max(t,S.y0+(S.y1-S.y0)*(x-S.x0)/(S.x1-S.x0));
   const l0=Math.min(S.x1-dir*.5,S.x1+dir*(LW-.5)),l1=Math.max(S.x1-dir*.5,S.x1+dir*(LW-.5));if(x>=l0&&x<=l1)t=Math.max(t,S.y1);});return t;};
 // the base: a battered white mass against the rock's face, with real cut-through upper windows and a walkable portal off Flight 3 into the Hall of Pillars
 const yg=Math.min(minG(0,(B0.z0+B0.z1)/2,B0.x1-B0.x0,B0.z1-B0.z0),B0.y0)-1;
 ARCH.box('ashlar',0,yg,(B0.z0+B0.z1)/2,B0.x1-B0.x0+1,B0.y0-yg+2,B0.z1-B0.z0+1,{col:LSP.granite,top:false});
 {const bw=B0.x1-B0.x0,bh=B0.y1-B0.y0-1,st=bh/8,ax=B0.x1-3.2,wSpan=bw-6.4;
  const pilDoor={u0:bw/2-1.2,u1:bw/2+1.2,v0:35.48,v1:38.2,ry:35.5,depth:3.9};
  const winOpts={batter:3.2,from:5,spacing:6,w:1.1,wallFam:'wall',wallCol:LSP.white,
   skip:(u,f)=>{const yb=B0.y0+1+f*st+st*.32,wx=ax-u;return Math.abs(wx)<2.6||Math.max(rampTop(wx-.8),rampTop(wx+.8))>yb-2;}};
  const pw=lsPlanWindows(ax,B0.z0,B0.x0+3.2,B0.z0,0,-1,B0.y0+1,8,st,winOpts,[]);
  const nHoles=[{u0:pilDoor.u0,u1:pilDoor.u1,v0:pilDoor.v0,v1:pilDoor.v1}].concat(pw.map(it=>({u0:it.u0+3.2,u1:it.u1+3.2,v0:it.v0,v1:it.v1})));
  ARCH.box('wall',0,B0.y0+1,(B0.z0+B0.z1)/2,bw,bh,B0.z1-B0.z0,{col:LSP.white,batter:3.2,top:false,sides:'new',faceHoles:{n:nHoles}});
  const zFacePil=B0.z0+3.2*(35.5-(B0.y0+1))/bh;
  lsDoorReveal(B0.x1,zFacePil,B0.x0,zFacePil,0,-1,{u0:pilDoor.u0,u1:pilDoor.u1,v0:pilDoor.v0,v1:pilDoor.v1,ry:35.5,depth:Math.max(.4,11.8-zFacePil)},'wall',LSP.white);
  lsDoor(0,35.5,zFacePil-.04,0,-1,2.4,2.7,{curtain:LSP.saffron});
  // Two-step granite side threshold connecting Flight 3 (y = 35.14 at x = 0) smoothly into the Hall of Pillars portal (y = 35.5)
  ARCH.box('paving',0,35.12,9.2,4.4,.22,1.6,{col:LSP.granite2});
  ARCH.box('paving',0,35.30,10.9,4.0,.22,2.2,{col:LSP.granite});
  lsWindows(ax,B0.z0,B0.x0+3.2,B0.z0,0,-1,B0.y0+1,8,st,winOpts,pw);}
 /* the twig band is the face's (its north side only): no caps (2026-12-07: its bottom cap was a 1325 m2 plane at y 38.4
    across the whole base, 1.25 m under the Hall of Pillars' ceiling, cutting its columns) */
 ARCH.box('twig',0,B0.y1-1.6,(B0.z0+B0.z1)/2-.2,B0.x1-B0.x0-6,1.4,B0.z1-B0.z0-5.8,{col:LSP.order,top:false,bottom:false,sides:'n'});
 // Paved granite deck & north parapet across the top of the White Palace's base (y = 40, open at Flight 3's head x = -43..-25)
 ARCH.box('paving',0,T-.35,14.8,B0.x1-B0.x0-6.4,.36,12.8,{col:LSP.granite,topCol:LSP.granite2});
 for(const [px0,px1] of [[-91.5,-43],[-25,91.5]])ARCH.box('wall',(px0+px1)/2,T,8.75,px1-px0,1,.5,{col:LSP.white,topCol:LSP.order});
 // the three ramps, each a solid wedge from its front (north) edge back into the base's face (2026-10-20: they stopped at
 // their own bands and left open slots up to 7 m deep against the wall), paved over its own band, with a parapet that
 // stands on its edge and climbs with it in one sloped piece (the level 4 m boxes had stood 0.3 m proud of the edge, a
 // tooth of air under each one's low end); a landing at each turn, back to the face too, its parapets on it
 // a sloped slab standing on the ramp from (x0, y0) to (x1, y1), h high (ARCH.slab: its faces wound outward)
 const slab=(k,x0,x1,z0,z1,y0,y1,h,C)=>ARCH.slab(k,x0,x1,z0,z1,y0+h,y1+h,y0,y1,C);
 const PH=1,PD=.5,ZF=B0.z0;   // the parapet's height and depth; the face's foot (what a walker stands clear of)
 LS.STAIR.forEach((S,i)=>{const yb=-2,za=S.z0,zb=S.z1,dir=Math.sign(S.x1-S.x0);ARCH.wedge('wall',S.x0,S.x1,za,ZW,S.y0,S.y1,yb,LSP.white);
  const n=Math.ceil(Math.abs(S.x1-S.x0)/4);for(let k=0;k<n;k++){const t0=k/n,t1=(k+1)/n,x0=lerp(S.x0,S.x1,t0),x1=lerp(S.x0,S.x1,t1),y0=lerp(S.y0,S.y1,t0),y1=lerp(S.y0,S.y1,t1);
   if(dir<0)ARCH.quad('paving',[x0,y0+.02,zb],[x0,y0+.02,za],[x1,y1+.02,za],[x1,y1+.02,zb],LSP.granite);else ARCH.quad('paving',[x0,y0+.02,za],[x0,y0+.02,zb],[x1,y1+.02,zb],[x1,y1+.02,za],LSP.granite);
   // the walk: the ramp's floor from its parapet back to the face's foot; its masonry a block under each 4 m (to its low end)
   KWALK.block([Math.min(x0,x1),Math.max(x0,x1),za,ZF,yb,Math.min(y0,y1)-.05],'stair');
   KWALK.block([Math.min(x0,x1),Math.max(x0,x1),za,za+PD,Math.min(y0,y1)-.05,Math.max(y0,y1)+PH],'parapet');}
  KWALK.strip({a:[S.x0,(za+PD+ZF)/2,S.y0],b:[S.x1,(za+PD+ZF)/2,S.y1],w:ZF-za-PD,name:'The Great Stair (flight '+(i+1)+')',tag:'stair'});
  slab('wall',S.x0,S.x1,za,za+PD,S.y0,S.y1,PH,LSP.white);slab('wall',S.x0,S.x1,za-.03,za+PD+.03,S.y0+PH,S.y1+PH,.12,LSP.order);
  // the landing at its top: level, from this ramp's front back to the face, past the turn
  const lx=S.x1+dir*(LW/2-.5),lz0=za,lz1=ZW,xo=S.x1+dir*(LW-.5);
  ARCH.box('wall',lx,yb,(lz0+lz1)/2,LW,S.y1-yb,lz1-lz0,{col:LSP.white,topCol:LSP.granite});
  ARCH.box('paving',lx,S.y1-.02,(lz0+lz1)/2,LW,.06,lz1-lz0,{col:LSP.granite2,sides:''});
  ARCH.box('wall',lx,S.y1,lz0+PD/2,LW,PH,PD,{col:LSP.white,topCol:LSP.order});                         // the parapet along its front
  ARCH.box('wall',xo-dir*PD/2,S.y1,(lz0+lz1)/2,PD,PH,lz1-lz0,{col:LSP.white,topCol:LSP.order});         // and round its outer end
  const lxa=Math.min(S.x1-dir*.5,xo),lxb=Math.max(S.x1-dir*.5,xo);
  KWALK.floor({rect:[lxa,lxb,lz0+PD,ZF],y:S.y1,name:'The Great Stair (landing '+(i+1)+')',tag:'stair'});
  KWALK.block([lxa,lxb,lz0,ZF,yb,S.y1-.05],'stair');
  KWALK.block([lxa,lxb,lz0,lz0+PD,S.y1-.05,S.y1+PH],'parapet');KWALK.block(dir>0?[xo-PD,xo,lz0,ZF,S.y1-.05,S.y1+PH]:[xo,xo+PD,lz0,ZF,S.y1-.05,S.y1+PH],'parapet');});
 // the base: its mass a block from the face's foot, its top a floor (the terrace before the Lower Gate)
 KWALK.block([B0.x0,B0.x1,ZF,B0.z1,yg,B0.y1-.05],'base');
 KWALK.floor({rect:[B0.x0,B0.x1,ZF,B0.z1],y:B0.y1,name:'The White Palace\'s base (its top)',tag:'terrace'});
 REGISTER({name:'The Great Stair (three ramps up the White Palace\'s base)',cls:'infrastructure',kind:'stair',key:'longsong_great_stair',x:0,z:(zA+zB)/2,y:-2,r:68,h:44,tags:{culture:'order',types:['infrastructure','religious']}});
 // the forecourt at the avenue's head: paved, the two chortens (plan), the Great Chorten on the avenue
 ARCH.box('paving',0,-1.95,-6,150,.5,12,{col:LSP.granite,sides:'n'});
 // the great thangka, hung on the base's face for the festival of the register: the wheel and its eight seals
 // (2026-10-19: east of the ramps, between the second turn's landing and the base's corner; it had hung behind the ramps)
 // (shown only on the festival day, dawn to dusk: 89y; LS_THANGKA is its handle)
 // (2026-10-20: laid on the battered face, 15 cm off it: flat at z0+2.3 its lower two thirds were inside the wall; and
 // on the blind wall under the windows, its top a metre below their first row: at T-17 it hung over two rows of them)
 {const H0=B0.y0+1,HH=B0.y1-B0.y0-1,bt=3.2,yc=H0+5*HH/8-1-19.5/2,th=Math.atan2(bt,HH),zc=B0.z0+bt*(yc-H0)/HH-.15;
  LS_THANGKA=lsDecal(SIGNS.THANGKA,81,yc,zc,13,19.5,0,-1,{label:'The great thangka of the register (the wheel and its eight seals), hung for the festival'});
  LS_THANGKA.rotation.set(-th,Math.PI,0,'YXZ');}})();

// ---------------------------------------------------------------- the White Palace round the Debate Court (L2-L4)
(function(){const B=LS.building('white-palace'),T=LS.ROCK.top,C=B.court,st=B.storey,z0=21,z1=95;
 const blk=(x0,x1,za,zb,floors,o)=>lsBlock((x0+x1)/2,(za+zb)/2,x1-x0,zb-za,T-.5,T,floors,st,Object.assign({batter:.6,lit:true},o||{}));
 // the north range: lower 2 storeys split cleanly on either side of the Lower Gate (-42..-18), upper 2 storeys bridging over it
 const RG=B.ranges;
 /* (2026-12-07: no roof on the lower halves, the upper block stands on them: their cap was a slab 0.8 m over the third
    storey's floor; and no end wall toward the gate, which stood inside the Lower Gate's guard rooms) */
 blk(-80,-42,z0,C.z0,2,{batter:.3,winSides:'ns',band:false,cap:false,sides:'nsw'});
 blk(-18,80,z0,C.z0,2,{batter:.3,winSides:'ns',band:false,cap:false,sides:'nse'});
 /* the loggia's stair comes up through the roof from the copyists' hall: the opening, and a hood with its door south
    onto the loggia (2026-12-07) */
 const Rc=LS.ROOMS.byId['wp.k3.copyists'],lgHole=Rc&&Rc.flight?lsFlightHole(Rc):null;
 const yFR=lsBlock(0,(z0+C.z0)/2,159.4,C.z0-z0-.6,T+2*st,T+2*st,RG.front-2,st,{batter:.3,lit:true,winSides:'ns',blueCourse:true,roofHoles:lgHole?[lgHole]:null});
 if(lgHole)lsStairHood(lgHole,yFR,'s',Rc.flight.b[0]-.7);
 ARCH.face('wood',[-43,T+2*st-.02,z0],[-17,T+2*st-.02,z0],[-17,T+2*st-.02,C.z0],[-43,T+2*st-.02,C.z0],[0,-1,0],LSP.woodDark);
 for(const s of [-1,1]){const xo0=s<0?-95:80,xo1=s<0?-80:95,xi0=s<0?-80:C.x1,xi1=s<0?C.x0:80;
  blk(xo0,xo1,z0,z1,RG.outer,{winSides:s<0?'nws':'nes'});blk(xi0,xi1,C.z0,z1,RG.inner,{winSides:'nsew',rich:false});}
 // the back range in two wings either side of the Assembly drum (2026-10-19: one block across the court's head filled the
 // drum's hall inside; the drum now stands between them)
 {const A=LS.building('assembly'),xa=A.r+.6;blk(C.x0,-xa,C.z1,z1,RG.back,{winSides:'nw'});blk(xa,C.x1,C.z1,z1,RG.back,{winSides:'ne'});}
 // the loggia over the court (L4): a row of lacquered columns along the front range's roof
 /* (on the roof as drawn; no column where the stair's hood stands) */
 const yL=yFR;for(let x=-30;x<=30;x+=4){if(lgHole&&x>lgHole.x0-.7&&x<lgHole.x1+.7)continue;ARCH.cyl('wood',x,yL,z0+2,.2,.18,3.2,{seg:6,col:LSP.wood});}
 ARCH.box('wood',0,yL+3.2,z0+2,64,.35,3,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
 // the Debate Court: paved, open to the sky; its curved arcaded galleries round the court on two levels (the
 // chapterhouses' curved gallery wings), the Assembly Hall's porch at its head
 ARCH.box('paving',0,T-.3,(C.z0+C.z1)/2,C.x1-C.x0,.4,C.z1-C.z0,{col:LSP.granite,sides:''});
 // the gallery's line: a rectangle 3.6 m in from the court's walls with corners of radius 9 (a stadium), from the court's
 // south-west round by the north to its south-east: the court's head (south) stays open to the Assembly Hall's porch
 const gin=3.6,rc=9,X0=C.x0+gin,X1=C.x1-gin,Z0=C.z0+gin,Z1=C.z1-gin,line=[];
 const arc=(cx,cz,a0,a1)=>{for(let k=0;k<=6;k++){const a=a0+(a1-a0)*k/6;line.push([cx+Math.cos(a)*rc,cz+Math.sin(a)*rc,cx+Math.cos(a)*(rc+gin),cz+Math.sin(a)*(rc+gin)]);}};
 const seg=(x0,z0,x1,z1,ox,oz)=>{const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.round(L/4));for(let k=1;k<n;k++){const t=k/n,x=lerp(x0,x1,t),z=lerp(z0,z1,t);line.push([x,z,x+ox*gin,z+oz*gin]);}};
 seg(X0,Z1-4,X0,Z0+rc,-1,0);arc(X0+rc,Z0+rc,Math.PI,Math.PI*1.5);seg(X0+rc,Z0,X1-rc,Z0,0,-1);arc(X1-rc,Z0+rc,Math.PI*1.5,Math.PI*2);seg(X1,Z0+rc,X1,Z1-4,1,0);
 for(let lv=0;lv<2;lv++){const y=T+lv*st;
  for(let i=0;i<line.length-1;i++){const p0=line[i],p1=line[i+1];
   // the bay: a brick pier and a pointed-parabolic head (the chapterhouses' curved arcades), the mosaic course over
   // the upper storey on the court's face
   lsParabolicBay(p0[0],p0[1],p1[0],p1[1],y,st,{depth:.7,pier:.75});
   if(i===line.length-2)ARCH.box('brick',p1[0],y,p1[1],.75,st,.8,{ry:Math.atan2(-(p1[1]-p0[1]),p1[0]-p0[0]),col:0xf2ece6});
   const cx=(C.x0+C.x1)/2,cz=(C.z0+C.z1)/2,dx=p1[0]-p0[0],dz=p1[1]-p0[1],inw=(-dz)*(cx-p0[0])+dx*(cz-p0[1])>0;
   const nx=inw?-dz:dz,nz=inw?dx:-dx,nl=Math.hypot(nx,nz)||1;
   if(lv===1){const o=.45,A=inw?p0:p1,Bq=inw?p1:p0;
    ARCH.bandLine('mosaic',A[0]+nx/nl*o,A[1]+nz/nl*o,Bq[0]+nx/nl*o,Bq[1]+nz/nl*o,y+st+.05,.62,{});}
   // the gallery's solid 30 cm floor deck (facing +Y above) and timbered/stone soffit (facing -Y below) + edge fascia
   const q0=[p0[2],p0[3]],q1=[p1[2],p1[3]];
   ARCH.face('paving',[p0[0],y+st,p0[1]],[p1[0],y+st,p1[1]],[q1[0],y+st,q1[1]],[q0[0],y+st,q0[1]],[0,1,0],LSP.granite);
   ARCH.face('wood',[p0[0],y+st-.3,p0[1]],[p1[0],y+st-.3,p1[1]],[q1[0],y+st-.3,q1[1]],[q0[0],y+st-.3,q0[1]],[0,-1,0],LSP.woodDark);
   ARCH.face('brick',[p0[0],y+st-.3,p0[1]],[p1[0],y+st-.3,p1[1]],[p1[0],y+st,p1[1]],[p0[0],y+st,p0[1]],[nx/nl,0,nz/nl],0xe8dfd6);}}})();

// ---------------------------------------------------------------- the drum halls: the Assembly, the Hall of Hours, the Observatory
// the chapter house's round halls (ROOMS.md section 1): red fired brick on a granite plinth, the round relief-ringed
// windows, the mosaic course and the glyph panels under the eaves, terracotta cones (the Assembly's with the lantern)
LS.BUILDINGS.filter(B=>B.kind==='drum').forEach(B=>{const y=LS.baseY(B),R=B.r,H=B.floors*B.storey;
 const yg=B.base==='rock'?LS.ROCK.top-.5:y-.5;
 lsDrum(B.x,y,B.z,R,{yg,floors:B.floors,storey:B.storey,cone:B.cone,lantern:B.lantern,dome:B.dome,winFrom:B.winFrom});
 if(B.clock)lsDecal(SIGNS.DIAL,B.x,y+H*.56,B.z-R*.98-.2,R*.9,R*.9,0,-1,{label:'The dial of the Hall of Hours: twelve bells round the water clock'});
 if(B.id==='hall-of-hours'||B.id==='observatory')lsDoor(B.x,y,B.z-R-.05,0,-1,B.id==='hall-of-hours'?1.6:1.4,2.6,{curtain:LSP.saffron});
 if(B.id==='assembly'){lsDoor(B.x,y,B.z-R-.05,0,-1,3.4,4.4,{curtain:LSP.saffron});
  // the porch at the court's head: brick piers & side cheek walls extending cleanly back into the R = 14 drum (no V-pocket corner trap!)
  lsParabolicBay(B.x-6.2,B.z-R-3.5,B.x+6.2,B.z-R-3.5,y,6,{depth:4.6,pier:1.1,spring:.45});ARCH.box('brick',B.x+6.2,y,B.z-R-3.5,1.1,6,4.7,{col:0xf2ece6});
  for(const sx of [-1,1])ARCH.box('brick',B.x+sx*6.2,y,B.z-R+.1,1.1,6,3.0,{col:0xf2ece6});
  ARCH.box('paving',B.x,y-.35,B.z-R-2.2,13.4,.37,7.8,{col:LSP.granite});
  ARCH.box('wood',B.x,y+5.85,B.z-R-1.4,13.4,.35,6.8,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
  lsGiltRoof(B.x,y+6.2,B.z-R-1.8,13.4,6.4,1.6);
  // Enclosed brick passage connecting the Assembly south door (x = 5, z = 92.22) straight into the Red Vestibule (x = 5, z = 96)
  ARCH.box('paving',5,y-.35,93.9,4.2,.37,5.2,{col:LSP.granite});
  for(const sx of [-1,1])ARCH.box('brick',5+sx*1.85,y-.2,93.9,.5,3.8,4.8,{col:0xf2ece6});
  ARCH.box('brick',5,y+3.3,93.9,4.2,.45,4.8,{col:0xe0d4cc,topCol:LSP.roof,bottom:true,botCol:LSP.woodDark});}});

// ---------------------------------------------------------------- the Red Palace (R1-R3) and its wings; the gilded roofs over it
(function(){const T=LS.ROCK.top;
 // the wings are two blocks either side of the palace
 {const P=LS.building('red-palace'),W=LS.building('red-wings'),y=LS.baseY(W),ww=(W.w-P.w)/2;
  /* (2026-12-07, the as-built run) each wing's top stair comes up through its roof: an opening through the roof's
     build-up over the flight's head (lsBlock roofHoles), a stair hood over it with its door toward the drum (the Hall of
     Hours west, the Observatory east). The roof is where it is drawn, 2.24 m over the top storey's ceiling line; the
     drums stand on it (40: their base) */
  const yWR=LS.topY(W)+2.24;
  for(const s of [-1,1]){const Rw=LS.ROOMS.byId[s<0?'rw.k5.horns-stair':'rw.k5.upper-store-stair'],hole=Rw&&Rw.flight?lsFlightHole(Rw):null;
   lsBlock(W.x+s*(P.w/2+ww/2),W.z,ww,W.d,T-.5,y,W.floors,W.storey,{col:LSP.red,rich:true,roundels:true,blueCourse:true,batter:W.floors*W.storey*.05,
    winFrom:2,win:{spacing:4.4},winSides:s<0?'nws':'nes',roofHoles:hole?[hole]:null});
   if(hole){const hx=Rw.flight.b[0]-s*.7;lsStairHood(hole,yWR,'n',hx);ARCH.box('paving',hx,yWR-.16,hole.z0-5.8,3.2,.18,11,{col:LSP.granite,bottom:false});}}}
 {const B=LS.building('red-palace'),y=LS.baseY(B);
  /* the roof walk's stair comes up through the roof under its stair house (below) */
  const Rs=LS.ROOMS.byId['rp.k7.cells-e.a'];
  lsBlock(B.x,B.z,B.w,B.d,T-.5,y,B.floors,B.storey,{col:LSP.red,rich:true,roundels:true,blueCourse:true,batter:B.floors*B.storey*.05,
   round:!!B.roundWindows,roundFrom:4,winFrom:3,win:{spacing:4.4},roofHoles:Rs&&Rs.flight?[lsFlightHole(Rs)]:null});}
 // the white lower storeys of the Red Palace's front (cut cleanly for transparent windows AND the Red Vestibule north portal at x = 5)
 {const B=LS.building('red-palace'),vw=B.w-.2,vh=3*B.storey,vz=B.z-B.d/2+.4,ax=B.x+B.w/2-2,bx=B.x-B.w/2+2;
  const vestDoor=[{u0:(B.x+vw/2)-(5+1.2),u1:(B.x+vw/2)-(5-1.2),v0:T,v1:T+3.2,ry:T,depth:.9}];
  const vOpts={spacing:4.4,wallFam:'wall',wallCol:LSP.white,skip:(u,f)=>f===0&&Math.abs((ax-u)-5)<2.8};
  const pw=lsPlanWindows(ax,B.z-B.d/2-.15,bx,B.z-B.d/2-.15,0,-1,T,3,B.storey,vOpts,[]);
  const nHoles=vestDoor.concat(pw.map(it=>({u0:it.u0+1.9,u1:it.u1+1.9,v0:it.v0,v1:it.v1})));
  ARCH.box('wall',B.x,T,vz,vw,vh,1,{col:LSP.white,top:false,sides:'n',faceHoles:{n:nHoles}});
  lsWindows(ax,B.z-B.d/2-.15,bx,B.z-B.d/2-.15,0,-1,T,3,B.storey,vOpts,pw);}
 LS.BUILDINGS.filter(B=>B.kind==='roofhall').forEach(B=>lsGiltRoof(B.x,LS.baseY(B),B.z,B.w,B.d,B.w*.28,{open:true}));
 // the victory banners (gyaltsen) on the Red Palace's corners: cylinders of saffron and the Order's blue
 const R=LS.building('red-palace'),yT=LS.topY(R)+2.4;
 for(const sx of [-1,1])for(const sz of [-1,1]){const x=R.x+sx*(R.w/2-3),z=R.z+sz*(R.d/2-3);
  ARCH.cyl('cloth',x,yT,z,.55,.55,2.6,{seg:10,col:sx*sz>0?LSP.saffron:LSP.blue});ARCH.cyl('gilt',x,yT+2.6,z,.6,.12,.8,{seg:10,col:LSP.gold});
  ARCH.cyl('dark',x,yT-2,z,.07,.07,2,{seg:5,col:LSP.dark,top:false});}
 // the stair house at the roof walk's east end: the stair's head out of the palace's top storey, a whitewashed box with
 // the maroon band and a flat roof, its curtained door on the walk (the roof walk's record ends at it: 40c)
 /* (2026-12-07: the hood stands over the flight's opening in the roof, its door on the walk's east end; the box it
    replaces stood 1.5 m west of the stair's head, floored, on an unbroken roof) */
 {const W=LS.ROOMS.byId['lr.roof-walk'],y=W.y,Rs=LS.ROOMS.byId['rp.k7.cells-e.a'],hole=lsFlightHole(Rs),cx=(hole.x0+hole.x1)/2,cz=(hole.z0+hole.z1)/2,dz=W.doors[0].z;
  lsStairHood(hole,y,'w',dz);
  REGISTER({name:'The stair house on the Red Palace\'s roof (the stair up from the top storey to the roof walk)',cls:'part',kind:'stair',key:'longsong_roof_stair_house',
   x:cx,z:cz,y:y-.3,r:Math.hypot(hole.x1-hole.x0,hole.z1-hole.z0)/2+.8,h:3.8,tags:{culture:'order',types:['infrastructure']}});}})();

// ---------------------------------------------------------------- the Eastern Watch: the Archive's louvre tower
(function(){const B=LS.building('eastern-watch'),T=LS.ROCK.top,H=B.floors*B.storey,R=B.r,x=B.x,z=B.z;
 const yS=T+H*.68,yTop=T+H,yw=yS-4.8;
 // Cut ground doorway on west side (a = PI) + slit window apertures up the brick drum + upper watch doorway
 const plinthHoles=[{a:Math.PI,da:.72/(R+.6),v0:T-.05,v1:T+2.2}];
 const drumHoles=[{a:Math.PI,da:.72/R,v0:T+1.5,v1:T+2.7},{a:Math.PI,da:.62/(R*.92),v0:yw-.05,v1:yw+2.4}];
 const slits=[];
 for(let f=1;f<7;f++)for(let i=0;i<4;i++){const a=(i+.5)/4*Math.PI*2+f*.4,yy=T+f*(yS-T)/7;
  if(yy+1.6>yw-.2&&Math.abs(Math.cos(a)+1)<.25)continue;
  const rr=R*(1-.1*(yy-T)/(yS-T));drumHoles.push({a,da:.26/rr,v0:yy,v1:yy+1.6});slits.push({a,yy,rr});}
 ARCH.cyl('ashlar',x,T-.5,z,R+.7,R+.5,2.2,{seg:28,col:LSP.granite,top:false,holes:plinthHoles});
 ARCH.cyl('brick',x,T+1.5,z,R,R*.9,yS-T-1.5,{seg:28,col:0xf2ece6,top:false,holes:drumHoles});
 // Inner stone lining & helical stone stair climbing from T = 40 up to lr.watch (yw)
 ARCH.cyl('wall',x,T,z,R-.7,R*.9-.7,yw-T,{seg:24,col:0xeae4d8,top:false,inside:true,holes:[{a:Math.PI,da:.78/(R-.7),v0:T-.05,v1:T+2.7}]});
 ARCH.cyl('ashlar',x,T-.2,z,1.15,1.15,yw-T+.2,{seg:14,col:LSP.granite2});
 {const riseW=yw-T,nSt=Math.ceil(riseW/.185),turns=3.5;
  for(let k=0;k<nSt;k++){const t0=k/nSt,t1=(k+1.25)/nSt,a0=Math.PI+.25+t0*turns*Math.PI*2,a1=Math.PI+.25+t1*turns*Math.PI*2;
   const am=(a0+a1)/2,yy=T+(k+1)*riseW/nSt,rOut=R*(1-.1*(yy-T)/(yS-T))-.72;
   ARCH.box('paving',x+Math.cos(am)*(1.18+rOut)/2,yy-.16,z+Math.sin(am)*(1.18+rOut)/2,rOut-1.15,.16,Math.max(.34,(a1-a0)*(1.18+rOut)/2),{ry:-am,col:LSP.granite});}}
 lsDoor(x-R-.65,T,z,-1,0,1.4,2.6,{curtain:LSP.saffron});
 for(const sl of slits){const ca=Math.cos(sl.a),sa=Math.sin(sl.a),tx=-sa,tz=ca,P=(u,v,d)=>[x+ca*(sl.rr+d)+tx*u,v,z+sa*(sl.rr+d)+tz*u];
  ARCH.face('ashlar',P(-.25,sl.yy,.03),P(-.25,sl.yy,-.68),P(-.25,sl.yy+1.6,-.68),P(-.25,sl.yy+1.6,.03),[tx,0,tz],LSP.granite2);
  ARCH.face('ashlar',P(.25,sl.yy,-.68),P(.25,sl.yy,.03),P(.25,sl.yy+1.6,.03),P(.25,sl.yy+1.6,-.68),[-tx,0,-tz],LSP.granite2);
  ARCH.quad('glass',P(-.24,sl.yy,-.06),P(.24,sl.yy,-.06),P(.24,sl.yy+1.6,-.06),P(-.24,sl.yy+1.6,-.06),0xdcecf6);
  ARCH.box('bronze',x+ca*(sl.rr-.04),sl.yy+.78,z+sa*(sl.rr-.04),.5,.04,.06,{ry:-sl.a+Math.PI/2,col:0x5a4630});}
 for(const k of [.3,.62])ARCH.bandRing('mosaic',x,T+(yS-T)*k,z,R*(1-.1*k)+.08,.62,{seg:28});
 // the gallery and the core (with solid underside soffit)
 ARCH.cyl('brick',x,yS,z,R*.9+.8,R*.9+.8,.5,{seg:28,col:0xe0d4cc,bottom:true});
 const rc=R*.45;ARCH.cyl('brick',x,yS+.5,z,rc,rc,yTop-yS+.5,{seg:16,col:0xf2ece6});
 for(let k=0;k<8;k++)lsLouvre(x,yS+1.6+k*(yTop-yS-1.4)/8,z,rc+.05,R*.9-rc+.6-k*.06,.35,5);
 // the bell in the top ring (open), the instruments on the gallery
 const yb=yTop+1;ARCH.cyl('brick',x,yb,z,rc+.3,rc+.3,.4,{seg:16,col:0xe0d4cc,bottom:true});
 for(let i=0;i<6;i++){const a=i/6*Math.PI*2;ARCH.box('brick',x+Math.cos(a)*(rc-.1),yb+.4,z+Math.sin(a)*(rc-.1),.4,3.6,.4,{ry:-a,col:0xf2ece6});}
 ARCH.cyl('bronze',x,yb+1.4,z,1.15,.55,2,{seg:20,col:0x8a6a3a,bottom:true});ARCH.dome('bronze',x,yb+3.4,z,.55,{seg:12,rows:3,col:0x8a6a3a});
 for(let k=0;k<3;k++)ARCH.ring('bronze',x+R*.9,yS+1.6,z-R*.3,.5-k*.06,.04,.05,{seg:14,col:0xc0a060});
 ARCH.cyl('terra',x,yb+4,z,rc+.9,.12,3.2,{seg:16,col:0xffffff,bottom:true});
 ARCH.cyl('gilt',x,yb+7.2,z,.35,.05,2.6,{seg:8,col:LSP.gold});ARCH.dome('bronze',x,yb+7.5,z,.42,{seg:10,rows:4,col:0xb08a48});})();

// ---------------------------------------------------------------- the Lower Gate (L1)
(function(){const B=LS.building('lower-gate'),y=LS.baseY(B),st=B.storey;
 /* (2026-12-07, the as-built run) the gate stands under the front range's upper storeys (they bridge it at y 49) and 2 m
    proud of them: its roof is flush under them (its parapet, band and roof slab stood inside the Court Gallery, a painted
    ceiling 2 m low), and only the strip before the range's face keeps the maroon band and the parapet.
    The paired drums are gone from the drawing: they stood wholly inside the front range's lower blocks (in the drill
    hall and the guest rooms; their cones in the Hall of Testimony and the Library, slivers of tile through the facade),
    and no door reached their stairs. The rooms either side now open on the guard rooms and the wardens' room (40c) */
 {const H=B.floors*st,bt=H*.06,yT=y+H,w=B.w-14,tw=w-2*bt,zf0=B.z-B.d/2+bt-.15,zf1=21,zc=(zf0+zf1)/2,dp=zf1-zf0;
  lsBlock(B.x,B.z,w,B.d,y-.5,y,B.floors,st,{rich:true,roundels:true,winSides:'ns',flush:true});
  ARCH.box('twig',B.x,yT,zc,tw+.3,1.4,dp,{col:LSP.order,top:false,bottom:false,sides:'new'});
  {const n=Math.floor(tw/3.2);for(let i=0;i<n;i++){const u=-tw/2+(i+.5)*tw/n;ARCH.cyl('gilt',B.x+u,yT+.7,zf0-.05,.36,.36,.08,{seg:10,col:LSP.gold,bottom:true});}}
  ARCH.box('wall',B.x,yT+1.4,zc,tw+.4,.7,dp+.1,{col:LSP.white,topCol:LSP.roof,bottom:true,botCol:LSP.white,sides:'new'});
  ARCH.box('dark',B.x,yT+2.1,zc,tw+.5,.14,dp+.2,{col:LSP.dark,topCol:LSP.dark,bottom:true,botCol:LSP.dark,sides:'new'});}
 lsDoor(B.x,y,B.z-B.d/2-.05,0,-1,3,4,{curtain:LSP.saffron});
 lsDoor(B.x,y,B.z+B.d/2+.05,0,1,2.4,3.4,{curtain:LSP.saffron});
 // the wardens' plaque: the Lower Gate is the first threshold
 lsDecal(SIGNS.sign('The Lower Gate','The first threshold. State your name and what you carry. The wardens record both.'),B.x+3.2,y+2.2,B.z-B.d/2-.04,1.3,.65,0,-1,{label:'The Lower Gate\'s plaque'});})();

// ---------------------------------------------------------------- the rock top's other houses: the Closed Ward, the specimen hall, the meditation cells, the rear shrine
(function(){const T=LS.ROCK.top;
 LS.BUILDINGS.filter(B=>B.base==='rock'&&(B.kind==='house'||B.kind==='court')).forEach(B=>{const y=LS.baseY(B);
  if(B.kind==='court'){const dp=9,R=[[B.x,B.z-B.d/2+dp/2,B.w,dp],[B.x,B.z+B.d/2-dp/2,B.w,dp],[B.x-B.w/2+dp/2,B.z,dp,B.d-2*dp],[B.x+B.w/2-dp/2,B.z,dp,B.d-2*dp]];
   R.forEach(([x,z,w,d])=>lsBlock(x,z,w,d,T-.5,y,B.floors,B.storey,{win:{spacing:5}}));
   ARCH.box('paving',B.x,y-.3,B.z,B.w-2*dp,.45,B.d-2*dp,{col:0x8aa070,sides:''});
   const GD=1.6,ix=B.w/2-dp-GD,iz=B.d/2-dp-GD,S=B.storey,H=B.floors*S,cx0=B.x-B.w/2+dp,cz0=B.z-B.d/2+dp;
   for(let a=-ix;a<=ix+.01;a+=3.2)for(const s of [-1,1])ARCH.cyl('wood',B.x+a,y,B.z+s*iz,.18,.16,H,{seg:6,col:LSP.wood});
   for(let a=-iz+3.2;a<=iz-3.19;a+=3.2)for(const s of [-1,1])ARCH.cyl('wood',B.x+s*ix,y,B.z+a,.18,.16,H,{seg:6,col:LSP.wood});
   for(let k=1;k<=B.floors;k++){const yk=y+k*S,top=k===B.floors,th=top?.3:.22;
    ARCH.box('wood',B.x,yk-th,B.z-iz-GD/2,2*ix+2*GD,th,GD,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});ARCH.box('wood',B.x,yk-th,B.z+iz+GD/2,2*ix+2*GD,th,GD,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
    ARCH.box('wood',B.x-ix-GD/2,yk-th,B.z,GD,th,2*iz,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});ARCH.box('wood',B.x+ix+GD/2,yk-th,B.z,GD,th,2*iz,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
    if(top)continue;
    const run=S/.62,n=Math.ceil(S/.2),y0=yk-S;
    for(let i=0;i<n;i++)ARCH.box('wood',cx0+GD+.6,y0,cz0+GD+(i+.5)*run/n,1,S*(n-i)/n,run/n+.01,{col:LSP.wood});}
   if(LS.WELLS.some(W=>W.court===B.id))WELL_Y[B.id]=y+.15;else lsChorten(B.x,y,B.z,.3);}
  else{lsBlock(B.x,B.z,B.w,B.d,T-.5,y,B.floors,B.storey,{rich:B.id==='rear-shrine',roundels:B.id==='rear-shrine'});
   if(B.id==='meditation')lsDoor(B.x,y,B.z+B.d/2+.05,0,1,1.8,2.8,{curtain:LSP.saffron});
   if(B.id==='rear-shrine')lsDoor(B.x-4.5,y,B.z-B.d/2-.05,0,-1,1.8,2.9,{curtain:LSP.saffron});
   if(B.id==='physic-shelter')lsDoor(B.x-B.w/2-.05,y,B.z,-1,0,1.6,2.7,{curtain:LSP.saffron});}
  if(B.contain){// the containment's marks: a seal strip on each side of the one door, the register's plaque, the blue sigil
   const nz=-1,zf=B.z-B.d/2-.06;lsDoor(B.x,y,zf+.05,0,nz,2,3,{col:0x2a2a3a});
   lsDecal(SIGNS.SEAL,B.x-1.6,y+1.6,zf-.04,.45,1.8,0,-1,{label:'A seal strip of the Order'});lsDecal(SIGNS.SEAL,B.x+1.6,y+1.6,zf-.04,.45,1.8,0,-1,{label:'A seal strip of the Order'});
   lsDecal(B.contain==='LS-P'?SIGNS.sign('The Closed Ward · '+B.contain,'One door, one warden. Those held here are guests of the Order and are treated so.'):SIGNS.sign('The specimen hall · '+B.contain,'What is kept here is catalogued in the register. Touch nothing unlisted.'),
    B.x+3.1,y+2.1,zf-.04,1.3,.65,0,-1,{label:B.name+' (its plaque)'});
   lsDecal(SIGNS.SIGIL,B.x,y+B.floors*B.storey-1.6,zf-.04,1.8,1.8,0,-1,{label:'The Order\'s sigil: under containment'});}});
 // the wells (LS.WELLS: the catalog's courtyard well): on their court's paving, or on the ground at its lowest under the
 // well's foot; registered, then drawn through one catalog batch
 if(typeof KratorFurniture!=='undefined'){const bt=KratorFurniture.batch({indexed:true});
  LS.WELLS.forEach(W=>{const y=W.court?WELL_Y[W.court]:minG(W.x,W.z,2,1.8)-.04;if(y==null)return;
   REGISTER({name:W.name,cls:'prop',kind:'well',key:'longsong_well_'+W.id,x:W.x,z:W.z,y,r:1.4,h:2.6,tags:{culture:'order',setting:'outdoor'},note:'xanadu_common_well (kits/catalog)'});
   bt.place('xanadu_common_well',W.x,y,W.z,W.ry,{variant:0,seed:KRAND.hash(7121,W.id.length,Math.round(W.x)),wealth:.5,setting:'outdoor'});});
  const g=bt.flush(scene);g.name='longsong-wells';g.traverse(o=>{if(o.isMesh){o.userData.host=true;o.userData.arch=true;o.userData.inspectLabel='A courtyard well (kits/catalog)';}});}
 // the hermits' cells on the east cliff, their ladders down to the kora. Each stands where the cliff's face is at its
 // floor's height (found along its row, not assumed), its back built 1.2 m into the rock on a stone ledge corbelled out
 // of the face, its ladder from its door straight down to the ground under the ladder (2026-10-19: they floated)
 LS.HERMITS.forEach((H,i)=>{let xf=H.x;for(let x=H.x-40;x<=H.x+40;x+=.25){if(gY(x,H.z)<H.y){xf=x;break;}}
  const y=H.y,xc=xf+.5,lb=Math.min(gY(xf+1.8,H.z),y-2.5);
  ARCH.box('ashlar',xf+.6,lb,H.z,3.4,y-lb,3.6,{col:LSP.granite2,batter:.6,top:true,topCol:LSP.granite});            // the ledge
  const eHole=[{u0:.35,u1:1.35,v0:y-.02,v1:y+1.95}],sWin=lsPlanWindows(xc-1.7,H.z+1.5,xc+1.7,H.z+1.5,0,1,y,1,2.6,{spacing:3.4,w:.75,wallFam:'wall',wallCol:LSP.white},[]);
  ARCH.box('wall',xc,y,H.z,3.4,2.6,3,{col:LSP.white,topCol:LSP.roof,batter:.15,
   faceHoles:{e:eHole,s:sWin.map(q=>({u0:q.u0,u1:q.u1,v0:q.v0,v1:q.v1}))}});
  lsDoorReveal(xc+1.7,H.z+1.5,xc+1.7,H.z-1.5,1,0,{u0:.35,u1:1.35,v0:y,v1:y+1.95,ry:y,depth:.45},'wall',LSP.white);
  lsDoor(xc+1.72,y,H.z+.65,1,0,1.0,1.95,{curtain:LSP.saffron});
  lsWindows(xc-1.7,H.z+1.5,xc+1.7,H.z+1.5,0,1,y,1,2.6,{spacing:3.4,w:.75,wallFam:'wall',wallCol:LSP.white},sWin);
  ARCH.box('twig',xc,y+2.4,H.z,3.3,.4,2.9,{col:LSP.order,top:false,bottom:false});
  // Hermit cell interior: stone floor, limewashed inner walls, dark-timber ceiling, meditation mat, sutra table, butter lamp, and ledge rope-bucket winch!
  ARCH.box('paving',xc,y-.12,H.z,2.7,.14,2.3,{col:LSP.granite});
  ARCH.box('wall',xc,y,H.z,2.66,2.42,2.26,{col:0xefe8da,inside:true,top:true,topCol:LSP.woodDark,
   faceHoles:{e:[{u0:.02,u1:.98,v0:y-.02,v1:y+1.95}],s:sWin.map(q=>({u0:Math.max(.1,q.u0-.37),u1:Math.min(2.56,q.u1-.37),v0:q.v0,v1:q.v1}))}});
  ARCH.box('cloth',xc-.55,y+.02,H.z-.35,.95,.07,.95,{col:LSP.maroon});
  ARCH.box('wood',xc-.55,y+.02,H.z+.45,.82,.34,.42,{col:LSP.woodDark});
  ARCH.cyl('glow',xc-.55,y+.37,H.z+.45,.07,.07,.16,{seg:8,col:0xffe4a0});
  const xw=xc+2.05,zw=H.z-1.25;
  ARCH.box('wood',xw,y,zw-.28,.12,.92,.12,{col:LSP.woodDark});ARCH.box('wood',xw,y,zw+.28,.12,.92,.12,{col:LSP.woodDark});
  ARCH.box('wood',xw+.35,y+.84,zw,.82,.1,.68,{col:LSP.woodDark});
  ARCH.cyl('wood',xw+.58,y-2.2,zw,.22,.18,.32,{seg:8,col:LSP.wood,bottom:true});
  const xl=xc+2.25,gl=gY(xl,H.z);for(let k=0;k<2;k++)ARCH.box('wood',xl,gl-.2,H.z+.15+k,.12,y-gl+.4,.12,{col:LSP.woodDark});
  for(let r=gl+.4;r<y;r+=.38)ARCH.box('wood',xl,r,H.z+.65,.1,.06,1.1,{col:LSP.wood});
  H.drawn={x:xc,y};
  REGISTER({name:'A hermit\'s cell on the east cliff (reached by its ladder)',cls:'building',kind:'cell',key:'longsong_hermit_'+i,x:xc,z:H.z,y:y-1,r:3.5,h:5,tags:{culture:'order',types:['religious','dwelling-single']}});});})();

// ---------------------------------------------------------------- the Order's own in the ward: the Printing House (a small Archive), the Hall of Forms
(function(){const B=LS.building('printing-house'),y=LS.baseY(B),H=B.floors*B.storey,a=B.a,b=B.b,yg=minG(B.x,B.z,B.w,B.d);
 ARCH.box('ashlar',B.x,yg-1,B.z,2*a+1.2,y-yg+1.4,2*b+1.2,{col:LSP.granite,top:false,faceHoles:{e:[{u0:b-.5,u1:b+1.9,v0:y-.05,v1:y+1.5}]}});
 ARCH.box('paving',B.x,y-.22,B.z,2*a,.2,2*b,{col:LSP.granite,sides:''});
 const per=Math.PI*(3*(a+b)-Math.sqrt((3*a+b)*(a+3*b))),n=Math.round(per/2.2),E=t=>[B.x+Math.cos(t)*a,B.z+Math.sin(t)*b];
 for(let i=0;i<n;i++){const t0=i/n*Math.PI*2,t1=(i+1)/n*Math.PI*2,tm=(t0+t1)/2,p=E(t0),q=E(t1),nrm=Math.atan2(Math.sin(t0)*a,Math.cos(t0)*b);
  /* (no fin at i 0: it stood in the middle of the east doorway, the as-built run 2026-12-07) */
  if(i)ARCH.box('brick',p[0]+Math.cos(nrm)*.5,y,p[1]+Math.sin(nrm)*.5,1.5,H+.6,.42,{ry:-nrm,col:0xf2ece6});
  // Leave the east entrance bays (|z - B.z| < 1.5 on +x side) open from y..y+3.2 so walkers pass freely through the door!
  const isEastDoor=Math.cos(tm)>.92&&Math.abs((p[1]+q[1])/2-B.z)<1.65;
  if(isEastDoor){
   ARCH.quad('glass',[q[0],y+3.2,q[1]],[p[0],y+3.2,p[1]],[p[0],y+H,p[1]],[q[0],y+H,q[1]],0xdcecf6);
  }else{
   ARCH.quad('wall',[q[0],y,q[1]],[p[0],y,p[1]],[p[0],y+.95,p[1]],[q[0],y+.95,q[1]],LSP.white);
   ARCH.quad('glass',[q[0],y+.95,q[1]],[p[0],y+.95,p[1]],[p[0],y+H,p[1]],[q[0],y+H,q[1]],0xdcecf6);
   LS_WINS.push([(p[0]+q[0])/2,y+1.1,(p[1]+q[1])/2,Math.cos(tm),Math.sin(tm),.75,B.storey-1.4]);
   LS_WINS.push([(p[0]+q[0])/2,y+B.storey+.4,(p[1]+q[1])/2,Math.cos(tm),Math.sin(tm),.75,B.storey-1.0]);
  }
  ARCH.quad('wood',[q[0],y+B.storey-.15,q[1]],[p[0],y+B.storey-.15,p[1]],[p[0],y+B.storey+.15,p[1]],[q[0],y+B.storey+.15,q[1]],LSP.woodDark);}
 {const N=48;for(let i=0;i<N;i++){const p=E(i/N*Math.PI*2),q=E((i+1)/N*Math.PI*2);ARCH.quad('brick',[q[0],y+H,q[1]],[p[0],y+H,p[1]],[p[0],y+H+.6,p[1]],[q[0],y+H+.6,q[1]],0xe0d4cc);
   ARCH.tri('paving',[B.x,y+H+.55,B.z],[q[0],y+H+.55,q[1]],[p[0],y+H+.55,p[1]],ARCH.col(LSP.granite2));
   ARCH.tri('wood',[B.x,y+H+.02,B.z],[p[0],y+H+.02,p[1]],[q[0],y+H+.02,q[1]],ARCH.col(LSP.woodDark));}}
 lsWavyRoof(B.x,y+H+.9,B.z,a+3.2,b+3.2,1.1,7,{thick:.45,rise:.9});
 // the clerestory (glazed with real transparent glass) and the second, raised wavy roof
 {const a2=a*.5,b2=b*.55,N=28;for(let i=0;i<N;i++){const t0=i/N*Math.PI*2,t1=(i+1)/N*Math.PI*2,p=[B.x+Math.cos(t0)*a2,B.z+Math.sin(t0)*b2],q=[B.x+Math.cos(t1)*a2,B.z+Math.sin(t1)*b2];
   ARCH.quad('glass',[q[0],y+H+1.6,q[1]],[p[0],y+H+1.6,p[1]],[p[0],y+H+3.4,p[1]],[q[0],y+H+3.4,q[1]],0xdcecf6);
   if(i%2===0)ARCH.box('brick',p[0],y+H+1.6,p[1],.35,1.8,.35,{col:0xf2ece6});}}
 lsWavyRoof(B.x,y+H+3.5,B.z,a*.5+1.6,b*.55+1.6,.7,5,{thick:.35,rise:.6});
 lsDoor(B.x+a+.3,y,B.z,1,0,2.6,3.4,{curtain:LSP.saffron});})();
// THE SCHOOL (ROOMS.md section 1, the Hall of Forms): undulating brick walls on a whitewashed dado, symmetric convex-bay parabolic
// windows glazed in recessed glass, walkable north & west portals, and a smooth conoid roof meeting the undulating wall top seamlessly!
(function(){const B=LS.building('hall-of-forms'),y=LS.baseY(B),H=B.storey,hw=B.w/2,hd=B.d/2,yg=minG(B.x,B.z,B.w,B.d),amp=.55,wl=5.6;
 const yR=y+H+2.4,eaveY=x=>y+H+.35+.55*Math.sin((x-(B.x-hw))/wl*Math.PI*2);
 const roofUnderAt=(x,z)=>{const t=Math.min(1,Math.abs(z-B.z)/(hd+.9));return lerp(yR-.12,eaveY(x)-.12,t);};
 const nDoorZ=LS.ROOMS.byId['ward.hall-of-forms.hall']?LS.ROOMS.byId['ward.hall-of-forms.hall'].doors[1].x-B.x:5;
 ARCH.box('ashlar',B.x,yg-1,B.z,B.w+1.6,y-yg+1.2,B.d+1.6,{col:LSP.granite,top:false,
  faceHoles:{n:[{u0:(hw+.8)-nDoorZ-1.4,u1:(hw+.8)-nDoorZ+1.4,v0:y-.05,v1:y+1.3}],w:[{u0:hd+.8-1.0,u1:hd+.8+1.0,v0:y-.05,v1:y+1.3}]}});
 const wall=(ax,az,bx,bz,nx,nz,doors)=>{const L=Math.hypot(bx-ax,bz-az),tx=(bx-ax)/L,tz=(bz-az)/L,hwW=.68,ySill=y+1.45,ySpring=y+2.30;
  // Negate sine when running east->west (north wall) so convex crests align with roof crests; place windows on outward convex crests!
  const sgnW=(tx<0||tz<0)?-1:1;
  const off=u=>amp*sgnW*Math.sin(u/wl*Math.PI*2)*Math.min(1,u/2.2,(L-u)/2.2);
  const wins=[];
  for(let k=0;k<Math.ceil(L/wl)+1;k++){const c=wl*(k+(sgnW>0?.25:.75));
   if(c<2.1||c>L-2.1)continue;
   if(off(c)<amp*.55)continue;
   if(!doors.some(d=>Math.abs(c-d[0])<d[1]+hwW+.95))wins.push(c);}
  const raw=[0,L];
  for(let s=.28;s<L-.05;s+=.28)raw.push(s);
  doors.forEach(d=>raw.push(Math.max(0,d[0]-d[1]),Math.min(L,d[0]+d[1])));
  wins.forEach(c=>{for(let j=-4;j<=4;j++)raw.push(c+hwW*(j/4));});
  const cuts=[...new Set(raw.map(v=>Math.round(Math.max(0,Math.min(L,v))*1000)/1000))].sort((a,b)=>a-b);
  const archAt=s=>ySpring+1.55*(1-Math.pow(Math.min(1,Math.abs(s)),1.8));
  const P=(u,yy,d)=>{const o=off(u)+(d||0);return [ax+tx*u+nx*o,yy,az+tz*u+nz*o];};
  const wallTopAt=u=>{const p=P(u,0,0);return roofUnderAt(p[0],p[2])+.06;};
  for(let i=1;i<cuts.length;i++){const u0=cuts[i-1],u1=cuts[i];if(u1-u0<.006)continue;
   const um=(u0+u1)/2,yT0=wallTopAt(u0),yT1=wallTopAt(u1);
   const dr=doors.find(d=>um>d[0]-d[1]+.002&&um<d[0]+d[1]-.002);
   const wn=wins.find(c=>um>c-hwW+.002&&um<c+hwW-.002);
   if(dr){
    ARCH.face('brick',P(u0,y+3.1),P(u1,y+3.1),P(u1,yT1),P(u0,yT0),[nx,0,nz],0xf2ece6);
   }else if(wn!=null){
    const s0=(u0-wn)/hwW,s1=(u1-wn)/hwW,h0=archAt(s0),h1=archAt(s1);
    ARCH.face('wall',P(u0,y),P(u1,y),P(u1,y+1.3),P(u0,y+1.3),[nx,0,nz],LSP.white);
    ARCH.face('brick',P(u0,y+1.3),P(u1,y+1.3),P(u1,ySill),P(u0,ySill),[nx,0,nz],0xf2ece6);
    // Recessed smooth parabolic window glass & deep ashlar/brick reveal collar (never protruding!)
    ARCH.face('glass',P(u0,ySill,-.14),P(u1,ySill,-.14),P(u1,h1,-.14),P(u0,h0,-.14),[nx,0,nz],0xdcecf6);
    ARCH.face('brick',P(u0,h0),P(u1,h1),P(u1,yT1),P(u0,yT0),[nx,0,nz],0xf2ece6);
    ARCH.face('ashlar',P(u0,ySill,.04),P(u1,ySill,.04),P(u1,ySill,-.56),P(u0,ySill,-.56),[0,1,0],LSP.granite);
    ARCH.face('brick',P(u0,h0,-.56),P(u1,h1,-.56),P(u1,h1,.03),P(u0,h0,.03),[0,-1,0],0xe8dfd6);
    // Curved bronze horizontal transom bar nestled right inside the glass plane
    ARCH.face('bronze',P(u0,ySpring-.025,-.11),P(u1,ySpring-.025,-.11),P(u1,ySpring+.025,-.11),P(u0,ySpring+.025,-.11),[nx,0,nz],0x5a4630);
    ARCH.face('bronze',P(u1,ySpring-.025,-.17),P(u0,ySpring-.025,-.17),P(u0,ySpring+.025,-.17),P(u1,ySpring+.025,-.17),[-nx,0,-nz],0x5a4630);
   }else{
    ARCH.face('wall',P(u0,y),P(u1,y),P(u1,y+1.3),P(u0,y+1.3),[nx,0,nz],LSP.white);
    ARCH.face('brick',P(u0,y+1.3),P(u1,y+1.3),P(u1,yT1),P(u0,yT0),[nx,0,nz],0xf2ece6);
   }}
  for(const c of wins){
   // Vertical jamb cheeks at u = c - hwW and u = c + hwW
   ARCH.face('brick',P(c-hwW,ySill,.03),P(c-hwW,ySill,-.56),P(c-hwW,ySpring,-.56),P(c-hwW,ySpring,.03),[tx,0,tz],0xe8dfd6);
   ARCH.face('brick',P(c+hwW,ySill,-.56),P(c+hwW,ySill,.03),P(c+hwW,ySpring,.03),P(c+hwW,ySpring,-.56),[-tx,0,-tz],0xe8dfd6);
   const cx=ax+tx*c+nx*(off(c)-.13),cz=az+tz*c+nz*(off(c)-.13);
   ARCH.box('bronze',cx,ySill,cz,.045,archAt(0)-ySill-.02,.055,{ry:Math.atan2(-tz,tx),col:0x5a4630});
   const wx=ax+tx*c+nx*off(c),wz=az+tz*c+nz*off(c);
   LS_WINS.push([wx,ySill,wz,nx,nz,hwW,archAt(0)-ySill,2]);}
  for(const d of doors){const cx=ax+tx*d[0]+nx*(off(d[0])+.05),cz=az+tz*d[0]+nz*(off(d[0])+.05);
   lsDoorReveal(ax,az,bx,bz,nx,nz,{u0:d[0]-d[1],u1:d[0]+d[1],v0:y,v1:y+3.1,ry:y,depth:1.5},'brick',0xf2ece6);
   lsDoor(cx,y,cz,nx,nz,d[1]*2,3.1,{curtain:LSP.saffron});}
  return off;};
 wall(B.x+hw,B.z-hd,B.x-hw,B.z-hd,0,-1,[[hw-nDoorZ,1.25]]);wall(B.x-hw,B.z+hd,B.x+hw,B.z+hd,0,1,[]);
 wall(B.x+hw,B.z+hd,B.x+hw,B.z-hd,1,0,[]);wall(B.x-hw,B.z-hd,B.x-hw,B.z+hd,-1,0,[[hd,.85]]);
 // the conoid roof: finely subdivided smooth terracotta surface above + warm timber slat soffit underneath + solid eave fascia!
 const NX=Math.ceil(B.w*3),NZ=8;
 for(const sz of [-1,1])for(let i=0;i<NX;i++){
  const x0=B.x-hw-.6+i*(B.w+1.2)/NX,x1=x0+(B.w+1.2)/NX,ey0=eaveY(x0),ey1=eaveY(x1),ez=B.z+sz*(hd+.9);
  for(let j=0;j<NZ;j++){const t0=j/NZ,t1=(j+1)/NZ;
   const p00=[x0,lerp(yR,ey0,t0),lerp(B.z,ez,t0)],p10=[x1,lerp(yR,ey1,t0),lerp(B.z,ez,t0)];
   const p01=[x0,lerp(yR,ey0,t1),lerp(B.z,ez,t1)],p11=[x1,lerp(yR,ey1,t1),lerp(B.z,ez,t1)];
   const u0=(x0-(B.x-hw))/1.6,u1=(x1-(B.x-hw))/1.6,v0=t0*(hd+.9)/1.5,v1=t1*(hd+.9)/1.5;
   if(sz>0)ARCH.quadUV('terra',p00,p01,p11,p10,[u0,v0],[u0,v1],[u1,v1],[u1,v0],0xffffff);
   else ARCH.quadUV('terra',p10,p11,p01,p00,[u1,v0],[u1,v1],[u0,v1],[u0,v0],0xffffff);
   ARCH.face('wood',[p00[0],p00[1]-.12,p00[2]],[p01[0],p01[1]-.12,p01[2]],[p11[0],p11[1]-.12,p11[2]],[p10[0],p10[1]-.12,p10[2]],[0,-1,-sz*.35],LSP.wood);}
  ARCH.face('wood',[x0,ey0-.12,ez],[x1,ey1-.12,ez],[x1,ey1,ez],[x0,ey0,ez],[0,0,sz],LSP.woodDark);}
 for(const sx of [-1,1]){const xe=B.x+sx*(hw+.3),ey=eaveY(xe),a=[xe,ey-.12,B.z-hd-.9],b=[xe,ey-.12,B.z+hd+.9],c=[xe,yR,B.z],K=ARCH.col(0xf2ece6);ARCH.tri('brick',a,b,c,K);ARCH.tri('brick',b,a,c,K);}
 ARCH.box('brick',B.x,yR-.1,B.z,B.w+1.4,.35,.5,{col:0xe0d4cc,bottom:true});})();

// ---------------------------------------------------------------- the Chapterhouse Court (the pilgrims' square inside the gate)
// the chapter house's circular forecourt: the curved wall of carved glyph panels on its two arcs (the avenue's axis
// open), the mosaic course on its coping; the two blue reflecting pools lined in the mosaic; the tea rotunda; the stele
(function(){const C=LS.COURT,y=LS.wardY(C.z),R=C.r;
 ARCH.cyl('paving',C.x,y-.4,C.z,R+1.2,R+1.2,.5,{seg:48,col:LSP.granite});
 for(const [a0,a1] of C.arcs){const N=Math.ceil((a1-a0)*R/1.4);for(let i=0;i<N;i++){const t0=a0+(a1-a0)*i/N,t1=a0+(a1-a0)*(i+1)/N;
   const P=(t,r,yy)=>[C.x+Math.cos(t)*r,yy,C.z+Math.sin(t)*r],L=(t1-t0)*R/4.4,u0=(t0-a0)*R/4.4,Lo=(t1-t0)*(R+.8)/4.4,u0o=(t0-a0)*(R+.8)/4.4;
   // the inner face (to the court) and the outer, both carved; the solid 25 cm granite coping (top, bottom soffit, edges); the mosaic over the inner face
   ARCH.quadUV('glyph',P(t0,R,y),P(t1,R,y),P(t1,R,y+C.wallH),P(t0,R,y+C.wallH),[u0,.5],[u0+L,.5],[u0+L,.5+C.wallH/4.36],[u0,.5+C.wallH/4.36],0xffffff);
   ARCH.quadUV('glyph',P(t1,R+.8,y),P(t0,R+.8,y),P(t0,R+.8,y+C.wallH),P(t1,R+.8,y+C.wallH),[u0o+Lo,.5],[u0o,.5],[u0o,.5+C.wallH/4.36],[u0o+Lo,.5+C.wallH/4.36],0xffffff);
   ARCH.quad('ashlar',P(t0,R-.15,y+C.wallH+.25),P(t1,R-.15,y+C.wallH+.25),P(t1,R+.95,y+C.wallH+.25),P(t0,R+.95,y+C.wallH+.25),LSP.granite);
   ARCH.quad('ashlar',P(t1,R-.15,y+C.wallH),P(t0,R-.15,y+C.wallH),P(t0,R+.95,y+C.wallH),P(t1,R+.95,y+C.wallH),LSP.granite2);
   ARCH.quad('ashlar',P(t0,R-.15,y+C.wallH),P(t1,R-.15,y+C.wallH),P(t1,R-.15,y+C.wallH+.25),P(t0,R-.15,y+C.wallH+.25),LSP.granite);
   ARCH.quad('ashlar',P(t1,R+.95,y+C.wallH),P(t0,R+.95,y+C.wallH),P(t0,R+.95,y+C.wallH+.25),P(t1,R+.95,y+C.wallH+.25),LSP.granite);
   ARCH.quadUV('mosaic',P(t0,R-.02,y+C.wallH-.62),P(t1,R-.02,y+C.wallH-.62),P(t1,R-.02,y+C.wallH),P(t0,R-.02,y+C.wallH),[i*(t1-t0)*R/1.08,0],[(i+1)*(t1-t0)*R/1.08,0],[(i+1)*(t1-t0)*R/1.08,1],[i*(t1-t0)*R/1.08,1],0xffffff);}
  // the wall's ends: granite piers
  for(const t of [a0,a1])ARCH.box('ashlar',C.x+Math.cos(t)*(R+.4),y,C.z+Math.sin(t)*(R+.4),1.3,C.wallH+.6,1.3,{col:LSP.granite,ry:-t});}
 // the reflecting pools: a mosaic kerb, the water (dark blue, glossy)
 C.pools.forEach(Pq=>{ARCH.bandRing('mosaic',Pq.x,y-.05,Pq.z,Pq.r+.3,.5,{seg:32});ARCH.cyl('paving',Pq.x,y+.45,Pq.z,Pq.r+.3,Pq.r+.3,.06,{seg:32,col:LSP.granite});
  });   // (its water: core/water, 89w-ls-water.js)
 // the tea rotunda: eight brick posts, a terracotta cone, a brass ball
 {const Rr=C.rotunda,yr=y;ARCH.cyl('ashlar',Rr.x,yr-.3,Rr.z,Rr.r+.6,Rr.r+.6,.6,{seg:24,col:LSP.granite});
  for(let i=0;i<8;i++){const a=i/8*Math.PI*2;ARCH.cyl('brick',Rr.x+Math.cos(a)*Rr.r,yr+.3,Rr.z+Math.sin(a)*Rr.r,.28,.24,3.2,{seg:8,col:0xf2ece6});}
  ARCH.ring('wood',Rr.x,yr+3.5,Rr.z,Rr.r-.2,.6,.4,{seg:24,col:LSP.woodDark});
  ARCH.cyl('terra',Rr.x,yr+3.9,Rr.z,Rr.r+1.1,.12,3.4,{seg:24,col:0xffffff,bottom:true});ARCH.dome('bronze',Rr.x,yr+7.3,Rr.z,.35,{seg:10,rows:3,col:0xb08a48});
  ARCH.cyl('wood',Rr.x,yr+.3,Rr.z,1.2,1.2,.75,{seg:12,col:LSP.wood});
  REGISTER({name:Rr.name,cls:'building',kind:'rotunda',key:'longsong_tea_rotunda',x:Rr.x,z:Rr.z,y:yr-.5,r:Rr.r+1.4,h:8.5,tags:{culture:'order',types:['tavern']}});}
 // the stele of the vow
 {const S=C.stele;ARCH.box('ashlar',S.x,y-.2,S.z,2.4,.6,1.4,{col:LSP.granite2});ARCH.box('glyph',S.x,y+.4,S.z,1.5,3.4,.5,{col:0xffffff,batter:.15});
  ARCH.box('terra',S.x,y+3.8,S.z,1.9,.4,.9,{col:0xffffff});
  lsDecal(SIGNS.sign('The vow of the Order','Seen, said, inferred. What is held is held, not hidden.'),S.x,y+2.2,S.z-.22,.95,.6,0,-1,{label:S.name});
  REGISTER({name:S.name,cls:'landmark',kind:'stele',key:'longsong_stele',x:S.x,z:S.z,y:y-.5,r:1.6,h:5,tags:{culture:'order',types:['religious']}});}
 REGISTER({name:'The Chapterhouse Court (the glyph wall, the reflecting pools)',cls:'feature',kind:'court',key:'longsong_chapter_court',x:C.x,z:C.z,y:y-1,r:R+1.5,h:C.wallH+2,tags:{culture:'order',types:['religious','park']}});})();

// ---------------------------------------------------------------- outside the wall: the mani wall, the chorten garden
(function(){const M=LS.MANI;
 for(let i=1;i<M.pts.length;i++){const a=M.pts[i-1],b=M.pts[i],L=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.ceil(L/4),ry=Math.atan2(-(b[1]-a[1]),b[0]-a[0]);
  for(let k=0;k<n;k++){const t=(k+.5)/n,x=lerp(a[0],b[0],t),z=lerp(a[1],b[1],t),g=minG(x,z,L/n,M.w);
   ARCH.box('mani',x,g-.4,z,L/n+.04,M.h+.4,M.w,{ry,col:0xffffff,topCol:0xd8d4cc,batter:.15});
   ARCH.box('wall',x,g+M.h,z,L/n+.04,.22,M.w-.2,{ry,col:LSP.white});}}
 // a small chorten at each end
 for(const e of [M.pts[0],M.pts[M.pts.length-1]]){lsChorten(e[0],minG(e[0],e[1],3,3),e[1],.42);}
 REGISTER({name:M.name,cls:'landmark',kind:'mani-wall',key:'longsong_mani_wall',x:(M.pts[0][0]+M.pts[M.pts.length-1][0])/2,z:(M.pts[0][1]+M.pts[M.pts.length-1][1])/2,y:gY(M.pts[1][0],M.pts[1][1])-1.5,r:56,h:9,tags:{culture:'order',types:['religious']}});
 // the chorten garden: rows of small chortens (the Order's dead who are not founders) and the sang burner
 const G=LS.CHORTEN_GARDEN;
 for(let r=0;r<G.rows;r++)for(let k=0;k<G.per;k++){const x=G.x0+12+k*(G.x1-G.x0-18)/(G.per-1),z=G.z0+10+r*(G.z1-G.z0-20)/(G.rows-1);lsChorten(x,minG(x,z,3,3),z,G.s);}
 {const Bn=G.burner,g=gY(Bn.x,Bn.z);ARCH.box('wall',Bn.x,g,Bn.z,1.8,1.6,1.8,{col:LSP.white,batter:.2});ARCH.cyl('wall',Bn.x,g+1.6,Bn.z,.6,.3,1.1,{seg:10,col:LSP.white});
  ARCH.box('dark',Bn.x,g+.5,Bn.z-.91,.6,.5,.02,{col:LSP.black});}
 REGISTER({name:G.name,cls:'feature',kind:'cemetery',key:'longsong_chorten_garden',x:(G.x0+G.x1)/2,z:(G.z0+G.z1)/2,y:gY((G.x0+G.x1)/2,(G.z0+G.z1)/2)-2,r:Math.hypot(G.x1-G.x0,G.z1-G.z0)/2,h:10,tags:{culture:'order',types:['religious','funerary']}});})();

// ---------------------------------------------------------------- the Garden of Held Water (behind the masters' cells)
// the fountain's jets stand in the air, every drop where it was; the held cherry's petals stop as they fall
const HELD=(function(){const G=LS.HELD,T=LS.ROCK.top,F=G.fountain,cx=(G.x0+G.x1)/2,cz=(G.z0+G.z1)/2;
 const gb=Math.min(minG(cx,cz,G.x1-G.x0,G.z1-G.z0),T)-1;ARCH.box('ashlar',cx,gb,cz,G.x1-G.x0,T+.15-gb,G.z1-G.z0,{col:LSP.granite2,topCol:0x6e8a52,batter:.3});
 ARCH.cyl('ashlar',F.x,T,F.z,F.r+.4,F.r+.4,.7,{seg:24,col:LSP.granite,top:false});ARCH.cyl('ashlar',F.x,T+.1,F.z,F.r,F.r,.01,{seg:24,col:0x3a4a5a});   // the basin (its water: 89w)
 ARCH.cyl('ashlar',F.x,T,F.z,.5,.4,1.6,{seg:10,col:LSP.granite2});
 // the held jets: drops along eight arcs, each one still (instanced spheres: they do not move, ever)
 const drops=[];for(let j=0;j<8;j++){const a=j/8*Math.PI*2;for(let k=1;k<26;k++){const t=k/26,r=t*F.r*.92,h=1.6+4*t*(1-t)*2.4;drops.push([F.x+Math.cos(a)*r,T+h,F.z+Math.sin(a)*r]);}}
 for(let k=0;k<14;k++)drops.push([F.x,T+1.6+k*.18,F.z]);
 // the held cherry's petals: in the air under its crown, between the branches and the ground
 const C=G.cherry,pet=[];for(let k=0;k<70;k++){const u=KRAND.unit(KRAND.hash(7301,k,1)),v=KRAND.unit(KRAND.hash(7301,k,2)),w=KRAND.unit(KRAND.hash(7301,k,3));
  pet.push([C.x+(u-.5)*7,T+.6+v*3.4,C.z+(w-.5)*7,KRAND.unit(KRAND.hash(7301,k,4))*6.28]);}
 const gd=new THREE.SphereGeometry(.055,14,10),md=new THREE.MeshStandardMaterial({color:0xd8f0fa,emissive:0x1a3848,emissiveIntensity:.35,roughness:.04,metalness:.08,transparent:true,opacity:.82});
 const im=new THREE.InstancedMesh(gd,md,drops.length),M=new THREE.Matrix4(),Sd=new THREE.Vector3();
 drops.forEach((p,i)=>{const s=.72+.52*((i*7)%5)/4;Sd.set(s,s*1.28,s);M.makeScale(Sd.x,Sd.y,Sd.z);M.setPosition(p[0],p[1],p[2]);im.setMatrixAt(i,M);});
 im.userData.host=true;im.userData.arch=true;im.userData.cls='fixture';im.userData.inspectLabel='The held fountain: every drop where it was';scene.add(im);
 const gp=new THREE.PlaneGeometry(.12,.1),mp=new THREE.MeshLambertMaterial({color:0xf4c8d4,side:THREE.DoubleSide});
 const ip=new THREE.InstancedMesh(gp,mp,pet.length),Q=new THREE.Quaternion(),E=new THREE.Euler(),S=new THREE.Vector3(1,1,1),V=new THREE.Vector3();
 pet.forEach((p,i)=>{E.set(p[3],p[3]*1.7,p[3]*.4);Q.setFromEuler(E);V.set(p[0],p[1],p[2]);M.compose(V,Q,S);ip.setMatrixAt(i,M);});
 ip.userData.host=true;ip.userData.arch=true;ip.userData.cls='fixture';ip.userData.inspectLabel='The held cherry\'s petals, stopped as they fell';scene.add(ip);
 // the held cherry is grown as a real 3D Oidong cherry specimen (sp: 2) via LS.SPECIMEN_TREES (85-ls-farms.js / 55-biome-oidong-trees.js)
 REGISTER({name:G.name+': the held fountain and the held cherry',cls:'feature',kind:'garden',key:'longsong_held_garden',x:cx,z:cz,y:T-1,r:Math.hypot(G.x1-G.x0,G.z1-G.z0)/2,h:9,tags:{culture:'order',types:['park','religious']}});
 return {drops:drops.length,petals:pet.length,cherry:C};})();

// ---------------------------------------------------------------- the chortens, the lamps
LS.CHORTENS.forEach((C,i)=>{const y=minG(C.x,C.z,7*C.s,7*C.s);lsChorten(C.x,y,C.z,C.s);
 REGISTER({name:C.name||'A chorten (a stupa of the Order: white, the gilt rings and the sun and moon)',cls:'building',kind:'chorten',key:'longsong_chorten_'+i,x:C.x,z:C.z,y:y-.5,r:3.6*C.s,h:15*C.s,tags:{culture:'order',types:['religious','funerary']}});});
LS.LAMPS.forEach((L,i)=>lsLamp(L.x,gY(L.x,L.z),L.z));
REGISTER({name:'The Order\'s electric lamps along the avenue (the salvaged generator\'s reach)',cls:'fixture',kind:'light',key:'longsong_lamps',x:0,z:-100,y:-8,r:90,h:12,tags:{culture:'order',lit:true}});

// ---------------------------------------------------------------- the prayer-wheel rows: one instanced drum, turning
// Each wheel turns about its own axis in the vertex shader at its own pace (aSpin); a third stand still (nobody has
// passed). The galleries break cleanly at the ward's processional terrace steps so no bay cantilevers into thin air,
// with posts grounded at both ends and solid lacquered timber & slate undersides!
const WHEELS=(function(){const pos=[];
 const stepZs=LS.WARD.terraces.slice(0,-1).map(T=>T.z1);
 const buildSeg=(x0,z0,x1,z1)=>{
  const L=Math.hypot(x1-x0,z1-z0);if(L<2.2)return;
  const n=Math.max(1,Math.floor(L/.75)),tx=(x1-x0)/L,tz=(z1-z0)/L,ry=Math.atan2(-tz,tx);
  for(let i=0;i<n;i++){const x=x0+tx*(i+.5)*L/n,z=z0+tz*(i+.5)*L/n,y=gY(x,z);pos.push([x,y,z]);ARCH.cyl('bronze',x,y+.5,z,.03,.03,1.1,{seg:4,col:0x6a5232,top:false});}
  const nb=Math.max(1,Math.ceil(L/6));
  for(let b=0;b<nb;b++){const s0=b*L/nb,s1=(b+1)*L/nb,x=x0+tx*(s0+s1)/2,z=z0+tz*(s0+s1)/2;
   const xA=x0+tx*s0,zA=z0+tz*s0,xB=x0+tx*s1,zB=z0+tz*s1;
   const y=Math.max(gY(x,z),Math.min(gY(xA,zA),gY(xB,zB))),gMin=Math.min(y,gY(xA,zA),gY(xB,zB));
   ARCH.box('wood',x,y+2.6,z,s1-s0+.08,.3,1.4,{ry,col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
   ARCH.box('slate',x,y+2.9,z,s1-s0+.12,.25,1.8,{ry,col:0x5a2a22,bottom:true,botCol:LSP.wood});
   if(b===0){const gA=Math.min(y,gY(xA,zA));ARCH.cyl('wood',xA,gA-.3,zA,.11,.10,y+2.65-(gA-.3),{seg:6,col:LSP.wood});}
   {const gB=Math.min(y,gY(xB,zB));ARCH.cyl('wood',xB,gB-.3,zB,.11,.10,y+2.65-(gB-.3),{seg:6,col:LSP.wood});}
   ARCH.box('ashlar',x,gMin-.35,z,s1-s0+.06,y+.42-(gMin-.35),.7,{ry,col:LSP.granite,bottom:true});
   ARCH.box('wood',x,y+.42,z,s1-s0+.05,.1,.55,{ry,col:LSP.woodDark,bottom:true});
   ARCH.box('wood',x,y+1.5,z,s1-s0+.05,.1,.55,{ry,col:LSP.woodDark,bottom:true});}
 };
 LS.WHEELS.forEach(W=>{
  if(Math.abs(W.x0-W.x1)<.1&&Math.abs(W.x0)<20){
   // Split avenue rows cleanly around each terrace retaining step [sz - 5.0 .. sz + 5.0]
   const loZ=Math.min(W.z0,W.z1),hiZ=Math.max(W.z0,W.z1);
   let cur=loZ;
   for(const sz of stepZs){
    if(sz-5.0>cur+2.2&&sz-5.0<hiZ)buildSeg(W.x0,cur,W.x1,sz-5.0);
    if(sz+5.0>cur)cur=Math.min(hiZ,sz+5.0);
   }
   if(hiZ-cur>2.2)buildSeg(W.x0,cur,W.x1,hiZ);
  }else buildSeg(W.x0,W.z0,W.x1,W.z1);
 });
 const g=new THREE.CylinderGeometry(.24,.24,.8,14,1);g.translate(0,1.05,0);
 // the painted band: a gold ring top and bottom, the mantra in the Order's blue on red
 const c=document.createElement('canvas');c.width=256;c.height=64;const x=c.getContext('2d');x.fillStyle='#8e2f24';x.fillRect(0,0,256,64);
 x.fillStyle='#d8b048';x.fillRect(0,0,256,9);x.fillRect(0,55,256,9);for(let i=0;i<8;i++)SIGNS.glyph(x,16+i*32,32,26,KRAND.hash(41,i),'#e8d8a8',2);
 const t=new THREE.CanvasTexture(c);t.encoding=THREE.sRGBEncoding;
 // the library's repousse band (patterns/order/prayer-wheel, delivered 2026-10-19) when packed; the painted canvas else
 const WL=(typeof KMAT!=='undefined'&&KMAT.mode==='lib')?KMAT.packed('longsong','wheel'):null,WT=WL?KMAT.textures(WL,{aniso:8}):null;
 const m=WT?new THREE.MeshStandardMaterial({map:WT.map,normalMap:WT.normalMap||null,roughnessMap:WT.roughnessMap||null,roughness:.5,metalness:.55}):new THREE.MeshLambertMaterial({map:t});
 if(WT&&WT.map){WT.map.wrapS=THREE.RepeatWrapping;}
 const spin=new Float32Array(pos.length);for(let i=0;i<pos.length;i++)spin[i]=LS.wheelSpin(i);   // the plan's (40): data, not the shader's
 m.onBeforeCompile=sh=>{sh.uniforms.uT={value:0};m.userData.sh=sh;
  sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nuniform float uT;attribute float aSpin;')
   .replace('#include <begin_vertex>','#include <begin_vertex>\n{float a=uT*aSpin;float c=cos(a),s=sin(a);transformed.xz=mat2(c,-s,s,c)*transformed.xz;}');};
 m.customProgramCacheKey=()=>'ls-wheels'+(WT?'-lib':'');
 const im=new THREE.InstancedMesh(g,m,pos.length),M=new THREE.Matrix4();
 pos.forEach((p,i)=>{M.makeTranslation(p[0],p[1],p[2]);im.setMatrixAt(i,M);});
 g.setAttribute('aSpin',new THREE.InstancedBufferAttribute(spin,1));
 im.userData.arch=true;im.userData.host=true;im.userData.inspectLabel='A prayer wheel of the drum rows (turned by every pilgrim who passes)';im.userData.cls='fixture';
 scene.add(im);TICKS.push((dt,t)=>{if(m.userData.sh)m.userData.sh.uniforms.uT.value=t;});
 LS.WHEELS.forEach((W,i)=>REGISTER({name:'A row of prayer wheels under its gallery',cls:'fixture',kind:'prayer-wheels',key:'longsong_wheels_'+i,x:(W.x0+W.x1)/2,z:(W.z0+W.z1)/2,y:gY((W.x0+W.x1)/2,(W.z0+W.z1)/2)-1,r:Math.hypot(W.x1-W.x0,W.z1-W.z0)/2,h:5,tags:{culture:'order',types:['religious']}}));
 return {mesh:im,count:pos.length};})();

// ---------------------------------------------------------------- the prayer flags: strings of five colours, fluttering
const FLAGS=(function(){const pos=[],col=[],ph=[],idx=[],C=[0x2e5aa8,0xf0ece0,0xb83a2a,0x3a8a4a,0xe0b030].map(h=>new THREE.Color(h).convertSRGBToLinear());
 const end=e=>e[3]==='pole'?[e[0],gY(e[0],e[2])+e[1],e[2]]:[e[0],e[1],e[2]];
 LS.FLAGS.forEach((F,fi)=>{const a=end(F.a),b=end(F.b);
  for(const e of [F.a,F.b])if(e[3]==='pole'){const y=gY(e[0],e[2]);ARCH.cyl('wood',e[0],y,e[2],.09,.06,e[1]+.3,{seg:5,col:LSP.woodDark});}
  const L=Math.hypot(b[0]-a[0],b[1]-a[1],b[2]-a[2]),n=Math.floor(L/.62),sag=L*.06;
  for(let i=0;i<n;i++){const t=(i+.5)/n,x=lerp(a[0],b[0],t),z=lerp(a[2],b[2],t),y=lerp(a[1],b[1],t)-sag*4*t*(1-t),cc=C[i%5],o=pos.length/3;
   const dx=(b[0]-a[0])/L*.22,dz=(b[2]-a[2])/L*.22;
   pos.push(x-dx,y,z-dz, x+dx,y,z+dz, x+dx,y-.5,z+dz, x-dx,y-.5,z-dz);for(let k=0;k<4;k++){col.push(cc.r,cc.g,cc.b);ph.push(k<2?0:1);}
   idx.push(o,o+1,o+2,o,o+2,o+3);}});
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('color',new THREE.Float32BufferAttribute(col,3));
 g.setAttribute('aLow',new THREE.Float32BufferAttribute(ph,1));g.setIndex(idx);g.computeVertexNormals();
 const m=new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide});
 m.onBeforeCompile=sh=>{sh.uniforms.uT={value:0};m.userData.sh=sh;sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nuniform float uT;attribute float aLow;')
  .replace('#include <begin_vertex>','#include <begin_vertex>\n{float w=sin(uT*3.1+position.x*.7+position.z*.5)*.5+.5;transformed.x+=aLow*(.12+.16*w);transformed.z+=aLow*.18*sin(uT*2.3+position.x*.4);}');};
 m.customProgramCacheKey=()=>'ls-flags';
 const mesh=new THREE.Mesh(g,m);mesh.userData.arch=true;mesh.userData.host=true;mesh.userData.inspectLabel='Prayer flags (the five colours)';mesh.userData.cls='fixture';scene.add(mesh);
 TICKS.push((dt,t)=>{if(m.userData.sh)m.userData.sh.uniforms.uT.value=t;});
 return {mesh,count:pos.length/12};})();

// ---------------------------------------------------------------- the monastery's own checks (verify.py --assert; 99-host-take.js calls them)
const MCHK={
 // every building in the plan is a core/tags record of the Order, of the building class
 records(L){const T=KTAGS.page||(BIO.tagReg&&BIO.tagReg());const miss=L.filter(B=>{const r=T&&T.query?T.query({key:'longsong_'+B.id}):null;return !r||!r.length||r[0]['class']!=='building'||!r[0].tags||r[0].tags.culture!=='order';});
  return{ok:L.length>20&&!miss.length,detail:L.length+' buildings in the plan'+(miss.length?'; not recorded as the Order\'s buildings: '+miss.slice(0,4).map(B=>B.id).join(', '):'; every one a core/tags record (building, culture order)')};},
 // no earth: nothing of the Sahelian earth vocabulary in the plan or the kit's materials (the owner's rule)
 noEarth(B,mats){const bad=B.filter(b=>/banco|rammed|adobe|toron|laterite|mud/i.test(b.name+' '+(b.note||''))).map(b=>b.id).concat(mats.filter(k=>/earth|banco|adobe|rammed/i.test(k)));
  return{ok:!bad.length,detail:bad.length?'earth in: '+bad.join(', '):'stone and lime only: '+mats.length+' materials ('+mats.join(', ')+')'};},
 // the faces: the White Palace's base and the Red Palace face north (toward the sun: their windows on the north side)
 facing(){const B=LS.building('red-palace'),W=LS.building('white-palace');return{ok:W.base0.z0<W.z-W.d/2&&B.z>W.z&&LS.WALL.gates[0].side==='n',detail:'the base\'s face at z '+W.base0.z0+', the Red Palace behind and above at z '+B.z+'; the Great Gate in the '+LS.WALL.gates[0].side+' wall'};},
 // the climb is the rank: each step of the processional route higher than the one before
 climb(){const Y=[LS.wardY(-190),LS.wardY(-100),LS.wardY(-10),LS.baseY(LS.building('lower-gate')),LS.topY(LS.building('white-palace')),LS.topY(LS.building('red-palace'))];
  const ok=Y.every((y,i)=>i===0||y>Y[i-1]);return{ok,detail:'gate '+Y[0]+' → ward '+Y[1]+' → stair\'s foot '+Y[2]+' → Lower Gate '+Y[3]+' → White Palace '+Y[4].toFixed(1)+' → Red Palace '+Y[5].toFixed(1)};}};
function monasteryChecks(add){add('every building a core/tags record of the Order',MCHK.records(LS.BUILDINGS));
 add('stone and lime: no earth construction',MCHK.noEarth(LS.BUILDINGS,Object.keys(ARCH.A)));
 add('the monastery faces north, to the sun',MCHK.facing());
 add('the climb is the rank (each threshold higher)',MCHK.climb());
 if(typeof farmChecks==='function')farmChecks(add);
 if(typeof waterChecks==='function')waterChecks(add);
 if(typeof interiorChecks==='function')interiorChecks(add);
 if(typeof nightChecks==='function')nightChecks(add);
 if(typeof peopleChecks==='function')peopleChecks(add);
 if(typeof figureChecks==='function')figureChecks(add);
 if(typeof festivalChecks==='function')festivalChecks(add);
 if(typeof vaultChecks==='function')vaultChecks(add);}
function monasteryNegatives(add){add('a building recorded as an Ancients one',MCHK.records(LS.BUILDINGS.concat([{id:'not-recorded'}])));
 add('a rammed-earth granary',MCHK.noEarth([{id:'x',name:'a rammed-earth granary'}],['wall']));
 add('the Red Palace given one storey (below the White)',(function(){const r=LS.building('red-palace'),f=r.floors;r.floors=1;const o=MCHK.climb();r.floors=f;return o;})());
 if(typeof farmNegatives==='function')farmNegatives(add);
 if(typeof waterNegatives==='function')waterNegatives(add);
 if(typeof interiorNegatives==='function')interiorNegatives(add);
 if(typeof nightNegatives==='function')nightNegatives(add);
 if(typeof peopleNegatives==='function')peopleNegatives(add);
 if(typeof figureNegatives==='function')figureNegatives(add);
 if(typeof festivalNegatives==='function')festivalNegatives(add);
 if(typeof vaultNegatives==='function')vaultNegatives(add);}
_mark('monastery');
