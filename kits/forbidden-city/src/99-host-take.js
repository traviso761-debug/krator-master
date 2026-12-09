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
  'Night over the Forbidden City': { v: [560, 330, 1560, 0, 110, 0], mode: 'night' },
  // roofs off: `rooms` names the court whose rooms are drawn, `storey` the storey it is cut at (57-fc-interiors.js)
  'Roofs off over the Court of Petitions': { v: [165, 150, 790, 40, 6, 640], mode: 'day', rooms: 's' },
  'Roofs off in the Hall of Supreme Accord': { v: [24, 42, 642, 0, 9.5, 600], mode: 'day', rooms: 's' },
  'Roofs off in the candidates cells of the Brush': { v: [-502, 24, 378, -520, 5, 409], mode: 'day', rooms: 'sw' },
  'Roofs off in the Household': { v: [538, 26, 192, 520, 5, 157], mode: 'day', rooms: 'se' },
  'Roofs off in the Hall of Ancestors': { v: [22, 36, -528, 0, 5, -564], mode: 'day', rooms: 'n' },
  'Roofs off at the upper storey of the Court of Petitions': { v: [150, 150, 780, 30, 12, 640], mode: 'day', rooms: 's', storey: 1 }
};
const HOST_VIEWS = {};
for (const k in VIEWS) HOST_VIEWS[k] = VIEWS[k].v;

function applyViewState(name) {
  const V = VIEWS[name];
  if (V) setLightMode(V.mode || 'day');
  // a preset pins its court's rooms (or puts the roofs back); a free camera unpins them (the Interiors control)
  FC.INT.pinned = !!(V && V.rooms);
  FC.setInteriors(!!(V && V.rooms), V && V.rooms, V && V.rooms ? V.storey | 0 : null);
  if (ICTL.el) ICTL.el.classList.toggle('on', FC.INT.on);
  storeyLabel();
}

