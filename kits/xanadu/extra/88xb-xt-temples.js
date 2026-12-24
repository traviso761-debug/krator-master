/* ================================================================= XANADU: modular temples, the frame and the defs (PLAN-MODULAR-TEMPLES.md)
   [draw]. xtDraw(T) draws a temple record (88w, XTEMPLE.temple) in the running def's frame: the platform and the way up, the
   masses (each a battered block, a lower one run into its taller neighbour so the batter leaves no gap between them), their
   roofs, the crown on the sanctum, the front, the flankers, every window slot, the approach. The parts are 88x's (XT_DRAW).
   The defs xa_temple_chapel and xa_temple_town take o.seed (else o.v mapped to a seed by KMODHOUSE.seedFor), o.order (an XORDER
   key), o.site ('town' | 'qiblai'), o.plan, o.crown (a crown part, where the rules allow it), o.id, o.world, or o.temple (a
   record, an edit of one). The record rides on the
   group (G.userData.xtemple) for an exporter. The lot is centred on the def's origin; the def's w x d is the largest lot.
   The dress: the lower masses in the skin's colour, the sanctum (the upper block) in the Order's colour (the kit's red with no
   Order), its bands and cloth the Order's. In the tower plan the shaft is the skin's and its top room the Order's.
   Solid: the hollow walls and the rooms' furniture are step T3. Seeds 36101-36199. */
const XT_TRIM={saffron:XPAL.saffron,orderblue:0x2e5a9c,red:XPAL.red,white:XPAL.white,gold:XPAL.gold[0]};
/* the marble and the red sandstone as battered blocks, where the page has the citadel's materials (78m); else dressed stone, tinted */
if(typeof MAT!=='undefined'&&MAT.xMarW&&MAT.xSandR&&!KIT.items.xBatM96)for(const e of[[96,XBAT96],[92,XBAT92],[86,XBAT86],[80,XBAT80]]){kdef('xBatM'+e[0],e[1],MAT.xMarW);kdef('xBatR'+e[0],e[1],MAT.xSandR);}
const XT_SKIN={wash:{kind:'wash',c:XPAL.wash},earth:{kind:'earth',c:XPAL.earth},sandstone:{kind:'dressed',pre:'xBatR',c:[0xf0b890,0xe8a880,0xf4c09a],c0:[0xdc8a5c,0xd27c4e,0xe29a6a]},
 marble:{kind:'dressed',pre:'xBatM',c:[0xffffff,0xf6f2ea],c0:[0xfaf7f0,0xf4f0e6]},tile:{kind:'box',item:'xMosBB',lift:.8},wave:{kind:'box',item:'xChevronB',lift:.4}};
function xtCols(T){const S=T.style,O=XORDER.get(S.order),ord=S.site==='order',qib=(S.site==='qiblai'||ord)&&typeof qnCube==='function',sk=XT_SKIN[S.skin]||XT_SKIN.wash,W=xC(XPAL.white);
 const hallHex=O?O.wall:xPick(XPAL.redwall),bandHex=O?O.band:xPick(XPAL.maroon),trimHex=O?XT_TRIM[O.trim]:xPick([XPAL.blue,XPAL.saffron,XPAL.turquoise]);
 const pre=sk.pre&&KIT.items[sk.pre+'96']?sk.pre:null;
 /* in Qiblai the kit's grammar (kits/qiblai 89q0, read in place): crisp cubes washed in the Order's colour, white string courses */
 /* the Orders' colours are pigments on plaster, not enamel: a fifth of an earth grey in the walls, a tenth in the sanctum */
 const EARTH=xC(0x8c7c6a);
 /* the Order's own houses (site 'order': Longsong, the chapterhouses) are the same crisp cubes whitewashed, on a granite plinth, the
    Order's colour kept for the inside and its blue for the bands and the cone; the wheel and deer is Qiblai's alone */
 return{qib,ord,emblem:S.site==='qiblai',pre,wall:ord?xC(0xf1ece0).lerp(EARTH,.06):qib?xC(hallHex).lerp(EARTH,.2):sk.c?xC(xPick(pre?sk.c:sk.c0||sk.c)):xC(hallHex).lerp(W,sk.lift),hall:xC(hallHex).lerp(EARTH,.1),band:xC(bandHex),trim:xC(trimHex),gold:xC(xPick(XPAL.gold)),
  stone:xC(xPick(XPAL.stone)),tim:xC(xPick(XPAL.timber)),dark:xC(xPick(XPAL.dark)),cloth:xC(O?O.wall:xPick(XPAL.cloth)),roof:xC(bandHex),
  dome:xC(O?O.wall:xPick(XPAL.tile)),white:W,cone:ord?xC(0x2e5a9c):xC(0x6a7886),kind:sk.kind,item:sk.item||null,hallKind:sk.kind==='box'?'box':'wash',
  drumItem:sk.kind==='earth'?'xDrumE':sk.kind==='dressed'?'xDrumS':sk.kind==='box'?'xDrumT':'xDrumW'};}
