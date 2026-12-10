// ================================================================= HOST — shared sky & atmosphere (core/atmos)  [web]
// The standard Krator sky (gas giant, sun, clouds) over a cold, overcast cinder plain with snow-streaked ridges (the
// owner's references). The site is not yet on the scale model: `site` is a placeholder until the arcology is placed.
let LIGHT_MODE = 'day';
const LIGHT_HOOKS = [];
const HOURS = { day: 13.4, dawn: 6.6, night: 22.4 };

ATMOS.bindHost({
  THREE: THREE, scene: scene, camera: camera, renderer: renderer, ticks: TICKS,
  ground: function (x, z) { return terrainH(x, z); },
  hour: function () { return HOURS[LIGHT_MODE]; },
  seed: 8128,
  viewH: function () { return innerHeight; }
});
BIO.bindAtmosWind();
BIO.setA2C(renderer);

const SKY = ATMOS.skyBiome({
  renderer: renderer, camera: camera, scene: scene, sun: sun,
  site: { px: 412, py: 335 },
  preset: {
    air: { pressure: 1.18, humidity: 0.78 },
    clouds: { cover: 0.62, cumulus: 0.42, cirrus: 0.4 },
    fogDensity: 0.00013,
    ridges: [
      { base: 2.2, amp: 1.0, cycles: 20, octaves: 3, seed: 61, win: [315, 90, 1], floor: -1, dist: 140000, haze: 0.03, forestH: 0, rock: [0.30, 0.31, 0.33], snowH: 1400, snow: [0.92, 0.93, 0.95] },
      { base: 3.2, amp: 9.0, cycles: 9, octaves: 4, peaks: 14, peakAmp: 6.5, seed: 62, win: [90, 120, 2.4], floor: -2, dist: 46000, snowH: 900, forestH: 0, haze: 0.07, rock: [0.20, 0.21, 0.23], snow: [0.93, 0.94, 0.96] },
      { base: 1.4, amp: 3.0, cycles: 15, octaves: 3, seed: 63, win: [[200, 60, 1], [20, 50, 1]], floor: -2, dist: 30000, haze: 0.10, forestH: 0, rock: [0.18, 0.19, 0.2], snowH: 600, snow: [0.9, 0.91, 0.93] }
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
    SA.setNight(m === 'night' ? 1.0 : (m === 'dawn' ? 0.35 : 0.0));
  }
});
function setLightMode(m) { SKY.setMode(m); }
