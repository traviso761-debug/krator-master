/* ================================================================= YUNI FRONTIER: the drawer and the defs (kits/yuni/PLAN-FRONTIER.md)
   [draw]. yfmodDraw(F, H) draws a YFMOD record (59f) through Yuni's frame F: each cell solid, or (F.hollow) as four walls
   cut round its openings; roofs by cell (sod, thatch and felt gables, flat mud with a rim, a corbelled dome, the dugout's
   bank, the civic vault); annexes, the yard, the pen and the dress from 59g. Sets F.ixItem = H.interior. Never F.rnd().
   Defs: yu_fr_poor, yu_fr_middle, yu_fr_rich, yu_fr_civic (family 'frontier'; a variant's seed from KMODHOUSE.seedFor, its
   occupant or civic building by variant, so a row shows every one). */
(function(){
 'use strict';
 const P=k=>typeof PAL!=='undefined'&&PAL[k]?PAL[k]:[0x8a7a62];
 const col=(k,i)=>{const a=P(k);return a[Math.abs(i|0)%a.length];};
 const WALL={rubble:['basalt','basalt'],tuff:['rock','tuffStone'],rammed:['rammed','rammed'],banco:['adobe','adobe'],
  wattle:['adobe','adobeDark'],plank:['plank','plank'],felt:['felt','felt'],cut:['basalt','basalt']};   /* cut: a Glass-Eater cave's dressed rock face (59i) */
 const wallOf=(w,seed)=>{const m=WALL[w]||WALL.rubble;return{fam:m[0],col:col(m[1],seed)};};
 const D2R=Math.PI/180;

 /* ---------------------------------------------------------------- walls */
 /* a rectangle's four walls of thickness t, split round the cuts {face, u (from the face's middle), w, y0, y1} */
 function shell(F,x0,x1,z0,z1,y,h,t,cuts,colour,fam){
  const face=(id,len,mk)=>{const ops=cuts.filter(o=>o.face===id).sort((a,b)=>a.u-b.u);let u=-len/2;
   const seg=(a,b,ya,yb)=>{if(b-a<.05||yb-ya<.05)return;mk((a+b)/2,b-a,y+ya,yb-ya);};
   for(const o of ops){const a=Math.max(-len/2,o.u-o.w/2),b=Math.min(len/2,o.u+o.w/2);seg(u,a,0,h);seg(a,b,0,o.y0-y);seg(a,b,o.y1-y,h);u=Math.max(u,b);}
   seg(u,len/2,0,h);};
  const cx=(x0+x1)/2,cz=(z0+z1)/2,W=x1-x0,D=z1-z0;
  face('S',W,(m,w,yy,hh)=>F.box(cx+m,yy,z1-t/2,w,hh,t,0,colour,fam));
  face('N',W,(m,w,yy,hh)=>F.box(cx+m,yy,z0+t/2,w,hh,t,0,colour,fam));
  face('E',D,(m,w,yy,hh)=>F.box(x1-t/2,yy,cz+m,t,hh,w,0,colour,fam));
  face('W',D,(m,w,yy,hh)=>F.box(x0+t/2,yy,cz+m,t,hh,w,0,colour,fam));}
 /* a round cell's octagon of wall boxes, the front side split round its door */
 function octWall(F,cx,cz,R,h,t,door,colour,fam){const side=2*R*Math.tan(Math.PI/8);
  for(let i=0;i<8;i++){const a=i*Math.PI/4,r=R-t/2,x=cx+r*Math.sin(a),z=cz+r*Math.cos(a);
   if(i===0&&door){const g=door.w/2,L=(side-door.w)/2;for(const s of[-1,1])F.box(x+s*(g+L/2),0,z,L,h,t,0,colour,fam);
    F.box(x,door.y1,z,door.w,h-door.y1,t,0,colour,fam);}
   else F.box(x,0,z,side+.02,h,t,a,colour,fam);}}

 /* ---------------------------------------------------------------- roofs */
 function gable(F,c,H,pitch,fam,colour,wallCol,wallFam,eave,sag){const W=c.x1-c.x0,D=c.z1-c.z0,alongX=W>=D,e=eave;
  const half=(alongX?D:W)/2,rise=half*Math.tan(pitch*D2R)*(sag?.62:1);
  if(alongX){const zm=(c.z0+c.z1)/2,x0=c.x0-(c.ext.W?e:0),x1=c.x1+(c.ext.E?e:0);
   F.quad(fam,[x0,H-e*.4,c.z1+e],[x1,H-e*.4,c.z1+e],[x1,H+rise,zm],[x0,H+rise,zm],colour,[0,1,1]);
   F.quad(fam,[x1,H-e*.4,c.z0-e],[x0,H-e*.4,c.z0-e],[x0,H+rise,zm],[x1,H+rise,zm],colour,[0,1,-1]);
   if(c.ext.W)F.tri(wallFam,[c.x0,H,c.z1],[c.x0,H,c.z0],[c.x0,H+rise,zm],wallCol,[-1,0,0]);
   if(c.ext.E)F.tri(wallFam,[c.x1,H,c.z0],[c.x1,H,c.z1],[c.x1,H+rise,zm],wallCol,[1,0,0]);}
  else{const xm=(c.x0+c.x1)/2,z0=c.z0-(c.ext.N?e:0),z1=c.z1+(c.ext.S?e:0);
   F.quad(fam,[c.x1+e,H-e*.4,z1],[c.x1+e,H-e*.4,z0],[xm,H+rise,z0],[xm,H+rise,z1],colour,[1,1,0]);
   F.quad(fam,[c.x0-e,H-e*.4,z0],[c.x0-e,H-e*.4,z1],[xm,H+rise,z1],[xm,H+rise,z0],colour,[-1,1,0]);
   if(c.ext.S)F.tri(wallFam,[c.x0,H,c.z1],[c.x1,H,c.z1],[xm,H+rise,c.z1],wallCol,[0,0,1]);
   if(c.ext.N)F.tri(wallFam,[c.x1,H,c.z0],[c.x0,H,c.z0],[xm,H+rise,c.z0],wallCol,[0,0,-1]);}
  return H+rise;}
 function flatRoof(F,c,H,wallCol,wallFam,seed){const cx=(c.x0+c.x1)/2,cz=(c.z0+c.z1)/2,W=c.x1-c.x0,D=c.z1-c.z0,r=.25,rh=.4;
  F.box(cx,H-.05,cz,W+.1,.3,D+.1,0,col('lane',seed),'adobe');
  if(c.ext.S)F.box(cx,H+.25,c.z1-r/2,W,rh,r,0,wallCol,wallFam);if(c.ext.N)F.box(cx,H+.25,c.z0+r/2,W,rh,r,0,wallCol,wallFam);
  if(c.ext.E)F.box(c.x1-r/2,H+.25,cz,r,rh,D-2*r,0,wallCol,wallFam);if(c.ext.W)F.box(c.x0+r/2,H+.25,cz,r,rh,D-2*r,0,wallCol,wallFam);
  if(c.ext.S)for(const s of[-1,1])F.box(cx+s*W*.3,H+.1,c.z1+.25,.14,.12,.5,0,col('timber',seed),'timber');
  return H+.65;}
 function vault(F,c,H,seed){const W=c.x1-c.x0,D=c.z1-c.z0,alongX=W>=D,half=(alongX?D:W)/2,rise=half*1.1,n=8,fam='plaster',colour=col('whitewash',0);
  const pt=(i,s)=>{const f=-1+2*i/n,y=H+rise*(1-f*f);return alongX?[s,y,(c.z0+c.z1)/2+f*half]:[(c.x0+c.x1)/2+f*half,y,s];};
  const a0=alongX?c.x0-.1:c.z0-.1,a1=alongX?c.x1+.1:c.z1+.1;
  for(let i=0;i<n;i++)F.quad(fam,pt(i,a0),pt(i,a1),pt(i+1,a1),pt(i+1,a0),colour,[0,1,0]);
  if(alongX){F.box((c.x0+c.x1)/2,H+rise-.06,(c.z0+c.z1)/2,W,.16,.5,0,col('mosaicBlue',seed),'mosaic');}
  else F.box((c.x0+c.x1)/2,H+rise-.06,(c.z0+c.z1)/2,.5,.16,D,0,col('mosaicBlue',seed),'mosaic');
  for(const s of[0,1]){const x=alongX?(s?c.x1:c.x0):null;   /* the vault's end faces: a fan of triangles */
   for(let i=0;i<n;i++){const A=pt(i,alongX?x:(s?c.z1:c.z0)),B=pt(i+1,alongX?x:(s?c.z1:c.z0)),C=alongX?[x,H,(c.z0+c.z1)/2]:[(c.x0+c.x1)/2,H,s?c.z1:c.z0];
    F.tri('rock',A,B,C,col('tuffStone',0),alongX?[s?1:-1,0,0]:[0,0,s?1:-1]);}}
  return H+rise;}

 /* ---------------------------------------------------------------- the house */
 function yfmodDraw(F,H){const FR=H.frame,S=H.style,hollow=!!F.hollow,seed=H.seed,byId={};for(const c of FR.cells)byId[c.id]=c;
  /* with hollow walls the interior's doors are cut: every street door (an opening) and every doorway between cells (59f links),
     each counted in KDOORCUT (kits/interiors/API.md section 7) */
  const LK=hollow?YFMOD.links(H):[],KC=hollow?((globalThis.KDOORCUT=globalThis.KDOORCUT||{})['yuni-frontier']=globalThis.KDOORCUT['yuni-frontier']||{planned:0,cut:0,uncut:0,first:[]}):null;
  const cut=id=>{if(!KC)return;KC.planned++;KC.cut++;};
  /* with the interiors on, the plan's upper floors (plank decks inside the walls, open at the stairwell) and its ladders or
     stairs, where the plan put them (66 YFF.local) */
  const LP=hollow&&typeof YFF!=='undefined'&&YFF?YFF.local(H):null;
  if(LP){for(const f of LP.floors){const c=FR.cells.find(q=>f.rect[0]>=q.x0-1e-3&&f.rect[1]<=q.x1+1e-3&&f.rect[2]>=q.z0-1e-3&&f.rect[3]<=q.z1+1e-3),t=c?c.t:.3;
    const X0=f.rect[0]+t,X1=f.rect[1]-t,Z0=f.rect[2]+t,Z1=f.rect[3]-t,y=f.y-f.thick,pl=(a,b,cc,d)=>{if(b-a>.05&&d-cc>.05)F.box((a+b)/2,y,(cc+d)/2,b-a,f.thick,d-cc,0,col('plank',seed+f.level),'plank');};
    const h=f.holes[0];if(!h){pl(X0,X1,Z0,Z1);continue;}
    pl(X0,X1,Z0,Math.max(Z0,h[2]));pl(X0,X1,Math.min(Z1,h[3]),Z1);pl(X0,Math.max(X0,h[0]),Math.max(Z0,h[2]),Math.min(Z1,h[3]));pl(Math.min(X1,h[1]),X1,Math.max(Z0,h[2]),Math.min(Z1,h[3]));}
   for(const st of LP.stairs){const dx=st.top[0]-st.foot[0],dz=st.top[1]-st.foot[1],L=Math.hypot(dx,dz)||1,ux=dx/L,uz=dz/L,px=-uz,pz=ux,n=st.risers==null?10:st.risers,ry=Math.atan2(ux,uz);
    if(st.kind==='ladder'){for(const sd of[-1,1]){const ox=px*sd*st.w/2,oz=pz*sd*st.w/2;
      F.beam(st.foot[0]+ox,st.y0,st.foot[1]+oz,st.top[0]+ox,st.y1+.9,st.top[1]+oz,.07,.07,col('timber',seed),'timber');}
     for(let i=1;i<n;i++){const k=i/n,x=st.foot[0]+dx*k,z=st.foot[1]+dz*k;F.box(x,st.y0+(st.y1-st.y0)*k,z,Math.abs(px)*st.w+Math.abs(ux)*.05,.04,Math.abs(pz)*st.w+Math.abs(uz)*.05,0,col('timber',seed+1),'timber');}}
    else for(let i=0;i<n;i++){const k=(i+.5)/n,x=st.foot[0]+dx*k,z=st.foot[1]+dz*k,hy=(st.y1-st.y0)*(i+1)/n;
     F.box(x,st.y0,z,Math.abs(px)*st.w+Math.abs(ux)*L/n,hy,Math.abs(pz)*st.w+Math.abs(uz)*L/n,0,col('plank',seed+2),'plank');}}}
  const ops=YFMOD.openings(H),failing=S.wear==='failing';
  const sagCell=failing?FR.cells.filter(c=>c.use!=='hearth'&&c.use!=='cottage').slice(-1)[0]:null;
  /* the dugout's bank: the loess the rooms are cut into, a slab over them and the earth between */
  if(FR.bank){const B=FR.bank,top=B.top,cs=FR.cells,c0=cs[0];
   /* a Glass-Eater cave (59i, frame.rock) is cut into basalt, not loess */
   const kT=FR.rock?'basalt':'turf',kR=FR.rock?'basalt':'rammed';
   F.box((B.x0+B.x1)/2,2.4,(B.z0+B.z1)/2,B.x1-B.x0,top-2.4,B.z1-B.z0,0,col(kT,seed),kT);
   if(c0.z0>B.z0+.05)F.box((B.x0+B.x1)/2,0,(B.z0+c0.z0)/2,B.x1-B.x0,2.4,c0.z0-B.z0,0,col(kR,seed),kR);
   let x=B.x0;for(const c of cs){if(c.x0>x+.05)F.box((x+c.x0)/2,0,(c0.z0+B.z1)/2,c.x0-x,2.4,B.z1-c0.z0,0,col(kR,seed),kR);x=c.x1;}
   if(B.x1>x+.05)F.box((x+B.x1)/2,0,(c0.z0+B.z1)/2,B.x1-x,2.4,B.z1-c0.z0,0,col(kR,seed),kR);}
  /* walls and roofs, a cell at a time */
  const tops={};
  for(const c of FR.cells){const w=wallOf(H.slots[c.id+'.wall']||c.wall,seed+c.id.length),Ht=c.h*c.storeys,mine=ops.filter(o=>o.cell===c.id);
   if(c.round){const R=(c.x1-c.x0)/2,cx=(c.x0+c.x1)/2,cz=(c.z0+c.z1)/2,door=mine.find(o=>o.door);
    octWall(F,cx,cz,R,c.h,c.t,door,w.col,w.fam);
    F.lathe('basalt',cx,cz,[[R,c.h],[R*.84,c.h+R*.42],[R*.55,c.h+R*.78],[.18,c.h+R*.98]],w.col,{seg:10,cap:true,capCol:w.col});
    F.lathe('turf',cx,cz,[[R*.62,c.h+R*.74],[R*.36,c.h+R*.93],[.05,c.h+R*1.04]],col('turf',seed),{seg:10,cap:true,capCol:col('turf',seed)});
    if(hollow)for(const a of[0,Math.PI/4])F.box(cx,c.h-.08,cz,2*(R-c.t)*.82,.06,2*(R-c.t)*.82,a,col('thatch',seed+7),'thatch');   /* the reed-mat ceiling */
    tops[c.id]={top:c.h+R,eave:c.h,flat:false};continue;}
   if(hollow){const cuts=mine.map(o=>({face:o.edge,u:o.edge==='S'||o.edge==='N'?o.x-(c.x0+c.x1)/2:o.z-(c.z0+c.z1)/2,w:o.w,y0:o.y0,y1:o.y1}))
     .concat(LK.filter(l=>l.a===c.id||l.b===c.id).map(l=>{const e=l.a===c.id?l.ea:l.eb;return{face:e,u:e==='S'||e==='N'?l.x-(c.x0+c.x1)/2:l.z-(c.z0+c.z1)/2,w:l.w,y0:0,y1:l.y1};}));
    for(let s=0;s<c.storeys;s++)shell(F,c.x0,c.x1,c.z0,c.z1,s*c.h,c.h,c.t,cuts.filter(q=>q.y0>=s*c.h-1e-6&&q.y0<(s+1)*c.h),w.col,w.fam);
    if(c.storeys>1&&!LP)F.box((c.x0+c.x1)/2,c.h-.25,(c.z0+c.z1)/2,c.x1-c.x0-2*c.t,.2,(c.z1-c.z0)*.4,0,col('plank',seed),'plank');}
   else F.box((c.x0+c.x1)/2,0,(c.z0+c.z1)/2,c.x1-c.x0,Ht,c.z1-c.z0,0,w.col,w.fam);
   const r=H.slots[c.id+'.roof'];let top=Ht;
   if(r==='sod')top=gable(F,c,Ht,20,'turf',col(failing&&c===sagCell?'turfDry':'turf',seed),w.col,w.fam,.35,c===sagCell);
   else if(r==='thatch')top=gable(F,c,Ht,40,'thatch',col('thatch',seed),w.col,w.fam,.45,c===sagCell);
   else if(r==='feltRoof'){top=gable(F,c,Ht,15,'felt',col('felt',seed),w.col,w.fam,.25,false);
    for(let i=0;i<3;i++)F.box(c.x0+.4+(c.x1-c.x0-.8)*i/2,Ht-.15,c.z1+.2,.2,.2,.2,0,col('basalt',seed+i),'basalt');}
   else if(r==='mud')top=flatRoof(F,c,Ht,w.col,w.fam,seed);
   else if(r==='vault')top=vault(F,c,Ht,seed);
   else if(YFMOD_DRAW.roof&&YFMOD_DRAW.roof[r])top=YFMOD_DRAW.roof[r](F,c,Ht,{gable,flatRoof,wallCol:w.col,wallFam:w.fam,seed,sag:c===sagCell});   /* another tier's roof (59j) */
   else if(r==='earth'||r==='rock'){ /* the dugout's built front: a flat mud slab over the part that stands out of the bank (a basalt slab on a cave, 59i) */
    const kS=r==='rock'?'basalt':'turf';
    if(FR.bank)F.box((c.x0+c.x1)/2,Ht-.05,(FR.bank.z1+c.z1)/2,c.x1-c.x0+.1,.35,c.z1-FR.bank.z1+.1,0,col(kS,seed),kS);
    const d=mine.find(o=>o.door);if(d)F.archband('adobe',d.x,0,d.z+.03,0,c.x1-c.x0-.5,Ht-.2,.3,.12,w.col);top=FR.bank?FR.bank.top:Ht;}
   /* with the interiors on, a reed-mat ceiling at the wall top under a pitched, vaulted or banked roof: the roof's faces look up
      and out, so a room needs a face over it that looks down (the as-built check reads a ceiling from below) */
   if(hollow&&r!=='mud')F.box((c.x0+c.x1)/2,Ht-.08,(c.z0+c.z1)/2,c.x1-c.x0-2*c.t+.02,.06,c.z1-c.z0-2*c.t+.02,0,col('thatch',seed+7),'thatch');
   tops[c.id]={top,eave:Ht,flat:r==='mud'};}
  /* openings */
  for(const o of ops){const fn=YFMOD_DRAW.open[o.part];if(!fn)continue;const c=byId[o.cell];
   fn(F,Object.assign({},o,{t:c.t,seed:seed+o.slot.length,hollow,top:(o.storey+1)*c.h,to:hollow?'rooms':undefined}));
   if(hollow&&o.door&&o.storey===0)cut(o.slot);}
  /* the doorways between cells (59f YFMOD.links), cut in both cells' walls above: one leaf on the line the two walls share */
  for(const l of LK){const n={E:[1,0],W:[-1,0],S:[0,1],N:[0,-1]}[l.ea];
   F.door(l.x,l.z,n[0],n[1],l.w,l.y1,col('plank',seed+3),0,{noReveal:true,to:'rooms'});cut(l.id);}
  /* roof tops */
  for(const c of FR.cells){const T0=tops[c.id],keys=Object.keys(H.slots).filter(k=>k.indexOf(c.id+'.top.')===0).sort();
   const cx=(c.x0+c.x1)/2,cz=(c.z0+c.z1)/2;
   for(const k of keys){const fn=YFMOD_DRAW.top[H.slots[k]];if(!fn)continue;const hearth=!!YFMOD.PARTS[H.slots[k]].hearth;
    fn(F,{cell:c.id,x:hearth?(c.x1-c.x0>=c.z1-c.z0?c.x0+.7:cx):cx,z:hearth&&c.x1-c.x0<c.z1-c.z0?c.z0+.7:cz,top:T0.top,eave:T0.eave,flat:T0.flat,
     x0:c.x0,x1:c.x1,z0:c.z0,z1:c.z1,ladX:c.x1-.6,ladZ:c.z1+.05,seed:seed+k.length});}}
  /* annexes */
  const w0=wallOf(FR.cells[0].wall,seed);
  for(const a of YFMOD.annexes(H)){const fn=YFMOD_DRAW.ann[a.part];if(!fn)continue;
   fn(F,{r:a,site:FR.site,wallCol:w0.col,wallFam:w0.fam,seed:seed+a.slot.length,failing:failing&&a.part==='leanTo'});}
  /* the yard: a compound's walls round its yard, else a fence on the lot's line; the gate on the front */
  let gate=null;const yw=H.slots['yard.wall'];
  if(yw){const p=YFMOD.PARTS[yw],gw=(YFMOD.PARTS[H.slots['yard.gate']]||{w:1.8}).w,wc=yw==='drystone'?['basalt','basalt']:yw==='rammedWall'?['rammed','rammed']:yw==='hurdleFence'?['plank','thatch']:['timber','timber'];
   const seg=(ax,az,bx,bz)=>{const L=Math.hypot(bx-ax,bz-az);if(L<.1)return;
    if(YFMOD_DRAW.yard&&YFMOD_DRAW.yard[yw]){YFMOD_DRAW.yard[yw](F,{ax,az,bx,bz,L,p,seed});return;}   /* another tier's yard wall (59j) */
    if(yw==='abatis'){for(let s=.3;s<L;s+=.55){const f=s/L,x=ax+(bx-ax)*f,z=az+(bz-az)*f,nx=-(bz-az)/L,nz=(bx-ax)/L;
      F.rod(x,0,z,x-nx*.35,1.3,z-nz*.35,.05,col('timber',seed),'timber');}return;}
    F.box((ax+bx)/2,0,(az+bz)/2,Math.abs(bx-ax)>.01?L:p.t,p.h,Math.abs(bz-az)>.01?L:p.t,0,col(wc[1],seed),wc[0]);};
   let X0,X1,Z0,Z1;const Y=FR.yard;
   if(Y){X0=Y.x0;X1=Y.x1;Z0=Y.z0;Z1=Y.z1;
    const sideW=FR.cells.find(c=>Math.abs(c.x0-X0)<1e-6&&c.z1>Z0+1e-6),sideE=FR.cells.find(c=>Math.abs(c.x1-X1)<1e-6&&c.z1>Z0+1e-6);
    seg(X0+p.t/2,sideW?sideW.z1:Z0,X0+p.t/2,Z1);seg(X1-p.t/2,sideE?sideE.z1:Z0,X1-p.t/2,Z1);
    const backX=Math.max(...FR.cells.filter(c=>Math.abs(c.z1-Z0)<1e-6).map(c=>c.x1));if(backX<(sideE?sideE.x0:X1)-.1)seg(backX,Z0+p.t/2,sideE?sideE.x0:X1,Z0+p.t/2);}
   else{const hx=H.lot.w/2-.3,hz=H.lot.d/2-.3;X0=-hx;X1=hx;Z0=-hz;Z1=hz;seg(X0,Z0,X1,Z0);seg(X0,Z0,X0,Z1);seg(X1,Z0,X1,Z1);}
   const gm=(X0+X1)/2;seg(X0,Z1-p.t/2,gm-gw/2,Z1-p.t/2);seg(gm+gw/2,Z1-p.t/2,X1,Z1-p.t/2);
   gate={posts:[[gm-gw/2-.15,Z1-p.t/2],[gm+gw/2+.15,Z1-p.t/2]],h:Math.max(1.4,p.h+.2)};
   for(const q of gate.posts)F.box(q[0],0,q[1],.3,gate.h,.3,0,col('basalt',seed),'basalt');
   if(H.slots['yard.gate']==='parabGate')F.archband('plaster',gm,0,Z1-p.t/2,0,gw,2.8,.3,.4,col('whitewash',0));
   else F.box(gm-gw/4,.1,Z1-p.t/2,gw/2-.05,1.2,.06,.4,col('plank',seed),'plank');}
  /* the pen */
  const pen=YFMOD.penOf(H);
  if(pen)for(let i=0;i<9;i++){const a=(i+.5)*2*Math.PI/10,x=pen.cx+pen.r*Math.sin(a),z=pen.cz+pen.r*Math.cos(a);
   F.box(x,0,z,2*pen.r*Math.sin(Math.PI/10)+.05,1.0,.45,a,col('basalt',seed+i),'basalt');}
  /* dress */
  const door=ops.find(o=>o.door&&byId[o.cell].block===FR.blocks[0].id)||ops.find(o=>o.door);
  const blk=Object.assign({},FR.blocks[0]);let pn=0;
  for(const k of Object.keys(H.slots).filter(k=>/^dress\./.test(k)).sort()){const id=H.slots[k],fn=YFMOD_DRAW.dress[id];if(!fn)continue;
   fn(F,{door,block:blk,gate,seed:seed+k.length,n:id==='patch'?pn++:0,
    /* the openings on the block's front face (the patch keeps clear of them) */
    front:ops.filter(o=>o.edge==='S'&&Math.abs(o.z-blk.z1)<1e-3&&o.x>=blk.x0-1e-3&&o.x<=blk.x1+1e-3)});}
  F.ixItem=H.interior;}

 /* ---------------------------------------------------------------- defs */
 const VAR=8;
 function regDef(wealth,seedBase){const L=YFMOD.LOT[wealth];
  ASSET({key:'yu_fr_'+wealth,name:wealth==='civic'?'Yuni frontier civic building (Gaudi)':'Yuni frontier homestead ('+({poor:'claim',middle:'homestead',rich:'big house'})[wealth]+')',
   family:'frontier',types:wealth==='civic'?['civic']:['dwelling-single'],districts:[],
   wealth:wealth==='poor'?[0,.3]:wealth==='rich'?[.6,1]:[.25,.65],w:L[0],d:L[1],h:wealth==='poor'?5:wealth==='middle'?7:8,variants:VAR,
   build:function(F){const v=F.variant|0,seed=KMODHOUSE.seedFor(seedBase,v,0),o={wealth,seed,id:'yu_fr_'+wealth+'#'+v};
    if(wealth==='civic')o.building=YFMOD.CIVIC[v%YFMOD.CIVIC.length];
    else o.occupant=YFMOD.OCC[v%(wealth==='rich'?4:5)];
    const H=YFMOD.house(o),ix=typeof YFF!=='undefined'&&YFF&&YFF.useInteriors;if(ix)F.hollow=true;
    yfmodDraw(F,H);if(ix)YFF.house(F,H);}});}
 if(typeof ASSET==='function'){regDef('poor',591101);regDef('middle',591201);regDef('rich',591301);regDef('civic',591401);}
 if(typeof globalThis!=='undefined')globalThis.yfmodDraw=yfmodDraw;
})();
