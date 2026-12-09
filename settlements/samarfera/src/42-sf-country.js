// ================================================================= SAMARFERA: 4 roads, 5 hamlets, 2 crest txabola camps & 2 Summer Fair tent camps
'use strict';

var SF_COUNTRY = (function () {
  const hypot = Math.hypot;

  // Targets in Samarfera's frame ((px - 1094, py - 990) * 2000)
  const TOWNS = {
    Airuna: [-124000, 120000],
    Furtxa: [-112000, 68000],
    Nurzkeita: [-20000, -72000],
    Uintarfera: [-28000, 124000],
  };

  const EDGE = 34000;
  const KIND = { hw: 3, grade: 0.13 };

  const ROAD_SLOTS = {
    'sf.road.sw': [{ focus: 'ranch', dMin: 1200, dMax: 3200 }, { focus: 'farming', dMin: 3800, dMax: 7200 }],
    'sf.road.west': [{ focus: 'ranch', dMin: 1300, dMax: 4000 }],
    'sf.road.north': [{ focus: 'ranch', dMin: 1400, dMax: 4400 }],
    'sf.road.south': [{ focus: 'ranch', dMin: 1400, dMax: 4600 }],
  };

  const CAMP_SPECS = [
    { focus: 'summer_pasture', bearing: -0.42, minD: 1500, maxD: 4000, households: 2 },
    { focus: 'shearing', bearing: 2.30, minD: 1700, maxD: 4400, households: 3 },
  ];

  const goal = t => {
    const p = TOWNS[t] || [-124000, 120000];
    const L = hypot(p[0], p[1]);
    return L <= EDGE ? { x: p[0], z: p[1], r: 300, inside: true } : { x: (p[0] / L) * EDGE, z: (p[1] / L) * EDGE, r: 0, inside: false };
  };

  function make(o) {
    const G = o.ground;
    const roads = [], hamlets = [], camps = [], fair_camps = [];
    const census = { people: 0, hamlets: 0, camps: 0, campPeople: 0, fairCamps: 0, fairCampPeople: 0, byFocus: {} };

    ROADS.kind('samarfera-drove', KIND);
    for (const R of o.roads) {
      const g = goal(R.to);
      const r = ROADS.route({ name: 'Samarfera', x: R.x, z: R.z, r: 0 }, { name: R.to, x: g.x, z: g.z, r: g.r }, { kind: 'samarfera-drove' });
      if (r.error) {
        roads.push({ id: R.id.replace('sf.road', 'sf.roadout'), from: R.id, to: R.to, error: r.error });
        continue;
      }
      const pts = [[R.x, R.z, G(R.x, R.z)]].concat(r.pts.filter((p, i) => i > 0 || hypot(p[0] - R.x, p[1] - R.z) > 4));
      roads.push({
        id: R.id.replace('sf.road', 'sf.roadout'), from: R.id, to: R.to, reaches: g.inside,
        w: 2 * KIND.hw, grade: KIND.grade, pts, length_m: r.length_m, climb_m: r.climb_m, maxGrade: r.maxGrade,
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
      const b = KHAMLET.CULTURES.hill_talei.boxes[k];
      return b ? { key: k, w: b.w, d: b.d, h: b.h } : null;
    };
    const okGround = (x, z) => Math.abs(x) < 8800 && Math.abs(z) < 8800 && !lakeAt(x, z) && wetAt(x, z) < 0.72 && flatAt(x, z, 0.28) && nearRoad(x, z) > 8;

    let hi = 0;
    for (const R of roads) {
      if (!R.pts) continue;
      for (const slot of (ROAD_SLOTS[R.from] || [])) {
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
            for (const off of [140, -140, 240, -240, 360, -360, 520, -520]) {
              const q = [p[0] + n[0] * off, p[1] + n[1] * off];
              if (Math.abs(q[0]) > 8500 || Math.abs(q[1]) > 8500 || lakeAt(q[0], q[1])) continue;
              if (hypot(q[0], q[1]) < 620) continue;
              if (flatAt(q[0], q[1], 0.26) && nearRoad(q[0], q[1]) > 26) { cands.push([q, p]); break; }
            }
          }
        }
        const id = 'sf.hamlet.' + hi;
        let v = null, tried = 0, site = null, link = null;
        for (const [q, p] of cands) {
          if (tried >= 20) break;
          if (hamlets.some(h => h.site && hypot(q[0] - h.site.x, q[1] - h.site.z) < 620)) continue;
          if (site && hypot(q[0] - site[0], q[1] - site[1]) < 240) continue;
          tried++;
          site = q; link = p;
          v = KHAMLET.village({
            id, world: 1094990 + hi * 17, culture: 'hill_talei', focus,
            site: { x: q[0], z: q[1] }, link: { x: p[0], z: p[1] },
            popMax: 185, dims: hDims, siteReach: 640, ground: { ok: okGround },
          });
          if (!v.error) break;
        }
        if (!v || v.error) { hamlets.push({ id, road: R.id, focus, error: v ? v.error : 'no site', tried }); continue; }
        hi++;
        hamlets.push({
          id, road: R.id, focus, site: { x: v.site.x, z: v.site.z }, link: { x: link[0], z: link[1] },
          people: v.census.pop,
          records: v.records.map(r => ({ id: r.id, key: r.key, role: r.role, x: r.x, z: r.z, y: G(r.x, r.z), ry: r.ry, w: r.w, d: r.d })),
          tried,
          lanes: (v.lanes || []).map(l => ({ pts: (l.pts || []).map(q => [q[0], q[1]]), w: l.w || KHAMLET.TUNE.laneW }))
            .concat([{ pts: [[v.site.x, v.site.z], [link[0], link[1]]], w: 4, spur: true }]),
        });
        census.people += v.census.pop;
        census.hamlets++;
        census.byFocus[focus] = (census.byFocus[focus] || 0) + 1;
      }
    }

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
    const okCamp = (x, z) => Math.abs(x) < 8600 && Math.abs(z) < 8600 && !lakeAt(x, z) && wetAt(x, z) < 0.72 && flatAt(x, z, 0.25) && nearRoad(x, z) > 45 && !nearHamlet(x, z, 360);

    for (let ci = 0; ci < CAMP_SPECS.length; ci++) {
      const sp = CAMP_SPECS[ci];
      const prog = KCAMP.tentProgram({
        id: 'sf_prog_' + ci, culture: 'jimjam', households: sp.households, sleeping: 1,
        chief: true, council: false, trades: ['cheese'], supply: 1, trade: 0, guard: 0, mess: 0, stable: 1, latrine: 0,
      });
      let pitched = null;
      for (let r = sp.minD; r <= sp.maxD && !pitched; r += 260) {
        for (const da of [0, 0.18, -0.18, 0.38, -0.38]) {
          const ang = sp.bearing + da, sx = Math.cos(ang) * r, sz = Math.sin(ang) * r;
          if (!okCamp(sx, sz) || nearCamp(sx, sz, 560)) continue;
          const P = KCAMP.pitch({
            id: 'sf.camp.' + ci, world: 1094990 + ci * 31, culture: prog.culture, program: prog.program,
            site: { x: sx, z: sz }, dims: campDims, ground: { ok: okCamp }, way: [-Math.cos(ang), -Math.sin(ang)], formation: 'ring', common: 10, gap: 1.8,
          });
          if (!P.error && P.short.length === 0) {
            const chk = KCAMP.check(P, { ok: okCamp });
            if (chk.overlaps === 0 && chk.offGround === 0) { pitched = P; break; }
          }
        }
      }
      if (pitched) {
        const cc = KCAMP.census({ id: 'sf.camp.' + ci, world: 1094990 + ci * 31, culture: prog.culture, program: prog.program });
        camps.push({
          id: pitched.id, focus: sp.focus, culture: 'hill_talei',
          site: { x: pitched.site.x, z: pitched.site.z, y: G(pitched.site.x, pitched.site.z) },
          hearth: { x: pitched.hearth.x, z: pitched.hearth.z, y: G(pitched.hearth.x, pitched.hearth.z) },
          people: cc.pop,
          records: pitched.records.map(r => ({
            id: r.id, key: r.key, roleKind: r.kind, kind: r.kind === 'pen' ? 'fold' : 'fair_tent',
            focus: sp.focus, x: r.x, z: r.z, y: G(r.x, r.z), ry: r.ry, w: r.w, d: r.d, h: r.h,
          })),
        });
        census.camps++;
        census.campPeople += cc.pop;
      }
    }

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
    const nearFixed = (x, z, minD) => (o.fixed || []).some(f => hypot(x - f.x, z - f.z) < Math.max((f.hx == null ? 8 : f.hx), (f.hz == null ? 8 : f.hz)) + minD);
    const nearFair = (x, z, minD) => fair_camps.some(fc => fc.site && hypot(x - fc.site.x, z - fc.site.z) < minD);
    const okFairGround = (x, z) =>
      !inPoly(o.zone, x, z) && !lakeAt(x, z) && wetAt(x, z) < 0.72 && flatAt(x, z, 0.25) &&
      !nearFixed(x, z, 24) && !nearSegList(o.ways, x, z, 12) && !nearSegList(roads, x, z, 12);

    const FAIR_SPECS = [
      { id: 'sf.fair_camp.east', focus: 'summer_fair', base: [168, -42], bearings: [-0.3, -0.7, 0.2], households: 4, trade: 1, stable: 1 },
      { id: 'sf.fair_camp.se', focus: 'summer_fair', base: [158, 72], bearings: [0.4, 0.8, -0.1], households: 3, trade: 1, stable: 1 },
    ];
    for (let fi = 0; fi < FAIR_SPECS.length; fi++) {
      const fs = FAIR_SPECS[fi];
      const prog = KCAMP.tentProgram({
        id: 'sf_fair_prog_' + fi, culture: 'jimjam', households: fs.households, sleeping: 1,
        chief: true, council: false, trades: ['cheese'], supply: 1, trade: fs.trade, guard: 0, mess: 0, stable: fs.stable, latrine: 0,
      });
      let pitched = null;
      for (let rad = 0; rad <= 160 && !pitched; rad += 18) {
        for (const ang of fs.bearings) {
          const sx = fs.base[0] + Math.cos(ang) * rad, sz = fs.base[1] + Math.sin(ang) * rad;
          if (!okFairGround(sx, sz) || nearFair(sx, sz, 48)) continue;
          const P = KCAMP.pitch({
            id: fs.id, world: 1094990 + 500 + fi * 29, culture: prog.culture, program: prog.program,
            site: { x: sx, z: sz }, dims: campDims, ground: { ok: okFairGround }, way: [-1, 0], formation: 'ring', common: 10, gap: 2.0,
          });
          if (!P.error && P.short.length === 0) {
            const chk = KCAMP.check(P, { ok: okFairGround });
            if (chk.overlaps === 0 && chk.offGround === 0) { pitched = P; break; }
          }
        }
      }
      if (pitched) {
        const cc = KCAMP.census({ id: fs.id, world: 1094990 + 500 + fi * 29, culture: prog.culture, program: prog.program });
        fair_camps.push({
          id: pitched.id, focus: fs.focus, festival: true, culture: 'hill_talei',
          site: { x: pitched.site.x, z: pitched.site.z, y: G(pitched.site.x, pitched.site.z) },
          hearth: { x: pitched.hearth.x, z: pitched.hearth.z, y: G(pitched.hearth.x, pitched.hearth.z) },
          people: cc.pop,
          records: pitched.records.map(r => ({
            id: r.id, key: r.key, roleKind: r.kind, kind: r.kind === 'pen' ? 'fold' : 'fair_tent',
            focus: fs.focus, festival: true, x: r.x, z: r.z, y: G(r.x, r.z), ry: r.ry, w: r.w, d: r.d, h: r.h,
          })),
        });
        census.fairCamps++;
        census.fairCampPeople += cc.pop;
      }
    }

    return { roads, hamlets, camps, fair_camps, census };
  }

  return { make, TOWNS, EDGE };
})();