/* a mass as stages bottom up: [{y0, h, w, d, k}]; its plan [w, d] at a height above its foot */
function xtStages(w,d,levels,batter){const out=[];let y=0,ww=w,dd=d;for(const h of levels){const k=batter==='qib'?qnBatK(ww,h,dd):batter?xnBatterK(ww,h,dd):1;out.push({y0:y,h,w:ww,d:dd,k});y+=h;ww*=k;dd*=k;}return out;}
function xtAtH(st,yr){let s=st[0];for(const q of st)if(yr>=q.y0)s=q;const g=1-(1-s.k)*Math.max(0,Math.min(1,(yr-s.y0)/s.h));return[s.w*g,s.d*g];}
/* the masses laid out for drawing: a lower mass that stands against a taller one is run into it by what the two batters open */
function xtLayout(T,col){const F=T.frame,P=F.plinth,bat=col.qib?'qib':col.kind!=='box';
 const Q=F.masses.map(m=>({m,id:m.id,x0:m.cx-m.w/2,x1:m.cx+m.w/2,z0:m.cz-m.d/2,z1:m.cz+m.d/2,y:P+m.y,top:P+m.y+m.h,st:xtStages(m.w,m.d,m.levels,bat)}));
 Q.forEach((A,ia)=>{const e=[0,0,0,0],aTop=xtAtH(A.st,A.m.h);   /* -x, +x, -z, +z */
  Q.forEach((B,ib)=>{if(B===A||!(B.y<A.top-.05&&A.y<B.top-.05))return;
   if(!(B.top>A.top+.05||(Math.abs(B.top-A.top)<=.05&&ib<ia)))return;
   const bAt=xtAtH(B.st,Math.min(A.top,B.top)-B.y),ex=(A.m.w-aTop[0])/2+(B.m.w-bAt[0])/2+.12,ez=(A.m.d-aTop[1])/2+(B.m.d-bAt[1])/2+.12;
   if(Math.min(A.z1,B.z1)-Math.max(A.z0,B.z0)>.3){if(Math.abs(A.x1-B.x0)<.06)e[1]=Math.max(e[1],ex);if(Math.abs(A.x0-B.x1)<.06)e[0]=Math.max(e[0],ex);}
   if(Math.min(A.x1,B.x1)-Math.max(A.x0,B.x0)>.3){if(Math.abs(A.z1-B.z0)<.06)e[3]=Math.max(e[3],ez);if(Math.abs(A.z0-B.z1)<.06)e[2]=Math.max(e[2],ez);}});
  A.cx=(A.x0-e[0]+A.x1+e[1])/2;A.cz=(A.z0-e[2]+A.z1+e[3])/2;A.w=A.x1-A.x0+e[0]+e[1];A.d=A.z1-A.z0+e[2]+e[3];
  A.ds=xtStages(A.w,A.d,A.m.levels,bat);const t=xtAtH(A.ds,A.m.h);A.tw=t[0];A.td=t[1];});
 return Q;}
const XT_ROOM={sanctum:'the sanctum',nave:'the nave',porch:'the gate hall','side.a':'a side room','side.b':'a side room',stair:'the stair',lower:'the lower tier'};
/* G3 hollow exterior wall box: four outer walls of thickness t enclosing a room, gapped at openings [{face, u0, u1, y0, y1}].
   face: '+z' | '-z' | '+x' | '-x'; u is x for ±z faces, z for ±x faces; y0/y1 relative to box floor y. */
