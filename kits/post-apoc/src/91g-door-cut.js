// ---------------------------------------------------------------- the planned doors, cut through the kit's shell (?interiors=1)
// The interiors (kits/interiors/sets/post-apoc.js, planned and furnished by 91f-furnish.js after a TOP-LEVEL placement) put their
// rooms inside the mass the builder drew, most of it solid boxes (a container, a bus, a silo drum, a tyre ring, a cabin on stilts).
// At one door of almost every building that mass had no opening (tools/asbuilt on Drum and Torus, 2026-12-07: 1,406 of Drum's
// 1,466 planned doors out stood on uncut shell; the stilt cottages, silos, tyre huts and sheds could not be entered at all).
// Here every door a placement's interior plans is cut through what that placement drew:
//   - its triangles are clipped out of the doorway's box: the door's width, from 0.02 m over the room's floor to the door's head,
//     PAC.IN behind the room's wall line and PAC.OUT in front of it (the builder's skin stands up to 0.6 m out of the line).
//     A floor-like face (horizontal, lower than 0.15 m over the sill) is never cut, so a deck or threshold keeps its top;
//   - where the cut took a wall (at least half the doorway's face), it is lined: two jambs and a head through the depth it took;
//   - the opening is recorded where 35-pa-open.js records the kit's own (PO.opens), which K1's counter in 91f reads;
//   - a LOCKED leaf the builder drew on that solid face (its KDOOR record, drawn: true) gives its record up: its drawing is cut;
//   - a door out (to the street, not to another room of the building) gets an operable leaf on core/door, hung 75 degrees ajar
//     into the room (the interiors' own shells hang theirs so: kits/interiors/src/50-shell.js), unless the plan says leaf: false
//     or swing: 'none'.
// A door the builder already opened (one of its own openings stands at it) is left as the builder drew it.
// Nothing here draws a random number, so every builder reads the stream it read before; with ?interiors=1 off nothing runs.
// Counts: globalThis.KPA_DOORCUT = {doors, cut, walls, leaves, tris}.
const PAC={IN:.3,OUT:.6,stack:[],stats:null,
 reset(){this.stack.length=0;this.stats={doors:0,cut:0,walls:0,leaves:0,kept:0,tris:0};globalThis.KPA_DOORCUT=this.stats;}};
PAC.reset();
/* the buckets' per-vertex arrays and their strides (30-geo.js emit: p n u c, and f for cloth, w for glass and glow) */
function pacAttrs(b){const A=[[b.p,3],[b.n,3],[b.u,2],[b.c,3]];if(b.f)A.push([b.f,3]);if(b.w)A.push([b.w,1]);return A;}
function pacVtx(A,i){const v=[];for(const [a,s] of A)for(let k=0;k<s;k++)v.push(a[i*s+k]);return v;}
function pacLerp(P,Q,t){const v=new Array(P.length);for(let k=0;k<P.length;k++)v[k]=P[k]+(Q[k]-P[k])*t;return v;}
/* split a convex polygon by the plane D(v) >= 0: [inside part, outside part] */
function pacSplit(poly,D){const inn=[],out=[],n=poly.length,d=poly.map(D);
 for(let i=0;i<n;i++){const j=(i+1)%n,A=poly[i],B=poly[j];if(d[i]>=0)inn.push(A);else out.push(A);
  if((d[i]>=0)!==(d[j]>=0)){const V=pacLerp(A,B,d[i]/(d[i]-d[j]));inn.push(V);out.push(V);}}
 return [inn,out];}
function pacArea(poly){let x=0,y=0,z=0;for(let i=1;i+1<poly.length;i++){const a=poly[0],b=poly[i],c=poly[i+1];
  const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];x+=uy*vz-uz*vy;y+=uz*vx-ux*vz;z+=ux*vy-uy*vx;}
 return [x/2,y/2,z/2];}
/* the doorway's box: s along the wall, r out of the room, y up; six half-spaces, inside when all are >= 0 */
function pacPlanes(Q){const s=v=>(v[0]-Q.cx)*Q.tx+(v[2]-Q.cz)*Q.tz,r=v=>(v[0]-Q.cx)*Q.nx+(v[2]-Q.cz)*Q.nz;
 return [v=>s(v)+Q.hw,v=>Q.hw-s(v),v=>v[1]-Q.y0,v=>Q.y1-v[1],v=>r(v)-Q.r0,v=>Q.r1-r(v)];}
