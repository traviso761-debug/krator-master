/* ================================================================= ARCHMEN: modular houses, the drawer and the defs (88r)
   [draw]. amDraw(H) draws an AMMOD record (88p) on its ground: the cone house (strand), the red compound and its tower house
   and the ribbed shell dome (laterite plateau), the platform house of one to three na (rift lakes), the beehive hut (anywhere).
   Every room's planned door is a gap cut in its wall with a leaf standing in it (counted in KDOORCUT for the harness's
   doors-cut assert); every vent is covered. CURREC.ix = H.interior, so core/engine/91i-interiors.js plans, furnishes, lights
   and cuts away the rooms with ?interiors=1 (U). An abandoned house is drawn as a ruin and watched by core/ruins (91z). */
const AM_RUINS=[];
function amMudMk(S){return S.mud==='barkBrown'?'bark':S.ground==='laterite'?'lmud':'daub';}
function amThatch(S){return S.thatch==='palm'?['palm',P('palm')]:S.thatch==='pandanus'?['pandan',P('pandan')]:['thatch',P('sedge')];}
function amLeafKind(H,slot){const p=AMMOD.PARTS[H.slots[slot]];return p&&p.leaf?p.leaf:'mat';}
function amCover(H,slot){const p=AMMOD.PARTS[H.slots[slot]];return p&&p.cover?p.cover:'shutter';}
/* the doors of the planned rooms: each one counted as cut where its wall gap and leaf are drawn */
function amCountDoors(H){if(H.state==='abandoned'||!H.interior)return;for(const r of H.interior.rooms)for(const d of r.doors)amCut(1,1);}
/* a hearth of three stones and a sleeping mat: the room's fallback dress when ?interiors=1 is off (the planner furnishes otherwise) */
function amDressRoom(cx,y,cz,r,rot){W(cx,y,cz,rot||0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;sph('basalt',Math.cos(a)*.22,.06,Math.sin(a)*.22,.1,P('basalt'),.7,6);}
 smokeAt(0,.15,0,{r:.12,kind:'fire'});box('matS',0,.01,-Math.max(.6,r*.55),Math.min(1.8,r*1.1),.02,.9,P('pandan'));
 cyl('clay',Math.max(.5,r*.5),0,0,.2,.42,P('clay'),9,.14);});}
/* the spire part's kind and options */
function amSpireOf(H){const id=H.slots.top,p=AMMOD.PARTS[id];if(!p||!p.spire)return null;
 return{kind:id.indexOf('pot')===0?'pot':'post',green:!!p.green,paint:H.slots.paint!=='paintNone',boss:H.slots.metal==='paktongBoss'};}

