/* ================================================================= DALAB: modular houses, drawer & defs (PLAN-REVAMP.md D-R4)
   [draw]. dmodDraw(H) draws a DMOD record (88p) in the running def's frame:
   - Drums drawn through dnDrumBody (88o: hollow N-gon facets cut at every opening when VERN.cur.hollow is on, 1-instance
     cylinder when off); rectangular halls/rows/stacks/platforms drawn through vnBody (69e).
   - Defs: dalab_mod_poor, dalab_mod_middle, dalab_mod_rich (nv: 8 examples each, wired to KMODHOUSE.seedFor so the sheet's
     'Randomize seed' and 'Copy seed' buttons reroll and inspect every modular house).
   - Attaches H onto G.userData.xmod so interiors glue and core/modhouse/host/96m-modhouse-host.js inspect it seamlessly. */
function dmodCols(H){
 const S=H.style,reg=S.register;
 const wallArr=reg==='cyclopean'?DPAL.cyclopean:reg==='shumar_stone'?DPAL.shumarStone:reg==='south_drystone'?DPAL.southStone:
  reg==='timber'?DPAL.wood:H.wealth==='poor'?DPAL.earth:DPAL.cream;
 return{
  wall:dCol(wallArr),
  earthDark:dCol(DPAL.earthDark),
  stone:dCol(reg==='shumar_stone'?DPAL.shumarStone:reg==='cyclopean'?DPAL.cyclopean:DPAL.stone),
  wood:dCol(DPAL.wood),
  woodDark:dCol(DPAL.wood).clone().multiplyScalar(.78),
  woodGrey:dCol(DPAL.woodGrey),
  thatch:dCol(DPAL.thatch),
  shingle:dCol(DPAL.shingle),
  turf:dCol(DPAL.turf),
  turq:dCol(DPAL.turq),
  red:dCol(DPAL.red),
  cream:dCol(DPAL.cream),
  hide:dCol(DPAL.hide),
  glaze:dCol(DPAL.glazeTeal),
  livingWood:dCol(DPAL.livingWood)
 };
}

function dmodWallItems(S){
 const reg=S.register;
 if(reg==='cyclopean'||reg==='shumar_stone'||reg==='south_drystone')return{box:'vStone',drum:'dStoneDrumB'};
 if(reg==='timber')return{box:'vWood',drum:'dWoodDrum'};
 return{box:'dEarth',drum:'dEarthDrumB'};
}

function dmodDrumRoof(dr,roofId,col){
 const x=dr.cx,y=dr.y+dr.h,z=dr.cz,r=dr.r,rise=r*1.02;
 if(roofId==='turf_dome'){
  /* Thracian tumulus stone crepis kerb ring around the turf dome's shoulder */
  const nC=16,segW=Math.PI*2*(r+.12)/nC+.04;
  for(let k=0;k<nC;k++){
   const a=(k+.5)/nC*Math.PI*2,p=dnOnRing(x,z,r+.10,a);
   vB('vStone',p[0],y-.22,p[1],segW,.26,.22,a,col.stone);
  }
  kput('dTurfDome',[x,y-.1,z],null,[r*1.08,r*.68,r*1.08],col.turf);
  return y+r*.68;
 }
 if(roofId==='thatch_tier'){
  vnThatchCone(x,y,z,r,rise*.62,col.thatch);
  vnThatchCone(x,y+rise*.46,z,r*.68,rise*.66,col.thatch);
  return y+rise*1.12;
 }
 if(roofId==='shingle_cone'){
  kput('dConeSh',[x,y-.28,z],null,[r*1.18,rise+.28,r*1.18],col.shingle);
  return y+rise;
 }
 if(roofId==='tile_cone'){
  kput('dConeTile',[x,y-.28,z],null,[r*1.18,rise+.28,r*1.18],null);
  return y+rise;
 }
 vnThatchCone(x,y,z,r,rise,col.thatch);
 return y+rise;
}

