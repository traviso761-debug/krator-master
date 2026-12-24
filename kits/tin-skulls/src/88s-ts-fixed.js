// prefix: ts
/* ================================================================= TIN-SKULLS: the wreck and the band's pieces, drawn (88s)
   [draw]. From TSFIX (88q). The wreck's pieces (tsw-*) are the Launch arcology broken along its trail: the HQ segment on its side
   with the storey slabs on edge as bays, the gouge round the spring with the nose (the bridge in it) driven into it, the
   crumpled top of the body, a terrace the air tore off, the engine block at the field's far end, a hull vault over households. Every one is a ruin watched by core/ruins (91z). The band's pieces (tsf-*): the gate, the
   cistern, the plate shop, the Oil Chapel, the Listening Mast, the yard cages, the Declaration Post, the picket line, a sand bed.
   Every planned door is a gap with a leaf (KDOORCUT.tinskull); the bays, the chapel, the cages and the post carry rooms. */
const TSF_DEFS=[],TSW_DEFS=[],TS_SEEDW=9580,TS_SEEDF=9560;   /* the defs' seeds: 9560.. the pieces, 9580.. the wreck (88r: 9571..9579) */
let tsHQ=null;
function tsHQrec(){if(tsHQ)return tsHQ;const r=TSFIX.hq({});tsHQ=r&&!r.error?r:{kinds:{},byBay:{},error:r&&r.error};return tsHQ;}
function tsRuin(o){if(typeof CURREC!=='undefined'&&CURREC)TS_RUINS.push({name:CURREC.name,x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:o.w,d:o.d});}
/* a half skin of revolution about the z axis (upper half, a in [0, PI]); r(v) over z(v), v in 0..1; outside and lining */
function tsHalfSkin(mk,col,colIn,rOf,z0,z1,a0,a1,nu,nv,yc){yc=yc||0;
 const f=(u,v)=>{const a=a0+(a1-a0)*u,r=rOf(v);return[Math.cos(a)*r,yc+Math.sin(a)*r,z0+(z1-z0)*v];};
 psurf(mk,f,nu,nv,col,{});if(colIn!=null)psurf(mk,(u,v)=>{const p=f(u,v),a=a0+(a1-a0)*u;return[p[0]-Math.cos(a)*.25,p[1]-Math.sin(a)*.25,p[2]];},nu,nv,colIn,{flip:true});}
/* a disc slab on edge in the x-y plane at z: an annulus sector r0..r1 over a0..a1 (upper half), t thick */
function tsSlabDisc(mk,col,z,r0,r1,a0,a1,t){WX(0,0,z,0,-PI/2,0,()=>sector(mk,0,0,r0,r1,a0,a1,-t/2,t/2,col));}

