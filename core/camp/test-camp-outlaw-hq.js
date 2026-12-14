// node core/camp/test-camp-outlaw-hq.js: the outlaw HQ programme (52-camp-outlaw-hq.js; core/camp/PLAN-OUTLAW-HQ.md).
// Over 10,000 seeds a form every required slot is filled and laid, the beds and cages match the census, the hazard gaps
// hold; each rule has a negative with a fault and a fix (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
const CAMP = fs.readdirSync(__dirname).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort();
CAMP.filter(f => f !== '52-camp-outlaw-hq.js').forEach(f => load('core/camp/' + f));

// ---- opt-in: loading 52 adds no culture row and moves no census or pitch
const PROG = KCAMP.CULTURES.outlaw.program;
const digest = () => JSON.stringify({ rows: Object.keys(KCAMP.CULTURES),
  c: [0, 1, 2, 3, 4].map(w => KCAMP.census({ id: 'band-' + w, world: w, culture: 'outlaw', program: PROG })) });
const before = digest();
load('core/camp/52-camp-outlaw-hq.js');
T.ok('loading 52 adds no KCAMP.CULTURES row and moves no outlaw census', digest() === before && typeof KCAMP.outlawHQ === 'function');

const HQ = KCAMP.outlawHQ, REQ = HQ.REQUIRED;
const KIT = [{ kind: 'ge_retort', need: { area: 120 }, hazard: { kind: 'fumes', gap: 40 } },
             { kind: 'ge_magazine', need: { area: 40 }, hazard: { kind: 'blast', gap: 25 } },
             { kind: 'ge_shrine', need: { area: 20 } }];
const SITES = {
  open: { form: 'open', x: 50, z: -20, wind: [0.7071, 0.7071] },
  canyon: { form: 'canyon', x: 0, z: 0, axis: [0, 1], width: 40, length: 2000, wind: [0, 1] },
  shell: { form: 'shell', x: 0, z: 0, wind: [1, 0] }
};
const SHELL = [{ id: 'b0', area: 600, h: 4 }, { id: 'b1', area: 120, h: 4 }, { id: 'b2', area: 60, h: 3 }, { id: 'b3', area: 40, h: 3 }];
const STAGES = ['foothold', 'established', 'surge'];
const make = (form, w, extra) => HQ(Object.assign({ id: 'hq-' + w, world: w, faction: 'BF-06', prefix: 'ge_', stage: STAGES[w % 3],
  site: SITES[form], kit: KIT, shell: form === 'shell' ? SHELL : undefined, goods: { naphtha: 560 } }, extra || {}));

// ---- the sweep: 10,000 seeds a form
for (const form of ['open', 'canyon', 'shell']) {
  let bad = null, n = 0, bands = { foothold: [1e9, 0], established: [1e9, 0], surge: [1e9, 0] };
  for (let w = 0; w < 10000; w++) {
    const r = make(form, w); n++;
    const b = bands[r.stage]; b[0] = Math.min(b[0], r.census.total); b[1] = Math.max(b[1], r.census.total);
    if (r.error && !bad) bad = 'seed ' + w + ': ' + r.error;
  }
  T.ok('every required slot filled and laid, census, beds, cages and hazard gaps hold: ' + form + ' (10,000 seeds)', !bad, bad || n + ' HQs');
  T.ok('the census follows the stage on ' + form + ' (foothold 60-80, established 80-120, surge 120-150)',
    bands.foothold[0] >= 60 && bands.foothold[1] <= 80 && bands.established[0] >= 80 && bands.established[1] <= 120 &&
    bands.surge[0] >= 120 && bands.surge[1] <= 150 && bands.surge[1] >= 145 && bands.foothold[0] <= 62, JSON.stringify(bands));
}

// ---- deterministic and keyed by id, not draw order
const a1 = JSON.stringify(make('canyon', 7)); make('canyon', 8); make('open', 9);
T.ok('the same id and world give the same HQ, whatever was drawn before', JSON.stringify(make('canyon', 7)) === a1);
T.ok('a shattered HQ keeps every slot (to draw the ruin) and sleeps no one',
  (r => !r.error && r.census.total === 0 && REQ.every(k => r.slots.some(s => s.kind === k)))(make('canyon', 3, { stage: 'shattered' })));