function dmodBoxRoof(B,F,roofId,col){
 const topY=B.y+B.h+(F.storeys>1?(B.h1||2.7):0);
 if(roofId==='flat_terrace'){
  const pw=B.W+.16,pd=B.D+.16,ph=.55;
  vB('dEarth',B.cx,topY-.18,B.cz,B.W,0.22,B.D,0,col.wall);
  vB('dEarth',B.cx,topY,B.cz+pd/2-.12,pw,ph,.24,0,col.wall);
  vB('dEarth',B.cx,topY,B.cz-pd/2+.12,pw,ph,.24,0,col.wall);
  vB('dEarth',B.cx+pw/2-.12,topY,B.cz,.24,ph,pd-.48,0,col.wall);
  vB('dEarth',B.cx-pw/2-.12,topY,B.cz,.24,ph,pd-.48,0,col.wall);
  return topY+ph;
 }
 if(roofId==='stepped_pyr'){
  const cy=dnCornice(B.cx,topY-.2,B.cz,B.W,B.D,0,col.stone,2);
  const f=loc(B.cx,B.cz,0,B.D/2+.12,0);
  vB('dReliefTq',f[0],topY-.1,f[1],B.W-.4,.7,.16,0);
  kput('dPyrTile',[B.cx,cy,B.cz],null,[B.W*.56,2.1,B.D*.56],null);
  for(let ax=-B.W*.38;ax<=B.W*.38+.01;ax+=1.6)kput('dAkroterion',[B.cx+ax,cy+.04,B.cz+B.D/2+.14],null,[.22,.30,.22],null);
  return cy+2.1;
 }
 if(roofId==='turf_dome'){
  vB('vStone',B.cx,topY-.14,B.cz,B.W+.48,.24,B.D+.48,0,col.stone);
  vB('dTurf',B.cx,topY+.08,B.cz,B.W+.4,.55,B.D+.4,0,col.turf);
  vB('dTurf',B.cx,topY+.52,B.cz,B.W*.72,.45,B.D*.72,0,col.turf);
  return topY+.97;
 }
 /* pitched shingle / tile / thatch hip over hall */
 const mat=roofId==='tile_cone'?'dHipTile':'vHipSh';
 kput(mat==='vHipSh'?'dHipTile':mat,[B.cx,topY,B.cz],null,[B.W*.56,1.85,B.D*.56],roofId==='tile_cone'?null:col.shingle);
 if(roofId==='tile_cone'){
  for(let ax=-B.W*.38;ax<=B.W*.38+.01;ax+=1.6)kput('dAkroterionCu',[B.cx+ax,topY+.02,B.cz+B.D/2+.08],null,[.20,.28,.20],null);
 }
 return topY+1.85;
}

