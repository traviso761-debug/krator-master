// ================================================================= THE KIT: its identity, its library families, its palette, the registry
// The Warden cliff-town kit (openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md section 3): the Warden Tribe, the Hall of Heroes' eastward
// offshoot, whose towns hang on the South Rim's risers between stacked benches. Their grammar is three-way: Indian rock-cut chaitya
// facades, Mesa Verde cliff rooms and the Hall's round kivas, and their own ochre-roofed eight-sided platforms; waterfall bridges,
// stilt galleries and counterweight hoists join the benches. The engine is core/engine, read in place; the alcove's rooms are
// core/pueblo's (KPUEBLO); the kiva is the Hall's round_kiva shape, read in place from kits/kimr/src/45-km-kiva.js.
//   KIT          ids, names, the ground and fog colours
//   SV_LIB       MAT key -> pack family (materials.json; the three Warden sets: PROMPTS-archived.md section 93)
//   SVPAL, P(k)  the palette (sRGB hex; P picks one and jitters it)
//   WD           the kit's registry: the records (44-wd-plan.js) and each piece's builder
/* the culture is tagged kimr with style warden: core/tags has no warden culture yet, and adding one rebuilds every page that carries
   core/tags (KNOWN_ISSUES.md; TODO.md, the all-builds ride-along) */
const KIT={id:'warden-cliff',title:'Warden Cliff Kit',pack:'warden-cliff',culture:'warden',faction:'Warden Tribe',band:'the South Rim',
 frag:'kits/warden-cliff',ground:0x8a7a5a,groundProc:0x7c6c50,fog:0xd2ccc0,furnDetail:.6};
/* the families (materials.json): the cliff's bedded sandstone, carved sandstone, ochre plaster, the two roofs (glazed tile for the
   civic platforms, ochre-slipped cedar shingles for the everyday ones), the red-stained cedar, planks, poles, rope, basalt paving,
   verdigris; horn and sinew (the Hall's ladder, kmRails) draw on vertex colours */
const SV_LIB={cliff:'cliff',sand:'sand',plaster:'plaster',tileG:'tileG',shingle:'shingle',lacq:'lacq',plank:'plank',pole:'pole',
 rope:'rope',floor:'floor',verd:'verd',horn:'horn',sinew:'sinew'};
const SV_TILE0={cliff:5,sand:2,plaster:2,tileG:1.6,shingle:1.4,lacq:1.2,plank:1.6,pole:1.2,rope:.4,floor:1.6,verd:.8,horn:.7,sinew:.3};
const SV_CLOTH={};
const SV_CUT={cliff:1,sand:1,plaster:1,tileG:1,shingle:1,lacq:1,plank:1,pole:1,rope:1,floor:1,verd:1,horn:1,sinew:1,plain:1};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);
/* ---------------------------------------------------------------- the palette (sRGB hex) */
const SVPAL={
 /* the South Rim's bedded sandstone (warm ochre-red, a darker band every few beds), the pale carved sandstone of the facades and
    balustrades, the yellow-ochre earth plaster and slip */
 cliff:[0xb27c54,0xac764e,0xb68056,0xa8744c],cliffD:[0x9c6a48,0x966444],sand:[0xdab690,0xd2ac84,0xdebe96],
 balus:[0xe8dcc2,0xe2d4b8],plaster:[0xca943e,0xc28c3a,0xd29c48],
 /* the two roofs: saffron-ochre glazed tiles, ochre-slipped cedar shingles; the red-terracotta stained cedar (iron-oxide earth and
    cave-madder in resin oil); the verdigris ridges and caps */
 tileG:[0xe2a232,0xda9a2c,0xeaac3a],shingle:[0xc69848,0xbc8e40,0xcea050],lacq:[0xa8442c,0x9e3e28,0xb04a30],
 verd:[0x4ca28a,0x54aa92],
 /* timber, planks, wallhemp rope and willow basketry, basalt paving */
 pole:[0x8e6a48,0x84603e,0x967250],plank:[0x8c6c4c,0x806244],rope:[0xb29c72,0xaa946a],wicker:[0xa48654,0x9a7c4c],
 floor:[0x7a746c,0x726c64],
 /* the Hall's ladder (kmRails): pole, horn caps, sinew lashings */
 horn:[0x4a3524],hornTip:[0xc7b48c,0xbca880],sinew:[0x9a8466],
 /* openings, the cave's dark, embers, the kiva's hearth */
 dark:[0x16120e],cave:[0x221a14],ember:[0xff7a2a],stoneW:[0x6a5a4a]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
/* ---------------------------------------------------------------- the registry: WD (44-wd-plan.js and 46-52 fill it) */
const WD={version:1};
