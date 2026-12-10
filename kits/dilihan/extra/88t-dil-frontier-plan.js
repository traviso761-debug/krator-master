/* ================================================================= DILIHAN FRONTIER: the planner (DLFPLAN), record to primitives
   [G data]: plain records in, plain primitives out (kits/north-basin/src/40-nb-hulk-record.js, NBHULK.P); no three.js, no DOM.
   kits/dilihan/PLAN-FRONTIER.md step D1. DLFPLAN.plan(H) lays out one DLFMOD house (88s) as primitives in its lot's frame:
   the lot centred on the origin, +z the front (the record's S edge), y up from the ground. 88u draws them on the sheet; a Godot
   importer can read the same list.

   D1 draws the cells as solid masses (their rooms are D3), every part of the record (the hull is NBHULK's stand-in until D2),
   the yard on the lot's edges and the annexes stacked in the lot's east strip (DLFMOD.ANNEX). Every part has a planner entry
   (DLFPLAN.PARTS), which tests/test-frontier-draw.js checks over the record's seeds.

   DLFPLAN.plan(H, {hollow}) -> {prims, lot:{x0,x1,z0,z1}, tris, leaves, origin: the frame's offset in the lot, hollow, cuts: the doorways cut, [x, z]}   leaves: the door leaves among prims (p.leaf), for a host with core/door     DLFPLAN.WALL_FAMILY, DLFPLAN.PARTS (the entries by part) */
