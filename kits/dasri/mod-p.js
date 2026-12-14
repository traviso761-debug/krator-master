/* Dasri's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p DSMOD) is unchanged. A socketed-monument kit: its slots are
   whole-house parts (register, wall_tradition, F.roof, portal, window, oriel, frieze, drainage, yard_work), drawn storey by
   storey by extra/88r dsModDraw (dsModTowerStorey, dsModCornerOriel), not F.<storey>.<bay> cells. DSMOD gives no interior
   (its spec's interior is null; the drawer places the towers' rooms and furniture itself): every proposal that reads a planned
   item (P2's rooms, P3's kit_rooms, P5, P11's decks) has nothing to read. */
'use strict';
/* the crown of the tower: the roof (shurfat and horned parapets, the mafraj belvedere, the oasis dome) and the mizab chutes
   that drain it */
const CROWN = /^(F\.roof|drainage)$/;
module.exports = {
  id: 'dasri', global: 'DSMOD', record: 'kits/dasri/extra/88p-ds-mod-record.js',
  /* no interior to plan */
  ix: null,
  menu: 'kits/dasri/mod-record.json',
  p1: {
    /* no town places ds_mod_* yet (settlements/ has none of the def keys; only godot/data/kits/kits-manifest.json packs them;
       PRESET_POLICIES.catch_caravan_crossing names the kit in a buildingMix no town calls yet) */
    towns: []
  },
  states: {
    /* the oriels (mashrabiya bays, the corner two-storey oriel, the roof pergola) hang above the ground storey: they fall
       with the storeys over it; the crown falls with any ruin */
    storeyOf: s => s === 'oriel' ? 1 : null,
    roofy: s => CROWN.test(s),
    /* the portal is the house's door (its slot kind is 'portal', not 'door') */
    opening: (p, s) => s === 'window' || s === 'portal',
    /* a worn house has struck its souq awning (the counter stays bare) */
    worn: { shut: p => p === 'souq_awning_counter' ? 'yard_none' : null },
    /* the build order: the register is the footing, the wall tradition the frame, the crown the roof, the rest infill */
    phaseOf: (s, p) => CROWN.test(s) ? 'roof' : s === 'wall_tradition' ? 'frame' : s === 'register' ? 'footing' : 'infill'
  },
  materials: {
    file: 'kits/dasri/materials.json',
    /* DSMOD's palette is its register (H.style.register: Sana'a/Shibam/Haraz towers or village banco). Traced from extra/88q
       dsModGroundWallMk / dsModUpperWallMk (urban: brick, qadad over banco, Haraz ashlar and basalt; village: banco over
       rubble socles), dsModPortal, dsModWin, dsModCornerOriel (cedar, timber), dsModSouqFront (awning), dsModBurjTower (roof) */
    palettes: {
      urban: { wall: 'brick', stone: 'ashlar', trim: 'qadad', roof: 'roof', timber: 'cedar', metal: 'iron', cloth: 'awning' },
      village: { wall: 'banco', stone: 'rubble', trim: 'qadad', roof: 'roof', timber: 'timber', metal: 'iron', cloth: 'awning' }
    },
    paletteOf: H => H.style.register,
    infer: (id, P) => ({
      wall_tradition: ['wall', 'stone', 'trim'],  /* the wall's courses, its socle, the qadad whitewash of the upper storeys */
      'F.roof': ['roof', 'trim', 'timber'],      /* rammed earth roofs, qadad parapets, the belvedere's timber */
      portal: ['stone', 'trim', 'timber', 'metal'], /* ashlar and ablaq arches, qadad eyebrows, cedar leaves, studded iron */
      window: ['trim', 'timber', 'stone'],       /* juss qamariya frames, shutters, basalt hoods */
      oriel: ['timber', 'trim'],                 /* cedar mashrabiya, qadad corbels; the juniper pergola */
      frieze: ['trim', 'wall'],                  /* juss bands, madamik courses */
      drainage: ['trim', 'timber'],              /* qadad mizab chutes, timber spouts */
      yard_work: ['wall', 'stone', 'timber', 'cloth'] /* banco silos and ovens, halite store, troughs, the souq awning */
      /* register is abstract (tris 0): no material */
    })[P.slot]
  },
  skip: {
    P4: 'DSMOD\'s slots are whole-house parts: dsModDraw draws every storey of a tower (dsModTowerStorey: walls, windows, friezes, oriels) from the frame\'s floors and setbacks, so no slot has one frame to give (impostors still run)',
    P5: 'DSMOD gives no interior: there is no item for KMODHOUSE.ix.check',
    P10: 'no facade grammar: DSMOD has no <face>.<storey>.<bay> slots (dsModTowerStorey lays each storey\'s windows itself)',
    P11: 'the Shibam-style towers\' roofs (mafraj belvedere, roof ovens) could take a deck, but DSMOD gives no interior item with bodies for KMODHOUSE.stack.decks to read'
  }
};
