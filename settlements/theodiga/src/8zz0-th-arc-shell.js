/* ================================================================= THEODIGA TODAY: the dam's inhabited parts, drawn from the plan
   [host] The one plan (2026-12-08; settlements/theodiga/asbuilt/REVIEW.md, sections 2 and 3): the clergy's levels are
   TH_ARC_PROGRAM's units (GENERATED from theodiga_blueprint.py, "THE DAM'S ONE PLAN"), planned into storeys by TH_ARC
   (src/43-th-arc.js) on kits/ancients-interiors' plates; the interiors pass draws their floors and partitions. The dam's
   builder (kits/ancients/targets/theodiga/77-dam.js, buildDam) drew the same parts from its own numbers, and the two did not
   agree: solid crest blocks with no doorways, fin heads with slabs every 8 m under storeys every 3.6 m, fin heads run into
   the dam's face and under the crest, the dam's inner skin through the gallery. On this page buildDam leaves out what a unit
   with `shell` inhabits (TH_ARC_SHELL.has) and calls TH_ARC_SHELL.draw, which draws round every storey of those units:
     the outer wall on the storey's outline, 0.3 m thick and outside it, from the storey's floor slab to the next one's,
     opened at every way out that lies on that line (any unit's on that storey: a gallery room's door goes through its own
     wall and the Long Gallery's), a lintel over each opening;
     the roof over the top storey, its underside the top rooms' ceiling.
   No rng(): the plates are hashed (AI.h01), the walls are the plan's. TH_ARC_SHELL.inside(x, y, z) says whether a point is in a
   unit's volume (buildDam keeps its ruin dressing out of the rooms with it). */
var TH_ARC_SHELL=(function(){
 const T=.3,SLAB=.3,DOOR_H=2.4,MATCH=1.2;
 const on=()=>typeof TH_ARC!=='undefined'&&typeof TH_ARC_PROGRAM!=='undefined'&&typeof KratorAncientsInteriors!=='undefined';
 let UNITS=null;
 const units=()=>{if(UNITS)return UNITS;UNITS={};if(on())for(const u of TH_ARC_PROGRAM)if(u.shell)UNITS[u.id]=u;return UNITS;};
 const has=id=>!!units()[id];
 const unit=id=>units()[id]||null;
 /* a point inside a unit's volume (its widest outline's box, floor slab to roof) */
 let BOX=null;
 function inside(x,y,z,pad){pad=pad==null?0:pad;if(!BOX){BOX=[];for(const id in units()){const u=UNITS[id],O=TH_ARC.outline(u),xs=O.map(q=>q[0]),zs=O.map(q=>q[1]);
    BOX.push([Math.min(...xs),Math.max(...xs),Math.min(...zs),Math.max(...zs),u.y0-SLAB,u.y0+u.n*u.h,u.shape==='arc'?u:null]);}}
  for(const b of BOX){if(y<b[4]-pad||y>b[5]+pad||x<b[0]-pad||x>b[1]+pad||z<b[2]-pad||z>b[3]+pad)continue;
   if(b[6]){const zc=-140*(1-Math.pow(x/320,2));if(z<zc+b[6].za-pad||z>zc+Math.max(...(b[6].zbs||[b[6].zb]))+pad)continue;}
   return true;}
  return false;}
 const area=P=>{let a=0;for(let i=0;i<P.length;i++){const p=P[i],q=P[(i+1)%P.length];a+=p[0]*q[1]-q[0]*p[1];}return a/2;};
 /* one straight piece of wall, centred on the line a-b offset outward by n * T/2, from y0 to y1 */
 function piece(out,a,b,n,y0,y1,ext0,ext1){const dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz);if(L<.05||y1-y0<.05)return;
  const ux=dx/L,uz=dz/L,s0=-ext0,s1=L+ext1,cx=a[0]+ux*(s0+s1)/2+n[0]*T/2,cz=a[1]+uz*(s0+s1)/2+n[1]*T/2;
  out.push({p:[cx,(y0+y1)/2,cz],ry:Math.atan2(-dz,dx),s:[s1-s0,y1-y0,T]});}
 /* the walls round one storey's outline, opened at the doors on it */
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 /* an edge another unit's storey lies against (the Long Gallery beside an inset gallery room) is that unit's to wall: left open */
 function storeyWalls(out,O,y,clear,top,doors,others){const A=area(O),N=O.length,yb=y-SLAB,yt=y+clear+(top?SLAB:0);
  for(let i=0;i<N;i++){const a=O[i],b=O[(i+1)%N],dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz);if(L<.02)continue;
   const ux=dx/L,uz=dz/L,n=A>0?[uz,-ux]:[-uz,ux],mx=(a[0]+b[0])/2+n[0]*.45,mz=(a[1]+b[1])/2+n[1]*.45;
   if(others.some(P=>inPoly(P,mx,mz)))continue;
   /* the openings on this edge: a door within MATCH of its line, inside its run */
   const gaps=[];for(const D of doors){const t=(D.at[0]-a[0])*ux+(D.at[1]-a[1])*uz,off=Math.abs((D.at[0]-a[0])*n[0]+(D.at[1]-a[1])*n[1]);
    if(off<=MATCH&&t>-.2&&t<L+.2)gaps.push([Math.max(0,t-D.w/2-.1),Math.min(L,t+D.w/2+.1)]);}
   gaps.sort((p,q)=>p[0]-q[0]);
   const at=t=>[a[0]+ux*t,a[1]+uz*t];let s=0;
   for(const g of gaps){if(g[0]>s)piece(out,at(s),at(g[0]),n,yb,yt,s===0?T:0,0);
    /* under the opening, the floor slab's edge; over it, the lintel */
    piece(out,at(g[0]),at(g[1]),n,yb,y,0,0);piece(out,at(g[0]),at(g[1]),n,y+DOOR_H,yt,0,0);s=Math.max(s,g[1]);}
   if(s<L)piece(out,at(s),b,n,yb,yt,s===0?T:0,T);}}
 /* draw: o.kput(name, pos, quat, scale), o.wall the kit item, o.slab(poly, y0, t) a geometry, o.mesh(geoms) */
 function draw(o){if(!on())return null;const AI=KratorAncientsInteriors,B=TH_ARC.buildings(AI),U=units(),out=[],roofs=[];
  /* every way out, by storey height */
  const doors=new Map();
  for(const b of B){if(!U[b.id])continue;for(const st of b.storeys){const k=st.y.toFixed(2);for(const R of st.rooms)for(const D of R.doors)if(D.to==='street'){
   if(!doors.has(k))doors.set(k,[]);doors.get(k).push({at:D.at,w:D.w});}}}
  const outl=new Map();for(const b of B){if(!U[b.id])continue;for(const st of b.storeys){const k=st.y.toFixed(2);if(!outl.has(k))outl.set(k,[]);outl.get(k).push(st.outline);}}
  let n=0;
  for(const b of B){const u=U[b.id];if(!u)continue;
   b.storeys.forEach((st,i)=>{const top=i===b.storeys.length-1,k=st.y.toFixed(2);
    storeyWalls(out,st.outline,st.y,st.h,top,doors.get(k)||[],(outl.get(k)||[]).filter(P=>P!==st.outline));
    if(top)roofs.push(o.slab(st.outline,st.y+st.h,SLAB));});n++;}
  for(const w of out)o.kput(o.wall,w.p,qEuler(0,w.ry,0),w.s);
  if(roofs.length)o.mesh(roofs);
  return {units:n,walls:out.length,roofs:roofs.length};}
 return {has,unit,inside,draw};
})();