/* ---------------------------------------------------------------- the HQ segment */
function tsSegment(){const S=TSFIX.SEG,L=S.L,R=v=>S.rBack+(S.rFront-S.rBack)*v,hq=tsHQrec(),svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 const rz=z=>R((z+L/2)/L),seed=9590;
 /* the hull: eight panels round the upper half between the stringers, a band a storey; torn where the hash says (more near the mouth) */
 const zs=S.slabs.map(s=>s.z).sort((a,b)=>a-b),edges=[-L/2].concat(zs.filter(z=>z>-L/2+1&&z<L/2-1)).concat([L/2]);
 for(let i=0;i<edges.length-1;i++)for(let k=0;k<8;k++){const za=edges[i],zb=edges[i+1],mid=Math.abs(k-3.5)<2,tear=KRAND.unit(KRAND.hash(seed,i,k));
  if(mid&&tear<(i>edges.length-6?.34:.12))continue;
  tsHalfSkin('hull',P(k%3?'hull':'hullEtched'),P('liner'),v=>rz(za+(zb-za)*v),za,zb,k*PI/8,(k+1)*PI/8,6,4);}
 /* the stringers, inside the skin */
 for(let k=1;k<8;k++){const a=k*PI/8;beam('alloy',[Math.cos(a)*(S.rBack-.9),Math.sin(a)*(S.rBack-.9),-L/2+.5],[Math.cos(a)*(S.rFront-.9),Math.sin(a)*(S.rFront-.9),L/2-.5],.9,P('alloy'),false);}
 /* the storey slabs on edge; the deepest broken; each cut through at its foot by the arch on the gangway, a plate infill and a hatch */
 const byZ=S.slabs.map(q=>q.z).sort((p,q)=>q-p),zTop=byZ[0];
 S.slabs.forEach((s,i)=>{const deep=s.z<-L/2+50,nm=byZ.indexOf(s.z),mouth=nm<3,a1=mouth?PI*[.3,.55,.78][nm]:deep&&KRAND.unit(KRAND.hash(seed,s.k,7))<.5?PI*(.45+.4*KRAND.unit(KRAND.hash(seed,s.k,8))):PI;
  tsSlabDisc('hull',P('hullEtched'),s.z,S.arch.r,s.r-.35,0,a1,.5);
  if(a1<PI)tsSlabDisc('hull',P('hullEtched'),s.z,S.arch.r,s.r*.35,a1,PI,.5);
  tsGable('plate',P('plate'),0,s.z,S.arch.r,0,S.arch.r,.12,{w:S.arch.doorW,h:S.arch.doorH});
  tsLeaf('hatch',0,0,s.z+.07,0,S.arch.doorW,S.arch.doorH,{ajar:.15,name:'slab hatch'});door(0,0,s.z,0,S.arch.doorW,S.arch.doorH);});
 /* the gangway: deck plate down the middle, the length of the slabs */
 box('hull',0,0,0,S.gang,.06,L-2,P('hullEtched'));
 /* the bay rooms: walls of hull plate round each, a ceiling, the door on the gangway with its leaf */
 const T=S.room.t,H=S.room.wallH,DW=TSFIX.DOOR_W,DH=TSFIX.DOOR_H;
 const IT=TSFIX.item('tsw-segment',hq.kinds);
 for(const b of S.bays){const xi=b.side<0?b.x1:b.x0,xo=b.side<0?b.x0:b.x1,s=b.side,R=IT.rooms.filter(r=>r.id.indexOf(b.id)===0),kind=R[0].kind,yaw=s<0?-PI/2:PI/2;
  /* the gangway wall: a gap a room (in this wall's frame x runs along -z) */
  W(xi+s*-T/2,0,b.zc,PI/2,()=>tsWallX('plate',P('plate'),-(b.z1-b.z0)/2-T,(b.z1-b.z0)/2+T,0,0,H,T,R.map(r=>({x:b.zc-r.doors[0].at[1],w:DW,h:DH}))));
  tsWallZ('hull',P('hull'),xo+s*T/2,b.z0-T,b.z1+T,0,H,T);
  tsWallX('hull',P('hull'),b.x0-T,b.x1+T,b.z0-T/2,0,H,T,[]);tsWallX('hull',P('hull'),b.x0-T,b.x1+T,b.z1+T/2,0,H,T,[]);
  for(let j=1;j<R.length;j++){const z=(R[j-1].poly[2][1]+R[j].poly[0][1])/2;tsWallX('iron',P('iron'),b.x0,b.x1,z,0,H,.1,[]);}
  box('hull',(b.x0+b.x1)/2,H,b.zc,b.x1-b.x0+2*T,.1,b.z1-b.z0+2*T,P('hullEtched'));
  for(const r of R){const z=r.doors[0].at[1];
   tsLeaf(kind==='store'||kind==='cell'?'hatch':kind==='audience'?'plate':'hide',xi-s*T/2,0,z,yaw,DW,DH,{ajar:kind==='store'||kind==='cell'?0:.3});
   door(xi,0,z,yaw,DW,DH);tsCut(1,1);}
  if(b.n===1&&kind==='guard')tsStencil(xi+s*.05,1.7,b.zc+DW/2+.5,yaw,'0009-Z',true);
  if(!svixOn&&kind==='barracks')for(let j=0;j<2;j++)box('felt',(b.x0+b.x1)/2+(j-.5)*3.6,.02,b.z0+1.2,2.0,.08,.9,P('felt'));}
 /* the gangway passages: each entered by the hatch in the slab arch at its front (drawn with the slabs), counted cut */
 for(const g of S.gangs)tsCut(1,1);
 /* the serial of the HQ, stencilled huge on the mouth's lintel side; the mouth's torn lips bent out */
 W(S.rFront*.5,S.rFront*.3,zTop+.26,0,()=>{for(let i=0;i<3;i++)W(0,-i*.25,0,0,()=>tsStencil(0,0,0,0,'0009-Z',true));});
 for(let i=0;i<7;i++){const a=(i+.5)*PI/7,r=rz(L/2),x=Math.cos(a)*r,y=Math.sin(a)*r;
  WX(x,y,L/2,0,-.5-.3*KRAND.unit(KRAND.hash(seed,i,3)),0,()=>box('hull',0,-.1,0,9,.25,6,P('hullEtched'),a-PI/2));}
 /* the dunes heaped on its flanks and its torn lower end */
 tsNoCut(()=>{for(const s of[-1,1])for(let i=0;i<4;i++){const z=-L/2+20+i*(L-40)/3;tsDrift(s*(rz(z)-4),z,16,rz(z)*.28,30,0);}
  tsDrift(0,-L/2+3,S.rBack*.95,S.rBack*.5,7,0,18);});
 tsRuin({w:S.lot.w,d:S.lot.d});
 TSK.fixed.push({id:'tsw-segment',bays:S.bays.length,slabs:S.slabs.length,kinds:Object.assign({},hq.kinds),hq:!hq.error});}

