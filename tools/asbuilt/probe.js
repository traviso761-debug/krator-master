// ================================================================= tools/asbuilt/probe.js: the as-built probe (in the page)
// Reads a settlement as it is DRAWN, storey by storey, against its room records, through an adapter
// (window.ASBUILT_ADAPTER, tools/asbuilt/adapters/<name>.js) that says what a room, a unit (a building or a block the
// cutaway opens) and its floors are, which meshes are walls, and how to show one floor's interiors. Nothing here knows a
// settlement. tools/asbuilt/asbuilt.py drives it and writes the sheets and the findings.
//
// The drawn geometry: every triangle the adapter calls structure ('arch': the outer shells, 'shell': the interiors' walls,
// floors and ceilings, 'ground': the terrain) inside the region of interest, in world space, indexed on an XZ grid. Rays
// on that index are double-sided (an inner face hit from behind still stops the ray: a wall is a wall). Furniture is not
// structure: the pieces are checked from their records, against the drawn floors.
//
// What it finds (each with page coordinates):
//   unclaimed  volume enclosed by drawn structure (a roof or a ceiling above, walls round it on four sides, at least 2 m
//              clear each way) that no room record claims, sampled on a 1 m grid at every storey of every unit and at
//              4.5 m steps above the top one up to the drawn roofs
//   height     a room whose drawn floor or ceiling is not where its record puts it, or whose interior walls run on above
//              its top into space no room claims (the Great Assembly Hall's drum, 2026-12-06)
//   door       a doorway the room's own wall does not open for, that runs into a wall behind it (the drill hall and the
//              west corridor, 2026-12-06), or that comes out on no room or on another room than the record says
//   piece      a piece of furniture over no drawn floor, or outside its room
//   unfurnished  a room that should be furnished and holds no piece
//   sparse       a furnished room with more floor per piece than the adapter's target for its kind (sparseTarget)
//   overlap    two room records that share volume
// Plain JS on THREE r128 and the page's `scene` and `renderer`; no pixels are read for the checks (the snapshots are
// pictures only).
(function(){'use strict';
const AB=window.ASBUILT={};
/* decor (N1): wall-run decoration (dados, skirting, panels: a mesh with userData.decor, or an adapter's 'decor'), never a wall
   and never a floor; a doorway it crosses reads "barred by decoration" (Voth's dado band, never gapped at its 5,083 doors) */
const KIND={arch:1,shell:2,ground:4,decor:8},ALL=7,WALLS=3;
let T=null;          // the index: {tri Float32Array (9 a triangle), kind Uint8Array, n, x0, z0, cs, nx, nz, start, items, stamp}
let ROOMS=null,RG=null,UNITS=null,A=null;
const R2=v=>Math.round(v*100)/100;

// ---------------------------------------------------------------- the rooms: records from the adapter, a grid to find them
function polyOf(r){if(r.poly&&r.poly.length)return r.poly;
 if(r.circle){const C=r.circle,n=32,p=[];for(let k=0;k<n;k++){const a=(k+.5)/n*Math.PI*2;p.push([C.x+Math.cos(a)*C.r,C.z+Math.sin(a)*C.r]);}return p;}
 return [[r.box[0],r.box[2]],[r.box[1],r.box[2]],[r.box[1],r.box[3]],[r.box[0],r.box[3]]];}
function inPoly(P,x,z){let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];
  if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;}
function inRoom(r,x,z){if(x<r.bb[0]||x>r.bb[1]||z<r.bb[2]||z>r.bb[3])return false;
 if(r.circle)return Math.hypot(x-r.circle.x,z-r.circle.z)<r.circle.r;if(r.box)return x>r.box[0]&&x<r.box[1]&&z>r.box[2]&&z<r.box[3];return inPoly(r.P,x,z);}
function roomsSetup(){ROOMS=A.rooms();const byId={};
 ROOMS.forEach((r,i)=>{r.i=i;r.P=polyOf(r);let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;r.P.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});
  r.bb=[x0,x1,z0,z1];r.cx=(x0+x1)/2;r.cz=(z0+z1)/2;if(r.circle){r.cx=r.circle.x;r.cz=r.circle.z;}byId[r.id]=r;});
 const cs=4,G=new Map();ROOMS.forEach(r=>{for(let ix=Math.floor(r.bb[0]/cs);ix<=Math.floor(r.bb[1]/cs);ix++)for(let iz=Math.floor(r.bb[2]/cs);iz<=Math.floor(r.bb[3]/cs);iz++){
  const k=ix+','+iz;let L=G.get(k);if(!L)G.set(k,L=[]);L.push(r);}});
 RG={cs,G,byId};
 // the stairs standing in rooms (K5, FIX-PLANS.md plan 3): the adapter's stairs() gives [{poly:[[x,z]..], y0, y1}] in world
 // metres; a stair is the room's own way up, not outer architecture standing in it, so "shell inside" leaves its faces out
 STAIRS=(A.stairs&&A.stairs()||[]).map(s=>{let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;s.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});
  return {P:s.poly,y0:s.y0,y1:s.y1,bb:[x0,x1,z0,z1]};});}
let STAIRS=[];
// is (x, y, z) on a stair's footprint (0.3 m round it), between its foot and its head + 0.5 m?
function onStair(x,y,z){for(const s of STAIRS){if(y<s.y0-.2||y>s.y1+.5||x<s.bb[0]-.3||x>s.bb[1]+.3||z<s.bb[2]-.3||z>s.bb[3]+.3)continue;
  if(inPoly(s.P,x,z)||distOutline(s.P,x,z)<=.3)return true;}return false;}
// the distance from (x, z) to an outline's nearest edge
function distOutline(P,x,z){let best=1e9;for(let i=0;i<P.length;i++){const a=P[i],b=P[(i+1)%P.length],ex=b[0]-a[0],ez=b[1]-a[1],L=ex*ex+ez*ez||1;
  const s=Math.max(0,Math.min(1,((x-a[0])*ex+(z-a[1])*ez)/L));best=Math.min(best,Math.hypot(a[0]+ex*s-x,a[1]+ez*s-z));}return best;}
// the rooms that hold (x, y, z): y within [floor, floor + h]
function claims(x,y,z){const L=RG.G.get(Math.floor(x/RG.cs)+','+Math.floor(z/RG.cs));if(!L)return [];
 return L.filter(r=>y>=r.y-.05&&y<=r.y+r.h+.05&&inRoom(r,x,z));}

