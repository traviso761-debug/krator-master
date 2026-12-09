// ================================================================= HOST — views, inspector, asserts & KHOST.take  [web]
// View names hold no apostrophe and no colon (tools/check_views.py).
const VIEWS = {
  'Vista from the south': { v: [330, 120, 1060, 0, 70, 0], mode: 'day' },
  'Star Gate': { v: [0, 9, 640, 0, 22, 540], mode: 'day' },
  'Processional and pools': { v: [6, 13, 560, 0, 46, 170], mode: 'day' },
  'Grand Star terraces': { v: [175, 150, 255, 0, 112, 0], mode: 'day' },
  'Aerial over the star fort': { v: [0, 1350, 820, 0, 0, 40], mode: 'day' },
  'Chevron spine east': { v: [640, 70, 190, 390, 16, 0], mode: 'day' },
  'Satellite star and gardens': { v: [520, 60, 540, 255, 18, 255], mode: 'day' },
  'Night over the stars': { v: [430, 170, 760, 0, 80, 0], mode: 'night' }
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
  const p = vis[0].point, o = vis[0].object;
  const at = SA.recordAt(SA.STAGE.plan, p.x, p.z);
  let lab = (o.userData && o.userData.inspectLabel) || o.name || 'structure';
  if (at && o.userData && o.userData.host) {
    const t = at.star.tiers[at.k];
    lab = at.star.name + ' [' + at.star.kind + ', building, culture ancient]\n tier ' + (t.k + 1) + ' of ' + at.star.tiers.length + ', decks ' + t.decks.map(function (d) { return d.use; }).join('/');
  }
  return lab + '\n' + p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1) + '  range ' + camera.position.distanceTo(p).toFixed(0) + ' m';
}

const LCTL = ['day', 'dawn', 'night'].map(function (m) {
  return { button: m[0].toUpperCase() + m.slice(1), title: m === 'night' ? 'Night (N): lit decks, glowing gems' : '', on: function () { setLightMode(m); }, m: m };
});
LIGHT_HOOKS.push(function (m) { for (let i = 0; i < LCTL.length; i++) if (LCTL[i].el) LCTL[i].el.classList.toggle('on', LCTL[i].m === m); });

const BUDGET = { showcase: { tris: 1600000, calls: 160, rendered: 1400000 }, cls: { pass: 900000, host: 1200000 }, type: { host: 'host' } };

function hostChecks() {
  const R = [];
  function add(name, ok, detail) { R.push({ name: name, ok: !!ok, detail: detail || '' }); }
  add('stage ready', SA.STAGE.ready);
  if (!SA.STAGE.ready) return R;
  const P = SA.STAGE.plan, A = SA.audit(P);
  add('plan passes the star audit (terraces, plinths, overlaps, pools)', A.ok, A.ok ? JSON.stringify(A.stats) : A.fails.slice(0, 3).join('; '));
  let tris = 0, calls = 0;
  ['grand', 'spine', 'satellite', 'kiosk', 'wing', 'site'].forEach(function (k) { const u = SA.STAGE.groups[k].userData; tris += u.tris; calls += u.calls; });
  add('stars and site within the triangle and draw-call budget', tris <= 600000 && calls <= 70, tris + ' tris, ' + calls + ' calls');
  const ta = TAGS.audit();
  add('stars, tiers, fort, gate, pools, beds and trees registered in KTAGS', ta.records >= 400, ta.records + ' records ' + JSON.stringify(ta.byClass));
  const fl = SA.STAGE.groups.flora.userData.planted || 0;
  add('garden trees planted from the biome kit', fl >= 100, fl + ' trees');
  add('walk floors, stairs and wall blocks registered (core/walk)', SA.STAGE.walk >= 300, SA.STAGE.walk + ' records');
  const fy = KWALK.floorBelow(300, 300, 10, 0.6), fg = KWALK.floorBelow(0, 220, 10, 0.6);
  add('the fort terrace and the grand terrace are walkable', !!fy && Math.abs(fy[0] - 4) < 0.01 && !!fg && Math.abs(fg[0] - 6) < 0.01, (fy ? fy[0] : 'none') + ' / ' + (fg ? fg[0] : 'none'));
  const dh = KDRAWN.h(300, 300);
  add('the drawn ground holds the terrace tops', dh != null && Math.abs(dh - 4) < 0.5, 'drawn ' + dh);
  const sl = SA.settlementSlots(P), po = SA.portals(P);
  add('settlement slots and portals ready for a host settlement', sl.households > 500 && po.length === 5, sl.households + ' households, pop ' + sl.capacityPopulation + ', ' + po.length + ' portals');
  add('three reflecting pools on core/water', SA_WATER.pools.length === 3);
  const wp = WATER.checkPrograms(renderer, scene), kp = KHOOK.checkPrograms(renderer, scene);
  add('water and material programs link cleanly', wp.length === 0 && kp.length === 0, 'water bad ' + wp.length + ', khook bad ' + kp.length);
  return R;
}