// ---- the rules, each a fault and a fix
const strip = (r, k) => Object.assign({}, r, { slots: r.slots.filter(s => s.kind !== k) });
const base = make('open', 11);
T.neg('a missing cages slot is caught', r => HQ.RULES.filled(r).length === 0, strip(base, 'cages'), base);

const store = base.slots.find(s => s.kind === 'store');
const fits = { [store.id]: store.need.goods.map(g => ({ good: g.good, cap_kg: g.kg, cap_m3: null, n: 1 })) };
const short = { [store.id]: store.need.goods.map(g => ({ good: g.good, cap_kg: g.kg, cap_m3: g.m3 / 2, n: 1 })) };
T.neg('a store over its containers is caught (min of cap_kg and cap_m3 x density)', c => HQ.RULES.stores(base, { containers: c }).length === 0, short, fits);

const site = SITES.open, near = JSON.parse(JSON.stringify(base));
const bedsAt = near.slots.find(s => s.kind === 'beds').at, forge = near.slots.find(s => s.kind === 'forge');
forge.at = { x: bedsAt.x + site.wind[0] * (bedsAt.r + 5), z: bedsAt.z + site.wind[1] * (bedsAt.r + 5), r: 2 };
T.neg('a forge beside the beds is caught (its 20 m gap)', r => HQ.RULES.hazards(r, { site }).length === 0, near, base);

const up = JSON.parse(JSON.stringify(base)), ret = up.slots.find(s => s.kind === 'ge_retort');
ret.at = { x: bedsAt.x - site.wind[0] * 200, z: bedsAt.z - site.wind[1] * 200, r: 5 };
T.neg('retort works upwind of the beds are caught', r => HQ.RULES.hazards(r, { site }).length === 0, up, base);

const can = make('canyon', 12), flip = JSON.parse(JSON.stringify(can));
const bs = flip.slots.find(s => s.kind === 'boss'), gt = flip.slots.find(s => s.kind === 'gate');
[bs.at, gt.at] = [gt.at, bs.at];
T.neg('a canyon with the boss at the mouth is caught', r => HQ.RULES.canyon(r).length === 0, flip, can);
T.neg('a canyon too short for its HQ is caught', r => !r.error, make('canyon', 12, { site: Object.assign({}, SITES.canyon, { length: 60 }) }), can);
T.ok('in a canyon the wind blowing out puts the hazard slots between the gate and the beds, still downwind',
  (r => !r.error && r.slots.find(s => s.kind === 'ge_retort').at.s0 < r.slots.find(s => s.kind === 'beds').at.s0)
  (make('canyon', 13, { site: Object.assign({}, SITES.canyon, { wind: [0, -1] }) })));

const sh = make('shell', 14), out = JSON.parse(JSON.stringify(sh)), vault = out.slots.find(s => s.kind === 'vault');
delete vault.at.bay;
T.neg('on a shell a required slot laid outside while a bay has room is caught', r => HQ.RULES.shell(r, { shell: SHELL }).length === 0, out, sh);
T.ok('on a shell the required slots go into its bays first', ['boss', 'vault', 'cages'].every(k => sh.slots.find(s => s.kind === k).at.bay));

T.neg('a kit slot that is not kit-prefixed, or takes a required kind, is caught', kit => !make('open', 15, { kit }).error,
  [{ kind: 'forge', need: { area: 10 } }], [{ kind: 'ge_forge2', need: { area: 10 } }]);
T.neg('beds that do not sleep the census less the captives are caught', r => HQ.RULES.beds(r).length === 0,
  (r => { const x = JSON.parse(JSON.stringify(r)); x.slots.find(s => s.kind === 'beds').need.beds += 3; return x; })(base), base);
T.neg('roles that do not sum to the census are caught', c => !make('open', 16, { census: c }).error,
  { total: 90, roles: { raiders: 200 } }, { total: 90 });