function describeHit(h0, hits) {
  const vis = hits.filter(function (h) { return h.object.visible; });
  if (!vis.length) return '(nothing)';
  const p = vis[0].point, o = vis[0].object, P = FC.STAGE.plan;
  let lab = (o.userData && o.userData.inspectLabel) || o.name || 'structure';
  if (o.userData && o.userData.interior) {
    const R = FC.roomAt(p.x, p.z, null, p.y), f = R ? FC.furnish(R) : null;
    lab = R ? R.name + ' [room, culture eternian]\n in ' + R.building + ', storey ' + (R.level + 1) + ', ' + Math.round(SA.polyArea(R.poly)) + ' m2, ' + R.h.toFixed(1) + ' m clear' +
      (f && f.plan ? '\n ' + f.plan.placements.length + ' pieces, every one reachable: ' + (f.audit.ok ? 'yes' : 'NO') : '') : 'a room';
  } else if (o.userData && o.userData.sanctum) lab = 'The Sanctum [landmark, culture ancient]\n a proxy from its own plan (kits/ancients/targets/sanctum)';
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
const ICTL = { button: 'Interiors', title: 'Roofs off (I): the rooms and their furniture, cut at one storey, for the court the camera looks at', on: function () {
  FC.INT.pinned = false;
  FC.setInteriors(!FC.INT.on);
  if (ICTL.el) ICTL.el.classList.toggle('on', FC.INT.on);
  storeyLabel();
} };
// the storey the roofs-off cut is made at: the next one up, and round to the ground again
const SCTL = { button: 'Storey 1', title: 'The storey the rooms are cut at (U): the next one up; a building lower than it stays open at its own top storey', on: function () {
  FC.INT.pinned = false;
  FC.setInteriors(true, FC.INT.key, (FC.INT.storey + 1) % FC.INT.levels);
  if (ICTL.el) ICTL.el.classList.toggle('on', FC.INT.on);
  storeyLabel();
} };
function storeyLabel() { if (SCTL.el) { SCTL.el.textContent = 'Storey ' + (FC.INT.storey + 1); SCTL.el.classList.toggle('on', FC.INT.on && FC.INT.storey > 0); } }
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
  add('stars, tiers, ranges, gates, walls, towers, bridges, islands, heads, statues, rooms and trees registered in KTAGS', ta.records >= 1200, ta.records + ' records ' + JSON.stringify(ta.byClass));
  const fl = FC.STAGE.groups.flora.userData.planted || 0;
  add('court trees planted from the Northwestern Lowlands kit', fl >= 150, fl + ' trees');
  add('walk floors, stairs, bridges and wall blocks registered (core/walk)', FC.STAGE.walk >= 1000, FC.STAGE.walk + ' records');
  const fy = KWALK.floorBelow(60, 716, 12, 0.6), fi = KWALK.floorBelow(P.islands[1].c[0] + 20, P.islands[1].c[1], 12, 0.6), ft = KWALK.floorBelow(60, 600.4, 16, 0.6);
  add('the Court of Petitions, an island and the hall terrace are walkable', !!fy && Math.abs(fy[0] - 4) < 0.01 && !!fi && Math.abs(fi[0] - 4.6) < 0.01 && !!ft && ft[0] > 8, (fy ? fy[0] : 'none') + ' / ' + (fi ? fi[0] : 'none') + ' / ' + (ft ? ft[0] : 'none'));
  const dh = KDRAWN.h(0, 700);
  add('the drawn ground holds the platform', dh != null && Math.abs(dh - 4) < 0.5, 'drawn ' + dh);
  const SPn = SANCTUM.plan({});
  add('the Sanctum proxy is drawn from its own plan: a star of three tiers, heads on its parapet and its points', SPn.tiers.length === 3 && SPn.faces.length === 72 && FC.STAGE.groups.sanctum.userData.heads >= 150,
    SPn.tiers.length + ' tiers, ' + SPn.faces.length + ' faces, ' + FC.STAGE.groups.sanctum.userData.heads + ' heads');
  // the statuary: the Eternian kit's cast heads and statues, every one
  const CS = FC.CAST || { heads: 0, statues: 0, level: {} };
  add('every head and statue is the Eternian kit\'s cast work (MakeHuman heads, deco-robed statues)', typeof ET_CAST_HEADS !== 'undefined' && ET_CAST_HEADS.length === 12 && typeof ET_STATUES !== 'undefined' &&
    CS.heads === P.heads.length + FC.STAGE.groups.sanctum.userData.heads && CS.statues === P.statues.length && P.statues.length === 24 &&
    etHeadParams(7, {}).style === 'cast' && P.statues.every(function (t) { return etStatuePick(t.seed, { pose: t.pose, sex: t.sex }) >= 0; }),
    CS.heads + ' heads (' + CS.level.planar + ' planar, ' + CS.level.lo + ' at 400), ' + CS.statues + ' statues, ' + CS.tris + ' tris');
  // the rooms and their furniture
  const I = FC.INT, RA = FC.auditRooms(P, I.rooms);
  add('every storey of every star and range is rooms: inside its tier, doors and windows on its walls, none overlapping, a roof space over each', I.ready && RA.ok && RA.rooms >= 2600 && RA.levels >= 4 && RA.lofts >= 100,
    RA.ok ? RA.rooms + ' rooms (' + RA.lofts + ' roof spaces) on ' + RA.levels + ' storeys in ' + RA.buildings + ' buildings, ' + RA.floor + ' m2 ' + JSON.stringify(RA.kinds) : RA.fails.slice(0, 3).join('; '));
  add('every room is reached from a way out: doors given in both rooms they join, a stair between every two storeys', RA.ok && RA.exits >= 900 && RA.stairs >= 80, RA.exits + ' rooms with a way out, ' + RA.stairs + ' stairs');
  const OP = FC.STAGE.doors, nOp = Object.keys(OP).reduce(function (n, k) { return n + OP[k].length; }, 0), leaves = FC.STAGE.styles.reduce(function (n, k) {
    FC.STAGE.groups[k].children.forEach(function (m) { if (m.userData.door) n += m.geometry.index.count / 6; });
    return n;
  }, 0);
  add('the shells are cut for every way out: a doorway, its frame and its leaf in the wall of its star or range', nOp >= RA.exits && leaves === nOp, nOp + ' doorways from ' + RA.exits + ' rooms with a way out, ' + leaves + ' leaves');
  add('the furnisher has a programme for every kind of room it furnishes', I.rooms.every(function (R) { return R.furnish === false || !!KratorInteriors.PROGRAMS[R.kind]; }), Object.keys(RA.kinds).join(', '));
  const FS = FC.furnishAll(), KS = I.pass.summary();
  add('every room is furnished: no room throws, no required piece is missing, every piece reachable from its door (IX.audit)', FS.furnished === I.rooms.filter(function (R) { return R.furnish !== false; }).length && FS.errors.length === 0 && FS.missing === 0 && FS.auditFails === 0,
    FS.furnished + ' rooms, ' + FS.pieces + ' pieces, ' + FS.auditFails + ' audits failed, ' + FS.missing + ' missing, ' + FS.fallbacks + ' fallbacks' + (FS.errors.length ? '; ' + FS.errors.slice(0, 2).join('; ') : ''));
  add('the furniture is the Eternians\' own: at least seven pieces in ten from the catalogue\'s Eternian culture', FS.pieces >= 30000 && FS.own / FS.pieces >= 0.7, FS.own + ' of ' + FS.pieces + ' (' + Math.round(100 * FS.own / FS.pieces) + '%)');
  add('every piece is a core/furnish record and a core/tags record before it is drawn', KS.placed === FS.pieces && Object.keys(KS.missing || {}).length === 0 && TAGS.audit().byClass.furniture >= FS.pieces,
    KS.placed + ' records, ' + TAGS.audit().byClass.furniture + ' furniture tags');
  const was = { on: I.on, key: I.key, storey: I.storey, pinned: I.pinned };
  const cS = I.plan.points.filter(function (pt) { return pt.code === 's'; })[0].court.c;
  I.pinned = true;
  FC.setInteriors(true, 's', 0);
  FC.interiorsLod(null, null, { all: true });
  const G0 = FC.interiorStats('s'), off = FC.STAGE.styles.every(function (k) { return !FC.STAGE.groups[k].visible; }) && I.root.visible;
  // the same storey as a walker in the court sees it, as a camera over the court does, and from across the precinct
  FC.interiorsLod([cS[0], FC.DIM.Y.plat + 1.7, cS[1]], null, { fresh: true });
  const GE = FC.interiorStats('s');
  FC.interiorsLod([cS[0], FC.DIM.Y.plat + 200, cS[1] + 120], null, { fresh: true });
  const GA = FC.interiorStats('s');
  FC.interiorsLod([-cS[0], FC.DIM.Y.plat + 300, -cS[1]], null, { fresh: true });
  const GF = FC.interiorStats('s');
  FC.setInteriors(true, 's', 1);
  FC.interiorsLod(null, null, { all: true });
  const G1 = FC.interiorStats('s');
  add('a court\'s storey is furnished whole when asked (a plan cut of each building, a batch of furniture and one of dress for each)', G0.rooms >= 150 && G0.pieces >= 2000 && G0.whole === G0.cells && G1.rooms >= 100 && G1.pieces >= 1500,
    'ground: ' + G0.rooms + ' rooms in ' + G0.cells + ' cells, ' + G0.pieces + ' pieces, ' + G0.furnTris + ' furniture tris; storey 2: ' + G1.rooms + ' rooms, ' + G1.pieces + ' pieces, ' + G1.furnTris + ' furniture tris; ' + G0.shellTris + ' shell tris');
  add('furniture is drawn by distance: a walker in the court is shown the nearest cells, a camera over it the large pieces of the rest, the far side of the precinct none',
    GE.whole > 0 && GE.shown < GE.cells && GE.furnTris <= 0.5 * G0.furnTris && GA.shown > GE.shown && GA.whole === 0 && GA.furnTris <= 0.5 * G0.furnTris && GF.pieces === 0 && GF.shown === 0,
    'from the court floor ' + GE.shown + ' of ' + GE.cells + ' cells (' + GE.whole + ' whole), ' + GE.pieces + ' pieces, ' + GE.furnTris + ' tris; from 200 m over it ' + GA.shown + ' cells (' + GA.whole + ' whole), ' + GA.pieces + ' pieces, ' + GA.furnTris + ' tris; from the far court ' + GF.pieces + ' pieces');
  I.pinned = was.pinned;
  FC.setInteriors(was.on, was.key, was.storey);
  add('roofs off hides the shells and shows the rooms; roofs on puts them back', off && (was.on || FC.STAGE.styles.every(function (k) { return FC.STAGE.groups[k].visible; })), '');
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
    const p = FC.plan({ seed: 1206 });
    p.statues[0].pose = 'stride';
    R.push({ name: 'a striding statue fails the audit', failed: !FC.audit(p).ok });
  }
  {
    const p = FC.plan({ seed: 1206 }), rooms = FC.rooms(p);
    rooms[5].poly = rooms[5].poly.map(function (q) { return [q[0] + 400, q[1]]; });
    R.push({ name: 'a room moved out of its building fails the rooms audit', failed: !FC.auditRooms(p, rooms).ok });
  }
  {
    const p = FC.plan({ seed: 1206 }), rooms = FC.rooms(p);
    rooms[9].doors[0].at = [rooms[9].doors[0].at[0] + 3, rooms[9].doors[0].at[1] + 3];
    R.push({ name: 'a door off its room\'s walls fails the rooms audit', failed: !FC.auditRooms(p, rooms).ok });
  }
  {
    const p = FC.plan({ seed: 1206 }), rooms = FC.rooms(p);
    rooms.forEach(function (q) { if (q.level === 1) q.links = []; });
    R.push({ name: 'an upper storey with its stairs taken away fails the rooms audit', failed: !FC.auditRooms(p, rooms).ok });
  }
  {
    const p = FC.plan({ seed: 1206 }), rooms = FC.rooms(p), A = rooms.filter(function (q) { return q.doors.some(function (d) { return d.to !== 'street'; }); })[0];
    const d = A.doors.filter(function (q) { return q.to !== 'street'; })[0], T = rooms.filter(function (q) { return q.id === d.to; })[0];
    T.doors = T.doors.filter(function (q) { return q.to !== A.id; });
    R.push({ name: 'a door only one of its two rooms has fails the rooms audit', failed: !FC.auditRooms(p, rooms).ok });
  }
  {
    const p = FC.plan({ seed: 1206, edits: { set: { 'fc.no.such.star': { cx: 3 } } } });
    R.push({ name: 'an edit for an unknown id is skipped', failed: p.edits.skipped === 1 && p.edits.applied === 0 });
  }
  return R;
}

