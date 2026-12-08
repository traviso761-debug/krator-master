// ================================================================= THE SANCTUM — the plan (records)
// The Eternal State's capital arcology, the owner's form (2026-10-22; the spiral drum that was the Sanctum is now the
// Podium, targets/podium). From the ground up:
//   the PODIUM    a hexagon six storeys tall, a hexagonal gate in the middle of each face under a face sculpture; each
//                 gate opens on a hexagonal atrium, a ceremonial court open to the sky
//   the STALK     a six-pointed star a sixth of the podium's width, rising nine storeys from the podium's roof and
//                 flaring into a star corbel under the solid
//   the SOLID     on the stalk, a SIX-POINTED STAR two thirds of the podium's width (the owner, 2026-12-08: "more
//                 star-like"; until then a hexagon with rounded corners), its points over the middles of the podium's
//                 faces (over the gates), in three tiers that step back to terraces: most of the mass. Each point is
//                 cut flat to a lit prow, each valley filled by a lit seam; between them the twelve long faces are
//                 bands of balconies every six storeys with great lancet windows, the Eternian way; six hexagonal
//                 light wells pierce it from top to bottom
//   the ROOF      a garden, a central spire of two stars (the lower turned against the solid, so the plan reads as
//                 twelve points), a tower on each point; a pinnacle on each point of the upper terrace and a gold
//                 face on each point of the lower, over its gate
// [G data]: records with stable ids and plain functions, no three.js, no DOM. th is measured from +x toward +z (z is
// south): the front gate is south, th = 90 degrees. What varies (the garden's trees) draws from KRAND hashed by
// (seed, salt, index), never from how many draws came before.
const SANCTUM={};
SANCTUM.DIM=(function(){const SH=5,RP=400,YP=6*SH,RS=RP*2/3,YS0=YP+9*SH;
 /* the solid's tiers: [the points' radius, storeys]; each steps back 20 m at the points (13 m on the long faces) */
 const TIERS=[[RS,24],[RS-20,18],[RS-40,12]],YS1=YS0+TIERS.reduce((a,t)=>a+t[1],0)*SH;
 return {SH:SH,
  RP:RP,YP:YP,                       // the podium: corner radius, height (six storeys)
  RK:RP/6,YS0:YS0,                   // the stalk: its points' radius, the solid's underside (nine storeys of stalk)
  CAP:{h:25,R:112},                  // the stalk's corbel: a star flaring from the stalk to R under the solid
  RS:RS,YS1:YS1,                     // the solid: its points' radius, its roof (54 storeys in three tiers)
  TIERS:TIERS,
  /* the star: a valley's radius over a point's (a hexagram's is 0.577, a hexagon's 0.866), the flat cut of a point
     by tier (m: the prow), the fill of a valley (the seam); Q for the towers' smaller stars */
  STAR:{q:.7,tip:[16,12,12],cleft:8,a0:Math.PI/6,tq:.75},
  GATE:14,GATED:17,                  // a gate: the hexagon's corner radius (28 m wide), the passage's depth
  ATC:300,ATR:34,                    // an atrium: its centre's distance, corner radius
  WC:120,WR:28,                      // a light well: its centre's distance (on a valley's axis), corner radius
  BAND:30,WINS:24.5,WINW:11,         // the balcony bands every 30 m; a great window every 24.5 m or so of a face, 11 m wide
  /* the spire: two stars, the lower's points over the solid's valleys, the upper's over its points; h and roof are
     the whole (what a caller that only wants its height reads) */
  TOWER:{R0:50,R1:20,h:110,roof:46,ov:4,tiers:[[50,42,56,0],[30,20,54,Math.PI/6]]},
  CORNER:{back:22,R0:13,R1:8,h:48,roof:16,ov:2},      /* a tower `back` m behind each point of the roof */
  PIN:{R0:5.5,R1:3.6,h:24,roof:10,ov:1},              /* a pinnacle on each point of the upper terrace */
  PROW:{h:16,ped:3},                                  /* a gold face on each point of the lower terrace */
  /* the Six Ministries on the podium's corners (2026-10-22): two tapering tiers, a point outward, a bronze roof */
  MIN:{r:340,tiers:[[52,45,70],[40,26,90]],roof:34,ov:4},
  /* the garden courts: one between each atrium and each ministry beside it, open to the sky */
  COURT:{r:300,R:26,da:Math.PI/12},
  /* the heads that line the podium: one every `step` m along its parapet on a pedestal, clear of the gates' faces */
  HEAD:{step:15,h:6.5,ped:2,clear:26},
  FLOOR:.5};})();   /* the courts', passages' and apron's floors, clear of the ground's plane */