// ---------------------------------------------------------------- the drawn structure: triangles on an XZ grid
function flags(o){let a=o;const f={};while(a){Object.assign(f,Object.fromEntries(Object.keys(a.userData||{}).map(k=>[k,a.userData[k]])));if(a.visible===false)f._hidden=true;a=a.parent;}return f;}
AB.flags=flags;
// K5: a door leaf is a closed door, never a wall. A shut leaf stands in its cut gap; read as structure, the probe's door
// cast hits it and calls the doorway "into a wall" (Talia's 80 palace doors, the Tempest's 90: shut, not uncut). Leaves are
// known by name ('door leaves|glass|hardware ...': core/door 30, core/engine 36o, post-apoc 35, Xanadu's kbake), by
// userData.doorLeaves, or by being the kit's leaf items (KIT.defs vDoorLeaf / vDoorGlass / vDoorHw by a geometry no other item shares: the
// Vernacular's unnamed instanced leaves, 0.08 m thick; the meshes KIT.meshes anLeaf / anLeafG: the Ancients'). Leaving them out of the index keeps
// a leaf in a cut gap from reading as a wall, and a leaf hung on an uncut wall still hits the wall behind it.
let LEAFG=null,LEAFM=null;
// a geometry is a leaf's only when no other item of the kit shares it: the kit bakes many items on one unit box, and a slab
// on the leaf's box is a floor, not a door (Erewhon's floors went missing to a match on the geometry alone)
function leafGeos(){if(LEAFG)return LEAFG;LEAFG=new Set();LEAFM=new Set();try{const K=typeof KIT!=='undefined'?KIT:null;
 if(K&&K.defs){const other=new Set();for(const k in K.defs){const g=K.defs[k]&&K.defs[k].geo;if(!g)continue;
   if(/^vDoor(Leaf|Glass|Hw)/.test(k))LEAFG.add(g);else other.add(g);}other.forEach(g=>LEAFG.delete(g));}
 if(K&&K.meshes)['anLeaf','anLeafG'].forEach(k=>{if(K.meshes[k])LEAFM.add(K.meshes[k]);});
 // kbake makes one InstancedMesh per item (KIT.meshes[name]): the leaf items' own meshes are leaves even when their geometry is
 // the kit's shared unit box (Dalab's and the Highlands' Vernacular copies: every street door read "into a wall", 2026-12-08)
 if(K&&K.meshes)for(const k in K.meshes)if(/^vDoor(Leaf|Glass|Hw)/.test(k)&&K.meshes[k])LEAFM.add(K.meshes[k]);}catch(e){}return LEAFG;}
function isLeaf(o,f){if(/^door (leaves|glass|hardware)/.test(o.name||'')||!!f.doorLeaves)return true;const G=leafGeos();return G.has(o.geometry)||LEAFM.has(o);}
AB.isLeaf=isLeaf;
/* DIAG: what the index held when an allocation failed (Voth's cantons), thrown with the error */
let DIAG=null;AB.index=function(roi,cs){try{return index0(roi,cs);}catch(e){const d=DIAG||{};throw new Error('index: '+e.message+' kept '+d.m+' triangles (room for '+d.cap+'), cells '+d.cells+', items '+d.items+'; the most: '+JSON.stringify((d.tops||[]).sort((a,b)=>b[1]-a[1]).slice(0,10)));}};
function index0(roi,cs){cs=cs||1;DIAG={m:0,cap:0,tops:[]};AB.leafMeshes=0;const t0=performance.now();scene.updateMatrixWorld(true);
 const box=new THREE.Box3(new THREE.Vector3(roi.x0,-1e5,roi.z0),new THREE.Vector3(roi.x1,1e5,roi.z1)),meshes=[],byKind={};
 scene.traverse(o=>{if(!o.isMesh||!o.geometry||!o.geometry.attributes||!o.geometry.attributes.position)return;const f=flags(o);if(f._hidden&&!A.indexHidden)return;
  if(isLeaf(o,f)){AB.leafMeshes++;return;}const k=f.decor?'decor':A.classify(o,f);if(!k||!KIND[k])return;const g=o.geometry;if(!g.boundingBox)g.computeBoundingBox();
   if(!o.isInstancedMesh){const bb=g.boundingBox.clone().applyMatrix4(o.matrixWorld);if(!bb.intersectsBox(box))return;meshes.push([o,KIND[k],null]);return;}
   /* an instanced mesh: only its instances whose bounds meet the region (a city's instanced kit, all of it, ran Voth's index out of memory) */
   const L=[],IM0=new THREE.Matrix4(),W=new THREE.Matrix4(),bb=new THREE.Box3();for(let q=0;q<o.count;q++){o.getMatrixAt(q,IM0);W.multiplyMatrices(o.matrixWorld,IM0);
    bb.copy(g.boundingBox).applyMatrix4(W);if(bb.intersectsBox(box))L.push(q);}if(L.length)meshes.push([o,KIND[k],L]);});
 let n=0;meshes.forEach(([o,,L])=>{const g=o.geometry;n+=Math.floor((g.index?g.index.count:g.attributes.position.count)/3)*(L?L.length:1);});
 // side per triangle: 0 seen from its front (winding) only, 1 from its back only, 2 both (the material's side; a mirrored instance flips it)
 /* the arrays grow as triangles inside the region are kept: a merged city mesh whose bounds span the region counts all its
    triangles in n, and allocating n up front ran Voth's index out of memory */
 let cap=Math.max(1024,Math.min(n,1<<20)),tri=new Float32Array(cap*9),kind=new Uint8Array(cap),mesh=new Uint32Array(cap),side=new Uint8Array(cap);const labels=[];let m=0;const M=new THREE.Matrix4(),IM=new THREE.Matrix4();
 const grow=()=>{cap*=2;const t2=new Float32Array(cap*9);t2.set(tri);tri=t2;const k2=new Uint8Array(cap);k2.set(kind);kind=k2;const m2=new Uint32Array(cap);m2.set(mesh);mesh=m2;const s2=new Uint8Array(cap);s2.set(side);side=s2;};
 for(const [o,kk,L] of meshes){const mi=labels.length;labels.push((((A.label&&A.label(o))||o.userData.inspectLabel||flags(o).inspectLabel||o.name||'?')+'').slice(0,80));
  const mats=Array.isArray(o.material)?o.material:[o.material],ms=mats.some(q=>q&&q.side===THREE.DoubleSide)?2:mats[0]&&mats[0].side===THREE.BackSide?1:0;const g=o.geometry,P=g.attributes.position,I=g.index,cnt=I?I.count:P.count,inst=L?L.length:1;let mine=0;
  for(let qi=0;qi<inst;qi++){const q=L?L[qi]:0;if(o.isInstancedMesh){o.getMatrixAt(q,IM);M.multiplyMatrices(o.matrixWorld,IM);}else M.copy(o.matrixWorld);const e=M.elements,sd=ms===2?2:(M.determinant()<0?1-ms:ms);
   for(let i=0;i+2<cnt;i+=3){if(m>=cap)grow();const b=m*9;let xa=1e9,xb=-1e9,za=1e9,zb=-1e9;
    for(let j=0;j<3;j++){const a=I?I.getX(i+j):i+j,x=P.getX(a),y=P.getY(a),z=P.getZ(a),wx=e[0]*x+e[4]*y+e[8]*z+e[12],wz=e[2]*x+e[6]*y+e[10]*z+e[14];
     tri[b+j*3]=wx;tri[b+j*3+1]=e[1]*x+e[5]*y+e[9]*z+e[13];tri[b+j*3+2]=wz;if(wx<xa)xa=wx;if(wx>xb)xb=wx;if(wz<za)za=wz;if(wz>zb)zb=wz;}
    if(xb<roi.x0||xa>roi.x1||zb<roi.z0||za>roi.z1||!(xa===xa))continue;kind[m]=kk;mesh[m]=mi;side[m]=sd;m++;mine++;}}
  byKind[kk]=(byKind[kk]||0)+mine;DIAG.m=m;DIAG.cap=cap;if(mine)DIAG.tops.push([labels[mi],mine,L?L.length:1]);}
 const nx=Math.ceil((roi.x1-roi.x0)/cs),nz=Math.ceil((roi.z1-roi.z0)/cs),cnt=new Uint32Array(nx*nz+1);
 const cell=(i,fn)=>{const b=i*9,xa=Math.min(tri[b],tri[b+3],tri[b+6]),xb=Math.max(tri[b],tri[b+3],tri[b+6]),za=Math.min(tri[b+2],tri[b+5],tri[b+8]),zb=Math.max(tri[b+2],tri[b+5],tri[b+8]);
  const i0=Math.max(0,Math.floor((xa-roi.x0)/cs)),i1=Math.min(nx-1,Math.floor((xb-roi.x0)/cs)),j0=Math.max(0,Math.floor((za-roi.z0)/cs)),j1=Math.min(nz-1,Math.floor((zb-roi.z0)/cs));
  for(let jz=j0;jz<=j1;jz++)for(let ix=i0;ix<=i1;ix++)fn(jz*nx+ix);};
 for(let i=0;i<m;i++)cell(i,c=>cnt[c+1]++);for(let c=0;c<nx*nz;c++)cnt[c+1]+=cnt[c];DIAG.cells=nx*nz;DIAG.items=cnt[nx*nz];
 const items=new Uint32Array(cnt[nx*nz]),fill=cnt.slice(0,nx*nz);for(let i=0;i<m;i++)cell(i,c=>{items[fill[c]++]=i;});
 T={tri,kind,mesh,side,labels,n:m,x0:roi.x0,z0:roi.z0,cs,nx,nz,start:cnt,items,stamp:new Uint32Array(m),st:1,roi};
 return {meshes:meshes.length,leaves:AB.leafMeshes||0,tris:m,cap,arch:byKind[1]||0,shell:byKind[2]||0,ground:byKind[4]||0,cells:nx*nz,items:items.length,ms:Math.round(performance.now()-t0)};}

