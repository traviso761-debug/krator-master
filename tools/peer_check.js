#!/usr/bin/env node
/* tools/peer_check.js -- the Sim master's peer check (step 3; core/simulation/params/README.md, "The peer check").
   Every region's valley spec, side by side: a settlement that differs from its peers must differ through its inputs or
   through a ledger entry (core/simulation/params/ledger.json), never through a bare factor.

     node tools/peer_check.js                 the static check: every spec built (no run), compared, ratcheted
     node tools/peer_check.js --run [days]    adds the run: each region simulated headless (120 days), needs met and shortages
     node tools/peer_check.js --write         rewrite tools/peer_ratchet.json with today's flags (on purpose only)
     node tools/peer_check.js --json          print the figures, not the report
     node tools/peer_check.js --region <id>   (internal) one region in this process: prints its figures as JSON

   What it compares (the static check):
     work    output a person-hour of each (works kind, good): `rate`, or a batch's out / hours, times its site's `yield`.
             Peers are the same kind making the same good anywhere. A site with a `grade` is an input (kits/resources'
             grades) and is reported, not flagged; a bare `yield` is a factor and is flagged.
     diet    energy a head a day: each settlement's `eats` x economy.food_energy (grain-equivalent kg), against its need by
             needs.diet_energy (base, its `heavy` share, its `bodies`). Cultures differ in their foods, not in what a body burns
             (ledger diet-grain-by-tune).
   The run adds, per settlement: the share of its food need met (eaten against eaten + hungry) and its shortages.
   A flag is a settlement (or a works) outside its peers: more than TOL off the peers' median and beyond 2 MADs.
   Excused when an accepted ledger entry names it (scope ref) or the region; else it must be in the ratchet, or it fails.
   Benchmarks (the isle demo, Voth's stocks proof, test-sim.js) are not regions here and are never flagged against. */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process'), vm = require('vm');
const ROOT = path.join(__dirname, '..');
const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
const RATCHET = path.join(__dirname, 'peer_ratchet.json');
const PARAMS = JSON.parse(rd('core/simulation/params/params.json')).params;
const LEDGER = JSON.parse(rd('core/simulation/params/ledger.json')).entries;
const TOL = { work: 0.05, met: 0.05, spread: 1.5 };
/* a good's fuel role (the role check): burned for power (an input of a batch that makes `power`), or drawn by a fuel works
   (wells, derricks, refineries). A good that is food (a row in economy.food_energy) must not have one: the Dome's cooking
   oil and the Geomancers' crude were one good, `oil`, until 2026-12-04, and the capital's generator burned the Dome's food */
const FUEL_KINDS = ['pumpjacks', 'derrick', 'wells', 'refinery'];   /* the diet's band is needs.diet_energy.band */
const quant = (a, q) => { const s = a.slice().sort((x, y) => x - y), i = (s.length - 1) * q, lo = Math.floor(i); return s[lo] + (s[Math.min(s.length - 1, lo + 1)] - s[lo]) * (i - lo); };

