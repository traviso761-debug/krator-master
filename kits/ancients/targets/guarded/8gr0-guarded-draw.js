// ================================================================= TARGET guarded — the five guarded ruins of Greater Xanadu, drawn
// openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md (R3-R7). The sites are core/delve records (core/delve/sites/30-delve-xanadu.js,
// KDELVE.SITES.xanadu()): this fragment registers each one with KDELVE.register (core/tags, before anything is drawn) and draws
// FROM the records: every cell, every link's opening, every hazard that has a body, every guardian, every find. A builder
// decides nothing about where things go; the site file does.
//
// HOW A CELL IS DRAWN (the page's simplifications, owed to the 1:1 ground and the interiors pass):
//  - every room is laid AT GRADE on the kit's flat ground (the site file's heights are the as-built levels: the bunker's rooms 6 m
//    down, the Stack's platform 1.1 km down). A cell more than 40 m down is not drawn; its guardians and finds are counted in
//    GR.stat.deep, and the shaft's cage at its head stands for it.
//  - a room is four concrete walls and a floor; as a ruin about a third of the roofs have fallen in (the slabs lie on the floor,
//    the walls broken down to a jagged line), chosen by KRAND on (site, cell), never by draw order.
//  - every link's opening is DRAWN (the owner, 2026-12-10: no void doors or windows): a leaf in a frame on the wall facing the
//    other cell (door, blast door, pressure door with its wheel, slatted shutter, grille, gate, hatch), a ladder up the thing it
//    climbs, a stair or a ramp; its state from the record (open leaves stand open on their hinge, a cycling blast door half up).
//  - guardians are the kits' own models (KratorMechs for the Ancient keepers and hunters and the Stalkers; KratorExtraplanar for
//    the Haloed and, through its registry, the presence and the void); the Begging Bowl's tear is drawn OPEN, as on a pass.
//  - the ruin is watched by core/ruins (KRUINS.watch): the models, the portal and the phenomena are decor, not wreckage.
const GR={sites:null,T:null,XR:null,reg:{},stat:{sites:0,cells:0,deep:0,openings:0,guardians:0,phenomena:0,portals:0,finds:0,mines:0}};
const GR_SEED=9140;
function grU(sid,a,b){return KRAND.unit(KRAND.hash(KRAND.child(GR_SEED,sid),a|0,b|0));}
function grHashStr(s){let h=0;for(let i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))|0;return h;}
function grSites(){if(!GR.sites){GR.sites={};for(const s of KDELVE.SITES.xanadu())GR.sites[s.id]=s;
  GR.T=KTAGS.guarded||(KTAGS.guarded=KTAGS.create({build:'ancients-guarded'}));
  if(typeof KratorExtraplanar!=='undefined')GR.XR=KratorExtraplanar.registry.create({tags:GR.T});}
 return GR.sites;}
const GR_RED=new THREE.Color(1,.16,.1),GR_AMBER=new THREE.Color(1,.62,.2);
const GR_LIGHT={strips:1,glow:1.25,dim:.5,dark:0};
// the decor flag: a model, a portal or a phenomenon is not a structure, so core/ruins leaves it out
function grDecor(g){g.traverse(m=>{m.userData.decor=true;m.userData.probeSkip=true;});return g;}