function dmodDraw(H){
 reseed(46101+(H.seed%9973));
 const F=H.frame,S=H.style,col=dmodCols(H),wi=dmodWallItems(S);
 const C=VERN.cur,hollow=!!(C&&C.hollow&&H.interior);
 const ops=DMOD.openings(H),roofId=H.slots['R.roof'];
 let apexY=4.5;

 /* 1. Plinths & Bodies */
 for(const dr of F.drums){
  dnDrum('vStone',dr.cx,0,dr.cz,dr.r+.22,dr.y+.04,col.stone);
  const dOps=ops.filter(o=>o.target===dr.id);
  dnDrumBody(wi.box,dr.cx,dr.y,dr.cz,dr.r,dr.h,col.wall,{
   n:F.facets,t:F.wallT,k:.05,drumItem:wi.drum,cuts:dOps,floorC:col.woodDark
  });
  const ryTop=dmodDrumRoof(dr,dr.id==='main'?roofId:(H.wealth==='rich'?'tile_cone':'thatch_cone'),col);
  if(ryTop>apexY)apexY=ryTop;
 }

 for(const bx of F.boxes){
  vB('vStone',bx.cx,0,bx.cz,bx.W+.5,bx.y+.02,bx.D+.5,0,col.stone);
  if(F.kind==='platform'){
   /* stepped cyclopean platform stair to the raised threshold */
   const bw=bx.W/bx.bays,dx=bx.cx-bx.W/2+bw*(S.doorBay+.5),zf=bx.cz+bx.D/2;
   dnFlight(dx,0,zf+1.55,dx,bx.y,zf+.18,1.9,col.stone,0);
  }
  vnBody(wi.box,bx.cx,bx.y,bx.cz,bx.W,bx.h,bx.D,0,col.wall,{t:F.wallT,k:.03});
  if(F.storeys>1){
   const h1=bx.h1||2.7;
   vnBody(wi.box,bx.cx,bx.y+bx.h,bx.cz,bx.W,h1,bx.D,0,col.wall,{t:F.wallT,k:.02,floor:false});
   dnTrimBand(bx.cx,bx.y+bx.h-.08,bx.cz,bx.W,bx.D,0,.18);
  }
  const ryTop=dmodBoxRoof(bx,F,roofId,col);
  if(ryTop>apexY)apexY=ryTop;
 }

 /* rich courtyard low enclosing wall */
 if(F.kind==='court'){
  const hw=H.lot.w/2-.6,hd=H.lot.d/2-.8;
  for(const sx of[-1,1]){
   vB('dEarth',sx*hw,0,0,.35,1.65,hd*2,0,col.wall);
   vB('dEarth',sx*(hw/2+1.2),0,hd,.35,1.65,hw-2.0,Math.PI/2,col.wall);
  }
 }

 vnReg('Modular Dalab house, '+H.wealth+' ('+F.kind+', '+S.register+')',0,0,Math.max(H.lot.w,H.lot.d)/2,apexY+1.2);

 /* 2. Face openings (doors & windows) */
 if(F.boxes.length){
  const B=F.boxes[0],bw=B.W/B.bays;
  for(let s=0;s<F.storeys;s++){
   const yBase=s===0?B.y:B.y+B.h,sh=s===0?B.h:(B.h1||2.7);
   for(let b=0;b<B.bays;b++){
    const id=H.slots['F.'+s+'.'+b],fn=DMOD_DRAW[id];if(!fn)continue;
    const x=B.cx-B.W/2+bw*(b+.5),z=B.cz+B.D/2;
    fn({shape:'box',x,y:yBase,z,ry:0,sill:.95,h:sh,w:bw,wallT:F.wallT,hollow,col,H});
   }
  }
 }else{
  const D0=F.drums[0];
  for(let sec=0;sec<D0.sectors;sec++){
   const id=H.slots['R.0.'+sec],fn=DMOD_DRAW[id];if(!fn)continue;
   const ry=sec/D0.sectors*Math.PI*2,p=dnOnRing(D0.cx,D0.cz,D0.r,ry);
   fn({shape:'drum',x:p[0],y:D0.y,z:p[1],ry,sill:1.05,h:D0.h,w:1.8,wallT:F.wallT,hollow,col,H,drum:D0});
  }
  if(F.drums[1]){
   const D1=F.drums[1],dA=D1.cx>0?-Math.PI/3:Math.PI/3,p0=dnOnRing(D1.cx,D1.cz,D1.r,dA);
   const dFn=DMOD_DRAW[H.slots['W.0.0']];
   if(dFn)dFn({shape:'drum',x:p0[0],y:D1.y,z:p0[1],ry:dA,sill:1.05,h:D1.h,w:1.5,wallT:F.wallT,hollow,col,H,drum:D1});
   const wFn=DMOD_DRAW[H.slots['W.0.2']];
   if(wFn){const a2=dA+Math.PI*.65,p2=dnOnRing(D1.cx,D1.cz,D1.r,a2);
    wFn({shape:'drum',x:p2[0],y:D1.y,z:p2[1],ry:a2,sill:1.05,h:D1.h,w:1.4,wallT:F.wallT,hollow,col,H,drum:D1});}
  }
 }
 if(F.kind==='court'){
  for(const dr of F.drums){
   const a=dr.doorA==null?0:dr.doorA,p=dnOnRing(dr.cx,dr.cz,dr.r,a);
   DMOD_DRAW.post_door({shape:'drum',x:p[0],y:dr.y,z:p[1],ry:a,sill:1.05,h:dr.h,w:1.5,wallT:F.wallT,hollow,col,H,drum:dr});
  }
 }

 /* 3. Band, Crown, Porch, Sun, Living, Yard, Patch */
 const mainDrum=F.drums[0]||null,mainBox=F.boxes[0]||null;
 {const fn=DMOD_DRAW[H.slots['R.band.0']];
  if(fn){if(mainBox)fn({x:mainBox.cx,y:mainBox.y,z:mainBox.cz+mainBox.D/2,ry:0,h:mainBox.h,w:mainBox.W,col,H});
   else if(mainDrum)fn({x:mainDrum.cx,y:mainDrum.y,z:mainDrum.cz+mainDrum.r,ry:0,h:mainDrum.h,w:mainDrum.r*2,col,H,drum:mainDrum});}}

 {const fn=DMOD_DRAW[H.slots['R.crown']];
  if(fn){
   const cx=mainBox?(roofId==='flat_terrace'?(mainBox.cx-mainBox.W/2+(mainBox.W/mainBox.bays)*(S.doorBay+.5)):mainBox.cx):mainDrum.cx;
   const cz=mainBox?(roofId==='flat_terrace'?mainBox.cz+mainBox.D/2-.12:mainBox.cz):mainDrum.cz;
   fn({x:cx,y:apexY,z:cz,ry:0,spanW:mainBox?mainBox.W*.7:3.0,col,H});
  }}

 {const fn=DMOD_DRAW[H.slots['R.porch']];
  if(fn&&F.kind!=='platform'){
   let px=0,py=F.plinth,pz=2.5;
   if(mainBox){const bw=mainBox.W/mainBox.bays;px=mainBox.cx-mainBox.W/2+bw*(S.doorBay+.5);py=mainBox.y;pz=mainBox.cz+mainBox.D/2;}
   else if(mainDrum){px=mainDrum.cx;py=mainDrum.y;pz=mainDrum.cz+mainDrum.r;}
   fn({x:px,y:py,z:pz,ry:0,col,H});}}

 {const sId=H.slots['sun.0'],fn=DMOD_DRAW[sId];
  if(fn){
   if(sId==='roof_terrace'&&mainBox&&roofId==='flat_terrace'){
    const topY=mainBox.y+mainBox.h+(F.storeys>1?(mainBox.h1||2.7):0);
    fn({x:mainBox.cx,y:topY+.04,z:mainBox.cz,ry:0,col,H});
   }else{
    fn({x:-H.lot.w*.24,y:0,z:H.lot.d/2-1.6,ry:0,col,H});
   }
  }}

 {const fn=DMOD_DRAW[H.slots['living.0']];
  if(fn)fn({x:H.lot.w*.24,y:0,z:H.lot.d/2-1.8,ry:0,spanW:3.6,col,H});}

 {const fn=DMOD_DRAW[H.slots['yard.0']];
  if(fn)fn({x:H.lot.w*.28,y:0,z:-H.lot.d/2+1.8,ry:0,col,H});}

 {const fn=DMOD_DRAW[H.slots['patch.0']];
  if(fn){
   if(mainBox)fn({x:mainBox.cx+mainBox.W/2,y:mainBox.y,z:mainBox.cz,ry:Math.PI/2,col,H});
   else if(mainDrum){const p=dnOnRing(mainDrum.cx,mainDrum.cz,mainDrum.r,Math.PI/2);fn({x:p[0],y:mainDrum.y,z:p[1],ry:Math.PI/2,col,H});}
  }}

 /* 4. Flush hollow box walls & planned interior structure */
 if(hollow){
  if(C.hollow.length)vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  C.hollow.length=0;
 }
}