/* ---------------------------------------------------------------- the gouge, the spring and the nose in it
   The nose came in at a slant down +z: the gouge is an oval craterLong down the path by craterR across, its ejecta thrown
   forward; the shroud lies crushed in its far half with the bridge in the barrel, the spring rising in the near half */
function tsCrater(){const D=TSFIX.WRECK['tsw-crater'],L=TSFIX.LAUNCH,rx=D.craterR,rz=D.craterLong;
 /* the ejecta rim, an oval, heaped higher downrange where the strike threw it */
 tsNoCut(()=>{psurf('sand',(u,v)=>{const a=u*TAU,k=.86+.14*v,f=1+.6*Math.max(0,Math.sin(a));return[Math.cos(a)*rx*k,9*f*Math.sin(v*PI),Math.sin(a)*rz*k];},64,6,P('sand'),{up:true});});
 /* the spring: the pool, its reeds and tamarisks (the oasis), in the near half of the gouge */
 const px=-30,pz=-110;cyl('plain',px,.02,pz,D.poolR,.06,P('water'),40);
 tsNoCut(()=>ring('silt',px,.04,pz,D.poolR+1,.8,P('silt')));
 for(let i=0;i<60;i++){const a=i/60*TAU,r=D.poolR+2+3*KRAND.unit(KRAND.hash(9591,i,1));cone('plain',px+Math.cos(a)*r,0,pz+Math.sin(a)*r,.5,1.8+1.2*KRAND.unit(KRAND.hash(9591,i,2)),P('reedG'),5);}
 for(let i=0;i<14;i++){const a=i/14*TAU+.2,r=D.poolR+9+6*KRAND.unit(KRAND.hash(9591,i,3)),x=px+Math.cos(a)*r,z=pz+Math.sin(a)*r;
  cyl('pole',x,0,z,.25,2.2,P('pole'),6);ellip('plain',x,3.4,z,2.6,1.8,2.6,P('tamarisk'),0,8);}
 /* the nose: the shroud's barrel and its ogive crushed back to half its length, more than half buried, tip downrange */
 const z0=20,zb=80,z1=200,yc=-30,R=v=>{const z=z0+(z1-z0)*v;if(z<=zb)return 62-(4.5*(z-z0)/(zb-z0));const t=(z-zb)/(z1-zb);return Math.max(1.5,57.5*Math.pow(Math.max(0,1-t*t),.55));};
 tsHalfSkin('hull',P('hullEtched'),P('liner'),R,z0,z1,.25,PI-.25,18,12,yc);
 /* the bridge: the barrel's aft end is torn open on the bulkhead below the bridge deck; its viewports run round the barrel */
 W(0,yc,0,0,()=>tsSlabDisc('hull',P('hull'),z0+.3,0,61.5,.25,PI-.25,.6));
 for(let i=0;i<9;i++){const a=PI/2+(i-4)*.13,r=R(.25)+.05;W(Math.cos(a)*r,yc+Math.sin(a)*r,z0+40,0,()=>box('glass',0,0,0,4.2,.3,2.2,0x7d97a3,0,0,a-PI/2));}
 /* the pilot mast, snapped at its foot and bent under the tip */
 pole('alloy',[4,0,z1-6],[26,.9,z1+26],.9,P('alloy'),10);
 tsNoCut(()=>{for(const s of[-1,1])tsDrift(s*50,z0+70,18,16,70,0);});
 tsRuin({w:D.w,d:D.d});TSK.fixed.push({id:'tsw-crater',pool:D.poolR});}

/* ---------------------------------------------------------------- the engine block at the far end of the field */
function tsEngines(){const D=TSFIX.WRECK['tsw-engines'],L=TSFIX.LAUNCH,tilt=D.skirtTilt;
 /* the skirt, the plug and the bells, upended: the plug faces the sky, the skirt flares down into the sand it ploughed */
 WX(0,0,0,.4,tilt,0,()=>{
  lathe('hull',0,0,[[L.skirtR,-50],[L.plugR,10]],56,P('hullEtched'));lathe('hull',0,0,[[L.skirtR-1.5,-50],[L.plugR-1.5,10]],56,P('liner'),{inward:true});
  cyl('alloy',0,8,0,L.plugR,3,P('alloy'),56);
  const bell=(x,z,b)=>{lathe('alloy',x,z,[[b.r0,11],[b.r1,11+b.L]],24,P('alloy'));lathe('alloy',x,z,[[b.r0-.4,11],[b.r1-.4,11+b.L]],24,P('scorch'),{inward:true});
   ring('alloy',x,11+b.L,z,b.r1,.8,P('alloy'));};
  bell(0,0,L.bellC);for(let i=0;i<L.bell.n;i++){const a=i/L.bell.n*TAU+.3;if(i===4)continue;bell(Math.cos(a)*L.bell.ring,Math.sin(a)*L.bell.ring,L.bell);}});
 /* the bell that broke off is the Oil Chapel's (tsf-chapel); the sand the block pushed before it lies heaped at its front */
 tsNoCut(()=>{tsDrift(0,0,L.skirtR*.9,24,L.skirtR*.9,0,24);tsDrift(0,L.skirtR*.85,L.skirtR*.8,14,40,0,20);});
 tsRuin({w:D.w,d:D.d});TSK.fixed.push({id:'tsw-engines'});}

