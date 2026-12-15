/* ================================================================= SALT-THIRSTERS: the HQ's fixed pieces, the drawer and the defs (88s)
   [draw]. Each STHFIX piece (88q) drawn from its numbers. A chamber piece (court, stores, cistern, cages, forge) is shown on the
   sheet as a section of its barrel (the floor, the back wall, the back of the vault, its break), its partitions and what fills it;
   the culvert is the whole shell. Every doorway is a gap with a leaf in it; the court's two doors are planned rooms' doors and
   counted in KDOORCUT. A host composing the HQ places a chamber piece's contents in the culvert with o.inShell (no section). */
const STHF_DEFS=[];
/* a barrel section of length L along x: the invert, the back wall (its breaches cut: [{x, w, h}]), the back 40 % of the vault
   with its break [x0, x1] (broken edges, a fallen slab on the floor, the light falling in), the silt bank */
function sthSection(L,o){o=o||{};const B=STHMOD.BARREL,hz=B.w/2;
 sthNoCut(()=>{box('slab',0,-B.wall,0,L,B.wall,B.w+2*B.wall,P('slab'));
  sthWall('slab',P('slab'),-L/2,-hz-B.wall/2,L/2,-hz-B.wall/2,B.wall,0,B.h,(o.gaps||[]).map(g=>({at:g.x+L/2,w:g.w,h:g.h})));
  const vz=-hz+B.w*.2,vd=B.w*.4+B.wall,br=o.breakX;
  if(br){if(br[0]+L/2>.05)box('slab',(-L/2+br[0])/2,B.h,vz,br[0]+L/2,B.wall,vd,P('slabDark'));if(L/2-br[1]>.05)box('slab',(br[1]+L/2)/2,B.h,vz,L/2-br[1],B.wall,vd,P('slabDark'));
   for(const e of br)for(let k=0;k<3;k++)ellip('slab',e+(e===br[0]?.25:-.25),B.h+B.wall*.5,vz-vd/2+(k+.5)*vd/3,.3,.25,.3,P('slab'),k,5);
   if(!o.cleared){box('slab',(br[0]+br[1])/2+.4,0,.6,Math.min(3.2,(br[1]-br[0])*.5),.5,2.0,P('slabDark'),.35,0,.12);   /* the fallen piece of vault */
    ellip('earth',(br[0]+br[1])/2-.8,0,-.4,1.6,.35,1.2,P('silt'),0,8);}}                                  /* the sand blown in under it */
  else box('slab',0,B.h,vz,L,B.wall,vd,P('slabDark'));
  for(let x=-L/2+.6;x<L/2;x+=2.4)if(!(o.gaps||[]).some(g=>Math.abs(g.x-x)<g.w))box('iron',x,B.h*.55,-hz+.01,.08,.9,.012,P('rust'));
  if(o.bank!==false)ellip('earth',0,0,-hz+.6,L*.48,.22,.5,P('siltDark'),0,8);});}
/* a partition across a barrel at x (local to the piece): a sack-and-mud wall with a doorway and a hide in it (or a grille) */
function sthPartition(x,cz,o){o=o||{};const B=STHMOD.BARREL,t=.35,dw=o.w==null?1.0:o.w,dh=o.h==null?1.9:o.h,dz=o.dz==null?0:o.dz;
 sthWall('sack',P('sack'),x,cz-B.w/2,x,cz+B.w/2,t,0,o.top||B.h,[{at:B.w/2+dz,w:dw,h:dh}]);
 sthWallFace('sack',x,cz-B.w/2,x,cz+B.w/2,t,0,o.top||B.h,1,[{at:B.w/2+dz,w:dw,h:dh}]);
 sthJambs(o.leaf||'hide',x,0,cz+dz,PI/2,dw,dh,t);sthLeaf(o.leaf||'hide',x,0,cz+dz,PI/2,dw,dh,{name:o.name||'partition hide',locked:!!o.locked});
 door(x,0,cz+dz,PI/2,dw,dh);}

