// BATTER_PHYS golden for the Godot twin (godot/krator/biome/batter_phys.gd, godot/tests/batter_phys_test.gd):
//   node biomes/batteredisle/tests/test-batter-phys.js            check the committed golden still matches the JS
//   node biomes/batteredisle/tests/test-batter-phys.js --golden   rewrite tests/golden-batter-phys.json
// Inputs are drawn from a KRAND stream and quantised to multiples of 1/1024 (exact binary fractions), so the JSON text
// parses to the same doubles in GDScript. Every function of BATTER_PHYS is sampled: cinderConeAt, tsunamiShadowAt,
// blowholeAt, springLineAt, windShearAt, coconutStrandAt; the chained ones read the cone's own outputs as a world would.
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

const HERE = path.resolve(__dirname, '..');
const ROOT = path.resolve(HERE, '..', '..');
const GOLDEN = path.join(__dirname, 'golden-batter-phys.json');
const read = rel => fs.readFileSync(path.join(ROOT, rel), 'utf8');

const ctx = { console: console, Math: Math, JSON: JSON, Object: Object, Array: Array, Number: Number };
ctx.globalThis = ctx;
vm.createContext(ctx);
['core/rand/08-core-rand.js', 'biomes/batteredisle/src/40-biome-batter-phys.js']
 .forEach(f => vm.runInContext(read(f), ctx, { filename: f }));
const { BATTER_PHYS, KRAND } = ctx;

const q = v => Math.round(v * 1024) / 1024;
const plain = o => JSON.parse(JSON.stringify(o));

function samples() {
 const s = KRAND.stream(KRAND.child(0x42415452, 'golden-batter-phys'));
 const r = (a, b) => q(a + (b - a) * s.next());
 const out = [];
 const N = 320;
 for (let i = 0; i < N; i++) {
  /* cone: across the isle's map cells (430..500, 236..264) with a station-local offset; every 8th forces a lithology,
     every 5th crosses a local dike strike; a quarter sit on the plug's neck, a quarter on the coastal bench */
  const band = i % 4;
  const cone = {
   px: Math.round(r(430, 500)), py: Math.round(r(236, 264)),
   localX: r(-240, 240), localZ: r(-240, 240),
   elevM: band === 0 ? r(560, 880) : (band === 1 ? r(0, 70) : r(0, 400))
  };
  if (band === 0) { cone.px = 474 + Math.round(r(-1, 1)); cone.py = 248 + Math.round(r(-1, 1)); }
  if (i % 8 === 3) cone.forceLithology = i % 16 === 3 ? 'sedimentary' : 'ultramafic';
  if (i % 5 === 2) cone.localDikeDistM = r(-14, 14);
  if (i % 11 === 6) cone.azDeg = r(-90, 450);
  if (i % 13 === 9) cone.distPlugKm = r(0, 40);
  const coneOut = plain(BATTER_PHYS.cinderConeAt(cone));

  const ts = { azFromCenterDeg: r(-180, 540), coastSlope: r(0, 0.95), shoalDepthM: r(-240, 260), tier: 1 + (i % 3) };
  const tsOut = plain(BATTER_PHYS.tsunamiShadowAt(ts));

  /* blowhole: half on the WNW dike-tuff contacts where it can fire, half anywhere */
  const live = i % 2 === 0;
  const bh = {
   dikeRib01: live ? r(0.55, 1) : coneOut.dikeRib01,
   palagonite01: live ? r(0.2, 1) : coneOut.palagonite01,
   elevM: live ? r(2, 30) : r(-5, 120),
   coastDistM: live ? r(0, 75) : r(0, 300),
   waveEnergy: r(0, 2),
   swellPhase: r(0, 1),
   exposedWNW: live ? (i % 6 !== 4) : tsOut.exposedWNW,
   drawdownM: live ? r(-8, 0) : tsOut.drawdownM
  };
  const bhOut = plain(BATTER_PHYS.blowholeAt(bh));

  const sp = { elevM: band === 1 ? r(10, 130) : r(0, 300), scoriaDepthM: live ? coneOut.scoriaDepthM : r(0, 5),
   palagonite01: live ? coneOut.palagonite01 : r(0, 1), upslopeCatchKm2: r(-1, 14) };
  const spOut = plain(BATTER_PHYS.springLineAt(sp));

  const ws = { elevM: r(0, 880), azFromCenterDeg: r(-90, 450), gullyShelter01: r(-0.2, 1.2) };
  const wsOut = plain(BATTER_PHYS.windShearAt(ws));

  const cc = { exposedWNW: i % 7 === 0, hasSea: i % 9 !== 0, elevASL: r(-2, 60), slope: r(0, 0.9),
   dikeRib01: r(0, 1), azFromCenterDeg: r(0, 360) };
  if (i % 3 === 1) cc.seaClearM = r(0, 20);
  const ccOut = plain(BATTER_PHYS.coconutStrandAt(cc));

  out.push({
   cinderConeAt: { in: cone, out: coneOut },
   tsunamiShadowAt: { in: ts, out: tsOut },
   blowholeAt: { in: bh, out: bhOut },
   springLineAt: { in: sp, out: spOut },
   windShearAt: { in: ws, out: wsOut },
   coconutStrandAt: { in: cc, out: ccOut }
  });
 }
 return out;
}

