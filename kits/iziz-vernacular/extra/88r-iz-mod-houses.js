/* ================================================================= IZIZ VERNACULAR: modular houses, drawer & defs (88r)
   [draw]. izmodDraw(H) turns an IZMOD record (88p) and its parts (88q) into a 3D Iziz Vernacular dwelling with optional
   hollow furnished rooms (69e vnBody + vnIxStructure, keyed 'vern_mod_<wealth>@<seed>') and cross-kit donor accents
   (88g izGraftDraw). Registers VERN.def keys vern_mod_poor, vern_mod_middle, vern_mod_rich (nv: 8, seeds 8651..8689). */

const IZMOD_FIT=(function(){
 let wired=false;
 return function(){
  if(wired||typeof IZMOD==='undefined'||typeof KratorInteriors==='undefined')return;
  wired=true;
  const S=KratorInteriors.sets;
  IZMOD.setFit(function(it){
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'});
   return inst.buildings.every(function(B){
    const rep=B.report||{};
    return!(rep.warnings&&rep.warnings.length)&&!(rep.unreached&&rep.unreached.length)&&!(rep.dropped&&rep.dropped.length);
   });
  });
 };
})();

function izmodColors(H){
 const S=H.style,w=H.wealth;
 const woodPool=w==='poor'?VPAL.woodPoor:w==='rich'?VPAL.woodRich:VPAL.woodMid;
 const wood=vC(vPick(woodPool));
 const sand=vC(vPick(VPAL.sand)),adobe=vC(vPick(VPAL.adobe));
 const stone=vC(vPick(VPAL.stone)),stoneDark=vC(vPick(VPAL.stoneDark));
 const thatch=vC(vPick(VPAL.thatch));
 const shingle=vC(vPick([0x8a6a4a,0x7a5a3e,0x9a7a56,0x6e4e36]));
 const trimHex=S.palette==='harbour_teal'?vPick([0x2f8f8a,0xe07a2a,0xd8893c]):vPick(VPAL.trim);
 const trim=w==='poor'?wood:vC(trimHex);
 const awning=vC(S.palette==='harbour_teal'?0x2f8f8a:vPick(VPAL.awning));
 let wall=sand,upWall=sand.clone().multiplyScalar(1.04);
 if(S.wall==='board'||S.wall==='sawn_timber'){wall=wood.clone().multiplyScalar(.94);upWall=wood;}
 else if(S.wall==='adobe_plaster'){wall=adobe;upWall=sand;}
 else if(S.wall==='ashlar_hardwood'){wall=stone;upWall=wood;}
 else if(S.wall==='ashlar_stone'){wall=stone;upWall=stone.clone().multiplyScalar(1.03);}
 return{
  wood,wall,upWall, wall2:adobe, stone,stoneDark,thatch,shingle,trim,awning,
  leaf:vC(w==='poor'?0x726252:w==='rich'?0x4a2e1c:0x6a462c),
  copper:vC(0xffffff)
 };
}

function izmodWallItem(H,storey){
 const w=H.style.wall;
 if(w==='corrugate')return'vCorr';
 if(w==='board'||w==='panel'||w==='sawn_timber')return'vWood';
 if(w==='ashlar_stone')return'vStone';
 if(w==='ashlar_hardwood')return storey===0?'vStone':'vWood';
 return'vPlaster';
}

function izmodPanelSkin(F,y0,h,cuts){
 const faces=[
  [F.cx,F.cz+F.D/2,F.W,0],
  [F.cx,F.cz-F.D/2,F.W,Math.PI],
  [F.cx+F.W/2,F.cz,F.D,Math.PI/2],
  [F.cx-F.W/2,F.cz,F.D,-Math.PI/2]
 ];
 for(let fi=0;fi<4;fi++){
  const fc=faces[fi],L=fc[2],ry=fc[3],n=Math.max(2,Math.round(L/2.1));
  for(let i=0;i<n;i++){
   const lx=-L/2+L*(i+.5)/n,pw=L/n-.26,p=loc(fc[0],fc[1],lx,.055,ry);
   const it=rng()<.58?'vPanelB':'vRustB',q=vQ(ry,0,rr(-.025,.025)),vy0=y0+.12,vy1=y0+h-.12;
   const ov=cuts.filter(c=>c[0]===fi&&Math.abs(c[1]-lx)<pw/2+c[3]/2+.08);
   if(!ov.length){kput(it,[p[0],y0+h/2,p[1]],q,[pw,h-.24,.05],null);continue;}
   const ct=ov[0],a=Math.max(lx-pw/2,ct[1]-ct[3]/2-.08),e=Math.min(lx+pw/2,ct[1]+ct[3]/2+.08);
   const putSeg=(u0,u1,b0,b1)=>{
    if(u1-u0<.04||b1-b0<.04)return;
    const r=loc(fc[0],fc[1],(u0+u1)/2,.055,ry);
    kput(it,[r[0],(b0+b1)/2,r[1]],q,[u1-u0,b1-b0,.05],null);
   };
   putSeg(lx-pw/2,a,vy0,vy1);putSeg(e,lx+pw/2,vy0,vy1);
   putSeg(a,e,vy0,Math.max(vy0,ct[2]-.06));putSeg(a,e,Math.min(vy1,ct[2]+ct[4]+.08),vy1);
  }
 }
}