/* ---------------------------------------------------------------- the culvert: the whole shell */
function sthfCulvert(){const C=STHFIX.CULVERT,B=STHMOD.BARREL,L=C.L,hz=B.w/2,Z=C.z,zO=Z.south+hz+B.wall,ow=B.wall;
 const zs={north:Z.north,middle:Z.middle,south:Z.south};
 sthNoCut(()=>{box('slab',0,-ow,0,L,ow,2*zO,P('slab'));
  /* the walls: two outer, two inner with their breaches */
  const inner=(between)=>between[0]==='north'||between[1]==='north'?(Z.north+hz+ow/2):(Z.south-hz-ow/2);
  for(const z of[-zO+ow/2,zO-ow/2])sthWall('slab',P('slab'),-L/2,z,L/2,z,ow,0,B.h,[]);
  for(const zi of[Z.north+hz+ow/2,Z.south-hz-ow/2])sthWall('slab',P('slab'),-L/2,zi,L/2,zi,ow,0,B.h,
   C.breaches.filter(b=>inner(b.between)===zi).map(b=>({at:b.x+L/2,w:b.w,h:b.h})));
  /* the vault, barrel by barrel, open over the breaks */
  for(const k of['north','middle','south']){const z=zs[k],brs=C.breaks.filter(b=>b.barrel===k).sort((a,b)=>a.x0-b.x0);let x=-L/2;
   const span=(a,b)=>{if(b-a>.05)box('slab',(a+b)/2,B.h,z,b-a,ow,B.w+ow,P('slabDark'));};
   for(const b of brs){span(x,b.x0);x=b.x1;for(const e of[b.x0,b.x1])for(let q=0;q<3;q++)ellip('slab',e,B.h+ow*.5,z-hz+(q+.5)*B.w/3,.35,.28,.35,P('slab'),q,5);
    box('slab',(b.x0+b.x1)/2+.5,0,z+.4,Math.min(3.2,(b.x1-b.x0)*.4),.5,2.2,P('slabDark'),.3,0,.1);}
   span(x,L/2);}
  /* the headwalls and wing walls at both mouths, the embankment's slopes, drift sand on the top */
  for(const s of[-1,1]){box('slab',s*(L/2+.3),B.h,0,.6,1.0,2*zO+.8,P('slab'));
   for(const t of[-1,1])W(s*(L/2+.3),0,t*(zO+.2),0,()=>box('slab',s*2.2,0,t*2.2,.6,B.h+.6,6.2,P('slab'),s*t*PI/4));}
  for(const t of[-1,1])plane4('earth',[-L/2,B.h+ow,t*(zO+.05)],[L/2,B.h+ow,t*(zO+.05)],[-L/2,0,t*(zO+6.2)],.3,P('earth'));
  for(let i=0;i<7;i++)ellip('earth',-L/2+(i+.5)*L/7,B.h+ow,(i%3-1)*5,3.5,.18,2.2,P('silt'),i*.7,8);
  /* the cistern: the dam and the weir across the north barrel, the water 2 m deep between them, the dipping steps by the sluice */
  const D=C.dam,zN=Z.north;box('slab',D.x-.3,0,zN,.6,D.depth+.4,B.w,P('slab'));box('rubble',D.x1+.3,0,zN,.6,D.depth+.2,B.w,P('rubble'));
  box('water',(D.x+D.x1)/2,D.depth-.02,zN,D.x1-D.x-.6,.02,B.w-.02,P('water'));
  for(let k=0;k<5;k++)box('slab',-32,k*.4,zN+hz-.5-k*.35,1.2,.4,.7,P('slab'));});
 /* the sluice's grille door and its wheel-and-chain lock (court side); the two hide breaches */
 for(const b of C.breaches){const zi=b.between[0]==='north'||b.between[1]==='north'?(Z.north+hz+ow/2):(Z.south-hz-ow/2);
  sthLeaf(b.door,b.x,0,zi,0,b.w,b.h-.04,{locked:b.door==='grille',name:b.id==='sluice'?'the sluice grille':'breach hide'});
  if(b.door==='grille')W(b.x+b.w/2+.35,1.1,zi+ow/2+.05,0,()=>{ring('iron',0,0,0,.28,.03,P('iron'),0,PI/2,0);for(let q=0;q<4;q++)box('iron',0,-.28,0,.03,.56,.03,P('iron'),0,0,q*PI/4);
   for(let q=0;q<6;q++)ring('iron',-.2-q*.09,-.3-q*.05,.02,.04,.012,P('iron'),0,q%2?PI/2:0,0);});}
 /* the partitions, each with its doorway and hide */
 for(const p of C.partitions)sthPartition(p.x,zs[p.barrel],{top:B.h});
 /* the west mouths: the dam's end wall (north), doors to the market (middle) and the pen (south); the east: the gate, two walls */
 const mouthWall=(x,z,gap)=>{sthWall('rubble',P('rubble'),x,z-hz,x,z+hz,.5,0,B.h,gap?[{at:hz,w:gap.w,h:gap.h}]:[]);
  if(gap){sthJambs('cart',x,0,z,PI/2,gap.w,gap.h,.5);sthLeaf(gap.leaf,x,0,z,PI/2,gap.w,gap.h,{name:gap.name});door(x,0,z,PI/2,gap.w,gap.h);}};
 mouthWall(-L/2+.25,Z.north,null);mouthWall(-L/2+.25,Z.middle,{w:1.2,h:2.0,leaf:'cart',name:'the west door (the market)'});
 mouthWall(-L/2+.25,Z.south,{w:1.4,h:2.1,leaf:'cart',name:'the pen door'});
 mouthWall(L/2-.25,Z.north,null);mouthWall(L/2-.25,Z.south,null);
 W(L/2-.25,0,Z.middle,PI/2,()=>sthfGate({inShell:true}));
 sthDress('waterskin',L/2+2.2,0,Z.middle+3.6,0);}