// a double-sided ray-triangle test: t or -1
function hit(i,ox,oy,oz,dx,dy,dz){const b=i*9,t=T.tri,ax=t[b],ay=t[b+1],az=t[b+2],e1x=t[b+3]-ax,e1y=t[b+4]-ay,e1z=t[b+5]-az,e2x=t[b+6]-ax,e2y=t[b+7]-ay,e2z=t[b+8]-az;
 const px=dy*e2z-dz*e2y,py=dz*e2x-dx*e2z,pz=dx*e2y-dy*e2x,det=e1x*px+e1y*py+e1z*pz;if(det>-1e-9&&det<1e-9)return -1;const inv=1/det;
 const sx=ox-ax,sy=oy-ay,sz=oz-az,u=(sx*px+sy*py+sz*pz)*inv;if(u<0||u>1)return -1;
 const qx=sy*e1z-sz*e1y,qy=sz*e1x-sx*e1z,qz=sx*e1y-sy*e1x,v=(dx*qx+dy*qy+dz*qz)*inv;if(v<0||u+v>1)return -1;
 const tt=(e2x*qx+e2y*qy+e2z*qz)*inv;return tt>1e-4?tt:-1;}
function normalOf(i){const b=i*9,t=T.tri,e1x=t[b+3]-t[b],e1y=t[b+4]-t[b+1],e1z=t[b+5]-t[b+2],e2x=t[b+6]-t[b],e2y=t[b+7]-t[b+1],e2z=t[b+8]-t[b+2];
 const nx=e1y*e2z-e1z*e2y,ny=e1z*e2x-e1x*e2z,nz=e1x*e2y-e1y*e2x,l=Math.hypot(nx,ny,nz)||1;return [nx/l,ny/l,nz/l];}
// the first structure the ray meets within tmax ({t, kind, ny} or null); mask: KIND bits
// vis: only the faces the eye at the origin would see (a one-sided face from behind is not drawn there)
function seen(i,dx,dy,dz){const s=T.side[i];if(s===2)return true;const b=i*9,t=T.tri,e1x=t[b+3]-t[b],e1y=t[b+4]-t[b+1],e1z=t[b+5]-t[b+2],e2x=t[b+6]-t[b],e2y=t[b+7]-t[b+1],e2z=t[b+8]-t[b+2];
 const d=(e1y*e2z-e1z*e2y)*dx+(e1z*e2x-e1x*e2z)*dy+(e1x*e2y-e1y*e2x)*dz;return s===0?d<0:d>0;}
function cast(ox,oy,oz,dx,dy,dz,tmax,mask,vis){const l=Math.hypot(dx,dy,dz);dx/=l;dy/=l;dz/=l;mask=mask||ALL;
 const st=++T.st;if(st>4e9){T.stamp.fill(0);T.st=1;}
 let ix=Math.floor((ox-T.x0)/T.cs),iz=Math.floor((oz-T.z0)/T.cs);
 const sx=dx>1e-9?1:dx<-1e-9?-1:0,sz=dz>1e-9?1:dz<-1e-9?-1:0;
 const tdx=sx?T.cs/Math.abs(dx):Infinity,tdz=sz?T.cs/Math.abs(dz):Infinity;
 let tx=sx>0?((ix+1)*T.cs+T.x0-ox)/dx:sx<0?(ix*T.cs+T.x0-ox)/dx:Infinity,tz=sz>0?((iz+1)*T.cs+T.z0-oz)/dz:sz<0?(iz*T.cs+T.z0-oz)/dz:Infinity;
 let best=tmax,bi=-1,tEnter=0;
 while(tEnter<=best){if(ix<0||iz<0||ix>=T.nx||iz>=T.nz)break;const c=iz*T.nx+ix;
  for(let k=T.start[c],e=T.start[c+1];k<e;k++){const i=T.items[k];if(T.stamp[i]===st)continue;T.stamp[i]=st;if(!(T.kind[i]&mask))continue;
   const t=hit(i,ox,oy,oz,dx,dy,dz);if(t>0&&t<best&&(!vis||seen(i,dx,dy,dz))){best=t;bi=i;}}
  if(!sx&&!sz)break;if(tx<tz){tEnter=tx;tx+=tdx;ix+=sx;}else{tEnter=tz;tz+=tdz;iz+=sz;}}
 return bi<0?null:{t:best,kind:T.kind[bi],ny:normalOf(bi)[1],i:bi};}
