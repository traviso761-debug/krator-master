// ================================================================= HOST — views, inspector, asserts & KHOST.take  [web]
// View names hold no apostrophe and no colon (tools/check_views.py).
const VIEWS = {
  'Vista from the south': { v: [460, 300, 1700, 0, 130, 0], mode: 'day' },
  'Gate of Petitions': { v: [26, 16, 968, 0, 20, 850], mode: 'day' },
  'Court of Petitions and the Hall of Supreme Accord': { v: [70, 64, 812, 0, 36, 600], mode: 'day' },
  'Aerial over the hexagram': { v: [0, 2350, 950, 0, 0, 70], mode: 'day' },
  'Court of the Call and the kept star': { v: [830, 120, -590, 520, 36, -300], mode: 'day' },
  'Court of Ancestors and the Spirit Way': { v: [120, 62, -905, 0, 22, -650], mode: 'day' },
  'Court of Wardens and the old wall': { v: [-930, 100, -470, -520, 24, -300], mode: 'day' },
  'Court of the Household': { v: [790, 130, 590, 520, 18, 300], mode: 'day' },
  'Court of the Brush': { v: [-740, 140, 640, -520, 18, 300], mode: 'day' },
  'Mirror Moat and the Island of the Four Metals': { v: [318, 24, 492, 215, 10, 380], mode: 'day' },
  'Night over the Forbidden City': { v: [560, 330, 1560, 0, 110, 0], mode: 'night' }
};
const HOST_VIEWS = {};
for (const k in VIEWS) HOST_VIEWS[k] = VIEWS[k].v;

function applyViewState(name) {
  const V = VIEWS[name];
  if (V) setLightMode(V.mode || 'day');
}

function describeHit(h0, hits) {
  const vis = hits.filter(function (h) { return h.object.visible; });
  if (!vis.length) return '(nothing)';
  const p = vis[0].point, o = vis[0].object, P = FC.STAGE.plan;
  let lab = (o.userData && o.userData.inspectLabel) || o.name || 'structure';
  if (o.userData && o.userData.sanctum) lab = 'The Sanctum [landmark, culture ancient]\n a proxy from its own plan (kits/ancients/targets/sanctum)';
  else {
    const at = FC.recordAt(P, p.x, p.z);
    if (at && at.kind === 'star' && o.userData && o.userData.host) {
      const s = at.star, t = s.tiers[at.k], E = FC.ERA[s.era];
      lab = s.name + ' [' + s.kind + ', culture ' + (s.era === 'e0' ? 'ancient' : 'eternian') + ']\n ' + E.name + ' stratum' + (E.from ? ' (' + E.from + ' to ' + E.to + ' years ago)' : ' (kept)') +
        ', serves ' + s.fn + '\n tier ' + (t.k + 1) + ' of ' + s.tiers.length + ', decks ' + t.decks.map(function (d) { return d.use; }).join('/');
    } else if (at && at.kind === 'range' && o.userData && o.userData.host) {
      const r = at.range;
      lab = r.name + ' [building, culture eternian]\n ' + FC.ERA[r.era].name + ' stratum, ' + r.use + ', ' + r.storeys + ' storeys';
    } else if (at && at.kind === 'floor') lab += '\n on ' + at.floor.name;
  }
  return lab + '\n' + p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1) + '  range ' + camera.position.distanceTo(p).toFixed(0) + ' m';
}

const LCTL = ['day', 'dawn', 'night'].map(function (m) {
  return { button: m[0].toUpperCase() + m.slice(1), title: m === 'night' ? 'Night (N): lit alabaster, the electric quarter, the kept gems' : '', on: function () { setLightMode(m); }, m: m };
});
LIGHT_HOOKS.push(function (m) { for (let i = 0; i < LCTL.length; i++) if (LCTL[i].el) LCTL[i].el.classList.toggle('on', LCTL[i].m === m); });

const BUDGET = { showcase: { tris: 1800000, calls: 220, rendered: 1600000 }, cls: { pass: 900000, host: 1300000 }, type: { host: 'host' } };