KHOST.on(function lodTick() { camera.updateMatrixWorld(); if (BIO.lodTick) BIO.lodTick(camera); }, 'view');
KHOST.on(SKY.view, 'view');
KHOST.on(FC.interiorsTick, 'view');

const HOSTED = KHOST.take({
  build: 'forbidden-city',
  title: 'Krator — The Forbidden City of Fulcrum',
  hint: 'The Forbidden City of Fulcrum: a hexagram of courts round the Sanctum. Six points on the six gate axes, each a great hexagonal court for one function of the State or of the Heirs; twelve bureau yards under the Six Ministries; six islands in the Mirror Moat. Five strata of building, a thousand years. F to walk; N for night; I to inspect.',
  scene: scene, camera: camera, renderer: renderer, ground: terrainH, walk: KWALK,
  clear: 1.6, minR: 3, maxR: 9000, registry: REG, views: HOST_VIEWS, start: 'Vista from the south', ticks: TICKS,
  onView: applyViewState,
  controls: LCTL.concat([ICTL, SCTL]),
  keys: { n: function () { setLightMode(LIGHT_MODE === 'night' ? 'day' : 'night'); }, i: function () { ICTL.on(); }, u: function () { SCTL.on(); } },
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
    'rooms': { match: function (o) { return !!(o.userData && o.userData.interior); } },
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
