// ================================================================= HOST — the two moats (core/water)  [web]
// The Mirror Moat round the Sanctum and the outer moat round the hexagram: still water (WATER.still + WATER.drawStill)
// lit by the page's own sky (ATMOS.skylight). A moat is a ring: its polygon is the outer bank, then the inner bank
// back the other way, joined by a slit a hand wide at one corner (a simple polygon the ear clipper can cut).
const FC_WATER = (function () {
  'use strict';
  const env = new THREE.Scene();
  const WENV = { environment: null };
  env.add(new THREE.Mesh(sky.geometry, sky.material));
  const gClone = giant.clone();
  gClone.position.copy(giantDir).multiplyScalar(GIANT_DIST);
  env.add(gClone);
  ATMOS.skylight({ renderer: renderer, sky: env, scene: WENV, ground: function () { return new THREE.Color(0x3a3c38); }, key: function () { return LIGHT_MODE; } });
  const lin = function (c) { return new THREE.Color(c).convertSRGBToLinear(); };
  function ring(outer, hole) {
    const n = outer.length, e = 0.04;
    function along(p, q, d) { const L = Math.hypot(q[0] - p[0], q[1] - p[1]); return [p[0] + (q[0] - p[0]) * d / L, p[1] + (q[1] - p[1]) * d / L]; }
    const poly = [along(outer[0], outer[1], e)];
    for (let i = 1; i < n; i++) poly.push(outer[i]);
    poly.push(along(outer[0], outer[n - 1], e), along(hole[0], hole[n - 1], e));
    for (let i = n - 1; i >= 1; i--) poly.push(hole[i]);
    poly.push(along(hole[0], hole[1], e));
    return poly;
  }
  const moats = FC.STAGE.plan.waters.map(function (w) {
    const S = WATER.still({ name: w.name, poly: ring(w.outer, w.hole), level: w.level });
    const D = WATER.drawStill(S, { color: lin(w.id === 'fc.moat.inner' ? 0x1e3038 : 0x26382f), roughness: 0.07, metalness: 0.02, envMapIntensity: 0.6, renderOrder: 2 });
    D.mesh.userData.probeSkip = true;
    D.mesh.userData.inspectLabel = w.name;
    return { still: S, draw: D, tris: D.mesh.geometry.index.count / 3 };
  });
  return { moats: moats };
})();
