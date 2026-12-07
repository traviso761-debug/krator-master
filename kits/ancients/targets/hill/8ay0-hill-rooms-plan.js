// ================================================================= THE HILL: ITS ROOMS, AS RECORDS  [G data]
// The owner, 2026-12-07: "Stair's arcology needs to have an actual floorplan and rooms that an enterprising player can raid.
// give it hollow interiors on its floors mixing ancient work, agriculture, commercial and residential space, Soleri-style.
// we'll knockout a certain percentage of these as destroyed and scope the rest as reclaimed and inhabited, already-looted,
// with unlooted areas of varying difficulty to access or survive".
//
// WHERE THE ROOMS ARE. Each terrace's plate is roofed by the plate above (hillRad(l+1) = hillRad(l) - 9 m, up to 100 m deep),
// so behind every dwelling front there is a slot one storey high: the deck of level l under the soffit of level l+1. The
// rooms are laid in that slot, from the back of the plate (hillRad(l)) out to the nearer of the dwelling front (hillFace) and
// the lip of the plate above. Beyond the plate above, where a higher plate roofs a taller space, is the gallery: the open,
// double-height street along the facade, which the rooms open onto. The floor of a room is the deck as drawn (hillAwnY, droop
// and wave included) and its ceiling the soffit over it, so nothing here guesses a height.
//
// THE PLAN, one level at a time. The 280 m frontage is cut into bays (9-26 m, hashed by level and index). A bay deep enough
// (20 m or more) is split by the inner street, a 3 m corridor along the contour: a FRONT room (the light zone, on the gallery)
// and a DEEP room behind it; a shallower bay has one room and the street behind it. Soleri's mix: the front holds homes,
// glasshouses, shops and eating houses; the deep zone holds the Ancients' works, laboratories, vaults and plant rooms, dark
// crop halls, stores and the lower city's cisterns. Commerce gathers by the circulation cores and the hairpins.
//
// FATES (decay > 0). (1) destroyed: every room the kit's ruin already took (the landslip, the torn plates above it, the rot
// holes: HILL_SITE[d].lost), then more knocked out by a low-frequency field and a hash until opt.destroyed of all rooms are
// gone. (2) The access cost of every room is solved over a graph (rooms, inner streets, open terraces, the cores; each edge
// an obstacle with a cost: a sealed Ancient door, a jammed one, a collapse across the street, a gap in the floor, a dead lift
// shaft, a climb up a lip) from the forecourt. (3) reclaimed: Stair's people hold the cheapest-to-reach rooms of the lower city
// (opt.reclaimed of the standing rooms). (4) Then from the forecourt and the reclaimed quarter again: unlooted where the cost
// is high (a logistic on the cost, centred so opt.unlooted of the rest stay unlooted), looted otherwise. Every room also has
// its survival hazards (machines, spores, flood, an unstable floor, the dark) and two grades, access and survive (1-5).
//
// Records only (no THREE, no DOM, no rng()): KRAND.hash on (level, bay, zone) and the kit's own pure landform functions
// (hillRad, hillAng, hillDep, hillFace, hillAwnY, HILLC). Godot reads them as they are (the room ids are stable).
const HILLROOMS=(function(){
 const SEED=0x5a1a17;                                  /* Stair */
 const H=(...a)=>KRAND.unit(KRAND.hash(SEED,...a));
 // the kinds: use, zone, a name, the weight in their zone, the goods a cache of them holds
 const KINDS={
  apartment:{use:'res',zone:'front',name:'an apartment',w:30},
  family:{use:'res',zone:'front',name:'a family court',w:14},
  cells:{use:'res',zone:'deep',name:'sleeping cells',w:9},
  glasshouse:{use:'agri',zone:'front',name:'a glasshouse bay',w:14},
  hydro:{use:'agri',zone:'deep',name:'a hydroponic hall',w:13},
  darkcrop:{use:'agri',zone:'deep',name:'a dark-crop hall',w:8},
  shop:{use:'comm',zone:'front',name:'a shop',w:10},
  market:{use:'comm',zone:'front',name:'a market hall',w:6},
  eatery:{use:'comm',zone:'front',name:'an eating house',w:6},
  works:{use:'work',zone:'deep',name:'a fabrication works',w:14},
  lab:{use:'work',zone:'deep',name:'a laboratory',w:8},
  vault:{use:'work',zone:'deep',name:'a records vault',w:5},
  plant:{use:'work',zone:'deep',name:'a plant room',w:9},
  store:{use:'store',zone:'deep',name:'a store',w:12},
  cistern:{use:'work',zone:'deep',name:'a cistern',w:0}};
 const USES={res:'residential',agri:'agriculture',comm:'commercial',work:'Ancient work',store:'stores'};
 // what an untouched room of a kind still holds: [good, container, units lo, units hi, kg a unit]. Masses in whole containers
 // (godot/krator/CARGO.md); the drawing lays one container a unit.
 const CACHE={
  res:[['textiles','bale',1,3,30],['glassware','crate',1,2,24],['ancient-alloy','strongbox',0,1,40]],
  agri:[['seed-stock','jar',2,6,12],['tools','crate',1,2,30],['medicine','case',0,1,10]],
  comm:[['glassware','crate',1,4,24],['textiles','bale',1,3,30],['ancient-alloy','strongbox',1,2,40]],
  work:[['energy-cells','cell case',1,4,72],['instruments','case',1,3,16],['ancient-alloy','strongbox',1,3,40],['tools','crate',0,2,30]],
  store:[['tools','crate',2,6,30],['textiles','bale',1,4,30],['energy-cells','cell case',0,2,72]]};
 // the obstacles on the graph's edges: the cost (an hour's work and risk, roughly) and what it asks of a raider
 const OBST={
  open:{c:1,ask:''},door:{c:.3,ask:''},
  jammed:{c:2.5,ask:'a jammed door: a bar or a team'},
  sealed:{c:7,ask:'an Ancient seal: a cutter or the code'},
  collapse:{c:5,ask:'a collapse across the street: dig or squeeze through'},
  gap:{c:9,ask:'a gap in the floor: a rope or a plank across'},
  drift:{c:3,ask:'the gallery drifted shut with sand and rubble'},
  shaft:{c:4,ask:'a dead lift shaft: climb the frame'},
  stair:{c:1.5,ask:''},climb:{c:6,ask:'a 4.5 m climb up the lip of the terrace above'},
  core:{c:1.2,ask:''}};
 // the survival hazards: weight toward the survive grade, and what they are
 const HAZ={
  machines:{g:2.2,what:'the Ancients\' guardians, dormant until something moves'},
  spores:{g:1.6,what:'a crop gone to spore: the air will not keep a man'},
  mould:{g:.8,what:'black mould on everything'},
  flooded:{g:1.4,what:'flooded to the chest, and the water is not clean'},
  unstable:{g:1.5,what:'the floor is cracked through and sagging'},
  dark:{g:.5,what:'no light at all past the door'},
  heat:{g:1.2,what:'a plant still running hot'}};

 // ---- the landform, read from the kit (all pure) --------------------------------------------------------------------------
 const C=()=>HILLC;
 const thOf=(l,s)=>hillAng(l)+s/hillRad(l);
 const floorY=(l,s,r)=>{const dp=hillDep(l,s);return hillAwnY(l,s,Math.min(1,Math.max(0,(r-hillRad(l))/dp)));};
 // the plate above at (level l, lateral s, radius r): its level-local s, the reach of its lip, its soffit there
 function above(l,s,r){const c=C();if(l+1>=c.NL)return null;const th=thOf(l,s),l1=l+1,r1=hillRad(l1),s1=(th-hillAng(l1))*r1;
  if(Math.abs(s1)>c.TW*.5-1)return null;const dp=hillDep(l1,s1),v=(r-r1)/dp;
  return{s1,lip:r1+dp,ceil:hillAwnY(l1,s1,Math.min(1,Math.max(0,v)))-1.25*(1-.8*Math.pow(Math.min(1,Math.max(0,v)),2.2))};}
 const ceilY=(l,s,r)=>{const a=above(l,s,r);return a?a.ceil:null;};

 // ---- one level's bays ---------------------------------------------------------------------------------------------------
 function levelBays(l,site){const c=C(),TW=c.TW,rl=hillRad(l),B=[];let s=-TW*.5+2,b=0;
  while(s<TW*.5-6){const w=Math.min(TW*.5-2-s,9+17*H(l,b,1));const s0=s,s1=s+w,sm=(s0+s1)/2;s=s1;
   const bay={l,b,s0,s1,rl,id:'stair.L'+String(l).padStart(3,'0')+'.B'+String(b).padStart(2,'0')};b++;
   // the room zone's front: the nearer of the dwelling front and the lip of the plate above, at both ends and the middle
   let rz=1e9,ok=true;for(const q of [s0+.5,sm,s1-.5]){const a=above(l,q,rl+2);if(!a){ok=false;break;}rz=Math.min(rz,hillFace(l,q),a.lip)-.6;}
   bay.r0=rl+.6;bay.rz=rz;bay.ok=ok&&rz-bay.r0>=6;
   if(site&&site.court&&site.court(l,sm))bay.ok=false,bay.court=true;
   const th=thOf(l,sm);bay.core=site?(site.core||[]).findIndex(K=>l>=K.l&&l<=K.l+11&&Math.hypot(rl*Math.cos(th)+(bay.rz-rl)*.4*Math.cos(th)-K.x,rl*Math.sin(th)+(bay.rz-rl)*.4*Math.sin(th)-K.z)<K.rad+w*.5):-1;
   B.push(bay);}
  return B;}
 // the bay's rooms and street, with the clearance under the soffit checked at each room's middle
 function bayRooms(bay){const D=bay.rz-bay.r0,R=[];if(!bay.ok)return{rooms:R,street:null};
  const l=bay.l,sm=(bay.s0+bay.s1)/2;let st;
  /* A front room is at most 14 m deep, and the deep zone behind the street is cut into bands of about 15 m, each opening
     into the one in front of it (2026-12-07): a single deep room ran to 60 m, a hall no home or shop is. */
  if(D>=20){const fd=Math.min(14,Math.max(8,D*.3));st={r0:bay.rz-fd-3,r1:bay.rz-fd};
   R.push({zone:'front',r0:st.r1,r1:bay.rz});
   const Ld=st.r0-bay.r0,nd=Math.max(1,Math.ceil(Ld/16));
   for(let j=0;j<nd;j++)R.push({zone:'deep',band:j,r0:st.r0-(j+1)*Ld/nd,r1:st.r0-j*Ld/nd});}
  else{st={r0:bay.r0,r1:bay.r0+3};R.push({zone:'front',r0:st.r1,r1:bay.rz});}
  const out=[];for(const z of R){const rm=(z.r0+z.r1)/2,f=floorY(l,sm,rm),cy=ceilY(l,sm,rm),j=z.band||0;
   if(cy==null||cy-f<2.2||z.r1-z.r0<3.5){if(z.zone==='deep')break;continue;}   /* a band past one too low is shut off: stop */
   /* hk: the room's key for its hashes (the bay's own for the first deep band and the front, so those rooms keep their draws) */
   out.push(Object.assign(z,{id:bay.id+(z.zone==='front'?'f':'d'+(j?j+1:'')),l,b:bay.b,hk:bay.b+1000*j,band:j,s0:bay.s0,s1:bay.s1,y:f,h:cy-f}));}
  return{rooms:out,street:Object.assign(st,{y:floorY(l,sm,(st.r0+st.r1)/2)})};}
 function pickKind(room,bay,site,nearHair){const l=room.l,w={};
  for(const k in KINDS){const K=KINDS[k];if(K.zone!==room.zone)continue;let x=K.w;
   if(K.use==='comm'&&(bay.core>=0||nearHair))x*=2.6;
   if(K.use==='comm'&&l<24)x*=1.6;
   if(k==='vault'||k==='lab')x*=l>40?1.5:.8;
   w[k]=x;}
  if(room.zone==='deep'&&l<24)w.cistern=7;
  let t=0;for(const k in w)t+=w[k];let u=H(l,room.hk,room.zone==='front'?2:3)*t;
  for(const k in w){u-=w[k];if(u<=0)return k;}return Object.keys(w)[0];}

 // ---- the graph: nodes are rooms, the inner street of a bay, and the open terrace in front of it --------------------------
 function Graph(){const adj=new Map();
  return{adj,add(a,b,kind){const e=OBST[kind]||OBST.open;
   for(const [x,y] of [[a,b],[b,a]]){if(!adj.has(x))adj.set(x,[]);adj.get(x).push({to:y,c:e.c,kind});}},
   // Dijkstra from the sources (cost 0); the obstacles of the cheapest path are kept for each node
   solve(src){const dist=new Map(),via=new Map(),heap=[];
    const push=(n,d)=>{heap.push([d,n]);let i=heap.length-1;while(i>0){const p=(i-1)>>1;if(heap[p][0]<=heap[i][0])break;[heap[p],heap[i]]=[heap[i],heap[p]];i=p;}};
    const pop=()=>{const top=heap[0],last=heap.pop();if(heap.length){heap[0]=last;let i=0;for(;;){const a=2*i+1,b=a+1;let m=i;
      if(a<heap.length&&heap[a][0]<heap[m][0])m=a;if(b<heap.length&&heap[b][0]<heap[m][0])m=b;if(m===i)break;[heap[m],heap[i]]=[heap[i],heap[m]];i=m;}}return top;};
    for(const s of src){dist.set(s,0);via.set(s,null);push(s,0);}
    while(heap.length){const [d,n]=pop();if(d>dist.get(n))continue;for(const e of adj.get(n)||[]){const nd=d+e.c;
      if(!(nd>=dist.get(e.to))){dist.set(e.to,nd);via.set(e.to,{from:n,kind:e.kind});push(e.to,nd);}}}
    return{dist,via,path(n){const k={};let v=via.get(n);while(v){if(OBST[v.kind]&&OBST[v.kind].ask)k[v.kind]=(k[v.kind]||0)+1;v=via.get(v.from);}return k;}};}};}
 const quant=(arr,q)=>{if(!arr.length)return 0;const a=arr.slice().sort((x,y)=>x-y);return a[Math.min(a.length-1,Math.max(0,Math.floor(q*(a.length-1))))];};

 // ---- the plan ------------------------------------------------------------------------------------------------------------
 const CACHED={};
 function plan(site,d,opt){opt=Object.assign({destroyed:.24,reclaimed:.16,unlooted:.3},opt||{});
  const key=d+':'+opt.destroyed+':'+opt.reclaimed+':'+opt.unlooted;if(CACHED[key])return CACHED[key];
  if(typeof KRAND==='undefined')throw new Error('HILLROOMS needs core/rand (KRAND)');
  const c=C(),rooms=[],bays=[],G=Graph(),hair=(site&&site.hair)||[];
  for(let l=0;l<c.NL-1;l++){const B=levelBays(l,site),nearHair=hair.some(h=>Math.abs(h-l)<=2);
   for(const bay of B){const {rooms:R,street}=bayRooms(bay);bay.street=street;bay.rooms=[];bays.push(bay);
    if(bay.core>=0){bay.ok&&(bay.coreBay=true);continue;}
    for(const r of R){r.kind=pickKind(r,bay,site,nearHair);const K=KINDS[r.kind];r.use=K.use;r.name=K.name;
     const sm=(r.s0+r.s1)/2,rm=(r.r0+r.r1)/2,th=thOf(r.l,sm);r.th=th;r.x=rm*Math.cos(th);r.z=rm*Math.sin(th);
     r.fate=d>0?'standing':'intact';r.hazards=[];r.loot=[];
     if(d>0&&site&&site.lost&&(site.lost(r.l,sm,rm,r.y+1)||site.lost(r.l,r.s0+1,rm,r.y+1)||site.lost(r.l,r.s1-1,rm,r.y+1))){
      r.fate='destroyed';r.cause=site.slip&&r.l>=site.slip.l0&&r.l<=site.slip.l1+4?'the landslip':'the plate gave way';}
     /* its roof: the plate above, holed by the ruin over the room (the rot's holes run 60 m), leaves it open to the sky; it fell in */
     else if(d>0&&site&&site.lost&&[r.s0+1,sm,r.s1-1].some(q=>{const A=above(r.l,q,rm);return A&&site.lost(r.l+1,A.s1,rm,A.ceil+1);})){
      r.fate='destroyed';r.cause='its roof gave way';}
     rooms.push(r);bay.rooms.push(r);}}}
  const byId=new Map(rooms.map(r=>[r.id,r]));
  if(d>0){// knock out more, clustered: a low-frequency field over (level, lateral) and the room's own hash
   const stand=rooms.filter(r=>r.fate==='standing'),want=Math.round(opt.destroyed*rooms.length)-(rooms.length-stand.length);
   if(want>0){const sc=stand.map(r=>.62*KRAND.fbm(r.l/7.3,(r.s0+r.s1)/170,3.1,3,SEED)+.38*H(r.l,r.hk,r.zone==='front'?11:12));
    const thr=quant(sc,1-want/stand.length);stand.forEach((r,i)=>{if(sc[i]>=thr){r.fate='destroyed';r.cause='fallen in';}});}}
  const dead=r=>r&&r.fate==='destroyed';
  // a room's survival hazards (decay > 0): what is in it, not how far in it is
  const bayOf=new Map(bays.map(b=>[b.l+':'+b.b,b]));
  const roomHaz=r=>{if(!(d>0))return[];const u=q=>H(r.l,r.hk,(r.zone==='front'?40:50)+q),hz=[];if(r.zone==='deep')hz.push('dark');
   if((r.kind==='works'||r.kind==='plant'||r.kind==='vault')&&u(1)<.38)hz.push('machines');
   if(r.kind==='plant'&&u(2)<.3)hz.push('heat');
   if(r.kind==='darkcrop'&&u(3)<.6)hz.push('spores');else if(r.use==='agri'&&u(3)<.3)hz.push('mould');
   if(r.kind==='cistern'||(r.zone==='deep'&&r.l<20&&u(4)<.25))hz.push('flooded');
   const nb=[bayOf.get(r.l+':'+r.b),bayOf.get(r.l+':'+(r.b-1)),bayOf.get(r.l+':'+(r.b+1))];
   if(nb.some(b=>b&&b.rooms.some(dead))&&u(5)<.5)hz.push('unstable');return hz;};
  // the graph: the street of each bay to its rooms and its neighbours, each bay's street to its terrace, terraces along the level
  // and up to the next, the cores' shafts. Ids: <bay>.st, <bay>.t
  const byLevel=new Map();bays.forEach(b=>{if(!byLevel.has(b.l))byLevel.set(b.l,[]);byLevel.get(b.l).push(b);});
  const HILLROOMS_floor=(l,s)=>floorY(l,s,hillRad(l)+hillDep(l,s)*.8);
  const lostAt=(l,s,r,y)=>d>0&&site&&site.lost?site.lost(l,s,r,y):false;
  for(const [l,B] of byLevel){
   B.forEach((bay,i)=>{const t=bay.id+'.t',sm=(bay.s0+bay.s1)/2,nb=B[i+1];
    // the open terrace: every bay has one (it is the deck in front of the dwelling front), whether or not rooms fit behind it
    const tGone=lostAt(l,sm,hillRad(l)+hillDep(l,sm)*.8,HILLROOMS_floor(l,sm)+1);
    if(nb){const nGone=lostAt(l,(nb.s0+nb.s1)/2,hillRad(l)+hillDep(l,(nb.s0+nb.s1)/2)*.8,HILLROOMS_floor(l,(nb.s0+nb.s1)/2)+1);
     G.add(t,nb.id+'.t',tGone||nGone?'gap':'open');}
    // up to the next level's terrace: a stair every few bays (the Ancients' own), a climb anywhere the plates overlap
    const up=byLevel.get(l+1);if(up){const th=thOf(l,sm),s1=(th-hillAng(l+1))*hillRad(l+1),ub=up.find(u=>s1>=u.s0&&s1<u.s1);
     if(ub)G.add(t,ub.id+'.t',H(l,bay.b,25)<.4&&!(d>0&&H(l,bay.b,26)<.3)?'stair':'climb');   /* the Ancients' stairs, two bays in five; a third of them broken in the ruin */}
    if(!bay.ok)return;const st=bay.id+'.st';
    const gone=bay.street&&lostAt(l,sm,(bay.street.r0+bay.street.r1)/2,bay.street.y+1),wrecked=bay.rooms.some(dead);
    for(const r of bay.rooms){if(dead(r))continue;const K=r.kind;let k='door';
     if(d>0){const u=H(l,r.hk,r.zone==='front'?21:22);
      if((K==='vault'||K==='lab'||K==='works'||K==='plant')&&u<.55)k='sealed';else if(u<.16)k='jammed';}
     /* a deeper band opens into the band in front of it, not onto the street */
     const fr=r.band>0?bay.rooms.find(q=>q.zone==='deep'&&q.band===r.band-1):null;
     r.door=k;r.via=fr?fr.id:null;
     if(fr&&dead(fr))G.add(st,r.id,'collapse');   /* the band in front fell in: through its wreck */
     else G.add(fr?fr.id:st,r.id,k);}
    G.add(st,t,d>0&&(gone||H(l,bay.b,23)<.3)?'drift':'open');
    if(nb&&nb.ok){const ngone=d>0&&nb.street&&lostAt(l,(nb.s0+nb.s1)/2,(nb.street.r0+nb.street.r1)/2,nb.street.y+1);
     G.add(st,nb.id+'.st',gone||ngone?'gap':(d>0&&(wrecked||nb.rooms.some(dead))&&H(l,bay.b,24)<.7)?'collapse':'open');}
    if(gone){bay.street.gone=true;}});}
  // the cores: a bay holding a core links its street to the core bay of every level the drum spans
  if(site&&site.core)site.core.forEach((K,ki)=>{const cb=bays.filter(b=>b.coreBay&&b.core===ki).sort((a,b)=>a.l-b.l);
   for(let i=0;i+1<cb.length;i++){const a=cb[i],b=cb[i+1];
    G.add(a.id+'.st',b.id+'.st',d>0&&H(ki,a.l,27)<.6?'shaft':'core');}
   cb.forEach(b=>G.add(b.id+'.st',b.id+'.t','open'));});
  // the entry: the forecourt (the open terraces of the levels the antechamber is cut through, and level 0)
  const entry=bays.filter(b=>b.l<=9).map(b=>b.id+'.t');
  let S=G.solve(entry);
  const live=rooms.filter(r=>!dead(r));
  for(const r of live){r.cost=S.dist.has(r.id)?S.dist.get(r.id):Infinity;}
  if(d>0){// Stair's people: the cheapest standing rooms of the lower city, homes and fields and shops first
   const want=Math.round(opt.reclaimed*live.length),score=r=>r.cost+(r.use==='work'?6:r.use==='store'?3:0)+r.l*.08+4*H(r.l,r.hk,31);
   live.slice().filter(r=>isFinite(r.cost)).sort((a,b)=>score(a)-score(b)).slice(0,want).forEach(r=>{r.fate='reclaimed';});
   // the looters came from the forecourt and from the quarter Stair's people hold
   S=G.solve(entry.concat(live.filter(r=>r.fate==='reclaimed').map(r=>r.id)));
   const rest=live.filter(r=>r.fate==='standing');
   rest.forEach(r=>{r.cost=S.dist.has(r.id)?S.dist.get(r.id):Infinity;});
   const fin=rest.filter(r=>isFinite(r.cost)).map(r=>r.cost),c50=quant(fin,1-opt.unlooted*.8),wd=Math.max(1,(quant(fin,.9)-quant(fin,.1))*.3);
   const fear=r=>roomHaz(r).reduce((a,h)=>a*({machines:3.2,spores:2.6,flooded:2,unstable:1.5,heat:1.6}[h]||1),1);
   rest.forEach(r=>{const kf=(r.door==='sealed'?2.2:r.door==='jammed'?1.3:1)*(r.use==='res'?.8:1)*fear(r);
    const p=isFinite(r.cost)?1/(1+Math.exp(-(r.cost-c50)/wd))*kf:1;
    r.fate=H(r.l,r.hk,r.zone==='front'?32:33)<Math.min(.97,p)?'unlooted':'looted';});}
  // hazards and grades, the way in, the cache
  const costs=live.filter(r=>isFinite(r.cost)).map(r=>r.cost),cq=[.2,.4,.6,.8].map(q=>quant(costs,q));
  for(const r of live){
   if(d>0){r.hazards=roomHaz(r);
    if(r.fate==='reclaimed')r.hazards=r.hazards.filter(h=>h==='flooded'&&r.kind==='cistern');}
   const u=q=>H(r.l,r.hk,(r.zone==='front'?40:50)+q);
   const sg=r.hazards.reduce((a,h)=>a+HAZ[h].g,0);
   r.access={cost:isFinite(r.cost)?Math.round(r.cost*10)/10:null,grade:isFinite(r.cost)?1+cq.filter(q=>r.cost>q).length:5,
    way:isFinite(r.cost)?S.path(r.id):{rock:1}};
   r.survive={grade:Math.min(5,1+Math.round(sg)),hazards:r.hazards.slice()};delete r.hazards;
   const tier=Math.round((r.access.grade+r.survive.grade)/2);
   if(r.fate==='unlooted'||r.fate==='intact'){(CACHE[r.use]||[]).forEach((g,gi)=>{
     const n=Math.round(g[2]+(g[3]-g[2])*H(r.l,r.hk,60+gi+(r.zone==='front'?0:9))+(r.fate==='unlooted'?(tier-2)*.5:0));
     if(n>0)r.loot.push({good:g[0],container:g[1],n,kg:n*g[4]});});}
   else if(r.fate==='looted'&&u(7)<.35)r.loot.push({good:'scrap',container:'heap',n:1,kg:Math.round(20+60*u(8))});
   if(r.fate==='reclaimed'){r.folk={n:r.use==='res'?2+Math.floor(6*u(9)):1+Math.floor(3*u(9)),
     trade:{res:'household',agri:'growers',comm:'traders',work:'smiths and salvagers',store:'stores'}[r.use]};}
   r.grade=Math.max(r.access.grade,r.survive.grade);}
  for(const r of rooms)if(dead(r)){r.access=null;r.survive=null;r.grade=null;delete r.hazards;}
  const count=(f,v)=>rooms.filter(r=>r[f]===v).length;
  const P={d,rooms,bays,byId,opt,
   streets:bays.filter(b=>b.ok&&b.street&&!b.coreBay).map(b=>({id:b.id+'.st',l:b.l,b:b.b,s0:b.s0,s1:b.s1,r0:b.street.r0,r1:b.street.r1,y:b.street.y,gone:!!b.street.gone})),
   stats:{rooms:rooms.length,levels:byLevel.size,destroyed:count('fate','destroyed'),reclaimed:count('fate','reclaimed'),
    looted:count('fate','looted'),unlooted:count('fate','unlooted'),intact:count('fate','intact'),
    uses:Object.keys(USES).reduce((o,u)=>(o[u]=count('use',u),o),{})}};
  CACHED[key]=P;return P;}
 // a level's uses (for the Soleri-mix check): how many of the four uses its standing rooms hold
 const mix=(P,l)=>new Set(P.rooms.filter(r=>r.l===l&&r.use!=='store').map(r=>r.use)).size;
 return{KINDS,USES,CACHE,OBST,HAZ,plan,mix,floorY,ceilY,thOf,levelBays};})();
