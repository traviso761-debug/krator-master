// Jimjam housing (round 2b): nine houses, three per tier. No two share a plan or a roofline.
// Local frame: origin at the plot centre on the ground, +z is the front (entrance), y up.
//   poor A  party-wall pair: a two-storey flat roof with a canvas awning + a one-storey barrel vault
//   poor B  narrow two-storey slab with an external stair (side, then back) + interior stair to upper & roof
//   poor C  L-plan round a walled yard: terracotta dome, bread oven, water jar, yard roof stair
//   mid A   stepped terraces (three storeys, each set back), corner turret, 3-shaft chimney stack
//   mid B   tower plus wing: four storeys, stacked oriels, a bulbous corner turret, onion cap
//   mid C   T-plan shop-house: arcaded loggia, balcony, yellow upper floors with portholes, 2 shafts
//   rich A  courtyard mansion: two-storey arcades on four sides, pishtaq gate, hall with gold dome
//   rich B  pavilion villa on a marble podium: loggias all round, gold onion on a drum, 4 chhatris
//   rich C  L-plan tower compound: round-collared 3-stage spire, slate ribbed dome, walled garden

/* ==== geometry cache and small utilities ==== */
// Bridge jjRegDoor to KDOOR (when running under kit_pack's _jjProto bundler) so all explicit Jimjam doors export cleanly!
if(typeof jjRegDoor==='function'&&!jjRegDoor._kdoorBridged){
  const _origJjRegDoor=jjRegDoor;
  jjRegDoor=function(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions){
    _origJjRegDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjOptions);
    if(typeof KDOOR!=='undefined'&&KDOOR&&typeof KDOOR.add==='function'&&JJ.cur&&JJ.cur.G&&!(jjOptions&&jjOptions.noPortal)){
      const list=JJ.cur.G.userData&&JJ.cur.G.userData.doors;
      const last=list&&list.length?list[list.length-1]:null;
      if(last)KDOOR.add({id:(CURKEY||'jj')+'.kd'+KDOOR.list.length,at:last.at,hinge:last.hinge,yaw:last.yaw,w:last.w,h:last.h,t:last.t||.075,pair:!!last.pair});
    }
  };
  jjRegDoor._kdoorBridged=true;
}
const JJHOUSE_GEO={};
function jjHouseN(jjV){return typeof jjV==='number'?jjV.toFixed(2):String(jjV);}
function jjHouseGeo(jjKey,jjMake){if(!JJHOUSE_GEO[jjKey])JJHOUSE_GEO[jjKey]=jjMake();return JJHOUSE_GEO[jjKey];}
function jjHousePutGeo(jjKey,jjGeo,jjMat,jjX,jjY,jjZ,jjSX,jjSY,jjSZ,jjQ){jjPut('jj_house_'+jjKey+'_'+jjMat,jjGeo,JMAT[jjMat],jjX,jjY,jjZ,jjSX,jjSY,jjSZ,undefined,jjQ||null);}
function jjHouseBoxQ(jjX,jjY,jjZ,jjW,jjH,jjD,jjMat,jjQ){jjPut('jj_box_'+jjMat,JJGEO.box,JMAT[jjMat],jjX,jjY,jjZ,jjW,jjH,jjD,undefined,jjQ);}
// translate everything drawn inside (like jjWithYaw, but a shift): lets a builder centre its plot
function jjHouseShift(jjDx,jjDz,jjFn){const jjPrev=JJ.frame,jjT=new THREE.Matrix4().makeTranslation(jjDx,0,jjDz);JJ.frame=jjPrev?jjPrev.clone().multiply(jjT):jjT;try{jjFn();}finally{JJ.frame=jjPrev;}}

/* ==== masses: hollow blocks, cornices, parapets, wall runs, interior archways & stair rails ==== */
// Exact 2D rectangle-subtraction wall builder so multi-storey stacked openings never fill over lower doorways!
function jjHouseWall2D(jjA0,jjA1,jjFixed,jjY0,jjY1,jjT,jjAlongX,jjMat,jjOpenings){
  const A0=Math.min(jjA0,jjA1),A1=Math.max(jjA0,jjA1);
  if(A1-A0<.02||jjY1-jjY0<.02)return;
  let rects=[[A0,A1,jjY0,jjY1]];
  for(const op of (jjOpenings||[])){
    const ox0=Math.min(op[0],op[1]),ox1=Math.max(op[0],op[1]),oy0=Math.min(op[2],op[3]),oy1=Math.max(op[2],op[3]);
    const next=[];
    for(const r of rects){
      if(ox1<=r[0]+.005||ox0>=r[1]-.005||oy1<=r[2]+.005||oy0>=r[3]-.005){next.push(r);continue;}
      if(ox0>r[0]+.01)next.push([r[0],ox0,r[2],r[3]]);
      if(ox1<r[1]-.01)next.push([ox1,r[1],r[2],r[3]]);
      const cx0=Math.max(r[0],ox0),cx1=Math.min(r[1],ox1);
      if(oy0>r[2]+.01)next.push([cx0,cx1,r[2],oy0]);
      if(oy1<r[3]-.01)next.push([cx0,cx1,oy1,r[3]]);
    }
    rects=next;
  }
  for(const r of rects){
    const rw=r[1]-r[0],rh=r[3]-r[2],rc=(r[0]+r[1])/2,ry=(r[2]+r[3])/2;
    if(rw<.02||rh<.02)continue;
    if(jjAlongX)jjBox(rc,ry,jjFixed,rw,rh,jjT,jjMat);
    else jjBox(jjFixed,ry,rc,jjT,rh,rw,jjMat);
  }
}

// Walkable interior staircase with closed overlapping risers and under-tread stringer (never pokes through flat treads)
function jjHouseWalkStair(jjA0,jjA1,jjFixed,jjW,jjY0,jjY1,jjAlongX,jjMat){
  const rise=jjY1-jjY0,run=Math.abs(jjA1-jjA0),dir=jjA1>jjA0?1:-1,n=Math.max(4,Math.ceil(rise/.21)),sd=run/n,sh=rise/n,m=jjMat||'wood';
  for(let i=0;i<n;i++){
    const ac=jjA0+dir*sd*(i+.5),yt=jjY0+sh*(i+1),hh=Math.min(.34,yt-jjY0);
    if(jjAlongX)jjBox(ac,yt-hh/2,jjFixed,sd+.04,hh,jjW,m);
    else jjBox(jjFixed,yt-hh/2,ac,jjW,hh,sd+.04,m);
  }
  if(rise>.6){
    const sy0=Math.max(jjY0+.05,jjY0+sh-.22),sy1=Math.max(sy0+.1,jjY1-.24);
    if(jjAlongX)jjBeam([jjA0+dir*sd*.6,sy0,jjFixed],[jjA1-dir*sd*.4,sy1,jjFixed],.055,m);
    else jjBeam([jjFixed,sy0,jjA0+dir*sd*.6],[jjFixed,sy1,jjA1-dir*sd*.4],.055,m);
  }
}

// Exterior perimeter ring strip (for base courses and string bands on hollow blocks so interiors stay 100% clear)
function jjHousePerimBand(jjX0,jjX1,jjZ0,jjZ1,jjY,jjH,jjOut,jjMat,jjOps,jjSkip){
  const t=.16,p=jjOut||.06,ops=jjOps||{},sk=jjSkip||'';
  if(sk.indexOf('f')<0)jjHouseWall2D(jjX0-p,jjX1+p,jjZ1+p-t/2,jjY-jjH/2,jjY+jjH/2,t,true,jjMat,ops.f||[]);
  if(sk.indexOf('b')<0)jjHouseWall2D(jjX0-p,jjX1+p,jjZ0-p+t/2,jjY-jjH/2,jjY+jjH/2,t,true,jjMat,ops.b||[]);
  if(sk.indexOf('l')<0)jjHouseWall2D(jjZ0,jjZ1,jjX0-p+t/2,jjY-jjH/2,jjY+jjH/2,t,false,jjMat,ops.l||[]);
  if(sk.indexOf('r')<0)jjHouseWall2D(jjZ0,jjZ1,jjX1+p-t/2,jjY-jjH/2,jjY+jjH/2,t,false,jjMat,ops.r||[]);}

// Low plinths (y1 - y0 < 2.6 and !o.hollow) remain solid; habitable room blocks are hollow 0.30 m masonry shells
// preserving identical exterior base, string courses and caps!
function jjHouseBlock(jjX0,jjX1,jjZ0,jjZ1,jjY0,jjY1,jjMat,jjO){jjO=jjO||{};
  const x0=Math.min(jjX0,jjX1),x1=Math.max(jjX0,jjX1),z0=Math.min(jjZ0,jjZ1),z1=Math.max(jjZ0,jjZ1);
  const w=x1-x0,d=z1-z0,h=jjY1-jjY0,cx=(x0+x1)/2,cz=(z0+z1)/2;
  if(jjO.solid||(!jjO.hollow&&h<2.6)){
    jjBox(cx,(jjY0+jjY1)/2,cz,w,h,d,jjMat);
    if(jjO.base)jjBox(cx,jjY0+jjO.base/2,cz,w+.1,jjO.base,d+.1,jjO.baseMat||'brickDeep');
    for(const b of (jjO.bands||[]))jjBox(cx,b,cz,w+.12,jjO.bandH||.2,d+.12,jjO.bandMat||'marble');
    if(jjO.cap)jjBox(cx,jjY1+.08,cz,w+.3,.16,d+.3,jjO.cap);
    return;
  }
  const wt=jjO.wt||.30,skip=jjO.skipWalls||'',ops=jjO.openings||{};
  if(skip.indexOf('f')<0)jjHouseWall2D(x0,x1,z1-wt/2,jjY0,jjY1,wt,true,jjMat,ops.f||[]);
  if(skip.indexOf('b')<0)jjHouseWall2D(x0,x1,z0+wt/2,jjY0,jjY1,wt,true,jjMat,ops.b||[]);
  const lz0=skip.indexOf('b')<0?z0+wt:z0,lz1=skip.indexOf('f')<0?z1-wt:z1;
  if(skip.indexOf('l')<0)jjHouseWall2D(lz0,lz1,x0+wt/2,jjY0,jjY1,wt,false,jjMat,ops.l||[]);
  if(skip.indexOf('r')<0)jjHouseWall2D(lz0,lz1,x1-wt/2,jjY0,jjY1,wt,false,jjMat,ops.r||[]);
  if(!jjO.noFloor)jjIntSlab(x0+(skip.indexOf('l')<0?wt:0),x1-(skip.indexOf('r')<0?wt:0),lz0,lz1,jjY0+.08,.08,jjO.floorMat||'ochre',jjO.floorHole||null);
  if(!jjO.noRoof)jjIntSlab(x0,x1,z0,z1,jjY1,.18,jjO.roofMat||jjMat,jjO.roofHole||null);
  if(jjO.base)jjHousePerimBand(x0,x1,z0,z1,jjY0+jjO.base/2,jjO.base,.05,jjO.baseMat||'brickDeep',ops,skip);
  for(const b of (jjO.bands||[]))jjHousePerimBand(x0,x1,z0,z1,b,jjO.bandH||.2,.06,jjO.bandMat||'marble',ops,skip);
  if(jjO.cap)jjIntSlab(x0-.15,x1+.15,z0-.15,z1+.15,jjY1+.16,.16,jjO.cap,jjO.roofHole||null);}

// a three-step cornice round a block top (supports optional stairwell/oculus hole); returns the top
function jjHouseCornice(jjX0,jjX1,jjZ0,jjZ1,jjY,jjO){jjO=jjO||{};
  const x0=Math.min(jjX0,jjX1),x1=Math.max(jjX0,jjX1),z0=Math.min(jjZ0,jjZ1),z1=Math.max(jjZ0,jjZ1),hl=jjO.hole||null;
  jjIntSlab(x0-.08,x1+.08,z0-.08,z1+.08,jjY+.22,.22,jjO.m1||'brick',hl);
  jjIntSlab(x0-.18,x1+.18,z0-.18,z1+.18,jjY+.42,.20,jjO.m2||'brickYellow',hl);
  jjIntSlab(x0-.30,x1+.30,z0-.30,z1+.30,jjY+.62,.20,jjO.m3||'marble',hl);
  return jjY+.62;}

// Framed interior archway trim on an open doorway
function jjHouseIntArchTrim(jjX,jjY,jjZ,jjW,jjH,jjAlongX,jjMat){const m=jjMat||'marble',jt=.14;
  if(jjAlongX){for(const s of [-1,1])jjBox(jjX+s*(jjW/2+jt/2),jjY+jjH/2,jjZ,jt,jjH,.36,m);jjBox(jjX,jjY+jjH+.09,jjZ,jjW+jt*2+.12,.18,.38,m);}
  else{for(const s of [-1,1])jjBox(jjX,jjY+jjH/2,jjZ+s*(jjW/2+jt/2),.36,jjH,jt,m);jjBox(jjX,jjY+jjH+.09,jjZ,.38,.18,jjW+jt*2+.12,m);}}

// Stairwell safety rail along [a0..a1] at fixed coordinate
function jjHouseStairRail(jjA0,jjA1,jjFixed,jjY,jjAlongX,jjMat){const L=Math.abs(jjA1-jjA0),c=(jjA0+jjA1)/2;if(L<.15)return;const m=jjMat||'wood';
  if(jjAlongX)jjBox(c,jjY+.88,jjFixed,L,.06,.06,m);else jjBox(jjFixed,jjY+.88,c,.06,.06,L,m);
  const n=Math.max(2,Math.round(L/.42));
  for(let i=0;i<=n;i++){const p=Math.min(jjA0,jjA1)+L*i/n;if(jjAlongX)jjBox(p,jjY+.44,jjFixed,.05,.88,.05,m);else jjBox(jjFixed,jjY+.44,p,.05,.88,.05,m);}}

// a parapet round a rectangle (inset inside it). skip:'fblr' drops sides, gap:{side,a,b} leaves an opening,
// merlon:spacing adds kangura merlons on top
function jjHouseParapet(jjX0,jjX1,jjZ0,jjZ1,jjY,jjO){jjO=jjO||{};
  const h=jjO.h||.9,t=jjO.t||.26,m=jjO.mat||'brick',skip=jjO.skip||'',gap=jjO.gap;
  const run=(side,a0,a1,fixed,alongX)=>{let segs=[[a0,a1]];if(gap&&gap.side===side){segs=[];if(gap.a>a0)segs.push([a0,gap.a]);if(gap.b<a1)segs.push([gap.b,a1]);}
    for(const s of segs){const L=s[1]-s[0],c=(s[0]+s[1])/2;if(L<.05)continue;
      if(alongX){jjBox(c,jjY+h/2,fixed,L,h,t,m);if(jjO.cope)jjBox(c,jjY+h+.06,fixed,L+.08,.12,t+.14,jjO.cope);}
      else{jjBox(fixed,jjY+h/2,c,t,h,L,m);if(jjO.cope)jjBox(fixed,jjY+h+.06,c,t+.14,.12,L+.08,jjO.cope);}
      if(jjO.merlon){const n=Math.max(1,Math.round(L/jjO.merlon)),mw=jjO.merlon*.5,mh=jjO.merlonH||.5,top=jjY+h+(jjO.cope?.12:0)+mh/2;
        for(let i=0;i<n;i++){const p=s[0]+L*(i+.5)/n;if(alongX)jjBox(p,top,fixed,mw,mh,t,jjO.merlonMat||m);else jjBox(fixed,top,p,t,mh,mw,jjO.merlonMat||m);}}}};
  if(skip.indexOf('f')<0)run('f',jjX0,jjX1,jjZ1-t/2,true);
  if(skip.indexOf('b')<0)run('b',jjX0,jjX1,jjZ0+t/2,true);
  if(skip.indexOf('l')<0)run('l',jjZ0,jjZ1,jjX0+t/2,false);
  if(skip.indexOf('r')<0)run('r',jjZ0,jjZ1,jjX1-t/2,false);}