/* ---------------------------------------------------------------- the round frames: cone, beehive, dome */
function amRoundHouse(H){const F=H.frame,S=H.style,y0=S.plinthH,h=F.huts[0],T=AMMOD.WALL_T,ab=H.state==='abandoned';
 const R=h.R,cx=h.cx,cz=h.cz,dw=Math.min(F.doorW,(R-T)*.9),dh=F.doorH,mud=P(S.mud),mk=amMudMk(S),[tm,tc]=amThatch(S);
 const gap={b:0,w:dw,h:dh},sp=amSpireOf(H),leaf=amLeafKind(H,'door.main'),carved=H.slots.jamb==='carvedJambs';
 amNoCut(()=>cyl(H.slots.plinth==='stonePad'?'laterite':'earth',cx,0,cz,R+.62,y0,P(H.slots.plinth==='stonePad'?'laterite':'earth'),18));
 if(F.kind==='cone'){
  const wh=ab?h.wallH*.55:h.wallH;
  amRingWall(mk,cx,cz,R-T/2,T,y0,wh,mud,ab?[gap,{b:2.2,w:1.6,h:wh+1}]:[gap]);
  /* the posts round the wall, the eave's bearers */
  const n=Math.max(10,Math.round(TAU*R/.85));for(let i=0;i<n;i++){const b=i/n*TAU;if(Math.abs(Math.atan2(Math.sin(b),Math.cos(b)))<(dw/2+.25)/R)continue;
   if(ab&&i%3===1)continue;cyl('post',cx+Math.sin(b)*(R+.09),y0,cz+Math.cos(b)*(R+.09),.08,ab?wh*.8:h.wallH+.1,P('post'),6);}
  if(!ab){const yE=y0+h.wallH-.2,ap=y0+h.wallH+h.roofH;
   const prof=[[R+.68,yE],[(R+.68)*.62,yE+(ap-yE)*.42],[(R+.68)*.28,yE+(ap-yE)*.76],[.09,ap]];
   amShell(tm,cx,cz,prof,22,tc,[],.24,{inMk:'bark',inCol:P('bark')});
   for(const f of[.3,.62,.86])ring('rope',cx,yE+(ap-yE)*f,cz,amProfR(prof,yE+(ap-yE)*f)+.02,.035,P('rope'));
   if(H.state==='struggling')for(let i=0;i<3;i++){const b=1.3+i*1.7,y=yE+(ap-yE)*(.2+i*.18),r=amProfR(prof,y);
    ellip(tm,cx+Math.sin(b)*r,y,cz+Math.cos(b)*r,.55,.32,.08,P('palm'),b,7);}
   if(sp)amSpire(sp.kind,cx,ap-.35,cz,H.wealth==='chief'?2.7:H.wealth==='lineage'?2.0:1.5,sp);}
  else{/* the fallen cone: its thatch slumped on the floor, its centre post down across the room */
   cone(tm,cx-.3,y0,cz-.2,R*.82,Math.max(.6,h.roofH*.22),P('palm'),14);
   beam('post',[cx-R*.7,y0+.1,cz-.5],[cx+R*.8,y0+.1,cz+.4],.12,P('post'),true,7);}}
 else if(F.kind==='beehive'){const Hh=ab?h.wallH*.45:h.wallH;
  const prof=[[R,y0],[R*1.02,y0+Hh*.3],[R*.86,y0+Hh*.64],[R*.5,y0+Hh*.9],[.05,y0+Hh]];
  amShell(tm,cx,cz,prof,18,ab?P('palm'):tc,ab?[gap,{b:2.4,w:1.8,h:Hh}]:[gap],.18,{inMk:'thatch',inCol:P('palm')});
  for(const f of[.25,.5,.75])ring('rope',cx,y0+Hh*f,cz,amProfR(prof,y0+Hh*f)+.02,.03,P('rope'));
  if(!ab&&sp)amSpire(sp.kind,cx,y0+Hh-.2,cz,1.1,sp);}
 else{/* the ribbed shell dome of laterite: the ribs are footholds */
  const Hh=ab?h.wallH*.5:h.wallH;
  const prof=[[R,y0],[R*1.03,y0+Hh*.24],[R*.9,y0+Hh*.55],[R*.58,y0+Hh*.8],[R*.22,y0+Hh*.95],[.05,y0+Hh]];
  amShell('lmud',cx,cz,prof,20,mud,ab?[gap,{b:2.0,w:2.0,h:Hh}]:[gap],.3,{inMk:'lmud',inCol:P('lateriteOchre')});
  const nr=Math.max(14,Math.round(TAU*R/.55));for(let i=0;i<nr;i++){const b=i/nr*TAU;if(Math.abs(Math.atan2(Math.sin(b),Math.cos(b)))<(dw/2+.3)/R)continue;
   for(let k=1;k<9;k++){const y=y0+Hh*(.06+k*.105);if(y>y0+Hh*.93)break;const r=amProfR(prof,y);
    W(cx+Math.sin(b)*(r+.03),y,cz+Math.cos(b)*(r+.03),b,()=>box('lmud',0,0,0,.12,.1,.1,mud));}}
  if(!ab&&sp)amSpire('pot',cx,y0+Hh-.15,cz,1.0,sp);}
 /* the door: a porch through the curve for the beehive and the dome, jambs on the cone's straight-on wall; then the leaf */
 if(F.kind==='cone'){amJambs(carved,cx,cz,R-T/2,0,y0,dw,dh,H.slots.paint!=='paintNone');if(!ab)amLeaf(leaf,cx,cz,R-T/2,0,y0,dw,dh);}
 else{const zf=cz+R+.4,wk=F.kind==='dome'?'lmud':tm,wc=F.kind==='dome'?mud:tc;
  box(wk,cx-dw/2-.1,y0,cz+R-.05,.2,dh+.1,.95,wc);box(wk,cx+dw/2+.1,y0,cz+R-.05,.2,dh+.1,.95,wc);
  box(wk,cx,y0+dh,cz+R-.05,dw+.4,.24,.95,wc);
  if(F.kind==='dome'&&H.slots['door.main']==='keyholeDoor')sph('lmud',cx,y0+dh+.18,zf-.1,dw*.42,mud,.7,10);   /* the keyhole's round head */
  if(!ab)amLeaf(leaf,cx,cz,R+.4,0,y0,dw,dh);}
 if(!ab){amVent(amCover(H,'vent.main'),cx,cz,F.kind==='cone'?R:R*.95,PI,y0+(F.kind==='cone'?h.wallH*.5:1.1),.5,.4);
  if(H.slots.paint!=='paintNone'&&F.kind!=='beehive')amPaintRing(H.slots.paint==='paintFull',cx,cz,R,y0,F.kind==='cone'?h.wallH:Math.min(1.6,h.wallH*.5),[gap]);}
 door(cx,y0,cz+R+(F.kind==='cone'?0:.45),0,dw,dh);
 return{rooms:1,R};}

