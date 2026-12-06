/* ================================================================= XANADU: modular houses, the record (kits/xanadu/PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot.
   A house is a frame cut into slots, a style chosen first, and one part per slot chosen from the style:
     XMOD.house({id, world, wealth, seed})   the record: {id, world, wealth, seed, lot, frame, style, slots, need, tris}
     XMOD.validate(H)                        the rules as plain functions: [] when the house is sound, else the broken rules
     XMOD.edit(H, {slot, part} | {style, value})   a delta by id: the house again with that slot or style choice changed
     XMOD.signature(H)                       the discrete choices as a string (two houses with one signature look alike)
     XMOD.interior(H)                        the house's interior: a kits/interiors set item from the record (H.interior; M1b)
     XMOD.PARTS, XMOD.WEALTH, XMOD.CAP       the catalogue's metadata, the menus by wealth, the triangle caps
   Slot ids: <face>.<storey>.<bay> (F front, E east side, L the ell's wing front), F.roof, F.awn.<bay>, top.<n>. Sizes in metres:
   people 1.75, doors 2.0-2.3, sills 0.9, parapets on a roof people walk on 0.9. The drawer (88q, 88r) turns a record into a
   house; nothing here decides geometry beyond the frame's dimensions. Seeds: KRAND.child(seed, slot id), so a slot's draw
   never depends on another slot's. */
