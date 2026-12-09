// ================================================================= UMAPAMPA: High-Puna Sanctuary, Jimjamite Quarter & Fairs
// Stages U2 (settlements/umapampa/PLAN.md): Umapampa (~4,500 permanent people — larger than the high puna's bare
// agricultural capacity due to its religious center's draw — plus +1,200..3,500 Double Bright / Rust-Cinder pilgrims),
// laid out on core/city (KCITY.create, rand 'krand') over godot/data/umapampa/ground.json.
//
// DISTRICTS:
//   - Guari Core & Expedition Yard (W, SW, S, NW: Guari canchas, Hatun Puna hall, 24 qollqa granaries, Pasture gate)
//   - Jimjamite Quarter: Umapampa-Pēṭṭai (NE arc toward Sanctuary Ridge: ~1,200..1,400 residents in banded-lime &
//     copper-cupola compounds, dharmashala hostels, Almanac Press, Bright Tea Hall, and Eighty-One Second Hearth)
//   - Lunar Megalith Sanctuary Ridge (NE plateau shelf outside built lanes: 13-stone lunar Megalith circle, Vigil Hall,
//     Moon-Mirror Basin, Companion/Rust/Cinder Observatory & Historians' Watch-Cell)
//   - Foreign Factor Row (SE plaza & Quarter border: Talia, Dasri, and Yuni factor compounds)
//   - Bright-Fair & Red-Pass Maidan (SE road fork outside built zone: 12 permanent fair piers + watering basin)
'use strict';

