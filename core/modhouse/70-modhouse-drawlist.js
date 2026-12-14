/* ================================================================= CORE: modular houses, the draw list (KMODHOUSE.drawlist; P7)
   [G data]: plain records and pure functions; no three.js, no DOM. core/modhouse/PROPOSALS.md P7, the parts protocol as a DRAW LIST.

   A kit's drawer draws a record through a frame F (F.box, F.fr8, F.cone, F.window, F.door ...). Here F is a RECORDING frame:
   every call is kept as a primitive in the house's own frame (origin at the lot centre on the ground, +z the front, metres),
   so the kit's own drawer, unchanged, writes the house as data. Godot draws those primitives natively (godot/krator/modhouse/
   kmod_draw.gd, on KBuild), and a player's edit at run time is a precomputed delta: for every slot, every part the rules allow
   there is recorded and kept as {del, add} against the house as drawn. No GDScript twin of any kit.

     const DL = KMODHOUSE.drawlist;
     const F = DL.frame({hollow: true});            a recording frame (the Yuni engine's vocabulary; a kit's adapter may add more)
     kitDraw(F, H); const rec = F.done();           {prims, doors, unsupported}
     DL.key(p)                                      a primitive's canonical text (mm rounding), the unit of the diff
     DL.diff(a, b)                                  {del: [indices of a], add: [primitives of b]}: the multiset difference
     DL.recolour(a, b)                              {map: {old: new}, del, add} when b is a recoloured a plus a geometry diff
     DL.bill(prims, goods)                          {kg: {good: kg}, m3: {family: m3}}: solid volume x density by material family
     DL.ixPrims(B)                                  floors, partitions and stair treads from a kits/interiors planned building
     DL.pack(E, H, adapter, opts)                   the house's pack: prims, shell runs, doors, rooms, bill, and every slot's
                                                    and style axis's alternatives (see README.md, "The draw list")

   The primitive kinds (each with c: colour 0xRRGGBB and m: material family):
     box  {p:[x,y,z] base centre, s:[w,h,d], r: yaw | [rx,ry,rz] Euler YXZ}    frus  {.. t:[tx,tz] the top's scale}
     cyl  {p, s:[rx,h,rz], r, n}  cone {p, s:[r,h,r], r}  dome {p, s:[rx,ry,rz], r}  ball {p: centre, s:[rx,ry,rz]}
     beam {a, b, w, d}  (local x horizontal)   rod {a, b, r}
     pane {p: centre, n:[nx,nz], w, h}  door {p: sill centre, n, w, h, style, leaves, hinge}
     arch {p:[x,y0,z], ry, ow, oh, t, dep, ex}  disc {p, n, r, t}  quad {v:[a,b,c,d]}  tri {v:[a,b,c]}  light {p, amp, rad}
     g    {g: a geometry of the pack's library (lib[g] = {v, n, i, vol, tris}), M: [12] the 3x4 matrix by rows}: a kit captured
          through its sealed bundle (tools/modhouse/kit_capture.js) rather than drawn on this frame
   An adapter may give record(H) -> {prims, doors, unsupported} in place of draw(F, H) (the captured kits do).
   Test: node core/modhouse/test-drawlist.js. (File: core/modhouse/70-modhouse-drawlist.js) */
