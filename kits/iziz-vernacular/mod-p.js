/* Iziz Vernacular's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p IZMOD) is unchanged. Worked example: kits/qiblai/mod-p.js. */
'use strict';
/* the storey floors as the drawer stacks them (extra/88r izmodDraw): the ground on the plinth, the upper over the cornice band;
   the band's rise is the record's own (the interior item's cr, 88p corniceRise) */
const y1Of = H => H.frame.plinth + H.frame.hs[0] + ((H.interior && H.interior.cr) || 0);
const topOf = H => (H.frame.storeys > 1 ? y1Of(H) + H.frame.hs[1] : H.frame.plinth + H.frame.hs[0]);
/* where a part stands: extra/88r izmodSlotCtx (F, E, W, L faces), the awnings on their ground bay, the roof and cornice on the
   body, the yard and emblem parts where extra/88q's IZMOD_DRAW puts them */
function slotFrame(slot, H) {
  const F = H.frame, q = slot.split('.'), P = H.slots[slot];
  if (/^[FEWL]$/.test(q[0]) && /^\d+$/.test(q[1])) {
    const s = +q[1], b = +q[2], y = s === 0 ? F.plinth : y1Of(H), h = F.hs[s];
    if (q[0] === 'F') {
      if (s === 1 && F.upper) { const U = F.upper, bw = U.W / U.bays; return { o: [U.cx - U.W / 2 + bw * (b + .5), y, U.cz + U.D / 2], ry: 0, w: bw * .9, h, d: .3, storey: 1, face: 'F' }; }
      const bw = F.W / F.bays;
      return { o: [F.cx - F.W / 2 + bw * (b + .5), y, F.cz + F.D / 2], ry: 0, w: bw * .9, h, d: .3, storey: s, face: 'F' };
    }
    if (q[0] === 'L') { const Wg = F.wing; return { o: [Wg.cx, F.plinth, Wg.cz + Wg.D / 2], ry: 0, w: Math.min(Wg.W, 2) * .9, h: Wg.h, d: .3, storey: 0, face: 'L' }; }
    const fc = F.faces.find(f => f.id === q[0]), bw = F.D / fc.bays;
    return { o: [F.cx + fc.side * F.W / 2, y, F.cz - F.D / 2 + bw * (b + .5)], ry: fc.side * Math.PI / 2, w: bw * .9, h, d: .3, storey: s, face: q[0] };
  }
  if (q[0] === 'F' && q[1] === 'awn') {
    /* a veranda or loggia runs the front (88q awn_veranda, awn_loggia); the others hang over their bay */
    const wide = P === 'awn_veranda' || P === 'awn_loggia', pr = { awn_veranda: 1.85, awn_loggia: 2.15 }[P] || 1.0, bw = F.W / F.bays;
    return { o: [wide ? F.cx : F.cx - F.W / 2 + bw * (+q[2] + .5), 0, F.cz + F.D / 2 + pr / 2], ry: 0, w: wide ? F.W - .3 : bw, h: F.plinth + F.hs[0], d: pr, storey: 0, face: 'F' };
  }
  if (slot === 'F.roof') return { o: [F.cx, topOf(H), F.cz], ry: 0, w: F.upper ? F.upper.W : F.W, h: 2.6, d: F.upper ? F.upper.D : F.D };
  if (slot === 'F.cornice') return { o: [F.cx, F.storeys > 1 ? F.plinth + F.hs[0] : topOf(H), F.cz], ry: 0, w: F.W, h: Math.max(.3, (H.interior && H.interior.cr) || .3), d: F.D };
  if (q[0] === 'yard') {
    if (P === 'yard_lamp_court' && F.court) return { o: [0, 0, 0], ry: 0, w: F.court.W, h: F.court.h, d: F.court.D };
    if (P === 'yard_craft' && F.wing) { const Wg = F.wing, yd = Math.max(2.2, (F.cz + F.D / 2) - (Wg.cz + Wg.D / 2)); return { o: [Wg.cx, 0, Wg.cz + Wg.D / 2 + yd / 2], ry: 0, w: Wg.W, h: 1.2, d: yd }; }
    if (P === 'yard_craft' || P === 'yard_planter') return { o: [F.cx, 0, F.cz + F.D / 2 + 1.3], ry: 0, w: F.W, h: 1.2, d: 2.4 };
    /* a butt, a rack or a lean-to beside the house */
    return { o: [P === 'yard_rack' ? F.cx - F.W / 2 - .9 : F.cx + F.W / 2 + .9, 0, F.cz], ry: 0, w: 1.6, h: 2.1, d: F.D * .8 };
  }
  if (q[0] === 'emblem') {
    if (P === 'emb_turret') return { o: [F.cx - F.W / 2 - .85, 0, F.cz - F.D / 2 + .85], ry: 0, w: 3.1, h: topOf(H) + 3.5, d: 3.1 };
    if (P === 'emb_patch') return { o: [F.cx + F.W / 2, F.plinth, F.cz], ry: Math.PI / 2, w: F.D - .3, h: F.hs[0], d: .1 };
    return { o: [F.cx, F.plinth + F.hs[0] - 1, F.cz + F.D / 2], ry: 0, w: 1.2, h: 1.2, d: .25 };
  }
  return null;
}
const OPEN = { win_open: 1, win_shutter: 1, win_strip: 1, win_glass: 1, win_lit: 1 };
module.exports = {
  id: 'iziz-vernacular', global: 'IZMOD', record: 'kits/iziz-vernacular/extra/88p-iz-mod-record.js',
  /* tests/test-modular-interiors.js plans IZMOD on the iziz set; extra/88r IZMOD_FIT sets the record's fit hook to the planner */
  ix: { sets: ['iziz'] },
  menu: 'kits/iziz-vernacular/mod-record.json',
  p1: { towns: [] /* no town places vern_mod_* yet (grep settlements/: none); a town adopts lotPick in its own stage */ },
  states: {
    /* the cornice goes with the roof: it caps the top storey (88r izmodDrawCornice) */
    roofy: s => s === 'F.roof' || s === 'F.cornice',
    /* worn: awnings come down; a glazed, shuttered or open window is boarded with the storm shutter (win_shut) */
    worn: { drop: ['F.awn.'], shut: p => (OPEN[p] ? 'win_shut' : null) }
  },
  layout: {
    slotFrame,
    boxes: H => { const F = H.frame; return [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W, h: F.plinth, d: F.D } }]
      .concat(F.hs.map((h, s) => { const U = s === 1 && F.upper ? F.upper : F; return { id: 'storey.' + s, frame: { o: [U.cx, s ? y1Of(H) : F.plinth, U.cz], w: U.W, h, d: U.D } }; }))
      .concat(F.wing ? [{ id: 'wing', frame: { o: [F.wing.cx, F.plinth, F.wing.cz], w: F.wing.W, h: F.wing.h, d: F.wing.D } }] : []); }
  },
  p5: {},
  materials: {
    file: 'kits/iziz-vernacular/materials.json',
    /* the record's style.palette; the families are the MAT the drawer draws each part kind in (src/69b kdef: vWood wood, vStone
       stone, vGableT/vHipT thatch, vHipS/vShingleB shingle, vCorr/vSheet corrugate, vHipCu/vPyrCu/vDomeC verdigris, vTarpB tarp,
       awnings cloth). Poor houses roof in thatch and salvage sheet, middle in shingle and sheet, rich in shingle and copper. */
    palettes: (() => {
      const base = { timber: 'wood', trim: 'wood', stone: 'stone' };
      const poor = Object.assign({}, base, { roof: 'thatch', metal: 'corrugate', cloth: 'tarp' });
      const mid = Object.assign({}, base, { roof: 'shingle', metal: 'corrugate', cloth: 'cloth' });
      const rich = Object.assign({}, base, { roof: 'shingle', metal: 'verdigris', cloth: 'cloth' });
      return { driftwood: poor, salvage: poor, iziz_orange: mid, sand_ochre: mid, harbour_teal: mid, imperial_copper: rich, gilt_ashlar: rich };
    })(),
    infer: (id, P) => {
      if (P.slot === 'window') return id === 'blank' ? [] : id === 'gallery_bay' ? ['timber', 'trim', 'roof'] : ['timber', 'trim'];
      if (P.slot === 'door') return id === 'door_perron' ? ['stone', 'timber'] : ['timber', 'trim'];
      if (P.slot === 'roof') return /corr|copper/.test(id) ? ['metal'] : ['roof'];   /* sheet and copper roofs are metal */
      if (P.slot === 'cornice') return id === 'cornice_stone_step' ? ['stone'] : ['timber'];
      if (P.slot === 'awn') return { awn_tarp: ['cloth'], awn_gourds: ['timber'], awn_striped: ['cloth'], awn_veranda: ['timber', 'roof'], awn_loggia: ['stone'] }[id];
      if (P.slot === 'yard') return { yard_leanto: ['timber', 'cloth'], yard_lamp_court: ['stone', 'metal'] }[id] || ['timber'];
      if (P.slot === 'emblem') return { emb_patch: ['metal'], emb_sun_orb: ['timber'], emb_banner: ['cloth'], emb_turret: ['stone', 'metal'] }[id];
      return null;
    }
  },
  /* the street door's porch is not a projection over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P11: 'the vernacular houses are pitched-roof dwellings; the only deck, the setback duplex\'s front terrace (88r), is a ~3 m strip in front of its upper unit, too small to host a house'
  }
};