const what=h=>h?T.labels[T.mesh[h.i]]:'nothing';
AB.cast=(ox,oy,oz,dx,dy,dz,tmax,mask)=>{const h=cast(ox,oy,oz,dx,dy,dz,tmax,mask);return h&&{t:R2(h.t),kind:h.kind,ny:R2(h.ny),what:what(h)};};

// ---------------------------------------------------------------- the plan cut: where the drawn structure crosses a level
AB.section=function(rect,y,mask){mask=mask||WALLS;const out=[],st=++T.st;
 const i0=Math.max(0,Math.floor((rect.x0-T.x0)/T.cs)),i1=Math.min(T.nx-1,Math.floor((rect.x1-T.x0)/T.cs)),j0=Math.max(0,Math.floor((rect.z0-T.z0)/T.cs)),j1=Math.min(T.nz-1,Math.floor((rect.z1-T.z0)/T.cs));
 for(let jz=j0;jz<=j1;jz++)for(let ix=i0;ix<=i1;ix++){const c=jz*T.nx+ix;for(let k=T.start[c],e=T.start[c+1];k<e;k++){const i=T.items[k];if(T.stamp[i]===st)continue;T.stamp[i]=st;if(!(T.kind[i]&mask))continue;
  const b=i*9,t=T.tri,pts=[];for(let a=0;a<3;a++){const p=b+a*3,q=b+((a+1)%3)*3,ya=t[p+1]-y,yb=t[q+1]-y;
   if((ya<0)!==(yb<0)){const s=ya/(ya-yb);pts.push([t[p]+(t[q]-t[p])*s,t[p+2]+(t[q+2]-t[p+2])*s]);}}
  if(pts.length===2&&Math.hypot(pts[0][0]-pts[1][0],pts[0][1]-pts[1][1])>.02)out.push([R2(pts[0][0]),R2(pts[0][1]),R2(pts[1][0]),R2(pts[1][1]),T.kind[i]]);}}
 return out;};

// ---------------------------------------------------------------- one sampling plane: the volume no room claims
// state per 1 m sample: 1 claimed, 0 open (sky above or no wall within 80 m), 3 buried (the ground above), 4 solid or a
// thin gap (under 2 m clear one way), 2 unclaimed and enclosed
// is (x, y, z) in enclosed space? s: 0 open (sky above, or no wall within 80 m one way), 3 buried (the ground above),
// 4 solid or thin (under 2 m clear on an axis, or inside a slab: under 2 m from floor to what is over it), 2 enclosed
function enclosed(x,y,z){const u=cast(x,y,z,0,1,0,80,ALL);if(!u)return {s:0};if(u.kind===KIND.ground)return {s:3};
 const d=[[1,0],[-1,0],[0,1],[0,-1]].map(([a,b])=>cast(x,y,z,a,0,b,80,ALL));if(d.some(h=>!h))return {s:0};
 const t=d.map(h=>h.t);if(Math.min(...t)<.3||t[0]+t[1]<2||t[2]+t[3]<2)return {s:4};
 const f=cast(x,y,z,0,-1,0,80,ALL);if(f&&u.t+f.t<2)return {s:4};
 return {s:2,u,f};}
function plane(rect,yp,step){step=step||1;const nx=Math.max(1,Math.round((rect.x1-rect.x0)/step)),nz=Math.max(1,Math.round((rect.z1-rect.z0)/step));
 const S=new Uint8Array(nx*nz),up=new Float32Array(nx*nz),dn=new Float32Array(nx*nz),who=new Int32Array(nx*nz).fill(-1),upm=new Int32Array(nx*nz).fill(-1),dnm=new Int32Array(nx*nz).fill(-1);
 for(let jz=0;jz<nz;jz++)for(let ix=0;ix<nx;ix++){const x=rect.x0+(ix+.5)*step,z=rect.z0+(jz+.5)*step,c=jz*nx+ix;
  const cl=claims(x,yp,z);if(cl.length){S[c]=1;who[c]=cl[0].i;continue;}
  const E=enclosed(x,yp,z);S[c]=E.s;if(E.s!==2)continue;
  up[c]=E.u.t;dn[c]=E.f?E.f.t:99;upm[c]=T.mesh[E.u.i];dnm[c]=E.f?T.mesh[E.f.i]:-1;}
 // the unclaimed samples in 4-connected parts
 const comp=new Int32Array(nx*nz).fill(-1),parts=[];
 for(let c0=0;c0<nx*nz;c0++){if(S[c0]!==2||comp[c0]>=0)continue;const id=parts.length,q=[c0],cells=[];comp[c0]=id;
  while(q.length){const c=q.pop();cells.push(c);const ix=c%nx,jz=(c-ix)/nx;
   for(const [a,b] of [[1,0],[-1,0],[0,1],[0,-1]]){const i2=ix+a,j2=jz+b;if(i2<0||j2<0||i2>=nx||j2>=nz)continue;const c2=j2*nx+i2;if(S[c2]===2&&comp[c2]<0){comp[c2]=id;q.push(c2);}}}
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9,sx=0,sz=0;const ups=[],dns=[],nb={},over={},under={};
  cells.forEach(c=>{over[upm[c]]=(over[upm[c]]||0)+1;under[dnm[c]]=(under[dnm[c]]||0)+1;const ix=c%nx,jz=(c-ix)/nx,x=rect.x0+(ix+.5)*step,z=rect.z0+(jz+.5)*step;x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);sx+=x;sz+=z;ups.push(up[c]);dns.push(dn[c]);
   for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++){const i2=ix+a,j2=jz+b;if(i2<0||j2<0||i2>=nx||j2>=nz)continue;const w=who[j2*nx+i2];if(w>=0)nb[w]=(nb[w]||0)+1;}});
  const med=v=>{v.sort((a,b)=>a-b);return R2(v[v.length>>1]);};
  parts.push({area:cells.length*step*step,x0:R2(x0-step/2),x1:R2(x1+step/2),z0:R2(z0-step/2),z1:R2(z1+step/2),cx:R2(sx/cells.length),cz:R2(sz/cells.length),
   up:med(ups),down:med(dns),over:T.labels[+Object.entries(over).sort((a,b)=>b[1]-a[1])[0][0]]||'?',under:T.labels[+Object.entries(under).sort((a,b)=>b[1]-a[1])[0][0]]||'nothing',beside:Object.entries(nb).sort((a,b)=>b[1]-a[1]).slice(0,4).map(([i])=>ROOMS[i].id),
   cells:cells.map(c=>c)});}
 return {nx,nz,step,S,parts};}