let DMOD_FIT_SET=false;
function dmodBuild(wealth,G,o){o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 if(!DMOD_FIT_SET&&typeof KratorInteriors!=='undefined'&&KratorInteriors.sets&&VERN.interiors){
  DMOD_FIT_SET=true;
  DMOD.setFit(it=>KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'})
   .buildings.every(B=>{const R=B.report||{};return!(R.warnings||[]).length&&!(R.unreached||[]).length;}));
 }
 const seed=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(46101,wi,v):KRAND.hash(46101,wi,v));
 const region=o.region||(v===5?'shumar':v===6||v===7?'south':'core');
 const quarter=o.quarter!=null?o.quarter:(v<3?1:null);
 const H=o.house||DMOD.house({wealth,seed,id:o.id!=null?o.id:'dalab_mod_'+wealth+'#'+v,world:o.world,region,quarter});
 if(G&&G.userData)G.userData.xmod=H;
 if(VERN.cur&&VERN.interiors)VERN.cur.ixItem=H.interior;
 dmodDraw(H);
}
function buildDalabModPoor(G,o){reseed(46111+((o&&o.v)|0));dmodBuild('poor',G,o);}
function buildDalabModMiddle(G,o){reseed(46121+((o&&o.v)|0));dmodBuild('middle',G,o);}
function buildDalabModRich(G,o){reseed(46131+((o&&o.v)|0));dmodBuild('rich',G,o);}

if(typeof dDef==='function'){
 dDef({key:'dalab_mod_poor',name:'Modular Dalab house (poor)',tags:{type:'dwelling-single',wealth:'peasant',caste:'peasant'},w:13,d:14,h:8,nv:8,build:buildDalabModPoor});
 dDef({key:'dalab_mod_middle',name:'Modular Dalab house (middle)',tags:{type:'dwelling-single',wealth:'middle',caste:'trader'},w:16,d:18,h:11,nv:8,build:buildDalabModMiddle});
 dDef({key:'dalab_mod_rich',name:'Modular Dalab house (rich)',tags:{type:'dwelling-single',wealth:'noble',caste:'noble',lit:true},w:22,d:24,h:14,nv:8,build:buildDalabModRich});
}
if(typeof module!=='undefined')module.exports={dmodDraw,dmodBuild};