function xtHollowBox(cx,y,cz,w,h,d,t,c,item,openings){
 const ops=openings||[],wall=(face,u0,u1,pos)=>{
  const list=ops.filter(o=>o.face===face).sort((a,b)=>a.u0-b.u0);
  const put=(a,b,yy,hh)=>{if(b-a<.03||hh<.03)return;
   if(face==='+z'||face==='-z')vB(item,(a+b)/2,y+yy,pos,b-a,hh,t,0,c);
   else vB(item,pos,y+yy,(a+b)/2,t,hh,b-a,0,c);};
  let cur=u0;
  for(const o of list){const oa=Math.max(u0,o.u0),ob=Math.min(u1,o.u1);if(ob<=oa)continue;
   if(oa>cur)put(cur,oa,0,h);
   const oy0=Math.max(0,o.y0==null?0:o.y0),oy1=Math.min(h,o.y1==null?h:o.y1);
   if(oy0>0)put(oa,ob,0,oy0);
   if(oy1<h)put(oa,ob,oy1,h-oy1);
   cur=Math.max(cur,ob);}
  if(cur<u1)put(cur,u1,0,h);};
 wall('+z',cx-w/2,cx+w/2,cz+d/2-t/2);
 wall('-z',cx-w/2,cx+w/2,cz-d/2+t/2);
 wall('+x',cz-d/2+t,cz+d/2-t,cx+w/2-t/2);
 wall('-x',cz-d/2+t,cz+d/2-t,cx-w/2+t/2);}
/* one mass: its levels, each starting where the last one's batter ended. The sanctum takes the Order's colour (a tower's shaft
   only in its top room); a tiled skin draws a plumb box on a stone course. With o.hollow (G3), the ground-level nave, sanctum
   and porch draw four walls cut open at their doors, portals and (for the Iridescent Order) the Light Wall. */
function xtMass(T,A,col,o,H){const tower=T.frame.kind==='tower',n=A.ds.length,hollow=!!(o&&o.hollow&&H);
 xtReg(XT_ROOM[A.id]||A.id,A.cx,A.cz,Math.max(A.w,A.d)/2,A.top);
 A.ds.forEach((s,i)=>{const hall=A.id==='sanctum'&&(!tower||i===n-1),c=hall?col.hall:col.wall,y=A.y+s.y0;
  if(hollow&&i===0&&(A.id==='nave'||A.id==='sanctum'||A.id==='porch')){
   const t=0.7,ops=[],dw=H.door.w,dh=H.door.h,pw=H.portal.w,ph=H.portal.h;
   if(A.id==='porch'){
    const wP=Math.max(dw+0.8,2.8),hP=Math.max(dh+0.3,3.4);
    ops.push({face:'+z',u0:-wP/2,u1:wP/2,y0:0,y1:hP},{face:'-z',u0:-wP/2,u1:wP/2,y0:0,y1:hP});
    vB('vStone',A.cx,y-.06,A.cz,s.w-.2,.06,s.d-.2,0,col.stone);
   }else if(A.id==='nave'){
    ops.push({face:'+z',u0:-dw/2-0.15,u1:dw/2+0.15,y0:0,y1:dh+0.15},{face:'-z',u0:-pw/2-0.15,u1:pw/2+0.15,y0:0,y1:ph+0.15});
    if(T.slots.show==='lightwall'){
     const lz0=A.m.cz-A.m.d/2+1.2,lz1=A.m.cz+A.m.d/2-1.2;
     ops.push({face:'+x',u0:lz0,u1:lz1,y0:1.3,y1:s.h-1.1});}
   }else if(A.id==='sanctum'){
    ops.push({face:'+z',u0:-pw/2-0.15,u1:pw/2+0.15,y0:0,y1:ph+0.15});}
   xtHollowBox(A.cx,y,A.cz,s.w,s.h,s.d,t,c,col.kind==='box'?col.item:'xWashB',ops);
   if(i<n-1)vB(XT_MATTE,A.cx,y+s.h-.07,A.cz,s.w*s.k+.06,.09,s.d*s.k+.06,0,col.qib?col.white:xC(XPAL.black));
   return;}
  if(col.qib){qnCube(A.cx,y,A.cz,s.w,s.h,s.d,0,c,'wash');if(i<n-1)vB(XT_MATTE,A.cx,y+s.h-.07,A.cz,s.w*s.k+.06,.09,s.d*s.k+.06,0,col.white);return;}
  if(col.kind==='box'){vB(col.item,A.cx,y,A.cz,s.w,s.h,s.d,0,c);if(i===0)vB('vStone',A.cx,y,A.cz,s.w+.14,.55,s.d+.14,0,col.stone);}
  else if(col.pre&&!hall)kput(col.pre+Math.round(s.k*100),[A.cx,y,A.cz],null,[s.w,s.h,s.d],c);
  else xnWall(A.cx,y,A.cz,s.w,s.h,s.d,0,c,hall?'wash':col.kind);
  /* the stair beside a shaft: a slit a level on its outer face */
  if(A.id==='stair'&&i===0)for(let yy=A.y+2.2;yy<A.top-1.2;yy+=3.1){const sx=A.m.cx>0?1:-1,at=xtAtH(A.ds,yy-A.y);vnWin(A.cx+sx*at[0]/2,yy,A.cz,sx*Math.PI/2,.4,.9,'glass',XT_MATTE,col.trim);}
  if(i<n-1)vB(XT_MATTE,A.cx,y+s.h-.08,A.cz,s.w*s.k+.06,.1,s.d*s.k+.06,0,xC(XPAL.black));});}
