/* ================================================================= KIMR: modular pueblo builder & defs (88r, PLAN-MODULAR-HOUSES.md)
   [draw]: kmmodDraw(H, o) builds a hollow, furnished Kimr pueblo across lesser, haws, greidhaws, and plinth-free mesa-bench
   modes; registers all rooms, outworks, crests, and furniture in core/tags; exposes cut: true for instant cutaway inspection. */
function kmmodRegister(H, P, St, T, parent, at, ry, name) {
  const r = KPUEBLO.register(P, T, { parent, culture: 'kimr', at, ry, name, frag: KIT.frag });
  let n = r.count;
  const fx = (kind, nm, x, y, z, size, role, cls) => {
    T.child(parent, { 'class': cls || 'fixture', kind, key: 'km-' + kind, name: name + ': ' + nm, at: at(x, y, z), ry, size, tags: { culture: 'kimr', part: kind, role }, frag: KIT.frag });
    n++;
  };
  const R = St.rock;
  if (R.h > 0.1 || R.drawn === false) {
    fx('rock', R.drawn === false ? 'mesa bench (world rock)' : 'battered chaos-rock plinth', (R.x0 + R.x1) / 2, -R.h, (R.z0 + R.z1) / 2, [R.x1 - R.x0, R.z1 - R.z0, Math.max(0.5, R.h)], 'defence', 'part');
  }
  St.entries.forEach(E => fx('ladder', 'long rock entry ladder (pulled up at night)', E.x, E.y0, E.z, [0.7, 0.4, R.h + 1.8], 'way-in'));
  if (St.round) fx('round-room', 'hollow glyptodont-shell Rawnd', St.round.x, St.round.y, St.round.z, [2 * St.round.r, 2 * St.round.r, St.round.wall + 1.9], 'meeting', 'part');
  if (St.pen) fx('pen', 'stacked mammoth-bone korl pen', (St.pen.x0 + St.pen.x1) / 2, St.pen.y, (St.pen.z0 + St.pen.z1) / 2, [St.pen.x1 - St.pen.x0, St.pen.z1 - St.pen.z0, 1.1], 'livestock', 'part');
  St.dung.forEach(D => fx('dung', 'dung-cake fuel wall', D.x, D.y, D.z, [D.L, 0.4, D.h], 'fuel'));
  St.crest.forEach(C => fx('crest', 'roof crest (' + C.kind + ')', C.x, C.y, C.z, [C.span, 0.6, C.post + 1.2], 'trophy'));
  St.racks.forEach(Rk => fx('rack', 'drying rack', Rk.x, Rk.y, Rk.z, [Rk.L, 0.3, 1.9], 'store'));
  return n;
}