/* ---------------------------------------------------------------- the crumpled top of the body */
function tsCrumple(){const D=TSFIX.WRECK['tsw-crumple'],sd=9592,rs=KRAND.stream(sd);
 for(let i=0;i<6;i++){const x=-80+i*32+rs.range(-6,6),z=rs.range(-25,25),r=rs.range(40,60),yaw=rs.range(-.5,.5)+PI/2,a0=rs.range(0,.4),a1=PI-rs.range(0,.6);
  WX(x,-r*.35,z,yaw,-PI/2,rs.range(-.15,.15),()=>{sector('hull',0,0,r-1.2,r,a0,a1,0,7.4,P(i%2?'hull':'hullEtched'));for(let k=1;k<8;k+=2){const a=k*PI/8;if(a<a0||a>a1)continue;
   box('alloy',Math.cos(a)*(r-1.5),0,Math.sin(a)*(r-1.5),1,7.4,1,P('alloy'));}});}
 for(let i=0;i<40;i++){const x=rs.range(-110,110),z=rs.range(-70,70),w=rs.range(3,9),d=rs.range(3,8);box('hull',x,-.15,z,w,.3,d,P(i%3?'hullEtched':'hull'),rs.range(0,PI),rs.range(-.06,.06),rs.range(-.06,.06));}
 for(let i=0;i<10;i++){const x=rs.range(-80,80),z=rs.range(-45,45),a=rs.range(0,PI),l=rs.range(18,30);
  beam('alloy',[x,.45,z],[x+Math.cos(a)*l,.45,z+Math.sin(a)*l],.9,P('alloy'),false);}
 tsNoCut(()=>{for(let i=0;i<5;i++)tsDrift(rs.range(-90,90),rs.range(-50,50),rs.range(18,30),rs.range(6,14),rs.range(12,25),rs.range(0,PI));});
 tsRuin({w:D.w,d:D.d});TSK.fixed.push({id:'tsw-crumple'});}

/* ---------------------------------------------------------------- a torn terrace and its gallery */
function tsTerrace(){const D=TSFIX.WRECK['tsw-terrace'],cz=-67,r0=62,r1=72,a0=PI/2-.33,a1=PI/2+.33,rs=KRAND.stream(9593);
 WX(0,.2,0,0,.05,.025,()=>{sector('hull',0,cz,r0,r1,a0,a1,0,.6,P('hullEtched'));
  const n=14;for(let i=0;i<=n;i++){const a=a0+(a1-a0)*i/n,x=Math.cos(a)*(r1-.3),z=cz+Math.sin(a)*(r1-.3);
   cyl('alloy',x,.6,z,.12,3.6,P('alloy'),6);
   if(i<n&&rs.chance(.6)){const b=a0+(a1-a0)*(i+.5)/n,xm=Math.cos(b)*(r1-.3),zm=cz+Math.sin(b)*(r1-.3),w=(a1-a0)/n*(r1-.3)-.25;
    W(xm,.7,zm,-b+PI/2,()=>box('glass',0,0,0,w,3.2,.04,0x9fb8c0));}}
  lathe('alloy',0,cz,[[r1-.3,4.2],[r1-.3,4.4]],28,P('alloy'),{a0,a1});});
 tsNoCut(()=>tsDrift(-4,-2,15,3.5,7,.2));
 tsRuin({w:D.w,d:D.d});TSK.fixed.push({id:'tsw-terrace'});}