/* ---------------------------------------------------------------- the red compound (and its tower house) */
function amCompound(H){const F=H.frame,S=H.style,y0=S.plinthH,T=AMMOD.WALL_T,ab=H.state==='abandoned',mud=P(S.mud),[tm,tc]=amThatch(S);
 const sp=amSpireOf(H),carved=H.slots.jamb==='carvedJambs',paint=H.slots.paint;
 amNoCut(()=>cyl('earth',0,0,0,F.wall.R+.25,.04,P('earth'),24));
 /* the court wall between the round rooms, the gate open to the front */
 const gaps=[{b:0,w:F.wall.gate,h:F.wall.h+1}];
 for(const h of F.huts)gaps.push({b:Math.atan2(h.cx,h.cz),w:2*Math.max(.2,h.R-.12),h:F.wall.h+1});
 amRingWall('lmud',0,0,F.wall.R,.3,0,ab?F.wall.h*.6:F.wall.h,mud,gaps);
 for(const s of[-1,1])cyl('post',s*(F.wall.gate/2+.12),0,F.wall.R,.1,F.wall.h+.25,P('post'),7);
 if(!ab)amLeaf(H.slots['door.gate']==='carvedDoor'?'carved':'plank',0,0,F.wall.R,0,0,F.wall.gate,F.wall.h*.96,{ajar:.9,name:'compound gate'});
 if(paint!=='paintNone'&&!ab)amPaintRing(paint==='paintFull',0,0,F.wall.R+.15,0,F.wall.h,gaps);
 F.huts.forEach((h,i)=>{const b=Math.atan2(-h.cx,-h.cz),R=h.R,dw=Math.min(F.doorW,(R-T)*.9),dh=F.doorH,gap={b,w:dw,h:dh};
  const wh=ab?Math.min(h.wallH,2.3)*.55:h.wallH;
  amNoCut(()=>cyl(H.slots.plinth==='stonePad'?'laterite':'earth',h.cx,0,h.cz,R+.3,y0,P(H.slots.plinth==='stonePad'?'laterite':'earth'),16));
  amRingWall('lmud',h.cx,h.cz,R-T/2,T,y0,wh,mud,ab&&i%2?[gap,{b:b+PI,w:1.4,h:wh+1}]:[gap]);
  if(!ab){const yE=y0+h.wallH-.1,ap=yE+h.roofH,prof=[[R+.38,yE],[(R+.38)*.55,yE+h.roofH*.55],[.06,ap]];
   amShell(tm,h.cx,h.cz,prof,16,tc,[],.2,{inMk:'thatch',inCol:P('palm')});
   ring('rope',h.cx,yE+h.roofH*.3,h.cz,amProfR(prof,yE+h.roofH*.3)+.02,.03,P('rope'));
   if(h.tower){/* the loft floor and its hatch, a notched log up the outside */
    cyl('wood',h.cx,y0+h.loftY,h.cz,R-T,.12,P('kauri'),14);
    amVent('shutter',h.cx,h.cz,R,b,y0+h.loftY+.5,.7,.8);
    const lb=b+.7;pole('post',[h.cx+Math.sin(lb)*(R+.55),0,h.cz+Math.cos(lb)*(R+.55)],[h.cx+Math.sin(lb)*(R+.12),y0+h.loftY+.6,h.cz+Math.cos(lb)*(R+.12)],.1,P('post'),7);}
   if((i===0||h.tower)&&sp)amSpire('pot',h.cx,ap-.12,h.cz,h.tower?1.3:1.0,sp);else sph('clay',h.cx,ap-.05,h.cz,.18,P('clay'),.8,8);
   amJambs(carved&&i===0,h.cx,h.cz,R-T/2,b,y0,dw,dh,paint!=='paintNone');
   amLeaf(amLeafKind(H,'door.'+h.id),h.cx,h.cz,R-T/2,b,y0,dw,dh);
   amVent(amCover(H,'vent.'+h.id),h.cx,h.cz,R,b+PI,y0+1.25,.45,.38);
   if(paint!=='paintNone')amPaintRing(paint==='paintFull',h.cx,h.cz,R,y0,Math.min(h.wallH,2.2),[gap]);}
  else{cone(tm,h.cx,y0,h.cz,R*.8,.5,P('palm'),12);}});
 /* the granary: a ribbed shell dome on a pad in the court */
 if(H.slots.granary==='shellGranary'){const b=2.5,r=F.court.R*.42,gx=Math.sin(b)*r,gz=Math.cos(b)*r;
  amNoCut(()=>cyl('laterite',gx,0,gz,1.0,.3,P('laterite'),12));
  lathe('lmud',gx,gz,[[.85,.3],[.88,.9],[.7,1.7],[.35,2.2],[.05,2.4]],12,mud);sph('clay',gx,2.4,gz,.16,P('clay'),.8,8);
  amVent('mat',gx,gz,.82,PI*.5+b,1.3,.36,.32);}
 const front=F.wall.R;door(0,0,front,0,F.wall.gate,F.wall.h);
 return{rooms:F.huts.length,R:front};}