// ---------------------------------------------------------------- a room: four walls, a floor, a roof (or the roof fallen in)
function grRoom(S,c,O,d,cover){const sid=S.id,X=O[0]+c.at[0],Z=O[2]+c.at[2],w=c.size[0],dp=c.size[2],H=cover?cover.y:Math.max(3,c.size[1]);
 const B='boxCR',k=grHashStr(c.id),fell=!cover&&!c.kept&&d>0&&grU(sid,k,1)<.34,t=.6;
 kput(B,[X,.1,Z],null,[w,.2,dp],null);
 const wall=(x,z,L,alongX,n)=>{   // a wall centred at x,z, L long; broken into n jagged spans when the roof has fallen
  if(!fell){kput(B,[x,H/2,z],null,alongX?[L+t,H,t]:[t,H,L+t],null);return;}
  for(let i=0;i<n;i++){const hh=H*(.42+.55*grU(sid,k,10+i+(alongX?0:20)+Math.round(x*3+z*7))),l=(L+t)/n,o=-((L+t)/2)+l*(i+.5);
   kput(B,[alongX?x+o:x,hh/2,alongX?z:z+o],null,alongX?[l,hh,t]:[t,hh,l],null);}};
 wall(X,Z-dp/2,w,true,3);wall(X,Z+dp/2,w,true,3);wall(X-w/2,Z,dp,false,2);wall(X+w/2,Z,dp,false,2);
 if(!cover){if(!fell)kput(B,[X,H+.25,Z],null,[w+t,.5,dp+t],null);
  else{const a=(grU(sid,k,3)-.5)*.5;   // the roof lies on the floor in two pieces, flat, turned a little (seated: floor top .2 + half .25)
   kput(B,[X-w/4,.45,Z-dp*.05],qEuler(0,a,0),[w*.46,.5,dp*.8],null);kput(B,[X+w/4,.45,Z+dp*.05],qEuler(0,-a*.7,0),[w*.42,.5,dp*.75],null);}}
 // the lights: a strip round the room under its ceiling (lit, dim or dead by the record's light)
 const L=GR_LIGHT[c.light]!=null?GR_LIGHT[c.light]:0,y=Math.min(H-.5,3.2),col=L>0?CYAN.clone().multiplyScalar(Math.min(1,L)):DEAD;
 kput('strip',[X,y,Z-dp/2+t/2+.1],null,[w-1.2,1,1],col);kput('strip',[X,y,Z+dp/2-t/2-.1],null,[w-1.2,1,1],col);
 if(c.light==='glow')kput('strip',[X-w/2+t/2+.1,y,Z],qEuler(0,Math.PI/2,0),[dp-1.2,1,1],CYAN);
 GR.stat.cells++;return {x:X,z:Z,H:fell?0:H,top:fell?.7:H+.5,fell};}

// ---------------------------------------------------------------- the openings, every one drawn
// P: the point on the wall line, n: the outward normal [nx, nz] (the leaf stands proud of the wall on that side)
function grOpening(kind,state,P,n,H,d){GR.stat.openings++;
 const yaw=Math.atan2(n[0],n[1]),q=qEuler(0,yaw,0),ox=n[0]*.42,oz=n[1]*.42,tx=n[1],tz=-n[0];   // t: along the wall
 const at=(u,y,o)=>[P[0]+ox+tx*u+n[0]*(o||0),y,P[1]+oz+tz*u+n[1]*(o||0)];
 const frame=(w,h)=>{kput('boxCR',at(-w/2-.2,h/2),q,[.4,h,.3],null);kput('boxCR',at(w/2+.2,h/2),q,[.4,h,.3],null);kput('boxCR',at(0,h+.2),q,[w+.8,.4,.3],null);};
 const leaf=(w,h,y0,th,mat)=>kput(mat||'boxR',at(0,y0+h/2,.05),q,[w,h,th||.12],null);
 const open=state==='open';
 if(kind==='door'){frame(1.3,2.3);if(open)kput('boxR',at(-.65,1.15,.65),qEuler(0,yaw+Math.PI/2,0),[1.2,2.2,.08],null);else leaf(1.2,2.2,.05);return;}
 if(kind==='blast-door'){const h=3.6;frame(4.2,h+.2);const up=state==='cycling'?1.4:open?h-.4:0;leaf(4,h,up,.6);
  if(up>0)kput('strip',at(0,.15,.4),q,[4,1,1],GR_AMBER);return;}   // the warning strip on the sill under a raised door
 if(kind==='pressure-door'){frame(2.1,2.5);const up=state==='cycling'?.9:0;leaf(2,2.4,up,.3);
  kput('tube',at(0,up+1.2,.3),qEuler(Math.PI/2,0,0).premultiply(q),[.45,.12,.45],null);return;}   // the wheel
 if(kind==='shutter'){const h=state==='cycling'?2.2:3,w=3;frame(w,3.1);for(let i=0;i<7&&i*.44<h;i++)kput('boxR',at(0,3-.22-i*.44,.06),q,[w,.4,.08],null);return;}
 if(kind==='grille'||kind==='gate'){const w=kind==='gate'?3:2,h=2.2;frame(w,h+.1);for(let i=0;i<=w/.25;i++)kput('strutR',at(-w/2+i*.25,h/2,.06),q,[.06,h,.06],null);
  kput('strutR',at(0,.1,.06),q,[w,.08,.08],null);kput('strutR',at(0,h,.06),q,[w,.08,.08],null);return;}
 if(kind==='hatch'){frame(1.2,1.3);leaf(1.1,1.2,.05,.15);return;}
 if(kind==='breach'){for(let i=0;i<4;i++)kput('rubble',at((i-1.5)*.6,.3,.4),null,[.6,.5,.5],null);return;}
}
// a ladder against a face: rails and rungs from the ground to h
function grLadder(P,n,h){const q=qEuler(0,Math.atan2(n[0],n[1]),0),tx=n[1],tz=-n[0],o=.25;GR.stat.openings++;
 for(const s of [-.25,.25])kput('strutR',[P[0]+n[0]*o+tx*s,h/2,P[1]+n[1]*o+tz*s],q,[.06,h,.06],null);
 for(let y=.3;y<h;y+=.3)kput('strutR',[P[0]+n[0]*o,y,P[1]+n[1]*o],q,[.5,.04,.04],null);}