/* ---------------------------------------------------------------- the band's pieces */
function tsGate(){const G=TSFIX.PIECES.gate,R=G.R,d=1.2;
 /* the hoop: a ring section of the hull stood on its cut edges; inside it a plate wall with the gate in it */
 WX(0,0,0,0,-PI/2,0,()=>sector('hull',0,0,R-G.t,R,0,PI,-d/2,d/2,P('hullEtched')));
 tsGable('plate',P('plate'),0,0,R-G.t,0,R-G.t,.14,{w:G.door.w,h:G.door.h});
 for(const s of[-1,1])tsLeaf('plate',s*G.door.w/4,0,.1,0,G.door.w/2,G.door.h,{ajar:s<0?.6:.1,name:'gate leaf'});
 door(0,0,0,0,G.door.w,G.door.h);
 /* the barricade of hull panels either side, the totems */
 for(const s of[-1,1]){WX(s*(R+1.6),0,-.4,s*.12,0,0,()=>box('hull',0,0,0,3.2,2.6,.25,P('hull')));tsTotem(s*(R+.6),0,1.4,3.2);}
 tsStencil(-.31,G.door.h+.25,.1,0,'0009-Z',true);
 TSK.fixed.push({id:'tsf-gate'});}
function tsCistern(){const C=TSFIX.PIECES.cistern,R=C.R,Lc=C.L,y=R+.35;
 /* the cradles, the tank on its side (cracked along its top: a seam of scorch), the hand pump, the channel from the spring */
 for(const x of[-Lc/2+1.5,0,Lc/2-1.5])box('silt',x,0,0,.8,R*.9,R*1.6,P('silt'));
 WX(0,y,0,0,0,PI/2,()=>{cyl('alloy',0,-Lc/2,0,R,Lc,P('alloy'),24);for(const s of[-1,1])sph('alloy',0,s*Lc/2,0,R,P('alloy'),.35,16);});
 box('plain',0,2*R+.33,0,Lc*.7,.04,.25,P('scorch'));
 W(Lc/2-2,0,R+.9,0,()=>{box('iron',0,0,0,.4,1.1,.4,P('iron'));beam('iron',[0,1.1,0],[.7,1.3,0],.06,P('iron'),true,5);beam('iron',[0,.7,-.2],[0,.7,-.9],.08,P('iron'),true,5);});
 tsNoCut(()=>{box('silt',-Lc/2-.6,0,R*.9,1.0,.25,6,P('silt'));box('plain',-Lc/2-.6,.25,R*.9,.5,.02,6,P('water'));});
 TSK.fixed.push({id:'tsf-cistern',holdsKg:C.holdsKg});}
function tsPlateShop(){const Pp=TSFIX.PIECES.plateshop,w=Pp.w,d=Pp.d;
 /* a slab of a torn terrace on alloy posts; under it the forge, the rivet press, the quench trough, the plate racks */
 for(const sx of[-1,1])for(const sz of[-1,1])cyl('alloy',sx*(w/2-.6),0,sz*(d/2-.8),.18,4.6,P('alloy'),7);
 box('hull',0,4.6,0,w,.35,d,P('hullEtched'));
 W(-w/2+2.2,0,-d/2+2,0,()=>{box('silt',0,0,0,2.2,.9,1.6,P('silt'));box('plain',0,.9,0,1.4,.06,.9,P('ember'));smokeAt(0,1.0,0,{r:.3,kind:'fire'});
  cyl('iron',0,.95,-.5,.3,3.8,P('iron'),8);box('iron',1.5,0,0,.6,.75,.4,P('iron'));});
 W(.5,0,-d/2+1.6,0,()=>{for(const s of[-1,1])box('iron',s*.6,0,0,.18,2.2,.4,P('iron'));box('iron',0,2.0,0,1.4,.3,.5,P('iron'));box('iron',0,.8,0,1.0,.25,.5,P('iron'));});
 W(w/2-2.2,0,-d/2+1.8,0,()=>{box('alloy',0,0,0,2.2,.6,.9,P('alloy'));box('plain',0,.55,0,2.0,.04,.7,P('water'));});
 tsPlateRack(-w/4,0,d/2-1.6);tsPlateRack(w/4,0,d/2-1.6);
 TSK.fixed.push({id:'tsf-plateshop'});}
function tsChapel(){const C=TSFIX.PIECES.chapel,R=C.R,H=C.h,svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 /* a bell stood on its throat: the narrow end at the sand, its mouth open to the sky; the door cut low on the front */
 const ga=Math.asin(Math.min(.95,(C.door.w/2+.1)/R)),fr=PI/2,rTop=R*1.36,yb=C.door.h+.4,rb=R+(rTop-R)*yb/H;
 lathe('alloy',0,0,[[R,0],[rb,yb]],40,P('alloy'),{a0:fr+ga,a1:fr+TAU-ga});lathe('alloy',0,0,[[R-.3,0],[rb-.3,yb]],40,P('scorch'),{a0:fr+ga,a1:fr+TAU-ga,inward:true});
 lathe('alloy',0,0,[[rb,yb],[rTop,H]],40,P('alloy'));lathe('alloy',0,0,[[rb-.3,yb],[rTop-.3,H]],40,P('scorch'),{inward:true});
 ring('alloy',0,H,0,rTop,.6,P('alloy'));
 tsLeaf('plate',0,0,R-.15,0,C.door.w,C.door.h,{ajar:.2,name:'chapel door'});door(0,0,R,0,C.door.w,C.door.h);tsCut(1,1);
 tsHelmRow(-1.6,0,R+.5,0,3);
 if(!svixOn){W(0,0,-R*.4,0,()=>{tsWaxPot(0,0,0);box('wood',0,0,1.6,2.4,.45,.6,P('wood'));});tsHelmRow(0,0,-R+.9,0,5);}
 TSK.fixed.push({id:'tsf-chapel',rooms:1});}