const XMOD=(function(){
 'use strict';
 const R=KRAND;
 /* a unit draw for (seed, name, salt): order-free */
 const u=(seed,name,salt)=>R.unit(R.hash(R.child(seed>>>0,name),salt==null?0:salt));
 /* a weighted pick: list of [value, weight] */
 function pickW(seed,name,list){let t=0;for(const e of list)t+=e[1];if(t<=0)return list[0][0];let x=u(seed,name,1)*t;
  for(const e of list){x-=e[1];if(x<0)return e[0];}return list[list.length-1][0];}
 const rng=(seed,name,a,b)=>a+(b-a)*u(seed,name,2);
 const irng=(seed,name,a,b)=>a+Math.min(b-a,Math.floor(u(seed,name,3)*(b-a+1)));
 const r2=x=>Math.round(x*100)/100;

 /* ---------------------------------------------------------------- the parts' metadata (the drawer is 88q's XMOD_DRAW[id])
    slot: window (a bay of a storey), door (a ground bay of the front), roof (the roofline), top (on the roof deck), awn (over a
    ground opening). storeys: 'ground' | 'upper' | 'any'. minBay: the bay width it needs. proj: how far it stands out of the wall.
    bay: a projecting bay (no awning under it, none beside it). span: 'storey' (fills a storey's front) or a bay count. rises:
    taller than the ground storey's opening (what is above it must stay flat). wealth: who may have it. tris: an estimate. */
 const ALL=['poor','middle','rich'],MR=['middle','rich'];
 const PARTS={
  win:     {slot:'window',storeys:'any',minBay:1.8,proj:.3,wealth:MR,tris:90,name:'glazed window'},
  tib:     {slot:'window',storeys:'any',minBay:2.0,proj:.4,wealth:ALL,tris:220,name:'Tibetan window'},
  tibShut: {slot:'window',storeys:'any',minBay:1.8,proj:.4,wealth:['poor','middle'],tris:200,name:'Tibetan window, shuttered'},
  slit:    {slot:'window',storeys:'any',minBay:1.2,proj:.2,wealth:['poor'],tris:50,name:'slit window'},
  jali:    {slot:'window',storeys:'any',minBay:2.0,proj:.25,wealth:MR,tris:110,name:'jali screen'},
  niche:   {slot:'window',storeys:'any',minBay:1.8,proj:.15,wealth:MR,tris:40,name:'blind niche'},
  blank:   {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank wall'},
  jharokha:{slot:'window',storeys:'upper',minBay:2.6,proj:1.3,bay:true,wealth:MR,tris:900,name:'jharokha'},
  cumba:   {slot:'window',storeys:'upper',minBay:2.4,proj:1.1,bay:true,span:'storey',wealth:MR,tris:1100,name:'cumba'},
  rabsel:  {slot:'window',storeys:'upper',minBay:2.4,proj:.65,bay:true,span:2,wealth:MR,tris:650,name:'rabsel bay'},
  balcony: {slot:'window',storeys:'upper',minBay:2.2,proj:1.1,bay:true,wealth:ALL,tris:420,name:'balcony door'},
  covered: {slot:'window',storeys:'upper',minBay:0,proj:0,wealth:ALL,tris:0,name:'under a span'},
  door:    {slot:'door',minBay:1.8,proj:.9,wealth:ALL,tris:160,name:'door'},
  double:  {slot:'door',minBay:2.6,proj:.9,wealth:MR,tris:260,name:'double door'},
  iwan:    {slot:'door',minBay:3.0,proj:.7,rises:4.3,wealth:['rich'],tris:700,name:'iwan'},
  portico: {slot:'door',minBay:2.8,proj:2.1,rises:'storey',wealth:MR,tris:950,name:'portico'},
  shop:    {slot:'door',minBay:2.6,proj:.8,wealth:['poor','middle'],tris:320,name:'shop front'},
  parapet: {slot:'roof',wealth:ALL,tris:200,walk:true,name:'parapet'},
  stepped: {slot:'roof',wealth:MR,tris:420,walk:true,name:'stepped parapet'},
  eave:    {slot:'roof',wealth:MR,tris:900,walk:false,name:'corbelled eave'},
  banded:  {slot:'roof',wealth:MR,tris:520,walk:true,name:'twig band and parapet'},
  fodder:  {slot:'roof',wealth:['poor'],tris:260,walk:false,name:'earth parapet with fodder'},
  chhatri: {slot:'top',wealth:['rich'],tris:700,name:'corner chhatris'},
  pavilion:{slot:'top',wealth:['rich'],tris:600,name:'gilt pavilion'},
  badgir:  {slot:'top',wealth:MR,tris:180,name:'wind-catcher'},
  flags:   {slot:'top',wealth:ALL,tris:160,name:'prayer flags'},
  stairhut:{slot:'top',wealth:MR,tris:200,name:'roof stair hut'},
  smokepot:{slot:'top',wealth:['poor','middle'],tris:60,name:'smoke pot'},
  cloth:   {slot:'awn',proj:1.4,wealth:ALL,tris:60,name:'cloth awning'},
  hood:    {slot:'awn',proj:.9,wealth:MR,tris:120,name:'timber hood'},
  mat:     {slot:'awn',proj:1.3,wealth:['poor'],tris:60,name:'reed mat'}
 };

 /* ---------------------------------------------------------------- the menus by wealth: [value, weight] */
 const WEALTH={
  poor:{lot:[12,12],front:2.6,back:.8,side:1,bays:[2,3],bayW:[2.6,3.0],h0:2.7,h:2.5,plinth:.3,storeys:[[1,4],[2,5]],
   frame:[['block',6],['ell',3],['row',2]],wall:[['earth',6],['stone',3]],
   gwin:[['tibShut',4],['slit',3],['tib',2]],uwin:[['tibShut',4],['tib',4]],
   door:[['door',6],['shop',2]],feature:[['none',8],['balcony',2]],place:[['one',1]],
   roof:[['fodder',5],['parapet',4]],top:[['smokepot',4],['flags',4]],ntop:[0,1],
   awn:[['none',5],['mat',4],['cloth',1]],course:[['none',5],['paint',2]],band:[['none',1]],finial:[['none',5],['flag',3]],
   palette:[['earth',1]]},
  middle:{lot:[16,16],front:3.4,back:.8,side:1,bays:[3,4],bayW:[2.8,3.2],h0:3.0,h:2.7,plinth:.4,storeys:[[2,6],[3,2]],
   frame:[['block',5],['roofcourt',3],['row',2],['ell',2]],wall:[['wash',6],['ochre',3],['stone',1]],
   gwin:[['tib',5],['win',3],['jali',1]],uwin:[['tib',5],['win',3],['jali',2]],
   door:[['door',4],['double',3],['portico',2],['shop',2]],feature:[['none',3],['jharokha',3],['cumba',2],['rabsel',2],['balcony',3]],
   place:[['centre',3],['one',3],['pair',2]],
   roof:[['parapet',4],['eave',3],['stepped',2],['banded',2]],top:[['flags',4],['badgir',3],['smokepot',2],['stairhut',2]],ntop:[0,2],
   awn:[['none',4],['cloth',3],['hood',3]],course:[['paint',4],['twig',2],['none',2]],band:[['none',3],['twig',2]],
   finial:[['pinnacle',3],['flag',3],['none',2]],palette:[['blue',3],['red',3],['turquoise',2],['saffron',1]]},
  rich:{lot:[22,22],front:4.4,back:1,side:1,bays:[3,5],bayW:[3.0,3.4],h0:3.3,h:3.0,plinth:.6,storeys:[[2,5],[3,4]],
   frame:[['block',5],['roofcourt',2],['ell',3]],wall:[['wash',5],['ochre',3],['stone',2]],
   gwin:[['win',4],['jali',3],['tib',3]],uwin:[['jali',4],['win',3],['tib',3]],
   door:[['double',3],['iwan',3],['portico',3]],feature:[['jharokha',5],['cumba',2],['rabsel',2],['balcony',2]],
   place:[['pair',4],['centre',3],['one',1]],
   roof:[['banded',4],['eave',3],['stepped',2],['parapet',1]],top:[['chhatri',4],['pavilion',3],['badgir',2],['flags',2]],ntop:[1,2],
   awn:[['none',6],['hood',3],['cloth',1]],course:[['twig',4],['paint',3]],band:[['gold',4],['twig',2]],
   finial:[['gold',5],['pinnacle',2]],palette:[['blue',3],['red',2],['turquoise',3],['saffron',2]]}
 };
 /* the caps, set for the hollow build (the hollow-interiors session's note, 2026-12-05: hollow walls add 3-27%) */
 const CAP={poor:5000,middle:12000,rich:30000};
 /* the frame's walls and roofs, before the parts: an estimate per storey and per face */
 const FRAME_TRIS={poor:500,middle:900,rich:1400};

 /* ---------------------------------------------------------------- the frame: dimensions and faces */
 function frameOf(seed,wealth,kind){const M=WEALTH[wealth];const lot={w:M.lot[0],d:M.lot[1]};
  let storeys=kind==='roofcourt'?2:pickW(seed,'storeys',M.storeys);
  let bays=irng(seed,'bays',M.bays[0],M.bays[1]);const bayW=r2(rng(seed,'bayW',M.bayW[0],M.bayW[1]));
  const sideM=kind==='row'?.2:M.side;
  /* the ell's wing takes one or two bays beside the main block; drop a bay from the main block until both fit */
  let wingBays=0;
  if(kind==='ell'){storeys=Math.max(storeys,2);for(;;){const room=lot.w-2*sideM-bays*bayW;wingBays=Math.min(2,Math.floor(room/2.8));if(wingBays>=1||bays<=2)break;bays--;}
   if(wingBays<1)kind='block';}
  const W=r2(bays*bayW),Dmax=lot.d-M.front-M.back,D=r2(Math.min(Dmax,rng(seed,'depth',Math.max(5.2,W*.62),Math.max(5.6,W*.95))));
  const hs=[];for(let i=0;i<storeys;i++)hs.push(i===0?M.h0:M.h);
  const WW=kind==='ell'?r2(wingBays*2.8):0,total=W+WW;
  const cx=r2(-total/2+WW+W/2),cz=r2(lot.d/2-M.front-D/2);
  const F={kind,bays,bayW,W,D,cx,cz,plinth:M.plinth,hs,storeys,party:kind==='row',faces:[]};
  F.faces.push({id:'F',storeys,bays});
  if(kind!=='row'){const sb=D>8.5?2:1;F.faces.push({id:'E',storeys:kind==='roofcourt'?1:storeys,bays:sb,side:1});
   if(kind!=='ell')F.faces.push({id:'W',storeys:kind==='roofcourt'?1:storeys,bays:sb,side:-1});}
  if(kind==='roofcourt'){F.upper={depth:r2(D*.5)};}
  if(kind==='ell'){F.wing={bays:wingBays,W:WW,D:r2(D*.62),cx:r2(-total/2+WW/2),cz:r2(cz-D/2+D*.62/2),h:M.h0};F.faces.push({id:'L',storeys:1,bays:wingBays});}
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- the style, then the slots */
 function styleOf(seed,wealth,F){const M=WEALTH[wealth];const S={};
  S.wall=pickW(seed,'wall',M.wall);S.palette=pickW(seed,'palette',M.palette);
  S.gwin=pickW(seed,'gwin',M.gwin);S.uwin=pickW(seed,'uwin',M.uwin);
  /* a door that fits the door bay; shops on the poor and middle only, porticos and iwans want a wide bay */
  S.door=pickW(seed,'door',M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&(e[0]!=='shop'||F.storeys>1)));
  S.feature=F.storeys>1?pickW(seed,'feature',M.feature.filter(e=>e[0]==='none'||PARTS[e[0]].minBay<=F.bayW)):'none';
  if(S.feature==='rabsel'&&F.bays<2)S.feature='balcony';
  /* a cumba oversails the whole storey: not over a door that rises into it (an iwan, a portico's roof) */
  if(S.feature==='cumba'&&PARTS[S.door].rises)S.feature=PARTS.jharokha.wealth.indexOf(wealth)>=0?'jharokha':'balcony';
  S.place=S.feature==='none'||S.feature==='cumba'?'none':pickW(seed,'place',M.place.filter(e=>e[0]!=='pair'||F.bays>=3));
  /* a roof people use (a roof court, a stair hut) keeps its parapet */
  S.roof=pickW(seed,'roof',M.roof);if(F.kind==='roofcourt'&&!PARTS[S.roof].walk)S.roof=wealth==='poor'?'parapet':'banded';
  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]);const tops=[];
  for(let i=0;i<nt;i++){const t=pickW(seed,'top.'+i,M.top.filter(e=>tops.indexOf(e[0])<0&&(e[0]!=='stairhut'||PARTS[S.roof].walk)));if(tops.indexOf(t)<0)tops.push(t);}
  S.top=tops;
  S.awn=pickW(seed,'awn',M.awn);S.course=F.storeys>1?pickW(seed,'course',M.course):'none';S.band=pickW(seed,'band',M.band);
  S.finial=pickW(seed,'finial',M.finial);S.lit=wealth==='rich';
  /* the door's bay: the centre for an odd count, else one bay off centre; a shop front takes an end bay */
  const n=F.bays;S.doorBay=S.door==='shop'?(u(seed,'shopSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  return S;}

 function fill(seed,wealth,F,S){const slots={};const n=F.bays,top=F.storeys-1;
  /* the front: ground storey */
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  /* the upper storeys: the storey's window family, then the feature by its placement */
  for(let s=1;s<F.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
  if(S.feature!=='none'&&F.storeys>1){
   if(S.feature==='cumba'){for(let b=0;b<n;b++)slots['F.1.'+b]=b===0?'cumba':'covered';}
   else{const rises=PARTS[S.door].rises;
    /* the storey a feature goes on: the first upper, unless the door rises into it (a portico's roof, an iwan) */
    const fs=1;let bays=[];
    if(S.place==='centre')bays=[S.doorBay];
    else if(S.place==='pair')bays=[0,n-1];
    else bays=[S.doorBay===0?n-1:0];
    if(S.feature==='rabsel'){const b0=S.place==='pair'||S.place==='one'?(bays[0]===0?0:n-2):Math.max(0,Math.min(n-2,S.doorBay-(S.doorBay>=n/2?1:0)));bays=[b0];}
    for(const b of bays){const over=b===S.doorBay||(S.feature==='rabsel'&&b+1===S.doorBay);if(over&&rises)continue;
     if(S.feature==='rabsel'){if(b+1<n){slots['F.'+fs+'.'+b]='rabsel';slots['F.'+fs+'.'+(b+1)]='covered';}}
     else slots['F.'+fs+'.'+b]=S.feature;}
    /* a balcony on the top storey too, over the first, for a three-storey house with balconies */
    if(S.feature==='balcony'&&F.storeys>2)for(const b of bays)if(!(b===S.doorBay&&rises))slots['F.2.'+b]='balcony';}}
  /* above a door that rises: an iwan takes the storey's window away, a portico leaves a flat one */
  const R0=PARTS[S.door].rises;if(R0&&F.storeys>1){const k='F.1.'+S.doorBay;
   if(S.door==='iwan')slots[k]='blank';else if(PARTS[slots[k]].proj>.45)slots[k]=S.uwin;}
  /* the sides: the storey's family, flat windows only */
  for(const f of F.faces)if(f.id==='E'||f.id==='W')for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
  /* the wing: its door (a byre or a store) and a window */
  if(F.wing){for(let b=0;b<F.wing.bays;b++)slots['L.0.'+b]=b===0?'door':S.gwin;}
  /* the roof, the tops, the awnings: over a ground window or door with nothing projecting above it */
  slots['F.roof']=S.roof;S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  if(S.awn!=='none')for(let b=0;b<n;b++){const g=slots['F.0.'+b];if(g==='portico'||g==='iwan')continue;
   const up=F.storeys>1?slots['F.1.'+b]:null;if(up&&PARTS[up].bay)continue;if(up==='covered')continue;
   /* every other bay for windows; always over a shop or a door */
   if(g==='shop'||g==='door'||g==='double'||b%2===S.doorBay%2)slots['F.awn.'+b]=S.awn;}
  return slots;}

 /* ---------------------------------------------------------------- what the house needs of its lot, its triangles */
 function needOf(H){const F=H.frame;let front=0;
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||k[0]!=='F'||p.proj==null)continue;front=Math.max(front,p.proj);}
  /* the flight of steps up the plinth in front of a door */
  front=Math.max(front,F.plinth/.17*.34+.4+(H.slots['F.0.'+H.style.doorBay]==='portico'?2.1:0));
  return{front:r2(front),w:r2(F.W+(F.wing?F.wing.W:0)),d:r2(F.D)};}
 function trisOf(H){let t=FRAME_TRIS[H.wealth]*H.frame.storeys;for(const k in H.slots){const p=PARTS[H.slots[k]];if(p)t+=p.tris;}
  if(H.style.band!=='none')t+=200;if(H.style.course!=='none')t+=60*(H.frame.storeys-1);return t;}

 /* ---------------------------------------------------------------- the interior (M1b; the hollow-interiors session's note, 2026-12-05)
    A kits/interiors set item made from the record (kits/interiors/sets/README.md, the item's shape, already normalised as
    IX.sets.add leaves it), so a house carries its own interior and its walls are drawn hollow by construction, never matched.
    Bodies are INSET as sets/xanadu.js plans a battered stack: every storey planned on the footprint the drawn walls hold at
    their top (the batter is the drawer's, xnBatterK, repeated here so the record needs no drawing code). The levels' heights
    put each planned floor where the drawer starts that storey. The street door stands at its slot's bay on the front edge; a
    shop front opens into a shop. The key is unique per house (<def>@<seed>): the hollow drawer plans once per key.
    What M4 reads and the planner does not: balconies (an upper door to:'balcony', its slab a walk floor) and the roof
    stair (a stair hut). */
 const batK=(w,h,d)=>{const want=1-2*h*.088/Math.min(w,d);return want>.94?.96:want>.89?.92:want>.83?.86:.8;};
 const r3=x=>Math.round(x*1000)/1000;
 const rect=(w,d,cx,cz)=>[[r3(cx-w/2),r3(cz-d/2)],[r3(cx+w/2),r3(cz-d/2)],[r3(cx+w/2),r3(cz+d/2)],[r3(cx-w/2),r3(cz+d/2)]];
 const WALL_T={poor:.35,middle:.4,rich:.45},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 const DOOR_W={door:.95,double:1.4,iwan:1.6,portico:1.2};
 /* the drawn storeys as the drawer stacks them (88r xmodDraw): base w x d at (cx, cz), from y, its batter k */
 function storeysOf(F){const S=[];let y=F.plinth,w=F.W,d=F.D,cz=F.cz;
  for(let i=0;i<F.storeys;i++){const h=F.hs[i];
   if(F.kind==='roofcourt'&&i===1){const s0=S[0],tw=s0.w*s0.k,td=s0.d*s0.k,UD=Math.min(F.upper.depth,td-1.6);w=tw-.8;d=UD;cz=s0.cz-td/2+UD/2;y+=.35;}
   const k=batK(w,h,d);S.push({cx:F.cx,cz,y,h,w,d,k});y+=h;w*=k;d*=k;}
  return S;}
 /* a ground opening's x on its face, as the drawer measures it (88r xmodSlotCtx: the bay at the opening's height) */
 function bayX(st,n,b){const t=.9+.6,f=1-(1-st.k)*t/st.h,wt=st.w*f,bw=wt/n;return{x:st.cx-wt/2+bw*(b+.5),bw};}
/* the rooms by storey (the first kind of a storey takes its door or its stair's top). A shop keeps the home above it: on a
    small ground floor the planner drops the rooms after the shop, so the home goes upstairs (a poor shop-house is two storeys) */
 function programOf(H,ST,shop){const F=H.frame,ix=(name,k)=>u(R.hash(H.world|0,H.seed),'ix.'+name,k||0),pick=(name,L)=>L[Math.min(L.length-1,Math.floor(ix(name)*L.length))];
  const area=s=>s.w*s.k*s.d*s.k,P=[];
  for(let i=0;i<F.storeys;i++){const a=area(ST[i]);let L;
   if(H.wealth==='poor')L=i===0?(F.storeys===1?(a>=38?['cottage','store']:['cottage']):(shop?['shop','store']:pick('g',[['living','store'],['living']]))):
    shop&&i===1?['cottage']:(a>=30?['bedroom','store']:['bedroom']);
   else if(H.wealth==='middle')L=i===0?(shop?['shop','kitchen']:pick('g',[['living','kitchen'],['living','kitchen','store']])):
    shop&&i===1?['cottage','store']:F.kind==='roofcourt'?(a>=34?['bedroom','bedroom']:['bedroom']):i===1?['bedroom','bedroom']:pick('u2',[['bedroom','store'],['study','bedroom']]);
   else L=i===0?pick('g',[['living','kitchen','store'],['living','hall','kitchen']]):F.kind==='roofcourt'?['bedroom','study']:i===1?pick('u1',[['bedroom','study','bedroom'],['bedroom','bedroom']]):pick('u2',[['bedroom','bedroom'],['study','bedroom']]);
   P.push(L);}
  return P;}
 /* the roof stair hut (M4): one more planned level, the hut's own footprint on the top storey's roof, its walls on the storey's
    own (the planner runs a stair or ladder along an outer wall), 4.0 m long: a ladder and a landing at each end (3.0 m) inside
    its walls. Where the storey below's stair leaves room for it is the planner's to say, so the spots are tried in order and the
    first the planner fits is kept (XMOD.fit, set by a page that carries the interiors core: 88p holds no planner). With no fit
    hook (the kit's own sheet, no interiors) the first spot stands; with none that fits, the hut stands shut and unplanned
    (closed: a roof hut with its door shut, no stair inside). Spots, on the top footprint g: back centre, the sides' middles,
    the back corners, the sides' front ends; long along its wall, its door onto the roof facing the deck. */
 const HUT={l:4.0,b:2.6,h:2.3};
 const HUT_SPOTS=[['BC','z-'],['SL','x-',0],['SR','x+',0],['BL','z-',-1],['BR','z-',1],['SLF','x-',1],['SRF','x+',1]];
 function hutSpot(g,sp){const L=HUT.l,B=HUT.b,x0=g.cx-g.w/2,x1=g.cx+g.w/2,z0=g.cz-g.d/2,z1=g.cz+g.d/2,side=sp[1],at=sp[2];
  if(side==='z-'){const cx=at==null?g.cx:at<0?x0+L/2:x1-L/2,cz=z0+B/2;return{spot:sp[0],cx:r3(cx),cz:r3(cz),w:L,d:B,door:[r3(cx),r3(cz+B/2)],ry:0};}
  const cx=side==='x-'?x0+B/2:x1-B/2,cz=at?z1-L/2:g.cz,dx=side==='x-'?cx+B/2:cx-B/2;
  return{spot:sp[0],cx:r3(cx),cz:r3(cz),w:B,d:L,door:[r3(dx),r3(cz)],ry:r3(side==='x-'?Math.PI/2:-Math.PI/2)};}
 let FIT=null;   /* fn(item) -> true when the interiors planner plans it clean (no warning, every room reached) */
 function setFit(fn){FIT=typeof fn==='function'?fn:null;}
 function interior(H){const F=H.frame,ST=storeysOf(F),top=F.kind==='roofcourt'?ST[0]:ST[ST.length-1],t=WALL_T[H.wealth];
  /* the ground's footprint: the top of the drawn stack (a roof court's: its ground storey's top) */
  const g={w:r2(top.w*top.k),d:r2(top.d*top.k),cx:F.cx,cz:top.cz},x0=g.cx-g.w/2+.6,x1=g.cx+g.w/2-.6;
  const dk=Object.keys(H.slots).find(k=>/^F\.0\.\d+$/.test(k)&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
  const dPart=dk?H.slots[dk]:'door',db=dk?+dk.split('.')[2]:0,bx=bayX(ST[0],F.bays,db),shop=dPart==='shop';
  const dw=shop?r2(Math.min(2.6,bx.bw-.4)):DOOR_W[dPart]||.95,dx=r2(Math.max(x0+dw/2-.3,Math.min(x1-dw/2+.3,bx.x)));
  const levels=ST.map((s,i)=>{const L={h:r2(i+1<ST.length?ST[i+1].y-s.y-SLAB:s.h)};
   if(F.kind==='roofcourt'&&i===1){const bz=g.cz-g.d/2,fz=s.cz+s.d*s.k/2;L.poly=rect(s.w*s.k,fz-bz,s.cx,(fz+bz)/2);}return L;});
  const prog=programOf(H,ST,shop);
  const wantHut=Object.keys(H.slots).some(k=>H.slots[k]==='stairhut')&&F.kind!=='roofcourt'&&g.w>=HUT.l+1.2&&g.d>=HUT.l+1.2;
  const TS=ST[ST.length-1],hutY=r3(TS.y+TS.h+.35);
  const bodies=[{id:'house',poly:rect(g.w,g.d,g.cx,g.cz),y:F.plinth,levels,wall:t,slab:SLAB,roof:'flat',inset:true,
   doors:[{at:[dx,r3(g.cz+g.d/2)],w:dw}],program:prog}];
  if(F.wing){const W=F.wing,k=batK(W.W,W.h,W.D),wst={cx:W.cx,w:W.W,h:W.h,k},wx=bayX(wst,W.bays,0),ww=r2(W.W*k),wd=r2(W.D*k);
   bodies.push({id:'wing',poly:rect(ww,wd,W.cx,W.cz),y:F.plinth,levels:[{h:W.h}],wall:t,slab:SLAB,roof:'flat',inset:true,
    doors:[{at:[r2(Math.max(W.cx-ww/2+.55,Math.min(W.cx+ww/2-.55,wx.x))),r3(W.cz+wd/2)],w:.95}],program:[['store']]});}
  /* the balconies (to:'balcony'): the door at its bay on the storey's front, the deck as 88q draws it (a W x 1.0 m slab whose top
     is the storey's floor), run back through the doorway to the room's floor (the walls' band has none; the planned
     storey's front is the top footprint's, or a roof court's upper storey's own), for core/walk; the planner does not read them */
  const balconies=[];for(const k in H.slots)if(H.slots[k]==='balcony'){const s=+k.split('.')[1],b=+k.split('.')[2],st=ST[s];if(!st)continue;
   const q=bayX(st,F.bays,b),W=Math.min(2.0,q.bw-.5),zf=r3(st.cz+st.d*st.k/2);
   balconies.push({slot:k,level:s,at:[r2(q.x),zf],w:.95,to:'balcony',y:r3(st.y),deck:[r3(q.x-W/2),r3(q.x+W/2),r3(Math.min(zf,F.kind==='roofcourt'&&s===1?zf:g.cz+g.d/2)-t-.35),r3(zf+1.0)]});}
  const key='xa_mod_'+H.wealth+'@'+H.seed;
  const item={key,set:'xanadu-mod',name:'Modular house, '+H.wealth+' ('+F.kind+')',culture:'xanadu',wealth:IXW[H.wealth],types:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id,balconies,roofStair:wantHut,hut:null,roofDeck:null,
   note:'made from the record (XMOD.interior): '+F.kind+', '+F.storeys+' storeys, door '+dPart+' at bay '+db};
  if(wantHut){const B0=bodies[0],h0=levels[levels.length-1].h;let hut=null;
   for(const sp of HUT_SPOTS){const c=hutSpot(g,sp);
    B0.levels=levels.slice(0,-1).concat([{h:r2(hutY-TS.y-SLAB)},{h:HUT.h,poly:rect(c.w,c.d,c.cx,c.cz)}]);B0.program=prog.concat([['hall']]);
    if(!FIT||FIT(item)){hut=c;break;}}
   if(hut){Object.assign(hut,{y:hutY,h:HUT.h,closed:false});item.roofDeck={y:hutY,rect:[r3(g.cx-g.w/2),r3(g.cx+g.w/2),r3(g.cz-g.d/2),r3(g.cz+g.d/2)]};}
   else{B0.levels=levels;B0.program=prog;levels[levels.length-1].h=h0;hut=Object.assign(hutSpot(g,HUT_SPOTS[0]),{y:hutY,h:HUT.h,closed:true});}
   item.hut=hut;}
  return item;}

 function house(o){const wealth=o.wealth||'middle',seed=o.seed>>>0,M=WEALTH[wealth];if(!M)throw new Error('XMOD.house: no wealth '+wealth);
  const kind=pickW(seed,'frame',M.frame);const{lot,frame}=frameOf(seed,wealth,kind);const style=styleOf(seed,wealth,frame);
  const H={id:o.id==null?'xmod-'+seed:String(o.id),world:o.world==null?0:o.world,wealth,seed,lot,frame,style,slots:fill(seed,wealth,frame,style)};
  H.need=needOf(H);H.tris=trisOf(H);H.interior=interior(H);return H;}

 /* ---------------------------------------------------------------- the rules: plain functions on the record */
 function parse(k){const a=k.split('.');return{face:a[0],storey:+a[1],bay:+a[2]};}
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';if(k.startsWith('top.'))return p.slot!=='top';if(k.indexOf('.awn.')>0)return p.slot!=='awn';
   const s=parse(k);if(p.slot==='door')return!(s.storey===0&&(s.face==='F'||s.face==='L'));
   if(p.slot!=='window')return true;if(p.storeys==='upper'&&s.storey<1)return true;if(p.storeys==='ground'&&s.storey>0)return true;return false;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'bay width':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p||p.minBay==null)return false;const f=k[0];
   if(f!=='F'&&f!=='L')return false;const bw=f==='L'?2.8:H.frame.bayW;return p.minBay>bw+1e-9;}),
  'one front door':H=>{const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');return d.length===1?[]:['front doors: '+d.length];},
  'one family a storey':H=>{const bad=[];const fam={};for(const k in H.slots){if(k.indexOf('.awn.')>0||!/^[FEWL]\.\d+\.\d+$/.test(k))continue;
   const p=PARTS[H.slots[k]];if(!p||p.slot!=='window'||p.bay||H.slots[k]==='covered'||H.slots[k]==='blank')continue;
   const key=k.split('.')[1];if(fam[key]==null)fam[key]=H.slots[k];else if(fam[key]!==H.slots[k])bad.push(k+' '+H.slots[k]+' beside '+fam[key]);}return bad;},
  'nothing beside a bay':H=>{const bad=[];for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||!p.bay||p.span)continue;const s=parse(k);
   for(const d of[-1,1]){const o=H.slots[s.face+'.'+s.storey+'.'+(s.bay+d)];if(o&&PARTS[o]&&PARTS[o].bay&&!PARTS[o].span&&o!=='balcony')bad.push(k+' and its neighbour '+o);}}return bad;},
  'span covers its bays':H=>{const bad=[];for(const k in H.slots){const id=H.slots[k];const p=PARTS[id];if(!p||!p.span)continue;const s=parse(k);
   const n=p.span==='storey'?H.frame.bays:p.span;if(p.span==='storey'&&s.bay!==0)bad.push(k+' a storey span not at bay 0');
   for(let b=s.bay+1;b<s.bay+n;b++)if(H.slots[s.face+'.'+s.storey+'.'+b]!=='covered')bad.push(k+' leaves bay '+b);
   if(s.bay+n>H.frame.bays)bad.push(k+' runs past the face');}
   for(const k in H.slots)if(H.slots[k]==='covered'){const s=parse(k);let ok=false;for(let b=s.bay-1;b>=0;b--){const o=H.slots[s.face+'.'+s.storey+'.'+b];if(o==='covered')continue;ok=!!(PARTS[o]&&PARTS[o].span);break;}if(!ok)bad.push(k+' covered by nothing');}
   return bad;},
  'flat over a rising door':H=>{const d=H.style.doorBay,g=H.slots['F.0.'+d],p=PARTS[g];if(!p||!p.rises||H.frame.storeys<2)return[];const up=H.slots['F.1.'+d];
   if(g==='iwan'&&up!=='blank')return['over the iwan: '+up];if(PARTS[up]&&PARTS[up].proj>.45)return['over the '+g+': '+up];return[];},
  'no awning under a bay':H=>Object.keys(H.slots).filter(k=>{if(k.indexOf('.awn.')<0)return false;const b=+k.split('.')[2];const up=H.slots['F.1.'+b];
   return!!(up&&(up==='covered'||(PARTS[up]&&PARTS[up].bay)));}),
  'no awning over a portico or iwan':H=>Object.keys(H.slots).filter(k=>{if(k.indexOf('.awn.')<0)return false;const g=H.slots['F.0.'+k.split('.')[2]];return g==='portico'||g==='iwan';}),
  'a walked roof keeps its parapet':H=>{const walked=H.frame.kind==='roofcourt'||Object.keys(H.slots).some(k=>H.slots[k]==='stairhut');
   return walked&&PARTS[H.slots['F.roof']]&&!PARTS[H.slots['F.roof']].walk?['roof '+H.slots['F.roof']+' on a walked roof']:[];},
  'electric light on the rich only':H=>H.style.lit&&H.wealth!=='rich'?['lit '+H.wealth]:[],
  'on its lot':H=>{const n=H.need,F=H.frame,M=WEALTH[H.wealth],bad=[];
   if(n.w>H.lot.w-(F.party?0:2*M.side)+1e-9)bad.push('width '+n.w+' on a '+H.lot.w+' lot');
   const front=H.lot.d/2-(F.cz+F.D/2);if(n.front>front+1e-9)bad.push('front needs '+n.front+', has '+r2(front));
   if(F.cz-F.D/2<-H.lot.d/2+M.back-1e-9)bad.push('back past the lot');return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };
 function validate(H){const out=[];for(const name in RULES){let r;try{r=RULES[name](H);}catch(e){r=['threw '+e.message];}for(const x of r)out.push(name+': '+x);}return out;}

 /* ---------------------------------------------------------------- edits: a delta by id */
 function clone(H){return JSON.parse(JSON.stringify(H));}
 function edit(H,d){const N=clone(H);
  if(d.slot!=null){if(d.part==null)delete N.slots[d.slot];else N.slots[d.slot]=d.part;}
  else if(d.style!=null){N.style[d.style]=d.value;}
  else throw new Error('XMOD.edit: {slot, part} or {style, value}');
  N.need=needOf(N);N.tris=trisOf(N);N.interior=interior(N);return N;}
 function signature(H){const F=H.frame;const ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.bays,F.storeys,F.wing?F.wing.bays:0,H.style.wall,H.style.palette,H.style.course,H.style.band,H.style.finial].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 return{version:1,PARTS,WEALTH,CAP,RULES,HUT,house,interior,storeysOf,validate,edit,signature,setFit,u};
})();
if(typeof module!=='undefined')module.exports=XMOD;
