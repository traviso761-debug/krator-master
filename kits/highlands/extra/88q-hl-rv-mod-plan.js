/* ================================================================= RED-CHALK REIVERS: the planner (RVPLAN), record to primitives
   [G data]: plain records in, plain primitives out (kits/north-basin/src/40-nb-hulk-record.js, NBHULK.P); no three.js, no DOM.
   kits/highlands/PLAN-REIVERS.md step R2. RVPLAN.plan(H) lays out one RVMOD house (88p) as primitives in its lot's frame: the
   lot centred on the origin, +z the road face (the record's S edges), y up from the ground. 88r draws them on the reivers
   page; a Godot importer reads the same list (R6).

   The walls are hollow and cut at every opening the record plans (RVMOD.openings): a side is split into columns at the
   openings' edges, and each column stands solid between the holes of the storeys it crosses. Floors at every storey, the
   bastle's hall on beams over its undercroft, the tower's floors with a ladder hatch. No black voids: every opening is
   closed by a leaf, a pane, a shutter or a lit room behind bars. Materials are north-basin families (basalt is the dry
   stone, felt, poplar, turf, tarp, salvage for iron, plaster for the red chalk) or the Highlands kit's own keys written
   'hl:<key>' (wood, logs, shingle); 'brass', 'orange' and 'dark' are host colour keys.

   RVPLAN.plan(H) -> {prims, lot:{x0,x1,z0,z1}, tris, cuts}   RVPLAN.CHALK (the red), RVPLAN.STONE (the wall tints) */