function tsMast(){const M=TSFIX.PIECES.mast;
 pole('alloy',[0,0,0],[0,M.h-.5,0],.32,P('alloy'),10);
 for(const y of[6,10,14]){box('alloy',0,y,0,4,.15,.15,P('alloy'));for(const s of[-1,1]){beam('rope',[s*1.9,y,0],[s*1.9,y-1.4,0],.02,P('rope'),true,4);ellip('plate',s*1.9,y-1.7,0,.32,.4,.05,P('plate'),0,7);}}
 for(let i=0;i<3;i++){const a=i/3*TAU;beam('rope',[0,M.h-1,0],[Math.cos(a)*3.6,0,Math.sin(a)*3.6],.03,P('rope'),true,4);}
 for(let y=.5;y<8;y+=.45)box('iron',.36,y,0,.5,.04,.04,P('iron'));
 /* the lookout's hide in cover below: hide over a pole frame, a plate shutter over its slit */
 W(2.2,0,2.2,0,()=>{for(const s of[-1,1])for(const t of[-1,1])cyl('pole',s*.9,0,t*.7,.05,1.5,P('pole'),5);box('hide',0,1.5,0,2.0,.05,1.6,P('hide'));
  box('hide',0,0,-.75,1.9,1.5,.04,P('hide'));
  box('hide',0,0,.75,1.9,.9,.04,P('hide'));box('hide',0,1.2,.75,1.9,.3,.04,P('hide'));   /* the front, the slit between */
  tsVent('plate',0,.9,.72,0,.6,.3);});
 TSK.fixed.push({id:'tsf-mast'});}
function tsCages(){const C=TSFIX.PIECES.cages,cw=C.w/C.cells,d=C.d,h=2.6;
 /* a frame of hull ribs, iron grilles for walls, a plate roof; each cell's door a plate leaf in the grille */
 for(let i=0;i<=C.cells;i++){const x=-C.w/2+i*cw;for(const s of[-1,1])box('alloy',x,0,s*(d/2-.06),.14,h,.14,P('alloy'));}
 box('plate',0,h,0,C.w+.3,.08,d+.3,P('plate'));
 const bars=(x0,x1,z,gx)=>{for(let x=x0+.12;x<x1-.06;x+=.16){if(gx!=null&&Math.abs(x-gx)<C.door.w/2+.04)continue;cyl('iron',x,0,z,.02,h,P('iron'),4);}};
 for(let i=0;i<C.cells;i++){const x0=-C.w/2+i*cw,x1=x0+cw,gx=(x0+x1)/2;bars(x0,x1,d/2-.06,gx);bars(x0,x1,-d/2+.06,null);
  box('iron',gx,C.door.h,d/2-.06,C.door.w+.1,.06,.06,P('iron'));
  tsLeaf('plate',gx,0,d/2-.06,0,C.door.w,C.door.h,{ajar:0,name:'cage door'});door(gx,0,d/2-.06,0,C.door.w,C.door.h);tsCut(1,1);}
 for(let i=0;i<=C.cells;i++){const x=-C.w/2+i*cw;W(x,0,0,PI/2,()=>{for(let z=-d/2+.12;z<d/2-.06;z+=.16)cyl('iron',z,0,0,.02,h,P('iron'),4);});}
 box('hull',0,0,0,C.w,.06,d,P('hullEtched'));
 TSK.fixed.push({id:'tsf-cages',rooms:C.cells});}
