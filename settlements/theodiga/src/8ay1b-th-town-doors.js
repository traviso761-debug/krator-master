/* ================================================================= THEODIGA TODAY: the scrap houses' planned doors, cut through the kit's mass
   [host] (2026-12-08; settlements/theodiga/asbuilt/REVIEW.md, section 1: 699 of the town's doors ran into the house's own mass).
   The town's scrap buildings are drawn by the Xanadu kit (XAK.proto: battered blocks, xBatW and xWashB, with a door leaf stood on
   the face), their rooms planned by the Scrap Xanadu interior set (kits/interiors sets/xanadu-scrap.js). The set's plan puts a
   second way out (and the serais' stable-to-store doors) where the kit drew solid mass, and Xanadu's hollow mode does not reach
   these blocks (they match no shell of the set's items). As kits/post-apoc's 91g-door-cut.js does for post-apoc, every door of
   the plan that does not lead to another of the building's rooms is cut through what the kit drew, once a kind: the town's
   drawer (src/8ay1-th-town.js proto) hands each scrap prototype's flattened layers here, in the prototype's own frame, which is
   the plan's (TH_TOWN_ROOMS.plan: the same instance the rooms are planned from, at the origin, unturned):
     - a triangle's part inside the doorway's box goes: the door's width (+5 cm a side), from 2 cm over the room's floor to its
       head (2.2 m), IN behind the room's wall line and OUT in front of it (a battered wall leans out 0.6 to 0.7 m at the door's
       height). A floor-like face (horizontal, under 0.3 m over the sill) is never cut;
     - where the cut took a wall (half the doorway's face or more), it is lined: two jambs and a head through the depth it took,
       in the material that had the most face there;
   which a door a room of the same building is within 0.8 m of (an inner door) is left, as the as-built tool reads it.
   Nothing here draws a random number. Counts: TH_TOWN_DOORS.stats {kinds, doors, cut, lined, tris}. */
