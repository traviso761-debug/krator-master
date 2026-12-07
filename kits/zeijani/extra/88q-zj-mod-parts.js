/* ================================================================= ZEIJANI: modular parts, rock/dome dressings & Dasri grafts (88q)
   [draw]. Built directly on src/42-zj-forms.js, src/43-zj-wood.js, src/46-zj-built.js & src/40-zj-cave.js.
   Provides:
     - zjModDomeRoom: tuff or basalt ashlar corbelled dome room with stepped lintel, painted ring & optional smoke hole;
     - zjModMerlonParapet: Pueblo/Babylonian stepped merlon roof parapet with corner pilasters;
     - zjModLanternDome: crowning terrace dome (solid plaster or pierced jali sanctuary lantern lit from inside);
     - zjModDoorDress, zjModCarvedFacade, zjModYardProps;
     - zjDrawGrafts(H, ctx): 3D cross-kit accent drawer for Dhelv outpost trade grafts
       ('dasri:souq_striped_awning', 'dasri:shurfat_horn_pinnacle', 'dasri:halite_and_water_jars'). */

function zjModRockCols(H){
 const isBas=H.frame.rock==='basalt';
 const isRed=!!H.frame.redRoom;
 return{
  wallMk:isBas?'basalt':'ashlar',
  trimMk:isRed?'basaltPol':'tuffPol',
  wallCol:isBas?P('basalt'):P('tuff'),
  darkCol:isBas?P('basaltDark'):P('tuffDark'),
  trimCol:isRed?P('oxideRed'):P('white'),
  accentCol:isRed?P('oxideRose'):P('tuffRose')
 };
}

/* Corbelled dome room of tuff or basalt ashlar (generalises zbDomeRoom across rock & pigment choices) */
function zjModDomeRoom(cx,cz,r,da,H,o){
 const opt=o||{};
 const C=zjModRockCols(H);
 const R=r+.25,dw=opt.dw==null?.92:opt.dw,g=zwGap(R,dw),y1=opt.y1==null?2.15:opt.y1,rise=opt.rise==null?1.85:opt.rise;
 cyl(C.wallMk,cx,0,cz,R+.18,.15,C.darkCol,24);
 zfDrum(C.wallMk,cx,.15,cz,R,y1-.15,C.wallCol,{a0:da+g,a1:da+TAU-g,seg:26});
 zfDrum('plaster',cx,.15,cz,r,y1-.15,P('plaster'),{a0:da+g,a1:da+TAU-g,seg:26,inward:true});
 sector(C.wallMk,cx,cz,r,R,da+g-.03,da+g,.15,y1,C.wallCol);
 sector(C.wallMk,cx,cz,r,R,da-g,da-g+.03,.15,y1,C.wallCol);
 /* Painted pigment band below the dome springline */
 zfDrum('plain',cx,y1-.22,cz,R+.012,.09,P(H.style.pigment||'ochre'),{a0:da+g+.04,a1:da+TAU-g-.04,seg:26});
 zfDome(C.wallMk,cx,y1,cz,R,rise,C.wallCol,{hole:opt.hole,seg:26,rows:8});
 zfDome('plaster',cx,y1,cz,r,rise-.20,P('plaster'),{hole:opt.hole,seg:26,rows:8,inward:true});
 if(!opt.hole){
  cyl('copper',cx,y1+rise-.02,cz,.10,.26,P('copper'),8);
 }else{
  ring('tuffPol',cx,y1+rise*.94,cz,opt.hole+.06,.05,C.trimCol,0,0,0,16);
  smokeAt(cx,y1+rise+.08,cz,{r:.12});
 }
 const dx=Math.cos(da),dz=Math.sin(da),ry=Math.atan2(dx,dz),px=cx+dx*(R+.04),pz=cz+dz*(R+.04);
 W(px,0,pz,ry,()=>{
  for(const s of[-1,1])box(C.trimMk,s*(dw*.5+.11),.15,.02,.22,1.90,.32,C.trimCol);
  zfStepLintel(C.trimMk,0,2.05,.06,dw+.12,C.trimCol,{n:2,h:.20,d:.34});
 });
}

