// ================================================================= LONGSONG — the architecture kit (ARCH)
// [draw] The Order's monastery architecture: Tibetan massing (battered whitewashed walls on a dressed granite plinth,
// black trapezoid windows under corbelled lintels, the maroon twig band under the parapet, flat roofs, the red upper
// palace, gilded hip roofs with horns) in the chapterhouses' neo-African vocabulary (ROOMS.md section 1, 2026-10-19:
// brick drums under terracotta cones with lanterns, round relief-ringed windows, the carved glyph panels, curved brick
// arcades with parabolic heads, the parabolic gate between pylons, the blue-and-white mosaic string course, the
// Archive's wavy roofs and louvre tower, the School's undulating walls and conoid roof, electric lamps). STONE AND LIME ONLY (the owner, 2026-10-19): no
// banco, no rammed earth, no toron; where the chapterhouses are Sahelian earth, Longsong is granite and lime render.
//
// Real cut-through openings: every exterior window (rectangular Tibetan trapezoid or round relief-ringed) and every
// walkable exterior doorway cuts an actual aperture through its battered masonry/brick shell, frames the reveal inward,
// and glazes windows with real transparent glass (MATS.glass) rather than opaque dark/yellow void quads.
const ARCH=(function(){
 const SCALE={wall:3,ashlar:2,slate:1.6,gilt:1.2,twig:1,wood:1.5,paving:3,dark:2,cloth:1,glow:1,bronze:1.5,glass:2,
  brick:2,terra:1.6,glyph:4.4,redwash:3,mani:2,drystone:2.5,slat:1.2,'v-lead':1.1};
 const A={};const acc=k=>A[k]||(A[k]={p:[],n:[],u:[],c:[]});
 const CC={};const col=h=>{if(typeof h!=='number')return h;return CC[h]||(CC[h]=new THREE.Color(h).convertSRGBToLinear());};
 const WHITE=col(0xf2efe6);
 // world-unit UVs: a horizontal face takes x,z; a vertical one runs along its own horizontal and y
 function tri(k,a,b,c,C,n){const S=acc(k),s=SCALE[k]||2;
  let nx,ny,nz;if(n){nx=n[0];ny=n[1];nz=n[2];}else{const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
   nx=uy*vz-uz*vy;ny=uz*vx-ux*vz;nz=ux*vy-uy*vx;const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;}
  for(const p of [a,b,c]){S.p.push(p[0],p[1],p[2]);S.n.push(nx,ny,nz);
   if(Math.abs(ny)>.7)S.u.push(p[0]/s,p[2]/s);else S.u.push((p[0]*-nz+p[2]*nx)/s,p[1]/s);
   S.c.push(C.r,C.g,C.b);}}
 function quad(k,a,b,c,d,C){C=col(C==null?WHITE:C);tri(k,a,b,c,C);tri(k,a,c,d,C);}
 function quadUV(k,a,b,c,d,ua,ub,uc,ud,C){C=col(C==null?WHITE:C);const S=acc(k);
  const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  let nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;
  for(const [p,u] of [[a,ua],[b,ub],[c,uc],[a,ua],[c,uc],[d,ud]]){S.p.push(p[0],p[1],p[2]);S.n.push(nx,ny,nz);S.u.push(u[0],u[1]);S.c.push(C.r,C.g,C.b);}}
 function bandRing(k,x,y,z,R,h,o){o=o||{};const n=(o.seg==null?36:o.seg),asp=(o.asp==null?1.75:o.asp),v0=o.v0==null?0:o.v0,v1=o.v1==null?1:o.v1,
  rep=Math.max(1,Math.round(2*Math.PI*R/(h*asp/(v1-v0)))),C=o.col==null?0xffffff:o.col;
  for(let i=0;i<n;i++){const a=i/n*Math.PI*2,b=(i+1)/n*Math.PI*2,P=(t,yy)=>[x+Math.cos(t)*R,yy,z+Math.sin(t)*R],u0=rep*i/n,u1=rep*(i+1)/n;
   quadUV(k,P(b,y),P(a,y),P(a,y+h),P(b,y+h),[u1,v0],[u0,v0],[u0,v1],[u1,v1],C);}}
 function bandBox(k,x,y,z,w,h,d,o){o=o||{};const asp=(o.asp==null?1.75:o.asp),v0=o.v0==null?0:o.v0,v1=o.v1==null?1:o.v1,C=o.col==null?0xffffff:o.col,hw=w/2,hd=d/2;
  const face2=(ax,az,bx,bz)=>{const L=Math.hypot(bx-ax,bz-az),r=Math.max(1,Math.round(L/(h*asp/(v1-v0))));
   quadUV(k,[ax,y,az],[bx,y,bz],[bx,y+h,bz],[ax,y+h,az],[0,v0],[r,v0],[r,v1],[0,v1],C);};
  face2(x+hw,z-hd,x-hw,z-hd);face2(x-hw,z+hd,x+hw,z+hd);face2(x+hw,z+hd,x+hw,z-hd);face2(x-hw,z-hd,x-hw,z+hd);}
 function bandLine(k,ax,az,bx,bz,y,h,o){o=o||{};const asp=(o.asp==null?1.75:o.asp),v0=o.v0==null?0:o.v0,v1=o.v1==null?1:o.v1,C=o.col==null?0xffffff:o.col;
  const L=Math.hypot(bx-ax,bz-az),r=Math.max(1,Math.round(L/(h*asp/(v1-v0))));const y1=o.y1==null?y:o.y1;
  quadUV(k,[ax,y,az],[bx,y1,bz],[bx,y1+h,bz],[ax,y+h,az],[0,v0],[r,v0],[r,v1],[0,v1],C);}
 const rot=(ox,oz,ry)=>{const c=Math.cos(ry),s=Math.sin(ry);return (x,y,z)=>[ox+x*c+z*s,y,oz-x*s+z*c];};
 function face(k,p,q,r,s,out,C){const ux=q[0]-p[0],uy=q[1]-p[1],uz=q[2]-p[2],vx=r[0]-p[0],vy=r[1]-p[1],vz=r[2]-p[2];
  const d=(uy*vz-uz*vy)*out[0]+(uz*vx-ux*vz)*out[1]+(ux*vy-uy*vx)*out[2];if(d<0)quad(k,p,s,r,q,C);else quad(k,p,q,r,s,C);}
 // Subdivided battered planar face from bottom segment (bA->bB at y0) to top segment (tA->tB at y0+H), minus rectangular holes [{u0,u1,v0,v1}]
 // where u runs 0..L as PLUMB WORLD METRES from bottom-left (clamped to battered top span), so cutouts stay strictly vertical on battered facades!
 function perforatedFace(k,bA,bB,tA,tB,y0,H,holes,outN,C){
  const dx0=bB[0]-bA[0],dz0=bB[2]-bA[2],L=Math.hypot(dx0,dz0);if(L<.01||H<.01)return;
  const tx=dx0/L,tz=dz0/L,Ltop=Math.hypot(tB[0]-tA[0],tB[2]-tA[2]);
  const bMx=(bA[0]+bB[0])*.5,bMz=(bA[2]+bB[2])*.5,tMx=(tA[0]+tB[0])*.5,tMz=(tA[2]+tB[2])*.5;
  const pt=(u,v)=>{const sv=Math.max(0,Math.min(1,(v-y0)/H));
   const halfLv=Math.max(.02,(L+(Ltop-L)*sv)*.5);
   const du=Math.max(-halfLv,Math.min(halfLv,u-L*.5));
   return [bMx+(tMx-bMx)*sv+tx*du,v,bMz+(tMz-bMz)*sv+tz*du];};
  const raw=[0,L];
  for(let s=14;s<L-.5;s+=14)raw.push(s);
  if(holes&&holes.length)holes.forEach(h=>{if(h.u1>0.01&&h.u0<L-0.01){raw.push(Math.max(0,h.u0),Math.min(L,h.u1));}});
  const cuts=[...new Set(raw.map(v=>Math.round(v*1000)/1000))].sort((a,b)=>a-b);
  for(let i=1;i<cuts.length;i++){
   const s0=cuts[i-1],s1=cuts[i];if(s1-s0<.008)continue;
   const m=(s0+s1)/2;
   const cov=(holes||[]).filter(h=>h.u0<m&&h.u1>m).sort((a,b)=>a.v0-b.v0);
   let v=y0;
   for(const h of cov){
    const hv0=Math.max(y0,Math.min(y0+H,h.v0)),hv1=Math.max(y0,Math.min(y0+H,h.v1));
    if(hv0>v+.008)face(k,pt(s0,v),pt(s1,v),pt(s1,hv0),pt(s0,hv0),outN,C);
    v=Math.max(v,hv1);
   }
   if(y0+H>v+.008)face(k,pt(s0,v),pt(s1,v),pt(s1,y0+H),pt(s0,y0+H),outN,C);
  }
 }
 function box(k,x,y,z,w,h,d,o){o=o||{};const C=col(o.col==null?WHITE:o.col),bt=(o.batter==null?0:o.batter),
  btx=(o.batterX==null?bt:o.batterX),btz=(o.batterZ==null?bt:o.batterZ),ry=(o.ry==null?0:o.ry),R=rot(x,z,ry),
  hw=w/2,hd=d/2,tw=Math.max(.05,hw-btx),td=Math.max(.05,hd-btz);
  const b0=R(-hw,y,-hd),b1=R(hw,y,-hd),b2=R(hw,y,hd),b3=R(-hw,y,hd),t0=R(-tw,y+h,-td),t1=R(tw,y+h,-td),t2=R(tw,y+h,td),t3=R(-tw,y+h,td);
  const sides=o.sides||'nesw',holes=o.faceHoles||null;
  const cs=Math.cos(ry),sn=Math.sin(ry),N=(nx,nz)=>[nx*cs+nz*sn,0,-nx*sn+nz*cs];
  if(sides.indexOf('n')>=0){if(holes&&holes.n&&holes.n.length||w>18)perforatedFace(k,b1,b0,t1,t0,y,h,holes&&holes.n,N(0,-1),C);else quad(k,b1,b0,t0,t1,C);}
  if(sides.indexOf('e')>=0){if(holes&&holes.e&&holes.e.length||d>18)perforatedFace(k,b2,b1,t2,t1,y,h,holes&&holes.e,N(1,0),C);else quad(k,b2,b1,t1,t2,C);}
  if(sides.indexOf('s')>=0){if(holes&&holes.s&&holes.s.length||w>18)perforatedFace(k,b3,b2,t3,t2,y,h,holes&&holes.s,N(0,1),C);else quad(k,b3,b2,t2,t3,C);}
  if(sides.indexOf('w')>=0){if(holes&&holes.w&&holes.w.length||d>18)perforatedFace(k,b0,b3,t0,t3,y,h,holes&&holes.w,N(-1,0),C);else quad(k,b0,b3,t3,t0,C);}
  if(o.top!==false)quad(k,t0,t3,t2,t1,o.topCol!=null?o.topCol:C);
  if(o.bottom!==false&&!o.inside)quad(k,b0,b1,b2,b3,o.botCol!=null?o.botCol:C);}
 function cyl(k,x,y,z,r0,r1,h,o){o=o||{};const C=col(o.col==null?WHITE:o.col),n=(o.seg==null?16:o.seg),a0=(o.a0==null?0:o.a0),a1=o.a1==null?Math.PI*2:o.a1,full=o.a1==null;
  const P=(a,r,yy)=>[x+Math.cos(a)*r,yy,z+Math.sin(a)*r],holes=o.holes||null;
  const isConeTile=k==='terra'&&Math.abs(r0-r1)>.3&&!holes&&!o.inside;
  const coneSlope=Math.hypot(r0-r1,h),coneRepU=Math.max(2,Math.round(2*Math.PI*Math.max(r0,r1)*.62/1.6)),coneRepV=Math.max(1,coneSlope/1.6);
  for(let i=0;i<n;i++){const a=a0+(a1-a0)*i/n,b=a0+(a1-a0)*(i+1)/n,am=(a+b)/2;
   const nx=Math.cos(am)*(o.inside?-1:1),nz=Math.sin(am)*(o.inside?-1:1);
   if(holes&&holes.length){
    // Map angular sector [a, b] against angular/vertical holes [{a, hw/da, v0, v1}]
    /* in perforatedFace's units: plumb metres along the segment's bottom chord (2026-12-07: the mean radius's arc left a
       3 cm sliver of wall standing, floor to top, in a door whose middle fell on a segment's corner: the Assembly's) */
    const segArc=Math.max(.01,2*r0*Math.sin((b-a)/2)),sh=[];
    for(const h0 of holes){
     let dA=((h0.a-am)%(Math.PI*2)+Math.PI*3)%(Math.PI*2)-Math.PI;
     const ha=h0.da!=null?h0.da:h0.hw/Math.max(1,(r0+r1)*.5);
     if(Math.abs(dA)<(b-a)/2+ha){
      const sA=o.inside?dA:-dA;
      const u0=Math.max(0,((sA-ha)/(b-a)+.5)*segArc),u1=Math.min(segArc,((sA+ha)/(b-a)+.5)*segArc);
      if(u1-u0>.01)sh.push({u0,u1,v0:h0.v0,v1:h0.v1});
     }
    }
    if(sh.length){
     if(o.inside)perforatedFace(k,P(a,r0,y),P(b,r0,y),P(a,r1,y+h),P(b,r1,y+h),y,h,sh,[nx,0,nz],C);
     else perforatedFace(k,P(b,r0,y),P(a,r0,y),P(b,r1,y+h),P(a,r1,y+h),y,h,sh,[nx,0,nz],C);
    }else{
     if(o.inside)quad(k,P(a,r0,y),P(b,r0,y),P(b,r1,y+h),P(a,r1,y+h),C);else quad(k,P(b,r0,y),P(a,r0,y),P(a,r1,y+h),P(b,r1,y+h),C);
    }
   }else if(isConeTile){
    const uA=coneRepU*i/n,uB=coneRepU*(i+1)/n;
    quadUV(k,P(b,r0,y),P(a,r0,y),P(a,r1,y+h),P(b,r1,y+h),[uB,0],[uA,0],[uA,coneRepV],[uB,coneRepV],C);
   }else{
    if(o.inside)quad(k,P(a,r0,y),P(b,r0,y),P(b,r1,y+h),P(a,r1,y+h),C);else quad(k,P(b,r0,y),P(a,r0,y),P(a,r1,y+h),P(b,r1,y+h),C);
   }
   if(o.top!==false&&r1>0&&full)tri(k,[x,y+h,z],P(b,r1,y+h),P(a,r1,y+h),o.topCol!=null?col(o.topCol):C);
   if(o.bottom!==false&&r0>0&&full&&!o.inside)tri(k,[x,y,z],P(a,r0,y),P(b,r0,y),o.botCol!=null?col(o.botCol):C);}}
 /* a band round a drum: its outer face and two annuli (the zero-height cones); no caps (2026-12-07: each cyl's bottom cap
    was a full disc across the drum, a brick ceiling 4.2 m over every storey's floor inside it) */
 function ring(k,x,y,z,R,t,h,o){o=o||{};const q=Object.assign({},o,{top:false,bottom:false});cyl(k,x,y,z,R+t,R+t,h,q);
  cyl(k,x,y+h,z,R+t,R,0.001,q);cyl(k,x,y,z,R,R+t,0.001,q);}
 function dome(k,x,y,z,r,o){o=o||{};const C=col(o.col==null?WHITE:o.col),n=(o.seg==null?18:o.seg),m=(o.rows==null?7:o.rows),kh=(o.k==null?1:o.k);
  for(let j=0;j<m;j++){const p0=j/m*Math.PI/2,p1=(j+1)/m*Math.PI/2;
   for(let i=0;i<n;i++){const a=i/n*Math.PI*2,b=(i+1)/n*Math.PI*2;const P=(aa,pp)=>[x+Math.cos(aa)*Math.cos(pp)*r,y+Math.sin(pp)*r*kh,z+Math.sin(aa)*Math.cos(pp)*r];
    quad(k,P(b,p0),P(a,p0),P(a,p1),P(b,p1),C);
    if(o.doubleSided)quad(k,P(a,p0),P(b,p0),P(b,p1),P(a,p1),C);}}}
 function slab(k,x0,x1,z0,z1,ya0,ya1,yb0,yb1,C){C=col(C==null?WHITE:C);const sx=x1>=x0?1:-1;
  const a=[x0,ya0,z0],b=[x1,ya1,z0],c=[x1,ya1,z1],d=[x0,ya0,z1],a2=[x0,yb0,z0],b2=[x1,yb1,z0],c2=[x1,yb1,z1],d2=[x0,yb0,z1];
  face(k,a,b,c,d,[0,1,0],C);face(k,a2,b2,c2,d2,[0,-1,0],C);face(k,a2,b2,b,a,[0,0,-1],C);face(k,c2,d2,d,c,[0,0,1],C);face(k,b2,c2,c,b,[sx,0,0],C);face(k,d2,a2,a,d,[-sx,0,0],C);}
 function wedge(k,x0,x1,z0,z1,ya0,ya1,yb,C){slab(k,x0,x1,z0,z1,ya0,ya1,yb,yb,C);}
 // ---------------------------------------------------------------- the materials
 const pk=n=>(typeof KMAT!=='undefined'&&KMAT.mode==='lib')?KMAT.packed('longsong',n):null;
 function stdMat(fam,o){o=o||{};const L=pk(fam),T=L?KMAT.textures(L,{aniso:8}):{};
  const m=new THREE.MeshStandardMaterial({vertexColors:true,roughness:o.rough==null?.92:o.rough,metalness:o.metal||0,map:T.map||null,normalMap:T.normalMap||null,roughnessMap:T.roughnessMap||null,side:o.side||THREE.FrontSide});
  if(T.normalMap)m.normalScale.set((o.ns == null ? .8 : o.ns),(o.ns == null ? .8 : o.ns));
  if(L){m.onBeforeCompile=sh=>KMAT.libHooks(sh,L);m.customProgramCacheKey=()=>'ls-'+fam+KMAT.libKey(L);}
  return m;}
 const MATS={brick:()=>stdMat('brick',{rough:.85}),terra:()=>stdMat('terra',{rough:.6}),glyph:()=>stdMat('glyph',{rough:.85,ns:1}),
  mosaic:()=>stdMat('mosaic',{rough:.35}),colpaint:()=>stdMat('colpaint',{rough:.55}),mural:()=>stdMat('mural',{rough:.85,ns:.4}),rug:()=>stdMat('rug',{rough:.95}),books:()=>stdMat('books',{rough:.8,ns:1}),valance:()=>stdMat('valance',{side:THREE.DoubleSide}),redwash:()=>stdMat('redwash'),mani:()=>stdMat('mani',{ns:1}),drystone:()=>stdMat('drystone',{ns:1}),slat:()=>stdMat('slat',{rough:.7}),
  wall:()=>stdMat('wall'),ashlar:()=>stdMat('ashlar'),slate:()=>stdMat('slate',{rough:.55}),gilt:()=>stdMat('gilt',{rough:.32,metal:.55}),
  twig:()=>stdMat('twig'),wood:()=>stdMat('wood',{rough:.6}),paving:()=>stdMat('paving'),bronze:()=>stdMat('gilt',{rough:.42,metal:.62,ns:.45}),
  glass:()=>new THREE.MeshStandardMaterial({vertexColors:true,color:0xdcecf6,roughness:.07,metalness:.14,transparent:true,opacity:.24,depthWrite:false,side:THREE.DoubleSide}),
  dark:()=>stdMat('wood',{rough:.84,ns:.45}),cloth:()=>stdMat('rug',{rough:.88,side:THREE.DoubleSide}),
  glow:()=>new THREE.MeshBasicMaterial({vertexColors:true,toneMapped:false})};
 let done=null;
 /* CEILINGS APART (2026-12-07): a batch holds a material's walls and roofs with its ceilings, the drum's slab undersides
    and the eaves' soffits, which face the ground by design; core/biome's inside-out guard read wood (57 %) and brick (53 %)
    as wound toward the ground. A material's flat triangles wound down (y under -.95) go in a second mesh of the
    same material, marked `ceiling` (the guard's mark for a face turned down by design); sloped and upright faces stay */
 function split(S){const C={p:[],n:[],u:[],c:[]},K={p:[],n:[],u:[],c:[]};
  for(let t=0;t<S.p.length/9;t++){const p=S.p,o=t*9,ex=p[o+3]-p[o],ey=p[o+4]-p[o+1],ez=p[o+5]-p[o+2],fx=p[o+6]-p[o],fy=p[o+7]-p[o+1],fz=p[o+8]-p[o+2];
   const cx=ey*fz-ez*fy,cy=ez*fx-ex*fz,cz=ex*fy-ey*fx,L=Math.hypot(cx,cy,cz),D=L>0&&cy/L<-.95?C:K;   /* by winding, as the guard and the culling read it */
   for(let j=0;j<9;j++){D.p.push(S.p[t*9+j]);D.n.push(S.n[t*9+j]);D.c.push(S.c[t*9+j]);}for(let j=0;j<6;j++)D.u.push(S.u[t*6+j]);}
  return [K,C];}
 function finish(){if(done)return done;done=[];
  for(const k in A){const S0=A[k];if(!S0.p.length)continue;const mat=(MATS[k]||MATS.wall)(),cut=mat.side===THREE.FrontSide&&!mat.transparent;
   for(const [S,ceil] of (cut?split(S0).map((s,i)=>[s,i===1]):[[S0,false]])){if(!S.p.length)continue;const g=new THREE.BufferGeometry();
   g.setAttribute('position',new THREE.Float32BufferAttribute(S.p,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(S.n,3));
   g.setAttribute('uv',new THREE.Float32BufferAttribute(S.u,2));g.setAttribute('color',new THREE.Float32BufferAttribute(S.c,3));
   const m=new THREE.Mesh(g,mat);m.name='longsong:'+k;m.userData.host=true;m.userData.cls='building';if(ceil)m.userData.ceiling=true;
   if(k.slice(0,2)==='v-')m.userData.vault=true;else m.userData.arch=true;
   m.userData.inspectLabel='Longsong ('+({wall:'lime render over stone',ashlar:'dressed granite',slate:'glazed tile',gilt:'gilding',twig:'the twig band',wood:'lacquered timber',paving:'flagstones',brick:'fired brick (the chapterhouses\' brick)',terra:'terracotta tile',
    glyph:'the carved glyph panels of the Order',valance:'a pleated valance',mosaic:'the Order\'s blue-and-white mosaic',redwash:'red-ochre limewash',mani:'carved mani stones',drystone:'dry stone',slat:'timber slats',glass:'clear window glass',dark:'paint',cloth:'cloth',glow:'lamplight',bronze:'bronze','v-stone':'the Vault\'s chiselled stone','v-bronze':'bronze','v-gilt':'gilding','v-wood':'lacquered timber','v-dark':'paint','v-cloth':'cloth','v-lead':'lead'}[k]||k)+')';
   scene.add(m);done.push(m);}S0.p=S0.n=S0.u=S0.c=null;}
  return done;}
 const has=f=>!!pk(f);
 return {has,box,cyl,ring,dome,quad,quadUV,bandRing,bandBox,bandLine,wedge,slab,face,perforatedFace,tri,finish,col,rot,A,MATS,stdMat};})();

// ---------------------------------------------------------------- the pieces (the vocabulary), in the kit's local terms
/* order: the Order of Historians' saffron (core/sockets' field, #c8601a): every band, coping and painted rail of the palaces (the owner,
   2026-12-07; they were maroon and palace red). The Red Palace's red-ochre wall face stays red */
const LSP={order:0xc8601a,white:0xf2efe6,white2:0xe8e2d4,red:0x8e2f24,red2:0x7a271f,maroon:0x4a1c18,blue:0x2e5a9c,blue2:0x1f3f78,blueWhite:0xdfe6ef,
 black:0x161412,dark:0x24201c,saffron:0xe0a030,gold:0xd8b048,granite:0xb6b0a6,granite2:0x948e86,wood:0x7a2e1e,woodDark:0x3a1e14,roof:0x8a847a};

var LS_WINLIT=[],LS_WINS=[];

// Find walkable room doorways (`d.out === true`) in LS.ROOMS that pierce a wall face `(ax,az)->(bx,bz)` with outward normal `(nx,nz)`
function lsFindOutDoorsOnFace(ax,az,bx,bz,nx,nz,y0,H){
 const out=[];if(typeof LS==='undefined'||!LS.ROOMS||!LS.ROOMS.list)return out;
 const L=Math.hypot(bx-ax,bz-az);if(L<.2)return out;
 const tx=(bx-ax)/L,tz=(bz-az)/L;
 for(const r of LS.ROOMS.list){
  if(r.outdoor||r.roof||r.furnish==='vault')continue;
  if(r.y<y0-1.2||r.y>y0+H-.8)continue;
  for(const d of (r.doors||[])){
   if(!d.out&&!d.gap)continue;
   // Skip abstract upper-floor internal stair-core references that don't pierce an exterior facade
   if(d.out&&r.y>y0+2.5&&/stair/i.test(d.to||'')&&!/roof|walk|gallery|court|landing|gate/i.test(d.to||''))continue;
   // Outward direction from room center toward door must align with (nx, nz)
   const rcx=r.circle?r.circle.x:(r.x0+r.x1)/2,rcz=r.circle?r.circle.z:(r.z0+r.z1)/2;
   let dnx=0,dnz=0;
   if(r.circle){dnx=d.x-rcx;dnz=d.z-rcz;const dl=Math.hypot(dnx,dnz)||1;dnx/=dl;dnz/=dl;}
   else{
    const sides=[[Math.abs(d.x-r.x0),-1,0],[Math.abs(d.x-r.x1),1,0],[Math.abs(d.z-r.z0),0,-1],[Math.abs(d.z-r.z1),0,1]].sort((p,q)=>p[0]-q[0])[0];
    dnx=sides[1];dnz=sides[2];
   }
   if(dnx*nx+dnz*nz<.75)continue;
   const u=(d.x-ax)*tx+(d.z-az)*tz;
   const depth=(ax-d.x)*nx+(az-d.z)*nz; // positive when outer wall stands in front of room inner wall
   const dw=(d.w == null ? 1.6 : d.w);
   if(u<dw*.35||u>L-dw*.35||depth<-.35||depth>2.6)continue;
   const dh=Math.min(2.6,r.h-.3);
   out.push({u0:Math.max(.08,u-dw/2),u1:Math.min(L-.08,u+dw/2),v0:Math.max(y0,r.y-.05),v1:Math.min(y0+H,r.y+dh),ry:r.y,dh,depth:Math.max(.12,depth),u,w:dw});
  }
 }
 return out;
}

// Compute window apertures along face `(ax,az)->(bx,bz)` BEFORE cutting the wall, returning holes for `perforatedFace`
function lsPlanWindows(ax,az,bx,bz,nx,nz,y0,floors,storey,o,doorHoles){
 o=o||{};const L=Math.hypot(bx-ax,bz-az),sp=(o.spacing == null ? 4.2 : o.spacing),bt=o.batter||0;
 const n=Math.max(1,Math.floor((L-2)/sp)),H=floors*storey,items=[];
 for(let f=(o.from||0);f<floors;f++){
  const yb=y0+f*storey+storey*.32,ww=((o.w == null ? 1.3 : o.w))*(f===floors-1&&o.topWide?1.4:1),wh=storey*.42;
  for(let i=0;i<n;i++){
   const s=(i+.5)*L/n;
   if(o.skip&&o.skip(s,f))continue;
   const isRound=!!(o.round&&f>=(o.roundFrom||0));
   const r=wh*.55,yc=yb+wh*.5;
   const u0=isRound?(s-r):(s-ww*.42),u1=isRound?(s+r):(s+ww*.42);
   const v0=isRound?(yc-r):yb,v1=isRound?(yc+r):(yb+wh);
   const leanTop=H>0?bt*((v1+.35-y0)/H):0,edgePad=leanTop+(isRound?r*.42+.28:ww*.32+.28);
   if(u0<edgePad||u1>L-edgePad)continue;
   if(doorHoles&&doorHoles.some(dh=>u0<dh.u1+.35&&u1>dh.u0-.35&&v0<dh.v1+.35&&v1>dh.v0-.25))continue;
   items.push({f,i,s,yb,ww,wh,isRound,r,yc,u0,u1,v0,v1});
  }
 }
 return items;
}

// Draw real cut-through windows: Tibetan black trapezoid surround border (open in the middle!), stone/timber reveal collar,
// dark timber mullions, corbelled lintels, valance, and real transparent glass!
function lsWindows(ax,az,bx,bz,nx,nz,y0,floors,storey,o,planned){
 o=o||{};const L=Math.hypot(bx-ax,bz-az);if(L<.2)return;
 const tx=(bx-ax)/L,tz=(bz-az)/L,bt=o.batter||0,H=floors*storey;
 const items=planned||lsPlanWindows(ax,az,bx,bz,nx,nz,y0,floors,storey,o,null);
 const fam=o.wallFam||'wall',wallCol=o.wallCol||LSP.white,revD=o.revealDepth==null?.88:o.revealDepth;
 const leanAt=v=>H>0?bt*((v-y0)/H):0;
 for(const it of items){
  const {f,i,s,yb,ww,wh,isRound,r,yc}=it;
  const lean=leanAt(yb+wh*.5),off=.03-lean,cx=ax+tx*s+nx*off,cz=az+tz*s+nz*off;
  const cx0=ax+tx*s+nx*.03,cz0=az+tz*s+nz*.03;
  const P=(u,v,d)=>[cx0+tx*u+nx*((d||0)-leanAt(v)),v,cz0+tz*u+nz*((d||0)-leanAt(v))];
  if(isRound){
   LS_WINS.push([cx,yc-r*.92,cz,nx,nz,r*.92,r*1.84,1]);
   const N=14;
   // Fill the 4 spandrel corners between the square wall cutout [-r..r, yc-r..yc+r] and the stone circle
   for(let k=0;k<N;k++){
    const a=k/N*Math.PI*2,b=(k+1)/N*Math.PI*2;
    const ca=Math.cos(a),sa=Math.sin(a),cb=Math.cos(b),sb=Math.sin(b);
    const sxA=Math.abs(ca)>=Math.abs(sa)?Math.sign(ca)*r:ca/Math.abs(sa)*r;
    const syA=Math.abs(sa)>=Math.abs(ca)?Math.sign(sa)*r:sa/Math.abs(ca)*r;
    const sxB=Math.abs(cb)>=Math.abs(sb)?Math.sign(cb)*r:cb/Math.abs(sb)*r;
    const syB=Math.abs(sb)>=Math.abs(cb)?Math.sign(sb)*r:sb/Math.abs(cb)*r;
    // Spandrel infill on wall plane (d = -off_wall ~ -.03)
    ARCH.face(fam,P(ca*r,yc+sa*r,-.02),P(cb*r,yc+sb*r,-.02),P(sxB,yc+syB,-.02),P(sxA,yc+syA,-.02),[nx,0,nz],wallCol);
    // Molded granite relief ring standing proud on outside
    ARCH.face('ashlar',P(ca*r*1.35,yc+sa*r*1.35,.03),P(ca*r*.96,yc+sa*r*.96,.12),P(cb*r*.96,yc+sb*r*.96,.12),P(cb*r*1.35,yc+sb*r*1.35,.03),[nx,0,nz],LSP.granite);
    // Deep circular stone reveal barrel inward (-revD .. +.12)
    const rIn=r*.96,nIn=[-tx*(ca+cb)*.5, -(sa+sb)*.5, -tz*(ca+cb)*.5];
    ARCH.face('ashlar',P(ca*rIn,yc+sa*rIn,.12),P(cb*rIn,yc+sb*rIn,.12),P(cb*rIn,yc+sb*rIn,-revD),P(ca*rIn,yc+sa*rIn,-revD),nIn,LSP.granite2);
    // Real transparent glass sector
    ARCH.tri('glass',P(0,yc,-.04),P(cb*rIn,yc+sb*rIn,-.04),P(ca*rIn,yc+sa*rIn,-.04),ARCH.col(0xdcecf6),[nx,0,nz]);
   }
   // Delicate bronze cross mullions inside the round frame
   ARCH.box('bronze',cx-nx*.03,yc-r*.92,cz-nz*.03,.05,r*1.84,.06,{ry:Math.atan2(-tz,tx),col:0x5a4630});
   ARCH.box('bronze',cx-nx*.03,yc-.025,cz-nz*.03,r*1.84,.05,.06,{ry:Math.atan2(-tz,tx),col:0x5a4630});
   continue;
  }
  const hw=ww*.42,bw0=ww*.85,bw1=ww*.62,vy0=yb-.25,vy1=yb+wh+.30;
  const bwAt=v=>bw0+(bw1-bw0)*((v-vy0)/(vy1-vy0));
  // 1. Tibetan black trapezoid border AROUND the open [ -hw..+hw, yb..yb+wh ] window aperture (4 border quads, never blocking the hole!)
  ARCH.face('dark',P(-bw0,vy0,.015),P(bw0,vy0,.015),P(bwAt(yb),yb,.015),P(-bwAt(yb),yb,.015),[nx,0,nz],LSP.black);
  ARCH.face('dark',P(-bwAt(yb+wh),yb+wh,.015),P(bwAt(yb+wh),yb+wh,.015),P(bw1,vy1,.015),P(-bw1,vy1,.015),[nx,0,nz],LSP.black);
  ARCH.face('dark',P(-bwAt(yb),yb,.015),P(-hw,yb,.015),P(-hw,yb+wh,.015),P(-bwAt(yb+wh),yb+wh,.015),[nx,0,nz],LSP.black);
  ARCH.face('dark',P(hw,yb,.015),P(bwAt(yb),yb,.015),P(bwAt(yb+wh),yb+wh,.015),P(hw,yb+wh,.015),[nx,0,nz],LSP.black);
  if(o.lit&&((i+f)%3===0)){const c=P(0,yb,.04);LS_WINLIT.push([c[0],yb,c[2],nx,nz,hw,wh]);}
  LS_WINS.push([cx,yb,cz,nx,nz,hw,wh]);
  // 2. Reveal sleeve inward through the outer wall thickness + lacquered timber window casement & mullions
  ARCH.face(fam,P(-hw,yb,.02),P(-hw,yb,-revD),P(-hw,yb+wh,-revD),P(-hw,yb+wh,.02),[tx,0,tz],wallCol);
  ARCH.face(fam,P(hw,yb,-revD),P(hw,yb,.02),P(hw,yb+wh,.02),P(hw,yb+wh,-revD),[-tx,0,-tz],wallCol);
  ARCH.face('wood',P(-hw,yb,.03),P(hw,yb,.03),P(hw,yb,-revD),P(-hw,yb,-revD),[0,1,0],LSP.woodDark);
  ARCH.face(fam,P(-hw,yb+wh,-revD),P(hw,yb+wh,-revD),P(hw,yb+wh,.02),P(-hw,yb+wh,.02),[0,-1,0],wallCol);
  // Real transparent glass pane!
  ARCH.quad('glass',P(-hw,yb,-.04),P(hw,yb,-.04),P(hw,yb+wh,-.04),P(-hw,yb+wh,-.04),0xdcecf6);
  // Lacquered outer frame & cross mullions
  const ryF=Math.atan2(-tz,tx);
  ARCH.box('wood',cx-nx*.02,yb,cz-nz*.02,.05,wh,.08,{ry:ryF,col:LSP.woodDark});
  ARCH.box('wood',cx-nx*.02,yb+wh*.52-.025,cz-nz*.02,hw*2,.05,.08,{ry:ryF,col:LSP.woodDark});
  for(const sgn of [-1,1])ARCH.box('wood',cx+tx*sgn*(hw-.03)-nx*.01,yb,cz+tz*sgn*(hw-.03)-nz*.01,.06,wh,.09,{ry:ryF,col:LSP.wood});
  ARCH.face('wood',P(-ww*.5,yb+wh,.03),P(ww*.5,yb+wh,.03),P(ww*.5,yb+wh+.12,.03),P(-ww*.5,yb+wh+.12,.03),[nx,0,nz],LSP.wood);
  // Corbelled lintel (with underside soffits so looking up from below is solid timber!)
  for(let q=0;q<2;q++){const yy=yb+wh+.16+q*.16,ex=ww*(.62+q*.14),dd=.18+q*.14,cL=q?LSP.woodDark:LSP.wood;
   ARCH.face('wood',P(-ex,yy,dd),P(ex,yy,dd),P(ex,yy+.14,dd),P(-ex,yy+.14,dd),[nx,0,nz],cL);
   ARCH.face('wood',P(-ex,yy+.14,0),P(ex,yy+.14,0),P(ex,yy+.14,dd),P(-ex,yy+.14,dd),[0,1,0],LSP.wood);
   ARCH.face('wood',P(-ex,yy,0),P(ex,yy,0),P(ex,yy,dd),P(-ex,yy,dd),[0,-1,0],LSP.woodDark);}
  if(o.valance){if(ARCH.has('valance')){const rv=Math.max(1,Math.round(ww*1.32/.9));
    ARCH.quadUV('valance',P(-ww*.66,yb+wh+.12,.24),P(ww*.66,yb+wh+.12,.24),P(ww*.66,yb+wh-.42,.29),P(-ww*.66,yb+wh-.42,.29),[0,1],[rv,1],[rv,0],[0,0],0xffffff);}
   else ARCH.quad('cloth',P(-ww*.66,yb+wh+.12,.24),P(ww*.66,yb+wh+.12,.24),P(ww*.66,yb+wh-.24,.29),P(-ww*.66,yb+wh-.24,.29),(i+f)%2?LSP.saffron:0xf0ead8);}
 }
}

// Frame the stone/timber doorway reveal connecting an exterior wall cut to the interior room threshold
function lsDoorReveal(ax,az,bx,bz,nx,nz,dh,fam,wallCol){
 const L=Math.hypot(bx-ax,bz-az);if(L<.1)return;
 const tx=(bx-ax)/L,tz=(bz-az)/L,dp=Math.max(.22,dh.depth+.08);
 const P=(u,v,d)=>[ax+tx*u+nx*(d||0),v,az+tz*u+nx*0+nz*(d||0)];
 ARCH.face(fam,P(dh.u0,dh.v0,.02),P(dh.u0,dh.v0,-dp),P(dh.u0,dh.v1,-dp),P(dh.u0,dh.v1,.02),[tx,0,tz],wallCol);
 ARCH.face(fam,P(dh.u1,dh.v0,-dp),P(dh.u1,dh.v0,.02),P(dh.u1,dh.v1,.02),P(dh.u1,dh.v1,-dp),[-tx,0,-tz],wallCol);
 ARCH.face('wood',P(dh.u0,dh.v1,-dp),P(dh.u1,dh.v1,-dp),P(dh.u1,dh.v1,.02),P(dh.u0,dh.v1,.02),[0,-1,0],LSP.woodDark);
 ARCH.face('paving',P(dh.u0,dh.ry+.015,.12),P(dh.u1,dh.ry+.015,.12),P(dh.u1,dh.ry+.015,-dp),P(dh.u0,dh.ry+.015,-dp),[0,1,0],LSP.granite);
}

// A battered Tibetan block with real cut-through windows and walkable exterior doorways
/* a level rectangle at y facing up (ny 1) or down (-1), less the rectangles `holes` [{x0, x1, z0, z1}] */
function lsHoledPlane(k,x0,x1,z0,z1,y,ny,holes,C){
 const xs=[x0,x1],zs=[z0,z1];holes.forEach(h=>{[h.x0,h.x1].forEach(v=>{if(v>x0+.01&&v<x1-.01)xs.push(v);});[h.z0,h.z1].forEach(v=>{if(v>z0+.01&&v<z1-.01)zs.push(v);});});
 xs.sort((a,b)=>a-b);zs.sort((a,b)=>a-b);
 for(let i=1;i<xs.length;i++)for(let j=1;j<zs.length;j++){const a=xs[i-1],b=xs[i],c=zs[j-1],d=zs[j],mx=(a+b)/2,mz=(c+d)/2;if(b-a<.005||d-c<.005)continue;
  if(holes.some(h=>mx>h.x0&&mx<h.x1&&mz>h.z0&&mz<h.z1))continue;
  ARCH.face(k,[a,y,c],[b,y,c],[b,y,d],[a,y,d],[0,ny,0],C);}}
/* the opening a stair room's flight needs over its head: the part of its run where a walker's head is above the
   room's ceiling (87 cuts the same box in the rooms' own ceilings and floors: its CEIL_HOLES) */
function lsFlightHole(r){const F=r.flight,dx=F.b[0]-F.a[0],dz=F.b[1]-F.a[1],hw=F.w/2+.08,t0=Math.max(0,Math.min(.55,(r.h-3.05)/Math.max(1,F.rise)));
 const sx0=F.a[0]+dx*t0,sz0=F.a[1]+dz*t0,sx1=F.b[0],sz1=F.b[1];
 return Math.abs(dz)>Math.abs(dx)?{x0:Math.min(sx0,sx1)-hw,x1:Math.max(sx0,sx1)+hw,z0:Math.min(sz0,sz1)-.15,z1:Math.max(sz0,sz1)+.25}
  :{x0:Math.min(sx0,sx1)-.15,x1:Math.max(sx0,sx1)+.25,z0:Math.min(sz0,sz1)-hw,z1:Math.max(sz0,sz1)+hw};}
/* the hood over a stair's opening in a roof (yR: the roof's top): whitewashed walls 0.3 m thick round the opening,
   the maroon band, a flat roof; its doorway (1.2 x 2.1) in the side `exit` ('n' 's' 'e' 'w') at `at` (x or z along
   that side), a curtain over it. Drawn inside and out (a walker comes up inside it) */
function lsStairHood(h,yR,exit,at,o){o=o||{};const t=.3,H=(o.h == null ? 2.6 : o.h),x0=h.x0-t,x1=h.x1+t,z0=h.z0-t,z1=h.z1+t,cx=(x0+x1)/2,cz=(z0+z1)/2,w=x1-x0,d=z1-z0,dw=.6;
 const u=exit==='n'?x1-at:exit==='s'?at-x0:exit==='w'?at-z0:z1-at,fh={};fh[exit]=[{u0:u-dw,u1:u+dw,v0:yR-.05,v1:yR+2.1}];
 ARCH.box('wall',cx,yR-.05,cz,w,H+.05,d,{col:LSP.white,topCol:LSP.granite,bottom:false,faceHoles:fh});
 ARCH.box('twig',cx,yR+H-.55,cz,w+.12,.45,d+.12,{col:LSP.order,top:false,bottom:false});
 /* inside: the four walls and the ceiling, seen from the stair */
 const C=0xeae4d8,y0=yR-.05,y1=yR+H-.02,door=(a,b,fx,fz,N,side)=>{if(side!==exit){ARCH.face('wall',a(y0),b(y0),b(y1),a(y1),N,C);return;}
   const L=Math.hypot(b(0)[0]-a(0)[0],b(0)[2]-a(0)[2]),ua=exit==='n'||exit==='s'?at-h.x0:at-h.z0,P=(q,y)=>{const A=a(y),B=b(y);return [A[0]+(B[0]-A[0])*q/L,y,A[2]+(B[2]-A[2])*q/L];};
   if(ua-dw>.02)ARCH.face('wall',P(0,y0),P(ua-dw,y0),P(ua-dw,y1),P(0,y1),N,C);if(ua+dw<L-.02)ARCH.face('wall',P(ua+dw,y0),P(L,y0),P(L,y1),P(ua+dw,y1),N,C);
   ARCH.face('wall',P(ua-dw,yR+2.1),P(ua+dw,yR+2.1),P(ua+dw,y1),P(ua-dw,y1),N,C);
   /* the doorway's reveal through the wall */
   const nx=-N[0],nz=-N[2],Q=(q,y,e)=>{const p=P(q,y);return [p[0]+nx*e,y,p[2]+nz*e];},tx=(b(0)[0]-a(0)[0])/L,tz=(b(0)[2]-a(0)[2])/L;
   ARCH.face('wall',Q(ua-dw,yR,0),Q(ua-dw,yR,t),Q(ua-dw,yR+2.1,t),Q(ua-dw,yR+2.1,0),[tx,0,tz],C);ARCH.face('wall',Q(ua+dw,yR,0),Q(ua+dw,yR,t),Q(ua+dw,yR+2.1,t),Q(ua+dw,yR+2.1,0),[-tx,0,-tz],C);
   ARCH.face('wall',Q(ua-dw,yR+2.1,0),Q(ua+dw,yR+2.1,0),Q(ua+dw,yR+2.1,t),Q(ua-dw,yR+2.1,t),[0,-1,0],C);
   ARCH.face('paving',Q(ua-dw,yR+.01,0),Q(ua+dw,yR+.01,0),Q(ua+dw,yR+.01,t),Q(ua-dw,yR+.01,t),[0,1,0],LSP.granite);};
 door(y=>[h.x0,y,h.z0],y=>[h.x1,y,h.z0],0,0,[0,0,1],'n');door(y=>[h.x0,y,h.z1],y=>[h.x1,y,h.z1],0,0,[0,0,-1],'s');
 door(y=>[h.x0,y,h.z0],y=>[h.x0,y,h.z1],0,0,[1,0,0],'w');door(y=>[h.x1,y,h.z0],y=>[h.x1,y,h.z1],0,0,[-1,0,0],'e');
 ARCH.face('wood',[h.x0,y1,h.z0],[h.x1,y1,h.z0],[h.x1,y1,h.z1],[h.x0,y1,h.z1],[0,-1,0],LSP.woodDark);
 const dx=exit==='w'?x0-.04:exit==='e'?x1+.04:at,dz=exit==='n'?z0-.04:exit==='s'?z1+.04:at;
 lsDoor(dx,yR,dz,exit==='w'?-1:exit==='e'?1:0,exit==='n'?-1:exit==='s'?1:0,1.2,2.1,{curtain:LSP.saffron});}
function lsBlock(x,z,w,d,yG,y0,floors,storey,o){
 o=o||{};const H=floors*storey,bt=o.batter==null?H*.06:o.batter;
 const fam=o.col===LSP.red?'redwash':'wall',body=fam==='redwash'?0xf4ece6:(o.col||LSP.white);
 const plinth=Math.max(.9,y0-yG+.9),hw=w/2,hd=d/2;
 const faceSpec={
  n:[x+hw,z-hd,x-hw,z-hd,0,-1],
  s:[x-hw,z+hd,x+hw,z+hd,0,1],
  e:[x+hw,z+hd,x+hw,z-hd,1,0],
  w:[x-hw,z-hd,x-hw,z+hd,-1,0]
 };
 const faceHoles={n:[],s:[],e:[],w:[]},plinthHoles={n:[],s:[],e:[],w:[]},plannedWins={},doorLists={};
 const winSides=o.windows===false?'':(o.winSides||'nesw');
 const woBase=Object.assign({batter:bt,valance:o.rich,lit:o.lit,round:o.round,roundFrom:o.roundFrom,from:o.winFrom||0,wallFam:fam,wallCol:body},o.win||{});
 /* SIDES (2026-12-07, the as-built run): a face the block does not draw (o.sides: it stands inside the next block) plans
    no doors, windows or reveals either */
 const SD=['n','s','e','w'].filter(sd=>(o.sides||'nesw').indexOf(sd)>=0);
 for(const sd of SD){
  const [ax,az,bx,bz,nx,nz]=faceSpec[sd];
  const drs=(o.noAutoDoors?[]:lsFindOutDoorsOnFace(ax,az,bx,bz,nx,nz,y0,H)).concat((o.extraDoors&&o.extraDoors[sd])||[]);
  doorLists[sd]=drs;
  for(const dh of drs){
   faceHoles[sd].push({u0:dh.u0,u1:dh.u1,v0:dh.v0,v1:dh.v1});
   // Plinth rises up to y0 + 0.9 m; cut any ground-floor doorway out of the granite plinth too so walkers never trip on a 90 cm stone sill!
   if(dh.v0<=y0+.92)plinthHoles[sd].push({u0:dh.u0+.3,u1:dh.u1+.3,v0:dh.ry,v1:yG-1+plinth+1});
  }
  if(winSides.indexOf(sd)>=0){
   const pw=lsPlanWindows(ax,az,bx,bz,nx,nz,y0,floors,storey,woBase,drs);
   plannedWins[sd]=pw;
   for(const it of pw)faceHoles[sd].push({u0:it.u0,u1:it.u1,v0:it.v0,v1:it.v1});
  }
 }
 /* the plinth has no bottom cap (2026-12-07: under a block that stands on another, the front range's upper storeys, it was
    a granite ceiling 0.65 m under the rooms' own, across the whole storey below) */
 ARCH.box('ashlar',x,yG-1,z,w+.6,plinth+1,d+.6,{col:LSP.granite,batter:.15,top:false,bottom:false,faceHoles:plinthHoles,sides:o.sides||'nesw'});
 ARCH.box(fam,x,y0,z,w,H,d,{col:body,batter:bt,top:false,faceHoles,sides:o.sides||'nesw'});
 for(const sd of SD){
  const [ax,az,bx,bz,nx,nz]=faceSpec[sd];
  for(const dh of doorLists[sd])lsDoorReveal(ax,az,bx,bz,nx,nz,dh,fam,body);
  if(plannedWins[sd]&&plannedWins[sd].length)lsWindows(ax,az,bx,bz,nx,nz,y0,floors,storey,woBase,plannedWins[sd]);
 }
 const tw=w-2*bt,td=d-2*bt,yT=y0+H;
 /* ROOFS UNDER ANOTHER BLOCK (2026-12-07, the as-built run: a lime slab 0.8 m over the floor of the front range's third
    storey, the Lower Gate's parapet and band inside the Court Gallery): `cap:false` draws no roof (the block above closes
    it); `flush:true` a thin roof inside the floor's own thickness (yT - 0.35 .. yT - 0.04), for a block that carries
    another and stands proud of it */
 if(o.cap===false)return yT;
 if(o.flush){ARCH.box(fam,x,yT-.35,z,tw+.2,.31,td+.2,{col:body,topCol:LSP.roof,bottom:true,botCol:LSP.woodDark});return yT;}
 /* A STAIR THROUGH THE ROOF (2026-12-07): `roofHoles` [{x0, x1, z0, z1}] are cut through the whole roof build-up (the
    soffit at yT, the slab's top 0.84 m over the band), each lined with a shaft; the caller draws the hood over it
    (lsStairHood). With holes the build-up is its sides, one soffit and one top (the hidden inner faces are not drawn) */
 if(o.band!==false&&o.roofHoles&&o.roofHoles.length){const bh=o.bandH||(o.rich?1.4:.9),bc=o.rich?LSP.order:LSP.order,yR=yT+bh+.84,HS=o.roofHoles;
  ARCH.box(o.rich?'twig':'wall',x,yT,z,tw+.3,bh,td+.3,{col:bc,top:false,bottom:false});
  ARCH.box(fam,x,yT+bh,z,tw+.4,.7,td+.4,{col:body,top:false,bottom:false});
  ARCH.box('dark',x,yT+bh+.7,z,tw+.5,.14,td+.5,{col:LSP.dark,top:false,bottom:false});
  lsHoledPlane(o.rich?'wood':'wall',x-(tw+.3)/2,x+(tw+.3)/2,z-(td+.3)/2,z+(td+.3)/2,yT,-1,HS,LSP.woodDark);
  lsHoledPlane('dark',x-(tw+.5)/2,x+(tw+.5)/2,z-(td+.5)/2,z+(td+.5)/2,yR,1,HS,LSP.dark);
  for(const h of HS){const C=LSP.white;
   ARCH.face('wall',[h.x0,yT,h.z0],[h.x1,yT,h.z0],[h.x1,yR,h.z0],[h.x0,yR,h.z0],[0,0,1],C);ARCH.face('wall',[h.x0,yT,h.z1],[h.x1,yT,h.z1],[h.x1,yR,h.z1],[h.x0,yR,h.z1],[0,0,-1],C);
   ARCH.face('wall',[h.x0,yT,h.z0],[h.x0,yT,h.z1],[h.x0,yR,h.z1],[h.x0,yR,h.z0],[1,0,0],C);ARCH.face('wall',[h.x1,yT,h.z0],[h.x1,yT,h.z1],[h.x1,yR,h.z1],[h.x1,yR,h.z0],[-1,0,0],C);}
  if(o.roundels){const n=Math.floor(tw/3.2);for(let i=0;i<n;i++){const u=-tw/2+(i+.5)*tw/n;
    for(const s of [-1,1]){ARCH.cyl('gilt',x+u,yT+bh*.5,z+s*(td/2+.2),.36,.36,.08,{seg:10,col:LSP.gold,bottom:true});}}
   const m=Math.floor(td/3.2);for(let i=0;i<m;i++){const u=-td/2+(i+.5)*td/m;for(const s of [-1,1])ARCH.cyl('gilt',x+s*(tw/2+.2),yT+bh*.5,z+u,.36,.36,.08,{seg:10,col:LSP.gold,bottom:true});}}
  if(o.blueCourse)ARCH.bandBox('mosaic',x,yT-.62,z,tw+.36,.62,td+.36,{});
  return yR;}
 if(o.band!==false){const bh=o.bandH||(o.rich?1.4:.9),bc=o.rich?LSP.order:LSP.order;
  ARCH.box(o.rich?'twig':'wall',x,yT,z,tw+.3,bh,td+.3,{col:bc,top:false,bottom:!o.rich,botCol:LSP.woodDark});
  if(o.rich)ARCH.box('wood',x,yT,z,tw+.3,.04,td+.3,{col:LSP.woodDark,sides:'',top:false,bottom:true});
  if(o.roundels){const n=Math.floor(tw/3.2);for(let i=0;i<n;i++){const u=-tw/2+(i+.5)*tw/n;
    for(const s of [-1,1]){ARCH.cyl('gilt',x+u,yT+bh*.5,z+s*(td/2+.2),.36,.36,.08,{seg:10,col:LSP.gold,bottom:true});}}
   const m=Math.floor(td/3.2);for(let i=0;i<m;i++){const u=-td/2+(i+.5)*td/m;for(const s of [-1,1])ARCH.cyl('gilt',x+s*(tw/2+.2),yT+bh*.5,z+u,.36,.36,.08,{seg:10,col:LSP.gold,bottom:true});}}
  if(o.blueCourse)ARCH.bandBox('mosaic',x,yT-.62,z,tw+.36,.62,td+.36,{});
  ARCH.box(fam,x,yT+bh,z,tw+.4,.7,td+.4,{col:body,topCol:LSP.roof,bottom:true,botCol:body});
  ARCH.box('dark',x,yT+bh+.7,z,tw+.5,.14,td+.5,{col:LSP.dark,top:true,topCol:LSP.dark,bottom:true,botCol:LSP.dark});
  ARCH.box('paving',x,yT+.2,z,tw-.6,bh+.3,td-.6,{col:LSP.roof,sides:'',bottom:true,botCol:LSP.woodDark});}
 else{ARCH.box(fam,x,yT,z,tw+.2,.8,td+.2,{col:body,topCol:LSP.roof,bottom:true,botCol:body});}
 return yT+(o.band===false?.8:(o.bandH||(o.rich?1.4:.9))+.84);
}

// A walkable Tibetan doorway: open portal surround, corbelled timber canopy, high saffron valance, and open lacquered double leaves!
function lsDoor(x,y,z,nx,nz,w,h,o){
 o=o||{};const tx=-nz,tz=nx,P=(u,v,d)=>[x+tx*u+nx*d,v,z+tz*u+nz*d],open=o.closed?false:true;
 const bw0=w*.75,bw1=w*.60,hw=w*.5,vy1=y+h+.5;
 const bwAt=v=>bw0+(bw1-bw0)*((v-y)/(vy1-y));
 // Black trapezoid frame cheeks & header AROUND the open doorway
 ARCH.face('dark',P(-bw0,y,.03),P(-hw,y,.03),P(-hw,y+h,.03),P(-bwAt(y+h),y+h,.03),[nx,0,nz],LSP.black);
 ARCH.face('dark',P(hw,y,.03),P(bw0,y,.03),P(bwAt(y+h),y+h,.03),P(hw,y+h,.03),[nx,0,nz],LSP.black);
 ARCH.face('dark',P(-bwAt(y+h),y+h,.03),P(bwAt(y+h),y+h,.03),P(bw1,vy1,.03),P(-bw1,vy1,.03),[nx,0,nz],LSP.black);
 const ryD=Math.atan2(-tz,tx);
 for(const sgn of [-1,1])ARCH.box('wood',x+tx*sgn*(hw-.05)+nx*.06,y,z+tz*sgn*(hw-.05)+nz*.06,.12,h,.16,{ry:ryD,col:LSP.woodDark});
 ARCH.box('wood',x+nx*.06,y+h-.06,z+nz*.06,w+.12,.16,.18,{ry:ryD,col:LSP.woodDark});
 if(!open){
  ARCH.face('wood',P(-hw,y,.08),P(hw,y,.08),P(hw,y+h,.08),P(-hw,y+h,.08),[nx,0,nz],o.col||LSP.wood);
  for(let i=0;i<3;i++)ARCH.face('gilt',P(-hw,y+h*(.25+i*.25),.1),P(hw,y+h*(.25+i*.25),.1),P(hw,y+h*(.25+i*.25)+.1,.1),P(-hw,y+h*(.25+i*.25)+.1,.1),[nx,0,nz],LSP.gold);
 }else{
  // Open double leaves swung back along the reveal / flanks so walkers step straight through unimpeded!
  const lw=Math.min(.65,w*.38),lh=Math.min(h-.08,2.6);
  for(const sgn of [-1,1]){
   const hx=x+tx*sgn*(hw-.08)-nx*.08,hz=z+tz*sgn*(hw-.08)-nz*.08;
   ARCH.box('wood',hx-nx*(lw*.46),y,hz-nz*(lw*.46),Math.abs(tx)*.08+Math.abs(nx)*lw,lh,Math.abs(tz)*.08+Math.abs(nz)*lw,{col:o.col||LSP.wood});
  }
 }
 ARCH.box('wood',x+nx*.45,y+h+.48,z+nz*.45,Math.abs(tx)*w*1.5+Math.abs(nx)*.95,.28,Math.abs(tz)*w*1.5+Math.abs(nz)*.95,{col:LSP.woodDark,bottom:true});
 // Hang the curtain valance above 2.35 m so head-height view and walk clearance stay completely open
 if(o.curtain){const cy0=Math.max(y+2.35,y+h-.48),cy1=y+h+.38;
  ARCH.quad('cloth',P(-w*.54,cy1,.52),P(w*.54,cy1,.52),P(w*.54,cy0,.58),P(-w*.54,cy0,.58),o.curtain);}
}

// A gilded hip roof (gyaphib) with complete lacquered coffered undersides & double-sided upturned gilt eaves (zero transparency from below!)
function lsGiltRoof(x,y,z,w,d,h,o){o=o||{};const C=ARCH.col(LSP.gold);
 if(o.open){
  // Open colonnaded gyaphib lantern pavilion (ROOMS.md LR: "the gyaphib roofs, horns, bells")
  const pw=w*.86,pd=d*.86;
  ARCH.box('paving',x,y-.18,z,pw+.2,.24,pd+.2,{col:LSP.granite,topCol:LSP.granite2,bottom:true,botCol:LSP.woodDark});
  for(const sx of [-1,1])for(const sz of [-1,1]){
   ARCH.box('wall',x+sx*(pw/2-.38),y,z+sz*(pd/2-.38),.76,2.1,.76,{col:LSP.order,bottom:true});}
  for(const sz of [-1,1]){
   ARCH.box('wall',x,y,z+sz*(pd/2-.18),pw-.8,.72,.32,{col:LSP.order,topCol:LSP.woodDark});
   const nc=Math.max(2,Math.round(pw/3.6));
   for(let i=1;i<nc;i++){const u=-pw/2+i*pw/nc;ARCH.cyl('wood',x+u,y+.7,z+sz*(pd/2-.28),.15,.13,1.4,{seg:8,col:LSP.wood});}}
  for(const sx of [-1,1]){
   ARCH.box('wall',x+sx*(pw/2-.18),y,z,.32,.72,pd-.8,{col:LSP.order,topCol:LSP.woodDark});
   const nc=Math.max(2,Math.round(pd/3.6));
   for(let i=1;i<nc;i++){const v=-pd/2+i*pd/nc;ARCH.cyl('wood',x+sx*(pw/2-.28),y+.7,z+v,.15,.13,1.4,{seg:8,col:LSP.wood});}}
  ARCH.box('wood',x,y+1.82,z,pw+.16,.28,pd+.16,{col:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
  // Suspended cast-bronze temple bell & paired long brass ritual horns (dungchen) facing north toward the valley
  ARCH.box('wood',x,y+1.68,z,2.2,.16,.18,{col:LSP.woodDark,bottom:true});
  ARCH.cyl('bronze',x,y+.82,z,.46,.24,.78,{seg:16,col:0x8a6a3a,bottom:true});
  ARCH.dome('bronze',x,y+1.6,z,.24,{seg:10,rows:3,col:0x8a6a3a});
  for(const sx of [-1.25,1.25]){
   ARCH.box('wood',x+sx,y+.04,z-pd*.22,.28,.58,.24,{col:LSP.woodDark});
   for(let k=0;k<6;k++){const t0=k/6,zz=z+.4-t0*(pd*.48+.5),yy=y+.56+t0*.18,rr=.03+.038*t0*t0;
    ARCH.cyl('gilt',x+sx,yy,zz,rr*1.15,rr,.46,{seg:8,col:LSP.gold,bottom:true});}}
 }else{
  ARCH.box('wall',x,y,z,w*.86,2.1,d*.86,{col:LSP.order,top:true,topCol:LSP.woodDark,bottom:true,botCol:LSP.woodDark});
 }
 for(let i=0;i<8;i++){const u=-w*.43+i*w*.86/7;for(const s of [-1,1])ARCH.box('wood',x+u,y+1.55,z+s*d*.43,.4,.55,.65,{col:LSP.woodDark,bottom:true});}
 const e=1.2,y1=y+2.1,hw=w/2+e,hd=d/2+e,rw=Math.max(.5,w*.12),yR=y1+h;
 const c0=[x-hw,y1+.5,z-hd],c1=[x+hw,y1+.5,z-hd],c2=[x+hw,y1+.5,z+hd],c3=[x-hw,y1+.5,z+hd],m0=[x-hw*.92,y1,z-hd*.92],m1=[x+hw*.92,y1,z-hd*.92],m2=[x+hw*.92,y1,z+hd*.92],m3=[x-hw*.92,y1,z+hd*.92];
 const r0=[x-rw,yR,z],r1=[x+rw,yR,z];
 // Top gilded slopes
 ARCH.face('gilt',m1,m0,r0,r1,[0,1,-0.4],C);ARCH.face('gilt',m3,m2,r1,r0,[0,1,0.4],C);
 ARCH.tri('gilt',m0,m3,r0,C);ARCH.tri('gilt',m2,m1,r1,C);
 // Underside lacquered timber soffit under the main roof slopes & flat coffered ceiling at y1
 ARCH.face('wood',m0,m1,m2,m3,[0,-1,0],LSP.woodDark);
 ARCH.face('wood',m1,m0,r0,r1,[0,-1,0],LSP.woodDark);ARCH.face('wood',m3,m2,r1,r0,[0,-1,0],LSP.woodDark);
 // Upturned eave rims: both upper gilt surface and underside lacquered/gilt soffit so looking up from below is 100% solid!
 for(const [a,b,c,dd] of [[c0,c1,m1,m0],[c1,c2,m2,m1],[c2,c3,m3,m2],[c3,c0,m0,m3]]){
  ARCH.face('gilt',a,b,c,dd,[0,1,0],C);
  ARCH.face('wood',a,b,c,dd,[0,-1,0],LSP.wood);
 }
 for(const p of [c0,c1,c2,c3]){ARCH.cyl('gilt',p[0],p[1],p[2],.22,.05,1.3,{seg:6,col:LSP.gold,bottom:true});}
 ARCH.cyl('gilt',x,yR,z,.8,.35,1.2,{seg:10,col:LSP.gold,bottom:true});ARCH.dome('gilt',x,yR+1.2,z,.55,{seg:10,rows:4,col:LSP.gold,k:1.6});ARCH.cyl('gilt',x,yR+2,z,.12,.02,1.4,{seg:6,col:LSP.gold});}

function lsChorten(x,y,z,s,o){o=o||{};let yy=y;
 for(let i=0;i<4;i++){const w=(7-i*1.1)*s;ARCH.box('wall',x,yy,z,w,.9*s,w,{col:LSP.white,bottom:true});yy+=.9*s;}
 ARCH.cyl('wall',x,yy,z,2.2*s,2.6*s,.6*s,{seg:18,col:LSP.white,bottom:true});yy+=.6*s;
 ARCH.dome('wall',x,yy,z,2.4*s,{seg:20,rows:6,col:LSP.white,k:1.05});yy+=2.4*s;
 ARCH.box('wall',x,yy,z,1.6*s,1*s,1.6*s,{col:LSP.white,bottom:true});ARCH.box('twig',x,yy+.15*s,z,1.7*s,.5*s,1.7*s,{col:LSP.order,top:false,bottom:false});yy+=1*s;
 ARCH.cyl('gilt',x,yy,z,.7*s,.3*s,3.4*s,{seg:12,col:LSP.gold,bottom:true});for(let i=0;i<13;i++)ARCH.ring('gilt',x,yy+i*.25*s,z,.7*s-i*.03*s,.08*s,.1*s,{seg:12,col:LSP.gold});yy+=3.4*s;
 ARCH.cyl('gilt',x,yy,z,.9*s,.2*s,.35*s,{seg:12,col:LSP.gold,bottom:true});ARCH.dome('gilt',x,yy+.4*s,z,.3*s,{seg:8,rows:3,col:LSP.gold});
 ARCH.cyl('gilt',x,yy+.7*s,z,.06*s,.02*s,.8*s,{seg:5,col:LSP.gold});}

function lsLamp(x,y,z){ARCH.cyl('wood',x,y,z,.12,.09,3.4,{seg:6,col:LSP.woodDark});ARCH.cyl('slate',x,y+3.4,z,.12,.5,.35,{seg:10,col:LSP.blue,bottom:true});
 ARCH.cyl('glow',x,y+3.05,z,.16,.16,.34,{seg:8,col:0xfff0c8});}

// THE DRUM: red fired brick round hall with real cut-through round windows (transparent glass) & real walkable doorway cutouts!
function lsDrum(x,y,z,R,o){
 o=o||{};const st=(o.storey==null?4.5:o.storey),F=(o.floors==null?2:o.floors),H=F*st,yT=y+H,seg=(o.seg==null?36:o.seg),yg=o.yg==null?y-.5:o.yg;
 // Collect circular room doorways (`d.out`) + explicit `o.doors` ([{a, hw, v0, v1}])
 const cylHoles=[],plinthHoles=[];
 if(typeof LS!=='undefined'&&LS.ROOMS&&LS.ROOMS.list){
  for(const r of LS.ROOMS.list){
   // the rooms in the drum: its base room's doors out, and an upper storey's tunnel doors (the Assembly's thangka hall)
   if(!r.circle||Math.hypot(r.circle.x-x,r.circle.z-z)>1.5||r.y<y-1.5||r.y>y+H-1)continue;
   const atBase=Math.abs(r.y-y)<=1.5;
   for(const d of (r.doors||[])){
    if(d.inner||!(atBase?d.out:d.gap))continue;
    const ang=Math.atan2(d.z-z,d.x-x),dw=(d.w == null ? 2.0 : d.w),dh=Math.min(3.4,r.h-.3),v0=atBase?y:r.y;
    cylHoles.push({a:ang,hw:dw*.52,v0,v1:v0+dh,door:true,ry:r.y});
    if(atBase)plinthHoles.push({a:ang,hw:dw*.54,v0:r.y,v1:yg+(y-yg+1.2)});
   }
  }
 }
 (o.doors||[]).forEach(d=>{cylHoles.push({a:d.a,hw:d.hw,v0:d.v0,v1:d.v1,door:true,ry:d.v0});plinthHoles.push({a:d.a,hw:d.hw+.04,v0:d.v0,v1:yg+(y-yg+1.2)});});
 // Plan round windows per storey and add their apertures to `cylHoles`
 const winSpecs=[];
 for(let f=0;f<F;f++){
  if(f<((o.winFrom==null?0:o.winFrom)))continue;
  const yy=y+f*st,n=Math.max(4,Math.round(R*2*Math.PI/5.5)),r=Math.min(1,st*.17),yc=yy+st*.45;
  for(let i=0;i<n;i++){
   const a=(i+.5)/n*Math.PI*2;
   if(cylHoles.some(h=>h.door&&Math.abs(((a-h.a+Math.PI*3)%(Math.PI*2))-Math.PI)<(h.hw+r+.35)/R&&yc-r<h.v1+.3))continue;
   winSpecs.push({f,i,a,r,yc,rw:R*(1-.03*(f+.5)/F)});
   cylHoles.push({a,hw:r*.95,v0:yc-r*.95,v1:yc+r*.95});
  }
 }
 ARCH.cyl('ashlar',x,yg,z,R+.6,R+.4,y-yg+1.2,{seg,col:LSP.granite,top:false,holes:plinthHoles});
 /* no bottom cap: it was a disc over the whole drum 1 m above the hall's floor, wound down (unseen from the floor) but a
    collider at knee height across the hall and its doors in Godot (2026-12-07) */
 ARCH.cyl('brick',x,y+1,z,R,R*.97,H-1,{seg,col:0xf2ece6,top:false,bottom:false,holes:cylHoles});
 // Frame doorway reveals through the drum wall
 for(const dh of cylHoles){
  if(!dh.door)continue;
  const ca=Math.cos(dh.a),sa=Math.sin(dh.a),tx=-sa,tz=ca,dp=1.05;
  const P=(u,v,d)=>[x+ca*(R+d)+tx*u,v,z+sa*(R+d)+tz*u];
  ARCH.face('brick',P(-dh.hw,dh.ry,.45),P(-dh.hw,dh.ry,-dp),P(-dh.hw,dh.v1,-dp),P(-dh.hw,dh.v1,.45),[tx,0,tz],0xf2ece6);
  ARCH.face('brick',P(dh.hw,dh.ry,-dp),P(dh.hw,dh.ry,.45),P(dh.hw,dh.v1,.45),P(dh.hw,dh.v1,-dp),[-tx,0,-tz],0xf2ece6);
  ARCH.face('wood',P(-dh.hw,dh.v1,-dp),P(dh.hw,dh.v1,-dp),P(dh.hw,dh.v1,.45),P(-dh.hw,dh.v1,.45),[0,-1,0],LSP.woodDark);
  ARCH.face('paving',P(-dh.hw,dh.ry+.02,.55),P(dh.hw,dh.ry+.02,.55),P(dh.hw,dh.ry+.02,-dp),P(-dh.hw,dh.ry+.02,-dp),[0,1,0],LSP.granite);
 }
 for(let f=0;f<F-1;f++){const yy=y+f*st,rr=R*(1-.03*(f+1)/F);ARCH.ring('brick',x,yy+st-.3,z,rr,.22,.3,{seg,col:0xe0d4cc});}
 // Draw round relief-ringed windows with real transparent glass & inward ashlar reveals
 for(const ws of winSpecs){
  const {a,r,yc,rw}=ws,ca=Math.cos(a),sa=Math.sin(a),cx=x+ca*(rw+.04),cz=z+sa*(rw+.04),tx=-sa,tz=ca,N=12,revD=.92;
  LS_WINS.push([cx,yc-r*.88,cz,ca,sa,r*.88,r*1.76,1]);
  const P=(u,v,d)=>[cx+tx*u+ca*d,yc+v,cz+tz*u+sa*d];
  for(let k=0;k<N;k++){
   const t0=k/N*Math.PI*2,t1=(k+1)/N*Math.PI*2;
   const c0=Math.cos(t0),s0=Math.sin(t0),c1=Math.cos(t1),s1=Math.sin(t1);
   const qx0=Math.abs(c0)>=Math.abs(s0)?Math.sign(c0)*r:c0/Math.abs(s0)*r;
   const qy0=Math.abs(s0)>=Math.abs(c0)?Math.sign(s0)*r:s0/Math.abs(c0)*r;
   const qx1=Math.abs(c1)>=Math.abs(s1)?Math.sign(c1)*r:c1/Math.abs(s1)*r;
   const qy1=Math.abs(s1)>=Math.abs(c1)?Math.sign(s1)*r:s1/Math.abs(c1)*r;
   ARCH.face('brick',P(c0*r*.96,s0*r*.96,-.03),P(c1*r*.96,s1*r*.96,-.03),P(qx1,qy1,-.03),P(qx0,qy0,-.03),[ca,0,sa],0xf2ece6);
   ARCH.face('ashlar',P(c1*r*1.42,s1*r*1.42,.08),P(c0*r*1.42,s0*r*1.42,.08),P(c0*r*.94,s0*r*.94,.16),P(c1*r*.94,s1*r*.94,.16),[ca,0,sa],LSP.granite);
   const rIn=r*.94,nIn=[-tx*(c0+c1)*.5,-(s0+s1)*.5,-tz*(c0+c1)*.5];
   ARCH.face('ashlar',P(c0*rIn,s0*rIn,.16),P(c1*rIn,s1*rIn,.16),P(c1*rIn,s1*rIn,-revD),P(c0*rIn,s0*rIn,-revD),nIn,LSP.granite2);
   ARCH.tri('glass',P(0,0,-.04),P(c1*rIn,s1*rIn,-.04),P(c0*rIn,s0*rIn,-.04),ARCH.col(0xdcecf6),[ca,0,sa]);
  }
  ARCH.box('bronze',cx-ca*.03,yc-r*.9,cz-sa*.03,.05,r*1.8,.06,{ry:Math.atan2(-tz,tx),col:0x5a4630});
  ARCH.box('bronze',cx-ca*.03,yc-.025,cz-sa*.03,r*1.8,.05,.06,{ry:Math.atan2(-tz,tx),col:0x5a4630});
 }
 const re=R*.97+.12,gh=Math.min(1.6,st*.34);
 ARCH.bandRing('mosaic',x,yT-gh-.7,z,re,.62,{seg});
 ARCH.bandRing('glyph',x,yT-gh-.05,z,re,gh,{seg,asp:1.01,v0:.5,v1:.75});
 ARCH.ring('wood',x,yT-.3,z,re,.55,.3,{seg,col:LSP.woodDark});
 const Rt=re+.4;
 if(o.dome){ARCH.cyl('brick',x,yT,z,Rt,Rt,.5,{seg,col:0xf2ece6,bottom:true,botCol:LSP.woodDark});
  ARCH.dome('wall',x,yT+.5,z,Rt-.3,{seg:24,rows:8,col:0xe8e2d0,doubleSided:true});
  ARCH.cyl('glass',x,yT+.5,z,Rt-.25,Rt-.25,.01,{seg:24,a0:-1.9,a1:-1.2,top:false});
  ARCH.cyl('bronze',x,yT+Rt,z,.3,.3,.4,{seg:8,col:0xb08a48,bottom:true});return yT+Rt+.4;}
 const cone=o.cone==null?R*.8:o.cone,rl=o.lantern?Math.max(1,R*.22):0;
 ARCH.cyl('terra',x,yT,z,Rt+1.3,o.lantern?rl+.15:.15,cone,{seg,col:0xffffff,bottom:true,botCol:LSP.woodDark});
 // Interior timber cone soffit seen from below/inside
 ARCH.cyl('wood',x,yT-.04,z,R*.96,o.lantern?rl+.05:.12,cone-.06,{seg,col:LSP.woodDark,inside:true,top:false});
 if(!o.lantern){ARCH.dome('bronze',x,yT+cone,z,.32,{seg:10,rows:3,col:0xb08a48,k:1.2});return yT+cone+.4;}
 const yl=yT+cone,lh=Math.max(2.4,R*.2);ARCH.cyl('brick',x,yl-.2,z,rl+.25,rl+.25,.4,{seg:16,col:0xf2ece6,bottom:true});
 for(let i=0;i<8;i++){const a=i/8*Math.PI*2;ARCH.box('brick',x+Math.cos(a)*rl,yl+.2,z+Math.sin(a)*rl,.45,lh,.45,{ry:-a,col:0xf2ece6,bottom:true});
  const b=a+Math.PI/8;ARCH.box('glass',x+Math.cos(b)*(rl-.12),yl+.35,z+Math.sin(b)*(rl-.12),rl*.62,lh-.3,.05,{ry:-b+Math.PI/2,col:0xf6e6c8});}
 ARCH.cyl('brick',x,yl+.2+lh,z,rl+.4,rl+.4,.35,{seg:16,col:0xe0d4cc,bottom:true});
 ARCH.cyl('terra',x,yl+.55+lh,z,rl+.7,.08,rl*1.6,{seg:16,col:0xffffff,bottom:true,botCol:LSP.woodDark});
 const yb=yl+.55+lh+rl*1.6;ARCH.cyl('bronze',x,yb-.1,z,.08,.08,.5,{seg:6,col:0xb08a48});ARCH.dome('bronze',x,yb+.3,z,.42,{seg:10,rows:4,col:0xb08a48,k:1});
 ARCH.cyl('bronze',x,yb-.1,z,.12,.42,.4,{seg:10,col:0xb08a48,top:false,bottom:true});
 return yb+.8;
}

function lsParabolicBay(ax,az,bx,bz,y,h,o){o=o||{};const pw=(o.pier==null?.7:o.pier),L=Math.hypot(bx-ax,bz-az),tx=(bx-ax)/L,tz=(bz-az)/L,nx=tz,nz=-tx,dp=(o.depth==null?.6:o.depth);
 ARCH.box('brick',ax,y,az,pw,h,dp+.1,{ry:Math.atan2(-tz,tx),col:0xf2ece6,bottom:true});
 const spring=y+h*((o.spring==null?.42:o.spring)),top=y+h-.05,u0=pw/2,u1=L-pw/2,N=10,rise=(top-.45)-spring;
 const at=u=>{const t=(u-u0)/(u1-u0)*2-1;return spring+rise*(1-Math.pow(Math.abs(t),1.6));};
 for(let i=0;i<N;i++){const ua=u0+(u1-u0)*i/N,ub=u0+(u1-u0)*(i+1)/N,ya=at(ua),yb=at(ub);
  for(const s of [-1,1]){const P=(u,yy)=>[ax+tx*u+nx*s*dp/2,yy,az+tz*u+nz*s*dp/2];
   ARCH.face('brick',P(ua,ya),P(ub,yb),P(ub,top),P(ua,top),[nx*s,0,nz*s],0xf2ece6);}
  const S=(u,yy,s)=>[ax+tx*u+nx*s*dp/2,yy,az+tz*u+nz*s*dp/2];
  ARCH.face('wall',S(ua,ya,1),S(ub,yb,1),S(ub,yb,-1),S(ua,ya,-1),[0,-1,0],LSP.white2);}
 ARCH.box('brick',(ax+bx)/2,top,(az+bz)/2,L+.02,.24,dp+.24,{ry:Math.atan2(-tz,tx),col:0xe0d4cc,bottom:true});}

function lsWavyRoof(x,y,z,ax,az,amp,n,o){o=o||{};const N=n*8,thick=(o.thick==null?.5:o.thick),C=(o.col==null?0xe8e2d4:o.col),rise=(o.rise==null?1.2:o.rise);
 const rim=i=>{const a=i/N*Math.PI*2;return [x+Math.cos(a)*ax,y+amp*(.5+.5*Math.cos(a*n)),z+Math.sin(a)*az];};
 const cen=[x,y+amp+rise,z],botCen=[x,y+amp*.5-thick-.35,z];
 for(let i=0;i<N;i++){const p=rim(i),q=rim(i+1);
  ARCH.tri('wall',cen,q,p,ARCH.col(C));
  ARCH.quad('wall',[q[0],q[1]-thick,q[2]],[p[0],p[1]-thick,p[2]],p,q,0xd8d2c4);
  ARCH.tri('wood',botCen,[p[0],p[1]-thick,p[2]],[q[0],q[1]-thick,q[2]],ARCH.col(LSP.woodDark),[0,-1,0]);}}

function lsLouvre(x,y,z,R,w,amp,n){const N=n*6;for(let i=0;i<N;i++){const a=i/N*Math.PI*2,b=(i+1)/N*Math.PI*2,ya=y+amp*Math.sin(a*n),yb=y+amp*Math.sin(b*n);
  const P=(t,r,yy)=>[x+Math.cos(t)*r,yy,z+Math.sin(t)*r];
  ARCH.face('wall',P(a,R,ya),P(b,R,yb),P(b,R+w,yb),P(a,R+w,ya),[0,1,0],0xe8e2d4);
  ARCH.face('wall',P(a,R+w,ya-.18),P(b,R+w,yb-.18),P(b,R,yb-.18),P(a,R,ya-.18),[0,-1,0],0xc8c2b4);
  ARCH.face('brick',P(b,R+w,yb-.18),P(a,R+w,ya-.18),P(a,R+w,ya),P(b,R+w,yb),[Math.cos((a+b)/2),0,Math.sin((a+b)/2)],0xf2ece6);}}