/* the roofs of everything but the sanctum (its crown is 88x's) */
function xtRoofs(T,Q,col){const S=T.slots,F=T.frame;
 for(const A of Q){const y=A.top,w=A.tw,d=A.td;if(A.id==='sanctum')continue;
  if(A.id==='nave'){const part=S['crown.nave'],band=S['nave.band'],o={parapet:.6};
   if(part==='banded'||band==='kemar'){o.band=col.band;o.gold=part==='banded';}
   else if(band==='script')xvFr(A.cx,y-.8,A.cz,w+.14,.6,d+.14,0);else if(band==='paint')vB(XT_MATTE,A.cx,y-.55,A.cz,w+.12,.4,d+.12,0,col.trim);
   if(part==='crenel'){o.parapet=false;xtFlatRoof(A.cx,y,A.cz,w,d,0,col.wall,o);xnCrenel(A.cx,y+.35,A.cz,w+.24,d+.24,0,1.2,col.wall);}
   else xtFlatRoof(A.cx,y,A.cz,w,d,0,col.wall,o);
   if(part==='giltlow'){const gw=Math.min(w*.4,5),gd=Math.min(d*.3,4),gz=A.cz+d*.12;xtReg('lesser gilt roof',A.cx,gz,gw/2,y+3);
    vB(XT_MATTE,A.cx,y+.35,gz,gw-.5,.9,gd-.5,0,col.hall);xnGiltRoof(A.cx,y+1.25,gz,gw,gd,0,{frame:0,rise:.9,over:.7,noStair:true});}
   if(part==='chhatris')for(const s of[-1,1]){const x=A.cx+s*(w/2-1.1),z=A.cz+d/2-1.1;xtReg('corner chhatri',x,z,.8,y+3);xnChhatri(x,y+.35,z,.6,1.9,col.stone,col.dome,6);}}
  else if(A.id==='lower'){   /* the terrace round the upper block: its parapet open where the flight lands */
   const o={parapet:false};if(S['lower.band']){o.band=col.band;o.gold=true;}
   xtFlatRoof(A.cx,y,A.cz,w,d,0,col.wall,o);const py=y+.35,t=.3,fw=F.flight.w/2+.35,side=(w+.24)/2-fw;
   vB('xWashB',A.cx,py,A.cz-d/2-.12+t/2,w+.24,.9,t,0,col.wall);
   for(const s of[-1,1]){vB('xWashB',A.cx+s*((w+.24)/2-t/2),py,A.cz,t,.9,d+.24,0,col.wall);
    if(side>.3)vB('xWashB',A.cx+s*(fw+side/2),py,A.cz+d/2+.12-t/2,side,.9,t,0,col.wall);}}
  else xtFlatRoof(A.cx,y,A.cz,w,d,0,col.wall,{parapet:.45});}}
