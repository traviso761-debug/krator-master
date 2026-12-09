// ================================================================= THE SANCTUM — the drawing (records in, geometry out)
// buildSanctum registers every record of SANCTUM.plan (8ar0) in core/tags (the arcology a building; its podium, gates,
// atria, stalk, the solid and its three star tiers, their terraces, wells, garden, towers and pinnacles parts; the faces and ancestors props; the trees flora), then draws it.
// Nothing here decides where a thing goes. The shell is quads written into one buffer per material with UVs in metres
// (the Podium's pattern: targets/podium 8aq3), so the structure is a handful of draw calls; the small things are kit
// instances. The materials and the head kit are the Podium's (8aq2-podium-skins.js, read in place: build.py
// TARGET_READS): the onyx lancets in bronze tracery of the Heirs' walls (MAT.snWallK), lit alabaster, bronze, white.
// The heads and the atria's ancestors are the Eternian kit's CAST ones (2026-12-08; kits/eternian/heads/HEADS.md:
// MakeHuman heads and deco-robed statues, 42b and 43b read in place before the generator's callers run), so
// etHeadParams gives a cast head and etFigureGeo a cast statue here without a line of this file naming them.
const SCN_SITE={};
/* the solid's underside and the eaves: a downward face sees only the ground's colour in the hemisphere light, so it is
   lit a little through the concrete's own map (Hexahedron's soffits), and dimmed at night */
MAT.scnSoff=new THREE.MeshStandardMaterial({map:TEX.concrete,roughnessMap:TEX.concreteRM,color:0xc4beb2,emissive:0x6a665e,emissiveMap:TEX.concrete,roughness:1,metalness:0,side:DS});
kdef('scnFigure',snGeoOf(etFigureGeo({pose:'stand',seed:KRAND.hash(0x5a9c7,201)}),0),MAT.snMetal);   /* the atria's ancestors */

function buildSanctum(scene,gx,gz,d){reseed(12200+d);return scnDraw(scene,gx,gz,SANCTUM.plan({seed:12200}));}

// ---- core/tags: one record per placed thing, before anything is drawn -------------------------------------------
function scnTag(P,gx,gz){const T=KTAGS.sanctum||(KTAGS.sanctum=KTAGS.create({build:'ancients-sanctum'}));
 const W=a=>[a[0]+gx,a[1],a[2]+gz],D=SANCTUM.DIM,ET='eternian',st='kept';
 const B=T.add({id:P.id,'class':'building',kind:'arcology',key:'ancients:sanctum',name:'The Sanctum',at:[gx,0,gz],r:D.RP,
  h:D.YS1+D.TOWER.h+D.TOWER.roof,tags:{culture:'ancient',types:['civic','religious'],state:'intact',style:st,tier:'court',landmark:true}});
 const part=(r,kind,at,o)=>T.child(B.id,Object.assign({'class':'part',kind:kind,key:r.id,name:r.name||null,at:W(at),tags:{style:st}},o||{}));
 part(P.podium,'podium',[0,0,0],{r:D.RP,h:D.YP});
 for(const g of P.gates)part(g,'gate',[g.r*Math.cos(g.th),0,g.r*Math.sin(g.th)],{size:[2*g.R,g.depth,g.R*Math.sqrt(3)]});
 for(const a of P.atria)part(a,'court',[a.c[0],0,a.c[1]],{r:a.R,h:D.YP});
 for(const a of P.courts)part(a,'garden-court',[a.c[0],0,a.c[1]],{r:a.R,h:D.YP});
 for(const M of P.ministries){const T=M.tiers,top=T[T.length-1].y1;
  part(M,'ministry',[M.c[0],D.YP,M.c[1]],{r:T[0].R0,h:top-D.YP+M.roof,tags:{style:st,types:['civic'],culture:ET}});}
 part(P.stalk,'stalk',[0,P.stalk.y0,0],{r:P.stalk.R,h:P.stalk.y1-P.stalk.y0});
 part(P.solid,'solid',[0,P.solid.y0,0],{r:P.solid.R,h:P.solid.y1-P.solid.y0});
 for(const t of P.tiers)part(t,'tier',[0,t.y0,0],{r:t.R,h:t.y1-t.y0,tags:{style:st,plan:'star'}});
 for(const t of P.terraces)part(t,'terrace',[0,t.y,0],{r:D.RS});
 for(const w of P.wells)part(w,'lightwell',[w.c[0],D.YS0,w.c[1]],{r:w.R,h:D.YS1-D.YS0});
 part(P.garden,'garden',[0,P.garden.y,0],{r:D.RS});
 part(P.tower,'tower',[0,P.tower.y0,0],{r:P.tower.R0,h:P.tower.h+P.tower.roof});
 for(const c of P.corners.concat(P.pinnacles))part(c,'tower',[c.c[0],c.y0,c.c[1]],{r:c.R0,h:c.h+c.roof});
 for(const a of P.add){const at=W(a.at);
  if(a.kind==='head'||a.kind==='figure')T.child(B.id,{'class':'prop',kind:a.kind==='head'?'head':'statue',key:a.id,at:at,h:a.h,
   tags:{types:['statue'],finish:a.metal,variant:'closed-eyes',culture:ET}});
  else if(a.kind==='tree')T.child(B.id,{'class':'flora',kind:'tree',key:a.id,at:at,h:a.h,tags:a.formal?{style:'formal'}:{}});
  else if(a.kind==='banner')T.child(B.id,{'class':'prop',kind:'banner',key:a.id,at:at,tags:{culture:ET}});}
 return B;}