function kmmodDraw(H, o) {
  o = o || {};
  const built = KMMOD.planOf(H, o), P = built.plan, St = built.site;
  const R = St.rock, ox = St.off[0], oz = St.off[1];
  const S = {
    boulders: 0, stones: 0, cells: 0, rooms: 0, vigas: 0, doors: 0, windows: 0,
    hands: 0, hatches: 0, ladders: 0, entries: 0, crest: 0, ribs: 0, racks: 0,
    round: 0, osteoderms: 0, pen: 0, penBones: 0, dung: 0, furnished: 0, kivas: 0, tapuat: 0, cisterns: 0
  };
  if (typeof CURREC !== 'undefined' && CURREC) CURREC.kmmod = H;

  if (!PLACE_DRY && typeof CURREC !== 'undefined' && CURREC && CURREC.tid && typeof SVTAGS !== 'undefined' && SVTAGS) {
    const M = CM.clone();
    const at = (x, y, z) => {
      const v = new THREE.Vector3(x + ox, y + R.h, z + oz).applyMatrix4(M);
      return [+v.x.toFixed(4), +v.y.toFixed(4), +v.z.toFixed(4)];
    };
    kmSet('registered', kmmodRegister(H, P, St, SVTAGS, CURREC.tid, at, CURREC.ry, CURREC.name));
  }

  const roomsByCell = {};
  for (const rm of P.rooms) (roomsByCell[rm.cell] || (roomsByCell[rm.cell] = [])).push(rm);

  W(ox, R.h, oz, 0, () => {
    /* Solid chaos-rock plinth & ground-level bone pen / dung walls stay un-clipped under cutSet */
    if (R.drawn !== false && R.h > 0.1) KMMOD_DRAW.noCut(() => kmRock(P, R, S));
    KMMOD_DRAW.cutAt(0, -0.1, 0, () => {
      for (const c of P.cells) KMMOD_DRAW.drawCell(H, P, c, roomsByCell[c.id] || [], S);
      for (const r of P.rooms) if (r.face) KMMOD_DRAW.drawOpening(H, P, r, S);
      for (const Hd of St.hands) kmHands(P, Hd, S);
      for (const Ht of P.hatches) KMMOD_DRAW.drawHatch(P, Ht, S);
      for (const L of P.ladders) kmLadder(L, S);
      for (const Cr of St.crest) KMMOD_DRAW.drawCrest(Cr, S);
      for (const Rb of St.ribs) kmRibs(Rb, S);
      for (const Rk of St.racks) kmRack(Rk, S);
      for (const Cs of St.cisterns) KMMOD_DRAW.drawCistern(Cs, S);
      for (const Tp of St.tapuat) KMMOD_DRAW.drawTapuat(Tp, S);
      KMMOD_DRAW.drawHerdRow(St.herdRow, S);
      for (const kv of (P.kivas || [])) KMMOD_DRAW.drawPlazaKiva(kv, S);
    });

    /* Furnish every hollow KPUEBLO room from krator-master-furniture-kimr.js */
    if (typeof FURNISH === 'function') {
      const roomById = {};
      for (const rm of P.rooms) roomById[rm.id] = rm;
      for (const fp of (P.furniture || [])) {
        const rm = roomById[fp.room];
        const isWallArt = fp.key === 'kimr_court_tally_hide_frame' || fp.key === 'kimr_common_mural_panel';
        if (isWallArt && rm && typeof FURNISH_WALL === 'function') {
          FURNISH_WALL(fp.key, fp.x, fp.y, fp.z, fp.ry, rm.y0 + rm.h - 0.2, { v: fp.v | 0 });
        } else {
          FURNISH(fp.key, fp.x, fp.y, fp.z, fp.ry, { v: fp.v | 0 });
        }
        S.furnished++;
      }
    }

    for (const E of St.entries) kmEntry(E, R, S);
    if (St.round) KMMOD_DRAW.drawHollowRound(St.round, St.roundFurn, S);
    if (St.pen) KMMOD_DRAW.noCut(() => kmPen(St.pen, S));
    for (const D of St.dung) KMMOD_DRAW.noCut(() => kmDung(D, S));

    /* Way in: foot of west rock ladder when on plinth, else front ground ladder */
    if (St.entries.length) {
      const E0 = St.entries[0];
      door(E0.x, -R.h, E0.z + 0.3, 0, 1.0, 2.0);
    } else if (P.ladders.length) {
      const L0 = P.ladders[0];
      door(L0.x, 0, L0.z + 0.4, 0, 1.0, 2.0);
    } else {
      door(0, 0, P.bounds.z1 + 0.5, 0, 1.0, 2.0);
    }
  });

  kmSet('plan', P.id); kmSet('standing', H.wealth); kmSet('crestKind', H.slots['C.crest']);
  kmSet('plinth', !!R.drawn); kmSet('rockH', R.h); kmSet('pop', P.census.pop);
  kmSet('maskRoom', St.maskRoom); kmSet('potteryRoom', St.potteryRoom);
  for (const k in S) kmSet(k, S[k]);
  return S;
}

(function () {
  if (typeof defBuilding !== 'function') return;
  function defMod(key, name, standing, seedBase, plinth, w, d, h, budget, wealthTag) {
    defBuilding({
      key, name, seed: seedBase, cut: true, w, d, h, budget,
      tags: { types: ['dwelling-multi'], wealth: wealthTag, style: 'pueblo', role: 'dwelling' },
      note: 'Modular hollow Kimr pueblo (' + standing + (plinth ? ', raised chaos-rock plinth' : ', mesa-bench block') + ') on KMMOD + KPUEBLO, furnished with zero-metal Kimr megafauna pieces',
      build(o) {
        o = o || {};
        const v = o.v | 0;
        const seed = o.seed != null ? o.seed : (typeof KMODHOUSE !== 'undefined' && KMODHOUSE.seedFor ? KMODHOUSE.seedFor(seedBase, v, 0) : KRAND.hash(seedBase, v, 0));
        const H = KMMOD.house({ standing: o.standing || standing, seed, plinth: o.plinth == null ? plinth : !!o.plinth, rock: o.rock, id: key + '#' + v });
        kmmodDraw(H, o);
      }
    });
  }
  defMod('km-mod-lesser', 'Modular Kimr knob house (lesser)', 'lesser', 9811, true, 38, 44, 21, 95000, 'poor');
  defMod('km-mod-haws', 'Modular Kimr clan haws (raised rock)', 'haws', 9812, true, 48, 52, 26, 165000, 'middle');
  defMod('km-mod-greidhaws', 'Modular Kimr greidhaws / Hawrog wing', 'greidhaws', 9813, true, 58, 56, 31, 240000, 'rich');
  defMod('km-mod-bench', 'Modular Kimr mesa-bench block (plinth-free)', 'haws', 9814, false, 40, 38, 18, 145000, 'middle');
})();
