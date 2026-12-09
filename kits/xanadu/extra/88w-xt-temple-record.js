/* ================================================================= XANADU: modular temples, the record (kits/xanadu/PLAN-MODULAR-TEMPLES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), keyed by name.
   A temple is a PLAN (how its rooms sit on the axis), a list of MASSES wrapped round those rooms, a style chosen first, and
   one part per slot. It is a spec on core/modhouse (KMODHOUSE): the engine's wealth axis carries the temple's TIER.
     XTEMPLE.temple({id, world, seed, tier, order, site, plan, levels})   the record: {id, world, wealth (the tier), seed, lot, frame,
                                              style, slots, need, tris}. order: an XORDER key or null; site: 'town' | 'qiblai'; tier: 'chapel' | 'temple' | 'great';
                                              plan: force one (the sheet's rows), else drawn
     XTEMPLE.validate(T), .edit(T, {slot, part} | {style, value}), .signature(T)     the engine's
     XTEMPLE.heights(T)      {sanctumTop, naveTop, crownTip, flankTop, massTop}: metres above the ground
     XTEMPLE.flankAt(T)      {x, z, on, roof}: where the pair of flankers stands (at +x and -x)
     XTEMPLE.program(T)      the rooms resolved: [{id, name, kind (a kits/interiors room kind), mass, level, rect, y, h, area, access}]
     XTEMPLE.shrine(T)       the sanctum's layers resolved: {focus, throne, back, offer, flank, cols, ceil, light, floor, pieces}
     XTEMPLE.capacity(T), .seats(T)   the nave's seats: counted from its floor, its aisle and its columns (.seatSpots(T): where)
     XTEMPLE.inner(T, mass)  a room's inner faces {x0, x1, z0, z1, y, h, t}; .naveCols(T) the nave's columns
     XTEMPLE.hall(T)         the nave and the sanctum laid out: every piece of furniture and dress, placed (88wb)
     XTEMPLE.PARTS, .TIER, .CAP, .PLANS, .DOMES
   frame: {kind (the plan), plinth, storeys, masses [{id, cx, cz, w, d, y, h, levels}], rooms [{id, role, mass, level, rect, y, h,
   access}], front (z of the front face), entry and entryY (the face the front's part stands on, and its floor above the plinth),
   span, depth, sidesAt, side, flight {w, run, rise: out in front, from the ground to the terrace}, stepsRun. The local frame is the kit's: origin at the lot's
   centre on the ground, +x right, +z front, metres; a mass's y is above the plinth's top. Mass ids: sanctum (the crown stands on
   it; in the tower plan it is the whole shaft), nave, porch, side.a, side.b, stair, lower.
   Slot ids: crown, crown.nave, front, flank.L, flank.R, <mass>.band, <mass>.<face>.<level>.<bay> (faces F E W O: O a side
   room's outer wall), sanctum.F.stack, approach.<what>, sh.<layer> (the sanctum), nv.<layer> (the nave).
   A tier's lot numbers: front and back yards, margin (each side), reach (the nave's back wall past the sanctum, for a side room's door).
   The invariant: the crown stands on the sanctum and is the highest point. The owner's rulings (2026-12-07) are marked. */