function tsDeclare(){const Dp=TSFIX.PIECES.declare,it=TSFIX.item('declare'),r=it.rooms[0],[x0,z0]=r.poly[0],x1=r.poly[2][0],z1=r.poly[2][1],T=.25,h=2.8,y=r.y;
 /* the booth on a plinth: hull panel walls, a flat roof, the door to the front porch; the serial board and the weighing beam */
 tsNoCut(()=>box('silt',0,0,(z0+Dp.d/2)/2-.3,Dp.w-.4,y,Dp.d-.8,P('silt')));
 tsWallX('hull',P('hull'),x0-T,x1+T,z1+T/2,y,h,T,[{x:0,w:Dp.door.w,h:Dp.door.h}]);tsWallX('hull',P('hull'),x0-T,x1+T,z0-T/2,y,h,T,[]);
 tsWallZ('hull',P('hull'),x0-T/2,z0,z1,y,h,T);tsWallZ('hull',P('hull'),x1+T/2,z0,z1,y,h,T);
 box('hull',0,y+h,(z0+z1)/2+.6,x1-x0+1.0,.12,z1-z0+2.2,P('hullEtched'));
 for(const s of[-1,1])cyl('pole',s*(x1-.2),y,z1+1.3,.07,h,P('pole'),6);
 tsLeaf('plank',0,y,z1+T/2,0,Dp.door.w,Dp.door.h,{ajar:.4,name:'post door'});door(0,y,z1+T/2,0,Dp.door.w,Dp.door.h);tsCut(1,1);
 tsVent('plate',-2.2,y+1.2,z1+T+.01,0,.7,.4);tsVent('plate',2.2,y+1.2,z1+T+.01,0,.7,.4);
 W(-2.6,y+h-.9,z1+T+.02,0,()=>{box('plain',0,0,0,1.6,.7,.02,P('black'));for(let i=0;i<4;i++)box('plain',-.6+i*.4,.2,.012,.26,.3,.004,P('hullEtched'));});
 svNoWalk(()=>W(3.2,0,Dp.d/2-.6,0,()=>{for(const a of[0,2.1,4.2])beam('pole',[Math.cos(a)*.6,0,Math.sin(a)*.6],[0,2.4,0],.05,P('pole'),true,5);
  beam('iron',[-1.2,2.3,0],[1.0,2.3,0],.05,P('iron'),true,5);cyl('iron',-1.0,1.2,0,.25,.1,P('iron'),8);cyl('iron',.8,1.6,0,.08,.3,P('iron'),6);
  beam('rope',[-1.0,2.3,0],[-1.0,1.3,0],.015,P('rope'),true,4);beam('rope',[.8,2.3,0],[.8,1.9,0],.015,P('rope'),true,4);}));   /* the pan and the weight on their cords */
 TSK.fixed.push({id:'tsf-declare',rooms:1});}
function tsPicket(){const Pk=TSFIX.PIECES.picket,w=Pk.w;
 for(let i=0;i<5;i++)cyl('pole',-w/2+1+i*(w-2)/4,0,0,.08,1.3,P('pole'),6);
 box('rope',0,1.15,0,w-2,.04,.04,P('rope'));
 for(let i=0;i<5;i++)WX(-w/2+1.6+i*(w-3.2)/4,0,-1.9,0,-.05,0,()=>box('hull',0,0,0,3.0,2.4,.2,P(i%2?'hull':'hullEtched')));
 box('alloy',0,0,1.4,3.6,.5,.7,P('alloy'));box('plain',0,.45,1.4,3.4,.04,.5,P('water'));
 TSK.fixed.push({id:'tsf-picket',beasts:Pk.beasts});}
function tsSandBed(){const B=TSFIX.PIECES.sandbed;
 /* the lid: plate and hide under a hand of sand, raised a little at the head where the harpoon's tip waits */
 tsNoCut(()=>tsDrift(0,0,B.w/2+.5,.22,B.d/2+.4,0,12));
 WX(0,.18,0,0,-.04,0,()=>{box('plate',0,0,0,B.w,.05,B.d,P('plate'));box('sand',0,.05,0,B.w-.1,.06,B.d-.1,P('sand'));});
 beam('iron',[B.w/2-.2,.15,B.d/2-.3],[B.w/2+.25,.24,B.d/2-.25],.03,P('iron'),true,4);
 TSK.fixed.push({id:'tsf-sandbed'});}

/* the defs */
const TS_FIXDRAW={gate:tsGate,cistern:tsCistern,plateshop:tsPlateShop,chapel:tsChapel,mast:tsMast,cages:tsCages,declare:tsDeclare,picket:tsPicket,sandbed:tsSandBed};
/* the sheet's names (no colon or apostrophe: they name views) */
/* ---------------------------------------------------------------- a hull panel come down as a vault, households in its shade
   Two bays of one 32 m band (TSCRASH's shed panels, 88u): the skin over its three stringers and the ring frames inside, resting on
   its torn edges in the sand, sand drifted up the outside; the households (TSFIX.overhang) back to back under it, doors to the ends */