// a free-standing straight wall (axis-aligned) with a marble cap and merlons
function jjHouseWallRun(jjX0,jjZ0,jjX1,jjZ1,jjH,jjO){jjO=jjO||{};const t=jjO.t||.32,alongX=Math.abs(jjX1-jjX0)>Math.abs(jjZ1-jjZ0),L=alongX?Math.abs(jjX1-jjX0):Math.abs(jjZ1-jjZ0),cx=(jjX0+jjX1)/2,cz=(jjZ0+jjZ1)/2,m=jjO.mat||'brick';
  if(alongX){jjBox(cx,jjH/2,cz,L,jjH,t,m);jjBox(cx,jjH+.07,cz,L+.1,.14,t+.12,jjO.cap||'marble');}else{jjBox(cx,jjH/2,cz,t,jjH,L,m);jjBox(cx,jjH+.07,cz,t+.12,.14,L+.1,jjO.cap||'marble');}
  if(jjO.base){if(alongX)jjBox(cx,jjO.base/2,cz,L+.06,jjO.base,t+.08,jjO.baseMat||'brickDeep');else jjBox(cx,jjO.base/2,cz,t+.08,jjO.base,L+.06,jjO.baseMat||'brickDeep');}
  if(jjO.merlon){const n=Math.max(1,Math.round(L/jjO.merlon)),mw=jjO.merlon*.5;for(let i=0;i<n;i++){const p=-L/2+L*(i+.5)/n;if(alongX)jjBox(cx+p,jjH+.14+.25,cz,mw,.5,t,jjO.merlonMat||m);else jjBox(cx,jjH+.14+.25,cz+p,t,.5,mw,jjO.merlonMat||m);}}}

/* ==== arched wall panels and colonnades (real openings, instanced) ==== */
function jjHouseArchGeo(jjW,jjH,jjCxs,jjOw,jjSpring,jjRise,jjD){
  return jjHouseGeo(['aw',jjW,jjH,jjCxs.map(jjHouseN).join(':'),jjOw,jjSpring,jjRise,jjD].map(jjHouseN).join('_'),()=>{
    const s=new THREE.Shape(),N=16;s.moveTo(-jjW/2,0);
    for(const cx of jjCxs){s.lineTo(cx-jjOw/2,0);if(jjSpring>.001)s.lineTo(cx-jjOw/2,jjSpring);
      for(let i=1;i<N;i++){const a=Math.PI-Math.PI*i/N;s.lineTo(cx+Math.cos(a)*jjOw/2,jjSpring+Math.sin(a)*jjRise);}
      if(jjSpring>.001)s.lineTo(cx+jjOw/2,jjSpring);s.lineTo(cx+jjOw/2,0);}
    s.lineTo(jjW/2,0);s.lineTo(jjW/2,jjH);s.lineTo(-jjW/2,jjH);
    const g=new THREE.ExtrudeGeometry(s,{depth:jjD,bevelEnabled:false});g.translate(0,0,-jjD/2);return g;});}
function jjHouseRingGeo(jjOw,jjRise,jjT,jjD){
  return jjHouseGeo(['ring',jjOw,jjRise,jjT,jjD].map(jjHouseN).join('_'),()=>{
    const iw=Math.max(.08,jjOw/2-.022),ir=Math.max(.08,jjRise-.022),s=new THREE.Shape(),N=16;s.moveTo(-jjOw/2-jjT,0);
    for(let i=1;i<=N;i++){const a=Math.PI-Math.PI*i/N;s.lineTo(Math.cos(a)*(jjOw/2+jjT),Math.sin(a)*(jjRise+jjT));}
    s.lineTo(iw,0);for(let i=1;i<N;i++){const a=Math.PI*i/N;s.lineTo(Math.cos(a)*iw,Math.sin(a)*ir);}s.lineTo(-iw,0);
    const g=new THREE.ExtrudeGeometry(s,{depth:jjD,bevelEnabled:false});g.translate(0,0,-jjD/2);return g;});}
function jjHouseArchWall(jjX,jjY,jjZ,jjW,jjH,jjCxs,jjOw,jjSpring,jjRy,jjO){jjO=jjO||{};
  const rise=jjO.rise||jjOw/2,d=jjO.d||.5,mat=jjO.mat||'brick';
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    const g=jjHouseArchGeo(jjW,jjH,jjCxs,jjOw,jjSpring,rise,d);
    jjPut('jj_house_aw_'+[jjW,jjH,jjCxs.map(jjHouseN).join(':'),jjOw,jjSpring,rise,d].map(jjHouseN).join('_')+'_'+mat,g,JMAT[mat],jjX,jjY,jjZ,1,1,1,undefined,null);
    if(jjO.trim!==false){const t=jjO.trimT||.2,rg=jjHouseRingGeo(jjOw,rise,t,d+.12);
      for(const cx of jjCxs){jjPut('jj_house_ring_'+[jjOw,rise,t,d+.12].map(jjHouseN).join('_')+'_'+(jjO.trimMat||'marble'),rg,JMAT[jjO.trimMat||'marble'],jjX+cx,jjY+jjSpring,jjZ,1,1,1,undefined,null);
        if(jjO.key)jjBox(jjX+cx,jjY+jjSpring+rise+t*.4,jjZ+d/2+.08,.3,t+.3,.18,jjO.key);}}});}
function jjHouseCol(jjX,jjY,jjZ,jjR,jjH,jjPat){
  jjBox(jjX,jjY+.15,jjZ,jjR*2.7,.3,jjR*2.7,'marble');jjCylinder(jjX,jjY+.38,jjZ,jjR*1.25,.16,'marble',undefined,16);
  const sh=jjH-.96;jjCylinder(jjX,jjY+.46+sh/2,jjZ,jjR,sh,jjPat==='marble'||jjPat==='brick'?jjPat:'shaft_'+jjPat,undefined,32);
  jjCylinder(jjX,jjY+jjH-.42,jjZ,jjR*1.22,.16,'marble',undefined,16);jjBox(jjX,jjY+jjH-.17,jjZ,jjR*2.8,.34,jjR*2.8,'marble');}
function jjHouseColonnade(jjX,jjY,jjZ,jjN,jjBay,jjColH,jjSpH,jjRy,jjO){jjO=jjO||{};
  const r=jjO.r||.3,span=jjN*jjBay,pats=jjO.patterns||['diamond'],cw=r*2.8,ow=jjBay-cw+.02,rise=Math.min(ow/2,jjSpH-.3),d=jjO.d||.6;
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    for(let i=0;i<=jjN;i++){if(jjO.ends===false&&(i===0||i===jjN))continue;jjHouseCol(jjX-span/2+i*jjBay,jjY,jjZ,r,jjColH,pats[i%pats.length]);}
    const cxs=[];for(let i=0;i<jjN;i++)cxs.push(-span/2+jjBay*(i+.5));
    jjHouseArchWall(jjX,jjY+jjColH,jjZ,span+cw,jjSpH,cxs,ow,0,0,{rise,d,mat:jjO.mat||'brick',trimMat:jjO.trimMat,key:jjO.key});
    if(jjO.cornice!==false)jjBox(jjX,jjY+jjColH+jjSpH+.1,jjZ,span+cw+.3,.2,d+.3,jjO.corniceMat||'marble');
    if(jjO.rail)for(let i=0;i<jjN;i++)if(!(jjO.railSkip&&jjO.railSkip.indexOf(i)>=0))jjBox(jjX+cxs[i],jjY+.5,jjZ,ow,.9,.22,jjO.rail);});}

/* ==== windows, doors, lamps, portholes ==== */
// y = sill, z = wall face. Registers wall+band opening via jjRegOpening so hollow walls & string courses never block glass!
function jjHouseWin(jjX,jjY,jjZ,jjW,jjH,jjRy,jjO){jjO=jjO||{};const t=jjO.t||.2,fm=jjO.frame||'marble';
  jjRegOpening(jjX,jjY,jjY+jjH,jjZ,jjW,jjRy,{});
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    jjBox(jjX,jjY+jjH/2,jjZ+.03,jjW,jjH,.04,'glass');
    if(jjO.arch)jjHouseArchWall(jjX,jjY,jjZ+.07,jjW+2*t,jjH+t,[0],jjW,jjH-jjW/2,0,{d:.18,mat:fm,trim:false});
    else{jjBox(jjX-jjW/2-t/2,jjY+jjH/2,jjZ+.08,t,jjH,.14,fm);jjBox(jjX+jjW/2+t/2,jjY+jjH/2,jjZ+.08,t,jjH,.14,fm);jjBox(jjX,jjY+jjH+t/2,jjZ+.09,jjW+2*t+(jjO.lintelX||.1),t,.16,jjO.lintel||fm);}
    if(jjO.sill!==false)jjBox(jjX,jjY-.06,jjZ+.12,jjW+2*t+.16,.12,.26,jjO.sillMat||fm);
    if(jjO.hood)jjBox(jjX,jjY+jjH+t+.08,jjZ+.26,jjW+2*t+.3,.1,.52,jjO.hood);
    if(jjO.shutter)for(const s of [-1,1])jjBox(jjX+s*(jjW/2+t+jjW*.25),jjY+jjH*.45,jjZ+.06,jjW*.48,jjH*.9,.07,jjO.shutter);
    if(jjO.bars)for(let i=1;i<4;i++)jjBox(jjX-jjW/2+jjW*i/4,jjY+jjH/2,jjZ+.1,.04,jjH,.04,'iron');});}

// y = threshold, z = wall face. Registers explicit portal via jjRegDoor + jjDoorLeafBox + jjRegOpening!
function jjHouseDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjO){jjO=jjO||{};const t=jjO.t||.28,fm=jjO.frame||'marble';
  jjRegDoor(jjX,jjY,jjZ,jjW,jjH,jjRy,jjO);
  jjRegOpening(jjX,jjY,jjY+jjH,jjZ,jjW,jjRy,{isDoor:true});
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    const leafMat=jjO.leaf||'wood';
    if(jjW>=1.75){
      for(const s of [-1,1])jjDoorLeafBox(jjX+s*jjW/4,jjY+jjH/2,jjZ+.04,jjW/2-.03,jjH-.03,.07,leafMat,0);
    }else{
      jjDoorLeafBox(jjX,jjY+jjH/2,jjZ+.04,jjW-.04,jjH-.03,.07,leafMat,0);
    }
    if(jjO.arch)jjHouseArchWall(jjX,jjY,jjZ+.08,jjW+2*t,jjH+t,[0],jjW,jjH-jjW/2,0,{d:.18,mat:fm,trim:false});
    else{jjBox(jjX-jjW/2-t/2,jjY+jjH/2,jjZ+.08,t,jjH,.14,fm);jjBox(jjX+jjW/2+t/2,jjY+jjH/2,jjZ+.08,t,jjH,.14,fm);jjBox(jjX,jjY+jjH+.11,jjZ+.1,jjW+2*t+.24,.22,.22,jjO.lintel||fm);}
    jjBox(jjX,jjY+.04,jjZ+.24,jjW+2*t,.08,.48,jjO.step||fm);
    if(jjO.lamps)for(const s of [-1,1])jjHouseLamp(jjX+s*(jjW/2+t+.32),jjY+Math.min(jjH*.8,2.4),jjZ);});}
function jjHouseLamp(jjX,jjY,jjZ){jjBox(jjX,jjY+.25,jjZ+.2,.06,.06,.4,'iron');jjBox(jjX,jjY+.02,jjZ+.38,.2,.3,.2,'glow');jjBox(jjX,jjY+.2,jjZ+.38,.28,.06,.28,'iron');}
function jjHousePorthole(jjX,jjY,jjZ,jjRy,jjR,jjFrame){
  const torus=jjHouseGeo('torus',()=>new THREE.TorusGeometry(1,.17,8,28)),disc=jjHouseGeo('disc',()=>new THREE.CircleGeometry(1,24));
  jjRegOpening(jjX,jjY-jjR*.55,jjY+jjR*.55,jjZ,jjR*1.1,jjRy,{});
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    jjPut('jj_house_rim_brickDeep',JJGEO.cyl,JMAT.brickDeep,jjX,jjY,jjZ,jjR,.20,jjR,undefined,qEuler(Math.PI/2,0,0));
    jjHousePutGeo('torus',torus,jjFrame||'marble',jjX,jjY,jjZ+.12,jjR*.84,jjR*.84,jjR*.84);
    jjHousePutGeo('disc',disc,'glass',jjX,jjY,jjZ+.16,jjR*.7,jjR*.7,1);});}

/* ==== domes, vaults, finials ==== */
function jjHouseOnionGeo(){return jjHouseGeo('onion',()=>new THREE.LatheGeometry([[0,0],[1,0],[1.1,.1],[1.17,.24],[1.14,.38],[1,.5],[.78,.62],[.52,.73],[.3,.83],[.15,.91],[.06,.97],[0,1]].map(q=>new THREE.Vector2(q[0],q[1])),24));}
function jjHouseOnion(jjX,jjY,jjZ,jjR,jjH,jjMat,jjFin){jjHousePutGeo('onion',jjHouseOnionGeo(),jjMat,jjX,jjY,jjZ,jjR,jjH,jjR);if(jjFin!==false)jjHouseFinial(jjX,jjY+jjH-.02,jjZ,jjR*.4,jjFin||'gold');}
function jjHouseFinial(jjX,jjY,jjZ,jjS,jjMat){const ball=jjHouseGeo('ball',()=>new THREE.SphereGeometry(1,12,8));
  jjCylinder(jjX,jjY+jjS*.2,jjZ,jjS*.14,jjS*.4,jjMat);jjHousePutGeo('ball',ball,jjMat,jjX,jjY+jjS*.55,jjZ,jjS*.22,jjS*.22,jjS*.22);jjCylinder(jjX,jjY+jjS*1.05,jjZ,jjS*.05,jjS*.8,jjMat);}
