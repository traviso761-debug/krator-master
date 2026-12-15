/* ================================================================= XANADU: modular houses, the record (kits/xanadu/PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot.
   A house is a frame cut into slots, a style chosen first, and one part per slot chosen from the style:
     XMOD.house({id, world, wealth, seed})   the record: {id, world, wealth, seed, lot, frame, style, slots, need, tris}
     XMOD.validate(H)                        the rules as plain functions: [] when the house is sound, else the broken rules
     XMOD.edit(H, {slot, part} | {style, value})   a delta by id: the house again with that slot or style choice changed
     XMOD.signature(H)                       the discrete choices as a string (two houses with one signature look alike)
     XMOD.interior(H)                        the house's interior: a kits/interiors set item from the record (H.interior; M1b)
     XMOD.PARTS, XMOD.WEALTH, XMOD.CAP       the catalogue's metadata, the menus by wealth, the triangle caps
     XMOD.yardHolds(H)                       what a trade's yard holds: [{slot, part, good, units, m3, kg, beasts?}], each bounded by
                                             the units 88q draws (the logistics rule: no store holds more than its containers)
   Slot ids: <face>.<storey>.<bay> (F front, E east side, L the ell's wing front, B the back: a trade's yard door), F.roof,
   F.awn.<bay>, top.<n>, F.arcade (the arcade frame's), yard.<n> (a trade's yard dress). The town's options (o.frame, o.mix,
   o.small, o.trade: the context frames, PLAN-MODULAR-CITIES.md) are opt-in; without them every record is as before. Sizes in metres:
   people 1.75, doors 2.0-2.3, sills 0.9, parapets on a roof people walk on 0.9. The drawer (88q, 88r) turns a record into a
   house; nothing here decides geometry beyond the frame's dimensions. Seeds: KRAND.child(seed, slot id), so a slot's draw
   never depends on another slot's. */
