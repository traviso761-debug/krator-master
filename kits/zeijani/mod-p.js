/* Zeijani's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p ZJMOD) is unchanged. A socketed-monument kit: its slots are
   whole-house parts (style_mode, rock, F.roof, wall, door, lintel, yard), drawn by extra/88r zjModDraw per frame, not
   F.<storey>.<bay> cells. Its interiors are kits/interiors 'zeijani' items: explicit rooms (bodies: []) for the wooden huts,
   domes and carved rock houses (the carved ones with KCAVERN void plans), bodies for the two-storey jali_sanctuary_manor.
   The ZJCATA catacombs (extra/88s-zj-catacomb-record.js) are a second record: not adopted here. */
'use strict';
const KMH = () => globalThis.KMODHOUSE || require('../../core/modhouse/10-core-modhouse.js');
/* P5: a one-level body's programme given as a flat list of room names (the one storey's rooms), which kits/interiors plans as
   such (the planned oval_plank_thatch hut's 'house' body: ['living', 'bedroom'] on one level; tests/test-modular-interiors.js
   plans 2000 houses clean); KMODHOUSE.ix.check reads a programme as a list of storeys ('2 storeys of programme for 1 levels',
   a name's letters as rooms). Such a finding is the kit's convention only when the body, its programme read as one storey,
   checks clean. */
const flat = B => Array.isArray(B.program) && B.program.length > 0 && B.program.every(x => typeof x === 'string');
function flatOnly(msg, H) {
  const it = H.interior, B = it && (it.bodies || []).find(b => msg.indexOf(b.id + ': ') === 0);
  if (!B || !flat(B) || (B.levels || []).length !== 1) return false;
  return !KMH().ix.check(Object.assign({}, it, { bodies: [Object.assign({}, B, { program: [B.program] })] })).length;
}
module.exports = {
  id: 'zeijani', global: 'ZJMOD', record: 'kits/zeijani/extra/88p-zj-mod-record.js',
  ix: { sets: ['zeijani'] },
  menu: 'kits/zeijani/mod-record.json',
  p1: {
    /* no town places zj_mod_* yet (settlements/ has none of the def keys; only godot/data/kits/kits-manifest.json packs them;
       PRESET_POLICIES.dhelv_outpost_trade names the kit in a buildingMix no town calls yet) */
    towns: []
  },
  states: {
    /* no slot names a storey: the roof (thatch cone, corbel dome, merlon or lantern terrace, the carved brow) falls with any
       ruin, and the storeys above the ground with it */
    roofy: s => s === 'F.roof',
    /* the build order: the construction mode and rock are the footing, the wall the frame, the door, lintel and yard the
       infill, the roof last */
    phaseOf: (s, p) => s === 'F.roof' ? 'roof' : s === 'wall' ? 'frame' : (s === 'style_mode' || s === 'rock') ? 'footing' : 'infill'
  },
  p5: { known: flatOnly },
  materials: {
    file: 'kits/zeijani/materials.json',
    /* one palette (ZJMOD's style names rock and finish, which pick parts). Traced from extra/88r zjModDraw and extra/88q
       (zjModRockCols, zjModDomeRoom, zjModLanternDome, zjModCarvedFacade, zjModYardProps): walls in the kit's tuff, ashlar,
       basalt, plank and plaster; thatch roofs; carved spirit lintels; hide curtains; copper burners and finials, which
       src/27-mat.js draws in the library's hammered bronze (ZJ_LIB.copper = 'f_bronze') */
    palettes: { default: { wall: 'tuff', stone: 'ashlar', timber: 'wood', trim: 'carved', roof: 'thatch', cloth: 'hide', metal: 'f_bronze', ground: 'paving' } },
    infer: (id, P) => ({
      wall: ['wall', 'stone', 'timber'],         /* tuff / basalt ashlar, hewn and polished faces, plank and wattle */
      'F.roof': ['roof', 'stone', 'metal'],      /* thatch cones and ovals, corbel domes, merlon terraces, copper lantern caps */
      door: ['timber', 'cloth', 'stone'],        /* plank and ribbed round doors, hide curtains, carved rock portals */
      lintel: ['trim', 'stone'],                 /* carved spirit lintels, stepped white lintels, relief and glazed friezes */
      yard: ['stone', 'ground'],                 /* ollas, benches and glow basins on the paved yard */
      /* the building's medium (zjModRockCols: the rock courses and columns): the kipuka logs, or tuff and basalt */
      rock: id === 'kipuka_timber' ? ['timber'] : ['stone', 'wall']
      /* style_mode is abstract (tris 0): no material */
    })[P.slot]
  },
  skip: {
    P4: 'ZJMOD\'s slots are whole-house parts: zjModDraw draws each frame kind by hand (drums, ovals, domes, the carved facade) from the frame\'s own geometry, so no slot has one frame to give (impostors still run)',
    P10: 'no facade grammar: ZJMOD has no <face>.<storey>.<bay> slots (the carved facades are rock faces drawn by zjModCarvedFacade)',
    P11: 'the terrace houses\' roof terraces (ziggurat_merlon_terrace, jali_lantern_terrace) carry the house\'s own lantern dome and parapet, not a deck for another house (stacking is for the pueblo and shell kits)'
  }
};
