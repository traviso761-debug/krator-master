// settlements/battered-port/tools/sample_site.js: the closed-form site heightfield BP_SITE (src/40-bp-cinder-site.js, [G data])
// sampled in node, for the Godot ground bake (bake_ground.py) and the tests. It loads the fragment and the core modules it reads
// (core/rand's KRAND, core/world's WSMOOTH, WRELIEF and WMICRO v2) with vm, as settlements/guari/gu-load.js loads Guari's.
//
//   node settlements/battered-port/tools/sample_site.js <in.bin> <out.bin>
//     in:  float64le pairs (x, z): metres east and south of the pin (px 435,259)
//     out: float64le quadruples per point: h (BP_SITE.bareGround, metres above sea level); townDist (metres outside the wards
//          D1-D6, 0 inside); rim (1 inside a rim ward D1-D5, else 0); basalt (0..1: the feeder dikes' ribs and the plug's core)
//   node settlements/battered-port/tools/sample_site.js --records
//     the site's records as JSON (the Kettle, the plug, the wards, the dikes, the hoists, the sea cave, the bolt-hole, the springs)
//   require('./sample_site.js') gives {BP_SITE, sample(xs, zs), records()} for a node test.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
['core/rand/08-core-rand.js', 'core/world/40-world-smooth.js', 'core/world/43-world-relief.js', 'core/world/43m-world-micro.js',
 'settlements/battered-port/src/40-bp-cinder-site.js'].forEach(load);
const S = global.BP_SITE || vm.runInThisContext('BP_SITE');

function smooth(a, b, v) { let t = (v - a) / (b - a); t = t < 0 ? 0 : t > 1 ? 1 : t; return t * t * (3 - 2 * t); }

function sample(xs, zs) {
  const n = xs.length, out = new Float64Array(n * 4);
  for (let k = 0; k < n; k++) {
    const x = xs[k], z = zs[k];
    out[4 * k] = S.bareGround(x, z);
    out[4 * k + 1] = S.townDist(x, z);
    let rim = 0;
    for (let d = 0; d < 5; d++) if (S.inPoly(x, z, S.DISTRICTS[d].poly)) { rim = 1; break; }
    out[4 * k + 2] = rim;
    const plug = 1 - smooth(S.PLUG.rCore * 0.55, S.PLUG.rCore, Math.hypot(x - S.PLUG.x, z - S.PLUG.z));
    out[4 * k + 3] = Math.max(S.dikeLiftAt(x, z).rib01, plug);
  }
  return out;
}

function records() {
  const o = {};
  for (const k of ['PIN_PX', 'SEED', 'KETTLE', 'PLUG', 'TSUNAMI_FLOOR_M', 'DIKES', 'HOISTS', 'SEA_CAVE', 'BOLT_HOLE', 'SPRINGS']) o[k] = S[k];
  o.DISTRICTS = S.DISTRICTS.map(d => ({id: d.id, key: d.key, name: d.name, tier: d.tier, role: d.role, elevBand: d.elevBand, poly: d.poly}));
  return o;
}

module.exports = {BP_SITE: S, sample, records};

if (require.main === module) {
  if (process.argv[2] === '--records') { process.stdout.write(JSON.stringify(records())); process.exit(0); }
  const [inp, outp] = process.argv.slice(2);
  if (!inp || !outp) { console.error('usage: node sample_site.js <in.bin> <out.bin> | --records'); process.exit(2); }
  const b = fs.readFileSync(inp);
  const a = new Float64Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.byteLength));
  const n = a.length / 2, xs = new Float64Array(n), zs = new Float64Array(n);
  for (let k = 0; k < n; k++) { xs[k] = a[2 * k]; zs[k] = a[2 * k + 1]; }
  fs.writeFileSync(outp, Buffer.from(sample(xs, zs).buffer));
}
