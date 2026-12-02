// ================================================================= FURTXA: Crest Iron Works & Cyclopean Tower (Stage F2)
'use strict';

var FX_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 104, RZ = 90;
  const hypot = Math.hypot;

  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 60; i++) {
      const a = (i / 60) * 2 * Math.PI;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.4) + 0.03 * Math.cos(5 * a - 0.3);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const PLAZA = { x: 0, z: 0, hx: 30, hz: 22 };

  const FIXED = [
    { id: 'fx.nuraghe.crest', kind: 'nuraghe', name: 'furtxa', x: -38, z: -30, yaw: 0.45, hx: 10, hz: 10, people: 18 },
    { id: 'fx.shrine.meri', kind: 'shrine', name: 'meri', x: 38, z: -18, yaw: -Math.PI / 2, hx: 6, hz: 7, people: 6 },
    { id: 'fx.forge.0', kind: 'forge', name: 'burdinola', x: -24, z: 36, yaw: 0.0, hx: 11, hz: 9, people: 24 },
    { id: 'fx.forge.1', kind: 'forge', name: 'kutraka', x: 32, z: 34, yaw: Math.PI, hx: 11, hz: 9, people: 24 },
    { id: 'fx.stele.airuna', kind: 'stele', name: 'airuna', x: 0, z: 26, yaw: 0, hx: 2.5, hz: 2.5 },
    { id: 'fx.stele.tumak', kind: 'stele', name: 'tumak', x: -34, z: 6, yaw: Math.PI * 0.5, hx: 2.5, hz: 2.5 },
  ];

  const ROADS = [
    { id: 'fx.road.south', name: 'the iron-tally road south to Airuna', ang: Math.PI * 0.56, from: [-6, PLAZA.hz], to: 'Airuna' },
    { id: 'fx.road.west', name: 'the cliff track west to the painted tombs of Tumak', ang: Math.PI * 0.96, from: [-PLAZA.hx, 0], to: 'Tumak' },
    { id: 'fx.road.ne', name: 'the crest drove road northeast toward Samarfera', ang: -Math.PI * 0.22, from: [PLAZA.hx, -8], to: 'Samarfera' },
  ];

  const HOUSE_NAMES = [
    'furtxa', 'burdinola', 'kutraka', 'xepartata', 'aiturpa',
    'erretpa', 'lurtak', 'siaraka', 'uintara', 'plakuta',
  ];

  const PEOPLE = { ht_baserri_lord: 20, ht_baserri: 14, ht_baserri_small: 9 };
  const VACANT = 0.05;

  const tune = () => ({
    cell: 2.5, rasterHalf: 280, maxSlope: 0.22, exact: true,
    width: { avenue: 7.5, main: 4.5, side: 3.4, alley: 2.8, highway: 7.5, lane: 3.0 },
    lot: { side: 1.5, setback: 1.0, rear: 1.5, inset: 1, step: 3 },
    classes: {
      manor: [['ht_baserri_lord', 0]],
      rich: [['ht_baserri_lord', 0], ['ht_baserri', 0]],
      middle: [['ht_baserri', 0], ['ht_baserri_small', 0], ['ht_baserri_small', 0]],
      poor: [['ht_baserri_small', 0]],
      shop: [['ht_baserri_small', 0]],
      tavern: [['ht_baserri_small', 0]],
      industrial: [['ht_baserri_small', 0]],
      farm: [['ht_baserri_small', 0]],
    },
    fallback: { manor: 'rich', rich: 'middle', middle: 'poor', shop: 'poor', tavern: 'poor', industrial: 'poor', poor: null, farm: null },
    civic: ['ne', 'se', 'nw'].map(q => ({ key: 'ht_baserri_lord', v: 0, near: q })),
    civicSpacing: 28, civicJitter: 10,
    voidMax: 16, voidIters: 6, voidBatch: 4, sideSpacing: 90, sideMax: 42, alleyFrac: 0.12, blindMax: 24, interiorDepth: 4, interiorRounds: 1,
    avenueSnap: 24, ringGap: 6, verge: 1, reach: 220, centre: [0, 0], mapHalf: 280,
    plazaArt: { rich: [], middle: [], poor: [], commerce: [] },
  });

  const onEdge = a => {
    let best = null, bd = 1e9;
    for (let i = 0; i < ZONE.length; i++) {
      const p = ZONE[i], q = ZONE[(i + 1) % ZONE.length];
      const m = [(p[0] + q[0]) / 2, (p[1] + q[1]) / 2];
      const pa = Math.atan2(m[1] - CENTRE[1], m[0] - CENTRE[0]);
      const d = Math.abs(Math.atan2(Math.sin(pa - a), Math.cos(pa - a)));
      if (d < bd) { bd = d; best = m; }
    }
    return best;
  };

  const cornersOf = r => {
    const c = Math.cos(r.ry), s = Math.sin(r.ry), hw = r.w / 2, hd = r.d / 2;
    return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [r.x + u * c + v * s, r.z - u * s + v * c]);
  };

  const crosses = (A, B) => {
    const ax = P => [0, 1].map(i => {
      const dx = P[i + 1][0] - P[i][0], dz = P[i + 1][1] - P[i][1], l = hypot(dx, dz) || 1;
      return [-dz / l, dx / l];
    });
    for (const a of ax(A).concat(ax(B))) {
      const pa = A.map(p => p[0] * a[0] + p[1] * a[1]), pb = B.map(p => p[0] * a[0] + p[1] * a[1]);
      if (Math.max(...pa) < Math.min(...pb) + 0.25 || Math.max(...pb) < Math.min(...pa) + 0.25) return false;
    }
    return true;
  };

  const fixedBox = f => ({ x: f.x, z: f.z, ry: f.yaw || 0, w: 2 * f.hx, d: 2 * f.hz });

  function make(o) {
    const toL = (x, z) => [x - CENTRE[0], z - CENTRE[1]];
    const toW = (u, v) => [u + CENTRE[0], v + CENTRE[1]];
    const groundL = (u, v) => o.ground(u + CENTRE[0], v + CENTRE[1]);
    const zoneL = ZONE.map(p => toL(p[0], p[1]));
    const roads = ROADS.map(r => { const e = onEdge(r.ang); return Object.assign({}, r, { x: e[0], z: e[1] }); });

    const avenue = r => {
      const a = toL(r.from[0], r.from[1]), b = toL(r.x, r.z), dx = b[0] - a[0], dz = b[1] - a[1];
      return [a, [a[0] + dx * 0.4 + dz * 0.03, a[1] + dz * 0.4 - dx * 0.03], [a[0] + dx * 1.02, a[1] + dz * 1.02]];
    };

    const steps = [
      {
        name: 'the site and its ground',
        run() {
          const R = SL.R = new Raster(TUNE.rasterHalf, TUNE.cell);
          R.occ.fill(OCC.OUT);
          PLAN.site = [{ id: 0, name: 'Furtxa', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'iron crest terrace, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'cyclopean nuraghe, wind-bloomeries, burdinola forges'); } },
      { name: 'districts', run() { SL.note(2, 'forge ring & ore plateau'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'three iron-roads out'); } },
      { name: 'highways', run() { SL.note(4, 'crest drove roads begin at village rim'); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'open crest ironworks'); } },
    ].concat(KCITY.defaultSteps().slice(6));

    const rules = {
      wealth: p => {
        const w = toW(p[0], p[1]), r = hypot(w[0] / RX, w[1] / RZ);
        return clamp(0.95 - 0.9 * r + 0.08 * slFbm(p[0] / 50, p[1] / 50, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [40, -40], se: [40, 40], nw: [-40, -40] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'furtxa', tune: tune(), seed: o.seed == null ? 10381024 : o.seed, rand: 'krand',
      index: { order: 'insertion' }, ground: { h: groundL }, kit: { dims: o.dims }, rules, steps,
    });
    Ci.run();
    const PL = Ci.plan;

    const all = PL.lots.filter(L => L.died == null && L.bo && L.key).map((L, n) => {
      const w = toW(L.x, L.z), fd = o.dims(L.key);
      return {
        id: 'fx.ht.' + n, kind: 'baserri', key: L.key, v: L.key === 'ht_baserri_lord' ? 'lord' : (L.key === 'ht_baserri_small' ? 'small' : 'mid'),
        cls: L.cls, quarter: 'Forge Crest', name: HOUSE_NAMES[n % HOUSE_NAMES.length],
        x: w[0], z: w[1], y: groundL(L.x, L.z), ry: L.ry,
        w: fd ? fd.w : L.w, d: fd ? fd.d : L.d, people: PEOPLE[L.key] || 12,
      };
    });

    const inZone = p => {
      let c = false;
      for (let i = 0, j = ZONE.length - 1; i < ZONE.length; j = i++) {
        const a = ZONE[i], b = ZONE[j];
        if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < ((b[0] - a[0]) * (p[1] - a[1])) / ((b[1] - a[1]) || 1e-9) + a[0]) c = !c;
      }
      return c;
    };

    const lots = [], dropped = [];
    const kc = FIXED.map(f => cornersOf(fixedBox(f))), kid = FIXED.map(f => f.id);
    for (const r of all) {
      const C = cornersOf(r);
      let hit = C.every(inZone) ? null : 'zone edge';
      for (let i = 0; i < kc.length && !hit; i++) {
        const k = kc[i], cx = (k[0][0] + k[2][0]) / 2, cz = (k[0][1] + k[2][1]) / 2;
        if (hypot(cx - r.x, cz - r.z) < (r.w + r.d) / 2 + 45 && crosses(C, k)) hit = kid[i];
      }
      if (hit) dropped.push({ id: r.id, key: r.key, why: 'crosses ' + hit });
      else { lots.push(r); kc.push(C); kid.push(r.id); }
    }

    const out = outside(o, roads, FIXED);
    const fixed = FIXED.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));
    const ways = PL.ways.filter(w => w.died == null).map(w => ({ id: 'fx.way.' + w.id, cls: w.cls, w: w.w, tag: w.tag || '', pts: w.pts.map(p => toW(p[0], p[1])) }));

    let people = 0;
    for (const L of lots) people += L.people;
    for (const f of fixed) people += (f.people || 0);
    for (const b of out.bloomeries) people += (b.people || 0);

    return {
      name: 'furtxa',
      lots, fixed, ways, extras: [],
      bloomeries: out.bloomeries, stores: out.stores, tombs: out.tombs, circles: out.circles, stelae: out.stelae, megaliths: out.megaliths,
      census: { buildings: lots.length, fixed: fixed.length, bloomeries: out.bloomeries.length, stores: out.stores.length, people },
      dropped, notes: PL.notes || [], centre: CENTRE, zone: ZONE, plaza: PLAZA,
      roads: roads.map(r => ({ id: r.id, name: r.name, x: r.x, z: r.z, y: o.ground(r.x, r.z), to: r.to })),
    };
  }

  function outside(o, roads, fixedAll) {
    const G = o.ground;
    const bloomeries = [], stores = [], tombs = [], circles = [], stelae = [], megaliths = [];
    const grad = (x, z) => { const e = 5; return [(G(x + e, z) - G(x - e, z)) / (2 * e), (G(x, z + e) - G(x, z - e)) / (2 * e)]; };
    const slope = (x, z) => hypot(...grad(x, z));
    const nearRoad = (x, z, r) => roads.some(R => {
      const e = [R.x, R.z], f = [R.x * 2.5, R.z * 2.5], dx = f[0] - e[0], dz = f[1] - e[1], l2 = dx * dx + dz * dz;
      const t = Math.max(0, Math.min(1, ((x - e[0]) * dx + (z - e[1]) * dz) / l2));
      return hypot(x - e[0] - t * dx, z - e[1] - t * dz) < r;
    });
    const taken = fixedAll.map(f => [f.x, f.z]);
    const clear = (x, z, r) => taken.every(p => hypot(p[0] - x, p[1] - z) >= r);

    // 4 windward crest wind-bloomery batteries
    const bSeeds = [[-132, -88], [-76, -138], [62, -136], [134, -84]];
    for (let i = 0; i < bSeeds.length; i++) {
      let best = [bSeeds[i][0], bSeeds[i][1], 1e9];
      for (let dx = -40; dx <= 40; dx += 14) {
        for (let dz = -40; dz <= 40; dz += 14) {
          const x = bSeeds[i][0] + dx, z = bSeeds[i][1] + dz;
          if (!clear(x, z, 32) || nearRoad(x, z, 18)) continue;
          const sc = slope(x, z) * 50 + hypot(dx, dz) * 0.1;
          if (sc < best[2]) best = [x, z, sc];
        }
      }
      bloomeries.push({ id: 'fx.bloomery.' + i, kind: 'wind_bloomery', x: best[0], z: best[1], y: G(best[0], best[1]), yaw: Math.atan2(-best[0], -best[1]) + Math.PI, people: 12 });
      taken.push([best[0], best[1]]);
    }

    // 6 iron-tally, ore & charcoal stores around the north/east ring
    for (let k = 0; k < 24 && stores.length < 6; k++) {
      const a = -0.35 + k * 0.24;
      const x = Math.cos(a) * 145, z = Math.sin(a) * 135;
      if (!clear(x, z, 16) || nearRoad(x, z, 16) || slope(x, z) > 0.24) continue;
      stores.push({ id: 'fx.store.' + stores.length, kind: 'store', name: 'furtxa', x, z, y: G(x, z), yaw: Math.atan2(-x, -z) });
      taken.push([x, z]);
    }

    // 1 painted sandstone cliff-tomb spur west toward Tumak (1030,1027)
    let tx = -175, tz = -18, bestT = 1e9;
    for (let x = -220; x <= -135; x += 18) {
      for (let z = -60; z <= 40; z += 18) {
        if (!clear(x, z, 40) || nearRoad(x, z, 24)) continue;
        const sl = slope(x, z);
        const sc = Math.abs(sl - 0.18) * 60;
        if (sc < bestT) { bestT = sc; tx = x; tz = z; }
      }
    }
    tombs.push({ id: 'fx.tombs.tumak', kind: 'tombs', x: tx, z: tz, y: G(tx, tz), yaw: Math.PI * 0.5 });
    taken.push([tx, tz]);

    // 2 Estunerrina circles & 2 perimeter warrior stelae + 2 Ancient Megaliths
    circles.push({ id: 'fx.circle.0', kind: 'circle', x: 142, z: 32, y: G(142, 32), yaw: 0, r: 8.0, n: 13 });
    circles.push({ id: 'fx.circle.1', kind: 'circle', x: -135, z: 95, y: G(-135, 95), yaw: 0, r: 7.5, n: 11 });
    stelae.push({ id: 'fx.stele.north', kind: 'stele', name: 'samarfera', x: 118, z: -72, y: G(118, -72), yaw: -0.7 });
    stelae.push({ id: 'fx.stele.west', kind: 'stele', name: 'airuna', x: -115, z: 68, y: G(-115, 68), yaw: 1.9 });

    megaliths.push({ id: 'fx.megalith.crest', kind: 'megalith', formation: 'twins', spacing: 14.0, design_seed: 10381, state: 'intact', glow: 'amber', scale: 1.0, revered: true, x: -240, z: -150, y: G(-240, -150), yaw: 0.9 });
    megaliths.push({ id: 'fx.megalith.south', kind: 'megalith', formation: 'solo', design_seed: 10382, state: 'semi', glow: 'cyan', scale: 1.05, revered: true, x: 215, z: 165, y: G(215, 165), yaw: -2.2 });

    return { bloomeries, stores, tombs, circles, stelae, megaliths };
  }

  return { make, ROADS, ZONE, CENTRE, PLAZA };
})();