/* the platform under the whole temple and the way up it: steps, or the stacked plan's flight from the ground to its terrace */
function xtApproach(T,Q,col,o){const F=T.frame,P=F.plinth,S=T.slots,fp=XTEMPLE.PARTS[S.front],proj=F.flight?0:(fp?fp.proj:0);
 let z0=Infinity;for(const A of Q)z0=Math.min(z0,A.z0);z0-=.6;const z1=F.front+proj+.5,W=F.span+1.2,nave=Q.find(A=>A.id==='nave');
 xnWall(0,0,(z0+z1)/2,W,P,z1-z0,0,col.stone,'dressed');vB('vStone',0,P-.14,(z0+z1)/2,W*.985+.2,.14,(z1-z0)*.985+.2,0,col.stone.clone().multiplyScalar(1.08));
 const sw=F.flight?F.flight.w:Math.min(5,Math.max(2.2,nave.m.w*.42));let foot;
 if(F.flight){const rise=F.flight.rise,n=Math.max(2,Math.round(rise/.17));foot=F.front+n*.34-.35;xtReg('the flight',0,(foot+F.front)/2,sw/2+.5,rise+1);
  xnFlight(0,0,foot,0,sw,rise,'vStone',col.stone);
  /* its cheeks: three stepped blocks a side */
  for(const s of[-1,1])for(let i=0;i<3;i++){const L=(foot-F.front)/3,zc=foot-L*(i+.5);vB('xWashB',s*(sw/2+.3),0,zc,.6,rise*(i+1)/3+.55,L+.02,0,col.wall);}}
 else{const n=Math.max(2,Math.round(P/.17));foot=z1+n*.34-.05;xtReg('the steps',0,(foot+z1)/2,sw/2,P);xnFlight(0,0,foot,0,sw,P,'vStone',col.stone);}
 /* the dress of the approach, by the record's slots */
 const E=Q.find(A=>A.id==='porch')||nave,half=S.front==='arcade'?99:S.front==='portico'?Math.min(E.m.w-1.2,T.wealth==='temple'?11:6.5)/2:S.front==='pishtaq'?E.m.w*.31:S.front==='pargate'?3.8:2.2;
 if(S['approach.wheels']&&!F.flight){const seg=E.m.w/2-.4-(half+.5);
  if(seg>=1.6)for(const s of[-1,1]){xtReg('prayer drums',s*(half+.5+seg/2),F.entry+.4,seg/2,P+2);xnXDDrums(s*(half+.5+seg/2),P,F.entry+.02,0,seg,Math.max(2,Math.round(seg/.75)));}
  else if(nave!==E){const sg=(nave.m.w-E.m.w)/2-.6;if(sg>=1.6)for(const s of[-1,1]){const x=s*(E.m.w/2+.3+sg/2);xtReg('prayer drums',x,nave.z1+.4,sg/2,P+2);xnXDDrums(x,P,nave.z1+.02,0,sg,Math.max(2,Math.round(sg/.75)));}}}
 if(S['approach.wheels']&&F.flight){const seg=(F.span-F.flight.w)/2-1.6;if(seg>=1.6)for(const s of[-1,1]){const x=s*(F.flight.w/2+.9+seg/2);xtReg('prayer drums',x,F.front+.4,seg/2,P+2);xnXDDrums(x,P,F.front+.02,0,seg,Math.max(2,Math.round(seg/.75)));}}
 if(S['approach.shrines'])for(const s of[-1,1]){xtReg(col.qib?'chorten':'wayside shrine',s*(sw/2+2.2),foot-.6,1.2,3.4);if(col.qib)qnChorten(s*(sw/2+2.2),0,foot-.6,.45);else xnShrine(s*(sw/2+2.2),0,foot-.6,.85);}
 /* the court before the nave: a walk of arches along each range, the nave's own door, and the Order's ground between them */
 if(F.court){const cw=F.court.w,cd=F.court.d,cz=F.court.z0+cd/2,O=XORDER.get(T.style.order),ah=3.3,n=Math.max(3,Math.round((cd-.6)/2.6));xtReg('the court',0,cz,Math.max(cw,cd)/2,P+ah+1);
  for(const s of[-1,1]){xnArcade(s*(cw/2-2.0),P,cz,-s*Math.PI/2,cd-.6,ah,n,'xArchW',col.wall,.5,{open:true});vB('xWashB',s*(cw/2-1.0),P+ah+.16,cz,2.3,.28,cd-.4,0,col.wall);}
  if(o&&o.hollow){const dw=T.wealth==='great'?2.6:2.0;for(const s of[-1,1])vB(XT_MATTE,s*(dw/2+.16),P,nave.z1+.02,.28,3.4,.78,0,col.trim);vB(XT_MATTE,0,P+3.2,nave.z1+.02,dw+.6,.28,.82,0,col.trim);}
  else vnDoor(0,P,nave.z1+.02,0,T.wealth==='great'?2.6:2.0,3.2,XT_MATTE,col.trim,col.dark,false);
  if(O&&O.key==='green'){for(const s of[-1,1])for(let r=0;r<3;r++){const x=s*(1.6+r*1.5);if(Math.abs(x)>cw/2-2.8)continue;for(let v=1;v<cd-1;v+=.9)kput('xLeaf',[x+(rng()-.5)*.2,P+.3,F.court.z0+v],null,[.5,.42,.5],xC(xPick(XPAL.leaf)).multiplyScalar(.75));}
   vB('xWaterB',0,P+.02,cz,.3,.05,cd-.4,0,xC(XPAL.water));}
  else if(O&&O.key==='white'){const pw=Math.min(6,cw-6.5),pd=Math.min(5,cd-4);xnPool(0,P,cz,pw,pd,0,col.stone);
   for(let k=0;k<7;k++){const a=k*2.4,r=.5+.22*k;const lx=Math.cos(a)*Math.min(r,pw/2-.4),lz=cz+Math.sin(a)*Math.min(r,pd/2-.4);kput('xDisc',[lx,P+.3,lz],null,[.22,.02,.22],xC(0x3f7a34));kput('xConeW',[lx,P+.31,lz],null,[.09,.16,.09],col.white);}}
  else{xtReg('flag mast',0,cz,.5,P+7);xnFlagpole(0,P,cz,6.5,col.cloth);}}
 if(S['approach.banners'])for(const s of[-1,1]){xtReg('banner pole',s*(sw/2+.9),foot+.2,.4,5);xnFlagpole(s*(sw/2+.9),0,foot+.2,4.6,col.cloth);}
 if(S['approach.pool']){const big=T.wealth!=='chapel',gr=T.wealth==='great',pw=gr?Math.min(16,T.lot.w-10):big?4.2:2.4,pd=gr?3.2:big?2.2:1.2,pz=foot+pd/2+.7;xtReg('pool',0,pz,pw/2,.4);xnPool(0,0,pz,pw,pd,0,col.stone);}
 if(S['approach.garden'])for(const s of[-1,1])for(let r=0;r<3;r++){const x=s*(sw/2+1.4+r*1.3),L=Math.max(2,foot-z1+1.2);if(Math.abs(x)>T.lot.w/2-.4)continue;
  xtReg('tea bushes',x,z1+L/2+.3,.6,.9);for(let v=.4;v<L;v+=.85)kput('xLeaf',[x+(rng()-.5)*.2,.32,z1+.3+v],null,[.5,.4+rng()*.12,.5],xC(xPick(XPAL.leaf)).multiplyScalar(.75));}
 if(S['approach.pennants']){const san=Q.find(A=>A.id==='sanctum');for(const s of[-1,1]){const px=s*(T.lot.w/2-.5),pz=Math.min(T.lot.d/2-.5,foot+.8);
  xnPennants([s*(san.tw/2-.3),san.top+.5,san.cz+san.td/2-.3],[px,3,pz],12);vPst('vPost',px,0,pz,.06,3,xC(0x5a4632));}}
 /* the stacked plan's side rooms open onto the forecourt, either side of the flight */
 if(F.flight)for(const r of F.rooms)if(r.mass==='lower')vnDoor(r.rect.cx,P,F.front+.02,0,1.2,2.1,XT_MATTE,col.trim,col.dark,false);}
