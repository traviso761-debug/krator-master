/* kits/interiors/tests/test-furnish-floor.js: K3 of tools/asbuilt/FIX-PLANS.md (plan 3), the furnishing floor. Every interior
   set's rooms furnished in node through the master catalog (kits/catalog, as the pages furnish them: IX.catalogAdapter), and
   each furnished room of minArea m2 or more held against tools/asbuilt/furnish_targets.json (m2 of floor per piece by kind,
   the as-built tool's `sparse` finding): a room with more floor per piece than its kind's target is UNDER.
   Thin furnishing is common when the test was written (2026-12-07: 909 of 1,852 large rooms), so it is a ratchet: per set,
   the rooms under target may not rise above furnish-floor-expected.json's count; lower the count when a set is furnished
   better (--write rewrites it from this run).
     node kits/interiors/tests/test-furnish-floor.js            a fixed sample: per set, its first SAMPLE large rooms (test_all; seconds)
     node kits/interiors/tests/test-furnish-floor.js --all      every room (about four minutes: test_all --nightly)
     ... --write                                                 rewrite the expected counts of the mode run
     ... --list                                                  print every room under target */
'use strict';
const fs = require('fs'), vm = require('vm'), path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ALL = process.argv.includes('--all'), WRITE = process.argv.includes('--write'), LIST = process.argv.includes('--list');
const MODE = ALL ? 'all' : 'sample', SAMPLE = 6;
const EXP_FILE = path.join(__dirname, 'furnish-floor-expected.json');
const TARGETS = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools', 'asbuilt', 'furnish_targets.json'), 'utf8'));
const RULES = TARGETS.rules.map(q => [new RegExp(q.kinds, 'i'), q.m2]);
function target(kind) { for (const [rx, m2] of RULES) if (rx.test(String(kind || ''))) return m2; return null; }
/* the check: a room of minArea or more, with a target, holding fewer pieces than its floor asks for */
function under(area, kind, pieces) { const t = target(kind); return t != null && area >= TARGETS.minArea && (!pieces || area / pieces > t); }

/* ---------------------------------------------------------------- the catalog and the interiors in one context, as test-form.js */
const AT = require(path.join(ROOT, 'core', 'catalog', 'catalog-files.js'));
const ctx2d = new Proxy({}, { get: (t, k) => {
  if (k === 'measureText') return () => ({ width: 10 });
  if (k === 'createLinearGradient' || k === 'createRadialGradient' || k === 'createPattern') return () => ({ addColorStop() {} });
  if (k === 'getImageData') return () => ({ data: new Uint8ClampedArray(4) });
  return typeof k === 'string' ? () => {} : undefined;
}, set: () => true });
const g = { console: { log() {}, warn() {}, error() {} } };
for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g)) g[k] = globalThis[k];
g.self = g; g.window = g; g.globalThis = g;
g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
vm.createContext(g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'three.min.js'), 'utf8'), g);
const cultures = fs.readdirSync(path.join(ROOT, 'kits', 'catalog')).filter(f => /^krator-master-furniture-.*\.js$/.test(f)).sort();
const files = ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js'].concat(cultures, ['krator-furniture-runtime.js']);
vm.runInContext('var scene = { add() {}, remove() {} };\n' + files.map(f => fs.readFileSync(AT(f), 'utf8')).join('\n;\n'), g);
let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(None).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle (kits/interiors/kit_bundle.py)'); process.exit(1); }
vm.runInContext(js + ';globalThis.KratorInteriors = KratorInteriors;', g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'interiors', 'adapters', 'catalog-adapter.js'), 'utf8'), g);
const IX = g.KratorInteriors, cat = IX.catalogAdapter();

/* ---------------------------------------------------------------- furnish: every room (--all), or per set its first SAMPLE rooms that the check reads */
const bySet = {}, rows = [];
let rooms = 0, pieces = 0, errors = 0;
const t0 = Date.now();
for (const S of IX.sets.list) {
  let taken = 0;
  bySet[S.set] = 0;
  for (const it of S.items) {
    if (it.skip) continue;
    if (!ALL && taken >= SAMPLE) break;
    let inst; try { inst = IX.sets.instantiate(it, 0, 0, 0, { register: false }); } catch (e) { errors++; continue; }
    for (const R of inst.rooms) {
      const area = R.area || 0;
      if (target(R.kind) == null || area < TARGETS.minArea) continue;
      if (!ALL && taken >= SAMPLE) break;
      taken++;
      let n; try { n = IX.furnishRoom(R, cat, { seed: 0 }).placements.length; } catch (e) { errors++; continue; }
      rooms++; pieces += n;
      if (under(area, R.kind, n)) { bySet[S.set]++; rows.push(S.set + '/' + it.key + ' ' + R.id + ' (' + R.kind + ', ' + area.toFixed(0) + ' m2): ' + n + ' pieces, target one per ' + target(R.kind) + ' m2'); }
    }
  }
}
if (LIST) rows.forEach(r => console.log('  ' + r));
const nUnder = Object.values(bySet).reduce((a, b) => a + b, 0);
T.ok('the rooms furnished (' + MODE + ')', rooms > (ALL ? 1000 : 100) && !errors, rooms + ' rooms, ' + pieces + ' pieces, ' + errors + ' errors, ' + Math.round((Date.now() - t0) / 1000) + ' s');

let EXP = {};
try { EXP = JSON.parse(fs.readFileSync(EXP_FILE, 'utf8')); } catch (e) { EXP = {}; }
if (WRITE) {
  EXP.what = 'K3 (tools/asbuilt/FIX-PLANS.md plan 3): per interior set, its rooms under the furnishing floor (tools/asbuilt/furnish_targets.json) when kits/interiors/tests/test-furnish-floor.js last wrote it, in the sample run and in --all. A count may only fall.';
  EXP[MODE] = Object.fromEntries(Object.entries(bySet).filter(([, v]) => v).sort());
  fs.writeFileSync(EXP_FILE, JSON.stringify(EXP, null, 1) + '\n');
  console.log('wrote ' + path.relative(ROOT, EXP_FILE).split(path.sep).join('/') + ' (' + MODE + ': ' + nUnder + ' under target)');
}
const lim = EXP[MODE] || {}, over = Object.keys(bySet).filter(s => bySet[s] > (lim[s] || 0)), fell = Object.keys(lim).filter(s => (bySet[s] || 0) < lim[s]);
T.ok('no set has more rooms under the furnishing floor than furnish-floor-expected.json allows (' + MODE + ')', !over.length,
  over.length ? over.map(s => s + ' ' + bySet[s] + ' > ' + (lim[s] || 0)).join(', ') + '; first: ' + rows.filter(r => over.some(s => r.startsWith(s + '/'))).slice(0, 3).join(' | ')
    : nUnder + ' rooms under target, none over the expected counts');
if (fell.length) console.log('note: under their expected count (lower it: --write): ' + fell.map(s => s + ' ' + (bySet[s] || 0) + ' < ' + lim[s]).join(', '));

/* ---------------------------------------------------------------- negatives: the check itself */
T.neg('a 120 m2 study with 5 pieces is under (target one per 7 m2)', q => !under(120, 'study', q), 5, 20);
T.neg('a 90 m2 bedroom with no piece is under', q => !under(90, 'bedroom', q), 0, 12);
T.ok('a corridor and a small room are not read', !under(200, 'corridor', 0) && !under(40, 'study', 0));
T.done();