function hostChecks() {
  const R = [];
  function add(name, ok, detail) { R.push({ name: name, ok: !!ok, detail: detail || '' }); }
  add('stage ready', FC.STAGE.ready);
  if (!FC.STAGE.ready) return R;
  const P = FC.STAGE.plan, A = FC.audit(P);
  add('plan passes the precinct audit (axes, courts, stars, functions, depth, heads, strata, size)', A.ok, A.ok ? JSON.stringify(A.stats) : A.fails.slice(0, 3).join('; '));
  let tris = 0, calls = 0;
  FC.STAGE.styles.concat(['site', 'sanctum']).forEach(function (k) { const u = FC.STAGE.groups[k].userData; tris += u.tris; calls += u.calls; });
  add('buildings, site and Sanctum proxy within the triangle and draw-call budget', tris <= 900000 && calls <= 130, tris + ' tris, ' + calls + ' calls');
  add('all five strata are drawn, each in its own style', FC.STAGE.styles.length >= 6, FC.STAGE.styles.join(', '));
  const ta = TAGS.audit();
  add('stars, tiers, ranges, gates, walls, towers, bridges, islands, heads and trees registered in KTAGS', ta.records >= 700, ta.records + ' records ' + JSON.stringify(ta.byClass));
  const fl = FC.STAGE.groups.flora.userData.planted || 0;
  add('court trees planted from the Northwestern Lowlands kit', fl >= 150, fl + ' trees');
  add('walk floors, stairs, bridges and wall blocks registered (core/walk)', FC.STAGE.walk >= 1000, FC.STAGE.walk + ' records');
  const fy = KWALK.floorBelow(60, 716, 12, 0.6), fi = KWALK.floorBelow(P.islands[1].c[0] + 20, P.islands[1].c[1], 12, 0.6), ft = KWALK.floorBelow(60, 600.4, 16, 0.6);
  add('the Court of Petitions, an island and the hall terrace are walkable', !!fy && Math.abs(fy[0] - 4) < 0.01 && !!fi && Math.abs(fi[0] - 4.6) < 0.01 && !!ft && ft[0] > 8, (fy ? fy[0] : 'none') + ' / ' + (fi ? fi[0] : 'none') + ' / ' + (ft ? ft[0] : 'none'));
  const dh = KDRAWN.h(0, 700);
  add('the drawn ground holds the platform', dh != null && Math.abs(dh - 4) < 0.5, 'drawn ' + dh);
  add('the Sanctum proxy is drawn from its own plan, heads on its parapet', FC.STAGE.groups.sanctum.userData.heads >= 132, FC.STAGE.groups.sanctum.userData.heads + ' heads');
  const po = FC.portals(P);
  add('six causeway portals ready for the host city', po.length === 6 && po.filter(function (p) { return p.traffic === 'out'; }).length === 1, po.length + ' portals');
  add('two moats on core/water', FC_WATER.moats.length === 2 && FC_WATER.moats.every(function (m) { return m.tris >= 10; }), FC_WATER.moats.map(function (m) { return m.tris; }).join(' / ') + ' tris');
  add('the moats are wet and the courts are dry', FC.wet(0, 390) && FC.wet(0, 880) && !FC.wet(0, 600), '');
  const wp = WATER.checkPrograms(renderer, scene), kp = KHOOK.checkPrograms(renderer, scene);
  add('water and material programs link cleanly', wp.length === 0 && kp.length === 0, 'water bad ' + wp.length + ', khook bad ' + kp.length);
  return R;
}

function hostNegatives() {
  const R = [];
  {
    const p = FC.plan({ seed: 1206 });
    p.links.push({ id: 'x', a: 'ring', b: p.islands[0].id, way: 'x', who: 'all', dir: 'both' });
    R.push({ name: 'a bridge from the ring avenue to an island fails the audit', failed: !FC.audit(p).ok });
  }
  R.push({ name: 'a hall moved into its ranges fails the audit', failed: !FC.audit(FC.plan({ seed: 1206, edits: { set: { 'fc.s.hall': { cx: 0, cz: 700 } } } })).ok });
  {
    const p = FC.plan({ seed: 1206 });
    p.heads[3].eyes = 'open';
    R.push({ name: 'a head with open eyes fails the audit', failed: !FC.audit(p).ok });
  }
  {
    const p = FC.plan({ seed: 1206, edits: { set: { 'fc.no.such.star': { cx: 3 } } } });
    R.push({ name: 'an edit for an unknown id is skipped', failed: p.edits.skipped === 1 && p.edits.applied === 0 });
  }
  return R;
}

KHOST.on(function lodTick() { camera.updateMatrixWorld(); if (BIO.lodTick) BIO.lodTick(camera); }, 'view');
KHOST.on(SKY.view, 'view');

const HOSTED = KHOST.take({
  build: 'forbidden-city',
  title: 'Krator — The Forbidden City of Fulcrum',
  hint: 'The Forbidden City of Fulcrum: a hexagram of courts round the Sanctum. Six points on the six gate axes, each a great hexagonal court for one function of the State or of the Heirs; twelve bureau yards under the Six Ministries; six islands in the Mirror Moat. Five strata of building, a thousand years. F to walk; N for night; I to inspect.',
  scene: scene, camera: camera, renderer: renderer, ground: terrainH, walk: KWALK,
  clear: 1.6, minR: 3, maxR: 9000, registry: REG, views: HOST_VIEWS, start: 'Vista from the south', ticks: TICKS,
  onView: applyViewState,
  controls: LCTL,
  keys: { n: function () { setLightMode(LIGHT_MODE === 'night' ? 'day' : 'night'); } },
  clock: { hour: HOURS.day },
  draw: location.search.indexOf('nosky') >= 0 ? undefined : SKY.draw,
  inspect: describeHit,
  stats: function () {
    let t = 0, c = 0;
    for (const k in FC.STAGE.groups) { const u = FC.STAGE.groups[k].userData; if (u && u.tris) { t += u.tris; c += u.calls; } }
    return 'precinct ' + (t / 1000).toFixed(0) + 'k tris, ' + c + ' calls';
  },
  layers: {
    'buildings': { match: function (o) { return !!(o.userData && o.userData.host); } },
    'the Sanctum': { match: function (o) { return !!(o.userData && o.userData.sanctum); } },
    'trees': { match: function (o) { return !!(o.userData && (o.userData.biome || o.userData.decor)); } }
  },
  minimap: { title: 'Forbidden City' },
  budget: BUDGET,
  types: function () { return BIO.stats; },
  api: {
    hostChecks: hostChecks,
    hostNegatives: hostNegatives,
    plan: function () { return FC.STAGE.plan; },
    sizing: function () { return FC.sizing(FC.STAGE.plan); },
    portals: function () { return FC.portals(FC.STAGE.plan); },
    stage: function () { return { ready: FC.STAGE.ready }; }
  }
});