// ---------------------------------------------------------------- per room: its drawn floor, ceiling, walls, doors, pieces
function med(v){const a=v.filter(q=>q!=null).sort((p,q)=>p-q);return a.length?a[a.length>>1]:null;}
function samplesOf(r){if(r.circle){const C=r.circle,o=[[C.x,C.z]];for(let k=0;k<4;k++){const a=k*Math.PI/2+.4;o.push([C.x+Math.cos(a)*C.r*.5,C.z+Math.sin(a)*C.r*.5]);}return o;}
 const [x0,x1,z0,z1]=r.bb,o=[[r.cx,r.cz]];for(const [a,b] of [[.27,.27],[.73,.27],[.27,.73],[.73,.73]]){const x=x0+(x1-x0)*a,z=z0+(z1-z0)*b;if(inRoom(r,x,z))o.push([x,z]);}return o;}
// the way out through the wall a point of the outline is on: the outward normal there
function outward(r,x,z){if(r.circle){const dx=x-r.circle.x,dz=z-r.circle.z,l=Math.hypot(dx,dz)||1;return [dx/l,dz/l];}
 let best=1e9,n=[0,0];const P=r.P;for(let i=0;i<P.length;i++){const a=P[i],b=P[(i+1)%P.length],ex=b[0]-a[0],ez=b[1]-a[1],L=Math.hypot(ex,ez)||1;
  const s=Math.max(0,Math.min(1,((x-a[0])*ex+(z-a[1])*ez)/(L*L))),px=a[0]+ex*s,pz=a[1]+ez*s,d=Math.hypot(x-px,z-pz);
  if(d<best){best=d;let nx=ez/L,nz=-ex/L;if(inRoom(r,px-nx*.3,pz-nz*.3)===false&&inRoom(r,px+nx*.3,pz+nz*.3)){nx=-nx;nz=-nz;}n=[nx,nz];}}
 return n;}
// K3: the furnishing floor's table (tools/asbuilt/furnish_targets.json, set by asbuilt.py as window.ASBUILT_TARGETS): m2 of
// floor per piece by the room's kind (its use), null: not checked; used when the adapter has no sparseTarget of its own
let TGT=null;
function tableTarget(r){const J=window.ASBUILT_TARGETS;if(!J)return null;if(!TGT)TGT=J.rules.map(q=>[new RegExp(q.kinds,'i'),q.m2]);
 const k=String(r.use||r.name||'');for(const [rx,m2] of TGT)if(rx.test(k))return m2;return null;}