function tsOverhang(){const O=TSFIX.WRECK['tsw-overhang'],V=TSFIX.overhang(),ha=O.bays*PI/16,a0=PI/2-ha,a1=PI/2+ha,yc=V.yc,z0=-O.band/2,z1=O.band/2;
 const at=(a,r)=>[Math.cos(a)*r,Math.sin(a)*r-yc];
 tsHalfSkin('hull',P('hullEtched'),P('liner'),()=>O.r,z0,z1,a0,a1,18,6,-yc);
 /* the stringers: at the bay edges, under the skin, the length of the band */
 for(let i=0;i<=O.bays;i++){const a=a0+(a1-a0)*i/O.bays,[x,y]=at(a,O.r-.7);W(x,y,0,0,()=>box('alloy',0,-.35,0,.6,.8,O.band,P('alloy')));}
 /* the ring frames, every 4 m: a T under the skin, in chords */
 for(let z=z0+2;z<z1;z+=4){const n=14;for(let j=0;j<n;j++){const p0=at(a0+(a1-a0)*j/n,O.r-.45),p1=at(a0+(a1-a0)*(j+1)/n,O.r-.45);
   pole('alloy',[p0[0],p0[1],z],[p1[0],p1[1],z],.22,P('alloy'),5);}}
 /* sand up the outside of both edges, a little blown under */
 tsNoCut(()=>{for(const sg of[-1,1]){const [x]=at(sg<0?a1:a0,O.r);tsDrift(x+sg*1.5,0,4,1.6,O.band/2+1,0,12);}});
 /* the households */
 for(const h of V.homes)W(h.x,0,h.z,h.yaw,()=>tsDraw(h.house));
 /* the shared hearth at the north end, under the edge of the shade, its smoke drawn out of the open end */
 svNoWalk(()=>{W(0,0,z1-2.5,0,()=>{cyl('silt',0,0,0,.9,.35,P('silt'),10);});});
 smokeAt(0,.4,z1-2.5,{r:.3,kind:'fire'});
 tsRuin({w:O.w,d:O.d});TSK.fixed.push({id:'tsw-overhang',homes:V.homes.length,apex:O.apex});}

const TS_FIXNAME={gate:'the gate',cistern:'the crater cistern',plateshop:'the Plate Shop',chapel:'the Oil Chapel',mast:'the Listening Mast',cages:'the yard cages',
 declare:'the Declaration Post',picket:'the picket line',sandbed:'a sand bed'};
const TS_WRECKNAME={'tsw-segment':'the HQ segment','tsw-crater':'the gouge, the spring and the nose','tsw-crumple':'the crumpled top of the body','tsw-terrace':'a torn terrace','tsw-engines':'the engine block','tsw-overhang':'a hull vault over households'};
const TS_WRECKDRAW={'tsw-segment':tsSegment,'tsw-crater':tsCrater,'tsw-crumple':tsCrumple,'tsw-terrace':tsTerrace,'tsw-engines':tsEngines,'tsw-overhang':tsOverhang};
if(typeof defBuilding==='function'){
 TSFIX.wreckIds.forEach((key,i)=>{const D=TSFIX.WRECK[key];TSW_DEFS.push(key);
  defBuilding({key,name:'Launch wreck, '+TS_WRECKNAME[key],seed:TS_SEEDW+i,cut:key==='tsw-segment'||key==='tsw-overhang',w:D.w,d:D.d,h:D.h,budget:key==='tsw-segment'?260000:160000,
   tags:{types:D.types.slice(),wealth:'poor',style:'wreck',role:D.role,state:'ruined'},front:{x:0,yaw:0},
   note:'The Tin-Skulls\' Launch wreck (kits/tin-skulls/PLAN.md; TSFIX in 88q): '+D.name+'; a ruin watched by core/ruins',
   build(){if(typeof CURREC!=='undefined'&&CURREC)CURREC.tsw=key;
    if(typeof CURREC!=='undefined'&&CURREC&&key==='tsw-segment'){CURREC.ix=TSFIX.item('tsw-segment',tsHQrec().kinds);}
    else if(typeof CURREC!=='undefined'&&CURREC&&key==='tsw-overhang'){CURREC.ix=TSFIX.item('tsw-overhang');}
    else if(typeof CURREC!=='undefined'&&CURREC)CURREC.ix={skip:'a wreck: no rooms'};
    TS_WRECKDRAW[key]();}});});
 TSFIX.ids.forEach((id,i)=>{const Pc=TSFIX.PIECES[id],key='tsf-'+id;TSF_DEFS.push(key);
  defBuilding({key,name:'Tin-Skull '+TS_FIXNAME[id],seed:TS_SEEDF+i,cut:!!Pc.room,w:Pc.w,d:Pc.d,h:Pc.h,budget:30000,
   tags:{types:Pc.types.slice(),wealth:'poor',style:'band',role:Pc.role},front:{x:0,yaw:0},
   note:'A Tin-Skull piece (kits/tin-skulls/PLAN.md; TSFIX in 88q): '+Pc.name,
   build(){if(typeof CURREC!=='undefined'&&CURREC){CURREC.tsf=id;const it=TSFIX.item(id);CURREC.ix=it||{skip:'no rooms'};}TS_FIXDRAW[id]();}});});
}