/* ---------------------------------------------------------------- the court and its vault */
function sthfCourt(o){const P0=STHFIX.PIECES.court,B=STHMOD.BARREL,L=P0.L,hz=B.w/2;o=o||{};
 if(!o.inShell)sthSection(L,{breakX:P0.breakX,gaps:[{x:-1,w:1.2,h:2}],cleared:true,bank:false});   /* the band cleared the court's floor */
 /* the light shaft's pool on the floor, the dais of slabs at the back under it, the seat: a cart bench on salt sacks */
 const Dd=P0.dais;sthNoCut(()=>{box('slab',Dd.x,0,-hz+Dd.d/2,Dd.w,.4,Dd.d,P('slab'));box('slab',Dd.x,.4,-hz+Dd.d*.4,Dd.w-2,.25,Dd.d*.7,P('slabDark'));});
 W(-1,.65,-hz+.7,0,()=>{for(let i=0;i<3;i++)ellip('sack',-.7+i*.7,.22,0,.34,.2,.3,P('sackSalt'),0,7);box('wood',0,.45,0,2.0,.1,.6,P('plank'));
  box('wood',0,.55,-.28,2.0,.7,.08,P('plank'));for(const s of[-1,1])box('wood',s*.98,.55,0,.06,.4,.6,P('plank'));box('goathair',0,.56,0,1.8,.03,.5,P('goathair'));});
 sthDress('waterskin',1.8,.4,-hz+.6,0);
 /* the rugs, the hearth, the Train seals nailed on the wall */
 box('goathair',-1,.01,.4,5.2,.02,2.4,P('goathair'));box('stripe',-1,.02,.4,4.4,.02,1.6,P('stripe'));
 W(3.5,0,.4,0,()=>{for(let i=0;i<5;i++){const a=i/5*TAU;sph('rubble',Math.cos(a)*.3,.07,Math.sin(a)*.3,.11,P('rubble'),.7,6);}smokeAt(0,.2,0,{r:.15,kind:'fire'});});
 for(let i=0;i<3;i++)W(-5+i*1.1,2.6,-hz+.02,0,()=>sthDress('sealBoard',0,0,0,0));
 /* the vault in the dais's front (its own piece), the partitions at both ends with their doors */
 W(-1,0,1.1,0,()=>sthfVault({inCourt:true}));
 if(!o.inShell)for(const s of[-1,1])sthPartition(s*(L/2-.2),0,{name:'court hide'});}
