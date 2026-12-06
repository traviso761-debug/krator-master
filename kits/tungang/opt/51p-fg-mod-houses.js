/* ================================================================= FELLGANGS: modular houses, drawer & defs (PLAN-MODULAR-HOUSES.md)
   [draw]. Opt-in fragment (kits/tungang/opt/) so dist/tungang.html stays byte-identical until a build opts in.
   fgmodDraw(H, C) draws a range house's hollow drystone walls, cross walls from frame.xwalls, loft floor & ladder from
   frame.loft, roof (including cold-hammered copper roofs in coppersmiths), and every slot through FGMOD_DRAW (51n).
   Wildcat pueblo frames delegate room layout to KPUEBLO.house({shape:'line'}). Attaches H.interior to C.rec.ix (for
   core/engine/91i-interiors.js when the ride-along line lands). */
(function(){
 'use strict';
 function fgmodDraw(H,C){const F=H.frame,S=H.style;
  if(C&&C.rec)C.rec.ix=H.interior;
  if(F.kind==='pueblo'){
   if(typeof KPUEBLO!=='undefined'&&KPUEBLO.house){
    const plan=KPUEBLO.house({id:H.id,shape:'line',along:F.cols,deep:1,maxStoreys:F.storeys,seed:H.seed});
    if(C&&C.rec)C.rec.pueblo=plan;}
   return;}
  const hw=F.w/2,hd=F.d/2,th=F.th,wh=F.wh,col=fgCol('stone',C);
  /* four hollow drystone outer walls */
  fgWall(-hw,-hd,hw,-hd,th,0,wh,C,col);
  fgWall(-hw,hd,hw,hd,th,0,wh,C,col);
  fgWall(-hw,-hd,-hw,hd,th,0,wh,C,col);
  fgWall(hw,-hd,hw,hd,th,0,wh,C,col);
  /* cross walls from frame.xwalls (one source with H.interior) */
  for(const xw of F.xwalls){
   fgWall(xw,-hd+th,xw,hd-th-1.1,.5,0,wh,C,col);
   fgWall(xw,hd-th-.2,xw,hd-th,.5,0,wh,C,col);}
  /* roof (turf or copper) */
  const roofMat=H.slots['R0.roof']==='copper'?'copper':'turf';
  box(roofMat,0,wh,0,F.w+.3,Math.max(.4,F.H-wh),F.d+.3,fgCol(roofMat,C));
  /* loft floor & ladder */
  if(F.loft){const lx=F.loft.end==='W'?-hw/2:hw/2,ly=Math.min(2.1,wh-.2);
   box('wood',lx,ly,-hd*.3,F.w*.35,.06,F.d*.45,fgCol('wood',C));}
  /* slots through FGMOD_DRAW */
  const ctx={S:{hw,hd,w:F.w,d:F.d,wh,th,x0:-hw+th,x1:hw-th,z0:-hd+th,z1:hd-th},C,H};
  for(const k in H.slots){const id=H.slots[k],fn=FGMOD_DRAW[id];if(!fn)continue;
   if(k==='F.door')fn(Object.assign({x:0,y:0,z:hd,ry:0},ctx));
   else if(k==='B.door')fn(Object.assign({x:0,y:0,z:-hd,ry:Math.PI},ctx));
   else if(k==='F.byreDoor')fn(Object.assign({x:F.byre==='W'?-hw*.6:hw*.6,y:0,z:hd,ry:0},ctx));
   else if(k.startsWith('F.win.')){const i=+k.split('.')[2];fn(Object.assign({x:-hw*.45+i*2.1,y:1.15,z:hd+.02,ry:0},ctx));}
   else if(k==='R0.top')fn(Object.assign({x:0,y:F.H,z:0,ry:0},ctx));
   else if(k.startsWith('A.')){const end=k.split('.')[1]==='W'?-1:1;fn(Object.assign({x:end*(hw+.6),y:0,z:0,end},ctx));}
   else if(k==='F.front')fn(Object.assign({x:0,y:2.0,z:hd+.5,ry:0},ctx));
   else if(k.startsWith('D.'))fn(Object.assign({x:hw*.35,y:1.1,z:hd+.04,ry:0},ctx));}}

 function regMod(standing,key,boxKey,seedBase){
  const B=FGMOD.BOXES[boxKey];
  defBuilding({key,name:'Modular Fellgang house ('+standing+')',seed:seedBase,cut:true,w:B.w,d:B.d,h:B.h,budget:FGMOD.CAP[standing],
   tags:{types:['dwelling-single'],wealth:standing,style:'drystone',role:'dwelling'},
   build(o){const C=fgCx(o),seed=o&&o.seed!=null?o.seed:KRAND.hash(seedBase,C.v|0,0);
    const H=FGMOD.house({wealth:standing,seed,place:o&&o.place,fall:o&&o.fall,box:boxKey,id:key+'#'+(C.v|0)});
    fgmodDraw(H,C);}});}
 if(typeof defBuilding==='function'){
  regMod('small','fg-mod-small','fg-hut',9161);
  regMod('common','fg-mod-common','fg-longhouse',9162);
  regMod('welloff','fg-mod-welloff','fg-headhouse',9163);
  regMod('hero','fg-mod-hero','fg-wc-block',9164);}
 if(typeof globalThis!=='undefined')globalThis.fgmodDraw=fgmodDraw;
})();
