/* ================================================================= WARDEN CLIFF: modular builder & defs (88r, PLAN-MODULAR-HOUSES.md)
   [draw]: wdmodDraw(H, o) builds a hollow, furnished South Rim Warden cliff-pueblo across ledge, alcove, civic, and
   world-riser (cliffDrawn: false) modes; registers all rooms, forecourt features, and furniture in core/tags. */
function wdmodDraw(H, o) {
  o = o || {};
  const built = WDMOD.planOf(H, o), P = built.plan, St = built.site;
  const ox = St.off[0], oz = St.off[1];
  const S = {
    cells: 0, rooms: 0, doors: 0, windows: 0, hatches: 0, ladders: 0,
    vigas: 0, beds: 0, furnished: 0, kiva: 0, octagons: 0, stilts: 0, chaitya: 0, gavaksas: 0
  };
  if (typeof CURREC !== 'undefined' && CURREC) CURREC.wdmod = H;

  if (!PLACE_DRY && typeof CURREC !== 'undefined' && CURREC && CURREC.tid && typeof SVTAGS !== 'undefined' && SVTAGS) {
    const M = CM.clone();
    const at = (x, y, z) => {
      const v = new THREE.Vector3(x + ox, y, z + oz).applyMatrix4(M);
      return [+v.x.toFixed(4), +v.y.toFixed(4), +v.z.toFixed(4)];
    };
    const r = KPUEBLO.register(P, SVTAGS, { parent: CURREC.tid, culture: 'warden', at, ry: CURREC.ry, name: CURREC.name, frag: KIT.frag });
    wdSet('registered', r.count);
  }

  const roomsByCell = {};
  for (const rm of P.rooms) (roomsByCell[rm.cell] || (roomsByCell[rm.cell] = [])).push(rm);

  W(ox, 0, oz, 0, () => {
    /* Ledge floor & backing cliff beds stay solid in cutaway; overhang roof peels away with cutAt */
    WDMOD_DRAW.noCut(() => {
      const lx0 = St.cliff ? St.cliff.x0 : St.x0, lx1 = St.cliff ? St.cliff.x1 : St.x1;
      const lz0 = St.cliff ? St.back - 3.8 : St.back - 0.3;
      box('cliff', (lx0 + lx1) / 2, -0.28, (lz0 + St.lip + 0.5) / 2, lx1 - lx0, 0.30, St.lip + 0.5 - lz0, wdPal('cliffD'));
      if (St.cliff) {
        const C = St.cliff;
        S.beds += wdBeds(C, C.x0, C.x1, St.back - 3.8, St.back, 0, C.y1);
        S.beds += wdBeds(C, C.x0, St.x0, St.back, St.lip - 1.4, 0, St.yB) + wdBeds(C, St.x1, C.x1, St.back, St.lip - 1.4, 0, St.yB);
      }
      /* Low lip parapet with central path gap */
      const zw = St.lip + 0.3, gp = 1.5;
      if (-St.x0 - gp / 2 > 0.4) box('sand', (St.x0 - gp / 2) / 2, 0, zw, -St.x0 - gp / 2, 0.58, 0.36, wdPal('sand'));
      if (St.x1 - gp / 2 > 0.4) box('sand', (St.x1 + gp / 2) / 2, 0, zw, St.x1 - gp / 2, 0.58, 0.36, wdPal('sand'));
    });

    WDMOD_DRAW.cutAt(0, -0.1, 0, () => {
      if (St.cliff) {
        const C = St.cliff;
        let top = 0;
        St.roof.forEach((R, j) => {
          box('cliff', (C.x0 + C.x1) / 2 + R.set, R.y0, (R.z0 + R.z1) / 2, C.x1 - C.x0, R.y1 - R.y0, R.z1 - R.z0, wdPal(j % 2 ? 'cliffD' : 'cliff'));
          top = Math.max(top, R.y1); S.beds++;
        });
        S.beds += wdBeds(C, C.x0, C.x1, St.back, St.back + 3.2, top, C.y1);
      }
      for (const c of P.cells) WDMOD_DRAW.drawCell(H, P, c, roomsByCell[c.id] || [], S);
      for (const r of P.rooms) if (r.face) WDMOD_DRAW.drawOpening(H, P, r, S);
      for (const Ht of P.hatches) WDMOD_DRAW.drawHatch(P, Ht, S);
      for (const L of P.ladders) wdLadder(L, S);
      /* Walkable stepped sandstone & cedar cliff-terrace stair climbing from forecourt ledge to 2F terrace */
      {
        const stH = P.storey + 0.11, stN = 12, stW = 1.05, stTr = 0.27, stRs = stH / stN;
        const stX = P.bounds.x0 - 0.72, stZ0 = P.bounds.z1 + 0.40;
        for (let i = 0; i < stN; i++) {
          const sy = (i + 1) * stRs, sz = stZ0 - (i + 0.5) * stTr;
          box('sand', stX, 0, sz, stW, sy, stTr + 0.02, wdPal('sand'));
        }
        /* Top landing slab bridging cleanly onto the 2F terrace + sloped cedar stringers */
        const topZ = stZ0 - stN * stTr - 0.45;
        box('sand', stX + 0.25, stH - 0.16, topZ, stW + 0.55, 0.16, 0.92, wdPal('sand'));
        for (const sx of [-stW * 0.5 - 0.08, stW * 0.5 + 0.08]) {
          beam('pole', [stX + sx, 0.10, stZ0], [stX + sx, stH + 0.10, stZ0 - stN * stTr], 0.16, wdPal('pole'), false);
        }
      }
      WDMOD_DRAW.drawSideChaitya(St.chaitya, S);
      for (const gv of St.gavaksas) { wdGav(gv.x, gv.y, gv.z, gv.s); S.gavaksas++; }
      if (St.kiva) {
        const K = kmKivaRec({ radius: St.kiva.rad, wall_h: St.kiva.wallH });
        W(St.kiva.x, 0, St.kiva.z, 0, () => { kmKiva(K, WD_KIVA_KEYS); S.kiva++; });
      }
      WDMOD_DRAW.drawMiniOctagon(St.octagon, S);
    });
    WDMOD_DRAW.drawForeGallery(St.gallery, S);

    /* Furnish hollow cliff rooms */
    if (typeof FURNISH === 'function') {
      for (const fp of (P.furniture || [])) {
        FURNISH(fp.key, fp.x, fp.y, fp.z, fp.ry, { v: fp.v | 0 });
        S.furnished++;
      }
    }

    /* Dress: hoist baskets or Mist-tea drying trays on forecourt ledge */
    const hasDress = d => H.slots['D.0'] === d || H.slots['D.1'] === d;
    if (hasDress('dressBaskets')) {
      box('pole', St.x0 + 1.2, 0, P.bounds.z1 + 1.1, 0.72, 0.68, 0.72, wdPal('wicker'));
      cyl('rope', St.x0 + 2.1, 0, P.bounds.z1 + 1.1, 0.34, 0.24, wdPal('rope'), 8);
    }
    if (hasDress('dressTeaRack')) {
      W(St.x1 - 1.6, 0, P.bounds.z1 + 1.2, 0, () => {
        for (const sx of [-0.7, 0.7]) pole('pole', [sx, 0, 0], [sx, 1.45, 0], 0.045, wdPal('pole'), 5);
        for (const ty of [0.55, 1.05]) box('plank', 0, ty, 0, 1.5, 0.05, 0.65, wdPal('wicker'));
      });
    }

    door(0, 0, St.lip + 0.5, 0, 1.4, 2.1);
  });

  wdSet('plan', P.id); wdSet('standing', H.wealth); wdSet('eave', H.slots['R.eave']);
  wdSet('cliffDrawn', !!St.cliffDrawn); wdSet('pop', P.census.pop);
  for (const k in S) wdSet(k, S[k]);
  return S;
}