const minArea=()=>{const J=window.ASBUILT_TARGETS;return J&&J.minArea!=null?J.minArea:60;};
function roomCheck(r){const F=[],y0=r.y,top=r.y+r.h,S=samplesOf(r);
 // the drawn floor and ceiling over the sample points
 const triOf=i=>Array.from(T.tri.subarray(i*9,i*9+9)).map(R2);
 // from 1.6 m up (over a slab drawn across the room just above its floor), the faces the eye there sees
 const ey=y0+Math.min(1.6,r.h*.45);
 // a floor met from behind (a pod's one-sided skin seen from inside its own room: Drum's and Torus's dw-tank, K5) is still
 // the floor under the room: taken when no seen face is there, and marked back
 const fl=S.map(([x,z])=>{let h=cast(x,ey,z,0,-1,0,7,ALL,true),back=false;if(!h){h=cast(x,ey,z,0,-1,0,7,ALL);back=!!h;}
  return h?{y:ey-h.t,w:what(h)+(back?' (from behind)':''),tri:triOf(h.i),ny:Math.abs(h.ny),back}:null;});
 const ce=S.map(([x,z])=>{const h=cast(x,ey,z,0,1,0,80,WALLS,true);return h?{y:ey+h.t,w:what(h),tri:triOf(h.i),at:[R2(x),R2(z)]}:null;});
 const pick=v=>{const a=v.filter(q=>q).sort((p,q)=>p.y-q.y);return a.length?a[a.length>>1]:null;},F0=pick(fl),C0=pick(ce);
 const yf=F0&&F0.y,yc=C0&&C0.y,out={id:r.id,floor:yf==null?null:R2(yf),ceiling:yc==null?null:R2(yc),floorWhat:F0&&F0.w,ceilWhat:C0&&C0.w,floorTri:F0&&F0.tri,ceilTri:C0&&C0.tri,ceilAt:C0&&C0.at};
 if(!r.stair&&!r.outdoor){
  if(yf==null)F.push({kind:'height',sub:'no floor',x:R2(r.cx),y:R2(y0),z:R2(r.cz),text:'no drawn floor seen within '+R2(7-(ey-y0))+' m under the room\'s floor (record floor '+R2(y0)+')'});
  // a curved floor (a pod's belly, K5): the faces under the samples slope (|ny| under 0.95 at half of them or more); the
  // record's floor is right when it lies within the drawn floor's own range of heights, 0.35 m either way
  else if(Math.abs(yf-y0)>.35&&!(()=>{const v=fl.filter(q=>q);if(v.filter(q=>q.ny<.95).length*2<v.length)return false;
   const lo=Math.min(...v.map(q=>q.y)),hi=Math.max(...v.map(q=>q.y));out.curvedFloor=[R2(lo),R2(hi)];return y0>=lo-.35&&y0<=hi+.35;})())F.push({kind:'height',sub:'floor',x:R2(r.cx),y:R2(y0),z:R2(r.cz),text:'drawn floor at '+R2(yf)+' ('+F0.w+'), the record\'s at '+R2(y0)+' ('+(yf>y0?'+':'')+R2(yf-y0)+' m)'});
  if(r.noCeil){}else if(yc==null)F.push({kind:'height',sub:'no ceiling',x:R2(r.cx),y:R2(top),z:R2(r.cz),text:'nothing drawn over the room within 80 m (record top '+R2(top)+')'});
  else if(Math.abs(yc-top)>.5)F.push({kind:'height',sub:yc>top?'taller':'shorter',x:R2(r.cx),y:R2(top),z:R2(r.cz),
   text:'drawn ceiling at '+R2(yc)+' ('+C0.w+'), the record\'s top at '+R2(top)+' ('+(yc>top?'+':'')+R2(yc-top)+' m'+(yc>top&&!claims(r.cx,top+.6,r.cz).filter(q=>q!==r).length?', the space over the record no room claims':'')+')'});}
 // the outer shells standing inside the room (Testimony's roof slab and hip roof, 2026-12-07): arch triangles whose centre lies in
 // the room inset 0.3 m, between 0.15 m over its floor and 0.15 m under its top; reported when they add up to 0.5 m² or more.
 // A room whose drawn floor or ceiling is not flat (the Hill's deck, drooping and waving a metre and more across a deep room,
 // 2026-12-08) gives its heights through the adapter's optional floorAt(room, x, z) / ceilAt(room, x, z) (null: the record's
 // flat y / top), and the band follows them
 const FLOORAT=!!(A.floorAt||A.ceilAt);
 let stairSkip=0;
 if(!r.outdoor&&!r.noCeil){const st=++T.st,acc={};let tot=0,sx=0,sy=0,sz=0;
  const i0=Math.max(0,Math.floor((r.bb[0]-T.x0)/T.cs)),i1=Math.min(T.nx-1,Math.floor((r.bb[1]-T.x0)/T.cs)),j0=Math.max(0,Math.floor((r.bb[2]-T.z0)/T.cs)),j1=Math.min(T.nz-1,Math.floor((r.bb[3]-T.z0)/T.cs));
  for(let jz=j0;jz<=j1;jz++)for(let ix=i0;ix<=i1;ix++){const c=jz*T.nx+ix;for(let k=T.start[c],e=T.start[c+1];k<e;k++){const i=T.items[k];if(T.stamp[i]===st)continue;T.stamp[i]=st;if(T.kind[i]!==KIND.arch)continue;
   const b=i*9,t=T.tri,cx=(t[b]+t[b+3]+t[b+6])/3,cy=(t[b+1]+t[b+4]+t[b+7])/3,cz=(t[b+2]+t[b+5]+t[b+8])/3;
   if(FLOORAT){if(!inRoom(r,cx,cz))continue;const fa=A.floorAt?A.floorAt(r,cx,cz):null,ca=A.ceilAt?A.ceilAt(r,cx,cz):null;
    if(cy<(fa==null?y0:fa)+.15||cy>(ca==null?top:ca)-.15)continue;}
   else if(cy<y0+.15||cy>top-.15||!inRoom(r,cx,cz))continue;
   if(!r.circle&&distOutline(r.P,cx,cz)<.3)continue;   /* inset on the outline, not the bounding box: a turned room's own walls (the Hill's sectors, 2026-12-08) */
   if(r.circle&&Math.hypot(cx-r.circle.x,cz-r.circle.z)>r.circle.r-.3)continue;
   if(STAIRS.length&&onStair(cx,cy,cz)){stairSkip++;continue;}
   const e1x=t[b+3]-t[b],e1y=t[b+4]-t[b+1],e1z=t[b+5]-t[b+2],e2x=t[b+6]-t[b],e2y=t[b+7]-t[b+1],e2z=t[b+8]-t[b+2];
   const a=Math.hypot(e1y*e2z-e1z*e2y,e1z*e2x-e1x*e2z,e1x*e2y-e1y*e2x)/2,L=T.labels[T.mesh[i]];acc[L]=(acc[L]||0)+a;tot+=a;sx+=cx*a;sy+=cy*a;sz+=cz*a;}}
  if(tot>=.5)F.push({kind:'height',sub:'shell inside',x:R2(sx/tot),y:R2(sy/tot),z:R2(sz/tot),text:'the outer architecture stands inside the room: '+R2(tot)+' m² of faces at about y '+R2(sy/tot)+' ('+
   Object.entries(acc).sort((p,q)=>q[1]-p[1]).slice(0,3).map(([l,v])=>l+' '+R2(v)+' m²').join(', ')+')'});}
 // the room's own interior walls above its top (a drum drawn taller than its room)
 if(!r.outdoor&&!r.noCeil){const dirs=r.circle?[0,1,2,3,4,5,6,7].map(k=>[Math.cos(k*Math.PI/4+.2),Math.sin(k*Math.PI/4+.2)]):[[1,0],[-1,0],[0,1],[0,-1]];
  let hiY=null,where=null;
  for(let dy=.6;dy<40;dy+=1){const yy=top+dy;let n=0,w=null;
   for(const [a,b] of dirs){let dw;if(r.circle)dw=r.circle.r;else dw=a>0?r.bb[1]-r.cx:a<0?r.cx-r.bb[0]:b>0?r.bb[3]-r.cz:r.cz-r.bb[2];
    const h=cast(r.cx,yy,r.cz,a,0,b,dw+.6,KIND.shell);if(!h||Math.abs(h.t-dw)>.4)continue;const px=r.cx+a*(dw-.3),pz=r.cz+b*(dw-.3);
    if(claims(px,yy,pz).length)continue;n++;w=[R2(r.cx+a*dw),R2(pz+b*.3)];}
   if(n>=Math.max(2,dirs.length/2)){hiY=yy;where=w;}else if(dy>2.6)break;}
  if(hiY!=null)F.push({kind:'height',sub:'walls above',x:R2(r.cx),y:R2(top),z:R2(r.cz),text:'the room\'s drawn walls run on to about y '+R2(hiY)+' ('+R2(hiY-top)+' m over its top, '+R2(top)+'), round space no room claims'});}
 // the doors
 // a door standing well inside its room's outline (more than 0.6 m from every edge: Torus's portals in the middle of a slab,
 // K5) is not in the room's wall: no wall ray is cast for it; it is counted in out.midDoors (K2 checks doors against
 // outlines on the records)
 out.midDoors=0;
 (r.doors||[]).forEach(d=>{if(d.inner)return;if(!r.circle&&inRoom(r,d.x,d.z)&&distOutline(r.P,d.x,d.z)>.6){out.midDoors++;return;}
  if(r.circle&&Math.hypot(d.x-r.circle.x,d.z-r.circle.z)<r.circle.r-.6){out.midDoors++;return;}
  const [nx,nz]=outward(r,d.x,d.z),yy=y0+1,gap=d.gap||0,o={x:d.x,z:d.z,id:d.id,to:d.to};
  const sx=d.x-nx*.6,sz=d.z-nz*.6,want=.6+gap+(d.out?1.2:.6),h=cast(sx,yy,sz,nx,0,nz,want+.01,WALLS);
  if(h&&h.t<.75){F.push(Object.assign({kind:'door',sub:'not opened',y:R2(y0),text:'the doorway '+d.id+' is not cut in the drawn wall ('+what(h)+', '+R2(h.t-.6)+' m from the record\'s door line)'},o));return;}
  if(h){F.push(Object.assign({kind:'door',sub:'into a wall',y:R2(y0),hitTri:triOf(h.i),text:'the doorway '+d.id+' runs into '+what(h)+' '+R2(h.t-.6)+' m beyond its own wall line'+(gap?' (the gap to '+d.to+' is '+R2(gap)+' m)':'')},o));return;}
  {const hd=cast(sx,yy,sz,nx,0,nz,want+.01,KIND.decor);
   if(hd){F.push(Object.assign({kind:'door',sub:'barred by decoration',y:R2(y0),text:'the doorway '+d.id+' is cut, but '+what(hd)+' runs across it '+R2(hd.t-.6)+' m from the record\'s door line'},o));return;}}
  const fx=d.x+nx*(gap+.6),fz=d.z+nz*(gap+.6),cl=claims(fx,yy,fz).filter(q=>q!==r);
  if(!d.out){if(!cl.length)F.push(Object.assign({kind:'door',sub:'onto no room',y:R2(y0),text:'the doorway '+d.id+' comes out on no room (the record says '+d.to+')'},o));
   else if(!cl.some(q=>q.id===d.to))F.push(Object.assign({kind:'door',sub:'wrong room',y:R2(y0),text:'the doorway '+d.id+' comes out in '+cl[0].id+', not '+d.to},o));}
  else if(!cl.length){const E=enclosed(fx,yy+.5,fz),u=E.u;{
    if(E.s===2)F.push(Object.assign({kind:'door',sub:'onto unclaimed',y:R2(y0),text:'the way out '+d.id+' ("'+d.to+'") comes out in enclosed space no room claims (under '+what(u)+', '+R2(u.t)+' m up)'},o));}}});
 // the pieces
 const P=A.pieces(r.id);out.pieces=P?P.length:null;
 /* a ray down a shared edge of two floor boxes misses both (a piece centred on the seam of Xanadu Atitlan's floor rows, 2026-12-09):
    a miss is tried again 2 cm round the piece before it is a void */
 if(P)P.forEach(p=>{const lift=Math.max(0,p.y-y0),dn=(x,z)=>cast(x,p.y+.25,z,0,-1,0,lift+.25+.45,ALL),
   h=dn(p.x,p.z)||[[.02,0],[-.02,0],[0,.02],[0,-.02]].reduce((a,[u,v])=>a||dn(p.x+u,p.z+v),null);
  if(!h)F.push({kind:'piece',sub:'over a void',x:p.x,y:p.y,z:p.z,key:p.key,text:p.key+' stands over no drawn floor (nothing within '+R2(lift+.7)+' m under it)'});
  else if(!r.outdoor&&!inRoom(r,p.x,p.z)&&!r.P.some(([qx,qz])=>Math.hypot(qx-p.x,qz-p.z)<.3)){const ins=[[.25,0],[-.25,0],[0,.25],[0,-.25]].some(([a,b])=>inRoom(r,p.x+a,p.z+b));
   if(!ins)F.push({kind:'piece',sub:'outside its room',x:p.x,y:p.y,z:p.z,key:p.key,text:p.key+' stands outside its room\'s outline'});}});
 if(A.shouldFurnish(r)&&P&&!P.length)F.push({kind:'unfurnished',sub:r.use||'',x:R2(r.cx),y:R2(y0),z:R2(r.cz),text:'furnished by the record ('+(r.use||'?')+', '+R2(r.area||0)+' m²) but holds no piece'});
 {const tf=A.sparseTarget?A.sparseTarget.bind(A):tableTarget,tg=P&&P.length&&A.shouldFurnish(r)?tf(r):null,per=tg?(r.area||0)/P.length:0;
  if(tg&&(r.area||0)>=minArea()&&per>tg)F.push({kind:'sparse',sub:r.use||'',x:R2(r.cx),y:R2(y0),z:R2(r.cz),text:R2(r.area)+' m² holds '+P.length+' pieces: one per '+R2(per)+' m² (the target for '+(r.use||'its kind')+': '+tg+')'});}
 if(A.shouldFurnish(r)&&!P)F.push({kind:'unfurnished',sub:'no record',x:R2(r.cx),y:R2(y0),z:R2(r.cz),text:'the furnisher has no record for it'});
 if(stairSkip)out.stairFaces=stairSkip;
 F.forEach(f=>{f.room=r.id;if(f.x==null){f.x=R2(r.cx);f.z=R2(r.cz);}});out.findings=F;return out;}

