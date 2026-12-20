// prefix: am
/* ================================================================= ARCHMEN: the fixed pieces, drawn (PLAN.md, step A3)
   The town's and the villages' shared buildings from AMFIX's numbers (88q): the chief's great house and its avenue, the council
   shade, the granary group, the stepped platform shrine, the flame shrine, the canoe shed, the greenstone workshop, the refuge
   mound. Every doorway is a gap with a leaf in it (never a void); a piece with rooms gives core/engine's interiors its item
   (CURREC.ix) and counts its cut doors in KDOORCUT.archmen. Defs amf-<piece>. */
const AMF_DEFS=[];
const AMF_DRAWN=[];
/* a column pine (Araucaria columnaris, the avenue tree): a straight trunk under short whorled tiers to a narrow crown */
function amfPine(x,z,h,seed){W(x,0,z,0,()=>{cyl('post',0,0,0,.2,h*.98,P('post'),7,.08);
 const n=Math.max(6,Math.round(h/1.1));for(let i=1;i<n;i++){const y=h*(.18+.8*i/n),r=Math.max(.35,(1-i/n)*1.15+.25),off=((seed+i*37)%7)/7*TAU;
  ellip('green',0,y,0,r,.22,r*.85,P('green'),off,7);}
 cone('green',0,h*.96,0,.35,1.1,P('green'),7);});}
/* a carved post (the ancestors' faces in bands), y0 to y0 + h */
function amfCarvedPost(x,z,y0,h,paint){W(x,y0,z,0,()=>{cyl('post',0,0,0,.16,h,P('post'),8);
 for(let k=0;k<3;k++){const y=h*(.25+k*.24);ellip('wood',0,y,0,.21,.13,.21,P('kauri'),0,8);if(paint)ring('plain',0,y-.12,0,.19,.025,P(k%2?'white':'red'));}
 sph('wood',0,h,0,.2,P('kauri'),.8,8);});}