(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const r3=v=>Math.round(v*1000)/1000;
 const R3=a=>a.map(r3);
 const rot=r=>r==null?0:typeof r==='number'?r3(r):R3(r);

 /* ---------------------------------------------------------------- the recording frame */
 function frame(o){o=o||{};
  const prims=[],doors=[],unsupported={};
  let tag=null;
  const put=p=>{if(tag!=null)p.g=tag;prims.push(p);return p;};
  const c0=(c,d)=>c==null?(d==null?0x808080:d):c;
  const F={x:0,z:0,ry:0,y:0,hollow:!!o.hollow,variant:o.variant|0,seed:o.seed|0,ixItem:null,doors:[],doorIds:[]};
  F.tag=t=>{tag=t==null?null:String(t);};
  F.p=(lx,lz)=>[lx,lz];F.P=(lx,ly,lz)=>({x:lx,y:ly,z:lz});F.dir=(lx,lz)=>[lx,lz];
  F.rnd=()=>{throw new Error('drawlist: a recorded drawer must not draw from F.rnd (seed every choice by KRAND)');};
  F.rr=F.rnd;F.pick=F.rnd;F.chance=F.rnd;
  const solid=k=>(lx,ly,lz,w,h,d,r,c,f)=>put({k:'box',p:R3([lx,ly,lz]),s:R3([w,h,d]),r:rot(r),c:c0(c),m:f||'timber'});
  F.box=solid('box');
  const frus=(t,fd)=>(lx,ly,lz,w,h,d,r,c,f)=>put({k:'frus',p:R3([lx,ly,lz]),s:R3([w,h,d]),r:rot(r),t:[t,t],c:c0(c),m:f||fd});
  F.fr8=frus(.84,'timber');F.fr5=frus(.5,'timber');F.pyr=frus(.02,'thatch');
  const round=(k,fd)=>(lx,ly,lz,r0,h,r,c,f)=>put({k,p:R3([lx,ly,lz]),s:R3([r0,h,r0]),r:rot(r),c:c0(c),m:f||fd});
  F.cyl=round('cyl','timber');F.cone=round('cone','thatch');F.dome=round('dome','thatch');F.blob=round('dome','leafy');
  F.edome=(lx,ly,lz,sx,sy,sz,r,c,f)=>put({k:'dome',p:R3([lx,ly,lz]),s:R3([sx,sy,sz]),r:rot(r),c:c0(c),m:f||'adobe'});
  F.ball=(lx,ly,lz,r0,c,f)=>put({k:'ball',p:R3([lx,ly,lz]),s:R3([r0,r0,r0]),r:0,c:c0(c),m:f||'leafy'});
  F.beam=(ax,ay,az,bx,by,bz,w,d,c,f)=>{if(Math.hypot(bx-ax,by-ay,bz-az)<1e-4)return;put({k:'beam',a:R3([ax,ay,az]),b:R3([bx,by,bz]),w:r3(w),d:r3(d),c:c0(c),m:f||'timber'});};
  F.rod=(ax,ay,az,bx,by,bz,r0,c,f)=>{if(Math.hypot(bx-ax,by-ay,bz-az)<1e-4)return;put({k:'rod',a:R3([ax,ay,az]),b:R3([bx,by,bz]),r:r3(r0),c:c0(c),m:f||'timber'});};
  F.window=(lx,ly,lz,nx,nz,w,h,opt)=>{put({k:'pane',p:R3([lx,ly,lz]),n:R3([nx,nz]),w:r3(w),h:r3(h),c:0x9fb4c0,m:'glass'});};
  F.pane=(lx,ly,lz,nx,nz,w,h)=>{put({k:'pane',p:R3([lx,ly,lz]),n:R3([nx,nz]),w:r3(w),h:r3(h),c:0x9fb4c0,m:'glass'});};
  F.door=(lx,lz,nx,nz,w,h,col,ly,oo)=>{oo=oo||{};const style=oo.style||(w>1.75?'double':'plank');
   const d={k:'door',p:R3([lx,ly||0,lz]),n:R3([nx,nz]),w:r3(w),h:r3(h),style,leaves:style==='double'?2:1,hinge:oo.hinge||'left',
    c:c0(col,0x6a4e34),m:style==='mat'?'cloth':'plank'};
   put(d);const rec={at:d.p,n:d.n,w:d.w,h:d.h,style,to:oo.to||'interior',g:tag};doors.push(rec);
   F.doors.push([lx+nx*.9,ly||0,lz+nz*.9]);return rec;};
  F.opening=(lx,lz,nx,nz,w,h,ly,oo)=>{oo=oo||{};const rec={at:R3([lx,ly||0,lz]),n:R3([nx,nz]),w:r3(w),h:r3(h),style:oo.style||'open',to:oo.to||'interior',g:tag};
   doors.push(rec);F.doors.push([lx+nx*.9,ly||0,lz+nz*.9]);return rec;};
  F.archband=(fam,lx,ly,lz,face,ow,oh,t,dep,col,oo)=>{oo=oo||{};
   put({k:'arch',p:R3([lx,ly,lz]),ry:r3(face==null?0:face),ow:r3(ow),oh:r3(oh),t:r3(t),dep:r3(dep==null?0:dep),ex:oo.pointed==null?2:oo.pointed,c:c0(col),m:fam});};
  F.disc=(lx,ly,lz,nx,nz,r0,thick,col,fam)=>{put({k:'disc',p:R3([lx,ly,lz]),n:R3([nx,nz]),r:r3(r0),t:r3(thick||.3),c:c0(col),m:fam||'plaster'});};
  F.toron=(lx,ly,lz,nx,nz,len,r0)=>{const L=len||1.1,col=typeof TORONC!=='undefined'?TORONC[0]:(typeof PAL!=='undefined'&&PAL.timber?PAL.timber[0]:0x6a4e34);
   F.rod(lx-nx*.3,ly,lz-nz*.3,lx+nx*L,ly-.05,lz+nz*L,r0||.09,col,'timber');};
  F.lantern=(lx,ly,lz,amp,rad)=>{put({k:'light',p:R3([lx,ly,lz]),amp:r3(amp||1),rad:r3(rad||8),c:0xffd59a,m:'lamp'});};
  F.lamp=F.lantern;
  F.card=(lx,ly,lz,w,h,d,r)=>F.box(lx,ly,lz,w,h,d,r,0x2a2420,'dark');
  F.paneBox=(lx,ly,lz,w,h,d,r)=>F.box(lx,ly,lz,w,h,d,r,0x9fb4c0,'glass');
  F.doorway=(lx,ly,lz,w,h,d,r,oo)=>{oo=oo||{};F.box(lx,ly,lz,w,h,d,r,oo.col!=null?oo.col:0x6a4e34,oo.fam||'plank');};
  F.quad=(fam,a,b,c,d,col)=>{put({k:'quad',v:[R3(a),R3(b),R3(c),R3(d)],c:c0(col),m:fam});};
  F.tri=(fam,a,b,c,col)=>{put({k:'tri',v:[R3(a),R3(b),R3(c)],c:c0(col),m:fam});};
  F.mass=()=>{};
  /* what this frame cannot keep is counted, never silently dropped: a kit's adapter adds it, or the pack says so */
  for(const k of['tube','lathe','mcone','sector','archwall','arcade','tower','tree','roundWindow'])
   F[k]=function(){unsupported[k]=(unsupported[k]||0)+1;};
  F.done=()=>({prims,doors,unsupported});
  return F;}

 /* ---------------------------------------------------------------- keys and diffs */
 function key(p){const q={};for(const k of Object.keys(p).sort())if(k!=='g')q[k]=p[k];return JSON.stringify(q);}
 function gkey(p){const q={};for(const k of Object.keys(p).sort())if(k!=='g'&&k!=='c'&&k!=='m')q[k]=p[k];return JSON.stringify(q);}
 function diff(a,b){const pool=new Map();a.forEach((p,i)=>{const k=key(p);(pool.get(k)||pool.set(k,[]).get(k)).push(i);});
  const add=[];for(const p of b){const L=pool.get(key(p));if(L&&L.length)L.shift();else add.push(p);}
  const del=[];for(const L of pool.values())for(const i of L)del.push(i);del.sort((x,y)=>x-y);return{del,add};}
 /* b as a re-dressing of a: a map of looks (colour and material family, "c|m" -> [c, m]) read from primitives whose shape
    matches one to one, plus a shape diff; null when a look would have to go two ways (two roles shared one look in a and part
    in b), so a style edit is either a clean map that also re-dresses parts other edits add, or the pack says it cannot compose */
 const look=p=>p.c+'|'+p.m;
 function recolour(a,b){const pool=new Map();a.forEach((p,i)=>{const k=gkey(p);(pool.get(k)||pool.set(k,[]).get(k)).push(i);});
  const map={},used=new Set(),add=[];
  for(const p of b){const L=pool.get(gkey(p));if(!L||!L.length){add.push(p);continue;}
   let j=L.findIndex(i=>look(a[i])===look(p));if(j<0)j=0;const i=L.splice(j,1)[0];used.add(i);
   const ok=look(a[i]),nk=look(p);if(map[ok]!=null&&map[ok]!==nk)return null;map[ok]=nk;}
  const del=[];a.forEach((p,i)=>{if(!used.has(i))del.push(i);});
  /* a look the deleted primitives carry and the map moves would be moved twice over: not a map */
  const m={};for(const k in map)if(k!==map[k]){const q=map[k].split('|');m[k]=[+q[0],q[1]];}
  return{map:m,del,add};}
 /* ---------------------------------------------------------------- the bill of goods */
 /* solid density (kg/m3) and the trade good each material family is built of (godot/krator/item_catalog.gd's goods) */
 const FAM={adobe:['brick',1600],plaster:['brick',1650],relief:['clay',1700],paintcol:['clay',1700],paintbw:['clay',1700],
  mosaic:['fine-ceramics',2300],tile:['fine-ceramics',2000],timber:['timber',550],plank:['timber',550],bark:['timber',550],
  thatch:['thatch',150],cloth:['cloth',300],rope:['cordage',500],glass:['glass',2500],iron:['iron',7800],rust:['iron',7800],
  metal:['iron',7800],stone:['marble',2600],rock:['marble',2600],basalt:['marble',2900],concrete:['clay',2300],
  dark:null,lamp:null,leafy:null,glowmat:null};
 function vol(p){const s=p.s;switch(p.k){
  case'box':return s[0]*s[1]*s[2];
  case'frus':{const t=p.t||[1,1],a0=s[0]*s[2],a1=a0*t[0]*t[1];return s[1]*(a0+a1+Math.sqrt(a0*a1))/3;}
  case'cyl':return Math.PI*s[0]*s[2]*s[1];
  case'cone':return Math.PI*s[0]*s[2]*s[1]/3;
  case'dome':return 2/3*Math.PI*s[0]*s[1]*s[2]*.25; /* a shell, not a solid: a quarter of the cap's volume */
  case'ball':return 4/3*Math.PI*s[0]*s[1]*s[2];
  case'beam':return Math.hypot(p.b[0]-p.a[0],p.b[1]-p.a[1],p.b[2]-p.a[2])*p.w*p.d;
  case'rod':return Math.hypot(p.b[0]-p.a[0],p.b[1]-p.a[1],p.b[2]-p.a[2])*Math.PI*p.r*p.r;
  case'pane':return p.w*p.h*.004;
  case'door':return p.w*p.h*(p.m==='cloth'?.004:.06);
  case'arch':return(Math.PI/2*(p.ow+p.oh))*p.t*Math.max(.05,p.dep);
  case'disc':return Math.PI*p.r*p.r*p.t;
  case'g':{const L=LIB[p.g],M=p.M;if(!L||!L.vol)return 0;   /* a library shape: its volume times the matrix's determinant */
   return L.vol*Math.abs(M[0]*(M[5]*M[10]-M[6]*M[9])-M[1]*(M[4]*M[10]-M[6]*M[8])+M[2]*(M[4]*M[9]-M[5]*M[8]));}
  default:return 0;}}
 /* the geometry library 'g' primitives name (a captured kit's: tools/modhouse/kit_capture.js), for the bill */
 let LIB={};
 function useLib(L){LIB=L||{};return LIB;}
 function bill(prims,goods){const G=goods||FAM,kg={},m3={};
  for(const p of prims){const g=G[p.m];if(!g)continue;const v=vol(p);if(!(v>0))continue;
   m3[p.m]=(m3[p.m]||0)+v;kg[g[0]]=(kg[g[0]]||0)+v*g[1];}
  for(const k in kg)kg[k]=Math.round(kg[k]);for(const k in m3)m3[k]=r3(m3[k]);return{kg,m3};}
 function billDelta(a,b){const out={};for(const k of new Set(Object.keys(a.kg).concat(Object.keys(b.kg)))){const d=(b.kg[k]||0)-(a.kg[k]||0);if(d)out[k]=d;}return out;}

 /* ---------------------------------------------------------------- the interior's structure, from a planned building */
 function inPoly(x,z,P){let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];
  if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;}
 /* a slab (poly less holes) as boxes on the grid its own vertices make, merged along x */
 function slabBoxes(poly,holes,y,t,col,fam){const xs=new Set(),zs=new Set();
  for(const P of[poly].concat(holes||[]))for(const q of P){xs.add(r3(q[0]));zs.add(r3(q[1]));}
  const X=[...xs].sort((a,b)=>a-b),Z=[...zs].sort((a,b)=>a-b),out=[];
  for(let j=0;j+1<Z.length;j++){let run=null;const zc=(Z[j]+Z[j+1])/2;
   const flush=()=>{if(run){out.push({k:'box',p:R3([(run[0]+run[1])/2,y-t,zc]),s:R3([run[1]-run[0],t,Z[j+1]-Z[j]]),r:0,c:col,m:fam,g:'ix'});run=null;}};
   for(let i=0;i+1<X.length;i++){const xc=(X[i]+X[i+1])/2;
    const on=inPoly(xc,zc,poly)&&!(holes||[]).some(H=>inPoly(xc,zc,H));
    if(on){if(run&&Math.abs(run[1]-X[i])<1e-6)run[1]=X[i+1];else{flush();run=[X[i],X[i+1]];}}else flush();}
   flush();}
  return out;}
 /* a wall from a to b split round its openings (u from a, along the wall), the same cut the kits' hollow shells make */
 function wallBoxes(a,b,y,h,t,ops,col,fam,g){const L=Math.hypot(b[0]-a[0],b[1]-a[1]);if(L<1e-6)return[];
  const ux=(b[0]-a[0])/L,uz=(b[1]-a[1])/L,ry=Math.atan2(-uz,ux),out=[];
  const seg=(u0,u1,ya,yb)=>{if(u1-u0<.06||yb-ya<.06)return;const um=(u0+u1)/2;
   out.push({k:'box',p:R3([a[0]+ux*um,y+ya,a[1]+uz*um]),s:R3([u1-u0,yb-ya,t]),r:r3(ry),c:col,m:fam,g});};
  let u=0;for(const o of(ops||[]).slice().sort((p,q)=>p.u-q.u)){const s=Math.max(0,o.u-o.w/2),e=Math.min(L,o.u+o.w/2);
   seg(u,s,0,h);seg(s,e,0,o.y0);seg(s,e,o.y1,h);u=Math.max(u,e);}
  seg(u,L,0,h);return out;}
 function ixPrims(B,o){o=o||{};const col=o.col==null?0xd8ccb4:o.col,fam=o.fam||'plaster',floor=o.floorCol==null?0x9a7a56:o.floorCol,out=[];
  for(const f of B.floors||[])if(f.level>0)out.push(...slabBoxes(f.poly,f.holes,f.y,f.thick!=null?f.thick:B.slab!=null?B.slab:.2,floor,o.floorFam||'timber'));
  for(const w of B.walls||[]){if(w.kind==='exterior')continue;
   const ops=(w.openings||[]).map(q=>({u:q.u,w:q.w,y0:q.y0==null?0:q.y0,y1:q.y1==null?2.1:q.y1}));
   out.push(...wallBoxes(w.a,w.b,w.y,w.h,w.thick!=null?w.thick:B.partition!=null?B.partition:.12,ops,col,fam,'ix'));}
  for(const S of B.stairs||[]){const n=Math.max(2,S.risers|0),dx=(S.top[0]-S.foot[0])/n,dz=(S.top[1]-S.foot[1])/n,rise=(S.y1-S.y0)/n,
    run=Math.hypot(dx,dz),ry=r3(Math.atan2(S.dir[0],S.dir[1]));
   for(let i=0;i<n;i++)out.push({k:'box',p:R3([S.foot[0]+dx*(i+.5),S.y0+rise*i,S.foot[1]+dz*(i+.5)]),s:R3([S.w,rise+.04,run+.02]),r:ry,c:floor,m:o.floorFam||'timber',g:'ix'});}
  return out;}
 function ixRooms(B){return(B.rooms||[]).map(R=>({id:R.id.split('.').slice(-1)[0],kind:R.kind,level:R.level==null?null:R.level,y:r3(R.y),h:r3(R.h),
  poly:R.poly.map(R3),doors:(R.doors||[]).map(d=>({at:R3(d.at||[0,0]),w:r3(d.w==null?.9:d.w),to:String(d.to||'').split('.').slice(-1)[0]}))}));}

 /* ---------------------------------------------------------------- the pack */
 /* adapter: {kit, draw(F, H), shell?(H) -> {runs, match(prims) -> prims less the shell}, plan?(H) -> planned building | null,
    slotKind?(E, H, slot) -> the PARTS slot kind, styleAxes?(E, H) -> {axis: [values]}, goods?} */
 function drawHouse(E,H,A){let rec;if(A.record)rec=A.record(H);else{const F=frame({hollow:true});A.draw(F,H);rec=F.done();}let runs=[],prims=rec.prims;
  if(A.shell){const S=A.shell(H);runs=S.runs;prims=S.strip(prims);}
  let ix=null;if(A.plan){const B=A.plan(H);if(B)ix={prims:ixPrims(B,A.ixStyle&&A.ixStyle(H)),rooms:ixRooms(B),key:B.setItem&&B.setItem.key||null};}
  return{prims,runs,doors:rec.doors,unsupported:rec.unsupported,ix};}
 const opsOf=(runs,slot)=>{const out=[];runs.forEach((R,i)=>R.ops.forEach(o=>{if(o.slot===slot)out.push(Object.assign({run:i},o));}));return out;};
 function ixSame(a,b){return JSON.stringify(a&&a.rooms)===JSON.stringify(b&&b.rooms)&&JSON.stringify((a&&a.prims||[]).map(key))===JSON.stringify((b&&b.prims||[]).map(key));}
 function slotKindOf(E,H,slot){const p=E.PARTS[H.slots[slot]];return p?p.slot:null;}
 function pack(E,H,A,opts){opts=opts||{};const base=drawHouse(E,H,A),goods=A.goods||FAM;
  const all=base.prims.concat(base.ix?base.ix.prims:[]),B0=bill(all.concat(runPrims(base.runs)),goods);
  const out={id:H.id,kit:A.kit,wealth:H.wealth,seed:H.seed,world:H.world,signature:E.signature(H),lot:H.lot,
   frame:{kind:H.frame.kind,W:H.frame.W,D:H.frame.D,cx:H.frame.cx,cz:H.frame.cz,storeys:H.frame.storeys},
   style:H.style,slots:H.slots,prims:base.prims,runs:base.runs,doors:base.doors,ix:base.ix,bill:B0,alts:{},groups:{},clash:[],styleAlts:{},own:{},unsupported:base.unsupported};
  if(opts.alts===false)return out;
  const own={};
  const alt=(N)=>{const D=drawHouse(E,N,A),d=diff(base.prims,D.prims),r={del:d.del,add:d.add};
   const BN=bill(D.prims.concat(D.ix?D.ix.prims:[],runPrims(D.runs)),goods);r.bill=billDelta(B0,BN);
   if(!ixSame(base.ix,D.ix))r.ix=D.ix;return{r,D};};
  /* the targets: every slot alone, and the kit's groups (slots a rule makes change together: Yuni's storey of windows) */
  const targets=[];
  for(const slot of Object.keys(H.slots).sort()){const kind=(A.slotKind||slotKindOf)(E,H,slot);if(kind)targets.push({id:slot,slots:[slot],kind});}
  for(const g of(A.groups?A.groups(E,H):[]))if(g.slots.length>1){targets.push({id:g.id,slots:g.slots.slice().sort(),kind:g.kind,group:true});out.groups[g.id]=g.slots.slice().sort();}
  const edited={};   /* id -> part -> the record, for the clash check */
  for(const T of targets){const cur=H.slots[T.slots[0]],alts={};
   for(const part of Object.keys(E.PARTS).sort()){if(E.PARTS[part].slot!==T.kind)continue;
    if(!T.group&&part===cur)continue;if(T.group&&T.slots.every(sl=>H.slots[sl]===part))continue;
    let N=H;for(const sl of T.slots)N=E.edit(N,{slot:sl,part});if(E.validate(N).length)continue;
    const{r,D}=alt(N);r.ops=[];for(const sl of T.slots)r.ops.push(...opsOf(D.runs,sl));
    const mine=o=>T.slots.indexOf(o.slot)>=0;
    const sh=D.runs.length===base.runs.length&&D.runs.every((R,i)=>R.ops.filter(o=>!mine(o)).length===base.runs[i].ops.filter(o=>!mine(o)).length);
    if(!sh)r.runs=D.runs;   /* the shell moved beyond these slots' own openings: the alternative carries every run */
    alts[part]=r;(edited[T.id]||(edited[T.id]={}))[part]=T.slots;
    if(!T.group)for(const i of r.del)(own[T.id]||(own[T.id]=new Set())).add(i);}
   if(Object.keys(alts).length)out.alts[T.id]=alts;}
  /* two edits each sound on the house as drawn, unsound together (a rule across slots): Godot refuses the second */
  const ids=Object.keys(edited).sort(),clash=[],quick=A.withoutPlanner||(f=>f());
  /* the rules never read the planned interior, so the clash check runs without the planner (adapter.withoutPlanner) */
  quick(()=>{for(let i=0;i<ids.length;i++)for(let j=i+1;j<ids.length;j++){const a=ids[i],b=ids[j];
   const sa=out.groups[a]||[a],sb=out.groups[b]||[b];if(sa.some(x=>sb.indexOf(x)>=0))continue;
   for(const pa of Object.keys(edited[a]))for(const pb of Object.keys(edited[b])){let N=H;
    for(const sl of sa)N=E.edit(N,{slot:sl,part:pa});for(const sl of sb)N=E.edit(N,{slot:sl,part:pb});
    if(E.validate(N).length)clash.push(a+'='+pa+' '+b+'='+pb);}}});
  /* with no shell (a captured kit draws its walls as shapes), two edits that take away the same shape (a wall piece between two
     windows, each cutting it its own way) cannot both apply: the second is refused */
  if(!A.shell)overlapClash(out.alts,out.groups,clash);
  out.clash=clash;
  for(const s in own)out.own[s]=[...own[s]].sort((a,b)=>a-b);
  const axes=A.styleAxes?A.styleAxes(E,H):{};
  for(const axis of Object.keys(axes).sort()){const vals={};
   for(const v of axes[axis]){if(v===H.style[axis])continue;const N=E.edit(H,{style:axis,value:v});if(E.validate(N).length)continue;
    const D=drawHouse(E,N,A),rc=recolour(base.prims,D.prims);
    const r=rc?{map:rc.map,del:rc.del,add:rc.add}:Object.assign({whole:true},diff(base.prims,D.prims));
    if(rc){/* the runs' looks must follow the same map, or the style cannot compose */
     const bad=D.runs.some((R,i)=>{const B=base.runs[i];if(!B)return true;const t=rc.map[B.c+'|'+B.m];return t?(t[0]!==R.c||t[1]!==R.m):(B.c!==R.c||B.m!==R.m);});
     if(bad){r.whole=true;}}
    r.bill=billDelta(B0,bill(D.prims.concat(D.ix?D.ix.prims:[],runPrims(D.runs)),goods));if(!ixSame(base.ix,D.ix))r.ix=D.ix;
    vals[v]=r;
    /* a style sound alone, unsound with an edit (Yuni: a tile crown wants the tile dress) */
    quick(()=>{for(const id of Object.keys(edited))for(const pa of Object.keys(edited[id])){let M=N;for(const sl of edited[id][pa])M=E.edit(M,{slot:sl,part:pa});
     if(E.validate(M).length)clash.push(id+'='+pa+' style:'+axis+'='+v);}});}
   if(Object.keys(vals).length)out.styleAlts[axis]=vals;}
  if(!A.shell){const sa={};for(const ax in out.styleAlts)sa['style:'+ax]=out.styleAlts[ax];overlapClash(Object.assign({},out.alts,sa),out.groups,clash,true);}
  return out;}
 function overlapClash(alts,groups,clash,styles){const have=new Set(clash),ids=Object.keys(alts).sort();
  const sl=id=>groups[id]||(id.startsWith('style:')?[]:[id]);
  for(let i=0;i<ids.length;i++)for(let j=i+1;j<ids.length;j++){const a=ids[i],b=ids[j];
   if(styles&&!a.startsWith('style:')&&!b.startsWith('style:'))continue;
   const sa=sl(a),sb=sl(b);if(sa.some(x=>sb.indexOf(x)>=0))continue;
   for(const pa of Object.keys(alts[a])){const D=new Set(alts[a][pa].del);if(!D.size)continue;
    for(const pb of Object.keys(alts[b])){if(!alts[b][pb].del.some(x=>D.has(x)))continue;
     const ka=a.startsWith('style:')?a+'='+pa:a+'='+pa,kb=b.startsWith('style:')?b+'='+pb:b+'='+pb;
     const k=(a.startsWith('style:')&&!b.startsWith('style:'))?kb+' '+ka:ka+' '+kb;if(!have.has(k)){have.add(k);clash.push(k);}}}}}
 /* a shell run as the boxes Godot will build from it (for the bill and the tests) */
 function runPrims(runs){const out=[];for(const R of runs||[])out.push(...wallBoxes(R.a,R.b,R.y,R.h,R.t,R.ops,R.c,R.m,'shell'));return out;}

 /* ---------------------------------------------------------------- applying edits, as Godot does (kmod_draw.gd is its twin) */
 /* edits: [{slot, part} | {group, part} | {style, value}], in order; a later edit of a slot replaces an earlier one. Returns
    {prims, runs, ix, slots, stale}: stale lists the edits refused, the same ones Godot refuses: a part the pack recorded no
    alternative for, a style that cannot compose, a slot inside a group already edited, a pair the pack lists as a clash, a
    second edit that re-plans the interior (the pack planned each such edit alone). */
 function apply(P,edits){let runs=JSON.parse(JSON.stringify(P.runs)),ix=P.ix;
  const groups=P.groups||{},clash=new Set(P.clash||[]),bad=[],slotsNow=Object.assign({},P.slots);
  const chosen=new Map();   /* id -> {A, part, slots} in the order chosen */
  const clashes=(id,part)=>{for(const[k,v]of chosen){
   const a=id+'='+part,b=k+'='+v.part;if(clash.has(a+' '+b)||clash.has(b+' '+a))return true;}return false;};
  for(const e of edits||[]){
   if(e.slot!=null||e.group!=null){const id=e.group!=null?e.group:e.slot,sl=groups[id]||[id];
    if(e.group!=null&&!groups[id]){bad.push(e);continue;}
    if(e.slot!=null&&[...chosen.entries()].some(([k,v])=>k!==id&&v.slots.length>1&&v.slots.indexOf(id)>=0)){bad.push(e);continue;}
    const same=sl.every(x=>P.slots[x]===e.part);
    const A=same?{del:[],add:[],ops:[].concat(...sl.map(x=>opsOf(P.runs,x)))}:P.alts[id]&&P.alts[id][e.part];
    if(!A){bad.push(e);continue;}
    chosen.delete(id);if(e.group!=null)for(const x of sl)chosen.delete(x);
    if(!same&&clashes(id,e.part)){bad.push(e);continue;}
    /* the pack planned the interior for one edit that moves it, not for two: a second is refused */
    if(!same&&A.ix&&[...chosen.entries()].some(([k,v])=>k!==id&&v.A.ix)){bad.push(e);continue;}
    if(same)continue;
    chosen.set(id,{A,part:e.part,slots:sl});for(const x of sl)slotsNow[x]=e.part;}
   else if(e.style!=null){const k='style:'+e.style;
    if(e.value===P.style[e.style]){chosen.delete(k);continue;}
    const A=P.styleAlts[e.style]&&P.styleAlts[e.style][e.value];
    if(!A||A.whole){bad.push(e);continue;}
    if(A.ix&&[...chosen.entries()].some(([q,v])=>q!==k&&v.A.ix)){bad.push(e);continue;}
    chosen.delete(k);if(clashes(k,e.value)){bad.push(e);continue;}chosen.set(k,{A,part:e.value,slots:[]});}}
  for(const v of chosen.values())for(const x of v.slots)slotsNow[x]=v.part;
  const del=new Set(),adds=[],cmap={};
  for(const[k,v]of chosen){const A=v.A;
   for(const i of A.del)del.add(i);for(const p of A.add)adds.push(Object.assign({},p));
   if(A.map)for(const c in A.map)cmap[c]=A.map[c];
   if(A.ix)ix=A.ix;
   if(A.runs)runs=JSON.parse(JSON.stringify(A.runs));
   else if(A.ops&&!k.startsWith('style:')){runs.forEach(R=>{R.ops=R.ops.filter(o=>v.slots.indexOf(o.slot)<0);});
    for(const o of A.ops){const q=Object.assign({},o);const ri=q.run;delete q.run;runs[ri].ops.push(q);}}}
  let prims=P.prims.filter((p,i)=>!del.has(i)).map(p=>Object.assign({},p)).concat(adds);
  /* a style's map re-dresses the base's looks: the base's primitives, the parts other edits added, and the walls */
  if(Object.keys(cmap).length){for(const p of prims){const t=cmap[p.c+'|'+p.m];if(t){p.c=t[0];p.m=t[1];}}
   for(const R of runs){const t=cmap[R.c+'|'+R.m];if(t){R.c=t[0];R.m=t[1];}}}
  runs.forEach(R=>R.ops.sort((a,b)=>a.u-b.u));
  return{prims,runs,ix,slots:slotsNow,stale:bad};}

 KMH.drawlist={version:1,useLib,frame,key,gkey,diff,recolour,bill,billDelta,FAM,vol,ixPrims,ixRooms,slabBoxes,wallBoxes,runPrims,pack,apply,drawHouse};
})();
if(typeof module!=='undefined')module.exports=(typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js')).drawlist;
