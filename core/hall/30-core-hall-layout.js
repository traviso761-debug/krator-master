// ================================================================= CORE — hall: a hall's rooms laid out, and its lights (KHALL.layout, KHALL.lights)
// [G data]: plain records; no three.js, no DOM. Every thing a room of a set-out hall (20-core-hall-plan.js) is counted to hold
// is set down in it: a seat a member, a bunk two sleepers, a strongbox, a rack six loadouts, a stall a mount, a shelf for
// every 400 kg. If a room cannot take what it is counted to hold, that is a fault of the plan, and the test fails. Every
// kit's (lifted from kits/xanadu/extra/88zb, 2026-12-07, for H3): a kit's spec names its own catalog pieces (PIECES below).
//   KHALL.layout(H, pieces)   {id, items: [item], counts: {room: {what: placed}}}
//      item {room, level, kind 'piece' | 'block', key (a catalog key) | block (what a drawer draws: seat, bed, workbench,
//            stall, shelf, gun, wain, walker, hull, booth, cell, tent, stack, lane, feature, standard, perch, hanglamp), holds,
//            x, y, z, ry, w, d, h, per}      y the room's floor; per: how many of `holds` one item stands for
//      pieces {bunk, strongbox, rack, counter, scale, desk, console, forge, still, paychest}: each {key, w, d} from the kit's
//             catalog, or absent: then a plain stand-in block of the same footprint is set down
//   KHALL.layoutFaults(H, L)   the rules: every count met; every item inside its room and clear of the others; a lamp in
//                              every room that holds anything, and nothing further than 9 m from one
//   KHALL.lights(H, L)   the lamps as light records ({hall, flames, outside}: the shape of kits/xanadu/extra/88wd, so one rig
//                        lights a temple and a hall): a lamp hung in every room, a forge's hearth, two lanterns at the gate
//   KHALL.lightFaults(H, Li, L)
(function(root){
 'use strict';
 const X=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!X)throw new Error('core/hall: 10-core-hall.js first');
 const R=v=>Math.round(v*100)/100;
 /* a catalog piece of a kit: its key where the kit names one (pieces), else a stand-in block of the same footprint */
 const PIECES={bunk:{w:1,d:2},strongbox:{w:.9,d:.55},rack:{w:1.2,d:.35},counter:{w:2.3,d:.75},scale:{w:1.05,d:.5},desk:{w:1.5,d:.7},console:{w:1.6,d:.8,block:'feature'},forge:{w:1.5,d:1},still:{w:1.3,d:.6},paychest:{w:1.5,d:.6}};
 let KIT=null;
 const P=(name,w,d,per,o)=>{const k=KIT&&KIT[name],f=k||PIECES[name];return Object.assign(k&&k.key?{piece:k.key}:{block:PIECES[name].block||name},{role:name,w:f.w==null?w:f.w,d:f.d==null?d:f.d,h:1,per:k&&k.per!=null?k.per:per==null?1:per,gap:.25,aisle:.8},o);};   /* a kit's bigger piece may hold more (per) */
 const B=(block,w,d,h,per,o)=>Object.assign({block,w,d,h,per:per==null?1:per,gap:.25,aisle:.8},o);
 /* what stands in a room for each thing it holds; a function where the size depends on who uses it (s: the tradition's scale) */
 const SPEC={seats:()=>B('seat',.5,.5,.45,1,{gap:.12,aisle:.45}),
  beds:s=>s>1?B('bed',R(1*s),R(2.1*s),R(.5*s),1,{aisle:.7*s}):P('bunk',1,2,2,{aisle:.7}),
  strongboxes:()=>P('strongbox',.9,.55,2,{aisle:.6}),   /* two high on a stone shelf */racks:()=>P('rack',1.2,.35,6,{aisle:.9}),
  counters:()=>P('counter',2.3,.75,1),scales:()=>P('scale',1.05,.5,1),desks:()=>P('desk',1.5,.7,1),
  hearths:()=>P('forge',1.5,1,1,{aisle:1.6,gap:1.2}),stills:()=>P('still',1.3,.6,1,{aisle:1.2,gap:.6}),
  benches:()=>B('workbench',1.8,.8,.85,1),bankers:()=>B('workbench',1.8,.8,.85,1),lathes:()=>B('workbench',1.8,.8,.95,1),tables:()=>B('workbench',1.8,.9,.8,1),
  mounts:s=>B('stall',R(2.4*Math.max(1,s)),3.2,1.4,1,{gap:0,aisle:1.6}),mules:()=>B('stall',1.6,2.2,1.2,1,{gap:0,aisle:1.2}),flyers:()=>B('perch',3.4,3.4,3,1,{gap:.6}),
  guns:()=>B('gun',1.6,3.4,1.2,1,{gap:1,aisle:1.2}),wains:()=>B('wain',2.6,6,2.4,1,{gap:.8,aisle:1}),walkers:()=>B('walker',5,6,5.2,1),hulls:()=>B('hull',3.4,12,2,1,{gap:1}),
  booths:()=>B('booth',2.6,2.6,2.2,1,{gap:.4,aisle:1.4}),cells:()=>B('cell',1.8,2.6,2.4,1,{gap:0,aisle:1}),tents:()=>B('tent',3.2,3.2,2.4,1,{gap:.6}),
  cots:()=>B('bed',.9,2,.5,1,{gap:.6,aisle:1.1}),volumes:()=>B('shelf',1.2,.45,2.2,250,{aisle:.9,gap:.05}),consoles:()=>P('console',1.6,.8,1,{h:1.8}),   /* the Order's chapters (60) */
  kg:()=>B('shelf',1.2,.45,1.8,400,{aisle:.8,gap:.05}),drawers:()=>B('shelf',1.2,.45,2,60,{aisle:.8,gap:.05}),lamps:()=>B('shelf',1.2,.45,1.8,60,{aisle:.8,gap:.05}),
  marks:()=>B('shelf',1.2,.45,2,200,{gap:.05}),charts:()=>B('shelf',1.2,.45,1.2,120,{gap:.05}),trophies:()=>B('shelf',1.2,.45,1.6,6,{gap:.05}),shelves:()=>B('shelf',1.2,.45,1.8,1,{gap:.05}),
  kits:()=>B('shelf',1.2,.45,1.6,4,{gap:.05}),baulks:()=>B('stack',1.2,4,1.2,24,{gap:.4}),pays:()=>P('paychest',1.5,.6,2400),
  lanes:()=>B('lane',1.4,12,.06,1,{gap:.1,aisle:.2}),standards:()=>B('standard',.25,.25,2.8,1,{gap:.35,wall:true}),
  pools:()=>B('feature',5,5,.4,1),walks:()=>B('feature',1.2,6,.3,1),winches:()=>B('feature',2,2,3,1),locks:()=>B('feature',2.4,3,2.4,1),stones:()=>B('feature',1.6,1.6,1.8,1),
  floors:()=>B('feature',4,4,.05,1),orreries:()=>B('feature',2.6,2.6,2.4,1),telescopes:()=>B('feature',1.6,2.4,2.2,1),hooks:()=>B('feature',.3,.3,2.2,1,{gap:.8})};
 X.LAYOUT_SPEC=SPEC;X.LAYOUT_PIECES=PIECES;
 /* counts that are not things on the floor: a strongroom's kilograms are in its strongboxes; a ward with nobody yet in its beds */
 const skip=(q,k)=>(k==='kg'&&q.holds.strongboxes!=null)||(k==='beds'&&q.holds.sleepers===0&&q.id!=='infirmary'&&q.id!=='guests');
 /* a grid of n footprints in a strip of a room: rows across the strip's short side, an aisle between rows */
 function grid(x0,x1,z0,z1,S,n){const best=[];
  for(const rot of[0,1]){const w=rot?S.d:S.w,d=rot?S.w:S.d,m=.3,W=x1-x0-2*m,D=z1-z0-2*m;if(W<w||D<d)continue;
   const nx=Math.floor((W+S.gap)/(w+S.gap)),nz=Math.floor((D+S.aisle)/(d+S.aisle));if(nx<1||nz<1)continue;
   const out=[];for(let k=0;k<nz&&out.length<n;k++)for(let i=0;i<nx&&out.length<n;i++)out.push({x:R(x0+m+w/2+i*(w+S.gap)),z:R(z0+m+d/2+k*(d+S.aisle)),ry:rot?R(Math.PI/2):0,w,d});
   if(out.length>best.length){best.length=0;for(const q of out)best.push(q);}if(best.length>=n)break;}
  return best;}
 X.layout=function(H,pieces){KIT=pieces||null;const F=H.frame,s=F.scale==null?1:F.scale,items=[],counts={};
  for(const q of F.rooms){const want=[];
   counts[q.id]={};const lw=q.x1-q.x0>=q.z1-q.z0;
   for(const k in q.holds){if(!SPEC[k]||skip(q,k))continue;const S=SPEC[k](s),n=Math.ceil(q.holds[k]/S.per);if(n<=0)continue;
    /* a thing that stands against a wall (a standard on its pole) goes along the room's back wall and takes no floor strip */
    if(S.wall){const L=(lw?q.x1-q.x0:q.z1-q.z0)-.6,cap=Math.floor((L+S.gap)/(S.w+S.gap)),m=Math.min(n,2*cap);counts[q.id][k]=m*S.per;
     for(let i=0;i<m;i++){const side=i%2,j=Math.floor(i/2),nn=Math.ceil(m/2),t=(j+.5)/nn,a=(lw?q.x0:q.z0)+.3+L*t,b0=lw?q.z0:q.x0,b1=lw?q.z1:q.x1,b=side?b1-.2:b0+.2;
      items.push({room:q.id,level:q.level,kind:'block',block:S.block,holds:k,wall:true,x:R(lw?a:b),y:q.y,z:R(lw?b:a),ry:0,w:S.w,d:S.d,h:S.h,per:S.per});}continue;}
    want.push({k,S,n,need:n*(S.w+S.gap)*(S.d+S.aisle)});}
   /* each kind a strip of the room along its longer side, by the floor it needs */
   const long=q.x1-q.x0>=q.z1-q.z0,L0=long?q.x0:q.z0,L1=long?q.x1:q.z1,tot=want.reduce((a,e)=>a+e.need,0);let c=L0;
   for(const e of want){const span=(L1-L0)*e.need/tot,a0=c,a1=c+span;c=a1;
    const g=long?grid(a0,a1,q.z0,q.z1,e.S,e.n):grid(q.x0,q.x1,a0,a1,e.S,e.n);counts[q.id][e.k]=g.length*e.S.per;
    for(const p of g)items.push(Object.assign({room:q.id,level:q.level,kind:e.S.piece?'piece':'block',holds:e.k,x:p.x,y:q.y,z:p.z,ry:p.ry,w:p.w,d:p.d,h:e.S.h,per:e.S.per},e.S.piece?{key:e.S.piece}:{block:e.S.block},e.S.role?{role:e.S.role}:{}));}
   /* lamps hung from the ceiling, one for every 28 m2, on the room's long axis */
   const sh=long?q.z1-q.z0:q.x1-q.x0,lg=long?q.x1-q.x0:q.z1-q.z0,rows=sh>12?2:1,nl=Math.max(1,Math.ceil(lg/8));
   for(let j=0;j<rows;j++)for(let i=0;i<nl;i++){const t=(i+.5)/nl,v=(j+.5)/rows,a=(long?q.x0:q.z0)+lg*t,b=(long?q.z0:q.x0)+sh*v;
    items.push({room:q.id,level:q.level,kind:'block',block:'hanglamp',holds:null,x:R(long?a:b),y:R(q.y+q.h-Math.min(.75,Math.max(.25,q.h-2.05))),z:R(long?b:a),ry:0,w:.25,d:.25,h:.4,per:0});}}
  KIT=null;return{id:H.id,items,counts};};
 X.layoutFaults=function(H,L,pieces){L=L||X.layout(H,pieces);KIT=pieces||null;const f=[],F=H.frame,s=F.scale==null?1:F.scale,by={};for(const q of F.rooms)by[q.id]=q;
  for(const q of F.rooms)for(const k in q.holds){if(!SPEC[k]||skip(q,k))continue;
   const got=(L.counts[q.id]||{})[k]||0;if(got<q.holds[k])f.push(q.id+': '+got+' of '+q.holds[k]+' '+k+' fit ('+q.area+' m2)');}
  const per={};
  for(const i of L.items){const q=by[i.room];if(!q){f.push('an item in no room: '+i.room);continue;}
   if(i.x-i.w/2<q.x0-.02||i.x+i.w/2>q.x1+.02||i.z-i.d/2<q.z0-.02||i.z+i.d/2>q.z1+.02)f.push(i.room+': a '+(i.key||i.block)+' outside the room');
   (per[i.room]=per[i.room]||[]).push(i);}
  for(const id in per){const A=per[id].filter(i=>i.block!=='hanglamp'&&!i.wall),lamps=per[id].filter(i=>i.block==='hanglamp');
   if(!lamps.length)f.push(id+': no lamp');
   for(let a=0;a<A.length;a++){if(!lamps.some(l=>Math.hypot(l.x-A[a].x,l.z-A[a].z)<=9))f.push(id+': a '+(A[a].key||A[a].block)+' further than 9 m from a lamp');
    for(let b=a+1;b<A.length;b++){const p=A[a],q2=A[b];if(Math.abs(p.x-q2.x)<(p.w+q2.w)/2-.02&&Math.abs(p.z-q2.z)<(p.d+q2.d)/2-.02)f.push(id+': two things in one place');}}}
  return f;};
 X.lights=function(H,L,pieces){L=L||X.layout(H,pieces);const F=H.frame,hall=[],flames=[],out=[],n={};
  const put=(list,kind,src,room,x,y,z,o)=>{const k=n[kind]=(n[kind]||0)+1;list.push(Object.assign({id:H.id+'/light/'+kind+'.'+(k-1),kind,src,room,x:R(x),y:R(y),z:R(z),
   colour:src==='hearth'?0xff9648:0xffbe6e,power:1,range:7,flicker:src==='hearth'?.6:.25,when:'always',shadow:false,from:kind,n:1},o));};
  for(const i of L.items){if(i.block==='hanglamp'){put(hall,'lamp','oil',i.room,i.x,i.y,i.z,{power:.9,range:9.5,from:'hanglamp'});flames.push([i.x,R(i.y+.1),i.z,.07]);}
   else if(i.role==='forge')put(hall,'hearth','hearth',i.room,i.x,i.y+.9,i.z,{power:1.4,range:7,from:i.key||'forge'});}
  const g=F.gate;for(const sx of[g.x0-.5,g.x1+.5])put(out,'porch','oil','outside',sx,F.heights.plinth+2.6,g.z+.4,{when:'night',power:1.2,range:9,from:'gate'});
  return{id:H.id,electric:false,hall,flames,outside:out,sums:{hall:hall.length,flames:flames.length,outside:out.length}};};
 X.lightFaults=function(H,Li,L,pieces){L=L||X.layout(H,pieces);Li=Li||X.lights(H,L);const f=[],by={},rooms={};for(const q of H.frame.rooms)by[q.id]=q;
  for(const l of Li.hall){const q=by[l.room];if(!q){f.push(l.id+': in no room');continue;}rooms[l.room]=1;
   if(l.x<q.x0||l.x>q.x1||l.z<q.z0||l.z>q.z1||l.y<q.y+.2||l.y>q.y+q.h)f.push(l.id+': outside its room');if(!(l.power>0&&l.range>=2))f.push(l.id+': no power or reach');}
  for(const q of H.frame.rooms)if(!rooms[q.id])f.push(q.id+': a room with no light');
  if(Li.outside.length<2)f.push('no lanterns at the gate');
  return f;};
 if(typeof module!=='undefined'&&module.exports)module.exports=X;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
