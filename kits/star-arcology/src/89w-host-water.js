// ================================================================= HOST — the processional's reflecting pools (core/water)  [web]
// Three still pools down the south axis (WATER.still + WATER.drawStill), lit by the page's own sky (ATMOS.skylight).
const SA_WATER = (function () {
  'use strict';
  const env = new THREE.Scene();
  const WENV = { environment: null };
  env.add(new THREE.Mesh(sky.geometry, sky.material));
  const gClone = giant.clone();
  gClone.position.copy(giantDir).multiplyScalar(GIANT_DIST);
  env.add(gClone);
  ATMOS.skylight({ renderer: renderer, sky: env, scene: WENV, ground: function () { return new THREE.Color(0x2a2c2e); }, key: function () { return LIGHT_MODE; } });
  const lin = function (c) { return new THREE.Color(c).convertSRGBToLinear(); };
  const pools = SA.STAGE.plan.pools.map(function (p) {
    const S = WATER.still({ name: p.name, bounds: [p.x0, p.z0, p.x1, p.z1], level: p.level });
    const D = WATER.drawStill(S, { color: lin(0x1c2a30), roughness: 0.06, metalness: 0.02, envMapIntensity: 0.55, renderOrder: 2 });
    D.mesh.userData.probeSkip = true;
    D.mesh.userData.inspectLabel = p.name;
    return { still: S, draw: D };
  });
  return { pools: pools };
})();
