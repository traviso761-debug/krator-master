/* Shell's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/88p SHLMOD) is unchanged. Worked example: kits/qiblai/mod-p.js. */
'use strict';
const BAND_H = .32;   /* src/88r: the riveted slab-iron belt course between the storeys (shnSlabIronBand, 88p BAND_H) */
const y1Of = H => H.frame.plinth + H.frame.hs[0] + (H.frame.storeys > 1 ? BAND_H : 0);
const topOf = H => (H.frame.storeys > 1 ? y1Of(H) + H.frame.hs[1] : H.frame.plinth + H.frame.hs[0]);
/* where a part stands: src/88r shlmodSlotCtx (F, E, W, L faces), awnings on their ground bay, the roof parts on the deck, the
   yard and emblem parts where src/88q SHLMOD_DRAW puts them */
function slotFrame(slot, H) {
  const F = H.frame, q = slot.split('.'), P = H.slots[slot];
  if (/^[FEWL]$/.test(q[0]) && /^\d+$/.test(q[1])) {
    const s = +q[1], b = +q[2], y = s === 0 ? F.plinth : y1Of(H), h = F.hs[s];
    if (q[0] === 'F') { const bw = F.W / F.bays; return { o: [F.cx - F.W / 2 + bw * (b + .5), y, F.cz + F.D / 2], ry: 0, w: bw * .9, h, d: .3, storey: s, face: 'F' }; }
    if (q[0] === 'L') { const Wg = F.wing; return { o: [Wg.cx, F.plinth, Wg.cz + Wg.D / 2], ry: 0, w: Math.min(Wg.W, 2) * .9, h: Wg.h, d: .3, storey: 0, face: 'L' }; }
    const fc = F.faces.find(f => f.id === q[0]), bw = F.D / fc.bays;
    return { o: [F.cx + fc.side * F.W / 2, y, F.cz - F.D / 2 + bw * (b + .5)], ry: fc.side * Math.PI / 2, w: bw * .9, h, d: .3, storey: s, face: q[0] };
  }
  if (q[0] === 'F' && q[1] === 'awn') { const bw = F.W / F.bays, pr = { awn_casemate: 1.95, awn_chain: 1.2 }[P] || .95;
    return { o: [F.cx - F.W / 2 + bw * (+q[2] + .5), F.plinth, F.cz + F.D / 2 + pr / 2], ry: 0, w: bw, h: F.hs[0], d: pr, storey: 0, face: 'F' }; }
  if (slot === 'F.roof' || slot === 'roof.antiflyer') return { o: [F.cx, topOf(H), F.cz], ry: 0, w: F.W, h: slot === 'F.roof' ? 2.6 : 1.2, d: F.D };
  if (slot === 'clam.salvage') return { o: [F.cx, P === 'clam_roof_shield' ? topOf(H) : F.plinth, F.cz], ry: 0, w: F.W, h: P === 'clam_roof_shield' ? 2 : topOf(H) - F.plinth, d: F.D };
  if (q[0] === 'yard') {
    if (P === 'yard_bastion_wall') { const C = F.court || { W: F.W + 8, D: F.D + 8.5, h: 2.3 }; return { o: [0, 0, 0], ry: 0, w: C.W, h: C.h, d: C.D }; }
    if (P === 'yard_stockade' && F.wing) { const Wg = F.wing, yd = Math.max(2.2, (F.cz + F.D / 2) - (Wg.cz + Wg.D / 2)); return { o: [Wg.cx, 0, Wg.cz + Wg.D / 2 + yd / 2], ry: 0, w: Wg.W, h: 1.8, d: yd }; }
    if (P === 'yard_slag_bin') return { o: [F.cx + F.W / 2 + 1.05, 0, F.cz + F.D / 2 - 1.5], ry: 0, w: 1.2, h: 1.2, d: 2.2 };
    return { o: [F.cx, 0, F.cz + F.D / 2 + 1.05], ry: 0, w: F.W, h: 2.2, d: 1.2 };   /* cressets, a stockade with no wing: the front */
  }
  if (q[0] === 'emblem') {
    if (P === 'emb_turret') return { o: [F.cx - F.W / 2 - .85, 0, F.cz - F.D / 2 + .85], ry: 0, w: 3.7, h: topOf(H) + 2.4, d: 3.7 };
    if (P === 'emb_flue') return { o: [F.cx - F.W / 2 - .55, 0, F.cz - F.D * .25], ry: 0, w: .9, h: topOf(H) + 2.4, d: .9 };
    return { o: [F.cx + (P === 'emb_cohort' ? .28 : -.28) * F.W, F.plinth + F.hs[0] - 1.2, F.cz + F.D / 2], ry: 0, w: 1.4, h: 1.2, d: .2 };
  }
  return null;
}
/* P11: the Tiered-Clamshell Arcology (src/70w shl_clamshell_arcology, a fixed def: no record) hosts houses on its fortified tiers'
   open floors. The host is the arcology's massing as a set item, its numbers mirrored from 70w's TIERS: tier k's deck is the floor
   in front of its recessed riser (z from the riser's face, T.z + 0.28 T.d, to the valve's lip, T.z + T.d / 2), between the
   fortified cheeks (|x| < 0.29 T.w), at the tier floor T.y. The way up is the tier's chain-hoist gantry (70w: tiers 0 and 1 only,
   its hoist foot at x = +-0.22 T.w over the lip): tier 2 has no way up drawn, so it hosts nothing. */
