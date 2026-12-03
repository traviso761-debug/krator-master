// node settlements/isle-demo/tests/test-isle-names.js: the isle's people named by core/names (src/47z-isle-names.js on
// core/names/40-names-sim.js), without a browser. Plans both towns and declares them (as test-isle-week.js does), then checks
// ISLE.names.check (every actor of the towns named, Kautoa's and Valapo's as Islanders, some carrying a parent of their house) with its negative, that a day of the sim leaves every name as it was (a name is a function of the id),
// and that a second run of the plan (in its own process) names the same people the same. Build first (python3 build.py).
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const HERE = path.join(__dirname, '..'), PLAN = path.join(HERE, 'dist', 'isle-city.plan.js');
if (!fs.existsSync(PLAN) || fs.readFileSync(PLAN, 'utf8').startsWith('version https://git-lfs')) { console.log('FAIL  dist/isle-city.plan.js is missing (python3 build.py)'); process.exit(1); }
global.window = global;
function plan() {
  vm.runInThisContext(fs.readFileSync(PLAN, 'utf8'), { filename: 'isle-city.plan.js' });
  ISLE.initWorld();
  const plans = ISLE.TOWNS.map(town => { const S0 = SITE_INIT.towns[town], G = ISLE.siteGround(S0, ISLE.PROG[town]);
    return { G, R: ISLE.city(town, { site: S0, ground: G, tags: KTAGS.create({ build: 'isle-demo:' + town }), dims: k => ISLE_DIMS[k] || null, vdims: k => ISLE_VDIMS[k] || null }) }; });
  ISLE.simDeclare(plans);
  return SIM.all('actor').filter(a => !a.transient).map(a => a.id + '=' + (SIM.nameOf(a) || {}).name);
}
if (process.argv[2] === 'list') { console.log(JSON.stringify(plan())); process.exit(0); }   /* the second run, in its own process */
const first = plan();
const r = ISLE.names.check();
T.ok(r.name, r.ok, r.detail);
T.neg('a Kautoan named as a Kimr is caught', o => ISLE.names.check(o).ok, { wrong: true }, {});
const before = SIM.all('actor').filter(a => !a.transient).map(a => a.id + '=' + SIM.nameOf(a).name).join();
ISLE.simWeek('Valapo', 1440);
const after = SIM.all('actor').filter(a => !a.transient).map(a => a.id + '=' + (SIM.nameOf(a) || {}).name);
T.ok('a day of the sim leaves every name as it was', after.slice(0, before.split(',').length).join() === before, after.length + ' actors');
const second = JSON.parse(require('child_process').execFileSync(process.execPath, [__filename, 'list'], { maxBuffer: 1 << 28 }).toString());
T.ok('a fresh plan names the same people the same', JSON.stringify(second) === JSON.stringify(first), first.length + ' actors; e.g. ' + first.slice(0, 3).join(', '));
T.done();
