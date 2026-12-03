// ================================================================= EASTERN HIGHLANDS — kits wiring
// [G data] Wires EHIGH_WORLD (49-world-ehighlands.js) onto the Eastern Highlands plateau overlay.
var WORLD_KITS = (function(){
const LOD = {hero: [14, 130, 320], mid: [50, 420, 1200], far: [220, 1200, 3400]};
return [{
  name: 'ehigh',
  global: 'EHIGH_WORLD',
  overlay: 'e highlands',
  lod: LOD,
  floor: {
    profiles: {
      puna:  {puna: 1, turf: 0, scree: 0, cloud: 0},
      turf:  {puna: 0, turf: 1, scree: 0, cloud: 0},
      scree: {puna: 0, turf: 0, scree: 1, cloud: 0},
      cloud: {puna: 0, turf: 0, scree: 0, cloud: 1}
    },
    pick: (x, z) => {
      const wd = typeof WORLD !== 'undefined' && WORLD.waterDist ? WORLD.waterDist(x, z) : 120;
      const sl = typeof WORLD !== 'undefined' && WORLD.slope ? WORLD.slope(x, z) : 0;
      const wet = typeof WORLD !== 'undefined' && WORLD.FIELDS && WORLD.FIELDS.wet ? WORLD.FIELDS.wet(x, z) : 0.35;
      const elev = typeof WORLD !== 'undefined' && WORLD.H ? WORLD.H(x, z) : 2800;
      if (elev > 3900 || sl > 0.42) return {scree: 0.85, puna: 0.15};
      if (wd < 65 && sl < 0.25) return {turf: 0.80, puna: 0.20};
      if (elev < 2700 && wet > 0.50 && sl < 0.48) return {cloud: 0.72, turf: 0.28};
      return {puna: 0.78, turf: 0.22};
    }
  }
}];
})();
WORLD_KITS.api = k => k._api || (k._api = (0, eval)(k.global));
