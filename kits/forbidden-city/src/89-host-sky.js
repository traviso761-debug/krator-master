// ================================================================= HOST — shared sky & atmosphere (core/atmos)  [web]
// The standard Krator sky over the Eternal State's north-western lowland: thick warm air (1.5 atm), humid, a pale haze
// to the horizon and low far hills. The site is Fulcrum's own pin on the scale model (LORE.md 6.19: 5.1 px 409,621).
let LIGHT_MODE = 'day';
const LIGHT_HOOKS = [];
const HOURS = { day: 14.2, dawn: 6.4, night: 22.4 };

ATMOS.bindHost({
  THREE: THREE, scene: scene, camera: camera, renderer: renderer, ticks: TICKS,
  ground: function (x, z) { return terrainH(x, z); },
  hour: function () { return HOURS[LIGHT_MODE]; },
  seed: 1206,
  viewH: function () { return innerHeight; }
});
BIO.bindAtmosWind();
BIO.setA2C(renderer);

const SKY = ATMOS.skyBiome({
  renderer: renderer, camera: camera, scene: scene, sun: sun,
  site: { px: 409, py: 621 },
  preset: {
    air: { pressure: 1.5, humidity: 0.8 },
    clouds: { cover: 0.42, cumulus: 0.5, cirrus: 0.3 },
    fogDensity: 0.00011,
    ridges: [
      { base: 0.9, amp: 1.2, cycles: 14, octaves: 3, seed: 71, win: [0, 360, 1], floor: -1, dist: 90000, haze: 0.05, forestH: 400, rock: [0.36, 0.42, 0.36] },
      { base: 0.5, amp: 0.8, cycles: 22, octaves: 3, seed: 72, win: [0, 360, 1], floor: -1, dist: 38000, haze: 0.09, forestH: 300, rock: [0.30, 0.38, 0.30] }
    ]
  }
});
const sky = SKY.legacy.sky;
const giant = SKY.legacy.giant;
const giantDir = SKY.legacy.giantDir;
const GIANT_DIST = SKY.legacy.GIANT_DIST;

SKY.modes({
  hours: HOURS,
  hooks: LIGHT_HOOKS,
  set: function (m) {
    LIGHT_MODE = m;
    FC.setNight(m === 'night' ? 1.0 : (m === 'dawn' ? 0.35 : 0.0));
  }
});
function setLightMode(m) { SKY.setMode(m); }