function sthfVault(o){const P0=STHFIX.PIECES.vault,S=STHFIX.stock(),n=Math.min(P0.n,S.chests);o=o||{};
 const iw=P0.w-.5,id=P0.d-.5;
 sthNoCut(()=>{for(const s of[-1,1]){box('slab',0,-.14,s*(P0.d/2-.12),P0.w,.14,.24,P('slab'));box('slab',s*(P0.w/2-.12),-.14,0,.24,.14,P0.d,P('slab'));
   box('slab',0,-.95,s*(id/2+.05),iw,.95,.1,P('slabDark'));box('slab',s*(iw/2+.05),-.95,0,.1,.95,id,P('slabDark'));}
  box('slab',0,-1.0,0,iw,.05,id,P('slabDark'));});
 for(let i=0;i<n;i++)W(-.75+(i%3)*.75,-.95,-.32+Math.floor(i/3)*.64,0,()=>{box('wood',0,0,0,.66,.42,.42,P('plank'));for(const f of[-.22,.22])box('iron',f,0,0,.05,.44,.44,P('iron'));
  box('iron',0,.2,.22,.1,.1,.02,P('iron'));});
 /* the grille over the pit, chained shut, flush with the floor */
 for(let k=0;k<7;k++)box('iron',-P0.w/2+.35+k*(P0.w-.7)/6,-.05,0,.05,.05,P0.d-.4,P('iron'));
 box('iron',0,-.05,0,P0.w-.6,.05,.05,P('iron'));ring('iron',P0.w/2-.4,-.04,0,.08,.015,P('iron'),0,0,0);}

/* ---------------------------------------------------------------- the dry store and the cistern */
function sthfStores(o){const P0=STHFIX.PIECES.stores,B=STHMOD.BARREL,L=P0.L,hz=B.w/2,S=STHFIX.stock();o=o||{};
 if(!o.inShell)sthSection(L,{});
 /* the jars in rows against the back wall (the passage along the front kept clear), the salt on slab pallets at the east end */
 const sp=.5,rows=Math.floor((B.w-STHMOD.PASSAGE)/sp),xs=-L/2+.6,xe=L/2-4.2,per=Math.floor((xe-xs)/sp);let n=0;
 for(let c=0;c<per&&n<S.jars;c++)for(let r=0;r<rows&&n<S.jars;r++,n++){const x=xs+c*sp,z=-hz+.35+r*sp;cyl('clay',x,0,z,.22,.66,P('clay'),8,.15);cyl('wood',x,.66,z,.12,.03,P('plank'),6);}
 W(L/2-2.4,0,-hz+1.6,0,()=>{let m=0;for(let p=0;p<3&&m<S.sacks;p++){box('slab',0,0,-1.1+p*1.1,3.6,.12,1.0,P('slab'));
  for(let k=0;k<20&&m<S.sacks;k++,m++){const lay=Math.floor(k/10),q=k%10,x=-1.55+(q%5)*.78,z=-1.1+p*1.1+(q<5?-.22:.22);
   ellip('sack',x,.27+lay*.3,z,.36,.15,.2,P('sackSalt'),0,6);}}});
 STHK.stock={jars:n,jarsNeeded:S.jars,sacks:Math.min(S.sacks,60),sacksNeeded:S.sacks};
 if(!o.inShell)for(const s of[-1,1])sthPartition(s*(L/2-.2),0,{name:'store hide'});}
function sthfCistern(o){const P0=STHFIX.PIECES.cistern,B=STHMOD.BARREL,L=P0.L,hz=B.w/2;o=o||{};
 if(!o.inShell)sthSection(L,{});
 sthNoCut(()=>{box('slab',-L/2+.3,0,0,.6,P0.depth+.4,B.w,P('slab'));box('rubble',L/2-.3,0,0,.6,P0.depth+.2,B.w,P('rubble'));
  box('water',0,P0.depth-.02,0,L-1.2,.02,B.w-.02,P('water'));
  for(let k=0;k<5;k++)box('slab',11,k*.4,hz-.5-k*.35,1.2,.4,.7,P('slab'));});
 /* the dipping gear: a skin bucket on a rope from a pole over the steps, the jars waiting */
 W(11,0,hz-.2,0,()=>{beam('post',[0,0,.2],[0,3.2,-1.4],.06,P('post'),true,6);beam('rope',[0,3.2,-1.4],[0,P0.depth+.3,-1.4],.01,P('rope'),true,4);
  ellip('hide',0,P0.depth+.25,-1.4,.18,.22,.18,P('hide'),0,7);});
 sthJars('water',2,13.5,hz+.3,0);}