/* every window slot through its part, on the face's plane at the window's own height */
function xtWindows(T,Q,col){const F=T.frame,P=F.plinth;
 for(const k of Object.keys(T.slots)){const kind=XTEMPLE.slotKind(k);if(kind!=='window')continue;const id=T.slots[k],fn=XT_DRAW[id];
  if(!fn){reportErr('xtemple: no part '+id+' for '+k);continue;}
  const m=/^(.*)\.([FEWO])\.(\d+)\.(\d+)$/.exec(k),lv=+m[3],bay=+m[4];let A=Q.find(q=>q.id===m[1]),face=m[2];
  if(!A){const r=F.rooms.find(q=>q.id===m[1]);if(!r)continue;   /* a room in the lower tier: its window in the tier's front, beside its door */
   const L=Q.find(q=>q.id==='lower'),half=xtAtH(L.ds,1.6)[1]/2;fn({x:r.rect.cx+(r.rect.cx>0?1:-1)*Math.min(1.9,r.rect.w/2-1),z:L.cz+half,ry:0,y:P,h:r.h,bw:3,sill:.95,hi:false,top:false,T,col});continue;}
  if(face==='O')face=A.m.cx>.1?'E':A.m.cx<-.1?'W':'F';
  if(A.id==='nave'&&face==='E'&&T.slots.show==='lightwall')continue;   /* the Light Wall takes that whole face (below) */
  let y=A.y;for(let i=0;i<lv;i++)y+=A.m.levels[i];const h=A.m.levels[lv],hi=(A.id==='nave'||(A.id==='sanctum'&&F.kind!=='tower'))&&h>4.2,sill=hi?h*.42:.95;
  const at=xtAtH(A.ds,y-A.y+sill+.6),c={y,h,sill,hi,top:lv===A.m.levels.length-1,T,col,bw:3};
  if(face==='F'){c.x=A.cx;c.z=A.cz+at[1]/2;c.ry=0;}
  else{const s=face==='E'?1:-1,nb=A.id==='nave'?Math.max(1,Math.floor(A.m.d/3.2)):1,bw=A.m.d/nb;c.bw=bw;c.x=A.cx+s*at[0]/2;c.z=A.m.cz-A.m.d/2+bw*(bay+.5);c.ry=s*Math.PI/2;}
  fn(c);}
 /* the Light Wall (the Iridescent Order's grand chapel): the nave's east face a strict grid of coloured glass, storey over storey */
 if(T.slots.show==='lightwall'){const A=Q.find(q=>q.id==='nave'),z0=A.m.cz-A.m.d/2+1.2,z1=A.m.cz+A.m.d/2-1.2,y0=A.y+1.3,y1=A.top-1.1,cols=Math.max(3,Math.floor((z1-z0)/1.5)),rows=Math.max(2,Math.floor((y1-y0)/1.5)),dz=(z1-z0)/cols,dy=(y1-y0)/rows;
  xtReg('the Light Wall',A.cx+A.w/2,A.m.cz,(z1-z0)/2,y1);
  for(let r=0;r<rows;r++)for(let q=0;q<cols;q++){const yy=y0+r*dy,x=A.cx+xtAtH(A.ds,yy-A.y+dy/2)[0]/2;vB('xStainedB',x+.02,yy+.1,z0+dz*(q+.5),.08,dy-.2,dz-.2,0,xC(XORDER.list[(r*3+q)%8].wall).lerp(col.white,.2));
   vB(XT_MATTE,x+.05,yy-.05,z0+dz*(q+.5),.12,.1,dz,0,col.white);if(q===0||r===0)continue;}
  for(let q=0;q<=cols;q++){const x=A.cx+xtAtH(A.ds,(y0+y1)/2-A.y)[0]/2;vB(XT_MATTE,x+.04,y0-.05,z0+dz*q,.14,y1-y0+.1,.12,0,col.white);}}
 /* the window column up the shaft's front: a tall timber bay a level, over the nave's roof */
 if(T.slots['sanctum.F.stack']){const A=Q.find(q=>q.id==='sanctum'),nave=Q.find(q=>q.id==='nave');let y=A.y;
  A.m.levels.forEach((h,i)=>{if(i>0&&y+.9>=nave.top+.3){const at=xtAtH(A.ds,y-A.y+h*.5);XT_DRAW.stackwin({x:A.cx,z:A.cz+at[1]/2,ry:0,y:y+.25,h:h-.5,top:i===A.m.levels.length-1,T,col});}y+=h;});}}

