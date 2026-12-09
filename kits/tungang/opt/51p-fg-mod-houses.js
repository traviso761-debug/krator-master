// prefix: fg
/* ================================================================= FELLGANGS: modular houses & raider pueblos, drawer & defs (PLAN-MODULAR-HOUSES.md)
   [draw]. fgmodDraw(H, C, o) draws Fellgang range houses (hollow drystone walls, cross walls, loft, roof, FGMOD_DRAW slots)
   AND slot-driven Fellgang-Kimr raider pueblos (Wildcat, Skalphorn, Kraghoul) across line, L, U, and court shapes on KPUEBLO,
   with hollow rooms furnished via FG_WC_FURN, slot-driven facing/vigas/parapets/T-doors, and optional Dalab Giant refugee portals. */
(function(){
 'use strict';

 function fgmodPuebloCell(H,P,c,C,S,R){
  const h=P.storey,top=c.storeys*h,pts=fgWcCCW(c.pts),base=c.base||0,yb=base*h;
  const g=C&&C.gl?Math.min(0,...c.pts.map(p=>C.gl(p[0],p[1]))):0;
  const fSlot=H.slots['P.facing'],vSlot=H.slots['P.viga'],pSlot=H.slots['P.parapet'];
  const wc=fSlot==='faceBasalt'?fgCol('slate',C):fSlot==='faceEarth'?fgCol('earth',C):fgCol('stone',C);
  const pc=fgCol('plaster',C);
  if(!base)prism('stone',pts,Math.max((C&&C.lo!=null?C.lo:-1)-1,g-.4),.02,fgCol('stoneD',C));
  else prism('stoneD',pts,yb-.32,yb,fgCol('roofE',C));
  for(const r of (R||[]))fgWcRoom(P,c,r,C,S,wc,pc);
  prism('stoneD',fgWcInset(pts,.06),top,top+.14,fgCol('roofE',C));

  for(const E0 of KPUEBLO.EDGES){
   const side=E0[0],o2=c.nb[side]&&P.byId[c.nb[side]],nt=o2?o2.storeys*h:Math.max(g,yb);
   if(nt>=top-.01)continue;
   const E=fgWcEdge(c,side),si=['front','right','back','left'].indexOf(side);
   const p=c.pts,fx=p[1][0]-p[0][0],fz=p[1][1]-p[0][1],sg=Math.sign(fx*Math.cos(E.ry)-fz*Math.sin(E.ry))||1;
   W(E.m[0],0,E.m[1],E.ry,()=>{
    const L=E.L,pCol=fSlot==='faceBasalt'?fgCol('slate',C):fgCol('stone',C);
    box('stone',0,top,-.17,L+.02,.5,.34,pCol);
    if(pSlot==='paraSheet')box('rust',0,top+.5,-.17,L*.92,.045,.4,fgCol('rust',C));
    else if(pSlot==='paraRibs'&&c.storeys>=2&&(side!=='front'||!o2)){
     const nr=Math.max(2,Math.floor(L/1.15));
     for(let k=0;k<nr;k++){const rx=-L/2+(k+.5)*L/nr;beam('horn',[rx,top+.38,-.16],[rx,top+1.25,.12],.055,fgWcPal('horn'),true,5,.012);}}
    else if(pSlot==='paraSkull'&&c.hero&&side==='front'&&!C.worn){
     const ns=Math.max(2,Math.floor(L/1.4));
     for(let k=0;k<ns;k++){const sx=-L/2+(k+.5)*L/ns;fgWcSkull(sx,top+.5,-.14,0,.72,C);}}

    /* Slot-driven salvage cladding per exposed storey */
    const j0=Math.max(0,Math.floor(nt/h+1e-6));
    for(let j=j0;j<c.storeys;j++){
     const y0=j*h,y1=(j+1)*h,u0=fgWcU(P,c.seg*4+si,c.row*16+j+c.bi*97,82);
     if(fSlot!=='faceStone'&&fSlot!=='faceEarth'&&u0>=.24&&!(C.worn&&u0<.48)){
      const rm=side==='front'&&R?R.find(q=>q.storey===j&&q.face):null,ox=rm?sg*rm.u:null;
      let w=L*(.54+.36*fgWcU(P,c.seg,j*4+si,86)),hh=(y1-y0)*(.6+.3*fgWcU(P,c.seg,j*4+si,87));
      let x=(fgWcU(P,c.seg,j*4+si,88)-.5)*(L-w),y=y0+.1+((y1-y0)-hh-.16)*fgWcU(P,c.seg,j*4+si,89);
      if(ox!=null){const lo=ox-.78,hi=ox+.78,left=lo+L/2,right=L/2-hi;if(left>=right){w=Math.min(w,left-.1);x=-L/2+w/2+.05;}else{w=Math.min(w,right-.1);x=L/2-w/2-.05;}}
      if(w>.42){
       if(fSlot==='faceTin'||(fSlot==='faceBasalt'&&u0>.65))box('tin',x,y,.03,w,hh,.035,fgCol('tin',C));
       else if(fSlot==='facePlate'){box('plate',x,y,.035,w,hh,.05,fgCol('plate',C));for(const sx of [-1,1])for(const sy of [.16,.84])ellip('iron',x+sx*(w/2-.08),y+hh*sy,.07,.025,.025,.012,fgWcPal('iron'),0,4);}
       else if(fSlot==='faceCar'){const ccol=fgCol(u0<.65?'carpaint':'container',C);box('paint',x,y,.035,w,hh,.045,ccol);S.cars++;}
       else if(fSlot==='faceBasalt')box('hewn',x,y,.03,w,hh,.045,fgCol('slate',C));
       S.faced++;}}
     /* Slot-driven vigas on front and back faces */
     if(side==='front'||side==='back'){
      const nv=Math.max(2,Math.floor(L/.92)),yv=(j+1)*h-.32;
      for(let k=0;k<nv;k++){const vx=-L/2+(k+.5)*L/nv;
       if(vSlot==='vigaBone'){beam('skull',[vx,yv,-.05],[vx,yv+.02,.5],.095,fgWcPal('skull'),true,6,.115);if(k%2===0)box('horn',vx,yv-.06,.44,.16,.16,.1,fgWcPal('horn'));}
       else if(vSlot==='vigaRail'||(vSlot==='vigaFir'&&k%4===0&&fgWcU(P,c.seg+k,j,91)<.3))box('iron',vx,yv,.2,.09,.13,.42,fgWcPal('iron'));
       else box('pole',vx,yv-.02,.22,.16,.16,.45,fgCol('pole',C));}
      S.vigas+=nv;}}});}}

 function fgmodPuebloDoor(H,P,r,C,S){
  const c=P.byId[r.cell],E=fgWcEdge(c,'front'),y0=r.y0,p=c.pts;
  const fx=p[1][0]-p[0][0],fz=p[1][1]-p[0][1],sg=Math.sign(fx*Math.cos(E.ry)-fz*Math.sin(E.ry))||1;
  const tdSlot=H.slots['P.tdoor'];
  W(E.m[0],0,E.m[1],E.ry,()=>{const x=sg*r.u;
   if(r.face==='door'){
    if(tdSlot==='tdoorIvory'){
     for(const s of [-1,1])beam('skull',[x+s*.62,y0,.07],[x+s*.55,y0+1.98,.09],.075,fgWcPal('skull'),true,5,.04);
     pole('pole',[x-.82,y0+1.98,.1],[x+.82,y0+1.98,.1],.08,fgCol('pole',C),6);}
    else if(tdSlot==='tdoorPlate'){
     for(const s of [-1,1])box('plate',x+s*.58,y0,.06,.12,1.96,.08,fgCol('plate',C));
     box('plate',x,y0+1.94,.07,1.46,.14,.1,fgCol('plate',C));}
    else{
     for(const s of [-1,1])box('wood',x+s*.56,y0,.06,.12,1.94,.09,fgCol('wood',C));
     pole('pole',[x-.78,y0+1.96,.09],[x+.78,y0+1.96,.09],.08,fgCol('pole',C),6);}
    if(fgWcU(P,c.seg,r.storey,93)<.55)beam('hide',[x-.5,y0+1.86,.08],[x+.5,y0+1.86,.08],.1,fgCol('hide',C),true,7);
    S.doors++;}
   else box('rust',x+.42,y0+1.2,.08,.4,.48,.03,fgCol('rust',C),-.5);});}

 function fgmodPuebloDraw(H,C,o){
  const F=H.frame;
  if(typeof fgWcPlan==='function'&&typeof fgWcRoom==='function'){
   const sp=F.puebloSpec,P=fgWcPlan(sp);
   if(C&&C.rec)C.rec.pueblo=P;
   const D=fgWcDress(P);
   const S={faced:0,cars:0,vigas:0,doors:0,hatches:0,ladders:0,kivas:0,crest:0,trophies:0,deeds:0,slogans:0,shells:0,stakes:0,panels:0,rooms:0,furniture:0,paving:0,giantGate:0};
   const ox=-(P.bounds.x0+P.bounds.x1)/2,oz=-(P.bounds.z0+P.bounds.z1)/2;
   if(!PLACE_DRY&&typeof CURREC!=='undefined'&&CURREC&&CURREC.tid&&typeof SVTAGS!=='undefined'&&SVTAGS){
    const M=CM.clone(),at=(x,y,z)=>{const v=new THREE.Vector3(x+ox,y,z+oz).applyMatrix4(M);return [+v.x.toFixed(4),+v.y.toFixed(4),+v.z.toFixed(4)];};
    fgSet('registered',fgWcRegister(P,D,SVTAGS,CURREC.tid,at,CURREC.ry,CURREC.name));}
   const RB={};P.rooms.forEach(r=>(RB[r.cell]||(RB[r.cell]=[])).push(r));
   W(ox,0,oz,0,()=>{
    P.cells.forEach(c=>fgmodPuebloCell(H,P,c,C,S,RB[c.id]));
    if(!o||o.paving!==false)fgWcPaving(P,C,S);
    P.rooms.forEach(r=>{if(r.face)fgmodPuebloDoor(H,P,r,C,S);});
    P.hatches.forEach(Ht=>fgWcHatch(P,Ht,C,S));
    P.ladders.forEach(L=>fgWcLadder(L,C,P,S));
    P.kivas.forEach(kv=>fgWcKiva(kv,C,P,S));
    fgWcDressDraw(P,D,C,S);
    /* Dalab Giant refugee reinforced portal on Kraghoul / Skalphorn welloff & hero pueblos */
    if(F.giantGate&&P.cells.length){
     const gc=P.cells.find(c=>c.row===0)||P.cells[0],Eg=fgWcEdge(gc,'front');
     W(Eg.m[0],0,Eg.m[1],Eg.ry,()=>{
      for(const sx of [-1,1]){box('iron',sx*.95,0,.1,.18,3.15,.22,fgWcPal('iron'));pole('pole',[sx*.82,0,.14],[sx*.82,3.1,.14],.09,fgCol('pole',C),6);}
      box('plate',0,3.05,.12,2.25,.24,.26,fgCol('plate',C));
      fgWcHorns(0,3.42,.18,0,1.25,C);S.giantGate=1;});}
    for(const f of (P.furniture||[])){fgWcPlace(f.key,f.x,f.y+(f.kiva?0:.02),f.z,f.ry,f.v);S.furniture++;}
    const L0=P.ladders.find(L=>L.kind==='entry')||P.ladders[0];
    if(L0)door(L0.x,0,L0.z,L0.ry,1,2);else door(0,0,P.bounds.z1+.5,0,1,2);});
   fgSet('plan',P.id);fgSet('town',F.town||'wildcat');fgSet('pShape',F.pShape||'line');
   fgSet('cells',P.cells.length);fgSet('rooms',P.rooms.length);fgSet('pop',P.census.pop);
   for(const k in S)fgSet(k,S[k]);
   return;}
  if(typeof KPUEBLO!=='undefined'&&KPUEBLO.house){
   const plan=KPUEBLO.house(F.puebloSpec||{id:H.id,shape:'line',segs:F.cols,rows:2,maxStoreys:F.storeys,world:H.seed});
   if(C&&C.rec)C.rec.pueblo=plan;
   box('stone',0,0,0,F.w,F.H,F.d,0x888888);}}

 function fgmodDraw(H,C,o){const F=H.frame,S=H['style'];
  if(C&&C.rec)C.rec.ix=H.interior;
  if(F.kind==='pueblo'){fgmodPuebloDraw(H,C,o);return;}
  const fSlot=H.slots['F.front'],bigProj=fSlot==='porch'||fSlot==='cab',medProj=fSlot==='hideAwn'||fSlot==='plateHood';
  const bMaxD=F.box?F.box.d:F.d+.4,bMaxH=F.box?F.box.h:F.H+.4;
  const drawD=bigProj?Math.min(F.d,bMaxD-1.6):medProj?Math.min(F.d,bMaxD-.95):Math.min(F.d,bMaxD-.35);
  const zShift=bigProj?-.7:medProj?-.35:0;
  const topId=H.slots['R0.top'],topPad=topId==='stack'||topId==='spiked'?.55:.22;
  const topH=Math.max(F.wh+.9,Math.min(F.H,bMaxH-topPad));
  const hw=F.w/2,hd=drawD/2,th=F.th,wh=Math.min(F.wh,topH-.85),col=fgCol('stone',C);
  const roofForm=H.slots['R0.roof']==='copper'?'gable':(H.slots['R0.roof']||'gable');
  const plan=roofForm==='black'?'round':roofForm==='bow'?'bow':'rect';
  const drawBody=()=>{
   let S0={hw,hd,w:F.w,d:drawD,wh,th,x0:-hw+th,x1:hw-th,z0:-hd+th,z1:hd-th};
   if(typeof fgRange==='function'){
    const doors=[[0,1.0,Math.min(1.85,wh-.2)]];
    if(F.byre)doors.push([F.byre==='W'?-hw*.55:hw*.55,1.35,Math.min(1.85,wh-.2)]);
    const wins=F.kind==='hut'?[[hw*.45,.5,.55,.9]]:[[-hw*.45,.6,.65,.9],[hw*.45,.6,.65,.9]];
    const rise=Math.max(.85,topH-wh);
    S0=fgRange({w:F.w,d:drawD,wh,rise,th,plan,roof:roofForm,doors,wins,look:S.turf==='mossy'?'green':S.turf==='lush'?'flower':'patchy'},C);
   }else{
    fgWall(-hw,-hd,hw,-hd,th,0,wh,C,col);fgWall(-hw,hd,hw,hd,th,0,wh,C,col);
    fgWall(-hw,-hd,-hw,hd,th,0,wh,C,col);fgWall(hw,-hd,hw,hd,th,0,wh,C,col);
    const roofMat=H.slots['R0.roof']==='copper'?'copper':'turf';
    box(roofMat,0,wh,0,F.w+.3,Math.max(.4,topH-wh),drawD+.3,fgCol(roofMat,C));
   }
   /* cross walls from frame.xwalls (one source with H.interior) */
   for(const xw of F.xwalls){
    fgWall(xw,S0.z0,xw,S0.z1-1.1,.5,0,wh,C,col);
    fgWall(xw,S0.z1-.2,xw,S0.z1,.5,0,wh,C,col);}
   /* loft floor */
   if(F.loft){const lx=F.loft.end==='W'?-hw/2:hw/2,ly=Math.min(2.1,wh-.2);
    box('wood',lx,ly,-hd*.3,F.w*.35,.06,drawD*.45,fgCol('wood',C));}
   /* furnish rooms when kits/interiors is not active */
   if(typeof fgFurnishHome==='function')fgFurnishHome(S0,C,{tier:H.wealth==='small'?'poor':H.wealth==='welloff'?'rich':'common'});
   /* slots through FGMOD_DRAW */
   const ctx={S:S0,C,H};
   for(const k in H.slots){const id=H.slots[k],fn=FGMOD_DRAW[id];if(!fn)continue;
    if(typeof fgRange==='function'&&(k==='F.door'||k==='F.byreDoor'||k.startsWith('F.win.')))continue;
    if(k==='F.door')fn(Object.assign({x:0,y:0,z:hd,ry:0},ctx));
    else if(k==='B.door')fn(Object.assign({x:0,y:0,z:-hd,ry:Math.PI},ctx));
    else if(k==='F.byreDoor')fn(Object.assign({x:F.byre==='W'?-hw*.6:hw*.6,y:0,z:hd,ry:0},ctx));
    else if(k.startsWith('F.win.')){const i=+k.split('.')[2];fn(Object.assign({x:-hw*.45+i*2.1,y:1.15,z:hd+.02,ry:0},ctx));}
    else if(k==='R0.top')fn(Object.assign({x:0,y:topH,z:0,ry:0},ctx));
    else if(k==='F.front')fn(Object.assign({x:0,y:Math.min(2.0,wh-.15),z:hd+.42,ry:0},ctx));
    else if(k.startsWith('D.'))fn(Object.assign({x:hw*.35,y:Math.min(1.1,wh-.45),z:hd+.04,ry:0},ctx));}};
  if(zShift&&typeof W==='function')W(0,0,zShift,0,drawBody);else drawBody();}

 function buildMod(standing,key,boxKey,seedBase,o){
  const C=fgCx(o),v=C.v|0;
  const seed=o&&o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedBase,v,0):KRAND.hash(seedBase,v,0));
  const H=FGMOD.house({wealth:standing,seed,place:o&&o.place,town:o&&o.town,pShape:o&&o.pShape,fall:o&&o.fall,box:boxKey,id:key+'#'+v});
  fgmodDraw(H,C,o);}

 if(typeof defBuilding==='function'){
  const BS=FGMOD.BOXES['fg-hut'],BC=FGMOD.BOXES['fg-longhouse'],BW=FGMOD.BOXES['fg-headhouse'];
  const BH=typeof FG_WC_BB!=='undefined'?FG_WC_BB:FGMOD.BOXES['fg-wc-block'];
  const BE=FGMOD.BOXES['fg-mod-pueblo-ell'],BQ=FGMOD.BOXES['fg-mod-pueblo-court'];
  if(typeof TG!=='undefined'&&TG.fg&&TG.fg.BOX){
   TG.fg.BOX['fg-mod-small']={w:BS.w,d:BS.d,h:BS.h};
   TG.fg.BOX['fg-mod-common']={w:BC.w,d:BC.d,h:BC.h};
   TG.fg.BOX['fg-mod-welloff']={w:BW.w,d:BW.d,h:BW.h};
   TG.fg.BOX['fg-mod-hero']={w:BH.w,d:BH.d,h:BH.h};
   TG.fg.BOX['fg-mod-pueblo-ell']={w:BE.w,d:BE.d,h:BE.h};
   TG.fg.BOX['fg-mod-pueblo-court']={w:BQ.w,d:BQ.d,h:BQ.h};}
  defBuilding({key:'fg-mod-small',name:'Modular Fellgang house (small)',seed:9171,cut:true,w:BS.w,d:BS.d,h:BS.h,budget:FGMOD.CAP.small,
   tags:{types:['dwelling-single'],wealth:'poor',style:'drystone',role:'dwelling'},
   build(o){buildMod('small','fg-mod-small','fg-hut',9171,o);}});
  defBuilding({key:'fg-mod-common',name:'Modular Fellgang house (common)',seed:9172,cut:true,w:BC.w,d:BC.d,h:BC.h,budget:FGMOD.CAP.common,
   tags:{types:['dwelling-single'],wealth:'middle',style:'drystone',role:'dwelling'},
   build(o){buildMod('common','fg-mod-common','fg-longhouse',9172,o);}});
  defBuilding({key:'fg-mod-welloff',name:'Modular Fellgang house (welloff)',seed:9173,cut:true,w:BW.w,d:BW.d,h:BW.h,budget:FGMOD.CAP.welloff,
   tags:{types:['dwelling-single'],wealth:'rich',style:'drystone',role:'dwelling'},
   build(o){buildMod('welloff','fg-mod-welloff','fg-headhouse',9173,o);}});
  defBuilding({key:'fg-mod-hero',name:'Modular Raider pueblo line block (Wildcat / Skalphorn / Kraghoul)',seed:9174,cut:true,w:BH.w,d:BH.d,h:BH.h,budget:55000,
   tags:{types:['dwelling-multi'],wealth:'rich',style:'salvage',role:'dwelling'},
   build(o){buildMod(o&&o.standing||'hero','fg-mod-hero','fg-wc-block',9174,Object.assign({place:'wildcat',pShape:'line'},o||{}));}});
  defBuilding({key:'fg-mod-pueblo-ell',name:'Modular Raider L-pueblo (Wildcat / Skalphorn / Kraghoul)',seed:9175,cut:true,w:BE.w,d:BE.d,h:BE.h,budget:95000,
   tags:{types:['dwelling-multi'],wealth:'middle',style:'salvage',role:'dwelling'},
   build(o){buildMod(o&&o.standing||'welloff','fg-mod-pueblo-ell','fg-mod-pueblo-ell',9175,Object.assign({place:'wildcat',pShape:'L'},o||{}));}});
  defBuilding({key:'fg-mod-pueblo-court',name:'Modular Raider court pueblo (Wildcat / Skalphorn / Kraghoul)',seed:9176,cut:true,w:BQ.w,d:BQ.d,h:BQ.h,budget:150000,
   tags:{types:['dwelling-multi'],wealth:'rich',style:'salvage',role:'dwelling'},
   build(o){buildMod(o&&o.standing||'hero','fg-mod-pueblo-court','fg-mod-pueblo-court',9176,Object.assign({place:'wildcat'},o||{}));}});}
 if(typeof globalThis!=='undefined')globalThis.fgmodDraw=fgmodDraw;
})();