function grStair(P,n,h){const q=qEuler(0,Math.atan2(n[0],n[1]),0),k=Math.max(2,Math.ceil(h/.3));GR.stat.openings++;
 for(let i=0;i<k;i++){const y=(i+1)*h/k,o=(k-i-.5)*.32;kput('boxCR',[P[0]+n[0]*o,y/2,P[1]+n[1]*o],q,[1.6,y,.32],null);}}
function grRamp(P,n,h,w){const L=h*3,len=Math.hypot(L,h),a=Math.atan2(h,L),yaw=Math.atan2(n[0],n[1]);GR.stat.openings++;
 const q=qEuler(0,yaw,0).multiply(qEuler(a,0,0));   // tilted about the wall's axis: up toward the wall
 kput('boxCR',[P[0]+n[0]*L/2,h/2,P[1]+n[1]*L/2],q,[w,.5,len],null);}

// the point on cell A's edge that faces cell B, and the normal there (toward B); dx = dz = 0 (B over A): A's +x face
function grFace(A,B){const ax=A.at[0],az=A.at[2],w=A.size[0],dp=A.size[2];let dx=B.at[0]-ax,dz=B.at[2]-az;if(!dx&&!dz)dx=1;
 if(Math.abs(dx)*dp>=Math.abs(dz)*w){const s=Math.sign(dx);return {p:[ax+s*w/2,Math.max(az-dp/2+1.6,Math.min(az+dp/2-1.6,B.at[2]))],n:[s,0]};}
 const s=Math.sign(dz);return {p:[Math.max(ax-w/2+1.6,Math.min(ax+w/2-1.6,B.at[0])),az+s*dp/2],n:[0,s]};}

// ---------------------------------------------------------------- the outside cells
function grMast(X,Z,h,w,d){const r=w/2;for(const [sx,sz] of [[-1,-1],[1,-1],[1,1],[-1,1]])kput('strutR',[X+sx*r,h/2,Z+sz*r],null,[.3,h,.3],null);
 for(let y=3;y<h;y+=4)for(const [a,b] of [[[-r,-r],[r,-r]],[[r,-r],[r,r]],[[r,r],[-r,r]],[[-r,r],[-r,-r]]])
  kput('strutR',[X+(a[0]+b[0])/2,y,Z+(a[1]+b[1])/2],null,[Math.abs(b[0]-a[0])+.3,.2,Math.abs(b[1]-a[1])+.3],null);
 kput('boxR',[X,h+.6,Z],null,[w+.6,1.2,w+.6],null);kput('strip',[X,h+1.25,Z],null,[w,1,1],d>0?DEAD:CYAN);}
function grPit(X,Z,r,d,aim){const n=12;for(let i=0;i<n;i++){const th=(i+.5)/n*TAU,h=d>0?1.1+.5*grU('pit',Math.round(X+Z),i):1.6;
  kput('boxCR',[X+r*Math.cos(th),h/2,Z+r*Math.sin(th)],qEuler(0,-th,0),[1.2,h,TAU*r/n+.3],null);}
 aaBattery(null,d,X,0,Z,.7,aim);}
