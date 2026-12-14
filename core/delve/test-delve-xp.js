// node core/delve/test-delve-xp.js — the extraplanar sites' openers (21-core-delve-xp.js) and their sites
// (sites/31-delve-xanadu-xp.js: the Long Minute and the Tethered Storm); each check with a negative (tools/ktest.js).
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/22-core-hazard-bore.js', 'hazard/25-core-hazard-ancient.js',
  'hazard/26-core-hazard-xp.js', 'delve/20-core-delve.js', 'delve/21-core-delve-xp.js', 'delve/sites/30-delve-xanadu.js',
  'delve/sites/31-delve-xanadu-xp.js']) eval(fs.readFileSync(C(f), 'utf8'));
const D = globalThis.KDELVE, H = globalThis.KHAZ;
const clone = o => JSON.parse(JSON.stringify(o));
const rules = a => a.fails.map(f => f.rule);

const S = D.SITES.xanaduXP(), by = {}; S.forEach(s => { by[s.id] = s; });
T.ok('two sites, the plan\'s ids', S.map(s => s.id).join() === 'gr-tether,gr-longminute');
S.forEach(s => { const a = D.audit(s); T.ok(s.id + ' passes the audit', a.ok, a.fails); });
T.ok('the guarded ruins still pass beside them', D.SITES.xanadu().every(s => D.audit(s).ok));

// the scale model points and heights read 2026-12-14 (PLAN-EXTRAPLANAR-SITES.md section 2)
const PX = { 'gr-longminute': [1252, 1626, 2903], 'gr-tether': [1039, 1496, 5880] };
T.ok('each site stands on its planned point and height', S.every(s => s.px[0] === PX[s.id][0] && s.px[1] === PX[s.id][1] && s.elev === PX[s.id][2]));
const KEEP = [[890, 1572], [958, 1523], [1110, 1475], [1170, 1600], [1034, 1650], [1038, 1552], [845, 1440], [1229, 1621]];
T.ok('30 km at least from the guarded ruins, the Dry Hollow, Godshearth and Longsong itself',
  S.every(s => KEEP.every(p => Math.hypot(s.px[0] - p[0], s.px[1] - p[1]) * 2 >= 30)));

// the openers
T.ok('the openers are known to the audit', D.OPENERS.includes('wheel') && D.OPENERS.includes('strike') && D.OPENERS.includes('station-pass'));
T.neg('an unknown opener still fails the portal rule', s => !rules(D.audit(s)).includes('portal'),
  (() => { const s = clone(by['gr-tether']); s.portals[0].opens = 'whim'; return s; })(), clone(by['gr-tether']));
T.ok('each site\'s tear has its own opener', by['gr-longminute'].portals[0].opens === 'wheel' && by['gr-tether'].portals[0].opens === 'strike');
T.ok('the wheel\'s portal: wound shut, slack flicker, stopped open', [1, .5, 0].map(D.wheelPortal).join() === 'shut,flicker,open');
T.neg('a wound wheel keeps the tear shut', r => D.wheelPortal(r) === 'shut', .3, 1);
const sched = by['gr-tether'].hazards.find(h => h.id === 'ts-strike').hazard.strike, a = H.strikeAt(sched, 50000);
T.ok('the strike opens the tear for 2 s on the hazard\'s own clock', D.strikePortal(sched, a.last + 1) === 'open' && D.strikePortal(sched, a.last + 2.5) === 'shut');
T.neg('the tear is shut between strikes', t => D.strikePortal(sched, t) === 'shut', a.last + .5, a.last + (a.next - a.last) / 2);

// the slack season
const sl = D.slack('gr-longminute', 3);
T.ok('the slack falls in the dry months and lasts 34 to 46 days', sl.from >= 330 && sl.from < 350 && sl.len >= 34 && sl.len <= 46, sl);
let n = 0; for (let day = 0; day < 365; day++) if (D.inSlack('gr-longminute', 3, day)) n++;
const prev = D.slack('gr-longminute', 2);
T.ok('a year\'s slack days are its own start plus last year\'s run-over', n === (365 - sl.from) + Math.max(0, prev.from + prev.len - 365), [n, sl, prev]);
T.neg('midsummer is never slack', d => !D.inSlack('gr-longminute', 3, d), sl.from, 180);

// no void doorways at either site; every find a mass; the held hunters carry their tell
T.neg('a void doorway at the Long Minute fails', s => !rules(D.audit(s)).includes('openings'),
  (() => { const s = clone(by['gr-longminute']); s.links[3].opening.kind = 'hole'; return s; })(), clone(by['gr-longminute']));
T.neg('a held hunter without its tell fails', s => !rules(D.audit(s)).includes('feigner'),
  (() => { const s = clone(by['gr-longminute']); delete s.guardians[0].tell; return s; })(), clone(by['gr-longminute']));
T.ok('the Tethered Storm\'s feigner has its tell', by['gr-tether'].guardians.filter(g => g.role === 'feigner').every(g => g.tell));
T.ok('the Long Minute\'s lens is the Historians\' and a temporal core', (f => f.rc === 'RC-6' && f.claim === 'historians' && f.kg === 40)(by['gr-longminute'].finds[0]));

// registered in core/tags before drawing
const R = KTAGS.create({ build: 'test-delve-xp' }), reg = D.register(R, by['gr-longminute'], { origin: [0, 0, 0], ground: () => 0, world: 0 });
T.ok('the Long Minute registers its tear as an extraplanar portal', reg.byId['lm-tear'] && reg.byId['lm-tear'].tags.origin === 'extraplanar');
T.done();