var TH_TOWN_DOORS=(typeof XAK!=='undefined'&&XAK&&XAK.doors)||((typeof XS_DOORS!=='undefined'&&XS_DOORS))||(function(){
 const IN=.7,OUT=1.4,HEAD=2.2,SILL=.02,SIDE=.05;
 const stats={kinds:0,doors:0,cut:0,lined:0,tris:0};
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const dSeg=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l=dx*dx+dz*dz;let t=l?((x-a[0])*dx+(z-a[1])*dz)/l:0;t=Math.max(0,Math.min(1,t));return Math.hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const dPoly=(x,z,P)=>{let d=1e9;for(let i=0,j=P.length-1;i<P.length;j=i++)d=Math.min(d,dSeg(x,z,P[j],P[i]));return d;};
 /* the way out through the wall a door is on: the outward normal of the room's nearest edge (as the as-built probe takes it) */
 function outward(P,x,z){let best=1e9,n=[0,0];for(let i=0;i<P.length;i++){const a=P[i],b=P[(i+1)%P.length],ex=b[0]-a[0],ez=b[1]-a[1],L=Math.max(Math.hypot(ex,ez),1e-9);
   const s=Math.max(0,Math.min(1,((x-a[0])*ex+(z-a[1])*ez)/(L*L))),px=a[0]+ex*s,pz=a[1]+ez*s,d=Math.hypot(x-px,z-pz);
   if(d<best){best=d;let nx=ez/L,nz=-ex/L;if(!inPoly(P,px-nx*.3,pz-nz*.3)&&inPoly(P,px+nx*.3,pz+nz*.3)){nx=-nx;nz=-nz;}n=[nx,nz];}}
  return n;}
 /* the plan's doors that lead to no room of the building, as doorway boxes in the plan's frame */
 function doorways(inst){const rooms=[];for(const B of inst.buildings)for(const R of B.rooms)if(R.poly&&R.poly.length>=3)rooms.push(R);
  const Q=[];
  for(const R of rooms)for(const D of (R.doors||[])){const x=D.at[0],z=D.at[1],y=R.y==null?0:R.y;
   if(rooms.some(S=>S!==R&&Math.abs((S.y==null?0:S.y)-y)<.6&&dPoly(x,z,S.poly)<.8))continue;
   const [nx,nz]=outward(R.poly,x,z),hw=(D.w==null?1:D.w)/2+SIDE,y0=y+SILL,y1=y+HEAD;
   const q={cx:x,cz:z,nx,nz,tx:-nz,tz:nx,hw,y0,y1,r0:-IN,r1:OUT,face:0,by:{},rmin:1e9,rmax:-1e9,ymax:-1e9,
    box:null};
   /* its box, for a quick test */
   const cs=[[-hw,-IN],[hw,-IN],[hw,OUT],[-hw,OUT]].map(([s,r])=>[x+q.tx*s+nx*r,z+q.tz*s+nz*r]);
   q.box=[Math.min(...cs.map(c=>c[0])),Math.max(...cs.map(c=>c[0])),y0,y1,Math.min(...cs.map(c=>c[1])),Math.max(...cs.map(c=>c[1]))];
   q.planes=[v=>(v[0]-x)*q.tx+(v[2]-z)*q.tz+hw,v=>hw-((v[0]-x)*q.tx+(v[2]-z)*q.tz),v=>v[1]-y0,v=>y1-v[1],v=>(v[0]-x)*nx+(v[2]-z)*nz+IN,v=>OUT-((v[0]-x)*nx+(v[2]-z)*nz)];
   Q.push(q);}
  return Q;}
 const lerp=(P,R,t)=>{const v=new Array(P.length);for(let k=0;k<P.length;k++)v[k]=P[k]+(R[k]-P[k])*t;return v;};
 function split(poly,D){const inn=[],out=[],n=poly.length,d=poly.map(D);
  for(let i=0;i<n;i++){const j=(i+1)%n,A=poly[i],B=poly[j];if(d[i]>=0)inn.push(A);else out.push(A);
   if((d[i]>=0)!==(d[j]>=0)){const V=lerp(A,B,d[i]/(d[i]-d[j]));inn.push(V);out.push(V);}}
  return [inn,out];}
 const nrmOf=p=>{let x=0,y=0,z=0;for(let i=1;i+1<p.length;i++){const a=p[0],b=p[i],c=p[i+1],ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
   x+=uy*vz-uz*vy;y+=uz*vx-ux*vz;z+=ux*vy-uy*vx;}return [x/2,y/2,z/2];};
 /* one layer entry's geometry, its triangles clipped out of every doorway they reach; returns its vertex rows and triangles */
 function clipEntry(E,ei,Q){const g=E.geo,names=Object.keys(g.attributes),sizes=names.map(n=>g.attributes[n].itemSize),W=sizes.reduce((a,b)=>a+b,0);
  const pi=names.indexOf('position'),off=[];let o=0;for(const s of sizes){off.push(o);o+=s;}
  const A=names.map(n=>g.attributes[n].array),N=g.attributes.position.count,I=g.index.array;
  const row=i=>{const v=new Array(W);for(let k=0;k<names.length;k++){const s=sizes[k],a=A[k];for(let c=0;c<s;c++)v[off[k]+c]=a[i*s+c];}
   if(pi!==0){const p=v.slice(off[pi],off[pi]+3);return {v,p};}return {v,p:v};};
  /* positions first in each row: the planes read v[0..2] */
  const rows=[],tris=[];const keepIdx=new Int32Array(N).fill(-1);
  const vrow=i=>{const r=row(i);return pi===0?r.v:[r.p[0],r.p[1],r.p[2]].concat(r.v);};
  let touched=false;
  for(let t=0;t<I.length;t+=3){const ia=I[t],ib=I[t+1],ic=I[t+2],P=A[pi];
   let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9;for(const i of [ia,ib,ic]){const x=P[i*3],y=P[i*3+1],z=P[i*3+2];x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y);z0=Math.min(z0,z);z1=Math.max(z1,z);}
   const hit=Q.filter(q=>x1>=q.box[0]&&x0<=q.box[1]&&y1>=q.box[2]&&y0<=q.box[3]&&z1>=q.box[4]&&z0<=q.box[5]);
   if(!hit.length){const ids=[ia,ib,ic].map(i=>{if(keepIdx[i]<0){keepIdx[i]=rows.length;rows.push(vrow(i));}return keepIdx[i];});tris.push(ids);continue;}
   let pieces=[[vrow(ia),vrow(ib),vrow(ic)]];const n0=nrmOf(pieces[0]),na=Math.max(Math.hypot(n0[0],n0[1],n0[2]),1e-9);
   for(const q of hit){/* a floor-like face near the sill keeps its top */
    const cy=(pieces[0][0][1]+pieces[0][1][1]+pieces[0][2][1])/3;if(Math.abs(n0[1])/na>.9&&cy<q.y0+.3)continue;
    const next=[];for(const poly of pieces){let cur=poly;
     for(const D of q.planes){const [inn,out]=split(cur,D);if(out.length>=3)next.push(out);cur=inn;if(cur.length<3)break;}
     if(cur.length<3)continue;const a=nrmOf(cur),ar=Math.hypot(a[0],a[1],a[2]);if(ar<1e-7){next.push(cur);continue;}
     touched=true;const facing=Math.abs(a[0]*q.nx+a[2]*q.nz);q.face+=facing;q.by[ei]=(q.by[ei]==null?0:q.by[ei])+facing;
     if(!q.sample||facing>q.sampleA){q.sample={ei,v:cur[0]};q.sampleA=facing;}
     for(const v of cur){const r=(v[0]-q.cx)*q.nx+(v[2]-q.cz)*q.nz;q.rmin=Math.min(q.rmin,r);q.rmax=Math.max(q.rmax,r);q.ymax=Math.max(q.ymax,v[1]);}}
    pieces=next;}
   for(const poly of pieces){const base=rows.length;for(const v of poly)rows.push(v);for(let k=1;k+1<poly.length;k++)tris.push([base,base+k,base+k+1]);}}
  return {E,names,sizes,off,W,pi,rows,tris,touched};}
 /* a lining quad (jamb or head) into an entry's rows, facing nrm, its other attributes from a sample row of the cut */
 function quad(C,pts,nrm,sample){const ni=C.names.indexOf('normal'),ui=C.names.indexOf('uv'),sh=C.pi===0?0:3;
  const e1=[pts[1][0]-pts[0][0],pts[1][1]-pts[0][1],pts[1][2]-pts[0][2]],e2=[pts[2][0]-pts[0][0],pts[2][1]-pts[0][1],pts[2][2]-pts[0][2]];
  if((e1[1]*e2[2]-e1[2]*e2[1])*nrm[0]+(e1[2]*e2[0]-e1[0]*e2[2])*nrm[1]+(e1[0]*e2[1]-e1[1]*e2[0])*nrm[2]<0)pts=pts.slice().reverse();
  const base=C.rows.length,ax=Math.abs(nrm[0]),ay=Math.abs(nrm[1]),az=Math.abs(nrm[2]);
  for(const p of pts){const v=sample.slice();v[0]=p[0];v[1]=p[1];v[2]=p[2];if(sh){v[sh+C.off[C.pi]]=p[0];v[sh+C.off[C.pi]+1]=p[1];v[sh+C.off[C.pi]+2]=p[2];}
   if(ni>=0){const k=sh+C.off[ni];v[k]=nrm[0];v[k+1]=nrm[1];v[k+2]=nrm[2];}
   if(ui>=0){const k=sh+C.off[ui],uv=ay>=ax&&ay>=az?[p[0],p[2]]:ax>az?[p[2],p[1]]:[p[0],p[1]];v[k]=uv[0]*.5;v[k+1]=uv[1]*.5;}
   C.rows.push(v);}
  C.tris.push([base,base+1,base+2],[base,base+2,base+3]);stats.tris+=2;}
 function rebuild(C){const n=C.rows.length,sh=C.pi===0?0:3,g=new THREE.BufferGeometry();
  C.names.forEach((nm,k)=>{const s=C.sizes[k],a=new Float32Array(n*s),o=sh+C.off[k];for(let i=0;i<n;i++)for(let c=0;c<s;c++)a[i*s+c]=C.rows[i][o+c];
   if(nm==='normal')for(let i=0;i<n;i++){const l=Math.max(Math.hypot(a[i*3],a[i*3+1],a[i*3+2]),1e-9);a[i*3]/=l;a[i*3+1]/=l;a[i*3+2]/=l;}
   g.setAttribute(nm,new THREE.BufferAttribute(a,s));});
  const I=n>65535?new Uint32Array(C.tris.length*3):new Uint16Array(C.tris.length*3);C.tris.forEach((t,j)=>{I[j*3]=t[0];I[j*3+1]=t[1];I[j*3+2]=t[2];});
  g.setIndex(new THREE.BufferAttribute(I,1));g.computeBoundingSphere();return g;}
 /* cut a scrap prototype's layers ({big:[{geo, mat, tris}], detail:[...]}) at its plan's doors, in place */
 function cut(L,inst){if(!L||!inst)return 0;const Q=doorways(inst);if(!Q.length)return 0;stats.kinds++;stats.doors+=Q.length;
  const all=[];for(const id in L)L[id].forEach((E,j)=>all.push(E));
  const C=all.map((E,ei)=>clipEntry(E,ei,Q));
  for(const q of Q){if(q.face<=0)continue;stats.cut++;
   /* lined where the cut took a wall: half the doorway's face or more */
   if(q.face<(2*q.hw)*(q.y1-q.y0)*.5||!q.sample)continue;
   let best=q.sample.ei,bv=-1;for(const k in q.by)if(q.by[k]>bv){bv=q.by[k];best=+k;}
   const Cb=C[best],smp=(q.sample.ei===best?q.sample.v:Cb.rows[0]||q.sample.v).slice();
   const P=(s,r,y)=>[q.cx+q.tx*s+q.nx*r,y,q.cz+q.tz*s+q.nz*r],r0=Math.max(q.r0,q.rmin),r1=Math.min(q.r1,q.rmax),yt=Math.min(q.y1,q.ymax);
   if(r1-r0<.05)continue;
   quad(Cb,[P(-q.hw,r0,q.y0),P(-q.hw,r1,q.y0),P(-q.hw,r1,yt),P(-q.hw,r0,yt)],[q.tx,0,q.tz],smp);
   quad(Cb,[P(q.hw,r0,q.y0),P(q.hw,r1,q.y0),P(q.hw,r1,yt),P(q.hw,r0,yt)],[-q.tx,0,-q.tz],smp);
   if(q.ymax>=q.y1-.01)quad(Cb,[P(-q.hw,r0,q.y1),P(q.hw,r0,q.y1),P(q.hw,r1,q.y1),P(-q.hw,r1,q.y1)],[0,-1,0],smp);
   stats.lined++;}
  for(const c of C)if(c.touched||c.tris.length!==c.E.geo.index.count/3){c.E.geo=rebuild(c);c.E.tris=c.tris.length;}
  return Q.length;}
 return {cut,doorways,stats};
})();