function jjHouseHemi(jjX,jjY,jjZ,jjR,jjMat){jjHousePutGeo('hemi',jjHouseGeo('hemi',()=>new THREE.SphereGeometry(1,20,10,0,TAU,0,Math.PI/2)),jjMat,jjX,jjY,jjZ,jjR,jjR,jjR);}
function jjHouseBarrelGeo(){return jjHouseGeo('barrel',()=>{const s=new THREE.Shape();s.moveTo(1,0);for(let i=1;i<=20;i++){const a=Math.PI*i/20;s.lineTo(Math.cos(a),Math.sin(a));}const g=new THREE.ExtrudeGeometry(s,{depth:1,bevelEnabled:false});g.translate(0,0,-.5);return g;});}
function jjHouseBarrel(jjX,jjY,jjZ,jjW,jjLen,jjRise,jjRy,jjMat){jjHousePutGeo('barrel',jjHouseBarrelGeo(),jjMat,jjX,jjY,jjZ,jjW/2,jjRise,jjLen,jjRy?qEuler(0,jjRy,0):null);}

/* ==== stairs, oriels, kiosks, spire ==== */
function jjHouseStair(jjX,jjY,jjZ,jjW,jjRun,jjRise,jjN,jjRy,jjO){jjO=jjO||{};
  const sh=jjRise/jjN,sd=jjRun/jjN,base=jjO.base===undefined?jjY:jjO.base,mat=jjO.mat||'marble',ct=jjO.cheekT||.25,chh=jjO.cheekH===undefined?.8:jjO.cheekH;
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    for(let i=0;i<jjN;i++){const top=jjY+sh*(i+1),zc=jjZ+jjRun/2-sd*(i+.5);
      jjBox(jjX,(base+top)/2,zc,jjW,top-base,sd+.02,mat);
      if(jjO.tread)jjBox(jjX,top-.03,zc+.02,jjW+.04,.06,sd+.04,jjO.tread);
      for(const s of (jjO.cheek||[]))jjBox(jjX+s*(jjW/2+ct/2),(base+top+chh)/2,zc,ct,top+chh-base,sd+.02,jjO.cheekMat||mat);}});}
function jjHouseJharokha(jjX,jjY,jjZ,jjW,jjH,jjDep,jjRy,jjO){jjO=jjO||{};const m=jjO.mat||'brickYellow',tr=jjO.trim||'marble',zc=jjZ+jjDep/2;
  const sill=Math.min(.58,jjH*.30),lh=.38,wh=jjH-sill-lh,y0=jjY+.1,wy=y0+sill+wh/2;
  jjRegOpening(jjX,y0+sill-.02,y0+sill+wh+.02,jjZ,jjW-.28,jjRy,{isBay:true});
  jjWithYaw(jjX,jjY,jjZ,jjRy,()=>{
    const nb=jjW>2.2?3:2;
    for(let i=0;i<nb;i++){const bx=jjX-jjW/2+.22+(jjW-.44)*i/(nb-1);for(let k=0;k<3;k++){const bd=jjDep*(1-k*.3);jjBox(bx,jjY-.23-k*.26,jjZ+bd/2,.24,.26,bd,k===0?tr:m);}}
    jjBox(jjX,jjY,zc,jjW+.14,.2,jjDep+.14,tr);
    // 3-sided parapet + cushioned interior window seat + 3 thin glass panes (hollow see-through bay into room!)
    jjBox(jjX,y0+sill/2,jjZ+jjDep-.06,jjW,sill,.12,m);
    for(const s of [-1,1])jjBox(jjX+s*(jjW/2-.06),y0+sill/2,zc,.12,sill,jjDep-.12,m);
    jjBox(jjX,y0+sill-.04,zc-.04,jjW-.24,.08,jjDep-.16,'brocade');
    jjBox(jjX,y0+sill+.03,jjZ+jjDep-.05,jjW+.1,.06,.16,tr);
    for(const s of [-1,1])jjBox(jjX+s*(jjW/2-.03),y0+sill+.03,zc,.16,.06,jjDep+.08,tr);
    const gm=jjO.glass||'glass';
    jjBox(jjX,wy,jjZ+jjDep-.09,jjW-.24,wh,.04,gm);
    for(const s of [-1,1])jjBox(jjX+s*(jjW/2-.09),wy,zc,.04,wh,jjDep-.22,gm);
    for(const s of [-1,1])for(const f of [0,1])jjBox(jjX+s*(jjW/2-.08),wy,jjZ+.08+f*(jjDep-.16),.16,wh,.16,tr);
    for(let i=1;i<3;i++)jjBox(jjX-jjW/2+jjW*i/3,wy,jjZ+jjDep-.08,.09,wh,.09,tr);
    if(jjO.lattice)for(let i=1;i<4;i++)jjBox(jjX,y0+sill+wh*i/4,jjZ+jjDep-.09,jjW-.2,.04,.04,tr);
    jjBox(jjX,y0+sill+wh+lh/2,zc,jjW,lh,jjDep,m);
    const top=y0+jjH;
    if(jjO.roof==='pent'){jjHouseBoxQ(jjX,top+.22,zc+.12,jjW+.4,.12,jjDep+.65,'tile',qEuler(.38,0,0));}
    else{jjBox(jjX,top+.06,zc+.12,jjW+.5,.12,jjDep+.45,tr);
      if(jjO.roof==='dome')jjDome(jjX,top+.12,zc,Math.min(jjW,jjDep)*.62,{kind:jjO.kind||'terracotta',shape:'hemi'});
      else if(jjO.roof==='bangla')jjHouseBarrel(jjX,top+.12,zc,jjDep+.1,jjW+.1,.55,Math.PI/2,jjO.kind==='gold'?'domeGold':'tile');
      else if(jjO.roof==='onion'){const orr=Math.min(jjW,jjDep)*.5;jjCylinder(jjX,top+.24,zc,orr,.24,tr,undefined,16);jjHouseOnion(jjX,top+.36,zc,orr,orr*2.1,jjO.kind==='gold'?'domeGold':'terracotta',jjO.kind==='gold'?'gold':'marble');}}});}
function jjHouseChhatri(jjX,jjY,jjZ,jjS,jjO){jjO=jjO||{};const n=jjO.n||4,ch=jjO.h||jjS*1.05,cr=jjO.cr||Math.max(.1,jjS*.065),kind=jjO.dome||'gold',dm=kind==='gold'?'domeGold':kind;
  if(n===4)jjBox(jjX,jjY+.15,jjZ,jjS+.5,.3,jjS+.5,'marble');else jjCylinder(jjX,jjY+.15,jjZ,jjS*.5+.3,.3,'marble',undefined,16);
  const pts=[];if(n===4){for(const a of [-1,1])for(const b of [-1,1])pts.push([a*jjS/2,b*jjS/2]);}else for(let i=0;i<n;i++){const a=i*TAU/n+Math.PI/n;pts.push([Math.cos(a)*jjS/2,Math.sin(a)*jjS/2]);}
  for(const p of pts){jjBox(jjX+p[0],jjY+.4,jjZ+p[1],cr*2.6,.2,cr*2.6,'marble');jjCylinder(jjX+p[0],jjY+.3+ch/2,jjZ+p[1],cr,ch,'marble',undefined,16);jjBox(jjX+p[0],jjY+.3+ch-.1,jjZ+p[1],cr*2.8,.2,cr*2.8,'marble');}
  const y=jjY+.3+ch;
  if(n===4){jjBox(jjX,y+.12,jjZ,jjS+cr*3,.24,jjS+cr*3,'marble');jjBox(jjX,y+.29,jjZ,jjS+.8,.1,jjS+.8,'marble');}
  else{jjCylinder(jjX,y+.12,jjZ,jjS/2+cr*1.6,.24,'marble',undefined,16);jjCylinder(jjX,y+.29,jjZ,jjS/2+.42,.1,'marble',undefined,16);}
  const dr=jjS*.4;jjCylinder(jjX,y+.5,jjZ,dr,.36,'marble',undefined,16);
  if(jjO.shape==='onion'){jjHouseOnion(jjX,y+.68,jjZ,dr,dr*2,dm,kind==='gold'?'gold':'marble');return y+.68+dr*2.4;}
  jjHouseHemi(jjX,y+.68,jjZ,dr*1.02,dm);jjHouseFinial(jjX,y+.68+dr,jjZ,dr*.5,kind==='gold'?'gold':'marble');return y+.68+dr*1.6;}
function jjHouseSpire(jjX,jjY,jjZ,jjR,jjO){jjO=jjO||{};const st=jjO.stages||3,sh=jjO.stageH||3.2,mats=jjO.mats||['brick','shaft_chevron','brickYellow'],ports=jjO.ports||[0,Math.PI/2,-Math.PI/2];
  let y=jjY,r=jjR;
  for(let i=0;i<st;i++){
    jjCylinder(jjX,y+sh/2,jjZ,r,sh,mats[i%mats.length],undefined,32);
    jjCylinder(jjX,y+.14,jjZ,r*1.07,.28,'brickDeep',undefined,32);
    jjCylinder(jjX,y+sh*.62,jjZ,r*1.02,.14,'marble',undefined,32);
    const pr=Math.min(.6,r*.26);for(const a of ports)jjHousePorthole(jjX+Math.sin(a)*r,y+sh*.36,jjZ+Math.cos(a)*r,a,pr,jjO.frame||'gold');
    const top=y+sh;
    jjCylinder(jjX,top-.3,jjZ,r*1.08,.2,'brickYellow',undefined,32);jjCylinder(jjX,top-.12,jjZ,r*1.18,.18,'marble',undefined,32);jjCylinder(jjX,top+.04,jjZ,r*1.28,.16,'brick',undefined,32);
    if(i===0&&jjO.balcony!==false)for(let k=0;k<16;k++){const a=k*TAU/16;jjBox(jjX+Math.cos(a)*r*1.2,top+.4,jjZ+Math.sin(a)*r*1.2,.32,.56,.24,'brickYellow',undefined,-a+Math.PI/2);}
    y=top+.12;r*=jjO.taper||.78;}
  jjCylinder(jjX,y+.3,jjZ,r*.9,.6,'brickYellow',undefined,32);jjCylinder(jjX,y+.64,jjZ,r*.98,.1,'marble',undefined,32);
  jjHouseOnion(jjX,y+.68,jjZ,r*.9,r*2.3,jjO.dome||'domeGold','gold');
  return y+.68+r*2.3;}

/* ==== planting spots (local points; plants are never part of a building) ==== */
const JJHOUSE_SPOTS={
  poorA:[[-.8,6.16,-2.9],[-0.4,0,3.9],[3.3,0,3.15]],
  poorB:[[-2.3,6.1,-1.8],[1.2,6.1,-1.9],[-2.2,0,3.95]],
  poorC:[[0,0,0],[3.15,0,3.1],[1.6,3.46,-2.4]],
  midA:[[-1.9,4.64,3.92],[1.9,4.64,3.92],[3.5,7.44,-3.6],[-4.2,7.44,.4]],
  midB:[[-4.1,4.16,-2.0],[-1.8,4.16,-2.0],[-4.4,.6,1.9]],
  midC:[[-2,7.85,-5.0],[2,7.85,-5.0],[-5.4,5.27,5.6],[5.4,5.27,5.6]],
  richA:[[-4.6,1.56,2.9],[4.6,1.56,2.9],[-4.6,1.56,-4.4],[4.6,1.56,-4.4],[-5,0,11.4],[5,0,11.4]],
  richB:[[-7.8,2.7,6.4],[7.8,2.7,6.4],[-7.8,2.7,-11],[7.8,2.7,-11],[-6.2,0,10.6],[6.2,0,10.6]],
  richC:[[-.35,0,-.1],[7.35,0,-.1],[-.35,0,7.1],[7.35,0,7.1],[9.8,0,-3.0],[-1.6,0,9.8]]};

/* ==== POOR A: party-wall pair ==== */
function buildJjHousePoorA(jjG,jjO){reseed(9110+(jjO.v|0));
  const LX0=-4,LX1=0,LZ0=-3.5,LZ1=3.4,LH=6,RX0=0,RX1=3.7,RZ1=2.6,RH=3.4,fr={frame:'brickDeep',lintel:'wood'};
  const hole1=[-1.54,-.30,-1.65,2.22],hole2=[-3.70,-2.48,-2.12,1.75];
  // Left two-storey house: hollow shell + interior stairs to upper floor & rooftop mumty
  jjHouseBlock(LX0,LX1,LZ0,LZ1,0,LH,'ochre',{base:1.05,baseMat:'brickDeep',bands:[3.05],bandMat:'brickDeep',bandH:.14,cap:'brickDeep',
    roofHole:hole2,openings:{f:[[-2.75-.54,-2.75+.54,0,2.18]]}});
  jjIntSlab(-3.7,-.3,-3.2,3.1,3.05,.18,'ochre',hole1);
  jjHouseWalkStair(1.85,-1.65,-.88,1.14,.08,3.05,false,'wood');jjHouseStairRail(-1.65,1.85,-1.55,3.05,false,'wood');
  jjHouseWalkStair(-1.75,1.75,-3.12,1.14,3.05,LH+.16,false,'wood');jjHouseStairRail(-1.75,1.75,-2.46,3.05,false,'wood');
  jjHouseParapet(LX0,LX1,LZ0,LZ1,LH+.16,{h:.75,t:.24,mat:'ochre',cope:'brickDeep'});
  jjHouseDoor(-2.75,0,LZ1,1.08,2.18,0,{frame:'brickDeep',lintel:'marble',step:'brickDeep',t:.16});
  jjHouseWin(-1,1.3,LZ1,.7,.8,0,Object.assign({bars:true},fr));
  jjHouseWin(-2.8,3.75,LZ1,.7,.95,0,Object.assign({shutter:'wood'},fr));jjHouseWin(-1,3.75,LZ1,.7,.95,0,Object.assign({shutter:'wood'},fr));
  jjBox(-1,3.6,LZ1+.3,1.5,.1,.6,'wood');for(const s of [-1,1])jjBeam([-1+s*.6,3.55,LZ1+.58],[-1+s*.6,3.0,LZ1+.02],.04,'wood');
  jjHouseWin(LX0,3.9,-.4,.6,.8,-Math.PI/2,fr);jjHouseWin(LX0,1.4,-1.6,.6,.7,-Math.PI/2,Object.assign({bars:true},fr));
  // Hollow stair hut (mumty) on the roof, with door hinged against front wall opening onto shaded roof terrace
  jjHouseBlock(-3.92,-2.28,-2.05,3.28,LH+.16,LH+2.52,'ochre',{hollow:true,wt:.22,noFloor:true,cap:'brickDeep',
    openings:{r:[[2.46-.54,2.46+.54,LH+.16,LH+.16+2.15]]}});
  jjHouseDoor(-2.28,LH+.16,2.46,1.06,2.15,Math.PI/2,{frame:'brickDeep',lintel:'wood',t:.12});
  // Canvas awning on four poles over the right/front terrace
  const ay=LH+.16;for(const px of [-2.05,-.38])for(const pz of [-1.1,2.95])jjBeam([px,ay,pz],[px,ay+(pz<0?2.25:2.0),pz],.05,'wood');
  jjHouseBoxQ(-1.22,ay+2.14,.92,1.95,.04,4.2,'canvas',qEuler(.06,0,0));
  jjBox(-1.22,ay+1.86,3.0,1.95,.3,.03,'canvas');jjBox(-1.22,ay+.22,.45,.86,.4,1.65,'wood');
  // Ground hearth + meal + takht zone (leaving 1.25 m straight walk corridor from front door to stair!)
  jjKitchenHearth(-1.05,.08,2.68,Math.PI);
  jjBox(-2.45,.088,-.45,1.35,.016,3.1,'carpetA');jjTakhtDivan(-3.24,.08,-.35,0,1.72,1);jjMealLowTable(-2.35,.08,-2.35,0);
  jjBox(-2.25,2.45,.2,.18,.24,.18,'glow');jjRegFixture(-2.25,2.35,.2,'lantern',1.1,7.5);
  // Upper private bedroom: real charpoy bed in sunny front alcove (z in [1.85, 3.08]) + chest & rug in rear alcove!
  jjBedCharpoy(-2.62,3.05,2.48,Math.PI/2,1);
  jjBox(-.95,3.065,-2.52,1.15,.016,1.10,'carpetB');jjBox(-.95,3.30,-2.68,.80,.50,.46,'woodCarved');jjBox(-.95,3.56,-2.68,.84,.04,.50,'gold');
  jjBox(-1.98,5.40,0,.18,.24,.18,'glow');jjRegFixture(-1.98,5.30,0,'lantern',1.1,7.5);

  // Right one-storey vaulted house: hollow & zoned with front hearth, jali divider & rear charpoy bed!
  jjHouseBlock(RX0,RX1,LZ0,RZ1,0,RH,'brickDeep',{base:.5,baseMat:'brickDark',bands:[RH-.1],bandMat:'brick',bandH:.2,
    openings:{f:[[1.25-.54,1.25+.54,0,2.16]]}});
  jjHouseBarrel((RX0+RX1)/2,RH,(LZ0+RZ1)/2,RX1-RX0-.04,RZ1-LZ0+.16,1.05,0,'ochre');
  jjBox(1.85,RH+.42,RZ1+.09,.42,.3,.04,'brickDark');
  jjHouseDoor(1.25,0,RZ1,1.08,2.16,0,{frame:'brick',lintel:'marble',step:'brickDeep',t:.16});
  jjHouseWin(2.85,1.25,RZ1,.62,.72,0,Object.assign({shutter:'wood'},fr));
  jjBox(2.85,.23,RZ1+.48,1.3,.46,.9,'brickDeep');
  jjBeam([RX1,RH+.12,-.4],[RX1+.38,RH+.06,-.4],.06,'wood');
  jjHouseWin(RX1,1.5,-1.5,.55,.65,Math.PI/2,Object.assign({bars:true},fr));
  jjJaliScreen(2.45,.08,-.55,1.62,1.82,0);
  jjFurnishRoom(.3,3.4,-3.2,2.3,.08,'cottage_all',[[.6,1.95,.8,2.3],[1.55,3.35,-.72,-.38]],13);
  jjReg('Party-wall house (two storeys)',-2,0,3.8,8.4,{part:'house'});jjReg('Vaulted house',1.85,-.45,3.2,4.5,{part:'house'});}