/* ---------------------------------------------------------------- the chief's great house and its avenue */
function amfGreatHouse(){const D=AMFIX.PIECES.greatHouse,R=D.R,T=AMMOD.WALL_T,cz=D.cz,y0=D.mound,dw=D.door.w,dh=D.door.h;
 /* the mound, then the house's round wall of bark-lined daub, its posts, the tall cone and the spire */
 amNoCut(()=>{cyl('earth',0,0,cz,R+1.2,y0,P('earth'),24);ring('basalt',0,y0,cz,R+1.15,.12,P('basalt'));});
 amCutFloor(y0);
 const gap={b:0,w:dw,h:dh};
 amRingWall('daub',0,cz,R-T/2,T,y0,D.wallH,P('daubGrey'),[gap]);
 const n=Math.round(TAU*R/.62);for(let i=0;i<n;i++){const b=i/n*TAU;if(Math.abs(Math.atan2(Math.sin(b),Math.cos(b)))<(dw/2+.5)/R)continue;
  cyl('post',Math.sin(b)*(R+.1),y0,cz+Math.cos(b)*(R+.1),.1,D.wallH+.12,P('post'),6);}
 const yE=y0+D.wallH-.2,ap=y0+D.wallH+D.roofH,prof=[[R+.9,yE],[(R+.9)*.6,yE+(ap-yE)*.4],[(R+.9)*.26,yE+(ap-yE)*.76],[.12,ap]];
 amShell('thatch',0,cz,prof,28,P('sedge'),[],.28,{inMk:'bark',inCol:P('bark')});
 for(const f of[.22,.45,.68,.88])ring('rope',0,yE+(ap-yE)*f,cz,amProfR(prof,yE+(ap-yE)*f)+.02,.04,P('rope'));
 cyl('post',0,y0,cz,.26,D.wallH+D.roofH-.4,P('post'),10);                   /* the centre post */
 amSpire('post',0,ap-.4,cz,D.spire,{green:true,paint:true});
 amJambs(true,0,cz,R-T/2,0,y0,dw,dh,true);amLeaf('carved',0,cz,R-T/2,0,y0,dw,dh);
 for(const s of[-1,1])amfCarvedPost(s*(dw/2+.75),cz+R+.35,y0,2.4,true);  /* the door's guardian posts */
 /* the avenue: a beaten path between two rows of column pines, a ceremonial stone at its foot */
 const A=D.avenue,L=A.z1-A.z0;amNoCut(()=>{box('earth',0,0,(A.z0+A.z1)/2,A.w,.04,L,P('lateriteOchre'));
  for(let i=0;i<A.pines;i++){const z=A.z0+1.2+i*(L-2.4)/(A.pines-1);for(const s of[-1,1])amfPine(s*(A.w/2+A.gap*.55),z,9+((i*13+(s+1)*7)%5)*.6,i*2+s);}
  W(0,0,A.z1-1.2,0,()=>{box('basalt',0,0,0,1.3,.55,.8,P('basalt'));sph('green',0,.62,0,.22,P('green'),.7,8);});});
 door(0,0,A.z1,0,A.w,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the council shade */
function amfCouncilShade(){const D=AMFIX.PIECES.councilShade,hx=(D.L-D.W)/2,r=D.W/2;
 box('earth',0,0,0,D.L+1.2,.05,D.W+1.2,P('earth'));
 /* the posts on the oval, carved at the front */
 const pts=[];for(const s of[-1,1])for(let i=0;i<3;i++)pts.push([-hx+i*hx,s*(r-.1)]);pts.push([-hx-r+.1,0],[hx+r-.1,0]);
 for(const[x,z]of pts){if(z>0&&Math.abs(x)<.1)amfCarvedPost(x,z,0,D.postH,true);else cyl('post',x,0,z,.13,D.postH,P('post'),7);}
 for(const s of[-1,1])beam('post',[-hx-r*.7,D.postH,s*(r-.1)],[hx+r*.7,D.postH,s*(r-.1)],.14,P('post'),true,6);
 amHipThatch('thatch',D.L,D.W,D.postH-.05,D.ridge,P('sedge'),.6);
 /* the ring of log benches, open at the front, the Tziip's basalt seat at the back, the hearth */
 svNoWalk(()=>{const n=9;for(let i=0;i<n;i++){const a=PI*.3+i/(n-1)*PI*1.4,x=Math.sin(a)*(hx+1.6)*.9,z=Math.cos(a)*1.9;
   W(x,0,z,a+PI/2,()=>{beam('wood',[-.65,.2,0],[.65,.2,0],.2,P('kauri'),true,8);});}   /* a log laid on the ground (it stood on end 0.22 m up) */
  W(0,0,-r+.9,0,()=>{box('basalt',0,0,0,.9,.5,.6,P('basalt'));box('basalt',0,.5,-.24,.9,.6,.14,P('basalt'));});
  for(let i=0;i<5;i++){const a=i/5*TAU;sph('basalt',Math.cos(a)*.35,.06,Math.sin(a)*.35,.12,P('basalt'),.6,6);}smokeAt(0,.15,0,{r:.18,kind:'fire'});});
 door(0,0,D.d/2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the granary group */
function amfGranaries(){const D=AMFIX.PIECES.granaries;
 cyl('lime',0,0,0,2.2,.06,P('lime'),20);                                   /* the threshing floor of shell lime */
 for(let i=0;i<D.n;i++){const b=PI+i/D.n*TAU,x=Math.sin(b)*D.ring,z=Math.cos(b)*D.ring,Rg=D.R*(1+((i*5)%3)*.08);
  W(x,0,z,b+PI,()=>{for(const s of[[-1,-1],[1,-1],[1,1],[-1,1]])cyl('basalt',s[0]*Rg*.55,0,s[1]*Rg*.55,.13,D.stilt,P('basalt'),7);
   cyl('wood',0,D.stilt,0,Rg+.15,.1,P('kauri'),12);
   const y0=D.stilt+.1,prof=[[Rg,y0],[Rg*1.05,y0+D.domeH*.3],[Rg*.82,y0+D.domeH*.7],[Rg*.35,y0+D.domeH*.95],[.2,y0+D.domeH]];
   lathe('lmud',0,0,prof,14,P('daubWhite'));
   cyl('clay',0,y0+D.domeH-.02,0,.32,.12,P('clay'),10,.26);                  /* the hatch's clay lid */
   amVent('shutter',0,0,Rg*1.02,0,y0+.4,.45,.4);                           /* the side hatch, shuttered */
   cone('thatch',0,y0+D.domeH+.08,0,.5,.45,P('sedge'),8);});}
 /* the notched-log ladder leaning on the front granary */
 W(0,0,-D.ring+1.35,0,()=>{beam('post',[0,0,.55],[0,D.stilt+D.domeH*.9,-.05],.14,P('post'),true,6);});
 door(0,0,D.d/2,0,2.4,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the stepped platform shrine */
function amfPlatformShrine(){const D=AMFIX.PIECES.platformShrine,cz=D.cz,N=D.na,T=AMMOD.WALL_T,dw=D.door.w,dh=D.door.h;
 amNoCut(()=>{for(let k=0;k<D.tiers;k++){const s=D.base-2*D.step*k;box('rubble',0,k*D.rise,cz,s,D.rise,s,P('rubble'));
   for(const[ox,oz,w,d]of[[0,s/2,s,.06],[0,-s/2,s,.06],[s/2,0,.06,s],[-s/2,0,.06,s]])box('lime',ox,k*D.rise+.04,cz+oz,w+.02,D.rise-.08,d,P('travertine'));}});
 const y0=D.rise*D.tiers,topF=cz+D.base/2-D.step*(D.tiers-1),riser=.19,n=Math.ceil(y0/riser);
 svStair(0,topF+(n-1)*.27+.02,0,y0,PI,{style:'solid',mk:'lime',col:P('travertine'),w:2.0,riser:y0/n+1e-6});
 amCutFloor(y0);
 /* the na: white daub on a stadium, the hipped thatch, spires at the ridge ends, a carved door */
 W(0,y0,cz,0,()=>{amStadiumWall('daub',N.L,N.W,T,0,N.wallH,P('daubWhite'),0,dw,dh);
  amHipThatch('thatch',N.L,N.W,N.wallH-.08,N.ridge,P('sedge'),.5);
  const hx=(N.L-N.W)/2;for(const s of[-1,1])amSpire('post',s*hx,N.wallH+N.ridge-.25,0,1.8,{green:true,paint:true});
  amJambs(true,0,0,N.W/2-T/2,0,0,dw,dh,true);amLeaf('carved',0,0,N.W/2-T/2,0,0,dw,dh);
  amVent('louvre',0,0,N.W/2,PI,1.15,.5,.4);
  /* the censer before the door */
  svNoWalk(()=>{cyl('clay',0,0,N.W/2+.9,.2,.5,P('clay'),10,.14);smokeAt(0,.55,N.W/2+.9,{r:.08,kind:'fire'});});});
 door(0,0,topF+(n-1)*.27+.3,0,2.0,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the flame shrine at a hydrogen seep */
function amfFlameShrine(){const D=AMFIX.PIECES.flameShrine;
 box('earth',0,0,0,D.w-1,.04,D.d-1,P('earth'));
 /* the seep's ring of basalt and the pale flame (hydrogen burns nearly unseen: a faint blue sheet) */
 const n=11;for(let i=0;i<n;i++){const a=i/n*TAU;sph('basalt',Math.cos(a)*D.R,.12,Math.sin(a)*D.R,.24,P('basalt'),.7,7);}
 svNoWalk(()=>{cone('plain',0,.05,0,.32,.9,P('hflame'),9);smokeAt(0,.2,0,{r:.2,kind:'fire'});haloAt(0,.8,0,0xbcd4ff,false);});
 /* four carved posts, a ring of cord between them hung with shells */
 const hp=2.6;for(let i=0;i<4;i++){const a=PI/4+i*PI/2;amfCarvedPost(Math.cos(a)*D.posts,Math.sin(a)*D.posts,0,hp,true);}
 const rr=D.posts;ring('rope',0,hp-.25,0,rr,.03,P('rope'));
 for(let i=0;i<16;i++){const a=i/16*TAU,x=Math.cos(a)*rr,z=Math.sin(a)*rr;sph('shell',x,hp-.55,z,.07,P('shell'),1.3,6);
  beam('rope',[x,hp-.25,z],[x,hp-.5,z],.012,P('rope'),true,4);}   /* each shell on its own cord from the ring */
 /* the offering stones and a greenstone blade laid on one */
 for(let i=0;i<3;i++){const a=PI*.35+i*PI*.15;box('basalt',Math.sin(a)*2.2,0,Math.cos(a)*2.2,.6,.32,.45,P('basalt'));}
 ellip('green',Math.sin(PI*.5)*2.2,.36,Math.cos(PI*.5)*2.2,.18,.03,.07,P('green'),0,7);
 door(0,0,D.d/2,0,2.0,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the canoe shed */
function amfCanoeShed(){const D=AMFIX.PIECES.canoeShed,hx=D.L/2-.3,r=D.W/2;
 box('earth',0,0,0,D.L+.6,.04,D.W+.6,P('earth'));
 for(const s of[-1,1])for(let i=0;i<6;i++){const x=-hx+i*(2*hx)/5;cyl('post',x,0,s*(r-.15),.12,D.postH,P('post'),6);}
 for(const s of[-1,1])beam('post',[-hx-.2,D.postH,s*(r-.15)],[hx+.2,D.postH,s*(r-.15)],.14,P('post'),true,6);
 amHipThatch('palm',D.L,D.W,D.postH-.05,D.ridge,P('palm'),.55);
 /* two outrigger canoes on rests: the hull, the float, the booms */
 svNoWalk(()=>{for(const zc of[-1.1,1.0])W(0,0,zc,0,()=>{for(const s of[-1,1])box('post',s*3,0,0,.14,.45,.7,P('post'));
   ellip('wood',0,.68,0,4.4,.26,.34,P('kauri'),0,12);box('wood',0,.88,0,7.4,.05,.42,P('post'));
   ellip('wood',0,.62,-1.45,2.6,.1,.12,P('bark'),0,8);for(const s of[-1,1])beam('wood',[s*1.4,.95,0],[s*1.4,.68,-1.45],.07,P('post'),true,5);});
  /* the paddle rack and a hung net */
  W(-hx+.4,0,0,PI/2,()=>{box('post',0,1.1,0,2.4,.06,.08,P('post'));for(const s of[-1,1])box('post',s*1.24,0,0,.08,1.16,.08,P('post'));   /* the rack's two posts */for(let i=0;i<5;i++)box('wood',-1+i*.5,.25,.04,.1,1.5,.03,P('kauri'));});
  plane4('rope',[hx-.3,D.postH-.05,-r+.4],[hx-.3,D.postH-.05,r-.4],[hx-.3,.9,-r+.4],.02,P('rope'));});
 door(0,0,D.d/2,0,D.L-1,2.2);
 return{rooms:0};}

/* ---------------------------------------------------------------- the greenstone workshop */
function amfGreenstone(){const D=AMFIX.PIECES.greenstone,R=D.R,T=AMMOD.WALL_T,cx=D.cx,cz=D.cz,y0=.15,dw=D.door.w,dh=D.door.h;
 amNoCut(()=>cyl('earth',cx,0,cz,R+.55,y0,P('earth'),18));
 amCutFloor(y0);
 amRingWall('daub',cx,cz,R-T/2,T,y0,D.wallH,P('daubGrey'),[{b:0,w:dw,h:dh}]);
 const yE=y0+D.wallH-.2,ap=y0+D.wallH+D.roofH,prof=[[R+.6,yE],[(R+.6)*.6,yE+(ap-yE)*.42],[(R+.6)*.26,yE+(ap-yE)*.77],[.08,ap]];
 amShell('thatch',cx,cz,prof,20,P('sedge'),[],.22,{inMk:'bark',inCol:P('bark')});
 for(const f of[.3,.65])ring('rope',cx,yE+(ap-yE)*f,cz,amProfR(prof,yE+(ap-yE)*f)+.02,.035,P('rope'));
 amSpire('post',cx,ap-.3,cz,1.4,{green:true});
 amJambs(false,cx,cz,R-T/2,0,y0,dw,dh,false);amLeaf('plank',cx,cz,R-T/2,0,y0,dw,dh);
 amVent('shutter',cx,cz,R,PI*.6,1.1,.5,.4);
 /* the lean-to over the grinding bench, east of the door */
 const lx=cx+R+1.3,lz=cz+1.2;
 for(const[x,z]of[[lx+1.3,lz-1.3],[lx+1.3,lz+1.3]])cyl('post',x,0,z,.08,1.9,P('post'),6);
 plane4('palm',[lx-1.6,2.3,lz-1.6],[lx-1.6,2.3,lz+1.6],[lx+1.6,1.9,lz-1.6],.12,P('palm'));
 svNoWalk(()=>{W(lx,0,lz,PI/2,()=>{box('basalt',0,0,0,2.0,.55,.7,P('basalt'));box('basalt',-.4,.55,0,.9,.1,.5,P('rubble'));
   ellip('green',-.4,.68,0,.25,.06,.12,P('green'),.3,7);cyl('wood',.65,.55,0,.22,.3,P('kauri'),9,.2);});
  /* the river boulders of nephrite, one sawn, and the trough */
  for(const[x,z,s]of[[lx+.4,lz+2.2,.5],[lx-.6,lz+2.5,.38],[lx+1.1,lz+2.9,.3]])sph('green',x,s*.45,z,s,P('green'),.75,8);
  box('wood',cx-R-1.0,0,cz+1.6,.6,.4,1.6,P('kauri'));});
 door(cx,0,cz+R+.8,0,dw+.6,2.2);
 return{rooms:1};}

/* ---------------------------------------------------------------- the refuge mound */
function amfRefugeMound(){const D=AMFIX.PIECES.refugeMound,cz=D.cz,H=D.H;
 amNoCut(()=>{lathe('earth',0,cz,[[D.R0,0],[D.R0*.86,H*.45],[D.R1+.4,H*.92],[D.R1,H],[.05,H]],28,P('earth'));
  cyl('earth',0,H-.02,cz,D.R1,.02,P('lateriteOchre'),24);});
 const riser=.19,n=Math.ceil(H/riser),topZ=cz+D.R1-.1;
 svStair(0,topZ+(n-1)*.27+.02,0,H,PI,{style:'solid',mk:'earth',col:P('earth'),w:1.8,riser:H/n+1e-6});
 /* the palisade ring on the top, its gate open to the stair (a gate of split poles, swung in) */
 const Rp=D.R1-.35,np=Math.round(TAU*Rp/.32),gw=2.0;
 for(let i=0;i<np;i++){const b=i/np*TAU;if(Math.abs(Math.atan2(Math.sin(b),Math.cos(b)))<(gw/2)/Rp)continue;
  cone('post',Math.sin(b)*Rp,H,cz+Math.cos(b)*Rp,.13,1.8+((i*7)%3)*.12,P('post'),5);}
 ring('rope',0,H+1.1,cz,Rp,.03,P('rope'));
 svLeaf(Math.sin(.28)*Rp,H,cz+Rp,0,gw*.5,1.7,{mk:'wood',col:P('post'),t:.08,ajar:.85,locked:false,name:'palisade gate',split:false});
 /* the lookout on four posts with its ladder, the water jars under a lean-to */
 W(-2.2,H,cz-2.0,0,()=>{for(const s of[[-1,-1],[1,-1],[1,1],[-1,1]])cyl('post',s[0]*.8,0,s[1]*.8,.09,4.1,P('post'),6);
  box('wood',0,3.0,0,2.0,.1,2.0,P('kauri'));cone('thatch',0,3.95,0,1.6,1.1,P('sedge'),10);
  svStair(0,1.3,0,3.0,PI,{style:'ladder',mk:'post',col:P('post'),w:.6});});
 svNoWalk(()=>{W(2.4,H,cz-1.6,0,()=>{for(const s of[-1,1])cyl('post',s*1.1,0,-.8,.07,1.9,P('post'),6);
   plane4('palm',[-1.4,1.95,-1.1],[1.4,1.95,-1.1],[-1.4,1.4,1.0],.1,P('palm'));
   for(let i=0;i<5;i++)cyl('clay',-1+i*.5,0,0,.22,.62,P('clay'),10,.16);});});
 door(0,0,topZ+(n-1)*.27+.3,0,1.8,2.2);
 return{rooms:0};}

const AMF_DRAW={greatHouse:amfGreatHouse,councilShade:amfCouncilShade,granaries:amfGranaries,platformShrine:amfPlatformShrine,
 flameShrine:amfFlameShrine,canoeShed:amfCanoeShed,greenstone:amfGreenstone,refugeMound:amfRefugeMound};
const AMF_SEED={greatHouse:9501,councilShade:9502,granaries:9503,platformShrine:9504,flameShrine:9505,canoeShed:9506,greenstone:9507,refugeMound:9508};
function amfKey(id){return 'amf-'+id.replace(/[A-Z]/g,c=>'-'+c.toLowerCase());}
if(typeof defBuilding==='function')for(const id of AMFIX.ids){const D=AMFIX.PIECES[id],key=amfKey(id);AMF_DEFS.push(key);
 defBuilding({key,name:'Archmen '+D.name,seed:AMF_SEED[id],cut:!!D.room,w:D.w,d:D.d,h:D.h,budget:60000,
  tags:Object.assign({types:D.types.slice(),style:'archmen',role:D.role},D.job?{job:D.job}:{}),
  note:'Archmen fixed piece (kits/archmen/PLAN.md, A3; record AMFIX in 88q): '+D.name+(D.room?'; its room planned for kits/interiors':'; open, no rooms'),
  build(o){const it=AMFIX.item(id);
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=it;CURREC.amf=id;}
   const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
   const out=AMF_DRAW[id]();
   if(it)for(const r of it.rooms){for(const d of r.doors)amCut(1,1);
    if(!svixOn){let cx=0,cz=0;for(const p of r.poly){cx+=p[0];cz+=p[1];}cx/=r.poly.length;cz/=r.poly.length;amDressRoom(cx,r.y,cz,1.8);}}
   AMF_DRAWN.push({id,key,rooms:out.rooms});}});}