const RVPLAN=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const M=typeof RVMOD!=='undefined'?RVMOD:require('./88p-hl-rv-mod-record.js');
 const P=NB.P,PI=Math.PI,EPS=1e-6;
 const r3=x=>Math.round(x*1000)/1000;
 const CHALK='#a83a2c';
 const STONE={rv_w_drystone:'#8c8780',rv_w_rubble:'#978d80',rv_w_column:'#7a766f',scorched:'#4e4844'};
 const IRON='#2f2c29',TIMBER='#4a3a2a',PANE='#b89a6a';
 const pt=(a,lx,lz,y)=>{const q=P.at(a.x,a.z,lx,lz,a.ry);return[q[0],y==null?a.y:y,q[1]];};
 const tint=(H,c)=>H.style.wear==='scorched'?STONE.scorched:(STONE[H.slots[c.id+'.wall']]||STONE.rv_w_drystone);

 /* ---- the walls: hollow, cut at the openings, over the floors */
 function walls(H,out,O){
  const F=H.frame,cuts=[];
  for(let ci=0;ci<F.cells.length;ci++){const c=F.cells[ci],t=M.wallT(H,c),h=M.cellH(c),col=tint(H,c);
   for(const ed of['S','N','E','W']){
    if(M.insetOf(H,c,ed)===0&&M.against(F,c,ed).length)continue;   /* a shared side: the first-listed cell draws it */
    const L=M.lineOf(c,ed);let a=L.a,b=L.b;
    if(L.ax==='z'){a+=M.insetOf(H,c,'N');b-=M.insetOf(H,c,'S');}   /* the z sides butt between the x sides */
    const ops=O.filter(o=>o.cell===c.id&&o.ed===ed).map(o=>{const uu=L.ax==='x'?o.x:o.z;
     return{o,lo:uu-o.w/2,hi:uu+o.w/2,y0:o.y+o.y0,y1:o.y+o.y1};});
    const edgesU=[a,b];for(const X of ops){if(X.lo>a&&X.lo<b)edgesU.push(X.lo);if(X.hi>a&&X.hi<b)edgesU.push(X.hi);}
    edgesU.sort((p,q)=>p-q);
    for(let i=0;i+1<edgesU.length;i++){const u0=edgesU[i],u1=edgesU[i+1];if(u1-u0<.02)continue;
     const mid=(u0+u1)/2,holes=ops.filter(X=>X.lo<mid&&X.hi>mid).sort((p,q)=>p.y0-q.y0);
     let y=0;
     const put=(ya,yb)=>{if(yb-ya<.02)return;const x=L.ax==='x'?mid:L.k-L.n[0]*t/2,z=L.ax==='x'?L.k-L.n[1]*t/2:mid;
      out.push(P.box('basalt',x,ya,z,L.ax==='x'?u1-u0:t,yb-ya,L.ax==='x'?t:u1-u0,0,{c:col}));};
     for(const X of holes){put(y,X.y0);y=Math.max(y,X.y1);if(cuts.indexOf(X.o.id)<0)cuts.push(X.o.id);}
     put(y,h);}
   }
   /* the floors: beaten earth on the ground, boards above; a bastle's hall on beams, the tower's with a ladder hatch */
   const iN=M.insetOf(H,c,'N'),iS=M.insetOf(H,c,'S'),iE=M.insetOf(H,c,'E'),iW=M.insetOf(H,c,'W');
   const fx=c.x+iW,fz=c.z+iN,fw=c.w-iW-iE,fd=c.d-iN-iS;
   out.push(P.box(c.use==='tower'||c.use==='bastle'&&H.style.role==='officer'?'rammed':'rammed',fx+fw/2,0,fz+fd/2,fw,.04,fd,0));
   for(let s=1;s<c.storeys;s++){const y=M.floorAt(c,s);
    if(c.use==='tower'){out.push(P.box('hl:wood',fx+fw/2+.45,y-.2,fz+fd/2,fw-.9,.2,fd,0,{c:'#6a5038'}),
     P.box('hl:wood',fx+.45,y-.2,fz+fd/2+.45,.9,.2,fd-.9,0,{c:'#6a5038'}));}
    else{out.push(P.box('hl:wood',fx+fw/2,y-.2,fz+fd/2,fw,.2,fd,0,{c:'#6a5038'}));
     if(H.style.wear!=='scorched'){const n=Math.max(2,Math.round(fw/1.2));   /* the joists across the span, under the boards */
      for(let i=0;i<n;i++)out.push(P.box('poplar',fx+(i+.5)*fw/n,y-.45,fz+fd/2,.2,.25,fd+2*Math.min(iN,iS)*.8,0));}}
   }
   if(c.use==='tower'&&c.storeys>1){const lx=fx+.45,lz=fz+.35,top=M.floorAt(c,c.storeys-1);   /* the ladder up the tower */
    for(const s of[-.24,.24])out.push(P.box('ladder',lx+s,0,lz,.06,top+.9,.06,0));
    for(let y=.3;y<top+.8;y+=.3)out.push(P.box('ladder',lx,y,lz,.5,.04,.05,0));}
   if(H.slots[c.id+'.wall']==='rv_w_column'){   /* the dike posts stand proud at the corners and along the road face */
    for(const [x,z] of[[c.x,c.z],[c.x+c.w,c.z],[c.x,c.z+c.d],[c.x+c.w,c.z+c.d]])out.push(P.box('basalt',x,0,z,.5,h,.5,PI/6,{c:'#5e5a55'}));
    const n=Math.floor(c.w/1.8);for(let i=1;i<n;i++){const x=c.x+i*c.w/n;if(O.some(o=>o.cell===c.id&&o.ed==='S'&&Math.abs(o.x-x)<o.w/2+.3))continue;
     out.push(P.box('basalt',x,0,c.z+c.d+.1,.36,h,.22,0,{c:'#5e5a55'}));}}
  }
  return cuts;
 }

 /* ---- the roofs */
 function runs(H){
  const F=H.frame,done={},out=[];
  for(const c of F.cells){if(done[c.id])continue;const r=H.slots[c.id+'.roof'],run=[c];done[c.id]=1;
   if(/^rv_r_(turf|slab|canvas)$/.test(r)&&c.use!=='guard'&&c.use!=='tower'){let last=c;
    for(;;){const nx=F.cells.find(o=>!done[o.id]&&H.slots[o.id+'.roof']===r&&o.use!=='guard'&&Math.abs(o.z-c.z)<EPS&&Math.abs(o.d-c.d)<EPS&&
      Math.abs(M.cellH(o)-M.cellH(c))<EPS&&Math.abs(o.x-(last.x+last.w))<EPS);if(!nx)break;run.push(nx);done[nx.id]=1;last=nx;}}
   out.push({roof:r,cells:run});}
  return out;
 }
 const ROOF_M={rv_r_turf:'turf',rv_r_slab:'basalt',rv_r_canvas:'tarp'};
 const ROOF_T={rv_r_turf:.3,rv_r_slab:.14,rv_r_canvas:.04};
 const ROOF_C={rv_r_slab:{c:'#6e6a64'},rv_r_canvas:{c:'#4a4436'}};
 function gable(H,R,out){
  const r=R.roof,c0=R.cells[0],cN=R.cells[R.cells.length-1],x0=c0.x,x1=cN.x+cN.w,span=c0.d,h=M.cellH(c0),OH=.35;
  const cx=(x0+x1)/2,cz=c0.z+c0.d/2,ang=M.PARTS[r].pitch*PI/180,half=span/2+OH,rise=half*Math.tan(ang),t=ROOF_T[r];
  const slope=Math.hypot(half,rise),L=x1-x0+2*OH,o=ROOF_C[r]||null;
  for(const s of[-1,1]){const z=cz+s*half/2;
   out.push(P.box(ROOF_M[r],cx,h-OH*Math.tan(ang)+rise/2-t/2,z,L,t,slope,0,Object.assign({rx:s*ang},o||{})));}
  /* the gables: dry stone up to the ridge (canvas has timber ends) */
  for(const s of[-1,1])out.push(P.hip(r==='rv_r_canvas'?'hl:wood':'basalt',cx+s*((x1-x0)/2-M.wallT(H,s<0?c0:cN)/2),h,cz,M.wallT(H,c0)*.9,(span/2)*Math.tan(ang),span,0,{c:r==='rv_r_canvas'?TIMBER:tint(H,c0)}));
  /* the ceiling boards on the wall tops */
  const t0=M.wallT(H,c0);out.push(P.box('hl:wood',cx,h,cz,x1-x0-2*t0,.06,span-2*t0,0,{c:'#7a6248'}));
  return{top:h-OH*Math.tan(ang)+rise,cx,cz,x0,x1};
 }
 function towerTop(H,c,out){
  const r=H.slots[c.id+'.roof'],h=M.cellH(c),cx=c.x+c.w/2,cz=c.z+c.d/2,t=M.wallT(H,c);
  if(r==='rv_r_deck'){
   out.push(P.box('hl:wood',cx,h-.2,cz,c.w-2*t,.2,c.d-2*t,0,{c:'#6a5038'}),P.box('turf',cx,h,cz,c.w-2*t,.18,c.d-2*t,0));
   /* the parapet: plain wall carried up 0.9 m, no corbels, no machicolation (the crown is earned at home) */
   for(const ed of['S','N','E','W']){const L=M.lineOf(c,ed),x=L.ax==='x'?cx:L.k-L.n[0]*.25,z=L.ax==='x'?L.k-L.n[1]*.25:cz;
    out.push(P.box('basalt',x,h,z,L.ax==='x'?c.w:.5,.9,L.ax==='x'?.5:c.d-1,0,{c:tint(H,c)}));}
   return h+.9;
  }
  /* the hoarding: a timber fighting gallery cantilevered round the wall head under a low hip */
  out.push(P.box('hl:wood',cx,h-.2,cz,c.w-2*t,.2,c.d-2*t,0,{c:'#6a5038'}));
  out.push(P.box('hl:wood',cx,h,cz,c.w+1.4,.12,c.d+1.4,0,{c:'#5a4632'}));
  for(const ed of['S','N','E','W']){const L=M.lineOf(c,ed),off=.68,x=L.ax==='x'?cx:L.k+L.n[0]*off,z=L.ax==='x'?L.k+L.n[1]*off:cz;
   out.push(P.box('hl:wood',x,h+.12,z,L.ax==='x'?c.w+1.4:.08,1.3,L.ax==='x'?.08:c.d+1.4,0,{c:'#5a4632'}));
   for(const f of[-.35,.35]){const [bx,bz]=L.ax==='x'?[cx+f*c.w,L.k+L.n[1]*.35]:[L.k+L.n[0]*.35,cz+f*c.d];   /* the brackets under it */
    out.push(P.box('hl:wood',bx,h-.6,bz,.16,.6,.16,0,{c:'#4a3a2a'}));}}
  out.push(P.hip('hl:shingle',cx,h+1.42,cz,c.w+1.8,1.7,c.d+1.8,0,{c:'#6a5a48'}));
  return h+3.1;
 }
 function leanTo(H,c,out){
  const h=M.cellH(c),ang=18*PI/180,OH=.35,run=c.w+OH,rise=run*Math.tan(ang),slope=Math.hypot(run,rise);
  /* high against the tower (west), falling east */
  out.push(P.box('turf',c.x+run/2,h+rise/2-.15,c.z+c.d/2,c.d+2*OH,.3,slope,PI/2,{rx:ang}));
  out.push(P.box('basalt',c.x+c.w-.45,h,c.z+c.d/2,.9,.01+rise*.15,c.d,0,{c:tint(H,c)}));
  /* a boarded ceiling at the wall head: the guardroom under it, a loft for kit in the roof's wedge */
  const t=M.wallT(H,c);out.push(P.box('hl:wood',c.x+(c.w-t)/2,h-.08,c.z+c.d/2,c.w-t,.08,c.d-2*t,0,{c:'#6a5038'}));
  return h+rise;
 }
 function burnt(H,c,out){   /* the charred stumps of the joists and rafters on the wall tops */
  const h=M.cellH(c),n=Math.max(2,Math.floor(c.w/1.4));
  for(let i=0;i<n;i++){const x=c.x+(i+.5)*c.w/n;if(NB.u(H.seed,'stump'+c.id+i,0)<.35)continue;
   /* a joist that held spans the shell on the wall tops; one that burnt through lies where it fell, on the floor inside */
   const L=c.d*(.4+.5*NB.u(H.seed,'stumpL'+c.id+i,0));
   if(NB.u(H.seed,'stumpF'+c.id+i,0)<.5)out.push(P.box('dung',x,h-.2,c.z+c.d/2,.18,.2,c.d-.9,0,{c:'#241c18'}));
   else out.push(P.box('dung',Math.min(c.x+c.w-1.4,Math.max(c.x+1.4,x)),0,c.z+c.d/2+(NB.u(H.seed,'stumpZ'+c.id+i,0)-.5)*Math.max(0,c.d-2-L),.18,.2,Math.min(L,c.d-2),(NB.u(H.seed,'stumpR'+c.id+i,0)-.5)*.5,{c:'#241c18'}));}
  return h;
 }
 function roofs(H,out){
  const tops={};
  for(const R of runs(H)){
   const r=R.roof;
   if(r==='rv_r_none'){for(const c of R.cells)tops[c.id]={y:burnt(H,c,out)};continue;}
   if(R.cells[0].use==='tower'){tops[R.cells[0].id]={y:towerTop(H,R.cells[0],out),tower:true};continue;}
   if(R.cells[0].use==='guard'){tops[R.cells[0].id]={y:leanTo(H,R.cells[0],out)};continue;}
   const G=gable(H,R,out);for(const c of R.cells)tops[c.id]={y:G.top,ridge:G};
  }
  return tops;
 }

 /* ---- the openings' dress: a = {x, z, ry: outward, y: the storey's floor}, o = the opening (w, y0, y1) */
 function frame(a,o,out){
  for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*(o.w/2+.07),.05,a.y),.14,o.y1+.08,.12,a.ry,{c:TIMBER}));
  out.push(P.box('basalt',...pt(a,0,.06,a.y+o.y1),o.w+.6,.24,.26,a.ry,{c:'#6e6a64'}));   /* the lintel stone */
 }
 function leaf(a,o,out,c){out.push(P.box('hl:wood',...pt(a,0,-.05,a.y),o.w-.04,o.y1-.03,.06,a.ry,{c:c||'#5a4632',leaf:1}));}
 const OPEN={
  rv_d_plank(H,a,o,out){frame(a,o,out);leaf(a,o,out,'#5a4632');},
  rv_d_byre(H,a,o,out){frame(a,o,out);leaf(a,o,out,'#4e3e2c');},
  rv_d_barred(H,a,o,out){frame(a,o,out);leaf(a,o,out,'#4a3a2a');
   out.push(P.box('hl:wood',...pt(a,o.w/2+.42,.1,a.y),.1,1.3,.1,a.ry,{c:'#3a2c20'}),P.box('hl:wood',...pt(a,o.w/2+.6,.1,a.y),.1,1.3,.1,a.ry,{c:'#3a2c20'}));},
  /* the yett: an iron lattice swung back flat against the wall beside the door, the plank leaf shut behind it */
  rv_d_yett(H,a,o,out){frame(a,o,out);leaf(a,o,out,'#4a3a2a');
   const x0=-o.w/2-.25-o.w,hgt=o.y1-.05;
   for(let i=0;i<=5;i++)out.push(P.box('salvage',...pt(a,x0+i*o.w/5,.03,a.y+.03),.04,hgt,.04,a.ry,{c:IRON}));
   for(let j=0;j<=7;j++)out.push(P.box('salvage',...pt(a,x0+o.w/2,.07,a.y+.03+j*hgt/7-.02),o.w+.04,.04,.04,a.ry,{c:IRON}));},
  /* a hide flap rolled up over the opening by day; the room behind is lit by the smoke hole */
  rv_d_hide(H,a,o,out){out.push(P.box('felt',...pt(a,0,.1,a.y+o.y1-.3),o.w+.05,.26,.2,a.ry,{c:'#7a5a3e'}),P.box('poplar',...pt(a,0,.07,a.y+o.y1-.05),o.w+.2,.06,.06,a.ry));},
  rv_win_slit(H,a,o,out,t){out.push(P.box('felt',...pt(a,0,-t/2,a.y+o.y0),o.w,o.y1-o.y0,.02,a.ry,{c:PANE}),P.box('basalt',...pt(a,0,.06,a.y+o.y1),o.w+.4,.16,.2,a.ry,{c:'#6e6a64'}));},
  rv_win_vent(H,a,o,out,t){out.push(P.box('felt',...pt(a,0,-t/2,a.y+o.y0),o.w,o.y1-o.y0,.02,a.ry,{c:PANE}),P.box('basalt',...pt(a,0,.06,a.y+o.y1),o.w+.4,.16,.2,a.ry,{c:'#6e6a64'}));},
  rv_win_grille(H,a,o,out,t){for(let i=1;i<=3;i++)out.push(P.box('salvage',...pt(a,-o.w/2+i*o.w/4,.02,a.y+o.y0),.04,o.y1-o.y0,.04,a.ry,{c:IRON}));
   out.push(P.box('salvage',...pt(a,0,.02,a.y+(o.y0+o.y1)/2),o.w,.04,.04,a.ry,{c:IRON}));
   out.push(P.box('hl:wood',...pt(a,0,-t+.06,a.y+o.y0),o.w,o.y1-o.y0,.04,a.ry,{c:'#5a4632'}));},   /* the inner shutter, shut */
  rv_win_shutter(H,a,o,out,t){out.push(P.box('felt',...pt(a,0,-t/2,a.y+o.y0),o.w,o.y1-o.y0,.02,a.ry,{c:PANE}));
   for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,s*(o.w/2+.2),.04,a.y+o.y0),.38,o.y1-o.y0,.04,a.ry,{c:'#5a4632'}));
   out.push(P.box('basalt',...pt(a,0,.06,a.y+o.y1),o.w+.5,.18,.22,a.ry,{c:'#6e6a64'}));}
 };
 function dressOpenings(H,O,out){
  for(const o of O){if(o.kind==='inner')continue;const c=H.frame.cells.find(x=>x.id===o.cell);
   const a={x:o.x,z:o.z,ry:o.ry,y:o.y};OPEN[o.part](H,a,o,out,M.wallT(H,c));}
 }

 /* ---- the way up to a bastle's hall: a stone stair along the east gable to a landing at the door, or a ladder */
 function wayUp(H,O,out){
  const p=H.slots['ann.0'];if(!p)return;
  const c=H.frame.cells[0],door=O.find(o=>o.kind==='door'&&o.storey===1);if(!door)return;
  const X=c.x+c.w,y=door.y,col=tint(H,c);
  if(p==='rv_a_ladder'){const ang=Math.atan(1/y),L=Math.hypot(1,y);
   for(const s of[-.25,.25])out.push(P.box('poplar',X+1.0,0,door.z+s,.07,L,.07,PI/2,{rx:-ang}));
   const nR=Math.floor(L/.32);for(let i=1;i<nR;i++){const f=i/nR;out.push(P.box('poplar',X+1.0-f,f*y,door.z,.05,.05,.55,0));}
   out.push(P.box('hl:wood',X+.45,y-.12,door.z,.9,.12,1.1,0,{c:'#5a4632'}));   /* the sill board */
   return;}
  const n=Math.round(y/.19),rise=y/n,going=.28,zl=door.z+.65;
  out.push(P.box('basalt',X+.6,0,door.z,1.2,y,1.3,0,{c:col}));   /* the landing */
  for(let i=1;i<n;i++){const top=y-i*rise;out.push(P.box('basalt',X+.6,0,zl+(i-.5)*going,1.1,top,going,0,{c:col}));}
  out.push(P.box('basalt',X+1.17,y,door.z,.12,.8,1.3,0,{c:col}));   /* the landing's parapet */
 }

 /* ---- tops: a smoke hole on the ridge, a chimney on the west gable, the beacon on the tower */
 function topsOf(H,tops,out){
  for(const c of H.frame.cells){const p=H.slots[c.id+'.top'],T=tops[c.id];if(!p||!T||p==='rv_t_none')continue;
   if(p==='rv_t_smoke'){const x=T.ridge?(T.ridge.x0+T.ridge.x1)/2:c.x+c.w/2,z=T.ridge?T.ridge.cz:c.z+c.d/2;
    out.push(P.box('poplar',x,T.y-.1,z,.6,.35,.6,0,{c:'#3a3028'}),P.box('turf',x,T.y+.25,z,.9,.1,.9,0));}
   else if(p==='rv_t_chimney'){const x=c.x+.6,z=c.z+c.d/2;out.push(P.box('basalt',x,M.cellH(c)-.3,z,.9,T.y-M.cellH(c)+1.0,1.0,0,{c:tint(H,c)}));}
   else if(p==='rv_t_cresset'){const x=c.x+c.w-.5,z=c.z+.5;
    out.push(P.box('poplar',x,T.y-.4,z,.14,2.6,.14,0),P.box('salvage',x,T.y+2.1,z,.55,.4,.55,0,{c:IRON}),P.box('orange',x,T.y+2.3,z,.35,.3,.35,0));}
  }
 }

 /* ---- the dress: the red chalk, the turned disc, the tolled bales, the pennant, the lantern behind a yett */
 function dress(H,O,tops,out){
  const F=H.frame,c=F.cells[0],street=O.find(o=>o.kind==='door'&&o.ed==='S'&&o.storey===0)||O.find(o=>o.kind==='door');
  const st=H.style.stage,turned=st!=='bought-back';
  for(const k of Object.keys(H.slots).filter(k=>/^dress\./.test(k)).sort()){const p=H.slots[k];
   if(p==='rv_x_hand'&&street){const a={x:street.x,z:street.z,ry:street.ry,y:street.y};
    out.push(P.box('plaster',...pt(a,street.w/2+.55,.01,1.15),.18,.24,.02,a.ry,{c:CHALK}));}
   else if(p==='rv_x_tally'){const L=M.lineOf(c,'W'),a={x:L.k,z:c.z+c.d/2,ry:L.ry,y:0},rows=1+Math.floor(NB.u(H.seed,'tallyRows',0)*3);
    for(let r=0;r<rows;r++){const n=r<rows-1?10:3+Math.floor(NB.u(H.seed,'tallyN',r)*8),y=1.2+r*.36;
     for(let i=0;i<n;i++)out.push(P.box('plaster',...pt(a,-.9+i*.09,.01,y),.035,.26,.02,a.ry,{c:CHALK}));
     if(n===10)out.push(P.box('plaster',...pt(a,-.9+4.5*.09,.01,y+.11),.95,.035,.02,a.ry,{c:CHALK}));}}
   else if(p==='rv_x_disc'&&street){const a={x:street.x,z:street.z,ry:street.ry,y:street.y},y=a.y+street.y1+.45;
    out.push(P.cyl('brass',...pt(a,0,.03,y),.34,.04,a.ry,{rx:PI/2}));
    out.push(P.box('dark',...pt(a,0,.06,turned?y-.12:y+.12),.06,.06,.02,a.ry,{c:'#3a2a1a'}));}   /* the crest's foot: down while the disc is turned */
   else if(p==='rv_x_bales'){const d=O.find(o=>o.kind==='door'&&o.storey===0&&o.ed==='S');if(!d)continue;
    const a={x:d.x,z:d.z,ry:d.ry,y:0},cols=['#d8c27a','#8a2a3a','#e8e0c8','#3a5a7a'];
    for(let i=0;i<4;i++){const [x,yy,z]=pt(a,-1.6-.8*(i%2),.75+.7*Math.floor(i/2),0);
     out.push(P.box('felt',x,yy,z,.7,.55,.6,a.ry,{c:cols[i]}),P.box('plaster',x,yy+.555,z,.72,.02,.12,a.ry,{c:CHALK}));}}
   else if(p==='rv_x_lantern'){const Rm=F.cells[0],x=Rm.x+Rm.w/2,z=Rm.z+Rm.d;   /* on an iron bracket over the undercroft door, lighting the yett */
    out.push(P.box('salvage',x+.75,2.35,z+.22,.04,.04,.44,0,{c:IRON}),P.box('salvage',x+.75,2.05,z+.4,.03,.3,.03,0,{c:IRON}),
     P.box('brass',x+.75,1.78,z+.4,.22,.28,.22,0),P.box('orange',x+.75,1.82,z+.4,.14,.18,.14,0));}
   else if(p==='rv_x_pennant'){const T=tops[c.id];if(!T)continue;const x=c.x+.5,z=c.z+.5,y=T.y-.4;
    out.push(P.box('poplar',x,y,z,.1,3.4,.1,0));
    out.push(P.box('felt',x+.62,y+2.2,z,1.2,1.0,.03,0,{c:'#3a5a3a'}),P.box('felt',x+.62,y+2.1,z,1.2,.1,.035,0,{c:'#8a2a2a'}));
    /* the fir flown upside down: its point to the ground */
    out.push(P.hip('hl:wood',x+.62,y+2.6,z,.4,.4,.05,0,{c:'#c88c38',rx:PI}),P.box('hl:wood',x+.62,y+2.6,z,.08,.3,.05,0,{c:'#c88c38'}));}
   else if(p==='rv_x_woodpile'){const x=c.x-.7,z=c.z+c.d*.3;out.push(P.box('hl:logs',x,0,z,.9,.9,1.8,0));}
  }
 }

 function plan(H){
  const out=[],O=M.openings(H);
  const cuts=walls(H,out,O);
  const tops=roofs(H,out);
  dressOpenings(H,O,out);
  wayUp(H,O,out);
  topsOf(H,tops,out);
  dress(H,O,tops,out);
  const L=H.lot;
  return{prims:out,lot:{x0:-L.w/2,x1:L.w/2,z0:-L.d/2,z1:L.d/2},tris:NB.tris(out),cuts};
 }
 return{plan,CHALK,STONE,OPEN};
})();
if(typeof module!=='undefined')module.exports=RVPLAN;