function izmodSlotCtx(H,slot,y1,col,gctx){
 const F=H.frame,p=slot.split('.'),face=p[0],s=+p[1],b=+p[2];
 const wallT=H.wealth==='poor'?.15:H.wealth==='rich'?.35:.28;
 if(face==='F'){
  if(s===1&&F.upper){
   const U=F.upper,bw=U.W/U.bays,ux=U.cx-U.W/2+bw*(b+.5);
   return{x:ux,y:y1,z:U.cz+U.D/2,ry:0,bw,h:F.hs[1],s:1,b,sill:.82,face:'F',
    frameIt:'vWood',step:false,col,H,gctx,wallT:.25};
  }
  const y=s===0?F.plinth:y1,h=F.hs[s],bw=F.W/F.bays;
  let x=F.cx-F.W/2+bw*(b+.5),dw=null;
  const id=H.slots[slot];
  if(s===0&&IZMOD.PARTS[id]&&IZMOD.PARTS[id].slot==='door'&&H.interior&&H.interior.bodies[0]){
   const ds=H.interior.bodies[0].doors;
   if(F.kind==='setback_duplex'&&ds.length>=2){
    const di=b===0?0:1;x=ds[di].at[0];dw=ds[di].w;
   }else if(ds[0]){
    x=ds[0].at[0];dw=ds[0].w;
   }
  }
  const step=s===0&&F.plinthKind!=='stilts'&&F.plinthKind!=='low_stilts'&&H.slots['F.awn.'+H.style.doorBay]!=='awn_veranda';
  const frameIt=H.wealth==='rich'&&s===0?'vStone':'vWood';
  return{x,y,z:F.cz+F.D/2,ry:0,bw,h,s,b,sill:s===0?.95:.85,face:'F',frameIt,step,dw,col,H,gctx,wallT};
 }
 if(face==='L'&&F.wing){
  const Wg=F.wing;
  return{x:Wg.cx,y:F.plinth,z:Wg.cz+Wg.D/2,ry:0,bw:Wg.W,h:Wg.h,s:0,b:0,sill:.9,face:'L',
   frameIt:'vWood',step:true,col,H,gctx,wallT:.24};
 }
 const fc=F.faces.find(q=>q.id===face);
 if(!fc)return null;
 const y=s===0?F.plinth:y1,h=F.hs[s],bw=F.D/fc.bays,lz=-F.D/2+bw*(b+.5);
 const frameIt=H.wealth==='rich'&&s===0?'vStone':'vWood';
 return{x:F.cx+fc.side*(F.W/2),y,z:F.cz+lz,ry:fc.side*(Math.PI/2),bw,h,s,b,sill:s===0?1.0:.9,
  face,frameIt,step:false,col,H,gctx,wallT};
}