/* ==== POOR B: narrow house, external + internal stairs ==== */
function buildJjHousePoorB(jjG,jjO){reseed(9120+(jjO.v|0));
  const X0=-2.85,X1=1.75,Z0=-2.525,Z1=3.475,H=6.1,fr={frame:'brickDeep',lintel:'wood'};
  const hole1=[-2.55,-1.28,-1.15,1.90];
  jjHouseBlock(X0,X1,Z0,Z1,0,H,'ochre',{base:1.2,baseMat:'brick',bands:[3.1],bandMat:'brickDeep',bandH:.14,cap:'brickDeep',
    openings:{f:[[-.6-.54,-.6+.54,0,2.20]],r:[[-1.65-.53,-1.65+.53,3.1,5.25]]}});
  jjIntSlab(-2.55,1.45,-2.225,3.175,3.1,.18,'ochre',hole1);
  jjHouseWalkStair(1.50,-1.15,-1.96,1.14,.08,3.1,false,'wood');jjHouseStairRail(-1.15,1.50,-1.26,3.1,false,'wood');
  jjHouseParapet(X0,X1,Z0,Z1,H+.16,{h:.85,t:.24,mat:'ochre',cope:'brickDeep',gap:{side:'b',a:X0,b:X0+1.30}});
  // External flight 1 up right side, corner landing, flight 2 along back to roof terrace
  jjHouseStair(2.33,0,.525,1.14,6.1,3.1,15,0,{mat:'brick',tread:'brickDeep',cheek:[1],cheekT:.2,cheekH:.45});
  jjBox(2.33,1.55,-3.08,1.14,3.1,1.14,'brick');jjBox(2.33,3.07,-3.08,1.18,.06,1.18,'brickDeep');
  jjBox(3.0,3.5,-3.08,.2,.8,1.14,'brick');
  jjHouseStair(-.525,3.1,-3.08,1.14,4.6,3.16,15,Math.PI/2,{base:0,mat:'brick',tread:'brickDeep',cheek:[1],cheekT:.2,cheekH:.45});
  jjHouseDoor(X1,3.1,-1.65,1.06,2.15,Math.PI/2,{frame:'brickDeep',lintel:'wood',step:'brickDeep',t:.12});
  // Front & windows
  jjHouseDoor(-.6,0,Z1,1.08,2.20,0,{frame:'brickDeep',lintel:'marble',step:'brickDeep',t:.16});
  jjHouseJharokha(-.6,3.55,Z1,1.7,1.9,.7,0,{mat:'wood',trim:'wood',roof:'pent',lattice:true});
  jjHouseWin(-2.1,1.4,Z1,.6,.72,0,Object.assign({bars:true},fr));jjHouseWin(1.05,3.85,Z1,.6,.9,0,Object.assign({shutter:'wood'},fr));
  jjHouseWin(X0,3.9,.4,.6,.85,-Math.PI/2,fr);jjHouseWin(X0,1.4,-1.2,.55,.65,-Math.PI/2,Object.assign({bars:true},fr));
  jjHouseWin(X1,1.4,1.4,.55,.65,Math.PI/2,Object.assign({bars:true},fr));
  // Chimney and roof furniture
  jjBox(1.15,H+.9,2.75,.7,1.8,.7,'brick');jjBox(1.15,H+1.86,2.75,.86,.12,.86,'brickDeep');jjBox(1.15,H+1.95,2.75,.4,.06,.4,'brickDark');
  jjRegFlue(1.15,H+1.98,2.75,'hearth_chimney');
  jjBox(-.5,H+.36,-.6,.85,.4,1.8,'wood');jjCylinder(-2.3,H+.5,1.9,.36,.68,'tile',undefined,16);
  jjFurnishRoom(-1.18,1.45,-2.22,3.17,.08,'living',[-1.18,.10,1.4,3.17],21);
  jjFurnishRoom(-1.18,1.45,-2.22,3.17,3.1,'poor_bed',[.2,1.45,-2.22,-.95],22);
  jjReg('Narrow house',-.55,.45,3.2,8.1,{part:'house'});jjReg('External stair',1.2,-1.6,2.6,6.4,{part:'stair'});}

/* ==== POOR C: L-plan round a yard ==== */
function buildJjHousePoorC(jjG,jjO){reseed(9130+(jjO.v|0));
  const H=3.3,fr={frame:'brickDeep',lintel:'wood'};
  // Back wing + Side wing connected at L-corner via an open interior archway (x = -2.3, z = -0.8)
  jjHouseBlock(-3.8,3.8,-3.8,-.8,0,H,'brick',{base:.6,baseMat:'brickDeep',cap:'brickDeep',
    openings:{f:[[-2.3-.68,-2.3+.68,0,2.45],[1.4-.54,1.4+.54,0,2.18]]}});
  jjHouseBlock(-3.8,-.8,-.8,3.8,0,H,'ochre',{base:.6,baseMat:'brickDeep',cap:'brickDeep',skipWalls:'b',
    openings:{r:[[1.4-.54,1.4+.54,0,2.18]]}});
  jjHouseIntArchTrim(-2.3,.08,-.95,1.36,2.42,true,'brickYellow');
  jjHouseParapet(-3.8,3.8,-3.8,-.8,H+.16,{h:.7,t:.24,mat:'brick',cope:'brickDeep',skip:'f'});
  jjBox(.45,H+.16+.35,-.92,2.5,.7,.24,'brick');jjBox(.45,H+.16+.76,-.92,2.58,.12,.38,'brickDeep');
  jjHouseParapet(-3.8,-.8,-.8,3.8,H+.16,{h:.45,t:.24,mat:'ochre',cope:'brickDeep',skip:'b'});
  // Domed room on side wing
  jjBox(-2.3,H+.3,1.5,2.7,.28,2.7,'ochre');jjCylinder(-2.3,H+.44+.28,1.5,1.24,.56,'ochre',undefined,16);jjCylinder(-2.3,H+1.04,1.5,1.3,.1,'brickDeep',undefined,16);
  jjHouseHemi(-2.3,H+1.08,1.5,1.2,'terracotta');jjCylinder(-2.3,H+2.38,1.5,.12,.4,'brickDeep',undefined,16);
  for(let k=0;k<4;k++){const a=k*Math.PI/2+Math.PI/4;jjBox(-2.3+Math.sin(a)*1.25,H+.72,1.5+Math.cos(a)*1.25,.3,.26,.06,'glass',undefined,a);}
  // Yard: paving, walls, WIDE-OPEN arched street gate (1.44 m wide, both leaves swung open!)
  jjBox(1.375,.03,1.375,4.35,.06,4.35,'brickDeep');
  jjHouseWallRun(-.8,3.675,.45,3.675,1.8,{t:.26,mat:'ochre',cap:'brickDeep',base:.4});jjHouseWallRun(2.55,3.675,3.8,3.675,1.8,{t:.26,mat:'ochre',cap:'brickDeep',base:.4});
  jjHouseWallRun(3.67,-.8,3.67,3.8,1.8,{t:.26,mat:'ochre',cap:'brickDeep',base:.4});
  jjHouseArchWall(1.5,0,3.675,2.25,2.85,[0],1.44,1.85,0,{d:.34,mat:'brickDeep',trim:false});jjBox(1.5,2.92,3.675,2.45,.16,.5,'brickDeep');
  for(const s of [-1,1])jjBox(1.5+s*.78,1.0,3.26,.06,1.9,.64,'wood',undefined,s*.22);
  // Bread oven (tucked in front-left yard corner clear of gate-to-door path), water jar on stand, and walkable masonry yard stair!
  jjCylinder(.05,.28,2.75,.62,.56,'brickDeep',undefined,16);jjHouseHemi(.05,.56,2.75,.58,'terracotta');jjBox(.05,.80,3.28,.36,.30,.12,'brickDark');jjCylinder(.20,1.22,2.62,.08,.3,'brickDeep',undefined,16);
  jjRegFlue(.20,1.37,2.62,'bread_oven');
  const jar=jjHouseGeo('jar',()=>new THREE.LatheGeometry([[0,0],[.16,0],[.28,.14],[.34,.38],[.29,.6],[.14,.74],[.13,.82],[.18,.86],[0,.86]].map(q=>new THREE.Vector2(q[0],q[1])),16));
  jjBox(-.25,.15,-.25,.7,.3,.5,'brickDeep');jjHousePutGeo('jar',jar,'terracotta',-.25,.3,-.25,1,1,1);jjHousePutGeo('jar',jar,'terracotta',-.45,0,2.75,.8,.8,.8);
  jjHouseStair(2.98,.06,1.05,1.12,3.7,H+.10,17,0,{mat:'brick',tread:'brickDeep'});
  // Doors, windows & furnishings
  jjHouseDoor(1.4,0,-.8,1.08,2.18,0,{frame:'brickDeep',lintel:'marble',step:'brickDeep',t:.15});
  jjHouseDoor(-.8,0,1.4,1.08,2.18,Math.PI/2,{frame:'brickDeep',lintel:'marble',step:'brickDeep',t:.15});
  jjHouseWin(-2.3,1.4,3.8,.7,.8,0,Object.assign({bars:true},fr));jjHouseWin(-3.8,1.4,1.5,.6,.75,-Math.PI/2,Object.assign({shutter:'wood'},fr));
  jjHouseWin(-3.8,1.4,-2.3,.6,.75,-Math.PI/2,fr);jjHouseWin(3.8,1.4,-2.3,.6,.75,Math.PI/2,Object.assign({bars:true},fr));jjHouseWin(-.2,1.35,-.8,.6,.7,0,Object.assign({shutter:'wood'},fr));
  jjFurnishRoom(-3.5,3.5,-3.5,-1.1,.08,'living',[[.6,2.2,-2.2,-1.1],[-3.1,-1.5,-2.0,-1.1]],31);
  jjFurnishRoom(-3.5,-1.1,-.6,3.5,.08,'poor_bed',[[-2.2,-1.1,.6,2.2],[-3.1,-1.5,-.6,.4]],32);
  jjReg('Yard house',-1,-1,4.2,4,{part:'house'});jjReg('Domed room',-2.3,1.5,1.6,5.8,{part:'dome'});jjReg('Yard',1.5,1.5,2.3,2,{part:'yard'});}