/* ---------------------------------------------------------------- the cells and the forge */
function sthfCages(o){const P0=STHFIX.PIECES.cages,B=STHMOD.BARREL,L=P0.L,hz=B.w/2,n=P0.cells,cw=(L-1.2)/n,zf=-hz+2.6;o=o||{};
 if(!o.inShell)sthSection(L,{});
 for(let i=0;i<n;i++){const x0=-L/2+.6+i*cw,x1=x0+cw,cx=(x0+x1)/2;
  /* the grille front with its locked grille door, the grille side, straw and a bucket */
  const dw=P0.door.w,dh=P0.door.h;
  for(let x=x0+.1;x<x1;x+=.16)if(Math.abs(x-cx)>dw/2+.05)box('iron',x,0,zf,.03,2.2,.03,P('iron'));
  for(const y of[.1,1.1,2.2])box('iron',cx,y,zf,cw,.04,.04,P('iron'));
  if(i<n-1)for(let z=-hz+.1;z<zf;z+=.16)box('iron',x1,0,z,.03,2.2,.03,P('iron'));
  sthLeaf('grille',cx,0,zf,0,dw,dh,{locked:true,name:'cell door'});door(cx,0,zf,0,dw,dh);
  ellip('frond',cx,.02,-hz+1.1,cw*.35,.08,.8,P('frond'),0,6);cyl('clay',x1-.4,0,-hz+.4,.16,.32,P('clay'),8,.12);}
 /* the chains on the back wall */
 for(let i=0;i<n;i++)for(let q=0;q<5;q++)ring('iron',-L/2+.6+(i+.5)*cw,1.4-q*.09,-hz+.04,.04,.012,P('iron'),0,q%2?PI/2:0,0);
 if(!o.inShell)for(const s of[-1,1])sthPartition(s*(L/2-.2),0,{name:'cells hide'});}
function sthfForge(o){const P0=STHFIX.PIECES.forge,B=STHMOD.BARREL,L=P0.L,hz=B.w/2,mx=(P0.breakX[0]+P0.breakX[1])/2;o=o||{};
 if(!o.inShell)sthSection(L,{breakX:P0.breakX});
 /* the hearth under the smoke hole: a slab box, its fire, the hide bellows; the rail-iron anvil on a slab; the quench jar */
 W(mx,0,-hz+1.2,0,()=>{box('slab',0,0,0,1.6,.8,1.2,P('slab'));box('rubble',0,.8,0,1.2,.12,.8,P('rubble'));smokeAt(0,1.0,0,{r:.25,kind:'fire'});
  W(-1.3,.35,0,0,()=>{ellip('hide',0,.2,0,.42,.16,.3,P('hide'),0,8);box('wood',0,.04,0,.9,.04,.6,P('plank'));box('wood',0,.38,0,.9,.04,.6,P('plank'));beam('post',[.45,.4,0],[.95,.9,0],.03,P('post'),true,5);});});
 W(mx+1.8,0,-.2,0,()=>{box('slab',0,0,0,.7,.55,.6,P('slab'));box('iron',0,.55,0,.9,.18,.14,P('iron'));box('iron',.42,.6,0,.2,.08,.08,P('iron'));});
 W(mx-2.2,0,.2,0,()=>{cyl('clay',0,0,0,.32,.7,P('clay'),10,.26);box('water',0,.66,0,.42,.01,.42,P('water'));});
 /* the tool rack, the charcoal sacks, the scrap pile waiting to be worked */
 W(mx+3.5,0,-hz+.05,0,()=>{box('wood',0,1.0,0,1.4,.06,.08,P('plank'));for(let i=0;i<5;i++)box('iron',-.55+i*.27,.5,.06,.04,.6,.02,P('iron'));});
 for(let i=0;i<3;i++)ellip('sack',mx-4.2+i*.65,.3,-hz+.5,.3,.3,.26,P('goathair'),0,6);
 for(let i=0;i<6;i++)box(i%2?'sheet':'iron',mx+3.2+(i%3)*.4,.05+Math.floor(i/3)*.1,1.3,.8,.05,.3,P(i%2?'sheet':'rust'),i*.6,0,.1);
 if(!o.inShell)for(const s of[-1,1])sthPartition(s*(L/2-.2),0,{name:'forge hide'});}

