// ================================================================= FORBIDDEN CITY — stage: plan, tags, draw, walk  [web]
// The plan (the owner's edits overlay applied by id), every part registered in core/tags before it is drawn, one
// merged builder per style (stars, ranges, gates, walls and towers of a stratum share its materials), the site, the
// Sanctum's proxy, the trees, the walk floors, the optional shadow map.
(function () {
  'use strict';
  TAGS = KTAGS.page || (KTAGS.page = KTAGS.create({ build: 'forbidden-city' }));
  var edits = (typeof KHOST_EDITS !== 'undefined' && KHOST_EDITS && KHOST_EDITS.set) ? KHOST_EDITS : null;
  var plan = FC.plan({ seed: 1206, edits: edits }), Y = FC.DIM.Y, F = '70-fc-stage.js';
  FC.STAGE = { ready: false, plan: plan, groups: {}, styles: [] };

  var USE_TYPES = { ceremony: ['civic'], household: ['dwelling-multi'], shrine: ['religious', 'funerary'], office: ['civic'], archive: ['civic'], store: ['industry'], works: ['industry'], guard: ['military'] };
  function cult(era) { return era === 'e0' ? 'ancient' : 'eternian'; }
  function tg(p, types, more) { return Object.assign({ culture: cult(p.era), state: 'intact', types: types, stratum: p.era, stratumName: FC.ERA[p.era].name }, more || {}); }

  // 1. tags first (README.md: everything placed is registered before it is drawn)
  TAGS.add({ 'class': 'landmark', key: 'sanctum', name: 'The Sanctum', at: [0, Y.plat, 0], size: [plan.sanctum.RP * 2, plan.sanctum.RP * 2, plan.sanctum.top],
    tags: { culture: 'ancient', state: 'intact', types: ['civic', 'dwelling-multi'], landmark: true, proxy: true, source: 'kits/ancients/targets/sanctum' }, frag: F });
  plan.points.forEach(function (pt) {
    TAGS.add({ 'class': 'feature', key: pt.court.id, name: pt.name, at: [pt.court.c[0], Y.plat, pt.court.c[1]], size: [pt.court.R * 2, pt.court.R * 2, 0.5],
      tags: { culture: 'eternian', types: ['plaza', 'civic'], fn: pt.fn, side: pt.side, rank: pt.rank }, frag: F });
    pt.yards.forEach(function (yd) { TAGS.add({ 'class': 'feature', key: yd.id, name: yd.name, at: [yd.c[0], Y.plat, yd.c[1]], size: [100, 100, 0.5], tags: { culture: 'eternian', types: ['park', 'civic'], fn: yd.fn, ministry: yd.office }, frag: F }); });
  });
  plan.stars.forEach(function (st) {
    var root = TAGS.add({ 'class': 'building', key: st.id, name: st.name, at: [st.cx, st.base, st.cz], size: [st.tiers[0].R * 2, st.tiers[0].R * 2, st.height - st.base],
      tags: tg(st, USE_TYPES[FC.useOf(st.fn)], { fn: st.fn, style: st.style, landmark: st.kind === 'hall', building: st.state === 'building' }), frag: F });
    st.tiers.forEach(function (t) {
      TAGS.child(root.id, { 'class': 'part', key: t.id, name: st.name + ' tier ' + (t.k + 1), at: [st.cx, t.y0, st.cz], size: [t.R * 2, t.R * 2, t.y1 - t.y0],
        tags: { culture: cult(st.era), decks: t.decks.length, uses: t.decks.map(function (d) { return d.use; }).join(',') }, frag: F });
    });
    REGISTER({ name: st.name, kind: 'building', cls: 'building', x: st.cx, y: st.base, z: st.cz, r: st.tiers[0].R, h: st.height - st.base, tags: { culture: cult(st.era), kind: st.kind, stratum: st.era } });
  });
  plan.ranges.forEach(function (r) {
    var c = [(r.rect[0][0] + r.rect[2][0]) / 2, (r.rect[0][1] + r.rect[2][1]) / 2];
    r.c = c;
    TAGS.add({ 'class': 'building', key: r.id, name: r.name, at: [c[0], r.y0, c[1]], size: [r.len, r.depth, r.h + 4], tags: tg(r, USE_TYPES[r.use], { fn: r.fn || r.use, style: r.style }), frag: F });
  });
  plan.gates.forEach(function (g) { TAGS.add({ 'class': 'building', key: g.id, name: g.name, at: [g.x, g.y0, g.z], size: [g.w, g.d, g.wall + g.rise], tags: tg(g, ['civic', 'military'], { landmark: g.kind === 'outer', fn: g.fn || 'gate' }), frag: F }); });
  plan.walls.forEach(function (w) { TAGS.add({ 'class': 'infrastructure', key: w.id, name: w.name, at: [(w.a[0] + w.b[0]) / 2, Y.plat, (w.a[1] + w.b[1]) / 2], size: [Math.hypot(w.b[0] - w.a[0], w.b[1] - w.a[1]), w.t, w.h], tags: tg(w, ['military']), frag: F }); });
  plan.turrets.forEach(function (t) { TAGS.add({ 'class': 'infrastructure', key: t.id, name: t.name, at: [t.x, Y.plat, t.z], size: [t.r * 2, t.r * 2, t.h + 8], tags: tg(t, ['military']), frag: F }); });
  plan.bridges.forEach(function (b) { TAGS.add({ 'class': 'infrastructure', key: b.id, name: b.name, at: [(b.a[0] + b.b[0]) / 2, b.y0, (b.a[1] + b.b[1]) / 2], size: [b.w, Math.hypot(b.b[0] - b.a[0], b.b[1] - b.a[1]), 1.5], tags: { culture: 'eternian', types: ['infrastructure'] }, frag: F }); });
  plan.islands.forEach(function (is) { TAGS.add({ 'class': 'feature', key: is.id, name: is.name, at: [is.c[0], is.y, is.c[1]], size: [is.R * 2, is.R * 2, 1], tags: tg(is, ['park', 'religious'], { fn: is.fn, heirsOnly: true }), frag: F }); });
  plan.waters.forEach(function (w) { TAGS.add({ 'class': 'feature', key: w.id, name: w.name, at: [0, w.level, 0], size: [1800, 1800, 1.5], tags: { culture: 'eternian', types: ['infrastructure', 'fountain'] }, frag: F }); });
  plan.terraces.forEach(function (t) { TAGS.add({ 'class': 'infrastructure', key: t.id, name: t.name, at: [t.c[0], t.y0, t.c[1]], size: [t.R * 2, t.R * 2, t.y1 - t.y0], tags: tg(t, ['civic']), frag: F }); });
  plan.heads.forEach(function (h) { TAGS.add({ 'class': 'furniture', key: h.id, name: (h.veiled ? 'Veiled head' : 'Ancestor head') + ' (' + h.metal + ')', at: h.at, size: [h.h * 0.6, h.h * 0.6, h.h + h.plinth],
    tags: { culture: 'eternian', types: ['statue', 'funerary'], setting: 'outdoor', kind: 'statue', metal: h.metal, eyes: h.eyes, veiled: h.veiled, cast: 'etHead' }, frag: F }); });
  plan.statues.forEach(function (t) { TAGS.add({ 'class': 'furniture', key: t.id, name: 'Keeper statue (' + t.pose + ', ' + t.metal + ')', at: t.at, size: [t.h * 0.4, t.h * 0.4, t.h + t.plinth],
    tags: { culture: 'eternian', types: ['statue', 'funerary'], setting: 'outdoor', kind: 'statue', metal: t.metal, eyes: t.eyes, pose: t.pose, cast: 'etStatue' }, frag: F }); });
  plan.lamps.forEach(function (l) { TAGS.add({ 'class': 'furniture', key: l.id, name: 'Electric standard', at: [l.x, l.y, l.z], size: [0.9, 0.9, l.h + 1.2], tags: { culture: 'eternian', types: ['infrastructure'], setting: 'outdoor', kind: 'lamp', stratum: 'e4' }, frag: F }); });
  plan.masts.forEach(function (m) { TAGS.add({ 'class': 'infrastructure', key: m.id, name: m.name, at: [(m.a[0] + m.b[0]) / 2, m.y0, (m.a[1] + m.b[1]) / 2], size: [Math.hypot(m.b[0] - m.a[0], m.b[1] - m.a[1]), 5, m.h], tags: tg(m, ['infrastructure', 'military'], { fn: m.fn }), frag: F }); });

  // 2. the ground, the site, and one builder per style. The rooms' records come first: the shells are cut for their ways out
  FC.STAGE.rooms = FC.rooms(plan);
  FC.STAGE.doors = FC.openings(plan, FC.STAGE.rooms);
  scene.add(FC.buildGround());
  var BS = {};
  function styleB(k) { if (!BS[k]) BS[k] = { B: SA.builder(), pp: [] }; return BS[k].B; }
  var site = FC.buildSite(plan, styleB);
  site.children.forEach(function (m) { m.userData.site = true; });
  scene.add(site);
  FC.STAGE.groups.site = site;
  plan.stars.forEach(function (st) {
    SA.drawStar(st, styleB(st.style), plan.seed, FC.STAGE.doors[st.id]);
    BS[st.style].pp.push(st.cx, (st.tiers[0].y0 + st.tiers[0].y1) / 2, st.cz);   // one probe point a star: the merged mesh holds many
  });
  Object.keys(FC.STYLES).forEach(function (k) {
    if (!BS[k]) return;
    var g = FC.finish(BS[k].B, 'fc.' + k, FC.STYLES[k].name + ' buildings', k);
    g.userData.host = true;
    g.children.forEach(function (m) { m.userData.host = true; });
    if (g.children.length && BS[k].pp.length) g.children[0].userData.probePoints = BS[k].pp;
    scene.add(g);
    FC.STAGE.groups[k] = g;
    FC.STAGE.styles.push(k);
  });
  var sanctum = FC.buildSanctum(plan);
  sanctum.children.forEach(function (m) { m.userData.sanctum = true; });
  scene.add(sanctum);
  FC.STAGE.groups.sanctum = sanctum;
  var flora = FC.growFlora(plan);
  scene.add(flora);
  FC.STAGE.groups.flora = flora;
  FC.STAGE.walk = FC.walkSync(plan);
  // the rooms: records and their tags now; their furniture when a court's roofs come off (57-fc-interiors.js)
  FC.initInteriors(plan);

  FC.shadow = /[?&]noshadow/.test(location.search) ? null : KSHADOW.attach({ renderer: renderer, scene: scene, camera: camera, sun: sun, ground: terrainH });
  if (FC.shadow) FC.STAGE.styles.concat(['site', 'sanctum']).forEach(function (k) { FC.shadow.cast(FC.STAGE.groups[k]); });
  FC.STAGE.ready = true;
})();