/* ==== MIDDLE A: stepped terraces ==== */
function buildJjHouseMidA(jjG,jjO){reseed(9140+(jjO.v|0));
  const X0=-5,X1=5,ZB=-5.3,P=.6,Y1=4,Y2=7.3,Y3=10.6,yel={bandMat:'brickYellow',bandH:.22};
  const T1=Y1+.15,T2=Y2+.16;
  const hole1=[-1.25,3.72,-5.0,-3.76],hole2=[-3.82,-.05,-3.02,-1.82];
  jjHouseBlock(-5.2,5.2,-5.5,4.6,0,P,'brickDeep',{bands:[.53],bandMat:'marble',bandH:.14});
  jjHouseStair(0,0,5.05,3,.9,P,3,0,{mat:'marble'});
  // Storey 1 (full depth): hollow ground reception hall + Flight 1 to Storey 2
  jjHouseBlock(X0,X1,ZB,4.4,P,Y1,'brick',Object.assign({bands:[1.2,2.75],noRoof:true,
    openings:{f:[[-.62,.62,P,P+2.45]]}},yel));
  jjIntSlab(X0-.15,X1+.15,ZB-.15,4.4+.15,T1,.16,'marble',hole1);
  jjHouseWalkStair(3.35,-1.25,-4.38,1.20,P+.08,T1,true,'wood');
  jjHouseStairRail(-1.25,3.35,-3.73,T1,true,'wood');
  jjHouseDoor(0,P,4.4,1.2,2.45,0,{arch:true});
  jjBox(0,3.55,4.92,2.7,.12,1.05,'marble');for(const s of [-1,1])for(let k=0;k<2;k++)jjBox(s*1.15,3.38-k*.24,4.4+.5*(1-k*.4),.2,.24,1*(1-k*.4),k?'brickYellow':'marble');
  for(const s of [-1,1])jjHouseWin(s*3.1,1.45,4.4,.9,1.6,0,{arch:true,shutter:'wood'});
  for(const s of [-1,1])for(const z of [-3,1.2])jjHouseWin(s*5,1.5,z,.8,1.4,s*Math.PI/2,{arch:true});
  jjHousePorthole(5,3.1,-.9,Math.PI/2,.5,'marble');
  // Terrace 1: parapet with marble coping, built-in planters
  jjHouseParapet(X0,X1,1.65,4.4,T1,{h:.85,t:.24,mat:'brick',cope:'marble',skip:'b'});
  for(const s of [-1,1]){jjBox(s*1.9,T1+.25,3.92,1.9,.5,.7,'brickYellow');jjBox(s*1.9,T1+.47,3.92,1.66,.08,.5,'brickDark');}
  // Storey 2: hollow salon behind arched loggia + Flight 2 into Storey 3
  jjHouseBlock(X0,X1,ZB,.25,T1,Y2,'brick',Object.assign({bands:[5.4],noFloor:true,noRoof:true,
    openings:{f:[[-.58,.58,T1,T1+2.32]]}},yel));
  for(const s of [-1,1])jjBox(s*4.78,(T1+Y2)/2,.75,.44,Y2-T1,1.0,'brick');
  jjHouseArchWall(0,T1,1.42,10,Y2-T1,[-3.15,0,3.15],2.3,1.15,0,{d:.46,mat:'brick'});
  for(const s of [-1,1])jjBox(s*3.15,T1+.45,1.5,2.3,.9,.2,'marble');
  jjHouseDoor(0,T1,.25,1.14,2.32,0,{arch:true});for(const s of [-1,1])jjHouseWin(s*3.15,T1+.9,.25,.8,1.5,0,{arch:true});
  for(const s of [-1,1])jjHouseWin(s*5,T1+1,-2.6,.8,1.4,s*Math.PI/2,{arch:true});
  jjIntSlab(X0-.15,X1+.15,ZB-.2,1.75,T2,.16,'marble',hole2);
  jjHouseWalkStair(-3.45,-.05,-2.42,1.18,T1,T2,true,'wood');
  jjHouseStairRail(-3.45,-.05,-3.05,T2,true,'wood');
  jjHouseParapet(X0,X1,ZB,1.65,T2,{h:.85,t:.24,mat:'brick',cope:'marble'});
  // Storey 3: hollow top chamber with oriel & side door out onto Terrace 2!
  jjHouseBlock(X0,2,ZB,-1.4,T2,Y3,'brick',Object.assign({bands:[8.35],noFloor:true,
    openings:{r:[[-3.55-.55,-3.55+.55,T2,T2+2.22]]}},yel));
  jjHouseJharokha(-1.5,8.05,-1.4,2,1.8,.75,0,{mat:'brickYellow',trim:'marble',roof:'dome',kind:'terracotta'});
  jjHouseWin(-4,8.15,-1.4,.75,1.4,0,{arch:true,shutter:'wood'});jjHouseWin(1,8.15,-1.4,.75,1.4,0,{arch:true,shutter:'wood'});
  jjHouseDoor(2,T2,-3.55,1.08,2.22,Math.PI/2,{arch:true});jjHouseWin(X0,8.2,-3.4,.75,1.3,-Math.PI/2,{arch:true});
  const T3=jjHouseCornice(X0,2,ZB,-1.4,Y3);
  jjHouseParapet(X0-.25,2.25,ZB-.25,-1.15,T3,{h:.45,t:.24,mat:'brick',merlon:.8,merlonMat:'brickYellow',merlonH:.45});
  // Engaged corner turret & chimney stack
  jjTurret(3.95,T1,3.35,.8,5.6,{kind:'terracotta',pattern:'ogee'});
  jjChimneyStack(-3,Y3,-4.15,{n:3,h:2.4,r:.3,seed:1,patterns:['spiral','diamond','chevron']});
  // Furnish all 3 storeys cleanly disjoint from hole1 & hole2!
  jjFurnishRoom(-4.7,4.7,-3.65,4.1,P+.08,'living',[-.9,.9,2.7,4.1],41);
  jjFurnishRoom(.15,4.7,-3.65,-.05,T1,'bedroom',[.15,1.0,-1.2,-.05],42);
  jjFurnishRoom(-4.7,1.7,-5.0,-3.12,T2,'upper',[.5,1.7,-4.3,-3.12],43);
  jjReg('Stepped house',0,-.4,5.6,11.4,{part:'house'});jjReg('Corner turret',3.95,3.35,1.2,11.4,{part:'turret'});jjReg('Chimney stack',-3,-4.15,1.4,15.3,{part:'chimney'});}

/* ==== MIDDLE B: tower house with a wing ==== */
function buildJjHouseMidB(jjG,jjO){reseed(9150+(jjO.v|0));
  jjHouseShift(-.55,-.55,()=>{
    const P=.6,TX=2,TH=13,F1=4.0,F2=7.05,F3=10.15;
    const h1=[3.54,4.7,-1.45,1.55],h2=[.55,3.45,1.54,2.7],h3=[.55,3.45,-2.7,-1.54];
    jjHouseBlock(-5,5,-3,3,0,P,'brickDeep',{bands:[.53],bandMat:'marble',bandH:.14});
    jjHouseStair(TX,0,3.45,2.4,.9,P,3,0,{mat:'marble'});
    // Hollow 4-storey tower connected to ground wing (open arch) & wing roof terrace (door)
    jjHouseBlock(-1,5,-3,3,P,TH,'bandBrick',{bands:[3.7,6.8,9.9],bandMat:'marble',bandH:.18,
      openings:{f:[[TX-.6,TX+.6,P,P+2.4]],l:[[-.7-.68,-.7+.68,P,P+2.45],[-.9-.54,-.9+.54,F1,F1+2.25]]}});
    jjHouseIntArchTrim(-.85,P+.08,-.7,1.36,2.42,false,'marble');
    jjIntSlab(-.7,4.7,-2.7,2.7,F1,.18,'ochre',h1);
    jjIntSlab(-.7,4.7,-2.7,2.7,F2,.18,'ochre',h2);
    jjIntSlab(-.7,4.7,-2.7,2.7,F3,.18,'ochre',h3);
    jjHouseWalkStair(1.55,-1.45,4.12,1.16,P+.08,F1,false,'wood');jjHouseStairRail(-1.45,1.55,3.50,F1,false,'wood');
    jjHouseWalkStair(.55,3.45,2.12,1.16,F1,F2,true,'wood');jjHouseStairRail(.55,3.45,1.50,F2,true,'wood');
    jjHouseWalkStair(3.45,.55,-2.12,1.16,F2,F3,true,'wood');jjHouseStairRail(.55,3.45,-1.50,F3,true,'wood');

    const C=jjHouseCornice(-1,5,-3,3,TH);
    jjHouseParapet(-1.3,5.3,-3.3,3.3,C,{h:.5,t:.28,mat:'brick',merlon:.75,merlonMat:'brickYellow',merlonH:.45});
    // Front: door, stacked oriels, flanking windows
    jjHouseDoor(TX,P,3,1.2,2.4,0,{arch:true});
    for(let k=0;k<3;k++)jjHouseJharokha(TX,4.25+k*3.1,3,2.2,2,.8,0,{mat:'brickYellow',trim:'marble',roof:k===2?'bangla':'chhajja'});
    for(const x of [0,4]){jjHousePorthole(x,2.35,3,0,.42,'marble');for(let k=0;k<3;k++)jjHouseWin(x,4.55+k*3.1,3,.62,1.3,0,{arch:true});}
    // Side and back faces
    for(let k=0;k<4;k++){const y=P+1.1+k*3.1;
      jjHouseWin(5,y,-.6,.75,1.4,Math.PI/2,{arch:true,shutter:k===0?'wood':undefined});jjHouseWin(TX,y,-3,.75,1.4,Math.PI,{arch:true});
      if(k>0)jjHouseWin(-1,y,.6,.75,1.4,-Math.PI/2,{arch:true});}
    jjHousePorthole(5,11.9,1.4,Math.PI/2,.45,'marble');
    // Onion on a drum
    jjCylinder(TX,C+.7,0,1.9,1.4,'brickYellow',undefined,32);jjCylinder(TX,C+.12,0,2.05,.24,'marble',undefined,32);jjCylinder(TX,C+1.45,0,2.02,.14,'marble',undefined,32);
    for(let k=0;k<4;k++){const a=k*Math.PI/2+Math.PI/4;jjHouseWin(TX+Math.sin(a)*1.9,C+.35,Math.cos(a)*1.9,.36,.75,a,{arch:true,t:.12,sill:false});}
    jjHouseOnion(TX,C+1.52,0,1.92,3.3,'terracotta','marble');
    // Bulbous corner turret
    const cx=5,cz=3;
    for(let k=0;k<4;k++)jjCylinder(cx,6.95-k*.24,cz,1.05-k*.26,.24,k%2?'marble':'brickYellow',undefined,16);
    jjCylinder(cx,(7.05+C+.7)/2,cz,1.05,C+.7-7.05,'brick',undefined,32);
    for(const y of [9.9,TH])jjCylinder(cx,y,cz,1.09,.18,'marble',undefined,32);
    for(const y of [8.1,11.2])jjHouseWin(cx+Math.sin(Math.PI/4)*1.05,y,cz+Math.cos(Math.PI/4)*1.05,.42,.95,Math.PI/4,{arch:true,t:.12});
    jjCylinder(cx,C+.85,cz,1.22,.3,'brickYellow',undefined,32);
    for(let k=0;k<8;k++){const a=k*TAU/8;jjBox(cx+Math.cos(a)*1.14,C+1.2,cz+Math.sin(a)*1.14,.36,.42,.22,'brick',undefined,-a+Math.PI/2);}
    jjHouseOnion(cx,C+1,cz,.88,1.8,'terracotta','marble');
    // Hollow one-storey wing + roof terrace
    jjHouseBlock(-5,-1,-3,1.6,P,4,'brick',{bands:[2.3],bandMat:'brickYellow',bandH:.2,skipWalls:'r'});
    jjBox(-3,4.08,-.7,4.2,.16,4.8,'marble');
    jjHouseParapet(-5,-1,-3,1.6,4.16,{h:.8,t:.22,mat:'brick',cope:'marble',skip:'r'});
    jjHouseWin(-3,1.4,1.6,1.3,1.8,0,{arch:true,shutter:'wood'});jjHouseWin(-5,1.5,-.7,.8,1.5,-Math.PI/2,{arch:true});
    jjHouseDoor(-1,4.08,-.9,1.08,2.18,-Math.PI/2,{arch:true});
    jjBox(-3.6,P+.22,2.4,1.8,.44,.6,'marble');
    // Furnish Wing + all 4 Tower storeys (keeping wing archway x=-0.7, z=-0.7 wide open!)
    jjFurnishRoom(-4.7,-1.4,-2.7,1.3,P+.08,'bedroom',[-2.2,-1.0,-1.6,.2],50);
    jjFurnishRoom(.35,3.4,-2.7,2.7,P+.08,'living',[1.2,2.8,1.3,2.7],51);
    jjFurnishRoom(-.7,3.4,-1.3,1.4,F1,'bedroom',[-.7,.6,-1.6,-.2],52);
    jjFurnishRoom(-.7,3.4,-1.4,1.4,F2,'upper',null,53);
    jjFurnishRoom(.7,4.6,-1.4,2.6,F3,'upper',null,54);
    jjReg('Tower house',TX,0,4.3,19.6,{part:'tower'});jjReg('Wing',-3,-.7,2.6,5,{part:'wing'});jjReg('Corner turret',cx,cz,1.3,17.6,{part:'turret'});});}

