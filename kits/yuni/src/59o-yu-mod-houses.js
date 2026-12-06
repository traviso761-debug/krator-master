/* ================================================================= YUNI: modular houses, the drawer & defs (PLAN-MODULAR-HOUSES.md)
   [draw]. ymodDraw(F, H) draws a YMOD record (59m) through Yuni's frame F: solid battered fr8/box bodies when interiors are off,
   or hollow cut walls (ymodShell) + interior partitions/floors/stairs (ymodIxStructure) when F.hollow is on. Sets F.ixItem =
   H.interior so any furnish glue (Locus's 66-locus-furnish.js or Yuni's sheet) plans and furnishes the record's own rooms.
   Defs: yu_mod_poor, yu_mod_middle, yu_mod_rich (family 'mod', variants: 24, seeded via KRAND — never F.rnd()). */
(function(){
 'use strict';
 const WALL_FAM=w=>w==='adobe'||w==='adobeRed'?'adobe':'plaster';
 function ymodCols(H){const S=H.style,P=typeof PAL!=='undefined'?PAL:{};
  const pick=(a,i)=>Array.isArray(a)&&a.length?a[Math.abs(i)%a.length]:0xc89a62;
  const s=H.seed;
  const wall=S.wall==='white'?pick(P.whitewash,s):S.wall==='blue'?pick(P.bluewashL,s):S.wall==='indigo'?pick(P.bluewashD,s):S.wall==='adobeRed'?pick(P.adobeRed,s):pick(P.adobe,s);
  return{wall,wallFam:WALL_FAM(S.wall),trim:S.wall==='white'?pick(P.adobe,s):pick(P.whitewash,s),
   base:pick(P.paintBlack,1),plank:pick(P.plank||P.timber,s),tim:pick(P.timber,s),
   cloth:pick(P.cloth||P.paintRed,s),thatch:pick(P.dryGrass||P.soil,s),
   mosaic:pick(P.mosaicBlue,s),relief:pick(P.paintYellow,s)};}

 /* hollow storey shell: four walls of thickness t split around YMOD.openings cuts (zero dark voids) */
 function ymodShell(F,st,cuts,t,col,fam){
  const hw=st.w/2,hd=st.d/2,y0=st.y,h=st.h;
  const wallFace=(face,len,offX,offZ,ry)=>{
   const ops=cuts.filter(o=>o.face===face).sort((a,b)=>a.u-b.u);
   let u=-len/2;
   const seg=(u0,u1,ya,yb)=>{const w=u1-u0,hh=yb-ya;if(w<.06||hh<.06)return;
    const um=(u0+u1)/2;
    const x=face==='F'||face==='B'?st.cx+um:st.cx+offX,z=face==='F'||face==='B'?st.cz+offZ:st.cz+um;
    F.box(x,y0+ya,z,face==='F'||face==='B'?w:t,hh,face==='F'||face==='B'?t:w,0,col,fam);};
   for(const o of ops){const a=Math.max(-len/2,o.u-o.w/2),b=Math.min(len/2,o.u+o.w/2);
    seg(u,a,0,h);seg(a,b,0,o.y0);seg(a,b,o.y1,h);u=Math.max(u,b);}
   seg(u,len/2,0,h);};
  wallFace('F',st.w,0,hd-t/2,0);wallFace('B',st.w,0,-hd+t/2,Math.PI);
  wallFace('E',st.d,hw-t/2,0,Math.PI/2);wallFace('W',st.d,-hw+t/2,0,-Math.PI/2);}

 /* roofline & parapet (0.9 m on walked roofs) */
 function ymodRoof(F,H,T,col){const id=H.slots['F.roof'],tw=T.w*T.k,td=T.d*T.k,y=T.y+T.h,ph=.9;
  F.box(T.cx,y-.05,T.cz,tw-.1,.25,td-.1,0,typeof PAL!=='undefined'&&PAL.lane?PAL.lane[1]:0xb89a6e,'adobe');
  /* four parapet walls */
  F.box(T.cx,y,T.cz+td/2-.15,tw,ph,.28,0,col.wall,col.wallFam);
  F.box(T.cx,y,T.cz-td/2+.15,tw,ph,.28,0,col.wall,col.wallFam);
  F.box(T.cx+tw/2-.15,y,T.cz,.28,ph,td-.56,0,col.wall,col.wallFam);
  F.box(T.cx-tw/2+.15,y,T.cz,.28,ph,td-.56,0,col.wall,col.wallFam);
  if(id==='pinnacles'||id==='horns'){const xs=[-tw/2+.2,0,tw/2-.2];
   for(const sx of xs)for(const sz of[-td/2+.2,td/2-.2])F.cone(T.cx+sx,y+ph,T.cz+sz,.22,id==='horns'?.95:.75,0,col.wall,col.wallFam);}
  else if(id==='wavy'){const n=Math.max(3,Math.round(tw/1.6));
   for(let i=0;i<n;i++)F.cone(T.cx-tw/2+tw*(i+.5)/n,y+ph,T.cz+td/2-.15,.35,.4,0,col.mosaic,'mosaic');}
  else if(id==='tileCrown'){F.box(T.cx,y+ph-.25,T.cz+td/2+.02,tw+.04,.28,.08,0,col.mosaic,'mosaic');}
  return{cx:T.cx,cz:T.cz,w:tw,d:td,y:y+.2,top:y+ph};}

 /* roof tops */
 function ymodTops(F,H,R,col){const tops=Object.keys(H.slots).filter(k=>k.startsWith('top.')).sort();
  for(const slot of tops){const id=H.slots[slot];
   if(id==='kiosk'&&H.interior&&H.interior.kiosk){const k=H.interior.kiosk;
    F.box(k.cx,R.y,k.cz,k.w,k.h,k.d,0,col.wall,col.wallFam);
    F.door(k.door[0],k.door[1],Math.sin(k.ry),Math.cos(k.ry),.85,1.9,col.plank,R.y,{noReveal:!!F.hollow});}
   else if(id==='ladder'){F.box(R.cx-R.w/2+.3,H.frame.plinth,R.cz-R.d/2-.15,.5,R.top-H.frame.plinth,.12,0,col.tim,'timber');}
   else if(id==='jars'){for(let i=0;i<3;i++)F.cone(R.cx-R.w/3+i*.55,R.y,R.cz+R.d/2-.7,.18,.48,0,col.trim,'adobe');}
   else if(id==='pergola'){const pw=Math.min(3.2,R.w*.5),pd=Math.min(2.4,R.d*.4);
    F.box(R.cx,R.y+2.1,R.cz+R.d*.15,pw,.08,pd,0,col.thatch,'thatch');
    for(const sx of[-pw/2+.1,pw/2-.1])for(const sz of[-pd/2+.1,pd/2-.1])F.box(R.cx+sx,R.y,R.cz+R.d*.15+sz,.09,2.1,.09,0,col.tim,'timber');}
   else if(id==='cupola'){F.fr5(R.cx,R.y,R.cz,1.6,1.6,1.6,0,col.mosaic,'mosaic');F.cone(R.cx,R.y+1.6,R.cz,.65,1.2,0,col.mosaic,'mosaic');}
   else if(id==='pavilion'){const pw=Math.min(3.6,R.w*.5),pd=Math.min(3.0,R.d*.45);
    F.box(R.cx,R.y+2.3,R.cz,pw,.14,pd,0,col.mosaic,'mosaic');
    for(const sx of[-pw/2+.15,pw/2-.15])for(const sz of[-pd/2+.15,pd/2-.15])F.box(R.cx+sx,R.y,R.cz+sz,.14,2.3,.14,0,col.wall,col.wallFam);}}}

 function slotCtx(H,ST,slot,col,hollow){const F=H.frame,m=slot.split('.'),face=m[0],s=+m[1],b=+m[2],st=ST[s];if(!st)return null;
  const sill=s?.85:.95,f=1-(1-st.k)*(sill+.5)/st.h;
  if(face==='F'){const wt=st.w*f,bw=wt/F.bays,u=-wt/2+bw*(b+.5);
   return{x:st.cx+u,z:st.cz+st.d*f/2,nx:0,nz:1,tx:1,tz:0,ry:0,y:st.y,h:st.h,bw,s,sill,col,H,slot,hollow};}
  const fc=F.faces.find(q=>q.id===face);if(!fc)return null;const sd=fc.side,dt=st.d*f,bw=dt/fc.bays,v=-dt/2+bw*(b+.5);
  return{x:st.cx+sd*st.w*f/2,z:st.cz+v,nx:sd,nz:0,tx:0,tz:-sd,ry:sd*Math.PI/2,y:st.y,h:st.h,bw,s,sill,col,H,slot,hollow};}

 function ymodDraw(F,H){const col=ymodCols(H),FR=H.frame,ST=YMOD.storeysOf(FR),hollow=!!F.hollow;
  const ops=hollow?YMOD.openings(H):[];
  /* plinth & tarred base band */
  if(FR.plinth>.05)F.box(FR.cx,0,FR.cz,FR.W+.1,FR.plinth,FR.D+.1,0,col.base,col.wallFam);
  for(let i=0;i<ST.length;i++){const st=ST[i];
   if(hollow)ymodShell(F,st,ops.filter(o=>o.storey===i),.38,col.wall,col.wallFam);
   else F.fr8(st.cx,st.y,st.cz,st.w,st.h,st.d,0,col.wall,col.wallFam);}
  /* dress frieze & torons */
  const top=ST[ST.length-1];
  if(H.style.dress==='relief'||H.style.dress==='paint'){
   F.box(top.cx,top.y+top.h-.45,top.cz+top.d*top.k/2+.02,top.w*top.k-.4,.32,.08,0,col.relief,H.style.dress==='relief'?'relief':'paintcol');}
  if(H.style.toron==='yes'&&F.toron){for(let t=0;t<Math.min(5,FR.bays+1);t++){const tx=top.cx-top.w*.35+t*(top.w*.7/Math.max(1,FR.bays));F.toron(tx,top.y+top.h-.6,top.cz+top.d*top.k/2,0,1,.65);}}
  /* corner tower (rich tower frame) */
  if(FR.tower){const tw=FR.tower,tx=FR.cx+tw.side*(FR.W/2-tw.r*.4),tz=FR.cz-FR.D/2+tw.r*.4;
   F.fr5(tx,FR.plinth,tz,tw.r*1.8,tw.h,tw.r*1.8,0,col.wall,col.wallFam);}
  const R=ymodRoof(F,H,top,col);
  for(const slot of Object.keys(H.slots)){const id=H.slots[slot];
   if(slot==='F.roof'||slot.startsWith('top.'))continue;
   const fn=YMOD_DRAW[id];if(!fn)continue;
   const c=slot.indexOf('.awn.')>0?slotCtx(H,ST,'F.0.'+slot.split('.')[2],col,hollow):slotCtx(H,ST,slot,col,hollow);
   if(!c)continue;if(id==='loggia')c.spanW=2*c.bw-.5;fn(F,c);}
  ymodTops(F,H,R,col);
  F.ixItem=H.interior;}

 function regDef(wealth,w,d,h,seedBase){
  ASSET({key:'yu_mod_'+wealth,name:'Modular Yuni house ('+wealth+')',family:'mod',types:['dwelling-single'],districts:[],wealth:wealth==='poor'?[0,.35]:wealth==='rich'?[.65,1]:[.3,.7],w,d,h,variants:6,
   build:function(F){const v=F.variant|0,seed=KMODHOUSE.seedFor(seedBase,v,0);
    const H=YMOD.house({wealth,seed,id:'yu_mod_'+wealth+'#'+v});
    ymodDraw(F,H);}});}
 if(typeof ASSET==='function'){regDef('poor',11,11,9,590101);regDef('middle',14,14,13,590201);regDef('rich',20,20,16,590301);}
 if(typeof globalThis!=='undefined')globalThis.ymodDraw=ymodDraw;
})();
