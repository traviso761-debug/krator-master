// ================================================================= STAR ARCOLOGY — stage: plan, tags, draw, walk  [web]
// The plan (with the owner's edits overlay applied by id), every star registered in core/tags before it is drawn,
// the site and the flora, the walk floors, the optional shadow map.
(function () {
  'use strict';
  TAGS = KTAGS.page || (KTAGS.page = KTAGS.create({ build: 'star-arcology' }));
  var edits = (typeof KHOST_EDITS !== 'undefined' && KHOST_EDITS && KHOST_EDITS.set) ? KHOST_EDITS : null;
  var plan = SA.plan({ seed: 8128, edits: edits });
  SA.STAGE = { ready: false, plan: plan, groups: {} };

  var TYPES = {
    grand: ['dwelling-multi', 'civic', 'market', 'industry'], spine: ['dwelling-multi'], satellite: ['civic', 'industry', 'park'],
    kiosk: ['civic', 'park'], wing: ['civic', 'infrastructure']
  };
  // 1. tags first (README.md: everything placed is registered before it is drawn)
  plan.stars.forEach(function (st) {
    var root = TAGS.add({
      'class': 'building', key: st.id, name: st.name, at: [st.cx, st.base, st.cz], size: [st.tiers[0].R * 2, st.tiers[0].R * 2, st.height - st.base],
      tags: { culture: 'ancient', state: 'intact', types: TYPES[st.kind], landmark: st.kind === 'grand', arcology: 'star' }, frag: '70-sa-stage.js'
    });
    st.tiers.forEach(function (t) {
      TAGS.child(root.id, {
        'class': 'part', key: t.id, name: st.name + ' tier ' + (t.k + 1), at: [st.cx, t.y0, st.cz], size: [t.R * 2, t.R * 2, t.y1 - t.y0],
        tags: { culture: 'ancient', decks: t.decks.length, uses: t.decks.map(function (d) { return d.use; }).join(',') }, frag: '70-sa-stage.js'
      });
    });
    REGISTER({ name: st.name, kind: 'building', cls: 'building', x: st.cx, y: st.base, z: st.cz, r: st.tiers[0].R, h: st.height - st.base, tags: { culture: 'ancient', kind: st.kind } });
  });

  // 2. ground, site, stars (one merged builder per family of stars)
  var ground = SA.buildGround();
  scene.add(ground);
  var site = SA.buildSite(plan);
  scene.add(site);
  SA.STAGE.groups.site = site;
  var fam = { grand: 'The Grand Star', spine: 'Chevron spines', satellite: 'Satellite stars', kiosk: 'Garden kiosks', wing: 'Gate wing stars' };
  Object.keys(fam).forEach(function (kind) {
    var B = SA.builder(), pp = [];
    plan.stars.filter(function (s) { return s.kind === kind; }).forEach(function (s) {
      SA.drawStar(s, B, plan.seed);
      pp.push(s.cx, (s.tiers[0].y0 + s.tiers[0].y1) / 2, s.cz);   // one probe point a star: the merged mesh holds many
    });
    var g = B.finish('sa.' + kind, fam[kind]);
    g.userData.host = true;
    g.children.forEach(function (m) { m.userData.host = true; });
    if (g.children.length) g.children[0].userData.probePoints = pp;
    scene.add(g);
    SA.STAGE.groups[kind] = g;
  });
  var flora = SA.growFlora(plan);
  scene.add(flora);
  SA.STAGE.groups.flora = flora;
  SA.STAGE.walk = SA.walkSync(plan);

  SA.shadow = /[?&]noshadow/.test(location.search) ? null : KSHADOW.attach({ renderer: renderer, scene: scene, camera: camera, sun: sun, ground: terrainH });
  if (SA.shadow) Object.keys(fam).concat(['site']).forEach(function (k) { SA.shadow.cast(SA.STAGE.groups[k]); });
  SA.STAGE.ready = true;
})();
