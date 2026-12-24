/* Scrap Voth's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this,
   settlements/voth/catalog/tests/test-voth-scrap-mod-p.js runs it). Node only: no page loads this file, and the record
   (mod/voth-scrap-mod-record.js VSMOD) and its drawer (registry/voth-scrap-modular.js) are unchanged. Modelled on
   kits/qiblai/mod-p.js. */
'use strict';
module.exports = {
  id: 'voth-scrap', global: 'VSMOD', record: 'settlements/voth/catalog/mod/voth-scrap-mod-record.js',
  /* VSMOD's spec has no interior(H, E): its houses carry no interiors item (the catalog sheet draws them as shells) */
  ix: null,
  menu: 'settlements/voth/catalog/mod/voth-scrap-mod-record.json',
  p1: { towns: [{ town: 'none (the catalog sheet only: settlements/voth/catalog index.html, layout.js MODSRC)', status: 'not migrated',
    why: 'no settlement places voth_scrap_mod_*: the catalog lays the defs out by variant, and the Godot pack (kit_pack catalog lineage) packs them; a town that adopts lotPick does it in its own stage' }] },
  states: {
    /* VSMOD's slots name no storey: the ground carries the door, its hood, its crest and the side window; F.win.<n> is storey
       n's window; the facade feature (balcony, hoist beam, panel frieze, propped lean-to) hangs on the first upper storey; the
       roof and its roof_life are the roof. The salvage body (homologous_scrap, panel_zone) and Y.dress stand (the locked body
       and the yard: PLAN-SCRAP.md) */
    storeyOf: s => { const m = /^F\.win\.(\d+)$/.exec(s); if (m) return +m[1]; if (s === 'F.door' || s === 'F.awn' || s === 'S.win' || s === 'diamond_crest') return 0; return s === 'F.feature' ? 1 : null; },
    roofy: s => s === 'F.roof' || s === 'roof_life',
    /* a worn compound has lost its propped door hood; an amber-lit slit has gone dark behind its panel shutters */
    worn: { drop: ['F.awn'], shut: (p, s, H) => p === 'lit_amber_slit' && H.wealth !== 'poor' ? 'shuttered_panel_win' : null }
  },
  materials: {
    file: 'settlements/voth/catalog/materials.json',
    /* one palette (VSMOD's style has no palette key): the families registry/voth-scrap-modular.js draws in (FS vsStone ashlar,
       FB vsBasalt plinths, FM vsMud dwarf walls, FT vsSteel girders and tank plate, FV vsVerd hull plate, FZ / FG vsBronze
       frames and gilt, FW vsWood crates, FC vsCloth canopies, FK vsCont container cells). A salvage body picks its own
       family (tank steel, verdigris hull, container): one family a role cannot say that, so the palette names the commonest
       (P9's model: report) */
    palettes: { default: { wall: 'vsStone', stone: 'vsBasalt', metal: 'vsSteel', trim: 'vsBronze', roof: 'vsVerd', timber: 'vsWood', cloth: 'vsCloth' } },
    infer: (id, P) => {
      if (!(P.tris > 0)) return null;
      if (P.slot === 'homologous_scrap') return id === 'container_ashlar_bays' ? ['metal', 'wall', 'stone'] : id === 'carapace_hull_shell' || id === 'verd_hull_hip' ? ['roof', 'metal'] : ['metal', 'trim'];
      if (P.slot === 'panel_zone') return id === 'upper_panels_over_base' ? ['metal', 'trim', 'stone'] : ['stone', 'wall'];
      if (P.slot === 'feature') return id === 'porphyry_panel_band' ? ['trim', 'cloth'] : ['metal', 'trim'];
      if (P.slot === 'awn') return id === 'verd_plate_visor' ? ['roof', 'trim'] : ['metal', 'trim'];
      if (P.slot === 'yard_dress') return id === 'salvage_crates_jars' ? ['timber', 'wall'] : id === 'forecourt_pylon_lamps' ? ['stone', 'trim'] : ['metal', 'stone', 'wall'];
      return ({ roof: ['roof', 'metal', 'stone'], roof_life: ['cloth', 'metal', 'timber'], diamond_crest: ['trim'], door: ['stone', 'metal', 'trim'], window: ['trim'] })[P.slot];
    }
  },
  skip: {
    P4: 'VSMOD carries no slot geometry: drawScrapHouse places each part at offsets of its own per frame kind, so a layout would copy the drawer, not read the record',
    P5: 'VSMOD\'s houses have no interior (no interior(H, E) in the spec): nothing for KMODHOUSE.ix.check to check',
    P10: 'VSMOD has no facade grammar (no <face>.<storey>.<bay> slots): F.win.<storey> is one window a storey, placed by the drawer per kind',
    P11: 'Scrap Voth roofs carry decks and lofts (roof_life) but host no house: stacking is for the pueblo and shell kits'
  }
};
