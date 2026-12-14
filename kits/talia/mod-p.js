/* Talia's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p TALMOD) and its drawer (extra/88r) are unchanged. */
'use strict';
/* the storeys stacked from the plinth (extra/88r talModDraw: y starts at F.plinth, each storey F.hs[s] tall) */
const st = (F, s) => F.plinth + F.hs.slice(0, s).reduce((a, h) => a + h, 0);
const stepped = F => F.kind === 'cycladic_cubes' || F.kind === 'hill_terrace_stack';
/* the roof talmRoofAndTops crowns: the upper cube of the stepped poor frames, the whole body otherwise */
const roofOf = F => stepped(F) ? { cx: F.upper.cx, cz: F.upper.cz, w: F.upper.W, d: F.upper.D, y: F.plinth + F.hs[0] + F.upper.h }
  : { cx: F.cx, cz: F.cz, w: F.W, d: F.D, y: st(F, F.storeys) };
module.exports = {
  id: 'talia', global: 'TALMOD', record: 'kits/talia/extra/88p-tal-mod-record.js',
  /* tests/test-modular-interiors.js plans with ['iziz', 'talia']; talia first: kit-p hands kit_rooms.py the first set only */
  ix: { sets: ['talia', 'iziz'] },
  menu: 'kits/talia/mod-record.json',
  p1: { towns: [{ town: 'none yet', status: 'not migrated', why: 'no settlement places tal_mod_* (only the kit sheet\'s VERN.def draws them); a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* the facade grammar's storeys (F/E/W.<storey>.<bay>); F.roof and top.<n> (numbered crowns, not storeys) are the roof */
    storeyOf: s => { const m = /^[FEW]\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : null; },
    roofy: s => s === 'F.roof' || /^top\.\d+$/.test(s),
    /* a worn poor or middle house shows its round arches shuttered (win_arch_shutter is the kit's own shuttered sibling, poor and
       middle only); Talia hangs no awning or banner on a slot, so nothing drops */
    worn: { shut: (p, s, H) => p === 'win_arch_round' && H.wealth !== 'rich' ? 'win_arch_shutter' : null }
  },
  layout: {
    slotFrame: (slot, H) => {
      const F = H.frame, q = slot.split('.');
      if (slot === 'F.roof') { const R = roofOf(F); return { o: [R.cx, R.y, R.cz], ry: 0, w: R.w, h: .6, d: R.d }; }
      if (q[0] === 'top') {
        /* talmRoofAndTops sets each crown on the roof's crown base, spread over the roof (pots at the corners, kiosks off centre) */
        const R = roofOf(F), i = +q[1], dx = [-.25, .25, 0][i % 3] * R.w;
        return { o: [R.cx + dx, R.y, R.cz], ry: 0, w: Math.min(2.4, R.w / 3), h: 2, d: Math.min(2.4, R.d / 3) };
      }
      if (!/^[FEW]$/.test(q[0]) || !/^\d+$/.test(q[1])) return null;
      const s = +q[1], b = +q[2];
      if (q[0] === 'F') {
        /* the stepped poor frames' upper storey is the upper cube U (88r draws its door and window by hand on U's front) */
        if (stepped(F) && s > 0) { const U = F.upper, bw = U.W / 2; return { o: [U.cx - U.W / 2 + bw * (b + .5), F.plinth + F.hs[0], U.cz + U.D / 2], ry: 0, w: bw * .9, h: U.h, d: .3, storey: s, face: 'F' }; }
        return { o: [F.cx - F.W / 2 + F.bayW * (b + .5), st(F, s), F.cz + F.D / 2], ry: 0, w: F.bayW * .9, h: F.hs[s], d: .3, storey: s, face: 'F' };
      }
      /* the side bays: sb = F.D >= 8.2 ? 2 : 1 along the depth (88r, "Side & rear arched windows") */
      const sb = F.D >= 8.2 ? 2 : 1, dbw = F.D / sb, sx = q[0] === 'E' ? 1 : -1;
      return { o: [F.cx + sx * F.W / 2, st(F, s), F.cz - F.D / 2 + dbw * (b + .5)], ry: sx * Math.PI / 2, w: dbw * .9, h: F.hs[s], d: .3, storey: s, face: q[0] };
    },
    boxes: H => { const F = H.frame;
      const out = [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W, h: F.plinth, d: F.D } }];
      if (stepped(F)) return out.concat([{ id: 'storey.0', frame: { o: [F.cx, F.plinth, F.cz], w: F.W, h: F.hs[0], d: F.D } },
        { id: 'storey.1', frame: { o: [F.upper.cx, F.plinth + F.hs[0], F.upper.cz], w: F.upper.W, h: F.upper.h, d: F.upper.D } }]);
      return out.concat(F.hs.map((h, s) => ({ id: 'storey.' + s, frame: { o: [F.cx, st(F, s), F.cz], w: F.W, h, d: F.D } }))); }
  },
  p5: {},
  materials: {
    /* Talia's own families (taMarble, taGilt, taTile) over the Iziz Vernacular's (vPlaster -> plaster, vWood -> wood) */
    file: ['kits/talia/materials.json', 'kits/iziz-vernacular/materials.json'],
    /* one palette (TALMOD's style has no palette key; its wall colour is a tint): the arch bands, parapets and kiosks are
       vPlaster, the door leaves vWood, the rich parts' marble taMarble and gilt taGilt, the domes, hips and cones taTile */
    palettes: { default: { trim: 'plaster', timber: 'wood', stone: 'taMarble', metal: 'taGilt', roof: 'taTile' } },
    infer: (id, P) => {
      const r = ({ window: ['trim'], door: ['timber', 'trim'], roof: ['trim', 'roof'], top: ['trim', 'roof'] })[P.slot];
      return r && r.concat(P.marble ? ['stone'] : [], P.gilt ? ['metal'] : []);
    }
  },
  /* a door's porch, stoa and portal stairs stand in front of the house, not over the street; Talia's balcony and jharokha rows
     run continuous along a storey (every bay of the storey takes S.uwin, 88p fill), its gallery convention, so bays may sit
     side by side (gap 0) */
  facade: { parts: (id, P) => P.slot !== 'door', gap: 0 },
  skip: {
    P11: 'Talia\'s walk roofs are parapet terraces with crowns (pots, kiosks, chhatris), not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
