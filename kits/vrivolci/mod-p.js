/* Vrivolci's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/53m VRMOD: the global is VRMOD) and its drawer (src/54m) are
   unchanged. Modelled on kits/qiblai/mod-p.js. */
'use strict';
/* the drawer's slot context (src/54m vrModDraw): everything in W(0, 0, F.zOff), the body from the plinth (F.plinthY) to the
   eaves (F.wallH), a drum of radius F.R or a box F.w x F.d, the front +z; the Giant portal at x = -1.35 beside the freedman's
   at 2.55 when the entry is dual, at 0 alone */
const drum = F => F.shape === 'drum';
const half = F => drum(F) ? F.R : F.d / 2;
const dual = H => H.slots['F.entry'] === 'entry-dual';
module.exports = {
  id: 'vrivolci', global: 'VRMOD', record: 'kits/vrivolci/src/53m-vr-mod-record.js',
  /* VRMOD's interior is a kits/interiors item of the vrivolci set (its vr_council_hall room is that set's) */
  ix: { sets: ['vrivolci'] },
  menu: 'kits/vrivolci/mod-record.json',
  p1: { towns: [{ town: 'settlements/tallwalls (src/41-tw-city.js)', status: 'not migrated',
    why: 'it places vr_mod_* by hand with addLot({key, v}) and the giantPool, v in 0..2: entries of this menu (the drawer seeds them so), but its lots keep their own glue; a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* one storey of slots: the substrate, the portal and its lintel emblem stand on the ground; the roof and the eave
       banners are the roof. The entry is the house's door (an opening: a ruin leaves its leaves out) */
    storeyOf: s => (s === 'W0.substrate' || s === 'F.entry' || s === 'F.emblem') ? 0 : null,
    roofy: s => /^R0\./.test(s) || s === 'F.banner',
    opening: (p, s) => s === 'F.entry',
    /* a worn house has taken its breacan banners in */
    worn: { shut: { 'banner-breacan': 'banner-none' } }
  },
  layout: {
    slotFrame: (slot, H) => {
      const F = H.frame, z0 = F.zOff, py = F.plinthY, wh = F.wallH, r = drum(F), W = r ? 2 * F.R : F.w, D = r ? 2 * F.R : F.d, p = H.slots[slot];
      const gX = !r && dual(H) ? -1.35 : 0;
      if (slot === 'W0.substrate') return { o: [0, py, z0], ry: 0, w: W, h: wh, d: D, storey: 0 };
      if (slot === 'R0.roof') return { o: [0, py + wh, z0], ry: 0, w: W, h: F.roofH, d: D };
      /* the portals: the drum's door is cut in vrHollowDrum (doorW 2.45); the box's Giant portal (2.55) and the freedman's (1.35) */
      if (slot === 'F.entry') {
        if (r || !dual(H)) return { o: [0, py, z0 + half(F)], ry: 0, w: 2.55, h: F.giantDoorH, d: .6, storey: 0, face: 'F' };
        return { o: [.3, py, z0 + F.d / 2], ry: 0, w: 5.85, h: F.giantDoorH, d: .6, storey: 0, face: 'F' };
      }
      /* the torc boss over the Giant portal (only the box branch draws an emblem) */
      if (slot === 'F.emblem') return { o: [gX, py + F.giantDoorH + .76, z0 + half(F) + .1], ry: 0, w: .76, h: .76, d: .1, storey: 0, face: 'F' };
      /* the eave banners: two at +-0.52 rad on the drum, at +-0.4 w on the box's front */
      if (slot === 'F.banner') {
        if (r) return { o: [0, py + wh - 2.5, z0 + Math.cos(.52) * (F.R + .18)], ry: 0, w: 2 * Math.sin(.52) * (F.R + .18) + .96, h: 2.15, d: .1, face: 'F' };
        return { o: [0, py + wh - 2.5, z0 + F.d / 2 + .12], ry: 0, w: F.w * .8 + .96, h: 2.15, d: .1, face: 'F' };
      }
      /* the yard's oath stele right of the stair (the box branch draws only the stele) */
      if (slot === 'Y.yard') return { o: [(r ? F.R : F.w) * .4, 0, z0 + half(F) + 1.65], ry: 0, w: .8, h: 3.15, d: .8 };
      return null;
    },
    boxes: H => { const F = H.frame, r = drum(F); return [{ id: 'plinth', frame: { o: [0, 0, F.zOff], w: r ? 2 * F.R : F.w, h: F.plinthY, d: r ? 2 * F.R : F.d } }]; }
  },
  /* P5: every interior checks sound (a body's flat programme is one storey: KMODHOUSE.ix.storeysOfProgram) */
  p5: {},
  materials: {
    file: 'kits/vrivolci/materials.json',
    /* one palette (VRMOD's style has no palette key): the drawer's mk names (src/40-vr-kit.js vrHybridWall courses: basalt and
       rubble below, rammed / fret / daub / wicker / cork between, cedar headers; src/54m vrModRoofMk). The roof part picks its
       own family (slate-rille slate, turf-basalt turf): one family a role cannot say that, so the palette names the commonest
       (P9's model: report) */
    palettes: { default: { stone: 'basalt', wall: 'daub', timber: 'cedar', roof: 'thatch', metal: 'bronze', cloth: 'tartan' } },
    infer: (id, P) => {
      if (!(P.tris > 0)) return null;
      if (P.slot === 'emblem') return id === 'emblem-torc' ? ['metal'] : ['stone'];
      if (P.slot === 'yard') return id === 'yard-brazier' ? ['metal'] : ['stone'];
      return ({ roof: ['roof'], substrate: ['stone', 'wall', 'timber'], entry: ['stone', 'timber'], banner: ['cloth'] })[P.slot];
    }
  },
  skip: {
    P10: 'VRMOD has no facade grammar (no <face>.<storey>.<bay> slots): the openings are fixed by the drawer (vrHollowBox front/back/side ops), not slots',
    P11: 'Vrivolci drums and terrace halls carry conical or gable roofs, no deck for a house (stacking is for the pueblo and shell kits)'
  }
};
