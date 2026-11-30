// ================================================================= HOST — the ground's library layers, told to the pack guard (stations 3 and 7; after 84)
// KGROUND (core/terrain/43-core-ground.js) hands its layer maps to the ground's shader in onBeforeCompile, where BIO.packUnsampled (core/biome
// 20-core-kit.js, Stage 8 B4's guard) cannot see them, so a layer the ground draws reads as packed for nothing. Each layer this page draws
// (84's KG_WANT, when KGROUND is on) is registered in KMAT.imaged, matronscoast's form (biomes/matronscoast/src/84-host-ground.js). Only the
// layers drawn: what 84 packs only to open its library gate (GLAY wants the turf, the sinter and the puna packed) stays unregistered and the
// guard still names it (KNOWN_ISSUES.md: the gate's fix is 84's, on every station's page). The core fix (KGROUND.hook recording its maps) is
// TODO.md's, for the all-builds pass; this fragment is then redundant and harmless.
if(KG_LY&&typeof KMAT!=='undefined'&&KMAT.packed){const N={puna:'ground.puna',verge:'ground.verge',turf:'ground.turf',sinter:'ground.sinter',moss:'ground.moss',ash:'ground.ash',needles:'ground.needles',scoria:'ground.scoria'};
 KG_WANT.forEach(n=>{const e=N[n]?KMAT.packed('ehigh',N[n]):null;if(e&&e.map)(KMAT.imaged||(KMAT.imaged=[])).push(e.map);});}