/* ---------------------------------------------------------------- outside: the market, the pen, the gate, the hide, the cairn */
function sthfMarket(){const P0=STHFIX.PIECES.market;
 for(const s of[-1,1])W(s*3.4,0,-.6,0,()=>{for(const a of[-1,1])for(const b of[-1,1])cyl('post',a*2.4,0,b*1.8,.06,2.6+(b<0?.4:0),P('post'),6);
  plane4('stripe',[-2.6,3.0,-2.0],[2.6,3.0,-2.0],[-2.6,2.6,2.0],.03,P('stripe'));
  box('slab',0,0,-.6,3.6,.75,.9,P('slab'));for(let i=0;i<3;i++)ellip('sack',-1.1+i*1.1,.95,-.6,.32,.22,.28,P(i%2?'sackSalt':'sack'),0,6);});
 /* the steelyard on its tripod, its hooked beam and counterweight */
 W(0,0,2.6,0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;beam('post',[Math.cos(a)*.9,0,Math.sin(a)*.9],[0,2.6,0],.05,P('post'),true,6);}
  beam('iron',[-.9,2.3,0],[1.1,2.4,0],.03,P('iron'),true,6);beam('rope',[-.8,2.3,0],[-.8,1.4,0],.01,P('rope'),true,4);ellip('sack',-.8,1.2,0,.3,.24,.26,P('sack'),0,6);
  sph('iron',.95,2.2,0,.1,P('iron'),1,6);});
 sthJars('water',4,-4.5,3.4,0);sthSalt(6,4.2,3.4,0);sthDress('cloak',6.4,0,-4.2,0);}
function sthfPen(){const P0=STHFIX.PIECES.pen,rx=P0.w/2-1.2,rz=P0.d/2-1.2;
 /* a ring of wrecked wagons and rubble walling, a rail gate toward the culvert (+z) */
 const N=14;for(let i=0;i<N;i++){const a=i/N*TAU;if(Math.abs(Math.atan2(Math.cos(a),Math.sin(a)))<.18)continue;
  const x=Math.cos(a)*rx,z=Math.sin(a)*rz,yaw=Math.atan2(-Math.sin(a)*rx,Math.cos(a)*rz);
  W(x,0,z,yaw+PI/2,()=>{if(i%3===0){box('wood',0,.3,0,2.6,.6,1.2,P('plank'),0,0,.25);ring('wood',1.0,.55,.62,.55,.05,P('plank'),0,0,0);}
   else{box('rubble',0,0,0,2.9,.95,.7,P('rubble'));for(let k=0;k<4;k++)ellip('rubble',-1.1+k*.75,1.0,0,.3,.18,.3,P('rubble'),k,5);}});}
 W(0,0,rz,0,()=>{for(const s of[-1,1])cyl('post',s*1.4,0,0,.08,1.6,P('post'),6);for(const y of[.5,1.0,1.4])beam('post',[-1.4,y,0],[1.4,y,0],.04,P('post'),true,5);});
 W(-3,0,-2,0,()=>{box('slab',0,0,0,3.0,.55,.8,P('slab'));box('water',0,.5,0,2.7,.01,.55,P('water'));});
 ellip('frond',3.4,.3,-2.5,1.4,.5,1.0,P('frond'),.4,8);sthSaddleRack(4.2,1.8,PI/2);}
function sthfGate(o){const P0=STHFIX.PIECES.gate,B=STHMOD.BARREL,hz=B.w/2,dw=P0.door.w,dh=P0.door.h;o=o||{};
 /* the barrel's mouth as its frame (on the sheet), the wall across it of slab and sack, the plank door and its grille wicket */
 if(!o.inShell)sthNoCut(()=>{for(const s of[-1,1])box('slab',s*(hz+B.wall/2),0,0,B.wall,B.h,P0.d,P('slab'));box('slab',0,B.h,0,B.w+2*B.wall,B.wall,P0.d,P('slabDark'));
  box('slab',0,-B.wall,0,B.w+2*B.wall,B.wall,P0.d,P('slab'));});
 sthWall('slab',P('slab'),-hz,0,hz,0,.5,0,B.h,[{at:hz,w:dw,h:dh}]);
 sthWallFace('sack',-hz,0,hz,0,.5,2.4,B.h-2.4,1,[]);
 sthJambs('grille',0,0,0,0,dw,dh,.5);
 sthLeaf('plank',0,0,0,0,dw,dh,{locked:true,ajar:0,name:'the gate'});
 /* the wicket: a grille in the leaf at eye height, a hide behind it */
 box('hide',0,1.35,.07,P0.wicket.w,P0.wicket.h*.6,.02,P('hide'));for(let k=0;k<4;k++)box('iron',-.22+k*.15,1.3,.09,.025,.5,.025,P('iron'));
 door(0,0,.25,0,dw,dh);
 /* the lookout's slot above the door and the dust-cloak hung over the mouth */
 W(0,3.0,.27,0,()=>{box('wood',0,0,0,1.2,.08,.05,P('plank'));box('iron',0,.08,0,1.0,.22,.03,P('iron'));});
 if(!o.inShell)sthDress('cloak',hz+1.1,0,1.2,0);}
