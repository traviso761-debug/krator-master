// ================================================================= KALLPAMARCA: Northern Bench & Apu's Pasture Gate
// Stage K2: Kallpamarca (~2,800 urban inhabitants at px 1097,832, ~3,537 m Dfb), laid out on core/city (KCITY.create,
// rand 'krand') over godot/data/kallpamarca/ground.json.
'use strict';

var KM_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 244;
  const RZ = 218;
  const hypot = Math.hypot;

  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 60; i++) {
      const a = (i / 60) * 2 * Math.PI;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.2) + 0.03 * Math.cos(5 * a - 0.5);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const PLAZA = { x: 0, z: 0, hx: 42, hz: 32 };

  const FIXED_CORE = [
    { id: 'km.huaca.north', kind: 'km_northern_huaca', x: -54, z: 0, yaw: Math.PI / 2, hx: 13, hz: 11, people: 24, panel: 'kallpa marka hanan' },
    { id: 'km.hall.bench', kind: 'hall', bench: 'Hanan Tiguantin', x: 0, z: -44, yaw: 0, w: 20, d: 11, hx: 12, hz: 9, people: 34, panel: 'hanan tiguantin' },
    { id: 'km.shrine.plaza', kind: 'shrine', bench: 'Hanan Tiguantin', x: 52, z: -22, yaw: -Math.PI / 2, hx: 6, hz: 6, people: 8 },
    { id: 'km.honey.0', kind: 'km_honey_store', x: -24, z: 46, yaw: Math.PI, hx: 9, hz: 8, people: 18, panel: 'wayra miski' },
    { id: 'km.honey.1', kind: 'km_honey_store', x: 24, z: 46, yaw: Math.PI, hx: 9, hz: 8, people: 16, panel: 'miski marka' },
    { id: 'km.gate.pasture', kind: 'km_pasture_gate', x: 18, z: -214, yaw: 0.0, hx: 11, hz: 9, people: 28, panel: 'apu qhawaq punku' },
  ];

  const ROADS = [
    { id: 'km.road.north', name: "the pilgrimage & expedition road north toward the Apu's Pasture", ang: -Math.PI * 0.46, from: [12, -PLAZA.hz], to: "Apu's Pasture" },
    { id: 'km.road.east', name: 'the highland track east toward Umapampa', ang: 0.24, from: [PLAZA.hx, 8], to: 'Umapampa' },
    { id: 'km.road.sw', name: 'the cloud-terrace road southwest toward Tiguantin Viejo', ang: Math.PI * 0.70, from: [-16, PLAZA.hz], to: 'Tiguantin Viejo' },
    { id: 'km.road.south', name: 'the highland trunk road south toward Guari', ang: Math.PI * 0.51, from: [0, PLAZA.hz], to: 'Guari' },
  ];

  const PEOPLE_GU = { gu_cancha_lord: 20, gu_cancha_mid: 13, gu_cancha_small: 8 };
  const VACANT = 0.04;

  const tune = () => ({
    cell: 2.5,
    rasterHalf: 420,
    maxSlope: 0.22,
    exact: true,
    width: { avenue: 8, main: 4.8, side: 3.4, alley: 2.8, highway: 8, lane: 3.0 },
    lot: { side: 1.4, setback: 1.0, rear: 1.4, inset: 1, step: 3 },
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
    civic: ['ne', 'se', 'sw', 'nw'].flatMap(q => [{ key: 'gu_cancha_lord', v: 0, near: q }, { key: 'gu_cancha_mid', v: 0, near: q }]),
    civicSpacing: 26,
    civicJitter: 10,
    voidMax: 42,
    voidIters: 8,
    voidBatch: 6,
    sideSpacing: 104,
    sideMax: 240,
    alleyFrac: 0.16,
    blindMax: 52,
    interiorDepth: 7,
    interiorRounds: 3,
    avenueSnap: 26,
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

  function findShelf(ground, lakes, streams, taken, cx, cz, minR, maxR, minSlope = 0.0, maxSlope = 0.24) {
    const grad = (x, z) => {
      const e = 6;
      return hypot((ground(x + e, z) - ground(x - e, z)) / (2 * e), (ground(x, z + e) - ground(x, z - e)) / (2 * e));
    };
    const inLake = (x, z) => (lakes || []).some(L => x > L.box[0] - 32 && x < L.box[2] + 32 && z > L.box[1] - 32 && z < L.box[3] + 32);
    const nearStream = (x, z) => (streams || []).some(S => (S.pts || []).some(p => hypot(x - p[0], z - p[1]) < 36));
    const nearTaken = (x, z) => taken.some(t => hypot(x - t.x, z - t.z) < ((t.r == null ? 32 : t.r)));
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
          PLAN.site = [{ id: 0, name: 'Kallpamarca', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED_CORE) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'northern bench shoulder, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'Northern Huaca, Hanan Bench, Pasture Gate, Honey Vaults'); } },
      { name: 'districts', run() { SL.note(2, 'Huaca Plaza, Bench Quarter & Charcoal Rim'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'four avenues from plaza'); } },
      { name: 'highways', run() { SL.note(4, "Apu's Pasture, Umapampa, Viejo & Guari gates"); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'Pasture Gate on northern road'); } },
    ].concat(KCITY.defaultSteps().slice(6)).concat([
      {
        name: 'lanes into the blocks',
        run() {
          const R = SL.R, rs = SL.stream(20261218), live = () => PLAN.lots.filter(L => L.died == null).length, n0 = live(), half = TUNE.width.lane / 2 + 0.4;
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
          const VOID_R = 7.5;
          for (let round = 0; round < 4; round++) {
            const cands = [];
            for (let x = -RX * 1.1; x <= RX * 1.1; x += 8) {
              for (let z = -RZ * 1.1; z <= RZ * 1.1; z += 8) {
                if (voidAt(x, z, VOID_R)) cands.push([x, z, rs.rnd()]);
              }
            }
            cands.sort((a, b) => a[2] - b[2]);
            for (const c of cands) {
              if (!voidAt(c[0], c[1], VOID_R)) continue;
              const q = KCITY.site.nearestWay([c[0], c[1]]);
              if (!q || q.d > 82) continue;
              const L = hypot(c[0] - q.p[0], c[1] - q.p[1]), d = [(c[0] - q.p[0]) / L, (c[1] - q.p[1]) / L];
              let t = L;
              while (t < 96) {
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
        return clamp(1.0 - 0.96 * r + 0.08 * slFbm(p[0] / 60 + 1, p[1] / 60 + 2, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [78, -72], se: [78, 72], sw: [-78, 72], nw: [-78, -72] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'kallpamarca',
      tune: tune(),
      seed: o.seed == null ? 1097832 : o.seed,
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
      const people = PEOPLE_GU[L.key] || 11;
      const v = L.key.replace(/^gu_cancha_/, '');
      return {
        id: 'km.gu.' + n,
        kind: 'cancha',
        key: L.key,
        v,
        district: 'Bench Town',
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

    // Place 3 downwind ragbark charcoal & bloomery smith yards on E/NE rim outside town core
    const taken = FIXED_CORE.map(f => ({ x: f.x, z: f.z, r: 34 }));
    const charcoalYards = [];
    const yardSeeds = [[272, -110], [296, -32], [268, 92]];
    for (let i = 0; i < yardSeeds.length; i++) {
      const [cx, cz] = findShelf(o.ground, o.lakes, o.streams, taken, yardSeeds[i][0], yardSeeds[i][1], 270, 390, 0.0, 0.24);
      charcoalYards.push({
        id: 'km.charcoal.' + i,
        kind: 'km_charcoal_yard',
        x: cx,
        z: cz,
        yaw: Math.atan2(-cx, -cz) + Math.PI,
        hx: 11,
        hz: 9,
        people: 24,
      });
      taken.push({ x: cx, z: cz, r: 32 });
    }

    const allFixed = FIXED_CORE.concat(charcoalYards);
    const fixedBoxes = allFixed.map(f => ({ id: f.id, c: cornersOf(fixedBox(f)) }));

    const lots = [], dropped = [];
    const kc = fixedBoxes.map(b => b.c), kid = fixedBoxes.map(b => b.id);
    for (const r of all) {
      const C = cornersOf(r);
      let hit = C.every(inZone) ? null : 'zone edge';
      for (let i = 0; i < kc.length && !hit; i++) {
        const k = kc[i];
        const cx = (k[0][0] + k[2][0]) / 2, cz = (k[0][1] + k[2][1]) / 2;
        if (hypot(cx - r.x, cz - r.z) < (r.w + r.d) / 2 + 75 && crosses(C, k)) hit = kid[i];
      }
      if (hit) dropped.push({ id: r.id, key: r.key, why: 'crosses ' + hit });
      else { lots.push(r); kc.push(C); kid.push(r.id); }
    }

    const ways = PL.ways.filter(w => w.died == null).map(w => ({
      id: 'km.way.' + w.id,
      cls: w.cls,
      w: w.w,
      tag: w.tag || '',
      pts: w.pts.map(p => toW(p[0], p[1])),
    }));

    const out = outside(o, roads, allFixed);
    const fixed = allFixed.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));

    const byDistrict = { 'Bench Town': 0, 'Pasture Gate': 0, 'Charcoal Rim': 0 };
    const byKey = {};
    let totalPeople = 0;
    for (const L of lots) {
      totalPeople += L.people;
      byDistrict['Bench Town'] += L.people;
      byKey[L.key] = (byKey[L.key] || 0) + 1;
    }
    for (const f of fixed) {
      const fp = f.people || 0;
      if (fp > 0) {
        totalPeople += fp;
        if (f.id.startsWith('km.charcoal')) byDistrict['Charcoal Rim'] += fp;
        else if (f.id === 'km.gate.pasture') byDistrict['Pasture Gate'] += fp;
        else byDistrict['Bench Town'] += fp;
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
      spring: out.spring,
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
      const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]), w = 1 + 0.05 * Math.sin(3 * a + 0.2) + 0.03 * Math.cos(5 * a - 0.5);
      return hypot((x - CENTRE[0]) / (RX * w), (z - CENTRE[1]) / (RZ * w));
    };
    const grad = (x, z) => {
      const e = 4;
      return [(G(x + e, z) - G(x - e, z)) / (2 * e), (G(x, z + e) - G(x, z - e)) / (2 * e)];
    };
    const unit = v => { const l = hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
    const nearRoad = (x, z, r) => roads.some(R => {
      const e = [R.x, R.z], f = [R.x * 1.6, R.z * 1.6], dx = f[0] - e[0], dz = f[1] - e[1], l2 = dx * dx + dz * dz;
      const t = Math.max(0, Math.min(1, ((x - e[0]) * dx + (z - e[1]) * dz) / l2));
      return hypot(x - e[0] - t * dx, z - e[1] - t * dz) < r;
    });
    const nearObstacle = (x, z, r) => fixedAll.some(f => hypot(x - f.x, z - f.z) < r + Math.max((f.hx == null ? 8 : f.hx), (f.hz == null ? 8 : f.hz)));

    let spring = null;
    const sp = (o.springs || [])[0];
    if (sp) {
      const dn = sp.down ? unit(sp.down) : unit([-sp.x, -sp.z]);
      const bx = -14, bz = -PLAZA.hz + 5;
      spring = {
        house: { id: 'km.spring.house', kind: 'spring_house', x: sp.x, z: sp.z, yaw: Math.atan2(dn[0], dn[1]), hx: 3.5, hz: 3.5 },
        basin: { id: 'km.basin', kind: 'basin', x: bx, z: bz, yaw: 0, hx: 5.0, hz: 3.4 },
      };
      const sx0 = sp.x + dn[0] * 4.4, sz0 = sp.z + dn[1] * 4.4;
      const sx1 = bx, sz1 = bz - 3.6;
      const L = hypot(sx1 - sx0, sz1 - sz0), N = Math.max(12, Math.round(L / 10));
      const pts = [];
      let lv = G(sp.x, sp.z) + 0.35;
      for (let i = 0; i <= N; i++) {
        const x = sx0 + ((sx1 - sx0) * i) / N, z = sz0 + ((sz1 - sz0) * i) / N;
        lv = Math.min(lv - 0.01, G(x, z) + 0.55);
        pts.push([x, z, lv]);
      }
      for (let i = 0; i + 2 < pts.length; i += 2) {
        const a = pts[i], b = pts[i + 2], dx = b[0] - a[0], dz = b[1] - a[1], len = hypot(dx, dz);
        canals.push({
          id: 'km.canal.spring.' + (i / 2),
          canal: 'km.canal.spring',
          kind: 'canal',
          x: (a[0] + b[0]) / 2,
          z: (a[1] + b[1]) / 2,
          yaw: Math.atan2(-dz, dx),
          len: len + 0.6,
          level: (a[2] + b[2]) / 2,
          w: 0.9,
        });
      }
    }

    // 14 round qollqa expedition supply stores on NW terrace rise
    let placed = 0;
    for (let row = 0; row < 4 && placed < 14; row++) {
      const baseA = -Math.PI * 0.78 + row * 0.11;
      for (let col = 0; col < 5 && placed < 14; col++) {
        const a = baseA + col * 0.08;
        const rad = 268 + row * 20;
        const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
        const g = grad(x, z);
        if (zoneR(x, z) < 1.07 || lakeAt(x, z) || nearRoad(x, z, 14) || nearObstacle(x, z, 12) || hypot(g[0], g[1]) > 0.28) continue;
        stores.push({ id: 'km.qollqa.' + placed, kind: 'qollqa', x, z, y: G(x, z), yaw: a + Math.PI * 0.5 });
        placed++;
      }
    }

    // 12 drystone frostroot/frostoat terraces on sheltered W/SW slopes
    for (let i = 0; i < 24; i++) {
      const a = Math.PI * 0.64 + (i % 6) * 0.14;
      const rad = 265 + Math.floor(i / 6) * 32;
      const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
      const g = grad(x, z), sl = hypot(g[0], g[1]);
      if (zoneR(x, z) < 1.10 || lakeAt(x, z) || nearRoad(x, z, 18) || nearObstacle(x, z, 16) || sl < 0.05 || sl > 0.35) continue;
      terraces.push({ id: 'km.terrace.' + terraces.length, kind: 'terraces', x, z, y: G(x, z), yaw: Math.atan2(-g[0], -g[1]) });
      if (terraces.length >= 12) break;
    }

    return { spring, canals, terraces, stores };
  }

  return { make, ROADS, ZONE, CENTRE, PLAZA };
})();
