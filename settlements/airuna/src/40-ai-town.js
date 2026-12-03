// ================================================================= AIRUNA: the Ausari iron town & valley works (records; draws nothing)
// Stage A2 (settlements/airuna/PLAN.md; kits/hill-talei/PLAN.md): Airuna (~7,500 people) in its warm SW valley at
// 2,658.8 m (scale model 5.1 px 1032,1050), laid out on core/city (KCITY.create, rand 'krand') and built in Godot by
// godot/hill_talei/ht_arch.gd & ht_town.gd.
//
// THE FAIRGROUND 130 x 90 m open ground at the centre (CENTRE = [0, 0]), flanked by the ox-hide sanctuary on the north slope,
//                the Lurta council hall on the east, the stone circle on the west, the way-shrine to the SE, and four
//                warrior stelae (Uriurestuna) marking the four drove-road mouths.
// THE QUARTERS   Furtxa-alde (NE, toward the iron crest), Uintar-alde (SE, winter-drove side), Ibai-alde (SW, lower valley
//                & forges), Talia-alde (NW, upper spur & cliff-tomb road). Lords' baserri near the fairground, small
//                drystone baserri packed along terraced inner lanes.
// OUTSIDE        Burdinola stream-side & valley-flank forges, grain/iron storehouses above the north edge, sheep & goat
//                folds on the east fair approach, cut sandstone cliff tombs & guardian nuraghi on the rising northern spurs.
'use strict';

