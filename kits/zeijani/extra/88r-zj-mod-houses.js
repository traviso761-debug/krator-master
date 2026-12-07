/* ================================================================= ZEIJANI: modular buildings, drawer & defs (88r)
   [draw]. zjModDraw(H) builds any ZJMOD record (88p) across all three Zeijani architectural modes:
     1. Wooden Kipuka Outpost Dwellings: zj_mod_wood_poor (5801), zj_mod_wood_mid (5802)
     2. Constructed Tuff & Basalt Domes / Terraces: zj_mod_built_poor (5803), zj_mod_built_mid (5804), zj_mod_built_rich (5805)
     3. Carved Cappadocian & Red-Oxide Dwellings: zj_mod_carved_poor (5806), zj_mod_carved_mid (5807), zj_mod_carved_rich (5808)
   Binds CURREC.ix = H.interior and CURREC.zjmod = H so 36-def.js (zwItem), 91f-furnish.js (zjInteriors), and 91-probe.js
   register walk floors, furnish rooms, and verify walkability per seed. */

function zjModDraw(H){
 const F=H.frame,S=H.style;
 const wd=P('woodD'),wdL=P('wood'),th=P('thatch');

 /* ======================== 1. WOODEN KIPUKA OUTPOST DWELLINGS ======================== */
 if(F.mode==='wooden'){
  if(F.kind==='stilt_round_hut'){
   const g=zwGap(F.r,F.doorW);
   const wallMk=H.slots.wall==='wattle_daub_wall'?'earth':'plank';
   const wallCol=H.slots.wall==='wattle_daub_wall'?P('earth'):wdL;
   zfStilts('log',0,F.cz,F.r-.32,F.r-.32,F.stiltH+.04,F.stilts,wd,.11);
   cyl('plank',0,F.stiltH-.14,F.cz,F.r+.22,.14,wdL,22);
   zfDrum(wallMk,0,F.stiltH,F.cz,F.r,F.wallH,wallCol,{a0:ZF_FRONT+g,a1:ZF_FRONT+TAU-g,seg:26});
   zfDrum('plaster',0,F.stiltH,F.cz,F.r-.10,F.wallH,P('plaster'),{a0:ZF_FRONT+g,a1:ZF_FRONT+TAU-g,seg:26,inward:true});
   for(let i=0;i<10;i++){
    const a=ZF_FRONT+g+.06+i*(TAU-2*g-.12)/9;
    cyl('log',Math.cos(a)*(F.r+.04),F.stiltH,F.cz+Math.sin(a)*(F.r+.04),.065,F.wallH+.04,wd,6);
   }
   for(const s of[-1,1])cyl('log',s*(F.doorW*.5+.06),F.stiltH,F.cz+F.r,.08,F.wallH+.04,wd,7);
   box('log',0,F.stiltH+F.wallH-.12,F.cz+F.r,F.doorW+.32,.16,.22,wd);
   zfCone('thatch',0,F.stiltH+F.wallH-.14,F.cz,F.r+.72,F.coneH,th,{layers:F.layers});
   lathe('thatch',0,F.cz,[[F.r+.60,F.stiltH+F.wallH-.15],[.08,F.stiltH+F.wallH+F.coneH-.20]],24,th,{inward:true});
   if(H.slots.door==='ribbed_round_door'){
    zfRoundDoor(0,F.stiltH+.95,F.cz+F.r+.04,.52,wdL);
    ring('carved',0,F.stiltH+.95,F.cz+F.r+.03,.57,.055,wd,0,PI*.5,0);
   }else{
    quad('hide',0,F.stiltH+.92,F.cz+F.r+.05,F.doorW,1.65,P('hide'));
   }
   zfSteps('wood',0,F.stiltH,F.cz+F.r+.28,1.10,2,wd,.19,.30);
   smokeAt(0,F.stiltH+F.wallH+F.coneH-.15,F.cz,{r:.16});
   door(0,F.stiltH,F.cz+F.r,0,F.doorW);
   zjModYardProps(-1.85,1.85,0,F.cz+F.r+.65,H);
   zjDrawGrafts(H,{
    awning:{x:0,y:F.stiltH+F.wallH-.05,z:F.cz+F.r+.10,ry:0,w:2.2,d:1.1},
    parapet:[[0,F.stiltH+F.wallH+F.coneH-.15,F.cz,0]],
    yard:{x:F.chir*2.35,y:0,z:F.cz+F.r+.45,ry:0}
   });
   return;
  }

  if(F.kind==='oval_plank_thatch'){
   const g=zwGap(F.rz,F.doorW);
   zfOval('ashlar',0,F.cz,F.rx+.10,F.rz+.10,0,F.baseY,P('tuffDark'));
   zfOval('ashlar',0,F.cz,F.rx+.10,F.rz+.10,F.baseY,F.baseY,P('tuffDark'),{k1:0,up:true});
   zfOval('plank',0,F.cz,F.rx,F.rz,F.baseY,F.baseY+F.wallH,wdL,{a0:ZF_FRONT+g,a1:ZF_FRONT+TAU-g,rows:2});
   zfOval('plank',0,F.cz,F.rx-.10,F.rz-.10,F.baseY,F.baseY+F.wallH,wdL,{a0:ZF_FRONT+g,a1:ZF_FRONT+TAU-g,noflip:true});
   if(F.planned){
    zwPartitions(H.interior,'plank',wdL);
   }
   zfOval('thatch',0,F.cz,F.rx+.65,F.rz+.68,F.baseY+F.wallH-.18,F.roofTop,th,{k1:.02,rows:7,ex:1.25});
   zfOval('thatch',0,F.cz,F.rx+.54,F.rz+.56,F.baseY+F.wallH-.20,F.roofTop-.12,th,{k1:.02,rows:7,ex:1.25,noflip:true});
   /* Timber porch deck, posts & thatch hood */
   const pz=F.cz+F.rz+F.porchD*.5-.15;
   box('plank',0,0,pz,F.porchW,F.baseY,F.porchD,wdL);
   const postZ=F.cz+F.rz+F.porchD-.28;
   const xs=F.posts>=4?[-F.porchW*.46,-F.porchW*.18,F.porchW*.18,F.porchW*.46]:[-F.porchW*.45,F.porchW*.45];
   for(let i=0;i<xs.length;i++)cyl('log',xs[i],F.baseY,postZ,.085,1.95,wd,7);
   box('log',0,F.baseY+1.95,postZ,F.porchW+.16,.12,.14,wd);
   plane4('thatch',[-F.porchW*.54,F.baseY+F.wallH+.08,F.cz+F.rz-.35],[F.porchW*.54,F.baseY+F.wallH+.08,F.cz+F.rz-.35],
    [-F.porchW*.54,F.baseY+1.96,postZ+.25],.14,th);
   if(H.slots.lintel==='spirit_carved_lintel'){
    zfBand('patFrieze',0,F.baseY+2.02,F.cz+F.rz-.02,1.6,.34,0,WHITE);
   }
   const doorZ=F.cz+F.rz-.08;
   for(const s of[-1,1])box('log',s*(F.doorW*.5+.06),F.baseY,doorZ,.12,2.08,.14,wd);
   box('log',0,F.baseY+2.05,doorZ,F.doorW+.28,.14,.16,wd);
   if(H.slots.door==='ribbed_round_door'){
    zfRoundDoor(0,F.baseY+1.05,doorZ+.06,.54,wdL);
   }else{
    zfLeaf(0,F.baseY,doorZ,F.doorW,2.0,wdL,-.65);
   }
   zfSteps('wood',0,F.baseY,postZ+.22,1.25,2,wd,.19,.28);
   door(0,F.baseY,doorZ,0,F.doorW);
   FURNISH('zeijani_drying_trays',F.chir*(F.rx+.55),0,F.cz+.6,-F.chir*PI*.5,{setting:'outdoor'});
   FURNISH('zeijani_olla',-F.chir*(F.porchW*.34),F.baseY,postZ-.22,0,{v:1,setting:'outdoor'});
   zjDrawGrafts(H,{
    awning:{x:0,y:F.baseY+2.05,z:postZ+.12,ry:0,w:F.porchW,d:1.05},
    parapet:[[-F.porchW*.46,F.baseY+2.08,postZ,0],[F.porchW*.46,F.baseY+2.08,postZ,0]],
    yard:{x:-F.chir*(F.rx+.65),y:0,z:F.cz+1.4,ry:0}
   });
   return;
  }

  /* twin_drum_wood_house */
  const D1=F.drum1,D2=F.drum2;
  const dx=D2.cx-D1.cx,dz=D2.cz-D1.cz,ang12=Math.atan2(dz,dx),ang21=Math.atan2(-dz,-dx);
  const gDoor=zwGap(D1.r,F.doorW),gLink1=zwGap(D1.r,1.08),gLink2=zwGap(D2.r,1.08);
  /* Footings */
  for(const D of[D1,D2]){
   zfDrum('ashlar',D.cx,0,D.cz,D.r+.16,F.baseY,P('tuffDark'),{seg:28});
   cyl('ashlar',D.cx,F.baseY-.12,D.cz,D.r+.16,.12,P('tuffDark'),28);
  }
  /* Drum 1 (living): two arc sweeps leaving front door at ZF_FRONT and link throat at ang12 */
  const aF0=ZF_FRONT-gDoor,aF1=ZF_FRONT+gDoor;
  let aL0=ang12-gLink1,aL1=ang12+gLink1;
  while(aL0<aF1)aL0+=TAU;
  while(aL1<aL0)aL1+=TAU;
  zfDrum('log',D1.cx,F.baseY,D1.cz,D1.r,D1.wallH,wdL,{a0:aF1,a1:aL0,seg:18});
  zfDrum('log',D1.cx,F.baseY,D1.cz,D1.r,D1.wallH,wdL,{a0:aL1,a1:aF0+TAU,seg:18});
  zfDrum('plank',D1.cx,F.baseY,D1.cz,D1.r-.14,D1.wallH,wdL,{a0:aF1,a1:aL0,seg:18,inward:true});
  zfDrum('plank',D1.cx,F.baseY,D1.cz,D1.r-.14,D1.wallH,wdL,{a0:aL1,a1:aF0+TAU,seg:18,inward:true});

  /* Drum 2 (bedroom): sweep leaving link throat at ang21 */
  zfDrum('log',D2.cx,F.baseY,D2.cz,D2.r,D2.wallH,wdL,{a0:ang21+gLink2,a1:ang21+TAU-gLink2,seg:26});
  zfDrum('plank',D2.cx,F.baseY,D2.cz,D2.r-.14,D2.wallH,wdL,{a0:ang21+gLink2,a1:ang21+TAU-gLink2,seg:26,inward:true});

  /* Timber link throat & walk strip across the drum junction */
  const mx=(D1.cx+D2.cx)*.5,mz=(D1.cz+D2.cz)*.5,ryLink=Math.atan2(dx,dz);
  W(mx,0,mz,ryLink,()=>{
   box('plank',0,F.baseY-.12,0,1.45,.12,1.35,wdL);
   for(const s of[-1,1])box('log',s*.68,F.baseY,0,.14,D2.wallH,.95,wd);
   box('thatch',0,F.baseY+D2.wallH-.05,0,1.75,.36,1.35,th);
  });
  if(typeof KWALK!=='undefined'&&!PLACE_DRY){
   const pa=cvW(D1.cx,F.baseY,D1.cz),pb=cvW(D2.cx,F.baseY,D2.cz);
   KWALK.strip({a:[pa[0],pa[2],pa[1]],b:[pb[0],pb[2],pb[1]],w:1.0,name:(CURREC&&CURREC.tid||'mod')+'.drum-link',tag:'built:floor'});
  }

  /* Domed / conical thatch roofs + carved loft finial + spirit lintel */
  zfDome('thatch',D1.cx,F.baseY+D1.wallH-.12,D1.cz,D1.r+.58,D1.roofH,th,{seg:30,rows:9});
  cyl('carved',D1.cx,F.baseY+D1.wallH+D1.roofH-.14,D1.cz,.16,.40,wd,10);
  sph('carved',D1.cx,F.baseY+D1.wallH+D1.roofH+.28,D1.cz,.15,wd,1,10);
  zfCone('thatch',D2.cx,F.baseY+D2.wallH-.12,D2.cz,D2.r+.55,D2.roofH,th,{layers:2});

  /* Spirit lintel + ribbed round door + porthole rings */
  const fz=D1.cz+D1.r;
  box('carved',D1.cx,F.baseY+2.18,fz+.02,1.65,.42,.26,wd);
  zfBand('patFrieze',D1.cx,F.baseY+2.22,fz+.16,1.50,.34,0,WHITE);
  zfRoundDoor(D1.cx,F.baseY+1.10,fz+.06,.58,wdL);
  ring('carved',D1.cx,F.baseY+1.10,fz+.05,.64,.06,wd,0,PI*.5,0);
  ring('carved',D2.cx,F.baseY+1.45,D2.cz+D2.r+.02,.30,.05,wd,0,PI*.5,0);
  zfSteps('wood',D1.cx,F.baseY,fz+.32,1.35,2,wd,.19,.30);
  smokeAt(D1.cx,F.baseY+D1.wallH+D1.roofH+.15,D1.cz,{r:.14});
  door(D1.cx,F.baseY,fz,0,F.doorW);
  zjModYardProps(D2.cx-.5,D1.cx+1.7,0,fz+.55,H);
  zjDrawGrafts(H,{
   awning:{x:D1.cx,y:F.baseY+2.45,z:fz+.15,ry:0,w:2.4,d:1.15},
   parapet:[[D1.cx,F.baseY+D1.wallH+D1.roofH+.28,D1.cz,0]],
   yard:{x:D2.cx,y:0,z:D2.cz+D2.r+.85,ry:0}
  });
  return;
 }

 /* ======================== 2. CONSTRUCTED TUFF & BASALT DWELLINGS ======================== */
 if(F.mode==='constructed'){
  const C=zjModRockCols(H);

  if(F.kind==='single_corbel_dome'){
   zjModDomeRoom(0,0,F.r,ZF_FRONT,H,{dw:F.doorW,y1:F.drumY,rise:F.rise,hole:F.hole});
   const dz=F.r+.26;
   if(H.slots.door==='plank_leaf_door'){
    zfLeaf(0,.15,dz-.04,F.doorW,1.88,wdL,-.75);
   }else{
    quad('hide',0,1.05,dz+.02,F.doorW,1.80,P('hide'));
   }
   door(0,.15,dz,0,F.doorW);
   zjModYardProps(-2.1,1.9,0,dz+.35,H);
   zjDrawGrafts(H,{
    awning:{x:0,y:2.25,z:dz+.12,ry:0,w:2.2,d:1.1},
    parapet:[[-1.2,F.drumY+.1,1.2,0],[1.2,F.drumY+.1,1.2,0]],
    yard:{x:F.chir*2.35,y:0,z:dz-.2,ry:0}
   });
   return;
  }

  if(F.kind==='dome_cluster_court'){
   const Y=F.yard,yx0=-Y.w*.5,yx1=Y.w*.5,yz0=Y.cz-Y.d*.5,yz1=Y.cz+Y.d*.5;
   box('paving',0,0,Y.cz,Y.w+.2,.02,Y.d+.2,C.darkCol);
   for(let i=0;i<F.domes.length;i++){
    const d=F.domes[i];
    zjModDomeRoom(d.cx,d.cz,d.r,d.da,H,{dw:1.05,y1:d.y1,rise:d.rise,hole:d.hole});
    /* Walkable threshold strip from yard centre into each dome's interior */
    if(typeof KWALK!=='undefined'&&!PLACE_DRY){
     const dx=Math.cos(d.da),dz=Math.sin(d.da);
     const pa=cvW(d.cx+dx*(d.r+1.15),.08,d.cz+dz*(d.r+1.15)),pb=cvW(d.cx,.15,d.cz);
     KWALK.strip({a:[pa[0],pa[2],pa[1]],b:[pb[0],pb[2],pb[1]],w:1.10,name:(CURREC&&CURREC.tid||'mod')+'.th_'+d.id,tag:'built:floor'});
    }
   }
   /* Walled paved yard perimeter with gaps at street gate & each dome door */
   const wallSeg=(x0,z0,x1,z1)=>{
    const L=Math.hypot(x1-x0,z1-z0);if(L<.12)return;
    const ry=Math.atan2(x1-x0,z1-z0),mx=(x0+x1)*.5,mz=(z0+z1)*.5;
    box(C.wallMk,mx,0,mz,.30,Y.wallH,L,C.wallCol,ry);
    box(C.trimMk,mx,Y.wallH,mz,.42,.10,L+.10,C.trimCol,ry);
   };
   const spanWithGaps=(fixed,t0,t1,gaps,alongX)=>{
    const gs=gaps.slice().sort((a,b)=>a[0]-b[0]);
    let cur=t0;
    for(let i=0;i<gs.length;i++){
     const g0=Math.max(t0,gs[i][0]),g1=Math.min(t1,gs[i][1]);
     if(g0>cur+.08){
      if(alongX)wallSeg(cur,fixed,g0,fixed);else wallSeg(fixed,cur,fixed,g0);
     }
     cur=Math.max(cur,g1);
    }
    if(t1>cur+.08){
     if(alongX)wallSeg(cur,fixed,t1,fixed);else wallSeg(fixed,cur,fixed,t1);
    }
   };
   const northGaps=[],westGaps=[],eastGaps=[];
   for(let i=0;i<F.domes.length;i++){
    const d=F.domes[i],dx=Math.cos(d.da),dz=Math.sin(d.da);
    if(dz>.5)northGaps.push([d.cx-.62,d.cx+.62]);
    else if(dx>.5)westGaps.push([d.cz-.62,d.cz+.62]);
    else if(dx<-.5)eastGaps.push([d.cz-.62,d.cz+.62]);
   }
   spanWithGaps(yz1,yx0,yx1,[[-.70,.70]],true);
   spanWithGaps(yz0,yx0,yx1,northGaps,true);
   spanWithGaps(yx0,yz0,yz1,westGaps,false);
   spanWithGaps(yx1,yz0,yz1,eastGaps,false);

   /* Stepped gate lintel, painted pigment bands, and operable ajar zfLeaf gate */
   for(const s of[-1,1]){
    box(C.trimMk,s*.72,0,yz1,.24,2.28,.42,C.trimCol);
    const bw=(Y.w*.5-.88);
    if(bw>.4){
     box('plain',s*(.82+bw*.5),1.38,yz1+.16,bw,.09,.02,P(S.pigment||'turquoise'));
     box('plain',s*(.82+bw*.5),1.52,yz1+.16,bw,.05,.02,P(S.pigment2||'cinnabar'));
    }
   }
   zfStepLintel(C.trimMk,0,2.28,yz1,1.52,C.trimCol,{n:2,h:.22,d:.42});
   zfLeaf(0,.02,yz1-.12,1.20,2.18,wdL,1.40);
   door(0,0,yz1,0,1.20);
   zjModYardProps(-Y.w*.5-.9,Y.w*.5+.9,0,yz1+.65,H);
   zjDrawGrafts(H,{
    awning:{x:0,y:2.55,z:yz1+.18,ry:0,w:2.6,d:1.2},
    parapet:[[yx0,Y.wallH+.10,yz1,0],[yx1,Y.wallH+.10,yz1,0]],
    yard:{x:F.chir*(Y.w*.5+1.1),y:0,z:yz1+.35,ry:0}
   });
   return;
  }

  /* Rich 2-storey constructed: ziggurat_terrace_house & jali_sanctuary_manor */
  const M=F.main,hw=M.w*.5,hd=M.d*.5;
  const inst=zbBody(H.interior,{wall:C.wallMk,wallCol:C.wallCol});
  const B=inst&&inst.buildings&&inst.buildings[0];
  const RY=B?B.roof.y:(F.plinth+M.wallH);

  box(C.wallMk,0,0,0,M.w+.40,F.plinth,M.d+.40,C.darkCol);
  box('paving',0,F.plinth,0,M.w-.85,.02,M.d-.85,C.darkCol);
  zfSteps(C.wallMk,0,F.plinth,hd+.22,1.65,2,C.darkCol,.15,.32);

  /* Stepped doorway lintel + operable ajar street door */
  for(const s of[-1,1])box(C.trimMk,s*.74,F.plinth,hd+.06,.26,2.12,.18,C.trimCol);
  zfStepLintel(C.trimMk,0,F.plinth+2.12,hd+.10,1.62,C.trimCol,{n:3,h:.22,d:.24});
  zfLeaf(0,F.plinth,hd-.14,F.doorW,2.10,wdL,1.30);

  /* Inter-storey relief frieze band + corner pilasters */
  const fy=F.plinth+M.levels[0]-.28;
  for(const[x,z,ry,L]of[[0,hd+.04,0,M.w+.16],[0,-hd-.04,PI,M.w+.16],[hw+.04,0,PI*.5,M.d+.16],[-hw-.04,0,-PI*.5,M.d+.16]]){
   W(x,0,z,ry,()=>box(C.trimMk,0,fy,0,L,.60,.10,C.trimCol));
  }
  const fk=S.friezeKey||'patFrieze';
  zfBand(fk,0,fy+.04,hd+.10,M.w-.12,.52,0,WHITE);
  zfBand(fk,0,fy+.04,-hd-.10,M.w-.12,.52,PI,WHITE);
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box(C.trimMk,sx*(hw-.08),F.plinth,sz*(hd-.08),.42,RY-F.plinth,.42,C.trimCol);
  }

  /* Pierced jali screens on jali_sanctuary_manor upper bays */
  if(F.kind==='jali_sanctuary_manor'){
   const uy=F.plinth+M.levels[0]+.65;
   for(const sx of[-1,1]){
    box(C.trimMk,sx*(hw*.56),uy-.08,hd+.06,1.28,1.52,.14,C.trimCol);
    box('jali',sx*(hw*.56),uy,hd+.14,1.02,1.34,.05,C.trimCol);
    box(C.trimMk,sx*(hw+.05),uy-.08,0,.14,1.52,1.38,C.trimCol);
    box('jali',sx*(hw+.13),uy,0,.05,1.34,1.12,C.trimCol,PI*.5);
   }
  }

  /* Roof terrace slab with open stairwell cutout + 2F-to-roof-terrace interior stair */
  const top=RY+.25,y2=F.plinth+M.levels[0];
  const stW=1.02,stRun=3.10,stX=hw-.45-stW*.5-.02,stZ0=hd-.45-stRun,stZ1=hd-.45;
  const hx0=stX-stW*.5-.04,hx1=stX+stW*.5+.04,hz0=stZ0-.04,hz1=stZ1+.04;
  const rx0=-(M.w-.10)*.5,rx1=(M.w-.10)*.5,rz0=-(M.d-.10)*.5,rz1=(M.d-.10)*.5;
  if(hx0>rx0+.05)box(C.wallMk,(rx0+hx0)*.5,RY,0,hx0-rx0,.25,rz1-rz0,C.wallCol);
  if(rx1>hx1+.05)box(C.wallMk,(hx1+rx1)*.5,RY,0,rx1-hx1,.25,rz1-rz0,C.wallCol);
  if(hz0>rz0+.05)box(C.wallMk,(hx0+hx1)*.5,RY,(rz0+hz0)*.5,hx1-hx0,.25,hz0-rz0,C.wallCol);
  if(rz1>hz1+.05)box(C.wallMk,(hx0+hx1)*.5,RY,(hz1+rz1)*.5,hx1-hx0,.25,rz1-hz1,C.wallCol);
  const stN=14,stTr=stRun/stN,stRs=(top-y2)/stN;
  for(let i=0;i<stN;i++){
   box(C.wallMk,stX,y2+i*stRs,stZ0+(i+.5)*stTr,stW,stRs+.04,stTr+.02,C.darkCol);
  }
  /* Low stone stairwell coaming parapet on the roof terrace (open at top +z exit) */
  box(C.trimMk,hx0-.07,top,(hz0+hz1)*.5,.14,.72,hz1-hz0+.14,C.trimCol);
  box(C.trimMk,(hx0+hx1)*.5,top,hz0-.07,hx1-hx0+.28,.72,.14,C.trimCol);
  zjModMerlonParapet(M.w,M.d,top,H);
  zjModLanternDome(0,top,F.crown.cz,F.crown,H);

  if(F.awning){
   for(const sx of[-1,1])cyl('log',sx*3.4,top,hd-1.05,.065,2.15,wd,7);
   plane4('felt',[-3.8,top+2.15,hd-2.25],[3.8,top+2.15,hd-2.25],[-3.8,top+1.95,hd-.65],.04,P('alecap'));
  }
  FURNISH('zeijani_stone_bench',-2.4,top,hd-1.45,0,{setting:'outdoor'});
  FURNISH('zeijani_olla',3.3,top,-hd+1.15,0,{v:1,setting:'outdoor'});
  FURNISH('zeijani_drying_trays',-3.3,top,-hd+1.45,PI*.5,{setting:'outdoor'});

  door(0,F.plinth,hd,0,F.doorW);
  zjDrawGrafts(H,{
   awning:{x:0,y:F.plinth+2.85,z:hd+.16,ry:0,w:3.0,d:1.25},
   parapet:[[-hw+.22,top+.88,hd-.20,0],[hw-.22,top+.88,hd-.20,0],[-hw+.22,top+.88,-hd+.20,0],[hw-.22,top+.88,-hd+.20,0]],
   yard:{x:F.chir*(hw-.8),y:0,z:hd+.65,ry:0}
  });
  return;
 }

 /* ======================== 3. CARVED CAPPADOCIAN & RED-OXIDE DWELLINGS ======================== */
 cvFromItem(H.interior,{finish:F.finish,rock:F.rock});
 zfFixtures(H.interior);
 zjModCarvedFacade(H);
 door(0,0,0,0,F.doorW);
 zjDrawGrafts(H,{
  awning:{x:0,y:F.doorH+.85,z:.28,ry:0,w:F.doorW+1.0,d:1.2},
  parapet:[[-3.2,H.wealth==='rich'?7.6:4.8,.22,0],[3.2,H.wealth==='rich'?7.6:4.8,.22,0]],
  yard:{x:F.chir*4.6,y:0,z:.75,ry:0}
 });
}