function grCradles(X,Z,w,dp,h,d){const n=4,step=w/n;for(let i=0;i<n;i++){const x=X-w/2+step*(i+.5);
  for(const s of [-1,1])kput('boxR',[x,h/2,Z+s*dp*.32],null,[.6,h,.6],null);
  kput('boxR',[x,h-.3,Z],null,[.7,.6,dp*.64+.6],null);
  kput('tube',[x,h-1.4,Z],null,[.35,1.6,.35],null);                       // the charging arm hanging from the beam
  kput('strip',[x,h-.62,Z],qEuler(0,Math.PI/2,0),[dp*.5,1,1],grU('kn',i,7)<.6?CYAN:DEAD);
  kput('boxCR',[x,.15,Z],null,[step*.8,.3,dp*.5],null);}                 // the cradle's pad
 kput('boxCR',[X,.12,Z+dp/2+.6],null,[w,.24,.8],null);}                  // the cable trough along the row
function grStack(X,Z,w,h,d){kput('boxCR',[X,1,Z],null,[w+2,2,w+2],null);kput('tube',[X,h/2,Z],null,[w/2,h,w/2],null);
 kput('boxR',[X,h-1,Z],null,[w*1.15,.8,w*1.15],null);stripRing(X,h-3,Z,w/2+.05,d,14);}
// the dish: a paraboloid on a pedestal, face up (it tracked the Station overhead), the feed horn on four struts at the focus
function grDish(G,X,Z,R,yb,fy,d){const f=(fy-yb)*.9,pts=[];for(let i=0;i<=24;i++){const r=1.5+(R-1.5)*i/24;pts.push(new THREE.Vector2(r,yb+r*r/(4*f)));}
 for(let i=24;i>=0;i--){const r=1.5+(R-1.5)*i/24;pts.push(new THREE.Vector2(r,yb-.4+r*r/(4*f)));}
 const m=mesh(new THREE.LatheGeometry(pts,64),SHELL(d),G,X,0,Z);m.name='The Begging Bowl: the dish';
 kput('tube',[X,yb/2,Z],null,[3,yb,3],null);kput('boxCR',[X,.6,Z],null,[10,1.2,10],null);
 const rimY=yb+R*R/(4*f);for(let i=0;i<4;i++){const th=i*TAU/4+TAU/8,rx=X+(R-.6)*Math.cos(th),rz=Z+(R-.6)*Math.sin(th);
  beam('strutR',[rx,rimY-.3,rz],[X,fy-1,Z],.45,.45);}
 kput('boxR',[X,fy,Z],null,[2.4,2.6,2.4],null);kput('tube',[X,fy-1.8,Z],null,[.9,1.2,.9],null);
 return rimY;}

// ---------------------------------------------------------------- guardians, phenomena, the portal
function grGuardian(G,S,g,P,ry){GR.stat.guardians++;
 if(g.key.indexOf('xp:')===0){if(!GR.XR)return;const XP=KratorExtraplanar,rec=GR.XR.add(XP.phenomenon(g.key.slice(3),{at:P,seed:grHashStr(g.id),state:'awake',name:g.id}));
  const o=XP.draw.phenomenon(rec,GR.XR);XP.draw.tick(o,0,[P[0]+40,P[2]]);G.add(grDecor(o));GR.stat.phenomena++;return;}
 const lib=g.key.indexOf('xp_')===0?(typeof KratorExtraplanar!=='undefined'?KratorExtraplanar:null):(typeof KratorMechs!=='undefined'?KratorMechs:null);
 if(!lib||(lib.has&&!lib.has(g.key)))return;
 const m=lib.build(g.key,{seed:grHashStr(g.id),variant:g.variant||0});m.position.set(P[0],P[1],P[2]);m.rotation.y=ry;
 if(lib.lights)lib.lights(m,true);m.traverse(c=>{c.userData.inspectLabel=S.name+': '+g.id.replace(/^[a-z]+-/,'')+(g.role==='feigner'?' (a feigner)':'');});
 G.add(grDecor(m));}
function grPortal(G,p,P){if(!GR.XR)return;const XP=KratorExtraplanar,rec=GR.XR.add(XP.portal(p.key,{at:P,size:p.size,seed:grHashStr(p.id),state:'open',ry:Math.PI/2,name:p.id}));
 const o=XP.draw.portal(rec,GR.XR);XP.draw.tick(o,0,[P[0]+40,P[2]]);G.add(grDecor(o));GR.stat.portals++;}