/* ==== MIDDLE C: shop-house ==== */
function buildJjHouseMidC(jjG,jjO){reseed(9160+(jjO.v|0));
  const DZ=-.4;
  jjHouseShift(0,DZ,()=>{
    const P=.45,G=4.45,M2=7.55,U=10.65,ZF=5.3;
    const hole1=[-4.55,-.78,.05,1.22],hole2=[.78,4.55,.05,1.22];
    jjHouseBlock(-6,6,-.4,5.4,0,P,'brickDeep',{bands:[.4],bandMat:'marble',bandH:.1});jjHouseBlock(-3,3,-5.4,-.4,0,P,'brickDeep');
    jjBox(0,.11,5.6,12,.22,.4,'marble');
    // Ground: hollow shop hall behind loggia + central interior archway (x=0, between Flight 1 & Flight 2!) into Rear Wing
    jjHouseBlock(-6,6,-.4,3.4,P,G,'brick',{noRoof:true,
      openings:{f:[[-.58,.58,P,P+2.4]],b:[[-.68,.68,P,P+2.55]]}});
    jjHouseIntArchTrim(0,P+.08,-.4,1.36,2.52,true,'marble');
    for(const s of [-1,1]){const x=s*3;jjRegOpening(x,P+.35,P+2.55,3.4,2.3,0,{});jjBox(x,P+1.45,3.42,2.3,2.2,.04,'glass');jjBox(x,P+.45,3.62,2.5,.9,.45,'marble');jjBox(x,P+2.65,3.48,2.6,.2,.2,'wood');
      for(const t of [-1,1])jjBox(x+t*1.22,P+1.45,3.5,.12,2.2,.14,'wood');
      jjBox(x-.6,P+1.05,3.66,.5,.3,.36,'wood');jjCylinder(x+.5,P+1.1,3.66,.18,.4,'tile',undefined,16);}
    jjHouseDoor(0,P,3.4,1.15,2.4,0,{arch:true});
    jjHouseColonnade(0,P,5,4,3,2.6,G-P-2.6,0,{r:.3,patterns:['diamond','chevron','spiral','chevron','diamond'],mat:'brick',d:.6,cornice:false});
    jjIntSlab(-6,6,-.4,5.3,G,.26,'brick',hole1);
    jjHouseWalkStair(-.78,-4.55,.64,1.16,P+.08,G,true,'wood');jjHouseStairRail(-4.55,-.78,1.26,G,true,'wood');

    // Upper yellow-brick block (Floor 1 at G=4.45 with balcony door & rear wing arch; Floor 2 at M2=7.55 with rear terrace door)
    jjHouseBlock(-6,6,-.4,ZF,G,U,'brickYellow',{bands:[G+.15,M2],bandMat:'brick',bandH:.3,noFloor:true,
      openings:{f:[[-1.5-.55,-1.5+.55,G,G+2.30]],b:[[-.68,.68,G,G+2.50],[-.56,.56,M2+.26,M2+.26+2.24]]}});
    jjHouseIntArchTrim(0,G,-.4,1.36,2.48,true,'marble');
    jjIntSlab(-5.7,5.7,-.1,ZF-.3,M2,.18,'ochre',hole2);
    jjHouseWalkStair(.78,4.55,.64,1.16,G,M2,true,'wood');jjHouseStairRail(.78,4.55,1.26,M2,true,'wood');

    for(let i=0;i<4;i++){const x=-4.5+i*3;
      if(i===1)jjHouseDoor(x,G+.1,ZF,1.08,2.25,0,{arch:true});
      else jjHouseWin(x,5.35,ZF,.9,1.75,0,{arch:true,shutter:'wood'});
      jjHousePorthole(x,9.15,ZF,0,.55,'marble');}
    for(const x of [-3,0,3])jjHouseWin(x,8.6,ZF,.42,1.1,0,{arch:true,t:.14});
    // Walkable balcony on brackets with balusters (flush at G + 0.1)
    jjBox(0,G+.02,ZF+.45,11.6,.16,.9,'marble');for(let i=0;i<7;i++){const x=-5.4+i*1.8;for(let k=0;k<2;k++)jjBox(x,G-.18-k*.24,ZF+.45*(1-k*.4),.18,.24,.9*(1-k*.4),k?'brick':'marble');}
    jjBox(0,G+.96,ZF+.84,11.6,.1,.14,'marble');for(let i=0;i<=29;i++)jjCylinder(-5.75+i*11.5/29,G+.52,ZF+.84,.045,.82,'marble',undefined,16);
    for(const s of [-1,1])jjBox(s*5.76,G+.52,ZF+.48,.1,.9,.8,'marble');
    for(const s of [-1,1]){jjHouseWin(s*6,5.4,1.2,.8,1.6,s*Math.PI/2,{arch:true});jjHousePorthole(s*6,9.15,1.2,s*Math.PI/2,.5,'marble');}
    const C=jjHouseCornice(-6,6,-.4,ZF,U);
    jjHouseParapet(-6.3,6.3,-.7,ZF+.3,C,{h:.55,t:.3,mat:'brickYellow',merlon:.9,merlonMat:'brick',merlonH:.55});
    jjHouseBlock(-1.7,1.7,ZF-.15,ZF+.25,C,C+1.75,'brick',{solid:true,cap:'marble'});for(const s of [-1,1]){jjBox(s*1.7,C+1.2,ZF+.05,.4,2.4,.5,'marble');jjHouseFinial(s*1.7,C+2.4,ZF+.05,.6,'marble');}
    // Hollow two-storey rear wing + terrace door from Floor 2
    jjHouseBlock(-3,3,-5.4,-.4,P,7.65,'brick',{bands:[G],bandMat:'brickYellow',bandH:.22,skipWalls:'f',
      openings:{b:[[-.55,.55,P,P+2.3]]}});
    jjIntSlab(-2.7,2.7,-5.1,-.4,G,.18,'ochre');
    jjBox(0,7.73,-2.9,6.2,.16,5.2,'marble');jjHouseParapet(-3,3,-5.4,-.4,7.81,{h:.85,t:.22,mat:'brick',cope:'marble',skip:'f'});
    jjHouseDoor(0,7.81,-.4,1.10,2.24,Math.PI,{arch:true});
    for(const s of [-1,1])for(const y of [1.5,5.3])jjHouseWin(s*3,y,-2.9,.8,1.5,s*Math.PI/2,{arch:true});
    jjHouseDoor(0,P,-5.4,1.08,2.3,Math.PI,{arch:true});jjHouseWin(0,5.3,-5.4,.8,1.5,Math.PI,{arch:true});
    jjChimneyStack(3.9,U,.7,{n:2,h:2.6,r:.34,seed:3,patterns:['diamond','spiral']});
    // Furnish all 5 rooms logically for a 3-storey live-in shop-house:
    // Ground front: left merchant sales counter + shelves & right craft/storage room; Ground rear wing: kitchen & dining!
    jjBox(-3.2,P+.54,2.15,2.2,.92,.58,'woodCarved');jjBox(-3.2,P+1.02,2.15,2.32,.06,.66,'marble');
    jjCylinder(-2.65,P+1.14,2.15,.11,.18,'gold',undefined,12);jjCylinder(-3.55,P+1.12,2.15,.09,.15,'vessel',undefined,12);
    jjAlmirah(-5.35,P+.08,2.25,Math.PI/2,false);
    jjFurnishRoom(1.8,5.7,1.25,3.1,P+.08,'shop_back',null,60);
    jjFurnishRoom(-2.7,2.7,-5.1,-.9,P+.08,'living',[-.8,2.3,-2.2,-.9],61);
    // Floor 1: front family reception salon + rear wing private bedroom; Floor 2: master live-in bedrooms!
    jjFurnishRoom(-5.7,5.7,1.35,ZF-.3,G,'living',[[-2.3,-.7,ZF-1.5,ZF-.3],[.6,4.7,1.2,1.6]],62);
    jjFurnishRoom(-2.7,2.7,-5.1,-.6,G,'bedroom',[-2.3,-.6,-1.6,-.4],63);
    jjFurnishRoom(-5.7,5.7,1.35,ZF-.3,M2,'shop_living',[[-.8,.8,-.4,1.2],[.6,4.7,1.2,1.6]],64);
    jjReg('Shop-house',0,2.5,6.4,12.9,{part:'house'});jjReg('Loggia',0,4.4,6,4.5,{part:'loggia',type:['market/shop']});jjReg('Chimney stack',3.9,.7,1.2,15.4,{part:'chimney'});});
  for(let i=0;i<4;i++)jjAwning(-4.5+i*3,4.2,5.32+DZ,0,{w:2.3,d:.9,drop:.4,h:3.8});
  sock('emblem',0,10.65+.62+.95,5.3+.27+DZ,0,{w:1.3,h:1.1});}

/* ==== RICH A: courtyard mansion ==== */
function buildJjHouseRichA(jjG,jjO){reseed(9170+(jjO.v|0));
  jjHouseShift(0,-.325,()=>{
    const P=1.5,M=5.7,R=9.9,FZ=8.75,BZ=-11.75,lit={arch:true,lit:true};
    jjHouseBlock(-11,11,BZ,FZ,0,P,'brickDeep',{bands:[P-.07],bandMat:'marble',bandH:.16});
    jjHouseBlock(-3.9,3.9,FZ,FZ+1.15,0,P,'brickDeep',{bands:[P-.07],bandMat:'marble',bandH:.16});
    jjHouseStair(0,0,FZ+1.15+1.25,6,2.5,P,7,0,{mat:'marble',cheek:[-1,1],cheekMat:'brickDeep'});

    // Hollow 2-storey ranges round the court (front ground split by vaulted entrance hall x in [-1.85..1.85]!)
    const yb={bands:[3.6,M,7.8],bandMat:'brickYellow',bandH:.22};
    jjHouseBlock(-11,-1.85,5.75,FZ,P,M,'brick',{bands:[3.6],bandMat:'brickYellow',bandH:.22,noRoof:true,
      openings:{b:[[-3.8-.56,-3.8+.56,P,P+2.45]]}});
    jjHouseBlock(1.85,11,5.75,FZ,P,M,'brick',{bands:[3.6],bandMat:'brickYellow',bandH:.22,noRoof:true,
      openings:{b:[[3.8-.56,3.8+.56,P,P+2.45]]}});
    jjHouseBlock(-11,11,5.75,FZ,M,R,'brick',{bands:[M,7.8],bandMat:'brickYellow',bandH:.22,
      openings:{b:[[-3.8-.56,-3.8+.56,M,M+2.45],[-.65,.65,M,M+2.6],[3.8-.56,3.8+.56,M,M+2.45]]}});
    jjIntSlab(-11,-1.85,5.75,FZ,M,.22,'ochre');jjIntSlab(1.85,11,5.75,FZ,M,.22,'ochre');jjIntSlab(-1.85,1.85,5.75,FZ,M,.26,'marble');

    jjHouseBlock(-11,11,BZ,-7.25,P,R,'brick',Object.assign({},yb,{
      openings:{f:[[-.65,.65,P,P+2.6],[-.65,.65,M,M+2.6],[-3.8-.56,-3.8+.56,P,P+2.45],[3.8-.56,3.8+.56,P,P+2.45]]}}));
    jjIntSlab(-10.7,10.7,BZ+.3,-7.55,M,.22,'ochre');

    jjHouseBlock(-11,-7.5,-7.25,5.75,P,R,'brick',Object.assign({},yb,{
      openings:{r:[[-.75-.6,-.75+.6,P,P+2.5],[-.75-.6,-.75+.6,M,M+2.5]]}}));
    jjIntSlab(-10.7,-7.8,-6.95,5.45,M,.22,'ochre');
    jjHouseBlock(7.5,11,-7.25,5.75,P,R,'brick',Object.assign({},yb,{
      openings:{l:[[-.75-.6,-.75+.6,P,P+2.5],[-.75-.6,-.75+.6,M,M+2.5]]}}));
    jjIntSlab(7.8,10.7,-6.95,5.45,M,.22,'ochre');

    // Furnish ground & upper rooms of all 4 mansion ranges (with canopy master beds!)
    for(const sx of [-1,1]){
      jjFurnishRoom(sx<0?-10.7:2.15,sx<0?-2.15:10.7,6.05,FZ-.3,P+.08,'living',[sx*3.8-.8,sx*3.8+.8,6.05,7.2],70+(sx>0?1:0));
      jjFurnishRoom(sx<0?-10.7:2.15,sx<0?-2.15:10.7,6.05,FZ-.3,M,'bedroom',[sx*3.8-.8,sx*3.8+.8,6.05,7.2],72+(sx>0?1:0));
      jjFurnishRoom(sx<0?-10.7:7.8,sx<0?-7.8:10.7,-6.95,5.45,P+.08,'living',null,74+(sx>0?1:0));
      jjFurnishRoom(sx<0?-10.7:7.8,sx<0?-7.8:10.7,-6.95,5.45,M,'bedroom',null,76+(sx>0?1:0));
    }
    jjFurnishRoom(-10.7,10.7,BZ+.3,-7.55,P+.08,'living',[-1.0,1.0,-8.8,-7.55],78);
    jjFurnishRoom(-10.7,10.7,BZ+.3,-7.55,M,'rich_bed',[-1.0,1.0,-8.8,-7.55],79);

    // Gallery slabs (first floor and roof) round the court
    for(const y of [M-.15,R-.15]){jjBox(0,y,4.75,15,.3,2,'marble');jjBox(0,y,-6.25,15,.3,2,'marble');jjBox(-6.5,y,-.75,2,.3,9,'marble');jjBox(6.5,y,-.75,2,.3,9,'marble');}
    // Two-storey court arcades (skipping upper Left Bay 2 rail for courtyard stair landing!)
    const pa=['diamond','spiral','chevron','fleur'];
    const arc=(y,ch,sp,rail)=>{
      jjHouseColonnade(0,y,3.75,3,11/3,ch,sp,Math.PI,{r:.3,patterns:pa,d:.5,rail,railSkip:rail?[]:[1]});
      jjHouseColonnade(0,y,-5.25,3,11/3,ch,sp,0,{r:.3,patterns:pa,d:.5,rail});
      jjHouseColonnade(-5.5,y,-.75,3,3,ch,sp,Math.PI/2,{r:.3,patterns:pa,d:.5,ends:false,rail,railSkip:rail?[2]:[]});
      jjHouseColonnade(5.5,y,-.75,3,3,ch,sp,-Math.PI/2,{r:.3,patterns:pa,d:.5,ends:false,rail,railSkip:rail?[0]:[]});};
    arc(P,2.6,M-.3-P-2.6);arc(M,2.3,R-.3-M-2.3,'marble');

    // Courtyard-to-Gallery Stair (P=1.5 -> M=5.7) along Left court colonnade + Gallery-to-Roof Stair (M=5.7 -> R=9.9) on Right!
    jjHouseWalkStair(-4.4,1.6,-4.65,1.34,P+.06,M,false,'marble');
    jjBox(-4.85,M-.14,2.35,1.8,.28,1.6,'marble');jjHouseStairRail(-4.4,3.1,-3.96,M,false,'marble');
    jjBox(4.85,M-.14,-3.85,1.8,.28,1.6,'marble');jjHouseCol(4.2,P,-4.45,.18,M-P-.28,'spiral');
    jjHouseWalkStair(-3.05,2.85,4.65,1.32,M,R,false,'marble');
    jjBox(4.85,R-.14,3.35,1.8,.28,1.2,'marble');jjHouseStairRail(-4.6,3.9,3.96,R,false,'marble');

    // Gallery doors and windows
    for(const x of [-3.8,3.8])jjHouseDoor(x,P,5.75,1.12,2.45,Math.PI,{arch:true});
    for(const x of [-3.8,0,3.8])jjHouseDoor(x,M,5.75,1.12,2.45,Math.PI,{arch:true});
    for(const x of [-3.8,0,3.8])jjHouseDoor(x,P,-7.25,1.15,2.5,0,{arch:true});
    jjHouseDoor(0,M,-7.25,1.3,2.6,0,{arch:true});
    for(const y of [P,M]){
      for(const s of [-1,1]){jjHouseDoor(s*7.5,y,-.75,1.2,2.5,-s*Math.PI/2,{arch:true});
        for(const x of [-5.2,5.2])jjHouseWin(x,y+.9,-7.25,.75,1.5,0,lit);
        jjHouseWin(s*7.5,y+.9,-4.2,.8,1.5,-s*Math.PI/2,lit);jjHouseWin(s*7.5,y+.9,2.7,.8,1.5,-s*Math.PI/2,lit);}}

    // Court marble floor and sunray basin spot
    jjBox(0,P+.03,-.75,11,.06,9,'marble');jjBox(0,P+.03,7.25,3.7,.06,3.2,'marble');
    jjPut('jj_house_sunray_disc',jjHouseGeo('disc48',()=>new THREE.CylinderGeometry(1,1,1,48)),JMAT.sunray,0,P+.07,-.75,2.9,.04,2.9,undefined,null);
    for(let k=0;k<8;k++){const a=k*TAU/8+Math.PI/8;jjBox(Math.sin(a)*1.55,P+.24,-.75+Math.cos(a)*1.55,1.28,.36,.26,'marble',undefined,a);}
    jjCylinder(0,P+.1,-.75,1.45,.05,'brickDeep',undefined,16);
    // Pishtaq gate
    const GZ=FZ+.575;
    jjHouseArchWall(0,P,GZ,7.2,10.6,[0],3.6,4.3,0,{d:1.15,mat:'brick',trimMat:'marble',trimT:.3,key:'gold'});
    for(const s of [-1,1]){jjBox(s*3.45,P+5.3,GZ+.62,.4,10.6,.1,'marble');jjBox(s*2.4,P+5.3,GZ+.6,.12,10.6,.06,'brickYellow');}
    jjBox(0,P+10.65,GZ,7.6,.3,1.5,'marble');jjBox(0,P+7.5,GZ+.6,4.4,.14,.1,'marble');
    for(let i=0;i<7;i++)jjBox(-3.15+i*1.05,P+11.05,GZ,.5,.5,1.1,'brickYellow');
    jjHouseDoor(0,P,FZ,3,5.4,0,{arch:true,studs:true,t:.2});
    jjHousePorthole(0,P+9.05,GZ+.58,0,.95,'gold');
    for(const s of [-1,1]){jjHouseLamp(s*2.45,P+3.8,GZ+.58);
      jjBrickShaft(s*3.45,P+10.8,GZ,.36,2.2,{pattern:'spiral',section:'octagon',cap:'none',base:false});jjCylinder(s*3.45,P+13.05,GZ,.46,.14,'marble',undefined,16);jjHouseOnion(s*3.45,P+13.12,GZ,.4,.9,'domeGold','gold');}
    // Outer façades
    for(const s of [-1,1]){
      jjHouseJharokha(s*7.2,M+.35,FZ,2.4,2.3,.9,0,{mat:'brickYellow',trim:'marble',roof:'onion',kind:'gold',glass:'glass'});
      for(const x of [5,9.6])jjHouseWin(s*x,M+.9,FZ,.8,1.6,0,lit);for(const x of [5.4,8.9])jjHouseWin(s*x,P+1.1,FZ,.85,1.7,0,lit);
      for(let i=0;i<5;i++){const z=-9.5+i*4.3;jjHouseWin(s*11,P+1.1,z,.85,1.7,s*Math.PI/2,lit);if(i!==2)jjHouseWin(s*11,M+.9,z,.8,1.6,s*Math.PI/2,lit);}
      jjHouseJharokha(s*11,M+.35,-.9,2.4,2.3,.9,s*Math.PI/2,{mat:'brickYellow',trim:'marble',roof:'chhajja',glass:'glass'});
      for(const x of [6.5,9.5])for(const y of [P+1.1,M+.9])jjHouseWin(s*x,y,BZ,.8,1.6,Math.PI,lit);}
    // Hollow rooftop hall under the gold dome (with door from roof terrace!)
    jjHouseBlock(-4.5,4.5,BZ,-6.75,R,12.6,'brick',{bands:[R+.1,11.4],bandMat:'brickYellow',bandH:.22,
      openings:{f:[[-.6,.6,R,R+2.4]]}});
    jjHouseDoor(0,R,-6.75,1.2,2.4,0,{arch:true});
    for(const x of [-2.6,2.6])jjHouseWin(x,R+.85,-6.75,.7,1.3,0,lit);
    for(const x of [-2.6,0,2.6])jjHouseWin(x,R+.85,BZ,.7,1.3,Math.PI,lit);
    jjFurnishRoom(-4.2,4.2,BZ+.3,-7.05,R+.08,'upper',[-.9,.9,-8.2,-6.75],80);
    const HC=jjHouseCornice(-4.5,4.5,BZ,-6.75,12.6);
    jjHouseParapet(-4.8,4.8,BZ-.3,-6.45,HC,{h:.35,t:.26,mat:'brick',merlon:.8,merlonMat:'brickYellow',merlonH:.4});
    jjCylinder(0,HC+.9,-9.25,2.35,1.8,'brickYellow',undefined,32);jjCylinder(0,HC+.08,-9.25,2.5,.16,'marble',undefined,32);jjCylinder(0,HC+1.82,-9.25,2.5,.16,'marble',undefined,32);
    for(let k=0;k<8;k++){const a=k*TAU/8;jjHouseWin(Math.sin(a)*2.35,HC+.45,-9.25+Math.cos(a)*2.35,.4,.95,a,{arch:true,t:.12,sill:false,lit:true});}
    jjDome(0,HC+1.9,-9.25,2.45,{kind:'gold',shape:'hemi',ribs:true});
    // Roof parapets (with gap on Right court side for roof stair arrival!)
    jjHouseParapet(-11,11,BZ,FZ,R,{h:.75,t:.28,mat:'brick',cope:'marble',merlon:1,merlonMat:'brickYellow',merlonH:.5,gap:{side:'f',a:-3.6,b:3.6}});
    jjHouseParapet(-5.5,5.5,-5.25,3.75,R,{h:.7,t:.22,mat:'brick',cope:'marble',gap:{side:'r',a:2.4,b:3.75}});
    jjChimneyStack(9.25,R,-1.5,{n:4,h:3,r:.34,seed:2});
    jjReg('Courtyard mansion',0,-1.5,11,12,{part:'house'});jjReg('Court',0,-.75,5,6,{part:'court'});jjReg('Pishtaq gate',0,GZ,3.8,14.8,{part:'gate'});
    jjReg('Gold dome',0,-9.25,2.6,17.5,{part:'dome'});jjReg('Chimney stack',9.25,-1.5,1.4,15,{part:'chimney'});});}

