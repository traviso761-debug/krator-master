/* Imperial Voth's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this,
   settlements/voth/catalog/tests/test-voth-mod-p.js runs it). Node only: no page loads this file, and the record
   (mod/voth-mod-record.js VMOD) and its drawer (registry/voth-modular.js) are unchanged. Modelled on kits/qiblai/mod-p.js. */
'use strict';
module.exports = {
  id: 'voth', global: 'VMOD', record: 'settlements/voth/catalog/mod/voth-mod-record.js',
  /* VMOD's spec has no interior(H, E): its houses carry no interiors item (the catalog sheet draws them as shells) */
  ix: null,
  menu: 'settlements/voth/catalog/mod/voth-mod-record.json',
  p1: { towns: [{ town: 'none (the catalog sheet only: settlements/voth/catalog index.html, layout.js MODSRC)', status: 'not migrated',
    why: 'no settlement places voth_mod_*: the catalog lays the defs out by variant, and the Godot pack (kit_pack catalog lineage) packs them; a town that adopts lotPick does it in its own stage' }] },
  states: {
    /* VMOD's slots name no storey: the ground carries the door, its hood, its crest and the side window; F.win.<n> is storey
       n's window menu; the facade feature (balcony, oriel, laundry rail, frieze) hangs on the first upper storey; the roof and
       its lived-in roof_life (loft, canopy, cistern) are the roof. substyle and Y.dress stand (the body's identity, the yard) */
    storeyOf: s => { const m = /^F\.win\.(\d+)$/.exec(s); if (m) return +m[1]; if (s === 'F.door' || s === 'F.awn' || s === 'S.win' || s === 'diamond_crest') return 0; return s === 'F.feature' ? 1 : null; },
    roofy: s => s === 'F.roof' || s === 'roof_life',
    /* a worn house has lost its cloth door hood; a barred or sill window of a poor or middle house shows its shutters */
    worn: { drop: ['F.awn'], shut: (p, s, H) => (p === 'barred_win' || p === 'hlaalu_sill_win') && H.wealth !== 'rich' ? 'shuttered_win' : null }
  },
  materials: {
    file: 'settlements/voth/catalog/materials.json',
    /* one palette (VMOD's style has stoneTone / roofTone, no palette key): the families registry/voth-modular.js draws in
       (FS vsStone walls, FB vsBasalt base, FV vsVerd roofs, FW vsWood timber, FC vsCloth canopies and hoods, FZ / FG vsBronze
       crests and gilt, FT vsSteel iron straps). resolvePalette picks the wall (vsStone or vsMud) and the roof (vsVerd, vsWood,
       vsMud, vsBronze) by the style's tones: one family a role cannot say that, so the palette names the commonest (P9's
       model: report) */
    palettes: { default: { wall: 'vsStone', stone: 'vsBasalt', roof: 'vsVerd', timber: 'vsWood', cloth: 'vsCloth', metal: 'vsBronze', trim: 'vsStone' } },
    infer: (id, P) => {
      if (!(P.tris > 0)) return null;
      if (P.slot === 'diamond_crest') return id === 'timber_lintel_mark' ? ['timber'] : ['stone', 'metal'];
      if (P.slot === 'feature') return id === 'laundry_rail' ? ['timber', 'cloth'] : id === 'timber_balcony' ? ['timber', 'metal'] : ['stone'];
      if (P.slot === 'awn') return id === 'timber_bracket_hood' ? ['timber', 'metal'] : ['cloth', 'timber'];
      if (P.slot === 'yard_dress') return id === 'yard_jars_crates' ? ['timber', 'wall'] : id === 'quay_mooring_tie' ? ['timber', 'metal'] : ['stone', 'metal'];
      return ({ substyle: ['wall', 'stone'], roof: ['roof', 'stone'], roof_life: ['timber', 'cloth', 'wall'], door: ['timber', 'metal', 'trim'], window: ['timber', 'trim'] })[P.slot];
    }
  },
  skip: {
    P4: 'VMOD carries no slot geometry: drawHouse places each part at offsets of its own per frame kind (K.win / K.door at hand-set u, y), so a layout would copy the drawer, not read the record',
    P5: 'VMOD\'s houses have no interior (no interior(H, E) in the spec): nothing for KMODHOUSE.ix.check to check',
    P10: 'VMOD has no facade grammar (no <face>.<storey>.<bay> slots): F.win.<storey> is one window menu a storey, placed by the drawer per kind',
    P11: 'Voth roofs are lived in (roof_life: loft, canopy, cistern) but host no house: stacking is for the pueblo and shell kits'
  }
};
