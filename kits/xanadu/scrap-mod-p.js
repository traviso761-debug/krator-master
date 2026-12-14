/* Scrap Xanadu's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-scrap-mod-p.js runs
   it). Node only: no page loads this file, and the record (extra/88s XSMOD) and its drawer (extra/88u) are unchanged. */
'use strict';
/* 72-xa-helpers xnBatterK (XSMOD.batK is the same function): the battered whitewash ground storey's top-to-base ratio */
const batK = (w, h, d) => { const want = 1 - 2 * h * .088 / Math.min(w, d); return want > .94 ? .96 : want > .89 ? .92 : want > .83 ? .86 : .8; };
/* 88u xsmodDraw's stList for a box: the storeys as it draws them (poor: plain sheet boxes; middle and rich: the battered ground
   storey, then the panel storeys on its top, the stepback's upper block flush with the back wall) */
function storeys(H, B) {
  const out = [];
  if (H.wealth === 'poor') { for (let s = 0; s < B.storeys; s++) out.push({ cx: B.cx, cz: B.cz, y: B.y + (s ? B.hs[0] : 0), h: B.hs[s], w: B.W, d: B.D, k: 1 }); return out; }
  const k0 = B.flat ? 1 : batK(B.W, B.hs[0], B.D);
  out.push({ cx: B.cx, cz: B.cz, y: B.y, h: B.hs[0], w: B.W, d: B.D, k: k0 });
  const wu0 = B.flat ? B.W - .12 : B.W * k0 - .2, du0 = B.flat ? B.D - .12 : B.D * k0 - .2;
  let y = B.y + B.hs[0], curD = du0, curCz = B.cz;
  for (let s = 1; s < B.storeys; s++) {
    if (s === 1 && B.stepDepth) { const sd = Math.min(B.stepDepth, du0 - .6); curD = sd; curCz = B.cz - du0 / 2 + sd / 2; }
    out.push({ cx: B.cx, cz: curCz, y, h: B.hs[s], w: wu0, d: curD, k: 1 }); y += B.hs[s];
  }
  return out;
}
const top = (H, B) => { const L = storeys(H, B), t = L[L.length - 1]; return { cx: t.cx, cz: t.cz, w: t.w, d: t.d, y: t.y + t.h }; };
/* a tank's wall point at angle a (88u: [cx + sin a * r, cz + cos a * r]) */
const onTank = (T, a) => [T.cx + Math.sin(a) * T.r, T.cz + Math.cos(a) * T.r];
module.exports = {
  id: 'xanadu-scrap', global: 'XSMOD', record: 'kits/xanadu/extra/88s-xs-mod-record.js',
  /* tests/test-scrap-modular-interiors.js plans with ['xanadu', 'xanadu-scrap']; xanadu-scrap first: kit-p hands kit_rooms.py the
     first set only, and that set registers the tank rooms' kinds (xs_drum, xs_bunk) */
  ix: { sets: ['xanadu-scrap', 'xanadu'] },
  menu: 'kits/xanadu/scrap-mod-record.json',
  p1: { towns: [{ town: 'kits/ancients strongbow-today, theodiga-today', status: 'not migrated', why: 'settlements/xanadu/PLAN-MODULAR-CITIES.md MC6 swaps their scrap street pools to xa_scrap_mod_* (no town places them yet; xanadu-scrap.html is the kit sheet); a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* the slot grammar <face>.<storey>.<n> over the main block (F, E, W), the wings (L, R) and the tanks (T, T1); an awning
       F.awn.<bay> on the ground; F.roof and top.0 the roof */
    storeyOf: s => { const m = /^(?:[FEWLR]|T1?)\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : /^F\.awn\.\d+$/.test(s) ? 0 : null; },
    roofy: s => s === 'F.roof' || /^top\.\d+$/.test(s),
    /* a worn house loses its awning (the tarp, hood or bulb strand); scrap windows have no shuttered sibling */
    worn: { drop: ['F.awn.'] }
  },
  layout: {
    slotFrame: (slot, H) => {
      const F = H.frame, B0 = F.boxes[0], T0 = F.tanks.find(t => !t.turret), q = slot.split('.');
      if (slot === 'F.roof') {
        if (B0) { const R = top(H, B0); return { o: [R.cx, R.y, R.cz], ry: 0, w: R.w, h: .32, d: R.d }; }
        return { o: [T0.cx, T0.y + T0.h, T0.cz], ry: 0, w: 2 * T0.r, h: .6, d: 2 * T0.r };
      }
      if (slot === 'top.0') {
        /* 88u topSpot: on the first box's roof (the wheel crest at its front), else on the first tank's cap */
        if (B0) { const R = top(H, B0), z = H.slots[slot] === 'wheel_crest' ? B0.cz + B0.D / 2 - .15 : R.cz;
          return { o: [R.cx, R.y + .32, z], ry: 0, w: Math.min(R.w, R.d) * .56, h: 2, d: Math.min(R.w, R.d) * .56 }; }
        return { o: [T0.cx, T0.y + T0.h, T0.cz], ry: 0, w: T0.r * .9, h: 2, d: T0.r * .9 };
      }
      if (q[0] === 'T' || q[0] === 'T1') {
        /* 88u: the door on the tank's doorA, the windows at doorA +- 1.05 (slots .1 and .2) */
        const T = F.tanks.filter(t => !t.turret)[q[0] === 'T' ? 0 : 1], n = +q[2], a = (T.doorA || 0) + (n === 1 ? 1.05 : n === 2 ? -1.05 : 0), p = onTank(T, a);
        return { o: [p[0], T.y, p[1]], ry: a, w: n ? 1.4 : 1.8, h: Math.min(T.h, 2.4), d: .3, storey: 0, face: q[0] };
      }
      if (q[0] === 'L' || q[0] === 'R') {
        /* the wing's own door: its doorFace side (the court wings) or its front; a wing that is the only box (tank + wing) the
           same; R.0.0 on the right wing's west face */
        const B = q[0] === 'R' ? F.boxes[2] : (F.boxes[1] || B0), df = q[0] === 'R' ? 'W' : B.doorFace;
        const x = df === 'E' ? B.cx + B.W / 2 : df === 'W' ? B.cx - B.W / 2 : B.cx, z = df ? B.cz : B.cz + B.D / 2, ry = df === 'E' ? Math.PI / 2 : df === 'W' ? -Math.PI / 2 : 0;
        return { o: [x, B.y, z], ry, w: Math.min(B.W, B.D) * .6, h: B.hs[+q[1]] || B.hs[0], d: .3, storey: +q[1], face: q[0] };
      }
      if (q[1] === 'awn') {
        if (!B0) { const p = onTank(T0, T0.doorA || 0); return { o: [p[0], T0.y + 2.2, p[1]], ry: T0.doorA || 0, w: 2.4, h: .3, d: 1.2 }; }
        const st = storeys(H, B0)[0], bw = B0.W / B0.bays;
        return { o: [st.cx - B0.W / 2 + bw * (+q[2] + .5), st.y + 2.2, st.cz + st.d / 2 + .5], ry: 0, w: bw * .9, h: .3, d: 1.0, storey: 0, face: 'F' };
      }
      if (!/^[FEW]$/.test(q[0]) || !B0) return null;
      /* 88u "Draw face & tank slots": the bay on its storey's battered face (the batter taken at .45 of the storey) */
      const s = +q[1], b = +q[2], st = storeys(H, B0)[s]; if (!st) return null;
      const f = 1 - (1 - st.k) * .45;
      if (q[0] === 'F') { const wt = st.w * f, bws = wt / B0.bays;
        return { o: [st.cx - wt / 2 + bws * (b + .5), st.y, st.cz + (s === 0 ? st.d * f / 2 : st.d / 2)], ry: 0, w: bws * .9, h: st.h, d: .3, storey: s, face: 'F' }; }
      const sd = q[0] === 'E' ? 1 : -1;
      return { o: [st.cx + sd * st.w * f / 2, st.y, st.cz], ry: sd * Math.PI / 2, w: Math.min(2.8, st.d * .5), h: st.h, d: .3, storey: s, face: q[0] };
    },
    boxes: H => { const F = H.frame, out = [];
      for (const B of F.boxes) { out.push({ id: B.id + '.plinth', frame: { o: [B.cx, 0, B.cz], w: B.W, h: B.y, d: B.D } });
        storeys(H, B).forEach((st, s) => out.push({ id: B.id + '.storey.' + s, frame: { o: [st.cx, st.y, st.cz], w: st.w, h: st.h, d: st.d } })); }
      for (const T of F.tanks) out.push({ id: 'tank.' + T.id, frame: { o: [T.cx, T.y, T.cz], w: 2 * T.r, h: T.h, d: 2 * T.r } });
      return out; }
  },
  p5: {
    /* each finding below plans with no warning and every room reached (the kit's interiors test plans clean; P5's planner
       check here too), so it is the kit's reading of its programme, kept; each is named narrowly:
       1. a middle house of three storeys with no shop or workshop takes 88s interior's two-storey programme
          ([['living', 'kitchen'], ['bedroom', 'store']]): kits/interiors 46-planner resolveProgram gives a storey past the
          list the top storey's list (program[min(k, length - 1)]), so the third storey is bedroom and store again;
       2. the poor tank house's wing (a 3.5-4.1 m box beside the drum) asks for ['cottage', 'store'] in 11-12 m2: the planner
          keeps the cottage (the tank is the home: xs_drum) and leaves the store out */
    known: (m, H) => {
      const k = /^(\S+): (?:2 storeys of programme for 3 levels|storey 0 holds 2 rooms in [\d.]+ m2)$/.exec(m); if (!k) return false;
      const B = ((H.interior && H.interior.bodies) || []).find(b => b.id === k[1]); if (!B) return false;
      if (/levels$/.test(m)) return H.wealth === 'middle' && B.id === 'main' && B.program.length === 2 && B.levels.length === 3;
      return H.wealth === 'poor' && H.frame.kind === 'tank' && B.id === 'wing' && B.program.join() === 'cottage,store';
    }
  },
  materials: {
    /* Xanadu's families (kits/xanadu/materials.json): the scrap items draw with core/materials' MATs (87s-xs-mat.js) */
    file: 'kits/xanadu/materials.json',
    /* one palette (XSMOD's style has no palette key: skin and pat are items and tints): the Ancient shell panels xsShellB /
       xsPanel / domes / drums MAT.white -> white, the board doors and frames vWood -> wood, the poor roofs' earth xEarthB ->
       xEarth, the shop and portal flights vStone -> stone, the tarps vClothB -> cloth; the reclaimed bronze bands, rings,
       finials, wheels and lanterns, and the dressed girders and cables, draw MAT.xsBronze / xsSteel / xsCable (87s), procedural
       with no materials.json family: 'xsBronze' names the gap (notes p9-xanadu-scrap.md) */
    palettes: { default: { wall: 'white', timber: 'wood', roof: 'xEarth', stone: 'stone', cloth: 'cloth', metal: 'xsBronze' } },
    /* the gaps the library answers, no prompt owed: MAT.xsBronze (and the girders' xsSteel, the cables' xsCable): an xsBronze family on metal.bronze.cast; metal.painted.chipped or metal.steel.brushed for the girders (a family to add and bind; the notes in core/modhouse README) */
    wire: { 'xanadu-scrap:default.metal': 'metal.bronze.cast' },
    infer: (id, P) => ({
      board_door: ['timber'], pointed_bottle_door: ['timber'], poor_workshop: ['wall', 'timber', 'metal'], panel_door: ['metal'],
      girder_porch: ['wall', 'metal'], salvage_shop: ['wall', 'metal', 'stone'], artisan_workshop: ['wall', 'metal', 'stone'], girder_portal: ['metal', 'stone'],
      porthole: ['metal'], board_win: ['timber'], bottle_arc_win: ['timber'], cholet_win: ['metal'], pointed_win: ['metal'], lit_jali_win: ['metal'],
      glaze_bay: ['wall', 'metal'], cable_balcony: ['wall', 'metal'],
      tarp_parapet: ['roof', 'timber'], glint_cap: ['wall', 'metal'], panel_coping: ['wall'], cable_terrace: ['wall', 'metal'], bronze_cornice: ['wall', 'metal'],
      rain_dish: ['wall', 'metal'], glint_turret: ['wall', 'metal'], lattice_mast: ['metal'], glass_lantern: ['metal'], verd_lantern: ['metal'],
      girder_pavilion: ['wall', 'metal'], wheel_crest: ['metal'],
      ordered_tarp: ['cloth', 'timber'], panel_hood: ['wall', 'metal'], bulb_strand: ['metal']
    })[id] || null
  },
  /* a door's porch, portal, shop or workshop bay stands in front of the house, not over the street */
  facade: { parts: (id, P) => P.slot !== 'door' },
  skip: {
    P11: 'Scrap roofs are copings, cable terraces and tank caps with a lantern or mast, not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