T.neg('a room fill needs its house and room', f => !make('open', 17, { fills: { boss: f } }).error,
  { fill: 'room', house: 'hold' }, { fill: 'room', house: 'hold', room: 'hall' });

// ---- lookouts through KCAMP.lookout when a road is given
const ground = (x, z) => 0.02 * Math.abs(z), road = [[-400, -300], [400, -300]];
const lk = make('open', 18, { road, ground, box: { x0: -200, z0: -100, x1: 200, z1: 200 } });
T.ok('with a road, the lookouts are placed by KCAMP.lookout (2 or 3)', !lk.error && lk.lookouts.length === lk.slots.find(s => s.kind === 'lookouts').need.n,
  lk.lookouts.length + ' of ' + lk.slots.find(s => s.kind === 'lookouts').need.n);

// ---- absent slots, a caste census and the reforming stage (BF-13 the Goldclaws, kits/lizardmen/PLAN-GOLDCLAWS.md)
const ABSENT = { cages: 'they take no captives', fence: 'they never trade', tribute: 'they keep no toll', mounts: 'on foot' };
const CASTES = { interpreter: 1, bulwark: 5, line: 41, drover: 15, maker: 3, tender: 1 };
const GOLD_ROLES = { boss: 1, lieutenants: 5, raiders: 33, scouts: 8, smiths: 3, cooks: 0, followers: 16, captives: 0 };
const gold = (w, extra) => HQ(Object.assign({ id: 'lf-' + w, world: w, faction: 'BF-13', prefix: 'lf_', stage: 'established',
  site: SITES[['open', 'canyon', 'shell'][w % 3]], shell: w % 3 === 2 ? SHELL : undefined, kit: [{ kind: 'lf_larder', need: { area: 60 } }],
  census: { total: 66, roles: GOLD_ROLES }, castes: CASTES, absent: ABSENT, mountsPer: 0, water: 0, vault: [['gold', 60]] }, extra || {}));
{
  let bad = null;
  for (let w = 0; w < 10000 && !bad; w++) {
    const r = gold(w);
    if (r.error) bad = w + ': ' + r.error;
    else if (REQ.some(k => !r.slots.find(s => s.kind === k))) bad = w + ': a required slot is missing';
    else if (Object.keys(ABSENT).some(k => { const s = r.slots.find(x => x.kind === k); return s.fill.fill !== 'none' || s.at; })) bad = w + ': an absent slot is filled or laid';
  }
  T.ok('over 10,000 seeds a Goldclaws HQ with cages, fence, tribute and mounts absent holds every rule, the absent slots unlaid', !bad, bad);
}
const gr = gold(3);
T.ok('a caste census is kept beside the roles, and the vault holds gold', gr.census.castes.line === 41 &&
  gr.slots.find(s => s.kind === 'vault').need.goods[0].good === 'gold' && gr.slots.find(s => s.kind === 'store').need.goods[0].kg === 0);
T.neg('an absent slot outside the four that may be absent is caught', a => !gold(4, { absent: a }).error,
  Object.assign({}, ABSENT, { forge: 'no fire' }), ABSENT);
T.neg('an absent cage while captives are counted is caught', roles => !gold(5, { census: { total: 66, roles } }).error,
  Object.assign({}, GOLD_ROLES, { captives: 3, followers: 13 }), GOLD_ROLES);
T.neg('an absent mounts slot while the riders keep mounts is caught', m => !gold(6, { mountsPer: m }).error, 0.5, 0);
T.neg('castes that do not sum to the census are caught', c => !gold(7, { castes: c }).error,
  Object.assign({}, CASTES, { line: 40 }), CASTES);
T.ok('the reforming stage is an empty HQ with every slot kept', (r => !r.error && r.census.total === 0 && r.slots.length === REQ.length)
  (HQ({ id: 'lf-ref', world: 1, faction: 'BF-13', prefix: 'lf_', stage: 'reforming', site: SITES.open, absent: ABSENT, mountsPer: 0 })));
T.done();
