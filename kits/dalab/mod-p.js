/* Dalab's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p DMOD), its parts (88q) and its drawer (88r) are unchanged.
   Modelled on kits/qiblai/mod-p.js. */
'use strict';
/* the drawer's slot context (extra/88r dmodDraw): the lot centred on the origin, +z the front. Box frames (row, stack, hall,
   court, platform) put their face slots F.<storey>.<bay> on the main box's front, bay b at x = cx - W/2 + bw (b + 0.5), storey
   0 from the box's floor (y), storey 1 from y + h; drum frames put R.0.<sector> round the main drum at ry = sector / sectors
   turns (dnOnRing: [cx + r sin a, cz + r cos a]), and a cluster's wing door W.0.0 and window W.0.2 on the wing drum. */
const ring = (D, a) => [D.cx + D.r * Math.sin(a), D.cz + D.r * Math.cos(a)];
const topOf = (B, F) => B.y + B.h + (F.storeys > 1 ? (B.h1 ?? 2.7) : 0);
/* the roof's rise over the eaves, as dmodDrumRoof / dmodBoxRoof draw it */
const drumRise = (D, roof) => roof === 'turf_dome' ? D.r * .68 : roof === 'thatch_tier' ? D.r * 1.02 * 1.12 : D.r * 1.02;
const boxRise = roof => ({ flat_terrace: .55, stepped_pyr: 2.4, turf_dome: .97 })[roof] || 1.85;
function apex(H) {
  const F = H.frame, roof = H.slots['R.roof'];
  let y = 4.5;
  for (const D of F.drums) y = Math.max(y, D.y + D.h + drumRise(D, D.id === 'main' ? roof : 'tile_cone'));
  for (const B of F.boxes) y = Math.max(y, topOf(B, F) + boxRise(roof));
  return y;
}
/* how far each porch stands out of the wall (88q: its floor slab's outer edge) */
const PORCH = { reed_shade: 1.42, hide_awning: 1.42, timber_porch: 1.65, thracian_prostas: 1.65, stone_portico: 1.85 };
module.exports = {
  id: 'dalab', global: 'DMOD', record: 'kits/dalab/extra/88p-dalab-mod-record.js',
  /* DMOD's interior is a kits/interiors item of the dalab set (tests/test-modular-interiors.js plans it so) */
  ix: { sets: ['dalab'] },
  menu: 'kits/dalab/mod-record.json',
  p1: { towns: [
    { town: 'settlements/blakhed (src/69bn-bk-town.js, 69bo-bk-ring.js)', status: 'not migrated',
      why: 'it places dalab_mod_* by hand with seeds of its own (88101-88105, 88201), not menu entries: a town adopts lotPick in its own stage, its layout held equal' },
    { town: 'settlements/dalab (targets/set/89z-rows.js)', status: 'not migrated', why: 'the dalab set sheet shows the defs in rows by v (the drawer\'s own seeding, entries of this menu); not a town\'s lots' }] },
  states: {
    /* the storeys are the face slots' F.<storey>; the drum sectors, the wing's openings, the wall band, the porch and the
       salvage patch stand on the ground; the roof and its crown are the roof; the sun, living and yard features are the
       yard's (no storey: they stand, the footing of the build) */
    storeyOf: s => { const m = /^F\.(\d+)\.\d+$/.exec(s); if (m) return +m[1]; return /^(R\.0\.\d+|W\.0\.\d+|R\.band\.0|R\.porch|patch\.0)$/.test(s) ? 0 : null; },
    roofy: s => s === 'R.roof' || s === 'R.crown',
    /* a worn house has taken its awnings and shades down; a glazed window shows its shutters */
    worn: { shut: (p) => ({ hide_awning: 'porch_none', reed_shade: 'porch_none', glazed_win: 'shutter_win' })[p] || null }
  },
  /* P4's layout, written and held back (skip.P4): it places every slot as dmodDraw does, and on a cluster that puts the wing
     drum's window W.0.2 outside the lot, because the wing drum itself overruns it (a real defect of the record, reported:
     88p frameOf 'cluster' sets cx1 = side (r0 + r1 - 0.55), so |cx1| + r1 reaches 8.35 m on a 13 m poor lot, and needOf clamps
     its w to the lot, so the fitsLot rule never sees it). Rename pendingLayout to layout when the cluster fits its lot. */
  pendingLayout: {
    slotFrame: (slot, H) => {
      const F = H.frame, S = H.style, B = F.boxes[0], D0 = F.drums[0], p = H.slots[slot], L = H.lot;
      let q = /^F\.(\d+)\.(\d+)$/.exec(slot);
      if (q && B) {
        const s = +q[1], b = +q[2], bw = B.W / B.bays;
        return { o: [B.cx - B.W / 2 + bw * (b + .5), s === 0 ? B.y : B.y + B.h, B.cz + B.D / 2], ry: 0, w: bw * .9, h: s === 0 ? B.h : (B.h1 ?? 2.7), d: F.wallT, storey: s, face: 'F' };
      }
      q = /^R\.0\.(\d+)$/.exec(slot);
      if (q && D0) {
        const a = +q[1] / D0.sectors * Math.PI * 2, at = ring(D0, a);
        return { o: [at[0], D0.y, at[1]], ry: a, w: 1.8, h: D0.h, d: F.wallT, storey: 0, face: 'R' };
      }
      if (/^W\.0\.[02]$/.test(slot) && F.drums[1]) {
        const D1 = F.drums[1], dA = D1.cx > 0 ? -Math.PI / 3 : Math.PI / 3, a = slot === 'W.0.0' ? dA : dA + Math.PI * .65, at = ring(D1, a);
        return { o: [at[0], D1.y, at[1]], ry: a, w: slot === 'W.0.0' ? 1.5 : 1.4, h: D1.h, d: F.wallT, storey: 0, face: 'W' };
      }
      if (slot === 'R.roof') {
        if (B && !D0) return { o: [B.cx, topOf(B, F), B.cz], ry: 0, w: B.W + .5, h: boxRise(p), d: B.D + .5 };
        if (B) return { o: [B.cx, topOf(B, F), B.cz], ry: 0, w: B.W + .5, h: boxRise(p), d: B.D + .5 };
        return { o: [D0.cx, D0.y + D0.h, D0.cz], ry: 0, w: 2 * (D0.r + .25), h: drumRise(D0, p), d: 2 * (D0.r + .25) };
      }
      if (slot === 'R.crown') {
        const flatB = B && p && H.slots['R.roof'] === 'flat_terrace';
        const x = B ? (flatB ? B.cx - B.W / 2 + (B.W / B.bays) * (S.doorBay + .5) : B.cx) : D0.cx, z = B ? (flatB ? B.cz + B.D / 2 - .12 : B.cz) : D0.cz;
        /* the three-step crest spans min(4.2, spanW); the finials, discs and poles stand alone */
        if (p === 'zig_crest') return { o: [x, apex(H), z], ry: 0, w: Math.min(4.2, B ? B.W * .7 : 3) + .24, h: 2.4, d: 1.44 };
        return { o: [x, apex(H), z], ry: 0, w: 1.2, h: 2.4, d: .6 };
      }
      if (slot === 'R.band.0') {
        if (B) return { o: [B.cx, B.y, B.cz + B.D / 2], ry: 0, w: B.W, h: B.h, d: .1, storey: 0, face: 'F' };
        return { o: [D0.cx, D0.y, D0.cz + D0.r], ry: 0, w: 2 * D0.r, h: D0.h, d: .1, storey: 0, face: 'R' };
      }
      if (slot === 'R.porch') {
        /* the platform draws its stepped stair at the door instead of the porch (dmodDraw: fn && F.kind !== 'platform') */
        const ext = PORCH[p] || 1.42;
        if (B) { const bw = B.W / B.bays; return { o: [B.cx - B.W / 2 + bw * (S.doorBay + .5), B.y, B.cz + B.D / 2 + ext / 2], ry: 0, w: 3.76, h: 3.4, d: ext, storey: 0, face: 'F' }; }
        return { o: [D0.cx, D0.y, D0.cz + D0.r + ext / 2], ry: 0, w: 3.76, h: 3.4, d: ext, storey: 0, face: 'R' };
      }
      if (slot === 'sun.0') {
        if (p === 'roof_terrace' && B && H.slots['R.roof'] === 'flat_terrace') return { o: [B.cx, topOf(B, F) + .04, B.cz], ry: 0, w: 2.5, h: 2, d: .8 };
        return { o: [-L.w * .24, 0, L.d / 2 - 1.6], ry: 0, w: 3.2, h: 2.4, d: 1.8 };
      }
      if (slot === 'living.0') return { o: [L.w * .24, 0, L.d / 2 - 1.8], ry: 0, w: 3.6, h: 3, d: 1.5 };
      if (slot === 'yard.0') return { o: [L.w * .28, 0, -L.d / 2 + 1.8], ry: 0, w: 1.8, h: 2.4, d: 1.4 };
      if (slot === 'patch.0') {
        if (B) return { o: [B.cx + B.W / 2, B.y + .75, B.cz], ry: Math.PI / 2, w: 1.15, h: .9, d: .05, storey: 0 };
        const at = ring(D0, Math.PI / 2);
        return { o: [at[0], D0.y + .75, at[1]], ry: Math.PI / 2, w: 1.15, h: .9, d: .05, storey: 0 };
      }
      return null;
    },
    boxes: H => { const F = H.frame;
      return F.drums.map(D => ({ id: 'drum.' + D.id, frame: { o: [D.cx, 0, D.cz], w: 2 * D.r, h: D.y + D.h, d: 2 * D.r } }))
        .concat(F.boxes.map(B => ({ id: 'box.' + B.id, frame: { o: [B.cx, 0, B.cz], w: B.W, h: topOf(B, F), d: B.D } }))); }
  },
  /* P5: every interior checks sound (a body's flat programme is one storey: KMODHOUSE.ix.storeysOfProgram) */
  p5: {},
  materials: {
    file: 'settlements/dalab/materials.json',
    /* one palette (DMOD's style has a register, no palette key): the MAT names the drawer's items draw in
       (src/69d-dalab-mat.js kdef: dEarth* dRammed, vStone / dStoneDrum stone, vWood wood, dConeT thatch, dConeCu verdigris,
       dHideBox dHide). The roof part picks its own family (thatch, shingle, dTile, dTurf) and the band its own relief or mural:
       one family a role cannot say that, so the palette names the commonest (P9's model: report). The awnings' cultured hide
       (MAT.dHide) has no family in the kit's materials.json: owed (p9-dalab.md) */
    palettes: { default: { wall: 'dRammed', stone: 'stone', timber: 'wood', roof: 'thatch', metal: 'verdigris', trim: 'dRelief', cloth: 'dHide', ground: 'turf' } },
    infer: (id, P) => {
      if (!(P.tris > 0)) return null;
      if (P.slot === 'porch') return id === 'hide_awning' ? ['cloth', 'timber'] : id === 'reed_shade' ? ['timber'] : id === 'stone_portico' ? ['stone'] : ['stone', 'timber', 'roof'];
      if (P.slot === 'crown') return id === 'pot_finial' ? ['timber', 'wall'] : ['metal', 'timber'];
      if (P.slot === 'sun') return id === 'sun_bench' ? ['wall', 'cloth'] : id === 'sun_loggia' ? ['stone', 'wall', 'timber'] : ['wall', 'timber', 'cloth'];
      /* the living features are pleached trunks, leaf clumps and plant beds (MAT dBarkLiving, dLeaf: P9 has no foliage role;
         they stand on the yard's ground) */
      if (P.slot === 'living') return id === 'glow_garden' ? ['stone', 'ground'] : ['ground'];
      if (P.slot === 'yard') return id === 'eye_board' || id === 'lizard_stall' ? ['stone', 'timber'] : id === 'granary_basket' ? ['stone', 'timber', 'roof'] : ['timber', 'wall'];
      return ({ door: ['timber', 'metal'], window: ['timber'], roof: ['roof', 'stone'], band: ['trim'], patch: ['metal'] })[P.slot];
    }
  },
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P4: 'the layout (pendingLayout) puts a cluster\'s wing window W.0.2 outside its lot: the wing drum overruns the lot (100% of poor clusters, by up to 1.81 m; 52% of middle ones, up to 0.78 m), a record defect needOf\'s clamp hides; reported, layout held back until it is fixed',
    P11: 'Dalab drums, rows and halls host no house on their roofs: the flat terraces carry a sun bench and pergola (sun.0), not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
