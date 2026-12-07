// ================================================================= HOST — the interiors (the drawing): a storey at a time
// [draw] 40c-ls-rooms.js holds the rooms, 57a-ls-interiors.js their pieces (LSIX.record). This fragment draws them, one
// FLOOR of one building at a time, and only when it is wanted: 320 rooms and some twelve thousand pieces would be millions
// of triangles, and the palaces' walls hide them from outside. A floor is wanted when
//   the cutaway (X: core/host 99-host-cutaway.js, over the units below) opens its building at that storey, or
//   the eye stands in one of its rooms (a view inside, or flown in: the eye is not kept inside the walls, so flying past
//   the palaces never traps it).
// A floor is drawn as its rooms' inner shells (the floor, the ceiling, the walls' inner faces with their doorways, the
// Hall of Pillars' columns, the stairs' flights) on ARCH's materials (the library's render, flags and timber), and its
// pieces through one catalog batch (KratorFurniture.batch, indexed), flushed into a handful of meshes. A few floors are
// kept built; the rest are dropped. window._interiors reports.
const LSIXD=(function(){const RM=LS.ROOMS,G={},ORDER=[],KEEP=6;
 // ---------------------------------------------------------------- the cutaway's units: the buildings, and their floors
 const UNIT_OF={'white-palace':'white-palace','lower-gate':'white-palace','assembly':'white-palace','red-palace':'red-palace','red-wings':'red-palace',
  'hall-of-hours':'red-palace','observatory':'red-palace','eastern-watch':'eastern-watch'};
 // every ward and rock-top outbuilding with rooms (40c): a unit each so every building's interior shells & furnishings are built and exported
 const OUT_BLDS=LS.BUILDINGS.filter(B=>!UNIT_OF[B.id]&&(B.base==='ward'||B.base==='rock')&&RM.list.some(r=>r.building===B.id));
 OUT_BLDS.forEach(B=>{UNIT_OF[B.id]=B.id;});
 const drawn=r=>r.furnish!=='vault'&&!r.roof&&UNIT_OF[r.building];
 // the open-air rooms (the Debate Court, the loggia, the roof walk) are one group of their own, always drawn: their pieces
 // (the examiner's dais, the benches) stand in the open, and their ground is the court's paving and the roofs already
 const OPEN='open@air';
 const FLOORS={};RM.list.forEach(r=>{if(!drawn(r))return;const u=UNIT_OF[r.building],y=Math.round(r.y*100)/100;(FLOORS[u]=FLOORS[u]||new Set()).add(y);});
 const NAMES={'31':'the stores (L1, in the base)','35.5':'the Hall of Pillars, the keepers (L1)','40':'the School, the Lower Gate, the Assembly (L2); the Founders (R1)',
  '44.5':'the cells, the refectory, the Hall of Welcome (L3); the upper kora, the treasury, the seals (R1)','49':'Testimony, the Restoration Halls, the library (L4); the Great Archive (R2)',
  '53.5':'the copyists, the case files, the drawing office, the guest scholars (L4, upper); the Archive\'s reading hall, stacks III and IV (R2)',
  '58':'the masters\' cells (the inner ranges); the illuminators, the repair bindery, the cold store (R2, upper)','58.05':'the Loggia of the Court',
  '62.5':'the Hall of Stillness, the Abbot, the Council (R3); the wings\' horn players','67':'the Hall of Hours, the Observatory (LR)','71.5':'the Chronicle Hall (R3)','68.86':'the Eastern Watch','82.74':'the roof walk'};
 const UNITS=[{id:'white-palace',name:'The White Palace (and the Lower Gate, the Assembly)',x:0,z:51.5,w:194,d:90},
  {id:'red-palace',name:'The Red Palace (and its wings, the roof\'s drums)',x:0,z:122,w:174,d:60},
  {id:'eastern-watch',name:'The Eastern Watch',x:96,z:118,r:6.2}].concat(OUT_BLDS.map(B=>({id:B.id,name:B.name,x:B.x,z:B.z,w:B.w,d:B.d,ward:true})))
  .map(u=>Object.assign(u,{levels:[...(FLOORS[u.id]||[])].sort((a,b)=>a-b).map((y,i)=>({y,name:u.ward?(i?'the upper storey'+((FLOORS[u.id]&&FLOORS[u.id].size>2)?' ('+(i+1)+')':''):'the ground floor'):NAMES[String(y)]||''}))}));
 // ---------------------------------------------------------------- geometry: quads into per-family arrays (ARCH's materials)
 const INDOOR_UNI={uIndoorMask:{value:1},uRoomAmb:{value:new THREE.Vector3(.2,.22,.26)}};
 const FURN_MAT=new Map();
 function indoorMat(m,tag){
  if(!m||m.isMeshBasicMaterial||m.userData.indoorHooked)return m;
  m.userData.indoorHooked=true;m.userData.interiorFlag=1;
  const prev=m.onBeforeCompile,prevKey=m.customProgramCacheKey?m.customProgramCacheKey.bind(m):()=>'';
  m.onBeforeCompile=(sh,ren)=>{
   if(prev)prev(sh,ren);
   sh.uniforms.uIndoorMask=INDOOR_UNI.uIndoorMask;sh.uniforms.uRoomAmb=INDOOR_UNI.uRoomAmb;
   sh.fragmentShader='uniform float uIndoorMask;\nuniform vec3 uRoomAmb;\n'+sh.fragmentShader;
   const lfb=(THREE.ShaderChunk.lights_fragment_begin||'')
    .replace('getDirectionalDirectLightIrradiance( directionalLight, geometry, directLight );',
     'getDirectionalDirectLightIrradiance( directionalLight, geometry, directLight );\ndirectLight.color *= ( 1.0 - uIndoorMask );')
    .replace('irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometry );',
     'irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometry ) * ( 1.0 - uIndoorMask );')
    .replace('#if defined( RE_IndirectSpecular )',
     '#if defined( RE_IndirectDiffuse )\nirradiance = mix( irradiance, uRoomAmb * 3.14159265, uIndoorMask );\n#endif\n#if defined( RE_IndirectSpecular )');
   sh.fragmentShader=sh.fragmentShader.replace('#include <lights_fragment_begin>',lfb);
  };
  m.customProgramCacheKey=()=>prevKey()+':ls-indoor-'+(tag||'std');
  return m;}
 const MAT={
  dark:indoorMat(new THREE.MeshStandardMaterial({vertexColors:true,roughness:.92}),'dark'),
  cloth:indoorMat(new THREE.MeshStandardMaterial({vertexColors:true,roughness:.88,side:THREE.DoubleSide}),'cloth')
 };
 const mat=f=>MAT[f]||(MAT[f]=indoorMat((ARCH.MATS[f]||ARCH.MATS.wall)(),f));
 const cl=h=>{const c=new THREE.Color(h).convertSRGBToLinear();return [c.r,c.g,c.b];};
 function bucket(B,f){return B[f]||(B[f]={p:[],n:[],u:[],c:[]});}
 let CUR_BOX=null;
 // a triangle facing N (its winding turned to match), UVs from the world (2 m to a tile) or given (uv: one a corner),
 // colour C; a quad is two
 function tri(B,f,a,b,c,N,C,uv){const S=bucket(B,f),ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  if((uy*vz-uz*vy)*N[0]+(uz*vx-ux*vz)*N[1]+(ux*vy-uy*vx)*N[2]<0){const t=b;b=c;c=t;if(uv)uv=[uv[0],uv[2],uv[1]];}
  const U=p=>Math.abs(N[1])>.7?[p[0]/2,p[2]/2]:Math.abs(N[0])>.7?[p[2]/2,p[1]/2]:[p[0]/2,p[1]/2];
  const doAO=!!(CUR_BOX&&f!=='pane'&&f!=='still'&&typeof KROOMLIGHT!=='undefined');
  [a,b,c].forEach((p,i)=>{S.p.push(p[0],p[1],p[2]);S.n.push(N[0],N[1],N[2]);S.u.push(...(uv?uv[i]:U(p)));
   const ao=doAO?KROOMLIGHT.vertexCornerAO(p[0],p[1],p[2],N[0],N[1],N[2],CUR_BOX,.85):1;
   S.c.push(C[0]*ao,C[1]*ao,C[2]*ao);});}
 function quad(B,f,a,b,c,d,N,C,uv){tri(B,f,a,b,c,N,C,uv&&[uv[0],uv[1],uv[2]]);tri(B,f,a,c,d,N,C,uv&&[uv[0],uv[2],uv[3]]);}
 // Smooth per-vertex normal triangle & quad emitters (for sculpted metalwork, curved conduits, droplets & ripples)
 function triS(B,f,a,b,c,Na,Nb,Nc,C,uv){const S=bucket(B,f),ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  const mx=Na[0]+Nb[0]+Nc[0],my=Na[1]+Nb[1]+Nc[1],mz=Na[2]+Nb[2]+Nc[2];
  if((uy*vz-uz*vy)*mx+(uz*vx-ux*vz)*my+(ux*vy-uy*vx)*mz<0){const t=b;b=c;c=t;const tn=Nb;Nb=Nc;Nc=tn;if(uv)uv=[uv[0],uv[2],uv[1]];}
  const ns=[Na,Nb,Nc],doAO=!!(CUR_BOX&&f!=='pane'&&f!=='still'&&typeof KROOMLIGHT!=='undefined');
  [a,b,c].forEach((p,i)=>{const N=ns[i],U=Math.abs(N[1])>.7?[p[0]/2,p[2]/2]:Math.abs(N[0])>.7?[p[2]/2,p[1]/2]:[p[0]/2,p[1]/2];
   S.p.push(p[0],p[1],p[2]);S.n.push(N[0],N[1],N[2]);S.u.push(...(uv?uv[i]:U));
   const ao=doAO?KROOMLIGHT.vertexCornerAO(p[0],p[1],p[2],N[0],N[1],N[2],CUR_BOX,.85):1;
   S.c.push(C[0]*ao,C[1]*ao,C[2]*ao);});}
 function quadS(B,f,a,b,c,d,Na,Nb,Nc,Nd,C,uv){
  triS(B,f,a,b,c,Na,Nb,Nc,C,uv&&[uv[0],uv[1],uv[2]]);
  triS(B,f,a,c,d,Na,Nc,Nd,C,uv&&[uv[0],uv[2],uv[3]]);}
 // a box turned ry about (x, y, z) from local bounds; uvs: per face ('+z' front, '-z', '+x', '-x', 'top') [u0, u1, v0, v1]
 // (u left to right as the face is seen, v up) or its four corners' [u, v], the rest from the world
 function obox(B,f,x,y,z,ry,lx0,lx1,ly0,ly1,lz0,lz1,C,uvs){const cs=Math.cos(ry),sn=Math.sin(ry),T=(a,b,c)=>[x+a*cs+c*sn,y+b,z-a*sn+c*cs],R=(a,c)=>[a*cs+c*sn,0,-a*sn+c*cs];
  const F=(k,p,N)=>{const q=uvs&&uvs[k];quad(B,f,p[0],p[1],p[2],p[3],N,C,q&&(Array.isArray(q[0])?q:[[q[0],q[2]],[q[1],q[2]],[q[1],q[3]],[q[0],q[3]]]));};
  F('+z',[T(lx0,ly0,lz1),T(lx1,ly0,lz1),T(lx1,ly1,lz1),T(lx0,ly1,lz1)],R(0,1));F('-z',[T(lx1,ly0,lz0),T(lx0,ly0,lz0),T(lx0,ly1,lz0),T(lx1,ly1,lz0)],R(0,-1));
  F('+x',[T(lx1,ly0,lz1),T(lx1,ly0,lz0),T(lx1,ly1,lz0),T(lx1,ly1,lz1)],R(1,0));F('-x',[T(lx0,ly0,lz0),T(lx0,ly0,lz1),T(lx0,ly1,lz1),T(lx0,ly1,lz0)],R(-1,0));
  F('top',[T(lx0,ly1,lz1),T(lx1,ly1,lz1),T(lx1,ly1,lz0),T(lx0,ly1,lz0)],[0,1,0]);
  if(ly0>.04)F('bot',[T(lx0,ly0,lz0),T(lx1,ly0,lz0),T(lx1,ly0,lz1),T(lx0,ly0,lz1)],[0,-1,0]);}
 function box(B,f,x0,x1,y0,y1,z0,z1,C,withBot){
  quad(B,f,[x0,y1,z0],[x0,y1,z1],[x1,y1,z1],[x1,y1,z0],[0,1,0],C);
  if(withBot!==false)quad(B,f,[x0,y0,z0],[x1,y0,z0],[x1,y0,z1],[x0,y0,z1],[0,-1,0],C);
  quad(B,f,[x0,y0,z1],[x1,y0,z1],[x1,y1,z1],[x0,y1,z1],[0,0,1],C);quad(B,f,[x1,y0,z0],[x0,y0,z0],[x0,y1,z0],[x1,y1,z0],[0,0,-1],C);
  quad(B,f,[x1,y0,z1],[x1,y0,z0],[x1,y1,z0],[x1,y1,z1],[1,0,0],C);quad(B,f,[x0,y0,z0],[x0,y0,z1],[x0,y1,z1],[x0,y1,z0],[-1,0,0],C);}
 // ---------------------------------------------------------------- the windows a room's walls stand behind
 // LS_WINS (62: every window ARCH drew on a facade) matched to a room's edges: facing out the way the edge faces, its
 // face within 4 m out of the edge (the wall's thickness, the batter), along it with room to spare, its height inside the
 // room's below the painted band. windowsOf(r) -> [{edge, u0, u1, v0, v1, dd (the depth to the face), x, y, z, nx, nz, round}]
 const WIN_OF={};
 function windowsOf(r){if(WIN_OF[r.id])return WIN_OF[r.id];const out=[];if(r.outdoor||!r.poly)return (WIN_OF[r.id]=out);
  const P=r.poly,n=P.length,cx=P.reduce((s,p)=>s+p[0],0)/n,cz=P.reduce((s,p)=>s+p[1],0)/n,y0=r.y,y1=r.y+r.h;
  for(let i=0;i<n;i++){const a=P[i],b=P[(i+1)%n],L=Math.hypot(b[0]-a[0],b[1]-a[1]);if(L<1)continue;const tx=(b[0]-a[0])/L,tz=(b[1]-a[1])/L;
   let nx=-tz,nz=tx;if(((a[0]+b[0])/2-cx)*nx+((a[1]+b[1])/2-cz)*nz>0){nx=-nx;nz=-nz;}
   for(const w of LS_WINS){if(w[3]*-nx+w[4]*-nz<.9||w[1]<y0+.25||w[1]+w[6]>y1-.55)continue;
    const dd=(w[0]-a[0])*-nx+(w[2]-a[1])*-nz,u=(w[0]-a[0])*tx+(w[2]-a[1])*tz,hw=w[5];
    if(dd<.05||dd>4||u<hw+.12||u>L-hw-.12)continue;
    /* not through another room: a facade's window 4 m off stood for the next cell's wall too, and its reveal ran across the
       passage between (the L3 passages to the front range, 1.4 m over the floor: no walker passed) */
    {const qx=a[0]+tx*u-nx*.4,qz=a[1]+tz*u-nz*.4;
     if(LS.ROOMS.list.some(q=>q!==r&&!q.outdoor&&Math.abs(q.y-r.y)<1.2&&(q.circle?Math.hypot(qx-q.circle.x,qz-q.circle.z)<q.circle.r:qx>q.x0&&qx<q.x1&&qz>q.z0&&qz<q.z1)))continue;}
    out.push({edge:i,u0:u-hw,u1:u+hw,v0:w[1],v1:w[1]+w[6],dd,x:a[0]+tx*u,y:w[1]+w[6]/2,z:a[1]+tz*u,nx,nz,round:w[7]||0});}}
  return (WIN_OF[r.id]=out);}
 // the daylight behind the panes: one unlit material for every floor, its colour the hour's sky (89x: LSIXD.PANE)
 const PANE=new THREE.MeshBasicMaterial({color:0xdde6f2,toneMapped:false});MAT.pane=PANE;
 // the Room of Slow Water's held water: refractive pale aqua with smooth specular normals (upgraded to held_water.gdshader in Godot)
 MAT.still=indoorMat(new THREE.MeshStandardMaterial({color:0xb8e6f4,emissive:0x1a3d4c,emissiveIntensity:.38,roughness:.03,metalness:.08,transparent:true,opacity:.78}),'still');
 // Precompute stairwell ceiling & floor cutouts so every multi-storey flight and the Deep Stair head are physically walkable!
 const FLOOR_HOLES={},CEIL_HOLES={};
 {const ds0=LS.VAULT&&LS.VAULT[0];if(ds0)FLOOR_HOLES['rp.k0.deep-stair']=[{x0:ds0.x0+.12,x1:ds0.x1-.12,z0:ds0.z0+.12,z1:ds0.z0+12.8}];
  RM.list.forEach(r=>{if(!r.flight)return;const F=r.flight,dx=F.b[0]-F.a[0],dz=F.b[1]-F.a[1],hw=F.w/2+.08;
   const t0=Math.max(0,Math.min(.55,(r.h-3.05)/Math.max(1,F.rise)));
   const sx0=F.a[0]+dx*t0,sz0=F.a[1]+dz*t0,sx1=F.b[0],sz1=F.b[1];
   const boxH=Math.abs(dz)>Math.abs(dx)?{x0:Math.min(sx0,sx1)-hw,x1:Math.max(sx0,sx1)+hw,z0:Math.min(sz0,sz1)-.15,z1:Math.max(sz0,sz1)+.25,head:F.b}
    :{x0:Math.min(sx0,sx1)-.15,x1:Math.max(sx0,sx1)+.25,z0:Math.min(sz0,sz1)-hw,z1:Math.max(sz0,sz1)+hw,head:F.b};
   (CEIL_HOLES[r.id]=CEIL_HOLES[r.id]||[]).push(boxH);
   if(F.to)(FLOOR_HOLES[F.to]=FLOOR_HOLES[F.to]||[]).push(boxH);});}
 // Subdivide a horizontal rectangular slab [x0..x1, z0..z1] around rectangular holes [{x0,x1,z0,z1}] + 85 cm corner AO creases
 function hSlab(B,f,x0,x1,z0,z1,y,ny,holes,C){
  const xs=[...new Set([x0,x1,Math.min(x1,x0+.85),Math.max(x0,x1-.85)].concat(...(holes||[]).map(h=>[Math.max(x0,Math.min(x1,h.x0)),Math.max(x0,Math.min(x1,h.x1))])))].sort((a,b)=>a-b);
  const zs=[...new Set([z0,z1,Math.min(z1,z0+.85),Math.max(z0,z1-.85)].concat(...(holes||[]).map(h=>[Math.max(z0,Math.min(z1,h.z0)),Math.max(z0,Math.min(z1,h.z1))])))].sort((a,b)=>a-b);
  for(let i=1;i<xs.length;i++)for(let j=1;j<zs.length;j++){
   const xa=xs[i-1],xb=xs[i],za=zs[j-1],zb=zs[j];if(xb-xa<.008||zb-za<.008)continue;
   const xm=(xa+xb)/2,zm=(za+zb)/2;
   if(holes&&holes.some(h=>xm>h.x0&&xm<h.x1&&zm>h.z0&&zm<h.z1))continue;
   quad(B,f,[xa,y,za],[xb,y,za],[xb,y,zb],[xa,y,zb],[0,ny,0],C);}}
 // the same for a round room (a convex outline P [[x, z]]): the cells round the holes, each clipped to the outline
 // (Sutherland-Hodgman on a convex polygon) and fanned (the Assembly drum's storeys, where its flight comes through)
 function cSlab(B,f,P,y,ny,holes,C){
  const n=P.length,cx=P.reduce((s,p)=>s+p[0],0)/n,cz=P.reduce((s,p)=>s+p[1],0)/n;
  const X=P.map(p=>p[0]),Z=P.map(p=>p[1]),x0=Math.min(...X),x1=Math.max(...X),z0=Math.min(...Z),z1=Math.max(...Z);
  const cl=(v,a,b)=>Math.max(a,Math.min(b,v));
  const xs=[...new Set([x0,x1].concat(...holes.map(h=>[cl(h.x0,x0,x1),cl(h.x1,x0,x1)])))].sort((a,b)=>a-b);
  const zs=[...new Set([z0,z1].concat(...holes.map(h=>[cl(h.z0,z0,z1),cl(h.z1,z0,z1)])))].sort((a,b)=>a-b);
  // the outline's edges as inside half-planes (the side its centre is on)
  const E=P.map((p,i)=>{const q=P[(i+1)%n],ex=q[0]-p[0],ez=q[1]-p[1],s=Math.sign(ex*(cz-p[1])-ez*(cx-p[0]))||1;return [p,ex,ez,s];});
  const clip=poly=>{for(const [p,ex,ez,s] of E){const side=v=>s*(ex*(v[1]-p[1])-ez*(v[0]-p[0])),out=[];
    for(let i=0;i<poly.length;i++){const a=poly[i],b=poly[(i+1)%poly.length],sa=side(a),sb=side(b);
     if(sa>=0)out.push(a);if((sa>=0)!==(sb>=0)){const t=sa/(sa-sb);out.push([a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t]);}}
    poly=out;if(poly.length<3)return poly;}return poly;};
  for(let i=1;i<xs.length;i++)for(let j=1;j<zs.length;j++){
   const xa=xs[i-1],xb=xs[i],za=zs[j-1],zb=zs[j];if(xb-xa<.008||zb-za<.008)continue;
   const xm=(xa+xb)/2,zm=(za+zb)/2;if(holes.some(h=>xm>h.x0&&xm<h.x1&&zm>h.z0&&zm<h.z1))continue;
   const q=clip([[xa,za],[xb,za],[xb,zb],[xa,zb]]);
   for(let k=1;k<q.length-1;k++)tri(B,f,[q[0][0],y,q[0][1]],[q[k][0],y,q[k][1]],[q[k+1][0],y,q[k+1][1]],[0,ny,0],C);}}
 // Analytic smooth per-vertex-normal 3D water droplet / meniscus mesh emitter into bucket `still`
 function addDrop(B,cx,cy,cz,rx,ry,taper,C){
  const NA=28,NR=18;
  const ring=(v)=>{
   const th=v*Math.PI,st=Math.sin(th),ct=Math.cos(th);
   // Smooth teardrop profile: fuller lower belly (ct < 0), gently pinched upper tail (ct > 0) when taper > 0
   const shape=ct>0?Math.pow(st,1+taper*.62):st*(1+.12*(-ct)*taper);
   const rr=rx*shape,yy=cy+ry*ct;
   const dydth=-ry*st,drdth=rx*(ct>0?(1+taper*.62)*Math.pow(Math.max(1e-3,st),taper*.62)*ct:ct*(1+.12*(-ct)*taper)-.12*st*st*taper);
   return {rr,yy,nr:Math.abs(dydth)+1e-5,ny:drdth};
  };
  const vN=(R,ca,sa)=>{const nx=ca*R.nr,ny=R.ny,nz=sa*R.nr,nl=Math.hypot(nx,ny,nz)||1;return [nx/nl,ny/nl,nz/nl];};
  const ZUV=[[0,0],[0,0],[0,0],[0,0]],ZUV3=[[0,0],[0,0],[0,0]];
  for(let j=0;j<NR;j++){
   const A=ring(j/NR),D=ring((j+1)/NR);
   for(let i=0;i<NA;i++){
    const a0=i/NA*Math.PI*2,a1=(i+1)/NA*Math.PI*2;
    const ca0=Math.cos(a0),sa0=Math.sin(a0),ca1=Math.cos(a1),sa1=Math.sin(a1);
    const p00=[cx+ca0*A.rr,A.yy,cz+sa0*A.rr],p10=[cx+ca1*A.rr,A.yy,cz+sa1*A.rr];
    const p01=[cx+ca0*D.rr,D.yy,cz+sa0*D.rr],p11=[cx+ca1*D.rr,D.yy,cz+sa1*D.rr];
    const n00=vN(A,ca0,sa0),n10=vN(A,ca1,sa1),n01=vN(D,ca0,sa0),n11=vN(D,ca1,sa1);
    if(j===0)triS(B,'still',[cx,A.yy,cz],p11,p01,[0,1,0],n11,n01,C,ZUV3);
    else if(j===NR-1)triS(B,'still',p00,p10,[cx,D.yy,cz],n00,n10,[0,-1,0],C,ZUV3);
    else quadS(B,'still',p00,p10,p11,p01,n00,n10,n11,n01,C,ZUV);}}}
 // Smooth swept tubular conduit + optional decorative collar rings along a 3D station curve `pts: [[x,y,z,r], ...]`
 function sweepTube(B,f,pts,nSeg,C){
  const M=pts.length;if(M<2)return;
  const frames=[];
  let prevU=[1,0,0];
  for(let k=0;k<M;k++){
   const pPrev=pts[Math.max(0,k-1)],pNext=pts[Math.min(M-1,k+1)];
   let tx=pNext[0]-pPrev[0],ty=pNext[1]-pPrev[1],tz=pNext[2]-pPrev[2];
   const tl=Math.hypot(tx,ty,tz)||1;tx/=tl;ty/=tl;tz/=tl;
   // Parallel-transport perpendicular frame (u, v) so tube never twists at vertical apex/nozzle!
   let ux=prevU[0]-tx*(prevU[0]*tx+prevU[1]*ty+prevU[2]*tz);
   let uy=prevU[1]-ty*(prevU[0]*tx+prevU[1]*ty+prevU[2]*tz);
   let uz=prevU[2]-tz*(prevU[0]*tx+prevU[1]*ty+prevU[2]*tz);
   let ul=Math.hypot(ux,uy,uz);
   if(ul<1e-4){ux=1;uy=0;uz=0;ul=1;}
   ux/=ul;uy/=ul;uz/=ul;prevU=[ux,uy,uz];
   const vx=ty*uz-tz*uy,vy=tz*ux-tx*uz,vz=tx*uy-ty*ux;
   // Radial slope term for exact surface normal on flared/tapered bell sections
   const ds=Math.hypot(pNext[0]-pPrev[0],pNext[1]-pPrev[1],pNext[2]-pPrev[2])||1e-3;
   const drds=(pNext[3]-pPrev[3])/ds;
   frames.push({p:pts[k],t:[tx,ty,tz],u:[ux,uy,uz],v:[vx,vy,vz],r:pts[k][3],drds});
  }
  const ringPt=(F,ang)=>{
   const ca=Math.cos(ang),sa=Math.sin(ang);
   const rx=F.u[0]*ca+F.v[0]*sa,ry=F.u[1]*ca+F.v[1]*sa,rz=F.u[2]*ca+F.v[2]*sa;
   let nx=rx-F.t[0]*F.drds,ny=ry-F.t[1]*F.drds,nz=rz-F.t[2]*F.drds;
   const nl=Math.hypot(nx,ny,nz)||1;
   return {p:[F.p[0]+rx*F.r,F.p[1]+ry*F.r,F.p[2]+rz*F.r],n:[nx/nl,ny/nl,nz/nl]};
  };
  for(let k=0;k<M-1;k++){
   const FA=frames[k],FB=frames[k+1];
   for(let i=0;i<nSeg;i++){
    const a0=i/nSeg*Math.PI*2,a1=(i+1)/nSeg*Math.PI*2;
    const v00=ringPt(FA,a0),v10=ringPt(FA,a1),v11=ringPt(FB,a1),v01=ringPt(FB,a0);
    quadS(B,f,v00.p,v10.p,v11.p,v01.p,v00.n,v10.n,v11.n,v01.n,C);}}
 }
 // the colours: lime white for the plain rooms, red ochre for the Red Palace's sacred ones, the floors' boards and flags
 const PAINT=[1,1,1],CASE=cl(0x5e3420),WHITE=cl(0xece6da),RED=cl(0x9a3a2c),OCHRE=cl(0xd8b070),FLAG=cl(0x9a948a),BOARD=cl(0x8a6a4a),CEIL=cl(0x6a4a34),DARK=cl(0x2a1e18),LAC=cl(0x8e2a1e),BLUE=cl(0x2e5a9c);
 const WALL_IN=0.045;
 let DOOR_SEEN=new Set();
 function insetPoly(P0,cx,cz,ins){
  const n=P0.length,en=[];
  for(let i=0;i<n;i++){const a=P0[i],b=P0[(i+1)%n],L=Math.hypot(b[0]-a[0],b[1]-a[1])||1;
   let nx=-(b[1]-a[1])/L,nz=(b[0]-a[0])/L;if(((a[0]+b[0])/2-cx)*nx+((a[1]+b[1])/2-cz)*nz>0){nx=-nx;nz=-nz;}en.push([nx,nz]);}
  return P0.map((p,i)=>{const nA=en[(i+n-1)%n],nB=en[i];let mx=nA[0]+nB[0],mz=nA[1]+nB[1],ml=Math.hypot(mx,mz);
   if(ml<1e-4){mx=nB[0];mz=nB[1];ml=1;}else{mx/=ml;mz/=ml;}
   const sc=ins/Math.max(.45,mx*nB[0]+mz*nB[1]);return [p[0]+mx*sc,p[1]+mz*sc];});}
 function vSpan(B,f,at,s0,s1,va,vb,y0,y1,N,wc,friezeCol){
  const fb0=y1-.50,fb1=y1-.20,raw=[va,vb];
  for(const c of [y0+.85,y1-.85,fb0,fb1])if(c>va+.015&&c<vb-.015)raw.push(c);
  const pts=[...new Set(raw.map(v=>Math.round(v*1000)/1000))].sort((a,b)=>a-b);
  for(let j=1;j<pts.length;j++){const v0=pts[j-1],v1=pts[j];if(v1-v0<.005)continue;
   const vm=(v0+v1)*.5,col=(friezeCol&&vm>fb0-.002&&vm<fb1+.002)?friezeCol:wc;
   quad(B,f,at(s0,v0),at(s1,v0),at(s1,v1),at(s0,v1),N,col);}}
 function roomShell(B,r){const y0=r.y,y1=r.y+r.h,isAsm=r.id==='wp.assembly',yWall1=y1;
  // (the Assembly was drawn open to its cone until 2026-12-06: its walls ran to the drum's top round 18 m of empty drum; it
  // is now ceiled on its columns' capitals, the drum's upper storeys rooms of their own, 40c)
  const openCone=r.id==='lr.hours'||r.id==='lr.observatory'||r.id==='lr.watch';
  const sacred=r.tier>=4||r.building==='red-palace'&&r.tier>=3,wc=sacred?RED:r.tier>=3?OCHRE:WHITE,friezeCol=sacred?BLUE:LAC;
  const P0=r.poly,n=P0.length,cx=P0.reduce((s,p)=>s+p[0],0)/n,cz=P0.reduce((s,p)=>s+p[1],0)/n;
  CUR_BOX=r.outdoor?null:[r.x0,y0+.02,r.z0,r.x1,yWall1,r.z1];
  const ff=r.tier>=2&&!r.outdoor?'wood':'paving',fc=ff==='wood'?BOARD:FLAG;
  if(r.outdoor){
   for(let i=0;i<n;i++){const p=P0[i],q=P0[(i+1)%n];tri(B,ff,[cx,y0+.02,cz],[q[0],y0+.02,q[1]],[p[0],y0+.02,p[1]],[0,1,0],fc);}
   CUR_BOX=null;return;
  }
  const P=insetPoly(P0,cx,cz,WALL_IN);
  const fHoles=FLOOR_HOLES[r.id]||null,cHoles=CEIL_HOLES[r.id]||null;
  if(!r.circle&&n===4&&(fHoles||cHoles)){
   hSlab(B,ff,r.x0+WALL_IN,r.x1-WALL_IN,r.z0+WALL_IN,r.z1-WALL_IN,y0+.02,1,fHoles,fc);
   if(!openCone)hSlab(B,'wood',r.x0+WALL_IN,r.x1-WALL_IN,r.z0+WALL_IN,r.z1-WALL_IN,y1,-1,cHoles,CEIL);
   // Frame stairwell floor openings with a timber kerb & protective rail on the non-exit sides
   if(fHoles)fHoles.forEach(h=>{
    const hx0=Math.max(r.x0+.08,h.x0),hx1=Math.min(r.x1-.08,h.x1),hz0=Math.max(r.z0+.08,h.z0),hz1=Math.min(r.z1-.08,h.z1);
    quad(B,'wood',[hx0,y0-.33,hz0],[hx1,y0-.33,hz0],[hx1,y0+.02,hz0],[hx0,y0+.02,hz0],[0,0,1],DARK);
    quad(B,'wood',[hx1,y0-.33,hz1],[hx0,y0-.33,hz1],[hx0,y0+.02,hz1],[hx1,y0+.02,hz1],[0,0,-1],DARK);
    quad(B,'wood',[hx0,y0-.33,hz1],[hx0,y0-.33,hz0],[hx0,y0+.02,hz0],[hx0,y0+.02,hz1],[1,0,0],DARK);
    quad(B,'wood',[hx1,y0-.33,hz0],[hx1,y0-.33,hz1],[hx1,y0+.02,hz1],[hx1,y0+.02,hz0],[-1,0,0],DARK);
   });
  }else if(r.circle&&(fHoles||cHoles)){
   // a round room a flight comes through (the Assembly drum's storeys): the slabs round the opening, its rim kerbed
   cSlab(B,ff,P,y0+.02,1,fHoles||[],fc);
   if(!openCone)cSlab(B,'wood',P,y1,-1,cHoles||[],CEIL);
   if(fHoles)fHoles.forEach(h=>{const hx0=h.x0,hx1=h.x1,hz0=h.z0,hz1=h.z1;
    quad(B,'wood',[hx0,y0-.33,hz0],[hx1,y0-.33,hz0],[hx1,y0+.02,hz0],[hx0,y0+.02,hz0],[0,0,1],DARK);
    quad(B,'wood',[hx1,y0-.33,hz1],[hx0,y0-.33,hz1],[hx0,y0+.02,hz1],[hx1,y0+.02,hz1],[0,0,-1],DARK);
    quad(B,'wood',[hx0,y0-.33,hz1],[hx0,y0-.33,hz0],[hx0,y0+.02,hz0],[hx0,y0+.02,hz1],[1,0,0],DARK);
    quad(B,'wood',[hx1,y0-.33,hz0],[hx1,y0-.33,hz1],[hx1,y0+.02,hz1],[hx1,y0+.02,hz0],[-1,0,0],DARK);
    // the rail round the opening's long sides and its far end (the flight arrives at its near end)
    const head=h.head||[hx1,hz1],far=Math.abs(head[0]-hx0)<Math.abs(head[0]-hx1)?hx1:hx0;
    for(const zr of [hz0,hz1])box(B,'wood',hx0,hx1,y0+.95,y0+1.05,zr-.04,zr+.04,DARK);
    box(B,'wood',far-.04,far+.04,y0+.95,y0+1.05,hz0,hz1,DARK);
    for(let k=0;k<=6;k++){const xx=hx0+(hx1-hx0)*k/6;for(const zr of [hz0,hz1])box(B,'wood',xx-.035,xx+.035,y0+.02,y0+.95,zr-.035,zr+.035,DARK);}});
  }else{
   const Q=P.map(p=>{const dx=cx-p[0],dz=cz-p[1],d=Math.hypot(dx,dz),t=d>.05?Math.min(.42,.85/d):0;return [p[0]+dx*t,p[1]+dz*t];});
   for(let i=0;i<n;i++){const p=P[i],q=P[(i+1)%n],pi=Q[i],qi=Q[(i+1)%n];
    quad(B,ff,[p[0],y0+.02,p[1]],[pi[0],y0+.02,pi[1]],[qi[0],y0+.02,qi[1]],[q[0],y0+.02,q[1]],[0,1,0],fc);
    tri(B,ff,[cx,y0+.02,cz],[qi[0],y0+.02,qi[1]],[pi[0],y0+.02,pi[1]],[0,1,0],fc);
    if(!openCone){
     quad(B,'wood',[p[0],y1,p[1]],[q[0],y1,q[1]],[qi[0],y1,qi[1]],[pi[0],y1,pi[1]],[0,-1,0],CEIL);
     tri(B,'wood',[cx,y1,cz],[pi[0],y1,pi[1]],[qi[0],y1,qi[1]],[0,-1,0],CEIL);}}
   // Great Assembly Hall: the lacquered ring beam the twelve skylight columns' capitals carry (r 7.4, their tops at the
   // ceiling, y1), and inside it the lantern well's gilded mandala ceiling, 2 cm under the boards
   if(isAsm&&r.circle){
    const rIn=6.55,rOut=8.25,yb0=y1-.38,yb1=y1-.01,yg=y1-.02,NS=48;
    for(let i=0;i<NS;i++){const a0=i/NS*Math.PI*2,a1=(i+1)/NS*Math.PI*2,ca0=Math.cos(a0),sa0=Math.sin(a0),ca1=Math.cos(a1),sa1=Math.sin(a1);
     const pt=(rr,yy,c,s)=>[cx+c*rr,yy,cz+s*rr];
     quad(B,'wood',pt(rOut,yb0,ca0,sa0),pt(rOut,yb0,ca1,sa1),pt(rIn,yb0,ca1,sa1),pt(rIn,yb0,ca0,sa0),[0,-1,0],LAC);
     quad(B,'wood',pt(rIn,yb0,ca0,sa0),pt(rIn,yb0,ca1,sa1),pt(rIn,yb1,ca1,sa1),pt(rIn,yb1,ca0,sa0),[-(ca0+ca1)*.5,0,-(sa0+sa1)*.5],LAC);
     quad(B,'wood',pt(rOut,yb0,ca1,sa1),pt(rOut,yb0,ca0,sa0),pt(rOut,yb1,ca0,sa0),pt(rOut,yb1,ca1,sa1),[(ca0+ca1)*.5,0,(sa0+sa1)*.5],LAC);
     tri(B,'wood',[cx,yg,cz],pt(rIn,yg,ca0,sa0),pt(rIn,yg,ca1,sa1),[0,-1,0],(i%2)?OCHRE:BLUE);}
   }
  }
  // the walls' inner faces (inset by WALL_IN = 4.5 cm so back-to-back partitions have 9 cm thickness and zero Z-fighting!)
  const W=windowsOf(r);
  for(let i=0;i<n;i++){const a=P[i],b=P[(i+1)%n],L=Math.hypot(b[0]-a[0],b[1]-a[1]);if(L<.01)continue;
   const aOrig=P0[i],bOrig=P0[(i+1)%n],LOrig=Math.hypot(bOrig[0]-aOrig[0],bOrig[1]-aOrig[1])||L;
   const uShift=(LOrig-L)*.5;
   const tx=(b[0]-a[0])/L,tz=(b[1]-a[1])/L,holes=[];
   let nx=-tz,nz=tx;if(((a[0]+b[0])/2-cx)*nx+((a[1]+b[1])/2-cz)*nz>0){nx=-nx;nz=-nz;}const N=[nx,0,nz];
   const dh=isAsm?4.1:Math.min(2.6,r.h-.3),at=(u,v,d)=>[a[0]+tx*u-nx*(d||0),v,a[1]+tz*u-nz*(d||0)];
   r.doors.forEach(d=>{const u=(d.x-a[0])*tx+(d.z-a[1])*tz,off=Math.abs(-(d.x-a[0])*tz+(d.z-a[1])*tx);
    const dhh=(isAsm&&d.out&&d.z<r.circle.z)?4.35:Math.min(2.6,r.h-.3);
    if(off<.78&&u>-.1&&u<L+.1)holes.push({u0:Math.max(0,u-d.w/2),u1:Math.min(L,u+d.w/2),v0:y0,v1:y0+dhh,door:true,rec:d,dh:dhh});});
   W.filter(w=>w.edge===i).forEach(w=>{const wu0=Math.max(.04,w.u0-uShift),wu1=Math.min(L-.04,w.u1-uShift);
    if(wu1-wu0>.12&&!holes.some(h=>h.door&&h.u0<wu1+.1&&h.u1>wu0-.1))holes.push({u0:wu0,u1:wu1,v0:w.v0,v1:w.v1,dd:w.dd+WALL_IN,round:w.round});});
   const cuts=[...new Set([0,L,Math.min(L,.85),Math.max(0,L-.85)].concat(...holes.map(h=>[h.u0,h.u1])))].filter(u=>u>=0&&u<=L).sort((p,q)=>p-q);
   for(let k=1;k<cuts.length;k++){const s0=cuts[k-1],s1=cuts[k];if(s1-s0<.01)continue;const m=(s0+s1)/2;
    const cov=holes.filter(h=>h.u0<m&&h.u1>m).sort((p,q)=>p.v0-q.v0);let v=y0;
    cov.forEach(h=>{if(h.v0>v)vSpan(B,'wall',at,s0,s1,v,h.v0,y0,yWall1,N,wc,friezeCol);v=Math.max(v,h.v1);});
    if(yWall1>v)vSpan(B,'wall',at,s0,s1,v,yWall1,y0,yWall1,N,wc,friezeCol);}
   holes.forEach(h=>{
    if(h.door){
     const dhh=h.dh||dh,xm=a[0]+tx*(h.u0+h.u1)/2,zm=a[1]+tz*(h.u0+h.u1)/2;
     const dkey=Math.round((h.rec?h.rec.x:xm)*5)+':'+Math.round(y0*5)+':'+Math.round((h.rec?h.rec.z:zm)*5);
     if(!DOOR_SEEN.has(dkey)){
      DOOR_SEEN.add(dkey);
      const pTh=(h.rec&&!h.rec.out&&!h.rec.gap)?WALL_IN*2:0,jPad=.065+pTh*.5,cOff=pTh*.5;
      for(const e of [h.u0,h.u1]){const x=a[0]+tx*e-nx*cOff,z=a[1]+tz*e-nz*cOff;box(B,'wood',x-jPad,x+jPad,y0+.025,y0+dhh,z-jPad,z+jPad,DARK,false);}
      const hw=(h.u1-h.u0)/2+.09,xc=xm-nx*cOff,zc=zm-nz*cOff;
      box(B,'wood',Math.min(xc-tx*hw,xc+tx*hw)-Math.abs(nx)*jPad,Math.max(xc-tx*hw,xc+tx*hw)+Math.abs(nx)*jPad,y0+dhh,y0+dhh+.16,Math.min(zc-tz*hw,zc+tz*hw)-Math.abs(nz)*jPad,Math.max(zc-tz*hw,zc+tz*hw)+Math.abs(nz)*jPad,DARK,true);
      if(pTh>0)quad(B,ff,at(h.u0,y0+.02,0),at(h.u1,y0+.02,0),at(h.u1,y0+.02,pTh),at(h.u0,y0+.02,pTh),[0,1,0],fc);
     }
     if(h.rec&&h.rec.gap&&!h.rec.shared){const gp=h.rec.gap+WALL_IN*2;
      quad(B,'wall',at(h.u0,y0,0),at(h.u0,y0,gp),at(h.u0,y0+dhh,gp),at(h.u0,y0+dhh,0),[tx,0,tz],wc);
      quad(B,'wall',at(h.u1,y0,gp),at(h.u1,y0,0),at(h.u1,y0+dhh,0),at(h.u1,y0+dhh,gp),[-tx,0,-tz],wc);
      quad(B,'wood',at(h.u0,y0+dhh,gp),at(h.u1,y0+dhh,gp),at(h.u1,y0+dhh,0),at(h.u0,y0+dhh,0),[0,-1,0],DARK);
      quad(B,ff,at(h.u0,y0+.02,0),at(h.u1,y0+.02,0),at(h.u1,y0+.02,gp),at(h.u0,y0+.02,gp),[0,1,0],fc);}
     return;}
    // Window reveal collar: parabolic arch (2), circular spandrel + barrel (1), or rectangular timber casement (0)!
    const d=h.dd,u0=h.u0,u1=h.u1,v0=h.v0,v1=h.v1,um=(u0+u1)/2,vm=(v0+v1)/2;
    if(h.round===2){
     const hwU=(u1-u0)/2,vSpring=v0+.85,rise=Math.max(.2,v1-vSpring),NP=10,dRev=Math.max(.12,d-.20);
     const archV=s=>vSpring+rise*(1-Math.pow(Math.min(1,Math.abs(s)),1.8));
     quad(B,'wall',at(u0,v0,0),at(u0,v0,dRev),at(u0,vSpring,dRev),at(u0,vSpring,0),[tx,0,tz],wc);
     quad(B,'wall',at(u1,v0,dRev),at(u1,v0,0),at(u1,vSpring,0),at(u1,vSpring,dRev),[-tx,0,-tz],wc);
     quad(B,'wood',at(u0,v0,0),at(u1,v0,0),at(u1,v0,dRev),at(u0,v0,dRev),[0,1,0],BOARD);
     for(let k=0;k<NP;k++){
      const s0=-1+2*k/NP,s1=-1+2*(k+1)/NP,xa=um+s0*hwU,xb=um+s1*hwU,ya=archV(s0),yb=archV(s1);
      if(v1>Math.min(ya,yb)+.004)quad(B,'wall',at(xa,ya,0),at(xb,yb,0),at(xb,v1,0),at(xa,v1,0),N,wc);
      quad(B,'wall',at(xa,ya,dRev),at(xb,yb,dRev),at(xb,yb,0),at(xa,ya,0),[0,-1,0],wc);
     }
     return;}
    if(h.round){
     const hwU=(u1-u0)/2,hhV=(v1-v0)/2,rW=Math.min(hwU,hhV),NW=14;
     for(let k=0;k<NW;k++){
      const a0=k/NW*Math.PI*2,a1=(k+1)/NW*Math.PI*2,c0=Math.cos(a0),s0=Math.sin(a0),c1=Math.cos(a1),s1=Math.sin(a1);
      const sx0=Math.abs(c0)>=Math.abs(s0)?Math.sign(c0)*hwU:c0/Math.abs(s0)*hwU;
      const sy0=Math.abs(s0)>=Math.abs(c0)?Math.sign(s0)*hhV:s0/Math.abs(c0)*hhV;
      const sx1=Math.abs(c1)>=Math.abs(s1)?Math.sign(c1)*hwU:c1/Math.abs(s1)*hwU;
      const sy1=Math.abs(s1)>=Math.abs(c1)?Math.sign(s1)*hhV:s1/Math.abs(c1)*hhV;
      // Circular interior spandrel flush on the room's inner wall plane
      quad(B,'wall',at(um+c0*rW,vm+s0*rW,0),at(um+c1*rW,vm+s1*rW,0),at(um+sx1,vm+sy1,0),at(um+sx0,vm+sy0,0),N,wc);
      // Cylindrical interior reveal barrel out to exterior round frame
      const nIn=[-tx*(c0+c1)*.5,-(s0+s1)*.5,-tz*(c0+c1)*.5],nl=Math.hypot(nIn[0],nIn[1],nIn[2])||1;
      quad(B,'wall',at(um+c0*rW,vm+s0*rW,0),at(um+c0*rW,vm+s0*rW,d),at(um+c1*rW,vm+s1*rW,d),at(um+c1*rW,vm+s1*rW,0),[nIn[0]/nl,nIn[1]/nl,nIn[2]/nl],wc);
      // Carved lacquered interior ring trim
      quad(B,'wood',at(um+c1*rW*1.08,vm+s1*rW*1.08,-.018),at(um+c0*rW*1.08,vm+s0*rW*1.08,-.018),at(um+c0*rW*.98,vm+s0*rW*.98,-.018),at(um+c1*rW*.98,vm+s1*rW*.98,-.018),N,DARK);
     }
     return;}
    quad(B,'wall',at(u0,v0,0),at(u0,v0,d),at(u0,v1,d),at(u0,v1,0),[tx,0,tz],wc);quad(B,'wall',at(u1,v0,d),at(u1,v0,0),at(u1,v1,0),at(u1,v1,d),[-tx,0,-tz],wc);
    quad(B,'wood',at(u0,v0,0),at(u1,v0,0),at(u1,v0,d),at(u0,v0,d),[0,1,0],BOARD);quad(B,'wall',at(u0,v1,d),at(u1,v1,d),at(u1,v1,0),at(u0,v1,0),[0,-1,0],wc);
    const lt=Math.max(.08,d-.12),bar=(p0,p1,q0,q1)=>{const A=at(p0,q0,lt),C2=at(p1,q1,lt);
     box(B,'wood',Math.min(A[0],C2[0])-.028,Math.max(A[0],C2[0])+.028,Math.min(A[1],C2[1]),Math.max(A[1],C2[1]),Math.min(A[2],C2[2])-.028,Math.max(A[2],C2[2])+.028,DARK);};
    bar(um-.022,um+.022,v0,v1);bar(u0,u1,vm-.022,vm+.022);
    for(const e of [u0,u1])bar(e-.035,e+.035,v0,v1);bar(u0,u1,v0,v0+.055);bar(u0,u1,v1-.055,v1);});}
  const SH=[.43,.6,0,.67],BR=[.33,.69,.67,1],BRs=[.42,.61,.67,1];
  /* the ward's houses: a plain timber post on a stone pad, a bracket under the beam (FURNISH-PLAN.md) */
  const plainCol=r.id.indexOf('ward.')===0;
  if(plainCol)(r.columns||[]).forEach(c=>{const x=c[0],z=c[1];box(B,'ashlar',x-.3,x+.3,y0+.025,y0+.2,z-.3,z+.3,FLAG,false);
   box(B,'wood',x-.15,x+.15,y0+.2,y1-.36,z-.15,z+.15,DARK);box(B,'wood',x-.5,x+.5,y1-.36,y1-.02,z-.17,z+.17,DARK);});
  else (r.columns||[]).forEach(c=>{const x=c[0],z=c[1];box(B,'ashlar',x-.42,x+.42,y0+.025,y0+.3,z-.42,z+.42,FLAG,false);
   obox(B,'colpaint',x,y0+.3,z,0,-.26,.26,0,y1-.55-y0-.3,-.26,.26,PAINT,{'+z':SH,'-z':SH,'+x':SH,'-x':SH});
   obox(B,'colpaint',x,y1-.55,z,0,-.55,.55,0,.54,-.3,.3,PAINT,{'+z':BR,'-z':BR,'+x':BRs,'-x':BRs});});
  if(r.subject==='cataclysm'){let best=null;for(let i=0;i<n;i++){const a=P[i],b=P[(i+1)%n],L=Math.hypot(b[0]-a[0],b[1]-a[1]);
    if(Math.abs(a[1]-r.z0)<.1&&Math.abs(b[1]-r.z0)<.1)continue;const door=r.doors.some(d=>Math.abs((b[0]-a[0])*(d.z-a[1])-(b[1]-a[1])*(d.x-a[0]))/L<.8);if(!door&&(!best||L>best.L))best={a,b,L};}
   if(best){const {a,b,L}=best,tx=(b[0]-a[0])/L,tz=(b[1]-a[1])/L;let nx=-tz,nz=tx;if(((a[0]+b[0])/2-cx)*nx+((a[1]+b[1])/2-cz)*nz>0){nx=-nx;nz=-nz;}
    const H=Math.min((L-2)/3,r.h-1.5),W=3*H,u0=(L-W)/2,yb=y0+1,Q=(u,yy)=>[a[0]+tx*u+nx*.035,yy,a[1]+tz*u+nz*.035];
    const flip=tx*nz-tz*nx<0;quad(B,'mural',Q(u0,yb),Q(u0+W,yb),Q(u0+W,yb+H),Q(u0,yb+H),[nx,0,nz],PAINT,flip?[[1,0],[0,0],[0,1],[1,1]]:[[0,0],[1,0],[1,1],[0,1]]);}}
  // ---------------------------------------------------------------- The Room of Slow Water (sculpted 3D held droplets, spout, relic & concentric ripples)
  if(r.feature==='slowwater'){
   const xm=(r.x0+r.x1)/2,zm=(r.z0+r.z1)/2,bw=Math.min(3.5,(r.x1-r.x0)-2.8),bd=Math.min(3.5,(r.z1-r.z0)-2.8),wt=.30;
   const SLATE=cl(0x28363e),GOLD=cl(0xf0c45a),BRONZE=cl(0x8c6838);
   // Stepped dressed granite plinth & basin walls with Order-blue frieze and chamfered coping
   box(B,'ashlar',xm-bw/2-.14,xm+bw/2+.14,y0+.02,y0+.18,zm-bd/2-.14,zm+bd/2+.14,FLAG);
   for(const [a0,a1,b0,b1] of [[-bw/2,bw/2,-bd/2,-bd/2+wt],[-bw/2,bw/2,bd/2-wt,bd/2],[-bw/2,-bw/2+wt,-bd/2+wt,bd/2-wt],[bw/2-wt,bw/2,-bd/2+wt,bd/2-wt]]){
    box(B,'ashlar',xm+a0,xm+a1,y0+.18,y0+.58,zm+b0,zm+b1,FLAG);
    box(B,'wall',xm+a0-.02,xm+a1+.02,y0+.36,y0+.46,zm+b0-.02,zm+b1+.02,BLUE);
    box(B,'ashlar',xm+a0-.03,xm+a1+.03,y0+.58,y0+.64,zm+b0-.03,zm+b1+.03,WHITE);}
   // Submerged dark slate basin floor & gleaming bronze-and-gold containment relic seal at the center!
   quad(B,'paving',[xm-bw/2+wt,y0+.14,zm-bd/2+wt],[xm+bw/2-wt,y0+.14,zm-bd/2+wt],[xm+bw/2-wt,y0+.14,zm+bd/2-wt],[xm-bw/2+wt,y0+.14,zm+bd/2-wt],[0,1,0],SLATE);
   for(let i=0;i<16;i++){const a0=i/16*Math.PI*2,a1=(i+1)/16*Math.PI*2,R1=.42,R2=.26;
    quad(B,'bronze',[xm+Math.cos(a0)*R2,y0+.165,zm+Math.sin(a0)*R2],[xm+Math.cos(a1)*R2,y0+.165,zm+Math.sin(a1)*R2],[xm+Math.cos(a1)*R1,y0+.16,zm+Math.sin(a1)*R1],[xm+Math.cos(a0)*R1,y0+.16,zm+Math.sin(a0)*R1],[0,1,0],BRONZE);
    tri(B,'gilt',[xm,y0+.18,zm],[xm+Math.cos(a1)*R2,y0+.165,zm+Math.sin(a1)*R2],[xm+Math.cos(a0)*R2,y0+.165,zm+Math.sin(a0)*R2],[0,1,0],GOLD);}
   // Four sculpted round bronze butter-lamp bowls on the basin coping
   for(const sx of [-1,1])for(const sz of [-1,1]){const lx=xm+sx*(bw/2-.15),lz=zm+sz*(bd/2-.15);
    sweepTube(B,'bronze',[[lx,y0+.64,lz,.065],[lx,y0+.665,lz,.048],[lx,y0+.70,lz,.082],[lx,y0+.745,lz,.094]],16,BRONZE);
    sweepTube(B,'bronze',[[lx,y0+.74,lz,.094],[lx,y0+.755,lz,.098],[lx,y0+.76,lz,.082]],16,GOLD);}
   // Carved octagonal granite fountain stele & sculpted cast-bronze gooseneck lotus spout overhanging the basin center
   const pz=zm+bd/2+.06;
   const bez3=(P0,P1,P2,P3,t)=>{const u=1-t,u2=u*u,t2=t*t;return [
    u2*u*P0[0]+3*u2*t*P1[0]+3*u*t2*P2[0]+t2*t*P3[0],
    u2*u*P0[1]+3*u2*t*P1[1]+3*u*t2*P2[1]+t2*t*P3[1],
    u2*u*P0[2]+3*u2*t*P1[2]+3*u*t2*P2[2]+t2*t*P3[2]];};
   // Stepped plinth + chamfered 12-sided stone pillar + Order-blue collar + lotus capital
   box(B,'ashlar',xm-.28,xm+.28,y0+.02,y0+.26,pz-.24,pz+.26,FLAG);
   sweepTube(B,'ashlar',[[xm,y0+.26,pz,.24],[xm,y0+.68,pz,.215],[xm,y0+.74,pz,.195]],12,FLAG);
   sweepTube(B,'ashlar',[[xm,y0+.74,pz,.192],[xm,y0+2.64,pz,.182]],12,WHITE);
   sweepTube(B,'wall',[[xm,y0+2.64,pz,.192],[xm,y0+2.82,pz,.192]],12,BLUE);
   sweepTube(B,'ashlar',[[xm,y0+2.82,pz,.184],[xm,y0+3.16,pz,.180],[xm,y0+3.24,pz,.235],[xm,y0+3.34,pz,.255]],12,FLAG);
   // Cast-bronze makara / lotus wall rosette escutcheon where the gooseneck emerges from the stele (z = pz - 0.175)
   const zEsc=pz-.172,yEsc=y0+2.73;
   sweepTube(B,'bronze',[[xm,yEsc,zEsc+.02,.135],[xm,yEsc,zEsc-.015,.128],[xm,yEsc,zEsc-.038,.092],[xm,yEsc,zEsc-.058,.062]],20,GOLD);
   // Smooth 32-station x 20-segment swept tubular bronze gooseneck arch curving to vertical downward nozzle at (xm, y0 + 2.86, zm)
   const S0=[xm,yEsc,zEsc-.04],S1=[xm,y0+3.14,zEsc-.55],S2=[xm,y0+3.20,zm],S3=[xm,y0+2.86,zm];
   const spoutPts=[];
   for(let s=0;s<=30;s++){
    const t=s/30,P=bez3(S0,S1,S2,S3,t);
    const rad=.054-.018*t+.005*Math.sin(t*Math.PI);
    spoutPts.push([P[0],P[1],P[2],rad]);}
   sweepTube(B,'bronze',spoutPts,20,BRONZE);
   // Three decorative gilt-bronze collar moldings along the gooseneck arch
   for(const tc of [.18,.52,.84]){
    const Pa=bez3(S0,S1,S2,S3,tc-.016),Pm=bez3(S0,S1,S2,S3,tc),Pb=bez3(S0,S1,S2,S3,tc+.016);
    const rc=.054-.018*tc+.005*Math.sin(tc*Math.PI);
    sweepTube(B,'bronze',[[Pa[0],Pa[1],Pa[2],rc*1.02],[Pm[0],Pm[1],Pm[2],rc*1.32],[Pb[0],Pb[1],Pb[2],rc*1.02]],20,GOLD);}
   // Swept bronze S-scroll bracket strut bracing the arch back to the stone stele
   const B0=[xm,y0+2.18,zEsc-.02],B1=[xm,y0+2.36,zEsc-.46],B2=[xm,y0+2.88,zEsc-.62],B3=bez3(S0,S1,S2,S3,.44);
   const strutPts=[];
   for(let s=0;s<=18;s++){const t=s/18,P=bez3(B0,B1,B2,[B3[0],B3[1]-.035,B3[2]],t);strutPts.push([P[0],P[1],P[2],.028-.006*Math.sin(t*Math.PI)]);}
   sweepTube(B,'bronze',strutPts,14,BRONZE);
   // Sculpted flared gilt lotus-bell nozzle & inner bronze drip tip ending cleanly at y0 + 2.745
   sweepTube(B,'bronze',[
    [xm,y0+2.875,zm,.042],[xm,y0+2.855,zm,.078],[xm,y0+2.825,zm,.102],
    [xm,y0+2.795,zm,.086],[xm,y0+2.775,zm,.052]],24,GOLD);
   sweepTube(B,'bronze',[
    [xm,y0+2.785,zm,.046],[xm,y0+2.760,zm,.034],[xm,y0+2.742,zm,.028],[xm,y0+2.746,zm,.018]],20,BRONZE);
   // High-resolution 72x72 smooth-normal concentric ripple water surface in the basin (yw = y0 + 0.46)
   // Encodes radial basin offset (x - xm, z - zm) in UV with +100 offset flag so held_water.gdshader refines ripples per pixel!
   const yw=y0+.46,rxB=bw/2-wt,rzB=bd/2-wt,NG=72;
   const ripH=(x,z)=>{const r2=Math.hypot(x-xm,z-zm),env=Math.exp(-r2*1.45);return (.015*Math.cos(r2*17.5)+.0032*Math.cos(r2*35.0))*env;};
   const ripN=(x,z)=>{const dx=x-xm,dz=z-zm,r2=Math.hypot(dx,dz);if(r2<1e-4)return [0,1,0];
    const env=Math.exp(-r2*1.45),dhdr=env*(-.015*17.5*Math.sin(r2*17.5)-.0032*35.0*Math.sin(r2*35.0)-1.45*(.015*Math.cos(r2*17.5)+.0032*Math.cos(r2*35.0)));
    const dhx=dhdr*(dx/r2),dhz=dhdr*(dz/r2),l=Math.hypot(dhx,1,dhz);return [-dhx/l,1/l,-dhz/l];};
   const ripV=(i,j)=>{const x=xm-rxB+2*rxB*i/NG,z=zm-rzB+2*rzB*j/NG;return {p:[x,yw+ripH(x,z),z],n:ripN(x,z),uv:[100+(x-xm),100+(z-zm)]};};
   for(let i=0;i<NG;i++)for(let j=0;j<NG;j++){
    const v00=ripV(i,j),v10=ripV(i+1,j),v11=ripV(i+1,j+1),v01=ripV(i,j+1);
    quadS(B,'still',v00.p,v01.p,v11.p,v10.p,v00.n,v01.n,v11.n,v10.n,PAINT,[v00.uv,v01.uv,v11.uv,v10.uv]);}
   // Frozen splash crown + rebound central Worley jet at (xm, yw, zm)
   addDrop(B,xm,yw+.052,zm,.026,.048,.22,PAINT);
   for(let k=0;k<12;k++){const a=k/12*Math.PI*2,rc=.092,bx=xm+Math.cos(a)*rc,bz=zm+Math.sin(a)*rc;
    addDrop(B,xm+Math.cos(a)*(rc*.74),yw+.030,zm+Math.sin(a)*(rc*.74),.016,.035,.32,PAINT);
    addDrop(B,bx,yw+.078+.010*(k%2),bz,.014,.019,.48,PAINT);}
   // Pendant meniscus drop hanging cleanly from the bronze drip tip mouth (top at y0 + 2.742, tip at y0 + 2.634 — zero clipping!)
   addDrop(B,xm,y0+2.688,zm,.028,.054,1.15,PAINT);
   // 13 sculpted primary teardrops strictly below the pendant meniscus (yw + 0.14 .. y0 + 2.52) + satellite micro-beads
   const spanDrop=(y0+2.50)-(yw+.15);
   for(let k=0;k<13;k++){
    const u=(k+.45)/13,tSlow=Math.pow(u,1.26); // nonlinear deceleration approaching the relic
    const yy=yw+.15+tSlow*spanDrop,rad=.030+.016*((k*5)%4)/3;
    const ox=Math.sin(k*2.3)*.012,oz=Math.cos(k*1.9)*.012;
    addDrop(B,xm+ox,yy,zm+oz,rad,rad*1.46,1.05,PAINT);
    if(k%2===0&&k<12){const aS=k*1.85,rS=.052+.032*((k*3)%3)/2;
     addDrop(B,xm+Math.cos(aS)*rS,yy+.058,zm+Math.sin(aS)*rS,.013+.004*(k%3),.017+.005*(k%3),.35,PAINT);}
    if(k%3===1){const aS2=k*2.9+1.1,rS2=.070+.026*(k%2);
     addDrop(B,xm+Math.cos(aS2)*rS2,yy-.042,zm+Math.sin(aS2)*rS2,.011,.014,.25,PAINT);}
   }
  }
  // Physical stair flight: runs ALL THE WAY to y0 + F.rise (the upper room's floor!) on a sloped stringer slab (no ceiling collision!)
  if(r.flight){const F=r.flight,dx=(F.b[0]-F.a[0])/F.n,dz=(F.b[1]-F.a[1])/F.n,hw=F.w/2,alongZ=Math.abs(dz)>Math.abs(dx),sh=F.rise/F.n;
   for(let k=0;k<F.n;k++){const yTop=y0+(k+1)*sh,yBot=Math.max(y0,yTop-sh-.22),x=F.a[0]+dx*k,z=F.a[1]+dz*k;
    const x0s=alongZ?x-hw:Math.min(x,x+dx),x1s=alongZ?x+hw:Math.max(x,x+dx);
    const z0s=alongZ?Math.min(z,z+dz):z-hw,z1s=alongZ?Math.max(z,z+dz):z+hw;
    box(B,'paving',x0s,x1s,yBot,yTop,z0s,z1s,FLAG);
    quad(B,'wood',[x0s,yBot,z0s],[x1s,yBot,z0s],[x1s,yBot,z1s],[x0s,yBot,z1s],[0,-1,0],DARK);}}
  CUR_BOX=null;}
 // ---------------------------------------------------------------- a floor: its rooms' shells and their pieces
 // the rugs and the bookcases are drawn here, from their records, in the library's pictures: a rug the whole rug (its
 // border to its edge, the second colours turned a quarter), a bookcase its carcass and the book spines behind its front
 // (four shelves to a tile, laid to the case's own shelf pitch); the rest of the pieces go through the catalog's batch
 const RUGS={xanadu_common_rug:1,xanadu_court_carpet:1},CASES={xanadu_common_bookcase:1,xanadu_court_bookcase:1};
 function ownPiece(B,p){const D=LSIX.adapter.dims(p.key,p.v),w=D.w,d=D.d,h=D.h;
  if(RUGS[p.key]){const q=p.v%2?[[0,1],[0,0],[1,0],[1,1]]:[[0,0],[1,0],[1,1],[0,1]];obox(B,'rug',p.x,p.y,p.z,p.ry,-w/2,w/2,.02,.04,-d/2,d/2,PAINT,{top:q});return;}   // over the floor (drawn 2 cm up)
  const n=Math.max(2,Math.round((h-.2)/.42)),gap=(h-.14)/n,tw=4*gap;
  obox(B,'wood',p.x,p.y,p.z,p.ry,-w/2,w/2,0,h,-d/2,-d/2+.03,CASE);
  for(const s of [-1,1])obox(B,'wood',p.x,p.y,p.z,p.ry,s*w/2-.03,s*w/2+.03,0,h,-d/2,d/2,CASE);
  obox(B,'wood',p.x,p.y,p.z,p.ry,-w/2,w/2,h-.08,h,-d/2,d/2,CASE);obox(B,'wood',p.x,p.y,p.z,p.ry,-w/2+.03,w/2-.03,0,.06,-d/2,d/2,CASE);
  obox(B,'books',p.x,p.y,p.z,p.ry,-w/2+.03,w/2-.03,.06,h-.08,-d/2,d/2-.05,PAINT,{'+z':[0,(w-.06)/tw,0,(h-.14)/tw]});}
 let shellsOnly=false;
 function build(key){const [uid,ys]=key.split('@'),y=+ys,t0=performance.now(),open=key===OPEN;
  DOOR_SEEN=new Set();
  const rooms=RM.list.filter(r=>drawn(r)&&(open?r.outdoor:!r.outdoor&&UNIT_OF[r.building]===uid&&Math.abs(r.y-y)<.05));
  const grp=new THREE.Group();grp.name='interiors:'+key;grp.userData.interiors=true;
  const B={};if(!open)rooms.forEach(r=>{LSIX.columns(r);roomShell(B,r);});
  let pieces=0;
  if(LSIX.on){const bt=shellsOnly?null:KratorFurniture.batch({indexed:true});
   rooms.forEach(r=>{const R=LSIX.record(r.id),yLift=r.outdoor?.10:.02;if(!R)return;R.pieces.forEach(p=>{pieces++;if(RUGS[p.key]||CASES[p.key]){if(!open)ownPiece(B,p);return;}
    if(bt)bt.place(p.key,p.x,p.y+yLift,p.z,p.ry,{variant:p.v,seed:p.seed,wealth:r.wealth,building:r.building,room:r.id,setting:r.outdoor?'outdoor':'indoor'});});});
   const fg=bt?bt.flush(grp):null;if(fg)fg.traverse(o=>{if(o.isMesh){o.userData.interiors=true;o.userData.inspectLabel=o.userData.inspectLabel||'The rooms\' furniture (kits/catalog)';
    if(!open&&o.material){const wrapM=mm=>{let im=FURN_MAT.get(mm);if(!im){im=indoorMat(mm.clone(),'furn-'+FURN_MAT.size);FURN_MAT.set(mm,im);}return im;};
     o.material=Array.isArray(o.material)?o.material.map(wrapM):wrapM(o.material);}}});}
  for(const f in B){const S=B[f],g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(S.p,3));
   g.setAttribute('normal',new THREE.Float32BufferAttribute(S.n,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(S.u,2));
   g.setAttribute('color',new THREE.Float32BufferAttribute(S.c,3));g.computeBoundingSphere();
   const m=new THREE.Mesh(g,mat(f));m.name='interiors:'+f;m.userData.inspectLabel='The rooms\' walls, floors and ceilings ('+key+')';m.userData.interiors=true;grp.add(m);}
  let tris=0;grp.traverse(o=>{if(o.isMesh&&o.geometry){const g=o.geometry;tris+=(g.index?g.index.count:g.attributes.position.count)/3;}});
  grp.visible=false;scene.add(grp);
  return G[key]={grp,rooms:rooms.length,pieces,tris:tris|0,ms:Math.round(performance.now()-t0)};}
 function drop(key){const E=G[key];if(!E)return;scene.remove(E.grp);E.grp.traverse(o=>{if(o.geometry)o.geometry.dispose();});delete G[key];}
 function buildShellsForExport(){Object.keys(G).forEach(drop);ORDER.length=0;shellsOnly=true;
  const all=[];UNITS.forEach(u=>u.levels.forEach(l=>all.push(u.id+'@'+l.y)));
  want=new Set(all);all.forEach(k=>{build(k);G[k].grp.visible=true;ORDER.push(k);});
  return {floors:all.length};}
 // ---------------------------------------------------------------- what is wanted: the cutaway's floor, the floor the eye stands on
 let want=new Set(),cutKeys=[];
 function show(keys){keys=keys.concat([OPEN]);want=new Set(keys);keys.forEach(k=>{if(!G[k])build(k);const i=ORDER.indexOf(k);if(i>=0)ORDER.splice(i,1);ORDER.push(k);});
  for(const k in G)G[k].grp.visible=want.has(k);
  while(ORDER.length>KEEP){const k=ORDER.find(q=>!want.has(q));if(!k)break;ORDER.splice(ORDER.indexOf(k),1);drop(k);}}
 // the cutaway at storey i of unit u: the floors whose rooms reach the cut (a two-storey hall shows on both its storeys)
 function cut(u,i){if(i==null||!u){cutKeys=[];show(eyeKeys());return;}const L=u.levels[i],yc=L.y+.1;
  const ys=new Set(RM.list.filter(r=>drawn(r)&&!r.outdoor&&UNIT_OF[r.building]===u.id&&r.y<=yc&&r.y+r.h>yc).map(r=>Math.round(r.y*100)/100));
  cutKeys=[...ys].map(y=>u.id+'@'+y);show(cutKeys.concat(eyeKeys()));}
 let eyeRoom=null;
 function eyeKeys(){return eyeRoom?[UNIT_OF[eyeRoom.building]+'@'+(Math.round(eyeRoom.y*100)/100)]:[];}
 TICKS.push(()=>{if(shellsOnly)return;const c=camera.position,r=RM.at(c.x,c.y,c.z),rr=r&&drawn(r)&&!r.outdoor?r:null;
  if(rr!==eyeRoom){eyeRoom=rr;show(cutKeys.concat(eyeKeys()));}});
 window._interiors={get floors(){const o={};for(const k in G)o[k]={rooms:G[k].rooms,pieces:G[k].pieces,tris:G[k].tris,ms:G[k].ms,shown:G[k].grp.visible};return o;},
  units:UNITS.map(u=>({id:u.id,levels:u.levels.map(l=>l.y)})),windows:id=>windowsOf(RM.byId[id]||{}).length,bake:()=>({state:LSIX.bakeState,fromBake:LSIX.fromBake,computed:LSIX.computed,ms:Math.round(LSIX.ms)}),
  show,cut,buildShellsForExport,build:k=>{const E=G[k]||build(k);return{rooms:E.rooms,pieces:E.pieces,tris:E.tris,ms:E.ms};}};
 show([]);
 // a person at (x, y, z) (y: the floor they stand on) is in a room whose floor is drawn now (the cutaway's or the eye's):
 // 68 shows the walkers and the people at indoor places there (taken at the waist: a floor's y is also the top of the
 // room under it)
 function drawnAt(x,y,z){const r=RM.at(x,y+.8,z);if(!r||!drawn(r)||r.outdoor)return false;const E=G[UNIT_OF[r.building]+'@'+(Math.round(r.y*100)/100)];return !!(E&&E.grp.visible);}
 return {UNITS,UNIT_OF,drawn,cut,show,buildShellsForExport,G,windowsOf,PANE,INDOOR_UNI,drawnAt};})();
_mark('interiors');