function sthfHide(){const R=1.6;
 for(let i=0;i<12;i++){const a=i/12*TAU;if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a))-PI/2)<.4)continue;
  W(Math.cos(a)*R,0,Math.sin(a)*R,PI/2-a,()=>{box('rubble',0,0,0,.95,.9,.55,P('rubble'));ellip('rubble',0,1.0,0,.4,.16,.3,P('rubble'),i,5);});}
 for(const s of[[-1,-1],[1,-1],[1,1],[-1,1]])cyl('post',s[0]*1.1,0,s[1]*1.1,.04,1.9,P('post'),5);box('sack',0,1.9,0,2.6,.03,2.6,P('cloak'));
 cyl('hide',.6,0,-.7,.12,.45,P('hide'),7,.06);beam('post',[-.7,0,-.6],[-.4,2.0,-.9],.025,P('post'),true,5);}
function sthfCairn(){for(let k=0;k<5;k++){const r=1.0-k*.17;for(let i=0;i<Math.max(1,8-k*2);i++){const a=i/Math.max(1,8-k*2)*TAU+k;
   ellip('rubble',Math.cos(a)*r*.7,.15+k*.28,Math.sin(a)*r*.7,.28,.17,.24,P(k%2?'rubble':'kershef'),a,5);}}
 sthDress('waterskin',.15,1.2,.05,0);sthJars('water',2,0,1.15,0);}
function sthfBarricade(){for(let i=0;i<3;i++)W(-3.2+i*3.2,0,(i%2?.5:-.3),(i-1)*.35,()=>{box('wood',0,.2,0,2.8,.75,1.4,P('plank'),0,0,i%2?.5:-.4);
  ring('wood',.9,.6,.75,.58,.05,P('plank'),0,0,0);for(let k=0;k<6;k++)box('wood',.9,.6,.75,.04,1.1,.04,P('plank'),0,0,k*PI/6);});
 for(let i=0;i<5;i++)ellip('sack',-4+i*2,.25,1.4,.38,.25,.3,P('sack'),i,6);
 for(let i=0;i<4;i++)ellip('frond',-3.6+i*2.4,.35,-1.3,.9,.35,.5,P('frond'),i,6);}

const STHF_DRAW={culvert:sthfCulvert,court:sthfCourt,vault:sthfVault,stores:sthfStores,cistern:sthfCistern,cages:sthfCages,forge:sthfForge,
 market:sthfMarket,pen:sthfPen,gate:sthfGate,hide:sthfHide,cairn:sthfCairn,barricade:sthfBarricade};
function sthfMakeDef(id,seed){const P0=STHFIX.PIECES[id],key='sthf-'+id;STHF_DEFS.push(key);
 defBuilding({key,name:'Salt-Thirsters '+P0.name,seed,cut:true,w:P0.w,d:P0.d,h:P0.h,front:{},budget:id==='culvert'?140000:id==='stores'?60000:40000,
  tags:{types:P0.types.slice(),role:P0.role},
  note:'Salt-Thirsters HQ piece (STHFIX, kits/salt-thirsters PLAN.md S3): '+P0.name,
  build(o){o=o||{};const it=STHFIX.item(id);
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=it;CURREC.sthf=id;}
   if(it&&!o.inShell)for(const r of it.rooms)for(const d of r.doors)sthCut(1,1);
   STHF_DRAW[id](o);STHK.fixed.push({id,key});}});}
if(typeof defBuilding==='function'){let sd=9520;for(const id of STHFIX.ids)sthfMakeDef(id,sd++);}
