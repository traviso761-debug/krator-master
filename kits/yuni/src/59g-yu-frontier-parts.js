/* ================================================================= YUNI FRONTIER: the parts (kits/yuni/PLAN-FRONTIER.md section 5)
   [draw]. YFMOD_DRAW.<kind>[part](F, c) draws one part of a YFMOD record (59f) through the Yuni frame F, colours from PAL
   only, never F.rnd() or F.pick() (a variation is a KMODHOUSE.u draw on the house's seed). Kinds: open (doors and
   windows, c from YFMOD.openings), top (roof dress, c the cell and its roof), ann (annexes, c from YFMOD.annexes), dress.
   With hollow walls (c.hollow) doors and windows pass noReveal, so no dark card stands in a cut. */
const YFMOD_DRAW={open:{},top:{},ann:{},dress:{}};
(function(){
 'use strict';
 const P=k=>typeof PAL!=='undefined'&&PAL[k]?PAL[k]:[0x8a7a62];
 const col=(k,i)=>{const a=P(k);return a[Math.abs(i|0)%a.length];};
 const NRM={S:[0,1],N:[0,-1],E:[1,0],W:[-1,0]},RY={S:0,N:0,E:Math.PI/2,W:Math.PI/2};
 /* a point on an opening's face: along the edge by a, out from the face by o */
 const at=(c,a,o)=>{const n=NRM[c.edge];return[c.x+n[1]*a+n[0]*o,c.z-n[0]*a+n[1]*o];};   /* tangent (n.z, -n.x) */
 const O=YFMOD_DRAW.open,T=YFMOD_DRAW.top,A=YFMOD_DRAW.ann,D=YFMOD_DRAW.dress;

 /* ---------------------------------------------------------------- doors */
 function leaf(F,c,colour,style,noReveal){const n=NRM[c.edge],p=at(c,0,.02);
  return F.door(p[0],p[1],n[0],n[1],c.w,c.y1-c.y0,colour,c.y0,{noReveal:!!(c.hollow||noReveal),style,to:c.to});}
 function lintel(F,c,fam,colour,h){const p=at(c,0,-c.t/2+.05);F.box(p[0],c.y1,p[1],c.w+.5,h||.28,c.t+.1,RY[c.edge],colour,fam);}
 O.plankDoor=(F,c)=>{leaf(F,c,col('plank',c.seed));lintel(F,c,'timber',col('timber',c.seed),.18);};
 O.slabDoor=(F,c)=>{leaf(F,c,col('plank',c.seed));lintel(F,c,'basalt',col('basalt',c.seed),.32);};
 O.barred=(F,c)=>{leaf(F,c,col('timber',c.seed+1));lintel(F,c,'basalt',col('basalt',c.seed),.32);
  /* the drop-bar stands against the wall beside the door, on its two iron staples: a bar across the doorway outside would
     shut it to the walker (the as-built check found it so) */
  const p=at(c,c.w/2+.35,.08);F.box(p[0],c.y0,p[1],.12,c.y1-c.y0-.1,.1,RY[c.edge],col('timber',c.seed),'timber');};
 O.salvageDoor=(F,c)=>{leaf(F,c,col('rust',c.seed));   /* the Ancient sheet is the leaf itself (a sheet nailed outside would not swing with it) */
  lintel(F,c,'timber',col('timber',c.seed),.18);};
 O.feltDoor=(F,c)=>{leaf(F,c,col('felt',c.seed),'mat');lintel(F,c,'timber',col('timber',c.seed),.14);};
 O.hideDoor=(F,c)=>{leaf(F,c,col('hide',c.seed),'mat');lintel(F,c,'timber',col('timber',c.seed),.14);};
 O.hurdle=(F,c)=>{leaf(F,c,col('thatch',c.seed));lintel(F,c,'timber',col('timber',c.seed),.14);};
 /* the Gaudi door: the leaf fills its opening between two whitewashed jambs, and a parabolic head springs from the jambs' tops over
    a plank tympanum, so no corner of the square leaf crosses the curve (a parabola as wide as the leaf meets its top corners at
    the springing line only). The head is as tall as the wall above the opening allows; with too little room it is a flat lintel. */
 const FACE={S:0,N:Math.PI,E:Math.PI/2,W:-Math.PI/2};
 O.parabDoor=(F,c)=>{leaf(F,c,col('plank',c.seed),null,true);   /* no reveal: its head would stand over the tympanum */
 
  const tb=.22,tm=.1,head=Math.min(.9,(c.top==null?c.y1+1:c.top)-c.y1-tb-tm-.08);
  if(head<.3){lintel(F,c,'plaster',col('whitewash',0),.24);return;}
  const fc=FACE[c.edge],ry=RY[c.edge],h=c.y1-c.y0;
  for(const sd of[-1,1]){const j=at(c,sd*(c.w/2+tb/2),.05),m=at(c,sd*(c.w/2+tb+tm/2),.06);
   F.box(j[0],c.y0,j[1],tb,h,.1,ry,col('whitewash',0),'plaster');F.box(m[0],c.y0,m[1],tm,h,.08,ry,col('mosaicBlue',c.seed),'mosaic');}
  const ty=at(c,0,.03),hb=at(c,0,.05),hm=at(c,0,.06);
  const tt=Math.min(c.w/2,head)-.001;F.archband('plank',ty[0],c.y1-.03,ty[1],fc,c.w-2*tt,head-tt+.03,tt,0,col('plank',c.seed+3));
  F.archband('plaster',hb[0],c.y1,hb[1],fc,c.w,head,tb,.16,col('whitewash',0));
  F.archband('mosaic',hm[0],c.y1,hm[1],fc,c.w+2*tb,head+tb,tm,.1,col('mosaicBlue',c.seed));};

 /* ---------------------------------------------------------------- windows */
 function pane(F,c){const n=NRM[c.edge],p=at(c,0,.02);F.window(p[0],(c.y0+c.y1)/2,p[1],n[0],n[1],c.w,c.y1-c.y0,{noReveal:!!c.hollow});}
 O.slit=(F,c)=>{pane(F,c);lintel(F,c,'basalt',col('basalt',c.seed),.16);};
 O.glazed=(F,c)=>{pane(F,c);lintel(F,c,'timber',col('timber',c.seed),.14);};
 O.shuttered=(F,c)=>{pane(F,c);const h=c.y1-c.y0;
  for(const s of[-1,1]){const p=at(c,s*(c.w/2+.16),.05);F.box(p[0],c.y0,p[1],.3,h,.05,RY[c.edge],col('plank',c.seed+s),'plank');}
  lintel(F,c,'timber',col('timber',c.seed),.14);};
 O.gut=(F,c)=>{const p=at(c,0,c.hollow?-c.t/2:.02);F.box(p[0],c.y0,p[1],c.w,c.y1-c.y0,.03,RY[c.edge],col('gut',c.seed),'cloth');
  lintel(F,c,'timber',col('timber',c.seed),.14);};
 O.vents=(F,c)=>{if(c.hollow)return;for(let i=-1;i<=1;i++){const p=at(c,i*.22,.01);F.box(p[0],c.y0+(i?0:.16),p[1],.14,.18,.04,RY[c.edge],0x14161a,'dark');}};
 O.oculus=(F,c)=>{pane(F,c);const p=at(c,0,.05);F.archband('mosaic',p[0],c.y0-.1,p[1],RY[c.edge],c.w+.4,c.y1-c.y0+.3,.16,.1,col('mosaicWarm',c.seed));};
 O.blank=()=>{};

 /* ---------------------------------------------------------------- roof tops (c: {cell, x, z, top (roof's highest y), eave, flat, seed}) */
 T.chimney=(F,c)=>{F.box(c.x,c.top-.4,c.z,.6,1.2,.6,0,col('basalt',c.seed),'basalt');};
 T.potChimney=(F,c)=>{F.cone(c.x,c.top-.2,c.z,.22,.5,0,col('adobeDark',c.seed),'adobe');F.cone(c.x,c.top+.25,c.z,.16,.45,0,col('adobeDark',c.seed+1),'adobe');};
 T.ladder=(F,c)=>{const x=c.ladX,z=c.ladZ;for(const s of[-.22,.22])F.beam(x+s,0,z+.6,x+s,c.eave+.7,z,.07,.07,col('timber',c.seed),'timber');
  for(let y=.4;y<c.eave;y+=.4)F.box(x,y,z+.6*(1-y/(c.eave+.7)),.5,.05,.05,0,col('timber',c.seed),'timber');};
 T.jars=(F,c)=>{for(let i=0;i<3;i++)F.cone(c.x-.6+i*.55,c.eave+.3,c.z+.5,.2,.5,0,col('adobe',c.seed+i),'adobe');};
 T.pergola=(F,c)=>{const pw=1.8,pd=1.6;F.box(c.x,c.eave+2.1,c.z,pw,.08,pd,0,col('thatch',c.seed),'thatch');
  for(const sx of[-pw/2+.1,pw/2-.1])for(const sz of[-pd/2+.1,pd/2-.1])F.box(c.x+sx,c.eave+.3,c.z+sz,.08,1.8,.08,0,col('timber',c.seed),'timber');};
 T.rack=(F,c)=>{for(const s of[-.8,.8])F.box(c.x+s,c.eave+.3,c.z,.08,1.5,.08,0,col('timber',c.seed),'timber');
  F.box(c.x,c.eave+1.75,c.z,1.8,.06,.06,0,col('timber',c.seed),'timber');
  for(let i=0;i<3;i++)F.box(c.x-.5+i*.5,c.eave+1.0,c.z,.32,.7,.04,0,col(c.seed%2?'hide':'felt',c.seed+i),'felt');};
 T.weights=(F,c)=>{for(let i=0;i<4;i++){const x=c.x0+.4+(c.x1-c.x0-.8)*i/3;for(const z of[c.z0-.1,c.z1+.1])F.box(x,c.eave-.35,z,.22,.22,.22,0,col('basalt',c.seed+i),'basalt');}};
 T.bellcote=(F,c)=>{F.box(c.x,c.top,c.z,.9,1.0,.4,0,col('tuffStone',0),'rock');
  F.archband('mosaic',c.x,c.top+.9,c.z,0,.8,.9,.12,.12,col('mosaicBlue',c.seed));};

 /* ---------------------------------------------------------------- annexes (c: the rect {x0,x1,z0,z1,edge}, wall fam/colour, seed, failing) */
 const mid=r=>[(r.x0+r.x1)/2,(r.z0+r.z1)/2],wd=r=>[r.x1-r.x0,r.z1-r.z0];
 function shedRoof(F,r,hi,lo,fam,colour){ /* a mono-pitch roof falling away from the wall the annex leans on */
  const e=.15,x0=r.x0-e,x1=r.x1+e,z0=r.z0-e,z1=r.z1+e;
  if(r.edge==='N')F.quad(fam,[x0,lo,z0],[x1,lo,z0],[x1,hi,z1],[x0,hi,z1],colour,[0,1,-1]);
  else if(r.edge==='E')F.quad(fam,[x0,hi,z0],[x0,hi,z1],[x1,lo,z1],[x1,lo,z0],colour,[1,1,0]);
  else if(r.edge==='W')F.quad(fam,[x1,hi,z0],[x1,hi,z1],[x0,lo,z1],[x0,lo,z0],colour,[-1,1,0]);
  else F.quad(fam,[x0,hi,z0],[x1,hi,z0],[x1,lo,z1],[x0,lo,z1],colour,[0,1,1]);}
 function posts(F,r,h,c){const out=r.edge==='N'?[[r.x0+.1,r.z0+.1],[r.x1-.1,r.z0+.1]]:r.edge==='E'?[[r.x1-.1,r.z0+.1],[r.x1-.1,r.z1-.1]]:
  r.edge==='W'?[[r.x0+.1,r.z0+.1],[r.x0+.1,r.z1-.1]]:[[r.x0+.1,r.z1-.1],[r.x1-.1,r.z1-.1]];
  for(const p of out)F.box(p[0],0,p[1],.12,h,.12,0,col('timber',c.seed),'timber');}
 A.leanTo=(F,c)=>{const r=c.r;if(c.failing){const m=mid(r),s=wd(r);F.box(m[0],0,m[1],s[0]*.9,.12,s[1]*.9,.35,col('turfDry',c.seed),'turf');return;}
  posts(F,r,1.7,c);shedRoof(F,r,2.3,1.75,c.site==='loess'?'thatch':'turf',col(c.site==='loess'?'thatch':'turf',c.seed));};
 A.byre=(F,c)=>{const r=c.r,m=mid(r),s=wd(r);F.box(m[0],0,m[1],s[0],2.1,s[1],0,c.wallCol,c.wallFam);shedRoof(F,r,2.6,2.1,'turf',col('turf',c.seed));};
 A.granary=(F,c)=>{const m=mid(c.r);for(const dx of[-.45,.45])for(const dz of[-.45,.45])F.box(m[0]+dx,0,m[1]+dz,.25,.45,.25,0,col('basalt',c.seed),'basalt');
  F.cyl(m[0],.45,m[1],.75,1.4,0,col('adobe',c.seed),'adobe');F.cone(m[0],1.85,m[1],.95,.9,0,col('thatch',c.seed),'thatch');};
 A.cistern=(F,c)=>{const m=mid(c.r);F.cyl(m[0],0,m[1],.5,.55,0,col('rammed',c.seed),'rammed');F.box(m[0],.55,m[1],.7,.04,.7,0,0x14161a,'dark');};
 A.waxShed=(F,c)=>{const r=c.r,m=mid(r),s=wd(r);for(const dx of[-1,1])for(const dz of[-1,1])F.box(m[0]+dx*(s[0]/2-.15),0,m[1]+dz*(s[1]/2-.15),.14,2.1,.14,0,col('timber',c.seed),'timber');
  F.box(m[0],2.1,m[1],s[0]+.2,.08,s[1]+.2,0,col('felt',c.seed),'felt');F.cyl(m[0],0,m[1],.55,.8,0,col('rust',c.seed),'rust');
  for(let i=0;i<3;i++)F.box(m[0]-.9+i*.3,0,m[1]+s[1]/2-.5,.25,.2,.4,0,0xe8d8a0,'plaster');};
 A.hoist=(F,c)=>{const r=c.r,m=mid(r),s=wd(r),h=3.4;
  for(const sz of[-1,1]){F.beam(m[0]-s[0]/2+.2,0,m[1]+sz*(s[1]/2-.2),m[0],h,m[1]+sz*.2,.12,.12,col('timber',c.seed),'timber');
   F.beam(m[0]+s[0]/2-.2,0,m[1]+sz*(s[1]/2-.2),m[0],h,m[1]+sz*.2,.12,.12,col('timber',c.seed),'timber');}
  F.beam(m[0],h,m[1]-.4,m[0],h,m[1]+.4,.14,.14,col('timber',c.seed),'timber');F.rod(m[0],h,m[1],m[0],.6,m[1],.025,col('cloth',2),'cloth');};
 A.saltStore=(F,c)=>{const r=c.r,m=mid(r),s=wd(r);F.box(m[0],0,m[1],s[0]-.4,1.9,s[1]-.4,0,col('rammed',c.seed),'rammed');
  F.box(m[0],1.9,m[1],s[0]-.2,.2,s[1]-.2,0,col('adobe',c.seed),'adobe');F.cone(m[0]+s[0]/2-.35,0,m[1]+s[1]/2-.35,.3,.4,0,0xf0ece0,'plaster');};

 /* ---------------------------------------------------------------- dress (c: {door (an opening), H, front cell, seed, gate}) */
 D.dungStack=(F,c)=>{const d=c.door;if(!d)return;const n=NRM[d.edge],p=at(d,d.w/2+.7,.45);
  for(let y=0;y<3;y++)F.box(p[0],y*.22,p[1],.7-y*.12,.22,.45,RY[d.edge],col('dung',c.seed+y),'adobe');};
 D.paint=(F,c)=>{const d=c.door;if(!d)return;const p=at(d,0,.03);F.box(p[0],d.y1+.05,p[1],d.w+.6,.3,.04,RY[d.edge],col('paintBlack',0),'paintbw');};
 D.blueDoor=(F,c)=>{const d=c.door;if(!d)return;for(const s of[-1,1]){const p=at(d,s*(d.w/2+.12),.03);F.box(p[0],d.y0,p[1],.22,d.y1-d.y0,.04,RY[d.edge],col('bluewashL',0),'plaster');}
  const p=at(d,0,.03);F.box(p[0],d.y1,p[1],d.w+.46,.24,.04,RY[d.edge],col('bluewashL',0),'plaster');};
 D.torons=(F,c)=>{const b=c.block;if(!b||!F.toron)return;for(let x=b.x0+.9;x<b.x1-.6;x+=1.2)F.toron(x,b.h-.45,b.z1,0,1,.45,.06);};
 D.pinnacles=(F,c)=>{if(!c.gate)return;for(const p of c.gate.posts)F.cone(p[0],c.gate.h,p[1],.28,.8,0,col('adobe',c.seed),'adobe');};
 D.patch=(F,c)=>{const b=c.block;if(!b)return;const n=c.n|0,y=.6+.5*n;
  /* a spot on the front wall clear of every opening there (a panel over a door shuts it: the as-built check found two) */
  const clear=x=>(c.front||[]).every(o=>Math.abs(x-o.x)>=o.w/2+.5||y>o.y1+.05||y+.8<o.y0-.05),spots=[];
  for(let x=b.x0+.8;x<=b.x1-.8+1e-6;x+=.3)if(clear(x))spots.push(x);if(!spots.length)return;
  const x=spots[Math.min(spots.length-1,Math.floor(KMODHOUSE.u(c.seed,'patch.'+n,0)*spots.length))];
  F.box(x,y,b.z1+.02,.9,.8,.04,0,col(n?'hide':'plank',c.seed+n),n?'felt':'plank');};
 D.trencadis=(F,c)=>{const b=c.block;if(!b)return;F.box((b.x0+b.x1)/2,b.h*.66,b.z1+.03,b.x1-b.x0-.6,.24,.05,0,col('mosaicBlue',c.seed),'mosaic');};
 D.wavy=(F,c)=>{const b=c.block;if(!b)return;const top=b.h*b.storeys,n=Math.max(3,Math.round((b.x1-b.x0)/1.2));
  for(let i=0;i<n;i++)F.cone(b.x0+(b.x1-b.x0)*(i+.5)/n,top,b.z1-.15,.32,.45,0,col('mosaicWarm',c.seed+i),'mosaic');};
})();
