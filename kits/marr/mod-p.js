/* Porta Marr's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p MARMOD) is unchanged. Worked example: kits/qiblai/mod-p.js. */
'use strict';
const SHUT = { winReja: 1, winFanArch: 1 };
module.exports = {
  id: 'marr', global: 'MARMOD', record: 'kits/marr/extra/88p-mar-mod-record.js',
  /* tests/test-modular-interiors.js plans MARMOD on iziz + marr; extra/88r marmodBuild sets the fit hook to the planner */
  ix: { sets: ['iziz', 'marr'] },
  menu: 'kits/marr/mod-record.json',
  p1: { towns: [] /* no town places mar_mod_* yet (grep settlements/: none); a town adopts lotPick in its own stage */ },
  states: {
    /* the gallery (iron lacework, balconies, mirador, stoop porch) hangs on the upper storeys and the front: it falls with them */
    storeyOf: s => { if (s === 'gallery') return 1; const m = /^F\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : null; },
    /* worn: the reja cages and fanlights are closed behind the louvered colonial shutter (winShutter) */
    worn: { shut: p => (SHUT[p] ? 'winShutter' : null) }
  },
  p5: {},
  materials: {
    file: ['kits/marr/materials.json', 'kits/iziz-vernacular/materials.json'],
    /* the palette is the record's style.wash (ochre, coral, lime, saffron): washes are tints, the families the same. The drawer
       (src/69m kdef, extra/88r) draws plaster bodies and zocalo bands (vPlaster: plaster), cantera quoins, portals, corbels and
       urns (maCantera), clay barrel tile (maTile), azulejo dados and fountains (maAzulejo), timber shutters, galleries and doors
       (vWood: wood). metal is the wrought and cast iron of the rejas, balconies and NOLA galleries: MAT.iron (src/69b) has no map
       and neither materials.json binds an iron family; the library holds metal.iron, so the gap is a missing family, owed as a
       note (no prompt) */
    palettes: (() => { const p = { wall: 'plaster', stone: 'maCantera', roof: 'maTile', trim: 'maAzulejo', timber: 'wood' }; return { ochre: p, coral: p, lime: p, saffron: p }; })(),
    /* the gaps the library answers, no prompt owed: the rejas and cast-iron galleries (MAT.iron, a flat colour): an iron family on metal.iron (metal.iron.pitted on the sea front) (a family to add and bind; the notes in core/modhouse README) */
    wire: { 'marr:ochre.metal': 'metal.iron', 'marr:coral.metal': 'metal.iron', 'marr:lime.metal': 'metal.iron', 'marr:saffron.metal': 'metal.iron' },
    infer: (id, P) => {
      if (P.slot === 'zocalo') return { zocaloNone: ['stone'], zocaloOxblood: ['wall'], zocaloOchre: ['wall'], zocaloBasalt: ['stone'], zocaloAzulejo: ['trim'] }[id];
      if (P.slot === 'quoins') return id === 'quoinNone' ? [] : ['stone'];
      if (P.slot === 'roof') return id === 'roofEspadana' ? ['roof', 'wall', 'stone'] : id === 'roofParapetTile' ? ['roof', 'stone'] : id === 'roofSteppedGable' ? ['roof', 'stone'] : ['roof'];
      if (P.slot === 'gallery') return { galNone: [], galTimberYard: ['timber'], galStoopPorch: ['timber', 'stone'], galBalconies: ['stone', 'metal'], galMirador: ['timber', 'stone'] }[id] || ['metal'];
      if (P.slot === 'patio') return { patioNone: [], patioWorking: ['stone', 'timber'], patioVegetable: ['timber', 'stone'], patioPleasure: ['trim', 'stone'] }[id];
      if (P.slot === 'door') return id === 'doorWood' || id === 'doorTwinStoop' ? ['timber'] : ['timber', 'stone'];
      if (P.slot === 'window') return { winShutter: ['timber'], winReja: ['metal', 'timber'], winFanArch: ['stone', 'timber'] }[id];
      return null;
    }
  },
  /* the facade slots F.<storey>.<bay>; the street door's portal is not a projection over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P4: 'extra/88r marmodDraw draws each of the nine frames by hand (fixed window offsets per kind, e.g. the NOLA mansion\'s bays at x = +-3.1, +-6.0) and never reads the F.<storey>.<bay> slots\' positions: a layout from bays would not be what the page draws (impostors still run)',
    P11: 'street-facing colonial houses under clay-tile hips, parapets and espadanas; their courtyards are patios on the ground, not decks: nothing hosts a house'
  }
};
