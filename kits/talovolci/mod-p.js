/* Talovolci's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/53m TVMOD) and its drawer (src/54m) are unchanged. Modelled on
   kits/qiblai/mod-p.js. */
'use strict';
/* the drawer's slot context (src/54m tvModDraw): everything in W(0, 0, F.zOff), the body from the plinth (F.plinthY) to the
   eaves (F.wallH), a round body of radius F.R or a box F.w x F.d, the front +z */
const round = F => F.shape === 'round';
const half = F => round(F) ? F.R : F.d / 2;
module.exports = {
  id: 'talovolci', global: 'TVMOD', record: 'kits/talovolci/src/53m-tv-mod-record.js',
  /* TVMOD's interior is a kits/interiors item of the talovolci set (its custom tv_veteran_hall room is that set's) */
  ix: { sets: ['talovolci'] },
  menu: 'kits/talovolci/mod-record.json',
  p1: { towns: [{ town: 'none (the kit sheet only: src/89-rows.js, src/92s-tv-views.js)', status: 'not migrated',
    why: 'no settlement places tv_mod_*: settlements/tallwalls takes Talovolci furniture (build.py FURN_CULTURES) and only the vr_mod_* houses; a town that adopts lotPick does it in its own stage' }] },
  states: {
    /* the whole house is one storey of slots: the wall part stands on the ground; the roof, its finial and the eave work
       (rafters, banners, the lararium frieze under the eaves) are the roof */
    storeyOf: s => (s === 'W0.wall' || s === 'F.porch') ? 0 : null,
    roofy: s => /^R0\./.test(s) || s === 'F.trim',
    /* a worn house has taken its plaid banners in: the eave shows its bare rafters */
    worn: { shut: { 'trim-tartan': 'trim-plain' } }
  },
  layout: {
    slotFrame: (slot, H) => {
      const F = H.frame, z0 = F.zOff, py = F.plinthY, wh = F.wallH, r = round(F), W = r ? 2 * F.R : F.w, D = r ? 2 * F.R : F.d, p = H.slots[slot];
      if (slot === 'W0.wall') return { o: [0, py, z0], ry: 0, w: W, h: wh, d: D, storey: 0 };
      if (slot === 'R0.roof') return { o: [0, py + wh, z0], ry: 0, w: W, h: F.roofH, d: D };
      /* the round house's conical roof carries the finial (tvConicalRoof finialMk); tvPitchedRoof draws none */
      if (slot === 'R0.finial') return { o: [0, py + wh + F.roofH, z0], ry: 0, w: .6, h: 1, d: .6 };
      if (slot === 'F.porch') {
        if (r) return { o: [0, 0, z0 + F.R + 1.45], ry: 0, w: 3.42, h: 3.35, d: .32, storey: 0, face: 'F' };
        if (p === 'porch-arcade') return { o: [0, 0, z0 + F.d / 2 + .85], ry: 0, w: F.w * .82, h: py + 3.67, d: 2.75, storey: 0, face: 'F' };
        return { o: [0, 0, z0 + F.d / 2 + .9], ry: 0, w: 3.45, h: py + 3.48, d: 1.5, storey: 0, face: 'F' };
      }
      /* the eave banners: two at +-0.55 rad on the round wall, at +-0.4 w on the box's front */
      if (slot === 'F.trim') {
        if (r) return { o: [0, py + wh - 1.9, z0 + Math.cos(.55) * (F.R + .12)], ry: 0, w: 2 * Math.sin(.55) * (F.R + .12) + .78, h: 1.65, d: .1, face: 'F' };
        return { o: [0, py + wh - 2.15, z0 + F.d / 2 + .08], ry: 0, w: F.w * .8 + .78, h: 2.15, d: .1, face: 'F' };
      }
      /* the yard: the stele right of the porch, the dye rack left (the box branch draws only these two) */
      if (slot === 'Y.yard') {
        if (p === 'yard-loom') return { o: [-F.w * .32, 0, z0 + half(F) + 1.35], ry: 0, w: (r ? F.R * .5 : F.w * .24), h: 2.15, d: .2 };
        return { o: [(r ? F.R : F.w) * .42, 0, z0 + half(F) + 1.55], ry: 0, w: .6, h: 2.75, d: .6 };
      }
      return null;
    },
    boxes: H => { const F = H.frame, r = round(F); return [{ id: 'plinth', frame: { o: [0, 0, F.zOff], w: r ? 2 * F.R : F.w, h: F.plinthY, d: r ? 2 * F.R : F.d } }]; }
  },
  /* P5: every interior checks sound (a body's flat programme is one storey: KMODHOUSE.ix.storeysOfProgram) */
  p5: {},
  materials: {
    file: 'kits/talovolci/materials.json',
    /* one palette (TVMOD's style has no palette key): the drawer's mk names (src/54m tvModModeOf / tvModRoofMkOf). The wall
       and roof parts each pick their own family (wall-basalt basalt, wall-izani ashlar, slate-highland slate, pantile-izani
       pantile): one family a role cannot say that, so the palette names the commonest (P9's model: report) */
    palettes: { default: { wall: 'daub', stone: 'granite', timber: 'oak', roof: 'thatch', metal: 'bronze', cloth: 'tartan' } },
    infer: (id, P) => {
      if (!(P.tris > 0)) return null;
      if (P.slot === 'wall') return id === 'wall-daub' ? ['wall', 'timber'] : id === 'wall-murus' ? ['stone', 'timber'] : ['stone'];
      if (P.slot === 'porch') return id === 'porch-gable' ? ['timber', 'roof'] : id === 'porch-ogham' ? ['stone'] : ['stone', 'roof'];
      if (P.slot === 'trim') return id === 'trim-plain' ? ['timber'] : id === 'trim-tartan' ? ['cloth'] : ['cloth', 'metal'];
      if (P.slot === 'yard') return id === 'yard-woodpile' ? ['timber', 'metal'] : id === 'yard-loom' ? ['timber', 'cloth'] : ['stone', 'metal'];
      return ({ roof: ['roof'], finial: ['metal'] })[P.slot];
    }
  },
  skip: {
    P10: 'TVMOD has no facade grammar (no <face>.<storey>.<bay> slots): the openings are fixed by the drawer (tvHollowBox front/back/side ops), not slots',
    P11: 'Talovolci roundhouses and halls carry pitched or conical roofs, no deck for a house (stacking is for the pueblo and shell kits)'
  }
};
