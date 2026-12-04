/* core/simulation/params/golden-parity.gen.js: writes golden-parity.json, the vectors the Godot twins are held to
   (State, step 4: the parity test). node core/simulation/params/golden-parity.gen.js
   Re-cut only on purpose, when the rule or its parameters change: test-params.js fails while the golden's inputs differ
   from the live table. Rows so far: encounter.rule (KPARAMS.encounterRate) over the four kinds. */
'use strict';
const fs = require('fs'), path = require('path');
const P = JSON.parse(fs.readFileSync(path.join(__dirname, 'params.json'), 'utf8'));
const D = JSON.parse(fs.readFileSync(path.join(__dirname, 'danger.json'), 'utf8'));
const K = require('./kparams.js').load(P);
const trunk = D.regions['xanadu-sphere'].sources.find(s => s.id === 'bf07.trunk');
const SRC = {
  bandits: trunk,
  predators: { id: 'golden.predators', kind: 'predators', groups: 6, size: [1, 3], area_km2: 400 },
  patrols: { id: 'golden.patrols', kind: 'patrols', groups: 3, size: [4, 8], along: [[841, 1507.9], [870, 1530], [922, 1595]], reach_km: 2 },
  raids: { id: 'golden.raids', kind: 'raids', groups: 1, size: [10, 20], along: [[912, 1640], [955, 1608]], reach_km: 5 }
};
const CTX = [{}, { hour: 0 }, { hour: 5, party: 1 }, { hour: 18, party: 8, kmh: 10.8 }, { hour: 23, party: 3, hidden: 0.6, kmh: 4.2 },
  { hour: 12, party: 20, hidden: 0.95, kmh: 15 }, { hour: 7, party: 4, hidden: 2, kmh: 0 }];
const rows = [];
for (const [kind, src] of Object.entries(SRC)) for (const c of CTX) {
  const r = K.encounterRate(src, c);
  rows.push({ kind, src, ctx: c, rate: r, p_hour: 1 - Math.exp(-r) });
}
/* ---- crime: the JS's own functions, lifted from 77-sim-6-crime.js by name and run in a sandbox (the page is not edited:
   it inlines the file), on the table's crime.* (what KCrime reads). One guard stands d metres off, on duty. ---- */
const vm = require('vm');
function lift(file, names) {
  const src = fs.readFileSync(path.join(__dirname, '..', file), 'utf8');
  return names.map(n => {
    const i = src.indexOf('function ' + n + '(');
    if (i < 0) throw new Error('golden-parity: no function ' + n + ' in ' + file);
    let d = 0, j = src.indexOf('{', i);
    for (; j < src.length; j++) { if (src[j] === '{') d++; else if (src[j] === '}' && --d === 0) break; }
    return src.slice(i, j + 1);
  }).join('\n');
}
const CR = { seen: K.get('crime.seen'), arrest: K.get('crime.arrest'), jail: K.get('crime.jail') };
const box = { Math, d: 0, CR,
  SIM: { CRIME: { cfg: { seen: CR.seen, arrest: CR.arrest, guardActs: ['WORK'] } }, UNREST: null, ABSTRACT: null,
         jailed: () => false, pose: () => ({ x: box.d, z: 0 }), time: () => 0 } };
vm.createContext(box);
vm.runInContext(lift('77-sim-6-crime.js', ['hash', 'inHours', 'seenOdds', 'arrestOdds']) +
  '\nfunction abstractTown(){ return false; }\nfunction guardsOf(){ return [{ present: true, activity: "WORK" }]; }', box);
const crime = { cfg: CR, seen: [], arrest: [], roll: [] };
for (const [w, g] of [[0, 0], [1, 0], [5, 0], [5, 1], [40, 3]]) for (const h of [3, 5, 12, 20.5, 21, 23])
  crime.seen.push({ w, g, hour: h, p: vm.runInContext('seenOdds(' + w + ',' + g + ',' + h + ',0)', box) });
for (const d of [0, 20, 100, 200, 399.5, 400, 401]) { box.d = d; crime.arrest.push({ d, p: vm.runInContext('arrestOdds({}, {x:0,z:0}, null, 0).p', box) }); }
const KINDS = { pickpocket: 1, burglary: 2, assault: 3 };
for (const seed of [0, 20261102]) for (const k of [1, 77, 4000000000]) for (const minute of [0, 1439, 99999]) for (const kind of Object.keys(KINDS)) {
  const a = vm.runInContext('hash(' + [seed, 917, k, minute, KINDS[kind]].join(',') + ')', box), r = vm.runInContext('hash(' + [seed, 919, k, minute].join(',') + ')', box);
  crime.roll.push({ seed, k, minute, kind, kind_i: KINDS[kind], arrest_h: a, resist_h: r, arrested: a < 0.5, days: a < 0.5 ? (r < CR.jail.resist ? CR.jail.resistDays : CR.jail.days) : 0 });
}
crime.differs = ['seen: the JS adds sleeper x the sleepers in a burgled house; KCrime.seen_odds takes no sleepers (rows here have none: a burglary in Godot reads as unwitnessed by sleepers)',
  'arrest: the JS multiplies base by SIM.unrestArrest(s) when unrest runs (rows here: no unrest); KCrime does not',
  'arrest: an abstract town (SIM.ABSTRACT) takes guards on duty a head against ratio; KCrime has no abstract towns'];
const out = { about: 'Golden vectors for the Godot twins of core/simulation/params (State, step 4). Written by golden-parity.gen.js; do not edit by hand. kinds and party are the inputs the rows were cut with.',
  encounter: { kinds: K.get('encounter.kinds'), party: K.get('encounter.party'), rows }, crime };
fs.writeFileSync(path.join(__dirname, 'golden-parity.json'), JSON.stringify(out, null, 1) + '\n');
console.log('golden-parity.json: ' + rows.length + ' encounter rows; crime ' + crime.seen.length + ' seen, ' + crime.arrest.length + ' arrest, ' + crime.roll.length + ' roll');