/* ---------------------------------------------------------------- the regions: how each test builds its valley */
const SIMS = () => fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort().map(f => 'core/simulation/' + f);
const DIR = (d, re) => fs.readdirSync(path.join(ROOT, d)).filter(f => re.test(f)).sort().map(f => d + '/' + f);
const BASE = () => ['core/clock/20-core-clock.js'].concat(SIMS(), ['core/region/00-region-core.js']);
const SITES = () => [JSON.parse(rd('openworld/xanadu-oidong-highrift/plan/sites.json')), JSON.parse(rd('openworld/oidong-highrift/plan/sites.json'))];
const REGIONS = {
  south: { about: 'Xanadu, Longsong, the Catch, the Bowl, the Stalker Range, the West Rift, the Lizardmen (SOUTH_JOIN)',
    pre: () => ['core/clock/20-core-clock.js', 'core/rand/08-core-rand.js'].concat(DIR('kits/crops/src', /^\d\d-crop-.*\.js$/), SIMS(),
      DIR('core/space', /^\d.*\.js$/), DIR('core/camp', /^\d/), ['core/region/00-region-core.js']),
    post: ['core/region/50-region-valley.js', 'core/region/51-region-allot.js', 'core/region/52-region-raid.js', 'core/region/data/xan-tune.js',
      'settlements/longsong/src/15-ls-tune.js', 'core/region/data/east-rift.js', 'core/region/data/catch-tune.js', 'core/region/data/bowl-tune.js',
      'core/region/data/stalker-tune.js', 'core/region/data/wr-tune.js', 'settlements/gila/src/88-gl-records.js', 'core/region/data/lz-tune.js',
      'core/region/data/south-join.js'],
    valley: () => { const [PX, PL] = SITES(); return SOUTH_JOIN.valley(PX, PL, {}); } },
  fc: { about: 'the Free Clans (FC_ARDENT)', post: ['core/region/50-region-valley.js', 'core/region/data/fc-tune.js', 'settlements/ardent/sim/fc-ardent.js'],
    valley: () => FC_ARDENT.valley() },
  jj: { about: 'Jimjam (JJ_KINGDOM)', post: ['core/region/50-region-valley.js', 'core/region/data/fc-tune.js', 'core/region/data/jj-tune.js', 'settlements/jimjam/sim/jj-kingdom.js'],
    valley: () => JJ_KINGDOM.valley() },
  shumar: { about: 'Shumar (SHUMAR_TUNE)', post: ['core/region/50-region-valley.js', 'core/region/data/shumar-tune.js'], valley: () => SHUMAR_TUNE.valley({}) },
  ehighlands: { about: 'the East Highlands (EHIGHLANDS_TUNE)', post: ['core/region/50-region-valley.js', 'core/region/data/ehighlands-tune.js'],
    valley: () => EHIGHLANDS_TUNE.valley({}) }
};

/* ---------------------------------------------------------------- one region, in this process */
function figures(region, runDays) {
  const R = REGIONS[region];
  global.window = global;
  const H = { TUNE: { sim: {} } };
  const run = f => vm.runInThisContext(rd(f), { filename: f });   /* as the region tests: top-level consts shared across files */
  (R.pre ? R.pre() : BASE()).forEach(run);
  KREGION.use(H);
  R.post.forEach(run);
  const V = R.valley();
  if (H.valleyCrafts) H.valleyCrafts(V);   /* as H.simValley sees them: the crafts on economy.craft_rate */
  const out = { region, goods: {}, settlements: {}, works: [], fuel: [] };
  Object.keys(V.goods).forEach(g => { out.goods[g] = V.goods[g].unit || null; });
  V.settlements.forEach(s => {
    out.settlements[s.id] = { name: s.name || s.id, people: s.people, eats: s.eats || {}, heavy: s.heavy || 0, bodies: s.bodies || null };
    (s.works || []).forEach(w => {
      const site = w.site || null, y = site && site.yield != null ? site.yield : 1, ph = [];
      if (w.craft) (w.batch ? Object.keys(w.batch.out) : w.out).forEach(g => ph.push([g, w.craft.rate]));   /* its people at the table's rate (the actors' rate is rounded to whole actors) */
      else if (w.batch) Object.keys(w.batch.out || {}).forEach(g => ph.push([g, w.batch.out[g] / w.batch.hours]));
      else (w.out || []).forEach(g => ph.push([g, w.rate == null ? 0 : w.rate]));
      if (w.batch && Object.keys(w.batch.out || {}).indexOf('power') >= 0) Object.keys(w.batch.in || {}).forEach(g => out.fuel.push({ s: s.id, id: w.id, good: g, how: 'burned for power' }));
      if (FUEL_KINDS.indexOf(w.kind) >= 0) (w.batch ? Object.keys(w.batch.out || {}) : w.out || []).forEach(g => out.fuel.push({ s: s.id, id: w.id, good: g, how: 'drawn by a ' + w.kind }));
      if (w.herd) (Array.isArray(w.herd.out) ? w.herd.out : Object.keys(w.herd.out || {})).forEach(g => ph.push([g, w.herd.rate, ' herd']));   /* an animal-hour's, not a person's */
      ph.forEach(([g, r, per]) => { if (r > 0) out.works.push({ s: s.id, id: w.id, kind: w.kind + (per || ''), base: w.kind, good: g, ph: r * y, rate: r, yield: site && site.yield != null ? site.yield : null, grade: site ? site.grade || null : null }); });
    });
  });
  if (runDays) {
    H.simValley(V); H.valleyRun(runDays * 1440, 60);
    const B = H.valleyBooks().towns;
    Object.keys(B).forEach(id => { const b = B[id], x = out.settlements[id]; if (!x) return;
      x.eaten = b.eaten; x.hungry = b.hungry; x.short = b.short; x.days = runDays; });
  }
  return out;
}

