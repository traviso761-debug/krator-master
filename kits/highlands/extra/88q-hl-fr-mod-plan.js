/* ================================================================= HIGHLANDS FRONTIER: the planner (HLFRPLAN), record to primitives
   [G data]: plain records in, plain primitives out (kits/north-basin/src/40-nb-hulk-record.js, NBHULK.P); no three.js, no DOM.
   kits/highlands/PLAN-FRONTIER.md step HF1. HLFRPLAN.plan(H) lays out one HLFR_MOD house (88p) as primitives in its lot's frame:
   the lot centred on the origin, +z the front (the record's S edges), y up from the ground. 88r draws them on the frontier
   page; a Godot importer can read the same list.

   The cells are solid masses in HF1 (their rooms are HF2). A run of cells in one row under one pitched roof part takes one
   roof: a gable (sod, shingle) or a hip (reed thatch). Openings sit on each edge's free stretch (where no other cell touches
   it). Annexes, the well and the yard dress are placed by a search over the lot's 0.3 m grid, nearest the side the record
   names first, clear of the house, each other and the fences. Materials are north-basin families (kits/north-basin/
   materials.json) or, written 'hl:<key>', the Highlands kit's own MAT keys (logs, wood, woodV, shingle); 'dark', 'glass' and
   'orange' are host colour keys.

   HLFRPLAN.plan(H) -> {prims, lot:{x0,x1,z0,z1}, tris, leaves}    HLFRPLAN.PARTS (an entry for every part), HLFRPLAN.WALL */
