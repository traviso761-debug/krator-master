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
 const M=typeof HLFR_MOD!=='undefined'?HLFR_MOD:require('./88p-hl-fr-mod-record.js');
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
 /* the wall's height: a burdei's walls stand their full height, banked with earth to the pit's depth (the sheet's ground
    cannot be dug; a world that carves its ground can sink them, HF4) */
 const wallH=(H,c)=>cellH(c);
 function rect(x0,z0,x1,z1){return{x0:Math.min(x0,x1),x1:Math.max(x0,x1),z0:Math.min(z0,z1),z1:Math.max(z0,z1)};}
 const hit=(a,b)=>a.x0<b.x1-EPS&&b.x0<a.x1-EPS&&a.z0<b.z1-EPS&&b.z0<a.z1-EPS;
 const grow=(a,g)=>({x0:a.x0-g,x1:a.x1+g,z0:a.z0-g,z1:a.z1+g});

 const pt=(a,lx,lz,y)=>{const q=P.at(a.x,a.z,lx,lz,a.ry);return[q[0],y==null?0:y,q[1]];};

 /* ---- the cells' walls (HF2): hollow, cut at every opening the record plans (HLFR_MOD.openings), over a floor. A free side's
    wall runs from its line inward by its thickness; a party wall is centred on the line and drawn once, by the cell listed
    first; the sides along x run the cell's whole length, the sides along z butt between them. */
 function masses(H,out,O){
  const F=H.frame,cuts=[];
  for(let ci=0;ci<F.cells.length;ci++){const c=F.cells[ci];
   const W=WALL[H.slots[c.id+'.wall']]||WALL.w_rubble,h=wallH(H,c),y0=M.floorY(H,c),tint=W.c?{c:W.c}:null;
   if(y0>0)out.push(P.box('basalt',c.x+c.w/2,0,c.z+c.d/2,c.w+.12,y0,c.d+.12,0,{c:'#77726a'}));
   for(const ed of['S','N','E','W']){
    const L=M.lineOf(c,ed),sw=M.sideWall(H,c,ed),A=M.against(F,c,ed);
    /* the stretch this cell draws: its side minus what a cell listed earlier draws; z sides butt between the x sides */
    let a=L.a,b=L.b;
    if(L.ax==='z'){a+=M.sideWall(H,c,'N').centred?M.sideWall(H,c,'N').inset:M.sideWall(H,c,'N').t;b-=M.sideWall(H,c,'S').centred?M.sideWall(H,c,'S').inset:M.sideWall(H,c,'S').t;}
    let iv=[[a,b]];
    for(const X of A){if(F.cells.indexOf(X.o)>ci)continue;const nx=[];for(const [p,q] of iv){if(X.hi<=p||X.lo>=q){nx.push([p,q]);continue;}
     if(X.lo>p)nx.push([p,X.lo]);if(X.hi<q)nx.push([X.hi,q]);}iv=nx;}
    /* the height: the taller of the cells the stretch stands between */
    let hh=h;for(const X of A)if(F.cells.indexOf(X.o)>ci)hh=Math.max(hh,wallH(H,X.o));
    const off=sw.centred?0:-sw.t/2,th=sw.t;
    const ops=O.filter(o=>(o.cell===c.id&&o.ed===ed)||(o.kind==='inner'&&o.b===c.id&&M.OPP_ED[o.ed]===ed))
     .map(o=>{const u=L.ax==='x'?o.x:o.z;return{o,lo:u-o.w/2,hi:u+o.w/2,y0:o.y+o.y0,y1:o.y+o.y1};});
    for(const [p,q] of iv){
     const put=(u0,u1,ya,yb)=>{if(u1-u0<.02||yb-ya<.02)return;const m=(u0+u1)/2;
      const x=L.ax==='x'?m:L.k+L.n[0]*off,z=L.ax==='x'?L.k+L.n[1]*off:m;
      out.push(P.box(W.m,x,ya,z,L.ax==='x'?u1-u0:th,yb-ya,L.ax==='x'?th:u1-u0,0,tint));};
     let u=p;
     for(const X of ops.filter(X=>X.hi>p&&X.lo<q).sort((r,t)=>r.lo-t.lo)){
      const lo=Math.max(u,X.lo),hi=Math.min(q,X.hi);put(u,lo,y0,hh);put(lo,hi,y0,X.y0);put(lo,hi,X.y1,hh);u=Math.max(u,hi);
      if(cuts.indexOf(X.o.id)<0)cuts.push(X.o.id);}
     put(u,q,y0,hh);}
   }
   /* the ceiling under a pitched roof: boards on the wall tops (the loft above is the roof's) */
   {const r=H.slots[c.id+'.roof'];if(PITCH[r]&&c.use!=='tower'){const jN=M.sideWall(H,c,'N').inset,jS=M.sideWall(H,c,'S').inset,jE=M.sideWall(H,c,'E').inset,jW=M.sideWall(H,c,'W').inset;
    out.push(P.box('hl:wood',c.x+jW+(c.w-jW-jE)/2,h,c.z+jN+(c.d-jN-jS)/2,c.w-jW-jE,.06,c.d-jN-jS,0,{c:'#7a6248'}));}}
   /* the floor: boards in the warm and sleeping rooms, beaten earth elsewhere */
   const iN=M.sideWall(H,c,'N').inset,iS=M.sideWall(H,c,'S').inset,iE=M.sideWall(H,c,'E').inset,iW=M.sideWall(H,c,'W').inset;
   const fx=c.x+iW,fz=c.z+iN,fw=c.w-iW-iE,fd=c.d-iN-iS,board=c.use==='warm'||c.use==='sleep'||c.use==='tower';
   out.push(P.box(board?'hl:wood':'rammed',fx+fw/2,y0>0?y0-.04:0,fz+fd/2,fw,.04,fd,0,board?{c:'#8a7050'}:null));
   if(H.slots[c.id+'.wall']==='w_column'){   /* the split columns stand proud at the corners and every 1.2 m of the street face */
    for(const [x,z] of[[c.x,c.z],[c.x+c.w,c.z],[c.x,c.z+c.d],[c.x+c.w,c.z+c.d]])out.push(P.box('basalt',x,0,z,.42,h,.42,PI/6,{c:'#77726a'}));
    const n=Math.floor(c.w/1.2);for(let i=1;i<n;i++){const x=c.x+i*c.w/n;if(O.some(o=>o.cell===c.id&&o.ed==='S'&&Math.abs(o.x-x)<o.w/2+.25))continue;
     out.push(P.box('basalt',x,0,c.z+c.d+.08,.32,h,.24,0,{c:'#77726a'}));}}
   if(H.slots[c.id+'.wall']==='w_log')for(const [x,z] of[[c.x,c.z],[c.x+c.w,c.z],[c.x,c.z+c.d],[c.x+c.w,c.z+c.d]])
    out.push(P.box('hl:logs',x,y0,z,.36,h-y0,.36,0));
   for(let s=1;s<(c.storeys||1);s++){const fx2=c.x+iW,fz2=c.z+iN;   /* the tower's floors, a ladder hatch left at the back */
    out.push(P.box('hl:wood',fx2+fw/2+.4,c.h*s-.12,fz2+fd/2,fw-.8,.12,fd,0,{c:'#6a5038'}),P.box('hl:wood',fx2+.4,c.h*s-.12,fz2+fd/2+.45,.8,.12,fd-.9,0,{c:'#6a5038'}),
     P.box('basalt',c.x+c.w/2,c.h*s-.12,c.z+c.d+.06,c.w+.1,.12,.12,0,{c:'#77726a'}));}
   if((c.storeys||1)>1){const lx=c.x+iW+.45,lz=c.z+iN+.35,top=cellH(c)-c.h;   /* the ladder up the tower */
    for(const s of[-.24,.24])out.push(P.box('ladder',lx+s,y0,lz,.06,top+.9-y0,.06,0));
    for(let y=y0+.3;y<top+.8;y+=.3)out.push(P.box('ladder',lx,y,lz,.5,.04,.05,0));}
  }
  /* a burdei's bank: earth heaped against its walls to the pit's depth, the street face left open */
  if(F.pit){let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;for(const c of F.cells){x0=Math.min(x0,c.x);x1=Math.max(x1,c.x+c.w);z0=Math.min(z0,c.z);z1=Math.max(z1,c.z+c.d);}
   const b=.7,hb=F.pit;out.push(P.box('turf',(x0+x1)/2,0,z0-b/2,x1-x0+2*b,hb,b,0),P.box('turf',x0-b/2,0,(z0+z1)/2,b,hb,z1-z0,0),P.box('turf',x1+b/2,0,(z0+z1)/2,b,hb,z1-z0,0));}
  return cuts;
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
  if(hip){for(const s of[-1,1]){const [x,z]=P.at(cx,cz,s*((x1-x0)/2-span/2),0,ry);   /* the hip ends rise from the wall tops (HF2: none hangs into a room) */
    out.push(P.hip(m,x,h,z,span,span/2*Math.tan(ang),span,ry));}}
  else{for(const s of[-1,1]){const [x,z]=P.at(cx,cz,s*(x1-x0)/2,0,ry);   /* the gable ends: a thin pyramid fills each triangle */
    out.push(P.hip('hl:wood',x,h,z,.2,span/2*Math.tan(ang),span,ry));}}
  return{top:h-OH*Math.tan(ang)+rise,ridge:{cx,cz,ry,len:x1-x0,x0,x1,along}};
 }
 function flatOrMound(H,c,r,out){
  const cx=c.x+c.w/2,cz=c.z+c.d/2,h=wallH(H,c);
  if(r==='r_earth'){out.push(P.box('poplar',cx,h,cz,c.w+.5,.12,c.d+.5,0),P.box('rammed',cx,h+.12,cz,c.w+.4,.3,c.d+.4,0));return h+.42;}
  if(r==='r_burdei'){out.push(P.box('poplar',cx,h,cz,c.w+.2,.1,c.d+.2,0),P.hip('turf',cx,h+.1,cz,c.w+1.4,.9,c.d+1.4,0));return h+1.0;}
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
 /* the drawn dress of an opening the walls are cut round: a = {x, z, ry: outward, y: the room's floor}, o = the record's
    opening (w, y0, y1 above the floor); a door's leaf stands shut in the opening (core/door opens it on the page) */
 const OPEN={
  d_plank(H,a,o,out){door(H,a,o,out,'d_plank');},
  d_carved(H,a,o,out){door(H,a,o,out,'d_carved');const hh=a.y+o.y1;
   for(const s of[-1,1])out.push(P.box('hl:woodV',...pt(a,s*.56,.06,a.y),.18,o.y1+.1,.08,a.ry,{c:TRIM[H.style.trim]}));
   out.push(P.hip('hl:woodV',...pt(a,0,.07,hh+.1),1.4,.4,.12,a.ry,{c:TRIM[H.style.trim]}));},
  /* a felt or hide door hangs rolled up over the opening by day */
  d_felt(H,a,o,out){out.push(P.box('felt',...pt(a,0,.1,a.y+o.y1-.3),.95,.26,.2,a.ry,{c:'#8c7a5e'}),P.box('poplar',...pt(a,0,.07,a.y+o.y1-.05),1.1,.06,.06,a.ry));},
  d_hide(H,a,o,out){out.push(P.box('felt',...pt(a,0,.1,a.y+o.y1-.3),.92,.26,.2,a.ry,{c:'#7a5a3e'}));},
  d_basalt(H,a,o,out){door(H,a,o,out,'d_basalt');
   for(const s of[-1,1])out.push(P.box('basalt',...pt(a,s*.62,.12),.3,a.y+o.y1,.3,a.ry,{c:'#77726a'}));
   out.push(P.box('basalt',...pt(a,0,.12,a.y+o.y1),1.6,.3,.34,a.ry,{c:'#77726a'}));},
  /* the bars stand beside the door by day, its brackets on the jambs */
  d_barred(H,a,o,out){door(H,a,o,out,'d_barred');out.push(P.box('hl:wood',...pt(a,o.w/2+.35,.1,a.y),.1,1.3,.1,a.ry,{c:'#3a2c20'}),P.box('hl:wood',...pt(a,o.w/2+.55,.1,a.y),.1,1.3,.1,a.ry,{c:'#3a2c20'}));
   for(const y of[.5,1.0,1.5])if(y<o.y1-.2)for(const s2 of[-1,1])out.push(P.box('basalt',...pt(a,s2*(o.w/2+.14),.06,a.y+y),.12,.12,.12,a.ry,{c:'#3a3734'}));},
  d_hatch(H,a,o,out){out.push(...NB.part('hatch',{at:{x:a.x,y:a.y,z:a.z,ry:a.ry}}).filter(p=>p.m!=='dark'));},
  win_slit(H,a,o,out){out.push(P.box('basalt',...pt(a,0,.08,a.y+o.y1),.8,.14,.2,a.ry,{c:'#77726a'}));},
  win_gut(H,a,o,out){for(const s of[-1,1])out.push(P.box('poplar',...pt(a,s*(o.w/2+.05),.04,a.y+o.y0),.1,o.y1-o.y0,.08,a.ry));
   out.push(P.box('felt',...pt(a,0,-.1,a.y+o.y0),o.w,o.y1-o.y0,.02,a.ry,{c:'#cdb88c'}));},
  win_shutter(H,a,o,out){out.push(P.box('poplar',...pt(a,0,.04,a.y+o.y0-.08),o.w+.2,.08,.14,a.ry));
   for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*(o.w/2+.2),.06,a.y+o.y0),.38,o.y1-o.y0,.04,a.ry,{c:TRIM[H.style.trim]}));},
  win_nalichnik(H,a,o,out){out.push(P.box('glass',...pt(a,0,-.1,a.y+o.y0),o.w,o.y1-o.y0,.03,a.ry));
   for(const s of[-1,1])out.push(P.box('hl:woodV',...pt(a,s*(o.w/2+.08),.06,a.y+o.y0-.05),.16,o.y1-o.y0+.1,.08,a.ry,{c:TRIM[H.style.trim]}));
   out.push(P.box('hl:woodV',...pt(a,0,.06,a.y+o.y0-.18),o.w+.36,.14,.1,a.ry,{c:TRIM[H.style.trim]}),P.hip('hl:woodV',...pt(a,0,.07,a.y+o.y1+.05),o.w+.5,.42,.1,a.ry,{c:TRIM[H.style.trim]}));},
  win_glazed(H,a,o,out){out.push(P.box('glass',...pt(a,0,-.1,a.y+o.y0),o.w,o.y1-o.y0,.03,a.ry));
   for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*(o.w/2+.05),.04,a.y+o.y0-.05),.1,o.y1-o.y0+.1,.08,a.ry,{c:TRIM[H.style.trim]}));
   out.push(P.box('hl:wood',...pt(a,0,.04,a.y+o.y1),o.w+.2,.1,.08,a.ry,{c:TRIM[H.style.trim]}),P.box('hl:wood',...pt(a,0,.06,a.y+o.y0-.1),o.w+.3,.1,.16,a.ry,{c:TRIM[H.style.trim]}));},
  win_blank(){}
 };
 function door(H,a,o,out,key){const lf=LEAF[key];
  for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*(o.w/2+.06),.04,a.y),.12,o.y1+.06,.1,a.ry,{c:'#5a4632'}));
  out.push(P.box('hl:wood',...pt(a,0,.04,a.y+o.y1),o.w+.24,.12,.1,a.ry,{c:'#5a4632'}));
  out.push(P.box(lf[0],...pt(a,0,-.04,a.y),o.w-.04,o.y1-.03,.05,a.ry,lf[1]?{c:lf[1],leaf:1}:{leaf:1}));}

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
   out.push(P.box('hl:wood',...pt(b,0,b.d/2+.01),1.2,1.6,.06,b.ry,{c:'#5a4230'}));}},
  an_barn:{w:4.2,d:4.8,draw(H,b,out){out.push(P.box('hl:wood',b.x,0,b.z,b.w,2.6,b.d,b.ry));roofOn(H,b,2.6,H.style.register==='rustic'?'hl:shingle':'reed',40,out);
   out.push(P.box('hl:wood',...pt(b,0,b.d/2+.01),2.0,2.2,.06,b.ry,{c:'#5a4230'}));}},
  an_granary:{w:2.4,d:2.4,draw(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]]){const q=pt(b,dx*(b.w/2-.25),dz*(b.d/2-.25));
    out.push(P.box('basalt',q[0],0,q[2],.3,.8,.3,0,{c:'#77726a'}));}
   out.push(P.box('hl:wood',b.x,.8,b.z,b.w-.2,1.6,b.d-.2,b.ry),P.hip('reed',b.x,2.4,b.z,b.w+.4,1.2,b.d+.4,b.ry));}},
  an_banya:{w:3.0,d:3.6,draw(H,b,out){out.push(P.box('hl:logs',b.x,0,b.z,b.w,2.1,b.d,b.ry));roofOn(H,b,2.1,'turf',20,out);
   const q=pt(b,b.w*.25,-b.d*.25);out.push(P.box('basalt',q[0],2.0,q[2],.4,1.0,.4,0,{c:'#77726a'}),P.box('hl:wood',...pt(b,0,b.d/2+.01),.7,1.6,.06,b.ry,{c:'#5a4230'}));}},
  an_cellar:{w:3.0,d:3.0,draw(H,b,out){out.push(P.hip('turf',b.x,0,b.z,b.w,1.3,b.d,b.ry),P.box('basalt',...pt(b,0,b.d/2-.2),1.3,1.2,.4,b.ry,{c:'#77726a'}),
   P.box('hl:wood',...pt(b,0,b.d/2+.01),.8,1.0,.06,b.ry,{c:'#5a4230'}));}},
  an_leanTo:{w:2.4,d:3.6,draw(H,b,out){for(const [dx,dz] of[[-1,-1],[1,-1],[-1,1],[1,1]]){const q=pt(b,dx*(b.w/2-.1),dz*(b.d/2-.1));
    out.push(P.box('poplar',q[0],0,q[2],.12,dz<0?2.3:1.9,.12,0));}
   out.push(P.box('reed',b.x,2.0,b.z,b.w+.3,.12,b.d+.3,b.ry,{rx:-.12}));}},
  an_boatShed:{w:3.0,d:6.0,draw(H,b,out){for(const s of[-1,1])for(const f of[-1,0,1]){const q=pt(b,s*(b.w/2-.1),f*(b.d/2-.1));out.push(P.box('poplar',q[0],0,q[2],.14,2.2,.14,0));}
   roofOn(H,b,2.2,'reed',40,out);out.push(P.box('hl:wood',b.x,.2,b.z,1.1,.5,b.d-1.4,b.ry,{c:'#5a4632'}));
   for(const f of[-1,1]){const q=pt(b,0,f*(b.d/2-1.4));out.push(P.box('hl:wood',q[0],0,q[2],1.3,.2,.25,b.ry,{c:'#4a3a2a'}));}}},   /* the chocks the boat rests on */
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
  if(p==='y_wattle'){out.push(P.box('wattle',e.x,0,e.z,e.len,1.1,.12,e.ry));   /* kits/north-basin's wattle: a solid woven cane panel (fibre.cane, 3a13957fd) */const n=Math.max(1,Math.round(e.len/1.5));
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
  const O=M.openings(H),cuts=masses(H,out,O);
  const tops=roofs(H,out);
  for(const o of O){if(o.kind==='inner'||!OPEN[o.part])continue;OPEN[o.part](H,{x:o.x,z:o.z,ry:o.ry,y:o.y},o,out);}
  for(const c of F.cells){const t=tops[c.id];const f=H.slots[c.id+'.flue'],r=H.slots[c.id+'.ridge'];
   if(f&&FLUE[f])FLUE[f](H,c,t,out);if(r&&RIDGE[r])RIDGE[r](H,c,t,out);}
  /* the house's ground (with its eaves) and the fence lines are taken before anything is placed */
  let hx0=1e9,hx1=-1e9,hz0=1e9,hz1=-1e9;for(const c of F.cells){hx0=Math.min(hx0,c.x);hx1=Math.max(hx1,c.x+c.w);hz0=Math.min(hz0,c.z);hz1=Math.max(hz1,c.z+c.d);}
  const pad=F.pit?.9:OH;const taken=[rect(hx0-pad,hz0-pad,hx1+pad,hz1+pad)];
  /* a clear apron before every outer door: nothing the yard places stands in a doorway (HF2, the as-built read) */
  for(const o of O){if(o.kind!=='door')continue;const q0=P.at(o.x,o.z,-1,0,o.ry),q1=P.at(o.x,o.z,1,2.2,o.ry);taken.push(rect(q0[0],q0[1],q1[0],q1[1]));}
  /* the street face's door, for the gate and the veranda */
  const keys=Object.keys(H.slots).sort(),sd=O.find(o=>o.kind==='door'&&o.ed==='S');
  const dc=sd?F.cells.find(q=>q.id===sd.cell):F.cells[0];
  const da=sd?{x:sd.x,z:sd.z,ry:0}:{x:0,z:hz1,ry:0};
  /* the veranda (Iziz) along the door cell's street face */
  const ver=keys.find(k=>H.slots[k]==='dr_veranda');
  /* clipped to the stretch of the door cell's face that no other cell stands before (a dvor's wing runs on past it) */
  let vx0=dc.x,vx1=dc.x+dc.w;{const z=dc.z+dc.d;let iv=[[vx0,vx1]];
   for(const q of F.cells){if(q===dc||q.z>=z+1.6||q.z+q.d<=z+.01)continue;const lo=q.x-.15,hi=q.x+q.w+.15,nx=[];
    for(const [a,b] of iv){if(hi<=a||lo>=b){nx.push([a,b]);continue;}if(lo>a)nx.push([a,lo]);if(hi<b)nx.push([hi,b]);}iv=nx;}
   const v=iv.find(v=>v[0]<=da.x&&da.x<=v[1]);if(v&&v[1]-v[0]>=1.8){vx0=v[0];vx1=v[1];}else vx0=vx1=null;}
  if(ver&&vx0!=null){const x0=vx0,x1=vx1,z=dc.z+dc.d,dep=1.6,h=Math.min(2.3,wallH(H,dc)-.1),col=TRIM[H.style.trim];
   for(const x of[x0+.15,(x0+x1)/2,x1-.15])out.push(P.box('poplar',x,0,z+dep-.1,.16,h,.16,0,{c:col}));
   out.push(P.box('hl:wood',(x0+x1)/2,.0,z+dep/2,x1-x0,Math.max(.1,M.floorY(H,dc)),dep,0,{c:'#6a5038'}),P.box('reed',(x0+x1)/2,h,z+dep/2,x1-x0+.3,.12,dep+.3,0,{rx:.1}));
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
  return{prims:out,lot:L,tris:NB.tris(out),leaves:out.filter(p=>p.leaf),cuts,openings:O};
 }

 /* every part's planner entry (the test checks the record's parts against it) */
 const PARTS={};
 for(const k in WALL)PARTS[k]='wall';
 for(const k of['r_sod','r_reed','r_shingle','r_earth','r_burdei','r_sheet'])PARTS[k]='roof';
 for(const [tab,why] of[[OPEN,'opening'],[FLUE,'flue'],[RIDGE,'ridge'],[ANN,'annex'],[YDRESS,'yard or dress']])for(const k in tab)PARTS[k]=why;
 for(const k of['y_wattle','y_rail','y_drystone','y_rammed','y_stockade','y_gate'])PARTS[k]='yard';
 for(const k of['dr_veranda','dr_dayMark','dr_patch'])PARTS[k]='dress';
 return{plan,PARTS,WALL,place};
})();
if(typeof module!=='undefined')module.exports=HLFRPLAN;