/* Pueblo / Babylonian stepped merlon roof parapet around w x d slab at height topY */
function zjModMerlonParapet(w,d,topY,H){
 const C=zjModRockCols(H);
 const hw=w*.5-.2,hd=d*.5-.2;
 for(const[x,z,bw,bd]of[[0,hd,w,.38],[0,-hd,w,.38],[hw,0,.38,d-.76],[-hw,0,.38,d-.76]]){
  box(C.wallMk,x,topY,z,bw,.68,bd,C.wallCol);
 }
 const nx=Math.max(5,Math.round((w-.8)/1.15));
 for(let i=0;i<=nx;i++){
  const x=-hw+.25+i*((w-.9)/nx);
  for(const z of[-hd,hd]){
   box(C.trimMk,x,topY+.68,z,.48,.20,.42,C.trimCol);
   box(C.trimMk,x,topY+.88,z,.24,.18,.42,C.trimCol);
  }
 }
 const nz=Math.max(4,Math.round((d-1.2)/1.20));
 for(let i=0;i<=nz;i++){
  const z=-hd+.45+i*((d-1.3)/nz);
  for(const x of[-hw,hw]){
   box(C.trimMk,x,topY+.68,z,.42,.20,.48,C.trimCol);
   box(C.trimMk,x,topY+.88,z,.42,.18,.24,C.trimCol);
  }
 }
}

/* Crowning rooftop dome: solid plastered dome or pierced jali sanctuary lantern lit from within */
function zjModLanternDome(cx,topY,cz,Cr,H){
 const C=zjModRockCols(H);
 const r=Cr.r,dh=Cr.drumH,rise=Cr.rise;
 if(Cr.jali){
  /* Octagonal/round sanctuary drum with 8 stone piers and pierced jali lattice screens */
  cyl(C.trimMk,cx,topY,cz,r+.14,.16,C.trimCol,24);
  for(let k=0;k<8;k++){
   const a0=k*TAU/8,a1=(k+1)*TAU/8,am=(a0+a1)*.5;
   zfColumn(C.trimMk,cx+Math.cos(a0)*r,topY+.16,cz+Math.sin(a0)*r,.12,dh,C.trimCol);
   const mx=cx+Math.cos(am)*(r-.04),mz=cz+Math.sin(am)*(r-.04),span=2*r*Math.sin(PI/8)-.24;
   box('jali',mx,topY+.20,mz,.06,dh-.24,span,C.trimCol,PI*.5-am);
  }
  cyl(C.trimMk,cx,topY+.16+dh,cz,r+.16,.14,C.trimCol,24);
  zfDome('jali',cx,topY+.30+dh,cz,r,rise,C.trimCol,{seg:24,rows:8});
  sph('glow',cx,topY+.55,cz,.22,P('flame'),1,12);
  haloAt(cx,topY+.65,cz,0xffb04a,true);
  cyl('copper',cx,topY+.30+dh+rise-.02,cz,.13,.32,P('copper'),10);
  cone('copper',cx,topY+.62+dh+rise,cz,.15,.65,P('copper'),10);
 }else{
  zfDrum(C.wallMk,cx,topY,cz,r,dh,C.wallCol,{seg:28});
  cyl(C.trimMk,cx,topY+dh,cz,r+.08,.12,C.trimCol,28);
  zfDome('plaster',cx,topY+dh+.12,cz,r,rise,P('plaster'),{seg:28,rows:9});
  cyl('copper',cx,topY+dh+.12+rise-.02,cz,.12,.38,P('copper'),8);
  cone('copper',cx,topY+dh+.48+rise,cz,.14,.48,P('copper'),8);
 }
}

/* Outdoor Zeijani household props according to H.slots.yard */
function zjModYardProps(xL,xR,y,z,H){
 const yk=H.slots.yard;
 if(yk==='glow_basin_pair'){
  FURNISH('zeijani_glow_basin',xL,y,z,0,{setting:'outdoor'});
  FURNISH('zeijani_glow_basin',xR,y,z,0,{setting:'outdoor'});
 }else if(yk==='bench_and_olla'){
  FURNISH('zeijani_stone_bench',xL,y,z,0,{setting:'outdoor'});
  FURNISH('zeijani_olla',xR,y,z,0,{v:1,setting:'outdoor'});
 }else if(yk==='drying_trays_and_olla'){
  FURNISH('zeijani_drying_trays',xL,y,z,.25,{setting:'outdoor'});
  FURNISH('zeijani_olla',xR,y,z,0,{v:0,setting:'outdoor'});
 }else{
  FURNISH('zeijani_olla',xR,y,z,0,{v:0,setting:'outdoor'});
  FURNISH('zeijani_alecap_basket',xL,y,z,.4,{setting:'outdoor'});
 }
}