function hostNegatives() {
  const R = [];
  {
    const sp = SA.SPECS(8128);
    sp[0].tiers[1].R = 150;
    const p = SA.plan({ seed: 8128 });
    p.stars[0] = SA.expand(sp[0]);
    R.push({ name: 'a tier wider than its terrace fails the audit', failed: !SA.audit(p).ok });
  }
  R.push({ name: 'a satellite moved onto the Grand Star fails the audit', failed: !SA.audit(SA.plan({ seed: 8128, edits: { set: { 'sa.sat.ne': { cx: 150, cz: -150 } } } })).ok });
  {
    const p = SA.plan({ seed: 8128, edits: { set: { 'sa.no.such.star': { cx: 3 } } } });
    R.push({ name: 'an edit for an unknown id is skipped', failed: p.edits.skipped === 1 && p.edits.applied === 0 });
  }
  return R;
}

KHOST.on(function lodTick() { camera.updateMatrixWorld(); if (BIO.lodTick) BIO.lodTick(camera); }, 'view');
KHOST.on(SKY.view, 'view');

const HOSTED = KHOST.take({
  build: 'star-arcology',
  title: 'Krator — Star Arcology',
  hint: 'Star Arcology: an Ancient arcology of terraced, layered star halls in a star fort. The Grand Star (five tiers, 200 m with its spire), three chevron spines, four satellite stars, garden kiosks, the Star Gate and the processional pools. F to walk; N for night; I to inspect.',
  scene: scene, camera: camera, renderer: renderer, ground: terrainH, walk: KWALK,
  clear: 1.6, minR: 3, maxR: 7000, registry: REG, views: HOST_VIEWS, start: 'Vista from the south', ticks: TICKS,
  onView: applyViewState,
  controls: LCTL,
  keys: { n: function () { setLightMode(LIGHT_MODE === 'night' ? 'day' : 'night'); } },
  clock: { hour: HOURS.day },
  draw: location.search.indexOf('nosky') >= 0 ? undefined : SKY.draw,
  inspect: describeHit,
  stats: function () {
    let t = 0, c = 0;
    for (const k in SA.STAGE.groups) { const u = SA.STAGE.groups[k].userData; if (u && u.tris) { t += u.tris; c += u.calls; } }
    return 'stars and site ' + (t / 1000).toFixed(0) + 'k tris, ' + c + ' calls';
  },
  layers: {
    'stars': { match: function (o) { return !!(o.userData && o.userData.host); } },
    'gardens and flora': { match: function (o) { return !!(o.userData && (o.userData.biome || o.userData.decor)); } }
  },
  minimap: { title: 'Star Arcology' },
  budget: BUDGET,
  types: function () { return BIO.stats; },
  api: {
    hostChecks: hostChecks,
    hostNegatives: hostNegatives,
    plan: function () { return SA.STAGE.plan; },
    settlementSlots: function () { return SA.settlementSlots(SA.STAGE.plan); },
    portals: function () { return SA.portals(SA.STAGE.plan); },
    stage: function () { return { ready: SA.STAGE.ready }; }
  }
});
