// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Tin-Skulls kit (catalog and core/tags culture `tinskull`): BF-07 of core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md, the
// Stalker-mimics, boss "Unit Zero-Nine". Scavengers who rivet Stalker scrap-plates to their heads and smear themselves in
// machine-wax, sure that Hub 01's machines take them for machines. Their HQ is the wreck of a Launch arcology that came down in
// the Catch (the owner, 2026-12-14), half buried by dunes beside a spring its crater opened, far off the caravan trail.
// The engine is core/engine, read in place; the shanties are records on core/modhouse (88p, TSMOD) drawn by 88r; the wreck and
// the band's fixed pieces are TSFIX (88q), drawn by 88s.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json -> tex/: the library sets, tinted by the palette; ?mat=proc draws flat)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it)
//   TSK          the kit's registry (88r and 88s fill it): what each drawn piece reports, for verify.py
const KIT={id:'tin-skulls',title:'Tin-Skulls Kit',pack:'tin-skulls',culture:'tinskull',faction:'Tin-Skulls',band:'the Catch and the SE basin',
 frag:'kits/tin-skulls',ground:0xb8a07a,groundProc:0xae9670,fog:0xd8cbb0,furnDetail:.6};
/* the library families (materials.json): the Ancients' white hull composite and its bright alloy, Stalker plate, machine-wax gloss,
   yardang silt block and loess, tamarisk and poplar poles, hide, felt, reed mat, sand */
const SV_LIB={hull:'hull',alloy:'alloy',plate:'plate',wax:'wax',silt:'silt',loess:'loess',pole:'pole',wood:'wood',hide:'hide',felt:'felt',
 matS:'mat',rope:'rope',sand:'sand',rock:'rock',iron:'iron',glass:'glass',earth:'earth',reed:'reed'};
const SV_TILE0={hull:3,alloy:1.2,plate:.8,wax:.6,silt:1.8,loess:2,pole:1.2,wood:1.2,hide:1.4,felt:1.2,matS:1,rope:.3,sand:4,rock:3,iron:.6,glass:1,earth:2.4,reed:1};
const SV_CLOTH={hide:1,felt:1,matS:1};
const SV_CUT={hull:1,alloy:1,plate:1,wax:1,silt:1,loess:1,pole:1,wood:1,hide:1,felt:1,matS:1,rope:1,sand:1,rock:1,iron:1,glass:1,earth:1,reed:1,plain:1,brass:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* the Ancients: the white hull composite (bright where the sand kept it, etched where the storms reached it), the alloy of
    the stringers and frames, the dark of the inner liner, the cyan strip the Ancients used for a mark */
 hull:[0xe8e6e0,0xdedcd4,0xf0eee8],hullEtched:[0xc8c0b0,0xbeb6a4],alloy:[0xb8bcc0,0xaeb2b6,0xc4c8cc],liner:[0x4a4e52,0x54585c],
 strip:[0x58d8e0],scorch:[0x2c2824,0x36302a],
 /* Stalker plate: whiter and smoother than the hull, curved, the waxed ones glossy */
 plate:[0xf4f2ec,0xeceae2],plateWax:[0xd8cca0,0xccc094],
 /* machine-wax: amber where it is fresh, brown where it has taken the dust */
 wax:[0xc89a48,0xb88a3c],waxOld:[0x8a6a3a,0x7e6234],
 /* earth and stone: yardang silt block (the Catch's old lake beds), the SE basin's loess, the dune sand, the yardang rock */
 silt:[0xc4b08c,0xbaa684,0xcebc98],loess:[0xc2a074,0xb8966a],sand:[0xd8c49c,0xd0bc94],rock:[0xa8906c,0x9e8664],
 /* the little wood: tamarisk and Euphrates poplar poles, planks split from them */
 pole:[0x6a5238,0x5e4a32],wood:[0x8a6c48,0x806442],
 /* hide, felt, reed mat, cord */
 hide:[0x9a7a56,0x8e7050,0xa4845e],felt:[0x7a6a58,0x706050],reed:[0xb8a46c,0xae9a64],rope:[0x8a7450,0x7e6a48],
 /* the serial stencils: black, and the red of the senior units */
 black:[0x161412,0x1c1916],red:[0x9a2a1c],cyan:[0x4ec8d2],
 /* small things */
 iron:[0x3a3836],water:[0x5a7a80],ember:[0xff7a2a],flame:[0xffb04a],reedG:[0x7a8a4a,0x6e7e44],tamarisk:[0x7e8a64,0x74805c]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: TSK (88r and 88s fill it per drawn piece) */
const TSK={version:1,drawn:[],fixed:[]};
