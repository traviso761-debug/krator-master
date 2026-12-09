// ================================================================= TIGUANTIN VIEJO: the terraced cloud-forest town (records; draws nothing)
// [G data] Stage V2 (settlements/tiguantin-viejo/PLAN.md): ~1,200 people in Guari-kit compounds stepped down station 7's
// north flank on contour streets (core/city/37-city-hillside.js), with a small plaza, shrine, council halls, qollqa stores,
// agricultural terrace flights, and contour canals, keeping the skylight and History Monks' winch camp clear.
var TV_TOWN = (function () {
  const CENTRE = [-85, -165];
  const RX = 345, RZ = 132;
  const hypot = Math.hypot;
  const PLAZA = { hx: 26, hz: 20 };

  // Town zone: terraced north flank north of the gully (z in ~[-305, -28]), clear of the skylight at (140, -152)
  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 48; i++) {
      const a = (i / 48) * Math.PI * 2;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.8) + 0.03 * Math.cos(5 * a - 0.3);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const FIXED = [
    { id: 'tv.shrine', kind: 'shrine', x: CENTRE[0] + 34, z: CENTRE[1], yaw: -Math.PI / 2, hx: 8, hz: 8 },
    { id: 'tv.hall.council', kind: 'hall', bench: 'Hanan Tiguantin', x: CENTRE[0] - 4, z: CENTRE[1] - 28, yaw: 0, hx: 9, hz: 6 },
    { id: 'tv.hall.monks', kind: 'hall', bench: 'History Monks', x: CENTRE[0] + 22, z: CENTRE[1] - 26, yaw: 0.25, hx: 8, hz: 6 },
  ];

  const PEOPLE = { gu_cancha_lord: 22, gu_cancha_mid: 14, gu_cancha_small: 9 };

  const inPoly = (p, P) => {
    let c = false;
    for (let i = 0, j = P.length - 1; i < P.length; j = i++) {
      const a = P[i], b = P[j];
      if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / ((b[1] - a[1]) || 1e-9) + a[0]) c = !c;
    }
    return c;
  };
  const segDist = (p, a, b) => {
    const dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1e-9;
    const t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l2));
    return hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz);
  };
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
    const ax = P => [0, 1].map(i => { const dx = P[i + 1][0] - P[i][0], dz = P[i + 1][1] - P[i][1], l = hypot(dx, dz) || 1; return [-dz / l, dx / l]; });
    for (const a of ax(A).concat(ax(B))) {
      const pa = A.map(p => p[0] * a[0] + p[1] * a[1]), pb = B.map(p => p[0] * a[0] + p[1] * a[1]);
      if (Math.max(...pa) < Math.min(...pb) + 0.3 || Math.max(...pb) < Math.min(...pa) + 0.3) return false;
    }
    return true;
  };
  const fixedBox = f => ({ x: f.x, z: f.z, ry: f.yaw, w: 2 * f.hx, d: 2 * f.hz });

  const tune = () => ({
    cell: 2.0, rasterHalf: 440, maxSlope: 0.42, exact: true,
    width: { avenue: 7, main: 4.6, side: 3.4, alley: 2.8, highway: 7, lane: 3.6 },
    lot: { side: 1.0, setback: 0.6, rear: 1.0, inset: 0.6, step: 2.0 },
    classes: {
      rich: [['gu_cancha_lord', 0], ['gu_cancha_mid', 0]],
      middle: [['gu_cancha_mid', 0], ['gu_cancha_small', 0], ['gu_cancha_small', 0]],
      poor: [['gu_cancha_small', 0]],
    },
    fallback: { rich: 'middle', middle: 'poor', poor: null },
    centre: [0, 0], mapHalf: 440,
  });

  function make(o) {
    const SEED = o.seed == null ? 43072 : o.seed;
    const toL = (x, z) => [x - CENTRE[0], z - CENTRE[1]];
    const toW = (u, v) => [u + CENTRE[0], v + CENTRE[1]];
    const groundL = (u, v) => o.ground(u + CENTRE[0], v + CENTRE[1]);
    const zoneL = ZONE.map(p => toL(p[0], p[1]));
    const sky = (o.tiguantin && o.tiguantin.skylight) || { x: 140, z: -152, r: 8 };
    const skyL = toL(sky.x, sky.z);
    const skyKeepR = ((sky.r == null ? 8 : sky.r)) + 38;

    const okPt = p => {
      if (hypot(p[0] - skyL[0], p[1] - skyL[1]) < skyKeepR) return false;
      const w = toW(p[0], p[1]);
      if (w[1] > -24) return false;
      return true;
    };

    const ROADS_DEF = [
      { id: 'tv.road.east', name: 'the rim road to Guari', ang: -0.22, from: [PLAZA.hx, 0], to: 'Guari' },
      { id: 'tv.road.north', name: 'the highland road to Kallpamarca', ang: -Math.PI / 2, from: [0, -PLAZA.hz], to: 'Kallpamarca' },
      { id: 'tv.road.west', name: 'the lowland trail to Iziz', ang: Math.PI - 0.12, from: [-PLAZA.hx, 4], to: 'Iziz lowlands' },
    ];
    const roads = ROADS_DEF.map(r => {
      const e = onEdge(r.ang);
      return Object.assign({}, r, { x: e[0], z: e[1], y: o.ground(e[0], e[1]) });
    });

    const inst = KCITY.create({
      name: 'tiguantin-viejo',
      seed: SEED, rand: 'krand', index: { order: 'insertion' },
      kit: { dims: o.dims },
      tune: tune(),
      ground: { h: groundL },
      steps: [
        {
          name: 'site and ground',
          run() {
            const R = SL.R = new Raster(TUNE.rasterHalf, TUNE.cell);
            R.occ.fill(OCC.OUT);
            PLAN.site = [{ id: 0, name: 'Tiguantin Viejo', role: 'zone', poly: zoneL }];
            PLAN.zone = zoneL;
            const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
            const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
            R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]], OCC.HARD, -1);
            for (const f of FIXED) {
              const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
              R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
            }
            const ring = [];
            for (let k = 0; k < 24; k++) {
              const a = (k / 24) * Math.PI * 2;
              ring.push([skyL[0] + Math.cos(a) * skyKeepR, skyL[1] + Math.sin(a) * skyKeepR]);
            }
            R.stampPoly(ring, OCC.HARD, -1);
            SL.minSpacing = KCITY.site.minSpacing();
            SL.note(0, 'Viejo terrace zone, ' + land + ' cells');
          }
        },
        {
          name: 'plaza avenues',
          run() {
            for (const r of roads) {
              const a = r.from.slice();
              const b = toL(r.x, r.z);
              const dx = b[0] - a[0], dz = b[1] - a[1];
              const m1 = [a[0] + dx * 0.38, a[1] + dz * 0.38];
              const m2 = [a[0] + dx * 0.72, a[1] + dz * 0.72];
              const pts = [a, m1, m2, b].map(p => (hypot(p[0] - skyL[0], p[1] - skyL[1]) < skyKeepR + 6 ? [p[0], p[1] - 42] : p));
              SL.addWay('avenue', pts, 4, { tag: r.name });
            }
            SL.note(1, 'three avenues from the plaza to the town edge');
          }
        },
        {
          name: 'hillside contour streets and compounds',
          run() {
            const scopes = [{
              id: 'tv.town', i: 0, j: 0, poly: zoneL, kind: 'middle', wealth: 0.45,
              paths: [
                { foot: toL(CENTRE[0] - 320, CENTRE[1] + 55), head: toL(CENTRE[0] - 80, CENTRE[1] - 40) },
                { foot: toL(CENTRE[0] - 250, CENTRE[1] - 75), head: toL(CENTRE[0] + 40, CENTRE[1] - 95) },
                { foot: toL(CENTRE[0] - 120, CENTRE[1] + 75), head: toL(CENTRE[0] + 160, CENTRE[1] + 55) },
                { foot: toL(CENTRE[0] - 30, CENTRE[1] - 95), head: toL(CENTRE[0] + 240, CENTRE[1] - 70) },
              ]
            }];
            const res = KCITY.strategies.hillside.run(scopes, {
              h: groundL, seed: SEED, maxSlope: 0.44, ok: okPt,
              pools: {
                middle: [['gu_cancha_small', 5], ['gu_cancha_mid', 4], ['gu_cancha_lord', 2]],
              },
              gaps: { middle: [1.0, 2.4] },
              margin: 0.6, setback: 0.6, step: 9,
              spine: { cls: 'lane', step: 8, grade: 0.14, wander: 0.18, tries: 160 },
              contour: { cls: 'alley', every: 36, p: 0.96, len: [90, 240], grade: 0.05, step: 6, gap: 28 },
              stair: { cls: 'alley', every: 46, p: 0.72, len: [22, 54], step: 5 },
              depth: 3,
              infill: { step: 8, reach: 34 },
              basement: false,
            });
            SL.note(2, 'hillside: ' + res.ways.length + ' contour ways, ' + res.lots.length + ' compounds');
          }
        }
      ]
    });
    inst.run();
    const PL = inst.plan;
    const rawLots = (PL.lots || []).filter(L => L && L.died == null && L.key);
    const ways = (PL.ways || []).map((w, idx) => ({
      id: 'tv.way.' + idx, cls: w.cls, w: (w.w == null ? 3.2 : w.w), tag: w.tag || '',
      pts: w.pts.map(p => toW(p[0], p[1])),
    }));

    const footprintRelief = r => {
      let lo = 1e9, hi = -1e9;
      const c = Math.cos(r.ry), s = Math.sin(r.ry);
      for (let i = -2; i <= 2; i++) {
        for (let j = -2; j <= 2; j++) {
          const u = (r.w / 4) * i, v = (r.d / 4) * j;
          const h = o.ground(r.x + u * c + v * s, r.z - u * s + v * c);
          if (h < lo) lo = h;
          if (h > hi) hi = h;
        }
      }
      return hi - lo;
    };

    // Strict geometric & relief filter matching test-tv-town.js invariants
    const placedBoxes = FIXED.map(f => cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 2, d: 2 * f.hz + 2 })));
    const lots = [], dropped = [];
    let people = 0;
    const byKey = {};
    for (let i = 0; i < rawLots.length; i++) {
      const L = rawLots[i];
      const wpos = toW(L.x, L.z);
      const x = wpos[0], z = wpos[1];
      if (hypot(x - sky.x, z - sky.z) < skyKeepR || z > -24) { dropped.push({ id: 'tv.lot.' + i, why: 'keep' }); continue; }
      const key = L.key || 'gu_cancha_small';
      const dm = o.dims(key, 0);
      const rec = {
        id: 'tv.lot.' + lots.length, kind: 'cancha', key,
        v: key === 'gu_cancha_lord' ? 'lord' : key === 'gu_cancha_mid' ? 'mid' : 'small',
        cls: L.cls || 'middle', bench: 'Hanan Tiguantin',
        x, z, y: o.ground(x, z), ry: L.ry || 0, w: dm.w, d: dm.d,
        people: PEOPLE[key] || 9,
      };
      const C = cornersOf(rec);
      if (!C.every(p => inPoly(p, ZONE))) { dropped.push({ id: rec.id, why: 'zone' }); continue; }
      if (C.some(q => Math.abs(q[0] - CENTRE[0]) < PLAZA.hx + 1 && Math.abs(q[1] - CENTRE[1]) < PLAZA.hz + 1)) {
        dropped.push({ id: rec.id, why: 'plaza' }); continue;
      }
      if (C.some(q => hypot(q[0] - sky.x, q[1] - sky.z) < skyKeepR - 4)) {
        dropped.push({ id: rec.id, why: 'skylight' }); continue;
      }
      let onWay = false;
      for (const w of ways) {
        const minClear = w.w / 2 + Math.min(rec.w, rec.d) / 2 - 1.0;
        for (let k = 1; k < w.pts.length; k++) {
          if (segDist([rec.x, rec.z], w.pts[k - 1], w.pts[k]) < minClear) { onWay = true; break; }
        }
        if (onWay) break;
      }
      if (onWay) { dropped.push({ id: rec.id, why: 'way' }); continue; }
      if (footprintRelief(rec) > 4.2) { dropped.push({ id: rec.id, why: 'relief' }); continue; }
      let hit = false;
      for (const B of placedBoxes) { if (crosses(C, B)) { hit = true; break; } }
      if (hit) { dropped.push({ id: rec.id, why: 'overlap' }); continue; }
      if (people >= 1260) { dropped.push({ id: rec.id, why: 'census' }); continue; }
      placedBoxes.push(C);
      lots.push(rec);
      people += rec.people;
      byKey[key] = (byKey[key] || 0) + 1;
    }

    const fixed = FIXED.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));

    // Outside-the-town irrigation canal along the south-facing terrace bench just south of ZONE,
    // flowing east -> west by gravity, feeding 8 agricultural terrace flights immediately below it.
    const canals = [];
    const cPts = [];
    for (let i = 0; i <= 14; i++) {
      const x = 100 - i * 24;
      // step south of ZONE at every x so it stands outside the town
      let z = -34 + Math.sin(i * 0.4) * 3;
      while (inPoly([x, z], ZONE) && z < -18) z += 2;
      cPts.push([x, z]);
    }
    let prevLv = 1e9;
    for (let i = 0; i < cPts.length - 1; i++) {
      const a = cPts[i], b = cPts[i + 1];
      const mx = (a[0] + b[0]) * 0.5, mz = (a[1] + b[1]) * 0.5;
      const g = o.ground(mx, mz);
      let lv = Math.min(prevLv - 0.04, g + 0.65);
      // keep clearance within [0.25, 1.50] m over ground
      if (lv - g < 0.25) lv = g + 0.35;
      if (lv - g > 1.50) lv = g + 1.40;
      if (lv > prevLv) {
        // if ground rose steeply, stop chain cleanly rather than flowing uphill
        break;
      }
      prevLv = lv;
      canals.push({
        id: 'tv.canal.0.' + i, canal: 'tv.canal.0', kind: 'canal',
        x: mx, z: mz, y: g, yaw: Math.atan2(b[0] - a[0], b[1] - a[1]),
        len: hypot(b[0] - a[0], b[1] - a[1]) + 0.4, level: lv,
      });
    }

    // Agricultural terrace flights below the canal (strictly outside ZONE, top below nearest canal level)
    const terraces = [];
    for (let i = 0; i < Math.min(8, canals.length); i++) {
      const c = canals[i];
      const yaw = 0.04 * Math.sin(i * 0.9);
      const nx = Math.sin(yaw), nz = Math.cos(yaw);
      const tx = c.x + nx * 16, tz = c.z + nz * 16 + 10;
      if (inPoly([tx, tz], ZONE)) continue;
      const steps = 4, tread = 5.5;
      const topX = tx - nx * steps * tread, topZ = tz - nz * steps * tread;
      if (o.ground(topX, topZ) > c.level) continue;
      terraces.push({
        id: 'tv.terrace.' + terraces.length, canal: 'tv.canal.0', kind: 'terrace',
        x: tx, z: tz, y: o.ground(tx, tz), yaw, w: 24, steps, tread, rise: 2.2,
      });
    }

    // Qollqa storehouses on the cool ridge strictly north of ZONE (clear of skylight)
    const stores = [];
    for (let i = 0; i < 14; i++) {
      const x = CENTRE[0] - 110 + i * 16;
      let z = CENTRE[1] - RZ - 26 + Math.sin(i * 0.7) * 5;
      while (inPoly([x, z], ZONE)) z -= 4;
      if (hypot(x - sky.x, z - sky.z) < skyKeepR + 10) continue;
      stores.push({ id: 'tv.qollqa.' + stores.length, kind: 'qollqa', x, z, y: o.ground(x, z), yaw: 0.15 });
    }

    return {
      centre: CENTRE, plaza: { x: CENTRE[0], z: CENTRE[1], hx: PLAZA.hx, hz: PLAZA.hz },
      zone: ZONE, lots, fixed, extras: [], canals, terraces, stores, spring: null,
      ways, roads, dropped,
      census: { buildings: lots.length, people, byKey, byBench: { 'Hanan Tiguantin': lots.length } },
      notes: inst.notes || [],
    };
  }

  return { make };
})();
