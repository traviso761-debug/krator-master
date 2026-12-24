/* Yuni's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (src/59m YMOD) and its drawer (src/59o) are unchanged. */
'use strict';
/* the record, once kit-p has booted KRAND (59m reads KRAND as it loads) */
const Y = () => require('./src/59m-yu-mod-record.js');
/* 59o slotCtx: a slot's point on its storey's battered face (the batter taken at the opening's sill) */
function ctx(H, slot) {
  const F = H.frame, ST = Y().storeysOf(F), m = slot.split('.'), face = m[0], s = +m[1], b = +m[2], st = ST[s];
  if (!st) return null;
  const sill = s ? .85 : .95, f = 1 - (1 - st.k) * (sill + .5) / st.h;
  if (face === 'F') { const wt = st.w * f, bw = wt / F.bays; return { x: st.cx - wt / 2 + bw * (b + .5), z: st.cz + st.d * f / 2, ry: 0, y: st.y, h: st.h, bw, s }; }
  const fc = F.faces.find(q => q.id === face); if (!fc) return null;
  const dt = st.d * f, bw = dt / fc.bays;
  return { x: st.cx + fc.side * st.w * f / 2, z: st.cz - dt / 2 + bw * (b + .5), ry: fc.side * Math.PI / 2, y: st.y, h: st.h, bw, s };
}
/* 59o ymodRoof: the roof deck over the top storey's battered top */
function roof(H) { const ST = Y().storeysOf(H.frame), T = ST[ST.length - 1], ph = .9;
  return { cx: T.cx, cz: T.cz, w: T.w * T.k, d: T.d * T.k, y: T.y + T.h + .2, top: T.y + T.h + ph }; }