function izmodDraw(H){
 reseed(8651+((H.seed>>>0)%9));
 const F=H.frame,S=H.style,col=izmodColors(H);
 const wallT=H.wealth==='poor'?.15:H.wealth==='rich'?.35:.28;
 const hTot=F.plinth+F.hs.reduce((a,b)=>a+b,0)+3.8;
 const rSpan=F.court?Math.max(F.court.W,F.court.D)*.52:Math.max(F.W+(F.wing?F.wing.W:0),F.D)*.62+1.2;
 vnReg('Modular vernacular house ('+H.wealth+', '+F.kind+')',0,0,rSpan,hTot,{
  wealth:H.wealth,lit:!!S.lit,type:H.interior?H.interior.types:['single-family dwelling']
 });

 /* 1. Plinth / foundation */
 if(F.plinthKind==='stilts'){
  vnStilts(F.cx,0,F.cz,F.W-.6,F.D-.6,F.plinth,0,col.wood,.17);
  vB('vWood',F.cx,F.plinth-.2,F.cz,F.W+.24,.2,F.D+.24,0,col.wood);
  /* front entry deck & timber stair/ladder */
  const dx=H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]?H.interior.bodies[0].doors[0].at[0]:F.cx;
  const dz=F.cz+F.D/2+.78;
  vB('vWood',dx,F.plinth-.2,dz,2.5,.2,1.56,0,col.wood);
  for(const sx of[-1,1])vPst('vPostB',dx+sx*1.1,-.2,dz+.62,.13,F.plinth,col.wood);
  const steps=Math.max(4,Math.round(F.plinth/.24));
  vnStairs(dx,0,dz+.78+steps*.16,0,1.05,F.plinth,steps,'vWood',col.wood);
 }else if(F.plinthKind==='low_stilts'){
  vnStilts(F.cx,0,F.cz,F.W-.5,F.D-.5,F.plinth,0,col.wood,.15);
  vB('vWood',F.cx,F.plinth-.18,F.cz,F.W+.2,.18,F.D+.2,0,col.wood);
  if(!Object.keys(H.slots).some(k=>H.slots[k]==='awn_veranda')){
   const dx=H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]?H.interior.bodies[0].doors[0].at[0]:F.cx;
   const steps=Math.max(3,Math.round(F.plinth/.2));
   vB('vWood',dx,0,F.cz+F.D/2+.48,1.8,F.plinth,.96,0,col.wood);
   vnStairs(dx,0,F.cz+F.D/2+.96+steps*.16,0,1.15,F.plinth,steps,'vWood',col.wood);
  }
 }else if(F.plinthKind==='rubble'){
  vnPaving(F.cx,.04,F.cz,F.W+1.8,F.D+1.8,0,vC(0x8a7a6a),12);
  vB('vStone',F.cx,0,F.cz,F.W+.55,F.plinth,F.D+.55,0,vC(0x9a8a78));
 }else if(F.plinthKind==='battered_stone'){
  kput('vBatterS',[F.cx,0,F.cz],null,[F.W+1.3,F.plinth,F.D+1.3],col.stoneDark);
  vB('vStone',F.cx,F.plinth-.14,F.cz,F.W+.45,.16,F.D+.45,0,col.stone);
  /* battered ashlar corner piers framing ground storey */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   kput('vBatterS',[F.cx+sx*(F.W/2-.22),F.plinth,F.cz+sz*(F.D/2-.22)],null,[.95,F.hs[0],.95],col.stoneDark);
  }
 }else{
  vB('vStone',F.cx,-.08,F.cz,F.W+.48,F.plinth+.08,F.D+.48,0,col.stoneDark);
 }

 /* 2. Ground storey body + timber framing */
 const gIt=izmodWallItem(H,0);
 vnBody(gIt,F.cx,F.plinth,F.cz,F.W,F.hs[0],F.D,0,gIt==='vCorr'?null:col.wall,{t:wallT});
 if(F.kind==='corr_shack'||F.kind==='panel_frame'||S.wall==='sawn_timber'){
  vnFrame(F.cx,F.plinth,F.cz,F.W+.04,F.hs[0],F.D+.04,0,col.wood,.13);
 }else if(H.wealth==='middle'){
  for(const sx of[-1,1])for(const sz of[-1,1]){
   vPst('vPost',F.cx+sx*(F.W/2-.02),F.plinth,F.cz+sz*(F.D/2-.02),.16,F.hs[0]+(F.upper?.65:F.hs[1]+.32),col.wood);
  }
 }

 if(F.kind==='panel_frame'){
  const dx=H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]?H.interior.bodies[0].doors[0].at[0]-F.cx:0;
  const cuts=[[0,dx,F.plinth,1.0,1.95]];
  for(let b=0;b<F.bays;b++){
   if(b===S.doorBay)continue;
   cuts.push([0,-F.W/2+(F.W/F.bays)*(b+.5),F.plinth+.95,1.05,.82]);
  }
  cuts.push([2,0,F.plinth+1.0,1.05,.82]);cuts.push([3,0,F.plinth+1.0,1.05,.82]);
  izmodPanelSkin(F,F.plinth,F.hs[0],cuts);
 }

 /* 3. Upper storey / setback duplex / L-wing + roofs */
 const gctx={door:null,wins:[],roof:null,yard:null};
 let y1=F.plinth+F.hs[0];

 if(F.storeys===2){
  if(F.kind==='setback_duplex'&&F.upper){
   const U=F.upper,t1=vnCornice('vWood',F.cx,F.plinth+F.hs[0],F.cz,F.W,F.D,0,col.wood,2,false);
   vB('vWood',F.cx,t1,F.cz,F.W+.28,.20,F.D+.28,0,col.wood);
   y1=t1+.20;
   vnBody(izmodWallItem(H,1),U.cx,y1,U.cz,U.W,F.hs[1],U.D,0,col.wall2,{t:.25});
   const topU=izmodDrawCornice(H,U.cx,y1+F.hs[1],U.cz,U.W,U.D,col,false,.25);
   izmodDrawRoof(H,U.cx,topU,U.cz,U.W,U.D,col,gctx);
   /* roof terrace balustrade, upper door & outside +x stair */
   const zf=F.cz+F.D/2-.12;
   for(let i=0;i<=6;i++)vPst('vPost',F.cx-F.W/2+.28+(F.W-.56)*i/6,y1,zf,.065,.96,col.wood);
   vB('vWood',F.cx,y1+.92,zf,F.W-.36,.09,.09,0,col.trim);
   vnDoor(U.cx,y1,U.cz+U.D/2,0,1.0,2.05,'vWood',col.trim,col.leaf,false);
   const steps=Math.max(8,Math.round((y1-F.plinth)/.28)),run=steps*.32;
   vnStairs(F.cx+F.W/2+.68,F.plinth,F.cz+F.D/2-run/2-.35,0,1.05,t1-F.plinth,steps,'vWood',col.wood);
   vB('vWood',F.cx+F.W/2+.68,t1-.04,F.cz-F.D/2+1.05,1.18,.14,2.1,0,col.wood);
  }else{
   y1=izmodDrawCornice(H,F.cx,F.plinth+F.hs[0],F.cz,F.W,F.D,col,true,wallT);
   const uIt=izmodWallItem(H,1);
   vnBody(uIt,F.cx,y1,F.cz,F.W,F.hs[1],F.D,0,col.upWall,{t:wallT});
   if(H.wealth==='rich'){
    for(const sx of[-1,1])for(const sz of[-1,1]){
     vPst('vPost',F.cx+sx*(F.W/2-.03),y1,F.cz+sz*(F.D/2-.03),.19,F.hs[1],col.wood.clone().multiplyScalar(.82));
    }
   }
   const topY=izmodDrawCornice(H,F.cx,y1+F.hs[1],F.cz,F.W,F.D,col,false,wallT);
   izmodDrawRoof(H,F.cx,topY,F.cz,F.W,F.D,col,gctx);
  }
 }else{
  const topY=izmodDrawCornice(H,F.cx,F.plinth+F.hs[0],F.cz,F.W,F.D,col,false,wallT);
  izmodDrawRoof(H,F.cx,topY,F.cz,F.W,F.D,col,gctx);
 }

 if(F.wing){
  const Wg=F.wing;
  vB('vStone',Wg.cx,-.08,Wg.cz,Wg.W+.42,F.plinth+.08,Wg.D+.42,0,col.stoneDark);
  vnBody(gIt,Wg.cx,F.plinth,Wg.cz,Wg.W,Wg.h,Wg.D,0,col.wall2,{t:.24});
  let drewWingSkel=false;
  if(typeof KROOF!=='undefined'&&typeof KROOF_DRAW!=='undefined'&&KROOF&&KROOF_DRAW&&KROOF_DRAW.drawKit&&typeof MAT!=='undefined'&&MAT){
   const rfId=H.slots['F.roof'];
   const isCorr=rfId==='roof_corr_gable'||rfId==='roof_corr_hip'||rfId==='roof_corr_shed';
   const isThatch=rfId==='roof_thatch_hip'||rfId==='roof_thatch_gable';
   const isCu=rfId==='roof_copper_hip'||rfId==='roof_copper_dome';
   const rMat=isCorr?(MAT.corrugate||MAT.shingle):isThatch?(MAT.thatch||MAT.shingle):isCu?(MAT.verdigris||MAT.shingle):MAT.shingle;
   const rCol=isCorr||isCu?null:(isThatch?col.thatch:col.shingle);
   const wx0=Wg.cx-Wg.W*.5,wx1=Wg.cx+Wg.W*.5,wz0=Wg.cz-Wg.D*.5,wz1=Wg.cz+Wg.D*.5;
   const wPoly=[[wx0,wz0],[wx1,wz0],[wx1,wz1],[wx0,wz1]];
   /* Edge 1 (wx1,wz0)->(wx1,wz1) abuts the 2-storey main wall: weight 25 keeps it flush against the house wall */
   const wSol=rMat?KROOF.straightSkeleton(wPoly,KROOF.gableWeights(4,[1]),{eaveY:F.plinth+Wg.h,pitch:.58,overhang:.48,fasciaH:.14}):null;
   if(wSol&&wSol.faces&&wSol.faces.length){
    KROOF_DRAW.drawKit(THREE,wSol,{roof:rMat,soffit:MAT.wood||rMat,ridge:rMat},{
     tileM:1.5,ridgeR:.075,roofCol:rCol,soffitCol:col.wood,ridgeCol:rCol
    });
    drewWingSkel=true;
   }
  }
  if(!drewWingSkel){
   vnShedRoof(Wg.cx,F.plinth+Wg.h,Wg.cz,Wg.W,Wg.D,.85,0,'vShingleB',col.shingle,.55,.14);
  }
 }

 /* 4. Facade openings, awnings, yard dress & emblems */
 for(const slot of Object.keys(H.slots).sort()){
  if(slot==='F.roof'||slot==='F.cornice')continue;
  const id=H.slots[slot],fn=IZMOD_DRAW[id];
  if(!fn)continue;
  if(slot.indexOf('yard.')===0||slot.indexOf('emblem.')===0){
   fn({H,col,gctx,slot});continue;
  }
  if(slot.indexOf('F.awn.')===0){
   const b=+slot.split('.')[2],dc=izmodSlotCtx(H,'F.0.'+b,y1,col,gctx);
   if(dc){dc.slot=slot;fn(dc);}
   continue;
  }
  const c=izmodSlotCtx(H,slot,y1,col,gctx);
  if(c)fn(c);
 }

 /* rear ground window so rooms at back get daylight */
 vnWin(F.cx,F.plinth+1.15,F.cz-F.D/2,Math.PI,1.05,H.wealth==='poor'?.75:1.18,
  H.wealth==='poor'?'shut':'glass',H.wealth==='rich'?'vStone':'vWood',col.trim);

 /* 5. Cross-kit donor accents (88g) */
 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 /* 6. Hollow walls & planned room structure (69e) */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior&&typeof KratorInteriors!=='undefined'){
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  C.hollow.length=0;
 }
}