/* clip one triangle's pieces against the doorway Q: the pieces outside it go on, what is inside is counted on Q */
function pacClip(pieces,Q,mk){const out=[];let took=false;
 for(const poly of pieces){let cur=poly;
  for(const D of Q.planes){const [inn,o]=pacSplit(cur,D);if(o.length>=3)out.push(o);cur=inn;if(cur.length<3)break;}
  if(cur.length<3)continue;
  const a=pacArea(cur),A=Math.hypot(a[0],a[1],a[2]);if(A<1e-7){out.push(cur);continue;}took=true;
  const facing=Math.abs(a[0]*Q.nx+a[2]*Q.nz);Q.face+=facing;
  for(const v of cur){const rr=(v[0]-Q.cx)*Q.nx+(v[2]-Q.cz)*Q.nz;if(rr<Q.rmin)Q.rmin=rr;if(rr>Q.rmax)Q.rmax=rr;if(v[1]>Q.ymax)Q.ymax=v[1];}
  if(!/^(glass|winlit|glow|cloth|awn:|ban:)/.test(mk)&&facing>(Q.bestA||0)){Q.bestA=facing;Q.best=mk;Q.col=[cur[0][8],cur[0][9],cur[0][10]];}}
 return {pieces:out,took};}
function pacPushVtx(b,A,v){const base=b.p.length/3;let k=0;for(const [a,s] of A)for(let j=0;j<s;j++)a.push(v[k++]);return base;}
/* a lining quad in bucket mk, facing nrm (front side out), uv projected as emit() does */
function pacQuad(mk,pts,nrm,col){const b=GB[mk];if(!b)return;const A=pacAttrs(b),ts=1/(TILE[mk]||1);
 const e1=[pts[1][0]-pts[0][0],pts[1][1]-pts[0][1],pts[1][2]-pts[0][2]],e2=[pts[2][0]-pts[0][0],pts[2][1]-pts[0][1],pts[2][2]-pts[0][2]];
 const cr=[e1[1]*e2[2]-e1[2]*e2[1],e1[2]*e2[0]-e1[0]*e2[2],e1[0]*e2[1]-e1[1]*e2[0]];if(cr[0]*nrm[0]+cr[1]*nrm[1]+cr[2]*nrm[2]<0)pts=pts.slice().reverse();
 const ax=Math.abs(nrm[0]),ay=Math.abs(nrm[1]),az=Math.abs(nrm[2]),ids=[];
 for(const p of pts){const uv=ay>=ax&&ay>=az?[p[0]*ts,p[2]*ts]:ax>az?[p[2]*ts,p[1]*ts]:[p[0]*ts,p[1]*ts];
  const v=[p[0],p[1],p[2],nrm[0],nrm[1],nrm[2],uv[0],uv[1],col[0],col[1],col[2]];if(b.f)v.push(0,0,0);if(b.w)v.push(2);ids.push(pacPushVtx(b,A,v));}
 b.i.push(ids[0],ids[1],ids[2],ids[0],ids[2],ids[3]);GSTAT.tris+=2;}
/* an opening of the kit's own (this placement's, PO.opens from o0) already at the door: the builder cut it */
function pacKitOpen(Q,o0){const O=PO.opens;for(let i=o0;i<O.length;i++){const P=O[i],qx=Q.cx-P.c.x,qy=Q.y0+1-P.c.y,qz=Q.cz-P.c.z;
  const along=Math.abs(qx*P.u.x+qy*P.u.y+qz*P.u.z),across=Math.abs(qx*P.n.x+qy*P.n.y+qz*P.n.z);
  if(across<P.th/2+.5&&along<P.hw+Q.hw&&P.c.y-P.hh<=Q.y0+.5&&P.c.y+P.hh>=Q.y0+1.6)return true;}return false;}