(function () {
  if (typeof defBuilding !== 'function') return;
  function defMod(key, name, standing, seedBase, cliffDrawn, w, d, h, budget, wealthTag) {
    defBuilding({
      key, name, seed: seedBase, cut: true, w, d, h, budget,
      tags: { types: ['dwelling-multi'], wealth: wealthTag, style: 'warden', role: 'dwelling' },
      note: 'Modular hollow South Rim Warden cliff-pueblo (' + standing + (cliffDrawn ? ', overhang alcove' : ', world-riser block') + ') on WDMOD + KPUEBLO',
      build(o) {
        o = o || {};
        const v = o.v | 0;
        const seed = o.seed != null ? o.seed : (typeof KMODHOUSE !== 'undefined' && KMODHOUSE.seedFor ? KMODHOUSE.seedFor(seedBase, v, 0) : KRAND.hash(seedBase, v, 0));
        const H = WDMOD.house({ standing: o.standing || standing, seed, cliffDrawn: o.cliffDrawn == null ? cliffDrawn : !!o.cliffDrawn, cliff: o.cliff, id: key + '#' + v });
        wdmodDraw(H, o);
      }
    });
  }
  defMod('wd-mod-ledge', 'Modular Warden ledge & gallery dwelling', 'ledge', 9911, true, 30, 22, 22, 85000, 'poor');
  defMod('wd-mod-alcove', 'Modular Warden overhang cliff-pueblo', 'alcove', 9912, true, 38, 30, 24, 145000, 'middle');
  defMod('wd-mod-civic', 'Modular Warden civic bridgehead compound', 'civic', 9913, true, 44, 34, 27, 210000, 'rich');
  defMod('wd-mod-riser', 'Modular Warden world-riser pueblo (cliff-free)', 'alcove', 9914, false, 34, 26, 16, 120000, 'middle');
})();
