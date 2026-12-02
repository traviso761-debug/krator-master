// ================================================================= AIRUNA: the upland drove network, markets & hinterland (Stage A3)
// Routes the four drove & iron roads out of Airuna using core/world ROADS (42-world-roads.js), populates valley farms and
// upland herding/forge hamlets using core/hamlet (KHAMLET.village, KHAMLET.CULTURES.hill_talei), and places roadside
// Estunerrina stone circles & Uriurestuna warrior stelae.
'use strict';

var AI_COUNTRY = (function () {
  const hypot = Math.hypot;

  // Targets in Airuna's frame ((px - 1032, py - 1050) * 2000)
  const SITES = {
    Furtxa: [12000, -52000],
    Samarfera: [124000, -120000],
    Uintarfera: [96000, 4000],
    'Talia Pass': [-32000, -14000],
  };

  const EDGE = 36000;
  const KIND = { hw: 3, grade: 0.11 };
  const WAY_NAMES = [
    'aiturpa', 'uriketa', 'xeparlu', 'samarri', 'uintari', 'furtxila',
    'erretpa', 'kultela', 'lurtak', 'siaraka', 'punieta', 'merika',
  ];

  const PLANS = {
    'ai.road.west': ['farming', 'farming', 'farming'],
    'ai.road.north': ['farming', 'mining', 'mining'],
    'ai.road.northeast': ['farming', 'farming', 'ranch'],
    'ai.road.east': ['farming', 'ranch', 'ranch'],
  };

  const goal = name => {
    const p = SITES[name];
    const L = hypot(p[0], p[1]);
    return L <= EDGE ? { x: p[0], z: p[1], r: 300, inside: true } : { x: (p[0] / L) * EDGE, z: (p[1] / L) * EDGE, r: 0, inside: false };
  };

  function make(o) {
    const G = o.ground;
    const roads = [], hamlets = [], circles = [], stelae = [], megaliths = [];
    const census = { people: 0, byFocus: {} };

    ROADS.kind('talei-drove', KIND);
    for (const R of o.roads) {
      const g = goal(R.to);
      const r = ROADS.route({ name: 'Airuna', x: R.x, z: R.z, r: 0 }, { name: R.to, x: g.x, z: g.z, r: g.r }, { kind: 'talei-drove' });
      if (r.error) {
        roads.push({ id: R.id.replace('ai.road', 'ai.roadout'), from: R.id, to: R.to, error: r.error });
        continue;
      }
      const pts = [[R.x, R.z, G(R.x, R.z)]].concat(r.pts.filter((p, i) => i > 0 || hypot(p[0] - R.x, p[1] - R.z) > 4));
      roads.push({
        id: R.id.replace('ai.road', 'ai.roadout'), from: R.id, to: R.to, reaches: g.inside,
        w: 2 * KIND.hw, grade: KIND.grade, pts, length_m: r.length_m, climb_m: r.climb_m, maxGrade: r.maxGrade,
      });
    }

    const wetAt = (x, z) => o.wet(x, z);
    const flatAt = (x, z, m) => {
      const e = 12;
      return hypot(G(x + e, z) - G(x - e, z), G(x, z + e) - G(x, z - e)) / (2 * e) < m;
    };
    const lakeAt = (x, z) => (o.lakes || []).some(L => x > L.box[0] - 25 && x < L.box[2] + 25 && z > L.box[1] - 25 && z < L.box[3] + 25);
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
    const dims = k => {
      const b = KHAMLET.CULTURES.hill_talei.boxes[k];
      return b ? { key: k, w: b.w, d: b.d, h: b.h } : null;
    };
    const okGround = (x, z) => !lakeAt(x, z) && wetAt(x, z) < 0.65 && flatAt(x, z, 0.21) && nearRoad(x, z) > 8;

    let hi = 0;
    for (const R of roads) {
      if (!R.pts) continue;
      const foci = PLANS[R.from] || ['farming'];
      for (let slot = 0; slot < foci.length; slot++) {
        const focus = foci[slot];
        const dMin = 900 + slot * 2600;
        const dMax = dMin + 2400;
        const cands = [];
        let walked = 0;
        for (let i = 1; i < R.pts.length; i++) {
          const a = R.pts[i - 1], b = R.pts[i], L = hypot(b[0] - a[0], b[1] - a[1]);
          for (let t = 0; t < L; t += 45) {
            walked += Math.min(45, L - t);
            if (walked < dMin || walked > dMax) continue;
            const p = [a[0] + ((b[0] - a[0]) * t) / L, a[1] + ((b[1] - a[1]) * t) / L];
            const n = [-(b[1] - a[1]) / L, (b[0] - a[0]) / L];
            for (const off of [140, -140, 240, -240, 360, -360, 480, -480]) {
              const q = [p[0] + n[0] * off, p[1] + n[1] * off];
              if (Math.abs(q[0]) > 8800 || Math.abs(q[1]) > 8800 || lakeAt(q[0], q[1])) continue;
              if (flatAt(q[0], q[1], 0.19) && nearRoad(q[0], q[1]) > 28) {
                cands.push([q, p]);
                break;
              }
            }
          }
        }
        const id = 'ai.hamlet.' + hi;
        let v = null, tried = 0, site = null, link = null;
        for (const [q, p] of cands) {
          if (tried >= 18) break;
          if (hamlets.some(h => h.site && hypot(q[0] - h.site.x, q[1] - h.site.z) < 950)) continue;
          if (site && hypot(q[0] - site[0], q[1] - site[1]) < 350) continue;
          tried++;
          site = q;
          link = p;
          const popMax = focus === 'farming' ? 280 : focus === 'mining' ? 210 : 180;
          v = KHAMLET.village({
            id, world: 20261202 + hi, culture: 'hill_talei', focus,
            site: { x: q[0], z: q[1] }, link: { x: p[0], z: p[1] },
            popMax, dims, siteReach: 700, ground: { ok: okGround },
          });
          if (!v.error) break;
        }
        if (!v || v.error) {
          hamlets.push({ id, road: R.id, focus, error: v ? v.error : 'no site', tried });
          continue;
        }
        hi++;
        const recs = v.records.map(r => ({
          id: r.id, key: r.key, role: r.role,
          x: r.x, z: r.z, y: G(r.x, r.z), ry: r.ry, w: r.w, d: r.d,
        }));
        hamlets.push({
          id, road: R.id, focus, site: { x: v.site.x, z: v.site.z }, link: { x: link[0], z: link[1] },
          people: v.census.pop, records: recs, tried,
          lanes: (v.lanes || []).map(l => ({ pts: (l.pts || []).map(q => [q[0], q[1]]), w: l.w || KHAMLET.TUNE.laneW }))
            .concat([{ pts: [[v.site.x, v.site.z], [link[0], link[1]]], w: 4, spur: true }]),
        });
        census.people += v.census.pop;
        census.byFocus[focus] = (census.byFocus[focus] || 0) + 1;
      }

      // Place roadside stone circles and warrior stelae along the first 8.5 km of each drove road
      let dist = 0, nextMark = 1000, placed = 0;
      for (let i = 1; i < R.pts.length; i++) {
        const a = R.pts[i - 1], b = R.pts[i], L = hypot(b[0] - a[0], b[1] - a[1]);
        for (let t = 0; t < L; t += 40) {
          dist += Math.min(40, L - t);
          if (dist < nextMark || dist > 8600) continue;
          const p = [a[0] + ((b[0] - a[0]) * t) / L, a[1] + ((b[1] - a[1]) * t) / L];
          const n = [-(b[1] - a[1]) / (L || 1), (b[0] - a[0]) / (L || 1)];
          let got = null;
          for (const off of [18, -18, 26, -26, 36, -36]) {
            const mx = p[0] + n[0] * off, mz = p[1] + n[1] * off;
            if (!lakeAt(mx, mz) && flatAt(mx, mz, 0.24)) { got = { mx, mz, off }; break; }
          }
          if (!got) continue;
          if (placed % 2 === 0) {
            circles.push({
              id: 'ai.circle.' + circles.length, kind: 'circle',
              x: got.mx, z: got.mz, y: G(got.mx, got.mz), yaw: 0, r: 7.5, n: 11,
            });
          } else {
            const sgn = got.off >= 0 ? 1 : -1;
            stelae.push({
              id: 'ai.stele.' + stelae.length, kind: 'stele',
              name: WAY_NAMES[(stelae.length + hi) % WAY_NAMES.length],
              x: got.mx, z: got.mz, y: G(got.mx, got.mz), yaw: Math.atan2(-n[0] * sgn, -n[1] * sgn),
            });
          }
          placed++;
          nextMark = dist + 1750;
        }
      }
    }

    // Scattered countryside Megaliths (density much higher than the rest of Krator; mostly inert & broken/toppled)
    const archs = ['toppled_field', 'split_blade', 'oculus_stele', 'arch_pylon', 'spiral_spire', 'sunken_vault'];
    let mi = 0;
    for (let ring = 0; ring < 34 && megaliths.length < 28; ring++) {
      const a = ((ring * 2.39996) + 0.45) % (2 * Math.PI);
      const r = 1180 + (ring % 17) * 430 + Math.floor(ring / 17) * 210;
      const mx = Math.cos(a) * r, mz = Math.sin(a) * r;
      if (Math.abs(mx) > 8600 || Math.abs(mz) > 8600 || lakeAt(mx, mz) || nearRoad(mx, mz) < 42) continue;
      if (hamlets.some(h => h.site && hypot(mx - h.site.x, mz - h.site.z) < 260)) continue;
      if (!flatAt(mx, mz, 0.28)) continue;
      const arch = (mi % 3 === 0) ? 'toppled_field' : archs[(mi * 5 + 1) % archs.length];
      const state = arch === 'toppled_field' ? 'ruined' : (mi % 10 === 0 ? 'intact' : (mi % 3 === 1 ? 'semi' : 'ruined'));
      const glow = (mi === 2) ? 'cyan' : (mi === 11 ? 'amber' : (mi === 21 ? 'cyan' : 'none'));
      megaliths.push({
        id: 'ai.mega.country.' + mi, kind: 'megalith',
        arch, state, glow, revered: false,
        scale: 0.78 + ((mi * 37) % 10) * 0.045,
        x: mx, z: mz, y: G(mx, mz), yaw: (mi * 1.17) % (2 * Math.PI),
      });
      mi++;
    }

    return { roads, hamlets, circles, stelae, megaliths, census };
  }

  return { make, SITES, EDGE };
})();
