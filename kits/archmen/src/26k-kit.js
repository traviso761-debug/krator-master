// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Archmen kit (catalog and core/tags culture `archmen`; the people call themselves Ba-Aatzi, their tongue Ki-Aatzi:
// lore/tongues-of-krator.html, section Archmen). The heirs of Arcoforte's first land-dwellers, in the Arch peninsula's inland
// rainforest, river and lake country. Their houses blend three references into one look (PLAN.md section 3): the Kanak cone
// house on the strand, the red West African compound on the laterite plateaus, the Maya platform house by the rift lakes.
// The engine is core/engine, read in place; the houses are records on core/modhouse (88p, AMMOD) drawn by 88r.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json; none packed yet: the kit draws on vertex colours, KNOWN_ISSUES.md)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it)
//   AMK          the kit's registry (88r fills it): what each drawn house reports, for verify.py
const KIT={id:'archmen',title:'Archmen Kit',pack:'archmen',culture:'archmen',faction:'Archmen',band:'the Arch peninsula',
 frag:'kits/archmen',ground:0x55623e,groundProc:0x4e5a38,fog:0xbcc8b4,furnDetail:.6};
/* the families a pack will fill: sedge, palm and pandanus thatch, woven mats, kauri planks, araucaria posts, paperbark,
   wattle and daub, laterite block and its red mud, lime wash and travertine, serpentinite-and-basalt rubble, greenstone,
   shell, clay, fibre cord, the kraal's thorn brush */
const SV_LIB={thatch:'thatch',palm:'palm',pandan:'pandan',mat:'mat',matS:'mat',wood:'wood',post:'post',bark:'bark',daub:'daub',
 laterite:'laterite',lmud:'lmud',lime:'lime',rubble:'rubble',basalt:'basalt',green:'green',shell:'shell',clay:'clay',rope:'rope',
 earth:'earth',thorn:'thorn',iron:'iron'};
const SV_TILE0={thatch:1.6,palm:1.6,pandan:1.2,mat:1,matS:1,wood:1.4,post:1.2,bark:1.4,daub:1.8,laterite:1.6,lmud:2,lime:1.8,rubble:2.2,
 basalt:2,green:.6,shell:.4,clay:.8,rope:.3,earth:2.4,thorn:1,iron:.6};
const SV_CLOTH={mat:1};
const SV_CUT={thatch:1,palm:1,pandan:1,mat:1,matS:1,wood:1,post:1,bark:1,daub:1,laterite:1,lmud:1,lime:1,rubble:1,basalt:1,green:1,shell:1,
 clay:1,rope:1,earth:1,thorn:1,iron:1,plain:1,brass:1,bone:1,glass:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* thatch: grey sedge, gold fresh sedge, palm, the pale pandanus of the mats */
 sedge:[0x9a8a62,0x8e7f5a,0xa4946a],sedgeF:[0xb8a066,0xc2aa70],palm:[0x8a7a50,0x7e6e48,0x948458],pandan:[0xc8b484,0xbca878,0xd2be8e],
 /* timber: kauri planks, araucaria posts (dark with smoke), paperbark */
 kauri:[0x9a7650,0x8e6c48,0xa47e56],post:[0x4a3a2a,0x523f2c,0x433424],bark:[0xb8a688,0xaa9878,0xc4b292],
 /* earth and stone: red laterite block, its mud (red and ochre), the lake's white and grey daub, travertine and lime,
    green-black serpentinite rubble, basalt */
 laterite:[0x9a4a2c,0x8e4428,0xa45232],lateriteRed:[0xa8553a,0x9e4e34,0xb05c40],lateriteOchre:[0xb27a44,0xa8703e],
 daubWhite:[0xd8d0bc,0xd0c8b2],daubGrey:[0xa49c88,0x9a927e],barkBrown:[0x8a6e50,0x80664a],lime:[0xe6e0cc,0xdcd6c0],
 travertine:[0xd8ccb0,0xcec2a4,0xe0d4b8],rubble:[0x3e4a40,0x46524a,0x36423a],basalt:[0x2e2e2c,0x363432],earth:[0x6a5238,0x624a32],
 /* the paints: the Arch's two-faced pair, black and white, with red earth between */
 black:[0x161412,0x1c1916],white:[0xeee8d8,0xe6e0cc],red:[0x8e2a1c,0x9a3020],ochre:[0xc8902e],
 /* greenstone (nephrite), shell, clay, cord, the thorn kraal, the little metal */
 green:[0x2f6a4a,0x2a5e42,0x367452],shell:[0xeae2d2,0xf0e8d8],clay:[0x9a5a36,0x8e5230],rope:[0x8a7450,0x7e6a48],thorn:[0x5a4a34,0x504230],
 iron:[0x3a3836],paktong:[0xc8c4b8],
 /* small things */
 yam:[0x5a7a36,0x4e6e30],fish:[0x8a8a82],ember:[0xff7a2a],flame:[0xffb04a],hflame:[0xbcd4ff]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: AMK (88r fills it per drawn house) */
const AMK={version:1,drawn:[]};