// ---------------------------------------------------------------- a site
function grBuild(scene,gx,gz,d,sid){const S=grSites()[sid],O=[gx,0,gz],G=new THREE.Group();G.name=S.name;scene.add(G);

 const reg=KDELVE.register(GR.T,S,{origin:O,ground:()=>0,world:0});GR.reg[sid]=reg;GR.stat.sites++;
 const cells={},drawn={},deep=c=>c.at[1]<-40;S.cells.forEach(c=>{cells[c.id]=c;});
 // a 'roof' cell over rooms is their shared roof (the Gun Prow's bunker); one with nothing under it is a plinth (the Bowl's rim)
 const under=r=>S.cells.filter(c=>c.inside&&!deep(c)&&Math.abs(c.at[0]-r.at[0])<r.size[0]/2&&Math.abs(c.at[2]-r.at[2])<r.size[2]/2);
 const covers={};
 for(const c of S.cells){if(c.kind!=='roof')continue;const u=under(c);
  if(u.length){const y=Math.max(4,...u.map(x=>Math.max(3,x.size[1])));u.forEach(x=>{covers[x.id]={y};});
   kput('boxCR',[gx+c.at[0],y+.3,gz+c.at[2]],null,[c.size[0],.6,c.size[2]],null);drawn[c.id]={top:y+.6,H:y+.6};}
  else{const h=Math.max(.6,c.at[1]+.6);kput('boxCR',[gx+c.at[0],h/2,gz+c.at[2]],null,[c.size[0],h,c.size[2]],null);drawn[c.id]={top:h,H:h};}}
 for(const c of S.cells){if(deep(c)){GR.stat.deep++;continue;}
  if(c.inside){drawn[c.id]=grRoom(S,c,O,d,covers[c.id]);continue;}
  const X=gx+c.at[0],Z=gz+c.at[2],w=c.size[0],h=c.size[1],dp=c.size[2];GR.stat.cells++;
  if(c.kind==='yard')kput('boxCR',[X,.06,Z],null,[w,.12,dp],null);
  else if(c.kind==='pit')grPit(X,Z,w/2,d,Math.atan2(c.at[2],c.at[0]));
  else if(c.kind==='mast')grMast(X,Z,h,Math.max(2,w),d);
  else if(c.kind==='stack')grStack(X,Z,w,h,d);
  else if(c.kind==='cradle')grCradles(X,Z,w,dp,h,d);
  else if(c.kind==='bowl')drawn[c.id]={rim:grDish(G,X,Z,w/2,4,cells.focus?cells.focus.at[1]:34,d),top:4};
  if(!drawn[c.id])drawn[c.id]={top:h||0,H:h||0};}
 // THE OPENINGS: on the inside cell's wall facing the other cell; ladders, stairs and ramps on the outside ones
 for(const L of S.links){const A=cells[L.a],B=cells[L.b],k=L.opening.kind,st=L.opening.state;if(k==='open-air')continue;
  if(deep(A)&&deep(B))continue;
  if(k==='cage'){const C=deep(A)?B:A,X=gx+C.at[0],Z=gz+C.at[2];GR.stat.openings++;   // the shaft's cage at its head, and the headframe over it
   for(const [sx,sz] of [[-1,-1],[1,-1],[1,1],[-1,1]]){kput('strutR',[X+sx*1.3,1.6,Z+sz*1.3],null,[.12,3.2,.12],null);kput('strutR',[X+sx*2.6,7,Z+sz*2.6],null,[.4,14,.4],null);}
   for(let y=.4;y<3.2;y+=.7)kput('strutR',[X,y,Z],null,[2.7,.06,2.7],null);kput('boxR',[X,3.3,Z],null,[2.8,.2,2.8],null);
   kput('boxR',[X,14.2,Z],null,[5.8,.5,5.8],null);kput('tube',[X,15.2,Z],qEuler(Math.PI/2,0,0),[1.4,.4,1.4],null);continue;}
  const inA=A.inside&&!deep(A),inB=B.inside&&!deep(B);
  if(inA||inB){const R=inA?A:B,Q=inA?B:A,F=grFace(R,Q),H=drawn[R.id]?drawn[R.id].H??3:3;
   grOpening(k,st,[gx+F.p[0],gz+F.p[1]],F.n,H,d);
   if(k==='ladder')grLadder([gx+F.p[0],gz+F.p[1]],F.n,Math.max(2,H));continue;}
  // outside to outside: the climb goes up the taller one, on its face toward the other
  const T=(drawn[B.id]&&drawn[B.id].top||0)>=(drawn[A.id]&&drawn[A.id].top||0)?B:A,o=T===B?A:B,F=grFace(T,o),P=[gx+F.p[0],gz+F.p[1]],top=drawn[T.id]?drawn[T.id].top:2;
  if(T.kind==='bowl'||T.kind==='focus'||o.kind==='bowl')continue;   // the dish is climbed by its struts' rungs (the record's ladders)
  if(k==='ladder'&&(T.kind==='mast'||T.kind==='stack')){const X=gx+T.at[0],Z=gz+T.at[2],dx=o.at[0]-T.at[0],dz=o.at[2]-T.at[2],l=Math.hypot(dx,dz)||1,n=[dx/l,dz/l],r=T.size[0]/2;
   grLadder([X+n[0]*r,Z+n[1]*r],n,top);}
  else if(k==='ladder')grLadder(P,F.n,Math.max(2,top));
  else if(k==='stair')grStair(P,F.n,Math.max(.6,top));
  else if(k==='ramp')grRamp(P,F.n,Math.max(.6,top),6);
  else if(k==='gate'){grOpening('gate',st,P,F.n,3,d);const across=F.n[0]?T.size[2]:T.size[0];   // a gate in a fence along that edge
   for(let u=-across/2;u<=across/2;u+=3){if(Math.abs(u)<2.2)continue;const x=P[0]+F.n[1]*u,z=P[1]-F.n[0]*u;kput('strutR',[x,1,z],null,[.15,2,.15],null);
    kput('strutR',[x,1.6,z],qEuler(0,Math.atan2(F.n[0],F.n[1]),0),[3,.05,.05],null);}}
  else grOpening(k,st,P,F.n,3,d);}
 // THE HAZARDS that have a body
 for(const h of S.hazards){const c=cells[h.cell];if(c&&deep(c))continue;const p=h.at||(c?c.at:[0,0,0]),X=gx+p[0],Z=gz+p[2],H=h.hazard;
  if(h.field){for(const r of reg.byId[h.id]){GR.stat.mines++;const ex=r.tags.hazard.mine&&r.tags.hazard.mine.exposed;
    if(ex)kput('slab',[r.at[0],.05,r.at[2]],null,[.18,.1,.18],null);}               // only the exposed mines show; the rest are under the grit
   const s=h.field.pts[0];for(let i=0;i<7;i++)kput('rubble',[gx+s[0]-6+grU(sid,i,40)*3,.25,gz+s[1]-3+grU(sid,i,41)*3],null,[.5,.45,.5],null);   // the cairn
   continue;}
  if(!H)continue;const tr=H.trigger&&H.trigger.by;
  if(h.id==='gp-sentry'){const y=drawn.roof?drawn.roof.top:4.6;kput('tube',[X,y+.5,Z],null,[.9,1,.9],null);kput('boxR',[X,y+1.6,Z],null,[2,1.2,1.6],null);
   kput('tube',[X+1.9,y+1.7,Z],qEuler(0,0,Math.PI/2),[.16,2.6,.16],null);kput('strip',[X+1,y+2.25,Z],null,[.3,1,1],GR_RED);continue;}
  if(h.id==='ss-blades'){const cy=8.2,R=7.4,n=16;for(let i=0;i<n;i++){const a=(i+.5)/n*TAU;
    kput('boxCR',[X,cy+R*Math.sin(a),Z+R*Math.cos(a)],qEuler(a+Math.PI/2,0,0),[1.2,.6,TAU*R/n+.2],null);}
   kput('tube',[X,cy,Z],qEuler(0,0,Math.PI/2),[1.2,2.2,1.2],null);
   for(let i=0;i<6;i++){const a=i/6*TAU+.3;kput('boxR',[X,cy+3.9*Math.sin(a),Z+3.9*Math.cos(a)],qEuler(-a,0,0).multiply(qEuler(0,.5,0)),[.25,.9,6.6],null);}
   kput('boxCR',[X,cy/2-.3,Z],null,[1.4,cy-2.2,1.4],null);continue;}   // the fan's pier (the shroud's foot)
  if(H.calls){kput('tube',[X,1.5,Z],null,[.08,3,.08],null);kput('strip',[X,3.05,Z],null,[.2,1,1],CYAN);continue;}   // a listening spike
  if(tr==='beam'){const len=(c?c.size[2]:4);for(const s of [-1,1])kput('boxW',[X,.7,Z+s*len/2],null,[.25,1.4,.25],null);
   kput('strip',[X,1,Z],qEuler(0,Math.PI/2,0),[len,.5,.5],GR_RED);continue;}
  if(H.radiant||/lamp/i.test(h.name||'')){kput('tube',[X,2,Z],null,[.12,4,.12],null);kput('boxR',[X,4.2,Z],null,[1.6,.4,1],null);kput('strip',[X,3.95,Z],null,[1.4,1,1],GR_AMBER);continue;}
  if(h.id==='gp-propellant'){for(let i=0;i<12;i++)kput('tube',[X-5+(i%4)*3.2,.7,Z-3+Math.floor(i/4)*3],null,[.5,1.4,.5],null);continue;}}
 // THE GUARDIANS: at their record's point, or spread round their cell's middle; facing the way in (+x)
 const per={};
 for(const g of S.guardians){const c=cells[g.cell];if(c&&deep(c)){GR.stat.deep++;continue;}
  if(g.routine&&g.routine.kind==='buried'){const p=g.at||c.at;const m=mesh(new THREE.SphereGeometry(1,12,6),MAT.mud,G,gx+p[0],0,gz+p[2]);m.scale.set(2.2,.35,1.4);
   m.name=S.name+': a hump in the sand';grDecor(m);GR.stat.guardians++;continue;}
  const i=per[g.cell]=(per[g.cell]||0)+1;let p=g.at;
  if(!p){const r=Math.min(c.size[0],c.size[2])*.28,a=i*2.4;p=[c.at[0]+(i>1?r*Math.cos(a):0),0,c.at[2]+(i>1?r*Math.sin(a):0)];}
  let y=0;if(c.kind==='roof'&&drawn[c.id])y=drawn[c.id].top;
  if(!c.inside&&(c.kind==='platform'||c.kind==='gallery'))y=c.at[1];   // a deck up a mast (the Tethered Storm's gallery and crown: targets/xpsites)
  if(c.kind==='focus'||c.kind==='bowl'){if(g.key.indexOf('xp:')===0)y=g.key==='xp:void'?14:c.at[1]-6;else{y=4.05;p=[c.at[0]+(c.kind==='focus'?0:6),0,c.at[2]];}}
  if(c.kind==='mast'){const a=i*TAU/2;p=[c.at[0]+3*Math.cos(a),0,c.at[2]+3*Math.sin(a)];}
  grGuardian(G,S,g,[gx+p[0],y,gz+p[2]],Math.PI/2+(i-1)*.35);}
 for(const p of S.portals){const c=cells[p.cell],q=p.at||c.at;grPortal(G,p,[gx+q[0],q[1]+(p.size?p.size[1]*.5:0)+1.5,gz+q[2]]);}
 // THE DRESSING (8gr2-guarded-dress.js: core/delve's records of the props, the traps' and keepers' dress and the setpieces)
 if(typeof grDress==='function')grDress(G,S,O,drawn);
 // THE FINDS: crates sized by their mass; the gun barrels lying in their pit; the opal glowing in its trays; none a piece holds
 for(const f of S.finds){const c=cells[f.cell];if(c&&deep(c)){GR.stat.deep++;continue;}GR.stat.finds++;
  if(typeof grDressHeld==='function'&&grDressHeld(sid,f))continue;
  const p=f.at||c.at,n=Math.min(4,f.count||1);
  for(let j=0;j<n;j++){const X=gx+p[0]+(j-(n-1)/2)*(f.kg>1000?2.2:1.2),Z=gz+p[2]+(c.inside?c.size[2]*.25:3);
   if(f.kg>=5000){kput('tube',[X,.4,Z],qEuler(Math.PI/2,0,0),[.4,9,.4],null);continue;}
   if(/opal/.test(f.item)){kput('boxW',[X,.3,Z],null,[.8,.6,.5],null);kput('strip',[X,.65,Z],null,[.5,.6,.6],CYAN);continue;}
   const s=Math.max(.4,Math.min(1.8,Math.cbrt(f.kg/300)));kput(f.rc?'boxW':'boxR',[X,s/2+.2,Z],qEuler(0,grU(sid,j,grHashStr(f.id))*.6-.3,0),[s*1.3,s,s],null);
   if(f.rc==='RC-5'||f.rc==='RC-6')kput('strip',[X,s+.25,Z],null,[s*.8,.5,.5],f.rc==='RC-6'?GR_RED:CYAN);}}
 const R=S.cells.reduce((m,c)=>Math.max(m,Math.hypot(c.at[0],c.at[2])+Math.max(c.size[0],c.size[2])/2),0);
 const bb=S.cells.filter(c=>!deep(c)).reduce((b,c)=>[Math.min(b[0],c.at[0]-c.size[0]/2),Math.min(b[1],c.at[2]-c.size[2]/2),Math.max(b[2],c.at[0]+c.size[0]/2),Math.max(b[3],c.at[2]+c.size[2]/2)],[1e9,1e9,-1e9,-1e9]);
 REGISTER({name:S.name+' ('+S.xan+'), the ruin',x:gx,z:gz,r:Math.min(R,160),h:20});
 if(typeof KRUINS!=='undefined')KRUINS.watch(scene,{name:S.name,inside:(x,z)=>x>gx+bb[0]-20&&x<gx+bb[2]+20&&z>gz+bb[1]-20&&z<gz+bb[3]+20,ground:()=>0,
  skip:m=>!!(m.userData&&(m.userData.decor||m.userData.probeSkip))||m.material===MAT.rock||m.material===MAT.mud});
 return G;}