SANCTUM.MINISTRIES=['Works','Revenue','Rites','Justice','War','Offices'];   /* by corner, east first, round through south */
SANCTUM.METAL={gold:0xd8b24a,bronze:0x8c6a34,silver:0xc8ccd0};
/* the podium's corners sit at multiples of 60 degrees, so its faces (and gates, and atria) face 30 + 60k; the solid is
   turned 30 degrees: its points at 30 + 60k, its valleys (and wells) at 60k */
SANCTUM.FACE_P=k=>Math.PI/6+k*Math.PI/3;
SANCTUM.FACE_S=k=>k*Math.PI/3;
SANCTUM.hex=(cx,cz,R,a0)=>{const p=[];for(let i=0;i<6;i++){const a=a0+i*Math.PI/3;p.push([cx+R*Math.cos(a),cz+R*Math.sin(a)]);}return p;};
/* a plain six-pointed star about (cx, cz): its points on a0 + 60k at radius R, its valleys between at q R. Twelve
   points [[x, z]] in order of angle, a point first */
SANCTUM.star12=(cx,cz,R,a0,q)=>{const p=[];for(let i=0;i<12;i++){const a=a0+i*Math.PI/6,r=i%2?R*q:R;p.push([cx+r*Math.cos(a),cz+r*Math.sin(a)]);}return p;};
/* the star's measures in a point's frame (u along its axis, v across): the long face runs from the point T = (R, 0)
   to the valley V; beta is the half angle of the point, n the face's outward normal, d its distance from the centre */
SANCTUM.starOf=(R,q)=>{const vx=q*R*Math.cos(Math.PI/6),vz=q*R*Math.sin(Math.PI/6),E=Math.hypot(vx-R,vz),beta=Math.atan2(vz,R-vx);
 const nl=Math.hypot(vz,R-vx);return {R:R,q:q,V:[vx,vz],E:E,beta:beta,n:[vz/nl,(R-vx)/nl],d:R*vz/nl};};
/* a star with its points cut flat `tip` m wide and its valleys filled `cleft` m wide: 24 points [[x, z]] in order of
   angle, four a point: the cut's two, then the fill's two. Edge 4k is point k's prow, 4k + 2 the seam after it, the
   odd edges the long faces */
SANCTUM.star=(cx,cz,R,a0,q,tip,cleft)=>{const G=SANCTUM.starOf(R,q),cb=Math.cos(G.beta),sb=Math.sin(G.beta),p=[];
 const s=tip/(2*sb),c=cleft/(2*Math.sin(G.beta+Math.PI/6)),W=(a,u,v)=>[cx+u*Math.cos(a)-v*Math.sin(a),cz+u*Math.sin(a)+v*Math.cos(a)];
 for(let k=0;k<6;k++){const a=a0+k*Math.PI/3,b=a+Math.PI/3,cu=G.V[0]+c*cb,cv=G.V[1]-c*sb;
  p.push(W(a,R-s*cb,-tip/2),W(a,R-s*cb,tip/2),W(a,cu,cv),W(b,cu,-cv));}
 return p;};
/* tier i of the solid: its points' radius, its levels, its outline */
SANCTUM.tier=i=>{const D=SANCTUM.DIM,T=D.TIERS;let y=D.YS0;for(let j=0;j<i;j++)y+=T[j][1]*D.SH;
 return {i:i,R:T[i][0],q:D.STAR.q,tip:D.STAR.tip[i],cleft:D.STAR.cleft,y0:y,y1:y+T[i][1]*D.SH};};
SANCTUM.outline=i=>{const D=SANCTUM.DIM,T=SANCTUM.tier(i==null?0:i);return SANCTUM.star(0,0,T.R,D.STAR.a0,T.q,T.tip,T.cleft);};
/* how far along its axis a point of tier i is cut (the prow's distance from the centre) */
SANCTUM.prowR=i=>{const T=SANCTUM.tier(i),G=SANCTUM.starOf(T.R,T.q);return T.R-T.tip/(2*Math.tan(G.beta));};
/* is (x, z) inside the plan of tier i (0, the widest, when not given), inset by e? Folded into one point's half: under
   its long face and behind its cut. The seams' fill is left out (it is the wall's thickness, not floor) */