// ---------------------------------------------------------------- the steps asbuilt.py calls
AB.begin=function(){A=window.ASBUILT_ADAPTER;if(!A)throw new Error('no ASBUILT_ADAPTER');roomsSetup();UNITS=A.units();
 return {name:A.name,units:UNITS,rooms:ROOMS.map(r=>({id:r.id,name:r.name,use:r.use,unit:r.unit,building:r.building,y:R2(r.y),h:R2(r.h),poly:r.P.map(([x,z])=>[R2(x),R2(z)]),
  circle:r.circle||null,cx:R2(r.cx),cz:R2(r.cz),area:R2(r.area||0),drawn:r.drawn,outdoor:!!r.outdoor,roof:!!r.roof,stair:!!r.stair,sheet:r.sheet||'',storey:r.storey,
  doors:(r.doors||[]).map(d=>({id:d.id,x:d.x,z:d.z,w:d.w,to:d.to,out:!!d.out,inner:!!d.inner,locked:!!d.locked})),
  links:r.links||[],entry:!!r.entry}))};};
// a picture straight down over rect, cut at y (the camera stands at the cut: what is above it is behind the camera)
AB.snapshot=function(rect,yCut,ppm,quality){const W=Math.min(4096,Math.round((rect.x1-rect.x0)*ppm)),H=Math.min(4096,Math.round((rect.z1-rect.z0)*ppm));
 const cam=new THREE.OrthographicCamera(rect.x0,rect.x1,-rect.z0,-rect.z1,.01,600);cam.position.set(0,yCut,0);cam.up.set(0,0,-1);cam.lookAt(0,yCut-1,0);cam.updateMatrixWorld(true);
 const hid=[];scene.traverse(o=>{if((o.isMesh||o.isPoints||o.isLine||o.isSprite)&&o.visible&&!A.snapKeep(o,flags(o))){o.visible=false;hid.push(o);}});
 const fog=scene.fog,bg=scene.background,size=renderer.getSize(new THREE.Vector2()),pr=renderer.getPixelRatio();scene.fog=null;scene.background=new THREE.Color(0xf4f1ea);
 if(A.beforeSnap)A.beforeSnap(rect,yCut);
 renderer.setPixelRatio(1);renderer.setSize(W,H,false);renderer.render(scene,cam);const url=renderer.domElement.toDataURL('image/jpeg',quality||.82);
 if(A.afterSnap)A.afterSnap();
 renderer.setSize(size.x,size.y,false);renderer.setPixelRatio(pr);scene.fog=fog;scene.background=bg;hid.forEach(o=>{o.visible=true;});
 return {url,W,H};};