/* Carved facade builder for poor / middle / rich rock-cut dwellings (z = 0 face, rock at -z) */
function zjModCarvedFacade(H){
 const F=H.frame,S=H.style,w=H.wealth;
 const isRed=!!F.redRoom;
 const trimMk=isRed?'basaltPol':(w==='poor'?'tuffHewn':'tuffPol');
 const trimCol=isRed?P('oxideRed'):P('white');
 const secCol=isRed?P('oxideRose'):P('white');
 const pig1=P(S.pigment||'cinnabar'),pig2=P(S.pigment2||'turquoise');

 if(w==='poor'){
  if(F.kind==='mushroom_hood_gallery'){
   for(const s of[-1,1])box(trimMk,s*1.02,0,.06,.28,2.85,.24,trimCol);
   zfStepLintel(trimMk,0,2.85,.08,2.25,trimCol,{n:3,h:.25,d:.28});
   zfDome('tuffPol',0,3.72,-.04,2.10,1.22,trimCol,{a0:0,a1:PI,seg:16,rows:6});
   box('tuffPol',0,3.62,.50,4.3,.14,1.1,trimCol);
   for(const s of[-1,1]){
    zfNiche(s*1.65,1.35,.02,.32,.42);
    FURNISH('zeijani_slipper_lamp',s*1.65,1.35,.05,0,{setting:'outdoor'});
    zfDovecote(s*3.8,2.0,.02,2,F.dovecoteRows+1,{paint:S.pigment||'ochre',dx:.56,dy:.70});
   }
   box('plain',0,5.25,.01,6.6,.12,.03,pig2);
   box('plain',0,5.42,.01,6.6,.06,.03,pig1);
  }else{
   zfArch(trimMk,0,0,.02,1.82,2.95,.40,trimCol,{key:true,keyMk:'tuffPol'});
   box(trimMk,0,0,.28,2.5,.12,.48,trimCol);
   for(const s of[-1,1]){
    zfNiche(s*1.85,1.40,.02,.34,.44);
    FURNISH('zeijani_slipper_lamp',s*1.85,1.40,.05,0,{setting:'outdoor'});
   }
   box('plain',0,3.85,.01,7.4,.13,.03,pig1);
   box('plain',0,4.04,.01,7.4,.07,.03,pig2);
   zfDovecote(0,4.55,.02,F.dovecoteCols,F.dovecoteRows,{paint:S.pigment||'cinnabar'});
  }
  zjModYardProps(-3.2,3.1,0,.62,H);
  return;
 }

 if(w==='middle'){
  zfArch('tuffPol',0,0,.02,1.88,2.98,.42,trimCol,{key:true,keyMk:'basaltPol',keyCol:P('basaltDark')});
  box('tuffPol',0,0,.28,2.6,.12,.50,trimCol);
  zfStepLintel('tuffPol',0,3.25,.10,2.8,trimCol,{n:2,h:.24,d:.32});
  box('plaster',0,3.85,.06,6.8,.78,.18,P('plaster'));
  zfBand(u_bandKey(S,false),0,3.90,.16,6.5,.68,0,WHITE);
  box('plain',0,4.72,.02,8.4,.10,.03,pig1);
  box('plain',0,4.88,.02,8.4,.06,.03,pig2);
  for(const s of[-1,1]){
   zfNiche(s*2.05,1.42,.02,.36,.46);
   FURNISH('zeijani_slipper_lamp',s*2.05,1.42,.05,0,{setting:'outdoor'});
   /* Framed plaster blind/vented jali windows flanking portal */
   box('tuffPol',s*4.2,1.25,.08,1.15,1.45,.18,trimCol);
   box('jali',s*4.2,1.35,.18,.88,1.22,.05,trimCol);
  }
  zjModYardProps(-3.5,3.5,0,.65,H);
  return;
 }

 /* rich carved: Petra engaged-column order or prized red-oxide stepped sanctuary */
 for(const s of[-1,1])box(trimMk,s*1.28,0,.10,.28,3.25,.38,trimCol);
 box(trimMk,0,0,.32,2.8,.12,.56,trimCol);
 zfStepLintel(trimMk,0,3.25,.12,2.35,trimCol,{n:3,h:.28,d:.38});
 box(trimMk,0,4.18,.08,3.8,1.55,.22,secCol);
 zfBand(isRed?'patGlazedBeetle':'patLabyrinth',0,4.24,.20,3.5,1.42,0,WHITE);

 for(let i=0;i<F.columns.length;i++){
  zfColumn(trimMk,F.columns[i],0,.34,.38,6.0,trimCol,{square:isRed&&i%2===1});
 }
 const entW=F.columns.length>=4?13.6:11.6;
 box(trimMk,0,6.0,.28,entW,.44,.82,trimCol);
 box('plain',0,5.96,.70,entW,.06,.02,isRed?P('alecap'):pig1);
 box(trimMk,0,6.44,.18,entW-.6,.86,.56,secCol);
 zfBand(S.friezeKey||'patFriezeB',0,6.46,.47,entW-.9,.82,0,WHITE);
 box(trimMk,0,7.30,.32,entW+.8,.28,.96,trimCol);
 box('plain',0,7.28,.81,entW+.8,.05,.02,pig2);
 zfStepLintel(trimMk,0,7.58,.18,7.6,trimCol,{n:3,h:.34,d:.52});
 cone('copper',0,8.62,.20,.20,.68,P('copper'),10);

 for(const s of[-1,1]){
  zfNiche(s*3.85,1.45,.02,.38,.48);
  FURNISH('zeijani_slipper_lamp',s*3.85,1.45,.05,0,{setting:'outdoor'});
  /* Skylight kerb ring up on top of the rock mass */
 }
 /* Low stone kerb around skylight mouth on top of the rock block */
 zfRingWall(trimMk,F.skylight.cx,F.skylight.cz,F.skylight.r1+.05,F.skylight.r1+.35,F.mass.y1-.2,F.mass.y1+.55,trimCol);
 zjModYardProps(-2.0,2.0,0,.92,H);
 FURNISH('zeijani_stone_bench',-6.4,0,.65,0,{setting:'outdoor'});
 FURNISH('zeijani_olla',6.4,0,.60,0,{v:1,setting:'outdoor'});
}

