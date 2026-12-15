/* ================================================================= GLASS-EATERS: the parts (kits/yuni/PLAN-GLASS-EATERS.md G2)
   [draw]. The drawers of the parts 59i adds to YFMOD.PARTS, in 59g's tables (YFMOD_DRAW.open, top, ann, dress) and two more 59h
   reads when a part is not its own: YFMOD_DRAW.roof[part](F, c, H, ctx) (ctx: 59h's gable and flatRoof, the wall's colour and
   family, seed, sag) returns the roof's top; YFMOD_DRAW.yard[part](F, {ax, az, bx, bz, L, p, seed}) draws one run of yard wall.
   Colours from PAL or fixed tints, never F.rnd() or F.pick(). No opening is a dark card: the grate is iron over a shut plank
   shutter, the smoked pane a glass pane with the band's amber-brown glass over it (the owner's rule, 2026-12-10). */
(function(){
 'use strict';
 if(typeof YFMOD_DRAW==='undefined')return;
 const P=k=>typeof PAL!=='undefined'&&PAL[k]?PAL[k]:[0x8a7a62];
 const col=(k,i)=>{const a=P(k);return a[Math.abs(i|0)%a.length];};
 const NRM={S:[0,1],N:[0,-1],E:[1,0],W:[-1,0]},RY={S:0,N:0,E:Math.PI/2,W:Math.PI/2};
 const at=(c,a,o)=>{const n=NRM[c.edge];return[c.x+n[1]*a+n[0]*o,c.z-n[0]*a+n[1]*o];};
 YFMOD_DRAW.roof=YFMOD_DRAW.roof||{};YFMOD_DRAW.yard=YFMOD_DRAW.yard||{};
 const O=YFMOD_DRAW.open,T=YFMOD_DRAW.top,A=YFMOD_DRAW.ann,D=YFMOD_DRAW.dress,R=YFMOD_DRAW.roof,Y=YFMOD_DRAW.yard;
 /* the band's own tints: smoked glass, cullet green, soot, sulfur, iron */
 const SMOKE=0x6b5a44,CULLET=[0x5f7a52,0x6e8a60,0x8a7a4a,0x4e6a5a],SOOT=0x2e2a26,SULFUR=[0xc8b040,0xb8a032],IRON=0x3a3633;

 /* ---------------------------------------------------------------- doors and windows */
 function leaf(F,c,colour){const n=NRM[c.edge],p=at(c,0,.02);
  return F.door(p[0],p[1],n[0],n[1],c.w,c.y1-c.y0,colour,c.y0,{noReveal:!!c.hollow,to:c.to});}
 function lintel(F,c,fam,colour,h){const p=at(c,0,-c.t/2+.05);F.box(p[0],c.y1,p[1],c.w+.5,h||.28,c.t+.1,RY[c.edge],colour,fam);}
 /* bar iron straps across the leaf and the drop-bar against the wall beside it (59g's barred door, ironed) */
 O.ironStrap=(F,c)=>{leaf(F,c,col('timber',c.seed+1));lintel(F,c,'basalt',col('basalt',c.seed),.32);
  for(const f of[.18,.5,.82]){const p=at(c,0,.06);F.box(p[0],c.y0+(c.y1-c.y0)*f-.04,p[1],c.w-.08,.08,.02,RY[c.edge],IRON,'iron');}
  const b=at(c,c.w/2+.35,.08);F.box(b[0],c.y0,b[1],.12,c.y1-c.y0-.1,.1,RY[c.edge],IRON,'iron');};
 function pane(F,c){const n=NRM[c.edge],p=at(c,0,.02);F.window(p[0],(c.y0+c.y1)/2,p[1],n[0],n[1],c.w,c.y1-c.y0,{noReveal:!!c.hollow});}
 O.smoked=(F,c)=>{pane(F,c);const p=at(c,0,.035);F.box(p[0],c.y0,p[1],c.w,c.y1-c.y0,.02,RY[c.edge],SMOKE,'glass');
  lintel(F,c,'iron',IRON,.1);};
 O.grate=(F,c)=>{const p=at(c,0,.02),h=c.y1-c.y0;F.box(p[0],c.y0,p[1],c.w,h,.04,RY[c.edge],col('plank',c.seed),'plank');
  for(let i=-2;i<=2;i++){const q=at(c,i*c.w/5,.06);F.box(q[0],c.y0-.04,q[1],.03,h+.08,.03,RY[c.edge],IRON,'iron');}
  lintel(F,c,'basalt',col('basalt',c.seed),.14);};

 /* ---------------------------------------------------------------- roofs */
 /* stolen tin: a low gable of rust-streaked sheet, roped down with stones on the eaves */
 R.tin=(F,c,Ht,x)=>{const top=x.gable(F,c,Ht,8,'rust',col('rust',x.seed),x.wallCol,x.wallFam,.3,x.sag);
  for(let i=0;i<3;i++){const px=c.x0+.4+(c.x1-c.x0-.8)*i/2;for(const z of[c.z0-.15,c.z1+.15])F.box(px,Ht-.2,z,.2,.2,.2,0,col('basalt',x.seed+i),'basalt');}
  return top;};

 /* ---------------------------------------------------------------- roof tops */
 T.flue=(F,c)=>{F.cyl(c.x,c.top-.4,c.z,.16,1.5,0,IRON,'iron');
  for(const y of[.1,.6])F.cyl(c.x,c.top-.4+y,c.z,.19,.08,0,col('rust',c.seed),'rust');
  F.cone(c.x,c.top+1.1,c.z,.3,.35,0,CULLET[c.seed&3],'glass');};   /* the cowl: a cracked retort's bulb, neck down */
 /* a flat roof's top is its parapet's (59h flatRoof: H+.65); the deck the mast stands on is 0.4 m under it */
 T.signal=(F,c)=>{const x=c.x0+.5,z=c.z0+.5,y=c.top,y0=c.flat?y-.4:y;F.box(x,y0,z,.12,y+3.2-y0,.12,0,col('timber',c.seed),'timber');
  F.cyl(x+.35,y+2.9,z,.38,.05,0,col('metal',0),'metal');   /* the polished pan they flash by day */
  F.cyl(x,y0,z+.26,.2,.35,0,col('clay',c.seed),'clay');};      /* and the smoke pot by night, on the deck by the post's foot */
 T.smokePots=(F,c)=>{for(let i=0;i<3;i++)F.cyl(c.x-.5+i*.5,c.eave+.3,c.z-.6,.17,.3,0,SOOT,'clay');};

 /* ---------------------------------------------------------------- annexes */
 const mid=r=>[(r.x0+r.x1)/2,(r.z0+r.z1)/2],wd=r=>[r.x1-r.x0,r.z1-r.z0];
 A.potRack=(F,c)=>{const r=c.r,m=mid(r),s=wd(r),along=r.edge==='E'||r.edge==='W'?'z':'x',L=along==='x'?s[0]:s[1];
  for(const k of[-1,1]){const px=along==='x'?m[0]+k*(L/2-.1):m[0],pz=along==='x'?m[1]:m[1]+k*(L/2-.1);F.box(px,0,pz,.1,1.6,.1,0,col('timber',c.seed),'timber');}
  for(const y of[.5,1.05,1.55]){F.box(m[0],y,m[1],along==='x'?L-.05:.45,.05,along==='x'?.45:L-.05,0,col('plank',c.seed),'plank');
   for(let i=0;i<4;i++){const f=-L/2+.3+(L-.6)*i/3,px=along==='x'?m[0]+f:m[0],pz=along==='x'?m[1]:m[1]+f;
    if((i+Math.round(y*10)+c.seed)%3===0)F.cone(px,y+.05,pz,.1,.32,0,CULLET[(i+c.seed)&3],'glass');
    else F.cyl(px,y+.05,pz,.1,.24,0,col('clay',c.seed+i),'clay');}}};
 A.jarStack=(F,c)=>{const m=mid(c.r);F.box(m[0],0,m[1],1.1,.12,1.1,0,col('thatch',c.seed),'thatch');
  for(const dx of[-.27,.27])for(const dz of[-.27,.27])F.cyl(m[0]+dx,.12,m[1]+dz,.22,.6,0,col('clay',c.seed+(dx>0?1:0)),'clay');
  F.cyl(m[0],.72,m[1],.22,.6,0,col('clay',c.seed+2),'clay');F.box(m[0],1.32,m[1],.2,.06,.2,0,col('timber',c.seed),'timber');};

 /* ---------------------------------------------------------------- the yard: a dry-stone wall crested with broken glass */
 Y.shardWall=(F,s)=>{const p=s.p,dx=s.bx-s.ax,dz=s.bz-s.az,alongX=Math.abs(dx)>.01;
  F.box((s.ax+s.bx)/2,0,(s.az+s.bz)/2,alongX?s.L:p.t,p.h,alongX?p.t:s.L,0,col('basalt',s.seed),'basalt');
  for(let f=.25;f<s.L;f+=.4){const k=f/s.L,x=s.ax+dx*k,z=s.az+dz*k,i=Math.round(f*10);
   F.box(x,p.h,z,.05,.16+.08*(i%3),.12,i*.7,CULLET[i&3],'glass');}};

 /* ---------------------------------------------------------------- dress */
 D.cullet=(F,c)=>{const d=c.door;if(!d)return;const p=at(d,-(d.w/2+.9),.7);
  F.cone(p[0],0,p[1],.55,.35,0,CULLET[c.seed&3],'glass');for(let i=0;i<3;i++)F.box(p[0]+.3*(i-1),.02,p[1]+.35,.12,.03,.08,i,CULLET[(c.seed+i)&3],'glass');};
 D.glassMosaic=(F,c)=>{const d=c.door;if(!d)return;for(const s of[-1,1]){const p=at(d,s*(d.w/2+.2),.03);F.box(p[0],d.y0+.2,p[1],.2,d.y1-d.y0-.2,.04,RY[d.edge],CULLET[(c.seed+s+1)&3],'mosaic');}
  const p=at(d,0,.03);F.box(p[0],d.y1+.3,p[1],d.w+.6,.2,.04,RY[d.edge],CULLET[c.seed&3],'mosaic');};
 D.sootBand=(F,c)=>{const d=c.door;if(!d)return;const p=at(d,0,.025);F.box(p[0],d.y1+.05,p[1],d.w+.9,.22,.03,RY[d.edge],SOOT,'adobe');};
 D.sulfurStain=(F,c)=>{const b=c.block;if(!b)return;const clear=x=>(c.front||[]).every(o=>Math.abs(x-o.x)>=o.w/2+.4);
  for(let i=0;i<2;i++){const x=b.x0+.7+i*.5;if(!clear(x))continue;F.box(x,b.h*.35,b.z1+.02,.18,b.h*.6,.03,0,SULFUR[i&1],'adobe');}};
 /* the cracked retort, daubed black beside the door: a bulb and a neck, the crack a white stroke */
 D.warnMark=(F,c)=>{const d=c.door;if(!d)return;const p=at(d,d.w/2+.45,.03),q=at(d,d.w/2+.7,.03);
  F.box(p[0],1.3,p[1],.34,.34,.03,RY[d.edge],col('paintBlack',0),'paintbw');F.box(q[0],1.55,q[1],.26,.07,.03,RY[d.edge]+.5,col('paintBlack',0),'paintbw');
  const k=at(d,d.w/2+.45,.05);F.box(k[0],1.35,k[1],.04,.26,.02,RY[d.edge]+.3,0xe8e0cc,'plaster');};
})();
