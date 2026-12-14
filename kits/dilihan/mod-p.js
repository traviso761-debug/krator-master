/* Dilihan's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p DILMOD) and its drawer (extra/88r) are unchanged. */
'use strict';
module.exports = {
  id: 'dilihan', global: 'DILMOD', record: 'kits/dilihan/extra/88p-dil-mod-record.js',
  /* tests/test-modular-interiors.js plans DILMOD's items with the 'iziz' set */
  ix: { sets: ['iziz'] },
  menu: 'kits/dilihan/mod-record.json',
  p1: { towns: [{ town: 'settlements/dilihan', status: 'not migrated', why: 'its lots place the fixed dil_house_* defs (32-dl-layout), no dil_mod_*; a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* the facade grammar's storeys (F/E/W.<storey>.<bay>); cool.0 (the cooling court, yard or roof feature) has no storey */
    storeyOf: s => { const m = /^[FEW]\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : null; },
    roofy: s => s === 'F.roof' || /^top\.\d+$/.test(s),
    /* Dilihan's louvers have no shuttered sibling and it hangs no awning on a slot (the canvas hoods are the window's own) */
    worn: {}
  },
  p5: {},
  materials: {
    /* Dilihan's own families (dlBrick, dlMortar, dlTile) over the shared Iziz Vernacular rows its json carries (wood, cloth,
       verdigris) */
    file: 'kits/dilihan/materials.json',
    /* one palette (DILMOD's style has no palette key; the brick bond is a tint and an item, every bond a dlBrick* family):
       the jali screens, arcades and wings dlBrick, the arch heads, sills and basins dlMortar, the louvers and doors vWood ->
       wood, the hoods, sails and pennants vClothB -> cloth, the tile roofs dlTile, the copper roofs and lantern vHipCu /
       vGableCu -> verdigris. The gilt (dlGilt: the Sun-Orbs and portal finials) is a second metal the one metal role cannot
       name: notes p9-dilihan.md */
    palettes: { default: { wall: 'dlBrick', trim: 'dlMortar', timber: 'wood', cloth: 'cloth', roof: 'dlTile', metal: 'verdigris' } },
    infer: (id, P) => {
      if (P.slot === 'window') return P.cooling === 'jali' ? ['wall', 'trim'] : ['timber', 'trim'].concat(/canvas/.test(id) ? ['cloth'] : []);
      if (P.slot === 'door') return ['timber', 'wall', 'trim'].concat(/bamboo/.test(id) ? ['cloth'] : [], P.gilt ? ['metal'] : []);
      if (P.slot === 'roof') return P.copper ? ['metal', 'timber'] : ['roof', 'timber'];
      if (P.slot === 'cool') return ({ dogtrot: ['timber', 'trim'], jali: ['wall', 'timber', 'cloth'], impluvium: ['trim', 'wall', 'cloth'], malqaf: ['wall', 'trim'] })[P.cooling].concat(P.gilt ? ['metal'] : []);
      if (P.slot === 'top') return P.copper || P.gilt ? ['metal'] : ['cloth', 'timber'];
      return null;
    }
  },
  /* the window parts' proj is their sun-hood (dlnOpenWin hoodOut .66-.70 m) over a window head about 2.1 m above the floor and
     the 0.4 m plinth, the monsoon convention on every bay of a storey: clear of a passer's head (groundProj 0.9) and side by
     side (gap 0); a door's porch or portico stands in front of the house, not over the street */
  facade: { parts: (id, P) => P.slot === 'window', groundProj: .9, gap: 0 },
  skip: {
    P4: 'the drawer places the window slots only on the dogtrot and veranda frames: the courtyard, wind-well, workyard and manor frames draw their own openings (dlnOpenWin, dlnArcade at fixed spots) and the door at the interior\'s door, so a slot frame would name no drawn part',
    P11: 'Dilihan\'s roofs are pitched monsoon tile and copper hips with monitors and malqafs, no deck for a house (stacking is for the pueblo and shell kits)'
  }
};
