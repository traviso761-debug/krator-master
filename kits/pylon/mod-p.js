/* Pylon's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p PYLMOD) is unchanged. Worked example: kits/qiblai/mod-p.js. */
'use strict';
module.exports = {
  id: 'pylon', global: 'PYLMOD', record: 'kits/pylon/extra/88p-pyl-mod-record.js',
  /* tests/test-modular-interiors.js plans PYLMOD on iziz + pylon; extra/88r pylmodBuild sets the fit hook to the planner. The
     capsule tank pod and the hex honeycomb are not hollow: their item is a skip (no bodies), which the planner and kit_rooms pass */
  ix: { sets: ['iziz', 'pylon'] },
  menu: 'kits/pylon/mod-record.json',
  p1: { towns: [] /* no town places pyl_mod_* yet (grep settlements/: none); a town adopts lotPick in its own stage */ },
  states: {
    /* the brise-soleil fins (pill-fin slab, neo-Ancient villa) stand over the upper storeys: they fall with them. The storeys
       themselves are not slots (the facade is F.0.<bay> only), so a ruin takes the roof and the fins and keeps its ground. Pylon
       has no awnings or shutters: worn is the default (nothing to drop or shut) */
    storeyOf: s => (s === 'F.fin' ? 1 : /^F\.\d+\.\d+$/.test(s) ? +s.split('.')[1] : null)
  },
  p5: {},
  materials: {
    file: ['kits/pylon/materials.json', 'kits/iziz-vernacular/materials.json'],
    /* PYLMOD's style names no palette (style.profile, wallTone): one palette. The drawer (src/69p kdef, extra/88q-88r) draws the
       white render, niches and fins in vPlaster/pyHalf (plaster), board-formed ferrocrete and the flat roofs in pyConc
       (concrete.board), the rigging, bezels, grids and hatches in vIron/vPipe (MAT.iron: no map, no family in either json).
       metal is the gap: the library holds metal.steel.brushed / metal.iron, so it is a missing family, owed as a note (no prompt) */
    palettes: { default: { wall: 'plaster', roof: 'pyConc' } },
    /* the gaps the library answers, no prompt owed: the gunmetal rigging and hatches (MAT.iron): a pyIron family on metal.steel.brushed (or metal.iron) (a family to add and bind; the notes in core/modhouse README) */
    wire: { 'pylon:default.metal': 'metal.steel.brushed' },
    infer: (id, P) => {
      if (P.slot === 'roof') return id === 'roofHexLatticeCap' ? ['roof', 'metal'] : ['roof'];
      if (P.slot === 'profile') return [];          /* a profile family: no geometry (tris 0) */
      if (P.slot === 'rig') return id === 'rigNone' ? [] : ['metal'];
      if (P.slot === 'door') return id === 'doorHatch' ? ['metal'] : ['wall', 'metal'];
      if (P.slot === 'window') return ['wall', 'metal'];
      if (P.slot === 'fin') return id === 'finNone' ? [] : ['wall'];
      return null;
    }
  },
  /* the facade slots F.0.<bay>; the door is not a projection over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P4: 'extra/88r pylmodDraw draws each of the ten frames by hand (the tank pod, honeycomb cells, vaults, terraces, slab) and never places the F.0.<bay> slots by the record\'s bays: a layout from bays would not be what the page draws (impostors still run)',
    P11: 'flat parapets and vaults, but no deck the drawer leaves free: roofs carry the rigging (capsule tanks, pipe bridges), the hex-lattice caps and pods, and the stepped terrace\'s setback is the upper unit\'s own; nothing hosts a house'
  }
};
