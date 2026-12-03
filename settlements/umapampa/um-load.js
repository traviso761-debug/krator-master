// The loader shared by test-um-town.js and bake_umapampa.js (Guari/Airuna shape): core/rand, core/space and
// core/city in node, the baked ground (godot/data/umapampa/near.bin, bilinear; mid.bin beyond it; wide.bin beyond that),
// its wet field, the Guari & highland-adapted Jimjamite compound footprints, and Umapampa's 4.5k layout.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const ROOT = path.join(__dirname, '..', '..');
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });

['core/rand/08-core-rand.js', 'core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'city'))
  .filter(f => /^\d\d-city-.*\.js$/.test(f) && !/host|squares|radial|covered/.test(f))
  .sort()
  .forEach(f => load('core/city/' + f));

KCITY.lib = {
  SL,
  plan: () => PLAN,
  tune: () => TUNE,
  KSPACE,
  Raster,
  OCC,
  obb,
  obbCorners,
  segDist,
  polySegDist,
  resample,
  clamp,
  inPoly,
  cg: () => CG,
};

load('settlements/umapampa/src/40-um-town.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/hamlet/ext/21-hamlet-guari.js');
load('core/world/42-world-roads.js');
['10-camp-cultures.js', '20-camp-census.js', '30-camp-pitch.js', '50-camp-tents.js'].forEach(f => load('core/camp/' + f));
load('settlements/umapampa/src/42-um-country.js');

const GD = path.join(ROOT, 'godot', 'data', 'umapampa');
const META = JSON.parse(fs.readFileSync(path.join(GD, 'ground.json'), 'utf8'));
const grid = s => {
  const b = fs.readFileSync(path.join(GD, s.file));
  return { s, a: new Float32Array(b.buffer, b.byteOffset, b.byteLength / 4) };
};
const NEAR = grid(META.near);
const MID = grid(META.mid);
const WIDE = grid(META.wide);
const wgrid = (s, file) => ({ s, a: fs.readFileSync(path.join(GD, file)) });
const NEARW = wgrid(META.near, META.near.wet);
const MIDW = wgrid(META.mid, META.mid.wet);

const sample = (G, x, z) => {
  const s = G.s, n = s.n, fx = (x + s.half) / s.cell, fz = (z + s.half) / s.cell;
  const i = Math.max(0, Math.min(n - 2, Math.floor(fx)));
  const j = Math.max(0, Math.min(n - 2, Math.floor(fz)));
  const tx = Math.max(0, Math.min(1, fx - i));
  const tz = Math.max(0, Math.min(1, fz - j));
  const a = G.a[j * n + i], b = G.a[j * n + i + 1], c = G.a[(j + 1) * n + i], d = G.a[(j + 1) * n + i + 1];
  return (a + (b - a) * tx) * (1 - tz) + (c + (d - c) * tx) * tz;
};

const inside = (s, x, z, m) => Math.abs(x) < s.half - m && Math.abs(z) < s.half - m;
const ground = (x, z) => inside(META.near, x, z, 4) ? sample(NEAR, x, z) : inside(META.mid, x, z, 32) ? sample(MID, x, z) : sample(WIDE, x, z);
const wet = (x, z) => inside(META.near, x, z, 4) ? sample(NEARW, x, z) / 255 : inside(META.mid, x, z, 32) ? sample(MIDW, x, z) / 255 : 0;
const water = (x, z) => {
  for (const L of META.lakes || []) {
    if (x > L.box[0] && x < L.box[2] && z > L.box[1] && z < L.box[3] && ground(x, z) < L.level) return L.level;
  }
  return -1e9;
};
global.WORLD = {
  box: () => [-META.wide.half + 4000, -META.wide.half + 4000, META.wide.half - 4000, META.wide.half - 4000],
  Hland: (x, z) => ground(x, z),
  water,
};

const DIMS = {
  gu_cancha_lord: { w: 28, d: 22, h: 6.2 },
  gu_cancha_mid: { w: 20, d: 16, h: 5.4 },
  gu_cancha_small: { w: 14, d: 12, h: 5.0 },
  jj_puna_lord: { w: 24, d: 18, h: 8.5 },
  jj_puna_mid: { w: 18, d: 14, h: 7.4 },
  jj_puna_small: { w: 13, d: 11, h: 6.4 },
};
const dims = (k, v) => DIMS[k] ? { key: k, v: v || 0, w: DIMS[k].w, d: DIMS[k].d, h: DIMS[k].h, fw: DIMS[k].w, fd: DIMS[k].d } : null;

module.exports = {
  ROOT,
  META,
  ground,
  wet,
  water,
  dims,
  DIMS,
  make: o => UM_TOWN.make(Object.assign({
    dims,
    ground,
    streams: META.streams_lines || [],
    lakes: META.lakes || [],
    springs: META.springs || [],
  }, o || {})),
  country: T => UM_COUNTRY.make({
    ground,
    wet,
    lakes: META.lakes || [],
    streams: META.streams_lines || [],
    roads: T.roads,
    maidan: T.maidan || [],
    zone: T.zone || [],
    fixed: T.fixed || [],
    ways: T.ways || [],
  }),
};

if (require.main === module) {
  const t0 = Date.now();
  const T = module.exports.make();
  console.log('Umapampa in ' + (Date.now() - t0) + ' ms: ' + T.census.buildings + ' compounds, ' + T.census.people + ' people; ' + T.ways.length + ' ways; ' + T.dropped.length + ' dropped');
  console.log(JSON.stringify(T.census.byDistrict), JSON.stringify(T.census.byKey));
}