/* ---------------------------------------------------------------- the comparison */
const median = a => { const s = a.slice().sort((x, y) => x - y), n = s.length; return n ? (n % 2 ? s[(n - 1) / 2] : (s[n / 2 - 1] + s[n / 2]) / 2) : NaN; };
const mad = a => { const m = median(a); return 1.4826 * median(a.map(x => Math.abs(x - m))); };
function outliers(rows, val, tol) {
  const xs = rows.map(val), m = median(xs), d = mad(xs);
  return rows.map((r, i) => ({ r, x: xs[i], m })).filter(o => o.m > 0 && Math.abs(o.x / o.m - 1) > tol && Math.abs(o.x - o.m) > 2 * d);
}
/* an accepted ledger entry excuses a flag only through its `peer` field: {checks: ['work'|'diet'|'met'], kinds?: [works kind],
   ids?: a regex over the settlement or works id}. Naming a region is not enough (diet-grain-by-tune is accepted on the
   condition that the peer check finds every diet in one band, so it cannot excuse one outside it) */
function excuse(check, sid, wid, kind) {
  const hit = LEDGER.find(e => { const P = e.peer; if (e.status !== 'accepted' || !P || (P.checks || []).indexOf(check) < 0) return false;
    if (P.kinds && (!kind || P.kinds.indexOf(kind) < 0)) return false;
    if (P.ids && !(new RegExp(P.ids).test(sid) || (wid && new RegExp(P.ids).test(wid)))) return false;
    return !!(P.kinds || P.ids); });
  return hit ? hit.id : null;
}
function compare(all) {
  const E = PARAMS['economy.food_energy'].value, flags = [], notes = [], seen = {};
  /* work: (kind, good) across every region */
  const groups = {};
  all.forEach(F => F.works.forEach(w => { if (seen['w' + w.id]) return; seen['w' + w.id] = 1; (groups[w.kind + '|' + w.good] = groups[w.kind + '|' + w.good] || []).push(Object.assign({ region: F.region }, w)); }));
  Object.keys(groups).sort().forEach(k => { const G = groups[k]; if (new Set(G.map(w => w.s)).size < 3) return;
    /* a group with no common rate: its middle half differs more than TOL.spread. One flag for the kind (the table owes it a
       rate); its members are not judged one by one, since there is no peer value to judge them by */
    const xs = G.map(w => w.ph), q1 = quant(xs, 0.25), q3 = quant(xs, 0.75), land = excuse('work', '', '', G[0].base);
    if (q1 > 0 && q3 / q1 > TOL.spread) {
      flags.push({ key: 'spread:' + k, what: 'spread ' + k + ': no common rate, the middle half of its ' + G.length + ' works ' + (q3 / q1).toFixed(2) + 'x apart (' + q1.toPrecision(3) + '-' + q3.toPrecision(3) + ' a person-hour)', excused: land });
      return; }
    outliers(G, w => w.ph, TOL.work).forEach(o => { const w = o.r;
      if (w.grade) { notes.push('work ' + w.id + ' (' + k + ') ' + (o.x / o.m).toFixed(2) + 'x its peers: a ' + w.grade + ' site, an input'); return; }
      const ex = excuse('work', w.s, w.id, w.base);
      flags.push({ key: 'work:' + w.id + ':' + w.good, what: 'work ' + w.id + ' (' + k + ') makes ' + (o.x / o.m).toFixed(2) + 'x its peers\' median a person-hour' + (w.yield != null ? ' (a bare site yield ' + w.yield + ')' : ''), excused: ex }); }); });
  /* diet: energy a head a day, every settlement */
  const S = [], noE = {};
  all.forEach(F => Object.keys(F.settlements).forEach(id => { if (seen['s' + id]) return; seen['s' + id] = 1; const s = F.settlements[id];
    let e = 0, any = false; Object.keys(s.eats).forEach(g => { if (E[g] == null) { noE[g] = (noE[g] || 0) + 1; return; } e += s.eats[g] * E[g]; if (E[g] > 0) any = true; });
    if (any) S.push({ id, region: F.region, s, e }); }));
  S.forEach(r => { const w = need(r.s); if (Math.abs(r.e / w - 1) > DE.band) flags.push({ key: 'diet:' + r.id, what: 'diet ' + r.id + ' (' + r.s.name + ', ' + r.region + ') eats ' + r.e.toFixed(3) + ' kg grain-eq a head a day, ' + (r.e / w).toFixed(2) + 'x its need ' + w.toFixed(3) + (r.s.heavy ? ' (heavy ' + (+r.s.heavy).toFixed(2) + ')' : '') + (r.s.bodies ? ' (bodies ' + JSON.stringify(r.s.bodies) + ')' : ''), excused: excuse('diet', r.id) }); });
  /* role: one good is not both food and fuel (no ledger excuse: a good that is both is two goods); and no good is named
     bare `oil`, which says neither (the owner, 2026-12-04: petroleum and cooking oil, for disambiguation) */
  const AMBIG = { oil: 'cookingoil or petroleum' };
  all.forEach(F => Object.keys(F.goods || {}).forEach(g => { if (AMBIG[g] && !flags.some(f => f.key === 'name:' + g)) flags.push({ key: 'name:' + g, what: 'name ' + g + ' (' + F.region + '): ambiguous, say which: ' + AMBIG[g], excused: null }); }));
  const fuel = {}; all.forEach(F => (F.fuel || []).forEach(u => { if (E[u.good] > 0) (fuel[u.good] = fuel[u.good] || []).push(u); }));
  Object.keys(fuel).sort().forEach(g => flags.push({ key: 'role:' + g, what: 'role ' + g + ': food (economy.food_energy ' + E[g] + ') and fuel: ' + fuel[g].slice(0, 3).map(u => u.id + ' ' + u.how).join(', ') + (fuel[g].length > 3 ? ' and ' + (fuel[g].length - 3) + ' more' : '') + ': make it two goods', excused: null }));
  /* met: the run's share of the food need met */
  const M = S.filter(r => r.s.eaten).map(r => { let got = 0, miss = 0; Object.keys(r.s.eaten).forEach(g => { if (E[g] > 0) got += r.s.eaten[g] * E[g]; });
    Object.keys(r.s.hungry || {}).forEach(g => { if (E[g] > 0) miss += r.s.hungry[g] * E[g]; }); return Object.assign({ met: got + miss > 0 ? got / (got + miss) : 1 }, r); });
  M.filter(r => r.met < 1 - TOL.met).forEach(r => flags.push({ key: 'met:' + r.id, what: 'met ' + r.id + ' (' + r.s.name + ', ' + r.region + ') met ' + (100 * r.met).toFixed(1) + '% of its food need over ' + r.s.days + ' days', excused: excuse('met', r.id) }));
  notes.push('not food (no row in economy.food_energy): ' + Object.keys(noE).sort().join(', '));
  return { flags, notes, counts: { works: Object.values(groups).reduce((n, G) => n + G.length, 0), groups: Object.keys(groups).length, settlements: S.length, run: M.length } };
}

