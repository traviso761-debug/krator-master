/* Archaic Chichani's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/88p CHICMOD) is unchanged. A socketed-monument kit: its slots are
   whole-house parts (masonry, F.roof, portal, frieze, window, pillar, banner, crest, yard), each drawn wherever src/88r chModDraw
   puts it, not F.<storey>.<bay> cells. Its interior is an explicit rooms item (bodies: [], rooms with their own polys and doors),
   planned by kits/interiors 'voth' (tests/test-modular-interiors.js). */
'use strict';
/* the crown of the house: the roof and its crest (horned finials, sun rings, acroteria, the amalaka trident) */
const CROWN = /^(F\.roof|crest)$/;
module.exports = {
  id: 'chichani', global: 'CHICMOD', record: 'kits/chichani/src/88p-ch-mod-record.js',
  ix: { sets: ['voth'] },
  menu: 'kits/chichani/mod-record.json',
  p1: {
    /* no town places chic-mod-* yet (settlements/ has none of the def keys; only godot/data/kits/kits-manifest.json packs them;
       PRESET_POLICIES.shim_old_capital names the kit in a buildingMix no town calls yet) */
    towns: []
  },
  states: {
    /* no slot names a storey: the roof and its crest fall with any ruin */
    roofy: s => CROWN.test(s),
    /* the portal is the house's door (its slot kind is 'portal', not 'door') */
    opening: (p, s) => s === 'window' || s === 'portal',
    /* a worn house has lost its clan banners and Sun standards */
    worn: { drop: ['banner'] },
    /* the build order: masonry and pillars the frame; openings, friezes, banners and yard the infill; the crown the roof */
    phaseOf: (s, p) => CROWN.test(s) ? 'roof' : (s === 'masonry' || s === 'pillar') ? 'frame' : 'infill'
  },
  materials: {
    file: 'kits/chichani/materials.json',
    /* one palette (CHICMOD's style names none: moss and wealth pick parts and tints). Traced from src/88q CHICMOD_DRAW and its
       helpers (chHornedRoof, chKeyholePortal, chCuspedArch, chHoysalaPillar, chClanTriBanner, chAcroterion, chPithosUrn) */
    palettes: { default: { wall: 'tuff', stone: 'basalt', roof: 'thatch', timber: 'wood', trim: 'carved', metal: 'bronze', cloth: 'blitrit' } },
    infer: (id, P) => ({
      masonry: ['wall', 'stone'],                /* battered tuff, wet basalt, travertine and sandstone courses */
      'F.roof': ['roof', 'stone', 'timber', 'metal'], /* reed thatch (mk 'thatch'), tuff / basalt corbelling, beams, brass and verdigris */
      portal: ['stone', 'trim'],                 /* basalt / tuff collars, carved chaitya timber */
      frieze: ['stone', 'metal', 'trim'],        /* relief and key-fret bands, brass chevrons */
      window: ['stone'],                         /* basalt jali and cusped frames (the oculus panes are glass) */
      pillar: ['stone'],                         /* chHoysalaPillar: turned basalt, sandstone */
      banner: ['cloth', 'metal'],                /* chClanTriBanner: Blitrit dye cloth on brass staves */
      crest: ['stone', 'trim', 'metal'],         /* chAcroterion: carved sandstone, brass trident */
      yard: ['stone', 'timber', 'metal']         /* urns, stela, the blood-reed rack */
    })[P.slot]
  },
  skip: {
    P4: 'CHICMOD\'s slots are whole-house parts: chModDraw puts one part at many places (every window, every pillar, both banners) from the frame\'s main/wings/drums geometry, so no slot has one frame to give (impostors still run)',
    P5: 'the interior is an explicit rooms item (bodies: [], each room its own poly, level and doors to street or room), which kits/interiors \'voth\' plans clean (tests/test-modular-interiors.js); KMODHOUSE.ix.check reads bodies (outline, programme by storey) and finds none to check',
    P10: 'no facade grammar: CHICMOD has no <face>.<storey>.<bay> slots',
    P11: 'the Chichani roofs are horned thatch, corbelled vaults, spires and a pergola terrace (shaded_terrace_deck, part of the house), not a deck for another house (stacking is for the pueblo and shell kits)'
  }
};