const S = samples();
const golden = {
 format: 'krator-golden-batter-phys',
 version: 1,
 source: 'biomes/batteredisle/src/40-biome-batter-phys.js',
 note: 'inputs quantised to 1/1024; outputs as BATTER_PHYS returns them (rounded with toFixed); the Godot twin matches within 1e-4',
 dikeAz: plain(BATTER_PHYS.DIKE_AZ),
 samples: S
};

if (process.argv.includes('--golden')) {
 /* one sample per line: small, and a diff shows which point moved */
 const head = Object.assign({}, golden, { samples: null });
 const text = JSON.stringify(head).replace(/"samples":null\}$/, '"samples":[\n' +
  S.map(x => JSON.stringify(x)).join(',\n') + '\n]}');
 fs.writeFileSync(GOLDEN, text + '\n', { encoding: 'utf8' });
 console.log('wrote ' + path.relative(ROOT, GOLDEN).replace(/\\/g, '/') + ': ' + S.length + ' samples');
}

/* coverage: the golden must reach every branch the twin has to get right */
const cnt = f => S.filter(f).length;
const active = cnt(x => x.blowholeAt.out.active);
T.ok('golden fires blowholes and silences them (both branches sampled)', active >= 40 && active <= S.length - 40, 'active ' + active);
const sed = cnt(x => x.cinderConeAt.out.lithology === 'sedimentary');
T.ok('golden reaches both lithologies (sedimentary collar and ultramafic cone)', sed >= 10 && sed <= S.length - 10, 'sedimentary ' + sed);
T.ok('golden reaches the plug neck and scoria cover', cnt(x => x.cinderConeAt.out.plugColumnar01 > 0.5) >= 10 &&
 cnt(x => x.cinderConeAt.out.scoriaDepthM > 0.5) >= 10);
T.ok('golden reaches spring seeps, both trimline modes and coconut strands', cnt(x => x.springLineAt.out.seepFlowLs > 0.5) >= 10 &&
 cnt(x => x.tsunamiShadowAt.out.exposedWNW) >= 20 && cnt(x => !x.tsunamiShadowAt.out.exposedWNW) >= 20 &&
 cnt(x => x.coconutStrandAt.out.strandOk) >= 10);

/* the committed golden is the JS's output: a change to 40-biome-batter-phys.js must rewrite it (and move the twin) */
const differs = (a, b) => JSON.stringify(a) !== JSON.stringify(b);
const have = fs.existsSync(GOLDEN);
T.ok('golden-batter-phys.json exists (run with --golden)', have);
const committed = have ? JSON.parse(fs.readFileSync(GOLDEN, 'utf8')) : { samples: [] };
T.neg('the committed golden matches BATTER_PHYS (a perturbed output is caught)',
 g => !differs(g.samples, S),
 (() => { const g = JSON.parse(JSON.stringify(golden)); g.samples[7].tsunamiShadowAt.out.trimElevM += 0.01; return g; })(),
 committed);
T.done();