SANCTUM.inSolid=(x,z,e,i)=>{const D=SANCTUM.DIM,T=SANCTUM.tier(i==null?0:i),G=SANCTUM.starOf(T.R,T.q);e=e==null?0:e;
 let th=Math.atan2(z,x)-D.STAR.a0;th-=Math.round(th/(Math.PI/3))*Math.PI/3;const r=Math.hypot(x,z),u=r*Math.cos(th),v=Math.abs(r*Math.sin(th));
 return u*G.n[0]+v*G.n[1]<=G.d-e&&u<=SANCTUM.prowR(T.i)-e;};
SANCTUM.area=p=>{let a=0;for(let i=0;i<p.length;i++){const b=p[(i+1)%p.length];a+=p[i][0]*b[1]-b[0]*p[i][1];}return Math.abs(a)/2;};
/* inside a hexagon of corner radius R about (cx, cz) whose faces point along a0 + 60k */
SANCTUM.inHex=(x,z,cx,cz,R,a0)=>{const ap=R*Math.cos(Math.PI/6);
 for(let k=0;k<6;k++){const a=a0+k*Math.PI/3;if((x-cx)*Math.cos(a)+(z-cz)*Math.sin(a)>ap)return false;}return true;};
/* the volume, from the plan: the podium less its atria, courts and passages, the stalk and its corbel, the solid's
   tiers less the wells, the towers. A star frustum's is q h (R0^2 + R0 R1 + R1^2): a plain star's area is 3 q R^2 */
SANCTUM.solidVolume=()=>{const D=SANCTUM.DIM,H=r=>3*Math.sqrt(3)/2*r*r;let v=0;
 for(let i=0;i<D.TIERS.length;i++){const T=SANCTUM.tier(i);v+=SANCTUM.area(SANCTUM.outline(i))*(T.y1-T.y0);}
 return v-6*H(D.WR)*(D.YS1-D.YS0);};
SANCTUM.volume=()=>{const D=SANCTUM.DIM,H=r=>3*Math.sqrt(3)/2*r*r,fr=(R0,R1,h,q)=>q*h*(R0*R0+R0*R1+R1*R1),tq=D.STAR.tq;
 const pod=(H(D.RP)-6*H(D.ATR))*D.YP-6*(1.5*Math.sqrt(3)*D.GATE*D.GATE)*D.GATED;
 const stalk=3*D.STAR.q*D.RK*D.RK*(D.YS0-D.YP)+(fr(D.RK,D.CAP.R,D.CAP.h,D.STAR.q)-3*D.STAR.q*D.RK*D.RK*D.CAP.h);
 const min=D.MIN.tiers.reduce((a,t)=>a+fr(t[0],t[1],t[2],tq),0),tow=D.TOWER.tiers.reduce((a,t)=>a+fr(t[0],t[1],t[2],tq),0);
 return pod-12*H(D.COURT.R)*D.YP+stalk+SANCTUM.solidVolume()+tow+6*fr(D.CORNER.R0,D.CORNER.R1,D.CORNER.h,tq)+6*fr(D.PIN.R0,D.PIN.R1,D.PIN.h,tq)+6*min;};