function zjModRunDef(key,seedNum,styleMode,wealth,o){
 const opt=o||{};
 const v=opt.v|0;
 const sIdx=styleMode==='wooden'?1:(styleMode==='constructed'?2:3)+(wealth==='poor'?0:(wealth==='middle'?10:20));
 const hSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,sIdx,v):KRAND.hash(seedNum,sIdx,v));
 const id=opt.id!=null?opt.id:(key+'#'+v);
 const H=opt.house||ZJMOD.house({
  style:opt.style||styleMode,
  wealth:opt.wealth||wealth,
  frame:opt.frame,
  rock:opt.rock,
  domes:opt.domes,
  seed:hSeed,
  id,
  world:opt.world,
  detailMix:opt.detailMix!==undefined?opt.detailMix:null
 });
 if(typeof CURREC!=='undefined'&&CURREC){
  CURREC.ix=H.interior;
  CURREC.zjmod=H;
  if(H.frame.rock==='basalt'||H.frame.rock==='tuff')CURREC.tags.rock=H.frame.rock;
 }
 zjModDraw(H);
 return H;
}

if(typeof defBuilding==='function'){
 defBuilding({key:'zj_mod_wood_poor',name:'Modular wooden kipuka hut',seed:5801,cut:true,
  tags:{types:['dwelling-single'],wealth:'poor',style:'wooden'},w:11,d:12,h:7.5,budget:90000,
  note:'procedural kipuka timber and thatch hut (stilt round hut or oval plank hut) with KratorInteriors room',
  build(o){zjModRunDef('zj_mod_wood_poor',5801,'wooden','poor',o);}});

 defBuilding({key:'zj_mod_wood_mid',name:'Modular wooden kipuka house',seed:5802,cut:true,
  tags:{types:['dwelling-single'],wealth:'middle',style:'wooden'},w:15,d:13,h:8.0,budget:95000,
  note:'procedural kipuka twin-drum or planned oval timber house with spirit lintel and thatch dome',
  build(o){zjModRunDef('zj_mod_wood_mid',5802,'wooden','middle',o);}});

 defBuilding({key:'zj_mod_built_poor',name:'Modular corbelled dome hut',seed:5803,cut:true,
  tags:{types:['dwelling-single'],wealth:'poor',style:'constructed',rock:'tuff'},w:10,d:10,h:5.5,budget:85000,
  note:'procedural tuff or basalt ashlar corbelled dome with smoke hole and stepped white lintel',
  build(o){zjModRunDef('zj_mod_built_poor',5803,'constructed','poor',o);}});

 defBuilding({key:'zj_mod_built_mid',name:'Modular dome cluster court',seed:5804,cut:true,
  tags:{types:['dwelling-single'],wealth:'middle',style:'constructed',rock:'tuff'},w:20,d:16,h:6.0,budget:110000,
  note:'procedural 2 to 4 corbelled domes round a walled paved yard with stepped gate and painted bands',
  build(o){zjModRunDef('zj_mod_built_mid',5804,'constructed','middle',o);}});

 defBuilding({key:'zj_mod_built_rich',name:'Modular terrace and jali manor',seed:5805,cut:true,
  tags:{types:['dwelling-single'],wealth:'rich',style:'constructed',rock:'tuff'},w:14,d:13,h:11.5,budget:120000,
  note:'procedural two-storey tuff or basalt house with relief friezes, stepped merlon terrace, jali screens and crowning dome',
  build(o){zjModRunDef('zj_mod_built_rich',5805,'constructed','rich',o);}});

 defBuilding({key:'zj_mod_carved_poor',name:'Modular Cappadocian cell gallery',seed:5806,originFront:true,
  tags:{types:['dwelling-multi'],wealth:'poor',style:'carved',rock:'tuff',finish:'hewn'},w:20,d:22,h:10.5,budget:115000,
  note:'procedural hewn tuff gallery front with dovecote holes opening into a vaulted spine and 2 to 4 carved cells',
  build(o){zjModRunDef('zj_mod_carved_poor',5806,'carved','poor',o);}});

 defBuilding({key:'zj_mod_carved_mid',name:'Modular plastered rock house',seed:5807,originFront:true,
  tags:{types:['dwelling-single'],wealth:'middle',style:'carved',rock:'tuff',finish:'plaster'},w:25,d:23,h:11.5,budget:118000,
  note:'procedural plastered multi-room rock dwelling with vaulted living hall, bedroom, kitchen and rear store',
  build(o){zjModRunDef('zj_mod_carved_mid',5807,'carved','middle',o);}});

 defBuilding({key:'zj_mod_carved_rich',name:'Modular Petra and red-oxide estate',seed:5808,originFront:true,
  tags:{types:['dwelling-single'],wealth:'rich',style:'carved',rock:'tuff',finish:'polished'},w:28,d:33,h:13.5,budget:120000,
  note:'procedural polished tuff or prized red-oxide basalt rock estate with engaged columns, skylight court and sanctuary',
  build(o){zjModRunDef('zj_mod_carved_rich',5808,'carved','rich',o);}});
}

if(typeof module!=='undefined'){
 module.exports={zjModDraw,zjModRunDef};
}