/* ---------------------------------------------------------------- the platform house: na round a patio on a rubble platform */
function amPlatform(H){const F=H.frame,S=H.style,y0=S.plinthH,T=AMMOD.WALL_T,ab=H.state==='abandoned',mud=P(S.mud),[tm,tc]=amThatch(S),Pf=F.platform;
 const sp=amSpireOf(H),carved=H.slots.jamb==='carvedJambs',paint=H.slots.paint;
 const pw=Pf.x1-Pf.x0,pd=Pf.z1-Pf.z0,pcx=(Pf.x0+Pf.x1)/2,pcz=(Pf.z0+Pf.z1)/2;
 amNoCut(()=>{box('rubble',pcx,0,pcz,pw,y0,pd,P('rubble'));
  /* the travertine facing, a course proud of the rubble, and its coping */
  for(const s of[-1,1]){box('lime',pcx,0,pcz+s*(pd/2+.02),pw+.08,y0,.06,P('travertine'));box('lime',pcx+s*(pw/2+.02),0,pcz,.06,y0,pd+.08,P('travertine'));}
  box('lime',pcx,y0-.08,pcz,pw+.14,.08,pd+.14,P('lime'));});
 const st=Pf.steps;if(st)svStair(0,Pf.z1+(st.n-1)*.27+.02,0,y0,PI,{style:'solid',mk:'lime',col:P('travertine'),w:st.w,riser:st.riser+1e-6});
 F.nas.forEach((N,i)=>{const dw=Math.min(F.doorW,N.L*.3),dh=F.doorH,hx=Math.max(0,N.L/2-N.W/2);
  W(N.cx,y0,N.cz,N.yaw,()=>{
   const wh=ab?N.wallH*.5:N.wallH;
   amStadiumWall(amMudMk(S),N.L,N.W,T,0,wh,mud,0,dw,dh);
   /* the wattle's pole frame showing at the ends, a stone footing course */
   box('rubble',0,0,-(N.W/2-T/2),2*hx+.1,.22,T+.08,P('rubble'));
   if(!ab){amHipThatch(tm,N.L,N.W,N.wallH-.08,N.ridge,tc,.55);
    if(H.state==='struggling')ellip(tm,hx*.4,N.wallH+N.ridge*.4,N.W*.22,.7,.18,.4,P('palm'),.3,7);
    if(sp&&i===0)for(const s of[-1,1])amSpire(sp.kind,s*hx,N.wallH+N.ridge-.25,0,H.wealth==='chief'?1.9:1.3,sp);
    else for(const s of[-1,1])if(hx>0)cyl('post',s*hx,N.wallH+N.ridge-.2,0,.07,.7,P('post'),6);
    amJambs(carved&&i===0,0,0,N.W/2-T/2,0,0,dw,dh,paint!=='paintNone');
    svLeaf(0,0,N.W/2-T/2,0,dw*.96,dh*.98,{mk:amLeafKind(H,'door.'+N.id)==='mat'?'matS':'wood',col:P(amLeafKind(H,'door.'+N.id)==='mat'?'pandan':'kauri'),
     t:.05,ajar:.35,locked:false,name:N.id+' door',split:false});
    amVent(amCover(H,'vent.'+N.id),0,0,N.W/2,PI,1.15,.5,.4);
    if(paint!=='paintNone'){const bands=paint==='paintFull'?[['black',.25],['white',.37],['red',.49]]:[['white',.3],['red',.42]];
     for(const[c,f]of bands)for(const s of[-1,1]){const a=s<0?-hx:dw/2+.1,b=s<0?-dw/2-.1:hx;if(b-a>.1)box('plain',(a+b)/2,N.wallH*f,N.W/2+.008,b-a,.12,.012,P(c));}}}
   else{plane4(tm,[-hx,0,-N.W*.3],[hx,0,-N.W*.3],[-hx,.45,N.W*.25],.25,P('palm'));}});});
 if(!ab&&F.patio)W(F.patio.cx,y0,F.patio.cz,0,()=>{/* the patio's hearth and grinding stone */
  for(let i=0;i<5;i++){const a=i/5*TAU;sph('basalt',Math.cos(a)*.3,.06,Math.sin(a)*.3,.11,P('basalt'),.6,6);}
  box('basalt',.9,0,.4,.6,.22,.4,P('basalt'));});
 door(0,0,Pf.z1+(st?(st.n-1)*.27:0),0,st?st.w:1.2,2.2);
 return{rooms:F.nas.length,R:Math.max(pw,pd)/2};}