function xtDraw(T,o){o=o||{};reseed(36101+(T.seed%97));const F=T.frame,S=T.slots,P=F.plinth,col=xtCols(T),H=XTEMPLE.heights(T),O=XORDER.get(T.style.order),HH=o.hollow&&typeof XTEMPLE.hall==='function'?XTEMPLE.hall(T):null;
 xtReg('Modular temple, '+T.wealth+' ('+F.kind+(O?', '+O.order:'')+')',0,F.front-F.depth/2,Math.max(F.span,F.depth)/2,H.crownTip);
 const Q=xtLayout(T,col);
 xtApproach(T,Q,col,o);
 for(const A of Q)xtMass(T,A,col,o,HH);
 xtRoofs(T,Q,col);
 const san=Q.find(A=>A.id==='sanctum'),nave=Q.find(A=>A.id==='nave'),E=Q.find(A=>A.id==='porch')||nave;
 /* the crown: on the sanctum, its height the record's */
 const cf=XT_DRAW[S.crown];if(cf)cf({x:san.cx,z:san.cz,y:san.top,w:san.tw,d:san.td,H:H.crownTip-H.sanctumTop,T,col});else reportErr('xtemple: no crown '+S.crown);
 /* the front, on the face the way in stands on */
 const ff=XT_DRAW[S.front];if(ff)ff({x:0,z:F.entry,y:P+F.entryY,w:E.m.w,h:E.m.h,T,col,hollow:!!o.hollow});else reportErr('xtemple: no front '+S.front);
 /* the street door's two lanterns, on brackets from the wall, where the record's porch lights burn (88wd) */
 if(XTEMPLE.porchLamps)for(const p of XTEMPLE.porchLamps(T)){vB('vWood',p[0],p[1]+.22,p[2]-.3,.07,.07,.7,0,col.dark);vB('vWood',p[0],p[1]+.02,p[2],.03,.2,.03,0,col.dark);
  vPst('xColG',p[0],p[1]-.24,p[2],.11,.26,col.gold);vBall('vBulb',p[0],p[1]-.1,p[2],.08);}
 /* the flankers, a pair */
 const fl=S['flank.L'];if(fl){const fa=XTEMPLE.flankAt(T),fn=XT_DRAW[fl==='chhatri'?'fchhatri':fl];
  for(const s of[-1,1]){if(fa.roof)fn({x:s*(nave.tw/2-1.0),z:nave.cz+nave.td/2-1.0,y:nave.top+.35,top:H.flankTop,roof:true,T,col});
   else fn({x:s*(fa.x+(fl==='minaret'?.25:0)),z:fa.z-(fl==='minaret'?.45:0),y:fa.on==='lower'||fl==='bastion'?0:P,top:H.flankTop,T,col});}}
 xtWindows(T,Q,col);
 /* Qiblai's crown on a holy building: the wheel and the two deer over the way in, victory banners at the nave's roof corners */
 if(col.qib&&col.emblem){const R=E,ry=R.top+.35+.45;xtReg('the wheel and deer',R.cx,R.cz+R.td/2-.6,1.2,ry+2);qnWheelDeer(R.cx,ry,R.cz+R.td/2-.6,0,Math.min(1.5,Math.max(.9,R.tw/10)),col.gold);
  if(S['crown.nave']!=='crenel')for(const sx of[-1,1])for(const sz of[-1,1])qnBanner(nave.cx+sx*(nave.tw/2-.4),nave.top+.95,nave.cz+sz*(nave.td/2-.4),2.4,col.gold);}}