var AI_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 375, RZ = 328;
  const hypot = Math.hypot;

  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 60; i++) {
      const a = (i / 60) * 2 * Math.PI;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.7) + 0.03 * Math.cos(5 * a - 0.5);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const PLAZA = { x: 0, z: 0, hx: 65, hz: 45 };

  const FIXED = [
    { id: 'ai.sanctuary', kind: 'sanctuary', name: 'meri', x: 0, z: -78, yaw: 0, hx: 18, hz: 22 },
    { id: 'ai.council', kind: 'council', name: 'lurta', x: 80, z: -10, yaw: -Math.PI / 2, w: 14, d: 11, hx: 10, hz: 10 },
    { id: 'ai.circle.fair', kind: 'circle', name: 'estunerrina', x: -84, z: 0, yaw: 0, r: 9.0, n: 13, hx: 12, hz: 12 },
    { id: 'ai.shrine.east', kind: 'shrine', name: 'sanflauara', x: 86, z: 42, yaw: -Math.PI / 2, hx: 6, hz: 7 },
    { id: 'ai.nuraghe.spur', kind: 'nuraghe', name: 'airunila', x: -120, z: -195, yaw: 0.35, hx: 11, hz: 11 },
    { id: 'ai.stele.north', kind: 'stele', name: 'furtxa', x: 32, z: -52, yaw: 0, hx: 2.5, hz: 2.5 },
    { id: 'ai.stele.ne', kind: 'stele', name: 'samarfera', x: 70, z: -38, yaw: -Math.PI * 0.35, hx: 2.5, hz: 2.5 },
    { id: 'ai.stele.east', kind: 'stele', name: 'uintarfera', x: 70, z: 36, yaw: -Math.PI * 0.5, hx: 2.5, hz: 2.5 },
    { id: 'ai.stele.west', kind: 'stele', name: 'airuna', x: -70, z: -26, yaw: Math.PI * 0.5, hx: 2.5, hz: 2.5 },
    // THE TOWN CENTRE, the fairground's north half on the sanctuary's axis (all inside PLAZA, so the lots never see it): the
    // flagged square with its kerb, sun-disc roundel and the processional way up to the ox-hide altar; the sacred well at its
    // heart; two painted standing stones at the way's mouth; the long painted market halls west and east; on the south the
    // smithy (its open front to the square, the Burdinola bellows forge inside) and the iron weigh-house; the fair's stalls in
    // two rows. The south half stays open ground for the autumn fair's pens and tents.
    { id: 'ai.core.square', kind: 'plaza_core', name: 'airuna', x: 0, z: -14, yaw: 0, sx: 26, sz: 19, way_to: -58, way_w: 8, roundel: [0, -2], hx: 26, hz: 19 },
    { id: 'ai.core.well', kind: 'well', name: 'meri', x: 0, z: -16, yaw: 0, hx: 5, hz: 5 },
    { id: 'ai.core.stones', kind: 'menhirs', name: 'estunerrina', x: 0, z: -34.5, yaw: 0, gap: 11, hx: 7, hz: 1.5 },
    { id: 'ai.core.hall.west', kind: 'market_hall', name: 'uintipasa', paint: 'teal', x: -31, z: -14, yaw: Math.PI / 2, len: 30, d: 7.5, hx: 17, hz: 5 },
    { id: 'ai.core.hall.east', kind: 'market_hall', name: 'kutraka', paint: 'ochre', x: 31, z: -14, yaw: -Math.PI / 2, len: 30, d: 7.5, hx: 17, hz: 5 },
    { id: 'ai.core.smithy', kind: 'smithy', name: 'erretklifa', paint: 'red', x: -14, z: 10.6, yaw: Math.PI, station: 'htalei_burdinola_forge_station', hx: 8, hz: 6 },
    { id: 'ai.core.weighhouse', kind: 'market_hall', name: 'airunila', paint: 'cream', v: 'weigh', x: 14, z: 10.6, yaw: Math.PI, len: 14, d: 8, hx: 8, hz: 5.5 },
    ...[-28, -21, -7, 0].flatMap((z, i) => [
      { id: 'ai.core.stall.w' + i, kind: 'stall', x: -17, z, yaw: Math.PI / 2, goods: i, hx: 2, hz: 1.6 },
      { id: 'ai.core.stall.e' + i, kind: 'stall', x: 17, z, yaw: -Math.PI / 2, goods: i + 4, hx: 2, hz: 1.6 },
    ]),
  ];

  const ROADS = [
    { id: 'ai.road.north', name: 'the iron road to Furtxa', ang: -Math.PI / 2 + 0.20, from: [20, -PLAZA.hz], to: 'Furtxa' },
    { id: 'ai.road.northeast', name: 'the summer drove to Samarfera', ang: -Math.PI / 4, from: [PLAZA.hx, -28], to: 'Samarfera' },
    { id: 'ai.road.east', name: 'the winter drove to Uintarfera', ang: 0.08, from: [PLAZA.hx, 26], to: 'Uintarfera' },
    { id: 'ai.road.west', name: 'the valley road toward Talia', ang: Math.PI + 0.30, from: [-PLAZA.hx, -18], to: 'Talia Pass' },
  ];

  const HOUSE_NAMES = [
    'uintara', 'aipastyara', 'kultesprina', 'plakuta', 'lunerritxa',
    'uaiterruka', 'tipfalia', 'airunila', 'uintipasa', 'erretklifa',
    'xipfulta', 'kutraka', 'xepartata', 'laitnina', 'uripa',
    'esturmkeifa', 'txarkulpita', 'pela', 'tuka', 'punierruta',
    'tansinflura', 'pankuita', 'mirura', 'sanflauara',
  ];

  const PEOPLE = { ht_baserri_lord: 24, ht_baserri: 16, ht_baserri_small: 10 };

  const QUARTER = (x, z) => {
    const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]);
    if (a < -Math.PI / 2) return 'Talia-alde';
    if (a < 0) return 'Furtxa-alde';
    if (a < Math.PI / 2) return 'Uintar-alde';
    return 'Ibai-alde';
  };

  const VACANT = 0.04;

  const tune = () => ({
    cell: 2.5, rasterHalf: 600, maxSlope: 0.18, exact: true,
    width: { avenue: 9, main: 5.5, side: 3.8, alley: 3.2, highway: 9, lane: 3.2 },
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
    civic: ['ne', 'se', 'sw', 'nw'].flatMap(q => Array.from({ length: 5 }, () => ({ key: 'ht_baserri_lord', v: 0, near: q }))),
    civicSpacing: 34, civicJitter: 12,
    voidMax: 65, voidIters: 14, voidBatch: 8, sideSpacing: 120, sideMax: 210, alleyFrac: 0.16, blindMax: 60, interiorDepth: 8, interiorRounds: 2,
    avenueSnap: 28, ringGap: 6, verge: 1, reach: 500, centre: [0, 0], mapHalf: 600,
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

  const fixedBox = f => ({ x: f.x, z: f.z, ry: f.yaw, w: 2 * f.hx, d: 2 * f.hz });

  function make(o) {
    const toL = (x, z) => [x - CENTRE[0], z - CENTRE[1]];
    const toW = (u, v) => [u + CENTRE[0], v + CENTRE[1]];
    const groundL = (u, v) => o.ground(u + CENTRE[0], v + CENTRE[1]);
    const zoneL = ZONE.map(p => toL(p[0], p[1]));
    const roads = ROADS.map(r => { const e = onEdge(r.ang); return Object.assign({}, r, { x: e[0], z: e[1] }); });

    const avenue = r => {
      const a = toL(r.from[0], r.from[1]), b = toL(r.x, r.z), dx = b[0] - a[0], dz = b[1] - a[1];
      return [a, [a[0] + dx * 0.34 + dz * 0.04, a[1] + dz * 0.34 - dx * 0.04],
        [a[0] + dx * 0.68 - dz * 0.04, a[1] + dz * 0.68 + dx * 0.04], [a[0] + dx * 1.02, a[1] + dz * 1.02]];
    };

    const steps = [
      {
        name: 'the site and its ground',
        run() {
          const R = SL.R = new Raster(TUNE.rasterHalf, TUNE.cell);
          R.occ.fill(OCC.OUT);
          PLAN.site = [{ id: 0, name: 'Airuna', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 4, pz = PLAZA.hz + 4;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'fairground basin, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'fairground, ox-hide sanctuary, Lurta hall, stone circle, stelae'); } },
      { name: 'districts', run() { SL.note(2, 'four quarters round the fairground'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'four drove roads from the fairground'); } },
      { name: 'highways', run() { SL.note(4, 'upland drove roads begin at town edge'); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'open town: stelae mark the road mouths'); } },
    ].concat(KCITY.defaultSteps().slice(6)).concat([
      {
        name: 'lanes into the blocks',
        run() {
          const R = SL.R, rs = SL.stream(20261203), live = () => PLAN.lots.filter(L => L.died == null).length, n0 = live();
          const half = TUNE.width.lane / 2 + 0.4;
          const free = (x, z) => { const i = R.ix(x), j = R.ix(z); return i >= 0 && j >= 0 && i < R.n && j < R.n && R.occ[j * R.n + i] === OCC.FREE; };
          const voidAt = (x, z, r) => {
            if (!free(x, z)) return false;
            for (let k = 0; k < 8; k++) { const a = (k * Math.PI) / 4; if (!free(x + Math.cos(a) * r, z + Math.sin(a) * r)) return false; }
            return true;
          };
          const passable = (a, b) => {
            let ok = true;
            R.eachNearSeg(a, b, half, k => { const oc = R.occ[k]; if (oc !== OCC.FREE && oc !== OCC.STREET && oc !== OCC.LOT && oc !== OCC.VERGE) ok = false; });
            return ok;
          };
          let lanes = 0;
          const VOID_R = 8.5;
          for (let round = 0; round < 3; round++) {
            const cands = [];
            for (let x = -RX * 1.12; x <= RX * 1.12; x += 9) {
              for (let z = -RZ * 1.12; z <= RZ * 1.12; z += 9) if (voidAt(x, z, VOID_R)) cands.push([x, z, rs.rnd()]);
            }
            cands.sort((a, b) => a[2] - b[2]);
            for (const c of cands) {
              if (!voidAt(c[0], c[1], VOID_R)) continue;
              const q = KCITY.site.nearestWay([c[0], c[1]]);
              if (!q || q.d > 95) continue;
              const L = hypot(c[0] - q.p[0], c[1] - q.p[1]), d = [(c[0] - q.p[0]) / L, (c[1] - q.p[1]) / L];
              let t = L;
              while (t < 115) {
                let stop = false;
                R.eachNearSeg([q.p[0] + d[0] * t, q.p[1] + d[1] * t], [q.p[0] + d[0] * (t + 2.5), q.p[1] + d[1] * (t + 2.5)], half, k => {
                  if (R.occ[k] !== OCC.FREE) stop = true;
                });
                if (stop) break;
                t += 2.5;
              }
              if (t - L < 10) continue;
              const pts = [q.p.slice(), [q.p[0] + d[0] * t, q.p[1] + d[1] * t]];
              if (!passable(pts[0], pts[1])) continue;
              const w = SL.addWay('lane', pts, 13, { tag: 'baserri lane' });
              lanes++;
              [-1, 1].forEach(side => SL.lineLots(w, side, SL.choosers.alley, 13));
            }
          }
          SL.note(13, lanes + ' stone lanes, ' + (live() - n0) + ' houses more');
        },
      },
    ]);

    const rules = {
      wealth: p => {
        const w = toW(p[0], p[1]), r = hypot(w[0] / RX, w[1] / RZ);
        return clamp(1.06 - 0.96 * r + 0.08 * slFbm(p[0] / 70 + 3, p[1] / 70 - 2, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [110, -90], se: [110, 95], sw: [-100, 100], nw: [-105, -105] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'airuna', tune: tune(), seed: o.seed == null ? 20261202 : o.seed, rand: 'krand',
      index: { order: 'insertion' }, ground: { h: groundL }, kit: { dims: o.dims }, rules, steps,
    });
    Ci.run();
    const PL = Ci.plan;

    const all = PL.lots.filter(L => L.died == null && L.bo && L.key).map((L, n) => {
      const w = toW(L.x, L.z);
      const tier = L.key === 'ht_baserri_lord' ? 'lord' : L.key === 'ht_baserri' ? 'mid' : 'small';
      return {
        id: 'ai.lot.' + n, kind: 'baserri', key: L.key, v: tier, cls: L.cls,
        name: HOUSE_NAMES[(n * 7 + 3) % HOUSE_NAMES.length],
        x: w[0], z: w[1], y: groundL(L.x, L.z), ry: L.ry,
        w: L.w, d: L.d, people: PEOPLE[L.key] == null ? 12 : PEOPLE[L.key], quarter: QUARTER(w[0], w[1]),
      };
    });

    const lots = [], dropped = [];
    const kc = FIXED.map(f => cornersOf(fixedBox(f))), kid = FIXED.map(f => f.id);
    const inZone = p => {
      let c = false;
      for (let i = 0, j = ZONE.length - 1; i < ZONE.length; j = i++) {
        const a = ZONE[i], b = ZONE[j];
        if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < ((b[0] - a[0]) * (p[1] - a[1])) / ((b[1] - a[1]) || 1e-9) + a[0]) c = !c;
      }
      return c;
    };
    for (const r of all) {
      const C = cornersOf(r);
      let hit = C.every(inZone) ? null : 'outside town zone';
      for (let i = 0; i < kc.length && !hit; i++) {
        const k = kc[i], cx = (k[0][0] + k[2][0]) / 2, cz = (k[0][1] + k[2][1]) / 2;
        if (hypot(cx - r.x, cz - r.z) < (r.w + r.d) / 2 + 45 && crosses(C, k)) hit = kid[i];
      }
      if (hit) dropped.push({ id: r.id, key: r.key, why: 'crosses ' + hit });
      else { lots.push(r); kc.push(C); kid.push(r.id); }
    }

    const ways = PL.ways.filter(w => w.died == null).map(w => ({ id: 'ai.way.' + w.id, cls: w.cls, w: w.w, tag: w.tag || '', pts: w.pts.map(p => toW(p[0], p[1])) }));
    const fixed = FIXED.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));
    const extras = [];

    const census = { buildings: lots.length, people: 0, byKey: {}, byQuarter: {} };
    for (const L of lots) {
      census.people += L.people;
      census.byKey[L.key] = (census.byKey[L.key] || 0) + 1;
      census.byQuarter[L.quarter] = (census.byQuarter[L.quarter] || 0) + L.people;
    }

    const out = outside(o, roads);
    for (const kex of out.extras) extras.push(kex);
    return {
      lots, fixed, ways, extras, census, dropped, notes: PL.notes || [], centre: CENTRE, zone: ZONE, plaza: PLAZA,
      forges: out.forges, stores: out.stores, folds: out.folds, tombs: out.tombs, nuraghi: out.nuraghi, megaliths: out.megaliths,
      roads: roads.map(r => ({ id: r.id, name: r.name, x: r.x, z: r.z, y: o.ground(r.x, r.z), to: r.to })),
    };
  }

  function outside(o, roads) {
    const G = o.ground;
    const forges = [], stores = [], folds = [], tombs = [], nuraghi = [], megaliths = [], extras = [];
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] - 40 && x < L.box[2] + 40 && z > L.box[1] - 40 && z < L.box[3] + 40);
    const zoneR = (x, z) => {
      const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]), w = 1 + 0.05 * Math.sin(3 * a + 0.7) + 0.03 * Math.cos(5 * a - 0.5);
      return hypot((x - CENTRE[0]) / (RX * w), (z - CENTRE[1]) / (RZ * w));
    };
    const grad = (x, z) => { const e = 5; return [(G(x + e, z) - G(x - e, z)) / (2 * e), (G(x, z + e) - G(x, z - e)) / (2 * e)]; };
    const slope = (x, z) => hypot(...grad(x, z));
    const nearRoad = (x, z, r) => roads.some(R => {
      const e = [R.x, R.z], f = [R.x * 2.5, R.z * 2.5], dx = f[0] - e[0], dz = f[1] - e[1], l2 = dx * dx + dz * dz;
      const t = Math.max(0, Math.min(1, ((x - e[0]) * dx + (z - e[1]) * dz) / l2));
      return hypot(x - e[0] - t * dx, z - e[1] - t * dz) < r;
    });
    const placed = [];
    const clearOf = (x, z, r) => placed.every(p => hypot(p[0] - x, p[1] - z) >= r);
    const addPlaced = (x, z) => placed.push([x, z]);

    // 1. Burdinola forges along nearby lower valley streams & wet swales south/SW of town
    for (const S of (o.streams || [])) {
      if (forges.length >= 4) break;
      const pts = S.pts || S.points || [];
      let best = null;
      for (const p of pts) {
        const x = p[0], z = p[1], r = hypot(x, z);
        if (r > 1800 || zoneR(x, z) < 1.12 || lakeAt(x, z) || nearRoad(x, z, 28)) continue;
        // step 14 m upslope of stream channel onto dry forge footing
        const g = grad(x, z), gl = hypot(g[0], g[1]) || 1;
        const fx = x + (g[0] / gl) * 14, fz = z + (g[1] / gl) * 14;
        if (slope(fx, fz) < 0.17 && clearOf(fx, fz, 48)) { best = { x: fx, z: fz, g }; break; }
      }
      if (best) {
        forges.push({
          id: 'ai.forge.' + forges.length, kind: 'forge',
          name: HOUSE_NAMES[forges.length % HOUSE_NAMES.length],
          x: best.x, z: best.z, y: G(best.x, best.z),
          yaw: Math.atan2(best.g[1], -best.g[0]),
        });
        addPlaced(best.x, best.z);
      }
    }
    // Additional contour-leat forges just outside the SW / S rim of town so players can walk right to them
    for (let k = 0; k < 28 && forges.length < 7; k++) {
      const a = 0.45 + k * 0.14;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.7) + 0.03 * Math.cos(5 * a - 0.5);
      const x = CENTRE[0] + RX * w * 1.15 * Math.cos(a);
      const z = CENTRE[1] + RZ * w * 1.15 * Math.sin(a);
      if (lakeAt(x, z) || nearRoad(x, z, 28) || slope(x, z) > 0.15 || !clearOf(x, z, 52)) continue;
      const g = grad(x, z);
      forges.push({
        id: 'ai.forge.' + forges.length, kind: 'forge',
        name: HOUSE_NAMES[(forges.length + 12) % HOUSE_NAMES.length],
        x, z, y: G(x, z), yaw: Math.atan2(g[1], -g[0]),
      });
      addPlaced(x, z);
    }

    // 2. Iron & grain storehouses along northern rise outside town
    for (let row = 0; row < 2 && stores.length < 20; row++) {
      for (let a = -2.45; a <= -0.65 && stores.length < 20; a += 0.055) {
        const rho = 1.10 + 0.05 * row;
        const w = 1 + 0.05 * Math.sin(3 * a + 0.7) + 0.03 * Math.cos(5 * a - 0.5);
        const x = CENTRE[0] + RX * w * rho * Math.cos(a);
        const z = CENTRE[1] + RZ * w * rho * Math.sin(a);
        if (lakeAt(x, z) || nearRoad(x, z, 22) || slope(x, z) > 0.17 || !clearOf(x, z, 12)) continue;
        stores.push({
          id: 'ai.store.' + stores.length, kind: 'store',
          x, z, y: G(x, z), yaw: Math.atan2(CENTRE[0] - x, CENTRE[1] - z),
        });
        addPlaced(x, z);
      }
    }

    // 3. Sheep & goat folds clustered beside the eastern & southeastern autumn fair approach
    for (let k = 0; k < 48 && folds.length < 8; k++) {
      const a = -0.65 + (k % 12) * 0.22;
      const rho = 1.09 + Math.floor(k / 12) * 0.08;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.7) + 0.03 * Math.cos(5 * a - 0.5);
      const x = CENTRE[0] + RX * w * rho * Math.cos(a);
      const z = CENTRE[1] + RZ * w * rho * Math.sin(a);
      if (lakeAt(x, z) || nearRoad(x, z, 20) || slope(x, z) > 0.19 || !clearOf(x, z, 22)) continue;
      folds.push({
        id: 'ai.fold.' + folds.length, kind: 'fold',
        x, z, y: G(x, z), yaw: Math.atan2(-x, -z),
      });
      addPlaced(x, z);
    }

    // 4. Sandstone cliff chamber tombs (mini Tumak outcrops on steeper rising ground NW/N)
    for (let r = 680; r <= 1700 && tombs.length < 3; r += 160) {
      for (let a = -2.75; a <= -1.05 && tombs.length < 3; a += 0.22) {
        const x = Math.cos(a) * r, z = Math.sin(a) * r;
        const sl = slope(x, z);
        if (sl < 0.12 || sl > 0.42 || G(x, z) < G(0, 0) + 18 || lakeAt(x, z) || nearRoad(x, z, 36) || !clearOf(x, z, 140)) continue;
        const g = grad(x, z);
        tombs.push({
          id: 'ai.tombs.' + tombs.length, kind: 'tombs',
          x, z, y: G(x, z), yaw: Math.atan2(-g[0], -g[1]),
        });
        addPlaced(x, z);
      }
    }

    // 5. Guardian cyclopean nuraghi on northern & northeastern rocky spurs (one ruined)
    for (let r = 620; r <= 1450 && nuraghi.length < 3; r += 150) {
      for (let a = -2.35; a <= -0.35 && nuraghi.length < 3; a += 0.28) {
        const x = Math.cos(a) * r, z = Math.sin(a) * r;
        const sl = slope(x, z);
        if (sl > 0.22 || G(x, z) < G(0, 0) + 14 || lakeAt(x, z) || nearRoad(x, z, 32) || !clearOf(x, z, 180)) continue;
        nuraghi.push({
          id: 'ai.nuraghe.' + nuraghi.length, kind: 'nuraghe',
          ruined: nuraghi.length === 1,
          x, z, y: G(x, z), yaw: (nuraghi.length * 0.9) % (2 * Math.PI),
        });
        addPlaced(x, z);
      }
    }

    // 6. The 5 revered capital Megaliths ringing Airuna (unique design_seeds; solo, twins, triplets & rare circle)
    const megaSpecs = [
      { id: 'ai.megalith.gate', formation: 'twins', spacing: 15.0, design_seed: 10111, state: 'intact', glow: 'cyan', scale: 1.05, dir: [0.06, -1.0], r0: 540, r1: 820, maxS: 0.24 },
      { id: 'ai.megalith.triplets', formation: 'triplets', spacing: 16.0, design_seed: 20227, state: 'intact', glow: 'amber', scale: 1.00, dir: [0.95, 0.25], r0: 560, r1: 860, maxS: 0.22 },
      { id: 'ai.megalith.circle', formation: 'circle', count: 7, radius: 19.0, design_seed: 30341, state: 'intact', glow: 'cyan', scale: 0.92, dir: [-0.90, -0.34], r0: 520, r1: 860, maxS: 0.16 },
      { id: 'ai.megalith.spire', formation: 'solo', design_seed: 40459, state: 'intact', glow: 'none', scale: 1.10, dir: [0.22, 0.96], r0: 540, r1: 880, maxS: 0.24 },
      { id: 'ai.megalith.west', formation: 'solo', design_seed: 50581, state: 'semi', glow: 'none', scale: 1.00, dir: [-0.62, -0.78], r0: 580, r1: 920, maxS: 0.24 },
    ];
    for (let mi = 0; mi < megaSpecs.length; mi++) {
      const sp = megaSpecs[mi], dl = hypot(sp.dir[0], sp.dir[1]) || 1, dx = sp.dir[0] / dl, dz = sp.dir[1] / dl;
      let best = null;
      for (let r = sp.r0; r <= sp.r1; r += 40) {
        const x = dx * r, z = dz * r;
        if (lakeAt(x, z) || nearRoad(x, z, 36) || slope(x, z) > sp.maxS || !clearOf(x, z, 55)) continue;
        best = { x, z };
        break;
      }
      if (!best) best = { x: dx * sp.r0, z: dz * sp.r0 };
      const yaw = Math.atan2(-best.x, -best.z);
      const rec = {
        id: sp.id, kind: 'megalith', formation: sp.formation, design_seed: sp.design_seed,
        state: sp.state, glow: sp.glow, scale: sp.scale, revered: true,
        x: best.x, z: best.z, y: G(best.x, best.z), yaw,
      };
      if (sp.spacing) rec.spacing = sp.spacing;
      if (sp.count) rec.count = sp.count;
      if (sp.radius) rec.radius = sp.radius;
      megaliths.push(rec);
      addPlaced(best.x, best.z);
      if (mi < 3) {
        const offK = sp.formation === 'circle' ? 28 : 20;
        const kx = best.x - dz * offK, kz = best.z + dx * offK;
        extras.push({
          id: 'ai.keeper.' + mi, kind: mi % 2 === 0 ? 'shrine' : 'txabola',
          x: kx, z: kz, y: G(kx, kz), yaw,
        });
        addPlaced(kx, kz);
      }
    }

    return { forges, stores, folds, tombs, nuraghi, megaliths, extras };
  }

  return { make, PEOPLE, ZONE, ROADS, FIXED, CENTRE, PLAZA };
})();