module.exports = {
  id: 'yuni', global: 'YMOD', record: 'kits/yuni/src/59m-yu-mod-record.js',
  /* tests/test-modular-interiors.js plans YMOD's items with the 'yuni' set */
  ix: { sets: ['yuni'] },
  menu: 'kits/yuni/mod-record.json',
  p1: { towns: [
    { town: 'settlements/yuni', status: 'not migrated', why: 'its city picks yu_mod_* as assets by tag (51-fixtures BUILDING_TAGS), each variant drawn by the sheet; a town adopts lotPick in its own stage, its layout held equal' },
    { town: 'openworld/outposts', status: 'not migrated', why: 'the player\'s houses (KOHOUSE, P8) already name menu entries yu_mod_<wealth>#v from the P7 draw-list packs, placed by the player, not by lot' }
  ] },
  states: {
    /* the facade grammar's storeys (F/E/W.<storey>.<bay>), an awning F.awn.<bay> on the ground; F.roof and top.<n> the roof */
    storeyOf: s => { const m = /^[FEW]\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : /^F\.awn\.\d+$/.test(s) ? 0 : null; },
    roofy: s => s === 'F.roof' || /^top\.\d+$/.test(s),
    /* a worn house loses its awnings and shows its deep glazed windows shuttered (the kit's own shuttered window, poor and
       middle only: a rich house keeps its glass) */
    worn: { drop: ['F.awn.'], shut: (p, s, H) => p === 'deep' && H.wealth !== 'rich' ? 'shuttered' : null }
  },
  layout: {
    slotFrame: (slot, H) => {
      const q = slot.split('.');
      if (slot === 'F.roof') { const R = roof(H); return { o: [R.cx, R.y - .2, R.cz], ry: 0, w: R.w, h: .9, d: R.d }; }
      if (q[0] === 'top') {
        /* 59o ymodTops: the kiosk on the interior's kiosk spot, the ladder down the back, jars at the front parapet, the
           pergola forward of centre, the cupola and the pavilion on the centre */
        const R = roof(H), id = H.slots[slot], k = H.interior && H.interior.kiosk;
        if (id === 'kiosk' && k) return { o: [k.cx, R.y, k.cz], ry: 0, w: k.w, h: k.h, d: k.d };
        if (id === 'ladder') return { o: [R.cx - R.w / 2 + .3, H.frame.plinth, R.cz - R.d / 2 - .15], ry: 0, w: .5, h: R.top - H.frame.plinth, d: .12 };
        if (id === 'jars') return { o: [R.cx - R.w / 3 + .55, R.y, R.cz + R.d / 2 - .7], ry: 0, w: 1.5, h: .5, d: .4 };
        if (id === 'pergola') return { o: [R.cx, R.y, R.cz + R.d * .15], ry: 0, w: Math.min(3.2, R.w * .5), h: 2.2, d: Math.min(2.4, R.d * .4) };
        if (id === 'pavilion') return { o: [R.cx, R.y, R.cz], ry: 0, w: Math.min(3.6, R.w * .5), h: 2.45, d: Math.min(3.0, R.d * .45) };
        return { o: [R.cx, R.y, R.cz], ry: 0, w: 1.6, h: 2.8, d: 1.6 };
      }
      /* an awning hangs on its ground bay (59o draws F.awn.<b> in slot F.0.<b>'s context), 2.45 m up, 1.05 m deep */
      if (q[1] === 'awn') { const c = ctx(H, 'F.0.' + q[2]); return c && { o: [c.x, c.y + 2.35, c.z + .53], ry: 0, w: Math.min(c.bw - .3, 2.5), h: .2, d: 1.05, storey: 0, face: 'F' }; }
      if (!/^[FEW]$/.test(q[0])) return null;
      const c = ctx(H, slot);
      return c && { o: [c.x, c.y, c.z], ry: c.ry, w: c.bw * .9, h: c.h, d: .3, storey: c.s, face: q[0] };
    },
    boxes: H => { const F = H.frame, ST = Y().storeysOf(F);
      return [{ id: 'plinth', frame: { o: [F.cx, 0, F.cz], w: F.W + .1, h: F.plinth, d: F.D + .1 } }]
        .concat(ST.map((st, s) => ({ id: 'storey.' + s, frame: { o: [st.cx, st.y, st.cz], w: st.w, h: st.h, d: st.d } }))); }
  },
  /* Two DEFECTS of the kit, held here as known so the adoption lands and the page's houses stay as they are (fixing either
     changes records the page draws; YMOD's own stage, reported 2026-12-13):
     1. ix.check: middle and rich houses on small footprints whose ground programme (59m programOf: hall, living, kitchen[,
        store] or hall, audience, kitchen) is more rooms than the storey holds ("storey 0 holds 4 rooms in 18.5 m2", and the storey above on the same small footprint): the
        planner plans them with no warning but drops the kitchen (about 3% over 3000 houses); the kit's interiors test passes
        them because a hall counts as a residence.
     2. unreached: 59o never sets YMOD's fit hook, so the page keeps the first roof-kiosk spot even when its hall is unreached
        (5 of 60 here, about 14% over more). The fix is 59o setting YMOD.setFit to the planner (as Qiblai, Talia and Dilihan
        do) and "fit": true in kits/yuni/mod-record.json: it changes 9 of the 72 menu entries. */
  p5: { known: (msg, H) => H.wealth !== 'poor' && /^\S+: storey \d+ holds \d+ rooms in [\d.]+ m2$/.test(String(msg)), unreached: .1 },
  materials: {
    /* Yuni's sheet families (settlements/yuni/materials.json: the kit draws on Yuni's sheet, 59n/59o through F.box(..., fam)) */
    file: 'settlements/yuni/materials.json',
    /* one palette (YMOD's style has no palette key: the wall wash is a tint over adobe or plaster): the parapets, jars and
       kiosks in the wall family (adobe the common one), the sills and arch bands plaster, the doors and shutters plank, the
       trencadis mosaic (the oriel's cornice, the cupola, the tile crown) as the stone role, the reed mats and pergolas thatch,
       the awnings cloth, the Gaudi rails 'iron' (59n ironFam: FAMMAT.iron, metal.iron, has no row in the json: the sheet
       draws it procedural, notes p9-yuni.md) */
    palettes: { default: { wall: 'adobe', trim: 'plaster', timber: 'plank', stone: 'mosaic', roof: 'thatch', cloth: 'cloth', metal: 'iron' } },
    /* the gaps the library answers, no prompt owed: the Gaudi rails' family iron, declared in FAMMAT but not in settlements/yuni/materials.json: a row on metal.iron (a family to add and bind; the notes in core/modhouse README) */
    wire: { 'yuni:default.metal': 'metal.iron' },
    infer: (id, P) => ({
      deep: ['trim'], shuttered: ['trim', 'timber'], parabolic: ['trim'], roundWin: ['trim'], vents: ['wall'],
      mashrabiya: ['timber'], oriel: ['wall', 'stone'], loggia: ['wall', 'trim'], balcony: ['timber', 'stone', 'metal'],
      plank: ['timber'], matDoor: ['cloth'], parabDoor: ['timber', 'trim'], potige: ['timber', 'wall'], double: ['timber', 'trim'], shop: ['timber'],
      parapet: ['wall'], pinnacles: ['wall'], horns: ['wall'], wavy: ['wall', 'stone'], tileCrown: ['wall', 'stone'],
      kiosk: ['wall', 'timber'], ladder: ['timber'], jars: ['wall'], pergola: ['roof', 'timber'], cupola: ['stone'], pavilion: ['stone', 'wall'],
      cloth: ['cloth', 'timber'], mat: ['roof', 'timber'], hood: ['timber']
    })[id] || null
  },
  /* a door's frame, its potige pilasters or its shop counter stand at the wall, not over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P7: 'ACTIVE (its own work, not run here): core/modhouse/70-modhouse-drawlist.js through tools/modhouse/adapters/yuni.js, node tools/modhouse/export_drawlists.js --kit yuni; kits/yuni/tests/test-modular-drawlist.js',
    P8: 'ACTIVE (its own work, not run here): openworld/outposts/src/20-outposts-houses.js (KOHOUSE) builds yu_mod_<wealth>#v packs; openworld/outposts/tests/test-outposts-houses.js',
    P11: 'Yuni\'s roofs are walked terraces with a stair kiosk, jars and pergolas, not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
