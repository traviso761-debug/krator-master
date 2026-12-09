// ================================================================= UMAPAMPA: puna roads, 18 hamlets, cairns & 12 seasonal camps (Stage U3)
// Routes Umapampa's four highland roads (core/world/42-world-roads.js), places 18 Guari/puna KHAMLET.village
// settlements (core/hamlet/ext/21-hamlet-guari.js), 6 northern Apu's Pasture boundary cairns, and 12 seasonal
// shearing / wormwick / sulfur KCAMP camps (core/camp/30-camp-pitch.js & 50-camp-tents.js).
'use strict';

var UM_COUNTRY = (function () {
  const hypot = Math.hypot;

  // Targets in Umapampa's frame ((px - 1104, py - 828) * 2000)
  const TOWNS = {
    Kallpamarca: [-14000, 8000],
    Chakipunku: [132000, 78000],
    "Apu's Pasture": [30000, -186000],
    'Lunar Sanctuary Ridge': [28000, -28000],
  };

  const EDGE = 36000;
  const KR = 320;
  const KIND = { hw: 3, grade: 0.10 };

  // 18 hamlets across the 4 corridors (within ±8,700 m mid/near drawn ground)
  const ROAD_SLOTS = {
    'um.road.south': [
      { focus: 'farming', dMin: 1400, dMax: 2900 },
      { focus: 'farming', dMin: 2950, dMax: 4450 },
      { focus: 'ranch', dMin: 4500, dMax: 6000 },
      { focus: 'farming', dMin: 6050, dMax: 7500 },
      { focus: 'ranch', dMin: 7550, dMax: 8900 },
    ],
    'um.road.north': [
      { focus: 'ranch', dMin: 1500, dMax: 3000 },
      { focus: 'ranch', dMin: 3050, dMax: 4550 },
      { focus: 'ranch', dMin: 4600, dMax: 6100 },
      { focus: 'farming', dMin: 6150, dMax: 7600 },
      { focus: 'ranch', dMin: 7650, dMax: 9000 },
    ],
    'um.road.maidan': [
      { focus: 'ranch', dMin: 1600, dMax: 3200 },
      { focus: 'farming', dMin: 3250, dMax: 4900 },
      { focus: 'ranch', dMin: 4950, dMax: 6600 },
      { focus: 'ranch', dMin: 6650, dMax: 8500 },
    ],
    'um.road.sanctuary': [
      { focus: 'ranch', dMin: 1600, dMax: 3200 },
      { focus: 'ranch', dMin: 3250, dMax: 4900 },
      { focus: 'farming', dMin: 4950, dMax: 6600 },
      { focus: 'ranch', dMin: 6650, dMax: 8500 },
    ],
  };

  const CAMP_SPECS = [
    { focus: 'wormwick', bearing: -2.35, minD: 2100, maxD: 4200, households: 3 },
    { focus: 'wormwick', bearing: -1.95, minD: 2900, maxD: 5400, households: 2 },
    { focus: 'wormwick', bearing: -2.75, minD: 3600, maxD: 6400, households: 3 },
    { focus: 'wormwick', bearing: -1.65, minD: 4400, maxD: 7400, households: 2 },
    { focus: 'shearing', bearing: 2.65, minD: 2200, maxD: 4400, households: 3 },
    { focus: 'shearing', bearing: 2.10, minD: 3000, maxD: 5600, households: 2 },
    { focus: 'shearing', bearing: -3.00, minD: 3800, maxD: 6600, households: 3 },
    { focus: 'shearing', bearing: 1.65, minD: 4200, maxD: 7400, households: 2 },
    { focus: 'sulfur', bearing: 0.25, minD: 2300, maxD: 4500, households: 2 },
    { focus: 'sulfur', bearing: 0.65, minD: 3200, maxD: 5800, households: 3 },
    { focus: 'sulfur', bearing: -0.35, minD: 3800, maxD: 6800, households: 2 },
    { focus: 'sulfur', bearing: 1.05, minD: 4500, maxD: 7600, households: 2 },
  ];

  const goal = t => {
    const p = TOWNS[t] || [0, -EDGE];
    const L = hypot(p[0], p[1]);
    return L <= EDGE
      ? { x: p[0], z: p[1], r: KR, inside: true }
      : { x: (p[0] / L) * EDGE, z: (p[1] / L) * EDGE, r: 0, inside: false };
  };

  function make(o) {
    const G = o.ground;
    const roads = [];
    const hamlets = [];
    const cairns = [];
    const camps = [];
    const census = { people: 0, hamlets: 0, camps: 0, campPeople: 0, cairns: 0, maidanCamps: 0, maidanCampPeople: 0, byFocus: {} };

    ROADS.kind('umapampa-road', KIND);
    for (const R of o.roads) {
      const g = goal(R.to);
      const r = ROADS.route(
        { name: 'Umapampa', x: R.x, z: R.z, r: 0 },
        { name: R.to, x: g.x, z: g.z, r: g.r },
        { kind: 'umapampa-road' }
      );
      if (r.error) {
        roads.push({ id: R.id.replace('um.road', 'um.roadout'), from: R.id, to: R.to, error: r.error });
        continue;
      }
      const pts = [[R.x, R.z, G(R.x, R.z)]].concat(r.pts.filter((p, i) => i > 0 || hypot(p[0] - R.x, p[1] - R.z) > 4));
      roads.push({
        id: R.id.replace('um.road', 'um.roadout'),
        from: R.id,
        to: R.to,
        reaches: g.inside,
        w: 2 * KIND.hw,
        grade: KIND.grade,
        pts,
        length_m: r.length_m,
        climb_m: r.climb_m,
        maxGrade: r.maxGrade,
      });
    }

    const wetAt = (x, z) => o.wet(x, z);
    const flatAt = (x, z, m) => {
      const e = 12;
      return hypot(G(x + e, z) - G(x - e, z), G(x, z + e) - G(x, z - e)) / (2 * e) < m;
    };
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] - 35 && x < L.box[2] + 35 && z > L.box[1] - 35 && z < L.box[3] + 35);
    const nearRoad = (x, z) => {
      let best = 1e9;
      for (const R of roads) {
        if (!R.pts) continue;
        for (let i = 1; i < R.pts.length; i++) {
          const a = R.pts[i - 1], b = R.pts[i], dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1e-9;
          const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / l2));
          best = Math.min(best, hypot(x - a[0] - t * dx, z - a[1] - t * dz));
        }
      }
      return best;
    };

    const hDims = k => {
      const b = KHAMLET.CULTURES.guari.boxes[k];
      return b ? { key: k, w: b.w, d: b.d, h: b.h } : null;
    };
    const okHamletGround = (x, z) => Math.abs(x) < 8850 && Math.abs(z) < 8850 && !lakeAt(x, z) && wetAt(x, z) < 0.65 && flatAt(x, z, 0.22) && nearRoad(x, z) > 9;

    // 1. Place all 18 highland Guari hamlets across the 4 graded roads
    let hi = 0;
    for (const R of roads) {
      if (!R.pts) continue;
      const slots = ROAD_SLOTS[R.from] || [];
      for (let si = 0; si < slots.length; si++) {
        const slot = slots[si];
        const focus = slot.focus;
        const cands = [];
        let walked = 0;
        for (let i = 1; i < R.pts.length; i++) {
          const a = R.pts[i - 1], b = R.pts[i], L = hypot(b[0] - a[0], b[1] - a[1]);
          for (let t = 0; t < L; t += 40) {
            walked += Math.min(40, L - t);
            if (walked < slot.dMin || walked > slot.dMax) continue;
            const p = [a[0] + ((b[0] - a[0]) * t) / L, a[1] + ((b[1] - a[1]) * t) / L];
            const n = [-(b[1] - a[1]) / (L || 1), (b[0] - a[0]) / (L || 1)];
            for (const off of [140, -140, 240, -240, 360, -360, 500, -500, 650, -650]) {
              const q = [p[0] + n[0] * off, p[1] + n[1] * off];
              if (Math.abs(q[0]) > 8550 || Math.abs(q[1]) > 8550 || lakeAt(q[0], q[1])) continue;
              if (hypot(q[0], q[1]) < 950) continue;
              if (flatAt(q[0], q[1], 0.20) && nearRoad(q[0], q[1]) > 30) {
                const pref = (focus === 'ranch' ? (wetAt(q[0], q[1]) > 0.3 ? 0 : 1) : 0);
                cands.push({ q, p, pref });
                break;
              }
            }
          }
        }
        cands.sort((a, b) => a.pref - b.pref);
        const id = 'um.hamlet.' + hi;
        let v = null, tried = 0, site = null, link = null;
        for (const cand of cands) {
          const q = cand.q, p = cand.p;
          if (tried >= 22) break;
          if (hamlets.some(h => h.site && hypot(q[0] - h.site.x, q[1] - h.site.z) < 880)) continue;
          if (site && hypot(q[0] - site[0], q[1] - site[1]) < 260) continue;
          tried++;
          site = q;
          link = p;
          v = KHAMLET.village({
            id,
            world: 20261202 + hi * 17,
            culture: 'guari',
            focus,
            site: { x: q[0], z: q[1] },
            link: { x: p[0], z: p[1] },
            popMax: focus === 'farming' ? 240 : 200,
            dims: hDims,
            siteReach: 620,
            ground: { ok: okHamletGround },
          });
          if (!v.error) break;
        }
        if (!v || v.error) {
          hamlets.push({ id, road: R.id, focus, error: v ? v.error : 'no site', tried });
          continue;
        }
        hi++;
        const recs = v.records.map(r => ({
          id: r.id,
          key: r.key,
          role: r.role,
          x: r.x,
          z: r.z,
          y: G(r.x, r.z),
          ry: r.ry,
          w: r.w,
          d: r.d,
        }));
        hamlets.push({
          id,
          road: R.id,
          focus,
          site: { x: v.site.x, z: v.site.z },
          link: { x: link[0], z: link[1] },
          people: v.census.pop,
          records: recs,
          tried,
          lanes: (v.lanes || [])
            .map(l => ({ pts: (l.pts || []).map(q => [q[0], q[1]]), w: l.w || KHAMLET.TUNE.laneW }))
            .concat([{ pts: [[v.site.x, v.site.z], [link[0], link[1]]], w: 4, spur: true }]),
        });
        census.people += v.census.pop;
        census.hamlets++;
        census.byFocus[focus] = (census.byFocus[focus] || 0) + 1;
      }
    }

    // 2. Place 6 Northern Apu's Pasture Boundary Cairns along um.road.north
    const northR = roads.find(r => r.from === 'um.road.north');
    if (northR && northR.pts) {
      let dist = 0;
      let nextCairn = 1100;
      for (let i = 1; i < northR.pts.length && cairns.length < 6; i++) {
        const a = northR.pts[i - 1], b = northR.pts[i], L = hypot(b[0] - a[0], b[1] - a[1]);
        for (let t = 0; t < L && cairns.length < 6; t += 40) {
          dist += Math.min(40, L - t);
          if (dist < nextCairn || dist > 8400) continue;
          const p = [a[0] + ((b[0] - a[0]) * t) / L, a[1] + ((b[1] - a[1]) * t) / L];
          const n = [-(b[1] - a[1]) / (L || 1), (b[0] - a[0]) / (L || 1)];
          for (const off of [18, -18, 26, -26]) {
            const cx = p[0] + n[0] * off, cz = p[1] + n[1] * off;
            if (!lakeAt(cx, cz) && flatAt(cx, cz, 0.26)) {
              cairns.push({
                id: 'um.cairn.' + cairns.length,
                kind: 'puna_cairn',
                x: cx,
                z: cz,
                y: G(cx, cz),
                yaw: Math.atan2(-n[0] * Math.sign(off), -n[1] * Math.sign(off)),
              });
              nextCairn = dist + 1100;
              break;
            }
          }
        }
      }
    }
    census.cairns = cairns.length;

    // 3. Place 12 seasonal wormwick / shearing / sulfur camps using core/camp KCAMP
    const tentBoxes = { ridge: [4.8, 3.8, 2.8], bell: [4.6, 4.6, 3.4], wedge: [3.2, 2.6, 2.1], fly: [5.4, 4.4, 2.6], marquee: [6.4, 4.6, 3.3], screen: [2.4, 1.4, 1.8] };
    const baseDims = pkey => {
      const q = KCAMP.tentParse(pkey);
      const m = /^tn-([a-z]+)-([sml])$/.exec(q.key || '');
      const b = tentBoxes[m ? m[1] : 'ridge'] || [4.6, 3.8, 2.8];
      const sc = m && m[2] === 'l' ? 1.18 : (m && m[2] === 's' ? 0.85 : 1.0);
      return { w: b[0] * sc, d: b[1] * sc, h: b[2] * sc };
    };
    const campDims = KCAMP.tentDims ? KCAMP.tentDims(baseDims) : baseDims;
    const nearHamlet = (x, z, minD) => hamlets.some(h => h.site && hypot(x - h.site.x, z - h.site.z) < minD);
    const nearCamp = (x, z, minD) => camps.some(c => c.site && hypot(x - c.site.x, z - c.site.z) < minD);
    const okCampGround = (x, z) => Math.abs(x) < 8600 && Math.abs(z) < 8600 && !lakeAt(x, z) && wetAt(x, z) < 0.72 && flatAt(x, z, 0.24) && nearRoad(x, z) > 45 && !nearHamlet(x, z, 360);

    for (let ci = 0; ci < CAMP_SPECS.length; ci++) {
      const sp = CAMP_SPECS[ci];
      const prog = KCAMP.tentProgram({
        id: 'um_prog_' + ci,
        culture: sp.focus === 'sulfur' ? 'generic' : 'jimjam',
        households: sp.households,
        sleeping: 1,
        chief: true,
        council: false,
        trades: [sp.focus === 'shearing' ? 'weaver' : 'hide'],
        supply: 1,
        trade: 0,
        guard: 0,
        mess: 0,
        stable: 1,
        latrine: 0,
      });
      let pitched = null;
      for (let r = sp.minD; r <= sp.maxD && !pitched; r += 320) {
        for (const da of [0, 0.14, -0.14, 0.28, -0.28, 0.45, -0.45]) {
          const ang = sp.bearing + da;
          const sx = Math.cos(ang) * r, sz = Math.sin(ang) * r;
          if (!okCampGround(sx, sz) || nearCamp(sx, sz, 620) || nearRoad(sx, sz) < 60) continue;
          const P = KCAMP.pitch({
            id: 'um.camp.' + ci,
            world: 20261202 + ci * 31,
            culture: prog.culture,
            program: prog.program,
            site: { x: sx, z: sz },
            dims: campDims,
            ground: { ok: okCampGround },
            way: [-Math.cos(ang), -Math.sin(ang)],
            formation: 'ring',
            common: 10,
            gap: 1.8,
          });
          if (!P.error && P.short.length === 0) {
            const chk = KCAMP.check(P, { ok: okCampGround });
            if (chk.overlaps === 0 && chk.offGround === 0) {
              pitched = P;
              break;
            }
          }
        }
      }
      if (pitched) {
        const cc = KCAMP.census({ id: 'um.camp.' + ci, world: 20261202 + ci * 31, culture: prog.culture, program: prog.program });
        const recs = pitched.records.map(r => ({
          id: r.id,
          key: r.key,
          roleKind: r.kind,
          kind: r.kind === 'pen' ? 'corral' : 'puna_tent',
          focus: sp.focus,
          x: r.x,
          z: r.z,
          y: G(r.x, r.z),
          ry: r.ry,
          w: r.w,
          d: r.d,
          h: r.h,
        }));
        camps.push({
          id: pitched.id,
          focus: sp.focus,
          culture: prog.culture,
          site: { x: pitched.site.x, z: pitched.site.z, y: G(pitched.site.x, pitched.site.z) },
          hearth: { x: pitched.hearth.x, z: pitched.hearth.z, y: G(pitched.hearth.x, pitched.hearth.z) },
          people: cc.pop,
          records: recs,
        });
        census.camps++;
        census.campPeople += cc.pop;
        census.byFocus['camp_' + sp.focus] = (census.byFocus['camp_' + sp.focus] || 0) + 1;
      }
    }

    // 4. Pitch 2 SE Maidan festival pilgrim camps (striped Jimjamite fair pavilions + black goat-hair Dasri nomad camp)
    const maidan_camps = [];
    const piers = (o.maidan || []).filter(m => m.kind === 'jj_maidan_pier');
    if (piers.length > 0) {
      let mx = 0, mz = 0;
      for (const p of piers) { mx += p.x; mz += p.z; }
      mx /= piers.length;
      mz /= piers.length;
      const inPoly = (pts, x, z) => {
        if (!pts || pts.length < 3) return false;
        let c = false;
        for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
          const a = pts[i], b = pts[j];
          if ((a[1] > z) !== (b[1] > z) && x < ((b[0] - a[0]) * (z - a[1])) / ((b[1] - a[1]) || 1e-9) + a[0]) c = !c;
        }
        return c;
      };
      const nearSegList = (list, x, z, minD) => {
        for (const W of list || []) {
          const pts = W.pts || [];
          for (let i = 1; i < pts.length; i++) {
            const a = pts[i - 1], b = pts[i], dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1e-9;
            const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / l2));
            if (hypot(x - a[0] - t * dx, z - a[1] - t * dz) < (W.w ? W.w * 0.5 : 4) + minD) return true;
          }
        }
        return false;
      };
      const nearStream = (x, z, minD) => (o.streams || []).some(S => (S.pts || []).some(p => hypot(x - p[0], z - p[1]) < minD));
      const nearMaidanStruct = (x, z, minD) => (o.maidan || []).some(m => hypot(x - m.x, z - m.z) < minD) ||
        (o.fixed || []).some(f => hypot(x - f.x, z - f.z) < Math.max((f.hx == null ? 8 : f.hx), (f.hz == null ? 8 : f.hz)) + minD);
      const okMaidanGround = (x, z) =>
        !inPoly(o.zone, x, z) &&
        !lakeAt(x, z) &&
        wetAt(x, z) < 0.72 &&
        flatAt(x, z, 0.24) &&
        !nearMaidanStruct(x, z, 15) &&
        !nearSegList(o.ways, x, z, 9) &&
        !nearSegList(roads, x, z, 9) &&
        !nearStream(x, z, 20);

      const MAIDAN_SPECS = [
        { id: 'um.maidan_camp.bright', focus: 'wormwick', bearings: [-0.45, -0.85, 0.0, 0.45, -1.25], households: 3, trade: 1, stable: 0 },
        { id: 'um.maidan_camp.dasri', focus: 'shearing', bearings: [1.35, 1.75, 0.95, 2.15, 0.55], households: 3, trade: 0, stable: 1 },
      ];
      for (let mi = 0; mi < MAIDAN_SPECS.length; mi++) {
        const ms = MAIDAN_SPECS[mi];
        const prog = KCAMP.tentProgram({
          id: 'um_maidan_prog_' + mi,
          culture: 'jimjam',
          households: ms.households,
          sleeping: 1,
          chief: true,
          council: false,
          trades: ['weaver'],
          supply: 1,
          trade: ms.trade,
          guard: 0,
          mess: 0,
          stable: ms.stable,
          latrine: 0,
        });
        let pitched = null;
        for (let r = 52; r <= 210 && !pitched; r += 16) {
          for (const bAng of ms.bearings) {
            const sx = mx + Math.cos(bAng) * r;
            const sz = mz + Math.sin(bAng) * r;
            if (!okMaidanGround(sx, sz)) continue;
            if (maidan_camps.some(c => hypot(sx - c.site.x, sz - c.site.z) < 55)) continue;
            const dLen = hypot(mx - sx, mz - sz) || 1;
            const P = KCAMP.pitch({
              id: ms.id,
              world: 20261209 + mi * 43,
              culture: prog.culture,
              program: prog.program,
              site: { x: sx, z: sz },
              dims: campDims,
              ground: { ok: okMaidanGround },
              way: [(mx - sx) / dLen, (mz - sz) / dLen],
              formation: 'ring',
              common: 8,
              gap: 1.5,
            });
            if (!P.error && P.short.length === 0) {
              const chk = KCAMP.check(P, { ok: okMaidanGround });
              if (chk.overlaps === 0 && chk.offGround === 0) {
                pitched = P;
                break;
              }
            }
          }
        }
        if (pitched) {
          const cc = KCAMP.census({ id: ms.id, world: 20261209 + mi * 43, culture: prog.culture, program: prog.program });
          const recs = pitched.records.map(r => ({
            id: r.id,
            key: r.key,
            roleKind: r.kind,
            kind: r.kind === 'pen' ? 'corral' : 'puna_tent',
            focus: ms.focus,
            x: r.x,
            z: r.z,
            y: G(r.x, r.z),
            ry: r.ry,
            w: r.w,
            d: r.d,
            h: r.h,
          }));
          maidan_camps.push({
            id: pitched.id,
            focus: ms.focus,
            culture: prog.culture,
            site: { x: pitched.site.x, z: pitched.site.z, y: G(pitched.site.x, pitched.site.z) },
            hearth: { x: pitched.hearth.x, z: pitched.hearth.z, y: G(pitched.hearth.x, pitched.hearth.z) },
            people: cc.pop,
            records: recs,
          });
          census.maidanCamps++;
          census.maidanCampPeople += cc.pop;
        }
      }
    }

    return { roads, hamlets, cairns, camps, maidan_camps, census };
  }

  return { make, TOWNS, EDGE };
})();