const DLFPLAN=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const DM=typeof DLFMOD!=='undefined'?DLFMOD:require('./88s-dil-frontier-record.js');
 const P=NB.P,PI=Math.PI;
 const u=(H,name)=>NB.u(H.seed,name,0);
 /* the wall part's family and the colour of its mud plaster or brick */
 const WALL_FAMILY={mud:'adobe',fired:'brick',bandedFired:'brick',clinker:'clinker',reed:'reed',plate:'salvage'};
 const FACE={S:{ry:0},N:{ry:PI},E:{ry:PI/2},W:{ry:-PI/2}};
 const OPEN_DOOR={poplarLintel:1,brickArch:1,curtain:1,barred:1,zaguan:1,plateLeaf:1,hatch:1};

 /* a wall face of a cell (or the hull): its centre foot and outward turn */
 function face(H,id,edge){
  const F=H.frame;let x,z,sx,sz;
  if(id==='hull'){x=F.hull.x;z=F.hull.z;sx=F.hull.len;sz=F.hull.beam;}else{const c=F.cells.find(q=>q.id===id);x=c.x;z=c.z;sx=c.sx;sz=c.sz;}
  const o={S:[x,z+sz/2,sx],N:[x,z-sz/2,sx],E:[x+sx/2,z,sz],W:[x-sx/2,z,sz]}[edge];
  return{x:o[0],z:o[1],len:o[2],ry:FACE[edge].ry};
 }
 /* the place of opening i on a face: the door left of centre, a window right */
 function opening(H,key){const a=key.split('.'),f=face(H,a[0],a[1]),i=+a[2],lx=(i===0?-.18:.22)*f.len;
  const hull=a[0]==='hull',[x,z]=P.at(f.x,f.z,lx,hull?-.04:.01,f.ry);return{x,y:hull?HULL_SILL+(H.frame.hull.keelGap==null?0:H.frame.hull.keelGap):0,z,ry:f.ry,len:f.len};}
 let HOLLOW=false;   /* set while plan() lays out a hollow house: the parts that would cross a room draw round it */
 /* a band round a cell, outside its walls (a solid slab through it would cross the rooms) */
 const ring=(m,c,y,h,e)=>[P.box(m,c.x,y,c.z+c.sz/2+e/2,c.sx+2*e,h,e,0),P.box(m,c.x,y,c.z-c.sz/2-e/2,c.sx+2*e,h,e,0),
  P.box(m,c.x+c.sx/2+e/2,y,c.z,e,h,c.sz,0),P.box(m,c.x-c.sx/2-e/2,y,c.z,e,h,c.sz,0)];
 const HULL_SILL=1.0;   /* a door cut in the plating stands above the bilge's turn, reached by steps */
 const cellH=(H,c)=>DM.WEALTH_M[H.wealth].h*(c.storeys==null?1:c.storeys);

 /* ---- the gaps a hollow wall leaves for its openings (u along the face from its centre, y from the ground) */
 const GAP_DOOR={zaguan:[1.5,2.5],brickArch:[.96,2.1],rampCut:[1.2,2.2]};
 const GAP_WIN={slit:[.22,0,.6],jaliMud:[.8,0,.8],jaliGypsum:[.8,0,.9],porthole:[.5,.05,.55],plateShutter:[.6,0,.6],gunPort:[.55,.2,.62],louver:[.8,0,1.1]};
 function gaps(H,id,edge){const out=[];
  for(let i=0;i<4;i++){const k=id+'.'+edge+'.'+i,p=H.slots[k];if(!p)continue;const o=opening(H,k),f=face(H,id,edge);
   const u=edge==='S'?o.x-f.x:edge==='N'?f.x-o.x:edge==='E'?f.z-o.z:o.z-f.z;
   if(OPEN_DOOR[p]||GAP_DOOR[p]){const g=GAP_DOOR[p]||[.9,2.0];out.push({u0:u-g[0]/2,u1:u+g[0]/2,y0:-1,y1:o.y+g[1],door:1,at:[o.x,o.z]});}
   else if(GAP_WIN[p]){const g=GAP_WIN[p],y0=o.y+H.style.sill+g[1];out.push({u0:u-g[0]/2,u1:u+g[0]/2,y0,y1:y0+g[2]});}}
  return out;}
 /* a hollow face: the wall's pieces round its gaps (len along the face, from y0 to y1, t thick, set in from the face) */
 function wallFace(fam,c,edge,y0,y1,t,G,out){
  const along=edge==='S'||edge==='N',len=along?c.sx:c.sz-2*t,sg=edge==='S'||edge==='E'?1:-1;
  const put=(a,b,ya,yb)=>{if(b-a<.04||yb-ya<.04)return;const m=(a+b)/2;
   if(along)out.push(P.box(fam,c.x+(edge==='S'?m:-m),ya,c.z+sg*(c.sz/2-t/2),b-a,yb-ya,t,0));
   else out.push(P.box(fam,c.x+sg*(c.sx/2-t/2),ya,c.z+(edge==='E'?-m:m),t,yb-ya,b-a,0));};
  let u=-len/2;
  for(const g of G.slice().sort((p,q)=>p.u0-q.u0)){const a=Math.max(-len/2,g.u0),b=Math.min(len/2,g.u1);if(b<=u)continue;
   put(u,a,y0,y1);put(a,b,y0,Math.max(y0,g.y0));put(a,b,Math.min(y1,g.y1),y1);u=b;}
  put(u,len/2,y0,y1);}

 /* ---- the cells: plinth, mass (or, hollow, four walls round the record's rooms), cornice */
 function cells(H,out,hollow){
  for(const c of H.frame.cells){
   const wall=H.slots[c.id+'.wall'],fam=WALL_FAMILY[wall]||'adobe',h=cellH(H,c),masonry=wall!=='reed'&&wall!=='plate';
   if(masonry)out.push(P.box('clinker',c.x,0,c.z,c.sx+.16,.3,c.sz+.16,0));
   if(hollow){const t=hollow.wall(c.id);for(const e of['S','N','E','W']){const G=gaps(H,c.id,e);for(const g of G)if(g.door)hollow.cuts.push(g.at);wallFace(fam,c,e,masonry?.3:0,h,t,G,out);}
    if(!masonry)out.push(P.box('poplar',c.x,0,c.z,c.sx-2*t,.06,c.sz-2*t,0));}
   else out.push(P.box(fam,c.x,masonry?.3:0,c.z,c.sx,h-(masonry?.3:0),c.sz,0));
   if(wall==='bandedFired')for(const y of[h*.4,h*.75])out.push(...(hollow?ring('ochre',c,Math.max(y,2.6+(y>h*.5?.4:0)),.24,.03):[P.box('ochre',c.x,y,c.z,c.sx+.02,.24,c.sz+.02,0)]));
   if(wall==='reed'||wall==='plate')for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]])out.push(P.box('poplar',c.x+dx*c.sx/2,0,c.z+dz*c.sz/2,.14,h+.1,.14,0));
   if(c.storeys>1)for(let s=1;s<c.storeys;s++){const y=DM.WEALTH_M[H.wealth].h*s-.1;
    if(!hollow)out.push(P.box('poplar',c.x,y,c.z,c.sx+.12,.14,c.sz+.12,0));
    else out.push(P.box('poplar',c.x,y,c.z+c.sz/2+.03,c.sx+.12,.14,.06,0),P.box('poplar',c.x,y,c.z-c.sz/2-.03,c.sx+.12,.14,.06,0),
     P.box('poplar',c.x+c.sx/2+.03,y,c.z,.06,.14,c.sz,0),P.box('poplar',c.x-c.sx/2-.03,y,c.z,.06,.14,c.sz,0));}
  }
 }
 /* ---- the roofs */
 const ROOF={
  vault(H,c,h,out){const along=c.sx>=c.sz,L=Math.max(c.sx,c.sz)+.1,S=Math.min(c.sx,c.sz)+.1;
   out.push(P.vault('adobe',c.x,h,c.z,L,S*.5,S,along?0:PI/2));if(HOLLOW)out.push(P.box('plaster',c.x,h,c.z,c.sx,.04,c.sz,0));},   /* hollow: the room's plastered ceiling at the spring */
  dome(H,c,h,out){const D=Math.max(c.sx,c.sz)+.1;out.push(P.box('adobe',c.x,h,c.z,c.sx+.1,.25,c.sz+.1,0),P.dome('adobe',c.x,h+.25,c.z,D,D*.5));},
  domeBanded(H,c,h,out){const D=Math.max(c.sx,c.sz)+.1;
   out.push(P.box('brick',c.x,h,c.z,c.sx+.1,.35,c.sz+.1,0),P.dome('brick',c.x,h+.35,c.z,D,D*.5),P.dome('plaster',c.x,h+.35+D*.5-.28,c.z,D*.3,.3));},
  flatReed(H,c,h,out){out.push(P.box('poplar',c.x,h,c.z,c.sx+.5,.12,c.sz+.5,0),P.box('reed',c.x,h+.12,c.z,c.sx+.4,.06,c.sz+.4,0),
   P.box('adobe',c.x,h+.18,c.z,c.sx+.3,.14,c.sz+.3,0));},
  plateLean(H,c,h,out){if(HOLLOW)out.push(P.box('poplar',c.x,h,c.z,c.sx,.06,c.sz,0));out.push(...NB.part('plateLean',{at:{x:c.x,y:h,z:c.z+c.sz/2,ry:0},w:c.sx,d:c.sz,h:.5}));},
  tile(H,c,h,out){out.push(P.box('timber',c.x,h,c.z,c.sx+.2,.16,c.sz+.2,0),P.hip('terracotta',c.x,h+.16,c.z,c.sx+.6,Math.min(c.sx,c.sz)*.45,c.sz+.6,0));}
 };
 /* the top of a cell's roof */
 const roofTop=(H,c)=>{const r=H.slots[c.id+'.roof'],h=cellH(H,c),S=Math.min(c.sx,c.sz),D=Math.max(c.sx,c.sz);
  return r==='vault'?h+S*.5:r==='dome'?h+.25+D*.5:r==='domeBanded'?h+.35+D*.5:r==='flatReed'?h+.32:r==='tile'?h+.16+S*.45:h+.5;};

 /* ---- the openings: at {x,z,ry} the face's foot */
 const OPEN={
  poplarLintel(H,a,out){out.push(P.box('dark',a.x,a.y,a.z,.9,2.0,.08,a.ry),P.box('poplar',a.x,a.y+2.0,a.z,1.4,.18,.22,a.ry),
   P.box('timber',...pt(a,0,.05),.82,1.94,.04,a.ry,{leaf:1}));},
  brickArch(H,a,out){out.push(P.box('dark',a.x,a.y,a.z,.96,2.1,.08,a.ry));
   for(const s of[-1,1])out.push(P.box('brick',...pt(a,s*.6,.06),.24,2.1,.14,a.ry));
   out.push(P.vault('brick',...ptY(a,0,.06,2.1),.14,.36,1.44,a.ry+PI/2),P.box('timber',...pt(a,0,.05),.86,2.0,.04,a.ry,{leaf:1}));},
  curtain(H,a,out){out.push(P.box('dark',a.x,a.y,a.z,.9,1.9,.06,a.ry),HOLLOW?P.box('tarp',...pt(a,-.5,.08),.22,1.85,.08,a.ry,{c:'#a08a64'}):P.box('tarp',...pt(a,0,.06),.95,1.85,.03,a.ry,{c:'#a08a64'}),
   P.box('poplar',...ptY(a,0,.08,1.85),1.1,.06,.06,a.ry));},
  barred(H,a,out){out.push(P.box('dark',a.x,a.y,a.z,.92,2.0,.08,a.ry),P.box('timber',...pt(a,0,.05),.86,1.96,.06,a.ry,{leaf:1}));
   for(const y of[.5,1.0,1.5])out.push(P.box('salvage',...ptY(a,0,.1,y),.98,.06,.04,a.ry,{c:'#3a3430'}));
   out.push(HOLLOW?P.box('poplar',...ptY(a,-.75,.14,0),.14,1.3,.12,a.ry):P.box('poplar',...ptY(a,0,.14,1.2),1.3,.14,.12,a.ry));},   /* the bar across, or stood by the door */
  zaguan(H,a,out){out.push(P.box('dark',a.x,a.y,a.z,1.6,2.6,.08,a.ry),P.box('timber',...pt(a,0,.05),1.52,2.2,.06,a.ry,{leaf:1}),
   P.jali('plaster',...ptY(a,0,.06,2.2),1.5,.4,a.ry));
   for(const s of[-1,1])out.push(P.box('brick',...pt(a,s*.95,.08),.34,2.9,.2,a.ry));},
  plateLeaf(H,a,out){out.push(...NB.part('plateLeaf',{at:{x:a.x,y:a.y,z:a.z,ry:a.ry}}));},
  hatch(H,a,out){out.push(...NB.part('hatch',{at:{x:a.x,y:a.y,z:a.z,ry:a.ry}}));},
  rampCut(H,a,out){/* cut low in the plating: the opening from the ground, a plate ramp out to the yard */
   out.push(P.box('dark',a.x,0,a.z,1.2,2.2,.1,a.ry),P.box('salvage',...ptY(a,0,.9,0),1.2,.05,1.9,a.ry,{rx:-.12,c:'#6a5244'}));},
  /* windows: at the sill */
  slit(H,a,out){out.push(P.box('dark',a.x,a.y+H.style.sill,a.z,.22,.6,.08,a.ry),P.box('poplar',...ptY(a,0,.05,H.style.sill+.6),.5,.1,.1,a.ry));},
  jaliMud(H,a,out){out.push(P.jali('adobe',a.x,a.y+H.style.sill,a.z,.8,.8,a.ry));},
  jaliGypsum(H,a,out){out.push(P.jali('plaster',a.x,a.y+H.style.sill,a.z,.8,.9,a.ry),P.box('plaster',...ptY(a,0,.04,H.style.sill-.08),1.0,.08,.12,a.ry));},
  porthole(H,a,out){out.push(...NB.part('porthole',{at:{x:a.x,y:a.y+H.style.sill+.3,z:a.z,ry:a.ry}}));},
  plateShutter(H,a,out){out.push(...NB.part('plateShutter',{at:{x:a.x,y:a.y+H.style.sill,z:a.z,ry:a.ry},w:.6,h:.6}));},
  gunPort(H,a,out){out.push(P.box('dark',a.x,a.y+H.style.sill+.2,a.z,.55,.42,.08,a.ry),
   P.box('salvage',...ptY(a,0,.12,H.style.sill+.62),.6,.04,.5,a.ry,{rx:-.7,c:'#5a4a40'}));},
  louver(H,a,out){out.push(P.box('glass',a.x,a.y+H.style.sill,a.z,.8,1.1,.06,a.ry),P.box('timber',...ptY(a,0,.06,H.style.sill-.05),1.0,1.2,.04,a.ry),
   P.box('brick',...ptY(a,0,.06,H.style.sill+1.15),1.1,.18,.14,a.ry));}
 };
 function pt(a,lx,lz){const [x,z]=P.at(a.x,a.z,lx,lz,a.ry);return[x,a.y==null?0:a.y,z];}
 function ptY(a,lx,lz,y){const [x,z]=P.at(a.x,a.z,lx,lz,a.ry);return[x,y+(a.y==null?0:a.y),z];}

 /* ---- the roof tops: at the cell's crown */
 const TOP={
  vent(H,c,y,out){out.push(P.cyl('terracotta',c.x+c.sx*.2,y-.1,c.z,.3,.4,0));},
  chimney(H,c,y,out){out.push(P.box('brick',c.x-c.sx*.25,y-.3,c.z,.5,1.2,.5,0),P.box('brick',c.x-c.sx*.25,y+.9,c.z,.62,.1,.62,0));},
  clusterChimney(H,c,y,out){for(const dx of[-.3,0,.3])out.push(P.cyl('brick',c.x-c.sx*.25+dx,y-.3,c.z,.3,1.6,0));
   out.push(P.box('brick',c.x-c.sx*.25,y+1.3,c.z,1.1,.12,.5,0));},
  funnelChimney(H,c,y,out){out.push(...NB.part('funnelChimney',{at:{x:c.x-c.sx*.25,y:y-.3,z:c.z,ry:0},h:2.2}));},
  ladder(H,c,y,out){const h=cellH(H,c)+.32,x=c.x+c.sx/2+.12,z=c.z-c.sz*.3;   /* clear of an east door (at +0.18 of the face) */
   for(const s of[-1,1])out.push(P.box('poplar',x,0,z+s*.22,.06,h+.8,.06,0));
   for(let r=.3;r<h;r+=.35)out.push(P.box('poplar',x,r,z,.05,.04,.5,0));},
  malqaf(H,c,y,out){out.push(P.windCatcher('brick',c.x,y-.4,c.z,1.2,3.0,1.2,0));},
  pennant(H,c,y,out){for(const s of[-1,1]){out.push(P.box('poplar',c.x+s*c.sx*.3,y-.2,c.z,.06,2.6,.06,0),
   P.box('orange',c.x+s*c.sx*.3+.35,y+1.7,c.z,.7,.5,.02,0));}}
 };

 /* ---- the yard: an edge of the lot, its stretch and turn (inward +z) */
 function edge(L,e){return e==='S'?{x:(L.x0+L.x1)/2,z:L.z1,len:L.x1-L.x0,ry:PI}:e==='N'?{x:(L.x0+L.x1)/2,z:L.z0,len:L.x1-L.x0,ry:0}
  :e==='E'?{x:L.x1,z:(L.z0+L.z1)/2,len:L.z1-L.z0,ry:-PI/2}:{x:L.x0,z:(L.z0+L.z1)/2,len:L.z1-L.z0,ry:PI/2};}
 const YARD={
  mudWall(H,e,out){out.push(P.box('adobe',e.x,0,e.z,e.len,1.7,.45,e.ry),P.box('adobe',e.x,1.7,e.z,e.len+.1,.1,.55,e.ry));},
  reedFence(H,e,out){out.push(P.box('reed',e.x,0,e.z,e.len,1.6,.14,e.ry));
   const n=Math.max(2,Math.round(e.len/2));for(let i=0;i<=n;i++)out.push(P.box('poplar',...pt(e,-e.len/2+i*e.len/n,0),.1,1.8,.1,e.ry));},
  plateFence(H,e,out){out.push(...NB.part('plateFence',{at:{x:e.x,y:0,z:e.z,ry:e.ry},w:e.len}));},
  platePalisade(H,e,out){out.push(...NB.part('platePalisade',{at:{x:e.x,y:0,z:e.z,ry:e.ry},w:e.len}));},
  gate(H,e,out){for(const s of[-1,1])out.push(P.box('brick',...pt(e,s*.85,0),.5,2.4,.5,e.ry));
   out.push(P.vault('brick',...ptY(e,0,0,2.2),.5,.5,1.7,e.ry+PI/2),P.box('timber',...pt(e,0,0),1.2,1.9,.08,e.ry));}
 };

 /* ---- the annex strip: the annexes and the pen stacked along the lot's east side, back to front */
 const ANN_D={leanTo:2.4,byre:3.0,granary:2.4,clamp:3.0,salvageYard:3.0,wheelhouse:2.4,pen:2.4,tollHouse:2.4,still:2.4,cuttingShed:3.0};
 const ANN={
  leanTo(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]])out.push(P.box('poplar',b.x+dx*(b.w/2-.1),0,b.z+dz*(b.d/2-.1),.12,dz<0?2.4:2.0,.12,0));
   out.push(P.box('reed',b.x,2.2,b.z,b.w+.2,.1,b.d+.2,0,{rx:-.17}));},
  byre(H,b,out){out.push(P.box('adobe',b.x,0,b.z,b.w,1.9,b.d,0),P.vault('adobe',b.x,1.9,b.z,b.d+.05,b.w*.45,b.w+.05,PI/2),
   P.box('dark',b.x,0,b.z+b.d/2+.01,1.0,1.5,.06,0));},
  granary(H,b,out){const D=Math.min(b.w,b.d)*.85;out.push(P.box('clinker',b.x,0,b.z,D+.2,.6,D+.2,0),P.cyl('adobe',b.x,.6,b.z,D,1.2,0),
   P.dome('adobe',b.x,1.8,b.z,D,D*.55),P.box('dark',b.x,1.2,b.z+D/2,.5,.5,.06,0));},
  clamp(H,b,out){out.push(P.box('clinker',b.x,0,b.z,b.w,.9,b.d,0),P.box('brick',b.x,.9,b.z,b.w-.5,.7,b.d-.5,0),P.box('adobe',b.x,1.6,b.z,b.w-1.0,.3,b.d-1.0,0),
   P.box('dark',b.x,0,b.z+b.d/2+.01,.6,.5,.06,0));},
  salvageYard(H,b,out){for(let i=0;i<3;i++)out.push(P.box('salvage',b.x-b.w*.25,i*.12,b.z-b.d*.2,b.w*.45,.1,b.d*.5,i*.2,{c:i%2?'#7a4a34':'#8a6048'}));
   out.push(P.box('timber',b.x+b.w*.2,0,b.z+b.d*.15,1.4,.8,.7,0),P.box('poplar',b.x+b.w*.3,0,b.z-b.d*.3,.14,3.0,.14,0),
    P.box('poplar',b.x+b.w*.3,3.0,b.z-b.d*.3,.1,.1,1.4,0),P.cyl('salvage',b.x+b.w*.3,0,b.z+b.d*.35,.6,.7,0));},
  wheelhouse(H,b,out){out.push(...NB.part('wheelhouse',{at:{x:b.x,y:0,z:b.z,ry:0},w:b.w-.3,d:b.d-.3}));},
  tollHouse(H,b,out){out.push(...NB.part('wheelhouse',{at:{x:b.x,y:0,z:b.z,ry:0},w:b.w-.4,d:b.d-.4}),
   P.box('poplar',b.x-b.w/2,0,b.z+b.d/2+.3,.16,1.1,.16,0),P.box('poplar',b.x,1.0,b.z+b.d/2+.3,b.w,.1,.1,0,{c:'#2a2422'}));},
  still(H,b,out){out.push(P.box('timber',b.x,0,b.z,b.w*.7,.8,b.d*.5,0),P.cyl('brass',b.x-.3,.8,b.z,.8,.9,0,{c:'#b06a3a'}),
   P.dome('brass',b.x-.3,1.7,b.z,.8,.4,{c:'#b06a3a'}),P.cyl('brass',b.x+.4,.8,b.z,.12,1.1,0,{rx:.6,c:'#b06a3a'}),P.cyl('timber',b.x+.7,0,b.z+.4,.6,.8,0));},
  cuttingShed(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]])out.push(P.box('poplar',b.x+dx*(b.w/2-.1),0,b.z+dz*(b.d/2-.1),.12,2.4,.12,0));
   out.push(...NB.part('plateLean',{at:{x:b.x,y:2.2,z:b.z+b.d/2,ry:0},w:b.w,d:b.d,h:.4}),
    P.box('salvage',b.x,0,b.z,b.w*.6,.5,b.d*.5,.3,{c:'#7a4a34'}),P.box('timber',b.x+b.w*.25,0,b.z-b.d*.25,1.0,.8,.6,0));},
  pen(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1],[0,-1],[0,1]])out.push(P.box('poplar',b.x+dx*(b.w/2-.06),0,b.z+dz*(b.d/2-.06),.1,1.2,.1,0));
   for(const y of[.45,.95]){out.push(P.box('poplar',b.x,y,b.z-b.d/2+.06,b.w,.06,.06,0),P.box('poplar',b.x,y,b.z+b.d/2-.06,b.w,.06,.06,0),
    P.box('poplar',b.x+b.w/2-.06,y,b.z,.06,.06,b.d,0));}}
 };

 /* ---- cooling, water, dress: in the front strip, by the door */
 const COOL={
  zeer(H,a,out){for(const [dx,dz,s] of[[0,0,1],[.5,.1,.8],[.2,.5,.9]])out.push(P.cyl('terracotta',a.x+dx,0,a.z+dz,.45*s,.6*s,0));},
  cistern(H,a,out){out.push(P.vault('adobe',a.x,0,a.z,1.6,.6,1.2,0),P.cyl('adobe',a.x+.6,0,a.z+.4,.6,.7,0),
   P.box('poplar',a.x+.6,.7,a.z+.4,.06,.8,.06,0),P.cyl('timber',a.x+.6,1.0,a.z+.4,.25,.25,0));},
  jaliYard(H,a,out){out.push(P.jali('adobe',a.x,0,a.z,2.4,1.8,0),P.box('adobe',a.x,0,a.z,2.6,.2,.3,0));},
  sail(H,a,out){out.push(P.box('poplar',a.x-1.3,0,a.z,.08,2.5,.08,0),P.box('poplar',a.x+1.3,0,a.z,.08,2.5,.08,0),
   P.box('orange',a.x,2.4,a.z-(HOLLOW?0:.6),2.8,.02,2.0,0,{rx:.12}));},
  windwell(H,a,out){out.push(P.box('plaster',a.x,0,a.z,1.6,.5,1.6,0),P.windCatcher('brick',a.x,.5,a.z,1.0,3.2,1.0,0));}
 };
 const DRESS={
  dungStack(H,a,out){out.push(P.box('dung',a.x,0,a.z,1.0,.9,.7,0),P.box('dung',a.x,.9,a.z,.8,.3,.5,0));},
  gypsumBand(H,a,out){const c=H.frame.cells.find(q=>q.id==='c0')||H.frame.cells[0];if(!c)return;const h=cellH(H,c);
   out.push(...(HOLLOW?ring('plaster',c,h-.35,.16,.04):[P.box('plaster',c.x,h-.35,c.z,c.sx+.06,.16,c.sz+.06,0)]));},
  sunDisc(H,a,out){out.push(P.cyl('orange',a.x,(a.y==null?0:a.y)+2.3,a.z,.4,.04,a.ry,{rx:PI/2}));},
  patch(H,a,out){out.push(P.box(WALL_FAMILY[H.style.wallAlt]||'clinker',a.x+.9,.6,a.z,.9,.7,.04,a.ry));},
  ensign(H,a,out){const [x,z]=P.at(a.x,a.z,.7,.25,a.ry),y=a.y==null?0:a.y;
   out.push(P.box('poplar',x,y,z,.07,3.4,.07,0),P.box('tarp',x+.45*Math.cos(a.ry),y+2.7,z-.45*Math.sin(a.ry),.9,.6,.02,a.ry,{c:'#2c1c1a'}));},
  rankLamps(H,a,out){const y=a.y==null?0:a.y;for(const lx of[-.75,-1.0,-1.25]){const [x,z]=P.at(a.x,a.z,lx,.12,a.ry);
   out.push(P.cyl('glass',x,y+2.3,z,.14,.22,0,{c:'#ffb050'}));}},
  nameBoard(H,a,out){const F=H.frame;if(!F.hull)return;out.push(P.box('timber',F.hull.x,F.hull.depth*.7,F.hull.z+F.hull.beam/2*.9+.05,2.0,.4,.04,0,{c:'#d8cfbe'}));},
  boardingNet(H,a,out){const F=H.frame;if(!F.hull)return;out.push(P.box('wattle',F.hull.x+F.hull.len*.25,.6,F.hull.z+F.hull.beam/2*.9+.08,3.0,F.hull.depth-.8,.04,0,{c:'#6a5a40'}));},
  bellPost(H,a,out){out.push(P.box('poplar',a.x+1.4,0,a.z+.8,.14,2.6,.14,0),P.box('poplar',a.x+1.4,2.6,a.z+.8,.9,.12,.12,0),P.dome('brass',a.x+1.75,2.1,a.z+.8,.4,.45));},
  rustVine(H,a,out){out.push(P.box('vine',a.x-.8,0,a.z,.9,1.8,.06,a.ry),P.box('vine',a.x-.5,1.6,a.z,.5,.5,.06,a.ry));}
 };

 /* every part's planner entry (the test checks the record's parts against it) */
 const PARTS={};
 for(const [tab,why] of[[ROOF,'roof'],[OPEN,'opening'],[TOP,'top'],[YARD,'yard'],[ANN,'annex'],[COOL,'cool'],[DRESS,'dress']])for(const k in tab)PARTS[k]=why;
 PARTS.hullSection='hull';
 for(const k of['mud','fired','bandedFired','clinker','reed','plate'])PARTS[k]='wall';

 /* o.hollow (D3 drawn, 2026-12-10): the cells as four walls round the interior's rooms, cut at their doors and windows, and the
    hull's plating cut at its door, a board floor in its hold; the doorways and windows then have no dark plate, so the room
    shows through. The record's interior (H.interior) gives each wall's thickness. */
 function plan(H,o){o=o||{};
  const F=H.frame,M=DM.WEALTH_M[H.wealth],ex=DM.extents(F),out=[];
  const L={x0:ex.x0-M.side,z0:ex.z0-M.back};L.x1=L.x0+H.lot.w;L.z1=L.z0+H.lot.d;
  const bodies=o.hollow&&H.interior?H.interior.bodies:null;
  const hollow=bodies?{wall:id=>{const b=bodies.find(q=>q.id===id);return b?b.wall:.3;},cuts:[]}:null;
  HOLLOW=!!hollow;cells(H,out,hollow);
  if(F.hull){const endWall=H.wealth==='rich'?'brick':'adobe',hull=Object.assign({},F.hull);
   if(hollow){const dk=Object.keys(H.slots).filter(k=>/^hull\.[SN]\.\d$/.test(k)&&(OPEN_DOOR[H.slots[k]]||GAP_DOOR[H.slots[k]]));
    hull.holes=dk.map(k=>{const p=H.slots[k],op=opening(H,k),g=GAP_DOOR[p]||[.9,2.0],sd=k.split('.')[1]==='S'?1:-1,cx=(op.x-F.hull.x)/F.hull.len;
     hollow.cuts.push([op.x,op.z]);return{sd,x0:Math.round((cx-g[0]/2/F.hull.len)*1e4)/1e4,x1:Math.round((cx+g[0]/2/F.hull.len)*1e4)/1e4,y0:HULL_SILL,y1:Math.min(F.hull.depth-.2,HULL_SILL+g[1])};});
    const g=F.hull.keelGap==null?0:F.hull.keelGap,hb=bodies.find(b=>b.id==='hull'),top=hb?hb.y+hb.levels[0].h:g+F.hull.depth-.2;
    out.push(P.box('timber',F.hull.x,g+.94,F.hull.z,F.hull.len-.2,.06,F.hull.beam*.82,0),   /* the hold's board floor and its ceiling under the deck */
     P.box('timber',F.hull.x,Math.min(g+F.hull.depth-.12,top),F.hull.z,F.hull.len-.2,.06,F.hull.beam*.82,0));}
   out.push(...NB.part('hullSection',{at:{x:F.hull.x,y:0,z:F.hull.z,ry:0},hull,endWall}));}
  for(const c of F.cells){const r=H.slots[c.id+'.roof'];if(ROOF[r])ROOF[r](H,c,cellH(H,c),out);}
  const keys=Object.keys(H.slots).sort();
  for(const k of keys){const p=H.slots[k],a=k.split('.');
   if(OPEN[p]&&a.length===3&&FACE[a[1]]){const o=opening(H,k),n0=out.length;OPEN[p](H,o,out);
    if(hollow&&(a[0]!=='hull'||OPEN_DOOR[p]||GAP_DOOR[p])){/* through a hollow wall: no dark plate, a lattice with no backing */
     for(let i=out.length-1;i>=n0;i--){if(out[i].m==='dark')out.splice(i,1);else if(out[i].k==='jali')out[i].open=1;}}
    if(a[0]==='hull'&&OPEN_DOOR[p]){/* steps up to a door in the plating */
     const n=Math.round(o.y/.25);for(let s2=0;s2<n;s2++)out.push(P.box('timber',...ptY(o,0,.35+(n-1-s2)*.3,0),1.0,(s2+1)*o.y/n,.3,o.ry));}}
   else if(TOP[p]&&a[1]==='top'){const c=F.cells.find(q=>q.id===a[0]);if(c)TOP[p](H,c,roofTop(H,c),out);}}
  /* the yard's edges: the walls and fences each take their whole edge less a gate's gap (D1: a gate stands in front) */
  for(const k of keys){const a=k.split('.');if(a[0]!=='yard'||!YARD[H.slots[k]])continue;YARD[H.slots[k]](H,edge(L,a[1]),out);}
  /* the annex strip */
  const strip=keys.filter(k=>k.startsWith('ann.')).map(k=>H.slots[k]).concat(keys.filter(k=>H.slots[k]==='pen').map(()=>'pen'));
  if(strip.length){const x0=ex.x1+M.side*.5,x1=L.x1-.4,w=Math.min(3.0,x1-x0),cx=(x0+x1)/2;
   const want=strip.reduce((t,p)=>t+ANN_D[p]+.3,.3),k=Math.min(1,(L.z1-L.z0-.8)/want);let z=L.z0+.4+.3*k;
   for(const p of strip){const d=ANN_D[p]*k;ANN[p](H,{x:cx,z:z+d/2,w,d},out);z+=d+.3*k;}}
  /* the front strip: water and cooling by the door, the fuel stack at the west end */
  const door=keys.find(k=>OPEN[H.slots[k]]&&/\.S\.0$/.test(k))||keys.find(k=>OPEN[H.slots[k]]);
  const da=door?opening(H,door):{x:0,z:ex.z1,ry:0};
  const fz=ex.z1+M.front*.5;let cx=Math.max(L.x0+1.2,da.x+1.2);
  for(const k of keys.filter(k=>k.startsWith('cool.'))){const p=H.slots[k];
   const ct=F.court&&(p==='windwell'||p==='jaliYard')?{x:F.court.x,z:F.court.z}:{x:Math.min(cx,ex.x1-.6),z:F.court?F.court.z+F.court.sz/2-1.2:fz};
   COOL[p](H,ct,out);if(!F.court||ct.z!==F.court.z)cx+=p==='jaliYard'||p==='sail'?3.0:1.6;}
  for(const k of keys.filter(k=>k.startsWith('dress.'))){const p=H.slots[k];
   const at=p==='dungStack'?{x:L.x0+1.2,z:fz,ry:0}:p==='rustVine'&&F.hull?{x:F.hull.x-F.hull.len/2-.03,z:F.hull.z+.8,ry:-PI/2}:{x:da.x,y:da.y,z:da.z+.04,ry:da.ry};
   DRESS[p](H,at,out);}
  /* the lot centred on the origin */
  const ox=-(L.x0+L.x1)/2,oz=-(L.z0+L.z1)/2;
  for(const p of out){p.x=Math.round((p.x+ox)*1000)/1000;p.z=Math.round((p.z+oz)*1000)/1000;}
  const cuts=hollow?hollow.cuts.map(c=>[Math.round((c[0]+ox)*1000)/1000,Math.round((c[1]+oz)*1000)/1000]):[];
  const lot={x0:L.x0+ox,x1:L.x1+ox,z0:L.z0+oz,z1:L.z1+oz};HOLLOW=false;
  return{prims:out,lot,tris:NB.tris(out),leaves:out.filter(p=>p.leaf),origin:[Math.round(ox*1000)/1000,Math.round(oz*1000)/1000],hollow:!!hollow,cuts};
 }
 return{plan,PARTS,WALL_FAMILY};
})();
if(typeof module!=='undefined')module.exports=DLFPLAN;