// NOWT is a hole in a cliff: the face it is cut into, standing west of the ledge (the rooms behind are drawn cut away, roofs on)
function grCliff(G,gx,gz,S){const m=S.cells.find(c=>c.id==='mouth'),fx=gx+m.at[0]+m.size[0]/2,w=m.size[2]+1.2,h=m.size[1]+.6,H=34,Wd=140,T=3;
 const box=(x,y,z,sx,sy,sz)=>{const b=mesh(new THREE.BoxGeometry(sx,sy,sz),MAT.rock,G,x,y,z);b.name='Nowt: the cliff';};
 box(fx-T/2,H/2,gz-(Wd/2+w/2)/2,T,H,Wd/2-w/2);box(fx-T/2,H/2,gz+(Wd/2+w/2)/2,T,H,Wd/2-w/2);box(fx-T/2,(H+h)/2,gz,T,H-h,w);
 // the adit's lining: a concrete portal and its tunnel back to the airlock's door
 const ax=gx+(S.cells.find(c=>c.id==='airlock').at[0])+3,L=fx-ax;
 kput('boxCR',[ax+L/2,h-.2,gz],null,[L,.4,w],null);for(const s of [-1,1])kput('boxCR',[ax+L/2,h/2,gz+s*(w/2-.2)],null,[L,h,.4],null);
 kput('boxCR',[ax+L/2,.1,gz],null,[L,.2,w],null);kput('boxCR',[fx+.3,h+.6,gz],null,[.6,1.2,w+2],null);
 kput('strip',[ax+L/2,h-.5,gz],null,[L-1,1,1],DEAD);
 const aw=S.cells.find(c=>c.id==='airlock').size[2]/2;   // the tunnel's back wall either side of the airlock's face (no daylight past it)
 for(const s of [-1,1])kput('boxCR',[ax+.3,h/2,gz+s*(aw+w/2)/2],null,[.6,h,w/2-aw],null);}

function buildGrGunProw(scene,gx,gz,d){reseed(12901);return grBuild(scene,gx,gz,d,'gr-gunprow');}
function buildGrStack(scene,gx,gz,d){reseed(12902);return grBuild(scene,gx,gz,d,'gr-stack');}
function buildGrKennels(scene,gx,gz,d){reseed(12903);return grBuild(scene,gx,gz,d,'gr-kennels');}
function buildGrBowl(scene,gx,gz,d){reseed(12904);return grBuild(scene,gx,gz,d,'gr-bowl');}
function buildGrNowt(scene,gx,gz,d){reseed(12905);const G=grBuild(scene,gx,gz,d,'gr-nowt');grCliff(G,gx,gz,grSites()['gr-nowt']);return G;}