SANCTUM.plan=function(o){o=o||{};const seed=o.seed==null?12200:o.seed,D=SANCTUM.DIM,TAU=Math.PI*2,C=Math.cos,S=Math.sin;
 const P={id:'sanctum',seed:seed,gates:[],atria:[],courts:[],ministries:[],wells:[],tiers:[],faces:[],terraces:[],bands:[],windows:[],corners:[],pinnacles:[],add:[]};
 const apP=D.RP*C(Math.PI/6);
 P.podium={id:'sanctum.podium',R:D.RP,h:D.YP};
 for(let k=0;k<6;k++){const th=SANCTUM.FACE_P(k),front=k===1;
  /* the gate: a hexagon in the face, flat along the ground, its passage through to the atrium; the face above it */
  P.gates.push({id:'sanctum.gate.'+k,th:th,r:apP,R:D.GATE,depth:D.GATED,front:front,
   name:front?'The Gate of the Heirs':'The '+['south-east','south','south-west','north-west','north','north-east'][k]+' gate'});
  P.add.push({id:'sanctum.gate.'+k+'.face',kind:'head',at:[(apP-4)*C(th),D.YP,(apP-4)*S(th)],face:[C(th),0,S(th)],
   h:front?20:17,metal:'gold',color:SANCTUM.METAL.gold});
  /* the atrium behind it: a hexagonal court open to the sky, a face of it toward the gate; a pool, an ancestor */
  const ax=D.ATC*C(th),az=D.ATC*S(th);
  P.atria.push({id:'sanctum.atrium.'+k,th:th,c:[ax,az],R:D.ATR,pool:9});
  P.add.push({id:'sanctum.atrium.'+k+'.ancestor',kind:'figure',at:[ax,D.FLOOR+2.4,az],face:[C(th),0,S(th)],h:13,
   metal:front?'gold':'bronze',color:front?SANCTUM.METAL.gold:SANCTUM.METAL.bronze});}
 /* the Six Ministries, on the podium's corners: stars, a point outward; a gold face on each of the two long faces
    either side of that point, under the roof */
 for(let k=0;k<6;k++){const th=k*Math.PI/3,M=D.MIN,cx=M.r*C(th),cz=M.r*S(th);let y=D.YP;const tiers=[];
  for(const t of M.tiers){tiers.push({R0:t[0],R1:t[1],y0:y,y1:y+t[2]});y+=t[2];}
  P.ministries.push({id:'sanctum.ministry.'+k,th:th,c:[cx,cz],q:D.STAR.tq,tiers:tiers,roof:M.roof,ov:M.ov,name:'The Ministry of '+SANCTUM.MINISTRIES[k]});
  const T=tiers[tiers.length-1],yh=T.y1-22,rh=T.R1+(T.R0-T.R1)*22/(T.y1-T.y0),G=SANCTUM.starOf(rh,D.STAR.tq);
  for(const s of [-1,1]){const mu=(rh+G.V[0])/2+G.n[0]*.6,mv=s*(G.V[1]/2+G.n[1]*.6),nx=G.n[0]*C(th)-s*G.n[1]*S(th),nz=G.n[0]*S(th)+s*G.n[1]*C(th);
   P.add.push({id:'sanctum.ministry.'+k+'.face.'+(s>0?'r':'l'),kind:'head',at:[cx+mu*C(th)-mv*S(th),yh,cz+mu*S(th)+mv*C(th)],face:[nx,0,nz],h:9,metal:'gold',color:SANCTUM.METAL.gold});}}
 /* the garden courts: between each atrium and the ministries either side of it */
 for(let k=0;k<6;k++)for(const s of [-1,1]){const th=SANCTUM.FACE_P(k)+s*D.COURT.da;
  P.courts.push({id:'sanctum.court.'+k+'.'+(s>0?'r':'l'),th:th,c:[D.COURT.r*C(th),D.COURT.r*S(th)],R:D.COURT.R});
  for(let j=0;j<6;j++){const a=th+Math.PI/6+j*Math.PI/3,r=D.COURT.R*.6,id='sanctum.court.'+k+'.'+(s>0?'r':'l')+'.tree.'+j;   /* a ring of six trees */
   P.add.push({id:id,kind:'tree',at:[D.COURT.r*C(th)+r*C(a),D.FLOOR,D.COURT.r*S(th)+r*S(a)],h:6+KRAND.unit(KRAND.hash(seed,77,k*2+(s>0?1:0),j))*3,formal:true});}
  P.add.push({id:'sanctum.court.'+k+'.'+(s>0?'r':'l')+'.head',kind:'head',at:[D.COURT.r*C(th),D.FLOOR,D.COURT.r*S(th)],face:[C(th),0,S(th)],h:4.5,metal:'bronze',color:SANCTUM.METAL.bronze,plinth:1.6});}
 /* the heads that line the podium: along each face's parapet every HEAD.step m, on pedestals, facing out; clear of the
    gate's face and of the corners; a metal of rank from a hash of where it stands (bronze most, silver and gunmetal) */
 {const Hd=D.HEAD,mets=[['bronze',SANCTUM.METAL.bronze],['bronze',SANCTUM.METAL.bronze],['silver',SANCTUM.METAL.silver],['gunmetal',0x4a5058]];
  for(let k=0;k<6;k++){const th=SANCTUM.FACE_P(k),u=apP-1.7,n=Math.floor((D.RP/2-8)/Hd.step);
   for(let i=-n;i<=n;i++){const v=i*Hd.step;if(Math.abs(v)<Hd.clear)continue;
    const x=u*C(th)-v*S(th),z=u*S(th)+v*C(th),m=mets[KRAND.hash(seed,91,k,i+50)%mets.length];
    P.add.push({id:'sanctum.podium.head.'+k+'.'+i,kind:'head',at:[x,D.YP,z],face:[C(th),0,S(th)],h:Hd.h,metal:m[0],color:m[1],plinth:Hd.ped,line:true});}}}
 P.stalk={id:'sanctum.stalk',R:D.RK,q:D.STAR.q,a0:D.STAR.a0,y0:D.YP,y1:D.YS0,cap:{R:D.CAP.R,y0:D.YS0-D.CAP.h}};
 P.solid={id:'sanctum.solid',R:D.RS,q:D.STAR.q,a0:D.STAR.a0,y0:D.YS0,y1:D.YS1};
 /* the tiers, and every face of each as a record: a prow (a point's flat cut), a seam (a valley's fill) or a wall (a
    long face) from a to b, n its outward normal; the bands and windows hang on the walls */
 for(let i=0;i<D.TIERS.length;i++){const T=SANCTUM.tier(i),pts=SANCTUM.outline(i),nb=Math.round((T.y1-T.y0)/D.BAND);
  P.tiers.push({id:'sanctum.solid.tier.'+i,i:i,R:T.R,y0:T.y0,y1:T.y1,pts:pts,storeys:D.TIERS[i][1]});
  for(let j=0;j<24;j++){const a=pts[j],b=pts[(j+1)%24],L=Math.hypot(b[0]-a[0],b[1]-a[1]),kind=j%4===0?'prow':j%4===2?'seam':'wall';
   let nx=(b[1]-a[1])/L,nz=-(b[0]-a[0])/L;if(nx*(a[0]+b[0])+nz*(a[1]+b[1])<0){nx=-nx;nz=-nz;}
   const f=P.faces.length;P.faces.push({id:'sanctum.face.'+i+'.'+j,tier:i,kind:kind,point:j>>2,a:a,b:b,n:[nx,nz],L:L,y0:T.y0,y1:T.y1});
   if(kind!=='wall')continue;
   for(let t=0;t<nb;t++){const y=T.y0+t*D.BAND;
    if(t>0)P.bands.push({id:'sanctum.band.'+i+'.'+j+'.'+t,face:f,y:y,depth:3.6});
    P.windows.push({id:'sanctum.windows.'+i+'.'+j+'.'+t,face:f,y:y+4,h:Math.min(D.BAND,T.y1-y)-8,n:Math.max(3,Math.round(L/D.WINS)),w:D.WINW});}}
  /* the terrace this tier leaves on the one below it: a walk along the parapet, a lawn under the wall, a row of trees */
  if(i>0){const out=P.tiers[i-1].pts,id='sanctum.terrace.'+(i-1);P.terraces.push({id:id,y:T.y0,outer:out,inner:pts});
   for(let j=1;j<24;j+=2){const a=pts[j],b=pts[(j+1)%24],L=Math.hypot(b[0]-a[0],b[1]-a[1]),F=P.faces[P.faces.length-24+j],n=Math.floor((L-16)/13);
    for(let t=0;t<=n;t++){const u=8+t*(L-16)/Math.max(1,n);if(KRAND.unit(KRAND.hash(seed,78,(i-1)*24+j,t))>.78)continue;
     P.add.push({id:id+'.tree.'+j+'.'+t,kind:'tree',at:[a[0]+(b[0]-a[0])*u/L+F.n[0]*4.5,T.y0,a[1]+(b[1]-a[1])*u/L+F.n[1]*4.5],h:6+KRAND.unit(KRAND.hash(seed,79,(i-1)*24+j,t))*3,formal:true});}}}}
 for(let k=0;k<6;k++){const th=SANCTUM.FACE_S(k);P.wells.push({id:'sanctum.well.'+k,th:th,c:[D.WC*C(th),D.WC*S(th)],R:D.WR});}
 P.garden={id:'sanctum.garden',y:D.YS1};
 /* the spire: its lower star turned against the solid (points over the valleys), its upper with it */
 {let y=D.YS1;const tiers=[];for(const t of D.TOWER.tiers){tiers.push({R0:t[0],R1:t[1],y0:y,y1:y+t[2],a0:t[3]});y+=t[2];}
  P.tower={id:'sanctum.tower',y0:D.YS1,R0:D.TOWER.R0,R1:D.TOWER.R1,h:D.TOWER.h,roof:D.TOWER.roof,ov:D.TOWER.ov,q:D.STAR.tq,tiers:tiers};}
 /* on each point, going up: a gold face on the lower terrace (over its gate), a pinnacle on the upper, a tower on the roof */
 {const nT=D.TIERS.length,r2=SANCTUM.prowR(nT-1)-D.CORNER.back,rp=(SANCTUM.prowR(nT-1)+SANCTUM.prowR(nT-2))/2,rf=(SANCTUM.prowR(0)+SANCTUM.prowR(1))/2;
  for(let k=0;k<6;k++){const th=D.STAR.a0+k*Math.PI/3,c=[C(th),S(th)];
   P.corners.push(Object.assign({id:'sanctum.tower.'+k,th:th,c:[r2*c[0],r2*c[1]],r:r2,y0:D.YS1,q:D.STAR.tq},D.CORNER));
   P.pinnacles.push(Object.assign({id:'sanctum.pinnacle.'+k,th:th,c:[rp*c[0],rp*c[1]],r:rp,y0:P.tiers[nT-1].y0,q:D.STAR.tq},D.PIN));
   P.add.push({id:'sanctum.prow.'+k+'.face',kind:'head',at:[rf*c[0],P.tiers[1].y0,rf*c[1]],face:[c[0],0,c[1]],h:D.PROW.h,metal:'gold',color:SANCTUM.METAL.gold,plinth:D.PROW.ped,prow:true});}}
 /* the roof garden's trees: a 14 m lattice, each node kept by a hash of (seed, node) and jittered by it; none in a
    well, on a path (the ring round the tower, the six spokes to the corner towers) or under a tower */
 const keep=(x,z,i,j,salt,p)=>KRAND.unit(KRAND.hash(seed,salt,i,j))<p;
 const nearPath=(x,z)=>{const r=Math.hypot(x,z);if(r>D.TOWER.R0+12&&r<D.TOWER.R0+24)return true;
  for(let k=0;k<6;k++){const a=D.STAR.a0+k*Math.PI/3,u=x*C(a)+z*S(a),v=-x*S(a)+z*C(a);if(u>0&&Math.abs(v)<6)return true;}return false;};
 let nt=0;
 for(let i=-20;i<=20;i++)for(let j=-20;j<=20;j++){
  const jx=(KRAND.unit(KRAND.hash(seed,71,i,j))-.5)*8,jz=(KRAND.unit(KRAND.hash(seed,72,i,j))-.5)*8,x=i*14+jx,z=j*14+jz;
  if(!SANCTUM.inSolid(x,z,10,D.TIERS.length-1)||Math.hypot(x,z)<D.TOWER.R0+8||nearPath(x,z))continue;
  if(P.wells.some(w=>SANCTUM.inHex(x,z,w.c[0],w.c[1],w.R+8,w.th)))continue;
  if(P.corners.some(c=>Math.hypot(x-c.c[0],z-c.c[1])<c.R0+7))continue;
  if(!keep(x,z,i,j,73,.62))continue;
  P.add.push({id:'sanctum.garden.tree.'+i+'.'+j,kind:'tree',at:[x,D.YS1,z],h:9+KRAND.unit(KRAND.hash(seed,74,i,j))*7,formal:(i+j)%3===0});nt++;}
 /* the podium roof's trees: outside the star's shadow line (so they fill the six bays between its points), clear of
    the atria, the courts and the ministries */
 for(let i=-30;i<=30;i++)for(let j=-30;j<=30;j++){const x=i*16,z=j*16;
  if(!SANCTUM.inHex(x,z,0,0,D.RP-14,Math.PI/6)||SANCTUM.inSolid(x,z,-14))continue;
  if(P.atria.concat(P.courts).some(a=>SANCTUM.inHex(x,z,a.c[0],a.c[1],a.R+10,a.th)))continue;
  if(P.ministries.some(M=>Math.hypot(x-M.c[0],z-M.c[1])<M.tiers[0].R0+10))continue;
  if(!keep(x,z,i,j,75,.5))continue;
  P.add.push({id:'sanctum.podium.tree.'+i+'.'+j,kind:'tree',at:[x,D.YP,z],h:8+KRAND.unit(KRAND.hash(seed,76,i,j))*5,formal:true});nt++;}
 /* the banners: one either side of each gate, the State's sign */
 for(const g of P.gates)for(const s of [-1,1]){const t=[-S(g.th),0,C(g.th)],r=apP+.6,off=g.R+9;
  P.add.push({id:g.id+'.banner.'+(s>0?'r':'l'),kind:'banner',at:[r*C(g.th)+t[0]*s*off,D.YP-2,r*S(g.th)+t[2]*s*off],face:[C(g.th),0,S(g.th)],w:7,h:22});}
 P.trees=nt;P.vol=SANCTUM.volume();
 return P;};