function pacIsRoom(inst,ids,to){return to!=null&&(ids.has(to)||inst.rooms.some(R=>R.id.endsWith('.'+to)));}
/* the open fraction KDOOR eases to a swing of a (its smoothstep, inverted), as 35-pa-open.js poLeaf does for o.ajar */
function pacOpenFor(a){const v=Math.min(1,a/KDOOR.SWING);let lo=0,hi=1;for(let k=0;k<30;k++){const m=(lo+hi)/2;if(m*m*(3-2*m)<v)lo=m;else hi=m;}return (lo+hi)/2;}
function pacCut(inst,snap,key){
 const ids=new Set(inst.rooms.map(R=>R.id)),Qs=[],seen=new Set();
 for(const R of inst.rooms)for(const d of (R.doors||[])){if(!d.at||!d.n)continue;
  const sk=Math.round(d.at[0]*20)+','+Math.round(d.at[1]*20)+','+Math.round(R.y*10);if(seen.has(sk))continue;seen.add(sk);
  const nx=-d.n[0],nz=-d.n[1],hw=(d.w==null?1:d.w)/2,y0=R.y+.02,y1=R.y+Math.min(d.h==null?2.1:d.h,R.h-.05);if(y1-y0<.5)continue;
  const Q={R,d,out:!pacIsRoom(inst,ids,d.to),cx:d.at[0],cz:d.at[1],tx:-nz,tz:nx,nx,nz,hw,y0,y1,r0:-PAC.IN,r1:PAC.OUT,face:0,rmin:1e9,rmax:-1e9,ymax:-1e9,best:null,col:null};
  PAC.stats.doors++;
  if(pacKitOpen(Q,snap.o0)){PAC.stats.kept++;continue;}
  Q.planes=pacPlanes(Q);let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(const s of [-hw,hw])for(const r of [Q.r0,Q.r1]){const x=Q.cx+Q.tx*s+nx*r,z=Q.cz+Q.tz*s+nz*r;x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);}
  Q.bb=[x0,y0,z0,x1,y1,z1];Qs.push(Q);}
 if(!Qs.length)return;
 /* clip this placement's triangles (each bucket's indices from where it stood before the placement) */
 for(const mk of Object.keys(GB)){const b=GB[mk],I=b.i,i0=snap.i[mk]||0;if(I.length<=i0)continue;const A=pacAttrs(b),P=b.p,N=b.n;let keep=null;
  for(let t=i0;t<I.length;t+=3){const a=I[t],bb=I[t+1],c=I[t+2];
   const mnx=Math.min(P[a*3],P[bb*3],P[c*3]),mxx=Math.max(P[a*3],P[bb*3],P[c*3]),mny=Math.min(P[a*3+1],P[bb*3+1],P[c*3+1]),mxy=Math.max(P[a*3+1],P[bb*3+1],P[c*3+1]),
    mnz=Math.min(P[a*3+2],P[bb*3+2],P[c*3+2]),mxz=Math.max(P[a*3+2],P[bb*3+2],P[c*3+2]);
   let hits=null;
   for(const Q of Qs){const B=Q.bb;if(mxx<B[0]||mnx>B[3]||mxy<B[1]||mny>B[4]||mxz<B[2]||mnz>B[5])continue;
    if(Math.abs(N[a*3+1])>.7&&mxy<Q.y0+.15)continue;   /* a floor, a deck, a threshold: kept */
    (hits||(hits=[])).push(Q);}
   if(!hits){if(keep)keep.push(a,bb,c);continue;}
   let pieces=[[pacVtx(A,a),pacVtx(A,bb),pacVtx(A,c)]],took=false;
   for(const Q of hits){const r=pacClip(pieces,Q,mk);pieces=r.pieces;if(r.took)took=true;if(!pieces.length)break;}
   if(!keep){if(!took)continue;keep=I.slice(i0,t);}
   if(!took){keep.push(a,bb,c);continue;}
   PAC.stats.tris++;
   for(const poly of pieces){const ix=poly.map(v=>pacPushVtx(b,A,v));for(let k=1;k+1<ix.length;k++)keep.push(ix[0],ix[k],ix[k+1]);}}
  if(keep){const n0=(I.length-i0)/3;I.length=i0;for(let k=0;k<keep.length;k++)I.push(keep[k]);GSTAT.tris+=(keep.length/3)-n0;}}
 /* line the cuts that took a wall, record every opening, give up the builder's locked leaves there, hang a leaf on a door out */
 for(const Q of Qs){const doorA=2*Q.hw*(Q.y1-Q.y0),wall=Q.face>=.5*doorA;PAC.stats.cut++;
  let rA=Math.max(Q.r0,Math.min(0,Q.rmin)),rB=Math.min(Q.r1,Math.max(0,Q.rmax));if(!(rB>rA))rA=rB=0;
  if(wall&&Q.best&&rB-rA>.02){PAC.stats.walls++;const col=Q.col,mk=Q.best,P=(s,y,r)=>[Q.cx+Q.tx*s+Q.nx*r,y,Q.cz+Q.tz*s+Q.nz*r],hw=Q.hw,y0=Q.y0,y1=Math.min(Q.y1,Q.ymax);
   pacQuad(mk,[P(-hw,y0,rA),P(-hw,y0,rB),P(-hw,y1,rB),P(-hw,y1,rA)],[Q.tx,0,Q.tz],col);
   pacQuad(mk,[P(hw,y0,rA),P(hw,y0,rB),P(hw,y1,rB),P(hw,y1,rA)],[-Q.tx,0,-Q.tz],col);
   if(Q.ymax>=Q.y1-.05)pacQuad(mk,[P(-hw,y1,rA),P(hw,y1,rA),P(hw,y1,rB),P(-hw,y1,rB)],[0,-1,0],col);}
  const rc=(rA+rB)/2,hh=(Q.y1-Q.y0)/2;
  PO.opens.push({c:new THREE.Vector3(Q.cx+Q.nx*rc,Q.y0+hh,Q.cz+Q.nz*rc),u:new THREE.Vector3(Q.tx,0,Q.tz),n:new THREE.Vector3(Q.nx,0,Q.nz),hw:Q.hw,hh,th:Math.max(.15,rB-rA),pac:true});
  if(!poLive())continue;
  /* the builder's locked leaf on the face that was solid: its record goes (its drawing was in the cut) */
  KDOOR.prune(D=>{if(!D.po||!D.locked||!D.drawn||D.key!==key)return true;const qx=D.at[0]-Q.cx,qz=D.at[2]-Q.cz;
   return !(Math.abs(qx*Q.tx+qz*Q.tz)<Q.hw+.25&&Math.abs(qx*Q.nx+qz*Q.nz)<Q.r1+.2&&Math.abs(D.at[1]-Q.R.y)<1.2);});
  const d=Q.d;if(!Q.out||d.leaf===false||d.swing==='none')continue;
  const yaw=Math.atan2(Q.nx,Q.nz),lx=Q.nz,lz=-Q.nx,hs=d.hinge==='right'?-1:1,w=2*Q.hw,h=Q.y1-Q.y0,t=.06,sill=Q.R.y+.01;
  const at=[Q.cx,sill,Q.cz],hinge=[Q.cx+lx*hs*w/2,sill,Q.cz+lz*hs*w/2];
  const D=KDOOR.add({id:(PO_GUEST?'apoc:':'')+Q.R.id+'.cut'+PAC.stats.leaves,po:true,at,hinge,p0:at.slice(),yaw,sign:(hs>0?-1:1)*(d.swing==='out'?-1:1),
   w,h,t,locked:false,open:pacOpenFor(75*Math.PI/180),key,drawn:false});
  PO.leaves.push({D,col:hc(0x6a4a32).clone(),q:new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0,1,0),yaw),s:[w-.04,h-.02,t]});PAC.stats.leaves++;}}
/* the snapshot a top-level placement starts from (outermost: 91f's own hook, and with it the interiors, run inside it) */
const pacPlace0=place;
place=function(key,x,z,ry,o){if(CURKEY||!DEFS[key]||GTARGET!==GB||!PAF.interiors||!PAF.on||PAF.dry)return pacPlace0.apply(this,arguments);
 const snap={i:{},o0:PO.opens.length};for(const k in GB)snap.i[k]=GB[k].i.length;PAC.stack.push(snap);
 try{return pacPlace0.apply(this,arguments);}finally{PAC.stack.pop();}};
/* the cut runs as the interior is planned (before 91f counts the doors against the openings) */
const pacInterior0=PAF.interior;
PAF.interior=function(item,x,z,ry,adapter,opt){const RR=pacInterior0.apply(this,arguments),snap=PAC.stack[PAC.stack.length-1];
 if(snap&&RR&&RR.result&&RR.result.inst){try{pacCut(RR.result.inst,snap,item.key);}catch(err){reportErr('door cut '+item.key+': '+(err.stack||err));}}
 return RR;};
const pacBuildWorld0=buildWorld;
buildWorld=function(){PAC.reset();return pacBuildWorld0.apply(this,arguments);};
