/* Xanadu's adoption of core/modhouse P1-P11 for XMOD (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p XMOD) is unchanged. Xanadu's town glue (88rc XMODCITY) already
   picks as KMODHOUSE.lotPick does (core/modhouse/test-modhouse-p.js holds the two equal over 3000 lots). */
'use strict';
/* the drawn storeys' feet (88p storeysOf, less its battered widths): the plinth less a slope drop, then the storeys stacked */
const st = (F, s) => F.plinth - (F.drop || 0) + F.hs.slice(0, s).reduce((a, h) => a + h, 0);
module.exports = {
  id: 'xanadu', global: 'XMOD', record: 'kits/xanadu/extra/88p-xa-mod-record.js',
  ix: { sets: ['xanadu'] },
  menu: 'kits/xanadu/mod-record.json',
  p1: { towns: [{ town: 'settlements/xanadu (88rc XMODCITY)', status: 'equal', why: 'XMODCITY.lotPick already picks as KMODHOUSE.lotPick with kit {key: w => \'xa_mod_\' + w, base: 35201} and fixed XMODCITY.DISTINCT; core/modhouse/test-modhouse-p.js holds them equal' }] },
  states: {
    /* a worn house loses its awnings and its yard dress (a trade's yard is what a poor street lets go first) */
    worn: { drop: ['F.awn.', 'yard.'] }
  },
  layout: {
    /* a slot's frame from 88p's frame: F the front at cz + D/2, E/W the sides, B the back, L the ell's wing front */
    slotFrame: (slot, H) => {
      const F = H.frame, q = slot.split('.'), x0 = F.cx - F.W / 2, z1 = F.cz + F.D / 2;
      if (/^[FEWBL]$/.test(q[0]) && /^\d+$/.test(q[1])) {
        const s = +q[1], b = +q[2], y = st(F, s), h = F.hs[s];
        if (q[0] === 'F') return { o: [x0 + F.bayW * (b + .5), y, z1], ry: 0, w: F.bayW * .9, h, d: .3, storey: s, face: 'F' };
        if (q[0] === 'B') return { o: [F.cx, y, F.cz - F.D / 2], ry: Math.PI, w: Math.min(F.bayW, 3) * .9, h, d: .3, storey: s, face: 'B' };
        if (q[0] === 'L') { const g = F.wing; return { o: [g.cx - g.W / 2 + 2.8 * (b + .5), st(F, 0), g.cz + g.D / 2], ry: 0, w: 2.5, h: g.h, d: .3, storey: 0, face: 'L' }; }
        const f = F.faces.find(e => e.id === q[0]), sx = q[0] === 'E' ? 1 : -1, bw = F.D / (f ? f.bays : 1);
        return { o: [F.cx + sx * F.W / 2, y, F.cz - F.D / 2 + bw * (b + .5)], ry: sx * Math.PI / 2, w: Math.min(bw, 3) * .9, h, d: .3, storey: s, face: q[0] };
      }
      if (q[0] === 'F' && q[1] === 'awn') return { o: [x0 + F.bayW * (+q[2] + .5), st(F, (F.nd || 0) + 1) - .35, z1 + .4], ry: 0, w: F.bayW, h: .35, d: .8, storey: F.nd || 0, face: 'F' };
      if (slot === 'F.roof') return { o: [F.cx, st(F, F.storeys), F.cz], ry: 0, w: F.W, h: .6, d: F.D };
      if (slot === 'F.arcade') return { o: [F.cx, st(F, 0), z1 + F.arcade.d / 2], ry: 0, w: F.W, h: F.hs[0], d: F.arcade.d, storey: 0, face: 'F' };
      if (q[0] === 'top') return { o: [F.cx + (+q[1] % 2 ? 1 : -1) * F.W / 4, st(F, F.storeys), F.cz], ry: 0, w: 1.2, h: 1.5, d: 1.2 };
      if (q[0] === 'yard') return { o: [F.cx + (+q[1] - 1) * 1.6, 0, F.cz - F.D / 2 - 1.4], ry: 0, w: 1.4, h: 1.2, d: 1.4 };
      return null;
    },
    boxes: H => { const F = H.frame; return [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W, h: Math.max(.05, F.plinth), d: F.D } }]
      .concat(F.hs.map((h, s) => ({ id: 'storey.' + s, frame: { o: [F.cx, st(F, s), F.cz], w: F.W, h, d: F.D } })))
      .concat(F.wing ? [{ id: 'wing', frame: { o: [F.wing.cx, st(F, 0), F.wing.cz], w: F.wing.W, h: F.wing.h, d: F.wing.D } }] : []); }
  },
  p5: {
    /* an ell's wing (a byre or a store, one storey) is its own body: the check reads its rooms against its area ("wing: storey 0
       holds N rooms in A m2"), on poor and middle ells only; the planner fits them (P5's reach check below holds every room reached) */
    known: (msg, H) => !!H.frame.wing && /^wing: storey \d+ holds \d+ rooms in [\d.]+ m/.test(String(msg))
  },
  materials: {
    file: 'kits/xanadu/materials.json',
    palettes: { default: { wall: 'xEarth', trim: 'wood', timber: 'timber', metal: 'whiteWorn', roof: 'xEarth', cloth: 'cloth' } },
    infer: (id, P) => ({ window: ['trim', 'timber'], door: ['timber', 'metal'], roof: ['roof'], awn: ['cloth'], top: ['timber', 'cloth'], arcade: ['wall', 'timber'], yard: ['timber', 'cloth'] })[P.slot]
  },
  facade: { parts: (id, P) => P.slot !== 'door' && P.slot !== 'arcade' },
  skip: {
    P11: 'Xanadu\'s houses keep their roofs (a roof court, a stair hut, a terrace stepped back on its own frame), not a deck for another house (stacking is for the pueblo and shell kits)'
  }
};
