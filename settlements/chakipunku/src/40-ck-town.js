// ================================================================= CHAKIPUNKU: Eastern Lee-Slope Oasis & Dasri Salt-Fair Gate
// Stages C2: Chakipunku (~1,300 urban inhabitants at px 1170,867, ~2,376 m), laid out on core/city (KCITY.create,
// rand 'krand') over godot/data/chakipunku/ground.json.
'use strict';

var CK_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 176;
  const RZ = 156;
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

  const PLAZA = { x: 0, z: 0, hx: 36, hz: 28 };

  const FIXED_CORE = [
    { id: 'ck.huaca.salt', kind: 'ck_salt_huaca', x: -46, z: 0, yaw: Math.PI / 2, hx: 12, hz: 10, people: 14 },
    { id: 'ck.hall.bench', kind: 'hall', bench: 'Chaki Punku', x: 0, z: -38, yaw: 0, w: 18, d: 10, hx: 11, hz: 9, people: 28, panel: 'chaki punku guari' },
    { id: 'ck.guild.weighers', kind: 'hall', bench: 'Chaki Punku', x: 0, z: 38, yaw: Math.PI, w: 16, d: 10, hx: 10, hz: 8, people: 24, panel: 'kachi punku chaki' },
    { id: 'ck.shrine.plaza', kind: 'shrine', bench: 'Chaki Punku', x: 42, z: -20, yaw: -Math.PI / 2, hx: 6, hz: 6 },
    { id: 'ck.serai.dasri', kind: 'ck_dasri_serai', x: 146, z: 6, yaw: -Math.PI / 2, hx: 15, hz: 13, people: 36 },
  ];

  const ROADS = [
    { id: 'ck.road.west', name: 'the plateau road west toward Guari', ang: Math.PI * 0.85, from: [-PLAZA.hx, 8], to: 'Guari' },
    { id: 'ck.road.nw', name: 'the puna track northwest toward Umapampa', ang: -Math.PI * 0.84, from: [-PLAZA.hx, -8], to: 'Umapampa' },
    { id: 'ck.road.east', name: 'the desert track east to Dasri Nomad Country', ang: 0.0, from: [PLAZA.hx, 0], to: 'Dasri Nomad Country' },
    { id: 'ck.road.se', name: 'the oasis salt road south-southeast toward Dasri W4 Oasis', ang: Math.PI * 0.43, from: [12, PLAZA.hz], to: 'Dasri W4 Oasis' },
  ];

  const PEOPLE_GU = { gu_cancha_lord: 20, gu_cancha_mid: 13, gu_cancha_small: 8 };
  const VACANT = 0.05;

  const tune = () => ({
    cell: 2.5,
    rasterHalf: 360,
    maxSlope: 0.20,
    exact: true,
    width: { avenue: 8, main: 4.8, side: 3.4, alley: 2.8, highway: 8, lane: 3.0 },
    lot: { side: 1.5, setback: 1.0, rear: 1.5, inset: 1, step: 3 },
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
    civic: ['ne', 'se', 'sw', 'nw'].flatMap(q => [{ key: 'gu_cancha_lord', v: 0, near: q }]),
    civicSpacing: 26,
    civicJitter: 10,
    voidMax: 32,
    voidIters: 7,
    voidBatch: 5,
    sideSpacing: 112,
    sideMax: 150,
    alleyFrac: 0.14,
    blindMax: 44,
    interiorDepth: 6,
    interiorRounds: 2,
    avenueSnap: 24,
    ringGap: 6,
    verge: 1,
    reach: 320,
    centre: [0, 0],
    mapHalf: 360,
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
          PLAN.site = [{ id: 0, name: 'Chakipunku', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED_CORE) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'oasis salt-gate fan, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'Salt Huaca, Chaki Punku Bench, Weigh-House, Dasri Serai'); } },
      { name: 'districts', run() { SL.note(2, 'Salt-Fair Plaza, Oasis Quarter & Nitre Rim'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'four avenues from plaza'); } },
      { name: 'highways', run() { SL.note(4, 'Guari, Umapampa, Dasri Nomad & W4 Oasis gates'); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'open oasis gate with east caravanserai'); } },
    ].concat(KCITY.defaultSteps().slice(6)).concat([
      {
        name: 'lanes into the blocks',
        run() {
          const R = SL.R, rs = SL.stream(20261215), live = () => PLAN.lots.filter(L => L.died == null).length, n0 = live(), half = TUNE.width.lane / 2 + 0.4;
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
              if (!q || q.d > 75) continue;
              const L = hypot(c[0] - q.p[0], c[1] - q.p[1]), d = [(c[0] - q.p[0]) / L, (c[1] - q.p[1]) / L];
              let t = L;
              while (t < 85) {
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
        return clamp(1.02 - 1.0 * r + 0.08 * slFbm(p[0] / 60 + 2, p[1] / 60 - 1, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [55, -55], se: [58, 52], sw: [-55, 55], nw: [-58, -52] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'chakipunku',
      tune: tune(),
      seed: o.seed == null ? 1170867 : o.seed,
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
        id: 'ck.gu.' + n,
        kind: 'cancha',
        key: L.key,
        v,
        district: 'Oasis Town',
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

    // Place 4 saltpeter nitre leaching & solar-evaporator yards on the dry N/SE lee rim outside the residential zone
    const taken = FIXED_CORE.map(f => ({ x: f.x, z: f.z, r: 30 }));
    const nitreYards = [];
    const nitreSeeds = [[165, -135], [195, -92], [182, 118], [136, 152]];
    for (let i = 0; i < nitreSeeds.length; i++) {
      const [nx, nz] = findShelf(o.ground, o.lakes, o.streams, taken, nitreSeeds[i][0], nitreSeeds[i][1], 195, 290, 0.0, 0.24);
      nitreYards.push({
        id: 'ck.nitre.' + i,
        kind: 'ck_nitre_yard',
        x: nx,
        z: nz,
        yaw: Math.atan2(-nx, -nz) + Math.PI,
        hx: 10,
        hz: 9,
        people: 16,
      });
      taken.push({ x: nx, z: nz, r: 30 });
    }

    const allFixed = FIXED_CORE.concat(nitreYards);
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
      id: 'ck.way.' + w.id,
      cls: w.cls,
      w: w.w,
      tag: w.tag || '',
      pts: w.pts.map(p => toW(p[0], p[1])),
    }));

    const out = outside(o, roads, allFixed);
    const fixed = allFixed.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));

    const byDistrict = { 'Oasis Town': 0, 'Dasri Gate': 0, 'Nitre Rim': 0 };
    const byKey = {};
    let totalPeople = 0;
    for (const L of lots) {
      totalPeople += L.people;
      byDistrict['Oasis Town'] += L.people;
      byKey[L.key] = (byKey[L.key] || 0) + 1;
    }
    for (const f of fixed) {
      const fp = f.people || 0;
      if (fp > 0) {
        totalPeople += fp;
        if (f.id.startsWith('ck.nitre')) byDistrict['Nitre Rim'] += fp;
        else if (f.id === 'ck.serai.dasri') byDistrict['Dasri Gate'] += fp;
        else byDistrict['Oasis Town'] += fp;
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
      const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]), w = 1 + 0.05 * Math.sin(3 * a + 0.4) + 0.03 * Math.cos(5 * a - 0.3);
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

    // Contact spring-house & stone basin (from ground.json springs[0] on NE block face -> oasis terraces & plaza)
    let spring = null;
    const sp = (o.springs || [])[0];
    if (sp) {
      const dn = sp.down ? unit(sp.down) : unit([-sp.x, -sp.z]);
      const bx = -12, bz = -PLAZA.hz + 4;
      spring = {
        house: { id: 'ck.spring.house', kind: 'spring_house', x: sp.x, z: sp.z, yaw: Math.atan2(dn[0], dn[1]), hx: 3.5, hz: 3.5 },
        basin: { id: 'ck.basin', kind: 'basin', x: bx, z: bz, yaw: 0, hx: 5.0, hz: 3.4 },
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
          id: 'ck.canal.spring.' + (i / 2),
          canal: 'ck.canal.spring',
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

    // 12 round qollqa salt & grain storehouses on NW sheltered terrace rise
    let placed = 0;
    for (let row = 0; row < 3 && placed < 12; row++) {
      const baseA = -Math.PI * 0.72 + row * 0.14;
      for (let col = 0; col < 5 && placed < 12; col++) {
        const a = baseA + col * 0.08;
        const rad = 196 + row * 19;
        const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
        const g = grad(x, z);
        if (zoneR(x, z) < 1.07 || lakeAt(x, z) || nearRoad(x, z, 14) || nearObstacle(x, z, 12) || hypot(g[0], g[1]) > 0.28) continue;
        stores.push({ id: 'ck.qollqa.' + placed, kind: 'qollqa', x, z, y: G(x, z), yaw: a + Math.PI * 0.5 });
        placed++;
      }
    }

    // Irrigated emmer & pistachio oasis terraces on sheltered W/SW slopes
    for (let i = 0; i < 20; i++) {
      const a = Math.PI * 0.62 + (i % 5) * 0.16;
      const rad = 188 + Math.floor(i / 5) * 32;
      const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
      const g = grad(x, z), sl = hypot(g[0], g[1]);
      if (zoneR(x, z) < 1.10 || lakeAt(x, z) || nearRoad(x, z, 18) || nearObstacle(x, z, 16) || sl < 0.05 || sl > 0.35) continue;
      terraces.push({ id: 'ck.terrace.' + terraces.length, kind: 'terraces', x, z, y: G(x, z), yaw: Math.atan2(-g[0], -g[1]) });
      if (terraces.length >= 10) break;
    }

    return { spring, canals, terraces, stores };
  }

  return { make, ROADS, ZONE, CENTRE, PLAZA };
})();