/* ---------------------------------------------------------------- the yard: the work, the pen, the granary on posts */
function amYard(H,side){const L=H.lot,S=H.style,c=S.chirality,yid=H.slots.yard;
 const x=c*(L.w/2-2.0),z=L.d/2-2.2,xo=-c*(L.w/2-1.8),zb=-L.d/2+1.8;
 W(x,0,z,0,()=>{
  if(yid==='yamMounds')for(let i=0;i<6;i++){const px=(i%3-1)*.85,pz=(i<3?-.5:.5);ellip('earth',px,0,pz,.38,.32,.38,P('earth'),0,8);cyl('post',px,.2,pz,.02,1.1,P('post'),4);sph('plain',px,1.0,pz,.18,P('yam'),1.2,6);}
  else if(yid==='ashClamp'){ellip('earth',0,0,0,1.1,.5,.8,P('earth'),0,10);for(const s of[-1,1])cyl('wood',s*.9,0,.9,.28,.08,P('kauri'),10);}
  else if(yid==='fishRack'){for(const s of[-1,1])for(const t of[-1,1])cyl('post',s*1.1,0,t*.5,.05,1.7,P('post'),5);for(const y of[1.2,1.6])box('post',0,y,0,2.4,.05,1.1,P('post'));
   for(let i=0;i<6;i++)ellip('plain',-.9+i*.36,1.05,0,.05,.18,.04,P('fish'),0,5);}
  else if(yid==='carverBench'){box('wood',0,0,0,1.6,.55,.5,P('kauri'));box('basalt',.45,.55,0,.5,.18,.35,P('basalt'));sph('green',-.3,.62,0,.14,P('green'),.8,7);
   box('wood',0,0,.75,1.1,.3,.35,P('kauri'));}
  else if(yid==='potKiln'){ring('basalt',0,.12,0,.75,.12,P('basalt'));for(let i=0;i<5;i++){const a=i/5*TAU;cyl('clay',Math.cos(a)*.35,0,Math.sin(a)*.35,.16,.32,P('clay'),8,.11);}}
  else if(yid==='canoeRest'){for(const s of[-1,1])box('post',s*1.1,0,0,.12,.6,.7,P('post'));ellip('wood',0,.78,0,1.7,.22,.32,P('kauri'),0,10);
   for(const s of[-1,1])for(const t of[-1,1])cyl('post',s*1.4,0,t*.8,.05,2.2,P('post'),5);box('matS',0,2.2,0,3.0,.04,1.8,P('pandan'));}
  else if(yid==='herdKraal')amPen('kraal',0,0,3.4,3.4);});
 const pen=H.slots.pen;if(pen==='pigPen')amPen('pen',xo,z,1.8,1.4);else if(pen==='fowlCoop')amPen('coop',xo,z,.9,.7);
 if(H.slots.granary==='postGranary')W(xo,0,zb,0,()=>{for(const s of[[-1,-1],[1,-1],[1,1],[-1,1]]){cyl('post',s[0]*.5,0,s[1]*.5,.07,1.1,P('post'),6);cyl('wood',s[0]*.5,.85,s[1]*.5,.2,.04,P('kauri'),8);}
  box('wood',0,1.1,0,1.3,.08,1.3,P('kauri'));box('daub',0,1.18,0,1.1,.9,1.1,P('daubGrey'));cone('thatch',0,2.0,0,1.0,1.2,P('sedge'),10);
  amVent('mat',0,0,.56,0,1.3,.4,.35);});}

