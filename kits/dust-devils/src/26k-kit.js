// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Dust-Devils kit (core/tags culture `dustdevil`): BF-12 of core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md, the Free Dasri raiders
// (Dast' Difał) between Verge and Eidolon; boss Old Woman Crow, war leader Laughs-at-Walls (kits/dust-devils/PLAN.md). Their camp
// leans Apache: wickiups of bear grass over bent oak, ramadas, the rock pools, the agave pit, the horse remuda; the boss keeps the
// black goat-hair tent the Free Dasri share with the Bowl. The engine is core/engine, read in place; the pieces are DDVFIX (30),
// drawn by 45-ddv-pieces.js with the toolkit in 40-ddv-kit.js.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it)
//   DDK          the kit's registry (45 fills it): what each drawn piece reports, for verify.py
const KIT={id:'dust-devils',title:'Dust-Devils Kit',pack:'dust-devils',culture:'dustdevil',faction:'Dust-Devils',band:'the desert between Verge and Eidolon',
 frag:'kits/dust-devils',ground:0xb89a70,groundProc:0xae9068,fog:0xd8c8a8,furnDetail:.6};
/* the families a pack fills (materials.json): bear grass and dry grass, juniper poles, mesquite, buckskin, sewn hide panels, the
   hide canopy, goat-hair tent cloth, canvas, wool, horn, hearth ash, the granite of the tors, the painted rock, mud, reed */
const SV_LIB={grass:'grass',brush:'brush',pole:'pole',wood:'wood',oak:'oak',buck:'buck',hide:'hide',canopy:'canopy',goat:'goat',canvas:'canvas',wool:'wool',
 horn:'horn',ash:'ash',rock:'rock',stone:'stone',paint:'paint',mud:'mud',reed:'reed',earth:'earth',iron:'iron'};
const SV_TILE0={grass:1.4,brush:1.4,pole:1.2,wood:1.2,oak:1.2,buck:1.2,hide:1.4,canopy:1.4,goat:1.2,canvas:1.4,wool:1,horn:.4,ash:1.6,rock:3,stone:1.6,paint:2.4,
 mud:1.8,reed:1,earth:2.4,iron:.6};
const SV_CLOTH={goat:1,canvas:1,wool:1,hide:1,canopy:1,buck:1};
const SV_CUT={grass:1,brush:1,pole:1,wood:1,oak:1,buck:1,hide:1,canopy:1,goat:1,canvas:1,wool:1,horn:1,ash:1,rock:1,stone:1,paint:1,mud:1,reed:1,earth:1,iron:1,
 plain:1,brass:1,bone:1,glass:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* grass and brush: bear grass bundles, the dry grama, the brush of the corral and the ramada roofs */
 grass:[0xb8a46c,0xae9a64,0xc2ae76],grassDry:[0xc8b484,0xbeaa7a],brush:[0x6a5a40,0x5e5038,0x76664a],
 /* wood: juniper poles (grey, shredded bark), mesquite (dark red-brown), the bent oak of the frames */
 pole:[0x8a7a66,0x7e6e5c,0x948470],wood:[0x6a4a32,0x5e422c,0x744f36],oak:[0x7a6448,0x705c42],
 /* hide and cloth: buckskin, the sewn hide panels, the black goat hair, canvas taken from the trains, the women's wool */
 buck:[0xc4a47a,0xbc9c72,0xccac82],hide:[0x9a7a56,0x8e7050,0xa4845e],goat:[0x2a2622,0x322c26,0x242018],canvas:[0xd2c6a8,0xc8bc9e],
 wool:[0x8a3a2a,0x6a5a3a,0xc8b890,0x3a4a5a],
 /* stone and earth: the granite of the tors, dry stone, the red painted rock, the caliche ground, mud and reed */
 rock:[0xa89478,0x9e8a70,0xb29e82],stone:[0x9a8a70,0x908068,0xa49478],paint:[0x9a8064],earth:[0xa88a64,0x9e805c],mud:[0xa88a64,0x9e8460],
 reed:[0xb8a46c,0xae9a64],ash:[0x5a5650,0x4e4a44],
 /* the band's sign in red ochre, the white clay, black */
 ochre:[0x9a2e1c,0xa8341e],white:[0xe6dcc6],black:[0x1c1814],
 /* small things */
 horn:[0xd8ccb0,0xccc0a4],iron:[0x3a3836],water:[0x5a7a80],ember:[0xff7a2a],flame:[0xffb04a],agave:[0x7a8a6a,0x6e7e5e],juniperG:[0x4e5e3e,0x46563a]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: DDK (45 fills it per drawn piece) */
const DDK={version:1,drawn:[]};
