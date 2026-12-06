// prefix: fg
/* ================================================================= FELLGANGS: modular houses, drawer & defs (PLAN-MODULAR-HOUSES.md)
   [draw]. fgmodDraw(H, C) draws a range house's hollow drystone walls, cross walls from frame.xwalls, loft floor & ladder from
   frame.loft, roof (including cold-hammered copper roofs in coppersmiths), and every slot through FGMOD_DRAW (51n).
   Wildcat hero pueblo frames delegate room layout & drawing to KPUEBLO.house / fgWcBuild. Attaches H.interior to C.rec.ix. */
(function(){
 'use strict';
 function fgmodDraw(H,C,o){const F=H.frame,S=H.style;
  if(C&&C.rec)C.rec.ix=H.interior;
  if(F.kind==='pueblo'){
   if(typeof fgWcBuild==='function'&&typeof fgWcPlan==='function'){
    const bseed=typeof KMODHOUSE!=='undefined'&&KMODHOUSE.batchSeed?KMODHOUSE.batchSeed():0;
    const v=(C&&C.v)|0,spec={id:'fgmodhero'+v+'_'+bseed,world:((14650+v)^bseed)>>>0,shape:'line',segs:v%2?5:6,rows:3,maxStoreys:3,ragged:.15,hero:true,yard:5};
    const P=fgWcPlan(spec);if(C&&C.rec)C.rec.pueblo=P;fgWcBuild(P,C,o);
   }else if(typeof KPUEBLO!=='undefined'&&KPUEBLO.house){
    const plan=KPUEBLO.house({id:H.id,shape:'line',along:F.cols,deep:1,maxStoreys:F.storeys,seed:H.seed});
    if(C&&C.rec)C.rec.pueblo=plan;}
   return;}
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
  const H=FGMOD.house({wealth:standing,seed,place:o&&o.place,fall:o&&o.fall,box:boxKey,id:key+'#'+v});
  fgmodDraw(H,C,o);}

 if(typeof defBuilding==='function'){
  const BS=FGMOD.BOXES['fg-hut'],BC=FGMOD.BOXES['fg-longhouse'],BW=FGMOD.BOXES['fg-headhouse'];
  const BH=typeof FG_WC_BB!=='undefined'?FG_WC_BB:FGMOD.BOXES['fg-wc-block'];
  if(typeof TG!=='undefined'&&TG.fg&&TG.fg.BOX){
   TG.fg.BOX['fg-mod-small']={w:BS.w,d:BS.d,h:BS.h};
   TG.fg.BOX['fg-mod-common']={w:BC.w,d:BC.d,h:BC.h};
   TG.fg.BOX['fg-mod-welloff']={w:BW.w,d:BW.d,h:BW.h};
   TG.fg.BOX['fg-mod-hero']={w:BH.w,d:BH.d,h:BH.h};}
  defBuilding({key:'fg-mod-small',name:'Modular Fellgang house (small)',seed:9171,cut:true,w:BS.w,d:BS.d,h:BS.h,budget:FGMOD.CAP.small,
   tags:{types:['dwelling-single'],wealth:'poor',style:'drystone',role:'dwelling'},
   build(o){buildMod('small','fg-mod-small','fg-hut',9171,o);}});
  defBuilding({key:'fg-mod-common',name:'Modular Fellgang house (common)',seed:9172,cut:true,w:BC.w,d:BC.d,h:BC.h,budget:FGMOD.CAP.common,
   tags:{types:['dwelling-single'],wealth:'middle',style:'drystone',role:'dwelling'},
   build(o){buildMod('common','fg-mod-common','fg-longhouse',9172,o);}});
  defBuilding({key:'fg-mod-welloff',name:'Modular Fellgang house (welloff)',seed:9173,cut:true,w:BW.w,d:BW.d,h:BW.h,budget:FGMOD.CAP.welloff,
   tags:{types:['dwelling-single'],wealth:'rich',style:'drystone',role:'dwelling'},
   build(o){buildMod('welloff','fg-mod-welloff','fg-headhouse',9173,o);}});
  defBuilding({key:'fg-mod-hero',name:'Modular Wildcat hero block',seed:9174,cut:false,w:BH.w,d:BH.d,h:BH.h,budget:40000,
   tags:{types:['dwelling-multi'],wealth:'rich',style:'salvage',role:'dwelling'},
   build(o){buildMod('hero','fg-mod-hero','fg-wc-block',9174,o);}});}
 if(typeof globalThis!=='undefined')globalThis.fgmodDraw=fgmodDraw;
})();