function scnDraw(scene,gx,gz,P){KOFF=[gx,0,gz];
 /* a 430 m figure wants a camera a kilometre and more off: the far plane and the sky's underside as the Podium sets them */
 if(typeof camera!=='undefined'&&camera.far<30000){camera.far=30000;camera.updateProjectionMatrix();}
 if(typeof sky!=='undefined')sky.renderOrder=-1;
 const G=new THREE.Group();G.position.set(gx,0,gz);scene.add(G);
 const D=SANCTUM.DIM,C=Math.cos,S=Math.sin,K30=Math.cos(Math.PI/6);
 scnTag(P,gx,gz);
 REGISTER({name:'The Sanctum',x:0,z:0,r:D.RP,h:D.YS1+D.TOWER.h+D.TOWER.roof});
 REGISTER({name:'The Sanctum — the podium and its six gates',x:0,z:0,r:D.RP,y:0,h:D.YP});
 REGISTER({name:'The Sanctum — the solid',x:0,z:0,r:D.RS,y:D.YS0,h:D.YS1-D.YS0});
 REGISTER({name:'The Sanctum — the roof garden and the towers',x:0,z:0,r:D.RS,y:D.YS1,h:D.TOWER.h+D.TOWER.roof});

 // ---- the merge lists: a quad (or a triangle, its last point repeated) into one buffer per material ---------------
 const ACC={};
 const Q=(key,p,uv,n)=>{const A=ACC[key]||(ACC[key]={P:[],N:[],U:[],I:[],n:0});const a=p[0],b=p[1],c=p[2],e=p[3];
  const ux=c[0]-a[0],uy=c[1]-a[1],uz=c[2]-a[2],vx=e[0]-b[0],vy=e[1]-b[1],vz=e[2]-b[2];
  let fx=uy*vz-uz*vy,fy=uz*vx-ux*vz,fz=ux*vy-uy*vx;
  if(n&&fx*n[0]+fy*n[1]+fz*n[2]<0){p=[p[0],p[3],p[2],p[1]];uv=[uv[0],uv[3],uv[2],uv[1]];fx=-fx;fy=-fy;fz=-fz;}
  const fl=Math.hypot(fx,fy,fz)||1;fx/=fl;fy/=fl;fz/=fl;
  for(let k=0;k<4;k++){const q=p[k];A.P.push(q[0],q[1],q[2]);A.N.push(fx,fy,fz);A.U.push(uv[k][0],uv[k][1]);}
  const m=A.n;A.I.push(m,m+1,m+2,m,m+2,m+3);A.n+=4;};
 /* a horizontal convex polygon [[x, z]] at y facing up (n > 0) or down: a fan, UVs in plan metres */
 const HP=(key,pts,y,up,tile)=>{const p0=pts[0];for(let i=1;i<pts.length-1;i++){const t=[p0,pts[i],pts[i+1],pts[i+1]].map(q=>[q[0],y,q[1]]);
  Q(key,t,t.map(q=>[q[0]/tile,q[2]/tile]),[0,up?1:-1,0]);}};
 /* a vertical quad from a to b ([x, z]) between y0 and y1 facing n, UVs in metres from u0 along it */
 const WQ=(key,a,b,y0,y1,n,tu,tv,u0)=>{const L=Math.hypot(b[0]-a[0],b[1]-a[1]);u0=u0||0;
  Q(key,[[a[0],y0,a[1]],[b[0],y0,b[1]],[b[0],y1,b[1]],[a[0],y1,a[1]]],[[u0/tu,y0/tv],[(u0+L)/tu,y0/tv],[(u0+L)/tu,y1/tv],[u0/tu,y1/tv]],n);};
 /* a polygon in a vertical plane: (v, y) points in the frame (origin o [x, z], along t, facing n), a fan */
 const VP=(key,pts,o,t,n,off,tile)=>{const W3=q=>[o[0]+t[0]*q[0]+n[0]*off,q[1],o[1]+t[1]*q[0]+n[2]*off];const p0=pts[0];
  for(let i=1;i<pts.length-1;i++){const t4=[p0,pts[i],pts[i+1],pts[i+1]];Q(key,t4.map(W3),t4.map(q=>[q[0]/tile,q[1]/tile]),n);}};
 const MK={WALL:MAT.snWallK,POD:MAT.snPodK,ONYX:MAT.snOnyx,ALAB:MAT.snAlab,WHITE:MAT.snWhite,PAVE:MAT.snPave,LAWN:MAT.snLawn,
  WATER:MAT.snWater,BRONZE:MAT.snBronze,SOFF:MAT.scnSoff,GUN:MAT.snGun,STONE:MAT.snStone};
 const WT=24,WV=20;   /* the Heirs' wall skin: a 24 m tile of four bays, four storeys on its 16 m stretched to the 5 m storey */
 const WHT=new THREE.Color(0xe8e3d8),BRZ=new THREE.Color(SANCTUM.METAL.bronze),GLD=new THREE.Color(SANCTUM.METAL.gold);
 const frame=th=>({u:[C(th),S(th)],v:[-S(th),C(th)]});
 const at=(F,u,v)=>[F.u[0]*u+F.v[0]*v,F.u[1]*u+F.v[1]*v];
 /* the gate's hexagon in a wall's plane, (v, y): flat on the ground, 2R wide, R*sqrt(3) tall */
 const gateHex=R=>{const a=R*K30;return [[-R,a],[-R/2,0],[R/2,0],[R,a],[R/2,2*a],[-R/2,2*a]];};
 /* a gate's frame: two hexagonal rings of bars round the opening, gold inside and white stone outside, proud of the
    wall at u (facing s along F.u) */
 const BX=new THREE.Vector3(),BY=new THREE.Vector3(),BZ=new THREE.Vector3(),BM=new THREE.Matrix4();
 const gateFrame=(F,u,R,s)=>{const n=[F.u[0]*s,0,F.u[1]*s];BZ.set(n[0],0,n[2]);
  for(const [Rr,th,col,dep] of [[R+.7,1.4,GLD,1.0],[R+2.3,1.8,WHT,.7]]){const h=gateHex(Rr);
   for(let i=0;i<6;i++){const p=h[i],q=h[(i+1)%6],L=Math.hypot(q[0]-p[0],q[1]-p[1]),dv=(q[0]-p[0])/L,dy=(q[1]-p[1])/L,dp=dep+(i%2)*.08;
    BX.set(F.v[0]*dv,dy,F.v[1]*dv);BY.crossVectors(BZ,BX);BM.makeBasis(BX,BY,BZ);
    const m=at(F,u,(p[0]+q[0])/2),c=[m[0]+n[0]*dp/2,(p[1]+q[1])/2,m[1]+n[2]*dp/2];
    if(i===1)continue;   /* no bar across the threshold */
    kput('snBox',c,new THREE.Quaternion().setFromRotationMatrix(BM),[L+th,th,dp],col);}}};
 /* a wall from v0 to v1 at u in frame F, y0 to y1, facing +u (s = 1) or -u, with a gate hexagon of corner radius R
    cut in its middle (R 0: none) */
 const wallWithGate=(key,F,u,v0,v1,y0,y1,R,s,tu,tv)=>{const n=[F.u[0]*s,0,F.u[1]*s],o=at(F,u,0),t=F.v;
  if(!R){VP(key,[[v0,y0],[v1,y0],[v1,y1],[v0,y1]],o,t,n,0,tu);return;}
  const h=gateHex(R),a=R*K30;
  VP(key,[[v0,y0],[-R,y0],[-R,y1],[v0,y1]],o,t,n,0,tu);VP(key,[[R,y0],[v1,y0],[v1,y1],[R,y1]],o,t,n,0,tu);
  VP(key,[[-R,a],[-R/2,2*a],[-R/2,y1],[-R,y1]],o,t,n,0,tu);VP(key,[[-R/2,2*a],[R/2,2*a],[R/2,y1],[-R/2,y1]],o,t,n,0,tu);
  VP(key,[[R/2,2*a],[R,a],[R,y1],[R/2,y1]],o,t,n,0,tu);
  VP(key,[[-R,y0],[-R/2,y0],[-R,a]],o,t,n,0,tu);VP(key,[[R/2,y0],[R,y0],[R,a]],o,t,n,0,tu);};
 /* the walls of a hexagonal hole (an atrium, a well), facing in, between y0 and y1; face 0 (toward th) may carry a gate */
 const holeWalls=(key,c,R,th,y0,y1,gate)=>{const ap=R*K30;
  for(let j=0;j<6;j++){const F=frame(th+j*Math.PI/3),base=[c[0],c[1]];
   const W=(v,y)=>[base[0]+F.u[0]*ap+F.v[0]*v,y,base[1]+F.u[1]*ap+F.v[1]*v];
   if(j===0&&gate){const n=[-F.u[0],0,-F.u[1]],o2=[base[0]+F.u[0]*ap,base[1]+F.u[1]*ap];
    const h=gateHex(gate),a=gate*K30,pts=[[[-R/2,y0],[-gate,y0],[-gate,y1],[-R/2,y1]],[[gate,y0],[R/2,y0],[R/2,y1],[gate,y1]],
     [[-gate,a],[-gate/2,2*a],[-gate/2,y1],[-gate,y1]],[[-gate/2,2*a],[gate/2,2*a],[gate/2,y1],[-gate/2,y1]],[[gate/2,2*a],[gate,a],[gate,y1],[gate/2,y1]],
     [[-gate,y0],[-gate/2,y0],[-gate,a]],[[gate/2,y0],[gate,y0],[gate,a]]];
    for(const q of pts)VP(key,q,o2,F.v,n,0,WT);continue;}
   Q(key,[W(-R/2,y0),W(R/2,y0),W(R/2,y1),W(-R/2,y1)],[[0,y0/WV],[R/WT,y0/WV],[R/WT,y1/WV],[0,y1/WV]],[-F.u[0],0,-F.u[1]]);}};
 /* an edge's outward normal [nx, 0, nz] from a centre c, and its length */
 const edgeN=(a,b,c)=>{const L=Math.hypot(b[0]-a[0],b[1]-a[1])||1;let nx=(b[1]-a[1])/L,nz=-(b[0]-a[0])/L;
  if(nx*(a[0]+b[0]-2*c[0])+nz*(a[1]+b[1]-2*c[1])<0){nx=-nx;nz=-nz;}return [nx,0,nz,L];};
 /* a polygon that sees all of itself from c (a star, a hexagon), flat at y: a fan from c */
 const SF=(key,c,pts,y,up,tile)=>{for(let i=0;i<pts.length;i++){const a=pts[i],b=pts[(i+1)%pts.length],t=[[c[0],y,c[1]],[a[0],y,a[1]],[b[0],y,b[1]],[b[0],y,b[1]]];
  Q(key,t,t.map(q=>[q[0]/tile,q[2]/tile]),[0,up?1:-1,0]);}};
 /* the flat ring between two outlines of as many points, at y facing up */
 const RING=(key,out,inn,y,tile)=>{for(let i=0;i<out.length;i++){const k=(i+1)%out.length,t=[out[i],out[k],inn[k],inn[i]].map(q=>[q[0],y,q[1]]);
  Q(key,t,t.map(q=>[q[0]/tile,q[2]/tile]),[0,1,0]);}};
 /* a parapet of boxes along an outline's edges, every other one a little taller so no two share a top where they cross */
 const polyParapet=(pts,c,y,inset)=>{for(let i=0;i<pts.length;i++){const a=pts[i],b=pts[(i+1)%pts.length],n=edgeN(a,b,c),h=i%2?1.2:1.32;if(n[3]<.5)continue;
  kput('snBox',[(a[0]+b[0])/2-n[0]*inset,y+h/2,(a[1]+b[1])/2-n[2]*inset],qFacing(n),[n[3]+.05,h,.5],WHT);}};
 /* a balcony band of boxes along an outline's edges at y, d deep, every other one a hair lower (the valleys' ends cross) */
 const polyBand=(pts,c,y,d)=>{for(let i=0;i<pts.length;i++){const a=pts[i],b=pts[(i+1)%pts.length],n=edgeN(a,b,c),o=d/2-.3;
  kput('snBox',[(a[0]+b[0])/2+n[0]*o,y-.35-(i%2)*.05,(a[1]+b[1])/2+n[2]*o],qFacing(n),[n[3]*.96,.7,d],WHT);}};
 /* a star tower: a twelve-faced frustum from R0 at y0 to R1 at y1, its points on a0 + 60k and its valleys at q of
    them, then its roof: twelve folded planes of bronze to the apex over an eave */
 const starTower=(c,R0,R1,y0,y1,roof,ov,a0,q)=>{const p0=SANCTUM.star12(c[0],c[1],R0,a0,q),p1=SANCTUM.star12(c[0],c[1],R1,a0,q);let u=0;
  for(let j=0;j<12;j++){const k=(j+1)%12,a=p0[j],b=p0[k],a1=p1[j],b1=p1[k],n=edgeN(a,b,c),L0=n[3],L1=Math.hypot(b1[0]-a1[0],b1[1]-a1[1]);
   Q('WALL',[[a[0],y0,a[1]],[b[0],y0,b[1]],[b1[0],y1,b1[1]],[a1[0],y1,a1[1]]],[[u/WT,y0/WV],[(u+L0)/WT,y0/WV],[(u+(L0+L1)/2)/WT,y1/WV],[(u+(L0-L1)/2)/WT,y1/WV]],n);u+=L0;}
  if(!roof)return;const e=SANCTUM.star12(c[0],c[1],R1+ov,a0,q),yr=y1+roof;
  for(let j=0;j<12;j++){const a=e[j],b=e[(j+1)%12],n=edgeN(a,b,c);
   Q('BRONZE',[[a[0],y1,a[1]],[b[0],y1,b[1]],[c[0],yr,c[1]],[c[0],yr,c[1]]],[[0,0],[n[3]/6,0],[n[3]/12,roof/6],[n[3]/12,roof/6]],[n[0],.6,n[2]]);}
  SF('SOFF',c,e,y1,false,8);
  kput('snCyl',[c[0],y1+roof-1,c[1]],null,[.4+R1*.03,roof*.35+4,.4+R1*.03],BRZ);};
 /* a horizontal polygon with holes ([[x, z]] each), triangulated exactly (the earcut in three.js): the podium roof */
 const HPH=(key,outer,holes,y,tile,down)=>{const V2=a=>a.map(q=>new THREE.Vector2(q[0],q[1]));
  const tris=THREE.ShapeUtils.triangulateShape(V2(outer),holes.map(V2)),all=outer.concat(...holes);
  for(const t of tris){const pts=[all[t[0]],all[t[1]],all[t[2]],all[t[2]]].map(q=>[q[0],y,q[1]]);Q(key,pts,pts.map(q=>[q[0]/tile,q[2]/tile]),[0,down?-1:1,0]);}};
 /* a parapet of boxes round a hexagon, every other face a little taller, so no two share a top where they cross */
 const hexParapet=(c,R,th,y,inside)=>{for(let j=0;j<6;j++){const F=frame(th+j*Math.PI/3),ap=R*K30,o=inside?-.3:.3,h=j%2?1.2:1.32;
  kput('snBox',[c[0]+F.u[0]*(ap+o),y+h/2,c[1]+F.u[1]*(ap+o)],qFacing([F.u[0],0,F.u[1]]),[R+.6,h,.6],WHT);}};
 const FL=D.FLOOR;

 // ---- the apron and the avenue to the front gate ----------------------------------------------------------------------
 {const hp=SANCTUM.hex(0,0,D.RP,0),ha=SANCTUM.hex(0,0,D.RP+40,0);
  for(let j=0;j<6;j++){const k=(j+1)%6,t=[hp[j],hp[k],ha[k],ha[j]].map(q=>[q[0],FL,q[1]]);Q('PAVE',t,t.map(q=>[q[0]/8,q[2]/8]),[0,1,0]);
   const m=Math.PI/3*j+Math.PI/6;WQ('STONE',ha[j],ha[k],0,FL,[C(m),0,S(m)],8,8);}
  const F=frame(Math.PI/2),apA=(D.RP+40)*K30,AV=[[apA,-22],[apA+260,-22],[apA+260,22],[apA,22]].map(q=>at(F,q[0],q[1]));
  HP('PAVE',AV,FL,true,8);WQ('STONE',AV[0],AV[1],0,FL,[1,0,0],8,8);WQ('STONE',AV[2],AV[3],0,FL,[-1,0,0],8,8);WQ('STONE',AV[1],AV[2],0,FL,[0,0,1],8,8);}

 // ---- the podium: six faces with their gates, the passages, the atria, the roof -------------------------------------
 const apP=D.RP*K30;
 for(const g of P.gates){const F=frame(g.th);
  wallWithGate('WALL',F,apP,-D.RP/2,D.RP/2,0,D.YP,g.R,1,WT,WV);gateFrame(F,apP,g.R,1);
  gateFrame(F,D.ATC+D.ATR*K30,g.R,-1);   /* and on the atrium's side */
  /* the passage: the gate's hexagon carried through to the atrium, lined in onyx, paved */
  const h=gateHex(g.R),a=D.ATC+D.ATR*K30;
  for(let i=0;i<6;i++){const p=h[i],q=h[(i+1)%6],mid=[(p[0]+q[0])/2,(p[1]+q[1])/2],n0=[-mid[0],g.R*K30-mid[1]];
   const P3=(u,w)=>{const xz=at(F,u,w[0]);return [xz[0],w[1],xz[1]];},nn=[F.v[0]*n0[0],n0[1],F.v[1]*n0[0]];
   const L=Math.hypot(q[0]-p[0],q[1]-p[1]);
   if(i===1){const w=g.R/2+FL*(g.R/2)/(g.R*K30);   /* the floor at FL meets the sloping sides */
    Q('PAVE',[P3(a,[-w,FL]),P3(a,[w,FL]),P3(apP,[w,FL]),P3(apP,[-w,FL])],[[0,0],[2*w/4,0],[2*w/4,(apP-a)/4],[0,(apP-a)/4]],[0,1,0]);
    VP('STONE',[[-g.R/2,0],[g.R/2,0],[w,FL],[-w,FL]],at(F,apP,0),F.v,[F.u[0],0,F.u[1]],0,4);continue;}
   Q('ONYX',[P3(a,p),P3(a,q),P3(apP,q),P3(apP,p)],[[0,0],[L/4,0],[L/4,(apP-a)/4],[0,(apP-a)/4]],nn);}
  kput('snBox',[F.u[0]*(apP-.3),D.YP+.75,F.u[1]*(apP-.3)],qFacing([F.u[0],0,F.u[1]]),[D.RP-1.6,1.5,.6],WHT);}
 for(const q of SANCTUM.hex(0,0,D.RP-1.1,0))kput('snBox',[q[0],D.YP+1.2,q[1]],qEuler(0,Math.atan2(q[0],q[1]),0),[2.4,2.4,2.4],WHT);
 for(const A of P.atria){holeWalls('WALL',A.c,A.R,A.th,0,D.YP,D.GATE);
  HP('PAVE',SANCTUM.hex(A.c[0],A.c[1],A.R,A.th+Math.PI/6),FL,true,6);
  HP('WATER',SANCTUM.hex(A.c[0],A.c[1],A.pool,A.th+Math.PI/6),FL+.5,true,10);
  for(let j=0;j<6;j++){const F=frame(A.th+j*Math.PI/3),ap=A.pool*K30,h=j%2?.8:.86;
   kput('snBox',[A.c[0]+F.u[0]*(ap+.3),FL+h/2,A.c[1]+F.u[1]*(ap+.3)],qFacing([F.u[0],0,F.u[1]]),[A.pool+.6,h,.6],WHT);}
  hexParapet(A.c,A.R,A.th,D.YP,true);
  kput('snBox',[A.c[0],FL+1.2,A.c[1]],qFacing([C(A.th),0,S(A.th)]),[5,2.4,5],WHT);}
 /* the garden courts: walled hexagons open to the sky, lawn at the floor */
 for(const A of P.courts){holeWalls('WALL',A.c,A.R,A.th,0,D.YP,0);HP('LAWN',SANCTUM.hex(A.c[0],A.c[1],A.R,A.th+Math.PI/6),FL,true,6);hexParapet(A.c,A.R,A.th,D.YP,true);}
 /* the podium roof: the hexagon less the atria and the courts, exactly */
 HPH('PAVE',SANCTUM.hex(0,0,D.RP,0),P.atria.concat(P.courts).map(A=>SANCTUM.hex(A.c[0],A.c[1],A.R,A.th+Math.PI/6).reverse()),D.YP,8);
 /* the Six Ministries: stars of two tapering tiers, a point outward, a ledge and its parapet between, balcony
    bands, a folded bronze roof */
 for(const M of P.ministries){const a0=M.th,st=r=>SANCTUM.star12(M.c[0],M.c[1],r,a0,M.q);
  M.tiers.forEach((T,i)=>{const last=i===M.tiers.length-1;starTower(M.c,T.R0,T.R1,T.y0,T.y1,last?M.roof:0,last?M.ov:0,a0,M.q);
   for(let y=T.y0+24;y<T.y1-6;y+=24)polyBand(st(T.R0+(T.R1-T.R0)*(y-T.y0)/(T.y1-T.y0)),M.c,y,2.4);
   if(!last){SF('PAVE',M.c,st(T.R1),T.y1,true,6);polyParapet(st(T.R1),M.c,T.y1,.3);}});}

 // ---- the stalk: a star, flaring into the star corbel that carries the solid ----------------------------------------
 {const K=P.stalk,p=SANCTUM.star12(0,0,K.R,K.a0,K.q),e=SANCTUM.star12(0,0,K.cap.R,K.a0,K.q);let u=0;
  for(let j=0;j<12;j++){const a=p[j],b=p[(j+1)%12],a1=e[j],b1=e[(j+1)%12],n=edgeN(a,b,[0,0]),L=n[3];
   WQ('WALL',a,b,K.y0,K.cap.y0,n,WT,WV,u);u+=L;
   Q('SOFF',[[a[0],K.cap.y0,a[1]],[b[0],K.cap.y0,b[1]],[b1[0],K.y1,b1[1]],[a1[0],K.y1,a1[1]]],[[0,0],[L/8,0],[L/8,4],[0,4]],[n[0],-.8,n[2]]);
   if(j%2===0)kput('snBar',[a[0],(K.cap.y0+K.y0)/2,a[1]],qFacing([a[0],0,a[1]]),[1.1,K.cap.y0-K.y0,1.1],BRZ);}}   /* a bronze arris on each point */

 // ---- the solid: three star tiers; every face from its record: the long walls, the lit prows on the points, the lit
 //      seams in the valleys; the bands and windows on the walls; the terraces; the wells; the underside and the roof ----
 {let fu=0;const O=[0,0];
  for(const f of P.faces){const n=[f.n[0],0,f.n[1]],t=[(f.b[0]-f.a[0])/f.L,(f.b[1]-f.a[1])/f.L],m=[(f.a[0]+f.b[0])/2,(f.a[1]+f.b[1])/2];
   if(f.kind==='wall'){WQ('WALL',f.a,f.b,f.y0,f.y1,n,WT,WV,fu);fu+=f.L;continue;}
   if(f.kind==='prow'){   /* bronze, a strip of lit alabaster up its middle, a bar at every band */
    WQ('BRONZE',f.a,f.b,f.y0,f.y1,n,6,6);const w=f.L*.3;
    VP('ALAB',[[-w,f.y0+3],[w,f.y0+3],[w,f.y1-4],[-w,f.y1-4]],m,t,n,.2,4);
    for(let y=f.y0+D.BAND;y<f.y1-1;y+=D.BAND)kput('snBar',[m[0]+n[0]*.5,y,m[1]+n[2]*.5],qFacing(n),[f.L+.6,1.1,1],BRZ);
    continue;}
   /* a seam: lit alabaster the whole height between bronze jambs, a bar at every band */
   WQ('ALAB',f.a,f.b,f.y0,f.y1,n,4,4);
   for(let y=f.y0+D.BAND;y<f.y1-1;y+=D.BAND)kput('snBar',[m[0]+n[0]*.3,y,m[1]+n[2]*.3],qFacing(n),[f.L,.9,.6],BRZ);
   for(const sg of [-1,1])kput('snBar',[m[0]+t[0]*sg*(f.L/2-.3)+n[0]*.25,(f.y0+f.y1)/2,m[1]+t[1]*sg*(f.L/2-.3)+n[2]*.25],qFacing(n),[.6,f.y1-f.y0,.5],BRZ);}
  for(const T of P.tiers)polyParapet(T.pts,O,T.y1,.3);
  for(const Tc of P.terraces){const mid=Tc.outer.map((q,i)=>[(q[0]+Tc.inner[i][0])/2,(q[1]+Tc.inner[i][1])/2]);
   RING('PAVE',Tc.outer,mid,Tc.y,6);RING('LAWN',mid,Tc.inner,Tc.y,8);}}
 for(const B of P.bands){const f=P.faces[B.face],n=[f.n[0],0,f.n[1]],mx=(f.a[0]+f.b[0])/2,mz=(f.a[1]+f.b[1])/2,o=B.depth/2-.3,e=B.depth-.12;
  kput('snBox',[mx+n[0]*o,B.y-.4,mz+n[2]*o],qFacing(n),[f.L,.8,B.depth],WHT);
  kput('snBox',[mx+n[0]*e,B.y+.55,mz+n[2]*e],qFacing(n),[f.L,1.1,.2],BRZ);}
 for(const Wr of P.windows){const f=P.faces[Wr.face],n=[f.n[0],0,f.n[1]],t=[(f.b[0]-f.a[0])/f.L,(f.b[1]-f.a[1])/f.L],sp=f.L/Wr.n,w=Wr.w,ys=Wr.y+Wr.h-w*K30;
  const on=(v,o)=>[f.a[0]+t[0]*v+n[0]*o,f.a[1]+t[1]*v+n[2]*o];
  for(let i=0;i<Wr.n;i++){const v=sp*(i+.5),pts=[[v-w/2,Wr.y],[v+w/2,Wr.y],[v+w/2,ys]];
   for(let k=1;k<=6;k++){const a=k/6*Math.PI/3;pts.push([v-w/2+w*C(a),ys+w*S(a)]);}
   for(let k=1;k<6;k++){const a=Math.PI*2/3+k/6*Math.PI/3;pts.push([v+w/2+w*C(a),ys+w*S(a)]);}
   pts.push([v-w/2,ys]);
   VP('GUN',pts.map(q=>[v+(q[0]-v)*1.1,Wr.y+(q[1]-Wr.y)*1.03-.5]),f.a,t,n,.08,4);   /* the dark reveal round it */
   VP('ONYX',pts,f.a,t,n,.15,4);
   const p=on(v,.3);
   kput('snBar',[p[0],Wr.y+Wr.h/2,p[1]],qFacing(n),[.45,Wr.h,.35],BRZ);
   kput('snBar',[p[0],ys,p[1]],qFacing(n),[w,.45,.42],BRZ);
   for(const sg of [-1,1]){const q=on(v+sg*(w/2+.3),.3);kput('snBar',[q[0],Wr.y+(ys-Wr.y)/2,q[1]],qFacing(n),[.6,ys-Wr.y,.4],BRZ);}}}
 for(const Wl of P.wells){holeWalls('WALL',Wl.c,Wl.R,Wl.th,D.YS0,D.YS1,0);
  hexParapet(Wl.c,Wl.R,Wl.th,D.YS1,false);}
 {const holes=()=>P.wells.map(W=>SANCTUM.hex(W.c[0],W.c[1],W.R,W.th+Math.PI/6).reverse());
  HPH('SOFF',P.tiers[0].pts,holes(),D.YS0,8,true);HPH('LAWN',P.tiers[P.tiers.length-1].pts,holes(),D.YS1,8);}
 {const ring=36,r0=D.TOWER.R0+12,r1=D.TOWER.R0+24;
  for(let i=0;i<ring;i++){const a=i/ring*TAU,b=(i+1)/ring*TAU,t=[[r0*C(a),D.YS1+.06,r0*S(a)],[r1*C(a),D.YS1+.06,r1*S(a)],[r1*C(b),D.YS1+.06,r1*S(b)],[r0*C(b),D.YS1+.06,r0*S(b)]];
   Q('PAVE',t,t.map(q=>[q[0]/6,q[2]/6]),[0,1,0]);}
  for(const c of P.corners){const F=frame(c.th),e=c.r-c.R0-2;HP('PAVE',[[r1-1,-6],[e,-6],[e,6],[r1-1,6]].map(q=>at(F,q[0],q[1])),D.YS1+.07,true,6);}}
 /* the spire's two stars (a ledge between), a tower on each point of the roof, a pinnacle on each of the upper terrace */
 P.tower.tiers.forEach((T,i)=>{const last=i===P.tower.tiers.length-1;starTower([0,0],T.R0,T.R1,T.y0,T.y1,last?P.tower.roof:0,last?P.tower.ov:0,T.a0,P.tower.q);
  if(!last){const lid=SANCTUM.star12(0,0,T.R1,T.a0,P.tower.q);SF('PAVE',[0,0],lid,T.y1,true,6);polyParapet(lid,[0,0],T.y1,.3);}});
 for(const c of P.corners.concat(P.pinnacles))starTower(c.c,c.R0,c.R1,c.y0,c.y0+c.h,c.roof,c.ov,c.th,c.q);

 // ---- the dressing, from the records ---------------------------------------------------------------------------------
 const leafC=(u,f)=>new THREE.Color().setHSL(f?.30:.22+u*.1,f?.32:.38,f?.20:.26+u*.06);
 const H=a=>KRAND.unit(KRAND.child(P.seed,a.id));
 for(const a of P.add){const k=a.kind;
  if(k==='head'){const h=a.h;let y=a.at[1];
   if(a.plinth){kput('snBox',[a.at[0],y+a.plinth/2,a.at[2]],qFacing(a.face),[h*.62,a.plinth,h*.62],WHT);y+=a.plinth;}
   kput('snHead'+(KRAND.child(P.seed,a.id)%SN_HEADS),[a.at[0],y,a.at[2]],qFacing(a.face),[h*.84,h,h*.92],new THREE.Color(a.color));}
  else if(k==='figure'){const h=a.h;kput('scnFigure',a.at,qFacing(a.face),[h,h,h],new THREE.Color(a.color));}
  else if(k==='tree'){const u=H(a),h=a.h;kput('trunk',a.at,qEuler(0,u*TAU,0),[h*.12,h*.7,h*.12],new THREE.Color().setHSL(.07,.3,.18));
   if(a.formal)kput('leafCard',[a.at[0],a.at[1]+h*.62,a.at[2]],qEuler(0,u*TAU,0),[h*.2,h*.42,h*.2],leafC(u,1));
   else kput('leafCard',[a.at[0],a.at[1]+h*.72,a.at[2]],qEuler(0,u*TAU,0),[h*.32,h*.3,h*.32],leafC(u,0));}
  else if(k==='banner')kput('snBanner',a.at,qFacing(a.face),[a.w,a.h,1],null);}

 // ---- what the presets are derived from, then the merge -----------------------------------------------------------------
 SCN_SITE.kept={x:gx,z:gz,RP:D.RP,RS:D.RS,YP:D.YP,YS0:D.YS0,YS1:D.YS1,YT:D.YS1+D.TOWER.h+D.TOWER.roof,front:Math.PI/2,
  atria:P.atria.map(A=>({c:A.c,th:A.th})),courts:P.courts.map(A=>({c:A.c,th:A.th})),wells:P.wells.map(W=>({c:W.c,th:W.th})),vol:P.vol,trees:P.trees};
 for(const key in ACC){const A=ACC[key];if(!A.n)continue;
  const g=new THREE.BufferGeometry();
  g.setAttribute('position',new THREE.Float32BufferAttribute(A.P,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(A.N,3));
  g.setAttribute('uv',new THREE.Float32BufferAttribute(A.U,2));g.setIndex(A.I);
  const m=mesh(g,MK[key],G);if(key==='SOFF'&&m)m.onBeforeRender=()=>{MAT.scnSoff.emissiveIntensity=NIGHT?.06:1;};}
 KOFF=[0,0,0];return G;}
