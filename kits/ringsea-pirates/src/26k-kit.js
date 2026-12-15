// ================================================================= THE KIT: Ring Sea Pirate Settlements identity, library families & palette
// [G data]: pure data & arithmetic helpers; no three.js, no DOM, no || numeric defaults.
// Freebooter coves, careening anchorages & beach shanty-ports of the Ring Sea (Noah's Regret beach, Boiling Bay wreckers,
// outlaw atoll syndicates):
//   - Local Ring Sea materials: coral-rag limestone, dark vesicular basalt/tide-crust, tarred mangrove/ship piles, bamboo,
//     pandanus diamond mats, black palm-fibre (ijuk) thatch, and rusted corrugated tin / canvas patches;
//   - Nautical salvage & old boats: inverted clinker/carvel boat hulls as roofs (exposed ribs inside), sawn galleon
//     stern-castles & catamaran bridges, raked bowsprit lantern booms, ship's-wheel oculi, propped gunport shutters,
//     bronze sea-dragon lantaka swivel guns, shot-patched tanja/lateen sails, capstans, and Gold-on-Black Hooked-Sun jacks;
//   - Interwoven Marr (colonial limewash arches, NOLA wrought-iron galleries, azulejo tiles), Hykkousoi (grown cream shells,
//     barnacles, bone-ribs, mother-of-pearl nacre, blue-and-gold galleon trim), and Islander (upswept gonjong saddle horns,
//     red-black-white carved ancestor posts, outrigger rails & white island moon discs) motifs.
const KIT={
 id:'ringsea-pirates',
 title:'Ring Sea Pirate Settlements Kit',
 pack:'ringsea-pirates',
 culture:'post-apoc',
 faction:'Ring Sea Pirates',
 band:'the Ring Sea Coves and Noahs Regret',
 frag:'kits/ringsea-pirates',
 ground:0x9c8e6c,
 groundProc:0x8e8060,
 fog:0xc2d0d2,
 furnDetail:.65
};

const PR_DEFAULT_SALVAGE=0.68;
const PR_MOTIFS=['balanced','marr','hykkousoi','islander'];

/* Library pack mapping (materials.json -> dist/ringsea-pirates.tex.ringsea-pirates.js) */
const SV_LIB={
 coral:'coral',stone:'stone',crust:'crust',cantera:'cantera',plaster:'plaster',
 azulejo:'azulejo',zellige:'zellige',marrTile:'marrTile',
 hkShell:'hkShell',hkBarn:'hkBarn',hkBone:'hkBone',hkNacre:'hkNacre',hkAbalone:'hkAbalone',
 hull:'hull',tarred:'tarred',deck:'deck',planks:'planks',wood:'wood',paintFlake:'paintFlake',
 bamboo:'bamboo',patMat:'patMat',carved:'carved',patGableW:'patGableW',medMoon:'medMoon',
 thatch:'thatch',palm:'palm',sail:'sail',tarp:'tarp',rope:'rope',
 corr:'corr',rust:'rust',iron:'iron',bronze:'bronze',verdigris:'verdigris',
 sand:'sand',ground:'ground',
 flag:'sail',bone:'hkBone',plain:'coral',brass:'bronze',timber:'tarred',room:'planks'
};

const SV_TILE0={
 coral:2.2,stone:2.4,crust:2.0,cantera:2.2,plaster:2.4,
 azulejo:1.1,zellige:1.2,marrTile:1.6,
 hkShell:1.8,hkBarn:1.4,hkBone:1.5,hkNacre:1.1,hkAbalone:1.0,
 hull:1.6,tarred:1.6,deck:1.8,planks:1.8,wood:1.6,paintFlake:1.6,
 bamboo:1.4,patMat:1.5,carved:1.2,patGableW:2.0,medMoon:1.0,
 thatch:1.8,palm:1.6,sail:1.6,tarp:1.8,rope:.45,
 corr:1.5,rust:1.4,iron:.9,bronze:.9,verdigris:1.6,
 sand:3.6,ground:4.8,
 flag:1.6,bone:1.5,plain:2.2,brass:.9,timber:1.6,room:1.8
};

const SV_CLOTH={sail:1,tarp:1,patMat:1,flag:1};
const SV_CUT={
 coral:1,stone:1,crust:1,cantera:1,plaster:1,azulejo:1,zellige:1,marrTile:1,
 hkShell:1,hkBarn:1,hkBone:1,hkNacre:1,hkAbalone:1,
 hull:1,tarred:1,deck:1,planks:1,wood:1,paintFlake:1,
 bamboo:1,patMat:1,carved:1,patGableW:1,medMoon:1,
 thatch:1,palm:1,sail:1,tarp:1,rope:1,
 corr:1,rust:1,iron:1,bronze:1,verdigris:1,
 flag:1,bone:1,plain:1,brass:1,glass:1,timber:1
};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);