/* perUnit: no index here; asbuilt.py indexes each unit's rect before it (AB.indexUnit): Voth's city indexed whole ran out of
   memory ("Array buffer allocation failed") */
AB.prepare=function(perUnit){const p=A.prepare?A.prepare():null;let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;UNITS.forEach(u=>{x0=Math.min(x0,u.rect.x0);x1=Math.max(x1,u.rect.x1);z0=Math.min(z0,u.rect.z0);z1=Math.max(z1,u.rect.z1);});
 const roi={x0:Math.floor(x0)-4,x1:Math.ceil(x1)+4,z0:Math.floor(z0)-4,z1:Math.ceil(z1)+4};return {prepared:p,roi,index:perUnit?{tris:0,arch:0,shell:0,ground:0,meshes:0,perUnit:true}:AB.index(roi,1)};};
AB.indexUnit=function(uid,pad){const u=UNITS.find(q=>q.id===uid),r=u.rect,d=pad==null?30:pad;T=null;
 return AB.index({x0:Math.floor(r.x0)-d,x1:Math.ceil(r.x1)+d,z0:Math.floor(r.z0)-d,z1:Math.ceil(r.z1)+d},1);};
// the top of the drawn structure over a rect (the highest arch triangle with a vertex inside it)
function topOf(rect){let y=-1e9;const i0=Math.max(0,Math.floor((rect.x0-T.x0)/T.cs)),i1=Math.min(T.nx-1,Math.floor((rect.x1-T.x0)/T.cs)),j0=Math.max(0,Math.floor((rect.z0-T.z0)/T.cs)),j1=Math.min(T.nz-1,Math.floor((rect.z1-T.z0)/T.cs));
 for(let jz=j0;jz<=j1;jz++)for(let ix=i0;ix<=i1;ix++){const c=jz*T.nx+ix;for(let k=T.start[c],e=T.start[c+1];k<e;k++){const i=T.items[k];if(T.kind[i]!==KIND.arch)continue;const b=i*9;
  for(let a=0;a<3;a++){const x=T.tri[b+a*3],z=T.tri[b+a*3+2];if(x>=rect.x0&&x<=rect.x1&&z>=rect.z0&&z<=rect.z1&&T.tri[b+a*3+1]>y)y=T.tri[b+a*3+1];}}}
 return y;}
// a unit: the planes (its storeys, and 4.5 m steps over the top one to the drawn roofs, and over any storey gap past 6 m), its rooms
/* a unit may set cell (the plane's sample spacing, default 1 m) and onlyLevels (no planes between its levels or over the top
   one): Torus's arcology, 1,484 m across and 44 to 780 m high, outran the harness's 25-minute stall watchdog at 1 m and every 4.5 m */
AB.unit=function(uid,opt){opt=opt||{};const u=UNITS.find(q=>q.id===uid),t0=performance.now(),probe=opt.probe==null?1.5:opt.probe,step=opt.storey||4.5,cell=u.cell||1;
 const ys=u.levels.map(l=>l.y).sort((a,b)=>a-b),planes=ys.map(y=>({y,real:true,name:(u.levels.find(l=>l.y===y)||{}).name||''}));
 if(!u.onlyLevels)for(let i=1;i<ys.length;i++)for(let y=ys[i-1]+step;y<ys[i]-step*.6;y+=step)planes.push({y:R2(y),real:false,name:'between the storeys'});
 const top=topOf(u.rect);if(!u.onlyLevels)for(let y=ys[ys.length-1]+step;y+probe<top;y+=step)planes.push({y:R2(y),real:false,name:'over the top storey, under the drawn roofs'});
 planes.sort((a,b)=>a.y-b.y);
 // two planes within a metre: keep the first (Longsong's 58 and the Loggia's 58.05)
 const P2=[];planes.forEach(p=>{if(P2.length&&Math.abs(P2[P2.length-1].y-p.y)<1){P2[P2.length-1].also=(P2[P2.length-1].also||[]).concat([p.y]);return;}P2.push(p);});
 const outP=P2.map(p=>{const S=plane(u.rect,p.y+probe,cell);return {y:p.y,real:p.real,name:p.name,also:p.also||[],probe:R2(p.y+probe),nx:S.nx,nz:S.nz,step:cell,
  parts:S.parts.filter(q=>q.area>=(opt.minArea||4)).map(q=>Object.assign(q,{cells:q.cells.length>4000?null:q.cells})),
  counts:{claimed:S.S.filter(v=>v===1).length,open:S.S.filter(v=>v===0).length,unclaimed:S.S.filter(v=>v===2).length,solid:S.S.filter(v=>v===4).length,buried:S.S.filter(v=>v===3).length}};});
 const rooms=ROOMS.filter(r=>r.unit===uid&&r.drawn).map(roomCheck);
 return {id:uid,top:R2(top),planes:outP,rooms,ms:Math.round(performance.now()-t0)};};
// every pair of room records that share volume (more than 0.3 m of height and 0.3 m² of plan)
AB.overlaps=function(){const out=[];for(let a=0;a<ROOMS.length;a++){const p=ROOMS[a];for(let b=a+1;b<ROOMS.length;b++){const q=ROOMS[b];
  const dy=Math.min(p.y+p.h,q.y+q.h)-Math.max(p.y,q.y);if(dy<=.3)continue;
  const x0=Math.max(p.bb[0],q.bb[0]),x1=Math.min(p.bb[1],q.bb[1]),z0=Math.max(p.bb[2],q.bb[2]),z1=Math.min(p.bb[3],q.bb[3]);if(x1-x0<=.05||z1-z0<=.05)continue;
  let n=0,sx=0,sz=0;const st=.25;for(let x=x0+st/2;x<x1;x+=st)for(let z=z0+st/2;z<z1;z+=st)if(inRoom(p,x,z)&&inRoom(q,x,z)){n++;sx+=x;sz+=z;}
  const area=n*st*st;if(area<.3)continue;out.push({kind:'overlap',a:p.id,b:q.id,area:R2(area),height:R2(dy),x:R2(sx/n),z:R2(sz/n),y:R2(Math.max(p.y,q.y)),
   text:p.id+' and '+q.id+' share '+R2(area)+' m² of plan over '+R2(dy)+' m of height'+(p.roof||q.roof?' (one is a roof record)':'')});}}
 return out;};
AB.section2=(uid,y,probe)=>{const u=UNITS.find(q=>q.id===uid);return AB.section(u.rect,y+(probe==null?1.2:probe),WALLS);};
})();
