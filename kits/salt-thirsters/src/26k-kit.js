// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Salt-Thirsters kit (BF-05, the Dust-Cloaks; boss Dry-Tongue; core/tags culture `saltthirster`): ruined caravaneers and
// Solta salt-pan debtors who hold a fallen Ancient triple-barrel culvert in the scarp above the salt lake's south shore and rob
// the Yuni-Mantis road and the salt trains for water, grain and salt (PLAN.md). They build nothing of a people's own: sack, silt
// mud, culvert slabs, rubble, salt-mud blocks, caravan canvas and wrecked carts. The engine is core/engine, read in place; the
// shacks are records on core/modhouse (88p, STHMOD) drawn by 88r; the HQ's fixed pieces are records (88q, STHFIX) drawn by 88s.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json; none packed yet: the kit draws on vertex colours, KNOWN_ISSUES.md)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it)
//   STHK         the kit's registry (88r and 88s fill it): what each drawn piece reports, for verify.py
const KIT={id:'salt-thirsters',title:'Salt-Thirsters Kit',pack:'salt-thirsters',culture:'saltthirster',faction:'Salt-Thirsters',band:'the salt lake\'s south scarp',
 frag:'kits/salt-thirsters',ground:0x9a8466,groundProc:0x917b5c,fog:0xd8ccb4,furnDetail:.6};
/* the families a pack will fill (PLAN.md section 8): silt mud and its plaster, grain and salt sacking, the culvert's Ancient
   concrete, rubble, kershef (salt-mud block), caravan canvas (plain, striped, goat-hair), cart planks and poles, palm fronds,
   camel hide, clay jars, rope, the trash-rack's iron, corrugated scrap, the salt crust */
const SV_LIB={mud:'mud',sack:'sack',slab:'slab',rubble:'rubble',kershef:'kershef',canvas:'canvas',stripe:'stripe',goathair:'goathair',
 wood:'wood',post:'post',frond:'frond',hide:'hide',clay:'clay',rope:'rope',iron:'iron',sheet:'sheet',earth:'earth',salt:'salt'};
const SV_TILE0={mud:1.8,sack:.9,slab:2.4,rubble:2.0,kershef:1.4,canvas:1.6,stripe:1.6,goathair:1.4,wood:1.4,post:1.2,frond:1.4,hide:1,
 clay:.8,rope:.3,iron:.6,sheet:1.2,earth:2.4,salt:2};
const SV_CLOTH={canvas:1,stripe:1,goathair:1,hide:1,sack:1};
const SV_CUT={mud:1,sack:1,slab:1,rubble:1,kershef:1,canvas:1,stripe:1,goathair:1,wood:1,post:1,frond:1,hide:1,clay:1,rope:1,iron:1,
 sheet:1,earth:1,salt:1,plain:1,brass:1,bone:1,glass:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* mud: the wash's grey-brown silt, its dark wet bank, the scarp's ochre, Solta's salt-white mud */
 silt:[0x9c8a6e,0x948266,0xa49276],siltDark:[0x6e6050,0x74665a,0x685a4a],ochreMud:[0xb08a5a,0xa88252],saltMud:[0xcfc6b2,0xc6bca6,0xd6ceba],
 /* the culvert: Ancient concrete, weathered grey with rust bleeding from its rebar; rubble */
 slab:[0x9a968c,0x8e8a80,0xa4a094],slabDark:[0x6a675f,0x726e66],rust:[0x8a4a2a,0x7e4426],rubble:[0x8a7c66,0x7e705a,0x968870],
 /* salt: kershef block, the crust, the sacks (the Train's sacks carry its blue seal) */
 kershef:[0xc2b8a2,0xb8ae98,0xcac0aa],salt:[0xe8e2d4,0xf0eadc],sack:[0xb8a47e,0xae9a74,0xc2ae88],sackSalt:[0xd8ceb6,0xcec4ac],
 seal:[0x2e4a7a],
 /* cloth: caravan canvas, the striped Dasri awning, goat-hair; the dust-cloaks' dun */
 canvas:[0xc4b08a,0xbaa680,0xcebb94],stripe:[0xa8553a,0xd2c09a],goathair:[0x3a322a,0x443a30],cloak:[0x9a8462,0x8e7858],
 /* timber: cart planks (grey with sun), poles, fronds */
 plank:[0x8a7a62,0x7e705a,0x948468],post:[0x5a4a38,0x524434],frond:[0x8a7c4e,0x7e7046,0x968856],
 /* hide, clay, rope, iron, scrap, earth */
 hide:[0x8a6440,0x7e5a3a,0x946c46],clay:[0xa8683e,0x9e6038],rope:[0x8a7450,0x7e6a48],iron:[0x3a3632,0x423c36],
 sheet:[0x7a6a58,0x6e6252],earth:[0x7a6a52,0x72624a],bone:[0xd8ceb4],water:[0x4a5a52],
 /* small things */
 ember:[0xff7a2a],flame:[0xffb04a],dates:[0x5a2e1a]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: STHK (88r and 88s fill it per drawn piece) */
const STHK={version:1,drawn:[],fixed:[]};