/* Ring Sea Pirate Settlements palette (sRGB hex) */
const SVPAL={
 /* Nautical hull & salvage timbers */
 tarTimber:[0x2e231c,0x271d17,0x362a22],
 shipTeak:[0x6e472b,0x644026,0x784e30],
 mahogany:[0x7e3625,0x733020,0x8a3d2a],
 driftPlank:[0x8c6d4d,0x826445,0x967655],
 deckPlank:[0x9c7e58,0x927550,0xa68760],
 antifoulRed:[0x7d2a22,0x883028,0x71241c],
 hullTeal:[0x2b6b6b,0x255f5f,0x327676],
 hullBlue:[0x3b7898,0x346c8a,0x4282a4],
 hullPatchPurp:[0x523068,0x492a5d],
 /* Hooked-Sun corsair & Boiling Bay sulfur accents */
 jackBlack:[0x1c1918,0x23201e],
 hookedGold:[0xe2af34,0xd6a42c,0xebb83d],
 crimsonSash:[0x9e2824,0x92231f,0xaa2e29],
 bronzeLantaka:[0xb6863c,0xa87b35,0xc29144],
 verdigris:[0x548573,0x4b7968,0x5e917e],
 iron:[0x343230,0x2c2a28,0x3d3a37],
 rust:[0x7c462e,0x703e28,0x884e34],
 corrTin:[0x8a8780,0x807d76,0x94918a],
 ropeTar:[0x4e3f2e,0x453728],
 ropeHemp:[0xa88a56,0x9c7f4e,0xb29460],
 sailCanvas:[0xdcd2ba,0xd2c8b0,0xe5dcc4],
 tarpBlue:[0x3b5b78,0x34516b],
 tarpOchre:[0xb66c2c,0xa86226],
 sulfurYellow:[0xe8d03a,0xdcc432],
 /* Local Ring Sea coral, volcanic basalt & beach */
 coral:[0xdaccb4,0xe2d4bc,0xd0c2aa],
 coralWeathered:[0xbeb09a,0xb4a690],
 basalt:[0x3c3f40,0x343738,0x45484a],
 tideCrust:[0x2a2d2b,0x232624],
 beachSand:[0xd8c59b,0xcebb91,0xe0cda3],
 boardwalk:[0x7c6246,0x72593f,0x866b4d],
 /* Marr Spanish-Colonial / NOLA overlays */
 marrOchre:[0xd8a84e,0xce9e46,0xe2b256],
 marrCoral:[0xcf7858,0xc46e50,0xd98262],
 marrLime:[0xe8e0cf,0xded6c5],
 marrCantera:[0x8c8275,0x82786c],
 marrIron:[0x22302a,0x1c2823],
 marrTile:[0xb45838,0xa85032,0xc0603e],
 /* Hykkousoi grown shell, barnacle, bone & nacre */
 hykShell:[0xebe3d3,0xe2dac9,0xf2eadb],
 hykCoralPink:[0xd89b8a,0xce9080],
 hykBarnacle:[0xa49f94,0x989388],
 hykBone:[0xe3dac6,0xd9d0bc],
 hykNacre:[0xdbe8e6,0xcfe0de,0xe5f0ee],
 hykCobalt:[0x387c9c,0x31708e],
 /* Islander rumah / Kautoa thatch, bamboo & carved wood */
 thatchBlack:[0x584d41,0x4f453a,0x625649],
 thatchGold:[0xc4ac7c,0xbaa273,0xceb685],
 bamboo:[0xc6ae7c,0xbca473,0xd0b885],
 islandRed:[0x9a2b1f,0x8e261b],
 islandMoon:[0xf0e8d4,0xe6decb],
 /* Lamps, sulfur, Hookfleet paktong & sea glass */
 paktongSilver:[0xd6dad8,0xcaced0,0xe0e4e2],
 catechuRed:[0x6d3428,0x622e23,0x793b2e],
 glassAmber:[0xdca244,0xe6ae50],
 glassSea:[0x3d8c8c,0x479898],
 glassBottle:[0x3c6b4b,0x345f42],
 sulfurGlow:[0xf4df42],
 pearlGlow:[0x82e6dc],
 flame:[0xffaa3c],
 ember:[0xff6c24]
};
function P(k){return jc(pick(SVPAL[k]),.04);}

/* Clamp nautical salvage dial cleanly to [0, 1], defaulting to PR_DEFAULT_SALVAGE (0.68) when null/undefined */
function prClampSalvage(v){
 if(v==null)return PR_DEFAULT_SALVAGE;
 const n=+v;
 if(!isFinite(n))return PR_DEFAULT_SALVAGE;
 return n<0?0:(n>1?1:n);
}

/* Normalize cultural motif focus ('balanced' | 'marr' | 'hykkousoi' | 'islander' | 'hookfleet') */
function prNormMotif(m){
 if(m==='marr'||m==='hykkousoi'||m==='islander'||m==='hookfleet'||m==='balanced')return m;
 return 'balanced';
}
