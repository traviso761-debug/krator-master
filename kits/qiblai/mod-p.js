/* Qiblai's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/89q6a QMOD) is unchanged. The worked example for every kit. */
'use strict';
const KMH = () => globalThis.KMODHOUSE || require('../../core/modhouse/10-core-modhouse.js');
/* the facade grammar's frame: bay b of face F at x, the storeys stacked from the plinth (src/89q6c qmodDraw's slot context) */
const st = (F, s) => F.plinth + F.hs.slice(0, s).reduce((a, h) => a + h, 0);
module.exports = {
  id: 'qiblai', global: 'QMOD', record: 'kits/qiblai/src/89q6a-qb-mod-record.js',
  ix: { sets: ['qiblai'] },
  menu: 'kits/qiblai/mod-record.json',
  p1: { towns: [{ town: 'settlements/qiblai', status: 'not migrated', why: 'its lots keep their own glue; a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* awnings go when a house is worn; the shuttered Tibetan window is what a worn window shows */
    worn: { drop: ['F.awn.'], shut: (p, s, H) => /^tib(Val)?$/.test(p) && H.wealth !== 'rich' ? 'tibShut' : null }
  },
  layout: {
    slotFrame: (slot, H) => {
      const F = H.frame, q = slot.split('.'), x0 = F.cx - F.W / 2, z1 = F.cz + F.D / 2;
      if (/^[FEW]$/.test(q[0]) && /^\d+$/.test(q[1])) {
        const s = +q[1], b = +q[2], y = st(F, s), h = F.hs[s];
        if (q[0] === 'F') return { o: [x0 + F.bayW * (b + .5), y, z1], ry: 0, w: F.bayW * .9, h, d: .3, storey: s, face: 'F' };
        const sx = q[0] === 'E' ? 1 : -1;
        return { o: [F.cx + sx * F.W / 2, y, F.cz], ry: sx * Math.PI / 2, w: Math.min(F.D, 3) * .9, h, d: .3, storey: s, face: q[0] };
      }
      if (q[0] === 'F' && q[1] === 'awn') return { o: [x0 + F.bayW * (+q[2] + .5), st(F, 1) - .35, z1 + .4], ry: 0, w: F.bayW, h: .35, d: .8, storey: 0, face: 'F' };
      if (slot === 'F.roof') return { o: [F.cx, st(F, F.storeys), F.cz], ry: 0, w: F.W, h: .6, d: F.D };
      if (q[0] === 'top') return { o: [F.cx + (q[1] === '0' ? -1 : 1) * F.W / 4, st(F, F.storeys), F.cz], ry: 0, w: 1.2, h: 1.5, d: 1.2 };
      if (q[0] === 'step') return { o: [F.cx, st(F, F.storeys), F.cz - F.D / 4], ry: 0, w: 2, h: 2.2, d: 2 };
      return null;
    },
    boxes: H => { const F = H.frame; return [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W, h: F.plinth, d: F.D } }]
      .concat(F.hs.map((h, s) => ({ id: 'storey.' + s, frame: { o: [F.cx, st(F, s), F.cz], w: F.W, h, d: F.D } }))); }
  },
  p5: {},
  materials: {
    file: ['kits/qiblai/materials.json', 'kits/xanadu/materials.json'],
    /* one palette: the whitewashed Tibetan house, its trim colours tints (QMOD's style.trim), its stone the kit's ashlar */
    palettes: { default: { trim: 'wood', timber: 'timber', metal: 'whiteWorn', roof: 'xEarth', cloth: 'cloth', stone: 'qAshlar' } },
    infer: (id, P) => ({ window: ['trim', 'timber'], door: ['timber', 'metal'], roof: ['roof'], awn: ['cloth'], top: ['timber', 'cloth'], step: ['stone'], under: ['timber', 'stone'] })[P.slot]
  },
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P11: 'Qiblai\'s row houses carry a roof stair hut and a fodder-stacked roof, not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