const HLFRPLAN=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const P=NB.P,PI=Math.PI,EPS=1e-6;
 const u=(H,name)=>NB.u(H.seed,name,0);
 const r3=x=>Math.round(x*1000)/1000;
 const TRIM={orange:'#d9772e',red:'#9a3426',white:'#e8e2d2'};
 /* a wall part: its family, a tint, and whether it stands on a basalt plinth */
 const WALL={
  w_rubble:{m:'basalt',plinth:false},w_column:{m:'basalt',plinth:false,c:'#9a958c'},w_sod:{m:'turfWall',plinth:false},
  w_rammed:{m:'rammed',plinth:true},w_saman:{m:'adobe',plinth:true},w_turluk:{m:'plaster',plinth:true,c:'#efe9da'},
  w_log:{m:'hl:logs',plinth:true},w_diatomite:{m:'diatomite',plinth:true}
 };
 const PITCH={r_sod:20,r_reed:45,r_shingle:40};
 const ROOF_M={r_sod:'turf',r_reed:'reed',r_shingle:'hl:shingle'};
 const ROOF_T={r_sod:.3,r_reed:.35,r_shingle:.12};
 const OH=.45;   /* the eaves' overhang */

 const cellH=c=>c.h*(c.storeys||1);
 /* the wall above ground: a burdei's pit takes 0.9 m of its height */
 const wallH=(H,c)=>H.frame.pit?r3(cellH(c)-H.frame.pit):cellH(c);
 function rect(x0,z0,x1,z1){return{x0:Math.min(x0,x1),x1:Math.max(x0,x1),z0:Math.min(z0,z1),z1:Math.max(z0,z1)};}
 const hit=(a,b)=>a.x0<b.x1-EPS&&b.x0<a.x1-EPS&&a.z0<b.z1-EPS&&b.z0<a.z1-EPS;
 const grow=(a,g)=>({x0:a.x0-g,x1:a.x1+g,z0:a.z0-g,z1:a.z1+g});

 /* ---- a cell's edge as a world line: S and N run along x, E and W along z; ry the outward turn */
 function edgeLine(c,ed){
  return ed==='S'?{ax:'x',k:c.z+c.d,a:c.x,b:c.x+c.w,ry:0}:ed==='N'?{ax:'x',k:c.z,a:c.x,b:c.x+c.w,ry:PI}:
   ed==='E'?{ax:'z',k:c.x+c.w,a:c.z,b:c.z+c.d,ry:PI/2}:{ax:'z',k:c.x,a:c.z,b:c.z+c.d,ry:-PI/2};
 }
 /* the free stretches of an edge (no other cell against it), longest first */
 function freeOf(F,c,ed){
  const L=edgeLine(c,ed);let iv=[[L.a,L.b]];
  for(const o of F.cells){if(o===c)continue;let lo,hi;
   if(ed==='S'&&Math.abs(o.z-L.k)<EPS){lo=o.x;hi=o.x+o.w;}else if(ed==='N'&&Math.abs(o.z+o.d-L.k)<EPS){lo=o.x;hi=o.x+o.w;}
   else if(ed==='E'&&Math.abs(o.x-L.k)<EPS){lo=o.z;hi=o.z+o.d;}else if(ed==='W'&&Math.abs(o.x+o.w-L.k)<EPS){lo=o.z;hi=o.z+o.d;}else continue;
   const nx=[];for(const [a,b] of iv){if(hi<=a||lo>=b){nx.push([a,b]);continue;}if(lo>a)nx.push([a,lo]);if(hi<b)nx.push([hi,b]);}iv=nx;}
  return iv.filter(v=>v[1]-v[0]>.3).sort((p,q)=>(q[1]-q[0])-(p[1]-p[0]));
 }
 /* slot <cell>.<edge>.<i> of n on the edge's longest free stretch: the foot of the face at the opening's centre */
 function opening(F,c,ed,i,n){
  const L=edgeLine(c,ed),iv=freeOf(F,c,ed)[0]||[L.a,L.b],t=iv[0]+(i+.5)*(iv[1]-iv[0])/n;
  return L.ax==='x'?{x:t,z:L.k,ry:L.ry}:{x:L.k,z:t,ry:L.ry};
 }
 const pt=(a,lx,lz,y)=>{const q=P.at(a.x,a.z,lx,lz,a.ry);return[q[0],y==null?0:y,q[1]];};

 /* ---- the cells' masses */
 function masses(H,out){
  const F=H.frame;
  for(const c of F.cells){
   const W=WALL[H.slots[c.id+'.wall']]||WALL.w_rubble,h=wallH(H,c),cx=c.x+c.w/2,cz=c.z+c.d/2;
   let y=0;
   if(W.plinth&&!F.pit){out.push(P.box('basalt',cx,0,cz,c.w+.12,.35,c.d+.12,0,{c:'#8a857c'}));y=.35;}
   out.push(P.box(W.m,cx,y,cz,c.w,h-y,c.d,0,W.c?{c:W.c}:null));
   if(H.slots[c.id+'.wall']==='w_column'){   /* the split columns stand proud at the corners and every 1.2 m of the street face */
    for(const [x,z] of[[c.x,c.z],[c.x+c.w,c.z],[c.x,c.z+c.d],[c.x+c.w,c.z+c.d]])out.push(P.box('basalt',x,0,z,.42,h,.42,PI/6,{c:'#77726a'}));
    const n=Math.floor(c.w/1.2);for(let i=1;i<n;i++)out.push(P.box('basalt',c.x+i*c.w/n,0,c.z+c.d+.08,.32,h,.24,0,{c:'#77726a'}));}
   if(H.slots[c.id+'.wall']==='w_log')for(const [x,z] of[[c.x,c.z],[c.x+c.w,c.z],[c.x,c.z+c.d],[c.x+c.w,c.z+c.d]])
    out.push(P.box('hl:logs',x,y,z,.36,h-y,.36,0));
   for(let s=1;s<(c.storeys||1);s++)out.push(P.box('basalt',cx,c.h*s-.12,cz,c.w+.1,.12,c.d+.1,0,{c:'#77726a'}));
  }
 }

 /* ---- the roofs: runs of cells in one row under one pitched part take one roof */
 function runs(H){
  const F=H.frame,done={},out=[];
  for(const c of F.cells){if(done[c.id])continue;const r=H.slots[c.id+'.roof'],run=[c];done[c.id]=1;
   if(PITCH[r]&&c.use!=='tower'){let last=c;
    for(;;){const nx=F.cells.find(o=>!done[o.id]&&o.dir===c.dir&&o.span===c.span&&H.slots[o.id+'.roof']===r&&o.use!=='tower'&&
      Math.abs(cellH(o)-cellH(c))<EPS&&(c.dir==='x'?Math.abs(o.z-c.z)<EPS&&Math.abs(o.x-(last.x+last.w))<EPS:Math.abs(o.x-c.x)<EPS&&Math.abs(o.z-(last.z+last.d))<EPS));
     if(!nx)break;run.push(nx);done[nx.id]=1;last=nx;}}
   out.push({roof:r,cells:run});}
  return out;
 }
 /* a pitched roof over the rectangle (x0..x1 along the ridge, across the span) in a frame turned by ry about its centre */
 function pitched(H,R,out){
  const r=R.roof,c0=R.cells[0],cN=R.cells[R.cells.length-1],along=c0.dir==='x';
  const x0=along?c0.x:c0.z,x1=along?cN.x+cN.w:cN.z+cN.d,span=c0.span,h=wallH(H,c0);
  const cx=along?(x0+x1)/2:c0.x+c0.w/2,cz=along?c0.z+c0.d/2:(x0+x1)/2,ry=along?0:-PI/2;
  const half=span/2+OH,ang=PITCH[r]*PI/180,rise=half*Math.tan(ang),t=ROOF_T[r],m=ROOF_M[r],L=x1-x0+2*OH;
  const slope=Math.hypot(half,rise),hip=r==='r_reed';
  const len=hip?Math.max(.2,L-2*half):L;
  for(const s of[-1,1]){const [x,z]=P.at(cx,cz,0,s*half/2,ry);
   out.push(P.box(m,x,h-OH*Math.tan(ang)+rise/2-t/2,z,len,t,slope,ry,{rx:s*ang}));}
  if(hip){for(const s of[-1,1]){const [x,z]=P.at(cx,cz,s*(L/2-half),0,ry);
    out.push(P.hip(m,x,h-OH*Math.tan(ang)-.03,z,2*half,rise,2*half,ry));}}
  else{for(const s of[-1,1]){const [x,z]=P.at(cx,cz,s*(x1-x0)/2,0,ry);   /* the gable ends: a thin pyramid fills each triangle */
    out.push(P.hip('hl:wood',x,h,z,.2,span/2*Math.tan(ang),span,ry));}}
  return{top:h-OH*Math.tan(ang)+rise,ridge:{cx,cz,ry,len:x1-x0,x0,x1,along}};
 }
 function flatOrMound(H,c,r,out){
  const cx=c.x+c.w/2,cz=c.z+c.d/2,h=wallH(H,c);
  if(r==='r_earth'){out.push(P.box('poplar',cx,h,cz,c.w+.5,.12,c.d+.5,0),P.box('rammed',cx,h+.12,cz,c.w+.4,.3,c.d+.4,0));return h+.42;}
  if(r==='r_burdei'){out.push(P.hip('turf',cx,h-.1,cz,c.w+1.6,1.3,c.d+1.6,0),P.box('rammed',cx,0,cz,c.w+1.8,.25,c.d+1.8,0,{c:'#6a5a44'}));return h+1.2;}
  if(r==='r_sheet'){out.push(...NB.part('plateLean',{at:{x:cx,y:h,z:c.z+c.d,ry:0},w:c.w,d:c.d,h:.5}));return h+.55;}
  /* the tower's pyramid */
  const rr=r==='r_shingle'?'hl:shingle':'turf';out.push(P.box('poplar',cx,h,cz,c.w+.5,.1,c.d+.5,0),P.hip(rr,cx,h+.1,cz,c.w+.9,Math.min(c.w,c.d)*.55,c.d+.9,0));
  return h+.1+Math.min(c.w,c.d)*.55;
 }
 function roofs(H,out){
  const tops={};
  for(const R of runs(H)){
   if(PITCH[R.roof]&&R.cells[0].use!=='tower'){const T=pitched(H,R,out);for(const c of R.cells)tops[c.id]={y:T.top,ridge:T.ridge,pitched:true};}
   else for(const c of R.cells)tops[c.id]={y:flatOrMound(H,c,R.roof,out),pitched:false};
  }
  return tops;
 }

 /* ---- openings: at {x,z,ry} the face's foot */
 const LEAF={d_plank:['hl:wood',null],d_carved:['hl:wood',null],d_basalt:['hl:wood',null],d_barred:['hl:wood','#5a4632']};
 const OPEN={
  d_plank(H,a,o,out){door(H,a,o,out,'d_plank');},
  d_carved(H,a,o,out){door(H,a,o,out,'d_carved');const hh=o.dh;
   for(const s of[-1,1])out.push(P.box('hl:woodV',...pt(a,s*.58,.06),.18,hh+.1,.08,a.ry,{c:TRIM[H.style.trim]}));
   out.push(P.hip('hl:woodV',...pt(a,0,.07,hh+.1),1.4,.4,.12,a.ry,{c:TRIM[H.style.trim]}));},
  d_felt(H,a,o,out){out.push(P.box('dark',a.x,0,a.z,.9,o.dh,.08,a.ry),P.box('felt',...pt(a,0,.06),.95,o.dh-.05,.03,a.ry,{c:'#8c7a5e'}),
   P.box('poplar',...pt(a,0,.08,o.dh-.05),1.1,.06,.06,a.ry));},
  d_hide(H,a,o,out){out.push(P.box('dark',a.x,0,a.z,.9,o.dh,.08,a.ry),P.box('felt',...pt(a,0,.06),.92,o.dh-.05,.03,a.ry,{c:'#7a5a3e'}));},
  d_basalt(H,a,o,out){door(H,a,o,out,'d_basalt');
   for(const s of[-1,1])out.push(P.box('basalt',...pt(a,s*.62,.08),.3,o.dh,.3,a.ry,{c:'#77726a'}));
   out.push(P.box('basalt',...pt(a,0,.08,o.dh),1.6,.3,.34,a.ry,{c:'#77726a'}));},
  d_barred(H,a,o,out){door(H,a,o,out,'d_barred');for(const y of[.5,1.0,1.5])if(y<o.dh-.2)out.push(P.box('hl:wood',...pt(a,0,.1,y),1.0,.1,.06,a.ry,{c:'#3a2c20'}));},
  d_hatch(H,a,o,out){out.push(...NB.part('hatch',{at:{x:a.x,y:0,z:a.z,ry:a.ry}}));},
  win_slit(H,a,o,out){out.push(P.box('dark',a.x,1.8,a.z,.5,.3,.08,a.ry));},
  win_gut(H,a,o,out){out.push(P.box('poplar',a.x,1.0,a.z,.8,.8,.08,a.ry),P.box('felt',...pt(a,0,.05,1.06),.66,.68,.03,a.ry,{c:'#cdb88c'}));},
  win_shutter(H,a,o,out){out.push(P.box('dark',a.x,1.0,a.z,.7,.9,.08,a.ry));
   for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*.55,.06,1.0),.38,.9,.04,a.ry,{c:TRIM[H.style.trim]}));},
  win_nalichnik(H,a,o,out){out.push(P.box('glass',a.x,1.0,a.z,.7,.9,.08,a.ry));
   for(const s of[-1,1])out.push(P.box('hl:woodV',...pt(a,s*.45,.06,.95),.16,1.0,.08,a.ry,{c:TRIM[H.style.trim]}));
   out.push(P.box('hl:woodV',...pt(a,0,.06,.86),1.06,.14,.1,a.ry,{c:TRIM[H.style.trim]}),P.hip('hl:woodV',...pt(a,0,.07,1.95),1.2,.42,.1,a.ry,{c:TRIM[H.style.trim]}));},
  win_glazed(H,a,o,out){out.push(P.box('hl:wood',a.x,.96,a.z,.9,1.08,.08,a.ry,{c:TRIM[H.style.trim]}),P.box('glass',...pt(a,0,.05,1.0),.76,.96,.03,a.ry));},
  win_blank(){}
 };
 function door(H,a,o,out,key){const lf=LEAF[key];
  out.push(P.box('dark',a.x,0,a.z,.96,o.dh,.08,a.ry),P.box(lf[0],...pt(a,0,.05),.88,o.dh-.06,.05,a.ry,lf[1]?{c:lf[1],leaf:1}:{leaf:1}));}

 /* ---- flues and ridges, on the cell's roof */
 const FLUE={
  fl_chimney(H,c,t,out){const [x,y,z]=topAt(c,t,-.25);out.push(P.box('brick',x,y-.6,z,.55,1.5,.55,0),P.box('brick',x,y+.9,z,.7,.12,.7,0,{c:'#c9a24a'}));},
  fl_stack(H,c,t,out){const [x,y,z]=topAt(c,t,-.25);out.push(P.box('brick',x,y-.6,z,1.2,.9,.6,0));
   for(const dx of[-.38,0,.38])out.push(P.box('brick',x+dx,y+.3,z,.3,1.3,.3,PI/4,{c:dx?null:'#c9a24a'}));
   out.push(P.box('brick',x,y+1.6,z,1.3,.12,.62,0,{c:'#c9a24a'}));},
  fl_smokehole(H,c,t,out){const [x,y,z]=topAt(c,t,0);out.push(P.box('dark',x,y-.05,z,.5,.2,.5,0),P.hip('poplar',x,y+.25,z,.8,.3,.8,0));},
  fl_funnel(H,c,t,out){const [x,y,z]=topAt(c,t,-.25);out.push(...NB.part('funnelChimney',{at:{x,y:y-.4,z,ry:0},h:2.0}));}
 };
 const RIDGE={
  rg_okhlupen(H,c,t,out){if(!t.ridge)return;const R=t.ridge,ry=R.ry;
   out.push(P.box('hl:logs',R.cx,t.y-.05,R.cz,R.len+.3,.3,.3,ry));
   const [x,z]=P.at(R.cx,R.cz,R.len/2+.15,0,ry);out.push(P.box('hl:woodV',x,t.y+.1,z,.5,.55,.16,ry,{c:'#7a5a3a'}));},
  rg_rozetka(H,c,t,out){if(!t.ridge)return;const R=t.ridge,[x,z]=P.at(R.cx,R.cz,R.len/2+.12,0,R.ry);
   out.push(P.cyl('hl:woodV',x,t.y-1.0,z,.6,.06,R.ry+PI/2,{rx:PI/2,c:'#c89a40'}));},
  rg_stones(H,c,t,out){const cx=c.x+c.w/2,h=wallH(H,c);for(const s of[-.3,0,.3]){
   out.push(P.box('poplar',cx+s*c.w,h-.4,c.z+c.d+OH-.05,.04,.5,.04,0),P.box('basalt',cx+s*c.w,h-.75,c.z+c.d+OH-.05,.3,.3,.3,0,{c:'#8a857c'}));}}
 };
 function topAt(c,t,f){const cx=c.x+c.w/2+(c.dir==='x'?f*c.w:0),cz=c.z+c.d/2+(c.dir==='z'?f*c.d:0);return[cx,t.y,cz];}

 /* ---- annexes, the well, the dress: each a footprint placed by the search, then drawn at its centre b */
 const ANN={
  an_byre:{w:3.6,d:4.8,draw(H,b,out){out.push(P.box('basalt',b.x,0,b.z,b.w,1.9,b.d,b.ry,{c:'#9a958c'}));roofOn(H,b,1.9,'turf',20,out);
   out.push(P.box('dark',...pt(b,0,b.d/2+.01),1.2,1.6,.06,b.ry));}},
  an_barn:{w:4.2,d:4.8,draw(H,b,out){out.push(P.box('hl:wood',b.x,0,b.z,b.w,2.6,b.d,b.ry));roofOn(H,b,2.6,H.style.register==='rustic'?'hl:shingle':'reed',40,out);
   out.push(P.box('dark',...pt(b,0,b.d/2+.01),2.0,2.2,.06,b.ry));}},
  an_granary:{w:2.4,d:2.4,draw(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]]){const q=pt(b,dx*(b.w/2-.25),dz*(b.d/2-.25));
    out.push(P.box('basalt',q[0],0,q[2],.3,.8,.3,0,{c:'#77726a'}));}
   out.push(P.box('hl:wood',b.x,.8,b.z,b.w-.2,1.6,b.d-.2,b.ry),P.hip('reed',b.x,2.4,b.z,b.w+.4,1.2,b.d+.4,b.ry));}},
  an_banya:{w:3.0,d:3.6,draw(H,b,out){out.push(P.box('hl:logs',b.x,0,b.z,b.w,2.1,b.d,b.ry));roofOn(H,b,2.1,'turf',20,out);
   const q=pt(b,b.w*.25,-b.d*.25);out.push(P.box('basalt',q[0],2.0,q[2],.4,1.0,.4,0,{c:'#77726a'}),P.box('dark',...pt(b,0,b.d/2+.01),.7,1.6,.06,b.ry));}},
  an_cellar:{w:3.0,d:3.0,draw(H,b,out){out.push(P.hip('turf',b.x,0,b.z,b.w,1.3,b.d,b.ry),P.box('basalt',...pt(b,0,b.d/2-.2),1.3,1.2,.4,b.ry,{c:'#77726a'}),
   P.box('dark',...pt(b,0,b.d/2+.01),.8,1.0,.06,b.ry));}},
  an_leanTo:{w:2.4,d:3.6,draw(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]]){const q=pt(b,dx*(b.w/2-.1),dz*(b.d/2-.1));
    out.push(P.box('poplar',q[0],0,q[2],.12,dz<0?2.3:1.9,.12,0));}
   out.push(P.box('reed',b.x,2.0,b.z,b.w+.3,.12,b.d+.3,b.ry,{rx:-.12}));}},
  an_boatShed:{w:3.0,d:6.0,draw(H,b,out){for(const s of[-1,1])for(const f of[-1,0,1]){const q=pt(b,s*(b.w/2-.1),f*(b.d/2-.1));out.push(P.box('poplar',q[0],0,q[2],.14,2.2,.14,0));}
   roofOn(H,b,2.2,'reed',40,out);out.push(P.box('hl:wood',b.x,.2,b.z,1.1,.5,b.d-1.4,b.ry,{c:'#5a4632'}));}},
  an_plateShed:{w:3.6,d:4.2,draw(H,b,out){for(const s of[-1,1]){const q=pt(b,s*(b.w/2-.03),0);out.push(P.box('salvage',q[0],0,q[2],.05,2.0,b.d,b.ry));}
   out.push(P.box('salvage',...pt(b,0,-b.d/2+.03),b.w,2.3,.05,b.ry));
   out.push(...NB.part('plateLean',{at:{x:pt(b,0,b.d/2)[0],y:2.0,z:pt(b,0,b.d/2)[2],ry:b.ry},w:b.w,d:b.d,h:.4}));
   out.push(...NB.part('boilerStove',{at:{x:b.x,y:0,z:b.z,ry:b.ry}}));}},
  an_watchtower:{w:3.0,d:3.0,draw(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]]){const q=pt(b,dx*1.1,dz*1.1);out.push(P.box('poplar',q[0],0,q[2],.2,6.2,.2,0));}
   out.push(P.box('hl:wood',b.x,5.0,b.z,2.8,.12,2.8,b.ry),P.box('hl:wood',b.x,5.12,b.z,2.8,.9,2.8,b.ry,{c:'#6a5038'}),P.hip('reed',b.x,6.2,b.z,3.4,1.4,3.4,b.ry));
   const q=pt(b,0,1.4);out.push(P.box('poplar',q[0],0,q[2],.5,5.1,.08,b.ry,{rx:-.12}));}}
 };
 const ROOF_PITCH_M={turf:'turf',reed:'reed','hl:shingle':'hl:shingle'};
 function roofOn(H,b,h,m,deg,out){const half=Math.min(b.w,b.d)/2+.3,ang=deg*PI/180,rise=half*Math.tan(ang),along=b.d>=b.w;
  const ry=b.ry+(along?PI/2:0),L=Math.max(b.w,b.d)+.4,sl=Math.hypot(half,rise);
  for(const s of[-1,1]){const [x,z]=P.at(b.x,b.z,0,s*half/2,ry);out.push(P.box(ROOF_PITCH_M[m],x,h-.3*Math.tan(ang)+rise/2-.1,z,L,.18,sl,ry,{rx:s*ang}));}}
 const YDRESS={
  y_well:{w:1.8,d:1.8,draw(H,b,out){out.push(P.cyl('basalt',b.x,0,b.z,1.1,.8,0,{c:'#8a857c'}),P.box('poplar',b.x+.7,0,b.z,.16,2.2,.16,0),
   P.box('poplar',b.x+.2,2.1,b.z,3.2,.1,.1,0,{rx:0}));}},
  dr_shrine:{w:1.0,d:1.0,draw(H,b,out){out.push(P.box('hl:woodV',b.x,0,b.z,.22,1.7,.22,0),P.box('hl:wood',b.x,1.5,b.z,.5,.5,.3,0,{c:'#7a5a3a'}),
   P.hip('hl:shingle',b.x,2.0,b.z,.8,.45,.6,0),P.box('orange',b.x,1.6,b.z+.16,.26,.3,.02,0,{c:'#c89a40'}));}},
  dr_dungStack:{w:1.4,d:1.0,draw(H,b,out){out.push(P.box('dung',b.x,0,b.z,1.2,.9,.8,0),P.box('dung',b.x,.9,b.z,.9,.35,.6,0));}},
  dr_woodpile:{w:2.2,d:1.0,draw(H,b,out){out.push(P.box('poplar',b.x,0,b.z,2.0,1.0,.8,0,{c:'#7a6248'}),P.box('reed',b.x,1.0,b.z,2.2,.06,1.0,0));}}
 };

 /* ---- the yard: the lot's edges, inset 0.3 m; a gate gap at the door's x on the street */
 function fenceRun(H,p,a,b,out,gap){   /* along an edge from a to b ({x,z}); p the yard part */
  const segs=[];const L=Math.hypot(b.x-a.x,b.z-a.z),ry=Math.atan2(-(b.z-a.z),b.x-a.x);
  if(gap){const t=(gap-0)/1,g0=Math.max(0,t-1.6),g1=Math.min(L,t+1.6);if(g0>.3)segs.push([0,g0]);if(L-g1>.3)segs.push([g1,L]);}else segs.push([0,L]);
  for(const [s0,s1] of segs){const mid=(s0+s1)/2,len=s1-s0,x=a.x+(b.x-a.x)*mid/L,z=a.z+(b.z-a.z)*mid/L;fence(H,p,{x,z,ry,len},out);}
 }
 function fence(H,p,e,out){
  if(p==='y_wattle'){out.push(P.box('reed',e.x,0,e.z,e.len,1.1,.12,e.ry,{c:'#9a8058'}));const n=Math.max(1,Math.round(e.len/1.5));
   for(let i=0;i<=n;i++)out.push(P.box('poplar',...pt(e,-e.len/2+i*e.len/n,0),.1,1.3,.1,e.ry));}
  else if(p==='y_rail'){const n=Math.max(1,Math.round(e.len/2.4));for(let i=0;i<=n;i++)out.push(P.box('poplar',...pt(e,-e.len/2+i*e.len/n,0),.14,1.3,.14,e.ry));
   for(const y of[.5,1.05])out.push(P.box('poplar',...pt(e,0,0,y),e.len,.1,.08,e.ry));}
  else if(p==='y_drystone')out.push(P.box('basalt',e.x,0,e.z,e.len,1.0,.5,e.ry,{c:'#8a857c'}));
  else if(p==='y_rammed')out.push(P.box('rammed',e.x,0,e.z,e.len,1.8,.4,e.ry),P.box('reed',e.x,1.8,e.z,e.len+.1,.1,.5,e.ry));
  else if(p==='y_stockade'){if(H.style.beds){out.push(...NB.part('platePalisade',{at:{x:e.x,y:0,z:e.z,ry:e.ry},w:e.len}));return;}
   out.push(P.box('poplar',e.x,0,e.z,e.len,2.6,.22,e.ry));const n=Math.max(1,Math.round(e.len/3));
   for(let i=0;i<=n;i++)out.push(P.box('poplar',...pt(e,-e.len/2+i*e.len/n,.15),.24,2.9,.24,e.ry));}
 }
 function gate(H,e,out){for(const s of[-1,1])out.push(P.box('basalt',...pt(e,s*1.5,0),.45,2.1,.45,e.ry,{c:'#77726a'}));
  out.push(P.box('hl:wood',...pt(e,-.75,0),1.4,1.5,.06,e.ry),P.box('hl:wood',...pt(e,.75,0),1.4,1.5,.06,e.ry));}

 /* ---- the search: a footprint w x d (either way round) on the 0.3 m grid, nearest the anchor, inside the lot and clear */
 function place(L,taken,w,d,ax,az){
  let best=null;
  for(const [fw,fd,ry] of[[w,d,0],[d,w,PI/2]]){
   for(let x=L.x0+.6+fw/2;x<=L.x1-.6-fw/2+EPS;x+=.3)for(let z=L.z0+.6+fd/2;z<=L.z1-.6-fd/2+EPS;z+=.3){
    const R=rect(x-fw/2,z-fd/2,x+fw/2,z+fd/2);if(taken.some(t=>hit(R,t)))continue;
    const s=Math.hypot(x-ax,z-az)+(ry?.6:0);if(!best||s<best.s)best={s,x:r3(x),z:r3(z),w:fw,d:fd,ry,R};}}
  if(best){taken.push(grow(best.R,.4));best.ry=best.ry?PI/2:0;if(best.ry){const t=best.w;best.w=best.d;best.d=t;}}
  return best;
 }

 function plan(H){
  const F=H.frame,out=[],L={x0:-H.lot.w/2,x1:H.lot.w/2,z0:-H.lot.d/2,z1:H.lot.d/2};
  masses(H,out);
  const tops=roofs(H,out);
  /* openings: count the slots on each edge, then place them on its free stretch */
  const keys=Object.keys(H.slots).sort(),per={};
  for(const k of keys){const a=k.split('.');if(a.length===3&&/^c\d+$/.test(a[0])&&'NSEW'.indexOf(a[1])>=0){const e=a[0]+'.'+a[1];per[e]=Math.max(per[e]||0,+a[2]+1);}}
  for(const k of keys){const a=k.split('.'),p=H.slots[k];if(!(a.length===3&&per[a[0]+'.'+a[1]]&&OPEN[p]))continue;
   const c=F.cells.find(q=>q.id===a[0]),at=opening(F,c,a[1],+a[2],per[a[0]+'.'+a[1]]),dh=Math.min(1.9,wallH(H,c)-.25);
   OPEN[p](H,at,{dh},out);}
  for(const c of F.cells){const t=tops[c.id];const f=H.slots[c.id+'.flue'],r=H.slots[c.id+'.ridge'];
   if(f&&FLUE[f])FLUE[f](H,c,t,out);if(r&&RIDGE[r])RIDGE[r](H,c,t,out);}
  /* the house's ground (with its eaves) and the fence lines are taken before anything is placed */
  let hx0=1e9,hx1=-1e9,hz0=1e9,hz1=-1e9;for(const c of F.cells){hx0=Math.min(hx0,c.x);hx1=Math.max(hx1,c.x+c.w);hz0=Math.min(hz0,c.z);hz1=Math.max(hz1,c.z+c.d);}
  const pad=F.pit?.9:OH;const taken=[rect(hx0-pad,hz0-pad,hx1+pad,hz1+pad)];
  /* the street face's door, for the gate and the veranda */
  const dk=keys.find(k=>/\.S\.0$/.test(k)&&OPEN[H.slots[k]]&&H.slots[k][0]==='d');
  const dc=dk?F.cells.find(q=>q.id===dk.split('.')[0]):F.cells[0];
  const da=dk?opening(F,dc,'S',0,per[dc.id+'.S']):{x:0,z:hz1,ry:0};
  /* the veranda (Iziz) along the door cell's street face */
  const ver=keys.find(k=>H.slots[k]==='dr_veranda');
  if(ver){const x0=dc.x,x1=dc.x+dc.w,z=dc.z+dc.d,dep=1.6,h=Math.min(2.3,wallH(H,dc)-.1),col=TRIM[H.style.trim];
   for(const x of[x0+.15,(x0+x1)/2,x1-.15])out.push(P.box('poplar',x,0,z+dep-.1,.16,h,.16,0,{c:col}));
   out.push(P.box('hl:wood',(x0+x1)/2,.0,z+dep/2,x1-x0,.18,dep,0,{c:'#6a5038'}),P.box('reed',(x0+x1)/2,h,z+dep/2,x1-x0+.3,.12,dep+.3,0,{rx:.1}));
   taken.push(rect(x0-.2,z,x1+.2,z+dep+.3));}
  /* the yard's fences on the lot's edges, inset 0.3 m: the street gap at the door's x */
  const I={x0:L.x0+.3,x1:L.x1-.3,z0:L.z0+.3,z1:L.z1-.3};
  const yS=H.slots['yard.S.0'],yN=H.slots['yard.N.0'],hasGate=H.slots['yard.S.1']==='y_gate';
  const gx=Math.max(I.x0+1.8,Math.min(I.x1-1.8,da.x));
  if(yS){fenceRun(H,yS,{x:I.x0,z:I.z1},{x:I.x1,z:I.z1},out,gx-I.x0);
   for(const side of[[I.x0,I.z1,I.x0,I.z0],[I.x1,I.z1,I.x1,I.z0]])fenceRun(H,yS,{x:side[0],z:side[1]},{x:side[2],z:side[3]},out,0);
   taken.push(rect(L.x0,I.z1-.4,L.x1,L.z1),rect(L.x0,L.z0,I.x0+.4,L.z1),rect(I.x1-.4,L.z0,L.x1,L.z1));}
  if(yN){fenceRun(H,yN,{x:I.x0,z:I.z0},{x:I.x1,z:I.z0},out,0);taken.push(rect(L.x0,L.z0,L.x1,I.z0+.4));}
  if(yS&&hasGate)gate(H,{x:gx,z:I.z1,ry:0},out);
  /* annexes by their side, then the well behind, then the dress in front */
  for(const a of F.ann){const p=H.slots[a.id];if(!p||!ANN[p])continue;const A=ANN[p];
   const ax=a.side==='E'?hx1+A.w/2+1:a.side==='W'?hx0-A.w/2-1:(hx0+hx1)/2,az=a.side==='N'?hz0-A.d/2-1:(hz0+hz1)/2;
   const b=place(L,taken,A.w,A.d,ax,az);if(b)A.draw(H,b,out);}
  if(H.slots['yard.N.1']==='y_well'){const b=place(L,taken,1.8,1.8,hx1+1,hz0-1);if(b)YDRESS.y_well.draw(H,b,out);}
  for(const k of keys.filter(k=>k.startsWith('dress.'))){const p=H.slots[k];
   if(p==='dr_veranda')continue;
   if(p==='dr_dayMark'){out.push(P.box('orange',...pt(da,0,.07,Math.min(2.05,wallH(H,dc)-.15)),.5,.18,.03,da.ry,{c:'#2f6f9a'}));continue;}
   if(p==='dr_patch'){const c=F.cells[F.cells.length-1];const W=WALL[H.slots[c.id+'.wall']];
    out.push(P.box(H.style.beds?'salvage':(W.m==='hl:logs'?'hl:wood':'rammed'),c.x+c.w*.7,.5,c.z+c.d+.02,.9,.7,.04,0));continue;}
   const D=YDRESS[p];if(!D)continue;
   const ax=p==='dr_shrine'?da.x-1.6:p==='dr_dungStack'?hx0-1:hx1+1,az=p==='dr_shrine'?hz1+1.2:(hz0+hz1)/2;
   const b=place(L,taken,D.w,D.d,ax,az);if(b)D.draw(H,b,out);}
  for(const p of out){p.x=r3(p.x);p.z=r3(p.z);}
  return{prims:out,lot:L,tris:NB.tris(out),leaves:out.filter(p=>p.leaf)};
 }

 /* every part's planner entry (the test checks the record's parts against it) */
 const PARTS={};
 for(const k in WALL)PARTS[k]='wall';
 for(const k of['r_sod','r_reed','r_shingle','r_earth','r_burdei','r_sheet'])PARTS[k]='roof';
 for(const [tab,why] of[[OPEN,'opening'],[FLUE,'flue'],[RIDGE,'ridge'],[ANN,'annex'],[YDRESS,'yard or dress']])for(const k in tab)PARTS[k]=why;
 for(const k of['y_wattle','y_rail','y_drystone','y_rammed','y_stockade','y_gate'])PARTS[k]='yard';
 for(const k of['dr_veranda','dr_dayMark','dr_patch'])PARTS[k]='dress';
 return{plan,PARTS,WALL,place,freeOf};
})();
if(typeof module!=='undefined')module.exports=HLFRPLAN;