const XMOD=(function(){
 'use strict';
 /* the record engine is core/modhouse (KMODHOUSE, lifted from here 2026-12-05): its order-free draws, and house / validate /
    edit / signature / the fit hook; this file is Xanadu's SPEC on it (parts, menus, frame, style, slots, rules, interior) */
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=KRAND;
 const{u,pickW,rng,irng,r2}=KMH;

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
  cellar:  {slot:'window',storeys:'ground',minBay:1.2,proj:.15,wealth:ALL,tris:60,name:'cellar vent'},
  door:    {slot:'door',minBay:1.8,proj:.9,wealth:ALL,tris:160,name:'door'},
  double:  {slot:'door',minBay:2.6,proj:.9,wealth:MR,tris:260,name:'double door'},
  iwan:    {slot:'door',minBay:3.0,proj:.7,rises:4.3,wealth:['rich'],tris:700,name:'iwan'},
  portico: {slot:'door',minBay:2.8,proj:2.1,rises:'storey',wealth:MR,tris:950,name:'portico'},
  shop:    {slot:'door',minBay:2.6,proj:.8,wealth:['poor','middle'],tris:320,name:'shop front'},
  boat:    {slot:'door',minBay:2.6,proj:.9,wealth:['poor','middle'],tris:300,name:'boat-store door'},
  byre:    {slot:'door',minBay:2.4,proj:.9,wealth:['poor','middle'],tris:260,name:'byre door'},
  arcade:  {slot:'arcade',proj:2.4,wealth:['poor','middle'],tris:1400,name:'pointed arcade'},
  netrack: {slot:'yard',wealth:ALL,tris:260,name:'net racks'},
  vats:    {slot:'yard',wealth:ALL,tris:300,name:'dye vats'},
  kiln:    {slot:'yard',wealth:ALL,tris:220,name:'kiln'},
  hives:   {slot:'yard',wealth:ALL,tris:280,name:'hives'},
  frames:  {slot:'yard',wealth:ALL,tris:240,name:'drying frames'},
  threshing:{slot:'yard',wealth:ALL,tris:200,name:'threshing floor'},
  stall:   {slot:'yard',wealth:ALL,tris:260,name:'glyptodont stall'},
  mani:    {slot:'yard',wealth:ALL,tris:180,name:'mani wall'},
  rill:    {slot:'yard',wealth:ALL,tris:220,name:'garden rill'},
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

 /* ---------------------------------------------------------------- the context frames and the town's options (MC0-MC2,
    settlements/xanadu/PLAN-MODULAR-CITIES.md). Opt-in: a house drawn without options is the same record as before.
    o.frame   a frame kind, forced (any of the wealth's menu or its context frames below)
    o.mix     a district's mix: {frame:{kind:weight factor}, part:{part:weight factor}}; a context frame is drawn only when the mix
              names it. Each house still draws its own style (the owner, 2026-12-07: no shared district style)
    o.small   the poor's small lot, 10 x 10 m (the lake towns built small, the owner 2026-12-07)
    o.trade   the lot's trade (TRADES): a yard behind the house with its dress (yard.<n>), a back door onto it, a workshop room
    Context frames: hut (one storey, the poorest farm house), rowend (a row's end house, a party wall on its west side only, a
    street side to the east), terrace (three storeys, each on the back of the one below, the front of each a walked terrace),
    arcade (a party-walled shop row behind a pointed arcade), ghat (a boat store on the ground storey, the home above). */
 const CTX={poor:[['hut',4],['rowend',3],['ghat',3]],middle:[['terrace',3],['rowend',3],['arcade',3],['ghat',2]],rich:[['terrace',3]]};
 const STEP=k=>k==='roofcourt'||k==='terrace';
 /* the trades a yard serves: its dress, and whether the ground storey's first room is a workshop */
 const TRADES={fisher:{yard:[['netrack',1]]},dyer:{yard:[['vats',3],['frames',1]],work:1},weaver:{yard:[['frames',1]],work:1},
  potter:{yard:[['kiln',1]],work:1},beekeeper:{yard:[['hives',1]]},farmer:{yard:[['threshing',2],['stall',1]],byre:1},
  herder:{yard:[['stall',1]],byre:1},gardener:{yard:[['rill',1]]},silk:{yard:[['frames',1]],work:1},devout:{yard:[['mani',1]]}};
 /* the slope forms (opt-in o.drop, matching Atitlan's XATMOD.DROPS): one or two stone undercroft storeys on the downhill (+z) front,
    the def's y=0 origin at the uphill street floor (storey nd, entered by B.<nd>.0 on -z), the downhill ground at -F.drop */
 const DROPS={flat:{lower:[]},cellar:{lower:[1.3],cellar:true},one:{lower:[2.8]},'one-tall':{lower:[4.0]},two:{lower:[2.8,2.8]},'two-tall':{lower:[4.0,2.8]}};
 const SKIRT={poor:2.2,middle:2.4,rich:2.6};
 const dropOf=(wealth,id)=>{const d=DROPS[id];return d&&d.lower.length?r2(WEALTH[wealth].plinth+d.lower.reduce((a,b)=>a+b,0)):0;};
 function takes(wealth){const L=Object.keys(DROPS).map(id=>[id,dropOf(wealth,id)]).sort((a,b)=>a[1]-b[1]),o={};
  L.forEach((e,i)=>{o[e[0]]={drop:e[1],take:[e[1],i+1<L.length?L[i+1][1]:r2(e[1]+1.6)],undercrofts:DROPS[e[0]].lower.length};});return o;}
 function frameMenu(wealth,mf){const out=[];for(const e of WEALTH[wealth].frame)out.push([e[0],e[1]*(mf&&mf[e[0]]!=null?mf[e[0]]:1)]);
  for(const e of CTX[wealth]||[])if(mf&&mf[e[0]]!=null)out.push([e[0],e[1]*mf[e[0]]]);return out.filter(e=>e[1]>0);}
 /* a menu under a district's part factors (the menu itself when there are none, so a house with no mix draws as before) */
 const mixed=(L,mp)=>{if(!mp)return L;const o=L.map(e=>[e[0],e[1]*(mp[e[0]]!=null?mp[e[0]]:1)]).filter(e=>e[1]>0);return o.length?o:L;};

 /* ---------------------------------------------------------------- the frame: dimensions and faces */
 function frameOf(seed,wealth,kind,o){const M=WEALTH[wealth];o=o||{};
  if(o.frame){if(!frameMenu(wealth,{[o.frame]:1}).some(e=>e[0]===o.frame))throw new Error('XMOD: no frame '+o.frame+' for the '+wealth);kind=o.frame;}
  else if(o.mix&&o.mix.frame){const L=frameMenu(wealth,o.mix.frame);if(L.length)kind=pickW(seed,'frame',L);}
  if(o.trade&&!TRADES[o.trade])throw new Error('XMOD: no trade '+o.trade);
  const dk=typeof o.drop==='string'&&o.drop?o.drop:'flat';
  if(!DROPS[dk])throw new Error('XMOD: no drop '+dk);
  const lower=DROPS[dk].lower,nd=lower.length;
  if(nd&&!o.frame&&(kind==='ell'||kind==='arcade'||kind==='ghat'))kind='block';
  const small=!!(o.small&&wealth==='poor'),yd=o.trade?(small?2:3):0;
  const lot=small?{w:10,d:10}:{w:M.lot[0],d:M.lot[1]},front=small?2.2:M.front,back=(nd?Math.max(1.1,M.back):M.back)+yd;
  let storeys=kind==='roofcourt'?2:kind==='terrace'?3:kind==='hut'?1:pickW(seed,'storeys',M.storeys);
  if(kind==='arcade'||kind==='ghat')storeys=Math.max(2,storeys);
  if(nd){const maxUp=nd>=2?(wealth==='poor'?1:wealth==='middle'?2:3):(wealth==='poor'?2:3);if(storeys>maxUp)storeys=maxUp;
   if(kind==='terrace'&&storeys<3)kind='roofcourt';if(kind==='roofcourt'&&storeys<2)kind='block';}
  let bays=irng(seed,'bays',M.bays[0],M.bays[1]);const bayW=r2(rng(seed,'bayW',M.bayW[0],M.bayW[1]));
  if(kind==='hut')bays=2;
  if(kind==='arcade')bays=Math.max(2,Math.floor((lot.w-.4)/bayW));
  /* a row house with a trade takes a third bay: a party-walled house reaches its yard through itself, and a two-bay ground keeps
     no wall for its stair beside the back door */
  if(o.trade&&kind==='row'&&bays<3)bays=3;
  const sideM=kind==='row'?.2:M.side;
  if(small)while(bays>2&&bays*bayW>lot.w-2*sideM)bays--;
  /* the ell's wing takes one or two bays beside the main block; drop a bay from the main block until both fit */
  let wingBays=0;
  if(kind==='ell'){storeys=Math.max(storeys,2);for(;;){const room=lot.w-2*sideM-bays*bayW;wingBays=Math.min(2,Math.floor(room/2.8));if(wingBays>=1||bays<=2)break;bays--;}
   if(wingBays<1)kind='block';}
  const W=r2(bays*bayW),Dmax=lot.d-front-back;
  const D=kind==='terrace'?r2(Math.min(Dmax,Math.max(W,wealth==='rich'?12:11))):r2(Math.min(Dmax,rng(seed,'depth',Math.max(5.2,W*.62),Math.max(5.6,W*.95))));
  const above=storeys,hs=lower.slice();for(let i=0;i<above;i++)hs.push(i===0?M.h0:M.h);
  if(nd)storeys=nd+above;
  const WW=kind==='ell'?r2(wingBays*2.8):0,total=W+WW;
  const cx=r2(-total/2+WW+W/2),cz=r2(lot.d/2-front-D/2);
  const party=kind==='row'||kind==='arcade'?true:kind==='rowend'?'W':false;
  const F={kind,bays,bayW,W,D,cx,cz,plinth:kind==='arcade'||kind==='ghat'?.15:M.plinth,hs,storeys,party,faces:[]};
  F.faces.push({id:'F',storeys,bays});
  if(party!==true){const sb=D>8.5?2:1;F.faces.push({id:'E',storeys:STEP(kind)?nd+1:storeys,bays:sb,side:1});
   if(kind!=='ell'&&kind!=='rowend')F.faces.push({id:'W',storeys:STEP(kind)?nd+1:storeys,bays:sb,side:-1});}
  if(kind==='roofcourt'){F.upper={depth:r2(D*.5)};}
  if(kind==='terrace'){F.upper={depth:r2(D*.7),depth2:r2(D*.55)};}
  if(kind==='arcade')F.arcade={d:2.2};
  /* the town's options, kept on the frame only when given (a house with none keeps its record as before) */
  if(small)F.small=true;
  if(o.trade){F.trade=o.trade;F.yard=yd;}
  if(o.mix)F.mixed=true;
  if(nd){F.nd=nd;F.drop=dropOf(wealth,dk);F.dropKind=dk;F.cellar=!!DROPS[dk].cellar;F.skirt=SKIRT[wealth];}
  if(kind==='ell'){F.wing={bays:wingBays,W:WW,D:r2(D*.62),cx:r2(-total/2+WW/2),cz:r2(cz-D/2+D*.62/2),h:M.h0};F.faces.push({id:'L',storeys:1,bays:wingBays});}
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- the style, then the slots */
 function styleOf(seed,wealth,F,o){const M=WEALTH[wealth],nd=F.nd?F.nd:0,above=F.storeys-nd;const S={},mp=o&&o.mix&&o.mix.part,X=L=>mixed(L,mp);
  S.wall=pickW(seed,'wall',X(M.wall));S.palette=pickW(seed,'palette',X(M.palette));
  /* the occasional pastel house (the owner, 2026-12-09): a whitewashed middle or rich house painted pink or coral instead, on a
     roll of its own key, so every other house keeps its colours */
  if(S.wall==='wash'&&wealth!=='poor'&&pickW(seed,'tint',[['wash',wealth==='rich'?12:9],['pink',1],['coral',1]])!=='wash')S.wall=pickW(seed,'tintc',[['pink',1],['coral',1]]);
  S.gwin=pickW(seed,'gwin',X(M.gwin));S.uwin=pickW(seed,'uwin',X(M.uwin));
  /* a door that fits the door bay; shops on the poor and middle only, porticos and iwans want a wide bay (and an undercroft takes no tall iwan/portico over a low storey) */
  S.door=pickW(seed,'door',X(M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&(e[0]!=='shop'||above>1)&&(!nd||(e[0]!=='iwan'&&(e[0]!=='portico'||F.hs[0]>=3.4))))));
  /* the context frames' doors: the arcade's shops open behind it, the ghat's boat store under the home */
  if(F.kind==='arcade'&&wealth!=='rich')S.door='shop';
  if(F.kind==='ghat'&&wealth!=='rich')S.door='boat';
  S.feature=above>1?pickW(seed,'feature',X(M.feature.filter(e=>e[0]==='none'||PARTS[e[0]].minBay<=F.bayW))):'none';
  if(S.feature==='rabsel'&&F.bays<2)S.feature='balcony';
  /* a cumba oversails the whole storey: not over a door that rises into it (an iwan, a portico's roof) */
  if(!nd&&S.feature==='cumba'&&PARTS[S.door].rises)S.feature=PARTS.jharokha.wealth.indexOf(wealth)>=0?'jharokha':'balcony';
  /* a terrace's upper storeys step back over walked decks: no balcony slab over them; nothing projects over an arcade */
  if(F.kind==='terrace'&&S.feature==='balcony')S.feature=PARTS.jharokha.wealth.indexOf(wealth)>=0?'jharokha':'none';
  if(F.kind==='arcade')S.feature='none';
  S.place=S.feature==='none'||S.feature==='cumba'?'none':pickW(seed,'place',X(M.place.filter(e=>e[0]!=='pair'||F.bays>=3)));
  /* a roof people use (a roof court, a terrace, a stair hut) keeps its parapet */
  S.roof=pickW(seed,'roof',X(M.roof));if(STEP(F.kind)&&!PARTS[S.roof].walk)S.roof=wealth==='poor'?'parapet':'banded';
  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]);const tops=[];
  for(let i=0;i<nt;i++){const t=pickW(seed,'top.'+i,X(M.top.filter(e=>tops.indexOf(e[0])<0&&(e[0]!=='stairhut'||PARTS[S.roof].walk))));if(tops.indexOf(t)<0)tops.push(t);}
  S.top=tops;
  S.awn=F.kind==='arcade'?'none':pickW(seed,'awn',X(M.awn));S.course=above>1?pickW(seed,'course',X(M.course)):'none';S.band=pickW(seed,'band',X(M.band));
  S.finial=pickW(seed,'finial',X(M.finial));S.lit=wealth==='rich';
  /* the door's bay: the centre for an odd count, else one bay off centre; a shop front takes an end bay */
  const n=F.bays;S.doorBay=S.door==='shop'?(u(seed,'shopSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  return S;}

 function fill(seed,wealth,F,S,o){const slots={},nd=F.nd?F.nd:0,above=F.storeys-nd;const n=F.bays,uGwin=nd?(wealth==='poor'?'slit':'win'):S.gwin;
  /* the front: ground storey (or downhill undercroft base: cellar vents on a low cellar, else the downhill door + ground windows) */
  for(let b=0;b<n;b++)slots['F.0.'+b]=F.cellar?'cellar':b===S.doorBay?S.door:uGwin;
  /* intermediate undercroft and upper storeys: ground windows on a second undercroft, upper windows from the street floor up */
  for(let s=1;s<F.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=s<nd?uGwin:S.uwin;
  if(S.feature!=='none'&&above>1){const fs=nd+1;
   if(S.feature==='cumba'){for(let b=0;b<n;b++)slots['F.'+fs+'.'+b]=b===0?'cumba':'covered';}
   else{const rises=!nd&&PARTS[S.door].rises;
    /* the storey a feature goes on: the first upper above the street floor, unless the door rises into it */
    let bays=[];
    if(S.place==='centre')bays=[S.doorBay];
    else if(S.place==='pair')bays=[0,n-1];
    else bays=[S.doorBay===0?n-1:0];
    if(S.feature==='rabsel'){const b0=S.place==='pair'||S.place==='one'?(bays[0]===0?0:n-2):Math.max(0,Math.min(n-2,S.doorBay-(S.doorBay>=n/2?1:0)));bays=[b0];}
    for(const b of bays){const over=b===S.doorBay||(S.feature==='rabsel'&&b+1===S.doorBay);if(over&&rises)continue;
     if(S.feature==='rabsel'){if(b+1<n){slots['F.'+fs+'.'+b]='rabsel';slots['F.'+fs+'.'+(b+1)]='covered';}}
     else slots['F.'+fs+'.'+b]=S.feature;}
    /* a balcony on the top storey too, over the first, for a three-storey house with balconies */
    if(S.feature==='balcony'&&above>2)for(const b of bays)if(!(b===S.doorBay&&rises))slots['F.'+(nd+2)+'.'+b]='balcony';}}
  /* above a door that rises: an iwan takes the storey's window away, a portico leaves a flat one */
  const R0=!F.cellar&&PARTS[S.door].rises;if(R0&&F.storeys>1){const k='F.1.'+S.doorBay;
   if(S.door==='iwan')slots[k]='blank';else if(PARTS[slots[k]].proj>.45)slots[k]=nd&&1<nd?S.gwin:S.uwin;}
  /* the sides: the storey's family, flat windows only (on a slope house, nothing opens in the buried undercroft sides s < nd) */
  for(const f of F.faces)if(f.id==='E'||f.id==='W')for(let s=nd;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
  /* a slope house's uphill street door on the street floor (y = 0 on -z) */
  if(nd)slots['B.'+nd+'.0']='door';
  /* the wing: its door (a byre or a store) and a window */
  if(F.wing){for(let b=0;b<F.wing.bays;b++)slots['L.0.'+b]=b===0?'door':S.gwin;}
  /* the roof, the tops, the awnings: over a ground window or door with nothing projecting above it */
  slots['F.roof']=S.roof;S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  if(S.awn!=='none'&&!F.cellar)for(let b=0;b<n;b++){const g=slots['F.0.'+b];if(g==='portico'||g==='iwan')continue;
   const up=F.storeys>1?slots['F.1.'+b]:null;if(up&&PARTS[up].bay)continue;if(up==='covered')continue;
   /* every other bay for windows; always over a shop or a door */
   if(g==='shop'||g==='door'||g==='double'||b%2===S.doorBay%2)slots['F.awn.'+b]=S.awn;}
  /* the arcade across the front; the trade's yard behind the house, its back door onto it, a farm's byre in the ell's wing */
  if(F.kind==='arcade')slots['F.arcade']='arcade';
  if(F.trade){const T=TRADES[F.trade],ny=F.W>=7?2:1,used=[];
   for(let i=0;i<ny;i++){const L=T.yard.filter(e=>used.indexOf(e[0])<0),p=pickW(seed,'yard.'+i,L.length?L:T.yard);used.push(p);slots['yard.'+i]=p;}
   /* the back door onto the yard; on a slope house B.<nd>.0 already opens onto the uphill street/yard */
   if(!nd&&(F.W>=6.4||F.D>=6.4||F.party===true))slots['B.0.0']='door';
   if(T.byre&&F.wing&&wealth!=='rich')slots['L.0.0']='byre';}
  return slots;}

 /* ---------------------------------------------------------------- what the house needs of its lot, its triangles */
 function needOf(H){const F=H.frame;let front=0;
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||k[0]!=='F'||p.proj==null)continue;front=Math.max(front,p.proj);}
  /* the flight of steps up the plinth in front of a door */
  front=Math.max(front,F.plinth/.17*.34+.4+(H.slots['F.0.'+H.style.doorBay]==='portico'?2.1:0));
  return{front:r2(front),w:r2(F.W+(F.wing?F.wing.W:0)),d:r2(F.D)};}
 /* the triangles beyond the frame's and the parts' (the engine's trisOf adds those): a band, the string courses; a stone undercroft box is simpler than a battered upper storey */
 const extraTris=H=>(H.style.band!=='none'?200:0)+(H.style.course!=='none'?60*(H.frame.storeys-(H.frame.nd?H.frame.nd:0)-1):0)-(H.frame.nd?260*H.frame.nd:0);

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
 const{r3,rect}=KMH;
 const WALL_T={poor:.35,middle:.4,rich:.45},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 const DOOR_W={door:.95,double:1.4,iwan:1.6,portico:1.2};
 /* the drawn storeys as the drawer stacks them (88r xmodDraw): base w x d at (cx, cz), from y, its batter k */
 function storeysOf(F){const S=[],nd=F.nd?F.nd:0;let y=F.plinth-(F.drop?F.drop:0),w=F.W,d=F.D,cz=F.cz;
  for(let i=0;i<F.storeys;i++){const h=F.hs[i];
   if(STEP(F.kind)&&i>nd){const s0=S[i-1],tw=s0.w*s0.k,td=s0.d*s0.k,UD=Math.min(i===nd+1?F.upper.depth:F.upper.depth2,td-1.6);w=F.kind==='terrace'?tw:tw-.8;d=UD;cz=s0.cz-td/2+UD/2;y+=.35;}
   const k=i<nd?1:batK(w,h,d);S.push({cx:F.cx,cz,y:nd?r3(y):y,h,w,d,k});y+=h;w*=k;d*=k;}
  return S;}
 /* a ground opening's x on its face, as the drawer measures it (88r xmodSlotCtx: the bay at the opening's height) */
 function bayX(st,n,b){const t=.9+.6,f=1-(1-st.k)*t/st.h,wt=st.w*f,bw=wt/n;return{x:st.cx-wt/2+bw*(b+.5),bw};}
/* the rooms by storey (the first kind of a storey takes its door or its stair's top). A shop keeps the home above it: on a
    small ground floor the planner drops the rooms after the shop, so the home goes upstairs (a poor shop-house is two storeys) */
 function programOf(H,ST,shop0){const F=H.frame,nS=ST.length,ix=(name,k)=>u(R.hash(H.world|0,H.seed),'ix.'+name,k==null?0:k),pick=(name,L)=>L[Math.min(L.length-1,Math.floor(ix(name)*L.length))];
  const area=s=>s.w*s.k*s.d*s.k,P=[];
  /* the ground's working room (MC2): a shop front's shop, a trade's workshop, or a ghat's boat store; the home goes above it */
  const work=shop0?'shop':F.trade&&TRADES[F.trade].work?'workshop':F.kind==='ghat'?'store':null,shop=!!work,rc=STEP(F.kind);
  for(let i=0;i<nS;i++){const a=area(ST[i]);let L;
   if(H.wealth==='poor')L=i===0?(nS===1?(work&&a>=38?['cottage',work]:a>=38?['cottage','store']:['cottage']):(shop?[work,'store']:pick('g',[['living','store'],['living']]))):
    shop&&i===1?['cottage']:(a>=30?['bedroom','store']:['bedroom']);
   else if(H.wealth==='middle')L=i===0?(shop?[work,'kitchen']:F.kind==='terrace'?['living','kitchen']:pick('g',[['living','kitchen'],['living','kitchen','store']])):
    shop&&i===1?['cottage','store']:rc?(a>=34?['bedroom','bedroom']:['bedroom']):i===1?['bedroom','bedroom']:pick('u2',[['bedroom','store'],['study','bedroom']]);
   else L=i===0?(work?[work,'living','kitchen']:pick('g',[['living','kitchen','store'],['living','hall','kitchen']])):work&&i===1?(rc?['bedroom','living']:['living','bedroom','study']):rc?(i===1?['bedroom','study']:['bedroom']):i===1?pick('u1',[['bedroom','study','bedroom'],['bedroom','bedroom']]):pick('u2',[['bedroom','bedroom'],['study','bedroom']]);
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
 function interior(H){const F=H.frame,nd=F.nd?F.nd:0,ST=storeysOf(F),ST_UP=nd?ST.slice(nd):ST,rc=STEP(F.kind),top=rc?ST_UP[0]:ST[ST.length-1],t=WALL_T[H.wealth];
  /* the ground's footprint: the top of the drawn stack (a roof court's: its street-floor storey's top) */
  /* a terrace's storeys step back in depth only, so every level takes its top storey's width (as a block's levels take its stack's
     top): the side walls line up, and a stair runs along one from storey to storey */
  const TW=F.kind==='terrace'?ST[ST.length-1].w*ST[ST.length-1].k:0;
  const g={w:r2(TW||top.w*top.k),d:r2(top.d*top.k),cx:F.cx,cz:top.cz},x0=g.cx-g.w/2+.6,x1=g.cx+g.w/2-.6;
  const dk=Object.keys(H.slots).find(k=>/^F\.0\.\d+$/.test(k)&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
  const dPart=dk?H.slots[dk]:'door',db=dk?+dk.split('.')[2]:0,bx=bayX(ST[0],F.bays,db),shop=dPart==='shop';
  const dw=shop?r2(Math.min(2.6,bx.bw-.4)):DOOR_W[dPart]||.95,dx=r2(Math.max(x0+dw/2-.3,Math.min(x1-dw/2+.3,bx.x)));
  const levels=ST_UP.map((s,i)=>{const L={h:r2(i+1<ST_UP.length?ST_UP[i+1].y-s.y-SLAB:s.h)};
   if(rc&&i>=1){const bz=g.cz-g.d/2,fz=s.cz+s.d*s.k/2;L.poly=rect(TW||s.w*s.k,fz-bz,s.cx,(fz+bz)/2);}return L;});
  const prog=programOf(H,ST_UP,!nd&&shop);
  const wantHut=Object.keys(H.slots).some(k=>H.slots[k]==='stairhut')&&!rc&&g.w>=HUT.l+1.2&&g.d>=HUT.l+1.2;
  const TS=ST[ST.length-1],hutY=r3(TS.y+TS.h+.35);
  /* on a flat house, the street door is F.0.<db>; on a slope house, the residence enters from the uphill street door B.<nd>.0 at y = 0 */
  const doors=nd?[{at:[r2(g.cx-g.w/2+1.1),r3(g.cz-g.d/2)],w:.95,to:'street',id:H.id+(F.trade?'.yard':'.uphill')}]:[{at:[dx,r3(g.cz+g.d/2)],w:dw}];
  /* a trade's back door onto its yard (B.0.0: by the back face's west corner, so the stair keeps the middle of the back wall;
     an outside door, so to:'street', its id ending .yard) */
  if(!nd&&H.slots['B.0.0'])doors.push({at:[r2(g.cx-g.w/2+1.1),r3(g.cz-g.d/2)],w:.95,to:'street',id:H.id+'.yard'});
  const bodies=[{id:'house',poly:rect(g.w,g.d,g.cx,g.cz),y:ST_UP[0].y,levels,wall:t,slab:SLAB,roof:'flat',inset:true,
   doors,program:prog}];
  if(nd&&!F.cellar){const ST_DN=ST.slice(0,nd),ux0=F.cx-F.W/2+.6,ux1=F.cx+F.W/2-.6,udx=r2(Math.max(ux0+dw/2-.3,Math.min(ux1-dw/2+.3,bx.x)));
   const ulv=ST_DN.map(s=>({h:r2(s.h-SLAB)})),u0=shop?['shop','store']:(F.trade&&TRADES[F.trade].work?['workshop','store']:['store']);
   bodies.push({id:'under',poly:rect(F.W,F.D,F.cx,F.cz),y:ST_DN[0].y,levels:ulv,wall:t,slab:SLAB,roof:'flat',inset:true,
    doors:[{at:[udx,r3(F.cz+F.D/2)],w:dw}],program:ST_DN.map((_,i)=>i===0?u0:['store'])});}
  if(F.wing){const W=F.wing,k=batK(W.W,W.h,W.D),wst={cx:W.cx,w:W.W,h:W.h,k},wx=bayX(wst,W.bays,0),ww=r2(W.W*k),wd=r2(W.D*k);
   bodies.push({id:'wing',poly:rect(ww,wd,W.cx,W.cz),y:ST_UP[0].y,levels:[{h:W.h}],wall:t,slab:SLAB,roof:'flat',inset:true,
    doors:[{at:[r2(Math.max(W.cx-ww/2+.55,Math.min(W.cx+ww/2-.55,wx.x))),r3(W.cz+wd/2)],w:.95}],program:[['store']]});}
  /* the balconies (to:'balcony'): the door at its bay on the storey's front, the deck as 88q draws it (a W x 1.0 m slab whose top
     is the storey's floor), run back through the doorway to the room's floor (the walls' band has none; the planned
     storey's front is the top footprint's, or a roof court's upper storey's own), for core/walk; the planner does not read them */
  const balconies=[];for(const k in H.slots)if(H.slots[k]==='balcony'){const s=+k.split('.')[1],b=+k.split('.')[2],st=ST[s];if(!st)continue;
   const q=bayX(st,F.bays,b),W=Math.min(2.0,q.bw-.5),zf=r3(st.cz+st.d*st.k/2),lv=s>=nd?s-nd:s;
   balconies.push({slot:k,level:lv,at:[r2(q.x),zf],w:.95,to:'balcony',y:r3(st.y),deck:[r3(q.x-W/2),r3(q.x+W/2),r3(Math.min(zf,rc&&lv>=1?zf:g.cz+g.d/2)-t-.35),r3(zf+1.0)]});}
  /* the key is unique per house: a town's options (a context frame, the small lot, a trade, a mix, a drop) make another house of one seed */
  const CK=CTX[H.wealth]&&CTX[H.wealth].some(e=>e[0]===F.kind);
  const key='xa_mod_'+H.wealth+'@'+H.seed+(CK||F.small||F.trade||F.mixed||nd?'~'+(R.hash(H.seed,...Array.from(signature(H)+'|'+(F.trade||'')+(F.small?'|s':'')+(nd?'|'+F.dropKind:'')).map(ch=>ch.charCodeAt(0)))>>>0).toString(36):'');
  const item={key,set:'xanadu-mod',name:'Modular house, '+H.wealth+' ('+F.kind+(nd?', '+F.dropKind:'')+')',culture:'xanadu',wealth:IXW[H.wealth],types:[bodies.length>1&&nd?'multi-family dwelling':'single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:nd&&!F.cellar?2:1,residence:true,house:H.id,balconies,roofStair:wantHut,hut:null,roofDeck:null,
   note:'made from the record (XMOD.interior): '+F.kind+(nd?'+'+F.dropKind:'')+', '+F.storeys+' storeys, door '+dPart+' at bay '+db};
  if(wantHut){const B0=bodies[0],h0=levels[levels.length-1].h;let hut=null;
   for(const sp of HUT_SPOTS){const c=hutSpot(g,sp);
    B0.levels=levels.slice(0,-1).concat([{h:r2(hutY-TS.y-SLAB)},{h:HUT.h,poly:rect(c.w,c.d,c.cx,c.cz)}]);B0.program=prog.concat([['hall']]);
    if(E.fits(item)){hut=c;break;}}
   if(hut){Object.assign(hut,{y:hutY,h:HUT.h,closed:false});item.roofDeck={y:hutY,rect:[r3(g.cx-g.w/2),r3(g.cx+g.w/2),r3(g.cz-g.d/2),r3(g.cz+g.d/2)]};}
   else{B0.levels=levels;B0.program=prog;levels[levels.length-1].h=h0;hut=Object.assign(hutSpot(g,HUT_SPOTS[0]),{y:hutY,h:HUT.h,closed:true});}
   item.hut=hut;}
  return item;}

 /* ---------------------------------------------------------------- the rules: plain functions on the record */
 function parse(k){const a=k.split('.');return{face:a[0],storey:+a[1],bay:+a[2]};}
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]],nd=H.frame.nd?H.frame.nd:0;if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';if(k.startsWith('top.'))return p.slot!=='top';if(k.indexOf('.awn.')>0)return p.slot!=='awn';
   if(k==='F.arcade')return p.slot!=='arcade';if(k.startsWith('yard.'))return p.slot!=='yard';if(p.slot==='arcade'||p.slot==='yard')return true;
   const s=parse(k);if(p.slot==='door')return!((s.storey===0&&(s.face==='F'||s.face==='L'||(s.face==='B'&&H.frame.yard&&!nd)))||(nd>0&&s.face==='B'&&s.storey===nd));
   if(H.slots[k]==='cellar')return!(H.frame.cellar&&s.face==='F'&&s.storey===0);
   if(p.slot!=='window')return true;if(p.storeys==='upper'&&s.storey<1)return true;if(p.storeys==='ground'&&s.storey>0)return true;return false;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'bay width':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p||p.minBay==null)return false;const f=k[0];
   if(f!=='F'&&f!=='L')return false;const bw=f==='L'?2.8:H.frame.bayW;return p.minBay>bw+1e-9;}),
  'one front door':H=>{const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door'),want=H.frame.cellar?0:1;return d.length===want?[]:['front doors: '+d.length];},
  'a door onto the uphill street':H=>{const F=H.frame;if(!F.nd)return[];const p=PARTS[H.slots['B.'+F.nd+'.0']];return p&&p.slot==='door'?[]:['no door onto the uphill street'];},
  'nothing in the buried storeys':H=>{const nd=H.frame.nd?H.frame.nd:0;return nd?Object.keys(H.slots).filter(k=>/^[EWB]\.\d+\.\d+$/.test(k)&&parse(k).storey<nd):[];},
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
  'a yard has its trade':H=>{const ys=Object.keys(H.slots).filter(k=>k.startsWith('yard.'));const T=TRADES[H.frame.trade];
   if(!ys.length)return H.frame.trade?['a trade with no yard']:[];if(!T||!H.frame.yard)return['a yard with no trade'];
   return ys.filter(k=>!T.yard.some(e=>e[0]===H.slots[k])).map(k=>k+' '+H.slots[k]+' is not the '+H.frame.trade+"'s");},
  'an arcade fronts its own row':H=>{const a=H.slots['F.arcade'];return(a&&H.frame.kind!=='arcade')||(!a&&H.frame.kind==='arcade')?['arcade on a '+H.frame.kind]:[];},
  'a walked roof keeps its parapet':H=>{const walked=STEP(H.frame.kind)||Object.keys(H.slots).some(k=>H.slots[k]==='stairhut');
   return walked&&PARTS[H.slots['F.roof']]&&!PARTS[H.slots['F.roof']].walk?['roof '+H.slots['F.roof']+' on a walked roof']:[];},
  'electric light on the rich only':H=>H.style.lit&&H.wealth!=='rich'?['lit '+H.wealth]:[],
  'on its lot':H=>{const n=H.need,F=H.frame,M=WEALTH[H.wealth],bad=[];
   if(n.w>H.lot.w-(F.party===true?0:F.party?M.side:2*M.side)+1e-9)bad.push('width '+n.w+' on a '+H.lot.w+' lot');
   const front=H.lot.d/2-(F.cz+F.D/2);if(n.front>front+1e-9)bad.push('front needs '+n.front+', has '+r2(front));
   if(F.cz-F.D/2-(F.yard||0)<-H.lot.d/2+M.back-1e-9)bad.push('back past the lot');return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };
 /* ---------------------------------------------------------------- the engine: house, validate, edit (a delta by id), signature */
 function signature(H){const F=H.frame;const ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind+(F.nd?'+'+F.dropKind:''),F.bays,F.storeys,F.wing?F.wing.bays:0,H.style.wall,H.style.palette,H.style.course,H.style.band,H.style.finial].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 /* ---------------------------------------------------------------- what a trade's yard holds (godot/krator/CARGO.md: goods are kg
    with a density, a store holds what its drawn containers hold; MC2's "not done"). Each yard part counts its units as 88q's
    drawer draws them, from the yard slot's width and depth (88r: w = F.W / n - 0.3, d = F.yard - 0.4), and gives each unit's
    volume from its drawn size. kg = min(holds_kg, m3 x the good's packed density). The densities match the item catalog
    (CANONICAL_TRADE_GOOD_MAP) where it has the good (cloth 450, silk 350); the rest are proposed here until it does
    (PLAN-MODULAR-CITIES.md, "as built"). The mani wall and the rill hold nothing. */
 const YARD_GOODS={fish:{kg_m3:550,why:'whole fish hung to dry, a racked load'},dye:{kg_m3:1050,why:'dye liquor, water and mordant'},
  cloth:{kg_m3:450},silk:{kg_m3:350},pottery:{kg_m3:420,why:'ware stacked in a kiln, with its gaps'},
  honey:{kg_m3:1400,why:'comb honey in the hive body'},grain:{kg_m3:750,why:'threshed grain heaped on the floor'},
  fodder:{kg_m3:90,why:'loose hay in the manger'}};
 const PI=Math.PI,clampN=(v,a,b)=>Math.max(a,Math.min(b,v));
 const YARD_HOLDS={
  /* the rack's cloth line, w - 0.6 long and 1.3 high, two rows of fish 0.12 deep */
  netrack:(w,d,tr)=>{const L=Math.min(w,3.2)-.6;return{good:'fish',units:1,m3:L*1.3*.12,cap_kg:L*14};},
  /* n pots (r 0.42, 0.75 high), four fifths full */
  vats:(w,d,tr)=>{const n=clampN(Math.floor(w/1.1),2,3);return{good:'dye',units:n,m3:n*PI*.42*.42*.75*.8};},
  /* the frame's cloth, w - 0.5 by 1.25, one layer 4 mm thick */
  frames:(w,d,tr)=>{const W=Math.min(w,3.0)-.5;return{good:tr==='silk'?'silk':'cloth',units:1,m3:W*1.25*.004};},
  /* the firing chamber: a pot r = s x 0.32, 0.9 high, s = min(1.5, d, w - 0.3) */
  kiln:(w,d,tr)=>{const S=Math.min(1.5,d,w-.3);return{good:'pottery',units:1,m3:PI*(S*.32)*(S*.32)*.9};},
  /* n hive bodies (0.5 x 0.5 x 0.45), a third of each honey */
  hives:(w,d,tr)=>{const n=clampN(Math.floor(w/.8),2,4);return{good:'honey',units:n,m3:n*.5*.5*.45/3,cap_kg:n*25};},
  /* the floor, s = min(w - 0.2, d + 0.2, 2.6) square (its depth capped at d), grain heaped 0.12 deep */
  threshing:(w,d,tr)=>{const S=Math.min(w-.2,d+.2,2.6);return{good:'grain',units:1,m3:S*Math.min(S,d)*.12};},
  /* the manger, 0.6 of the stall's width, 0.35 deep and 0.4 high, and one beast */
  stall:(w,d,tr)=>{const W=Math.min(w,2.8);return{good:'fodder',units:1,m3:W*.6*.35*.4,beasts:1};},
  mani:()=>null,rill:()=>null};
 function yardHolds(H){const F=H.frame,ks=Object.keys(H.slots).filter(k=>k.startsWith('yard.')).sort(),n=ks.length,out=[];
  if(!n||!F.yard)return out;
  for(const k of ks){const part=H.slots[k],f=YARD_HOLDS[part];if(!f)continue;
   const r=f(F.W/n-.3,F.yard-.4,F.trade);if(!r)continue;
   const g=YARD_GOODS[r.good],m3=Math.round(r.m3*1000)/1000,kg=Math.round(Math.min(r.cap_kg==null?Infinity:r.cap_kg,m3*g.kg_m3));
   out.push(Object.assign({slot:k,part,good:r.good,units:r.units,m3,kg},r.beasts?{beasts:r.beasts}:{}));}
  return out;}

 const E=KMH.create({name:'XMOD',idPrefix:'xmod-',defaultWealth:'middle',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{HUT,interior,storeysOf,CTX,TRADES,DROPS,SKIRT,dropOf,takes,STEP,frameMenu,yardHolds,YARD_HOLDS,YARD_GOODS});
})();
if(typeof module!=='undefined')module.exports=XMOD;
