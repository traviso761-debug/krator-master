/* ================================================================= YUNI: modular houses, the parts (kits/yuni/PLAN-MODULAR-HOUSES.md)
   [draw]. YMOD_DRAW[part](F, c) draws one part through Yuni's frame F (F.box, F.fr5, F.cone, F.door, F.window, F.archband,
   F.toron, F.lantern, F.pyr), using only PAL colours. Gaudi iron rails use family 'iron' (falling back to 'rust' if a fork
   has not registered FAMMAT.iron). With hollow walls (c.hollow), openings pass noReveal:true so no dark void card is drawn. */
const YMOD_DRAW={};
(function(){
 'use strict';
 const ironFam=()=>typeof FAMMAT!=='undefined'&&FAMMAT.iron?'iron':'rust';
 const railCol=()=>typeof PAL!=='undefined'&&PAL.iron?PAL.iron[0]:0x2c2e32;
 /* local point offset along face (u) and outward along normal (o) */
 const at=(c,u,o)=>[c.x+c.tx*u+c.nx*o,c.z+c.tz*u+c.nz*o];

 /* ---------------------------------------------------------------- windows */
 YMOD_DRAW.deep=(F,c)=>{const w=Math.min(.95,c.bw-.7),h=1.05,p=at(c,0,.02);
  F.window(p[0],c.y+c.sill+h/2,p[1],c.nx,c.nz,w,h,{noReveal:c.hollow});
  F.box(p[0],c.y+c.sill-.08,p[1],w+.22,.12,.18,c.ry,c.col.trim,'plaster');};

 YMOD_DRAW.shuttered=(F,c)=>{const w=Math.min(.85,c.bw-.7),h=.95,p=at(c,0,.03);
  F.window(p[0],c.y+c.sill+h/2,p[1],c.nx,c.nz,w,h,{noReveal:c.hollow});
  for(const s of[-1,1]){const q=at(c,s*(w/2+.16),.05);F.box(q[0],c.y+c.sill,q[1],.26,h,.06,c.ry,c.col.plank,'plank');}};

 YMOD_DRAW.parabolic=(F,c)=>{const w=Math.min(1.0,c.bw-.75),h=1.25,p=at(c,0,.02);
  F.window(p[0],c.y+c.sill+h/2,p[1],c.nx,c.nz,w,h,{noReveal:c.hollow});
  F.archband('plaster',p[0],c.y+c.sill,p[1],c.ry,w+.28,h+.28,.22,.14,c.col.trim);};

 YMOD_DRAW.roundWin=(F,c)=>{const w=Math.min(.9,c.bw-.8),p=at(c,0,.02);
  F.window(p[0],c.y+c.sill+.55,p[1],c.nx,c.nz,w,w,{noReveal:c.hollow});
  F.archband('plaster',p[0],c.y+c.sill+.1,p[1],c.ry,w+.22,w+.22,.18,.12,c.col.trim);};

 YMOD_DRAW.vents=(F,c)=>{for(let r=0;r<2;r++)for(let k=0;k<=r;k++){
  const u=(k-r/2)*.42,vy=c.y+c.sill+.45-r*.32,p=at(c,u,c.hollow?.01:-.06);
  if(!c.hollow)F.pyr(p[0],vy,p[1],.3,.26,.18,c.ry,typeof ROOMC!=='undefined'?ROOMC:0x6e5a46,'dark');}};

 YMOD_DRAW.blank=()=>{};
 YMOD_DRAW.covered=()=>{};

 /* ---------------------------------------------------------------- bays & upper doors */
 YMOD_DRAW.mashrabiya=(F,c)=>{const w=Math.min(1.85,c.bw-.45),d=.78,h=Math.min(1.9,c.h-.65),y=c.y+.65;
  const p=at(c,0,d/2);
  F.box(p[0],y-.12,p[1],w+.14,.14,d+.08,c.ry,c.col.tim,'timber');
  F.box(p[0],y,p[1],w,h,d,c.ry,c.col.plank,'plank');
  F.box(p[0],y+h,p[1],w+.18,.14,d+.14,c.ry,c.col.tim,'timber');
  const q=at(c,0,d+.02);F.window(q[0],y+h*.52,q[1],c.nx,c.nz,w-.4,h*.48,{noReveal:false});};

 YMOD_DRAW.oriel=(F,c)=>{const w=Math.min(1.9,c.bw-.45),d=.85,h=Math.min(2.0,c.h-.6),y=c.y+.6;
  const p=at(c,0,d/2);
  F.box(p[0],y-.14,p[1],w+.1,.16,d+.08,c.ry,c.col.mosaic,'mosaic');
  F.box(p[0],y,p[1],w,h,d,c.ry,c.col.wall,'plaster');
  F.box(p[0],y+h,p[1],w+.2,.18,d+.16,c.ry,c.col.mosaic,'mosaic');
  const q=at(c,0,d+.02);F.window(q[0],y+h*.5,q[1],c.nx,c.nz,w-.45,h*.5,{noReveal:false});};

 YMOD_DRAW.loggia=(F,c)=>{const w=c.spanW||Math.min(3.6,c.bw*2-.5),h=c.h-.5,y=c.y+.1;
  const p=at(c,0,.15);F.box(p[0],y,p[1],w,.9,.22,c.ry,c.col.wall,'plaster');
  for(const s of[-1,0,1]){const q=at(c,s*(w/2-.15),.12);F.box(q[0],y+.9,q[1],.22,h-.9,.22,c.ry,c.col.wall,'plaster');}
  F.box(p[0],y+h-.18,p[1],w+.1,.2,.28,c.ry,c.col.trim,'plaster');};

 YMOD_DRAW.balcony=(F,c)=>{const w=Math.min(1.9,c.bw-.4),d=.95,y=c.y,gaudi=c.H.style.form==='gaudi';
  const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,.95,2.05,c.col.plank,y,{noReveal:c.hollow,to:c.hollow?'balcony':'interior'});
  const s=at(c,0,d/2);F.box(s[0],y-.12,s[1],w,.14,d,c.ry,gaudi?c.col.mosaic:c.col.tim,gaudi?'mosaic':'timber');
  const rf=gaudi?ironFam():'timber',rc=gaudi?railCol():c.col.tim;
  const fr=at(c,0,d-.05);F.box(fr[0],y+.92,fr[1],w,.07,.07,c.ry,rc,rf);F.box(fr[0],y+.45,fr[1],w,.05,.05,c.ry,rc,rf);
  for(const sd of[-1,1]){const q=at(c,sd*(w/2-.06),d-.05);F.box(q[0],y,q[1],.07,.98,.07,c.ry,rc,rf);
   const m=at(c,sd*(w/2-.06),d/2);F.box(m[0],y+.92,m[1],.07,.07,d,c.ry,rc,rf);}};

 /* ---------------------------------------------------------------- ground doors */
 YMOD_DRAW.plank=(F,c)=>{const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,1.08,2.15,c.col.plank,c.y,{noReveal:c.hollow});
  if(c.H.wealth!=='poor'){const l=at(c,.85,.25);F.lantern(l[0],c.y+2.25,l[1],.6,10,0);}};

 YMOD_DRAW.matDoor=(F,c)=>{const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,.98,2.0,c.col.cloth,c.y,{style:'mat',noReveal:c.hollow});};

 YMOD_DRAW.parabDoor=(F,c)=>{const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,1.15,2.2,c.col.plank,c.y,{noReveal:c.hollow});
  const a=at(c,0,.16);F.archband('plaster',a[0],c.y,a[1],c.ry,1.55,2.6,.32,.2,c.col.trim);};

 YMOD_DRAW.potige=(F,c)=>{const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,1.15,2.2,c.col.plank,c.y,{noReveal:c.hollow});
  for(const s of[-1,1]){const q=at(c,s*.9,.2);F.fr5(q[0],c.y,q[1],.45,c.h+.6,.45,c.ry,c.col.wall,'plaster');
   F.cone(q[0],c.y+c.h+.55,q[1],.16,.65,c.ry,c.col.wall,'plaster');}};

 YMOD_DRAW.double=(F,c)=>{const p=at(c,0,.02);F.door(p[0],p[1],c.nx,c.nz,1.6,2.3,c.col.plank,c.y,{style:'double',noReveal:c.hollow});
  const a=at(c,0,.14);F.archband('plaster',a[0],c.y,a[1],c.ry,2.0,2.7,.28,.2,c.col.trim);};

 YMOD_DRAW.shop=(F,c)=>{const w=Math.min(c.bw-.35,2.4),h=2.25,p=at(c,0,.02);
  const dp=at(c,w/2-.5,.02);F.door(dp[0],dp[1],c.nx,c.nz,.92,2.1,c.col.plank,c.y,{noReveal:c.hollow});
  const cp=at(c,-.4,.32);F.box(cp[0],c.y,cp[1],Math.max(.8,w-1.05),.88,.48,c.ry,c.col.tim,'timber');
  const hp=at(c,0,.18);F.box(hp[0],c.y+h,hp[1],w+.2,.16,.28,c.ry,c.col.tim,'timber');};

 /* ---------------------------------------------------------------- awnings */
 YMOD_DRAW.cloth=(F,c)=>{const w=Math.min(c.bw-.3,2.5),d=1.05,y=c.y+2.45,m=at(c,0,d/2);
  F.box(m[0],y,m[1],w,.06,d,c.ry,c.col.cloth,'cloth');
  for(const s of[-1,1]){const q=at(c,s*(w/2-.08),d-.06);F.box(q[0],c.y,q[1],.08,y-c.y,.08,c.ry,c.col.tim,'timber');}};

 YMOD_DRAW.mat=(F,c)=>{const w=Math.min(c.bw-.3,2.4),d=1.0,y=c.y+2.35,m=at(c,0,d/2);
  F.box(m[0],y,m[1],w,.08,d,c.ry,c.col.thatch,'thatch');
  for(const s of[-1,1]){const q=at(c,s*(w/2-.08),d-.06);F.box(q[0],c.y,q[1],.08,y-c.y,.08,c.ry,c.col.tim,'timber');}};

 YMOD_DRAW.hood=(F,c)=>{const w=Math.min(c.bw-.35,2.3),d=.78,y=c.y+2.5,m=at(c,0,d/2);
  F.box(m[0],y,m[1],w,.08,d,c.ry,c.col.plank,'plank');};
})();