function u_bandKey(S,rich){
 if(S.friezeKey)return S.friezeKey;
 return rich?'patFriezeB':'patGlazed';
}

/* 3D cross-kit accent drawer for Dhelv outpost caravan-trade grafts (Dasri donors) */
function zjDrawGrafts(H,ctx){
 const G=H.grafts;
 if(!G)return;
 const c=ctx||{};

 /* 1. G.awning -> dasri:souq_striped_awning */
 if(G['G.awning']==='dasri:souq_striped_awning'&&c.awning){
  const A=c.awning,aw=A.w==null?2.8:A.w,ad=A.d==null?1.35:A.d;
  W(A.x,A.y,A.z,A.ry||0,()=>{
   for(const sx of[-1,1]){
    pole('wood',[sx*(aw*.5-.08),-1.85,ad],[sx*(aw*.5-.08),.02,ad],.045,P('woodD'),6);
    beam('wood',[sx*(aw*.5-.08),.08,.04],[sx*(aw*.5-.08),-.22,ad+.05],.04,P('woodD'),true,6);
   }
   /* Striped camel-wool canopy: terracotta/cinnabar, bone and ochre woven bands */
   const stripes=5,sw=aw/stripes;
   for(let i=0;i<stripes;i++){
    const x0=-aw*.5+i*sw,x1=x0+sw;
    const col=i%2===0?P('cinnabar'):(i%4===1?P('bone'):P('ochre'));
    plane4('felt',[x0,.10,.02],[x1,.10,.02],[x0,-.22,ad],.03,col);
   }
   box('felt',0,-.27,ad,aw,.10,.03,P('ochre'));
  });
 }

 /* 2. G.parapet -> dasri:shurfat_horn_pinnacle */
 if(G['G.parapet']==='dasri:shurfat_horn_pinnacle'&&c.parapet){
  const pts=c.parapet;
  for(let i=0;i<pts.length;i++){
   const p=pts[i];
   W(p[0],p[1],p[2],p[3]||0,()=>{
    /* Whitewashed juss stepped base + twin horned Dasri shurfat pinnacle */
    box('plaster',0,0,0,.38,.22,.38,P('white'));
    box('plaster',0,.22,0,.28,.20,.28,P('white'));
    for(const sx of[-1,1]){
     beam('plaster',[sx*.07,.38,0],[sx*.14,.68,0],.055,P('white'),false);
    }
    sph('copper',0,.50,0,.05,P('copper'),1,8);
   });
  }
 }

 /* 3. G.yard -> dasri:halite_and_water_jars */
 if(G['G.yard']==='dasri:halite_and_water_jars'&&c.yard){
  const Y=c.yard;
  W(Y.x,Y.y,Y.z,Y.ry||0,()=>{
   /* Cedar trade pallet with crystalline Jabal halite salt blocks + shaded qadad water jars */
   box('plank',0,0,0,1.25,.08,.78,P('wood'));
   box('tuffPol',-.32,.08,-.08,.36,.26,.32,P('white'));
   box('tuffPol',-.28,.34,-.06,.28,.20,.24,P('bone'));
   box('glass',-.26,.54,-.06,.18,.10,.16,P('white'));
   cyl('ceramic',.26,.08,.06,.18,.52,P('plaster'),12,.11);
   cyl('wood',.26,.60,.06,.13,.04,P('woodD'),10);
   cyl('ceramic',.48,.08,-.14,.14,.40,P('ceramic'),10,.09);
  });
 }
}

const ZJMOD_DRAW={
 zjModRockCols,
 zjModDomeRoom,
 zjModMerlonParapet,
 zjModLanternDome,
 zjModYardProps,
 zjModCarvedFacade,
 zjDrawGrafts
};
if(typeof module!=='undefined')module.exports=ZJMOD_DRAW;