/* ==== RICH B: pavilion villa ==== */
function buildJjHouseRichB(jjG,jjO){reseed(9180+(jjO.v|0));
  const P=2.7,ZC=-4.25,lit={arch:true,lit:true};
  const L1=3.1,S1=1.25,L2=2.6,S2=1.1,M=P+L1+S1,UF=M+.3;
  // Podium with framed yellow panels
  jjHouseBlock(-9,9,-11.75,7.25,0,P,'marble',{solid:true,base:.45,baseMat:'brickDeep'});
  jjBox(0,P-.08,-2.25,18.36,.16,19.36,'marble');jjBox(0,P-.3,-2.25,18.2,.12,19.2,'brickYellow');
  const pan=(x,z,ry)=>jjWithYaw(x,0,z,ry,()=>{jjBox(x,1.45,z+.03,1.9,1.15,.06,'brickYellow');jjBox(x,1.45,z+.06,2.1,.1,.06,'marble');jjBox(x,.92,z+.06,2.1,.1,.06,'marble');jjBox(x,1.98,z+.06,2.1,.1,.06,'marble');for(const s of [-1,1])jjBox(x+s*1,1.45,z+.06,.1,1.15,.06,'marble');});
  for(let i=0;i<7;i++){const t=-7.7+i*2.567;for(const s of [-1,1])pan(s*9,ZC+t*1.15+1.9,s*Math.PI/2);pan(t,-11.75,Math.PI);}
  for(const s of [-1,1])for(const x of [5.95,7.85])pan(s*x,7.25,0);
  jjHouseStair(0,0,9.5,9,4.5,P,12,0,{mat:'marble',cheek:[-1,1],cheekMat:'marble',cheekT:.4});
  for(const s of [-1,1]){jjBox(s*4.7,.7,11.5,.6,1.4,.5,'marble');jjHouseFinial(s*4.7,1.4,11.5,.7,'gold');}
  // Pool spot on the front terrace
  for(const s of [-1,1]){jjBox(s*3,P+.14,4.4,.24,.28,3.6,'marble');jjBox(0,P+.14,4.4+s*1.68,6.24,.28,.24,'marble');}
  jjBox(0,P+.015,4.4,5.8,.03,3.2,'brickDeep');

  // Hollow yellow-brick core inside two storeys of colonnaded loggias, with grand interior staircase & open dome oculus!
  const stairHole=[2.28,3.70,-6.25,-1.85],domeOculus=[-2.1,2.1,ZC-2.1,ZC+2.1];
  jjHouseBlock(-4,4,ZC-4,ZC+4,P,11.05,'brickYellow',{bands:[4.2,8.8],bandMat:'brick',bandH:.3,noRoof:true,
    openings:{
      f:[[-.8,.8,P,P+3.2],[-.63,.63,UF,UF+2.55]],
      b:[[-.65,.65,P,P+2.6],[-.63,.63,UF,UF+2.55]]
    }});
  const pa=['chevron','spiral','diamond','spiral','chevron'];
  for(const [y,ch,sp,rail] of [[P,L1,S1,null],[UF,L2,S2,'marble']]){
    jjHouseColonnade(0,y,ZC+6,4,3,ch,sp,0,{r:.32,patterns:pa,mat:'brickYellow',trimMat:'marble',key:'gold',d:.6,rail,railSkip:y===P?[1,2]:[]});
    jjHouseColonnade(0,y,ZC-6,4,3,ch,sp,Math.PI,{r:.32,patterns:pa,mat:'brickYellow',key:'gold',d:.6,rail});
    jjHouseColonnade(-6,y,ZC,4,3,ch,sp,-Math.PI/2,{r:.32,patterns:pa,mat:'brickYellow',key:'gold',d:.6,ends:false,rail});
    jjHouseColonnade(6,y,ZC,4,3,ch,sp,Math.PI/2,{r:.32,patterns:pa,mat:'brickYellow',key:'gold',d:.6,ends:false,rail});}
  // Upper floor & loggia deck slab (with grand stairwell cutout!) + roof slab (with central dome oculus!)
  jjIntSlab(-6.25,6.25,ZC-6.25,ZC+6.25,UF,.30,'marble',stairHole);
  jjIntSlab(-6.3,6.3,ZC-6.3,ZC+6.3,11.35,.30,'marble',domeOculus);
  jjHousePerimBand(-6.15,6.15,ZC-6.15,ZC+6.15,10.95,.20,.02,'brick');

  // Grand 1.38 m Interior Staircase (P=2.78 -> UF=7.35) along right wall + carved balustrade
  jjHouseWalkStair(-1.85,-6.25,2.98,1.38,P+.08,UF,false,'marble');
  jjHouseStairRail(-6.25,-1.85,2.24,UF,false,'wood');jjHouseStairRail(2.24,3.70,-1.85,UF,true,'wood');

  // Core façades & walkable upper loggia doors
  jjHouseDoor(0,P,ZC+4,1.6,3.2,0,{arch:true,studs:true,lamps:true});
  jjHouseDoor(0,P,ZC-4,1.3,2.6,Math.PI,{arch:true});
  jjHouseDoor(0,UF,ZC+4,1.25,2.55,0,{arch:true,lamps:true});
  jjHouseDoor(0,UF,ZC-4,1.25,2.55,Math.PI,{arch:true});
  for(const s of [-1,1]){jjHouseWin(s*2.5,P+1,ZC+4,.9,2,0,lit);jjHouseWin(s*4,P+1,ZC,.9,2,s*Math.PI/2,lit);jjHouseWin(s*4,M+.9,ZC,.9,1.9,s*Math.PI/2,lit);jjHouseWin(s*2.5,P+1,ZC-4,.9,2,Math.PI,lit);
    jjHouseWin(s*2.5,M+.9,ZC+4,.85,1.9,0,lit);jjHouseWin(s*2.5,M+.9,ZC-4,.85,1.9,Math.PI,lit);}

  // Rich Haveli Furnishings (Ground Diwan Hall + Upper Canopy Bed Salon + Suspended Gilt Chandelier)
  jjFurnishRoom(-3.7,2.15,ZC-3.7,ZC+3.7,P+.08,'living',[-1.1,1.1,ZC+2.2,ZC+3.7],85);
  // Extra rich carved bookshelf cabinet on ground left wall
  jjAlmirah(-3.42,P+.08,ZC-2.1,Math.PI/2,true);
  jjFurnishRoom(-3.7,2.15,ZC-3.7,ZC+3.7,UF,'rich_bed',[-1.0,1.0,ZC+2.2,ZC+3.7],86);
  // Gilt brass chandelier hanging down from the windowed dome tambour into the Upper Salon!
  jjBeam([0,14.2,ZC],[0,UF+3.05,ZC],.035,'gold');jjCylinder(0,UF+2.95,ZC,.62,.09,'gold',undefined,16);
  jjBox(0,UF+2.75,ZC,.36,.38,.36,'glow');jjRegFixture(0,UF+2.7,ZC,'lantern',1.4,12.0);

  // Roof: marble balustrade, hollow windowed drum, gold onion, four chhatris
  const RT=11.35;jjHouseParapet(-6.3,6.3,ZC-6.3,ZC+6.3,RT,{h:.7,t:.2,mat:'marble',cope:'marble'});
  for(let k=0;k<16;k++){
    const a=k*TAU/16,segW=2*3.22*Math.tan(Math.PI/16)+.06,wx=Math.sin(a)*3.22,wz=ZC+Math.cos(a)*3.22;
    jjBox(wx,RT+1.3,wz,segW,2.6,.24,'brickYellow',undefined,a);
  }
  jjHousePerimBand(-2.4,2.4,ZC-2.4,ZC+2.4,RT+.12,.24,.08,'marble');
  jjCylinder(0,RT+2.62,ZC,3.5,.2,'marble',undefined,32);
  for(let k=0;k<8;k++){const a=k*TAU/8+Math.PI/8;jjHouseWin(Math.sin(a)*3.3,RT+.45,ZC+Math.cos(a)*3.3,.55,1.1,a,{arch:true,t:.14,sill:false,lit:true});}
  jjHouseOnion(0,RT+2.7,ZC,3.3,5.8,'domeGold','gold');
  for(const sx of [-1,1])for(const sz of [-1,1])jjHouseChhatri(sx*4.65,RT,ZC+sz*4.65,2.1,{n:6,h:2.1,dome:'gold',shape:'onion'});
  jjReg('Pavilion villa',0,ZC,6.6,12,{part:'house'});jjReg('Podium',0,-2.25,9.5,P,{part:'podium'});jjReg('Gold onion dome',0,ZC,3.9,21.3,{part:'dome'});
  for(const sx of [-1,1])for(const sz of [-1,1])jjReg('Chhatri',sx*4.65,ZC+sz*4.65,1.3,16.6,{part:'chhatri'});}

