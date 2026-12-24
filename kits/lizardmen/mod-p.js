/* The Lizardmen's (kits/lizardmen, the Guari) adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this,
   tests/test-mod-p.js runs it). Node only: no page loads this file, and the record (extra/88p LMOD) is unchanged. LMOD's axis is
   standing (outer, middle, inner) by caste (1-6); its massings (whorl, carapace, ribhall, vault, tower, terrace, court) are
   frame records the drawer (extra/88r lmodDraw) draws branch by branch; its interiors are explicit rooms (no bodies). */
'use strict';
module.exports = {
  id: 'lizardmen', global: 'LMOD', record: 'kits/lizardmen/extra/88p-lz-mod-record.js',
  /* the rooms plan in kits/interiors' lizardmen set (tests/test-modular-interiors.js: no warnings, nothing unreached) */
  ix: { sets: ['lizardmen'] },
  menu: 'kits/lizardmen/mod-record.json',
  states: {
    /* a storey is the face's: F.0.0 (the door) and nothing else; top.0, shade.0, orn.0, yard.0 are indices, not storeys */
    storeyOf: s => { const m = /^[FB]\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : null; },
    /* the roof and its tops fall in a ruin */
    roofy: s => s === 'roof' || /^top\./.test(s),
    /* the open triangle entrance and the unglazed vents are the openings (a hole: its screen or lattice gone) */
    opening: (p, s) => s === 'F.0.0' || /^[FB]\.vent\./.test(s),
    /* worn: a cane-lattice vent loses its lattice (the open slit), the yard's racks and vats are gone */
    worn: { shut: (p, s) => p === 'caneScreen' ? 'slitVent' : null, drop: ['yard.'] }
  },
  p5: {},
  materials: {
    file: 'kits/lizardmen/materials.json',
    /* LMOD's style has no palette: one. Its walls, roof skins and ribs are style axes (style.wallMat, roofSkin, ribMat), not
       slots: the parts' roles map to the families the drawer (88q LMOD_DRAW, 88r) draws each part kind in, the most common take
       for a role (earth walls, the hide roof skin, cane, bronze, the reed mat, the bones). bone is not in KMODHOUSE.ROLES (the
       ribs, horns, tusks and crowns): see the notes' p9-lizardmen.md. Glass is left out (LMOD has none: ruling #7). */
    palettes: { default: { wall: 'earth', stone: 'brick', timber: 'cane', trim: 'lacq', roof: 'hide', metal: 'bronze', cloth: 'mat', ground: 'earthR', paint: 'leiwenS', bone: 'bones' } },
    infer: (id, P) => ({
      openTriDoor: ['bone'], hoodedTriDoor: ['bone', 'roof'], nestedPortal: ['bone'], valvedDoor: ['bone'],
      slitVent: ['timber'], rhombVent: ['bone'], caneScreen: ['timber', 'cloth'], claustraVent: ['stone'], eyeOculus: ['metal'],
      leiwenPanel: ['metal', 'paint'], glyphBand: ['metal', 'paint'], glassVent: ['trim'],
      ribRoof: ['roof', 'bone'], tuskVault: ['roof', 'bone'], domeShell: ['wall'], slabTerrace: ['stone'], twistCrown: ['stone', 'trim', 'bone', 'roof'],
      topNone: ['bone'], crossedTusks: ['bone'], hornCrown5: ['bone'], hornCrown7: ['bone'], baskPergola: ['bone', 'cloth'],
      baskSlab: ['cloth'], baskTerrace: ['bone'], baskBalcony: ['bone'],
      ribPorch: ['bone', 'roof'], hideSail: ['bone', 'roof'], matScreen: ['timber', 'cloth'],
      ornNone: ['wall'], hornButtress: ['bone'], stelaPair: ['stone', 'paint'], leiwenFrieze: ['trim', 'metal'],
      earthMound: ['ground'], brickPodium: ['stone', 'trim'], basaltPlinth: ['stone', 'metal'],
      yardNone: ['ground'], goadRack: ['bone', 'timber'], dryingRack: ['bone', 'timber'], glazeVat: ['stone']
    })[id]
  },
  skip: {
    P1: 'the menu\'s defs are the six castes (lz-mod-tender .. lz-mod-bulwark), each cycling its standing with v (values[v % 3]): no def is one wealth, so KMODHOUSE.menuKit names none and lotPick cannot name an entry from a lot\'s class (the report: lotPick wants a kit.entry(class, v) over the caste defs). No town places lz-mod-* yet (grep settlements/ and biomes/: none)',
    P4: 'the drawer places the slots massing by massing and leaves some undrawn (a whorl draws no F.0.0 part, vents, top, orn or yard; a vault no F.0.0 part, vents, top, orn or yard; a tower no vents, top, orn or yard; a terrace no yard): layoutCheck wants a frame for every slot with a part, and a frame for an undrawn slot would be invented (the report). Impostors run',
    P5: 'the interiors are explicit rooms with no bodies (88p LMOD interior): KMODHOUSE.ix.check reads bodies; tests/test-modular-interiors.js plans them clean (no warnings, nothing unreached)',
    P10: 'not a facade grammar: F.0.0 is the one street entrance (one storey, one bay); the vents, roof and dress are whole-house slots',
    P11: 'no host deck: the terrace massing\'s roof deck (frame.upper beside the slab) carries the basking pergola and a caste stair, not a house; the kit hosts no house on its roofs (stacking is for the pueblo and shell kits)'
  }
};