function amDraw(H){const F=H.frame,S=H.style,svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on,ab=H.state==='abandoned';
 amCutFloor(S.plinthH);
 const out=F.kind==='apse'?amPlatform(H):(F.kind==='compound'||F.kind==='tower')?amCompound(H):amRoundHouse(H);
 svNoWalk(()=>amYard(H));   /* the yard's racks, pens and benches are not floors to stand on */
 amCountDoors(H);
 if(!svixOn&&!ab&&H.interior)for(const r of H.interior.rooms){let cx=0,cz=0;for(const p of r.poly){cx+=p[0];cz+=p[1];}cx/=r.poly.length;cz/=r.poly.length;
  let rr=1e9;for(const p of r.poly)rr=Math.min(rr,Math.hypot(p[0]-cx,p[1]-cz));if(r.kind==='cottage'||r.kind==='kitchen')amDressRoom(cx,r.y,cz,Math.min(rr,2.2));}
 if(ab&&typeof CURREC!=='undefined'&&CURREC)AM_RUINS.push({name:CURREC.name+' (abandoned)',x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:H.lot.w,d:H.lot.d});
 AMK.drawn.push({id:H.id,kind:F.kind,ground:H.ground,standing:H.standing,state:H.state,rooms:out.rooms});
 return out;}

/* the defs: one a ground and standing (lot sizes from 400 seeds of each, every state, plus the spire) */
const AM_DEFS=[];
function amMakeDef(ground,standing,seed,w,d,h){const key='am-'+ground+'-'+standing;AM_DEFS.push(key);
 defBuilding({key,name:'Archmen '+(ground==='lake'?'platform house':ground==='laterite'?'compound':'cone house')+' ('+standing+', '+ground+')',
  seed,cut:true,w,d,h,budget:AMMOD.CAP[standing]+20000,
  tags:{types:['dwelling-single'],wealth:AMMOD.TO_WEALTH[standing],style:ground,role:'dwelling'},
  note:'Modular Archmen house on AMMOD (kits/archmen/PLAN.md): '+ground+' ground, '+standing+'; frame, style and parts from the record; every doorway a leaf, every vent covered; hollow rooms for kits/interiors',
  build(o){o=o||{};const v=o.v|0;
   const hs=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seed,v,0):KRAND.hash(seed,v,0));
   const Hh=o.house||AMMOD.house({standing,ground,seed:hs,id:key+'#'+v,state:o.state,frame:o.frame,work:o.work});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=Hh.state==='abandoned'?{skip:'abandoned'}:Hh.interior;CURREC.am=Hh;}
   amDraw(Hh);}});}
if(typeof defBuilding==='function'){
 amMakeDef('strand','commoner',9401,15.5,16.5,11.5);
 amMakeDef('strand','lineage',9402,16.5,17.5,12.5);
 amMakeDef('strand','chief',9403,18.5,19.5,14.5);
 amMakeDef('laterite','commoner',9404,23.5,24.5,9.5);
 amMakeDef('laterite','lineage',9405,24.5,25.5,11.5);
 amMakeDef('laterite','chief',9406,25.5,26.5,11.5);
 amMakeDef('lake','commoner',9407,17.0,20.5,10.0);
 amMakeDef('lake','lineage',9408,21.0,23.5,11.0);
 amMakeDef('lake','chief',9409,26.0,25.5,11.0);
}
