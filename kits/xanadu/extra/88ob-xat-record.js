/* ================================================================= XANADU ATITLAN: the lake towns' block houses, the record (kits/xanadu/ATITLAN.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot. The
   spec on core/modhouse (KMODHOUSE), as XMOD (88p) is Xanadu's: a frame cut into slots, a style chosen first, one part a slot.
     XATMOD.house({id, world, wealth, seed, frame?, mix?})   the record {id, world, wealth, seed, lot, frame, style, slots, need, tris}
     XATMOD.validate(H) / edit(H, d) / signature(H)          the engine's, on this spec's rules
     XATMOD.LOTS, XATMOD.MOD, XATMOD.MOD_DIMS                the lot table a town's plan reads (XL.MOD and XL.MOD_DIMS's shape)
     XATMOD.heightOf(H)                                      the house's height over its ground (the frame, roof and tops)
     XATMOD.DROPS, XATMOD.takes(wealth)                      the slope forms: each one's drop, the lot drops it takes
     XATMOD.RETAIN                                           the retaining wall's menu (88od xa_atl_wall)
   The houses of Lake Atitlan's hill towns in the Sultanate's dress: narrow houses of the lake's own stone, two to four storeys, 6 to
   9 m wide on 5 x 8 to 9 x 11 m lots, packed wall to wall up the slopes, stepping down them (the slope forms below). A party wall is a lot line: a row house is exactly
   its lot's width and has no opening on either side; an end house keeps one side open (a lane's), a free house both.
   Slot ids: F.<storey>.<bay> the front (+z), E.<storey>.<bay> / W.<storey>.<bay> an open side, B.<storey>.0 the back,
   F.bal.<storey> a storey's balcony (its slab across the front), F.terr the stepped frame's front terrace's rail, F.roof,
   F.awn.<bay> over a ground opening, top.<n> on the roof. Sizes in metres: people 1.75, doors 2.1-2.4, rails 1.0, sills 0.9.
   Seeds: KRAND.child(seed, name): a slot's draw never depends on another slot's. */
const XATMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2}=KMH;

 /* ---------------------------------------------------------------- the parts' metadata (the drawer is 88oc's XATMOD_DRAW[id])
    slot: window, door, balcony, rail (the stepped terrace's), roof, top, awn. storeys: 'ground' | 'upper' | 'any'. minBay: the
    bay it needs. proj: how far it stands out of the wall at the ground (steps, a counter); over: how far it overhangs a street
    above head height (a balcony, an awning). walk: a roof people use. wealth: who may have it. tris: an estimate. */
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];
 const PARTS={
  glass:   {slot:'window',storeys:'any',minBay:1.8,wealth:ALL,tris:70,name:'glazed window'},
  grille:  {slot:'window',storeys:'any',minBay:1.8,wealth:ALL,tris:190,name:'window behind an iron grille'},
  shutter: {slot:'window',storeys:'any',minBay:1.6,wealth:PM,tris:90,name:'shuttered window'},
  vent:    {slot:'window',storeys:'any',minBay:1.4,wealth:PM,tris:120,name:'pierced stone vent'},
  cellar:  {slot:'window',storeys:'any',minBay:1.0,wealth:ALL,tris:120,name:'cellar grille'},
  tib:     {slot:'window',storeys:'any',minBay:2.0,wealth:MR,tris:240,name:'Tibetan window'},
  bdoor:   {slot:'window',storeys:'upper',minBay:1.8,wealth:ALL,tris:90,name:'balcony door'},
  blank:   {slot:'window',storeys:'any',minBay:0,wealth:ALL,tris:0,name:'blank wall'},
  door:    {slot:'door',minBay:1.6,proj:.3,wealth:ALL,tris:150,name:'steel door'},
  door2:   {slot:'door',minBay:2.2,proj:.3,wealth:MR,tris:220,name:'double door'},
  store:   {slot:'door',minBay:2.4,proj:.3,wealth:MR,tris:200,name:'store doors'},
  tienda:  {slot:'door',minBay:2.4,proj:.3,wealth:ALL,tris:420,name:'tienda'},
  balcony: {slot:'balcony',over:1.0,wealth:MR,tris:2100,name:'balcony, cast balusters'},
  ironbal: {slot:'balcony',over:.9,wealth:ALL,tris:900,name:'balcony, iron rail'},
  balus:   {slot:'rail',wealth:MR,tris:1500,name:'terrace balustrade'},
  ironrail:{slot:'rail',wealth:ALL,tris:600,name:'terrace iron rail'},
  flat:    {slot:'roof',wealth:ALL,tris:160,walk:true,parapet:false,name:'flat roof, stone coping'},
  terrace: {slot:'roof',wealth:MR,tris:300,walk:true,parapet:true,name:'roof terrace'},
  sheet:   {slot:'roof',wealth:ALL,tris:360,walk:false,parapet:false,name:'corrugated roof on piers'},
  half:    {slot:'roof',wealth:ALL,tris:520,walk:true,parapet:true,name:'terrace under a half sheet roof'},
  tinaco:  {slot:'top',wealth:ALL,tris:160,name:'copper cistern'},
  laundry: {slot:'top',wealth:ALL,walked:true,tris:160,name:'washing line'},
  flags:   {slot:'top',wealth:ALL,tris:170,name:'prayer flags'},
  stairbox:{slot:'top',wealth:ALL,walked:true,tris:180,name:'roof stair box'},
  pots:    {slot:'top',wealth:MR,walked:true,tris:160,name:'potted plants (their plants biome sockets)'},
  pergola: {slot:'top',wealth:MR,walked:true,tris:300,name:'pergola'},
  pavilion:{slot:'top',wealth:MR,walked:true,tris:700,name:'roof pavilion (chhatri)'},
  garden:  {slot:'top',wealth:['rich'],walked:true,tris:120,name:'roof garden (its plants biome sockets)'},
  sheetawn:{slot:'awn',over:1.0,wealth:ALL,tris:80,name:'sheet awning'},
  cloth:   {slot:'awn',over:1.2,wealth:ALL,tris:60,name:'cloth awning'}
 };

 /* ---------------------------------------------------------------- the menus by wealth: [value, weight]
    lot: the lot (the lot table below); back: the light well behind the house; h0, h: the ground and upper storeys' heights;
    plinth: the step up from the street; skirt: how far the block foundation runs below the house's ground (a slope shows it) */
 const WEALTH={
  poor:{lot:[5,8],back:[.6,1.2],h0:2.6,h:2.6,   /* h 2.6: a roof stair's 2.2 m headroom (2.5 left 2.15 on a free house's short run) */
   plinth:.2,skirt:2.5,storeys:[[2,5],[3,4]],
   frame:[['row',6],['end',2],['endw',2],['free',1]],finish:[['render',6],['part',3],['bare',2]],base:[['block',5],['stone',2]],
   gwin:[['grille',4],['shutter',3],['vent',1]],uwin:[['grille',4],['shutter',3],['glass',2]],door:[['door',6],['tienda',3]],
   feature:[['none',6],['ironbal',3]],roof:[['flat',5],['sheet',4],['half',2]],
   top:[['tinaco',5],['laundry',3],['flags',2],['stairbox',1]],ntop:[0,2],
   awn:[['none',5],['sheetawn',3],['cloth',1]],band:[['none',6],['stripe',3]],dado:[['none',3],['band',2]],
   mural:[['none',5],['frieze',3],['wall',1]],span:[['ground',1]],plants:[['none',3],['pots',1]],
   sheet:[['rust',4],['red',3],['blue',3]],wall:[['earth',4],['wash',3],['ochre',2],['turquoise',2],['cobalt',1],['redearth',1]]},
  middle:{lot:[7,9.5],back:[.8,1.5],h0:2.9,h:2.7,plinth:.34,skirt:2.8,storeys:[[3,6],[4,3]],
   frame:[['row',5],['end',2],['endw',2],['step',2],['free',1]],finish:[['render',7],['part',2],['bare',1]],base:[['block',4],['stone',3]],
   gwin:[['grille',4],['glass',3],['tib',2]],uwin:[['glass',4],['tib',3],['grille',2]],door:[['door',4],['tienda',4],['store',2]],
   feature:[['balcony',5],['ironbal',3],['none',2]],roof:[['terrace',4],['flat',3],['half',3],['sheet',2]],
   top:[['tinaco',4],['stairbox',3],['laundry',3],['flags',3],['pots',2],['pergola',3],['pavilion',3]],ntop:[1,3],
   awn:[['none',4],['sheetawn',3],['cloth',3]],band:[['stripe',4],['xanadu',2],['none',2]],dado:[['band',3],['none',2]],
   mural:[['frieze',4],['wall',1],['panel',2],['none',3]],span:[['ground',3],['all',1]],plants:[['none',2],['pots',2]],
   sheet:[['red',4],['blue',4],['rust',1]],wall:[['wash',5],['ochre',3],['turquoise',2],['cobalt',2],['saffron',1],['redearth',1],['earth',1]]},
  rich:{lot:[9,11],back:[1.0,2.0],h0:3.1,h:2.9,plinth:.51,skirt:3,storeys:[[3,4],[4,5]],
   frame:[['end',3],['endw',3],['step',4],['free',3],['row',2]],finish:[['render',1]],base:[['stone',5],['block',1]],
   gwin:[['glass',4],['tib',3]],uwin:[['tib',4],['glass',3]],door:[['door2',4],['door',3],['tienda',2]],
   feature:[['balcony',6],['ironbal',2]],roof:[['terrace',6],['half',3]],
   top:[['stairbox',4],['tinaco',3],['pergola',4],['pavilion',5],['garden',5],['flags',3],['pots',3]],ntop:[2,3],
   awn:[['cloth',3],['none',3],['sheetawn',1]],band:[['xanadu',5],['stripe',3]],dado:[['band',3],['none',1]],
   mural:[['frieze',4],['wall',2],['panel',2]],span:[['ground',3],['all',2]],plants:[['pots',3],['none',1]],
   sheet:[['red',5],['blue',4]],wall:[['wash',6],['ochre',3],['redearth',2],['cobalt',1],['turquoise',1]]}
 };
 /* the caps (the lake towns' houses stand in their hundreds: a stone house is boxes) and the frame's own triangles a storey */
 const CAP={poor:10000,middle:15000,rich:19000};   /* a stepped two-undercroft house, six storeys from its lane, and its roof stair */
 const FRAME_TRIS={poor:220,middle:300,rich:380};
 /* the house's colours by name (the drawer's hex: 88oc XAT_COL). They are the Xanadu kit's own washes (71-xa-mat XPAL; the
    owner, 2026-12-09: the lake towns mix these houses with the kit's, so they share one palette): whitewash leads, then ochre,
    mud render on the poor, red-earth, and the Palopo dress's turquoise and cobalt (88-xa-dress XPALOPO). The trim is Xanadu's
    painted trim (blue and red lead), orange or yellow on the Palopo blues, drawn by the trim's seed */
 const WALLS=['wash','ochre','saffron','earth','redearth','turquoise','cobalt','pink','coral'];
 const TRIMS={wash:['blue','red','turquoise','green'],ochre:['blue','red','white'],saffron:['blue','red','green'],earth:['blue','red','green'],
  redearth:['white','blue'],pink:['white','blue','green'],coral:['white','blue'],turquoise:['orange','yellow','white'],cobalt:['orange','yellow','white'],grey:['blue','red','green']};

 /* ---------------------------------------------------------------- the murals (the owner's references, 2026-12-08: Santa
    Catarina Palopo and San Juan La Laguna, walls painted in the huipils' brocade): library sets, each a periodic tile of tile
    metres. gen: painted by kits/xanadu/tools/xat_murals.js (its recipe and palette; baked by bake_murals.py into
    core/materials/patterns/xanadu-atitlan/<id>), else a hand-made library set. wall: a whole face's skin; frieze: a band
    tile.h high; panel: one picture between windows. gen 'sprites': rows of pixel-sprite heroes and creatures, laid as San Juan's walls. The Xanadu flourishes: the eight-spoke wheel, the lotus band, the maroon
    star frieze (common/frieze-star-maroon) and the kit's own bird. */
 const MURALS={
  wall:[{id:'chev-palopo',gen:'chevron',pal:'palopo',tile:[3.2,3.2]},{id:'chev-lake',gen:'chevron',pal:'lake',tile:[3.2,3.2]},
   {id:'birds-sanjuan',gen:'birds',pal:'sanjuan',tile:[4,2.4]},{id:'birds-xanadu',gen:'birds',pal:'xanadu',tile:[4,2.4]},
   {id:'lattice-lake',gen:'lattice',pal:'lake',tile:[2.4,2.4]},{id:'stripes-palopo',gen:'stripes',pal:'palopo',tile:[3,3]},
   {id:'wheel-xanadu',gen:'wheel',pal:'xanadu',tile:[3,3]},
   {id:'sprites-sanjuan',gen:'sprites',pal:'sanjuan',tile:[4,2.4]},
{id:'harl-palopo',gen:'harlequin',pal:'carnival',tile:[3.6,2.88]},{id:'hex-palopo',gen:'hex',pal:'carnival',tile:[1.98,1.9]},
{id:'rays-santamarta',gen:'rays',pal:'favela',tile:[8,4]},{id:'rays-green',gen:'rays',pal:'favelag',tile:[8,4]},{id:'beads-raquira',gen:'beads',pal:'raquira',tile:[2.2,1.8]},
{id:'rombos-catarina',gen:'rombos',pal:'catarina',tile:[3.2,2.4]},{id:'waves-catarina',gen:'waves',pal:'catalake',tile:[2.7,2.2]},{id:'stars-catarina',gen:'stars',pal:'catarina',tile:[2.8,2.1]},
{id:'volcano-lake',gen:'volcanolake',pal:'vista',tile:[4.8,3.2]},{id:'flora-vine',gen:'floravine',pal:'botanical',tile:[3.6,3.0]},
{id:'grain-sun',gen:'grainsun',pal:'harvest',tile:[3.6,3.0]},{id:'herons-lotus',gen:'herons',pal:'reedlake',tile:[4.2,2.8]},
{id:'stepped-fret',gen:'fretwork',pal:'greca_ochre',tile:[3.0,2.4]},{id:'kaleido-star',gen:'kaleido',pal:'fiesta',tile:[3.2,3.2]},
{id:'pleasure-dome',gen:'pleasuredome',pal:'kubladome',tile:[4.8,3.2],theme:'kubla'},{id:'sacred-alph',gen:'sacredalph',pal:'kublariver',tile:[4.4,3.0],theme:'kubla'},
{id:'geometric-weave',gen:'weave',pal:'loom',tile:[3.0,2.4],town:'weaver'},
{id:'harbour-sails',gen:'harboursails',pal:'harboursails',tile:[4.6,3.0],town:'pher'},
{id:'cacao-harvest',gen:'cacaoharvest',pal:'cacaoharvest',tile:[3.6,3.0],town:'pher'},
{id:'sulfur-expedition',gen:'sulfurexpedition',pal:'sulfurexpedition',tile:[4.6,3.0],town:'thalaba'},
{id:'spring-terraces',gen:'springterraces',pal:'springterraces',tile:[4.0,3.0],town:'thalaba'},
{id:'honeycomb-bees',gen:'honeycombbees',pal:'honeyhive',tile:[3.4,2.8],town:'hive'},
{id:'mulberry-silk',gen:'mulberrysilk',pal:'mulberrysilk',tile:[3.8,3.0],town:'mulberry'},
{id:'cacao-drying',gen:'cacaodrying',pal:'cacaodrying',tile:[3.8,2.8],town:'cocoa'},
{id:'crescent-nets',gen:'crescentnets',pal:'crescentnets',tile:[3.8,2.8],town:'net'},
{id:'river-estuary',gen:'riverestuary',pal:'riverestuary',tile:[4.2,3.0],town:'mouth'},
{id:'ancestral-ruins',gen:'ancestralruins',pal:'ancestralruins',tile:[4.2,3.0],town:'old-thalaba'},
{id:'indigo-cloths',gen:'indigocloths',pal:'indigocloths',tile:[4.0,2.8],town:'dyer'},
{id:'shipwright-stocks',gen:'shipwrightstocks',pal:'shipwright',tile:[4.2,3.0],town:'boatyard'},
{id:'saffron-crocus',gen:'saffroncrocus',pal:'saffroncrocus',tile:[3.6,3.0],town:'saffron'},
{id:'kiln-amphorae',gen:'kilnamphorae',pal:'kilnware',tile:[4.0,3.0],town:'pottery'},
{id:'tea-steps',gen:'teasteps',pal:'teagarden',tile:[4.0,3.0],town:'tea-terraces'},
{id:'thermal-fountain',gen:'thermalfountain',pal:'hotbath',tile:[4.2,3.0],town:'hot-bath'},
{id:'windmills-grain',gen:'windmillsgrain',pal:'alphgrain',tile:[4.4,3.0],town:'alph-head'},
{id:'citron-rill',gen:'citronrill',pal:'citrongarden',tile:[4.0,3.0],town:'garden'},
{id:'ashlar-quarry',gen:'ashlarquarry',pal:'quarrystone',tile:[4.0,2.8],town:'quarry'},
{id:'pomegranate-boughs',gen:'pomegranateboughs',pal:'pomegranate',tile:[3.8,3.0],town:'orchard'},
{id:'reed-lotus',gen:'reedlotus',pal:'lotusmarsh',tile:[4.0,2.8],town:'lotus'},
{id:'silver-catch',gen:'silvercatch',pal:'fishmarket',tile:[4.2,3.0],town:'fish-market'},
{id:'crag-gulls',gen:'craggulls',pal:'seastack',tile:[4.0,3.0],town:'stack'}],
  frieze:[{id:'tri-frieze',gen:'tri',pal:'frieze',tile:[2,.8]},{id:'tri-sunset',gen:'tri',pal:'sunset',tile:[2,.8]},
   {id:'lotus-xanadu',gen:'lotus',pal:'xanadu',tile:[2,.8]},{id:'greca-sanjuan',gen:'greca',pal:'sanjuan',tile:[2,.8]},{id:'sprites-band',gen:'sprites',pal:'sanjuan',tile:[2.4,.8]},{id:'zocalo-guatape',gen:'zocalo',pal:'guatape',tile:[2.4,.8]},
   {id:'zigzag',lib:'patterns/xanadu/zigzag',tile:[1.8,.9]},{id:'lozenge',lib:'patterns/xanadu/lozenge',tile:[2,.6]}],
  panel:[{id:'bird',lib:'patterns/xanadu/bird',tile:[1.8,.95]},{id:'deer',lib:'patterns/xanadu/deer',tile:[1.8,1.0]}]};
 const MURAL={};for(const k in MURALS)for(const m of MURALS[k]){m.kind=k;m.lib=m.lib||'patterns/xanadu-atitlan/'+m.id;MURAL[m.id]=m;}
 const SIDE_MURALS=[['volcano-lake',4],['flora-vine',4],['grain-sun',4],['herons-lotus',4],['pleasure-dome',3],['sacred-alph',3],
  ['stepped-fret',3],['kaleido-star',3],['chev-palopo',2],['chev-lake',2],['birds-sanjuan',2],['birds-xanadu',2],
  ['harl-palopo',1],['rombos-catarina',2],['waves-catarina',2],['stars-catarina',2],['wheel-xanadu',2]];
 const sideMuralOn=(F,S,fId,s)=>!!(S.sideMuralSet&&s>=F.nd&&(S.sideMuralFace==='both'||S.sideMuralFace===fId)&&(S.sideMuralSpan==='all'||s<=F.nd+(F.storeys-F.nd>=3?1:0)));

 /* ---------------------------------------------------------------- the lot table (what a town's plan reads in place of
    XL.MOD_DIMS, settlements/xanadu-lake/targets/town/89zq-xl-plan.js): a lot box per def, and the def by wealth. h is the
    tallest house the def draws over its ground (test-atitlan.js measures every menu entry against it); nv the seed menu's
    entries (kits/xanadu/mod-menu.json's n). A party wall is a lot line, so lots of a row abut with no gap. */
 const LOTS={poor:{w:5,d:8},middle:{w:7,d:9.5},rich:{w:9,d:11}};
 const MOD={poor:'xa_atl_poor',middle:'xa_atl_middle',rich:'xa_atl_rich'};
 const MOD_DIMS={xa_atl_poor:{w:5,d:8,h:12,nv:24},xa_atl_middle:{w:7,d:9.5,h:16,nv:24},xa_atl_rich:{w:9,d:11,h:17,nv:24}};
 /* the retaining wall (88od xa_atl_wall): the terrace edges between rows and garden plots, rubble or rendered, darker than ashlar.
    A piece is one length and height; a run is pieces end to end (the plan lays them). Its origin is the wall's foot at the lower
    ground, its face +z (the downhill side), the upper ground behind at its top */
 const RETAIN={len:[2,4,8],hgt:[1,2,3,4],fin:['rubble','render'],thick:.55};
 const SEED0=36101;   /* the defs' seeds: KMODHOUSE.seedFor(SEED0, wealth index, v) */

 /* ---------------------------------------------------------------- the frames and the town's options (opt-in, as XMOD's)
    o.frame  a frame kind, forced: row (a party wall both sides), end (a party wall on the west, a lane's side east), free (both
             sides open, 0.6 m from the lot line), step (a row house whose top storey stands back over a front terrace)
    o.mix    a district's mix: {frame:{kind:factor}, part:{part:factor}}
    o.drop   a slope form (DROPS): flat (the default), cellar, one, one-tall, two, two-tall */
 const KINDS=['row','end','endw','free','step'];
 const SIDE=.6;   /* an open side's gap to its lot line: a light slot, a lane's half */
 /* the roof stair (the owner, 2026-12-08: a used roof is walked to): an open masonry switchback in the back light well, two lanes of
    0.9 m either side of a newel wall, from the street floor to the roof deck. A storey is two half flights, risers up to 0.18 m on
    0.29 m treads, a landing at each end (0.95 m at least). The light well is deep enough for it wherever the roof is walked */
 const STAIR={d:2.1,lane:.9,landing:.9,riser:.18,easy:.13,tread:.25,waist:.02,land:.15,head:2.2};   /* head: godot/CLAUDE.md, a stair's walkable headroom */
 const flightSteps=h=>Math.ceil(h/2/STAIR.riser-1e-9);
 /* the stair's flights: every one takes the same count of steps, so they stack. As many as the run allows up to an easy riser
    (0.13 m), never a riser over 0.18 m; each flight's waist is its riser and 2 cm thick upright (no step pokes below it).
    Spans the house body's own width F.W (never protruding sideways past open end/free walls). */
 const stairHs=H=>{const F=H.frame;return F.hs.map((h,s)=>h+(s===F.storeys-1?.25:0));};
 const stairN=H=>{const F=H.frame,hh=stairHs(H),span=r2(F.W-2*STAIR.landing);let lo=1,want=1;
  for(let s=F.nd;s<F.storeys;s++){lo=Math.max(lo,flightSteps(hh[s]));want=Math.max(want,Math.ceil(hh[s]/2/STAIR.easy-1e-9));}
  return{n:Math.max(lo,Math.min(want,Math.floor(span/STAIR.tread+1e-9))),lo,span};};
 /* the slope forms (Xanadu sphere 02's brief, 2026-12-08: the lake towns' 27-45 degree hills): a house steps down its lot with
    one or two undercroft storeys on its downhill front, its own walls filling the drop (no tall plinth). The record's ground is
    the downhill front's; the street floor (storey nd: the uphill street's level, a door in the back wall onto it) stands F.drop
    above it. lower: the undercroft storeys' heights (a cellar: a low store lit by grilles, no door on the downhill side) */
 const DROPS={flat:{lower:[]},cellar:{lower:[1.2],cellar:true},one:{lower:[2.8]},'one-tall':{lower:[4.0]},two:{lower:[2.8,2.8]},'two-tall':{lower:[4.0,2.8]}};
 const dropOf=(wealth,id)=>{const d=DROPS[id];return d.lower.length?r2(WEALTH[wealth].plinth+d.lower.reduce((a,b)=>a+b,0)):0;};
 /* the lot drops each form takes, from its own drop up to the next form's: the plan takes the largest form not over the lot's
    drop, so the skirt shows at most the gap (1.7 m), never more than the skirt hides */
 function takes(wealth){const L=Object.keys(DROPS).map(id=>[id,dropOf(wealth,id)]).sort((a,b)=>a[1]-b[1]),o={};
  L.forEach((e,i)=>{o[e[0]]={drop:e[1],take:[e[1],i+1<L.length?L[i+1][1]:r2(e[1]+1.6)],undercrofts:DROPS[e[0]].lower.length};});return o;}
 const mixed=(L,mp)=>{if(!mp)return L;const o=L.map(e=>[e[0],e[1]*(mp[e[0]]!=null?mp[e[0]]:1)]).filter(e=>e[1]>0);return o.length?o:L;};
 function frameOf(seed,wealth,kind,o){const M=WEALTH[wealth];o=o||{};
  if(o.frame){if(KINDS.indexOf(o.frame)<0)throw new Error('XATMOD: no frame '+o.frame);kind=o.frame;}
  else if(o.mix&&o.mix.frame){const L=mixed(M.frame,o.mix.frame);kind=pickW(seed,'frame',L);}
  const lot={w:LOTS[wealth].w,d:LOTS[wealth].d};
  let storeys=pickW(seed,'storeys',M.storeys);
  if(kind==='step'&&storeys<3)storeys=3;
  const dk=o.drop||'flat';if(!DROPS[dk])throw new Error('XATMOD: no drop '+dk);const lower=DROPS[dk].lower,nd=lower.length;
  /* a slope house keeps at most three storeys over its street: five at most from the downhill lane */
  if(nd&&storeys>3)storeys=3;const above=storeys;storeys=nd+above;
  const party=kind==='row'||kind==='step'?'both':kind==='end'?'W':kind==='endw'?'E':'none';
  const W=r2(lot.w-(party==='both'?0:party==='W'||party==='E'?SIDE:2*SIDE));
  /* the bays: about 2.6-3.4 m each across the front */
  const bays=Math.max(2,Math.min(4,Math.round(W/(wealth==='rich'?3.0:2.8))));
  const bayW=r2(W/bays);
  const steps=Math.max(1,Math.round(M.plinth/.17)),front=r2(steps*.3+.1);let back=r2(rng(seed,'back',M.back[0],M.back[1]));
  /* the roof the style will draw (the same draw), and its stair: a walked roof keeps the light well deep enough for the stair */
  const stair=!!PARTS[pickW(seed,'roof',mixed(M.roof,o.mix&&o.mix.part))].walk;if(stair)back=Math.max(back,STAIR.d);
  const D=r2(lot.d-front-back);
  const hs=lower.slice();for(let i=0;i<above;i++)hs.push(i===0?M.h0:M.h);
  /* the house's footprint: x from the lot's west line (a party wall stands on it), z from its front */
  const cx=r2(party==='both'?0:party==='W'?-lot.w/2+W/2:party==='E'?lot.w/2-W/2:0),cz=r2(lot.d/2-front-D/2);
  const F={kind,bays,bayW,W,D,cx,cz,plinth:M.plinth,steps,skirt:M.skirt,hs,storeys,party,faces:[{id:'F',storeys,bays}],
   nd,drop:dropOf(wealth,dk),dropKind:dk,cellar:!!DROPS[dk].cellar,stair};
  /* the open sides: a bay a 4 m of depth */
  const sb=D>7?2:1;
  if(party==='W'||party==='none')F.faces.push({id:'E',storeys,bays:sb,side:1});
  if(party==='E'||party==='none')F.faces.push({id:'W',storeys,bays:sb,side:-1});
  F.faces.push({id:'B',storeys,bays:1});
  /* the stepped frame: the top storey stands back from the front by a terrace's depth */
  if(kind==='step')F.setback=r2(Math.min(3.2,D*.38));
  if(o.mix)F.mixed=true;
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- the style, then the slots */
 function styleOf(seed,wealth,F,o){const M=WEALTH[wealth],S={},mp=o&&o.mix&&o.mix.part,X=L=>mixed(L,mp);
  S.finish=pickW(seed,'finish',M.finish);
  /* an open-sided house (end, endw, free) never exposes a whole unpainted stone/brick side to the street: only wall-to-wall row houses stay bare */
  if(F.party!=='both'&&S.finish==='bare')S.finish='render';
  /* a one-storey-rendered house is no house: part finish means the top storey left bare over rendered ones (2 storeys up) */
  if(S.finish==='part'&&F.storeys<2)S.finish='render';
  S.wall=S.finish==='bare'?'grey':pickW(seed,'wall',M.wall);
  /* the occasional pastel house (the owner, 2026-12-09): pink or coral, on a roll of its own key, so every other house keeps its
     colours */
  if(S.wall!=='grey'&&pickW(seed,'tint',[['keep',wealth==='middle'?14:18],['pink',1],['coral',1]])!=='keep')S.wall=pickW(seed,'tintc',[['pink',1],['coral',1]]);
  const T=TRIMS[S.wall];S.trim=T[Math.floor(u(seed,'trim',0)*T.length)%T.length];
  S.base=pickW(seed,'base',M.base);S.sheet=pickW(seed,'sheet',M.sheet);
  S.dado=S.finish==='bare'?'none':pickW(seed,'dado',M.dado);
  S.band=S.finish==='bare'?'none':pickW(seed,'band',M.band);
  /* the painted wall (the huipil patterns of Palopo and San Juan): on a rendered storey only, so a bare house has none */
  S.mural=S.finish==='bare'?'none':pickW(seed,'mural',X(M.mural));
  /* the mural's set (MURALS: a wall's whole-face tile, a frieze band, a panel), and how high a wall mural runs: the ground
     storey, or every rendered storey (a part-finished house's bare top is never painted); town-specific motifs stay in their town */
  const mPool=S.mural==='none'?null:MURALS[S.mural].filter(m=>!m.town||(o&&o.town===m.town));
  S.muralSet=!mPool?null:mPool[Math.floor(u(seed,'muralSet',0)*mPool.length)%mPool.length].id;
  S.muralSpan=S.mural==='wall'?pickW(seed,'span',M.span):null;
  /* a painted house's frieze under the wall mural (the Palopo walls: a triangle band at the top of the painted storey) */
  S.frieze=S.mural==='wall'&&u(seed,'frieze2',0)<.5?MURALS.frieze[Math.floor(u(seed,'friezeSet',0)*MURALS.frieze.length)%MURALS.frieze.length].id:S.mural==='frieze'?S.muralSet:null;
  /* exposed open-side murals (geometric & naturalistic gables on end, endw and free houses, salted per frame+drop menu entry) */
  const smP=wealth==='rich'?.62:wealth==='middle'?.55:.48,smS=KRAND.child(seed,'sm:'+F.kind+':'+F.dropKind);
  if(F.party!=='both'&&S.finish!=='bare'&&u(smS,'sideMur',0)<smP){
   S.sideMuralSet=pickW(smS,'sideMurSet',SIDE_MURALS);
   S.sideMuralSpan=pickW(smS,'sideMurSpan',[['all',3],['street',2]]);
   S.sideMuralFace=F.party==='W'?'E':F.party==='E'?'W':pickW(smS,'sideMurFace',[['W',3],['E',3],['both',2]]);
  }else{S.sideMuralSet=null;S.sideMuralSpan=null;S.sideMuralFace=null;}
  S.plants=pickW(seed,'plants',M.plants);
  S.gwin=pickW(seed,'gwin',X(M.gwin.filter(e=>PARTS[e[0]].minBay<=F.bayW)));
  S.uwin=pickW(seed,'uwin',X(M.uwin.filter(e=>PARTS[e[0]].minBay<=F.bayW)));
  S.door=pickW(seed,'door',X(M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&(!F.cellar||e[0]!=='tienda'))));
  S.feature=F.storeys>1?pickW(seed,'feature',X(M.feature)):'none';
  /* the roof: a stepped frame's top is walked behind its terrace; a sheet roof shelters an unwalked top */
  S.roof=pickW(seed,'roof',X(M.roof));
  /* a bare stone house keeps a plain flat roof (or a sheet over it): no tiled terrace. Nothing is left standing for a next storey:
     the Xanadui think a builder's ends, rebar and the like, vulgar to show (the owner, 2026-12-08) */
  if(S.finish!=='render'&&S.roof==='terrace')S.roof='flat';
  const walked=PARTS[S.roof].walk;
  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]);const tops=[];
  for(let i=0;i<nt;i++){const L=X(M.top.filter(e=>tops.indexOf(e[0])<0&&(walked||!PARTS[e[0]].walked)&&!(e[0]==='pots'&&!PARTS[S.roof].parapet)&&!((e[0]==='pergola'||e[0]==='pavilion')&&S.roof==='half')&&!(e[0]==='pergola'&&tops.indexOf('pavilion')>=0)&&!(e[0]==='pavilion'&&tops.indexOf('pergola')>=0)&&!(e[0]==='garden'&&(!PARTS[S.roof].parapet||tops.indexOf('pots')>=0))&&!(e[0]==='pots'&&tops.indexOf('garden')>=0)));
   if(!L.length)break;const t=pickW(seed,'top.'+i,L);tops.push(t);}
  S.top=tops;
  S.awn=pickW(seed,'awn',X(M.awn));
  /* the door's bay: a shop takes an end bay (the stair beside it), a door the middle of an odd front, else one bay off */
  const n=F.bays;S.doorBay=S.door==='tienda'?(u(seed,'shopSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  /* the balconies: every upper storey below the top, or only the first; the bays that open onto them */
  const b0=F.cellar?2:1;
  S.balStoreys=S.feature==='none'?[]:(F.storeys>=b0+2&&u(seed,'balAll',0)<.5?[b0,b0+1]:[b0]).filter(s=>s<F.storeys-(F.kind==='step'?1:0));
  if(!S.balStoreys.length)S.feature='none';
  return S;}

 function fill(seed,wealth,F,S){const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=F.cellar?'cellar':b===S.doorBay?S.door:S.gwin;
  for(let s=1;s<F.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
  if(F.cellar)slots['F.1.'+S.doorBay]=S.door;
  /* a balcony storey: its door at the door's bay (or the middle), the others its windows */
  for(const s of S.balStoreys){slots['F.bal.'+s]=S.feature;const db=n%2?(n-1)/2:S.doorBay;slots['F.'+s+'.'+db]='bdoor';
   if(n>=4)slots['F.'+s+'.'+(db===0?n-1:0)]='bdoor';}
  /* the open sides, flat windows of the storey's family (or blank across a painted side-mural span so no window chops the mural) */
  const sideWin=s=>{const w=s===0?S.gwin:S.uwin;return w==='tib'?'glass':w==='bdoor'?'glass':w;};
  for(const f of F.faces)if(f.id==='E'||f.id==='W')for(let s=F.nd;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=sideMuralOn(F,S,f.id,s)?'blank':sideWin(s);
  /* the back: a small window onto the light well from every upper storey */
  /* a slope house: nothing in the buried undercrofts' back, the door onto the uphill street on the street floor */
  for(let s=F.nd+1;s<F.storeys;s++)slots['B.'+s+'.0']=wealth==='rich'?'glass':S.gwin==='vent'?'vent':'glass';
  if(F.nd)slots['B.'+F.nd+'.0']='door';
  /* the roof stair's doors (the interiors, 2026-12-09): a flat house's ground floor opens onto the stair's foot in the yard; every
     upper storey has a door onto the porch at its floor (the owner, 2026-12-09: a rear door on each floor on each porch): a poor or
     middle house's upper storeys are flats of their own, entered there; a rich house's are its own rooms' back doors (the body's exits) */
  if(F.stair&&!F.nd)slots['B.0.0']='bdoor';
  if(F.stair)for(let s=F.nd+1;s<F.storeys;s++)slots['B.'+s+'.0']='bdoor';
  if(F.kind==='step')slots['F.terr']=wealth==='poor'?'ironrail':S.feature==='balcony'||wealth==='rich'?'balus':'ironrail';
  slots['F.roof']=S.roof;S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  /* the awnings: over the door or the tienda, and over the other ground bays of a shop front; none under a first-floor balcony */
  if(S.awn!=='none'&&!slots['F.bal.1'])for(let b=0;b<n;b++){const g=slots['F.0.'+b];if(!F.cellar&&(g==='tienda'||PARTS[g].slot==='door'||(S.door==='tienda'&&b%2===S.doorBay%2)))slots['F.awn.'+b]=S.awn;}
  return slots;}

 /* ---------------------------------------------------------------- what the house needs of its lot, its height, its triangles */
 function needOf(H){const F=H.frame;let front=F.steps*.3,over=0;
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p)continue;if(k[0]==='F'&&p.proj!=null)front=Math.max(front,p.proj);if(p.over)over=Math.max(over,p.over);}
  return{front:r2(front),over:r2(over),w:F.W,d:F.D};}
 /* the house's height over its ground: plinth, storeys, the slab, the roof's top and the tallest top */
 const ROOF_H={flat:.6,terrace:1.15,sheet:2.6,half:2.6},TOP_H={tinaco:1.6,laundry:1.9,flags:3.1,stairbox:2.6,pots:1.4,pergola:2.6,pavilion:3.9,garden:2.6};
 function heightOf(H){const F=H.frame,y=F.plinth+F.hs.reduce((a,b)=>a+b,0)+.2;let t=ROOF_H[H.slots['F.roof']]||1;
  for(const k in H.slots)if(k.startsWith('top.'))t=Math.max(t,(TOP_H[H.slots[k]]||1)+(H.slots['F.roof']==='sheet'?0:.15));
  return r2(y+t);}
 const extraTris=H=>(H.frame.stair?650*(H.frame.storeys-H.frame.nd)+300:0)+(H.style.mural!=='none'?60:0)+(H.style.plants!=='none'?150*H.style.balStoreys.length:0)+(H.style.band!=='none'?120:0)+(H.style.dado!=='none'?40:0)+(H.style.finish!=='render'?80*H.frame.storeys:0);

 /* ---------------------------------------------------------------- the interior (the owner, 2026-12-09: "do interiors")
    A kits/interiors set item made from the record (kits/interiors/sets/README.md, the item's shape), as Xanadu's modular houses
    make theirs (88p XMOD.interior): the storeys are drawn hollow round it (88od, with the Vernacular's hollow bodies, 69e), so the
    walls are hollow by construction. In the house's own frame (the lot centred on the origin, +z the street, y from the
    downhill ground). The bodies, each a household:
      the undercroft  a slope house's downhill storeys below its street floor (not a cellar: 1.2 m, a store lit by grilles, not a
                      room), entered by the front door, an inside stair between two
      the house       the street floor and up, entered by the front door (the back door on a slope house); a flat house with a
                      roof stair also opens onto the stair's foot. A rich house is one household, its storeys joined by an inside
                      stair; a poor or middle house with a roof stair is a stack of flats, one a storey, each entered from the
                      stair's landing at its floor (the open stair is the stair, as up the lake's hillsides), and without one a
                      single household with its stair inside.
    A storey's clear height is its own less the slab over it (0.2 m, the band drawn at its top); the top storey's ceiling is the
    roof slab. Rooms: the programme by wealth and floor area (IX.PROGRAMS); a shop front opens into a shop. */
 const IXW={poor:.25,middle:.5,rich:.8},WALL_T={poor:.3,middle:.35,rich:.4},SLAB=.2,r3=v=>Math.round(v*1000)/1000;
 const DOOR_W={door:1.0,door2:1.6,store:1.9,bdoor:.9};
 function storeysOf(F){const S=[];let y=F.plinth;
  for(let i=0;i<F.storeys;i++){const h=F.hs[i],sb=F.kind==='step'&&i===F.storeys-1?F.setback:0;S.push({y:r3(y),h,cz:r3(F.cz-sb/2),d:r3(F.D-sb)});y+=h;}return S;}
 /* a household's rooms by storey (its first kind takes the door or the stair's top) */
 function homeOf(H,areas,shop){const W=H.wealth,one=areas.length===1;
  return areas.map((a,i)=>{
   /* a flat of one storey keeps its bed whatever the planner drops: the cottage first (a bed, a hearth, food, a chest), its other
      rooms after it; a shop takes the door, the cottage behind it */
   if(one){const L=a>=34?['cottage',W==='poor'?'store':'bedroom']:['cottage'];return shop&&a>=30&&W!=='poor'?['shop'].concat(L):L;}
   if(i===0){const L=W==='poor'?['cottage']:W==='middle'?['living','kitchen']:(a>=46?['living','kitchen','hall']:['living','kitchen']);return shop&&W!=='poor'?['shop'].concat(L):L;}
   return W==='poor'?(a>=30?['bedroom','store']:['bedroom']):W==='middle'?(a>=30?['bedroom','bedroom']:['bedroom']):(a>=34?['bedroom','study']:['bedroom']);});}
 function interior(H){const F=H.frame,ST=storeysOf(F),t=WALL_T[H.wealth],W=F.W,cx=F.cx,n=F.bays,bw=W/n;
  const area=s=>(W-2*t)*(s.d-2*t),bodies=[],skipped=[];
  /* the doors on a storey, as 88od/88oc draw them: the front's door at its bay, the back's at the west end with a stair */
  const doorsOn=s=>{const st=ST[s],D=[];for(let b=0;b<n;b++){const id=H.slots['F.'+s+'.'+b],p=PARTS[id];if(!p||p.slot!=='door')continue;
    /* a tienda's counter runs across its opening but for the way in at its east end (88oc): that 0.9 m is its door */
    const x=cx-W/2+bw*(b+.5),tw=Math.min(2.6,bw-.45);if(id==='tienda'){D.push({at:[r3(x+tw/2-.525),r3(st.cz+st.d/2)],w:.9,shop:true});continue;}
    D.push({at:[r3(x),r3(st.cz+st.d/2)],w:r3(DOOR_W[id]||1),shop:id==='store'});}
   const bk=H.slots['B.'+s+'.0'];if(bk==='door'||bk==='bdoor')D.push({at:[r3(F.stair?cx-W/2+.5:cx+W*.2),r3(st.cz-st.d/2)],w:DOOR_W[bk],to:'street',id:H.id+'.back.'+s});
   return D;};
  const body=(id,s0,s1)=>{const lv=[],ar=[];let doors=doorsOn(s0);if(!doors.length)return null;
   for(let s=s0;s<=s1;s++){const st=ST[s],L={h:r3(s===F.storeys-1?st.h:st.h-SLAB)};if(st.d!==ST[s0].d||st.cz!==ST[s0].cz)L.poly=KMH.rect(W,st.d,cx,st.cz);lv.push(L);ar.push(area(st));}
   const shop=doors.some(d=>d.shop);doors=doors.map(d=>{const o={at:d.at,w:d.w};if(d.to){o.to=d.to;o.id=d.id;}return o;});
   /* an upper storey's outside doors (a rich house's porch doors): kits/interiors plans a body's outside doors on its ground level
      only, so they ride as exits {level, at, w, id}, each given to the room whose wall holds it by the furnishing pass (94a) */
   const exits=[];for(let s=s0+1;s<=s1;s++)for(const d of doorsOn(s))if(d.to)exits.push({level:s-s0,at:d.at,w:d.w,id:d.id});
   return{id,poly:KMH.rect(W,ST[s0].d,cx,ST[s0].cz),y:ST[s0].y,levels:lv,wall:t,slab:SLAB,roof:'flat',doors,exits,program:homeOf(H,ar,shop),storeys:[s0,s1]};};
  const push=b=>{if(b)bodies.push(b);};
  if(F.nd){if(F.cellar)skipped.push('the cellar (1.2 m, a store under the street floor lit by grilles)');else push(body('under',0,F.nd-1));}
  if(F.stair&&H.wealth!=='rich')for(let s=F.nd;s<F.storeys;s++)push(body('flat'+(s-F.nd+1),s,s));
  else push(body('house',F.nd,F.storeys-1));
  const key='xa_atl_'+H.wealth+'@'+H.seed+'~'+(KMH.u(H.seed,signature(H),0)*1e9>>>0).toString(36);
  return{key,set:'xanadu-atitlan',name:'Atitlan stone house, '+H.wealth+' ('+F.kind+(F.nd?', '+F.dropKind:'')+')',culture:'xanadu',wealth:IXW[H.wealth],
   types:[bodies.length>1?'multi-family dwelling':'single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:bodies.length,residence:true,house:H.id,
   note:'made from the record (XATMOD.interior): '+bodies.map(b=>b.id+' (storeys '+b.storeys[0]+'-'+b.storeys[1]+')').join(', ')+(skipped.length?'; not planned: '+skipped.join(', '):'')};}

 /* ---------------------------------------------------------------- the rules: plain functions on the record */
 const parse=k=>{const a=k.split('.');return{face:a[0],storey:+a[1],bay:+a[2]};};
 const isWin=k=>/^[FEWB]\.\d+\.\d+$/.test(k);
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';if(k.startsWith('top.'))return p.slot!=='top';if(k.startsWith('F.awn.'))return p.slot!=='awn';
   if(k.startsWith('F.bal.'))return p.slot!=='balcony';if(k==='F.terr')return p.slot!=='rail';if(!isWin(k))return true;
   const s=parse(k);if(p.slot==='door')return!((s.storey===(H.frame.cellar?1:0)&&s.face==='F')||(s.face==='B'&&H.frame.nd>0&&s.storey===H.frame.nd));if(p.slot!=='window')return true;
   if(H.slots[k]==='bdoor'&&s.face==='B')return!H.frame.stair;if(p.storeys==='upper'&&s.storey<1)return true;if(p.storeys==='ground'&&s.storey>0)return true;return false;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'bay width':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p||p.minBay==null||!isWin(k)||k[0]!=='F')return false;return p.minBay>H.frame.bayW+1e-9;}),
  'one front door':H=>{const fs=H.frame.cellar?1:0,d=Object.keys(H.slots).filter(k=>k.startsWith('F.'+fs+'.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');return d.length===1?[]:['front doors: '+d.length+', want 1'];},
  /* a slope house's uphill door, and nothing opens in its buried storeys (the back and the sides below the street floor) */
  'a door onto the uphill street':H=>{const F=H.frame;if(!F.nd)return[];const p=PARTS[H.slots['B.'+F.nd+'.0']];return p&&p.slot==='door'?[]:['no door onto the uphill street'];},
  'nothing in the buried storeys':H=>Object.keys(H.slots).filter(k=>isWin(k)&&k[0]!=='F'&&parse(k).storey<H.frame.nd),
  /* the party wall rule: wall to wall, nothing opens or stands on a party face */
  'nothing on a party wall':H=>{const p=H.frame.party,shut=p==='both'?['E','W']:p==='W'?['W']:p==='E'?['E']:[];return Object.keys(H.slots).filter(k=>shut.indexOf(k[0])>=0&&isWin(k));},
  'a face for every side slot':H=>Object.keys(H.slots).filter(k=>isWin(k)&&!H.frame.faces.some(f=>f.id===k[0])),
  'one window family a storey':H=>{const bad=[],fam={};for(const k in H.slots){if(!isWin(k)||k[0]!=='F')continue;const id=H.slots[k];
   if(PARTS[id]&&PARTS[id].slot!=='window'||id==='bdoor'||id==='blank')continue;const s=k.split('.')[1];if(fam[s]==null)fam[s]=id;else if(fam[s]!==id)bad.push(k+' '+id+' beside '+fam[s]);}return bad;},
  'a balcony has its door':H=>{const bad=[];for(const k in H.slots){if(!k.startsWith('F.bal.'))continue;const s=k.split('.')[2];
   if(!Object.keys(H.slots).some(q=>q.startsWith('F.'+s+'.')&&H.slots[q]==='bdoor'))bad.push(k+' with no door onto it');}
   for(const k in H.slots)if(k[0]==='F'&&H.slots[k]==='bdoor'&&!H.slots['F.bal.'+k.split('.')[1]])bad.push(k+' a balcony door with no balcony');return bad;},
  'no balcony on the top storey':H=>Object.keys(H.slots).filter(k=>k.startsWith('F.bal.')&&+k.split('.')[2]>=H.frame.storeys-(H.frame.kind==='step'?1:0)),
  'no awning under a balcony':H=>H.slots['F.bal.1']?Object.keys(H.slots).filter(k=>k.startsWith('F.awn.')):[],
  'a stepped house keeps its terrace rail':H=>(H.frame.kind==='step')!==!!H.slots['F.terr']?['F.terr on a '+H.frame.kind]:[],
  'a walked top on a walked roof':H=>{const r=PARTS[H.slots['F.roof']];return Object.keys(H.slots).filter(k=>k.startsWith('top.')&&PARTS[H.slots[k]]&&
   ((PARTS[H.slots[k]].walked&&!(r&&r.walk))||(H.slots[k]==='pots'&&!(r&&r.parapet))));},
  'an unfinished house has no finished roof':H=>H.style.finish!=='render'&&H.slots['F.roof']==='terrace'?['a terrace on a '+H.style.finish+' house']:[],
  'on its lot':H=>{const F=H.frame,L=H.lot,bad=[],side=F.party==='both'?0:F.party==='W'||F.party==='E'?SIDE:2*SIDE;
   if(Math.abs(F.W+side-L.w)>1e-6)bad.push('width '+F.W+' + '+side+' on a '+L.w+' lot');
   if((F.party==='W'||F.party==='both')&&Math.abs(F.cx-F.W/2+L.w/2)>1e-6)bad.push('the party wall off the lot line');
   if(F.party==='E'&&Math.abs(F.cx+F.W/2-L.w/2)>1e-6)bad.push('the east party wall off the lot line');
   const front=r2(L.d/2-(F.cz+F.D/2));if(H.need.front>front+1e-9)bad.push('front needs '+H.need.front+', has '+front);
   if(F.cz-F.D/2<-L.d/2+.5-1e-9)bad.push('no light well behind');return bad;},
  'a mural of its kind on a rendered wall':H=>{const S=H.style,bad=[];
   if(S.sideMuralSet){if(S.finish==='bare')bad.push('a side mural on a bare house');const sm=MURAL[S.sideMuralSet];if(!sm||sm.kind!=='wall')bad.push('side set '+S.sideMuralSet);}
   if(S.mural==='none')return S.muralSet?bad.concat(['a set with no mural']):bad;
   if(S.finish==='bare')bad.push('a mural on a bare house');const m=MURAL[S.muralSet];if(!m||m.kind!==S.mural)bad.push('set '+S.muralSet+' is no '+S.mural);
   if(S.frieze&&!(MURAL[S.frieze]&&MURAL[S.frieze].kind==='frieze'))bad.push('frieze '+S.frieze);return bad;},
  /* the roof stair: a walked roof has one (and only a walked roof), in a light well deep enough, each storey's two flights and
     their landings across the back wall's width */
  'a walked roof has its stair':H=>{const w=!!(PARTS[H.slots['F.roof']]||{}).walk;return w===!!H.frame.stair?[]:[w?'a walked roof with no stair':'a stair to an unwalked roof'];},
  'the roof stair fits':H=>{const F=H.frame;if(!F.stair)return[];const bad=[],well=r2(H.lot.d/2+F.cz-F.D/2);if(well<STAIR.d-1e-9)bad.push('light well '+well+' under '+STAIR.d);
   /* the stair spans the lot's width (an open side's gap is the same yard); its west landing reaches 0.95 m onto the roof's edge */
   const N=stairN(H),span=N.span,n=N.n,hh=s=>stairHs(H)[s];
   /* every flight takes the tallest storey's count of steps (they stack); the headroom under the flight above (its soffit a
      waist slab parallel to it): a storey less the waist measured upright, less half the next storey's shortfall */
   if(n*STAIR.tread>span+1e-9)bad.push('flights of '+r2(n*STAIR.tread)+' m on a '+span+' m run');
   /* the headroom: under the flight above (a storey less its waist and a riser, less half the next storey's shortfall), and at the
      flights' east end under the landing above (half of each storey less the landing and a riser) */
   for(let s=F.nd;s<F.storeys-1;s++){const r0=hh(s)/2/n,r1=hh(s+1)/2/n,head=Math.min(hh(s)-(r1+STAIR.waist)-r0-Math.max(0,(hh(s)-hh(s+1))/2),(hh(s)+hh(s+1))/2-STAIR.land-r0);
    if(head<STAIR.head-1e-9)bad.push('storey '+s+' headroom '+r2(head)+' m');}
   return bad;},
  'under its height':H=>{const h=r2(heightOf(H)-H.frame.drop),m=MOD_DIMS[MOD[H.wealth]].h;return h>m+1e-9?['height '+h+' over the table\'s '+m]:[];},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };
 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.dropKind,F.bays,F.storeys,S.finish,S.wall,S.trim,S.base,S.sheet,S.dado,S.band,S.mural,S.muralSet,S.muralSpan,S.frieze,S.sideMuralSet,S.sideMuralSpan,S.sideMuralFace,S.plants].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'XATMOD',idPrefix:'xatmod-',defaultWealth:'middle',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:H=>interior(H),rules:RULES,signature});
 /* the def's record for (wealth, v, options): what 88od's defs draw and the Godot pack's menu entry <key>#v names */
 E.forDef=(wealth,v,o)=>{const wi=['poor','middle','rich'].indexOf(wealth);o=o||{};
  return E.house(Object.assign({},o,{wealth,seed:o.seed!=null?o.seed:KMH.seedFor(SEED0,wi,v|0),id:o.id!=null?o.id:MOD[wealth]+(o.frame||o.drop?'~'+[o.frame,o.drop].filter(Boolean).join('+'):'')+'#'+(v|0)}));};
 return Object.assign(E,{MURALS,MURAL,SIDE_MURALS,sideMuralOn,LOTS,MOD,MOD_DIMS,SEED0,KINDS,SIDE,WALLS,TRIMS,heightOf,ROOF_H,TOP_H,DROPS,dropOf,takes,RETAIN,STAIR,flightSteps,stairN,interior,storeysOf,WALL_T,SLAB:SLAB});
})();
if(typeof module!=='undefined')module.exports=XATMOD;