const TIERS = [{ y: 8.5, w: 108, d: 76, z: 2.5, sgn: -1 }, { y: 22.5, w: 98, d: 70, z: .5, sgn: 1 }];
function arcologyTier(i) {
  const k = i % TIERS.length, T = TIERS[k], z0 = T.z + .28 * T.d, z1 = T.z + T.d / 2, hw = .29 * T.w;
  const r2 = x => Math.round(x * 100) / 100;
  const body = { id: 'tier' + k, poly: [[-hw, z0], [hw, z0], [hw, z1], [-hw, z1]].map(p => p.map(r2)), y: 0, levels: [{ h: r2(T.y - .25) }], wall: .6, slab: .25, roof: 'flat', doors: [], program: [] };
  return { id: 'shl_clamshell_arcology#0/tier' + k, world: 7, tris: 0, tier: k, hoist: [r2(T.sgn * .22 * T.w), r2(z1)],
    interior: { key: 'shl_clamshell_arcology@tier' + k, set: 'shell-fixed', house: 'shl_clamshell_arcology#0/tier' + k, bodies: [body], rooms: [] } };
}
module.exports = {
  id: 'shell', global: 'SHLMOD', record: 'kits/shell/src/88p-shl-mod-record.js',
  /* tests/test-modular-interiors.js plans SHLMOD on iziz + post-apoc; src/88r SHLMOD_FIT sets the fit hook to the planner */
  ix: { sets: ['iziz', 'post-apoc'] },
  menu: 'kits/shell/mod-record.json',
  p1: { towns: [] /* no town places shl_mod_* yet (grep settlements/: none); a town adopts lotPick in its own stage */ },
  states: {
    /* the anti-flyer armour, the roof deck and the salvaged clamshell shard go with the roof */
    roofy: s => s === 'F.roof' || s === 'roof.antiflyer' || s === 'clam.salvage',
    /* worn: the blast visors come down; barred and lit windows are closed with the riveted blast shutter */
    worn: { drop: ['F.awn.'], shut: p => (p === 'win_barred' || p === 'win_lit' ? 'win_shutter' : null) }
  },
  layout: {
    slotFrame,
    boxes: H => { const F = H.frame; return [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W, h: F.plinth, d: F.D } }]
      .concat(F.hs.map((h, s) => ({ id: 'storey.' + s, frame: { o: [F.cx, s ? y1Of(H) : F.plinth, F.cz], w: F.W, h, d: F.D } })))
      .concat(F.wing ? [{ id: 'wing', frame: { o: [F.wing.cx, F.plinth, F.wing.cz], w: F.wing.W, h: F.wing.h, d: F.wing.D } }] : []); }
  },
  p5: {},
  materials: {
    /* Shell has no materials.json: it draws in the Iziz Vernacular sheet's MAT (src/69w: shlConc and shlSoffit from concrete,
       shlBrick and the slag from stone, shlShell from white, shlSlab on TEX.concrete with metalness, shlBronze untextured) */
    file: 'kits/iziz-vernacular/materials.json',
    /* the record's style.palette. metal is the parkerized slab iron and bronze nearly every part is made of: 69w draws it in the
       concrete map (shlSlab) or with no map (shlBronze); no family fits it. The library holds the set
       (armor.uruk.slab_iron): the gap is a missing family, owed as a note (no prompt) until the Shell binds one */
    palettes: (() => { const p = { wall: 'concrete', roof: 'concrete', stone: 'stone', trim: 'white' }; return { oxblood_iron: p, redlead_sulfur: p, bronze_slate: p }; })(),
    /* the gaps the library answers, no prompt owed: the parkerized slab iron: a slabIron family on the library's Uruk-hai slab iron (and metal.bronze.cast for the rivets) (a family to add and bind; the notes in core/modhouse README) */
    wire: { 'shell:oxblood_iron.metal': 'armor.uruk.slab_iron', 'shell:redlead_sulfur.metal': 'armor.uruk.slab_iron', 'shell:bronze_slate.metal': 'armor.uruk.slab_iron' },
    infer: (id, P) => {
      if (P.slot === 'window') return id === 'blank' ? [] : ['metal'];
      if (P.slot === 'door') return id === 'door_foundry' || id === 'door_keep' ? ['metal', 'stone'] : ['metal'];   /* fireclay arch, slag perron */
      if (P.slot === 'roof') return ['roof', 'metal'];          /* ferrocrete deck under slab-iron armour (88q shlmodDrawRoof) */
      if (P.slot === 'antiflyer') return ['metal'];
      if (P.slot === 'clam') return id === 'clam_none' ? [] : ['trim'];   /* the Ancient shell's ceramic white (shlShield on MAT.white) */
      if (P.slot === 'awn') return id === 'awn_casemate' ? ['wall', 'metal'] : ['metal'];
      if (P.slot === 'yard') return id === 'yard_bastion_wall' ? ['wall', 'metal'] : id === 'yard_slag_bin' ? ['metal', 'stone'] : ['metal'];
      if (P.slot === 'emblem') return { emb_cohort: ['wall'], emb_anvil_sun: ['metal'], emb_flue: ['stone', 'metal'], emb_turret: ['wall', 'metal'] }[id];
      return null;
    }
  },
  /* the street door's porch is not a projection over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  stack: { host: (E, i) => arcologyTier(i), stair: H => ({ at: H.hoist }), child: 'middle' },
  skip: {}
};