function xtBuild(tier,G,o){const ti=tier==='temple'?1:0,v=o.v|0;
 let T=o.temple||XTEMPLE.temple({tier,order:o.order,site:o.site,plan:o.plan,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(36101,ti,v),
  id:o.id!=null?o.id:'xa_temple_'+tier+(o.order?'.'+o.order:'')+'#'+v,world:o.world});
 /* o.crown: that crown in place of the drawn one (an edit by slot id), kept only where the record still keeps every rule */
 if(o.crown&&!o.temple){const E=XTEMPLE.edit(T,{slot:'crown',part:o.crown});if(!XTEMPLE.validate(E).length)T=E;}
 G.userData.xtemple=T;xtDraw(T,o);}
/* a grand chapel of Qiblai (88wc, XTEMPLE.grand): o.order, or o.v the spoke (0 crimson .. 7 white) */
function buildXaTempleGrand(G,o){reseed(36171+(o.v|0));const order=o.order||XORDER.keys[((o.v|0)%8+8)%8],T=o.temple||XTEMPLE.grand(order,{world:o.world,id:o.id});G.userData.xtemple=T;xtDraw(T,o);}
function buildXaTempleChapel(G,o){reseed(36111+(o.v|0));xtBuild('chapel',G,o);}
function buildXaTempleTown(G,o){reseed(36151+(o.v|0));xtBuild('temple',G,o);}
XA.def({key:'xa_temple_chapel',name:'Modular chapel',family:'Modular temples — chapel',tags:{type:['religious'],wealth:'civic',lit:false},w:19,d:38,h:24,fw:18,fd:37,nv:8,build:buildXaTempleChapel});
/* the History Monks' own houses (88we): a variant a house (0 the Grand Library of Longsong, 1 the Singing Gjár's chapterhouse) */
function buildXaOrderHouse(G,o){reseed(36181+(o.v|0));const ks=Object.keys(XHOUSE),key=o.house||ks[((o.v|0)%ks.length+ks.length)%ks.length],T=o.temple||XTEMPLE.orderHouse(key,{world:o.world,id:o.id});G.userData.xtemple=T;xtDraw(T,o);}
XA.def({key:'xa_order_house',name:'House of the Order',family:'Houses of the Order of Historians',tags:{type:['religious','civic'],wealth:'civic',lit:true},w:41,d:74,h:38,fw:40,fd:73,nv:2,build:buildXaOrderHouse});
XA.def({key:'xa_temple_grand',name:'Grand chapel',family:'Modular temples — the grand chapels of Qiblai',tags:{type:['religious'],wealth:'civic',lit:true},w:39,d:70,h:34,fw:38,fd:69,nv:8,build:buildXaTempleGrand});
XA.def({key:'xa_temple_town',name:'Modular temple',family:'Modular temples — town',tags:{type:['religious'],wealth:'civic',lit:false},w:29,d:57,h:34,fw:28,fd:56,nv:8,build:buildXaTempleTown});
