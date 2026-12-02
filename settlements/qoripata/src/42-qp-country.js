// ================================================================= QORIPATA: 4 highland roads, 6 hamlets & 4 seasonal ore/charcoal camps (Stage Q3)
'use strict';

var QP_COUNTRY = (function () {
  const hypot = Math.hypot;

  // Targets in Qoripata's frame ((px - 1097, py - 919) * 2000)
  const TOWNS = {
    Guari: [-4000, -16000],
    Talia: [-48000, 40000],
    Chakipunku: [146000, -104000],
    Nurzkeita: [-26000, 70000],
  };

  const EDGE = 36000;
  const KR = 320;
  const KIND = { hw: 3, grade: 0.10 };

  const ROAD_SLOTS = {
    'qp.road.north': [
      { focus: 'ranch', dMin: 1500, dMax: 3500 },
      { focus: 'farming', dMin: 4000, dMax: 6800 },
    ],
    'qp.road.south': [
      { focus: 'farming', dMin: 1600, dMax: 3600 },
      { focus: 'ranch', dMin: 4200, dMax: 7200 },
    ],
    'qp.road.east': [{ focus: 'ranch', dMin: 1800, dMax: 4400 }],
    'qp.road.west': [{ focus: 'farming', dMin: 1800, dMax: 4400 }],
  };

  const CAMP_SPECS = [
    { focus: 'charcoal', bearing: -0.65, minD: 1900, maxD: 4200, households: 2 },
    { focus: 'charcoal', bearing: 0.55, minD: 2200, maxD: 4800, households: 3 },
    { focus: 'prospector', bearing: -2.45, minD: 2100, maxD: 4600, households: 2 },
    { focus: 'prospector', bearing: 2.35, minD: 2400, maxD: 5000, households: 3 },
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
    const camps = [];
    const census = { people: 0, hamlets: 0, camps: 0, campPeople: 0, byFocus: {} };

    ROADS.kind('qoripata-road', KIND);
    for (const R of o.roads) {
      const g = goal(R.to);
      const r = ROADS.route(
        { name: 'Qoripata', x: R.x, z: R.z, r: 0 },
        { name: R.to, x: g.x, z: g.z, r: g.r },
        { kind: 'qoripata-road' }
      );
      if (r.error) {
        roads.push({ id: R.id.replace('qp.road', 'qp.roadout'), from: R.id, to: R.to, error: r.error });
        continue;
      }
      const pts = [[R.x, R.z, G(R.x, R.z)]].concat(r.pts.filter((p, i) => i > 0 || hypot(p[0] - R.x, p[1] - R.z) > 4));
      roads.push({
        id: R.id.replace('qp.road', 'qp.roadout'),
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

    // 1. Place 6 highland Guari hamlets along the 4 graded roads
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
              if (flatAt(q[0], q[1], 0.21) && nearRoad(q[0], q[1]) > 30) {
                const pref = (focus === 'ranch' ? (wetAt(q[0], q[1]) > 0.3 ? 0 : 1) : 0);
                cands.push({ q, p, pref });
                break;
              }
            }
          }
        }
        cands.sort((a, b) => a.pref - b.pref);
        const id = 'qp.hamlet.' + hi;
        let v = null, tried = 0, site = null, link = null;
        for (const cand of cands) {
          const q = cand.q, p = cand.p;
          if (tried >= 22) break;
          if (hamlets.some(h => h.site && hypot(q[0] - h.site.x, q[1] - h.site.z) < 850)) continue;
          if (site && hypot(q[0] - site[0], q[1] - site[1]) < 260) continue;
          tried++;
          site = q;
          link = p;
          v = KHAMLET.village({
            id,
            world: 1097919 + hi * 17,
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

    // 2. Pitch 4 seasonal charcoal / silver-prospector camps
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
        id: 'qp_prog_' + ci,
        culture: 'jimjam',
        households: sp.households,
        sleeping: 1,
        chief: true,
        council: false,
        trades: ['hide'],
        supply: 1,
        trade: 0,
        guard: 0,
        mess: 0,
        stable: 1,
        latrine: 0,
      });
      let pitched = null;
      for (let r = sp.minD; r <= sp.maxD && !pitched; r += 300) {
        for (const da of [0, 0.16, -0.16, 0.34, -0.34, 0.55, -0.55]) {
          const ang = sp.bearing + da;
          const sx = Math.cos(ang) * r, sz = Math.sin(ang) * r;
          if (!okCampGround(sx, sz) || nearCamp(sx, sz, 600) || nearRoad(sx, sz) < 55) continue;
          const P = KCAMP.pitch({
            id: 'qp.camp.' + ci,
            world: 1097919 + ci * 31,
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
        const cc = KCAMP.census({ id: 'qp.camp.' + ci, world: 1097919 + ci * 31, culture: prog.culture, program: prog.program });
        const recs = pitched.records.map(r => ({
          id: r.id,
          key: r.key,
          roleKind: r.kind,
          kind: r.kind === 'pen' ? 'corral' : 'qp_camp_tent',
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

    return { roads, hamlets, camps, census };
  }

  return { make, TOWNS, EDGE };
})();
