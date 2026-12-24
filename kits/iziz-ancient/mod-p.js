/* Ancient Iziz's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/88p IZANC_MOD) is unchanged. Worked example: kits/qiblai/mod-p.js. */
'use strict';
const REC = () => require('./src/88p-anc-mod-record.js');   /* lazily: the same module kit-p.js loads as the engine */
/* IZANC_MOD's slots are whole-building choices on a lathe/sweep massing (src/88r ancmDraw): the crown on the shaft's top, the
   fenestration over the shaft, the lobby portal on the hollow core's front (ancmHollowCore: the record's interiorFootprint), the
   lifecycle dress over the whole house */
function slotFrame(slot, H) {
  const F = H.frame;
  if (slot === 'F.crown') return { o: [0, F.plinth + F.shaftH, 0], ry: 0, w: F.W, h: Math.max(1, F.crownH), d: F.D };
  if (slot === 'glaze.0') return { o: [0, F.plinth, 0], ry: 0, w: F.W, h: F.shaftH, d: F.D, storey: 0 };
  if (slot === 'door.0') { const fp = REC().interiorFootprint(F); return { o: [fp.cx, F.plinth, fp.cz + fp.d / 2], ry: 0, w: fp.w * .68, h: 3.3, d: .4, storey: 0, face: 'F' }; }
  if (slot === 'dress.0') return { o: [0, 0, 0], ry: 0, w: F.W + 1.2, h: F.height, d: F.D + 1.2 };
  return null;
}
module.exports = {
  id: 'iziz-ancient', global: 'IZANC_MOD', record: 'kits/iziz-ancient/src/88p-anc-mod-record.js',
  /* tests/test-modular-interiors.js plans IZANC_MOD's hollow lobby on iziz + iziz-ancient; src/88r ancmEnsureFit sets the fit hook */
  ix: { sets: ['iziz', 'iziz-ancient'] },
  menu: 'kits/iziz-ancient/mod-record.json',
  p1: { towns: [] /* no town places anc_mod_* yet (grep settlements/: none); a town adopts lotPick in its own stage */ },
  states: {
    /* the crown is the roof; the fenestration, portal and dress stand on the ground (their slots read storey 0). P6's ruin is a
       layer over the record's own lifecycle mode (style.mode, which the drawer cuts and rusts the shell by): a P6 ruin of a
       'rehab' tower takes its crown and opens its lobby to the sky, the jagged break stays the mode's */
    roofy: s => s === 'F.crown',
    /* worn: the settlers' tarps, awnings and planters come down */
    worn: { drop: ['dress.'] }
  },
  layout: {
    slotFrame,
    boxes: H => { const F = H.frame; return [{ id: 'plinth', frame: { o: [0, 0, 0], w: F.W, h: F.plinth, d: F.D } }, { id: 'shaft', frame: { o: [0, F.plinth, 0], w: F.W, h: F.shaftH, d: F.D } }]; },
    material: (part, slot, H) => H.style.shell_palette
  },
  p5: {},
  materials: {
    /* Ancient Iziz has no materials.json: it draws in the Iziz Vernacular sheet's MAT (kits/ancients 77z tsand: the shell and
       trim on TEX.panel, the Ancient white panel, or TEX.concrete for brut_sandstone; vWood, MAT.tarp, vCorr, vStone) */
    file: 'kits/iziz-vernacular/materials.json',
    /* the palette is the record's style.shell_palette (not palette / wash / pal, which 64-modhouse-layout's paletteOf reads) */
    paletteOf: H => H.style.shell_palette,
    palettes: (() => {
      const base = { wall: 'white', trim: 'white', timber: 'wood', cloth: 'tarp', metal: 'corrugate', stone: 'stone' };
      return { ceramic_white: base, warm_sand: base, saffron_panel: base, ochre_gold: base, brut_sandstone: Object.assign({}, base, { wall: 'concrete' }) };
    })(),
    infer: (id, P) => ({
      crown: ['wall', 'trim'], glaze: ['trim'],                       /* the mullions are the trim; the panes are glass (core/door) */
      door: { portal_rehab_timber: ['timber', 'cloth'], portal_rehab_corr: ['metal', 'timber'], portal_intact_arch: ['wall'], portal_ruin_breach: ['wall', 'stone'] }[id],
      dress: { dress_rehab_tarps: ['cloth', 'timber'], dress_rehab_awning_garden: ['cloth', 'metal'], dress_tripod_market: ['cloth', 'timber'],
        dress_reclaim_camp: ['metal', 'cloth', 'timber'], dress_reclaim_brazier: ['metal', 'cloth'], dress_intact_luminary: ['trim'], dress_ruin_talus_vines: ['stone'] }[id]
    })[P.slot] || null
  },
  skip: {
    P10: 'no facade grammar: the towers are lathe and sweep massings whose slots are whole-building choices (F.crown, glaze.0, door.0, dress.0), no <face>.<storey>.<bay> slot to clear',
    P11: 'the terraces are narrow rings (stepped_trays\' trays 2-3 m wide, telescoping_setback\'s setbacks) and every roof carries its locked crown; the hollow interior is the lobby only: nothing hosts a house'
  }
};
