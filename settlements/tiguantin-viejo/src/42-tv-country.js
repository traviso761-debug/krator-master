// ================================================================= TIGUANTIN VIEJO: the roads out and the hamlets (records; draws nothing)
// [G data] Stage V2 country (mirrors settlements/guari/src/42-gu-country.js): three regional roads routed on Viejo's baked
// ground by core/world's ROADS (42-world-roads.js) and Guari-culture hamlets placed by core/hamlet (KHAMLET.village,
// culture 'guari') along the roads.
var TV_COUNTRY = (function () {
  const hypot = Math.hypot;
  // Targets in Viejo's frame (px 1093,860 -> 2000 m/px): Guari ESE/S, Kallpamarca N, Iziz lowlands W/SW
  const TOWNS = {
    'Guari': [4000, 102000],
    'Kallpamarca': [8000, -106000],
    'Iziz lowlands': [-26000, 12000],
  };
  const EDGE = 34000;
  const KIND = { hw: 3, grade: 0.14 };
  const FOCI = {
    'tv.road.east': 'ranch',
    'tv.road.north': 'ranch',
    'tv.road.west': 'farming',
  };

  const goal = t => {
    const p = TOWNS[t];
    const L = hypot(p[0], p[1]);
    return L <= EDGE ? { x: p[0], z: p[1], r: 0, inside: true } : { x: (p[0] / L) * EDGE, z: (p[1] / L) * EDGE, r: 0, inside: false };
  };

  function make(o) {
    const G = o.ground, roads = [], hamlets = [], census = { people: 0, byFocus: {} };
    ROADS.kind('viejo-road', KIND);
    for (const R of o.roads) {
      const g = goal(R.to);
      const r = ROADS.route({ name: 'Tiguantin Viejo', x: R.x, z: R.z, r: 0 }, { name: R.to, x: g.x, z: g.z, r: g.r }, { kind: 'viejo-road' });
      if (r.error) {
        roads.push({ id: R.id.replace('tv.road', 'tv.roadout'), from: R.id, to: R.to, error: r.error });
        continue;
      }
      const pts = [[R.x, R.z, G(R.x, R.z)]].concat(r.pts.filter((p, i) => i > 0 || hypot(p[0] - R.x, p[1] - R.z) > 4));
      roads.push({
        id: R.id.replace('tv.road', 'tv.roadout'), from: R.id, to: R.to, reaches: g.inside,
        w: 2 * KIND.hw, grade: KIND.grade, pts, length_m: r.length_m, climb_m: r.climb_m, maxGrade: r.maxGrade,
      });
    }

    const wetAt = (x, z) => o.wet(x, z);
    const flatAt = (x, z, m) => {
      const e = 12;
      const s = hypot(G(x + e, z) - G(x - e, z), G(x, z + e) - G(x, z - e)) / (2 * e);
      return s < m;
    };
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] && x < L.box[2] && z > L.box[1] && z < L.box[3]);
    const nearRoad = (x, z) => {
      let best = 1e9;
      for (const R of roads) if (R.pts) for (let i = 1; i < R.pts.length; i++) {
        const a = R.pts[i - 1], b = R.pts[i], dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1e-9;
        const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / l2));
        best = Math.min(best, hypot(x - a[0] - t * dx, z - a[1] - t * dz));
      }
      return best;
    };
    const dims = k => {
      const b = KHAMLET.CULTURES.guari.boxes[k];
      return b ? { key: k, w: b.w, d: b.d, h: b.h } : null;
    };
    const okGround = (x, z) => !lakeAt(x, z) && flatAt(x, z, 0.16) && nearRoad(x, z) > 8;

    let hi = 0;
    for (const R of roads) {
      if (!R.pts) continue;
      const focus = FOCI[R.from];
      if (!focus) continue;
      const cands = [];
      let walked = 0;
      for (let i = 1; i < R.pts.length; i++) {
        const a = R.pts[i - 1], b = R.pts[i], L = hypot(b[0] - a[0], b[1] - a[1]);
        for (let t = 0; t < L; t += 40) {
          walked += Math.min(40, L - t);
          if (walked < 1800) continue;
          if (walked > 14000) break;
          const p = [a[0] + (b[0] - a[0]) * t / L, a[1] + (b[1] - a[1]) * t / L];
          const n = [-(b[1] - a[1]) / L, (b[0] - a[0]) / L];
          for (const off of [180, -180, 300, -300, 440, -440]) {
            const q = [p[0] + n[0] * off, p[1] + n[1] * off];
            if (lakeAt(q[0], q[1])) continue;
            if (flatAt(q[0], q[1], 0.16) && (focus === 'ranch' ? wetAt(q[0], q[1]) >= 0.0 : wetAt(q[0], q[1]) < 0.7)) {
              cands.push([q, p]);
              break;
            }
          }
        }
      }
      const id = 'tv.hamlet.' + hi;
      let v = null, tried = 0, site = null, link = null;
      for (const [q, p] of cands) {
        if (tried >= 16) break;
        if (hamlets.some(h => h.site && hypot(q[0] - h.site.x, q[1] - h.site.z) < 1500)) continue;
        if (site && hypot(q[0] - site[0], q[1] - site[1]) < 600) continue;
        tried++;
        site = q;
        link = p;
        v = KHAMLET.village({
          id, world: 20261201, culture: 'guari', focus,
          site: { x: q[0], z: q[1] }, link: { x: p[0], z: p[1] },
          popMax: focus === 'ranch' ? 110 : 140, dims, siteReach: 500, ground: { ok: okGround },
        });
        if (!v.error) break;
      }
      if (!v || v.error) {
        hamlets.push({ id, road: R.id, focus, error: v ? v.error : 'no site', tried });
        continue;
      }
      hi++;
      const recs = v.records.map(r => ({ id: r.id, key: r.key, role: r.role, x: r.x, z: r.z, y: G(r.x, r.z), ry: r.ry, w: r.w, d: r.d }));
      hamlets.push({
        id, road: R.id, focus, site: { x: v.site.x, z: v.site.z }, link: { x: link[0], z: link[1] },
        people: v.census.pop, records: recs, tried,
        lanes: (v.lanes || []).map(l => ({ pts: (l.pts || []).map(q => [q[0], q[1]]), w: l.w || KHAMLET.TUNE.laneW }))
          .concat([{ pts: [[v.site.x, v.site.z], [link[0], link[1]]], w: 4, spur: true }]),
      });
      census.people += v.census.pop;
      census.byFocus[focus] = (census.byFocus[focus] || 0) + 1;
    }
    return { roads, hamlets, census };
  }

  return { make, TOWNS, EDGE };
})();
