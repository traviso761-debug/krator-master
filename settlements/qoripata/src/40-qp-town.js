// ================================================================= QORIPATA: Silver-Smelters' Town & Izani Tollhouse
// Stages Q2: Qoripata (~2,100 urban inhabitants at px 1097,919, ~3,408 m), laid out on core/city (KCITY.create,
// rand 'krand') over godot/data/qoripata/ground.json.
'use strict';

var QP_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 214;
  const RZ = 190;
  const hypot = Math.hypot;

  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 60; i++) {
      const a = (i / 60) * 2 * Math.PI;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.5) + 0.03 * Math.cos(5 * a - 0.2);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const PLAZA = { x: 0, z: 0, hx: 40, hz: 32 };

  const FIXED_CORE = [
    { id: 'qp.huaca.silver', kind: 'qp_silver_huaca', x: -52, z: 0, yaw: Math.PI / 2, hx: 13, hz: 11 },
    { id: 'qp.hall.assay', kind: 'hall', bench: 'Qollana Guari', x: 0, z: -44, yaw: 0, w: 18, d: 10, hx: 11, hz: 9, people: 32, panel: 'qoripata qollana qori' },
    { id: 'qp.guild.silversmiths', kind: 'hall', bench: 'Qollana Guari', x: 52, z: -8, yaw: -Math.PI / 2, w: 16, d: 10, hx: 10, hz: 8, people: 28, panel: 'apu humpin qoripata' },
    { id: 'qp.shrine.plaza', kind: 'shrine', bench: 'Qollana Guari', x: -18, z: 42, yaw: Math.PI, hx: 6, hz: 6 },
    { id: 'qp.tollhouse.izani', kind: 'tollhouse', x: 16, z: 180, yaw: 0, hx: 11, hz: 9, people: 22 },
  ];

  const ROADS = [
    { id: 'qp.road.north', name: 'the highway north toward Guari', ang: -Math.PI * 0.58, from: [0, -PLAZA.hz], to: 'Guari' },
    { id: 'qp.road.east', name: 'the pack trail east toward Chakipunku', ang: -0.15, from: [PLAZA.hx, 0], to: 'Chakipunku' },
    { id: 'qp.road.south', name: 'the Izani toll road down to Talia', ang: Math.PI * 0.52, from: [0, PLAZA.hz], to: 'Talia' },
    { id: 'qp.road.west', name: 'the silver-mule trail west to Nurzkeita', ang: Math.PI * 0.92, from: [-PLAZA.hx, 12], to: 'Nurzkeita' },
  ];

  const PEOPLE_GU = { gu_cancha_lord: 22, gu_cancha_mid: 14, gu_cancha_small: 9 };
  const VACANT = 0.04;

  const tune = () => ({
    cell: 2.5,
    rasterHalf: 420,
    maxSlope: 0.18,
    exact: true,
    width: { avenue: 8, main: 4.8, side: 3.4, alley: 2.8, highway: 8, lane: 3.0 },
    lot: { side: 1.4, setback: 0.9, rear: 1.4, inset: 1, step: 3 },
    classes: {
      manor: [['gu_cancha_lord', 0]],
      rich: [['gu_cancha_lord', 0], ['gu_cancha_mid', 0]],
      middle: [['gu_cancha_mid', 0], ['gu_cancha_mid', 0], ['gu_cancha_small', 0]],
      poor: [['gu_cancha_small', 0], ['gu_cancha_small', 0], ['gu_cancha_mid', 0]],
      shop: [['gu_cancha_small', 0]],
      tavern: [['gu_cancha_small', 0]],
      industrial: [['gu_cancha_small', 0]],
      farm: [['gu_cancha_small', 0]],
    },
    fallback: { manor: 'rich', rich: 'middle', middle: 'poor', shop: 'poor', tavern: 'poor', industrial: 'poor', poor: null, farm: null },
    civic: ['ne', 'se', 'sw', 'nw'].flatMap(q => Array.from({ length: 2 }, () => ({ key: 'gu_cancha_lord', v: 0, near: q }))),
    civicSpacing: 26,
    civicJitter: 10,
    voidMax: 40,
    voidIters: 8,
    voidBatch: 6,
    sideSpacing: 115,
    sideMax: 170,
    alleyFrac: 0.15,
    blindMax: 48,
    interiorDepth: 7,
    interiorRounds: 2,
    avenueSnap: 24,
    ringGap: 6,
    verge: 1,
    reach: 380,
    centre: [0, 0],
    mapHalf: 420,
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

  function findShelf(ground, lakes, streams, taken, cx, cz, minR, maxR, minSlope = 0.0, maxSlope = 0.22) {
    const grad = (x, z) => {
      const e = 6;
      return hypot((ground(x + e, z) - ground(x - e, z)) / (2 * e), (ground(x, z + e) - ground(x, z - e)) / (2 * e));
    };
    const inLake = (x, z) => (lakes || []).some(L => x > L.box[0] - 32 && x < L.box[2] + 32 && z > L.box[1] - 32 && z < L.box[3] + 32);
    const nearStream = (x, z) => (streams || []).some(S => (S.pts || []).some(p => hypot(x - p[0], z - p[1]) < 36));
    const nearTaken = (x, z) => taken.some(t => hypot(x - t.x, z - t.z) < ((t.r == null ? 28 : t.r)));
    let best = [cx, cz, 1e9];
    for (let dx = -120; dx <= 120; dx += 18) {
      for (let dz = -120; dz <= 120; dz += 18) {
        const x = cx + dx, z = cz + dz;
        const r = hypot(x, z);
        if (r < minR || r > maxR || inLake(x, z) || nearStream(x, z) || nearTaken(x, z)) continue;
        const sl = grad(x, z);
        if (sl < minSlope || sl > maxSlope) continue;
        const sc = Math.abs(sl - (minSlope + maxSlope) * 0.5) * 60 + hypot(x - cx, z - cz) * 0.1;
        if (sc < best[2]) best = [x, z, sc];
      }
    }
    return [best[0], best[1]];
  }

  function make(o) {
    const toL = (x, z) => [x - CENTRE[0], z - CENTRE[1]];
    const toW = (u, v) => [u + CENTRE[0], v + CENTRE[1]];
    const groundL = (u, v) => o.ground(u + CENTRE[0], v + CENTRE[1]);
    const zoneL = ZONE.map(p => toL(p[0], p[1]));
    const roads = ROADS.map(r => {
      const e = onEdge(r.ang);
      return Object.assign({}, r, { x: e[0], z: e[1] });
    });

    const avenue = r => {
      const a = toL(r.from[0], r.from[1]), b = toL(r.x, r.z), dx = b[0] - a[0], dz = b[1] - a[1];
      return [a, [a[0] + dx * 0.35 + dz * 0.04, a[1] + dz * 0.35 - dx * 0.04],
        [a[0] + dx * 0.7 - dz * 0.03, a[1] + dz * 0.7 + dx * 0.03], [a[0] + dx * 1.02, a[1] + dz * 1.02]];
    };

    const steps = [
      {
        name: 'the site and its ground',
        run() {
          const R = SL.R = new Raster(TUNE.rasterHalf, TUNE.cell);
          R.occ.fill(OCC.OUT);
          PLAN.site = [{ id: 0, name: 'Qoripata', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED_CORE) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'silver bench basin, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'Silver Huaca, Assay Hall, Silversmiths Guildhall, Izani Tollhouse'); } },
      { name: 'districts', run() { SL.note(2, 'Silver Plaza & Smelters Quarter'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'four avenues from plaza'); } },
      { name: 'highways', run() { SL.note(4, 'Guari, Talia, Chakipunku & Nurzkeita gates'); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'open terrace seat with south tollhouse'); } },
    ].concat(KCITY.defaultSteps().slice(6)).concat([
      {
        name: 'lanes into the blocks',
        run() {
          const R = SL.R, rs = SL.stream(20261209), live = () => PLAN.lots.filter(L => L.died == null).length, n0 = live(), half = TUNE.width.lane / 2 + 0.4;
          const free = (x, z) => {
            const i = R.ix(x), j = R.ix(z);
            return i >= 0 && j >= 0 && i < R.n && j < R.n && R.occ[j * R.n + i] === OCC.FREE;
          };
          const voidAt = (x, z, r) => {
            if (!free(x, z)) return false;
            for (let k = 0; k < 8; k++) {
              const a = k * Math.PI / 4;
              if (!free(x + Math.cos(a) * r, z + Math.sin(a) * r)) return false;
            }
            return true;
          };
          const passable = (a, b) => {
            let ok = true;
            R.eachNearSeg(a, b, half, k => {
              const o2 = R.occ[k];
              if (o2 !== OCC.FREE && o2 !== OCC.STREET && o2 !== OCC.LOT && o2 !== OCC.VERGE) ok = false;
            });
            return ok;
          };
          let lanes = 0;
          const VOID_R = 8.0;
          for (let round = 0; round < 3; round++) {
            const cands = [];
            for (let x = -RX * 1.1; x <= RX * 1.1; x += 9) {
              for (let z = -RZ * 1.1; z <= RZ * 1.1; z += 9) {
                if (voidAt(x, z, VOID_R)) cands.push([x, z, rs.rnd()]);
              }
            }
            cands.sort((a, b) => a[2] - b[2]);
            for (const c of cands) {
              if (!voidAt(c[0], c[1], VOID_R)) continue;
              const q = KCITY.site.nearestWay([c[0], c[1]]);
              if (!q || q.d > 80) continue;
              const L = hypot(c[0] - q.p[0], c[1] - q.p[1]), d = [(c[0] - q.p[0]) / L, (c[1] - q.p[1]) / L];
              let t = L;
              while (t < 95) {
                let stop = false;
                R.eachNearSeg([q.p[0] + d[0] * t, q.p[1] + d[1] * t], [q.p[0] + d[0] * (t + 2.5), q.p[1] + d[1] * (t + 2.5)], half, k => {
                  if (R.occ[k] !== OCC.FREE) stop = true;
                });
                if (stop) break;
                t += 2.5;
              }
              if (t - L < 9) continue;
              const pts = [q.p.slice(), [q.p[0] + d[0] * t, q.p[1] + d[1] * t]];
              if (!passable(pts[0], pts[1])) continue;
              const w = SL.addWay('lane', pts, 13, { tag: 'cancha lane' });
              lanes++;
              [-1, 1].forEach(side => SL.lineLots(w, side, SL.choosers.alley, 13));
            }
          }
          SL.note(13, lanes + ' inner lanes, ' + (live() - n0) + ' canchas more');
        },
      },
    ]);

    const rules = {
      wealth: p => {
        const w = toW(p[0], p[1]), r = hypot(w[0] / RX, w[1] / RZ);
        return clamp(1.05 - 1.0 * r + 0.08 * slFbm(p[0] / 60 + 3, p[1] / 60 - 2, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [65, -65], se: [70, 60], sw: [-65, 65], nw: [-70, -60] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'qoripata',
      tune: tune(),
      seed: o.seed == null ? 1097919 : o.seed,
      rand: 'krand',
      index: { order: 'insertion' },
      ground: { h: groundL },
      kit: { dims: o.dims },
      rules,
      steps,
    });
    Ci.run();
    const PL = Ci.plan;

    const all = PL.lots.filter(L => L.died == null && L.bo && L.key).map((L, n) => {
      const w = toW(L.x, L.z);
      const fd = o.dims(L.key);
      const people = PEOPLE_GU[L.key] || 12;
      const v = L.key.replace(/^gu_cancha_/, '');
      return {
        id: 'qp.gu.' + n,
        kind: 'cancha',
        key: L.key,
        v,
        district: 'Guari Town',
        cls: L.cls,
        x: w[0],
        z: w[1],
        y: groundL(L.x, L.z),
        ry: L.ry,
        w: fd ? fd.w : L.w,
        d: fd ? fd.d : L.d,
        people,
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

    // Place 4 downwind Blowpipe Smelters along the east rim outside the residential zone & 2 slope mine adits NW/NE
    const taken = FIXED_CORE.map(f => ({ x: f.x, z: f.z, r: 30 }));
    const smelters = [];
    const smelterSeeds = [[218, -56], [234, -12], [220, 38], [202, 78]];
    for (let i = 0; i < smelterSeeds.length; i++) {
      const [sx, sz] = findShelf(o.ground, o.lakes, o.streams, taken, smelterSeeds[i][0] + 24, smelterSeeds[i][1], 224, 320, 0.0, 0.22);
      smelters.push({
        id: 'qp.smelter.' + i,
        kind: 'qp_smelter_yard',
        x: sx,
        z: sz,
        yaw: Math.atan2(-sx, -sz) + Math.PI,
        hx: 10,
        hz: 9,
        people: 18,
      });
      taken.push({ x: sx, z: sz, r: 32 });
    }
    const adits = [];
    const aditSeeds = [[-275, -165], [140, -295]];
    for (let i = 0; i < aditSeeds.length; i++) {
      const [ax, az] = findShelf(o.ground, o.lakes, o.streams, taken, aditSeeds[i][0], aditSeeds[i][1], 245, 420, 0.06, 0.34);
      adits.push({
        id: 'qp.adit.' + i,
        kind: 'qp_mine_adit',
        x: ax,
        z: az,
        yaw: Math.atan2(-ax, -az),
        hx: 7,
        hz: 6,
        people: 12,
      });
      taken.push({ x: ax, z: az, r: 30 });
    }

    const allFixed = FIXED_CORE.concat(smelters, adits);
    const fixedBoxes = allFixed.map(f => ({ id: f.id, c: cornersOf(fixedBox(f)) }));

    const lots = [], dropped = [];
    const kc = fixedBoxes.map(b => b.c), kid = fixedBoxes.map(b => b.id);
    for (const r of all) {
      const C = cornersOf(r);
      let hit = C.every(inZone) ? null : 'zone edge';
      for (let i = 0; i < kc.length && !hit; i++) {
        const k = kc[i];
        const cx = (k[0][0] + k[2][0]) / 2, cz = (k[0][1] + k[2][1]) / 2;
        if (hypot(cx - r.x, cz - r.z) < (r.w + r.d) / 2 + 80 && crosses(C, k)) hit = kid[i];
      }
      if (hit) dropped.push({ id: r.id, key: r.key, why: 'crosses ' + hit });
      else { lots.push(r); kc.push(C); kid.push(r.id); }
    }

    const ways = PL.ways.filter(w => w.died == null).map(w => ({
      id: 'qp.way.' + w.id,
      cls: w.cls,
      w: w.w,
      tag: w.tag || '',
      pts: w.pts.map(p => toW(p[0], p[1])),
    }));

    const out = outside(o, roads, allFixed);
    const fixed = allFixed.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));

    const byDistrict = { 'Guari Town': 0, 'Smelters Quarter': 0, 'Mines & Tollhouse': 0 };
    const byKey = {};
    let totalPeople = 0;
    for (const L of lots) {
      totalPeople += L.people;
      byDistrict['Guari Town'] += L.people;
      byKey[L.key] = (byKey[L.key] || 0) + 1;
    }
    for (const f of fixed) {
      const fp = f.people || 0;
      if (fp > 0) {
        totalPeople += fp;
        if (f.id.startsWith('qp.smelter')) byDistrict['Smelters Quarter'] += fp;
        else if (f.id.startsWith('qp.adit') || f.id === 'qp.tollhouse.izani') byDistrict['Mines & Tollhouse'] += fp;
        else byDistrict['Guari Town'] += fp;
      }
    }

    const census = {
      buildings: lots.length,
      fixed: fixed.length,
      stores: out.stores.length,
      people: totalPeople,
      byDistrict,
      byKey,
    };

    return {
      lots,
      fixed,
      extras: [],
      ways,
      roads: roads.map(r => ({ id: r.id, name: r.name, x: r.x, z: r.z, y: o.ground(r.x, r.z), to: r.to })),
      canals: out.canals,
      terraces: out.terraces,
      stores: out.stores,
      census,
      dropped,
      notes: PL.notes || [],
      centre: CENTRE,
      zone: ZONE,
      plaza: PLAZA,
    };
  }

  function outside(o, roads, fixedAll) {
    const G = o.ground;
    const canals = [], terraces = [], stores = [];
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] - 35 && x < L.box[2] + 35 && z > L.box[1] - 35 && z < L.box[3] + 35);
    const zoneR = (x, z) => {
      const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]), w = 1 + 0.05 * Math.sin(3 * a + 0.5) + 0.03 * Math.cos(5 * a - 0.2);
      return hypot((x - CENTRE[0]) / (RX * w), (z - CENTRE[1]) / (RZ * w));
    };
    const grad = (x, z) => {
      const e = 4;
      return [(G(x + e, z) - G(x - e, z)) / (2 * e), (G(x, z + e) - G(x, z - e)) / (2 * e)];
    };
    const nearRoad = (x, z, r) => roads.some(R => {
      const e = [R.x, R.z], f = [R.x * 1.6, R.z * 1.6], dx = f[0] - e[0], dz = f[1] - e[1], l2 = dx * dx + dz * dz;
      const t = Math.max(0, Math.min(1, ((x - e[0]) * dx + (z - e[1]) * dz) / l2));
      return hypot(x - e[0] - t * dx, z - e[1] - t * dz) < r;
    });
    const nearObstacle = (x, z, r) => fixedAll.some(f => hypot(x - f.x, z - f.z) < r + Math.max((f.hx == null ? 8 : f.hx), (f.hz == null ? 8 : f.hz)));

    // 16 round qollqa ore/grain storehouses on NW dry rise
    let placed = 0;
    for (let row = 0; row < 4 && placed < 16; row++) {
      const baseA = -Math.PI * 0.88 + row * 0.14;
      for (let col = 0; col < 6 && placed < 16; col++) {
        const a = baseA + col * 0.065;
        const rad = 232 + row * 19;
        const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
        const g = grad(x, z);
        if (zoneR(x, z) < 1.07 || lakeAt(x, z) || nearRoad(x, z, 14) || nearObstacle(x, z, 12) || hypot(g[0], g[1]) > 0.28) continue;
        stores.push({ id: 'qp.qollqa.' + placed, kind: 'qollqa', x, z, y: G(x, z), yaw: a + Math.PI * 0.5 });
        placed++;
      }
    }

    // Contour terraces on W/SW agricultural slopes outside town zone
    for (let i = 0; i < 20; i++) {
      const a = Math.PI * 0.65 + (i % 5) * 0.16;
      const rad = 215 + Math.floor(i / 5) * 32;
      const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
      const g = grad(x, z), sl = hypot(g[0], g[1]);
      if (zoneR(x, z) < 1.1 || lakeAt(x, z) || nearRoad(x, z, 18) || nearObstacle(x, z, 16) || sl < 0.06 || sl > 0.35) continue;
      terraces.push({ id: 'qp.terrace.' + terraces.length, kind: 'terraces', x, z, y: G(x, z), yaw: Math.atan2(-g[0], -g[1]) });
      if (terraces.length >= 10) break;
    }

    return { canals, terraces, stores };
  }

  return { make, ROADS, ZONE, CENTRE, PLAZA };
})();