function izmodBuild(wealth,G,o){
 IZMOD_FIT();
 o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(8651,wi,v);
 const id=o.id!=null?String(o.id):'vern_mod_'+wealth+'#'+v;
 const H=o.house||IZMOD.house({wealth,seed,id,world:o.world,detailMix:o.detailMix});
 G.userData.xmod=H;
 izmodDraw(H);
}

function buildVernModPoor(G,o){reseed(8661+(o.v|0));izmodBuild('poor',G,o);}
function buildVernModMiddle(G,o){reseed(8671+(o.v|0));izmodBuild('middle',G,o);}
function buildVernModRich(G,o){reseed(8681+(o.v|0));izmodBuild('rich',G,o);}

VERN.def({key:'vern_mod_poor',name:'Modular house (poor)',family:'Modular dwellings — poor',
 tags:{wealth:'poor',lit:false,type:['single-family dwelling']},w:12,d:13,h:8,nv:8,build:buildVernModPoor});
VERN.def({key:'vern_mod_middle',name:'Modular house (middle)',family:'Modular dwellings — middle',
 tags:{wealth:'middle',lit:false,type:['single-family dwelling']},w:16,d:17,h:11,nv:8,build:buildVernModMiddle});
VERN.def({key:'vern_mod_rich',name:'Modular house (rich)',family:'Modular dwellings — rich',
 tags:{wealth:'rich',lit:true,type:['single-family dwelling']},w:26,d:24,h:16,nv:8,build:buildVernModRich});