const XTEMPLE=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const XO=typeof XORDER!=='undefined'?XORDER:require('./88v-xt-orders.js');
 const{u,pickW,rng,irng,r2}=KMH;
 const sum=a=>a.reduce((s,x)=>s+x,0);

 /* ---------------------------------------------------------------- the parts' metadata (the drawer: T1)
    slot: the kind of slot it fits. wealth: the tiers that may have it (the engine's name for the axis). tris: an estimate.
    crown: rise [a, b] (its height is a + b x the sanctum's width), over (how far its eave stands out), dome. flank: f [lo, hi]
    (its top between the nave's roof and the crown's tip), or roof (it sits on the nave's roof corners, h high), r its radius.
    window: upper (not at ground level). light: drop (how far it hangs), electric. */
 const ALL=['chapel','temple','great'],TM=['temple','great'],GR=['great'];
 const PARTS={
  /* the crown, over the sanctum */
  gyaphib1:{slot:'crown',wealth:ALL,tris:900,rise:[2.9,.1],over:.9,name:'gilt roof'},
  gyaphib2:{slot:'crown',wealth:ALL,tris:1700,rise:[3.9,.2],over:.9,name:'gilt roof, two tiers'},
  gyaphib3:{slot:'crown',wealth:TM,tris:2500,rise:[4.9,.3],over:.9,name:'gilt roof, three tiers'},
  onion:{slot:'crown',wealth:ALL,tris:2200,rise:[.6,1],over:0,dome:true,name:'onion dome'},
  tiledome:{slot:'crown',wealth:ALL,tris:2000,rise:[.6,.9],over:0,dome:true,name:'tiled dome on a drum'},
  lantern:{slot:'crown',wealth:ALL,tris:1500,rise:[4.8,0],over:1.3,daylight:true,name:'lantern gallery under a wide eave'},
  chhatri:{slot:'crown',wealth:ALL,tris:1800,rise:[2.6,.22],over:0,name:'crest of chhatris'},
  conical:{slot:'crown',wealth:ALL,tris:700,rise:[.8,.7],over:.5,name:'conical roof'},
  toron:{slot:'crown',wealth:ALL,tris:1100,rise:[2,1],over:0,name:'toron spire'},
  beacon:{slot:'crown',wealth:ALL,tris:1300,rise:[4.8,0],over:.4,daylight:true,name:'beacon lamp room'},
  /* the nave's roof edge */
  parapet:{slot:'navecrown',wealth:ALL,tris:200,name:'parapet'},
  banded:{slot:'navecrown',wealth:ALL,tris:520,name:'twig band and parapet'},
  crenel:{slot:'navecrown',wealth:ALL,tris:480,name:'crenel'},
  giltlow:{slot:'navecrown',wealth:TM,tris:900,name:'lesser gilt roof'},
  chhatris:{slot:'navecrown',wealth:TM,tris:1400,corners:true,name:'corner chhatris'},
  /* the front: the frame of the way in */
  portico:{slot:'front',wealth:ALL,tris:950,proj:2.1,name:'portico'},
  pishtaq:{slot:'front',wealth:ALL,tris:800,proj:.7,name:'pishtaq'},
  keyhole:{slot:'front',wealth:ALL,tris:420,proj:.5,name:'keyhole door'},
  arcade:{slot:'front',wealth:ALL,tris:1100,proj:2.4,name:'arcade across the front'},
  pargate:{slot:'front',wealth:ALL,tris:700,proj:1.2,name:'parabolic gate between pylons'},
  /* the flankers, a pair at the nave's front corners */
  minaret:{slot:'flank',wealth:ALL,tris:900,f:[.6,.85],r:.7,name:'minaret'},
  drum:{slot:'flank',wealth:ALL,tris:700,f:[.12,.4],r:1.5,name:'drum tower'},   /* r: a town temple's; a chapel's is 1.05 */
  fchhatri:{slot:'flank',wealth:ALL,tris:500,roof:2.3,r:.9,name:'chhatri'},
  pavilion:{slot:'flank',wealth:TM,tris:600,roof:2.7,r:1.1,name:'gilt pavilion'},
  bastion:{slot:'flank',wealth:ALL,tris:500,f:[.1,.3],r:2.3,name:'square bastion'},
  /* the windows */
  tib:{slot:'window',wealth:ALL,tris:220,name:'Tibetan window'},
  win:{slot:'window',wealth:ALL,tris:90,name:'glazed window'},
  jali:{slot:'window',wealth:ALL,tris:110,name:'jali screen'},
  niche:{slot:'window',wealth:ALL,tris:40,name:'blind niche'},
  glass:{slot:'window',wealth:ALL,tris:140,name:'coloured glass'},
  jharokha:{slot:'window',wealth:ALL,tris:900,upper:true,name:'jharokha'},
  stackwin:{slot:'stack',wealth:ALL,tris:700,name:'window column the shaft\'s height'},
  /* the bands */
  kemar:{slot:'band',wealth:ALL,tris:260,name:'red band with gilt roundels'},
  script:{slot:'band',wealth:ALL,tris:120,name:'inscription band in tile'},
  paint:{slot:'band',wealth:ALL,tris:60,name:'painted band'},
  /* the approach */
  steps:{slot:'stair',wealth:ALL,tris:120,name:'steps up the plinth'},
  flight:{slot:'stair',wealth:ALL,tris:420,name:'flight up through the lower tier'},
  drums:{slot:'approach',wealth:ALL,tris:600,name:'prayer drums along the base'},
  wayshrines:{slot:'approach',wealth:ALL,tris:400,name:'shrines flanking the steps'},
  pennants:{slot:'approach',wealth:ALL,tris:240,name:'pennant lines from the crown'},
  pool:{slot:'approach',wealth:ALL,tris:160,name:'pool before the door'},
  garden:{slot:'approach',wealth:ALL,tris:500,name:'garden in the forecourt'},
  banners:{slot:'approach',wealth:ALL,tris:200,name:'banner poles'},
  /* the sanctum's layers (section 5): furniture and dress, counted in the temple's triangles */
  veneration:{slot:'focus',wealth:ALL,tris:900,fh:0,name:'what the Order venerates'},   /* fh: the piece's height; the Order's is made to fit */
  damsel:{slot:'focus',wealth:ALL,tris:900,fh:2.9,piece:'xanadu_court_damsel_image',name:'the Damsel\'s image'},
  wheel:{slot:'focus',wealth:ALL,tris:700,fh:5.4,piece:'xanadu_court_great_wheel',name:'the Wheel'},
  dulcimer:{slot:'focus',wealth:ALL,tris:600,fh:2.85,piece:'xanadu_court_dulcimer_shrine',name:'the dulcimer shrine'},
  dais2:{slot:'throne',wealth:ALL,tris:120,tiers:2,name:'throne of two steps'},
  dais3:{slot:'throne',wealth:ALL,tris:200,tiers:3,name:'throne of three steps'},
  dais4:{slot:'throne',wealth:TM,tris:300,tiers:4,name:'throne of four steps'},
  dais5:{slot:'throne',wealth:GR,tris:400,tiers:5,name:'throne of five steps'},
  mural:{slot:'back',wealth:ALL,tris:20,name:'painted wall'},
  hanging:{slot:'back',wealth:ALL,tris:60,name:'hanging'},
  aedicule:{slot:'back',wealth:TM,tris:900,name:'gilt aedicule'},
  muqarnas:{slot:'back',wealth:ALL,tris:1200,name:'muqarnas niche'},
  tileniche:{slot:'back',wealth:ALL,tris:300,name:'tiled niche'},
  jaliscreen:{slot:'back',wealth:ALL,tris:260,name:'pierced marble screen'},
  altars:{slot:'offer',wealth:ALL,tris:500,pieces:['xanadu_court_honey_altar','xanadu_court_milk_altar'],name:'the honey altar and the milk altar'},
  bowls:{slot:'offer',wealth:ALL,tris:900,pieces:['xanadu_court_honey_altar','xanadu_court_milk_altar','qiblai_common_seven_offering_bowls','xanadu_common_butter_lamp_rack'],name:'the two altars, the seven bowls, a lamp rack'},
  full:{slot:'offer',wealth:TM,tris:1500,pieces:['xanadu_court_honey_altar','xanadu_court_milk_altar','qiblai_common_seven_offering_bowls','xanadu_common_butter_lamp_rack','xanadu_court_censer','xanadu_court_incense_burner'],name:'the two altars, the seven bowls, lamp racks and censers'},
  lamptrees:{slot:'shflank',wealth:ALL,tris:400,pieces:['xanadu_court_lamp_tree'],name:'lamp trees'},
  orderbanners:{slot:'shflank',wealth:ALL,tris:300,name:'the banners in pairs'},
  drumgong:{slot:'shflank',wealth:ALL,tris:500,pieces:['xanadu_common_hour_drum','xanadu_common_alarm_gong'],name:'the hour drum and the gong'},
  four:{slot:'cols',wealth:ALL,tris:480,n:4,name:'four great columns'},
  eight:{slot:'cols',wealth:GR,tris:960,n:8,name:'eight great columns'},   /* a sanctum deeper than a town temple's: the great tier's */
  rows:{slot:'navecols',wealth:ALL,tris:0,name:'two rows of columns'},
  beams:{slot:'ceil',wealth:ALL,tris:200,name:'painted beams'},
  coffers:{slot:'ceil',wealth:ALL,tris:600,name:'coffered ceiling'},
  roundels:{slot:'ceil',wealth:ALL,tris:300,name:'painted roundels'},
  domeceil:{slot:'ceil',wealth:ALL,tris:800,name:'the dome\'s underside, a ring of windows'},
  muqvault:{slot:'ceil',wealth:TM,tris:1400,name:'muqarnas vault'},
  lanternwell:{slot:'ceil',wealth:ALL,tris:300,daylight:true,name:'well open to the lantern'},
  lamps:{slot:'light',wealth:ALL,tris:200,drop:0,pieces:['xanadu_common_butter_lamp_rack'],name:'standing butter lamps'},
  lampwheel:{slot:'light',wealth:ALL,tris:400,drop:1.2,name:'eight-spoked wheel of butter lamps'},
  rings:{slot:'light',wealth:TM,tris:900,drop:2.6,name:'tiered rings of lamps'},
  daylight:{slot:'light',wealth:ALL,tris:0,drop:0,name:'the crown\'s daylight alone'},
  chandelier:{slot:'light',wealth:TM,tris:1200,drop:2.2,electric:true,pieces:['xanadu_court_great_chandelier'],name:'electric chandelier'},
  runner:{slot:'floor',wealth:ALL,tris:10,name:'runner on the axis'},
  carpet:{slot:'floor',wealth:ALL,tris:20,name:'carpet field'},
  cushionring:{slot:'floor',wealth:ALL,tris:300,pieces:['xanadu_court_floor_cushions'],name:'carpet and a ring of cushions'},
  /* the nave */
  cushions:{slot:'seats',wealth:ALL,tris:0,pitch:.75,name:'cushions in rows'},   /* pitch: a seat's width along its row; rows are 1.1 m apart */
  saf:{slot:'seats',wealth:ALL,tris:20,pitch:.68,name:'carpet of row niches'},
  cots:{slot:'seats',wealth:GR,tris:0,pitch:1.25,row:2.7,len:2.0,wid:.9,name:'cots in turnings'},   /* len, wid: what a seat takes of the floor, where it is more than a cushion */
  desks:{slot:'seats',wealth:GR,tris:0,pitch:1.5,row:2.0,len:1.2,wid:.9,name:'reading desks'},
  mats:{slot:'seats',wealth:['chapel'],tris:0,pitch:.82,name:'reed mats'},
  wheels:{slot:'navewall',wealth:ALL,tris:800,pieces:['xanadu_common_prayer_wheels'],name:'prayer wheels down the walls'},
  hangings:{slot:'navewall',wealth:ALL,tris:120,name:'hangings'},
  muralband:{slot:'navewall',wealth:ALL,tris:20,name:'mural band'},
  /* a grand chapel's showpiece (kits/qiblai/PLAN-GRAND-CHAPELS.md section 4): one a great Order, the great tier's only; what it holds is counted */
  lightshaft:{slot:'show',wealth:GR,tris:600,name:'a shaft of daylight down the tower onto the Eye'},
  library:{slot:'show',wealth:GR,tris:9000,name:'a library: scripture boxes shelved down every wall, reading desks for seats'},
  lampwall:{slot:'show',wealth:GR,tris:6000,name:'a wall of butter lamps'},
  rill:{slot:'show',wealth:GR,tris:600,name:'a thread of water down the nave, a tea hearth'},
  lightwall:{slot:'show',wealth:GR,tris:2500,name:'the Light Wall: a wall of coloured glass'},
  cotshall:{slot:'show',wealth:GR,tris:800,name:'cots in place of seats, the wheels bound and stilled'},
  bowwall:{slot:'show',wealth:GR,tris:7000,name:'a wall of unstrung bows'},
  basins:{slot:'show',wealth:GR,tris:900,name:'seven basins, the side aisles a ward'},
  /* a field chapterhouse's (88we): the History Monks' watch on the Singing Gjár, eight fissures (biomes/highrift/PLAN.md station 5) */
  horns:{slot:'show',wealth:GR,tris:1400,name:'eight listening horns through the wall, one trained on each fissure, a watch desk at each'}
 };
 /* which slot kind an id takes */
 function slotKind(k){
  if(k==='crown')return'crown';if(k==='show')return'show';if(k==='crown.nave')return'navecrown';if(k==='front')return'front';
  if(k==='flank.L'||k==='flank.R')return'flank';if(k==='sanctum.F.stack')return'stack';
  if(k==='approach.stair')return'stair';if(k.startsWith('approach.'))return'approach';
  if(k.endsWith('.band'))return'band';
  if(k==='sh.focus')return'focus';if(k==='sh.throne')return'throne';if(k==='sh.back')return'back';if(k==='sh.offer')return'offer';
  if(k==='sh.flank')return'shflank';if(k==='sh.cols')return'cols';if(k==='sh.ceil')return'ceil';if(k==='sh.light'||k==='nv.light')return'light';
  if(k==='sh.floor')return'floor';if(k==='nv.cols')return'navecols';if(k==='nv.seats')return'seats';if(k==='nv.walls')return'navewall';
  if(/\.[FEWO]\.\d+\.\d+$/.test(k))return'window';return null;}
 const parseWin=k=>{const m=/^(.*)\.([FEWO])\.(\d+)\.(\d+)$/.exec(k);return m?{mass:m[1],face:m[2],level:+m[3],bay:+m[4]}:null;};

 /* ---------------------------------------------------------------- the tiers (the owner, 2026-12-07: ordinary temples in the towns
    and the estate villages; "a bigger version to make fancy temples later": a third tier, great, is left for then) */
 const TIER={
  chapel:{front:3,back:1,margin:1.2,reach:1.3,plinth:[.4,.9],sanctum:{w:[5.6,7.2],h:[4.4,5.6]},dome:{h:[4.0,4.8]},
   nave:{over:[.4,1.8],dk:[1.25,1.7],h:[3.3,4.0]},sides:1,side:{w:[3.0,3.8],d:[3.4,4.6],h:[2.9,3.2]},porch:null,
   tower:{w:[5.4,6.4],levels:[3,4],h0:[4.4,5.2],lh:[2.9,3.2]},flight:[1.8,2.2],
   frame:[['axial',5],['tower',2],['domed',2],['stacked',1.5]],lavish:[.2,.5],minSeats:4},
  temple:{front:5,back:1.5,margin:2,reach:1.8,plinth:[.9,1.6],sanctum:{w:[8,10.5],h:[6.2,8.4]},dome:{h:[5.5,7]},
   nave:{over:[1,4],dk:[1.4,2.0],h:[4.6,5.8]},sides:2,side:{w:[4.2,5.4],d:[5,7],h:[3.3,3.7]},porch:{d:[3.4,4.6],h:[3.6,4.2]},
   tower:{w:[7.6,9.4],levels:[4,5],h0:[5.8,7],lh:[3.2,3.6]},flight:[2.6,3.4],
   frame:[['axial',4],['tower',2.5],['domed',2],['stacked',2.5]],lavish:[.5,.85],minSeats:18},
  /* the great tier (the owner, 2026-12-07: "a bigger version to make fancy temples"; the grand chapels of Qiblai are its first):
     a sanctum the throne stands free in, a nave of a hundred seats and more, a gate hall, the court plan */
  great:{front:7,back:2,margin:3,reach:2.4,plinth:[1.6,2.4],sanctum:{w:[13.5,15.5],h:[11,13.5]},dome:{h:[9,10]},
   nave:{over:[2,4.5],dk:[1.5,1.85],h:[7,8.4]},sides:2,side:{w:[6,7.5],d:[8,10.5],h:[4.6,5.2]},porch:{d:[5,6.4],h:[5.6,6.4]},
   tower:{w:[12,13.5],levels:[4,5],h0:[9.5,10.5],lh:[3.4,3.8]},flight:[4,5],court:{d:[11,14]},
   frame:[['axial',4],['tower',2],['stacked',2],['court',2]],lavish:[.92,1],minSeats:90}
 };
 /* estimates until the drawer measures them (T1): the parts' triangles above are guesses, the caps sit over what they add up to */
 const CAP={chapel:20000,temple:40000,great:110000};
 const PLANS=['axial','tower','domed','stacked','court'];   /* court: the great tier's (a tier's TIER.court) */
 /* the owner, 2026-12-07: "qiblai will not have domes but other settlements can" (the Qiblai kit keeps its domes to the Temple
    Mountain). The tiers that may be domed, by site; the domed plan is one storey in every mass by construction. */
 const DOMES={town:['chapel','temple'],qiblai:[],order:[]};
 /* a site's grammar: the parts it never takes. Qiblai's is the Qiblai kit's (kits/qiblai/README.md, "The style"); 'order' is the
    History Monks' own houses outside Qiblai (LORE.md 6.15: Longsong and the chapterhouses: battered whitewashed walls, the parabolic
    gate, the toron spire, drum halls under tile cones, the Order's blue), so a cone is theirs and a beacon is not */
 const SITE_NO={qiblai:{chhatri:1,conical:1,onion:1,tiledome:1,pishtaq:1,minaret:1,fchhatri:1,chhatris:1},
  order:{chhatri:1,onion:1,tiledome:1,pishtaq:1,minaret:1,fchhatri:1,chhatris:1,bastion:1,beacon:1,keyhole:1}};
 const domeOK=(tier,site)=>(DOMES[site]||DOMES.town).indexOf(tier)>=0;
 /* the menus the plan, the family and the tier set */
 const FAMILY={axial:[['tibetan',5],['persian',2],['indian',2],['turkish',1]],tower:[['tibetan',7],['indian',2],['persian',1]],
  domed:[['persian',5],['turkish',3],['indian',2]],stacked:[['tibetan',8],['indian',2]],court:[['tibetan',5],['indian',3],['persian',2]]};
 /* a weight of .001: there only for an Order's predisposition to take up (the Beacon's lamp room, the Flashing Eye's lantern) */
 const CROWN={axial:[['gyaphib1',5],['gyaphib2',3],['gyaphib3',1],['chhatri',2],['toron',.5],['lantern',1.5],['beacon',.001]],
  tower:[['lantern',4],['gyaphib1',3],['gyaphib2',2],['conical',2],['chhatri',1],['toron',.5],['beacon',.5]],
  domed:[['tiledome',5],['onion',4]],
  stacked:[['gyaphib2',4],['gyaphib3',3],['gyaphib1',2],['chhatri',1.5],['toron',.5],['lantern',.001],['beacon',.001]],
  court:[['gyaphib1',4],['gyaphib2',4],['gyaphib3',1],['lantern',2],['chhatri',1.5],['toron',.5],['beacon',.001]]};
 const FAM={
  tibetan:{crown:{chhatri:.3},front:[['portico',5],['keyhole',3]],flank:[['none',5],['drum',3],['pavilion',2]],
   skin:[['wash',6],['earth',2]],win:[['tib',6],['niche',1]],band:[['kemar',6],['paint',2]],
   back:[['mural',4],['aedicule',3],['hanging',3]],ceil:[['beams',3],['coffers',3],['roundels',3]],seats:[['cushions',5],['mats',2]],
   navecrown:[['banded',5],['parapet',3],['giltlow',2]],wrap:[['lacquer',5],['diaper',3]],tile:[['mosC',3],['mosD',3],['pietra',2],['gilt',2]]},
  persian:{crown:{},front:[['pishtaq',7],['arcade',2]],flank:[['minaret',5],['none',4]],
   skin:[['tile',5],['wave',2],['wash',3]],win:[['jali',4],['glass',3],['niche',2]],band:[['script',6],['paint',2]],
   back:[['muqarnas',4],['tileniche',4],['mural',1]],ceil:[['muqvault',3],['coffers',2],['roundels',2]],seats:[['saf',6],['cushions',2]],
   navecrown:[['parapet',5],['banded',2]],wrap:[['tile',5],['spiral',3]],tile:[['zel',4],['haft',4],['mosA',2],['mosB',2]]},
  indian:{crown:{chhatri:4},front:[['portico',4],['pishtaq',3],['arcade',2]],flank:[['fchhatri',5],['none',3]],
   skin:[['sandstone',5],['marble',3],['wash',2]],win:[['jali',5],['win',2]],band:[['paint',4],['kemar',2]],
   back:[['aedicule',3],['jaliscreen',3],['mural',2]],ceil:[['coffers',3],['roundels',3],['beams',1]],seats:[['cushions',4],['mats',2]],
   navecrown:[['chhatris',4],['parapet',3],['banded',2]],wrap:[['spiral',4],['diaper',3],['lacquer',1]],tile:[['pietra',4],['leaf',3],['mosD',2]]},
  turkish:{crown:{},front:[['portico',5],['pishtaq',3]],flank:[['minaret',5],['none',3]],
   skin:[['wash',4],['tile',3],['marble',2]],win:[['win',4],['glass',3]],band:[['script',4],['paint',3]],
   back:[['tileniche',4],['muqarnas',2],['mural',2]],ceil:[['coffers',3],['roundels',3]],seats:[['saf',6],['cushions',1]],
   navecrown:[['parapet',5],['banded',2]],wrap:[['diaper',3],['tile',3],['spiral',2]],tile:[['btile',4],['haft',3],['mosB',2]]}
 };
 /* a predisposition (the owner, 2026-12-07: "strong but not absolute"): the first group of the Order's with a member on the menu
    takes XORDER.LEAN of the menu's weight; the rest keep their own weights between them */
 function leaned(list,groups){if(!groups)return list;
  for(const g of groups){const inG=list.filter(e=>g.indexOf(e[0])>=0&&e[1]>0);if(!inG.length)continue;
   const tg=sum(inG.map(e=>e[1])),tr=sum(list.filter(e=>g.indexOf(e[0])<0).map(e=>e[1]));if(tr<=0)return list;
   const k=XO.LEAN/(1-XO.LEAN)*tr/tg;return list.map(e=>g.indexOf(e[0])>=0?[e[0],e[1]*k]:e);}
  return list;}
 const allowed=(list,tier)=>list.filter(e=>e[0]==='none'||!PARTS[e[0]]||PARTS[e[0]].wealth.indexOf(tier)>=0);
 const orderOf=T=>XO.get(T.style?T.style.order:T);

 /* ---------------------------------------------------------------- the frame: the plan, its masses and its rooms */
 const massOf=(F,id)=>F.masses.find(m=>m.id===id)||null;
 function frameOf(seed,tier,_engineKind,o){o=o||{};const M=TIER[tier],O=XO.get(o.order),site=o.site||'town';
  /* the plan is drawn here, not by the engine: the Order's predisposition and the dome ruling both bear on it */
  const menu=M.frame.filter(e=>e[0]!=='domed'||domeOK(tier,site));
  const plan=o.plan&&PLANS.indexOf(o.plan)>=0&&(o.plan!=='domed'||domeOK(tier,site))&&(o.plan!=='court'||M.court)?o.plan:pickW(seed,'plan',leaned(menu,O&&O.lean.plan));
  const R=(name,a)=>rng(seed,name,a[0],a[1]);
  const plinth=r2(R('plinth',M.plinth));
  const masses=[],rooms=[];
  /* built with the back wall on z = 0 and the axis on x = 0; shifted onto the lot at the end */
  const mass=(id,cx,z0,w,d,y,levels)=>{const m={id,cx:r2(cx),cz:r2(z0+d/2),w:r2(w),d:r2(d),y:r2(y),levels:levels.map(r2)};m.h=r2(sum(m.levels));masses.push(m);return m;};
  const room=(id,role,m,level,access,rect)=>{let y=m.y;for(let i=0;i<level;i++)y+=m.levels[i];
   rooms.push({id,role,mass:m.id,level,rect:rect||{cx:m.cx,cz:m.cz,w:m.w,d:m.d},y:r2(y),h:m.levels[level],access});};
  const side=u(seed,'side.x',5)<.5?-1:1;          /* which flank the first side room (or the stair) takes */
  const F={kind:plan,plinth,side};
  const sideDims=i=>({w:r2(R('side.'+i+'.w',M.side.w)),d:r2(R('side.'+i+'.d',M.side.d)),h:r2(R('side.'+i+'.h',M.side.h))});
  const sideIds=['side.a','side.b'],roles=M.sides===1?['devotion']:['affairs','devotion'];
  let frontZ=0;
  const porch=(nw,nh,z)=>{if(!M.porch)return z;const pw=r2(Math.max(4.4,nw*rng(seed,'porch.wk',.5,.8))),pd=r2(R('porch.d',M.porch.d)),ph=r2(Math.min(R('porch.h',M.porch.h),nh-.5));
   room('porch','porch',mass('porch',0,z,pw,pd,0,[ph]),0,'street');return z+pd;};
  if(plan==='axial'||plan==='domed'||plan==='court'){
   const sw=r2(R('s.w',M.sanctum.w)),sd=plan==='domed'?sw:r2(sw*rng(seed,'s.dk',.85,1.05)),sh=r2(R('s.h',plan==='domed'?M.dome.h:M.sanctum.h));
   const at=plan==='court'?'court':plan==='domed'?'sanctum':(u(seed,'sidesAt',6)<.5?'nave':'sanctum');F.sidesAt=at;
   let nw=sw+R('n.over',M.nave.over);if(at==='sanctum')nw=Math.max(nw,sw+2*M.reach);nw=r2(nw);   /* the nave's back wall reaches past the sanctum to each side room, for its door */
   const nd=r2(sd*(plan==='domed'?rng(seed,'n.dk',.85,1.3):R('n.dk',M.nave.dk))),nh=r2(plan==='domed'?sh-rng(seed,'n.drop',.4,1.2):Math.min(R('n.h',M.nave.h),sh-.8));
   const S=mass('sanctum',0,0,sw,sd,0,[sh]);room('sanctum','sanctum',S,0,'nave');
   const N=mass('nave',0,sd,nw,nd,0,[nh]);room('nave','nave',N,0,plan==='court'?'court':M.porch&&plan!=='domed'?'porch':'street');
   if(plan==='court'){   /* a court before the nave: the side rooms its two ranges, the gate hall closing its front */
    const cd=r2(R('court.d',M.court.d)),D=sideDims(0),pd=r2(R('porch.d',M.porch.d)),ph=r2(Math.min(R('porch.h',M.porch.h),nh-.5));
    for(let i=0;i<2;i++)room(sideIds[i],roles[i],mass(sideIds[i],(i===0?side:-side)*(nw/2+D.w/2),sd+nd,D.w,cd,0,[D.h]),0,'court');
    room('porch','porch',mass('porch',0,sd+nd+cd,nw+2*D.w,pd,0,[ph]),0,'street');F.court={w:nw,d:cd,z0:r2(sd+nd)};frontZ=sd+nd+cd+pd;}
   else for(let i=0;i<M.sides;i++){const D=sideDims(i),sx=i===0?side:-side;
    if(at==='sanctum'){D.d=r2(Math.min(D.d,sd));room(sideIds[i],roles[i],mass(sideIds[i],sx*(sw/2+D.w/2),sd-D.d,D.w,D.d,0,[D.h]),0,'nave');}
    else{D.d=r2(Math.min(D.d,nd-.6));room(sideIds[i],roles[i],mass(sideIds[i],sx*(nw/2+D.w/2),sd,D.w,D.d,0,[D.h]),0,'nave');}}
   if(plan!=='court')frontZ=plan==='domed'?sd+nd:porch(nw,nh,sd+nd);
  }else if(plan==='tower'){
   const tw=r2(R('t.w',M.tower.w)),L=o.levels>0?Math.round(o.levels):irng(seed,'t.levels',M.tower.levels[0],M.tower.levels[1]),l0=r2(R('t.h0',M.tower.h0)),lh=r2(R('t.lh',M.tower.lh));
   const levels=[l0];for(let i=1;i<L;i++)levels.push(lh);
   const S=mass('sanctum',0,0,tw,tw,0,levels);room('sanctum','sanctum',S,0,'nave');
   /* the rooms stacked over the sanctum, reached by a stair beside the shaft so the sanctum's floor stays clear */
   room('side.a',M.sides===1?'devotion':'affairs',S,1,'stair');for(let i=2;i<L;i++)room('cell.'+(i-1),'cell',S,i,'stair');
   const stW=2.6,stD=Math.min(3.6,tw),stH=r2(sum(levels.slice(0,L-1))+2.3);
   mass('stair',side*(tw/2+stW/2),tw-stD,stW,stD,0,[stH]);
   const nw=r2(tw+2*Math.max(stW,M.reach)+R('n.over',M.nave.over)),nd=r2(tw*R('n.dk',M.nave.dk)),nh=r2(Math.min(R('n.h',M.nave.h),S.h-2.5));
   room('nave','nave',mass('nave',0,tw,nw,nd,0,[nh]),0,M.porch?'porch':'street');
   if(M.sides>1){const D=sideDims(1);D.d=r2(Math.min(D.d,tw));room('side.b','devotion',mass('side.b',-side*(tw/2+D.w/2),tw-D.d,D.w,D.d,0,[D.h]),0,'nave');}
   F.sidesAt='shaft';frontZ=porch(nw,nh,tw+nd);
  }else{   /* stacked: a lower tier with the side rooms at ground level, the nave and the sanctum on it, a flight up its front from the ground */
   const sw=r2(R('s.w',M.sanctum.w)),sd=r2(sw*rng(seed,'s.dk',.85,1.05)),sh=r2(R('s.h',M.sanctum.h));
   const nw=r2(sw+R('n.over',M.nave.over)),nd=r2(sd*R('n.dk',M.nave.dk)),nh=r2(Math.min(R('n.h',M.nave.h),sh-.8));
   const lh=r2(rng(seed,'l.h',3.0,3.6)),fw=r2(R('flight.w',M.flight)),run=r2(Math.round((plinth+lh)/.17)*.34);   /* the kit's flight: 0.17 m risers, 0.34 m treads (xnFlight) */
   const D0=sideDims(0),rd=r2(Math.max(D0.d,3.4)),T=r2(rd+.4);let walk=rng(seed,'l.walk',1.0,1.8);walk=r2(Math.max(walk,(fw+2*(D0.w+.4)-nw)/2));   /* the terrace all round: the temple's kora */
   const LW=r2(nw+2*walk),LD=r2(walk+sd+nd+T);
   const Lo=mass('lower',0,0,LW,LD,0,[lh]);
   room('sanctum','sanctum',mass('sanctum',0,walk,sw,sd,lh,[sh]),0,'nave');
   room('nave','nave',mass('nave',0,walk+sd,nw,nd,lh,[nh]),0,'terrace');
   const rw=r2((LW-fw)/2);
   for(let i=0;i<M.sides;i++){const sx=i===0?side:-side;room(sideIds[i],roles[i],Lo,0,'forecourt',{cx:r2(sx*(fw/2+rw/2)),cz:r2(LD-rd/2),w:rw,d:rd});}
   F.sidesAt='lower';F.flight={w:fw,run,rise:r2(plinth+lh)};F.walk=walk;F.terrace=T;frontZ=LD;
  }
  /* onto the lot: the axis on its centre line, the back wall a margin off the back */
  let xm=0;for(const m of masses)xm=Math.max(xm,Math.abs(m.cx)+m.w/2);
  /* the way up: steps up the plinth, or the stacked plan's flight from the ground to its terrace; both stand out in front */
  const stepsRun=F.flight?0:r2(Math.max(2,Math.round(plinth/.17))*.34),yard=M.front+stepsRun+(F.flight?F.flight.run:0);
  const lot={w:Math.ceil(2*xm+2*M.margin),d:Math.ceil(frontZ+yard+M.back)},dz=r2(-lot.d/2+M.back);
  for(const m of masses)m.cz=r2(m.cz+dz);for(const r of rooms)r.rect.cz=r2(r.rect.cz+dz);if(F.court)F.court.z0=r2(F.court.z0+dz);
  const nv=masses.find(m=>m.id==='nave');
  F.masses=masses;F.rooms=rooms;F.front=r2(frontZ+dz);F.entry=F.flight?r2(nv.cz+nv.d/2):F.front;F.entryY=F.flight?nv.y:0;F.span=r2(2*xm);F.depth=r2(frontZ);F.stepsRun=stepsRun;
  F.storeys=Math.max.apply(null,masses.map(m=>m.levels.length))+(plan==='stacked'?1:0);
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- the style, then the slots */
 function styleOf(seed,tier,F,o){o=o||{};const M=TIER[tier],O=XO.get(o.order),L=O?O.lean:{},S={};
  S.order=O?O.key:null;S.site=o.site||'town';
  /* in Qiblai the kit's own grammar: Tibetan detail, the walls washed in the Order's colour (kits/qiblai/README.md, "The style") */
  const qib=S.site==='qiblai'||S.site==='order';   /* the Order's houses keep the same discipline: Tibetan detail, a wash, lacquer */
  S.family=qib?'tibetan':pickW(seed,'family',leaned(FAMILY[F.kind],L.family));const Fm=FAM[S.family];
  /* an Order may keep to some skins outright (O.only: the White Lily's temples are white) */
  const skins=O&&O.only&&O.only.skin?Fm.skin.filter(e=>O.only.skin.indexOf(e[0])>=0):[];
  S.skin=qib?'wash':skins.length?pickW(seed,'skin',leaned(skins,L.skin)):O&&O.only&&O.only.skin?O.only.skin[0]:pickW(seed,'skin',leaned(Fm.skin,L.skin));
  S.win=pickW(seed,'win',leaned(Fm.win,L.win));
  S.wrap=qib?'lacquer':pickW(seed,'wrap',Fm.wrap);   /* Qiblai's columns are painted in the Order's colour, banded in gilt */
  /* the glazed tile of the wall behind the throne and of the nave's mural band: the family's, bent by the Order */
  S.tile=pickW(seed,'tile',leaned(Fm.tile,L.tile));
  S.lavish=r2(Math.max(.1,Math.min(1,rng(seed,'lavish',M.lavish[0],M.lavish[1])+(O?O.lavish:0))));
  S.flankF=r2(u(seed,'flankF',7));S.seatFill=r2(rng(seed,'seatFill',.7,.95));
  S.affairs=pickW(seed,'affairs',[['sacristy',4],['office',3],['scripture',3]]);
  S.lit=!!(O&&O.electric&&tier!=='chapel');   /* electric lamps: on record for two Orders only */
  /* a grand chapel's showpiece: what it counts (lamps, bows, cots, basins), and the band kept clear of seats along the nave's walls */
  const show=tier==='great'&&O&&O.show?O.show:null;if(show&&show.n!=null)S.showN=show.n;
  S.stacks=1;   /* a library's levels of shelves: 2 is a gallery round the nave (an edit: 88we's Grand Library) */
  S.sideBand=show&&show.part==='basins'?3.0:show&&(show.part==='lampwall'||show.part==='bowwall'||show.part==='library')?1.5:1;
  return S;}

 /* a window bay of a mass's side wall is free when no other mass stands against it */
 function bayFree(F,m,face,z0,z1){const x=m.cx+(face==='E'?1:-1)*m.w/2;
  for(const o of F.masses){if(o===m)continue;if(o.cx-o.w/2>x+.05||o.cx+o.w/2<x-.05)continue;
   if(Math.min(z1,o.cz+o.d/2)-Math.max(z0,o.cz-o.d/2)<=.2)continue;
   if(o.y<m.y+m.h-.05&&o.y+o.h>m.y+.05)return false;}
  return true;}
 function fill(seed,tier,F,S){const O=XO.get(S.order),L=O?O.lean:{},Fm=FAM[S.family],slots={};
  const pk=(name,list)=>pickW(seed,name,allowed(list,tier));
  const san=massOf(F,'sanctum'),nave=massOf(F,'nave');
  /* the crown: the plan's menu, bent by the family and the Order; a dome only on the domed plan */
  const qib=S.site==='qiblai',QNO=SITE_NO[S.site],ok=l=>QNO?l.filter(e=>!QNO[e[0]]):l;
  slots.crown=pk('crown',leaned(ok(CROWN[F.kind].map(e=>[e[0],e[1]*(Fm.crown[e[0]]==null?1:Fm.crown[e[0]])])),L.crown));
  /* the flankers, a pair; the nave's roof edge after them (corner chhatris not under roof-corner flankers) */
  /* a fortress's corner towers are square in Qiblai (the crisp cube): the Violet Storm's bastions */
  const fl=qib&&O&&O.key==='violet'?'bastion':pk('flank',leaned(ok(Fm.flank),L.flank));if(fl!=='none'){slots['flank.L']=fl;slots['flank.R']=fl;}
  let nc=Fm.navecrown;if(O&&O.key==='violet')nc=nc.concat([['crenel',30]]);
  if(fl!=='none'&&PARTS[fl].roof)nc=nc.filter(e=>!PARTS[e[0]].corners);nc=ok(nc);
  slots['crown.nave']=pk('navecrown',nc);
  /* the front */
  let fr=Fm.front;if(O&&O.key==='saffron')fr=[['pargate',1]];else if(O&&O.key==='green')fr=leaned(fr.concat([['arcade',1]]),[['arcade']]);
  slots.front=pk('front',ok(fr));
  slots['approach.stair']=F.kind==='stacked'?'flight':'steps';
  /* the bands: the sanctum's always (it is the upper, red block), the nave's and the lower tier's by the dial */
  const band=pk('band',Fm.band);slots['sanctum.band']=band;if(S.lavish>.4)slots['nave.band']=band;if(F.kind==='stacked'&&S.lavish>.55)slots['lower.band']=band;
  /* the windows: one family a temple. The nave's side walls by bay, the sanctum's high in its side walls, a side room's outer wall */
  const nb=Math.max(1,Math.floor(nave.d/3.2)),bw=nave.d/nb;
  for(const f of['E','W'])for(let b=0;b<nb;b++){const z0=nave.cz-nave.d/2+b*bw;if(bayFree(F,nave,f,z0+.3,z0+bw-.3))slots['nave.'+f+'.0.'+b]=S.win;}
  if(F.kind==='tower'){const nTop=nave.h;let y=0,clear=0;
   /* the shaft's upper rooms: a window on the side the stair is not on, and on the front where the level clears the nave's roof */
   for(let i=0;i<san.levels.length;i++){if(i>0){slots['sanctum.'+(F.side>0?'W':'E')+'.'+i+'.0']=S.family==='indian'?'jharokha':S.win;
     if(y+.9>=nTop+.3){clear++;slots['sanctum.F.'+i+'.0']=S.win;}}y+=san.levels[i];}
   /* picture 11: one window column up the shaft's front, where two levels or more stand clear of the nave's roof */
   if(clear>=2&&S.family!=='persian'&&u(seed,'stack',8)<.6){for(let i=1;i<san.levels.length;i++)delete slots['sanctum.F.'+i+'.0'];slots['sanctum.F.stack']='stackwin';}
  }else for(const f of['E','W'])if(bayFree(F,san,f,san.cz-san.d/2+.5,san.cz+san.d/2-.5))slots['sanctum.'+f+'.0.0']=S.win;
  for(const r of F.rooms)if(r.role==='affairs'||r.role==='devotion'){if(r.mass==='sanctum')continue;slots[r.id+'.O.0.0']=S.win;}
  /* the approach, by the dial and the Order's touches */
  if(S.lavish>.35)slots['approach.wheels']='drums';
  if(S.lavish>.6)slots['approach.shrines']='wayshrines';
  if(u(seed,'pennants',9)<.6)slots['approach.pennants']='pennants';
  if(O){slots['approach.banners']='banners';if(O.key==='blue'||O.key==='white')slots['approach.pool']='pool';if(O.key==='green')slots['approach.garden']='garden';}
  else if(S.family==='persian'&&u(seed,'pool',10)<.5)slots['approach.pool']='pool';
  /* ---- the sanctum's layers (section 5) */
  const domed=!!PARTS[slots.crown].dome,sh=san.levels[0];
  /* the throne: as many steps as the dial asks, at most a quarter of the room's height; then what stands on it, if it clears the
     ceiling by 0.3 m (the Wheel is 5.4 m: a tall sanctum's) */
  const want=tier==='great'?5:Math.round(2+S.lavish*2.4),fit=Math.floor(.25*sh/.4+1e-9),n=Math.max(2,Math.min(want,fit,tier==='great'?5:tier==='temple'?4:3));
  slots['sh.throne']='dais'+n;
  slots['sh.focus']=O?'veneration':pk('focus',[['damsel',5],['wheel',4],['dulcimer',2]].filter(e=>PARTS[e[0]].fh<=sh-n*.4-.3+1e-9));
  slots['sh.back']=pk('back',S.lavish<.4?Fm.back.filter(e=>e[0]!=='aedicule'&&e[0]!=='muqarnas').concat([['hanging',2]]):Fm.back);
  slots['sh.offer']=S.lavish<.4?'altars':S.lavish<.65||tier==='chapel'?'bowls':'full';
  if(S.lavish>=.3)slots['sh.flank']=pk('shflank',leaned([['lamptrees',3],['orderbanners',3],['drumgong',2]],O?[['orderbanners']]:null));
  /* great columns where the room is wide and deep enough to stand them behind the altars (colRoom: the depth before the dais) */
  const free=colRoom(tier,san);if(!domed&&tier==='great')slots['sh.cols']='eight';else if(!domed&&san.w>=7.6&&free>=4.95)slots['sh.cols']='four';
  const lw=!domed&&F.kind!=='tower'&&PARTS[slots.crown].daylight;
  slots['sh.ceil']=domed?'domeceil':lw?'lanternwell':pk('ceil',S.lavish<.35?[['beams',1]]:Fm.ceil);
  const lights=[['lamps',2]];if(sh-PARTS.lampwheel.drop>=3.2)lights.push(['lampwheel',5]);if(sh-PARTS.rings.drop>=3.6)lights.push(['rings',3]);
  if(domed||lw)lights.push(['daylight',3]);if(S.lit)lights.push(['chandelier',12]);
  slots['sh.light']=pk('light',S.lavish<.3?[['lamps',1]]:lights);
  slots['sh.floor']=S.lavish<.35?'runner':S.lavish<.6?'carpet':'cushionring';
  /* ---- the nave */
  if(nave.w>=8.4)slots['nv.cols']='rows';   /* a narrower nave is spanned by its beams: columns there would stand in the seats */
  const show=tier==='great'&&O&&O.show?O.show.part:null;if(show)slots.show=show;
  slots['nv.seats']=show==='cotshall'?'cots':show==='library'?'desks':pk('seats',S.lavish<.3&&tier==='chapel'?[['mats',1]]:Fm.seats);
  if(S.lavish>=.3)slots['nv.walls']=pk('navewall',[['wheels',5],['hangings',3],['muralband',2]]);
  const nl=[['lamps',3]];if(nave.h-PARTS.lampwheel.drop>=3.0)nl.push(['lampwheel',4]);if(nave.h-PARTS.rings.drop>=3.0)nl.push(['rings',2]);
  slots['nv.light']=pk('navelight',nl);
  return slots;}

 /* ---------------------------------------------------------------- what the record says about itself */
 function heights(T){const F=T.frame,P=F.plinth,top=m=>P+m.y+m.h,san=massOf(F,'sanctum'),nave=massOf(F,'nave'),c=PARTS[T.slots.crown];
  const sanctumTop=r2(top(san)),naveTop=r2(top(nave)),crownTip=r2(sanctumTop+(c&&c.rise?c.rise[0]+c.rise[1]*san.w:0));
  let massTop=0;for(const m of F.masses)massTop=Math.max(massTop,top(m));
  const fl=PARTS[T.slots['flank.L']];let flankTop=0;
  if(fl)flankTop=fl.roof?naveTop+fl.roof:naveTop+(fl.f[0]+(fl.f[1]-fl.f[0])*T.style.flankF)*(crownTip-naveTop);
  return{sanctumTop,naveTop,crownTip,flankTop:r2(flankTop),massTop:r2(massTop)};}
 /* where the pair of flankers stands: the front corners of the nave, or of the lower tier under it (a fortress's corner towers);
    a roof flanker sits on the nave's roof corners */
 function flankAt(T){const F=T.frame,p=PARTS[T.slots['flank.L']],nave=massOf(F,'nave'),lo=massOf(F,'lower'),m=lo&&p&&!p.roof?lo:F.court&&p&&!p.roof?massOf(F,'porch'):nave;
  return{x:r2(m.w/2),z:r2(m.cz+m.d/2),on:m.id,roof:!!(p&&p.roof)};}
 /* a room's inner faces: its mass's plan less its walls (y its floor above the plinth, h its own level's height) */
 const WALL_T={chapel:.4,temple:.5,great:.7};
 /* the sanctum's dais: its depth D0 (88wb lays it against the back wall, 0.3 m off it), and the floor left before it */
 const daisD=sdI=>r2(Math.max(1.9,Math.min(sdI*.4,3.2)));
 /* how far off the back wall the dais stands: against it, or free of it in the great tier (the inner kora passes behind) */
 /* behind the dais: the great tier's inner kora, 2.4 m; where an Order's image is seated on the throne (a great sanctum of an
    Order, 88wb), 1.0 m of it goes to the throne's top step (IMAGE_D) and the kora behind is 1.4 m. Nothing before the throne moves */
 const IMAGE_D=1;
 const daisBack=(tier,img)=>tier==='great'?(img?2.4-IMAGE_D:2.4):.3;
 function colRoom(tier,san){const sdI=san.d-2*WALL_T[tier];return r2(sdI-daisBack(tier)-daisD(sdI));}
 function inner(T,id){const m=massOf(T.frame,id),t=WALL_T[T.wealth];return{x0:r2(m.cx-m.w/2+t),x1:r2(m.cx+m.w/2-t),z0:r2(m.cz-m.d/2+t),z1:r2(m.cz+m.d/2-t),y:m.y,h:m.levels[0],t};}
 /* the nave's columns: two rows, clear of the axis */
 function naveCols(T){if(T.slots['nv.cols']!=='rows')return[];const N=inner(T,'nave'),n=Math.max(1,Math.floor(massOf(T.frame,'nave').d/3.4)),cx=r2(Math.max(1.5,(N.x1-N.x0)*.27)),out=[];
  for(let i=0;i<n;i++)for(const s of[-1,1])out.push({x:s*cx,z:r2(N.z0+(N.z1-N.z0)*(i+.5)/n),r:.28});return out;}
 const navecolsN=T=>naveCols(T).length;
 /* the nave's seats, counted: every place a singer can sit, in rows across both sides of the axis (1.4 m of it kept clear) from the
    sanctum's end back, clear of the walls, the columns and the door; the seats' part sets how close they sit. The first seats(T)
    of these are taken: the hall's layout (88wb) draws exactly them */
 function seatSpots(T){const N=inner(T,'nave'),p=PARTS[T.slots['nv.seats']],sp=p?p.pitch:.75,row=p&&p.row!=null?p.row:1.1,cols=naveCols(T),out=[];
  const band=T.style.sideBand==null?1:T.style.sideBand,hw=(p&&p.wid!=null?p.wid:.52)/2+.02,hl=(p&&p.len!=null?p.len:.52)/2+.02;   /* the walk along each wall, where the wheels are turned and a showpiece stands */
  for(let z=N.z0+1.0+(row-1.1)/2;z<=N.z1-1.4-(row-1.1)/2+1e-9;z+=row)for(let x=1.0+(sp>1?.2:0);x<=N.x1-band+1e-9;x+=sp)for(const s of[-1,1]){
   if(cols.some(c=>Math.abs(c.x-s*x)<c.r+hw&&Math.abs(c.z-z)<c.r+hl))continue;out.push({x:r2(s*x),z:r2(z)});}
  return out;}
 const capacity=T=>T.slots['nv.seats']?seatSpots(T).length:0;
 const seats=T=>T.slots['nv.seats']==='cots'&&T.style.showN!=null?Math.min(T.style.showN,capacity(T)):Math.floor(capacity(T)*T.style.seatFill);
 const AFFAIRS={sacristy:{kind:'store',name:'sacristy'},office:{kind:'study',name:'keeper\'s office'},scripture:{kind:'library',name:'scripture room'}};
 function program(T){const O=orderOf(T);return T.frame.rooms.map(r=>{let kind,name;
   if(r.role==='sanctum'){kind='xt_sanctum';name='sanctum';}else if(r.role==='nave'){kind='xt_nave';name='nave';}
   else if(r.role==='porch'){kind='xt_gatehall';name='gate hall';}else if(r.role==='cell'){kind='bedroom';name='keeper\'s cell';}
   else if(r.role==='affairs'){const A=AFFAIRS[T.style.affairs]||AFFAIRS.sacristy;kind=A.kind;name=A.name;}
   else if(O){kind=O.room.kind;name=O.room.name;}else{kind='xt_meditation';name='meditation room';}
   return{id:r.id,name,kind,role:r.role,mass:r.mass,level:r.level,rect:r.rect,y:r.y,h:r.h,area:r2(r.rect.w*r.rect.d),access:r.access};});}
 /* what an Order venerates in this temple: its own, or what its grand chapel carries in its place (XORDER grandVenerate) */
 /* the Order's cult image where a temple seats one: a great sanctum of an Order whose focus is what it venerates */
 const imageOf=T=>{const O=orderOf(T);return O&&O.image&&T.wealth==='great'&&T.slots['sh.focus']==='veneration'?O.image:null;};
 const venerated=T=>{const O=orderOf(T);return O?(T.wealth==='great'&&O.grandVenerate&&O.show&&T.slots.show===O.show.part?O.grandVenerate:O.venerate):null;};   /* the Open Record where the hall is a library; a field house keeps the Record sealed */
 function shrine(T){const O=orderOf(T),V=venerated(T),S=T.slots,nm=k=>S[k]&&PARTS[S[k]]?PARTS[S[k]].name:null,pieces=[];
  const foc=S['sh.focus']==='veneration'&&O?{id:V.id,name:V.name,what:V.what,piece:V.piece}
   :(p=>({id:S['sh.focus']==='veneration'?'damsel':S['sh.focus'],name:p.name,what:null,piece:p.piece}))(PARTS[S['sh.focus']==='veneration'?'damsel':S['sh.focus']]);
  if(foc.piece)pieces.push(foc.piece);
  for(const k of['sh.offer','sh.flank','sh.light','sh.floor','nv.walls','nv.light'])if(S[k]&&PARTS[S[k]]&&PARTS[S[k]].pieces)for(const p of PARTS[S[k]].pieces)if(pieces.indexOf(p)<0)pieces.push(p);
  let flank=nm('sh.flank');if(S['sh.flank']==='orderbanners'){if(O&&O.banner)pieces.push(O.banner);else pieces.push('qiblai_court_spoke_banner');flank=O?'the Order\'s banners in pairs':'spoke banners in pairs';}
  const cols=PARTS[S['sh.cols']];
  return{focus:foc,throne:PARTS[S['sh.throne']]?PARTS[S['sh.throne']].tiers:0,back:nm('sh.back'),offer:nm('sh.offer'),flank,
   cols:cols?cols.n:0,wrap:cols||S['nv.cols']?T.style.wrap:null,ceil:nm('sh.ceil'),light:nm('sh.light'),floor:nm('sh.floor'),
   nave:{cols:navecolsN(T),seats:seats(T),seating:nm('nv.seats'),walls:nm('nv.walls'),light:nm('nv.light')},lavish:T.style.lavish,pieces};}

 function needOf(T){const F=T.frame,p=PARTS[T.slots.front];return{front:r2(F.flight?F.flight.run:F.stepsRun+(p?p.proj:0)),w:F.span,d:F.depth};}
 /* the triangles beyond the parts': the masses (hollow, a level each), the flight, the columns of the nave */
 const extraTris=T=>{let t=0;for(const m of T.frame.masses)t+=520*m.levels.length;if(T.frame.flight)t+=300;return t+navecolsN(T)*120+900;};

 /* ---------------------------------------------------------------- the rules: plain functions on the record */
 const overlapX=(a,b)=>Math.min(a.cx+a.w/2,b.cx+b.w/2)-Math.max(a.cx-a.w/2,b.cx-b.w/2);
 const overlapZ=(a,b)=>Math.min(a.cz+a.d/2,b.cz+b.d/2)-Math.max(a.cz-a.d/2,b.cz-b.d/2);
 const finite=o=>{for(const k in o){const v=o[k];if(typeof v==='number'){if(!isFinite(v))return k;}else if(v&&typeof v==='object'){const b=finite(v);if(b)return k+'.'+b;}}return null;};
 const RULES={
  'every number is a number':T=>{const b=finite({lot:T.lot,frame:T.frame,need:T.need,tris:T.tris,style:T.style});return b?[b]:[];},
  'known part':T=>Object.keys(T.slots).filter(k=>!PARTS[T.slots[k]]).map(k=>k+' '+T.slots[k]),
  'part in its slot':T=>Object.keys(T.slots).filter(k=>{const p=PARTS[T.slots[k]];return p&&p.slot!==slotKind(k);}).map(k=>k+' '+T.slots[k]),
  'tier':T=>Object.keys(T.slots).filter(k=>{const p=PARTS[T.slots[k]];return p&&p.wealth.indexOf(T.wealth)<0;}).map(k=>k+' '+T.slots[k]+' on a '+T.wealth),
  'the rooms':T=>{const bad=[],R=T.frame.rooms,n=role=>R.filter(r=>r.role===role).length,M=TIER[T.wealth];
   if(n('sanctum')!==1)bad.push('sanctums: '+n('sanctum'));if(n('nave')!==1)bad.push('naves: '+n('nave'));
   const s=n('affairs')+n('devotion');if(s!==M.sides)bad.push('side rooms: '+s+', the tier has '+M.sides);
   for(const r of R){if(!massOf(T.frame,r.mass))bad.push(r.id+' in no mass');if(r.rect.w<2.4||r.rect.d<2.4)bad.push(r.id+' under 2.4 m');if(r.h<2.6)bad.push(r.id+' under 2.6 m high');}
   return bad;},
  'the crown stands on the sanctum and is the highest point':T=>{const bad=[],c=PARTS[T.slots.crown],H=heights(T);
   if(!c||c.slot!=='crown')return['no crown'];
   if(H.crownTip<=H.massTop+.5)bad.push('crown tip '+H.crownTip+' not above the masses ('+H.massTop+')');
   if(H.sanctumTop<H.massTop-1e-6)bad.push('a mass ('+H.massTop+') stands above the sanctum ('+H.sanctumTop+')');
   if(H.flankTop>=H.crownTip-.3)bad.push('flankers '+H.flankTop+' reach the crown '+H.crownTip);return bad;},
  'domes':T=>{const c=PARTS[T.slots.crown],bad=[];if(!c||!c.dome){if(T.frame.kind==='domed')bad.push('a domed plan under '+T.slots.crown);return bad;}
   if(T.frame.kind!=='domed')bad.push('a dome on a '+T.frame.kind+' plan');
   if(!domeOK(T.wealth,T.style.site))bad.push('a dome on a '+T.wealth+' in '+T.style.site);
   if(T.frame.masses.some(m=>m.levels.length>1))bad.push('a dome over more than one storey');return bad;},
  'masses stand clear of each other':T=>{const bad=[],Ms=T.frame.masses;for(let i=0;i<Ms.length;i++)for(let j=i+1;j<Ms.length;j++){const a=Ms[i],b=Ms[j];
    if(overlapX(a,b)>.02&&overlapZ(a,b)>.02&&a.y<b.y+b.h-.02&&b.y<a.y+a.h-.02)bad.push(a.id+' in '+b.id);}return bad;},
  'a wall for every door':T=>{const bad=[],F=T.frame,san=massOf(F,'sanctum'),nave=massOf(F,'nave');
   /* the sanctum's door is in the wall it shares with the nave, on the axis */
   if(Math.abs((san.cz+san.d/2)-(nave.cz-nave.d/2))>.03||overlapX(san,nave)<2.4||Math.abs(san.y-nave.y)>.01)bad.push('no wall between nave and sanctum');
   for(const r of F.rooms){if(r.access!=='nave')continue;if(r.id==='sanctum')continue;const m=massOf(F,r.mass);
    const back=Math.abs((m.cz+m.d/2)-(nave.cz-nave.d/2))<.03&&overlapX(m,nave)>=1.2,flank=Math.abs(Math.abs(m.cx-nave.cx)-(m.w+nave.w)/2)<.03&&overlapZ(m,nave)>=1.5;
    if(!back&&!flank)bad.push(r.id+' has no wall on the nave');}
   const st=massOf(F,'stair');if(st&&!(Math.abs((st.cz+st.d/2)-(nave.cz-nave.d/2))<.03&&overlapX(st,nave)>=1.2))bad.push('the stair is not reached from the nave');
   if(F.rooms.some(r=>r.access==='stair')&&!st)bad.push('rooms upstairs and no stair');return bad;},
  'flankers are a pair, clear of the crown':T=>{const a=T.slots['flank.L'],b=T.slots['flank.R'],bad=[];if(!a&&!b)return bad;if(a!==b)return['flankers differ: '+a+', '+b];
   const p=PARTS[a],c=PARTS[T.slots.crown],san=massOf(T.frame,'sanctum');if(!p||!c)return bad;
   const A=flankAt(T),dx=Math.max(0,A.x-(san.w/2+c.over)),dz=Math.max(0,A.z-(san.cz+san.d/2+c.over));
   if(Math.hypot(dx,dz)-p.r<.4)bad.push(a+' within 0.4 m of the crown\'s eave');
   if(p.roof&&PARTS[T.slots['crown.nave']]&&PARTS[T.slots['crown.nave']].corners)bad.push(a+' on corner chhatris');return bad;},
  'windows':T=>{const bad=[],F=T.frame;for(const k in T.slots){const s=parseWin(k);if(!s)continue;const p=PARTS[T.slots[k]];if(!p)continue;
    const m=massOf(F,s.mass)||(F.rooms.find(r=>r.id===s.mass)&&massOf(F,F.rooms.find(r=>r.id===s.mass).mass));
    if(!m){bad.push(k+' on no mass');continue;}if(s.face!=='O'&&s.level>=m.levels.length)bad.push(k+' above the mass');
    if(p.upper&&s.level<1)bad.push(k+' '+T.slots[k]+' at ground level');}
   if(T.slots['sanctum.F.stack']&&F.kind!=='tower')bad.push('a window column on a '+F.kind+' plan');return bad;},
  'the sanctum':T=>{const bad=[],S=T.slots,san=massOf(T.frame,'sanctum'),h=san.levels[0],th=PARTS[S['sh.throne']],li=PARTS[S['sh.light']],co=PARTS[S['sh.cols']],ce=S['sh.ceil'];
   for(const k of['sh.focus','sh.throne','sh.back','sh.offer','sh.ceil','sh.light','sh.floor'])if(!S[k])bad.push('no '+k);
   if(th&&th.tiers>2&&th.tiers*.4>.25*h+1e-6)bad.push('the throne ('+r2(th.tiers*.4)+') over a quarter of the room ('+h+')');
   const fo=PARTS[S['sh.focus']];if(th&&fo&&fo.fh&&fo.fh>h-th.tiers*.4-.3+1e-6)bad.push(S['sh.focus']+' ('+fo.fh+' m) does not clear the ceiling ('+h+')');
   if(li&&li.drop&&h-li.drop<2.4)bad.push('the light hangs to '+r2(h-li.drop));
   if(co&&co.n===4&&(san.w<7.6||colRoom(T.wealth,san)<4.95-1e-6))bad.push(co.n+' columns in a '+san.w+' x '+san.d+' m room');
   const domed=!!(PARTS[S.crown]&&PARTS[S.crown].dome);if((ce==='domeceil')!==domed)bad.push('ceiling '+ce+' under '+S.crown);
   if(ce==='lanternwell'&&!(PARTS[S.crown]&&PARTS[S.crown].daylight&&T.frame.kind!=='tower'))bad.push('a light well under '+S.crown);
   if(S['sh.light']==='daylight'&&!(domed||ce==='lanternwell'))bad.push('daylight alone under a closed ceiling');return bad;},
  'electric light where it is on record':T=>{const bad=[],O=orderOf(T);for(const k of['sh.light','nv.light']){const p=PARTS[T.slots[k]];
    if(p&&p.electric&&!(O&&O.electric&&T.wealth!=='chapel'))bad.push(k+' '+T.slots[k]);}
   if(T.style.lit&&!(O&&O.electric&&T.wealth!=='chapel'))bad.push('lit');return bad;},
  'a showpiece is its Order\'s, in the great tier':T=>{const s=T.slots.show,O=orderOf(T),bad=[];if(!s)return T.wealth==='great'&&O&&O.show?['a grand chapel with no showpiece']:bad;
   if(T.wealth!=='great')bad.push('a showpiece in a '+T.wealth);if(!O||!O.show||(O.show.part!==s&&(O.alsoShow||[]).indexOf(s)<0))bad.push(s+' is not '+(O?O.order+'\'s':'any Order\'s'));
   if(s==='cotshall'&&T.slots['nv.seats']!=='cots')bad.push('a hall of cots seated on '+T.slots['nv.seats']);
   if(s==='library'&&T.slots['nv.seats']!=='desks')bad.push('a library seated on '+T.slots['nv.seats']);return bad;},
  'the Order\'s grammar':T=>{if(T.style.site!=='order')return[];const bad=[],NO=SITE_NO.order;
   for(const k of['crown','crown.nave','front','flank.L','flank.R'])if(NO[T.slots[k]])bad.push(k+' '+T.slots[k]);
   if(T.style.family!=='tibetan'||T.style.skin!=='wash')bad.push(T.style.family+' detail, '+T.style.skin+' skin');return bad;},
  'Qiblai\'s grammar':T=>{if(T.style.site!=='qiblai')return[];const bad=[],QNO=['chhatri','conical','onion','tiledome','pishtaq','minaret','fchhatri','chhatris'];
   for(const k of['crown','crown.nave','front','flank.L','flank.R'])if(QNO.indexOf(T.slots[k])>=0)bad.push(k+' '+T.slots[k]);
   if(T.style.family!=='tibetan'||T.style.skin!=='wash')bad.push(T.style.family+' detail, '+T.style.skin+' skin');return bad;},
  'the nave seats its number':T=>{const n=seats(T),min=T.slots['nv.seats']==='cots'?32:T.slots['nv.seats']==='desks'?24:TIER[T.wealth].minSeats,bad=[];   /* cots: as many of the Order's count as the nave holds, never under 32 */if(!T.slots['nv.seats'])bad.push('no seats');
   if(n<min)bad.push(n+' seats, the tier asks '+min);const nave=massOf(T.frame,'nave'),li=PARTS[T.slots['nv.light']];
   if(li&&li.drop&&nave.h-li.drop<2.4)bad.push('the nave\'s light hangs to '+r2(nave.h-li.drop));return bad;},
  'on its lot':T=>{const bad=[],M=TIER[T.wealth],F=T.frame;for(const m of F.masses){
    if(Math.abs(m.cx)+m.w/2>T.lot.w/2-M.margin+.011)bad.push(m.id+' past the side');if(m.cz-m.d/2<-T.lot.d/2+M.back-.011)bad.push(m.id+' past the back');}
   if(F.front+T.need.front>T.lot.d/2+.011)bad.push('front needs '+T.need.front+', has '+r2(T.lot.d/2-F.front));return bad;},
  'under its cap':T=>T.tris>CAP[T.wealth]?['tris '+T.tris+' over '+CAP[T.wealth]]:[]
 };
 function signature(T){const F=T.frame,S=T.style,ks=Object.keys(T.slots).sort();
  return[T.wealth,F.kind,S.order||'-',S.family,S.skin,S.wrap,F.sidesAt,F.masses.map(m=>m.id+m.levels.length).join('+')].join('/')+'|'+ks.map(k=>k+'='+T.slots[k]).join(',');}

 const E=KMH.create({name:'XTEMPLE',kitId:'xanadu-temple',idPrefix:'xtmp-',defaultWealth:'chapel',parts:PARTS,wealth:TIER,cap:CAP,frameTris:{},
  frameOf,styleOf,fill,needOf,extraTris,rules:RULES,signature,
  /* the mass is the kit's: battered walls, flat roofs, the crown on the sanctum. Never grafted from another kit */
  lockedSlots:['crown','crown.nave','front','flank.*','sh.*','nv.*','show']});
 const temple=o=>{o=o||{};return E.house(Object.assign({},o,{wealth:o.tier||o.wealth}));};
 return Object.assign(E,{temple,TIER,PLANS,DOMES,FAMILY,CROWN,FAM,WALL_T,daisD,daisBack,IMAGE_D,imageOf,colRoom,domeOK,heights,flankAt,program,shrine,venerated,inner,naveCols,seatSpots,capacity,seats,massOf,slotKind,leaned,orderOf});
})();
if(typeof module!=='undefined')module.exports=XTEMPLE;