/* ==== RICH C: tower compound ==== */
function buildJjHouseRichC(jjG,jjO){reseed(9190+(jjO.v|0));
  const P=1.2,M=5.3,R=9.4,TT=13,lit={arch:true,lit:true},bd={bands:[3.3,M,7.4],bandMat:'brickDark',bandH:.2};
  const hole1=[3.8,8.6,-10.7,-9.45],hole2=[-9.6,-5.4,-10.7,-9.45];
  // Plinth under the L + front stair + garden-to-loggia steps!
  jjHouseBlock(-11,11,-11,-4,0,P,'brickDeep',{bands:[P-.07],bandMat:'marble',bandH:.14});jjHouseBlock(-11,-4,-4,8.6,0,P,'brickDeep',{bands:[P-.07],bandMat:'marble',bandH:.14});
  jjHouseStair(-7.5,0,9.8,3,2.4,P,6,0,{mat:'marble',cheek:[-1,1],cheekMat:'brickDeep'});
  jjHouseStair(3.5,0,-2.9,3.2,2.2,P,6,Math.PI,{mat:'marble'});
  jjHouseStair(-2.9,0,4.1,2.8,2.2,P,6,-Math.PI/2,{mat:'marble'});

  // Hollow Main Wing (back), Side Wing (left), and Corner Tower connected via open interior archways!
  jjHouseBlock(-4,11,-11,-4,P,R,'brick',Object.assign({},bd,{skipWalls:'l',
    openings:{f:[[3.5-.75,3.5+.75,P,P+3.0],[3.5-.58,3.5+.58,M,M+2.40]]}}));
  jjIntSlab(-4,10.7,-10.7,-4.3,M,.22,'ochre',hole1);
  jjHouseWalkStair(3.8,8.6,-10.08,1.24,P+.08,M,true,'wood');jjHouseStairRail(3.8,8.6,-9.42,M,true,'wood');

  jjHouseBlock(-11,-6,-4,8.6,P,M,'brick',{bands:[3.3],bandMat:'brickDark',bandH:.2,skipWalls:'b',noRoof:true,
    openings:{f:[[-7.5-.7,-7.5+.7,P,P+2.8]],r:[[-1.9-.6,-1.9+.6,P,P+2.5],[4.1-.6,4.1+.6,P,P+2.5]]}});
  jjHouseBlock(-11,-4,-4,8.6,M,R,'brick',{bands:[7.4],bandMat:'brickDark',bandH:.2,skipWalls:'b',noFloor:true});
  jjIntSlab(-10.7,-4,-4,8.3,M,.24,'marble');
  jjHouseColonnade(-4.3,P,2.3,4,3,2.5,M-.3-P-2.5,Math.PI/2,{r:.3,patterns:['tracery','diamond','ogee'],trimMat:'marble',key:'gold',d:.5});
  for(const z of [-1.9,4.1])jjHouseDoor(-6,P,z,1.2,2.5,Math.PI/2,{arch:true,lamps:z>0});for(const z of [1.1,7.1])jjHouseWin(-6,P+1,z,.85,1.7,Math.PI/2,lit);

  // Corner Tower (3 storeys: P=1.2, M=5.3, R=9.4 -> TT=13.0, with archways on P & M and roof doors on R!)
  jjHouseBlock(-11,-4,-11,-4,P,TT,'brick',{bands:[3.3,M,7.4,R,11.2],bandMat:'brickDark',bandH:.2,
    openings:{
      r:[[-7.5-.75,-7.5+.75,P,P+2.65],[-7.5-.75,-7.5+.75,M,M+2.65],[-7.5-.56,-7.5+.56,R+.62,R+.62+2.25]],
      f:[[-8.5-.75,-8.5+.75,P,P+2.65],[-7.5-.75,-7.5+.75,M,M+2.65],[-7.5-.56,-7.5+.56,R+.62,R+.62+2.25]]
    }});
  jjHouseIntArchTrim(-4,P+.08,-7.5,1.5,2.6,false,'marble');jjHouseIntArchTrim(-4,M,-7.5,1.5,2.6,false,'marble');
  jjHouseIntArchTrim(-8.5,P+.08,-4,1.5,2.6,true,'marble');jjHouseIntArchTrim(-7.5,M,-4,1.5,2.6,true,'marble');
  jjIntSlab(-10.7,-4.3,-10.7,-4.3,M,.22,'ochre');
  jjIntSlab(-10.7,-4.3,-10.7,-4.3,R+.62,.22,'ochre',hole2);
  jjHouseWalkStair(-5.4,-9.6,-10.08,1.24,M,R+.62,true,'wood');jjHouseStairRail(-9.6,-5.4,-9.42,R+.62,true,'wood');
  const RC=jjHouseCornice(-4,11,-11,-4,R,{m2:'brickDark'});jjHouseCornice(-11,-4,-4,8.6,R,{m2:'brickDark'});
  jjHouseDoor(-4,RC,-7.5,1.12,2.25,Math.PI/2,{arch:true});jjHouseDoor(-7.5,RC,-4,1.12,2.25,0,{arch:true});

  const TC=jjHouseCornice(-11,-4,-11,-4,TT,{m2:'brickDark'});
  jjHouseParapet(-11.3,-3.7,-11.3,-3.7,TC,{h:.55,t:.3,mat:'brick',merlon:.8,merlonMat:'brickYellow',merlonH:.5});
  for(const [x,z] of [[-11,-11],[-11,-4],[-4,-11],[-4,-4]]){jjCylinder(x,TT-.6,z,.6,1.2,'brickYellow',undefined,16);for(let k=0;k<3;k++)jjCylinder(x,TT-1.35-k*.25,z,.5-k*.15,.25,'marble',undefined,16);
    jjCylinder(x,TC+.9,z,.55,1.8,'brick',undefined,16);jjCylinder(x,TC+1.85,z,.64,.12,'marble',undefined,16);jjHouseOnion(x,TC+1.9,z,.55,1.1,'domeGold','gold');}
  for(const [x,z,ry] of [[-7.5,-4,0],[-4,-7.5,Math.PI/2],[-11,-7.5,-Math.PI/2],[-7.5,-11,Math.PI]])jjHousePorthole(x,11.6,z,ry,.62,'gold');
  for(const y of [P+1.1,M+.9])for(const [x,z,ry] of [[-11,-7.5,-Math.PI/2],[-7.5,-11,Math.PI]])jjHouseWin(x,y,z,.85,1.7,ry,lit);
  // Spire
  jjHouseSpire(-7.5,TC,-7.5,2.9,{stages:3,stageH:2.8,mats:['brick','shaft_chevron','brickYellow'],ports:[0,Math.PI/2,-Math.PI/2,Math.PI]});
  // Main wing façades + walkable upper balcony door
  jjHouseDoor(3.5,P,-4,1.5,3,0,{arch:true,studs:true,lamps:true});
  for(const x of [-1.5,1,6,8.5])jjHouseWin(x,P+.9,-4,.9,2,0,lit);
  jjBox(3.5,M+.08,-3.55,13.6,.16,.9,'marble');jjBox(3.5,M+.88,-3.15,13.6,.08,.12,'marble');for(let i=0;i<=40;i++)jjCylinder(-3.2+i*13.4/40,M+.52,-3.15,.04,.72,'marble',undefined,16);
  for(let i=0;i<8;i++)jjBox(-3+i*13/7,M-.2,-3.75,.18,.3,.5,'marble');
  jjHouseDoor(3.5,M+.12,-4,1.15,2.38,0,{arch:true});
  for(const x of [-2,1.2,5.8,9])jjHouseWin(x,M+.4,-4,.9,2.1,0,lit);jjHousePorthole(3.5,M+3.05,-4,0,.52,'gold');
  for(const y of [P+1.1,M+.9]){for(const x of [-1,3.5,8])jjHouseWin(x,y,-11,.85,1.7,Math.PI,lit);for(const z of [-9,-6])jjHouseWin(11,y,z,.85,1.7,Math.PI/2,lit);
    for(const z of [-1,2.5,6])jjHouseWin(-11,y,z,.85,1.7,-Math.PI/2,lit);}
  // Side wing façades
  jjHouseDoor(-7.5,P,8.6,1.4,2.8,0,{arch:true,lamps:true});jjHouseJharokha(-7.5,M+.35,8.6,2.4,2.3,.9,0,{mat:'brickYellow',trim:'marble',roof:'onion',kind:'gold',glass:'glass'});
  for(const x of [-10,-5])jjHouseWin(x,M+.9,8.6,.75,1.6,0,lit);
  for(const z of [-.9,5.4])jjHouseJharokha(-4,M+.35,z,2.2,2.2,.85,Math.PI/2,{mat:'brickYellow',trim:'marble',roof:'chhajja',glass:'glass'});jjHouseWin(-4,M+.9,2.25,.8,1.6,Math.PI/2,lit);
  // Roof parapets, slate ribbed dome with lantern, chimney stack
  jjHouseParapet(-4.3,11.3,-11.3,-3.7,RC,{h:.5,t:.28,mat:'brick',merlon:.85,merlonMat:'brickYellow',merlonH:.45,skip:'l'});
  jjHouseParapet(-11.3,-3.7,-3.7,8.9,RC,{h:.5,t:.28,mat:'brick',merlon:.85,merlonMat:'brickYellow',merlonH:.45,skip:'b'});
  const DX=3.5,DZ=-7.5;jjCylinder(DX,R+.75,DZ,2.6,1.5,'brick',undefined,32);jjCylinder(DX,RC+.05,DZ,2.75,.16,'marble',undefined,32);jjCylinder(DX,R+1.52,DZ,2.72,.16,'marble',undefined,32);
  for(const a of [0,Math.PI/2,-Math.PI/2,Math.PI])jjHousePorthole(DX+Math.sin(a)*2.6,R+.78,DZ+Math.cos(a)*2.6,a,.42,'gold');
  const DT=R+1.6;jjDome(DX,DT,DZ,2.6,{kind:'slate',shape:'ribbed'});
  const LB=DT+2.45;jjCylinder(DX,LB+.08,DZ,.95,.2,'marble',undefined,16);
  for(let k=0;k<6;k++){const a=k*TAU/6;jjCylinder(DX+Math.cos(a)*.7,LB+.75,DZ+Math.sin(a)*.7,.08,1.1,'marble',undefined,16);}
  jjCylinder(DX,LB+.55,DZ,.45,.7,'glow',undefined,16);jjCylinder(DX,LB+1.38,DZ,1,.16,'marble',undefined,16);jjCylinder(DX,LB+1.52,DZ,.6,.14,'gold',undefined,16);
  jjHouseOnion(DX,LB+1.58,DZ,.55,1.1,'domeGold','gold');
  jjChimneyStack(-7.5,R,3.2,{n:3,h:2.8,r:.32,seed:4,patterns:['ogee','fleur','spiral']});
  // Walled garden with wide-open gate leaves
  jjHouseWallRun(-4,10.84,1.5,10.84,3,{t:.32,mat:'brick',merlon:.9,merlonMat:'brickYellow',base:.5});jjHouseWallRun(5.5,10.84,11,10.84,3,{t:.32,mat:'brick',merlon:.9,merlonMat:'brickYellow',base:.5});
  jjHouseWallRun(10.84,-4,10.84,11,3,{t:.32,mat:'brick',merlon:.9,merlonMat:'brickYellow',base:.5});
  jjHouseArchWall(3.5,0,10.84,4.2,4.7,[0],2.4,2.5,0,{d:.9,mat:'brick',trimMat:'marble',key:'gold'});jjBox(3.5,4.82,10.84,4.5,.24,1.1,'marble');
  for(const s of [-1,1]){jjBox(3.5+s*1.85,5.3,10.84,.6,.7,.6,'brickYellow');jjHouseFinial(3.5+s*1.85,5.65,10.84,.8,'gold');}
  for(const s of [-1,1])jjBox(3.5+s*1.12,1.25,10.12,.06,2.45,1.1,'wood',undefined,s*.18);
  jjBox(3.5,.03,3.4,1.6,.06,14.8,'marble');jjBox(3.5,.03,3.5,14.6,.06,1.6,'marble');jjCylinder(3.5,.07,3.5,1.5,.1,'marble',undefined,32);
  for(const sx of [-1,1])for(const sz of [-1,1]){const cx=3.5+sx*3.85,cz=3.5+sz*3.6;jjHouseParapet(cx-2.9,cx+2.9,cz-2.75,cz+2.75,0,{h:.32,t:.2,mat:'brickDeep',cope:'marble'});}
  // Furnish Main Wing, Side Wing & Corner Tower across all storeys (with canopy master bed!)
  jjFurnishRoom(-3.5,10.7,-9.3,-4.3,P+.08,'living',[2.5,4.5,-5.5,-4.3],90);
  jjFurnishRoom(-10.7,-6.3,-3.6,8.3,P+.08,'living',[-8.5,-6.5,7.0,8.3],91);
  jjFurnishRoom(-10.7,-4.3,-10.7,-4.3,P+.08,'bedroom',[-5.5,-4.0,-8.5,-6.5],92);
  jjFurnishRoom(-3.5,10.7,-9.3,-4.3,M,'rich_bed',[2.5,4.5,-5.5,-4.3],93);
  jjFurnishRoom(-10.7,-4.3,-3.6,8.3,M,'bedroom',null,94);
  jjFurnishRoom(-10.7,-4.3,-9.3,-4.3,M,'upper',[-5.5,-4.0,-8.5,-6.5],95);
  jjFurnishRoom(-10.7,-4.3,-9.3,-4.3,R+.62,'upper',[-5.5,-4.0,-8.5,-6.5],96);
  jjReg('Tower compound',-3,-4,8,10,{part:'house'});jjReg('Spire',-7.5,-7.5,3.6,27,{part:'spire'});jjReg('Slate dome',DX,DZ,2.8,17,{part:'dome'});
  jjReg('Walled garden',3.5,3.5,7.4,3.5,{part:'garden'});jjReg('Chimney stack',-7.5,3.2,1.3,14.4,{part:'chimney'});}

/* ==== registry ==== */
JJ.def({key:'jj_house_poor_a',name:'Poor houses A — party-wall pair',family:'housing',row:'Housing — poor',w:8.4,d:7.8,h:8.5,r:4.3,cls:'building',plantSpots:JJHOUSE_SPOTS.poorA,tags:{type:['multi-family dwelling'],wealth:'poor',lit:false},build:buildJjHousePoorA});
JJ.def({key:'jj_house_poor_b',name:'Poor house B — outside stair',family:'housing',row:'Housing — poor',w:6.2,d:8.4,h:8.1,r:3.9,cls:'building',plantSpots:JJHOUSE_SPOTS.poorB,tags:{type:['single-family dwelling'],wealth:'poor',lit:false},build:buildJjHousePoorB});
JJ.def({key:'jj_house_poor_c',name:'Poor house C — yard and dome',family:'housing',row:'Housing — poor',w:8.1,d:8.1,h:5.9,r:4.2,cls:'building',plantSpots:JJHOUSE_SPOTS.poorC,tags:{type:['single-family dwelling'],wealth:'poor',lit:false},build:buildJjHousePoorC});
JJ.def({key:'jj_house_mid_a',name:'Middle house A — stepped terraces',family:'housing',row:'Housing — middle',w:10.6,d:11.2,h:15.2,r:5.8,cls:'building',plantSpots:JJHOUSE_SPOTS.midA,tags:{type:['single-family dwelling'],wealth:'middle',lit:false},build:buildJjHouseMidA});
JJ.def({key:'jj_house_mid_b',name:'Middle house B — tower house',family:'housing',row:'Housing — middle',w:11.5,d:7.8,h:19.6,r:5.8,cls:'building',plantSpots:JJHOUSE_SPOTS.midB,tags:{type:['single-family dwelling'],wealth:'middle',lit:false},build:buildJjHouseMidB});
JJ.def({key:'jj_house_mid_c',name:'Middle house C — shop-house',family:'housing',row:'Housing — middle',w:12.9,d:12.4,h:15.4,r:6.6,cls:'building',plantSpots:JJHOUSE_SPOTS.midC,tags:{type:['single-family dwelling','market/shop'],wealth:'middle',lit:false},build:buildJjHouseMidC});
JJ.def({key:'jj_house_rich_a',name:'Rich house A — courtyard mansion',family:'housing',row:'Housing — rich',w:24.5,d:24.5,h:18,r:12.2,cls:'building',plantSpots:JJHOUSE_SPOTS.richA,fountainSpot:[0,1.6,-1.075],tags:{type:['single-family dwelling'],wealth:'rich',lit:true},build:buildJjHouseRichA});
JJ.def({key:'jj_house_rich_b',name:'Rich house B — pavilion villa',family:'housing',row:'Housing — rich',w:18.4,d:24,h:21.8,r:11.8,cls:'building',plantSpots:JJHOUSE_SPOTS.richB,poolSpot:[0,2.7,4.4],tags:{type:['single-family dwelling'],wealth:'rich',lit:true},build:buildJjHouseRichB});
JJ.def({key:'jj_house_rich_c',name:'Rich house C — tower compound',family:'housing',row:'Housing — rich',w:23,d:23.2,h:27,r:11.4,cls:'building',plantSpots:JJHOUSE_SPOTS.richC,fountainSpot:[3.5,.12,3.5],tags:{type:['single-family dwelling'],wealth:'rich',lit:true},build:buildJjHouseRichC});
