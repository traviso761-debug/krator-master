// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Hullfall kit (core/tags culture `hullfall`): W9 of lore/PLAN-DASRI-SPLIT.md section 4a, the Dasri scrap village in the crater a
// piece of the Station (the Tooth) dug about three centuries ago. Bowl Dasri smith families own the cutting rights, Free Dasri
// haulers run the plate, an Izani house buys; the hull's plates lean off the crater wall and the village works in their shade. The
// engine is core/engine, read in place; kits/tin-skulls' toolkit (40-ts-kit.js: vaults, gables, leaves, covers, plate scales) is
// read in place too. The pieces are HLFIX (30), drawn by 45-hlf-pieces.js and 88v-hlf-wall.js with 40-hlf-kit.js.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it); it carries the keys the Tin-Skulls toolkit asks for
//   HLK          the kit's registry (45 fills it): what each drawn piece reports, for verify.py
const KIT={id:'hullfall',title:'Hullfall Kit',pack:'hullfall',culture:'hullfall',faction:'Hullfall',band:'the Station crater between Saltcross and Riceford',
 frag:'kits/hullfall',ground:0xa89474,groundProc:0x9e8a6c,fog:0xd6c8ac,furnDetail:.6};
const SV_LIB={hull:'hull',hullEtched:'hullEtched',alloy:'alloy',plate:'plate',pole:'pole',wood:'wood',hide:'hide',buck:'buck',canvas:'canvas',rock:'rock',
 stone:'stone',mud:'mud',reed:'reed',earth:'earth',iron:'iron',ash:'ash',goat:'goat',wool:'wool',brick:'brick',white:'white',slag:'slag',charcoal:'charcoal'};
const SV_TILE0={hull:3,hullEtched:2,alloy:1.2,plate:.8,pole:1.2,wood:1.2,hide:1.4,buck:1.2,canvas:1.4,rock:4,stone:1.6,mud:1.8,reed:1,earth:2.4,iron:.6,
 ash:1.6,goat:1.2,wool:1,brick:1.6,white:2,slag:2,charcoal:.8};
const SV_CLOTH={canvas:1,hide:1,buck:1,goat:1,wool:1};
const SV_CUT={hull:1,hullEtched:1,alloy:1,plate:1,pole:1,wood:1,hide:1,buck:1,canvas:1,rock:1,stone:1,mud:1,reed:1,earth:1,iron:1,ash:1,goat:1,wool:1,
 brick:1,white:1,slag:1,charcoal:1,plain:1,brass:1,bone:1,glass:1,sand:1,wax:1,matS:1,rope:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* the Tooth: the white hull composite (bright where it is cut, etched where three centuries of sand reached it), the frames' alloy */
 hull:[0xece2cc,0xe4dac4,0xf0e6d2],hullEtched:[0xc8c0b0,0xbeb6a4],alloy:[0xb8bcc0,0xaeb2b6,0xc4c8cc],strip:[0x8ad8e0],cyan:[0x7ad0d8],
 plate:[0xeee4d0,0xe4dac6],plateWax:[0xd8cca0],wax:[0xd8cca0],liner:[0x4a4e52,0x54585c],
 /* the crater: breccia, the slag, the burnt ground; the desert's sand drifted in */
 rock:[0xa48c70,0x9a846a,0xae9678],sand:[0xc8b08a,0xbea684],slag:[0x3a3430,0x463e38,0x2e2a26],earth:[0xa88a64,0x9e805c],stone:[0x9a8a70,0x908068],
 /* the houses: Bowl mudbrick, the Izani whitewash, the haulers' hide and buckskin; poles and mesquite */
 brick:[0xa88462,0x9e7c5a,0xb28c6a],white:[0xe8e0d0,0xe0d8c8],mud:[0xa88a64,0x9e8460],reed:[0xb8a46c,0xae9a64],
 hide:[0x9a7a56,0x8e7050,0xa4845e],buck:[0xc4a47a,0xbc9c72],canvas:[0xd2c6a8,0xc8bc9e],goat:[0x2a2622,0x322c26],wool:[0x8a3a2a,0x3a4a5a,0xc8b890],
 pole:[0x8a7a66,0x7e6e5c],wood:[0x6a4a32,0x5e422c,0x744f36],
 /* the forge: iron, charcoal, ash, the ember and the flame; the paint of the cutters' marks */
 iron:[0x3a3836,0x44403c],charcoal:[0x1e1c1a,0x262320],ash:[0x5a5650,0x4e4a44],ember:[0xff7a2a],flame:[0xffb04a],water:[0x5a7a80],
 red:[0x9a2e1c],black:[0x1c1814],ochre:[0xa8741e],offering:[0xc8a040,0x7a8a6a,0x9a2e1c]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: HLK (45 fills it per drawn piece) */
const HLK={version:1,drawn:[]};
