// ================================================================= CORE — the village houses' rooms (KHROOMS)
// [G data] The furnished ground storey of a village house (core/hamlet/rooms/README.md): its room, furniture and walk come
// from rooms.json (bake_rooms.js: kits/interiors' placer over the catalog), in the house's own frame (origin at its plot
// centre on the ground, +z its front; a piece turned by ry about (x, y, z) as Basis(UP, ry): local (u, v) goes to
// (x + u cos + v sin, z - u sin + v cos)). This turns a lot {id, key, x, y, z, ry} into the world: where it must stand so the
// ground never comes up through its floor (seat), the liner's quads (its floor, its four walls facing in with the street
// door's gap, its ceiling, the passage to the door the kit draws), the boxes a walker meets (walkBoxes: the walls cut at
// the door, every floor piece), the floor as a polygon, the entry flight, the pieces and the baked routes. No THREE, no
// DOM: the host draws (settlements/longsong 85i; godot/krator/hamlet_rooms.gd is its Godot twin, the same numbers).
//   KHROOMS.use(doc)            the rooms.json document (a page inlines it as KHAMLET_ROOMS_DATA)
//   KHROOMS.room(key)           the kind's room, or null;  KHROOMS.layout(key, id): the layout a house takes (FNV-1a of its id)
//   KHROOMS.seat(lot, H, cell)  {y, high, doorGround}: y the lot's seat or higher, its floor over H(x, z) under the room
//   KHROOMS.liner(lot)          {floors: [quad], walls: [quad]}, quad [A, B, C, D, n] world points, n its inward normal
//   KHROOMS.walkBoxes(lot, o)   [[x0, x1, z0, z1, y0, y1]]: the walls (o.foot under the floor) and the floor pieces, as
//                               cells of o.cell (0.25 m) along each turned face (core/walk blocks are axis-aligned)
//   KHROOMS.floorPoly(lot)      [[x, z, y], ...] the room's floor (KWALK.poly), the passage's (second), [] for none
//   KHROOMS.steps(lot, ground)  the entry flight: [{x, y (its top), z, ry, w, h, d}] down to `ground` from the door's sill
//   KHROOMS.pieces(lot)         [{key, variant, seed, x, y, z, ry, w, d, h, anchor, role}] in the world
//   KHROOMS.routes(lot)         [{to, pts: [[x, y, z], ...]}] from the street door to every usable piece, on the floor
//   KHROOMS.treads(lot)         the stairs inside and the decks the kit leaves open, drawn as boxes like steps' (a set's)
//   KHROOMS.strips(lot)         [{a: [x, z, y], b, w}] the walk's stairs and the kit's own flights (a set's; KWALK.strip)
//   KHROOMS.lamps(lot)          every room's lamp [x, y, z, range];  KHROOMS.lampAt(lot, x, y, z): the lamp of the room the
//                               point is in, or null
// THE SET FORM (a record with `set`: the Singing Gjar's chapel and chapter house, kit_rooms.py): many rooms on several
// storeys, its liner, solids (what a walker meets, less every room, passage and stairwell), walk and treads precomputed in
// the lot frame; the one-room fields (box, floor, ceil, door, outer) are its main room's, so a one-room check reads them.
const KHROOMS=(function(){'use strict';
 let D=null;
 const isSet=R=>!!(R&&R.set);
 const SIDE={'+z':[0,1],'-z':[0,-1],'+x':[1,0],'-x':[-1,0]};
 const fnv=s=>{let h=2166136261;for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619)>>>0;}return h>>>0;};
 const room=k=>(D&&D.rooms&&D.rooms[k])||null;
 const layout=(k,id)=>{const R=room(k);return R&&R.layouts.length?R.layouts[fnv(String(id==null?k:id))%R.layouts.length]:null;};
 // local (u, ly, v) of a lot to the world
 const W=(lot,u,y,v)=>{const c=Math.cos(lot.ry||0),s=Math.sin(lot.ry||0);return [lot.x+u*c+v*s,(lot.y||0)+y,lot.z-u*s+v*c];};
 const N=(lot,nu,nv)=>{const c=Math.cos(lot.ry||0),s=Math.sin(lot.ry||0);return [nu*c+nv*s,0,-nu*s+nv*c];};
 function seat(lot,H,cell){cell=cell==null?1:cell;const R=room(lot.key),y0=lot.y==null?0:lot.y;if(!R)return{y:y0,high:NaN,doorGround:NaN};
  if(isSet(R)){const at=(u,v)=>{const p=W(Object.assign({},lot,{y:0}),u,0,v);return H(p[0],p[2]);};let y=y0,hi=-Infinity;
   for(const Rm of R.rooms){const [x0,z0,x1,z1]=Rm.box,nx=Math.max(1,Math.ceil((x1-x0)/cell)),nz=Math.max(1,Math.ceil((z1-z0)/cell));let h=-Infinity;
    for(let j=0;j<=nz;j++)for(let i=0;i<=nx;i++)h=Math.max(h,at(x0+(x1-x0)*i/nx,z0+(z1-z0)*j/nz));hi=Math.max(hi,h);y=Math.max(y,h-Rm.floor+.03);}
   const F=R.foot,n=SIDE[F.side];return {y,high:hi,doorGround:at(F.at[0]+n[0]*1.2,F.at[1]+n[1]*1.2)};}
  const [x0,z0,x1,z1]=R.box,d=R.door,o=d.out||[d.x,d.z],n=SIDE[d.side],nx=Math.max(1,Math.ceil((x1-x0)/cell)),nz=Math.max(1,Math.ceil((z1-z0)/cell));
  let hi=-Infinity;const at=(u,v)=>{const p=W(Object.assign({},lot,{y:0}),u,0,v);return H(p[0],p[2]);};
  for(let j=0;j<=nz;j++)for(let i=0;i<=nx;i++)hi=Math.max(hi,at(x0+(x1-x0)*i/nx,z0+(z1-z0)*j/nz));
  hi=Math.max(hi,at(o[0],o[1]));
  return {y:Math.max(y0,hi-R.floor+.03),high:hi,doorGround:at(o[0]+n[0]*1.2,o[1]+n[1]*1.2)};}
 // the side's ends and inward normal in the room's frame
 function side(b,s){const [x0,z0,x1,z1]=b;return s==='+z'?[[x0,z1],[x1,z1],[0,-1]]:s==='-z'?[[x0,z0],[x1,z0],[0,1]]:s==='+x'?[[x1,z0],[x1,z1],[-1,0]]:[[x0,z0],[x0,z1],[1,0]];}
 // the door's gap on its side: [g0, g1] (room frame), t the side's direction, and the passage's depth to the kit's door
 function gap(R){const d=R.door,S=side(R.box,d.side),a=S[0],e=S[1],n=S[2],L=Math.hypot(e[0]-a[0],e[1]-a[1]),t=[(e[0]-a[0])/L,(e[1]-a[1])/L];
  const u=(d.x-a[0])*t[0]+(d.z-a[1])*t[1],g0=[a[0]+t[0]*(u-d.w/2),a[1]+t[1]*(u-d.w/2)],g1=[a[0]+t[0]*(u+d.w/2),a[1]+t[1]*(u+d.w/2)];
  const o=d.out||[d.x,d.z],depth=(o[0]-d.x)*-n[0]+(o[1]-d.z)*-n[1];return {a,e,n,t,g0,g1,depth:depth>.06?depth:0};}
 const P=(lot,p)=>W(lot,p[0],p[1],p[2]),Nq=(lot,n)=>Math.abs(n[1])>.5?[0,n[1],0]:N(lot,n[0],n[2]);
 function liner(lot){const R=room(lot.key),out={floors:[],walls:[]};if(!R)return out;
  if(isSet(R)){const q=Q=>[P(lot,Q[0]),P(lot,Q[1]),P(lot,Q[2]),P(lot,Q[3]),Nq(lot,Q[4])];
   for(const Q of R.liner.floors)out.floors.push(q(Q));for(const Q of R.liner.walls.concat(R.liner.ceils))out.walls.push(q(Q));return out;}
  const [x0,z0,x1,z1]=R.box,fy=R.floor,cy=R.ceil,up=[0,1,0],dn=[0,-1,0],q=(A,u0,v0,u1,v1,y)=>[W(lot,u0,y,v0),W(lot,u1,y,v0),W(lot,u1,y,v1),W(lot,u0,y,v1)];
  out.floors.push(q(0,x0,z0,x1,z1,fy+.012).concat([up]));if(R.open)return out;
  out.walls.push(q(0,x0,z0,x1,z1,cy).concat([dn]));
  const wall=(p0,p1,y0,y1,nl)=>{if(Math.hypot(p1[0]-p0[0],p1[1]-p0[1])<.01||y1-y0<.01)return;
   out.walls.push([W(lot,p0[0],y0,p0[1]),W(lot,p1[0],y0,p1[1]),W(lot,p1[0],y1,p1[1]),W(lot,p0[0],y1,p0[1]),N(lot,nl[0],nl[1])]);};
  const G=gap(R),dh=fy+R.door.h;
  for(const s of ['+z','-z','+x','-x']){const S=side(R.box,s);if(s!==R.door.side){wall(S[0],S[1],fy,cy,S[2]);continue;}
   wall(S[0],G.g0,fy,cy,S[2]);wall(G.g1,S[1],fy,cy,S[2]);wall(G.g0,G.g1,dh,cy,S[2]);
   if(G.depth){const o0=[G.g0[0]-G.n[0]*G.depth,G.g0[1]-G.n[1]*G.depth],o1=[G.g1[0]-G.n[0]*G.depth,G.g1[1]-G.n[1]*G.depth];
    wall(G.g0,o0,fy,dh,G.t);wall(o1,G.g1,fy,dh,[-G.t[0],-G.t[1]]);
    out.walls.push([W(lot,G.g0[0],dh,G.g0[1]),W(lot,G.g1[0],dh,G.g1[1]),W(lot,o1[0],dh,o1[1]),W(lot,o0[0],dh,o0[1]),dn]);
    out.floors.push([W(lot,G.g0[0],fy+.012,G.g0[1]),W(lot,G.g1[0],fy+.012,G.g1[1]),W(lot,o1[0],fy+.012,o1[1]),W(lot,o0[0],fy+.012,o0[1]),up]);}}
  return out;}
 // a turned rectangle (room frame: u0..u1 x v0..v1) as axis-aligned cells of `cell` in the world, y0..y1 over the lot
 function cells(lot,u0,u1,v0,v1,y0,y1,cell,out){const nu=Math.max(1,Math.ceil((u1-u0)/cell)),nv=Math.max(1,Math.ceil((v1-v0)/cell)),du=(u1-u0)/nu,dv=(v1-v0)/nv;
  const c=Math.abs(Math.cos(lot.ry||0)),s=Math.abs(Math.sin(lot.ry||0)),hx=(du*c+dv*s)/2,hz=(du*s+dv*c)/2,Y=lot.y||0;
  for(let i=0;i<nu;i++)for(let j=0;j<nv;j++){const p=W(lot,u0+du*(i+.5),0,v0+dv*(j+.5));out.push([p[0]-hx,p[0]+hx,p[2]-hz,p[2]+hz,Y+y0,Y+y1]);}}
 // A turned cell's world box overreaches the cell by up to 0.21 of its side, so the cells next to the room are small (`cell`,
 // a band `band` deep round the room's box; the pieces `pcell`) and the body's thickness beyond the band coarse (`far`, 1 m):
 // the overreach never comes into the room, and a thick body (a rich house's 10 m) is not 50 000 cells.
 function cellsUV(lot,u0,u1,v0,v1,y0,y1,cu,cv,out){const nu=Math.max(1,Math.ceil((u1-u0)/cu-1e-9)),nv=Math.max(1,Math.ceil((v1-v0)/cv-1e-9)),du=(u1-u0)/nu,dv=(v1-v0)/nv;
  const c=Math.abs(Math.cos(lot.ry||0)),s=Math.abs(Math.sin(lot.ry||0)),hx=(du*c+dv*s)/2,hz=(du*s+dv*c)/2,Y=lot.y||0;
  for(let i=0;i<nu;i++)for(let j=0;j<nv;j++){const p=W(lot,u0+du*(i+.5),0,v0+dv*(j+.5));out.push([p[0]-hx,p[0]+hx,p[2]-hz,p[2]+hz,Y+y0,Y+y1]);}}
 // a set's solids as cells: 1 m where the cell's reach stays clear of every void (room, passage, well) crossing its height,
 // else a quarter metre (its reach may come 5 cm past a void's face), else a tenth (whose reach, 5 cm at most, the walk's
 // clearance takes); square to the world, whole
 function setSolids(lot,R,foot,out){const k=Math.pow(Math.abs(Math.cos(lot.ry||0))+Math.abs(Math.sin(lot.ry||0)),2)-1,reach=a=>a/2*k+.005;
  // (only what a walker meets: a solid crossing a storey's walking band, a floor to 1.8 m over it; the slabs between the
  // storeys and the masses over the top one are no walker's)
  const bands=R.rooms.map(r=>r.floor).concat(R.walk.floors.map(f=>f[4]));
  for(const S of R.solids){const y0=S[4]<-50?-foot:S[4],y1=S[5];if(y1-y0<.01)continue;
   if(!bands.some(f=>y0<f+1.8&&y1>f+.02))continue;
   if(k<1e-6){cellsUV(lot,S[0],S[2],S[1],S[3],y0,y1,S[2]-S[0],S[3]-S[1],out);continue;}
   const act=R.voids.filter(v=>v[4]<y1-1e-6&&v[5]>y0+1e-6),clear=(a0,b0,a1,b1,r,rv)=>{rv=rv==null?r:rv;return !act.some(v=>v[0]<a1+r&&v[2]>a0-r&&v[1]<b1+rv&&v[3]>b0-rv);};
   // a thin solid (a wall between two rooms, a room's shell): slices a tenth long and its whole depth, when a slice's reach
   // (sideways a tenth's, along it the depth's) stays clear; else squares
   const sc=k/2,du=S[2]-S[0],dv=S[3]-S[1];
   if(Math.min(du,dv)<=.6){const along=du>=dv,L=along?du:dv,n=Math.max(1,Math.ceil(L/.1-1e-9)),st=L/n;
    for(let i=0;i<n;i++){const c=along?[S[0]+st*i,S[1],S[0]+st*(i+1),S[3]]:[S[0],S[1]+st*i,S[2],S[1]+st*(i+1)];
     const ok=along?clear(c[0],c[1],c[2],c[3],dv*sc,st*sc):clear(c[0],c[1],c[2],c[3],st*sc,du*sc);
     if(ok)cellsUV(lot,c[0],c[2],c[1],c[3],y0,y1,c[2]-c[0],c[3]-c[1],out);else for(let u=c[0];u<c[2]-1e-6;u+=.1)for(let v=c[1];v<c[3]-1e-6;v+=.1)cellsUV(lot,u,Math.min(u+.1,c[2]),v,Math.min(v+.1,c[3]),y0,y1,Math.min(.1,c[2]-u),Math.min(.1,c[3]-v),out);}
    continue;}
   const fill=(a0,b0,a1,b1,a)=>{for(let u=a0;u<a1-1e-6;u+=a)for(let v=b0;v<b1-1e-6;v+=a){const u1=Math.min(u+a,a1),v1=Math.min(v+a,b1);
     if(a<.11||clear(u,v,u1,v1,Math.max(0,reach(Math.max(u1-u,v1-v))-(a<.3?.05:0))))cellsUV(lot,u,u1,v,v1,y0,y1,u1-u,v1-v,out);
     else if(a>.5&&slices(u,v,u1,v1)){}else fill(u,v,u1,v1,a>.5?.25:.1);}};
   // a metre cell beside a void as slices a tenth across and its whole depth, square to the void's face: a slice reaches
   // a tenth's 5 cm toward the face and its depth's along it (into its neighbours); all of them clear, or none is used
   const slices=(u0,v0,u1,v1)=>{for(const along of [true,false]){const L=along?u1-u0:v1-v0,n=Math.max(1,Math.ceil(L/.1-1e-9)),st=L/n,C=[];
     for(let i=0;i<n;i++){const c=along?[u0+st*i,v0,u0+st*(i+1),v1]:[u0,v0+st*i,u1,v0+st*(i+1)];
      const th=Math.max(0,st*k/2-.045);   /* (toward the face: the tenth's 5 cm, as a tenth square's) */
      if(!(along?clear(c[0],c[1],c[2],c[3],(v1-v0)*k/2+.005,th):clear(c[0],c[1],c[2],c[3],th,(u1-u0)*k/2+.005))){C.length=0;break;}C.push(c);}
     if(C.length===n){for(const c of C)cellsUV(lot,c[0],c[2],c[1],c[3],y0,y1,c[2]-c[0],c[3]-c[1],out);return true;}}return false;};
   fill(S[0],S[1],S[2],S[3],1);}}
 function walkBoxes(lot,o){o=o||{};const R=room(lot.key),out=[];if(!R)return out;const cell=(o.cell == null ? .1 : o.cell),pcell=(o.pcell == null ? .1 : o.pcell),far=(o.far == null ? 1 : o.far),band=o.band==null?.4:o.band,foot=o.foot==null?1:o.foot;
  if(isSet(R))setSolids(lot,R,foot,out);else{
  const [x0,z0,x1,z1]=R.box,fy=R.floor,top=R.ceil+.3,T=.3,O=R.outer,ox0=Math.min(O[0],x0-T),oz0=Math.min(O[1],z0-T),ox1=Math.max(O[2],x1+T),oz1=Math.max(O[3],z1+T);
  // A cell of side a turned by the lot reaches a/2 ((|cos|+|sin|)^2 - 1) past its own face in the room's frame (up to a/2):
  // each tier starts that far back from the room's face, the coarse one behind the fine band, so no box comes into the room.
  const k=Math.pow(Math.abs(Math.cos(lot.ry||0))+Math.abs(Math.sin(lot.ry||0)),2)-1,reach=a=>a/2*k+.005;
  // a side's region [u0, u1, v0, v1] measured from the room's face (d0 at the face, away from it): [from, to] of its depth
  // (the reach into the room comes from a cell's length along the wall, a; its depth only reaches sideways, so a cell is
  // `a` along the wall and up to 2 m deep: sideways it reaches at most 1 m, less than the fine strip beside the passage)
  const tier=(s,u0,u1,v0,v1,y0,a,f,t,sq)=>{if(t-f<1e-6)return;let dd=sq?a:2;if(k<1e-6){a=Math.max(a,4);dd=4;}   /* square to the world: no reach, big boxes */
   if(s==='+z')cellsUV(lot,u0,u1,v0+f,v0+t,y0,top,a,dd,out);else if(s==='-z')cellsUV(lot,u0,u1,v1-t,v1-f,y0,top,a,dd,out);
   else if(s==='+x')cellsUV(lot,u0+f,u0+t,v0,v1,y0,top,dd,a,out);else cellsUV(lot,u1-t,u1-f,v0,v1,y0,top,dd,a,out);};
  // (beside the passage to the kit's door, `edge` (a or b: the region's end at the passage), a 1 m strip is fine through the
  // whole depth: the passage runs through it)
  const wall=(s,u0,u1,v0,v1,y0,edge)=>{if(u1-u0<1e-6||v1-v0<1e-6)return;const zs=s==='+z'||s==='-z',D=zs?v1-v0:u1-u0;
   if(edge){const L=zs?[u0,u1]:[v0,v1],S=1.2;if(L[1]-L[0]>S+.01){
     const near=edge==='b'?[L[1]-S,L[1]]:[L[0],L[0]+S],rest=edge==='b'?[L[0],L[1]-S]:[L[0]+S,L[1]];
     const sub=(a,b2)=>zs?[a,b2,v0,v1]:[u0,u1,a,b2];
     const n=sub(near[0],near[1]);tier(s,n[0],n[1],n[2],n[3],y0,cell*2,reach(cell*2),D,true);
     const r=sub(rest[0],rest[1]);wall(s,r[0],r[1],r[2],r[3],y0);return;}
    tier(s,u0,u1,v0,v1,y0,cell*2,reach(cell*2),D,true);return;}
   const b=Math.max(band,reach(far)+.05);tier(s,u0,u1,v0,v1,y0,cell,reach(cell),Math.min(D,b));tier(s,u0,u1,v0,v1,y0,far,b,D);};
  if(!R.open){const d=R.door,dw=d.w/2+.02,dh=fy+d.h;
   for(const s of ['+z','-z','+x','-x']){const r=s==='+z'?[ox0,ox1,z1,oz1]:s==='-z'?[ox0,ox1,oz0,z0]:s==='+x'?[x1,ox1,z0,z1]:[ox0,x0,z0,z1];
    if(s!==d.side){wall(s,r[0],r[1],r[2],r[3],-foot);continue;}
    if(s==='+z'||s==='-z'){wall(s,r[0],d.x-dw,r[2],r[3],-foot,'b');wall(s,d.x+dw,r[1],r[2],r[3],-foot,'a');wall(s,d.x-dw,d.x+dw,r[2],r[3],dh,'a');}
    else{wall(s,r[0],r[1],r[2],d.z-dw,-foot,'b');wall(s,r[0],r[1],d.z+dw,r[3],-foot,'a');wall(s,r[0],r[1],d.z-dw,d.z+dw,dh,'a');}}}}
  const L=layout(lot.key,lot.id);
  if(L)for(const p of L.pieces){if(p.anchor!=='floor')continue;const c=Math.cos(p.ry),s=Math.sin(p.ry),hw=p.w/2,hd=p.d/2;
   // the piece's footprint in the room's frame as its own turned cells: a cell's centre in the piece, cells of `pcell`
   const nu=Math.max(1,Math.ceil(p.w/pcell)),nv=Math.max(1,Math.ceil(p.d/pcell)),du=p.w/nu,dv=p.d/nv,ca=Math.abs(Math.cos((lot.ry||0)+p.ry)),sa=Math.abs(Math.sin((lot.ry||0)+p.ry));
   const hx=(du*ca+dv*sa)/2,hz=(du*sa+dv*ca)/2;
   for(let i=0;i<nu;i++)for(let j=0;j<nv;j++){const a=-hw+du*(i+.5),b=-hd+dv*(j+.5),q=W(lot,p.x+a*c+b*s,0,p.z-a*s+b*c);
    out.push([q[0]-hx,q[0]+hx,q[2]-hz,q[2]+hz,(lot.y||0)+p.y,(lot.y||0)+p.y+Math.max(.2,p.h)]);}}
  return out;}
 function floorPoly(lot){const R=room(lot.key);if(!R)return [];
  if(isSet(R))return R.walk.floors.map(([u0,v0,u1,v1,y])=>[[u0,v0],[u1,v0],[u1,v1],[u0,v1]].map(([u,v])=>{const p=W(lot,u,y,v);return [p[0],p[2],p[1]];}));const [x0,z0,x1,z1]=R.box,fy=R.floor,P=[[x0,z0],[x1,z0],[x1,z1],[x0,z1]].map(([u,v])=>{const p=W(lot,u,fy,v);return [p[0],p[2],p[1]];});
  // the passage through the body to the kit's door and on over the sill (the first tread's top, 0.3 m): a door on the box's
  // own edge (no passage) still has floor under its leaf
  // (it starts 0.1 m inside the room, so a point on the room's edge is on one of them, not between)
  const out=[P];if(!R.door)return out;const G=gap(R),k=G.depth+.3,o0=[G.g0[0]-G.n[0]*k,G.g0[1]-G.n[1]*k],o1=[G.g1[0]-G.n[0]*k,G.g1[1]-G.n[1]*k];
  const i0=[G.g0[0]+G.n[0]*.1,G.g0[1]+G.n[1]*.1],i1=[G.g1[0]+G.n[0]*.1,G.g1[1]+G.n[1]*.1];
  out.push([i0,i1,o1,o0].map(([u,v])=>{const p=W(lot,u,fy,v);return [p[0],p[2],p[1]];}));
  return out;}
 function steps(lot,ground){const R=room(lot.key),out=[];if(!R||ground==null||!isFinite(ground))return out;const d=R.door,F=isSet(R)?R.foot:null;
  // (a set's flight starts at the foot of the kit's own, when the house is seated over its ground)
  const o=F?F.at:d.out||[d.x,d.z],n=SIDE[F?F.side:d.side],fy=F?F.y:R.floor;
  const rise=(lot.y||0)+fy-ground;if(rise<.22)return out;const count=Math.min(14,Math.ceil(rise/.2)),r=rise/count,w=F?4:d.w+.5;
  for(let i=0;i<count;i++){const top=fy-r*i,c=[o[0]+n[0]*(.3*i+.15),o[1]+n[1]*(.3*i+.15)],h=top-(fy-rise)+.4,p=W(lot,c[0],top,c[1]);
   out.push({x:p[0],y:p[1],z:p[2],ry:(lot.ry||0)+Math.atan2(n[0],n[1]),w,h,d:.3});}
  return out;}
 function pieces(lot){const L=layout(lot.key,lot.id);if(!L)return [];
  return L.pieces.map(p=>{const q=W(lot,p.x,p.y,p.z);return {key:p.key,variant:p.variant,seed:p.seed,x:q[0],y:q[1],z:q[2],ry:(lot.ry||0)+p.ry,w:p.w,d:p.d,h:p.h,anchor:p.anchor,role:p.role};});}
 function routes(lot){const R=room(lot.key),L=layout(lot.key,lot.id);if(!L)return [];
  return L.routes.map(rt=>({to:rt.to,pts:rt.pts.map(p=>p.length>2?W(lot,p[0],p[1],p[2]):W(lot,p[0],R.floor,p[1]))}));}
 function treads(lot){const R=room(lot.key);if(!isSet(R))return [];
  return R.treads.map(t=>{const p=W(lot,t.u,t.y,t.v);return {x:p[0],y:p[1],z:p[2],ry:(lot.ry||0)+t.ry,w:t.w,h:t.h,d:t.d};});}
 function strips(lot){const R=room(lot.key);if(!isSet(R))return [];
  return R.walk.strips.map(s=>{const a=P(lot,[s.a[0],s.a[2],s.a[1]]),b=P(lot,[s.b[0],s.b[2],s.b[1]]);return {a:[a[0],a[2],a[1]],b:[b[0],b[2],b[1]],w:s.w};});}
 // the room of a set the world point is in (its index), or -1
 function roomAt(lot,x,y,z){const R=room(lot.key);if(!R)return -1;const c=Math.cos(lot.ry||0),s=Math.sin(lot.ry||0),dx=x-lot.x,dz=z-lot.z,
  u=dx*c-dz*s,v=dx*s+dz*c,ly=y-(lot.y||0),L=isSet(R)?R.rooms:R.open?[]:[R];
  for(let i=0;i<L.length;i++){const b=L[i].box;if(u>=b[0]&&u<=b[2]&&v>=b[1]&&v<=b[3]&&ly>=L[i].floor-.2&&ly<=L[i].ceil+.1)return i;}return -1;}
 function lamps(lot){const R=room(lot.key);if(!R)return [];if(!isSet(R)){const l=lamp(lot);return l?[l]:[];}
  return R.lamps.map(L=>{const p=W(lot,L[0],L[1],L[2]);return [p[0],p[1],p[2],L[3]];});}
 function lampAt(lot,x,y,z){const i=roomAt(lot,x,y,z);return i<0?null:lamps(lot)[i]||null;}
 // the room's lamp (Godot's OmniLight: its box's centre, 0.45 m under the ceiling) and its reach: [x, y, z, range]
 function lamp(lot){const R=room(lot.key);if(!R)return null;if(isSet(R)){const i=R.rooms.findIndex(r=>r.id===R.main),L=R.lamps[Math.max(0,i)],p=W(lot,L[0],L[1],L[2]);return [p[0],p[1],p[2],L[3]];}
  const [x0,z0,x1,z1]=R.box,p=W(lot,(x0+x1)/2,R.ceil-.45,(z0+z1)/2);
  return [p[0],p[1],p[2],Math.min(14,Math.max(4,Math.hypot(x1-x0,z1-z0)*.75))];}
 // is the world point (x, y, z) inside the lot's room (its box, between its floor and its ceiling)? An open room is no inside
 function inside(lot,x,y,z){return roomAt(lot,x,y,z)>=0;}
 const api={use:d=>{D=d;return api;},doc:()=>D,room,layout,fnv,seat,liner,walkBoxes,floorPoly,steps,pieces,routes,lamp,inside,toWorld:W,treads,strips,lamps,lampAt,roomAt,isSet:k=>isSet(room(k))};
 return api;})();
if(typeof KHAMLET_ROOMS_DATA!=='undefined')KHROOMS.use(KHAMLET_ROOMS_DATA);
if(typeof module!=='undefined')module.exports=KHROOMS;