var UM_TOWN = (function () {
  const CENTRE = [0, 0];
  const RX = 292;
  const RZ = 250;
  const hypot = Math.hypot;

  const ZONE = (() => {
    const out = [];
    for (let i = 0; i < 60; i++) {
      const a = (i / 60) * 2 * Math.PI;
      const w = 1 + 0.05 * Math.sin(3 * a + 0.8) + 0.03 * Math.cos(5 * a - 0.3);
      out.push([CENTRE[0] + RX * w * Math.cos(a), CENTRE[1] + RZ * w * Math.sin(a)]);
    }
    return out;
  })();

  const PLAZA = { x: 0, z: 0, hx: 52, hz: 40 };

  const FIXED = [
    { id: 'um.hall.hatun-puna', kind: 'hall', bench: 'Hatun Puna', x: -64, z: 0, yaw: Math.PI / 2, w: 20, d: 11, hx: 12, hz: 10, panel: 'hatun puna umapampa' },
    { id: 'um.shrine.plaza', kind: 'shrine', bench: 'Hatun Puna', x: -24, z: 49, yaw: Math.PI, hx: 6, hz: 6 },
    { id: 'um.press', kind: 'jj_press_hall', x: 18, z: -50, yaw: 0, hx: 12, hz: 9, people: 45, plaque: 'Iru-Velhi Rastu-Piri Pirasu.' },
    { id: 'um.dharmashala.plaza', kind: 'jj_dharmashala', x: 66, z: -12, yaw: -Math.PI / 2, hx: 13, hz: 11, people: 70, plaque: 'Umapampa-Pēttai Daramasālā.' },
    { id: 'um.factor.talia', kind: 'jj_factor_house', style: 'talia', x: 64, z: 22, yaw: -Math.PI / 2, hx: 11, hz: 8, people: 38, plaque: 'Tāliyā Vānipam.' },
    { id: 'um.factor.dasri', kind: 'jj_factor_house', style: 'dasri', x: 34, z: 50, yaw: Math.PI, hx: 11, hz: 8, people: 32, plaque: 'Tasri Uppu-Vānipam.' },
    { id: 'um.factor.yuni', kind: 'jj_factor_house', style: 'yuni', x: 4, z: 50, yaw: Math.PI, hx: 11, hz: 8, people: 28, plaque: 'Yūni Kāntam.' },
    { id: 'um.dharmashala.quarter', kind: 'jj_dharmashala', x: 120, z: -102, yaw: -Math.PI * 0.75, hx: 13, hz: 11, people: 65, plaque: 'Vēlhu-Pēttai Daramasālā.' },
    { id: 'um.hearth.eightyone', kind: 'jj_hearth_tea', heresy: true, x: 56, z: -148, yaw: 0.25, hx: 10, hz: 9, people: 28, plaque: 'Enpattu-Onru Irantām Tī.' },
    { id: 'um.tea.bright', kind: 'jj_hearth_tea', heresy: false, x: 132, z: -40, yaw: -Math.PI / 2, hx: 9, hz: 8, people: 22, plaque: 'Iru-Velhi Thī-Hōlh.' },
    { id: 'um.gate.pasture', kind: 'gu_warden_gate', x: 0, z: -292, yaw: 0, hx: 10, hz: 6, people: 24, panel: 'hatun puna apu kancha' },
  ];

  // Anchor Sanctuary coords (tuned around NE shelf if ground check requests nudge inside UM_TOWN.make)
  const SANCTUARY_OFFSET = [215, -205];

  const ROADS = [
    { id: 'um.road.north', name: "the north road to the Apu's Pasture", ang: -Math.PI / 2, from: [0, -PLAZA.hz], to: "Apu's Pasture" },
    { id: 'um.road.sanctuary', name: 'the sanctuary way through Umapampa-Pettai', ang: -Math.PI / 4, from: [44, -34], to: 'Lunar Sanctuary Ridge' },
    { id: 'um.road.maidan', name: 'the east fair road toward Chakipunku', ang: Math.PI / 4, from: [46, 32], to: 'Chakipunku' },
    { id: 'um.road.south', name: 'the south grain road toward Kallpamarca', ang: Math.PI * 0.62, from: [-18, PLAZA.hz], to: 'Kallpamarca' },
  ];

  const PEOPLE_GU = { gu_cancha_lord: 22, gu_cancha_mid: 14, gu_cancha_small: 9 };
  const PEOPLE_JJ = { jj_puna_lord: 25, jj_puna_mid: 16, jj_puna_small: 10 };
  const JJ_MAP = { gu_cancha_lord: 'jj_puna_lord', gu_cancha_mid: 'jj_puna_mid', gu_cancha_small: 'jj_puna_small' };

  const inQuarter = (x, z) => {
    const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]);
    return a >= -Math.PI / 2 - 0.14 && a <= 0.22;
  };

  const VACANT = 0.03;

  const tune = () => ({
    cell: 2.5,
    rasterHalf: 520,
    maxSlope: 0.18,
    exact: true,
    width: { avenue: 9, main: 5.2, side: 3.6, alley: 3.0, highway: 9, lane: 3.2 },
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
    civic: ['ne', 'se', 'sw', 'nw'].flatMap(q => Array.from({ length: 4 }, () => ({ key: 'gu_cancha_lord', v: 0, near: q }))),
    civicSpacing: 28,
    civicJitter: 11,
    voidMax: 54,
    voidIters: 10,
    voidBatch: 8,
    sideSpacing: 120,
    sideMax: 200,
    alleyFrac: 0.16,
    blindMax: 60,
    interiorDepth: 8,
    interiorRounds: 2,
    avenueSnap: 26,
    ringGap: 6,
    verge: 1,
    reach: 480,
    centre: [0, 0],
    mapHalf: 520,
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

  function findGentleShelf(ground, lakes, streams, cx, cz, minR, maxR, minStreamD = 55) {
    const grad = (x, z) => {
      const e = 6;
      return hypot((ground(x + e, z) - ground(x - e, z)) / (2 * e), (ground(x, z + e) - ground(x, z - e)) / (2 * e));
    };
    const inLake = (x, z) => (lakes || []).some(L => x > L.box[0] - 40 && x < L.box[2] + 40 && z > L.box[1] - 40 && z < L.box[3] + 40 && ground(x, z) < L.level + 2);
    const nearStream = (x, z) => (streams || []).some(S => (S.pts || []).some(p => hypot(x - p[0], z - p[1]) < minStreamD));
    let best = [cx, cz, 1e9];
    for (let dx = -160; dx <= 160; dx += 20) {
      for (let dz = -160; dz <= 160; dz += 20) {
        const x = cx + dx, z = cz + dz;
        const r = hypot(x, z);
        if (r < minR || r > maxR || inLake(x, z) || nearStream(x, z)) continue;
        const sl = Math.max(grad(x, z), grad(x + 22, z), grad(x - 22, z), grad(x, z + 22), grad(x, z - 22));
        const sc = sl * 100 + hypot(x - cx, z - cz) * 0.05;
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
          PLAN.site = [{ id: 0, name: 'Umapampa', role: 'zone', poly: zoneL }];
          PLAN.zone = zoneL;
          const land = KCITY.site.zoneRaster(R, zoneL, { dry: -1e9, maxSlope: TUNE.maxSlope, h: groundL });
          const px = PLAZA.hx + 3, pz = PLAZA.hz + 3;
          R.stampPoly([[-px, -pz], [px, -pz], [px, pz], [-px, pz]].map(p => toL(p[0], p[1])), OCC.HARD, -1);
          for (const f of FIXED) {
            const C = cornersOf(Object.assign(fixedBox(f), { w: 2 * f.hx + 4, d: 2 * f.hz + 4 }));
            R.stampPoly(C.map(p => toL(p[0], p[1])), OCC.HARD, -1);
          }
          SL.minSpacing = KCITY.site.minSpacing();
          SL.note(0, 'puna sanctuary basin, ' + land + ' cells');
        },
      },
      { name: 'landmarks', run() { SL.note(1, 'plaza, Hatun Puna hall, Almanac Press, dharmashalas, factor row, Eighty-One hearth'); } },
      { name: 'districts', run() { SL.note(2, 'Guari Core & Umapampa-Pettai (Jimjamite Quarter)'); } },
      { name: 'avenues', run() { for (const r of roads) SL.addWay('avenue', avenue(r), 3, { tag: r.name }); SL.note(3, 'four avenues from plaza'); } },
      { name: 'highways', run() { SL.note(4, 'Pasture, Sanctuary, Chakipunku, and Kallpamarca approaches'); } },
      { name: 'the wall and its gates', run() { PLAN.gates = roads.map(r => ({ id: r.id, x: toL(r.x, r.z)[0], z: toL(r.x, r.z)[1] })); SL.note(5, 'open highland sanctuary'); } },
    ].concat(KCITY.defaultSteps().slice(6)).concat([
      {
        name: 'lanes into the blocks',
        run() {
          const R = SL.R, rs = SL.stream(20261202), live = () => PLAN.lots.filter(L => L.died == null).length, n0 = live(), half = TUNE.width.lane / 2 + 0.4;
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
          const VOID_R = 8.5;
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
              if (!q || q.d > 90) continue;
              const L = Math.hypot(c[0] - q.p[0], c[1] - q.p[1]), d = [(c[0] - q.p[0]) / L, (c[1] - q.p[1]) / L];
              let t = L;
              while (t < 110) {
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
              const w = SL.addWay('lane', pts, 13, { tag: 'quarter lane' });
              lanes++;
              [-1, 1].forEach(side => SL.lineLots(w, side, SL.choosers.alley, 13));
            }
          }
          SL.note(13, lanes + ' inner lanes, ' + (live() - n0) + ' compounds more');
        },
      },
    ]);

    const rules = {
      wealth: p => {
        const w = toW(p[0], p[1]), r = hypot(w[0] / RX, w[1] / RZ);
        return clamp(1.08 - 1.0 * r + 0.08 * slFbm(p[0] / 70 + 2, p[1] / 70 - 3, 2), 0, 1);
      },
      vacant: (p, rs) => rs.chance(VACANT),
      near: Object.fromEntries(Object.entries({ ne: [85, -85], se: [90, 80], sw: [-80, 90], nw: [-85, -85] }).map(([k, q]) => [k, c => hypot(c.p[0] - q[0], c.p[1] - q[1])])),
    };

    const Ci = KCITY.create({
      name: 'umapampa',
      tune: tune(),
      seed: o.seed == null ? 20261202 : o.seed,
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
      const jj = inQuarter(w[0], w[1]);
      const key = jj ? (JJ_MAP[L.key] || 'jj_puna_mid') : L.key;
      const fd = o.dims(key);
      const people = jj ? (PEOPLE_JJ[key] || 16) : (PEOPLE_GU[key] || 12);
      const v = key.replace(/^gu_cancha_/, '').replace(/^jj_puna_/, '');
      return {
        id: (jj ? 'um.jj.' : 'um.gu.') + n,
        kind: jj ? 'jj_puna_house' : 'cancha',
        key,
        v,
        district: jj ? 'Umapampa-Pettai' : 'Guari Core',
        cls: L.cls,
        x: w[0],
        z: w[1],
        y: groundL(L.x, L.z),
        ry: L.ry,
        w: fd ? fd.w : L.w,
        d: fd ? fd.d : L.d,
        people,
        plaque: jj && v === 'lord' ? 'Iru-Velhi Umapampa.' : undefined,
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

    // Place NE Lunar Megalith Sanctuary Ridge outside the Quarter on a clear gently-sloped shelf
    const sancRoad = roads.find(r => r.id === 'um.road.sanctuary');
    const sancRaw = [sancRoad.x + 78, sancRoad.z - 68];
    const [sx, sz] = findGentleShelf(o.ground, o.lakes, o.streams, sancRaw[0] || SANCTUARY_OFFSET[0], sancRaw[1] || SANCTUARY_OFFSET[1], 325, 470, 55);
    const dirS = [-(sancRoad.x - sx), -(sancRoad.z - sz)];
    const dLen = hypot(dirS[0], dirS[1]) || 1;
    const ux = dirS[0] / dLen, uz = dirS[1] / dLen; // points outward from town toward Circle
    const vx = -uz, vz = ux;                         // perpendicular along ridge

    const megaliths = [{
      id: 'um.megalith.lunar',
      kind: 'megalith',
      formation: 'circle',
      count: 13,
      radius: 26.0,
      scale: 1.05,
      state: 'intact',
      glow: 'cyan',
      cycle: 'lunar',
      revered: true,
      design_seed: 1104828,
      x: sx,
      z: sz,
      yaw: 0.0,
      hx: 34,
      hz: 34,
    }];

    const sanctFixed = [
      {
        id: 'um.vigil_hall',
        kind: 'jj_vigil_hall',
        x: sx - ux * 58,
        z: sz - uz * 58,
        yaw: Math.atan2(ux, uz),
        hx: 11,
        hz: 8,
        people: 36,
        plaque: 'Iru-Velhi Vijil Hōlh.',
      },
      {
        id: 'um.mirror_basin',
        kind: 'jj_mirror_basin',
        x: sx - ux * 48 + vx * 34,
        z: sz - uz * 48 + vz * 34,
        yaw: Math.atan2(ux, uz),
        hx: 7,
        hz: 7,
      },
      {
        id: 'um.observatory',
        kind: 'jj_observatory',
        x: sx - ux * 42 - vx * 30,
        z: sz - uz * 42 - vz * 30,
        yaw: Math.atan2(ux, uz),
        hx: 9,
        hz: 9,
        people: 26,
        plaque: 'Rastu Cindar-Piri.',
      },
      {
        id: 'um.historians_cell',
        kind: 'jj_historians_cell',
        x: sx - ux * 68 + vx * 28,
        z: sz - uz * 68 + vz * 28,
        yaw: Math.atan2(ux, uz),
        hx: 8,
        hz: 7,
        people: 8,
        plaque: 'Tiguantin Viejo Itihāsa.',
      },
      {
        id: 'um.sightline.ring_ne',
        kind: 'horizon_pylon',
        x: sx + ux * 44 + vx * 14,
        z: sz + uz * 44 + vz * 14,
        yaw: Math.atan2(ux, uz),
        hx: 3.5,
        hz: 3.5,
      },
      {
        id: 'um.sightline.veil_s',
        kind: 'horizon_pylon',
        x: sx - ux * 10 + vx * 44,
        z: sz - uz * 10 + vz * 44,
        yaw: Math.atan2(vx, vz),
        hx: 3.5,
        hz: 3.5,
      },
    ];

    const allFixed = FIXED.concat(sanctFixed);
    const fixedBoxes = allFixed.concat(megaliths).map(f => ({ id: f.id, c: cornersOf(fixedBox(f)) }));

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
      id: 'um.way.' + w.id,
      cls: w.cls,
      w: w.w,
      tag: w.tag || '',
      pts: w.pts.map(p => toW(p[0], p[1])),
    }));

    // Ceremonial Sanctuary Way linking the NE town avenue up to Vigil Hall + Mirror Basin + Megalith Circle
    ways.push({
      id: 'um.way.sanctuary_climb',
      cls: 'avenue',
      w: 6.5,
      tag: 'Sanctuary Approach',
      pts: [
        [sancRoad.x, sancRoad.z],
        [(sancRoad.x + sanctFixed[0].x) * 0.5, (sancRoad.z + sanctFixed[0].z) * 0.5],
        [sanctFixed[0].x - ux * 12, sanctFixed[0].z - uz * 12],
      ],
    });

    // SE Bright-Fair & Red-Pass Maidan: 12 permanent fair piers + watering basin along the SE exit road (clear of streams)
    const maidRoad = roads.find(r => r.id === 'um.road.maidan');
    const [mx0, mz0] = findGentleShelf(o.ground, o.lakes, o.streams, maidRoad.x + 95, maidRoad.z + 82, 310, 480, 75);
    const mrLen = hypot(mx0 - maidRoad.x, mz0 - maidRoad.z) || 1;
    const mux = (mx0 - maidRoad.x) / mrLen, muz = (mz0 - maidRoad.z) / mrLen;
    const mvx = -muz, mvz = mux;
    const mYaw = Math.atan2(mux, muz);
    const maidanStyles = ['bright', 'bright', 'rust', 'bright', 'rust', 'dasri'];
    const maidan = [];
    for (let i = 0; i < 6; i++) {
      const along = -26 + i * 11.5;
      for (const side of [-1, 1]) {
        const px = mx0 + mux * along + mvx * (side * 12.5);
        const pz = mz0 + muz * along + mvz * (side * 12.5);
        maidan.push({
          id: 'um.maidan.pier.' + (i * 2 + (side < 0 ? 0 : 1)),
          kind: 'jj_maidan_pier',
          style: maidanStyles[i],
          x: px,
          z: pz,
          y: o.ground(px, pz),
          yaw: Math.atan2(-mvx * side, -mvz * side),
        });
      }
    }
    const mbx = mx0 - mux * 38, mbz = mz0 - muz * 38;
    maidan.push({
      id: 'um.maidan.basin',
      kind: 'basin',
      x: mbx,
      z: mbz,
      y: o.ground(mbx, mbz),
      yaw: mYaw,
      level: o.ground(mbx, mbz) + 0.35,
    });
    ways.push({
      id: 'um.way.maidan_avenue',
      cls: 'avenue',
      w: 14.0,
      tag: 'Bright-Fair & Red-Pass Maidan',
      pts: [[maidRoad.x, maidRoad.z], [mx0 - mux * 32, mz0 - muz * 32], [mx0 + mux * 42, mz0 + muz * 42]],
    });

    // Outside: spring + plaza basin (if baked) & 24 Guari round qollqa granaries along the NW/W rise
    const out = outside(o, roads, ways, allFixed.concat(megaliths), maidan);

    const fixed = allFixed.map(f => Object.assign({}, f, { y: o.ground(f.x, f.z) }));
    const megaOut = megaliths.map(m => Object.assign({}, m, { y: o.ground(m.x, m.z) }));

    const extras = [];
    const byDistrict = { 'Guari Core': 0, 'Umapampa-Pettai': 0, 'Sanctuary & Factors': 0 };
    const byKey = {};
    let totalPeople = 0;
    for (const L of lots) {
      totalPeople += L.people;
      byDistrict[L.district] = (byDistrict[L.district] || 0) + L.people;
      byKey[L.key] = (byKey[L.key] || 0) + 1;
    }
    for (const f of fixed) {
      const fp = f.people || 0;
      if (fp > 0) {
        totalPeople += fp;
        if (f.id.startsWith('um.dharmashala') || f.id.startsWith('um.press') || f.id.startsWith('um.hearth') || f.id.startsWith('um.tea')) {
          byDistrict['Umapampa-Pettai'] += fp;
        } else if (f.id === 'um.gate.pasture') {
          byDistrict['Guari Core'] += fp;
        } else {
          byDistrict['Sanctuary & Factors'] += fp;
        }
      }
    }

    const census = {
      buildings: lots.length,
      fixed: fixed.length,
      stores: out.stores.length,
      maidan_piers: maidan.length - 1,
      people: totalPeople,
      byDistrict,
      byKey,
    };

    return {
      lots,
      fixed,
      extras,
      megaliths: megaOut,
      maidan,
      ways,
      roads: roads.map(r => ({ id: r.id, name: r.name, x: r.x, z: r.z, y: o.ground(r.x, r.z), to: r.to })),
      canals: out.canals,
      terraces: out.terraces,
      stores: out.stores,
      spring: out.spring,
      census,
      dropped,
      notes: PL.notes || [],
      centre: CENTRE,
      zone: ZONE,
      plaza: PLAZA,
    };
  }

  function outside(o, roads, ways, fixedAll, maidan) {
    const G = o.ground;
    const canals = [], terraces = [], stores = [];
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] - 40 && x < L.box[2] + 40 && z > L.box[1] - 40 && z < L.box[3] + 40);
    const zoneR = (x, z) => {
      const a = Math.atan2(z - CENTRE[1], x - CENTRE[0]), w = 1 + 0.05 * Math.sin(3 * a + 0.8) + 0.03 * Math.cos(5 * a - 0.3);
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
    const nearObstacle = (x, z, r) => fixedAll.some(f => hypot(x - f.x, z - f.z) < r + Math.max((f.hx == null ? 8 : f.hx), (f.hz == null ? 8 : f.hz)))
      || maidan.some(m => hypot(x - m.x, z - m.z) < r + 6);

    const sp = (o.springs || [])[0];
    let spring = null, basin = null;
    const line = [];
    const north = (ways || []).find(w => w.cls === 'avenue' && w.id === undefined ? w.tag === "the north road to the Apu's Pasture" : w.tag === "the north road to the Apu's Pasture");
    if (sp && north) {
      const av = north.pts.slice().reverse();
      basin = { id: 'um.basin', kind: 'basin', x: 0, z: -PLAZA.hz + 5, yaw: 0, hx: 5.5, hz: 3.6 };
      const pts = [[sp.x + sp.down[0] * 4.4, sp.z + sp.down[1] * 4.4]].concat(av.slice(0, -1), [[basin.x, basin.z - 3.6]]);
      for (let i = 1; i < pts.length; i++) {
        const a = pts[i - 1], b = pts[i], L = hypot(b[0] - a[0], b[1] - a[1]), n = Math.max(1, Math.round(L / 6));
        for (let k = (i === 1 ? 0 : 1); k <= n; k++) line.push([a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n]);
      }
      let lv = G(sp.x, sp.z) + 0.3;
      const lvs = [];
      for (const q of line) { lv = Math.min(lv - 0.01, G(q[0], q[1]) + 0.6); lvs.push(lv); }
      for (let i = 0; i + 2 < line.length; i += 2) {
        const a = line[i], b = line[i + 2], dx = b[0] - a[0], dz = b[1] - a[1], len = hypot(dx, dz);
        canals.push({ id: 'um.canal.spring.' + (i / 2), canal: 'um.canal.spring', kind: 'canal', x: (a[0] + b[0]) / 2, z: (a[1] + b[1]) / 2, yaw: Math.atan2(-dz, dx), len: len + 0.6, level: (lvs[i] + lvs[i + 2]) / 2, w: 0.9 });
      }
      basin.level = canals.length ? canals[canals.length - 1].level - 0.1 : G(basin.x, basin.z) + 0.3;
      spring = { id: 'um.springhouse', kind: 'springhouse', x: sp.x, z: sp.z, yaw: Math.atan2(sp.down[0], sp.down[1]), level: G(sp.x, sp.z) + 0.3, flow_ls: sp.flow_ls };
    }

    // 24 Guari round qollqa granaries along two contour arcs NW & WNW outside the town (storing imported grain + wool)
    let si = 0;
    for (let row = 0; row < 2 && stores.length < 24; row++) {
      for (let a = -2.85; a <= -1.72 && stores.length < 24; a += 0.0002) {
        const rho = 1.09 + 0.04 * row;
        const w = 1 + 0.05 * Math.sin(3 * a + 0.8) + 0.03 * Math.cos(5 * a - 0.3);
        const x = CENTRE[0] + RX * w * rho * Math.cos(a);
        const z = CENTRE[1] + RZ * w * rho * Math.sin(a);
        const step = 11 / (hypot(RX, RZ) * 0.72 * w * rho);
        const sl = hypot(...grad(x, z));
        if (sl < 0.28 && !nearRoad(x, z, 18) && !nearObstacle(x, z, 14) && !lakeAt(x, z) && zoneR(x, z) > 1.06) {
          stores.push({ id: 'um.qollqa.' + (si++), kind: 'qollqa', x, z, yaw: Math.atan2(CENTRE[0] - x, CENTRE[1] - z) });
        }
        a += step - 0.0002;
      }
    }

    for (const r of canals.concat(terraces, stores, spring ? [spring, basin] : [])) r.y = G(r.x, r.z);
    return { canals, terraces, stores, spring: spring ? { house: spring, basin } : null };
  }

  return { make, ZONE, ROADS, FIXED, CENTRE, PLAZA };
})();