/* a head's need (needs.diet_energy): base x heavy work's share x its bodies' mean ratio, from the spec's own inputs */
const DE = PARAMS['needs.diet_energy'].value;
function need(s) {
  const n = s.people || 1, B = s.bodies || {};
  let body = 1; Object.keys(B).forEach(b => { if (DE.body[b] == null) throw new Error('peer_check: no body ratio for ' + b + ' (needs.diet_energy.body)'); body += (DE.body[b] - 1) * B[b] / n; });
  return DE.base * (1 + (DE.heavy - 1) * Math.min(1, +s.heavy || 0)) * body;
}
/* ---------------------------------------------------------------- main */
function regionFigures(id, runDays) {
  const args = [__filename, '--region', id].concat(runDays ? ['--run', String(runDays)] : []);
  const r = cp.spawnSync(process.execPath, args, { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28 });
  if (r.status !== 0) throw new Error('peer_check: region ' + id + ' failed\n' + (r.stderr || '').slice(-2000));
  return JSON.parse(r.stdout);
}
function main(argv) {
  const at = f => argv.indexOf(f), has = f => at(f) >= 0;
  const runDays = has('--run') ? (+argv[at('--run') + 1] > 0 ? +argv[at('--run') + 1] : 120) : 0;
  if (has('--region')) { process.stdout.write(JSON.stringify(figures(argv[at('--region') + 1], runDays))); return 0; }
  const only = has('--only') ? argv[at('--only') + 1].split(',') : Object.keys(REGIONS);
  const all = only.map(id => regionFigures(id, runDays));
  if (has('--json')) { console.log(JSON.stringify(all, null, 1)); return 0; }
  const C = compare(all), key = runDays ? 'run' : 'static';
  const R = fs.existsSync(RATCHET) ? JSON.parse(fs.readFileSync(RATCHET, 'utf8')) : { static: [], run: [] };
  const open = C.flags.filter(f => !f.excused), known = new Set(R[key] || []);
  const fresh = open.filter(f => !known.has(f.key));
  console.log('peer check (' + key + (runDays ? ', ' + runDays + ' days' : '') + '): ' + only.join(', ') + ': ' + C.counts.settlements + ' settlements, ' +
    C.counts.works + ' works in ' + C.counts.groups + ' (kind, good) groups' + (runDays ? ', ' + C.counts.run + ' run' : ''));
  C.notes.forEach(n => console.log('NOTE   ' + n));
  C.flags.filter(f => f.excused).forEach(f => console.log('LEDGER ' + f.what + ' [' + f.excused + ']'));
  open.filter(f => known.has(f.key)).forEach(f => console.log('KNOWN  ' + f.what));
  fresh.forEach(f => console.log('NEW    ' + f.what));
  if (has('--write')) { R[key] = open.map(f => f.key).sort(); fs.writeFileSync(RATCHET, JSON.stringify(R, null, 1) + '\n'); console.log('wrote ' + path.relative(ROOT, RATCHET).replace(/\\/g, '/') + ': ' + R[key].length + ' ' + key + ' flags'); return 0; }
  const gone = (R[key] || []).filter(k => !open.some(f => f.key === k));
  if (gone.length) console.log('FIXED  ' + gone.length + ' ratcheted flag(s) gone (python-free: node tools/peer_check.js --write' + (runDays ? ' --run' : '') + ' to tighten): ' + gone.slice(0, 6).join(', '));
  console.log(fresh.length ? 'FAIL: ' + fresh.length + ' new flag(s): an input, a ledger entry, or a fix' : 'ok: no new flags (' + open.length + ' known, ' + (C.flags.length - open.length) + ' in the ledger)');
  return fresh.length ? 1 : 0;
}
if (require.main === module) process.exit(main(process.argv.slice(2)));
module.exports = { need, compare, outliers, median, mad, REGIONS };
